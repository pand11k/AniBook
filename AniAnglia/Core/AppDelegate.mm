//
//  AppDelegate.m
//  iOSAnixart
//
//  Created by Toilettrauma on 16.08.2024.
//

#import "AppDelegate.h"
#import "AppDataController.h"
#import "LibanixartApi.h"
#import "StringCvt.h"
#import "AppColor.h"

#import <AVFoundation/AVFoundation.h>

@interface AppDelegate ()

@end

@implementation AppDelegate


- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)launchOptions {
    // Override point for customization after application launch.
    // setup audio
    AVAudioSession* audio_sess = [AVAudioSession sharedInstance];
    [audio_sess setCategory:AVAudioSessionCategoryPlayback error:nil];
    [audio_sess setActive:NO error:nil];

    UINavigationBarAppearance* nav_appearance = [UINavigationBarAppearance new];
    [nav_appearance configureWithOpaqueBackground];
    nav_appearance.backgroundColor = [AppColorProvider backgroundColor];
    nav_appearance.shadowColor = [UIColor clearColor];
    nav_appearance.titleTextAttributes = @{
        NSForegroundColorAttributeName: [AppColorProvider textColor],
        NSFontAttributeName: [UIFont systemFontOfSize:18 weight:UIFontWeightBold]
    };
    nav_appearance.largeTitleTextAttributes = @{
        NSForegroundColorAttributeName: [AppColorProvider textColor],
        NSFontAttributeName: [UIFont systemFontOfSize:30 weight:UIFontWeightBold]
    };
    UINavigationBar* nav_bar = [UINavigationBar appearance];
    nav_bar.standardAppearance = nav_appearance;
    nav_bar.scrollEdgeAppearance = nav_appearance;
    nav_bar.compactAppearance = nav_appearance;
    nav_bar.tintColor = [AppColorProvider primaryColor];

    return YES;
}


#pragma mark - UISceneSession lifecycle


- (UISceneConfiguration *)application:(UIApplication *)application configurationForConnectingSceneSession:(UISceneSession *)connectingSceneSession options:(UISceneConnectionOptions *)options {
    // Called when a new scene session is being created.
    // Use this method to select a configuration to create the new scene with.
    return [[UISceneConfiguration alloc] initWithName:@"Default Configuration" sessionRole:connectingSceneSession.role];
}


- (void)application:(UIApplication *)application didDiscardSceneSessions:(NSSet<UISceneSession *> *)sceneSessions {
    // Called when the user discards a scene session.
    // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
    // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
}


@end
