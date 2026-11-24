//
//  NSURL+DSLStatusItemImage.m
//  DSLStatusItemUI
//
//  Created by Marcel Dierkes on 30.04.22.
//

#import "NSURL+DSLStatusItemImage.h"
#import <DSLCommon/DSLCommon.h>

@implementation NSURL (DSLStatusItemImage)

+ (NSURL *)dsl_documentsDirectoryURL
{
    return [NSFileManager.defaultManager URLsForDirectory:NSDocumentDirectory
                                                inDomains:NSUserDomainMask].lastObject;
}

+ (NSURL *)dsl_iconImageFileURLWithName:(NSImageName)imageName isRetinaIcon:(BOOL)isRetinaIcon
{
    NSParameterAssert(imageName);
    Auto suffix = isRetinaIcon ? @"@2x" : @"";
    Auto composedName = [NSString stringWithFormat:@"%@%@.png", imageName, suffix];
    return [NSURL.dsl_documentsDirectoryURL URLByAppendingPathComponent:composedName];
}

@end

BOOL DSLCustomIconImageFileExists(NSImageName imageName, BOOL isRetinaIcon)
{
    NSCParameterAssert(imageName);
    
    Auto fileManager = NSFileManager.defaultManager;
    Auto fileURL = [NSURL dsl_iconImageFileURLWithName:imageName isRetinaIcon:isRetinaIcon];
    return [fileManager fileExistsAtPath:fileURL.path];
}
