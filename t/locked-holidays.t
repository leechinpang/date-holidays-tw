use Test::More;
use Test2::Plugin::NoWarnings;
use utf8;
use Date::Holidays::TW qw(is_tw_holiday tw_holidays);

# A locked hash dies when a caller reads a missing workday key.
# tw_holidays returns a copy, so that read is undef and a caller
# edit cannot change the cached year.

for my $year (2026, 2028) {
    my $map = tw_holidays($year);
    my $workday = eval { $map->{'0615'} };
    ok !$@, "$year reading a workday key does not die";
    ok !defined $workday, "$year workday key is undef";
    ok !exists $map->{'0615'}, "$year workday key is absent";

    $map->{'0101'} = 'MUTATED';
    is $map->{'0101'}, 'MUTATED', "$year caller can edit the returned copy";
    is tw_holidays($year)->{'0101'}, '開國紀念日',
        "$year cache stays unchanged after a caller edit";
    is is_tw_holiday($year, 1, 1), '開國紀念日',
        "$year lookup stays unchanged after a caller edit";

    my $again = tw_holidays($year);
    isnt "$map", "$again", "$year each call returns a separate copy";
}

done_testing;
