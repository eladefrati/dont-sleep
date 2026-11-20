//
//  NSBundle+KYAVersion.m
//  KYAApplicationSupport
//
//  Created by Marcel Dierkes on 30.03.21.
//  Copyright © 2021 Marcel Dierkes. All rights reserved.
//

#import <KYAApplicationSupport/NSBundle+KYAVersion.h>
#import <KYACommon/KYACommon.h>

static NSString * const KYAShortVersionKey = @"CFBundleShortVersionString";

@implementation NSBundle (KYAVersion)

- (NSString *)kya_shortVersionString
{
    return self.infoDictionary[KYAShortVersionKey];
}

@end
