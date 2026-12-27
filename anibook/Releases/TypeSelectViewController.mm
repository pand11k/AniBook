//
//  TypeSelectViewController.m
//  anibook
//
//  Created by Toilettrauma on 30.09.2024.
//

#import "TypeSelectViewController.h"
#import "LibanixartApi.h"
#import "AppColor.h"
#import "StringCvt.h"
#import "SourceSelectViewController.h"
#import "LoadableView.h"
#import "AniUIShared.h"

@interface TypeViewCell : UITableViewCell
@property(nonatomic, retain) UIView* card_view;
@property(nonatomic, retain) AniVoiceoverLogoView* logo_view;
@property(nonatomic, retain) UILabel* name_label;
@property(nonatomic, retain) UILabel* ep_count_label;
@property(nonatomic, retain) UILabel* view_count_label;
@property(nonatomic, retain) UIImageView* view_image_view;

+(NSString*)getIndentifier;

-(instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuse_identifier;

-(void)setName:(NSString*)name;
-(void)setEpCount:(NSString*)ep_count;
-(void)setViewCount:(NSString*)view_count;

@end

@interface TypeSelectViewController () {
    anixart::ReleaseID _release_id;
    std::vector<anixart::EpisodeType::Ptr> _types;
}
@property(nonatomic, retain) LibanixartApi* api_proxy;
@property(nonatomic, retain) CAGradientLayer* header_gradient;
@property(nonatomic, retain) UIView* top_bar;
@property(nonatomic, retain) UIButton* back_button;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) UITableView* table_view;
@property(nonatomic, retain) LoadableView* loadable_view;
@end


@implementation TypeViewCell

+(NSString*)getIndentifier {
    return @"TypeViewCell";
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

    _logo_view = [[AniVoiceoverLogoView alloc] initWithSize:42];

    _name_label = [UILabel new];
    _name_label.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    _name_label.numberOfLines = 1;
    _name_label.lineBreakMode = NSLineBreakByTruncatingTail;

    _ep_count_label = [UILabel new];
    _ep_count_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightRegular];

    _view_count_label = [UILabel new];
    _view_count_label.textAlignment = NSTextAlignmentRight;
    _view_count_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];

    _view_image_view = [UIImageView new];
    _view_image_view.image = AniSymbol(@"eye.fill", 13, UIImageSymbolWeightMedium);
    _view_image_view.contentMode = UIViewContentModeScaleAspectFit;

    [_card_view addSubview:_logo_view];
    [_card_view addSubview:_name_label];
    [_card_view addSubview:_ep_count_label];
    [_card_view addSubview:_view_image_view];
    [_card_view addSubview:_view_count_label];

    _name_label.translatesAutoresizingMaskIntoConstraints = NO;
    _ep_count_label.translatesAutoresizingMaskIntoConstraints = NO;
    _view_image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _view_count_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_card_view.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:5],
        [_card_view.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
        [_card_view.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],
        [_card_view.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-5],

        [_logo_view.leadingAnchor constraintEqualToAnchor:_card_view.leadingAnchor constant:12],
        [_logo_view.centerYAnchor constraintEqualToAnchor:_card_view.centerYAnchor],

        [_name_label.topAnchor constraintEqualToAnchor:_card_view.topAnchor constant:13],
        [_name_label.leadingAnchor constraintEqualToAnchor:_logo_view.trailingAnchor constant:12],
        [_name_label.trailingAnchor constraintLessThanOrEqualToAnchor:_view_image_view.leadingAnchor constant:-8],

        [_ep_count_label.topAnchor constraintEqualToAnchor:_name_label.bottomAnchor constant:3],
        [_ep_count_label.leadingAnchor constraintEqualToAnchor:_name_label.leadingAnchor],
        [_ep_count_label.trailingAnchor constraintLessThanOrEqualToAnchor:_view_image_view.leadingAnchor constant:-8],

        [_view_image_view.trailingAnchor constraintEqualToAnchor:_card_view.trailingAnchor constant:-12],
        [_view_image_view.centerYAnchor constraintEqualToAnchor:_card_view.centerYAnchor],
        [_view_image_view.widthAnchor constraintEqualToConstant:16],
        [_view_image_view.heightAnchor constraintEqualToConstant:16],

        [_view_count_label.trailingAnchor constraintEqualToAnchor:_view_image_view.leadingAnchor constant:-4],
        [_view_count_label.centerYAnchor constraintEqualToAnchor:_card_view.centerYAnchor],
        [_view_count_label.widthAnchor constraintGreaterThanOrEqualToConstant:28]
    ]];
}
-(void)setupLayout {
    _card_view.backgroundColor = AniCardColor();
    _name_label.textColor = AniTextColor();
    _ep_count_label.textColor = AniSecondaryTextColor();
    _view_count_label.textColor = AniSecondaryTextColor();
    _view_image_view.tintColor = AniSecondaryTextColor();
}

-(void)setName:(NSString*)name {
    _name_label.text = name;
    [_logo_view setVoiceName:name];
}
-(void)setEpCount:(NSString*)ep_count {
    _ep_count_label.text = ep_count;
}
-(void)setViewCount:(NSString*)view_count {
    _view_count_label.text = view_count;
}

@end

@implementation TypeSelectViewController

-(instancetype)initWithReleaseID:(anixart::ReleaseID)release_id {
    self = [super init];
    
    _release_id = release_id;
    _api_proxy = [LibanixartApi sharedInstance];
    
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    
    [self preSetup];
    [self preSetupLayout];
    [self loadTypes];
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
    self.navigationItem.title = NSLocalizedString(@"app.type_select.nav_item.title", "");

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
    _title_label.text = NSLocalizedString(@"app.type_select.nav_item.title", "");
    _title_label.font = [UIFont systemFontOfSize:18 weight:UIFontWeightBold];
    _title_label.textAlignment = NSTextAlignmentCenter;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    [_top_bar addSubview:_title_label];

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

        [_loadable_view.centerYAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.centerYAnchor],
        [_loadable_view.centerXAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.centerXAnchor]
    ]];
}

-(void)setup {
    _table_view = [UITableView new];
    [_table_view registerClass:TypeViewCell.class forCellReuseIdentifier:[TypeViewCell getIndentifier]];
    _table_view.dataSource = self;
    _table_view.delegate = self;
    _table_view.backgroundColor = [UIColor clearColor];
    _table_view.separatorStyle = UITableViewCellSeparatorStyleNone;
    _table_view.showsVerticalScrollIndicator = NO;
    _table_view.contentInset = UIEdgeInsetsMake(4, 0, 24, 0);
    _table_view.rowHeight = 78;
    
    [self.view addSubview:_table_view];
    
    _table_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_table_view.topAnchor constraintEqualToAnchor:_top_bar.bottomAnchor constant:4],
        [_table_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_table_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_table_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}

-(void)preSetupLayout {
    self.view.backgroundColor = [AppColorProvider backgroundColor];
    _title_label.textColor = AniTextColor();
}

-(void)setupLayout {
    _table_view.backgroundColor = [UIColor clearColor];
}

-(void)onBack {
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)loadTypes {
    [_loadable_view startLoading];
    
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        self->_types = api->episodes().get_release_types(self->_release_id);
        return NO;
    } completion:^(BOOL errored) {
        [self->_loadable_view endLoadingWithErrored:errored];
        if (!errored) {
            [self setup];
        }
    }];
}

-(NSInteger)tableView:(UITableView *)table_view numberOfRowsInSection:(NSInteger)section {
    return _types.size();
}
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 78;
}
-(UITableViewCell *)tableView:(UITableView *)table_view cellForRowAtIndexPath:(NSIndexPath *)index_path {
    TypeViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[TypeViewCell getIndentifier] forIndexPath:index_path];
    NSInteger index = [index_path item];
    anixart::EpisodeType::Ptr& type = _types[index];
    
    [cell setName:TO_NSSTRING(type->name)];
    [cell setEpCount:[NSString stringWithFormat:@"%lld %@", type->episodes_count, NSLocalizedString(@"app.type_select.cell.ep_count.name", "")]];
    [cell setViewCount:[AbbreviateNumberFormatter stringFromNumber:type->view_count]];

    return cell;
}

-(void)tableView:(UITableView *)table_view didSelectRowAtIndexPath:(NSIndexPath *)index_path {
    [table_view deselectRowAtIndexPath:index_path animated:YES];
    NSInteger index = [index_path item];
    anixart::EpisodeType::Ptr& type = _types[index];
    
    [self.navigationController pushViewController:[[SourceSelectViewController alloc] initWithReleaseID:_release_id typeID:type->id typeName:TO_NSSTRING(type->name)] animated:YES];
}

@end
