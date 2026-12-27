//
//  AniUIShared.h
//  anibook
//
//  Shared Anixart-style UI components.
//

#ifndef AniUIShared_h
#define AniUIShared_h

#import <UIKit/UIKit.h>
#import "LibanixartApi.h"
#import "LoadableView.h"
#import "ReleasesPageableDataProvider.h"

UIColor* AniCoralColor(void);
UIColor* AniPillColor(void);
UIColor* AniSurfaceColor(void);
UIColor* AniCardColor(void);
UIColor* AniTextColor(void);
UIColor* AniSecondaryTextColor(void);
UIImage* AniSymbol(NSString* name, CGFloat size, UIImageSymbolWeight weight);
void AniStyleInputField(UITextField* field, NSString* symbol);
void AniStylePrimaryButton(UIButton* button);
void AniApplyHeaderGradient(CAGradientLayer* layer, UITraitCollection* trait_collection);
UIImage* AniVoiceoverLogo(NSString* name);

@interface AniVoiceoverLogoView : UIView
-(instancetype)initWithSize:(CGFloat)size;
-(void)setVoiceName:(NSString*)name;
@end

@class AniTopBarView;

@protocol AniTopBarViewDelegate <NSObject>
@optional
-(void)aniTopBarDidTapLogo:(AniTopBarView*)top_bar;
-(void)aniTopBarDidTapSettings:(AniTopBarView*)top_bar;
-(void)aniTopBarDidTapNotifications:(AniTopBarView*)top_bar;
-(void)aniTopBarDidTapAvatar:(AniTopBarView*)top_bar;
-(void)aniTopBarDidTapBack:(AniTopBarView*)top_bar;
@end

@interface AniTopBarView : UIView
@property(nonatomic, weak) id<AniTopBarViewDelegate> delegate;
@property(nonatomic, retain) LoadableImageView* avatar_view;
@property(nonatomic) BOOL showsBackButton;
-(instancetype)initWithDelegate:(id<AniTopBarViewDelegate>)delegate;
-(void)reloadAvatar;
@end

@interface AniChipsView : UIView
@property(nonatomic, copy) void(^onSelectionChanged)(NSInteger index);
@property(nonatomic) NSInteger selectedIndex;
@property(nonatomic) BOOL showsContainer;
-(instancetype)initWithTitles:(NSArray<NSString*>*)titles;
-(void)setTitles:(NSArray<NSString*>*)titles;
-(void)setSelectedIndex:(NSInteger)selectedIndex animated:(BOOL)animated;
@end

@interface AniPosterCell : UICollectionViewCell
+(NSString*)getIdentifier;
-(void)setImageUrl:(NSURL*)image_url
             title:(NSString*)title
              meta:(NSString*)meta
            status:(anixart::Profile::ListStatus)status
        showStatus:(BOOL)show_status
      showFavorite:(BOOL)show_favorite;
@end

@interface AniReleasesGridViewController : UIViewController
@property(nonatomic) UICollectionViewScrollDirection axis;
@property(nonatomic) NSInteger columns;
@property(nonatomic) CGFloat fixed_item_width;
@property(nonatomic) CGFloat fixed_item_height;
@property(nonatomic) BOOL show_status_badge;
@property(nonatomic) BOOL show_favorite_icon;
@property(nonatomic) BOOL scrollEnabled;
@property(nonatomic) CGFloat additional_bottom_inset;
@property(nonatomic, retain) ReleasesPageableDataProvider* data_provider;
@property(nonatomic, copy) void(^onCountChanged)(NSUInteger count);
@property(nonatomic, copy) void(^onSelection)(anixart::Release::Ptr release);
-(instancetype)initWithAxis:(UICollectionViewScrollDirection)axis columns:(NSInteger)columns;
-(instancetype)initWithAxis:(UICollectionViewScrollDirection)axis itemWidth:(CGFloat)width itemHeight:(CGFloat)height;
-(void)setDataProvider:(ReleasesPageableDataProvider*)data_provider;
-(void)setPages:(anixart::Pageable<anixart::Release>::UPtr)pages;
-(void)reload;
-(anixart::Release::Ptr)releaseAtIndex:(NSInteger)index;
-(NSUInteger)itemsCount;
@end

#endif /* AniUIShared_h */
