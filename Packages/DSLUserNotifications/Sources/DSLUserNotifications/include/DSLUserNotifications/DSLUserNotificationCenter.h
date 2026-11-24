//
//  DSLUserNotificationCenter.h
//  DSLUserNotifications
//
//  Created by Marcel Dierkes on 13.02.21.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@class DSLUserNotification;

/// Represents the current authorization status
/// for posting user notifications.
typedef NS_ENUM(NSUInteger, DSLUserNotificationAuthorizationStatus)
{
    /// The user has not been prompted for confirming the
    /// user notification authorization status.
    DSLUserNotificationAuthorizationStatusUndetermined = 0,
    
    /// The user has granted authorization for posting
    /// user notifications.
    DSLUserNotificationAuthorizationStatusGranted,
    
    /// The user denied authorization for posting user
    /// notifications.
    DSLUserNotificationAuthorizationStatusDenied,
};

typedef void(^DSLUserNotificationsAuthorizationCompletion)(DSLUserNotificationAuthorizationStatus, NSError *_Nullable);

/// Called on the main queue when the user picks an action button of a notification.
typedef void(^DSLUserNotificationActionHandler)(NSString *notificationIdentifier, NSString *actionIdentifier);

/// Manages authorization and posting of user notifications.
API_AVAILABLE(macos(11.0))
@interface DSLUserNotificationCenter : NSObject
/// The primary user notification center.
/// @note Prefer using this object instead of creating new instances.
@property (class, nonatomic, readonly) DSLUserNotificationCenter *sharedCenter;

/// Retrieves the current user notification authorization status.
/// @param completion A completion handler with the user's current
///                   authorization status; returns on the main queue
- (void)getAuthorizationStatusWithCompletion:(void(^)(DSLUserNotificationAuthorizationStatus))completion;

/// Requests authorization for posting user notifications.
/// @param completion An optional completion handler with the user's
///                   authorization status; returns on the main queue
- (void)requestAuthorizationWithCompletion:(nullable DSLUserNotificationsAuthorizationCompletion)completion;

/// A convenience method to request authorization for posting user
/// notifications when the user's authorization status is
/// `DSLUserNotificationAuthorizationStatusUndetermined`.
- (void)requestAuthorizationIfUndetermined;

/// Whether a posted notification appears on screen: the user allowed notifications (not only
/// quietly, as provisional authorization delivers them) with banners or alerts. A Focus that
/// silences the app cannot be detected. The completion runs on the main queue.
- (void)getAlertsVisibleWithCompletion:(void(^)(BOOL visible))completion;

/// Registers a notification category with one action button. Notifications of a registered
/// category are also shown while the app is active; others are not, as before.
- (void)registerCategoryWithIdentifier:(NSString *)categoryIdentifier
                      actionIdentifier:(NSString *)actionIdentifier
                           actionTitle:(NSString *)actionTitle;

/// Receives the action buttons the user picks; clicking a notification itself is not an action.
@property (copy, nonatomic, nullable) DSLUserNotificationActionHandler actionHandler;

/// Posts a user notification if the user has granted authorization.
/// @param notification A user notification
- (void)postNotification:(__kindof DSLUserNotification *)notification;

/// Removes all previously delivered user notifications from the
/// notification center.
- (void)clearAllDeliveredNotifications;

/// Removes a notification, whether it is still pending or already delivered.
- (void)removeNotificationWithIdentifier:(NSString *)identifier;

@end

/// A generic user notification object usable for creating
/// custom dedicated user notification subclasses.
API_AVAILABLE(macos(11.0))
@interface DSLUserNotification : NSObject

/// A unique notification identifier, used for grouping purposes.
@property (copy, nonatomic) NSString *identifier;

/// A short reason description.
/// @note Use the custom `-setLocalizedTitleWithKey:arguments:`
///       instead for setting this property.
@property (copy, nonatomic, nullable) NSString *title;

/// A short secondary reason description.
/// @note Use the custom `-setLocalizedSubtitleWithKey:arguments:`
///       instead for setting this property.
@property (copy, nonatomic, nullable) NSString *subtitle;

/// The user notification message.
/// @note Use the custom `-setLocalizedBodyTextWithKey:arguments:`
///       instead for setting this property.
@property (copy, nonatomic, nullable) NSString *bodyText;

/// Arbitrary custom information related to the user notification.
@property (copy, nonatomic, nullable) NSDictionary<id, id> *userInfo;

/// A category registered with the center, for its action button.
@property (copy, nonatomic, nullable) NSString *categoryIdentifier;

/// Sets the `title` value with a localization-aware string and arguments.
/// @param key A localized string key
/// @param arguments Optional localized string arguments
- (void)setLocalizedTitleWithKey:(NSString *)key
                       arguments:(nullable NSArray *)arguments;

/// Sets the `subtitle` value with a localization-aware string and arguments.
/// @param key A localized string key
/// @param arguments Optional localized string arguments
- (void)setLocalizedSubtitleWithKey:(NSString *)key
                          arguments:(nullable NSArray *)arguments;

/// Sets the `bodyText` value with a localization-aware string and arguments.
/// @param key A localized string key
/// @param arguments Optional localized string arguments
- (void)setLocalizedBodyTextWithKey:(NSString *)key
                          arguments:(nullable NSArray *)arguments;

@end

NS_ASSUME_NONNULL_END
