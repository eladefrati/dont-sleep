//
//  DSLLocalizedStrings.c
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 10.08.19.
//  Copyright © 2019 Marcel Dierkes. All rights reserved.
//

#import <Foundation/Foundation.h>

#pragma mark - Generic

#define DSL_L10N_OK NSLocalizedString(@"OK", @"OK")
#define DSL_L10N_CANCEL NSLocalizedString(@"Cancel", @"Cancel")
#define DSL_L10N_DEFAULT NSLocalizedString(@"Default", @"Default")

#pragma mark - Main Menu

#define DSL_L10N_SETTINGS_ELLIPSIS NSLocalizedString(@"Settings…", @"Settings…")
#define DSL_L10N_QUIT NSLocalizedString(@"Quit", @"Quit")

#pragma mark -

#define DSL_L10N_DURATION_ALREADY_ADDED NSLocalizedString(@"This duration has already been added.", @"This duration has already been added.")

#define DSL_L10N_DURATION_INVALID_INPUT NSLocalizedString(@"The entered duration is invalid. Please try again.", @"The entered duration is invalid. Please try again.")

#define DSL_L10N_INDEFINITELY NSLocalizedString(@"Indefinitely", @"Indefinitely")

#define DSL_L10N_VERSION NSLocalizedString(@"Version", @"Version")

#pragma mark - Panel

#define DSL_L10N_PANEL_KEEP_AWAKE_FOR NSLocalizedString(@"Keep awake for", @"Keep awake for")
#define DSL_L10N_PANEL_DURATION_PLACEHOLDER NSLocalizedString(@"1h30, 90m or until 18:00", @"1h30, 90m or until 18:00")
#define DSL_L10N_PANEL_DURATION_INVALID NSLocalizedString(@"Type a duration like 1h30 or 90m, or a time like until 18:00.", @"Type a duration like 1h30 or 90m, or a time like until 18:00.")
#define DSL_L10N_PANEL_ACTIVATE NSLocalizedString(@"Activate", @"Activate")
#define DSL_L10N_PANEL_DEACTIVATE NSLocalizedString(@"Deactivate", @"Deactivate")
#define DSL_L10N_PANEL_ACTIVE_DISPLAY_STAYS_ON NSLocalizedString(@"Preventing sleep, display stays on", @"Preventing sleep, display stays on")
#define DSL_L10N_PANEL_ACTIVE_DISPLAY_MAY_SLEEP NSLocalizedString(@"Preventing sleep, display may sleep", @"Preventing sleep, display may sleep")

#pragma mark - Notifications

#define DSL_L10N_PREVENTING_SLEEP_INDEFINITELY_TITLE NSLocalizedString(@"Preventing Sleep", @"Preventing Sleep")

#define DSL_L10N_PREVENTING_SLEEP_INDEFINITELY_BODY_TEXT NSLocalizedString(@"You can still manually enable sleep mode for your Mac.", @"You can still manually enable sleep mode for your Mac.")

#define DSL_L10N_FORMAT_PREVENTING_SLEEP_FOR_TIME_TITLE NSLocalizedString(@"Preventing Sleep for %@", @"Preventing Sleep for %@")
#define DSL_L10N_PREVENTING_SLEEP_FOR_TIME_TITLE(_str) [NSString stringWithFormat:DSL_L10N_FORMAT_PREVENTING_SLEEP_FOR_TIME_TITLE, (NSString *)(_str)]

#define DSL_L10N_PREVENTING_SLEEP_FOR_TIME_BODY_TEXT NSLocalizedString(@"Afterwards your Mac will automatically go to sleep again when unused.", @"Afterwards your Mac will automatically go to sleep again when unused.")

#define DSL_L10N_ALLOWING_SLEEP_TITLE NSLocalizedString(@"Allowing Sleep", @"Allowing Sleep")

#define DSL_L10N_ALLOWING_SLEEP_BODY_TEXT NSLocalizedString(@"Your Mac will automatically go to sleep when unused.", @"Your Mac will automatically go to sleep when unused.")

#pragma mark - Settings

#define DSL_L10N_ALLOW_DISPLAY_SLEEP NSLocalizedString(@"Allow the display to sleep", @"Allow the display to sleep")
#define DSL_L10N_SLEEP_WHEN_TIME_IS_UP NSLocalizedString(@"Put the Mac to sleep when time is up", @"Put the Mac to sleep when time is up")
#define DSL_L10N_SLEEP_NOTIFICATIONS_OFF NSLocalizedString(@"Notifications are off, so the Mac won't be put to sleep.", @"Notifications are off, so the Mac won't be put to sleep.")
#define DSL_L10N_ALLOW_NOTIFICATIONS_ELLIPSIS NSLocalizedString(@"Allow Notifications…", @"Allow Notifications…")
#define DSL_L10N_PANEL_SLEEPING_IN_SECONDS(n) [NSString stringWithFormat:NSLocalizedString(@"Going to sleep in %ld seconds", @"Going to sleep in %ld seconds"), (long)n]
#define DSL_L10N_PANEL_SLEEPING_IN_ONE_SECOND NSLocalizedString(@"Going to sleep in 1 second", @"Going to sleep in 1 second")
#define DSL_L10N_ALLOWING_SLEEP_BEFORE_COUNTDOWN_BODY_TEXT NSLocalizedString(@"Your Mac will sleep in 30 seconds.", @"Your Mac will sleep in 30 seconds.")
#define DSL_L10N_SLEEP_COUNTDOWN_TITLE NSLocalizedString(@"Putting the Mac to sleep in 30 seconds", @"Putting the Mac to sleep in 30 seconds")
#define DSL_L10N_SLEEP_COUNTDOWN_BODY_TEXT NSLocalizedString(@"Time is up. Choose Cancel to leave it awake.", @"Time is up. Choose Cancel to leave it awake.")
#define DSL_L10N_ACTIVATE_ON_EXTERNAL_DISPLAY NSLocalizedString(@"Activate when an external display is connected", @"Activate when an external display is connected")
#define DSL_L10N_DEACTIVATE_ON_USER_SWITCH NSLocalizedString(@"Deactivate when switched to another user account", @"Deactivate when switched to another user account")
#define DSL_L10N_DURATIONS_ALERT_REALLY_RESET_TITLE NSLocalizedString(@"Reset Activation Durations", @"Reset Activation Durations")
#define DSL_L10N_DURATIONS_ALERT_REALLY_RESET_MESSAGE NSLocalizedString(@"Do you really want to reset the activation durations to the default values?", @"Do you really want to reset the activation durations to the default values?")

