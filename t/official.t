use Test::More;
use utf8;

use Date::Holidays::TW qw(tw_holidays);

# Official DGPA office calendars, 2013-2027. The public lookup uses the
# record. The computation has to keep matching it for years that have
# no newer announcement.
#
# The record is asked for through official_calendar, which finds it in
# @INC. This test used to open the calendar file beside the module, and
# died under `./Build test`, where the build had left the calendars out
# of blib. A year whose record is not found fails here.
for my $year (2013 .. 2027) {
    my $want = Date::Holidays::TW::official_calendar($year);
    is ref $want, 'HASH', "$year has an official record" or next;
    cmp_ok scalar(keys %{$want}), '>', 100, "$year record holds more than 100 days off";
    is_deeply tw_holidays($year), $want, "$year is answered from the official record";
    is_deeply Date::Holidays::TW::computed_year($year), $want, "$year rules still match the record";
}

ok !Date::Holidays::TW::official_calendar(2028), '2028 has no official record yet';

done_testing;
