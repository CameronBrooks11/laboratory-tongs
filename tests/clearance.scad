// Checks the arms stay apart; `just test` runs it, and an empty result passes.
// grow = 0: the two arms in 3D, the socket arm turned `ang` degrees open.
// grow > 0: the hinge in 2D, a slice through the pivot square to the jaws,
// with the socket arm's slice grown by `grow` mm. The hinge is round, so one
// slice stands for all of it.

use <../laboratory-tongs.scad>

$fn = 64; // `use` does not carry the design's $fn

ang = 0;
grow = 0;

module hinge_slice() projection(cut=true) rotate([0, 90, 0]) children();

if (grow > 0)
    intersection() {
        hinge_slice() pin_arm();
        offset(r=grow) hinge_slice() socket_arm();
    }
else
    intersection() {
        pin_arm();
        rotate([0, 0, ang]) socket_arm();
    }
