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
static NSString* const kAniPlayerPlaybackSpeedKey = @"selected_player_playback_speed";

static NSInteger AniPlayerRewindTimeSeconds(void) {
    NSInteger value = [[NSUserDefaults standardUserDefaults] integerForKey:kAniPlayerRewindTimeKey];
    if (value < 5) value = 85;
    return value;
}

static CGFloat AniPlayerSavedPlaybackSpeed(void) {
    double value = [[NSUserDefaults standardUserDefaults] doubleForKey:kAniPlayerPlaybackSpeedKey];
    if (value < 0.25 || value > 3.0) value = 1.0;
    return (CGFloat)value;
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

static UIButton* AniPlayerPillButton(NSString* title, NSString* symbol) {
    UIButton* button = [UIButton buttonWithType:UIButtonTypeSystem];
    UIButtonConfiguration* config = [UIButtonConfiguration plainButtonConfiguration];
    if (symbol.length > 0) {
        config.image = [UIImage systemImageNamed:symbol withConfiguration:[UIImageSymbolConfiguration configurationWithPointSize:14 weight:UIImageSymbolWeightSemibold]];
        config.imagePadding = 6;
        config.imagePlacement = NSDirectionalRectEdgeLeading;
    }
    config.title = title;
    config.titleLineBreakMode = NSLineBreakByTruncatingTail;
    config.baseForegroundColor = [UIColor whiteColor];
    config.background.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.65];
    config.background.cornerRadius = 19;
    config.contentInsets = NSDirectionalEdgeInsetsMake(8, 10, 8, 10);
    config.titleTextAttributesTransformer = ^NSDictionary<NSAttributedStringKey,id>*(NSDictionary<NSAttributedStringKey,id>* incoming) {
        NSMutableDictionary* outgoing = [incoming mutableCopy];
        outgoing[NSFontAttributeName] = [UIFont systemFontOfSize:13 weight:UIFontWeightSemibold];
        return outgoing;
    };
    button.configuration = config;
    return button;
}

static void AniPlayerSetPillTitle(UIButton* button, NSString* title) {
    if (!button) return;
    UIButtonConfiguration* config = button.configuration;
    config.title = title;
    button.configuration = config;
}

typedef NS_ENUM(NSInteger, AniPlayerPanMode) {
    AniPlayerPanModeNone = 0,
    AniPlayerPanModeSeek = 1,
    AniPlayerPanModeBrightness = 2,
    AniPlayerPanModeVolume = 3
};

@interface PlayerViewController : UIViewController <UIGestureRecognizerDelegate>
@property(nonatomic, retain) AVPlayerViewController* av_player_controller;
@property(nonatomic, retain) UIButton* skip_opening_button;
@property(nonatomic, retain) UIButton* quality_button;
@property(nonatomic, retain) UIButton* speed_button;
@property(nonatomic, retain) UIStackView* controls_stack;
@property(nonatomic, retain) UILabel* feedback_label;
@property(nonatomic, retain) NSDictionary<NSString*, NSString*>* quality_urls;
@property(nonatomic, copy) NSString* current_quality;
@property(nonatomic) CGFloat playback_speed;
@property(nonatomic, strong) AVPlayer* player;
@property(nonatomic, weak) id<AVPlayerViewControllerDelegate> delegate;
@property(nonatomic) AniPlayerPanMode pan_mode;
@property(nonatomic) double pan_seek_target;
@property(nonatomic) float pan_initial_brightness;
@property(nonatomic) float pan_initial_volume;
@property(nonatomic) BOOL was_playing_before_hold;
@property(nonatomic) NSInteger feedback_generation;
-(void)setDelegate:(id<AVPlayerViewControllerDelegate>)delegate;
-(void)setupSkipOpeningButton;
-(void)applyPlaybackSpeed;
-(void)reloadControlMenus;
-(void)selectQuality:(NSString*)quality;
-(void)selectSpeed:(CGFloat)speed;
-(void)showFeedback:(NSString*)text autoHide:(NSTimeInterval)delay;
-(NSString*)displayQuality:(NSString*)quality;
-(NSString*)speedTitle:(CGFloat)speed;
-(double)clampedTargetForSeconds:(double)seconds;
-(void)seekPlayerToSeconds:(double)target;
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

std::string choose_quality_key(const std::unordered_map<std::string, std::string>& quals, const std::string_view preffered) {
    auto preferred = quals.find(std::string(preffered.data()));
    if (preferred != quals.end()) {
        return preferred->first;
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

std::string choose_quality(const std::unordered_map<std::string, std::string>& quals, const std::string_view preffered) {
    std::string key = choose_quality_key(quals, preffered);
    if (key.empty()) return {};
    auto it = quals.find(key);
    if (it == quals.end()) return {};
    return it->second;
}

@implementation PlayerViewController

-(instancetype)init {
    self = [super init];
    if (self) {
        _av_player_controller = [AVPlayerViewController new];
        _playback_speed = AniPlayerSavedPlaybackSpeed();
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

    [self setupSkipOpeningButton];
    [self setupGestures];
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
    if (self.controls_stack) {
        [self.view bringSubviewToFront:self.controls_stack];
    }
    if (self.feedback_label && !self.feedback_label.hidden) {
        [self.view bringSubviewToFront:self.feedback_label];
    }
}

#pragma mark - Top controls

-(void)setupSkipOpeningButton {
    if (self.controls_stack) {
        [self.view bringSubviewToFront:self.controls_stack];
        return;
    }

    self.quality_button = AniPlayerPillButton(@"", nil);
    self.quality_button.showsMenuAsPrimaryAction = YES;
    self.quality_button.hidden = YES;

    self.speed_button = AniPlayerPillButton(@"1.0×", nil);
    self.speed_button.showsMenuAsPrimaryAction = YES;

    self.skip_opening_button = AniPlayerPillButton(NSLocalizedString(@"app.player.skip_opening", @""), @"goforward");
    [self.skip_opening_button addTarget:self action:@selector(onSkipOpeningTapped) forControlEvents:UIControlEventTouchUpInside];
    [self.skip_opening_button setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];

    self.controls_stack = [UIStackView new];
    self.controls_stack.axis = UILayoutConstraintAxisHorizontal;
    self.controls_stack.alignment = UIStackViewAlignmentCenter;
    self.controls_stack.spacing = 6;
    [self.controls_stack addArrangedSubview:self.quality_button];
    [self.controls_stack addArrangedSubview:self.speed_button];
    [self.controls_stack addArrangedSubview:self.skip_opening_button];
    self.controls_stack.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:self.controls_stack];

    [NSLayoutConstraint activateConstraints:@[
        [self.controls_stack.trailingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.trailingAnchor constant:-12],
        [self.controls_stack.topAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.topAnchor constant:12],
        [self.controls_stack.leadingAnchor constraintGreaterThanOrEqualToAnchor:self.view.safeAreaLayoutGuide.leadingAnchor constant:12]
    ]];

    [self reloadControlMenus];
}

-(void)ensureFeedbackLabel {
    if (self.feedback_label) return;
    UILabel* label = [UILabel new];
    label.textAlignment = NSTextAlignmentCenter;
    label.font = [UIFont systemFontOfSize:15 weight:UIFontWeightSemibold];
    label.textColor = [UIColor whiteColor];
    label.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.7];
    label.layer.cornerRadius = 13;
    label.layer.masksToBounds = YES;
    label.numberOfLines = 1;
    label.adjustsFontSizeToFitWidth = YES;
    label.minimumScaleFactor = 0.75;
    label.userInteractionEnabled = NO;
    label.hidden = YES;
    label.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:label];
    [NSLayoutConstraint activateConstraints:@[
        [label.centerXAnchor constraintEqualToAnchor:self.view.centerXAnchor],
        [label.centerYAnchor constraintEqualToAnchor:self.view.centerYAnchor],
        [label.widthAnchor constraintGreaterThanOrEqualToConstant:140],
        [label.widthAnchor constraintLessThanOrEqualToConstant:280],
        [label.heightAnchor constraintEqualToConstant:44]
    ]];
    self.feedback_label = label;
}

-(void)showFeedback:(NSString*)text autoHide:(NSTimeInterval)delay {
    [self ensureFeedbackLabel];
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
    if (!self.controls_stack) return;

    if (self.quality_urls.count > 1 && self.quality_button) {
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
            NSString* title = [weak_self displayQuality:key];
            UIAction* action = [UIAction actionWithTitle:title image:nil identifier:nil handler:^(__kindof UIAction* selected_action) {
                PlayerViewController* strong_self = weak_self;
                if (strong_self) [strong_self selectQuality:key];
            }];
            action.state = [key isEqualToString:self.current_quality] ? UIMenuElementStateOn : UIMenuElementStateOff;
            [actions addObject:action];
        }
        self.quality_button.menu = [UIMenu menuWithTitle:NSLocalizedString(@"app.player.quality", @"") children:actions];
    } else if (self.quality_button) {
        self.quality_button.hidden = YES;
        self.quality_button.menu = nil;
    }

    if (self.speed_button) {
        AniPlayerSetPillTitle(self.speed_button, [self speedTitle:self.playback_speed]);
        NSArray<NSNumber*>* speeds = @[@0.5, @0.75, @1.0, @1.25, @1.5, @2.0];
        __weak PlayerViewController* weak_self = self;
        NSMutableArray<UIMenuElement*>* actions = [NSMutableArray array];
        for (NSNumber* speed_number in speeds) {
            CGFloat speed = speed_number.doubleValue;
            NSString* title = [self speedTitle:speed];
            UIAction* action = [UIAction actionWithTitle:title image:nil identifier:nil handler:^(__kindof UIAction* selected_action) {
                PlayerViewController* strong_self = weak_self;
                if (strong_self) [strong_self selectSpeed:speed];
            }];
            action.state = fabs(speed - self.playback_speed) < 0.001 ? UIMenuElementStateOn : UIMenuElementStateOff;
            [actions addObject:action];
        }
        self.speed_button.menu = [UIMenu menuWithTitle:NSLocalizedString(@"app.player.speed", @"") children:actions];
    }
}

-(void)selectSpeed:(CGFloat)speed {
    self.playback_speed = speed;
    [[NSUserDefaults standardUserDefaults] setDouble:speed forKey:kAniPlayerPlaybackSpeedKey];
    [self reloadControlMenus];
    AVPlayer* player = self.player;
    if (player && player.rate > 0.0) {
        player.rate = speed;
    }
    [self showFeedback:[NSString stringWithFormat:NSLocalizedString(@"app.player.speed_feedback", @""), [self speedTitle:speed]] autoHide:1.0];
}

-(void)applyPlaybackSpeed {
    AVPlayer* player = self.player;
    if (!player) return;
    if (player.rate > 0.0 || player.timeControlStatus == AVPlayerTimeControlStatusPlaying) {
        player.rate = self.playback_speed;
    }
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
    BOOL was_playing = player.rate > 0.0;
    AVPlayerItem* item = [AVPlayerItem playerItemWithURL:[NSURL URLWithString:url_string]];
    [player replaceCurrentItemWithPlayerItem:item];
    if (CMTIME_IS_NUMERIC(current_time) && CMTimeGetSeconds(current_time) > 0.0) {
        [player seekToTime:current_time toleranceBefore:CMTimeMakeWithSeconds(0.5, NSEC_PER_SEC) toleranceAfter:CMTimeMakeWithSeconds(0.5, NSEC_PER_SEC)];
    }
    if (was_playing) {
        [player playImmediatelyAtRate:self.playback_speed];
    }
    [self showFeedback:[NSString stringWithFormat:NSLocalizedString(@"app.player.quality_feedback", @""), [self displayQuality:quality]] autoHide:1.0];
}

#pragma mark - Seeking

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
    [player seekToTime:CMTimeMakeWithSeconds(target, NSEC_PER_SEC)
        toleranceBefore:CMTimeMakeWithSeconds(0.3, NSEC_PER_SEC)
         toleranceAfter:CMTimeMakeWithSeconds(0.3, NSEC_PER_SEC)
      completionHandler:^(BOOL finished) {
        if (finished && was_playing && player.rate == 0.0 && player.timeControlStatus != AVPlayerTimeControlStatusPaused) {
            [player playImmediatelyAtRate:self.playback_speed];
        }
    }];
}

-(void)onSkipOpeningTapped {
    AVPlayer* player = self.player;
    if (!player) return;
    double current = CMTimeGetSeconds(player.currentTime);
    if (isnan(current) || !isfinite(current) || current < 0.0) current = 0.0;
    double target = current + (double)AniPlayerRewindTimeSeconds();
    [self seekPlayerToSeconds:target];
}

#pragma mark - Gestures

-(void)setupGestures {
    UITapGestureRecognizer* double_tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(onDoubleTap:)];
    double_tap.numberOfTapsRequired = 2;
    double_tap.cancelsTouchesInView = NO;
    double_tap.delegate = self;
    [self.view addGestureRecognizer:double_tap];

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
        view = view.superview;
    }
    CGPoint location = [touch locationInView:self.view];
    CGFloat top_limit = self.view.safeAreaInsets.top + 60.0;
    CGFloat bottom_limit = self.view.bounds.size.height - self.view.safeAreaInsets.bottom - 90.0;
    if (location.y < top_limit || location.y > bottom_limit) return NO;
    return YES;
}

-(BOOL)gestureRecognizer:(UIGestureRecognizer*)gesture_recognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIGestureRecognizer*)other_gesture_recognizer {
    return YES;
}

-(NSString*)seekFeedbackTextForDelta:(double)delta target:(double)target {
    NSString* time_text = AniPlayerFormatTime(target);
    long seconds = (long)llround(fabs(delta));
    NSString* delta_text;
    if (delta >= 0.0) {
        delta_text = [NSString stringWithFormat:NSLocalizedString(@"app.player.seek_forward", @""), seconds];
    } else {
        delta_text = [NSString stringWithFormat:NSLocalizedString(@"app.player.seek_backward", @""), seconds];
    }
    return [NSString stringWithFormat:@"%@ · %@", time_text, delta_text];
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
}

-(void)onLongPress:(UILongPressGestureRecognizer*)press {
    AVPlayer* player = self.player;
    if (!player) return;
    if (press.state == UIGestureRecognizerStateBegan) {
        if (player.rate > 0.0) {
            self.was_playing_before_hold = YES;
            player.rate = 2.0;
            [self showFeedback:[NSString stringWithFormat:NSLocalizedString(@"app.player.speed_feedback", @""), [self speedTitle:2.0]] autoHide:0.0];
        }
    } else if (press.state == UIGestureRecognizerStateEnded || press.state == UIGestureRecognizerStateCancelled || press.state == UIGestureRecognizerStateFailed) {
        if (self.was_playing_before_hold) {
            self.was_playing_before_hold = NO;
            if (player.rate > 0.0) {
                player.rate = self.playback_speed;
            }
            if (self.feedback_label && !self.feedback_label.hidden) {
                [self showFeedback:self.feedback_label.text autoHide:0.6];
            }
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
            self.pan_mode = AniPlayerPanModeSeek;
            double current = CMTimeGetSeconds(player.currentTime);
            if (!isfinite(current) || current < 0.0) current = 0.0;
            self.pan_seek_target = current;
            [self showFeedback:AniPlayerFormatTime(current) autoHide:0.0];
        } else if (location.x < view_width / 2.0) {
            self.pan_mode = AniPlayerPanModeBrightness;
            self.pan_initial_brightness = UIScreen.mainScreen.brightness;
            [self showFeedback:[NSString stringWithFormat:@"%@ %d%%", NSLocalizedString(@"app.player.brightness", @""), (int)lroundf(self.pan_initial_brightness * 100.0)] autoHide:0.0];
        } else {
            self.pan_mode = AniPlayerPanModeVolume;
            self.pan_initial_volume = player.volume;
            [self showFeedback:[NSString stringWithFormat:@"%@ %d%%", NSLocalizedString(@"app.player.volume", @""), (int)lroundf(self.pan_initial_volume * 100.0)] autoHide:0.0];
        }
        return;
    }

    if (pan.state == UIGestureRecognizerStateChanged) {
        if (!player) return;
        if (self.pan_mode == AniPlayerPanModeSeek) {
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
            self.pan_seek_target = target;
            [self showFeedback:[self seekFeedbackTextForDelta:(target - current) target:target] autoHide:0.8];
        } else if (self.pan_mode == AniPlayerPanModeBrightness) {
            CGFloat value = self.pan_initial_brightness - translation.y / MAX(view_height * 0.55, 1.0);
            value = MIN(MAX(value, 0.0), 1.0);
            UIScreen.mainScreen.brightness = value;
            [self showFeedback:[NSString stringWithFormat:@"%@ %d%%", NSLocalizedString(@"app.player.brightness", @""), (int)lroundf(value * 100.0)] autoHide:0.8];
        } else if (self.pan_mode == AniPlayerPanModeVolume) {
            CGFloat value = self.pan_initial_volume - translation.y / MAX(view_height * 0.55, 1.0);
            value = MIN(MAX(value, 0.0), 1.0);
            player.volume = value;
            [self showFeedback:[NSString stringWithFormat:@"%@ %d%%", NSLocalizedString(@"app.player.volume", @""), (int)lroundf(value * 100.0)] autoHide:0.8];
        }
        return;
    }

    if (pan.state == UIGestureRecognizerStateEnded || pan.state == UIGestureRecognizerStateCancelled || pan.state == UIGestureRecognizerStateFailed) {
        if (self.pan_mode == AniPlayerPanModeSeek && pan.state == UIGestureRecognizerStateEnded && player) {
            double current = CMTimeGetSeconds(player.currentTime);
            if (!isfinite(current) || current < 0.0) current = 0.0;
            double target = [self clampedTargetForSeconds:self.pan_seek_target];
            [self seekPlayerToSeconds:target];
            [self showFeedback:[self seekFeedbackTextForDelta:(target - current) target:target] autoHide:0.8];
        } else if (self.feedback_label && !self.feedback_label.hidden) {
            [self showFeedback:self.feedback_label.text autoHide:0.6];
        }
        self.pan_mode = AniPlayerPanModeNone;
    }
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
    NSMutableDictionary<NSString*, NSString*>* quality_urls = [NSMutableDictionary dictionary];
    for (const auto& entry : _streams_arr) {
        std::string quality = entry.first;
        std::string url = entry.second;
        quality_urls[TO_NSSTRING(quality)] = TO_NSSTRING(url);
    }
    std::string current_key = choose_quality_key(_streams_arr, preferred_quality);
    _player_view_controller.quality_urls = quality_urls;
    _player_view_controller.current_quality = TO_NSSTRING(current_key);

    _player_view_controller.player = [AVPlayer playerWithURL:_selected_stream_url];
    [_player_view_controller setupSkipOpeningButton];
    [_player_view_controller reloadControlMenus];
    AVURLAsset* asset = (AVURLAsset*)_player_view_controller.player.currentItem.asset;
    [_player_view_controller.player play];
    [_player_view_controller applyPlaybackSpeed];
    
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
