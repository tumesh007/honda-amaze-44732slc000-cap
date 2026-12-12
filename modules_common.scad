// ============================================================================
// Shared PETG Flex-Leg Module (Used identically by Fit-Test Ring & Full Cap)
// Coordinate System (Upright):
//   Z = 0                  -> Seating plane resting on the 61.5 mm steel collar
//   Z > 0 (+cap_exposed_h) -> Exterior dome & Honda logo face
//   Z < 0 (-8.8 mm)        -> Flex legs inserted into the 56.5 mm steel bore
// ============================================================================

include <params.scad>

module single_flex_leg_profile() {
    z_root   = leg_recessed_root_h;
    z_flare  = -leg_radial_relief_gap; // 45-deg step out from r_leg_sleeve_out to r_leg_out
    z_b_top  = -(bump_depth_from_seat - bump_half_height);
    z_b_mid  = -bump_depth_from_seat;
    z_b_bot  = -(bump_depth_from_seat + bump_half_height);
    z_ch_top = -(leg_insert_depth - lead_in_chamfer_h);
    z_tip    = -leg_insert_depth;

    // Outer profile runs from recessed root (+4.8) down to leg tip (-8.8)
    // Inner profile runs back up with optional wire-ring anti-creep groove
    difference() {
        polygon(points = [
            // Outer profile (top to bottom)
            [r_leg_sleeve_out,                    z_root + 0.4],
            [r_leg_sleeve_out,                    0.0],
            [r_leg_out,                           z_flare],
            [r_leg_out,                           z_b_top],
            [r_leg_bump,                          z_b_mid],
            [r_leg_out,                           z_b_bot],
            [r_leg_out,                           z_ch_top],
            [r_leg_out - lead_in_chamfer_r,       z_tip],
            // Inner profile (bottom to top)
            [r_leg_in_tip,                        z_tip],
            [r_leg_in_tip,                        0.0],
            [r_leg_in_root,                       z_root + 0.4]
        ]);

        // Optional 45-deg self-supporting internal wire-ring groove
        if (add_wire_ring_groove) {
            polygon(points = [
                [r_leg_in_tip - 0.1,                  wire_groove_z + 1.3],
                [r_leg_in_tip + wire_groove_depth,    wire_groove_z + 0.65],
                [r_leg_in_tip + wire_groove_depth,    wire_groove_z - 0.65],
                [r_leg_in_tip - 0.1,                  wire_groove_z - 1.3]
            ]);
        }
    }
}

module petg_flex_legs() {
    step_deg = 360 / leg_count;
    for (i = [0 : leg_count - 1]) {
        rotate([0, 0, i * step_deg])
            rotate_extrude(angle = leg_arc_deg, convexity = 6)
                single_flex_leg_profile();
    }
}
