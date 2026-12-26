use Test::More;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

ok is_tw_holiday(2024, 1,  1);
ok !is_tw_holiday(2024, 2,  7);
ok is_tw_holiday(2024, 2,  8), '小年夜';
ok !is_tw_holiday(2024, 4,  3);
ok is_tw_holiday(2024, 4,  4), '清明 / 兒童節';
ok is_tw_holiday(2024, 4,  5), '補假';
ok is_tw_holiday(2024, 6, 22), '端午';
ok is_tw_holiday(2024, 9, 29), '中秋';

done_testing;
