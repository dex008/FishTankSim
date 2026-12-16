// TankSim hardscape + plants.
// Everything here is procedural: stones, wood, and 10 aquatic plant species with
// their own leaf shapes, textures and animation metadata.
import * as THREE from 'three';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

const TAU = Math.PI * 2;
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const lerp = (a, b, t) => a + (b - a) * t;
const smoothstep = (a, b, x) => {
  const t = clamp((x - a) / (b - a), 0, 1);
  return t * t * (3 - 2 * t);
};
const mixCol = (a, b, t) => [lerp(a[0], b[0], t), lerp(a[1], b[1], t), lerp(a[2], b[2], t)];
const css = (c, a = 1) => `rgba(${Math.round(c[0])},${Math.round(c[1])},${Math.round(c[2])},${a})`;

function mulberry32(seed) {
  return function () {
    seed |= 0; seed = (seed + 0x6d2b79f5) | 0;
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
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
function fbm2(x, y, oct = 4) {
  let a = 0.5, f = 1, s = 0, n = 0;
  for (let i = 0; i < oct; i++) { s += a * vnoise(x * f, y * f); n += a; a *= 0.5; f *= 2.03; }
  return s / n;
}
function hash3(x, y, z) {
  const n = Math.sin(x * 127.1 + y * 311.7 + z * 74.7) * 43758.5453;
  return n - Math.floor(n);
}
function vnoise3(x, y, z) {
  const xi = Math.floor(x), yi = Math.floor(y), zi = Math.floor(z);
  const xf = x - xi, yf = y - yi, zf = z - zi;
  const u = xf * xf * (3 - 2 * xf), v = yf * yf * (3 - 2 * yf), w = zf * zf * (3 - 2 * zf);
  const c000 = hash3(xi, yi, zi), c100 = hash3(xi + 1, yi, zi);
  const c010 = hash3(xi, yi + 1, zi), c110 = hash3(xi + 1, yi + 1, zi);
  const c001 = hash3(xi, yi, zi + 1), c101 = hash3(xi + 1, yi, zi + 1);
  const c011 = hash3(xi, yi + 1, zi + 1), c111 = hash3(xi + 1, yi + 1, zi + 1);
  const x00 = lerp(c000, c100, u), x10 = lerp(c010, c110, u);
  const x01 = lerp(c001, c101, u), x11 = lerp(c011, c111, u);
  return lerp(lerp(x00, x10, v), lerp(x01, x11, v), w);
}
function fbm3(x, y, z, oct = 4) {
  let a = 0.5, f = 1, s = 0, n = 0;
  for (let i = 0; i < oct; i++) { s += a * vnoise3(x * f, y * f, z * f); n += a; a *= 0.5; f *= 2.07; }
  return s / n;
}
function ridge3(x, y, z, oct = 3) {
  let a = 0.5, f = 1, s = 0, n = 0;
  for (let i = 0; i < oct; i++) {
    const v = 1 - Math.abs(2 * vnoise3(x * f, y * f, z * f) - 1);
    s += a * v * v; n += a; a *= 0.5; f *= 2.1;
  }
  return s / n;
}

// ---------------------------------------------------------------------------
// Canvas texture helpers
// ---------------------------------------------------------------------------
function makeCanvas(w, h) {
  const c = document.createElement('canvas');
  c.width = w; c.height = h;
  return c;
}
function texFromCanvas(canvas, srgb = true, repeat = true) {
  const t = new THREE.CanvasTexture(canvas);
  t.colorSpace = srgb ? THREE.SRGBColorSpace : THREE.NoColorSpace;
  t.flipY = false;
  t.wrapS = t.wrapT = repeat ? THREE.RepeatWrapping : THREE.ClampToEdgeWrapping;
  t.anisotropy = 8;
  t.needsUpdate = true;
  return t;
}
function normalFromHeight(heightCanvas, strength = 3.0) {
  const w = heightCanvas.width, h = heightCanvas.height;
  const src = heightCanvas.getContext('2d').getImageData(0, 0, w, h).data;
  const out = makeCanvas(w, h);
  const octx = out.getContext('2d');
  const img = octx.createImageData(w, h);
  const at = (x, y) => {
    x = (x + w) % w; y = (y + h) % h;
    return src[(y * w + x) * 4] / 255;
  };
  for (let y = 0; y < h; y++) {
    for (let x = 0; x < w; x++) {
      const dx = (at(x + 1, y) - at(x - 1, y)) * strength;
      const dy = (at(x, y + 1) - at(x, y - 1)) * strength;
      let nx = -dx, ny = -dy, nz = 1;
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
  const t = texFromCanvas(out, false, true);
  return t;
}

// ---------------------------------------------------------------------------
// Rocks
// ---------------------------------------------------------------------------
export const STONES = {
  seiryu: { label: 'Seiryu stone', pal: { dark: [52, 65, 73], light: [128, 143, 148], accent: [190, 201, 202], vein: [214, 221, 218] }, rough: 0.82, seg: 58, noiseAmp: 0.30, ridgeAmp: 0.32, freq: 1.4, planes: 3, aniso: [1.0, 0.78, 0.62], veinCount: 9, darkVeinCount: 5, pitCount: 10, style: 'seiryu' },
  dragon: { label: 'Dragon stone (Ohko)', pal: { dark: [76, 55, 34], light: [153, 114, 68], accent: [181, 142, 83], vein: [54, 38, 22] }, rough: 0.94, seg: 58, noiseAmp: 0.36, ridgeAmp: 0.28, freq: 2.0, planes: 2, aniso: [1.0, 0.76, 0.70], veinCount: 0, darkVeinCount: 8, pitCount: 34, style: 'dragon' },
  lava: { label: 'Lava rock', pal: { dark: [22, 21, 21], light: [66, 44, 36], accent: [96, 53, 36], vein: [10, 10, 10] }, rough: 1.0, seg: 58, noiseAmp: 0.48, ridgeAmp: 0.22, freq: 3.4, planes: 0, aniso: [0.95, 0.82, 0.8], veinCount: 0, darkVeinCount: 0, pitCount: 70, style: 'lava' },
  manten: { label: 'Manten stone', pal: { dark: [42, 46, 50], light: [97, 104, 109], accent: [150, 158, 162], vein: [213, 211, 202] }, rough: 0.78, seg: 58, noiseAmp: 0.20, ridgeAmp: 0.16, freq: 1.6, planes: 4, aniso: [1.0, 0.68, 0.56], veinCount: 5, darkVeinCount: 2, pitCount: 8, style: 'manten' },
  ryuo: { label: 'Ryuoh stone', pal: { dark: [62, 53, 40], light: [141, 122, 91], accent: [186, 166, 123], vein: [66, 52, 36] }, rough: 0.9, seg: 58, noiseAmp: 0.26, ridgeAmp: 0.2, freq: 1.8, planes: 3, aniso: [0.92, 0.86, 0.68], veinCount: 0, darkVeinCount: 4, pitCount: 14, style: 'ryuo' }
};

const rockTexCache = {};
function rockTextures(type) {
  if (rockTexCache[type]) return rockTexCache[type];
  const cfg = STONES[type], pal = cfg.pal;
  const W = 512, H = 256;
  const cc = makeCanvas(W, H), hc = makeCanvas(W, H);
  const cctx = cc.getContext('2d'), hctx = hc.getContext('2d');
  const colorData = cctx.createImageData(W, H), heightData = hctx.createImageData(W, H);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = x / W, v = y / H;
      let n = fbm2(u * cfg.freq * 2.2 + 1.1, v * cfg.freq * 1.6 + 3.7, 5);
      let n2 = fbm2(u * cfg.freq * 7 + 4.2, v * cfg.freq * 5 + 1.6, 4);
      let c = mixCol(pal.dark, pal.light, smoothstep(0.25, 0.78, n));
      c = mixCol(c, pal.accent, smoothstep(0.62, 0.92, n2) * (cfg.style === 'lava' ? 0.5 : 0.35));
      if (cfg.style === 'dragon') {
        const patch = smoothstep(0.55, 0.85, fbm2(u * cfg.freq * 4 + 9, v * cfg.freq * 3 + 2, 3));
        c = mixCol(c, pal.dark, patch * 0.45);
      }
      if (cfg.style === 'ryuo') {
        const streak = fbm2(u * 18 + 2, v * 2.0 + 8, 3);
        c = mixCol(c, pal.accent, smoothstep(0.56, 0.85, streak) * 0.55);
        c = mixCol(c, pal.dark, smoothstep(0.58, 0.85, fbm2(u * 14 + 5, v * 2 + 3, 3)) * 0.35);
      }
      let hv = 0.35 + 0.5 * n + 0.15 * n2;
      const i = (y * W + x) * 4;
      colorData.data[i] = clamp(c[0], 0, 255);
      colorData.data[i + 1] = clamp(c[1], 0, 255);
      colorData.data[i + 2] = clamp(c[2], 0, 255);
      colorData.data[i + 3] = 255;
      heightData.data[i] = heightData.data[i + 1] = heightData.data[i + 2] = clamp(hv * 255, 0, 255);
      heightData.data[i + 3] = 255;
    }
  }
  cctx.putImageData(colorData, 0, 0);
  hctx.putImageData(heightData, 0, 0);
  const rng = mulberry32(type.length * 137 + 91);
  const drawVein = (color, heightColor, width, alpha = 1) => {
    for (const [ctx, stroke, a] of [[cctx, color, alpha], [hctx, heightColor, 1]]) {
      ctx.save(); ctx.strokeStyle = stroke; ctx.globalAlpha = a; ctx.lineWidth = width; ctx.lineCap = 'round';
      let x = rng() * W, y = rng() * H;
      let ang = (rng() - 0.5) * 1.5;
      ctx.beginPath(); ctx.moveTo(x, y);
      const segs = 3 + Math.floor(rng() * 4);
      for (let k = 0; k < segs; k++) {
        const nx = x + Math.cos(ang) * (30 + rng() * 50);
        const ny = y + Math.sin(ang) * (18 + rng() * 28);
        ctx.quadraticCurveTo(x + Math.cos(ang + 0.4) * 14, y + Math.sin(ang + 0.4) * 14, nx, ny);
        x = nx; y = ny; ang += (rng() - 0.5) * 0.9;
      }
      ctx.stroke(); ctx.restore();
    }
  };
  // pale quartz veins for seiryu / manten + dark cracks
  for (let k = 0; k < cfg.veinCount; k++) drawVein(css(pal.vein, 0.85), '#ffffff', 1.2 + rng() * 2.2, 0.72);
  for (let k = 0; k < cfg.darkVeinCount; k++) drawVein('rgba(10,10,10,0.7)', '#000000', 1.0 + rng() * 2.8, 0.55);
  // pores / pits
  for (let k = 0; k < cfg.pitCount; k++) {
    const x = rng() * W, y = rng() * H, rx = 1.5 + rng() * (cfg.style === 'lava' ? 5 : 3.5), ry = 1 + rng() * (cfg.style === 'lava' ? 4 : 3);
    for (const [ctx, fill] of [[cctx, 'rgba(8,8,8,0.72)'], [hctx, '#000000']]) {
      ctx.fillStyle = fill; ctx.beginPath(); ctx.ellipse(x, y, rx, ry, rng() * Math.PI, 0, TAU); ctx.fill();
    }
  }
  const map = texFromCanvas(cc, true, true);
  const normalMap = normalFromHeight(hc, 2.8);
  rockTexCache[type] = { map, normalMap };
  return rockTexCache[type];
}

function rockGeometry(type, seed) {
  const cfg = STONES[type];
  const geo = new THREE.SphereGeometry(1, cfg.seg, Math.round(cfg.seg * 0.72));
  const rng = mulberry32(seed * 7919 + 13);
  const off = [rng() * 20, rng() * 20, rng() * 20];
  const planes = [];
  for (let k = 0; k < cfg.planes; k++) {
    const n = new THREE.Vector3(rng() - 0.5, rng() - 0.3, rng() - 0.5).normalize();
    planes.push({ n, d: 0.62 + rng() * 0.22 });
  }
  const pos = geo.attributes.position;
  const v = new THREE.Vector3();
  for (let i = 0; i < pos.count; i++) {
    v.fromBufferAttribute(pos, i);
    const px = v.x, py = v.y, pz = v.z;
    const f1 = fbm3(px * cfg.freq + off[0], py * cfg.freq + off[1], pz * cfg.freq + off[2], 4);
    const f2 = fbm3(px * cfg.freq * 2.6 + off[0] * 2, py * cfg.freq * 2.6 + off[1] * 2, pz * cfg.freq * 2.6 + off[2] * 2, 3);
    const rg = ridge3(px * cfg.freq * 1.4 + off[0], py * cfg.freq * 1.4 + off[1], pz * cfg.freq * 1.4 + off[2], 3);
    let rad = 1 + (f1 - 0.5) * cfg.noiseAmp * 2 + (f2 - 0.5) * 0.12 + (rg - 0.5) * cfg.ridgeAmp;
    v.multiplyScalar(rad);
    for (const pl of planes) {
      const d = v.dot(pl.n);
      if (d > pl.d) v.addScaledVector(pl.n, -(d - pl.d) * 0.88);
    }
    v.x *= cfg.aniso[0]; v.y *= cfg.aniso[1]; v.z *= cfg.aniso[2];
    pos.setXYZ(i, v.x, v.y, v.z);
  }
  geo.computeVertexNormals();
  return geo;
}

export function buildRock(type, seed = 1) {
  const tex = rockTextures(type);
  const cfg = STONES[type];
  const mat = new THREE.MeshStandardMaterial({
    map: tex.map, normalMap: tex.normalMap, normalScale: new THREE.Vector2(0.85, 0.85),
    roughness: cfg.rough, metalness: 0.0
  });
  const mesh = new THREE.Mesh(rockGeometry(type, seed), mat);
  mesh.castShadow = true;
  mesh.receiveShadow = true;
  mesh.name = 'rock-' + type;
  return mesh;
}

// ---------------------------------------------------------------------------
// Wood
// ---------------------------------------------------------------------------
export const WOODS = {
  driftwood: { label: 'Driftwood / bogwood', pal: { dark: [44, 32, 22], light: [112, 90, 63], accent: [63, 48, 33] }, rough: 0.95, grain: 5, trunks: 1, trunkLen: 0.46, baseRadius: 0.11, radiusDecay: 0.50, maxDepth: 2, childrenMin: 1, childrenMax: 2, spread: 0.55, wander: 0.22, lengthDecay: 0.74, trunkLean: 0.62, radial: 9, grainRepeat: 2.8, alpha: false },
  spiderwood: { label: 'Spider wood', pal: { dark: [123, 92, 61], light: [205, 178, 136], accent: [160, 124, 84] }, rough: 0.8, grain: 3, trunks: 2, trunkLen: 0.40, baseRadius: 0.055, radiusDecay: 0.46, maxDepth: 4, childrenMin: 2, childrenMax: 3, spread: 0.72, wander: 0.34, lengthDecay: 0.66, trunkLean: 0.7, radial: 7, grainRepeat: 4.2, alpha: false },
  manzanita: { label: 'Manzanita wood', pal: { dark: [85, 39, 27], light: [178, 91, 61], accent: [130, 64, 42] }, rough: 0.62, grain: 4, trunks: 1, trunkLen: 0.46, baseRadius: 0.085, radiusDecay: 0.48, maxDepth: 3, childrenMin: 2, childrenMax: 2, spread: 0.82, wander: 0.42, lengthDecay: 0.74, trunkLean: 0.75, radial: 9, grainRepeat: 3.3, alpha: false },
  malaysian: { label: 'Malaysian driftwood', pal: { dark: [38, 28, 20], light: [100, 75, 51], accent: [57, 41, 28] }, rough: 0.96, grain: 6, trunks: 2, trunkLen: 0.4, baseRadius: 0.13, radiusDecay: 0.55, maxDepth: 2, childrenMin: 1, childrenMax: 2, spread: 0.5, wander: 0.25, lengthDecay: 0.72, trunkLean: 0.8, radial: 10, grainRepeat: 2.5, alpha: false },
  cholla: { label: 'Cholla wood', pal: { dark: [150, 132, 98], light: [224, 207, 166], accent: [186, 164, 120] }, rough: 0.88, grain: 4, trunks: 1, trunkLen: 0.78, baseRadius: 0.085, radiusDecay: 0.8, maxDepth: 1, childrenMin: 0, childrenMax: 1, spread: 0.4, wander: 0.08, lengthDecay: 0.5, trunkLean: 0.25, radial: 14, grainRepeat: 1.0, alpha: true }
};

const woodTexCache = {};
function woodTextures(type) {
  if (woodTexCache[type]) return woodTexCache[type];
  const cfg = WOODS[type], pal = cfg.pal;
  const W = 512, H = 256;
  const cc = makeCanvas(W, H), hc = makeCanvas(W, H);
  const cctx = cc.getContext('2d'), hctx = hc.getContext('2d');
  const colorData = cctx.createImageData(W, H), heightData = hctx.createImageData(W, H);
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      const u = x / W, v = y / H;
      const streak = fbm2(u * 2.2 + 1.4, v * cfg.grain * 2.8 + 0.7, 4);
      let c = mixCol(pal.dark, pal.light, smoothstep(0.22, 0.78, streak));
      c = mixCol(c, pal.accent, smoothstep(0.55, 0.85, fbm2(u * 6 + 2, v * cfg.grain * 5 + 3, 3)) * 0.5);
      const i = (y * W + x) * 4;
      colorData.data[i] = clamp(c[0], 0, 255); colorData.data[i + 1] = clamp(c[1], 0, 255); colorData.data[i + 2] = clamp(c[2], 0, 255); colorData.data[i + 3] = 255;
      const hv = 0.3 + 0.5 * streak + 0.2 * fbm2(u * 25, v * 9, 2);
      heightData.data[i] = heightData.data[i + 1] = heightData.data[i + 2] = clamp(hv * 255, 0, 255);
      heightData.data[i + 3] = 255;
    }
  }
  cctx.putImageData(colorData, 0, 0);
  hctx.putImageData(heightData, 0, 0);
  const rng = mulberry32(type.length * 191 + 7);
  // long grain lines along canvas-x (u)
  for (let k = 0; k < 26; k++) {
    const y0 = rng() * H, amp = 3 + rng() * 9, col = rng() < 0.5 ? 'rgba(20,12,6,0.28)' : 'rgba(255,238,200,0.16)';
    for (const [ctx, stroke, a] of [[cctx, col, 1], [hctx, rng() < 0.5 ? '#000000' : '#ffffff', 0.4]]) {
      ctx.save(); ctx.strokeStyle = stroke; ctx.lineWidth = 0.7 + rng() * 2.4; ctx.globalAlpha = a; ctx.beginPath();
      for (let x = -10; x <= W + 10; x += 24) {
        const y = y0 + Math.sin(x * 0.012 + k) * amp + Math.sin(x * 0.05 + k * 2) * 2;
        x === -10 ? ctx.moveTo(x, y) : ctx.lineTo(x, y);
      }
      ctx.stroke(); ctx.restore();
    }
  }
  if (cfg.alpha) {
    // Cholla: clear rows of oval holes so the hollow tube shows through
    for (let row = 0; row < 3; row++) {
      for (let col = 0; col < 5; col++) {
        const cx = (col + 0.5 + (row % 2) * 0.35) * W / 4.7;
        const cy = (row + 0.5) * H / 3;
        cctx.save(); cctx.globalCompositeOperation = 'destination-out';
        cctx.beginPath(); cctx.ellipse(cx, cy, 21 + rng() * 6, 15 + rng() * 4, 0, 0, TAU); cctx.fill();
        cctx.restore();
        cctx.strokeStyle = 'rgba(60,42,24,0.85)'; cctx.lineWidth = 4;
        cctx.beginPath(); cctx.ellipse(cx, cy, 22, 16, 0, 0, TAU); cctx.stroke();
      }
    }
  }
  const map = texFromCanvas(cc, true, true);
  const normalMap = normalFromHeight(hc, 1.8);
  woodTexCache[type] = { map, normalMap };
  return woodTexCache[type];
}

function tubeGeometry(curve, r0, r1, radial = 8, segments = 10, grainRepeat = 2.5, endScale = 1) {
  const frames = curve.computeFrenetFrames(segments, false);
  const length = Math.max(curve.getLength(), 0.05);
  const pos = [], uv = [], idx = [];
  for (let i = 0; i <= segments; i++) {
    const s = i / segments;
    const p = curve.getPointAt(s);
    const N = frames.normals[i], B = frames.binormals[i];
    const rad = lerp(r0, r1, s) * (1 + 0.08 * Math.sin(s * 9 + 1.7));
    for (let j = 0; j <= radial; j++) {
      const ang = (j / radial) * TAU;
      const cx = Math.cos(ang), sy = Math.sin(ang);
      pos.push(p.x + rad * (N.x * cx + B.x * sy), p.y + rad * (N.y * cx + B.y * sy), p.z + rad * (N.z * cx + B.z * sy));
      uv.push(s * length * grainRepeat, j / radial);
    }
  }
  for (let i = 0; i < segments; i++) {
    for (let j = 0; j < radial; j++) {
      const a = i * (radial + 1) + j, b = (i + 1) * (radial + 1) + j;
      const c = i * (radial + 1) + j + 1, d = (i + 1) * (radial + 1) + j + 1;
      idx.push(a, b, c, b, d, c);
    }
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  geo.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
  geo.setIndex(idx);
  geo.computeVertexNormals();
  return geo;
}

function woodMaterial(type) {
  const tex = woodTextures(type);
  const cfg = WOODS[type];
  return new THREE.MeshStandardMaterial({
    map: tex.map, normalMap: tex.normalMap, normalScale: new THREE.Vector2(0.75, 0.75),
    roughness: cfg.rough, metalness: 0.0,
    side: cfg.alpha ? THREE.DoubleSide : THREE.FrontSide,
    alphaTest: cfg.alpha ? 0.5 : 0.0
  });
}

function growWood(type, seed) {
  const cfg = WOODS[type];
  const rng = mulberry32(seed * 1543 + 29);
  const geos = [];
  const rvec = (amt) => new THREE.Vector3((rng() - 0.5) * 2 * amt, (rng() - 0.5) * 2 * amt, (rng() - 0.5) * 2 * amt);
  const addBranch = (start, dir, len, r0, r1, depth) => {
    const pts = [start.clone()];
    let p = start.clone();
    let d = dir.clone().normalize();
    const steps = 4;
    for (let k = 0; k < steps; k++) {
      d.add(rvec(cfg.wander)).normalize();
      if (d.y < -0.05) { d.y = Math.abs(d.y) + 0.02; d.normalize(); }
      p = p.clone().addScaledVector(d, len / steps);
      if (p.y < 0.06) p.y = 0.06 + rng() * 0.015;
      pts.push(p.clone());
    }
    const curve = new THREE.CatmullRomCurve3(pts, false, 'catmullrom', 0.5);
    geos.push(tubeGeometry(curve, Math.max(r0, 0.004), Math.max(r1, 0.003), cfg.radial, 12, cfg.grainRepeat));
    if (depth < cfg.maxDepth) {
      const kids = cfg.childrenMin + Math.floor(rng() * (cfg.childrenMax - cfg.childrenMin + 1));
      for (let j = 0; j < kids; j++) {
        // branch from the tip, occasionally from slightly inside
        const at = depth === 0 && j === 0 && cfg.maxDepth > 1 && rng() < 0.5 ? 0.62 : 1.0;
        const pos = curve.getPointAt(at);
        const baseDir = curve.getTangentAt(at).clone();
        const nd = baseDir.add(rvec(cfg.spread)).normalize();
        if (nd.y < 0.0) { nd.y = Math.abs(nd.y) * 0.4 + 0.03; nd.normalize(); }
        const childLen = len * cfg.lengthDecay * (0.7 + rng() * 0.45) * (at < 1 ? 0.7 : 1);
        addBranch(pos, nd, childLen, r1 * (at < 1 ? 0.85 : 1), Math.max(r1 * cfg.radiusDecay, 0.003), depth + 1);
      }
    }
  };
  for (let b = 0; b < cfg.trunks; b++) {
    const ang = (b / cfg.trunks) * TAU + rng() * 0.7;
    const dir = new THREE.Vector3(Math.cos(ang) * cfg.trunkLean, 1.0, Math.sin(ang) * cfg.trunkLean).normalize();
    const base = new THREE.Vector3((rng() - 0.5) * 0.12, 0.012, (rng() - 0.5) * 0.12);
    addBranch(base, dir, cfg.trunkLen * (0.85 + rng() * 0.3), cfg.baseRadius, cfg.baseRadius * cfg.radiusDecay, 0);
  }
  if (type === 'cholla') {
    // a couple of short side arms
    for (let k = 0; k < 2; k++) {
      const y = 0.22 + k * 0.22;
      const base = new THREE.Vector3(0.01 * (rng() - 0.5), y, 0);
      const dir = new THREE.Vector3((rng() - 0.5) * 0.5, 0.35, (rng() - 0.5) * 0.5).normalize();
      addBranch(base, dir, 0.16 + rng() * 0.08, cfg.baseRadius * 0.45, 0.015, cfg.maxDepth);
    }
  }
  // merge branch geometries: all come from tubeGeometry and share position/uv/normal/index
  const merged = mergeGeometries(geos, false);
  return merged || geos[0];
}

export function buildWood(type, seed = 1) {
  const geo = growWood(type, seed);
  const mesh = new THREE.Mesh(geo, woodMaterial(type));
  mesh.castShadow = true;
  mesh.receiveShadow = true;
  mesh.name = 'wood-' + type;
  return mesh;
}

// ---------------------------------------------------------------------------
// Leaf geometry + textures
// ---------------------------------------------------------------------------
const LEAF_SHAPES = {
  strap: (s) => (0.55 + 0.45 * Math.sin(Math.PI * s)) * (1 - smoothstep(0.84, 1.0, s) * 0.97),
  lance: (s) => Math.pow(Math.sin(Math.PI * clamp(0.06 + 0.94 * s, 0, 1)), 1.0),
  ovate: (s) => Math.pow(Math.sin(Math.PI * clamp(0.04 + 0.96 * s, 0, 1)), 0.55),
  sword: (s) => Math.pow(Math.sin(Math.PI * clamp(0.03 + 0.97 * s, 0, 1)), 0.62),
  fern: (s) => Math.pow(Math.sin(Math.PI * clamp(0.03 + 0.97 * s, 0, 1)), 0.82),
  small: (s) => Math.pow(Math.sin(Math.PI * clamp(0.04 + 0.96 * s, 0, 1)), 0.85)
};

function leafGeometry({ length, width, shape = LEAF_SHAPES.lance, segS = 10, segW = 4, fold = 0.12, bend = 0.0, wave = 0.0, waveFreq = 2.0, edgeWave = 0.0, edgeFreq = 2.0, twist = 0.0 }) {
  const pos = [], uv = [], idx = [];
  for (let i = 0; i <= segS; i++) {
    const s = i / segS;
    const y = s * length;
    const w = width * shape(s);
    const ang = twist * s;
    const bendZ = bend * s * s * length;
    for (let j = 0; j <= segW; j++) {
      const t = (j / segW) * 2 - 1;
      let x = t * w * 0.5;
      // wavy edge: nudge the margin sideways, growing toward the edge
      if (edgeWave) x += edgeWave * w * Math.pow(Math.abs(t), 1.7) * Math.sin(s * Math.PI * 2 * edgeFreq + 0.7);
      let z = (1 - Math.abs(t)) * fold * w * 0.5 + bendZ;
      z += wave * w * Math.pow(Math.abs(t), 1.6) * Math.sin(s * Math.PI * 2 * waveFreq + 0.4);
      const xt = x * Math.cos(ang) - z * Math.sin(ang);
      const zt = x * Math.sin(ang) + z * Math.cos(ang);
      pos.push(xt, y, zt);
      uv.push(j / segW, s);
    }
  }
  for (let i = 0; i < segS; i++) {
    for (let j = 0; j < segW; j++) {
      const a = i * (segW + 1) + j, b = (i + 1) * (segW + 1) + j;
      const c = i * (segW + 1) + j + 1, d = (i + 1) * (segW + 1) + j + 1;
      idx.push(a, b, c, b, d, c);
    }
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  geo.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
  geo.setIndex(idx);
  geo.computeVertexNormals();
  return geo;
}

const LEAF_DEFS = {
  vallisneria: { base: [44, 84, 30], tip: [86, 132, 50], rib: [132, 170, 94], vein: [80, 122, 54], rough: 0.55, lateral: 0, parallel: 7, spots: 0 },
  egeria: { base: [50, 98, 34], tip: [104, 164, 66], rib: [146, 196, 104], vein: [86, 140, 58], rough: 0.6, lateral: 0, parallel: 3, spots: 0 },
  javafern: { base: [30, 62, 28], tip: [52, 92, 40], rib: [96, 130, 72], vein: [70, 104, 54], rough: 0.55, lateral: 11, parallel: 0, spots: 8 },
  buce: { base: [34, 50, 24], tip: [56, 78, 42], rib: [96, 66, 62], vein: [68, 86, 58], rough: 0.5, lateral: 14, parallel: 0, spots: 14 },
  buceNew: { base: [74, 44, 44], tip: [114, 76, 62], rib: [150, 104, 86], vein: [100, 80, 62], rough: 0.5, lateral: 12, parallel: 0, spots: 8 },
  anubias: { base: [26, 58, 26], tip: [46, 84, 36], rib: [86, 116, 62], vein: [62, 94, 52], rough: 0.58, lateral: 10, parallel: 0, spots: 3 },
  crypt: { base: [58, 78, 30], tip: [96, 102, 48], rib: [113, 62, 48], vein: [102, 72, 48], rough: 0.55, lateral: 10, parallel: 0, spots: 10 },
  rotalaGreen: { base: [58, 98, 38], tip: [102, 152, 64], rib: [122, 166, 82], vein: [88, 130, 58], rough: 0.55, lateral: 5, parallel: 0, spots: 0 },
  rotalaPink: { base: [140, 70, 74], tip: [202, 126, 134], rib: [224, 162, 162], vein: [172, 102, 110], rough: 0.55, lateral: 5, parallel: 0, spots: 0 },
  frogbit: { base: [54, 104, 42], tip: [110, 168, 82], rib: [158, 200, 112], vein: [106, 154, 82], rough: 0.32, lateral: 8, parallel: 0, spots: 0, gloss: true },
  montecarlo: { base: [62, 112, 48], tip: [112, 170, 78], rib: [140, 190, 110], vein: [100, 150, 70], rough: 0.5, lateral: 5, parallel: 0, spots: 2 },
  javamoss: { base: [46, 84, 32], tip: [80, 128, 52], rib: [100, 144, 74], vein: [82, 120, 56], rough: 0.75, lateral: 3, parallel: 0, spots: 0 }
};

const leafTexCache = {};
function leafTexture(name) {
  if (leafTexCache[name]) return leafTexCache[name];
  const def = LEAF_DEFS[name];
  const W = 256, H = 512;
  const c = makeCanvas(W, H);
  const x = c.getContext('2d');
  const g = x.createLinearGradient(0, 0, 0, H);
  g.addColorStop(0, css(def.base));
  g.addColorStop(0.55, css(mixCol(def.base, def.tip, 0.5)));
  g.addColorStop(1, css(def.tip));
  x.fillStyle = g; x.fillRect(0, 0, W, H);
  const rng = mulberry32(name.length * 73 + 11);
  // soft mottling
  for (let k = 0; k < 70; k++) {
    const cx = rng() * W, cy = rng() * H, r = 8 + rng() * 38;
    x.fillStyle = rng() < 0.55 ? 'rgba(20,40,10,0.08)' : 'rgba(210,240,170,0.05)';
    x.beginPath(); x.ellipse(cx, cy, r, r * (0.5 + rng()), rng() * 3, 0, TAU); x.fill();
  }
  // lateral veins
  if (def.lateral) {
    x.strokeStyle = css(def.vein, 0.35); x.lineWidth = 2;
    for (let k = 0; k < def.lateral; k++) {
      const y = H * (0.08 + 0.84 * k / (def.lateral - 1));
      for (const side of [-1, 1]) {
        x.beginPath();
        x.moveTo(W / 2, y);
        x.quadraticCurveTo(W / 2 + side * W * 0.22, y + H * 0.025, W / 2 + side * W * 0.48, y + H * 0.085);
        x.stroke();
      }
    }
  }
  // parallel veins (vallisneria / egeria)
  if (def.parallel) {
    x.strokeStyle = css(def.vein, 0.26); x.lineWidth = 1.4;
    for (let k = 1; k <= def.parallel; k++) {
      const px = W * (0.5 + (k % 2 ? 1 : -1) * (k / (def.parallel * 2 + 0.5)) * 0.9);
      x.beginPath();
      for (let y = 0; y <= H; y += 16) {
        const xx = px + Math.sin(y * 0.01 + k) * 3;
        y === 0 ? x.moveTo(xx, y) : x.lineTo(xx, y);
      }
      x.stroke();
    }
  }
  // midrib
  const mg = x.createLinearGradient(W / 2 - 7, 0, W / 2 + 7, 0);
  mg.addColorStop(0, css(def.rib, 0)); mg.addColorStop(0.5, css(def.rib, 0.75)); mg.addColorStop(1, css(def.rib, 0));
  x.fillStyle = mg; x.fillRect(W / 2 - 8, 0, 16, H);
  x.strokeStyle = css(def.rib, 0.7); x.lineWidth = 2.5;
  x.beginPath(); x.moveTo(W / 2, 0); x.lineTo(W / 2, H); x.stroke();
  // spots / speckles
  for (let k = 0; k < (def.spots || 0); k++) {
    const cx = rng() * W, cy = rng() * H;
    x.fillStyle = rng() < 0.5 ? 'rgba(30,45,16,0.35)' : 'rgba(220,230,200,0.18)';
    x.beginPath(); x.ellipse(cx, cy, 2 + rng() * 6, 2 + rng() * 4, rng() * 3, 0, TAU); x.fill();
  }
  // slight darker edges
  const eg = x.createLinearGradient(0, 0, W, 0);
  eg.addColorStop(0, 'rgba(10,20,5,0.22)'); eg.addColorStop(0.12, 'rgba(10,20,5,0)');
  eg.addColorStop(0.88, 'rgba(10,20,5,0)'); eg.addColorStop(1, 'rgba(10,20,5,0.22)');
  x.fillStyle = eg; x.fillRect(0, 0, W, H);
  const t = texFromCanvas(c, true, false);
  t.wrapS = t.wrapT = THREE.ClampToEdgeWrapping;
  leafTexCache[name] = t;
  return t;
}

const leafMatCache = {};
function leafMaterial(name) {
  if (leafMatCache[name]) return leafMatCache[name];
  const def = LEAF_DEFS[name];
  const opts = {
    map: leafTexture(name), roughness: def.rough, metalness: 0.0, side: THREE.DoubleSide
  };
  const mat = def.gloss ? new THREE.MeshPhysicalMaterial({ ...opts, clearcoat: 0.45, clearcoatRoughness: 0.2 }) : new THREE.MeshStandardMaterial(opts);
  leafMatCache[name] = mat;
  return mat;
}

// ---------------------------------------------------------------------------
// Plant care requirements (0..1, relative to "fully available" light/CO2/nutrients)
// ---------------------------------------------------------------------------
export const PLANT_CARE = {
  bucephalandra: { label: 'Bucephalandra', light: 0.30, co2: 0.35, nutrients: 0.30, feed: 'water' },
  javafern: { label: 'Java fern', light: 0.30, co2: 0.30, nutrients: 0.28, feed: 'water' },
  anubias: { label: 'Anubias', light: 0.30, co2: 0.30, nutrients: 0.28, feed: 'water' },
  javamoss: { label: 'Java moss', light: 0.28, co2: 0.30, nutrients: 0.25, feed: 'water' },
  cryptocoryne: { label: 'Cryptocoryne', light: 0.42, co2: 0.42, nutrients: 0.38, feed: 'root' },
  vallisneria: { label: 'Vallisneria', light: 0.55, co2: 0.45, nutrients: 0.35, feed: 'root' },
  egeria: { label: 'Egeria densa', light: 0.62, co2: 0.55, nutrients: 0.42, feed: 'water' },
  frogbit: { label: 'Amazon frogbit', light: 0.55, co2: 0.20, nutrients: 0.30, feed: 'water' },
  rotala: { label: 'Rotala', light: 0.80, co2: 0.78, nutrients: 0.52, feed: 'water' },
  montecarlo: { label: 'Monte Carlo', light: 0.90, co2: 0.88, nutrients: 0.55, feed: 'root' }
};

const PLANT_LEAF_MATERIALS = {
  bucephalandra: ['buce', 'buceNew'],
  javafern: ['javafern'],
  anubias: ['anubias'],
  javamoss: ['javamoss'],
  cryptocoryne: ['crypt'],
  vallisneria: ['vallisneria'],
  egeria: ['egeria'],
  frogbit: ['frogbit'],
  rotala: ['rotalaGreen', 'rotalaPink'],
  montecarlo: ['montecarlo']
};

// Tint leaf materials as plant health falls: healthy = natural texture,
// stressed = yellowing / browning. Health is 0..1.
export function setPlantCondition(kind, health) {
  const names = PLANT_LEAF_MATERIALS[kind];
  if (!names) return;
  const stress = 1 - clamp(health, 0, 1);
  const r = 1 - 0.30 * stress;
  const g = 1 - 0.07 * stress;
  const b = 1 - 0.48 * stress;
  for (const name of names) {
    const mat = leafMatCache[name];
    if (mat) mat.color.setRGB(r, g, b);
  }
}

const stemMat = new THREE.MeshStandardMaterial({ color: 0x4a6b2c, roughness: 0.75 });
const rootMat = new THREE.MeshStandardMaterial({ color: 0xd4d0b4, roughness: 0.95, side: THREE.DoubleSide });
const rhizomeMat = new THREE.MeshStandardMaterial({ color: 0x52391f, roughness: 0.9 });

function markSway(obj, axis, amp, freq, phase) {
  obj.userData.sway = { axis, amp, freq, phase };
  return obj;
}
function markBob(obj, amp, freq, phase) {
  obj.userData.bob = { amp, freq, phase };
  return obj;
}

function setLeafRot(mesh, y, x, z) {
  mesh.rotation.order = 'YXZ';
  mesh.rotation.set(x, y, z);
  return mesh;
}

// Shape helper: base at unit origin, grows up +Y, base at y=0.

// ---------------------------------------------------------------------------
// Vallisneria
// ---------------------------------------------------------------------------
export function buildVallisneria(seed = 1, opts = {}) {
  const rng = mulberry32(seed * 997 + 5);
  const g = new THREE.Group();
  const mat = leafMaterial('vallisneria');
  const n = opts.leaves ?? 8;
  const height = opts.height ?? 2.4;
  for (let i = 0; i < n; i++) {
    const len = height * (0.72 + rng() * 0.32);
    const width = 0.065 + rng() * 0.022;
    const geo = leafGeometry({
      length: len, width, shape: LEAF_SHAPES.strap, segS: 18, segW: 2,
      fold: 0.06, bend: 0.12 + rng() * 0.28, wave: 0.035 + rng() * 0.035, waveFreq: 1.0 + rng() * 0.6,
      twist: (rng() - 0.5) * 1.0
    });
    const mesh = new THREE.Mesh(geo, mat);
    mesh.castShadow = true;
    mesh.position.set((rng() - 0.5) * 0.14, 0, (rng() - 0.5) * 0.14);
    setLeafRot(mesh, rng() * TAU, (rng() - 0.5) * 0.1, (rng() - 0.5) * 0.32);
    markSway(mesh, 'z', 0.022 + rng() * 0.018, 0.7 + rng() * 0.4, rng() * TAU);
    g.add(mesh);
  }
  return g;
}

// ---------------------------------------------------------------------------
// Egeria densa
// ---------------------------------------------------------------------------
export function buildEgeria(seed = 1, opts = {}) {
  const rng = mulberry32(seed * 613 + 17);
  const g = new THREE.Group();
  const stems = opts.stems ?? 5;
  const height = opts.height ?? 2.0;
  const leafMat = leafMaterial('egeria');
  for (let s = 0; s < stems; s++) {
    const stemH = height * (0.78 + rng() * 0.3);
    const baseX = (rng() - 0.5) * 0.28, baseZ = (rng() - 0.5) * 0.22;
    const leanX = (rng() - 0.5) * 0.32, leanZ = (rng() - 0.5) * 0.22;
    const pts = [
      new THREE.Vector3(baseX, 0, baseZ),
      new THREE.Vector3(baseX + leanX * 0.4, stemH * 0.5, baseZ + leanZ * 0.4),
      new THREE.Vector3(baseX + leanX, stemH, baseZ + leanZ)
    ];
    const curve = new THREE.CatmullRomCurve3(pts, false, 'catmullrom', 0.5);
    const stem = new THREE.Mesh(tubeGeometry(curve, 0.017, 0.006, 6, 8, 1.1), stemMat);
    stem.castShadow = false;
    const sg = new THREE.Group();
    sg.add(stem);
    const geos = [];
    const nodes = Math.max(6, Math.floor(stemH / 0.055));
    for (let k = 1; k <= nodes; k++) {
      const t = k / (nodes + 1);
      const p = curve.getPointAt(t);
      const whorl = 4 + (rng() < 0.35 ? 1 : 0);
      for (let w = 0; w < whorl; w++) {
        const ang = (w / whorl) * TAU + rng() * 0.5 + t * 1.4;
        const len = (0.082 + (1 - t) * 0.03 + rng() * 0.03) * (opts.leafScale ?? 1);
        const wid = len * 0.2;
        const lgeo = leafGeometry({ length: len, width: wid, segS: 3, segW: 1, shape: LEAF_SHAPES.lance, fold: 0.2, bend: 0.12, wave: 0.0 });
        const m = new THREE.Matrix4().makeTranslation(p.x, p.y, p.z)
          .multiply(new THREE.Matrix4().makeRotationY(ang))
          .multiply(new THREE.Matrix4().makeRotationX(-Math.PI / 2 + 0.55 + rng() * 0.35))
          .multiply(new THREE.Matrix4().makeRotationZ((rng() - 0.5) * 0.4));
        lgeo.applyMatrix4(m);
        geos.push(lgeo);
      }
    }
    if (geos.length) {
      const merged = mergeGeometries(geos, false);
      if (merged) {
        const leaves = new THREE.Mesh(merged, leafMat);
        leaves.castShadow = false;
        sg.add(leaves);
      }
    }
    markSway(sg, 'z', 0.012 + rng() * 0.01, 0.55 + rng() * 0.3, rng() * TAU);
    g.add(sg);
  }
  return g;
}

// ---------------------------------------------------------------------------
// Java fern
// ---------------------------------------------------------------------------
export function buildJavaFern(seed = 1, opts = {}) {
  const rng = mulberry32(seed * 433 + 7);
  const g = new THREE.Group();
  const mat = leafMaterial('javafern');
  const n = opts.leaves ?? 7;
  const rhizomePts = [
    new THREE.Vector3(-0.19, 0.03, 0.0), new THREE.Vector3(-0.07, 0.045, 0.02),
    new THREE.Vector3(0.07, 0.035, -0.02), new THREE.Vector3(0.19, 0.045, 0.0)
  ];
  const rhizome = new THREE.Mesh(tubeGeometry(new THREE.CatmullRomCurve3(rhizomePts), 0.017, 0.012, 7, 10, 3.0), rhizomeMat);
  rhizome.castShadow = true;
  g.add(rhizome);
  for (let i = 0; i < n; i++) {
    const xBase = -0.17 + (i / Math.max(1, n - 1)) * 0.34 + (rng() - 0.5) * 0.03;
    const len = (0.30 + rng() * 0.18) * (opts.size ?? 1);
    const width = (0.115 + rng() * 0.045) * (opts.size ?? 1);
    const geo = leafGeometry({
      length: len, width, shape: LEAF_SHAPES.fern, segS: 14, segW: 4,
      fold: 0.10, bend: 0.10 + rng() * 0.2, wave: 0.05 + rng() * 0.04, waveFreq: 2.6 + rng() * 0.8,
      edgeWave: 0.05 + rng() * 0.03, edgeFreq: 2.8 + rng() * 0.8, twist: (rng() - 0.5) * 0.5
    });
    const mesh = new THREE.Mesh(geo, mat);
    mesh.castShadow = true;
    mesh.position.set(xBase, 0.045, (rng() - 0.5) * 0.04);
    setLeafRot(mesh, (rng() - 0.5) * 0.9 + (i % 2 ? 0.18 : -0.18), (rng() - 0.5) * 0.15, -(rng() * 0.55 - 0.12));
    markSway(mesh, 'x', 0.018 + rng() * 0.014, 0.8 + rng() * 0.4, rng() * TAU);
    g.add(mesh);
  }
  return g;
}

// ---------------------------------------------------------------------------
// Bucephalandra
// ---------------------------------------------------------------------------
export function buildBucephalandra(seed = 1, opts = {}) {
  const rng = mulberry32(seed * 331 + 3);
  const g = new THREE.Group();
  const mat = leafMaterial('buce'), matNew = leafMaterial('buceNew');
  const n = opts.leaves ?? 11;
  for (let i = 0; i < n; i++) {
    const isNew = i < (opts.newLeaves ?? 2);
    const angle = (i / n) * TAU + rng() * 0.5;
    const outer = i / (n - 1);
    const len = (0.135 + rng() * 0.11 + outer * 0.03) * (opts.size ?? 1);
    const width = len * (0.36 + rng() * 0.08);
    const geo = leafGeometry({
      length: len, width, shape: LEAF_SHAPES.lance, segS: 11, segW: 4,
      fold: 0.22, bend: 0.08 + rng() * 0.14, wave: 0.055 + rng() * 0.04, waveFreq: 2.0 + rng() * 0.9,
      edgeWave: 0.055 + rng() * 0.035, edgeFreq: 2.6 + rng() * 0.7, twist: (rng() - 0.5) * 0.6
    });
    const mesh = new THREE.Mesh(geo, isNew ? matNew : mat);
    mesh.castShadow = true;
    mesh.position.set((rng() - 0.5) * 0.035, 0.012, (rng() - 0.5) * 0.035);
    setLeafRot(mesh, angle, (rng() - 0.5) * 0.18, -(0.25 + outer * 0.65 + rng() * 0.18));
    markSway(mesh, 'x', 0.012 + rng() * 0.01, 0.9 + rng() * 0.4, rng() * TAU);
    g.add(mesh);
  }
  return g;
}

// ---------------------------------------------------------------------------
// Anubias
// ---------------------------------------------------------------------------
export function buildAnubias(seed = 1, opts = {}) {
  const rng = mulberry32(seed * 577 + 11);
  const g = new THREE.Group();
  const mat = leafMaterial('anubias');
  const n = opts.leaves ?? 6;
  // short creeping rhizome
  const curve = new THREE.CatmullRomCurve3([
    new THREE.Vector3(-0.12, 0.02, 0), new THREE.Vector3(0, 0.035, 0.02), new THREE.Vector3(0.13, 0.025, 0)
  ]);
  const rhizome = new THREE.Mesh(tubeGeometry(curve, 0.018, 0.013, 7, 8, 3), rhizomeMat);
  rhizome.castShadow = true;
  g.add(rhizome);
  for (let i = 0; i < n; i++) {
    const xBase = -0.11 + (i / Math.max(1, n - 1)) * 0.22;
    const len = (0.26 + rng() * 0.12) * (opts.size ?? 1);
    const width = len * (0.52 + rng() * 0.08);
    const geo = leafGeometry({
      length: len, width, shape: LEAF_SHAPES.sword, segS: 12, segW: 5,
      fold: 0.16, bend: 0.08 + rng() * 0.16, wave: 0.018 + rng() * 0.02, waveFreq: 1.3,
      edgeWave: 0.025 + rng() * 0.02, edgeFreq: 1.8, twist: (rng() - 0.5) * 0.35
    });
    const mesh = new THREE.Mesh(geo, mat);
    mesh.castShadow = true;
    mesh.position.set(xBase, 0.035, (rng() - 0.5) * 0.03);
    setLeafRot(mesh, (rng() - 0.5) * 0.8, (rng() - 0.5) * 0.12, -(rng() * 0.55 - 0.12));
    markSway(mesh, 'x', 0.016 + rng() * 0.01, 0.7 + rng() * 0.3, rng() * TAU);
    g.add(mesh);
  }
  return g;
}

// ---------------------------------------------------------------------------
// Cryptocoryne
// ---------------------------------------------------------------------------
export function buildCryptocoryne(seed = 1, opts = {}) {
  const rng = mulberry32(seed * 719 + 19);
  const g = new THREE.Group();
  const mat = leafMaterial('crypt');
  const n = opts.leaves ?? 8;
  for (let i = 0; i < n; i++) {
    const angle = (i / n) * TAU + rng() * 0.5;
    const outer = i / (n - 1);
    const len = (0.23 + rng() * 0.13 + outer * 0.03) * (opts.size ?? 1);
    const width = len * (0.36 + rng() * 0.07);
    const geo = leafGeometry({
      length: len, width, shape: LEAF_SHAPES.sword, segS: 11, segW: 4,
      fold: 0.18, bend: 0.08 + rng() * 0.22, wave: 0.06 + rng() * 0.05, waveFreq: 2.2 + rng() * 1.0,
      edgeWave: 0.06 + rng() * 0.04, edgeFreq: 2.4 + rng() * 0.8, twist: (rng() - 0.5) * 0.5
    });
    const mesh = new THREE.Mesh(geo, mat);
    mesh.castShadow = true;
    mesh.position.set((rng() - 0.5) * 0.04, 0.012, (rng() - 0.5) * 0.04);
    setLeafRot(mesh, angle, (rng() - 0.5) * 0.16, -(0.22 + outer * 0.6 + rng() * 0.16));
    markSway(mesh, 'x', 0.018 + rng() * 0.012, 0.85 + rng() * 0.35, rng() * TAU);
    g.add(mesh);
  }
  return g;
}

// ---------------------------------------------------------------------------
// Rotala rotundifolia
// ---------------------------------------------------------------------------
export function buildRotala(seed = 1, opts = {}) {
  const rng = mulberry32(seed * 821 + 23);
  const g = new THREE.Group();
  const stems = opts.stems ?? 4;
  const height = opts.height ?? 1.05;
  const greenMat = leafMaterial('rotalaGreen'), pinkMat = leafMaterial('rotalaPink');
  for (let s = 0; s < stems; s++) {
    const stemH = height * (0.78 + rng() * 0.4);
    const base = new THREE.Vector3((rng() - 0.5) * 0.18, 0, (rng() - 0.5) * 0.14);
    const curve = new THREE.CatmullRomCurve3([
      base,
      new THREE.Vector3(base.x + (rng() - 0.5) * 0.12, stemH * 0.5, base.z + (rng() - 0.5) * 0.1),
      new THREE.Vector3(base.x + (rng() - 0.5) * 0.2, stemH, base.z + (rng() - 0.5) * 0.16)
    ], false, 'catmullrom', 0.5);
    const sg = new THREE.Group();
    const stemMesh = new THREE.Mesh(tubeGeometry(curve, 0.013, 0.005, 5, 7, 1.1), stemMat);
    sg.add(stemMesh);
    const greenGeos = [], pinkGeos = [];
    const nodes = Math.max(8, Math.floor(stemH / 0.033));
    for (let k = 1; k <= nodes; k++) {
      const t = k / (nodes + 1);
      const p = curve.getPointAt(t);
      const pink = t > (opts.pinkFrom ?? 0.48);
      for (const side of [-1, 1]) {
        const ang = side > 0 ? 0 : Math.PI;
        const ang2 = ang + (rng() - 0.5) * 0.4;
        const len = (0.05 + rng() * 0.022) * (opts.leafScale ?? 1);
        const wid = len * 0.62;
        const lgeo = leafGeometry({ length: len, width: wid, segS: 3, segW: 2, shape: LEAF_SHAPES.ovate, fold: 0.16, bend: 0.12, wave: 0.0 });
        const m = new THREE.Matrix4().makeTranslation(p.x, p.y, p.z)
          .multiply(new THREE.Matrix4().makeRotationY(ang2 + k * Math.PI * 0.5))
          .multiply(new THREE.Matrix4().makeRotationX(-Math.PI / 2 + 0.42 + rng() * 0.35))
          .multiply(new THREE.Matrix4().makeRotationZ((rng() - 0.5) * 0.4));
        lgeo.applyMatrix4(m);
        (pink ? pinkGeos : greenGeos).push(lgeo);
      }
    }
    for (const [geos, mat] of [[greenGeos, greenMat], [pinkGeos, pinkMat]]) {
      if (!geos.length) continue;
      const merged = mergeGeometries(geos, false);
      if (!merged) continue;
      const mesh = new THREE.Mesh(merged, mat);
      mesh.castShadow = false;
      sg.add(mesh);
    }
    markSway(sg, 'z', 0.012 + rng() * 0.008, 0.6 + rng() * 0.3, rng() * TAU);
    g.add(sg);
  }
  return g;
}

// ---------------------------------------------------------------------------
// Amazon frogbit
// ---------------------------------------------------------------------------
export function buildFrogbit(seed = 1, opts = {}) {
  const rng = mulberry32(seed * 929 + 31);
  const g = new THREE.Group();
  const mat = leafMaterial('frogbit');
  const n = opts.leaves ?? 6;
  const size = opts.size ?? 1;
  for (let i = 0; i < n; i++) {
    const ang = (i / n) * TAU + rng() * 0.6;
    const len = (0.15 + rng() * 0.08) * size;
    const width = len * (0.78 + rng() * 0.18);
    const geo = leafGeometry({
      length: len, width, shape: LEAF_SHAPES.ovate, segS: 10, segW: 6,
      fold: -0.05, bend: -0.03, wave: 0.012 + rng() * 0.012, waveFreq: 1.2, twist: (rng() - 0.5) * 0.25
    });
    const mesh = new THREE.Mesh(geo, mat);
    mesh.castShadow = false;
    mesh.position.set(Math.cos(ang) * 0.018, 0.018 + rng() * 0.012, Math.sin(ang) * 0.018);
    setLeafRot(mesh, ang, -Math.PI / 2 + (rng() - 0.5) * 0.18, (rng() - 0.5) * 0.2);
    g.add(mesh);
  }
  // small central crown
  const crown = new THREE.Mesh(new THREE.SphereGeometry(0.026 * size, 8, 6), new THREE.MeshStandardMaterial({ color: 0x6d8b3f, roughness: 0.8 }));
  crown.position.y = 0.012;
  crown.scale.y = 0.6;
  g.add(crown);
  // dangling roots
  const rootGeos = [];
  for (let i = 0; i < 5; i++) {
    const x0 = (rng() - 0.5) * 0.05, z0 = (rng() - 0.5) * 0.05, len = (0.22 + rng() * 0.22) * size;
    const pts = [
      new THREE.Vector3(x0, 0.0, z0),
      new THREE.Vector3(x0 + (rng() - 0.5) * 0.08, -len * 0.45, z0 + (rng() - 0.5) * 0.08),
      new THREE.Vector3(x0 + (rng() - 0.5) * 0.14, -len, z0 + (rng() - 0.5) * 0.12)
    ];
    rootGeos.push(tubeGeometry(new THREE.CatmullRomCurve3(pts), 0.0045, 0.002, 4, 8, 1.0));
  }
  if (rootGeos.length) {
    const merged = mergeGeometries(rootGeos, false);
    if (merged) {
      const roots = new THREE.Mesh(merged, rootMat);
      roots.castShadow = false;
      g.add(roots);
    }
  }
  markBob(g, 0.0055, 0.65 + rng() * 0.2, rng() * TAU);
  return g;
}

// ---------------------------------------------------------------------------
// Monte Carlo carpet patch
// ---------------------------------------------------------------------------
export function buildMonteCarloPatch(seed = 1, opts = {}) {
  const rng = mulberry32(seed * 1031 + 37);
  const count = opts.count ?? 240;
  const rx = opts.radiusX ?? 0.55, rz = opts.radiusZ ?? 0.22;
  const geo = leafGeometry({ length: 0.055, width: 0.05, shape: LEAF_SHAPES.ovate, segS: 3, segW: 2, fold: 0.08, bend: 0.03, wave: 0.02, waveFreq: 1.5 });
  const mat = leafMaterial('montecarlo');
  const inst = new THREE.InstancedMesh(geo, mat, count);
  const d = new THREE.Object3D();
  const col = new THREE.Color();
  for (let i = 0; i < count; i++) {
    const ang = rng() * TAU, rad = Math.sqrt(rng());
    d.position.set(Math.cos(ang) * rad * rx, 0.012 + rng() * 0.02, Math.sin(ang) * rad * rz);
    d.rotation.order = 'YXZ';
    d.rotation.set(-Math.PI / 2 + (rng() - 0.5) * 0.85, rng() * TAU, (rng() - 0.5) * 0.8);
    const s = 0.72 + rng() * 0.65;
    d.scale.set(s, s, s);
    d.updateMatrix();
    inst.setMatrixAt(i, d.matrix);
    inst.setColorAt(i, col.setHSL(0.24 + rng() * 0.08, 0.18 + rng() * 0.22, 0.62 + rng() * 0.22));
  }
  inst.instanceMatrix.needsUpdate = true;
  if (inst.instanceColor) inst.instanceColor.needsUpdate = true;
  inst.castShadow = false;
  inst.receiveShadow = false;
  return inst;
}

// ---------------------------------------------------------------------------
// Java moss clump
// ---------------------------------------------------------------------------
export function buildJavaMoss(seed = 1, opts = {}) {
  const rng = mulberry32(seed * 1097 + 41);
  const count = opts.count ?? 420;
  const rx = opts.radiusX ?? 0.28, ry = opts.radiusY ?? 0.12, rz = opts.radiusZ ?? 0.22;
  const geo = leafGeometry({ length: 0.05, width: 0.02, shape: LEAF_SHAPES.lance, segS: 2, segW: 1, fold: 0.25, bend: 0.25, wave: 0.4, waveFreq: 1.2 });
  const mat = leafMaterial('javamoss');
  const inst = new THREE.InstancedMesh(geo, mat, count);
  const d = new THREE.Object3D();
  const col = new THREE.Color();
  for (let i = 0; i < count; i++) {
    const ang = rng() * TAU, rad = Math.sqrt(rng());
    const x = Math.cos(ang) * rad * rx, z = Math.sin(ang) * rad * rz;
    const dome = Math.sqrt(Math.max(0, 1 - rad * rad));
    d.position.set(x, 0.01 + rng() * ry * dome, z);
    d.rotation.order = 'YXZ';
    d.rotation.set(rng() * 1.2 - 0.2, rng() * TAU, rng() * 1.0 - 0.5);
    const s = 0.55 + rng() * 0.8;
    d.scale.set(s, s, s);
    d.updateMatrix();
    inst.setMatrixAt(i, d.matrix);
    inst.setColorAt(i, col.setHSL(0.27 + rng() * 0.06, 0.25 + rng() * 0.2, 0.5 + rng() * 0.2));
  }
  inst.instanceMatrix.needsUpdate = true;
  if (inst.instanceColor) inst.instanceColor.needsUpdate = true;
  inst.castShadow = false;
  inst.receiveShadow = false;
  return inst;
}

// Dispatch helper for a kind string
export function buildPlant(kind, seed = 1, opts = {}) {
  switch (kind) {
    case 'vallisneria': return buildVallisneria(seed, opts);
    case 'egeria': return buildEgeria(seed, opts);
    case 'javafern': return buildJavaFern(seed, opts);
    case 'bucephalandra': return buildBucephalandra(seed, opts);
    case 'anubias': return buildAnubias(seed, opts);
    case 'cryptocoryne': return buildCryptocoryne(seed, opts);
    case 'rotala': return buildRotala(seed, opts);
    case 'frogbit': return buildFrogbit(seed, opts);
    case 'montecarlo': return buildMonteCarloPatch(seed, opts);
    case 'javamoss': return buildJavaMoss(seed, opts);
    default: throw new Error('Unknown plant: ' + kind);
  }
}

// ---------------------------------------------------------------------------
// Curated 40L aquascape layout used by the tank scene
// ---------------------------------------------------------------------------
export function createAquascape(scene, TANK, opts = {}) {
  const root = new THREE.Group();
  root.name = 'aquascape';
  scene.add(root);
  const groundY = opts.groundY ?? (-TANK.h / 2 + 0.06);
  // Optional callback returning the actual substrate surface height at (x,z).
  // When omitted, everything sits at the flat groundY (old behaviour/galleries).
  const heightAt = typeof opts.heightAt === 'function' ? opts.heightAt : () => groundY;
  const rng = mulberry32(opts.seed ?? 20260401);

  // stones: (type, seed, x, z, sy, sx, sz, yaw)
  const addRock = (type, seed, x, z, sy, sx, sz, ry = 0) => {
    const m = buildRock(type, seed);
    m.scale.set(sx, sy, sz);
    m.position.set(x, heightAt(x, z) + sy * 0.72, z);
    m.rotation.y = ry;
    root.add(m);
    return m;
  };
  addRock('seiryu', 11, -0.25, 0.02, 0.52, 0.62, 0.52, 0.35);
  addRock('dragon', 23, 0.65, 0.06, 0.42, 0.55, 0.46, 1.15);
  addRock('dragon', 29, -0.08, 0.46, 0.23, 0.30, 0.25, 2.1);
  addRock('lava', 31, 1.30, 0.30, 0.28, 0.34, 0.32, 0.6);
  addRock('lava', 37, -1.50, 0.55, 0.22, 0.28, 0.25, 1.7);
  addRock('manten', 41, 0.75, -0.58, 0.34, 0.40, 0.32, 2.0);
  addRock('ryuo', 43, -1.12, -0.48, 0.34, 0.39, 0.32, 0.8);

  // wood: (type, seed, x, z, scale, yaw)
  const addWood = (type, seed, x, z, scale, ry = 0) => {
    const m = buildWood(type, seed);
    m.position.set(x, heightAt(x, z), z);
    m.scale.setScalar(scale);
    m.rotation.y = ry;
    root.add(m);
    return m;
  };
  addWood('spiderwood', 101, -1.58, 0.18, 0.95, 0.5);
  addWood('manzanita', 107, 1.58, 0.15, 0.88, 1.7);
  addWood('malaysian', 113, 0.18, -0.38, 0.86, 0.9);
  addWood('driftwood', 127, -1.76, 0.62, 0.55, 1.0);
  addWood('cholla', 131, 1.76, 0.56, 0.68, 0.3);

  // plants: (kind, seed, x, y, z, scale, yaw)
  const addPlant = (kind, seed, x, y, z, scale = 1, ry = 0, buildOpts = {}) => {
    const g = buildPlant(kind, seed, buildOpts);
    // anchored plants keep their offset above the local substrate surface;
    // surface-floating Frogbit stays at its absolute surfaceY.
    const floating = y > TANK.h / 2 - 0.5;
    const worldY = floating ? y : heightAt(x, z) + (y - groundY);
    g.position.set(x, worldY, z);
    g.scale.setScalar(scale);
    g.rotation.y = ry;
    root.add(g);
    return g;
  };

  // tall background
  addPlant('vallisneria', 203, -0.95, groundY, -0.60, 0.95, 0.3, { height: 2.35, leaves: 8 });
  addPlant('vallisneria', 207, 0.18, groundY, -0.82, 0.82, 2.0, { height: 2.10, leaves: 6 });
  addPlant('egeria', 211, 1.12, groundY, -0.62, 0.92, 0.7, { height: 1.92, stems: 4 });
  addPlant('rotala', 219, -0.38, groundY, -0.30, 0.88, 0.4, { height: 1.0, stems: 3 });
  addPlant('rotala', 223, 0.78, groundY, -0.22, 0.84, 1.4, { height: 1.0, stems: 3 });

  // attached plants
  addPlant('javafern', 229, -1.52, groundY + 0.56, 0.26, 0.92, 0.4);
  addPlant('javafern', 233, 1.50, groundY + 0.54, 0.22, 0.82, 1.7);
  addPlant('bucephalandra', 239, -0.28, groundY + 0.66, 0.34, 0.86, 0.2);
  addPlant('bucephalandra', 241, 0.63, groundY + 0.52, 0.34, 0.82, 1.2);
  addPlant('bucephalandra', 243, -0.06, groundY + 0.40, 0.50, 0.72, 2.1);
  addPlant('anubias', 247, -1.48, groundY + 0.16, 0.54, 0.82, 0.8);
  addPlant('anubias', 251, 1.46, groundY + 0.16, 0.46, 0.76, 2.0);
  addPlant('cryptocoryne', 257, -0.90, groundY + 0.015, 0.52, 0.85, 0.5);
  addPlant('cryptocoryne', 263, 0.94, groundY + 0.015, 0.52, 0.88, 1.9);
  addPlant('cryptocoryne', 269, 0.08, groundY + 0.015, 0.64, 0.72, 1.2);

  // foreground carpet patches
  const mcA = buildMonteCarloPatch(271, { radiusX: 0.55, radiusZ: 0.22, count: 260 });
  mcA.position.set(-1.30, heightAt(-1.30, 0.82), 0.82); root.add(mcA);
  const mcB = buildMonteCarloPatch(277, { radiusX: 0.50, radiusZ: 0.22, count: 220 });
  mcB.position.set(1.12, heightAt(1.12, 0.84), 0.84); root.add(mcB);

  // moss clumps on hardscape
  const mossA = buildJavaMoss(281, { radiusX: 0.24, radiusY: 0.10, radiusZ: 0.18, count: 320 });
  mossA.position.set(-0.12, heightAt(-0.12, 0.46) + 0.34, 0.46); root.add(mossA);
  const mossB = buildJavaMoss(283, { radiusX: 0.20, radiusY: 0.10, radiusZ: 0.16, count: 260 });
  mossB.position.set(1.08, heightAt(1.08, 0.34) + 0.30, 0.34); root.add(mossB);

  // floating Frogbit near the surface
  const surfaceY = opts.surfaceY ?? (TANK.h / 2 - 0.22);
  addPlant('frogbit', 307, -1.15, surfaceY, 0.18, 0.95, 0.4);
  addPlant('frogbit', 311, -0.25, surfaceY, -0.28, 0.85, 2.1);
  addPlant('frogbit', 313, 0.75, surfaceY, 0.10, 0.9, 1.3);

  // collect animation metadata now that all transforms are in place
  const sway = [], bob = [];
  root.traverse((o) => {
    if (o.userData.sway) {
      const s = o.userData.sway;
      sway.push({ obj: o, axis: s.axis, base: o.rotation[s.axis], amp: s.amp, freq: s.freq, phase: s.phase });
    }
    if (o.userData.bob) {
      const b = o.userData.bob;
      bob.push({ obj: o, baseY: o.position.y, amp: b.amp, freq: b.freq, phase: b.phase });
    }
  });
  root.updateMatrixWorld(true);

  return {
    root, groundY, sway, bob,
    update(t) {
      for (const s of sway) s.obj.rotation[s.axis] = s.base + Math.sin(t * s.freq + s.phase) * s.amp;
      for (const b of bob) b.obj.position.y = b.baseY + Math.sin(t * b.freq + b.phase) * b.amp;
    }
  };
}
