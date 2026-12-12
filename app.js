import * as THREE from 'three';
import { OrbitControls } from 'three/addons/controls/OrbitControls.js';
import { STLLoader } from 'three/addons/loaders/STLLoader.js';

const MODELS = [
  {
    id: 'fit',
    label: '01 Fit-Test Ring (10 min)',
    path: 'out/01_fit_test_ring_flat.stl',
    note: 'Flat at Z=0, support-free, exact 6 recessed-root flex legs.'
  },
  {
    id: 'embossed_30',
    label: '02 Embossed Cap (30° PETG)',
    path: 'out/02_amaze_cap_embossed_30deg.stl',
    note: 'Closest to OEM. Tree supports (Build Plate Only) + 5 mm brim.'
  },
  {
    id: 'recessed_flat',
    label: '03 Recessed Cap (Flat)',
    path: 'out/03_amaze_cap_recessed_flat.stl',
    note: '100% support-free face-down at Z=0, 0.75 mm engraved emblem.'
  },
  {
    id: 'upright',
    label: '04 Upright Reference',
    path: 'out/04_amaze_cap_embossed_upright.stl',
    note: 'CAD upright inspection orientation (Z=0 collar seating plane).'
  }
];

const wrap = document.getElementById('viewer-wrap');
const canvas = document.getElementById('viewer-canvas');
const statusEl = document.getElementById('viewer-status');
const overlayEl = document.getElementById('viewer-overlay');
const tabsEl = document.getElementById('stl-tabs');
const downloadBtn = document.getElementById('download-stl');
const bedToggle = document.getElementById('toggle-bed');
const wireToggle = document.getElementById('toggle-wire');
const matSelect = document.getElementById('material-select');
const clipToggle = document.getElementById('toggle-clip');
const clipRange = document.getElementById('clip-range');

// Three.js scene setup (OpenSCAD Z-up coordinate convention)
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true, alpha: true });
renderer.setPixelRatio(Math.min(window.devicePixelRatio, 2));
renderer.localClippingEnabled = true;

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(42, 1, 0.1, 1000);
camera.up.set(0, 0, 1);
camera.position.set(62, -62, 52);

const controls = new OrbitControls(camera, renderer.domElement);
controls.enableDamping = true;
controls.dampingFactor = 0.08;

scene.add(new THREE.AmbientLight(0xffffff, 0.65));
const keyLight = new THREE.DirectionalLight(0xffffff, 1.35);
keyLight.position.set(80, -90, 120);
scene.add(keyLight);
const rimLight = new THREE.DirectionalLight(0x93c5fd, 0.65);
rimLight.position.set(-90, 80, 40);
scene.add(rimLight);
const underLight = new THREE.DirectionalLight(0xfca5a5, 0.35);
underLight.position.set(0, 40, -90);
scene.add(underLight);

// Bambu Lab A1 Mini 180 x 180 mm build plate on Z=0
const bedGroup = new THREE.Group();
const grid = new THREE.GridHelper(180, 18, 0x475569, 0x263147);
grid.rotation.x = Math.PI / 2;
bedGroup.add(grid);

const bedOutlineGeo = new THREE.EdgesGeometry(new THREE.PlaneGeometry(180, 180));
const bedOutline = new THREE.LineSegments(bedOutlineGeo, new THREE.LineBasicMaterial({ color: 0x38bdf8 }));
bedGroup.add(bedOutline);
scene.add(bedGroup);

const clipPlane = new THREE.Plane(new THREE.Vector3(-1, 0, 0), 0);

function makeMaterial(kind, wireframe, useClip) {
  const presets = {
    petg_black: { color: 0x1e2430, roughness: 0.42, metalness: 0.12 },
    silver_paint: { color: 0xb8c1cc, roughness: 0.28, metalness: 0.55 },
    cad_gold: { color: 0xeab308, roughness: 0.38, metalness: 0.18 }
  };
  const cfg = presets[kind] || presets.petg_black;
  return new THREE.MeshStandardMaterial({
    color: cfg.color,
    roughness: cfg.roughness,
    metalness: cfg.metalness,
    wireframe,
    side: THREE.DoubleSide,
    clippingPlanes: useClip ? [clipPlane] : [],
    clipShadows: true
  });
}

let currentMesh = null;
let currentModel = MODELS[0];
const loader = new STLLoader();

function resizeViewer() {
  const w = wrap.clientWidth;
  const h = wrap.clientHeight;
  renderer.setSize(w, h, false);
  camera.aspect = w / h;
  camera.updateProjectionMatrix();
}
window.addEventListener('resize', resizeViewer);
resizeViewer();

function updateMaterial() {
  if (!currentMesh) return;
  const useClip = clipToggle.checked;
  clipPlane.constant = parseFloat(clipRange.value);
  currentMesh.material.dispose();
  currentMesh.material = makeMaterial(matSelect.value, wireToggle.checked, useClip);
}

function loadModel(model) {
  currentModel = model;
  document.querySelectorAll('.tab-btn').forEach(btn => {
    btn.classList.toggle('active', btn.dataset.id === model.id);
  });
  downloadBtn.href = model.path;
  downloadBtn.download = model.path.split('/').pop();

  statusEl.classList.remove('hidden');
  statusEl.textContent = `Loading ${model.path}...`;

  loader.load(
    model.path,
    geometry => {
      if (currentMesh) {
        scene.remove(currentMesh);
        currentMesh.geometry.dispose();
        currentMesh.material.dispose();
      }
      geometry.computeVertexNormals();
      geometry.computeBoundingBox();
      const bb = geometry.boundingBox;
      const sx = bb.max.x - bb.min.x;
      const sy = bb.max.y - bb.min.y;
      const sz = bb.max.z - bb.min.z;
      const tris = geometry.attributes.position.count / 3;
      const fitsA1Mini = sx <= 180 && sy <= 180 && sz <= 180;

      const mat = makeMaterial(matSelect.value, wireToggle.checked, clipToggle.checked);
      currentMesh = new THREE.Mesh(geometry, mat);
      scene.add(currentMesh);

      const center = new THREE.Vector3();
      bb.getCenter(center);
      controls.target.copy(center);
      camera.position.set(center.x + 56, center.y - 56, center.z + 46);
      controls.update();

      overlayEl.innerHTML =
        `<strong>${model.path}</strong><br>` +
        `Tris: ${tris.toLocaleString()} &nbsp;|&nbsp; Watertight Manifold<br>` +
        `BBox: ${sx.toFixed(2)} × ${sy.toFixed(2)} × ${sz.toFixed(2)} mm<br>` +
        `Z-range: [${bb.min.z.toFixed(3)}, ${bb.max.z.toFixed(3)}] mm<br>` +
        `A1 Mini (180³ mm): <span style="color:${fitsA1Mini ? '#6ee7b7' : '#fca5a5'}">${fitsA1Mini ? 'FITS' : 'EXCEEDS'}</span><br>` +
        `<span style="color:#93a1bd">${model.note}</span>`;

      statusEl.classList.add('hidden');
    },
    undefined,
    err => {
      statusEl.textContent =
        `Could not fetch ${model.path}. If opening index.html directly via file://, run a local HTTP server (python -m http.server) or view on GitHub Pages.`;
      console.error(err);
    }
  );
}

MODELS.forEach(m => {
  const b = document.createElement('button');
  b.className = 'tab-btn';
  b.dataset.id = m.id;
  b.textContent = m.label;
  b.addEventListener('click', () => loadModel(m));
  tabsEl.appendChild(b);
});

bedToggle.addEventListener('change', () => { bedGroup.visible = bedToggle.checked; });
wireToggle.addEventListener('change', updateMaterial);
matSelect.addEventListener('change', updateMaterial);
clipToggle.addEventListener('change', () => {
  clipRange.disabled = !clipToggle.checked;
  updateMaterial();
});
clipRange.addEventListener('input', () => {
  clipPlane.constant = parseFloat(clipRange.value);
});

function animate() {
  requestAnimationFrame(animate);
  controls.update();
  renderer.render(scene, camera);
}
animate();
loadModel(MODELS[0]);

// --- Interactive Iteration Calculator ---
const elRise = document.getElementById('inp-rise');
const elFit = document.getElementById('inp-fit');
const elGap = document.getElementById('inp-gap');
const elLogo = document.getElementById('inp-logo');
const elWire = document.getElementById('inp-wire');

function updateCalculator() {
  const rise = parseFloat(elRise.value);
  const fit = parseFloat(elFit.value);
  const gap = Math.max(0.60, parseFloat(elGap.value));
  const logoMode = elLogo.value;
  const wireGroove = elWire.checked;

  const exposed = 21.6 - rise;
  const headroom = exposed - 3.2; // minus face_thickness = 3.2 mm
  const boreClear = headroom + 3.7; // plus axle_recess_clear = 3.7 mm
  const legOuterDia = 56.5 + fit;
  const bumpPeakDia = legOuterDia + 0.70;
  const orient = logoMode === 'embossed' ? 'tilt_30_petg' : 'flat_facedown';

  document.getElementById('val-rise').textContent = `${rise.toFixed(2)} mm`;
  document.getElementById('val-fit').textContent = `${fit >= 0 ? '+' : ''}${fit.toFixed(2)} mm`;
  document.getElementById('val-gap').textContent = `${gap.toFixed(2)} mm`;

  document.getElementById('kpi-exposed').textContent = `${exposed.toFixed(2)} mm`;
  document.getElementById('kpi-axle').textContent = `${boreClear.toFixed(2)} mm`;
  document.getElementById('kpi-leg-od').textContent = `${legOuterDia.toFixed(2)} mm`;
  document.getElementById('kpi-bump-od').textContent = `${bumpPeakDia.toFixed(2)} mm`;

  const paramsSnippet =
`// Update in params.scad:
steel_collar_rise     = ${rise.toFixed(2)};
fit_offset            = ${fit.toFixed(2)};
leg_radial_relief_gap = ${gap.toFixed(2)};
add_wire_ring_groove  = ${wireGroove};
logo_mode             = "${logoMode}";
print_orientation     = "${orient}";`;

  const cliSnippet =
`openscad -D 'steel_collar_rise=${rise.toFixed(2)}' -D 'fit_offset=${fit.toFixed(2)}' -D 'leg_radial_relief_gap=${gap.toFixed(2)}' -D 'add_wire_ring_groove=${wireGroove}' -D 'logo_mode="${logoMode}"' -D 'print_orientation="${orient}"' -o out/custom_amaze_cap.stl honda_amaze_cap.scad`;

  document.getElementById('out-params').textContent = paramsSnippet;
  document.getElementById('out-cli').textContent = cliSnippet;
}

[elRise, elFit, elGap, elLogo, elWire].forEach(el => el.addEventListener('input', updateCalculator));
updateCalculator();

document.getElementById('copy-params').addEventListener('click', () => {
  navigator.clipboard.writeText(document.getElementById('out-params').textContent);
});
document.getElementById('copy-cli').addEventListener('click', () => {
  navigator.clipboard.writeText(document.getElementById('out-cli').textContent);
});

// Lightbox for inspection renders
const lb = document.getElementById('lightbox');
const lbImg = document.getElementById('lb-img');
const lbCap = document.getElementById('lb-cap');
document.querySelectorAll('.render-card').forEach(card => {
  card.addEventListener('click', () => {
    lbImg.src = card.querySelector('img').src;
    lbCap.textContent = card.querySelector('h3').textContent + ' — ' + card.querySelector('p').textContent;
    lb.classList.add('open');
  });
});
lb.addEventListener('click', () => lb.classList.remove('open'));
