use Test::More;
use Test2::Plugin::NoWarnings;
use utf8;
use Date::Holidays::TW;

# computed_year used to key its working tables with YYYY-MM-DD strings,
# then parse those strings back to year, month, and day. The public
# result stays an MMDD hash. The internal key is the integer YYYYMMDD.

is Date::Holidays::TW::ymd(2028, 6, 15), 20280615,
    'ymd returns the integer YYYYMMDD';
is Date::Holidays::TW::ymd(2028, 1, 5), 20280105,
    'ymd keeps a one-digit month and day in the integer';
is_deeply [ Date::Holidays::TW::parts(20280615) ], [ 2028, 6, 15 ],
    'parts splits an integer YYYYMMDD';
is Date::Holidays::TW::shift_key(20280228, 1), 20280229,
    'shift_key crosses into a leap day';
is Date::Holidays::TW::shift_key(20281231, 1), 20290101,
    'shift_key crosses a year boundary';
ok Date::Holidays::TW::weekend_key(20280101),
    '2028-01-01 is a Saturday';
ok !Date::Holidays::TW::weekend_key(20280103),
    '2028-01-03 is a Monday';

my $map = Date::Holidays::TW::computed_year(2028);
ok exists $map->{'0101'}, 'computed_year still returns MMDD keys';
is $map->{'0101'}, '開國紀念日';
ok !exists $map->{20280101}, 'computed_year does not expose the internal integer key';

done_testing;
