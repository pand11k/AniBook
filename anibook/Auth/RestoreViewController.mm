//
//  RestoreViewController.m
//  anibook
//
//  Created by Toilettrauma on 22.08.2024.
//

#import <Foundation/Foundation.h>
#import "RestoreViewController.h"
#import "TextErrorField.h"
#import "AppColor.h"
#import "CodeEnterViewController.h"
#import "LibanixartApi.h"
#import "StringCvt.h"
#import "AuthPerformer.h"
#import "AniUIShared.h"

@interface RestoreViewController () <CodeEnterViewControllerDelegate> {
    anixart::ApiRestorePending::UPtr _pending_restore;
}
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, retain) TextErrorField* login_view;
@property(nonatomic, retain) UITextField* login_field;
@property(nonatomic, retain) TextErrorField* password_view;
@property(nonatomic, retain) UITextField* password_field;
@property(nonatomic, retain) TextErrorField* password_re_view;
@property(nonatomic, retain) UITextField* password_re_field;
@property(nonatomic, retain) UIButton* restore_button;
@property(nonatomic, retain) UIActivityIndicatorView* activity_indicator_view;
@property(nonatomic, retain) UIScrollView* scroll_view;
@property(nonatomic, retain) UIStackView* content_stack;
@end

@implementation RestoreViewController

-(instancetype)init {
    self = [super init];
    
    _api_proxy = [LibanixartApi sharedInstance];
    
    return self;
}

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
    title.text = NSLocalizedString(@"app.auth.restore.title", @"");
    title.font = [UIFont systemFontOfSize:27 weight:UIFontWeightBold];
    title.textColor = AniTextColor();
    title.textAlignment = NSTextAlignmentCenter;
    UILabel* subtitle = [UILabel new];
    subtitle.text = NSLocalizedString(@"app.auth.restore.subtitle", @"");
    subtitle.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    subtitle.textColor = AniSecondaryTextColor();
    subtitle.textAlignment = NSTextAlignmentCenter;
    subtitle.numberOfLines = 0;

    _login_view = [TextErrorField new];
    _login_field = _login_view.field;
    _login_field.keyboardType = UIKeyboardTypeDefault;
    _login_field.placeholder = NSLocalizedString(@"app.auth.username", @"");
    _login_field.autocorrectionType = UITextAutocorrectionTypeNo;
    _login_field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    _login_field.returnKeyType = UIReturnKeyNext;
    _login_field.clearButtonMode = UITextFieldViewModeWhileEditing;
    AniStyleInputField(_login_field, @"person");
    _login_field.delegate = self;

    _password_view = [TextErrorField new];
    _password_field = _password_view.field;
    _password_field.placeholder = NSLocalizedString(@"app.auth.password", @"");
    _password_field.autocorrectionType = UITextAutocorrectionTypeNo;
    _password_field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    _password_field.returnKeyType = UIReturnKeyNext;
    _password_field.clearButtonMode = UITextFieldViewModeWhileEditing;
    _password_field.secureTextEntry = YES;
    AniStyleInputField(_password_field, @"lock");
    _password_field.delegate = self;

    _password_re_view = [TextErrorField new];
    _password_re_field = _password_re_view.field;
    _password_re_field.placeholder = NSLocalizedString(@"app.auth.password_re", @"");
    _password_re_field.autocorrectionType = UITextAutocorrectionTypeNo;
    _password_re_field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    _password_re_field.returnKeyType = UIReturnKeyDone;
    _password_re_field.clearButtonMode = UITextFieldViewModeWhileEditing;
    _password_re_field.secureTextEntry = YES;
    AniStyleInputField(_password_re_field, @"lock.rotation");
    _password_re_field.delegate = self;

    _restore_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_restore_button setTitle:NSLocalizedString(@"app.restore.confirm", @"") forState:UIControlStateNormal];
    AniStylePrimaryButton(_restore_button);
    [_restore_button addTarget:self action:@selector(restoreButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [_restore_button.heightAnchor constraintEqualToConstant:56].active = YES;

    _activity_indicator_view = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    _activity_indicator_view.color = UIColor.whiteColor;
    _activity_indicator_view.hidesWhenStopped = YES;
    [_restore_button addSubview:_activity_indicator_view];
    _activity_indicator_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_activity_indicator_view.centerYAnchor constraintEqualToAnchor:_restore_button.centerYAnchor],
        [_activity_indicator_view.leadingAnchor constraintEqualToAnchor:_restore_button.leadingAnchor constant:18]
    ]];

    for (UIView* field in @[_login_view, _password_view, _password_re_view]) {
        [field.heightAnchor constraintEqualToConstant:76].active = YES;
        [_content_stack addArrangedSubview:field];
    }
    [_content_stack insertArrangedSubview:logo_wrapper atIndex:0];
    [_content_stack insertArrangedSubview:title atIndex:1];
    [_content_stack insertArrangedSubview:subtitle atIndex:2];
    [_content_stack addArrangedSubview:_restore_button];
    [_content_stack setCustomSpacing:18 afterView:logo_wrapper];
    [_content_stack setCustomSpacing:6 afterView:title];
    [_content_stack setCustomSpacing:20 afterView:subtitle];
    [_content_stack setCustomSpacing:16 afterView:_password_re_view];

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
}

-(void)setupLayout {
    self.view.backgroundColor = [AppColorProvider backgroundColor];
}

-(BOOL)checkFieldAndShowError:(UITextField*)text_field {
    // check for empty
    if ([text_field.text length] == 0) {
        if (text_field == _login_field) {
            [_login_view showError:NSLocalizedString(@"app.auth.username.error.empty", "")];
        }
        else if (text_field == _password_field) {
            [_password_view showError:NSLocalizedString(@"app.auth.password.error.empty", "")];
        }
        else if (text_field == _password_re_field) {
            [_password_re_view showError:NSLocalizedString(@"app.auth.password.error.empty", "")];
        }
        return NO;
    }
    // check for not equal
    else if (text_field == _password_re_field) {
        if (![_password_field.text isEqualToString:_password_re_field.text]) {
            [_password_re_view showError:NSLocalizedString(@"app.auth.password.error.not_equal", "")];
            return NO;
        }
    }
    
    return YES;
}

-(void)textFieldDidBeginEditing:(UITextField *)text_field {
    if (text_field == _login_field) {
        [_login_view clearError];
    }
    else if (text_field == _password_field) {
        [_password_view clearError];
    }
    else if (text_field == _password_re_field) {
        [_password_re_view clearError];
    }
}

-(void)textFieldDidEndEditing:(UITextField *)text_field reason:(UITextFieldDidEndEditingReason)reason {
    [self checkFieldAndShowError:text_field];
}

-(BOOL)textFieldShouldReturn:(UITextField *)text_field {
    [text_field resignFirstResponder];
    return NO;
}

-(IBAction)restoreButtonTapped:(id)sender {
    if (![self checkFieldAndShowError:_login_field] ||
        ![self checkFieldAndShowError:_password_field] ||
        ![self checkFieldAndShowError:_password_re_field]) {
        return;
    }
    using anixart::codes::auth::RestoreCode;
    
    std::string login = TO_STDSTRING(_login_field.text);
    std::string password = TO_STDSTRING(_password_field.text);
    
    __block RestoreCode error_code = RestoreCode::Success;
    
    [_activity_indicator_view startAnimating];
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        try {
            self->_pending_restore = api->auth().restore(login, password);
        } catch (const anixart::RestoreError& e) {
            error_code = e.code;
            return YES;
        }
        return NO;
    } completion:^(BOOL errored) {
        [self->_activity_indicator_view stopAnimating];
        if (!errored || error_code == RestoreCode::CodeAlreadySent) {
            CodeEnterViewController* view_controller = [CodeEnterViewController new];
            view_controller.delegate = self;
            if (error_code == RestoreCode::CodeAlreadySent) {
                [view_controller showCodeError:NSLocalizedString(@"app.auth.error.code_already_sent", "")];
            }
            [self.navigationController pushViewController:view_controller animated:YES];
            return;
        }
        
        if (error_code == RestoreCode::ProfileNotFound) {
            [self->_login_view showError:NSLocalizedString(@"app.auth.username.error.not_found", "")];
            return;
        }
        
        NSString* error_msg = nil;
        switch (error_code) {
            case RestoreCode::CodeCannotSend:
                error_msg = NSLocalizedString(@"app.auth.error.cannot_send_code", "");
                break;
            default:
                error_msg = NSLocalizedString(@"app.auth.error.unknown", "");
                break;
        }
        
        UIAlertController* alert_controller = [UIAlertController alertControllerWithTitle:error_msg message:@"" preferredStyle:UIAlertControllerStyleAlert];
        [alert_controller addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"app.auth.action_ok", "") style:UIAlertActionStyleCancel handler:^(UIAlertAction* action) {
            
        }]];
        [self presentViewController:alert_controller animated:YES completion:nil];
    }];
}

-(void)didResendForCodeEnterViewController:(CodeEnterViewController*)view_contoroller completionHandler:(void(^)(BOOL errored))completion_handler{
    using anixart::codes::auth::RestoreResendCode;
    
    __block RestoreResendCode error_code = RestoreResendCode::Success;
    
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        try {
            self->_pending_restore->resend();
        } catch (const anixart::RestoreResendError& e) {
            error_code = e.code;
            return YES;
        }
        return NO;
    } completion:^(BOOL errored) {
        completion_handler(errored);
        if (!errored) {
            return;
        }
        
        NSString* error_msg = nil;
        switch (error_code) {
            case RestoreResendCode::CodeCannotSend:
                error_msg = NSLocalizedString(@"app.auth.error.cannot_send_code", "");
                break;
            default:
                error_msg = NSLocalizedString(@"app.auth.error.unknown", "");
                break;
        }
        
        [view_contoroller showCodeError:error_msg];
    }];
}

-(void)codeEnterViewController:(CodeEnterViewController*)view_contoroller didSubmitedCode:(NSString*)code completionHandler:(void(^)(BOOL errored))completion_handler{
    using anixart::codes::auth::RestoreVerifyCode;
    
    std::string restore_code = TO_STDSTRING(code);
    __block anixart::Profile::Ptr profile;
    __block anixart::ProfileToken profile_token;
    __block RestoreVerifyCode error_code = RestoreVerifyCode::Success;
    
    [_api_proxy asyncCall:^BOOL(anixart::Api* api) {
        try {
            auto result = self->_pending_restore->verify(restore_code);
            profile = std::move(result.first);
            profile_token = std::move(result.second);
        } catch (const anixart::RestoreVerifyError& e) {
            error_code = e.code;
            return YES;
        }
        return NO;
    } completion:^(BOOL errored) {
        completion_handler(errored);
        if (!errored) {
            [AuthPerformer performAuthWithProfile:std::move(profile) profileToken:std::move(profile_token)];
            return;
        }
        
        NSString* error_msg = nil;
        switch (error_code) {
            case RestoreVerifyCode::CodeExpired:
                error_msg = NSLocalizedString(@"app.auth.error.code_expired", "");
                break;
            case RestoreVerifyCode::CodeInvalid:
                error_msg = NSLocalizedString(@"app.auth.error.code_invalid", "");
                break;
            default:
                error_msg = NSLocalizedString(@"app.auth.error.unknown", "");
                break;
        }
        
        UIAlertController* alert_controller = [UIAlertController alertControllerWithTitle:error_msg message:@"" preferredStyle:UIAlertControllerStyleAlert];
        [alert_controller addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"app.auth.action_ok", "") style:UIAlertActionStyleCancel handler:^(UIAlertAction* action) {
            
        }]];
        [self presentViewController:alert_controller animated:YES completion:nil];
    }];
}

@end


