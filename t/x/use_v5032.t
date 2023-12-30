use strict;
use warnings;
use Test::More;

BEGIN { plan skip_all => "old perl" if $] < 5.032 }

use File::Find qw(find);

my $fake_old_perl = $ENV{FILE_RENAME_OLD_PERL};

my @perl;
find sub { push @perl, $File::Find::name if /\.pm/ }, 
    'blib/lib/';
find sub { push @perl, $File::Find::name 
            if -f and !/^\./ and !/\.bat/ }, 
    'blib/script/';

plan tests => 1 + @perl;
ok( scalar @perl, "found perl files in blib/" );

for my $file (@perl) {
  subtest $file => sub {
    open my $in, '<', $file or die "Can't open $file: $!";
    my $use;
    while ( <$in> ) {
        if (/^use\s+(\d+\.\d+|strict);/ ) {
            $use = $_;
            last;
        }
    }
    ok( $use, "has C<use> line" );
    SKIP: {
        skip "No C<use>", 1 unless( $use );
        if( $ENV{FILE_RENAME_OLD_PERL} ) {
            diag $use;
            skip "FILE_RENAME_OLD_PERL", 2;
        }
        my $ok = ($use =~ /^use\s+(\d+\.\d+)/);
        my $v = $1;
        ok($ok, "has C<use> version number");
        unless( $ok ) {
            diag $use;
            skip "No version", 1;
        }
        cmp_ok($v, '>=', 5.032, "version >= 5.032");
    }
  }
}

