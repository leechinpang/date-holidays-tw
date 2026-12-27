use Test::More;
use Test2::Plugin::NoWarnings;
use utf8;
use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

# A repeated is_tw_holiday call used to ask year_holidays and sprintf
# for the MMDD key every time. The answer must stay the same when the
# year changes and then returns, including a workday and a day after the 28th.

is is_tw_holiday(2026, 1, 1), '開國紀念日';
is is_tw_holiday(2026, 1, 1), '開國紀念日', 'repeated 2026-01-01 stays the same';
ok !is_tw_holiday(2026, 6, 15), '2026-06-15 stays a workday';
is is_tw_holiday(2026, 1, 31), '星期六、星期日';
is is_tw_holiday(2028, 1, 1), '開國紀念日';
is is_tw_holiday(2028, 1, 2), '星期六、星期日';
is is_tw_holiday(2026, 1, 1), '開國紀念日', 'returning to 2026 does not keep the 2028 map';
ok !is_tw_holiday(2026, 2, 30), 'impossible date stays empty';

my $map = tw_holidays(2026);
is $map->{'0101'}, '開國紀念日';
ok exists $map->{'0101'}, 'tw_holidays still uses MMDD string keys';
ok !exists $map->{101}, 'tw_holidays does not expose the integer lookup key';

done_testing;
