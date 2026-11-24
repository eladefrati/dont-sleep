//
//  NSURL+DSLUserNotificationCenter.h
//  DSLUserNotifications
//
//  Created by Marcel Dierkes on 20.02.21.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSURL (DSLUserNotificationCenter)
@property (class, nonatomic, readonly) NSURL *dsl_notificationSettingsURL;
@end

NS_ASSUME_NONNULL_END
