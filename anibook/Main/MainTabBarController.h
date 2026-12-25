//
//  MainTabBarController.h
//  anibook
//
//  Created by Toilettrauma on 28.08.2024.
//

#import <UIKit/UIKit.h>

@interface MainTabBarController : UITabBarController <UITabBarControllerDelegate>
@property(nonatomic, retain) UINavigationController* main_nav_controller;
@property(nonatomic, retain) UINavigationController* discover_nav_controller;
@property(nonatomic, retain) UINavigationController* bookmarks_nav_controller;
@property(nonatomic, retain) UINavigationController* feed_nav_controller;

-(instancetype)init;
-(void)openSearch;

@end
