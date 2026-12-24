//
//  ProfileListsPageViewController.mm
//  anibook
//
//  Anixart-style "Закладки" tab.
//

#import <Foundation/Foundation.h>
#import "ProfileListsPageViewController.h"
#import "AppColor.h"
#import "StringCvt.h"
#import "AppDataController.h"
#import "LibanixartApi.h"
#import "AniUIShared.h"
#import "SettingsViewController.h"
#import "ProfileViewController.h"
#import "CollectionsCollectionViewController.h"
#import "ReleasesHistoryTableViewController.h"
#import "ReleaseViewController.h"

@interface ProfileListsPageViewController () <AniTopBarViewDelegate>
{
    anixart::Profile::ListSort _lists_sort;
    anixart::ProfileID _profile_id;
}
@property(nonatomic) BOOL is_my_profile;
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, retain) AniTopBarView* top_bar;
@property(nonatomic, retain) AniChipsView* chips_view;
@property(nonatomic, retain) UILabel* count_label;
@property(nonatomic, retain) UIButton* sort_button;
@property(nonatomic, retain) UIButton* shuffle_button;
@property(nonatomic, retain) AniReleasesGridViewController* grid_controller;
@property(nonatomic) NSInteger selected_list_index;
@end

@implementation ProfileListsPageViewController

-(instancetype)initWithMyProfileID {
    return [self initWithProfileID:[[AppDataController sharedInstance] getMyProfileID]];
}
-(instancetype)initWithProfileID:(anixart::ProfileID)profile_id {
    self = [super init];
    _profile_id = profile_id;
    _lists_sort = anixart::Profile::ListSort::Descending;
    _is_my_profile = profile_id == [[AppDataController sharedInstance] getMyProfileID];
    _api_proxy = [LibanixartApi sharedInstance];
    // 0 Коллекции, 1 История, 2 Избранное, 3 Смотрю, 4 В планах, 5 Просмотрено, 6 Отложено, 7 Брошено
    _selected_list_index = 2;
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [AppColorProvider backgroundColor];
    [self setup];
    [self setupLayout];
    [self reloadCurrentList];
}
-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.navigationController.viewControllers.firstObject == self) {
        [self.navigationController setNavigationBarHidden:YES animated:NO];
    }
    [_top_bar reloadAvatar];
}
-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.navigationController.viewControllers.firstObject == self) {
        [self.navigationController setNavigationBarHidden:NO animated:NO];
    }
}

-(void)setup {
    _top_bar = [[AniTopBarView alloc] initWithDelegate:self];
    [self.view addSubview:_top_bar];

    _chips_view = [[AniChipsView alloc] initWithTitles:[self listTitles]];
    _chips_view.showsContainer = YES;
    __weak auto weak_self = self;
    _chips_view.onSelectionChanged = ^(NSInteger index) {
        [weak_self onChipSelected:index];
    };
    [self.view addSubview:_chips_view];
    [_chips_view setSelectedIndex:_selected_list_index animated:NO];

    _count_label = [UILabel new];
    _count_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    _count_label.textColor = AniSecondaryTextColor();
    _count_label.text = @"";
    [self.view addSubview:_count_label];

    _sort_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_sort_button setTitleColor:AniTextColor() forState:UIControlStateNormal];
    _sort_button.titleLabel.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightMedium];
    [_sort_button setImage:AniSymbol(@"arrow.up.arrow.down", 12, UIImageSymbolWeightSemibold) forState:UIControlStateNormal];
    _sort_button.tintColor = AniSecondaryTextColor();
    _sort_button.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
    _sort_button.imageEdgeInsets = UIEdgeInsetsMake(0, 6, 0, 0);
    [_sort_button addTarget:self action:@selector(onSortTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_sort_button];

    _shuffle_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_shuffle_button setImage:AniSymbol(@"shuffle", 16, UIImageSymbolWeightSemibold) forState:UIControlStateNormal];
    _shuffle_button.tintColor = AniTextColor();
    _shuffle_button.backgroundColor = AniSurfaceColor();
    _shuffle_button.layer.cornerRadius = 16;
    [_shuffle_button addTarget:self action:@selector(onShuffleTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:_shuffle_button];

    _grid_controller = [[AniReleasesGridViewController alloc] initWithAxis:UICollectionViewScrollDirectionVertical columns:3];
    _grid_controller.show_status_badge = YES;
    _grid_controller.additional_bottom_inset = 96.0;
    _grid_controller.onCountChanged = ^(NSUInteger count) {
        weak_self.count_label.text = [NSString stringWithFormat:NSLocalizedString(@"app.bookmarks.total", ""), (long)count];
    };
    [self addChildViewController:_grid_controller];
    [self.view addSubview:_grid_controller.view];
    [_grid_controller didMoveToParentViewController:self];

    [self updateSortTitle];
}

-(NSArray<NSString*>*)listTitles {
    return @[
        NSLocalizedString(@"app.profile.lists.collections", ""),
        NSLocalizedString(@"app.profile.lists.history", ""),
        NSLocalizedString(@"app.profile.lists.favorite", ""),
        NSLocalizedString(@"app.profile.list_status.watching", ""),
        NSLocalizedString(@"app.profile.list_status.plan", ""),
        NSLocalizedString(@"app.profile.list_status.watched", ""),
        NSLocalizedString(@"app.profile.list_status.holdon", ""),
        NSLocalizedString(@"app.profile.list_status.dropped", "")
    ];
}

-(void)setupLayout {
    _top_bar.translatesAutoresizingMaskIntoConstraints = NO;
    _chips_view.translatesAutoresizingMaskIntoConstraints = NO;
    _count_label.translatesAutoresizingMaskIntoConstraints = NO;
    _sort_button.translatesAutoresizingMaskIntoConstraints = NO;
    _shuffle_button.translatesAutoresizingMaskIntoConstraints = NO;
    _grid_controller.view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_top_bar.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [_top_bar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_top_bar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_top_bar.heightAnchor constraintEqualToConstant:52],

        [_chips_view.topAnchor constraintEqualToAnchor:_top_bar.bottomAnchor constant:2],
        [_chips_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [_chips_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [_chips_view.heightAnchor constraintEqualToConstant:46],

        [_count_label.topAnchor constraintEqualToAnchor:_chips_view.bottomAnchor constant:8],
        [_count_label.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [_count_label.centerYAnchor constraintEqualToAnchor:_sort_button.centerYAnchor],

        [_sort_button.topAnchor constraintEqualToAnchor:_chips_view.bottomAnchor constant:6],
        [_sort_button.trailingAnchor constraintEqualToAnchor:_shuffle_button.leadingAnchor constant:-8],
        [_sort_button.heightAnchor constraintEqualToConstant:32],

        [_shuffle_button.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [_shuffle_button.centerYAnchor constraintEqualToAnchor:_sort_button.centerYAnchor],
        [_shuffle_button.widthAnchor constraintEqualToConstant:32],
        [_shuffle_button.heightAnchor constraintEqualToConstant:32],

        [_grid_controller.view.topAnchor constraintEqualToAnchor:_shuffle_button.bottomAnchor constant:8],
        [_grid_controller.view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_grid_controller.view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_grid_controller.view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}

-(void)onChipSelected:(NSInteger)index {
    NSInteger previous_index = _selected_list_index;
    if (index == 0) {
        [_chips_view setSelectedIndex:previous_index animated:NO];
        [self.navigationController pushViewController:[[CollectionsCollectionViewController alloc] initWithPages:_api_proxy.api->collections().my_favorite_collections(0) axis:UICollectionViewScrollDirectionVertical] animated:YES];
        return;
    }
    if (index == 1) {
        [_chips_view setSelectedIndex:previous_index animated:NO];
        ReleasesHistoryTableViewController* history = [[ReleasesHistoryTableViewController alloc] initWithTableView:[UITableView new] pages:_api_proxy.api->releases().get_history(0)];
        [self.navigationController pushViewController:history animated:YES];
        return;
    }
    _selected_list_index = index;
    [self reloadCurrentList];
}

-(void)reloadCurrentList {
    if (!self.isViewLoaded) return;
    anixart::Pageable<anixart::Release>::UPtr pages;
    switch (_selected_list_index) {
        case 2:
            _grid_controller.show_favorite_icon = YES;
            pages = _api_proxy.api->releases().profile_favorites(_profile_id, _lists_sort, 0, 0);
            break;
        case 3:
            _grid_controller.show_favorite_icon = NO;
            pages = _api_proxy.api->releases().profile_list(_profile_id, anixart::Profile::ListStatus::Watching, _lists_sort, 0);
            break;
        case 4:
            _grid_controller.show_favorite_icon = NO;
            pages = _api_proxy.api->releases().profile_list(_profile_id, anixart::Profile::ListStatus::Plan, _lists_sort, 0);
            break;
        case 5:
            _grid_controller.show_favorite_icon = NO;
            pages = _api_proxy.api->releases().profile_list(_profile_id, anixart::Profile::ListStatus::Watched, _lists_sort, 0);
            break;
        case 6:
            _grid_controller.show_favorite_icon = NO;
            pages = _api_proxy.api->releases().profile_list(_profile_id, anixart::Profile::ListStatus::HoldOn, _lists_sort, 0);
            break;
        case 7:
            _grid_controller.show_favorite_icon = NO;
            pages = _api_proxy.api->releases().profile_list(_profile_id, anixart::Profile::ListStatus::Dropped, _lists_sort, 0);
            break;
        default:
            _grid_controller.show_favorite_icon = NO;
            pages = _api_proxy.api->releases().profile_list(_profile_id, anixart::Profile::ListStatus::Watching, _lists_sort, 0);
            break;
    }
    [_grid_controller setPages:std::move(pages)];
}

-(void)updateSortTitle {
    NSString* title = NSLocalizedString(@"app.bookmarks.sort.added", "");
    switch (_lists_sort) {
        case anixart::Profile::ListSort::Ascending:
            title = [title stringByAppendingString:@" ↑"];
            break;
        case anixart::Profile::ListSort::TitleAscending:
        case anixart::Profile::ListSort::TitleDescending:
            title = NSLocalizedString(@"app.bookmarks.sort.title", "");
            title = [title stringByAppendingString:(_lists_sort == anixart::Profile::ListSort::TitleDescending ? @" ↓" : @" ↑")];
            break;
        default:
            title = [title stringByAppendingString:@" ↓"];
            break;
    }
    [_sort_button setTitle:title forState:UIControlStateNormal];
}

-(void)onSortTapped {
    switch (_lists_sort) {
        case anixart::Profile::ListSort::Descending:
            _lists_sort = anixart::Profile::ListSort::Ascending;
            break;
        case anixart::Profile::ListSort::Ascending:
            _lists_sort = anixart::Profile::ListSort::TitleAscending;
            break;
        case anixart::Profile::ListSort::TitleAscending:
            _lists_sort = anixart::Profile::ListSort::TitleDescending;
            break;
        default:
            _lists_sort = anixart::Profile::ListSort::Descending;
            break;
    }
    [self updateSortTitle];
    [self reloadCurrentList];
}

-(void)onShuffleTapped {
    [self.navigationController pushViewController:[[ReleaseViewController alloc] initWithRandomRelease] animated:YES];
}

#pragma mark - AniTopBarViewDelegate

-(void)aniTopBarDidTapLogo:(AniTopBarView*)top_bar {
    // no-op
}
-(void)aniTopBarDidTapSettings:(AniTopBarView*)top_bar {
    [self.navigationController pushViewController:[SettingsViewController new] animated:YES];
}
-(void)aniTopBarDidTapNotifications:(AniTopBarView*)top_bar {
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:@"Уведомления" message:@"Новых уведомлений нет" preferredStyle:UIAlertControllerStyleAlert];
    [alert addAction:[UIAlertAction actionWithTitle:@"ОК" style:UIAlertActionStyleCancel handler:nil]];
    [self presentViewController:alert animated:YES completion:nil];
}
-(void)aniTopBarDidTapAvatar:(AniTopBarView*)top_bar {
    [self.navigationController pushViewController:[[ProfileViewController alloc] initWithMyProfile] animated:YES];
}
@end
