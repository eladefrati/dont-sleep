//
//  DSLSleepWakeTimer.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 07.11.14.
//  Copyright (c) 2014 Marcel Dierkes. All rights reserved.
//

#import <DSLSleepWakeTimer/DSLSleepWakeTimer.h>
#import <DSLCommon/DSLCommon.h>

NSTimeInterval const DSLSleepWakeTimeIntervalIndefinite = 0;

@interface DSLSleepWakeTimer ()
@property (copy, nonatomic, readwrite) NSDate *fireDate;
@property (nonatomic, readwrite) NSTimeInterval scheduledTimeInterval;
@property (nonatomic, readwrite) BOOL allowsDisplaySleep;
@property (nonatomic, readwrite) BOOL ranOut;
@property (nonatomic) NSTask *caffeinateTask;
@property (nonatomic) os_log_t log;
@end

@implementation DSLSleepWakeTimer

- (instancetype)init
{
    self = [super init];
    if(self)
    {
        // Terminate all remaining tasks on app quit
        AutoWeak weakSelf = self;
        Auto center = NSNotificationCenter.defaultCenter;
        [center addObserverForName:NSApplicationWillTerminateNotification
                            object:nil
                             queue:nil
                        usingBlock:^(NSNotification *note) {
            [weakSelf invalidate];
        }];
        
        self.log = DSLLogCreateWithCategory("SleepWakeTimer");
    }
    return self;
}

- (void)dealloc
{
    // Only end the task: invalidate would call back into this timer while it is being
    // freed (a weak reference to self and blocks that capture it), which aborts the process.
    _caffeinateTask.terminationHandler = nil;
    [_caffeinateTask terminate];
}

#pragma mark - Scheduling

- (void)scheduleWithTimeInterval:(NSTimeInterval)timeInterval completion:(DSLSleepWakeTimerCompletionBlock)completion
{
    BOOL allowDisplaySleep = NSUserDefaults.standardUserDefaults.dsl_shouldAllowDisplaySleep;
    [self scheduleWithTimeInterval:timeInterval allowDisplaySleep:allowDisplaySleep completion:completion];
}

- (void)scheduleWithTimeInterval:(NSTimeInterval)timeInterval
               allowDisplaySleep:(BOOL)allowDisplaySleep
                      completion:(DSLSleepWakeTimerCompletionBlock)completion
{
    os_log(self.log, "%{public}@ will activate with time interval %{public}@.", self, @(timeInterval));
    
    Auto delegate = self.delegate;
    if([self.delegate respondsToSelector:@selector(sleepWakeTimer:willActivateWithTimeInterval:)])
    {
        [delegate sleepWakeTimer:self willActivateWithTimeInterval:timeInterval];
    }
    
    if(completion)
    {
        self.completionBlock = completion;
    }
    self.ranOut = NO;

    // Set the fireDate
    self.scheduledTimeInterval = timeInterval;
    if(timeInterval != DSLSleepWakeTimeIntervalIndefinite)
    {
        self.fireDate = [NSDate dateWithTimeIntervalSinceNow:timeInterval];
    }

    // Spawn caffeinate
    self.allowsDisplaySleep = allowDisplaySleep;
    [self spawnCaffeinateTaskForTimeInterval:timeInterval allowDisplaySleep:allowDisplaySleep];
}

- (void)changeAllowsDisplaySleep:(BOOL)allowDisplaySleep
{
    if(![self isScheduled] || allowDisplaySleep == self.allowsDisplaySleep) { return; }

    os_log(self.log, "%{public}@ will change display sleep to %{public}@.", self, @(allowDisplaySleep));

    // caffeinate's flags are fixed at launch, so a replacement task takes over for the time
    // that is left. It starts before the old one ends, so sleep is never left unprevented,
    // and the old task's termination handler is removed so its exit does not deactivate.
    NSTimeInterval remaining = DSLSleepWakeTimeIntervalIndefinite;
    if(self.fireDate != nil)
    {
        remaining = MAX(ceil(self.fireDate.timeIntervalSinceNow), 1.0);
    }

    Auto oldTask = self.caffeinateTask;
    oldTask.terminationHandler = nil;
    self.allowsDisplaySleep = allowDisplaySleep;
    [self spawnCaffeinateTaskForTimeInterval:remaining allowDisplaySleep:allowDisplaySleep];
    [oldTask terminate];
}

- (void)invalidate
{
    self.fireDate = nil;
    self.scheduledTimeInterval = DSLSleepWakeTimeIntervalIndefinite;
    [self terminateCaffeinateTask];
}

- (BOOL)isScheduled
{
    if(self.caffeinateTask && [self.caffeinateTask isRunning])
    {
        return YES;
    }

    return NO;
}

#pragma mark - Caffeinate Task Handling

- (void)spawnCaffeinateTaskForTimeInterval:(NSTimeInterval)timeInterval allowDisplaySleep:(BOOL)allowDisplaySleep
{
    Auto arguments = [NSMutableArray<NSString *> new];
    if(allowDisplaySleep)
    {
        [arguments addObject:@"-i"];
    }
    else
    {
        [arguments addObject:@"-di"];
    }

    if(timeInterval != DSLSleepWakeTimeIntervalIndefinite)
    {
        [arguments addObject:[NSString stringWithFormat:@"-t %.f", timeInterval]];
    }

    [arguments addObject:[NSString stringWithFormat:@"-w %i",
                          NSProcessInfo.processInfo.processIdentifier]];

    [self willChangeValueForKey:@"scheduled"];
    self.caffeinateTask = [NSTask launchedTaskWithLaunchPath:@"/usr/bin/caffeinate"
                                                   arguments:[arguments copy]];

    // Termination Handler
    AutoWeak weakSelf = self;
    self.caffeinateTask.terminationHandler = ^(NSTask *task) {
        [weakSelf caffeinateTaskDidExit:task];
    };
    [self didChangeValueForKey:@"scheduled"];
}

/// caffeinate exits by itself only when its time is up or when this app is gone (-w), so a
/// normal exit of a timed run means its time ran out; a signal means it was killed. Its timer
/// counts only time the Mac is awake, so a run the Mac slept through ends later than its fire
/// date, and still ran out.
- (void)caffeinateTaskDidExit:(NSTask *)task
{
    self.ranOut = self.fireDate != nil && task.terminationReason == NSTaskTerminationReasonExit;
    [self terminateWithForce:NO];
}

- (void)terminateCaffeinateTask
{
    self.caffeinateTask.terminationHandler = nil;
    [self.caffeinateTask terminate];

    [self terminateWithForce:YES];
}

- (void)terminateWithForce:(BOOL)forcedTermination
{
    [self willChangeValueForKey:@"scheduled"];
    self.caffeinateTask = nil;
    self.scheduledTimeInterval = DSLSleepWakeTimeIntervalIndefinite;
    self.fireDate = nil;
    [self didChangeValueForKey:@"scheduled"];

    if(self.completionBlock)
    {
        AutoWeak weakSelf = self;
        dispatch_async(dispatch_get_main_queue(), ^{
            weakSelf.completionBlock(forcedTermination);
        });
    }
    
    dispatch_async(dispatch_get_main_queue(), ^{
        Auto delegate = self.delegate;
        if([delegate respondsToSelector:@selector(sleepWakeTimerDidDeactivate:)])
        {
            [delegate sleepWakeTimerDidDeactivate:self];
        }
    });
    
    os_log(self.log, "%{public}@ did deactivate.", self);
}

@end
