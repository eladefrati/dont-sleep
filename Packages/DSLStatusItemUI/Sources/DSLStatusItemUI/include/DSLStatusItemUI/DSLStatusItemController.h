//
//  DSLStatusItemController.h
//  DSLStatusItemUI
//
//  Created by Marcel Dierkes on 10.09.17.
//  Copyright © 2017 Marcel Dierkes. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <DSLApplicationSupport/DSLApplicationSupport.h>

NS_ASSUME_NONNULL_BEGIN

/// The appearance of the status item icon image.
typedef NS_ENUM(NSUInteger, DSLStatusItemAppearance)
{
    /// Represents the inactive state of the status bar item
    DSLStatusItemAppearanceInactive = 0,
    /// Represents the active state of the status bar item
    DSLStatusItemAppearanceActive
};

@protocol DSLStatusItemControllerDataSource;
@protocol DSLStatusItemControllerDelegate;

/// Manages the display and interaction with the menu bar status item.
@interface DSLStatusItemController : NSObject

/// The underlying system status bar item.
@property (nonatomic, readonly) NSStatusItem *systemStatusItem;

/// Controls the activate/inactive appearance of the status item image.
@property (nonatomic) DSLStatusItemAppearance appearance;

/// A delegate for receiving click events.
@property (weak, nonatomic, nullable) id<DSLStatusItemControllerDataSource> dataSource;

/// A delegate for receiving click events.
@property (weak, nonatomic, nullable) id<DSLStatusItemControllerDelegate> delegate;

/// The designated initializer.
- (instancetype)init NS_DESIGNATED_INITIALIZER;

/// Closes the panel if it is shown.
- (void)closePanel;

@end

@protocol DSLStatusItemControllerDataSource <NSObject>
@optional
/// The menu that is displayed when the status item is clicked.
/// The view controller shown in a popover below the menu bar icon on click.
- (nullable NSViewController *)panelViewControllerForStatusItemController:(DSLStatusItemController *)controller;
@end

@protocol DSLStatusItemControllerDelegate <NSObject>
@optional
/// Notifies the delegate that the primary click action was invoked.
/// @param controller The delegating status item controller
- (void)statusItemControllerShouldPerformPrimaryAction:(DSLStatusItemController *)controller;
/// Control-click on the menu bar icon.
- (void)statusItemControllerShouldShowSettings:(DSLStatusItemController *)controller;
@end

NS_ASSUME_NONNULL_END
