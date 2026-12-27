//
//  FeedViewController.mm
//  anibook
//
//  Anixart-style "Лента" tab: articles feed ("Моя лента" / "Свежее").
//

#import <Foundation/Foundation.h>
#import "FeedViewController.h"
#import "AppColor.h"
#import "AniUIShared.h"
#import "LibanixartApi.h"
#import "AppDataController.h"
#import "StringCvt.h"
#import "TimeCvt.h"

#pragma mark - Helpers

class AniFeedArticlesPages final : public anixart::EmptyContentPaginator<anixart::Article> {
public:
    AniFeedArticlesPages(const anixart::ApiSession& session,
                         const std::string& token,
                         int32_t page,
                         bool latest)
        : anixart::EmptyContentPaginator<anixart::Article>(page),
          _session(session),
          _token(token),
          _latest(latest) {}

protected:
    anixart::json::CachingJsonObject do_request(int32_t page) const override {
        anixart::requests::ApiGetRequest request;
        request.sub_url = std::string(_latest ? "feed/latest/all/" : "feed/all/") + std::to_string(page);
        if (_latest) {
            request.params = {{"token", _token}};
        } else {
            request.params = {{"date", "0"}, {"token", _token}};
        }
        return anixart::json::CachingJsonObject(
            _session.api_request(request)
        );
    }

private:
    const anixart::ApiSession& _session;
    std::string _token;
    bool _latest;
};

static UIColor* AniFeedVoteUpColor(void) {
    return [UIColor colorWithRed:0x3f/255.0 green:0xa8/255.0 blue:0x5a/255.0 alpha:1.0];
}
static UIColor* AniFeedVoteDownColor(void) {
    return [UIColor colorWithRed:0xe0/255.0 green:0x4b/255.0 blue:0x4b/255.0 alpha:1.0];
}

static void AniFeedApplyPill(UIButton* button, NSString* title, NSString* symbol, UIColor* background, UIColor* foreground, CGFloat font_size, CGFloat radius) {
    UIButtonConfiguration* config = [UIButtonConfiguration plainButtonConfiguration];
    config.title = title ?: @"";
    if (symbol.length > 0) {
        config.image = AniSymbol(symbol, 14, UIImageSymbolWeightSemibold);
        config.imagePadding = 5;
        config.imagePlacement = NSDirectionalRectEdgeLeading;
    }
    config.contentInsets = NSDirectionalEdgeInsetsMake(6, 10, 6, 10);
    config.background.backgroundColor = background;
    config.background.cornerRadius = radius;
    config.baseForegroundColor = foreground;
    UIFont* font = [UIFont systemFontOfSize:font_size weight:UIFontWeightSemibold];
    config.titleTextAttributesTransformer = ^NSDictionary<NSAttributedStringKey, id>*(NSDictionary<NSAttributedStringKey, id>* incoming) {
        NSMutableDictionary* outgoing = [incoming mutableCopy];
        outgoing[NSFontAttributeName] = font;
        return outgoing;
    };
    button.configuration = config;
}

static NSString* AniFeedFormatDate(anixart::TimestampPoint timestamp) {
    NSDate* date = anix_time_point_to_nsdate(timestamp);
    NSCalendar* calendar = [NSCalendar currentCalendar];
    NSDateFormatter* formatter = [NSDateFormatter new];
    formatter.locale = [NSLocale currentLocale];
    if ([calendar isDateInToday:date]) {
        formatter.dateFormat = @"HH:mm";
    } else if ([calendar isDateInYesterday:date]) {
        formatter.dateStyle = NSDateFormatterMediumStyle;
        formatter.timeStyle = NSDateFormatterNoStyle;
    } else {
        formatter.dateStyle = NSDateFormatterMediumStyle;
        formatter.timeStyle = NSDateFormatterNoStyle;
    }
    return [formatter stringFromDate:date];
}

static void AniFeedExtractBody(anixart::Article::Ptr article, NSString* __autoreleasing* out_title, NSArray<NSString*>* __autoreleasing* out_paragraphs, NSURL* __autoreleasing* out_media_url) {
    NSMutableArray<NSString*>* paragraphs = [NSMutableArray array];
    NSString* title = nil;
    NSURL* media_url = nil;
    if (!article) {
        *out_title = nil;
        *out_paragraphs = paragraphs;
        *out_media_url = nil;
        return;
    }
    anixart::Article::Ptr content = article;
    if ((!content->payload || content->payload->blocks.empty()) && content->repost_article) {
        content = content->repost_article;
    }
    if (content && content->payload) {
        for (auto& block : content->payload->blocks) {
            if (auto* header = boost::get<anixart::ArticleHeaderBlock::Ptr>(&block)) {
                if (!*header) continue;
                NSString* text = TO_NSSTRING((*header)->text);
                if (text.length == 0) continue;
                if (!title || title.length == 0) {
                    title = text;
                } else {
                    [paragraphs addObject:text];
                }
            } else if (auto* paragraph = boost::get<anixart::ArticleParagraphBlock::Ptr>(&block)) {
                if (!*paragraph) continue;
                NSString* text = TO_NSSTRING((*paragraph)->text);
                if (text.length > 0) [paragraphs addObject:text];
            } else if (auto* quote = boost::get<anixart::ArticleQuoteBlock::Ptr>(&block)) {
                if (!*quote) continue;
                NSString* text = TO_NSSTRING((*quote)->text);
                if (text.length > 0) [paragraphs addObject:text];
            } else if (auto* list = boost::get<anixart::ArticleListBlock::Ptr>(&block)) {
                if (!*list) continue;
                NSMutableArray<NSString*>* lines = [NSMutableArray array];
                for (std::string& item : (*list)->items) {
                    NSString* text = TO_NSSTRING(item);
                    if (text.length > 0) [lines addObject:[@"• " stringByAppendingString:text]];
                }
                if (lines.count > 0) [paragraphs addObject:[lines componentsJoinedByString:@"\n"]];
            } else if (auto* media = boost::get<anixart::ArticleMediaBlock::Ptr>(&block)) {
                if (!*media || !media_url) continue;
                for (const anixart::MediaFile::Ptr& file : (*media)->items) {
                    if (!file || file->url.empty()) continue;
                    media_url = [NSURL URLWithString:TO_NSSTRING(file->url)];
                    if (media_url) break;
                }
            }
        }
    }
    *out_title = title;
    *out_paragraphs = paragraphs;
    *out_media_url = media_url;
}

@interface AniFeedPaddedLabel : UILabel
@property(nonatomic) UIEdgeInsets insets;
@end

@implementation AniFeedPaddedLabel
-(void)drawTextInRect:(CGRect)rect {
    [super drawTextInRect:UIEdgeInsetsInsetRect(rect, self.insets)];
}
-(CGSize)intrinsicContentSize {
    CGSize size = [super intrinsicContentSize];
    return CGSizeMake(size.width + self.insets.left + self.insets.right, size.height + self.insets.top + self.insets.bottom);
}
-(CGSize)sizeThatFits:(CGSize)size {
    CGSize fitted = [super sizeThatFits:CGSizeMake(size.width - self.insets.left - self.insets.right, size.height)];
    return CGSizeMake(fitted.width + self.insets.left + self.insets.right, fitted.height + self.insets.top + self.insets.bottom);
}
@end

#pragma mark - Article cell

@interface AniArticleCell : UITableViewCell
@property(nonatomic, copy) void(^onSubscribe)(void);
@property(nonatomic, copy) void(^onVote)(NSInteger value);
@property(nonatomic, retain) LoadableImageView* avatar_view;
@property(nonatomic, retain) UILabel* channel_label;
@property(nonatomic, retain) UIImageView* verified_view;
@property(nonatomic, retain) UILabel* date_label;
@property(nonatomic, retain) UIButton* subscribe_button;
@property(nonatomic, retain) UIButton* more_button;
@property(nonatomic, retain) UIView* author_row;
@property(nonatomic, retain) AniFeedPaddedLabel* author_label;
@property(nonatomic, retain) UIStackView* body_stack;
@property(nonatomic, retain) UIButton* comments_button;
@property(nonatomic, retain) UIButton* reposts_button;
@property(nonatomic, retain) UIButton* vote_down_button;
@property(nonatomic, retain) UIButton* vote_up_button;
@property(nonatomic, retain) UILabel* vote_label;
-(void)configureWithArticle:(anixart::Article::Ptr)article;
@end

@implementation AniArticleCell

-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString*)reuse_identifier {
    self = [super initWithStyle:style reuseIdentifier:reuse_identifier];
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor clearColor];
    self.selectionStyle = UITableViewCellSelectionStyleNone;

    UIView* card = [UIView new];
    card.backgroundColor = AniCardColor();
    card.layer.cornerRadius = 18;
    card.clipsToBounds = YES;
    [self.contentView addSubview:card];

    _avatar_view = [LoadableImageView new];
    _avatar_view.contentMode = UIViewContentModeScaleAspectFill;
    _avatar_view.clipsToBounds = YES;
    _avatar_view.layer.cornerRadius = 18;
    _avatar_view.backgroundColor = AniSurfaceColor();

    _channel_label = [UILabel new];
    _channel_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    _channel_label.textColor = AniTextColor();
    _channel_label.lineBreakMode = NSLineBreakByTruncatingTail;

    _verified_view = [UIImageView new];
    _verified_view.image = AniSymbol(@"checkmark.seal.fill", 15, UIImageSymbolWeightSemibold);
    _verified_view.tintColor = [UIColor colorWithRed:0x3f/255.0 green:0x9b/255.0 blue:0xf0/255.0 alpha:1.0];
    _verified_view.contentMode = UIViewContentModeScaleAspectFit;

    _date_label = [UILabel new];
    _date_label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    _date_label.textColor = AniSecondaryTextColor();

    UIStackView* title_row = [[UIStackView alloc] initWithArrangedSubviews:@[_channel_label, _verified_view]];
    title_row.axis = UILayoutConstraintAxisHorizontal;
    title_row.alignment = UIStackViewAlignmentCenter;
    title_row.spacing = 4;
    [_verified_view.widthAnchor constraintEqualToConstant:15].active = YES;
    [_verified_view.heightAnchor constraintEqualToConstant:15].active = YES;

    UIStackView* title_stack = [[UIStackView alloc] initWithArrangedSubviews:@[title_row, _date_label]];
    title_stack.axis = UILayoutConstraintAxisVertical;
    title_stack.alignment = UIStackViewAlignmentLeading;
    title_stack.spacing = 1;
    [title_stack setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
    [_channel_label setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];

    _subscribe_button = [UIButton buttonWithType:UIButtonTypeSystem];
    [_subscribe_button addTarget:self action:@selector(onSubscribeTapped) forControlEvents:UIControlEventTouchUpInside];

    _more_button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration* more_config = [UIButtonConfiguration plainButtonConfiguration];
    more_config.image = AniSymbol(@"ellipsis", 18, UIImageSymbolWeightSemibold);
    more_config.contentInsets = NSDirectionalEdgeInsetsMake(6, 4, 6, 0);
    more_config.baseForegroundColor = AniSecondaryTextColor();
    _more_button.configuration = more_config;

    UIStackView* header_row = [[UIStackView alloc] initWithArrangedSubviews:@[_avatar_view, title_stack, _subscribe_button, _more_button]];
    header_row.axis = UILayoutConstraintAxisHorizontal;
    header_row.alignment = UIStackViewAlignmentCenter;
    header_row.spacing = 8;
    [_avatar_view.widthAnchor constraintEqualToConstant:36].active = YES;
    [_avatar_view.heightAnchor constraintEqualToConstant:36].active = YES;

    _author_label = [AniFeedPaddedLabel new];
    _author_label.insets = UIEdgeInsetsMake(4, 8, 4, 8);
    _author_label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    _author_label.textColor = AniSecondaryTextColor();
    _author_label.backgroundColor = AniSurfaceColor();
    _author_label.layer.cornerRadius = 9;
    _author_label.clipsToBounds = YES;
    _author_label.lineBreakMode = NSLineBreakByTruncatingTail;
    _author_label.numberOfLines = 1;

    UIView* author_spacer = [UIView new];
    [author_spacer setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
    UIStackView* author_stack = [[UIStackView alloc] initWithArrangedSubviews:@[_author_label, author_spacer]];
    author_stack.axis = UILayoutConstraintAxisHorizontal;
    author_stack.alignment = UIStackViewAlignmentCenter;
    _author_row = author_stack;

    _body_stack = [UIStackView new];
    _body_stack.axis = UILayoutConstraintAxisVertical;
    _body_stack.alignment = UIStackViewAlignmentFill;
    _body_stack.spacing = 8;

    _comments_button = [UIButton buttonWithType:UIButtonTypeSystem];
    _comments_button.accessibilityLabel = NSLocalizedString(@"app.feed.comments", "");
    _reposts_button = [UIButton buttonWithType:UIButtonTypeSystem];

    _vote_down_button = [UIButton buttonWithType:UIButtonTypeSystem];
    [_vote_down_button addTarget:self action:@selector(onVoteDownTapped) forControlEvents:UIControlEventTouchUpInside];
    _vote_up_button = [UIButton buttonWithType:UIButtonTypeSystem];
    [_vote_up_button addTarget:self action:@selector(onVoteUpTapped) forControlEvents:UIControlEventTouchUpInside];

    _vote_label = [UILabel new];
    _vote_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    _vote_label.textAlignment = NSTextAlignmentCenter;

    UIView* footer_spacer = [UIView new];
    [footer_spacer setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
    UIStackView* footer_row = [[UIStackView alloc] initWithArrangedSubviews:@[_comments_button, _reposts_button, footer_spacer, _vote_down_button, _vote_label, _vote_up_button]];
    footer_row.axis = UILayoutConstraintAxisHorizontal;
    footer_row.alignment = UIStackViewAlignmentCenter;
    footer_row.spacing = 6;
    [_vote_down_button.widthAnchor constraintEqualToConstant:30].active = YES;
    [_vote_down_button.heightAnchor constraintEqualToConstant:30].active = YES;
    [_vote_up_button.widthAnchor constraintEqualToConstant:30].active = YES;
    [_vote_up_button.heightAnchor constraintEqualToConstant:30].active = YES;
    [_vote_label.widthAnchor constraintGreaterThanOrEqualToConstant:24].active = YES;
    [_more_button.widthAnchor constraintEqualToConstant:30].active = YES;

    UIStackView* root_stack = [[UIStackView alloc] initWithArrangedSubviews:@[header_row, _author_row, _body_stack, footer_row]];
    root_stack.axis = UILayoutConstraintAxisVertical;
    root_stack.alignment = UIStackViewAlignmentFill;
    root_stack.spacing = 8;
    root_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [card addSubview:root_stack];

    card.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [card.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:5],
        [card.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-5],
        [card.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:12],
        [card.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-12],

        [root_stack.topAnchor constraintEqualToAnchor:card.topAnchor constant:12],
        [root_stack.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:12],
        [root_stack.trailingAnchor constraintEqualToAnchor:card.trailingAnchor constant:-12],
        [root_stack.bottomAnchor constraintEqualToAnchor:card.bottomAnchor constant:-10]
    ]];
    return self;
}

-(void)prepareForReuse {
    [super prepareForReuse];
    self.onSubscribe = nil;
    self.onVote = nil;
    _avatar_view.image = nil;
    for (UIView* view in [_body_stack.arrangedSubviews copy]) {
        [_body_stack removeArrangedSubview:view];
        [view removeFromSuperview];
    }
}

-(void)configureWithArticle:(anixart::Article::Ptr)article {
    if (!article) return;
    anixart::Channel::Ptr channel = article->channel;
    anixart::Profile::Ptr author = article->author;

    if (channel) {
        NSURL* avatar_url = channel->avatar_url.empty() ? nil : [NSURL URLWithString:TO_NSSTRING(channel->avatar_url)];
        if (avatar_url) {
            [_avatar_view tryLoadImageWithURL:avatar_url];
        } else {
            _avatar_view.image = nil;
        }
        _channel_label.text = channel->title.empty() ? NSLocalizedString(@"app.feed.title", @"") : TO_NSSTRING(channel->title);
        _verified_view.hidden = !channel->is_verified;
        UIColor* button_bg = channel->is_subscribed ? AniSurfaceColor() : AniSurfaceColor();
        UIColor* button_fg = channel->is_subscribed ? AniSecondaryTextColor() : AniTextColor();
        AniFeedApplyPill(_subscribe_button, channel->is_subscribed ? NSLocalizedString(@"app.feed.subscribed", @"") : NSLocalizedString(@"app.feed.subscribe", @""), nil, button_bg, button_fg, 12.5, 9);
    } else {
        _avatar_view.image = nil;
        _channel_label.text = @"";
        _verified_view.hidden = YES;
    }
    _date_label.text = AniFeedFormatDate(article->creation_date);

    if (author && !author->username.empty()) {
        _author_row.hidden = NO;
        _author_label.text = [@"@" stringByAppendingString:TO_NSSTRING(author->username)];
    } else {
        _author_row.hidden = YES;
    }

    NSString* title = nil;
    NSArray<NSString*>* paragraphs = nil;
    NSURL* media_url = nil;
    AniFeedExtractBody(article, &title, &paragraphs, &media_url);

    if (title.length > 0) {
        UILabel* title_label = [UILabel new];
        title_label.text = title;
        title_label.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
        title_label.textColor = AniTextColor();
        title_label.numberOfLines = 0;
        [_body_stack addArrangedSubview:title_label];
    }
    if (paragraphs.count > 0) {
        UILabel* body_label = [UILabel new];
        body_label.text = [paragraphs componentsJoinedByString:@"\n\n"];
        body_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
        body_label.textColor = AniTextColor();
        body_label.numberOfLines = 8;
        body_label.lineBreakMode = NSLineBreakByTruncatingTail;
        [_body_stack addArrangedSubview:body_label];
    }
    if (media_url) {
        LoadableImageView* media_view = [LoadableImageView new];
        media_view.contentMode = UIViewContentModeScaleAspectFill;
        media_view.clipsToBounds = YES;
        media_view.layer.cornerRadius = 12;
        media_view.backgroundColor = AniSurfaceColor();
        [media_view.heightAnchor constraintEqualToConstant:190].active = YES;
        [media_view tryLoadImageWithURL:media_url];
        [_body_stack addArrangedSubview:media_view];
    }

    AniFeedApplyPill(_comments_button, @"", @"bubble.left", AniSurfaceColor(), AniSecondaryTextColor(), 13, 15);
    AniFeedApplyPill(_reposts_button, [NSString stringWithFormat:@"%lld", (long long)MAX(0LL, article->repost_count)], @"arrow.2.squarepath", AniSurfaceColor(), AniSecondaryTextColor(), 13, 15);

    UIButtonConfiguration* down_config = [UIButtonConfiguration plainButtonConfiguration];
    down_config.image = AniSymbol(@"chevron.down", 18, UIImageSymbolWeightSemibold);
    down_config.contentInsets = NSDirectionalEdgeInsetsMake(5, 5, 5, 5);
    down_config.baseForegroundColor = (article->vote < 0) ? AniFeedVoteDownColor() : [AniFeedVoteDownColor() colorWithAlphaComponent:0.55];
    _vote_down_button.configuration = down_config;

    UIButtonConfiguration* up_config = [UIButtonConfiguration plainButtonConfiguration];
    up_config.image = AniSymbol(@"chevron.up", 18, UIImageSymbolWeightSemibold);
    up_config.contentInsets = NSDirectionalEdgeInsetsMake(5, 5, 5, 5);
    up_config.baseForegroundColor = (article->vote > 0) ? AniFeedVoteUpColor() : [AniFeedVoteUpColor() colorWithAlphaComponent:0.55];
    _vote_up_button.configuration = up_config;

    _vote_label.text = [NSString stringWithFormat:@"%d", article->vote_count];
    _vote_label.textColor = article->vote > 0 ? AniFeedVoteUpColor() : (article->vote < 0 ? AniFeedVoteDownColor() : AniSecondaryTextColor());
}

-(void)onSubscribeTapped {
    if (self.onSubscribe) self.onSubscribe();
}
-(void)onVoteDownTapped {
    if (self.onVote) self.onVote(-1);
}
-(void)onVoteUpTapped {
    if (self.onVote) self.onVote(1);
}

@end

#pragma mark - Feed controller

@interface FeedViewController () <UITableViewDataSource, UITableViewDelegate> {
    anixart::Pageable<anixart::Article>::UPtr _pages;
    std::vector<anixart::Article::Ptr> _articles;
    BOOL _loading;
    BOOL _is_end;
    BOOL _load_failed;
    BOOL _pending_reload;
    BOOL _loaded_once;
    NSInteger _selected_tab;
    NSUInteger _generation;
}
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, strong) AppDataController* app_data_controller;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) AniChipsView* tabs_view;
@property(nonatomic, retain) UITableView* table_view;
@property(nonatomic, retain) UIRefreshControl* refresh_control;
@property(nonatomic, retain) UIActivityIndicatorView* spinner;
@property(nonatomic, retain) UILabel* state_label;
@end

@implementation FeedViewController

-(instancetype)init {
    self = [super init];
    _api_proxy = [LibanixartApi sharedInstance];
    _app_data_controller = [AppDataController sharedInstance];
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = AniSurfaceColor();
    _selected_tab = [[_app_data_controller getToken] length] > 0 ? 0 : 1;

    _title_label = [UILabel new];
    _title_label.text = NSLocalizedString(@"app.feed.tab_title", @"");
    _title_label.font = [UIFont systemFontOfSize:24 weight:UIFontWeightBold];
    _title_label.textColor = AniTextColor();
    [self.view addSubview:_title_label];

    _tabs_view = [[AniChipsView alloc] initWithTitles:@[
        NSLocalizedString(@"app.feed.my", @""),
        NSLocalizedString(@"app.feed.latest", @"")
    ]];
    _tabs_view.showsContainer = YES;
    _tabs_view.selectedIndex = _selected_tab;
    __weak auto weak_self = self;
    _tabs_view.onSelectionChanged = ^(NSInteger index) {
        FeedViewController* strong_self = weak_self;
        if (!strong_self || index == strong_self->_selected_tab) return;
        strong_self->_selected_tab = index;
        [strong_self reloadFeed];
    };
    [self.view addSubview:_tabs_view];

    _table_view = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    _table_view.dataSource = self;
    _table_view.delegate = self;
    _table_view.backgroundColor = [UIColor clearColor];
    _table_view.separatorStyle = UITableViewCellSeparatorStyleNone;
    _table_view.rowHeight = UITableViewAutomaticDimension;
    _table_view.estimatedRowHeight = 240;
    _table_view.contentInset = UIEdgeInsetsMake(4, 0, 96, 0);
    _table_view.verticalScrollIndicatorInsets = UIEdgeInsetsMake(0, 0, 96, 0);
    _table_view.alwaysBounceVertical = YES;
    [_table_view registerClass:[AniArticleCell class] forCellReuseIdentifier:@"AniArticleCell"];
    [self.view addSubview:_table_view];

    _refresh_control = [UIRefreshControl new];
    [_refresh_control addTarget:self action:@selector(onRefreshControl) forControlEvents:UIControlEventValueChanged];
    [_table_view addSubview:_refresh_control];

    _spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    _spinner.color = AniSecondaryTextColor();
    _spinner.hidesWhenStopped = YES;
    [self.view addSubview:_spinner];

    _state_label = [UILabel new];
    _state_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    _state_label.textColor = AniSecondaryTextColor();
    _state_label.textAlignment = NSTextAlignmentCenter;
    _state_label.numberOfLines = 0;
    _state_label.hidden = YES;
    [self.view addSubview:_state_label];

    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    _tabs_view.translatesAutoresizingMaskIntoConstraints = NO;
    _table_view.translatesAutoresizingMaskIntoConstraints = NO;
    _spinner.translatesAutoresizingMaskIntoConstraints = NO;
    _state_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_title_label.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:6],
        [_title_label.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [_title_label.trailingAnchor constraintLessThanOrEqualToAnchor:self.view.trailingAnchor constant:-16],
        [_title_label.heightAnchor constraintEqualToConstant:32],

        [_tabs_view.topAnchor constraintEqualToAnchor:_title_label.bottomAnchor constant:6],
        [_tabs_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [_tabs_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [_tabs_view.heightAnchor constraintEqualToConstant:44],

        [_table_view.topAnchor constraintEqualToAnchor:_tabs_view.bottomAnchor constant:6],
        [_table_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_table_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_table_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],

        [_spinner.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_spinner.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor constant:-20],

        [_state_label.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor constant:-20],
        [_state_label.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:32],
        [_state_label.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-32]
    ]];

    [self reloadFeed];
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.navigationController.viewControllers.firstObject == self) {
        [self.navigationController setNavigationBarHidden:YES animated:NO];
    }
}
-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.navigationController.viewControllers.firstObject == self) {
        [self.navigationController setNavigationBarHidden:NO animated:NO];
    }
}

-(void)onRefreshControl {
    [self reloadFeed];
}

-(void)updateState {
    if (_loading) {
        _state_label.hidden = YES;
        return;
    }
    if (_articles.empty()) {
        _state_label.hidden = NO;
        _state_label.text = _load_failed ? NSLocalizedString(@"app.feed.load_error", @"") : NSLocalizedString(@"app.feed.empty", @"");
    } else {
        _state_label.hidden = YES;
    }
}

-(void)reloadFeed {
    _generation++;
    _pending_reload = NO;
    _articles.clear();
    _is_end = NO;
    _load_failed = NO;
    _loaded_once = YES;
    [_refresh_control endRefreshing];
    [_table_view reloadData];
    [self updateState];
    if (_loading) {
        _pending_reload = YES;
        return;
    }
    [self loadPageWithReset:YES];
}

-(void)loadPageWithReset:(BOOL)reset {
    if (_loading) return;
    _loading = YES;
    _load_failed = NO;
    NSUInteger generation = _generation;
    NSInteger tab = _selected_tab;
    if (_articles.empty()) {
        [_spinner startAnimating];
    }
    _state_label.hidden = YES;

    __block std::vector<anixart::Article::Ptr> page_items;
    __block BOOL end = NO;
    __weak auto weak_self = self;
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        if (generation != self->_generation) return NO;
        if (reset) {
            self->_pages = std::make_unique<AniFeedArticlesPages>(
                api->get_session(), api->get_token(), 0, tab != 0
            );
            if (!self->_pages) {
                end = YES;
                return YES;
            }
            page_items = self->_pages->get();
        } else {
            if (!self->_pages || self->_pages->is_end()) {
                end = YES;
                return YES;
            }
            page_items = self->_pages->next();
        }
        end = !self->_pages || self->_pages->is_end() || page_items.empty();
        return YES;
    } completion:^(BOOL errored) {
        FeedViewController* strong_self = weak_self;
        if (!strong_self) return;
        strong_self->_loading = NO;
        [strong_self->_spinner stopAnimating];
        [strong_self->_refresh_control endRefreshing];
        if (generation != strong_self->_generation) {
            if (strong_self->_pending_reload) {
                strong_self->_pending_reload = NO;
                [strong_self loadPageWithReset:YES];
            }
            return;
        }
        if (errored || (page_items.empty() && reset)) {
            if (errored) {
                strong_self->_load_failed = YES;
            }
            strong_self->_is_end = YES;
            [strong_self updateState];
            return;
        }
        if (strong_self->_articles.empty()) {
            strong_self->_articles = page_items;
        } else {
            strong_self->_articles.insert(strong_self->_articles.end(), page_items.begin(), page_items.end());
        }
        strong_self->_is_end = end;
        [strong_self->_table_view reloadData];
        [strong_self updateState];
    }];
}

-(NSInteger)tableView:(UITableView*)table_view numberOfRowsInSection:(NSInteger)section {
    return (NSInteger)_articles.size();
}

-(UITableViewCell*)tableView:(UITableView*)table_view cellForRowAtIndexPath:(NSIndexPath*)index_path {
    AniArticleCell* cell = [table_view dequeueReusableCellWithIdentifier:@"AniArticleCell" forIndexPath:index_path];
    if (index_path.row < 0 || index_path.row >= (NSInteger)_articles.size()) return cell;
    anixart::Article::Ptr article = _articles[index_path.row];
    anixart::Channel::Ptr channel = article ? article->channel : nullptr;
    [cell configureWithArticle:article];
    __weak auto weak_self = self;
    cell.onSubscribe = ^{
        FeedViewController* strong_self = weak_self;
        if (!strong_self || !channel) return;
        [strong_self toggleSubscribeForChannel:channel];
    };
    cell.onVote = ^(NSInteger value) {
        FeedViewController* strong_self = weak_self;
        if (!strong_self || !article) return;
        [strong_self voteArticle:article value:(int32_t)value];
    };
    return cell;
}

-(void)scrollViewDidScroll:(UIScrollView*)scroll_view {
    if (_loading || _is_end || _articles.empty() || scroll_view != _table_view) return;
    CGFloat threshold = scroll_view.contentSize.height - scroll_view.bounds.size.height * 1.5;
    if (threshold < 0) threshold = 0;
    if (scroll_view.contentOffset.y > threshold) {
        [self loadPageWithReset:NO];
    }
}

-(void)toggleSubscribeForChannel:(anixart::Channel::Ptr)channel {
    if (!channel) return;
    bool subscribe = !channel->is_subscribed;
    anixart::ChannelID channel_id = channel->id;
    __weak auto weak_self = self;
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        if (subscribe) {
            api->articles().subscribe_to_channel(channel_id);
        } else {
            api->articles().unsubscribe_to_channel(channel_id);
        }
        return YES;
    } completion:^(BOOL errored) {
        if (errored) return;
        channel->is_subscribed = subscribe;
        FeedViewController* strong_self = weak_self;
        if (!strong_self) return;
        [strong_self->_table_view reloadData];
    }];
}

-(void)voteArticle:(anixart::Article::Ptr)article value:(int32_t)value {
    if (!article) return;
    int32_t old_vote = article->vote;
    int32_t new_vote = (old_vote == value) ? 0 : value;
    anixart::ArticleID article_id = article->id;
    __weak auto weak_self = self;
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        api->articles().vote_article(article_id, new_vote);
        return YES;
    } completion:^(BOOL errored) {
        if (errored) return;
        article->vote = new_vote;
        article->vote_count += new_vote - old_vote;
        FeedViewController* strong_self = weak_self;
        if (!strong_self) return;
        [strong_self->_table_view reloadData];
    }];
}

@end
