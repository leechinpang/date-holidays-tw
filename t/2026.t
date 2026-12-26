use Test::More;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

ok is_tw_holiday(2026, 1,  1);
ok is_tw_holiday(2026, 2, 15), '小年夜';
ok is_tw_holiday(2026, 4,  3), '補假';
ok is_tw_holiday(2026, 4,  4), '兒童節';
ok is_tw_holiday(2026, 4,  5), '清明節';
ok is_tw_holiday(2026, 6, 19), '端午';
ok is_tw_holiday(2026, 9, 25), '中秋節';
ok is_tw_holiday(2026,10, 25), '臺灣光復暨金門古寧頭大捷紀念日';

done_testing;
