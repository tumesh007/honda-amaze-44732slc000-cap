// ============================================================================
// STEP 2 PRINT: Honda Amaze Wheel Center Cap (OEM 44732-SLC-000)
// Official Honda SVG Emblem + PETG Recessed-Root Flex Legs
// ============================================================================

include <params.scad>
use <modules_common.scad>

// Debug toggles
show_cross_section = false;  // Set true to inspect internal cavities & clearance
show_ghost_hub     = false;  // Set true (with upright) to visualize steel collar & CV nut

module honda_svg_2d() {
    // honda_logo.svg has explicit 24mm x 24mm dimensions
    // Tiny 0.001 mm Clipper offset resolves 2 pinch vertices in the SVG so CGAL stays closed/manifold
    scale_f = logo_width_mm / 24.0;
    offset(delta = 0.001)
        scale([scale_f, scale_f, 1])
            import("honda_logo.svg", center = true, dpi = 96);
}

module dome_shell_upright() {
    z_top = cap_exposed_height;
    z_in_top = cap_exposed_height - face_thickness;
    z_root = leg_recessed_root_h;

    // Outer seating wall at Z=0 is (r_base - r_leg_out) = 1.30 mm solid (3 walls)
    // Above z_root (+4.8 mm), shell merges with the recessed leg root ring
    rotate_extrude(convexity = 6)
        polygon(points = [
            [r_base,               0],
            [r_shoulder,           z_top - crown_bevel_h],
            [r_face_edge,          z_top],
            [0,                    z_top],
            [0,                    z_in_top],
            [r_leg_in_root - 1.5,  z_in_top],
            [r_leg_in_root,        z_in_top - 1.5],
            [r_leg_in_root,        z_root],
            [r_leg_out,            z_root],
            [r_leg_out,            0]
        ]);
}

module circular_framing_groove() {
    translate([0, 0, cap_exposed_height - ring_groove_depth])
        difference() {
            cylinder(h = ring_groove_depth + 0.2, r = r_emblem_ring + ring_groove_width / 2);
            translate([0, 0, -0.1])
                cylinder(h = ring_groove_depth + 0.4, r = r_emblem_ring - ring_groove_width / 2);
        }
}

module full_cap_upright() {
    difference() {
        union() {
            dome_shell_upright();
            petg_flex_legs();

            // Embossed OEM Honda Emblem (+Z protrusion, embedded 0.4 mm into face for manifold union)
            if (logo_mode == "embossed") {
                translate([0, 0, cap_exposed_height - 0.4])
                    linear_extrude(height = logo_emboss_h + 0.4, convexity = 10)
                        honda_svg_2d();
            }
        }

        // Crisp 42.9 mm circular framing border
        circular_framing_groove();

        // Recessed Honda Emblem (support-free flat printing option)
        if (logo_mode == "recessed") {
            translate([0, 0, cap_exposed_height - logo_recess_d])
                linear_extrude(height = logo_recess_d + 0.3, convexity = 10)
                    honda_svg_2d();
        }
    }
}

// Optional Ghost Steel Wheel Collar & Axle Nut (for visual clearance verification)
module ghost_steel_wheel_bore() {
    %color([0.65, 0.65, 0.7, 0.28]) {
        // Rolled steel collar (61.5 mm OD, 56.5 mm ID, 9.8 mm depth)
        translate([0, 0, -bore_depth_to_hub])
            difference() {
                cylinder(h = bore_depth_to_hub, r = steel_collar_od / 2);
                translate([0, 0, -0.1])
                    cylinder(h = bore_depth_to_hub + 0.2, r = bore_id / 2);
            }
        // Hub backing plate
        translate([0, 0, -bore_depth_to_hub - 2.0])
            cylinder(h = 2.0, r = steel_collar_od / 2 + 8);
        // Staked CV axle nut (~36 mm across flats, recessed 3.7 mm from collar rim)
        translate([0, 0, -bore_depth_to_hub])
            cylinder(h = bore_depth_to_hub - axle_recess_clear, r = 19.0, $fn = 6);
    }
}

module positioned_cap() {
    if (print_orientation == "flat_facedown") {
        // Front face sits flat at Z=0 (use ONLY with logo_mode="recessed" or "none")
        if (logo_mode == "embossed") {
            echo("WARNING: Embossed logo floats above build plate in flat_facedown! Use tilt_30_petg or recessed.");
        }
        translate([0, 0, cap_exposed_height])
            rotate([180, 0, 0])
                full_cap_upright();
    } else if (print_orientation == "tilt_30_petg") {
        // Tilted 30 deg so PETG layer lines cross leg roots diagonally for max snap strength
        // Auto-shifted so lowest point rests near Z=0 (use Bambu Studio 'Auto-Orient/Drop to Bed' + Tree Supports)
        tilt = 30;
        z_shift = r_base * sin(tilt) + leg_insert_depth * cos(tilt);
        translate([0, 0, z_shift])
            rotate([tilt, 0, 0])
                full_cap_upright();
    } else {
        // Upright CAD inspection mode (seating lip at Z=0)
        full_cap_upright();
        if (show_ghost_hub) ghost_steel_wheel_bore();
    }
}

if (show_cross_section) {
    difference() {
        positioned_cap();
        translate([0, -50, -50]) cube([100, 100, 120]);
    }
} else {
    positioned_cap();
}
