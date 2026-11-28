//
//  DSLAppController.m
//  DontSleep
//
//  Created by Marcel Dierkes on 17.10.14.
//  Copyright (c) 2014 Marcel Dierkes. All rights reserved.
//

#import "DSLAppController.h"
#import <DSLCommon/DSLCommon.h>
#import "DSLLocalizedStrings.h"
#import "DSLBatteryCapacityThreshold.h"
#import "DSLActivationPanelViewController.h"
#import <DSLActivationDurations/DSLActivationDurations.h>
#import "DSLActivationUserNotification.h"
#import "DSLSleepCountdown.h"

// Deprecated!
#define DSL_MINUTES(m) (m * 60.0f)
#define DSL_HOURS(h) (h * 3600.0f)

static const NSTimeInterval DSLActivationNotificationDelay = 1.0;

@interface DSLAppController () <DSLStatusItemControllerDataSource, DSLStatusItemControllerDelegate, DSLActivationPanelViewControllerDelegate, DSLSleepWakeTimerDelegate>
@property (nonatomic, readwrite) DSLSleepWakeTimer *sleepWakeTimer;
@property (nonatomic, readwrite) DSLStatusItemController *statusItemController;
@property (nonatomic) DSLSleepCountdown *sleepCountdown;
@property (nonatomic, nullable) NSTimer *activationNotificationTimer;

/// Whether the running activation puts the Mac to sleep when its time is up.
@property (nonatomic) BOOL sleepsWhenTimeIsUp;

@property (nonatomic) NSTimeInterval workspaceScheduledTimeInterval;
@property (nonatomic) BOOL workspaceScheduledAllowsDisplaySleep;
@property (nonatomic) BOOL workspaceScheduledSleepsWhenTimeIsUp;

// Battery Status
@property (nonatomic, direct, getter=isBatteryOverrideEnabled) BOOL batteryOverrideEnabled;
@end

@implementation DSLAppController

#pragma mark - Life Cycle

- (instancetype)init
{
    self = [super init];
    if(self)
    {
        [self configureStatusItemController];
        self.sleepCountdown = [DSLSleepCountdown new];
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
                       name:kDSLBatteryCapacityThresholdDidChangeNotification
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
    [center removeObserver:self name:kDSLBatteryCapacityThresholdDidChangeNotification object:nil];
    
    [self unregisterFromWorkspaceSessionNotifications];
}

#pragma mark - Status Item Controller

- (void)configureStatusItemController
{
    Auto statusItemController = [DSLStatusItemController new];
    statusItemController.dataSource = self;
    statusItemController.delegate = self;
    self.statusItemController = statusItemController;
}

#pragma mark - Sleep Wake Timer

- (void)configureSleepWakeTimer
{
    Auto sleepWakeTimer = [DSLSleepWakeTimer new];
    sleepWakeTimer.delegate = self;
    self.sleepWakeTimer = sleepWakeTimer;
    
    // Activate on launch if needed
    if([NSUserDefaults.standardUserDefaults dsl_isActivatedOnLaunch])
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
                      allowDisplaySleep:defaults.dsl_shouldAllowDisplaySleep
                      sleepWhenTimeIsUp:defaults.dsl_shouldSleepWhenTimeIsUp];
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
    [self.sleepCountdown cancel];

    self.sleepsWhenTimeIsUp = sleepWhenTimeIsUp;

    AutoWeak weakSelf = self;
    Auto timerCompletion = ^(BOOL cancelled) {
        Auto strongSelf = weakSelf;
        if(strongSelf.sleepsWhenTimeIsUp && strongSelf.sleepWakeTimer.ranOut)
        {
            [strongSelf sleepWhenTimeIsUp];
            return;
        }

        [strongSelf postDeactivationNotification];
    };
    [self.sleepWakeTimer scheduleWithTimeInterval:timeInterval
                                allowDisplaySleep:allowDisplaySleep
                                       completion:timerCompletion];

    // Post activation notification
    Auto fireDate = self.sleepWakeTimer.fireDate;
    Auto notification = [[DSLActivationUserNotification alloc] initWithFireDate:fireDate activating:YES];
    [self postActivationNotification:notification];
}

- (void)terminateTimer
{
    [self disableBatteryOverride];

    if([self.sleepWakeTimer isScheduled])
    {
        [self.sleepWakeTimer invalidate];
    }
}

- (void)postDeactivationNotification
{
    Auto notification = [[DSLActivationUserNotification alloc] initWithFireDate:nil activating:NO];
    [self postActivationNotification:notification];
}

/// Posts an activation or deactivation notification in place of the one delivered before. That
/// one is removed first and the new one posted a moment later: while the app is frontmost, macOS
/// files a notification posted in the same moment as such a removal with no banner.
- (void)postActivationNotification:(DSLActivationUserNotification *)notification
{
    [self removeActivationNotification];
    AutoWeak weakSelf = self;
    self.activationNotificationTimer = [NSTimer scheduledTimerWithTimeInterval:DSLActivationNotificationDelay repeats:NO block:^(NSTimer *timer) {
        weakSelf.activationNotificationTimer = nil;
        [DSLUserNotificationCenter.sharedCenter postNotification:notification];
    }];
}

/// Removes the delivered activation or deactivation notification and any still waiting to be posted.
- (void)removeActivationNotification
{
    [self.activationNotificationTimer invalidate];
    self.activationNotificationTimer = nil;
    [DSLUserNotificationCenter.sharedCenter removeNotificationWithIdentifier:DSLActivationUserNotificationIdentifier];
}

/// Counts down to sleep after time is up. Without visible notifications there is no Cancel to
/// offer, so the Mac is not put to sleep.
- (void)sleepWhenTimeIsUp
{
    AutoWeak weakSelf = self;
    [DSLUserNotificationCenter.sharedCenter getAlertsVisibleWithCompletion:^(BOOL visible) {
        Auto strongSelf = weakSelf;
        // An activation started meanwhile keeps the Mac awake.
        BOOL sleeps = visible && ![strongSelf.sleepWakeTimer isScheduled];
        if(sleeps)
        {
            // The countdown's notification says the Mac is going to sleep, so no deactivation
            // notification is posted; the activation one is removed instead.
            [strongSelf removeActivationNotification];
            [strongSelf.sleepCountdown start];
        }
        else
        {
            [strongSelf postDeactivationNotification];
        }
    }];
}

#pragma mark - Default Time Interval

- (NSTimeInterval)defaultTimeInterval
{
    return NSUserDefaults.standardUserDefaults.dsl_defaultTimeInterval;
}

#pragma mark - Activate on Launch

- (IBAction)toggleActivateOnLaunch:(id)sender
{
    Auto defaults = NSUserDefaults.standardUserDefaults;
    defaults.dsl_activateOnLaunch = ![defaults dsl_isActivatedOnLaunch];
    [defaults synchronize];
}

#pragma mark - User Notification Center

- (void)configureUserNotificationCenter
{
    Auto center = DSLUserNotificationCenter.sharedCenter;
    [center requestAuthorizationIfUndetermined];
    [center clearAllDeliveredNotifications];
}

#pragma mark - Device Power Monitoring

- (void)checkAndEnableBatteryOverride
{
    Auto batteryMonitor = DSLDevice.currentDevice.batteryMonitor;
    CGFloat currentCapacity = batteryMonitor.currentCapacity;
    CGFloat threshold = NSUserDefaults.standardUserDefaults.dsl_batteryCapacityThreshold;

    self.batteryOverrideEnabled = (currentCapacity <= threshold);
}

- (void)disableBatteryOverride
{
    self.batteryOverrideEnabled = NO;
}

- (void)deviceParameterDidChange:(NSNotification *)notification
{
    NSParameterAssert(notification);
    
    Auto device = (DSLDevice *)notification.object;
    Auto defaults = NSUserDefaults.standardUserDefaults;
    
    Auto userInfo = notification.userInfo;
    Auto deviceParameter = (DSLDeviceParameter)userInfo[DSLDeviceParameterKey];
    if([deviceParameter isEqualToString:DSLDeviceParameterBattery])
    {
        if([defaults dsl_isBatteryCapacityThresholdEnabled] == NO) { return; }
        
        CGFloat threshold = defaults.dsl_batteryCapacityThreshold;
        Auto capacity = device.batteryMonitor.currentCapacity;
        if([self.sleepWakeTimer isScheduled] && (capacity <= threshold) && ![self isBatteryOverrideEnabled])
        {
            [self terminateTimer];
        }
    }
    else if([deviceParameter isEqualToString:DSLDeviceParameterLowPowerMode])
    {
        if([defaults dsl_isLowPowerModeMonitoringEnabled] == NO) { return; }
        
        if([device.lowPowerModeMonitor isLowPowerModeEnabled] && [self.sleepWakeTimer isScheduled])
        {
            [self terminateTimer];
        }
    }
}

- (void)enableDevicePowerMonitoring
{
    Auto device = DSLDevice.currentDevice;
    Auto center = NSNotificationCenter.defaultCenter;
    Auto defaults = NSUserDefaults.standardUserDefaults;
    
    // Check battery overrides and register for capacity changes.
    [self checkAndEnableBatteryOverride];
    
    [center addObserver:self
               selector:@selector(deviceParameterDidChange:)
                   name:DSLDeviceParameterDidChangeNotification
                 object:device];
    
    if([defaults dsl_isBatteryCapacityThresholdEnabled])
    {
        device.batteryMonitoringEnabled = YES;
    }
    if([defaults dsl_isLowPowerModeMonitoringEnabled])
    {
        device.lowPowerModeMonitoringEnabled = YES;
    }
}

- (void)disableDevicePowerMonitoring
{
    Auto device = DSLDevice.currentDevice;
    Auto center = NSNotificationCenter.defaultCenter;
    
    [center removeObserver:self
                      name:DSLDeviceParameterDidChangeNotification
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
    if([defaults dsl_isDeactivateOnUserSwitchEnabled] && self.workspaceScheduledTimeInterval >= 0)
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
    if([defaults dsl_isDeactivateOnUserSwitchEnabled] && [self.sleepWakeTimer isScheduled])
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
    [DSLEventHandler.defaultHandler registerAsDefaultEventHandler];
}

- (void)configureEventHandler
{
    Auto eventHandler = DSLEventHandler.defaultHandler;
    
    AutoWeak weakSelf = self;
    [eventHandler registerActionNamed:@"activate" block:^(DSLEvent *event) {
        [weakSelf handleActivateActionForEvent:event];
    }];
    
    [eventHandler registerActionNamed:@"deactivate" block:^(DSLEvent *event) {
        Auto strongSelf = weakSelf;
        [strongSelf terminateTimer];
        strongSelf.statusItemController.appearance = DSLStatusItemAppearanceInactive;
    }];
    
    [eventHandler registerActionNamed:@"toggle" block:^(DSLEvent *event) {
        Auto strongSelf = weakSelf;
        [strongSelf statusItemControllerShouldPerformPrimaryAction:strongSelf.statusItemController];
    }];
}

- (void)handleActivateActionForEvent:(DSLEvent *)event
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
        statusItemController.appearance = DSLStatusItemAppearanceActive;
    }
    else if(seconds != nil)
    {
        [self activateTimerWithTimeInterval:(NSTimeInterval)ceil(seconds.doubleValue)];
        statusItemController.appearance = DSLStatusItemAppearanceActive;
    }
    else if(minutes != nil)
    {
        [self activateTimerWithTimeInterval:(NSTimeInterval)DSL_MINUTES(ceil(minutes.doubleValue))];
        statusItemController.appearance = DSLStatusItemAppearanceActive;
    }
    else if(hours != nil)
    {
        [self activateTimerWithTimeInterval:(NSTimeInterval)DSL_HOURS(ceil(hours.doubleValue))];
        statusItemController.appearance = DSLStatusItemAppearanceActive;
    }
    else
    {
        statusItemController.appearance = DSLStatusItemAppearanceInactive;
    }
}

#pragma mark - Internal / External Screen Parameter Changes

- (void)applicationDidChangeScreenParameters:(NSNotification *)notification
{
    if([NSUserDefaults.standardUserDefaults dsl_isActivateOnExternalDisplayConnectedEnabled] == NO)
    {
        return;
    }
    
    NSUInteger numberOfExternalScreens = DSLDisplayParametersGetNumberOfExternalDisplays();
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

#pragma mark - DSLStatusItemControllerDataSource

- (NSViewController *)panelViewControllerForStatusItemController:(DSLStatusItemController *)controller
{
    Auto panel = [DSLActivationPanelViewController new];
    panel.delegate = self;
    return panel;
}

#pragma mark - DSLStatusItemControllerDelegate

- (void)statusItemControllerShouldPerformPrimaryAction:(DSLStatusItemController *)controller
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

- (void)statusItemControllerShouldShowSettings:(DSLStatusItemController *)controller
{
    [NSApplication.sharedApplication sendAction:NSSelectorFromString(@"showSettingsWindow:") to:nil from:self];
}

#pragma mark - DSLActivationPanelViewControllerDelegate

- (BOOL)isActiveForActivationPanel:(DSLActivationPanelViewController *)panel
{
    return [self.sleepWakeTimer isScheduled];
}

- (NSDate *)fireDateForActivationPanel:(DSLActivationPanelViewController *)panel
{
    return self.sleepWakeTimer.fireDate;
}

- (BOOL)allowsDisplaySleepForActivationPanel:(DSLActivationPanelViewController *)panel
{
    return self.sleepWakeTimer.allowsDisplaySleep;
}

- (BOOL)sleepsWhenTimeIsUpForActivationPanel:(DSLActivationPanelViewController *)panel
{
    return self.sleepsWhenTimeIsUp;
}

- (void)activationPanel:(DSLActivationPanelViewController *)panel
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

- (void)activationPanel:(DSLActivationPanelViewController *)panel
    didChangeSleepWhenTimeIsUp:(BOOL)sleepWhenTimeIsUp
{
    self.sleepsWhenTimeIsUp = sleepWhenTimeIsUp;
}

- (void)activationPanel:(DSLActivationPanelViewController *)panel
    didChangeAllowDisplaySleep:(BOOL)allowDisplaySleep
{
    [self.sleepWakeTimer changeAllowsDisplaySleep:allowDisplaySleep];
}

- (void)activationPanelDidRequestDeactivation:(DSLActivationPanelViewController *)panel
{
    [self.statusItemController closePanel];
    [self terminateTimer];
}

- (void)activationPanelDidRequestSettings:(DSLActivationPanelViewController *)panel
{
    [self.statusItemController closePanel];
    [NSApplication.sharedApplication sendAction:NSSelectorFromString(@"showSettingsWindow:") to:nil from:self];
}

- (nullable NSDate *)sleepCountdownFireDateForActivationPanel:(DSLActivationPanelViewController *)panel
{
    return self.sleepCountdown.fireDate;
}

- (void)activationPanelDidRequestSleepCountdownCancel:(DSLActivationPanelViewController *)panel
{
    [self.sleepCountdown cancel];
}

- (void)activationPanelDidRequestNotificationSettings:(DSLActivationPanelViewController *)panel
{
    [self.statusItemController closePanel];
    [NSWorkspace.sharedWorkspace dsl_openNotificationSettingsWithCompletionHandler:nil];
}

#pragma mark - DSLSleepWakeTimerDelegate

- (void)sleepWakeTimer:(DSLSleepWakeTimer *)sleepWakeTimer willActivateWithTimeInterval:(NSTimeInterval)timeInterval
{
    // Update the status item
    self.statusItemController.appearance = DSLStatusItemAppearanceActive;
    
    [self enableDevicePowerMonitoring];
}

- (void)sleepWakeTimerDidDeactivate:(DSLSleepWakeTimer *)sleepWakeTimer
{
    // Update the status item
    self.statusItemController.appearance = DSLStatusItemAppearanceInactive;
    
    [self disableDevicePowerMonitoring];
}

@end
