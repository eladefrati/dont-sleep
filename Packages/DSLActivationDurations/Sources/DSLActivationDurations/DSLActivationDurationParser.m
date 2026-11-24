//
//  DSLActivationDurationParser.m
//  DSLActivationDurations
//

#import <DSLActivationDurations/DSLActivationDurationParser.h>
#import <DSLCommon/DSLCommon.h>

NSTimeInterval const DSLActivationDurationParseFailed = -1.0;

// "until 18:00", "18:00", "6pm", "until 6:30 pm". The "until" prefix, the minutes or the
// am/pm suffix is required, otherwise a bare number is read as minutes.
static NSString * const DSLClockPattern = @"^(until\\s+)?(\\d{1,2})(?::(\\d{2}))?\\s*(am|pm)?$";

// "1h30", "1h 30m", "90m", "90", "1.5h", "45s". Unit words are optional for the minutes part
// so that "1h30" and a bare "90" both work. Numbers are possessive so "45s" cannot backtrack
// into 4 minutes and 5 seconds.
static NSString * const DSLAmountPattern =
    @"^(?:(\\d++(?:\\.\\d++)?)\\s*(?:h|hr|hrs|hour|hours))?"
    @"\\s*(?:(\\d++(?:\\.\\d++)?)\\s*(?:m|min|mins|minute|minutes)?)?"
    @"\\s*(?:(\\d++)\\s*(?:s|sec|secs|second|seconds))?$";

static NSString *DSLGroup(NSTextCheckingResult *match, NSUInteger index, NSString *text)
{
    NSRange range = [match rangeAtIndex:index];
    return range.location == NSNotFound ? nil : [text substringWithRange:range];
}

static NSTimeInterval DSLParseClockTime(NSString *text, NSDate *now, NSCalendar *calendar)
{
    Auto regex = [NSRegularExpression regularExpressionWithPattern:DSLClockPattern options:0 error:nil];
    Auto match = [regex firstMatchInString:text options:0 range:NSMakeRange(0, text.length)];
    if(match == nil) { return DSLActivationDurationParseFailed; }

    NSString *until = DSLGroup(match, 1, text);
    NSString *minutes = DSLGroup(match, 3, text);
    NSString *meridiem = DSLGroup(match, 4, text);
    if(until == nil && minutes == nil && meridiem == nil)
    {
        return DSLActivationDurationParseFailed;
    }

    NSInteger hour = DSLGroup(match, 2, text).integerValue;
    NSInteger minute = minutes.integerValue;
    if(minute > 59) { return DSLActivationDurationParseFailed; }

    if(meridiem != nil)
    {
        if(hour < 1 || hour > 12) { return DSLActivationDurationParseFailed; }
        hour = hour % 12 + ([meridiem isEqualToString:@"pm"] ? 12 : 0);
    }
    else if(hour > 23)
    {
        return DSLActivationDurationParseFailed;
    }

    Auto date = [calendar nextDateAfterDate:now
                               matchingHour:hour
                                     minute:minute
                                     second:0
                                    options:NSCalendarMatchNextTime];
    if(date == nil) { return DSLActivationDurationParseFailed; }

    return ceil([date timeIntervalSinceDate:now]);
}

static NSTimeInterval DSLParseAmount(NSString *text)
{
    Auto regex = [NSRegularExpression regularExpressionWithPattern:DSLAmountPattern options:0 error:nil];
    Auto match = [regex firstMatchInString:text options:0 range:NSMakeRange(0, text.length)];
    if(match == nil) { return DSLActivationDurationParseFailed; }

    NSString *hours = DSLGroup(match, 1, text);
    NSString *minutes = DSLGroup(match, 2, text);
    NSString *seconds = DSLGroup(match, 3, text);
    if(hours == nil && minutes == nil && seconds == nil)
    {
        return DSLActivationDurationParseFailed;
    }

    NSTimeInterval total = hours.doubleValue * 3600.0 + minutes.doubleValue * 60.0 + seconds.doubleValue;
    total = round(total);
    return total > 0 ? total : DSLActivationDurationParseFailed;
}

NSTimeInterval DSLActivationDurationParse(NSString *text, NSDate *now, NSCalendar *calendar)
{
    Auto input = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet].lowercaseString;
    if(input.length == 0) { return DSLActivationDurationParseFailed; }

    NSTimeInterval clock = DSLParseClockTime(input, now, calendar);
    if(clock != DSLActivationDurationParseFailed) { return clock; }

    return DSLParseAmount(input);
}
