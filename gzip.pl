#!perl -w
use strict;
use warnings;
use IO::Compress::Gzip qw(gzip $GzipError);

for (@ARGV) { 
    if ( /^-/ ) { warn "$_ ignored" }
    else {
	my $gz = "$_.gz";
	unlink $gz;
	gzip $_, "$_.gz" or 
		die "gzip $_ : $GzipError";
	unlink or warn "unlink $_: $!";
    }
}
