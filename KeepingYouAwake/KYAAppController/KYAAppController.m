//
//  KYAAppController.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 17.10.14.
//  Copyright (c) 2014 Marcel Dierkes. All rights reserved.
//

#import "KYAAppController.h"
#import <KYACommon/KYACommon.h>
#import "KYALocalizedStrings.h"
#import "KYABatteryCapacityThreshold.h"
#import "KYAActivationPanelViewController.h"
#import <KYAActivationDurations/KYAActivationDurations.h>
#import "KYAActivationUserNotification.h"
#import "KYASleepCountdown.h"

// Deprecated!
#define KYA_MINUTES(m) (m * 60.0f)
#define KYA_HOURS(h) (h * 3600.0f)

@interface KYAAppController () <KYAStatusItemControllerDataSource, KYAStatusItemControllerDelegate, KYAActivationPanelViewControllerDelegate, KYASleepWakeTimerDelegate>
@property (nonatomic, readwrite) KYASleepWakeTimer *sleepWakeTimer;
@property (nonatomic, readwrite) KYAStatusItemController *statusItemController;
@property (nonatomic) KYASleepCountdown *sleepCountdown;

/// Whether the running activation puts the Mac to sleep when its time is up.
@property (nonatomic) BOOL sleepsWhenTimeIsUp;

@property (nonatomic) NSTimeInterval workspaceScheduledTimeInterval;
@property (nonatomic) BOOL workspaceScheduledAllowsDisplaySleep;
@property (nonatomic) BOOL workspaceScheduledSleepsWhenTimeIsUp;

// Battery Status
@property (nonatomic, direct, getter=isBatteryOverrideEnabled) BOOL batteryOverrideEnabled;
@end

@implementation KYAAppController

#pragma mark - Life Cycle

- (instancetype)init
{
    self = [super init];
    if(self)
    {
        [self configureStatusItemController];
        self.sleepCountdown = [KYASleepCountdown new];
        [self configureSleepWakeTimer];
        [self configureEventHandler];
        [self configureUserNotificationCenter];

        Auto center = NSNotificationCenter.defaultCenter;
        [center addObserver:self
                   selector:@selector(applicationWillFinishLaunching:)
                       name:NSApplicationWillFinishLaunchingNotification
                     object:nil];
        [center addObserver:self
                   selector:@selector(applicationDidChangeScreenParameters:)
                       name:NSApplicationDidChangeScreenParametersNotification
                     object:nil];
        [center addObserver:self
                   selector:@selector(batteryCapacityThresholdDidChange:)
                       name:kKYABatteryCapacityThresholdDidChangeNotification
                     object:nil];
        
        [self registerForWorkspaceSessionNotifications];
    }
    return self;
}

- (void)dealloc
{
    Auto center = NSNotificationCenter.defaultCenter;
    [center removeObserver:self name:NSApplicationDidFinishLaunchingNotification object:nil];
    [center removeObserver:self name:NSApplicationDidChangeScreenParametersNotification object:nil];
    [center removeObserver:self name:kKYABatteryCapacityThresholdDidChangeNotification object:nil];
    
    [self unregisterFromWorkspaceSessionNotifications];
}

#pragma mark - Status Item Controller

- (void)configureStatusItemController
{
    Auto statusItemController = [KYAStatusItemController new];
    statusItemController.dataSource = self;
    statusItemController.delegate = self;
    self.statusItemController = statusItemController;
}

#pragma mark - Sleep Wake Timer

- (void)configureSleepWakeTimer
{
    Auto sleepWakeTimer = [KYASleepWakeTimer new];
    sleepWakeTimer.delegate = self;
    self.sleepWakeTimer = sleepWakeTimer;
    
    // Activate on launch if needed
    if([NSUserDefaults.standardUserDefaults kya_isActivatedOnLaunch])
    {
        [self activateTimer];
    }
}

- (void)activateTimer
{
    [self activateTimerWithTimeInterval:self.defaultTimeInterval];
}

- (void)activateTimerWithTimeInterval:(NSTimeInterval)timeInterval
{
    Auto defaults = NSUserDefaults.standardUserDefaults;
    [self activateTimerWithTimeInterval:timeInterval
                      allowDisplaySleep:defaults.kya_shouldAllowDisplaySleep
                      sleepWhenTimeIsUp:defaults.kya_shouldSleepWhenTimeIsUp];
}

- (void)activateTimerWithTimeInterval:(NSTimeInterval)timeInterval
                    allowDisplaySleep:(BOOL)allowDisplaySleep
                    sleepWhenTimeIsUp:(BOOL)sleepWhenTimeIsUp
{
    // Do not allow negative time intervals
    if(timeInterval < 0)
    {
        return;
    }

    // A new activation takes over from a countdown to sleep that is still running.
    [self.sleepCountdown abandon];

    Auto defaults = NSUserDefaults.standardUserDefaults;
    self.sleepsWhenTimeIsUp = sleepWhenTimeIsUp;

    AutoWeak weakSelf = self;
    Auto timerCompletion = ^(BOOL cancelled) {
        // Post deactivation notification
        Auto notification = [[KYAActivationUserNotification alloc] initWithFireDate:nil activating:NO];
        [KYAUserNotificationCenter.sharedCenter postNotification:notification];

        // Quit on timer expiration
        BOOL quit = cancelled == NO && [defaults kya_isQuitOnTimerExpirationEnabled];

        Auto strongSelf = weakSelf;
        if(strongSelf.sleepsWhenTimeIsUp && strongSelf.sleepWakeTimer.ranOut)
        {
            [strongSelf sleepWhenTimeIsUpThenQuit:quit];
            return;
        }

        if(quit)
        {
            [NSApplication.sharedApplication terminate:nil];
        }
    };
    [self.sleepWakeTimer scheduleWithTimeInterval:timeInterval
                                allowDisplaySleep:allowDisplaySleep
                                       completion:timerCompletion];

    // Post activation notification
    Auto fireDate = self.sleepWakeTimer.fireDate;
    Auto notification = [[KYAActivationUserNotification alloc] initWithFireDate:fireDate activating:YES];
    [KYAUserNotificationCenter.sharedCenter postNotification:notification];
}

- (void)terminateTimer
{
    [self disableBatteryOverride];

    if([self.sleepWakeTimer isScheduled])
    {
        [self.sleepWakeTimer invalidate];
    }
}

/// Counts down to sleep after time is up, then quits if the app quits on timer expiration.
/// Without visible notifications there is no Cancel to offer, so the Mac is not put to sleep.
- (void)sleepWhenTimeIsUpThenQuit:(BOOL)quit
{
    AutoWeak weakSelf = self;
    [KYAUserNotificationCenter.sharedCenter getAlertsVisibleWithCompletion:^(BOOL visible) {
        Auto strongSelf = weakSelf;
        // An activation started meanwhile keeps the Mac awake.
        if(visible && ![strongSelf.sleepWakeTimer isScheduled])
        {
            [strongSelf.sleepCountdown startWithCompletion:^{
                if(quit)
                {
                    [NSApplication.sharedApplication terminate:nil];
                }
            }];
            return;
        }

        if(quit)
        {
            [NSApplication.sharedApplication terminate:nil];
        }
    }];
}

#pragma mark - Default Time Interval

- (NSTimeInterval)defaultTimeInterval
{
    return NSUserDefaults.standardUserDefaults.kya_defaultTimeInterval;
}

#pragma mark - Activate on Launch

- (IBAction)toggleActivateOnLaunch:(id)sender
{
    Auto defaults = NSUserDefaults.standardUserDefaults;
    defaults.kya_activateOnLaunch = ![defaults kya_isActivatedOnLaunch];
    [defaults synchronize];
}

#pragma mark - User Notification Center

- (void)configureUserNotificationCenter
{
    Auto center = KYAUserNotificationCenter.sharedCenter;
    [center requestAuthorizationIfUndetermined];
    [center clearAllDeliveredNotifications];
}

#pragma mark - Device Power Monitoring

- (void)checkAndEnableBatteryOverride
{
    Auto batteryMonitor = KYADevice.currentDevice.batteryMonitor;
    CGFloat currentCapacity = batteryMonitor.currentCapacity;
    CGFloat threshold = NSUserDefaults.standardUserDefaults.kya_batteryCapacityThreshold;

    self.batteryOverrideEnabled = (currentCapacity <= threshold);
}

- (void)disableBatteryOverride
{
    self.batteryOverrideEnabled = NO;
}

- (void)deviceParameterDidChange:(NSNotification *)notification
{
    NSParameterAssert(notification);
    
    Auto device = (KYADevice *)notification.object;
    Auto defaults = NSUserDefaults.standardUserDefaults;
    
    Auto userInfo = notification.userInfo;
    Auto deviceParameter = (KYADeviceParameter)userInfo[KYADeviceParameterKey];
    if([deviceParameter isEqualToString:KYADeviceParameterBattery])
    {
        if([defaults kya_isBatteryCapacityThresholdEnabled] == NO) { return; }
        
        CGFloat threshold = defaults.kya_batteryCapacityThreshold;
        Auto capacity = device.batteryMonitor.currentCapacity;
        if([self.sleepWakeTimer isScheduled] && (capacity <= threshold) && ![self isBatteryOverrideEnabled])
        {
            [self terminateTimer];
        }
    }
    else if([deviceParameter isEqualToString:KYADeviceParameterLowPowerMode])
    {
        if([defaults kya_isLowPowerModeMonitoringEnabled] == NO) { return; }
        
        if([device.lowPowerModeMonitor isLowPowerModeEnabled] && [self.sleepWakeTimer isScheduled])
        {
            [self terminateTimer];
        }
    }
}

- (void)enableDevicePowerMonitoring
{
    Auto device = KYADevice.currentDevice;
    Auto center = NSNotificationCenter.defaultCenter;
    Auto defaults = NSUserDefaults.standardUserDefaults;
    
    // Check battery overrides and register for capacity changes.
    [self checkAndEnableBatteryOverride];
    
    [center addObserver:self
               selector:@selector(deviceParameterDidChange:)
                   name:KYADeviceParameterDidChangeNotification
                 object:device];
    
    if([defaults kya_isBatteryCapacityThresholdEnabled])
    {
        device.batteryMonitoringEnabled = YES;
    }
    if([defaults kya_isLowPowerModeMonitoringEnabled])
    {
        device.lowPowerModeMonitoringEnabled = YES;
    }
}

- (void)disableDevicePowerMonitoring
{
    Auto device = KYADevice.currentDevice;
    Auto center = NSNotificationCenter.defaultCenter;
    
    [center removeObserver:self
                      name:KYADeviceParameterDidChangeNotification
                    object:device];
    
    device.batteryMonitoringEnabled = NO;
    device.lowPowerModeMonitoringEnabled = NO;
}

#pragma mark - Battery Capacity Threshold Changes

- (void)batteryCapacityThresholdDidChange:(NSNotification *)notification
{
    if([self.sleepWakeTimer isScheduled])
    {
        [self terminateTimer];
    }
}

#pragma mark - Workspace Session Handling

- (void)registerForWorkspaceSessionNotifications
{
    Auto workspaceCenter = NSWorkspace.sharedWorkspace.notificationCenter;
    [workspaceCenter addObserver:self
                        selector:@selector(workspaceSessionDidBecomeActive:)
                            name:NSWorkspaceSessionDidBecomeActiveNotification
                          object:nil];
    [workspaceCenter addObserver:self
                        selector:@selector(workspaceSessionDidResignActive:)
                            name:NSWorkspaceSessionDidResignActiveNotification
                          object:nil];
}

- (void)unregisterFromWorkspaceSessionNotifications
{
    Auto workspaceCenter = NSWorkspace.sharedWorkspace.notificationCenter;
    [workspaceCenter removeObserver:self
                               name:NSWorkspaceSessionDidBecomeActiveNotification
                             object:nil];
    [workspaceCenter removeObserver:self
                               name:NSWorkspaceSessionDidResignActiveNotification
                             object:nil];
}

- (void)workspaceSessionDidBecomeActive:(NSNotification *)notification
{
    Auto defaults = NSUserDefaults.standardUserDefaults;
    if([defaults kya_isDeactivateOnUserSwitchEnabled] && self.workspaceScheduledTimeInterval >= 0)
    {
        [self activateTimerWithTimeInterval:self.workspaceScheduledTimeInterval
                          allowDisplaySleep:self.workspaceScheduledAllowsDisplaySleep
                          sleepWhenTimeIsUp:self.workspaceScheduledSleepsWhenTimeIsUp];
        self.workspaceScheduledTimeInterval = -1;
    }
}

- (void)workspaceSessionDidResignActive:(NSNotification *)notification
{
    Auto defaults = NSUserDefaults.standardUserDefaults;
    if([defaults kya_isDeactivateOnUserSwitchEnabled] && [self.sleepWakeTimer isScheduled])
    {
        self.workspaceScheduledTimeInterval = self.sleepWakeTimer.scheduledTimeInterval;
        self.workspaceScheduledAllowsDisplaySleep = self.sleepWakeTimer.allowsDisplaySleep;
        self.workspaceScheduledSleepsWhenTimeIsUp = self.sleepsWhenTimeIsUp;
        [self terminateTimer];
    }
}

#pragma mark - Event Handling

- (void)applicationWillFinishLaunching:(NSNotification *)notification
{
    [KYAEventHandler.defaultHandler registerAsDefaultEventHandler];
}

- (void)configureEventHandler
{
    Auto eventHandler = KYAEventHandler.defaultHandler;
    
    AutoWeak weakSelf = self;
    [eventHandler registerActionNamed:@"activate" block:^(KYAEvent *event) {
        [weakSelf handleActivateActionForEvent:event];
    }];
    
    [eventHandler registerActionNamed:@"deactivate" block:^(KYAEvent *event) {
        Auto strongSelf = weakSelf;
        [strongSelf terminateTimer];
        strongSelf.statusItemController.appearance = KYAStatusItemAppearanceInactive;
    }];
    
    [eventHandler registerActionNamed:@"toggle" block:^(KYAEvent *event) {
        Auto strongSelf = weakSelf;
        [strongSelf statusItemControllerShouldPerformPrimaryAction:strongSelf.statusItemController];
    }];
}

- (void)handleActivateActionForEvent:(KYAEvent *)event
{
    Auto parameters = event.arguments;
    NSString *seconds = parameters[@"seconds"];
    NSString *minutes = parameters[@"minutes"];
    NSString *hours = parameters[@"hours"];

    [self terminateTimer];
    
    Auto statusItemController = self.statusItemController;

    // Activate indefinitely if there are no parameters
    if(parameters == nil || parameters.count == 0)
    {
        [self activateTimer];
        statusItemController.appearance = KYAStatusItemAppearanceActive;
    }
    else if(seconds != nil)
    {
        [self activateTimerWithTimeInterval:(NSTimeInterval)ceil(seconds.doubleValue)];
        statusItemController.appearance = KYAStatusItemAppearanceActive;
    }
    else if(minutes != nil)
    {
        [self activateTimerWithTimeInterval:(NSTimeInterval)KYA_MINUTES(ceil(minutes.doubleValue))];
        statusItemController.appearance = KYAStatusItemAppearanceActive;
    }
    else if(hours != nil)
    {
        [self activateTimerWithTimeInterval:(NSTimeInterval)KYA_HOURS(ceil(hours.doubleValue))];
        statusItemController.appearance = KYAStatusItemAppearanceActive;
    }
    else
    {
        statusItemController.appearance = KYAStatusItemAppearanceInactive;
    }
}

#pragma mark - Internal / External Screen Parameter Changes

- (void)applicationDidChangeScreenParameters:(NSNotification *)notification
{
    if([NSUserDefaults.standardUserDefaults kya_isActivateOnExternalDisplayConnectedEnabled] == NO)
    {
        return;
    }
    
    NSUInteger numberOfExternalScreens = KYADisplayParametersGetNumberOfExternalDisplays();
    Auto sleepWakeTimer = self.sleepWakeTimer;
    
    if(numberOfExternalScreens == 0)
    {
        // Only the main screen is connected, deactivate!
        if([sleepWakeTimer isScheduled])
        {
            [self terminateTimer];
        }
    }
    else
    {
        // The main screen and at least one external screen, activate!
        if([sleepWakeTimer isScheduled] == NO)
        {
            [self activateTimer];
        }
    }
}

#pragma mark - KYAStatusItemControllerDataSource

- (NSViewController *)panelViewControllerForStatusItemController:(KYAStatusItemController *)controller
{
    Auto panel = [KYAActivationPanelViewController new];
    panel.delegate = self;
    return panel;
}

#pragma mark - KYAStatusItemControllerDelegate

- (void)statusItemControllerShouldPerformPrimaryAction:(KYAStatusItemController *)controller
{
    if([self.sleepWakeTimer isScheduled])
    {
        [self terminateTimer];
    }
    else
    {
        [self activateTimer];
    }
}

- (void)statusItemControllerShouldShowSettings:(KYAStatusItemController *)controller
{
    [NSApplication.sharedApplication sendAction:NSSelectorFromString(@"showSettingsWindow:") to:nil from:self];
}

#pragma mark - KYAActivationPanelViewControllerDelegate

- (BOOL)isActiveForActivationPanel:(KYAActivationPanelViewController *)panel
{
    return [self.sleepWakeTimer isScheduled];
}

- (NSDate *)fireDateForActivationPanel:(KYAActivationPanelViewController *)panel
{
    return self.sleepWakeTimer.fireDate;
}

- (BOOL)allowsDisplaySleepForActivationPanel:(KYAActivationPanelViewController *)panel
{
    return self.sleepWakeTimer.allowsDisplaySleep;
}

- (BOOL)sleepsWhenTimeIsUpForActivationPanel:(KYAActivationPanelViewController *)panel
{
    return self.sleepsWhenTimeIsUp;
}

- (void)activationPanel:(KYAActivationPanelViewController *)panel
    didRequestActivationWithTimeInterval:(NSTimeInterval)timeInterval
                       allowDisplaySleep:(BOOL)allowDisplaySleep
                       sleepWhenTimeIsUp:(BOOL)sleepWhenTimeIsUp
{
    [self.statusItemController closePanel];
    [self terminateTimer];

    AutoWeak weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf activateTimerWithTimeInterval:timeInterval
                              allowDisplaySleep:allowDisplaySleep
                              sleepWhenTimeIsUp:sleepWhenTimeIsUp];
    });
}

- (void)activationPanel:(KYAActivationPanelViewController *)panel
    didChangeSleepWhenTimeIsUp:(BOOL)sleepWhenTimeIsUp
{
    self.sleepsWhenTimeIsUp = sleepWhenTimeIsUp;
}

- (void)activationPanel:(KYAActivationPanelViewController *)panel
    didChangeAllowDisplaySleep:(BOOL)allowDisplaySleep
{
    [self.sleepWakeTimer changeAllowsDisplaySleep:allowDisplaySleep];
}

- (void)activationPanelDidRequestDeactivation:(KYAActivationPanelViewController *)panel
{
    [self.statusItemController closePanel];
    [self terminateTimer];
}

- (void)activationPanelDidRequestSettings:(KYAActivationPanelViewController *)panel
{
    [self.statusItemController closePanel];
    [NSApplication.sharedApplication sendAction:NSSelectorFromString(@"showSettingsWindow:") to:nil from:self];
}

- (nullable NSDate *)sleepCountdownFireDateForActivationPanel:(KYAActivationPanelViewController *)panel
{
    return self.sleepCountdown.fireDate;
}

- (void)activationPanelDidRequestSleepCountdownCancel:(KYAActivationPanelViewController *)panel
{
    [self.sleepCountdown cancel];
}

- (void)activationPanelDidRequestNotificationSettings:(KYAActivationPanelViewController *)panel
{
    [self.statusItemController closePanel];
    [NSWorkspace.sharedWorkspace kya_openNotificationSettingsWithCompletionHandler:nil];
}

#pragma mark - KYASleepWakeTimerDelegate

- (void)sleepWakeTimer:(KYASleepWakeTimer *)sleepWakeTimer willActivateWithTimeInterval:(NSTimeInterval)timeInterval
{
    // Update the status item
    self.statusItemController.appearance = KYAStatusItemAppearanceActive;
    
    [self enableDevicePowerMonitoring];
}

- (void)sleepWakeTimerDidDeactivate:(KYASleepWakeTimer *)sleepWakeTimer
{
    // Update the status item
    self.statusItemController.appearance = KYAStatusItemAppearanceInactive;
    
    [self disableDevicePowerMonitoring];
}

@end
