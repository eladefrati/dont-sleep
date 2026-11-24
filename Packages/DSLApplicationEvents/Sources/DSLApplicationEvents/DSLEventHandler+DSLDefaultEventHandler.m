//
//  DSLEventHandler+DSLDefaultEventHandler.m
//  DSLApplicationEvents
//
//  Created by Marcel Dierkes on 09.05.22.
//

#import <DSLApplicationEvents/DSLEventHandler+DSLDefaultEventHandler.h>
#import <ApplicationServices/ApplicationServices.h>
#import <DSLCommon/DSLCommon.h>

@implementation DSLEventHandler (DSLDefaultEventHandler)

- (void)registerAsDefaultEventHandler
{
    Auto eventManager = NSAppleEventManager.sharedAppleEventManager;
    [eventManager setEventHandler:self
                      andSelector:@selector(handleGetURLEvent:withReplyEvent:)
                    forEventClass:kInternetEventClass
                       andEventID:kAEGetURL];
}

- (void)handleGetURLEvent:(NSAppleEventDescriptor *)event withReplyEvent:(NSAppleEventDescriptor *)reply
{
    Auto parameter = [event paramDescriptorForKeyword:keyDirectObject].stringValue;
    [self handleEventForURL:[NSURL URLWithString:parameter]];
}

@end
