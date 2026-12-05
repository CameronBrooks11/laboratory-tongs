// The hinge in 2D: a slice through the pivot square to the jaws, with the
// socket arm's slice grown by `grow` mm and intersected with the pin arm's.
// `just test` runs it: an empty result means the gap is at least `grow`.
// The hinge is round, so one slice stands for all of it. The result is
// extruded so an empty one reads the same as in the 3D checks.

use <../laboratory-tongs.scad>

$fn = 64; // `use` does not carry the design's $fn

grow = 0.33;

linear_extrude(1) intersection() {
        projection(cut=true) rotate([0, 90, 0]) pin_arm();
        offset(r=grow) projection(cut=true) rotate([0, 90, 0]) socket_arm();
    }
