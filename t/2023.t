use Test::More;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

ok is_tw_holiday(2023, 1,  29);
ok !is_tw_holiday(2023, 1,  30);
ok !is_tw_holiday(2023, 1,  31);
ok !is_tw_holiday(2023, 2,   1);
ok !is_tw_holiday(2023, 2,   2);
ok !is_tw_holiday(2023, 2,   3);
ok !is_tw_holiday(2023, 2,   4);
ok is_tw_holiday(2023, 2,   5);
ok !is_tw_holiday(2023, 2,  18);

ok is_tw_holiday(2023, 4,   3);
ok is_tw_holiday(2023, 4,   4), '兒童節';
ok is_tw_holiday(2023, 4,   5), '清明';

ok is_tw_holiday(2023, 6,  22), '端午';
ok !is_tw_holiday(2023, 9,  23);
ok is_tw_holiday(2023, 9,  29), '中秋';

done_testing;
