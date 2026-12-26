use Test::More;
use utf8;
use FindBin qw($Bin);
use File::Temp qw(tempfile);
use IPC::Open3 qw(open3);
use Symbol qw(gensym);
use Encode qw(encode);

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

my $utf8 = encode('UTF-8', "西元日期,星期,是否放假,備註\n20260103,六,2,\n20260105,一,0,補班\n");
my ($status, $stdout, $stderr) = convert($utf8);
is $status, 0, 'converter exits 0';
unlike $stderr, qr/experimental/, 'converter emits no experimental warning';
is $stdout, "0103\t星期六、星期日\n", 'writes a TSV holiday row and drops the workday';

my $big5 = encode('Big5', "西元日期,星期,是否放假,備註\n20250928,日,2,孔子誕辰紀念日\n");
($status, $stdout, $stderr) = convert($big5);
is $status, 0, 'Big5 calendar exits 0';
is $stdout, "0928\t孔子誕辰紀念日\n", 'reads a Big5 holiday name';

done_testing;
