// Lighting catalog and 3D fixture builders.
// All fixtures are built for a physical tank size (TANK.w/h/d in dm) so a nano
// clip light looks small on a 90 L tank and pendant wires rise above the rim.
import * as THREE from 'three';

export const LIGHTS = {
  nanoClip: {
    label: 'Nano clip LED', short: 'Nano clip', powerW: 8, coverage: 3.0, factor: 0.85,
    tint: 0xe6fbff, note: 'Compact clip-on light for nano and mini tanks.'
  },
  slimLed: {
    label: 'Slim LED bar', short: 'Slim bar', powerW: 18, coverage: 4.5, factor: 0.97,
    tint: 0xebfbff, note: 'Low-profile bar for 30–45 cm tanks.'
  },
  fullSpectrum: {
    label: 'Full-spectrum planted LED', short: 'Full spectrum', powerW: 30, coverage: 5.5, factor: 1.12,
    tint: 0xfff1d6, note: 'Warm planted-spectrum bar with strong output.'
  },
  pendant: {
    label: 'Pendant LED', short: 'Pendant', powerW: 45, coverage: 6.5, factor: 1.25,
    tint: 0xfff4e2, note: 'Suspended fixture for taller 60–90 L tanks.'
  },
  twinBar: {
    label: 'Twin-tube LED bar', short: 'Twin tube', powerW: 55, coverage: 7.0, factor: 1.38,
    tint: 0xf2fbff, note: 'High-output twin-tube bar for 90 L tanks.'
  }
};

// Effective light at the substrate, normalised so ~1.0 is enough for most
// high-tech plants and light-hungry carpets. Dimmer = 0..100.
export function lightingMetrics(modelId, TANK, dim) {
  const light = LIGHTS[modelId] || LIGHTS.fullSpectrum;
  const width = TANK.w, depthCm = TANK.h * 10;
  const coverage = Math.max(0.5, Math.min(1, light.coverage / width));
  const depthFactor = Math.max(0.7, Math.min(1.4, 30 / depthCm));
  const d = Math.max(0, Math.min(100, Number(dim) || 0)) / 100;
  const intensity = light.factor * coverage * depthFactor * d;
  return { light, coverage, depthFactor, dim: d, intensity };
}

function stripMaterial(hex) {
  return new THREE.MeshBasicMaterial({ color: hex, toneMapped: false });
}
function box(w, h, d, mat, x, y, z) {
  const m = new THREE.Mesh(new THREE.BoxGeometry(w, h, d), mat);
  m.position.set(x, y, z);
  return m;
}
function tube(len, radius, mat, x, y, z) {
  const m = new THREE.Mesh(new THREE.CylinderGeometry(radius, radius, len, 12), mat);
  m.rotation.z = Math.PI / 2;
  m.position.set(x, y, z);
  return m;
}

function buildFixtures(TANK) {
  const W = TANK.w, D = TANK.d, top = TANK.h / 2;
  const housing = new THREE.MeshStandardMaterial({ color: 0x0b1114, roughness: 0.5, metalness: 0.35 });
  const legMat = new THREE.MeshStandardMaterial({ color: 0x131b1f, roughness: 0.6, metalness: 0.2 });
  const fixtures = {};
  const strips = [];
  const mark = (mesh, color) => {
    strips.push({ mesh, base: new THREE.Color(color) });
    return mesh;
  };

  // --- Nano clip LED: small bar on a clip arm at the right rim ---
  {
    const g = new THREE.Group();
    const barW = Math.max(0.9, Math.min(W * 0.58, 2.4));
    const barY = top + 0.52;
    const armX = W / 2 + 0.035;
    g.add(box(barW, 0.05, 0.20, housing, 0, barY, 0));
    g.add(mark(box(barW * 0.84, 0.012, 0.14, stripMaterial(LIGHTS.nanoClip.tint), 0, barY - 0.034, 0), LIGHTS.nanoClip.tint));
    g.add(box(0.045, 0.50, 0.07, legMat, armX, top + 0.25, 0));
    g.add(box(0.075, 0.04, 0.18, legMat, armX, top + 0.02, 0));
    const bracketW = Math.max(0.08, armX - barW / 2);
    g.add(box(bracketW, 0.045, 0.07, legMat, barW / 2 + bracketW / 2, barY, 0));
    fixtures.nanoClip = g;
  }

  // --- Slim LED bar: low profile, small feet on the rim ---
  {
    const g = new THREE.Group();
    const barW = W * 0.82;
    const y = top + 0.24;
    g.add(box(barW, 0.065, 0.26, housing, 0, y, 0));
    g.add(mark(box(barW * 0.92, 0.012, 0.18, stripMaterial(LIGHTS.slimLed.tint), 0, y - 0.043, 0), LIGHTS.slimLed.tint));
    for (const s of [-1, 1]) {
      g.add(box(0.055, 0.21, 0.12, legMat, s * (barW / 2 - 0.06), top + 0.105, 0));
    }
    fixtures.slimLed = g;
  }

  // --- Full-spectrum planted LED: deeper housing with warm strip ---
  {
    const g = new THREE.Group();
    const barW = W * 0.86;
    const y = top + 0.42;
    g.add(box(barW, 0.10, 0.32, housing, 0, y, 0));
    g.add(box(barW * 0.99, 0.035, 0.35, legMat, 0, y - 0.045, 0));
    g.add(mark(box(barW * 0.86, 0.014, 0.22, stripMaterial(LIGHTS.fullSpectrum.tint), 0, y - 0.07, 0), LIGHTS.fullSpectrum.tint));
    for (const s of [-1, 1]) {
      g.add(box(0.06, 0.34, 0.15, legMat, s * (barW / 2 - 0.10), top + 0.17, 0));
    }
    fixtures.fullSpectrum = g;
  }

  // --- Pendant LED: suspended above the tank, wires fading upward ---
  {
    const g = new THREE.Group();
    const barW = Math.min(W * 0.72, 4.6);
    const y = top + 0.80;
    g.add(box(barW, 0.13, 0.32, housing, 0, y, 0));
    g.add(box(barW * 0.36, 0.05, 0.22, legMat, 0, y + 0.085, 0));
    g.add(mark(box(barW * 0.82, 0.014, 0.22, stripMaterial(LIGHTS.pendant.tint), 0, y - 0.073, 0), LIGHTS.pendant.tint));
    for (const s of [-1, 1]) {
      const wire = new THREE.Mesh(new THREE.CylinderGeometry(0.012, 0.012, 0.46, 6), legMat);
      wire.position.set(s * barW * 0.30, top + 1.10, 0);
      g.add(wire);
    }
    fixtures.pendant = g;
  }

  // --- Twin-tube LED bar: two emissive tubes in a shallow spine ---
  {
    const g = new THREE.Group();
    const barW = W * 0.88;
    const y = top + 0.31;
    g.add(box(barW, 0.05, 0.36, housing, 0, y, 0));
    for (const z of [-0.115, 0.115]) {
      g.add(mark(tube(barW * 0.94, 0.034, stripMaterial(LIGHTS.twinBar.tint), 0, y - 0.058, z), LIGHTS.twinBar.tint));
    }
    for (const s of [-1, 1]) {
      g.add(box(0.06, 0.29, 0.14, legMat, s * (barW / 2 - 0.10), top + 0.145, 0));
    }
    fixtures.twinBar = g;
  }

  return { fixtures, strips };
}

export function createLighting(parent, TANK, opts = {}) {
  const root = new THREE.Group();
  root.name = 'lighting-fixtures';
  parent.add(root);
  const { fixtures, strips } = buildFixtures(TANK);
  for (const g of Object.values(fixtures)) {
    g.visible = false;
    root.add(g);
  }
  let model = null;
  let powerOn = opts.on !== false;
  let powerDim = Number.isFinite(opts.dim) ? opts.dim : 80;

  function setPower(on, dim) {
    powerOn = !!on;
    powerDim = Math.max(0, Math.min(100, Number(dim) || 0));
    const k = powerOn ? powerDim / 100 : 0;
    const v = 0.05 + 0.95 * k;
    for (const s of strips) {
      s.mesh.material.color.setRGB(s.base.r * v, s.base.g * v, s.base.b * v);
    }
  }
  function setModel(kind) {
    if (!fixtures[kind]) kind = 'fullSpectrum';
    for (const k of Object.keys(fixtures)) fixtures[k].visible = (k === kind);
    model = kind;
    setPower(powerOn, powerDim);
    return model;
  }
  setModel(fixtures[opts.model] ? opts.model : 'fullSpectrum');
  setPower(powerOn, powerDim);

  return {
    root,
    fixtures,
    strips,
    setModel,
    setPower,
    get model() { return model; }
  };
}
