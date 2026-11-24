//
//  NSImage+DSLStatusItemImage.h
//  DSLStatusItemUI
//
//  Created by Marcel Dierkes on 30.04.22.
//

#import <Cocoa/Cocoa.h>
#import <DSLCommon/DSLExport.h>

NS_ASSUME_NONNULL_BEGIN

DSL_EXPORT const NSImageName DSLStatusItemActiveImageName;
DSL_EXPORT const NSImageName DSLStatusItemInactiveImageName;

BOOL DSLCustomIconImageFilesExist(void);

@interface NSImage (DSLStatusItemImage)
@property (class, copy, nonatomic, readonly) NSImage *dsl_defaultActiveIconImage;
@property (class, copy, nonatomic, readonly) NSImage *dsl_defaultInactiveIconImage;

@property (class, copy, nonatomic, readonly) NSImage *dsl_customActiveIconImage;
@property (class, copy, nonatomic, readonly) NSImage *dsl_customInactiveIconImage;
@end

NS_ASSUME_NONNULL_END
