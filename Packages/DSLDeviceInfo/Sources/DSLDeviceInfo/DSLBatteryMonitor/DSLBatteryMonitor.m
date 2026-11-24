//
//  DSLBatteryMonitor.m
//  DSLDeviceInfo
//
//  Created by Marcel Dierkes on 21.12.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import "DSLBatteryMonitor+Private.h"
#import <IOKit/ps/IOPowerSources.h>
#import <DSLCommon/DSLCommon.h>

const CGFloat DSLBatteryCapacityUnavailable = -1.0;

static void DSLBatteryMonitorChangeHandler(void *context);

@implementation DSLBatteryMonitor

- (void)dealloc
{
    [self unregisterFromCapacityChanges];
}

- (BOOL)hasBattery
{
    Auto powerSourceInfos = [self powerSourceInfos];
    if(powerSourceInfos == nil)
    {
        return NO;
    }
    
    Auto key = [NSString stringWithUTF8String:kIOPSTypeKey];
    Auto internalBatteryTypeKey = [NSString stringWithUTF8String:kIOPSInternalBatteryType];
    NSString *batteryType = powerSourceInfos[key];
    return [batteryType isEqualToString:internalBatteryTypeKey];
}

- (CGFloat)currentCapacity
{
    Auto powerSourceInfos = [self powerSourceInfos];
    if(powerSourceInfos == nil)
    {
        return DSLBatteryCapacityUnavailable;
    }
    
    Auto key = [NSString stringWithUTF8String:kIOPSCurrentCapacityKey];
    NSNumber *capacity = powerSourceInfos[key];
    if(capacity == nil)
    {
        return DSLBatteryCapacityUnavailable;
    }
    
    return capacity.floatValue;
}

- (DSLDeviceBatteryState)state
{
    Auto powerSourceInfos = [self powerSourceInfos];
    if(powerSourceInfos == nil)
    {
        return DSLDeviceBatteryStateUnknown;
    }
    
    Auto key = [NSString stringWithUTF8String:kIOPSPowerSourceStateKey];
    NSString *powerSourceState = powerSourceInfos[key];
    if([powerSourceState isEqualToString:[NSString stringWithUTF8String:kIOPSBatteryPowerValue]])
    {
        return DSLDeviceBatteryStateUnplugged;
    }
    else if([powerSourceState isEqualToString:[NSString stringWithUTF8String:kIOPSACPowerValue]])
    {
        Auto key = [NSString stringWithUTF8String:kIOPSIsChargingKey];
        Auto charging = (NSNumber *)powerSourceInfos[key];
        if([charging isEqualToNumber:@YES])
        {
            return DSLDeviceBatteryStateCharging;
        }
        else
        {
            Auto key = [NSString stringWithUTF8String:kIOPSIsChargedKey];
            Auto charged = (NSNumber *)powerSourceInfos[key];
            if([charged isEqualToNumber:@YES])
            {
                return DSLDeviceBatteryStateFull;
            }
        }
    }
    
    return DSLDeviceBatteryStateUnknown;
}

- (nullable NSDictionary *)powerSourceInfos
{
    Auto blob = IOPSCopyPowerSourcesInfo();
    Auto sourcesList = IOPSCopyPowerSourcesList(blob);
    CFRelease(blob);
    
    if(CFArrayGetCount(sourcesList) == 0) {
        CFRelease(sourcesList);
        return nil;
    }
    
    Auto powerSource = IOPSGetPowerSourceDescription(blob, CFArrayGetValueAtIndex(sourcesList, 0));
    CFRetain(powerSource);
    CFRelease(sourcesList);
    
    CFAutorelease(powerSource);
    return (__bridge NSDictionary *)powerSource;
}

#pragma mark - Capacity Change Handler

- (BOOL)isRegistered
{
    return self.runLoopSource != nil;
}

- (void)registerForCapacityChangesIfNeeded
{
    if(self.runLoopSource != nil) { return; }
    
    Auto runLoopSource = IOPSNotificationCreateRunLoopSource(DSLBatteryMonitorChangeHandler, (__bridge void *)self);
    CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, kCFRunLoopDefaultMode);
    
    self.runLoopSource = runLoopSource;
    CFRelease(runLoopSource);
}

- (void)unregisterFromCapacityChanges
{
    if(self.runLoopSource == nil) { return; }
    
    CFRunLoopRemoveSource(CFRunLoopGetCurrent(), self.runLoopSource, kCFRunLoopDefaultMode);
    self.runLoopSource = nil;
}

@end

#pragma mark - DSLBatteryMonitorChangeHandler

static void DSLBatteryMonitorChangeHandler(void *context)
{
    Auto batteryMonitor = (__bridge DSLBatteryMonitor *)context;
    if(batteryMonitor.capacityChangeHandler)
    {
        batteryMonitor.capacityChangeHandler(batteryMonitor.currentCapacity);
    }
}
