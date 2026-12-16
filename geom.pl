#!/usr/bin/perl
# geom.pl - pull one geometry out of a Gaussian log file
#
# Usage:  perl geom.pl job.log [n|first|last|min|max] [all]
#
#   (nothing)     last geometry
#   last          last geometry
#   1 or first    first geometry
#   n             n-th geometry (1 <= n <= total number of steps)
#   min / max     lowest / highest-energy geometry
#
# The total number of steps is always printed on the screen.
#
# By default only converged geometries are considered ("Optimization
# completed": every finished point of a scan, or the final structure of an
# optimization). Add "all" as a third argument to use every SCF step
# instead. If the log has no converged geometry at all (e.g. a job that
# died), the script falls back to every SCF step and says so.
#
# The coordinates (element  x  y  z) are printed on the screen AND written
# to a file named after the argument and the log file, e.g.
#     perl geom.pl scan.log max      ->  geom_max_scan.txt
#     perl geom.pl scan.log          ->  geom_last_scan.txt
#     perl geom.pl scan.log 7        ->  geom_7_scan.txt
#     perl geom.pl scan.log 40 all   ->  geom_40_all_scan.txt
# ("first" is written as 1; the .log/.out extension is dropped from the
# name.) The file holds only the coordinate block, ready to paste into a
# Gaussian input. An existing file of the same name is overwritten.

use strict;
use warnings;
$| = 1;    # keep screen messages and coordinates in order

my $usage = "Usage: perl geom.pl job.log [n|first|last|min|max] [all]\n";
my $file  = shift @ARGV or die $usage;
my $mode  = 'last';
my $scope = 'conv';
for my $arg (map { lc } @ARGV) {
    if    ($arg eq 'all')                         { $scope = 'all' }
    elsif ($arg =~ /^(\d+|min|max|first|last)$/)  { $mode  = $arg }
    else                                          { die $usage }
}
$mode = 1 if $mode eq 'first';

my @elem = qw(X H He Li Be B C N O F Ne Na Mg Al Si P S Cl Ar K Ca
  Sc Ti V Cr Mn Fe Co Ni Cu Zn Ga Ge As Se Br Kr Rb Sr Y Zr Nb Mo Tc Ru
  Rh Pd Ag Cd In Sn Sb Te I Xe Cs Ba La Ce Pr Nd Pm Sm Eu Gd Tb Dy Ho Er
  Tm Yb Lu Hf Ta W Re Os Ir Pt Au Hg Tl Pb Bi Po At Rn);

open(my $fh, '<', $file) or die "Cannot open $file: $!\n";

my (@coords, @znum, @steps, @conv);

while (my $line = <$fh>) {

    # Geometry block (Input or Standard orientation; the last one wins)
    if ($line =~ /(Input|Standard) orientation:/) {
        <$fh> for 1 .. 4;    # skip the 4 header lines
        @coords = ();
        @znum   = ();
        while (my $l = <$fh>) {
            last if $l =~ /^\s*-{5,}/;
            my @f = split ' ', $l;
            $znum[$f[0]]   = $f[1];
            $coords[$f[0]] = [ @f[3, 4, 5] ];
        }
    }

    # Every SCF energy belongs to the geometry printed just before it
    elsif ($line =~ /SCF Done:\s+E\(\S+\)\s+=\s+(-?\d+\.\d+)/) {
        push @steps, {
            e    => $1,
            geom => [ map { defined $_ ? [@$_] : undef } @coords ],
            z    => [@znum],
        };
    }

    # A converged point: the last SCF step is the converged geometry
    elsif ($line =~ /Optimization completed/ && @steps) {
        push @conv, $steps[-1];
    }
}
close $fh;

die "No geometries with an SCF energy found in $file\n" unless @steps;

my $label = 'converged geometries';
my @pool  = @conv;
if ($scope eq 'all') {
    @pool  = @steps;
    $label = 'SCF steps';
}
elsif (!@conv) {
    print STDERR "Note: no converged geometry in $file - using every SCF step.\n";
    @pool  = @steps;
    $label = 'SCF steps';
}

my $total = scalar @pool;
printf STDERR "Total number of steps: %d %s", $total, $label;
printf STDERR " (%d converged, %d SCF steps in all)", scalar(@conv), scalar(@steps);
print STDERR "\n";

my $pick;
if ($mode eq 'last') { $pick = $#pool }
elsif ($mode =~ /^\d+$/) {
    die "Step $mode is out of range: choose 1 to $total\n"
      if $mode < 1 || $mode > $total;
    $pick = $mode - 1;
}
else {
    $pick = 0;
    for my $i (1 .. $#pool) {
        $pick = $i if ($mode eq 'min' && $pool[$i]{e} < $pool[$pick]{e})
                   || ($mode eq 'max' && $pool[$i]{e} > $pool[$pick]{e});
    }
}

my $p = $pool[$pick];
printf STDERR "Selected (%s): step %d of %d, E = %.8f Hartree\n\n",
  $mode, $pick + 1, $total, $p->{e};

# Build the coordinate block
my $block = '';
for my $k (1 .. $#{ $p->{geom} }) {
    my $c = $p->{geom}[$k] or next;
    $block .= sprintf "%-3s %14.8f %14.8f %14.8f\n",
      $elem[ $p->{z}[$k] ] // $p->{z}[$k], @$c;
}

# Screen
print $block;

# File: geom_<argument>[_all]_<logname>.txt
(my $base = $file) =~ s{.*/}{};          # drop the directory
$base =~ s/\.(log|out)$//i;              # drop .log / .out
my $outname = "geom_${mode}" . ($scope eq 'all' ? '_all' : '') . "_${base}.txt";
open(my $out, '>', $outname) or die "Cannot write $outname: $!\n";
print $out $block;
close $out;
print STDERR "\nGeometry written to $outname\n";