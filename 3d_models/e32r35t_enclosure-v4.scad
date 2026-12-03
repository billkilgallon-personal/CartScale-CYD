// Snap-fit enclosure for the E32R35T 3.5" ESP32 display (320x480, ST7796)
// Portrait orientation: the board's long side runs vertically.
// Two parts: TOP (front cover with display window) and BOTTOM (tray).
// The board screws to standoffs on the inside of the top cover, so the
// glass sits against the back of the window.
//
// Set `part` below, render (F6), then export each part as its own STL.

part = "both";   // "both" (print layout), "top", "bottom", "assembled"

$fn = 48;

/* [Board - from the E32R35T mechanical drawing] */
pcb_w       = 55.5;    // short side (horizontal in portrait)
pcb_h       = 101.5;   // long side (vertical in portrait)
pcb_t       = 1.6;
hole_dx     = 47.9;    // mounting-hole spacing, short axis
hole_dy     = 94.5;    // mounting-hole spacing, long axis
front_stack = 4.2;     // LCD + touch panel above the PCB face (5.8 total - 1.6 PCB)

// Window = touch-panel viewing area (77.84 x 50.56), assumed centred on the board
win_w        = 50.56;
win_h        = 77.84;
win_margin   = 0.3;    // extra clearance around the viewing area
win_offset_y = 0;      // + moves the window toward the top, if it doesn't line up
win_chamfer  = 1.2;    // bevel on the outside edge of the window

/* [Enclosure] */
depth       = 35;      // total front-to-back depth
extra_below = 40;      // extra room below the board
side_extra  = 10;      // extra room left and right of the board (for header wiring)
wall        = 2;
front_t     = 2;       // front plate thickness
back_t      = 2;       // back plate thickness
corner_r    = 4;
top_skirt   = 3;       // how far the top cover's outer wall comes down
lip_t       = 1.4;     // snap lip thickness (goes inside the bottom walls)
lip_len     = 6;       // snap lip length
fit         = 0.2;     // clearance between lip and wall
board_clear = 0.5;     // clearance around the PCB

/* [Snap fit] */
snap_len    = 8;       // length of each catch
snap_proud  = 0.5;     // how far each catch sticks out
snap_a      = 1.5;     // depth below rim of the catch's flat face
snap_b      = 4.0;     // depth below rim where the ramp ends

/* [Standoffs] */
standoff_d   = 6;
screw_hole_d = 2.8;    // hole for M3 machine screws (M3 x 6 mm)

/* [Secondary PCB standoffs (on the back plate, below the display)] */
sec_dx        = 28;    // hole spacing, X (across the case)
sec_dy        = 11;    // hole spacing, Y (along the case)
sec_height    = 1.5;   // how far the PCB sits above the back plate
sec_d         = 6;     // standoff diameter
sec_hole_d    = 2.8;   // hole for M3 machine screws
sec_hole_deep = 3.0;   // hole depth from the standoff top (leaves 0.5 mm of floor)
sec_offset_y  = 20;    // + moves the PCB toward the display

/* [Cable slot] */
slot_location = "end"; // "end" = bottom end wall, "back" = back plate
slot_w        = 5;
slot_len      = 25;    // how far the slot runs

// ---------- derived ----------
inset = wall + fit + lip_t + board_clear;     // outer edge -> PCB edge
out_w = pcb_w + 2 * inset + 2 * side_extra;
out_h = pcb_h + extra_below + 2 * inset;
zb    = depth - front_t - top_skirt;          // height of the bottom part

bx = inset + side_extra;                      // board lower-left corner
by = inset + extra_below;
cx = bx + pcb_w / 2;
cy = by + pcb_h / 2;

echo(str("Outside size: ", out_w, " x ", out_h, " x ", depth, " mm"));

// ---------- helpers ----------
module rrect(w, h, r) {
    translate([r, r]) offset(r = r) square([w - 2 * r, h - 2 * r]);
}

module shell2d(i) {
    translate([i, i]) rrect(out_w - 2 * i, out_h - 2 * i, max(corner_r - i, 0.5));
}

module win2d(grow) {
    translate([cx, cy + win_offset_y])
        square([win_w + 2 * win_margin + 2 * grow,
                win_h + 2 * win_margin + 2 * grow], center = true);
}

// Local frame for each catch: lip outer face at y = 0, outward = -y
module at_snaps() {
    for (x = [out_w * 0.27, out_w * 0.73]) {
        translate([x, wall + fit, 0]) children();
        translate([x, out_h - wall - fit, 0]) rotate([0, 0, 180]) children();
    }
    for (y = [out_h * 0.25, out_h * 0.75]) {
        translate([wall + fit, y, 0]) rotate([0, 0, -90]) children();
        translate([out_w - wall - fit, y, 0]) rotate([0, 0, 90]) children();
    }
}

// Wedge catch on the lip: flat face toward the rim, ramp toward the lip tip
module bump() {
    hull() {
        translate([-snap_len / 2, -snap_proud, zb - snap_a - 0.01])
            cube([snap_len, snap_proud + 0.3, 0.01]);
        translate([-snap_len / 2, 0, zb - snap_b])
            cube([snap_len, 0.3, 0.01]);
    }
}

// Matching pocket in the inside face of the bottom walls
module recess() {
    translate([-(snap_len + 1) / 2, -fit - (snap_proud + 0.2), zb - snap_b - 0.3])
        cube([snap_len + 1, snap_proud + 0.2 + 0.01, snap_b - snap_a + 0.45]);
}

module hole_positions() {
    for (sx = [-1, 1], sy = [-1, 1])
        translate([cx + sx * hole_dx / 2, cy + sy * hole_dy / 2, 0]) children();
}

// ---------- parts (assembled coordinates: z = 0 is the back, z = depth the front) ----------
// Secondary PCB centred across the case, midway down the 40 mm space below the board
module sec_positions() {
    for (sx = [-1, 1], sy = [-1, 1])
        translate([out_w / 2 + sx * sec_dx / 2,
                   inset + extra_below / 2 + sec_offset_y + sy * sec_dy / 2, 0])
            children();
}

module bottom() {
    difference() {
        union() {
            difference() {
                linear_extrude(zb) shell2d(0);
                translate([0, 0, back_t]) linear_extrude(zb) shell2d(wall);
            }
            sec_positions()
                translate([0, 0, back_t - 0.01]) cylinder(d = sec_d, h = sec_height + 0.01);
        }
        sec_positions()
            translate([0, 0, back_t + sec_height - sec_hole_deep])
                cylinder(d = sec_hole_d, h = sec_hole_deep + 0.01);
        at_snaps() recess();
        if (slot_location == "end")
            translate([out_w / 2 - slot_w / 2, -1, zb - slot_len])
                cube([slot_w, wall + 2, slot_len + 1]);
        else
            translate([out_w / 2 - slot_w / 2, wall + 8, -1])
                cube([slot_w, slot_len, back_t + 2]);
    }
}

module top() {
    difference() {
        union() {
            // front plate
            translate([0, 0, depth - front_t]) linear_extrude(front_t) shell2d(0);
            // outer skirt (solid out to the lip)
            translate([0, 0, zb]) linear_extrude(depth - zb)
                difference() { shell2d(0); shell2d(wall + fit + lip_t); }
            // snap lip
            translate([0, 0, zb - lip_len]) linear_extrude(lip_len + 0.01)
                difference() { shell2d(wall + fit); shell2d(wall + fit + lip_t); }
            at_snaps() bump();
            // board standoffs
            hole_positions()
                translate([0, 0, depth - front_t - front_stack])
                    cylinder(d = standoff_d, h = front_stack + 0.01);
        }
        // display window, bevelled on the outside
        hull() {
            translate([0, 0, depth - front_t - 0.01]) linear_extrude(0.01) win2d(0);
            translate([0, 0, depth - 0.01]) linear_extrude(0.02) win2d(win_chamfer);
        }
        // screw holes (stop 1 mm short of the front face)
        hole_positions()
            translate([0, 0, depth - front_t - front_stack - 0.01])
                cylinder(d = screw_hole_d, h = front_stack + 1);
        // gap in the lip where the cable slot is
        if (slot_location == "end")
            translate([out_w / 2 - slot_w / 2 - fit, wall - 0.5, zb - lip_len - 1])
                cube([slot_w + 2 * fit, fit + lip_t + 1, lip_len + 1.02]);
    }
}

// Top cover flipped front-face-down for printing
module top_print() {
    translate([0, out_h, depth]) rotate([180, 0, 0]) top();
}

if (part == "bottom")          bottom();
else if (part == "top")        top_print();
else if (part == "assembled") { color("dimgray") bottom(); color("lightgray", 0.6) top(); }
else                          { bottom(); translate([out_w + 10, 0, 0]) top_print(); }
