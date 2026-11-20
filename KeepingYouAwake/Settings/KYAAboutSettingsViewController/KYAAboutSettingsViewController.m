//
//  KYAAboutSettingsViewController.m
//  KeepingYouAwake
//
//  Created by Marcel Dierkes on 18.12.15.
//  Copyright © 2015 Marcel Dierkes. All rights reserved.
//

#import "KYAAboutSettingsViewController.h"
#import "KYALocalizedStrings.h"

@interface KYAAboutSettingsViewController ()
@end

@implementation KYAAboutSettingsViewController

+ (NSImage *)tabViewItemImage
{
    return [NSImage imageWithSystemSymbolName:@"info.circle" accessibilityDescription:nil];
}

+ (NSString *)preferredTitle
{
    return KYA_SETTINGS_L10N_ABOUT;
}

#pragma mark - Bindings

- (NSString *)versionText
{
    return [NSString localizedStringWithFormat:@"%@ %@",
            KYA_L10N_VERSION,
            NSBundle.mainBundle.kya_shortVersionString];
}

- (NSString *)upstreamText
{
    NSString *upstream = NSBundle.mainBundle.infoDictionary[@"KYAUpstreamVersion"];
    return [NSString stringWithFormat:@"Based on KeepingYouAwake %@", upstream];
}

@end
