use Test2::V0;
use utf8;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

is is_tw_holiday(2022, 1,  29), T();
is is_tw_holiday(2022, 1,  30), T();
is is_tw_holiday(2022, 1,  31), T();
is is_tw_holiday(2022, 2,   1), T();
is is_tw_holiday(2022, 2,   2), T();
is is_tw_holiday(2022, 2,   3), T();
is is_tw_holiday(2022, 2,   4), T();
is is_tw_holiday(2022, 2,   5), T();

is is_tw_holiday(2022, 1, 31), '農曆除夕', '2022 New Year\'s Eve';
is is_tw_holiday(2022, 2,  1), '春節', '2022 Lunar New Year';
is is_tw_holiday(2022, 2,  3), '春節', '2022 third day of Spring Festival';
is is_tw_holiday(2022, 2,  4), '調整放假', '2022 adjusted day off';
is is_tw_holiday(2022, 1, 22), F(), '2022 makeup work Saturday';

is is_tw_holiday(2022, 4,   5), T(), '清明';
is is_tw_holiday(2022, 4,   4), T(), '兒童節';
is is_tw_holiday(2022, 6,   3), T(), '端午';
is is_tw_holiday(2022, 9,   9), T();

my $holidays = tw_holidays(2022);
is $holidays->{'0203'}, '春節';
ok !exists $holidays->{'0233'}, 'invalid 0233 key is gone';

done_testing;
