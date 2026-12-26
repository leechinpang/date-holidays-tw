use Test::More;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

ok is_tw_holiday(2017, 4,   4), '清明';
ok !is_tw_holiday(2017, 4,   5);
ok is_tw_holiday(2017, 5,  30), '端午';
ok !is_tw_holiday(2017, 10, 11);

done_testing;
