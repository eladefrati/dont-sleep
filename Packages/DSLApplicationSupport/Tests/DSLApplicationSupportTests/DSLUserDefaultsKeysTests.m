//
//  DSLUserDefaultsKeysTests.m
//  DSLApplicationSupport
//
//  Created by Marcel Dierkes on 11.05.22.
//

#import <XCTest/XCTest.h>
#import <DSLCommon/DSLCommon.h>
#import <DSLApplicationSupport/DSLApplicationSupport.h>
#import "../../Sources/DSLApplicationSupport/DSLApplicationSupportLog.h"

#define DSL_GENERATE_BOOL_TEST(_short_getter_name, _property_name, _defaults_key)           \
- (void)testProperty_##_property_name                                                       \
{                                                                                           \
    Auto defaults = self.defaults;                                                          \
    Auto key = _defaults_key;                                                               \
                                                                                            \
    defaults.dsl_##_property_name = YES;                                                    \
    XCTAssertTrue([defaults dsl_##_short_getter_name]);                                     \
    XCTAssertTrue([defaults boolForKey:key]);                                               \
                                                                                            \
    defaults.dsl_##_property_name = NO;                                                     \
    XCTAssertFalse([defaults dsl_##_short_getter_name]);                                    \
    XCTAssertFalse([defaults boolForKey:key]);                                              \
                                                                                            \
    [defaults setBool:YES forKey:key];                                                      \
    XCTAssertTrue([defaults dsl_##_short_getter_name]);                                     \
    os_log(DSLApplicationSupportLog(), "Tested User Defaults Key '%{public}@'.", key);      \
}

@interface DSLUserDefaultsKeysTests : XCTestCase
@property (nonatomic) NSUserDefaults *defaults;
@end

@implementation DSLUserDefaultsKeysTests

- (void)setUp
{
    [super setUp];
    
    self.defaults = [[NSUserDefaults alloc] initWithSuiteName:NSStringFromClass([self class])];
}

DSL_GENERATE_BOOL_TEST(isActivatedOnLaunch,
                       activateOnLaunch,
                       DSLUserDefaultsKeyActivateOnLaunch);

DSL_GENERATE_BOOL_TEST(shouldAllowDisplaySleep,
                       allowDisplaySleep,
                       DSLUserDefaultsKeyAllowDisplaySleep);

DSL_GENERATE_BOOL_TEST(shouldSleepWhenTimeIsUp,
                       sleepWhenTimeIsUp,
                       DSLUserDefaultsKeySleepWhenTimeIsUp);

DSL_GENERATE_BOOL_TEST(isMenuBarIconHighlightDisabled,
                       menuBarIconHighlightDisabled,
                       DSLUserDefaultsKeyMenuBarIconHighlightDisabled);

DSL_GENERATE_BOOL_TEST(isActivateOnExternalDisplayConnectedEnabled,
                       activateOnExternalDisplayConnectedEnabled,
                       DSLUserDefaultsKeyActivateOnExternalDisplayConnectedEnabled);

DSL_GENERATE_BOOL_TEST(isDeactivateOnUserSwitchEnabled,
                       deactivateOnUserSwitchEnabled,
                       DSLUserDefaultsKeyDeactivateOnUserSwitchEnabled);

DSL_GENERATE_BOOL_TEST(isBatteryCapacityThresholdEnabled,
                       batteryCapacityThresholdEnabled,
                       DSLUserDefaultsKeyBatteryCapacityThresholdEnabled);

DSL_GENERATE_BOOL_TEST(isLowPowerModeMonitoringEnabled,
                       lowPowerModeMonitoringEnabled,
                       DSLUserDefaultsKeyLowPowerModeMonitoringEnabled);

- (void)testBatteryCapacityThreshold
{
    Auto defaults = self.defaults;
    Auto key = DSLUserDefaultsKeyBatteryCapacityThreshold;
    
    defaults.dsl_batteryCapacityThreshold = 90.0f;
    XCTAssertEqual([defaults dsl_batteryCapacityThreshold], 90.0f);
    XCTAssertEqual([defaults floatForKey:key], 90.0f);
    
    [defaults setFloat:50.0f forKey:key];
    XCTAssertEqual([defaults dsl_batteryCapacityThreshold], 50.0f);
    
    // Below 10%
    defaults.dsl_batteryCapacityThreshold = 0.1f;
    XCTAssertEqual([defaults dsl_batteryCapacityThreshold], 10.0f);
    XCTAssertEqual([defaults floatForKey:key], 0.1f); // TODO: Maybe the setter should catch this?
    
    [defaults setFloat:0.2f forKey:key];
    XCTAssertEqual([defaults dsl_batteryCapacityThreshold], 10.0f);
    
    // Over 100%
    defaults.dsl_batteryCapacityThreshold = 512.0f; // TODO: Maybe this should be invalid?
    XCTAssertEqual([defaults dsl_batteryCapacityThreshold], 512.0f);
    XCTAssertEqual([defaults floatForKey:key], 512.0f);
}

@end
