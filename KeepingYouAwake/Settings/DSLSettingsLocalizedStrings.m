//
//  DSLSettingsLocalizedStrings.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 20.09.21.
//  Copyright © 2021 Marcel Dierkes. All rights reserved.
//

#import <Foundation/Foundation.h>

#define DSL_SETTINGS_LOCALIZED_STRING(__key, __comment) \
    NSLocalizedStringFromTableInBundle( \
    __key, \
    @"DSLSettings", \
    NSBundle.mainBundle, \
    __comment)

#define DSL_SETTINGS_L10N_TITLE DSL_SETTINGS_LOCALIZED_STRING(@"Don't Sleep! – Settings", @"Don't Sleep! – Settings")

#define DSL_SETTINGS_L10N_GENERAL DSL_SETTINGS_LOCALIZED_STRING(@"General", @"General")
#define DSL_SETTINGS_L10N_ACTIVATION_DURATION DSL_SETTINGS_LOCALIZED_STRING(@"Activation Duration", @"Activation Duration")
#define DSL_SETTINGS_L10N_BATTERY DSL_SETTINGS_LOCALIZED_STRING(@"Battery", @"Battery")
#define DSL_SETTINGS_L10N_ADVANCED DSL_SETTINGS_LOCALIZED_STRING(@"Advanced", @"Advanced")
#define DSL_SETTINGS_L10N_UPDATES DSL_SETTINGS_LOCALIZED_STRING(@"Updates", @"Updates")
#define DSL_SETTINGS_L10N_ABOUT DSL_SETTINGS_LOCALIZED_STRING(@"About", @"About")
