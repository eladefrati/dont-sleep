//
//  KYAAdvancedSettingsViewController.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 18.12.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import "KYAAdvancedSettingsViewController.h"
#import <KYACommon/KYACommon.h>
#import "KYALocalizedStrings.h"
#import "KYAUserDefaultsSetting.h"
#import "KYABatteryCapacityThreshold.h"
#import <KYAUserNotifications/KYAUserNotifications.h>

@interface KYAAdvancedSettingsViewController ()
@property (nonatomic) NSArray<KYAUserDefaultsSetting *> *settings;
// The row after the sleep-when-time-is-up setting says when notifications are off.
@property (nonatomic) NSInteger notificationsOffRow;
@property (nonatomic) BOOL alertsVisible;
@property (nonatomic) KYAUserDefaultsSetting *sleepWhenTimeIsUpSetting;
@property (nonatomic, readwrite) BOOL batteryStatusAvailable;
@property (weak, nonatomic) IBOutlet NSUserDefaultsController *defaultsController;
@end

@implementation KYAAdvancedSettingsViewController

+ (NSImage *)tabViewItemImage
{
    return [NSImage imageWithSystemSymbolName:@"gearshape.2" accessibilityDescription:nil];
}

+ (NSString *)preferredTitle
{
    return KYA_SETTINGS_L10N_ADVANCED;
}

- (BOOL)resizesView
{
    return NO;
}

#pragma mark -

- (void)viewDidLoad
{
    [super viewDidLoad];

    self.alertsVisible = YES;
    [self configureAdvancedSettings];
    [NSNotificationCenter.defaultCenter addObserver:self
                                           selector:@selector(applicationDidBecomeActive:)
                                               name:NSApplicationDidBecomeActiveNotification
                                             object:nil];
}

- (void)dealloc
{
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewWillAppear
{
    [super viewWillAppear];
    [self checkAlertsVisible];
}

// Coming back from System Settings, where notifications may have been allowed.
- (void)applicationDidBecomeActive:(NSNotification *)notification
{
    [self checkAlertsVisible];
}

- (void)checkAlertsVisible
{
    AutoWeak weakSelf = self;
    [KYAUserNotificationCenter.sharedCenter getAlertsVisibleWithCompletion:^(BOOL visible) {
        Auto strongSelf = weakSelf;
        if(strongSelf == nil || strongSelf.alertsVisible == visible) { return; }
        strongSelf.alertsVisible = visible;
        strongSelf.sleepWhenTimeIsUpSetting.enabled = visible;
        [strongSelf.tableView reloadData];
    }];
}

#pragma mark - Configuration

- (void)configureAdvancedSettings
{
    Auto settings = [NSMutableArray<KYAUserDefaultsSetting *> new];
    
    [settings addObject:[[KYAUserDefaultsSetting alloc] initWithTitle:KYA_L10N_QUIT_ON_TIMER_EXPIRATION key:KYAUserDefaultsKeyIsQuitOnTimerExpirationEnabled]];
    [settings addObject:[[KYAUserDefaultsSetting alloc] initWithTitle:KYA_L10N_ALLOW_DISPLAY_SLEEP key:KYAUserDefaultsKeyAllowDisplaySleep]];
    Auto sleepWhenTimeIsUp = [[KYAUserDefaultsSetting alloc] initWithTitle:KYA_L10N_SLEEP_WHEN_TIME_IS_UP key:KYAUserDefaultsKeySleepWhenTimeIsUp];
    // Without notifications the setting cannot take effect, so its checkbox is greyed out.
    sleepWhenTimeIsUp.enabled = self.alertsVisible;
    self.sleepWhenTimeIsUpSetting = sleepWhenTimeIsUp;
    [settings addObject:sleepWhenTimeIsUp];
    self.notificationsOffRow = (NSInteger)settings.count;
    [settings addObject:[[KYAUserDefaultsSetting alloc] initWithTitle:KYA_L10N_ACTIVATE_ON_EXTERNAL_DISPLAY key:KYAUserDefaultsKeyActivateOnExternalDisplayConnectedEnabled]];
    [settings addObject:[[KYAUserDefaultsSetting alloc] initWithTitle:KYA_L10N_DEACTIVATE_ON_USER_SWITCH key:KYAUserDefaultsKeyDeactivateOnUserSwitchEnabled]];
    
    self.settings = [settings copy];
}

#pragma mark - Reset Advanced Settings

- (IBAction)resetAdvancedSettings:(id)sender
{
    for(KYAUserDefaultsSetting *setting in self.settings)
    {
        [setting reset];
    }
    [NSUserDefaults.standardUserDefaults synchronize];
    [self.tableView reloadData];
}

#pragma mark - Table View Delegate & Data Source

- (BOOL)showsNotificationsOffRow
{
    return !self.alertsVisible;
}

/// The setting shown in a row, or nil for the notifications-off row.
- (nullable KYAUserDefaultsSetting *)settingForRow:(NSInteger)row
{
    if([self showsNotificationsOffRow])
    {
        if(row == self.notificationsOffRow) { return nil; }
        if(row > self.notificationsOffRow) { row -= 1; }
    }
    return self.settings[(NSUInteger)row];
}

- (NSInteger)numberOfRowsInTableView:(NSTableView *)tableView
{
    return (NSInteger)self.settings.count + ([self showsNotificationsOffRow] ? 1 : 0);
}

- (id)tableView:(NSTableView *)tableView objectValueForTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row
{
    return [self settingForRow:row];
}

- (NSView *)tableView:(NSTableView *)tableView viewForTableColumn:(NSTableColumn *)tableColumn row:(NSInteger)row
{
    if([self settingForRow:row] == nil)
    {
        return [self makeNotificationsOffView];
    }
    return [tableView makeViewWithIdentifier:tableColumn.identifier owner:self];
}

- (CGFloat)tableView:(NSTableView *)tableView heightOfRow:(NSInteger)row
{
    return [self settingForRow:row] == nil ? 40.0f : tableView.rowHeight;
}

/// Indented under the checkbox it explains, with a link to the system's notification settings.
- (NSView *)makeNotificationsOffView
{
    Auto text = [NSTextField labelWithString:KYA_L10N_SLEEP_NOTIFICATIONS_OFF];
    text.textColor = NSColor.secondaryLabelColor;
    text.font = [NSFont systemFontOfSize:NSFont.smallSystemFontSize];

    Auto link = [NSButton buttonWithTitle:KYA_L10N_ALLOW_NOTIFICATIONS_ELLIPSIS
                                   target:self
                                   action:@selector(openNotificationSettings:)];
    link.bordered = NO;
    link.attributedTitle = [[NSAttributedString alloc] initWithString:KYA_L10N_ALLOW_NOTIFICATIONS_ELLIPSIS attributes:@{
        NSForegroundColorAttributeName: NSColor.linkColor,
        NSFontAttributeName: [NSFont systemFontOfSize:NSFont.smallSystemFontSize],
    }];

    Auto stack = [NSStackView stackViewWithViews:@[text, link]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.alignment = NSLayoutAttributeLeading;
    stack.spacing = 2.0f;
    stack.translatesAutoresizingMaskIntoConstraints = NO;

    Auto cell = [NSTableCellView new];
    [cell addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.leadingAnchor constraintEqualToAnchor:cell.leadingAnchor constant:28.0f],
        [stack.centerYAnchor constraintEqualToAnchor:cell.centerYAnchor],
    ]];
    return cell;
}

- (void)openNotificationSettings:(id)sender
{
    [NSWorkspace.sharedWorkspace kya_openNotificationSettingsWithCompletionHandler:nil];
}

@end
