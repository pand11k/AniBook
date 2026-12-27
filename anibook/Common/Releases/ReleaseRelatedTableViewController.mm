//
//  ReleasesRelatedTableViewController.m
//  anibook
//
//  Created by Toilettrauma on 13.06.2025.
//

#import <Foundation/Foundation.h>
#import "ReleaseRelatedTableViewController.h"
#import "LoadableView.h"
#import "StringCvt.h"
#import "AppColor.h"
#import "StarsVoteView.h"

@interface ReleaseRelatedTableViewCell ()
@property(nonatomic, retain) UIView* card_view;
@property(nonatomic, retain) LoadableImageView* image_view;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) UILabel* year_label;
@property(nonatomic, retain) UIImageView* star_image_view;
@property(nonatomic, retain) UILabel* rating_label;
@property(nonatomic, retain) UILabel* category_label;

@end

@interface ReleaseRelatedTableViewController ()

@end

@implementation ReleaseRelatedTableViewCell

+(NSString*)getIdentifier {
    return @"ReleaseRelatedTableViewCell";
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
    _card_view.backgroundColor = [AppColorProvider foregroundColor1];
    _card_view.layer.cornerRadius = 18;
    _card_view.layer.borderWidth = 1;
    _card_view.layer.borderColor = [[AppColorProvider secondaryColor] colorWithAlphaComponent:0.14].CGColor;
    _card_view.clipsToBounds = YES;

    _image_view = [LoadableImageView new];
    _image_view.clipsToBounds = YES;
    _image_view.layer.cornerRadius = 12;
    _image_view.contentMode = UIViewContentModeScaleAspectFill;
    
    _title_label = [UILabel new];
    _title_label.numberOfLines = 2;
    _title_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    _title_label.lineBreakMode = NSLineBreakByTruncatingTail;
    
    _year_label = [UILabel new];
    _year_label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    
    _star_image_view = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"star.fill"]];
    _star_image_view.contentMode = UIViewContentModeScaleAspectFit;
    
    _rating_label = [UILabel new];
    _rating_label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightSemibold];
    
    _category_label = [UILabel new];
    _category_label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightMedium];
    
    [self.contentView addSubview:_card_view];
    [_card_view addSubview:_image_view];
    [_card_view addSubview:_title_label];
    [_card_view addSubview:_year_label];
    [_card_view addSubview:_rating_label];
    [_card_view addSubview:_star_image_view];
    [_card_view addSubview:_category_label];
    
    _card_view.translatesAutoresizingMaskIntoConstraints = NO;
    _image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    _year_label.translatesAutoresizingMaskIntoConstraints = NO;
    _rating_label.translatesAutoresizingMaskIntoConstraints = NO;
    _star_image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _category_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_card_view.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:4],
        [_card_view.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:12],
        [_card_view.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-12],
        [_card_view.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-4],

        [_image_view.topAnchor constraintEqualToAnchor:_card_view.topAnchor constant:7],
        [_image_view.leadingAnchor constraintEqualToAnchor:_card_view.leadingAnchor constant:8],
        [_image_view.bottomAnchor constraintEqualToAnchor:_card_view.bottomAnchor constant:-7],
        [_image_view.widthAnchor constraintEqualToAnchor:_image_view.heightAnchor multiplier:(10. / 16)],
        
        [_title_label.topAnchor constraintEqualToAnchor:_card_view.topAnchor constant:10],
        [_title_label.leadingAnchor constraintEqualToAnchor:_image_view.trailingAnchor constant:12],
        [_title_label.trailingAnchor constraintEqualToAnchor:_card_view.trailingAnchor constant:-12],
        
        [_year_label.topAnchor constraintEqualToAnchor:_title_label.bottomAnchor constant:7],
        [_year_label.leadingAnchor constraintEqualToAnchor:_title_label.leadingAnchor],
        
        [_rating_label.topAnchor constraintEqualToAnchor:_year_label.topAnchor],
        [_rating_label.leadingAnchor constraintGreaterThanOrEqualToAnchor:_year_label.trailingAnchor constant:8],
        [_rating_label.bottomAnchor constraintGreaterThanOrEqualToAnchor:_title_label.bottomAnchor],
        
        [_star_image_view.centerYAnchor constraintEqualToAnchor:_rating_label.centerYAnchor],
        [_star_image_view.leadingAnchor constraintGreaterThanOrEqualToAnchor:_rating_label.trailingAnchor constant:8],
        [_star_image_view.widthAnchor constraintEqualToConstant:13],
        [_star_image_view.heightAnchor constraintEqualToConstant:13],

        [_category_label.topAnchor constraintEqualToAnchor:_rating_label.topAnchor],
        [_category_label.leadingAnchor constraintEqualToAnchor:_star_image_view.trailingAnchor constant:8],
        [_category_label.trailingAnchor constraintLessThanOrEqualToAnchor:_card_view.trailingAnchor constant:-12]
    ]];
}

-(void)setupLayout {
    _image_view.backgroundColor = [AppColorProvider backgroundColor];
    _title_label.textColor = [AppColorProvider textColor];
    _year_label.textColor = [AppColorProvider textSecondaryColor];
    _rating_label.textColor = [AppColorProvider primaryColor];
    _star_image_view.tintColor = [AppColorProvider idleColor];
    _category_label.textColor = [AppColorProvider textSecondaryColor];
}

-(void)setImageUrl:(NSURL*)url {
    [_image_view tryLoadImageWithURL:url];
}
-(void)setTitle:(NSString*)title {
    _title_label.text = title;
}
-(void)setYear:(NSString*)year {
    _year_label.text = year;
}
-(void)setRating:(NSString*)rating {
    _rating_label.text = rating;
}
-(void)setCategory:(NSString*)category {
    _category_label.text = category;
}
@end

@implementation ReleaseRelatedTableViewController

-(void)tableViewDidLoad {
    [self.tableView registerClass:ReleaseRelatedTableViewCell.class forCellReuseIdentifier:[ReleaseRelatedTableViewCell getIdentifier]];
}

-(CGFloat)tableView:(UITableView*)table_view heightForRowAtIndexPath:(NSIndexPath*)index_path {
    return 108;
}

-(UITableViewCell*)tableView:(UITableView*)table_view cellForRowAtIndexPath:(NSIndexPath*)index_path withRelease:(anixart::Release::Ptr)release {
    ReleaseRelatedTableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[ReleaseRelatedTableViewCell getIdentifier] forIndexPath:index_path];
    NSURL* image_url = [NSURL URLWithString:TO_NSSTRING(release->image_url)];
    double rating = round(release->grade * 10) / 10;
    NSString* category = [ReleasesPageableDataProvider getCategoryNameFor:release->category];
    
    [cell setImageUrl:image_url];
    [cell setTitle:TO_NSSTRING(release->title_ru)];
    [cell setYear:TO_NSSTRING(release->year)];
    [cell setRating:[@(rating) stringValue]];
    [cell setCategory:category];
    
    return cell;
}

@end
