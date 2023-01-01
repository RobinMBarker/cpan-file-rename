use v5.32;
use strict;
use warnings;
use Test::More;

plan skip_all => "Don't grok shebang on VMS" if $^O eq q{VMS};

plan tests => 4;

push @INC, 't';
require 'testlib.pl';

for my $script (script_name(), 
                unsafe_script_name()) {
    my $file = 'blib/script/'.$script;
    ok( -e $file, "script $file");
    open my $IN, $file or die $!;
    my $line = <$IN>;
    like($line, 
        qr{\A \# \! (\/ (\S+ \/)* )? perl \b}msx,
        "script $file has shebang!")
        or diag $line;
}
                

