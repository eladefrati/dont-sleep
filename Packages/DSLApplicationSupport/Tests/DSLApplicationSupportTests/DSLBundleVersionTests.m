//
//  DSLBundleVersionTests.m
//  DSLApplicationSupportTests
//
//  Created by Marcel Dierkes on 11.05.22.
//

#import <XCTest/XCTest.h>
#import <DSLCommon/DSLCommon.h>
#import <DSLApplicationSupport/DSLApplicationSupport.h>

@interface DSLBundleVersionTests : XCTestCase
@property (nonatomic) NSBundle *bundle;
@property (nonatomic) NSBundle *bundleWithoutCommit;
@end

@implementation DSLBundleVersionTests

- (void)setUp
{
    [super setUp];
    
    Auto parentBundle = SWIFTPM_MODULE_BUNDLE;
    Auto testBundleURL = [parentBundle URLForResource:@"TestBundle" withExtension:@"bundle"];
    self.bundle = [NSBundle bundleWithURL:testBundleURL];
    Auto withoutCommitURL = [parentBundle URLForResource:@"TestBundleWithoutCommit" withExtension:@"bundle"];
    self.bundleWithoutCommit = [NSBundle bundleWithURL:withoutCommitURL];
}

- (void)testShortVersionString
{
    XCTAssertEqualObjects(self.bundle.dsl_shortVersionString, @"1.2.3");
}

- (void)testCommit
{
    XCTAssertEqualObjects(self.bundle.dsl_commit, @"abc1234");
    XCTAssertNil(self.bundleWithoutCommit.dsl_commit);
}

- (void)testVersionWithCommit
{
    XCTAssertEqualObjects(self.bundle.dsl_versionWithCommit, @"1.2.3 (abc1234)");
}

- (void)testVersionWithCommitWhenTheCommitIsMissing
{
    XCTAssertEqualObjects(self.bundleWithoutCommit.dsl_versionWithCommit, @"1.2.3");
}


@end
