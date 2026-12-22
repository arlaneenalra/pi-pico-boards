// Case for Adafruit Feather RP2350 HSTX + Adalogger FeatherWing stack
// plus an HSTX-to-DVI adapter board (6055) connected by FFC cable.
//
// Stack (bottom to top):
//   - Adalogger FeatherWing (PID 2922) on bottom
//   - 2.54mm machine-pin/socket headers between boards
//   - Feather RP2350 HSTX (PID 6000) on top
//
// The HSTX-to-DVI adapter (PID 6055) is mounted inside the case near the
// SD-card end, with its HDMI connector facing out the end wall. The FFC
// cable routes inside the case from the Feather HSTX port to the adapter.
//
// Coordinate system (used throughout):
//   Origin at the inner corner of the board cavity, on the floor plane,
//   at the USB-C end, on the "left" long side.
//   +X = along the board toward the SD-card / HDMI end (board length 50.8)
//   +Y = across the board width (22.86)
//   Z = 0 = top of the case floor (adalogger PCB sits on standoffs above this)
//
// Board dimensions are Adafruit Feather standard: 50.8 x 22.86 mm, 2.54 mm
// mounting holes, 45.72 x 17.78 mm hole spacing, 2.54 mm corner radius.
// Source: Adafruit Feather spec / CAD parts 6000, 2922, 6055.
//
// Printable parts:
//   openscad -D 'part="bottom"' -o bottom.stl hstx_stack_case.scad
//   openscad -D 'part="top"'    -o top.stl    hstx_stack_case.scad
//   openscad -D 'part="all"'    -o all.stl    hstx_stack_case.scad

part = "assembly"; // [assembly, exploded, bottom, top, all]

/* ---------------- user-tunable ---------------- */

// Clearance around the feather board outline.
clearance     = 0.4;    // mm per side

// Wall / floor / lid thickness.
wall          = 2.0;
floor_t       = 2.0;
lid_t         = 2.0;

// Standoff height under the bottom (Adalogger) board.
standoff_h    = 3.0;    // room for adalogger bottom-side parts / SD socket body

// Stack dimensions (from user measurement).
board_t       = 1.6;    // PCB thickness (nominal)
stack_gap     = 9.525;  // top of lower board to bottom of upper board (3/8")
header_above  = 6.5;    // headroom above feather PCB top for components/buttons

// Extra internal length beyond the feather board (0 = same footprint as feather).
extra_x       = 0;

// Board constants (Adafruit Feather spec)
board_w = 22.86;  // feather width (Y)
board_l = 50.8;   // feather length (X)
board_r = 2.54;   // corner radius

// DVI adapter (6055) placement.
// Mounted on a lid-hung shelf above the feather stack, HDMI connector facing +Y
// (out the long side wall). This avoids conflict with the Adalogger SD slot,
// which exits the +X end wall. The FFC cable from the Feather HSTX port routes
// to the adapter inside. Adjust dvi_* values after a dry-fit.
dvi_enable    = true;
dvi_board_d   = 25.4;   // adapter board size along case X
dvi_board_w   = 20.4;   // adapter board body size along case Y (HDMI overhangs +Y)
dvi_pcb_t     = 1.6;
dvi_shelf_z   = 26.5;   // Z of adapter PCB bottom above floor plane (clears feather stack/FFC)
dvi_x         = 12.0;   // left edge in board coords (position along X; adjust to clear FFC)
dvi_y         = (board_w - dvi_board_w) / 2; // centered on feather board in Y

// Inner cavity must fit the wider DVI adapter too (25.4mm).
inner_w = max(board_w, dvi_enable ? dvi_board_w : 0) + 2 * clearance;   // Y
inner_l = board_l + (dvi_enable ? extra_x : 0) + 2 * clearance;   // X

// HDMI connector (Amphenol 10029449 style, as used on 6055 board).
hdmi_w        = 15.0;   // connector shell width
hdmi_h        = 6.5;    // connector shell height
hdmi_z_above  = 0.0;    // connector bottom relative to adapter PCB top
hdmi_protrude = 5.5;    // how far HDMI protrudes past adapter board edge

// Screw bosses (M2.5 self-tap / clearance).
screw_hole_d  = 2.6;    // pilot for self-tap, or clearance for through-bolt
screw_boss_d  = 6.5;
screw_head_d  = 5.2;    // counterbore
screw_head_h  = 2.0;

// Fit / print tolerances.
fit           = 0.25;   // per-side lip clearance
cut_clr       = 0.4;    // extra clearance around connector cutouts

$fn = 64;

/* ---------------- derived ---------------- */

outer_w = inner_w + 2 * wall;
outer_l = inner_l + 2 * wall;
outer_r = board_r + clearance + wall;

// Board is centered in the (possibly wider) cavity.
board_y_off = (inner_w - board_w) / 2 - clearance; // extra offset for board placement in Y

// Z levels (relative to floor top surface, Z=0)
ada_pcb_bot = standoff_h;
ada_pcb_top = ada_pcb_bot + board_t;
fea_pcb_bot = ada_pcb_top + stack_gap;
fea_pcb_top = fea_pcb_bot + board_t;
stack_top   = fea_pcb_top + header_above;

// Case heights
inner_h     = max(stack_top, dvi_enable ? (dvi_shelf_z + dvi_pcb_t + hdmi_z_above + hdmi_h + 2.0) : stack_top);
outer_h     = floor_t + inner_h + lid_t;

// Split line. Keep below USB-C (on feather) and above SD slot (on adalogger).
// Adjust if you prefer a different lid depth.
split_z     = floor_t + ada_pcb_top + stack_gap/2; // mid-stack split

// Feather mounting holes (centers, in board coords, origin at board corner)
feather_holes = [
    [2.54, 2.54],
    [board_l - 2.54, 2.54],
    [board_l - 2.54, board_w - 2.54],
    [2.54, board_w - 2.54]
];

// Case origin offset: board (0,0) maps to case coords.
// Y is centered when cavity is wider than the feather (for DVI adapter).
bx = wall + clearance;
by = wall + clearance + (inner_w - (board_w + 2*clearance)) / 2;

/* ---------------- helpers ---------------- */

// Rounded rectangle in XY. x_size is along X, y_size along Y.
module rounded_rect_xy(x_size, y_size, r, z=0, h=1) {
    translate([r, r, z])
        minkowski() {
            cube([max(0.01, x_size - 2*r), max(0.01, y_size - 2*r), h/2]);
            cylinder(r=r, h=h/2);
        }
}

module case_shell(outer=true) {
    x_size = outer ? outer_l : inner_l;
    y_size = outer ? outer_w : inner_w;
    r = outer ? outer_r : (board_r + clearance);
    off = outer ? 0 : wall;
    translate([off, off, 0])
        rounded_rect_xy(x_size, y_size, r, 0, outer_h);
}

module board_place(x, y, z) {
    // place a point given in board coordinates (x along length, y across width)
    // into case coordinates at height z above floor top.
    translate([bx + x, by + y, floor_t + z]) children();
}

module standoff_at(x, y) {
    // Standoff from floor to bottom of adalogger board, with screw hole.
    board_place(x, y, 0)
        difference() {
            cylinder(d=screw_boss_d, h=standoff_h);
            translate([0,0,-0.1]) cylinder(d=screw_hole_d, h=standoff_h + 0.2);
        }
}

module stack_spacer_at(x, y) {
    // Sleeve between adalogger top and feather bottom around the mounting screw.
    // Keeps the two boards spaced/aligned at the mount points (in addition to headers).
    board_place(x, y, ada_pcb_top)
        difference() {
            cylinder(d=screw_boss_d - 1.0, h=stack_gap);
            translate([0,0,-0.1]) cylinder(d=screw_hole_d + 0.3, h=stack_gap + 0.2);
        }
}

module top_boss_at(x, y) {
    // Boss descending from lid to top of feather board.
    z_top = floor_t + inner_h;
    h = inner_h - fea_pcb_top;
    board_place(x, y, fea_pcb_top)
        difference() {
            cylinder(d=screw_boss_d, h=h);
            translate([0,0,-0.1]) cylinder(d=screw_hole_d, h=h + 0.2);
        }
}

/* ---------------- connector cutouts ---------------- */
// Cutouts are defined in board coordinates and cut through the case walls.

module usb_c_cutout() {
    // USB-C on Feather RP2350 HSTX: centered on board width, at x=0 (USB end).
    // Connector shell approx 9.0 wide x 3.2 high. Protrudes slightly past board edge.
    // Feather PCB sits at fea_pcb_bot; USB-C port is on feather.
    cw = 10.0 + cut_clr*2;
    ch = 4.2 + cut_clr*2;
    cz = floor_t + fea_pcb_bot + board_t - 0.5; // bottom of opening relative to floor
    board_place(-wall - clearance - 1, board_w/2, cz - floor_t)
        translate([0, -cw/2, -cut_clr])
            cube([wall + 3.0, cw, ch]);
}

module sd_cutout() {
    // MicroSD slot on Adalogger: on the +X end (far end from USB), centered-ish.
    // Slot opens to the side/end; card inserts from +X direction.
    // Adalogger PCB sits at ada_pcb_bot.
    // SD slot body: roughly 15mm wide, 2mm thick, sits on top of adalogger PCB.
    sw = 13.0 + cut_clr*2;
    sh = 3.5 + cut_clr*2;
    sz = floor_t + ada_pcb_bot + board_t - 0.5;
    board_place(board_l + clearance - 1, board_w/2, sz - floor_t)
        translate([0, -sw/2, -cut_clr])
            cube([wall + 3.0, sw, sh]);
}

module hdmi_cutout() {
    // HDMI connector on 6055 adapter, facing +Y out the long side wall.
    // SD slot exits the +X end wall (different wall, no conflict).
    if (dvi_enable) {
        cx = bx + dvi_x + dvi_board_d/2;
        cy = by + board_w + clearance - 1;
        cz = floor_t + dvi_shelf_z + dvi_pcb_t + hdmi_z_above;
        translate([cx - hdmi_w/2 - cut_clr, cy, cz - cut_clr])
            cube([hdmi_w + cut_clr*2, wall + 3.0, hdmi_h + cut_clr*2]);
        // finger/plug relief on outside
        translate([cx - (hdmi_w+6)/2, by + board_w + clearance + wall - 1.5, cz - 2])
            cube([hdmi_w + 6, 2.0, hdmi_h + 4]);
    }
}

module button_cutout(x, y, label="") {
    // Access hole for a tact button on the feather (top board).
    // x,y in board coords. Cut through lid.
    d = 3.5; // access hole diameter
    board_place(x, y, fea_pcb_top)
        translate([0,0, -1])
            cylinder(d=d, h=inner_h - fea_pcb_top + lid_t + 2);
}

module feather_buttons_cutout() {
    // Feather RP2350 HSTX: BOOT and RESET are two small tact switches near USB end.
    // Positions are approximate (from Adafruit CAD STL inspection): they sit a few mm
    // in from the USB connector, on opposite sides of the board centerline.
    // Oblong slots give tolerance; adjust after test fit.
    slot_d = 3.5;
    slot_len = 4.0;
    for (yy = [5.0, board_w - 5.0])
        hull()
            for (xx = [6.5, 6.5 + slot_len])
                board_place(xx, yy, fea_pcb_top)
                    translate([0,0,-1]) cylinder(d=slot_d, h=inner_h - fea_pcb_top + lid_t + 2);
}

module all_cutouts() {
    usb_c_cutout();
    sd_cutout();
    hdmi_cutout();
    feather_buttons_cutout();
}

/* ---------------- DVI adapter support ---------------- */

module dvi_shelf() {
    // Shelf/rails to support the 6055 adapter board near the +X end.
    // Hangs from the lid/top region on side walls so it clears the feather stack below.
    // HDMI faces +Y out the long side wall.
    if (dvi_enable) {
        rail_w = 2.0;
        rail_h = 3.0; // shelf thickness
        z0 = floor_t + dvi_shelf_z; // top surface of shelf
        // side support ledges attached to case walls
        // -Y side ledge
        translate([bx + dvi_x, wall, z0 - rail_h])
            cube([dvi_board_d, max(rail_w, (by + dvi_y) - wall + rail_w), rail_h]);
        // +Y side ledge
        translate([bx + dvi_x, by + dvi_y + dvi_board_w - rail_w, z0 - rail_h])
            cube([dvi_board_d, max(rail_w, (wall + inner_w) - (by + dvi_y + dvi_board_w - rail_w)), rail_h]);
        // vertical hangers down from lid underside to shelf on outer wall sides
        for (yy = [wall, outer_w - wall - rail_w]) {
            translate([bx + dvi_x, yy, z0])
                cube([dvi_board_d, rail_w, max(0.1, floor_t + inner_h - z0 - lid_t)]);
        }
        // small end lips to keep board from sliding
        translate([bx + dvi_x - 1.0, by + dvi_y - 0.5, z0 - rail_h])
            cube([1.5, dvi_board_w + 1.0, rail_h + dvi_pcb_t + 1.0]);
        translate([bx + dvi_x + dvi_board_d - 0.5, by + dvi_y - 0.5, z0 - rail_h])
            cube([1.5, dvi_board_w + 1.0, rail_h + dvi_pcb_t + 1.0]);
    }
}

module dvi_board_cutout_clearance() {
    // Opening for HDMI plug and a little finger room.
    // (handled by hdmi_cutout)
}

/* ---------------- case halves ---------------- */


module case_bottom() {
    lip_h = 2.0;
    difference() {
        union() {
            // floor + walls up to split
            intersection() {
                case_shell(true);
                translate([-1, -1, -1])
                    cube([outer_l+2, outer_w+2, split_z + 1]);
            }
            // inner lip (above split, inside walls)
            translate([wall + fit, wall + fit, split_z])
                difference() {
                    rounded_rect_xy(inner_l - 2*fit, inner_w - 2*fit, board_r + clearance - fit, 0, lip_h);
                    translate([wall - fit, wall - fit, -0.1])
                        rounded_rect_xy(inner_l - 2*wall, inner_w - 2*wall, max(0.5, board_r + clearance - wall), 0, lip_h + 0.2);
                }

            // standoffs for feather stack
            for (h = feather_holes) standoff_at(h[0], h[1]);

            // optional stack spacers (print separately or as part of bottom)
            // for (h = feather_holes) stack_spacer_at(h[0], h[1]);
        }

        // hollow interior (only up to split so we don't eat the lip)
        translate([wall, wall, floor_t])
            rounded_rect_xy(inner_l, inner_w, board_r + clearance, 0, split_z - floor_t + 0.01);

        // screw holes through floor
        for (h = feather_holes)
            board_place(h[0], h[1], -floor_t - 0.1)
                cylinder(d=screw_hole_d, h=floor_t + standoff_h + 0.2);

        // counterbore on bottom
        for (h = feather_holes)
            board_place(h[0], h[1], -floor_t - 0.1)
                cylinder(d=screw_head_d, h=screw_head_h + 0.1);

        // connector cutouts
        all_cutouts();
    }
}

module case_top() {
    lip_h = 2.0;
    difference() {
        union() {
            // lid shell (everything above split)
            intersection() {
                case_shell(true);
                translate([-1, -1, split_z])
                    cube([outer_l+2, outer_w+2, outer_h - split_z + 1]);
            }

            // top bosses that meet standoff posts / hold feather down
            for (h = feather_holes) top_boss_at(h[0], h[1]);

            // DVI adapter shelf (hangs from lid)
            dvi_shelf();
        }

        // hollow interior (lid side)
        translate([wall, wall, split_z - 0.1])
            rounded_rect_xy(inner_l, inner_w, board_r + clearance, 0, outer_h - split_z - lid_t + 0.1);

        // lip recess to accept bottom lip
        translate([wall + fit, wall + fit, split_z - 0.1])
            difference() {
                rounded_rect_xy(inner_l - 2*fit, inner_w - 2*fit, board_r + clearance - fit, 0, lip_h + 0.1);
                translate([wall - fit, wall - fit, -0.1])
                    rounded_rect_xy(inner_l - 2*wall, inner_w - 2*wall, max(0.5, board_r + clearance - wall), 0, lip_h + 0.3);
            }

        // screw holes through top bosses and lid
        for (h = feather_holes)
            board_place(h[0], h[1], fea_pcb_top - 0.1)
                cylinder(d=screw_hole_d, h=inner_h - fea_pcb_top + lid_t + 0.2);

        // counterbore on top
        for (h = feather_holes)
            board_place(h[0], h[1], inner_h - 0.01)
                cylinder(d=screw_head_d, h=lid_t - 0.5);

        // connector cutouts (also clears shelf areas where needed)
        all_cutouts();
    }
}

/* ---------------- reference / assembly ---------------- */

module board_model() {
    // Rough reference blocks for fit visualization.
    // Adalogger
    color("darkgreen", 0.5)
        board_place(0, 0, ada_pcb_bot)
            rounded_rect_xy(board_l, board_w, board_r, 0, board_t);

    // Feather
    color("purple", 0.5)
        board_place(0, 0, fea_pcb_bot)
            rounded_rect_xy(board_l, board_w, board_r, 0, board_t);

    // headers between boards (visual only)
    color("silver", 0.4)
        board_place(2.54, 2.54, ada_pcb_top)
            cube([2.54, 17.78, stack_gap]);
    color("silver", 0.4)
        board_place(board_l - 5.08, 2.54, ada_pcb_top)
            cube([2.54, 17.78, stack_gap]);

    // USB-C protrusion (feather)
    color("gray", 0.6)
        board_place(-1.2, board_w/2 - 4.5, fea_pcb_bot + board_t)
            cube([6.0, 9.0, 3.2]);

    // SD card slot area (adalogger)
    color("silver", 0.6)
        board_place(board_l - 10, board_w/2 - 7, ada_pcb_bot + board_t)
            cube([10.5, 14, 2.0]);

    // DVI adapter
    if (dvi_enable) {
        color("teal", 0.5)
            board_place(dvi_x, dvi_y, dvi_shelf_z)
                cube([dvi_board_d, dvi_board_w, dvi_pcb_t]);
        // HDMI connector (faces +X)
        color("silver", 0.6)
            board_place(dvi_x + dvi_board_d - 1, dvi_y + (dvi_board_w - hdmi_w)/2, dvi_shelf_z + dvi_pcb_t)
                cube([hdmi_protrude + 1, hdmi_w, hdmi_h]);
    }
}

module assembly(explode=0) {
    case_bottom();
    translate([0, 0, explode]) case_top();
    %board_model();
}

/* ---------------- render ---------------- */

if (part == "assembly") {
    assembly();
} else if (part == "exploded") {
    assembly(explode=30);
} else if (part == "bottom") {
    case_bottom();
} else if (part == "top") {
    // flip for printing
    translate([0, outer_l, outer_h]) rotate([180, 0, 0]) case_top();
} else if (part == "all") {
    case_bottom();
    translate([outer_w + 8, outer_l, outer_h]) rotate([180, 0, 0]) case_top();
}
