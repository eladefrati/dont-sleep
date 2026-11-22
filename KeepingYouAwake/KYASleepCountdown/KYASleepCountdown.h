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

/// Posts the notification and puts the Mac to sleep when the countdown ends. The completion
/// runs once the countdown ends: by sleeping, by the user's Cancel, or by the Mac going to
/// sleep first. Does nothing while a countdown is running.
- (void)startWithCompletion:(nullable dispatch_block_t)completion;

/// The user's Cancel: ends a running countdown without sleeping and runs its completion.
- (void)cancel;

/// Abandons a running countdown without sleeping and without running its completion, for
/// when a new activation takes over.
- (void)abandon;

@end

NS_ASSUME_NONNULL_END
