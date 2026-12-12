# Honda Amaze Wheel Center Cap (`44732-SLC-000`) — Parametric PETG Project

Custom 3D-printable replacement wheel center cap reverse-engineered from caliper measurements by **Shivansh Kakkar** for a 14-inch Honda Amaze steel wheel (Front).

## Key Engineering Fixes Included
1. **Corrected Outer Height Split (`params.scad`):** Separates the measured `21.6 mm` external height (wheel body to logo face) from `steel_collar_rise` (default `4.5 mm` based on wheel geometry → `17.1 mm` exposed dome above the steel collar). Verify the steel collar rise on the empty wheel with a caliper depth rod and tweak that single parameter if needed.
2. **Recessed-Root PETG Flex Legs (`modules_common.scad`):** Instead of stubby `8.8 mm` legs that crack along PETG Z-layers, the 6 cantilever legs are decoupled from the `1.30 mm` outer seating skirt by a `0.65 mm` radial air gap and rooted `4.8 mm` higher inside the dome (`13.6 mm` active flex beam — >55% lower bending strain).
3. **Anti-Creep Wire Ring Groove:** Includes an optional internal groove behind the retention bumps (`-5.8 mm` depth) for a standard ~1.5 mm stainless steel spring/key ring to counteract PETG heat creep on hot front brakes.
4. **Official Honda Emblem (`honda_logo.svg`):** Exact vector mark scaled cleanly inside the `42.9 mm` framing groove, supporting both **OEM Embossed** (`30°` tilt) and **Support-Free Recessed** (flat face-down) modes.

## Build Workflow
1. Run `chmod +x build_stls.sh && ./build_stls.sh` (requires `openscad` in PATH).
2. **Print `out/01_fit_test_ring_flat.stl` FIRST** (~10 min in Black PETG).
3. Scrub loose rust out of the `56.5 mm` steel bore, test by hand, and tune `fit_offset` in `params.scad` (`±0.15 mm` steps) until it presses in with firm thumb pressure and zero wobble.
4. Re-run `./build_stls.sh` and print your chosen final STL:
   - **Closest to OEM:** `out/02_amaze_cap_embossed_30deg.stl` (Tree Supports — Build Plate Only, `5 mm` brim).
   - **Zero Supports / Fastest:** `out/03_amaze_cap_recessed_flat.stl` (prints flat face-down on textured PEI).

## Bambu Studio Settings (A1 Mini — Black PETG)
- **Layer height:** `0.16 mm`
- **Wall loops:** `4` (makes flex legs 100% solid continuous perimeters)
- **Nozzle / Bed:** `245–250°C` / `75°C` (maximize PETG Z-layer weld strength)
- **Outer wall speed:** Cap at `60 mm/s` (do NOT use Ludicrous mode)
- **Supports (Embossed 30° only):** Tree (Auto), **Build Plate Only**, `5 mm` outer brim

## Painting & Installation Protocol
1. Wet-sand outer dome lightly with `400–600` grit sandpaper; wipe with IPA.
2. **Mask the `8.8 mm` flex legs completely with painter's tape** before spraying (paint adds `0.15–0.30 mm` and will break your press-fit).
3. Apply light plastic primer → 2–3 thin coats of matching silver paint → matte/satin clear coat.
4. Before final installation, place two tiny pea-sized dabs of high-temp RTV silicone on opposite leg tips as insurance against front-brake heat creep.
