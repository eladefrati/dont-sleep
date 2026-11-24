//
//  DSLDisplayParameters.m
//  DSLApplicationSupport
//
//  Created by Marcel Dierkes on 16.12.24.
//  Copyright © 2024 Marcel Dierkes. All rights reserved.
//

#import <DSLApplicationSupport/DSLDisplayParameters.h>
#import <DSLCommon/DSLCommon.h>
#import <CoreGraphics/CoreGraphics.h>

static const NSUInteger DSLDisplayCountMax = 64u;

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wgnu-folding-constant"

NSUInteger DSLDisplayParametersGetNumberOfExternalDisplays()
{
    CGDirectDisplayID displaysIDs[DSLDisplayCountMax];
    uint32_t numberOfDisplays = 0;
    CGError result = CGGetActiveDisplayList(DSLDisplayCountMax, displaysIDs, &numberOfDisplays);
    if(result != kCGErrorSuccess)
    {
        // Fall back to the NSScreen lookup
        return NSScreen.screens.count;
    }
    
    Auto displayIDs = [NSMutableSet<NSNumber *> new];
    
    for(NSUInteger i = 0; i < DSLDisplayCountMax; i++)
    {
        CGDirectDisplayID display = displaysIDs[i];
        if(display == kCGNullDirectDisplay || CGDisplayPixelsWide(display) == 0 || CGDisplayPixelsWide(display) == 1)
        {
            continue;
        }
        
        if([displayIDs containsObject:@(display)])
        {
            continue;
        }
        
        BOOL isMain = CGDisplayIsMain(display);
        if(isMain == YES)
        {
            continue;
        }
        
        [displayIDs addObject:@(display)];
    }
    
    return displayIDs.count;
}

#pragma clang diagnostic pop
