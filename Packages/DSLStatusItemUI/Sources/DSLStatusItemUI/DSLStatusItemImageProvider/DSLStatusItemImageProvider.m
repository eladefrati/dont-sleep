//
//  DSLStatusItemImageProvider.m
//  DSLStatusItemUI
//
//  Created by Marcel Dierkes on 17.08.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import "DSLStatusItemImageProvider+Private.h"
#import <DSLCommon/DSLCommon.h>
#import "NSURL+DSLStatusItemImage.h"
#import "NSImage+DSLStatusItemImage.h"

@implementation DSLStatusItemImageProvider

+ (DSLStatusItemImageProvider *)currentProvider
{
    static DSLStatusItemImageProvider *provider;
    static dispatch_once_t onceToken;
    
    dispatch_once(&onceToken, ^{
        provider = self.customProvider ?: self.standardProvider;
    });
    
    return provider;
}

+ (DSLStatusItemImageProvider *)standardProvider
{
    static DSLStatusItemImageProvider *provider;
    static dispatch_once_t onceToken;
    
    dispatch_once(&onceToken, ^{
        provider = [[self alloc] initWithActiveIconName:NSImage.dsl_defaultActiveIconImage
                                       inactiveIconName:NSImage.dsl_defaultInactiveIconImage];
    });
    
    return provider;
}

+ (DSLStatusItemImageProvider *)customProvider
{
    static DSLStatusItemImageProvider *provider;
    static dispatch_once_t onceToken;
    
    dispatch_once(&onceToken, ^{
        if(DSLCustomIconImageFilesExist() == NO)
        {
            provider = nil;
            return;
        }
        
        provider = [[self alloc] initWithActiveIconName:NSImage.dsl_customActiveIconImage
                                       inactiveIconName:NSImage.dsl_customInactiveIconImage];
    });
    
    return provider;
}

#pragma mark -

- (instancetype)initWithActiveIconName:(NSImage *)activeIcon inactiveIconName:(NSImage *)inactiveIcon
{
    NSParameterAssert(activeIcon);
    NSParameterAssert(inactiveIcon);
    
    self = [super init];
    if(self)
    {
        self.activeIconImage = activeIcon;
        self.inactiveIconImage = inactiveIcon;
    }
    return self;
}

@end
