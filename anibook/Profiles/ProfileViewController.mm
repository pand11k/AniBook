//
//  ProfileViewController.m
//  anibook
//
//  Created by Toilettrauma on 28.08.2024.
//

#import <Foundation/Foundation.h>
#import "ProfileViewController.h"
#import "AppColor.h"
#import "LoadableView.h"
#import "LibanixartApi.h"
#import "AppDataController.h"
#import "StringCvt.h"
#import "TimeCvt.h"
#import "ProfileListsView.h"
#import "DynamicTableView.h"
#import "ProfileFriendsViewController.h"
#import "ReleaseViewController.h"
#import "SharedRunningData.h"
#import "CommentsTableViewController.h"
#import "SegmentedPageViewController.h"
#import "CommentRepliesViewController.h"
#import "CollectionsCollectionViewController.h"
#import "ReleasesTableViewController.h"
#import "NamedSectionView.h"
#import "ReleasesHistoryTableViewController.h"
#import "CenteredCollectionViewFlowLayout.h"
#import "ReleasesVotesTableViewController.h"
#import "ReleasesViewController.h"
#import "ProfileListsPageViewController.h"
#import "NamedSectionsStackView.h"
#import "AniUIShared.h"
#import "SettingsProfileViewController.h"
#import "MainTabBarController.h"

@class ProfileStatsBlockView;
@class ProfileActionsView;
@class AniProfileListsCardView;

@protocol ProfileStatsBlockViewDelegate <NSObject>
-(void)didCommentsPressedForProfileStatsBlockView:(ProfileStatsBlockView*)profile_stats_block_view;
-(void)didVideosPressedForProfileStatsBlockView:(ProfileStatsBlockView*)profile_stats_block_view;
-(void)didCollectionsPressedForProfileStatsBlockView:(ProfileStatsBlockView*)profile_stats_block_view;
-(void)didFriendsPressedForProfileStatsBlockView:(ProfileStatsBlockView*)profile_stats_block_view;
@end

@protocol ProfileActionViewDelegate <NSObject>
-(void)didEditPressedForProfileActionsView:(ProfileActionsView*)profile_actions_view;
-(void)didMessagePressedForProfileActionsView:(ProfileActionsView*)profile_actions_view;
-(void)didAddToFriendsPressedForProfileActionsView:(ProfileActionsView*)profile_actions_view;
-(void)didRemoveFromFriendsPressedForProfileActionsView:(ProfileActionsView*)profile_actions_view;
-(void)didCancelFriendRequestPressedForProfileActionsView:(ProfileActionsView*)profile_actions_view;
-(void)didAcceptFriendRequestPressedForProfileActionsView:(ProfileActionsView*)profile_actions_view;
-(void)didRejectFriendRequestPressedForProfileActionsView:(ProfileActionsView*)profile_actions_view;
@end

@interface ProfileStatsButton : UIButton
@property(nonatomic, retain, readonly) NSString* name;
@property(nonatomic, readonly) NSInteger count;
@property(nonatomic, retain) UILabel* count_label;
@property(nonatomic, retain) UILabel* name_label;

-(instancetype)initWithName:(NSString*)name count:(NSInteger)count;
-(void)setCount:(NSInteger)count;
@end

@interface ProfileStatsBlockView : UIView {
    anixart::Profile::Ptr _profile;
}
@property(nonatomic, weak) id<ProfileStatsBlockViewDelegate> delegate;
@property(nonatomic, retain) UIStackView* stats_stack_view;
@property(nonatomic, retain) ProfileStatsButton* comment_count_stat_button;
@property(nonatomic, retain) ProfileStatsButton* video_count_stat_button;
@property(nonatomic, retain) ProfileStatsButton* collection_count_stat_button;
@property(nonatomic, retain) ProfileStatsButton* friend_count_stat_button;

-(instancetype)initWithProfile:(anixart::Profile::Ptr)profile;

-(void)setProfile:(anixart::Profile::Ptr)profile;
@end

@interface ProfileRolesViewCollectionViewCell : UICollectionViewCell
@property(nonatomic, retain) UILabel* name_label;

+(NSString*)getIdentifier;

-(void)setColor:(UIColor*)color;
-(void)setName:(NSString*)name;

@end

@interface ProfileRolesView : UIView <UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout> {
    anixart::Profile::Ptr _profile;
}
@property(nonatomic, retain) UICollectionView* roles_collection_view;

-(instancetype)initWithProfile:(anixart::Profile::Ptr)profile;

-(void)setProfile:(anixart::Profile::Ptr)profile;

@end

@interface ProfileActionsView : UIView {
    anixart::Profile::Ptr _profile;
    bool _is_my_profile;
    anixart::Profile::FriendStatus _friend_status;
}
@property(nonatomic, strong) AppDataController* app_data_controller;
@property(nonatomic, weak) id<ProfileActionViewDelegate> delegate;
@property(nonatomic, retain, readonly) NSArray<UIButton*>* action_buttons;
@property(nonatomic, retain) UIStackView* actions_stack_view;

-(instancetype)initWithProfile:(anixart::Profile::Ptr)profile isMyProfile:(BOOL)is_my_profile;

-(void)setProfile:(anixart::Profile::Ptr)profile isMyProfile:(BOOL)is_my_profile;
-(void)updateActions;
@end

@interface ReleasesVotesViewController : ReleasesViewController

@end

@interface ProfileWatchDynamicsViewCollectionViewCell : UICollectionViewCell
@property(nonatomic, retain) UILabel* count_label;
@property(nonatomic, retain) UIView* indicator_container_view;
@property(nonatomic, retain) UIView* indicator_wrapper_view;
@property(nonatomic, retain) UIView* indicator_view;
@property(nonatomic, retain) UILabel* time_label;
@property(nonatomic, retain) NSLayoutConstraint* indicator_height_constraint;

+(NSString*)getIdentifier;

-(void)setCount:(NSInteger)count totalCount:(NSInteger)total_count;
-(void)setTime:(NSString*)time;
@end

@interface ProfileWatchDynamicsView : UIView <UICollectionViewDataSource, UICollectionViewDelegate> {
    anixart::Profile::Ptr _profile;
    int64_t _max_dynamic_count;
}
@property(nonatomic, retain) UICollectionView* dynamics_collection_view;

-(instancetype)initWithProfile:(anixart::Profile::Ptr)profile;

-(void)setProfile:(anixart::Profile::Ptr)profile;
@end

@interface ProfileViewController () <ProfileStatsBlockViewDelegate, ProfileActionViewDelegate, CommentsTableViewControllerDelegate, LoadableViewDelegate> {
    anixart::ProfileID _profile_id;
    anixart::Profile::Ptr _profile;
    bool _is_my_profile;
}
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, strong) AppDataController* app_data_controller;
@property(nonatomic, retain) LoadableView* loading_view;
@property(nonatomic, retain) UIScrollView* scroll_view;
@property(nonatomic, retain) UIView* content_view;
@property(nonatomic, retain) UIRefreshControl* refresh_control;
@property(nonatomic) BOOL is_ui_inited;
@property(nonatomic, retain) CAGradientLayer* header_gradient;
@property(nonatomic, retain) UIButton* back_button;
@property(nonatomic, retain) UIButton* search_button;

@property(nonatomic, retain) UIView* sheet_view;
@property(nonatomic, retain) LoadableImageView* avatar_image_view;
@property(nonatomic, retain) UIView* online_dot_view;
@property(nonatomic, retain) UILabel* username_label;
@property(nonatomic, retain) UIImageView* verified_view;
@property(nonatomic, retain) UIButton* level_badge_view;
@property(nonatomic, retain) UILabel* level_label;
@property(nonatomic, retain) UILabel* join_label;
@property(nonatomic, retain) UILabel* roles_label;
@property(nonatomic, retain) UIStackView* friends_avatars_stack;
@property(nonatomic, retain) UILabel* friends_count_label;
@property(nonatomic, retain) UIStackView* actions_stack;
@property(nonatomic, retain) UIButton* edit_button;
@property(nonatomic, retain) UIButton* more_button;
@property(nonatomic, retain) ProfileActionsView* actions_view;
@property(nonatomic, retain) UIView* tabs_container;
@property(nonatomic, retain) NSArray<UIButton*>* tab_buttons;
@property(nonatomic) NSInteger selected_tab;
@property(nonatomic, retain) UIStackView* pages_stack;
@property(nonatomic, retain) UIView* stats_page;
@property(nonatomic, retain) UIView* votes_page;
@property(nonatomic, retain) UIStackView* votes_stack;
@property(nonatomic, retain) UIView* collections_page;
@property(nonatomic, retain) UILabel* collections_count_label;
@property(nonatomic, retain) AniProfileListsCardView* lists_card;
@property(nonatomic, retain) ProfileStatsBlockView* stats_view;
@property(nonatomic, retain) UIView* dynamics_card;
@property(nonatomic, retain) ProfileWatchDynamicsView* watch_dynamics_view;
@property(nonatomic, retain) NSArray<NSURL*>* friends_avatar_urls;
@end

@implementation ProfileStatsButton

-(instancetype)initWithName:(NSString*)name {
    self = [super init];
    
    _name = name;
    [self setup];
    [self setupLayout];
    
    return self;
}

-(instancetype)initWithName:(NSString*)name count:(NSInteger)count {
    self = [self initWithName:name];
    
    [self setCount:count];
    
    return self;
}

-(void)setup {
    _count_label = [UILabel new];
    _count_label.text = [@(_count) stringValue];
    _count_label.textAlignment = NSTextAlignmentCenter;
    _count_label.userInteractionEnabled = NO;
    _name_label = [UILabel new];
    _name_label.text = _name;
    _name_label.textAlignment = NSTextAlignmentCenter;
    _name_label.userInteractionEnabled = NO;
    _name_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    _count_label.font = [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold];
    _name_label.adjustsFontSizeToFitWidth = YES;
    _name_label.minimumScaleFactor = 0.75;
    
    [self addSubview:_count_label];
    [self addSubview:_name_label];
    
    _count_label.translatesAutoresizingMaskIntoConstraints = NO;
    _name_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_count_label.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_count_label.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_count_label.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        
        [_name_label.topAnchor constraintEqualToAnchor:_count_label.bottomAnchor constant:5],
        [_name_label.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_name_label.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_name_label.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor]
    ]];
}

-(void)setupLayout {
    self.backgroundColor = [AppColorProvider foregroundColor1];
    _count_label.textColor = [AppColorProvider textColor];
    _name_label.textColor = [AppColorProvider textSecondaryColor];
}

-(void)setCount:(NSInteger)count {
    _count_label.text = [@(count) stringValue];
}

@end

@implementation ProfileStatsBlockView

-(instancetype)init {
    self = [super init];
    
    [self setup];
    [self setupLayout];
    
    return self;
}

-(instancetype)initWithProfile:(anixart::Profile::Ptr)profile {
    self = [self init];
    
    [self setProfile:profile];
    
    return self;
}

-(void)setup {
    _stats_stack_view = [UIStackView new];
    _stats_stack_view.axis = UILayoutConstraintAxisHorizontal;
    _stats_stack_view.distribution = UIStackViewDistributionFillEqually;
    _stats_stack_view.spacing = 8;
    _stats_stack_view.alignment = UIStackViewAlignmentFill;
    
    _comment_count_stat_button = [[ProfileStatsButton alloc] initWithName:NSLocalizedString(@"app.profile.stats_block.comment_count.name", "")];
    [_comment_count_stat_button addTarget:self action:@selector(onCommentsStatButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    _comment_count_stat_button.layer.cornerRadius = 12;
    
    _video_count_stat_button = [[ProfileStatsButton alloc] initWithName:NSLocalizedString(@"app.profile.stats_block.video_count.name", "")];
    [_video_count_stat_button addTarget:self action:@selector(onVideosStatButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    _video_count_stat_button.layer.cornerRadius = 12;
    
    _collection_count_stat_button = [[ProfileStatsButton alloc] initWithName:NSLocalizedString(@"app.profile.stats_block.collection_count.name", "")];
    [_collection_count_stat_button addTarget:self action:@selector(onCollectionsStatButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    _collection_count_stat_button.layer.cornerRadius = 12;
    
    _friend_count_stat_button = [[ProfileStatsButton alloc] initWithName:NSLocalizedString(@"app.profile.stats_block.friend_count.name", "")];
    [_friend_count_stat_button addTarget:self action:@selector(onFriendsStatButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    _friend_count_stat_button.layer.cornerRadius = 12;
    
    [self addSubview:_stats_stack_view];
    [_stats_stack_view addArrangedSubview:_comment_count_stat_button];
    [_stats_stack_view addArrangedSubview:_video_count_stat_button];
    [_stats_stack_view addArrangedSubview:_collection_count_stat_button];
    [_stats_stack_view addArrangedSubview:_friend_count_stat_button];
    
    _stats_stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_stats_stack_view.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_stats_stack_view.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_stats_stack_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_stats_stack_view.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor],
    ]];
}
-(void)setupLayout {

}

-(void)setProfile:(anixart::Profile::Ptr)profile {
    _profile = profile;
    
    [_comment_count_stat_button setCount:_profile->comment_count];
    [_video_count_stat_button setCount:_profile->video_count];
    [_collection_count_stat_button setCount:_profile->collection_count];
    [_friend_count_stat_button setCount:_profile->friend_count];
}

-(IBAction)onCommentsStatButtonPressed:(UIButton*)sender {
    [_delegate didCommentsPressedForProfileStatsBlockView:self];
}
-(IBAction)onVideosStatButtonPressed:(UIButton*)sender {
    [_delegate didVideosPressedForProfileStatsBlockView:self];
}
-(IBAction)onCollectionsStatButtonPressed:(UIButton*)sender {
    [_delegate didCollectionsPressedForProfileStatsBlockView:self];
}
-(IBAction)onFriendsStatButtonPressed:(UIButton*)sender {
    [_delegate didFriendsPressedForProfileStatsBlockView:self];
}
@end

@implementation ProfileRolesViewCollectionViewCell

+(NSString*)getIdentifier {
    return @"ProfileRolesViewCollectionViewCell";
}

-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    
    [self setup];
    [self setupLayout];
    
    return self;
}
-(void)setup {
    self.contentView.clipsToBounds = YES;
    self.contentView.layer.cornerRadius = 8;
    
    _name_label = [UILabel new];
    
    [self.contentView addSubview:_name_label];
    
    _name_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_name_label.topAnchor constraintEqualToAnchor:self.contentView.layoutMarginsGuide.topAnchor],
        [_name_label.leadingAnchor constraintEqualToAnchor:self.contentView.layoutMarginsGuide.leadingAnchor],
        [_name_label.trailingAnchor constraintEqualToAnchor:self.contentView.layoutMarginsGuide.trailingAnchor],
        [_name_label.heightAnchor constraintEqualToAnchor:self.contentView.layoutMarginsGuide.heightAnchor],
        [_name_label.bottomAnchor constraintEqualToAnchor:self.contentView.layoutMarginsGuide.bottomAnchor]
    ]];
}
-(void)setupLayout {
    
}

-(void)setColor:(UIColor*)color {
    self.contentView.backgroundColor = color;
}
-(void)setName:(NSString*)name {
    _name_label.text = name;
}

-(UICollectionViewLayoutAttributes*)preferredLayoutAttributesFittingAttributes:(UICollectionViewLayoutAttributes *)layout_attributes {
    UICollectionViewLayoutAttributes* attributes = [super preferredLayoutAttributesFittingAttributes:layout_attributes];
    return attributes;
}

@end

@implementation ProfileRolesView

-(instancetype)init {
    self = [super init];
    
    [self setup];
    [self setupLayout];
    
    return self;
}

-(instancetype)initWithProfile:(anixart::Profile::Ptr)profile {
    self = [self init];
    
    [self setProfile:profile];
    
    return self;
}

-(void)setup {
    CenteredCollectionViewFlowLayout* layout = [CenteredCollectionViewFlowLayout new];
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.estimatedItemSize = UICollectionViewFlowLayoutAutomaticSize;
    _roles_collection_view = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    [_roles_collection_view registerClass:ProfileRolesViewCollectionViewCell.class forCellWithReuseIdentifier:[ProfileRolesViewCollectionViewCell getIdentifier]];
    _roles_collection_view.dataSource = self;
    _roles_collection_view.delegate = self;
    
    [self addSubview:_roles_collection_view];
    
    _roles_collection_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_roles_collection_view.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_roles_collection_view.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_roles_collection_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_roles_collection_view.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor],
    ]];
}
-(void)setupLayout {
    
}

-(UIColor*)getRoleColorFromHEX:(NSString*)hex_color_string {
    NSScanner* scanner = [NSScanner scannerWithString:hex_color_string];
    uint64_t hex_color;
    if (![scanner scanHexLongLong:&hex_color]) {
        return nil;
    }
    
    int red = (hex_color >> 16) & 0xFF;
    int green = (hex_color >> 8) & 0xFF;
    int blue = hex_color & 0xFF;
    return [UIColor colorWithRed:(red / 255.) green:(green / 255.) blue:(blue / 255.) alpha:1.0];
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collection_view {
    return 1;
}
-(NSInteger)collectionView:(UICollectionView *)collection_view numberOfItemsInSection:(NSInteger)section {
    if (!_profile) {
        return 0;
    }
    return _profile->roles.size();
}

// this prevents warnings about cells size
-(CGSize)collectionView:(UICollectionView *)collection_view layout:(UICollectionViewLayout *)collection_view_layout sizeForItemAtIndexPath:(NSIndexPath *)index_path {
    return CGSizeMake(collection_view.bounds.size.width, collection_view.bounds.size.height);
}

-(UICollectionViewCell*)collectionView:(UICollectionView *)collection_view cellForItemAtIndexPath:(NSIndexPath *)index_path {
    ProfileRolesViewCollectionViewCell* cell = [collection_view dequeueReusableCellWithReuseIdentifier:[ProfileRolesViewCollectionViewCell getIdentifier] forIndexPath:index_path];
    NSInteger index = index_path.row;
    anixart::Role::Ptr role = _profile->roles[index];
    
    [cell setColor:[self getRoleColorFromHEX:TO_NSSTRING(role->color)]];
    [cell setName:TO_NSSTRING(role->name)];
    
    return cell;
}

-(void)setProfile:(anixart::Profile::Ptr)profile {
    _profile = profile;
    [_roles_collection_view reloadData];
}

@end

@implementation ProfileActionsView

-(instancetype)init {
    self = [super init];
    
    _app_data_controller = [AppDataController sharedInstance];
    [self setup];
    [self setupLayout];
    
    return self;
}

-(instancetype)initWithProfile:(anixart::Profile::Ptr)profile isMyProfile:(BOOL)is_my_profile {
    self = [self init];
    
    [self setProfile:profile isMyProfile:is_my_profile];
    
    return self;
}

-(void)setup {
    _actions_stack_view = [UIStackView new];
    _actions_stack_view.axis = UILayoutConstraintAxisHorizontal;
    _actions_stack_view.distribution = UIStackViewDistributionFillEqually;
    _actions_stack_view.alignment = UIStackViewAlignmentFill;
    _actions_stack_view.spacing = 8;
    
    [self addSubview:_actions_stack_view];
    
    _actions_stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_actions_stack_view.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_actions_stack_view.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_actions_stack_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_actions_stack_view.heightAnchor constraintEqualToConstant:50],
        [_actions_stack_view.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor]
    ]];
}
-(void)setupLayout {
    [self setupActionsLayout];
}
-(void)setupActionsLayout {
    for (UIButton* button : _action_buttons) {
        button.backgroundColor = [AppColorProvider primaryColor];
    }
}

-(NSArray<UIButton*>*)makeActionButtons {
    if (_friend_status == anixart::Profile::FriendStatus::NotFriends) {
        UIButton* add_to_friends_button = [UIButton new];
        [add_to_friends_button setTitle:NSLocalizedString(@"app.profile.actions.add_to_friends_button.title", "") forState:UIControlStateNormal];
        [add_to_friends_button addTarget:self action:@selector(onAddToFriendsButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        add_to_friends_button.layer.cornerRadius = 8.0;
        return @[add_to_friends_button];
    }
    else if (_friend_status == anixart::Profile::FriendStatus::Friends) {
        // TODO: add message button. Maybe useless button? ;)
        UIButton* remove_from_friends_button = [UIButton new];
        [remove_from_friends_button setTitle:NSLocalizedString(@"app.profile.actions.remove_from_friends.title", "") forState:UIControlStateNormal];
        [remove_from_friends_button addTarget:self action:@selector(onRemoveFromFriendsButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        remove_from_friends_button.layer.cornerRadius = 8.0;
        return @[remove_from_friends_button];
    }
    else if (_friend_status == anixart::Profile::FriendStatus::SendedRequest) {
        UIButton* cancel_friend_request_button = [UIButton new];
        [cancel_friend_request_button setTitle:NSLocalizedString(@"app.profile.actions.cancel_friend_request_button.title", "") forState:UIControlStateNormal];
        [cancel_friend_request_button addTarget:self action:@selector(onCancelFriendRequestButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        cancel_friend_request_button.layer.cornerRadius = 8.0;
        return @[cancel_friend_request_button];
    }
    else if (_friend_status == anixart::Profile::FriendStatus::RecievedRequest) {
        UIButton* accept_friend_request_button = [UIButton new];
        [accept_friend_request_button setTitle:NSLocalizedString(@"app.profile.actions.accept_friend_request_button.title", "") forState:UIControlStateNormal];
        [accept_friend_request_button addTarget:self action:@selector(onAcceptFriendRequestButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        accept_friend_request_button.layer.cornerRadius = 8.0;
        UIButton* reject_friend_request_button = [UIButton new];
        [reject_friend_request_button setTitle:NSLocalizedString(@"app.profile.actions.reject_friend_request_button.title", "") forState:UIControlStateNormal];
        [reject_friend_request_button addTarget:self action:@selector(onRejectFriendRequestButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
        reject_friend_request_button.layer.cornerRadius = 8.0;
        return @[accept_friend_request_button, reject_friend_request_button];
    }
    return @[];
}

-(void)setProfile:(anixart::Profile::Ptr)profile isMyProfile:(BOOL)is_my_profile {
    _profile = profile;
    _is_my_profile = is_my_profile;
    [self setFriendStatus:_profile->get_friend_status_to([_app_data_controller getMyProfileID])];
}

-(void)setFriendStatus:(anixart::Profile::FriendStatus)friend_status {
    // TODO: just update buttons title and action
    _friend_status = friend_status;
    [self updateActions];
}

-(void)updateActions {
    if (_action_buttons) {
        for (UIButton* button : _action_buttons) {
            [button removeFromSuperview];
            [_actions_stack_view removeArrangedSubview:button];
        }
    }
    
    _action_buttons = [self makeActionButtons];
    for (UIButton* button : _action_buttons) {
        [_actions_stack_view addArrangedSubview:button];
    }
    [self setupActionsLayout];
}

-(IBAction)onEditButtonPressed:(UIButton*)sender {
    [_delegate didEditPressedForProfileActionsView:self];
}
-(IBAction)onAddToFriendsButtonPressed:(UIButton*)sender {
    [_delegate didAddToFriendsPressedForProfileActionsView:self];
}
-(IBAction)onRemoveFromFriendsButtonPressed:(UIButton*)sender {
    [_delegate didRemoveFromFriendsPressedForProfileActionsView:self];
}
-(IBAction)onCancelFriendRequestButtonPressed:(UIButton*)sender {
    [_delegate didCancelFriendRequestPressedForProfileActionsView:self];
}
-(IBAction)onAcceptFriendRequestButtonPressed:(UIButton*)sender {
    [_delegate didAcceptFriendRequestPressedForProfileActionsView:self];
}
-(IBAction)onRejectFriendRequestButtonPressed:(UIButton*)sender {
    [_delegate didRejectFriendRequestPressedForProfileActionsView:self];
}
@end

@implementation ReleasesVotesViewController

-(UIViewController<PageableDataProviderDelegate>*)getTableViewControllerWithDataProvider:(ReleasesPageableDataProvider*)data_provider {
    return [[ReleasesVotesTableViewController alloc] initWithTableView:[UITableView new] releasesPageableDataProvider:data_provider];
}

@end

@implementation ProfileWatchDynamicsViewCollectionViewCell

static const NSInteger PROFILE_WATCH_DYNAMICS_CELL_TIME_LABEL_HEIGHT = 30;
static const NSInteger PROFILE_WATCH_DYNAMICS_CELL_COUNT_LABEL_HEIGHT = 30;

+(NSString*)getIdentifier {
    return @"ProfileWatchDynamicsViewCollectionViewCell";
}
-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    
    [self setup];
    [self setupLayout];
    
    return self;
}
-(void)setup {
    _count_label = [UILabel new];
    _count_label.textAlignment = NSTextAlignmentCenter;
    
    _indicator_container_view = [UIView new];
    _indicator_container_view.clipsToBounds = YES;

    _indicator_view = [UIView new];
    _indicator_view.layer.cornerRadius = 8;
    _indicator_view.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
    
    _time_label = [UILabel new];
    _time_label.font = [UIFont systemFontOfSize:12];
    _time_label.transform = CGAffineTransformMakeRotation(-70 * (M_PI / 180));
    
    [self addSubview:_indicator_container_view];
    [self addSubview:_time_label];
    [self addSubview:_count_label];
    [_indicator_container_view addSubview:_indicator_view];
    
    _count_label.translatesAutoresizingMaskIntoConstraints = NO;
    _indicator_container_view.translatesAutoresizingMaskIntoConstraints = NO;
    _indicator_wrapper_view.translatesAutoresizingMaskIntoConstraints = NO;
    _indicator_view.translatesAutoresizingMaskIntoConstraints = NO;
    _time_label.translatesAutoresizingMaskIntoConstraints = NO;
    _indicator_height_constraint = nil;
    [NSLayoutConstraint activateConstraints:@[
        [_indicator_container_view.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor constant:(PROFILE_WATCH_DYNAMICS_CELL_COUNT_LABEL_HEIGHT + 5)], // + offset
        [_indicator_container_view.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_indicator_container_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_indicator_container_view.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor constant:-(PROFILE_WATCH_DYNAMICS_CELL_COUNT_LABEL_HEIGHT + 10)], // + top and bottom offset
        
        [_count_label.topAnchor constraintGreaterThanOrEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_count_label.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_count_label.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_count_label.bottomAnchor constraintEqualToAnchor:_indicator_view.topAnchor constant:-5],
        
        [_indicator_view.topAnchor constraintGreaterThanOrEqualToAnchor:_indicator_container_view.topAnchor],
        [_indicator_view.leadingAnchor constraintEqualToAnchor:_indicator_container_view.leadingAnchor],
        [_indicator_view.trailingAnchor constraintEqualToAnchor:_indicator_container_view.trailingAnchor],
        [_indicator_view.bottomAnchor constraintEqualToAnchor:_indicator_container_view.bottomAnchor],
        
        [_time_label.topAnchor constraintEqualToAnchor:_indicator_container_view.bottomAnchor constant:5],
        [_time_label.heightAnchor constraintEqualToConstant:PROFILE_WATCH_DYNAMICS_CELL_TIME_LABEL_HEIGHT],
        [_time_label.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor constant:-5]
    ]];
}
-(void)setupLayout {
    _count_label.textColor = [AppColorProvider textColor];
    _indicator_view.backgroundColor = [AppColorProvider primaryColor];
    _time_label.textColor = [AppColorProvider textSecondaryColor];
}

-(void)setCount:(NSInteger)count totalCount:(NSInteger)total_count {
    if (_indicator_height_constraint) {
        _indicator_height_constraint.active = NO;
    }
    _indicator_height_constraint = [_indicator_view.heightAnchor constraintEqualToAnchor:_indicator_container_view.heightAnchor multiplier:(static_cast<double>(count) / MAX(total_count, 1))];
    _indicator_height_constraint.active = YES;
    
    _count_label.text = [@(count) stringValue];
}
-(void)setTime:(NSString*)time {
    _time_label.text = time;
    [_time_label sizeToFit];
}

@end

@implementation ProfileWatchDynamicsView

static size_t PROFILE_WATCH_DYNAMICS_COLLECTION_VIEW_HEIGHT = 200;

-(instancetype)init {
    self = [super init];
    
    [self setup];
    [self setupLayout];
    
    return self;
}

-(instancetype)initWithProfile:(anixart::Profile::Ptr)profile {
    self = [self init];
    
    _profile = profile;
    [self calcMaxDynamicCount];
    
    return self;
}

-(void)setup {
    UICollectionViewFlowLayout* dynamics_collection_layout = [UICollectionViewFlowLayout new];
    dynamics_collection_layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    _dynamics_collection_view = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:dynamics_collection_layout];
    [_dynamics_collection_view registerClass:ProfileWatchDynamicsViewCollectionViewCell.class forCellWithReuseIdentifier:[ProfileWatchDynamicsViewCollectionViewCell getIdentifier]];
    _dynamics_collection_view.dataSource = self;
    _dynamics_collection_view.delegate = self;
    _dynamics_collection_view.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
    
    [self addSubview:_dynamics_collection_view];
    
    _dynamics_collection_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_dynamics_collection_view.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_dynamics_collection_view.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_dynamics_collection_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_dynamics_collection_view.heightAnchor constraintEqualToConstant:PROFILE_WATCH_DYNAMICS_COLLECTION_VIEW_HEIGHT],
        [_dynamics_collection_view.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor]
    ]];
}
-(void)setupLayout {
    
}

-(void)calcMaxDynamicCount {
    _max_dynamic_count = 0;
    for (anixart::ProfileWatchDynamic::Ptr watch_dynamic : _profile->watch_dynamics) {
        _max_dynamic_count = MAX(_max_dynamic_count, watch_dynamic->watched_count);
    }
}

-(void)setProfile:(anixart::Profile::Ptr)profile {
    _profile = profile;
    [self calcMaxDynamicCount];
    [_dynamics_collection_view reloadData];
}

-(NSInteger)collectionView:(UICollectionView *)collection_view numberOfItemsInSection:(NSInteger)section {
    if (!_profile) {
        return 0;
    }
    return _profile->watch_dynamics.size();
}
-(UIEdgeInsets)collectionView:(UICollectionView *)collection_view layout:(nonnull UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0, 10, 0, 10);
}

-(UICollectionViewCell*)collectionView:(UICollectionView *)collection_view cellForItemAtIndexPath:(NSIndexPath *)index_path {
    ProfileWatchDynamicsViewCollectionViewCell* cell = [collection_view dequeueReusableCellWithReuseIdentifier:[ProfileWatchDynamicsViewCollectionViewCell getIdentifier] forIndexPath:index_path];
    NSInteger index = _profile->watch_dynamics.size() - 1 - [index_path item]; // we want to get from end
    anixart::ProfileWatchDynamic::Ptr watch_dynamic = _profile->watch_dynamics[index];
    
    NSDateFormatter* date_formatter = [NSDateFormatter new];
    date_formatter.dateFormat = @"dd.MM";
    
    [cell setCount:watch_dynamic->watched_count totalCount:_max_dynamic_count];
    [cell setTime:[date_formatter stringFromDate:anix_time_point_to_nsdate(watch_dynamic->date)]];
    
    return cell;
}

-(CGSize)collectionView:(UICollectionView *)collection_view layout:(UICollectionViewLayout *)collection_view_layout sizeForItemAtIndexPath:(NSIndexPath *)index_path {
    return CGSizeMake(40, PROFILE_WATCH_DYNAMICS_COLLECTION_VIEW_HEIGHT);
}
@end

#pragma mark - Anixart profile card

@interface AniProfileArcView : UIView
@property(nonatomic, copy) NSArray<NSNumber*>* values;
@property(nonatomic, copy) NSArray<UIColor*>* colors;
@end

@implementation AniProfileArcView

-(void)setValues:(NSArray<NSNumber*>*)values {
    _values = values;
    [self setNeedsDisplay];
}
-(void)setColors:(NSArray<UIColor*>*)colors {
    _colors = colors;
    [self setNeedsDisplay];
}
-(void)drawRect:(CGRect)rect {
    [super drawRect:rect];
    CGFloat line_width = 11.0;
    CGFloat radius = MIN(rect.size.width / 2.0 - line_width, rect.size.height - line_width - 4.0);
    if (radius <= 0) return;
    CGPoint center = CGPointMake(CGRectGetMidX(rect), CGRectGetMaxY(rect) - 2.0);
    double total = 0.0;
    for (NSNumber* value in _values) {
        total += MAX(0.0, value.doubleValue);
    }
    if (total <= 0.0) return;
    CGFloat gap = 0.09;
    CGFloat start = M_PI;
    for (NSUInteger i = 0; i < _values.count; i++) {
        double value = MAX(0.0, _values[i].doubleValue);
        if (value <= 0.0) continue;
        CGFloat span = M_PI * (value / total);
        CGFloat a0 = start + gap / 2.0;
        CGFloat a1 = start + span - gap / 2.0;
        if (a1 > a0) {
            UIBezierPath* path = [UIBezierPath bezierPathWithArcCenter:center radius:radius startAngle:a0 endAngle:a1 clockwise:YES];
            path.lineWidth = line_width;
            path.lineCapStyle = kCGLineCapRound;
            UIColor* color = i < _colors.count ? _colors[i] : AniSecondaryTextColor();
            [color setStroke];
            [path stroke];
        }
        start += span;
    }
}
@end

@interface AniProfileListsCardView : UIView
@property(nonatomic, copy) void(^onInfoTapped)(void);
-(void)setProfile:(anixart::Profile::Ptr)profile;
@end

@implementation AniProfileListsCardView {
    AniProfileArcView* _arc_view;
    UILabel* _total_label;
    NSArray<UILabel*>* _count_labels;
}

static UIColor* AniProfileListColor(NSInteger index) {
    anixart::Profile::ListStatus status = anixart::Profile::ListStatus::Dropped;
    switch (index) {
        case 0: status = anixart::Profile::ListStatus::Watching; break;
        case 1: status = anixart::Profile::ListStatus::Plan; break;
        case 2: status = anixart::Profile::ListStatus::Watched; break;
        case 3: status = anixart::Profile::ListStatus::HoldOn; break;
        default: status = anixart::Profile::ListStatus::Dropped; break;
    }
    return [ProfileListsView getColorForListStatus:status];
}

static UIView* AniMakeListLegend(NSString* name, UIColor* color, UILabel** out_count_label) {
    UIView* item = [UIView new];
    UIView* dot = [UIView new];
    dot.backgroundColor = color;
    dot.layer.cornerRadius = 4;
    UILabel* name_label = [UILabel new];
    name_label.text = name;
    name_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    name_label.textColor = AniSecondaryTextColor();
    UILabel* count_label = [UILabel new];
    count_label.text = @"0";
    count_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    count_label.textColor = AniTextColor();
    UIStackView* stack = [[UIStackView alloc] initWithArrangedSubviews:@[dot, name_label, count_label]];
    stack.axis = UILayoutConstraintAxisHorizontal;
    stack.alignment = UIStackViewAlignmentCenter;
    stack.spacing = 6;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [item addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [dot.widthAnchor constraintEqualToConstant:8],
        [dot.heightAnchor constraintEqualToConstant:8],
        [stack.topAnchor constraintEqualToAnchor:item.topAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:item.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:item.leadingAnchor],
        [stack.trailingAnchor constraintLessThanOrEqualToAnchor:item.trailingAnchor],
        [item.heightAnchor constraintGreaterThanOrEqualToConstant:22]
    ]];
    if (out_count_label) *out_count_label = count_label;
    return item;
}

-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    self.backgroundColor = AniSurfaceColor();
    self.layer.cornerRadius = 16;
    self.clipsToBounds = YES;

    UILabel* title_label = [UILabel new];
    title_label.text = NSLocalizedString(@"app.profile.lists_card", @"");
    title_label.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
    title_label.textColor = AniTextColor();

    UIButton* info_button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration* info_config = [UIButtonConfiguration plainButtonConfiguration];
    info_config.image = AniSymbol(@"info.circle", 19, UIImageSymbolWeightMedium);
    info_config.baseForegroundColor = AniSecondaryTextColor();
    info_config.contentInsets = NSDirectionalEdgeInsetsMake(4, 4, 4, 4);
    info_button.configuration = info_config;
    [info_button addTarget:self action:@selector(onInfo) forControlEvents:UIControlEventTouchUpInside];

    UIView* gauge = [UIView new];
    _arc_view = [AniProfileArcView new];
    _arc_view.backgroundColor = [UIColor clearColor];
    _arc_view.translatesAutoresizingMaskIntoConstraints = NO;
    [gauge addSubview:_arc_view];

    _total_label = [UILabel new];
    _total_label.font = [UIFont systemFontOfSize:30 weight:UIFontWeightBold];
    _total_label.textColor = AniTextColor();
    _total_label.textAlignment = NSTextAlignmentCenter;
    _total_label.translatesAutoresizingMaskIntoConstraints = NO;
    [gauge addSubview:_total_label];

    UILabel* caption_label = [UILabel new];
    caption_label.text = NSLocalizedString(@"app.profile.releases_count", @"");
    caption_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    caption_label.textColor = AniSecondaryTextColor();
    caption_label.textAlignment = NSTextAlignmentCenter;
    caption_label.translatesAutoresizingMaskIntoConstraints = NO;
    [gauge addSubview:caption_label];

    NSArray<NSString*>* status_names = @[
        NSLocalizedString(@"app.profile.list_status.watching", @""),
        NSLocalizedString(@"app.profile.list_status.plan", @""),
        NSLocalizedString(@"app.profile.list_status.watched", @""),
        NSLocalizedString(@"app.profile.list_status.holdon", @""),
        NSLocalizedString(@"app.profile.list_status.dropped", @"")
    ];
    NSMutableArray<UILabel*>* labels = [NSMutableArray arrayWithCapacity:5];
    NSMutableArray<UIView*>* items = [NSMutableArray arrayWithCapacity:5];
    for (NSInteger i = 0; i < 5; i++) {
        UILabel* label = nil;
        [items addObject:AniMakeListLegend(status_names[i], AniProfileListColor(i), &label)];
        [labels addObject:label];
    }
    _count_labels = labels;

    UIStackView* row1 = [[UIStackView alloc] initWithArrangedSubviews:@[items[0], items[1]]];
    row1.axis = UILayoutConstraintAxisHorizontal;
    row1.distribution = UIStackViewDistributionFillEqually;
    row1.spacing = 10;
    UIStackView* row2 = [[UIStackView alloc] initWithArrangedSubviews:@[items[2], items[3]]];
    row2.axis = UILayoutConstraintAxisHorizontal;
    row2.distribution = UIStackViewDistributionFillEqually;
    row2.spacing = 10;
    UIStackView* row3 = [[UIStackView alloc] initWithArrangedSubviews:@[items[4], [UIView new]]];
    row3.axis = UILayoutConstraintAxisHorizontal;
    row3.distribution = UIStackViewDistributionFillEqually;
    row3.spacing = 10;
    UIStackView* legends = [[UIStackView alloc] initWithArrangedSubviews:@[row1, row2, row3]];
    legends.axis = UILayoutConstraintAxisVertical;
    legends.spacing = 8;

    legends.translatesAutoresizingMaskIntoConstraints = NO;
    gauge.translatesAutoresizingMaskIntoConstraints = NO;
    title_label.translatesAutoresizingMaskIntoConstraints = NO;
    info_button.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:title_label];
    [self addSubview:info_button];
    [self addSubview:gauge];
    [self addSubview:legends];

    [NSLayoutConstraint activateConstraints:@[
        [title_label.topAnchor constraintEqualToAnchor:self.topAnchor constant:14],
        [title_label.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
        [info_button.centerYAnchor constraintEqualToAnchor:title_label.centerYAnchor],
        [info_button.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-10],
        [info_button.widthAnchor constraintEqualToConstant:32],
        [info_button.heightAnchor constraintEqualToConstant:32],

        [gauge.topAnchor constraintEqualToAnchor:title_label.bottomAnchor constant:2],
        [gauge.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [gauge.heightAnchor constraintEqualToConstant:150],
        [_arc_view.centerXAnchor constraintEqualToAnchor:gauge.centerXAnchor],
        [_arc_view.topAnchor constraintEqualToAnchor:gauge.topAnchor],
        [_arc_view.bottomAnchor constraintEqualToAnchor:gauge.bottomAnchor],
        [_arc_view.widthAnchor constraintEqualToConstant:230],

        [_total_label.centerXAnchor constraintEqualToAnchor:gauge.centerXAnchor],
        [_total_label.topAnchor constraintEqualToAnchor:gauge.topAnchor constant:54],
        [caption_label.centerXAnchor constraintEqualToAnchor:gauge.centerXAnchor],
        [caption_label.topAnchor constraintEqualToAnchor:_total_label.bottomAnchor constant:-2],

        [legends.topAnchor constraintEqualToAnchor:gauge.bottomAnchor constant:4],
        [legends.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:16],
        [legends.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-16],
        [legends.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-14]
    ]];
    return self;
}

-(void)setProfile:(anixart::Profile::Ptr)profile {
    if (!profile) return;
    NSArray<NSNumber*>* values = @[
        @(MAX(0, profile->watching_count)),
        @(MAX(0, profile->plan_count)),
        @(MAX(0, profile->watched_count)),
        @(MAX(0, profile->hold_on_count)),
        @(MAX(0, profile->dropped_count))
    ];
    long long total = 0;
    for (NSInteger i = 0; i < 5; i++) {
        NSInteger value = values[i].integerValue;
        _count_labels[i].text = [@(value) stringValue];
        total += value;
    }
    _total_label.text = [@(total) stringValue];
    _arc_view.values = values;
    _arc_view.colors = @[AniProfileListColor(0), AniProfileListColor(1), AniProfileListColor(2), AniProfileListColor(3), AniProfileListColor(4)];
}
-(void)onInfo {
    if (self.onInfoTapped) self.onInfoTapped();
}
@end

#pragma mark - Profile view controller

@implementation ProfileViewController

-(instancetype)initWithProfile:(anixart::Profile::Ptr)profile {
    self = [super init];
    _api_proxy = [LibanixartApi sharedInstance];
    _app_data_controller = [AppDataController sharedInstance];
    _profile = profile;
    _profile_id = profile->id;
    _is_ui_inited = NO;
    return self;
}
-(instancetype)initWithProfileID:(anixart::ProfileID)profile_id {
    self = [super init];
    _api_proxy = [LibanixartApi sharedInstance];
    _app_data_controller = [AppDataController sharedInstance];
    _profile_id = profile_id;
    _is_ui_inited = NO;
    return self;
}
-(instancetype)initWithMyProfile {
    self = [super init];
    _api_proxy = [LibanixartApi sharedInstance];
    _app_data_controller = [AppDataController sharedInstance];
    _profile_id = [_app_data_controller getMyProfileID];
    _is_my_profile = YES;
    _is_ui_inited = NO;
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    [self preSetup];
    [self preSetupLayout];
    if (_profile) {
        [self onProfileLoaded:NO];
    } else {
        [self loadProfile];
    }
}

-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.navigationController setNavigationBarHidden:YES animated:NO];
}

-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.navigationController setNavigationBarHidden:NO animated:NO];
}

-(void)traitCollectionDidChange:(UITraitCollection*)previous_trait_collection {
    [super traitCollectionDidChange:previous_trait_collection];
    [self updateHeaderGradient];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _header_gradient.frame = self.view.bounds;
}

-(void)updateHeaderGradient {
    AniApplyHeaderGradient(_header_gradient, self.traitCollection);
}

-(void)preSetup {
    self.view.backgroundColor = AniSurfaceColor();

    _header_gradient = [CAGradientLayer layer];
    _header_gradient.startPoint = CGPointMake(0, 0);
    _header_gradient.endPoint = CGPointMake(1, 0.4);
    _header_gradient.locations = @[@0.0, @0.55, @1.0];
    [self.view.layer insertSublayer:_header_gradient atIndex:0];
    [self updateHeaderGradient];

    _loading_view = [LoadableView new];
    _loading_view.delegate = self;

    _scroll_view = [UIScrollView new];
    _scroll_view.backgroundColor = [UIColor clearColor];
    _scroll_view.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    _scroll_view.alwaysBounceVertical = YES;
    _scroll_view.showsVerticalScrollIndicator = NO;

    _refresh_control = [UIRefreshControl new];
    [_refresh_control addTarget:self action:@selector(onRefresh:) forControlEvents:UIControlEventValueChanged];
    _scroll_view.refreshControl = _refresh_control;

    [self.view addSubview:_scroll_view];
    [self.view addSubview:_loading_view];
    _scroll_view.translatesAutoresizingMaskIntoConstraints = NO;
    _loading_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_scroll_view.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [_scroll_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_scroll_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_scroll_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [_loading_view.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_loading_view.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor]
    ]];

    _back_button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration* back_config = [UIButtonConfiguration plainButtonConfiguration];
    back_config.image = AniSymbol(@"chevron.left", 19, UIImageSymbolWeightSemibold);
    back_config.baseForegroundColor = AniTextColor();
    back_config.contentInsets = NSDirectionalEdgeInsetsMake(0, 0, 0, 0);
    _back_button.configuration = back_config;
    _back_button.backgroundColor = [AniCardColor() colorWithAlphaComponent:0.88];
    _back_button.layer.cornerRadius = 21;
    _back_button.translatesAutoresizingMaskIntoConstraints = NO;
    [_back_button addTarget:self action:@selector(onBackTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_back_button];

    _search_button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration* search_config = [UIButtonConfiguration plainButtonConfiguration];
    search_config.image = AniSymbol(@"magnifyingglass", 19, UIImageSymbolWeightSemibold);
    search_config.baseForegroundColor = AniTextColor();
    search_config.contentInsets = NSDirectionalEdgeInsetsMake(0, 0, 0, 0);
    _search_button.configuration = search_config;
    _search_button.backgroundColor = [AniCardColor() colorWithAlphaComponent:0.88];
    _search_button.layer.cornerRadius = 21;
    _search_button.translatesAutoresizingMaskIntoConstraints = NO;
    [_search_button addTarget:self action:@selector(onSearchTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_search_button];

    [NSLayoutConstraint activateConstraints:@[
        [_back_button.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:2],
        [_back_button.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:14],
        [_back_button.widthAnchor constraintEqualToConstant:42],
        [_back_button.heightAnchor constraintEqualToConstant:42],
        [_search_button.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:2],
        [_search_button.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-14],
        [_search_button.widthAnchor constraintEqualToConstant:42],
        [_search_button.heightAnchor constraintEqualToConstant:42]
    ]];
}

-(void)preSetupLayout {
    // colors are set in preSetup using AniUIShared dynamic helpers
}

-(UIButton*)makePillButtonWithTitle:(NSString*)title symbol:(NSString*)symbol background:(UIColor*)background foreground:(UIColor*)foreground {
    UIButton* button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration* config = [UIButtonConfiguration plainButtonConfiguration];
    config.title = title;
    config.image = AniSymbol(symbol, 15, UIImageSymbolWeightSemibold);
    config.imagePadding = 7;
    config.imagePlacement = NSDirectionalRectEdgeLeading;
    config.baseForegroundColor = foreground;
    config.background.backgroundColor = background;
    config.background.cornerRadius = 16;
    config.contentInsets = NSDirectionalEdgeInsetsMake(12, 14, 12, 14);
    config.titleTextAttributesTransformer = ^NSDictionary<NSAttributedStringKey,id>*(NSDictionary<NSAttributedStringKey,id>* incoming) {
        NSMutableDictionary* outgoing = [incoming mutableCopy];
        outgoing[NSFontAttributeName] = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
        return outgoing;
    };
    button.configuration = config;
    return button;
}

-(UILabel*)makeCenteredLabel {
    UILabel* label = [UILabel new];
    label.textAlignment = NSTextAlignmentCenter;
    label.numberOfLines = 0;
    return label;
}

-(UIView*)wrapCenteredView:(UIView*)content {
    UIView* wrapper = [UIView new];
    content.translatesAutoresizingMaskIntoConstraints = NO;
    [wrapper addSubview:content];
    [NSLayoutConstraint activateConstraints:@[
        [content.topAnchor constraintEqualToAnchor:wrapper.topAnchor],
        [content.bottomAnchor constraintEqualToAnchor:wrapper.bottomAnchor],
        [content.centerXAnchor constraintEqualToAnchor:wrapper.centerXAnchor],
        [content.leadingAnchor constraintGreaterThanOrEqualToAnchor:wrapper.leadingAnchor],
        [content.trailingAnchor constraintLessThanOrEqualToAnchor:wrapper.trailingAnchor]
    ]];
    return wrapper;
}

-(void)setup {
    _content_view = [UIView new];
    _content_view.backgroundColor = [UIColor clearColor];
    _content_view.translatesAutoresizingMaskIntoConstraints = NO;
    [_scroll_view addSubview:_content_view];
    [NSLayoutConstraint activateConstraints:@[
        [_content_view.topAnchor constraintEqualToAnchor:_scroll_view.topAnchor],
        [_content_view.leadingAnchor constraintEqualToAnchor:_scroll_view.leadingAnchor],
        [_content_view.trailingAnchor constraintEqualToAnchor:_scroll_view.trailingAnchor],
        [_content_view.bottomAnchor constraintEqualToAnchor:_scroll_view.bottomAnchor],
        [_content_view.widthAnchor constraintEqualToAnchor:_scroll_view.widthAnchor]
    ]];

    _sheet_view = [UIView new];
    _sheet_view.backgroundColor = AniCardColor();
    _sheet_view.layer.cornerRadius = 28;
    _sheet_view.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
    _sheet_view.translatesAutoresizingMaskIntoConstraints = NO;
    [_content_view addSubview:_sheet_view];
    [NSLayoutConstraint activateConstraints:@[
        [_sheet_view.topAnchor constraintEqualToAnchor:_content_view.topAnchor constant:150],
        [_sheet_view.leadingAnchor constraintEqualToAnchor:_content_view.leadingAnchor],
        [_sheet_view.trailingAnchor constraintEqualToAnchor:_content_view.trailingAnchor],
        [_sheet_view.bottomAnchor constraintEqualToAnchor:_content_view.bottomAnchor]
    ]];

    _avatar_image_view = [LoadableImageView new];
    _avatar_image_view.backgroundColor = AniSurfaceColor();
    _avatar_image_view.contentMode = UIViewContentModeScaleAspectFill;
    _avatar_image_view.clipsToBounds = YES;
    _avatar_image_view.layer.cornerRadius = 56;
    _avatar_image_view.layer.borderWidth = 4;
    _avatar_image_view.layer.borderColor = [AniCardColor() CGColor];
    _avatar_image_view.translatesAutoresizingMaskIntoConstraints = NO;
    [_content_view addSubview:_avatar_image_view];

    _online_dot_view = [UIView new];
    _online_dot_view.backgroundColor = [UIColor colorWithRed:0x4c/255.0 green:0xd9/255.0 blue:0x64/255.0 alpha:1.0];
    _online_dot_view.layer.cornerRadius = 10;
    _online_dot_view.layer.borderWidth = 3;
    _online_dot_view.layer.borderColor = [AniCardColor() CGColor];
    _online_dot_view.translatesAutoresizingMaskIntoConstraints = NO;
    [_content_view addSubview:_online_dot_view];
    [NSLayoutConstraint activateConstraints:@[
        [_avatar_image_view.topAnchor constraintEqualToAnchor:_content_view.topAnchor constant:94],
        [_avatar_image_view.centerXAnchor constraintEqualToAnchor:_content_view.centerXAnchor],
        [_avatar_image_view.widthAnchor constraintEqualToConstant:112],
        [_avatar_image_view.heightAnchor constraintEqualToConstant:112],
        [_online_dot_view.centerXAnchor constraintEqualToAnchor:_avatar_image_view.trailingAnchor constant:-4],
        [_online_dot_view.centerYAnchor constraintEqualToAnchor:_avatar_image_view.bottomAnchor constant:-4],
        [_online_dot_view.widthAnchor constraintEqualToConstant:20],
        [_online_dot_view.heightAnchor constraintEqualToConstant:20]
    ]];

    UIStackView* sheet_stack = [UIStackView new];
    sheet_stack.axis = UILayoutConstraintAxisVertical;
    sheet_stack.alignment = UIStackViewAlignmentFill;
    sheet_stack.spacing = 10;
    sheet_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [_sheet_view addSubview:sheet_stack];
    [NSLayoutConstraint activateConstraints:@[
        [sheet_stack.topAnchor constraintEqualToAnchor:_sheet_view.topAnchor constant:64],
        [sheet_stack.leadingAnchor constraintEqualToAnchor:_sheet_view.leadingAnchor constant:16],
        [sheet_stack.trailingAnchor constraintEqualToAnchor:_sheet_view.trailingAnchor constant:-16],
        [sheet_stack.bottomAnchor constraintEqualToAnchor:_sheet_view.bottomAnchor constant:-28]
    ]];

    _username_label = [self makeCenteredLabel];
    _username_label.font = [UIFont systemFontOfSize:24 weight:UIFontWeightBold];
    _username_label.textColor = AniTextColor();
    _username_label.text = @" ";
    _verified_view = [UIImageView new];
    _verified_view.image = AniSymbol(@"checkmark.seal.fill", 18, UIImageSymbolWeightSemibold);
    _verified_view.tintColor = [UIColor colorWithRed:0x2f/255.0 green:0x8c/255.0 blue:0xf0/255.0 alpha:1.0];
    _verified_view.contentMode = UIViewContentModeScaleAspectFit;
    _verified_view.translatesAutoresizingMaskIntoConstraints = NO;
    [_verified_view.widthAnchor constraintEqualToConstant:20].active = YES;
    [_verified_view.heightAnchor constraintEqualToConstant:20].active = YES;
    UIStackView* username_row = [[UIStackView alloc] initWithArrangedSubviews:@[_username_label, _verified_view]];
    username_row.axis = UILayoutConstraintAxisHorizontal;
    username_row.alignment = UIStackViewAlignmentCenter;
    username_row.spacing = 6;
    [sheet_stack addArrangedSubview:[self wrapCenteredView:username_row]];

    _level_badge_view = [UIButton buttonWithType:UIButtonTypeCustom];
    _level_badge_view.backgroundColor = [UIColor clearColor];
    _level_badge_view.layer.cornerRadius = 6;
    _level_badge_view.layer.borderWidth = 1;
    _level_badge_view.layer.borderColor = [UIColor colorWithRed:0x7c/255.0 green:0xc9/255.0 blue:0x7c/255.0 alpha:1.0].CGColor;
    _level_badge_view.translatesAutoresizingMaskIntoConstraints = NO;
    _level_label = [UILabel new];
    _level_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    _level_label.textColor = [UIColor colorWithRed:0x5b/255.0 green:0xb3/255.0 blue:0x5b/255.0 alpha:1.0];
    _level_label.textAlignment = NSTextAlignmentCenter;
    _level_label.translatesAutoresizingMaskIntoConstraints = NO;
    [_level_badge_view addTarget:self action:@selector(onRatingScoreTapped) forControlEvents:UIControlEventTouchUpInside];
    _level_badge_view.accessibilityHint = NSLocalizedString(@"app.profile.rating_score.hint", @"");
    [_level_badge_view addSubview:_level_label];
    [NSLayoutConstraint activateConstraints:@[
        [_level_badge_view.widthAnchor constraintGreaterThanOrEqualToConstant:26],
        [_level_badge_view.heightAnchor constraintEqualToConstant:24],
        [_level_label.leadingAnchor constraintEqualToAnchor:_level_badge_view.leadingAnchor constant:10],
        [_level_label.trailingAnchor constraintEqualToAnchor:_level_badge_view.trailingAnchor constant:-10],
        [_level_label.centerYAnchor constraintEqualToAnchor:_level_badge_view.centerYAnchor]
    ]];
    _join_label = [self makeCenteredLabel];
    _join_label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
    _join_label.textColor = AniSecondaryTextColor();
    _join_label.numberOfLines = 1;
    UIStackView* meta_row = [[UIStackView alloc] initWithArrangedSubviews:@[_level_badge_view, _join_label]];
    meta_row.axis = UILayoutConstraintAxisHorizontal;
    meta_row.alignment = UIStackViewAlignmentCenter;
    meta_row.spacing = 8;
    [sheet_stack addArrangedSubview:[self wrapCenteredView:meta_row]];

    _roles_label = [self makeCenteredLabel];
    _roles_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    _roles_label.textColor = AniTextColor();
    [sheet_stack addArrangedSubview:_roles_label];

    _friends_avatars_stack = [UIStackView new];
    _friends_avatars_stack.axis = UILayoutConstraintAxisHorizontal;
    _friends_avatars_stack.alignment = UIStackViewAlignmentCenter;
    _friends_avatars_stack.spacing = -8;
    _friends_count_label = [UILabel new];
    _friends_count_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    _friends_count_label.textColor = AniTextColor();
    UIButton* friends_button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIStackView* friends_row = [[UIStackView alloc] initWithArrangedSubviews:@[_friends_avatars_stack, _friends_count_label]];
    friends_row.axis = UILayoutConstraintAxisHorizontal;
    friends_row.alignment = UIStackViewAlignmentCenter;
    friends_row.spacing = 10;
    [friends_button addSubview:friends_row];
    friends_row.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [friends_row.topAnchor constraintEqualToAnchor:friends_button.topAnchor],
        [friends_row.bottomAnchor constraintEqualToAnchor:friends_button.bottomAnchor],
        [friends_row.leadingAnchor constraintEqualToAnchor:friends_button.leadingAnchor],
        [friends_row.trailingAnchor constraintEqualToAnchor:friends_button.trailingAnchor]
    ]];
    [friends_button addTarget:self action:@selector(onFriendsTapped) forControlEvents:UIControlEventTouchUpInside];
    [sheet_stack addArrangedSubview:[self wrapCenteredView:friends_button]];

    _edit_button = [self makePillButtonWithTitle:NSLocalizedString(@"app.profile.edit", @"") symbol:@"pencil" background:AniSurfaceColor() foreground:AniTextColor()];
    [_edit_button addTarget:self action:@selector(onEditTapped) forControlEvents:UIControlEventTouchUpInside];
    _more_button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration* more_config = [UIButtonConfiguration plainButtonConfiguration];
    more_config.image = AniSymbol(@"ellipsis", 18, UIImageSymbolWeightSemibold);
    more_config.baseForegroundColor = AniTextColor();
    more_config.background.backgroundColor = AniSurfaceColor();
    more_config.background.cornerRadius = 24;
    _more_button.configuration = more_config;
    [_more_button addTarget:self action:@selector(onMoreTapped) forControlEvents:UIControlEventTouchUpInside];
    [_more_button.widthAnchor constraintEqualToConstant:48].active = YES;
    [_more_button.heightAnchor constraintEqualToConstant:48].active = YES;
    [_edit_button.heightAnchor constraintEqualToConstant:48].active = YES;
    _actions_stack = [[UIStackView alloc] initWithArrangedSubviews:@[_edit_button, _more_button]];
    _actions_stack.axis = UILayoutConstraintAxisHorizontal;
    _actions_stack.alignment = UIStackViewAlignmentFill;
    _actions_stack.spacing = 8;
    [sheet_stack addArrangedSubview:_actions_stack];

    _actions_view = [ProfileActionsView new];
    _actions_view.delegate = self;

    _tabs_container = [UIView new];
    _tabs_container.backgroundColor = AniSurfaceColor();
    _tabs_container.layer.cornerRadius = 22;
    UIStackView* tabs_stack = [UIStackView new];
    tabs_stack.axis = UILayoutConstraintAxisHorizontal;
    tabs_stack.distribution = UIStackViewDistributionFillEqually;
    tabs_stack.alignment = UIStackViewAlignmentFill;
    tabs_stack.spacing = 2;
    tabs_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [_tabs_container addSubview:tabs_stack];
    [NSLayoutConstraint activateConstraints:@[
        [tabs_stack.topAnchor constraintEqualToAnchor:_tabs_container.topAnchor constant:4],
        [tabs_stack.bottomAnchor constraintEqualToAnchor:_tabs_container.bottomAnchor constant:-4],
        [tabs_stack.leadingAnchor constraintEqualToAnchor:_tabs_container.leadingAnchor constant:4],
        [tabs_stack.trailingAnchor constraintEqualToAnchor:_tabs_container.trailingAnchor constant:-4]
    ]];

    NSArray<NSString*>* tab_titles = @[
        NSLocalizedString(@"app.profile.tab.stats", @""),
        NSLocalizedString(@"app.profile.tab.votes", @""),
        NSLocalizedString(@"app.profile.tab.collections", @"")
    ];
    NSArray<NSString*>* tab_symbols = @[@"chart.bar.fill", @"star", @"square.stack"];
    NSMutableArray<UIButton*>* tab_buttons = [NSMutableArray arrayWithCapacity:tab_titles.count];
    for (NSInteger i = 0; i < tab_titles.count; i++) {
        UIButton* button = [UIButton buttonWithType:UIButtonTypeSystem];
        button.tag = i;
        [button addTarget:self action:@selector(onTabTapped:) forControlEvents:UIControlEventTouchUpInside];
        [tabs_stack addArrangedSubview:button];
        [tab_buttons addObject:button];
    }
    _tab_buttons = tab_buttons;
    _selected_tab = 0;

    UIButton* edit_tab_button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration* tab_edit_config = [UIButtonConfiguration plainButtonConfiguration];
    tab_edit_config.image = AniSymbol(@"pencil", 16, UIImageSymbolWeightSemibold);
    tab_edit_config.baseForegroundColor = AniTextColor();
    tab_edit_config.background.backgroundColor = AniSurfaceColor();
    tab_edit_config.background.cornerRadius = 22;
    edit_tab_button.configuration = tab_edit_config;
    [edit_tab_button addTarget:self action:@selector(onEditTapped) forControlEvents:UIControlEventTouchUpInside];
    [edit_tab_button.widthAnchor constraintEqualToConstant:44].active = YES;
    [edit_tab_button.heightAnchor constraintEqualToConstant:44].active = YES;
    [_tabs_container.heightAnchor constraintEqualToConstant:44].active = YES;

    UIStackView* tabs_row = [[UIStackView alloc] initWithArrangedSubviews:@[_tabs_container, edit_tab_button]];
    tabs_row.axis = UILayoutConstraintAxisHorizontal;
    tabs_row.alignment = UIStackViewAlignmentCenter;
    tabs_row.spacing = 8;
    [sheet_stack addArrangedSubview:tabs_row];
    [self updateTabsAppearance];

    _pages_stack = [UIStackView new];
    _pages_stack.axis = UILayoutConstraintAxisVertical;
    _pages_stack.alignment = UIStackViewAlignmentFill;
    _pages_stack.spacing = 10;
    [sheet_stack addArrangedSubview:_pages_stack];

    // Stats page
    UIStackView* stats_stack = [UIStackView new];
    stats_stack.axis = UILayoutConstraintAxisVertical;
    stats_stack.alignment = UIStackViewAlignmentFill;
    stats_stack.spacing = 10;
    _stats_page = stats_stack;

    _lists_card = [AniProfileListsCardView new];
    __weak ProfileViewController* weak_self = self;
    _lists_card.onInfoTapped = ^{
        [weak_self onListsShowAllPressed];
    };
    [stats_stack addArrangedSubview:_lists_card];

    _stats_view = [ProfileStatsBlockView new];
    _stats_view.delegate = self;
    [_stats_view.heightAnchor constraintGreaterThanOrEqualToConstant:74].active = YES;
    [stats_stack addArrangedSubview:_stats_view];

    _dynamics_card = [UIView new];
    _dynamics_card.backgroundColor = AniSurfaceColor();
    _dynamics_card.layer.cornerRadius = 16;
    _dynamics_card.clipsToBounds = YES;
    UILabel* dynamics_title = [UILabel new];
    dynamics_title.text = NSLocalizedString(@"app.profile.watch_dynamics", @"");
    dynamics_title.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
    dynamics_title.textColor = AniTextColor();
    dynamics_title.translatesAutoresizingMaskIntoConstraints = NO;
    _watch_dynamics_view = [ProfileWatchDynamicsView new];
    _watch_dynamics_view.layoutMargins = UIEdgeInsetsZero;
    _watch_dynamics_view.translatesAutoresizingMaskIntoConstraints = NO;
    [_dynamics_card addSubview:dynamics_title];
    [_dynamics_card addSubview:_watch_dynamics_view];
    [NSLayoutConstraint activateConstraints:@[
        [dynamics_title.topAnchor constraintEqualToAnchor:_dynamics_card.topAnchor constant:14],
        [dynamics_title.leadingAnchor constraintEqualToAnchor:_dynamics_card.leadingAnchor constant:16],
        [dynamics_title.trailingAnchor constraintLessThanOrEqualToAnchor:_dynamics_card.trailingAnchor constant:-16],
        [_watch_dynamics_view.topAnchor constraintEqualToAnchor:dynamics_title.bottomAnchor constant:6],
        [_watch_dynamics_view.leadingAnchor constraintEqualToAnchor:_dynamics_card.leadingAnchor],
        [_watch_dynamics_view.trailingAnchor constraintEqualToAnchor:_dynamics_card.trailingAnchor],
        [_watch_dynamics_view.bottomAnchor constraintEqualToAnchor:_dynamics_card.bottomAnchor]
    ]];
    [stats_stack addArrangedSubview:_dynamics_card];

    // Votes page
    _votes_page = [UIView new];
    _votes_page.backgroundColor = AniSurfaceColor();
    _votes_page.layer.cornerRadius = 16;
    _votes_page.clipsToBounds = YES;
    _votes_stack = [UIStackView new];
    _votes_stack.axis = UILayoutConstraintAxisVertical;
    _votes_stack.alignment = UIStackViewAlignmentFill;
    _votes_stack.spacing = 8;
    _votes_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [_votes_page addSubview:_votes_stack];
    [NSLayoutConstraint activateConstraints:@[
        [_votes_stack.topAnchor constraintEqualToAnchor:_votes_page.topAnchor constant:14],
        [_votes_stack.leadingAnchor constraintEqualToAnchor:_votes_page.leadingAnchor constant:12],
        [_votes_stack.trailingAnchor constraintEqualToAnchor:_votes_page.trailingAnchor constant:-12],
        [_votes_stack.bottomAnchor constraintEqualToAnchor:_votes_page.bottomAnchor constant:-14]
    ]];
    _votes_page.hidden = YES;

    // Collections page
    _collections_page = [UIView new];
    _collections_page.backgroundColor = AniSurfaceColor();
    _collections_page.layer.cornerRadius = 16;
    _collections_page.clipsToBounds = YES;
    _collections_count_label = [self makeCenteredLabel];
    _collections_count_label.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    _collections_count_label.textColor = AniTextColor();
    UIButton* open_collections_button = [self makePillButtonWithTitle:NSLocalizedString(@"app.profile.open_collections", @"") symbol:@"square.stack" background:AniCoralColor() foreground:[UIColor whiteColor]];
    [open_collections_button addTarget:self action:@selector(onOpenCollectionsTapped) forControlEvents:UIControlEventTouchUpInside];
    [open_collections_button.heightAnchor constraintEqualToConstant:46].active = YES;
    UIStackView* collections_stack = [[UIStackView alloc] initWithArrangedSubviews:@[_collections_count_label, open_collections_button]];
    collections_stack.axis = UILayoutConstraintAxisVertical;
    collections_stack.alignment = UIStackViewAlignmentFill;
    collections_stack.spacing = 12;
    collections_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [_collections_page addSubview:collections_stack];
    [NSLayoutConstraint activateConstraints:@[
        [collections_stack.topAnchor constraintEqualToAnchor:_collections_page.topAnchor constant:16],
        [collections_stack.leadingAnchor constraintEqualToAnchor:_collections_page.leadingAnchor constant:12],
        [collections_stack.trailingAnchor constraintEqualToAnchor:_collections_page.trailingAnchor constant:-12],
        [collections_stack.bottomAnchor constraintEqualToAnchor:_collections_page.bottomAnchor constant:-16]
    ]];
    _collections_page.hidden = YES;

    [_pages_stack addArrangedSubview:_stats_page];
    [_pages_stack addArrangedSubview:_votes_page];
    [_pages_stack addArrangedSubview:_collections_page];

    _scroll_view.refreshControl = _refresh_control;
    _is_ui_inited = YES;
}

-(void)setupLayout {
    // dynamic colors applied in setup
}

-(void)updateTabsAppearance {
    NSArray<NSString*>* tab_titles = @[
        NSLocalizedString(@"app.profile.tab.stats", @""),
        NSLocalizedString(@"app.profile.tab.votes", @""),
        NSLocalizedString(@"app.profile.tab.collections", @"")
    ];
    NSArray<NSString*>* tab_symbols = @[@"chart.bar.fill", @"star", @"square.stack"];
    for (NSInteger i = 0; i < _tab_buttons.count; i++) {
        UIButton* button = _tab_buttons[i];
        BOOL selected = (i == _selected_tab);
        UIButtonConfiguration* config = [UIButtonConfiguration plainButtonConfiguration];
        config.title = tab_titles[i];
        config.image = AniSymbol(tab_symbols[i], 14, UIImageSymbolWeightSemibold);
        config.imagePadding = 6;
        config.imagePlacement = NSDirectionalRectEdgeLeading;
        config.baseForegroundColor = selected ? AniTextColor() : AniSecondaryTextColor();
        config.background.backgroundColor = selected ? AniCardColor() : [UIColor clearColor];
        config.background.cornerRadius = 18;
        config.contentInsets = NSDirectionalEdgeInsetsMake(8, 6, 8, 6);
        config.titleTextAttributesTransformer = ^NSDictionary<NSAttributedStringKey,id>*(NSDictionary<NSAttributedStringKey,id>* incoming) {
            NSMutableDictionary* outgoing = [incoming mutableCopy];
            outgoing[NSFontAttributeName] = [UIFont systemFontOfSize:13 weight:(selected ? UIFontWeightSemibold : UIFontWeightMedium)];
            return outgoing;
        };
        button.configuration = config;
    }
}

-(void)selectTab:(NSInteger)tab {
    if (tab < 0 || tab > 2) return;
    _selected_tab = tab;
    _stats_page.hidden = (tab != 0);
    _votes_page.hidden = (tab != 1);
    _collections_page.hidden = (tab != 2);
    [self updateTabsAppearance];
}

-(void)onTabTapped:(UIButton*)sender {
    [self selectTab:sender.tag];
}

-(void)onBackTapped {
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)onSearchTapped {
    if ([self.tabBarController isKindOfClass:MainTabBarController.class]) {
        [(MainTabBarController*)self.tabBarController openSearch];
    }
}

-(void)onEditTapped {
    [self didEditPressedForProfileActionsView:_actions_view];
}

-(void)onMoreTapped {
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:nil message:nil preferredStyle:UIAlertControllerStyleActionSheet];
    __weak ProfileViewController* weak_self = self;
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"app.profile.copy_username", @"") style:UIAlertActionStyleDefault handler:^(UIAlertAction* action) {
        ProfileViewController* strong_self = weak_self;
        if (!strong_self || !strong_self->_profile) return;
        [UIPasteboard generalPasteboard].string = TO_NSSTRING(strong_self->_profile->username);
    }]];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"app.common.cancel", @"") style:UIAlertActionStyleCancel handler:nil]];
    alert.popoverPresentationController.sourceView = _more_button;
    alert.popoverPresentationController.sourceRect = _more_button.bounds;
    [self presentViewController:alert animated:YES completion:nil];
}

-(void)onFriendsTapped {
    if (!_profile) return;
    [self.navigationController pushViewController:[[ProfileFriendsViewController alloc] initWithProfileID:_profile->id isMyProfile:_is_my_profile] animated:YES];
}

-(void)onRatingScoreTapped {
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"app.profile.rating_score.title", @"")
                                                                   message:NSLocalizedString(@"app.profile.rating_score.message", @"")
                                                            preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"app.common.cancel", @"")
                                              style:UIAlertActionStyleCancel
                                            handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}

-(void)onOpenCollectionsTapped {
    if (!_profile) return;
    [self.navigationController pushViewController:[[CollectionsCollectionViewController alloc] initWithPages:_api_proxy.api->collections().profile_collections(_profile->id, 0) axis:UICollectionViewScrollDirectionVertical] animated:YES];
}

-(void)rebuildActionsRow {
    for (UIView* view in [_actions_stack.arrangedSubviews copy]) {
        [_actions_stack removeArrangedSubview:view];
        [view removeFromSuperview];
    }
    if (_is_my_profile || !_profile) {
        _actions_stack.spacing = 8;
        [_actions_stack addArrangedSubview:_edit_button];
        [_actions_stack addArrangedSubview:_more_button];
    } else {
        _actions_stack.spacing = 0;
        [_actions_stack addArrangedSubview:_actions_view];
    }
}

-(void)rebuildFriendsAvatars {
    for (UIView* view in [_friends_avatars_stack.arrangedSubviews copy]) {
        [_friends_avatars_stack removeArrangedSubview:view];
        [view removeFromSuperview];
    }
    if (_friends_avatar_urls.count == 0) {
        _friends_avatars_stack.hidden = YES;
        return;
    }
    _friends_avatars_stack.hidden = NO;
    for (NSURL* url in _friends_avatar_urls) {
        LoadableImageView* avatar = [LoadableImageView new];
        avatar.backgroundColor = AniSurfaceColor();
        avatar.contentMode = UIViewContentModeScaleAspectFill;
        avatar.clipsToBounds = YES;
        avatar.layer.cornerRadius = 13;
        avatar.layer.borderWidth = 2;
        avatar.layer.borderColor = [AniCardColor() CGColor];
        avatar.translatesAutoresizingMaskIntoConstraints = NO;
        [avatar.widthAnchor constraintEqualToConstant:26].active = YES;
        [avatar.heightAnchor constraintEqualToConstant:26].active = YES;
        [avatar tryLoadImageWithURL:url];
        [_friends_avatars_stack addArrangedSubview:avatar];
    }
}

-(void)loadFriendsPreview {
    if (!_profile) return;
    __weak ProfileViewController* weak_self = self;
    __block NSMutableArray<NSURL*>* urls = [NSMutableArray array];
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        anixart::FriendsPages::UPtr pages = api->profiles().get_friends(self->_profile_id, 0);
        if (pages) {
            std::vector<anixart::Profile::Ptr> friends = pages->get();
            for (size_t i = 0; i < friends.size() && i < 3; i++) {
                if (!friends[i] || friends[i]->avatar_url.empty()) continue;
                NSURL* url = [NSURL URLWithString:TO_NSSTRING(friends[i]->avatar_url)];
                if (url) [urls addObject:url];
            }
        }
        return YES;
    } completion:^(BOOL errored) {
        ProfileViewController* strong_self = weak_self;
        if (!strong_self || errored) return;
        strong_self->_friends_avatar_urls = [urls copy];
        [strong_self rebuildFriendsAvatars];
    }];
}

-(void)rebuildVotesPage {
    for (UIView* view in [_votes_stack.arrangedSubviews copy]) {
        [_votes_stack removeArrangedSubview:view];
        [view removeFromSuperview];
    }
    UILabel* title = [UILabel new];
    title.text = NSLocalizedString(@"app.profile.votes", @"");
    title.font = [UIFont systemFontOfSize:16 weight:UIFontWeightBold];
    title.textColor = AniTextColor();
    [_votes_stack addArrangedSubview:title];
    if (!_profile || _profile->votes.empty()) {
        UILabel* empty = [UILabel new];
        empty.text = NSLocalizedString(@"app.profile.votes_empty", @"");
        empty.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
        empty.textColor = AniSecondaryTextColor();
        [_votes_stack addArrangedSubview:empty];
        return;
    }
    NSUInteger limit = MIN(_profile->votes.size(), (size_t)5);
    for (NSUInteger i = 0; i < limit; i++) {
        anixart::Release::Ptr release = _profile->votes[i];
        if (!release) continue;
        std::string title_str = !release->title_ru.empty() ? release->title_ru : release->title_original;
        UIButton* row = [UIButton buttonWithType:UIButtonTypeSystem];
        UIButtonConfiguration* config = [UIButtonConfiguration plainButtonConfiguration];
        config.title = TO_NSSTRING(title_str);
        config.subtitle = [NSString stringWithFormat:@"%.1f", release->grade];
        config.image = AniSymbol(@"chevron.right", 13, UIImageSymbolWeightSemibold);
        config.imagePlacement = NSDirectionalRectEdgeTrailing;
        config.imagePadding = 8;
        config.titleAlignment = UIButtonConfigurationTitleAlignmentLeading;
        config.baseForegroundColor = AniTextColor();
        config.background.backgroundColor = AniCardColor();
        config.background.cornerRadius = 12;
        config.contentInsets = NSDirectionalEdgeInsetsMake(8, 12, 8, 12);
        config.titleTextAttributesTransformer = ^NSDictionary<NSAttributedStringKey,id>*(NSDictionary<NSAttributedStringKey,id>* incoming) {
            NSMutableDictionary* outgoing = [incoming mutableCopy];
            outgoing[NSFontAttributeName] = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
            return outgoing;
        };
        row.configuration = config;
        row.contentHorizontalAlignment = UIControlContentHorizontalAlignmentFill;
        row.tag = (NSInteger)i;
        [row addTarget:self action:@selector(onVoteRowTapped:) forControlEvents:UIControlEventTouchUpInside];
        [_votes_stack addArrangedSubview:row];
    }
    UIButton* show_all = [self makePillButtonWithTitle:NSLocalizedString(@"app.profile.all_votes", @"") symbol:@"star" background:AniCardColor() foreground:AniTextColor()];
    [show_all addTarget:self action:@selector(onVotesShowAllPressed) forControlEvents:UIControlEventTouchUpInside];
    [_votes_stack addArrangedSubview:show_all];
}

-(void)onVoteRowTapped:(UIButton*)sender {
    if (!_profile || sender.tag < 0 || sender.tag >= (NSInteger)_profile->votes.size()) return;
    anixart::Release::Ptr release = _profile->votes[sender.tag];
    if (!release) return;
    [self.navigationController pushViewController:[[ReleaseViewController alloc] initWithRelease:release] animated:YES];
}

-(void)refresh {
    if (!_profile) return;
    NSURL* avatar_url = _profile->avatar_url.empty() ? nil : [NSURL URLWithString:TO_NSSTRING(_profile->avatar_url)];
    if (avatar_url) {
        [_avatar_image_view tryLoadImageWithURL:avatar_url];
    } else {
        _avatar_image_view.image = nil;
    }
    _username_label.text = _profile->username.empty() ? @" " : TO_NSSTRING(_profile->username);
    _verified_view.hidden = !_profile->is_verified;
    _online_dot_view.hidden = !_profile->is_online;
    NSInteger rating_score = _profile->rating_score;
    _level_label.text = [NSString stringWithFormat:@"%ld", (long)rating_score];
    UIColor* rating_color = rating_score > 0
        ? [UIColor colorWithRed:0x5b/255.0 green:0xb3/255.0 blue:0x5b/255.0 alpha:1.0]
        : (rating_score < 0
            ? [UIColor colorWithRed:0xe0/255.0 green:0x4b/255.0 blue:0x4b/255.0 alpha:1.0]
            : AniSecondaryTextColor());
    _level_label.textColor = rating_color;
    UIColor* rating_border_color = rating_score > 0
        ? [UIColor colorWithRed:0x7c/255.0 green:0xc9/255.0 blue:0x7c/255.0 alpha:1.0]
        : (rating_score < 0
            ? [UIColor colorWithRed:0xe0/255.0 green:0x8b/255.0 blue:0x8b/255.0 alpha:1.0]
            : AniSecondaryTextColor());
    _level_badge_view.layer.borderColor = rating_border_color.CGColor;
    _level_badge_view.accessibilityLabel = [NSString stringWithFormat:NSLocalizedString(@"app.profile.rating_score.accessibility", @""),
                                            (long)rating_score];
    NSDateFormatter* date_formatter = [NSDateFormatter new];
    date_formatter.locale = [NSLocale localeWithLocaleIdentifier:@"ru_RU"];
    date_formatter.dateFormat = @"d MMM yyyy";
    NSString* join_date = [date_formatter stringFromDate:anix_time_point_to_nsdate(_profile->register_date)];
    _join_label.text = [NSString stringWithFormat:NSLocalizedString(@"app.profile.joined", @""), join_date];

    NSMutableArray<NSString*>* role_names = [NSMutableArray array];
    for (const anixart::Role::Ptr& role : _profile->roles) {
        if (role && !role->name.empty()) [role_names addObject:TO_NSSTRING(role->name)];
    }
    _roles_label.text = role_names.count > 0 ? [role_names componentsJoinedByString:@", "] : @"";
    _roles_label.hidden = role_names.count == 0;

    _friends_count_label.text = [NSString stringWithFormat:NSLocalizedString(@"app.profile.friends_count", @""), _profile->friend_count];
    if (_friends_avatar_urls.count == 0) {
        [self loadFriendsPreview];
    }

    [self rebuildActionsRow];
    [_actions_view setProfile:_profile isMyProfile:_is_my_profile];
    [_lists_card setProfile:_profile];
    [_stats_view setProfile:_profile];
    [_watch_dynamics_view setProfile:_profile];
    _dynamics_card.hidden = _profile->watch_dynamics.empty();
    _collections_count_label.text = [NSString stringWithFormat:NSLocalizedString(@"app.profile.collections_count", @""), _profile->collection_count];
    [self rebuildVotesPage];

}

-(void)loadProfile {
    if (!_refresh_control.refreshing) {
        [_loading_view startLoading];
    }
//    if (_is_my_profile) {
//        [self loadAsyncMyProfile];
//        return;
//    }
    
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        auto [profile, is_my_profile] = api->profiles().get_profile(self->_profile_id);
        self->_profile = std::move(profile);
        self->_is_my_profile = is_my_profile;
        return NO;
    } completion:^(BOOL errored) {
        [self onProfileLoaded:errored];
    }];
}

-(void)loadAsyncMyProfile {
    [[SharedRunningData sharedInstance] asyncGetMyProfile:^(anixart::Profile::Ptr profile) {
        self->_profile = profile;
        [self onProfileLoaded:!profile];
    }];
}

-(void)onProfileLoaded:(BOOL)errored {
    [_loading_view endLoadingWithErrored:errored];
    if (_refresh_control.refreshing) {
        [_refresh_control endRefreshing];
    }
    
    if (_is_ui_inited) {
        _scroll_view.hidden = errored;
    }
    if (errored) {
        _scroll_view.refreshControl = nil;
        return;
    }
    
    _scroll_view.refreshControl = _refresh_control;
    if (!_is_ui_inited) {
        [self setup];
        [self setupLayout];
    }
    [self refresh];
}

-(void)didCollectionsPressedForProfileStatsBlockView:(ProfileStatsBlockView *)profile_stats_block_view {
    [self.navigationController pushViewController:[[CollectionsCollectionViewController alloc] initWithPages:_api_proxy.api->collections().profile_collections(_profile->id, 0) axis:UICollectionViewScrollDirectionVertical] animated:YES];
}

-(void)didCommentsPressedForProfileStatsBlockView:(ProfileStatsBlockView *)profile_stats_block_view {
    CommentsTableViewController* release_comments_view_controller = [[CommentsTableViewController alloc] initWithTableView:[UITableView new] pages:_api_proxy.api->profiles().get_profile_release_comments(_profile->id, 0, anixart::Comment::Sort::Newest)];
    release_comments_view_controller.enable_origin_reference = YES;
    release_comments_view_controller.delegate = self;
    
    CommentsTableViewController* collection_comments_view_controller = [[CommentsTableViewController alloc] initWithTableView:[UITableView new] pages:_api_proxy.api->profiles().get_profile_collection_comments(_profile->id, 0, anixart::Comment::Sort::Newest)];
    collection_comments_view_controller.enable_origin_reference = YES;
    collection_comments_view_controller.delegate = self;
    
    SegmentedPageViewController* page_view_controller = [SegmentedPageViewController new];
    [self.navigationController pushViewController:page_view_controller animated:NO];
    [page_view_controller setPageViewControllers:@[
        release_comments_view_controller,
        collection_comments_view_controller
    ]];
    [page_view_controller setSegmentTitles:@[
        NSLocalizedString(@"app.profile.comments.release.segment", ""),
        NSLocalizedString(@"app.profile.comments.collection.segment", ""),
    ]];
    

}

-(void)didFriendsPressedForProfileStatsBlockView:(ProfileStatsBlockView *)profile_stats_block_view {
    [self.navigationController pushViewController:[[ProfileFriendsViewController alloc] initWithProfileID:_profile->id isMyProfile:_is_my_profile] animated:YES];
}

-(void)didVideosPressedForProfileStatsBlockView:(ProfileStatsBlockView *)profile_stats_block_view {
    // TODO
}

-(void)didAcceptFriendRequestPressedForProfileActionsView:(ProfileActionsView *)profile_actions_view {
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        api->profiles().send_friend_request(self->_profile->id);
        return YES;
    } withUICompletion:^{
        // TODO: verify friend status
        [self->_actions_view setFriendStatus:anixart::Profile::FriendStatus::Friends];
    }];
}

-(void)didAddToFriendsPressedForProfileActionsView:(ProfileActionsView *)profile_actions_view {
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        api->profiles().send_friend_request(self->_profile->id);
        return YES;
    } withUICompletion:^{
        // TODO: verify friend status
        [self->_actions_view setFriendStatus:anixart::Profile::FriendStatus::SendedRequest];
    }];
}

-(void)didCancelFriendRequestPressedForProfileActionsView:(ProfileActionsView *)profile_actions_view {
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        api->profiles().remove_friend_request(self->_profile->id);
        return YES;
    } withUICompletion:^{
        // TODO: verify friend status
        [self->_actions_view setFriendStatus:anixart::Profile::FriendStatus::NotFriends];
    }];
}

-(void)didEditPressedForProfileActionsView:(ProfileActionsView *)profile_actions_view {
    [self.navigationController pushViewController:[SettingsProfileViewController new] animated:YES];
}

-(void)didMessagePressedForProfileActionsView:(ProfileActionsView *)profile_actions_view {
    // TODO
}

-(void)didRejectFriendRequestPressedForProfileActionsView:(ProfileActionsView *)profile_actions_view {
    // TODO: check
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        api->profiles().remove_friend_request(self->_profile->id);
        return YES;
    } withUICompletion:^{
        // TODO: verify friend status
        [self->_actions_view setFriendStatus:anixart::Profile::FriendStatus::NotFriends];
    }];
}

-(void)didRemoveFromFriendsPressedForProfileActionsView:(ProfileActionsView *)profile_actions_view {
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        api->profiles().remove_friend_request(self->_profile->id);
        return YES;
    } withUICompletion:^{
        // TODO: verify friend status
        [self->_actions_view setFriendStatus:anixart::Profile::FriendStatus::RecievedRequest];
    }];
}

-(void)didReplyPressedForCommentsTableView:(UITableView *)table_view comment:(anixart::Comment::Ptr)comment {
    [self.navigationController pushViewController:[[CommentRepliesViewController alloc] initWithReplyToComment:comment] animated:YES];
}

-(void)onVotesShowAllPressed {
    [self.navigationController pushViewController:[[ReleasesVotesViewController alloc] initWithPages:_api_proxy.api->releases().profile_voted_releases(_profile->id, anixart::Release::ByVoteSort::Descending, 0)] animated:YES];
}

-(void)onListsShowAllPressed {
    ProfileListsPageViewController* view_controller = [[ProfileListsPageViewController alloc] initWithProfileID:_profile->id];
    view_controller.title = [NSString stringWithFormat:@"%@ %@", NSLocalizedString(@"app.profile.lists_pages", ""), TO_NSSTRING(_profile->username)];
    [self.navigationController pushViewController:view_controller animated:YES];
}

-(void)didReloadForLoadableView:(LoadableView*)loadable_view {
    [self loadProfile];
}

-(IBAction)onRefresh:(UIRefreshControl*)refresh_control {
    [self loadProfile];
}

@end
