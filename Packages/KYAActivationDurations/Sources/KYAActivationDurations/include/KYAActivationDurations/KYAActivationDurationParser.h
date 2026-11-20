//
//  KYAActivationDurationParser.h
//  KYAActivationDurations
//

#import <Foundation/Foundation.h>
#import <KYACommon/KYAExport.h>

NS_ASSUME_NONNULL_BEGIN

/// Returned by `KYAActivationDurationParse` when the text is not a duration.
KYA_EXPORT NSTimeInterval const KYAActivationDurationParseFailed;

/// Parses a duration typed by the user and returns it in seconds.
///
/// Accepted forms:
/// - an amount of time: `1h30`, `1h 30m`, `90m`, `1.5h`, `45s`; a bare number is minutes (`90`).
/// - a time of day: `until 18:00`, `18:00`, `until 6pm`, `6:30pm`. The next occurrence of that
///   time is used, so a time that has already passed today means tomorrow.
///
/// @param text The typed text.
/// @param now The reference date for a time of day.
/// @param calendar The calendar (and its time zone) a time of day is read in.
/// @return The duration in seconds, or `KYAActivationDurationParseFailed`.
KYA_EXPORT NSTimeInterval KYAActivationDurationParse(NSString *text, NSDate *now, NSCalendar *calendar);

NS_ASSUME_NONNULL_END
