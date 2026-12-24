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
@property(nonatomic, retain) UIView* promo_card;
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
    _header_gradient.colors = @[
        (id)[UIColor colorWithRed:0xe9/255.0 green:0xf2/255.0 blue:0xff/255.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0xff/255.0 green:0xf0/255.0 blue:0xea/255.0 alpha:1.0].CGColor,
        (id)[[AppColorProvider backgroundColor] CGColor]
    ];
    _header_gradient.locations = @[@0.0, @0.55, @1.0];
    [self.view.layer insertSublayer:_header_gradient atIndex:0];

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

    _promo_card = [self makePromoCard];
    [self.view addSubview:_promo_card];

    _grid_controller = [[AniReleasesGridViewController alloc] initWithAxis:UICollectionViewScrollDirectionVertical columns:3];
    _grid_controller.show_status_badge = NO;
    _grid_controller.show_favorite_icon = NO;
    _grid_controller.additional_bottom_inset = 100.0;
    [self addChildViewController:_grid_controller];
    [self.view addSubview:_grid_controller.view];
    [_grid_controller didMoveToParentViewController:self];
}

-(UIView*)makePromoCard {
    UIView* card = [UIView new];
    card.backgroundColor = [UIColor colorWithRed:0x16/255.0 green:0x10/255.0 blue:0x10/255.0 alpha:1.0];
    card.layer.cornerRadius = 18;
    card.clipsToBounds = YES;

    CAGradientLayer* gradient = [CAGradientLayer layer];
    gradient.colors = @[
        (id)[UIColor colorWithRed:0x1b/255.0 green:0x10/255.0 blue:0x12/255.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0x38/255.0 green:0x12/255.0 blue:0x16/255.0 alpha:1.0].CGColor
    ];
    gradient.startPoint = CGPointMake(0, 0);
    gradient.endPoint = CGPointMake(1, 1);
    gradient.frame = CGRectMake(0, 0, 400, 120);
    gradient.name = @"promo_gradient";
    [card.layer insertSublayer:gradient atIndex:0];

    UIImageView* icon = [UIImageView new];
    icon.image = [UIImage imageNamed:@"LogoAnixart"];
    icon.contentMode = UIViewContentModeScaleAspectFit;
    icon.layer.cornerRadius = 10;
    icon.clipsToBounds = YES;
    icon.backgroundColor = [UIColor colorWithRed:0xf7/255.0 green:0xd8/255.0 blue:0x6e/255.0 alpha:1.0];

    UILabel* title = [UILabel new];
    title.text = @"Твои итоги 2026";
    title.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
    title.textColor = [UIColor whiteColor];

    UILabel* subtitle = [UILabel new];
    subtitle.text = @"Пора вспомнить лучшие моменты в Анискарте!";
    subtitle.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    subtitle.textColor = [UIColor colorWithWhite:0.82 alpha:1.0];
    subtitle.numberOfLines = 2;

    UIButton* button = [UIButton buttonWithType:UIButtonTypeCustom];
    [button setTitle:@"Смотреть" forState:UIControlStateNormal];
    [button setTitleColor:[UIColor colorWithRed:0x22/255.0 green:0x1a/255.0 blue:0x05/255.0 alpha:1.0] forState:UIControlStateNormal];
    button.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    button.backgroundColor = [UIColor colorWithRed:0xf2/255.0 green:0xcd/255.0 blue:0x6b/255.0 alpha:1.0];
    button.layer.cornerRadius = 16;
    [button addTarget:self action:@selector(onPromoTapped) forControlEvents:UIControlEventTouchUpInside];

    [card addSubview:icon];
    [card addSubview:title];
    [card addSubview:subtitle];
    [card addSubview:button];
    icon.translatesAutoresizingMaskIntoConstraints = NO;
    title.translatesAutoresizingMaskIntoConstraints = NO;
    subtitle.translatesAutoresizingMaskIntoConstraints = NO;
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [icon.topAnchor constraintEqualToAnchor:card.topAnchor constant:12],
        [icon.leadingAnchor constraintEqualToAnchor:card.leadingAnchor constant:12],
        [icon.widthAnchor constraintEqualToConstant:42],
        [icon.heightAnchor constraintEqualToConstant:42],

        [title.topAnchor constraintEqualToAnchor:card.topAnchor constant:12],
        [title.leadingAnchor constraintEqualToAnchor:icon.trailingAnchor constant:12],
        [title.trailingAnchor constraintLessThanOrEqualToAnchor:card.trailingAnchor constant:-12],

        [subtitle.topAnchor constraintEqualToAnchor:title.bottomAnchor constant:2],
        [subtitle.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [subtitle.trailingAnchor constraintLessThanOrEqualToAnchor:card.trailingAnchor constant:-12],

        [button.topAnchor constraintEqualToAnchor:subtitle.bottomAnchor constant:6],
        [button.leadingAnchor constraintEqualToAnchor:title.leadingAnchor],
        [button.widthAnchor constraintEqualToConstant:104],
        [button.heightAnchor constraintEqualToConstant:30]
    ]];
    return card;
}

-(void)setupLayout {
    _top_bar.translatesAutoresizingMaskIntoConstraints = NO;
    _chips_view.translatesAutoresizingMaskIntoConstraints = NO;
    _promo_card.translatesAutoresizingMaskIntoConstraints = NO;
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

        [_promo_card.topAnchor constraintEqualToAnchor:_chips_view.bottomAnchor constant:8],
        [_promo_card.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [_promo_card.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [_promo_card.heightAnchor constraintEqualToConstant:116],

        [_grid_controller.view.topAnchor constraintEqualToAnchor:_promo_card.bottomAnchor constant:6],
        [_grid_controller.view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_grid_controller.view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_grid_controller.view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}
-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _header_gradient.frame = CGRectMake(0, 0, self.view.bounds.size.width, 260);
    UIView* promo = _promo_card;
    for (CALayer* layer in promo.layer.sublayers) {
        if ([layer.name isEqualToString:@"promo_gradient"]) {
            layer.frame = promo.bounds;
        }
    }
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
-(void)onPromoTapped {
    [self.navigationController pushViewController:[ReleasesPopularPageViewController new] animated:YES];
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
