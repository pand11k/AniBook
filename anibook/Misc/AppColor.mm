//
//  AppUIColor.m
//  anibook
//
//  Created by Toilettrauma on 18.08.2024.
//

#import <Foundation/Foundation.h>
#import "AppColor.h"

@implementation AppDefaultDarkTheme
-(UIColor*)backgroundColor {
    return [UIColor colorWithRed:0x12/255.0 green:0x12/255.0 blue:0x12/255.0 alpha:1.0];
}
-(UIColor*)foregroundColor1 {
    return [UIColor colorWithRed:0x25/255.0 green:0x25/255.0 blue:0x25/255.0 alpha:1.0];
}
-(UIColor*)foregroundColor2 {
    return [UIColor colorWithRed:0x30/255.0 green:0x30/255.0 blue:0x30/255.0 alpha:1.0];
}
-(UIColor*)primaryColor {
    return [UIColor colorWithRed:0xf0/255.0 green:0x4e/255.0 blue:0x5c/255.0 alpha:1.0];
}
-(UIColor*)secondaryColor {
    return [UIColor colorWithRed:0xe8/255.0 green:0xde/255.0 blue:0xf8/255.0 alpha:1.0];
}
-(UIColor*)alertColor {
    return [UIColor colorWithRed:0xc2/255.0 green:0x4f/255.0 blue:0x4e/255.0 alpha:1.0];
}
-(UIColor*)successColor {
    return [UIColor colorWithRed:0x70/255.0 green:0xa8/255.0 blue:0x73/255.0 alpha:1.0];
}
-(UIColor*)idleColor {
    return [UIColor colorWithRed:0xdb/255.0 green:0x9d/255.0 blue:0x39/255.0 alpha:1.0];
}
-(UIColor*)textColor {
    return [UIColor colorWithRed:0xe0/255.0 green:0xe0/255.0 blue:0xe0/255.0 alpha:1.0];
}
-(UIColor*)textSecondaryColor {
    return [UIColor colorWithRed:0x9e/255.0 green:0x9e/255.0 blue:0x9e/255.0 alpha:1.0];
}
-(UIColor*)textShyColor {
    return [UIColor colorWithRed:0x75/255.0 green:0x75/255.0 blue:0x75/255.0 alpha:1.0];
}
@end

@implementation AppDefaultLightTheme
-(UIColor*)backgroundColor {
    return [UIColor colorWithRed:0xf2/255.0 green:0xf2/255.0 blue:0xf5/255.0 alpha:1.0];
}
-(UIColor*)foregroundColor1 {
    return [UIColor colorWithRed:0xf5/255.0 green:0xf5/255.0 blue:0xf5/255.0 alpha:1.0];
}
-(UIColor*)foregroundColor2 {
    return [UIColor colorWithRed:0xee/255.0 green:0xee/255.0 blue:0xee/255.0 alpha:1.0];
}
-(UIColor*)primaryColor {
    return [UIColor colorWithRed:0xf0/255.0 green:0x4e/255.0 blue:0x5c/255.0 alpha:1.0];
}
-(UIColor*)secondaryColor {
    return [UIColor colorWithRed:0x67/255.0 green:0x50/255.0 blue:0xa4/255.0 alpha:1.0];
}
-(UIColor*)alertColor {
    return [UIColor colorWithRed:0xb3/255.0 green:0x26/255.0 blue:0x1e/255.0 alpha:1.0];
}
-(UIColor*)successColor {
    return [UIColor colorWithRed:0x3b/255.0 green:0x8f/255.0 blue:0x42/255.0 alpha:1.0];
}
-(UIColor*)idleColor {
    return [UIColor colorWithRed:0x9a/255.0 green:0x6f/255.0 blue:0x00/255.0 alpha:1.0];
}
-(UIColor*)textColor {
    return [UIColor colorWithRed:0x21/255.0 green:0x21/255.0 blue:0x21/255.0 alpha:1.0];
}
-(UIColor*)textSecondaryColor {
    return [UIColor colorWithRed:0x75/255.0 green:0x75/255.0 blue:0x75/255.0 alpha:1.0];
}
-(UIColor*)textShyColor {
    return [UIColor colorWithRed:0x9e/255.0 green:0x9e/255.0 blue:0x9e/255.0 alpha:1.0];
}
@end

struct AppThemes {
    id<AppColorTheme> light;
    id<AppColorTheme> dark;
};
@implementation AppColorProvider
static UIUserInterfaceStyle default_style = UIUserInterfaceStyleDark;
static AppThemes app_themes = {
    .light = [AppDefaultLightTheme new],
    .dark = [AppDefaultDarkTheme new]
};

+(id<AppColorTheme>)getThemeForStyle:(UIUserInterfaceStyle)style {
    auto getTheme = [](const UIUserInterfaceStyle style) -> id<AppColorTheme> {
        switch (style) {
            case UIUserInterfaceStyleLight:
                return app_themes.light;
            case UIUserInterfaceStyleDark:
                return app_themes.dark;
            default:
                return nil;
        }
    };
    id<AppColorTheme> theme = getTheme(style);
    if (!theme) {
        // Unspecified
        theme = getTheme(default_style);
    }
    return theme;
}
+(void)setTheme:(id<AppColorTheme>)theme forStyle:(UIUserInterfaceStyle)style {
    switch (style) {
        case UIUserInterfaceStyleLight:
            app_themes.light = theme;
            return;
        case UIUserInterfaceStyleDark:
            app_themes.dark = theme;
            return;
        default:
            return;
    }
}
+(UIColor*)colorFromThemeDynamic:(app_theme_color_getter_t)getter {
    return [UIColor colorWithDynamicProvider:^UIColor*(UITraitCollection* trait_collection) {
        id<AppColorTheme> theme = [self getThemeForStyle:trait_collection.userInterfaceStyle];
        return getter(theme);
    }];
}

+(UIColor*)backgroundColor {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme backgroundColor];
    }];
}
+(UIColor*)foregroundColor1 {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme foregroundColor1];
    }];
}
+(UIColor*)foregroundColor2 {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme foregroundColor2];
    }];
}
+(UIColor*)primaryColor {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme primaryColor];
    }];
}
+(UIColor*)secondaryColor {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme secondaryColor];
    }];
}
+(UIColor*)alertColor {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme alertColor];
    }];
}
+(UIColor*)successColor {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme successColor];
    }];
}
+(UIColor*)idleColor {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme idleColor];
    }];
}
+(UIColor*)textColor {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme textColor];
    }];
}
+(UIColor*)textSecondaryColor {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme textSecondaryColor];
    }];
}
+(UIColor*)textShyColor {
    return [AppColorProvider colorFromThemeDynamic:^UIColor*(id<AppColorTheme> theme){
        return [theme textShyColor];
    }];
}
@end
