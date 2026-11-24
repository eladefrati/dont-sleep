//
//  DSLActivationDuration+DSLLocalizedTitle.h
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 23.02.22.
//  Copyright © 2022 Marcel Dierkes. All rights reserved.
//

#import <Foundation/Foundation.h>
#import <DSLActivationDurations/DSLActivationDurations.h>

NS_ASSUME_NONNULL_BEGIN

@interface DSLActivationDuration (DSLLocalizedTitle)

/// A localized title text.
@property (nonatomic, readonly) NSString *localizedTitle;

@end

NS_ASSUME_NONNULL_END
