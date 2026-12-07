// Coffee maker overflow standoff -- one half (print two)
// Tray interior: 6-5/8" x 11-7/8" x 1/2" tall.  Split along the long axis
// into two identical loose halves that lie side by side in the tray.
//
// Print orientation: AS MODELED (grid flat on the bed, pillars pointing up).
// After printing, flip it over so the pillars stand in the tray and the
// coffee maker feet rest on the flat grid.  No supports, no bridging.

// ---------- Tray / overall ----------
in = 25.4;
tray_L = 11.875 * in;          // 301.6 mm
tray_W =  6.625 * in;          // 168.3 mm
height  = 0.5 * in;            // 12.7 mm
clearance = 2;                 // per side, so it drops in easily
split_gap = 1;                 // gap between the two halves

half_L = (tray_L - 2*clearance - split_gap) / 2;   // ~148.3 mm  (fits 250 mm bed)
half_W =  tray_W - 2*clearance;                    // ~164.3 mm  (fits 210 mm bed)

// ---------- Top grid (load-bearing surface) ----------
grid_t   = 3.0;     // grid thickness (PLA: extra stiff)
rib_w    = 2.4;     // rib width  (6 x 0.4 mm perimeters)
target_pitch = 11.5; // rib-to-rib pitch; opening stays < 12.7 mm foot dia

nL = round((half_L - rib_w) / target_pitch);   // cells along length
nW = round((half_W - rib_w) / target_pitch);   // cells along width
pitchL = (half_L - rib_w) / nL;
pitchW = (half_W - rib_w) / nW;

// ---------- Pillars ----------
pillar_d   = 6.0;   // pillar diameter
pillar_every = 2;   // one pillar every N grid intersections
pad_d = pillar_d;   // reinforcing disc in the grid under each pillar
$fn = 32;

echo(str("Half size: ", half_L, " x ", half_W, " x ", height, " mm"));
echo(str("Cells: ", nL, " x ", nW, "  opening: ", pitchL-rib_w, " x ", pitchW-rib_w, " mm"));

function pillar_here(i, n) = (i % pillar_every == 0) || (i == n);

module grid() {
    // ribs along the length (run in X)
    for (j = [0:nW])
        translate([0, j*pitchW, 0]) cube([half_L, rib_w, grid_t]);
    // ribs along the width (run in Y)
    for (i = [0:nL])
        translate([i*pitchL, 0, 0]) cube([rib_w, half_W, grid_t]);
    // reinforcing pads under pillars
    for (i = [0:nL], j = [0:nW])
        if (pillar_here(i, nL) && pillar_here(j, nW))
            translate([i*pitchL + rib_w/2, j*pitchW + rib_w/2, 0])
                cylinder(d = pad_d, h = grid_t);
}

module pillars() {
    for (i = [0:nL], j = [0:nW])
        if (pillar_here(i, nL) && pillar_here(j, nW))
            translate([i*pitchL + rib_w/2, j*pitchW + rib_w/2, grid_t - 0.01])
                cylinder(d = pillar_d, h = height - grid_t + 0.01);
}

module half() {
    // clip pads/pillars that poke past the outer edge
    intersection() {
        union() { grid(); pillars(); }
        cube([half_L, half_W, height]);
    }
}

half();
