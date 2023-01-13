# not in MANIFEST
#
use strict;
use warnings;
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

my @filecheck = do {
    local $SIG{__WARN__} = sub { diag $_[0] };
    ExtUtils::Manifest::filecheck();
};
is_deeply( \@filecheck, [],
	"MANIFEST: filecheck() found no extra files");

my @skipped = do {
    local $SIG{__WARN__} = 
    	sub {
	    my $skipped = shift;
	    diag $skipped unless
	    	$skipped =~ /\ASkipping\s/;
	};
    ExtUtils::Manifest::skipcheck();
};
my @manifest = grep {exists $maniread->{$_}} @skipped;
diag "$_ in MANIFEST but skipped by MANIFEST.SKIP"
    for @manifest;
is_deeply( \@manifest, [], 
    "MANIFEST.SKIP: no MANIFEST files skipped");

__END__

=head1 Tests

=over

=item 1

This was the original case I wanted to test.  

META.* are created dynamically, so are not under version control, 
so do not exist when the project is checked out, so do not want 
to appear in MANIFEST when Makefile.PL or Build.PL is first run.

But C<perl Build distdir> and friends will rewrite MANIFEST to 
include META.* and I want to detect this to avoid committing a
clobbered version of MANIFEST.

=item 2

All these tests are 'author/developer only' so this test script
does not want to appear in the distribution, and not in MANFIEST.
The whole test script does not run without a .git directory, 
but I also amused myself with a self-referential test.

=item 3

=item 4

These test makes sure that the files in MANIFEST and the files
skipped by MANIFEST.SKIP are all the files and mutually exclusive.

=back

