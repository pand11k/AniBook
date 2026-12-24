//
//  FeedViewController.h
//  anibook
//
//  Anixart-style "Лента" (own profile) tab.
//

#ifndef FeedViewController_h
#define FeedViewController_h

#import <UIKit/UIKit.h>

@interface FeedViewController : UIViewController

@property(nonatomic, copy) void(^onSearchTapped)(void);

@end

#endif /* FeedViewController_h */
