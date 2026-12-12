// ============================================================================
// Honda Amaze Steel Wheel Center Cap (OEM Part 44732-SLC-000)
// Shared Parametric Dimensions — Caliper Measurements by Shivansh (Dec 2026)
// ============================================================================

$fn = 128;

// --- 1. VERIFIED CALIPER MEASUREMENTS (mm) ---
bore_id                      = 56.5;  // D_bore_0 & D_bore_90 (0.0 mm ovality)
steel_collar_od              = 61.5;  // D_bore_flare (rolled steel collar OD)
bore_depth_to_hub            = 9.8;   // T_lip_depth (collar edge down to hub face)
axle_recess_clear            = 3.7;   // H_hub_clear (CV axle stub clearance)

cap_base_od                  = 59.1;  // D_cap_base (seating rim on 61.5 mm collar)
cap_shoulder_od              = 57.2;  // Upper tapered dome OD before crown bevel
cap_face_ring_od             = 42.9;  // D_cap_face (inner circular emblem border)

// CRITICAL HEIGHT PARAMETER:
// 21.6 mm was measured externally from the flat wheel body to the front logo face.
// The rolled steel collar (61.5 mm OD) protrudes ~4.5 mm above the flat wheel body.
// Therefore: exposed cap dome above collar seat = 21.6 - steel_collar_rise.
// -> Measure collar height above wheel body on empty wheel to lock in exact match.
// -> Set steel_collar_rise = 0.0 ONLY if 21.6 was measured from the collar rim tip.
outer_height_from_wheel_body = 21.6;
steel_collar_rise            = 4.5;
cap_exposed_height           = outer_height_from_wheel_body - steel_collar_rise; // 17.1 mm default

// --- 2. PRESS-FIT TOLERANCE (Tune after printing fit_test_ring.scad!) ---
// +0.15 mm = tighter | -0.15 mm = looser
fit_offset                   = 0.0;

// --- 3. PETG-OPTIMIZED INTERNAL RETENTION ARCHITECTURE ---
// Recessed-Root Cantilever Flex Legs:
// Instead of stubby 8.8 mm legs that snap along PETG Z-layers, the 6 legs are
// decoupled from the outer seating skirt by a 0.65 mm radial air gap and rooted
// 4.8 mm UP inside the hollow dome. Active spring length = 13.6 mm (>55% lower
// bending stress than 8.8 mm stub legs), while remaining 100% support-free when
// printed flat face-down!
leg_count                    = 6;     // 6 legs prevent hoop-stiffness cracking
leg_bottom_clearance         = 1.0;   // Clears hub rust (9.8 - 1.0 = 8.8 mm insert)
leg_insert_depth             = bore_depth_to_hub - leg_bottom_clearance; // 8.8 mm
leg_recessed_root_h          = 4.8;   // Recessed spring beam height inside dome
leg_radial_relief_gap        = 0.65;  // Radial air gap (>1.5x 0.4mm nozzle width)
leg_wall_root                = 2.0;   // Solid 5-perimeter cantilever root in PETG
leg_wall_tip                 = 1.8;   // Slight taper for uniform bending strain
leg_arc_deg                  = 34;    // 6 x 34 deg = 204 deg radial contact arc

bump_protrusion              = 0.35;  // Radial interference ridge (0.70 mm peak OD)
bump_depth_from_seat         = 6.2;   // Depth inside bore where ridge grips steel
bump_half_height             = 1.4;   // Gentle slope (~14 deg) for smooth insertion
lead_in_chamfer_h            = 1.8;   // Self-centering nose taper
lead_in_chamfer_r            = 0.85;

// Optional anti-creep internal spring-wire groove (fits ~1.5 mm steel key ring / O-ring)
add_wire_ring_groove         = true;
wire_groove_depth            = 0.65;
wire_groove_z                = -5.8;  // Directly behind retention bumps

// --- 4. OUTER DOME & OEM HONDA EMBLEM ---
face_thickness               = 3.2;   // Thick front wall (leaves ~13.9 mm headroom)
crown_bevel_h                = 2.6;   // 45-deg self-supporting front shoulder
crown_bevel_r                = 2.6;

logo_mode                    = "embossed"; // "embossed" (OEM, 30 deg), "recessed" (flat), "none"
logo_width_mm                = 31.5;  // Scaled width of official honda_logo.svg
logo_emboss_h                = 1.0;   // Protrusion height in embossed mode
logo_recess_d                = 0.75;  // Engraving depth in recessed mode
ring_groove_depth            = 0.55;  // 42.9 mm circular framing groove
ring_groove_width            = 1.0;

// --- 5. ORIENTATION PRESETS ---
// "upright"       : Seating lip at Z=0, dome +Z, legs -Z (for visual inspection)
// "tilt_30_petg"  : Tilted 30 deg, resting on Z=0 (BEST for Embossed PETG + Tree Supports)
// "flat_facedown" : Front face at Z=0 (100% support-free; use ONLY with recessed/none!)
print_orientation            = "upright";

// --- DERIVED RADII ---
r_base           = cap_base_od / 2;
r_shoulder       = cap_shoulder_od / 2;
r_face_edge      = r_shoulder - crown_bevel_r;
r_emblem_ring    = cap_face_ring_od / 2;
r_leg_out        = (bore_id + fit_offset) / 2;
r_leg_bump       = r_leg_out + bump_protrusion;
r_leg_sleeve_out = r_leg_out - leg_radial_relief_gap;
r_leg_in_root    = r_leg_sleeve_out - leg_wall_root;
r_leg_in_tip     = r_leg_out - leg_wall_tip;
