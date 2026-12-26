//
//  ExpandableLabel.m
//  anibook
//
//  Created by Toilettrauma on 18.04.2025.
//

#import <Foundation/Foundation.h>
#import "ExpandableLabel.h"
#import "AppColor.h"

@interface ExpandableLabel ()
@property(nonatomic, retain) UIStackView* stack_view;
@property(nonatomic, retain) UILabel* text_label;
@property(nonatomic, retain) UIButton* show_all_button;
@property(nonatomic) NSInteger number_of_lines;
@property(nonatomic) BOOL show_all_button_pressed;

@end

@implementation ExpandableLabel

-(instancetype)init {
    self = [super init];
    
    _number_of_lines = 5;
    [self setup];
    [self setupLayout];
    
    return self;
}
-(void)setup {
    _stack_view = [UIStackView new];
    _stack_view.axis = UILayoutConstraintAxisVertical;
    _stack_view.alignment = UIStackViewAlignmentFill;
    _stack_view.spacing = 10;

    _text_label = [UILabel new];
    _text_label.numberOfLines = _number_of_lines;
    _text_label.textAlignment = NSTextAlignmentNatural;
    _text_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    _text_label.lineBreakMode = NSLineBreakByWordWrapping;

    _show_all_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_show_all_button setTitle:NSLocalizedString(@"app.common.expandable_label.show_all.title", "") forState:UIControlStateNormal];
    _show_all_button.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    _show_all_button.hidden = YES;
    [_show_all_button addTarget:self action:@selector(onShowAllButtonPressed:) forControlEvents:UIControlEventTouchUpInside];

    [self addSubview:_stack_view];
    [_stack_view addArrangedSubview:_text_label];
    [_stack_view addArrangedSubview:_show_all_button];

    _stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_stack_view.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_stack_view.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_stack_view.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_stack_view.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]
    ]];
}
-(void)setupLayout {
    _text_label.textColor = [AppColorProvider textColor];
    [_show_all_button setTitleColor:[AppColorProvider textColor] forState:UIControlStateNormal];
}

-(void)layoutSubviews {
    [super layoutSubviews];
    [self updateShowAllButton];
}

-(void)setText:(NSString*)text {
    _text_label.text = text;
    _show_all_button_pressed = NO;
    _show_all_button.hidden = YES;
    [self setNeedsLayout];
}
-(void)setNumberOfLines:(NSInteger)number_of_lines {
    _number_of_lines = number_of_lines;
    _text_label.numberOfLines = number_of_lines;
    _show_all_button_pressed = NO;
    _show_all_button.hidden = YES;
    [self setNeedsLayout];
}
-(void)setExpandTitle:(NSString*)title {
    [_show_all_button setTitle:title forState:UIControlStateNormal];
}
-(void)setFont:(UIFont*)font {
    _text_label.font = font;
    [self setNeedsLayout];
}
-(void)setTextAlignment:(NSTextAlignment)text_alignment {
    _text_label.textAlignment = text_alignment;
}

-(void)updateShowAllButton {
    if (_show_all_button_pressed || [_text_label.text length] == 0) {
        _show_all_button.hidden = YES;
        return;
    }
    CGFloat width = _text_label.bounds.size.width;
    if (width <= 0) {
        _show_all_button.hidden = YES;
        return;
    }
    CGSize text_size = [_text_label.text boundingRectWithSize:CGSizeMake(width, CGFLOAT_MAX) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName: _text_label.font} context:nil].size;
    CGSize full_size = [_text_label sizeThatFits:CGSizeMake(width, CGFLOAT_MAX)];
    _show_all_button.hidden = text_size.height <= full_size.height + 0.5;
}

-(IBAction)onShowAllButtonPressed:(UIButton*)sender {
    _show_all_button_pressed = YES;
    _show_all_button.hidden = YES;
    _text_label.numberOfLines = 0;
    [UIView animateWithDuration:0.2 animations:^{
        [self layoutIfNeeded];
    } completion:^(BOOL finished) {
        if ([self->_delegate respondsToSelector:@selector(didExpandPressedForExpandableLabel:)]) {
            [self->_delegate didExpandPressedForExpandableLabel:self];
        }
    }];
}

@end
