use Test::More;
use Test2::Plugin::NoWarnings;
use FindBin qw($Bin);
use File::Find qw(find);
use Date::Holidays::TW;

# The office calendars were TSV files under lib/. Module::Build::Tiny
# copies only .pm and .pod files from lib/ into blib, so a built or
# installed module had no calendars. official_calendar found no file,
# every year was computed, and `./Build test` failed in t/official.t
# and t/lookup-cache.t. A calendar is now a Perl file, which the build
# copies, and the module finds it through @INC.

my $root = "$Bin/..";
open my $fh, '<', "$root/MANIFEST" or die "MANIFEST: $!";
chomp(my @manifest = <$fh>);
close $fh;

my @shipped = grep { m{\Alib/} } @manifest;
ok scalar(@shipped), 'MANIFEST lists files under lib/';
is_deeply [ grep { !/\.(?:pm|pod)\z/ } @shipped ], [],
    'every file shipped under lib/ is one the build copies';

# A calendar that is in the tree and not in MANIFEST is not in the
# distribution either.
my %listed = map { $_ => 1 } @manifest;
my @modules;
find(
    {   no_chdir => 1,
        wanted   => sub { push @modules, $_ =~ s{\A\Q$root\E/}{}r if /\.(?:pm|pod)\z/ },
    },
    "$root/lib"
);
is_deeply [ grep { !$listed{$_} } sort @modules ], [],
    'every module and calendar under lib/ is in MANIFEST';

my @calendars = grep { m{\Alib/Date/Holidays/TW/calendar/} } @shipped;
ok scalar(@calendars), 'MANIFEST lists the office calendars';
for my $path (@calendars) {
    my ($year) = $path =~ m{/(\d{4})\.pm\z};
    ok defined $year, "$path is named for its year" or next;
    my $record = Date::Holidays::TW::official_calendar($year);
    is ref $record, 'HASH', "$year calendar is found through \@INC" or next;

    # The rows are split on tabs and newlines in one pass. A row with a
    # missing or an extra tab would shift every pair after it.
    is_deeply [ grep { !/\A(?:0[1-9]|1[0-2])(?:0[1-9]|[12][0-9]|3[01])\z/ } sort keys %{$record} ], [],
        "$year calendar has only MMDD keys";
    is_deeply [ grep { !defined $record->{$_} || $record->{$_} !~ /\S/ } sort keys %{$record} ], [],
        "$year calendar names every day";
}

done_testing;
