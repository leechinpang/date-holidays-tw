use Test2::V0;
use utf8;
use FindBin qw($Bin);
use File::Temp qw(tempfile);
use IPC::Open3 qw(open3);
use Symbol qw(gensym);

my ($fh, $path) = tempfile('tw-cal-XXXX', SUFFIX => '.csv', UNLINK => 1, TMPDIR => 1);
binmode $fh, ':utf8';
print {$fh} "西元日期,星期,是否放假,備註\n";
print {$fh} "20260103,六,2,\n";
print {$fh} "20260105,一,0,補班\n";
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

is $?, 0, 'converter exits 0';
unlike $stderr, qr/experimental/, 'converter emits no experimental warning';
like $stdout, qr/"0103"/, 'keeps the holiday mmdd';
like $stdout, qr/星期六、星期日/, 'fills a blank weekend description';
unlike $stdout, qr/0105/, 'drops the workday row';

done_testing;
