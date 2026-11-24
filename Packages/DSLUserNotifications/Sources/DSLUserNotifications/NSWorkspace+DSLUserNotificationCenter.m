//
//  NSWorkspace+DSLUserNotificationCenter.m
//  DSLUserNotifications
//
//  Created by Marcel Dierkes on 20.02.21.
//

#import <DSLUserNotifications/NSWorkspace+DSLUserNotificationCenter.h>
#import <DSLCommon/DSLCommon.h>
#import <DSLUserNotifications/NSURL+DSLUserNotificationCenter.h>

@implementation NSWorkspace (DSLUserNotificationCenter)

- (void)dsl_openNotificationSettingsWithCompletionHandler:(DSLOpenNotificationsCompletionHandler)completionHandler
{
    Auto prefURL = NSURL.dsl_notificationSettingsURL;
    Auto config = [NSWorkspaceOpenConfiguration configuration];
    config.addsToRecentItems = NO;
    
    [self openApplicationAtURL:prefURL
                 configuration:config
             completionHandler:^(NSRunningApplication *app, NSError *error) {
        if(completionHandler != nil)
        {
            completionHandler(app, error);
        }
    }];
}

@end
