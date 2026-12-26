//
//  PlayerViewController.m
//  anibook
//
//  Created by Toilettrauma on 07.10.2024.
//

#import <AVFoundation/AVFoundation.h>
#import <AVKit/AVKit.h>
#import <MediaPlayer/MediaPlayer.h>
#import <CoreMedia/CoreMedia.h>
#import "PlayerViewController.h"
#import "AppColor.h"
#import "LibanixartApi.h"
#import "StringCvt.h"

static NSString* const kAniPlayerRewindTimeKey = @"selected_player_rewind_time";

static NSInteger AniPlayerRewindTimeSeconds(void) {
    NSInteger value = [[NSUserDefaults standardUserDefaults] integerForKey:kAniPlayerRewindTimeKey];
    if (value < 5) value = 85;
    return value;
}

@interface PlayerViewController : UIViewController
@property(nonatomic, retain) AVPlayerViewController* av_player_controller;
@property(nonatomic, retain) UIButton* skip_opening_button;
@property(nonatomic, strong) AVPlayer* player;
@property(nonatomic, weak) id<AVPlayerViewControllerDelegate> delegate;
-(void)setDelegate:(id<AVPlayerViewControllerDelegate>)delegate;
@end

@interface PlayerController ()
@property(atomic) anixart::ReleaseID release_id;
@property(atomic) anixart::EpisodeSourceID source_id;
@property(atomic) long source_position;
@property(nonatomic, retain) LibanixartApi* api_proxy;
@property(nonatomic) std::unordered_map<std::string, std::string> streams_arr;
@property(nonatomic, retain) NSURL* selected_stream_url;
@property(nonatomic, weak) PlayerViewController* player_view_controller;
@property(nonatomic, retain) AVPictureInPictureController* pip_controller;
@property(nonatomic) BOOL just_restored_pip;

@end

static const std::string_view preferred_quality = "720";
std::string choose_quality(const std::unordered_map<std::string, std::string>& quals, const std::string_view preffered) {
    auto preferred = quals.find(std::string(preffered.data()));
    if (preferred != quals.end()) {
        return preferred->second;
    }		
    long long_quality = 0;
    std::string quality_url;
    for (auto& [q, u] : quals) {
        long this_long_quality = std::stol(q);
        if (long_quality < this_long_quality) {
            long_quality = this_long_quality;
            quality_url.assign(u);
        }
    }
    return quality_url;
}

@implementation PlayerViewController

-(instancetype)init {
    self = [super init];
    if (self) {
        _av_player_controller = [AVPlayerViewController new];
    }
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];

    if (!_av_player_controller) {
        _av_player_controller = [AVPlayerViewController new];
    }
    _av_player_controller.view.backgroundColor = [UIColor blackColor];
    _av_player_controller.view.frame = self.view.bounds;
    _av_player_controller.view.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self addChildViewController:_av_player_controller];
    [self.view addSubview:_av_player_controller.view];
    [_av_player_controller didMoveToParentViewController:self];
    _av_player_controller.view.userInteractionEnabled = YES;
}

-(AVPlayer*)player {
    return _av_player_controller.player;
}

-(void)setPlayer:(AVPlayer*)player {
    _av_player_controller.player = player;
}

-(void)setDelegate:(id<AVPlayerViewControllerDelegate>)delegate {
    _delegate = delegate;
    if (!_av_player_controller) {
        _av_player_controller = [AVPlayerViewController new];
    }
    _av_player_controller.delegate = delegate;
}

-(void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self setupSkipOpeningButton];
}

-(void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (self.skip_opening_button) {
        [self.view bringSubviewToFront:self.skip_opening_button];
    }
}

-(void)setupSkipOpeningButton {
    if (self.skip_opening_button) {
        [self.view bringSubviewToFront:self.skip_opening_button];
        return;
    }
    UIButton* button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration* config = [UIButtonConfiguration plainButtonConfiguration];
    config.image = [UIImage systemImageNamed:@"goforward" withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:14 weight:UIImageSymbolWeightSemibold]];
    config.title = NSLocalizedString(@"app.player.skip_opening", @"");
    config.imagePadding = 6;
    config.imagePlacement = NSDirectionalRectEdgeLeading;
    config.baseForegroundColor = [UIColor whiteColor];
    config.background.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.65];
    config.background.cornerRadius = 19;
    config.contentInsets = NSDirectionalEdgeInsetsMake(8, 12, 8, 12);
    config.titleTextAttributesTransformer = ^NSDictionary<NSAttributedStringKey,id>*(NSDictionary<NSAttributedStringKey,id>* incoming) {
        NSMutableDictionary* outgoing = [incoming mutableCopy];
        outgoing[NSFontAttributeName] = [UIFont systemFontOfSize:14 weight:UIFontWeightSemibold];
        return outgoing;
    };
    button.configuration = config;
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button addTarget:self action:@selector(onSkipOpeningTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:button];
    [NSLayoutConstraint activateConstraints:@[
        [button.trailingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.trailingAnchor constant:-16],
        [button.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:16]
    ]];
    self.skip_opening_button = button;
    [self.view bringSubviewToFront:button];
}

-(void)onSkipOpeningTapped {
    AVPlayer* player = self.player;
    if (!player) return;
    double current = CMTimeGetSeconds(player.currentTime);
    if (isnan(current) || !isfinite(current) || current < 0.0) current = 0.0;
    double target = current + (double)AniPlayerRewindTimeSeconds();
    AVPlayerItem* item = player.currentItem;
    if (item) {
        double duration = CMTimeGetSeconds(item.duration);
        if (!isnan(duration) && isfinite(duration) && duration > 1.0) {
            target = MIN(target, duration - 1.0);
        }
    }
    target = MAX(0.0, target);
    CMTime seek_time = CMTimeMakeWithSeconds(target, NSEC_PER_SEC);
    [player seekToTime:seek_time toleranceBefore:CMTimeMakeWithSeconds(0.5, NSEC_PER_SEC) toleranceAfter:CMTimeMakeWithSeconds(0.5, NSEC_PER_SEC) completionHandler:^(BOOL finished) {
        if (finished && player.rate == 0.0 && player.timeControlStatus != AVPlayerTimeControlStatusPaused) {
            [player play];
        }
    }];
}

@end

@implementation PlayerController

-(instancetype)init {
    self = [super init];
    
    _release_id = static_cast<anixart::ReleaseID>(-1);
    _source_id = static_cast<anixart::EpisodeSourceID>(-1);
    _source_position = -1;
    _api_proxy = [LibanixartApi sharedInstance];
    [self setupLayout];
    
    return self;
}

-(void)loadStreamsAndAutoPlay:(BOOL)auto_play completion:(void(^)(BOOL errored))completion_handler {
    __block BOOL stream_founded = NO;
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api){
        auto ep_target = self->_api_proxy.api->episodes().get_episode_target(self->_release_id, self->_source_id, static_cast<int32_t>(self->_source_position));
        self->_streams_arr = self->_api_proxy.parsers->extract_info(ep_target->url);
        auto selected_stream = choose_quality(self->_streams_arr, preferred_quality);
        self->_selected_stream_url = [NSURL URLWithString:TO_NSSTRING(selected_stream)];
        stream_founded = !self->_streams_arr.empty();
        return YES;
    } withUICompletion:^{
        completion_handler(!stream_founded);
        if (!stream_founded) {
            UIAlertController* alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"app.player.stream_not_found_error.title", "") message:NSLocalizedString(@"app.player.stream_not_found_error.message", "") preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction* default_action = [UIAlertAction actionWithTitle:NSLocalizedString(@"app.player.stream_not_found_error.default_action.text", "") style:UIAlertActionStyleDefault
               handler:^(UIAlertAction * action) {
                [self->_player_view_controller dismissViewControllerAnimated:YES completion:nil];
            }];
            [alert addAction:default_action];
            [self showViewController:alert];
            return;
        }
        if (auto_play) {
            [self runPlayer];
        }
    }];
}

-(void)playWithReleaseID:(anixart::ReleaseID)release_id sourceID:(anixart::EpisodeSourceID)source_id position:(long)position autoShow:(BOOL)auto_show completion:(void(^)(BOOL errored))completion_handler {
    _release_id = release_id;
    _source_id = source_id;
    _source_position = position;
    
//    _pip_controller = [AVPictureInPictureController alloc] init;
    
    if (_player_view_controller) {
        _player_view_controller.player = nil;
    }
    
    PlayerViewController* player_view_controller = [PlayerViewController new];
    [player_view_controller setDelegate:self];
    player_view_controller.modalPresentationStyle = UIModalPresentationFullScreen;
//    [_pip_controller stopPictureInPicture];
    
    _player_view_controller = player_view_controller;
    
    [_pip_controller setDelegate:self];
    [self loadStreamsAndAutoPlay:YES completion:completion_handler];
    if (auto_show) {
        [self showViewController:player_view_controller];
    }
}

-(void)showAndRunPlayer {
    [self showViewController:_player_view_controller];
    [self runPlayer];
}

-(void)showViewController:(UIViewController*)view_controller {
    UIViewController* top_view_controller = [[[[UIApplication sharedApplication] delegate] window] rootViewController]; // should be MainTabBarController
    [top_view_controller presentViewController:view_controller animated:NO completion:nil];
}

-(void)playWithURL:(NSURL*)url {
    _selected_stream_url = url;
    [self runPlayer];
}

-(void)runPlayer {
    _player_view_controller.player = [AVPlayer playerWithURL:_selected_stream_url];
    [_player_view_controller setupSkipOpeningButton];
    AVURLAsset* asset = (AVURLAsset*)_player_view_controller.player.currentItem.asset;
    [_player_view_controller.player play];
    
    _player_view_controller.view.backgroundColor = [UIColor blackColor];
    
    AVMutableMetadataItem* title = [AVMutableMetadataItem new];
    title.identifier = AVMetadataCommonIdentifierTitle;
    title.value = @"YO";
    title.extendedLanguageTag = @"und";
    AVMutableMetadataItem* desc = [AVMutableMetadataItem new];
    desc.identifier = AVMetadataCommonIdentifierArtist;
    desc.value = @"HO";
    desc.extendedLanguageTag = @"und";
    _player_view_controller.player.currentItem.externalMetadata = @[
        title,
        desc
    ];
}

-(void)setupLayout {
//    _player_view_controller.view.backgroundColor = [AppColorProvider backgroundColor];
}

-(AVPlayerViewController*)getPlayer {
    return _player_view_controller.av_player_controller;
}

+(instancetype)sharedInstance {
    static PlayerController* sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [PlayerController new];
    });
    return sharedInstance;
}

-(void)playerViewControllerWillStartPictureInPicture:(AVPlayerViewController*)player_view_controller{

}
-(void)playerViewControllerDidStopPictureInPicture:(AVPlayerViewController*)player_view_controller {
    if (!_just_restored_pip) {
        _player_view_controller.player = nil;
    }
    _just_restored_pip = false;
}

-(void)playerViewController:(AVPlayerViewController *)player_view_controller restoreUserInterfaceForPictureInPictureStopWithCompletionHandler:(void (^)(BOOL restored))completion_handler {
    /* cancelled by PlayerController */
    _just_restored_pip = true;
    PlayerViewController* overlay_controller = _player_view_controller;
    if (!overlay_controller || !overlay_controller.player) {
        completion_handler(YES);
        return;
    }
    [self showViewController:overlay_controller];
    completion_handler(YES);
}

@end
