# Before `make install' is performed this script should be runnable with
# `make test'. After `make install' it should work as `perl File-Rename.t'

#########################

# change 'tests => 1' to 'tests => last_test_to_print';

use Test::More tests => 3;
BEGIN { use_ok('File::Rename', qw(rename) ) };

#########################

# Insert your test code below, the Test::More module is use()ed here so read
# its man page ( perldoc Test::More ) for help writing this test script.

unshift @INC, 't' if -d 't';
require 'testlib.pl';

my $dir = tempdir();

create(qw(bing.txt));

# test 2

rename( 'bing.txt', 1 ); 
is_deeply( [ sort (listdir($dir)) ], [qw(bing.txt)], 'imported - rename' );

# test 3

CORE::rename( 'bing.txt', 1 ); 
is_deeply( [ sort (listdir($dir)) ], [1], 'CORE::rename works' );

# test 3

my $ok = eval { local @ARGV = (1); File::Rename::Options::GetOptions() };
ok($ok, 'imported - File::Rename::Options::GetOptions' );

File::Path::rmtree($dir); 

