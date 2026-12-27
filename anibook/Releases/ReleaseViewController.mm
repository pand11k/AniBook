//
//  ReleaseViewController.m
//  anibook
//
//  Created by Toilettrauma on 29.08.2024.
//

#import <Foundation/Foundation.h>
#import "ReleaseViewController.h"
#import "LibanixartApi.h"
#import "AppColor.h"
#import "AppDataController.h"
#import "StringCvt.h"
#import "TypeSelectViewController.h"
#import "LoadableView.h"
#import "TimeCvt.h"
#import "DynamicTableView.h"
#import "ProfileListsView.h"
#import "CommentsTableViewController.h"
#import "CommentRepliesViewController.h"
#import "ExpandableLabel.h"
#import "ReleasesTableViewController.h"
#import "NamedSectionView.h"
#import "ReleaseRelatedTableViewController.h"
#import "ReleasesViewController.h"
#import "AniUIShared.h"

@class ReleaseRatingView;
@class ReleaseVideoBlocksView;
@class ReleasePreviewsView;
@class ReleaseRelatedView;
@class ReleaseCommentsView;

@protocol ReleaseRatingViewDelegate <NSObject>
-(void)releaseRatingView:(ReleaseRatingView*)release_rating_view didPressedVote:(NSInteger)vote;
@end

@protocol ReleaseVideoBlocksViewDelegate <NSObject>
-(void)releaseVideoBlocksView:(ReleaseVideoBlocksView*)release_video_blocks didSelectBanner:(anixart::ReleaseVideoBanner::Ptr)block;
@end

@protocol ReleasePreviewViewDelegate <NSObject>
-(void)releasePreviewView:(ReleasePreviewsView*)release_preview_view didSelectPreviewWithUrl:(NSURL*)url;
@end

@protocol ReleaseRelatedViewDelegate <NSObject>
-(void)releaseRelatedView:(ReleaseRelatedView*)release_related__view didSelectRelease:(anixart::Release::Ptr)release;
@end

@interface ReleaseVoteIndicatorView : UIView
@property(nonatomic, retain, readonly) NSString* name;
@property(nonatomic, readonly) NSInteger vote_count;
@property(nonatomic, readonly) NSInteger vote_total_count;
@property(nonatomic, retain) UILabel* vote_number_label;
@property(nonatomic, retain) UIView* blank_indicator_view;
@property(nonatomic, retain) UIView* filled_indicator_view;
@property(nonatomic, retain) NSLayoutConstraint* filled_indicator_width;

-(instancetype)initWithName:(NSString*)name;
-(instancetype)initWithName:(NSString*)name voteCount:(NSInteger)vote_count totalVoteCount:(NSInteger)total_vote_count;

-(void)setVoteCount:(NSInteger)vote_count totalVoteCount:(NSInteger)total_vote_count;
@end

@interface ReleaseNamedImageView : UIView
@property(nonatomic, retain, readonly) UIImage* image;
@property(nonatomic, retain, readonly) NSString* content;
@property(nonatomic, retain) UIImageView* image_view;
@property(nonatomic, retain) UILabel* content_label;

-(instancetype)initWithImage:(UIImage*)image;

-(void)setContent:(NSString*)content;

@end

@interface ReleaseVideoBlocksCollectionViewCell : UICollectionViewCell
@property(nonatomic, retain) LoadableImageView* image_view;
@property(nonatomic, retain) UILabel* title_label;

+(NSString*)getIdentifier;
-(instancetype)initWithFrame:(CGRect)frame;

-(void)setTitle:(NSString*)title;
-(void)setImageUrl:(NSURL*)image_url;
@end

@interface ReleaseVideoBlocksView : UIView <UICollectionViewDataSource, UICollectionViewDelegate> {
    anixart::Release::Ptr _release;
}
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, weak) id<ReleaseVideoBlocksViewDelegate> delegate;
@property(nonatomic, retain) UICollectionView* videos_collection_view;

-(instancetype)init;

-(void)setRelease:(anixart::Release::Ptr)release;

@end

@interface ReleaseRatingView : UIView {
    anixart::Release::Ptr _release;
}
@property(nonatomic, weak) id<ReleaseRatingViewDelegate> delegate;
@property(nonatomic, retain) UILabel* overall_label;
@property(nonatomic, retain) UILabel* total_votes_label;
@property(nonatomic, retain) UIStackView* votes_indicators_stack_view;
@property(nonatomic, retain) UIImageView* profile_image_view;
@property(nonatomic, retain) NSArray<ReleaseVoteIndicatorView*>* vote_indicators;
@property(nonatomic, retain) NSArray<UIButton*>* vote_buttons;
@property(nonatomic, retain) UIStackView* my_votes_stack_view;

-(instancetype)init;

-(void)setRelease:(anixart::Release::Ptr)release;

-(void)setErrored:(BOOL)errored;

@end

@interface ReleaseRelatedViewController : ReleasesViewController

@end

@interface ReleasePreviewsCollectionViewCell : UICollectionViewCell
@property(nonatomic, retain) LoadableImageView* image_view;

+(NSString*)getIdentifier;
-(instancetype)initWithFrame:(CGRect)frame;

-(void)setImageUrl:(NSURL*)image_url;

@end

@interface ReleasePreviewsView : UIView <UICollectionViewDataSource, UICollectionViewDelegate> {
    anixart::Release::Ptr _release;
}
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, weak) id<ReleasePreviewViewDelegate> delegate;
@property(nonatomic, retain) UICollectionView* previews_collection_view;

-(instancetype)init;

-(void)setRelease:(anixart::Release::Ptr)release;

@end

@interface ReleaseEmbedCommentsViewController : CommentsTableViewController

@end

@interface ReleaseViewController () <ReleaseRatingViewDelegate, ReleaseVideoBlocksViewDelegate, ReleasePreviewViewDelegate, ReleaseRelatedViewDelegate, CommentsTableViewControllerDelegate, LoadableViewDelegate, ExpandableLabelDelegate> {
    anixart::Release::Ptr _release;
}
@property(nonatomic, retain) LibanixartApi* api_proxy;
@property(nonatomic) anixart::ReleaseID release_id;
@property(nonatomic) BOOL is_random_release;
@property(nonatomic) BOOL is_ui_inited;

@property(nonatomic, copy) anixart::Release::Ptr(^release_getter)(anixart::Api* api);

@property(nonatomic, retain) UIScrollView* scroll_view;
@property(nonatomic, retain) LoadableView* loading_view;
@property(nonatomic, retain) UIStackView* content_stack_view;

@property(nonatomic, retain) UIView* hero_container;
@property(nonatomic, retain) LoadableImageView* hero_backdrop_view;
@property(nonatomic, retain) UIVisualEffectView* hero_blur_view;
@property(nonatomic, retain) CAGradientLayer* hero_gradient;
@property(nonatomic, retain) LoadableImageView* release_image_view;
@property(nonatomic, retain) UIButton* back_button;
@property(nonatomic, retain) UIButton* share_button;

@property(nonatomic, retain) UIView* body_container;
@property(nonatomic, retain) UIView* body_surface_view;
@property(nonatomic, retain) UIStackView* body_stack_view;
@property(nonatomic, retain) UIStackView* title_row_stack_view;
@property(nonatomic, retain) UIStackView* title_text_stack_view;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) UILabel* orig_title_label;
@property(nonatomic, retain) UIButton* age_rating_badge;
@property(nonatomic, retain) UIStackView* actions_stack_view;
@property(nonatomic, retain) UIButton* add_list_button;
@property(nonatomic, retain) UIButton* bookmark_button;
@property(nonatomic, retain) UIButton* comments_button;
@property(nonatomic, retain) UIButton* play_button;
@property(nonatomic, retain) UIButton* more_button;
@property(nonatomic, retain) UILabel* note_label;

@property(nonatomic, retain) ReleaseNamedImageView* prod_info_view;
@property(nonatomic, retain) ReleaseNamedImageView* ep_info_view;
@property(nonatomic, retain) ReleaseNamedImageView* status_info_view;
@property(nonatomic, retain) ReleaseNamedImageView* author_info_view;
@property(nonatomic, retain) UILabel* tags_label;
@property(nonatomic, retain) ExpandableLabel* description_label;

@property(nonatomic, retain) NSMutableArray<NamedSectionView*>* named_sections;
@property(nonatomic, retain) ReleaseRatingView* rating_view;
@property(nonatomic, retain) ProfileListsView* lists_view;
@property(nonatomic, retain) ReleaseVideoBlocksView* video_blocks_view;
@property(nonatomic, retain) ReleasePreviewsView* previews_view;
@property(nonatomic, retain) ReleaseRelatedTableViewController* related_view_controller;
@property(nonatomic, retain) CommentsTableViewController* comments_view_controller;
@property(nonatomic, retain) NamedSectionView* comments_section_view;

@property(nonatomic, retain) UIRefreshControl* refresh_control;

@end

@implementation ReleaseVoteIndicatorView

-(instancetype)initWithName:(NSString*)name {
    return [self initWithName:name voteCount:0 totalVoteCount:0];
}

-(instancetype)initWithName:(NSString*)name voteCount:(NSInteger)vote_count totalVoteCount:(NSInteger)total_vote_count {
    self = [super init];
    
    _name = name;
    _vote_count = vote_count;
    _vote_total_count = total_vote_count;
    [self setup];
    [self setupLayout];
    
    return self;
}

-(void)setup {
    _vote_number_label = [UILabel new];
    _vote_number_label.text = _name;
    
    _vote_number_label.font = [UIFont systemFontOfSize:10];
    
    _blank_indicator_view = [UIView new];
    _blank_indicator_view.clipsToBounds = YES;
    
    _filled_indicator_view = [UIView new];
    
    [self addSubview:_vote_number_label];
    [self addSubview:_blank_indicator_view];
    [_blank_indicator_view addSubview:_filled_indicator_view];
    
    _vote_number_label.translatesAutoresizingMaskIntoConstraints = NO;
    _blank_indicator_view.translatesAutoresizingMaskIntoConstraints = NO;
    _filled_indicator_view.translatesAutoresizingMaskIntoConstraints = NO;
    _filled_indicator_width = [_filled_indicator_view.widthAnchor constraintEqualToAnchor:_blank_indicator_view.widthAnchor multiplier:(_vote_total_count > 0 ? static_cast<double>(_vote_count) / _vote_total_count : 0)];
    [NSLayoutConstraint activateConstraints:@[
        [_vote_number_label.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_vote_number_label.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_vote_number_label.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor],
        
        [_blank_indicator_view.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_blank_indicator_view.leadingAnchor constraintEqualToAnchor:_vote_number_label.trailingAnchor constant:1],
        [_blank_indicator_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_blank_indicator_view.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor],
        
        [_filled_indicator_view.topAnchor constraintEqualToAnchor:_blank_indicator_view.topAnchor],
        [_filled_indicator_view.leadingAnchor constraintEqualToAnchor:_blank_indicator_view.leadingAnchor],
        [_filled_indicator_view.trailingAnchor constraintLessThanOrEqualToAnchor:_blank_indicator_view.trailingAnchor],
        _filled_indicator_width,
        [_filled_indicator_view.bottomAnchor constraintEqualToAnchor:_blank_indicator_view.bottomAnchor]
    ]];
}
-(void)setupLayout {
    _vote_number_label.textColor = [AppColorProvider textSecondaryColor];
    _blank_indicator_view.backgroundColor = [AppColorProvider foregroundColor1];
    _filled_indicator_view.backgroundColor = [AppColorProvider primaryColor];
}

-(void)setVoteCount:(NSInteger)vote_count totalVoteCount:(NSInteger)vote_total_count {
    _vote_count = vote_count;
    _vote_total_count = vote_total_count;
    _filled_indicator_width.active = NO;
    _filled_indicator_width = [_filled_indicator_view.widthAnchor constraintEqualToAnchor:_blank_indicator_view.widthAnchor multiplier:(_vote_total_count > 0 ? static_cast<double>(_vote_count) / _vote_total_count : 0)];
    _filled_indicator_width.active = YES;
}

-(void)layoutSubviews {
    [super layoutSubviews];
    _blank_indicator_view.layer.cornerRadius = _blank_indicator_view.frame.size.height / 2;
}
@end

@implementation ReleaseNamedImageView

-(instancetype)initWithImage:(UIImage*)image{
    self = [super init];
    
    _image = image;
    _content = nil;
    
    [self setup];
    [self setupLayout];
    
    return self;
}

-(void)setup {
    _image_view = [[UIImageView alloc] initWithImage:_image];
    _image_view.contentMode = UIViewContentModeScaleAspectFit;
    _content_label = [UILabel new];
    _content_label.text = _content;
    _content_label.numberOfLines = 0;
    _content_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    _content_label.lineBreakMode = NSLineBreakByWordWrapping;
    
    [self addSubview:_image_view];
    [self addSubview:_content_label];
    
    _image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _content_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_image_view.topAnchor constraintEqualToAnchor:self.topAnchor constant:2],
        [_image_view.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_image_view.widthAnchor constraintEqualToConstant:18],
        [_image_view.heightAnchor constraintEqualToConstant:18],
        
        [_content_label.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_content_label.leadingAnchor constraintEqualToAnchor:_image_view.trailingAnchor constant:10],
        [_content_label.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_content_label.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]
    ]];
}

-(void)setupLayout {
    _image_view.tintColor = [AppColorProvider textSecondaryColor];
    _content_label.textColor = [AppColorProvider textColor];
}

-(void)setContent:(NSString*)content {
    _content_label.text = content;
}

@end

@implementation ReleaseVideoBlocksCollectionViewCell
+(NSString*)getIdentifier {
    return @"ReleaseViewsCollectionViewCell";
}
-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    
    [self setup];
    [self setupLayout];
    
    return self;
}
-(void)setup {
    self.clipsToBounds = YES;
    self.layer.cornerRadius = 14.0;
    self.layer.borderWidth = 1;
    self.layer.borderColor = [[AppColorProvider secondaryColor] colorWithAlphaComponent:0.14].CGColor;
    
    _image_view = [LoadableImageView new];
    _image_view.contentMode = UIViewContentModeScaleAspectFit;
    
    _title_label = [UILabel new];
    _title_label.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    _title_label.textAlignment = NSTextAlignmentCenter;
    _title_label.numberOfLines = 1;
    _title_label.layer.cornerRadius = 12;
    _title_label.clipsToBounds = YES;
    
    [self addSubview:_image_view];
    [_image_view addSubview:_title_label];
    
    _image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_image_view.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_image_view.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_image_view.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_image_view.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        
        [_title_label.topAnchor constraintGreaterThanOrEqualToAnchor:_image_view.topAnchor],
        [_title_label.leadingAnchor constraintGreaterThanOrEqualToAnchor:_image_view.leadingAnchor],
        [_title_label.trailingAnchor constraintLessThanOrEqualToAnchor:_image_view.trailingAnchor],
        [_title_label.bottomAnchor constraintLessThanOrEqualToAnchor:_image_view.bottomAnchor],
        [_title_label.centerXAnchor constraintEqualToAnchor:_image_view.centerXAnchor],
        [_title_label.centerYAnchor constraintEqualToAnchor:_image_view.centerYAnchor],
    ]];
    [_title_label sizeToFit];
}
-(void)setupLayout {
    self.backgroundColor = [AppColorProvider backgroundColor];
    _title_label.textColor = AniCoralColor();
    _title_label.backgroundColor = AniPillColor();
}

-(void)setTitle:(NSString*)title {
    _title_label.text = title;
    [_title_label sizeToFit];
}
-(void)setImageUrl:(NSURL*)image_url {
    if (!image_url) {
        _image_view.image = nil;
        return;
    }
    [_image_view tryLoadImageWithURL:image_url];
}
@end

@implementation ReleaseRatingView

-(instancetype)init{
    self = [super init];
    
    [self setup];
    [self setupLayout];
    
    return self;
}

-(void)setup {
    _overall_label = [UILabel new];
    _overall_label.font = [UIFont systemFontOfSize:38];
    _overall_label.textAlignment = NSTextAlignmentCenter;
    
    _total_votes_label = [UILabel new];
    _total_votes_label.textAlignment = NSTextAlignmentCenter;
    
    _votes_indicators_stack_view = [UIStackView new];
    _votes_indicators_stack_view.axis = UILayoutConstraintAxisVertical;
    _votes_indicators_stack_view.distribution = UIStackViewDistributionEqualSpacing;
    _votes_indicators_stack_view.alignment = UIStackViewAlignmentLeading;
    
    _profile_image_view = [LoadableImageView new];
    _profile_image_view.layer.cornerRadius = 20;
    
    _my_votes_stack_view = [UIStackView new];
    _my_votes_stack_view.axis = UILayoutConstraintAxisHorizontal;
    _my_votes_stack_view.distribution = UIStackViewDistributionEqualSpacing;
    _my_votes_stack_view.alignment = UIStackViewAlignmentCenter;
    
    _vote_indicators = @[
        [[ReleaseVoteIndicatorView alloc] initWithName:@"5"],
        [[ReleaseVoteIndicatorView alloc] initWithName:@"4"],
        [[ReleaseVoteIndicatorView alloc] initWithName:@"3"],
        [[ReleaseVoteIndicatorView alloc] initWithName:@"2"],
        [[ReleaseVoteIndicatorView alloc] initWithName:@"1"]
    ];
    
    _vote_buttons = @[
        [self makeVoteButton],
        [self makeVoteButton],
        [self makeVoteButton],
        [self makeVoteButton],
        [self makeVoteButton]
    ];
    
    [self addSubview:_overall_label];
    [self addSubview:_total_votes_label];
    [self addSubview:_votes_indicators_stack_view];
    [self addSubview:_my_votes_stack_view];
    for (ReleaseVoteIndicatorView* indicator_view : _vote_indicators) {
        [_votes_indicators_stack_view addArrangedSubview:indicator_view];
        
        indicator_view.translatesAutoresizingMaskIntoConstraints = NO;
        [indicator_view.widthAnchor constraintEqualToAnchor:_votes_indicators_stack_view.widthAnchor].active = YES;
    }
    [_my_votes_stack_view addArrangedSubview:[UIView new]];
    [_my_votes_stack_view addArrangedSubview:_profile_image_view];
    for (UIButton* vote_button : _vote_buttons) {
        [_my_votes_stack_view addArrangedSubview:vote_button];
    }
    [_my_votes_stack_view addArrangedSubview:[UIView new]];
    
    _overall_label.translatesAutoresizingMaskIntoConstraints = NO;
    _total_votes_label.translatesAutoresizingMaskIntoConstraints = NO;
    _votes_indicators_stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    _my_votes_stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    _profile_image_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_overall_label.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_overall_label.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_overall_label.widthAnchor constraintEqualToAnchor:self.layoutMarginsGuide.widthAnchor multiplier:0.35],
        [_overall_label.heightAnchor constraintEqualToConstant:90],
        
        [_total_votes_label.topAnchor constraintEqualToAnchor:_overall_label.bottomAnchor constant:2],
        [_total_votes_label.leadingAnchor constraintEqualToAnchor:_overall_label.leadingAnchor],
        [_total_votes_label.trailingAnchor constraintEqualToAnchor:_overall_label.trailingAnchor],
        
        [_votes_indicators_stack_view.topAnchor constraintEqualToAnchor:_overall_label.topAnchor],
        [_votes_indicators_stack_view.leadingAnchor constraintEqualToAnchor:_overall_label.trailingAnchor],
        [_votes_indicators_stack_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_votes_indicators_stack_view.bottomAnchor constraintEqualToAnchor:_total_votes_label.bottomAnchor],
        
        [_profile_image_view.widthAnchor constraintEqualToAnchor:_my_votes_stack_view.heightAnchor],
        [_profile_image_view.heightAnchor constraintEqualToAnchor:_my_votes_stack_view.heightAnchor],
        
        [_my_votes_stack_view.topAnchor constraintEqualToAnchor:_votes_indicators_stack_view.bottomAnchor constant:5],
        [_my_votes_stack_view.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_my_votes_stack_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_my_votes_stack_view.heightAnchor constraintEqualToConstant:40],
        [_my_votes_stack_view.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor],
    ]];
}
-(void)setupLayout {
    _overall_label.textColor = [AppColorProvider textColor];
    _total_votes_label.textColor = [AppColorProvider textSecondaryColor];
    _profile_image_view.backgroundColor = [AppColorProvider foregroundColor1];
}

-(UIButton*)makeVoteButton {
    UIButton* vote_button = [UIButton new];
    [vote_button setImage:[UIImage systemImageNamed:@"star"] forState:UIControlStateNormal];
    [vote_button addTarget:self action:@selector(onSomeVoteButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    vote_button.tintColor = [AppColorProvider primaryColor];
    return vote_button;
}

-(IBAction)onSomeVoteButtonPressed:(UIButton*)vote_button {
    NSInteger index = [_vote_buttons indexOfObject:vote_button];
    if (index != NSNotFound) {
        [_delegate releaseRatingView:self didPressedVote:index + 1];
    }
}

-(void)updateInfo {
    if (!_release) {
        return;
    }
    
    // TODO: maybe assert
    [_vote_indicators[0] setVoteCount:_release->vote5_count totalVoteCount:_release->vote_count];
    [_vote_indicators[1] setVoteCount:_release->vote4_count totalVoteCount:_release->vote_count];
    [_vote_indicators[2] setVoteCount:_release->vote3_count totalVoteCount:_release->vote_count];
    [_vote_indicators[3] setVoteCount:_release->vote2_count totalVoteCount:_release->vote_count];
    [_vote_indicators[4] setVoteCount:_release->vote1_count totalVoteCount:_release->vote_count];
    
    _total_votes_label.text = [NSString stringWithFormat:@"%d %@", _release->vote_count, NSLocalizedString(@"app.release.rating.vote_count.end", "")];
    _overall_label.text = [@(round(_release->grade * 10) / 10) stringValue];
    
    for (UIButton* vote_button : _vote_buttons) {
        if ([_vote_buttons indexOfObject:vote_button] < _release->your_vote) {
            [vote_button setImage:[UIImage systemImageNamed:@"star.fill"] forState:UIControlStateNormal];
        } else {
            [vote_button setImage:[UIImage systemImageNamed:@"star"] forState:UIControlStateNormal];
        }
    }
}

-(void)setRelease:(anixart::Release::Ptr)release {
    _release = release;
    [self updateInfo];
}

-(void)setErrored:(BOOL)errored {
    for (UIButton* vote_button : _vote_buttons) {
        vote_button.tintColor = !errored ? [AppColorProvider primaryColor] : [AppColorProvider alertColor];
    }
}

@end

@implementation ReleaseVideoBlocksView

-(instancetype)init {
    self = [super init];
    
    _api_proxy = [LibanixartApi sharedInstance];
    
    [self setup];
    [self setupLayout];
    
    return self;
}

-(void)setup {
    UICollectionViewFlowLayout* layout = [UICollectionViewFlowLayout new];
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    
    _videos_collection_view = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    _videos_collection_view.dataSource = self;
    _videos_collection_view.delegate = self;
    [_videos_collection_view registerClass:ReleaseVideoBlocksCollectionViewCell.class forCellWithReuseIdentifier:[ReleaseVideoBlocksCollectionViewCell getIdentifier]];
//    _videos_collection_view.showsHorizontalScrollIndicator = NO;
    
    [self addSubview:_videos_collection_view];
    
    _videos_collection_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_videos_collection_view.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_videos_collection_view.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_videos_collection_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_videos_collection_view.heightAnchor constraintEqualToConstant:180],
        [_videos_collection_view.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor]
    ]];
}

-(void)setupLayout {
    self.backgroundColor = [UIColor clearColor];
    _videos_collection_view.backgroundColor = [UIColor clearColor];
    _videos_collection_view.showsHorizontalScrollIndicator = NO;
}

-(void)setRelease:(anixart::Release::Ptr)release {
    _release = release;
    [_videos_collection_view reloadData];
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collection_view {
    return 1;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (!_release) {
        return 0;
    }
    return _release->video_banners.size();
}

-(UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(nonnull UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0, 10, 0, 10);
}

-(UICollectionViewCell*)collectionView:(UICollectionView *)collection_view cellForItemAtIndexPath:(NSIndexPath *)index_path {
    ReleaseVideoBlocksCollectionViewCell* cell = [collection_view dequeueReusableCellWithReuseIdentifier:[ReleaseVideoBlocksCollectionViewCell getIdentifier] forIndexPath:index_path];
    NSInteger index = [index_path item];
    anixart::ReleaseVideoBanner::Ptr video_block = _release->video_banners[index];
    NSURL* image_url = [NSURL URLWithString:TO_NSSTRING(video_block->image_url)];
    
    [cell setTitle:TO_NSSTRING(video_block->name)];
    [cell setImageUrl:image_url];
    
    return cell;
}

-(CGSize)collectionView:(UICollectionView *)collection_view layout:(UICollectionViewLayout *)collection_view_layout sizeForItemAtIndexPath:(NSIndexPath *)index_path {
    return CGSizeMake(collection_view.frame.size.height * (16. / 9), collection_view.frame.size.height);
}

-(void)collectionView:(UICollectionView *)collection_view didSelectItemAtIndexPath:(NSIndexPath *)index_path {
    NSInteger index = [index_path item];
    [_delegate releaseVideoBlocksView:self didSelectBanner:_release->video_banners[index]];
}

@end

@implementation ReleaseRelatedViewController

-(UIViewController<PageableDataProviderDelegate>*)getTableViewControllerWithDataProvider:(ReleasesPageableDataProvider*)data_provider {
    return [[ReleaseRelatedTableViewController alloc] initWithTableView:[UITableView new] releasesPageableDataProvider:data_provider];
}

@end

@implementation ReleasePreviewsCollectionViewCell

+(NSString*)getIdentifier {
    return @"ReleasePreviewsCollectionViewCell";
}
-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    
    [self setup];
    [self setupLayout];
    
    return self;
}
-(void)setup {
    self.clipsToBounds = YES;
    self.layer.cornerRadius = 14;
    self.layer.borderWidth = 1;
    self.layer.borderColor = [[AppColorProvider secondaryColor] colorWithAlphaComponent:0.14].CGColor;
    _image_view = [LoadableImageView new];
    _image_view.contentMode = UIViewContentModeScaleAspectFit;
    
    [self addSubview:_image_view];
    
    _image_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_image_view.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_image_view.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_image_view.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_image_view.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]
    ]];
}
-(void)setupLayout {
    self.backgroundColor = [AppColorProvider foregroundColor1];
}

-(void)setImageUrl:(NSURL*)image_url {
    [_image_view tryLoadImageWithURL:image_url];
}
@end

@implementation ReleasePreviewsView

-(instancetype)init {
    self = [super init];
    
    _api_proxy = [LibanixartApi sharedInstance];
    
    [self setup];
    [self setupLayout];
    
    return self;
}

-(void)setup {
    UICollectionViewFlowLayout* layout = [UICollectionViewFlowLayout new];
    layout.scrollDirection = UICollectionViewScrollDirectionHorizontal;
    layout.minimumLineSpacing = 10;
    
    _previews_collection_view = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    [_previews_collection_view registerClass:ReleasePreviewsCollectionViewCell.class forCellWithReuseIdentifier:[ReleasePreviewsCollectionViewCell getIdentifier]];
    _previews_collection_view.dataSource = self;
    _previews_collection_view.delegate = self;
    
    [self addSubview:_previews_collection_view];
    
    _previews_collection_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_previews_collection_view.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_previews_collection_view.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor],
        [_previews_collection_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor],
        [_previews_collection_view.heightAnchor constraintEqualToConstant:180],
        [_previews_collection_view.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor]
    ]];
}
-(void)setupLayout {
    self.backgroundColor = [UIColor clearColor];
    _previews_collection_view.backgroundColor = [UIColor clearColor];
    _previews_collection_view.showsHorizontalScrollIndicator = NO;
}

-(void)setRelease:(anixart::Release::Ptr)release {
    _release = release;
    [_previews_collection_view reloadData];
}

-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView *)collection_view {
    return 1;
}

-(NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    if (!_release) {
        return 0;
    }
    return _release->screenshot_image_urls.size();
}

-(UIEdgeInsets)collectionView:(UICollectionView *)collectionView layout:(nonnull UICollectionViewLayout *)collectionViewLayout insetForSectionAtIndex:(NSInteger)section {
    return UIEdgeInsetsMake(0, 10, 0, 10);
}

-(UICollectionViewCell*)collectionView:(UICollectionView *)collection_view cellForItemAtIndexPath:(NSIndexPath *)index_path {
    ReleasePreviewsCollectionViewCell* cell = [collection_view dequeueReusableCellWithReuseIdentifier:[ReleasePreviewsCollectionViewCell getIdentifier] forIndexPath:index_path];
    NSInteger index = [index_path item];
    NSURL* image_url = [NSURL URLWithString:TO_NSSTRING(_release->screenshot_image_urls[index])];

    [cell setImageUrl:image_url];
    
    return cell;
}

-(CGSize)collectionView:(UICollectionView *)collection_view layout:(UICollectionViewLayout *)collection_view_layout sizeForItemAtIndexPath:(NSIndexPath *)index_path {
    return CGSizeMake(collection_view.frame.size.height * (16. / 9), collection_view.frame.size.height);
}

-(void)collectionView:(UICollectionView *)collection_view didSelectItemAtIndexPath:(NSIndexPath *)index_path {
    NSInteger index = [index_path item];
    NSURL* image_url = [NSURL URLWithString:TO_NSSTRING(_release->screenshot_image_urls[index])];
    [_delegate releasePreviewView:self didSelectPreviewWithUrl:image_url];
}
@end

@implementation ReleaseViewController

-(instancetype)initWithRelease:(anixart::Release::Ptr)release {
    self = [super init];
    
    _api_proxy = [LibanixartApi sharedInstance];
    _release = release;
    _release_id = _release->id;
    _is_random_release = NO;
    _is_ui_inited = NO;
    
    return self;
}

-(instancetype)initWithReleaseID:(anixart::ReleaseID)release_id {
    self = [super init];
    
    _api_proxy = [LibanixartApi sharedInstance];
    _release_id = release_id;
    _is_random_release = NO;
    _is_ui_inited = NO;
    
    return self;
}

-(instancetype)initWithRandomRelease {
    self = [super init];
    
    _api_proxy = [LibanixartApi sharedInstance];
    _is_random_release = YES;
    _is_ui_inited = NO;
    _release_getter = ^(anixart::Api* api){
        return api->releases().random_release(false);
    };
    
    return self;
}

-(instancetype)initWithRandomCollectionRelease:(anixart::CollectionID)collection_id {
    self = [super init];
    
    _api_proxy = [LibanixartApi sharedInstance];
    _is_random_release = YES;
    _is_ui_inited = NO;
    _release_getter = ^(anixart::Api* api){
        return api->releases().random_collection_release(collection_id, false);
    };
    
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    
    [self preSetup];
    [self preSetupLayout];
    
    if (_release) {
        [self onReleaseLoaded:NO];
    }
    else {
        [self loadRelease];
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
    [self updateHeroGradient];
    [self applyTheme];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    _hero_gradient.frame = _hero_container.bounds;
}

-(void)preSetup {
    self.view.backgroundColor = [AppColorProvider backgroundColor];

    _scroll_view = [UIScrollView new];
    _scroll_view.backgroundColor = [UIColor clearColor];
    _scroll_view.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
    _scroll_view.alwaysBounceVertical = YES;
    _scroll_view.showsVerticalScrollIndicator = NO;
    _scroll_view.contentInset = UIEdgeInsetsMake(0, 0, 32, 0);
    
    _loading_view = [LoadableView new];
    _loading_view.delegate = self;
    
    _refresh_control = [UIRefreshControl new];
    [_refresh_control addTarget:self action:@selector(onRefresh:) forControlEvents:UIControlEventValueChanged];
    _scroll_view.refreshControl = _refresh_control;

    UIImageSymbolConfiguration* symbol_config = [UIImageSymbolConfiguration configurationWithPointSize:18 weight:UIImageSymbolWeightSemibold];
    _back_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_back_button setImage:[UIImage systemImageNamed:@"chevron.left" withConfiguration:symbol_config] forState:UIControlStateNormal];
    _back_button.tintColor = [AppColorProvider textColor];
    _back_button.backgroundColor = [AniCardColor() colorWithAlphaComponent:0.88];
    _back_button.layer.cornerRadius = 20;
    _back_button.layer.borderWidth = 1;
    _back_button.layer.borderColor = [[AppColorProvider secondaryColor] colorWithAlphaComponent:0.16].CGColor;
    [_back_button addTarget:self action:@selector(onBackButtonPressed:) forControlEvents:UIControlEventTouchUpInside];

    _share_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_share_button setImage:[UIImage systemImageNamed:@"square.and.arrow.up" withConfiguration:symbol_config] forState:UIControlStateNormal];
    _share_button.tintColor = [AppColorProvider textColor];
    _share_button.backgroundColor = [AniCardColor() colorWithAlphaComponent:0.88];
    _share_button.layer.cornerRadius = 20;
    _share_button.layer.borderWidth = 1;
    _share_button.layer.borderColor = [[AppColorProvider secondaryColor] colorWithAlphaComponent:0.16].CGColor;
    [_share_button addTarget:self action:@selector(onShareButtonPressed:) forControlEvents:UIControlEventTouchUpInside];

    [self.view addSubview:_scroll_view];
    [self.view addSubview:_loading_view];
    [self.view addSubview:_back_button];
    [self.view addSubview:_share_button];
    
    _scroll_view.translatesAutoresizingMaskIntoConstraints = NO;
    _loading_view.translatesAutoresizingMaskIntoConstraints = NO;
    _back_button.translatesAutoresizingMaskIntoConstraints = NO;
    _share_button.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_scroll_view.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [_scroll_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_scroll_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_scroll_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],

        [_loading_view.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_loading_view.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],

        [_back_button.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:6],
        [_back_button.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:16],
        [_back_button.widthAnchor constraintEqualToConstant:40],
        [_back_button.heightAnchor constraintEqualToConstant:40],

        [_share_button.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:6],
        [_share_button.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-16],
        [_share_button.widthAnchor constraintEqualToConstant:40],
        [_share_button.heightAnchor constraintEqualToConstant:40]
    ]];
}

-(void)setup {
    __weak auto weak_self = self;
    _named_sections = [NSMutableArray arrayWithCapacity:5];
    
    _content_stack_view = [UIStackView new];
    _content_stack_view.axis = UILayoutConstraintAxisVertical;
    _content_stack_view.distribution = UIStackViewDistributionFill;
    _content_stack_view.alignment = UIStackViewAlignmentFill;
    _content_stack_view.spacing = 0;

    _hero_container = [UIView new];
    _hero_container.clipsToBounds = YES;
    _hero_container.backgroundColor = [AppColorProvider backgroundColor];

    _hero_backdrop_view = [LoadableImageView new];
    _hero_backdrop_view.contentMode = UIViewContentModeScaleAspectFill;
    _hero_backdrop_view.clipsToBounds = YES;
    _hero_backdrop_view.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.3];

    _hero_blur_view = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect effectWithStyle:UIBlurEffectStyleDark]];

    _hero_gradient = [CAGradientLayer layer];
    _hero_gradient.startPoint = CGPointMake(0.5, 0.0);
    _hero_gradient.endPoint = CGPointMake(0.5, 1.0);
    _hero_gradient.locations = @[@0.0, @0.45, @1.0];
    [self updateHeroGradient];

    _release_image_view = [LoadableImageView new];
    _release_image_view.layer.cornerRadius = 16.0;
    _release_image_view.layer.masksToBounds = YES;
    _release_image_view.contentMode = UIViewContentModeScaleAspectFit;
    _release_image_view.backgroundColor = [UIColor clearColor];

    [_hero_container addSubview:_hero_backdrop_view];
    [_hero_container addSubview:_hero_blur_view];
    [_hero_container.layer addSublayer:_hero_gradient];
    [_hero_container addSubview:_release_image_view];

    _body_container = [UIView new];
    _body_surface_view = [UIView new];
    _body_surface_view.backgroundColor = AniCardColor();
    _body_surface_view.layer.cornerRadius = 26;
    _body_surface_view.layer.borderWidth = 1;
    _body_surface_view.clipsToBounds = YES;
    [_body_container addSubview:_body_surface_view];

    _body_stack_view = [UIStackView new];
    _body_stack_view.axis = UILayoutConstraintAxisVertical;
    _body_stack_view.alignment = UIStackViewAlignmentFill;
    _body_stack_view.distribution = UIStackViewDistributionFill;
    _body_stack_view.spacing = 10;
    [_body_container addSubview:_body_stack_view];

    UIView* info_icon_container = [UIView new];
    info_icon_container.translatesAutoresizingMaskIntoConstraints = NO;
    UIImageView* info_icon_view = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"info.circle"]];
    info_icon_view.translatesAutoresizingMaskIntoConstraints = NO;
    info_icon_view.tintColor = [AppColorProvider textSecondaryColor];
    info_icon_view.contentMode = UIViewContentModeScaleAspectFit;
    [info_icon_container addSubview:info_icon_view];
    [NSLayoutConstraint activateConstraints:@[
        [info_icon_container.widthAnchor constraintEqualToConstant:18],
        [info_icon_container.heightAnchor constraintEqualToConstant:24],
        [info_icon_view.topAnchor constraintEqualToAnchor:info_icon_container.topAnchor constant:3],
        [info_icon_view.leadingAnchor constraintEqualToAnchor:info_icon_container.leadingAnchor],
        [info_icon_view.widthAnchor constraintEqualToConstant:18],
        [info_icon_view.heightAnchor constraintEqualToConstant:18]
    ]];

    _title_label = [UILabel new];
    _title_label.numberOfLines = 3;
    _title_label.textAlignment = NSTextAlignmentLeft;
    _title_label.font = [UIFont systemFontOfSize:24 weight:UIFontWeightBold];
    _title_label.textColor = [AppColorProvider textColor];

    _orig_title_label = [UILabel new];
    _orig_title_label.numberOfLines = 2;
    _orig_title_label.textAlignment = NSTextAlignmentLeft;
    _orig_title_label.lineBreakMode = NSLineBreakByTruncatingTail;
    _orig_title_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    _orig_title_label.textColor = [AppColorProvider textSecondaryColor];

    _age_rating_badge = [UIButton buttonWithType:UIButtonTypeCustom];
    _age_rating_badge.userInteractionEnabled = NO;
    _age_rating_badge.titleLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    _age_rating_badge.contentEdgeInsets = UIEdgeInsetsMake(2, 7, 2, 7);
    _age_rating_badge.layer.cornerRadius = 5.0;
    _age_rating_badge.layer.borderWidth = 1.0;
    [_age_rating_badge setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [_age_rating_badge setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];

    UIStackView* title_meta_row = [UIStackView new];
    title_meta_row.translatesAutoresizingMaskIntoConstraints = NO;
    title_meta_row.axis = UILayoutConstraintAxisHorizontal;
    title_meta_row.alignment = UIStackViewAlignmentCenter;
    title_meta_row.spacing = 8;
    [title_meta_row addArrangedSubview:_orig_title_label];
    [title_meta_row addArrangedSubview:_age_rating_badge];

    _title_text_stack_view = [UIStackView new];
    _title_text_stack_view.axis = UILayoutConstraintAxisVertical;
    _title_text_stack_view.alignment = UIStackViewAlignmentFill;
    _title_text_stack_view.spacing = 6;
    [_title_text_stack_view addArrangedSubview:_title_label];
    [_title_text_stack_view addArrangedSubview:title_meta_row];

    _title_row_stack_view = [UIStackView new];
    _title_row_stack_view.axis = UILayoutConstraintAxisHorizontal;
    _title_row_stack_view.alignment = UIStackViewAlignmentTop;
    _title_row_stack_view.spacing = 8;
    [_title_row_stack_view addArrangedSubview:info_icon_container];
    [_title_row_stack_view addArrangedSubview:_title_text_stack_view];

    _actions_stack_view = [UIStackView new];
    _actions_stack_view.axis = UILayoutConstraintAxisHorizontal;
    _actions_stack_view.distribution = UIStackViewDistributionFill;
    _actions_stack_view.alignment = UIStackViewAlignmentFill;
    _actions_stack_view.spacing = 10;

    _add_list_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_add_list_button setImage:[UIImage systemImageNamed:@"chevron.down"] forState:UIControlStateNormal];
    [_add_list_button setMenu:[self makeAddListButtonMenu]];
    _add_list_button.showsMenuAsPrimaryAction = YES;
    _add_list_button.semanticContentAttribute = UISemanticContentAttributeForceRightToLeft;
    _add_list_button.layer.cornerRadius = 14.0;
    _add_list_button.layer.borderWidth = 1.0;
    _add_list_button.contentEdgeInsets = UIEdgeInsetsMake(0, 12, 0, 12);
    _add_list_button.imageEdgeInsets = UIEdgeInsetsMake(0, 6, 0, -6);
    _add_list_button.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [_add_list_button setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];

    _bookmark_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_bookmark_button addTarget:self action:@selector(onBookmarkButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    _bookmark_button.layer.cornerRadius = 14.0;
    _bookmark_button.layer.borderWidth = 1.0;
    _bookmark_button.contentEdgeInsets = UIEdgeInsetsMake(0, 12, 0, 12);
    _bookmark_button.imageEdgeInsets = UIEdgeInsetsMake(0, -4, 0, 4);
    _bookmark_button.titleEdgeInsets = UIEdgeInsetsMake(0, 4, 0, -4);
    _bookmark_button.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [_bookmark_button setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];

    _comments_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_comments_button setImage:[UIImage systemImageNamed:@"bubble.left"] forState:UIControlStateNormal];
    [_comments_button addTarget:self action:@selector(onCommentsButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    _comments_button.layer.cornerRadius = 14.0;
    _comments_button.layer.borderWidth = 1.0;
    _comments_button.contentEdgeInsets = UIEdgeInsetsMake(0, 12, 0, 12);
    _comments_button.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    [_comments_button setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [_comments_button.widthAnchor constraintGreaterThanOrEqualToConstant:50].active = YES;

    [_actions_stack_view addArrangedSubview:_add_list_button];
    [_actions_stack_view addArrangedSubview:_bookmark_button];
    [_actions_stack_view addArrangedSubview:_comments_button];

    UIStackView* play_row = [UIStackView new];
    play_row.translatesAutoresizingMaskIntoConstraints = NO;
    play_row.axis = UILayoutConstraintAxisHorizontal;
    play_row.alignment = UIStackViewAlignmentFill;
    play_row.distribution = UIStackViewDistributionFill;
    play_row.spacing = 10;

    _play_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_play_button setTitle:NSLocalizedString(@"app.release.play_button.title", "") forState:UIControlStateNormal];
    [_play_button setImage:[UIImage systemImageNamed:@"play.fill"] forState:UIControlStateNormal];
    _play_button.imageEdgeInsets = UIEdgeInsetsMake(0, -8, 0, 8);
    _play_button.titleEdgeInsets = UIEdgeInsetsMake(0, 8, 0, -8);
    _play_button.layer.cornerRadius = 16.0;
    _play_button.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    [_play_button addTarget:self action:@selector(onPlayButtonPressed:) forControlEvents:UIControlEventTouchUpInside];

    _more_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_more_button setImage:[UIImage systemImageNamed:@"ellipsis"] forState:UIControlStateNormal];
    _more_button.imageView.transform = CGAffineTransformMakeRotation(M_PI_2);
    [_more_button setMenu:[self makeMoreButtonMenu]];
    _more_button.showsMenuAsPrimaryAction = YES;
    _more_button.layer.cornerRadius = 16.0;
    [_more_button.widthAnchor constraintEqualToConstant:46].active = YES;

    [play_row addArrangedSubview:_play_button];
    [play_row addArrangedSubview:_more_button];

    _note_label = [UILabel new];
    _note_label.numberOfLines = 0;
    _note_label.textAlignment = NSTextAlignmentNatural;
    _note_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    _note_label.textColor = [AppColorProvider textSecondaryColor];
    _note_label.hidden = YES;

    _prod_info_view = [[ReleaseNamedImageView alloc] initWithImage:[UIImage systemImageNamed:@"flag"]];
    _ep_info_view = [[ReleaseNamedImageView alloc] initWithImage:[UIImage systemImageNamed:@"tv"]];
    _status_info_view = [[ReleaseNamedImageView alloc] initWithImage:[UIImage systemImageNamed:@"calendar"]];
    _author_info_view = [[ReleaseNamedImageView alloc] initWithImage:[UIImage systemImageNamed:@"person.3"]];

    _tags_label = [UILabel new];
    _tags_label.numberOfLines = 0;
    _tags_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];

    _description_label = [ExpandableLabel new];
    _description_label.delegate = self;
    [_description_label setNumberOfLines:3];
    [_description_label setFont:[UIFont systemFontOfSize:15 weight:UIFontWeightRegular]];
    [_description_label setTextAlignment:NSTextAlignmentNatural];
    [_description_label setExpandTitle:NSLocalizedString(@"app.release.description.expand", "")];

    [_body_stack_view addArrangedSubview:_title_row_stack_view];
    [_body_stack_view addArrangedSubview:_actions_stack_view];
    [_body_stack_view addArrangedSubview:play_row];
    [_body_stack_view addArrangedSubview:_prod_info_view];
    [_body_stack_view addArrangedSubview:_ep_info_view];
    [_body_stack_view addArrangedSubview:_status_info_view];
    [_body_stack_view addArrangedSubview:_author_info_view];
    [_body_stack_view addArrangedSubview:_tags_label];
    [_body_stack_view addArrangedSubview:_description_label];
    [_body_stack_view addArrangedSubview:_note_label];

    [_body_stack_view setCustomSpacing:16 afterView:_title_row_stack_view];
    [_body_stack_view setCustomSpacing:16 afterView:_actions_stack_view];
    [_body_stack_view setCustomSpacing:20 afterView:play_row];
    [_body_stack_view setCustomSpacing:12 afterView:_author_info_view];
    [_body_stack_view setCustomSpacing:12 afterView:_tags_label];
    [_body_stack_view setCustomSpacing:14 afterView:_description_label];

    _rating_view = [ReleaseRatingView new];
    _rating_view.delegate = self;
    
    NamedSectionView* rating_section_view = [[NamedSectionView alloc] initWithName:NSLocalizedString(@"app.release.rating", "") view:_rating_view];
    [_named_sections addObject:rating_section_view];
    
    _lists_view = [ProfileListsView new];
    
    NamedSectionView* lists_section_view = [[NamedSectionView alloc] initWithName:NSLocalizedString(@"app.release.lists", "") view:_lists_view];
    [_named_sections addObject:lists_section_view];
    
    if (!_release->video_banners.empty()) {
        _video_blocks_view = [ReleaseVideoBlocksView new];
        _video_blocks_view.layoutMargins = UIEdgeInsetsZero;
        _video_blocks_view.delegate = self;
        
        NamedSectionView* video_blocks_section_view = [[NamedSectionView alloc] initWithName:NSLocalizedString(@"app.release.video_blocks", "") view:_video_blocks_view];
        [video_blocks_section_view setShowAllButtonEnabled:YES];
        [video_blocks_section_view setShowAllHandler:^{
            [weak_self onVideoBlockShowAllPressed];
        }];
        [_named_sections addObject:video_blocks_section_view];
    }
    
    if (!_release->screenshot_image_urls.empty()) {
        _previews_view = [ReleasePreviewsView new];
        _previews_view.layoutMargins = UIEdgeInsetsZero;
        _previews_view.delegate = self;
        
        NamedSectionView* previews_section_view = [[NamedSectionView alloc] initWithName:NSLocalizedString(@"app.release.previews", "") view:_previews_view];
        [_named_sections addObject:previews_section_view];
    }
    
    if (!_release->related_releases.empty()) {
        ReleasesPageableDataProvider* related_data_provider = [[ReleasesPageableDataProvider alloc] initWithPages:nullptr initialReleases:_release->related_releases];
        _related_view_controller = [[ReleaseRelatedTableViewController alloc] initWithTableView:[DynamicTableView new] releasesPageableDataProvider:related_data_provider];
        _related_view_controller.is_container_view_controller = YES;
        [self addChildViewController:_related_view_controller];
        
        NamedSectionView* related_section_view = [[NamedSectionView alloc] initWithName:NSLocalizedString(@"app.release.related", "") view:_related_view_controller.view];
        [related_section_view setShowAllButtonEnabled:YES];
        [related_section_view setShowAllHandler:^{
            [weak_self onRelatedShowAllPressed];
        }];
        [_named_sections addObject:related_section_view];
    }
    
    CommentsPageableDataProvider* comments_data_provider = [[CommentsPageableDataProvider alloc] initWithPages:nullptr initialComments:_release->comments];
    _comments_view_controller = [[CommentsTableViewController alloc] initWithTableView:[DynamicTableView new] dataProvider:comments_data_provider];
    [self addChildViewController:_comments_view_controller];
    _comments_view_controller.delegate = self;
    _comments_view_controller.is_container_view_controller = YES;
    
    NamedSectionView* comments_section_view = [[NamedSectionView alloc] initWithName:NSLocalizedString(@"app.release.comments", "") view:_comments_view_controller.view];
    [comments_section_view setShowAllButtonEnabled:YES];
    [comments_section_view setShowAllHandler:^{
        [weak_self onCommentsShowAllPresed];
    }];
    _comments_section_view = comments_section_view;
    [_named_sections addObject:comments_section_view];
    
    [_content_stack_view addArrangedSubview:_hero_container];
    [_content_stack_view addArrangedSubview:_body_container];
    [_content_stack_view setCustomSpacing:18 afterView:_body_container];

    for (NamedSectionView* named_section : _named_sections) {
        [_content_stack_view addArrangedSubview:named_section];
        named_section.layoutMargins = UIEdgeInsetsMake(10, 0, 0, 0);
        
        named_section.translatesAutoresizingMaskIntoConstraints = NO;
        [named_section.widthAnchor constraintEqualToAnchor:_content_stack_view.widthAnchor].active = YES;
    }
    
    [self refresh];
    
    [_scroll_view addSubview:_content_stack_view];
    _content_stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    _hero_container.translatesAutoresizingMaskIntoConstraints = NO;
    _hero_backdrop_view.translatesAutoresizingMaskIntoConstraints = NO;
    _hero_blur_view.translatesAutoresizingMaskIntoConstraints = NO;
    _release_image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _body_container.translatesAutoresizingMaskIntoConstraints = NO;
    _body_surface_view.translatesAutoresizingMaskIntoConstraints = NO;
    _body_stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    _orig_title_label.translatesAutoresizingMaskIntoConstraints = NO;
    _age_rating_badge.translatesAutoresizingMaskIntoConstraints = NO;
    _title_text_stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    _title_row_stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    _play_button.translatesAutoresizingMaskIntoConstraints = NO;
    _more_button.translatesAutoresizingMaskIntoConstraints = NO;
    _note_label.translatesAutoresizingMaskIntoConstraints = NO;
    _add_list_button.translatesAutoresizingMaskIntoConstraints = NO;
    _bookmark_button.translatesAutoresizingMaskIntoConstraints = NO;
    _comments_button.translatesAutoresizingMaskIntoConstraints = NO;
    _actions_stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    _prod_info_view.translatesAutoresizingMaskIntoConstraints = NO;
    _ep_info_view.translatesAutoresizingMaskIntoConstraints = NO;
    _status_info_view.translatesAutoresizingMaskIntoConstraints = NO;
    _author_info_view.translatesAutoresizingMaskIntoConstraints = NO;
    _tags_label.translatesAutoresizingMaskIntoConstraints = NO;
    _description_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_content_stack_view.topAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.topAnchor],
        [_content_stack_view.leadingAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.leadingAnchor],
        [_content_stack_view.trailingAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.trailingAnchor],
        [_content_stack_view.bottomAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.bottomAnchor],
        [_content_stack_view.widthAnchor constraintEqualToAnchor:_scroll_view.frameLayoutGuide.widthAnchor],

        [_hero_container.heightAnchor constraintEqualToConstant:350],

        [_hero_backdrop_view.topAnchor constraintEqualToAnchor:_hero_container.topAnchor],
        [_hero_backdrop_view.leadingAnchor constraintEqualToAnchor:_hero_container.leadingAnchor],
        [_hero_backdrop_view.trailingAnchor constraintEqualToAnchor:_hero_container.trailingAnchor],
        [_hero_backdrop_view.bottomAnchor constraintEqualToAnchor:_hero_container.bottomAnchor],

        [_hero_blur_view.topAnchor constraintEqualToAnchor:_hero_container.topAnchor],
        [_hero_blur_view.leadingAnchor constraintEqualToAnchor:_hero_container.leadingAnchor],
        [_hero_blur_view.trailingAnchor constraintEqualToAnchor:_hero_container.trailingAnchor],
        [_hero_blur_view.bottomAnchor constraintEqualToAnchor:_hero_container.bottomAnchor],

        [_release_image_view.topAnchor constraintEqualToAnchor:_hero_container.topAnchor constant:96],
        [_release_image_view.leadingAnchor constraintEqualToAnchor:_hero_container.leadingAnchor constant:16],
        [_release_image_view.trailingAnchor constraintEqualToAnchor:_hero_container.trailingAnchor constant:-16],
        [_release_image_view.bottomAnchor constraintEqualToAnchor:_hero_container.bottomAnchor constant:-26],

        [_body_stack_view.topAnchor constraintEqualToAnchor:_body_container.topAnchor constant:18],
        [_body_stack_view.leadingAnchor constraintEqualToAnchor:_body_container.leadingAnchor constant:28],
        [_body_stack_view.trailingAnchor constraintEqualToAnchor:_body_container.trailingAnchor constant:-28],
        [_body_stack_view.bottomAnchor constraintEqualToAnchor:_body_container.bottomAnchor constant:-18],

        [_body_surface_view.topAnchor constraintEqualToAnchor:_body_container.topAnchor],
        [_body_surface_view.leadingAnchor constraintEqualToAnchor:_body_container.leadingAnchor constant:12],
        [_body_surface_view.trailingAnchor constraintEqualToAnchor:_body_container.trailingAnchor constant:-12],
        [_body_surface_view.bottomAnchor constraintEqualToAnchor:_body_container.bottomAnchor],

        [_actions_stack_view.heightAnchor constraintEqualToConstant:46],
        [_play_button.heightAnchor constraintEqualToConstant:52],
        [_more_button.heightAnchor constraintEqualToConstant:52]
    ]];
    
    _is_ui_inited = YES;
}

-(void)preSetupLayout {
    self.view.backgroundColor = [AppColorProvider backgroundColor];
}

-(void)updateHeroGradient {
    if (!_hero_gradient) return;
    AniApplyHeaderGradient(_hero_gradient, self.traitCollection);
}

-(void)applyTheme {
    UIColor* text_color = [AppColorProvider textColor];
    UIColor* secondary_color = [AppColorProvider textSecondaryColor];
    UIColor* border_color = [[secondary_color colorWithAlphaComponent:0.35] resolvedColorWithTraitCollection:self.traitCollection];

    _title_label.textColor = text_color;
    _orig_title_label.textColor = secondary_color;
    _note_label.textColor = secondary_color;
    _back_button.tintColor = text_color;
    _share_button.tintColor = text_color;
    _body_surface_view.backgroundColor = AniCardColor();
    _body_surface_view.layer.borderColor = [[secondary_color colorWithAlphaComponent:0.14] resolvedColorWithTraitCollection:self.traitCollection].CGColor;

    _age_rating_badge.layer.borderColor = border_color.CGColor;
    _age_rating_badge.backgroundColor = [[AppColorProvider primaryColor] colorWithAlphaComponent:0.12];
    [_age_rating_badge setTitleColor:secondary_color forState:UIControlStateNormal];

    _add_list_button.layer.borderColor = [UIColor clearColor].CGColor;
    _add_list_button.backgroundColor = [AppColorProvider foregroundColor2];
    _add_list_button.tintColor = [AppColorProvider primaryColor];
    [_add_list_button setTitleColor:text_color forState:UIControlStateNormal];

    _bookmark_button.layer.borderColor = [UIColor clearColor].CGColor;
    _bookmark_button.backgroundColor = [AppColorProvider foregroundColor2];
    _comments_button.layer.borderColor = [UIColor clearColor].CGColor;
    _comments_button.backgroundColor = [AppColorProvider foregroundColor2];
    _comments_button.tintColor = [AppColorProvider primaryColor];
    [_comments_button setTitleColor:text_color forState:UIControlStateNormal];

    _more_button.tintColor = text_color;
    _more_button.backgroundColor = [AppColorProvider foregroundColor2];
    if (_release) {
        [self updateBookmarkButton];
    }

    _play_button.backgroundColor = AniCoralColor();
    [_play_button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _play_button.tintColor = [UIColor whiteColor];
    _prod_info_view.image_view.tintColor = [AppColorProvider primaryColor];
    _ep_info_view.image_view.tintColor = [AppColorProvider primaryColor];
    _status_info_view.image_view.tintColor = [AppColorProvider primaryColor];
    _author_info_view.image_view.tintColor = [AppColorProvider primaryColor];
}

-(void)setupLayout {
    self.navigationItem.title = TO_NSSTRING(_release->title_ru);
    [self applyTheme];
}

-(void)loadRelease {
    if (!_refresh_control.refreshing) {
        [_loading_view startLoading];
    }
    
    if (_release_getter) {
        [self loadWithReleaseGetter];
        return;
    }
    
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        self->_release = self->_api_proxy.api->releases().get_release(self->_release_id);
        return NO;
    } completion:^(BOOL errored) {
        [self onReleaseLoaded:errored];
    }];
}

-(void)loadWithReleaseGetter {
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        self->_release = self->_release_getter(api);
        return NO;
    } completion:^(BOOL errored) {
        [self onReleaseLoaded:errored];
    }];
}

-(void)refresh {
    self.navigationItem.title = TO_NSSTRING(_release->title_ru);
    
    _title_label.text = TO_NSSTRING(_release->title_ru);

    NSString* original_title = TO_NSSTRING(_release->title_original);
    _orig_title_label.text = original_title;
    _orig_title_label.hidden = original_title.length == 0;

    if (_release->age_rating != anixart::Release::AgeRating::Unknown) {
        [_age_rating_badge setTitle:[ReleasesPageableDataProvider getAgeRatingNameFor:_release->age_rating] forState:UIControlStateNormal];
        _age_rating_badge.hidden = NO;
    } else {
        [_age_rating_badge setTitle:@"" forState:UIControlStateNormal];
        _age_rating_badge.hidden = YES;
    }

    [self updateAddListButton];
    [self updateBookmarkButton];

    NSString* comments_title = _release->comment_count > 0 ? [self formatCount:_release->comment_count] : @"";
    [_comments_button setTitle:comments_title forState:UIControlStateNormal];

    NSString* note = TO_NSSTRING(_release->note);
    NSString* note_text = [HTMLStyleFormatter stringFromString:note];
    _note_label.text = note_text;
    _note_label.hidden = note_text.length == 0;

    NSMutableArray<NSString*>* place_parts = [NSMutableArray array];
    if (!_release->country.empty()) {
        [place_parts addObject:TO_NSSTRING(_release->country)];
    }
    NSString* year = TO_NSSTRING(_release->year);
    if (year.length > 0) {
        NSString* season_name = [[ReleasesPageableDataProvider getSeasonNameFor:_release->season] lowercaseString];
        [place_parts addObject:[NSString stringWithFormat:@"%@ %@ %@", season_name, year, NSLocalizedString(@"app.release.general.year.end", "")]];
    }
    NSString* prod_info_content = [place_parts componentsJoinedByString:@", "];

    NSString* ep_count = _release->episodes_total != 0 ? [@(_release->episodes_total) stringValue] : @"?";
    if (_release->episodes_released > 0 && _release->episodes_total > 0 && _release->episodes_released != _release->episodes_total) {
        ep_count = [NSString stringWithFormat:@"%d/%d", _release->episodes_released, _release->episodes_total];
    }
    NSString* ep_info_content;
    if (_release->duration.count() > 0) {
        ep_info_content = [NSString stringWithFormat:@"%@ %@ ~%ld %@", ep_count, NSLocalizedString(@"app.release.general.ep_info.separator", ""), _release->duration.count(), NSLocalizedString(@"app.release.general.ep_info.end", "")];
    } else {
        ep_info_content = [NSString stringWithFormat:@"%@ %@", ep_count, NSLocalizedString(@"app.release.episode_count.end", "")];
    }

    NSString* status_name = [[ReleasesPageableDataProvider getStatusNameFor:_release->status] lowercaseString];
    NSString* status_info_content = [NSString stringWithFormat:@"%@, %@%@", [ReleasesPageableDataProvider getCategoryNameFor:_release->category], status_name, [self makeAiredOnString]];

    NSMutableArray<NSString*>* author_parts = [NSMutableArray array];
    if (!_release->studio.empty()) {
        [author_parts addObject:[NSString stringWithFormat:@"%@ %@", NSLocalizedString(@"app.release.general.author_info.studio", ""), TO_NSSTRING(_release->studio)]];
    }
    if (!_release->author.empty()) {
        [author_parts addObject:[NSString stringWithFormat:@"%@ %@", NSLocalizedString(@"app.release.general.author_info.author", ""), TO_NSSTRING(_release->author)]];
    }
    if (!_release->director.empty()) {
        [author_parts addObject:[NSString stringWithFormat:@"%@ %@", NSLocalizedString(@"app.release.general.author_info.director", ""), TO_NSSTRING(_release->director)]];
    }
    NSString* author_info_content = [author_parts componentsJoinedByString:@", "];
    
    [_prod_info_view setContent:prod_info_content];
    [_ep_info_view setContent:ep_info_content];
    [_status_info_view setContent:status_info_content];
    [_author_info_view setContent:author_info_content];
    _prod_info_view.hidden = prod_info_content.length == 0;
    _ep_info_view.hidden = ep_info_content.length == 0;
    _status_info_view.hidden = status_info_content.length == 0;
    _author_info_view.hidden = author_info_content.length == 0;

    NSString* genres = TO_NSSTRING(_release->genres);
    if (genres.length > 0) {
        UIColor* genres_color = [AppColorProvider textColor];
        _tags_label.attributedText = [[NSAttributedString alloc] initWithString:genres attributes:@{
            NSFontAttributeName: _tags_label.font,
            NSForegroundColorAttributeName: genres_color,
            NSUnderlineStyleAttributeName: @(NSUnderlineStyleSingle),
            NSUnderlineColorAttributeName: genres_color
        }];
    } else {
        _tags_label.attributedText = nil;
    }
    _tags_label.hidden = genres.length == 0;

    NSString* description = TO_NSSTRING(_release->description);
    [_description_label setText:description];
    _description_label.hidden = description.length == 0;
    
    [_rating_view setRelease:_release];
    
    if (_lists_view) {
        [_lists_view setFromRelease:_release];
    }
    
    if (_video_blocks_view) {
        [_video_blocks_view setRelease:_release];
    }
    
    if (_previews_view) {
        [_previews_view setRelease:_release];
    }
    
    if (_related_view_controller) {
        ReleasesPageableDataProvider* related_data_provider = [[ReleasesPageableDataProvider alloc] initWithPages:nullptr initialReleases:_release->related_releases];
        [_related_view_controller setReleasesPageableDataProvider:related_data_provider];
    }
    
    if (_comments_view_controller) {
        CommentsPageableDataProvider* comments_data_provider = [[CommentsPageableDataProvider alloc] initWithPages:nullptr initialComments:_release->comments];
        [_comments_view_controller setDataProvider:comments_data_provider];
    }
    
    NSString* image_url_string = TO_NSSTRING(_release->image_url);
    if (image_url_string.length > 0) {
        NSURL* image_url = [NSURL URLWithString:image_url_string];
        if (image_url) {
            [_hero_backdrop_view tryLoadImageWithURL:image_url];
            [_release_image_view tryLoadImageWithURL:image_url];
        }
    }
}

-(NSString*)formatCount:(NSInteger)count {
    NSNumberFormatter* formatter = [NSNumberFormatter new];
    formatter.numberStyle = NSNumberFormatterDecimalStyle;
    formatter.locale = [NSLocale localeWithLocaleIdentifier:@"ru_RU"];
    formatter.groupingSeparator = @" ";
    return [formatter stringFromNumber:@(count)] ?: [@(count) stringValue];
}

-(void)updateBookmarkButton {
    BOOL is_favorite = _release->is_favorite;
    if (is_favorite) {
        [_bookmark_button setImage:[UIImage systemImageNamed:@"bookmark.fill"] forState:UIControlStateNormal];
    } else {
        [_bookmark_button setImage:[UIImage systemImageNamed:@"bookmark"] forState:UIControlStateNormal];
    }
    [_bookmark_button setTitle:[self formatCount:_release->favorite_count] forState:UIControlStateNormal];

    UIColor* gold = [UIColor colorWithRed:0xe2/255.0 green:0xb8/255.0 blue:0x4d/255.0 alpha:1.0];
    UIColor* title_color = is_favorite ? gold : [AppColorProvider textColor];
    UIColor* border_color = is_favorite ? gold : [[[AppColorProvider textSecondaryColor] colorWithAlphaComponent:0.35] resolvedColorWithTraitCollection:self.traitCollection];
    [_bookmark_button setTitleColor:title_color forState:UIControlStateNormal];
    _bookmark_button.tintColor = title_color;
    _bookmark_button.layer.borderColor = border_color.CGColor;
}

-(NSString*)listStatusNameFor:(anixart::Profile::ListStatus)status {
    if (status == anixart::Profile::ListStatus::NotWatching) {
        return NSLocalizedString(@"app.release.list_status.not_watching", "");
    }
    return [ProfileListsView getListStatusName:status];
}

-(void)updateAddListButton {
    [_add_list_button setTitle:[self listStatusNameFor:_release->profile_list_status] forState:UIControlStateNormal];
}

-(UIMenu*)makeAddListButtonMenu {
    __weak auto weak_self = self;
    UIMenu* menu = [UIMenu menuWithChildren:@[
        [UIAction actionWithTitle:[self listStatusNameFor:anixart::Profile::ListStatus::NotWatching] image:nil identifier:nil handler:^(UIAction* action) {
            [weak_self onAddListMenuItemSelected:anixart::Profile::ListStatus::NotWatching];
        }],
        [UIAction actionWithTitle:[self listStatusNameFor:anixart::Profile::ListStatus::Watching] image:nil identifier:nil handler:^(UIAction* action) {
            [weak_self onAddListMenuItemSelected:anixart::Profile::ListStatus::Watching];
        }],
        [UIAction actionWithTitle:[self listStatusNameFor:anixart::Profile::ListStatus::Plan] image:nil identifier:nil handler:^(UIAction* action) {
            [weak_self onAddListMenuItemSelected:anixart::Profile::ListStatus::Plan];
        }],
        [UIAction actionWithTitle:[self listStatusNameFor:anixart::Profile::ListStatus::Watched] image:nil identifier:nil handler:^(UIAction* action) {
            [weak_self onAddListMenuItemSelected:anixart::Profile::ListStatus::Watched];
        }],
        [UIAction actionWithTitle:[self listStatusNameFor:anixart::Profile::ListStatus::HoldOn] image:nil identifier:nil handler:^(UIAction* action) {
            [weak_self onAddListMenuItemSelected:anixart::Profile::ListStatus::HoldOn];
        }],
        [UIAction actionWithTitle:[self listStatusNameFor:anixart::Profile::ListStatus::Dropped] image:nil identifier:nil handler:^(UIAction* action) {
            [weak_self onAddListMenuItemSelected:anixart::Profile::ListStatus::Dropped];
        }]
    ]];
    return menu;
}

-(UIMenu*)makeMoreButtonMenu {
    __weak auto weak_self = self;
    return [UIMenu menuWithChildren:@[
        [UIAction actionWithTitle:NSLocalizedString(@"app.release.copy_title", "") image:[UIImage systemImageNamed:@"doc.on.doc"] identifier:nil handler:^(UIAction* action) {
            ReleaseViewController* vc = weak_self;
            if (!vc || !vc->_release) return;
            [UIPasteboard generalPasteboard].string = TO_NSSTRING(vc->_release->title_ru);
        }],
        [UIAction actionWithTitle:NSLocalizedString(@"app.release.copy_orig_title", "") image:[UIImage systemImageNamed:@"doc.on.doc"] identifier:nil handler:^(UIAction* action) {
            ReleaseViewController* vc = weak_self;
            if (!vc || !vc->_release) return;
            [UIPasteboard generalPasteboard].string = TO_NSSTRING(vc->_release->title_original);
        }],
        [UIAction actionWithTitle:NSLocalizedString(@"app.release.share", "") image:[UIImage systemImageNamed:@"square.and.arrow.up"] identifier:nil handler:^(UIAction* action) {
            [weak_self onShareButtonPressed:nil];
        }]
    ]];
}

-(NSString*)makeAiredOnString {
    if (_release->status != anixart::Release::Status::Ongoing) {
        return @"";
    }
    
    std::chrono::weekday weekday = _release->broadcast;
    if (weekday == std::chrono::Monday) {
        return NSLocalizedString(@"app.release.aired_on.monday", "");
    }
    if (weekday == std::chrono::Tuesday) {
        return NSLocalizedString(@"app.release.aired_on.tuesday", "");
    }
    if (weekday == std::chrono::Wednesday) {
        return NSLocalizedString(@"app.release.aired_on.wednesday", "");
    }
    if (weekday == std::chrono::Thursday) {
        return NSLocalizedString(@"app.release.aired_on.thursday", "");
    }
    if (weekday == std::chrono::Friday) {
        return NSLocalizedString(@"app.release.aired_on.friday", "");
    }
    if (weekday == std::chrono::Saturday) {
        return NSLocalizedString(@"app.release.aired_on.saturday", "");
    }
    if (weekday == std::chrono::Sunday) {
        return NSLocalizedString(@"app.release.aired_on.sunday", "");
    }
    return @"";
}

-(void)onReleaseLoaded:(BOOL)errored {
    [_loading_view endLoadingWithErrored:errored];
    if (_refresh_control.refreshing) {
        [_refresh_control endRefreshing];
    }
    
    _scroll_view.hidden = errored;
    _back_button.hidden = NO;
    _share_button.hidden = errored || !_release;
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

-(void)onAddListMenuItemSelected:(anixart::Profile::ListStatus)status {
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        api->releases().add_release_to_profile_list(self->_release->id, status);
        return YES;
    } withUICompletion:^{
        self->_release->profile_list_status = status;
        [self updateAddListButton];
    }];
}

-(void)onBackButtonPressed:(UIButton*)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

-(void)onShareButtonPressed:(UIButton*)sender {
    if (!_release) return;
    NSString* title = TO_NSSTRING(_release->title_ru);
    UIActivityViewController* activity_view_controller = [[UIActivityViewController alloc] initWithActivityItems:@[title ?: @""] applicationActivities:nil];
    if (activity_view_controller.popoverPresentationController) {
        activity_view_controller.popoverPresentationController.sourceView = _share_button;
        activity_view_controller.popoverPresentationController.sourceRect = _share_button.bounds;
    }
    [self presentViewController:activity_view_controller animated:YES completion:nil];
}

-(void)onCommentsButtonPressed:(UIButton*)sender {
    if (!_comments_section_view) return;
    CGRect rect = [_comments_section_view convertRect:_comments_section_view.bounds toView:_scroll_view];
    [_scroll_view scrollRectToVisible:rect animated:YES];
}

-(void)didExpandPressedForExpandableLabel:(ExpandableLabel*)expandable_label {
    [UIView animateWithDuration:0.2 animations:^{
        [self.view layoutIfNeeded];
    }];
}

-(IBAction)onPlayButtonPressed:(UIButton*)sender {
    [self.navigationController pushViewController:[[TypeSelectViewController alloc] initWithReleaseID:_release->id] animated:YES];
}
-(IBAction)onBookmarkButtonPressed:(UIButton*)sender {
    BOOL to_bookmark_on = !_release->is_favorite;
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        if (to_bookmark_on) {
            api->releases().add_release_to_favorites(self->_release->id);
        } else {
            api->releases().remove_release_from_favorites(self->_release->id);
        }
        return YES;
    } withUICompletion:^{
        self->_release->is_favorite = to_bookmark_on;
        self->_release->favorite_count += to_bookmark_on ? 1 : -1;
        [self updateBookmarkButton];
    }];
}

-(void)onVideoBlockShowAllPressed {
    // TODO
}

-(void)onRelatedShowAllPressed {
    ReleaseRelatedViewController* view_controller = [[ReleaseRelatedViewController alloc] initWithPages:_api_proxy.api->releases().release_related(_release->related->id, 0)];
    [self.navigationController pushViewController:view_controller animated:YES];
}

-(void)onCommentsShowAllPresed {
    CommentsTableViewController* view_controller = [[CommentsTableViewController alloc] initWithTableView:[UITableView new] pages:_api_proxy.api->releases().release_comments(_release->id, 0, anixart::Comment::Sort::Newest)];
    view_controller.delegate = self;
    [self.navigationController pushViewController:view_controller animated:YES];
}

-(void)releaseRatingView:(ReleaseRatingView*)release_rating_view didPressedVote:(NSInteger)vote {
    BOOL is_vote_remove = _release->your_vote == vote;
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        if (is_vote_remove) {
            api->releases().delete_release_vote(self->_release->id);
        }
        else {
            api->releases().release_vote(self->_release->id, static_cast<int32_t>(vote));
        }
        return NO;
    } completion:^(BOOL errored) {
        [release_rating_view setErrored:errored];
        if (!errored) {
            // TODO: just refresh?
            self->_release->vote_count += !is_vote_remove ? +1 : -1;
            self->_release->your_vote = !is_vote_remove ? static_cast<int32_t>(vote) : 0;
            [release_rating_view setRelease:self->_release];
        }
    }];
}

-(void)releaseVideoBlocksView:(ReleaseVideoBlocksView *)release_video_blocks didSelectBanner:(anixart::ReleaseVideoBanner::Ptr)block {
    // TODO
}

-(void)releasePreviewView:(ReleasePreviewsView *)release_preview_view didSelectPreviewWithUrl:(NSURL *)url {
    // TODO
}

-(void)releaseRelatedView:(ReleaseRelatedView *)release_related__view didSelectRelease:(anixart::Release::Ptr)release {
    [self.navigationController pushViewController:[[ReleaseViewController alloc] initWithRelease:release] animated:YES];
}

-(void)didReplyPressedForCommentsTableView:(UITableView *)table_view comment:(anixart::Comment::Ptr)comment {
    [self.navigationController pushViewController:[[CommentRepliesViewController alloc] initWithReplyToComment:comment] animated:YES];
}

-(IBAction)onRefresh:(UIRefreshControl*)refresh_control {
    [self loadRelease];
}

-(void)didReloadForLoadableView:(LoadableView*)loadable_view {
    [self loadRelease];
}

@end
