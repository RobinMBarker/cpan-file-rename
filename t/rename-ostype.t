use v5.32;
use strict;
use warnings;
use Test::More tests => 5;

require_ok 'Perl::OSType';
ok( Perl::OSType::os_type(), 'Perl::OSType::os_type' );
ok( Perl::OSType::is_os_type('Windows','MSWin32'), 'MSWin32 is Windows');
ok( !Perl::OSType::is_os_type('Windows','cygwin'), 'cygwin isn\'t Windows');
ok( !Perl::OSType::is_os_type('Windows','darwin'), 'darwin isn\'t Windows');

