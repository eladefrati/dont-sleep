//
//  DSLActivationDurationTests.m
//  DSLActivationDurationsTests
//
//  Created by Marcel Dierkes on 07.05.22.
//

#import <XCTest/XCTest.h>
#import <DSLCommon/DSLCommon.h>
#import <DSLActivationDurations/DSLActivationDurations.h>

@interface DSLActivationDurationTests : XCTestCase
@end

@implementation DSLActivationDurationTests

- (void)testIndefiniteActivationDuration
{
    Auto duration = DSLActivationDuration.indefiniteActivationDuration;
    XCTAssertEqual(duration.seconds, DSLActivationDurationIndefinite);
    XCTAssertEqualObjects(duration, DSLActivationDuration.indefiniteActivationDuration);
}

- (void)testSecondsInitializer
{
    NSTimeInterval expectedSeconds = 3400.0f;
    Auto duration = [[DSLActivationDuration alloc] initWithSeconds:expectedSeconds];
    XCTAssertEqual(duration.seconds, expectedSeconds);
}

- (void)testHoursMinutesSecondsInitializer
{
    NSTimeInterval expectedSeconds = 30615;
    Auto duration = [[DSLActivationDuration alloc] initWithHours:8 minutes:30 seconds:15];
    XCTAssertEqual(duration.seconds, expectedSeconds);
}

- (void)testEquatable
{
    NSTimeInterval expectedSeconds = 30615;
    XCTAssertEqualObjects([[DSLActivationDuration alloc] initWithSeconds:expectedSeconds],
                          [[DSLActivationDuration alloc] initWithSeconds:expectedSeconds]);
    XCTAssertTrue([[[DSLActivationDuration alloc] initWithSeconds:expectedSeconds]
                   isEqualToActivationDuration:[[DSLActivationDuration alloc]
                                                initWithSeconds:expectedSeconds]]);
    XCTAssertFalse([[[DSLActivationDuration alloc] initWithSeconds:expectedSeconds]
                   isEqualToActivationDuration:[[DSLActivationDuration alloc]
                                                initWithSeconds:0]]);
}

- (void)testArchiving
{
    NSTimeInterval expectedSeconds = 30615;
    Auto duration = [[DSLActivationDuration alloc] initWithSeconds:expectedSeconds];
    NSError *error;
    Auto data = [NSKeyedArchiver archivedDataWithRootObject:duration requiringSecureCoding:YES error:&error];
    XCTAssertNotNil(data);
    XCTAssertNil(error);
    
    Auto unarchivedDuration = (DSLActivationDuration *)[NSKeyedUnarchiver
                                                        unarchivedObjectOfClass:[DSLActivationDuration class]
                                                        fromData:data
                                                        error:&error];
    XCTAssertNotNil(unarchivedDuration);
    XCTAssertNil(error);
    XCTAssertEqualObjects(duration, unarchivedDuration);
}

- (void)testDefaultActivationDurations
{
    Auto durations = DSLActivationDuration.defaultActivationDurations;
    XCTAssertEqual(durations.count, 7);
    XCTAssertEqual(durations[0].seconds, 300.0f);
    XCTAssertEqual(durations[1].seconds, 600.0f);
    XCTAssertEqual(durations[2].seconds, 900.0f);
    XCTAssertEqual(durations[3].seconds, 1800.0f);
    XCTAssertEqual(durations[4].seconds, 3600.0f);
    XCTAssertEqual(durations[5].seconds, 7200.0f);
    XCTAssertEqual(durations[6].seconds, 18000.0f);
}

@end
