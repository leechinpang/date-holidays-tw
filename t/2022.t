use Test::More;
use utf8;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

ok is_tw_holiday(2022, 1,  29);
ok is_tw_holiday(2022, 1,  30);
ok is_tw_holiday(2022, 1,  31);
ok is_tw_holiday(2022, 2,   1);
ok is_tw_holiday(2022, 2,   2);
ok is_tw_holiday(2022, 2,   3);
ok is_tw_holiday(2022, 2,   4);
ok is_tw_holiday(2022, 2,   5);

is is_tw_holiday(2022, 1, 31), '農曆除夕', '2022 New Year\'s Eve';
is is_tw_holiday(2022, 2,  1), '春節', '2022 Lunar New Year';
is is_tw_holiday(2022, 2,  3), '春節', '2022 third day of Spring Festival';
is is_tw_holiday(2022, 2,  4), '調整放假', '2022 adjusted day off';
ok !is_tw_holiday(2022, 1, 22), '2022 makeup work Saturday';

ok is_tw_holiday(2022, 4,   5), 'Qingming';
ok is_tw_holiday(2022, 4,   4), 'Children\'s Day';
ok is_tw_holiday(2022, 6,   3), 'Dragon Boat Festival';
ok is_tw_holiday(2022, 9,   9);

my $holidays = tw_holidays(2022);
is $holidays->{'0203'}, '春節';
ok !exists $holidays->{'0233'}, 'invalid 0233 key is gone';

done_testing;
