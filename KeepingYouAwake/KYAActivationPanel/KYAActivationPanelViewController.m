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
// Inner padding of the grouped rows, and the height of a row that holds one control.
static const CGFloat KYAGroupInset = 10.0f;
static const CGFloat KYAGroupRowHeight = 38.0f;

/// The green dot before the status line of a running activation.
@interface KYAStatusDot : NSView
@end

@implementation KYAStatusDot

- (NSSize)intrinsicContentSize
{
    return NSMakeSize(8.0f, 8.0f);
}

- (void)drawRect:(NSRect)dirtyRect
{
    [NSColor.systemGreenColor setFill];
    [[NSBezierPath bezierPathWithOvalInRect:self.bounds] fill];
}

@end

@interface KYAActivationPanelViewController () <NSComboBoxDelegate>
// Idle state
@property (nonatomic) NSStackView *idleStack;
@property (nonatomic) NSView *sleepCountdownGroup;
@property (nonatomic) NSTextField *sleepCountdownLabel;
@property (nonatomic) NSComboBox *durationField;
@property (nonatomic) NSTextField *formatHintLabel;
@property (nonatomic) NSSwitch *displaySleepSwitch;
@property (nonatomic) NSSwitch *sleepWhenTimeIsUpSwitch;
@property (nonatomic) NSTextField *sleepWhenTimeIsUpLabel;
@property (nonatomic) NSView *notificationsOffNotice;
// Active state
@property (nonatomic) NSStackView *activeStack;
@property (nonatomic) NSTextField *statusLabel;
@property (nonatomic) NSTextField *remainingLabel;
@property (nonatomic) NSSwitch *activeDisplaySleepSwitch;
@property (nonatomic) NSSwitch *activeSleepWhenTimeIsUpSwitch;
@property (nonatomic) NSTextField *activeSleepWhenTimeIsUpLabel;
@property (nonatomic) NSView *activeNotificationsOffNotice;
// Whether the app's notifications show; sleeping when time is up needs them for its Cancel.
@property (nonatomic) BOOL alertsVisible;
// Durations offered in the field, in the order of its items
@property (nonatomic, copy) NSArray<KYAActivationDuration *> *durations;
@property (nonatomic, nullable) NSTimer *refreshTimer;
@end

@implementation KYAActivationPanelViewController

#pragma mark - View

- (void)loadView
{
    // The separator reaches 6 pt and the footer buttons 12 pt past the content edges, so the
    // footer titles line up with the content; the stack centres each view at its own width.
    Auto separator = [NSBox new];
    separator.boxType = NSBoxSeparator;

    Auto root = [NSStackView stackViewWithViews:@[[self makeIdleStack], [self makeActiveStack], separator, [self makeFooter]]];
    root.orientation = NSUserInterfaceLayoutOrientationVertical;
    root.alignment = NSLayoutAttributeCenterX;
    root.spacing = 12.0f;
    root.edgeInsets = NSEdgeInsetsMake(14.0f, KYAPanelInset, 8.0f, KYAPanelInset);
    [root.widthAnchor constraintEqualToConstant:KYAPanelWidth].active = YES;
    [self.idleStack.widthAnchor constraintEqualToAnchor:root.widthAnchor constant:-2 * KYAPanelInset].active = YES;
    [self.activeStack.widthAnchor constraintEqualToAnchor:root.widthAnchor constant:-2 * KYAPanelInset].active = YES;
    [separator.widthAnchor constraintEqualToAnchor:root.widthAnchor constant:-2 * (KYAPanelInset - 6.0f)].active = YES;
    [root.arrangedSubviews.lastObject.widthAnchor constraintEqualToAnchor:root.widthAnchor constant:-2 * (KYAPanelInset - 12.0f)].active = YES;
    self.view = root;
}

/// A box of grouped rows, drawn as System Settings draws a form group.
- (NSBox *)makeGroupWithViews:(NSArray<NSView *> *)views
{
    Auto stack = [NSStackView stackViewWithViews:views];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.alignment = NSLayoutAttributeCenterX;
    stack.spacing = 0.0f;
    stack.translatesAutoresizingMaskIntoConstraints = NO;

    Auto group = [NSBox new];
    group.boxType = NSBoxCustom;
    group.titlePosition = NSNoTitle;
    group.contentViewMargins = NSZeroSize;
    group.cornerRadius = 9.0f;
    group.borderWidth = 0.5f;
    group.fillColor = [NSColor colorWithName:nil dynamicProvider:^NSColor *(NSAppearance *appearance) {
        BOOL dark = [appearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]] == NSAppearanceNameDarkAqua;
        return dark ? [NSColor colorWithWhite:1.0f alpha:0.06f] : [NSColor colorWithWhite:0.0f alpha:0.035f];
    }];
    group.borderColor = [NSColor colorWithName:nil dynamicProvider:^NSColor *(NSAppearance *appearance) {
        BOOL dark = [appearance bestMatchFromAppearancesWithNames:@[NSAppearanceNameAqua, NSAppearanceNameDarkAqua]] == NSAppearanceNameDarkAqua;
        return dark ? [NSColor colorWithWhite:1.0f alpha:0.08f] : [NSColor colorWithWhite:0.0f alpha:0.06f];
    }];
    [group.contentView addSubview:stack];
    [NSLayoutConstraint activateConstraints:@[
        [stack.topAnchor constraintEqualToAnchor:group.contentView.topAnchor],
        [stack.bottomAnchor constraintEqualToAnchor:group.contentView.bottomAnchor],
        [stack.leadingAnchor constraintEqualToAnchor:group.contentView.leadingAnchor],
        [stack.trailingAnchor constraintEqualToAnchor:group.contentView.trailingAnchor],
    ]];
    for(NSView *view in views)
    {
        [view.widthAnchor constraintEqualToAnchor:stack.widthAnchor constant:-2 * KYAGroupInset].active = YES;
    }
    return group;
}

/// A row with a label on the left and a control on the right.
- (NSStackView *)makeRowWithLabel:(NSString *)label control:(NSView *)control
{
    Auto title = [NSTextField labelWithString:label];
    Auto spacer = [NSView new];
    [spacer setContentHuggingPriority:NSLayoutPriorityDefaultLow - 1
                       forOrientation:NSLayoutConstraintOrientationHorizontal];

    Auto row = [NSStackView stackViewWithViews:@[title, spacer, control]];
    row.orientation = NSUserInterfaceLayoutOrientationHorizontal;
    row.alignment = NSLayoutAttributeCenterY;
    row.spacing = 8.0f;
    [row.heightAnchor constraintGreaterThanOrEqualToConstant:KYAGroupRowHeight].active = YES;
    return row;
}

/// A row like makeRowWithLabel:control:, for a label that may take two lines.
- (NSStackView *)makeRowWithWrappingLabel:(NSTextField *)title control:(NSView *)control
{
    Auto row = [self makeRowWithLabel:@"" control:control];
    [row removeView:row.arrangedSubviews.firstObject];
    [row insertArrangedSubview:title atIndex:0];
    row.edgeInsets = NSEdgeInsetsMake(6.0f, 0.0f, 6.0f, 0.0f);
    return row;
}

- (NSTextField *)makeSleepWhenTimeIsUpLabel
{
    Auto title = [NSTextField wrappingLabelWithString:KYA_L10N_SLEEP_WHEN_TIME_IS_UP];
    title.preferredMaxLayoutWidth = 160.0f;
    return title;
}

/// Greys out a switch row whose setting cannot take effect.
- (void)setSwitch:(NSSwitch *)toggle label:(NSTextField *)label enabled:(BOOL)enabled
{
    toggle.enabled = enabled;
    label.textColor = enabled ? NSColor.labelColor : NSColor.disabledControlTextColor;
}

/// Says that notifications are off, with a link to the system's notification settings.
- (NSView *)makeNotificationsOffNotice
{
    Auto text = [NSTextField wrappingLabelWithString:KYA_L10N_SLEEP_NOTIFICATIONS_OFF];
    text.textColor = NSColor.secondaryLabelColor;
    text.font = [NSFont systemFontOfSize:NSFont.smallSystemFontSize];
    text.preferredMaxLayoutWidth = KYAPanelWidth - 2 * KYAPanelInset - 2 * KYAGroupInset;

    Auto link = [NSButton buttonWithTitle:KYA_L10N_ALLOW_NOTIFICATIONS_ELLIPSIS
                                   target:self
                                   action:@selector(openNotificationSettings:)];
    link.bordered = NO;
    link.attributedTitle = [[NSAttributedString alloc] initWithString:KYA_L10N_ALLOW_NOTIFICATIONS_ELLIPSIS attributes:@{
        NSForegroundColorAttributeName: NSColor.linkColor,
        NSFontAttributeName: [NSFont systemFontOfSize:NSFont.smallSystemFontSize],
    }];

    Auto notice = [NSStackView stackViewWithViews:@[text, link]];
    notice.orientation = NSUserInterfaceLayoutOrientationVertical;
    notice.alignment = NSLayoutAttributeLeading;
    notice.spacing = 2.0f;
    notice.edgeInsets = NSEdgeInsetsMake(0.0f, 0.0f, KYAGroupInset, 0.0f);
    notice.hidden = YES;
    return notice;
}

- (NSBox *)makeGroupSeparator
{
    Auto separator = [NSBox new];
    separator.boxType = NSBoxSeparator;
    return separator;
}

- (NSSwitch *)makeDisplaySleepSwitchWithAction:(nullable SEL)action
{
    Auto toggle = [NSSwitch new];
    toggle.controlSize = NSControlSizeSmall;
    toggle.target = action != NULL ? self : nil;
    toggle.action = action;
    return toggle;
}

/// The Activate and Deactivate button: full width, large, a capsule where the system has one.
- (NSButton *)makeMainButtonWithTitle:(NSString *)title action:(SEL)action
{
    Auto button = [NSButton buttonWithTitle:title target:self action:action];
    button.controlSize = NSControlSizeLarge;
    button.keyEquivalent = @"\r";
    if(@available(macOS 26.0, *))
    {
        button.borderShape = NSControlBorderShapeCapsule;
    }
    return button;
}

- (NSStackView *)makeIdleStack
{
    Auto field = [NSComboBox new];
    field.completes = YES;
    field.numberOfVisibleItems = 10;
    field.placeholderString = KYA_L10N_PANEL_DURATION_PLACEHOLDER;
    field.target = self;
    field.action = @selector(durationFieldDidSendAction:);
    field.delegate = self;
    [field.widthAnchor constraintEqualToConstant:104.0f].active = YES;
    self.durationField = field;

    Auto durationRow = [self makeRowWithLabel:KYA_L10N_PANEL_KEEP_AWAKE_FOR control:field];
    durationRow.edgeInsets = NSEdgeInsetsMake(0.0f, 0.0f, 2.0f, 0.0f);

    // Always shown as a hint; it turns red when the typed text is not understood.
    Auto hint = [NSTextField wrappingLabelWithString:KYA_L10N_PANEL_DURATION_INVALID];
    hint.textColor = NSColor.secondaryLabelColor;
    hint.font = [NSFont systemFontOfSize:NSFont.smallSystemFontSize];
    hint.preferredMaxLayoutWidth = KYAPanelWidth - 2 * KYAPanelInset - 2 * KYAGroupInset;
    self.formatHintLabel = hint;

    // The hint's bottom padding, inside the group
    Auto hintPadding = [NSView new];
    [hintPadding.heightAnchor constraintEqualToConstant:KYAGroupInset].active = YES;

    Auto toggle = [self makeDisplaySleepSwitchWithAction:NULL];
    self.displaySleepSwitch = toggle;

    Auto sleepToggle = [self makeDisplaySleepSwitchWithAction:NULL];
    self.sleepWhenTimeIsUpSwitch = sleepToggle;
    self.sleepWhenTimeIsUpLabel = [self makeSleepWhenTimeIsUpLabel];
    self.notificationsOffNotice = [self makeNotificationsOffNotice];

    Auto group = [self makeGroupWithViews:@[
        durationRow,
        hint,
        hintPadding,
        [self makeGroupSeparator],
        [self makeRowWithLabel:KYA_L10N_ALLOW_DISPLAY_SLEEP control:toggle],
        [self makeGroupSeparator],
        [self makeRowWithWrappingLabel:self.sleepWhenTimeIsUpLabel control:sleepToggle],
        self.notificationsOffNotice,
    ]];

    Auto start = [self makeMainButtonWithTitle:KYA_L10N_PANEL_ACTIVATE action:@selector(start:)];

    // Shown above the settings only while the Mac is about to be put to sleep
    Auto countdownLabel = [NSTextField wrappingLabelWithString:@""];
    countdownLabel.font = [NSFont monospacedDigitSystemFontOfSize:NSFont.systemFontSize weight:NSFontWeightSemibold];
    countdownLabel.preferredMaxLayoutWidth = 140.0f;
    self.sleepCountdownLabel = countdownLabel;
    Auto cancel = [NSButton buttonWithTitle:KYA_L10N_CANCEL target:self action:@selector(cancelSleepCountdown:)];
    cancel.controlSize = NSControlSizeSmall;
    Auto countdownGroup = [self makeGroupWithViews:@[[self makeRowWithWrappingLabel:countdownLabel control:cancel]]];
    countdownGroup.hidden = YES;
    self.sleepCountdownGroup = countdownGroup;

    Auto stack = [NSStackView stackViewWithViews:@[countdownGroup, group, start]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.alignment = NSLayoutAttributeLeading;
    stack.spacing = 12.0f;
    [countdownGroup.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    [group.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    [start.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    self.idleStack = stack;
    return stack;
}

- (NSStackView *)makeActiveStack
{
    Auto status = [NSTextField wrappingLabelWithString:@""];
    status.font = [NSFont systemFontOfSize:NSFont.systemFontSize weight:NSFontWeightSemibold];
    status.preferredMaxLayoutWidth = KYAPanelWidth - 2 * KYAPanelInset - 2 * KYAGroupInset - 15.0f;
    self.statusLabel = status;

    Auto remaining = [NSTextField wrappingLabelWithString:@""];
    remaining.textColor = NSColor.secondaryLabelColor;
    remaining.font = [NSFont monospacedDigitSystemFontOfSize:NSFont.systemFontSize weight:NSFontWeightRegular];
    remaining.preferredMaxLayoutWidth = status.preferredMaxLayoutWidth;
    self.remainingLabel = remaining;

    Auto texts = [NSStackView stackViewWithViews:@[status, remaining]];
    texts.orientation = NSUserInterfaceLayoutOrientationVertical;
    texts.alignment = NSLayoutAttributeLeading;
    texts.spacing = 2.0f;
    [status.widthAnchor constraintEqualToAnchor:texts.widthAnchor].active = YES;
    [remaining.widthAnchor constraintEqualToAnchor:texts.widthAnchor].active = YES;

    // The dot sits on the first line of the status text.
    Auto dot = [KYAStatusDot new];
    Auto statusRow = [NSView new];
    dot.translatesAutoresizingMaskIntoConstraints = NO;
    texts.translatesAutoresizingMaskIntoConstraints = NO;
    [statusRow addSubview:dot];
    [statusRow addSubview:texts];
    [NSLayoutConstraint activateConstraints:@[
        [dot.widthAnchor constraintEqualToConstant:8.0f],
        [dot.heightAnchor constraintEqualToConstant:8.0f],
        [dot.leadingAnchor constraintEqualToAnchor:statusRow.leadingAnchor],
        [dot.topAnchor constraintEqualToAnchor:texts.topAnchor constant:5.0f],
        [texts.leadingAnchor constraintEqualToAnchor:dot.trailingAnchor constant:7.0f],
        [texts.trailingAnchor constraintEqualToAnchor:statusRow.trailingAnchor],
        [texts.topAnchor constraintEqualToAnchor:statusRow.topAnchor constant:9.0f],
        [texts.bottomAnchor constraintEqualToAnchor:statusRow.bottomAnchor constant:-9.0f],
    ]];

    Auto toggle = [self makeDisplaySleepSwitchWithAction:@selector(activeDisplaySleepDidChange:)];
    self.activeDisplaySleepSwitch = toggle;

    Auto sleepToggle = [self makeDisplaySleepSwitchWithAction:@selector(activeSleepWhenTimeIsUpDidChange:)];
    self.activeSleepWhenTimeIsUpSwitch = sleepToggle;
    self.activeSleepWhenTimeIsUpLabel = [self makeSleepWhenTimeIsUpLabel];
    self.activeNotificationsOffNotice = [self makeNotificationsOffNotice];

    Auto group = [self makeGroupWithViews:@[
        statusRow,
        [self makeGroupSeparator],
        [self makeRowWithLabel:KYA_L10N_ALLOW_DISPLAY_SLEEP control:toggle],
        [self makeGroupSeparator],
        [self makeRowWithWrappingLabel:self.activeSleepWhenTimeIsUpLabel control:sleepToggle],
        self.activeNotificationsOffNotice,
    ]];

    Auto stop = [self makeMainButtonWithTitle:KYA_L10N_PANEL_DEACTIVATE action:@selector(stop:)];

    Auto stack = [NSStackView stackViewWithViews:@[group, stop]];
    stack.orientation = NSUserInterfaceLayoutOrientationVertical;
    stack.alignment = NSLayoutAttributeLeading;
    stack.spacing = 12.0f;
    [group.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    [stop.widthAnchor constraintEqualToAnchor:stack.widthAnchor].active = YES;
    self.activeStack = stack;
    return stack;
}

- (NSStackView *)makeFooter
{
    // Plain until the pointer is over them, like the buttons of a toolbar
    Auto settings = [NSButton buttonWithTitle:KYA_L10N_SETTINGS_ELLIPSIS target:self action:@selector(showSettings:)];
    settings.bezelStyle = NSBezelStyleAccessoryBarAction;
    settings.showsBorderOnlyWhileMouseInside = YES;
    // Sized and weighted to match the Quit title beside it
    Auto gearConfiguration = [NSImageSymbolConfiguration configurationWithPointSize:15.0f weight:NSFontWeightMedium scale:NSImageSymbolScaleMedium];
    settings.image = [[NSImage imageWithSystemSymbolName:@"gearshape" accessibilityDescription:KYA_L10N_SETTINGS_ELLIPSIS]
                      imageWithSymbolConfiguration:gearConfiguration];
    settings.imagePosition = NSImageOnly;
    settings.toolTip = KYA_L10N_SETTINGS_ELLIPSIS;
    Auto quit = [NSButton buttonWithTitle:KYA_L10N_QUIT target:NSApp action:@selector(terminate:)];
    quit.bezelStyle = NSBezelStyleAccessoryBarAction;
    quit.showsBorderOnlyWhileMouseInside = YES;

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
    // Assumed until checked, so the notice does not flash up on every opening.
    self.alertsVisible = YES;
    [self reloadDurations];
    [self refresh];
    [self checkAlertsVisible];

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
    [self showFormatHintAsError:NO];

    self.displaySleepSwitch.state = NSUserDefaults.standardUserDefaults.kya_shouldAllowDisplaySleep
        ? NSControlStateValueOn
        : NSControlStateValueOff;
    self.sleepWhenTimeIsUpSwitch.state = NSUserDefaults.standardUserDefaults.kya_shouldSleepWhenTimeIsUp
        ? NSControlStateValueOn
        : NSControlStateValueOff;
    [self updateSleepWhenTimeIsUpAvailability];
}

- (void)checkAlertsVisible
{
    AutoWeak weakSelf = self;
    [KYAUserNotificationCenter.sharedCenter getAlertsVisibleWithCompletion:^(BOOL visible) {
        Auto strongSelf = weakSelf;
        strongSelf.alertsVisible = visible;
        strongSelf.notificationsOffNotice.hidden = visible;
        strongSelf.activeNotificationsOffNotice.hidden = visible;
        [strongSelf updateSleepWhenTimeIsUpAvailability];
        [strongSelf refresh];
    }];
}

/// An indefinite or unreadable duration has no time to be up, and without notifications there
/// is no Cancel to offer, so in either case the switch is greyed out.
- (void)updateSleepWhenTimeIsUpAvailability
{
    BOOL timed = [self enteredTimeInterval] > 0;
    [self setSwitch:self.sleepWhenTimeIsUpSwitch
              label:self.sleepWhenTimeIsUpLabel
            enabled:timed && self.alertsVisible];
}

- (void)refresh
{
    Auto delegate = self.delegate;
    BOOL active = [delegate isActiveForActivationPanel:self];
    self.idleStack.hidden = active;
    self.activeStack.hidden = !active;
    [self refreshSleepCountdown];
    [self fitPopoverToContent];
    if(!active) { return; }

    BOOL allowDisplaySleep = [delegate allowsDisplaySleepForActivationPanel:self];
    self.statusLabel.stringValue = allowDisplaySleep
        ? KYA_L10N_PANEL_ACTIVE_DISPLAY_MAY_SLEEP
        : KYA_L10N_PANEL_ACTIVE_DISPLAY_STAYS_ON;
    self.activeDisplaySleepSwitch.state = allowDisplaySleep ? NSControlStateValueOn : NSControlStateValueOff;

    Auto fireDate = [delegate fireDateForActivationPanel:self];
    self.remainingLabel.stringValue = fireDate != nil
        ? fireDate.kya_localizedRemainingTime
        : KYA_L10N_INDEFINITELY;

    BOOL sleepsWhenTimeIsUp = [delegate sleepsWhenTimeIsUpForActivationPanel:self];
    self.activeSleepWhenTimeIsUpSwitch.state = sleepsWhenTimeIsUp ? NSControlStateValueOn : NSControlStateValueOff;
    [self setSwitch:self.activeSleepWhenTimeIsUpSwitch
              label:self.activeSleepWhenTimeIsUpLabel
            enabled:fireDate != nil && self.alertsVisible];
}

- (void)refreshSleepCountdown
{
    Auto fireDate = [self.delegate sleepCountdownFireDateForActivationPanel:self];
    self.sleepCountdownGroup.hidden = fireDate == nil;
    if(fireDate == nil) { return; }

    NSInteger seconds = MAX((NSInteger)ceil(fireDate.timeIntervalSinceNow), 1);
    self.sleepCountdownLabel.stringValue = seconds == 1
        ? KYA_L10N_PANEL_SLEEPING_IN_ONE_SECOND
        : KYA_L10N_PANEL_SLEEPING_IN_SECONDS(seconds);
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

- (void)showFormatHintAsError:(BOOL)error
{
    self.formatHintLabel.textColor = error ? NSColor.systemRedColor : NSColor.secondaryLabelColor;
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
        [self showFormatHintAsError:YES];
        NSBeep();
        return;
    }
    [self showFormatHintAsError:NO];

    BOOL allowDisplaySleep = self.displaySleepSwitch.state == NSControlStateValueOn;
    BOOL sleepWhenTimeIsUp = self.sleepWhenTimeIsUpSwitch.state == NSControlStateValueOn;
    [self.delegate activationPanel:self
        didRequestActivationWithTimeInterval:timeInterval
                           allowDisplaySleep:allowDisplaySleep
                           sleepWhenTimeIsUp:sleepWhenTimeIsUp];
}

- (void)activeDisplaySleepDidChange:(id)sender
{
    BOOL allowDisplaySleep = self.activeDisplaySleepSwitch.state == NSControlStateValueOn;
    [self.delegate activationPanel:self didChangeAllowDisplaySleep:allowDisplaySleep];
    [self refresh];
}

- (void)activeSleepWhenTimeIsUpDidChange:(id)sender
{
    BOOL sleepWhenTimeIsUp = self.activeSleepWhenTimeIsUpSwitch.state == NSControlStateValueOn;
    [self.delegate activationPanel:self didChangeSleepWhenTimeIsUp:sleepWhenTimeIsUp];
    [self refresh];
}

// Editing the field again clears the red until the next attempt.
- (void)controlTextDidChange:(NSNotification *)notification
{
    [self showFormatHintAsError:NO];
    [self updateSleepWhenTimeIsUpAvailability];
}

- (void)comboBoxSelectionDidChange:(NSNotification *)notification
{
    [self showFormatHintAsError:NO];
    // The field shows the picked item only after this notification.
    AutoWeak weakSelf = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        [weakSelf updateSleepWhenTimeIsUpAvailability];
    });
}

- (void)stop:(id)sender
{
    [self.delegate activationPanelDidRequestDeactivation:self];
}

- (void)cancelSleepCountdown:(id)sender
{
    [self.delegate activationPanelDidRequestSleepCountdownCancel:self];
    [self refresh];
}

- (void)openNotificationSettings:(id)sender
{
    [self.delegate activationPanelDidRequestNotificationSettings:self];
}

- (void)showSettings:(id)sender
{
    [self.delegate activationPanelDidRequestSettings:self];
}

@end
