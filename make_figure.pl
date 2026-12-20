#!/usr/bin/perl
# Seated sliceform figure lamp - generator for Glowforge cut files.
# Units: inches. Axes: x = figure's right, y = forward, z = up. Run:  perl make_figure.pl   and   perl make_figure.pl mini
use strict; use warnings;
my $PI = 4 * atan2(1, 1);

# ======================= design parameters =======================
my @FITS = ([fit1 => 0.100], [fit2 => 0.108], [fit3 => 0.116], [fit4 => 0.124]);
my $LEGX = 1.1;            # leg spines at x = +-LEGX
my $ARMX = 2.55;           # arm spines at x = +-ARMX
my $ZS   = 4.6;            # top of shoulders
my $ZP   = 5.6;            # head plate (socket mount) height
my $HR   = 3.0;            # head sphere radius (6" head)
my $HW   = 0.35;           # head rib band width
my $ZC   = $ZP + 2.2;      # head sphere centre
my $NRIB = 8;
my $SOCK = 1.65;           # socket hole diameter in head plate (E26 socket with shade ring)
my $CUT  = 0.85;           # half-width of the channel for the socket/cord in torso
my $CUTZ = 3.25;           # bottom of that channel
my $PRONG = 1.4;           # outer y of neck prongs
my @SHEETS = ((map { [11, 11] } 1 .. 4), (map { [5.5, 11] } 1 .. 4));

# torso profile tables (z -> half width a, half depth b, centre yc)
my @TZ  = (0,    0.3,  1.0,  2.0,  3.0,  3.8,  4.3,  4.6);
my @TA  = (1.3,  1.65, 1.8,  1.7,  1.75, 1.9,  1.95, 1.8);
my @TB  = (1.0,  1.3,  1.4,  1.3,  1.35, 1.45, 1.45, 1.4);
my @TYC = (-0.15,-0.15,-0.1, 0,    0.05, 0.05, 0,    0);
my @TSL = (0.35, 0.8, 1.25, 1.7, 2.15, 2.6, 3.05, 3.5, 3.95, 4.4);   # torso slice heights
my $YOKE_A = 3.1;                                                     # top slice = shoulders

# leg side outline (y,z), closed, smoothed
my @LEG = ([-0.7,0.75],[-0.5,1.45],[-0.19,1.75],[1.5,2.8],[3.53,4.03],[4.2,4.05],[4.55,3.7],
           [4.78,2.26],[5.0,0.85],[5.5,0.62],[6.0,0.38],[6.1,0.12],[5.9,-0.02],[5.0,-0.03],
           [4.2,-0.03],[4.05,0.22],[4.12,0.6],[3.75,1.9],[3.63,2.5],[2.49,1.61],[0.8,0.3],
           [0.2,-0.03],[-0.4,0.1]);
my @LEGAX = ([0.3,1.0],[2.1,2.3],[3.85,3.45],[4.4,2.0],[4.58,0.8],[4.62,0.32]);
# arm axis (y,z) with radius at each control point
my @ARMAX = ([0,4.55,0.48],[0.15,3.5,0.44],[0.35,2.5,0.4],[0.65,1.5,0.35],[0.9,0.75,0.32],[1.05,0.4,0.42]);

# ======================= build modes =======================
# full (default): the lit lamp + its spares.   mini: an unlit 60% "buddy" figure.
my $MODE = $ARGV[0] || 'full';
my $S = 1;                 # final scale (the figure is designed at full size, then scaled)
my ($LSP, $ASP) = (0.42, 0.4);          # leg / arm slice spacing (design size)
my $VHI = 2.55;            # top of head ribs, relative to head centre (design size)
my $RINGHOLE = 1.15;       # top ring hole radius (design size)
my $OUT = '1_main_buddy_lamp';
my $SPARE = '3_spare_parts';
my @SPARE_SHEETS = ([5.25, 5.25]);
if ($MODE eq 'mini') {
  $S = 0.6;
  $HW = 0.45;                                        # wider rib band so the small ribs are not fragile
  ($LSP, $ASP) = (0.6, 0.6);                         # fewer, wider-spaced slices (0.36" apart when built)
  @TSL = (0.35, 1.0, 1.65, 2.2, 2.85, 3.5, 4.4);
  $VHI = 2.5; $RINGHOLE = sqrt(($HR - $HW)**2 - 2.25**2) - 0.25;
  $OUT = '2_mini_buddy';
  @SHEETS = ((map { [5.25, 11] } 1 .. 3), [5.25, 5.25]);
} elsif ($MODE ne 'full') { die "usage: perl make_figure.pl [full|mini]\n" }
mkdir $OUT unless -d $OUT;

# ======================= vector helpers =======================
sub vadd { [$_[0][0]+$_[1][0], $_[0][1]+$_[1][1], $_[0][2]+$_[1][2]] }
sub vsub { [$_[0][0]-$_[1][0], $_[0][1]-$_[1][1], $_[0][2]-$_[1][2]] }
sub vmul { [$_[0][0]*$_[1], $_[0][1]*$_[1], $_[0][2]*$_[1]] }
sub dot  { $_[0][0]*$_[1][0] + $_[0][1]*$_[1][1] + $_[0][2]*$_[1][2] }
sub cross { my ($a, $b) = @_; [$a->[1]*$b->[2]-$a->[2]*$b->[1], $a->[2]*$b->[0]-$a->[0]*$b->[2], $a->[0]*$b->[1]-$a->[1]*$b->[0]] }
sub vlen { sqrt(dot($_[0], $_[0])) }
sub unit { my $l = vlen($_[0]); vmul($_[0], 1 / $l) }
sub f4 { my $v = sprintf('%.4f', $_[0]); $v =~ s/0+$//; $v =~ s/\.$//; $v eq '-0' ? '0' : $v }

sub interp {   # cubic Hermite through tables
  my ($X, $Y, $x) = @_; my $n = @$X;
  my @m = map { my $a = $_ > 0 ? $_-1 : 0; my $b = $_ < $n-1 ? $_+1 : $n-1; ($Y->[$b]-$Y->[$a]) / ($X->[$b]-$X->[$a]) } 0 .. $n-1;
  for my $i (0 .. $n-2) {
    next unless $x <= $X->[$i+1] || $i == $n-2;
    my $h = $X->[$i+1] - $X->[$i]; my $t = ($x - $X->[$i]) / $h; my ($t2, $t3) = ($t*$t, $t*$t*$t);
    return (2*$t3-3*$t2+1)*$Y->[$i] + ($t3-2*$t2+$t)*$h*$m[$i] + (-2*$t3+3*$t2)*$Y->[$i+1] + ($t3-$t2)*$h*$m[$i+1];
  }
}
sub cr { my ($p0, $p1, $p2, $p3, $t) = @_; my ($t2, $t3) = ($t*$t, $t*$t*$t);
  [map { 0.5*(2*$p1->[$_] + (-$p0->[$_]+$p2->[$_])*$t + (2*$p0->[$_]-5*$p1->[$_]+4*$p2->[$_]-$p3->[$_])*$t2 + (-$p0->[$_]+3*$p1->[$_]-3*$p2->[$_]+$p3->[$_])*$t3) } 0 .. $#$p1] }
sub cr_closed { my ($P, $n) = @_; my $N = @$P; my @o;
  for my $i (0 .. $N-1) { for my $k (0 .. $n-1) { push @o, cr($P->[($i-1)%$N], $P->[$i], $P->[($i+1)%$N], $P->[($i+2)%$N], $k/$n) } } \@o }
sub cr_open { my ($P, $n) = @_; my @Q = ($P->[0], @$P, $P->[-1]); my @o;
  for my $i (1 .. $#Q-2) { for my $k (0 .. $n-1) { push @o, cr($Q[$i-1], $Q[$i], $Q[$i+1], $Q[$i+2], $k/$n) } }
  push @o, [@{$P->[-1]}]; \@o }
sub ellipse { my ($cu, $cv, $a, $b, $n) = @_; [map { my $t = 2*$PI*$_/$n; [$cu + $a*cos($t), $cv + $b*sin($t)] } 0 .. $n-1] }

# ======================= plates =======================
# plate: { name, label, group, O, U, V, N, loops (outer first, then holes), D (slot direction), allow (names), kind }
my @plates;   my %byname;
sub mkplate { my %p = @_; $p{N} = cross($p{U}, $p{V}); $p{allow} ||= {}; push @plates, \%p; $byname{$p{name}} = \%p; \%p }
sub to3d { my ($p, $q) = @_; vadd(vadd($p->{O}, vmul($p->{U}, $q->[0])), vmul($p->{V}, $q->[1])) }

# intersections of a line (q0 + s*w, 2-D) with loops -> sorted intervals [lo,hi]
sub line_intervals {
  my ($loops, $q0, $w) = @_; my @s;
  for my $L (@$loops) { my $n = @$L;
    for my $i (0 .. $n-1) { my ($a, $b) = ($L->[$i], $L->[($i+1)%$n]);
      my $fa = $w->[0]*($a->[1]-$q0->[1]) - $w->[1]*($a->[0]-$q0->[0]);
      my $fb = $w->[0]*($b->[1]-$q0->[1]) - $w->[1]*($b->[0]-$q0->[0]);
      next if ($fa > 0) == ($fb > 0);
      my $t = $fa / ($fa - $fb); my @pt = ($a->[0]+($b->[0]-$a->[0])*$t, $a->[1]+($b->[1]-$a->[1])*$t);
      push @s, ($pt[0]-$q0->[0])*$w->[0] + ($pt[1]-$q0->[1])*$w->[1];
    } }
  @s = sort { $a <=> $b } @s; my @iv;
  while (@s >= 2) { my ($lo, $hi) = splice(@s, 0, 2); push @iv, [$lo, $hi] }
  \@iv
}
sub plate_line { my ($p, $p0, $d) = @_; my $r = vsub($p0, $p->{O});
  ([dot($r, $p->{U}), dot($r, $p->{V})], [dot($d, $p->{U}), dot($d, $p->{V})]) }
# overlap segments of two plates along their common line
sub overlaps {
  my ($A, $B, $loopsA) = @_; $loopsA ||= $A->{loops};
  my $dd = cross($A->{N}, $B->{N}); my $l2 = dot($dd, $dd); return () if $l2 < 1e-10;
  my ($hA, $hB) = (dot($A->{N}, $A->{O}), dot($B->{N}, $B->{O}));
  my $p0 = vmul(vadd(vmul(cross($B->{N}, $dd), $hA), vmul(cross($dd, $A->{N}), $hB)), 1/$l2);
  my $d = unit($dd);
  my $IA = line_intervals($loopsA, plate_line($A, $p0, $d));
  my $IB = line_intervals($B->{loops}, plate_line($B, $p0, $d));
  my @o;
  for my $ia (@$IA) { for my $ib (@$IB) {
    my ($lo, $hi) = ($ia->[0] > $ib->[0] ? $ia->[0] : $ib->[0], $ia->[1] < $ib->[1] ? $ia->[1] : $ib->[1]);
    push @o, { lo => $lo, hi => $hi, ia => $ia, ib => $ib, p0 => $p0, d => $d } if $hi - $lo > 1e-4;
  } }
  @o
}
sub inflated { my ($p, $m) = @_; my $L = $p->{loops}[0]; my ($cu, $cv) = (0, 0);
  $cu += $_->[0], $cv += $_->[1] for @$L; $cu /= @$L; $cv /= @$L;
  [[map { my ($du, $dv) = ($_->[0]-$cu, $_->[1]-$cv); my $r = sqrt($du*$du+$dv*$dv) || 1; [$_->[0]+$du/$r*$m, $_->[1]+$dv/$r*$m] } @$L]] }

# ======================= build the figure =======================
my @log;
# ---- torso spine (plane x = 0) ----
{
  my (@back, @front);
  for (my $z = 0; $z <= $ZS + 1e-9; $z += 0.05) {
    my ($b, $yc) = (interp(\@TZ, \@TB, $z), interp(\@TZ, \@TYC, $z));
    push @back, [$yc - $b, $z]; unshift @front, [$yc + $b, $z];
  }
  my $top = $ZP + 0.3;
  my @L = (@back, [-$PRONG, $top], [-$CUT, $top], [-$CUT, $CUTZ], [$CUT, $CUTZ], [$CUT, $top], [$PRONG, $top], @front);
  mkplate(name => 'T', label => 'T', group => 'torso', kind => 'spine', O => [0,0,0], U => [0,1,0], V => [0,0,1], loops => [\@L]);
}
# ---- leg spines and arm spines ----
my $legloop = [map { [$_->[0], $_->[1] < 0 ? 0 : $_->[1]] } @{cr_closed(\@LEG, 8)}];
for my $s (-1, 1) {
  my $side = $s < 0 ? 'L' : 'R';
  mkplate(name => "${side}L", label => "${side}L", group => 'leg', kind => 'spine', O => [$s*$LEGX,0,0], U => [0,1,0], V => [0,0,1], loops => [[map { [@$_] } @$legloop]]);
}
sub axis_samples { my ($ctrl, $n) = @_; my $P = cr_open($ctrl, $n); my @s = (0);
  for my $i (1 .. $#$P) { push @s, $s[-1] + sqrt(($P->[$i][0]-$P->[$i-1][0])**2 + ($P->[$i][1]-$P->[$i-1][1])**2) } ($P, \@s) }
my ($armP, $armS) = axis_samples(\@ARMAX, 16);
my $armloop;
{ # tube outline around the arm axis
  my $n = @$armP; my (@left, @right, @T, @R);
  for my $i (0 .. $n-1) {
    my $a = $armP->[$i > 0 ? $i-1 : 0]; my $b = $armP->[$i < $n-1 ? $i+1 : $n-1];
    my ($tx, $ty) = ($b->[0]-$a->[0], $b->[1]-$a->[1]); my $l = sqrt($tx*$tx+$ty*$ty); ($tx, $ty) = ($tx/$l, $ty/$l);
    my $r = $armP->[$i][2]; push @T, [$tx, $ty]; push @R, $r;
    push @left, [$armP->[$i][0] - $ty*$r, $armP->[$i][1] + $tx*$r];
    push @right, [$armP->[$i][0] + $ty*$r, $armP->[$i][1] - $tx*$r];
  }
  my @loop = @left;
  for my $k (1 .. 15) { my $a = $PI*$k/16; my ($t, $r, $p) = ($T[-1], $R[-1], $armP->[-1]);
    push @loop, [$p->[0] + $r*(cos($a)*(-$t->[1]) + sin($a)*$t->[0]), $p->[1] + $r*(cos($a)*$t->[0] + sin($a)*$t->[1])] }
  push @loop, reverse @right;
  for my $k (1 .. 15) { my $a = $PI*$k/16; my ($t, $r, $p) = ($T[0], $R[0], $armP->[0]);
    push @loop, [$p->[0] + $r*(cos($a)*$t->[1] - sin($a)*$t->[0]), $p->[1] + $r*(-cos($a)*$t->[0] - sin($a)*$t->[1])] }
  $armloop = [map { [$_->[0], $_->[1] < 0 ? 0 : $_->[1]] } @loop];
}
for my $s (-1, 1) {
  my $side = $s < 0 ? 'L' : 'R';
  mkplate(name => "${side}A", label => "${side}A", group => 'arm', kind => 'spine', O => [$s*$ARMX,0,0], U => [0,1,0], V => [0,0,1], loops => [[map { [@$_] } @$armloop]]);
}
# ---- head ribs ----
{
  my ($vlo, $vhi) = ($ZP - $ZC - 0.3, $VHI); my $Ri = $HR - $HW; my @L;
  my ($a0, $a1) = (asin($vlo/$HR), asin($vhi/$HR));
  for my $k (0 .. 60) { my $a = $a0 + ($a1-$a0)*$k/60; push @L, [$HR*cos($a), $HR*sin($a)] }
  my ($b0, $b1) = (asin($vlo/$Ri), asin($vhi/$Ri));
  for my $k (0 .. 60) { my $a = $b1 + ($b0-$b1)*$k/60; push @L, [$Ri*cos($a), $Ri*sin($a)] }
  for my $k (0 .. $NRIB-1) {
    my $ph = 2*$PI*($k + 0.5)/$NRIB; my $U = [cos($ph), sin($ph), 0];
    mkplate(name => "H$k", label => 'H', group => 'head', kind => 'rib', O => [0,0,$ZC], U => $U, V => [0,0,1],
            loops => [[map { [@$_] } @L]], radial => $U);
  }
}
sub asin { atan2($_[0], sqrt(1 - $_[0]*$_[0])) }

# ---- candidate slices (accepted only if they hit nothing but their partners) ----
my @cands;
# torso slices
for my $i (0 .. $#TSL) {
  my $z = $TSL[$i]; my ($a, $b, $yc) = (interp(\@TZ, \@TA, $z), interp(\@TZ, \@TB, $z), interp(\@TZ, \@TYC, $z));
  my $yoke = $i == $#TSL; $a = $YOKE_A if $yoke;
  my @loops = (ellipse(0, 0, $b, $a, 96));
  push @loops, [reverse @{ellipse(-$yc, 0, $CUT, $CUT, 48)}] if $z >= $CUTZ;
  push @cands, { name => "T".($i+1), label => "T".($i+1), group => 'torso', kind => 'slice', O => [0,$yc,$z], U => [0,1,0], V => [1,0,0],
                 loops => \@loops, D => [0,1,0], allow => { map { $_ => 1 } ('T', 'LL', 'RL', $yoke ? ('LA', 'RA') : ()) } };
}
# head plate and top ring
{
  my $rp = sqrt($HR**2 - ($ZP-$ZC)**2) + 0.03;
  push @cands, { name => 'HP', label => 'HP', group => 'head', kind => 'slice', O => [0,0,$ZP], U => [1,0,0], V => [0,1,0],
                 loops => [ellipse(0,0,$rp,$rp,120), [reverse @{ellipse(0,0,$SOCK/2,$SOCK/2,60)}]], D => [0,1,0],
                 allow => { T => 1, map { ("H$_" => 1) } 0 .. $NRIB-1 } };
  my $zt = $ZC + 2.25; my $rt = sqrt($HR**2 - 2.25**2) + 0.03;
  push @cands, { name => 'HR', label => 'HR', group => 'head', kind => 'slice', O => [0,0,$zt], U => [1,0,0], V => [0,1,0],
                 loops => [ellipse(0,0,$rt,$rt,120), [reverse @{ellipse(0,0,$RINGHOLE,$RINGHOLE,60)}]], D => [0,1,0],
                 allow => { map { ("H$_" => 1) } 0 .. $NRIB-1 } };
}
# limb slices: perpendicular to the limb axis, sized from the spine outline
sub limb_slices {
  my ($prefix, $x, $ctrl, $spineloop, $spacing, $kx, $cap, $group, $spine, $maxa) = @_;
  my ($P, $S) = axis_samples($ctrl, 30); my $tot = $S->[-1]; my @out; my $k = 0;
  for (my $s = $tot - 0.03; $s > 0.15; $s -= $spacing) {
    my $i = 0; $i++ while $i < $#$S - 1 && $S->[$i+1] < $s;
    my $f = ($s - $S->[$i]) / ($S->[$i+1] - $S->[$i]);
    my @p = map { $P->[$i][$_] + ($P->[$i+1][$_] - $P->[$i][$_])*$f } 0, 1;
    my ($ty, $tz) = ($P->[$i+1][0]-$P->[$i][0], $P->[$i+1][1]-$P->[$i][1]); my $l = sqrt($ty*$ty+$tz*$tz); ($ty, $tz) = ($ty/$l, $tz/$l);
    my @w = (-$tz, $ty); @w = map { -$_ } @w if $w[0] + $w[1] < 0;
    my $iv = line_intervals([$spineloop], \@p, \@w);
    my ($hit) = grep { $_->[0] <= 0 && $_->[1] >= 0 } @$iv; next unless $hit;
    my $a1 = ($hit->[1] - $hit->[0]) / 2; my $c = ($hit->[1] + $hit->[0]) / 2;
    if ($a1 > $maxa) { push @log, sprintf("skipped long slice on %s at s=%.2f", $spine, $s); next }
    my $a2 = $a1 * $kx; $a2 = $cap if $a2 > $cap;
    $k++;
    push @out, { name => "$prefix$k", label => "$prefix$k", group => $group, kind => 'slice',
                 O => [$x, $p[0] + $w[0]*$c, $p[1] + $w[1]*$c], U => [0, $w[0], $w[1]], V => [1,0,0],
                 loops => [ellipse(0, 0, $a1, $a2, 64)], D => [0,1,1], allow => { $spine => 1 } };
  }
  @out
}
for my $s (-1, 1) { my $side = $s < 0 ? 'L' : 'R';
  push @cands, limb_slices("${side}L", $s*$LEGX, \@LEGAX, $legloop, $LSP, 0.95, 0.75, "leg", "${side}L", 1.05);
  push @cands, limb_slices("${side}A", $s*$ARMX, [map { [$_->[0], $_->[1]] } @ARMAX], $armloop, $ASP, 1.0, 0.5, "arm", "${side}A", 0.6);
}

# ---- spine-vs-spine sanity check ----
for my $i (0 .. $#plates) { for my $j ($i+1 .. $#plates) {
  push @log, "WARNING spines $plates[$i]{name} and $plates[$j]{name} intersect" if overlaps($plates[$i], $plates[$j]);
} }
# ---- accept candidates ----
my @joints;
for my $c (@cands) {
  my $p = mkplate(%$c); pop @plates; delete $byname{$c->{name}};
  my $infl = inflated($p, 0.1); my (@bad, @good);
  for my $q (@plates) {
    if ($p->{allow}{$q->{name}}) { my @o = overlaps($p, $q); push @good, [$q, \@o] if @o }
    elsif (overlaps($p, $q, $infl)) { push @bad, $q->{name} }
  }
  if (@bad || !@good) { push @log, "dropped $p->{name}" . (@bad ? " (hits @bad)" : ' (touches nothing)'); next }
  push @plates, $p; $byname{$p->{name}} = $p;
  for my $g (@good) { my ($q, $o) = @$g;
    for my $seg (@$o) {
      my $D = $q->{radial} || $p->{D}; my $sg = dot($seg->{d}, $D) >= 0 ? 1 : -1;
      push @log, sprintf("short joint %s-%s %.2f", $p->{name}, $q->{name}, $seg->{hi}-$seg->{lo}) if $seg->{hi} - $seg->{lo} < 0.25;
      push @joints, { A => $p, B => $q, seg => $seg, sg => $sg };
    } }
}
if ($S != 1) {   # scale the accepted design and work out the joints again at the new size
  for my $p (@plates) { $p->{O} = vmul($p->{O}, $S); $p->{loops} = [map { [map { [$_->[0]*$S, $_->[1]*$S] } @$_] } @{$p->{loops}}] }
  my (@nj, %seen);
  for my $j (@joints) { next if $seen{"$j->{A}{name}|$j->{B}{name}"}++;
    for my $seg (overlaps($j->{A}, $j->{B})) { my $D = $j->{B}{radial} || $j->{A}{D};
      push @nj, { A => $j->{A}, B => $j->{B}, seg => $seg, sg => dot($seg->{d}, $D) >= 0 ? 1 : -1 } } }
  @joints = @nj;
}
for my $j (@joints) { $j->{A}{nj}++; $j->{B}{nj}++ }
for my $p (@plates) { push @log, "WARNING $p->{name} has no joints" unless $p->{nj} }

# ======================= notches =======================
sub ray_hit { my ($loops, $o, $e) = @_; my $best;
  for my $li (0 .. $#$loops) { my $L = $loops->[$li]; my $n = @$L;
    for my $i (0 .. $n-1) { my ($a, $b) = ($L->[$i], $L->[($i+1)%$n]);
      my ($ex, $ey) = ($b->[0]-$a->[0], $b->[1]-$a->[1]); my $den = $e->[0]*$ey - $e->[1]*$ex; next if abs($den) < 1e-12;
      my ($wx, $wy) = ($a->[0]-$o->[0], $a->[1]-$o->[1]);
      my $t = ($wx*$ey - $wy*$ex) / $den; my $u = ($wx*$e->[1] - $wy*$e->[0]) / $den;
      next if $t < 1e-6 || $u < 0 || $u > 1;
      $best = [$li, $i, $u, [$o->[0]+$e->[0]*$t, $o->[1]+$e->[1]*$t], $t] if !$best || $t < $best->[4];
    } }
  $best }
sub notch {   # cut a slot of width $t from 2-D point S toward E (E lies on the boundary)
  my ($p, $S, $E, $t, $why) = @_;
  my @e = ($E->[0]-$S->[0], $E->[1]-$S->[1]); my $l = sqrt($e[0]**2 + $e[1]**2); @e = ($e[0]/$l, $e[1]/$l);
  my @q = (-$e[1], $e[0]);
  my $S1 = [$S->[0] + $q[0]*$t/2, $S->[1] + $q[1]*$t/2]; my $S2 = [$S->[0] - $q[0]*$t/2, $S->[1] - $q[1]*$t/2];
  my $h1 = ray_hit($p->{cut}, $S1, \@e); my $h2 = ray_hit($p->{cut}, $S2, \@e);
  if (!$h1 || !$h2 || $h1->[0] != $h2->[0]) { push @log, "NOTCH FAILED on $p->{name} (" . ($why||"") . sprintf(") S=%.3f,%.3f E=%.3f,%.3f h1=%s h2=%s", @$S, @$E, $h1 ? "y" : "n", $h2 ? "y" : "n"); return }
  my $L = $p->{cut}[$h1->[0]]; my $n = @$L;
  my $pos1 = $h1->[1] + $h1->[2]; my $pos2 = $h2->[1] + $h2->[2];
  my $fw = $pos2 - $pos1; $fw += $n while $fw < 0;
  ($h1, $h2, $S1, $S2) = ($h2, $h1, $S2, $S1) if $fw > $n/2;
  my ($e1, $e2) = ($h1->[1], $h2->[1]);
  my $removed = ($e2 - $e1) % $n; my @new;
  for my $k (0 .. $n - $removed - 1) { push @new, $L->[($e2 + 1 + $k) % $n] }
  push @new, $h1->[3], $S1, $S2, $h2->[3];
  $p->{cut}[$h1->[0]] = \@new;
}
sub apply_joints { my ($t) = @_;
  $_->{cut} = [map { [map { [@$_] } @$_] } @{$_->{loops}}] for @plates;
  for my $j (@joints) { my $s = $j->{seg}; my $m = ($s->{lo} + $s->{hi}) / 2;
    # A gets the slot on the +sg side, B on the -sg side
    for my $which ([$j->{A}, $j->{sg}, $s->{ia}], [$j->{B}, -$j->{sg}, $s->{ib}]) {
      my ($p, $sg, $iv) = @$which; my $end = $sg > 0 ? $iv->[1] : $iv->[0];
      my ($q0, $w) = plate_line($p, $s->{p0}, $s->{d});
      notch($p, [$q0->[0]+$w->[0]*$m, $q0->[1]+$w->[1]*$m], [$q0->[0]+$w->[0]*$end, $q0->[1]+$w->[1]*$end], $t, "$j->{A}{name}-$j->{B}{name} seg " . sprintf("%.3f..%.3f", $s->{lo}, $s->{hi}));
    } }
}

# ======================= labels (single-stroke font, scored) =======================
my %G = (
  0 => [[[0,0],[0.6,0],[0.6,1],[0,1],[0,0]]], 1 => [[[0.3,0],[0.3,1]],[[0.1,0.8],[0.3,1]]],
  2 => [[[0,1],[0.6,1],[0.6,0.5],[0,0.5],[0,0],[0.6,0]]], 3 => [[[0,1],[0.6,1],[0.6,0],[0,0]],[[0,0.5],[0.6,0.5]]],
  4 => [[[0,1],[0,0.5],[0.6,0.5]],[[0.6,1],[0.6,0]]], 5 => [[[0.6,1],[0,1],[0,0.5],[0.6,0.5],[0.6,0],[0,0]]],
  6 => [[[0.6,1],[0,1],[0,0],[0.6,0],[0.6,0.5],[0,0.5]]], 7 => [[[0,1],[0.6,1],[0.6,0]]],
  8 => [[[0,0],[0.6,0],[0.6,1],[0,1],[0,0]],[[0,0.5],[0.6,0.5]]], 9 => [[[0.6,0.5],[0,0.5],[0,1],[0.6,1],[0.6,0],[0,0]]],
  L => [[[0,1],[0,0],[0.6,0]]], R => [[[0,0],[0,1],[0.6,1],[0.6,0.5],[0,0.5],[0.6,0]]],
  A => [[[0,0],[0.3,1],[0.6,0]],[[0.15,0.5],[0.45,0.5]]], T => [[[0,1],[0.6,1]],[[0.3,1],[0.3,0]]],
  H => [[[0,0],[0,1]],[[0.6,0],[0.6,1]],[[0,0.5],[0.6,0.5]]], P => [[[0,0],[0,1],[0.6,1],[0.6,0.5],[0,0.5]]],
);
sub text_strokes { my ($s, $cx, $cy, $h) = @_; my @c = split //, $s; my $adv = 0.95*$h; my $w = $adv*@c - 0.35*$h; my @o;
  for my $i (0 .. $#c) { for my $st (@{$G{$c[$i]}}) { push @o, [map { [$cx - $w/2 + $i*$adv + $_->[0]*$h, $cy - $h/2 + $_->[1]*$h] } @$st] } } \@o }
sub inside { my ($loops, $x, $y) = @_; my $c = 0;
  for my $L (@$loops) { my $n = @$L; for my $i (0 .. $n-1) { my ($a, $b) = ($L->[$i], $L->[($i+1)%$n]);
    $c ^= 1 if (($a->[1] > $y) != ($b->[1] > $y)) && $x < $a->[0] + ($y-$a->[1])*($b->[0]-$a->[0])/($b->[1]-$a->[1]) } } $c }
sub clearance { my ($loops, $x, $y) = @_; my $m = 1e9;
  for my $L (@$loops) { my $n = @$L; for my $i (0 .. $n-1) { my ($a, $b) = ($L->[$i], $L->[($i+1)%$n]);
    my ($dx, $dy) = ($b->[0]-$a->[0], $b->[1]-$a->[1]); my $l2 = $dx*$dx + $dy*$dy || 1e-12;
    my $t = (($x-$a->[0])*$dx + ($y-$a->[1])*$dy) / $l2; $t = 0 if $t < 0; $t = 1 if $t > 1;
    my $d = ($x-$a->[0]-$t*$dx)**2 + ($y-$a->[1]-$t*$dy)**2; $m = $d if $d < $m } } sqrt($m) }
sub place_label { my ($p) = @_; my $loops = $p->{cut};
  my @xs = map { $_->[0] } @{$loops->[0]}; my @ys = map { $_->[1] } @{$loops->[0]};
  my ($x0, $x1, $y0, $y1) = ((sort { $a <=> $b } @xs)[0], (sort { $b <=> $a } @xs)[0], (sort { $a <=> $b } @ys)[0], (sort { $b <=> $a } @ys)[0]);
  my $st = ($x1-$x0 < $y1-$y0 ? $x1-$x0 : $y1-$y0) / 25; $st = 0.03 if $st < 0.03; my @best = (0, 0, -1);
  for (my $x = $x0; $x <= $x1; $x += $st) { for (my $y = $y0; $y <= $y1; $y += $st) {
    next unless inside($loops, $x, $y); my $c = clearance($loops, $x, $y); @best = ($x, $y, $c) if $c > $best[2] } }
  (my $short = $p->{label}) =~ s/^[A-Z]+(?=\d)//;    # tiny pieces fall back to just their number
  for my $lab ($p->{label}, $short ne $p->{label} ? $short : ()) { my $n = length $lab;
    for my $h (0.14, 0.11, 0.08) { my $hw = (0.95*$h*$n - 0.35*$h)/2;
      if (sqrt($hw*$hw + ($h/2)**2) + 0.03 < $best[2]) { $p->{lpos} = [@best[0, 1], $h]; $p->{label} = $lab; return } } }
  push @log, "no room for label on $p->{name}";
}

# ======================= packing =======================
sub rot { my ($pts, $c, $s) = @_; [map { [$_->[0]*$c - $_->[1]*$s, $_->[0]*$s + $_->[1]*$c] } @$pts] }
sub bbox { my @x = map { $_->[0] } @_; my @y = map { $_->[1] } @_; my ($a, $b, $c, $d) = ($x[0], $x[0], $y[0], $y[0]);
  for (@x) { $a = $_ if $_ < $a; $b = $_ if $_ > $b } for (@y) { $c = $_ if $_ < $c; $d = $_ if $_ > $d } ($a, $b, $c, $d) }
sub pack_pieces { my ($pieces, $sheetlist, $state) = @_; $sheetlist ||= \@SHEETS; my $GAP = 0.1; my $M = 0.15;
  for my $pc (@$pieces) {   # choose rotation with the smallest bounding box
    my @all = map { @$_ } map { @{$_->{loops}} } @{$pc->{shapes}}; my $best;
    for (my $ang = 0; $ang < 180; $ang += 5) { my $r = $ang*$PI/180;
      my ($a, $b, $c, $d) = bbox(@{rot(\@all, cos $r, sin $r)}); my ($w, $h) = ($b-$a, $d-$c);
      ($w, $h, $r) = ($h, $w, $r + $PI/2) if $h > $w;
      $best = [$r, $w, $h] if !$best || $w*$h < $best->[1]*$best->[2] - 1e-6 }
    @$pc{qw(ang w h)} = @$best }
  my @sheets = $state ? @$state : map { { W => $_->[0], H => $_->[1], shelves => [], used => $M, items => [] } } @$sheetlist;
  PIECE: for my $pc (sort { $b->{h} <=> $a->{h} } @$pieces) {
    for my $sh (@sheets) {
      for my $o ([0, $pc->{w}, $pc->{h}], [$PI/2, $pc->{h}, $pc->{w}]) { my ($extra, $w, $h) = @$o;
        for my $sf (@{$sh->{shelves}}) { if ($h <= $sf->{h} + 1e-9 && $sf->{x} + $w <= $sh->{W} - $M) {
          push @{$sh->{items}}, [$pc, $pc->{ang} + $extra, $sf->{x}, $sf->{y}]; $sf->{x} += $w + $GAP; next PIECE } } }
      for my $o ([0, $pc->{w}, $pc->{h}], [$PI/2, $pc->{h}, $pc->{w}]) { my ($extra, $w, $h) = @$o;
        if ($sh->{used} + $h <= $sh->{H} - $M && $w <= $sh->{W} - 2*$M) {
          push @{$sh->{shelves}}, { y => $sh->{used}, h => $h, x => $M + $w + $GAP };
          push @{$sh->{items}}, [$pc, $pc->{ang} + $extra, $M, $sh->{used}]; $sh->{used} += $h + $GAP; next PIECE } }
    }
    die "Could not fit piece $pc->{name}\n";
  }
  grep { @{$_->{items}} } @sheets }

# ======================= main =======================
sub write_sheet { my ($file, $sh) = @_; my $body = '';
  for my $it (@{$sh->{items}}) { my ($pc, $ang, $x, $y) = @$it; my ($c, $s) = (cos $ang, sin $ang);
    my @all = map { @$_ } map { @{$_->{loops}} } @{$pc->{shapes}}; my ($a, undef, $cc) = bbox(@{rot(\@all, $c, $s)});
    for my $shp (@{$pc->{shapes}}) {
      for my $L (@{$shp->{loops}}) { my $r = rot($L, $c, $s);   # red = CUT
        $body .= '<path stroke="#ff0000" stroke-width="0.01" fill="none" d="M' . join(' L', map { f4($_->[0]-$a+$x) . ',' . f4($_->[1]-$cc+$y) } @$r) . " Z\"/>\n" }
      for my $L (@{$shp->{strokes}}) { my $r = rot($L, $c, $s);  # blue = SCORE (open single-line strokes, never closed shapes)
        $body .= '<path stroke="#0000ff" stroke-width="0.01" fill="none" d="M' . join(' L', map { f4($_->[0]-$a+$x) . ',' . f4($_->[1]-$cc+$y) } @$r) . "\"/>\n" }
    } }
  open my $fh, '>', $file or die; print $fh qq{<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="$sh->{W}in" height="$sh->{H}in" viewBox="0 0 $sh->{W} $sh->{H}">\n$body</svg>\n}; close $fh;
}
sub manifest { my ($sh) = @_; join(' ', map { $_->[0]{label} } @{$sh->{items}}) }
my $LABELFIT = 0.108; apply_joints($LABELFIT); place_label($_) for @plates;
mkdir $SPARE unless -d $SPARE;
my ($summary, $man) = ('', '');
for my $fit (@FITS) { my ($fname, $t) = @$fit;
  apply_joints($t);
  my @pieces; my @ribs; my (%shape, %lab);
  for my $p (@plates) {
    my $shape = { loops => [map { [map { [$_->[0], -$_->[1]] } @$_] } @{$p->{cut}}],
                  strokes => $p->{lpos} ? [map { [map { [$_->[0], -$_->[1]] } @$_] } @{text_strokes($p->{label}, @{$p->{lpos}})}] : [] };
    $shape{$p->{name}} = $shape; $lab{$p->{name}} = $p->{label};
    if ($p->{kind} eq 'rib') { push @ribs, $shape } else { push @pieces, { name => $p->{name}, label => $p->{label}, shapes => [$shape] } }
  }
  { # nest the head ribs like stacked parentheses
    my $Ri = $HR - $HW; my $del = 0;
    for (my $v = $ZP - $ZC - 0.3; $v <= $VHI; $v += 0.01) { my $g = sqrt($HR**2 - $v*$v) - sqrt($Ri**2 - $v*$v); $del = $g if $g > $del }
    $del = $del * $S + 0.1; my $k = 0;
    for my $sh (@ribs) { my $o = $k++ * $del;
      $_ = [map { [$_->[0] + $o, $_->[1]] } @$_] for @{$sh->{loops}}, @{$sh->{strokes}} }
    push @pieces, { name => 'head ribs', label => 'H(x8)', shapes => \@ribs };
  }
  my @sheets = pack_pieces(\@pieces);
  my $dir = "$OUT/$fname"; mkdir $dir unless -d $dir; unlink glob("$dir/*.svg");
  my $si = 0;
  for (@sheets) { $si++; write_sheet(sprintf("%s/sheet%d_%sx%s.svg", $dir, $si, $_->{W}, $_->{H}), $_); $man .= "sheet$si: " . manifest($_) . "\n" if $fname eq 'fit2' }
  $summary .= sprintf("%s: %d sheets (%s)\n", $fname, scalar @sheets, join(', ', map { "$_->{W}x$_->{H}" } @sheets));
  # ---- spares (left and right limb slices are identical, so one set covers both sides) ----
  my $mk = sub { { name => "spare $_[0]", label => $lab{$_[0]}, shapes => [$shape{$_[0]}] } };
  my %area = map { my @b = bbox(map { @$_ } @{$shape{$_}{loops}}); ($_ => ($b[1]-$b[0])*($b[3]-$b[2])) } grep { /^(LA|LL)\d+$/ } keys %shape;
  my (@sp, @ss); my $sdir = "$SPARE/$fname"; mkdir $sdir unless -d $sdir;
  my $prefix = $MODE eq 'mini' ? 'mini_buddy_spares' : 'main_lamp_spares';
  if ($MODE eq 'full') {   # every arm slice, then as many leg slices as fit on one 5.25" square
    @sp = map { $mk->($_) } sort grep { /^LA\d+$/ } keys %shape; @ss = pack_pieces(\@sp, \@SPARE_SHEETS);
    for my $n (sort { $area{$a} <=> $area{$b} } grep { /^LL/ } keys %area) {
      my @try = (@sp, $mk->($n)); my @r = eval { pack_pieces(\@try, \@SPARE_SHEETS) }; if (@r) { @sp = @try; @ss = @r } }
  } else {                 # every leg slice once and every arm slice twice
    @sp = map { $mk->($_) } (sort(keys %area), sort grep { /^LA/ } keys %area);
    @ss = pack_pieces(\@sp, [map { [5.25, 5.25] } 1 .. 3]);
  }
  unlink glob("$sdir/$prefix*.svg"); my $k = 0;
  for (@ss) { $k++; write_sheet(sprintf("%s/%s%s_%sx%s.svg", $sdir, $prefix, @ss > 1 ? "_$k" : '', $_->{W}, $_->{H}), $_);
              $man .= "$prefix" . (@ss > 1 ? "_$k" : '') . ": " . manifest($_) . "\n" if $fname eq 'fit2' }
  $summary .= sprintf("   + %s: %d sheet(s), %d pieces\n", $prefix, scalar @ss, scalar @sp);
}

# ======================= fit test (cut + score sample) =======================
if ($MODE eq 'full') {
  my ($cw, $ch, $ox, $oy, $dp) = (5.0, 1.3, 0.2, 0.2, 0.6); my $d = "M$ox,$oy "; my $body = '';
  for my $i (1 .. 4) { my $s = $FITS[$i-1][1]; my $sx = $ox + $i*$cw/5;
    $d .= join(' ', map { "L" . f4($_->[0]) . "," . f4($_->[1]) } [$sx-$s/2,$oy], [$sx-$s/2,$oy+$dp], [$sx+$s/2,$oy+$dp], [$sx+$s/2,$oy]) . ' ' }
  $d .= "L" . f4($ox+$cw) . ",$oy L" . f4($ox+$cw) . "," . f4($oy+$ch) . " L$ox," . f4($oy+$ch) . " Z";
  $body .= qq{<path stroke="#ff0000" stroke-width="0.01" fill="none" d="$d"/>\n};
  for my $i (1 .. 4) { my $sx = $ox + $i*$cw/5;
    for my $j (0 .. $i-1) { $body .= sprintf(qq{<circle stroke="#ff0000" stroke-width="0.01" fill="none" cx="%s" cy="%s" r="0.04"/>\n}, f4($sx + ($j - ($i-1)/2)*0.16), f4($oy + 0.95)) } }
  $body .= sprintf(qq{<rect stroke="#ff0000" stroke-width="0.01" fill="none" x="%s" y="%s" width="1.5" height="0.8"/>\n}, $ox, f4($oy+$ch+0.2));
  for my $smp (['LL3', 0.6, $oy + 1.0], ['T10', $ox + 0.75, $oy + $ch + 0.6]) {   # score samples (flip y: SVG y points down)
    my ($txt, $cx, $cy) = @$smp;
    for my $L (@{text_strokes($txt, $cx, $cy, 0.14)}) {
      $body .= '<path stroke="#0000ff" stroke-width="0.01" fill="none" d="M' . join(' L', map { f4($_->[0]) . ',' . f4(2*$cy - $_->[1]) } @$L) . "\"/>\n" } }
  my ($W, $H) = ($cw + 0.4, $ch + 1.4);
  open my $fh, '>', '0_CUT_FIRST_fit_test.svg' or die;
  print $fh qq{<?xml version="1.0" encoding="UTF-8"?>\n<svg xmlns="http://www.w3.org/2000/svg" width="${W}in" height="${H}in" viewBox="0 0 $W $H">\n$body</svg>\n}; close $fh;
}

# ======================= 3-D preview =======================
apply_joints($LABELFIT);
my @js;
for my $p (@plates) {
  my @loops = map { my $L = $_; '[' . join(',', map { my $q = to3d($p, $_); '[' . join(',', map { f4($_) } @$q) . ']' } @$L) . ']' } @{$p->{cut}};
  push @js, sprintf('{"n":"%s","g":"%s","l":[%s]}', $p->{label}, $p->{group}, join(',', @loops));
}
my $bulb = $MODE eq 'mini' ? 'null' : '[0,0,' . f4($ZC*$S) . ']';
my $model = "window.MODEL={scale:$S,bulb:$bulb,plates:[" . join(",\n", @js) . "]};\n";
{ open my $tf, "<", "preview_template.html" or die; local $/; my $tpl = <$tf>; close $tf;
  $tpl =~ s{<script src="model.js"></script>}{<script>$model</script>};
  $tpl =~ s{Seated figure lamp: 3D preview}{Mini buddy (60%, unlit): 3D preview}g if $MODE eq 'mini';
  open my $jf, ">", "$OUT/preview_3d.html" or die; print $jf $tpl; close $jf; }

my %cnt; $cnt{$_->{group}}++ for @plates;
print "Mode $MODE. Pieces: ", scalar(@plates), " (", join(', ', map { "$_ $cnt{$_}" } sort keys %cnt), "), joints: ", scalar(@joints), "\n";
print "$_\n" for grep { !/^(skipped|dropped)/ } @log;
print $summary;
if (my $mf = $ENV{MANIFEST}) { open my $m, '>', $mf or die; print $m $man; close $m }
