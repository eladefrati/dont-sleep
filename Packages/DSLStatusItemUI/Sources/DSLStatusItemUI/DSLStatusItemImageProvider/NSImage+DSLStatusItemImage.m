//
//  NSImage+DSLStatusItemImage.m
//  DSLStatusItemUI
//
//  Created by Marcel Dierkes on 30.04.22.
//

#import "NSImage+DSLStatusItemImage.h"
#import <DSLCommon/DSLCommon.h>
#import "NSURL+DSLStatusItemImage.h"

const NSImageName DSLStatusItemActiveImageName = @"ActiveIcon";
const NSImageName DSLStatusItemInactiveImageName = @"InactiveIcon";

@implementation NSImage (DSLStatusItemImage)

#pragma mark - Default Icon Images

+ (NSImage *)dsl_defaultActiveIconImage
{
    return [NSImage imageNamed:DSLStatusItemActiveImageName];
}

+ (NSImage *)dsl_defaultInactiveIconImage
{
    return [NSImage imageNamed:DSLStatusItemInactiveImageName];
}

#pragma mark - Custom Icon Images

+ (NSImage *)dsl_customActiveIconImage
{
    return [self customIconNamed:DSLStatusItemActiveImageName];
}

+ (NSImage *)dsl_customInactiveIconImage
{
    return [self customIconNamed:DSLStatusItemInactiveImageName];
}

#pragma mark -

+ (NSImage *)customIconNamed:(NSImageName)imageName
{
    NSParameterAssert(imageName);
    
    Auto fileURL = [NSURL dsl_iconImageFileURLWithName:imageName isRetinaIcon:NO];
    Auto image = [[NSImage alloc] initWithContentsOfURL:fileURL];
    image.template = YES;
    
    Auto retinaFileURL = [NSURL dsl_iconImageFileURLWithName:imageName isRetinaIcon:YES];
    Auto retinaRep = [NSImageRep imageRepWithContentsOfURL:retinaFileURL];
    if(retinaRep != nil)
    {
        [image addRepresentation:retinaRep];
    }
    
    return image;
}

@end

BOOL DSLCustomIconImageFilesExist()
{
    return DSLCustomIconImageFileExists(DSLStatusItemActiveImageName, NO)
    && DSLCustomIconImageFileExists(DSLStatusItemActiveImageName, YES)
    && DSLCustomIconImageFileExists(DSLStatusItemInactiveImageName, NO)
    && DSLCustomIconImageFileExists(DSLStatusItemInactiveImageName, YES);
}
