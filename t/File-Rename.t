# Before `make install' is performed this script should be runnable with
# `make test'. After `make install' it should work as `perl File-Rename.t'

#########################

# change 'tests => 1' to 'tests => last_test_to_print';

use Test::More tests => 3;
BEGIN { use_ok('File::Rename') };

#########################

# Insert your test code below, the Test::More module is use()ed here so read
# its man page ( perldoc Test::More ) for help writing this test script.

use File::Spec;
use File::Path ();

my $dir = 'temp';
File::Path::mkpath $dir; 
END { File::Path::rmtree $dir } 

sub create (@) {
    for (@_) { 
        open my $fh, '>',  File::Spec->catfile($dir, $_) or die $!; 
        close $fh or die $!;
    } 
}

create qw(bing.txt bong.txt);
File::Rename::rename( @{[ glob File::Spec->catfile($dir,'b*') ]}, 's/i/a/' );
opendir DIR, $dir or die $!;
is_deeply( [ grep !/^\./, readdir DIR ], 
		[qw(bang.txt bong.txt)], 'rename - files' );
closedir DIR or die $!; 

pipe(STDIN, WRITE) or die;
my $pid = fork;
die unless defined $pid;
if( $pid ) { 	# PARENT
    close STDIN; 
    print WRITE File::Spec->catfile($dir,'bong.txt');
    print WRITE "\n"; 
    close WRITE or die $!; 
    wait;
    exit 
}
close WRITE;
File::Rename::rename( @{[]}, 'substr $_, -7, 2, "u"' );
opendir DIR, $dir or die $!;
is_deeply( [ sort grep !/^\./, readdir DIR ], 
		[qw(bang.txt bug.txt)], 'rename - list' );
closedir DIR or die $!; 

