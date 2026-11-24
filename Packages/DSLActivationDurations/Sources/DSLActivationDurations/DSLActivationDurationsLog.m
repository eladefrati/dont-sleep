//
//  DSLActivationDurationsLog.m
//  DSLActivationDurations
//
//  Created by Marcel Dierkes on 14.05.23.
//

#import "DSLActivationDurationsLog.h"

os_log_t DSLActivationDurationsLog()
{
    static os_log_t log;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        log = DSLLogCreateWithCategory("ActivationDurations");
    });
    return log;
}
