// Julelys enclosure: Raspberry Pi 4 + Julelys HAT v4 + 30 mm fan
//
// Coordinates follow the Pi 4 mechanical drawing: origin at the Pi board's
// lower-left corner, x along the 85 mm edge, y along the 56 mm edge, the GPIO
// header along the top (y = 56) and USB-C / micro-HDMI / audio along the bottom
// (y = 0). The HAT (65 x 56 mm, KiCad origin top-left, y down) maps as
// X = hat_x, Y = 56 - hat_y. Its holes coincide with the Pi's.
//
// Render one part:  openscad -D 'part="base"' -o base.stl julelys_pi4_hat_case.scad
// part = "assembly" (preview with dummy boards), "base", "lid", "spacer"

part = "assembly";

$fn = 40;
eps = 0.01;

// ---- printer / fit (FDM, 0.4 mm nozzle, 0.2 mm layers) ---------------------
// Base prints floor down, lid prints top down: no supports needed. Holes in
// the walls are teardrops or vertical slots, wall openings have flat tops
// short enough to bridge, and the screw recesses in the floor use a two-layer
// bridge so the first layer over them prints in the air without sagging.
wall   = 2.0;    // side walls (5 perimeters)
floor_t = 2.0;   // bottom
lid_t  = 2.0;    // lid plate
gap    = 0.8;    // clearance between boards and walls
fit    = 0.35;   // lid lip clearance per side
chamfer = 0.6;   // bed-side edge chamfer, hides elephant foot
layer  = 0.2;    // for the bridge layers over the screw recesses

// ---- boards ----------------------------------------------------------------
pi_l = 85;  pi_w = 56;  pcb_t = 1.4;
hat_l = 65; hat_t = 1.6;
holes = [[3.5, 3.5], [61.5, 3.5], [3.5, 52.5], [61.5, 52.5]];

standoff_h = 4;            // floor to Pi underside (microSD needs ~2 mm)
hat_spacing = 11;          // Pi top to HAT underside (2x20 socket on Pi header)

pi_z  = floor_t + standoff_h;            // Pi underside
pi_top = pi_z + pcb_t;
hat_z = pi_top + hat_spacing;            // HAT underside
hat_top = hat_z + hat_t;

// ---- fan (30 x 30 x 7, M2.5 holes 24 mm apart) -----------------------------
fan_s = 30; fan_h = 7; fan_hole_d = 24; fan_screw = 3.0;
// The fan stands against the inside of the GPIO-side wall (y = top) and blows
// in across the boards. It sits right of the 2x20 header and socket, which
// form a plastic wall along that edge and would block the air under the HAT.
fan_x  = 64;               // centre along the wall, Pi x (fan spans 49..79)
fan_z0 = 2.5;              // fan bottom above the floor underside
fan_cz = fan_z0 + fan_s / 2;
fan_room = fan_h + 3;      // fan + nuts between the fan and the board edge

// ---- box -------------------------------------------------------------------
in_x0 = -gap;              // inner box, Pi coordinates
in_x1 = pi_l + 1.5;        // USB/Ethernet stick out ~2 mm; their openings take the rest
in_y0 = -gap;
in_y1 = pi_w + gap + fan_room;
in_h  = 31;                // floor top to lid underside (AK300 + plugs, 30 mm fan)

out_x0 = in_x0 - wall; out_x1 = in_x1 + wall;
out_y0 = in_y0 - wall; out_y1 = in_y1 + wall;
box_h  = floor_t + in_h;   // base height; the lid sits on top
corner_r = 3;

// The boards hold the box together: no screw posts in the box.
// Per mounting hole two M2.5 x 11 mm male-female hex spacers, male end up:
//   screw from below through the floor and the Pi into the lower spacer,
//   its male end through the HAT, the upper spacer screwed onto it (clamps
//   the HAT), its male end through the lid, and a nut on top.
spacer_l   = 11;
spacer_top = hat_top + spacer_l;        // top of the upper spacer
lid_boss_h = box_h - spacer_top;        // boss under the lid down onto the spacer
m25_clear  = 3.0;                       // printed holes come out undersize
screw_head_d = 5.6; screw_head_h = 2.0; // M2.5 pan head, recessed into the floor

// ---- helpers ---------------------------------------------------------------
module rbox(x0, y0, x1, y1, h, r = corner_r) {
    translate([x0, y0, 0]) linear_extrude(h)
        offset(r) offset(-r) square([x1 - x0, y1 - y0]);
}

// Same, with the bed-side edge chamfered (bed at z = 0, or at z = h if top)
module rbox_ch(x0, y0, x1, y1, h, top = false, r = corner_r, c = chamfer) {
    hull() {
        translate([0, 0, top ? 0 : c]) rbox(x0, y0, x1, y1, h - c, r);
        translate([0, 0, top ? h - eps : 0]) rbox(x0 + c, y0 + c, x1 - c, y1 - c, eps, r - c);
    }
}

// Teardrop (2D) with the point towards +y: a round hole in a wall that
// prints without support once +y is turned upwards.
module teardrop(d) {
    hull() { circle(d = d); rotate(45) square(d / 2); }
}

// Cut through the bottom wall (y = 0 side): centre x, width, z from-to
module cut_bottom(cx, w, z0, z1) {
    translate([cx - w / 2, out_y0 - 1, z0]) cube([w, wall + gap + 2, z1 - z0]);
}
// Cut through the right wall (x = 85 side): centre y, width, z from-to
module cut_right(cy, w, z0, z1) {
    translate([in_x1 - 1, cy - w / 2, z0]) cube([wall + 2, w, z1 - z0]);
}
// Cut through the left wall (x = 0 side)
module cut_left(cy, w, z0, z1) {
    translate([out_x0 - 1, cy - w / 2, z0]) cube([wall + gap + 2, w, z1 - z0]);
}

module vent_slots(x0, x1, y, n, len, w = 2) {
    step = (x1 - x0) / n;
    for (i = [0 : n - 1]) translate([x0 + i * step + step / 2 - w / 2, y, 0]) cube([w, len, 50]);
}

// Fan grille (2D): vertical slots inside the fan's circle. In the printed
// wall the slots stand upright, so each only bridges its 2 mm width.
module fan_grille() {
    intersection() {
        circle(d = 28);
        for (i = [-4 : 4]) translate([i * 3.2 - 1, -15]) square([2, 30]);
    }
}

// ---- base ------------------------------------------------------------------
module base() {
    difference() {
        union() {
            difference() {
                rbox_ch(out_x0, out_y0, out_x1, out_y1, box_h);
                translate([0, 0, floor_t]) rbox(in_x0, in_y0, in_x1, in_y1, box_h, corner_r - wall);
            }
            // Pi standoffs
            for (h = holes) translate([h[0], h[1], 0]) cylinder(d = 6, h = pi_z);
        }
        // M2.5 from below through the standoff and the Pi into the lower spacer,
        // the head recessed into the floor
        for (h = holes) translate([h[0], h[1], -1]) {
            cylinder(d = m25_clear, h = pi_z + 2);
            cylinder(d = screw_head_d, h = 1 + screw_head_h);
            // bridge over the recess: one layer as a slot, the next square
            translate([-m25_clear / 2, -screw_head_d / 2, 1 + screw_head_h - eps]) cube([m25_clear, screw_head_d, layer + eps]);
            translate([-m25_clear / 2, -m25_clear / 2, 1 + screw_head_h]) cube([m25_clear, m25_clear, 2 * layer]);
        }

        // --- Pi bottom edge (y = 0): USB-C, 2x micro-HDMI, audio (plug-sized openings)
        cut_bottom(11.2, 12, pi_top - 1.5, pi_top + 6.5);     // USB-C power
        cut_bottom(26.0, 11, pi_top - 1.5, pi_top + 6.5);     // micro-HDMI 0
        cut_bottom(39.5, 11, pi_top - 1.5, pi_top + 6.5);     // micro-HDMI 1
        translate([54.0, out_y0 - 1, pi_top + 3]) rotate([-90, 0, 0]) mirror([0, 1]) linear_extrude(wall + gap + 2) teardrop(7.5);  // audio

        // --- Pi right edge (x = 85): USB 2.0, USB 3.0, Ethernet
        cut_right(9.0,   15.5, pi_top - 0.5, pi_top + 16.5);
        cut_right(27.0,  15.5, pi_top - 0.5, pi_top + 16.5);
        cut_right(45.75, 17,   pi_top - 0.5, pi_top + 14.5);

        // --- left edge (x = 0): microSD under the Pi, HAT USB-C, V_IN wires
        cut_left(28, 14, floor_t + 0.5, pi_z + 0.2);                 // microSD (Pi underside)
        cut_left(56 - 40.0, 12, hat_top - 1, hat_top + 6);           // HAT USB-C (P1)
        cut_left((56 - 31.4 + 56 - 8.6) / 2, 56 - 8.6 - (56 - 31.4) + 2, hat_top, box_h + 1);  // V_IN1/2 wires (open to the top)

        // --- vents: floor under the Pi, low on the GPIO side wall
        translate([0, 0, -1]) intersection() {
            vent_slots(14, 56, 12, 10, 32);
            cube([pi_l, pi_w, floor_t + 2]);
        }

        // --- fan in the GPIO-side wall: grille and four M2.5 holes (nuts inside)
        translate([fan_x, in_y1 - 1, fan_cz]) rotate([-90, 0, 0]) {
            linear_extrude(wall + 2) fan_grille();
            for (sx = [-1, 1], sz = [-1, 1]) translate([sx * fan_hole_d / 2, sz * fan_hole_d / 2, 0])
                mirror([0, 1]) linear_extrude(wall + 2) teardrop(fan_screw);
        }

        // --- exhaust: slots high in the bottom wall, above the port openings
        intersection() {
            translate([0, out_y0 - 1, 0]) vent_slots(4, 62, 0, 14, wall + 2);
            translate([out_x0, out_y0 - 1, pi_top + 9]) cube([out_x1 - out_x0, wall + 2, box_h - pi_top - 13]);
        }
    }
}

// ---- lid -------------------------------------------------------------------
// XH field J4-J11 (HAT x 14.3..36.2, y 8.2..33.9) and the V_IN terminals
// (HAT x 0..12.8, y 8.6..31.4): one window for the cables and a screwdriver.
win = [out_x0 - 1, 56 - 35.5, 38, 56 - 6.5];   // x0, y0, x1, y1 in Pi coordinates

leds = [[40.5, 47.8], [44.0, 47.8], [47.5, 47.8], [4.0, 32.6], [21.77, 47.0]];  // D1-D3, D5, D9 (HAT)
buttons = [[61.8, 34.6], [61.8, 44.4]];                                          // SW1 BOOT, SW2 RESET (HAT)
// J12 1x3 pin header (fan / aux), pins at HAT x 50.5..55.58, y 51.5: a Dupont
// plug on it reaches ~36 mm, above the lid underside, so it comes through.
j12 = [53.04, 51.5]; j12_win = [8.6, 4.6];

module lid() {
    difference() {
        union() {
            rbox_ch(out_x0, out_y0, out_x1, out_y1, lid_t, top = true);
            // bosses that rest on the upper spacers
            for (h = holes) translate([h[0], h[1], -lid_boss_h]) cylinder(d = 6, h = lid_boss_h + eps);
            // locating lip inside the walls
            difference() {
                translate([0, 0, -3]) rbox(in_x0 + fit, in_y0 + fit, in_x1 - fit, in_y1 - fit, 3, corner_r - wall);
                translate([0, 0, -4]) rbox(in_x0 + fit + 1.6, in_y0 + fit + 1.6, in_x1 - fit - 1.6, in_y1 - fit - 1.6, 5, 1);
            }
        }
        // the upper spacers' male ends come up through the lid (nut on top)
        for (h = holes) translate([h[0], h[1], -lid_boss_h - 1]) cylinder(d = m25_clear, h = lid_boss_h + lid_t + 2);
        // the lip must clear the spacers below the bosses
        for (h = holes) translate([h[0], h[1], -5]) cylinder(d = 6.8, h = 5 - lid_boss_h);
        // cable window (merges with the V_IN notch in the left wall)
        translate([win[0], win[1], -5]) linear_extrude(10)
            offset(2) offset(-2) square([win[2] - win[0], win[3] - win[1]]);
        // LED light holes and button poke holes
        for (l = leds) translate([l[0], 56 - l[1], -5]) cylinder(d = 2.5, h = 10);
        for (b = buttons) translate([b[0], 56 - b[1], -5]) cylinder(d = 3.5, h = 10);
        translate([j12[0], 56 - j12[1], 0]) linear_extrude(10, center = true)
            offset(0.8) offset(-0.8) square(j12_win, center = true);
        // exhaust slots over the USB/Ethernet end
        for (i = [0 : 6]) translate([67 + i * 2.6, 16, -5]) cube([1.6, 34, 10]);
        // the lip must not hit the top of the fan
        translate([fan_x - fan_s / 2 - 1, in_y1 - fan_h - 1.5, -5]) cube([fan_s + 2, fan_h + 3, 5]);
    }
}

// Printed stand-in for an 11 mm spacer (M2.5 through); hex spacers are better
module spacer() {
    difference() { cylinder(d = 5.5, h = hat_spacing); translate([0, 0, -1]) cylinder(d = 2.8, h = hat_spacing + 2); }
}

// ---- preview -----------------------------------------------------------------
module dummies() {
    color("green") translate([0, 0, pi_z]) cube([pi_l, pi_w, pcb_t]);
    color("silver") {
        translate([pi_l - 17.5, 45.75 - 8, pi_top]) cube([21, 16, 13.5]);   // Ethernet
        for (y = [9, 27]) translate([pi_l - 17.5, y - 7.5, pi_top]) cube([20, 15, 16]);
    }
    color("black") translate([7.1, 49.9, pi_top]) cube([50.8, 5.1, 8.5]);   // header + socket
    color("royalblue") translate([0, 0, hat_z]) cube([hat_l, pi_w, hat_t]);
    color("gold") for (h = holes) {
        translate([h[0], h[1], pi_top]) cylinder(d = 5, h = spacer_l, $fn = 6);
        translate([h[0], h[1], hat_top]) cylinder(d = 5, h = spacer_l, $fn = 6);
    }
    color("white") for (x = [14.3, 25.8], y = [8.2, 14.7, 21.2, 27.7])      // XH J4-J11
        translate([x, 56 - y - 6.2, hat_top]) cube([10.4, 6.2, 7]);
    color("black") translate([j12[0] - 3.81, 56 - j12[1] - 1.27, hat_top]) cube([7.62, 2.54, 2.5 + 14]);  // J12 + Dupont plug
    color("lime") for (y = [8.6, 20.2]) translate([0, 56 - y - 11.2, hat_top]) cube([12.8, 11.2, 10]);  // AK300
    color("dimgray") translate([fan_x - fan_s / 2, in_y1 - fan_h, fan_cz - fan_s / 2]) cube([fan_s, fan_h, fan_s]);
}

if (part == "base") base();
else if (part == "lid") translate([0, 0, lid_t]) rotate([180, 0, 0]) translate([0, 0, -lid_t]) lid();
else if (part == "spacer") spacer();
else if (part == "assembly") {
    base();
    dummies();
    color("orange", 0.55) translate([0, 0, box_h + 12]) lid();
}
