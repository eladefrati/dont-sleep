//
//  NSUserDefaults+DSLDefaultTimeInterval.m
//  DSLActivationDurations
//
//  Created by Marcel Dierkes on 23.02.22.
//

#import <DSLActivationDurations/NSUserDefaults+DSLDefaultTimeInterval.h>
#import <DSLCommon/DSLCommon.h>

NSString * const DSLUserDefaultsKeyDefaultTimeInterval = @"com.eladefrati.dont-sleep.TimeInterval";

@implementation NSUserDefaults (DSLDefaultTimeInterval)
@dynamic dsl_defaultTimeInterval;

- (NSTimeInterval)dsl_defaultTimeInterval
{
    return (NSTimeInterval)[self integerForKey:DSLUserDefaultsKeyDefaultTimeInterval];
}

- (void)setDsl_defaultTimeInterval:(NSTimeInterval)defaultTimeInterval
{
    [self setInteger:(NSInteger)defaultTimeInterval
              forKey:DSLUserDefaultsKeyDefaultTimeInterval];  // decimal places will be cut-off
}

@end
