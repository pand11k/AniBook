//
//  DiscoverViewController.m
//  anibook
//
//  Anixart-style overview screen.
//

#import <Foundation/Foundation.h>
#import "DiscoverViewController.h"
#import "ReleaseViewController.h"
#import "LibanixartApi.h"
#import "StringCvt.h"
#import "AppColor.h"
#import "AniUIShared.h"
#import "SettingsViewController.h"
#import "ProfileViewController.h"
#import "FilterViewController.h"
#import "ReleasesPopularPageViewController.h"
#import "ReleasesViewController.h"
#import "CollectionsCollectionViewController.h"

@interface AniBannerCell : UICollectionViewCell
@property(nonatomic, retain) LoadableImageView* image_view;
@property(nonatomic, retain) CAGradientLayer* gradient_layer;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) UILabel* description_label;
+(NSString*)getIdentifier;
-(void)setImageUrl:(NSURL*)url title:(NSString*)title description:(NSString*)description;
@end

@implementation AniBannerCell

+(NSString*)getIdentifier {
    return @"AniBannerCell";
}
-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];

    self.contentView.layer.cornerRadius = 18;
    self.contentView.clipsToBounds = YES;
    self.contentView.backgroundColor = AniSurfaceColor();

    _image_view = [LoadableImageView new];
    _image_view.contentMode = UIViewContentModeScaleAspectFill;
    _image_view.clipsToBounds = YES;

    _gradient_layer = [CAGradientLayer layer];
    _gradient_layer.colors = @[
        (id)[UIColor colorWithWhite:0.0 alpha:0.0].CGColor,
        (id)[UIColor colorWithWhite:0.0 alpha:0.7].CGColor
    ];
    _gradient_layer.startPoint = CGPointMake(0, 0.3);
    _gradient_layer.endPoint = CGPointMake(0, 1);

    _title_label = [UILabel new];
    _title_label.font = [UIFont systemFontOfSize:17 weight:UIFontWeightBold];
    _title_label.textColor = [UIColor whiteColor];
    _title_label.numberOfLines = 1;

    _description_label = [UILabel new];
    _description_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];
    _description_label.textColor = [UIColor colorWithWhite:1.0 alpha:0.88];
    _description_label.numberOfLines = 2;

    [self.contentView addSubview:_image_view];
    [self.contentView.layer addSublayer:_gradient_layer];
    [self.contentView addSubview:_title_label];
    [self.contentView addSubview:_description_label];

    _image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    _description_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_image_view.topAnchor constraintEqualToAnchor:self.contentView.topAnchor],
        [_image_view.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor],
        [_image_view.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor],
        [_image_view.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor],

        [_description_label.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:14],
        [_description_label.trailingAnchor constraintLessThanOrEqualToAnchor:self.contentView.trailingAnchor constant:-14],
        [_description_label.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-12],

        [_title_label.leadingAnchor constraintEqualToAnchor:_description_label.leadingAnchor],
        [_title_label.trailingAnchor constraintLessThanOrEqualToAnchor:self.contentView.trailingAnchor constant:-14],
        [_title_label.bottomAnchor constraintEqualToAnchor:_description_label.topAnchor constant:-3]
    ]];
    return self;
}
-(void)layoutSubviews {
    [super layoutSubviews];
    _gradient_layer.frame = self.contentView.bounds;
}
-(void)setImageUrl:(NSURL*)url title:(NSString*)title description:(NSString*)description {
    if (url) [_image_view tryLoadImageWithURL:url];
    _title_label.text = title;
    _description_label.text = description;
}
@end

@protocol AniQuickActionsViewDelegate <NSObject>
-(void)aniQuickActionsView:(UIView*)view didSelectIndex:(NSInteger)index;
@end

@interface AniQuickActionButton : UIControl
@property(nonatomic, retain) UIView* icon_container;
@property(nonatomic, retain) UIImageView* icon_view;
@property(nonatomic, retain) UILabel* title_label;
-(instancetype)initWithTitle:(NSString*)title symbol:(NSString*)symbol;
@end

@implementation AniQuickActionButton

-(instancetype)initWithTitle:(NSString*)title symbol:(NSString*)symbol {
    self = [super initWithFrame:CGRectZero];

    _icon_container = [UIView new];
    _icon_container.backgroundColor = AniSurfaceColor();
    _icon_container.layer.cornerRadius = 17;
    _icon_container.userInteractionEnabled = NO;

    _icon_view = [UIImageView new];
    _icon_view.image = AniSymbol(symbol, 21, UIImageSymbolWeightSemibold);
    _icon_view.tintColor = AniCoralColor();
    _icon_view.contentMode = UIViewContentModeScaleAspectFit;
    _icon_view.userInteractionEnabled = NO;

    _title_label = [UILabel new];
    _title_label.text = title;
    _title_label.font = [UIFont systemFontOfSize:11.5 weight:UIFontWeightSemibold];
    _title_label.textColor = AniTextColor();
    _title_label.textAlignment = NSTextAlignmentCenter;
    _title_label.adjustsFontSizeToFitWidth = YES;
    _title_label.minimumScaleFactor = 0.8;
    _title_label.userInteractionEnabled = NO;

    [self addSubview:_icon_container];
    [_icon_container addSubview:_icon_view];
    [self addSubview:_title_label];

    _icon_container.translatesAutoresizingMaskIntoConstraints = NO;
    _icon_view.translatesAutoresizingMaskIntoConstraints = NO;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_icon_container.topAnchor constraintEqualToAnchor:self.topAnchor constant:2],
        [_icon_container.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [_icon_container.widthAnchor constraintEqualToConstant:54],
        [_icon_container.heightAnchor constraintEqualToConstant:54],

        [_icon_view.centerXAnchor constraintEqualToAnchor:_icon_container.centerXAnchor],
        [_icon_view.centerYAnchor constraintEqualToAnchor:_icon_container.centerYAnchor],
        [_icon_view.widthAnchor constraintEqualToConstant:24],
        [_icon_view.heightAnchor constraintEqualToConstant:24],

        [_title_label.topAnchor constraintEqualToAnchor:_icon_container.bottomAnchor constant:7],
        [_title_label.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:1],
        [_title_label.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-1],
        [_title_label.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]
    ]];
    return self;
}
@end

@interface AniQuickActionsView : UIView
@property(nonatomic, weak) id<AniQuickActionsViewDelegate> delegate;
-(instancetype)initWithDelegate:(id<AniQuickActionsViewDelegate>)delegate;
@end

@implementation AniQuickActionsView

-(instancetype)initWithDelegate:(id<AniQuickActionsViewDelegate>)delegate {
    self = [super initWithFrame:CGRectZero];
    _delegate = delegate;

    NSArray<NSArray<NSString*>*>* items = @[
        @[@"Популярное", @"flame.fill"],
        @[@"Расписание", @"calendar"],
        @[@"Коллекции", @"rectangle.stack.fill"],
        @[@"Фильтр", @"slider.horizontal.3"],
        @[@"Рандом", @"shuffle"]
    ];
    UIStackView* stack = [UIStackView new];
    stack.axis = UILayoutConstraintAxisHorizontal;
    stack.distribution = UIStackViewDistributionFillEqually;
    stack.alignment = UIStackViewAlignmentFill;
    stack.spacing = 4;
    NSInteger index = 0;
    for (NSArray<NSString*>* item in items) {
        AniQuickActionButton* button = [[AniQuickActionButton alloc] initWithTitle:item[0] symbol:item[1]];
        button.tag = index;
        [button addTarget:self action:@selector(onButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [stack addArrangedSubview:button];
        index++;
    }
    [self addSubview:stack];
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:self.topAnchor constant:4],
        [stack.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:10],
        [stack.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-10],
        [stack.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]
    ]];
    return self;
}
-(void)onButtonTapped:(UIControl*)sender {
    if ([_delegate respondsToSelector:@selector(aniQuickActionsView:didSelectIndex:)]) {
        [_delegate aniQuickActionsView:self didSelectIndex:sender.tag];
    }
}
@end

@interface DiscoverViewController () <AniTopBarViewDelegate, UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, AniQuickActionsViewDelegate>
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, retain) CAGradientLayer* header_gradient;
@property(nonatomic, retain) AniTopBarView* top_bar;
@property(nonatomic, retain) UIScrollView* scroll_view;
@property(nonatomic, retain) UIStackView* content_stack;
@property(nonatomic, retain) UICollectionView* banner_collection;
@property(nonatomic, retain) AniReleasesGridViewController* watching_grid;
@property(nonatomic, retain) AniReleasesGridViewController* discussing_grid;
@property(nonatomic, retain) AniReleasesGridViewController* recommend_grid;
@end

@implementation DiscoverViewController {
    std::vector<anixart::Interesting::Ptr> _interesting_arr;
}

-(instancetype)init {
    self = [super init];
    _api_proxy = [LibanixartApi sharedInstance];
    return self;
}
-(void)viewDidLoad {
    [super viewDidLoad];
    [self setup];
    [self setupLayout];
    [self refresh];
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
        (id)[UIColor colorWithRed:0xee/255.0 green:0xf5/255.0 blue:0xff/255.0 alpha:1.0].CGColor,
        (id)[UIColor colorWithRed:0xff/255.0 green:0xf2/255.0 blue:0xed/255.0 alpha:1.0].CGColor,
        (id)[[AppColorProvider backgroundColor] CGColor]
    ];
    _header_gradient.locations = @[@0.0, @0.5, @1.0];
    [self.view.layer insertSublayer:_header_gradient atIndex:0];

    _top_bar = [[AniTopBarView alloc] initWithDelegate:self];
    [self.view addSubview:_top_bar];

    _scroll_view = [UIScrollView new];
    _scroll_view.showsVerticalScrollIndicator = NO;
    _scroll_view.contentInset = UIEdgeInsetsMake(0, 0, 100, 0);
    [self.view addSubview:_scroll_view];

    _content_stack = [UIStackView new];
    _content_stack.axis = UILayoutConstraintAxisVertical;
    _content_stack.alignment = UIStackViewAlignmentFill;
    _content_stack.spacing = 12;
    [_scroll_view addSubview:_content_stack];

    UICollectionViewFlowLayout* banner_layout = [UICollectionViewFlowLayout new];
    banner_layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    banner_layout.sectionInset = UIEdgeInsetsMake(0, 16, 0, 16);
    banner_layout.minimumLineSpacing = 10;
    _banner_collection = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:banner_layout];
    [_banner_collection registerClass:AniBannerCell.class forCellWithReuseIdentifier:[AniBannerCell getIdentifier]];
    _banner_collection.dataSource = self;
    _banner_collection.delegate = self;
    _banner_collection.backgroundColor = [UIColor clearColor];
    _banner_collection.showsHorizontalScrollIndicator = NO;
    _banner_collection.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    [_content_stack addArrangedSubview:_banner_collection];

    AniQuickActionsView* quick_actions = [[AniQuickActionsView alloc] initWithDelegate:self];
    [_content_stack addArrangedSubview:quick_actions];

    [_content_stack addArrangedSubview:[self makeSectionHeaderWithTitle:@"Смотрят сейчас" showAll:YES tag:1]];
    _watching_grid = [[AniReleasesGridViewController alloc] initWithAxis:UICollectionViewScrollDirectionHorizontal itemWidth:132 itemHeight:252];
    _watching_grid.show_status_badge = YES;
    [self addChildViewController:_watching_grid];
    [_content_stack addArrangedSubview:_watching_grid.view];
    [_watching_grid didMoveToParentViewController:self];

    [_content_stack addArrangedSubview:[self makeSectionHeaderWithTitle:@"Обсуждаемое сегодня" showAll:YES tag:2]];
    _discussing_grid = [[AniReleasesGridViewController alloc] initWithAxis:UICollectionViewScrollDirectionHorizontal itemWidth:132 itemHeight:252];
    [self addChildViewController:_discussing_grid];
    [_content_stack addArrangedSubview:_discussing_grid.view];
    [_discussing_grid didMoveToParentViewController:self];

    [_content_stack addArrangedSubview:[self makeSectionHeaderWithTitle:@"Рекомендации" showAll:NO tag:0]];
    _recommend_grid = [[AniReleasesGridViewController alloc] initWithAxis:UICollectionViewScrollDirectionHorizontal itemWidth:132 itemHeight:252];
    [self addChildViewController:_recommend_grid];
    [_content_stack addArrangedSubview:_recommend_grid.view];
    [_recommend_grid didMoveToParentViewController:self];
}

-(UIView*)makeSectionHeaderWithTitle:(NSString*)title showAll:(BOOL)show_all tag:(NSInteger)tag {
    UIView* container = [UIView new];
    UILabel* label = [UILabel new];
    label.text = title;
    label.font = [UIFont systemFontOfSize:20 weight:UIFontWeightBold];
    label.textColor = AniTextColor();
    [container addSubview:label];
    label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [label.leadingAnchor constraintEqualToAnchor:container.leadingAnchor constant:16],
        [label.centerYAnchor constraintEqualToAnchor:container.centerYAnchor],
        [label.topAnchor constraintGreaterThanOrEqualToAnchor:container.topAnchor constant:2],
        [label.bottomAnchor constraintLessThanOrEqualToAnchor:container.bottomAnchor constant:-2]
    ]];
    if (show_all) {
        UIButton* button = [UIButton buttonWithType:UIButtonTypeCustom];
        [button setTitle:@"Показать все" forState:UIControlStateNormal];
        [button setTitleColor:AniCoralColor() forState:UIControlStateNormal];
        button.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
        button.tag = tag;
        [button addTarget:self action:@selector(onShowAllTapped:) forControlEvents:UIControlEventTouchUpInside];
        [container addSubview:button];
        button.translatesAutoresizingMaskIntoConstraints = NO;
        [NSLayoutConstraint activateConstraints:@[
            [button.trailingAnchor constraintEqualToAnchor:container.trailingAnchor constant:-16],
            [button.centerYAnchor constraintEqualToAnchor:container.centerYAnchor]
        ]];
    }
    [container.heightAnchor constraintEqualToConstant:32].active = YES;
    return container;
}
-(void)setupLayout {
    _top_bar.translatesAutoresizingMaskIntoConstraints = NO;
    _scroll_view.translatesAutoresizingMaskIntoConstraints = NO;
    _content_stack.translatesAutoresizingMaskIntoConstraints = NO;
    _banner_collection.translatesAutoresizingMaskIntoConstraints = NO;
    _watching_grid.view.translatesAutoresizingMaskIntoConstraints = NO;
    _discussing_grid.view.translatesAutoresizingMaskIntoConstraints = NO;
    _recommend_grid.view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_top_bar.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [_top_bar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_top_bar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_top_bar.heightAnchor constraintEqualToConstant:52],

        [_scroll_view.topAnchor constraintEqualToAnchor:_top_bar.bottomAnchor],
        [_scroll_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_scroll_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_scroll_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],

        [_content_stack.topAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.topAnchor],
        [_content_stack.leadingAnchor constraintEqualToAnchor:_scroll_view.frameLayoutGuide.leadingAnchor],
        [_content_stack.trailingAnchor constraintEqualToAnchor:_scroll_view.frameLayoutGuide.trailingAnchor],
        [_content_stack.bottomAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.bottomAnchor],

        [_banner_collection.heightAnchor constraintEqualToConstant:162],
        [_watching_grid.view.heightAnchor constraintEqualToConstant:252],
        [_discussing_grid.view.heightAnchor constraintEqualToConstant:252],
        [_recommend_grid.view.heightAnchor constraintEqualToConstant:252]
    ]];
}
-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _header_gradient.frame = CGRectMake(0, 0, self.view.bounds.size.width, 240);
}
-(void)refresh {
    __block std::vector<anixart::Interesting::Ptr> new_items;
    __weak auto weak_self = self;
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        new_items = api->search().interesting()->get();
        return YES;
    } withUICompletion:^{
        DiscoverViewController* strong_self = weak_self;
        if (!strong_self) return;
        strong_self->_interesting_arr = std::move(new_items);
        [strong_self.banner_collection reloadData];
    }];

    [_watching_grid setPages:_api_proxy.api->search().currently_watching(0)];
    [_discussing_grid setPages:_api_proxy.api->search().discussing()];
    [_recommend_grid setPages:_api_proxy.api->search().recomendations(0)];
}
-(void)onShowAllTapped:(UIButton*)sender {
    if (sender.tag == 1) {
        [self.navigationController pushViewController:[[ReleasesViewController alloc] initWithPages:_api_proxy.api->search().currently_watching(0)] animated:YES];
    } else if (sender.tag == 2) {
        [self.navigationController pushViewController:[[ReleasesViewController alloc] initWithPages:_api_proxy.api->search().discussing()] animated:YES];
    }
}
-(void)aniQuickActionsView:(UIView*)view didSelectIndex:(NSInteger)index {
    switch (index) {
        case 0:
            [self.navigationController pushViewController:[ReleasesPopularPageViewController new] animated:YES];
            break;
        case 1: {
            anixart::requests::FilterRequest request;
            request.status = anixart::Release::Status::Upcoming;
            [self.navigationController pushViewController:[[ReleasesViewController alloc] initWithPages:_api_proxy.api->search().filter_search(request, false, 0)] animated:YES];
            break;
        }
        case 2:
            [self.navigationController pushViewController:[[CollectionsCollectionViewController alloc] initWithPages:_api_proxy.api->collections().all_collections(anixart::Collection::Sort::YearPopular, 1, 0) axis:UICollectionViewScrollDirectionVertical] animated:YES];
            break;
        case 3:
            [self.navigationController pushViewController:[FilterViewController new] animated:YES];
            break;
        case 4:
            [self.navigationController pushViewController:[[ReleaseViewController alloc] initWithRandomRelease] animated:YES];
            break;
        default:
            break;
    }
}
-(NSInteger)collectionView:(UICollectionView*)collection_view numberOfItemsInSection:(NSInteger)section {
    return _interesting_arr.size();
}
-(UICollectionViewCell*)collectionView:(UICollectionView*)collection_view cellForItemAtIndexPath:(NSIndexPath*)index_path {
    AniBannerCell* cell = [collection_view dequeueReusableCellWithReuseIdentifier:[AniBannerCell getIdentifier] forIndexPath:index_path];
    anixart::Interesting::Ptr interesting = _interesting_arr[index_path.item];
    [cell setImageUrl:[NSURL URLWithString:TO_NSSTRING(interesting->image_url)]
                title:TO_NSSTRING(interesting->title)
          description:TO_NSSTRING(interesting->description)];
    return cell;
}
-(CGSize)collectionView:(UICollectionView*)collection_view layout:(UICollectionViewLayout*)collection_view_layout sizeForItemAtIndexPath:(NSIndexPath*)index_path {
    return CGSizeMake(MAX(UIScreen.mainScreen.bounds.size.width - 32, 200), 162);
}
-(void)collectionView:(UICollectionView*)collection_view didSelectItemAtIndexPath:(NSIndexPath*)index_path {
    if (index_path.item >= (NSInteger)_interesting_arr.size()) return;
    anixart::Interesting::Ptr interesting = _interesting_arr[index_path.item];
    if (interesting->type == anixart::Interesting::Type::OpenRelease) {
        anixart::ReleaseID release_id = static_cast<anixart::ReleaseID>(std::stoll(interesting->action));
        [self.navigationController pushViewController:[[ReleaseViewController alloc] initWithReleaseID:release_id] animated:YES];
    }
}
-(void)aniTopBarDidTapLogo:(AniTopBarView*)top_bar {
    [_scroll_view setContentOffset:CGPointZero animated:YES];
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
