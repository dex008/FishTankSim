// Procedural fish factory — anatomically-shaped fish, no external assets.
// Body is lofted from cross-sections (not a stretched sphere), with rayed fins,
// painted skin textures and eyes. Head faces +Z, like the GLB loader expects.
import * as THREE from 'three';

// ---------- tiny helpers ----------
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const lerp = (a, b, t) => a + (b - a) * t;
const smoothstep = (a, b, x) => { const t = clamp((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t); };
const mixCol = (a, b, t) => [lerp(a[0], b[0], t), lerp(a[1], b[1], t), lerp(a[2], b[2], t)];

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

// Catmull-Rom sample of an array evenly spaced over t in [0,1]
function sampleArray(arr, t) {
  const n = arr.length - 1;
  const f = clamp(t, 0, 1) * n;
  const i = Math.min(n - 1, Math.floor(f));
  const u = f - i;
  const p0 = arr[Math.max(0, i - 1)], p1 = arr[i], p2 = arr[i + 1], p3 = arr[Math.min(n, i + 2)];
  const u2 = u * u, u3 = u2 * u;
  return 0.5 * ((2 * p1) + (-p0 + p2) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u2 + (-p0 + 3 * p1 - 3 * p2 + p3) * u3);
}

// ---------- species profiles ----------
// top/bot are fractions of maxHeight above/below the lateral centreline, sampled
// at t = 0 (snout) .. 1 (tail peduncle). Deep bodies get deep profiles.
const SPECIES = {
  tetra: {
    // profiles fitted to the Wikimedia neon-tetra reference photo
    bodyLen: 0.26, maxHeight: 0.0387, widthRatio: 0.44,
    top: [0.01, 0.43, 0.68, 0.84, 0.94, 0.99, 0.98, 0.90, 0.76, 0.52, 0.15],
    bot: [-0.01, -0.43, -0.68, -0.84, -0.94, -0.99, -0.98, -0.90, -0.76, -0.52, -0.15],
    eye: { t: 0.114, yFrac: -0.11, r: 0.0085, iris: [150, 138, 108] },
    tail: { length: 0.092, spread: 0.70, shape: (r) => 0.48 + 0.60 * r * r },
    dorsal: { t0: 0.44, t1: 0.66, maxH: 0.040, sweep: 0.62, heights: [0.15, 0.55, 0.9, 1.0, 0.85, 0.6, 0.35, 0.15] },
    anal: { t0: 0.62, t1: 0.80, maxH: 0.028, sweep: 0.55, heights: [0.15, 0.6, 0.95, 0.9, 0.65, 0.4, 0.2] },
    adipose: { t0: 0.84, t1: 0.885, maxH: 0.020, sweep: 0.65 },
    pectoral: { t: 0.235, yFrac: -0.05, length: 0.045, spread: 0.55, out: 0.9 },
    pelvic: { t: 0.30, yFrac: -0.86, length: 0.042, spread: 0.28, back: 0.62 },
    finColor: 0xffffff, finOpacity: 0.95,
    cruise: 0.42, turn: 0.030, depthY: 0.10, swimAmp: 0.80
  },
  platy: {
    // profiles fitted to the yellow sunset-platy reference photo
    bodyLen: 0.30, maxHeight: 0.0609, widthRatio: 0.52,
    top: [0.16, 0.57, 0.81, 0.96, 1.00, 0.96, 0.89, 0.88, 0.83, 0.65, 0.34],
    bot: [-0.16, -0.57, -0.81, -0.96, -1.00, -0.96, -0.89, -0.88, -0.83, -0.65, -0.34],
    eye: { t: 0.136, yFrac: 0.58, r: 0.0115, iris: [160, 136, 86] },
    tail: { length: 0.095, spread: 0.85, shape: (r) => 1.0 - 0.22 * r * r },
    dorsal: { t0: 0.43, t1: 0.70, maxH: 0.070, sweep: 0.55, heights: [0.12, 0.45, 0.8, 1.0, 0.95, 0.75, 0.5, 0.28, 0.12] },
    anal: { t0: 0.56, t1: 0.77, maxH: 0.055, sweep: 0.5, heights: [0.15, 0.55, 0.9, 1.0, 0.85, 0.55, 0.3, 0.12] },
    pectoral: { t: 0.25, yFrac: -0.10, length: 0.062, spread: 0.6, out: 0.95 },
    pelvic: { t: 0.30, yFrac: -0.88, length: 0.060, spread: 0.30, back: 0.55 },
    finColor: 0xffffff, finOpacity: 0.95,
    cruise: 0.36, turn: 0.026, depthY: -0.25, swimAmp: 0.95
  },
  angel: {
    // profiles fitted to the gold angelfish reference photo
    bodyLen: 0.30, maxHeight: 0.1011, widthRatio: 0.20,
    top: [0.05, 0.37, 0.63, 0.82, 0.96, 1.00, 0.96, 0.86, 0.70, 0.43, 0.12],
    bot: [-0.05, -0.37, -0.63, -0.82, -0.96, -1.00, -0.96, -0.86, -0.70, -0.43, -0.12],
    eye: { t: 0.256, yFrac: 0.37, r: 0.0145, iris: [172, 108, 50] },
    tail: { length: 0.120, spread: 0.88, shape: (r) => 0.98 - 0.15 * r * r },
    dorsal: {
      t0: 0.20, t1: 0.82, maxH: 0.170, sweep: 0.36,
      heights: [0.18, 0.50, 0.78, 0.93, 1.0, 0.98, 0.92, 0.84, 0.75, 0.66, 0.56, 0.47, 0.36]
    },
    anal: {
      t0: 0.30, t1: 0.83, maxH: 0.150, sweep: 0.36,
      heights: [0.20, 0.52, 0.80, 0.95, 1.0, 0.96, 0.88, 0.78, 0.68, 0.58, 0.48, 0.40, 0.30]
    },
    pectoral: { t: 0.28, yFrac: -0.02, length: 0.092, spread: 0.55, out: 1.0 },
    pelvic: { t: 0.275, yFrac: -0.90, length: 0.225, spread: 0.10, back: 0.55 },
    finColor: 0xffffff, finOpacity: 0.95,
    cruise: 0.27, turn: 0.020, depthY: 0.20, swimAmp: 1.25
  }
};

// ---------- body geometry ----------
function buildBodyGeometry(cfg) {
  const N = 44, M = 22;
  const pos = [], uv = [], idx = [];
  const halfL = cfg.bodyLen / 2;
  for (let i = 0; i <= N; i++) {
    const t = i / N;
    const z = halfL * (1 - 2 * t);
    const top = sampleArray(cfg.top, t) * cfg.maxHeight;
    const bot = sampleArray(cfg.bot, t) * cfg.maxHeight;
    const cy = (top + bot) / 2;
    const hh = (top - bot) / 2;
    const hw = cfg.widthRatio * hh;
    for (let j = 0; j <= M; j++) {
      const phi = (j / M) * Math.PI * 2;
      const cx = Math.cos(phi), sy = Math.sin(phi);
      const x = Math.sign(cx) * Math.pow(Math.abs(cx), 0.9) * hw;
      const y = cy + Math.sign(sy) * Math.pow(Math.abs(sy), 0.9) * hh;
      pos.push(x, y, z);
      uv.push(t, j / M);
    }
  }
  for (let i = 0; i < N; i++) {
    for (let j = 0; j < M; j++) {
      const a = i * (M + 1) + j, b = (i + 1) * (M + 1) + j;
      const c = i * (M + 1) + j + 1, d = (i + 1) * (M + 1) + j + 1;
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

// ---------- fin geometry ----------
// A fan from a base line: rays spread in the YZ plane (x=0), pointing -Z.
function buildFanGeometry(length, spread, shapeFn, baseHalfSpread, rays = 20, segs = 5) {
  const pos = [], uv = [], idx = [];
  for (let i = 0; i < rays; i++) {
    const r = rays === 1 ? 0 : (i / (rays - 1)) * 2 - 1;
    const ang = r * spread;
    const len = length * shapeFn(r);
    const baseY = r * baseHalfSpread;
    for (let k = 0; k <= segs; k++) {
      const s = k / segs;
      pos.push(0, baseY + Math.sin(ang) * len * s, -Math.cos(ang) * len * s);
      uv.push(i / (rays - 1), s);
    }
  }
  for (let i = 0; i < rays - 1; i++) {
    for (let k = 0; k < segs; k++) {
      const a = i * (segs + 1) + k, b = (i + 1) * (segs + 1) + k;
      idx.push(a, b, a + 1, b, b + 1, a + 1);
    }
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  geo.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
  geo.setIndex(idx);
  geo.computeVertexNormals();
  return geo;
}

// A fin growing off the top (side=+1) or bottom (side=-1) body contour.
function buildRidgeGeometry(cfg, fin, side, rays = 18, segs = 4) {
  const pos = [], uv = [], idx = [];
  const halfL = cfg.bodyLen / 2;
  const heights = fin.heights || [0.15, 0.55, 0.9, 1.0, 0.85, 0.55, 0.3, 0.1];
  for (let i = 0; i < rays; i++) {
    const f = rays === 1 ? 0 : i / (rays - 1);
    const t = lerp(fin.t0, fin.t1, f);
    const z = halfL * (1 - 2 * t);
    const top = sampleArray(cfg.top, t) * cfg.maxHeight;
    const bot = sampleArray(cfg.bot, t) * cfg.maxHeight;
    const yBase = side > 0 ? top : bot;
    const h = fin.maxH * sampleArray(heights, f);
    const sweep = fin.sweep || 0.5;
    const dy = side * Math.cos(sweep), dz = -Math.sin(sweep);
    for (let k = 0; k <= segs; k++) {
      const s = k / segs;
      pos.push(0, yBase - side * 0.004 + dy * h * s, z + dz * h * s);
      uv.push(f, s);
    }
  }
  for (let i = 0; i < rays - 1; i++) {
    for (let k = 0; k < segs; k++) {
      const a = i * (segs + 1) + k, b = (i + 1) * (segs + 1) + k;
      idx.push(a, b, a + 1, b, b + 1, a + 1);
    }
  }
  const geo = new THREE.BufferGeometry();
  geo.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  geo.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
  geo.setIndex(idx);
  geo.computeVertexNormals();
  return geo;
}

// ---------- textures ----------
const texCache = {};

function canvasTex(w, h, draw, srgb, flipY = true) {
  const c = document.createElement('canvas');
  c.width = w; c.height = h;
  const x = c.getContext('2d');
  draw(x, w, h);
  const tex = new THREE.CanvasTexture(c);
  if (srgb) tex.colorSpace = THREE.SRGBColorSpace;
  tex.wrapS = tex.wrapT = THREE.ClampToEdgeWrapping;
  tex.anisotropy = 4;
  // our UV painters use v=0 at canvas row 0, so texture-space rows must not be flipped
  tex.flipY = flipY;
  return tex;
}

function finTexture(kind) {
  const key = 'fin' + kind;
  if (texCache[key]) return texCache[key];
  // Colour + ray density matched to each species' reference photo.
  const pal = {
    tetra: { base: [212, 224, 220], tip: [228, 236, 233], ray: [104, 118, 118], aBase: 0.62, aTip: 0.20, rays: 28, margin: null },
    platy: { base: [240, 184, 72], tip: [250, 222, 126], ray: [38, 28, 14], aBase: 0.86, aTip: 0.48, rays: 30, margin: [22, 18, 12] },
    angel: { base: [250, 226, 176], tip: [226, 222, 208], ray: [130, 116, 90], aBase: 0.78, aTip: 0.28, rays: 26, margin: [138, 128, 110] }
  }[kind];
  const W = 512, H = 256;
  texCache[key] = canvasTex(W, H, (x, w, h) => {
    const img = x.createImageData(w, h);
    for (let py = 0; py < h; py++) {
      const v = py / (h - 1);
      for (let px = 0; px < w; px++) {
        const u = px / (w - 1);
        // dark ray lines running base -> tip
        const phase = (u * pal.rays) % 1;
        const dist = Math.min(phase, 1 - phase);
        const ray = smoothstep(0.18, 0.015, dist);
        let col = mixCol(pal.base, pal.tip, v);
        // finer secondary rays
        const fine = smoothstep(0.10, 0.01, (u * pal.rays * 3) % 1);
        col = mixCol(col, pal.ray, Math.min(1, ray * 0.62 + fine * 0.10));
        let a = lerp(pal.aBase, pal.aTip, v);
        if (pal.margin) {
          const edge = smoothstep(0.80, 0.94, v);
          col = mixCol(col, pal.margin, edge * 0.9);
          a = lerp(a, 0.93, edge * 0.65);
        }
        const n = 0.94 + 0.06 * Math.sin(u * 47.0 + v * 29.0);
        col = col.map((c) => clamp(c * n, 0, 255));
        a = clamp(a + ray * 0.16 + fine * 0.04, 0, 1);
        const i = (py * w + px) * 4;
        img.data[i] = col[0];
        img.data[i + 1] = col[1];
        img.data[i + 2] = col[2];
        img.data[i + 3] = Math.round(a * 255);
      }
    }
    x.putImageData(img, 0, 0);
  }, true, false);
  return texCache[key];
}

function eyeTexture(iris) {
  const key = 'eye' + iris.join(',');
  if (texCache[key]) return texCache[key];
  texCache[key] = canvasTex(64, 64, (x) => {
    x.fillStyle = '#0b0d0e'; x.fillRect(0, 0, 64, 64);
    const g = x.createRadialGradient(32, 32, 1, 32, 32, 31);
    const ir = `rgb(${iris[0]},${iris[1]},${iris[2]})`;
    const irDark = `rgb(${iris[0] * 0.45 | 0},${iris[1] * 0.45 | 0},${iris[2] * 0.45 | 0})`;
    g.addColorStop(0.0, '#050606');
    g.addColorStop(0.40, '#050606');
    g.addColorStop(0.46, ir);
    g.addColorStop(0.72, ir);
    g.addColorStop(0.82, irDark);
    g.addColorStop(0.93, '#101415');
    g.addColorStop(1.0, '#08090a');
    x.fillStyle = g; x.beginPath(); x.arc(32, 32, 31, 0, Math.PI * 2); x.fill();
    // highlight
    x.fillStyle = 'rgba(255,255,255,0.6)';
    x.beginPath(); x.arc(24, 22, 2.8, 0, Math.PI * 2); x.fill();
    x.fillStyle = 'rgba(255,255,255,0.22)';
    x.beginPath(); x.arc(34, 38, 1.6, 0, Math.PI * 2); x.fill();
  }, true);
  return texCache[key];
}

function paintBody(kind) {
  const cfg = SPECIES[kind];
  const W = 512, H = 256;
  const tex = canvasTex(W, H, (x) => {
    const img = x.createImageData(W, H);
    const stops = {
      tetra: [[-1, [247, 249, 248]], [-0.30, [214, 223, 225]], [0, [172, 188, 191]], [0.35, [108, 137, 141]], [0.70, [64, 84, 82]], [1, [44, 59, 57]]],
      platy: [[-1, [248, 226, 186]], [-0.30, [240, 188, 118]], [0, [225, 139, 57]], [0.40, [191, 96, 33]], [0.75, [122, 72, 34]], [1, [80, 63, 42]]],
      angel: [[-1, [246, 248, 247]], [-0.30, [229, 235, 233]], [0, [197, 207, 205]], [0.40, [152, 165, 162]], [0.75, [104, 118, 115]], [1, [76, 90, 87]]]
    }[kind];
    const gradAt = (h) => {
      if (h <= stops[0][0]) return stops[0][1].slice();
      for (let i = 0; i < stops.length - 1; i++) {
        const [h0, c0] = stops[i], [h1, c1] = stops[i + 1];
        if (h <= h1) return mixCol(c0, c1, (h - h0) / (h1 - h0));
      }
      return stops[stops.length - 1][1].slice();
    };
    for (let py = 0; py < H; py++) {
      const v = py / (H - 1);
      const phi = v * Math.PI * 2;
      const h = Math.sin(phi);
      for (let px = 0; px < W; px++) {
        const t = px / (W - 1);
        let col = gradAt(h);
        let emis = [0, 0, 0];
        // gill line
        const gill = Math.exp(-Math.pow((t - 0.255) / 0.011, 2)) * smoothstep(-0.45, -0.1, h) * (1 - smoothstep(0.45, 0.8, h));
        if (gill > 0.01 && t > 0.18) col = mixCol(col, [col[0] * 0.5, col[1] * 0.5, col[2] * 0.5], gill * 0.55);
        if (kind === 'tetra') {
          // neon blue-green stripe along upper flank
          const blueH = smoothstep(0.10, 0.22, h) * (1 - smoothstep(0.44, 0.58, h));
          const blueT = smoothstep(0.12, 0.22, t) * (1 - smoothstep(0.72, 0.84, t));
          const blueW = blueH * blueT;
          if (blueW > 0.001) {
            const core = smoothstep(0.26, 0.36, h) * (1 - smoothstep(0.38, 0.46, h));
            const bc = mixCol([28, 196, 236], [135, 246, 255], core * 0.75);
            col = mixCol(col, bc, blueW * 0.88);
            emis = [lerp(emis[0], [35, 180, 220][0], blueW * 0.75), lerp(emis[1], 190, blueW * 0.75), lerp(emis[2], 235, blueW * 0.75)];
          }
          // red belly stripe toward the rear
          const redH = smoothstep(-0.34, -0.16, h) * (1 - smoothstep(0.00, 0.14, h));
          const redT = smoothstep(0.36, 0.46, t) * (1 - smoothstep(0.80, 0.90, t));
          const redW = redH * redT;
          if (redW > 0.001) col = mixCol(col, [228, 38, 46], redW * 0.85);
        } else if (kind === 'platy') {
          // dark mottling / speckles
          const n1 = vnoise(t * 26 + 3.1, (h + 1) * 13);
          const n2 = vnoise(t * 70, (h + 1) * 34);
          if (n1 > 0.74) col = mixCol(col, [52, 36, 20], (n1 - 0.74) / 0.26 * 0.32);
          if (n2 > 0.82) col = mixCol(col, [30, 22, 14], (n2 - 0.82) / 0.18 * 0.28);
          // dark tail-base blotch
          const tailSpot = smoothstep(0.74, 0.90, t) * (1 - smoothstep(0.30, 0.60, Math.abs(h)));
          col = mixCol(col, [58, 38, 20], tailSpot * 0.35);
        } else if (kind === 'angel') {
          // three vertical bars
          for (const bt of [0.30, 0.51, 0.72]) {
            const bw = Math.exp(-Math.pow((t - bt) / 0.034, 2));
            const bh = 0.45 + 0.55 * (1 - Math.abs(h) * 0.5);
            const w = bw * bh;
            col = mixCol(col, [58, 64, 62], w * 0.72);
          }
          // faint head band
          const hb = Math.exp(-Math.pow((t - 0.075) / 0.02, 2));
          col = mixCol(col, [82, 88, 84], hb * 0.35);
        }
        // scale micro-variation: real flank shimmer (subtle cells + random glints)
        const cellShade = scaleHeightAt(t, h);
        col = col.map((c) => clamp(c * (0.93 + 0.10 * cellShade), 0, 255));
        const row = Math.floor(h * 14), off = (row & 1) ? 0.5 : 0, uu = t * 38 + off;
        const cell = hash2(Math.floor(uu) * 1.7, row * 3.1);
        if (cell > 0.80) col = mixCol(col, [255, 255, 250], (cell - 0.80) / 0.20 * 0.13);
        const grain = 0.96 + 0.07 * vnoise(t * 140, (h + 1) * 70);
        col = col.map((c) => clamp(c * grain, 0, 255));
        // mouth
        const mouth = (1 - smoothstep(0.02, 0.06, t)) * smoothstep(-0.5, -0.2, h) * (1 - smoothstep(0.02, 0.25, h));
        col = mixCol(col, [40, 36, 34], mouth * 0.65);
        const i = (py * W + px) * 4;
        img.data[i] = col[0]; img.data[i + 1] = col[1]; img.data[i + 2] = col[2]; img.data[i + 3] = 255;
        if (emis[0] + emis[1] + emis[2] > 0.5) {
          // stash for the emissive map (drawn next)
          img.data[i + 3] = 255;
        }
      }
    }
    x.putImageData(img, 0, 0);
  }, true, false);
  return tex;
}

function paintEmissive(kind) {
  const key = 'emis' + kind;
  if (texCache[key]) return texCache[key];
  const W = 512, H = 256;
  texCache[key] = canvasTex(W, H, (x, w, h) => {
    x.fillStyle = '#000'; x.fillRect(0, 0, w, h);
    if (kind !== 'tetra') return;
    const img = x.getImageData(0, 0, w, h);
    for (let py = 0; py < h; py++) {
      const v = py / (h - 1);
      const hh = Math.sin(v * Math.PI * 2);
      const blueH = smoothstep(0.10, 0.22, hh) * (1 - smoothstep(0.44, 0.58, hh));
      for (let px = 0; px < w; px++) {
        const t = px / (w - 1);
        const blueT = smoothstep(0.12, 0.22, t) * (1 - smoothstep(0.72, 0.84, t));
        const wgt = blueH * blueT;
        if (wgt > 0.01) {
          const core = smoothstep(0.26, 0.36, hh) * (1 - smoothstep(0.38, 0.46, hh));
          const i = (py * w + px) * 4;
          img.data[i] = Math.round(lerp(20, 160, core) * wgt);
          img.data[i + 1] = Math.round(lerp(150, 250, core) * wgt);
          img.data[i + 2] = Math.round(lerp(215, 255, core) * wgt);
        }
      }
    }
    x.putImageData(img, 0, 0);
  }, true, false);
  return texCache[key];
}

function scaleHeightAt(t, hnorm) {
  const rows = 14;
  const row = Math.floor(hnorm * rows);
  const off = (row & 1) ? 0.5 : 0;
  const u = t * 38 + off;
  const dx = (u - Math.floor(u)) - 0.5;
  const dy = (hnorm * rows - row) - 0.5;
  const rr = Math.sqrt(dx * dx * 1.0 + dy * dy * 2.6);
  return smoothstep(0.62, 0.20, rr);
}

// (A tangent-space scale normal map was tried here; at fish screen size it
// aliased into a visible mesh, so scale relief is painted as colour shimmer
// instead — see the cellShade/glint block in paintBody.)

// ---------- optional environment reflection (set by the host scene) ----------
let fishEnv = null;
export function setFishEnvironment(tex) { fishEnv = tex; }
function withEnv(mat, intensity) {
  if (fishEnv) { mat.envMap = fishEnv; mat.envMapIntensity = intensity; }
  return mat;
}

// ---------- optional photo-derived skins (assets/skins/*_skin.png) ----------
// If a photo skin is supplied for a species, it replaces the painted body map
// and the painted eye discs (the photo already contains a real eye).
const FISH_SKINS = {};
export function setFishSkins(map) { Object.assign(FISH_SKINS, map); }
export function hasPhotoSkin(kind) { return !!FISH_SKINS[kind]; }

// ---------- geometry cache (shared across all fish of a kind) ----------
const geoCache = {};
function getGeometries(kind) {
  if (geoCache[kind]) return geoCache[kind];
  const cfg = SPECIES[kind];
  const halfL = cfg.bodyLen / 2;
  const pedH = (sampleArray(cfg.top, 1) - sampleArray(cfg.bot, 1)) * cfg.maxHeight * 0.5;
  const g = {
    body: buildBodyGeometry(cfg),
    tail: buildFanGeometry(cfg.tail.length, cfg.tail.spread, cfg.tail.shape, pedH * 1.15, 24, 5),
    dorsal: buildRidgeGeometry(cfg, cfg.dorsal, 1),
    anal: buildRidgeGeometry(cfg, cfg.anal, -1),
    pectoral: buildFanGeometry(cfg.pectoral.length, cfg.pectoral.spread, (r) => 1 - 0.22 * r * r, cfg.pectoral.length * 0.06, 9, 3),
    pelvic: buildFanGeometry(cfg.pelvic.length, cfg.pelvic.spread, (r) => 1 - 0.15 * r * r, cfg.pelvic.length * 0.02, 6, 4)
  };
  if (cfg.adipose) {
    g.adipose = buildRidgeGeometry(cfg, {
      t0: cfg.adipose.t0, t1: cfg.adipose.t1, maxH: cfg.adipose.maxH, sweep: cfg.adipose.sweep,
      heights: [0.15, 0.75, 1.0, 0.55]
    }, 1, 6, 2);
  }
  geoCache[kind] = g;
  return g;
}

// ---------- swim shader, shared with GLB models ----------
function applySwim(material, shaders) {
  material.onBeforeCompile = (sh) => {
    sh.uniforms.uSwimPh = { value: 0 };
    sh.uniforms.uSwimAmp = { value: 0.5 };
    sh.uniforms.uLen = { value: 0.35 };
    sh.vertexShader = 'uniform float uSwimPh;\nuniform float uSwimAmp;\nuniform float uLen;\n' +
      sh.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>
        float swimW = smoothstep(0.45, -0.5, transformed.z / uLen);
        transformed.x += sin(uSwimPh - transformed.z / uLen * 7.0) * 0.09 * uSwimAmp * swimW;
        transformed.y += cos(uSwimPh * 0.6 - transformed.z / uLen * 5.0) * 0.02 * uSwimAmp * swimW;`);
    shaders.push(sh);
  };
  material.customProgramCacheKey = () => 'tanksimSwim';
  material.needsUpdate = true;
}

// ---------- public API ----------
export function createProceduralFish(kind, phase = 0) {
  const cfg = SPECIES[kind];
  const geos = getGeometries(kind);
  const finTex = finTexture(kind);
  const shaders = [];
  const pecs = [];
  const group = new THREE.Group();
  const halfL = cfg.bodyLen / 2;

  // body: photo-projected skin when available, otherwise painted skin
  const photoSkin = FISH_SKINS[kind] || null;
  const bodyMat = withEnv(new THREE.MeshPhysicalMaterial({
    map: photoSkin || paintBody(kind),
    roughness: photoSkin ? 0.34 : 0.30,
    metalness: photoSkin ? 0.08 : 0.12,
    clearcoat: photoSkin ? 0.35 : 0.40,
    clearcoatRoughness: 0.25,
    iridescence: photoSkin ? 0.15 : (kind === 'tetra' ? 0.75 : kind === 'angel' ? 0.35 : 0.30),
    iridescenceIOR: 1.32
  }), 0.2);
  if (!photoSkin && kind === 'tetra') {
    bodyMat.emissive = new THREE.Color(0xffffff);
    bodyMat.emissiveMap = paintEmissive('tetra');
    bodyMat.emissiveIntensity = 0.55;
  }
  applySwim(bodyMat, shaders);
  const body = new THREE.Mesh(geos.body, bodyMat);
  body.castShadow = true;
  group.add(body);

  // fins: back of the body, translucent, ray-striped
  const finMat = () => {
    const m = withEnv(new THREE.MeshStandardMaterial({
      map: finTex, color: 0xffffff, transparent: true, opacity: 0.95,
      side: THREE.DoubleSide, roughness: 0.42, metalness: 0.0, depthWrite: false
    }), 0.15);
    applySwim(m, shaders);
    return m;
  };

  const tail = new THREE.Mesh(geos.tail, finMat());
  tail.position.set(0, (sampleArray(cfg.top, 1) + sampleArray(cfg.bot, 1)) * cfg.maxHeight * 0.5, -halfL * 0.96);
  group.add(tail);

  const dorsal = new THREE.Mesh(geos.dorsal, finMat());
  group.add(dorsal);
  const anal = new THREE.Mesh(geos.anal, finMat());
  group.add(anal);
  if (geos.adipose) group.add(new THREE.Mesh(geos.adipose, finMat()));

  // paired pectoral fins, one on each flank
  for (const side of [-1, 1]) {
    const m = finMat();
    const mesh = new THREE.Mesh(geos.pectoral, m);
    const t = cfg.pectoral.t;
    const top = sampleArray(cfg.top, t) * cfg.maxHeight;
    const bot = sampleArray(cfg.bot, t) * cfg.maxHeight;
    const cy = (top + bot) / 2, hh = (top - bot) / 2;
    const hw = cfg.widthRatio * hh;
    const yFrac = cfg.pectoral.yFrac;
    const x = hw * Math.sqrt(Math.max(0.05, 1 - yFrac * yFrac));
    const y = cy + yFrac * hh;
    const z = halfL * (1 - 2 * t);
    mesh.position.set(side * (x + 0.004), y, z);
    const baseRot = -side * cfg.pectoral.out;
    mesh.rotation.y = baseRot;
    mesh.rotation.x = -0.18;
    group.add(mesh);
    pecs.push({ mesh, base: baseRot, side });
  }

  // paired pelvic fins: long trailing filaments on angelfish, small on others
  for (const side of [-1, 1]) {
    const m = withEnv(new THREE.MeshStandardMaterial({
      map: finTex, color: kind === 'angel' ? 0xf1f1e8 : 0xffffff, transparent: true, opacity: 0.95,
      side: THREE.DoubleSide, roughness: 0.42, metalness: 0.0, depthWrite: false
    }), 0.15);
    applySwim(m, shaders);
    const mesh = new THREE.Mesh(geos.pelvic, m);
    const t = cfg.pelvic.t;
    const top = sampleArray(cfg.top, t) * cfg.maxHeight;
    const bot = sampleArray(cfg.bot, t) * cfg.maxHeight;
    const cy = (top + bot) / 2, hh = (top - bot) / 2;
    const hw = cfg.widthRatio * hh;
    const yFrac = cfg.pelvic.yFrac;
    const x = hw * Math.sqrt(Math.max(0.05, 1 - yFrac * yFrac));
    const y = cy + yFrac * hh;
    const z = halfL * (1 - 2 * t);
    mesh.position.set(side * (x + 0.002), y, z);
    mesh.rotation.x = -Math.PI / 2 + cfg.pelvic.back;
    mesh.rotation.z = side * 0.07;
    group.add(mesh);
  }

  // painted eyes are only needed on the procedural skin
  const eyeTex = photoSkin ? null : eyeTexture(cfg.eye.iris);
  const eyeMat = eyeTex ? withEnv(new THREE.MeshStandardMaterial({ map: eyeTex, roughness: 0.18, metalness: 0.05 }), 0.6) : null;
  if (eyeMat) {
    applySwim(eyeMat, shaders);
    const t = cfg.eye.t;
    const top = sampleArray(cfg.top, t) * cfg.maxHeight;
    const bot = sampleArray(cfg.bot, t) * cfg.maxHeight;
    const cy = (top + bot) / 2, hh = (top - bot) / 2;
    const hw = cfg.widthRatio * hh;
    const yFrac = cfg.eye.yFrac;
    const x = hw * Math.sqrt(Math.max(0.02, 1 - yFrac * yFrac));
    const y = cy + yFrac * hh;
    const z = halfL * (1 - 2 * t);
    for (const side of [-1, 1]) {
      const eye = new THREE.Mesh(new THREE.CircleGeometry(cfg.eye.r, 20), eyeMat);
      eye.position.set(side * (x + 0.0012), y, z);
      eye.rotation.y = side * Math.PI / 2;
      group.add(eye);
    }
  }

  // overall length feeds the swim shader
  const box = new THREE.Box3().setFromObject(group);
  const size = new THREE.Vector3();
  box.getSize(size);
  const zLen = Math.max(size.z, 0.05);
  for (const sh of shaders) {
    sh.uniforms.uLen.value = zLen;
    sh.uniforms.uSwimPh.value = phase * 1.7;
  }

  return { group, shaders, pecs, kind, cruise: cfg.cruise, turn: cfg.turn, depthY: cfg.depthY, swimAmp: cfg.swimAmp };
}
