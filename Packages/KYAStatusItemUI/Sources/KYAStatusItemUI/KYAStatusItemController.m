//
//  KYAStatusItemController.m
//  KYAStatusItemUI
//
//  Created by Marcel Dierkes on 10.09.17.
//  Copyright © 2017 Marcel Dierkes. All rights reserved.
//

#import <KYAStatusItemUI/KYAStatusItemController.h>
#import <KYACommon/KYACommon.h>
#import <KYAStatusItemUI/KYAStatusItemImageProvider.h>
#import "KYAStatusItemUILocalizedStrings.h"

@interface KYAStatusItemController () <NSPopoverDelegate>
@property (nonatomic, readwrite) NSStatusItem *systemStatusItem;
@property (nonatomic, nullable) NSPopover *panelPopover;
@property (nonatomic, nullable) NSDate *panelClosedDate;
@end

@implementation KYAStatusItemController

- (instancetype)init
{
    self = [super init];
    if(self)
    {
        [self configureStatusItem];
    }
    return self;
}

#pragma mark - Configuration

- (void)configureStatusItem
{
    Auto statusItem = [[NSStatusBar systemStatusBar] statusItemWithLength:NSVariableStatusItemLength];
    statusItem.highlightMode = ![NSUserDefaults standardUserDefaults].kya_menuBarIconHighlightDisabled;
    if([statusItem respondsToSelector:@selector(behavior)])
    {
        statusItem.behavior = NSStatusItemBehaviorTerminationOnRemoval;
    }
    if([statusItem respondsToSelector:@selector(isVisible)])
    {
        statusItem.visible = YES;
    }
    
    Auto button = statusItem.button;
    
    [button sendActionOn:NSEventMaskLeftMouseUp|NSEventMaskRightMouseUp];
    button.target = self;
    button.action = @selector(toggleStatus:);
    
#if DEBUG
    button.contentTintColor = NSColor.systemBlueColor;
    Auto log = KYALogCreateWithCategory("StatusItemUI");
    os_log_debug(log, "Blue status bar item color is enabled for DEBUG builds.");
#endif
    
    self.systemStatusItem = statusItem;
    self.appearance = KYAStatusItemAppearanceInactive;
}

- (void)toggleStatus:(id)sender
{
    Auto delegate = self.delegate;
    Auto event = NSApplication.sharedApplication.currentEvent;
    
    // Control-click opens the settings.
    if((event.modifierFlags & NSEventModifierFlagControl) && event.type != NSEventTypeRightMouseUp)
    {
        [self closePanel];
        if([delegate respondsToSelector:@selector(statusItemControllerShouldShowSettings:)])
        {
            [delegate statusItemControllerShouldShowSettings:self];
        }
        return;
    }

    // Option-click starts or stops right away; every other click opens the panel.
    if((event.modifierFlags & NSEventModifierFlagOption) && event.type != NSEventTypeRightMouseUp)
    {
        [self closePanel];
        if([delegate respondsToSelector:@selector(statusItemControllerShouldPerformPrimaryAction:)])
        {
            [delegate statusItemControllerShouldPerformPrimaryAction:self];
        }
        return;
    }

    [self togglePanel];
}

#pragma mark - Appearance

- (KYAStatusItemAppearance)appearance
{
    Auto menubarIcon = KYAStatusItemImageProvider.currentProvider;
    return self.systemStatusItem.image == menubarIcon.activeIconImage;
}

- (void)setAppearance:(KYAStatusItemAppearance)appearance
{
    [self willChangeValueForKey:@"appearance"];
    
    Auto button = self.systemStatusItem.button;
    Auto imageProvider = KYAStatusItemImageProvider.currentProvider;
    
    if(appearance == KYAStatusItemAppearanceActive)
    {
        button.image = imageProvider.activeIconImage;
        button.toolTip = KYA_L10N_CLICK_TO_ALLOW_SLEEP;
    }
    else
    {
        button.image = imageProvider.inactiveIconImage;
        button.toolTip = KYA_L10N_CLICK_TO_PREVENT_SLEEP;
    }
    
    [self didChangeValueForKey:@"appearance"];
}

#pragma mark - Panel

- (void)togglePanel
{
    if(self.panelPopover.shown)
    {
        [self closePanel];
        return;
    }

    // A transient popover closes on the mouse-down of the click on the icon, before this
    // mouse-up action runs; that click meant "close", so don't reopen.
    Auto closedDate = self.panelClosedDate;
    if(closedDate != nil && -closedDate.timeIntervalSinceNow < 0.3)
    {
        return;
    }

    Auto dataSource = self.dataSource;
    if(![dataSource respondsToSelector:@selector(panelViewControllerForStatusItemController:)]) { return; }

    Auto viewController = [dataSource panelViewControllerForStatusItemController:self];
    if(viewController == nil) { return; }

    Auto popover = [NSPopover new];
    popover.behavior = NSPopoverBehaviorTransient;
    popover.delegate = self;
    popover.contentViewController = viewController;
    self.panelPopover = popover;

    // A menu bar app is not active, so activate it first or the panel's text field
    // can't take typing.
    if(@available(macOS 14.0, *))
    {
        [NSApplication.sharedApplication activate];
    }
    else
    {
        [NSApplication.sharedApplication activateIgnoringOtherApps:YES];
    }

    Auto button = self.systemStatusItem.button;
    [popover showRelativeToRect:button.bounds ofView:button preferredEdge:NSRectEdgeMinY];
    [popover.contentViewController.view.window makeKeyWindow];
}

- (void)closePanel
{
    [self.panelPopover performClose:nil];
    self.panelPopover = nil;
}

#pragma mark - NSPopoverDelegate

- (void)popoverDidClose:(NSNotification *)notification
{
    self.panelClosedDate = [NSDate date];
    if(notification.object == self.panelPopover)
    {
        self.panelPopover = nil;
    }
}

@end
