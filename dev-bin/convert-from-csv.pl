#!/usr/bin/env perl

=head1 CSV

The CSV can be downloaded from:

     https://data.gov.tw/dataset/14718

Download the file named like: 116年中華民國政府行政機關辦公日曆表

The text in that CSV file is already encoded as UTF-8 and can be directly fed to this program:

    perl ./dev-bin/convert-from-csv.pl ~/Downloads/116年中華民國政府行政機關辦公日曆表.csv

=cut

use v5.44;
use utf8;

my %CAL;

{
    no warnings 'experimental::signature_named_parameters';

    sub csv_fields ($line) {
        my @fields;
        while (length $line) {
            if ($line =~ s/\A"((?:[^"]|"")*)"//) {
                push @fields, $1 =~ s/""/"/gr;
            }
            elsif ($line =~ s/\A([^",]*)//) {
                push @fields, $1;
            }
            else {
                last;
            }
            last unless $line =~ s/\A,//;
            push @fields, '' if $line eq '';
        }
        return \@fields;
    }

    sub holiday_description (:$weekday, :$description) {
        my $text = $description // '';
        $text =~ s/^\s+|\s+$//g;
        return $text if $text ne '';
        my $day = $weekday // '';
        return ($day eq '六' || $day eq '日' || $day eq '星期六' || $day eq '星期日')
            ? '星期六、星期日'
            : '放假';
    }

    sub holiday_entry (:$date, :$weekday, :$is_holiday, :$description) {
        return () unless defined $is_holiday && $is_holiday eq '2';
        my ($year, $month, $day) = ($date // '') =~ m{^(....)(..)(..)$} or return ();
        my $mmdd = sprintf '%02d%02d', $month, $day;
        my $name = holiday_description(weekday => $weekday, description => $description);
        $name =~ s/\\/\\\\/g;
        $name =~ s/"/\\"/g;
        return ($year, $mmdd, $name);
    }
}

sub slurp_utf8 ($path) {
    open my $fh, '<:utf8', $path or die $!;
    local $/;
    return scalar <$fh>;
}

sub data_lines ($text) {
    $text =~ s/^\x{FEFF}//;
    my @lines = split /\r\n|\n|\r/, $text, -1;
    shift @lines;
    return grep { $_ ne '' } @lines;
}

sub entries (@lines) {
    return map {
        my ($date, $weekday, $is_holiday, $description) = csv_fields($_)->@*;
        holiday_entry(
            date        => $date,
            weekday     => $weekday,
            is_holiday  => $is_holiday,
            description => $description,
        );
    } @lines;
}

sub cal_source (@triples) {
    my %cal;
    for my ($year, $mmdd, $name) (@triples) {
        $cal{$year}{$mmdd} = $name;
    }
    my @years = map {
        my $year = $_;
        my $days = $cal{$year};
        join "\n",
            "    $year => {",
            (map { qq{        "$_" => "$days->{$_}",} } sort keys %{$days}),
            '    },';
    } sort keys %cal;
    return join "\n", 'my %CAL = (', @years, ');', '';
}

die "usage: $0 calendar.csv\n" unless defined $ARGV[0];
binmode STDOUT, ':utf8';
print cal_source(entries(data_lines(slurp_utf8($ARGV[0]))));
