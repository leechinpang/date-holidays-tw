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

# Outside 1900-2100 the lunar table and Qingming formula have no row.
# Weekends and the fixed national days are still returned.
is is_tw_holiday(1899, 1,  1), '中華民國開國紀念日', '1899 still marks New Year';
is is_tw_holiday(1899, 2, 28), '和平紀念日', '1899 still marks Peace Memorial Day';
is is_tw_holiday(1899, 10, 10), '國慶日', '1899 still marks National Day';
ok !is_tw_holiday(1899, 4,  5), '1899 has no Qingming date';
is is_tw_holiday(2101, 1,  1), '開國紀念日', '2101 still marks New Year';
is is_tw_holiday(2100, 12, 31), '補假', 'Saturday 2101-01-01 is made up on the previous working day';
is is_tw_holiday(2101, 2, 28), '和平紀念日', '2101 still marks Peace Memorial Day';
is is_tw_holiday(2101, 10, 10), '國慶日', '2101 still marks National Day';
ok !is_tw_holiday(2101, 4,  5), '2101 has no Qingming date';

for my $year (1899, 2101) {
    my $weekend;
    for my $day (1 .. 7) {
        my $name = is_tw_holiday($year, 1, $day) // '';
        $weekend = sprintf('%02d%02d', 1, $day) if $name eq '星期六、星期日';
    }
    ok $weekend, "$year still marks a January weekend";
    my $lunar;
    for my $month (1 .. 12) {
        for my $day (1 .. 31) {
            my $name = is_tw_holiday($year, $month, $day) // '';
            $lunar = 1 if $name =~ /除夕|春節|端午|中秋|小年夜/;
        }
    }
    ok !$lunar, "$year omits lunar festivals outside the table";
}

# Computed years before 2026 follow the DGPA office calendars: a weekday
# May 1 stays a workday. A weekend May 1 is still a weekend.
for my $year (2012, 2024) {
    my $name = is_tw_holiday($year, 5, 1);
    my $weekend = Date::Holidays::TW::weekend_on($year, 5, 1);
    if ($weekend) {
        is $name, '星期六、星期日', "$year-05-01 is a weekend";
    }
    else {
        ok !$name, "$year-05-01 stays an office workday before 2026";
    }
}
is is_tw_holiday(2028, 5, 1), '勞動節', 'computed years from 2026 mark Labor Day';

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
ok !defined $cached->{'0615'}, 'official tw_holidays workday read is undef';
$cached->{'0101'} = 'MUTATED';
is tw_holidays(2026)->{'0101'}, '開國紀念日', 'official cache stays unchanged';

my $computed = tw_holidays(2028);
ok !defined $computed->{'0615'}, 'computed tw_holidays workday read is undef';
$computed->{'0101'} = 'MUTATED';
is tw_holidays(2028)->{'0101'}, '開國紀念日', 'computed cache stays unchanged';

done_testing;
