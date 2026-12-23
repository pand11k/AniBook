//
//  ReleaseTableViewCell.m
//  AniAnglia
//
//  Created by Toilettrauma on 16.04.2025.
//

#import <Foundation/Foundation.h>
#import "ReleaseTableViewCell.h"
#import "LoadableView.h"
#import "AppColor.h"
#import "StringCvt.h"

@interface ReleaseTableViewCell ()
@property(nonatomic, retain) LoadableImageView* image_view;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) UILabel* description_label;
@property(nonatomic, retain) UILabel* meta_label;
@property(nonatomic, copy) NSString* ep_count_text;
@property(nonatomic) double rating_value;
@end

@implementation ReleaseTableViewCell

static const CGFloat POSTER_WIDTH = 104;
static const CGFloat POSTER_HEIGHT = 156;

+(NSString*)getIdentifier {
    return @"ReleaseTableViewCell";
}

+(UIColor*)getBadgeColor:(double)rating {
    return [UIColor colorWithWhite:0.0 alpha:0.65];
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
    self.selectionStyle = UITableViewCellSelectionStyleDefault;

    _image_view = [LoadableImageView new];
    _image_view.layer.cornerRadius = 16;
    _image_view.clipsToBounds = YES;
    _image_view.contentMode = UIViewContentModeScaleAspectFill;

    _title_label = [UILabel new];
    _title_label.numberOfLines = 2;
    _title_label.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    _title_label.lineBreakMode = NSLineBreakByTruncatingTail;

    _meta_label = [UILabel new];
    _meta_label.numberOfLines = 1;
    _meta_label.font = [UIFont systemFontOfSize:13.5 weight:UIFontWeightRegular];

    _description_label = [UILabel new];
    _description_label.numberOfLines = 4;
    _description_label.font = [UIFont systemFontOfSize:12.5 weight:UIFontWeightRegular];
    _description_label.lineBreakMode = NSLineBreakByTruncatingTail;

    [self.contentView addSubview:_image_view];
    [self.contentView addSubview:_title_label];
    [self.contentView addSubview:_meta_label];
    [self.contentView addSubview:_description_label];

    _image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    _meta_label.translatesAutoresizingMaskIntoConstraints = NO;
    _description_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_image_view.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:16],
        [_image_view.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_image_view.widthAnchor constraintEqualToConstant:POSTER_WIDTH],
        [_image_view.heightAnchor constraintEqualToConstant:POSTER_HEIGHT],

        [_title_label.topAnchor constraintEqualToAnchor:_image_view.topAnchor constant:2],
        [_title_label.leadingAnchor constraintEqualToAnchor:_image_view.trailingAnchor constant:20],
        [_title_label.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-16],

        [_meta_label.topAnchor constraintEqualToAnchor:_title_label.bottomAnchor constant:6],
        [_meta_label.leadingAnchor constraintEqualToAnchor:_title_label.leadingAnchor],
        [_meta_label.trailingAnchor constraintLessThanOrEqualToAnchor:_title_label.trailingAnchor],

        [_description_label.topAnchor constraintEqualToAnchor:_meta_label.bottomAnchor constant:8],
        [_description_label.leadingAnchor constraintEqualToAnchor:_title_label.leadingAnchor],
        [_description_label.trailingAnchor constraintEqualToAnchor:_title_label.trailingAnchor],
        [_description_label.bottomAnchor constraintLessThanOrEqualToAnchor:_image_view.bottomAnchor],
    ]];
}

-(void)setupLayout {
    _image_view.backgroundColor = [AppColorProvider foregroundColor1];
    _title_label.textColor = [AppColorProvider textColor];
    _meta_label.textColor = [AppColorProvider textSecondaryColor];
    _description_label.textColor = [AppColorProvider textShyColor];
}

-(void)updateMetaLabel {
    NSMutableAttributedString* text = [[NSMutableAttributedString alloc] initWithString:(_ep_count_text ?: @"") attributes:@{
        NSForegroundColorAttributeName: [AppColorProvider textSecondaryColor],
        NSFontAttributeName: [UIFont systemFontOfSize:13.5 weight:UIFontWeightRegular]
    }];
    if (_rating_value > 0) {
        NSString* rating_text = [NSString stringWithFormat:@"  \u2022  %.1f \u2605", round(_rating_value * 10) / 10];
        [text appendAttributedString:[[NSAttributedString alloc] initWithString:rating_text attributes:@{
            NSForegroundColorAttributeName: [AppColorProvider textSecondaryColor],
            NSFontAttributeName: [UIFont systemFontOfSize:13.5 weight:UIFontWeightSemibold]
        }]];
    }
    _meta_label.attributedText = text;
}

-(void)setImageUrl:(NSURL*)image_url {
    [_image_view tryLoadImageWithURL:image_url];
}
-(void)setTitle:(NSString*)title {
    _title_label.text = title;
}
-(void)setDescription:(NSString*)description; {
    _description_label.text = description;
}

-(void)setEpCount:(NSUInteger)ep_count totalEpCount:(NSUInteger)total_ep_count {
    NSString* total_episodes_count = total_ep_count != 0 ? [@(total_ep_count) stringValue] : @"?";
    _ep_count_text = [NSString stringWithFormat:@"%@: %@/%@", NSLocalizedString(@"app.release_search.ep_count.text", ""), [@(ep_count) stringValue], total_episodes_count];
    [self updateMetaLabel];
}

-(void)setRating:(double)rating {
    _rating_value = rating;
    [self updateMetaLabel];
}

@end
