//
//  KYASleepCountdown.m
//  KeepingYouAwake
//

#import "KYASleepCountdown.h"
#import <Cocoa/Cocoa.h>
#import <IOKit/pwr_mgt/IOPMLib.h>
#import <KYACommon/KYACommon.h>
#import <KYAUserNotifications/KYAUserNotifications.h>
#import "KYALocalizedStrings.h"

static const NSTimeInterval KYASleepCountdownDuration = 30.0;
static NSString * const KYASleepCountdownNotificationIdentifier = @"KYASleepCountdownIdentifier";
static NSString * const KYASleepCountdownCategoryIdentifier = @"KYASleepCountdownCategory";
static NSString * const KYASleepCountdownCancelActionIdentifier = @"KYASleepCountdownCancel";

@interface KYASleepCountdown ()
@property (nonatomic, nullable) NSTimer *timer;
@property (nonatomic) os_log_t log;
@end

@implementation KYASleepCountdown

- (instancetype)init
{
    self = [super init];
    if(self)
    {
        self.log = KYALogCreateWithCategory("SleepCountdown");

        Auto center = KYAUserNotificationCenter.sharedCenter;
        [center registerCategoryWithIdentifier:KYASleepCountdownCategoryIdentifier
                              actionIdentifier:KYASleepCountdownCancelActionIdentifier
                                   actionTitle:KYA_L10N_CANCEL];
        AutoWeak weakSelf = self;
        center.actionHandler = ^(NSString *notificationIdentifier, NSString *actionIdentifier) {
            if([actionIdentifier isEqualToString:KYASleepCountdownCancelActionIdentifier])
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

    os_log(self.log, "Sleeping in %{public}@ seconds unless cancelled.", @(KYASleepCountdownDuration));

    Auto notification = [KYAUserNotification new];
    notification.identifier = KYASleepCountdownNotificationIdentifier;
    notification.categoryIdentifier = KYASleepCountdownCategoryIdentifier;
    [notification setLocalizedTitleWithKey:KYA_L10N_SLEEP_COUNTDOWN_TITLE arguments:nil];
    [notification setLocalizedBodyTextWithKey:KYA_L10N_SLEEP_COUNTDOWN_BODY_TEXT arguments:nil];
    [KYAUserNotificationCenter.sharedCenter postNotification:notification];

    AutoWeak weakSelf = self;
    self.timer = [NSTimer scheduledTimerWithTimeInterval:KYASleepCountdownDuration repeats:NO block:^(NSTimer *timer) {
        [weakSelf sleepNow];
    }];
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
    [KYAUserNotificationCenter.sharedCenter removeNotificationWithIdentifier:KYASleepCountdownNotificationIdentifier];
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
