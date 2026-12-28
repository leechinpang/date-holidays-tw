#!/usr/bin/env perl

=head1 CSV

The CSV can be downloaded from:

     https://data.gov.tw/dataset/14718

Download the file named like: 116年中華民國政府行政機關辦公日曆表

Most of those CSV files are UTF-8. The 2025 update is Big5. This program
accepts either encoding and writes the calendar file used by the module:

    perl ./dev-bin/convert-from-csv.pl ~/Downloads/116年中華民國政府行政機關辦公日曆表.csv \
        > lib/Date/Holidays/TW/calendar/2027.pm

The calendar is a Perl file that gives the rows as one string: MMDD, a
tab, and the name on each line. It is a .pm file because the build
installs only .pm and .pod files from lib/. Add the new file to MANIFEST.

=cut

use v5.36;
use utf8;
use Encode qw(decode);

{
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

    sub holiday_description ($weekday, $description) {
        my $text = $description // '';
        $text =~ s/^\s+|\s+$//g;
        return $text if $text ne '';
        my $day = $weekday // '';
        return ($day eq '六' || $day eq '日' || $day eq '星期六' || $day eq '星期日')
            ? '星期六、星期日'
            : '放假';
    }

    sub holiday_entry ($date, $weekday, $is_holiday, $description) {
        return () unless defined $is_holiday && $is_holiday eq '2';
        my ($year, $month, $day) = ($date // '') =~ m{^(....)(..)(..)$} or return ();
        my $mmdd = sprintf '%02d%02d', $month, $day;
        my $name = holiday_description($weekday, $description);
        return ($year, $mmdd, $name);
    }
}

sub slurp_calendar ($path) {
    open my $fh, '<:raw', $path or die $!;
    local $/;
    my $bytes = <$fh>;
    close $fh;
    $bytes =~ s/^\xEF\xBB\xBF//;
    my $text = eval { decode('UTF-8', $bytes, 1) };
    return $text if defined $text;
    return decode('Big5', $bytes);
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
        holiday_entry($date, $weekday, $is_holiday, $description);
    } @lines;
}

# The module splits the rows on tabs and newlines, so a name cannot hold
# a tab. The heredoc is quoted: a quote or a backslash in a name is kept
# as it is.
sub calendar_source (@triples) {
    my %day;
    for (my $i = 0; $i < @triples; $i += 3) {
        my ($year, $mmdd, $name) = @triples[$i, $i + 1, $i + 2];
        die "$year$mmdd: the holiday name holds a tab\n" if $name =~ /\t/;
        $day{$mmdd} = $name;
    }
    return join "\n",
        'use strict;',
        'use utf8;',
        '',
        '# Days off in one DGPA office calendar: MMDD, a tab, and the name.',
        '# dev-bin/convert-from-csv.pl writes this file from the DGPA CSV.',
        q{<<'TSV';},
        (map { "$_\t$day{$_}" } sort keys %day),
        'TSV',
        '';
}

die "usage: $0 calendar.csv\n" unless defined $ARGV[0];
binmode STDOUT, ':utf8';
print calendar_source(entries(data_lines(slurp_calendar($ARGV[0]))));
