# Lookup comparison

Measured 2026-12-27 on this machine with perl 5.44.0. The original module is `9a2b50a`, the perltaiwan/Date-Holidays-TW tree after the v0.9.0 release commit. It uses DateTime 1.68 and DateTime::Calendar::Chinese 1.00. The present fork is the working tree after `e71e93a` on `fun`, including the locked `tw_holidays` hash. It is pure Perl, needs Perl 5.36 or later, and uses only core modules.

Each answer below is the string `is_tw_holiday` returns for that day. An empty result is a workday. Each timing is the median of five fresh processes.

## Why this fork

Installing the original module ran into its dependency chain. The module requires DateTime::Calendar::Chinese, and that module loads DateTime::Astro. DateTime::Astro is an XS module and needs the MPFR library. The install was difficult on an Intel Mac, and getting it working took some tweaking with assistance from AI.

The fork drops DateTime, DateTime::Calendar::Chinese, and DateTime::Astro. It is pure Perl, needs Perl 5.36 or later, and uses only core modules, on macOS and Linux.

The second reason was to use a faster and more reliable module. The timings against the original module show the fork answering lookups more quickly. The answer comparison shows the fork following the DGPA office calendars and the civil lunar dates.

## What each version uses

| | Original `9a2b50a` | Present fork |
|---|---|---|
| Runtime | DateTime and DateTime::Calendar::Chinese | Perl 5.36 and core modules |
| 2013–2027 | Embedded `%CAL` tables | DGPA office calendars in `lib/Date/Holidays/TW/calendar/` |
| Other years in 1900–2100 | Fixed national days, Qingming, and lunar festivals from DateTime::Calendar::Chinese | Weekends, makeup days, current office names, and a civil lunar table for UTC+8 |
| `is_tw_holiday` | Builds a DateTime on every call | Reads a cached year map |
| `tw_holidays` | Walks the year once, then caches the hash | Builds or loads the year once, then returns a locked hash |
| Impossible date such as 2026-02-30 | DateTime dies | Returns no holiday |

The original README says weekend makeup is unimplemented. The original tables for 2013–2027 include weekends and makeup days. Years outside those tables use the fallback festivals alone.

## Answers for 2013–2027

These 15 years have 5,478 days. The two versions agree on 5,459 days and differ on 19. The fork follows the DGPA office calendars shipped with the module. The original tables mark several office workdays as holidays, and they use older names on four days in 2022.

| Date | Original | Fork |
|---|---|---|
| 2013-05-01, 2014-05-01, 2015-05-01, 2017-05-01, 2018-05-01, 2019-05-01, 2020-05-01 | 勞動節 | workday |
| 2015-09-03, 2018-09-03, 2019-09-03, 2020-09-03 | 軍人節 | workday |
| 2016-05-01 | 勞動節 | 星期六、星期日 |
| 2016-09-03, 2017-09-03 | 軍人節 | 星期六、星期日 |
| 2022-01-31 | 調整放假日 | 農曆除夕 |
| 2022-02-01 | 農曆除夕 | 春節 |
| 2022-02-04 | 春節 | 調整放假 |
| 2022-09-09 | 調整放假日 | 補假 |
| 2025-09-28 | 星期六、星期日 | 孔子誕辰紀念日 |

Across 2013–2027 the original marks 1,753 holidays and the fork marks 1,742. The 11-day gap is the weekday Labor Day and Armed Forces Day rows above.

## Answers for years without an official calendar

2028, 1966, and 2031 have no DGPA file in either tree. The original fallback marks weekends as workdays, omits makeup days, and keeps the older festival names. The fork marks weekends, adds makeup days, and uses the office names that apply to that year.

### 2028

2028 has 366 days. The versions agree on 252 days and differ on 114.

The original marks 9 holidays: 中華民國開國紀念日, 春節 on 01-26 through 01-28, 和平紀念日, 兒童節, 端午節, 中秋節, and 國慶日. The fork marks 121 holidays. The lunar festival dates for 春節, 端午節, and 中秋節 agree. The original records 除夕 only for lunar 12/30. 2028-01-25 is lunar 12/29, so the original returns a workday for 除夕.

| Name the fork returns | Days the original leaves blank |
|---|---:|
| 星期六、星期日 | 104 |
| 補假 | 2 |
| 小年夜 | 1 |
| 農曆除夕 | 1 |
| 勞動節 | 1 |
| 孔子誕辰紀念日/教師節 | 1 |
| 臺灣光復暨金門古寧頭大捷紀念日 | 1 |
| 行憲紀念日 | 1 |

Two shared holidays use different names. The original returns 中華民國開國紀念日 on 2028-01-01 and 兒童節 on 2028-04-04. The fork returns 開國紀念日 and 兒童節及清明節.

### 1966 and 2031

DateTime::Calendar::Chinese, as called by the original module, disagrees with the civil lunar calendar for UTC+8 on these years. The fork table matches that civil calendar.

| Festival | Original | Fork and civil date |
|---|---|---|
| 1966 農曆除夕 and 春節 | 1966-02-19 through 02-22 | 1966-01-20 through 01-23 |
| 2031 端午節 | 2031-05-25 | 2031-06-24 |
| 2031 中秋節 | 2031-09-01 | 2031-10-01 |

1966 has 365 days. The versions agree on 254 days and differ on 111. The original marks 10 holidays. Its Qingming line computes a century constant and then uses 4.81 for every year, so 1966 falls on April 4 and the result for that day is 兒童節. The fork uses 5.59 before 2001, returns 民族掃墓節 on 1966-04-05, and also marks the 補假 and 調整放假日 that follow the festivals.

2031 has 365 days. The versions agree on 251 days and differ on 114. The original marks 10 holidays. The fork marks 119, including the corrected 端午節 and 中秋節, 清明節 on 04-05, and the current office holidays.

## Speed

| Lookup | Original | Fork |
|---|---:|---:|
| `is_tw_holiday(2026, 1, 1)`, mean of 5,000 calls | 57.75 µs | 0.61 µs |
| Every day of 2026, one call at a time | 834.13 ms | 0.50 ms |
| `tw_holidays(2026)`, first call | 778.39 ms | 0.28 ms |
| `tw_holidays(2026)`, later call | 3.00 µs | 2.00 µs |
| `tw_holidays(2028)`, first call | 1877.61 ms | 3.62 ms |
| Every day of 2028, first pass | 1938.11 ms | 4.06 ms |
| Every day of 2028, after the year is cached | 1888.14 ms | 0.27 ms |

A published year on the fork is one TSV read and then hash lookups. The original builds a DateTime on every `is_tw_holiday` call, and `tw_holidays` walks every day of the year even when a table exists. A later `tw_holidays` call returns the cached hash on both versions. The fork locks that hash with `Hash::Util`, so a caller cannot change a holiday name in it. Each original `is_tw_holiday` call rebuilds the DateTime, so a second pass over 2028 still takes about 1.89 s. The fork reuses the computed year, and the second pass over 2028 takes 0.27 ms.

## Speed against Python holidays

Measured on the same machine with the present module on perl 5.44.0 and the Python package `holidays` 0.111 on Python 3.12.13. Each timing is the median of five fresh processes. The Perl call is `is_tw_holiday` or `tw_holidays`. The Python call is `holidays.country_holidays("TW")`, then `.get(date(...))` for one day, or `years=` for one year. Python `holidays` defaults to public holidays and returned 22 days for 2026. The Perl module also returns weekends and the other office-calendar days. These rows compare lookup time. Library load is timed on its own. The other rows start after the library is loaded.

| Lookup | Fork | holidays 0.111 |
|---|---:|---:|
| Load the library | 7.60 ms | 52.64 ms |
| First lookup of 2026-01-01, after the library is loaded | 0.23 ms | 5.19 ms |
| `is_tw_holiday(2026, 1, 1)` or `.get`, mean of 5,000 calls | 0.61 µs | 0.54 µs |
| Every day of 2026, one call at a time | 0.50 ms | 5.59 ms |
| Holiday map for 2026, first call | 0.28 ms | 4.98 ms |
| Holiday map for 2026, later call | 2.00 µs | 3.92 µs |
| Holiday map for 2028, first call | 3.62 ms | 4.75 ms |
| Every day of 2028, first pass | 4.06 ms | 5.49 ms |
| Every day of 2028, after the year is cached | 0.27 ms | 0.39 ms |

Loading the Perl module takes 7.60 ms. Importing `holidays` takes 52.64 ms. After that, a repeated lookup of one day is close: 0.61 µs for the fork and 0.54 µs for `holidays`. The fork builds 2026 faster, 0.28 ms against 4.98 ms, and builds 2028 in 3.62 ms against 4.75 ms. A later holiday-map call is 2.00 µs for the fork and 3.92 µs for `holidays`. A cached scan of 2028 is 0.27 ms for the fork and 0.39 ms for `holidays`.
