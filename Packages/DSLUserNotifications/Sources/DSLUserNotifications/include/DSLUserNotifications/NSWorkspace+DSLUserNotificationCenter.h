//
//  NSWorkspace+DSLUserNotificationCenter.h
//  DSLUserNotifications
//
//  Created by Marcel Dierkes on 20.02.21.
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^DSLOpenNotificationsCompletionHandler)(NSRunningApplication *_Nullable,
                                                     NSError *_Nullable);

@interface NSWorkspace (DSLUserNotificationCenter)

/// Opens the notifications pane in System Settings.
/// @param completionHandler An optional completion handler, called on a private queue
- (void)dsl_openNotificationSettingsWithCompletionHandler:(nullable DSLOpenNotificationsCompletionHandler)completionHandler API_AVAILABLE(macos(11.0));

@end

NS_ASSUME_NONNULL_END
