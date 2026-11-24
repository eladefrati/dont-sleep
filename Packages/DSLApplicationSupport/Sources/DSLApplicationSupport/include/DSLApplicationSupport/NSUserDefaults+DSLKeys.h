//
//  NSUserDefaults+DSLKeys.h
//  DSLApplicationSupport
//
//  Created by Marcel Dierkes on 25.10.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <DSLCommon/DSLExport.h>

NS_ASSUME_NONNULL_BEGIN

// User Default Keys
DSL_EXPORT NSString * const DSLUserDefaultsKeyActivateOnLaunch;
DSL_EXPORT NSString * const DSLUserDefaultsKeyAllowDisplaySleep;
DSL_EXPORT NSString * const DSLUserDefaultsKeySleepWhenTimeIsUp;
DSL_EXPORT NSString * const DSLUserDefaultsKeyActivateOnExternalDisplayConnectedEnabled;
DSL_EXPORT NSString * const DSLUserDefaultsKeyDeactivateOnUserSwitchEnabled;
DSL_EXPORT NSString * const DSLUserDefaultsKeyMenuBarIconHighlightDisabled;
DSL_EXPORT NSString * const DSLUserDefaultsKeyBatteryCapacityThresholdEnabled;
DSL_EXPORT NSString * const DSLUserDefaultsKeyBatteryCapacityThreshold;
DSL_EXPORT NSString * const DSLUserDefaultsKeyLowPowerModeMonitoringEnabled;

@interface NSUserDefaults (DSLKeys)

/// Returns YES if the sleep wake timer should be activated on app launch.
@property (nonatomic, getter = dsl_isActivatedOnLaunch) BOOL dsl_activateOnLaunch;

/// Returns YES if the app should allow the display to sleep while still keeping
/// the system awake. This exposes the `caffeinate -i` command.
@property (nonatomic, getter = dsl_shouldAllowDisplaySleep) BOOL dsl_allowDisplaySleep;

@property (nonatomic, getter = dsl_shouldSleepWhenTimeIsUp) BOOL dsl_sleepWhenTimeIsUp;

/// Returns YES if the menu bar icon should not be highlighted on left and right click.
@property (nonatomic, getter = dsl_isMenuBarIconHighlightDisabled) BOOL dsl_menuBarIconHighlightDisabled;

/// Returns YES if the sleep wake timer should deactivate below a defined battery capacity threshold.
@property (nonatomic, getter = dsl_isBatteryCapacityThresholdEnabled) BOOL dsl_batteryCapacityThresholdEnabled;

/// A battery capacity threshold.
///
/// If the user defaults value is below 10.0, 10.0 will be returned.
@property (nonatomic) CGFloat dsl_batteryCapacityThreshold;

/// Returns YES if the sleep wake timer should deactivate when Low Power Mode is enabled.
@property (nonatomic, getter=dsl_isLowPowerModeMonitoringEnabled) BOOL dsl_lowPowerModeMonitoringEnabled;

/// Returns YES if the app should quit when the sleep wake timer expires.
/// Returns YES if the app should activate when external display is connected.
@property (nonatomic, getter=dsl_isActivateOnExternalDisplayConnectedEnabled) BOOL dsl_activateOnExternalDisplayConnectedEnabled;

/// Returns YES if the app should deactivate when the user account is switched.
@property (nonatomic, getter=dsl_isDeactivateOnUserSwitchEnabled) BOOL dsl_deactivateOnUserSwitchEnabled;

@end

NS_ASSUME_NONNULL_END
