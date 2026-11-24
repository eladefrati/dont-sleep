//
//  DSLUserNotificationCenter.m
//  DSLUserNotifications
//
//  Created by Marcel Dierkes on 13.02.21.
//

#import <DSLUserNotifications/DSLUserNotificationCenter.h>
#import <UserNotifications/UserNotifications.h>
#import <DSLCommon/DSLCommon.h>

@interface DSLUserNotificationCenter () <UNUserNotificationCenterDelegate>
@property (nonatomic) UNUserNotificationCenter *center;
@property (nonatomic) NSMutableDictionary<NSString *, UNNotificationCategory *> *categories;
@property (nonatomic) os_log_t log;
@end

@interface DSLUserNotification ()
- (UNNotificationContent *)createNotificationContent;
@end

@implementation DSLUserNotificationCenter

+ (instancetype)sharedCenter
{
    static dispatch_once_t once;
    static DSLUserNotificationCenter *sharedCenter;
    dispatch_once(&once, ^{
        sharedCenter = [self new];
    });
    return sharedCenter;
}

- (instancetype)init
{
    return [self initWithUserNotificationCenter:UNUserNotificationCenter.currentNotificationCenter];
}

- (instancetype)initWithUserNotificationCenter:(UNUserNotificationCenter *)center
{
    NSParameterAssert(center);
    self = [super init];
    if(self)
    {
        self.center = center;
        self.categories = [NSMutableDictionary new];
        self.log = DSLLogCreateWithCategory("UserNotifications");
        center.delegate = self;
    }
    return self;
}

#pragma mark - Authorization Status

- (void)getAuthorizationStatusWithCompletion:(void(^)(DSLUserNotificationAuthorizationStatus))completion
{
    NSParameterAssert(completion);
    
    [self.center getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings *settings) {
        DSLUserNotificationAuthorizationStatus authStatus;
        switch(settings.authorizationStatus)
        {
            case UNAuthorizationStatusNotDetermined:
                authStatus = DSLUserNotificationAuthorizationStatusUndetermined;
                break;
            case UNAuthorizationStatusProvisional:
                // fallthrough
            case DSLUserNotificationAuthorizationStatusGranted:
                authStatus = DSLUserNotificationAuthorizationStatusGranted;
                break;
            default:
                authStatus = DSLUserNotificationAuthorizationStatusDenied;
                break;
        }
        
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(authStatus);
        });
    }];
}

- (void)requestAuthorizationWithCompletion:(DSLUserNotificationsAuthorizationCompletion)completion
{
    UNAuthorizationOptions options = UNAuthorizationOptionAlert | UNAuthorizationOptionProvisional;
    [self.center requestAuthorizationWithOptions:options completionHandler:^(BOOL granted, NSError *error) {
        DSLUserNotificationAuthorizationStatus status;
        if(error != nil)
        {
            os_log_error(self.log, "Failed to request notification access: %{public}@", error.userInfo);
            status = DSLUserNotificationAuthorizationStatusDenied;
        }
        else if(granted == YES)
        {
            status = DSLUserNotificationAuthorizationStatusGranted;
        }
        else
        {
            status = DSLUserNotificationAuthorizationStatusUndetermined;
        }
        
        if(completion != nil)
        {
            dispatch_async(dispatch_get_main_queue(), ^{
                completion(status, error);
            });
        }
    }];
}

- (void)requestAuthorizationIfUndetermined
{
    [self.center getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings *settings) {
        if(settings.authorizationStatus == UNAuthorizationStatusNotDetermined)
        {
            [self requestAuthorizationWithCompletion:nil];
        }
    }];
}

- (void)getAlertsVisibleWithCompletion:(void(^)(BOOL visible))completion
{
    NSParameterAssert(completion);

    [self.center getNotificationSettingsWithCompletionHandler:^(UNNotificationSettings *settings) {
        // alertSetting is not used: with notifications allowed as banners, macOS reports it
        // as not supported.
        BOOL visible = settings.authorizationStatus == UNAuthorizationStatusAuthorized
            && settings.alertStyle != UNAlertStyleNone;
        os_log(self.log, "Notifications show: %{public}@ (authorization %ld, style %ld).",
               @(visible), (long)settings.authorizationStatus, (long)settings.alertStyle);
        dispatch_async(dispatch_get_main_queue(), ^{
            completion(visible);
        });
    }];
}

#pragma mark - Categories and Actions

- (void)registerCategoryWithIdentifier:(NSString *)categoryIdentifier
                      actionIdentifier:(NSString *)actionIdentifier
                           actionTitle:(NSString *)actionTitle
{
    NSParameterAssert(categoryIdentifier);
    NSParameterAssert(actionIdentifier);
    NSParameterAssert(actionTitle);

    Auto action = [UNNotificationAction actionWithIdentifier:actionIdentifier
                                                       title:actionTitle
                                                     options:UNNotificationActionOptionNone];
    Auto category = [UNNotificationCategory categoryWithIdentifier:categoryIdentifier
                                                           actions:@[action]
                                                 intentIdentifiers:@[]
                                                           options:UNNotificationCategoryOptionNone];
    self.categories[categoryIdentifier] = category;
    [self.center setNotificationCategories:[NSSet setWithArray:self.categories.allValues]];
}

#pragma mark - UNUserNotificationCenterDelegate

- (void)userNotificationCenter:(UNUserNotificationCenter *)center
       willPresentNotification:(UNNotification *)notification
         withCompletionHandler:(void (^)(UNNotificationPresentationOptions))completionHandler
{
    // Without a delegate the system shows nothing while the app is active; that stays so for
    // every notification but those with an action, which must be seen in time to be used.
    Auto categoryIdentifier = notification.request.content.categoryIdentifier;
    BOOL registered = self.categories[categoryIdentifier] != nil;
    completionHandler(registered
                      ? UNNotificationPresentationOptionBanner | UNNotificationPresentationOptionList
                      : UNNotificationPresentationOptionNone);
}

- (void)userNotificationCenter:(UNUserNotificationCenter *)center
didReceiveNotificationResponse:(UNNotificationResponse *)response
         withCompletionHandler:(void (^)(void))completionHandler
{
    Auto actionIdentifier = response.actionIdentifier;
    BOOL isAction = ![actionIdentifier isEqualToString:UNNotificationDefaultActionIdentifier]
        && ![actionIdentifier isEqualToString:UNNotificationDismissActionIdentifier];
    Auto handler = self.actionHandler;
    if(isAction && handler != nil)
    {
        Auto notificationIdentifier = response.notification.request.identifier;
        dispatch_async(dispatch_get_main_queue(), ^{
            handler(notificationIdentifier, actionIdentifier);
        });
    }
    completionHandler();
}

#pragma mark - Notification Handling

- (void)clearAllDeliveredNotifications
{
    [self.center removeAllDeliveredNotifications];
}

- (void)removeNotificationWithIdentifier:(NSString *)identifier
{
    NSParameterAssert(identifier);
    [self.center removePendingNotificationRequestsWithIdentifiers:@[identifier]];
    [self.center removeDeliveredNotificationsWithIdentifiers:@[identifier]];
}

- (void)postNotification:(__kindof DSLUserNotification *)notification
{
    NSParameterAssert(notification);
    
    Auto content = [notification createNotificationContent];
    Auto identifier = notification.identifier;
    
    Auto request = [UNNotificationRequest requestWithIdentifier:identifier
                                                        content:content
                                                        trigger:nil];
    
    Auto log = self.log;
    [self.center addNotificationRequest:request withCompletionHandler:^(NSError *error) {
        if(error != nil)
        {
            os_log_error(log, "Failed to add notification request. %{public}@", error.userInfo);
        }
    }];
}

@end

@implementation DSLUserNotification

- (void)setLocalizedTitleWithKey:(NSString *)key arguments:(nullable NSArray *)arguments
{
    self.title = [NSString localizedUserNotificationStringForKey:key arguments:arguments];
}

- (void)setLocalizedSubtitleWithKey:(NSString *)key arguments:(nullable NSArray *)arguments
{
    self.subtitle = [NSString localizedUserNotificationStringForKey:key arguments:arguments];
}

- (void)setLocalizedBodyTextWithKey:(NSString *)key arguments:(nullable NSArray *)arguments
{
    self.bodyText = [NSString localizedUserNotificationStringForKey:key arguments:arguments];
}

- (UNNotificationContent *)createNotificationContent
{
    Auto content = [UNMutableNotificationContent new];
    content.title = self.title;
    content.subtitle = self.subtitle;
    content.body = self.bodyText;
    if(self.userInfo != nil)
    {
        content.userInfo = self.userInfo;
    }
    if(self.categoryIdentifier != nil)
    {
        content.categoryIdentifier = self.categoryIdentifier;
    }
    return [content copy];
}

@end
