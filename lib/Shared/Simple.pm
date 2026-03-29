package Shared::Simple;

use 5.034001;
use strict;
use warnings;

require Exporter;

our @ISA = qw(Exporter);

our %EXPORT_TAGS = ( 'all' => [ qw(
	
) ] );

our @EXPORT_OK = ( @{ $EXPORT_TAGS{'all'} } );

our @EXPORT = qw(
	
);

our $VERSION = '0.01';

require XSLoader;
XSLoader::load('Shared::Simple', $VERSION);

# Preloaded methods go here.

1;
__END__
# Below is stub documentation for your module. You'd better edit it!

=head1 NAME

Shared::Simple - Perl extension for storing mem shared

=head1 SYNOPSIS

  use Shared::Simple;

=head1 DESCRIPTION



=head1 AUTHOR

Denys Fisher, E<lt>shmakins at gmail.comE<gt>

=head1 COPYRIGHT AND LICENSE

Copyright (C) 2026 by Denys Fisher

This library is free software; you can redistribute it and/or modify
it under the same terms as Perl itself.

=cut
