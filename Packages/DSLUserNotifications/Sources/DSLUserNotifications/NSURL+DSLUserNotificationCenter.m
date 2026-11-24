//
//  NSURL+DSLUserNotificationCenter.m
//  DSLUserNotifications
//
//  Created by Marcel Dierkes on 20.02.21.
//

#import <DSLUserNotifications/NSURL+DSLUserNotificationCenter.h>
#import <DSLCommon/DSLCommon.h>

@implementation NSURL (DSLUserNotificationCenter)

+ (NSURL *)dsl_notificationSettingsURL
{
    return [self URLWithString:@"x-apple.systempreferences:com.apple.preference.notifications"];
}

@end
