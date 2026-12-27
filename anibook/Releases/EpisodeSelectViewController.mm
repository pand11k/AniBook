//
//  EpisodeSelectViewController.m
//  anibook
//
//  Created by Toilettrauma on 30.09.2024.
//

#import "EpisodeSelectViewController.h"
#import "LibanixartApi.h"
#import "AppColor.h"
#import "StringCvt.h"
#import "PlayerViewController.h"
#import "LoadableView.h"
#import "AniUIShared.h"

@interface EpisodeViewCell : UITableViewCell
@property(nonatomic, retain) UIView* card_view;
@property(nonatomic, retain) UIView* play_container;
@property(nonatomic, retain) UIImageView* play_view;
@property(nonatomic, retain) UILabel* name_label;
@property(nonatomic, retain) UIImageView* watched_image_view;

+(NSString*)getIndentifier;

-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuse_identifier;

-(void)setName:(NSString*)name;
-(void)setWatchedStatus:(BOOL)is_wached;
@end

@interface EpisodeSelectViewController () {
    anixart::ReleaseID _release_id;
    anixart::EpisodeTypeID _type_id;
    anixart::EpisodeSourceID _source_id;
    std::vector<anixart::Episode::Ptr> _episodes;
}
@property(nonatomic, retain) NSString* type_name;
@property(nonatomic, retain) NSString* source_name;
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

@property(nonatomic, retain) PlayerController* player_controller;
@end

@implementation EpisodeViewCell

+(NSString*)getIndentifier {
    return @"EpisodeViewCell";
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
    _card_view.layer.cornerRadius = 15;
    _card_view.clipsToBounds = YES;
    [self.contentView addSubview:_card_view];

    _play_container = [UIView new];
    _play_container.translatesAutoresizingMaskIntoConstraints = NO;
    _play_container.layer.cornerRadius = 11;
    _play_container.clipsToBounds = YES;
    [_card_view addSubview:_play_container];

    _play_view = [UIImageView new];
    _play_view.image = AniSymbol(@"play.fill", 14, UIImageSymbolWeightSemibold);
    _play_view.contentMode = UIViewContentModeScaleAspectFit;
    _play_view.translatesAutoresizingMaskIntoConstraints = NO;
    [_play_container addSubview:_play_view];

    _name_label = [UILabel new];
    _name_label.font = [UIFont systemFontOfSize:15.5 weight:UIFontWeightMedium];
    _name_label.numberOfLines = 2;
    _name_label.lineBreakMode = NSLineBreakByTruncatingTail;
    _name_label.translatesAutoresizingMaskIntoConstraints = NO;
    [_card_view addSubview:_name_label];

    _watched_image_view = [UIImageView new];
    _watched_image_view.image = AniSymbol(@"eye.fill", 15, UIImageSymbolWeightMedium);
    _watched_image_view.contentMode = UIViewContentModeScaleAspectFit;
    _watched_image_view.hidden = YES;
    _watched_image_view.translatesAutoresizingMaskIntoConstraints = NO;
    [_card_view addSubview:_watched_image_view];

    [NSLayoutConstraint activateConstraints:@[
        [_card_view.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:4],
        [_card_view.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
        [_card_view.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
        [_card_view.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-4],

        [_play_container.leadingAnchor constraintEqualToAnchor:_card_view.leadingAnchor constant:10],
        [_play_container.centerYAnchor constraintEqualToAnchor:_card_view.centerYAnchor],
        [_play_container.widthAnchor constraintEqualToConstant:36],
        [_play_container.heightAnchor constraintEqualToConstant:36],

        [_play_view.centerXAnchor constraintEqualToAnchor:_play_container.centerXAnchor],
        [_play_view.centerYAnchor constraintEqualToAnchor:_play_container.centerYAnchor],
        [_play_view.widthAnchor constraintEqualToConstant:18],
        [_play_view.heightAnchor constraintEqualToConstant:18],

        [_name_label.leadingAnchor constraintEqualToAnchor:_play_container.trailingAnchor constant:12],
        [_name_label.centerYAnchor constraintEqualToAnchor:_card_view.centerYAnchor],
        [_name_label.trailingAnchor constraintLessThanOrEqualToAnchor:_watched_image_view.leadingAnchor constant:-8],

        [_watched_image_view.trailingAnchor constraintEqualToAnchor:_card_view.trailingAnchor constant:-14],
        [_watched_image_view.centerYAnchor constraintEqualToAnchor:_card_view.centerYAnchor],
        [_watched_image_view.widthAnchor constraintEqualToConstant:20],
        [_watched_image_view.heightAnchor constraintEqualToConstant:20]
    ]];
}
-(void)setupLayout {
    _card_view.backgroundColor = AniCardColor();
    _play_container.backgroundColor = AniPillColor();
    _play_view.tintColor = AniCoralColor();
    _name_label.textColor = AniTextColor();
    _watched_image_view.tintColor = AniCoralColor();
}

-(void)setName:(NSString*)name {
    _name_label.text = name;
}

-(void)setWatchedStatus:(BOOL)is_wached {
    _watched_image_view.hidden = !is_wached;
}

@end

@implementation EpisodeSelectViewController

-(instancetype)initWithReleaseID:(anixart::ReleaseID)release_id typeID:(anixart::EpisodeTypeID)type_id typeName:(NSString*)type_name sourceID:(anixart::EpisodeSourceID)source_id sourceName:(NSString*) source_name {
    self = [super init];
    
    _release_id = release_id;
    _type_id = type_id;
    _type_name = type_name;
    _source_id = source_id;
    _source_name = source_name;
    _api_proxy = [LibanixartApi sharedInstance];
    
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    
    [self preSetup];
    [self preSetupLayout];
    [self loadEpisodes];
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
    self.navigationItem.title = NSLocalizedString(@"app.episode_select.nav_item.title", "");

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
    _title_label.text = NSLocalizedString(@"app.episode_select.nav_item.title", "");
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
    _hero_title_label.numberOfLines = 1;
    _hero_title_label.lineBreakMode = NSLineBreakByTruncatingTail;
    _hero_title_label.translatesAutoresizingMaskIntoConstraints = NO;
    [_hero_card addSubview:_hero_title_label];

    _hero_subtitle_label = [UILabel new];
    _hero_subtitle_label.text = _source_name;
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
    [_table_view registerClass:EpisodeViewCell.class forCellReuseIdentifier:[EpisodeViewCell getIndentifier]];
    _table_view.dataSource = self;
    _table_view.delegate = self;
    _table_view.backgroundColor = [UIColor clearColor];
    _table_view.separatorStyle = UITableViewCellSeparatorStyleNone;
    _table_view.showsVerticalScrollIndicator = NO;
    _table_view.contentInset = UIEdgeInsetsMake(4, 0, 24, 0);
    _table_view.rowHeight = 68;

    NSUInteger count = _episodes.size();
    _hero_subtitle_label.text = [NSString stringWithFormat:@"%@ \u2022 %lu %@", _source_name, (unsigned long)count, NSLocalizedString(@"app.type_select.cell.ep_count.name", "")];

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

-(void)loadEpisodes {
    [_loadable_view startLoading];
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        self->_episodes = api->episodes().get_release_episodes(self->_release_id, self->_type_id, self->_source_id, anixart::Episode::Sort::FromLeast);
        return NO;
    } completion:^(BOOL errored) {
        [self->_loadable_view endLoadingWithErrored:errored];
        if (!errored) {
            [self setup];
        }
    }];
}

-(NSInteger)tableView:(UITableView *)table_view numberOfRowsInSection:(NSInteger)section {
    return _episodes.size();
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 68;
}
-(UITableViewCell *)tableView:(UITableView *)table_view cellForRowAtIndexPath:(NSIndexPath *)index_path {
    EpisodeViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[EpisodeViewCell getIndentifier] forIndexPath:index_path];
    NSInteger index = [index_path item];
    anixart::Episode::Ptr episode = _episodes[index];
    
    [cell setName:TO_NSSTRING(episode->name)];
    [cell setWatchedStatus:episode->is_watched];

    return cell;
}

-(UISwipeActionsConfiguration *)tableView:(UITableView *)table_view trailingSwipeActionsConfigurationForRowAtIndexPath:(NSIndexPath *)index_path {
    NSInteger index = [index_path item];
    
    UIContextualAction* download_action = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:nil handler:^(UIContextualAction *action, UIView *source_view, void (^completion_handler)(BOOL actionPerformed)) {
        [self cellDownloadButtonActionPressed:index_path];
        completion_handler(true);
    }];
    download_action.backgroundColor = AniCoralColor();
    download_action.image = AniSymbol(@"arrow.down.to.line", 18, UIImageSymbolWeightSemibold);
    UIContextualAction* change_viewed_action = [UIContextualAction contextualActionWithStyle:UIContextualActionStyleNormal title:nil handler:^(UIContextualAction *action, UIView *source_view, void (^completion_handler)(BOOL actionPerformed)) {
        [self cellChangeViewedActionPressed:index_path];
        completion_handler(true);
    }];
    change_viewed_action.backgroundColor = AniSecondaryTextColor();
    if (!_episodes[index]->is_watched) {
        change_viewed_action.image = AniSymbol(@"eye", 18, UIImageSymbolWeightSemibold);
    } else {
        change_viewed_action.image = AniSymbol(@"eye.slash", 18, UIImageSymbolWeightSemibold);
    }
    
    return [UISwipeActionsConfiguration configurationWithActions:@[
        download_action,
        change_viewed_action
    ]];
}

-(void)tableView:(UITableView *)table_view didSelectRowAtIndexPath:(NSIndexPath *)index_path {
    NSInteger index = [index_path item];
    EpisodeViewCell* cell = (EpisodeViewCell*)[table_view cellForRowAtIndexPath:index_path];
    [table_view deselectRowAtIndexPath:index_path animated:YES];
    
    anixart::Episode::Ptr episode = _episodes[index];
    [[PlayerController sharedInstance] playWithReleaseID:_release_id sourceID:_source_id position:episode->position autoShow:YES completion:^(BOOL errored){
        if (errored) {
            return;
        }
        /* pre set just for instant UI update. Then update to real state */
        episode->is_watched = YES;
        [cell setWatchedStatus:YES];
        
        [self->_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
            api->episodes().add_watched_episode(self->_release_id, self->_source_id, episode->position);
            return YES;
        } withUICompletion:^{
            episode->is_watched = YES;
            [cell setWatchedStatus:YES];
        }];
    }];
}

-(void)cellDownloadButtonActionPressed:(NSIndexPath*)index_path {
    NSLog(@"cellDownloadButtonActionPressed:%@", index_path);
}
-(void)cellChangeViewedActionPressed:(NSIndexPath*)index_path {
    NSInteger index = [index_path item];
    EpisodeViewCell* cell = (EpisodeViewCell*)[_table_view cellForRowAtIndexPath:index_path];
    anixart::Episode::Ptr episode = _episodes[index];
    
    BOOL to_set_watched = !_episodes[index]->is_watched;
    /* pre set just for instant UI update. Then update to real state */
    episode->is_watched = to_set_watched;
    [cell setWatchedStatus:to_set_watched];
    
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        if (to_set_watched) {
            api->episodes().add_watched_episode(self->_release_id, self->_source_id, episode->position);
        } else {
            api->episodes().remove_watched_episode(self->_release_id, self->_source_id, episode->position);
        }
        return YES;
    } withUICompletion:^{
        episode->is_watched = to_set_watched;
        [cell setWatchedStatus:to_set_watched];
    }];
}

@end
