//
//  KYAAppDelegate.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 17.10.14.
//  Copyright (c) 2014 Marcel Dierkes. All rights reserved.
//

#import "KYAAppDelegate.h"
#import <KYACommon/KYACommon.h>
#import "KYASettingsWindow.h"

@interface KYAAppDelegate ()
@property (weak, nonatomic, nullable) KYASettingsWindow *settingsWindow;
@end

@implementation KYAAppDelegate

- (void)applicationDidFinishLaunching:(NSNotification *)notification
{
    if(@available(macOS 13.0, *))
    {
        [NSApplication.sharedApplication kya_migrateLaunchAtLoginToAppServiceIfNeeded];
    }
}

- (BOOL)applicationShouldHandleReopen:(NSApplication *)sender hasVisibleWindows:(BOOL)hasVisibleWindows
{
    // Let's ignore all reopen requests in the first 5 seconds of the app's runtime.
    // Sometimes multiple reopen events are sent on app launch, which we don't want to handle.
    Auto launchDate = NSRunningApplication.currentApplication.launchDate;
    if(hasVisibleWindows == NO && [[launchDate dateByAddingTimeInterval:5.0f] compare:[NSDate date]] == NSOrderedAscending)
    {
        [self showSettingsWindow:sender];
    }
    return NO;
}

#pragma mark - Settings Window

- (void)showSettingsWindow:(id)sender
{
    if(@available(macOS 14.0, *))
    {
        [NSApplication.sharedApplication activate];
    }
    else
    {
        [NSApplication.sharedApplication activateIgnoringOtherApps:YES];
    }
    
    AutoVar settingsWindow = self.settingsWindow;
    if(settingsWindow == nil)
    {
        settingsWindow = [[KYASettingsWindow alloc] initWithAdditionalTabViewItems:nil];
        self.settingsWindow = settingsWindow;
    }
    [settingsWindow makeKeyAndOrderFront:sender];
    // Activation is only a request since macOS 14 and can be refused when the app was not
    // active, e.g. on control-click of the menu bar icon; bring the window up regardless.
    [settingsWindow orderFrontRegardless];
}

@end
