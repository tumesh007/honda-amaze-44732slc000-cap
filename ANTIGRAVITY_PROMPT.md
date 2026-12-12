# Google Antigravity Prompt — Honda Amaze Wheel Center Cap (`44732-SLC-000`)

Copy and paste everything below the line into Google Antigravity inside the extracted project folder:

---

You are my mechanical CAD & OpenSCAD engineering agent working on a 3D-printed Black PETG replacement wheel center cap (OEM Honda `44732-SLC-000`) for a 14-inch steel wheel on a Honda Amaze, printed on a Bambu Lab A1 Mini.

### Workspace Files
- `params.scad` — Single source of truth for Shivansh's verified caliper measurements (`specs.json`).
- `modules_common.scad` — PETG-optimized 6-leg recessed-root cantilever retention mechanism (`13.6 mm` active flex length, `0.65 mm` radial relief gap, `8.8 mm` bore insertion depth, internal anti-creep wire-ring groove).
- `fit_test_ring.scad` — 10-minute flat, support-free bore fit-test ring using the exact same leg spring geometry.
- `honda_amaze_cap.scad` — Full parametric dome cap importing the official `honda_logo.svg`.
- `build_stls.sh` — CLI export script.

### Your Tasks
1. **Verify OpenSCAD Build & Mesh Manifoldness:**
   - Check that `openscad` is installed in the environment and run `./build_stls.sh`.
   - Confirm zero syntax errors, zero warnings, and that every exported STL in `./out/` is a single watertight manifold mesh (verify bounding box dimensions in mm via Python `trimesh` or `numpy-stl`, or OpenSCAD `--summary all`).
   - Specifically verify:
     - `01_fit_test_ring_flat.stl`: XY ≈ `59.1 × 59.1 mm`, Z ≈ `16.4 mm`, bottom face flat at `Z = 0`.
     - `02_amaze_cap_embossed_30deg.stl`: XY/Z fits inside `180 × 180 mm` A1 Mini bed, Honda emblem cleanly merged into front dome with zero floating shells.
     - `03_amaze_cap_recessed_flat.stl`: Bottom face flat at `Z = 0`, Honda emblem cleanly subtracted `0.75 mm` deep.
2. **Generate Visual Orthographic & Cross-Section Renders:**
   - Render 4 PNG inspection shots into `./renders/` using `openscad --imgsize=1200,900`:
     1. Front isometric view of `honda_amaze_cap.scad` (`print_orientation="upright"`, `logo_mode="embossed"`).
     2. Rear isometric view showing the 6 recessed-root flex legs, radial relief gap, and wire-ring groove.
     3. Half cross-section (`show_cross_section=true`, `show_ghost_hub=true`) proving the `8.8 mm` legs clear the `9.8 mm` hub backing, the `0.65 mm` flex gap does not merge, and the dome clears the `3.7 mm` CV axle nut.
     4. Top/side view of `fit_test_ring.scad`.
3. **Interactive Iteration Readiness:**
   - Wait for my two real-world updates before finalizing the production STL:
     - Exact measured `steel_collar_rise` (mm) on the empty wheel (to replace the `4.5 mm` estimate so total height from wheel body matches `21.6 mm` exactly).
     - `fit_offset` adjustment (mm) after I test-fit `01_fit_test_ring_flat.stl` in the cleaned `56.5 mm` steel bore.
   - Do NOT alter the Honda logo SVG geometry or drop the recessed-root flex gap below `0.60 mm` (needed for 0.4 mm nozzle PETG clearance).
