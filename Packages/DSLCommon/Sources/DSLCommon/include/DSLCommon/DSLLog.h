//
//  DSLLog.h
//  DSLCommon
//
//  Created by Marcel Dierkes on 29.03.24.
//

#import <Foundation/Foundation.h>
#import <os/log.h>

NS_INLINE os_log_t DSLLogCreateWithCategory(const char *category)
{
    return os_log_create("com.eladefrati.dont-sleep", category);
}
