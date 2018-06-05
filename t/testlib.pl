use strict;

use File::Spec;
use File::Path ();

sub tempdir {
    my $d = 'temp' . $$;
    File::Path::rmtree $d if -d $d;
    File::Path::mkpath $d;
    return $d;
}

sub create {
    my $d = shift;
    for (@_) { 
	local *FILE;
        open  FILE, '>'. File::Spec->catfile($d, $_) or die $!; 
	print FILE "This is $_\n";
        close FILE or die $!;
    } 
}

sub listdir {
    my $d = shift;
    local *DIR;
    unless (opendir DIR, $d) { diag "Can't opendir $d: $!"; return }
    my @read = readdir DIR;
    closedir DIR or die $!;
    return (grep {!/^\./} @read);
}

1;
