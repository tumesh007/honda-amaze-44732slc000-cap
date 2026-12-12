// ============================================================================
// STEP 1 PRINT: 10-Minute PETG Bore Fit-Test Ring (Honda Amaze 44732-SLC-000)
// Uses the EXACT same recessed-root 6-leg spring geometry as honda_amaze_cap.scad
// Print FLAT on the top face (already oriented at Z=0), NO supports, 4 walls!
// ============================================================================

include <params.scad>
use <modules_common.scad>

ring_top_h = leg_recessed_root_h + 2.8; // 7.6 mm tall test collar with open center

module test_ring_upright() {
    union() {
        // Outer collar ring + recessed root bridge (mirrors full cap dome base)
        rotate_extrude(convexity = 6)
            polygon(points = [
                [r_base,            0],
                [r_base - 0.4,      ring_top_h],
                [r_leg_in_root,     ring_top_h],
                [r_leg_in_root,     leg_recessed_root_h],
                [r_leg_out,         leg_recessed_root_h],
                [r_leg_out,         0]
            ]);

        // Exact 6 recessed-root PETG flex legs
        petg_flex_legs();
    }
}

// Oriented ready-to-slice: flat top ring on build plate (Z=0), legs pointing UP
// 100% support-free, ~10 min print on Bambu Lab A1 Mini!
translate([0, 0, ring_top_h])
    rotate([180, 0, 0])
        test_ring_upright();
