//
//  DSLDevice.h
//  DSLDeviceInfo
//
//  Created by Marcel Dierkes on 19.02.22.
//  Copyright © 2022 Marcel Dierkes. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <DSLDeviceInfo/DSLBatteryMonitor.h>
#import <DSLDeviceInfo/DSLLowPowerModeMonitor.h>
#import <DSLCommon/DSLExport.h>

NS_ASSUME_NONNULL_BEGIN

DSL_EXPORT const NSNotificationName DSLDeviceParameterDidChangeNotification;
DSL_EXPORT NSString * const DSLDeviceParameterKey;

typedef NSString *DSLDeviceParameter;
DSL_EXPORT const DSLDeviceParameter DSLDeviceParameterBattery;
DSL_EXPORT const DSLDeviceParameter DSLDeviceParameterLowPowerMode;

/// Provides access to physical device parameters, like battery status and Low Power Mode.
@interface DSLDevice : NSObject

/// Represents the current device
@property (class, nonatomic, readonly) DSLDevice *currentDevice;

#pragma mark - Battery Monitor

/// The battery status monitor for devices that support this feature.
@property (nonatomic, readonly) DSLBatteryMonitor *batteryMonitor;

/// Starts or stops receiving changes to the device's battery status.
///
/// When set to `YES`, you can observe the `DSLDeviceParameterDidChangeNotification` with
/// the `DSLDeviceParameterKey` user info value of `DSLDeviceParameterBattery` to
/// receive notifications for each battery status change on supported devices.
/// ///
/// Defaults to `NO`.
@property(nonatomic, getter=isBatteryMonitoringEnabled) BOOL batteryMonitoringEnabled;

#pragma mark - Lower Power Mode

/// The Low Power Mode monitor for devices that support this feature.
@property (nonatomic, readonly) DSLLowPowerModeMonitor *lowPowerModeMonitor;

/// Starts or stops receiving changes to the device's Low Power Mode.
///
/// When set to `YES`, you can observe the `DSLDeviceParameterDidChangeNotification` with
/// the `DSLDeviceParameterKey` user info value of `DSLDeviceParameterLowPowerMode` to
/// receive notifications for each Low Power Mode change on supported devices.
///
/// Defaults to `NO`.
@property(nonatomic, getter=isLowPowerModeMonitoringEnabled) BOOL lowPowerModeMonitoringEnabled;

#pragma mark -

- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
