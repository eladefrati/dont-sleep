//
//  DSLSleepCountdown.m
//  DontSleep
//

#import "DSLSleepCountdown.h"
#import <Cocoa/Cocoa.h>
#import <IOKit/pwr_mgt/IOPMLib.h>
#import <DSLCommon/DSLCommon.h>
#import <DSLUserNotifications/DSLUserNotifications.h>
#import "DSLLocalizedStrings.h"

static const NSTimeInterval DSLSleepCountdownDuration = 30.0;
// The activation notification is removed just before. While the app is frontmost, macOS files
// a notification posted in the same moment as such a removal with no banner, so the
// countdown's notification waits until the removal has settled.
static const NSTimeInterval DSLSleepCountdownNotificationDelay = 1.0;
static NSString * const DSLSleepCountdownNotificationIdentifier = @"DSLSleepCountdownIdentifier";
static NSString * const DSLSleepCountdownCategoryIdentifier = @"DSLSleepCountdownCategory";
static NSString * const DSLSleepCountdownCancelActionIdentifier = @"DSLSleepCountdownCancel";

@interface DSLSleepCountdown ()
@property (nonatomic, nullable) NSTimer *timer;
@property (nonatomic, nullable) NSTimer *notificationTimer;
@property (nonatomic) os_log_t log;
@end

@implementation DSLSleepCountdown

- (instancetype)init
{
    self = [super init];
    if(self)
    {
        self.log = DSLLogCreateWithCategory("SleepCountdown");

        Auto center = DSLUserNotificationCenter.sharedCenter;
        [center registerCategoryWithIdentifier:DSLSleepCountdownCategoryIdentifier
                              actionIdentifier:DSLSleepCountdownCancelActionIdentifier
                                   actionTitle:DSL_L10N_CANCEL];
        AutoWeak weakSelf = self;
        center.actionHandler = ^(NSString *notificationIdentifier, NSString *actionIdentifier) {
            if([actionIdentifier isEqualToString:DSLSleepCountdownCancelActionIdentifier])
            {
                [weakSelf cancel];
            }
        };

        // A pending countdown must not fire on wake when the Mac went to sleep on its own.
        [NSWorkspace.sharedWorkspace.notificationCenter addObserver:self
                                                           selector:@selector(workspaceWillSleep:)
                                                               name:NSWorkspaceWillSleepNotification
                                                             object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self
                                               selector:@selector(applicationWillTerminate:)
                                                   name:NSApplicationWillTerminateNotification
                                                 object:nil];
    }
    return self;
}

- (void)dealloc
{
    [NSWorkspace.sharedWorkspace.notificationCenter removeObserver:self];
    [NSNotificationCenter.defaultCenter removeObserver:self];
    [_timer invalidate];
    [_notificationTimer invalidate];
}

- (BOOL)isRunning
{
    return self.timer != nil;
}

- (nullable NSDate *)fireDate
{
    return self.timer.fireDate;
}

- (void)start
{
    if([self isRunning]) { return; }

    os_log(self.log, "Sleeping in %{public}@ seconds unless cancelled.", @(DSLSleepCountdownDuration));

    AutoWeak weakSelf = self;
    self.timer = [NSTimer scheduledTimerWithTimeInterval:DSLSleepCountdownDuration repeats:NO block:^(NSTimer *timer) {
        [weakSelf sleepNow];
    }];
    self.notificationTimer = [NSTimer scheduledTimerWithTimeInterval:DSLSleepCountdownNotificationDelay repeats:NO block:^(NSTimer *timer) {
        [weakSelf postNotification];
    }];
}

- (void)postNotification
{
    self.notificationTimer = nil;

    Auto notification = [DSLUserNotification new];
    notification.identifier = DSLSleepCountdownNotificationIdentifier;
    notification.categoryIdentifier = DSLSleepCountdownCategoryIdentifier;
    [notification setLocalizedTitleWithKey:DSL_L10N_SLEEP_COUNTDOWN_TITLE arguments:nil];
    [notification setLocalizedBodyTextWithKey:DSL_L10N_SLEEP_COUNTDOWN_BODY_TEXT arguments:nil];
    [DSLUserNotificationCenter.sharedCenter postNotification:notification];
}

- (void)cancel
{
    if(![self isRunning]) { return; }

    os_log(self.log, "Countdown cancelled.");
    [self stop];
}

#pragma mark - Ending

/// Stops the timer and removes the notification.
- (void)stop
{
    [self.timer invalidate];
    self.timer = nil;
    [self.notificationTimer invalidate];
    self.notificationTimer = nil;
    [DSLUserNotificationCenter.sharedCenter removeNotificationWithIdentifier:DSLSleepCountdownNotificationIdentifier];
}

- (void)sleepNow
{
    [self stop];

    io_connect_t port = IOPMFindPowerManagement(kIOMainPortDefault);
    if(port == MACH_PORT_NULL)
    {
        os_log_error(self.log, "Cannot reach power management to sleep.");
        return;
    }
    IOReturn result = IOPMSleepSystem(port);
    IOServiceClose(port);
    if(result == kIOReturnSuccess)
    {
        os_log(self.log, "Requested system sleep.");
    }
    else
    {
        os_log_error(self.log, "System sleep request failed: 0x%{public}x.", result);
    }
}

#pragma mark - Notifications

- (void)workspaceWillSleep:(NSNotification *)notification
{
    if(![self isRunning]) { return; }
    os_log(self.log, "The Mac is going to sleep before the countdown ended.");
    [self cancel];
}

- (void)applicationWillTerminate:(NSNotification *)notification
{
    [self cancel];
}

@end
