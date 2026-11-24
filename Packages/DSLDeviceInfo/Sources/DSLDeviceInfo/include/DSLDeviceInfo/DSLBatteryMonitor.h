//
//  DSLBatteryMonitor.h
//  DSLDeviceInfo
//
//  Created by Marcel Dierkes on 21.12.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <DSLCommon/DSLExport.h>

NS_ASSUME_NONNULL_BEGIN

DSL_EXPORT const CGFloat DSLBatteryCapacityUnavailable;

/// The battery state of the device.
typedef NS_ENUM(NSUInteger, DSLDeviceBatteryState)
{
    /// The battery state for the device cannot be determined.
    DSLDeviceBatteryStateUnknown = 0,
    /// The device is not plugged into power; the battery is discharging.
    DSLDeviceBatteryStateUnplugged,
    /// The device is plugged into power and the battery is less than 100% charged.
    DSLDeviceBatteryStateCharging,
    /// The device is plugged into power and the battery is less than 100% charged.
    DSLDeviceBatteryStateFull,
};

/// Monitors the status for the device's battery.
@interface DSLBatteryMonitor : NSObject

/// Returns `YES` if the current device actually has a built-in battery.
@property (nonatomic, readonly) BOOL hasBattery;

/// Returns the current battery charging level of the internal battery,
/// or `DSLBatteryCapacityUnavailable`.
@property (nonatomic, readonly) CGFloat currentCapacity;

/// The battery state for the device.
@property (nonatomic, readonly) DSLDeviceBatteryState state;

@end

NS_ASSUME_NONNULL_END
