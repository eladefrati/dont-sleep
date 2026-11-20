//
//  NSBundle+KYAVersion.h
//  KYAApplicationSupport
//
//  Created by Marcel Dierkes on 30.03.21.
//  Copyright © 2021 Marcel Dierkes. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSBundle (KYAVersion)

/// Returns the marketing version of this bundle, that is set
/// as the `CFBundleShortVersionString` Info.plist value.
/// e.g. 1.2.3
@property (copy, nonatomic, readonly) NSString *kya_shortVersionString;

@end

NS_ASSUME_NONNULL_END
