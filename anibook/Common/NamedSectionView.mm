//
//  NamedSectionView.m
//  anibook
//
//  Created by Toilettrauma on 10.06.2025.
//

#import <Foundation/Foundation.h>
#import "NamedSectionView.h"
#import "AppColor.h"

@interface NamedSectionView ()
@property(nonatomic, retain) NSString* name;
@property(nonatomic, retain) UIView* header_view;
@property(nonatomic, retain) UILabel* name_label;
@property(nonatomic, retain) UIButton* show_all_button;
@property(nonatomic, retain) NSLayoutConstraint* name_button_constraint;
@property(nonatomic, retain) NSLayoutConstraint* name_trailing_constraint;
// maybe change to weak
@property(nonatomic, retain) UIView* view;
@property(nonatomic, copy) void(^show_all_handler)(void);

@end

@implementation NamedSectionView

-(instancetype)initWithName:(NSString *)name {
    self = [super init];
    
    _name = name;

    [self setup];
    [self setupLayout];
    
    return self;
}

-(instancetype)initWithName:(NSString*)name view:(UIView*)view {
    self = [self initWithName:name];
    
    [self setView:view];
    
    return self;
}
-(instancetype)initWithName:(NSString*)name viewController:(UIViewController*)view_controller {
    return [self initWithName:name view:view_controller.view];
}

-(void)setup {
    _header_view = [UIView new];
    _header_view.backgroundColor = [AppColorProvider foregroundColor1];
    _header_view.layer.cornerRadius = 15;
    _header_view.layer.borderWidth = 1;
    _header_view.layer.borderColor = [[AppColorProvider secondaryColor] colorWithAlphaComponent:0.12].CGColor;

    _name_label = [UILabel new];
    _name_label.text = _name;
    _name_label.font = [UIFont systemFontOfSize:18 weight:UIFontWeightSemibold];
    
    _show_all_button = [UIButton new];
    [_show_all_button setTitle:NSLocalizedString(@"app.common.named_section.show_all", "") forState:UIControlStateNormal];
    _show_all_button.titleLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    _show_all_button.contentEdgeInsets = UIEdgeInsetsMake(7, 11, 7, 11);
    _show_all_button.backgroundColor = [[AppColorProvider primaryColor] colorWithAlphaComponent:0.12];
    _show_all_button.layer.cornerRadius = 12;
    _show_all_button.clipsToBounds = YES;
    [_show_all_button addTarget:self action:@selector(onShowAllButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    
    [self addSubview:_header_view];
    [_header_view addSubview:_name_label];
    [_header_view addSubview:_show_all_button];
    
    _header_view.translatesAutoresizingMaskIntoConstraints = NO;
    _name_label.translatesAutoresizingMaskIntoConstraints = NO;
    _show_all_button.translatesAutoresizingMaskIntoConstraints = NO;
    _name_button_constraint = [_name_label.trailingAnchor constraintLessThanOrEqualToAnchor:_show_all_button.leadingAnchor constant:-8];
    _name_trailing_constraint = [_name_label.trailingAnchor constraintLessThanOrEqualToAnchor:_header_view.trailingAnchor constant:-13];
    _name_trailing_constraint.active = YES;
    [NSLayoutConstraint activateConstraints:@[
        [_header_view.topAnchor constraintEqualToAnchor:self.layoutMarginsGuide.topAnchor],
        [_header_view.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor constant:14],
        [_header_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor constant:-14],
        [_header_view.heightAnchor constraintEqualToConstant:46],

        [_name_label.centerYAnchor constraintEqualToAnchor:_header_view.centerYAnchor],
        [_name_label.leadingAnchor constraintEqualToAnchor:_header_view.leadingAnchor constant:13],
        [_show_all_button.centerYAnchor constraintEqualToAnchor:_header_view.centerYAnchor],
        [_show_all_button.trailingAnchor constraintEqualToAnchor:_header_view.trailingAnchor constant:-7],
    ]];
    
    _show_all_button.hidden = YES;
}

-(void)setupLayout {
    self.backgroundColor = [AppColorProvider backgroundColor];
    _name_label.textColor = [AppColorProvider textColor];
    [_show_all_button setTitleColor:[AppColorProvider primaryColor] forState:UIControlStateNormal];
}

-(void)setupShowAllButtonLayout {
    
}

-(void)setView:(UIView*)view {
    if (_view) {
        [_view removeFromSuperview];
    }
    _view = view;
    
    [self addSubview:_view];
    
    _view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_view.topAnchor constraintEqualToAnchor:_header_view.bottomAnchor constant:10],
        [_view.leadingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.leadingAnchor constant:14],
        [_view.trailingAnchor constraintEqualToAnchor:self.layoutMarginsGuide.trailingAnchor constant:-14],
        [_view.bottomAnchor constraintEqualToAnchor:self.layoutMarginsGuide.bottomAnchor],
    ]];
}

-(void)setShowAllButtonEnabled:(BOOL)enabled {
    _show_all_button.hidden = !enabled;
    _name_button_constraint.active = enabled;
    _name_trailing_constraint.active = !enabled;
}

-(void)setShowAllHandler:(void(^)(void))handler {
    _show_all_handler = handler;
}

-(IBAction)onShowAllButtonPressed:(UIButton*)sender {
    if (_show_all_handler) {
        _show_all_handler();
    }
}

@end
