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
@end

@implementation DSLBundleVersionTests

- (void)setUp
{
    [super setUp];
    
    Auto parentBundle = SWIFTPM_MODULE_BUNDLE;
    Auto testBundleURL = [parentBundle URLForResource:@"TestBundle" withExtension:@"bundle"];
    self.bundle = [NSBundle bundleWithURL:testBundleURL];
}

- (void)testShortVersionString
{
    XCTAssertEqualObjects(self.bundle.dsl_shortVersionString, @"1.2.3");
}


@end
