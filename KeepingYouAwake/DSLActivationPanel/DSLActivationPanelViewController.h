//
//  DSLActivationPanelViewController.h
//  KeepingYouAwake
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@protocol DSLActivationPanelViewControllerDelegate;

/// The panel shown from the menu bar icon: pick or type a duration, choose whether the
/// display may sleep and whether the Mac sleeps when time is up, and activate; while active,
/// see the time left, change either choice, and deactivate.
@interface DSLActivationPanelViewController : NSViewController

@property (weak, nonatomic, nullable) id<DSLActivationPanelViewControllerDelegate> delegate;

@end

@protocol DSLActivationPanelViewControllerDelegate <NSObject>

/// Whether an activation is running.
- (BOOL)isActiveForActivationPanel:(DSLActivationPanelViewController *)panel;

/// When the running activation ends, or nil when it runs indefinitely.
- (nullable NSDate *)fireDateForActivationPanel:(DSLActivationPanelViewController *)panel;

/// Whether the running activation lets the display sleep.
- (BOOL)allowsDisplaySleepForActivationPanel:(DSLActivationPanelViewController *)panel;

/// Whether the running activation puts the Mac to sleep when its time is up.
- (BOOL)sleepsWhenTimeIsUpForActivationPanel:(DSLActivationPanelViewController *)panel;

- (void)activationPanel:(DSLActivationPanelViewController *)panel
    didRequestActivationWithTimeInterval:(NSTimeInterval)timeInterval
                       allowDisplaySleep:(BOOL)allowDisplaySleep
                       sleepWhenTimeIsUp:(BOOL)sleepWhenTimeIsUp;

/// The display setting was changed while an activation is running.
- (void)activationPanel:(DSLActivationPanelViewController *)panel
    didChangeAllowDisplaySleep:(BOOL)allowDisplaySleep;

/// The sleep-when-time-is-up setting was changed while an activation is running.
- (void)activationPanel:(DSLActivationPanelViewController *)panel
    didChangeSleepWhenTimeIsUp:(BOOL)sleepWhenTimeIsUp;

- (void)activationPanelDidRequestDeactivation:(DSLActivationPanelViewController *)panel;

- (void)activationPanelDidRequestSettings:(DSLActivationPanelViewController *)panel;

/// When the countdown to sleep after time is up ends, or nil when none is running.
- (nullable NSDate *)sleepCountdownFireDateForActivationPanel:(DSLActivationPanelViewController *)panel;

/// Cancel was clicked on the countdown to sleep.
- (void)activationPanelDidRequestSleepCountdownCancel:(DSLActivationPanelViewController *)panel;

/// The link to the system's notification settings was clicked.
- (void)activationPanelDidRequestNotificationSettings:(DSLActivationPanelViewController *)panel;

@end

NS_ASSUME_NONNULL_END
