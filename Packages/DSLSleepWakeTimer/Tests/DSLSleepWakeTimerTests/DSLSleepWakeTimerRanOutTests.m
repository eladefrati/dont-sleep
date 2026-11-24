//
//  DSLSleepWakeTimerRanOutTests.m
//  DSLSleepWakeTimer
//

#import <XCTest/XCTest.h>
#import <DSLSleepWakeTimer/DSLSleepWakeTimer.h>

// The caffeinate task is private; the tests read it to end the process as an outsider would.
@interface DSLSleepWakeTimer (Testing)
@property (nonatomic) NSTask *caffeinateTask;
@end

@interface DSLSleepWakeTimerRanOutTests : XCTestCase
@property (nonatomic) DSLSleepWakeTimer *timer;
// The value of ranOut the completion saw
@property (nonatomic) BOOL ranOut;
@end

@implementation DSLSleepWakeTimerRanOutTests

- (void)setUp
{
    [super setUp];
    self.timer = [DSLSleepWakeTimer new];
}

- (void)tearDown
{
    [self.timer invalidate];
    self.timer = nil;
    [super tearDown];
}

/// Schedules a run and returns an expectation fulfilled by its completion.
- (XCTestExpectation *)scheduleWithTimeInterval:(NSTimeInterval)timeInterval
{
    XCTestExpectation *ended = [self expectationWithDescription:@"completion"];
    __weak typeof(self) weakSelf = self;
    [self.timer scheduleWithTimeInterval:timeInterval allowDisplaySleep:YES completion:^(BOOL cancelled) {
        // invalidate in tearDown calls the completion again; only the first call counts.
        weakSelf.timer.completionBlock = nil;
        weakSelf.ranOut = weakSelf.timer.ranOut;
        [ended fulfill];
    }];
    XCTAssertTrue(self.timer.isScheduled);
    XCTAssertFalse(self.timer.ranOut);
    return ended;
}

- (void)testATimedRunThatEndsByItselfRanOut
{
    XCTestExpectation *ended = [self scheduleWithTimeInterval:1];
    [self waitForExpectations:@[ended] timeout:5.0];
    XCTAssertTrue(self.ranOut);
}

- (void)testAnInvalidatedRunDidNotRunOut
{
    self.ranOut = YES;
    XCTestExpectation *ended = [self scheduleWithTimeInterval:600];
    [self.timer invalidate];
    [self waitForExpectations:@[ended] timeout:5.0];
    XCTAssertFalse(self.ranOut);
}

- (void)testAKilledRunDidNotRunOut
{
    self.ranOut = YES;
    XCTestExpectation *ended = [self scheduleWithTimeInterval:600];
    kill(self.timer.caffeinateTask.processIdentifier, SIGKILL);
    [self waitForExpectations:@[ended] timeout:5.0];
    XCTAssertFalse(self.ranOut);
}

- (void)testAKilledIndefiniteRunDidNotRunOut
{
    self.ranOut = YES;
    XCTestExpectation *ended = [self scheduleWithTimeInterval:DSLSleepWakeTimeIntervalIndefinite];
    kill(self.timer.caffeinateTask.processIdentifier, SIGTERM);
    [self waitForExpectations:@[ended] timeout:5.0];
    XCTAssertFalse(self.ranOut);
}

@end
