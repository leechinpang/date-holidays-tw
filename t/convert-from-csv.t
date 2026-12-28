use Test::More;
use utf8;
use FindBin qw($Bin);
use File::Temp qw(tempfile tempdir);
use File::Path qw(make_path);
use IPC::Open3 qw(open3);
use Symbol qw(gensym);
use Encode qw(encode);
use Date::Holidays::TW;

sub convert {
    my ($bytes) = @_;
    my ($fh, $path) = tempfile('tw-cal-XXXX', SUFFIX => '.csv', UNLINK => 1, TMPDIR => 1);
    binmode $fh;
    print {$fh} $bytes;
    close $fh;

    my $script = "$Bin/../dev-bin/convert-from-csv.pl";
    my $err = gensym;
    my $pid = open3(my $in, my $out, $err, $^X, $script, $path);
    close $in;
    binmode $out, ':utf8';
    binmode $err, ':utf8';
    my $stdout = do { local $/; <$out> };
    my $stderr = do { local $/; <$err> };
    waitpid $pid, 0;
    return ($?, $stdout, $stderr);
}

# The converter writes a calendar as a Perl file, because the build
# installs .pm files and did not install the TSV it used to write. What
# it writes has to be what the module reads, so each case saves the
# output as the calendar of a year that ships none and asks the module's
# own loader for it.
my $inc = tempdir('tw-cal-XXXX', CLEANUP => 1, TMPDIR => 1);
make_path("$inc/Date/Holidays/TW/calendar");
unshift @INC, $inc;

sub record {
    my ($year, $source) = @_;
    open my $fh, '>:utf8', "$inc/Date/Holidays/TW/calendar/$year.pm" or die $!;
    print {$fh} $source;
    close $fh;
    return Date::Holidays::TW::official_calendar($year);
}

my $utf8 = encode('UTF-8', "西元日期,星期,是否放假,備註\n20260103,六,2,\n20260105,一,0,補班\n");
my ($status, $stdout, $stderr) = convert($utf8);
is $status, 0, 'converter exits 0';
unlike $stderr, qr/experimental/, 'converter emits no experimental warning';
is_deeply record(1801, $stdout), { '0103' => '星期六、星期日' },
    'writes a holiday row and drops the workday';

my $big5 = encode('Big5', "西元日期,星期,是否放假,備註\n20250928,日,2,孔子誕辰紀念日\n");
($status, $stdout, $stderr) = convert($big5);
is $status, 0, 'Big5 calendar exits 0';
is_deeply record(1802, $stdout), { '0928' => '孔子誕辰紀念日' }, 'reads a Big5 holiday name';

# The rows sit in a quoted heredoc. A quote or a backslash in a name
# must come back as it went in.
my $quoted = encode('UTF-8', "西元日期,星期,是否放假,備註\n20260102,五,2,a 'b' \\ c\n20260103,六,2,\n");
($status, $stdout, $stderr) = convert($quoted);
is $status, 0, 'calendar with a quote in a name exits 0';
is_deeply record(1803, $stdout), { '0102' => "a 'b' \\ c", '0103' => '星期六、星期日' },
    'keeps a quote and a backslash in a holiday name';

# The module splits the rows on tabs and newlines. A tab inside a name
# would pair every later day with the wrong name, so the converter
# refuses it.
my $tabbed = encode('UTF-8', "西元日期,星期,是否放假,備註\n20260102,五,2,補\t假\n");
($status, $stdout, $stderr) = convert($tabbed);
isnt $status, 0, 'a tab in a holiday name is refused';
like $stderr, qr/20260102: the holiday name holds a tab/, 'and the message names the day';
is $stdout, '', 'and no calendar is written';

done_testing;
