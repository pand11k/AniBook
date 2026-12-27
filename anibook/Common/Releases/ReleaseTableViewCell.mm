//
//  ReleaseTableViewCell.m
//  anibook
//
//  Created by Toilettrauma on 16.04.2025.
//

#import <Foundation/Foundation.h>
#import "ReleaseTableViewCell.h"
#import "LoadableView.h"
#import "AppColor.h"
#import "StringCvt.h"

@interface ReleaseTableViewCell ()
@property(nonatomic, retain) UIView* card_view;
@property(nonatomic, retain) LoadableImageView* image_view;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) UILabel* description_label;
@property(nonatomic, retain) UIView* meta_pill_view;
@property(nonatomic, retain) UILabel* meta_label;
@property(nonatomic, copy) NSString* ep_count_text;
@property(nonatomic) double rating_value;
@end

@implementation ReleaseTableViewCell

static const CGFloat POSTER_WIDTH = 94;
static const CGFloat POSTER_HEIGHT = 141;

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

    _card_view = [UIView new];
    _card_view.layer.cornerRadius = 18;
    _card_view.layer.borderWidth = 1;
    _card_view.layer.masksToBounds = YES;

    _image_view = [LoadableImageView new];
    _image_view.layer.cornerRadius = 12;
    _image_view.clipsToBounds = YES;
    _image_view.contentMode = UIViewContentModeScaleAspectFit;

    _title_label = [UILabel new];
    _title_label.numberOfLines = 2;
    _title_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    _title_label.lineBreakMode = NSLineBreakByTruncatingTail;

    _meta_label = [UILabel new];
    _meta_label.numberOfLines = 1;
    _meta_label.font = [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold];
    _meta_label.adjustsFontSizeToFitWidth = YES;
    _meta_label.minimumScaleFactor = 0.82;
    _meta_label.lineBreakMode = NSLineBreakByTruncatingTail;
    _meta_pill_view = [UIView new];
    _meta_pill_view.backgroundColor = [AppColorProvider foregroundColor2];
    _meta_pill_view.layer.cornerRadius = 11;
    _meta_pill_view.clipsToBounds = YES;

    _description_label = [UILabel new];
    _description_label.numberOfLines = 2;
    _description_label.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    _description_label.lineBreakMode = NSLineBreakByTruncatingTail;

    [self.contentView addSubview:_card_view];
    [_card_view addSubview:_image_view];
    [_card_view addSubview:_title_label];
    [_card_view addSubview:_meta_pill_view];
    [_meta_pill_view addSubview:_meta_label];
    [_card_view addSubview:_description_label];

    _card_view.translatesAutoresizingMaskIntoConstraints = NO;
    _image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    _meta_pill_view.translatesAutoresizingMaskIntoConstraints = NO;
    _meta_label.translatesAutoresizingMaskIntoConstraints = NO;
    _description_label.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_card_view.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:7],
        [_card_view.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:12],
        [_card_view.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-12],
        [_card_view.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-7],

        [_image_view.leadingAnchor constraintEqualToAnchor:_card_view.leadingAnchor constant:9],
        [_image_view.centerYAnchor constraintEqualToAnchor:_card_view.centerYAnchor],
        [_image_view.widthAnchor constraintEqualToConstant:POSTER_WIDTH],
        [_image_view.heightAnchor constraintEqualToConstant:POSTER_HEIGHT],

        [_title_label.topAnchor constraintEqualToAnchor:_card_view.topAnchor constant:10],
        [_title_label.leadingAnchor constraintEqualToAnchor:_image_view.trailingAnchor constant:12],
        [_title_label.trailingAnchor constraintEqualToAnchor:_card_view.trailingAnchor constant:-10],

        [_meta_pill_view.topAnchor constraintEqualToAnchor:_title_label.bottomAnchor constant:5],
        [_meta_pill_view.leadingAnchor constraintEqualToAnchor:_title_label.leadingAnchor],
        [_meta_pill_view.trailingAnchor constraintLessThanOrEqualToAnchor:_title_label.trailingAnchor],
        [_meta_pill_view.heightAnchor constraintEqualToConstant:23],
        [_meta_label.leadingAnchor constraintEqualToAnchor:_meta_pill_view.leadingAnchor constant:9],
        [_meta_label.trailingAnchor constraintEqualToAnchor:_meta_pill_view.trailingAnchor constant:-9],
        [_meta_label.centerYAnchor constraintEqualToAnchor:_meta_pill_view.centerYAnchor],

        [_description_label.topAnchor constraintEqualToAnchor:_meta_pill_view.bottomAnchor constant:7],
        [_description_label.leadingAnchor constraintEqualToAnchor:_title_label.leadingAnchor],
        [_description_label.trailingAnchor constraintEqualToAnchor:_title_label.trailingAnchor],
        [_description_label.bottomAnchor constraintLessThanOrEqualToAnchor:_card_view.bottomAnchor constant:-9],
    ]];
}

-(void)setupLayout {
    _card_view.backgroundColor = [AppColorProvider foregroundColor1];
    _card_view.layer.borderColor = [[AppColorProvider secondaryColor] colorWithAlphaComponent:0.14].CGColor;
    _image_view.backgroundColor = [AppColorProvider backgroundColor];
    _title_label.textColor = [AppColorProvider textColor];
    _meta_label.textColor = [AppColorProvider primaryColor];
    _description_label.textColor = [AppColorProvider textShyColor];

    UIView* selected_background = [UIView new];
    selected_background.backgroundColor = [AppColorProvider foregroundColor2];
    selected_background.layer.cornerRadius = 18;
    self.selectedBackgroundView = selected_background;
}

-(void)updateMetaLabel {
    NSMutableAttributedString* text = [[NSMutableAttributedString alloc] initWithString:(_ep_count_text ?: @"") attributes:@{
        NSForegroundColorAttributeName: [AppColorProvider primaryColor],
            NSFontAttributeName: [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]
    }];
    if (_rating_value > 0) {
        NSString* rating_text = [NSString stringWithFormat:@"  \u2022  %.1f \u2605", round(_rating_value * 10) / 10];
        [text appendAttributedString:[[NSAttributedString alloc] initWithString:rating_text attributes:@{
            NSForegroundColorAttributeName: [AppColorProvider idleColor],
            NSFontAttributeName: [UIFont systemFontOfSize:11 weight:UIFontWeightSemibold]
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
