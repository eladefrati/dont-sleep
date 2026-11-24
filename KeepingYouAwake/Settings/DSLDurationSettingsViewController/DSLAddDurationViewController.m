//
//  DSLAddDurationViewController.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 08.08.19.
//  Copyright © 2019 Marcel Dierkes. All rights reserved.
//

#import "DSLAddDurationViewController.h"
#import <DSLCommon/DSLCommon.h>
#import "DSLLocalizedStrings.h"

static const NSInteger DSLMaximumHours = 999;
static const NSInteger DSLMaximumMinutes = 59;
static const NSInteger DSLMaximumSeconds = 59;

typedef NS_ENUM(NSUInteger, DSLValidationReason)
{
    DSLValidationReasonSuccess = 0,
    DSLValidationReasonInvalid,
    DSLValidationReasonAlreadyAdded
};

@interface DSLAddDurationViewController ()
@property (nonatomic, readwrite) DSLActivationDurationsController *activationDurationsController;

@property (nonatomic) NSNumber *hours;
@property (nonatomic) NSNumber *minutes;
@property (nonatomic) NSNumber *seconds;

@property (nonatomic, nullable) NSString *errorMessage;
@end

@implementation DSLAddDurationViewController

- (instancetype)initWithActivationDurationsController:(DSLActivationDurationsController *)controller
{
    NSParameterAssert(controller);
    
    Auto nibName = NSStringFromClass([self class]);
    self = [super initWithNibName:nibName bundle:nil];
    if(self)
    {
        self.activationDurationsController = controller;
    }
    return self;
}

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    [self resetValues];
}

- (void)addDuration:(id)sender
{
    [self setInputsEnabled:NO];
    
    DSLValidationReason validationResult = [self validateInputs];
    switch(validationResult)
    {
        case DSLValidationReasonInvalid:
            self.errorMessage = DSL_L10N_DURATION_INVALID_INPUT;
            [self setInputsEnabled:YES];
            break;
        case DSLValidationReasonAlreadyAdded:
            self.errorMessage = DSL_L10N_DURATION_ALREADY_ADDED;
            [self setInputsEnabled:YES];
            break;
        default:
            [self dismissController:sender];
            break;
    }
}

- (DSLValidationReason)validateInputs
{
    if(self.hours.integerValue > DSLMaximumHours)
    {
        self.hours = @(DSLMaximumHours);
        return DSLValidationReasonInvalid;
    }
    if(self.hours == nil) { self.hours = @0; }
    
    if(self.minutes.integerValue > DSLMaximumMinutes)
    {
        self.minutes = @(DSLMaximumMinutes);
        return DSLValidationReasonInvalid;
    }
    if(self.minutes == nil) { self.minutes = @0; }
    
    if(self.seconds.integerValue > DSLMaximumSeconds)
    {
        self.seconds = @(DSLMaximumSeconds);
        return DSLValidationReasonInvalid;
    }
    if(self.seconds == nil) { self.seconds = @0; }
    
    Auto duration = [[DSLActivationDuration alloc] initWithHours:self.hours.integerValue
                                                         minutes:self.minutes.integerValue
                                                         seconds:self.seconds.integerValue];
    if(duration == nil)
    {
        return DSLValidationReasonInvalid;
    }
    
    BOOL didAdd = [self.activationDurationsController addActivationDuration:duration];
    if(didAdd == NO)
    {
        return DSLValidationReasonAlreadyAdded;
    }
    
    return DSLValidationReasonSuccess;
}

- (void)setInputsEnabled:(BOOL)enabled
{
    if(enabled == NO)
    {
        [self.hoursTextField resignFirstResponder];
        [self.minutesTextField resignFirstResponder];
        [self.secondsTextField resignFirstResponder];
    }
    
    self.hoursTextField.editable = enabled;
    self.minutesTextField.editable = enabled;
    self.secondsTextField.editable = enabled;
}

- (void)resetValues
{
    self.hours = @1;
    self.minutes = @0;
    self.seconds = @0;
}

#pragma mark - NSTextFieldDelegate

- (BOOL)control:(NSControl *)control textShouldBeginEditing:(NSText *)fieldEditor
{
    // Reset the error message when the user starts typing again
    self.errorMessage = nil;
    
    return YES;
}

@end
