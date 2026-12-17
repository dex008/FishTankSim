// Tank presets, tank-record schema and local persistence for the tank library.
// Scene units = decimetres (0.1 m), so gross litres = w * h * d.
import { PLANT_CARE } from './aquascape.js';

export const LIBRARY_KEY = 'tanksim.library.v1';
export const LIBRARY_VERSION = 1;

// w = width (x), h = height (y), d = depth (z). All values are in scene units (dm).
export const TANK_PRESETS = {
  nano: {
    id: 'nano', label: 'Nano cube', category: 'Nano',
    dims: { w: 2.5, h: 3.0, d: 2.5 },
    lightModel: 'nanoClip', lightDim: 80, substrate: 'natural', filterType: 'hob', co2System: 'none',
    fish: { tetra: 4, platy: 1 },
    note: 'Compact 25 cm cube for small schooling fish and shrimp.'
  },
  mini: {
    id: 'mini', label: 'Mini', category: 'Mini',
    dims: { w: 3.5, h: 3.0, d: 2.5 },
    lightModel: 'nanoClip', lightDim: 85, substrate: 'natural', filterType: 'hob', co2System: 'none',
    fish: { tetra: 5, platy: 1 },
    note: 'Narrow 35 cm footprint — easy on a desk, still room for a small group.'
  },
  stream: {
    id: 'stream', label: 'Shallow stream', category: 'Shallow stream',
    dims: { w: 6.0, h: 2.0, d: 3.0 },
    lightModel: 'slimLed', lightDim: 85, substrate: 'gravel', filterType: 'hob', co2System: 'none',
    fish: { tetra: 8, platy: 2 },
    note: 'Low, wide 60 cm river-style tank; strong light at only 20 cm depth.'
  },
  standard30: {
    id: 'standard30', label: 'Normal 30 L', category: 'Normal',
    dims: { w: 4.0, h: 3.0, d: 2.5 },
    lightModel: 'slimLed', lightDim: 85, substrate: 'natural', filterType: 'hob', co2System: 'none',
    fish: { tetra: 6, platy: 2 },
    note: '40 × 25 × 30 cm starter planted tank.'
  },
  standard40: {
    id: 'standard40', label: 'Normal 40 L', category: 'Normal',
    dims: { w: 4.5, h: 3.0, d: 3.0 },
    lightModel: 'fullSpectrum', lightDim: 80, substrate: 'natural', filterType: 'hob', co2System: 'pressurized',
    fish: { tetra: 8, platy: 3, angel: 2 },
    note: '45 × 30 × 30 cm community planted tank (the original layout).'
  },
  standard45: {
    id: 'standard45', label: 'Normal 45 L', category: 'Normal',
    dims: { w: 5.0, h: 3.0, d: 3.0 },
    lightModel: 'fullSpectrum', lightDim: 80, substrate: 'soil', filterType: 'hobCanister', co2System: 'pressurized',
    fish: { tetra: 8, platy: 2, angel: 2 },
    note: '50 × 30 × 30 cm planted tank with aqua soil.'
  },
  standard60: {
    id: 'standard60', label: 'Normal 60 L', category: 'Normal',
    dims: { w: 6.0, h: 3.5, d: 3.0 },
    lightModel: 'pendant', lightDim: 75, substrate: 'soil', filterType: 'canister', co2System: 'pressurized',
    fish: { tetra: 10, platy: 3, angel: 2 },
    note: '60 × 30 × 35 cm community tank with a pendant light.'
  },
  standard90: {
    id: 'standard90', label: 'Normal 90 L', category: 'Normal',
    dims: { w: 6.0, h: 3.8, d: 4.0 },
    lightModel: 'twinBar', lightDim: 75, substrate: 'soil', filterType: 'canister', co2System: 'pressurized',
    fish: { tetra: 12, platy: 4, angel: 2 },
    note: '60 × 40 × 38 cm larger community tank.'
  }
};

export const TANK_PRESET_LIST = Object.values(TANK_PRESETS);

export function tankVolumes(preset) {
  const gross = preset.dims.w * preset.dims.h * preset.dims.d;
  return { gross, water: Math.round(gross * 0.9) };
}

export function presetSummary(preset) {
  const v = tankVolumes(preset);
  const d = preset.dims;
  return `${Math.round(d.w * 10)}×${Math.round(d.d * 10)}×${Math.round(d.h * 10)} cm · ${v.water} L water`;
}

export function fishCount(record) {
  return Object.values(record.fish || {}).reduce((a, b) => a + (Number(b) || 0), 0);
}

export function newTankId() {
  return 't' + Date.now().toString(36) + Math.random().toString(36).slice(2, 7);
}

function defaultPlantHealth() {
  return Object.fromEntries(Object.keys(PLANT_CARE).map((k) => [k, 0.85]));
}

function defaultSim(preset, opts = {}) {
  return {
    temp: 25.2, ph: 7.0, o2: 7.6, co2: 3.0, nh3: 0, no2: 0, no3: 5,
    light: true,
    lightModel: opts.lightModel || preset.lightModel,
    lightDim: Math.max(0, Math.min(100, Number.isFinite(opts.lightDim) ? opts.lightDim : preset.lightDim)),
    filter: true,
    filterType: opts.filterType || preset.filterType,
    air: true,
    co2On: false,
    co2System: opts.co2System || preset.co2System,
    fert: 0, rootTabs: 0.3, foodClock: 0,
    substrate: opts.substrate || preset.substrate
  };
}

export function createTankRecord(presetId, opts = {}) {
  const preset = TANK_PRESETS[presetId] || TANK_PRESETS.standard40;
  const now = Date.now();
  const record = {
    id: newTankId(),
    name: (opts.name || '').trim() || preset.label,
    presetId: preset.id,
    createdAt: now,
    updatedAt: now,
    layoutSeed: 7,
    fish: { ...preset.fish },
    sim: defaultSim(preset, opts),
    plantHealth: defaultPlantHealth()
  };
  if (record.sim.co2System === 'none') record.sim.co2On = false;
  return record;
}

export function normalizeTankRecord(raw) {
  if (!raw || typeof raw !== 'object') return null;
  const preset = TANK_PRESETS[raw.presetId] || TANK_PRESETS.standard40;
  const base = createTankRecord(preset.id, { name: raw.name || preset.label });
  const rec = {
    id: typeof raw.id === 'string' && raw.id ? raw.id : base.id,
    name: typeof raw.name === 'string' && raw.name.trim() ? raw.name.trim().slice(0, 48) : preset.label,
    presetId: preset.id,
    createdAt: Number(raw.createdAt) || base.createdAt,
    updatedAt: Number(raw.updatedAt) || base.updatedAt,
    layoutSeed: Number(raw.layoutSeed) || 7,
    fish: { ...base.fish },
    sim: { ...base.sim, ...(raw.sim && typeof raw.sim === 'object' ? raw.sim : {}) },
    plantHealth: { ...base.plantHealth }
  };
  // Numeric sanity and enum fallbacks.
  for (const k of ['temp', 'ph', 'o2', 'co2', 'nh3', 'no2', 'no3', 'fert', 'rootTabs', 'foodClock', 'lightDim']) {
    const fallback = base.sim[k];
    rec.sim[k] = Number.isFinite(Number(rec.sim[k])) ? Number(rec.sim[k]) : fallback;
  }
  rec.sim.lightDim = Math.max(0, Math.min(100, rec.sim.lightDim));
  for (const k of ['light', 'filter', 'air', 'co2On']) rec.sim[k] = !!rec.sim[k];
  if (!TANK_PRESETS[rec.presetId]) rec.presetId = 'standard40';
  if (rec.sim.co2System === 'none') rec.sim.co2On = false;
  if (raw.fish && typeof raw.fish === 'object') {
    for (const kind of ['tetra', 'platy', 'angel']) {
      const n = Number(raw.fish[kind]);
      rec.fish[kind] = Number.isFinite(n) ? Math.max(0, Math.min(40, Math.round(n))) : 0;
    }
  }
  if (raw.plantHealth && typeof raw.plantHealth === 'object') {
    for (const kind of Object.keys(PLANT_CARE)) {
      const v = Number(raw.plantHealth[kind]);
      if (Number.isFinite(v)) rec.plantHealth[kind] = Math.max(0, Math.min(1, v));
    }
  }
  return rec;
}

export function cloneTankRecord(record) {
  const copy = JSON.parse(JSON.stringify(record));
  copy.id = newTankId();
  copy.name = (record.name + ' copy').slice(0, 48);
  copy.createdAt = copy.updatedAt = Date.now();
  return normalizeTankRecord(copy);
}

export function defaultLibrary() {
  const first = createTankRecord('standard40', { name: 'My 40 L planted tank' });
  return { version: LIBRARY_VERSION, activeTankId: first.id, tanks: [first] };
}

export function normalizeLibrary(raw) {
  if (!raw || typeof raw !== 'object' || !Array.isArray(raw.tanks)) return defaultLibrary();
  const tanks = raw.tanks.map(normalizeTankRecord).filter(Boolean);
  if (!tanks.length) return defaultLibrary();
  const activeTankId = tanks.some((t) => t.id === raw.activeTankId) ? raw.activeTankId : tanks[0].id;
  return { version: LIBRARY_VERSION, activeTankId, tanks };
}

export function loadLibrary() {
  try {
    const raw = JSON.parse(localStorage.getItem(LIBRARY_KEY) || 'null');
    if (raw) return normalizeLibrary(raw);
  } catch (e) {
    console.warn('[tanksim] could not read tank library, starting fresh', e);
  }
  return defaultLibrary();
}

export function saveLibrary(lib) {
  try {
    localStorage.setItem(LIBRARY_KEY, JSON.stringify(lib));
    return true;
  } catch (e) {
    console.warn('[tanksim] could not save tank library', e);
    return false;
  }
}

// ---------- portable backup / restore ----------
export const BACKUP_FORMAT = 'fishtanksim-backup';
export const BACKUP_VERSION = 1;

export function makeBackup(lib, appVersion = '0.2.2') {
  return {
    format: BACKUP_FORMAT,
    backupVersion: BACKUP_VERSION,
    appVersion,
    exportedAt: new Date().toISOString(),
    library: normalizeLibrary(lib)
  };
}

// Strict-ish reader: a file must carry our magic format and at least one
// recognised tank preset. Other fields are merged with defaults by
// normalizeLibrary, so backups stay compatible across small schema additions.
export function parseBackupText(text) {
  if (typeof text !== 'string' || !text.trim()) throw new Error('No backup text provided.');
  let data;
  try { data = JSON.parse(text); } catch (e) { throw new Error('That is not valid JSON.'); }
  if (!data || typeof data !== 'object' || data.format !== BACKUP_FORMAT) {
    throw new Error('This is not a FishTankSim backup file.');
  }
  const bv = Number(data.backupVersion) || 0;
  if (bv < 1) throw new Error('Backup version is missing or unsupported.');
  if (bv > BACKUP_VERSION) throw new Error('This backup was made with a newer FishTankSim version.');
  const rawLib = data.library;
  if (!rawLib || typeof rawLib !== 'object' || !Array.isArray(rawLib.tanks)) {
    throw new Error('The backup does not contain a tank library.');
  }
  const valid = rawLib.tanks.filter((t) => t && typeof t === 'object' && TANK_PRESETS[t.presetId]);
  if (!valid.length) throw new Error('The backup contains no valid tanks.');
  const library = normalizeLibrary({ ...rawLib, tanks: valid });
  // Two records with the same id would share a cached scene; make ids unique.
  const seen = new Set();
  for (const t of library.tanks) {
    if (seen.has(t.id)) t.id = newTankId();
    seen.add(t.id);
  }
  if (!library.tanks.some((t) => t.id === library.activeTankId)) library.activeTankId = library.tanks[0].id;
  return {
    library,
    exportedAt: data.exportedAt || null,
    appVersion: data.appVersion || null,
    backupVersion: bv,
    originalTankCount: rawLib.tanks.length,
    skippedTankCount: rawLib.tanks.length - valid.length
  };
}
