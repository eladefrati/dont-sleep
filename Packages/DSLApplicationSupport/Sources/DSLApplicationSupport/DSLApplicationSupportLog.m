//
//  DSLApplicationSupportLog.m
//  DSLApplicationSupport
//
//  Created by Marcel Dierkes on 14.05.23.
//

#import "DSLApplicationSupportLog.h"

os_log_t DSLApplicationSupportLog()
{
    static os_log_t log;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        log = DSLLogCreateWithCategory("ApplicationSupport");
    });
    return log;
}
