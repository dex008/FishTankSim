// TankSim substrate beds: natural / white / black sand, aqua soil and river gravel.
// The bed is built as a contoured heightfield INSIDE the glass (plus side walls
// down to the tank floor), not as a slab underneath the tank. Switching texture
// at runtime leaves the shape in place.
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

function buildSkirtGeometry(W, D, T) {
  const pos = [], uv = [], idx = [];
  const vSpan = T / D;
  let base = 0;
  function quad(p0, p1, p2, p3, u0, u1, v0, v1) {
    for (const p of [p0, p1, p2, p3]) pos.push(...p);
    for (const t of [[u0, v0], [u1, v0], [u1, v1], [u0, v1]]) uv.push(...t);
    idx.push(base, base + 1, base + 2, base, base + 2, base + 3);
    base += 4;
  }
  const hx = W / 2, hz = D / 2;
  // front (+z), back (-z), right (+x), left (-x)
  quad([-hx, -T, hz], [hx, -T, hz], [hx, 0, hz], [-hx, 0, hz], 0, 1, 0, vSpan);
  quad([hx, -T, -hz], [-hx, -T, -hz], [-hx, 0, -hz], [hx, 0, -hz], 0, 1, 0, vSpan);
  quad([hx, -T, hz], [hx, -T, -hz], [hx, 0, -hz], [hx, 0, hz], 0, 1, 0, vSpan);
  quad([-hx, -T, -hz], [-hx, -T, hz], [-hx, 0, hz], [-hx, 0, -hz], 0, 1, 0, vSpan);
  const g = new THREE.BufferGeometry();
  g.setAttribute('position', new THREE.Float32BufferAttribute(pos, 3));
  g.setAttribute('uv', new THREE.Float32BufferAttribute(uv, 2));
  g.setIndex(idx);
  g.computeVertexNormals();
  return g;
}

export function createSubstrate(scene, TANK) {
  // Fit just inside the glass: glass is TANK.w x TANK.d, centred at x=0,z=0.
  const W = TANK.w - 0.04, D = TANK.d - 0.04;
  const THICKNESS = 0.20;
  const floorY = -TANK.h / 2;
  const baseY = floorY + THICKNESS; // flat perimeter sits here
  const EDGE = 0.10;                // narrow taper where the bed meets the glass

  const gauss = (x, z, cx, cz, sx, sz) => {
    const dx = (x - cx) / sx, dz = (z - cz) / sz;
    return Math.exp(-0.5 * (dx * dx + dz * dz));
  };
  // Height above baseY: rolling sand plus asymmetric dunes/islands. The two
  // larger back mounds sit under the main hardscape; two lower front dunes
  // and a centre saddle keep the foreground visibly sculpted, not flat.
  function contour(x, z) {
    let h = 0.035
      + 0.025 * Math.sin(x * 1.8 + 0.6) * Math.cos(z * 1.5 - 0.3)
      + 0.012 * Math.sin(x * 4.2 - z * 3.1 + 1.1);
    h += 0.32 * gauss(x, z, -0.85, -0.15, 0.78, 0.60);  // back-left island
    h += 0.28 * gauss(x, z, 0.95, -0.25, 0.72, 0.62);   // right island
    h += 0.22 * gauss(x, z, -1.15, 0.80, 0.52, 0.38);   // front-left dune
    h += 0.19 * gauss(x, z, 1.08, 0.88, 0.48, 0.34);    // front-right dune
    h += 0.09 * gauss(x, z, 0.15, 1.00, 0.50, 0.28);    // centre-front mound
    h += 0.15 * gauss(x, z, -0.15, -0.95, 1.10, 0.40);  // back ridge
    h += 0.06 * gauss(x, z, 0.15, 0.50, 0.70, 0.45);    // low centre rise
    // Fade to flat at the glass so the top meets the side walls cleanly.
    const ex = Math.min(1, Math.max(0, (W / 2 - Math.abs(x)) / EDGE));
    const ez = Math.min(1, Math.max(0, (D / 2 - Math.abs(z)) / EDGE));
    const sx = ex * ex * (3 - 2 * ex), sz = ez * ez * (3 - 2 * ez);
    return Math.max(0, h) * sx * sz;
  }
  function heightAt(x, z) { return baseY + contour(x, z); }

  const initTex = makeTextures('natural');
  // Keep grain size roughly constant in world units across tank sizes.
  const repX = Math.max(1.4, W / 2.12), repY = Math.max(1.1, D / 1.84);
  initTex.map.repeat.set(repX, repY);
  initTex.normalMap.repeat.set(repX, repY);
  const baseMat = {
    map: initTex.map,
    normalMap: initTex.normalMap,
    normalScale: new THREE.Vector2(0.8, 0.8),
    roughness: 0.95,
    metalness: 0.0,
    side: THREE.DoubleSide
  };
  // Top gets vertex colors (valley shade -> crest light) so the dunes read
  // clearly even under flat overhead lighting; sides use a plain copy.
  const topMaterial = new THREE.MeshStandardMaterial({ ...baseMat, vertexColors: true });
  const sideMaterial = new THREE.MeshStandardMaterial({ ...baseMat });

  // Top heightfield.
  const topGeo = new THREE.PlaneGeometry(W, D, 120, 76);
  topGeo.rotateX(-Math.PI / 2);
  const tpos = topGeo.attributes.position;
  for (let i = 0; i < tpos.count; i++) {
    tpos.setY(i, contour(tpos.getX(i), tpos.getZ(i)));
  }
  tpos.needsUpdate = true;
  let maxH = 0;
  for (let i = 0; i < tpos.count; i++) if (tpos.getY(i) > maxH) maxH = tpos.getY(i);
  // Height-based tint: hollows a little darker/cooler, crests warmer/brighter.
  {
    const cols = new Float32Array(tpos.count * 3);
    const lo = [0.72, 0.74, 0.76], hi = [1.0, 0.985, 0.94];
    for (let i = 0; i < tpos.count; i++) {
      const t = Math.pow(Math.min(1, tpos.getY(i) / (maxH || 1)), 0.8);
      cols[i * 3] = lo[0] + (hi[0] - lo[0]) * t;
      cols[i * 3 + 1] = lo[1] + (hi[1] - lo[1]) * t;
      cols[i * 3 + 2] = lo[2] + (hi[2] - lo[2]) * t;
    }
    topGeo.setAttribute('color', new THREE.BufferAttribute(cols, 3));
  }
  topGeo.computeVertexNormals();
  const topMesh = new THREE.Mesh(topGeo, topMaterial);
  topMesh.position.y = baseY;
  topMesh.receiveShadow = true;
  topMesh.name = 'substrate-top';

  // Vertical side walls from the tank floor up to the perimeter of the top.
  const sidesMesh = new THREE.Mesh(buildSkirtGeometry(W, D, THICKNESS), sideMaterial);
  sidesMesh.position.y = baseY;
  sidesMesh.receiveShadow = true;
  sidesMesh.name = 'substrate-sides';

  const group = new THREE.Group();
  group.name = 'substrate';
  group.add(topMesh, sidesMesh);
  scene.add(group);

  let current = 'natural';
  function setType(kind) {
    if (!SUBSTRATES[kind]) return current;
    const t = makeTextures(kind);
    for (const m of [topMaterial, sideMaterial]) {
      m.map = t.map;
      m.normalMap = t.normalMap;
      m.normalScale.set(kind === 'gravel' || kind === 'soil' ? 1.0 : 0.7, kind === 'gravel' || kind === 'soil' ? 1.0 : 0.7);
      m.needsUpdate = true;
    }
    t.map.needsUpdate = true;
    t.normalMap.needsUpdate = true;
    t.map.repeat.set(repX, repY);
    t.normalMap.repeat.set(repX, repY);
    current = kind;
    return current;
  }
  return {
    group,
    mesh: topMesh,
    sides: sidesMesh,
    setType,
    heightAt,
    baseY,
    topY: baseY + maxH,
    thickness: THICKNESS,
    get type() { return current; }
  };
}
