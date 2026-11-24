//
//  DSLActivationUserNotification.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 27.02.21.
//  Copyright © 2021 Marcel Dierkes. All rights reserved.
//

#import "DSLActivationUserNotification.h"
#import <DSLCommon/DSLCommon.h>
#import "DSLLocalizedStrings.h"

NSString * const DSLActivationUserNotificationIdentifier = @"DSLActivationIdentifier";

@interface DSLActivationUserNotification ()
@property (nonatomic, nullable, readwrite) NSDate *fireDate;
@property (nonatomic, getter=isActivating, readwrite) BOOL activating;
@end

@implementation DSLActivationUserNotification

- (instancetype)initWithFireDate:(NSDate *)fireDate activating:(BOOL)activating
{
    self = [super init];
    if(self)
    {
        self.identifier = DSLActivationUserNotificationIdentifier;
        
        self.fireDate = fireDate;
        self.activating = activating;
        
        if(activating == YES)
        {
            if(fireDate != nil)
            {
                Auto time = fireDate.dsl_localizedRemainingTimeWithoutPhrase;
                Auto text = DSL_L10N_PREVENTING_SLEEP_FOR_TIME_TITLE(time);
                [self setLocalizedTitleWithKey:text arguments:nil];
                [self setLocalizedBodyTextWithKey:DSL_L10N_PREVENTING_SLEEP_FOR_TIME_BODY_TEXT
                                        arguments:nil];
            }
            else
            {
                [self setLocalizedTitleWithKey:DSL_L10N_PREVENTING_SLEEP_INDEFINITELY_TITLE
                                     arguments:nil];
                [self setLocalizedBodyTextWithKey:DSL_L10N_PREVENTING_SLEEP_INDEFINITELY_BODY_TEXT
                                        arguments:nil];
            }
        }
        else
        {
            [self setLocalizedTitleWithKey:DSL_L10N_ALLOWING_SLEEP_TITLE arguments:nil];
            [self setLocalizedBodyTextWithKey:DSL_L10N_ALLOWING_SLEEP_BODY_TEXT arguments:nil];
        }
    }
    return self;
}

@end
