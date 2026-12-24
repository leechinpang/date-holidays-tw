#!/usr/bin/env perl

=head1 CSV

The CSV can be downloaded from:

     https://data.gov.tw/dataset/14718

Download the file named like: 116年中華民國政府行政機關辦公日曆表

The text in that CSV file is already encoded as UTF-8 and can be directly fed to this program:

    perl ./dev-bin/convert-from-csv.pl ~/Downloads/116年中華民國政府行政機關辦公日曆表.csv

=cut

use v5.36;
use utf8;

use Text::CSV;

my %CAL;

my $csv = Text::CSV->new ({ binary => 1 });

open my $fh, '<:utf8', $ARGV[0] or die $!;

$_ = <$fh>; # throw away the header line with BOM.

while ( my $row = $csv->getline($fh) ) {
    # 西元日期,星期,是否放假,備註
    my ($date, $weekday, $is_holiday, $description) = @$row;
    my ($year, $month, $day) = $date =~ m{^(....)(..)(..)$};

    # Official files use 0 for a workday and 2 for a holiday.
    next unless defined $is_holiday && $is_holiday eq '2';

    my $mmdd = sprintf '%02d%02d', $month, $day;
    $description //= '';
    $description =~ s/^\s+|\s+$//g;

    if ($description eq '') {
        if ($weekday eq '六' || $weekday eq '日' || $weekday eq '星期六' || $weekday eq '星期日') {
            $description = '星期六、星期日';
        }
        else {
            $description = '放假';
        }
    }

    $description =~ s/\\/\\\\/g;
    $description =~ s/"/\\"/g;
    $CAL{$year}{$mmdd} = $description;
}
close($fh);

# Hand-written dumper.
binmode STDOUT, ":utf8";
say 'my %CAL = (';
for my $year (sort keys %CAL) {
    say "    $year => {";
    for my $mmdd (sort keys %{$CAL{$year}}) {
        say "        \"$mmdd\" => \"$CAL{$year}{$mmdd}\",";
    }
    say "    },";
}
say ');';
