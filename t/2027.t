use Test2::V0;
use utf8;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

is is_tw_holiday(2027, 1,  1), '開國紀念日';
is is_tw_holiday(2027, 2,  5), '農曆除夕';
is is_tw_holiday(2027, 2,  6), '春節';
is is_tw_holiday(2027, 4,  5), '清明節';
is is_tw_holiday(2027, 4,  6), '補假';
is is_tw_holiday(2027, 5,  1), '勞動節';
is is_tw_holiday(2027, 6,  9), '端午節';
is is_tw_holiday(2027, 9, 15), '中秋節';
is is_tw_holiday(2027, 9, 28), '孔子誕辰紀念日/教師節';
is is_tw_holiday(2027,10, 25), '臺灣光復暨金門古寧頭大捷紀念日';
is is_tw_holiday(2027,12, 25), '行憲紀念日';
is is_tw_holiday(2027, 1,  4), F(), 'ordinary Monday';

done_testing;
