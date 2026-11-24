//
//  DSLGeneralSettingsViewController.h
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 18.12.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <DSLUserNotifications/DSLUserNotifications.h>
#import "DSLSettingsContentViewController.h"

/// Shows "General" settings.
@interface DSLGeneralSettingsViewController : DSLSettingsContentViewController

- (IBAction)openNotificationSettings:(nullable id)sender API_AVAILABLE(macos(11.0));

@end
