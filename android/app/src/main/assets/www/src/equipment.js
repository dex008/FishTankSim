// TankSim equipment: selectable filters and CO2 systems, built from primitives.
import * as THREE from 'three';

export const FILTERS = {
  hob: {
    label: 'Hang-on filter (HOB)',
    short: 'Hang-on',
    flow: 300, bio: 0.55, mech: 0.62, power: 5,
    note: 'Cheap and easy. Medium biological capacity.'
  },
  hobCanister: {
    label: 'Hang-on canister filter',
    short: 'HOB canister',
    flow: 420, bio: 0.78, mech: 0.78, power: 8,
    note: 'Bigger media trays hanging on the rim. Good all-rounder.'
  },
  canister: {
    label: 'Canister filter',
    short: 'Canister',
    flow: 600, bio: 1.0, mech: 0.92, power: 12,
    note: 'Best biological filtration and the strongest flow.'
  },
  filterBox: {
    label: 'Filter box',
    short: 'Filter box',
    flow: 350, bio: 0.62, mech: 0.72, power: 6,
    note: 'Hidden internal box. Quiet, modest flow.'
  },
  fishToilet: {
    label: 'Fish toilet',
    short: 'Fish toilet',
    flow: 280, bio: 0.45, mech: 0.95, power: 6,
    note: 'Internal waste-trap filter. Great mechanical pickup, weak bio.'
  }
};

export const CO2_SYSTEMS = {
  none: { label: 'None', target: 0, note: 'No CO₂ injection installed.' },
  diy: { label: 'DIY yeast + piping', target: 15, note: 'Yeast bottle → CO₂ tubing → diffuser. Cheap, less stable.' },
  pressurized: { label: 'Pressurised + diffuser', target: 28, note: 'Cylinder + regulator → CO₂ piping → ceramic diffuser.' }
};

const M = {
  dark: new THREE.MeshStandardMaterial({ color: 0x11161a, roughness: 0.5, metalness: 0.15 }),
  charcoal: new THREE.MeshStandardMaterial({ color: 0x1b2228, roughness: 0.62, metalness: 0.05 }),
  white: new THREE.MeshStandardMaterial({ color: 0xd9ddd8, roughness: 0.48, metalness: 0.0 }),
  light: new THREE.MeshStandardMaterial({ color: 0xaeb7bb, roughness: 0.42, metalness: 0.1 }),
  steel: new THREE.MeshStandardMaterial({ color: 0xa9b4b9, roughness: 0.2, metalness: 0.85 }),
  clear: new THREE.MeshPhysicalMaterial({ color: 0xd5f4fb, transparent: true, opacity: 0.22, roughness: 0.08, metalness: 0, depthWrite: false }),
  clearBlue: new THREE.MeshPhysicalMaterial({ color: 0xa5d8ec, transparent: true, opacity: 0.28, roughness: 0.08, metalness: 0, depthWrite: false }),
  tubeGreen: new THREE.MeshStandardMaterial({ color: 0x4fa98f, transparent: true, opacity: 0.72, roughness: 0.35, depthWrite: false }),
  tubeYellow: new THREE.MeshStandardMaterial({ color: 0xd9cf91, transparent: true, opacity: 0.7, roughness: 0.38, depthWrite: false }),
  ceramic: new THREE.MeshStandardMaterial({ color: 0xebebe3, roughness: 0.95 }),
  water: new THREE.MeshBasicMaterial({ color: 0x9fe4ff, transparent: true, opacity: 0.25, depthWrite: false, side: THREE.DoubleSide })
};

function cast(obj) {
  obj.castShadow = true;
  obj.receiveShadow = true;
  return obj;
}
function box(w, h, d, mat) { return cast(new THREE.Mesh(new THREE.BoxGeometry(w, h, d), mat)); }
function cyl(rt, rb, h, mat, seg = 12) { return cast(new THREE.Mesh(new THREE.CylinderGeometry(rt, rb, h, seg), mat)); }
function place(obj, x, y, z) { obj.position.set(x, y, z); return obj; }
function pipe(points, radius, mat, radial = 7, segments = 28) {
  const curve = new THREE.CatmullRomCurve3(points.map((p) => new THREE.Vector3(p[0], p[1], p[2])));
  const m = new THREE.Mesh(new THREE.TubeGeometry(curve, segments, radius, radial, false), mat);
  m.castShadow = true;
  m.receiveShadow = true;
  return m;
}

function buildHob() {
  const g = new THREE.Group();
  const body = box(0.56, 0.36, 0.20, M.dark);
  body.position.set(-1.02, 1.68, -1.32);
  g.add(body);
  const lid = box(0.585, 0.04, 0.215, M.charcoal);
  lid.position.set(-1.02, 1.88, -1.32);
  g.add(lid);
  const label = box(0.30, 0.07, 0.012, M.light);
  label.position.set(-1.02, 1.70, -1.214);
  g.add(label);
  // intake tube + strainer
  g.add(place(cyl(0.026, 0.026, 2.62, M.dark, 10), -0.78, 0.18, -1.20));
  g.add(place(cyl(0.052, 0.052, 0.24, M.charcoal, 12), -0.78, -1.20, -1.20));
  // outlet lip
  const lip = box(0.34, 0.055, 0.142, M.dark);
  lip.position.set(-1.30, 1.47, -1.14);
  g.add(lip);
  return g;
}

function buildHobCanister() {
  const g = new THREE.Group();
  // clear body with two media baskets visible inside
  const shell = box(0.56, 0.46, 0.23, M.clear);
  shell.position.set(-1.02, 1.68, -1.33); g.add(shell);
  const back = box(0.56, 0.46, 0.035, M.dark);
  back.position.set(-1.02, 1.68, -1.43); g.add(back);
  const capTop = box(0.59, 0.045, 0.25, M.charcoal); capTop.position.set(-1.02, 1.92, -1.33); g.add(capTop);
  const capBot = box(0.56, 0.035, 0.24, M.dark); capBot.position.set(-1.02, 1.45, -1.33); g.add(capBot);
  for (let i = 0; i < 2; i++) {
    const tray = box(0.42, 0.15, 0.16, i === 0 ? M.white : M.light);
    tray.position.set(-1.02, 1.58 + i * 0.19, -1.32); g.add(tray);
    const rim = box(0.46, 0.022, 0.19, M.charcoal); rim.position.set(-1.02, 1.67 + i * 0.19, -1.32); g.add(rim);
  }
  g.add(place(cyl(0.027, 0.027, 2.55, M.dark, 10), -0.76, 0.20, -1.20));
  g.add(place(cyl(0.052, 0.052, 0.24, M.charcoal, 12), -0.76, -1.18, -1.20));
  const lip = box(0.34, 0.055, 0.142, M.dark);
  lip.position.set(-1.30, 1.44, -1.14); g.add(lip);
  return g;
}

function buildFilterBox() {
  const g = new THREE.Group();
  const body = box(0.28, 0.68, 0.19, M.dark); body.position.set(1.72, -0.83, -1.15); g.add(body);
  const lid = box(0.31, 0.055, 0.215, M.charcoal); lid.position.set(1.72, -0.46, -1.15); g.add(lid);
  // intake slots on the front face
  for (let i = 0; i < 4; i++) {
    const slot = box(0.19, 0.014, 0.012, M.light);
    slot.position.set(1.72, -1.02 + i * 0.11, -1.047); g.add(slot);
  }
  // pump head and outlet nozzle
  const head = box(0.18, 0.11, 0.15, M.charcoal); head.position.set(1.43, -0.50, -1.13); g.add(head);
  const nozzle = box(0.22, 0.06, 0.10, M.dark); nozzle.position.set(1.25, -0.50, -1.08); g.add(nozzle);
  return g;
}

function buildFishToilet() {
  const g = new THREE.Group();
  const body = box(0.30, 0.46, 0.20, M.white); body.position.set(-1.95, -1.08, -1.10); g.add(body);
  const top = box(0.33, 0.05, 0.23, M.charcoal); top.position.set(-1.95, -0.83, -1.10); g.add(top);
  const bowl = cyl(0.10, 0.12, 0.045, M.charcoal, 18); bowl.position.set(-1.95, -0.795, -1.10); g.add(bowl);
  for (let i = 0; i < 4; i++) {
    const slot = box(0.20, 0.016, 0.012, M.charcoal);
    slot.position.set(-1.95, -1.22 + i * 0.09, -0.997); g.add(slot);
  }
  const outlet = box(0.11, 0.055, 0.12, M.light); outlet.position.set(-1.78, -0.86, -1.08); g.add(outlet);
  return g;
}

function buildCanister() {
  const g = new THREE.Group();
  // external canister on the right of the tank
  const body = cyl(0.16, 0.16, 0.54, M.charcoal, 18); body.position.set(2.72, -1.22, -0.25); g.add(body);
  const lid = cyl(0.18, 0.18, 0.055, M.dark, 20); lid.position.set(2.72, -0.94, -0.25); g.add(lid);
  const foot = cyl(0.175, 0.175, 0.035, M.dark, 20); foot.position.set(2.72, -1.51, -0.25); g.add(foot);
  for (let i = 0; i < 2; i++) {
    const handle = box(0.05, 0.03, 0.15, M.dark); handle.position.set(2.60 + i * 0.24, -0.92, -0.25); g.add(handle);
  }
  // hoses from canister to the rim
  g.add(pipe([[2.65, -0.95, -0.27], [2.52, -0.2, -0.5], [2.2, 1.0, -1.0], [2.04, 1.62, -1.16], [2.05, 1.45, -1.18]], 0.022, M.charcoal));
  g.add(pipe([[2.79, -0.95, -0.22], [2.66, -0.25, -0.42], [2.25, 0.95, -0.90], [2.10, 1.62, -1.04], [2.11, 1.38, -1.05]], 0.018, M.charcoal));
  // in-tank lily pipes
  const intake = pipe([[2.02, 1.55, -1.12], [2.02, 0.7, -1.12], [2.02, -0.4, -1.12], [2.02, -1.0, -1.12]], 0.024, M.clearBlue, 8, 18);
  g.add(intake);
  g.add(place(cyl(0.05, 0.05, 0.16, M.dark, 12), 2.02, -1.12, -1.12));
  const outlet = pipe([[2.18, 1.55, -1.02], [2.18, 1.25, -1.02], [2.18, 1.1, -1.02], [2.18, 1.08, -0.86]], 0.022, M.clearBlue, 8, 16);
  g.add(outlet);
  const flare = cyl(0.045, 0.026, 0.11, M.clearBlue, 12);
  flare.rotation.x = Math.PI / 2;
  flare.position.set(2.18, 1.07, -0.79); g.add(flare);
  return g;
}

function buildCo2System(kind, surfaceY) {
  const g = new THREE.Group();
  const tubeMat = kind === 'diy' ? M.tubeYellow : M.tubeGreen;
  const diffuserMat = kind === 'diy' ? M.light : M.ceramic;
  const baseY = surfaceY == null ? -1.27 : surfaceY;
  // CO2 piping down the back glass to a ceramic diffuser sitting on the bed
  g.add(pipe([[1.96, 1.62, -1.28], [1.96, 0.8, -1.18], [1.96, -0.1, -1.08], [1.92, baseY + 0.28, -1.0], [1.88, baseY + 0.07, -0.96]], 0.012, tubeMat, 6, 26));
  const diffuser = cyl(0.055, 0.060, 0.11, diffuserMat, 16);
  diffuser.position.set(1.88, baseY + 0.095, -0.96); g.add(diffuser);
  const base = cyl(0.075, 0.075, 0.025, M.dark, 14);
  base.position.set(1.88, baseY + 0.0125, -0.96); g.add(base);
  // small check valve / fitting at the top
  const valve = cyl(0.026, 0.026, 0.09, kind === 'diy' ? M.tubeYellow : M.steel, 10);
  valve.position.set(1.96, 1.68, -1.28); g.add(valve);
  return g;
}

export function createEquipment(scene, TANK, opts = {}) {
  const root = new THREE.Group();
  root.name = 'equipment';
  scene.add(root);
  const surfaceAt = typeof opts.heightAt === 'function'
    ? opts.heightAt
    : () => (-TANK.h / 2 + 0.20);
  const co2SurfaceY = surfaceAt(1.88, -0.96);

  const filterGroups = {
    hob: buildHob(),
    hobCanister: buildHobCanister(),
    canister: buildCanister(),
    filterBox: buildFilterBox(),
    fishToilet: buildFishToilet()
  };
  const co2Groups = {
    none: new THREE.Group(),
    diy: buildCo2System('diy', co2SurfaceY),
    pressurized: buildCo2System('pressurized', co2SurfaceY)
  };
  for (const g of [...Object.values(filterGroups), ...Object.values(co2Groups)]) root.add(g);
  for (const k of Object.keys(filterGroups)) filterGroups[k].visible = false;
  for (const k of Object.keys(co2Groups)) co2Groups[k].visible = false;

  // CO2 microbubbles from the diffuser
  const NB = 70;
  const bubbleGeo = new THREE.BufferGeometry();
  const bubblePos = new Float32Array(NB * 3);
  const bubbleSeed = new Float32Array(NB * 3);
  const diffPos = new THREE.Vector3(1.88, co2SurfaceY + 0.16, -0.96);
  for (let i = 0; i < NB; i++) {
    bubbleSeed[i * 3] = (Math.random() - 0.5) * 0.11;
    bubbleSeed[i * 3 + 1] = Math.random();
    bubbleSeed[i * 3 + 2] = (Math.random() - 0.5) * 0.11;
    bubblePos[i * 3] = diffPos.x + bubbleSeed[i * 3];
    bubblePos[i * 3 + 1] = diffPos.y + Math.random() * 0.4;
    bubblePos[i * 3 + 2] = diffPos.z + bubbleSeed[i * 3 + 2];
  }
  bubbleGeo.setAttribute('position', new THREE.BufferAttribute(bubblePos, 3));
  const bubbles = new THREE.Points(bubbleGeo, new THREE.PointsMaterial({
    color: 0xcff7ff, size: 0.022, transparent: true, opacity: 0.62, depthWrite: false
  }));
  bubbles.visible = false;
  root.add(bubbles);

  let filter = 'hob';
  let co2System = 'pressurized';
  let co2Active = false;

  const api = {
    filterGroups, co2Groups, bubbles, diffuserPos: diffPos,
    setFilter(kind) {
      if (!filterGroups[kind]) return filter;
      for (const k of Object.keys(filterGroups)) filterGroups[k].visible = (k === kind);
      filter = kind;
      return filter;
    },
    setCo2System(kind) {
      if (!co2Groups[kind]) return co2System;
      for (const k of Object.keys(co2Groups)) co2Groups[k].visible = (k === kind);
      co2System = kind;
      return co2System;
    },
    setCo2Active(active) {
      co2Active = !!active && co2System !== 'none';
      bubbles.visible = co2Active;
    },
    update(t, dt) {
      if (!co2Active) return;
      const arr = bubbleGeo.attributes.position;
      for (let i = 0; i < NB; i++) {
        let y = arr.getY(i) + dt * (0.20 + (i % 7) * 0.035);
        if (y > 1.35) y = diffPos.y + Math.random() * 0.1;
        arr.setY(i, y);
        arr.setX(i, diffPos.x + bubbleSeed[i * 3] * (1 + (y - diffPos.y) * 1.6) + Math.sin(t * 2.2 + i) * 0.008);
        arr.setZ(i, diffPos.z + bubbleSeed[i * 3 + 2] * (1 + (y - diffPos.y) * 1.4));
      }
      arr.needsUpdate = true;
    }
  };
  api.setFilter('hob');
  api.setCo2System('pressurized');
  return api;
}
