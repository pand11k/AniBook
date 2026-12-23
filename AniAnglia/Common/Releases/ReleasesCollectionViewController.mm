//
//  ReleaseCollectionViewCell.m
//  AniAnglia
//
//  Created by Toilettrauma on 16.04.2025.
//

#import <Foundation/Foundation.h>
#import "ReleasesCollectionViewController.h"
#import "LoadableView.h"
#import "AppColor.h"
#import "ReleaseTableViewCell.h"
#import "StringCvt.h"
#import "ReleaseViewController.h"

#import "ProfileListsView.h"

@interface ReleaseCollectionViewCell ()
@property(nonatomic, retain) LoadableImageView* image_view;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) UILabel* episode_count_label;
@property(nonatomic, retain) UILabel* list_status_label;
@property(nonatomic, copy) NSString* episode_text;
@property(nonatomic) double rating_value;

@end

@interface ReleasesCollectionViewController () <UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDataSourcePrefetching, UICollectionViewDelegateFlowLayout>
@property(nonatomic) UICollectionViewScrollDirection axis;
@property(nonatomic, retain) ReleasesPageableDataProvider* data_provider;
@property(nonatomic) NSInteger axis_item_count;
@property(nonatomic, retain) LoadableView* loadable_view;
@property(nonatomic, retain) UICollectionView* collection_view;
@property(nonatomic, retain) UILabel* empty_label;

@end

@implementation ReleaseCollectionViewCell

+(NSString*)getIdentifier {
    return @"ReleaseCollectionViewCell";
}

-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    [self setup];
    [self setupLayout];
    return self;
}
-(void)setup {
    _image_view = [LoadableImageView new];
    _image_view.clipsToBounds = YES;
    _image_view.layer.cornerRadius = 14;
    _image_view.contentMode = UIViewContentModeScaleAspectFill;
    
    _title_label = [UILabel new];
    _title_label.numberOfLines = 2;
    _title_label.lineBreakMode = NSLineBreakByTruncatingTail;
    _title_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];

    _episode_count_label = [UILabel new];
    _episode_count_label.numberOfLines = 1;
    _episode_count_label.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightRegular];
    
    _list_status_label = [UILabel new];
    _list_status_label.textAlignment = NSTextAlignmentCenter;
    _list_status_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightMedium];
    _list_status_label.textColor = [UIColor colorWithWhite:1.0 alpha:0.92];
    _list_status_label.hidden = YES;
    
    [self.contentView addSubview:_image_view];
    [self.contentView addSubview:_title_label];
    [self.contentView addSubview:_episode_count_label];
    [_image_view addSubview:_list_status_label];
    
    _image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    _episode_count_label.translatesAutoresizingMaskIntoConstraints = NO;
    _list_status_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_image_view.topAnchor constraintEqualToAnchor:self.contentView.topAnchor],
        [_image_view.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor],
        [_image_view.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor],
        [_image_view.heightAnchor constraintEqualToAnchor:_image_view.widthAnchor multiplier:1.5],
        
        [_list_status_label.leadingAnchor constraintEqualToAnchor:_image_view.leadingAnchor],
        [_list_status_label.trailingAnchor constraintEqualToAnchor:_image_view.trailingAnchor],
        [_list_status_label.bottomAnchor constraintEqualToAnchor:_image_view.bottomAnchor],
        [_list_status_label.heightAnchor constraintEqualToConstant:28],
        
        [_title_label.topAnchor constraintEqualToAnchor:_image_view.bottomAnchor constant:7],
        [_title_label.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor],
        [_title_label.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor],
        
        [_episode_count_label.topAnchor constraintEqualToAnchor:_title_label.bottomAnchor constant:4],
        [_episode_count_label.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor],
        [_episode_count_label.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor],
    ]];
}
-(void)setupLayout {
    _image_view.backgroundColor = [AppColorProvider foregroundColor1];
    _title_label.textColor = [AppColorProvider textColor];
    _episode_count_label.textColor = [AppColorProvider textSecondaryColor];
}
-(void)setImageUrl:(NSURL*)image_url {
    [_image_view tryLoadImageWithURL:image_url];
}
-(void)setTitle:(NSString*)title {
    _title_label.text = title;
}
-(void)setSetEpisodeCount:(NSString*)episode_count {
    _episode_text = episode_count;
    [self updateMeta];
}
-(void)setRating:(double)rating {
    _rating_value = rating;
    [self updateMeta];
}
-(void)updateMeta {
    if (!_episode_text) return;
    if (_rating_value > 0) {
        _episode_count_label.text = [NSString stringWithFormat:@"%@ \u2022 %.1f", _episode_text, round(_rating_value * 10) / 10];
    } else {
        _episode_count_label.text = _episode_text;
    }
}
-(void)setListStatus:(anixart::Profile::ListStatus)list_status {
    if (list_status == anixart::Profile::ListStatus::NotWatching) {
        _list_status_label.hidden = YES;
        return;
    }
    _list_status_label.hidden = NO;
    _list_status_label.text = [ProfileListsView getListStatusName:list_status];
    _list_status_label.backgroundColor = [[ProfileListsView getColorForListStatus:list_status] colorWithAlphaComponent:0.88];
}

@end

@implementation ReleasesCollectionViewController

-(instancetype)initWithAxis:(UICollectionViewScrollDirection)axis {
    self = [super init];
    
    _axis = axis;
    _axis_item_count = 1;
    
    return self;
}

-(instancetype)initWithPages:(anixart::Pageable<anixart::Release>::UPtr)pages axis:(UICollectionViewScrollDirection)axis {
    self = [super init];
    
    _data_provider = [[ReleasesPageableDataProvider alloc] initWithPages:std::move(pages)];
    _data_provider.delegate = self;
    _axis = axis;
    _axis_item_count = 1;
    
    return self;
}

-(instancetype)initWithReleasesPageableDataProvider:(ReleasesPageableDataProvider*)releases_pageable_data_provider axis:(UICollectionViewScrollDirection)axis {
    self = [super init];
    
    _data_provider = releases_pageable_data_provider;
    _data_provider.delegate = self;
    _axis = axis;
    _axis_item_count = 1;
    
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    
    [self setup];
    [self setupLayout];
    
    if (_data_provider) {
        [_loadable_view startLoading];
        [_data_provider loadCurrentPageIfNeeded];
    }
}

-(void)setup {
    UICollectionViewFlowLayout* layout = [UICollectionViewFlowLayout new];
    layout.scrollDirection = _axis;
    layout.sectionInset = UIEdgeInsetsMake(8, 12, 24, 12);
    layout.minimumLineSpacing = 18;
    layout.minimumInteritemSpacing = 10;
    
    _collection_view = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    [_collection_view registerClass:ReleaseCollectionViewCell.class forCellWithReuseIdentifier:[ReleaseCollectionViewCell getIdentifier]];
    _collection_view.dataSource = self;
    _collection_view.delegate = self;
    _collection_view.prefetchDataSource = self;
    
    _loadable_view = [LoadableView new];
    
    _empty_label = [UILabel new];
    _empty_label.text = NSLocalizedString(@"app.common.load_empty", "");
    _empty_label.hidden = YES;
    _empty_label.textAlignment = NSTextAlignmentCenter;
    
    [self.view addSubview:_collection_view];
    [self.view addSubview:_loadable_view];
    [self.view addSubview:_empty_label];
    
    _collection_view.translatesAutoresizingMaskIntoConstraints = NO;
    _loadable_view.translatesAutoresizingMaskIntoConstraints = NO;
    _empty_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_collection_view.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [_collection_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_collection_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_collection_view.widthAnchor constraintEqualToAnchor:self.view.widthAnchor],
        [_collection_view.heightAnchor constraintEqualToAnchor:self.view.heightAnchor],
        [_collection_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
            
        [_loadable_view.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_loadable_view.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        
        [_empty_label.topAnchor constraintGreaterThanOrEqualToAnchor:self.view.topAnchor],
        [_empty_label.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.view.leadingAnchor],
        [_empty_label.trailingAnchor constraintLessThanOrEqualToAnchor:self.view.trailingAnchor],
        [_empty_label.bottomAnchor constraintLessThanOrEqualToAnchor:self.view.bottomAnchor],
        [_empty_label.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_empty_label.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
    ]];
}
-(void)setupLayout {
    self.view.backgroundColor = [AppColorProvider backgroundColor];
    _collection_view.backgroundColor = [AppColorProvider backgroundColor];
}

-(void)setHeaderView:(UIView*)header_view {
    // TODO
}

-(void)setPages:(anixart::Pageable<anixart::Release>::UPtr)pages {
    [_data_provider setPages:std::move(pages)];
}

-(void)setReleasesPageableDataProvider:(ReleasesPageableDataProvider*)releases_pageable_data_provider {
    _data_provider = releases_pageable_data_provider;
    if (_data_provider) {
        _data_provider.delegate = self;
        [_data_provider loadCurrentPageIfNeeded];
        [self reloadData];
    }
}

-(void)reload {
    [_data_provider reload];
}

-(void)refresh {
    [_data_provider refresh];
}

-(void)reloadData {
    // reload section causes constraints errors
    [_collection_view reloadData];
}

-(void)setAxisItemCount:(NSInteger)axis_item_count {
    _axis_item_count = axis_item_count;
    [_collection_view reloadData];
}

-(void)collectionView:(UICollectionView*)collection_view prefetchItemsAtIndexPaths:(NSArray<NSIndexPath *>*)index_paths {
    if ([_data_provider isEnd]) {
        return;
    }
    NSUInteger item_count = [_collection_view numberOfItemsInSection:0];
    for (NSIndexPath* index_path in index_paths) {
        if ([index_path row] >= item_count - 1) {
            [_data_provider loadNextPage];
            return;
        }
    }
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collection_view {
    return 1;
}

-(NSInteger)collectionView:(UICollectionView *)collection_view numberOfItemsInSection:(NSInteger)section {
    if (!_data_provider) {
        return 0;
    }
    return [_data_provider getItemsCount];
}

-(UICollectionViewCell*)collectionView:(UICollectionView *)collection_view cellForItemAtIndexPath:(NSIndexPath *)index_path {
    ReleaseCollectionViewCell* cell = [collection_view dequeueReusableCellWithReuseIdentifier:[ReleaseCollectionViewCell getIdentifier] forIndexPath:index_path];
    NSInteger index = index_path.row;
    anixart::Release::Ptr release = [_data_provider getReleaseAtIndex:index];
    NSURL* image_url = [NSURL URLWithString:TO_NSSTRING(release->image_url)];
    int ep_total = release->episodes_total != 0 ? release->episodes_total : release->episodes_released;
    NSString* episode_count = [NSString stringWithFormat:@"%d %@", ep_total, NSLocalizedString(@"app.release.episode_count.end", "")];
    
    [cell setImageUrl:image_url];
    [cell setTitle:TO_NSSTRING(release->title_ru)];
    [cell setSetEpisodeCount:episode_count];
    [cell setRating:release->grade];
    [cell setListStatus:release->profile_list_status];
    return cell;
}
-(CGSize)collectionView:(UICollectionView *)collection_view layout:(UICollectionViewFlowLayout *)collection_view_layout sizeForItemAtIndexPath:(NSIndexPath *)index_path {
    // TODO: maybe change aspect ratio
    if (_axis == UICollectionViewScrollDirectionHorizontal) {
        return CGSizeMake(collection_view.frame.size.height * (9. / 16), collection_view.frame.size.height);
    }
    
    CGFloat width_inset = collection_view_layout.sectionInset.left + collection_view_layout.sectionInset.right;
    CGFloat item_insets = collection_view_layout.minimumInteritemSpacing * (_axis_item_count - 1);
    CGFloat item_width = floor((collection_view.bounds.size.width - width_inset - item_insets) / _axis_item_count);
    return CGSizeMake(item_width, item_width * 1.5 + 66);
}

-(UIContextMenuConfiguration *)collectionView:(UICollectionView *)collection_view contextMenuConfigurationForItemAtIndexPath:(NSIndexPath *)index_path point:(CGPoint)point {
    return [_data_provider getContextMenuConfigurationForItemAtIndex:index_path.row];
}

-(void)collectionView:(UICollectionView *)collection_view didSelectItemAtIndexPath:(NSIndexPath *)index_path {
    NSInteger index = index_path.row;
    anixart::Release::Ptr release = [_data_provider getReleaseAtIndex:index];
    
    [self.navigationController pushViewController:[[ReleaseViewController alloc] initWithReleaseID:release->id] animated:YES];
}

-(void)didUpdateDataForPageableDataProvider:(PageableDataProvider*)pageable_data_provider {
    [self reloadData];
}

-(void)pageableDataProvider:(PageableDataProvider*)pageable_data_provider didLoadPageAtIndex:(NSInteger)page_index {
    [_loadable_view endLoading];
    _empty_label.hidden = [_data_provider getItemsCount] != 0;
    [self reloadData];
}

@end
