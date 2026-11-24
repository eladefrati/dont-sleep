//
//  NSURL+DSLStatusItemImage.h
//  DSLStatusItemUI
//
//  Created by Marcel Dierkes on 30.04.22.
//

#import <Cocoa/Cocoa.h>

NS_ASSUME_NONNULL_BEGIN

BOOL DSLCustomIconImageFileExists(NSImageName, BOOL isRetinaIcon);

@interface NSURL (DSLStatusItemImage)
@property (class, nonatomic, readonly) NSURL *dsl_documentsDirectoryURL;

+ (NSURL *)dsl_iconImageFileURLWithName:(NSImageName)imageName
                           isRetinaIcon:(BOOL)isRetinaIcon;

@end

NS_ASSUME_NONNULL_END
