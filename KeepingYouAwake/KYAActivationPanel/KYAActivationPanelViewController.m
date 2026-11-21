//
//  KYAActivationPanelViewController.m
//  KeepingYouAwake
//

#import "KYAActivationPanelViewController.h"
#import <KYACommon/KYACommon.h>
#import <KYAApplicationSupport/KYAApplicationSupport.h>
#import <KYAActivationDurations/KYAActivationDurations.h>
#import <KYAUserNotifications/KYAUserNotifications.h>
#import "KYALocalizedStrings.h"
#import "KYAActivationDuration+KYALocalizedTitle.h"

static const CGFloat KYAPanelWidth = 260.0f;
static const CGFloat KYAPanelInset = 16.0f;

@interface KYAActivationPanelViewController () <NSComboBoxDelegate>
// Idle state
@property (nonatomic) NSStackView *idleStack;
@property (nonatomic) NSComboBox *durationField;
@property (nonatomic) NSTextField *errorLabel;
@property (nonatomic) NSButton *displaySleepCheckbox;
// Active state
@property (nonatomic) NSStackView *activeStack;
@property (nonatomic) NSTextField *statusLabel;
@property (nonatomic) NSTextField *remainingLabel;
@property (nonatomic) NSButton *activeDisplaySleepCheckbox;
// Durations offered in the field, in the order of its items
@property (nonatomic, copy) NSArray<KYAActivationDuration *> *durations;
@property (nonatomic, nullable) NSTimer *refreshTimer;
@end

@implementation KYAActivationPanelViewController

#pragma mark - View

- (void)loadView
{
    Auto root = [NSStackView stackViewWithViews:@[[self makeIdleStack], [self makeActiveStack], [self makeFooter]]];
    root.orientation = NSUserInterfaceLayoutOrientationVertical;
    root.alignment = NSLayoutAttributeLeading;
    root.spacing = 12.0f;
    root.edgeInsets = NSEdgeInsetsMake(KYAPanelInset, KYAPanelInset, KYAPanelInset, KYAPanelInset);
    [root.widthAnchor constraintEqualToConstant:KYAPanelWidth].active = YES;
    for(NSView *view in root.arrangedSubviews)
    {
        [view.widthAnchor constraintEqualToAnchor:root.widthAnchor constant:-2 * KYAPanelInset].active = YES;
    }
    self.view = root;
}

- (NSStackView *)makeIdleStack
{
    Auto title = [NSTextField labelWithString:KYA_L10N_PANEL_KEEP_AWAKE_FOR];
    title.textColor = NSColor.secondaryLabelColor;

    Auto field = [NSComboBox new];
    field.completes = YES;
    field.numberOfVisibleItems = 10;
    field.placeholderString = KYA_L10N_PANEL_DURATION_PLACEHOLDER;
    field.target = self;
    field.action = @selector(durationFieldDidSendAction:);
    self.durationField = field;

    Auto error = [NSTextField wrappingLabelWithString:KYA_L10N_PANEL_DURATION_INVALID];
    error.textColor = NSColor.systemRedColor;
    error.font = [NSFont systemFontOfSize:NSFont.smallSystemFontSize];
    error.hidden = YES;
    self.errorLabel = error;

    Auto checkbox = [NSButton checkboxWithTitle:KYA_L10N_ALLOW_DISPLAY_SLEEP target:nil action:nil];
    self.displaySleepCheckbox = checkbox;

    Auto start = [NSButton buttonWithTitle:KYA_L10N_PANEL_ACTIVATE target:self action:@selector(start:)];
    start.keyEquivalent = @"\r";

    Auto stack = [NSStackView stackViewWithViews:@[title, field, error, checkbox, start]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.alignment = NSLayoutAttributeLeading;
    stack.spacing = 8.0f;
    [field.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    [error.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    [start.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    self.idleStack = stack;
    return stack;
}

- (NSStackView *)makeActiveStack
{
    Auto status = [NSTextField wrappingLabelWithString:@""];
    status.font = [NSFont boldSystemFontOfSize:NSFont.systemFontSize];
    self.statusLabel = status;

    Auto remaining = [NSTextField wrappingLabelWithString:@""];
    remaining.textColor = NSColor.secondaryLabelColor;
    remaining.font = [NSFont monospacedDigitSystemFontOfSize:NSFont.systemFontSize weight:NSFontWeightRegular];
    self.remainingLabel = remaining;

    Auto checkbox = [NSButton checkboxWithTitle:KYA_L10N_ALLOW_DISPLAY_SLEEP
                                         target:self
                                         action:@selector(activeDisplaySleepDidChange:)];
    self.activeDisplaySleepCheckbox = checkbox;

    Auto stop = [NSButton buttonWithTitle:KYA_L10N_PANEL_DEACTIVATE target:self action:@selector(stop:)];
    stop.keyEquivalent = @"\r";

    Auto stack = [NSStackView stackViewWithViews:@[status, remaining, checkbox, stop]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.alignment = NSLayoutAttributeLeading;
    stack.spacing = 8.0f;
    [status.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    [remaining.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    [stop.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    self.activeStack = stack;
    return stack;
}

- (NSStackView *)makeFooter
{
    Auto settings = [NSButton buttonWithTitle:KYA_L10N_SETTINGS_ELLIPSIS target:self action:@selector(showSettings:)];
    settings.bezelStyle = NSBezelStyleAccessoryBarAction;
    Auto quit = [NSButton buttonWithTitle:KYA_L10N_QUIT target:NSApp action:@selector(terminate:)];
    quit.bezelStyle = NSBezelStyleAccessoryBarAction;

    Auto spacer = [NSView new];
    [spacer setContentHuggingPriority:NSLayoutPriorityDefaultLow - 1
                       forOrientation:NSLayoutConstraintOrientationHorizontal];

    Auto footer = [NSStackView stackViewWithViews:@[settings, spacer, quit]];
    footer.orientation = NSUserInterfaceLayoutOrientationHorizontal;
    return footer;
}

#pragma mark - Life Cycle

- (void)viewWillAppear
{
    [super viewWillAppear];
    [self reloadDurations];
    [self refresh];

    AutoWeak weakSelf = self;
    self.refreshTimer = [NSTimer scheduledTimerWithTimeInterval:1.0 repeats:YES block:^(NSTimer *timer) {
        [weakSelf refresh];
    }];
}

- (void)viewDidAppear
{
    [super viewDidAppear];
    if(self.idleStack.hidden == NO)
    {
        [self.view.window makeFirstResponder:self.durationField];
    }
}

- (void)viewDidDisappear
{
    [super viewDidDisappear];
    [self.refreshTimer invalidate];
    self.refreshTimer = nil;
}

#pragma mark - State

/// Fills the duration field from the configured durations and selects the default one.
- (void)reloadDurations
{
    Auto controller = KYAActivationDurationsController.sharedController;
    self.durations = controller.activationDurations;

    Auto field = self.durationField;
    [field removeAllItems];
    for(KYAActivationDuration *duration in self.durations)
    {
        [field addItemWithObjectValue:duration.localizedTitle];
    }

    Auto defaultDuration = controller.defaultActivationDuration ?: KYAActivationDuration.indefiniteActivationDuration;
    field.stringValue = defaultDuration.localizedTitle;
    self.errorLabel.hidden = YES;

    self.displaySleepCheckbox.state = NSUserDefaults.standardUserDefaults.kya_shouldAllowDisplaySleep
        ? NSControlStateValueOn
        : NSControlStateValueOff;
}

- (void)refresh
{
    Auto delegate = self.delegate;
    BOOL active = [delegate isActiveForActivationPanel:self];
    self.idleStack.hidden = active;
    self.activeStack.hidden = !active;
    [self fitPopoverToContent];
    if(!active) { return; }

    BOOL allowDisplaySleep = [delegate allowsDisplaySleepForActivationPanel:self];
    self.statusLabel.stringValue = allowDisplaySleep
        ? KYA_L10N_PANEL_ACTIVE_DISPLAY_MAY_SLEEP
        : KYA_L10N_PANEL_ACTIVE_DISPLAY_STAYS_ON;
    self.activeDisplaySleepCheckbox.state = allowDisplaySleep ? NSControlStateValueOn : NSControlStateValueOff;

    Auto fireDate = [delegate fireDateForActivationPanel:self];
    self.remainingLabel.stringValue = fireDate != nil
        ? fireDate.kya_localizedRemainingTime
        : KYA_L10N_INDEFINITELY;
}

/// The popover takes its size from the view before either state is hidden, so it would keep
/// room for both; the fitting size is set again whenever the visible state can change.
- (void)fitPopoverToContent
{
    [self.view layoutSubtreeIfNeeded];
    NSSize size = self.view.fittingSize;
    if(!NSEqualSizes(size, self.preferredContentSize))
    {
        self.preferredContentSize = size;
    }
}

/// The duration in the field: a picked preset, or typed text read by the parser.
- (NSTimeInterval)enteredTimeInterval
{
    Auto field = self.durationField;
    Auto text = field.stringValue;

    // Preset titles are localized, so they are matched as titles rather than parsed.
    for(KYAActivationDuration *duration in self.durations)
    {
        if([duration.localizedTitle caseInsensitiveCompare:text] == NSOrderedSame)
        {
            return duration.seconds;
        }
    }

    return KYAActivationDurationParse(text, [NSDate date], NSCalendar.currentCalendar);
}

#pragma mark - Actions

// A combo box sends its action both on Return and when a preset is picked from its list;
// only Return starts, so the display setting can still be changed after picking.
- (void)durationFieldDidSendAction:(id)sender
{
    if(NSApplication.sharedApplication.currentEvent.type == NSEventTypeKeyDown)
    {
        [self start:sender];
    }
}

- (void)start:(id)sender
{
    NSTimeInterval timeInterval = [self enteredTimeInterval];
    if(timeInterval == KYAActivationDurationParseFailed)
    {
        self.errorLabel.hidden = NO;
        [self fitPopoverToContent];
        NSBeep();
        return;
    }
    self.errorLabel.hidden = YES;

    BOOL allowDisplaySleep = self.displaySleepCheckbox.state == NSControlStateValueOn;
    [self.delegate activationPanel:self
        didRequestActivationWithTimeInterval:timeInterval
                           allowDisplaySleep:allowDisplaySleep];
}

- (void)activeDisplaySleepDidChange:(id)sender
{
    BOOL allowDisplaySleep = self.activeDisplaySleepCheckbox.state == NSControlStateValueOn;
    [self.delegate activationPanel:self didChangeAllowDisplaySleep:allowDisplaySleep];
    [self refresh];
}

- (void)stop:(id)sender
{
    [self.delegate activationPanelDidRequestDeactivation:self];
}

- (void)showSettings:(id)sender
{
    [self.delegate activationPanelDidRequestSettings:self];
}

@end
