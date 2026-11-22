//
//  KYASleepCountdown.h
//  KeepingYouAwake
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Puts the Mac to sleep a short while after time is up, unless the user picks Cancel on the
/// notification it posts first.
@interface KYASleepCountdown : NSObject

@property (nonatomic, readonly, getter=isRunning) BOOL running;

/// When the Mac is put to sleep, or nil when no countdown is running.
@property (nonatomic, readonly, nullable) NSDate *fireDate;

/// Posts the notification and puts the Mac to sleep when the countdown ends. Does nothing
/// while a countdown is running.
- (void)start;

/// Ends a running countdown without sleeping and removes its notification.
- (void)cancel;

@end

NS_ASSUME_NONNULL_END
