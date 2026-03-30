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

=head1 NAME

Shared::Simple - Inter-process shared memory key-value store

=head1 SYNOPSIS

  use Shared::Simple;

  # Create or attach to a named shared memory segment
  my $shm = Shared::Simple->new('myapp');

  # Store a value
  $shm->put('greeting', 'hello');

  # Retrieve a value
  my $val = $shm->get('greeting');   # 'hello'

  # Missing key returns undef
  my $x = $shm->get('nosuchkey');    # undef

=head1 DESCRIPTION

C<Shared::Simple> provides a persistent, named key-value store backed by
POSIX shared memory (C<shm_open>/C<mmap>).  Multiple processes can open
the same named segment simultaneously; reads and writes are serialised
with a process-shared POSIX mutex.  The underlying hash table resizes
automatically when it runs out of space.

=head1 METHODS

=head2 new

  my $shm = Shared::Simple->new($name);

Opens or creates a POSIX shared memory segment identified by C<$name>.
The first process to call C<new> for a given name initialises the
segment; subsequent processes attach to the existing one.  If another
process is in the middle of initialising the segment, C<new> will wait
up to five seconds before croaking with a timeout error.

C<$name> must be a non-empty string short enough to form a valid POSIX
shared memory name (roughly C<NAME_MAX - 1> characters on the target
platform).

Returns a blessed C<Shared::Simple> object.  Croaks on failure.

=head2 put

  $shm->put($key, $value);

Stores C<$value> under C<$key> in the shared segment.  If C<$key>
already exists its value is overwritten.

Constraints:

=over 4

=item *

Both C<$key> and C<$value> must be defined and non-empty strings.

=item *

C<$value> must not exceed B<32 bytes>.

=back

Returns C<1> on success.  Croaks on validation failure or an internal
error.

=head2 get

  my $value = $shm->get($key);

Looks up C<$key> in the shared segment.  Returns the stored string on
success, or C<undef> if the key does not exist.

C<$key> must be a defined, non-empty string; otherwise the method
croaks.

=head1 CONCURRENCY

All operations acquire a process-shared POSIX mutex before touching
shared memory.  On Linux, the mutex is configured as robust: if a
process dies while holding the lock, the next caller will recover it
automatically (C<EOWNERDEAD> handling).  This recovery is not available
on macOS.

=head1 LIMITATIONS

=over 4

=item *

Values are limited to B<32 bytes>.  Storing longer strings will croak.

=item *

The shared memory segment persists until it is explicitly unlinked from
the filesystem (e.g. with C<shm_unlink(3)>); destroying the Perl object
only detaches the mapping.

=back

=head1 AUTHOR

Denys Fisher, E<lt>shmakins at gmail dot comE<gt>

=head1 COPYRIGHT AND LICENSE

Copyright (C) 2026 by Denys Fisher

This library is free software; you can redistribute it and/or modify
it under the same terms as Perl itself.

=cut
