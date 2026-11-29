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
static NSString * const DSLCommitKey = @"DSLCommit";

@implementation NSBundle (DSLVersion)

- (NSString *)dsl_shortVersionString
{
    return self.infoDictionary[DSLShortVersionKey];
}

- (NSString *)dsl_commit
{
    return self.infoDictionary[DSLCommitKey];
}

- (NSString *)dsl_versionWithCommit
{
    NSString *commit = self.dsl_commit;
    if(commit.length == 0)
    {
        return self.dsl_shortVersionString;
    }
    return [NSString stringWithFormat:@"%@ (%@)", self.dsl_shortVersionString, commit];
}

@end
