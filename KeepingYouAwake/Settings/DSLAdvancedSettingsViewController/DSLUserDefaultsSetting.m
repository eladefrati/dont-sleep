//
//  DSLUserDefaultsSetting.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 18.12.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import "DSLUserDefaultsSetting.h"

@interface DSLUserDefaultsSetting ()
@property (copy, nonatomic, readwrite) NSString *title;
@property (copy, nonatomic, readwrite) NSString *key;
@end

@implementation DSLUserDefaultsSetting

- (instancetype)initWithTitle:(NSString *)title key:(NSString *)key
{
    NSParameterAssert(title);
    NSParameterAssert(key);
    
    self = [super init];
    if(self)
    {
        self.title = title;
        self.key = key;
        self.enabled = YES;
    }
    return self;
}

#pragma mark - Value

- (BOOL)value
{
    return [NSUserDefaults.standardUserDefaults boolForKey:self.key];
}

- (void)setValue:(BOOL)value
{
    [self willChangeValueForKey:@"value"];
    if(value == YES) {
        [NSUserDefaults.standardUserDefaults setBool:value forKey:self.key];
    }
    else
    {
        [NSUserDefaults.standardUserDefaults removeObjectForKey:self.key];
    }
    [self didChangeValueForKey:@"value"];
    
    [NSUserDefaults.standardUserDefaults synchronize];
}

#pragma mark - Reset

- (void)reset
{
    [NSUserDefaults.standardUserDefaults removeObjectForKey:self.key];
}

@end
