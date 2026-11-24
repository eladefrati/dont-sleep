//
//  NSUserDefaults+DSLDefaultTimeInterval.h
//  DSLActivationDurations
//
//  Created by Marcel Dierkes on 23.02.22.
//

#import <Foundation/Foundation.h>
#import <DSLCommon/DSLExport.h>

NS_ASSUME_NONNULL_BEGIN

DSL_EXPORT NSString * const DSLUserDefaultsKeyDefaultTimeInterval;

@interface NSUserDefaults (DSLDefaultTimeInterval)

/// Returns the default time interval for the sleep wake timer.
/// @warning When setting a value with decimal places, these will
///          be cut off.
@property (nonatomic) NSTimeInterval dsl_defaultTimeInterval;

@end

NS_ASSUME_NONNULL_END
