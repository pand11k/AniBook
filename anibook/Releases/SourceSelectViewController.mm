//
//  SourceSelectViewController.m
//  anibook
//
//  Created by Toilettrauma on 30.09.2024.
//

#import "SourceSelectViewController.h"
#import "LibanixartApi.h"
#import "AppColor.h"
#import "StringCvt.h"
#import "EpisodeSelectViewController.h"
#import "LoadableView.h"
#import "AniUIShared.h"

@interface SourceViewCell : UITableViewCell
@property(nonatomic, retain) UIView* card_view;
@property(nonatomic, retain) UIView* icon_container;
@property(nonatomic, retain) UIImageView* icon_view;
@property(nonatomic, retain) UILabel* name_label;
@property(nonatomic, retain) UILabel* ep_count_label;
@property(nonatomic, retain) UIImageView* chevron_view;

+(NSString*)getIndentifier;

-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuse_identifier;

-(void)setName:(NSString*)name;
-(void)setEpisodesCount:(NSInteger)count;
@end

@interface SourceSelectViewController () {
    anixart::ReleaseID _release_id;
    anixart::EpisodeTypeID _type_id;
    std::vector<anixart::EpisodeSource::Ptr> _sources;
}
@property(nonatomic, retain) NSString* type_name;
@property(nonatomic, retain) LibanixartApi* api_proxy;
@property(nonatomic, retain) CAGradientLayer* header_gradient;
@property(nonatomic, retain) UIView* top_bar;
@property(nonatomic, retain) UIButton* back_button;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) UIView* hero_card;
@property(nonatomic, retain) AniVoiceoverLogoView* hero_logo;
@property(nonatomic, retain) UILabel* hero_title_label;
@property(nonatomic, retain) UILabel* hero_subtitle_label;
@property(nonatomic, retain) UITableView* table_view;
@property(nonatomic, retain) LoadableView* loadable_view;
@end

@implementation SourceViewCell

+(NSString*)getIndentifier {
    return @"SourceViewCell";
}
-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuse_identifier {
    self = [super initWithStyle:style reuseIdentifier:reuse_identifier];
    
    [self setup];
    [self setupLayout];
    
    return self;
}
-(void)setup {
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor clearColor];
    self.selectionStyle = UITableViewCellSelectionStyleNone;

    _card_view = [UIView new];
    _card_view.translatesAutoresizingMaskIntoConstraints = NO;
    _card_view.layer.cornerRadius = 16;
    _card_view.clipsToBounds = YES;
    [self.contentView addSubview:_card_view];

    _icon_container = [UIView new];
    _icon_container.translatesAutoresizingMaskIntoConstraints = NO;
    _icon_container.layer.cornerRadius = 12;
    _icon_container.clipsToBounds = YES;
    [_card_view addSubview:_icon_container];

    _icon_view = [UIImageView new];
    _icon_view.image = AniSymbol(@"play.rectangle.fill", 19, UIImageSymbolWeightSemibold);
    _icon_view.contentMode = UIViewContentModeScaleAspectFit;
    _icon_view.translatesAutoresizingMaskIntoConstraints = NO;
    [_icon_container addSubview:_icon_view];

    _name_label = [UILabel new];
    _name_label.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    _name_label.numberOfLines = 1;
    _name_label.lineBreakMode = NSLineBreakByTruncatingTail;

    _ep_count_label = [UILabel new];
    _ep_count_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];

    _chevron_view = [UIImageView new];
    _chevron_view.image = AniSymbol(@"chevron.right", 13, UIImageSymbolWeightSemibold);
    _chevron_view.contentMode = UIViewContentModeScaleAspectFit;

    [_card_view addSubview:_name_label];
    [_card_view addSubview:_ep_count_label];
    [_card_view addSubview:_chevron_view];

    _name_label.translatesAutoresizingMaskIntoConstraints = NO;
    _ep_count_label.translatesAutoresizingMaskIntoConstraints = NO;
    _chevron_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_card_view.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:5],
        [_card_view.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
        [_card_view.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
        [_card_view.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-5],

        [_icon_container.leadingAnchor constraintEqualToAnchor:_card_view.leadingAnchor constant:12],
        [_icon_container.centerYAnchor constraintEqualToAnchor:_card_view.centerYAnchor],
        [_icon_container.widthAnchor constraintEqualToConstant:42],
        [_icon_container.heightAnchor constraintEqualToConstant:42],

        [_icon_view.centerXAnchor constraintEqualToAnchor:_icon_container.centerXAnchor],
        [_icon_view.centerYAnchor constraintEqualToAnchor:_icon_container.centerYAnchor],
        [_icon_view.widthAnchor constraintEqualToConstant:22],
        [_icon_view.heightAnchor constraintEqualToConstant:22],

        [_name_label.topAnchor constraintEqualToAnchor:_card_view.topAnchor constant:13],
        [_name_label.leadingAnchor constraintEqualToAnchor:_icon_container.trailingAnchor constant:12],
        [_name_label.trailingAnchor constraintLessThanOrEqualToAnchor:_chevron_view.leadingAnchor constant:-8],

        [_ep_count_label.topAnchor constraintEqualToAnchor:_name_label.bottomAnchor constant:3],
        [_ep_count_label.leadingAnchor constraintEqualToAnchor:_name_label.leadingAnchor],
        [_ep_count_label.trailingAnchor constraintLessThanOrEqualToAnchor:_chevron_view.leadingAnchor constant:-8],

        [_chevron_view.trailingAnchor constraintEqualToAnchor:_card_view.trailingAnchor constant:-12],
        [_chevron_view.centerYAnchor constraintEqualToAnchor:_card_view.centerYAnchor],
        [_chevron_view.widthAnchor constraintEqualToConstant:16],
        [_chevron_view.heightAnchor constraintEqualToConstant:16]
    ]];
}
-(void)setupLayout {
    _card_view.backgroundColor = AniCardColor();
    _icon_container.backgroundColor = AniPillColor();
    _icon_view.tintColor = AniCoralColor();
    _name_label.textColor = AniTextColor();
    _ep_count_label.textColor = AniSecondaryTextColor();
    _chevron_view.tintColor = AniSecondaryTextColor();
}

-(void)setName:(NSString*)name {
    _name_label.text = name;
}
-(void)setEpisodesCount:(NSInteger)count {
    _ep_count_label.text = [NSString stringWithFormat:@"%ld %@", (long)count, NSLocalizedString(@"app.type_select.cell.ep_count.name", "")];
}

@end

@implementation SourceSelectViewController

-(instancetype)initWithReleaseID:(anixart::ReleaseID)release_id typeID:(anixart::EpisodeTypeID)type_id typeName:(NSString*)type_name {
    self = [super init];
    
    _release_id = release_id;
    _type_id = type_id;
    _type_name = type_name;
    _api_proxy = [LibanixartApi sharedInstance];
    
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    
    [self preSetup];
    [self preSetupLayout];
    [self loadSources];
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:NO];
}

-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:NO];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _header_gradient.frame = self.view.bounds;
}

-(void)traitCollectionDidChange:(UITraitCollection*)previous_trait_collection {
    [super traitCollectionDidChange:previous_trait_collection];
    AniApplyHeaderGradient(_header_gradient, self.traitCollection);
}

-(void)preSetup {
    self.navigationItem.title = NSLocalizedString(@"app.source_select.nav_item.title", "");

    _header_gradient = [CAGradientLayer layer];
    AniApplyHeaderGradient(_header_gradient, self.traitCollection);
    [self.view.layer insertSublayer:_header_gradient atIndex:0];

    _top_bar = [UIView new];
    _top_bar.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_top_bar];

    _back_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_back_button setImage:AniSymbol(@"chevron.left", 18, UIImageSymbolWeightSemibold) forState:UIControlStateNormal];
    _back_button.tintColor = AniTextColor();
    _back_button.backgroundColor = AniCardColor();
    _back_button.layer.cornerRadius = 19;
    _back_button.translatesAutoresizingMaskIntoConstraints = NO;
    [_back_button addTarget:self action:@selector(onBack) forControlEvents:UIControlEventTouchUpInside];
    [_top_bar addSubview:_back_button];

    _title_label = [UILabel new];
    _title_label.text = NSLocalizedString(@"app.source_select.nav_item.title", "");
    _title_label.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
    _title_label.textAlignment = NSTextAlignmentCenter;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    [_top_bar addSubview:_title_label];

    _hero_card = [UIView new];
    _hero_card.translatesAutoresizingMaskIntoConstraints = NO;
    _hero_card.layer.cornerRadius = 18;
    _hero_card.clipsToBounds = YES;
    [self.view addSubview:_hero_card];

    _hero_logo = [[AniVoiceoverLogoView alloc] initWithSize:44];
    [_hero_logo setVoiceName:_type_name];
    [_hero_card addSubview:_hero_logo];

    _hero_title_label = [UILabel new];
    _hero_title_label.text = _type_name;
    _hero_title_label.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
    _hero_title_label.translatesAutoresizingMaskIntoConstraints = NO;
    [_hero_card addSubview:_hero_title_label];

    _hero_subtitle_label = [UILabel new];
    _hero_subtitle_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    _hero_subtitle_label.translatesAutoresizingMaskIntoConstraints = NO;
    [_hero_card addSubview:_hero_subtitle_label];

    _loadable_view = [LoadableView new];
    _loadable_view.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_loadable_view];

    [NSLayoutConstraint activateConstraints:@[
        [_top_bar.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [_top_bar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_top_bar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_top_bar.heightAnchor constraintEqualToConstant:56],

        [_back_button.leadingAnchor constraintEqualToAnchor:_top_bar.leadingAnchor constant:16],
        [_back_button.centerYAnchor constraintEqualToAnchor:_top_bar.centerYAnchor],
        [_back_button.widthAnchor constraintEqualToConstant:38],
        [_back_button.heightAnchor constraintEqualToConstant:38],

        [_title_label.centerXAnchor constraintEqualToAnchor:_top_bar.centerXAnchor],
        [_title_label.centerYAnchor constraintEqualToAnchor:_top_bar.centerYAnchor],
        [_title_label.leadingAnchor constraintGreaterThanOrEqualToAnchor:_back_button.trailingAnchor constant:8],
        [_title_label.trailingAnchor constraintLessThanOrEqualToAnchor:_top_bar.trailingAnchor constant:-16],

        [_hero_card.topAnchor constraintEqualToAnchor:_top_bar.bottomAnchor constant:6],
        [_hero_card.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [_hero_card.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [_hero_card.heightAnchor constraintEqualToConstant:68],

        [_hero_logo.leadingAnchor constraintEqualToAnchor:_hero_card.leadingAnchor constant:12],
        [_hero_logo.centerYAnchor constraintEqualToAnchor:_hero_card.centerYAnchor],

        [_hero_title_label.topAnchor constraintEqualToAnchor:_hero_card.topAnchor constant:13],
        [_hero_title_label.leadingAnchor constraintEqualToAnchor:_hero_logo.trailingAnchor constant:12],
        [_hero_title_label.trailingAnchor constraintEqualToAnchor:_hero_card.trailingAnchor constant:-12],

        [_hero_subtitle_label.topAnchor constraintEqualToAnchor:_hero_title_label.bottomAnchor constant:3],
        [_hero_subtitle_label.leadingAnchor constraintEqualToAnchor:_hero_title_label.leadingAnchor],
        [_hero_subtitle_label.trailingAnchor constraintEqualToAnchor:_hero_card.trailingAnchor constant:-12],

        [_loadable_view.centerYAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.centerYAnchor],
        [_loadable_view.centerXAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.centerXAnchor]
    ]];
}

-(void)setup {
    _table_view = [UITableView new];
    [_table_view registerClass:SourceViewCell.class forCellReuseIdentifier:[SourceViewCell getIndentifier]];
    _table_view.dataSource = self;
    _table_view.delegate = self;
    _table_view.backgroundColor = [UIColor clearColor];
    _table_view.separatorStyle = UITableViewCellSeparatorStyleNone;
    _table_view.showsVerticalScrollIndicator = NO;
    _table_view.contentInset = UIEdgeInsetsMake(4, 0, 24, 0);
    _table_view.rowHeight = 78;

    _hero_subtitle_label.text = [NSString stringWithFormat:@"%ld %@", (long)_sources.size(), NSLocalizedString(@"app.source_select.nav_item.title", "")];

    [self.view addSubview:_table_view];
    
    _table_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_table_view.topAnchor constraintEqualToAnchor:_hero_card.bottomAnchor constant:4],
        [_table_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_table_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_table_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}

-(void)preSetupLayout {
    self.view.backgroundColor = [AppColorProvider backgroundColor];
    _title_label.textColor = AniTextColor();
    _hero_card.backgroundColor = AniCardColor();
    _hero_title_label.textColor = AniTextColor();
    _hero_subtitle_label.textColor = AniSecondaryTextColor();
}

-(void)setupLayout {
    _table_view.backgroundColor = [UIColor clearColor];
}

-(void)onBack {
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)loadSources {
    [_loadable_view startLoading];
    
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        self->_sources = api->episodes().get_release_sources(self->_release_id, self->_type_id);
        return NO;
    } completion:^(BOOL errored) {
        [self->_loadable_view endLoadingWithErrored:errored];
        if (!errored) {
            [self setup];
        }
    }];
}


-(NSInteger)tableView:(UITableView *)table_view numberOfRowsInSection:(NSInteger)section {
    return _sources.size();
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 78;
}
-(UITableViewCell *)tableView:(UITableView *)table_view cellForRowAtIndexPath:(NSIndexPath *)index_path {
    SourceViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[SourceViewCell getIndentifier] forIndexPath:index_path];
    NSInteger index = [index_path item];
    anixart::EpisodeSource::Ptr& source = _sources[index];
    
    [cell setName:TO_NSSTRING(source->name)];
    [cell setEpisodesCount:source->episodes_count];

    return cell;
}

-(void)tableView:(UITableView *)table_view didSelectRowAtIndexPath:(NSIndexPath *)index_path {
    [table_view deselectRowAtIndexPath:index_path animated:YES];
    NSInteger index = [index_path item];
    anixart::EpisodeSource::Ptr& source = _sources[index];
    
    [self.navigationController pushViewController:[[EpisodeSelectViewController alloc] initWithReleaseID:_release_id typeID:_type_id typeName:_type_name sourceID:source->id sourceName:TO_NSSTRING(source->name)] animated:NO];
}

@end
