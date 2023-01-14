use strict;
use warnings;
use Test::More tests => 11;

my $dist = 'File::Rename';
my %mods = (Options => 0, Unicode => 5.012);

require_ok $dist;
my $dist_ver = $dist->VERSION;
ok( defined $dist_ver, "$dist has version" );
$dist_ver = eval $dist_ver if $dist_ver =~ m{_};
cmp_ok( $dist_ver, '>', 2, "$dist version" );

for my $mod (keys %mods) {
  my $pack = $dist."::".$mod;
  my $perl_ver = $mods{$mod};
  SKIP: {
    skip "$mod requires Perl version $perl_ver", 4
        if $perl_ver and ($] < $perl_ver);   
    require_ok $pack;
    my $ver = $pack->VERSION;
    ok( defined $ver, "$pack has version" );
    cmp_ok( $ver, '>', 1, "$pack version" );
    cmp_ok( $ver, '<=', $dist_ver,
            "$pack version <= dist version" );
  }
}
