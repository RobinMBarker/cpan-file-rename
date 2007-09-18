# Before `make install' is performed this script should be runnable with
# `make test'. After `make install' it should work as `perl 1.t'

#########################

# change 'tests => 1' to 'tests => last_test_to_print';

use Test::More tests => 10;
BEGIN { use_ok('File::Rename') };

#########################

# Insert your test code below, the Test::More module is use()ed here so read
# its man page ( perldoc Test::More ) for help writing this test script.

my $rs = File::Rename -> new ( 's/foo/bar/' );
ok( UNIVERSAL::isa($rs,'CODE'), "new(string)" );

my $sub = sub { s/(\d+)/ $1 + 1 /e unless /\.old\z/ };
my $rc = File::Rename -> new ( $sub );
is(0 + $rc, 0 + $sub, "new(sub)" );

use File::Path;
use File::Spec;
use File::Temp;

my $dir = File::Temp::tempdir;
chdir $dir or die;
my($test_foo, $test_bar, $copy_foo, $copy_bar, $new1, $new2, $old2, $old3) =
	qw(test.foo test.bar copy.foo copy.bar 1.new 2.new 2.old 3.old);

my $subdir = 'food';
mkdir $subdir or die;
my $sub_test = File::Spec->catfile($subdir,'test');

for my $file ($test_foo, $copy_foo, $copy_bar, $new1, $old2, $sub_test) {
    open FILE, '>', $file or die "Can't create $file: $!\n";
    print FILE "This is $file\n" or die;
    close FILE or die;
} 

local $File::Rename::Verbose;
my $warn;
local $SIG{__WARN__} = sub { $warn .= $_[0] };

my $print;
my $found;

sub test_rename {
    my($rn, $file, $warning, $printed) = @_;
    open STDOUT, '>', 'log' or die "Can't create log file: $!\n";
    undef $warn;
    $rn->rename($file);
    close STDOUT or die;
    open LOG, 'log' or die "Can't read log file: $!\n";
    local $/;
    $print = <LOG>;
    close LOG or die;

    undef $found;
    if( $warning ) {
	if( $warn =~ s/^$warning\b.*\n//sm ) { $found ++ }
    	else { $warn = "(no warning)\n" unless $warn }
    }
    elsif( $printed ) {
	if( $print =~ s/^$printed\b.*\n//sm ) { $found ++ }
    	else { $print = "(no output)\n" unless $print }
    }
    else {
	$found++ unless $warn or $print;
    }	
}

sub diag_rename {
    if( $warn ) { $warn =~ s/^/WARN: /mg; diag $warn; }
    if( $print ) { $print =~ s/^/PRINT: /mg; diag $print; }
}

test_rename($rs, $test_foo); 
ok( (-e $test_bar and !-e $test_foo and $found), "rename foo->bar");
diag_rename;

test_rename($rs, $new1);
ok( (-e $new1 and $found), "rename: filename not changed");
diag_rename;

test_rename($rs, $copy_foo, "$copy_foo not renamed");
ok( (-e $copy_foo and $found), "rename: file exists"); 
diag_rename;

test_rename($rs, $sub_test, "Can't rename $sub_test");
ok( (-e $sub_test and $found), "rename: can't rename"); 
diag_rename;

$File::Rename::Verbose++;
 
# ok( (-z 'log'), "no (spurious) output");

test_rename($rc, $new1, undef, "$new1 renamed as $new2");
ok( (-e $new2 and !-e $new1 and $found), "rename 1->2");
diag_rename;

test_rename($rc, $old2); 
ok( (-e $old2 and !-e $old3 and $found), 
	"rename: filename not changed (1->2)");
diag_rename;

END { chdir; rmtree $dir; ok( !-d $dir, "test dir removed");  }
 
