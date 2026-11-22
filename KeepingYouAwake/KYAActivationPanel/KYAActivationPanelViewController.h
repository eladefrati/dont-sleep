//
//  KYAActivationPanelViewController.h
//  KeepingYouAwake
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@protocol KYAActivationPanelViewControllerDelegate;

/// The panel shown from the menu bar icon: pick or type a duration, choose whether the
/// display may sleep and whether the Mac sleeps when time is up, and activate; while active,
/// see the time left, change either choice, and deactivate.
@interface KYAActivationPanelViewController : NSViewController

@property (weak, nonatomic, nullable) id<KYAActivationPanelViewControllerDelegate> delegate;

@end

@protocol KYAActivationPanelViewControllerDelegate <NSObject>

/// Whether an activation is running.
- (BOOL)isActiveForActivationPanel:(KYAActivationPanelViewController *)panel;

/// When the running activation ends, or nil when it runs indefinitely.
- (nullable NSDate *)fireDateForActivationPanel:(KYAActivationPanelViewController *)panel;

/// Whether the running activation lets the display sleep.
- (BOOL)allowsDisplaySleepForActivationPanel:(KYAActivationPanelViewController *)panel;

/// Whether the running activation puts the Mac to sleep when its time is up.
- (BOOL)sleepsWhenTimeIsUpForActivationPanel:(KYAActivationPanelViewController *)panel;

- (void)activationPanel:(KYAActivationPanelViewController *)panel
    didRequestActivationWithTimeInterval:(NSTimeInterval)timeInterval
                       allowDisplaySleep:(BOOL)allowDisplaySleep
                       sleepWhenTimeIsUp:(BOOL)sleepWhenTimeIsUp;

/// The display setting was changed while an activation is running.
- (void)activationPanel:(KYAActivationPanelViewController *)panel
    didChangeAllowDisplaySleep:(BOOL)allowDisplaySleep;

/// The sleep-when-time-is-up setting was changed while an activation is running.
- (void)activationPanel:(KYAActivationPanelViewController *)panel
    didChangeSleepWhenTimeIsUp:(BOOL)sleepWhenTimeIsUp;

- (void)activationPanelDidRequestDeactivation:(KYAActivationPanelViewController *)panel;

- (void)activationPanelDidRequestSettings:(KYAActivationPanelViewController *)panel;

/// When the countdown to sleep after time is up ends, or nil when none is running.
- (nullable NSDate *)sleepCountdownFireDateForActivationPanel:(KYAActivationPanelViewController *)panel;

/// Cancel was clicked on the countdown to sleep.
- (void)activationPanelDidRequestSleepCountdownCancel:(KYAActivationPanelViewController *)panel;

/// The link to the system's notification settings was clicked.
- (void)activationPanelDidRequestNotificationSettings:(KYAActivationPanelViewController *)panel;

@end

NS_ASSUME_NONNULL_END
