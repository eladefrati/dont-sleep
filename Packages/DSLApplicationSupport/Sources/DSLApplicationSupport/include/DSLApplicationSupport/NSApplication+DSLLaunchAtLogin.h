//
//  NSApplication+DSLLaunchAtLogin.h
//  DSLApplicationSupport
//
//  Created by Marcel Dierkes on 25.12.17.
//  Copyright © 2017 Marcel Dierkes. All rights reserved.
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSApplication (DSLLaunchAtLogin)

/// Launches the app at login when enabled
@property (nonatomic, getter=dsl_isLaunchAtLoginEnabled) BOOL dsl_launchAtLoginEnabled;

/// Migrates the application login service from `SMLoginItemSetEnabled` to
/// `SMAppService` on macOS 13.0.
- (void)dsl_migrateLaunchAtLoginToAppServiceIfNeeded API_AVAILABLE(macos(13.0));

@end

NS_ASSUME_NONNULL_END
