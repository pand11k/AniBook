//
//  AniUIShared.mm
//  anibook
//
//  Shared Anixart-style UI components.
//

#import "AniUIShared.h"
#import "AppColor.h"
#import "StringCvt.h"
#import "SharedRunningData.h"
#import "ReleaseViewController.h"
#import "ProfileListsView.h"

UIColor* AniCoralColor(void) {
    return [UIColor colorWithRed:0xf0/255.0 green:0x4e/255.0 blue:0x5c/255.0 alpha:1.0];
}
UIColor* AniPillColor(void) {
    return [UIColor colorWithDynamicProvider:^UIColor*(UITraitCollection* trait_collection) {
        return trait_collection.userInterfaceStyle == UIUserInterfaceStyleDark ?
            [UIColor colorWithRed:0x3a/255.0 green:0x27/255.0 blue:0x2c/255.0 alpha:1.0] :
            [UIColor colorWithRed:0xfb/255.0 green:0xdd/255.0 blue:0xe2/255.0 alpha:1.0];
    }];
}
UIColor* AniSurfaceColor(void) {
    return [UIColor colorWithDynamicProvider:^UIColor*(UITraitCollection* trait_collection) {
        return trait_collection.userInterfaceStyle == UIUserInterfaceStyleDark ?
            [UIColor colorWithRed:0x24/255.0 green:0x1c/255.0 blue:0x1c/255.0 alpha:1.0] :
            [UIColor whiteColor];
    }];
}
UIColor* AniCardColor(void) {
    return [UIColor colorWithDynamicProvider:^UIColor*(UITraitCollection* trait_collection) {
        return trait_collection.userInterfaceStyle == UIUserInterfaceStyleDark ?
            [UIColor colorWithRed:0x24/255.0 green:0x1c/255.0 blue:0x1c/255.0 alpha:1.0] :
            [UIColor whiteColor];
    }];
}
UIColor* AniTextColor(void) {
    return [AppColorProvider textColor];
}
UIColor* AniSecondaryTextColor(void) {
    return [AppColorProvider textSecondaryColor];
}
void AniApplyHeaderGradient(CAGradientLayer* layer, UITraitCollection* trait_collection) {
    if (!layer) return;
    BOOL dark = trait_collection.userInterfaceStyle != UIUserInterfaceStyleLight;
    if (dark) {
        layer.colors = @[
            (id)[UIColor colorWithRed:0x36/255.0 green:0x2a/255.0 blue:0x48/255.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0x3a/255.0 green:0x27/255.0 blue:0x38/255.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0x45/255.0 green:0x24/255.0 blue:0x2b/255.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0x1a/255.0 green:0x15/255.0 blue:0x15/255.0 alpha:1.0].CGColor
        ];
    } else {
        layer.colors = @[
            (id)[UIColor colorWithRed:0xe5/255.0 green:0xdc/255.0 blue:0xf8/255.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0xf4/255.0 green:0xdc/255.0 blue:0xe9/255.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0xf8/255.0 green:0xd9/255.0 blue:0xdd/255.0 alpha:1.0].CGColor,
            (id)[UIColor colorWithRed:0xf2/255.0 green:0xf2/255.0 blue:0xf5/255.0 alpha:1.0].CGColor
        ];
    }
    layer.locations = @[@0.0, @0.4, @0.8, @1.0];
    layer.startPoint = CGPointMake(0, 0);
    layer.endPoint = CGPointMake(0.85, 1.0);
}

UIImage* AniSymbol(NSString* name, CGFloat size, UIImageSymbolWeight weight) {
    UIImageSymbolConfiguration* configuration = [UIImageSymbolConfiguration configurationWithPointSize:size weight:weight];
    UIImage* image = [UIImage systemImageNamed:name withConfiguration:configuration];
    if (!image) {
        image = [UIImage systemImageNamed:@"circle.fill" withConfiguration:configuration];
    }
    return image;
}

void AniStyleInputField(UITextField* field, NSString* symbol) {
    if (!field) return;
    field.textAlignment = NSTextAlignmentLeft;
    field.borderStyle = UITextBorderStyleNone;
    field.textColor = AniTextColor();
    field.tintColor = AniCoralColor();
    field.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    field.backgroundColor = AniSurfaceColor();
    field.layer.cornerRadius = 15;
    field.layer.borderWidth = 1;
    field.layer.borderColor = [UIColor clearColor].CGColor;
    field.clipsToBounds = YES;
    field.attributedPlaceholder = [[NSAttributedString alloc] initWithString:field.placeholder ?: @"" attributes:@{
        NSForegroundColorAttributeName: AniSecondaryTextColor()
    }];
    if (symbol.length > 0) {
        UIView* container = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 48, 54)];
        UIImageView* icon = [[UIImageView alloc] initWithImage:AniSymbol(symbol, 17, UIImageSymbolWeightMedium)];
        icon.tintColor = AniSecondaryTextColor();
        icon.contentMode = UIViewContentModeScaleAspectFit;
        icon.frame = CGRectMake(15, 17, 20, 20);
        [container addSubview:icon];
        field.leftView = container;
        field.leftViewMode = UITextFieldViewModeAlways;
    }
}

void AniStylePrimaryButton(UIButton* button) {
    if (!button) return;
    button.backgroundColor = AniCoralColor();
    button.layer.cornerRadius = 16;
    button.clipsToBounds = YES;
    button.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightSemibold];
    [button setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    [button setTitleColor:[[UIColor whiteColor] colorWithAlphaComponent:0.65] forState:UIControlStateDisabled];
}

static NSString* AniNormalizeVoiceName(NSString* name) {
    if (![name isKindOfClass:NSString.class]) return @"";
    NSArray<NSString*>* parts = [[name lowercaseString] componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSMutableArray<NSString*>* words = [NSMutableArray array];
    for (NSString* part in parts) {
        if (part.length > 0) [words addObject:part];
    }
    return [words componentsJoinedByString:@" "];
}

UIImage* AniVoiceoverLogo(NSString* name) {
    static NSDictionary<NSString*, NSString*>* logo_map = nil;
    static dispatch_once_t once_token;
    dispatch_once(&once_token, ^{
        logo_map = @{
        @"ailiberty": @"vo_b842824f_bb6f_48",
        @"amazing dubbing": @"vo_amazing_dubbing",
        @"ancord": @"vo_ancord",
        @"ancord многоголосый": @"vo_ancord",
        @"anibaza": @"vo_anibaza",
        @"aniboom": @"vo_aniboom",
        @"anicosmic": @"vo_anicosmic",
        @"anidub": @"vo_anidub",
        @"anidub online": @"vo_anidub_online",
        @"aniflames": @"vo_aniflames",
        @"anihope": @"vo_d88f5499_cab3_40",
        @"anijoy": @"vo_anijoy",
        @"anileague": @"vo_anileague",
        @"aniliberty": @"vo_aniliberty",
        @"anilibria": @"vo_anilibria",
        @"anilibria 18+": @"vo_anilibria",
        @"anilibria old": @"vo_anilibria",
        @"animaunt": @"vo_animaunt",
        @"animevost": @"vo_animevost",
        @"animy": @"vo_animy",
        @"aniplague": @"vo_aniplague",
        @"anirimplee": @"vo_325bbbea_5a78_49",
        @"anirise": @"vo_anirise",
        @"anistar": @"vo_anistar",
        @"anistar многоголосый": @"vo_anistar",
        @"anitime voice": @"vo_b7ec5263_268c_4f",
        @"anything group": @"vo_anything_group",
        @"bebradub": @"vo_eca3af24_d8f2_42",
        @"bizarre dubbing": @"vo_099df663_b1cf_4c",
        @"dobrovoice": @"vo_b2038159_b30f_4c",
        @"dream cast": @"vo_dream_cast",
        @"dreamyvoice": @"vo_dreamyvoice",
        @"dubclub": @"vo_dubclub",
        @"flowers media": @"vo_4f8c8b81_2313_4c",
        @"freedubstudio": @"vo_freedubstudio",
        @"frittyxt": @"vo_e6a6e1ab_0dc3_4f",
        @"fronda": @"vo_fronda",
        @"fumodub": @"vo_fumodub",
        @"g-dub": @"vo_b9c59be3_c00d_4e",
        @"hon-kon studio": @"vo_5abb493e_3f59_4f",
        @"horizon": @"vo_horizon",
        @"inkwell studio": @"vo_inkwell_studio",
        @"irilia": @"vo_irilia",
        @"j&n union": @"vo_jn_union",
        @"jam club": @"vo_jam_club",
        @"kaiju sound": @"vo_kaiju_sound",
        @"kazoku project": @"vo_kazoku_project",
        @"kitsune studio": @"vo_kitsune_studio",
        @"koekak": @"vo_koekak",
        @"le-production": @"vo_le_production",
        @"lightfamily": @"vo_lightfamily",
        @"lostlife studio | субтитры": @"vo_lostlife_studio",
        @"lunar-vox": @"vo_1d4c6b65_c020_4e",
        @"moonwalkers": @"vo_moonwalkers",
        @"new horizons studio": @"vo_new_horizons_studio",
        @"nineteg studio": @"vo_4ab0ca10_54b3_49",
        @"onwave": @"vo_onwave",
        @"pantsuvoice": @"vo_e4bb3949_d5d4_40",
        @"red head sound": @"vo_4f956e5a_fbfd_46",
        @"renascendi voice": @"vo_32cc82fc_a296_4a",
        @"shiza project": @"vo_shiza_project",
        @"silver aniage": @"vo_silveraniage",
        @"sora project": @"vo_43ad7436_6eda_49",
        @"sovetromantica": @"vo_sovetromantica",
        @"studii net": @"vo_684e751b_01a2_4e",
        @"studio band": @"vo_studio_band",
        @"sundub": @"vo_1ea9a605_56d4_4f",
        @"taptapdub": @"vo_95dcf160_e1e0_4d",
        @"tvshows": @"vo_tvshows",
        @"vf-studio": @"vo_vf_studio",
        @"voiceland": @"vo_voiceland",
        @"voiceland | субтитры": @"vo_voiceland",
        @"youkai studio": @"vo_431df4ce_b3c7_4d",
        @"youmiteru": @"vo_youmiteru",
        @"zxcdub": @"vo_c24dab1f_2413_48",
        @"дубляжная": @"vo_dublyajnaya",
        @"заговорщики": @"vo_4a16cd6e_fdb8_48",
        @"закадровый отдел": @"vo_7dd97cfd_55e4_4e",
        @"инь ян войс": @"vo_yinyangvoice",
        @"кладбище топовых релизов": @"vo_graveyard_of_top_releases",
        @"комната диди": @"vo_komnatadidi",
        @"оканэ": @"vo_okane",
        @"пва шоу": @"vo_pvashow",
        @"пол второго ночи": @"vo_dae5e086_5982_41",
        @"студийный огурчик": @"vo_ca8c3a45_654d_4e",
        @"субтитры | aniboom": @"vo_aniboom",
        @"субтитры | anijoy": @"vo_anijoy",
        @"субтитры | anilibria": @"vo_anilibria",
        @"субтитры | animy": @"vo_animy",
        @"субтитры | anirise": @"vo_anirise",
        @"субтитры | kazoku project": @"vo_kazoku_project",
        @"субтитры | sovetromantica": @"vo_sovetromantica",
        @"субтитры | манипулятор": @"vo_d9954b09_c604_4f",
        @"творческая студия мир": @"vo_studio_mir",
        @"ушастая озвучка": @"vo_eareddub",
        };
    });
    NSString* key = AniNormalizeVoiceName(name);
    if (key.length == 0) return nil;
    NSString* slug = logo_map[key];
    if (!slug) {
        NSArray<NSString*>* variants = @[
            [[key componentsSeparatedByString:@"|"] firstObject],
            [[key componentsSeparatedByString:@"("] firstObject],
        ];
        for (NSString* variant in variants) {
            NSString* candidate = AniNormalizeVoiceName(variant);
            if (logo_map[candidate]) {
                slug = logo_map[candidate];
                break;
            }
        }
    }
    if (!slug) {
        NSArray<NSString*>* suffixes = @[@" 18+", @" old", @" junior", @" многоголосый", @" одноголосый", @" двухголосый"];
        for (NSString* suffix in suffixes) {
            if ([key hasSuffix:suffix]) {
                NSString* candidate = AniNormalizeVoiceName([key substringToIndex:key.length - suffix.length]);
                if (logo_map[candidate]) {
                    slug = logo_map[candidate];
                    break;
                }
            }
        }
    }
    if (!slug) return nil;
    return [UIImage imageNamed:slug];
}

@interface AniVoiceoverLogoView ()
@property(nonatomic, retain) UIImageView* image_view;
@property(nonatomic, retain) UIImageView* fallback_view;
@property(nonatomic) CGFloat fallback_point_size;
@end

@implementation AniVoiceoverLogoView

-(instancetype)initWithSize:(CGFloat)size {
    self = [super initWithFrame:CGRectZero];
    self.translatesAutoresizingMaskIntoConstraints = NO;
    self.layer.cornerRadius = size * 0.26;
    self.clipsToBounds = YES;
    self.userInteractionEnabled = NO;

    _image_view = [UIImageView new];
    _image_view.contentMode = UIViewContentModeScaleAspectFit;
    _image_view.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_image_view];

    _fallback_point_size = size * 0.42;
    _fallback_view = [UIImageView new];
    _fallback_view.image = AniSymbol(@"mic.fill", _fallback_point_size, UIImageSymbolWeightSemibold);
    _fallback_view.contentMode = UIViewContentModeScaleAspectFit;
    _fallback_view.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_fallback_view];

    [NSLayoutConstraint activateConstraints:@[
        [self.widthAnchor constraintEqualToConstant:size],
        [self.heightAnchor constraintEqualToConstant:size],
        [_image_view.topAnchor constraintEqualToAnchor:self.topAnchor constant:2],
        [_image_view.leadingAnchor constraintEqualToAnchor:self.leadingAnchor constant:2],
        [_image_view.trailingAnchor constraintEqualToAnchor:self.trailingAnchor constant:-2],
        [_image_view.bottomAnchor constraintEqualToAnchor:self.bottomAnchor constant:-2],
        [_fallback_view.centerXAnchor constraintEqualToAnchor:self.centerXAnchor],
        [_fallback_view.centerYAnchor constraintEqualToAnchor:self.centerYAnchor],
        [_fallback_view.widthAnchor constraintEqualToConstant:size * 0.5],
        [_fallback_view.heightAnchor constraintEqualToConstant:size * 0.5]
    ]];
    self.backgroundColor = AniSurfaceColor();
    _fallback_view.tintColor = AniSecondaryTextColor();
    return self;
}

-(void)setVoiceName:(NSString*)name {
    UIImage* logo = AniVoiceoverLogo(name);
    if (logo) {
        _image_view.image = logo;
        _image_view.hidden = NO;
        _fallback_view.hidden = YES;
        self.backgroundColor = [UIColor whiteColor];
    } else {
        _image_view.image = nil;
        _image_view.hidden = YES;
        _fallback_view.hidden = NO;
        NSString* lowered = [name lowercaseString] ?: @"";
        NSString* symbol = @"mic.fill";
        if ([lowered containsString:@"субтитр"] || [lowered containsString:@"subtitle"]) {
            symbol = @"captions.bubble.fill";
        } else if ([lowered containsString:@"оригинал"] || [lowered containsString:@"original"]) {
            symbol = @"waveform";
        }
        _fallback_view.image = AniSymbol(symbol, _fallback_point_size, UIImageSymbolWeightSemibold);
        self.backgroundColor = AniSurfaceColor();
    }
}

@end

@interface AniTopBarView ()
@property(nonatomic, retain) UIButton* logo_button;
@property(nonatomic, retain) UIButton* back_button;
@property(nonatomic, retain) UIButton* settings_button;
@property(nonatomic, retain) UIButton* bell_button;
@property(nonatomic, retain) UIButton* avatar_button;
@end

@implementation AniTopBarView

-(instancetype)initWithDelegate:(id<AniTopBarViewDelegate>)delegate {
    self = [super initWithFrame:CGRectZero];
    _delegate = delegate;
    [self setup];
    return self;
}
-(void)setup {
    self.backgroundColor = [UIColor clearColor];

    _logo_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_logo_button setImage:[UIImage imageNamed:@"LogoAnibook"] forState:UIControlStateNormal];
    _logo_button.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [_logo_button addTarget:self action:@selector(onLogo) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_logo_button];

    _back_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_back_button setImage:AniSymbol(@"chevron.left", 20, UIImageSymbolWeightSemibold) forState:UIControlStateNormal];
    _back_button.tintColor = AniTextColor();
    _back_button.backgroundColor = [AniSurfaceColor() colorWithAlphaComponent:0.9];
    _back_button.layer.cornerRadius = 19;
    _back_button.hidden = YES;
    [_back_button addTarget:self action:@selector(onBack) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_back_button];

    _settings_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_settings_button setImage:AniSymbol(@"gearshape", 23, UIImageSymbolWeightRegular) forState:UIControlStateNormal];
    _settings_button.tintColor = [UIColor colorWithDynamicProvider:^UIColor*(UITraitCollection* trait_collection) {
        return trait_collection.userInterfaceStyle == UIUserInterfaceStyleDark ?
            [UIColor colorWithRed:0xb8/255.0 green:0xb8/255.0 blue:0xb8/255.0 alpha:1.0] :
            [UIColor colorWithRed:0x55/255.0 green:0x55/255.0 blue:0x58/255.0 alpha:1.0];
    }];
    [_settings_button addTarget:self action:@selector(onSettings) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_settings_button];

    _bell_button = [UIButton buttonWithType:UIButtonTypeCustom];
    [_bell_button setImage:AniSymbol(@"bell", 23, UIImageSymbolWeightRegular) forState:UIControlStateNormal];
    _bell_button.tintColor = _settings_button.tintColor;
    [_bell_button addTarget:self action:@selector(onNotifications) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_bell_button];

    _avatar_button = [UIButton buttonWithType:UIButtonTypeCustom];
    _avatar_button.backgroundColor = AniSurfaceColor();
    _avatar_button.layer.cornerRadius = 20;
    _avatar_button.clipsToBounds = YES;
    [_avatar_button addTarget:self action:@selector(onAvatar) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:_avatar_button];

    _avatar_view = [LoadableImageView new];
    _avatar_view.userInteractionEnabled = NO;
    _avatar_view.contentMode = UIViewContentModeScaleAspectFill;
    _avatar_view.clipsToBounds = YES;
    _avatar_view.layer.cornerRadius = 20;
    _avatar_view.backgroundColor = AniSurfaceColor();
    [_avatar_button addSubview:_avatar_view];

    [self reloadAvatar];
}
-(void)layoutSubviews {
    [super layoutSubviews];
    CGFloat width = self.bounds.size.width;
    CGFloat height = self.bounds.size.height;
    _logo_button.frame = CGRectMake(16, (height - 42) / 2.0, 42, 42);
    _back_button.frame = CGRectMake(14, (height - 38) / 2.0, 38, 38);
    _avatar_button.frame = CGRectMake(width - 16 - 40, (height - 40) / 2.0, 40, 40);
    _avatar_view.frame = _avatar_button.bounds;
    _bell_button.frame = CGRectMake(CGRectGetMinX(_avatar_button.frame) - 6 - 34, (height - 34) / 2.0, 34, 34);
    _settings_button.frame = CGRectMake(CGRectGetMinX(_bell_button.frame) - 2 - 34, (height - 34) / 2.0, 34, 34);
}
-(void)setShowsBackButton:(BOOL)shows_back_button {
    _showsBackButton = shows_back_button;
    _back_button.hidden = !shows_back_button;
    _logo_button.hidden = shows_back_button;
}
-(void)reloadAvatar {
    __weak auto weak_self = self;
    [[SharedRunningData sharedInstance] asyncGetMyProfile:^(anixart::Profile::Ptr profile) {
        if (!profile) return;
        NSURL* url = [NSURL URLWithString:TO_NSSTRING(profile->avatar_url)];
        dispatch_async(dispatch_get_main_queue(), ^{
            if (url) {
                [weak_self.avatar_view tryLoadImageWithURL:url];
            }
        });
    }];
}
-(void)onLogo {
    if ([_delegate respondsToSelector:@selector(aniTopBarDidTapLogo:)]) {
        [_delegate aniTopBarDidTapLogo:self];
    }
}
-(void)onBack {
    if ([_delegate respondsToSelector:@selector(aniTopBarDidTapBack:)]) {
        [_delegate aniTopBarDidTapBack:self];
    }
}
-(void)onSettings {
    if ([_delegate respondsToSelector:@selector(aniTopBarDidTapSettings:)]) {
        [_delegate aniTopBarDidTapSettings:self];
    }
}
-(void)onNotifications {
    if ([_delegate respondsToSelector:@selector(aniTopBarDidTapNotifications:)]) {
        [_delegate aniTopBarDidTapNotifications:self];
    }
}
-(void)onAvatar {
    if ([_delegate respondsToSelector:@selector(aniTopBarDidTapAvatar:)]) {
        [_delegate aniTopBarDidTapAvatar:self];
    }
}
@end

@interface AniChipsView ()
@property(nonatomic, retain) UIScrollView* scroll_view;
@property(nonatomic, retain) UIStackView* stack_view;
@property(nonatomic, retain) NSArray<UIButton*>* buttons;
@property(nonatomic, retain) NSArray<NSString*>* titles;
@property(nonatomic, retain) UIView* container_view;
@end

@implementation AniChipsView

-(instancetype)initWithTitles:(NSArray<NSString*>*)titles {
    self = [super initWithFrame:CGRectZero];
    _titles = titles;
    _selectedIndex = 0;
    [self setup];
    [self rebuildButtons];
    return self;
}
-(void)setup {
    self.backgroundColor = [UIColor clearColor];
    _container_view = [UIView new];
    _container_view.backgroundColor = AniCardColor();
    _container_view.layer.shadowColor = [UIColor blackColor].CGColor;
    _container_view.layer.shadowOpacity = 0.08;
    _container_view.layer.shadowRadius = 12;
    _container_view.layer.shadowOffset = CGSizeMake(0, 3);
    _container_view.hidden = YES;
    [self addSubview:_container_view];

    _scroll_view = [UIScrollView new];
    _scroll_view.showsHorizontalScrollIndicator = NO;
    _scroll_view.contentInset = UIEdgeInsetsMake(0, 16, 0, 16);

    _stack_view = [UIStackView new];
    _stack_view.axis = UILayoutConstraintAxisHorizontal;
    _stack_view.alignment = UIStackViewAlignmentCenter;
    _stack_view.spacing = 6;

    [self addSubview:_scroll_view];
    [_scroll_view addSubview:_stack_view];

    _container_view.translatesAutoresizingMaskIntoConstraints = NO;
    _scroll_view.translatesAutoresizingMaskIntoConstraints = NO;
    _stack_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_container_view.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_container_view.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_container_view.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_container_view.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        [_scroll_view.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_scroll_view.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_scroll_view.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_scroll_view.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],

        [_stack_view.topAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.topAnchor],
        [_stack_view.leadingAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.leadingAnchor],
        [_stack_view.trailingAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.trailingAnchor],
        [_stack_view.bottomAnchor constraintEqualToAnchor:_scroll_view.contentLayoutGuide.bottomAnchor],
        [_stack_view.heightAnchor constraintEqualToAnchor:_scroll_view.frameLayoutGuide.heightAnchor]
    ]];
}
-(void)setShowsContainer:(BOOL)shows_container {
    _showsContainer = shows_container;
    _container_view.hidden = !shows_container;
    _scroll_view.contentInset = shows_container ? UIEdgeInsetsMake(0, 8, 0, 8) : UIEdgeInsetsMake(0, 16, 0, 16);
}
-(void)layoutSubviews {
    [super layoutSubviews];
    _container_view.layer.cornerRadius = self.bounds.size.height / 2.0;
}
-(void)setTitles:(NSArray<NSString*>*)titles {
    _titles = titles;
    if (_selectedIndex >= (NSInteger)titles.count) {
        _selectedIndex = 0;
    }
    [self rebuildButtons];
}
-(void)rebuildButtons {
    for (UIView* view in _stack_view.arrangedSubviews) {
        [_stack_view removeArrangedSubview:view];
        [view removeFromSuperview];
    }
    NSMutableArray<UIButton*>* buttons = [NSMutableArray array];
    NSInteger index = 0;
    for (NSString* title in _titles) {
        UIButton* button = [UIButton buttonWithType:UIButtonTypeCustom];
        [button setTitle:title forState:UIControlStateNormal];
        button.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
        button.contentEdgeInsets = UIEdgeInsetsMake(0, 15, 0, 15);
        button.layer.cornerRadius = 17;
        button.tag = index;
        [button addTarget:self action:@selector(onButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
        [button.heightAnchor constraintEqualToConstant:34].active = YES;
        [_stack_view addArrangedSubview:button];
        [buttons addObject:button];
        index++;
    }
    _buttons = buttons;
    [self updateButtonsAnimated:NO];
}
-(void)updateButtonsAnimated:(BOOL)animated {
    NSInteger index = 0;
    for (UIButton* button in _buttons) {
        BOOL selected = index == _selectedIndex;
        [button setTitleColor:(selected ? AniCoralColor() : AniSecondaryTextColor()) forState:UIControlStateNormal];
        button.titleLabel.font = [UIFont systemFontOfSize:15 weight:(selected ? UIFontWeightSemibold : UIFontWeightMedium)];
        button.backgroundColor = selected ? AniPillColor() : [UIColor clearColor];
        index++;
    }
    if (_buttons.count > 0 && _selectedIndex >= 0 && _selectedIndex < (NSInteger)_buttons.count) {
        [_scroll_view scrollRectToVisible:_buttons[_selectedIndex].frame animated:animated];
    }
}
-(void)setSelectedIndex:(NSInteger)selected_index {
    [self setSelectedIndex:selected_index animated:NO];
}
-(void)setSelectedIndex:(NSInteger)selected_index animated:(BOOL)animated {
    if (_buttons.count == 0) {
        _selectedIndex = selected_index;
        return;
    }
    _selectedIndex = MAX(0, MIN(selected_index, (NSInteger)_buttons.count - 1));
    [self updateButtonsAnimated:animated];
}
-(void)onButtonTapped:(UIButton*)sender {
    NSInteger index = sender.tag;
    if (index == _selectedIndex) return;
    _selectedIndex = index;
    [self updateButtonsAnimated:YES];
    if (_onSelectionChanged) {
        _onSelectionChanged(index);
    }
}
@end

@interface AniPosterCell ()
@property(nonatomic, retain) UIView* card_view;
@property(nonatomic, retain) LoadableImageView* image_view;
@property(nonatomic, retain) UILabel* status_label;
@property(nonatomic, retain) UILabel* title_label;
@property(nonatomic, retain) UIView* meta_pill_view;
@property(nonatomic, retain) UILabel* meta_label;
@property(nonatomic, retain) UIImageView* bookmark_view;
@end

@implementation AniPosterCell

+(NSString*)getIdentifier {
    return @"AniPosterCell";
}
-(instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    [self setup];
    return self;
}
-(void)setup {
    self.contentView.backgroundColor = UIColor.clearColor;

    _card_view = [UIView new];
    _card_view.backgroundColor = AniCardColor();
    _card_view.layer.cornerRadius = 18;
    _card_view.layer.borderWidth = 1;
    _card_view.layer.borderColor = [[AppColorProvider secondaryColor] colorWithAlphaComponent:0.14].CGColor;
    _card_view.clipsToBounds = YES;

    _image_view = [LoadableImageView new];
    _image_view.clipsToBounds = YES;
    _image_view.contentMode = UIViewContentModeScaleAspectFit;
    _image_view.backgroundColor = AniSurfaceColor();

    _status_label = [UILabel new];
    _status_label.font = [UIFont systemFontOfSize:10 weight:UIFontWeightBold];
    _status_label.textColor = [UIColor whiteColor];
    _status_label.textAlignment = NSTextAlignmentCenter;
    _status_label.clipsToBounds = YES;
    _status_label.layer.cornerRadius = 10;
    _status_label.hidden = YES;

    _title_label = [UILabel new];
    _title_label.numberOfLines = 2;
    _title_label.lineBreakMode = NSLineBreakByTruncatingTail;
    _title_label.font = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
    _title_label.textColor = AniTextColor();

    _meta_pill_view = [UIView new];
    _meta_pill_view.backgroundColor = AniPillColor();
    _meta_pill_view.layer.cornerRadius = 9;
    _meta_pill_view.clipsToBounds = YES;

    _meta_label = [UILabel new];
    _meta_label.numberOfLines = 1;
    _meta_label.font = [UIFont systemFontOfSize:10 weight:UIFontWeightSemibold];
    _meta_label.textColor = AniCoralColor();
    _meta_label.textAlignment = NSTextAlignmentCenter;
    _meta_label.adjustsFontSizeToFitWidth = YES;
    _meta_label.minimumScaleFactor = 0.82;

    _bookmark_view = [UIImageView new];
    _bookmark_view.image = AniSymbol(@"bookmark.fill", 13, UIImageSymbolWeightSemibold);
    _bookmark_view.tintColor = [UIColor colorWithRed:0xf2/255.0 green:0xc9/255.0 blue:0x4c/255.0 alpha:1.0];
    _bookmark_view.contentMode = UIViewContentModeCenter;
    _bookmark_view.backgroundColor = [UIColor colorWithWhite:0.05 alpha:0.68];
    _bookmark_view.layer.cornerRadius = 13;
    _bookmark_view.clipsToBounds = YES;
    _bookmark_view.hidden = YES;

    [self.contentView addSubview:_card_view];
    [_card_view addSubview:_image_view];
    [_card_view addSubview:_status_label];
    [_card_view addSubview:_title_label];
    [_card_view addSubview:_meta_pill_view];
    [_meta_pill_view addSubview:_meta_label];
    [_card_view addSubview:_bookmark_view];

    _card_view.translatesAutoresizingMaskIntoConstraints = NO;
    _image_view.translatesAutoresizingMaskIntoConstraints = NO;
    _status_label.translatesAutoresizingMaskIntoConstraints = NO;
    _title_label.translatesAutoresizingMaskIntoConstraints = NO;
    _meta_pill_view.translatesAutoresizingMaskIntoConstraints = NO;
    _meta_label.translatesAutoresizingMaskIntoConstraints = NO;
    _bookmark_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_card_view.topAnchor constraintEqualToAnchor:self.contentView.topAnchor],
        [_card_view.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor],
        [_card_view.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor],
        [_card_view.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor],

        [_image_view.topAnchor constraintEqualToAnchor:_card_view.topAnchor],
        [_image_view.leadingAnchor constraintEqualToAnchor:_card_view.leadingAnchor],
        [_image_view.trailingAnchor constraintEqualToAnchor:_card_view.trailingAnchor],
        [_image_view.heightAnchor constraintEqualToAnchor:_image_view.widthAnchor multiplier:1.42],

        [_status_label.leadingAnchor constraintEqualToAnchor:_image_view.leadingAnchor constant:8],
        [_status_label.topAnchor constraintEqualToAnchor:_image_view.topAnchor constant:8],
        [_status_label.trailingAnchor constraintLessThanOrEqualToAnchor:_bookmark_view.leadingAnchor constant:-6],
        [_status_label.heightAnchor constraintEqualToConstant:21],

        [_bookmark_view.topAnchor constraintEqualToAnchor:_image_view.topAnchor constant:8],
        [_bookmark_view.trailingAnchor constraintEqualToAnchor:_image_view.trailingAnchor constant:-8],
        [_bookmark_view.widthAnchor constraintEqualToConstant:26],
        [_bookmark_view.heightAnchor constraintEqualToConstant:26],

        [_title_label.topAnchor constraintEqualToAnchor:_image_view.bottomAnchor constant:7],
        [_title_label.leadingAnchor constraintEqualToAnchor:_card_view.leadingAnchor constant:9],
        [_title_label.trailingAnchor constraintEqualToAnchor:_card_view.trailingAnchor constant:-9],

        [_meta_pill_view.topAnchor constraintEqualToAnchor:_title_label.bottomAnchor constant:4],
        [_meta_pill_view.leadingAnchor constraintEqualToAnchor:_title_label.leadingAnchor],
        [_meta_pill_view.trailingAnchor constraintLessThanOrEqualToAnchor:_title_label.trailingAnchor],
        [_meta_pill_view.heightAnchor constraintEqualToConstant:18],
        [_meta_pill_view.bottomAnchor constraintEqualToAnchor:_card_view.bottomAnchor constant:-6],
        [_meta_label.leadingAnchor constraintEqualToAnchor:_meta_pill_view.leadingAnchor constant:7],
        [_meta_label.trailingAnchor constraintEqualToAnchor:_meta_pill_view.trailingAnchor constant:-7],
        [_meta_label.centerYAnchor constraintEqualToAnchor:_meta_pill_view.centerYAnchor]
    ]];
}
-(UIColor*)colorForStatus:(anixart::Profile::ListStatus)status {
    return [ProfileListsView getColorForListStatus:status];
}
-(void)setImageUrl:(NSURL*)image_url
             title:(NSString*)title
              meta:(NSString*)meta
            status:(anixart::Profile::ListStatus)status
        showStatus:(BOOL)show_status
      showFavorite:(BOOL)show_favorite {
    if (image_url) {
        [_image_view tryLoadImageWithURL:image_url];
    }
    _title_label.text = title;
    _meta_label.text = meta;
    if (show_status && status != anixart::Profile::ListStatus::NotWatching) {
        _status_label.hidden = NO;
        _status_label.text = [NSString stringWithFormat:@" %@ ", [[ProfileListsView getListStatusName:status] lowercaseString]];
        _status_label.backgroundColor = [self colorForStatus:status];
        _status_label.textColor = status == anixart::Profile::ListStatus::HoldOn ? [UIColor colorWithWhite:0.12 alpha:1.0] : [UIColor whiteColor];
    } else {
        _status_label.hidden = YES;
    }
    _bookmark_view.hidden = !show_favorite;
}
@end

@interface AniReleasesGridViewController () <UICollectionViewDataSource, UICollectionViewDelegate, UICollectionViewDelegateFlowLayout, UICollectionViewDataSourcePrefetching, PageableDataProviderDelegate>
@property(nonatomic, retain) UICollectionView* collection_view;
@property(nonatomic, retain) LoadableView* loadable_view;
@property(nonatomic, retain) UILabel* empty_label;
@property(nonatomic) BOOL started_loading;
@end

@implementation AniReleasesGridViewController

-(instancetype)initWithAxis:(UICollectionViewScrollDirection)axis columns:(NSInteger)columns {
    self = [super initWithNibName:nil bundle:nil];
    _axis = axis;
    _columns = MAX(1, columns);
    _scrollEnabled = YES;
    return self;
}
-(instancetype)initWithAxis:(UICollectionViewScrollDirection)axis itemWidth:(CGFloat)width itemHeight:(CGFloat)height {
    self = [self initWithAxis:axis columns:1];
    _fixed_item_width = width;
    _fixed_item_height = height;
    return self;
}
-(void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor clearColor];

    UICollectionViewFlowLayout* layout = [UICollectionViewFlowLayout new];
    layout.scrollDirection = _axis;
    if (_axis == UICollectionViewScrollDirectionHorizontal) {
        layout.sectionInset = UIEdgeInsetsMake(0, 16, 0, 16);
        layout.minimumLineSpacing = 10;
        layout.minimumInteritemSpacing = 10;
    } else {
        layout.sectionInset = UIEdgeInsetsMake(6, 16, 16, 16);
        layout.minimumLineSpacing = 16;
        layout.minimumInteritemSpacing = 10;
    }

    _collection_view = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    [_collection_view registerClass:AniPosterCell.class forCellWithReuseIdentifier:[AniPosterCell getIdentifier]];
    _collection_view.dataSource = self;
    _collection_view.delegate = self;
    _collection_view.prefetchDataSource = self;
    _collection_view.backgroundColor = [UIColor clearColor];
    _collection_view.alwaysBounceVertical = (_axis == UICollectionViewScrollDirectionVertical);
    _collection_view.alwaysBounceHorizontal = (_axis == UICollectionViewScrollDirectionHorizontal);
    _collection_view.scrollEnabled = _scrollEnabled;
    _collection_view.showsHorizontalScrollIndicator = NO;
    _collection_view.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;

    _loadable_view = [LoadableView new];
    _loadable_view.hidden = YES;

    _empty_label = [UILabel new];
    _empty_label.text = NSLocalizedString(@"app.common.load_empty", "");
    _empty_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightRegular];
    _empty_label.textColor = AniSecondaryTextColor();
    _empty_label.textAlignment = NSTextAlignmentCenter;
    _empty_label.hidden = YES;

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
        [_collection_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor],

        [_loadable_view.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_loadable_view.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],

        [_empty_label.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [_empty_label.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [_empty_label.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.view.leadingAnchor constant:20],
        [_empty_label.trailingAnchor constraintLessThanOrEqualToAnchor:self.view.trailingAnchor constant:-20]
    ]];
    [self updateContentInset];

    if (_data_provider) {
        [self beginLoading];
    }
}
-(void)updateContentInset {
    if (!_collection_view) return;
    if (_axis == UICollectionViewScrollDirectionVertical) {
        _collection_view.contentInset = UIEdgeInsetsMake(0, 0, _additional_bottom_inset, 0);
    }
}
-(void)setAdditionalBottomInset:(CGFloat)additional_bottom_inset {
    _additional_bottom_inset = additional_bottom_inset;
    [self updateContentInset];
}
-(void)beginLoading {
    if (_started_loading) return;
    _started_loading = YES;
    if (!self.isViewLoaded) return;
    _loadable_view.hidden = NO;
    [_loadable_view startLoading];
    [_data_provider loadCurrentPageIfNeeded];
}
-(void)setDataProvider:(ReleasesPageableDataProvider*)data_provider {
    _data_provider.delegate = nil;
    _data_provider = data_provider;
    _data_provider.delegate = self;
    _started_loading = NO;
    if (self.isViewLoaded) {
        [_collection_view reloadData];
        _empty_label.hidden = YES;
        _loadable_view.hidden = NO;
        [self beginLoading];
    }
    if (_onCountChanged) {
        _onCountChanged([self itemsCount]);
    }
}
-(void)setPages:(anixart::Pageable<anixart::Release>::UPtr)pages {
    ReleasesPageableDataProvider* provider = [[ReleasesPageableDataProvider alloc] initWithPages:std::move(pages)];
    [self setDataProvider:provider];
}
-(void)reload {
    [_data_provider reload];
    if (self.isViewLoaded) {
        _empty_label.hidden = YES;
        [_loadable_view startLoading];
    }
}
-(anixart::Release::Ptr)releaseAtIndex:(NSInteger)index {
    if (!_data_provider) return nullptr;
    if (index < 0 || index >= (NSInteger)[_data_provider getItemsCount]) return nullptr;
    return [_data_provider getReleaseAtIndex:index];
}
-(NSUInteger)itemsCount {
    return _data_provider ? [_data_provider getItemsCount] : 0;
}
-(NSString*)metaForRelease:(anixart::Release::Ptr)release {
    int ep_total = release->episodes_total != 0 ? release->episodes_total : release->episodes_released;
    if (release->status == anixart::Release::Status::Upcoming && release->grade <= 0.0) {
        NSString* season = [[ReleasesPageableDataProvider getSeasonNameFor:release->season] lowercaseString];
        NSString* year = TO_NSSTRING(release->year);
        if (year.length == 0) {
            year = @"2026";
        }
        return [NSString stringWithFormat:@"%@ %@ г.", season, year];
    }
    if (release->grade > 0.0) {
        return [NSString stringWithFormat:@"%d эп \u2022 %.1f", ep_total, round(release->grade * 10.0) / 10.0];
    }
    return [NSString stringWithFormat:@"%d эп", ep_total];
}
-(NSInteger)numberOfSectionsInCollectionView:(UICollectionView*)collection_view {
    return 1;
}
-(NSInteger)collectionView:(UICollectionView*)collection_view numberOfItemsInSection:(NSInteger)section {
    return [self itemsCount];
}
-(UICollectionViewCell*)collectionView:(UICollectionView*)collection_view cellForItemAtIndexPath:(NSIndexPath*)index_path {
    AniPosterCell* cell = [collection_view dequeueReusableCellWithReuseIdentifier:[AniPosterCell getIdentifier] forIndexPath:index_path];
    anixart::Release::Ptr release = [_data_provider getReleaseAtIndex:index_path.row];
    if (!release) {
        return cell;
    }
    NSURL* image_url = [NSURL URLWithString:TO_NSSTRING(release->image_url)];
    [cell setImageUrl:image_url
                title:TO_NSSTRING(release->title_ru)
                 meta:[self metaForRelease:release]
               status:release->profile_list_status
           showStatus:_show_status_badge
         showFavorite:_show_favorite_icon];
    return cell;
}
-(CGSize)collectionView:(UICollectionView*)collection_view layout:(UICollectionViewLayout*)collection_view_layout sizeForItemAtIndexPath:(NSIndexPath*)index_path {
    if (_axis == UICollectionViewScrollDirectionHorizontal) {
        CGFloat w = _fixed_item_width > 0 ? _fixed_item_width : 132.0;
        CGFloat h = _fixed_item_height > 0 ? _fixed_item_height : (ceil(w * 1.42) + 66.0);
        return CGSizeMake(w, h + 4);
    }
    UICollectionViewFlowLayout* flow = (UICollectionViewFlowLayout*)collection_view_layout;
    CGFloat width = collection_view.bounds.size.width;
    if (width <= 0) {
        width = UIScreen.mainScreen.bounds.size.width;
    }
    CGFloat insets = flow.sectionInset.left + flow.sectionInset.right;
    CGFloat spacing = flow.minimumInteritemSpacing * MAX(_columns - 1, 0);
    CGFloat item_width = floor((width - insets - spacing) / MAX(_columns, 1));
    if (item_width <= 0) item_width = 100.0;
    return CGSizeMake(item_width, ceil(item_width * 1.42) + 70.0);
}
-(void)collectionView:(UICollectionView*)collection_view prefetchItemsAtIndexPaths:(NSArray<NSIndexPath*>*)index_paths {
    if (!_data_provider || [_data_provider isEnd]) return;
    NSUInteger count = [self itemsCount];
    for (NSIndexPath* index_path in index_paths) {
        if (index_path.row >= (NSInteger)count - 1) {
            [_data_provider loadNextPage];
            return;
        }
    }
}
-(void)collectionView:(UICollectionView*)collection_view didSelectItemAtIndexPath:(NSIndexPath*)index_path {
    anixart::Release::Ptr release = [self releaseAtIndex:index_path.row];
    if (!release) return;
    if (_onSelection) {
        _onSelection(release);
        return;
    }
    [self.navigationController pushViewController:[[ReleaseViewController alloc] initWithReleaseID:release->id] animated:YES];
}
-(void)didUpdateDataForPageableDataProvider:(PageableDataProvider*)pageable_data_provider {
    [self onDataUpdated:NO];
}
-(void)pageableDataProvider:(PageableDataProvider*)pageable_data_provider didLoadPageAtIndex:(NSInteger)page_index {
    [self onDataUpdated:YES];
}
-(void)pageableDataProvider:(PageableDataProvider*)pageable_data_provider didFailPageAtIndex:(NSInteger)page_index {
    if (self.isViewLoaded) {
        [_loadable_view endLoading];
    }
}
-(void)onDataUpdated:(BOOL)page_loaded {
    if (!self.isViewLoaded) return;
    if (page_loaded) {
        [_loadable_view endLoading];
    }
    [_collection_view reloadData];
    NSUInteger count = [self itemsCount];
    _empty_label.hidden = (count != 0) || ![_data_provider isEnd];
    if (count != 0) {
        _loadable_view.hidden = YES;
    }
    if (_onCountChanged) {
        _onCountChanged(count);
    }
}
@end
