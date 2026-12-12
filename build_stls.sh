#!/usr/bin/env bash
set -euo pipefail

mkdir -p out

echo "[1/4] Rendering 10-minute PETG Fit-Test Ring..."
openscad -o out/01_fit_test_ring_flat.stl fit_test_ring.scad

echo "[2/4] Rendering OEM Embossed Cap (30-deg PETG Tilt for Tree Supports)..."
openscad -D 'logo_mode="embossed"' -D 'print_orientation="tilt_30_petg"'   -o out/02_amaze_cap_embossed_30deg.stl honda_amaze_cap.scad

echo "[3/4] Rendering Support-Free Recessed Cap (Flat Face-Down)..."
openscad -D 'logo_mode="recessed"' -D 'print_orientation="flat_facedown"'   -o out/03_amaze_cap_recessed_flat.stl honda_amaze_cap.scad

echo "[4/4] Rendering Upright Preview STL (for inspection / manual Bambu tilting)..."
openscad -D 'logo_mode="embossed"' -D 'print_orientation="upright"'   -o out/04_amaze_cap_embossed_upright.stl honda_amaze_cap.scad

echo "Done! All STLs exported to ./out/"
ls -lh out/
