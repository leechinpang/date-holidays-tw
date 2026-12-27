use Test::More;
use utf8;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

# 2028 has no official table yet. Fallback should still catch core holidays,
# including a short-month Lunar New Year's Eve on lunar 12/29.
is is_tw_holiday(2028, 1,  1), '開國紀念日';
is is_tw_holiday(2028, 1, 25), '農曆除夕', 'short-month New Year\'s Eve';
is is_tw_holiday(2028, 1, 26), '春節';
is is_tw_holiday(2028, 1, 27), '春節';
is is_tw_holiday(2028, 1, 28), '春節';
is is_tw_holiday(2028, 2, 28), '和平紀念日';
is is_tw_holiday(2028, 4,  4), '兒童節及清明節', 'Qingming falls on Children\'s Day';
is is_tw_holiday(2030, 4,  5), '清明節', 'fallback years after 2027 use the current Qingming name';
is is_tw_holiday(2028, 5, 28), '端午節';
is is_tw_holiday(2028,10,  3), '中秋節';
is is_tw_holiday(2028,10, 10), '國慶日';
is is_tw_holiday(2028, 1,  2), '星期六、星期日', '2028 Sunday';
is is_tw_holiday(2028, 5, 29), '補假', 'Dragon Boat Festival makeup';
is is_tw_holiday(2028, 5,  1), '勞動節';

is is_tw_holiday(2029, 2, 12), '農曆除夕', '2029 short-month New Year\'s Eve';
is is_tw_holiday(2030, 2,  2), '農曆除夕', '2030 long-month New Year\'s Eve';

# Qingming can fall on April 6; the old formula window stopped at April 5.
is is_tw_holiday(1902, 4,  6), '民族掃墓節';
is is_tw_holiday(1990, 4,  5), '民族掃墓節', '20th-century Qingming uses C=5.59';
is is_tw_holiday(1990, 4,  4), '兒童節';

# April 5 outside the supported Qingming range should not die.
ok !is_tw_holiday(1900, 4,  5);
ok !is_tw_holiday(2026, 2, 30), 'impossible date is not a holiday';
ok !is_tw_holiday(2027, 2, 29), '2027 is not a leap year';

# These civil dates were wrong in the lunar table.
is is_tw_holiday(1966, 1, 21), '春節', '1966 Lunar New Year';
ok !is_tw_holiday(1966, 2, 21), '1966 table had placed New Year a month late';
is is_tw_holiday(2031, 6, 24), '端午節', '2031 Dragon Boat Festival';
is is_tw_holiday(2031,10,  1), '中秋節', '2031 Mid-Autumn Festival';
ok !is_tw_holiday(2031, 5, 26), '2031 table had placed Dragon Boat a month early';

# Table years stay authoritative: commemorative workdays and makeup Saturdays
# are not holidays.
ok !is_tw_holiday(2013, 2, 23), '2013 makeup work Saturday';
ok !is_tw_holiday(2013, 3,  8), '2013 Women\'s Day was a workday';
ok !is_tw_holiday(2021, 9,  3), '2021 Armed Forces Day was a workday';
ok !is_tw_holiday(2022, 1, 22), '2022 makeup work Saturday';
ok !is_tw_holiday(2013, 5,  1), '2013 Labor Day was an office workday';
ok !is_tw_holiday(2017, 5,  1), '2017 Labor Day was an office workday';
ok !is_tw_holiday(2018, 9,  3), '2018 Armed Forces Day was an office workday';
ok !is_tw_holiday(2020, 9,  3), '2020 Armed Forces Day was an office workday';
is is_tw_holiday(2016, 5,  1), '星期六、星期日', '2016 Labor Day fell on Sunday';
is is_tw_holiday(2025, 9, 28), '孔子誕辰紀念日';

my $cached = tw_holidays(2026);
my $cached_mutated = eval { $cached->{'0101'} = 'MUTATED'; 1 };
ok !$cached_mutated, 'tw_holidays returns a locked hash';
is tw_holidays(2026)->{'0101'}, '開國紀念日', 'official cache stays unchanged';

my $computed = tw_holidays(2028);
my $computed_mutated = eval { $computed->{'0101'} = 'MUTATED'; 1 };
ok !$computed_mutated, 'computed tw_holidays returns a locked hash';
is tw_holidays(2028)->{'0101'}, '開國紀念日', 'computed cache stays unchanged';

done_testing;
