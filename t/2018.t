use Test::More;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

ok is_tw_holiday(2018, 4, 5), '清明';
ok is_tw_holiday(2018, 6, 18), '端午';
ok !is_tw_holiday(2018, 10, 11);

done_testing;
