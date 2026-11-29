//
//  NSBundle+DSLVersion.h
//  DSLApplicationSupport
//
//  Created by Marcel Dierkes on 30.03.21.
//  Copyright © 2021 Marcel Dierkes. All rights reserved.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface NSBundle (DSLVersion)

/// Returns the marketing version of this bundle, that is set
/// as the `CFBundleShortVersionString` Info.plist value.
/// e.g. 1.2.3
@property (copy, nonatomic, readonly) NSString *dsl_shortVersionString;

/// Returns the short commit the bundle was built from, with `-dirty` when
/// the tree had changes, as set in the `DSLCommit` Info.plist value.
/// e.g. 4ec0b8d or 4ec0b8d-dirty
@property (copy, nonatomic, readonly, nullable) NSString *dsl_commit;

/// Returns the marketing version followed by the commit in parentheses,
/// or the marketing version alone when the bundle has no commit.
/// e.g. 1.2.3 (4ec0b8d)
@property (copy, nonatomic, readonly) NSString *dsl_versionWithCommit;

@end

NS_ASSUME_NONNULL_END
