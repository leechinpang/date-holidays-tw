use Test::More;
use utf8;

use Date::Holidays::TW qw(tw_holidays);

# Official DGPA office calendars, 2013-2027. The public lookup uses the
# record. The computation has to keep matching it for years that have
# no newer announcement.
my $pm = $INC{'Date/Holidays/TW.pm'};
my $dir = $pm =~ s{\.pm\z}{/calendar}r;

for my $year (2013 .. 2027) {
    open my $fh, '<:utf8', "$dir/$year.tsv" or die $!;
    my %want;
    while (my $line = <$fh>) {
        chomp $line;
        my ($mmdd, $name) = split /\t/, $line, 2;
        $want{$mmdd} = $name;
    }
    close $fh;
    is_deeply tw_holidays($year), \%want, "$year is answered from the official record";
    is_deeply Date::Holidays::TW::computed_year($year), \%want, "$year rules still match the record";
}

ok !Date::Holidays::TW::official_calendar(2028), '2028 has no official record yet';

done_testing;
