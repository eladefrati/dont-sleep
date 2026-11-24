//
//  DSLAddDurationViewController.h
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 08.08.19.
//  Copyright © 2019 Marcel Dierkes. All rights reserved.
//

#import <Cocoa/Cocoa.h>
#import <DSLActivationDurations/DSLActivationDurations.h>

NS_ASSUME_NONNULL_BEGIN

/// Allows adding Activation Durations using `DSLActivationDurationsController`.
@interface DSLAddDurationViewController : NSViewController <NSTextFieldDelegate>
@property (nonatomic, readonly) DSLActivationDurationsController *activationDurationsController;
@property (weak, nonatomic) IBOutlet NSTextField *hoursTextField;
@property (weak, nonatomic) IBOutlet NSTextField *minutesTextField;
@property (weak, nonatomic) IBOutlet NSTextField *secondsTextField;
@property (weak, nonatomic) IBOutlet NSTextField *warningLabel;
@property (weak, nonatomic) IBOutlet NSButton *addButton;

/// The designated initializer
/// @param controller The activation durations controller
- (instancetype)initWithActivationDurationsController:(DSLActivationDurationsController *)controller;

- (IBAction)addDuration:(nullable id)sender;

@end

NS_ASSUME_NONNULL_END
