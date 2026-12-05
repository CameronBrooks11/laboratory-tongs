// The pin arm intersected with the socket arm turned `ang` degrees open.
// `just test` runs it: an empty result means the arms do not overlap.

use <../laboratory-tongs.scad>

$fn = 64; // `use` does not carry the design's $fn

ang = 0;

intersection() {
    pin_arm();
    rotate([0, 0, ang]) socket_arm();
}
