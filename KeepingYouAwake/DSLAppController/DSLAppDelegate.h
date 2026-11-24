//
//  DSLAppDelegate.h
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 17.10.14.
//  Copyright (c) 2014 Marcel Dierkes. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <DSLApplicationSupport/DSLApplicationSupport.h>

NS_ASSUME_NONNULL_BEGIN

@interface DSLAppDelegate : NSObject <NSApplicationDelegate>

- (IBAction)showSettingsWindow:(id)sender;

@end

NS_ASSUME_NONNULL_END
