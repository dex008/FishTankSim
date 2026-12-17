import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { createAquascape, PLANT_CARE, setPlantCondition } from './aquascape.js';
import { createSubstrate, SUBSTRATES } from './substrate.js';
import { createEquipment, FILTERS, CO2_SYSTEMS } from './equipment.js';
import { LIGHTS, lightingMetrics, createLighting } from './lighting.js';
import {
  TANK_PRESETS, TANK_PRESET_LIST, createTankRecord, cloneTankRecord,
  loadLibrary, saveLibrary, tankVolumes, fishCount, makeBackup, parseBackupText
} from './tanks.js';

// ---------- utils ----------
function mulberry32(seed) {
  return function () {
    seed |= 0; seed = (seed + 0x6d2b79f5) | 0;
    let t = Math.imul(seed ^ (seed >>> 15), 1 | seed);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
const rand = mulberry32(1337);
const $ = (id) => document.getElementById(id);
const msg = $('msg');
const qp = new URLSearchParams(location.search);
const clamp = (v, a, b) => Math.max(a, Math.min(b, v));
const REF_TANK = { w: 4.5, h: 3.0, d: 3.0 };
const APP_VERSION = '0.2.3';
const PLANT_ORDER = Object.keys(PLANT_CARE);
const FISH_ORDER = ['angel', 'platy', 'tetra'];
// Temporary molly-only roster: every fish uses one of the built molly GLBs.
// The old record keys (tetra/platy/angel) remain only as hidden behaviour groups.
const MOLLY_CATALOG = [
  { id: 'calico_round', file: 'molly/calico_round.glb' },
  { id: 'dalmatian_veil', file: 'molly/dalmatian_veil.glb' },
  { id: 'sakura_veil', file: 'molly/sakura_veil.glb' },
  { id: 'lemonhead_round', file: 'molly/lemonhead_round.glb' },
  { id: 'dalmatian_lyre', file: 'molly/dalmatian_lyre.glb' },
  { id: 'sakura_round', file: 'molly/sakura_round.glb' },
  { id: 'lemonhead_veil', file: 'molly/lemonhead_veil.glb' },
  { id: 'dalmatian_round', file: 'molly/dalmatian_round.glb' },
  { id: 'lemonhead_lyre', file: 'molly/lemonhead_lyre.glb' },
  { id: 'sakura_lyre', file: 'molly/sakura_lyre.glb' },
  { id: 'dalmatian_classic', file: 'molly/dalmatian_classic.glb' }
];
// Balloon molly length in this roster: 5–7 cm. One scene unit is 1 dm = 10 cm.
const MOLLY_SIZE_MIN = 0.50, MOLLY_SIZE_MAX = 0.70;

// ---------- renderer / scene ----------
const canvas = document.getElementById('scene');
const renderer = new THREE.WebGLRenderer({ canvas, antialias: true });
renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
renderer.setSize(innerWidth, innerHeight);
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.15;
renderer.shadowMap.enabled = true;
renderer.shadowMap.type = THREE.PCFSoftShadowMap;

const scene = new THREE.Scene();
scene.background = new THREE.Color(0x03121a);
scene.fog = new THREE.FogExp2(0x06222e, 0.045);

const camera = new THREE.PerspectiveCamera(50, innerWidth / innerHeight, 0.1, 100);
let yaw = 0.5, pitch = 0.32, dist = 7.2, fitDist = 7.2, minDist = 4.5, maxDist = 11.6;
let autoOrbit = true;
if (qp.has('pitch')) pitch = parseFloat(qp.get('pitch'));
if (qp.has('yaw')) yaw = parseFloat(qp.get('yaw'));
if (qp.has('still')) autoOrbit = false;
let initialDistOverride = qp.has('dist') ? parseFloat(qp.get('dist')) : null;

// ---------- shared lights ----------
scene.add(new THREE.AmbientLight(0x88b8cc, 0.55));
const topLight = new THREE.DirectionalLight(0xeaffff, 2.2);
topLight.position.set(1.5, 6, 1.5);
topLight.castShadow = true;
topLight.shadow.mapSize.set(1024, 1024);
scene.add(topLight);
const glowLight = new THREE.PointLight(0x66d9ff, 12, 12, 1.8);
glowLight.position.set(0, 2.6, 0);
scene.add(glowLight);
const backLight = new THREE.PointLight(0x1a6f8f, 8, 20, 2);
backLight.position.set(0, 1.5, -4);
scene.add(backLight);

// ---------- shared backdrop ----------
{
  const p = new THREE.Mesh(new THREE.PlaneGeometry(40, 20), new THREE.MeshBasicMaterial({ color: 0x04141d }));
  p.position.set(0, 3, -6);
  scene.add(p);
  const c = document.createElement('canvas'); c.width = 256; c.height = 128;
  const ctx = c.getContext('2d');
  const gr = ctx.createLinearGradient(0, 0, 0, 128);
  gr.addColorStop(0, '#0e4a5e'); gr.addColorStop(0.6, '#072a38'); gr.addColorStop(1, '#02090e');
  ctx.fillStyle = gr; ctx.fillRect(0, 0, 256, 128);
  const p2 = new THREE.Mesh(
    new THREE.PlaneGeometry(16, 7),
    new THREE.MeshBasicMaterial({ map: new THREE.CanvasTexture(c), transparent: true, opacity: 0.95 })
  );
  p2.position.set(0, 1.6, -5.4);
  scene.add(p2);
}

// ---------- molly GLB fish models ----------
const MODELS = {};
{
  const gltfLoader = new GLTFLoader();
  const loaded = await Promise.all(MOLLY_CATALOG.map(async (variant) => {
    try {
      const gltf = await gltfLoader.loadAsync('./assets/fish/' + variant.file);
      return [variant.id, gltf.scene];
    } catch (e) {
      console.warn('[tanksim] molly model missing:', variant.id, e && e.message ? e.message : e);
      return null;
    }
  }));
  for (const item of loaded) if (item) MODELS[item[0]] = item[1];
  let withFin = 0;
  for (const scene of Object.values(MODELS)) {
    scene.traverse((o) => { if (o.isMesh && o.geometry.attributes._fin) withFin++; });
  }
  console.log('[tanksim] molly models loaded:', Object.keys(MODELS).length + '/' + MOLLY_CATALOG.length,
    'fin masks:', withFin + '/' + MOLLY_CATALOG.length);
}

// ---------- library + active-tank bindings ----------
let library = null;
let active = null;
let activeRecord = null;
const runtimeCache = new Map();
let TANK = null, tankRoot = null, substrate = null, aquascape = null, equipment = null, lighting = null;
let sim = null, plantHealth = null, plantFactors = {}, fishes = [], food = [], rays = [], causticsMat = null;
let fishFloorY = -1, bubGeo = null, bubPos = null, NB = 90, preset = null, waterLiters = 36;
let spawnTaken = [];
let careOpen = false, libraryOpen = false, screenMode = false;
let lastActive = performance.now(), lastSaveAt = 0;
let newTankNameEdited = false;
let pendingRestore = null, backupBusy = false;

function persist(force = false) {
  if (!library) return false;
  const now = performance.now();
  if (!force && now - lastSaveAt < 4000) return false;
  lastSaveAt = now;
  if (activeRecord) activeRecord.updatedAt = Date.now();
  return saveLibrary(library);
}

function sanitizeRecordAgainstCatalog(record) {
  const p = TANK_PRESETS[record.presetId] || TANK_PRESETS.standard40;
  const s = record.sim;
  record.presetId = p.id;
  if (!SUBSTRATES[s.substrate]) s.substrate = p.substrate;
  if (!FILTERS[s.filterType]) s.filterType = p.filterType;
  if (!CO2_SYSTEMS[s.co2System]) s.co2System = p.co2System;
  if (!LIGHTS[s.lightModel]) s.lightModel = p.lightModel;
  s.lightDim = clamp(Number(s.lightDim) || 0, 0, 100);
  if (s.co2System === 'none') s.co2On = false;
  for (const k of ['light', 'filter', 'air', 'co2On']) s[k] = !!s[k];
  return record;
}

// ---------- fish construction ----------
function fishSpawn() {
  const bx = Math.max(0.20, TANK.w / 2 - 0.46);
  const bz = Math.max(0.20, TANK.d / 2 - 0.44);
  const y0 = fishFloorY + 0.24;
  const y1 = TANK.h / 2 - 0.38;
  let p = null;
  for (let attempt = 0; attempt < 50; attempt++) {
    const y = y0 + rand() * Math.max(0.10, y1 - y0);
    p = new THREE.Vector3((rand() - 0.5) * 2 * bx * 0.92, Math.min(y, y1), (rand() - 0.5) * 2 * bz * 0.92);
    if (spawnTaken.every((q) => q.distanceToSquared(p) > 0.16)) break;
  }
  spawnTaken.push(p.clone());
  return p;
}

function makeModelFish(variant, kind, i, g) {
  let source = MODELS[variant.id];
  if (!source) {
    const any = MOLLY_CATALOG.find((v) => MODELS[v.id]);
    if (!any) return null;
    source = MODELS[any.id];
  }
  const m = source.clone(true);
  const box = new THREE.Box3().setFromObject(m);
  const size = new THREE.Vector3(); box.getSize(size);
  const center = new THREE.Vector3(); box.getCenter(center);
  // Adult molly length 7–9 cm (0.70–0.90 scene units).
  const length = MOLLY_SIZE_MIN + rand() * (MOLLY_SIZE_MAX - MOLLY_SIZE_MIN);
  const s = length / (Math.max(size.x, size.y, size.z) || 1);
  m.scale.setScalar(s);
  m.position.sub(center.multiplyScalar(s));
  g.add(m);
  const shaders = [];
  // The vertex shader runs in geometry-local space; the model's local length
  // is ~1 along Z (glTF head +Z). Use that local length for the spine wave.
  const localLen = Math.max(size.z, 0.001);
  m.traverse((o) => {
    if (o.isMesh) {
      o.material = o.material.clone();
      o.castShadow = true;
      o.material.onBeforeCompile = (sh) => {
        sh.uniforms.uSwimPh = { value: i * 1.7 };
        sh.uniforms.uSwimAmp = { value: 0.5 };
        sh.uniforms.uLen = { value: localLen };
        sh.vertexShader = 'uniform float uSwimPh;\nuniform float uSwimAmp;\nuniform float uLen;\nattribute vec4 _fin;\n' +
          sh.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>
            float along = clamp(transformed.z / uLen, -0.55, 0.55);
            float bodyW = (1.0 - smoothstep(-0.35, 0.42, along)) * 0.60;
            float tailW = smoothstep(0.06, 0.50, -along) * 0.75;
            float swimW = bodyW + tailW;
            // body wave travels head -> tail (tail lags the head)
            float ph = uSwimPh + along * 5.2;
            transformed.x += sin(ph) * 0.070 * uSwimAmp * swimW;
            transformed.y += cos(ph * 0.8 + 0.4) * 0.012 * uSwimAmp * swimW;
            transformed.x += sin(ph * 0.5 + 0.8) * 0.016 * uSwimAmp * smoothstep(-0.05, 0.45, -along);
            // baked fin regions: x=tail, y=dorsal, z=anal/pelvic, w=reserved
            float ft = _fin.x;
            float fd = _fin.y;
            float fa = _fin.z;
            // caudal fin: swings around a vertical hinge at the peduncle;
            // the tips lag and ripple (adds visible foreshortening from the side)
            float tailLag = uSwimPh - 2.0 - ft * 1.7;
            float tailAng = clamp(sin(tailLag) * 0.90 * uSwimAmp * ft, -0.85, 0.85);
            float tRoot = -0.24;
            float dz = transformed.z - tRoot;
            float ox = transformed.x;
            float ct = cos(tailAng);
            float st = sin(tailAng);
            transformed.x = ox * ct + dz * st;
            transformed.z = tRoot + dz * ct - ox * st;
            transformed.y += sin(tailLag - 0.5 + ft * 0.9) * 0.018 * uSwimAmp * ft;
            // dorsal sail: stays flared, lags and quivers across its span
            float dph = uSwimPh + 0.5 - fd * 2.2;
            transformed.x += sin(dph) * 0.050 * uSwimAmp * fd;
            transformed.y += cos(dph) * 0.028 * uSwimAmp * fd;
            transformed.z += sin(dph * 0.5 + 0.7) * 0.024 * uSwimAmp * fd;
            transformed.x += sin(uSwimPh * 2.0 - fd * 3.0) * 0.012 * uSwimAmp * fd;
            // anal and pelvic fins follow more softly
            float aph = uSwimPh + 1.0 - fa * 2.0;
            transformed.x += sin(aph) * 0.048 * uSwimAmp * fa;
            transformed.y += cos(aph) * 0.022 * uSwimAmp * fa;
            transformed.z += sin(aph * 0.5 + 0.3) * 0.020 * uSwimAmp * fa;`);
        shaders.push(sh);
      };
      o.material.needsUpdate = true;
    }
  });
  // Gentle molly cruise (scene units/s) and smooth steering state.
  const cruise = 0.40 * (0.90 + rand() * 0.20);
  const heading = new THREE.Vector3(rand() - 0.5, (rand() - 0.5) * 0.12, rand() - 0.5).normalize();
  const speed = cruise * 0.8;
  return {
    g, tail: null, stripe: null, shaders, model: true, kind, variant: variant.id, length,
    cruise, turnRate: 1.55 + rand() * 0.55, heading, speed,
    vel: heading.clone().multiplyScalar(speed),
    phase: i * 1.7 + rand(), bank: 0, throttle: 0.4, swimAmp: 1.45,
    swimPhase: rand() * Math.PI * 2, soloT: rand() * 5, solo: false
  };
}

function makeFish(kind, i) {
  const variant = MOLLY_CATALOG[i % MOLLY_CATALOG.length];
  const g = new THREE.Group();
  g.position.copy(fishSpawn());
  const obj = makeModelFish(variant, kind, i, g);
  if (!obj) return null;
  tankRoot.add(g);
  return obj;
}

function resetBubble(i, randomY) {
  const bottom = fishFloorY + 0.06;
  const top = TANK.h / 2 - 0.08;
  bubPos[i * 3] = -TANK.w / 2 + 0.30 + rand() * 0.15;
  bubPos[i * 3 + 1] = randomY ? bottom + rand() * Math.max(0.1, top - bottom) : bottom + rand() * 0.2;
  bubPos[i * 3 + 2] = TANK.d * 0.30 + (rand() - 0.5) * 0.2;
}

// ---------- build / bind per-tank runtime ----------
function buildRuntime(record) {
  const p = TANK_PRESETS[record.presetId] || TANK_PRESETS.standard40;
  const t = { w: p.dims.w, h: p.dims.h, d: p.dims.d };
  const { water } = tankVolumes(p);
  const sx = t.w / REF_TANK.w, sy = t.h / REF_TANK.h, sz = t.d / REF_TANK.d;

  const root = new THREE.Group();
  root.name = 'tank-' + record.id;
  scene.add(root);

  // --- glass box, edges, rim (centred on the origin) ---
  const glassMat = new THREE.MeshPhysicalMaterial({
    color: 0xbfeaff, transparent: true, opacity: 0.07, roughness: 0.05,
    metalness: 0, side: THREE.DoubleSide, depthWrite: false
  });
  const glassGeo = new THREE.BoxGeometry(t.w, t.h, t.d);
  root.add(new THREE.Mesh(glassGeo, glassMat));
  const edges = new THREE.LineSegments(
    new THREE.EdgesGeometry(glassGeo),
    new THREE.LineBasicMaterial({ color: 0x9fdcff, transparent: true, opacity: 0.5 })
  );
  root.add(edges);
  const rim = new THREE.Mesh(
    new THREE.BoxGeometry(t.w + 0.15, 0.10, t.d + 0.15),
    new THREE.MeshStandardMaterial({ color: 0x0a0a0a, roughness: 0.6 })
  );
  rim.position.y = t.h / 2 + 0.05;
  root.add(rim);

  // --- substrate + aquascape + equipment (design space is REF_TANK scaled) ---
  const sub = createSubstrate(root, t);
  const ff = sub.topY + 0.20;
  // Globals needed by fish/bubble constructors during this build.
  TANK = t; tankRoot = root; fishFloorY = ff;
  const heightAtDesign = (xd, zd) => sub.heightAt(xd * sx, zd * sz) / sy;
  const groundDesign = sub.baseY / sy;
  const surfaceDesign = (t.h / 2 - 0.22) / sy;
  const aq = createAquascape(root, REF_TANK, {
    seed: record.layoutSeed || 7,
    groundY: groundDesign,
    heightAt: heightAtDesign,
    surfaceY: surfaceDesign
  });
  aq.root.scale.set(sx, sy, sz);

  const eqWrap = new THREE.Group();
  eqWrap.name = 'equipment-wrap';
  eqWrap.scale.set(sx, sy, sz);
  root.add(eqWrap);
  const eq = createEquipment(eqWrap, REF_TANK, { heightAt: heightAtDesign });
  eq.setFilter(record.sim.filterType);
  eq.setCo2System(record.sim.co2System);
  eq.setCo2Active(record.sim.co2On && record.sim.co2System !== 'none');

  const lg = createLighting(root, t, { model: record.sim.lightModel, on: record.sim.light, dim: record.sim.lightDim });

  // --- fish roster ---
  const fishList = [];
  spawnTaken = [];
  let idx = 0;
  for (const kind of FISH_ORDER) {
    const n = Math.max(0, Math.round(Number(record.fish?.[kind]) || 0));
    for (let i = 0; i < n; i++) {
      const f = makeFish(kind, idx++);
      if (f) fishList.push(f);
    }
  }
  if (fishList.length) {
    const cm = fishList.map((f) => f.length * 10);
    console.log(`[tanksim] molly roster: ${fishList.length} fish, ${Math.min(...cm).toFixed(1)}-${Math.max(...cm).toFixed(1)} cm, ${new Set(fishList.map((f) => f.variant)).size} variants`);
  }

  // --- caustics plane ---
  const cm = new THREE.ShaderMaterial({
    transparent: true, depthWrite: false, blending: THREE.AdditiveBlending,
    uniforms: { uTime: { value: 0 }, uOn: { value: 1 } },
    vertexShader: 'varying vec2 vUv; void main(){ vUv=uv; gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.0); }',
    fragmentShader: [
      'varying vec2 vUv; uniform float uTime; uniform float uOn;',
      'void main(){',
      '  vec2 p = vUv * 8.0;',
      '  float a = sin(p.x + uTime*0.9) + sin(p.y*1.3 - uTime*1.1) + sin((p.x+p.y)*0.7 + uTime*0.6);',
      '  float v = pow(abs(sin(a*1.2)), 6.0);',
      '  gl_FragColor = vec4(vec3(0.45,0.85,1.0) * v * 0.55 * uOn, v * 0.5 * uOn);',
      '}'
    ].join('\n')
  });
  const causticMesh = new THREE.Mesh(new THREE.PlaneGeometry(t.w - 0.2, t.d - 0.2), cm);
  causticMesh.rotation.x = -Math.PI / 2;
  causticMesh.position.y = sub.topY + 0.012;
  root.add(causticMesh);

  // --- god-ray cones ---
  const rayList = [];
  for (let i = -1; i <= 1; i++) {
    const cone = new THREE.Mesh(
      new THREE.ConeGeometry(Math.min(0.8, t.w * 0.13), t.h * 1.05, 20, 1, true),
      new THREE.MeshBasicMaterial({ color: 0x9fe8ff, transparent: true, opacity: 0.06, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide })
    );
    cone.position.set(i * t.w * 0.23, t.h * 0.02, -t.d * 0.04);
    root.add(cone);
    rayList.push(cone);
  }

  // --- decorative aerator bubbles ---
  const nb = 90;
  const bg = new THREE.BufferGeometry();
  const bp = new Float32Array(nb * 3);
  NB = nb; bubGeo = bg; bubPos = bp;
  for (let i = 0; i < nb; i++) resetBubble(i, true);
  bg.setAttribute('position', new THREE.BufferAttribute(bp, 3));
  root.add(new THREE.Points(bg, new THREE.PointsMaterial({ color: 0xbfefff, size: 0.035, transparent: true, opacity: 0.8 })));

  // --- suspended dust ---
  const nd = 200;
  const dg = new THREE.BufferGeometry();
  const dp = new Float32Array(nd * 3);
  for (let i = 0; i < nd; i++) {
    dp[i * 3] = (rand() - 0.5) * t.w;
    dp[i * 3 + 1] = (rand() - 0.5) * t.h;
    dp[i * 3 + 2] = (rand() - 0.5) * t.d;
  }
  dg.setAttribute('position', new THREE.BufferAttribute(dp, 3));
  root.add(new THREE.Points(dg, new THREE.PointsMaterial({ color: 0x9fdcff, size: 0.015, transparent: true, opacity: 0.45 })));

  root.visible = false;
  return {
    record, preset: p, TANK: t, root, substrate: sub, aquascape: aq, equipment: eq, lighting: lg,
    fishes: fishList, food: [], rays: rayList, causticsMat: cm, fishFloorY: ff,
    plantFactors: {}, bubGeo: bg, bubPos: bp, NB: nb, waterL: water
  };
}

function ensureRuntime(record) {
  let rt = runtimeCache.get(record.id);
  if (!rt) {
    rt = buildRuntime(record);
    runtimeCache.set(record.id, rt);
  }
  return rt;
}

function computeFit(t) {
  const aspect = innerWidth / innerHeight;
  const vFov = THREE.MathUtils.degToRad(camera.fov);
  const hFov = 2 * Math.atan(Math.tan(vFov / 2) * aspect);
  const fov = Math.min(vFov, hFov);
  const radius = Math.hypot(t.w * 0.56, t.h * 0.5 + 1.0, t.d * 0.56);
  return (radius / Math.sin(fov / 2)) * 0.82;
}

function bindRuntime(rt) {
  active = rt;
  activeRecord = rt.record;
  TANK = rt.TANK;
  preset = rt.preset;
  waterLiters = rt.waterL;
  tankRoot = rt.root;
  substrate = rt.substrate;
  aquascape = rt.aquascape;
  equipment = rt.equipment;
  lighting = rt.lighting;
  sim = rt.record.sim;
  plantHealth = rt.record.plantHealth;
  plantFactors = rt.plantFactors;
  fishes = rt.fishes;
  food = rt.food;
  rays = rt.rays;
  causticsMat = rt.causticsMat;
  fishFloorY = rt.fishFloorY;
  bubGeo = rt.bubGeo;
  bubPos = rt.bubPos;
  NB = rt.NB;
  for (const other of runtimeCache.values()) other.root.visible = (other === rt);
  rt.root.visible = true;

  // close companion popovers before refreshing state
  careOpen = false;
  const cp = $('care-panel');
  if (cp) cp.hidden = true;
  const rp = $('row-plants');
  if (rp) rp.setAttribute('aria-expanded', 'false');

  fitDist = computeFit(TANK);
  minDist = fitDist * 0.28;
  maxDist = fitDist * 1.65;
  dist = initialDistOverride != null ? clamp(initialDistOverride, minDist, maxDist) : fitDist;
  initialDistOverride = null;

  topLight.position.set(TANK.w * 0.35, TANK.h / 2 + 4.5, TANK.d * 0.35);
  glowLight.position.set(0, TANK.h / 2 + 0.7, 0);
  backLight.position.set(0, TANK.h * 0.2, -5);

  applyLighting();
  tickSim(false);
  syncTankUI();
}

// ---------- lighting ----------
function applyLighting() {
  if (!sim || !lighting || !TANK) return;
  const L = LIGHTS[sim.lightModel] || LIGHTS.fullSpectrum;
  const bri = sim.light ? clamp(sim.lightDim / 100, 0, 1) : 0;
  const modelBoost = clamp(0.82 + 0.18 * L.factor, 0.85, 1.12);
  const p = bri * modelBoost;
  lighting.setModel(sim.lightModel);
  lighting.setPower(sim.light, sim.lightDim);
  topLight.color.setHex(L.tint);
  topLight.intensity = sim.light ? 0.3 + 2.0 * p : 0.18;
  glowLight.color.setHex(L.tint);
  glowLight.intensity = sim.light ? 2 + 12 * p : 1.6;
  causticsMat.uniforms.uOn.value = sim.light ? 0.08 + 0.92 * bri : 0.05;
  for (const r of rays) r.visible = sim.light && bri > 0.02;
}

// ---------- feeding / dosing ----------
function feed() {
  if (!sim) return;
  const ws = clamp(36 / (waterLiters || 36), 0.45, 2.2);
  sim.nh3 += 0.03 * ws;
  sim.no3 += 0.3 * ws;
  sim.foodClock = 1;
  msg.textContent = `Fed! Watch NH3 — ${waterLiters} L of water means a bigger or smaller spike.`;
  const y = TANK.h / 2 - 0.28;
  for (let i = 0; i < 10; i++) {
    const m = new THREE.Mesh(new THREE.SphereGeometry(0.022, 6, 6), new THREE.MeshBasicMaterial({ color: 0xd88a4a }));
    m.position.set((rand() - 0.5) * Math.max(0.6, TANK.w * 0.35), y, (rand() - 0.5) * Math.max(0.4, TANK.d * 0.35));
    tankRoot.add(m);
    food.push({ mesh: m, vel: 0.25 + rand() * 0.2 });
  }
  persist(true);
}
function doseLiquidFertilizer() {
  if (!sim) return;
  sim.fert = Math.min(1, sim.fert + 0.45);
  sim.no3 += 1.0;
  msg.textContent = 'Liquid fertilizer dosed — water-column nutrients up.';
  persist(true);
}
function addRootTabs() {
  if (!sim) return;
  sim.rootTabs = Math.min(1, sim.rootTabs + 0.5);
  sim.no3 += 0.4;
  msg.textContent = 'Root tabs pushed under the root feeders — root nutrient reserve up.';
  persist(true);
}

// ---------- plant health / care ----------
function updatePlants(step = true) {
  if (!sim) return 0;
  const metrics = lightingMetrics(sim.lightModel, TANK, sim.lightDim);
  const lightAvail = sim.light ? Math.min(1.25, metrics.intensity) : 0.2;
  const co2Avail = Math.min(1, Math.max(0, 0.35 + 0.65 * ((sim.co2 - 3) / 25)));
  const no3Score = Math.min(1, Math.max(0, (sim.no3 - 1) / 18));
  const waterNut = Math.min(1, Math.max(0, 0.20 + 0.45 * sim.fert + 0.25 * no3Score));
  const rootBase = { natural: 0.14, white: 0.10, black: 0.12, soil: 0.42, gravel: 0.18 }[sim.substrate] ?? 0.12;
  const rootNut = Math.min(1, Math.max(0, rootBase + 0.55 * sim.rootTabs + 0.20 * no3Score));
  let sum = 0;
  for (const kind of PLANT_ORDER) {
    const care = PLANT_CARE[kind];
    const nutAvail = care.feed === 'root' ? rootNut : waterNut;
    const fl = Math.min(1, lightAvail / care.light);
    const fc = Math.min(1, co2Avail / care.co2);
    const fn = Math.min(1, nutAvail / care.nutrients);
    const target = 0.4 * fl + 0.3 * fc + 0.3 * fn;
    if (step) {
      const next = plantHealth[kind] + (target - plantHealth[kind]) * 0.04;
      plantHealth[kind] = Math.max(0, Math.min(1, next));
    }
    plantFactors[kind] = { light: fl, co2: fc, nutrients: fn, feed: care.feed };
    setPlantCondition(kind, plantHealth[kind]);
    sum += plantHealth[kind];
  }
  const avg = sum / PLANT_ORDER.length;
  const worst = Math.min(...PLANT_ORDER.map((k) => plantHealth[k]));
  const weak = PLANT_ORDER.filter((k) => plantHealth[k] < 0.75);
  const el = $('v-plants');
  let label = 'growing', color = '#d9f4ff';
  if (worst < 0.45) { label = 'melting (' + weak.length + ')'; color = '#ff7b7b'; }
  else if (weak.length) { label = 'needs care (' + weak.length + ')'; color = '#ffd07a'; }
  else if (avg > 0.88 && worst > 0.82) { label = 'thriving'; color = '#b6ff9e'; }
  else if (avg > 0.65) { label = 'growing'; color = '#d9f4ff'; }
  else { label = 'stressed'; color = '#ffb27a'; }
  if (el) {
    el.textContent = label;
    el.style.color = color;
    el.title = PLANT_ORDER.map((k) => `${PLANT_CARE[k].label}: ${Math.round(plantHealth[k] * 100)}%`).join('\n');
  }
  if (careOpen) renderCarePanel();
  return avg;
}

function tickSim(step = true) {
  if (!sim) return;
  if (step) {
    const filterSpec = FILTERS[sim.filterType] || FILTERS.hob;
    if (sim.filter) {
      sim.nh3 *= 1 - 0.20 * filterSpec.bio;
      sim.no2 *= 1 - 0.16 * filterSpec.bio;
      sim.no3 += 0.03 + 0.03 * filterSpec.bio;
    } else { sim.nh3 += 0.02; }
    if (sim.nh3 > 0.05) { sim.no2 += sim.nh3 * 0.06; sim.nh3 *= 0.97; }
    if (sim.no2 > 0.05) { sim.no3 += sim.no2 * 0.08; sim.no2 *= 0.97; }
    const system = CO2_SYSTEMS[sim.co2System] || CO2_SYSTEMS.none;
    const co2Target = sim.co2On && system.target ? system.target : 3;
    sim.co2 += (co2Target - sim.co2) * 0.025;
    const phTarget = (sim.light ? 7.0 : 6.85) - (sim.co2On ? 0.55 : 0);
    sim.ph += (phTarget - sim.ph) * 0.04;
    const o2Target = (sim.air ? 7.8 : 5.6) - (sim.co2On ? 0.35 : 0);
    sim.o2 += (o2Target - sim.o2) * 0.15 + (sim.light ? 0.03 : -0.05);
    sim.o2 = Math.max(4.5, Math.min(8.6, sim.o2));
    sim.temp += (25.2 - sim.temp) * 0.05;
    sim.no3 = Math.max(0, sim.no3 - (sim.light ? 0.06 : 0.01));
    sim.fert = Math.max(0, sim.fert - 0.0025);
    sim.rootTabs = Math.max(0, sim.rootTabs - 0.0006);
    sim.foodClock = Math.max(0, sim.foodClock - 0.2);
  }

  $('v-temp').textContent = sim.temp.toFixed(1) + '°C';
  $('v-ph').textContent = sim.ph.toFixed(2);
  $('v-o2').textContent = sim.o2.toFixed(1) + ' mg/L';
  const co2El = $('v-co2');
  if (co2El) { co2El.textContent = sim.co2.toFixed(1) + ' ppm'; co2El.style.color = sim.co2 > 32 ? '#ff9b6b' : '#d9f4ff'; }
  const nh3 = $('v-nh3');
  nh3.textContent = sim.nh3.toFixed(2) + ' ppm';
  nh3.style.color = sim.nh3 > 0.15 ? '#ff7b7b' : '#d9f4ff';
  $('v-no2').textContent = sim.no2.toFixed(2) + ' ppm';
  $('v-no3').textContent = sim.no3.toFixed(1) + ' ppm';
  updatePlants(step);
  if (equipment) equipment.setCo2Active(sim.co2On && sim.co2System !== 'none');
  const st = $('v-fish');
  if (sim.o2 < 6) { st.textContent = 'gasping at surface! (turn aerator ON)'; st.style.color = '#ff9b6b'; }
  else if (sim.nh3 > 0.15) { st.textContent = 'stressed — darting'; st.style.color = '#ff7b7b'; }
  else if (sim.foodClock > 0) { st.textContent = 'feeding frenzy'; st.style.color = '#b6ff9e'; }
  else { st.textContent = 'schooling'; st.style.color = '#d9f4ff'; }
  if (step) persist(false);
}

// ---------- tank setup UI sync ----------
function fillOptions(id, defs, current) {
  const sel = $(id);
  if (!sel) return;
  sel.innerHTML = '';
  for (const [key, def] of Object.entries(defs)) {
    const opt = document.createElement('option');
    opt.value = key;
    opt.textContent = def.label || key;
    if (key === current) opt.selected = true;
    sel.appendChild(opt);
  }
  if (current && defs[current]) sel.value = current;
}

function updatePowerButtons() {
  if (!sim) return;
  const bl = $('b-light'), bf = $('b-filter'), ba = $('b-air'), bc = $('b-co2');
  if (bl) { bl.textContent = 'Light: ' + (sim.light ? 'ON' : 'OFF'); bl.classList.toggle('on', sim.light); }
  if (bf) { bf.textContent = 'Filter: ' + (sim.filter ? 'ON' : 'OFF'); bf.classList.toggle('on', sim.filter); }
  if (ba) { ba.textContent = 'Aerator: ' + (sim.air ? 'ON' : 'OFF'); ba.classList.toggle('on', sim.air); }
  if (bc) {
    bc.textContent = 'CO₂: ' + (sim.co2On ? 'ON' : 'OFF');
    bc.classList.toggle('on', sim.co2On);
    bc.disabled = sim.co2System === 'none';
  }
}

function updateEquipInfo() {
  const info = $('equip-info');
  if (!info || !sim || !TANK) return;
  const f = FILTERS[sim.filterType] || FILTERS.hob;
  const c = CO2_SYSTEMS[sim.co2System] || CO2_SYSTEMS.none;
  const l = LIGHTS[sim.lightModel] || LIGHTS.fullSpectrum;
  const dims = `${Math.round(TANK.w * 10)}×${Math.round(TANK.d * 10)}×${Math.round(TANK.h * 10)} cm`;
  info.textContent =
    `${dims} · ${waterLiters} L water\n` +
    `Light: ${l.label} · ${l.powerW} W · ${sim.light ? sim.lightDim + '%' : 'OFF'}\n` +
    `Filter: ${f.label} · ${f.flow} L/h · bio ${Math.round(f.bio * 100)}%\n` +
    `CO₂: ${c.label}${c.target ? ' → ' + c.target + ' ppm' : ''}`;
}

function refreshTankSelect() {
  const sel = $('sel-tank');
  if (!sel || !library) return;
  sel.innerHTML = '';
  for (const t of library.tanks) {
    const opt = document.createElement('option');
    opt.value = t.id;
    opt.textContent = t.name;
    sel.appendChild(opt);
  }
  sel.value = library.activeTankId;
}

function syncTankUI() {
  if (!sim || !activeRecord) return;
  const title = $('tank-title');
  if (title) title.textContent = activeRecord.name;
  document.title = activeRecord.name + ' — TankSim';
  refreshTankSelect();
  fillOptions('sel-substrate', SUBSTRATES, sim.substrate);
  fillOptions('sel-filter', FILTERS, sim.filterType);
  fillOptions('sel-co2system', CO2_SYSTEMS, sim.co2System);
  fillOptions('sel-light', LIGHTS, sim.lightModel);
  if ($('rng-dim')) {
    $('rng-dim').value = String(sim.lightDim);
    $('v-dim').textContent = sim.lightDim + '%';
  }
  updatePowerButtons();
  updateEquipInfo();
  if (careOpen) renderCarePanel();
}

// ---------- plant care popover ----------
function renderCarePanel() {
  const body = $('care-body');
  if (!body || !sim) return;
  const weak = PLANT_ORDER.filter((k) => plantHealth[k] < 0.75)
    .sort((a, b) => plantHealth[a] - plantHealth[b]);
  if (!weak.length) {
    body.innerHTML = '<p class="care-ok">All 10 plant species are happy. Keep light, CO₂ and nutrients steady.</p>';
  } else {
    body.innerHTML = weak.map((k) => {
      const care = PLANT_CARE[k], f = plantFactors[k];
      const reasons = [], fixes = [];
      if (f && f.light < 0.85) {
        reasons.push('low light');
        if (!sim.light) fixes.push('turn Light ON');
        else if (sim.lightDim < 100) fixes.push('raise the light dimmer');
        else fixes.push('upgrade the light or choose a stronger model');
      }
      if (f && f.co2 < 0.85) {
        reasons.push('low CO₂');
        if (sim.co2System === 'none') fixes.push('install a CO₂ system in Tank setup');
        else if (!sim.co2On) fixes.push('turn CO₂ ON');
        else if (sim.co2System === 'diy') fixes.push('upgrade DIY CO₂ to pressurised');
        else fixes.push('wait for CO₂ to build up');
      }
      if (f && f.nutrients < 0.85) {
        if (f.feed === 'root') { reasons.push('low root nutrients'); fixes.push('push in root tabs'); }
        else { reasons.push('low water-column nutrients'); fixes.push('dose liquid fertilizer'); }
      }
      if (!reasons.length) reasons.push('recovering');
      if (!fixes.length) fixes.push('keep conditions steady');
      return `<div class="care-item"><div class="care-item-head"><b>${care.label}</b><span>${Math.round(plantHealth[k] * 100)}%</span></div><div class="care-reason">${reasons.join(' · ')}</div><div class="care-fix">→ ${fixes.join(' · ')}</div></div>`;
    }).join('');
  }
  const fert = $('care-fert'), root = $('care-root'), co2 = $('care-co2'), light = $('care-light');
  if (fert) fert.textContent = 'Liquid fertilizer (' + Math.round(sim.fert * 100) + '%)';
  if (root) root.textContent = 'Root tabs (' + Math.round(sim.rootTabs * 100) + '%)';
  if (co2) {
    if (sim.co2System === 'none') { co2.textContent = 'CO₂: no system'; co2.disabled = true; co2.classList.remove('on'); }
    else if (sim.co2On) { co2.textContent = 'CO₂ ON'; co2.disabled = true; co2.classList.add('on'); }
    else { co2.textContent = 'Turn CO₂ ON'; co2.disabled = false; co2.classList.remove('on'); }
  }
  if (light) {
    if (!sim.light) { light.textContent = 'Turn Light ON'; light.disabled = false; light.classList.remove('on'); }
    else if (sim.lightDim < 100) { light.textContent = 'Light 100%'; light.disabled = false; light.classList.add('on'); }
    else { light.textContent = 'Light MAX'; light.disabled = true; light.classList.add('on'); }
  }
}
function positionCarePanel() {
  const panel = $('care-panel');
  const stats = document.querySelector('#hud .panel');
  if (!panel || !stats) return;
  const rect = stats.getBoundingClientRect();
  const top = Math.min(Math.max(rect.bottom + 10, 18), innerHeight - 120);
  panel.style.top = top + 'px';
  panel.style.maxHeight = Math.max(120, innerHeight - top - 18) + 'px';
}
function setCarePanel(open) {
  careOpen = open;
  const panel = $('care-panel');
  if (panel) {
    panel.hidden = !open;
    if (open) positionCarePanel();
  }
  const row = $('row-plants');
  if (row) row.setAttribute('aria-expanded', open ? 'true' : 'false');
  if (open) { wake(); renderCarePanel(); }
}

// ---------- switching / library ----------
function switchActiveTank(id) {
  if (!library) return;
  const record = library.tanks.find((t) => t.id === id);
  if (!record) return;
  if (activeRecord && activeRecord.id === id) { closeLibrary(); return; }
  persist(true);
  if (careOpen) setCarePanel(false);
  const rt = ensureRuntime(record);
  library.activeTankId = id;
  bindRuntime(rt);
  refreshTankSelect();
  persist(true);
  closeLibrary();
}

function escapeHtml(s) {
  return String(s).replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
}
function showLibMsg(text) {
  const el = $('lib-msg');
  if (el) el.textContent = text || '';
}

function renderLibrary() {
  const list = $('tank-list');
  if (!list || !library) return;
  list.innerHTML = '';
  for (const tank of library.tanks) {
    const p = TANK_PRESETS[tank.presetId] || TANK_PRESETS.standard40;
    const v = tankVolumes(p);
    const isActive = tank.id === library.activeTankId;
    const card = document.createElement('div');
    card.className = 'tank-card' + (isActive ? ' active' : '');
    card.dataset.id = tank.id;
    const scale = Math.min(84 / p.dims.w, 54 / p.dims.h);
    const bw = Math.max(18, Math.round(p.dims.w * scale));
    const bh = Math.max(18, Math.round(p.dims.h * scale));
    const light = LIGHTS[tank.sim.lightModel] || LIGHTS.fullSpectrum;
    const count = fishCount(tank);
    card.innerHTML = `
      <div class="tank-thumb"><div class="tank-thumb-box" style="width:${bw}px;height:${bh}px"></div></div>
      <div class="tank-card-main">
        <input class="tank-name-input" maxlength="44" aria-label="Tank name" />
        <div class="tank-meta">${escapeHtml(p.label)} · ${Math.round(p.dims.w * 10)}×${Math.round(p.dims.d * 10)}×${Math.round(p.dims.h * 10)} cm · ${v.water} L water</div>
        <div class="tank-meta">${count} fish · ${escapeHtml(light.label)} · ${tank.sim.light ? tank.sim.lightDim + '%' : 'light OFF'}</div>
        <div class="tank-actions">
          <button type="button" data-act="view" ${isActive ? 'disabled' : ''}>${isActive ? 'Viewing' : 'View'}</button>
          <button type="button" data-act="duplicate">Duplicate</button>
          <button type="button" data-act="delete">Delete</button>
        </div>
      </div>`;
    const nameInput = card.querySelector('.tank-name-input');
    nameInput.value = tank.name;
    nameInput.addEventListener('change', () => {
      const val = nameInput.value.trim();
      if (!val) { nameInput.value = tank.name; return; }
      tank.name = val.slice(0, 44);
      tank.updatedAt = Date.now();
      persist(true);
      refreshTankSelect();
      if (activeRecord && activeRecord.id === tank.id) $('tank-title').textContent = tank.name;
      showLibMsg('Tank renamed.');
    });
    card.querySelector('[data-act="view"]').addEventListener('click', () => {
      if (!isActive) switchActiveTank(tank.id);
    });
    card.querySelector('[data-act="duplicate"]').addEventListener('click', () => {
      const copy = cloneTankRecord(tank);
      library.tanks.push(copy);
      persist(true);
      refreshTankSelect();
      renderLibrary();
      showLibMsg(`Duplicated as "${copy.name}".`);
    });
    const delBtn = card.querySelector('[data-act="delete"]');
    delBtn.addEventListener('click', () => {
      if (card.dataset.armed !== '1') {
        card.dataset.armed = '1';
        delBtn.textContent = 'Confirm delete?';
        setTimeout(() => {
          if (card.isConnected && card.dataset.armed === '1') { card.dataset.armed = ''; delBtn.textContent = 'Delete'; }
        }, 2600);
        return;
      }
      deleteTank(tank.id);
    });
    list.appendChild(card);
  }
}

function deleteTank(id) {
  if (!library) return;
  if (library.tanks.length <= 1) { showLibMsg('Keep at least one tank — create another first.'); return; }
  const index = library.tanks.findIndex((t) => t.id === id);
  if (index < 0) return;
  const wasActive = activeRecord && activeRecord.id === id;
  const removed = library.tanks[index];
  library.tanks.splice(index, 1);
  const rt = runtimeCache.get(id);
  if (rt) { scene.remove(rt.root); runtimeCache.delete(id); }
  if (wasActive) {
    const next = library.tanks[Math.max(0, index - 1)] || library.tanks[0];
    library.activeTankId = next.id;
    const nextRt = ensureRuntime(next);
    bindRuntime(nextRt);
    persist(true);
  } else {
    library.activeTankId = library.activeTankId || library.tanks[0].id;
    persist(true);
  }
  refreshTankSelect();
  renderLibrary();
  showLibMsg(`Deleted "${removed.name}".`);
}

function openLibrary() {
  if (!library) return;
  if (careOpen) setCarePanel(false);
  resetRestorePreview();
  setBackupStatus('');
  libraryOpen = true;
  const overlay = $('library');
  if (overlay) {
    overlay.hidden = false;
    const card = overlay.querySelector('.library-card');
    if (card) card.scrollTop = 0;
  }
  const form = $('new-tank-form');
  if (form) form.hidden = true;
  showLibMsg('');
  renderLibrary();
  wake();
}

function closeLibrary() {
  libraryOpen = false;
  const overlay = $('library');
  if (overlay) overlay.hidden = true;
  const form = $('new-tank-form');
  if (form) form.hidden = true;
  showLibMsg('');
  wake();
}

function suggestTankName(p) {
  const names = new Set(library.tanks.map((t) => t.name.toLowerCase()));
  if (!names.has(p.label.toLowerCase())) return p.label;
  for (let n = 2; n < 999; n++) {
    const candidate = `${p.label} ${n}`;
    if (!names.has(candidate.toLowerCase())) return candidate;
  }
  return `${p.label} ${library.tanks.length + 1}`;
}

function applyPresetToNewForm(presetId, updateName) {
  const p = TANK_PRESETS[presetId] || TANK_PRESETS.standard40;
  if ($('new-light')) $('new-light').value = p.lightModel;
  if ($('new-substrate')) $('new-substrate').value = p.substrate;
  if ($('new-filter')) $('new-filter').value = p.filterType;
  if ($('new-co2')) $('new-co2').value = p.co2System;
  if (updateName) $('new-name').value = suggestTankName(p);
}

function openNewTankForm() {
  if (!library) return;
  const form = $('new-tank-form');
  if (!form) return;
  fillOptions('new-preset', TANK_PRESETS, activeRecord ? activeRecord.presetId : 'standard40');
  fillOptions('new-light', LIGHTS, activeRecord ? activeRecord.sim.lightModel : 'fullSpectrum');
  fillOptions('new-substrate', SUBSTRATES, activeRecord ? activeRecord.sim.substrate : 'natural');
  fillOptions('new-filter', FILTERS, activeRecord ? activeRecord.sim.filterType : 'hob');
  fillOptions('new-co2', CO2_SYSTEMS, activeRecord ? activeRecord.sim.co2System : 'pressurized');
  const pid = activeRecord && TANK_PRESETS[activeRecord.presetId] ? activeRecord.presetId : 'standard40';
  $('new-preset').value = pid;
  newTankNameEdited = false;
  applyPresetToNewForm(pid, true);
  form.hidden = false;
  showLibMsg('');
  wake();
}

function cancelNewTankForm() {
  const form = $('new-tank-form');
  if (form) form.hidden = true;
  newTankNameEdited = false;
  showLibMsg('');
}

function createTankFromForm() {
  if (!library) return;
  const pid = $('new-preset').value;
  const p = TANK_PRESETS[pid] || TANK_PRESETS.standard40;
  const name = ($('new-name').value || '').trim().slice(0, 44) || suggestTankName(p);
  const record = createTankRecord(pid, {
    name,
    lightModel: $('new-light').value,
    substrate: $('new-substrate').value,
    filterType: $('new-filter').value,
    co2System: $('new-co2').value
  });
  sanitizeRecordAgainstCatalog(record);
  library.tanks.push(record);
  const form = $('new-tank-form');
  if (form) form.hidden = true;
  newTankNameEdited = false;
  switchActiveTank(record.id);
  showLibMsg(`Created "${record.name}".`);
}

// ---------- backup / restore ----------
function backupFilename() {
  const d = new Date();
  const p = (n) => String(n).padStart(2, '0');
  return `fishtanksim-backup-${d.getFullYear()}${p(d.getMonth() + 1)}${p(d.getDate())}-${p(d.getHours())}${p(d.getMinutes())}.json`;
}
function setBackupStatus(text, kind = '') {
  const el = $('backup-status');
  if (!el) return;
  el.textContent = text || '';
  el.className = 'backup-status' + (kind ? ' ' + kind : '');
}
function resetRestorePreview() {
  pendingRestore = null;
  const btn = $('b-restore-confirm');
  if (btn) btn.hidden = true;
}
function createBackupText() {
  if (activeRecord) persist(true);
  return JSON.stringify(makeBackup(library, APP_VERSION), null, 2);
}
function startBackup() {
  if (backupBusy || !library) return;
  let text;
  try { text = createBackupText(); } catch (e) { setBackupStatus('Could not create backup: ' + e.message, 'err'); return; }
  const filename = backupFilename();
  if (window.TankBackup && typeof window.TankBackup.exportBackup === 'function') {
    backupBusy = true;
    setBackupStatus('Choose where to save "' + filename + '" (Downloads recommended)…', '');
    try { window.TankBackup.exportBackup(filename, text); }
    catch (e) { backupBusy = false; setBackupStatus('Could not open the Android file picker: ' + e.message, 'err'); }
  } else {
    try {
      const blob = new Blob([text], { type: 'application/json' });
      const url = URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url; a.download = filename; a.style.display = 'none';
      document.body.appendChild(a); a.click(); a.remove();
      setTimeout(() => URL.revokeObjectURL(url), 3000);
      setBackupStatus('Backup downloaded: ' + filename + ' — ' + library.tanks.length + ' tank' + (library.tanks.length === 1 ? '' : 's') + '.', 'ok');
    } catch (e) { setBackupStatus('Could not download backup: ' + e.message, 'err'); }
  }
}
function startRestoreFromFile() {
  if (window.TankBackup && typeof window.TankBackup.importBackup === 'function') {
    setBackupStatus('Choose a FishTankSim backup file…', '');
    try { window.TankBackup.importBackup(); }
    catch (e) { setBackupStatus('Could not open the Android file picker: ' + e.message, 'err'); }
  } else {
    const inp = $('backup-file');
    if (inp) { inp.value = ''; inp.click(); }
  }
}
function previewRestoreFromText(text) {
  resetRestorePreview();
  let result;
  try { result = parseBackupText(text); }
  catch (e) { setBackupStatus(e.message, 'err'); return; }
  for (const rec of result.library.tanks) sanitizeRecordAgainstCatalog(rec);
  pendingRestore = result.library;
  const lib = result.library;
  const names = lib.tanks.map((t) => t.name);
  const label = names.slice(0, 4).join(', ') + (names.length > 4 ? ', …' : '');
  const when = result.exportedAt ? new Date(result.exportedAt).toLocaleString() : 'unknown date';
  const btn = $('b-restore-confirm');
  if (btn) {
    btn.hidden = false;
    btn.textContent = 'Replace my tanks with this backup (' + lib.tanks.length + ')';
  }
  const skipped = result.skippedTankCount ? ' (' + result.skippedTankCount + ' unrecognised record(s) skipped)' : '';
  setBackupStatus('Backup ready — ' + lib.tanks.length + ' tank' + (lib.tanks.length === 1 ? '' : 's') + ' from ' + when + ': ' + label + skipped + '. Restoring will replace the current ' + library.tanks.length + ' tank' + (library.tanks.length === 1 ? '' : 's') + '.', '');
}
function confirmRestore() {
  if (!pendingRestore) return;
  const restored = pendingRestore;
  pendingRestore = null;
  const btn = $('b-restore-confirm');
  if (btn) btn.hidden = true;
  for (const rt of runtimeCache.values()) scene.remove(rt.root);
  runtimeCache.clear();
  active = null;
  activeRecord = null;
  library = restored;
  if (!library.tanks.some((t) => t.id === library.activeTankId)) library.activeTankId = library.tanks[0].id;
  const form = $('new-tank-form');
  if (form) form.hidden = true;
  const rec = library.tanks.find((t) => t.id === library.activeTankId) || library.tanks[0];
  const rt = ensureRuntime(rec);
  bindRuntime(rt);
  refreshTankSelect();
  renderLibrary();
  persist(true);
  setBackupStatus('Restored ' + library.tanks.length + ' tank' + (library.tanks.length === 1 ? '' : 's') + ' — active: ' + rec.name + '. Keep this backup file safe for next time.', 'ok');
}
window.__tankBackupResult = function (action, status, payload, fromNative = true) {
  backupBusy = false;
  console.log('[tanksim] backup result:', action, status, typeof payload === 'string' ? payload.length + ' chars' : '');
  try {
    if (action === 'export') {
      if (status === 'ok') {
        if (!libraryOpen) openLibrary();
        setBackupStatus('Backup saved. Keep it somewhere safe (Downloads, Google Drive, SD card).', 'ok');
      } else if (status === 'cancel') setBackupStatus('Backup cancelled — no file was written.', '');
      else setBackupStatus('Backup failed: ' + (payload || 'unknown error'), 'err');
    } else if (action === 'import') {
      if (status === 'ok') {
        // The WebView can be suspended/recreated while the Android picker is open;
        // make sure the library overlay is visible before showing the restore preview.
        if (!libraryOpen) openLibrary();
        previewRestoreFromText(payload);
      } else if (status === 'cancel') setBackupStatus('Restore cancelled.', '');
      else setBackupStatus('Could not open backup: ' + (payload || 'unknown error'), 'err');
    }
  } finally {
    try {
      if (window.TankBackup && typeof window.TankBackup.ackBackupResult === 'function') {
        window.TankBackup.ackBackupResult();
      }
    } catch (e) { /* bridge was torn down with the page */ }
  }
};

// ---------- event wiring ----------
let screenModeInit = false;
function wake() { lastActive = performance.now(); if (screenMode) setScreen(false); }
function setScreen(on) {
  screenMode = on;
  document.body.classList.toggle('screen', on);
  const b = $('b-screen');
  if (b) b.textContent = on ? 'Exit screensaver' : 'Screensaver';
  if (on && libraryOpen) closeLibrary();
}

$('b-feed').onclick = (e) => { e.stopPropagation(); wake(); feed(); };
$('b-light').onclick = (e) => {
  if (!sim) return;
  wake();
  sim.light = !sim.light;
  applyLighting();
  updatePowerButtons();
  updateEquipInfo();
  tickSim(false);
  persist(true);
};
$('b-filter').onclick = (e) => {
  if (!sim) return;
  wake();
  sim.filter = !sim.filter;
  updatePowerButtons();
  if (!sim.filter) msg.textContent = 'Filter OFF — ammonia will climb. Turn it back on!';
  if (careOpen) renderCarePanel();
  persist(true);
};
$('b-air').onclick = (e) => {
  if (!sim) return;
  wake();
  sim.air = !sim.air;
  updatePowerButtons();
  persist(true);
};
$('b-screen').onclick = (e) => { e.stopPropagation(); setScreen(!screenMode); };
$('b-co2').onclick = (e) => {
  if (!sim) return;
  wake();
  if (sim.co2System === 'none') {
    msg.textContent = 'No CO₂ system installed — choose one in Tank setup.';
    return;
  }
  sim.co2On = !sim.co2On;
  updatePowerButtons();
  if (equipment) equipment.setCo2Active(sim.co2On && sim.co2System !== 'none');
  msg.textContent = sim.co2On
    ? 'CO₂ injection ON — high-tech plants respond over the next minute. Watch O₂ if the aerator is off.'
    : 'CO₂ OFF — plants return to ambient CO₂.';
  tickSim(false);
  persist(true);
};
$('b-fert').onclick = (e) => { wake(); doseLiquidFertilizer(); tickSim(false); };

$('sel-substrate').onchange = (e) => {
  if (!sim) return;
  wake();
  sim.substrate = e.target.value;
  if (substrate) substrate.setType(sim.substrate);
  msg.textContent = 'Substrate: ' + (SUBSTRATES[sim.substrate]?.label || sim.substrate) + '.';
  tickSim(false);
  updateEquipInfo();
  persist(true);
};
$('sel-filter').onchange = (e) => {
  if (!sim) return;
  wake();
  sim.filterType = e.target.value;
  if (equipment) equipment.setFilter(sim.filterType);
  updateEquipInfo();
  msg.textContent = (FILTERS[sim.filterType]?.label || sim.filterType) + ' installed.';
  persist(true);
};
$('sel-co2system').onchange = (e) => {
  if (!sim) return;
  wake();
  sim.co2System = e.target.value;
  if (sim.co2System === 'none') sim.co2On = false;
  if (equipment) { equipment.setCo2System(sim.co2System); equipment.setCo2Active(sim.co2On && sim.co2System !== 'none'); }
  updatePowerButtons();
  updateEquipInfo();
  tickSim(false);
  if (careOpen) renderCarePanel();
  persist(true);
};
$('sel-light').onchange = (e) => {
  if (!sim) return;
  wake();
  sim.lightModel = e.target.value;
  applyLighting();
  updateEquipInfo();
  tickSim(false);
  if (careOpen) renderCarePanel();
  persist(true);
};
$('rng-dim').addEventListener('input', (e) => {
  if (!sim) return;
  sim.lightDim = Number(e.target.value);
  if ($('v-dim')) $('v-dim').textContent = sim.lightDim + '%';
  applyLighting();
  updateEquipInfo();
  tickSim(false);
  if (careOpen) renderCarePanel();
});
$('rng-dim').addEventListener('change', () => { persist(true); });

$('row-plants').addEventListener('click', (e) => { e.stopPropagation(); wake(); setCarePanel(!careOpen); });
$('row-plants').addEventListener('keydown', (e) => {
  if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); $('row-plants').click(); }
});
$('care-close').onclick = (e) => { e.stopPropagation(); setCarePanel(false); };
$('care-fert').onclick = (e) => {
  e.stopPropagation(); wake(); doseLiquidFertilizer(); tickSim(false); renderCarePanel();
};
$('care-root').onclick = (e) => {
  e.stopPropagation(); wake(); addRootTabs(); tickSim(false); renderCarePanel();
};
$('care-co2').onclick = (e) => {
  e.stopPropagation(); wake();
  if (!$('b-co2').disabled) $('b-co2').click();
  tickSim(false); renderCarePanel();
};
$('care-light').onclick = (e) => {
  e.stopPropagation(); wake();
  if (!sim) return;
  if (!sim.light) sim.light = true;
  else if (sim.lightDim < 100) sim.lightDim = 100;
  else return;
  if ($('rng-dim')) $('rng-dim').value = String(sim.lightDim);
  if ($('v-dim')) $('v-dim').textContent = sim.lightDim + '%';
  applyLighting();
  updatePowerButtons();
  updateEquipInfo();
  tickSim(false);
  renderCarePanel();
  persist(true);
};

// tank switcher + library controls
$('sel-tank').onchange = (e) => { wake(); switchActiveTank(e.target.value); };
$('b-library').onclick = (e) => { e.stopPropagation(); wake(); if (libraryOpen) closeLibrary(); else openLibrary(); };
$('b-lib-close').onclick = (e) => { e.stopPropagation(); closeLibrary(); };
$('b-new-tank').onclick = (e) => { e.stopPropagation(); openNewTankForm(); };
$('new-cancel').onclick = (e) => { e.stopPropagation(); cancelNewTankForm(); };
$('new-preset').onchange = (e) => { wake(); applyPresetToNewForm(e.target.value, !newTankNameEdited); };
$('new-name').addEventListener('input', () => { newTankNameEdited = true; });
$('new-create').onclick = (e) => { e.stopPropagation(); createTankFromForm(); };
$('library').addEventListener('pointerdown', (e) => { if (e.target === $('library')) closeLibrary(); });

// backup / restore controls
$('b-backup').onclick = (e) => { e.stopPropagation(); wake(); startBackup(); };
$('b-restore-file').onclick = (e) => {
  e.stopPropagation(); wake();
  resetRestorePreview();
  startRestoreFromFile();
};
$('b-restore-text').onclick = (e) => {
  e.stopPropagation(); wake();
  const ta = $('backup-text');
  const text = ta ? ta.value : '';
  if (!text || !text.trim()) {
    resetRestorePreview();
    setBackupStatus('Paste a backup JSON into the box first, then press "Read pasted backup".', 'err');
    return;
  }
  previewRestoreFromText(text);
};
$('b-restore-confirm').onclick = (e) => { e.stopPropagation(); wake(); confirmRestore(); };
$('backup-file').addEventListener('change', async (e) => {
  const file = e.target.files && e.target.files[0];
  e.target.value = '';
  if (!file) return;
  if (file.size > 5 * 1024 * 1024) { setBackupStatus('Backup file is too large (max 5 MB).', 'err'); return; }
  try {
    const text = await file.text();
    previewRestoreFromText(text);
  } catch (err) {
    setBackupStatus('Could not read that file: ' + err.message, 'err');
  }
});

// keyboard + pointer controls
addEventListener('pointermove', () => { if (!screenMode) lastActive = performance.now(); });
addEventListener('keydown', (e) => {
  const tag = e.target && e.target.tagName;
  if (tag === 'INPUT' || tag === 'TEXTAREA' || tag === 'SELECT') {
    if (e.key === 'Escape' && libraryOpen) closeLibrary();
    wake();
    return;
  }
  if (e.key === 'Escape' && libraryOpen) { closeLibrary(); return; }
  if (e.key === 'Escape' && screenMode) { setScreen(false); wake(); return; }
  if (libraryOpen) { wake(); return; }
  if (e.key === 'f' || e.key === 'F') {
    if (document.documentElement.requestFullscreen) document.documentElement.requestFullscreen().catch(() => {});
  }
  if (e.key === 's' || e.key === 'S') setScreen(!screenMode);
  wake();
});
addEventListener('pointerdown', wake);
addEventListener('resize', () => {
  if (careOpen) positionCarePanel();
  if (active) {
    fitDist = computeFit(TANK);
    minDist = fitDist * 0.28; maxDist = fitDist * 1.65;
    dist = clamp(dist, minDist, maxDist);
  }
});

const pointers = new Map();
let dragging = false, dragX = 0, dragY = 0, pinchDist = 0;
function pairDistance() {
  const pts = [...pointers.values()];
  if (pts.length < 2) return 0;
  return Math.hypot(pts[0].x - pts[1].x, pts[0].y - pts[1].y);
}
function zoomBy(factor) {
  dist = clamp(dist * factor, minDist, maxDist);
}
function releasePointer(e) {
  if (!pointers.has(e.pointerId)) return;
  pointers.delete(e.pointerId);
  pinchDist = 0;
  if (pointers.size === 1) {
    const p = pointers.values().next().value;
    dragging = true; dragX = p.x; dragY = p.y; autoOrbit = false;
  } else if (pointers.size === 0) {
    dragging = false;
  }
}
canvas.addEventListener('pointerdown', (e) => {
  if (screenMode) return;
  pointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
  try { canvas.setPointerCapture(e.pointerId); } catch {}
  autoOrbit = false;
  if (pointers.size === 1) {
    dragging = true; dragX = e.clientX; dragY = e.clientY;
  } else if (pointers.size === 2) {
    dragging = false; pinchDist = pairDistance();
  }
});
addEventListener('pointermove', (e) => {
  if (!pointers.has(e.pointerId)) return;
  pointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
  if (pointers.size >= 2) {
    const d = pairDistance();
    if (pinchDist > 0 && d > 0) zoomBy(pinchDist / d);
    pinchDist = d;
    lastActive = performance.now();
    return;
  }
  if (!dragging || screenMode) return;
  yaw -= (e.clientX - dragX) * 0.005;
  pitch += (e.clientY - dragY) * 0.003;
  pitch = Math.max(0.05, Math.min(1.1, pitch));
  dragX = e.clientX; dragY = e.clientY; lastActive = performance.now();
});
addEventListener('pointerup', releasePointer);
addEventListener('pointercancel', releasePointer);
addEventListener('wheel', (e) => { if (!screenMode) zoomBy(1 + e.deltaY * 0.0012); }, { passive: true });
$('zoom-in').addEventListener('click', (e) => { e.stopPropagation(); wake(); zoomBy(0.85); });
$('zoom-out').addEventListener('click', (e) => { e.stopPropagation(); wake(); zoomBy(1 / 0.85); });

// save when the page/WebView goes away or to the background
document.addEventListener('visibilitychange', () => { if (document.hidden) persist(true); });
addEventListener('pagehide', () => persist(true));

// ---------- main loop ----------
const clock = new THREE.Clock();
const steerTmp = new THREE.Vector3();
function animate() {
  requestAnimationFrame(animate);
  const dt = Math.min(clock.getDelta() || 0.016, 0.05);
  const t = clock.elapsedTime;

  if (!screenMode && !libraryOpen && performance.now() - lastActive > 60000) setScreen(true);

  if (screenMode || autoOrbit) yaw += dt * (screenMode ? 0.12 : 0.04);
  const cy = screenMode ? 0.35 + Math.sin(t * 0.18) * 0.25 : pitch;
  const cd = screenMode ? fitDist * (0.94 + Math.sin(t * 0.1) * 0.06) : dist;
  camera.position.set(Math.sin(yaw) * Math.cos(cy) * cd, Math.sin(cy) * cd + 0.35, Math.cos(yaw) * Math.cos(cy) * cd);
  camera.lookAt(0, 0, 0);

  if (active && TANK) {
    causticsMat.uniforms.uTime.value = t;
    rays.forEach((r, i) => { r.material.opacity = (sim.light ? 0.055 : 0.008) + Math.sin(t * 1.3 + i) * 0.012; });

    aquascape.update(t);
    equipment.update(t, dt);

    for (let i = food.length - 1; i >= 0; i--) {
      const f = food[i];
      f.mesh.position.y -= f.vel * dt * 2;
      if (f.mesh.position.y < fishFloorY - 0.18) { tankRoot.remove(f.mesh); food.splice(i, 1); }
    }

    // Mollies keep a loose shoal: separation + alignment + cohesion, with
    // rate-limited turning and banked orientation for smooth, graceful paths.
    const lowO2 = sim.o2 < 6, stressed = sim.nh3 > 0.15;
    const bx = Math.max(0.22, TANK.w / 2 - 0.42);
    const bz = Math.max(0.22, TANK.d / 2 - 0.42);
    const by = TANK.h / 2 - 0.38;
    const fy = Math.min(fishFloorY + 0.08, by - 0.15);
    const SEP_R = 0.54, SEP_R2 = SEP_R * SEP_R;
    const ALI_R2 = 1.5 * 1.5;
    const COH_R2 = 2.5 * 2.5;
    const wallBand = 0.58;
    // Mollies are not constant schoolers: a slow shoal mood rises and falls,
    // and individual fish periodically take a short solo roam before rejoining.
    const shoalMood = clamp(0.58 + 0.28 * Math.sin(t * 0.11 + 0.4) + 0.16 * Math.sin(t * 0.057 + 1.7), 0.18, 1);
    for (const f of fishes) {
      const p = f.g.position;
      f.soloT -= dt;
      if (f.soloT <= 0) {
        f.solo = rand() < 0.36;
        f.soloT = f.solo ? 4 + rand() * 5 : 7 + rand() * 7;
      }
      let sx = 0, sy = 0, sz = 0, ax = 0, ay = 0, az = 0, cx = 0, cy = 0, cz = 0, ns = 0, na = 0, nc = 0;
      for (const o of fishes) {
        if (o === f) continue;
        const op = o.g.position;
        const dx = p.x - op.x, dy = p.y - op.y, dz = p.z - op.z;
        const d2 = dx * dx + dy * dy + dz * dz;
        if (d2 < SEP_R2 && d2 > 1e-6) {
          const d = Math.sqrt(d2), w = (SEP_R - d) / SEP_R;
          sx += dx / d * w; sy += dy / d * w; sz += dz / d * w; ns++;
        }
        if (d2 < ALI_R2 && d2 > 1e-6) { ax += o.heading.x; ay += o.heading.y; az += o.heading.z; na++; }
        if (d2 < COH_R2) { cx += op.x; cy += op.y; cz += op.z; nc++; }
      }
      steerTmp.set(0, 0, 0);
      if (ns) {
        const inv = 1 / ns;
        steerTmp.x += sx * inv * 2.4; steerTmp.y += sy * inv * 2.2; steerTmp.z += sz * inv * 2.4;
      }
      const groupW = f.solo ? 0.20 : (0.38 + 0.62 * shoalMood);
      const wanderW = f.solo ? 1.55 : (0.82 + 0.38 * (1 - shoalMood));
      if (na) {
        const inv = 1 / na;
        steerTmp.x += ax * inv * 0.9 * groupW; steerTmp.y += ay * inv * 0.5 * groupW; steerTmp.z += az * inv * 0.9 * groupW;
      }
      if (nc) {
        const inv = 1 / nc;
        steerTmp.x += (cx * inv - p.x) * 0.62 * groupW;
        steerTmp.y += (cy * inv - p.y) * 0.36 * groupW;
        steerTmp.z += (cz * inv - p.z) * 0.62 * groupW;
      }
      // gentle individual wander keeps the shoal exploring
      steerTmp.x += Math.sin(t * 0.55 + f.phase) * 0.30 * wanderW;
      steerTmp.z += Math.cos(t * 0.47 + f.phase * 1.3) * 0.30 * wanderW;
      steerTmp.y += Math.sin(t * 0.39 + f.phase * 2.1) * 0.10 * wanderW;
      // soft wall/floor/surface avoidance
      if (p.x > bx - wallBand) steerTmp.x -= ((p.x - (bx - wallBand)) / wallBand) * 2.4;
      if (p.x < -bx + wallBand) steerTmp.x += (((-bx + wallBand) - p.x) / wallBand) * 2.4;
      if (p.z > bz - wallBand) steerTmp.z -= ((p.z - (bz - wallBand)) / wallBand) * 2.4;
      if (p.z < -bz + wallBand) steerTmp.z += (((-bz + wallBand) - p.z) / wallBand) * 2.4;
      if (p.y > by - 0.42) steerTmp.y -= ((p.y - (by - 0.42)) / 0.42) * 2.4;
      if (p.y < fy + 0.38) steerTmp.y += (((fy + 0.38) - p.y) / 0.38) * 2.4;
      // feeding priority
      let foodBoost = 0;
      if (food.length) {
        let best = null, bd = 4.5;
        for (const fd of food) {
          const dx = fd.mesh.position.x - p.x, dy = fd.mesh.position.y - p.y, dz = fd.mesh.position.z - p.z;
          const d2 = dx * dx + dy * dy + dz * dz;
          if (d2 < bd) { bd = d2; best = fd.mesh.position; }
        }
        if (best) {
          const d = Math.sqrt(bd) || 0.001;
          steerTmp.x += (best.x - p.x) / d * 1.6;
          steerTmp.y += (best.y - p.y) / d * 1.4;
          steerTmp.z += (best.z - p.z) / d * 1.6;
          foodBoost = clamp(1 - d / 2.5, 0.25, 1);
        }
      }
      if (lowO2) steerTmp.y += 1.7;
      if (steerTmp.lengthSq() < 1e-6) steerTmp.copy(f.heading);
      else steerTmp.normalize();
      // rate-limited heading turn (rad/s), smooth speed, no dart/burst
      const oldHx = f.heading.x, oldHz = f.heading.z;
      const dot = clamp(f.heading.dot(steerTmp), -1, 1);
      const angle = Math.acos(dot);
      const maxStep = f.turnRate * (stressed ? 1.3 : 1) * dt;
      if (angle > 1e-4) {
        const k = Math.min(1, maxStep / angle);
        f.heading.lerp(steerTmp, k);
        if (f.heading.lengthSq() < 1e-6) f.heading.copy(steerTmp);
        else f.heading.normalize();
      }
      let targetSpeed = f.cruise * (lowO2 ? 0.82 : 1) * (stressed ? 1.35 : 1) * (1 + foodBoost * 0.75);
      if (f.solo) targetSpeed *= 0.88;
      targetSpeed *= 0.92 + 0.08 * Math.sin(t * 0.35 + f.phase * 1.7);
      f.speed += (targetSpeed - f.speed) * Math.min(1, dt * (foodBoost > 0 ? 3.2 : 1.3));
      if (f.speed < 0.05) f.speed = 0.05;
      f.vel.copy(f.heading).multiplyScalar(f.speed);
      p.addScaledVector(f.vel, dt);
      // safety clamp (soft steering above should keep fish inside)
      let clamped = false;
      if (p.x > bx) { p.x = bx; if (f.heading.x > 0) f.heading.x *= -0.25; clamped = true; }
      if (p.x < -bx) { p.x = -bx; if (f.heading.x < 0) f.heading.x *= -0.25; clamped = true; }
      if (p.z > bz) { p.z = bz; if (f.heading.z > 0) f.heading.z *= -0.25; clamped = true; }
      if (p.z < -bz) { p.z = -bz; if (f.heading.z < 0) f.heading.z *= -0.25; clamped = true; }
      if (p.y > by) { p.y = by; if (f.heading.y > 0) f.heading.y *= -0.25; clamped = true; }
      if (p.y < fy) { p.y = fy; if (f.heading.y < 0) f.heading.y *= -0.25; clamped = true; }
      if (clamped) f.heading.normalize();
      // bank into turns, then face heading
      const yawRate = (oldHz * f.heading.x - oldHx * f.heading.z) / Math.max(dt, 0.001);
      const bankTarget = clamp(-yawRate * 0.20, -0.32, 0.32);
      f.bank += (bankTarget - f.bank) * Math.min(1, dt * 3.5);
      f.g.lookAt(p.x + f.heading.x, p.y + f.heading.y, p.z + f.heading.z);
      f.g.rotateZ(f.bank);
      // tail beat follows speed and feeding smoothly
      const throttleTarget = clamp(0.30 + (f.speed / Math.max(f.cruise, 0.001)) * 0.45 + foodBoost * 0.20, 0.25, 1.05);
      f.throttle += (throttleTarget - f.throttle) * Math.min(1, dt * 3.0);
      // molly tail beat at 5–7 cm: ~1.2–1.9 Hz, faster when feeding
      const beat = 7.2 + f.throttle * 4.2;
      f.swimPhase += beat * dt;
      const swimPh = f.swimPhase + f.phase;
      if (f.tail) f.tail.rotation.y = Math.PI / 2 + Math.sin(swimPh) * (0.14 + f.throttle * 0.26);
      if (f.shaders) for (const sh of f.shaders) {
        sh.uniforms.uSwimPh.value = swimPh;
        sh.uniforms.uSwimAmp.value = (0.16 + f.throttle * 0.55) * (f.swimAmp || 1);
      }
      if (f.pecs) for (const pc of f.pecs) {
        pc.mesh.rotation.y = pc.base + Math.sin(t * 2.6 + f.phase + (pc.side > 0 ? 0 : 1.1)) * 0.13 * (0.4 + f.throttle);
      }
      if (f.stripe) f.stripe.material.color.setHex(stressed ? 0x1a5a6e : 0x2fd8ff);
    }

    // aerator bubbles
    const rate = sim.air ? 1 : 0.15;
    const arr = bubGeo.attributes.position;
    for (let i = 0; i < NB; i++) {
      const y = arr.getY(i) + dt * (0.7 + (i % 5) * 0.12) * rate;
      if (y > TANK.h / 2 - 0.05) resetBubble(i, false);
      else arr.setY(i, y);
      arr.setX(i, arr.getX(i) + Math.sin(t * 3 + i) * 0.0008);
    }
    arr.needsUpdate = true;
  }

  renderer.render(scene, camera);
}

// ---------- initialisation ----------
library = loadLibrary();
for (const rec of library.tanks) sanitizeRecordAgainstCatalog(rec);
if (!library.tanks.some((t) => t.id === library.activeTankId)) library.activeTankId = library.tanks[0].id;

// optional deep links for screenshots/testing: ?substrate=...&filter=...&co2=...&light=...&dim=...
{
  const rec = library.tanks.find((t) => t.id === library.activeTankId);
  if (rec) {
    if (qp.has('substrate') && SUBSTRATES[qp.get('substrate')]) rec.sim.substrate = qp.get('substrate');
    if (qp.has('filter') && FILTERS[qp.get('filter')]) rec.sim.filterType = qp.get('filter');
    if (qp.has('co2') && CO2_SYSTEMS[qp.get('co2')]) {
      rec.sim.co2System = qp.get('co2');
      if (rec.sim.co2System === 'none') rec.sim.co2On = false;
    }
    if (qp.has('light') && LIGHTS[qp.get('light')]) rec.sim.lightModel = qp.get('light');
    if (qp.has('dim')) rec.sim.lightDim = clamp(Number(qp.get('dim')), 0, 100);
    sanitizeRecordAgainstCatalog(rec);
  }
}

const firstRecord = library.tanks.find((t) => t.id === library.activeTankId) || library.tanks[0];
const firstRuntime = ensureRuntime(firstRecord);
bindRuntime(firstRuntime);
refreshTankSelect();
persist(true);

setInterval(() => { if (active && !libraryOpen) tickSim(true); }, 1000);

window.__tanksimStarted = true;
{
  const l = document.getElementById('loader');
  if (l) l.style.display = 'none';
  const e = document.getElementById('err');
  if (e) { e.style.display = 'none'; e.textContent = ''; }
}
// small debug/test surface for automation and console poking
window.__tankSim = {
  get library() { return library; },
  get active() { return activeRecord; },
  get runtime() {
    return active ? {
      TANK, fish: fishes.length, waterL: waterLiters,
      light: sim.lightModel, dim: sim.lightDim,
      modelsLoaded: Object.keys(MODELS).length,
      fishVariants: fishes.map((f) => f.variant || f.kind),
      fishCm: fishes.map((f) => Math.round((f.length || 0) * 100) / 10),
      factors: JSON.parse(JSON.stringify(plantFactors))
    } : null;
  },
  switchTank: (id) => switchActiveTank(id),
  createTank: (presetId, opts) => {
    const r = createTankRecord(presetId, opts || {});
    sanitizeRecordAgainstCatalog(r);
    library.tanks.push(r);
    switchActiveTank(r.id);
    return r.id;
  },
  tick: () => tickSim(true),
  backupText: () => createBackupText()
};

animate();

// A picker result can arrive while the WebView is being recreated; pull any
// queued native result now that the page and handlers are alive.
if (window.TankBackup && typeof window.TankBackup.pullPendingBackupResult === 'function') {
  try {
    const raw = window.TankBackup.pullPendingBackupResult();
    if (raw) {
      const r = JSON.parse(raw);
      window.__tankBackupResult(r.action, r.status, r.payload, false);
    }
  } catch (e) {
    console.warn('[tanksim] could not read pending backup result', e);
  }
}
