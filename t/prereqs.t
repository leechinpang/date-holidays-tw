use Test::More;
use Test2::Plugin::NoWarnings;
use FindBin qw($Bin);
use File::Find qw(find);
use CPAN::Meta;
use Module::CoreList;

# Eight test files loaded Test2::Plugin::NoWarnings, which is not a core
# module, and nothing declared it: cpanfile and META listed Test::More
# alone. On a perl without the plugin those files do not compile, so
# `./Build test` failed, a CPAN client could not install the module, and
# the CI job, a bare perl:5.36 container, could not pass.
#
# Every module the code loads has to be core in the perl the module
# requires, or be declared: for lib/ as a runtime requirement, for t/ as
# a test or runtime requirement. cpanfile is what `cpanm --installdeps .`
# and mbtiny read. META.json and META.yml are what a CPAN client reads.

my $root = "$Bin/..";

sub loaded_by {
    my (@files) = @_;
    my %loaded;
    for my $file (@files) {
        open my $fh, '<', $file or die "$file: $!";
        while (my $line = <$fh>) {
            last if $line =~ /\A__(?:END|DATA)__\s*\z/;
            next unless $line =~ /\A\s*(?:use|require)\s+([A-Za-z_][\w:]*)/;
            my $module = $1;
            next if $module =~ /\Av\d/;
            next if $module =~ /\ADate::Holidays::TW\b/;
            $loaded{$module} = 1;
        }
        close $fh;
    }
    return sort keys %loaded;
}

sub files_under {
    my ($dir, $pattern) = @_;
    my @found;
    find({ no_chdir => 1, wanted => sub { push @found, $_ if $_ =~ $pattern } }, $dir);
    return sort @found;
}

my @lib   = loaded_by(files_under("$root/lib", qr/\.pm\z/));
my @tests = loaded_by(files_under("$root/t",   qr/\.t\z/));
ok scalar(@lib),   'found modules loaded under lib/';
ok scalar(@tests), 'found modules loaded under t/';

# cpanfile is read as text: Module::CPANfile is not a core module.
open my $fh, '<', "$root/cpanfile" or die "cpanfile: $!";
my $cpanfile = do { local $/; <$fh> };
close $fh;
my ($test_block) = $cpanfile =~ /^on\s+['"]?test['"]?\s*=>\s*sub\s*\{(.*?)^\};/ms;
my %cpanfile_test    = map { $_ => 1 } ($test_block // '') =~ /requires\s+['"]([\w:]+)['"]/g;
my %cpanfile_runtime = map { $_ => 1 } ($cpanfile =~ s/^on\s.*?^\};//msgr) =~ /requires\s+['"]([\w:]+)['"]/g;

for my $meta_file (qw(META.json META.yml)) {
    my $prereqs = CPAN::Meta->load_file("$root/$meta_file")->effective_prereqs;
    my $runtime = $prereqs->requirements_for('runtime', 'requires');
    my %runtime = map { $_ => 1 } $runtime->required_modules;
    # META.yml is meta-spec 1.4, where test requirements are build requirements.
    my %test = map { $_ => 1 } map { $prereqs->requirements_for($_, 'requires')->required_modules } qw(test build);
    my $perl = $runtime->requirements_for_module('perl');
    ok defined $perl, "$meta_file names the perl it requires" or next;

    my @runtime_missing = grep { !Module::CoreList::is_core($_, undef, $perl) && !$runtime{$_} } @lib;
    is_deeply \@runtime_missing, [],
        "$meta_file: every module lib/ loads is core in perl $perl or a runtime requirement";

    my @needed = grep { !Module::CoreList::is_core($_, undef, $perl) && !$runtime{$_} } @tests;
    is_deeply [ grep { !$test{$_} } @needed ], [],
        "$meta_file: every non-core module t/ loads is a test requirement";
    is_deeply [ grep { !$cpanfile_test{$_} && !$cpanfile_runtime{$_} } @needed ], [],
        "cpanfile declares what $meta_file needs for t/";
}

done_testing;
