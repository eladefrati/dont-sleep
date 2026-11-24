//
//  DSLExport.h
//  DSLCommon
//
//  Created by Marcel Dierkes on 29.03.24.
//

#import <Foundation/Foundation.h>

#if defined(__cplusplus)
    #define DSL_EXPORT extern "C"
#else
    #define DSL_EXPORT extern
#endif
