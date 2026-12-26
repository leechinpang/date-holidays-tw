use Test::More;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

ok is_tw_holiday(2025, 1,  1);
ok is_tw_holiday(2025, 1, 27), '小年夜';
ok is_tw_holiday(2025, 4,  3), '補假';
ok is_tw_holiday(2025, 4,  4), '清明 / 兒童節';
ok is_tw_holiday(2025, 4,  5), '星期六';
ok is_tw_holiday(2025, 5, 30), '補假';
ok is_tw_holiday(2025, 5, 31), '端午';
ok is_tw_holiday(2025,10,  6), '中秋';
ok is_tw_holiday(2025,10, 24), '補假';

done_testing;
