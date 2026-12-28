use Test::More;
use Test2::Plugin::NoWarnings;
use utf8;
use Date::Holidays::TW qw(is_tw_holiday);

# qingming_day chose its century constant with `$year < 2001`. A century
# year is year 0 of the formula, so 2000 was counted from 5.59 and 2100
# from 4.81, each the constant of the century before. 2000 came out as
# April 5 and 2100 as April 4, both one day off. 2000-04-05, a Wednesday,
# was returned as 民族掃墓節, and 2100 got a combined 4/4 with 補假 on
# 4/2 and 4/5.
#
# The dates below are the 清明 rows of the Hong Kong Observatory tables,
# read on 2026-12-28:
# https://www.hko.gov.hk/tc/gts/time/calendar/text/files/T2000c.txt
# (and the same path for each other year).

my %hko = (
    1910 => 6,
    1943 => 6,
    1954 => 5,
    2000 => 4,
    2027 => 5,
    2030 => 5,
    2038 => 5,
    2071 => 5,
    2100 => 5,
);
for my $year (sort keys %hko) {
    is Date::Holidays::TW::qingming_day($year), $hko{$year},
        "$year Qingming is April $hko{$year}";
}

# The years on each side of a century year keep their dates.
is Date::Holidays::TW::qingming_day(1999), 5, '1999 stays April 5';
is Date::Holidays::TW::qingming_day(2001), 5, '2001 stays April 5';
is Date::Holidays::TW::qingming_day(2099), 4, '2099 stays April 4';

# 2000-04-04 is a Tuesday and holds both days. April 5 is a workday.
is is_tw_holiday(2000, 4, 4), '兒童節及民族掃墓節';
ok !is_tw_holiday(2000, 4, 5), '2000-04-05 is a workday';

# 2100-04-04 is a Sunday. Qingming is the Monday, so the makeup day for
# 兒童節 is the Tuesday, and the Friday before is a workday.
ok !is_tw_holiday(2100, 4, 2), '2100-04-02 is a workday';
is is_tw_holiday(2100, 4, 4), '兒童節';
is is_tw_holiday(2100, 4, 5), '清明節';
is is_tw_holiday(2100, 4, 6), '補假';

done_testing;
