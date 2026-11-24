//
//  NSBundle+DSLVersion.m
//  DSLApplicationSupport
//
//  Created by Marcel Dierkes on 30.03.21.
//  Copyright © 2021 Marcel Dierkes. All rights reserved.
//

#import <DSLApplicationSupport/NSBundle+DSLVersion.h>
#import <DSLCommon/DSLCommon.h>

static NSString * const DSLShortVersionKey = @"CFBundleShortVersionString";

@implementation NSBundle (DSLVersion)

- (NSString *)dsl_shortVersionString
{
    return self.infoDictionary[DSLShortVersionKey];
}

@end
