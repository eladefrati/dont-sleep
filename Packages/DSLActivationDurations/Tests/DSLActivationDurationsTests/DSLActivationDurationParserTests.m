//
//  DSLActivationDurationParserTests.m
//  DSLActivationDurationsTests
//

#import <XCTest/XCTest.h>
#import <DSLCommon/DSLCommon.h>
#import <DSLActivationDurations/DSLActivationDurations.h>

@interface DSLActivationDurationParserTests : XCTestCase
@property (nonatomic) NSCalendar *calendar;
@property (nonatomic) NSDate *now;
@end

@implementation DSLActivationDurationParserTests

- (void)setUp
{
    [super setUp];

    Auto calendar = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    calendar.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0];
    self.calendar = calendar;

    // 2026-01-15 17:30:00 UTC
    Auto components = [NSDateComponents new];
    components.year = 2026;
    components.month = 1;
    components.day = 15;
    components.hour = 17;
    components.minute = 30;
    self.now = [calendar dateFromComponents:components];
}

- (NSTimeInterval)parse:(NSString *)text
{
    return DSLActivationDurationParse(text, self.now, self.calendar);
}

- (void)testAmounts
{
    XCTAssertEqual([self parse:@"1h30"], 5400);
    XCTAssertEqual([self parse:@"1h 30m"], 5400);
    XCTAssertEqual([self parse:@"1h30m"], 5400);
    XCTAssertEqual([self parse:@"2h"], 7200);
    XCTAssertEqual([self parse:@"1.5h"], 5400);
    XCTAssertEqual([self parse:@"90m"], 5400);
    XCTAssertEqual([self parse:@"90 minutes"], 5400);
    XCTAssertEqual([self parse:@"45s"], 45);
    XCTAssertEqual([self parse:@"1h 2m 3s"], 3723);
    XCTAssertEqual([self parse:@"  2 Hours "], 7200);
}

- (void)testBareNumberIsMinutes
{
    XCTAssertEqual([self parse:@"90"], 5400);
    XCTAssertEqual([self parse:@"5"], 300);
}

- (void)testClockTimeLaterToday
{
    XCTAssertEqual([self parse:@"until 18:00"], 1800);
    XCTAssertEqual([self parse:@"18:00"], 1800);
    XCTAssertEqual([self parse:@"until 6pm"], 1800);
    XCTAssertEqual([self parse:@"6:15 pm"], 2700);
    XCTAssertEqual([self parse:@"until 18"], 1800);
}

- (void)testClockTimeAlreadyPassedMeansTomorrow
{
    XCTAssertEqual([self parse:@"until 9:00"], 15.5 * 3600);
    XCTAssertEqual([self parse:@"17:30"], 24 * 3600);
    XCTAssertEqual([self parse:@"12am"], 6.5 * 3600);
}

- (void)testRejectsInvalidText
{
    XCTAssertEqual([self parse:@""], DSLActivationDurationParseFailed);
    XCTAssertEqual([self parse:@"   "], DSLActivationDurationParseFailed);
    XCTAssertEqual([self parse:@"soon"], DSLActivationDurationParseFailed);
    XCTAssertEqual([self parse:@"0"], DSLActivationDurationParseFailed);
    XCTAssertEqual([self parse:@"25:00"], DSLActivationDurationParseFailed);
    XCTAssertEqual([self parse:@"18:75"], DSLActivationDurationParseFailed);
    XCTAssertEqual([self parse:@"13pm"], DSLActivationDurationParseFailed);
    XCTAssertEqual([self parse:@"h"], DSLActivationDurationParseFailed);
}

@end
