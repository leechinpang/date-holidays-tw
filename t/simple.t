use Test::More;

use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

ok is_tw_holiday(2020, 2, 28);
ok is_tw_holiday(2020, 11, 1), 'A Sunday';
ok !is_tw_holiday(2020, 11, 2);

ok is_tw_holiday(2020, 4, 4), "Qingming in 2020.";
ok is_tw_holiday(2021, 4, 4), "Qingming in 2021.";
ok is_tw_holiday(2022, 4, 5), "Qingming in 2022.";
ok is_tw_holiday(2023, 4, 5), "Qingming in 2023.";
ok is_tw_holiday(2024, 4, 4), "Qingming in 2024.";

ok is_tw_holiday(2020, 10, 1), "Mid-autum festival in 2020.";

ok !is_tw_holiday(2013, 2, 23), 'makeup work Saturday is not a holiday';
ok is_tw_holiday(2013, 2, 24), 'Sunday remains a holiday in table years';

done_testing;

