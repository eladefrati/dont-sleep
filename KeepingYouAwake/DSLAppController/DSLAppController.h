//
//  DSLAppController.h
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 17.10.14.
//  Copyright (c) 2014 Marcel Dierkes. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <DSLSleepWakeTimer/DSLSleepWakeTimer.h>
#import <DSLDeviceInfo/DSLDeviceInfo.h>
#import <DSLApplicationEvents/DSLApplicationEvents.h>
#import <DSLApplicationSupport/DSLApplicationSupport.h>
#import <DSLStatusItemUI/DSLStatusItemUI.h>

NS_ASSUME_NONNULL_BEGIN

@interface DSLAppController : NSObject

/// The associated DSLSleepWakeTimer instance of this app controller.
@property (nonatomic, readonly) DSLSleepWakeTimer *sleepWakeTimer;

/// Controls the display a action handling for the status bar item.
@property (nonatomic, readonly) DSLStatusItemController *statusItemController;

@end

NS_ASSUME_NONNULL_END
