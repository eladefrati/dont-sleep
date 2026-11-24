//
//  DSLSettingsWindow.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 18.06.23.
//  Copyright © 2023 Marcel Dierkes. All rights reserved.
//

#import "DSLSettingsWindow.h"
#import <DSLCommon/DSLCommon.h>
#import "DSLSettingsLocalizedStrings.h"
#import "DSLGeneralSettingsViewController.h"
#import "DSLDurationSettingsViewController.h"
#import "DSLBatterySettingsViewController.h"
#import "DSLAdvancedSettingsViewController.h"
#import "DSLAboutSettingsViewController.h"

@interface DSLSettingsWindow ()
@end

@implementation DSLSettingsWindow

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
- (instancetype)init
{
    return [self initWithAdditionalTabViewItems:nil];
}

- (instancetype)initWithAdditionalTabViewItems:(NSArray<NSTabViewItem *> *)tabViewItems
{
    Auto mutableTabViewItems = [NSMutableArray<NSTabViewItem *> arrayWithArray:@[
        DSLGeneralSettingsViewController.preferredTabViewItem,
        DSLDurationSettingsViewController.preferredTabViewItem,
        DSLBatterySettingsViewController.preferredTabViewItem,
        DSLAdvancedSettingsViewController.preferredTabViewItem,
    ]];
    if(tabViewItems != nil)
    {
        [mutableTabViewItems addObjectsFromArray:tabViewItems];
    }
    [mutableTabViewItems addObject:DSLAboutSettingsViewController.preferredTabViewItem];
    
    Auto tabViewController = [NSTabViewController new];
    tabViewController.tabStyle = NSTabViewControllerTabStyleToolbar;
    tabViewController.transitionOptions = NSViewControllerTransitionNone;
    tabViewController.tabViewItems = [mutableTabViewItems copy];
    
    CGRect frame = CGRectMake(150.0f, 430.0f, 480.0f, 320.0f);
    NSWindowStyleMask styleMask = NSWindowStyleMaskTitled | NSWindowStyleMaskClosable;
    NSWindowCollectionBehavior behavior = NSWindowCollectionBehaviorManaged | NSWindowCollectionBehaviorParticipatesInCycle | NSWindowCollectionBehaviorFullScreenNone;
    
    self = [[self class] windowWithContentViewController:tabViewController];
    if(self)
    {
        self.styleMask = styleMask;
        self.collectionBehavior = behavior;
        self.title = DSL_SETTINGS_L10N_TITLE;
        
        [self setFrame:frame display:NO];
        self.frameAutosaveName = @"PreferencesWindow";
    }
    return self;
}
#pragma clang diagnostic pop

#pragma mark - NSResponder

- (void)keyDown:(NSEvent *)event
{
    if(event.type != NSEventTypeKeyDown) { return; }
    if((event.modifierFlags & NSEventModifierFlagCommand) == 0) { return; }
    
    if([event.characters isEqualToString:@"q"])
    {
        [NSApplication.sharedApplication terminate:self];
    }
    if([event.characters isEqualToString:@"w"])
    {
        [self close];
    }
}

@end
