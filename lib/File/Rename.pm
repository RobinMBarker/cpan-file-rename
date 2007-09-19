package File::Rename;

use 5.006;
use 5.8.0;

package File::Rename::Options;

use strict;
use warnings;
use Getopt::Long ();
Getopt::Long::Configure qw(posix_default);

sub GetOptions () {
    Getopt::Long::GetOptions(
	'-v|verbose'	=> \my $verbose,
	'-f|force'	=> \my $force,	
	'-n|nono'	=> \my $nono,	
	'-e'		=> \my @expression,
    ) or return;

    unless( @expression ) {
	return unless @ARGV;
	@expression = shift;
    }

      { code	=> (join ' ', @expression),
	verbose		=> $verbose,
	over_write	=> $force,
	no_action	=> $nono
      }
} 

sub ProcessOptions (\@) {
    my $argv = shift;
    local @ARGV = @$argv;
    my $options = GetOptions;
    @$argv = @ARGV;
    return $options;
}

package File::Rename;

use strict;
use warnings;
use base qw(Exporter);

our @EXPORT_OK = qw( rename );
our $VERSION = '0.02';

sub _default(\$);

sub rename_files ($$@) {
    my $code = shift;
    my $options = shift;
    _default $options;
    for (@_) {
        my $was = $_;
	&$code;
    	if( $was eq $_ ){ }		# ignore quietly
    	elsif( -e $_ and !$options->{over_write}) { 
		warn  "$was not renamed: $_ already exists\n"; 
	}
    	elsif( $options->{no_action} ) { 
		print "rename($was, $_)\n"
	}
    	elsif( CORE::rename($was, $_)) { 
		print "$was renamed as $_\n" if $options->{verbose}; 
	}
    	else { 	warn  "Can't rename $was $_: $!\n"; }
    }
}

sub rename_list ($$$;$) {
    my($code, $options, $fh, $file) = @_;
    _default $options;
    print "reading filenames from ",
	(defined $file ? $file : 'file handle ($fh)'),
	"\n" if $options->{verbose};
    chop(my @file = <$fh>); 
    rename_files $code, $options,  @file;
}

sub rename (\@$;$) {
    my($argv, $code, $verbose) = @_;
    unless( ref $code ) {
	$code = eval 'sub { '. $code .' }' or die $@;
    }
    if( @$argv ) { rename_files $code, $verbose, @$argv }
    else { rename_list $code, $verbose, \*STDIN, 'STDIN' }
}

sub _default (\$) {
    my $ref = shift;
    return if ref $$ref;
    my $verbose = $$ref; 
    $$ref = { verbose => $verbose }
}
 
1;

__END__

=head1 NAME

File::Rename - Perl extension for renaming multiple files

=head1 SYNOPSIS

  use File::Rename qw(rename);		# hide CORE::rename
  rename @ARGV, sub { s/\.pl\z/.pm/ }, 1;

  use File::Rename;
  File::Rename::rename @ARGV, '$_ = lc';

=head1 DESCRIPTION

File::Rename::rename FILES, CODE, [VERBOSE] 

=head2 OPTIONS

=over 8

=item FILES

(Reference to) list of files to be renamed

=item CODE

Subroutine to change file names, or code as string

=item VERBOSE

Flag for printing names of files successfully renamed

=back

=head2 EXPORT

None by default.

=head1 ENVIRONMENT

No environment variables are used.

=head1 SEE ALSO

mv(1), perl(1), rename (1)

=head1 AUTHOR

Robin Barker <RMBarker@cpan.org>

=head1 DIAGNOSTICS

Errors from the code argument are not trapped.

=head1 COPYRIGHT AND LICENSE

Copyright (C) 2004 by Robin Barker

This library is free software; you can redistribute it and/or modify
it under the same terms as Perl itself, either Perl version 5.8.4 or,
at your option, any later version of Perl 5 you may have available.

=cut

