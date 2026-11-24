//
//  NSApplication+DSLLaunchAtLogin.m
//  DSLApplicationSupport
//
//  Created by Marcel Dierkes on 25.12.17.
//  Copyright © 2017 Marcel Dierkes. All rights reserved.
//

#import <DSLApplicationSupport/NSApplication+DSLLaunchAtLogin.h>
#import <ServiceManagement/ServiceManagement.h>
#import <DSLCommon/DSLCommon.h>
#import "DSLApplicationSupportLog.h"

@implementation NSApplication (DSLLaunchAtLogin)

- (BOOL)dsl_isLaunchAtLoginEnabled
{
    if(@available(macOS 13.0, *))
    {
        return DSLLaunchAtLoginAppServiceIsEnabled();
    }
    else
    {
        return DSLLaunchAtLoginLoginItemIsEnabled();
    }
}

- (BOOL)dsl_launchAtLoginEnabled
{
    return [self dsl_isLaunchAtLoginEnabled];
}

- (void)setDsl_launchAtLoginEnabled:(BOOL)launchAtLoginEnabled
{
    [self willChangeValueForKey:@"dsl_launchAtLoginEnabled"];
    
    if(@available(macOS 13.0, *))
    {
        return DSLLaunchAtLoginAppServiceSetEnabled(launchAtLoginEnabled);
    }
    else
    {
        return DSLLaunchAtLoginLoginItemSetEnabled(launchAtLoginEnabled);
    }
    
    [self didChangeValueForKey:@"dsl_launchAtLoginEnabled"];
}

#pragma mark - Migration

- (void)dsl_migrateLaunchAtLoginToAppServiceIfNeeded
{
    if(DSLLaunchAtLoginUserDefaultExists() == NO) { return; }
    
    if(DSLLaunchAtLoginLoginItemIsEnabled())
    {
        DSLLaunchAtLoginLoginItemSetEnabled(NO);
        DSLLaunchAtLoginAppServiceSetEnabled(YES);
    }
    
    DSLLaunchAtLoginUserDefaultReset();
}

#pragma mark - SMAppService

NS_INLINE BOOL DSLLaunchAtLoginAppServiceIsEnabled() API_AVAILABLE(macos(13.0))
{
    Auto status = SMAppService.mainAppService.status;
    if(status == SMAppServiceStatusRequiresApproval)
    {
        [SMAppService openSystemSettingsLoginItems];
    }
    
    return status == SMAppServiceStatusEnabled;
}

NS_INLINE void DSLLaunchAtLoginAppServiceSetEnabled(BOOL enabled) API_AVAILABLE(macos(13.0))
{
    Auto appService = SMAppService.mainAppService;
    
    if(enabled == YES)
    {
        NSError *error;
        [appService registerAndReturnError:&error];
        
        if(error != nil)
        {
            os_log_error(DSLApplicationSupportLog(), "Failed to register launch at login %{public}@", error.userInfo);
        }
    }
    else
    {
        NSError *error;
        [appService unregisterAndReturnError:&error];
        
        if(error != nil)
        {
            os_log_error(DSLApplicationSupportLog(), "Failed to unregister launch at login %{public}@", error.userInfo);
        }
    }
}

#pragma mark - User Default (Legacy)

static NSString * const DSLLauncherBundleIdentifier = @"com.eladefrati.dont-sleep.Launcher";
static NSString * const DSLLauncherStateUserDefaultsKey = @"com.eladefrati.dont-sleep.LaunchAtLogin";

NS_INLINE BOOL DSLLaunchAtLoginUserDefaultExists()
{
    Auto defaults = NSUserDefaults.standardUserDefaults;
    return [defaults objectForKey:DSLLauncherStateUserDefaultsKey] != nil;
}

NS_INLINE BOOL DSLLaunchAtLoginUserDefaultIsEnabled()
{
    Auto defaults = NSUserDefaults.standardUserDefaults;
    return [defaults boolForKey:DSLLauncherStateUserDefaultsKey];
}

NS_INLINE BOOL DSLLaunchAtLoginUserDefaultSetEnabled(BOOL enabled)
{
    Auto defaults = NSUserDefaults.standardUserDefaults;
    [defaults setBool:enabled forKey:DSLLauncherStateUserDefaultsKey];
}

NS_INLINE BOOL DSLLaunchAtLoginUserDefaultReset()
{
    Auto defaults = NSUserDefaults.standardUserDefaults;
    [defaults removeObjectForKey:DSLLauncherStateUserDefaultsKey];
}

#pragma mark - SMLoginItemSetEnabled (Legacy)

NS_INLINE BOOL DSLLaunchAtLoginLoginItemIsEnabled()
{
    BOOL enabled = DSLLaunchAtLoginUserDefaultIsEnabled();
    Boolean success = SMLoginItemSetEnabled((__bridge CFStringRef)DSLLauncherBundleIdentifier, (Boolean)enabled);
    if(success == false)
    {
        os_log_fault(DSLApplicationSupportLog(), "Failed to set login item to %{public}@", @(enabled));
    }
    return enabled;
}

NS_INLINE void DSLLaunchAtLoginLoginItemSetEnabled(BOOL enabled)
{
    Boolean success = SMLoginItemSetEnabled((__bridge CFStringRef)DSLLauncherBundleIdentifier, (Boolean)enabled);
    if(success == true)
    {
        DSLLaunchAtLoginUserDefaultSetEnabled(enabled);
    }
    else
    {
        os_log_fault(DSLApplicationSupportLog(), "Failed to set login item to %{public}@", @(enabled));
    }
}

@end
