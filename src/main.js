import * as THREE from 'three';
import { GLTFLoader } from 'three/addons/loaders/GLTFLoader.js';
import { RoomEnvironment } from 'three/addons/environments/RoomEnvironment.js';
import { createProceduralFish, setFishEnvironment, setFishSkins } from './fishfactory.js';
import { createAquascape, PLANT_CARE, setPlantCondition } from './aquascape.js';
import { createSubstrate, SUBSTRATES } from './substrate.js';
import { createEquipment, FILTERS, CO2_SYSTEMS } from './equipment.js';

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
const TANK = { w: 4.5, h: 3.0, d: 2.8 };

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
// image-based reflections give the fish skin its wet sheen (fish materials only,
// so the tank's existing lighting stays untouched)
{
  const pmrem = new THREE.PMREMGenerator(renderer);
  setFishEnvironment(pmrem.fromScene(new RoomEnvironment(renderer), 0.04).texture);
  pmrem.dispose();
}
// photo-projected skins (generated from the reference photos by tools/make_skins.py)
{
  const loader = new THREE.TextureLoader();
  const files = { tetra: 'tetra_skin.png', platy: 'platy_skin.png', angel: 'angel_skin.png' };
  const skins = {};
  for (const [kind, file] of Object.entries(files)) {
    try {
      const tex = await loader.loadAsync('./assets/skins/' + file);
      tex.flipY = false;
      tex.colorSpace = THREE.SRGBColorSpace;
      tex.anisotropy = 8;
      tex.needsUpdate = true;
      skins[kind] = tex;
      console.log('[tanksim] photo skin loaded:', kind);
    } catch (e) {
      console.warn('[tanksim] photo skin missing, using painted skin:', kind);
    }
  }
  setFishSkins(skins);
}

const camera = new THREE.PerspectiveCamera(50, innerWidth / innerHeight, 0.1, 100);
let yaw = 0.5, pitch = 0.32, dist = 7.2;
let autoOrbit = true;
// ?dist=4.2&pitch=0.12&yaw=0.6  -> close-up / fixed camera for screenshots and inspecting fish
{
  const qp = new URLSearchParams(location.search);
  if (qp.has('dist')) dist = parseFloat(qp.get('dist'));
  if (qp.has('pitch')) pitch = parseFloat(qp.get('pitch'));
  if (qp.has('yaw')) yaw = parseFloat(qp.get('yaw'));
  if (qp.has('still')) autoOrbit = false;
}

// ---------- lights ----------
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

// ---------- backdrop ----------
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

// ---------- substrate ----------
const substrate = createSubstrate(scene, TANK);

// ---------- glass + rim + light bar ----------
{
  const geo = new THREE.BoxGeometry(TANK.w, TANK.h, TANK.d);
  const glass = new THREE.Mesh(geo, new THREE.MeshPhysicalMaterial({
    color: 0xbfeaff, transparent: true, opacity: 0.07, roughness: 0.05,
    metalness: 0, side: THREE.DoubleSide, depthWrite: false
  }));
  glass.position.y = 0.1;
  scene.add(glass);
  const edges = new THREE.LineSegments(
    new THREE.EdgesGeometry(geo),
    new THREE.LineBasicMaterial({ color: 0x9fdcff, transparent: true, opacity: 0.5 })
  );
  edges.position.copy(glass.position);
  scene.add(edges);
  const rim = new THREE.Mesh(
    new THREE.BoxGeometry(TANK.w + 0.15, 0.1, TANK.d + 0.15),
    new THREE.MeshStandardMaterial({ color: 0x0a0a0a, roughness: 0.6 })
  );
  rim.position.y = TANK.h / 2 + 0.15;
  scene.add(rim);
  const bar = new THREE.Mesh(
    new THREE.BoxGeometry(TANK.w * 0.7, 0.06, 0.3),
    new THREE.MeshBasicMaterial({ color: 0xd8fbff })
  );
  bar.position.y = TANK.h / 2 + 0.08;
  scene.add(bar);
}

// ---------- aquascape: stones, wood and live plants ----------
const aquascape = createAquascape(scene, TANK, { seed: 7, groundY: substrate.baseY, heightAt: substrate.heightAt });
const equipment = createEquipment(scene, TANK, { heightAt: substrate.heightAt });
const fishFloorY = substrate.topY + 0.20;

// ---------- caustics ----------
const causticsMat = new THREE.ShaderMaterial({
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
{
  const p = new THREE.Mesh(new THREE.PlaneGeometry(TANK.w - 0.2, TANK.d - 0.2), causticsMat);
  p.rotation.x = -Math.PI / 2;
  p.position.y = substrate.topY + 0.012;
  scene.add(p);
}

// ---------- god-ray cones ----------
const rays = [];
for (let i = -1; i <= 1; i++) {
  const cone = new THREE.Mesh(
    new THREE.ConeGeometry(0.9, 3.4, 20, 1, true),
    new THREE.MeshBasicMaterial({ color: 0x9fe8ff, transparent: true, opacity: 0.06, blending: THREE.AdditiveBlending, depthWrite: false, side: THREE.DoubleSide })
  );
  cone.position.set(i * 1.1, 0.6, -0.3);
  scene.add(cone); rays.push(cone);
}

// ---------- fish: 3 species, slow burst-and-coast swimming ----------
const fishes = [];
const food = [];

// ---------- real GLB fish models (drop files in assets/fish/, see README) ----------
// Missing files are fine — that species silently uses the procedural stand-in.
const MODELS = {};
const MODEL_CONF = {
  tetra: { size: 0.34, rotY: 0 },  // max-dimension in tank units + yaw so head faces +Z
  platy: { size: 0.40, rotY: 0 },
  angel: { size: 0.62, rotY: 0 }
};
// The Android shell loads ?models=0 so the missing optional GLB files do not
// cause 404 log noise in the bundled app.
if (new URLSearchParams(location.search).get('models') === '0') {
  console.log('[tanksim] optional GLB fish models skipped');
} else {
  try {
    const gltfLoader = new GLTFLoader();
    for (const k of Object.keys(MODEL_CONF)) {
      try {
        const gltf = await gltfLoader.loadAsync('./assets/fish/' + k + '.glb');
        MODELS[k] = gltf.scene;
        console.log('[tanksim] real model loaded:', k);
      } catch (e) { console.log('[tanksim] no model for ' + k + ' — procedural stand-in'); }
    }
  } catch (e) { console.warn('[tanksim] model loading disabled', e); }
}

function makeModelFish(kind, i, g) {
  const cfg = MODEL_CONF[kind];
  const m = MODELS[kind].clone(true);
  m.rotation.y = cfg.rotY || 0;
  const box = new THREE.Box3().setFromObject(m);
  const size = new THREE.Vector3(); box.getSize(size);
  const center = new THREE.Vector3(); box.getCenter(center);
  const s = cfg.size / (Math.max(size.x, size.y, size.z) || 1);
  m.scale.setScalar(s);
  m.position.sub(center.multiplyScalar(s)); // origin back to mid-body
  g.add(m);
  // spine-bend swim shader: wave travels head->tail, grows toward tail. No rig needed.
  const shaders = [];
  const zLen = Math.max(size.z * s, 0.001);
  m.traverse((o) => {
    if (o.isMesh) {
      o.material = o.material.clone();
      o.castShadow = true;
      o.material.onBeforeCompile = (sh) => {
        sh.uniforms.uSwimPh = { value: i * 1.7 };
        sh.uniforms.uSwimAmp = { value: 0.5 };
        sh.uniforms.uLen = { value: zLen };
        sh.vertexShader = 'uniform float uSwimPh;\nuniform float uSwimAmp;\nuniform float uLen;\n' +
          sh.vertexShader.replace('#include <begin_vertex>', `#include <begin_vertex>
            float swimW = smoothstep(0.45, -0.5, transformed.z / uLen);
            transformed.x += sin(uSwimPh - transformed.z / uLen * 7.0) * 0.09 * uSwimAmp * swimW;
            transformed.y += cos(uSwimPh * 0.6 - transformed.z / uLen * 5.0) * 0.02 * uSwimAmp * swimW;`);
        shaders.push(sh);
      };
      o.material.needsUpdate = true;
    }
  });
  const depth = kind === 'angel' ? 0.25 : kind === 'platy' ? -0.25 : 0.1;
  g.position.set((rand() - 0.5) * 2.5, depth + (rand() - 0.5) * 0.8, (rand() - 0.5) * 1.4);
  scene.add(g);
  const cruise = kind === 'angel' ? 0.27 : kind === 'platy' ? 0.36 : 0.42;
  return {
    g, tail: null, stripe: null, shaders, model: true, kind,
    cruise: cruise * (0.85 + rand() * 0.3), turn: kind === 'angel' ? 0.020 : 0.028,
    vel: new THREE.Vector3((rand() - 0.5) * 0.2, 0, (rand() - 0.5) * 0.2),
    phase: i * 1.7 + rand(), bank: 0, throttle: 0.5,
    burstT: 1 + rand() * 2, mode: rand() > 0.5 ? 1.5 : 0.3, home: null
  };
}

function makeFish(kind, i) {
  const g = new THREE.Group();
  if (MODELS[kind]) return makeModelFish(kind, i, g);
  // procedural anatomy: lofted body, rayed fins, eyes, painted skin
  const pf = createProceduralFish(kind, i);
  g.add(pf.group);
  g.position.set((rand() - 0.5) * 2.5, pf.depthY + (rand() - 0.5) * 0.8, (rand() - 0.5) * 1.4);
  scene.add(g);
  return {
    g, tail: null, stripe: null, shaders: pf.shaders, pecs: pf.pecs, swimAmp: pf.swimAmp,
    model: true, kind, cruise: pf.cruise * (0.85 + rand() * 0.3), turn: pf.turn,
    vel: new THREE.Vector3((rand() - 0.5) * 0.2, 0, (rand() - 0.5) * 0.2),
    phase: i * 1.7 + rand(), bank: 0, throttle: 0.5,
    burstT: 1 + rand() * 2, mode: rand() > 0.5 ? 1.5 : 0.3, home: null
  };
}
// reference-like stocking: 2 angelfish centerpiece, 3 platies, 8 neon tetras
['angel', 'angel', 'platy', 'platy', 'platy',
 'tetra', 'tetra', 'tetra', 'tetra', 'tetra', 'tetra', 'tetra', 'tetra'
].forEach((k, i) => fishes.push(makeFish(k, i)));

// ---------- bubbles + dust ----------
const NB = 90;
const bubGeo = new THREE.BufferGeometry();
const bubPos = new Float32Array(NB * 3);
function resetBubble(i, randomY) {
  bubPos[i * 3] = -1.85 + rand() * 0.15;
  bubPos[i * 3 + 1] = randomY ? (-1 + rand() * 2.4) : -1.3 + rand() * 0.2;
  bubPos[i * 3 + 2] = 0.85 + (rand() - 0.5) * 0.2;
}
for (let i = 0; i < NB; i++) resetBubble(i, true);
bubGeo.setAttribute('position', new THREE.BufferAttribute(bubPos, 3));
const bubbles = new THREE.Points(bubGeo, new THREE.PointsMaterial({ color: 0xbfefff, size: 0.035, transparent: true, opacity: 0.8 }));
scene.add(bubbles);

const ND = 220;
const dustGeo = new THREE.BufferGeometry();
const dustPos = new Float32Array(ND * 3);
for (let i = 0; i < ND; i++) {
  dustPos[i * 3] = (rand() - 0.5) * TANK.w;
  dustPos[i * 3 + 1] = (rand() - 0.5) * TANK.h;
  dustPos[i * 3 + 2] = (rand() - 0.5) * TANK.d;
}
dustGeo.setAttribute('position', new THREE.BufferAttribute(dustPos, 3));
scene.add(new THREE.Points(dustGeo, new THREE.PointsMaterial({ color: 0x9fdcff, size: 0.015, transparent: true, opacity: 0.45 })));

// ---------- water + plant sim ----------
const sim = {
  temp: 25.2, ph: 7.0, o2: 7.6, co2: 3.0, nh3: 0, no2: 0, no3: 5,
  light: true, filter: true, filterType: 'hob', air: true,
  co2On: false, co2System: 'pressurized', fert: 0, rootTabs: 0.3, foodClock: 0, substrate: 'natural'
};
// optional deep links, e.g. ?substrate=black&filter=canister&co2=diy
{
  const p = new URLSearchParams(location.search);
  if (SUBSTRATES[p.get('substrate')]) sim.substrate = p.get('substrate');
  if (FILTERS[p.get('filter')]) sim.filterType = p.get('filter');
  if (CO2_SYSTEMS[p.get('co2')]) sim.co2System = p.get('co2');
  if (sim.co2System === 'none') sim.co2On = false;
  substrate.setType(sim.substrate);
  equipment.setFilter(sim.filterType);
  equipment.setCo2System(sim.co2System);
}
const $ = (id) => document.getElementById(id);
const msg = $('msg');
function feed() {
  sim.nh3 += 0.03; sim.no3 += 0.3; sim.foodClock = 1;
  msg.textContent = 'Fed! Watch NH3 — feed again fast to see a spike.';
  for (let i = 0; i < 10; i++) {
    const m = new THREE.Mesh(new THREE.SphereGeometry(0.02, 6, 6), new THREE.MeshBasicMaterial({ color: 0xd88a4a }));
    m.position.set((rand() - 0.5) * 1.5, 1.3, (rand() - 0.5));
    scene.add(m);
    food.push({ mesh: m, vel: 0.25 + rand() * 0.2 });
  }
}
function doseLiquidFertilizer() {
  sim.fert = Math.min(1, sim.fert + 0.45);
  sim.no3 += 1.0;
  msg.textContent = 'Liquid fertilizer dosed — water-column nutrients up.';
}
function addRootTabs() {
  sim.rootTabs = Math.min(1, sim.rootTabs + 0.5);
  sim.no3 += 0.4;
  msg.textContent = 'Root tabs pushed under the root feeders — root nutrient reserve up.';
}

// Each species drifts toward a target health based on how well its light,
// CO2 and nutrient needs are met by the tank right now.
const PLANT_ORDER = Object.keys(PLANT_CARE);
const plantHealth = Object.fromEntries(PLANT_ORDER.map((k) => [k, 0.85]));
const plantFactors = {};
let careOpen = false;

function updatePlants() {
  const lightAvail = sim.light ? 1.0 : 0.2;
  const co2Avail = Math.min(1, Math.max(0, 0.35 + 0.65 * ((sim.co2 - 3) / 25)));
  const no3Score = Math.min(1, Math.max(0, (sim.no3 - 1) / 18));
  // Water-column feeders get nutrients from liquid fertilizer + nitrate.
  const waterNut = Math.min(1, Math.max(0, 0.20 + 0.45 * sim.fert + 0.25 * no3Score));
  // Root feeders draw from the substrate + root tabs + a little nitrate.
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
    const next = plantHealth[kind] + (target - plantHealth[kind]) * 0.04;
    plantHealth[kind] = Math.max(0, Math.min(1, next));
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

function tickSim() {
  // Biological filtration scales with the installed filter's media capacity.
  const filterSpec = FILTERS[sim.filterType];
  if (sim.filter) {
    sim.nh3 *= 1 - 0.20 * filterSpec.bio;
    sim.no2 *= 1 - 0.16 * filterSpec.bio;
    sim.no3 += 0.03 + 0.03 * filterSpec.bio;
  } else { sim.nh3 += 0.02; }
  if (sim.nh3 > 0.05) { sim.no2 += sim.nh3 * 0.06; sim.nh3 *= 0.97; }
  if (sim.no2 > 0.05) { sim.no3 += sim.no2 * 0.08; sim.no2 *= 0.97; }
  // each CO2 system has its own equilibrium concentration
  const system = CO2_SYSTEMS[sim.co2System];
  const co2Target = sim.co2On && system.target ? system.target : 3;
  sim.co2 += (co2Target - sim.co2) * 0.025;
  // CO2 forms carbonic acid; dark periods also nudge pH down a little
  const phTarget = (sim.light ? 7.0 : 6.85) - (sim.co2On ? 0.55 : 0);
  sim.ph += (phTarget - sim.ph) * 0.04;
  // CO2 injection competes with oxygen, especially with the aerator off
  const o2Target = (sim.air ? 7.8 : 5.6) - (sim.co2On ? 0.35 : 0);
  sim.o2 += (o2Target - sim.o2) * 0.15 + (sim.light ? 0.03 : -0.05);
  sim.o2 = Math.max(4.5, Math.min(8.6, sim.o2));
  sim.temp += (25.2 - sim.temp) * 0.05;
  sim.no3 = Math.max(0, sim.no3 - (sim.light ? 0.06 : 0.01));
  sim.fert = Math.max(0, sim.fert - 0.0025);
  sim.rootTabs = Math.max(0, sim.rootTabs - 0.0006);
  sim.foodClock = Math.max(0, sim.foodClock - 0.2);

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
  updatePlants();
  equipment.setCo2Active(sim.co2On && sim.co2System !== 'none');
  const st = $('v-fish');
  if (sim.o2 < 6) { st.textContent = 'gasping at surface! (turn aerator ON)'; st.style.color = '#ff9b6b'; }
  else if (sim.nh3 > 0.15) { st.textContent = 'stressed — darting'; st.style.color = '#ff7b7b'; }
  else if (sim.foodClock > 0) { st.textContent = 'feeding frenzy'; st.style.color = '#b6ff9e'; }
  else { st.textContent = 'schooling'; st.style.color = '#d9f4ff'; }
}
tickSim();
setInterval(tickSim, 1000);

// ---------- UI ----------
let screenMode = false;
let lastActive = performance.now();
function wake() { lastActive = performance.now(); if (screenMode) setScreen(false); }
function setScreen(on) {
  screenMode = on;
  document.body.classList.toggle('screen', on);
  $('b-screen').textContent = on ? 'Exit screensaver' : 'Screensaver';
}
$('b-feed').onclick = (e) => { e.stopPropagation(); wake(); feed(); };
$('b-light').onclick = (e) => { const b = e.target; wake(); sim.light = !sim.light; b.textContent = 'Light: ' + (sim.light ? 'ON' : 'OFF'); b.classList.toggle('on', sim.light); topLight.intensity = sim.light ? 2.2 : 0.25; glowLight.intensity = sim.light ? 12 : 2; causticsMat.uniforms.uOn.value = sim.light ? 1 : 0.05; rays.forEach(r => r.visible = sim.light); };
$('b-filter').onclick = (e) => { const b = e.target; wake(); sim.filter = !sim.filter; b.textContent = 'Filter: ' + (sim.filter ? 'ON' : 'OFF'); b.classList.toggle('on', sim.filter); if (!sim.filter) msg.textContent = 'Filter OFF — ammonia will climb. Turn it back on!'; };
$('b-air').onclick = (e) => { const b = e.target; wake(); sim.air = !sim.air; b.textContent = 'Aerator: ' + (sim.air ? 'ON' : 'OFF'); b.classList.toggle('on', sim.air); };
$('b-screen').onclick = (e) => { e.stopPropagation(); setScreen(!screenMode); };
$('b-co2').onclick = (e) => {
  wake();
  if (sim.co2System === 'none') {
    msg.textContent = 'No CO₂ system installed — choose one in Tank setup.';
    return;
  }
  sim.co2On = !sim.co2On;
  updateCo2Button();
  equipment.setCo2Active(sim.co2On && sim.co2System !== 'none');
  msg.textContent = sim.co2On
    ? 'CO₂ injection ON — high-tech plants respond over the next minute. Watch O₂ if the aerator is off.'
    : 'CO₂ OFF — plants return to ambient CO₂.';
};
$('b-fert').onclick = (e) => {
  wake();
  doseLiquidFertilizer();
};

// ---------- tank setup: substrate, filter and CO2 system choices ----------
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
}
function updateCo2Button() {
  const b = $('b-co2');
  b.textContent = 'CO₂: ' + (sim.co2On ? 'ON' : 'OFF');
  b.classList.toggle('on', sim.co2On);
  b.disabled = sim.co2System === 'none';
}
function updateEquipInfo() {
  const info = $('equip-info');
  if (!info) return;
  const f = FILTERS[sim.filterType], c = CO2_SYSTEMS[sim.co2System];
  info.textContent =
    `${f.label}: ${f.flow} L/h · bio ${Math.round(f.bio * 100)}% · ${f.power} W\n` +
    `${f.note}\n` +
    `CO₂: ${c.label}${c.target ? ' · ~' + c.target + ' ppm' : ''} — ${c.note}`;
}
fillOptions('sel-substrate', SUBSTRATES, sim.substrate);
fillOptions('sel-filter', FILTERS, sim.filterType);
fillOptions('sel-co2system', CO2_SYSTEMS, sim.co2System);
updateCo2Button();
updateEquipInfo();

$('sel-substrate').onchange = (e) => {
  wake();
  sim.substrate = e.target.value;
  substrate.setType(sim.substrate);
  msg.textContent = 'Substrate: ' + SUBSTRATES[sim.substrate].label + '.';
  tickSim();
};
$('sel-filter').onchange = (e) => {
  wake();
  sim.filterType = e.target.value;
  equipment.setFilter(sim.filterType);
  updateEquipInfo();
  msg.textContent = FILTERS[sim.filterType].label + ' installed — ' + FILTERS[sim.filterType].note;
};
$('sel-co2system').onchange = (e) => {
  wake();
  sim.co2System = e.target.value;
  equipment.setCo2System(sim.co2System);
  if (sim.co2System === 'none') sim.co2On = false;
  updateCo2Button();
  updateEquipInfo();
  equipment.setCo2Active(sim.co2On && sim.co2System !== 'none');
  msg.textContent = 'CO₂ system: ' + CO2_SYSTEMS[sim.co2System].label + '.';
};

// ---------- plant care popover ----------
function renderCarePanel() {
  const body = $('care-body');
  if (!body) return;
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
        fixes.push('turn Light ON');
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
    if (sim.light) { light.textContent = 'Light ON'; light.disabled = true; light.classList.add('on'); }
    else { light.textContent = 'Turn Light ON'; light.disabled = false; light.classList.remove('on'); }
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
$('row-plants').addEventListener('click', (e) => { e.stopPropagation(); wake(); setCarePanel(!careOpen); });
$('row-plants').addEventListener('keydown', (e) => {
  if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); $('row-plants').click(); }
});
$('care-close').onclick = (e) => { e.stopPropagation(); setCarePanel(false); };
$('care-fert').onclick = (e) => {
  e.stopPropagation(); wake(); doseLiquidFertilizer(); tickSim(); renderCarePanel();
};
$('care-root').onclick = (e) => {
  e.stopPropagation(); wake(); addRootTabs(); tickSim(); renderCarePanel();
};
$('care-co2').onclick = (e) => {
  e.stopPropagation(); wake();
  if (!$('b-co2').disabled) $('b-co2').click();
  tickSim(); renderCarePanel();
};
$('care-light').onclick = (e) => {
  e.stopPropagation(); wake();
  if (sim.light) return;
  $('b-light').click();
  tickSim(); renderCarePanel();
};
addEventListener('pointermove', () => { if (!screenMode) lastActive = performance.now(); });
addEventListener('keydown', (e) => {
  if (e.key === 'f' || e.key === 'F') document.documentElement.requestFullscreen && document.documentElement.requestFullscreen();
  if (e.key === 's' || e.key === 'S') setScreen(!screenMode);
  if (e.key === 'Escape' && screenMode) setScreen(false);
  wake();
});
addEventListener('pointerdown', wake);
addEventListener('resize', () => { if (careOpen) positionCarePanel(); });
// Pointer / touch camera controls: one finger orbits, two fingers pinch-zoom,
// and mouse wheel / on-screen buttons zoom. touch-action: none on #scene keeps
// Android WebView from scrolling or page-zooming while the canvas is in use.
const pointers = new Map();
let dragging = false, px = 0, py = 0, pinchDist = 0;
function pairDistance() {
  const pts = [...pointers.values()];
  if (pts.length < 2) return 0;
  return Math.hypot(pts[0].x - pts[1].x, pts[0].y - pts[1].y);
}
function zoomBy(factor) {
  dist = Math.max(4.5, Math.min(11, dist * factor));
}
function releasePointer(e) {
  if (!pointers.has(e.pointerId)) return;
  pointers.delete(e.pointerId);
  pinchDist = 0;
  if (pointers.size === 1) {
    const p = pointers.values().next().value;
    dragging = true; px = p.x; py = p.y; autoOrbit = false;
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
    dragging = true; px = e.clientX; py = e.clientY;
  } else if (pointers.size === 2) {
    dragging = false; pinchDist = pairDistance();
  }
});
addEventListener('pointermove', (e) => {
  if (!pointers.has(e.pointerId)) {
    if (!screenMode) lastActive = performance.now();
    return;
  }
  pointers.set(e.pointerId, { x: e.clientX, y: e.clientY });
  if (pointers.size >= 2) {
    const d = pairDistance();
    if (pinchDist > 0 && d > 0) {
      // fingers apart -> d grows -> factor < 1 -> dist shrinks -> zoom in
      zoomBy(pinchDist / d);
    }
    pinchDist = d;
    lastActive = performance.now();
    return;
  }
  if (!dragging || screenMode) return;
  yaw -= (e.clientX - px) * 0.005;
  pitch += (e.clientY - py) * 0.003;
  pitch = Math.max(0.05, Math.min(1.1, pitch));
  px = e.clientX; py = e.clientY; lastActive = performance.now();
});
addEventListener('pointerup', releasePointer);
addEventListener('pointercancel', releasePointer);
addEventListener('wheel', (e) => { if (!screenMode) zoomBy(1 + e.deltaY * 0.0012); }, { passive: true });
$('zoom-in').addEventListener('click', (e) => { e.stopPropagation(); wake(); zoomBy(0.85); });
$('zoom-out').addEventListener('click', (e) => { e.stopPropagation(); wake(); zoomBy(1 / 0.85); });

// ---------- loop ----------
const clock = new THREE.Clock();
const center = new THREE.Vector3();
const tmp = new THREE.Vector3();
function animate() {
  requestAnimationFrame(animate);
  const t = clock.getElapsedTime();
  const dt = Math.min(clock.getDelta() || 0.016, 0.05);

  if (!screenMode && performance.now() - lastActive > 60000) setScreen(true);

  if (screenMode || autoOrbit) yaw += dt * (screenMode ? 0.12 : 0.04);
  const cy = screenMode ? 0.35 + Math.sin(t * 0.18) * 0.25 : pitch;
  const cd = screenMode ? 6.4 + Math.sin(t * 0.1) * 0.7 : dist;
  camera.position.set(Math.sin(yaw) * Math.cos(cy) * cd, Math.sin(cy) * cd + 0.4, Math.cos(yaw) * Math.cos(cy) * cd);
  camera.lookAt(0, 0.1, 0);

  causticsMat.uniforms.uTime.value = t;
  rays.forEach((r, i) => { r.material.opacity = (sim.light ? 0.055 : 0.008) + Math.sin(t * 1.3 + i) * 0.012; });

  aquascape.update(t);
  equipment.update(t, dt);

  for (let i = food.length - 1; i >= 0; i--) {
    const f = food[i];
    f.mesh.position.y -= f.vel * dt * 2;
    if (f.mesh.position.y < -1.4) { scene.remove(f.mesh); food.splice(i, 1); }
  }

  // tetras school; angels patrol a home; platies wander
  center.set(0, 0, 0);
  let nT = 0;
  for (const f of fishes) if (f.kind === 'tetra') { center.add(f.g.position); nT++; }
  if (nT) center.divideScalar(nT);
  const lowO2 = sim.o2 < 6, stressed = sim.nh3 > 0.15;
  for (const f of fishes) {
    const p = f.g.position;
    if (f.kind === 'tetra') {
      tmp.copy(center).sub(p).multiplyScalar(0.30);
    } else if (f.kind === 'angel') {
      if (!f.home) f.home = new THREE.Vector3((rand() - 0.5) * 1.6, 0.3, (rand() - 0.5) * 0.8);
      tmp.copy(f.home).sub(p).multiplyScalar(0.25);
      if (tmp.length() < 0.3) f.home.set((rand() - 0.5) * 2.2, 0.1 + rand() * 0.6, (rand() - 0.5) * 1.2);
    } else {
      tmp.set(Math.sin(t * 0.4 + f.phase) * 0.8, 0, Math.cos(t * 0.33 + f.phase * 1.3) * 0.5);
    }
    tmp.x += Math.sin(t * 0.5 + f.phase) * 0.18;
    tmp.z += Math.cos(t * 0.42 + f.phase * 1.7) * 0.18;
    tmp.y += Math.sin(t * 0.6 + f.phase * 2.0) * 0.08;
    if (food.length && f.kind !== 'angel') {
      let best = null; let bd = 9;
      for (const fd of food) { const d = fd.mesh.position.distanceToSquared(p); if (d < bd) { bd = d; best = fd.mesh.position; } }
      if (best) tmp.copy(best).sub(p).multiplyScalar(1.6);
    }
    if (lowO2) tmp.y += (1.1 - p.y) * 2.0;
    // burst-and-coast: short tail bursts, long slow glides (like real fish)
    f.burstT -= dt;
    if (f.burstT <= 0) {
      if (f.mode > 1) { f.mode = 0.3; f.burstT = 1.4 + Math.random() * 2.2; }
      else { f.mode = 1.5; f.burstT = 0.7 + Math.random() * 1.0; }
    }
    f.throttle += ((f.mode > 1 ? 1 : 0.35) - f.throttle) * Math.min(1, dt * (f.mode > 1 ? 3 : 1.2));
    const sp = f.cruise * f.throttle * (stressed ? 1.7 : 1) * (lowO2 ? 0.7 : 1);
    // steer at limited turn rate toward desired velocity (units/sec — slow!)
    const px = f.vel.x, pz = f.vel.z;
    tmp.normalize().multiplyScalar(Math.max(sp, 0.03));
    f.vel.lerp(tmp, f.turn);
    for (const o of fishes) {
      if (o === f) continue;
      const d = p.distanceTo(o.g.position);
      if (d < 0.35 && d > 0.001) {
        tmp.copy(p).sub(o.g.position).normalize().multiplyScalar((0.35 - d) * 0.6 * dt * 60 * 0.016);
        f.vel.add(tmp);
      }
    }
    p.addScaledVector(f.vel, dt);
    const bx = TANK.w / 2 - 0.35, by = TANK.h / 2 - 0.3, bz = TANK.d / 2 - 0.3;
    if (p.x > bx || p.x < -bx) f.vel.x *= -1;
    if (p.y > by || p.y < fishFloorY) f.vel.y *= -1;
    if (p.z > bz || p.z < -bz) f.vel.z *= -1;
    p.x = THREE.MathUtils.clamp(p.x, -bx, bx);
    p.y = THREE.MathUtils.clamp(p.y, fishFloorY, by);
    p.z = THREE.MathUtils.clamp(p.z, -bz, bz);
    // face travel dir + bank (roll) into turns
    const turnAngle = px * f.vel.z - pz * f.vel.x;
    const targetBank = THREE.MathUtils.clamp(-turnAngle * 40, -0.5, 0.5);
    f.bank += (targetBank - f.bank) * Math.min(1, dt * 4);
    if (f.vel.lengthSq() > 0.0004) {
      const look = tmp.copy(p).add(f.vel);
      f.g.lookAt(look);
      f.g.rotateZ(f.bank);
    }
    // slow burst-and-coast stroke: the body wave now matches the lazy travel speed
    const beat = 0.85 + f.throttle * 1.9;
    if (f.tail) f.tail.rotation.y = Math.PI / 2 + Math.sin(t * beat + f.phase) * (0.14 + f.throttle * 0.26);
    if (f.shaders) for (const sh of f.shaders) {
      sh.uniforms.uSwimPh.value = t * beat + f.phase;
      sh.uniforms.uSwimAmp.value = (0.16 + f.throttle * 0.55) * (f.swimAmp || 1);
    }
    if (f.pecs) for (const pc of f.pecs) {
      pc.mesh.rotation.y = pc.base + Math.sin(t * 2.6 + f.phase + (pc.side > 0 ? 0 : 1.1)) * 0.13 * (0.4 + f.throttle);
    }
    if (f.stripe) f.stripe.material.color.setHex(stressed ? 0x1a5a6e : 0x2fd8ff);
  }

  const rate = sim.air ? 1 : 0.15;
  const arr = bubGeo.attributes.position;
  for (let i = 0; i < NB; i++) {
    const y = arr.getY(i) + dt * (0.7 + (i % 5) * 0.12) * rate;
    if (y > 1.5) resetBubble(i, false);
    else arr.setY(i, y);
    arr.setX(i, arr.getX(i) + Math.sin(t * 3 + i) * 0.0008);
  }
  arr.needsUpdate = true;

  renderer.render(scene, camera);
}
window.__tanksimStarted = true;
{
  const l = document.getElementById('loader');
  if (l) l.style.display = 'none';
  const e = document.getElementById('err');
  if (e) { e.style.display = 'none'; e.textContent = ''; }
}
animate();

addEventListener('resize', () => {
  camera.aspect = innerWidth / innerHeight;
  camera.updateProjectionMatrix();
  renderer.setSize(innerWidth, innerHeight);
});
