//
//  DSLAboutSettingsViewController.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 18.12.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import "DSLAboutSettingsViewController.h"
#import "DSLLocalizedStrings.h"

@interface DSLAboutSettingsViewController ()
@end

@implementation DSLAboutSettingsViewController

+ (NSImage *)tabViewItemImage
{
    return [NSImage imageWithSystemSymbolName:@"info.circle" accessibilityDescription:nil];
}

+ (NSString *)preferredTitle
{
    return DSL_SETTINGS_L10N_ABOUT;
}

#pragma mark - Bindings

- (NSString *)versionText
{
    return [NSString localizedStringWithFormat:@"%@ %@",
            DSL_L10N_VERSION,
            NSBundle.mainBundle.dsl_shortVersionString];
}

- (NSString *)upstreamText
{
    NSString *upstream = NSBundle.mainBundle.infoDictionary[@"DSLUpstreamVersion"];
    return [NSString stringWithFormat:@"Based on KeepingYouAwake %@", upstream];
}

@end
