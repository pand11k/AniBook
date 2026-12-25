//
//  AuthViewController.mm
//  anibook
//
//  Created by Toilettrauma on 16.08.2024.
//

#import "AuthViewController.h"
#import "AppColor.h"
#import "TextErrorField.h"
#import "LibanixartApi.h"
#import "AppDataController.h"
#import "StringCvt.h"
#import "RestoreViewController.h"
#import "SignUpViewController.h"
#import "MainWindow.h"
#import "MainTabBarController.h"
#import "AniUIShared.h"

@interface AuthViewController ()
@property(nonatomic, retain) LibanixartApi* api_proxy;
@property(nonatomic, retain) AppDataController* data_controller;
@property(nonatomic, retain) UIScrollView* scroll_view;
@property(nonatomic, retain) UIStackView* content_stack;
@property(nonatomic, retain) TextErrorField* login_view;
@property(nonatomic, retain) UITextField* login_field;
@property(nonatomic, retain) TextErrorField* password_view;
@property(nonatomic, retain) UITextField* password_field;
@property(nonatomic, retain) UIButton* eye_button;
@property(nonatomic, retain) UIButton* login_button;
@property(nonatomic, retain) UIActivityIndicatorView* login_indicator;
@property(nonatomic, retain) UIButton* forgot_button;
@property(nonatomic, retain) UIButton* signup_button;
@property(nonatomic) BOOL password_visible;
@end

@implementation AuthViewController

-(instancetype)init {
    self = [super init];
    _api_proxy = [LibanixartApi sharedInstance];
    _data_controller = [AppDataController sharedInstance];
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    _screen_width = UIScreen.mainScreen.bounds.size.width;
    _screen_height = UIScreen.mainScreen.bounds.size.height;
    [self setup];
    [self setupLayout];
}
-(void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.navigationController.viewControllers.firstObject == self) {
        [self.navigationController setNavigationBarHidden:YES animated:NO];
    }
}
-(void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.navigationController.viewControllers.firstObject == self) {
        [self.navigationController setNavigationBarHidden:NO animated:NO];
    }
}

-(UIView*)makeLeftIconViewWithSymbol:(NSString*)symbol {
    UIView* container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 46, 54)];
    UIImageView* image_view = [[UIImageView alloc] initWithFrame:CGRectMake(15, 17, 20, 20)];
    image_view.image = AniSymbol(symbol, 17, UIImageSymbolWeightMedium);
    image_view.tintColor = AniSecondaryTextColor();
    image_view.contentMode = UIViewContentModeScaleAspectFit;
    [container addSubview:image_view];
    return container;
}

-(void)setup {
    _scroll_view = [UIScrollView new];
    _scroll_view.showsVerticalScrollIndicator = NO;
    _scroll_view.alwaysBounceVertical = YES;
    _scroll_view.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.view addSubview:_scroll_view];

    _content_stack = [UIStackView new];
    _content_stack.axis = UILayoutConstraintAxisVertical;
    _content_stack.alignment = UIStackViewAlignmentFill;
    _content_stack.spacing = 0;
    [_scroll_view addSubview:_content_stack];

    // Logo
    UIView* logo_wrapper = [UIView new];
    UIImageView* logo_view = [UIImageView new];
    logo_view.image = [UIImage imageNamed:@"LogoAnibook"];
    logo_view.contentMode = UIViewContentModeScaleAspectFit;
    logo_view.layer.cornerRadius = 24;
    logo_view.clipsToBounds = YES;
    [logo_wrapper addSubview:logo_view];
    logo_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [logo_wrapper.heightAnchor constraintEqualToConstant:100],
        [logo_view.centerXAnchor constraintEqualToAnchor:logo_wrapper.centerXAnchor],
        [logo_view.centerYAnchor constraintEqualToAnchor:logo_wrapper.centerYAnchor],
        [logo_view.widthAnchor constraintEqualToConstant:92],
        [logo_view.heightAnchor constraintEqualToConstant:92]
    ]];

    UILabel* title_label = [UILabel new];
    title_label.text = NSLocalizedString(@"app.auth.welcome_title", "");
    title_label.font = [UIFont systemFontOfSize:26 weight:UIFontWeightBold];
    title_label.textColor = AniTextColor();
    title_label.textAlignment = NSTextAlignmentCenter;

    UILabel* subtitle_label = [UILabel new];
    subtitle_label.text = NSLocalizedString(@"app.auth.welcome_subtitle", "");
    subtitle_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    subtitle_label.textColor = AniSecondaryTextColor();
    subtitle_label.textAlignment = NSTextAlignmentCenter;

    // Login field
    _login_view = [TextErrorField new];
    _login_field = _login_view.field;
    _login_field.keyboardType = UIKeyboardTypeEmailAddress;
    _login_field.placeholder = NSLocalizedString(@"app.auth.username_or_email", "");
    _login_field.autocorrectionType = UITextAutocorrectionTypeNo;
    _login_field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    _login_field.returnKeyType = UIReturnKeyNext;
    _login_field.clearButtonMode = UITextFieldViewModeWhileEditing;
    _login_field.textAlignment = NSTextAlignmentLeft;
    _login_field.borderStyle = UITextBorderStyleNone;
    _login_field.leftView = [self makeLeftIconViewWithSymbol:@"envelope"];
    _login_field.leftViewMode = UITextFieldViewModeAlways;
    [_login_field setDelegate:self];
    [_login_view.heightAnchor constraintEqualToConstant:78].active = YES;

    // Password field
    _password_view = [TextErrorField new];
    _password_field = _password_view.field;
    _password_field.keyboardType = UIKeyboardTypeDefault;
    _password_field.placeholder = NSLocalizedString(@"app.auth.password", "");
    _password_field.autocorrectionType = UITextAutocorrectionTypeNo;
    _password_field.autocapitalizationType = UITextAutocapitalizationTypeNone;
    _password_field.returnKeyType = UIReturnKeyDone;
    _password_field.clearButtonMode = UITextFieldViewModeNever;
    _password_field.textAlignment = NSTextAlignmentLeft;
    _password_field.borderStyle = UITextBorderStyleNone;
    _password_field.leftView = [self makeLeftIconViewWithSymbol:@"lock"];
    _password_field.leftViewMode = UITextFieldViewModeAlways;
    [_password_field setSecureTextEntry:YES];
    _eye_button = [UIButton buttonWithType:UIButtonTypeCustom];
    _eye_button.frame = CGRectMake(0, 0, 48, 54);
    [_eye_button setImage:AniSymbol(@"eye", 17, UIImageSymbolWeightMedium) forState:UIControlStateNormal];
    _eye_button.tintColor = AniSecondaryTextColor();
    [_eye_button addTarget:self action:@selector(togglePasswordVisibility) forControlEvents:UIControlEventTouchUpInside];
    _password_field.rightView = _eye_button;
    _password_field.rightViewMode = UITextFieldViewModeAlways;
    [_password_field setDelegate:self];
    [_password_view.heightAnchor constraintEqualToConstant:78].active = YES;

    // Forgot row
    UIView* forgot_container = [UIView new];
    UILabel* forgot_label = [UILabel new];
    forgot_label.text = NSLocalizedString(@"app.auth.forgot_password", "");
    forgot_label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
    forgot_label.textColor = AniSecondaryTextColor();
    _forgot_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_forgot_button setTitle:NSLocalizedString(@"app.auth.restore", "") forState:UIControlStateNormal];
    [_forgot_button setTitleColor:AniCoralColor() forState:UIControlStateNormal];
    _forgot_button.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    [_forgot_button addTarget:self action:@selector(forgotButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [forgot_container addSubview:forgot_label];
    [forgot_container addSubview:_forgot_button];
    forgot_label.translatesAutoresizingMaskIntoConstraints = NO;
    _forgot_button.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [forgot_container.heightAnchor constraintEqualToConstant:40],
        [forgot_label.leadingAnchor constraintEqualToAnchor:forgot_container.leadingAnchor constant:4],
        [forgot_label.centerYAnchor constraintEqualToAnchor:forgot_container.centerYAnchor],
        [_forgot_button.trailingAnchor constraintEqualToAnchor:forgot_container.trailingAnchor constant:-4],
        [_forgot_button.centerYAnchor constraintEqualToAnchor:forgot_container.centerYAnchor]
    ]];

    // Login button
    _login_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_login_button setTitle:NSLocalizedString(@"app.auth.login.confirm", "") forState:UIControlStateNormal];
    [_login_button setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    _login_button.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    _login_button.layer.cornerRadius = 16;
    [_login_button addTarget:self action:@selector(loginButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [_login_button.heightAnchor constraintEqualToConstant:54].active = YES;

    _login_indicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleMedium];
    _login_indicator.color = [UIColor whiteColor];
    _login_indicator.hidesWhenStopped = YES;
    [_login_button addSubview:_login_indicator];
    _login_indicator.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_login_indicator.centerYAnchor constraintEqualToAnchor:_login_button.centerYAnchor],
        [_login_indicator.leadingAnchor constraintEqualToAnchor:_login_button.leadingAnchor constant:20]
    ]];

    // Sign up row
    UIView* signup_container = [UIView new];
    UILabel* no_profile_label = [UILabel new];
    no_profile_label.text = NSLocalizedString(@"app.auth.no_profile", "");
    no_profile_label.font = [UIFont systemFontOfSize:14 weight:UIFontWeightRegular];
    no_profile_label.textColor = AniSecondaryTextColor();
    _signup_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_signup_button setTitle:NSLocalizedString(@"app.auth.register", "") forState:UIControlStateNormal];
    [_signup_button setTitleColor:AniCoralColor() forState:UIControlStateNormal];
    _signup_button.titleLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
    [_signup_button addTarget:self action:@selector(signUpButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    UIStackView* signup_stack = [[UIStackView alloc] initWithArrangedSubviews:@[no_profile_label, _signup_button]];
    signup_stack.axis = UILayoutConstraintAxisHorizontal;
    signup_stack.spacing = 6;
    signup_stack.alignment = UIStackViewAlignmentCenter;
    [signup_container addSubview:signup_stack];
    signup_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [signup_container.heightAnchor constraintEqualToConstant:40],
        [signup_stack.centerXAnchor constraintEqualToAnchor:signup_container.centerXAnchor],
        [signup_stack.centerYAnchor constraintEqualToAnchor:signup_container.centerYAnchor]
    ]];

    for (UIView* view in @[logo_wrapper, title_label, subtitle_label, _login_view, _password_view, forgot_container, _login_button, signup_container]) {
        [_content_stack addArrangedSubview:view];
    }
    [_content_stack setCustomSpacing:22 afterView:logo_wrapper];
    [_content_stack setCustomSpacing:8 afterView:title_label];
    [_content_stack setCustomSpacing:26 afterView:subtitle_label];
    [_content_stack setCustomSpacing:0 afterView:_login_view];
    [_content_stack setCustomSpacing:0 afterView:_password_view];
    [_content_stack setCustomSpacing:22 afterView:forgot_container];
    [_content_stack setCustomSpacing:14 afterView:_login_button];
}

-(void)setupLayout {
    self.view.backgroundColor = [AppColorProvider backgroundColor];

    _scroll_view.translatesAutoresizingMaskIntoConstraints = NO;
    _content_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_scroll_view.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [_scroll_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_scroll_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_scroll_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],

        [_content_stack.topAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.topAnchor constant:36],
        [_content_stack.leadingAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.leadingAnchor constant:24],
        [_content_stack.trailingAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.trailingAnchor constant:-24],
        [_content_stack.bottomAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.bottomAnchor constant:-36],
        [_scroll_view.contentLayoutGuide.widthAnchor constraintEqualToAnchor:_scroll_view.frameLayoutGuide.widthAnchor]
    ]];

    for (UITextField* field in @[_login_field, _password_field]) {
        field.textColor = AniTextColor();
        field.tintColor = AniCoralColor();
        field.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
        field.backgroundColor = AniSurfaceColor();
        field.layer.cornerRadius = 15;
        field.layer.borderWidth = 1.5;
        field.layer.borderColor = [UIColor clearColor].CGColor;
        field.attributedPlaceholder = [[NSAttributedString alloc] initWithString:field.placeholder ?: @"" attributes:@{
            NSForegroundColorAttributeName: AniSecondaryTextColor()
        }];
    }
    _login_button.backgroundColor = AniCoralColor();
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    // round field backgrounds are handled by layer.cornerRadius; ensure height clipping is rounded
}

-(void)togglePasswordVisibility {
    _password_visible = !_password_visible;
    _password_field.secureTextEntry = !_password_visible;
    [_eye_button setImage:AniSymbol(_password_visible ? @"eye.slash" : @"eye", 17, UIImageSymbolWeightMedium) forState:UIControlStateNormal];
}

-(IBAction)loginButtonTapped:(id)sender {
    if (![self checkAllFieldsIsCorrect]) {
        return;
    }
    [_login_field resignFirstResponder];
    [_password_field resignFirstResponder];
    [_login_indicator startAnimating];

    std::string login = TO_STDSTRING(_login_field.text);
    std::string password = TO_STDSTRING(_password_field.text);
    __block BOOL errored = NO;
    __block anixart::codes::auth::SignInCode error_code;
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        try {
            auto [profile, token] = api->auth().sign_in(login, password);
            [self->_data_controller setToken:TO_NSSTRING(token.token)];
            [self->_data_controller setMyProfileID:profile->id];
            self->_api_proxy.api->set_token(token.token);
        }
        catch (anixart::SignInError& e) {
            errored = YES;
            error_code = e.code;
        }
        return YES;
    } withUICompletion:^{
        [self->_login_indicator stopAnimating];
        if (errored) {
            if (error_code == anixart::codes::auth::SignInCode::InvalidLogin) {
                [self->_login_view showError:NSLocalizedString(@"app.auth.error.invalid_username_or_email", "")];
            }
            else if (error_code == anixart::codes::auth::SignInCode::InvalidPassword) {
                [self->_password_view showError:NSLocalizedString(@"app.auth.error.invalid_password", "")];
            }
        } else {
            [self setRootViewControllerToMain];
        }
    }];
}
-(IBAction)forgotButtonTapped:(id)sender {
    [self.navigationController pushViewController:[RestoreViewController new] animated:YES];
}
-(IBAction)signUpButtonTapped:(id)sender {
    [self.navigationController pushViewController:[SignUpViewController new] animated:YES];
}

-(void)textFieldDidBeginEditing:(UITextField *)text_field {
    if (text_field == _login_field) {
        [_login_view clearError];
    }
    else if (text_field == _password_field) {
        [_password_view clearError];
    }
}

-(void)textFieldDidEndEditing:(UITextField *)text_field reason:(UITextFieldDidEndEditingReason)reason {
    [self checkAllFieldsIsCorrect];
}

-(BOOL)textFieldShouldReturn:(UITextField *)text_field {
    if (text_field == _login_field) {
        [_password_field becomeFirstResponder];
    } else {
        [text_field resignFirstResponder];
    }
    return NO;
}

-(void)setRootViewControllerToMain {
    MainWindow* main_window = (MainWindow*)[[[UIApplication sharedApplication] delegate] window];
    [main_window setRootViewController:[MainTabBarController new]];
}

-(BOOL)checkAllFieldsIsCorrect {
    BOOL is_all_corrent = YES;
    if ([_login_field.text length] == 0) {
        [_login_view showError:NSLocalizedString(@"app.auth.username.error.empty", "")];
        is_all_corrent = NO;
    }
    if ([_password_field.text length] == 0) {
        [_password_view showError:NSLocalizedString(@"app.auth.password.error.empty", "")];
        is_all_corrent = NO;
    }
    return is_all_corrent;
}

@end
