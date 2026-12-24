//
//  FeedViewController.mm
//  anibook
//
//  Anixart-style "Лента" (own profile) tab.
//

#import <Foundation/Foundation.h>
#import "FeedViewController.h"
#import "AppColor.h"
#import "AniUIShared.h"
#import "LibanixartApi.h"
#import "AppDataController.h"
#import "SharedRunningData.h"
#import "StringCvt.h"
#import "TimeCvt.h"
#import "LoadableView.h"
#import "ProfileListsView.h"
#import "ProfileListsPageViewController.h"
#import "SettingsViewController.h"
#import "ProfileFriendsViewController.h"
#import "ReleasesViewController.h"
#import "CollectionsCollectionViewController.h"
#import "ReleaseViewController.h"

@interface AniDonutView : UIView
@property(nonatomic) NSInteger watching;
@property(nonatomic) NSInteger plan;
@property(nonatomic) NSInteger watched;
@property(nonatomic) NSInteger holdon;
@property(nonatomic) NSInteger dropped;
@end

@implementation AniDonutView

-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    self.backgroundColor = [UIColor clearColor];
    self.contentMode = UIViewContentModeRedraw;
    return self;
}
-(void)setWatching:(NSInteger)watching {
    _watching = watching;
    [self setNeedsDisplay];
}
-(void)setPlan:(NSInteger)plan {
    _plan = plan;
    [self setNeedsDisplay];
}
-(void)setWatched:(NSInteger)watched {
    _watched = watched;
    [self setNeedsDisplay];
}
-(void)setHoldon:(NSInteger)holdon {
    _holdon = holdon;
    [self setNeedsDisplay];
}
-(void)setDropped:(NSInteger)dropped {
    _dropped = dropped;
    [self setNeedsDisplay];
}
-(void)drawRect:(CGRect)rect {
    CGContextRef ctx = UIGraphicsGetCurrentContext();
    CGFloat size = MIN(rect.size.width, rect.size.height);
    if (size <= 0) return;
    CGPoint center = CGPointMake(CGRectGetMidX(rect), CGRectGetMidY(rect) + 18);
    CGFloat radius = size / 2.0 - 22;
    CGFloat line_width = 13.0;
    CGFloat start_angle = M_PI * 0.78;
    CGFloat total_angle = M_PI * 1.44;

    NSArray<NSNumber*>* counts = @[@(self.watching), @(self.plan), @(self.watched), @(self.holdon), @(self.dropped)];
    NSArray<UIColor*>* colors = @[
        [ProfileListsView getColorForListStatus:anixart::Profile::ListStatus::Watching],
        [ProfileListsView getColorForListStatus:anixart::Profile::ListStatus::Plan],
        [ProfileListsView getColorForListStatus:anixart::Profile::ListStatus::Watched],
        [ProfileListsView getColorForListStatus:anixart::Profile::ListStatus::HoldOn],
        [ProfileListsView getColorForListStatus:anixart::Profile::ListStatus::Dropped]
    ];
    double total = 0;
    for (NSNumber* count in counts) total += MAX(0, count.integerValue);
    if (total <= 0) {
        total = 1;
    }

    CGFloat gap = 0.045;
    CGFloat available = total_angle - gap * (counts.count - 1);
    CGFloat angle = start_angle;
    for (NSUInteger i = 0; i < counts.count; i++) {
        double value = MAX(0, counts[i].integerValue);
        if (value <= 0) continue;
        CGFloat sweep = (value / total) * available;
        CGContextSetLineWidth(ctx, line_width);
        CGContextSetLineCap(ctx, kCGLineCapRound);
        CGContextSetStrokeColorWithColor(ctx, [colors[i] CGColor]);
        CGContextAddArc(ctx, center.x, center.y, radius, angle, angle + sweep, 0);
        CGContextStrokePath(ctx);
        angle += sweep + gap;
    }

    NSInteger real_total = self.watching + self.plan + self.watched + self.holdon + self.dropped;
    NSString* total_text = [NSString stringWithFormat:@"%ld", (long)real_total];
    NSMutableParagraphStyle* style = [NSMutableParagraphStyle new];
    style.alignment = NSTextAlignmentCenter;
    NSDictionary* attrs = @{
        NSFontAttributeName: [UIFont systemFontOfSize:30 weight:UIFontWeightBold],
        NSForegroundColorAttributeName: AniTextColor(),
        NSParagraphStyleAttributeName: style
    };
    [total_text drawInRect:CGRectMake(0, center.y - 34, rect.size.width, 36) withAttributes:attrs];

    NSDictionary* sub_attrs = @{
        NSFontAttributeName: [UIFont systemFontOfSize:12.5 weight:UIFontWeightRegular],
        NSForegroundColorAttributeName: AniSecondaryTextColor(),
        NSParagraphStyleAttributeName: style
    };
    [@"релизов" drawInRect:CGRectMake(0, center.y + 2, rect.size.width, 18) withAttributes:sub_attrs];
}
@end

@interface FeedViewController () {
    anixart::Profile::Ptr _profile;
}
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, retain) UIScrollView* scroll_view;
@property(nonatomic, retain) UIStackView* content_stack;
@property(nonatomic, retain) AniTopBarView* top_bar;
@property(nonatomic, retain) UIView* cover_view;
@property(nonatomic, retain) CAGradientLayer* cover_gradient;
@property(nonatomic, retain) UIView* header_container;
@property(nonatomic, retain) UIView* avatar_container;
@property(nonatomic, retain) LoadableImageView* avatar_view;
@property(nonatomic, retain) UILabel* username_label;
@property(nonatomic, retain) UIImageView* verified_view;
@property(nonatomic, retain) UILabel* level_label;
@property(nonatomic, retain) UILabel* register_label;
@property(nonatomic, retain) UILabel* role_label;
@property(nonatomic, retain) UILabel* friends_label;
@property(nonatomic, retain) AniChipsView* stats_chips;
@property(nonatomic, retain) UIButton* pin_button;
@property(nonatomic, retain) UILabel* watched_episodes_value;
@property(nonatomic, retain) UILabel* watch_time_value;
@property(nonatomic, retain) UILabel* friends_value;
@property(nonatomic, retain) UILabel* comments_value;
@property(nonatomic, retain) AniDonutView* donut_view;
@property(nonatomic, retain) UIStackView* legend_stack;
@end

@implementation FeedViewController

-(instancetype)init {
    self = [super init];
    _api_proxy = [LibanixartApi sharedInstance];
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = AniSurfaceColor();
    [self setup];
    [self setupLayout];
}
-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.navigationController.viewControllers.firstObject == self) {
        [self.navigationController setNavigationBarHidden:YES animated:NO];
    }
    [self loadProfile];
}
-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.navigationController.viewControllers.firstObject == self) {
        [self.navigationController setNavigationBarHidden:NO animated:NO];
    }
}

-(void)setup {
    _scroll_view = [UIScrollView new];
    _scroll_view.showsVerticalScrollIndicator = NO;
    _scroll_view.alwaysBounceVertical = YES;
    _scroll_view.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    [self.view addSubview:_scroll_view];

    _content_stack = [UIStackView new];
    _content_stack.axis = UILayoutConstraintAxisVertical;
    _content_stack.alignment = UIStackViewAlignmentFill;
    _content_stack.spacing = 14;
    _content_stack.layoutMargins = UIEdgeInsetsZero;
    [_scroll_view addSubview:_content_stack];

    // Cover
    _cover_view = [UIView new];
    _cover_view.clipsToBounds = YES;
    _cover_gradient = [CAGradientLayer layer];
    _cover_gradient.colors = @[
        (id)[UIColor colorWithRed:0xf2/255.0 green:0x6a/255.0 blue:0x4c/255.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0xf0/255.0 green:0x4e/255.0 blue:0x6e/255.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0x9a/255.0 green:0x6a/255.0 blue:0xd8/255.0 alpha:1.0].CGColor
    ];
    _cover_gradient.startPoint = CGPointMake(0, 0);
    _cover_gradient.endPoint = CGPointMake(1, 1);
    [_cover_view.layer addSublayer:_cover_gradient];

    UIImageView* cover_logo = [UIImageView new];
    cover_logo.image = [UIImage imageNamed:@"LogoAnixart"];
    cover_logo.contentMode = UIViewContentModeScaleAspectFit;
    cover_logo.alpha = 0.35;
    [_cover_view addSubview:cover_logo];
    cover_logo.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [cover_logo.centerYAnchor constraintEqualToAnchor:_cover_view.centerYAnchor],
        [cover_logo.trailingAnchor constraintEqualToAnchor:_cover_view.trailingAnchor constant:-26],
        [cover_logo.widthAnchor constraintEqualToConstant:116],
        [cover_logo.heightAnchor constraintEqualToConstant:116]
    ]];

    UIButton* search_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [search_button setImage:AniSymbol(@"magnifyingglass", 19, UIImageSymbolWeightSemibold) forState:UIControlStateNormal];
    search_button.tintColor = [UIColor whiteColor];
    search_button.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.22];
    search_button.layer.cornerRadius = 19;
    [search_button addTarget:self action:@selector(onSearchButtonTapped) forControlEvents:UIControlEventTouchUpInside];
    [_cover_view addSubview:search_button];
    search_button.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [search_button.topAnchor constraintEqualToAnchor:_cover_view.topAnchor constant:56],
        [search_button.trailingAnchor constraintEqualToAnchor:_cover_view.trailingAnchor constant:-16],
        [search_button.widthAnchor constraintEqualToConstant:38],
        [search_button.heightAnchor constraintEqualToConstant:38]
    ]];

    // Header (avatar + name + actions)
    UIButton* back_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [back_button setImage:AniSymbol(@"chevron.left", 19, UIImageSymbolWeightSemibold) forState:UIControlStateNormal];
    back_button.tintColor = [UIColor whiteColor];
    back_button.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.22];
    back_button.layer.cornerRadius = 19;
    [back_button addTarget:self action:@selector(onBackTapped) forControlEvents:UIControlEventTouchUpInside];
    [_cover_view addSubview:back_button];
    back_button.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [back_button.topAnchor constraintEqualToAnchor:_cover_view.topAnchor constant:56],
        [back_button.leadingAnchor constraintEqualToAnchor:_cover_view.leadingAnchor constant:16],
        [back_button.widthAnchor constraintEqualToConstant:38],
        [back_button.heightAnchor constraintEqualToConstant:38]
    ]];

    _header_container = [UIView new];
    _header_container.backgroundColor = AniCardColor();
    _header_container.layer.cornerRadius = 24;
    _header_container.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;

    _avatar_container = [UIView new];
    _avatar_container.backgroundColor = AniCardColor();
    _avatar_container.layer.cornerRadius = 50;
    _avatar_container.layer.borderWidth = 5.0;
    _avatar_container.layer.borderColor = [AniCardColor() CGColor];
    _avatar_container.clipsToBounds = YES;

    _avatar_view = [LoadableImageView new];
    _avatar_view.contentMode = UIViewContentModeScaleAspectFill;
    _avatar_view.clipsToBounds = YES;
    [_avatar_container addSubview:_avatar_view];

    UIView* online_dot = [UIView new];
    online_dot.backgroundColor = [UIColor colorWithRed:0x2f/255.0 green:0xb3/255.0 blue:0x66/255.0 alpha:1.0];
    online_dot.layer.cornerRadius = 8;
    online_dot.layer.borderWidth = 2.5;
    online_dot.layer.borderColor = [AniCardColor() CGColor];
    [_header_container addSubview:_avatar_container];
    [_header_container addSubview:online_dot];

    _username_label = [UILabel new];
    _username_label.font = [UIFont systemFontOfSize:22 weight:UIFontWeightBold];
    _username_label.textColor = AniTextColor();
    _username_label.lineBreakMode = NSLineBreakByTruncatingTail;
    _username_label.text = @"...";

    _verified_view = [UIImageView new];
    _verified_view.image = AniSymbol(@"checkmark.seal.fill", 18, UIImageSymbolWeightSemibold);
    _verified_view.tintColor = [UIColor colorWithRed:0x3f/255.0 green:0x9b/255.0 blue:0xf0/255.0 alpha:1.0];
    _verified_view.hidden = YES;
    _verified_view.contentMode = UIViewContentModeScaleAspectFit;

    UIStackView* name_row = [[UIStackView alloc] initWithArrangedSubviews:@[_username_label, _verified_view]];
    name_row.axis = UILayoutConstraintAxisHorizontal;
    name_row.alignment = UIStackViewAlignmentCenter;
    name_row.spacing = 5;
    [_header_container addSubview:name_row];

    _level_label = [UILabel new];
    _level_label.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightSemibold];
    _level_label.textColor = [UIColor colorWithRed:0x4c/255.0 green:0xa8/255.0 blue:0x5a/255.0 alpha:1.0];
    _level_label.textAlignment = NSTextAlignmentCenter;
    _level_label.backgroundColor = [UIColor colorWithRed:0xe8/255.0 green:0xf6/255.0 blue:0xe9/255.0 alpha:1.0];
    _level_label.layer.cornerRadius = 9;
    _level_label.clipsToBounds = YES;
    _level_label.text = @"5";

    _register_label = [UILabel new];
    _register_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    _register_label.textColor = AniSecondaryTextColor();
    _register_label.text = @"";

    UIStackView* level_row = [[UIStackView alloc] initWithArrangedSubviews:@[_level_label, _register_label]];
    level_row.axis = UILayoutConstraintAxisHorizontal;
    level_row.alignment = UIStackViewAlignmentCenter;
    level_row.spacing = 6;
    [_header_container addSubview:level_row];

    _role_label = [UILabel new];
    _role_label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    _role_label.textColor = AniSecondaryTextColor();
    _role_label.textAlignment = NSTextAlignmentCenter;
    _role_label.text = @"";
    [_header_container addSubview:_role_label];

    UIButton* friends_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [friends_button setImage:AniSymbol(@"person.2.fill", 15, UIImageSymbolWeightSemibold) forState:UIControlStateNormal];
    [friends_button setTitle:@" Друзья" forState:UIControlStateNormal];
    [friends_button setTitleColor:AniTextColor() forState:UIControlStateNormal];
    friends_button.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    friends_button.tintColor = AniCoralColor();
    friends_button.backgroundColor = [UIColor clearColor];
    friends_button.contentEdgeInsets = UIEdgeInsetsMake(0, 8, 0, 8);
    [friends_button addTarget:self action:@selector(onFriendsTapped) forControlEvents:UIControlEventTouchUpInside];
    _friends_label = friends_button.titleLabel;
    friends_button.tag = 0x46454431;
    [_header_container addSubview:friends_button];

    UIButton* edit_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [edit_button setTitle:NSLocalizedString(@"app.feed.edit_profile", "") forState:UIControlStateNormal];
    [edit_button setImage:AniSymbol(@"pencil", 15, UIImageSymbolWeightSemibold) forState:UIControlStateNormal];
    [edit_button setTitleColor:AniTextColor() forState:UIControlStateNormal];
    edit_button.tintColor = AniTextColor();
    edit_button.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    edit_button.backgroundColor = AniSurfaceColor();
    edit_button.layer.cornerRadius = 23;
    edit_button.imageEdgeInsets = UIEdgeInsetsMake(0, -6, 0, 6);
    [edit_button addTarget:self action:@selector(onEditTapped) forControlEvents:UIControlEventTouchUpInside];
    [_header_container addSubview:edit_button];

    UIButton* more_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [more_button setImage:AniSymbol(@"ellipsis", 18, UIImageSymbolWeightSemibold) forState:UIControlStateNormal];
    more_button.tintColor = AniTextColor();
    more_button.backgroundColor = AniSurfaceColor();
    more_button.layer.cornerRadius = 23;
    [more_button addTarget:self action:@selector(onMoreTapped) forControlEvents:UIControlEventTouchUpInside];
    [_header_container addSubview:more_button];

    name_row.translatesAutoresizingMaskIntoConstraints = NO;
    level_row.translatesAutoresizingMaskIntoConstraints = NO;
    _avatar_container.translatesAutoresizingMaskIntoConstraints = NO;
    _avatar_view.translatesAutoresizingMaskIntoConstraints = NO;
    online_dot.translatesAutoresizingMaskIntoConstraints = NO;
    _username_label.translatesAutoresizingMaskIntoConstraints = NO;
    _verified_view.translatesAutoresizingMaskIntoConstraints = NO;
    _level_label.translatesAutoresizingMaskIntoConstraints = NO;
    _register_label.translatesAutoresizingMaskIntoConstraints = NO;
    _role_label.translatesAutoresizingMaskIntoConstraints = NO;
    friends_button.translatesAutoresizingMaskIntoConstraints = NO;
    edit_button.translatesAutoresizingMaskIntoConstraints = NO;
    more_button.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_avatar_container.topAnchor constraintEqualToAnchor:_header_container.topAnchor constant:-50],
        [_avatar_container.centerXAnchor constraintEqualToAnchor:_header_container.centerXAnchor],
        [_avatar_container.widthAnchor constraintEqualToConstant:100],
        [_avatar_container.heightAnchor constraintEqualToConstant:100],

        [_avatar_view.topAnchor constraintEqualToAnchor:_avatar_container.topAnchor],
        [_avatar_view.leadingAnchor constraintEqualToAnchor:_avatar_container.leadingAnchor],
        [_avatar_view.trailingAnchor constraintEqualToAnchor:_avatar_container.trailingAnchor],
        [_avatar_view.bottomAnchor constraintEqualToAnchor:_avatar_container.bottomAnchor],

        [online_dot.centerXAnchor constraintEqualToAnchor:_avatar_container.trailingAnchor constant:-8],
        [online_dot.centerYAnchor constraintEqualToAnchor:_avatar_container.bottomAnchor constant:-8],
        [online_dot.widthAnchor constraintEqualToConstant:16],
        [online_dot.heightAnchor constraintEqualToConstant:16],

        [name_row.topAnchor constraintEqualToAnchor:_avatar_container.bottomAnchor constant:10],
        [name_row.centerXAnchor constraintEqualToAnchor:_header_container.centerXAnchor],
        [name_row.leadingAnchor constraintGreaterThanOrEqualToAnchor:_header_container.leadingAnchor constant:20],
        [name_row.trailingAnchor constraintLessThanOrEqualToAnchor:_header_container.trailingAnchor constant:-20],
        [_username_label.heightAnchor constraintEqualToConstant:28],
        [_verified_view.widthAnchor constraintEqualToConstant:18],
        [_verified_view.heightAnchor constraintEqualToConstant:18],

        [level_row.topAnchor constraintEqualToAnchor:name_row.bottomAnchor constant:8],
        [level_row.centerXAnchor constraintEqualToAnchor:_header_container.centerXAnchor],
        [_level_label.widthAnchor constraintGreaterThanOrEqualToConstant:28],
        [_level_label.heightAnchor constraintEqualToConstant:20],

        [_role_label.topAnchor constraintEqualToAnchor:level_row.bottomAnchor constant:6],
        [_role_label.centerXAnchor constraintEqualToAnchor:_header_container.centerXAnchor],
        [_role_label.leadingAnchor constraintGreaterThanOrEqualToAnchor:_header_container.leadingAnchor constant:20],
        [_role_label.trailingAnchor constraintLessThanOrEqualToAnchor:_header_container.trailingAnchor constant:-20],

        [friends_button.topAnchor constraintEqualToAnchor:_role_label.bottomAnchor constant:6],
        [friends_button.centerXAnchor constraintEqualToAnchor:_header_container.centerXAnchor],
        [friends_button.heightAnchor constraintEqualToConstant:34],

        [edit_button.topAnchor constraintEqualToAnchor:friends_button.bottomAnchor constant:8],
        [edit_button.leadingAnchor constraintEqualToAnchor:_header_container.leadingAnchor constant:16],
        [edit_button.heightAnchor constraintEqualToConstant:46],
        [edit_button.trailingAnchor constraintEqualToAnchor:more_button.leadingAnchor constant:-10],

        [more_button.centerYAnchor constraintEqualToAnchor:edit_button.centerYAnchor],
        [more_button.trailingAnchor constraintEqualToAnchor:_header_container.trailingAnchor constant:-16],
        [more_button.widthAnchor constraintEqualToConstant:46],
        [more_button.heightAnchor constraintEqualToConstant:46],

        [edit_button.bottomAnchor constraintEqualToAnchor:_header_container.bottomAnchor constant:-16]
    ]];

    // Stats card
    UIView* stats_card = [UIView new];
    stats_card.backgroundColor = AniCardColor();
    stats_card.layer.cornerRadius = 20;
    stats_card.layer.shadowColor = [UIColor blackColor].CGColor;
    stats_card.layer.shadowOpacity = 0.06;
    stats_card.layer.shadowRadius = 12;
    stats_card.layer.shadowOffset = CGSizeMake(0, 4);

    _stats_chips = [[AniChipsView alloc] initWithTitles:@[
        NSLocalizedString(@"app.feed.stats_tab", ""),
        NSLocalizedString(@"app.feed.votes_tab", ""),
        NSLocalizedString(@"app.feed.collections_tab", "")
    ]];
    __weak auto weak_self = self;
    _stats_chips.onSelectionChanged = ^(NSInteger index) {
        [weak_self onStatsTabSelected:index];
    };
    [stats_card addSubview:_stats_chips];

    _pin_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_pin_button setImage:AniSymbol(@"pin", 17, UIImageSymbolWeightMedium) forState:UIControlStateNormal];
    _pin_button.tintColor = AniSecondaryTextColor();
    _pin_button.backgroundColor = AniSurfaceColor();
    _pin_button.layer.cornerRadius = 15;
    [_pin_button addTarget:self action:@selector(onPinTapped) forControlEvents:UIControlEventTouchUpInside];
    [stats_card addSubview:_pin_button];

    UIStackView* stats_rows = [UIStackView new];
    stats_rows.axis = UILayoutConstraintAxisVertical;
    stats_rows.spacing = 0;
    [stats_card addSubview:stats_rows];

    UIView* row1 = [self makeStatRowWithTitle:NSLocalizedString(@"app.feed.watched_episodes", "") value_label:& _watched_episodes_value];
    UIView* row2 = [self makeStatRowWithTitle:NSLocalizedString(@"app.feed.watch_time", "") value_label:& _watch_time_value];
    UIView* row3 = [self makeStatRowWithTitle:NSLocalizedString(@"app.profile.stats_block.friend_count.name", "") value_label:& _friends_value];
    UIView* row4 = [self makeStatRowWithTitle:NSLocalizedString(@"app.feed.comments", "") value_label:& _comments_value];
    for (UIView* row in @[row1, row2, row3, row4]) {
        [stats_rows addArrangedSubview:row];
    }

    _stats_chips.translatesAutoresizingMaskIntoConstraints = NO;
    _pin_button.translatesAutoresizingMaskIntoConstraints = NO;
    stats_rows.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_stats_chips.topAnchor constraintEqualToAnchor:stats_card.topAnchor constant:12],
        [_stats_chips.leadingAnchor constraintEqualToAnchor:stats_card.leadingAnchor],
        [_stats_chips.trailingAnchor constraintEqualToAnchor:_pin_button.leadingAnchor constant:-8],
        [_stats_chips.heightAnchor constraintEqualToConstant:36],

        [_pin_button.centerYAnchor constraintEqualToAnchor:_stats_chips.centerYAnchor],
        [_pin_button.trailingAnchor constraintEqualToAnchor:stats_card.trailingAnchor constant:-16],
        [_pin_button.widthAnchor constraintEqualToConstant:32],
        [_pin_button.heightAnchor constraintEqualToConstant:32],

        [stats_rows.topAnchor constraintEqualToAnchor:_stats_chips.bottomAnchor constant:8],
        [stats_rows.leadingAnchor constraintEqualToAnchor:stats_card.leadingAnchor constant:18],
        [stats_rows.trailingAnchor constraintEqualToAnchor:stats_card.trailingAnchor constant:-18],
        [stats_rows.bottomAnchor constraintEqualToAnchor:stats_card.bottomAnchor constant:-10]
    ]];

    // Lists card
    UIView* lists_card = [UIView new];
    lists_card.backgroundColor = AniCardColor();
    lists_card.layer.cornerRadius = 20;
    lists_card.layer.shadowColor = [UIColor blackColor].CGColor;
    lists_card.layer.shadowOpacity = 0.06;
    lists_card.layer.shadowRadius = 12;
    lists_card.layer.shadowOffset = CGSizeMake(0, 4);

    UILabel* lists_title = [UILabel new];
    lists_title.text = NSLocalizedString(@"app.feed.in_lists", "");
    lists_title.font = [UIFont systemFontOfSize:19 weight:UIFontWeightBold];
    lists_title.textColor = AniTextColor();
    [lists_card addSubview:lists_title];

    _donut_view = [AniDonutView new];
    [lists_card addSubview:_donut_view];

    _legend_stack = [UIStackView new];
    _legend_stack.axis = UILayoutConstraintAxisVertical;
    _legend_stack.spacing = 6;
    [lists_card addSubview:_legend_stack];
    for (NSNumber* status_number in @[
        @((NSInteger)anixart::Profile::ListStatus::Watching),
        @((NSInteger)anixart::Profile::ListStatus::Plan),
        @((NSInteger)anixart::Profile::ListStatus::Watched),
        @((NSInteger)anixart::Profile::ListStatus::HoldOn),
        @((NSInteger)anixart::Profile::ListStatus::Dropped)
    ]) {
        [_legend_stack addArrangedSubview:[self makeLegendRowForStatus:(anixart::Profile::ListStatus)status_number.integerValue]];
    }

    lists_title.translatesAutoresizingMaskIntoConstraints = NO;
    _donut_view.translatesAutoresizingMaskIntoConstraints = NO;
    _legend_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [lists_title.topAnchor constraintEqualToAnchor:lists_card.topAnchor constant:16],
        [lists_title.leadingAnchor constraintEqualToAnchor:lists_card.leadingAnchor constant:18],
        [lists_title.trailingAnchor constraintLessThanOrEqualToAnchor:lists_card.trailingAnchor constant:-18],

        [_donut_view.topAnchor constraintEqualToAnchor:lists_title.bottomAnchor constant:6],
        [_donut_view.centerXAnchor constraintEqualToAnchor:lists_card.centerXAnchor],
        [_donut_view.widthAnchor constraintEqualToConstant:170],
        [_donut_view.heightAnchor constraintEqualToConstant:170],

        [_legend_stack.topAnchor constraintEqualToAnchor:_donut_view.bottomAnchor constant:8],
        [_legend_stack.leadingAnchor constraintEqualToAnchor:lists_card.leadingAnchor constant:22],
        [_legend_stack.trailingAnchor constraintEqualToAnchor:lists_card.trailingAnchor constant:-22],
        [_legend_stack.bottomAnchor constraintEqualToAnchor:lists_card.bottomAnchor constant:-16]
    ]];

    [_content_stack addArrangedSubview:_cover_view];
    [_content_stack addArrangedSubview:_header_container];
    [_content_stack addArrangedSubview:[self wrapWithHorizontalInset:stats_card]];
    [_content_stack addArrangedSubview:[self wrapWithHorizontalInset:lists_card]];

    [_content_stack setCustomSpacing:0 afterView:_cover_view];
    [_content_stack setCustomSpacing:8 afterView:_header_container];
}

-(UIView*)wrapWithHorizontalInset:(UIView*)view {
    UIView* wrapper = [UIView new];
    [wrapper addSubview:view];
    view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [view.topAnchor constraintEqualToAnchor:wrapper.topAnchor],
        [view.bottomAnchor constraintEqualToAnchor:wrapper.bottomAnchor],
        [view.leadingAnchor constraintEqualToAnchor:wrapper.leadingAnchor constant:16],
        [view.trailingAnchor constraintEqualToAnchor:wrapper.trailingAnchor constant:-16]
    ]];
    return wrapper;
}

-(UIView*)makeStatRowWithTitle:(NSString*)title value_label:(UILabel* __strong*)out_value_label {
    UIView* row = [UIView new];
    UILabel* title_label = [UILabel new];
    title_label.text = title;
    title_label.font = [UIFont systemFontOfSize:14.5 weight:UIFontWeightRegular];
    title_label.textColor = AniSecondaryTextColor();

    UILabel* value_label = [UILabel new];
    value_label.font = [UIFont systemFontOfSize:15.5 weight:UIFontWeightSemibold];
    value_label.textColor = AniTextColor();
    value_label.textAlignment = NSTextAlignmentRight;
    value_label.text = @"—";
    *out_value_label = value_label;

    UIView* separator = [UIView new];
    separator.backgroundColor = [AniSurfaceColor() colorWithAlphaComponent:0.7];

    [row addSubview:title_label];
    [row addSubview:value_label];
    [row addSubview:separator];

    title_label.translatesAutoresizingMaskIntoConstraints = NO;
    value_label.translatesAutoresizingMaskIntoConstraints = NO;
    separator.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [row.heightAnchor constraintEqualToConstant:40],
        [title_label.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [title_label.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [value_label.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [value_label.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [value_label.leadingAnchor constraintGreaterThanOrEqualToAnchor:title_label.trailingAnchor constant:8],
        [separator.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [separator.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [separator.bottomAnchor constraintEqualToAnchor:row.bottomAnchor],
        [separator.heightAnchor constraintEqualToConstant:1.0 / UIScreen.mainScreen.scale]
    ]];
    return row;
}

-(UIView*)makeLegendRowForStatus:(anixart::Profile::ListStatus)status {
    UIView* row = [UIView new];
    UIView* dot = [UIView new];
    dot.backgroundColor = [ProfileListsView getColorForListStatus:status];
    dot.layer.cornerRadius = 5;

    UILabel* name = [UILabel new];
    name.text = [ProfileListsView getListStatusName:status];
    name.font = [UIFont systemFontOfSize:14.5 weight:UIFontWeightMedium];
    name.textColor = AniSecondaryTextColor();

    UILabel* count = [UILabel new];
    count.font = [UIFont systemFontOfSize:15 weight:UIFontWeightBold];
    count.textColor = AniTextColor();
    count.textAlignment = NSTextAlignmentRight;
    count.tag = 0x4C535400 | (NSInteger)status;
    count.text = @"0";

    [row addSubview:dot];
    [row addSubview:name];
    [row addSubview:count];
    dot.translatesAutoresizingMaskIntoConstraints = NO;
    name.translatesAutoresizingMaskIntoConstraints = NO;
    count.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [row.heightAnchor constraintEqualToConstant:28],
        [dot.leadingAnchor constraintEqualToAnchor:row.leadingAnchor],
        [dot.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [dot.widthAnchor constraintEqualToConstant:10],
        [dot.heightAnchor constraintEqualToConstant:10],
        [name.leadingAnchor constraintEqualToAnchor:dot.trailingAnchor constant:9],
        [name.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [count.trailingAnchor constraintEqualToAnchor:row.trailingAnchor],
        [count.centerYAnchor constraintEqualToAnchor:row.centerYAnchor],
        [count.leadingAnchor constraintGreaterThanOrEqualToAnchor:name.trailingAnchor constant:8]
    ]];
    return row;
}

-(void)setupLayout {
    _scroll_view.translatesAutoresizingMaskIntoConstraints = NO;
    _content_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_scroll_view.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [_scroll_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_scroll_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_scroll_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],

        [_content_stack.topAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.topAnchor],
        [_content_stack.leadingAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.leadingAnchor],
        [_content_stack.trailingAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.trailingAnchor],
        [_content_stack.bottomAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.bottomAnchor constant:-24],
        [_content_stack.widthAnchor constraintEqualToAnchor:_scroll_view.frameLayoutGuide.widthAnchor],

        [_cover_view.heightAnchor constraintEqualToConstant:196]
    ]];

}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _cover_gradient.frame = _cover_view.bounds;
    _avatar_view.layer.cornerRadius = _avatar_view.bounds.size.width / 2.0;
    [_donut_view setNeedsDisplay];
}

-(void)loadProfile {
    __weak auto weak_self = self;
    [[SharedRunningData sharedInstance] asyncGetMyProfile:^(anixart::Profile::Ptr profile) {
        if (!profile) return;
        dispatch_async(dispatch_get_main_queue(), ^{
            [weak_self applyProfile:profile];
        });
    }];
}

-(void)applyProfile:(anixart::Profile::Ptr)profile {
    _profile = profile;
    NSURL* avatar_url = [NSURL URLWithString:TO_NSSTRING(profile->avatar_url)];
    if (avatar_url) {
        [_avatar_view tryLoadImageWithURL:avatar_url];
    }
    _username_label.text = TO_NSSTRING(profile->username);
    _verified_view.hidden = !profile->is_verified;

    if (profile->privilege_level != anixart::Profile::PrivilegeLevel::None) {
        _level_label.text = [NSString stringWithFormat:@"%d", static_cast<int>(profile->privilege_level)];
        _level_label.hidden = NO;
    } else {
        _level_label.hidden = YES;
    }

    NSDateFormatter* formatter = [NSDateFormatter new];
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"ru_RU"];
    formatter.dateFormat = @"d MMM yyyy";
    NSString* date_string = [formatter stringFromDate:anix_time_point_to_nsdate(profile->register_date)];
    _register_label.text = [NSString stringWithFormat:@"• %@", [NSString stringWithFormat:NSLocalizedString(@"app.feed.on_project_since", ""), date_string ?: @""]];

    if (!profile->roles.empty()) {
        anixart::Role::Ptr role = profile->roles[0];
        _role_label.text = TO_NSSTRING(role->name);
        NSString* color_string = TO_NSSTRING(role->color);
        if (color_string.length > 0) {
            unsigned int color_value = 0;
            NSScanner* scanner = [NSScanner scannerWithString:[color_string stringByReplacingOccurrencesOfString:@"#" withString:@""]];
            if ([scanner scanHexInt:&color_value]) {
                _role_label.textColor = [UIColor colorWithRed:((color_value >> 16) & 0xFF) / 255.0
                                                        green:((color_value >> 8) & 0xFF) / 255.0
                                                         blue:(color_value & 0xFF) / 255.0
                                                        alpha:1.0];
            }
        }
    } else {
        _role_label.text = @"";
    }

    UIButton* friends_button = [_header_container viewWithTag:0x46454431];
    NSString* friends_count = [NSString stringWithFormat:NSLocalizedString(@"app.feed.friends_count", ""), profile->friend_count];
    [friends_button setTitle:[NSString stringWithFormat:@" %@", friends_count] forState:UIControlStateNormal];

    _watched_episodes_value.text = [NSString stringWithFormat:@"%d", profile->watched_episode_count];
    long long total_minutes = profile->watched_time.count();
    _watch_time_value.text = [NSString stringWithFormat:@"%lld ч %lld мин", total_minutes / 60, total_minutes % 60];
    _friends_value.text = [NSString stringWithFormat:@"%d", profile->friend_count];
    _comments_value.text = [NSString stringWithFormat:@"%d", profile->comment_count];

    _donut_view.watching = profile->watching_count;
    _donut_view.plan = profile->plan_count;
    _donut_view.watched = profile->watched_count;
    _donut_view.holdon = profile->hold_on_count;
    _donut_view.dropped = profile->dropped_count;

    NSDictionary* counts = @{
        @((NSInteger)anixart::Profile::ListStatus::Watching): @(profile->watching_count),
        @((NSInteger)anixart::Profile::ListStatus::Plan): @(profile->plan_count),
        @((NSInteger)anixart::Profile::ListStatus::Watched): @(profile->watched_count),
        @((NSInteger)anixart::Profile::ListStatus::HoldOn): @(profile->hold_on_count),
        @((NSInteger)anixart::Profile::ListStatus::Dropped): @(profile->dropped_count)
    };
    for (UIView* row in _legend_stack.arrangedSubviews) {
        for (UIView* subview in row.subviews) {
            if ([subview isKindOfClass:UILabel.class] && subview.tag >= 0x4C535400 && subview.tag < 0x4C535410) {
                NSInteger status = subview.tag & 0xF;
                NSNumber* value = counts[@(status)];
                ((UILabel*)subview).text = value ? [NSString stringWithFormat:@"%d", value.intValue] : @"0";
            }
        }
    }
}

-(void)onSearchButtonTapped {
    if (_onSearchTapped) _onSearchTapped();
}
-(void)onBackTapped {
    if (self.navigationController.viewControllers.count > 1) {
        [self.navigationController popViewControllerAnimated:YES];
    }
}
-(void)onFriendsTapped {
    if (!_profile) return;
    [self.navigationController pushViewController:[[ProfileFriendsViewController alloc] initWithProfileID:_profile->id isMyProfile:YES] animated:YES];
}
-(void)onEditTapped {
    [self.navigationController pushViewController:[SettingsViewController new] animated:YES];
}
-(void)onMoreTapped {
    UIAlertController* sheet = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    [sheet addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"app.settings.title", "") style:UIAlertActionStyleDefault handler:^(UIAlertAction* action) {
        [self.navigationController pushViewController:[SettingsViewController new] animated:YES];
    }]];
    [sheet addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"app.auth.action_ok", "") style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:sheet animated:YES completion:nil];
}
-(void)onPinTapped {
    _pin_button.tintColor = [_pin_button.tintColor isEqual:AniCoralColor()] ? AniSecondaryTextColor() : AniCoralColor();
}
-(void)onStatsTabSelected:(NSInteger)index {
    if (index == 0 || !_profile) return;
    if (index == 1) {
        [_stats_chips setSelectedIndex:0 animated:NO];
        [self.navigationController pushViewController:[[ReleasesViewController alloc] initWithPages:_api_proxy.api->releases().profile_voted_releases(_profile->id, anixart::Release::ByVoteSort::Descending, 0)] animated:YES];
    } else if (index == 2) {
        [_stats_chips setSelectedIndex:0 animated:NO];
        [self.navigationController pushViewController:[[CollectionsCollectionViewController alloc] initWithPages:_api_proxy.api->collections().profile_collections(_profile->id, 0) axis:UICollectionViewScrollDirectionVertical] animated:YES];
    }
}
@end
