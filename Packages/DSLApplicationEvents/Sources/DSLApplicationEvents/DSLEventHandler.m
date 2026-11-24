//
//  DSLEventHandler.m
//  DSLApplicationEvents
//
//  Created by Marcel Dierkes on 31.03.15.
//  Copyright (c) 2015 Marcel Dierkes. All rights reserved.
//

#import <DSLApplicationEvents/DSLEventHandler.h>
#import <DSLCommon/DSLCommon.h>

@interface DSLEventHandler ()
@property (nonatomic) dispatch_queue_t eventQueue;
@property (nonatomic) NSMapTable *eventTable;
@property (nonatomic) os_log_t log;
@end

@implementation DSLEventHandler

+ (instancetype)defaultHandler
{
    static dispatch_once_t once;
    static DSLEventHandler *handler;
    dispatch_once(&once, ^{
        handler = [self new];
    });
    return handler;
}

- (instancetype)init
{
    self = [super init];
    if(self)
    {
        self.eventQueue = dispatch_queue_create("com.eladefrati.dont-sleep.EventQueue", DISPATCH_QUEUE_SERIAL);
        self.eventTable = [NSMapTable strongToStrongObjectsMapTable];
        self.log = DSLLogCreateWithCategory("ApplicationEvents");
    }
    return self;
}

- (void)dealloc
{
    self.eventQueue = nil;
    self.eventTable = nil;
}


#pragma mark - Event Handling

- (void)handleEventForURL:(NSURL *)URL
{
    if(URL == nil) { return; }
    
    AutoWeak weakSelf = self;
    dispatch_async(self.eventQueue, ^{
        Auto event = [weakSelf eventForURL:URL];
        
        DSLEventHandlerActionBlock actionBlock = [self.eventTable objectForKey:event.name];
        if(actionBlock)
        {
            os_log(self.log, "Handling event:\n%{public}@\nfor URL: %{public}@", event, URL);
            // Perform the action block on main queue, but in sync with the event queue
            dispatch_sync(dispatch_get_main_queue(), ^{
                actionBlock(event);
            });
        }
    });
}

- (nullable DSLEvent *)eventForURL:(nonnull NSURL *)URL
{
    Auto URLComponents = [NSURLComponents componentsWithURL:URL resolvingAgainstBaseURL:YES];
    Auto path = URL.lastPathComponent;
    
    // Destructure NSURLQueryItems into basic dictionary values
    Auto arguments = [NSMutableDictionary dictionary];
    for(NSURLQueryItem *queryItem in URLComponents.queryItems)
    {
        AutoVar value = queryItem.value;
        if(!value)
        {
            // fall back to an empty string if the value is nil
            value = @"";
        }
        arguments[queryItem.name] = value;
    }
    
    return [[DSLEvent alloc] initWithName:path arguments:arguments.count > 0 ? arguments : nil];
}

#pragma mark - Event Registration

- (void)registerActionNamed:(NSString *)actionName block:(DSLEventHandlerActionBlock)block
{
    [self.eventTable setObject:block forKey:actionName];
}

- (void)removeActionNamed:(NSString *)actionName
{
    [self.eventTable removeObjectForKey:actionName];
}

@end
