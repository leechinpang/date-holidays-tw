use Test::More;
use Test2::Plugin::NoWarnings;
use utf8;
use Date::Holidays::TW qw(is_tw_holiday);

# A future year has no official calendar. The first map and the first
# day-by-day scan both wait on computed_year. These answers include the
# year boundary: 2027-12-31 is a makeup day, and 2028-01-02 is a Sunday.

ok !Date::Holidays::TW::official_calendar(2028), '2028 has no official calendar';
is is_tw_holiday(2028, 1, 1), '開國紀念日';
is is_tw_holiday(2028, 1, 2), '星期六、星期日';
is is_tw_holiday(2027, 12, 31), '補假', '2027 year-end makeup stays visible';
is is_tw_holiday(2029, 1, 1), '開國紀念日';
is is_tw_holiday(2013, 1, 1), '中華民國開國紀念日';

my $map = Date::Holidays::TW::computed_year(2028);
is $map->{'0101'}, '開國紀念日';
is $map->{'0102'}, '星期六、星期日';
is scalar(keys %{$map}), 121, '2028 computed map still has 121 holidays';

done_testing;
