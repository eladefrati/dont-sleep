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

/// Posts the notification and puts the Mac to sleep when the countdown ends. The completion
/// runs once the countdown ends: by sleeping, by the user's Cancel, or by the Mac going to
/// sleep first. Does nothing while a countdown is running.
- (void)startWithCompletion:(nullable dispatch_block_t)completion;

/// Abandons a running countdown without sleeping and without running its completion, for
/// when a new activation takes over.
- (void)cancel;

@end

NS_ASSUME_NONNULL_END
