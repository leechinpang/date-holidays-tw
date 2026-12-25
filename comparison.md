# Lookup comparison

Measured 2026-12-25 on this machine with perl 5.44.0. Each timed loop had three warm-up calls. The old code is `d51aafa` (DateTime and DateTime::Calendar::Chinese). The new code is `d7d064a` (official DGPA file when one exists, otherwise the statutory rules).

## Answers

For 2013–2027, all 5,479 days agree.

2028 has no official file. The new rules mark 111 days that the old fallback left blank:

| Name | Days |
|---|---:|
| 星期六、星期日 | 104 |
| 小年夜 | 1 |
| 勞動節 | 1 |
| 孔子誕辰紀念日/教師節 | 1 |
| 臺灣光復暨金門古寧頭大捷紀念日 | 1 |
| 行憲紀念日 | 1 |
| 補假 | 2 |

Those names are the ones the 2026 and 2027 office calendars use. The old fallback did not apply them to a year without a table.

## Speed

| Lookup | Old | New |
|---|---:|---:|
| `is_tw_holiday(2026, 1, 1)`, 5,000 calls | 80.1 µs | 3.3 µs |
| Every day of 2026 | 24.0 ms | 1.3 ms |
| `tw_holidays(2026)` | 12 µs | 39 µs |
| `tw_holidays(2028)` | 4.63 s | 9.6 ms |
| Every day of 2028, one call at a time | 5.03 s | 2.36 s |

A published year is a file read and then a hash lookup. One computed year, 2028, is a single 9.6 ms build. The timings above were taken before computed years were cached. A later lookup reuses that build, so asking for each day of 2028 no longer rebuilds the year.
