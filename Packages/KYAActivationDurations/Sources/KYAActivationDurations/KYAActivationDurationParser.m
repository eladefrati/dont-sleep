//
//  KYAActivationDurationParser.m
//  KYAActivationDurations
//

#import <KYAActivationDurations/KYAActivationDurationParser.h>
#import <KYACommon/KYACommon.h>

NSTimeInterval const KYAActivationDurationParseFailed = -1.0;

// "until 18:00", "18:00", "6pm", "until 6:30 pm". The "until" prefix, the minutes or the
// am/pm suffix is required, otherwise a bare number is read as minutes.
static NSString * const KYAClockPattern = @"^(until\\s+)?(\\d{1,2})(?::(\\d{2}))?\\s*(am|pm)?$";

// "1h30", "1h 30m", "90m", "90", "1.5h", "45s". Unit words are optional for the minutes part
// so that "1h30" and a bare "90" both work. Numbers are possessive so "45s" cannot backtrack
// into 4 minutes and 5 seconds.
static NSString * const KYAAmountPattern =
    @"^(?:(\\d++(?:\\.\\d++)?)\\s*(?:h|hr|hrs|hour|hours))?"
    @"\\s*(?:(\\d++(?:\\.\\d++)?)\\s*(?:m|min|mins|minute|minutes)?)?"
    @"\\s*(?:(\\d++)\\s*(?:s|sec|secs|second|seconds))?$";

static NSString *KYAGroup(NSTextCheckingResult *match, NSUInteger index, NSString *text)
{
    NSRange range = [match rangeAtIndex:index];
    return range.location == NSNotFound ? nil : [text substringWithRange:range];
}

static NSTimeInterval KYAParseClockTime(NSString *text, NSDate *now, NSCalendar *calendar)
{
    Auto regex = [NSRegularExpression regularExpressionWithPattern:KYAClockPattern options:0 error:nil];
    Auto match = [regex firstMatchInString:text options:0 range:NSMakeRange(0, text.length)];
    if(match == nil) { return KYAActivationDurationParseFailed; }

    NSString *until = KYAGroup(match, 1, text);
    NSString *minutes = KYAGroup(match, 3, text);
    NSString *meridiem = KYAGroup(match, 4, text);
    if(until == nil && minutes == nil && meridiem == nil)
    {
        return KYAActivationDurationParseFailed;
    }

    NSInteger hour = KYAGroup(match, 2, text).integerValue;
    NSInteger minute = minutes.integerValue;
    if(minute > 59) { return KYAActivationDurationParseFailed; }

    if(meridiem != nil)
    {
        if(hour < 1 || hour > 12) { return KYAActivationDurationParseFailed; }
        hour = hour % 12 + ([meridiem isEqualToString:@"pm"] ? 12 : 0);
    }
    else if(hour > 23)
    {
        return KYAActivationDurationParseFailed;
    }

    Auto date = [calendar nextDateAfterDate:now
                               matchingHour:hour
                                     minute:minute
                                     second:0
                                    options:NSCalendarMatchNextTime];
    if(date == nil) { return KYAActivationDurationParseFailed; }

    return ceil([date timeIntervalSinceDate:now]);
}

static NSTimeInterval KYAParseAmount(NSString *text)
{
    Auto regex = [NSRegularExpression regularExpressionWithPattern:KYAAmountPattern options:0 error:nil];
    Auto match = [regex firstMatchInString:text options:0 range:NSMakeRange(0, text.length)];
    if(match == nil) { return KYAActivationDurationParseFailed; }

    NSString *hours = KYAGroup(match, 1, text);
    NSString *minutes = KYAGroup(match, 2, text);
    NSString *seconds = KYAGroup(match, 3, text);
    if(hours == nil && minutes == nil && seconds == nil)
    {
        return KYAActivationDurationParseFailed;
    }

    NSTimeInterval total = hours.doubleValue * 3600.0 + minutes.doubleValue * 60.0 + seconds.doubleValue;
    total = round(total);
    return total > 0 ? total : KYAActivationDurationParseFailed;
}

NSTimeInterval KYAActivationDurationParse(NSString *text, NSDate *now, NSCalendar *calendar)
{
    Auto input = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet].lowercaseString;
    if(input.length == 0) { return KYAActivationDurationParseFailed; }

    NSTimeInterval clock = KYAParseClockTime(input, now, calendar);
    if(clock != KYAActivationDurationParseFailed) { return clock; }

    return KYAParseAmount(input);
}
