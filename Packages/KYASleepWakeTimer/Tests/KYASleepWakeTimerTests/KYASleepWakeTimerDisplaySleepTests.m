//
//  KYASleepWakeTimerDisplaySleepTests.m
//  KYASleepWakeTimer
//

#import <XCTest/XCTest.h>
#import <KYASleepWakeTimer/KYASleepWakeTimer.h>

// The caffeinate task is private; the tests read it to check the process that is running.
@interface KYASleepWakeTimer (Testing)
@property (nonatomic) NSTask *caffeinateTask;
@end

@interface KYASleepWakeTimerDisplaySleepTests : XCTestCase
@property (nonatomic) KYASleepWakeTimer *timer;
@property (nonatomic) BOOL completionCalled;
@end

@implementation KYASleepWakeTimerDisplaySleepTests

- (void)setUp
{
    [super setUp];
    self.timer = [KYASleepWakeTimer new];
    self.completionCalled = NO;
}

- (void)tearDown
{
    [self.timer invalidate];
    self.timer = nil;
    [super tearDown];
}

- (void)scheduleWithTimeInterval:(NSTimeInterval)timeInterval allowDisplaySleep:(BOOL)allowDisplaySleep
{
    __weak typeof(self) weakSelf = self;
    [self.timer scheduleWithTimeInterval:timeInterval allowDisplaySleep:allowDisplaySleep completion:^(BOOL cancelled) {
        weakSelf.completionCalled = YES;
    }];
    XCTAssertTrue(self.timer.isScheduled);
}

/// Lets termination handlers and the main-queue blocks they dispatch run.
- (void)spinRunLoop
{
    [NSRunLoop.mainRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.5]];
}

- (void)testChangeReplacesTheTaskAndKeepsTheTimeLeft
{
    [self scheduleWithTimeInterval:600 allowDisplaySleep:NO];
    NSTask *oldTask = self.timer.caffeinateTask;
    NSDate *fireDate = self.timer.fireDate;
    XCTAssertTrue([oldTask.arguments containsObject:@"-di"]);

    [self.timer changeAllowsDisplaySleep:YES];
    [oldTask waitUntilExit];
    [self spinRunLoop];

    NSTask *newTask = self.timer.caffeinateTask;
    XCTAssertNotEqual(newTask.processIdentifier, oldTask.processIdentifier);
    XCTAssertFalse(oldTask.isRunning);
    XCTAssertTrue(newTask.isRunning);
    XCTAssertTrue(self.timer.isScheduled);
    XCTAssertTrue(self.timer.allowsDisplaySleep);
    XCTAssertEqualObjects(self.timer.fireDate, fireDate);
    XCTAssertFalse(self.completionCalled, @"Replacing the task must not end the activation");

    XCTAssertTrue([newTask.arguments containsObject:@"-i"]);
    XCTAssertFalse([newTask.arguments containsObject:@"-di"]);
    NSString *timeArgument = nil;
    for(NSString *argument in newTask.arguments)
    {
        if([argument hasPrefix:@"-t "]) { timeArgument = argument; }
    }
    XCTAssertNotNil(timeArgument);
    NSInteger seconds = [timeArgument substringFromIndex:3].integerValue;
    XCTAssertLessThanOrEqual(seconds, 600);
    XCTAssertGreaterThan(seconds, 590);
}

- (void)testChangeOfAnIndefiniteActivationStaysIndefinite
{
    [self scheduleWithTimeInterval:KYASleepWakeTimeIntervalIndefinite allowDisplaySleep:YES];

    [self.timer changeAllowsDisplaySleep:NO];
    [self spinRunLoop];

    NSTask *task = self.timer.caffeinateTask;
    XCTAssertTrue(task.isRunning);
    XCTAssertTrue([task.arguments containsObject:@"-di"]);
    XCTAssertNil(self.timer.fireDate);
    for(NSString *argument in task.arguments)
    {
        XCTAssertFalse([argument hasPrefix:@"-t"]);
    }
}

- (void)testUnchangedSettingKeepsTheTask
{
    [self scheduleWithTimeInterval:600 allowDisplaySleep:YES];
    NSTask *task = self.timer.caffeinateTask;

    [self.timer changeAllowsDisplaySleep:YES];

    XCTAssertEqual(self.timer.caffeinateTask, task);
    XCTAssertTrue(task.isRunning);
}

- (void)testChangeWithoutAnActivationDoesNothing
{
    [self.timer changeAllowsDisplaySleep:YES];

    XCTAssertFalse(self.timer.isScheduled);
    XCTAssertNil(self.timer.caffeinateTask);
}

@end
