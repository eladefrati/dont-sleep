//
//  DSLEventHandlerTests.m
//  DSLApplicationEventsTests
//
//  Created by Marcel Dierkes on 10.05.22.
//

#import <XCTest/XCTest.h>
#import <DSLCommon/DSLCommon.h>
#import <DSLApplicationEvents/DSLApplicationEvents.h>

@interface DSLEventHandler (Private)
@property (nonatomic) NSMapTable *eventTable;
@end

@interface DSLEventHandlerTests : XCTestCase
@property (nonatomic) DSLEventHandler *eventHandler;
@end

@implementation DSLEventHandlerTests

- (void)setUp
{
    [super setUp];
    
    self.eventHandler = [DSLEventHandler new];
}

- (void)testDefaultHandler
{
    XCTAssertEqual(DSLEventHandler.defaultHandler, DSLEventHandler.defaultHandler);
    XCTAssertEqualObjects(DSLEventHandler.defaultHandler, DSLEventHandler.defaultHandler);
    XCTAssertNotEqual(DSLEventHandler.defaultHandler, [DSLEventHandler new]);
    XCTAssertNotEqualObjects(DSLEventHandler.defaultHandler, [DSLEventHandler new]);
}

- (void)testRegisterAndRemoveAction
{
    Auto eventHandler = self.eventHandler;
    XCTAssertEqual(eventHandler.eventTable.count, 0);
    
    Auto expectedActionName = @"ACTION_NAME";
    [eventHandler registerActionNamed:expectedActionName block:^(DSLEvent *event) {}];
    XCTAssertNotNil([eventHandler.eventTable objectForKey:expectedActionName]);
    
    [eventHandler registerActionNamed:expectedActionName block:^(DSLEvent *event) {}];
    XCTAssertEqual(eventHandler.eventTable.count, 1);
    
    [eventHandler removeActionNamed:expectedActionName];
    XCTAssertEqual(eventHandler.eventTable.count, 0);
    
    [eventHandler removeActionNamed:expectedActionName];
    [eventHandler removeActionNamed:@"UNKNOWN_NAME"];
}

- (void)testHandleEvent
{
    Auto eventHandler = self.eventHandler;
    
    Auto expectedURL = [NSURL URLWithString:@"appscheme:///deactivate"];
    Auto expectedName = @"deactivate";
    
    Auto expectation = [self expectationWithDescription:NSStringFromSelector(_cmd)];
    
    [eventHandler registerActionNamed:expectedName block:^(DSLEvent *event) {
        XCTAssertEqualObjects(event.name, expectedName);
        XCTAssertNil(event.arguments);
        [expectation fulfill];
    }];
    [eventHandler handleEventForURL:expectedURL];
    
    [self waitForExpectations:@[expectation] timeout:5.0f];
}

- (void)testHandleEventWithArguments
{
    Auto eventHandler = self.eventHandler;
    
    Auto expectedURL = [NSURL URLWithString:@"appscheme:///activate?seconds=5"];
    Auto expectedName = @"activate";
    Auto expectedArguments = @{ @"seconds": @"5" };
    
    Auto expectation = [self expectationWithDescription:NSStringFromSelector(_cmd)];
    
    [eventHandler registerActionNamed:expectedName block:^(DSLEvent *event) {
        XCTAssertEqualObjects(event.name, expectedName);
        XCTAssertEqualObjects(event.arguments, expectedArguments);
        [expectation fulfill];
    }];
    
    [eventHandler registerActionNamed:@"deactivate" block:^(DSLEvent *event) {
        XCTFail();
    }];
    [eventHandler handleEventForURL:expectedURL];
    
    [self waitForExpectations:@[expectation] timeout:5.0f];
}

@end
