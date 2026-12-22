class_name TSData
extends RefCounted

# Static catalogs and tank presets ported 1:1 from the Three.js TankSim v0.2.3
# (src/tanks.js, src/lighting.js, src/substrate.js, src/equipment.js, src/aquascape.js).

const APP_VERSION := "0.2.3"
const LIBRARY_VERSION := 1
const BACKUP_FORMAT := "fishtanksim-backup"
const BACKUP_VERSION := 1
const REF_TANK := Vector3(4.5, 3.0, 3.0)
const DEFAULT_PRESET := "standard40"

const MOLLY_CATALOG := [
	"calico_round", "dalmatian_veil", "sakura_veil", "lemonhead_round",
	"dalmatian_lyre", "sakura_round", "lemonhead_veil", "dalmatian_round",
	"lemonhead_lyre", "sakura_lyre", "dalmatian_classic"
]
const MOLLY_SIZE_MIN := 0.50
const MOLLY_SIZE_MAX := 0.70
const FISH_ORDER := ["angel", "platy", "tetra"]
const FOOD_ORDER := ["flake", "pellet", "wafer", "bloodworm", "earthworm", "mosquito", "daphnia", "brine_shrimp"]
const FOODS := {
	"flake": {"label": "Tropical flakes", "color": Color(0.92, 0.42, 0.16), "bites": 1, "eat_time": 0.36, "sink": 0.055, "life": 14.0},
	"pellet": {"label": "Sinking pellets", "color": Color(0.64, 0.42, 0.18), "bites": 2, "eat_time": 0.64, "sink": 0.22, "life": 18.0},
	"wafer": {"label": "Algae wafer", "color": Color(0.32, 0.43, 0.16), "bites": 4, "eat_time": 1.70, "sink": 0.075, "life": 28.0},
	"bloodworm": {"label": "Bloodworms", "color": Color(0.68, 0.12, 0.10), "bites": 1, "eat_time": 0.46, "sink": 0.085, "life": 14.0},
	"earthworm": {"label": "Chopped earthworm", "color": Color(0.56, 0.28, 0.20), "bites": 2, "eat_time": 0.78, "sink": 0.13, "life": 16.0},
	"mosquito": {"label": "Mosquito larvae", "color": Color(0.24, 0.18, 0.10), "bites": 1, "eat_time": 0.34, "sink": 0.070, "life": 12.0},
	"daphnia": {"label": "Daphnia", "color": Color(0.82, 0.56, 0.24), "bites": 1, "eat_time": 0.30, "sink": 0.060, "life": 10.0},
	"brine_shrimp": {"label": "Brine shrimp", "color": Color(0.90, 0.55, 0.38), "bites": 1, "eat_time": 0.30, "sink": 0.075, "life": 10.0}
}
const INDIVIDUAL_STAGES := ["fry", "juvenile", "subadult", "adult"]
const STAGE_WEIGHT := {"fry": 0.18, "juvenile": 0.45, "subadult": 0.76, "adult": 1.0}
const STAGE_MATURITY := {"fry": 0.0, "juvenile": 0.45, "subadult": 0.80, "adult": 1.0}
const STAGE_SPEED := {"fry": 0.32, "juvenile": 0.64, "subadult": 0.86, "adult": 1.0}
const STAGE_AGE_DAYS := {"fry": 0.8, "juvenile": 4.5, "subadult": 9.0, "adult": 30.0}
const TIME_SPEEDS := [0.0166666667, 0.0208333333, 0.0416666667, 0.25]  # simulated days per real second; max = 6h/s
const TIME_SPEED_LABELS := ["1m=1d", "1s=30m", "1s=60m", "1s=6h"]
const TIME_SPEED_NOTES := [
	"1 real minute = 1 simulated day (slowest, safest for breeding)",
	"1 real second = 30 simulated minutes (1 day per 48 s)",
	"1 real second = 60 simulated minutes = 1 hour (1 day per 24 s)",
	"1 real second = 6 simulated hours (1 day per 4 s) — MAXIMUM speed"
]
const FOOD_EFFECTS := {
	"flake": {"color": 0.040, "growth": 0.020, "satiety": 0.45},
	"pellet": {"color": 0.015, "growth": 0.060, "satiety": 0.60},
	"wafer": {"color": 0.010, "growth": 0.035, "satiety": 0.85},
	"bloodworm": {"color": 0.060, "growth": 0.050, "satiety": 0.55},
	"earthworm": {"color": 0.030, "growth": 0.080, "satiety": 0.75},
	"mosquito": {"color": 0.045, "growth": 0.040, "satiety": 0.45},
	"daphnia": {"color": 0.055, "growth": 0.035, "satiety": 0.40},
	"brine_shrimp": {"color": 0.065, "growth": 0.030, "satiety": 0.40}
}
const STARTER_ARCHETYPES := [
	{"stage": "adult", "sex": "F", "length": 0.64}, {"stage": "adult", "sex": "M", "length": 0.60},
	{"stage": "adult", "sex": "F", "length": 0.62}, {"stage": "adult", "sex": "F", "length": 0.60},
	{"stage": "adult", "sex": "F", "length": 0.60}, {"stage": "adult", "sex": "F", "length": 0.58},
	{"stage": "subadult", "sex": "F", "length": 0.43}, {"stage": "subadult", "sex": "F", "length": 0.44},
	{"stage": "juvenile", "sex": "F", "length": 0.27}, {"stage": "juvenile", "sex": "F", "length": 0.30},
	{"stage": "juvenile", "sex": "F", "length": 0.29}, {"stage": "fry", "sex": "F", "length": 0.165},
	{"stage": "fry", "sex": "F", "length": 0.18}
]

const TANK_PRESET_ORDER := [
	"nano", "mini", "stream", "standard30", "standard40", "standard45",
	"standard60", "standard90", "iwagumi60", "jungle60", "dutch60", "biotope45"
]
const AQUASCAPE_ORDER := ["classic", "iwagumi", "jungle", "dutch", "biotope"]
const AQUASCAPE_STYLES := {
	"classic": {"label": "Classic planted", "note": "Original mixed stone + wood community layout."},
	"iwagumi": {"label": "Iwagumi", "note": "Seiryu stone grouping, open negative space and a Monte Carlo carpet."},
	"jungle": {"label": "Jungle", "note": "Dense wood tangles, tall background stems and lots of Java fern/moss."},
	"dutch": {"label": "Dutch", "note": "Stem-plant colour groups in rows and terraces, minimal hardscape."},
	"biotope": {"label": "River biotope", "note": "Driftwood, rounded river stones, crypts and floating frogbit."}
}
const AQUASCAPE_CHEMISTRY := {
	"classic": {"ph": -0.02, "kh": -0.05, "nh3": 0.0, "no3": 0.0002, "tannin": 0.15, "tds": 4.0},
	"iwagumi": {"ph": 0.14, "kh": 0.55, "nh3": 0.0, "no3": 0.0001, "tannin": 0.0, "tds": 16.0},
	"jungle": {"ph": -0.18, "kh": -0.22, "nh3": 0.00012, "no3": 0.0006, "tannin": 0.85, "tds": 12.0},
	"dutch": {"ph": 0.02, "kh": 0.04, "nh3": 0.0, "no3": 0.0002, "tannin": 0.0, "tds": 3.0},
	"biotope": {"ph": -0.12, "kh": -0.16, "nh3": 0.00006, "no3": 0.0005, "tannin": 0.60, "tds": 9.0}
}

const TANK_PRESETS := {
	"nano": {
		"label": "Nano cube", "category": "Nano",
		"dims": Vector3(2.5, 3.0, 2.5),
		"lightModel": "nanoClip", "lightDim": 80, "substrate": "natural",
		"filterType": "hob", "co2System": "none",
		"fish": {"tetra": 4, "platy": 1},
		"note": "Compact 25 cm cube for small schooling fish and shrimp."
	},
	"mini": {
		"label": "Mini", "category": "Mini",
		"dims": Vector3(3.5, 3.0, 2.5),
		"lightModel": "nanoClip", "lightDim": 85, "substrate": "natural",
		"filterType": "hob", "co2System": "none",
		"fish": {"tetra": 5, "platy": 1},
		"note": "Narrow 35 cm footprint — easy on a desk, still room for a small group."
	},
	"stream": {
		"label": "Shallow stream", "category": "Shallow stream",
		"dims": Vector3(6.0, 2.0, 3.0),
		"lightModel": "slimLed", "lightDim": 85, "substrate": "gravel",
		"filterType": "hob", "co2System": "none",
		"fish": {"tetra": 8, "platy": 2},
		"note": "Low, wide 60 cm river-style tank; strong light at only 20 cm depth."
	},
	"standard30": {
		"label": "Normal 30 L", "category": "Normal",
		"dims": Vector3(4.0, 3.0, 2.5),
		"lightModel": "slimLed", "lightDim": 85, "substrate": "natural",
		"filterType": "hob", "co2System": "none",
		"fish": {"tetra": 6, "platy": 2},
		"note": "40 × 25 × 30 cm starter planted tank."
	},
	"standard40": {
		"label": "Normal 40 L", "category": "Normal",
		"dims": Vector3(4.5, 3.0, 3.0),
		"lightModel": "fullSpectrum", "lightDim": 80, "substrate": "natural",
		"filterType": "hob", "co2System": "pressurized",
		"fish": {"tetra": 8, "platy": 3, "angel": 2},
		"note": "45 × 30 × 30 cm community planted tank (the original layout)."
	},
	"standard45": {
		"label": "Normal 45 L", "category": "Normal",
		"dims": Vector3(5.0, 3.0, 3.0),
		"lightModel": "fullSpectrum", "lightDim": 80, "substrate": "soil",
		"filterType": "hobCanister", "co2System": "pressurized",
		"fish": {"tetra": 8, "platy": 2, "angel": 2},
		"note": "50 × 30 × 30 cm planted tank with aqua soil."
	},
	"standard60": {
		"label": "Normal 60 L", "category": "Normal",
		"dims": Vector3(6.0, 3.5, 3.0),
		"lightModel": "pendant", "lightDim": 75, "substrate": "soil",
		"filterType": "canister", "co2System": "pressurized",
		"fish": {"tetra": 10, "platy": 3, "angel": 2},
		"note": "60 × 30 × 35 cm community tank with a pendant light."
	},
	"standard90": {
		"label": "Normal 90 L", "category": "Normal",
		"dims": Vector3(6.0, 3.8, 4.0),
		"lightModel": "twinBar", "lightDim": 75, "substrate": "soil",
		"filterType": "canister", "co2System": "pressurized",
		"fish": {"tetra": 12, "platy": 4, "angel": 2},
		"note": "60 × 40 × 38 cm larger community tank."
	},
	"iwagumi60": {
		"label": "Iwagumi 60 cm", "category": "Aquascape",
		"dims": Vector3(6.0, 3.0, 3.0),
		"lightModel": "fullSpectrum", "lightDim": 88, "substrate": "natural",
		"filterType": "canister", "co2System": "pressurized",
		"fish": {"tetra": 10, "platy": 0, "angel": 0},
		"aquascape": "iwagumi",
		"note": "Open seiryu-stone composition with a Monte Carlo carpet; high light and CO2."
	},
	"jungle60": {
		"label": "Jungle 60 L", "category": "Aquascape",
		"dims": Vector3(6.0, 3.5, 3.0),
		"lightModel": "pendant", "lightDim": 76, "substrate": "soil",
		"filterType": "canister", "co2System": "pressurized",
		"fish": {"tetra": 12, "platy": 4, "angel": 2},
		"aquascape": "jungle",
		"note": "Dense wood tangle, tall vallisneria/egeria backdrop and moss-covered branches."
	},
	"dutch60": {
		"label": "Dutch 60 L", "category": "Aquascape",
		"dims": Vector3(6.0, 3.5, 3.0),
		"lightModel": "twinBar", "lightDim": 78, "substrate": "soil",
		"filterType": "canister", "co2System": "pressurized",
		"fish": {"tetra": 12, "platy": 3, "angel": 1},
		"aquascape": "dutch",
		"note": "Rows and terraces of contrasting stem plants with minimal stone accents."
	},
	"biotope45": {
		"label": "River biotope 45 L", "category": "Aquascape",
		"dims": Vector3(5.0, 3.0, 3.0),
		"lightModel": "fullSpectrum", "lightDim": 78, "substrate": "natural",
		"filterType": "hobCanister", "co2System": "none",
		"fish": {"tetra": 10, "platy": 3, "angel": 0},
		"aquascape": "biotope",
		"note": "Low-tech riverbank: driftwood, river stones, crypts, ferns and floating frogbit."
	}
}

const LIGHT_ORDER := ["nanoClip", "slimLed", "fullSpectrum", "pendant", "twinBar"]
const LIGHTS := {
	"nanoClip": {
		"label": "Nano clip LED", "short": "Nano clip", "powerW": 8,
		"coverage": 3.0, "factor": 0.85, "tint": Color(0.78, 0.90, 1.0),
		"render_gain": 0.50, "glow_height": 0.56,
		"beam_factor": 0.085, "beam_alpha": 0.042, "beam_offset": 0.12, "beam_count": 1, "beam_height": 0.86,
		"note": "Compact clip-on light for nano and mini tanks."
	},
	"slimLed": {
		"label": "Slim LED bar", "short": "Slim bar", "powerW": 18,
		"coverage": 4.5, "factor": 0.97, "tint": Color(0.88, 0.96, 1.0),
		"render_gain": 0.80, "glow_height": 0.27,
		"beam_factor": 0.120, "beam_alpha": 0.058, "beam_offset": 0.13, "beam_count": 0, "beam_height": 0.95,
		"note": "Low-profile bar for 30–45 cm tanks."
	},
	"fullSpectrum": {
		"label": "Full-spectrum planted LED", "short": "Full spectrum", "powerW": 30,
		"coverage": 5.5, "factor": 1.12, "tint": Color(1.0, 0.92, 0.78),
		"render_gain": 1.00, "glow_height": 0.44,
		"beam_factor": 0.205, "beam_alpha": 0.070, "beam_offset": 0.0, "beam_count": 0, "beam_height": 1.05,
		"note": "Warm planted-spectrum bar with strong output."
	},
	"pendant": {
		"label": "Pendant LED", "short": "Pendant", "powerW": 45,
		"coverage": 6.5, "factor": 1.25, "tint": Color(1.0, 0.85, 0.64),
		"render_gain": 1.16, "glow_height": 0.82,
		"beam_factor": 0.270, "beam_alpha": 0.060, "beam_offset": 0.0, "beam_count": 1, "beam_height": 1.22,
		"note": "Suspended fixture for taller 60–90 L tanks."
	},
	"twinBar": {
		"label": "Twin-tube LED bar", "short": "Twin tube", "powerW": 55,
		"coverage": 7.0, "factor": 1.38, "tint": Color(0.82, 0.94, 1.0),
		"render_gain": 1.18, "glow_height": 0.34,
		"beam_factor": 0.180, "beam_alpha": 0.085, "beam_offset": 0.18, "beam_count": 0, "beam_height": 1.12,
		"note": "High-output twin-tube bar for 90 L tanks."
	}
}

const SUBSTRATE_ORDER := ["natural", "white", "black", "soil", "gravel"]
const SUBSTRATES := {
	"natural": {"label": "Natural sand", "kind": "sand", "base": Color(0.69, 0.596, 0.439), "side": Color(0.54, 0.46, 0.33), "ph": 0.02, "kh": 0.08, "nh3": 0.0, "no3": 0.0003, "tds": 6.0},
	"white": {"label": "White sand", "kind": "sand", "base": Color(0.898, 0.871, 0.808), "side": Color(0.72, 0.69, 0.62), "ph": 0.08, "kh": 0.18, "nh3": 0.0, "no3": 0.0, "tds": 10.0},
	"black": {"label": "Black sand", "kind": "sand", "base": Color(0.149, 0.153, 0.161), "side": Color(0.11, 0.11, 0.12), "ph": -0.04, "kh": -0.04, "nh3": 0.0, "no3": 0.0002, "tds": 3.0},
	"soil": {"label": "Aqua soil", "kind": "soil", "base": Color(0.165, 0.125, 0.086), "side": Color(0.11, 0.082, 0.055), "ph": -0.18, "kh": -0.35, "nh3": 0.00020, "no3": 0.0008, "tds": 22.0},
	"gravel": {"label": "River gravel", "kind": "gravel", "base": Color(0.322, 0.298, 0.255), "side": Color(0.25, 0.23, 0.20), "ph": 0.05, "kh": 0.12, "nh3": 0.0, "no3": 0.0001, "tds": 8.0}
}

const FILTER_ORDER := ["hob", "hobCanister", "canister", "filterBox", "fishToilet"]
const FILTERS := {
	"hob": {
		"label": "Hang-on filter (HOB)", "short": "Hang-on", "flow": 300,
		"bio": 0.55, "mech": 0.62, "power": 5,
		"note": "Cheap and easy. Medium biological capacity."
	},
	"hobCanister": {
		"label": "Hang-on canister filter", "short": "HOB canister", "flow": 420,
		"bio": 0.78, "mech": 0.78, "power": 8,
		"note": "Bigger media trays hanging on the rim. Good all-rounder."
	},
	"canister": {
		"label": "Canister filter", "short": "Canister", "flow": 600,
		"bio": 1.0, "mech": 0.92, "power": 12,
		"note": "Best biological filtration and the strongest flow."
	},
	"filterBox": {
		"label": "Filter box", "short": "Filter box", "flow": 350,
		"bio": 0.62, "mech": 0.72, "power": 6,
		"note": "Hidden internal box. Quiet, modest flow."
	},
	"fishToilet": {
		"label": "Fish toilet", "short": "Fish toilet", "flow": 280,
		"bio": 0.45, "mech": 0.95, "power": 6,
		"note": "Internal waste-trap filter. Great mechanical pickup, weak bio."
	}
}

const CO2_ORDER := ["none", "diy", "pressurized"]
const CO2_SYSTEMS := {
	"none": {"label": "None", "target": 0, "note": "No CO₂ injection installed."},
	"diy": {"label": "DIY yeast + piping", "target": 15, "note": "Yeast bottle → CO₂ tubing → diffuser. Cheap, less stable."},
	"pressurized": {"label": "Pressurised + diffuser", "target": 28, "note": "Cylinder + regulator → CO₂ piping → ceramic diffuser."}
}

const PLANT_ORDER := [
	"bucephalandra", "javafern", "anubias", "javamoss", "cryptocoryne",
	"vallisneria", "egeria", "frogbit", "rotala", "montecarlo"
]
const PLANT_CARE := {
	"bucephalandra": {"label": "Bucephalandra", "light": 0.30, "co2": 0.35, "nutrients": 0.30, "feed": "water"},
	"javafern": {"label": "Java fern", "light": 0.30, "co2": 0.30, "nutrients": 0.28, "feed": "water"},
	"anubias": {"label": "Anubias", "light": 0.30, "co2": 0.30, "nutrients": 0.28, "feed": "water"},
	"javamoss": {"label": "Java moss", "light": 0.28, "co2": 0.30, "nutrients": 0.25, "feed": "water"},
	"cryptocoryne": {"label": "Cryptocoryne", "light": 0.42, "co2": 0.42, "nutrients": 0.38, "feed": "root"},
	"vallisneria": {"label": "Vallisneria", "light": 0.55, "co2": 0.45, "nutrients": 0.35, "feed": "root"},
	"egeria": {"label": "Egeria densa", "light": 0.62, "co2": 0.55, "nutrients": 0.42, "feed": "water"},
	"frogbit": {"label": "Amazon frogbit", "light": 0.55, "co2": 0.20, "nutrients": 0.30, "feed": "water"},
	"rotala": {"label": "Rotala", "light": 0.80, "co2": 0.78, "nutrients": 0.52, "feed": "water"},
	"montecarlo": {"label": "Monte Carlo", "light": 0.90, "co2": 0.88, "nutrients": 0.55, "feed": "root"}
}

const STONES := {
	"seiryu": {"label": "Seiryu stone", "color": Color(0.34, 0.39, 0.41)},
	"seiryu_iwa": {"label": "Seiryu stone (cragged)", "color": Color(0.27, 0.31, 0.32)},
	"dragon": {"label": "Dragon stone (Ohko)", "color": Color(0.47, 0.36, 0.23)},
	"lava": {"label": "Lava rock", "color": Color(0.20, 0.15, 0.13)},
	"manten": {"label": "Manten stone", "color": Color(0.30, 0.33, 0.35)},
	"ryuo": {"label": "Ryuoh stone", "color": Color(0.42, 0.37, 0.30)}
}

const WOODS := {
	"driftwood": {"label": "Driftwood / bogwood", "color": Color(0.30, 0.23, 0.16)},
	"spiderwood": {"label": "Spider wood", "color": Color(0.57, 0.46, 0.32)},
	"manzanita": {"label": "Manzanita wood", "color": Color(0.47, 0.28, 0.19)},
	"malaysian": {"label": "Malaysian driftwood", "color": Color(0.25, 0.18, 0.12)},
	"cholla": {"label": "Cholla wood", "color": Color(0.72, 0.64, 0.48)}
}

const ORNAMENT_ORDER := ["amphora", "lantern", "bridge", "crystal", "chest"]
const ORNAMENTS := {
	"amphora": {"label": "Sunken Amphora", "price": 110, "desc": "Terracotta amphora with blue enamel band."},
	"lantern": {"label": "Stone Lantern", "price": 140, "desc": "Small pagoda-style stone lantern."},
	"bridge": {"label": "Stone Bridge", "price": 165, "desc": "Weathered two-pier ornamental bridge."},
	"crystal": {"label": "Crystal Cluster", "price": 190, "desc": "Glowing teal and violet crystal spires."},
	"chest": {"label": "Sunken Treasure Chest", "price": 220, "desc": "Barnacled chest with warm gold bands."}
}

static func dims(preset_id: String) -> Vector3:
	var p: Dictionary = TANK_PRESETS.get(preset_id, TANK_PRESETS[DEFAULT_PRESET])
	return p["dims"]

static func preset_label(preset_id: String) -> String:
	var p: Dictionary = TANK_PRESETS.get(preset_id, TANK_PRESETS[DEFAULT_PRESET])
	return p["label"]

static func tank_volumes(preset_id: String) -> Dictionary:
	var v := dims(preset_id)
	var gross: float = v.x * v.y * v.z
	return {"gross": gross, "water": int(round(gross * 0.9))}

static func fish_count(record: Dictionary) -> int:
	var inds = record.get("individuals", null)
	if inds is Array and not (inds as Array).is_empty():
		var alive_n := 0
		for ind in inds:
			if ind is Dictionary and bool(ind.get("alive", true)):
				alive_n += 1
		return alive_n
	var n := 0
	var fish: Dictionary = record.get("fish", {})
	for kind in FISH_ORDER:
		n += int(fish.get(kind, 0))
	return n

static func preset_summary(preset_id: String) -> String:
	var v := dims(preset_id)
	var vol := tank_volumes(preset_id)
	return "%d×%d×%d cm · %d L water" % [
		int(round(v.x * 10)), int(round(v.z * 10)), int(round(v.y * 10)), vol["water"]
	]
