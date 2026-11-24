//
//  DSLUserDefaultsDefaultTimeIntervalTests.m
//  DSLActivationDurationsTests
//
//  Created by Marcel Dierkes on 08.05.22.
//

#import <XCTest/XCTest.h>
#import <DSLCommon/DSLCommon.h>
#import <DSLActivationDurations/DSLActivationDurations.h>

@interface DSLUserDefaultsDefaultTimeIntervalTests : XCTestCase
@end

@implementation DSLUserDefaultsDefaultTimeIntervalTests

- (void)setUp
{
    [super setUp];
    
    Auto userDefaults = NSUserDefaults.standardUserDefaults;
    [userDefaults removeObjectForKey:DSLUserDefaultsKeyDefaultTimeInterval];
}

- (void)testDefaultTimeInterval
{
    Auto userDefaults = NSUserDefaults.standardUserDefaults;
    XCTAssertEqual(userDefaults.dsl_defaultTimeInterval, 0.0f);
    
    userDefaults.dsl_defaultTimeInterval = 18000.0f;
    XCTAssertEqual(userDefaults.dsl_defaultTimeInterval, 18000.0f);
    
    // Test the decimal cut-off:
    userDefaults.dsl_defaultTimeInterval = 432.5f;
    XCTAssertEqual(userDefaults.dsl_defaultTimeInterval, 432.0f);
    
    userDefaults.dsl_defaultTimeInterval = 0.0f;
    XCTAssertEqual(userDefaults.dsl_defaultTimeInterval, 0.0f);
}

- (void)testDefaultTimeIntervalKeys
{
    Auto userDefaults = NSUserDefaults.standardUserDefaults;
    XCTAssertEqual(userDefaults.dsl_defaultTimeInterval, 0.0f);
    XCTAssertEqual([userDefaults doubleForKey:DSLUserDefaultsKeyDefaultTimeInterval], 0.0f);
    
    userDefaults.dsl_defaultTimeInterval = 18000.0f;
    XCTAssertEqual([userDefaults doubleForKey:DSLUserDefaultsKeyDefaultTimeInterval],
                   18000.0f);
    
    // Test the decimal cut-off:
    [userDefaults setObject:@432.5f forKey:DSLUserDefaultsKeyDefaultTimeInterval];
    XCTAssertEqual(userDefaults.dsl_defaultTimeInterval, 432.0f);
    
    [userDefaults removeObjectForKey:DSLUserDefaultsKeyDefaultTimeInterval];
    XCTAssertEqual(userDefaults.dsl_defaultTimeInterval, 0.0f);
}

@end
