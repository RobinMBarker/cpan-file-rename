# not in MANIFEST
#
use strict;
use Test::More tests=>4;
use ExtUtils::Manifest;

BAIL_OUT "Author test" unless -d q(.git);

my $maniread = ExtUtils::Manifest::maniread();

my @meta = grep /^META\./, keys %$maniread;
diag "MANFIEST:$_\t$maniread->{$_}" for @meta;
is_deeply( \@meta, [], 'no META.* files in MANIFEST');

my $_exist = exists $maniread->{$0};
diag "MANFIEST:$0\t$maniread->{$0}" if $_exist;
ok( !$_exist, "this test file ($0) not in MANIFEST");

my $skip = exists $maniread->{'MANIFEST.SKIP'};
ok( !$skip, "MANIFEST.SKIP not in MANIFEST");

{ 
    local $SIG{__WARN__} = sub { diag $_[0] };
    my @filecheck = ExtUtils::Manifest::filecheck();
    is_deeply( \@filecheck, [],
	"MANIFEST: filecheck(): no extra files");
}
