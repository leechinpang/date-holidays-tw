# Lookup performance

This note records why the holiday lookup was changed after `d3ced8e`, and how each change was made. The timings in `comparison.md` are the later measurements. The earlier numbers below are the checks that chose the change. Holiday answers stayed the same: `computed_year` for 1900–2100 kept the checksum `0ac769aaa514e2b73f0b64510fa63dd2c64adcb6bfc4f3f28166e237f802c030` through the future-year change.

The work used Devel::NYTProf 6.16 on perl 5.44.0. A profiler shows where time goes. A change was kept only after a timing that altered that one cost.

## What was slow

A published year such as 2026 is read from `lib/Date/Holidays/TW/calendar/2026.pm` and then cached. A future year such as 2028 has no file, so the first lookup builds the year in `computed_year`. After that, both kinds of year answer from a cache.

Three costs remained:

- `computed_year` stored each day as the string `YYYY-MM-DD`, then `parts` parsed that string back to year, month, and day.
- A cached `is_tw_holiday` call rebuilt the month-length list in `month_days`, then called `year_holidays` and `sprintf` for the `MMDD` key.
- A later `tw_holidays` call copied the whole year hash so a caller could not mutate the cache.

Functional rewrites, hashrefs in place of hashes, and arrays in place of hashes did not remove those costs. Unix day numbers were slower to convert back to a civil date, and `sort keys` mis-ordered days before 1970.

## Integer date keys

`computed_year` needs a stable key for `%name` and `%kind`. The string key made `ymd` call `sprintf` and `parts` call a regex. On the 1900–2100 profile, `parts` was 473,510 calls.

`ymd` now returns the integer `YYYYMMDD`, for example `20280615`. `parts` splits that integer with division. The makeup-move table uses the same integers. Eight-digit keys still sort in date order, so `sort keys` did not need to change.

A copy of the module with only this change matched `computed_year` for every year from 1900 through 2100. In that check, 40 builds of 2028 fell from 0.370 s to 0.221 s.

The public `tw_holidays` hash still uses `MMDD` string keys such as `'0101'`.

## Date check

After the year was cached, `is_tw_holiday` still called `real_date`, and `real_date` called `month_days`. `month_days` built a 12-element array on every call. That array rebuild was about 2 µs of a lookup that was then about 5 µs.

`month_days` now reads a fixed list and asks `leap_year` only for February. `real_date` checks the month and day bounds directly. Days 1–28 exist in every month, so `is_tw_holiday` skips `real_date` for those days and calls `holiday_on` only for the 29th through the 31st and for impossible dates.

The answers did not change. In the check that chose this, 200,000 cached lookups fell from 1.089 s to 0.259 s.

## Holiday hash copy

`tw_holidays` copied the cached hash on every call. The copy was the later-call cost: about 23.5 µs, against 0.037 µs to return the cached reference.

Returning the internal cache would let a caller change a later lookup. A later change locked one copy with `Hash::Util::lock_hashref` and returned that same hash. The lock stopped a caller assignment, and a later call fell to 2.00 µs. A locked hash is also restricted: reading a missing key dies. Callers read missing keys for workdays, so that lock was withdrawn.

`tw_holidays` copies the cached year on every call again. A caller can edit the returned hash. The cache stays unchanged. A missing workday key is absent, and reading it returns undef.

On 2027-01-02, with the same later-call measurement used in `comparison.md`, a later `tw_holidays(2026)` call is 13.83 µs.

## Future-year build

The first `tw_holidays(2028)` call and the first scan of every day of 2028 both wait on `computed_year`. That build marked every weekend in the previous year, the requested year, and the next year. The weekend test formatted a key and parsed it again.

The weekend fill now calls `weekday` with the year, month, and day. The previous year marks only December weekends, and the next year marks only January weekends. Those are the neighbor months that can touch this year’s makeup. Holidays for the neighbor years are still placed, because a makeup day can cross into the requested year.

`computed_year` for 1900–2100 still matched the earlier checksum. In the fresh-process check, the first 2028 map fell from 3.72 ms to 1.73 ms, and the first 2028 day scan fell from 3.78 ms to 1.94 ms.

## Repeated day lookup

The comparison row for `is_tw_holiday(2026, 1, 1)` repeats one cached day. Each call still entered `year_holidays` and built the `MMDD` key with `sprintf`.

`lookup_map` keeps the last year and an integer-keyed copy of that year. `'0101'` becomes `101`. A repeated call for the same year reads `$month * 100 + $day`. A call for another year rebuilds the integer map. `tw_holidays` still returns the string-keyed hash.

In the comparison measurement, that repeated lookup is 0.45 µs. Python `holidays` 0.111 answers the same day in 0.53 µs.

## What stayed the same

- Official years 2013–2027 are still answered from the DGPA calendar files.
- Other years are still computed, then cached. Outside 1900–2100 that computation still returns weekends and the fixed national days.
- `tw_holidays` still returns holiday names under `MMDD` string keys.
- Impossible dates still return no holiday.
- The module still needs Perl 5.36 or later and core modules only.
