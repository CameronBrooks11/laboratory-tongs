// Print-in-place laboratory tongs; units mm.
// Two arms joined by a captive double-cone pin, printed flat and slightly open.
// Pivot at the origin, bed at z = 0.

/* [Output] */
part = "print"; // [print,pin_arm,socket_arm,hinge_section]
// Socket arm is turned open by this much so the arms' side faces print apart
print_open_angle = 5;

/* [Print-in-place] */
// Gap normal to every hinge face
clearance = 0.35;
// Gap between the jaws' inner faces when closed
jaw_gap = 0.6;
top_chamfer = 1.0;
// Small 45 deg bottom chamfer against elephant's foot
bottom_chamfer = 0.4;

/* [Body] */
thickness = 10;
jaw_length = 80; // pivot to start of the angled tip
jaw_width = 4;
grip_d = 17.8; // round hole formed by the two jaws when closed
grip_x = 54.2; // pivot to grip-hole centre
grip_ring = 4; // ring wall around the grip hole
loop_center = [57, -14.3];
loop_outer = [36, 28];
loop_inner = [28, 20];
handle_width = 4;

/* [Tip] */
tip_run = 12.5; // length of the 45 deg upturned tip
tip_height = 6.8; // tip section height at its end

/* [Hinge] */
hub_d = 13;
pin_neck_d = 5;
pin_lip = 1.5; // radial capture of the pin's bottom bulb
pin_neck_h = 1.5;

/* [Hidden] */
$fn = 64;
tip_overlap = 2; // tip starts this far inside the plate, past its rounded end
// Jaw outer edge between hub and grip ring, and between grip ring and tip.
// Traced from the first version of this design.
jaw_outer_near = [[0, 3.8], [-16, 3.8], [-25, 4.8], [-30, 5.8], [-36.7, 7.4]];
jaw_outer_far = [
    [-70, 5.8],
    [-73.4, 4.87],
    [-jaw_length + tip_overlap, jaw_width + jaw_gap / 2],
    [-jaw_length, jaw_width + jaw_gap / 2],
];
// Handle beam centreline [x, y], hub to loop; the last point sits mid-wall in the loop
handle_path = [[0, -2.2], [15, -5.35], [28, -6.15], [47, -4.9]];
handle_fillet = 3; // radius blending the beam into the loop

hub_r = hub_d / 2;
rn = pin_neck_d / 2;
rb = rn + pin_lip;
z_neck = pin_lip + pin_neck_h; // top of the neck, start of the 45 deg flare
big = 1000;

// ---------- outline (pin arm; the socket arm is its mirror) ----------
module jaw_2d() {
    intersection() {
        translate([-big, jaw_gap / 2]) square(big);
        difference() {
            union() {
                polygon(concat(jaw_outer_near, [[-jaw_length, -1], [0, -1]]));
                polygon(concat(jaw_outer_far, [[-jaw_length, -1], [-70, -1]]));
                hull() {
                    translate([-grip_x, 0]) circle(d=grip_d + 2 * grip_ring);
                    polygon([jaw_outer_near[len(jaw_outer_near) - 1], jaw_outer_far[0], [-70, 0], [-36.7, 0]]);
                }
            }
            translate([-grip_x, 0]) circle(d=grip_d);
        }
    }
}
module handle_2d() {
    offset(r=-handle_fillet) offset(r=handle_fillet) {
            for (i = [0:len(handle_path) - 2])
                hull() {
                    translate(handle_path[i]) circle(d=handle_width);
                    translate(handle_path[i + 1]) circle(d=handle_width);
                }
            difference() {
                translate(loop_center) scale(loop_outer / 2) circle(1);
                translate(loop_center) scale(loop_inner / 2) circle(1);
            }
        }
}
module outline_2d() { circle(r=hub_r); jaw_2d(); handle_2d(); }

// ---------- arm blank ----------
// Chamfered extrusion: shrunken prism swept by a double-frustum.
module plate() {
    assert(top_chamfer > 0 && bottom_chamfer > 0, "chamfers must be > 0");
    s = max(top_chamfer, bottom_chamfer);
    minkowski() {
        translate([0, 0, bottom_chamfer])
            linear_extrude(thickness - top_chamfer - bottom_chamfer) offset(delta=-s, chamfer=true) outline_2d();
        hull() {
            translate([0, 0, -bottom_chamfer]) cylinder(h=bottom_chamfer, r1=s - bottom_chamfer, r2=s, $fn=16);
            cylinder(h=top_chamfer, r1=s, r2=s - top_chamfer, $fn=16);
        }
    }
}
// Jaw cross-section with the plate's own chamfers, so tip and plate meet flush.
module tip_section(x, z0, h, inset = 0) {
    u0 = jaw_gap / 2;
    u1 = u0 + jaw_width;
    v1 = z0 + h;
    translate([x, 0, 0]) rotate([90, 0, 90]) linear_extrude(0.01) offset(delta=-inset)
                    polygon(
                        [
                            [u0 + bottom_chamfer, z0],
                            [u1 - bottom_chamfer, z0],
                            [u1, z0 + bottom_chamfer],
                            [u1, v1 - top_chamfer],
                            [u1 - top_chamfer, v1],
                            [u0 + top_chamfer, v1],
                            [u0, v1 - top_chamfer],
                            [u0, z0 + bottom_chamfer],
                        ]
                    );
}
// Upturned tip: underside rises at 45 deg so it prints without support.
module tip() {
    x0 = -jaw_length;
    x1 = x0 - tip_run;
    cap = 0.9; // end bevel; inset equals run so the underside stays at 45 deg
    hull() {
        tip_section(x0 + tip_overlap, 0, thickness);
        tip_section(x0, 0, thickness);
        tip_section(x1, tip_run, tip_height);
        tip_section(x1 - cap, tip_run, tip_height, cap);
    }
}
module arm_blank() { plate(); tip(); }

// ---------- hinge, as r-z profiles ----------
// Pin arm keeps everything above this surface inside r < hub_r + clearance:
// bulb on the bed, 45 deg in to the neck, neck, 45 deg flare out past the hub.
module pin_arm_cut_2d() {
    ro = hub_r + clearance;
    polygon(
        [
            [0, -1],
            [ro, -1],
            [ro, z_neck + ro - rn],
            [rn, z_neck],
            [rn, pin_lip],
            [rb, 0],
            [0, 0],
        ]
    );
}
// Socket arm loses the pin arm's hub region grown by the clearance.
module socket_arm_cut_2d() {
    intersection() {
        offset(r=clearance) polygon(
                [
                    [0, -1],
                    [rb + 1, -1],
                    [rn, pin_lip],
                    [rn, z_neck],
                    [hub_r, z_neck + hub_r - rn],
                    [hub_r, thickness + 1],
                    [0, thickness + 1],
                ]
            );
        square(big);
    }
}

module pin_arm() {
    render() difference() { arm_blank(); rotate_extrude() pin_arm_cut_2d(); }
}
module socket_arm() {
    render() difference() { mirror([0, 1, 0]) arm_blank(); rotate_extrude() socket_arm_cut_2d(); }
}

if (part == "print") {
    color("orange") pin_arm();
    color("lightblue") rotate([0, 0, print_open_angle]) socket_arm();
} else if (part == "pin_arm")
    pin_arm();
else if (part == "socket_arm")
    socket_arm();
else if (part == "hinge_section")
    intersection() {
        union() { color("orange") pin_arm(); color("lightblue") socket_arm(); }
        translate([-big / 2, 0, -1]) cube([big, big, big]);
    }
