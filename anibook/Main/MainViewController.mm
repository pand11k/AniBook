//
//  MainViewController.m
//  anibook
//
//  Anixart-style home screen.
//

#import <Foundation/Foundation.h>
#import "MainViewController.h"
#import "AppColor.h"
#import "LibanixartApi.h"
#import "StringCvt.h"
#import "AniUIShared.h"
#import "SettingsViewController.h"
#import "ProfileViewController.h"
#import "ReleasesPopularPageViewController.h"

anixart::FilterPages::UPtr construct_filter_request_pages(anixart::Api* api, const std::optional<anixart::Release::Status> status, const std::optional<anixart::Release::Category> category) {
    anixart::requests::FilterRequest filter_request;
    filter_request.status = status;
    filter_request.category = category;
    return api->search().filter_search(filter_request, false, 0);
}

@interface MainViewController () <AniTopBarViewDelegate>
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, retain) CAGradientLayer* header_gradient;
@property(nonatomic, retain) AniTopBarView* top_bar;
@property(nonatomic, retain) AniChipsView* chips_view;
@property(nonatomic, retain) AniReleasesGridViewController* grid_controller;
@property(nonatomic) NSInteger selected_chip;
@end

@implementation MainViewController

-(void)viewDidLoad {
    [super viewDidLoad];
    _api_proxy = [LibanixartApi sharedInstance];
    _selected_chip = 0;

    [self setup];
    [self setupLayout];
    [self reloadData];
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
    self.view.backgroundColor = [AppColorProvider backgroundColor];

    _header_gradient = [CAGradientLayer layer];
    _header_gradient.locations = @[@0.0, @0.5, @1.0];
    _header_gradient.startPoint = CGPointMake(0, 0);
    _header_gradient.endPoint = CGPointMake(1, 0.35);
    [self.view.layer insertSublayer:_header_gradient atIndex:0];
    [self updateHeaderGradient];

    _top_bar = [[AniTopBarView alloc] initWithDelegate:self];
    [self.view addSubview:_top_bar];

    _chips_view = [[AniChipsView alloc] initWithTitles:@[
        @"Моя вкладка",
        @"Аниме",
        @"Дунхуа",
        @"Фильмы",
        @"Онгоинги",
        @"Завершённые"
    ]];
    _chips_view.showsContainer = YES;
    __weak auto weak_self = self;
    _chips_view.onSelectionChanged = ^(NSInteger index) {
        weak_self.selected_chip = index;
        [weak_self reloadData];
    };
    [self.view addSubview:_chips_view];

    _grid_controller = [[AniReleasesGridViewController alloc] initWithAxis:UICollectionViewScrollDirectionVertical columns:3];
    _grid_controller.show_status_badge = NO;
    _grid_controller.show_favorite_icon = NO;
    _grid_controller.additional_bottom_inset = 100.0;
    [self addChildViewController:_grid_controller];
    [self.view addSubview:_grid_controller.view];
    [_grid_controller didMoveToParentViewController:self];
}

-(void)setupLayout {
    _top_bar.translatesAutoresizingMaskIntoConstraints = NO;
    _chips_view.translatesAutoresizingMaskIntoConstraints = NO;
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

        [_grid_controller.view.topAnchor constraintEqualToAnchor:_chips_view.bottomAnchor constant:8],
        [_grid_controller.view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_grid_controller.view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_grid_controller.view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}
-(void)updateHeaderGradient {
    if (!_header_gradient) return;
    if (self.traitCollection.userInterfaceStyle == UIUserInterfaceStyleDark) {
        _header_gradient.colors = @[
            (id)[UIColor colorWithRed:0x24/255.0 green:0x30/255.0 blue:0x4a/255.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0x4a/255.0 green:0x28/255.0 blue:0x36/255.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0x12/255.0 green:0x12/255.0 blue:0x12/255.0 alpha:1.0].CGColor
        ];
    } else {
        _header_gradient.colors = @[
            (id)[UIColor colorWithRed:0xcf/255.0 green:0xdf/255.0 blue:0xff/255.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0xff/255.0 green:0xd6/255.0 blue:0xe2/255.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0xf2/255.0 green:0xf2/255.0 blue:0xf5/255.0 alpha:1.0].CGColor
        ];
    }
}
-(void)traitCollectionDidChange:(UITraitCollection*)previous_trait_collection {
    [super traitCollectionDidChange:previous_trait_collection];
    [self updateHeaderGradient];
}
-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _header_gradient.frame = CGRectMake(0, 0, self.view.bounds.size.width, 280);
}
-(void)reloadData {
    anixart::Api* api = _api_proxy.api;
    switch (_selected_chip) {
        case 0:
            [_grid_controller setPages:api->search().recomendations(0)];
            break;
        case 1:
            [_grid_controller setPages:construct_filter_request_pages(api, std::nullopt, std::nullopt)];
            break;
        case 2: {
            anixart::requests::SearchRequest request;
            request.query = "дунхуа";
            [_grid_controller setPages:api->search().release_search(request, 0)];
            break;
        }
        case 3:
            [_grid_controller setPages:construct_filter_request_pages(api, std::nullopt, anixart::Release::Category::Movies)];
            break;
        case 4:
            [_grid_controller setPages:construct_filter_request_pages(api, anixart::Release::Status::Ongoing, std::nullopt)];
            break;
        case 5:
            [_grid_controller setPages:construct_filter_request_pages(api, anixart::Release::Status::Finished, std::nullopt)];
            break;
        default:
            [_grid_controller setPages:construct_filter_request_pages(api, std::nullopt, std::nullopt)];
            break;
    }
}
-(void)aniTopBarDidTapLogo:(AniTopBarView*)top_bar {
    if (_grid_controller.isViewLoaded && _grid_controller.view.subviews.count > 0) {
        for (UIView* view in _grid_controller.view.subviews) {
            if ([view isKindOfClass:UICollectionView.class]) {
                [(UICollectionView*)view setContentOffset:CGPointZero animated:YES];
            }
        }
    }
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
