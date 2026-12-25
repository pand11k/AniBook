//
//  MainTabBarController.mm
//  anibook
//
//  Created by Toilettrauma on 28.08.2024.
//

#import <Foundation/Foundation.h>
#import "MainTabBarController.h"
#import "MainViewController.h"
#import "DiscoverViewController.h"
#import "FeedViewController.h"
#import "ProfileListsPageViewController.h"
#import "AppColor.h"
#import "SearchViewController.h"
#import "LibanixartApi.h"
#import "StringCvt.h"
#import "AppDataController.h"
#import "ReleasesViewController.h"
#import "ReleasesHistoryTableViewController.h"
#import "ReleasesSearchHistoryTableViewController.h"
#import "ProfilesTableViewController.h"
#import "AniUIShared.h"

@interface ReleasesSearchController : UIViewController <SearchViewControllerDataSource, SearchViewControllerDelegate, ReleasesSearchHistoryTableViewControllerDelegate>
@property(nonatomic, strong) AppDataController* app_data_controller;
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, retain) SearchViewController* search_view_controller;
@property(nonatomic, retain) ReleasesViewController* view_controller;

-(instancetype)initWithQuery:(NSString*)query;
-(void)setQuery:(NSString*)query;
@end

@class AniFloatingTabBar;

@interface MainTabBarController () <UINavigationControllerDelegate>
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, strong) AppDataController* app_data_controller;
@property(nonatomic, retain) ReleasesSearchController* search_controller;
@property(nonatomic, retain) AniFloatingTabBar* floating_tab_bar;
@end

@implementation ReleasesSearchController

-(instancetype)initWithQuery:(NSString*)query {
    self = [super init];
    _app_data_controller = [AppDataController sharedInstance];
    _api_proxy = [LibanixartApi sharedInstance];
    [self setQuery:query];
    return self;
}
-(void)setQuery:(NSString *)query {
    anixart::requests::SearchRequest request;
    request.query = TO_STDSTRING(query);
    anixart::ReleaseSearchPages::UPtr pages = _api_proxy.api->search().release_search(request, 0);
    _view_controller = [[ReleasesViewController alloc] initWithPages:std::move(pages)];
    _search_view_controller = [[SearchViewController alloc] initWithContentViewController:_view_controller];
    _search_view_controller.search_bar_placeholder = NSLocalizedString(@"app.release.search.placeholder", "");
    [_search_view_controller setSearchText:query];
    _search_view_controller.data_source = self;
    _search_view_controller.delegate = self;
}
-(UIViewController*)inlineViewControllerForSearchViewController:(SearchViewController*)search_view_controller {
    ReleasesSearchHistoryTableViewController* view_controller = [ReleasesSearchHistoryTableViewController new];
    view_controller.delegate = self;
    return view_controller;
}
-(void)searchViewController:(SearchViewController*)search_view_controller didSearchWithQuery:(NSString*)query {
    [_app_data_controller addSearchHistoryItem:query];
    anixart::requests::SearchRequest request;
    request.query = TO_STDSTRING(query);
    anixart::ReleaseSearchPages::UPtr pages = _api_proxy.api->search().release_search(request, 0);
    [_view_controller setPages:std::move(pages)];
}
-(void)releasesSearchHistoryTableViewController:(ReleasesHistoryTableViewController*)history_table_view_controller didSelectHistoryItem:(NSString*)item_name {
    [_search_view_controller setSearchText:item_name];
    [_search_view_controller endSearching];
    anixart::requests::SearchRequest request;
    request.query = TO_STDSTRING(item_name);
    anixart::ReleaseSearchPages::UPtr pages = _api_proxy.api->search().release_search(request, 0);
    [_view_controller setPages:std::move(pages)];
}
@end

#pragma mark - Floating Tab Bar

@interface AniFloatingTabButton : UIControl
@property(nonatomic, copy) NSString* title_text;
@property(nonatomic, retain) UIImageView* icon_view;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) UIView* pill_view;
@property(nonatomic) BOOL selected_state;
-(instancetype)initWithTitle:(NSString*)title symbol:(NSString*)symbol;
@end

@implementation AniFloatingTabButton
-(instancetype)initWithTitle:(NSString*)title symbol:(NSString*)symbol {
    self = [super initWithFrame:CGRectZero];
    _title_text = title;
    _pill_view = [UIView new];
    _pill_view.userInteractionEnabled = NO;
    _pill_view.layer.cornerRadius = 21;
    [self addSubview:_pill_view];

    _icon_view = [UIImageView new];
    _icon_view.image = AniSymbol(symbol, 20, UIImageSymbolWeightSemibold);
    _icon_view.contentMode = UIViewContentModeScaleAspectFit;
    _icon_view.userInteractionEnabled = NO;
    [self addSubview:_icon_view];

    _title_label = [UILabel new];
    _title_label.text = title;
    _title_label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    _title_label.userInteractionEnabled = NO;
    [self addSubview:_title_label];
    return self;
}
-(void)setSelected_state:(BOOL)selected_state {
    _selected_state = selected_state;
    _pill_view.hidden = !selected_state;
    _title_label.hidden = !selected_state;
    _pill_view.backgroundColor = AniPillColor();
    _icon_view.tintColor = selected_state ? AniCoralColor() : AniSecondaryTextColor();
    _title_label.textColor = AniCoralColor();
    [self setNeedsLayout];
}
-(void)layoutSubviews {
    [super layoutSubviews];
    CGFloat h = self.bounds.size.height;
    CGFloat w = self.bounds.size.width;
    _pill_view.frame = CGRectMake(0, 0, w, h);
    if (_selected_state) {
        _icon_view.frame = CGRectMake(13, (h - 20) / 2.0, 20, 20);
        CGFloat title_x = 13 + 20 + 5;
        _title_label.frame = CGRectMake(title_x, 0, MAX(w - title_x - 8, 0), h);
    } else {
        _icon_view.frame = CGRectMake((w - 22) / 2.0, (h - 22) / 2.0, 22, 22);
        _title_label.frame = CGRectZero;
    }
}
@end

@interface AniFloatingTabBar : UIView
@property(nonatomic, retain) UIView* capsule_view;
@property(nonatomic, retain) UIButton* search_button;
@property(nonatomic, retain) NSArray<AniFloatingTabButton*>* buttons;
@property(nonatomic) NSInteger selected_index;
@property(nonatomic) BOOL search_hidden;
@property(nonatomic, copy) void(^onSelect)(NSInteger index);
@property(nonatomic, copy) void(^onSearch)(void);
-(void)setSelectedIndex:(NSInteger)index animated:(BOOL)animated;
@end

@implementation AniFloatingTabBar

-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    self.backgroundColor = [UIColor clearColor];

    _capsule_view = [UIView new];
    _capsule_view.backgroundColor = AniCardColor();
    _capsule_view.layer.shadowColor = [UIColor blackColor].CGColor;
    _capsule_view.layer.shadowOpacity = 0.14;
    _capsule_view.layer.shadowRadius = 16;
    _capsule_view.layer.shadowOffset = CGSizeMake(0, 6);
    [self addSubview:_capsule_view];

    _search_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_search_button setImage:AniSymbol(@"magnifyingglass", 21, UIImageSymbolWeightSemibold) forState:UIControlStateNormal];
    _search_button.tintColor = AniCoralColor();
    _search_button.backgroundColor = AniCardColor();
    _search_button.layer.cornerRadius = 28;
    _search_button.layer.shadowColor = [UIColor blackColor].CGColor;
    _search_button.layer.shadowOpacity = 0.14;
    _search_button.layer.shadowRadius = 16;
    _search_button.layer.shadowOffset = CGSizeMake(0, 6);
    [_search_button addTarget:self action:@selector(onSearchTapped) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_search_button];

    NSArray<NSArray<NSString*>*>* items = @[
        @[NSLocalizedString(@"app.main_tab_bar.main_tab.title", ""), @"house.fill"],
        @[NSLocalizedString(@"app.main_tab_bar.discover_tab.title", ""), @"safari.fill"],
        @[NSLocalizedString(@"app.main_tab_bar.bookmarks_tab.title", ""), @"bookmark.fill"],
        @[NSLocalizedString(@"app.main_tab_bar.feed_tab.title", ""), @"rectangle.stack.fill"]
    ];
    NSMutableArray<AniFloatingTabButton*>* buttons = [NSMutableArray array];
    NSInteger index = 0;
    for (NSArray<NSString*>* item in items) {
        AniFloatingTabButton* button = [[AniFloatingTabButton alloc] initWithTitle:item[0] symbol:item[1]];
        button.tag = index;
        [button addTarget:self action:@selector(onButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [_capsule_view addSubview:button];
        [buttons addObject:button];
        index++;
    }
    _buttons = buttons;
    _selected_index = 0;
    [self updateButtonStates];
    return self;
}
-(void)updateButtonStates {
    for (AniFloatingTabButton* button in _buttons) {
        button.selected_state = (button.tag == _selected_index);
    }
}
-(void)setSelectedIndex:(NSInteger)index animated:(BOOL)animated {
    _selected_index = index;
    _search_hidden = (index == 3);
    _search_button.hidden = _search_hidden;
    [self updateButtonStates];
    if (animated) {
        [UIView animateWithDuration:0.25 animations:^{
            [self setNeedsLayout];
            [self layoutIfNeeded];
        }];
    } else {
        [self setNeedsLayout];
    }
}
-(void)layoutSubviews {
    [super layoutSubviews];
    CGFloat w = self.bounds.size.width;
    CGFloat h = self.bounds.size.height;
    CGFloat search_size = 56.0;
    CGFloat search_x = w - 16.0 - search_size;
    _search_button.frame = CGRectMake(search_x, (h - search_size) / 2.0, search_size, search_size);
    _search_button.layer.cornerRadius = search_size / 2.0;

    CGFloat capsule_x = 16.0;
    CGFloat capsule_right = _search_hidden ? (w - 16.0) : (search_x - 10.0);
    CGRect capsule_frame = CGRectMake(capsule_x, 0, MAX(capsule_right - capsule_x, 120.0), h);
    _capsule_view.frame = capsule_frame;
    _capsule_view.layer.cornerRadius = h / 2.0;

    if (_buttons.count == 0) return;
    CGFloat button_height = 42.0;
    CGFloat spacing = 2.0;
    NSMutableArray<NSNumber*>* widths = [NSMutableArray array];
    CGFloat total_width = 0;
    for (AniFloatingTabButton* button in _buttons) {
        CGFloat width = 48.0;
        if (button.tag == _selected_index) {
            CGFloat title_width = [button.title_text sizeWithAttributes:@{NSFontAttributeName: [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold]}].width;
            width = MIN(13 + 20 + 5 + ceil(title_width) + 12, 136.0);
        }
        [widths addObject:@(width)];
        total_width += width;
    }
    total_width += spacing * MAX((NSInteger)_buttons.count - 1, 0);
    CGFloat x = capsule_frame.size.width / 2.0 - total_width / 2.0;
    CGFloat y = (h - button_height) / 2.0;
    for (NSUInteger i = 0; i < _buttons.count; i++) {
        CGFloat width = widths[i].doubleValue;
        _buttons[i].frame = CGRectMake(x, y, width, button_height);
        x += width + spacing;
    }
}
-(void)onButtonTapped:(AniFloatingTabButton*)sender {
    NSInteger index = sender.tag;
    if (index == _selected_index) return;
    if (_onSelect) _onSelect(index);
}
-(void)onSearchTapped {
    if (_onSearch) _onSearch();
}
@end

@implementation MainTabBarController

-(instancetype)init {
    self = [super init];
    _api_proxy = [LibanixartApi sharedInstance];
    _app_data_controller = [AppDataController sharedInstance];
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    self.delegate = self;
    self.tabBar.hidden = YES;
    self.view.backgroundColor = [AppColorProvider backgroundColor];

    [self setupTabs];
    [self setupFloatingTabBar];
}

-(void)setupTabs {
    MainViewController* main_controller = [MainViewController new];
    DiscoverViewController* discover_controller = [DiscoverViewController new];
    ProfileListsPageViewController* bookmarks_controller = [[ProfileListsPageViewController alloc] initWithMyProfileID];
    FeedViewController* feed_controller = [FeedViewController new];
    __weak auto weak_self = self;
    feed_controller.onSearchTapped = ^{
        [weak_self openSearch];
    };

    _main_nav_controller = [[UINavigationController alloc] initWithRootViewController:main_controller];
    _discover_nav_controller = [[UINavigationController alloc] initWithRootViewController:discover_controller];
    _bookmarks_nav_controller = [[UINavigationController alloc] initWithRootViewController:bookmarks_controller];
    _feed_nav_controller = [[UINavigationController alloc] initWithRootViewController:feed_controller];

    UINavigationController* navs[] = {_main_nav_controller, _discover_nav_controller, _bookmarks_nav_controller, _feed_nav_controller};
    for (int i = 0; i < 4; i++) {
        navs[i].navigationBarHidden = YES;
        navs[i].delegate = self;
        navs[i].additionalSafeAreaInsets = UIEdgeInsetsMake(0, 0, 70, 0);
    }

    [self setViewControllers:@[
        _main_nav_controller,
        _discover_nav_controller,
        _bookmarks_nav_controller,
        _feed_nav_controller
    ]];
}

-(void)setupFloatingTabBar {
    _floating_tab_bar = [[AniFloatingTabBar alloc] initWithFrame:CGRectZero];
    __weak auto weak_self = self;
    _floating_tab_bar.onSelect = ^(NSInteger index) {
        [weak_self selectTabAtIndex:index];
    };
    _floating_tab_bar.onSearch = ^{
        [weak_self openSearch];
    };
    [self.view addSubview:_floating_tab_bar];
    _floating_tab_bar.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_floating_tab_bar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_floating_tab_bar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_floating_tab_bar.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-6],
        [_floating_tab_bar.heightAnchor constraintEqualToConstant:56]
    ]];
    [self updateFloatingTabBarVisibility];
}

-(void)selectTabAtIndex:(NSInteger)index {
    if (index < 0 || index >= (NSInteger)self.viewControllers.count) return;
    self.selectedIndex = index;
    [_floating_tab_bar setSelectedIndex:index animated:YES];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    self.tabBar.hidden = YES;
    [self.view bringSubviewToFront:_floating_tab_bar];
}

-(void)updateFloatingTabBarVisibility {
    UINavigationController* nav_controller = (UINavigationController*)self.selectedViewController;
    BOOL is_root = ![nav_controller isKindOfClass:UINavigationController.class] || nav_controller.topViewController == nav_controller.viewControllers.firstObject;
    _floating_tab_bar.hidden = !is_root;
    if ([nav_controller isKindOfClass:UINavigationController.class]) {
        nav_controller.additionalSafeAreaInsets = is_root ? UIEdgeInsetsMake(0, 0, 70, 0) : UIEdgeInsetsZero;
    }
}

-(void)navigationController:(UINavigationController*)navigation_controller willShowViewController:(UIViewController*)view_controller animated:(BOOL)animated {
    [self updateFloatingTabBarVisibility];
}

-(void)tabBarController:(UITabBarController*)tab_bar_controller didSelectViewController:(UIViewController*)view_controller {
    [self updateFloatingTabBarVisibility];
}

-(void)openSearch {
    UINavigationController* nav_controller = (UINavigationController*)self.selectedViewController;
    if (!_search_controller) {
        _search_controller = [[ReleasesSearchController alloc] initWithQuery:@""];
    }
    if ([nav_controller isKindOfClass:UINavigationController.class]) {
        if (nav_controller.topViewController == _search_controller.search_view_controller) return;
        [nav_controller pushViewController:_search_controller.search_view_controller animated:YES];
    }
}

@end
