package Date::Holidays::TW;
use v5.36;
use utf8;

our $VERSION = v0.9.0;

use Exporter 'import';
our @EXPORT_OK = qw(is_tw_holiday tw_holidays);

my %NATIONAL = (
    '0101' => '中華民國開國紀念日',
    '0228' => '和平紀念日',
    '0404' => '兒童節',
    '1010' => '國慶日',
);

my %FOLK_LUNAR = (
    '0101' => '春節',
    '0102' => '春節',
    '0103' => '春節',
    '0505' => '端午節',
    '0815' => '中秋節',
    # New Year's Eve is the day before lunar 1/1, which may be 12/29 or 12/30.
    # '????' => '清明節' (民族掃墓節)
);



# Gregorian dates of 除夕, 春節初一至初三, 端午, and 中秋.
# Rows are 1900 through 2100 and use the civil lunar calendar for UTC+8.

my @LUNAR_MMDD = (
    [qw(0130 0131 0201 0202 0601 0908)], # 1900
    [qw(0218 0219 0220 0221 0620 0927)], # 1901
    [qw(0207 0208 0209 0210 0610 0916)], # 1902
    [qw(0128 0129 0130 0131 0531 1005)], # 1903
    [qw(0215 0216 0217 0218 0618 0924)], # 1904
    [qw(0203 0204 0205 0206 0607 0913)], # 1905
    [qw(0124 0125 0126 0127 0626 1002)], # 1906
    [qw(0212 0213 0214 0215 0615 0922)], # 1907
    [qw(0201 0202 0203 0204 0603 0910)], # 1908
    [qw(0121 0122 0123 0124 0622 0928)], # 1909
    [qw(0209 0210 0211 0212 0611 0918)], # 1910
    [qw(0129 0130 0131 0201 0601 1006)], # 1911
    [qw(0217 0218 0219 0220 0619 0925)], # 1912
    [qw(0205 0206 0207 0208 0609 0915)], # 1913
    [qw(0125 0126 0127 0128 0529 1004)], # 1914
    [qw(0213 0214 0215 0216 0617 0923)], # 1915
    [qw(0202 0203 0204 0205 0605 0912)], # 1916
    [qw(0122 0123 0124 0125 0623 0930)], # 1917
    [qw(0210 0211 0212 0213 0613 0919)], # 1918
    [qw(0131 0201 0202 0203 0602 1008)], # 1919
    [qw(0219 0220 0221 0222 0620 0926)], # 1920
    [qw(0207 0208 0209 0210 0610 0916)], # 1921
    [qw(0127 0128 0129 0130 0531 1005)], # 1922
    [qw(0215 0216 0217 0218 0618 0925)], # 1923
    [qw(0204 0205 0206 0207 0606 0913)], # 1924
    [qw(0123 0124 0125 0126 0625 1002)], # 1925
    [qw(0212 0213 0214 0215 0614 0921)], # 1926
    [qw(0201 0202 0203 0204 0604 0910)], # 1927
    [qw(0122 0123 0124 0125 0622 0928)], # 1928
    [qw(0209 0210 0211 0212 0611 0917)], # 1929
    [qw(0129 0130 0131 0201 0601 1006)], # 1930
    [qw(0216 0217 0218 0219 0620 0926)], # 1931
    [qw(0205 0206 0207 0208 0608 0915)], # 1932
    [qw(0125 0126 0127 0128 0528 1004)], # 1933
    [qw(0213 0214 0215 0216 0616 0923)], # 1934
    [qw(0203 0204 0205 0206 0605 0912)], # 1935
    [qw(0123 0124 0125 0126 0623 0930)], # 1936
    [qw(0210 0211 0212 0213 0613 0919)], # 1937
    [qw(0130 0131 0201 0202 0602 1008)], # 1938
    [qw(0218 0219 0220 0221 0621 0927)], # 1939
    [qw(0207 0208 0209 0210 0610 0916)], # 1940
    [qw(0126 0127 0128 0129 0530 1005)], # 1941
    [qw(0214 0215 0216 0217 0618 0924)], # 1942
    [qw(0204 0205 0206 0207 0607 0914)], # 1943
    [qw(0124 0125 0126 0127 0625 1001)], # 1944
    [qw(0212 0213 0214 0215 0614 0920)], # 1945
    [qw(0201 0202 0203 0204 0604 0910)], # 1946
    [qw(0121 0122 0123 0124 0623 0929)], # 1947
    [qw(0209 0210 0211 0212 0611 0917)], # 1948
    [qw(0128 0129 0130 0131 0601 1006)], # 1949
    [qw(0216 0217 0218 0219 0619 0926)], # 1950
    [qw(0205 0206 0207 0208 0609 0915)], # 1951
    [qw(0126 0127 0128 0129 0528 1003)], # 1952
    [qw(0213 0214 0215 0216 0615 0922)], # 1953
    [qw(0202 0203 0204 0205 0605 0911)], # 1954
    [qw(0123 0124 0125 0126 0624 0930)], # 1955
    [qw(0211 0212 0213 0214 0613 0919)], # 1956
    [qw(0130 0131 0201 0202 0602 0908)], # 1957
    [qw(0217 0218 0219 0220 0621 0927)], # 1958
    [qw(0207 0208 0209 0210 0610 0917)], # 1959
    [qw(0127 0128 0129 0130 0529 1005)], # 1960
    [qw(0214 0215 0216 0217 0617 0924)], # 1961
    [qw(0204 0205 0206 0207 0606 0913)], # 1962
    [qw(0124 0125 0126 0127 0625 1002)], # 1963
    [qw(0212 0213 0214 0215 0614 0920)], # 1964
    [qw(0201 0202 0203 0204 0604 0910)], # 1965
    [qw(0120 0121 0122 0123 0623 0929)], # 1966
    [qw(0208 0209 0210 0211 0612 0918)], # 1967
    [qw(0129 0130 0131 0201 0531 1006)], # 1968
    [qw(0216 0217 0218 0219 0619 0926)], # 1969
    [qw(0205 0206 0207 0208 0608 0915)], # 1970
    [qw(0126 0127 0128 0129 0528 1003)], # 1971
    [qw(0214 0215 0216 0217 0615 0922)], # 1972
    [qw(0202 0203 0204 0205 0605 0911)], # 1973
    [qw(0122 0123 0124 0125 0624 0930)], # 1974
    [qw(0210 0211 0212 0213 0614 0920)], # 1975
    [qw(0130 0131 0201 0202 0602 0908)], # 1976
    [qw(0217 0218 0219 0220 0621 0927)], # 1977
    [qw(0206 0207 0208 0209 0610 0917)], # 1978
    [qw(0127 0128 0129 0130 0530 1005)], # 1979
    [qw(0215 0216 0217 0218 0617 0923)], # 1980
    [qw(0204 0205 0206 0207 0606 0912)], # 1981
    [qw(0124 0125 0126 0127 0625 1001)], # 1982
    [qw(0212 0213 0214 0215 0615 0921)], # 1983
    [qw(0201 0202 0203 0204 0604 0910)], # 1984
    [qw(0219 0220 0221 0222 0622 0929)], # 1985
    [qw(0208 0209 0210 0211 0611 0918)], # 1986
    [qw(0128 0129 0130 0131 0531 1007)], # 1987
    [qw(0216 0217 0218 0219 0618 0925)], # 1988
    [qw(0205 0206 0207 0208 0608 0914)], # 1989
    [qw(0126 0127 0128 0129 0528 1003)], # 1990
    [qw(0214 0215 0216 0217 0616 0922)], # 1991
    [qw(0203 0204 0205 0206 0605 0911)], # 1992
    [qw(0122 0123 0124 0125 0624 0930)], # 1993
    [qw(0209 0210 0211 0212 0613 0920)], # 1994
    [qw(0130 0131 0201 0202 0602 0909)], # 1995
    [qw(0218 0219 0220 0221 0620 0927)], # 1996
    [qw(0206 0207 0208 0209 0609 0916)], # 1997
    [qw(0127 0128 0129 0130 0530 1005)], # 1998
    [qw(0215 0216 0217 0218 0618 0924)], # 1999
    [qw(0204 0205 0206 0207 0606 0912)], # 2000
    [qw(0123 0124 0125 0126 0625 1001)], # 2001
    [qw(0211 0212 0213 0214 0615 0921)], # 2002
    [qw(0131 0201 0202 0203 0604 0911)], # 2003
    [qw(0121 0122 0123 0124 0622 0928)], # 2004
    [qw(0208 0209 0210 0211 0611 0918)], # 2005
    [qw(0128 0129 0130 0131 0531 1006)], # 2006
    [qw(0217 0218 0219 0220 0619 0925)], # 2007
    [qw(0206 0207 0208 0209 0608 0914)], # 2008
    [qw(0125 0126 0127 0128 0528 1003)], # 2009
    [qw(0213 0214 0215 0216 0616 0922)], # 2010
    [qw(0202 0203 0204 0205 0606 0912)], # 2011
    [qw(0122 0123 0124 0125 0623 0930)], # 2012
    [qw(0209 0210 0211 0212 0612 0919)], # 2013
    [qw(0130 0131 0201 0202 0602 0908)], # 2014
    [qw(0218 0219 0220 0221 0620 0927)], # 2015
    [qw(0207 0208 0209 0210 0609 0915)], # 2016
    [qw(0127 0128 0129 0130 0530 1004)], # 2017
    [qw(0215 0216 0217 0218 0618 0924)], # 2018
    [qw(0204 0205 0206 0207 0607 0913)], # 2019
    [qw(0124 0125 0126 0127 0625 1001)], # 2020
    [qw(0211 0212 0213 0214 0614 0921)], # 2021
    [qw(0131 0201 0202 0203 0603 0910)], # 2022
    [qw(0121 0122 0123 0124 0622 0929)], # 2023
    [qw(0209 0210 0211 0212 0610 0917)], # 2024
    [qw(0128 0129 0130 0131 0531 1006)], # 2025
    [qw(0216 0217 0218 0219 0619 0925)], # 2026
    [qw(0205 0206 0207 0208 0609 0915)], # 2027
    [qw(0125 0126 0127 0128 0528 1003)], # 2028
    [qw(0212 0213 0214 0215 0616 0922)], # 2029
    [qw(0202 0203 0204 0205 0605 0912)], # 2030
    [qw(0122 0123 0124 0125 0624 1001)], # 2031
    [qw(0210 0211 0212 0213 0612 0919)], # 2032
    [qw(0130 0131 0201 0202 0601 0908)], # 2033
    [qw(0218 0219 0220 0221 0620 0927)], # 2034
    [qw(0207 0208 0209 0210 0610 0916)], # 2035
    [qw(0127 0128 0129 0130 0530 1004)], # 2036
    [qw(0214 0215 0216 0217 0618 0924)], # 2037
    [qw(0203 0204 0205 0206 0607 0913)], # 2038
    [qw(0123 0124 0125 0126 0527 1002)], # 2039
    [qw(0211 0212 0213 0214 0614 0920)], # 2040
    [qw(0131 0201 0202 0203 0603 0910)], # 2041
    [qw(0121 0122 0123 0124 0622 0928)], # 2042
    [qw(0209 0210 0211 0212 0611 0917)], # 2043
    [qw(0129 0130 0131 0201 0531 1005)], # 2044
    [qw(0216 0217 0218 0219 0619 0925)], # 2045
    [qw(0205 0206 0207 0208 0608 0915)], # 2046
    [qw(0125 0126 0127 0128 0529 1004)], # 2047
    [qw(0213 0214 0215 0216 0615 0922)], # 2048
    [qw(0201 0202 0203 0204 0604 0911)], # 2049
    [qw(0122 0123 0124 0125 0623 0930)], # 2050
    [qw(0210 0211 0212 0213 0613 0919)], # 2051
    [qw(0131 0201 0202 0203 0601 0907)], # 2052
    [qw(0218 0219 0220 0221 0620 0926)], # 2053
    [qw(0207 0208 0209 0210 0610 0916)], # 2054
    [qw(0127 0128 0129 0130 0530 1005)], # 2055
    [qw(0214 0215 0216 0217 0617 0924)], # 2056
    [qw(0203 0204 0205 0206 0606 0913)], # 2057
    [qw(0123 0124 0125 0126 0625 1002)], # 2058
    [qw(0211 0212 0213 0214 0614 0921)], # 2059
    [qw(0201 0202 0203 0204 0603 0909)], # 2060
    [qw(0120 0121 0122 0123 0622 0928)], # 2061
    [qw(0208 0209 0210 0211 0611 0917)], # 2062
    [qw(0128 0129 0130 0131 0601 1006)], # 2063
    [qw(0216 0217 0218 0219 0619 0925)], # 2064
    [qw(0204 0205 0206 0207 0608 0915)], # 2065
    [qw(0125 0126 0127 0128 0528 1003)], # 2066
    [qw(0213 0214 0215 0216 0616 0923)], # 2067
    [qw(0202 0203 0204 0205 0604 0911)], # 2068
    [qw(0122 0123 0124 0125 0623 0929)], # 2069
    [qw(0210 0211 0212 0213 0613 0919)], # 2070
    [qw(0130 0131 0201 0202 0602 0908)], # 2071
    [qw(0218 0219 0220 0221 0620 0926)], # 2072
    [qw(0206 0207 0208 0209 0610 0916)], # 2073
    [qw(0126 0127 0128 0129 0530 1005)], # 2074
    [qw(0214 0215 0216 0217 0617 0924)], # 2075
    [qw(0204 0205 0206 0207 0606 0912)], # 2076
    [qw(0123 0124 0125 0126 0624 1001)], # 2077
    [qw(0211 0212 0213 0214 0614 0920)], # 2078
    [qw(0201 0202 0203 0204 0604 0910)], # 2079
    [qw(0121 0122 0123 0124 0622 0928)], # 2080
    [qw(0208 0209 0210 0211 0611 0917)], # 2081
    [qw(0128 0129 0130 0131 0601 1006)], # 2082
    [qw(0216 0217 0218 0219 0619 0926)], # 2083
    [qw(0205 0206 0207 0208 0607 0914)], # 2084
    [qw(0125 0126 0127 0128 0527 1003)], # 2085
    [qw(0213 0214 0215 0216 0615 0922)], # 2086
    [qw(0202 0203 0204 0205 0605 0911)], # 2087
    [qw(0123 0124 0125 0126 0623 0929)], # 2088
    [qw(0209 0210 0211 0212 0613 0918)], # 2089
    [qw(0129 0130 0131 0201 0602 0908)], # 2090
    [qw(0217 0218 0219 0220 0621 0927)], # 2091
    [qw(0206 0207 0208 0209 0609 0916)], # 2092
    [qw(0126 0127 0128 0129 0529 1005)], # 2093
    [qw(0214 0215 0216 0217 0617 0924)], # 2094
    [qw(0204 0205 0206 0207 0606 0913)], # 2095
    [qw(0124 0125 0126 0127 0624 0930)], # 2096
    [qw(0211 0212 0213 0214 0614 0920)], # 2097
    [qw(0131 0201 0202 0203 0604 0909)], # 2098
    [qw(0120 0121 0122 0123 0623 0929)], # 2099
    [qw(0208 0209 0210 0211 0612 0918)], # 2100
);

sub leap_year ($year) {
    return $year % 4 == 0 && ($year % 100 != 0 || $year % 400 == 0);
}

sub month_days ($year, $month) {
    state @days = (31, 31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31);
    return if $month < 0 || $month > 12;
    return 29 if $month == 2 && leap_year($year);
    return $days[$month];
}

sub weekday ($year, $month, $day) {
    state @shift = (0, 3, 2, 5, 0, 3, 5, 1, 4, 6, 2, 4);
    $year -= 1 if $month < 3;
    return ($year + int($year / 4) - int($year / 100) + int($year / 400)
        + $shift[$month - 1] + $day) % 7;
}

# Internal date key: integer YYYYMMDD, for example 20280615.
sub ymd ($year, $month, $day) { return $year * 10000 + $month * 100 + $day }
sub parts ($key) {
    my $day = $key % 100;
    my $month = int($key / 100) % 100;
    my $year = int($key / 10000);
    return ($year, $month, $day);
}

sub add_days ($year, $month, $day, $n) {
    my $dir = $n >= 0 ? 1 : -1;
    for (1 .. abs $n) {
        $day += $dir;
        if ($day > month_days($year, $month)) {
            $day = 1;
            $month++;
            if ($month > 12) { $month = 1; $year++ }
        }
        elsif ($day < 1) {
            $month--;
            if ($month < 1) { $month = 12; $year-- }
            $day = month_days($year, $month);
        }
    }
    return ($year, $month, $day);
}

sub shift_key ($key, $n) { return ymd(add_days(parts($key), $n)) }
sub weekend_on ($year, $month, $day) {
    my $w = weekday($year, $month, $day);
    return $w == 0 || $w == 6;
}
sub weekend_key ($key) { return weekend_on(parts($key)) }

sub qingming_day ($year) {
    return 0 if $year < 1901 || $year > 2100;
    my $Y = $year % 100;
    # A century year is year 0 here, so it takes the constant of the
    # century it opens: 2000 goes with 4.81. 2100 opens the next one,
    # 4.81 + 100 * 0.2422 - 24 = 5.03; 2004-2096 hold 24 leap days.
    my $C = $year < 2000 ? 5.59 : $year < 2100 ? 4.81 : 5.03;
    return int($Y * 0.2422 + $C) - int($Y / 4);
}

sub lunar_dates ($year) {
    return () if $year < 1900 || $year > 2100;
    my $row = $LUNAR_MMDD[$year - 1900] or return ();
    my @names = ('農曆除夕', $FOLK_LUNAR{'0101'}, $FOLK_LUNAR{'0102'}, $FOLK_LUNAR{'0103'}, $FOLK_LUNAR{'0505'}, $FOLK_LUNAR{'0815'});
    return map {
        [ substr($row->[$_], 0, 2) + 0, substr($row->[$_], 2, 2) + 0, $names[$_] ]
    } 0 .. $#$row;
}

sub founder_name ($year) {
    return '開國紀念日' if $year >= 2023;
    return $NATIONAL{'0101'};
}

sub tomb_name ($year, $same) {
    return '清明節、兒童節' if $same && $year == 2013;
    return '兒童節、民族掃墓節（清明節）' if $same && ($year == 2016 || $year == 2017);
    return '兒童節及清明節' if $same && $year >= 2026;
    return '兒童節及民族掃墓節' if $same;
    return '清明節' if $year >= 2026;
    return '民族掃墓節' if $year == 2014 || $year == 2022 || $year == 2023 || $year < 2015;
    return '民族掃墓節（清明節）';
}

sub bridge_name ($year) {
    return '調整放假日' if $year <= 2021;
    return '調整放假';
}

sub new ($class, @) { return bless {}, $class }

sub holidays ($self, $year) { return tw_holidays($year) }

sub is_holiday ($self, $year, $month, $day) {
    return is_tw_holiday($year, $month, $day);
}

# Integer MMDD map for the year most recently looked up.
my ($lookup_year, $lookup_map);

sub lookup_map ($year) {
    my $key = int $year;
    return $lookup_map if defined $lookup_year && $lookup_year == $key;
    my $src = year_holidays($key);
    my %int;
    $int{$_ + 0} = $src->{$_} for keys %{$src};
    $lookup_year = $key;
    $lookup_map = \%int;
    return $lookup_map;
}

sub is_tw_holiday ($year, $month, $day) {
    # Days 1-28 exist in every month, so the common lookup skips real_date.
    if ($month >= 1 && $month <= 12 && $day >= 1 && $day <= 28) {
        return lookup_map($year)->{ $month * 100 + $day };
    }
    return holiday_on($year, $month, $day);
}

sub tw_holidays ($year) {
    my $key = int $year;
    return { %{ year_holidays($key) } };
}

# Published DGPA office calendars. A year that has one is answered from
# that record. Other years are computed.
# https://www.dgpa.gov.tw/informationlist?uid=30
#
# Each calendar is a Perl file that gives its rows as one string: MMDD,
# a tab, and the name on each line. It is a .pm file because the build
# installs only .pm and .pod files from lib/, and it is found through
# @INC like the module itself. A year with no file has no record.
sub official_calendar ($year) {
    state %cache;
    my $key = int $year;
    return $cache{$key} if exists $cache{$key};
    my $file = sprintf 'Date/Holidays/TW/calendar/%04d.pm', $key;
    my ($rows, $error);
    {
        local ($@, $!);
        $rows = do $file;
        $error = $@;
    }
    die "$file: $error" if $error ne '';
    return $cache{$key} = undef if !defined $rows;
    die "$file does not give calendar rows\n" if ref $rows;
    my %holidays = split /[\t\n]/, $rows;
    return $cache{$key} = \%holidays;
}

sub year_holidays ($year) {
    state %cache;
    my $key = int $year;
    return $cache{$key} if exists $cache{$key};
    my $official = official_calendar($key);
    return $cache{$key} = $official if $official;
    return $cache{$key} = computed_year($key);
}

sub real_date ($year, $month, $day) {
    return 0 if $month < 1 || $month > 12 || $day < 1 || $day > 31;
    return 0 if $day == 31 && ($month == 4 || $month == 6 || $month == 9 || $month == 11);
    return 0 if $month == 2 && $day > (leap_year($year) ? 29 : 28);
    return 1;
}

sub holiday_on ($year, $month, $day) {
    return unless real_date($year, $month, $day);
    return lookup_map($year)->{ $month * 100 + $day };
}

sub computed_year ($year) {
    my (%name, %kind);
    my $put = sub ($y, $m, $d, $text, $knd) {
        my $key = ymd($y, $m, $d);
        $name{$key} = $text;
        $kind{$key} = $knd;
    };

    for my $yy ($year - 1 .. $year + 1) {
        # Neighbor years only need the month that can touch this year's makeup.
        my ($month_from, $month_to) = (1, 12);
        $month_from = 12 if $yy == $year - 1;
        $month_to = 1 if $yy == $year + 1;
        for my $month ($month_from .. $month_to) {
            for my $day (1 .. month_days($yy, $month)) {
                $put->($yy, $month, $day, '星期六、星期日', 'weekend')
                    if weekend_on($yy, $month, $day);
            }
        }
        $put->($yy, 1, 1, founder_name($yy), 'core');
        $put->($yy, 2, 28, $NATIONAL{'0228'}, 'core');
        $put->($yy, 10, 10, $NATIONAL{'1010'}, 'core');
        my $qm = qingming_day($yy);
        if ($qm == 4) {
            $put->($yy, 4, 4, tomb_name($yy, 1), 'core');
        }
        else {
            $put->($yy, 4, 4, $NATIONAL{'0404'}, 'core');
            $put->($yy, 4, $qm, tomb_name($yy, 0), 'core') if $qm >= 5 && $qm <= 6;
        }
        for my $row (lunar_dates($yy)) {
            my ($month, $day, $text) = @{$row};
            my $knd = ($text eq '農曆除夕' || $text eq '春節') ? 'cny' : 'core';
            $put->($yy, $month, $day, $text, $knd);
        }
        if ($yy >= 2023) {
            my @lunar = lunar_dates($yy);
            if (@lunar) {
                my ($month, $day) = $lunar[0]->@[0, 1];
                my ($py, $pm, $pd) = add_days($yy, $month, $day, -1);
                $put->($py, $pm, $pd, '小年夜', 'cny');
            }
        }
        place_observed($yy, $put);
    }

    my $blocked = sub ($key) {
        my $knd = $kind{$key} // '';
        return $knd eq 'core' || $knd eq 'cny' || $knd eq 'label'
            || $knd eq 'bujia' || $knd eq 'bridge' || $knd eq 'silent';
    };
    my $working = sub ($key) { !weekend_key($key) && !$blocked->($key) };

    for my $key (sort keys %kind) {
        next unless ($kind{$key} // '') =~ /^(?:core|cny|silent)$/;
        my $w = weekday(parts($key));
        next unless $w == 0 || $w == 6;
        my $dir = $kind{$key} eq 'cny' ? 1 : ($w == 6 ? -1 : 1);
        my $dest = shift_key($key, $dir);
        if ($kind{$key} eq 'cny') {
            $dest = shift_key($dest, $dir)
                while (weekend_key($dest) || ($kind{$dest} // '') =~ /^(?:cny|bujia)$/);
        }
        else {
            $dest = shift_key($dest, $dir) while weekend_key($dest);
            my $other = $name{$dest} // '';
            if ($dir > 0 && $other =~ /兒童節|清明|民族掃墓/) {
                $dest = shift_key($dest, $dir) while weekend_key($dest) || $blocked->($dest);
            }
        }
        next unless $working->($dest);
        $name{$dest} = '補假';
        $kind{$dest} = 'bujia';
    }

    place_qingming_pair(\%name, \%kind, $blocked);

    for my $key (sort keys %kind) {
        my ($y) = parts($key);
        next if $y >= 2024;
        next unless ($kind{$key} // '') =~ /^(?:core|cny|bujia)$/;
        next if $y == 2013 && ($name{$key} // '') =~ /和平|國慶|開國/;
        my $w = weekday(parts($key));
        my $dest;
        if ($w == 2) { $dest = shift_key($key, -1) }
        elsif ($w == 4) { $dest = shift_key($key, 1) }
        else { next }
        next if $blocked->($dest) || weekend_key($dest);
        $name{$dest} = bridge_name($y);
        $kind{$dest} = 'bridge';
    }

    for my $yy (2020, 2021) {
        my ($month, $day) = (lunar_dates($yy))[0]->@[0, 1];
        my $prev = ymd(add_days($yy, $month, $day, -1));
        next if $blocked->($prev) || weekend_key($prev);
        $name{$prev} = '調整放假日';
        $kind{$prev} = 'bridge';
    }

    for my $key (sort keys %kind) {
        next unless ($kind{$key} // '') eq 'bridge';
        my $w = weekday(parts($key));
        next unless $w == 1 || $w == 5;
        my $monday_back = (parts($key))[0] >= 2017 ? 9 : 2;
        my $sat = shift_key($key, $w == 1 ? -$monday_back : -6);
        if ($blocked->($sat) || ($name{shift_key($sat, 1)} // '') eq '農曆除夕') {
            $sat = shift_key($key, $w == 5 ? 8 : 6);
        }
        $kind{$sat} = 'makeup';
        delete $name{$sat};
    }

    for my $yy (2024, 2025) {
        my $last = 0;
        for my $key (sort keys %kind) {
            my ($y, $month) = parts($key);
            next unless $y == $yy && $month <= 2;
            next unless ($kind{$key} // '') =~ /^(?:cny|bujia)$/;
            $last = $key if !$last || $key > $last;
        }
        next if !$last;
        my $sat = $last;
        do { $sat = shift_key($sat, 1) } until weekday(parts($sat)) == 6;
        $kind{$sat} = 'makeup';
        delete $name{$sat};
    }

    apply_makeup_moves(\%name, \%kind);

    my %slice;
    for my $month (1 .. 12) {
        for my $day (1 .. month_days($year, $month)) {
            my $key = ymd($year, $month, $day);
            my $text = $name{$key};
            next unless defined $text;
            if ($text eq '星期六、星期日' && weekday($year, $month, $day) == 0) {
                my ($sy, $sm, $sd) = add_days($year, $month, $day, -1);
                my $sat = ymd($sy, $sm, $sd);
                $text = '星期日'
                    if $year == 2013 && (!defined $name{$sat} || ($kind{$sat} // '') eq 'makeup');
            }
            $slice{sprintf '%02d%02d', $month, $day} = $text;
        }
    }
    return \%slice;
}

sub place_observed ($year, $put) {
    my $as = sub ($month, $day, $text, $knd) { $put->($year, $month, $day, $text, $knd) };
    $as->(5, 1, '勞動節', 'core') if $year >= 2026;
    $as->(9, 28, '教師節', 'label') if $year == 2013 || $year == 2014;
    $as->(9, 28, '孔子誕辰紀念日', 'core') if $year == 2025;
    $as->(9, 28, '孔子誕辰紀念日/教師節', 'core') if $year >= 2026;
    $as->(12, 25, '行憲紀念日', 'core') if $year >= 2025;
    $as->(10, 25, '臺灣光復節', 'label') if $year == 2014;
    $as->(10, 25, '臺灣光復暨金門古寧頭大捷紀念日', 'core') if $year >= 2025;
    $as->(3, 8, '婦女節', 'label') if $year == 2014;
    $as->(3, 29, '青年節', 'label') if $year == 2014;
}

sub place_qingming_pair ($name, $kind, $blocked) {
    for my $yy (1901 .. 2100) {
        next unless qingming_day($yy) == 4;
        my $key = ymd($yy, 4, 4);
        next unless exists $kind->{$key};
        my $w = weekday(parts($key));
        my $nearest = ($yy >= 2016 && $yy <= 2020) ? '放假之紀念日及節日'
            : ($yy <= 2013 ? '調整放假日' : '補假');
        my $mark = sub ($dest, $text) {
            return if weekend_key($dest) && ($kind->{$dest} // '') eq 'weekend' && $text ne '放假之紀念日及節日';
            return if $blocked->($dest) && $text ne '放假之紀念日及節日';
            $name->{$dest} = $text;
            $kind->{$dest} = $text eq '放假之紀念日及節日' ? 'bridge' : 'bujia';
        };
        if ($w == 4) {
            $mark->(shift_key($key, 1), $yy == 2013 ? '調整放假日' : '補假');
        }
        elsif ($w == 6) {
            my $fri = shift_key($key, -1);
            $fri = shift_key($fri, -1) while weekend_key($fri);
            $mark->($fri, $nearest);
            $mark->(shift_key($fri, -1), '補假');
        }
        elsif ($w == 0) {
            $mark->(shift_key($key, 1), '補假');
            my $prev = shift_key($key, -1);
            $prev = shift_key($prev, -1) while weekend_key($prev);
            $mark->($prev, '補假');
        }
        elsif ($w == 1) {
            $mark->(shift_key($key, -1), $nearest);
            $mark->(shift_key($key, 1), '補假');
        }
        else {
            my $prev = shift_key($key, -1);
            $prev = shift_key($prev, -1) while weekend_key($prev);
            $mark->($prev, $nearest);
        }
    }
}

sub apply_makeup_moves ($name, $kind) {
    my %move = (
        20160220 => 20160130,
        20170325 => '',
        20170520 => 20170603,
        20190202 => 20190119,
        20200328 => 20200215,
        20220129 => 20220122,
        20230930 => 20230923,
        20250201 => 20250208,
    );
    for my $from (sort keys %move) {
        next unless ($kind->{$from} // '') eq 'makeup';
        delete $kind->{$from};
        $name->{$from} = '星期六、星期日';
        my $to = $move{$from};
        next if $to eq '';
        $kind->{$to} = 'makeup';
        delete $name->{$to};
    }
    for my $extra (20210220, 20230107) {
        $kind->{$extra} = 'makeup';
        delete $name->{$extra};
    }
}

1;


__END__

=head1 NAME

Date::Holidays::TW - Determine whether it is Taiwan Holidays or not.

=head1 SYNOPSIS

This module can be used by itself:

    use Date::Holidays::TW qw(is_tw_holiday);
    if ( is_tw_holiday(2020, 6, 25) ) {
        ...
    }

Or via C<Date::Holidays>

    my $dh = Date::Holidays->new( countrycode => 'TW' );
    if ($dh->is_holiday( 2020, 6, 25 )) {
        ...
    }

=head1 DESCRIPTION

This module provides functions to look into Taiwan holiday calendars
for known holidays. It could be used by itself, or under via
L<Date::Holidays> module.

Holidays are computed. A weekend is a holiday. A memorial day or lunar
festival that falls on Saturday is made up on the previous working day,
and one that falls on Sunday is made up on the next working day. Lunar
New Year's Eve and the Spring Festival are always made up on the
following working day. In 2013-2023 a core holiday on Tuesday or
Thursday also closes the adjacent Monday or Friday, and a Saturday is
then a working day. From the 2026 calendar onward that bridge day is
no longer added. Lunar New Year's Eve, the Spring Festival, the Dragon
Boat Festival, and the Mid-Autumn Festival use the civil dates in
C<@LUNAR_MMDD>. Qingming uses the standard April 4-6 formula.

When a year has a published DGPA office calendar, that record is the
answer. The computation above is the fallback for every other year.
The records for 2013-2027 are shipped under
F<lib/Date/Holidays/TW/calendar> and come from
L<https://www.dgpa.gov.tw/informationlist?uid=30>.
Labor Day and Armed Forces Day are office holidays only in the years
those calendars list them. F<t/official.t> checks that the computation
still matches those records.
A few makeup Saturdays were published on a different week from the
ordinary rule; those moves are listed in C<apply_makeup_moves>.

The next year's calendar is announced at the end of June. Outside
1900-2100 the lunar table has no row, so 除夕, 春節, 端午, and 中秋
are omitted. Qingming is placed only for 1901-2100. Weekends and the
fixed national days are still returned.

Labor Day is an office holiday from 2026, when the DGPA calendars
start listing it. A computed year before 2026 leaves a weekday
May 1 as a workday.

The module is pure Perl. It needs Perl 5.36 or later and uses only
core modules, on macOS and Linux.

=head1 EXPORTABLE FUNCTIONS

=head2 is_tw_holiday

Usage:

    my $holiday_name = is_tw_holiday( $year, $month, $day );

This subroutine returns the name of the holiday for the given day
if it is a holiday. Otherwise it returns undef.

=head2 tw_holidays

Usage:

    my $holidays = tw_holidays( $year );

This retrieve all Taiwan holidays of given year as a HashRef.
With keys being Month + Day as 4-digit string and values being
the name of the corresponding holiday. The returned hash is a copy.
A workday key is absent, and reading it returns undef.

=head1 METHODS

=head2 is_holiday

Usage:

    $o = Date::Holidays::TW->new();
    $res = $o->is_holiday( $year, $month, $day );

This does the same thing as function C<is_tw_holiday>.

=head2 holidays

Usage:

    $o = Date::Holidays::TW->new();
    $res = $o->holidays( $year );

This does the same thing as function C<tw_holidays>.

=head1 SEE ALSO

L<Date::Holidays>, L<https://www.dgpa.gov.tw/informationlist?uid=30>, L<https://data.gov.tw/dataset/14718>

=head1 AUTHOR

Kang-min Liu C<< <gugod@gugod.org> >>

Wei-Hon Chen

=head1 LICENSE

The MIT License

=head1 DISCLAIMER OF WARRANTY

BECAUSE THIS SOFTWARE IS LICENSED FREE OF CHARGE, THERE IS NO WARRANTY
FOR THE SOFTWARE, TO THE EXTENT PERMITTED BY APPLICABLE LAW. EXCEPT WHEN
OTHERWISE STATED IN WRITING THE COPYRIGHT HOLDERS AND/OR OTHER PARTIES
PROVIDE THE SOFTWARE "AS IS" WITHOUT WARRANTY OF ANY KIND, EITHER
EXPRESSED OR IMPLIED, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE. THE
ENTIRE RISK AS TO THE QUALITY AND PERFORMANCE OF THE SOFTWARE IS WITH
YOU. SHOULD THE SOFTWARE PROVE DEFECTIVE, YOU ASSUME THE COST OF ALL
NECESSARY SERVICING, REPAIR, OR CORRECTION.

IN NO EVENT UNLESS REQUIRED BY APPLICABLE LAW OR AGREED TO IN WRITING
WILL ANY COPYRIGHT HOLDER, OR ANY OTHER PARTY WHO MAY MODIFY AND/OR
REDISTRIBUTE THE SOFTWARE AS PERMITTED BY THE ABOVE LICENCE, BE
LIABLE TO YOU FOR DAMAGES, INCLUDING ANY GENERAL, SPECIAL, INCIDENTAL,
OR CONSEQUENTIAL DAMAGES ARISING OUT OF THE USE OR INABILITY TO USE
THE SOFTWARE (INCLUDING BUT NOT LIMITED TO LOSS OF DATA OR DATA BEING
RENDERED INACCURATE OR LOSSES SUSTAINED BY YOU OR THIRD PARTIES OR A
FAILURE OF THE SOFTWARE TO OPERATE WITH ANY OTHER SOFTWARE), EVEN IF
SUCH HOLDER OR OTHER PARTY HAS BEEN ADVISED OF THE POSSIBILITY OF
SUCH DAMAGES.

=cut
