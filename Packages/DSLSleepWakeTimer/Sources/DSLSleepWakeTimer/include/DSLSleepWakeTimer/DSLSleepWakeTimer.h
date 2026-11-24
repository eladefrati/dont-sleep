//
//  DSLSleepWakeTimer.h
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 07.11.14.
//  Copyright (c) 2014 Marcel Dierkes. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <DSLApplicationSupport/DSLApplicationSupport.h>
#import <DSLCommon/DSLExport.h>

NS_ASSUME_NONNULL_BEGIN

DSL_EXPORT NSTimeInterval const DSLSleepWakeTimeIntervalIndefinite;

typedef void (^DSLSleepWakeTimerCompletionBlock)(BOOL cancelled);

@protocol DSLSleepWakeTimerDelegate;

@interface DSLSleepWakeTimer : NSObject

/// An optional delegate.
@property (weak, nonatomic, nullable) id<DSLSleepWakeTimerDelegate> delegate;

/// Returns the completion date for the currently scheduled timer.
///
/// If the timer was scheduled for 0 seconds (Infinity), the fireDate is nil.
@property (copy, nonatomic, readonly, nullable) NSDate *fireDate;

/// The initial time interval that was set to schedule the timer.
@property (nonatomic, readonly) NSTimeInterval scheduledTimeInterval;

/// Whether the current or last scheduled run lets the display sleep.
@property (nonatomic, readonly) BOOL allowsDisplaySleep;

/// Whether the last run ended because its time ran out, rather than being invalidated, being
/// indefinite, or its caffeinate task being killed. Set before the completion block runs.
@property (nonatomic, readonly) BOOL ranOut;

/// Returns YES if a task is scheduled and running.
@property (readonly, nonatomic, getter=isScheduled) BOOL scheduled;

/// An optional completion block when the task finishes at the fireDate
/// or when invalidate is called manually.
@property (copy, nonatomic, nullable) DSLSleepWakeTimerCompletionBlock completionBlock;

/// Schedule the Caffeinate Task for a given amount of seconds.
/// The optional completion block will be called after the interval.
/// If you pass 0 seconds, the task will be scheduled without a fireDate.
/// After invocation, the fireDate property is set.
/// @param timeInterval A time interval in seconds
/// @param completion An optional completion block
- (void)scheduleWithTimeInterval:(NSTimeInterval)timeInterval
                      completion:(nullable DSLSleepWakeTimerCompletionBlock)completion;

/// Schedule the Caffeinate Task like `scheduleWithTimeInterval:completion:`, choosing for this
/// run whether the display may sleep instead of reading the "allow display sleep" setting.
/// @param timeInterval A time interval in seconds
/// @param allowDisplaySleep YES keeps only the system awake, NO also keeps the display on
/// @param completion An optional completion block
- (void)scheduleWithTimeInterval:(NSTimeInterval)timeInterval
               allowDisplaySleep:(BOOL)allowDisplaySleep
                      completion:(nullable DSLSleepWakeTimerCompletionBlock)completion;

/// Changes whether the display may sleep during the running activation, keeping its
/// fire date. Does nothing when no activation is running or the setting is unchanged.
/// @param allowDisplaySleep YES keeps only the system awake, NO also keeps the display on
- (void)changeAllowsDisplaySleep:(BOOL)allowDisplaySleep;

/// Invalidates the timer, cancels the Caffeinate Task and resets
/// the fireDate to nil.
- (void)invalidate;

@end

@protocol DSLSleepWakeTimerDelegate <NSObject>
@optional
/// The sleep wake timer will activate with the provided time interval.
/// @param sleepWakeTimer The delegating sleep wake timer
/// @param timeInterval A time interval
- (void)sleepWakeTimer:(DSLSleepWakeTimer *)sleepWakeTimer willActivateWithTimeInterval:(NSTimeInterval)timeInterval;

/// The sleep wake timer did deactivate.
/// @param sleepWakeTimer The delegating sleep wake timer
- (void)sleepWakeTimerDidDeactivate:(DSLSleepWakeTimer *)sleepWakeTimer;
@end

NS_ASSUME_NONNULL_END
