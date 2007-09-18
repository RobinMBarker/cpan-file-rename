package File::Rename;

use 5.008;
use strict;
use warnings;

our $VERSION = 0.01;
our $Verbose;

sub new { 
    my($class, $code) = @_;
    unless( UNIVERSAL::isa($code, 'CODE') ) {
	$code = eval qq{sub { $code } };
	die $@ if $@;
    }
    bless $code, $class;
} 
    
sub rename {
    my($self, $file) = @_;
    local $_ = $file;
    $self->();
    if( $file eq $_ ) { }	# ignore quietly
    elsif( -e $_ ) {
	warn  "$file not renamed: $_ already exists\n";
    }
    elsif( CORE::rename($file,$_)) {
	print "$file renamed as $_\n" if $Verbose;
    }
    else {
	warn "Can't rename $file as $_: $!\n";
    }
}

1;
__END__
# Below is stub documentation for your module. You'd better edit it!

=head1 NAME

File::Rename - Perl extension for blah blah blah

=head1 SYNOPSIS

  use File::Rename;
  blah blah blah

=head1 ABSTRACT

  This should be the abstract for File::Rename.
  The abstract is used when making PPD (Perl Package Description) files.
  If you don't want an ABSTRACT you should also edit Makefile.PL to
  remove the ABSTRACT_FROM option.

=head1 DESCRIPTION

Stub documentation for File::Rename, created by h2xs. It looks like the
author of the extension was negligent enough to leave the stub
unedited.

Blah blah blah.

=head2 EXPORT

None by default.



=head1 SEE ALSO

Mention other useful documentation such as the documentation of
related modules or operating system documentation (such as man pages
in UNIX), or any relevant external documentation such as RFCs or
standards.

If you have a mailing list set up for your module, mention it here.

If you have a web site set up for your module, mention it here.

=head1 AUTHOR

Robin Barker, E<lt>rmb1@npl.co.ukE<gt>

=head1 COPYRIGHT AND LICENSE

Copyright 2003 by Robin Barker

This library is free software; you can redistribute it and/or modify
it under the same terms as Perl itself. 

=cut
