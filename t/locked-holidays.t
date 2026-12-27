use Test::More;
use Test2::Plugin::NoWarnings;
use utf8;
use Hash::Util qw(hashref_locked);
use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

# tw_holidays used to copy the cached year so a caller could edit the
# returned hash. The cached hash is now locked, and tw_holidays returns
# that same hash.

for my $year (2026, 2028) {
    my $map = tw_holidays($year);
    ok hashref_locked($map), "$year tw_holidays returns a locked hash";
    my $mutated = eval { $map->{'0101'} = 'MUTATED'; 1 };
    ok !$mutated, "$year locked hash rejects mutation";
    is tw_holidays($year)->{'0101'}, '開國紀念日',
        "$year cache stays unchanged after a rejected mutation";
    is is_tw_holiday($year, 1, 1), '開國紀念日',
        "$year lookup stays unchanged after a rejected mutation";
}

done_testing;
