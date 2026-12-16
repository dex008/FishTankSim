// TankSim substrate beds: natural / white / black sand, aqua soil and river gravel.
// Creates the slab under the tank and lets the UI switch its texture at runtime.
import * as THREE from 'three';

export const SUBSTRATES = {
  natural: { label: 'Natural sand', kind: 'sand', base: [176, 152, 112], dark: [105, 84, 54], light: [214, 190, 145] },
  white: { label: 'White sand', kind: 'sand', base: [229, 222, 206], dark: [184, 174, 152], light: [248, 243, 232] },
  black: { label: 'Black sand', kind: 'sand', base: [38, 39, 41], dark: [18, 19, 20], light: [94, 89, 81] },
  soil: { label: 'Aqua soil', kind: 'soil', base: [42, 32, 22], colors: [[28, 20, 13], [58, 41, 27], [78, 56, 36], [45, 33, 23]] },
  gravel: { label: 'River gravel', kind: 'gravel', base: [82, 76, 65], colors: [[155, 147, 130], [121, 113, 98], [176, 166, 148], [100, 92, 80], [146, 128, 102], [76, 70, 60], [121, 106, 86], [200, 190, 168]] }
};

function mulberry32(seed) {
  return function () {
    seed |= 0; seed = (seed + 0x6d2b79f5) | 0;
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
    t = (t + Math.imul(t ^ (t >>> 39), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
function hash2(x, y) {
  const n = Math.sin(x * 127.1 + y * 311.7) * 43758.5453;
  return n - Math.floor(n);
}
function vnoise(x, y) {
  const xi = Math.floor(x), yi = Math.floor(y);
  const xf = x - xi, yf = y - yi;
  const u = xf * xf * (3 - 2 * xf), v = yf * yf * (3 - 2 * yf);
  return hash2(xi, yi) * (1 - u) * (1 - v) + hash2(xi + 1, yi) * u * (1 - v)
    + hash2(xi, yi + 1) * (1 - u) * v + hash2(xi + 1, yi + 1) * u * v;
}

function normalFromHeight(heightCanvas, strength = 2.5) {
  const w = heightCanvas.width, h = heightCanvas.height;
  const src = heightCanvas.getContext('2d').getImageData(0, 0, w, h).data;
  const out = document.createElement('canvas'); out.width = w; out.height = h;
  const octx = out.getContext('2d');
  const img = octx.createImageData(w, h);
  const at = (x, y) => {
    x = (x + w) % w; y = (y + h) % h;
    return src[(y * w + x) * 4] / 255;
  };
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const dxv = (at(x + 1, y) - at(x - 1, y)) * strength;
      const dyv = (at(x, y + 1) - at(x, y - 1)) * strength;
      let nx = -dxv, ny = -dyv, nz = 1;
      const inv = 1 / Math.sqrt(nx * nx + ny * ny + nz * nz);
      nx *= inv; ny *= inv; nz *= inv;
      const i = (y * w + x) * 4;
      img.data[i] = (nx * 0.5 + 0.5) * 255;
      img.data[i + 1] = (ny * 0.5 + 0.5) * 255;
      img.data[i + 2] = (nz * 0.5 + 0.5) * 255;
      img.data[i + 3] = 255;
    }
  }
  octx.putImageData(img, 0, 0);
  const t = new THREE.CanvasTexture(out);
  t.colorSpace = THREE.NoColorSpace;
  t.flipY = false;
  t.wrapS = t.wrapT = THREE.RepeatWrapping;
  t.anisotropy = 8;
  return t;
}

const cache = {};

function makeTextures(kind) {
  if (cache[kind]) return cache[kind];
  const def = SUBSTRATES[kind];
  const W = 512, H = 512;
  const colorCanvas = document.createElement('canvas'); colorCanvas.width = W; colorCanvas.height = H;
  const heightCanvas = document.createElement('canvas'); heightCanvas.width = W; heightCanvas.height = H;
  const cctx = colorCanvas.getContext('2d');
  const hctx = heightCanvas.getContext('2d');
  const rng = mulberry32(kind.length * 919 + 41);

  if (def.kind === 'sand') {
    const img = cctx.createImageData(W, H);
    const himg = hctx.createImageData(W, H);
    const base = def.base, dark = def.dark, light = def.light;
    for (let y = 0; y < H; y++) {
      for (let x = 0; x < W; x++) {
        const n = vnoise(x * 0.09 + 3.1, y * 0.09 + 7.7);
        const g = rng();
        let t = (n - 0.5) * 0.45 + (g - 0.5);
        // occasional darker / lighter grains
        const grain = rng() < 0.035 ? (rng() < 0.5 ? -0.75 : 0.65) : 0;
        const f = Math.max(0, Math.min(1, 0.5 + t * 0.45 + grain * 0.35));
        const c = f < 0.5 ? [base[0] + (dark[0] - base[0]) * (0.5 - f) * 2, base[1] + (dark[1] - base[1]) * (0.5 - f) * 2, base[2] + (dark[2] - base[2]) * (0.5 - f) * 2]
          : [base[0] + (light[0] - base[0]) * (f - 0.5) * 2, base[1] + (light[1] - base[1]) * (f - 0.5) * 2, base[2] + (light[2] - base[2]) * (f - 0.5) * 2];
        const i = (y * W + x) * 4;
        img.data[i] = c[0]; img.data[i + 1] = c[1]; img.data[i + 2] = c[2]; img.data[i + 3] = 255;
        const hv = 0.35 + 0.35 * g + 0.3 * n;
        himg.data[i] = himg.data[i + 1] = himg.data[i + 2] = hv * 255; himg.data[i + 3] = 255;
      }
    }
    cctx.putImageData(img, 0, 0);
    hctx.putImageData(himg, 0, 0);
    // a few larger grains / bits of debris
    for (let k = 0; k < 900; k++) {
      const x = rng() * W, y = rng() * H, r = 0.8 + rng() * 2.6;
      const c = def.kind === 'sand' && rng() < 0.5 ? def.dark : def.light;
      cctx.fillStyle = `rgba(${c[0]},${c[1]},${c[2]},${0.35 + rng() * 0.3})`;
      cctx.beginPath(); cctx.arc(x, y, r, 0, Math.PI * 2); cctx.fill();
      hctx.fillStyle = `rgba(255,255,255,${0.2 + rng() * 0.2})`;
      hctx.beginPath(); hctx.arc(x, y, r, 0, Math.PI * 2); hctx.fill();
    }
  } else {
    // soil / gravel: draw rounded granules / pebbles
    cctx.fillStyle = `rgb(${def.base[0]},${def.base[1]},${def.base[2]})`;
    cctx.fillRect(0, 0, W, H);
    hctx.fillStyle = '#303030';
    hctx.fillRect(0, 0, W, H);
    const count = def.kind === 'soil' ? 4800 : 760;
    const minR = def.kind === 'soil' ? 1.2 : 4.5;
    const maxR = def.kind === 'soil' ? 4.4 : 13.5;
    for (let k = 0; k < count; k++) {
      const x = rng() * W, y = rng() * H, rx = minR + rng() * (maxR - minR), ry = rx * (0.65 + rng() * 0.5);
      const col = def.colors[Math.floor(rng() * def.colors.length)];
      const rot = rng() * Math.PI;
      // dark gap / shadow
      cctx.fillStyle = 'rgba(8,7,5,0.35)';
      cctx.beginPath(); cctx.ellipse(x + rx * 0.16, y + ry * 0.18, rx * 1.05, ry * 1.05, rot, 0, Math.PI * 2); cctx.fill();
      cctx.fillStyle = `rgb(${col[0]},${col[1]},${col[2]})`;
      cctx.beginPath(); cctx.ellipse(x, y, rx, ry, rot, 0, Math.PI * 2); cctx.fill();
      // highlight
      cctx.fillStyle = 'rgba(255,245,220,0.10)';
      cctx.beginPath(); cctx.ellipse(x - rx * 0.25, y - ry * 0.25, rx * 0.45, ry * 0.35, rot, 0, Math.PI * 2); cctx.fill();
      // height lump
      const gv = 108 + rng() * 120;
      hctx.fillStyle = `rgb(${gv},${gv},${gv})`;
      hctx.beginPath(); hctx.ellipse(x, y, rx, ry, rot, 0, Math.PI * 2); hctx.fill();
    }
    // subtle mottling
    for (let k = 0; k < 20; k++) {
      const x = rng() * W, y = rng() * H, r = 40 + rng() * 80;
      const g = cctx.createRadialGradient(x, y, 0, x, y, r);
      g.addColorStop(0, rng() < 0.5 ? 'rgba(0,0,0,0.08)' : 'rgba(255,230,190,0.05)');
      g.addColorStop(1, 'rgba(0,0,0,0)');
      cctx.fillStyle = g; cctx.fillRect(x - r, y - r, r * 2, r * 2);
    }
  }

  const map = new THREE.CanvasTexture(colorCanvas);
  map.colorSpace = THREE.SRGBColorSpace;
  map.flipY = false;
  map.wrapS = map.wrapT = THREE.RepeatWrapping;
  map.repeat.set(2.1, 1.5);
  map.anisotropy = 8;
  map.needsUpdate = true;
  const normalMap = normalFromHeight(heightCanvas, def.kind === 'sand' ? 1.4 : 2.6);
  normalMap.repeat.set(2.1, 1.5);
  normalMap.needsUpdate = true;
  const out = { map, normalMap };
  cache[kind] = out;
  return out;
}

export function createSubstrate(scene, TANK) {
  const W = TANK.w + 0.4, H = 0.35, D = TANK.d + 0.4;
  const material = new THREE.MeshStandardMaterial({
    map: makeTextures('natural').map,
    normalMap: makeTextures('natural').normalMap,
    normalScale: new THREE.Vector2(0.8, 0.8),
    roughness: 0.95,
    metalness: 0.0
  });
  const mesh = new THREE.Mesh(new THREE.BoxGeometry(W, H, D), material);
  mesh.position.y = -TANK.h / 2 - 0.12;
  mesh.receiveShadow = true;
  mesh.name = 'substrate';
  scene.add(mesh);

  let current = 'natural';
  function setType(kind) {
    if (!SUBSTRATES[kind]) return current;
    const t = makeTextures(kind);
    material.map = t.map;
    material.normalMap = t.normalMap;
    material.normalMap.repeat.set(2.1, 1.5);
    material.normalScale.set(kind === 'gravel' || kind === 'soil' ? 1.0 : 0.7, kind === 'gravel' || kind === 'soil' ? 1.0 : 0.7);
    material.needsUpdate = true;
    current = kind;
    return current;
  }
  return { mesh, setType, get type() { return current; } };
}
