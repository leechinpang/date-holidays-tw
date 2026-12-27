use Test::More;
use Test2::Plugin::NoWarnings;
use utf8;
use Date::Holidays::TW qw(is_tw_holiday);

# Cached is_tw_holiday used to rebuild the month-length list on every
# call, through real_date and month_days. The answers below are the
# ones that check already returned.

is Date::Holidays::TW::month_days(2026, 1), 31;
is Date::Holidays::TW::month_days(2026, 2), 28, '2026 February has 28 days';
is Date::Holidays::TW::month_days(2024, 2), 29, '2024 February has 29 days';
is Date::Holidays::TW::month_days(2000, 2), 29, '2000 is a leap year';
is Date::Holidays::TW::month_days(1900, 2), 28, '1900 is not a leap year';
is Date::Holidays::TW::month_days(2100, 2), 28, '2100 is not a leap year';
is Date::Holidays::TW::month_days(2026, 4), 30;
is Date::Holidays::TW::month_days(2026, 12), 31;
ok !defined Date::Holidays::TW::month_days(2026, 13),
    'month 13 has no length';

ok Date::Holidays::TW::real_date(2026, 2, 28);
ok !Date::Holidays::TW::real_date(2026, 2, 29);
ok Date::Holidays::TW::real_date(2024, 2, 29);
ok !Date::Holidays::TW::real_date(2024, 2, 30);
ok !Date::Holidays::TW::real_date(2026, 4, 31);
ok Date::Holidays::TW::real_date(2026, 6, 15);
ok !Date::Holidays::TW::real_date(2026, 0, 1);
ok !Date::Holidays::TW::real_date(2026, 13, 1);
ok !Date::Holidays::TW::real_date(2026, 1, 0);
ok !Date::Holidays::TW::real_date(2026, 1, 32);

ok !is_tw_holiday(2026, 2, 30), 'impossible date is not a holiday';
ok !is_tw_holiday(2027, 2, 29), '2027 is not a leap year';
is is_tw_holiday(2026, 2, 28), '和平紀念日';

done_testing;
