#!/usr/bin/perl
use strict;
use warnings;
use FindBin qw($Bin);
use lib "$Bin/../blib/lib", "$Bin/../blib/arch";
use Shared::Simple;

my $M      = 100;    # data pool size
my $N      = shift //3;      # worker processes
my $CYCLES = 10000; # iterations per worker

sub gen_data {
    my $len   = 1 + int rand 32;
    my @chars = ( 'a' .. 'z', 'A' .. 'Z', '0' .. '9' );
    return join '', map { $chars[ rand @chars ] } 1 .. $len;
}

my @DATA = map { gen_data() } 1 .. $M;

printf "Starting stress test: %d workers x %d cycles, pool=%d strings\n",
    $N, $CYCLES, $M;

# Create (or recreate) the segment once in the parent before any workers
# start.  EXCLUSIVE unlinks any stale segment from a previous run, so
# workers never race to wipe each other's live data.
Shared::Simple->new('teststres', Shared::Simple::EXCLUSIVE);

my @pids;
for my $worker ( 1 .. $N ) {
    my $pid = fork // die "fork: $!";

    if ( $pid == 0 ) {
        my $shm = Shared::Simple->new('teststres', Shared::Simple::SHARED);
        my ( $puts, $gets, $errors ) = ( 0, 0, 0 );

        for my $cycle ( 1 .. $CYCLES ) {
            #select undef, undef, undef, rand(0.010);    # 0..10 ms
            my $key   = $DATA[ rand @DATA ];
            my $value = $DATA[ rand @DATA ];

            if ( rand() < 0.5 ) {
                eval { $shm->put( $key, $value ); $puts++ };
                if ($@) { $errors++; warn "[worker $worker] put: $@" }
            }
            else {
                eval { $shm->get($key); $gets++ };
                if ($@) { $errors++; warn "[worker $worker] get: $@" }
            }
        }

        printf "[worker %2d] puts=%-5d gets=%-5d errors=%d\n",
            $worker, $puts, $gets, $errors;
        exit 0;
    }

    push @pids, $pid;
}

waitpid( $_, 0 ) for @pids;
print "Done.\n";
