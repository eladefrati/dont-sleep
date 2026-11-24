//
//  DSLAdvancedSettingsViewController.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 18.12.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import "DSLAdvancedSettingsViewController.h"
#import <DSLCommon/DSLCommon.h>
#import "DSLLocalizedStrings.h"
#import "DSLUserDefaultsSetting.h"
#import "DSLBatteryCapacityThreshold.h"
#import <DSLUserNotifications/DSLUserNotifications.h>

@interface DSLAdvancedSettingsViewController ()
@property (nonatomic) NSArray<DSLUserDefaultsSetting *> *settings;
// The row after the sleep-when-time-is-up setting says when notifications are off.
@property (nonatomic) NSInteger notificationsOffRow;
@property (nonatomic) BOOL alertsVisible;
@property (nonatomic) DSLUserDefaultsSetting *sleepWhenTimeIsUpSetting;
@property (nonatomic, readwrite) BOOL batteryStatusAvailable;
@property (weak, nonatomic) IBOutlet NSUserDefaultsController *defaultsController;
@end

@implementation DSLAdvancedSettingsViewController

+ (NSImage *)tabViewItemImage
{
    return [NSImage imageWithSystemSymbolName:@"gearshape.2" accessibilityDescription:nil];
}

+ (NSString *)preferredTitle
{
    return DSL_SETTINGS_L10N_ADVANCED;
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
    [DSLUserNotificationCenter.sharedCenter getAlertsVisibleWithCompletion:^(BOOL visible) {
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
    Auto settings = [NSMutableArray<DSLUserDefaultsSetting *> new];
    
    [settings addObject:[[DSLUserDefaultsSetting alloc] initWithTitle:DSL_L10N_ALLOW_DISPLAY_SLEEP key:DSLUserDefaultsKeyAllowDisplaySleep]];
    Auto sleepWhenTimeIsUp = [[DSLUserDefaultsSetting alloc] initWithTitle:DSL_L10N_SLEEP_WHEN_TIME_IS_UP key:DSLUserDefaultsKeySleepWhenTimeIsUp];
    // Without notifications the setting cannot take effect, so its checkbox is greyed out.
    sleepWhenTimeIsUp.enabled = self.alertsVisible;
    self.sleepWhenTimeIsUpSetting = sleepWhenTimeIsUp;
    [settings addObject:sleepWhenTimeIsUp];
    self.notificationsOffRow = (NSInteger)settings.count;
    [settings addObject:[[DSLUserDefaultsSetting alloc] initWithTitle:DSL_L10N_ACTIVATE_ON_EXTERNAL_DISPLAY key:DSLUserDefaultsKeyActivateOnExternalDisplayConnectedEnabled]];
    [settings addObject:[[DSLUserDefaultsSetting alloc] initWithTitle:DSL_L10N_DEACTIVATE_ON_USER_SWITCH key:DSLUserDefaultsKeyDeactivateOnUserSwitchEnabled]];
    
    self.settings = [settings copy];
}

#pragma mark - Reset Advanced Settings

- (IBAction)resetAdvancedSettings:(id)sender
{
    for(DSLUserDefaultsSetting *setting in self.settings)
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
- (nullable DSLUserDefaultsSetting *)settingForRow:(NSInteger)row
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
    Auto text = [NSTextField labelWithString:DSL_L10N_SLEEP_NOTIFICATIONS_OFF];
    text.textColor = NSColor.secondaryLabelColor;
    text.font = [NSFont systemFontOfSize:NSFont.smallSystemFontSize];

    Auto link = [NSButton buttonWithTitle:DSL_L10N_ALLOW_NOTIFICATIONS_ELLIPSIS
                                   target:self
                                   action:@selector(openNotificationSettings:)];
    link.bordered = NO;
    link.attributedTitle = [[NSAttributedString alloc] initWithString:DSL_L10N_ALLOW_NOTIFICATIONS_ELLIPSIS attributes:@{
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
    [NSWorkspace.sharedWorkspace dsl_openNotificationSettingsWithCompletionHandler:nil];
}

@end
