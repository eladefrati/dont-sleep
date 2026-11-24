//
//  DSLBatterySettingsViewController.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 23.09.21.
//  Copyright © 2021 Marcel Dierkes. All rights reserved.
//

#import "DSLBatterySettingsViewController.h"
#import <DSLCommon/DSLCommon.h>
#import "DSLLocalizedStrings.h"
#import "DSLBatteryCapacityThreshold.h"

@interface DSLBatterySettingsViewController ()
@end

@implementation DSLBatterySettingsViewController

+ (NSImage *)tabViewItemImage
{
    return [NSImage imageWithSystemSymbolName:@"battery.100" accessibilityDescription:nil];
}

+ (NSString *)preferredTitle
{
    return DSL_SETTINGS_L10N_BATTERY;
}

- (BOOL)resizesView
{
    return YES;
}

#pragma mark - Device

- (DSLDevice *)device
{
    return DSLDevice.currentDevice;
}

#pragma mark - Battery Settings Did Change

- (void)batterySettingsDidChange:(id)sender
{
    Auto center = NSNotificationCenter.defaultCenter;
    [center postNotificationName:kDSLBatteryCapacityThresholdDidChangeNotification
                          object:nil];
}

@end
