//
//  PlayerViewController.mm
//  anibook
//
//  Custom AniX-style player built on AVPlayerLayer.
//

#import <AVFoundation/AVFoundation.h>
#import <AVKit/AVKit.h>
#import <MediaPlayer/MediaPlayer.h>
#import <CoreMedia/CoreMedia.h>
#import <QuartzCore/QuartzCore.h>
#import <UIKit/UIKit.h>
#import <cmath>
#import <string>
#import <unordered_map>
#import "PlayerViewController.h"
#import "LibanixartApi.h"
#import "StringCvt.h"

static NSString* const kAniPlayerRewindTimeKey = @"selected_player_rewind_time";
static NSString* const kAniPlayerPlaybackSpeedKey = @"selected_player_playback_speed";
static const NSInteger kAniPlayerChromeTag = 7301;

static NSInteger AniPlayerRewindTimeSeconds(void) {
    NSInteger value = [[NSUserDefaults standardUserDefaults] integerForKey:kAniPlayerRewindTimeKey];
    if (value < 5) value = 85;
    return value;
}

static CGFloat AniPlayerStoredPlaybackSpeed(void) {
    double value = [[NSUserDefaults standardUserDefaults] doubleForKey:kAniPlayerPlaybackSpeedKey];
    if (value < 0.25 || value > 3.0) value = 1.0;
    return (CGFloat)value;
}

static void AniPlayerStorePlaybackSpeed(CGFloat speed) {
    [[NSUserDefaults standardUserDefaults] setDouble:speed forKey:kAniPlayerPlaybackSpeedKey];
}

static UIColor* AniPlayerAccentColor(void) {
    return [UIColor colorWithRed:0xf0 / 255.0 green:0x4e / 255.0 blue:0x5c / 255.0 alpha:1.0];
}

static NSString* AniPlayerFormatTime(double seconds) {
    if (!isfinite(seconds) || seconds < 0.0) seconds = 0.0;
    NSInteger total = (NSInteger)llround(seconds);
    NSInteger hours = total / 3600;
    NSInteger minutes = (total % 3600) / 60;
    NSInteger secs = total % 60;
    if (hours > 0) {
        return [NSString stringWithFormat:@"%ld:%02ld:%02ld", (long)hours, (long)minutes, (long)secs];
    }
    return [NSString stringWithFormat:@"%02ld:%02ld", (long)minutes, (long)secs];
}

static UIButtonConfiguration* AniPlayerPillConfiguration(NSString* title, NSString* symbol) {
    UIButtonConfiguration* config = [UIButtonConfiguration plainButtonConfiguration];
    if (symbol.length > 0) {
        config.image = [UIImage systemImageNamed:symbol withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:13 weight:UIImageSymbolWeightSemibold]];
        config.imagePadding = 5;
        config.imagePlacement = NSDirectionalRectEdgeLeading;
    }
    config.title = title;
    config.titleLineBreakMode = NSLineBreakByTruncatingTail;
    config.baseForegroundColor = [UIColor whiteColor];
    config.background.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.65];
    config.background.cornerRadius = 18;
    config.contentInsets = NSDirectionalEdgeInsetsMake(7, 10, 7, 10);
    config.titleTextAttributesTransformer = ^NSDictionary<NSAttributedStringKey, id>*(NSDictionary<NSAttributedStringKey, id>* incoming) {
        NSMutableDictionary* outgoing = [incoming mutableCopy];
        outgoing[NSFontAttributeName] = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        return outgoing;
    };
    return config;
}

static UIButton* AniPlayerPillButton(NSString* title, NSString* symbol) {
    UIButton* button = [UIButton buttonWithType:UIButtonTypeSystem];
    button.configuration = AniPlayerPillConfiguration(title, symbol);
    return button;
}

static void AniPlayerSetPillTitle(UIButton* button, NSString* title) {
    if (!button) return;
    UIButtonConfiguration* config = button.configuration;
    config.title = title;
    button.configuration = config;
}

static UIButton* AniPlayerRoundButton(NSString* symbol, CGFloat size) {
    UIButton* button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration* config = [UIButtonConfiguration plainButtonConfiguration];
    config.image = [UIImage systemImageNamed:symbol withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:size * 0.42 weight:UIImageSymbolWeightSemibold]];
    config.baseForegroundColor = [UIColor whiteColor];
    config.background.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.5];
    config.background.cornerRadius = size / 2.0;
    config.contentInsets = NSDirectionalEdgeInsetsMake(0, 0, 0, 0);
    button.configuration = config;
    button.translatesAutoresizingMaskIntoConstraints = NO;
    [button.widthAnchor constraintEqualToConstant:size].active = YES;
    [button.heightAnchor constraintEqualToConstant:size].active = YES;
    return button;
}

static void AniPlayerSetRoundSymbol(UIButton* button, NSString* symbol, CGFloat point_size) {
    if (!button) return;
    UIButtonConfiguration* config = button.configuration;
    config.image = [UIImage systemImageNamed:symbol withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:point_size weight:UIImageSymbolWeightBold]];
    button.configuration = config;
}

typedef NS_ENUM(NSInteger, AniPlayerPanMode) {
    AniPlayerPanModeNone = 0,
    AniPlayerPanModeSeek = 1,
    AniPlayerPanModeBrightness = 2,
    AniPlayerPanModeVolume = 3
};

@interface AniPlayerSurfaceView : UIView
@property(nonatomic, readonly) AVPlayerLayer* playerLayer;
@end

@implementation AniPlayerSurfaceView

+(Class)layerClass {
    return [AVPlayerLayer class];
}

-(AVPlayerLayer*)playerLayer {
    return (AVPlayerLayer*)self.layer;
}

@end

@interface PlayerViewController : UIViewController <UIGestureRecognizerDelegate, AVPictureInPictureControllerDelegate>
@property(nonatomic, strong) AVPlayer* player;
@property(nonatomic, copy) NSDictionary<NSString*, NSString*>* quality_urls;
@property(nonatomic, copy) NSString* current_quality;
@property(nonatomic, copy) void (^on_close)(void);
-(void)closePlayer;
@end

@interface PlayerViewController () {
@public
    id _time_observer;
    BOOL _observing_player;
    BOOL _controls_visible;
    BOOL _is_seeking;
    BOOL _did_finish;
    NSInteger _hide_generation;
    NSInteger _feedback_generation;
    CGFloat _playback_speed;
    AniPlayerPanMode _pan_mode;
    double _pan_seek_target;
    float _pan_initial_brightness;
    float _pan_initial_volume;
    BOOL _was_playing_before_hold;
}
@property(nonatomic, strong) AniPlayerSurfaceView* surface;
@property(nonatomic, strong) UIView* top_bar;
@property(nonatomic, strong) UIView* bottom_bar;
@property(nonatomic, strong) UIStackView* top_right_stack;
@property(nonatomic, strong) UIButton* close_button;
@property(nonatomic, strong) UIButton* quality_button;
@property(nonatomic, strong) UIButton* speed_button;
@property(nonatomic, strong) UIButton* pip_button;
@property(nonatomic, strong) UIButton* play_button;
@property(nonatomic, strong) UIButton* skip_opening_button;
@property(nonatomic, strong) UISlider* progress_slider;
@property(nonatomic, strong) UILabel* time_label;
@property(nonatomic, strong) UILabel* duration_label;
@property(nonatomic, strong) UILabel* feedback_label;
@property(nonatomic, strong) UIActivityIndicatorView* spinner;
@property(nonatomic, copy) NSArray<UIView*>* chrome_views;
@property(nonatomic, strong) AVPictureInPictureController* pip_controller;
@end

@implementation PlayerViewController

-(instancetype)init {
    self = [super init];
    if (self) {
        _playback_speed = AniPlayerStoredPlaybackSpeed();
        _pan_mode = AniPlayerPanModeNone;
    }
    return self;
}

-(void)dealloc {
    [self detachPlayer];
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

-(BOOL)prefersStatusBarHidden {
    return YES;
}

-(BOOL)prefersHomeIndicatorAutoHidden {
    return YES;
}

-(UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskAllButUpsideDown;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];
    self.modalPresentationCapturesStatusBarAppearance = YES;

    self.surface = [AniPlayerSurfaceView new];
    self.surface.translatesAutoresizingMaskIntoConstraints = NO;
    self.surface.playerLayer.videoGravity = AVLayerVideoGravityResizeAspect;
    self.surface.playerLayer.backgroundColor = [UIColor blackColor].CGColor;
    [self.view addSubview:self.surface];
    [NSLayoutConstraint activateConstraints:@[
        [self.surface.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [self.surface.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [self.surface.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [self.surface.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];

    [self setupAudioSession];
    [self setupControls];
    [self setupGestures];
    [self setupPiP];

    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onItemFinished:) name:AVPlayerItemDidPlayToEndTimeNotification object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(onItemFailed:) name:AVPlayerItemFailedToPlayToEndTimeNotification object:nil];

    [self reloadControlMenus];
    [self updatePlayButton];
    [self showControlsTemporarily];

    if (self.player) {
        [self attachPlayer:self.player];
    }
}

-(void)setupAudioSession {
    NSError* error = nil;
    AVAudioSession* session = [AVAudioSession sharedInstance];
    [session setCategory:AVAudioSessionCategoryPlayback error:&error];
    [session setActive:YES error:&error];
}

-(void)setupControls {
    self.top_bar = [UIView new];
    self.top_bar.tag = kAniPlayerChromeTag;
    self.top_bar.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.top_bar];

    self.close_button = AniPlayerRoundButton(@"xmark", 40);
    [self.close_button addTarget:self action:@selector(onCloseTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.top_bar addSubview:self.close_button];

    self.quality_button = AniPlayerPillButton(@"", nil);
    self.quality_button.showsMenuAsPrimaryAction = YES;
    self.quality_button.hidden = YES;

    self.speed_button = AniPlayerPillButton(@"1.0×", nil);
    self.speed_button.showsMenuAsPrimaryAction = YES;

    self.pip_button = AniPlayerRoundButton(@"pip.enter", 40);
    [self.pip_button addTarget:self action:@selector(onPiPTapped) forControlEvents:UIControlEventTouchUpInside];

    self.top_right_stack = [UIStackView new];
    self.top_right_stack.axis = UILayoutConstraintAxisHorizontal;
    self.top_right_stack.alignment = UIStackViewAlignmentCenter;
    self.top_right_stack.spacing = 8;
    self.top_right_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.top_right_stack addArrangedSubview:self.quality_button];
    [self.top_right_stack addArrangedSubview:self.speed_button];
    [self.top_right_stack addArrangedSubview:self.pip_button];
    [self.top_bar addSubview:self.top_right_stack];

    self.bottom_bar = [UIView new];
    self.bottom_bar.tag = kAniPlayerChromeTag;
    self.bottom_bar.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.bottom_bar];

    self.progress_slider = [UISlider new];
    self.progress_slider.translatesAutoresizingMaskIntoConstraints = NO;
    self.progress_slider.minimumValue = 0.0;
    self.progress_slider.maximumValue = 1.0;
    self.progress_slider.value = 0.0;
    self.progress_slider.minimumTrackTintColor = [UIColor whiteColor];
    self.progress_slider.maximumTrackTintColor = [UIColor colorWithWhite:1.0 alpha:0.35];
    self.progress_slider.thumbTintColor = [UIColor whiteColor];
    [self.progress_slider addTarget:self action:@selector(onSliderValueChanged:) forControlEvents:UIControlEventValueChanged];
    [self.progress_slider addTarget:self action:@selector(onSliderTouchEnded:) forControlEvents:UIControlEventTouchUpInside | UIControlEventTouchUpOutside | UIControlEventTouchCancel];
    [self.bottom_bar addSubview:self.progress_slider];

    UIFont* time_font = [UIFont monospacedDigitSystemFontOfSize:12 weight:UIFontWeightMedium];
    self.time_label = [UILabel new];
    self.time_label.font = time_font;
    self.time_label.textColor = [UIColor whiteColor];
    self.time_label.text = @"--:--";
    self.time_label.translatesAutoresizingMaskIntoConstraints = NO;
    [self.bottom_bar addSubview:self.time_label];

    self.duration_label = [UILabel new];
    self.duration_label.font = time_font;
    self.duration_label.textColor = [UIColor colorWithWhite:1.0 alpha:0.8];
    self.duration_label.text = @"--:--";
    self.duration_label.textAlignment = NSTextAlignmentRight;
    self.duration_label.translatesAutoresizingMaskIntoConstraints = NO;
    [self.bottom_bar addSubview:self.duration_label];

    self.play_button = AniPlayerRoundButton(@"play.fill", 76);
    self.play_button.tag = kAniPlayerChromeTag;
    AniPlayerSetRoundSymbol(self.play_button, @"play.fill", 30);
    [self.play_button addTarget:self action:@selector(onPlayPauseTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.play_button];

    self.skip_opening_button = AniPlayerPillButton(NSLocalizedString(@"app.player.skip_opening", @""), @"goforward");
    self.skip_opening_button.tag = kAniPlayerChromeTag;
    self.skip_opening_button.translatesAutoresizingMaskIntoConstraints = NO;
    [self.skip_opening_button addTarget:self action:@selector(onSkipOpeningTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.skip_opening_button];

    self.feedback_label = [UILabel new];
    self.feedback_label.textAlignment = NSTextAlignmentCenter;
    self.feedback_label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    self.feedback_label.textColor = [UIColor whiteColor];
    self.feedback_label.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.7];
    self.feedback_label.layer.cornerRadius = 13;
    self.feedback_label.layer.masksToBounds = YES;
    self.feedback_label.numberOfLines = 1;
    self.feedback_label.adjustsFontSizeToFitWidth = YES;
    self.feedback_label.minimumScaleFactor = 0.75;
    self.feedback_label.userInteractionEnabled = NO;
    self.feedback_label.hidden = YES;
    self.feedback_label.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.feedback_label];

    self.spinner = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    self.spinner.color = [UIColor whiteColor];
    self.spinner.hidesWhenStopped = YES;
    self.spinner.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.spinner];

    [NSLayoutConstraint activateConstraints:@[
        [self.top_bar.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:8],
        [self.top_bar.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor constant:12],
        [self.top_bar.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor constant:-12],
        [self.top_bar.heightAnchor constraintEqualToConstant:40],

        [self.close_button.leadingAnchor constraintEqualToAnchor:self.top_bar.leadingAnchor],
        [self.close_button.centerYAnchor constraintEqualToAnchor:self.top_bar.centerYAnchor],

        [self.top_right_stack.trailingAnchor constraintEqualToAnchor:self.top_bar.trailingAnchor],
        [self.top_right_stack.centerYAnchor constraintEqualToAnchor:self.top_bar.centerYAnchor],
        [self.top_right_stack.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.close_button.trailingAnchor constant:8],
        [self.top_right_stack.topAnchor constraintGreaterThanOrEqualToAnchor:self.top_bar.topAnchor],
        [self.top_right_stack.bottomAnchor constraintLessThanOrEqualToAnchor:self.top_bar.bottomAnchor],

        [self.bottom_bar.leadingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.leadingAnchor constant:16],
        [self.bottom_bar.trailingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.trailingAnchor constant:-16],
        [self.bottom_bar.bottomAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.bottomAnchor constant:-8],
        [self.bottom_bar.heightAnchor constraintEqualToConstant:62],

        [self.progress_slider.topAnchor constraintEqualToAnchor:self.bottom_bar.topAnchor],
        [self.progress_slider.leadingAnchor constraintEqualToAnchor:self.bottom_bar.leadingAnchor],
        [self.progress_slider.trailingAnchor constraintEqualToAnchor:self.bottom_bar.trailingAnchor],

        [self.time_label.topAnchor constraintEqualToAnchor:self.progress_slider.bottomAnchor constant:2],
        [self.time_label.leadingAnchor constraintEqualToAnchor:self.bottom_bar.leadingAnchor],
        [self.duration_label.topAnchor constraintEqualToAnchor:self.progress_slider.bottomAnchor constant:2],
        [self.duration_label.trailingAnchor constraintEqualToAnchor:self.bottom_bar.trailingAnchor],

        [self.play_button.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.play_button.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],

        [self.skip_opening_button.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.skip_opening_button.bottomAnchor constraintEqualToAnchor:self.bottom_bar.topAnchor constant:-16],

        [self.feedback_label.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.feedback_label.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor constant:-88],
        [self.feedback_label.widthAnchor constraintGreaterThanOrEqualToConstant:140],
        [self.feedback_label.widthAnchor constraintLessThanOrEqualToConstant:290],
        [self.feedback_label.heightAnchor constraintEqualToConstant:44],

        [self.spinner.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [self.spinner.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor]
    ]];

    self.chrome_views = @[self.top_bar, self.bottom_bar, self.play_button, self.skip_opening_button];
}

#pragma mark - Player lifecycle

-(void)setPlayer:(AVPlayer*)player {
    if (_player == player) {
        if (player && self.isViewLoaded) [self attachPlayer:player];
        return;
    }
    [self detachPlayer];
    _player = player;
    _did_finish = NO;
    if (self.isViewLoaded && player) {
        [self attachPlayer:player];
    }
}

-(void)attachPlayer:(AVPlayer*)player {
    if (!player || !self.isViewLoaded) return;
    [self detachPlayer];
    self.surface.playerLayer.player = player;
    _playback_speed = AniPlayerStoredPlaybackSpeed();
    __weak PlayerViewController* weak_self = self;
    _time_observer = [player addPeriodicTimeObserverForInterval:CMTimeMakeWithSeconds(0.25, NSEC_PER_SEC) queue:dispatch_get_main_queue() usingBlock:^(CMTime time) {
        [weak_self syncProgress];
    }];
    [player addObserver:self forKeyPath:@"timeControlStatus" options:NSKeyValueObservingOptionNew context:nil];
    _observing_player = YES;
    [self reloadControlMenus];
    [self syncProgress];
    [player playImmediatelyAtRate:_playback_speed];
    [self updatePlayButton];
    [self showControlsTemporarily];
}

-(void)detachPlayer {
    AVPlayer* player = _player;
    if (player) {
        if (_time_observer) {
            [player removeTimeObserver:_time_observer];
            _time_observer = nil;
        }
        if (_observing_player) {
            [player removeObserver:self forKeyPath:@"timeControlStatus"];
            _observing_player = NO;
        }
    }
    if (self.isViewLoaded) {
        self.surface.playerLayer.player = nil;
    }
}

-(void)observeValueForKeyPath:(NSString*)key_path ofObject:(id)object change:(NSDictionary<NSKeyValueChangeKey, id>*)change context:(void*)context {
    if ([key_path isEqualToString:@"timeControlStatus"]) {
        __weak PlayerViewController* weak_self = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            [weak_self syncProgress];
        });
        return;
    }
    [super observeValueForKeyPath:key_path ofObject:object change:change context:context];
}

-(void)syncProgress {
    AVPlayer* player = self.player;
    if (!player) return;
    AVPlayerItem* item = player.currentItem;
    double duration = item ? CMTimeGetSeconds(item.duration) : 0.0;
    double current = CMTimeGetSeconds(player.currentTime);
    if (!isfinite(current) || current < 0.0) current = 0.0;
    BOOL valid_duration = isfinite(duration) && duration > 0.5;
    if (!_is_seeking) {
        if (valid_duration) {
            self.progress_slider.maximumValue = (float)duration;
            self.progress_slider.value = (float)MIN(MAX(current, 0.0), duration);
            self.time_label.text = AniPlayerFormatTime(current);
            self.duration_label.text = AniPlayerFormatTime(duration);
        } else {
            self.progress_slider.maximumValue = 1.0;
            self.progress_slider.value = 0.0;
            self.time_label.text = AniPlayerFormatTime(current);
            self.duration_label.text = @"--:--";
        }
    }
    BOOL is_loading = player.timeControlStatus == AVPlayerTimeControlStatusWaitingToPlayAtSpecifiedRate;
    if (item && item.status == AVPlayerItemStatusUnknown && player.rate > 0.0) {
        is_loading = YES;
    }
    if (is_loading) {
        [self.spinner startAnimating];
    } else {
        [self.spinner stopAnimating];
    }
    [self updatePlayButton];
}

-(void)updatePlayButton {
    if (!self.play_button) return;
    AVPlayer* player = self.player;
    NSString* symbol = @"play.fill";
    if (_did_finish) {
        symbol = @"arrow.counterclockwise";
    } else if (player && (player.rate > 0.0 || player.timeControlStatus == AVPlayerTimeControlStatusPlaying)) {
        symbol = @"pause.fill";
    }
    AniPlayerSetRoundSymbol(self.play_button, symbol, 30);
}

-(void)onItemFinished:(NSNotification*)notification {
    if (notification.object != self.player.currentItem) return;
    _did_finish = YES;
    [self updatePlayButton];
    [self showControlsTemporarily];
}

-(void)onItemFailed:(NSNotification*)notification {
    if (notification.object != self.player.currentItem) return;
    [self.spinner stopAnimating];
    [self showFeedback:NSLocalizedString(@"app.player.stream_not_found_error.title", @"") autoHide:2.0];
}

#pragma mark - Controls visibility & feedback

-(void)showControlsTemporarily {
    _controls_visible = YES;
    for (UIView* view in self.chrome_views) {
        view.alpha = 1.0;
    }
    [self scheduleHideControls];
}

-(void)hideControls {
    _hide_generation += 1;
    _controls_visible = NO;
    for (UIView* view in self.chrome_views) {
        view.alpha = 0.0;
    }
}

-(void)scheduleHideControls {
    _hide_generation += 1;
    NSInteger generation = _hide_generation;
    __weak PlayerViewController* weak_self = self;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(3.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        PlayerViewController* strong_self = weak_self;
        if (!strong_self || strong_self->_hide_generation != generation) return;
        if (strong_self->_is_seeking || strong_self->_pan_mode != AniPlayerPanModeNone) return;
        AVPlayer* player = strong_self.player;
        if (player && player.rate > 0.0) {
            [strong_self hideControls];
        }
    });
}

-(void)showFeedback:(NSString*)text autoHide:(NSTimeInterval)delay {
    if (!self.feedback_label) return;
    self.feedback_generation += 1;
    NSInteger generation = self.feedback_generation;
    self.feedback_label.text = text;
    self.feedback_label.hidden = NO;
    [self.view bringSubviewToFront:self.feedback_label];
    if (delay > 0.0) {
        __weak PlayerViewController* weak_self = self;
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(delay * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            PlayerViewController* strong_self = weak_self;
            if (strong_self && strong_self.feedback_generation == generation) {
                strong_self.feedback_label.hidden = YES;
            }
        });
    }
}

#pragma mark - Menus

-(NSString*)displayQuality:(NSString*)quality {
    if (quality.length == 0) return @"";
    if ([quality.lowercaseString hasSuffix:@"p"]) return quality;
    return [quality stringByAppendingString:@"p"];
}

-(NSString*)speedTitle:(CGFloat)speed {
    if (fabs(speed - round(speed)) < 0.001) {
        return [NSString stringWithFormat:@"%.0f×", speed];
    }
    if (fabs(speed * 10.0 - round(speed * 10.0)) < 0.001) {
        return [NSString stringWithFormat:@"%.1f×", speed];
    }
    return [NSString stringWithFormat:@"%.2f×", speed];
}

-(void)reloadControlMenus {
    if (!self.speed_button) return;

    if (self.quality_urls.count > 1) {
        self.quality_button.hidden = NO;
        AniPlayerSetPillTitle(self.quality_button, [self displayQuality:self.current_quality]);
        NSArray<NSString*>* keys = [self.quality_urls.allKeys sortedArrayUsingComparator:^NSComparisonResult(NSString* a, NSString* b) {
            NSInteger ia = a.integerValue;
            NSInteger ib = b.integerValue;
            if (ia < ib) return NSOrderedDescending;
            if (ia > ib) return NSOrderedAscending;
            return [a compare:b];
        }];
        __weak PlayerViewController* weak_self = self;
        NSMutableArray<UIMenuElement*>* actions = [NSMutableArray array];
        for (NSString* key in keys) {
            UIAction* action = [UIAction actionWithTitle:[self displayQuality:key] image:nil identifier:nil handler:^(__kindof UIAction* selected_action) {
                PlayerViewController* strong_self = weak_self;
                if (strong_self) [strong_self selectQuality:key];
            }];
            action.state = [key isEqualToString:self.current_quality] ? UIMenuElementStateOn : UIMenuElementStateOff;
            [actions addObject:action];
        }
        self.quality_button.menu = [UIMenu menuWithTitle:NSLocalizedString(@"app.player.quality", @"") children:actions];
    } else {
        self.quality_button.hidden = YES;
        self.quality_button.menu = nil;
    }

    AniPlayerSetPillTitle(self.speed_button, [self speedTitle:_playback_speed]);
    NSArray<NSNumber*>* speeds = @[@0.5, @0.75, @1.0, @1.25, @1.5, @2.0];
    __weak PlayerViewController* weak_self = self;
    NSMutableArray<UIMenuElement*>* actions = [NSMutableArray array];
    for (NSNumber* speed_number in speeds) {
        CGFloat speed = speed_number.doubleValue;
        UIAction* action = [UIAction actionWithTitle:[self speedTitle:speed] image:nil identifier:nil handler:^(__kindof UIAction* selected_action) {
            PlayerViewController* strong_self = weak_self;
            if (strong_self) [strong_self selectSpeed:speed];
        }];
        action.state = fabs(speed - _playback_speed) < 0.001 ? UIMenuElementStateOn : UIMenuElementStateOff;
        [actions addObject:action];
    }
    self.speed_button.menu = [UIMenu menuWithTitle:NSLocalizedString(@"app.player.speed", @"") children:actions];
}

-(void)selectSpeed:(CGFloat)speed {
    _playback_speed = speed;
    AniPlayerStorePlaybackSpeed(speed);
    [self reloadControlMenus];
    AVPlayer* player = self.player;
    if (player && player.rate > 0.0) {
        [player playImmediatelyAtRate:speed];
    }
    [self showFeedback:[NSString stringWithFormat:NSLocalizedString(@"app.player.speed_feedback", @""), [self speedTitle:speed]] autoHide:1.0];
    [self scheduleHideControls];
}

-(void)selectQuality:(NSString*)quality {
    if (quality.length == 0 || [quality isEqualToString:self.current_quality]) return;
    NSString* url_string = self.quality_urls[quality];
    if (url_string.length == 0) return;
    self.current_quality = quality;
    [self reloadControlMenus];

    AVPlayer* player = self.player;
    if (!player) return;
    CMTime current_time = player.currentTime;
    BOOL was_playing = player.rate > 0.0 || player.timeControlStatus == AVPlayerTimeControlStatusPlaying;
    AVPlayerItem* item = [AVPlayerItem playerItemWithURL:[NSURL URLWithString:url_string]];
    [player replaceCurrentItemWithPlayerItem:item];
    _did_finish = NO;
    if (CMTIME_IS_NUMERIC(current_time) && CMTimeGetSeconds(current_time) > 0.0) {
        [player seekToTime:current_time toleranceBefore:CMTimeMakeWithSeconds(0.5, NSEC_PER_SEC) toleranceAfter:CMTimeMakeWithSeconds(0.5, NSEC_PER_SEC)];
    }
    if (was_playing) {
        [player playImmediatelyAtRate:_playback_speed];
    }
    [self showFeedback:[NSString stringWithFormat:NSLocalizedString(@"app.player.quality_feedback", @""), [self displayQuality:quality]] autoHide:1.0];
    [self showControlsTemporarily];
}

#pragma mark - Playback & seeking

-(void)onPlayPauseTapped {
    AVPlayer* player = self.player;
    if (!player) return;
    if (_did_finish) {
        _did_finish = NO;
        [self seekPlayerToSeconds:0.0];
        [player playImmediatelyAtRate:_playback_speed];
    } else if (player.rate > 0.0 || player.timeControlStatus == AVPlayerTimeControlStatusPlaying) {
        [player pause];
    } else {
        [player playImmediatelyAtRate:_playback_speed];
    }
    [self updatePlayButton];
    [self showControlsTemporarily];
}

-(double)clampedTargetForSeconds:(double)seconds {
    double target = seconds;
    if (!isfinite(target)) target = 0.0;
    AVPlayerItem* item = self.player.currentItem;
    if (item) {
        double duration = CMTimeGetSeconds(item.duration);
        if (isfinite(duration) && duration > 1.0) {
            target = MIN(target, duration - 1.0);
        }
    }
    return MAX(0.0, target);
}

-(void)seekPlayerToSeconds:(double)target {
    AVPlayer* player = self.player;
    if (!player) return;
    target = [self clampedTargetForSeconds:target];
    BOOL was_playing = player.rate > 0.0 || player.timeControlStatus == AVPlayerTimeControlStatusPlaying;
    _did_finish = NO;
    __weak PlayerViewController* weak_self = self;
    [player seekToTime:CMTimeMakeWithSeconds(target, NSEC_PER_SEC)
        toleranceBefore:CMTimeMakeWithSeconds(0.3, NSEC_PER_SEC)
         toleranceAfter:CMTimeMakeWithSeconds(0.3, NSEC_PER_SEC)
      completionHandler:^(BOOL finished) {
        PlayerViewController* strong_self = weak_self;
        if (!strong_self || !finished) return;
        AVPlayer* strong_player = strong_self.player;
        if (was_playing && strong_player) {
            [strong_player playImmediatelyAtRate:strong_self->_playback_speed];
        }
        [strong_self syncProgress];
    }];
    self.time_label.text = AniPlayerFormatTime(target);
    if (!_is_seeking) {
        self.progress_slider.value = (float)target;
    }
}

-(void)onSkipOpeningTapped {
    AVPlayer* player = self.player;
    if (!player) return;
    double current = CMTimeGetSeconds(player.currentTime);
    if (!isfinite(current) || current < 0.0) current = 0.0;
    double target = [self clampedTargetForSeconds:current + (double)AniPlayerRewindTimeSeconds()];
    [self seekPlayerToSeconds:target];
    [self showFeedback:AniPlayerFormatTime(target) autoHide:0.8];
    [self scheduleHideControls];
}

#pragma mark - Progress slider

-(void)onSliderValueChanged:(UISlider*)slider {
    _is_seeking = YES;
    self.time_label.text = AniPlayerFormatTime(slider.value);
    [self showControlsTemporarily];
}

-(void)onSliderTouchEnded:(UISlider*)slider {
    if (!_is_seeking) return;
    _is_seeking = NO;
    double target = slider.value;
    [self seekPlayerToSeconds:target];
    [self showFeedback:AniPlayerFormatTime(target) autoHide:0.8];
    [self scheduleHideControls];
}

#pragma mark - Gestures

-(void)setupGestures {
    UITapGestureRecognizer* single_tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onSingleTap:)];
    single_tap.cancelsTouchesInView = NO;
    single_tap.delegate = self;
    [self.view addGestureRecognizer:single_tap];

    UITapGestureRecognizer* double_tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onDoubleTap:)];
    double_tap.numberOfTapsRequired = 2;
    double_tap.cancelsTouchesInView = NO;
    double_tap.delegate = self;
    [self.view addGestureRecognizer:double_tap];
    [single_tap requireGestureRecognizerToFail:double_tap];

    UILongPressGestureRecognizer* long_press = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(onLongPress:)];
    long_press.minimumPressDuration = 0.5;
    long_press.cancelsTouchesInView = NO;
    long_press.delegate = self;
    [self.view addGestureRecognizer:long_press];

    UIPanGestureRecognizer* pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(onPan:)];
    pan.maximumNumberOfTouches = 1;
    pan.cancelsTouchesInView = NO;
    pan.delegate = self;
    [self.view addGestureRecognizer:pan];
}

-(BOOL)gestureRecognizer:(UIGestureRecognizer*)gesture_recognizer shouldReceiveTouch:(UITouch*)touch {
    UIView* view = touch.view;
    while (view && view != self.view) {
        if ([view isKindOfClass:UIControl.class]) return NO;
        if (view.tag == kAniPlayerChromeTag) return NO;
        view = view.superview;
    }
    return YES;
}

-(BOOL)gestureRecognizer:(UIGestureRecognizer*)gesture_recognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer*)other_gesture_recognizer {
    return YES;
}

-(void)onSingleTap:(UITapGestureRecognizer*)tap {
    if (tap.state != UIGestureRecognizerStateEnded) return;
    if (_controls_visible) {
        [self hideControls];
    } else {
        [self showControlsTemporarily];
    }
}

-(NSString*)seekFeedbackTextForDelta:(double)delta target:(double)target {
    long seconds = (long)llround(fabs(delta));
    NSString* delta_text;
    if (delta >= 0.0) {
        delta_text = [NSString stringWithFormat:NSLocalizedString(@"app.player.seek_forward", @""), seconds];
    } else {
        delta_text = [NSString stringWithFormat:NSLocalizedString(@"app.player.seek_backward", @""), seconds];
    }
    return [NSString stringWithFormat:@"%@ · %@", AniPlayerFormatTime(target), delta_text];
}

-(void)onDoubleTap:(UITapGestureRecognizer*)tap {
    AVPlayer* player = self.player;
    if (!player || tap.state != UIGestureRecognizerStateEnded) return;
    CGPoint location = [tap locationInView:self.view];
    double delta = location.x < self.view.bounds.size.width / 2.0 ? -10.0 : 10.0;
    double current = CMTimeGetSeconds(player.currentTime);
    if (!isfinite(current) || current < 0.0) current = 0.0;
    double target = [self clampedTargetForSeconds:current + delta];
    [self seekPlayerToSeconds:target];
    [self showFeedback:[self seekFeedbackTextForDelta:(target - current) target:target] autoHide:1.0];
    [self scheduleHideControls];
}

-(void)onLongPress:(UILongPressGestureRecognizer*)press {
    AVPlayer* player = self.player;
    if (!player) return;
    if (press.state == UIGestureRecognizerStateBegan) {
        if (player.rate > 0.0) {
            _was_playing_before_hold = YES;
            [player playImmediatelyAtRate:2.0];
            [self showFeedback:[NSString stringWithFormat:NSLocalizedString(@"app.player.speed_feedback", @""), [self speedTitle:2.0]] autoHide:0.0];
            [self updatePlayButton];
        }
    } else if (press.state == UIGestureRecognizerStateEnded || press.state == UIGestureRecognizerStateCancelled || press.state == UIGestureRecognizerStateFailed) {
        if (_was_playing_before_hold) {
            _was_playing_before_hold = NO;
            if (player.rate > 0.0) {
                [player playImmediatelyAtRate:_playback_speed];
            }
            [self updatePlayButton];
            [self showFeedback:[NSString stringWithFormat:NSLocalizedString(@"app.player.speed_feedback", @""), [self speedTitle:_playback_speed]] autoHide:0.6];
        }
    }
}

-(void)onPan:(UIPanGestureRecognizer*)pan {
    AVPlayer* player = self.player;
    CGPoint translation = [pan translationInView:self.view];
    CGPoint location = [pan locationInView:self.view];
    CGFloat view_width = MAX(self.view.bounds.size.width, 1.0);
    CGFloat view_height = MAX(self.view.bounds.size.height, 1.0);

    if (pan.state == UIGestureRecognizerStateBegan) {
        if (!player) return;
        if (fabs(translation.x) >= fabs(translation.y)) {
            _pan_mode = AniPlayerPanModeSeek;
            double current = CMTimeGetSeconds(player.currentTime);
            if (!isfinite(current) || current < 0.0) current = 0.0;
            _pan_seek_target = current;
            [self showFeedback:AniPlayerFormatTime(current) autoHide:0.0];
        } else if (location.x < view_width / 2.0) {
            _pan_mode = AniPlayerPanModeBrightness;
            _pan_initial_brightness = UIScreen.mainScreen.brightness;
            [self showFeedback:[NSString stringWithFormat:@"%@ %d%%", NSLocalizedString(@"app.player.brightness", @""), (int)lroundf(_pan_initial_brightness * 100.0)] autoHide:0.0];
        } else {
            _pan_mode = AniPlayerPanModeVolume;
            _pan_initial_volume = player.volume;
            [self showFeedback:[NSString stringWithFormat:@"%@ %d%%", NSLocalizedString(@"app.player.volume", @""), (int)lroundf(_pan_initial_volume * 100.0)] autoHide:0.0];
        }
        return;
    }

    if (pan.state == UIGestureRecognizerStateChanged) {
        if (!player) return;
        if (_pan_mode == AniPlayerPanModeSeek) {
            double current = CMTimeGetSeconds(player.currentTime);
            if (!isfinite(current) || current < 0.0) current = 0.0;
            double duration = CMTimeGetSeconds(player.currentItem.duration);
            double delta = (translation.x / view_width) * 120.0;
            double target = current + delta;
            if (isfinite(duration) && duration > 1.0) {
                target = MIN(MAX(target, 0.0), duration - 1.0);
            } else {
                target = MAX(target, 0.0);
            }
            _pan_seek_target = target;
            [self showFeedback:[self seekFeedbackTextForDelta:(target - current) target:target] autoHide:0.0];
        } else if (_pan_mode == AniPlayerPanModeBrightness) {
            CGFloat value = _pan_initial_brightness - translation.y / MAX(view_height * 0.55, 1.0);
            value = MIN(MAX(value, 0.0), 1.0);
            UIScreen.mainScreen.brightness = value;
            [self showFeedback:[NSString stringWithFormat:@"%@ %d%%", NSLocalizedString(@"app.player.brightness", @""), (int)lroundf(value * 100.0)] autoHide:0.0];
        } else if (_pan_mode == AniPlayerPanModeVolume) {
            CGFloat value = _pan_initial_volume - translation.y / MAX(view_height * 0.55, 1.0);
            value = MIN(MAX(value, 0.0), 1.0);
            player.volume = (float)value;
            [self showFeedback:[NSString stringWithFormat:@"%@ %d%%", NSLocalizedString(@"app.player.volume", @""), (int)lroundf(value * 100.0)] autoHide:0.0];
        }
        return;
    }

    if (pan.state == UIGestureRecognizerStateEnded || pan.state == UIGestureRecognizerStateCancelled || pan.state == UIGestureRecognizerStateFailed) {
        if (_pan_mode == AniPlayerPanModeSeek && pan.state == UIGestureRecognizerStateEnded && player) {
            double current = CMTimeGetSeconds(player.currentTime);
            if (!isfinite(current) || current < 0.0) current = 0.0;
            double target = [self clampedTargetForSeconds:_pan_seek_target];
            [self seekPlayerToSeconds:target];
            [self showFeedback:[self seekFeedbackTextForDelta:(target - current) target:target] autoHide:0.8];
        } else if (self.feedback_label && !self.feedback_label.hidden) {
            self.feedback_generation += 1;
            [self showFeedback:self.feedback_label.text autoHide:0.6];
        }
        _pan_mode = AniPlayerPanModeNone;
        [self scheduleHideControls];
    }
}

#pragma mark - Picture in Picture

-(void)setupPiP {
    if (![AVPictureInPictureController isPictureInPictureSupported]) {
        self.pip_button.hidden = YES;
        return;
    }
    self.pip_controller = [[AVPictureInPictureController alloc] initWithPlayerLayer:self.surface.playerLayer];
    self.pip_controller.delegate = self;
    if (@available(iOS 14.2, *)) {
        self.pip_controller.canStartPictureInPictureAutomaticallyFromInline = YES;
    }
    [self updatePiPButton];
}

-(void)updatePiPButton {
    if (!self.pip_controller || !self.pip_button) return;
    NSString* symbol = self.pip_controller.isPictureInPictureActive ? @"pip.exit" : @"pip.enter";
    AniPlayerSetRoundSymbol(self.pip_button, symbol, 17);
}

-(void)onPiPTapped {
    if (!self.pip_controller) return;
    if (self.pip_controller.isPictureInPictureActive) {
        [self.pip_controller stopPictureInPicture];
    } else if (self.pip_controller.isPictureInPicturePossible) {
        [self.pip_controller startPictureInPicture];
    }
    [self scheduleHideControls];
}

-(void)pictureInPictureControllerDidStartPictureInPicture:(AVPictureInPictureController*)picture_in_picture_controller {
    [self updatePiPButton];
}

-(void)pictureInPictureControllerDidStopPictureInPicture:(AVPictureInPictureController*)picture_in_picture_controller {
    [self updatePiPButton];
}

-(void)pictureInPictureController:(AVPictureInPictureController*)picture_in_picture_controller failedToStartPictureInPictureWithError:(NSError*)error {
    [self updatePiPButton];
}

-(void)pictureInPictureController:(AVPictureInPictureController*)picture_in_picture_controller restoreUserInterfaceForPictureInPictureStopWithCompletionHandler:(void (^)(BOOL restored))completion_handler {
    completion_handler(YES);
}

#pragma mark - Close

-(void)onCloseTapped {
    [self closePlayer];
}

-(void)closePlayer {
    AVPlayer* player = self.player;
    if (self.pip_controller.isPictureInPictureActive) {
        [self.pip_controller stopPictureInPicture];
    }
    [player pause];
    [self detachPlayer];
    self.player = nil;
    void (^close_handler)(void) = self.on_close;
    self.on_close = nil;
    if (close_handler) close_handler();
    [self dismissViewControllerAnimated:YES completion:nil];
}

@end

@interface PlayerController ()
@property(atomic) anixart::ReleaseID release_id;
@property(atomic) anixart::EpisodeSourceID source_id;
@property(atomic) long source_position;
@property(nonatomic, retain) LibanixartApi* api_proxy;
@property(nonatomic) std::unordered_map<std::string, std::string> streams_arr;
@property(nonatomic, retain) NSURL* selected_stream_url;
@property(nonatomic, weak) PlayerViewController* player_view_controller;
@end

static const std::string preferred_quality = "720";

static std::string choose_quality_key(const std::unordered_map<std::string, std::string>& quals, const std::string& preferred) {
    auto preferred_it = quals.find(preferred);
    if (preferred_it != quals.end()) {
        return preferred_it->first;
    }
    long best_quality = -1;
    std::string quality_key;
    for (const auto& [q, u] : quals) {
        long value = 0;
        try {
            value = std::stol(q);
        } catch (...) {
            continue;
        }
        if (value > best_quality) {
            best_quality = value;
            quality_key = q;
        }
    }
    return quality_key;
}

static std::string choose_quality(const std::unordered_map<std::string, std::string>& quals, const std::string& preferred) {
    std::string key = choose_quality_key(quals, preferred);
    if (key.empty()) return {};
    auto it = quals.find(key);
    if (it == quals.end()) return {};
    return it->second;
}

@implementation PlayerController

-(instancetype)init {
    self = [super init];
    _release_id = static_cast<anixart::ReleaseID>(-1);
    _source_id = static_cast<anixart::EpisodeSourceID>(-1);
    _source_position = -1;
    _api_proxy = [LibanixartApi sharedInstance];
    return self;
}

-(void)loadStreamsAndAutoPlay:(BOOL)auto_play completion:(void(^)(BOOL errored))completion_handler {
    __block BOOL stream_founded = NO;
    [_api_proxy performAsyncBlock:^BOOL(anixart::Api* api) {
        auto ep_target = self->_api_proxy.api->episodes().get_episode_target(self->_release_id, self->_source_id, static_cast<int32_t>(self->_source_position));
        self->_streams_arr = self->_api_proxy.parsers->extract_info(ep_target->url);
        auto selected_stream = choose_quality(self->_streams_arr, preferred_quality);
        self->_selected_stream_url = [NSURL URLWithString:TO_NSSTRING(selected_stream)];
        stream_founded = !self->_streams_arr.empty();
        return YES;
    } withUICompletion:^{
        completion_handler(!stream_founded);
        if (!stream_founded) {
            UIAlertController* alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"app.player.stream_not_found_error.title", @"") message:NSLocalizedString(@"app.player.stream_not_found_error.message", @"") preferredStyle:UIAlertControllerStyleAlert];
            UIAlertAction* default_action = [UIAlertAction actionWithTitle:NSLocalizedString(@"app.player.stream_not_found_error.default_action.text", @"") style:UIAlertActionStyleDefault handler:nil];
            [alert addAction:default_action];
            PlayerViewController* player_view_controller = self->_player_view_controller;
            UIViewController* presenter = player_view_controller.presentingViewController;
            if (presenter) {
                [presenter dismissViewControllerAnimated:NO completion:^{
                    [self showViewController:alert];
                }];
            } else {
                [self showViewController:alert];
            }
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

    if (_player_view_controller) {
        _player_view_controller.player = nil;
    }

    PlayerViewController* player_view_controller = [PlayerViewController new];
    player_view_controller.modalPresentationStyle = UIModalPresentationFullScreen;
    _player_view_controller = player_view_controller;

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
    UIViewController* top_view_controller = [[[[UIApplication sharedApplication] delegate] window] rootViewController];
    [top_view_controller presentViewController:view_controller animated:NO completion:nil];
}

-(void)playWithURL:(NSURL*)url {
    _selected_stream_url = url;
    if (!_player_view_controller) {
        PlayerViewController* player_view_controller = [PlayerViewController new];
        player_view_controller.modalPresentationStyle = UIModalPresentationFullScreen;
        _player_view_controller = player_view_controller;
        [self showViewController:player_view_controller];
    }
    [self runPlayer];
}

-(void)runPlayer {
    NSMutableDictionary<NSString*, NSString*>* quality_urls = [NSMutableDictionary dictionary];
    for (const auto& entry : _streams_arr) {
        std::string quality = entry.first;
        std::string url = entry.second;
        quality_urls[TO_NSSTRING(quality)] = TO_NSSTRING(url);
    }
    std::string current_key = choose_quality_key(_streams_arr, preferred_quality);
    _player_view_controller.quality_urls = quality_urls;
    _player_view_controller.current_quality = TO_NSSTRING(current_key);

    AVPlayer* player = [AVPlayer playerWithURL:_selected_stream_url];
    player.automaticallyWaitsToMinimizeStalling = YES;

    AVMutableMetadataItem* title = [AVMutableMetadataItem new];
    title.identifier = AVMetadataCommonIdentifierTitle;
    title.value = @"AniBook";
    title.extendedLanguageTag = @"und";
    AVMutableMetadataItem* desc = [AVMutableMetadataItem new];
    desc.identifier = AVMetadataCommonIdentifierArtist;
    desc.value = @"AniBook Player";
    desc.extendedLanguageTag = @"und";
    player.currentItem.externalMetadata = @[title, desc];

    MPNowPlayingInfoCenter.defaultCenter.nowPlayingInfo = @{
        MPMediaItemPropertyTitle: @"AniBook",
        MPMediaItemPropertyArtist: @"AniBook Player"
    };

    _player_view_controller.player = player;
}

+(instancetype)sharedInstance {
    static PlayerController* sharedInstance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        sharedInstance = [PlayerController new];
    });
    return sharedInstance;
}

@end
