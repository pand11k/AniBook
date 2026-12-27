//
//  ProfileEditViewController.m
//  anibook
//
//  Created by Toilettrauma on 06.04.2025.
//

#import <Foundation/Foundation.h>
#import "SettingsViewController.h"
#import "LibanixartApi.h"
#import "AppColor.h"
#import "StringCvt.h"
#import "SettingsProfileViewController.h"
#import "CustomTableViewCells.h"
#import "AppDataController.h"
#import "SettingsAppearanceViewController.h"
#import "SettingsSecurityViewController.h"

static NSString* const kAniSettingsRewindTimeKey = @"selected_player_rewind_time";

static NSInteger AniSettingsRewindTime(void) {
    NSInteger value = [[NSUserDefaults standardUserDefaults] integerForKey:kAniSettingsRewindTimeKey];
    if (value < 5) value = 85;
    return value;
}

static NSString* AniSettingsFormatRewindTime(NSInteger seconds) {
    return [NSString stringWithFormat:@"%ld:%02ld", (long)(seconds / 60), (long)(seconds % 60)];
}

@interface SettingsPlaybackViewController : UIViewController <UITableViewDataSource, UITableViewDelegate>
@property(nonatomic, retain) UITableView* table_view;
@property(nonatomic) NSInteger rewind_time;
@end

@implementation SettingsPlaybackViewController

-(void)viewDidLoad {
    [super viewDidLoad];
    self.title = NSLocalizedString(@"app.settings.playback.name", @"");
    self.view.backgroundColor = [AppColorProvider backgroundColor];
    _rewind_time = AniSettingsRewindTime();
    _table_view = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleInsetGrouped];
    _table_view.dataSource = self;
    _table_view.delegate = self;
    _table_view.backgroundColor = [AppColorProvider backgroundColor];
    _table_view.separatorStyle = UITableViewCellSeparatorStyleNone;
    _table_view.tintColor = [AppColorProvider primaryColor];
    _table_view.rowHeight = 56;
    _table_view.translatesAutoresizingMaskIntoConstraints = NO;
    [self.view addSubview:_table_view];
    [NSLayoutConstraint activateConstraints:@[
        [_table_view.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [_table_view.leadingAnchor constraintEqualToAnchor:self.view.leadingAnchor],
        [_table_view.trailingAnchor constraintEqualToAnchor:self.view.trailingAnchor],
        [_table_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}

-(NSInteger)numberOfSectionsInTableView:(UITableView*)table_view {
    return 1;
}
-(NSInteger)tableView:(UITableView*)table_view numberOfRowsInSection:(NSInteger)section {
    return 1;
}
-(NSString*)tableView:(UITableView*)table_view titleForFooterInSection:(NSInteger)section {
    return NSLocalizedString(@"app.settings.playback.rewind_time_footer", @"");
}
-(UITableViewCell*)tableView:(UITableView*)table_view cellForRowAtIndexPath:(NSIndexPath*)index_path {
    UITableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:@"playback_rewind_cell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:@"playback_rewind_cell"];
    }
    cell.textLabel.text = NSLocalizedString(@"app.settings.playback.rewind_time", @"");
    cell.detailTextLabel.text = AniSettingsFormatRewindTime(_rewind_time);
    cell.accessoryType = UITableViewCellAccessoryDisclosureIndicator;
    cell.backgroundColor = [AppColorProvider foregroundColor1];
    cell.contentView.backgroundColor = [AppColorProvider foregroundColor1];
    cell.textLabel.textColor = [AppColorProvider textColor];
    cell.detailTextLabel.textColor = [AppColorProvider secondaryColor];
    cell.textLabel.font = [UIFont systemFontOfSize:16 weight:UIFontWeightMedium];
    return cell;
}
-(void)tableView:(UITableView*)table_view didSelectRowAtIndexPath:(NSIndexPath*)index_path {
    [table_view deselectRowAtIndexPath:index_path animated:YES];
    __weak SettingsPlaybackViewController* weak_self = self;
    UIAlertController* alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"app.settings.playback.rewind_time", @"") message:NSLocalizedString(@"app.settings.playback.rewind_time_hint", @"") preferredStyle:UIAlertControllerStyleAlert];
    __weak UIAlertController* weak_alert = alert;
    [alert addTextFieldWithConfigurationHandler:^(UITextField* text_field) {
        text_field.keyboardType = UIKeyboardTypeNumberPad;
        text_field.text = [NSString stringWithFormat:@"%ld", (long)self->_rewind_time];
    }];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"app.common.cancel", @"") style:UIAlertActionStyleCancel handler:nil]];
    [alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"app.common.save", @"") style:UIAlertActionStyleDefault handler:^(UIAlertAction* action) {
        SettingsPlaybackViewController* strong_self = weak_self;
        if (!strong_self) return;
        UIAlertController* strong_alert = weak_alert;
        NSString* text = strong_alert.textFields.firstObject.text ?: @"";
        NSInteger value = text.integerValue;
        NSCharacterSet* non_digits = [[NSCharacterSet decimalDigitCharacterSet] invertedSet];
        BOOL digits_only = text.length > 0 && [text rangeOfCharacterFromSet:non_digits].location == NSNotFound;
        if (!digits_only || value < 5 || value > 600) {
            UIAlertController* error_alert = [UIAlertController alertControllerWithTitle:NSLocalizedString(@"app.player.stream_not_found_error.title", @"") message:NSLocalizedString(@"app.settings.playback.rewind_time_error", @"") preferredStyle:UIAlertControllerStyleAlert];
            [error_alert addAction:[UIAlertAction actionWithTitle:NSLocalizedString(@"app.player.stream_not_found_error.default_action.text", @"") style:UIAlertActionStyleDefault handler:nil]];
            [strong_self presentViewController:error_alert animated:YES completion:nil];
            return;
        }
        [[NSUserDefaults standardUserDefaults] setInteger:value forKey:kAniSettingsRewindTimeKey];
        strong_self.rewind_time = value;
        NSIndexPath* row = [NSIndexPath indexPathForRow:0 inSection:0];
        [strong_self.table_view reloadRowsAtIndexPaths:@[row] withRowAnimation:UITableViewRowAnimationNone];
    }]];
    [self presentViewController:alert animated:YES completion:nil];
}

@end

@interface SettingsViewController () <UITableViewDataSource, UITableViewDelegate>
@property(nonatomic, strong) LibanixartApi* api_proxy;
@property(nonatomic, strong) AppSettingsDataController* app_settings_controller;
@property(nonatomic, retain) UITableView* content_table_view;

@end

@implementation SettingsViewController

-(instancetype)init {
    self = [super init];
    
    _api_proxy = [LibanixartApi sharedInstance];
    _app_settings_controller = [[AppDataController sharedInstance] getSettingsController];
    
    return self;
}

-(void)viewDidLoad {
    [super viewDidLoad];
    
    [self setup];
    [self setupLayout];
}
-(void)setup {
    self.title = NSLocalizedString(@"app.settings.title", "");
    
    _content_table_view = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStyleInsetGrouped];
    [_content_table_view registerClass:TransitionTableViewCell.class forCellReuseIdentifier:[TransitionTableViewCell getIdentifier]];
    [_content_table_view registerClass:SwitchTableViewCell.class forCellReuseIdentifier:[SwitchTableViewCell getIdentifier]];
    _content_table_view.dataSource = self;
    _content_table_view.delegate = self;
    _content_table_view.separatorStyle = UITableViewCellSeparatorStyleNone;
    _content_table_view.tintColor = [AppColorProvider primaryColor];
    _content_table_view.rowHeight = 56;
    
    [self.view addSubview:_content_table_view];
    
    _content_table_view.translatesAutoresizingMaskIntoConstraints = NO;
    [NSLayoutConstraint activateConstraints:@[
        [_content_table_view.topAnchor constraintEqualToAnchor:self.view.topAnchor],
        [_content_table_view.leadingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.leadingAnchor],
        [_content_table_view.trailingAnchor constraintEqualToAnchor:self.view.safeAreaLayoutGuide.trailingAnchor],
        [_content_table_view.bottomAnchor constraintEqualToAnchor:self.view.bottomAnchor]
    ]];
}
-(void)setupLayout {
    self.view.backgroundColor = [AppColorProvider backgroundColor];
    _content_table_view.backgroundColor = [AppColorProvider backgroundColor];
}

-(void)tableView:(UITableView*)table_view willDisplayCell:(UITableViewCell*)cell forRowAtIndexPath:(NSIndexPath*)index_path {
    cell.backgroundColor = [AppColorProvider foregroundColor1];
    cell.contentView.backgroundColor = [AppColorProvider foregroundColor1];
}

-(void)tableView:(UITableView*)table_view willDisplayHeaderView:(UIView*)view forSection:(NSInteger)section {
    if ([view isKindOfClass:UITableViewHeaderFooterView.class]) {
        UITableViewHeaderFooterView* header = (UITableViewHeaderFooterView*)view;
        header.textLabel.textColor = [AppColorProvider secondaryColor];
        header.textLabel.font = [UIFont systemFontOfSize:13 weight:UIFontWeightBold];
    }
}

-(void)tableView:(UITableView*)table_view willDisplayFooterView:(UIView*)view forSection:(NSInteger)section {
    if ([view isKindOfClass:UITableViewHeaderFooterView.class]) {
        UITableViewHeaderFooterView* footer = (UITableViewHeaderFooterView*)view;
        footer.textLabel.textColor = [AppColorProvider textSecondaryColor];
        footer.textLabel.font = [UIFont systemFontOfSize:12 weight:UIFontWeightRegular];
    }
}

-(NSInteger)numberOfSectionsInTableView:(UITableView *)table_view {
    return 4;
}
-(NSInteger)tableView:(UITableView *)table_view numberOfRowsInSection:(NSInteger)section {
    switch (section) {
        case 0:
            return 2;
        case 1:
            return 4;
        case 2:
            return 1;
        case 3:
            return 2;
    }
    return 0;
}
-(CGFloat)tableView:(UITableView *)table_view heightForRowAtIndexPath:(NSIndexPath *)index_path {
    return 50;
}
- (NSString *)tableView:(UITableView *)tableView titleForFooterInSection:(NSInteger)section {
    switch (section) {
        case 2:
            return NSLocalizedString(@"app.settings.alternative_connection.footer", "");
        case 3:
            return NSLocalizedString(@"app.settings.about.footer", "");
    }
    return nil;
}
-(UITableViewCell *)tableView:(UITableView *)table_view cellForRowAtIndexPath:(NSIndexPath *)index_path {
    NSInteger section = index_path.section;
    NSInteger row = index_path.row;
    if (section == 0) {
        if (row == 0) {
            TransitionTableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[TransitionTableViewCell getIdentifier]];
            
            [cell setName:NSLocalizedString(@"app.settings.profile.name", "")];
            [cell setContent:nil];
            [cell setImage:[UIImage systemImageNamed:@"person.fill"] tintColor:[UIColor whiteColor] color:[UIColor systemRedColor]];
            return cell;
        }
        if (row == 1) {
            TransitionTableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[TransitionTableViewCell getIdentifier]];
            
            [cell setName:NSLocalizedString(@"app.settings.privacy_and_security.name", "")];
            [cell setContent:nil];
            [cell setImage:[UIImage systemImageNamed:@"lock.fill"] tintColor:[UIColor whiteColor] color:[UIColor systemGrayColor]];
            return cell;
        }
    }
    if (section == 1) {
        if (row == 0) {
            TransitionTableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[TransitionTableViewCell getIdentifier]];
            
            [cell setName:NSLocalizedString(@"app.settings.appearance.name", "")];
            [cell setContent:nil];
            [cell setImage:[UIImage systemImageNamed:@"eye.fill"] tintColor:[UIColor whiteColor] color:[UIColor systemIndigoColor]];
            return cell;
        }
        if (row == 1) {
            TransitionTableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[TransitionTableViewCell getIdentifier]];
            
            [cell setName:NSLocalizedString(@"app.settings.notifications.name", "")];
            [cell setContent:nil];
            [cell setImage:[UIImage systemImageNamed:@"bell.fill"] tintColor:[UIColor whiteColor] color:[UIColor systemPurpleColor]];
            return cell;
        }
        if (row == 2) {
            TransitionTableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[TransitionTableViewCell getIdentifier]];
            
            [cell setName:NSLocalizedString(@"app.settings.data_control.name", "")];
            [cell setContent:nil];
            [cell setImage:[UIImage systemImageNamed:@"externaldrive.fill"] tintColor:[UIColor whiteColor] color:[UIColor systemGreenColor]];
            return cell;
        }
        if (row == 3) {
            TransitionTableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[TransitionTableViewCell getIdentifier]];
            
            [cell setName:NSLocalizedString(@"app.settings.playback.name", "")];
            [cell setContent:nil];
            [cell setImage:[UIImage systemImageNamed:@"arrowtriangle.right.fill"] tintColor:[UIColor whiteColor] color:[UIColor systemBlueColor]];
            return cell;
        }
    }
    if (section == 2) {
        if (row == 0) {
            SwitchTableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[SwitchTableViewCell getIdentifier]];
            
            [cell setContent:NSLocalizedString(@"app.settings.alternative_connection.name", "")];
            [cell setOn:[_app_settings_controller getAlternativeConnection]];
            [cell setHandler:^(BOOL is_on) {
                [self onAlternativeConnectionSwitched:is_on];
            }];
            return cell;
        }
    }
    if (section == 3) {
        if (row == 0) {
            TransitionTableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[TransitionTableViewCell getIdentifier]];
            
            [cell setName:NSLocalizedString(@"app.settings.help.name", "")];
            [cell setContent:nil];
            [cell setImage:[UIImage systemImageNamed:@"questionmark"] tintColor:[UIColor whiteColor] color:[UIColor systemGrayColor]];
            return cell;
        }
        if (row == 1) {
            TransitionTableViewCell* cell = [table_view dequeueReusableCellWithIdentifier:[TransitionTableViewCell getIdentifier]];
            
            [cell setName:NSLocalizedString(@"app.settings.rules.name", "")];
            [cell setContent:nil];
            [cell setImage:[UIImage systemImageNamed:@"shield.fill"] tintColor:[UIColor whiteColor] color:[UIColor systemPinkColor]];
            return cell;
        }
    }
    
    // should never reach here
    return nil;
}

-(void)tableView:(UITableView *)table_view didSelectRowAtIndexPath:(NSIndexPath *)index_path {
    NSInteger section = index_path.section;
    NSInteger row = index_path.row;
    [table_view deselectRowAtIndexPath:index_path animated:YES];
    
    if (section == 0) {
        if (row == 0) {
            [self onProfileSelected];
        }
        if (row == 1) {
            [self onPrivacyAndSectitySelected];
        }
    }
    if (section == 1) {
        if (row == 0) {
            [self onAppearanceSelected];
        }
        if (row == 3) {
            [self onPlaybackSelected];
        }
    }
}

-(void)onLogoutItemSelected {
    
}
-(void)onChangeCustomStatusItemSelected {
    
}
-(void)onProfileSelected {
    [self.navigationController pushViewController:[SettingsProfileViewController new] animated:YES];
}
-(void)onPrivacyAndSectitySelected {
    [self.navigationController pushViewController:[SettingsSecurityViewController new] animated:YES];
}
-(void)onAppearanceSelected {
    [self.navigationController pushViewController:[SettingsAppearanceViewController new] animated:YES];
}
-(void)onPlaybackSelected {
    [self.navigationController pushViewController:[SettingsPlaybackViewController new] animated:YES];
}

-(void)onAlternativeConnectionSwitched:(BOOL)is_on {
    [_app_settings_controller setAlternativeConnection:is_on];
}

@end
