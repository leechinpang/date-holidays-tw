use Test::More;
use Test2::Plugin::NoWarnings;
use utf8;
use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

# A cached lookup used to format the year with sprintf and then walk
# is_tw_holiday -> holiday_on -> real_date on every call. Days 1-28
# exist in every month, including 2026-06-15.

ok !is_tw_holiday(2026, 6, 15), '2026-06-15 is a workday';
is is_tw_holiday(2026, 6, 19), '端午節';
is is_tw_holiday(2026, 1, 1), '開國紀念日';
is is_tw_holiday(2026, 2, 28), '和平紀念日';
ok Date::Holidays::TW::real_date(2024, 2, 29), '2024-02-29 is a real leap day';
ok !is_tw_holiday(2024, 2, 29), '2024-02-29 is a workday';
ok !is_tw_holiday(2026, 2, 29), '2026-02-29 is not a real date';
ok !is_tw_holiday(2026, 2, 30), 'impossible date is not a holiday';
ok !is_tw_holiday(2026, 4, 31), 'April has no 31st';
ok !is_tw_holiday(2026, 6, 31), 'June has no 31st';
ok is_tw_holiday(2026, 1, 31), 'January 31 can be a holiday';
ok !is_tw_holiday(2026, 0, 15);
ok !is_tw_holiday(2026, 13, 15);
ok !is_tw_holiday(2026, 6, 0);
ok !is_tw_holiday(2026, 6, 32);

my $map = tw_holidays(2026);
is $map->{'0619'}, '端午節';
ok !exists $map->{'0615'}, 'the workday is absent from the year map';
ok Date::Holidays::TW::official_calendar(2026), '2026 still loads from the official calendar';
ok !Date::Holidays::TW::official_calendar(2028), '2028 still has no official calendar';

done_testing;
