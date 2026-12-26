use Test::More;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

ok is_tw_holiday(2021, 2,  10);
ok is_tw_holiday(2021, 2,  11);
ok is_tw_holiday(2021, 2,  12);
ok is_tw_holiday(2021, 2,  13);
ok is_tw_holiday(2021, 2,  14);
ok is_tw_holiday(2021, 4,   4), '清明 + 兒童節';
ok is_tw_holiday(2021, 4,   5);
ok is_tw_holiday(2021, 6,  14), '端午';
ok !is_tw_holiday(2021, 9,   3);

done_testing;
