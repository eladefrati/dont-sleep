//
//  NSUserDefaults+DSLKeys.m
//  DSLApplicationSupport
//
//  Created by Marcel Dierkes on 25.10.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import <DSLApplicationSupport/NSUserDefaults+DSLKeys.h>
#import <DSLCommon/DSLCommon.h>

// A macro to define a new user defaults convenience property for BOOL values.
// - _short_getter_name represents the name of the getter,
//                      e.g. `isSomethingEnabled` without the `dsl_` prefix.
// - _property_name represents the name of the property and the setter,
//                      e.g. `somethingEnabled` without the `dsl_` prefix.
// - _short_defaults_key represents a user defaults key,
//                      e.g. `SomethingEnabled` without any prefixes
//
// These values will generate the implementation for a property
// e.g. `@property (nonatomic, getter=dsl_isSomethingEnabled) BOOL dsl_somethingEnabled;`
// and for a user defaults key constant
// e.g. `DSL_EXPORT NSString * const DSLUserDefaultsKeySomethingEnabled;`
// which will create an actual string key in the pre-defined format
// e.g. `com.eladefrati.dont-sleep.SomethingEnabled`
#define DSL_GENERATE_BOOL_PROPERTY(_short_getter_name, _property_name, _short_defaults_key) \
NSString * const DSLUserDefaultsKey##_short_defaults_key =                                  \
    @"com.eladefrati.dont-sleep." #_short_defaults_key;                                     \
                                                                                            \
- (BOOL)dsl_##_short_getter_name                                                            \
{                                                                                           \
    return [self boolForKey:DSLUserDefaultsKey##_short_defaults_key];                       \
}                                                                                           \
- (void)setDsl_##_property_name:(BOOL)enabled                                               \
{                                                                                           \
    [self setBool:enabled forKey:DSLUserDefaultsKey##_short_defaults_key];                  \
}

@implementation NSUserDefaults (DSLKeys)

DSL_GENERATE_BOOL_PROPERTY(isActivatedOnLaunch,
                           activateOnLaunch,
                           ActivateOnLaunch);

DSL_GENERATE_BOOL_PROPERTY(shouldAllowDisplaySleep,
                           allowDisplaySleep,
                           AllowDisplaySleep);

DSL_GENERATE_BOOL_PROPERTY(shouldSleepWhenTimeIsUp,
                           sleepWhenTimeIsUp,
                           SleepWhenTimeIsUp);

DSL_GENERATE_BOOL_PROPERTY(isMenuBarIconHighlightDisabled,
                           menuBarIconHighlightDisabled,
                           MenuBarIconHighlightDisabled);

DSL_GENERATE_BOOL_PROPERTY(isActivateOnExternalDisplayConnectedEnabled,
                           activateOnExternalDisplayConnectedEnabled,
                           ActivateOnExternalDisplayConnectedEnabled);


DSL_GENERATE_BOOL_PROPERTY(isDeactivateOnUserSwitchEnabled,
                           deactivateOnUserSwitchEnabled,
                           DeactivateOnUserSwitchEnabled);

DSL_GENERATE_BOOL_PROPERTY(isBatteryCapacityThresholdEnabled,
                           batteryCapacityThresholdEnabled,
                           BatteryCapacityThresholdEnabled);

DSL_GENERATE_BOOL_PROPERTY(isLowPowerModeMonitoringEnabled,
                           lowPowerModeMonitoringEnabled,
                           LowPowerModeMonitoringEnabled);

#pragma mark - Battery Capacity Threshold

NSString * const DSLUserDefaultsKeyBatteryCapacityThreshold = @"com.eladefrati.dont-sleep.BatteryCapacityThreshold";

- (CGFloat)dsl_batteryCapacityThreshold
{
    CGFloat threshold = [self floatForKey:DSLUserDefaultsKeyBatteryCapacityThreshold];
    return MAX(10.0f , threshold);
}

- (void)setDsl_batteryCapacityThreshold:(CGFloat)batteryCapacityThreshold
{
    [self setFloat:(float)batteryCapacityThreshold forKey:DSLUserDefaultsKeyBatteryCapacityThreshold];
}

@end
