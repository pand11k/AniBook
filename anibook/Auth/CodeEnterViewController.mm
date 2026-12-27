//
//  CodeEnterViewController.m
//  anibook
//
//  Created by Toilettrauma on 13.11.2025.
//

#import <Foundation/Foundation.h>
#import "CodeEnterViewController.h"
#import "TextErrorField.h"
#import "AppColor.h"
#import "AniUIShared.h"

@interface CodeEnterViewController () <UITextFieldDelegate>
@property(nonatomic, retain) TextErrorField* code_view;
@property(nonatomic, retain) UITextField* code_field;
@property(nonatomic, retain) UILabel* check_spam_label;
@property(nonatomic, retain) UIButton* resend_button;
@property(nonatomic, retain) UIButton* submit_button;
@property(nonatomic, retain) UIActivityIndicatorView* activity_indicator_view;
@property(nonatomic, retain) NSString* code_error_text;
@property(nonatomic, retain) UIScrollView* scroll_view;
@property(nonatomic, retain) UIStackView* content_stack;

@end

@implementation CodeEnterViewController

-(void)viewDidLoad {
    [super viewDidLoad];
    
    [self setup];
    [self setupLayout];
}

-(void)setup {
    _scroll_view = [UIScrollView new];
    _scroll_view.showsVerticalScrollIndicator = NO;
    _scroll_view.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.view addSubview:_scroll_view];

    _content_stack = [UIStackView new];
    _content_stack.axis = UILayoutConstraintAxisVertical;
    _content_stack.alignment = UIStackViewAlignmentFill;
    _content_stack.spacing = 12;
    [_scroll_view addSubview:_content_stack];

    UIView* logo_wrapper = [UIView new];
    UIImageView* logo = [UIImageView new];
    logo.image = [UIImage imageNamed:@"LogoAnibook"];
    logo.contentMode = UIViewContentModeScaleAspectFit;
    logo.layer.cornerRadius = 24;
    logo.clipsToBounds = YES;
    [logo_wrapper addSubview:logo];
    logo.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [logo_wrapper.heightAnchor constraintEqualToConstant:94],
        [logo.widthAnchor constraintEqualToConstant:82],
        [logo.heightAnchor constraintEqualToConstant:82],
        [logo.centerXAnchor constraintEqualToAnchor:logo_wrapper.centerXAnchor],
        [logo.centerYAnchor constraintEqualToAnchor:logo_wrapper.centerYAnchor]
    ]];

    UILabel* title = [UILabel new];
    title.text = NSLocalizedString(@"app.code_enter.title", @"");
    title.font = [UIFont systemFontOfSize:27 weight:UIFontWeightBold];
    title.textColor = AniTextColor();
    title.textAlignment = NSTextAlignmentCenter;
    UILabel* subtitle = [UILabel new];
    subtitle.text = NSLocalizedString(@"app.code_enter.subtitle", @"");
    subtitle.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    subtitle.textColor = AniSecondaryTextColor();
    subtitle.textAlignment = NSTextAlignmentCenter;
    subtitle.numberOfLines = 0;

    _code_view = [TextErrorField new];
    _code_field = _code_view.field;
    _code_field.keyboardType = UIKeyboardTypeDefault;
    _code_field.placeholder = NSLocalizedString(@"app.code_enter.code_enter", @"");
    _code_field.autocorrectionType = UITextAutocorrectionTypeNo;
    _code_field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    _code_field.returnKeyType = UIReturnKeyDone;
    _code_field.clearButtonMode = UITextFieldViewModeWhileEditing;
    _code_field.delegate = self;
    AniStyleInputField(_code_field, @"number");
    [_code_view.heightAnchor constraintEqualToConstant:76].active = YES;

    _check_spam_label = [UILabel new];
    _check_spam_label.text = NSLocalizedString(@"app.auth.check_spam", @"");
    _check_spam_label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
    _check_spam_label.textColor = AniSecondaryTextColor();
    _check_spam_label.textAlignment = NSTextAlignmentCenter;
    _check_spam_label.numberOfLines = 0;

    _resend_button = [UIButton buttonWithType:UIButtonTypeSystem];
    [_resend_button setTitle:NSLocalizedString(@"app.code_enter.resend", @"") forState:UIControlStateNormal];
    [_resend_button setTitleColor:AniCoralColor() forState:UIControlStateNormal];
    _resend_button.titleLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightSemibold];
    _resend_button.layer.cornerRadius = 15;
    _resend_button.backgroundColor = AniPillColor();
    [_resend_button addTarget:self action:@selector(onResendButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    [_resend_button.heightAnchor constraintEqualToConstant:52].active = YES;

    _submit_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_submit_button setTitle:NSLocalizedString(@"app.code_enter.submit", @"") forState:UIControlStateNormal];
    AniStylePrimaryButton(_submit_button);
    [_submit_button addTarget:self action:@selector(onSubmitButtonPressed:) forControlEvents:UIControlEventTouchUpInside];
    [_submit_button.heightAnchor constraintEqualToConstant:56].active = YES;

    _activity_indicator_view = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    _activity_indicator_view.color = UIColor.whiteColor;
    _activity_indicator_view.hidesWhenStopped = YES;
    [_submit_button addSubview:_activity_indicator_view];
    _activity_indicator_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_activity_indicator_view.centerYAnchor constraintEqualToAnchor:_submit_button.centerYAnchor],
        [_activity_indicator_view.leadingAnchor constraintEqualToAnchor:_submit_button.leadingAnchor constant:18]
    ]];

    for (UIView* view in @[logo_wrapper, title, subtitle, _code_view, _check_spam_label, _resend_button, _submit_button]) {
        [_content_stack addArrangedSubview:view];
    }
    [_content_stack setCustomSpacing:18 afterView:logo_wrapper];
    [_content_stack setCustomSpacing:6 afterView:title];
    [_content_stack setCustomSpacing:22 afterView:subtitle];
    [_content_stack setCustomSpacing:4 afterView:_code_view];
    [_content_stack setCustomSpacing:18 afterView:_check_spam_label];
    [_content_stack setCustomSpacing:10 afterView:_resend_button];

    _scroll_view.translatesAutoresizingMaskIntoConstraints = NO;
    _content_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_scroll_view.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor],
        [_scroll_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_scroll_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_scroll_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],
        [_content_stack.topAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.topAnchor constant:24],
        [_content_stack.leadingAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.leadingAnchor constant:24],
        [_content_stack.trailingAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.trailingAnchor constant:-24],
        [_content_stack.bottomAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.bottomAnchor constant:-28],
        [_scroll_view.contentLayoutGuide.widthAnchor constraintEqualToAnchor:_scroll_view.frameLayoutGuide.widthAnchor]
    ]];

    if (_code_error_text) [_code_view showError:_code_error_text];
}

-(void)setupLayout {
    self.view.backgroundColor = [AppColorProvider backgroundColor];
}

-(void)showCodeError:(NSString*)error_message {
    if (!_code_view) {
        _code_error_text = error_message;
        return;
    }
    if (error_message) {
        [_code_view showError:error_message];
    } else {
        [_code_view clearError];
    }
}

-(BOOL)textFieldShouldReturn:(UITextField*)text_field {
    [text_field resignFirstResponder];
    return NO;
}

-(IBAction)onResendButtonPressed:(UIButton*)sender {
    [_activity_indicator_view startAnimating];
    [_delegate didResendForCodeEnterViewController:self completionHandler:^(BOOL errored) {
        [self->_activity_indicator_view stopAnimating];
    }];
}

-(IBAction)onSubmitButtonPressed:(UIButton*)sender {
    [_activity_indicator_view startAnimating];
    [_delegate codeEnterViewController:self didSubmitedCode:_code_field.text completionHandler:^(BOOL errored) {
        [self->_activity_indicator_view stopAnimating];
    }];
}

@end
