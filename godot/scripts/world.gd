class_name TSWorld
extends Node3D

# One cached tank runtime: glass shell, contoured substrate, aquascape
# (stones, wood, 10 plant species), equipment, selectable light fixtures,
# effects (caustics, rays, bubbles, dust, food) and the molly behaviours.
# Ported from src/main.js / aquascape.js / substrate.js / equipment.js / lighting.js.

class Fish:
	var node: Node3D
	var mat: ShaderMaterial
	var hybrid: Node3D = null
	var variant: String
	var kind: String
	var length: float = 0.6
	var heading: Vector3 = Vector3.FORWARD
	var speed: float = 0.3
	var cruise: float = 0.4
	var turn_rate: float = 1.8
	var phase: float = 0.0
	var swim_phase: float = 0.0
	var throttle: float = 0.4
	var bank: float = 0.0
	var solo: bool = false
	var solo_t: float = 0.0
	var eating: bool = false
	var eat_t: float = 0.0
	var eat_duration: float = 0.5
	var eat_bites: int = 1
	var eat_bites_done: int = 0
	var eat_food_id: int = -1
	var individual_id: String = ""
	var template_index: int = 0
	var age_days: float = 0.0
	var mood_label: Label3D

const FISH_SHADER := preload("res://shaders/molly_fish.gdshader")
const CAUSTICS_SHADER := preload("res://shaders/caustics.gdshader")
const HYBRID_MOLLY := preload("res://scripts/molly_hybrid_visual.gd")
const MOLLY_CASES := preload("res://tools/molly_cases.gd")
const PLANT_SWAY_SHADER := preload("res://shaders/plant_sway.gdshader")

const ROCK_LAYOUT := [
	{"type": "seiryu", "seed": 11, "x": -0.25, "z": 0.02, "sy": 0.52, "sx": 0.62, "sz": 0.52, "ry": 0.35},
	{"type": "dragon", "seed": 23, "x": 0.65, "z": 0.06, "sy": 0.42, "sx": 0.55, "sz": 0.46, "ry": 1.15},
	{"type": "dragon", "seed": 29, "x": -0.08, "z": 0.46, "sy": 0.23, "sx": 0.30, "sz": 0.25, "ry": 2.1},
	{"type": "lava", "seed": 31, "x": 1.30, "z": 0.30, "sy": 0.28, "sx": 0.34, "sz": 0.32, "ry": 0.6},
	{"type": "lava", "seed": 37, "x": -1.50, "z": 0.55, "sy": 0.22, "sx": 0.28, "sz": 0.25, "ry": 1.7},
	{"type": "manten", "seed": 41, "x": 0.75, "z": -0.58, "sy": 0.34, "sx": 0.40, "sz": 0.32, "ry": 2.0},
	{"type": "ryuo", "seed": 43, "x": -1.12, "z": -0.48, "sy": 0.34, "sx": 0.39, "sz": 0.32, "ry": 0.8}
]

const WOOD_LAYOUT := [
	{"type": "spiderwood", "seed": 101, "x": -1.58, "z": 0.18, "scale": 0.95, "ry": 0.5},
	{"type": "manzanita", "seed": 107, "x": 1.58, "z": 0.15, "scale": 0.88, "ry": 1.7},
	{"type": "malaysian", "seed": 113, "x": 0.18, "z": -0.38, "scale": 0.86, "ry": 0.9},
	{"type": "driftwood", "seed": 127, "x": -1.76, "z": 0.62, "scale": 0.55, "ry": 1.0},
	{"type": "cholla", "seed": 131, "x": 1.76, "z": 0.56, "scale": 0.68, "ry": 0.3}
]

# kind, seed, x, z, y-offset above local substrate (design units), scale, yaw, opts
const PLANT_LAYOUT := [
	{"kind": "vallisneria", "seed": 203, "x": -0.95, "z": -0.60, "off": 0.0, "scale": 0.95, "ry": 0.3, "opts": {"height": 2.35, "leaves": 8}},
	{"kind": "vallisneria", "seed": 207, "x": 0.18, "z": -0.82, "off": 0.0, "scale": 0.82, "ry": 2.0, "opts": {"height": 2.10, "leaves": 6}},
	{"kind": "egeria", "seed": 211, "x": 1.12, "z": -0.62, "off": 0.0, "scale": 0.92, "ry": 0.7, "opts": {"height": 1.92, "stems": 4}},
	{"kind": "rotala", "seed": 219, "x": -0.38, "z": -0.30, "off": 0.0, "scale": 0.88, "ry": 0.4, "opts": {"height": 1.0, "stems": 3}},
	{"kind": "rotala", "seed": 223, "x": 0.78, "z": -0.22, "off": 0.0, "scale": 0.84, "ry": 1.4, "opts": {"height": 1.0, "stems": 3}},
	{"kind": "javafern", "seed": 229, "x": -1.52, "z": 0.26, "off": 0.56, "scale": 0.92, "ry": 0.4, "opts": {}},
	{"kind": "javafern", "seed": 233, "x": 1.50, "z": 0.22, "off": 0.54, "scale": 0.82, "ry": 1.7, "opts": {}},
	{"kind": "bucephalandra", "seed": 239, "x": -0.28, "z": 0.34, "off": 0.66, "scale": 0.86, "ry": 0.2, "opts": {}},
	{"kind": "bucephalandra", "seed": 241, "x": 0.63, "z": 0.34, "off": 0.52, "scale": 0.82, "ry": 1.2, "opts": {}},
	{"kind": "bucephalandra", "seed": 243, "x": -0.06, "z": 0.50, "off": 0.40, "scale": 0.72, "ry": 2.1, "opts": {}},
	{"kind": "anubias", "seed": 247, "x": -1.48, "z": 0.54, "off": 0.16, "scale": 0.82, "ry": 0.8, "opts": {}},
	{"kind": "anubias", "seed": 251, "x": 1.46, "z": 0.46, "off": 0.16, "scale": 0.76, "ry": 2.0, "opts": {}},
	{"kind": "cryptocoryne", "seed": 257, "x": -0.90, "z": 0.52, "off": 0.015, "scale": 0.85, "ry": 0.5, "opts": {}},
	{"kind": "cryptocoryne", "seed": 263, "x": 0.94, "z": 0.52, "off": 0.015, "scale": 0.88, "ry": 1.9, "opts": {}},
	{"kind": "cryptocoryne", "seed": 269, "x": 0.08, "z": 0.64, "off": 0.015, "scale": 0.72, "ry": 1.2, "opts": {}}
]

# Each entry is [seed, scale, yaw, opts] at a fixed layout position.
const MONTE_CARLO_LAYOUT := [
	{"seed": 271, "x": -1.30, "z": 0.82, "opts": {"radiusX": 0.55, "radiusZ": 0.22, "count": 260}},
	{"seed": 277, "x": 1.12, "z": 0.84, "opts": {"radiusX": 0.50, "radiusZ": 0.22, "count": 220}}
]

const JAVA_MOSS_LAYOUT := [
	{"seed": 281, "x": -0.12, "z": 0.46, "off": 0.34, "opts": {"radiusX": 0.24, "radiusY": 0.10, "radiusZ": 0.18, "count": 320}},
	{"seed": 283, "x": 1.08, "z": 0.34, "off": 0.30, "opts": {"radiusX": 0.20, "radiusY": 0.10, "radiusZ": 0.16, "count": 260}}
]

const FROGBIT_LAYOUT := [
	{"seed": 307, "x": -1.15, "z": 0.18, "scale": 0.95, "ry": 0.4},
	{"seed": 311, "x": -0.25, "z": -0.28, "scale": 0.85, "ry": 2.1},
	{"seed": 313, "x": 0.75, "z": 0.10, "scale": 0.90, "ry": 1.3}
]

# ---- Aquascape styles (per-tank `record["aquascape"]`) --------------------
# Iwagumi: one dominant seiryu stone, two supporting stones, smaller accents,
# no wood, open sand and broad Monte Carlo carpet groups.
const IWAGUMI_ROCKS := [
	{"type": "seiryu_iwa", "seed": 501, "x": -0.55, "z": -0.08, "sy": 1.12, "sx": 0.78, "sz": 0.58, "ry": 0.25},
	{"type": "seiryu_iwa", "seed": 503, "x": 0.55, "z": -0.22, "sy": 0.82, "sx": 0.58, "sz": 0.46, "ry": 1.10},
	{"type": "seiryu_iwa", "seed": 507, "x": -1.25, "z": 0.28, "sy": 0.38, "sx": 0.34, "sz": 0.28, "ry": 1.80},
	{"type": "seiryu_iwa", "seed": 509, "x": 1.15, "z": 0.25, "sy": 0.31, "sx": 0.29, "sz": 0.25, "ry": 0.60},
	{"type": "seiryu_iwa", "seed": 511, "x": -0.08, "z": 0.36, "sy": 0.23, "sx": 0.25, "sz": 0.22, "ry": 2.40},
	{"type": "seiryu_iwa", "seed": 513, "x": -0.95, "z": -0.45, "sy": 0.27, "sx": 0.25, "sz": 0.23, "ry": 0.90}
]
const IWAGUMI_PLANTS := [
	{"kind": "bucephalandra", "seed": 531, "x": -0.58, "z": 0.04, "off": 0.64, "scale": 0.78, "ry": 0.2, "opts": {}},
	{"kind": "bucephalandra", "seed": 533, "x": 0.58, "z": -0.08, "off": 0.44, "scale": 0.74, "ry": 1.4, "opts": {}},
	{"kind": "bucephalandra", "seed": 535, "x": -1.25, "z": 0.38, "off": 0.14, "scale": 0.68, "ry": 2.1, "opts": {}},
	{"kind": "bucephalandra", "seed": 537, "x": 1.12, "z": 0.32, "off": 0.12, "scale": 0.66, "ry": 0.7, "opts": {}},
	{"kind": "anubias", "seed": 539, "x": -1.50, "z": 0.15, "off": 0.10, "scale": 0.72, "ry": 0.9, "opts": {}},
	{"kind": "anubias", "seed": 541, "x": 0.15, "z": 0.28, "off": 0.12, "scale": 0.68, "ry": 2.0, "opts": {}},
	{"kind": "anubias", "seed": 545, "x": 1.42, "z": 0.10, "off": 0.10, "scale": 0.66, "ry": 1.3, "opts": {}},
	{"kind": "cryptocoryne", "seed": 547, "x": -0.25, "z": 0.22, "off": 0.015, "scale": 0.62, "ry": 0.4, "opts": {}},
	{"kind": "cryptocoryne", "seed": 549, "x": 0.85, "z": 0.16, "off": 0.015, "scale": 0.58, "ry": 2.1, "opts": {}},
	{"kind": "anubias", "seed": 555, "x": -1.55, "z": -0.16, "off": 0.08, "scale": 0.64, "ry": 1.1, "opts": {}},
	{"kind": "anubias", "seed": 557, "x": 1.50, "z": -0.20, "off": 0.08, "scale": 0.62, "ry": 2.4, "opts": {}},
	{"kind": "bucephalandra", "seed": 559, "x": -0.22, "z": -0.44, "off": 0.12, "scale": 0.64, "ry": 0.6, "opts": {}}
]
const IWAGUMI_MONTE := [
	{"seed": 551, "x": 0.00, "z": 0.76, "opts": {"radiusX": 2.08, "radiusZ": 0.50, "count": 1300, "scale": 1.22, "rect": true}},
	{"seed": 553, "x": 0.00, "z": 0.26, "opts": {"radiusX": 1.85, "radiusZ": 0.24, "count": 600, "scale": 1.16, "rect": true}},
	{"seed": 557, "x": 0.00, "z": -0.12, "opts": {"radiusX": 1.60, "radiusZ": 0.20, "count": 450, "scale": 1.12, "rect": true}}
]
const IWAGUMI_MOSS := [
	{"seed": 571, "x": -0.50, "z": -0.04, "off": 0.58, "opts": {"radiusX": 0.16, "radiusY": 0.08, "radiusZ": 0.13, "count": 160}},
	{"seed": 573, "x": 0.55, "z": -0.20, "off": 0.38, "opts": {"radiusX": 0.15, "radiusY": 0.08, "radiusZ": 0.13, "count": 140}},
	{"seed": 577, "x": -0.95, "z": -0.45, "off": 0.16, "opts": {"radiusX": 0.12, "radiusY": 0.07, "radiusZ": 0.11, "count": 120}}
]
const IWAGUMI_FROG := [
	{"seed": 581, "x": -0.90, "z": -0.10, "scale": 0.72, "ry": 0.4},
	{"seed": 583, "x": 1.05, "z": 0.20, "scale": 0.68, "ry": 1.7}
]

# Jungle: dense tangled wood, lava/rock bases, tall vallisneria + egeria back,
# ferns/anubias on wood and many floating frogbit patches.
const JUNGLE_ROCKS := [
	{"type": "lava", "seed": 601, "x": -1.35, "z": 0.15, "sy": 0.38, "sx": 0.42, "sz": 0.34, "ry": 0.5},
	{"type": "lava", "seed": 603, "x": 1.40, "z": 0.22, "sy": 0.32, "sx": 0.36, "sz": 0.30, "ry": 1.7},
	{"type": "dragon", "seed": 607, "x": 0.25, "z": 0.30, "sy": 0.44, "sx": 0.45, "sz": 0.35, "ry": 2.1},
	{"type": "seiryu", "seed": 611, "x": -0.55, "z": -0.42, "sy": 0.34, "sx": 0.34, "sz": 0.30, "ry": 0.8},
	{"type": "manten", "seed": 613, "x": 1.05, "z": -0.40, "sy": 0.30, "sx": 0.30, "sz": 0.26, "ry": 1.1},
	{"type": "lava", "seed": 617, "x": -1.55, "z": 0.62, "sy": 0.22, "sx": 0.26, "sz": 0.22, "ry": 2.4}
]
const JUNGLE_WOODS := [
	{"type": "spiderwood", "seed": 631, "x": -1.40, "z": 0.00, "scale": 1.05, "ry": 0.4},
	{"type": "manzanita", "seed": 633, "x": 1.35, "z": -0.05, "scale": 1.00, "ry": 1.7},
	{"type": "malaysian", "seed": 635, "x": 0.15, "z": -0.30, "scale": 1.00, "ry": 0.8},
	{"type": "driftwood", "seed": 637, "x": -1.70, "z": 0.55, "scale": 0.75, "ry": 1.0},
	{"type": "cholla", "seed": 639, "x": 1.72, "z": 0.45, "scale": 0.70, "ry": 0.3},
	{"type": "spiderwood", "seed": 641, "x": 0.60, "z": -0.45, "scale": 0.65, "ry": 2.2},
	{"type": "driftwood", "seed": 643, "x": -0.65, "z": 0.42, "scale": 0.52, "ry": 2.0}
]
const JUNGLE_PLANTS := [
	{"kind": "vallisneria", "seed": 651, "x": -1.45, "z": -0.62, "off": 0.0, "scale": 0.95, "ry": 0.3, "opts": {"height": 2.25, "leaves": 8}},
	{"kind": "vallisneria", "seed": 653, "x": -0.60, "z": -0.70, "off": 0.0, "scale": 0.88, "ry": 1.6, "opts": {"height": 2.10, "leaves": 7}},
	{"kind": "vallisneria", "seed": 655, "x": 0.35, "z": -0.65, "off": 0.0, "scale": 0.92, "ry": 0.7, "opts": {"height": 2.20, "leaves": 8}},
	{"kind": "vallisneria", "seed": 657, "x": 1.35, "z": -0.58, "off": 0.0, "scale": 0.86, "ry": 2.1, "opts": {"height": 2.05, "leaves": 7}},
	{"kind": "egeria", "seed": 659, "x": -0.95, "z": -0.42, "off": 0.0, "scale": 0.90, "ry": 0.4, "opts": {"height": 1.85, "stems": 4}},
	{"kind": "egeria", "seed": 661, "x": 0.90, "z": -0.38, "off": 0.0, "scale": 0.88, "ry": 1.3, "opts": {"height": 1.80, "stems": 4}},
	{"kind": "egeria", "seed": 663, "x": 1.55, "z": -0.15, "off": 0.0, "scale": 0.78, "ry": 2.0, "opts": {"height": 1.55, "stems": 3}},
	{"kind": "javafern", "seed": 667, "x": -1.40, "z": 0.04, "off": 0.44, "scale": 0.88, "ry": 0.3, "opts": {}},
	{"kind": "javafern", "seed": 669, "x": 1.35, "z": -0.02, "off": 0.42, "scale": 0.85, "ry": 1.7, "opts": {}},
	{"kind": "javafern", "seed": 673, "x": 0.18, "z": -0.25, "off": 0.40, "scale": 0.80, "ry": 0.9, "opts": {}},
	{"kind": "javafern", "seed": 677, "x": -0.65, "z": 0.44, "off": 0.18, "scale": 0.72, "ry": 2.1, "opts": {}},
	{"kind": "anubias", "seed": 679, "x": -1.62, "z": 0.40, "off": 0.14, "scale": 0.76, "ry": 0.5, "opts": {}},
	{"kind": "anubias", "seed": 683, "x": 1.60, "z": 0.34, "off": 0.14, "scale": 0.74, "ry": 1.8, "opts": {}},
	{"kind": "anubias", "seed": 687, "x": 0.68, "z": 0.30, "off": 0.16, "scale": 0.70, "ry": 2.2, "opts": {}},
	{"kind": "cryptocoryne", "seed": 691, "x": -0.90, "z": 0.50, "off": 0.015, "scale": 0.90, "ry": 0.4, "opts": {}},
	{"kind": "cryptocoryne", "seed": 693, "x": 0.90, "z": 0.50, "off": 0.015, "scale": 0.86, "ry": 1.9, "opts": {}},
	{"kind": "cryptocoryne", "seed": 697, "x": 0.05, "z": 0.58, "off": 0.015, "scale": 0.78, "ry": 1.1, "opts": {}},
	{"kind": "rotala", "seed": 701, "x": -0.20, "z": -0.18, "off": 0.0, "scale": 0.84, "ry": 0.3, "opts": {"height": 1.15, "stems": 3}},
	{"kind": "rotala", "seed": 703, "x": 1.05, "z": -0.12, "off": 0.0, "scale": 0.80, "ry": 1.5, "opts": {"height": 1.05, "stems": 3}},
	{"kind": "bucephalandra", "seed": 709, "x": 0.05, "z": 0.32, "off": 0.20, "scale": 0.74, "ry": 0.8, "opts": {}},
	{"kind": "bucephalandra", "seed": 711, "x": 1.12, "z": 0.26, "off": 0.18, "scale": 0.70, "ry": 2.0, "opts": {}}
]
const JUNGLE_MONTE := [
	{"seed": 719, "x": -1.25, "z": 0.78, "opts": {"radiusX": 0.40, "radiusZ": 0.18, "count": 180}},
	{"seed": 727, "x": 0.95, "z": 0.80, "opts": {"radiusX": 0.42, "radiusZ": 0.18, "count": 180}}
]
const JUNGLE_MOSS := [
	{"seed": 733, "x": -1.40, "z": 0.04, "off": 0.38, "opts": {"radiusX": 0.20, "radiusY": 0.10, "radiusZ": 0.16, "count": 240}},
	{"seed": 737, "x": 0.18, "z": -0.24, "off": 0.34, "opts": {"radiusX": 0.22, "radiusY": 0.10, "radiusZ": 0.17, "count": 240}},
	{"seed": 739, "x": 1.35, "z": 0.00, "off": 0.34, "opts": {"radiusX": 0.18, "radiusY": 0.10, "radiusZ": 0.15, "count": 200}}
]
const JUNGLE_FROG := [
	{"seed": 743, "x": -1.35, "z": 0.25, "scale": 0.88, "ry": 0.4},
	{"seed": 747, "x": -0.45, "z": -0.25, "scale": 0.82, "ry": 2.0},
	{"seed": 751, "x": 0.55, "z": 0.20, "scale": 0.90, "ry": 1.2},
	{"seed": 757, "x": 1.45, "z": -0.15, "scale": 0.78, "ry": 2.6}
]

# Dutch: three stem-plant terraces/colour groups, six crypts as mid-row
# contrast, small foreground Monte Carlo groups and only three low accent stones.
const DUTCH_ROCKS := [
	{"type": "manten", "seed": 801, "x": -1.72, "z": 0.25, "sy": 0.20, "sx": 0.22, "sz": 0.20, "ry": 0.4},
	{"type": "manten", "seed": 803, "x": 1.70, "z": 0.28, "sy": 0.18, "sx": 0.20, "sz": 0.18, "ry": 1.5},
	{"type": "lava", "seed": 807, "x": 0.02, "z": -0.30, "sy": 0.16, "sx": 0.18, "sz": 0.16, "ry": 2.1}
]
const DUTCH_PLANTS := [
	{"kind": "rotala", "seed": 811, "x": -1.65, "z": -0.60, "off": 0.0, "scale": 0.95, "ry": 0.2, "opts": {"height": 1.55, "stems": 9, "tint": "red", "leaf_size": 1.2}},
	{"kind": "rotala", "seed": 813, "x": -1.25, "z": -0.64, "off": 0.0, "scale": 0.95, "ry": 1.4, "opts": {"height": 1.65, "stems": 9, "tint": "red", "leaf_size": 1.2}},
	{"kind": "rotala", "seed": 817, "x": -0.98, "z": -0.60, "off": 0.0, "scale": 0.92, "ry": 0.6, "opts": {"height": 1.38, "stems": 7, "tint": "orange", "leaf_size": 1.15}},
	{"kind": "rotala", "seed": 819, "x": -0.62, "z": -0.62, "off": 0.0, "scale": 0.92, "ry": 1.2, "opts": {"height": 1.48, "stems": 8, "tint": "orange", "leaf_size": 1.2}},
	{"kind": "rotala", "seed": 823, "x": -0.28, "z": -0.64, "off": 0.0, "scale": 0.90, "ry": 2.1, "opts": {"height": 1.28, "stems": 8, "tint": "orange", "leaf_size": 1.15}},
	{"kind": "rotala", "seed": 825, "x": 0.00, "z": -0.56, "off": 0.0, "scale": 0.92, "ry": 1.1, "opts": {"height": 1.42, "stems": 9, "tint": "green", "leaf_size": 1.18}},
	{"kind": "rotala", "seed": 829, "x": 0.25, "z": -0.68, "off": 0.0, "scale": 0.94, "ry": 0.4, "opts": {"height": 1.55, "stems": 10, "tint": "lime", "leaf_size": 1.2}},
	{"kind": "rotala", "seed": 831, "x": 0.64, "z": -0.65, "off": 0.0, "scale": 0.96, "ry": 1.9, "opts": {"height": 1.78, "stems": 10, "tint": "green", "leaf_size": 1.2}},
	{"kind": "rotala", "seed": 833, "x": 1.04, "z": -0.66, "off": 0.0, "scale": 0.94, "ry": 0.8, "opts": {"height": 1.65, "stems": 10, "tint": "lime", "leaf_size": 1.2}},
	{"kind": "rotala", "seed": 837, "x": 1.42, "z": -0.62, "off": 0.0, "scale": 0.92, "ry": 1.6, "opts": {"height": 1.48, "stems": 9, "tint": "orange", "leaf_size": 1.15}},
	{"kind": "rotala", "seed": 839, "x": 1.68, "z": -0.52, "off": 0.0, "scale": 0.90, "ry": 2.4, "opts": {"height": 1.35, "stems": 8, "tint": "red", "leaf_size": 1.2}},
	{"kind": "cryptocoryne", "seed": 839, "x": -1.50, "z": -0.22, "off": 0.015, "scale": 0.92, "ry": 0.3, "opts": {}},
	{"kind": "cryptocoryne", "seed": 841, "x": -1.05, "z": -0.20, "off": 0.015, "scale": 1.02, "ry": 1.2, "opts": {}},
	{"kind": "cryptocoryne", "seed": 843, "x": -0.62, "z": -0.16, "off": 0.015, "scale": 1.06, "ry": 2.0, "opts": {}},
	{"kind": "cryptocoryne", "seed": 845, "x": -0.18, "z": -0.18, "off": 0.015, "scale": 1.00, "ry": 0.6, "opts": {}},
	{"kind": "cryptocoryne", "seed": 847, "x": 0.28, "z": -0.16, "off": 0.015, "scale": 1.02, "ry": 1.5, "opts": {}},
	{"kind": "cryptocoryne", "seed": 849, "x": 0.74, "z": -0.18, "off": 0.015, "scale": 1.06, "ry": 2.4, "opts": {}},
	{"kind": "cryptocoryne", "seed": 851, "x": 1.20, "z": -0.16, "off": 0.015, "scale": 1.02, "ry": 0.9, "opts": {}},
	{"kind": "cryptocoryne", "seed": 855, "x": 1.60, "z": -0.18, "off": 0.015, "scale": 0.96, "ry": 1.8, "opts": {}},
	{"kind": "javafern", "seed": 857, "x": -1.25, "z": 0.10, "off": 0.04, "scale": 0.90, "ry": 0.4, "opts": {}},
	{"kind": "javafern", "seed": 859, "x": -0.20, "z": 0.12, "off": 0.04, "scale": 0.86, "ry": 1.3, "opts": {}},
	{"kind": "javafern", "seed": 863, "x": 0.90, "z": 0.12, "off": 0.04, "scale": 0.88, "ry": 2.0, "opts": {}},
	{"kind": "anubias", "seed": 867, "x": -0.68, "z": 0.22, "off": 0.04, "scale": 0.80, "ry": 0.5, "opts": {}},
	{"kind": "anubias", "seed": 871, "x": 0.36, "z": 0.22, "off": 0.04, "scale": 0.78, "ry": 1.4, "opts": {}},
	{"kind": "anubias", "seed": 877, "x": 1.38, "z": 0.22, "off": 0.04, "scale": 0.76, "ry": 2.2, "opts": {}},
	{"kind": "bucephalandra", "seed": 881, "x": -1.50, "z": 0.26, "off": 0.04, "scale": 0.76, "ry": 0.4, "opts": {}},
	{"kind": "bucephalandra", "seed": 883, "x": 0.02, "z": 0.28, "off": 0.04, "scale": 0.74, "ry": 1.2, "opts": {}},
	{"kind": "bucephalandra", "seed": 887, "x": 1.52, "z": 0.26, "off": 0.04, "scale": 0.76, "ry": 2.1, "opts": {}}
]
const DUTCH_MONTE := [
	{"seed": 891, "x": 0.00, "z": 0.80, "opts": {"radiusX": 2.02, "radiusZ": 0.40, "count": 1050, "scale": 1.18, "rect": true}},
	{"seed": 893, "x": 0.00, "z": 0.36, "opts": {"radiusX": 1.82, "radiusZ": 0.20, "count": 500, "scale": 1.12, "rect": true}}
]

# River biotope: low-tech driftwood + rounded stones with crypts, ferns,
# vallisneria and floating frogbit; less ordered than Dutch/Jungle.
const BIOTOPE_ROCKS := [
	{"type": "ryuo", "seed": 901, "x": -1.20, "z": 0.12, "sy": 0.40, "sx": 0.42, "sz": 0.34, "ry": 0.5},
	{"type": "ryuo", "seed": 903, "x": 0.85, "z": 0.20, "sy": 0.34, "sx": 0.36, "sz": 0.30, "ry": 1.6},
	{"type": "dragon", "seed": 907, "x": 0.12, "z": -0.30, "sy": 0.30, "sx": 0.34, "sz": 0.28, "ry": 2.0},
	{"type": "manten", "seed": 911, "x": -1.60, "z": 0.48, "sy": 0.24, "sx": 0.26, "sz": 0.23, "ry": 0.9},
	{"type": "lava", "seed": 913, "x": 1.48, "z": 0.44, "sy": 0.20, "sx": 0.22, "sz": 0.20, "ry": 2.4},
	{"type": "manten", "seed": 917, "x": -0.40, "z": 0.38, "sy": 0.18, "sx": 0.20, "sz": 0.18, "ry": 1.3}
]
const BIOTOPE_WOODS := [
	{"type": "driftwood", "seed": 921, "x": -1.35, "z": 0.02, "scale": 0.95, "ry": 0.4},
	{"type": "spiderwood", "seed": 923, "x": 1.25, "z": 0.00, "scale": 0.90, "ry": 1.8},
	{"type": "driftwood", "seed": 927, "x": 0.10, "z": -0.25, "scale": 0.72, "ry": 0.9},
	{"type": "cholla", "seed": 929, "x": 1.68, "z": 0.42, "scale": 0.64, "ry": 0.3},
	{"type": "malaysian", "seed": 931, "x": -1.68, "z": 0.50, "scale": 0.56, "ry": 2.0}
]
const BIOTOPE_PLANTS := [
	{"kind": "vallisneria", "seed": 941, "x": -1.35, "z": -0.62, "off": 0.0, "scale": 0.86, "ry": 0.3, "opts": {"height": 2.05, "leaves": 7}},
	{"kind": "vallisneria", "seed": 943, "x": -0.25, "z": -0.70, "off": 0.0, "scale": 0.82, "ry": 1.8, "opts": {"height": 1.90, "leaves": 6}},
	{"kind": "vallisneria", "seed": 947, "x": 1.00, "z": -0.60, "off": 0.0, "scale": 0.84, "ry": 0.7, "opts": {"height": 1.95, "leaves": 6}},
	{"kind": "egeria", "seed": 953, "x": -0.85, "z": -0.40, "off": 0.0, "scale": 0.86, "ry": 0.5, "opts": {"height": 1.65, "stems": 3}},
	{"kind": "egeria", "seed": 957, "x": 1.55, "z": -0.25, "off": 0.0, "scale": 0.78, "ry": 1.9, "opts": {"height": 1.45, "stems": 3}},
	{"kind": "javafern", "seed": 959, "x": -1.35, "z": 0.04, "off": 0.42, "scale": 0.82, "ry": 0.3, "opts": {}},
	{"kind": "javafern", "seed": 961, "x": 1.25, "z": 0.02, "off": 0.40, "scale": 0.80, "ry": 1.7, "opts": {}},
	{"kind": "javafern", "seed": 967, "x": 0.10, "z": -0.22, "off": 0.34, "scale": 0.74, "ry": 0.9, "opts": {}},
	{"kind": "anubias", "seed": 971, "x": -1.58, "z": 0.40, "off": 0.14, "scale": 0.74, "ry": 0.5, "opts": {}},
	{"kind": "anubias", "seed": 977, "x": 1.55, "z": 0.36, "off": 0.14, "scale": 0.70, "ry": 1.8, "opts": {}},
	{"kind": "anubias", "seed": 983, "x": 0.55, "z": 0.28, "off": 0.12, "scale": 0.68, "ry": 2.2, "opts": {}},
	{"kind": "cryptocoryne", "seed": 991, "x": -0.90, "z": 0.48, "off": 0.015, "scale": 0.88, "ry": 0.4, "opts": {}},
	{"kind": "cryptocoryne", "seed": 997, "x": 0.88, "z": 0.48, "off": 0.015, "scale": 0.86, "ry": 1.9, "opts": {}},
	{"kind": "cryptocoryne", "seed": 1003, "x": 0.02, "z": 0.55, "off": 0.015, "scale": 0.78, "ry": 1.1, "opts": {}},
	{"kind": "rotala", "seed": 1009, "x": -0.30, "z": -0.18, "off": 0.0, "scale": 0.80, "ry": 0.3, "opts": {"height": 1.00, "stems": 3}},
	{"kind": "rotala", "seed": 1013, "x": 0.85, "z": -0.12, "off": 0.0, "scale": 0.78, "ry": 1.4, "opts": {"height": 0.95, "stems": 3}},
	{"kind": "bucephalandra", "seed": 1019, "x": -0.40, "z": 0.30, "off": 0.14, "scale": 0.70, "ry": 0.8, "opts": {}},
	{"kind": "bucephalandra", "seed": 1021, "x": 1.10, "z": 0.26, "off": 0.16, "scale": 0.68, "ry": 2.0, "opts": {}}
]
const BIOTOPE_MONTE := [
	{"seed": 1031, "x": -1.25, "z": 0.78, "opts": {"radiusX": 0.38, "radiusZ": 0.17, "count": 170}}
]
const BIOTOPE_MOSS := [
	{"seed": 1033, "x": -1.35, "z": 0.04, "off": 0.34, "opts": {"radiusX": 0.18, "radiusY": 0.09, "radiusZ": 0.15, "count": 200}},
	{"seed": 1039, "x": 1.25, "z": 0.02, "off": 0.32, "opts": {"radiusX": 0.17, "radiusY": 0.09, "radiusZ": 0.14, "count": 180}}
]
const BIOTOPE_FROG := [
	{"seed": 1049, "x": -1.10, "z": 0.18, "scale": 0.80, "ry": 0.4},
	{"seed": 1051, "x": 0.05, "z": -0.22, "scale": 0.74, "ry": 2.1},
	{"seed": 1053, "x": 1.15, "z": 0.16, "scale": 0.78, "ry": 1.3}
]

const LEAF_COLORS := {
	"vallisneria": [Color(0.17, 0.33, 0.12), Color(0.36, 0.56, 0.22)],
	"egeria": [Color(0.20, 0.39, 0.14), Color(0.41, 0.64, 0.26)],
	"javafern": [Color(0.12, 0.25, 0.11), Color(0.22, 0.40, 0.17)],
	"bucephalandra": [Color(0.17, 0.24, 0.14), Color(0.34, 0.31, 0.24)],
	"anubias": [Color(0.10, 0.23, 0.10), Color(0.18, 0.34, 0.14)],
	"cryptocoryne": [Color(0.23, 0.31, 0.12), Color(0.40, 0.42, 0.19)],
	"rotala_green": [Color(0.23, 0.39, 0.15), Color(0.40, 0.60, 0.25)],
	"rotala_pink": [Color(0.55, 0.28, 0.30), Color(0.79, 0.49, 0.52)],
	"rotala_red": [Color(0.42, 0.12, 0.08), Color(0.82, 0.28, 0.12)],
	"rotala_orange": [Color(0.56, 0.22, 0.07), Color(0.92, 0.46, 0.12)],
	"rotala_lime": [Color(0.28, 0.45, 0.12), Color(0.58, 0.72, 0.22)],
	"frogbit": [Color(0.21, 0.41, 0.16), Color(0.43, 0.66, 0.32)],
	"montecarlo": [Color(0.24, 0.44, 0.19), Color(0.44, 0.67, 0.31)],
	"javamoss": [Color(0.18, 0.33, 0.13), Color(0.31, 0.50, 0.20)]
}

var record: Dictionary = {}
var dims: Vector3 = TSData.REF_TANK
var water_l: int = 36
var rng := RandomNumberGenerator.new()
var elapsed := 0.0
var _mood_accum := 0.0

# scale design space (4.5 x 3 x 3) to the actual tank
var s_design := Vector3.ONE
var design_ground_y := 0.0

# shell / substrate
var substrate_root: Node3D
var substrate_top_material: StandardMaterial3D
var substrate_side_material: StandardMaterial3D
var substrate_mesh_instance: MeshInstance3D
var substrate_top_y := 0.0
var fish_floor_y := -0.8
var _sub_w := 4.0
var _sub_d := 2.5
var _sub_base_y := -1.3

# aquascape
var aquascape_root: Node3D
var plant_materials: Dictionary = {}
var plant_sway: Array = []
var rock_colliders: Array = []
var custom_nodes: Array = []
var rock_materials: Dictionary = {}
var wood_materials: Dictionary = {}

# equipment / lighting / effects
var equipment_root: Node3D
var filter_groups: Dictionary = {}
var filter_flow_nodes: Dictionary = {}
var co2_groups: Dictionary = {}
var co2_active := false
var co2_system := "none"
var co2_diffuser_actual := Vector3.ZERO
var co2_bubbles: CPUParticles3D

var light_fixtures: Dictionary = {}
var light_strips: Dictionary = {}
var dir_light: DirectionalLight3D
var glow_light: OmniLight3D
var fill_light: OmniLight3D
var caustics_mat: ShaderMaterial
var rays: Array = []
var effects_enabled := true
var ray_mats: Array = []
var light_visual_power := 1.0
var aerator_bubbles: CPUParticles3D
var dust_particles: CPUParticles3D

# fish / food
var fish_list: Array[Fish] = []
var food_items: Array = []
var _spawn_taken: Array = []
var _food_meshes: Dictionary = {}
var _food_mats: Dictionary = {}
var _next_food_id: int = 1

func build(rec: Dictionary) -> void:
	record = rec
	dims = TSData.dims(str(rec.get("presetId", TSData.DEFAULT_PRESET)))
	water_l = int(TSData.tank_volumes(str(rec.get("presetId", TSData.DEFAULT_PRESET)))["water"])
	s_design = Vector3(dims.x / TSData.REF_TANK.x, dims.y / TSData.REF_TANK.y, dims.z / TSData.REF_TANK.z)
	rng.seed = 1337 + hash(str(rec.get("id", "tank")))
	design_ground_y = (-dims.y / 2.0 + 0.20) / s_design.y

	_build_lights()
	_build_shell()
	_build_substrate()
	_build_aquascape()
	_build_equipment()
	_build_lighting()
	_build_effects()
	_spawn_fish()
	sync_from_record()
	set_process(true)

# ------------------------------------------------------------------ helpers

func _mat(color: Color, rough := 0.8, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	return m

func _unshaded(color: Color, cull_disabled := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = color
	if cull_disabled:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _transparent(color: Color, cull_disabled := false, unshaded := true) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.cull_mode = BaseMaterial3D.CULL_DISABLED if cull_disabled else BaseMaterial3D.CULL_BACK
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	return m

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _add_cyl(parent: Node3D, r_top: float, r_bottom: float, height: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bottom
	cm.height = height
	cm.radial_segments = 12
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _basis_y_to(dir: Vector3) -> Basis:
	var d := dir.normalized()
	if d.length_squared() < 0.000001:
		return Basis.IDENTITY
	var dot := clampf(d.dot(Vector3.UP), -1.0, 1.0)
	if dot > 0.9999:
		return Basis.IDENTITY
	if dot < -0.9999:
		return Basis(Vector3.RIGHT, PI)
	var axis := Vector3.UP.cross(d).normalized()
	return Basis(axis, acos(dot))

func _add_cyl_between(parent: Node3D, a: Vector3, b: Vector3, r_bottom: float, r_top: float, mat: Material, segments := 8) -> MeshInstance3D:
	var v := b - a
	var length := v.length()
	if length < 0.00001:
		return null
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bottom
	cm.height = length
	cm.radial_segments = segments
	cm.rings = 1
	mi.mesh = cm
	mi.material_override = mat
	mi.transform = Transform3D(_basis_y_to(v / length), (a + b) * 0.5)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi

func _new_rng(seed_value: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	return r

# ------------------------------------------------------------------ lights / shell

func _build_lights() -> void:
	dir_light = DirectionalLight3D.new()
	dir_light.light_color = Color(0.9, 0.98, 1.0)
	dir_light.light_energy = 1.0
	dir_light.rotation_degrees = Vector3(-56, -28, 0)
	dir_light.shadow_enabled = true
	dir_light.directional_shadow_max_distance = 30.0
	add_child(dir_light)

	glow_light = OmniLight3D.new()
	glow_light.position = Vector3(0, dims.y / 2.0 + 0.7, 0)
	glow_light.light_color = Color(0.82, 0.94, 1.0)
	glow_light.light_energy = 2.0
	glow_light.omni_range = maxf(6.0, dims.y * 2.6)
	glow_light.omni_attenuation = 1.5
	add_child(glow_light)

	fill_light = OmniLight3D.new()
	fill_light.position = Vector3(0, dims.y * 0.2, -5.0)
	fill_light.light_color = Color(0.10, 0.44, 0.56)
	fill_light.light_energy = 0.8
	fill_light.omni_range = 20.0
	fill_light.omni_attenuation = 2.0
	add_child(fill_light)

func _build_shell() -> void:
	var w := dims.x
	var h := dims.y
	var d := dims.z
	var top := h / 2.0

	var glass_mat := _transparent(Color(0.75, 0.92, 1.0, 0.07), true, true)
	var glass := _add_box(self, Vector3(w, h, d), Vector3.ZERO, glass_mat)
	glass.name = "glass"
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	var edge := _mat(Color(0.10, 0.31, 0.40), 0.5)
	var t := 0.03
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_box(self, Vector3(t, h, t), Vector3(sx * w / 2.0, 0, sz * d / 2.0), edge)
	for sy in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_box(self, Vector3(w, t, t), Vector3(0, sy * h / 2.0, sz * d / 2.0), edge)
		for sx in [-1.0, 1.0]:
			_add_box(self, Vector3(t, t, d), Vector3(sx * w / 2.0, sy * h / 2.0, 0), edge)

	var rim_mat := _mat(Color(0.04, 0.04, 0.04), 0.6)
	# Open-top rim (four rails), NOT a solid lid. The lamps sit above the tank
	# and must shine through open water; a solid slab made their beams appear
	# to pass through an opaque cover. Front/back rails span the full outer
	# width; side rails fill the remaining depth between them.
	var rim_t := 0.12
	var rim_h := 0.10
	for sz in [-1.0, 1.0]:
		_add_box(self, Vector3(w + 0.15, rim_h, rim_t), Vector3(0, top + rim_h * 0.5, sz * (d + 0.15 - rim_t) * 0.5), rim_mat)
	for sx in [-1.0, 1.0]:
		_add_box(self, Vector3(rim_t, rim_h, d + 0.15 - rim_t * 2.0), Vector3(sx * (w + 0.15 - rim_t) * 0.5, top + rim_h * 0.5, 0), rim_mat)

# ------------------------------------------------------------------ substrate

func _contour(x: float, z: float, W: float, D: float) -> float:
	var h := 0.035
	h += 0.025 * sin(x * 1.8 + 0.6) * cos(z * 1.5 - 0.3)
	h += 0.012 * sin(x * 4.2 - z * 3.1 + 1.1)
	h += 0.32 * _gauss(x, z, -0.85, -0.15, 0.78, 0.60)
	h += 0.28 * _gauss(x, z, 0.95, -0.25, 0.72, 0.62)
	h += 0.22 * _gauss(x, z, -1.15, 0.80, 0.52, 0.38)
	h += 0.19 * _gauss(x, z, 1.08, 0.88, 0.48, 0.34)
	h += 0.09 * _gauss(x, z, 0.15, 1.00, 0.50, 0.28)
	h += 0.15 * _gauss(x, z, -0.15, -0.95, 1.10, 0.40)
	h += 0.06 * _gauss(x, z, 0.15, 0.50, 0.70, 0.45)
	var ex := clampf((W / 2.0 - absf(x)) / 0.10, 0.0, 1.0)
	var ez := clampf((D / 2.0 - absf(z)) / 0.10, 0.0, 1.0)
	var fx := ex * ex * (3.0 - 2.0 * ex)
	var fz := ez * ez * (3.0 - 2.0 * ez)
	return maxf(0.0, h) * fx * fz

func _gauss(x: float, z: float, cx: float, cz: float, sx: float, sz: float) -> float:
	var dx := (x - cx) / sx
	var dz := (z - cz) / sz
	return exp(-0.5 * (dx * dx + dz * dz))

func height_at(x: float, z: float) -> float:
	return _sub_base_y + _contour(x, z, _sub_w, _sub_d)

func height_design(xd: float, zd: float) -> float:
	return height_at(xd * s_design.x, zd * s_design.z) / s_design.y

func _build_substrate() -> void:
	var thickness := 0.20
	var floor_y := -dims.y / 2.0
	_sub_base_y = floor_y + thickness
	_sub_w = dims.x - 0.04
	_sub_d = dims.z - 0.04
	var W := _sub_w
	var D := _sub_d

	var cols_n := 72
	var rows_n := 46
	var hgrid := PackedFloat32Array()
	hgrid.resize((cols_n + 1) * (rows_n + 1))
	var max_h := 0.0
	for iz in range(rows_n + 1):
		var z := lerpf(-D * 0.5, D * 0.5, float(iz) / float(rows_n))
		for ix in range(cols_n + 1):
			var x := lerpf(-W * 0.5, W * 0.5, float(ix) / float(cols_n))
			var h := _contour(x, z, W, D)
			if h > max_h:
				max_h = h
			hgrid[iz * (cols_n + 1) + ix] = h

	var verts := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	var dx_step := W / float(cols_n)
	var dz_step := D / float(rows_n)
	for iz in range(rows_n + 1):
		var v := float(iz) / float(rows_n)
		var z := lerpf(-D * 0.5, D * 0.5, v)
		for ix in range(cols_n + 1):
			var u := float(ix) / float(cols_n)
			var x := lerpf(-W * 0.5, W * 0.5, u)
			var h: float = hgrid[iz * (cols_n + 1) + ix]
			var h_l: float = hgrid[iz * (cols_n + 1) + maxi(ix - 1, 0)]
			var h_r: float = hgrid[iz * (cols_n + 1) + mini(ix + 1, cols_n)]
			var h_u: float = hgrid[maxi(iz - 1, 0) * (cols_n + 1) + ix]
			var h_d: float = hgrid[mini(iz + 1, rows_n) * (cols_n + 1) + ix]
			var dhdx: float = (h_r - h_l) / (2.0 * dx_step)
			var dhdz: float = (h_d - h_u) / (2.0 * dz_step)
			verts.append(Vector3(x, _sub_base_y + h, z))
			normals.append(Vector3(-dhdx, 1.0, -dhdz).normalized())
			var shade_t: float = pow(clampf(h / maxf(max_h, 0.0001), 0.0, 1.0), 0.8)
			colors.append(Color(0.72, 0.74, 0.76).lerp(Color(1.0, 0.985, 0.94), shade_t))
			uvs.append(Vector2(u * 3.0, v * 3.0))

	for iz in range(rows_n):
		for ix in range(cols_n):
			var a := iz * (cols_n + 1) + ix
			var b := a + 1
			var c := a + (cols_n + 1)
			var d2 := c + 1
			indices.append(a)
			indices.append(b)
			indices.append(c)
			indices.append(b)
			indices.append(d2)
			indices.append(c)

	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var top_mesh := ArrayMesh.new()
	top_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	substrate_root = Node3D.new()
	substrate_root.name = "substrate"
	add_child(substrate_root)

	substrate_top_material = _mat(Color(0.69, 0.596, 0.439), 1.0)
	substrate_top_material.vertex_color_use_as_albedo = true
	substrate_top_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	substrate_mesh_instance = MeshInstance3D.new()
	substrate_mesh_instance.mesh = top_mesh
	substrate_mesh_instance.material_override = substrate_top_material
	substrate_mesh_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	substrate_mesh_instance.name = "substrate-top"
	substrate_root.add_child(substrate_mesh_instance)

	substrate_side_material = _mat(Color(0.54, 0.46, 0.33), 1.0)
	var side := _add_box(substrate_root, Vector3(W, thickness, D), Vector3(0, floor_y + thickness * 0.5, 0), substrate_side_material)
	side.name = "substrate-sides"

	substrate_top_y = _sub_base_y + max_h
	fish_floor_y = substrate_top_y + 0.20

# ------------------------------------------------------------------ aquascape

func _rock_material(type: String) -> StandardMaterial3D:
	if rock_materials.has(type):
		return rock_materials[type]
	var col: Color = TSData.STONES.get(type, TSData.STONES["seiryu"])["color"]
	var m := _mat(col, 0.95)
	rock_materials[type] = m
	return m

func _wood_material(type: String) -> StandardMaterial3D:
	if wood_materials.has(type):
		return wood_materials[type]
	var col: Color = TSData.WOODS.get(type, TSData.WOODS["driftwood"])["color"]
	var m := _mat(col, 0.9)
	wood_materials[type] = m
	return m

func _stone_mid(verts: Array, cache: Dictionary, a: int, b: int) -> int:
	var lo: int = mini(a, b)
	var hi: int = maxi(a, b)
	var key := "%d_%d" % [lo, hi]
	if cache.has(key):
		return int(cache[key])
	var m: Vector3 = ((verts[lo] as Vector3) + (verts[hi] as Vector3)).normalized()
	verts.append(m)
	var idx := verts.size() - 1
	cache[key] = idx
	return idx

func _make_faceted_stone_mesh(seed_value: int) -> ArrayMesh:
	# Low-poly subdivided icosahedron with radial jitter + per-face (flat)
	# normals. Gives the angular, cragged silhouette of an Iwagumi seiryu stone
	# instead of the round sphere boulders used by the classic layout.
	var rr := _new_rng(seed_value * 29 + 3)
	var t := (1.0 + sqrt(5.0)) * 0.5
	var verts: Array = [
		Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)
	]
	for i in range(verts.size()):
		verts[i] = (verts[i] as Vector3).normalized()
	var faces: Array = [
		[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11],
		[1, 5, 9], [5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8],
		[3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9],
		[4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]
	]
	var cache := {}
	for fi in range(20):
		var f: Array = faces[fi]
		var a: int = int(f[0])
		var b: int = int(f[1])
		var c: int = int(f[2])
		var ab := _stone_mid(verts, cache, a, b)
		var bc := _stone_mid(verts, cache, b, c)
		var ca := _stone_mid(verts, cache, c, a)
		faces.append([a, ab, ca])
		faces.append([b, bc, ab])
		faces.append([c, ca, bc])
		faces.append([ab, bc, ca])
	var shaped: Array = []
	for v in verts:
		var p: Vector3 = v as Vector3
		shaped.append(Vector3(
			p.x * rr.randf_range(0.82, 1.16) * 0.72,
			p.y * rr.randf_range(0.78, 1.12) * 0.68,
			p.z * rr.randf_range(0.82, 1.16) * 0.72))
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for f in faces:
		for idx in f:
			st.add_vertex(shaped[int(idx)] as Vector3)
	st.generate_normals()
	return st.commit()

func _make_rock(type: String, seed_value: int) -> Node3D:
	if type == "seiryu_iwa":
		var jag := Node3D.new()
		var mat_j := _rock_material(type)
		var main_j := MeshInstance3D.new()
		main_j.mesh = _make_faceted_stone_mesh(seed_value)
		main_j.material_override = mat_j
		jag.add_child(main_j)
		var lobe_j := MeshInstance3D.new()
		lobe_j.mesh = _make_faceted_stone_mesh(seed_value + 77)
		lobe_j.material_override = mat_j
		lobe_j.position = Vector3(0.42, 0.08, 0.08)
		lobe_j.scale = Vector3(0.64, 0.58, 0.62)
		jag.add_child(lobe_j)
		return jag
	var root := Node3D.new()
	var mat := _rock_material(type)
	var r := _new_rng(seed_value * 13 + 7)
	var main_mesh := SphereMesh.new()
	main_mesh.radius = 0.72
	main_mesh.height = 1.30
	main_mesh.radial_segments = 10
	main_mesh.rings = 6
	var mi := MeshInstance3D.new()
	mi.mesh = main_mesh
	mi.material_override = mat
	mi.scale = Vector3(r.randf_range(0.88, 1.08), r.randf_range(0.9, 1.12), r.randf_range(0.85, 1.08))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(mi)
	var lobe := SphereMesh.new()
	lobe.radius = 0.46
	lobe.height = 0.84
	lobe.radial_segments = 7
	lobe.rings = 4
	var lmi := MeshInstance3D.new()
	lmi.mesh = lobe
	lmi.material_override = mat
	lmi.position = Vector3(r.randf_range(0.25, 0.42), r.randf_range(-0.08, 0.16), r.randf_range(-0.2, 0.2))
	lmi.scale = Vector3(r.randf_range(0.8, 1.15), r.randf_range(0.7, 1.0), r.randf_range(0.8, 1.1))
	lmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	root.add_child(lmi)
	if type == "dragon" or type == "lava":
		var lobe2 := MeshInstance3D.new()
		lobe2.mesh = lobe
		lobe2.material_override = mat
		lobe2.position = Vector3(r.randf_range(-0.45, -0.25), r.randf_range(0.0, 0.2), r.randf_range(-0.15, 0.25))
		lobe2.scale = Vector3(r.randf_range(0.6, 0.9), r.randf_range(0.55, 0.8), r.randf_range(0.65, 0.95))
		lobe2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		root.add_child(lobe2)
	return root

func _ornament_add(parent: Node3D, mesh: PrimitiveMesh, mat: Material, pos: Vector3, rot: Vector3 = Vector3.ZERO, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.rotation = rot
	mi.scale = scl
	parent.add_child(mi)
	return mi

func _ornament_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var m := BoxMesh.new(); m.size = size
	return _ornament_add(parent, m, mat, pos, rot)

func _ornament_cyl(parent: Node3D, r_top: float, r_bottom: float, height: float, pos: Vector3, mat: Material, rot: Vector3 = Vector3.ZERO, segments: int = 16) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = r_top; m.bottom_radius = r_bottom; m.height = height
	m.radial_segments = segments; m.rings = 1
	return _ornament_add(parent, m, mat, pos, rot)

func _ornament_sphere(parent: Node3D, radius: float, height: float, pos: Vector3, mat: Material, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = radius; m.height = height; m.radial_segments = 16; m.rings = 8
	return _ornament_add(parent, m, mat, pos, Vector3.ZERO, scl)

func _make_ornament(type: String, seed_value: int) -> Node3D:
	var root := Node3D.new()
	if type == "amphora":
		var terra := _mat(Color(0.64, 0.32, 0.18), 0.82)
		var terra_dark := _mat(Color(0.42, 0.20, 0.11), 0.88)
		var band := _mat(Color(0.13, 0.46, 0.55), 0.42, 0.25)
		var holder := Node3D.new(); holder.rotation.z = 0.24; root.add_child(holder)
		_ornament_sphere(holder, 0.25, 0.56, Vector3(0.0, 0.35, 0.0), terra, Vector3(1.0, 1.12, 1.0))
		_ornament_cyl(holder, 0.115, 0.17, 0.19, Vector3(0.0, 0.68, 0.0), terra)
		_ornament_cyl(holder, 0.242, 0.242, 0.035, Vector3(0.0, 0.36, 0.0), band)
		_ornament_cyl(holder, 0.165, 0.13, 0.055, Vector3(0.0, 0.795, 0.0), band)
		_ornament_cyl(holder, 0.075, 0.12, 0.05, Vector3(0.0, 0.835, 0.0), terra_dark)
		_ornament_cyl(holder, 0.205, 0.18, 0.055, Vector3(0.0, 0.505, 0.0), terra_dark)
	elif type == "lantern":
		var stone := _mat(Color(0.43, 0.46, 0.44), 0.94)
		var dark := _mat(Color(0.25, 0.29, 0.29), 0.9)
		var warm := _mat(Color(1.0, 0.72, 0.30), 0.35)
		warm.emission_enabled = true
		warm.emission = Color(1.0, 0.55, 0.18)
		warm.emission_energy_multiplier = 1.5
		_ornament_box(root, Vector3(0.48, 0.08, 0.48), Vector3(0.0, 0.04, 0.0), dark)
		_ornament_box(root, Vector3(0.16, 0.48, 0.16), Vector3(0.0, 0.32, 0.0), stone)
		_ornament_cyl(root, 0.23, 0.19, 0.07, Vector3(0.0, 0.585, 0.0), stone)
		_ornament_box(root, Vector3(0.32, 0.26, 0.32), Vector3(0.0, 0.75, 0.0), dark)
		_ornament_box(root, Vector3(0.36, 0.15, 0.20), Vector3(0.0, 0.75, 0.0), warm)
		_ornament_box(root, Vector3(0.20, 0.15, 0.36), Vector3(0.0, 0.75, 0.0), warm)
		_ornament_box(root, Vector3(0.48, 0.07, 0.48), Vector3(0.0, 0.915, 0.0), stone)
		_ornament_box(root, Vector3(0.34, 0.06, 0.34), Vector3(0.0, 0.98, 0.0), stone)
		_ornament_sphere(root, 0.07, 0.12, Vector3(0.0, 1.055, 0.0), stone)
	elif type == "bridge":
		var stone := _mat(Color(0.56, 0.57, 0.52), 0.92)
		var dark := _mat(Color(0.39, 0.41, 0.38), 0.94)
		_ornament_box(root, Vector3(0.20, 0.36, 0.34), Vector3(-0.34, 0.18, 0.0), dark)
		_ornament_box(root, Vector3(0.20, 0.36, 0.34), Vector3(0.34, 0.18, 0.0), dark)
		_ornament_box(root, Vector3(0.42, 0.10, 0.36), Vector3(0.0, 0.43, 0.0), stone)
		_ornament_box(root, Vector3(0.34, 0.09, 0.36), Vector3(-0.37, 0.39, 0.0), stone, Vector3(0.0, 0.0, -0.16))
		_ornament_box(root, Vector3(0.34, 0.09, 0.36), Vector3(0.37, 0.39, 0.0), stone, Vector3(0.0, 0.0, 0.16))
		_ornament_cyl(root, 0.12, 0.12, 0.34, Vector3(0.0, 0.27, 0.0), dark, Vector3(0.0, 0.0, PI * 0.5), 12)
		for x in [-0.44, -0.22, 0.0, 0.22, 0.44]:
			for z in [-0.155, 0.155]:
				_ornament_box(root, Vector3(0.05, 0.20, 0.05), Vector3(x, 0.57, z), stone)
		_ornament_box(root, Vector3(0.96, 0.05, 0.055), Vector3(0.0, 0.67, -0.155), stone)
		_ornament_box(root, Vector3(0.96, 0.05, 0.055), Vector3(0.0, 0.67, 0.155), stone)
	elif type == "crystal":
		var base := _mat(Color(0.19, 0.24, 0.27), 0.9)
		_ornament_sphere(root, 0.25, 0.20, Vector3(0.0, 0.06, 0.0), base, Vector3(1.25, 0.7, 1.0))
		var mats: Array = []
		for spec in [[Color(0.18, 0.78, 0.74), 0.25], [Color(0.58, 0.38, 0.92), 0.20], [Color(0.34, 0.88, 0.92), 0.18]]:
			var cm := _mat(spec[0], 0.22, float(spec[1]))
			cm.emission_enabled = true
			cm.emission = spec[0]
			cm.emission_energy_multiplier = 0.8
			mats.append(cm)
		var specs: Array = [
			[Vector3(-0.12, 0.0, 0.02), 0.64, 0.10, Vector3(0.08, 0.0, 0.22)],
			[Vector3(0.12, 0.0, -0.02), 0.54, 0.085, Vector3(-0.08, 0.0, -0.26)],
			[Vector3(-0.03, 0.0, -0.13), 0.40, 0.07, Vector3(0.22, 0.0, 0.05)],
			[Vector3(0.04, 0.0, 0.13), 0.35, 0.06, Vector3(-0.24, 0.0, -0.06)],
			[Vector3(-0.22, 0.0, -0.08), 0.30, 0.055, Vector3(0.18, 0.0, 0.35)],
			[Vector3(0.22, 0.0, 0.08), 0.26, 0.05, Vector3(-0.20, 0.0, -0.38)]
		]
		for i in range(specs.size()):
			var sp: Array = specs[i]
			var base_pos: Vector3 = sp[0]
			var h: float = float(sp[1])
			var m: Material = mats[i % mats.size()]
			_ornament_cyl(root, 0.012, float(sp[2]), h, base_pos + Vector3(0.0, h * 0.44, 0.0), m, sp[3], 5)
	elif type == "chest":
		var wood := _mat(Color(0.30, 0.16, 0.075), 0.88)
		var wood2 := _mat(Color(0.21, 0.105, 0.05), 0.92)
		var gold := _mat(Color(0.88, 0.64, 0.22), 0.32, 0.72)
		_ornament_box(root, Vector3(0.78, 0.07, 0.50), Vector3(0.0, 0.035, 0.0), wood2)
		_ornament_box(root, Vector3(0.74, 0.35, 0.46), Vector3(0.0, 0.19, 0.0), wood)
		_ornament_cyl(root, 0.23, 0.23, 0.74, Vector3(0.0, 0.36, 0.0), wood, Vector3(0.0, 0.0, PI * 0.5), 14)
		for x in [-0.27, 0.27]:
			_ornament_box(root, Vector3(0.06, 0.36, 0.48), Vector3(x, 0.19, 0.0), gold)
		for x in [-0.24, 0.24]:
			_ornament_cyl(root, 0.238, 0.238, 0.055, Vector3(x, 0.36, 0.0), gold, Vector3(0.0, 0.0, PI * 0.5), 14)
		_ornament_box(root, Vector3(0.13, 0.15, 0.04), Vector3(0.0, 0.36, 0.245), gold)
		_ornament_box(root, Vector3(0.03, 0.055, 0.018), Vector3(0.0, 0.36, 0.268), wood2)
		_ornament_cyl(root, 0.07, 0.07, 0.02, Vector3(-0.15, 0.68, -0.06), gold, Vector3(0.18, 0.0, 0.08), 12)
		_ornament_cyl(root, 0.055, 0.055, 0.018, Vector3(0.48, 0.012, 0.19), gold, Vector3.ZERO, 12)
		_ornament_cyl(root, 0.055, 0.055, 0.018, Vector3(0.57, 0.012, 0.05), gold, Vector3.ZERO, 12)
		_ornament_cyl(root, 0.045, 0.045, 0.016, Vector3(0.42, 0.012, -0.23), gold, Vector3.ZERO, 12)
	else:
		_ornament_sphere(root, 0.2, 0.3, Vector3(0.0, 0.15, 0.0), _mat(Color(0.4, 0.42, 0.4), 0.9))
	return root

func _grow_wood(parent: Node3D, mat: Material, base: Vector3, dir: Vector3, length: float, radius: float, depth: int, r: RandomNumberGenerator, spread: float, child_min: int, child_max: int, decay: float) -> void:
	var tip := base + dir.normalized() * length
	_add_cyl_between(parent, base, tip, radius, radius * 0.62, mat, 8)
	if depth <= 0 or child_max <= 0:
		return
	var n := r.randi_range(child_min, child_max)
	for i in range(n):
		var rand_dir := Vector3(r.randf_range(-1, 1), r.randf_range(0.15, 1.0), r.randf_range(-1, 1)).normalized()
		var nd := (dir.normalized() + rand_dir * spread).normalized()
		var nb := base + dir.normalized() * length * r.randf_range(0.68, 0.96)
		var nl := length * decay * r.randf_range(0.62, 0.95)
		var nr := radius * r.randf_range(0.48, 0.62)
		_grow_wood(parent, mat, nb, nd, nl, nr, depth - 1, r, spread, child_min, child_max, decay)

func _make_wood(type: String, seed_value: int) -> Node3D:
	var root := Node3D.new()
	var mat := _wood_material(type)
	var r := _new_rng(seed_value * 17 + 11)
	var trunks := 1
	var trunk_len := 0.46
	var base_r := 0.11
	var max_depth := 2
	var child_min := 1
	var child_max := 2
	var spread := 0.55
	var decay := 0.74
	var lean := 0.55
	match type:
		"spiderwood":
			trunks = 2; trunk_len = 0.40; base_r = 0.055; max_depth = 3
			child_min = 2; child_max = 3; spread = 0.72; decay = 0.66; lean = 0.70
		"manzanita":
			trunks = 1; trunk_len = 0.46; base_r = 0.085; max_depth = 3
			child_min = 2; child_max = 2; spread = 0.82; decay = 0.74; lean = 0.75
		"malaysian":
			trunks = 2; trunk_len = 0.40; base_r = 0.13; max_depth = 2
			child_min = 1; child_max = 2; spread = 0.50; decay = 0.72; lean = 0.80
		"cholla":
			trunks = 1; trunk_len = 0.78; base_r = 0.085; max_depth = 0
			child_min = 0; child_max = 0; spread = 0.40; decay = 0.50; lean = 0.25
		_:
			pass
	for t in range(trunks):
		var ang := r.randf() * TAU
		var tilt := r.randf_range(0.08, 0.22) + lean * 0.12
		var dir := Vector3(cos(ang) * tilt, 1.0, sin(ang) * tilt).normalized()
		var base := Vector3(r.randf_range(-0.12, 0.12), 0.0, r.randf_range(-0.12, 0.12))
		_grow_wood(root, mat, base, dir, trunk_len, base_r, max_depth, r, spread, child_min, child_max, decay)
	return root

func _aquascape_layout(style: String) -> Dictionary:
	match style:
		"iwagumi":
			return {"rocks": IWAGUMI_ROCKS, "woods": [], "plants": IWAGUMI_PLANTS, "monte": IWAGUMI_MONTE, "moss": IWAGUMI_MOSS, "frog": IWAGUMI_FROG}
		"jungle":
			return {"rocks": JUNGLE_ROCKS, "woods": JUNGLE_WOODS, "plants": JUNGLE_PLANTS, "monte": JUNGLE_MONTE, "moss": JUNGLE_MOSS, "frog": JUNGLE_FROG}
		"dutch":
			return {"rocks": DUTCH_ROCKS, "woods": [], "plants": DUTCH_PLANTS, "monte": DUTCH_MONTE, "moss": [], "frog": []}
		"biotope":
			return {"rocks": BIOTOPE_ROCKS, "woods": BIOTOPE_WOODS, "plants": BIOTOPE_PLANTS, "monte": BIOTOPE_MONTE, "moss": BIOTOPE_MOSS, "frog": BIOTOPE_FROG}
		_:
			return {"rocks": ROCK_LAYOUT, "woods": WOOD_LAYOUT, "plants": PLANT_LAYOUT, "monte": MONTE_CARLO_LAYOUT, "moss": JAVA_MOSS_LAYOUT, "frog": FROGBIT_LAYOUT}

func _build_aquascape() -> void:
	aquascape_root = Node3D.new()
	aquascape_root.name = "aquascape"
	aquascape_root.scale = s_design
	add_child(aquascape_root)
	var layout := _aquascape_layout(str(record.get("aquascape", "classic")))
	rock_colliders.clear()
	custom_nodes.clear()
	var custom_items = record.get("customLayout", null)
	if custom_items is Array and not (custom_items as Array).is_empty():
		_build_custom_aquascape(custom_items)
		return

	for rock in layout["rocks"]:
		var node := _make_rock(str(rock["type"]), int(rock["seed"]))
		var x: float = float(rock["x"])
		var z: float = float(rock["z"])
		var sy: float = float(rock["sy"])
		node.position = Vector3(x, height_design(x, z) + sy * 0.65, z)
		node.scale = Vector3(float(rock["sx"]), sy, float(rock["sz"]))
		node.rotation.y = float(rock["ry"])
		aquascape_root.add_child(node)
		# World-space ellipsoid used by fish steering + hard position correction.
		rock_colliders.append({
			"center": Vector3(x * s_design.x, (height_design(x, z) + sy * 0.65) * s_design.y, z * s_design.z),
			"rx": float(rock["sx"]) * 0.82 * s_design.x,
			"ry": sy * 0.80 * s_design.y,
			"rz": float(rock["sz"]) * 0.82 * s_design.z
		})

	for wood in layout["woods"]:
		var node := _make_wood(str(wood["type"]), int(wood["seed"]))
		var x: float = float(wood["x"])
		var z: float = float(wood["z"])
		node.position = Vector3(x, height_design(x, z), z)
		node.scale = Vector3.ONE * float(wood["scale"])
		node.rotation.y = float(wood["ry"])
		aquascape_root.add_child(node)

	for pl in layout["plants"]:
		var x: float = float(pl["x"])
		var z: float = float(pl["z"])
		var off_v: float = float(pl["off"])
		# Ground-rooted plants are pushed a little below the substrate surface
		# so their bases are visibly planted, not sitting on top of the sand.
		var abs_y: float = height_design(x, z) + off_v - (0.018 if off_v <= 0.05 else 0.0)
		_add_plant_abs(str(pl["kind"]), int(pl["seed"]), x, abs_y, z, float(pl["scale"]), float(pl["ry"]), pl["opts"])

	for mc in layout["monte"]:
		var x: float = float(mc["x"])
		var z: float = float(mc["z"])
		var mopts: Dictionary = (mc["opts"] as Dictionary).duplicate(true)
		var mscale: float = float(mc.get("scale", 1.0))
		var may: float = height_design(x, z) + 0.012
		mopts["center_x"] = x
		mopts["center_z"] = z
		mopts["scale_val"] = mscale
		mopts["abs_y"] = may
		_add_plant_abs("montecarlo", int(mc["seed"]), x, may, z, mscale, 0.0, mopts)

	for moss in layout["moss"]:
		var x: float = float(moss["x"])
		var z: float = float(moss["z"])
		_add_plant_abs("javamoss", int(moss["seed"]), x, height_design(x, z) + float(moss["off"]), z, 1.0, 0.0, moss["opts"])

	var surface_y: float = (dims.y / 2.0 - 0.22) / s_design.y
	for fb in layout["frog"]:
		_add_plant_abs("frogbit", int(fb["seed"]), float(fb["x"]), surface_y, float(fb["z"]), float(fb["scale"]), float(fb["ry"]), {"floating": true})

func rebuild_custom_aquascape() -> void:
	if aquascape_root != null and is_instance_valid(aquascape_root):
		aquascape_root.queue_free()
	plant_sway.clear()
	rock_colliders.clear()
	custom_nodes.clear()
	_build_aquascape()

func _build_custom_aquascape(items: Array) -> void:
	var surface_y: float = (dims.y / 2.0 - 0.22) / s_design.y
	for idx in range(items.size()):
		var it = items[idx]
		if not (it is Dictionary):
			continue
		var kind: String = str(it.get("kind", "rock"))
		var type: String = str(it.get("type", "seiryu_iwa"))
		var x: float = float(it.get("x", 0.0))
		var z: float = float(it.get("z", 0.0))
		var yaw: float = float(it.get("yaw", 0.0))
		var sc: float = clampf(float(it.get("scale", 1.0)), 0.25, 2.5)
		var id: String = str(it.get("id", "item_%d" % idx))
		var seed_value: int = int(it.get("seed", 137 + idx * 31))
		var node: Node3D = null
		if kind == "rock":
			node = _make_rock(type, seed_value)
			node.position = Vector3(x, height_design(x, z) + sc * 0.65, z)
			node.scale = Vector3.ONE * sc
			node.rotation.y = yaw
			aquascape_root.add_child(node)
			rock_colliders.append({
				"center": Vector3(x * s_design.x, (height_design(x, z) + sc * 0.65) * s_design.y, z * s_design.z),
				"rx": sc * 0.82 * s_design.x, "ry": sc * 0.80 * s_design.y, "rz": sc * 0.82 * s_design.z
			})
		elif kind == "wood":
			node = _make_wood(type, seed_value)
			node.position = Vector3(x, height_design(x, z), z)
			node.scale = Vector3.ONE * sc
			node.rotation.y = yaw
			aquascape_root.add_child(node)
		elif kind == "ornament":
			node = _make_ornament(type, seed_value)
			node.position = Vector3(x, height_design(x, z), z)
			node.scale = Vector3.ONE * sc
			node.rotation.y = yaw
			aquascape_root.add_child(node)
		elif kind == "plant":
			var opts: Dictionary = {"height": 0.72}
			if type == "montecarlo":
				var may: float = height_design(x, z) + 0.012
				opts = {"count": 70, "radius": 0.34, "rect": false, "center_x": x, "center_z": z, "scale_val": sc, "abs_y": may}
				node = _add_plant_abs("montecarlo", seed_value, x, may, z, sc, yaw, opts)
			elif type == "frogbit":
				node = _add_plant_abs("frogbit", seed_value, x, surface_y, z, sc, yaw, {"floating": true})
			elif type == "javamoss":
				node = _add_plant_abs("javamoss", seed_value, x, height_design(x, z) + 0.01, z, sc, yaw, opts)
			else:
				node = _add_plant_abs(type, seed_value, x, height_design(x, z) - 0.018, z, sc, yaw, opts)
		if node != null:
			custom_nodes.append({"id": id, "node": node, "kind": kind, "type": type, "x": x, "z": z, "yaw": yaw, "scale": sc})

func _ensure_plant_material(kind: String) -> StandardMaterial3D:
	if plant_materials.has(kind):
		return plant_materials[kind]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color.WHITE
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.72
	m.metallic = 0.0
	plant_materials[kind] = m
	return m

func _add_plant_abs(kind: String, seed_value: int, x: float, abs_y: float, z: float, scale_val: float, yaw: float, opts: Dictionary) -> Node3D:
	var mesh := _make_plant_mesh(kind, seed_value, opts)
	if mesh == null:
		return null
	var holder := Node3D.new()
	holder.position = Vector3(x, abs_y, z)
	holder.rotation.y = yaw
	holder.scale = Vector3.ONE * scale_val
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var pm := ShaderMaterial.new()
	pm.shader = PLANT_SWAY_SHADER
	var local_h: float = maxf(0.10, mesh.get_aabb().end.y)
	pm.set_shader_parameter("uHeight", local_h)
	pm.set_shader_parameter("uGust", Vector2.ZERO)
	pm.set_shader_parameter("uTint", Color.WHITE)
	mi.material_override = pm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	holder.add_child(mi)
	aquascape_root.add_child(holder)
	var amp := 0.030
	if kind == "frogbit":
		amp = 0.010
	elif kind == "montecarlo":
		amp = 0.008
	elif kind == "javamoss":
		amp = 0.012
	plant_sway.append({
		"node": holder, "yaw": yaw, "base_y": abs_y,
		"mat": pm, "height_local": local_h, "gust": Vector2.ZERO, "gust_vel": Vector2.ZERO,
		"kind": kind, "world_pos": aquascape_root.to_global(holder.position),
		"amp": amp, "freq": 0.9 + float(seed_value % 7) * 0.06,
		"phase": float(seed_value) * 0.37,
		"bob": 0.016 if kind == "frogbit" else 0.0,
		"react_radius": (0.62 if kind != "frogbit" else 0.34) * scale_val,
		"react_height": (maxf(0.45, float(opts.get("height", 0.72))) * scale_val * s_design.y) if kind not in ["montecarlo", "javamoss"] else 0.16,
		"react_gain": 0.0 if kind in ["montecarlo", "javamoss"] else (0.32 if kind == "frogbit" else 0.55)
	})
	pm.set_shader_parameter("uAmp", local_h * amp * 1.55)
	pm.set_shader_parameter("uFreq", 0.9 + float(seed_value % 7) * 0.06)
	pm.set_shader_parameter("uPhase", float(seed_value) * 0.37)
	return holder

# ------------------------------------------------------------------ plants

func _leaf_ribbon(st: SurfaceTool, base: Vector3, dir: Vector3, side: Vector3, length: float, width: float, c_base: Color, c_tip: Color, segs: int, bend: Vector3) -> void:
	var d := dir.normalized()
	var s := side.normalized()
	if s.length_squared() < 0.00001:
		s = Vector3.RIGHT
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var prev_c := c_base
	for i in range(segs + 1):
		var t := float(i) / float(segs)
		var c := base + d * length * t + bend * (t * t)
		var w := width * (1.0 - 0.85 * t) * (0.85 + 0.15 * sin(t * PI))
		var off := s * (w * 0.5)
		var l := c - off
		var rr := c + off
		var col := c_base.lerp(c_tip, t)
		if i > 0:
			st.set_color(prev_c); st.add_vertex(prev_l)
			st.set_color(prev_c); st.add_vertex(prev_r)
			st.set_color(col); st.add_vertex(l)
			st.set_color(prev_c); st.add_vertex(prev_r)
			st.set_color(col); st.add_vertex(rr)
			st.set_color(col); st.add_vertex(l)
		prev_l = l
		prev_r = rr
		prev_c = col

func _commit_plant(st: SurfaceTool) -> ArrayMesh:
	st.generate_normals()
	return st.commit()

func _leaf_pair(kind: String) -> Array:
	var pair: Array = LEAF_COLORS.get(kind, LEAF_COLORS["vallisneria"])
	return pair

func _make_plant_mesh(kind: String, seed_value: int, opts: Dictionary) -> ArrayMesh:
	match kind:
		"vallisneria": return _mesh_vallisneria(seed_value, opts)
		"egeria": return _mesh_egeria(seed_value, opts)
		"javafern": return _mesh_javafern(seed_value, opts)
		"bucephalandra": return _mesh_bucephalandra(seed_value, opts)
		"anubias": return _mesh_anubias(seed_value, opts)
		"cryptocoryne": return _mesh_cryptocoryne(seed_value, opts)
		"rotala": return _mesh_rotala(seed_value, opts)
		"frogbit": return _mesh_frogbit(seed_value, opts)
		"montecarlo": return _mesh_montecarlo(seed_value, opts)
		"javamoss": return _mesh_javamoss(seed_value, opts)
	return null

func _mesh_vallisneria(seed_value: int, opts: Dictionary) -> ArrayMesh:
	var r := _new_rng(seed_value * 997 + 5)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pair := _leaf_pair("vallisneria")
	var n: int = int(opts.get("leaves", 8))
	var height: float = float(opts.get("height", 2.4))
	for i in range(n):
		var length: float = height * (0.72 + r.randf() * 0.32)
		var yaw := r.randf() * TAU
		var lean := 0.22 + r.randf() * 0.22
		var dir := Vector3(sin(yaw) * lean, 1.0, cos(yaw) * lean).normalized()
		var side := Vector3(cos(yaw), 0.0, -sin(yaw))
		var base := Vector3(sin(yaw) * r.randf() * 0.08, 0.0, cos(yaw) * r.randf() * 0.08)
		var bend := Vector3(sin(yaw), 0.0, cos(yaw)) * length * 0.17
		_leaf_ribbon(st, base, dir, side, length, r.randf_range(0.055, 0.095), pair[0], pair[1], 6, bend)
	return _commit_plant(st)

func _mesh_egeria(seed_value: int, opts: Dictionary) -> ArrayMesh:
	var r := _new_rng(seed_value * 991 + 3)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pair := _leaf_pair("egeria")
	var stems: int = int(opts.get("stems", 4))
	var height: float = float(opts.get("height", 1.92))
	for s in range(stems):
		var ang := r.randf() * TAU
		var base := Vector3(cos(ang) * r.randf() * 0.12, 0.0, sin(ang) * r.randf() * 0.12)
		var tilt := Vector3(cos(ang) * 0.08, 1.0, sin(ang) * 0.08).normalized()
		_leaf_ribbon(st, base, tilt, Vector3(cos(ang + 1.57), 0.0, sin(ang + 1.57)), height, 0.026, pair[0] * 0.82, pair[0] * 1.05, 5, Vector3.ZERO)
		var nodes := 8
		for j in range(nodes):
			var t := float(j + 1) / float(nodes + 1)
			var center := base + tilt * height * t
			for k in range(3):
				var lyaw := ang + float(j) * 0.9 + float(k) * TAU / 3.0
				var ldir := Vector3(cos(lyaw), 0.45, sin(lyaw)).normalized()
				var lside := Vector3(-sin(lyaw), 0.0, cos(lyaw))
				_leaf_ribbon(st, center, ldir, lside, 0.17 * (1.0 - 0.35 * t), 0.055, pair[0], pair[1], 2, Vector3(cos(lyaw), 0.04, sin(lyaw)) * 0.04)
	return _commit_plant(st)

func _mesh_javafern(seed_value: int, opts: Dictionary) -> ArrayMesh:
	var r := _new_rng(seed_value * 977 + 9)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pair := _leaf_pair("javafern")
	for i in range(8):
		var yaw := float(i) * 0.79 + r.randf_range(-0.2, 0.2)
		var dir := Vector3(cos(yaw) * 0.78, 0.55 + r.randf() * 0.25, sin(yaw) * 0.78).normalized()
		var side := Vector3(-sin(yaw), 0.0, cos(yaw))
		var base := Vector3(cos(yaw) * 0.08, 0.02, sin(yaw) * 0.08)
		var length := r.randf_range(0.40, 0.60)
		_leaf_ribbon(st, base, dir, side, length, r.randf_range(0.13, 0.17), pair[0], pair[1], 5, Vector3(cos(yaw), 0.05, sin(yaw)) * 0.10)
	return _commit_plant(st)

func _mesh_bucephalandra(seed_value: int, opts: Dictionary) -> ArrayMesh:
	var r := _new_rng(seed_value * 983 + 4)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pair := _leaf_pair("bucephalandra")
	for i in range(10):
		var yaw := float(i) * 0.63 + r.randf_range(-0.25, 0.25)
		var dir := Vector3(cos(yaw) * 0.72, 0.62 + r.randf() * 0.3, sin(yaw) * 0.72).normalized()
		var side := Vector3(-sin(yaw), 0.0, cos(yaw))
		var base := Vector3(cos(yaw) * r.randf() * 0.10, 0.0, sin(yaw) * r.randf() * 0.10)
		_leaf_ribbon(st, base, dir, side, r.randf_range(0.16, 0.27), r.randf_range(0.07, 0.11), pair[0], pair[1], 3, Vector3(cos(yaw), 0.05, sin(yaw)) * 0.05)
	return _commit_plant(st)

func _mesh_anubias(seed_value: int, opts: Dictionary) -> ArrayMesh:
	var r := _new_rng(seed_value * 967 + 2)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pair := _leaf_pair("anubias")
	for i in range(6):
		var yaw := float(i) * 1.05 + r.randf_range(-0.2, 0.2)
		var dir := Vector3(cos(yaw) * 0.62, 0.72 + r.randf() * 0.18, sin(yaw) * 0.62).normalized()
		var side := Vector3(-sin(yaw), 0.0, cos(yaw))
		var base := Vector3(cos(yaw) * 0.06, 0.0, sin(yaw) * 0.06)
		_leaf_ribbon(st, base, dir, side, r.randf_range(0.26, 0.38), r.randf_range(0.14, 0.19), pair[0], pair[1], 4, Vector3(cos(yaw), 0.03, sin(yaw)) * 0.06)
	return _commit_plant(st)

func _mesh_cryptocoryne(seed_value: int, opts: Dictionary) -> ArrayMesh:
	var r := _new_rng(seed_value * 953 + 6)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pair := _leaf_pair("cryptocoryne")
	for i in range(8):
		var yaw := float(i) * 0.79 + r.randf_range(-0.2, 0.2)
		var dir := Vector3(cos(yaw) * 0.40, 0.9, sin(yaw) * 0.40).normalized()
		var side := Vector3(-sin(yaw), 0.0, cos(yaw))
		var base := Vector3(cos(yaw) * r.randf() * 0.10, 0.0, sin(yaw) * r.randf() * 0.10)
		_leaf_ribbon(st, base, dir, side, r.randf_range(0.44, 0.65), r.randf_range(0.10, 0.14), pair[0], pair[1], 5, Vector3(cos(yaw), -0.05, sin(yaw)) * 0.10)
	return _commit_plant(st)

func _mesh_rotala(seed_value: int, opts: Dictionary) -> ArrayMesh:
	var r := _new_rng(seed_value * 941 + 8)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stems: int = int(opts.get("stems", 3))
	var height: float = float(opts.get("height", 1.0))
	var green := _leaf_pair("rotala_green")
	var pink := _leaf_pair("rotala_pink")
	var tint: String = str(opts.get("tint", "mix"))
	var leaf_size: float = float(opts.get("leaf_size", 1.0))
	var chosen: Array = []
	if tint == "red":
		chosen = _leaf_pair("rotala_red")
	elif tint == "orange":
		chosen = _leaf_pair("rotala_orange")
	elif tint == "lime":
		chosen = _leaf_pair("rotala_lime")
	elif tint == "green":
		chosen = green
	elif tint == "pink":
		chosen = pink
	for s in range(stems):
		var ang := r.randf() * TAU
		var base := Vector3(cos(ang) * r.randf() * 0.14, 0.0, sin(ang) * r.randf() * 0.14)
		var dir := Vector3(cos(ang) * 0.14, 1.0, sin(ang) * 0.14).normalized()
		var stem_pair: Array = chosen if not chosen.is_empty() else green
		_leaf_ribbon(st, base, dir, Vector3(cos(ang + 1.57), 0.0, sin(ang + 1.57)), height, 0.022, stem_pair[0] * 0.8, stem_pair[1] * 0.85, 4, Vector3.ZERO)
		var nodes := 9
		for j in range(nodes):
			var t := float(j + 1) / float(nodes + 1)
			var center := base + dir * height * t
			for k in range(2):
				var lyaw := ang + float(j) * 1.4 + float(k) * PI
				var pair: Array = chosen if not chosen.is_empty() else (pink if ((j + s + k) % 3 == 0) else green)
				var ldir := Vector3(cos(lyaw) * 0.72, 0.55, sin(lyaw) * 0.72).normalized()
				var lside := Vector3(-sin(lyaw), 0.0, cos(lyaw))
				_leaf_ribbon(st, center, ldir, lside, 0.12 * leaf_size * (1.0 - 0.25 * t), 0.045 * leaf_size, pair[0], pair[1], 2, Vector3.ZERO)
	return _commit_plant(st)

func _mesh_frogbit(seed_value: int, opts: Dictionary) -> ArrayMesh:
	var r := _new_rng(seed_value * 919 + 5)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pair := _leaf_pair("frogbit")
	for i in range(8):
		var yaw := float(i) * 0.79 + r.randf_range(-0.22, 0.22)
		var dir := Vector3(cos(yaw) * 0.9, 0.12 + r.randf() * 0.12, sin(yaw) * 0.9).normalized()
		var side := Vector3(-sin(yaw), 0.0, cos(yaw))
		var base := Vector3(cos(yaw) * 0.05, 0.0, sin(yaw) * 0.05)
		_leaf_ribbon(st, base, dir, side, r.randf_range(0.16, 0.23), r.randf_range(0.14, 0.18), pair[0], pair[1], 3, Vector3(cos(yaw), 0.02, sin(yaw)) * 0.04)
	var root_c0 := Color(0.78, 0.80, 0.68)
	var root_c1 := Color(0.55, 0.60, 0.40)
	for i in range(6):
		var yaw := r.randf() * TAU
		var base := Vector3(cos(yaw) * r.randf() * 0.1, 0.0, sin(yaw) * r.randf() * 0.1)
		var dir := Vector3(cos(yaw) * 0.12, -1.0, sin(yaw) * 0.12).normalized()
		_leaf_ribbon(st, base, dir, Vector3(cos(yaw), 0.0, sin(yaw)), r.randf_range(0.22, 0.38), 0.016, root_c0, root_c1, 3, Vector3.ZERO)
	return _commit_plant(st)

func _mesh_montecarlo(seed_value: int, opts: Dictionary) -> ArrayMesh:
	var r := _new_rng(seed_value * 887 + 2)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pair := _leaf_pair("montecarlo")
	var rx: float = float(opts.get("radiusX", 0.5))
	var rz: float = float(opts.get("radiusZ", 0.2))
	var count: int = int(opts.get("count", 220))
	var rect: bool = bool(opts.get("rect", false))
	var conform: bool = opts.has("center_x")
	var cx: float = float(opts.get("center_x", 0.0))
	var cz: float = float(opts.get("center_z", 0.0))
	var sv: float = maxf(float(opts.get("scale_val", 1.0)), 0.001)
	var abs_y: float = float(opts.get("abs_y", 0.0))
	for i in range(count):
		var bx: float
		var bz: float
		if rect:
			bx = r.randf_range(-rx, rx)
			bz = r.randf_range(-rz, rz)
		else:
			var ang := r.randf() * TAU
			var rad := sqrt(r.randf())
			bx = cos(ang) * rad * rx
			bz = sin(ang) * rad * rz
		var yaw := r.randf() * TAU
		var dir := Vector3(sin(yaw) * 0.25, 0.9, cos(yaw) * 0.25).normalized()
		var side := Vector3(cos(yaw), 0.0, -sin(yaw))
		var base_y: float = 0.012 + r.randf() * 0.035
		if conform:
			# Follow the actual contoured substrate under every leaf; embed the
			# root ~1.2 cm into the sand so no carpet leaf floats above a dip.
			var ground: float = height_design(cx + bx * sv, cz + bz * sv)
			base_y = (ground - 0.012 + r.randf() * 0.010 - abs_y) / sv
		var base := Vector3(bx, base_y, bz)
		_leaf_ribbon(st, base, dir, side, r.randf_range(0.07, 0.12), r.randf_range(0.055, 0.08), pair[0], pair[1], 2, Vector3.ZERO)
	return _commit_plant(st)

func _mesh_javamoss(seed_value: int, opts: Dictionary) -> ArrayMesh:
	var r := _new_rng(seed_value * 857 + 3)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pair := _leaf_pair("javamoss")
	var rx: float = float(opts.get("radiusX", 0.22))
	var ry: float = float(opts.get("radiusY", 0.10))
	var rz: float = float(opts.get("radiusZ", 0.16))
	var count: int = int(opts.get("count", 260))
	for i in range(count):
		var ang := r.randf() * TAU
		var rad := sqrt(r.randf())
		var base := Vector3(cos(ang) * rad * rx, r.randf() * ry * 1.6 - 0.03, sin(ang) * rad * rz)
		var yaw := r.randf() * TAU
		var dir := Vector3(cos(yaw) * 0.75, 0.35 + r.randf() * 0.5, sin(yaw) * 0.75).normalized()
		var side := Vector3(-sin(yaw), 0.0, cos(yaw))
		_leaf_ribbon(st, base, dir, side, r.randf_range(0.05, 0.09), r.randf_range(0.025, 0.04), pair[0], pair[1], 1, Vector3.ZERO)
	return _commit_plant(st)

# ------------------------------------------------------------------ equipment

func _make_filter(kind: String) -> Node3D:
	var g := Node3D.new()
	g.name = "filter-" + kind
	var dark := _mat(Color(0.07, 0.09, 0.10), 0.55, 0.15)
	var charcoal := _mat(Color(0.10, 0.13, 0.14), 0.62)
	var white := _mat(Color(0.85, 0.87, 0.85), 0.5)
	var lightgray := _mat(Color(0.68, 0.72, 0.73), 0.5, 0.1)
	var steel := _mat(Color(0.66, 0.70, 0.73), 0.22, 0.85)
	var clear := _transparent(Color(0.84, 0.96, 0.98, 0.28), false, false)
	match kind:
		"hob":
			_add_box(g, Vector3(0.55, 0.42, 0.26), Vector3(-1.35, 1.63, -1.64), dark)
			_add_box(g, Vector3(0.50, 0.035, 0.28), Vector3(-1.35, 1.86, -1.64), charcoal)
			_add_cyl(g, 0.025, 0.025, 0.98, Vector3(-1.04, 1.02, -1.45), charcoal, Vector3.ZERO)
			_add_box(g, Vector3(0.22, 0.045, 0.12), Vector3(-0.92, 1.48, -1.33), dark)
			_add_box(g, Vector3(0.06, 0.08, 0.27), Vector3(-1.07, 1.82, -1.65), charcoal)
		"hobCanister":
			_add_box(g, Vector3(0.44, 0.56, 0.27), Vector3(1.28, 1.58, -1.64), clear)
			_add_box(g, Vector3(0.38, 0.035, 0.22), Vector3(1.28, 1.48, -1.64), charcoal)
			_add_box(g, Vector3(0.38, 0.035, 0.22), Vector3(1.28, 1.66, -1.64), charcoal)
			_add_box(g, Vector3(0.47, 0.04, 0.29), Vector3(1.28, 1.89, -1.64), dark)
			_add_cyl(g, 0.023, 0.023, 0.98, Vector3(0.97, 1.02, -1.45), charcoal, Vector3.ZERO)
			_add_box(g, Vector3(0.20, 0.045, 0.12), Vector3(0.90, 1.48, -1.34), charcoal)
		"canister":
			_add_cyl(g, 0.22, 0.22, 0.52, Vector3(1.58, 1.60, -1.82), dark)
			_add_cyl(g, 0.24, 0.24, 0.05, Vector3(1.58, 1.88, -1.82), charcoal)
			_add_cyl(g, 0.13, 0.13, 0.06, Vector3(1.58, 1.92, -1.82), charcoal)
			_add_cyl(g, 0.020, 0.020, 0.92, Vector3(0.82, 0.98, -1.36), steel, Vector3.ZERO)
			_add_cyl(g, 0.020, 0.020, 0.92, Vector3(1.04, 0.98, -1.32), steel, Vector3.ZERO)
			_add_box(g, Vector3(0.12, 0.05, 0.38), Vector3(1.24, 1.48, -1.55), charcoal)
		"filterBox":
			_add_box(g, Vector3(0.35, 0.48, 0.26), Vector3(1.72, 1.18, -1.28), dark)
			for yy in [1.02, 1.14, 1.26]:
				_add_box(g, Vector3(0.28, 0.025, 0.012), Vector3(1.72, yy, -1.145), lightgray)
			_add_box(g, Vector3(0.39, 0.035, 0.29), Vector3(1.72, 1.43, -1.28), charcoal)
		"fishToilet":
			_add_box(g, Vector3(0.42, 0.36, 0.30), Vector3(-1.68, 1.04, -1.25), lightgray)
			_add_box(g, Vector3(0.46, 0.04, 0.33), Vector3(-1.68, 1.24, -1.25), white)
			for yy in [0.95, 1.05, 1.15]:
				_add_box(g, Vector3(0.30, 0.028, 0.012), Vector3(-1.68, yy, -1.095), dark)
		_:
			pass
	# Visible outlet current: tiny bright bubbles/droplets leaving each filter
	# outlet. HOB/canister jet across the water, filter box/ fish toilet seep.
	var flow := CPUParticles3D.new()
	flow.name = "filter-flow"
	flow.amount = 46
	flow.lifetime = 1.6
	flow.preprocess = 1.2
	flow.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	flow.emission_box_extents = Vector3(0.04, 0.035, 0.04)
	flow.local_coords = false
	flow.gravity = Vector3(0.0, -0.20, 0.0)
	flow.initial_velocity_min = 0.25
	flow.initial_velocity_max = 0.42
	flow.scale_amount_min = 0.55
	flow.scale_amount_max = 1.15
	flow.color = Color(0.74, 0.93, 1.0, 0.72)
	var fm := SphereMesh.new()
	fm.radius = 0.012
	fm.height = 0.024
	fm.radial_segments = 5
	fm.rings = 2
	flow.mesh = fm
	flow.material_override = _transparent(Color(0.74, 0.93, 1.0, 0.72), false, true)
	flow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	match kind:
		"hob":
			flow.position = Vector3(-0.95, 1.45, -1.30)
			flow.direction = Vector3(0.90, -0.32, 0.22)
			flow.spread = 18.0
			flow.amount = 54
			flow.initial_velocity_min = 0.32; flow.initial_velocity_max = 0.55
		"hobCanister":
			flow.position = Vector3(0.92, 1.44, -1.28)
			flow.direction = Vector3(-0.78, -0.28, 0.42)
			flow.spread = 20.0
			flow.amount = 60
			flow.initial_velocity_min = 0.36; flow.initial_velocity_max = 0.60
		"canister":
			flow.position = Vector3(0.84, 1.46, -1.30)
			flow.direction = Vector3(-0.85, -0.32, 0.35)
			flow.spread = 16.0
			flow.amount = 80
			flow.initial_velocity_min = 0.42; flow.initial_velocity_max = 0.72
		"filterBox":
			flow.position = Vector3(1.60, 1.16, -1.05)
			flow.direction = Vector3(-0.62, -0.08, 0.78)
			flow.spread = 30.0
			flow.amount = 38
			flow.initial_velocity_min = 0.16; flow.initial_velocity_max = 0.30
		"fishToilet":
			flow.position = Vector3(-1.55, 1.08, -1.03)
			flow.direction = Vector3(0.55, -0.10, 0.82)
			flow.spread = 32.0
			flow.amount = 26
			flow.initial_velocity_min = 0.12; flow.initial_velocity_max = 0.24
		_:
			pass
	g.add_child(flow)
	filter_flow_nodes[kind] = flow
	return g

func _make_co2_group(kind: String, surface_y: float) -> Node3D:
	var g := Node3D.new()
	g.name = "co2-" + kind
	if kind == "none":
		return g
	var tube_col := Color(0.85, 0.81, 0.57, 0.78) if kind == "diy" else Color(0.31, 0.66, 0.56, 0.78)
	var tube_mat := _transparent(tube_col, false, false)
	var diff_mat := _mat(Color(0.70, 0.74, 0.75), 0.45, 0.1) if kind == "diy" else _mat(Color(0.92, 0.92, 0.89), 0.95)
	var pts := [
		Vector3(1.92, 1.60, -1.28), Vector3(1.92, 0.84, -1.15),
		Vector3(1.90, surface_y + 0.36, -1.02), Vector3(1.88, surface_y + 0.10, -0.96)
	]
	for i in range(pts.size() - 1):
		_add_cyl_between(g, pts[i], pts[i + 1], 0.012, 0.012, tube_mat, 6)
	_add_cyl(g, 0.055, 0.060, 0.11, Vector3(1.88, surface_y + 0.095, -0.96), diff_mat)
	_add_cyl(g, 0.075, 0.075, 0.025, Vector3(1.88, surface_y + 0.0125, -0.96), _mat(Color(0.08, 0.09, 0.10), 0.5, 0.15))
	var valve_mat := _mat(Color(0.70, 0.74, 0.75), 0.3, 0.7) if kind == "diy" else _mat(Color(0.66, 0.70, 0.73), 0.22, 0.85)
	_add_cyl(g, 0.026, 0.026, 0.09, Vector3(1.92, 1.63, -1.28), valve_mat)
	return g

func _build_equipment() -> void:
	equipment_root = Node3D.new()
	equipment_root.name = "equipment"
	equipment_root.scale = s_design
	add_child(equipment_root)
	for kind in TSData.FILTER_ORDER:
		var fg := _make_filter(kind)
		fg.visible = false
		equipment_root.add_child(fg)
		filter_groups[kind] = fg
	var surface_y := height_design(1.88, -0.96)
	for kind in TSData.CO2_ORDER:
		var cg := _make_co2_group(kind, surface_y)
		cg.visible = false
		equipment_root.add_child(cg)
		co2_groups[kind] = cg
	co2_diffuser_actual = Vector3(1.88 * s_design.x, (surface_y + 0.10) * s_design.y, -0.96 * s_design.z)

func set_filter(kind: String) -> void:
	if not filter_groups.has(kind):
		kind = "hob"
	for key in filter_groups:
		filter_groups[key].visible = (key == kind)
	for key in filter_flow_nodes:
		(filter_flow_nodes[key] as CPUParticles3D).emitting = (key == kind) and bool(record.get("sim", {}).get("filter", true))

func set_filter_flow(on: bool) -> void:
	var active := str(record.get("sim", {}).get("filterType", "hob"))
	for key in filter_flow_nodes:
		var node := filter_flow_nodes[key] as CPUParticles3D
		node.emitting = on and key == active

func set_co2_system(kind: String) -> void:
	if not co2_groups.has(kind):
		kind = "none"
	co2_system = kind
	for key in co2_groups:
		co2_groups[key].visible = (key == kind)

func set_co2_active(active: bool) -> void:
	co2_active = bool(active) and co2_system != "none"
	if co2_bubbles != null:
		co2_bubbles.emitting = co2_active

# ------------------------------------------------------------------ lighting fixtures

func _strip_material(tint: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(tint.r, tint.g, tint.b, 1.0)
	return m

func _register_strip(model: String, mi: MeshInstance3D, tint: Color) -> void:
	if not light_strips.has(model):
		light_strips[model] = []
	light_strips[model].append(mi.material_override)

func _build_lighting() -> void:
	var w := dims.x
	var d := dims.z
	var top := dims.y / 2.0
	var housing := _mat(Color(0.043, 0.067, 0.078), 0.5, 0.35)
	var leg := _mat(Color(0.075, 0.106, 0.122), 0.6, 0.2)
	var fixtures := {}

	fixtures["nanoClip"] = _make_nano_clip(w, top, housing, leg)
	fixtures["slimLed"] = _make_slim_led(w, top, housing, leg)
	fixtures["fullSpectrum"] = _make_full_spectrum(w, top, housing, leg)
	fixtures["pendant"] = _make_pendant(w, top, housing, leg)
	fixtures["twinBar"] = _make_twin_bar(w, top, housing, leg)

	for key in fixtures:
		var fg: Node3D = fixtures[key]
		fg.visible = false
		add_child(fg)
		light_fixtures[key] = fg

func _make_nano_clip(w: float, top: float, housing: Material, leg: Material) -> Node3D:
	var g := Node3D.new()
	var bar_w: float = maxf(0.9, minf(w * 0.58, 2.4))
	var bar_y := top + 0.52
	var arm_x := w / 2.0 + 0.035
	_add_box(g, Vector3(bar_w, 0.05, 0.20), Vector3(0, bar_y, 0), housing)
	var strip := _add_box(g, Vector3(bar_w * 0.84, 0.012, 0.14), Vector3(0, bar_y - 0.034, 0), _strip_material(TSData.LIGHTS["nanoClip"]["tint"]))
	_register_strip("nanoClip", strip, TSData.LIGHTS["nanoClip"]["tint"])
	_add_box(g, Vector3(0.045, 0.50, 0.07), Vector3(arm_x, top + 0.25, 0), leg)
	_add_box(g, Vector3(0.075, 0.04, 0.18), Vector3(arm_x, top + 0.02, 0), leg)
	var bracket_w: float = maxf(0.08, arm_x - bar_w / 2.0)
	_add_box(g, Vector3(bracket_w, 0.045, 0.07), Vector3(bar_w / 2.0 + bracket_w / 2.0, bar_y, 0), leg)
	return g

func _make_slim_led(w: float, top: float, housing: Material, leg: Material) -> Node3D:
	var g := Node3D.new()
	var bar_w := w * 0.82
	var y := top + 0.24
	_add_box(g, Vector3(bar_w, 0.065, 0.26), Vector3(0, y, 0), housing)
	var strip := _add_box(g, Vector3(bar_w * 0.92, 0.012, 0.18), Vector3(0, y - 0.043, 0), _strip_material(TSData.LIGHTS["slimLed"]["tint"]))
	_register_strip("slimLed", strip, TSData.LIGHTS["slimLed"]["tint"])
	for s in [-1.0, 1.0]:
		_add_box(g, Vector3(0.055, 0.21, 0.12), Vector3(s * (bar_w / 2.0 - 0.06), top + 0.105, 0), leg)
	return g

func _make_full_spectrum(w: float, top: float, housing: Material, leg: Material) -> Node3D:
	var g := Node3D.new()
	var bar_w := w * 0.86
	var y := top + 0.42
	_add_box(g, Vector3(bar_w, 0.10, 0.32), Vector3(0, y, 0), housing)
	_add_box(g, Vector3(bar_w * 0.99, 0.035, 0.35), Vector3(0, y - 0.045, 0), leg)
	var strip := _add_box(g, Vector3(bar_w * 0.86, 0.014, 0.22), Vector3(0, y - 0.070, 0), _strip_material(TSData.LIGHTS["fullSpectrum"]["tint"]))
	_register_strip("fullSpectrum", strip, TSData.LIGHTS["fullSpectrum"]["tint"])
	for s in [-1.0, 1.0]:
		_add_box(g, Vector3(0.06, 0.34, 0.15), Vector3(s * (bar_w / 2.0 - 0.10), top + 0.17, 0), leg)
	return g

func _make_pendant(w: float, top: float, housing: Material, leg: Material) -> Node3D:
	var g := Node3D.new()
	var bar_w: float = minf(w * 0.72, 4.6)
	var y := top + 0.80
	_add_box(g, Vector3(bar_w, 0.13, 0.32), Vector3(0, y, 0), housing)
	_add_box(g, Vector3(bar_w * 0.36, 0.05, 0.22), Vector3(0, y + 0.085, 0), leg)
	var strip := _add_box(g, Vector3(bar_w * 0.82, 0.014, 0.22), Vector3(0, y - 0.073, 0), _strip_material(TSData.LIGHTS["pendant"]["tint"]))
	_register_strip("pendant", strip, TSData.LIGHTS["pendant"]["tint"])
	for s in [-1.0, 1.0]:
		_add_cyl(g, 0.012, 0.012, 0.46, Vector3(s * bar_w * 0.30, top + 1.10, 0), leg, Vector3.ZERO)
	return g

func _make_twin_bar(w: float, top: float, housing: Material, leg: Material) -> Node3D:
	var g := Node3D.new()
	var bar_w := w * 0.88
	var y := top + 0.31
	_add_box(g, Vector3(bar_w, 0.05, 0.36), Vector3(0, y, 0), housing)
	for zc in [-0.115, 0.115]:
		var tube := _add_cyl(g, 0.034, 0.034, bar_w * 0.94, Vector3(0, y - 0.058, zc), _strip_material(TSData.LIGHTS["twinBar"]["tint"]), Vector3(0, 0, PI / 2.0))
		_register_strip("twinBar", tube, TSData.LIGHTS["twinBar"]["tint"])
	for s in [-1.0, 1.0]:
		_add_box(g, Vector3(0.06, 0.29, 0.14), Vector3(s * (bar_w / 2.0 - 0.10), top + 0.145, 0), leg)
	return g

func apply_lighting(sim: Dictionary) -> void:
	var model: String = str(sim.get("lightModel", "fullSpectrum"))
	if not light_fixtures.has(model):
		model = "fullSpectrum"
	for key in light_fixtures:
		light_fixtures[key].visible = (key == model)
	var on := bool(sim.get("light", true))
	var dim_v: float = clampf(float(sim.get("lightDim", 80.0)), 0.0, 100.0)
	var bri: float = dim_v / 100.0 if on else 0.0
	var light_spec: Dictionary = TSData.LIGHTS.get(model, TSData.LIGHTS["fullSpectrum"])
	var tint: Color = light_spec["tint"]
	# Lamp types must be visibly different, not just 3-7% energy changes:
	# cool/weak nano clip -> neutral slim -> warm planted/full spectrum ->
	# warm pendant -> bright cool twin tube. render_gain is a rendering-only
	# multiplier; TSModel.lighting_metrics still uses factor/coverage for plants.
	var gain: float = float(light_spec.get("render_gain", 1.0))
	var p: float = bri * gain
	light_visual_power = p if on else 0.0
	for key in light_strips:
		for mat in light_strips[key]:
			var base_tint: Color = TSData.LIGHTS.get(key, TSData.LIGHTS["fullSpectrum"])["tint"]
			var k: float = (0.05 + 0.95 * bri) if on else 0.05
			(mat as StandardMaterial3D).albedo_color = Color(base_tint.r * k, base_tint.g * k, base_tint.b * k, 1.0)
	if dir_light != null:
		dir_light.light_color = tint
		dir_light.light_energy = (0.20 + 1.75 * p) if on else 0.06
	if glow_light != null:
		glow_light.position = Vector3(0.0, dims.y / 2.0 + float(light_spec.get("glow_height", 0.6)), 0.0)
		glow_light.light_color = tint
		glow_light.light_energy = (0.30 + 3.20 * p) if on else 0.10
		glow_light.omni_range = maxf(5.0, dims.y * (2.2 + 0.25 * p))
		glow_light.omni_attenuation = 1.25
	if fill_light != null:
		# The old constant blue fill washed every lamp toward the same colour.
		fill_light.light_color = tint.lerp(Color(0.08, 0.26, 0.38), 0.55)
		fill_light.light_energy = (0.12 + 0.55 * p) if on else 0.12
	if caustics_mat != null:
		caustics_mat.set_shader_parameter("uOn", (0.06 + 1.02 * p) if on else 0.03)
	# Each fixture throws its own visible beam: compact clip = one narrow pencil,
	# slim bar = medium, planted = broad warm wash, pendant = tall broad pendant
	# cone, twin tube = widest/strongest cool wash. Geometry lives on each ray's
	# own CylinderMesh, so changing the lamp updates radius/height as well as
	# colour and alpha instead of only tinting identical cones.
	var beam_factor: float = float(light_spec.get("beam_factor", 0.13))
	var beam_alpha: float = float(light_spec.get("beam_alpha", 0.06))
	var beam_offset: float = float(light_spec.get("beam_offset", 0.23))
	var beam_count: int = int(light_spec.get("beam_count", 3))
	var beam_height: float = float(light_spec.get("beam_height", 1.05))
	var ray_color: Color = tint.lerp(Color(0.55, 0.85, 1.0), 0.25)
	for ri in range(rays.size()):
		var ray: MeshInstance3D = rays[ri] as MeshInstance3D
		var rm_mat: StandardMaterial3D = null
		if ri < ray_mats.size():
			rm_mat = ray_mats[ri] as StandardMaterial3D
		var cm := ray.mesh as CylinderMesh
		var h: float = dims.y * beam_height
		if cm != null:
			cm.bottom_radius = minf(1.05, dims.x * beam_factor)
			cm.height = h
		var top_y: float = dims.y * 0.545
		ray.position = Vector3(float(ri - 1) * dims.x * beam_offset, top_y - h * 0.5, -dims.z * 0.04)
		if rm_mat != null:
			var a: float = beam_alpha * ((0.35 + 0.65 * bri) if on else 0.0)
			rm_mat.albedo_color = Color(ray_color.r, ray_color.g, ray_color.b, a)
		# A single centre cone for nanoClip; three cones for the larger fixtures.
		# One centre cone for single-emitter lamps; two side-by-side cones for
		# the linear slim/twin bars; legacy 3-cone layout only for count >= 3.
		var active_shape: bool = (beam_count >= 3) or (beam_count == 2 and ri != 1) or (beam_count == 1 and ri == 1)
		var beam_on: bool = on and bri > 0.02 and active_shape
		ray.visible = beam_on
	if not effects_enabled:
		if caustics_mat != null:
			caustics_mat.set_shader_parameter("uOn", 0.015)
		for ray in rays:
			ray.visible = false

func set_graphics_effects(on: bool) -> void:
	effects_enabled = on
	if aerator_bubbles != null:
		aerator_bubbles.visible = on
	if dust_particles != null:
		dust_particles.visible = on
	if co2_bubbles != null:
		co2_bubbles.visible = on
	if not record.is_empty():
		apply_lighting(record["sim"])

func set_substrate(kind: String) -> void:
	if not TSData.SUBSTRATES.has(kind):
		kind = "natural"
	var info: Dictionary = TSData.SUBSTRATES[kind]
	if substrate_top_material != null:
		substrate_top_material.albedo_color = info["base"]
	if substrate_side_material != null:
		substrate_side_material.albedo_color = info["side"]

func set_plant_health(health: Dictionary) -> void:
	for kind in TSData.PLANT_ORDER:
		if not health.has(kind):
			continue
		var hv: float = clampf(float(health[kind]), 0.0, 1.0)
		var stress: float = 1.0 - hv
		var tint := Color(1.0 - 0.30 * stress, 1.0 - 0.07 * stress, 1.0 - 0.48 * stress, 1.0)
		for item in plant_sway:
			if str(item.get("kind", "")) == kind:
				var pm := item.get("mat") as ShaderMaterial
				if pm != null:
					pm.set_shader_parameter("uTint", tint)

# ------------------------------------------------------------------ effects

func _build_effects() -> void:
	# Caustics plane on the substrate.
	caustics_mat = ShaderMaterial.new()
	caustics_mat.shader = CAUSTICS_SHADER
	caustics_mat.set_shader_parameter("uTime", 0.0)
	caustics_mat.set_shader_parameter("uOn", 1.0)
	var cplane := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(dims.x - 0.2, dims.z - 0.2)
	cplane.mesh = pm
	cplane.material_override = caustics_mat
	cplane.position = Vector3(0, substrate_top_y + 0.012, 0)
	cplane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(cplane)

	# God-ray cones.
	for i in range(-1, 2):
		var cone := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = 0.0
		cm.bottom_radius = minf(0.8, dims.x * 0.13)
		cm.height = dims.y * 1.05
		cm.radial_segments = 16
		cm.rings = 1
		cm.cap_top = false
		cm.cap_bottom = false
		cone.mesh = cm
		var rm := _transparent(Color(0.62, 0.91, 1.0, 0.06), true, true)
		cone.material_override = rm
		cone.position = Vector3(float(i) * dims.x * 0.23, dims.y * 0.02, -dims.z * 0.04)
		cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(cone)
		rays.append(cone)
		ray_mats.append(rm)

	# Aerator bubbles: bounded to the water column so no particle leaves the tank.
	var b_life := 4.5
	var b_g := 0.04
	var bottom := fish_floor_y + 0.06
	var top_limit := dims.y / 2.0 - 0.08
	var max_start := bottom + 0.05
	var vmax := clampf((top_limit - 0.04 - max_start - 0.5 * b_g * b_life * b_life) / b_life, 0.08, 0.8)
	aerator_bubbles = CPUParticles3D.new()
	aerator_bubbles.name = "aerator-bubbles"
	aerator_bubbles.amount = 70
	aerator_bubbles.lifetime = b_life
	aerator_bubbles.preprocess = 4.0
	aerator_bubbles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	aerator_bubbles.emission_box_extents = Vector3(0.04, 0.05, 0.10)
	aerator_bubbles.position = Vector3(-dims.x / 2.0 + 0.42, bottom, dims.z * 0.30)
	aerator_bubbles.direction = Vector3.UP
	aerator_bubbles.spread = 3.0
	aerator_bubbles.gravity = Vector3(0, b_g, 0)
	aerator_bubbles.initial_velocity_min = vmax * 0.72
	aerator_bubbles.initial_velocity_max = vmax
	aerator_bubbles.scale_amount_min = 0.35
	aerator_bubbles.scale_amount_max = 1.0
	var bub_mesh := SphereMesh.new()
	bub_mesh.radius = 0.022
	bub_mesh.height = 0.044
	bub_mesh.radial_segments = 6
	bub_mesh.rings = 3
	bub_mesh.material = _transparent(Color(0.74, 0.94, 1.0, 0.8), false, true)
	aerator_bubbles.mesh = bub_mesh
	aerator_bubbles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(aerator_bubbles)

	# Suspended dust motes.
	dust_particles = CPUParticles3D.new()
	dust_particles.name = "dust"
	dust_particles.amount = 70
	dust_particles.lifetime = 10.0
	dust_particles.preprocess = 10.0
	dust_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust_particles.emission_box_extents = Vector3(dims.x * 0.42, dims.y * 0.40, dims.z * 0.42)
	dust_particles.direction = Vector3.UP
	dust_particles.spread = 180.0
	dust_particles.gravity = Vector3(0, 0.004, 0)
	dust_particles.initial_velocity_min = 0.008
	dust_particles.initial_velocity_max = 0.020
	dust_particles.scale_amount_min = 0.4
	dust_particles.scale_amount_max = 1.0
	var dust_mesh := SphereMesh.new()
	dust_mesh.radius = 0.010
	dust_mesh.height = 0.020
	dust_mesh.radial_segments = 4
	dust_mesh.rings = 2
	dust_mesh.material = _transparent(Color(0.62, 0.86, 1.0, 0.45), false, true)
	dust_particles.mesh = dust_mesh
	dust_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dust_particles)

	# CO2 microbubbles from the diffuser, bounded below the water surface.
	var c_life := 2.2
	var c_g := 0.02
	var c_top := dims.y / 2.0 - 0.22
	var c_avail: float = maxf(0.15, c_top - co2_diffuser_actual.y - 0.05)
	var c_vmax := clampf((c_avail - 0.5 * c_g * c_life * c_life) / c_life, 0.04, 0.8)
	co2_bubbles = CPUParticles3D.new()
	co2_bubbles.name = "co2-bubbles"
	co2_bubbles.amount = 18
	co2_bubbles.lifetime = c_life
	co2_bubbles.preprocess = 2.0
	co2_bubbles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	co2_bubbles.emission_box_extents = Vector3(0.035, 0.015, 0.035)
	co2_bubbles.position = co2_diffuser_actual
	co2_bubbles.direction = Vector3.UP
	co2_bubbles.spread = 8.0
	co2_bubbles.gravity = Vector3(0, c_g, 0)
	co2_bubbles.initial_velocity_min = c_vmax * 0.6
	co2_bubbles.initial_velocity_max = c_vmax
	co2_bubbles.scale_amount_min = 0.35
	co2_bubbles.scale_amount_max = 1.0
	co2_bubbles.emitting = false
	var co2_mesh := SphereMesh.new()
	co2_mesh.radius = 0.012
	co2_mesh.height = 0.024
	co2_mesh.radial_segments = 5
	co2_mesh.rings = 2
	co2_mesh.material = _transparent(Color(0.80, 0.97, 1.0, 0.65), false, true)
	co2_bubbles.mesh = co2_mesh
	co2_bubbles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(co2_bubbles)

	# Food templates: 4 kinds with distinct shape, colour and sinking behavior.
	var pellet := SphereMesh.new()
	pellet.radius = 0.022; pellet.height = 0.044; pellet.radial_segments = 7; pellet.rings = 3
	var flake := BoxMesh.new()
	flake.size = Vector3(0.058, 0.004, 0.034)
	var wafer := CylinderMesh.new()
	wafer.top_radius = 0.055; wafer.bottom_radius = 0.055; wafer.height = 0.014; wafer.radial_segments = 14; wafer.rings = 1
	var worm := CapsuleMesh.new()
	worm.radius = 0.013; worm.height = 0.076; worm.radial_segments = 6; worm.rings = 2
	var earthworm := CapsuleMesh.new()
	earthworm.radius = 0.018; earthworm.height = 0.118; earthworm.radial_segments = 7; earthworm.rings = 3
	var mosquito := CapsuleMesh.new()
	mosquito.radius = 0.007; mosquito.height = 0.054; mosquito.radial_segments = 5; mosquito.rings = 2
	var daphnia := SphereMesh.new()
	daphnia.radius = 0.016; daphnia.height = 0.024; daphnia.radial_segments = 7; daphnia.rings = 3
	var brine := CapsuleMesh.new()
	brine.radius = 0.007; brine.height = 0.036; brine.radial_segments = 5; brine.rings = 2
	_food_meshes = {"flake": flake, "pellet": pellet, "wafer": wafer, "bloodworm": worm,
		"earthworm": earthworm, "mosquito": mosquito, "daphnia": daphnia, "brine_shrimp": brine}
	_food_mats.clear()
	for fk in TSData.FOOD_ORDER:
		_food_mats[fk] = _unshaded(TSData.FOODS[fk]["color"])

func add_food(kind: String = "mix") -> void:
	# Mixed pinch: all 8 foods, 10 pieces (2 flakes + 2 pellets + 6 others).
	var pinch := ["flake", "pellet", "flake", "pellet", "bloodworm", "earthworm", "mosquito", "daphnia", "brine_shrimp", "wafer"]
	if TSData.FOODS.has(kind):
		pinch = []
		for i in range(10):
			pinch.append(kind)
	for i in range(pinch.size()):
		var fk: String = pinch[i]
		var spec: Dictionary = TSData.FOODS[fk]
		var mi := MeshInstance3D.new()
		mi.mesh = _food_meshes[fk]
		mi.material_override = _food_mats[fk]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var top_y := dims.y / 2.0 - (0.11 if fk == "flake" else 0.28)
		mi.position = Vector3(
			(rng.randf() - 0.5) * maxf(0.6, dims.x * 0.35),
			top_y,
			(rng.randf() - 0.5) * maxf(0.4, dims.z * 0.35)
		)
		mi.rotation = Vector3(rng.randf_range(-0.5, 0.5), rng.randf() * TAU, rng.randf_range(-0.5, 0.5))
		if fk == "bloodworm":
			mi.scale = Vector3(1.0, 0.8, 1.0)
		elif fk == "daphnia":
			mi.scale = Vector3(1.0, 0.72, 1.0)
		elif fk == "earthworm":
			mi.scale = Vector3(1.0, 1.15, 1.0)
		add_child(mi)
		food_items.append({
			"id": _next_food_id, "kind": fk, "node": mi, "age": 0.0, "phase": rng.randf() * TAU,
			"base_scale": mi.scale, "vel": float(spec["sink"]), "life": float(spec["life"]),
			"bites": int(spec["bites"]), "eat_time": float(spec["eat_time"]),
			"eater": null, "resting": false, "start_y": top_y, "base_rot": mi.rotation
		})
		_next_food_id += 1

# ------------------------------------------------------------------ fish

func _spawn_point() -> Vector3:
	var bx: float = maxf(0.20, dims.x / 2.0 - 0.46)
	var bz: float = maxf(0.20, dims.z / 2.0 - 0.44)
	var y0 := fish_floor_y + 0.24
	var y1 := dims.y / 2.0 - 0.38
	var p := Vector3.ZERO
	for attempt in range(50):
		var y: float = y0 + rng.randf() * maxf(0.10, y1 - y0)
		p = Vector3((rng.randf() - 0.5) * 2.0 * bx * 0.92, minf(y, y1), (rng.randf() - 0.5) * 2.0 * bz * 0.92)
		var ok := true
		for q in _spawn_taken:
			if p.distance_squared_to(q) <= 0.16:
				ok = false
				break
		if ok:
			break
	_spawn_taken.append(p)
	return p

func _spawn_fish() -> void:
	_spawn_taken.clear()
	var inds = record.get("individuals", null)
	if inds is Array and not (inds as Array).is_empty():
		var templates := _hybrid_templates()
		var idx := 0
		for ind in inds:
			if not (ind is Dictionary) or not bool(ind.get("alive", true)):
				continue
			var ti: int = clampi(int(ind.get("template", 0)), 0, templates.size() - 1)
			var item: Dictionary = (templates[ti] as Dictionary).duplicate(true)
			var st: String = str(ind.get("stage", "adult"))
			var sx: String = str(ind.get("sex", "F"))
			item["stage"] = st
			item["sex"] = sx
			item["length"] = float(ind.get("length", 0.60))
			item["maturity"] = float(TSData.STAGE_MATURITY.get(st, 1.0))
			item["speed"] = float(TSData.STAGE_SPEED.get(st, 1.0))
			item["individual_id"] = str(ind.get("id", ""))
			item["template_index"] = ti
			item["age_days"] = float(ind.get("age_days", 0.0))
			var rr: Dictionary = (item["recipe"] as Dictionary).duplicate(true)
			rr["stage"] = st
			rr["sex"] = sx
			rr["body"]["balloon"] = float(item.get("balloon", 0.0))
			rr["color"]["maturity"] = item["maturity"]
			if item.has("tail"):
				rr["fins"]["tail"] = str(item["tail"])
			if item.has("dorsal"):
				rr["fins"]["dorsal"] = str(item["dorsal"])
			if item.has("color_overrides"):
				for ck in (item["color_overrides"] as Dictionary):
					rr["color"][ck] = item["color_overrides"][ck]
			var cb: float = clampf(float(ind.get("color_boost", 0.0)), 0.0, 1.0)
			rr["color"]["xantho"] = clampf(float(rr["color"].get("xantho", 0.0)) + cb * 0.25, 0.0, 1.2)
			rr["color"]["silver"] = clampf(float(rr["color"].get("silver", 0.0)) + cb * 0.10, 0.0, 1.0)
			rr["color"]["saturation"] = clampf(float(rr["color"].get("saturation", 1.0)) + cb * 0.30, 0.0, 1.6)
			rr["fins"]["gonopodium"] = sx == "M" and st == "adult"
			item["recipe"] = rr
			_make_hybrid_fish(item, idx)
			idx += 1
		if not fish_list.is_empty():
			var mn := 999.0
			var mx := 0.0
			for f in fish_list:
				mn = minf(mn, f.length * 10.0)
				mx = maxf(mx, f.length * 10.0)
			print("[tanksim] molly roster: %d individuals, %.1f-%.1f cm (%d hybrid)" % [fish_list.size(), mn, mx, fish_list.size()])
		return
	var total: int = TSData.fish_count(record)
	var hybrid_plan: Array = _hybrid_plan(total)
	var legacy_budget: int = maxi(0, total - hybrid_plan.size())
	var idx := 0
	var legacy_made := 0
	for kind in TSData.FISH_ORDER:
		var n: int = clampi(int(record["fish"].get(kind, 0)), 0, 40)
		for i in range(n):
			if legacy_made >= legacy_budget:
				break
			_make_fish(kind, idx)
			idx += 1
			legacy_made += 1
	# TEMPORARY: the default roster is all-hybrid B1.5 mollies; no legacy fish
	# are spawned. The fish total stays the same as the library record.
	# TANKSIM_HYBRID=partial restores the earlier ~46% hybrid A/B roster and
	# TANKSIM_HYBRID=0 restores the original all-legacy roster.
	for item in hybrid_plan:
		_make_hybrid_fish(item, idx)
		idx += 1
	if not fish_list.is_empty():
		var min_cm := 999.0
		var max_cm := 0.0
		var variants := {}
		var hybrid_n := 0
		for f in fish_list:
			min_cm = minf(min_cm, f.length * 10.0)
			max_cm = maxf(max_cm, f.length * 10.0)
			variants[f.variant] = true
			if f.hybrid != null:
				hybrid_n += 1
		print("[tanksim] molly roster: %d fish, %.1f-%.1f cm, %d variants (%d hybrid)" % [fish_list.size(), min_cm, max_cm, variants.size(), hybrid_n])

func sync_individuals(rebuild: bool = false) -> void:
	var inds = record.get("individuals", null)
	if not (inds is Array):
		return
	var alive := {}
	for ind in inds:
		if ind is Dictionary and bool(ind.get("alive", true)):
			alive[str(ind.get("id", ""))] = ind
	if rebuild or fish_list.size() != alive.size():
		for f in fish_list:
			if f.node != null:
				f.node.queue_free()
		fish_list.clear()
		_spawn_taken.clear()
		_spawn_fish()
		return
	for f in fish_list:
		var ind = alive.get(f.individual_id, null)
		if ind is Dictionary:
			f.age_days = float(ind.get("age_days", f.age_days))
			var new_len: float = float(ind.get("length", f.length))
			if absf(new_len - f.length) > 0.0005:
				f.length = new_len
				if f.hybrid != null:
					f.hybrid.scale = Vector3.ONE * new_len

func _hybrid_templates() -> Array:
	var cases: Array = MOLLY_CASES.cases()
	var specials: Array = MOLLY_CASES.special_cases()
	# Temporary all-hybrid tank roster: 6 adults, 2 subadults, 3 juveniles and
	# 2 fry (13 fish). Mixes balloon + normal kits and the reference-led colours.
	return [
		{"label": "platinum blue-eye adult F", "recipe": cases[13], "stage": "adult", "sex": "F", "balloon": 1.0, "length": 0.64, "maturity": 1.0, "speed": 1.0},
		{"label": "blue-electric adult M", "recipe": cases[12], "stage": "adult", "sex": "M", "balloon": 1.0, "length": 0.60, "maturity": 1.0, "speed": 1.0, "gonopodium": true},
		{"label": "sunkist adult F", "recipe": specials[1], "stage": "adult", "sex": "F", "balloon": 1.0, "length": 0.62, "maturity": 1.0, "speed": 1.0},
		{"label": "dalmatian veil+sail adult F", "recipe": cases[10], "stage": "adult", "sex": "F", "balloon": 1.0, "length": 0.60, "maturity": 1.0, "speed": 1.0, "tail": "veil", "dorsal": "sail"},
		{"label": "gold adult F", "recipe": cases[9], "stage": "adult", "sex": "F", "balloon": 0.0, "length": 0.60, "maturity": 1.0, "speed": 1.0},
		{"label": "sakura blue-eye adult F", "recipe": specials[9], "stage": "adult", "sex": "F", "balloon": 1.0, "length": 0.58, "maturity": 1.0, "speed": 1.0},
		{"label": "calico subadult F", "recipe": cases[14], "stage": "subadult", "sex": "F", "balloon": 1.0, "length": 0.43, "maturity": 0.80, "speed": 0.86},
		{"label": "silver lyre+sail subadult F", "recipe": cases[16], "stage": "subadult", "sex": "F", "balloon": 0.0, "length": 0.44, "maturity": 0.80, "speed": 0.86},
		{"label": "dalmatian juvenile F", "recipe": cases[10], "stage": "juvenile", "sex": "F", "balloon": 1.0, "length": 0.27, "maturity": 0.45, "speed": 0.62},
		{"label": "gold juvenile F", "recipe": cases[9], "stage": "juvenile", "sex": "F", "balloon": 0.0, "length": 0.30, "maturity": 0.55, "speed": 0.65},
		{"label": "sakura juvenile F", "recipe": specials[3], "stage": "juvenile", "sex": "F", "balloon": 1.0, "length": 0.29, "maturity": 0.48, "speed": 0.64},
		{"label": "silver fry", "recipe": cases[4], "stage": "fry", "sex": "F", "balloon": 0.0, "length": 0.165, "maturity": 0.0, "speed": 0.32},
		{"label": "gold fry", "recipe": cases[4], "stage": "fry", "sex": "F", "balloon": 0.0, "length": 0.18, "maturity": 0.0, "speed": 0.34, "color_overrides": {"silver": 0.45, "xantho": 0.65, "xantho_hue": 0.20}},
	]


func _hybrid_plan(total_count: int) -> Array:
	if total_count <= 0:
		return []
	var mode := OS.get_environment("TANKSIM_HYBRID").to_lower()
	if mode == "0" or mode == "off" or mode == "legacy":
		return []
	if mode == "partial" or mode == "some":
		return _hybrid_partial_plan(total_count)
	var templates: Array = _hybrid_templates()
	var out: Array = []
	for i in range(total_count):
		var item: Dictionary = templates[i % templates.size()].duplicate(true)
		var r: Dictionary = (item["recipe"] as Dictionary).duplicate(true)
		if i >= templates.size():
			# Large tanks reuse the templates with a fresh seed.
			r["seed"] = int(r.get("seed", 11)) + i * 7
			item["label"] = str(item["label"]) + " II"
		r["name"] = "hybrid " + str(item["label"])
		r["stage"] = str(item["stage"])
		r["sex"] = str(item["sex"])
		r["body"]["balloon"] = float(item["balloon"])
		r["color"]["maturity"] = float(item["maturity"])
		if item.has("gonopodium"):
			r["fins"]["gonopodium"] = bool(item["gonopodium"])
		if item.has("tail"):
			r["fins"]["tail"] = str(item["tail"])
		if item.has("dorsal"):
			r["fins"]["dorsal"] = str(item["dorsal"])
		if item.has("color_overrides"):
			var overrides: Dictionary = item["color_overrides"]
			for k in overrides:
				r["color"][k] = overrides[k]
		item["recipe"] = r
		out.append(item)
	return out


func _hybrid_partial_plan(total_count: int) -> Array:
	if total_count < 2:
		return []
	var cases: Array = MOLLY_CASES.cases()
	var plan := [
		{"label": "platinum adult F", "recipe": cases[13], "stage": "adult", "sex": "F", "balloon": 1.0, "length": 0.64, "maturity": 1.0, "speed": 1.0},
		{"label": "dalmatian juvenile", "recipe": cases[10], "stage": "juvenile", "sex": "F", "balloon": 1.0, "length": 0.27, "maturity": 0.45, "speed": 0.62},
		{"label": "silver fry", "recipe": cases[4], "stage": "fry", "sex": "F", "balloon": 0.0, "length": 0.165, "maturity": 0.0, "speed": 0.32},
		{"label": "calico subadult", "recipe": cases[14], "stage": "subadult", "sex": "F", "balloon": 1.0, "length": 0.43, "maturity": 0.80, "speed": 0.86},
		{"label": "blue-electric adult M", "recipe": cases[12], "stage": "adult", "sex": "M", "balloon": 1.0, "length": 0.60, "maturity": 1.0, "speed": 1.0, "gonopodium": true},
		{"label": "gold juvenile", "recipe": cases[9], "stage": "juvenile", "sex": "F", "balloon": 0.0, "length": 0.30, "maturity": 0.55, "speed": 0.65},
	]
	var desired := clampi(int(round(float(total_count) * 0.46)), 1, mini(plan.size(), total_count - 1))
	var out: Array = []
	for i in range(desired):
		var item: Dictionary = plan[i].duplicate(true)
		var r: Dictionary = (item["recipe"] as Dictionary).duplicate(true)
		r["name"] = "hybrid " + str(item["label"])
		r["stage"] = str(item["stage"])
		r["sex"] = str(item["sex"])
		r["body"]["balloon"] = float(item["balloon"])
		r["color"]["maturity"] = float(item["maturity"])
		if item.has("gonopodium"):
			r["fins"]["gonopodium"] = bool(item["gonopodium"])
		item["recipe"] = r
		out.append(item)
	return out


func _make_hybrid_fish(item: Dictionary, index: int) -> void:
	var recipe: Dictionary = item["recipe"]
	var visual := HYBRID_MOLLY.new() as MollyHybridVisual
	if visual == null:
		return
	add_child(visual)
	visual.apply_recipe(recipe)
	var world_length := float(item["length"])
	# The B1.5 runtime's recipe stage scale is replaced by the tank world scale
	# so adult hybrid mollies match the legacy residents; stages still differ by
	# eye scale and by their per-stage world_length (fry .165 .. adult .64).
	visual.scale = Vector3.ONE * world_length
	for mi in visual.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var f := Fish.new()
	f.node = visual
	f.hybrid = visual
	f.mat = null
	f.variant = str(item["label"])
	f.kind = "molly_hybrid"
	f.individual_id = str(item.get("individual_id", ""))
	f.template_index = int(item.get("template_index", 0))
	f.age_days = float(item.get("age_days", 0.0))
	f.length = world_length
	f.cruise = 0.40 * (0.90 + rng.randf() * 0.20) * float(item.get("speed", 1.0))
	f.heading = Vector3(rng.randf() - 0.5, (rng.randf() - 0.5) * 0.12, rng.randf() - 0.5).normalized()
	f.speed = f.cruise * 0.8
	f.turn_rate = 1.55 + rng.randf() * 0.55
	f.phase = float(index) * 1.7 + rng.randf()
	f.swim_phase = rng.randf() * TAU
	f.bank = 0.0
	f.throttle = 0.4
	f.solo = false
	f.solo_t = rng.randf() * 5.0
	var mood := Label3D.new()
	mood.name = "MoodBubble"
	mood.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mood.font_size = 40
	mood.pixel_size = 0.0017
	mood.outline_size = 10
	mood.outline_modulate = Color(0.02, 0.06, 0.08, 0.9)
	mood.modulate = Color(1.0, 0.90, 0.48)
	mood.no_depth_test = true
	mood.position = Vector3(0.0, 0.42, 0.0)
	mood.text = ""
	visual.add_child(mood)
	f.mood_label = mood
	visual.position = _spawn_point()
	_face_heading(f)
	fish_list.append(f)

func _make_fish(kind: String, index: int) -> void:
	var variant: String = TSData.MOLLY_CATALOG[index % TSData.MOLLY_CATALOG.size()]
	var packed := load("res://assets/fish/%s.glb" % variant) as PackedScene
	if packed == null:
		push_warning("[tanksim] molly model missing: " + variant)
		return
	var model := packed.instantiate() as Node3D
	if model == null:
		return
	var mat := ShaderMaterial.new()
	mat.shader = FISH_SHADER
	var tex := load("res://assets/textures/%s.png" % variant) as Texture2D
	mat.set_shader_parameter("albedo_tex", tex)
	mat.set_shader_parameter("uLen", 1.0)
	mat.set_shader_parameter("uSwimAmp", 0.5)
	mat.set_shader_parameter("uSwimPhase", 0.0)
	mat.set_shader_parameter("uStress", 0.0)
	for mi in model.find_children("*", "MeshInstance3D", true, false):
		(mi as MeshInstance3D).material_override = mat
		(mi as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var length: float = TSData.MOLLY_SIZE_MIN + rng.randf() * (TSData.MOLLY_SIZE_MAX - TSData.MOLLY_SIZE_MIN)
	model.scale = Vector3.ONE * length
	var f := Fish.new()
	f.node = model
	f.mat = mat
	f.variant = variant
	f.kind = kind
	f.length = length
	f.cruise = 0.40 * (0.90 + rng.randf() * 0.20)
	f.heading = Vector3(rng.randf() - 0.5, (rng.randf() - 0.5) * 0.12, rng.randf() - 0.5).normalized()
	f.speed = f.cruise * 0.8
	f.turn_rate = 1.55 + rng.randf() * 0.55
	f.phase = float(index) * 1.7 + rng.randf()
	f.swim_phase = rng.randf() * TAU
	f.bank = 0.0
	f.throttle = 0.4
	f.solo = false
	f.solo_t = rng.randf() * 5.0
	add_child(model)
	model.position = _spawn_point()
	_face_heading(f)
	fish_list.append(f)

func _face_heading(f: Fish) -> void:
	var h: Vector3 = f.heading
	if h.length_squared() < 0.000001:
		h = Vector3.FORWARD
	else:
		h = h.normalized()
	var up := Vector3.UP
	if absf(h.dot(Vector3.UP)) > 0.95:
		up = Vector3(0, 0, 1)
	f.node.look_at(f.node.position - h, up)
	f.node.rotate_object_local(Vector3(0, 0, 1), f.bank)

func _update_fish(delta: float, t: float) -> void:
	if fish_list.is_empty():
		return
	var sim: Dictionary = record["sim"]
	var low_o2 := float(sim["o2"]) < 6.0
	var stressed := float(sim["nh3"]) > 0.15
	var bx: float = maxf(0.22, dims.x / 2.0 - 0.42)
	var bz: float = maxf(0.22, dims.z / 2.0 - 0.42)
	var by := dims.y / 2.0 - 0.38
	var fy: float = minf(fish_floor_y + 0.08, by - 0.15)
	const SEP_R := 0.54
	const SEP_R2 := SEP_R * SEP_R
	const ALI_R2 := 1.5 * 1.5
	const COH_R2 := 2.5 * 2.5
	const WALL_BAND := 0.58
	var shoal_mood: float = clampf(0.58 + 0.28 * sin(t * 0.11 + 0.4) + 0.16 * sin(t * 0.057 + 1.7), 0.18, 1.0)
	for fi in range(fish_list.size()):
		var f: Fish = fish_list[fi]
		var p: Vector3 = f.node.position
		f.solo_t -= delta
		if f.solo_t <= 0.0:
			f.solo = rng.randf() < 0.36
			f.solo_t = (4.0 + rng.randf() * 5.0) if f.solo else (7.0 + rng.randf() * 7.0)
		var sep := Vector3.ZERO
		var ali := Vector3.ZERO
		var coh := Vector3.ZERO
		var ns := 0
		var na := 0
		var nc := 0
		for oi in range(fish_list.size()):
			if oi == fi:
				continue
			var o: Fish = fish_list[oi]
			var op: Vector3 = o.node.position
			var off: Vector3 = p - op
			var d2: float = off.length_squared()
			if d2 < SEP_R2 and d2 > 0.000001:
				var d: float = sqrt(d2)
				var w: float = (SEP_R - d) / SEP_R
				sep += off / d * w
				ns += 1
			if d2 < ALI_R2 and d2 > 0.000001:
				ali += o.heading
				na += 1
			if d2 < COH_R2:
				coh += op
				nc += 1
		var steer := Vector3.ZERO
		if ns > 0:
			var inv := 1.0 / float(ns)
			steer += Vector3(sep.x * inv * 2.4, sep.y * inv * 2.2, sep.z * inv * 2.4)
		var group_w: float = 0.20 if f.solo else (0.38 + 0.62 * shoal_mood)
		var wander_w: float = 1.55 if f.solo else (0.82 + 0.38 * (1.0 - shoal_mood))
		if na > 0:
			var inv := 1.0 / float(na)
			steer += Vector3(ali.x * inv * 0.9 * group_w, ali.y * inv * 0.5 * group_w, ali.z * inv * 0.9 * group_w)
		if nc > 0:
			var inv := 1.0 / float(nc)
			steer += Vector3((coh.x * inv - p.x) * 0.62 * group_w, (coh.y * inv - p.y) * 0.36 * group_w, (coh.z * inv - p.z) * 0.62 * group_w)
		steer.x += sin(t * 0.55 + f.phase) * 0.30 * wander_w
		steer.z += cos(t * 0.47 + f.phase * 1.3) * 0.30 * wander_w
		steer.y += sin(t * 0.39 + f.phase * 2.1) * 0.10 * wander_w
		if p.x > bx - WALL_BAND:
			steer.x -= ((p.x - (bx - WALL_BAND)) / WALL_BAND) * 2.4
		if p.x < -bx + WALL_BAND:
			steer.x += (((-bx + WALL_BAND) - p.x) / WALL_BAND) * 2.4
		if p.z > bz - WALL_BAND:
			steer.z -= ((p.z - (bz - WALL_BAND)) / WALL_BAND) * 2.4
		if p.z < -bz + WALL_BAND:
			steer.z += (((-bz + WALL_BAND) - p.z) / WALL_BAND) * 2.4
		if p.y > by - 0.42:
			steer.y -= ((p.y - (by - 0.42)) / 0.42) * 2.4
		if p.y < fy + 0.38:
			steer.y += (((fy + 0.38) - p.y) / 0.38) * 2.4
		# Hardscape avoidance: steer around each rock ellipsoid before feeding.
		for col in rock_colliders:
			var rc: Vector3 = col["center"]
			var erx: float = float(col["rx"]) + 0.16
			var ery: float = float(col["ry"]) + 0.16
			var erz: float = float(col["rz"]) + 0.16
			var rd: Vector3 = p - rc
			var rq: float = sqrt((rd.x * rd.x) / (erx * erx) + (rd.y * rd.y) / (ery * ery) + (rd.z * rd.z) / (erz * erz))
			if rq < 1.9:
				var grad := Vector3(rd.x / (erx * erx), rd.y / (ery * ery), rd.z / (erz * erz))
				if grad.length_squared() < 0.000001:
					grad = -f.heading
				steer += grad.normalized() * ((1.9 - rq) / 0.9) * 4.2
		# feeding priority / active eating
		var food_boost := 0.0
		var focus: Dictionary = {}
		if f.eating:
			for item in food_items:
				if int(item["id"]) == f.eat_food_id:
					focus = item
					break
			if focus.is_empty():
				f.eating = false
				f.eat_food_id = -1
		if not f.eating and not food_items.is_empty():
			var best := Vector3.ZERO
			var has_best := false
			var bd := 4.5
			for item in food_items:
				if item.get("eater") != null:
					continue
				var fp: Vector3 = item["node"].position
				var fd: Vector3 = fp - p
				var fd2: float = fd.length_squared()
				if fd2 < bd:
					bd = fd2
					best = fp
					has_best = true
					focus = item
			if has_best:
				var d: float = sqrt(bd) if bd > 0.0 else 0.001
				steer += Vector3((best.x - p.x) / d * 1.6, (best.y - p.y) / d * 1.4, (best.z - p.z) / d * 1.6)
				food_boost = clampf(1.0 - d / 2.5, 0.25, 1.0)
				var bite_radius: float = 0.17 if str(focus["kind"]) == "wafer" else 0.125
				if d < bite_radius:
					# Claim this pellet and begin a real bite/chew sequence.
					f.eating = true
					f.eat_t = 0.0
					f.eat_food_id = int(focus["id"])
					f.eat_duration = float(focus["eat_time"])
					f.eat_bites = int(focus["bites"])
					f.eat_bites_done = 0
					focus["eater"] = f
					f.speed = minf(f.speed, 0.10)
		if not focus.is_empty():
			var target_p: Vector3 = focus["node"].position
			var to_food: Vector3 = target_p - p
			var df: float = maxf(to_food.length(), 0.001)
			# Strong lunge toward the pellet; during eating keep nudging until it
			# disappears so the fish stays locked on instead of orbiting it.
			steer += to_food / df * (3.2 if f.eating else 1.6)
			if f.eating:
				food_boost = 0.8
		if low_o2:
			steer.y += 1.7
		if steer.length_squared() < 0.000001:
			steer = f.heading
		else:
			steer = steer.normalized()
		# rate-limited heading turn
		var old_h: Vector3 = f.heading
		var dot: float = clampf(f.heading.dot(steer), -1.0, 1.0)
		var angle: float = acos(dot)
		var max_step: float = f.turn_rate * (1.3 if stressed else 1.0) * delta
		if angle > 0.0001:
			var k: float = minf(1.0, max_step / angle)
			f.heading = f.heading.lerp(steer, k)
			if f.heading.length_squared() < 0.000001:
				f.heading = steer
			else:
				f.heading = f.heading.normalized()
		var target_speed: float = f.cruise * (0.82 if low_o2 else 1.0) * (1.35 if stressed else 1.0) * (1.0 + food_boost * 0.75)
		if f.eating:
			target_speed = minf(target_speed, 0.105)
		if f.solo:
			target_speed *= 0.88
		target_speed *= 0.92 + 0.08 * sin(t * 0.35 + f.phase * 1.7)
		f.speed += (target_speed - f.speed) * minf(1.0, delta * (3.2 if food_boost > 0.0 else 1.3))
		if f.speed < 0.05:
			f.speed = 0.05
		p += f.heading * f.speed * delta
		var clamped := false
		if p.x > bx:
			p.x = bx
			if f.heading.x > 0.0:
				f.heading.x *= -0.25
			clamped = true
		if p.x < -bx:
			p.x = -bx
			if f.heading.x < 0.0:
				f.heading.x *= -0.25
			clamped = true
		if p.z > bz:
			p.z = bz
			if f.heading.z > 0.0:
				f.heading.z *= -0.25
			clamped = true
		if p.z < -bz:
			p.z = -bz
			if f.heading.z < 0.0:
				f.heading.z *= -0.25
			clamped = true
		if p.y > by:
			p.y = by
			if f.heading.y > 0.0:
				f.heading.y *= -0.25
			clamped = true
		if p.y < fy:
			p.y = fy
			if f.heading.y < 0.0:
				f.heading.y *= -0.25
			clamped = true
		if clamped:
			f.heading = f.heading.normalized()
		# Hard correction: a fish can never end a frame inside a stone, even if
		# steering was distracted by food or another fish. Project to the
		# ellipsoid surface and reflect the inward heading component.
		# Up to 3 passes because adjacent stones can overlap; pushing out of one
		# must not leave the fish inside its neighbour.
		for _pass in range(3):
			var moved := false
			for col in rock_colliders:
				var rc: Vector3 = col["center"]
				var ex := Vector3(float(col["rx"]) + 0.07, float(col["ry"]) + 0.07, float(col["rz"]) + 0.07)
				var d: Vector3 = p - rc
				if d.length_squared() < 0.000001:
					# Degenerate exact-centre case: pop out on top of the stone.
					p = rc + Vector3(0.0, ex.y * 1.005, 0.0)
					f.heading = Vector3(f.heading.x, maxf(absf(f.heading.y) + 0.2, 0.25), f.heading.z).normalized()
					moved = true
					clamped = true
					continue
				var q2: float = (d.x * d.x) / (ex.x * ex.x) + (d.y * d.y) / (ex.y * ex.y) + (d.z * d.z) / (ex.z * ex.z)
				if q2 < 1.0:
					var q: float = maxf(sqrt(q2), 0.001)
					p = rc + d / q * 1.005
					var n := Vector3(d.x / (ex.x * ex.x), d.y / (ex.y * ex.y), d.z / (ex.z * ex.z)).normalized()
					var vn: float = f.heading.dot(n)
					if vn < 0.0:
						f.heading = (f.heading - n * vn * 1.15).normalized()
					moved = true
					clamped = true
			if not moved:
				break
		if clamped:
			f.heading = f.heading.normalized()
		f.node.position = p
		var yaw_rate: float = (old_h.z * f.heading.x - old_h.x * f.heading.z) / maxf(delta, 0.001)
		var bank_target: float = clampf(-yaw_rate * 0.20, -0.32, 0.32)
		f.bank += (bank_target - f.bank) * minf(1.0, delta * 3.5)
		_face_heading(f)
		if f.eating:
			# Visible feeding motion: nose dips into the pellet in rapid bites,
			# with a slower chewing roll between bites.
			var bite_pulse: float = absf(sin(f.eat_t * 19.0))
			var chew_roll: float = sin(f.eat_t * 9.5) * 0.08
			f.node.rotate_object_local(Vector3.RIGHT, -0.36 * bite_pulse)
			f.node.rotate_object_local(Vector3.FORWARD, chew_roll)
		var throttle_target: float = clampf(0.30 + (f.speed / maxf(f.cruise, 0.001)) * 0.45 + food_boost * 0.20, 0.25, 1.05)
		f.throttle += (throttle_target - f.throttle) * minf(1.0, delta * 3.0)
		var beat: float = 7.2 + f.throttle * 4.2
		f.swim_phase += beat * delta
		var swim_amp: float = (0.16 + f.throttle * 0.55) * 1.45
		var stress_val: float = 1.0 if (stressed or low_o2) else 0.0
		if f.hybrid != null:
			# Hybrid B1.5 visual: same school/throttle phase as the legacy fish,
			# handed to its own shader materials (there is no single f.mat).
			f.hybrid.call("set_swim_loop", f.swim_phase + f.phase, swim_amp, stress_val)
		elif f.mat != null:
			f.mat.set_shader_parameter("uSwimPhase", f.swim_phase + f.phase)
			f.mat.set_shader_parameter("uSwimAmp", swim_amp)
			f.mat.set_shader_parameter("uStress", stress_val)

func _update_food(delta: float) -> void:
	for i in range(food_items.size() - 1, -1, -1):
		var item: Dictionary = food_items[i]
		var node: MeshInstance3D = item["node"]
		item["age"] = float(item.get("age", 0.0)) + delta
		var age: float = float(item["age"])
		var kind: String = str(item["kind"])
		var eater = item.get("eater")
		var consumed := false
		if eater != null and eater.eating:
			eater.eat_t += delta
			var bite_dur: float = maxf(0.05, eater.eat_duration / float(maxi(1, eater.eat_bites)))
			var done: int = clampi(int(floor(eater.eat_t / bite_dur)), 0, eater.eat_bites)
			if done > eater.eat_bites_done:
				eater.eat_bites_done = done
				# Every bite visibly takes a chunk off the food.
				var shrink: float = pow(0.68, float(done))
				node.scale = (item["base_scale"] as Vector3) * shrink
			if eater.eat_t >= eater.eat_duration:
				eater.eating = false
				eater.eat_food_id = -1
				eater.eat_t = 0.0
				consumed = true
		if consumed:
			node.queue_free()
			food_items.remove_at(i)
			continue
		var phase: float = float(item["phase"])
		if kind == "flake" and age < 3.2:
			# Flakes float and drift on the surface before becoming waterlogged.
			node.position.x += sin(age * 1.7 + phase) * 0.055 * delta
			node.position.z += cos(age * 1.3 + phase) * 0.04 * delta
			node.position.y = float(item["start_y"]) + sin(age * 3.2 + phase) * 0.006
			node.rotation.y += delta * 0.55
		elif not bool(item["resting"]):
			var rate: float = float(item["vel"]) * (1.7 if kind == "flake" else 1.0)
			node.position.y -= rate * delta
			node.position.x += sin(age * 2.4 + phase) * (0.035 if kind == "bloodworm" else 0.022) * delta
			node.position.z += cos(age * 2.0 + phase) * 0.018 * delta
			if kind in ["bloodworm", "earthworm", "mosquito", "brine_shrimp"]:
				var wspeed: float = 7.0 if kind == "bloodworm" else (5.2 if kind == "earthworm" else 11.0)
				var wamp: float = 0.55 if kind != "earthworm" else 0.38
				node.rotation.z = float((item["base_rot"] as Vector3).z) + sin(age * wspeed + phase) * wamp
				node.rotation.x = float((item["base_rot"] as Vector3).x) + cos(age * (wspeed - 1.0) + phase) * 0.30
			elif kind == "daphnia":
				node.rotation.y += delta * (1.8 + sin(age * 13.0 + phase) * 1.4)
				node.rotation.z = float((item["base_rot"] as Vector3).z) + sin(age * 16.0 + phase) * 0.42
			else:
				node.rotation.x = float((item["base_rot"] as Vector3).x) + sin(age * 1.9 + phase) * 0.35
				node.rotation.z = float((item["base_rot"] as Vector3).z) + cos(age * 1.6 + phase) * 0.30
			if node.position.y <= fish_floor_y + 0.028:
				node.position.y = fish_floor_y + 0.028
				item["resting"] = true
		if age > float(item["life"]) and eater == null:
			node.queue_free()
			food_items.remove_at(i)

# ------------------------------------------------------------------ frame update / sync

func _update_plants_anim(t: float, delta: float = 1.0 / 60.0) -> void:
	# Ambient + fish-driven deformation is done per vertex by plant_sway.gdshader.
	# Fish input feeds a soft underdamped spring (stiffness 18, damping 4.2)
	# in local plant space, so a clump bends smoothly, overshoots slightly
	# and springs back instead of snapping as a rigid rotation.
	delta = clampf(delta, 0.0, 0.05)
	for item in plant_sway:
		var holder: Node3D = item["node"]
		var pm := item.get("mat") as ShaderMaterial
		var gain: float = float(item.get("react_gain", 0.0))
		var target := Vector2.ZERO
		if gain > 0.0 and not fish_list.is_empty():
			var wp: Vector3 = item["world_pos"]
			var rr: float = float(item.get("react_radius", 0.5))
			var rh: float = float(item.get("react_height", 0.8))
			var acc_world := Vector2.ZERO
			for f in fish_list:
				var fp: Vector3 = f.node.position
				var dy: float = fp.y - wp.y
				if dy < -0.12 or dy > rh + 0.35:
					continue
				var dx: float = fp.x - wp.x
				var dz: float = fp.z - wp.z
				var hd: float = sqrt(dx * dx + dz * dz)
				if hd >= rr:
					continue
				if hd < 0.001:
					dx = f.heading.x
					dz = f.heading.z
					hd = maxf(sqrt(dx * dx + dz * dz), 0.001)
				var strength: float = 1.0 - hd / rr
				strength *= strength
				strength *= clampf(1.0 - maxf(dy, 0.0) / (rh + 0.35) * 0.55, 0.45, 1.0)
				acc_world += Vector2(dx, dz) / hd * strength
			if acc_world.length() > 1.2:
				acc_world = acc_world.normalized() * 1.2
			# Convert world away-direction into the holder's local axes (only
			# yaw matters here; holder scale is uniform).
			var local_dir: Vector3 = Basis(Vector3.UP, -float(item["yaw"])) * Vector3(acc_world.x, 0.0, acc_world.y)
			var hloc: float = maxf(float(item.get("height_local", 1.0)), 0.35)
			target = Vector2(local_dir.x, local_dir.z) * gain * hloc
		var gust: Vector2 = item.get("gust", Vector2.ZERO)
		var gv: Vector2 = item.get("gust_vel", Vector2.ZERO)
		var accel: Vector2 = (target - gust) * 18.0 - gv * 4.2
		gv += accel * delta
		gust += gv * delta
		# Safety clamp: never fold a stem more than ~45% of its local height.
		var hmax: float = maxf(float(item.get("height_local", 1.0)), 0.35) * 0.45
		if gust.length() > hmax:
			gust = gust.normalized() * hmax
			gv *= 0.55
		item["gust"] = gust
		item["gust_vel"] = gv
		if pm != null:
			pm.set_shader_parameter("uTime", t)
			pm.set_shader_parameter("uGust", gust)
		var bob: float = float(item["bob"])
		if bob > 0.0:
			holder.position.y = float(item["base_y"]) + sin(t * float(item["freq"]) * 1.3 + float(item["phase"])) * bob

func _update_light_effects(t: float) -> void:
	if caustics_mat != null:
		caustics_mat.set_shader_parameter("uTime", t)
	var on := bool(record.get("sim", {}).get("light", true))
	for i in range(ray_mats.size()):
		var rm: StandardMaterial3D = ray_mats[i]
		var boost: float = clampf(0.55 + 0.65 * light_visual_power, 0.35, 1.5)
		var alpha: float = ((0.055 if on else 0.008) + sin(t * 1.3 + float(i)) * 0.012) * boost
		alpha = clampf(alpha, 0.0, 0.2)
		var col: Color = rm.albedo_color
		rm.albedo_color = Color(col.r, col.g, col.b, alpha)

func _update_fish_mood_bubbles() -> void:
	var by_id := {}
	for ind in record.get("individuals", []):
		if ind is Dictionary:
			by_id[str(ind.get("id", ""))] = ind
	var over: bool = bool(TSModel.stocking_status(record)["over"]) if record.has("sim") else false
	for f in fish_list:
		if f.mood_label == null:
			continue
		var ind = by_id.get(f.individual_id, {})
		var text := ""
		var col := Color(1.0, 0.90, 0.48)
		if ind is Dictionary and not ind.is_empty():
			var sat: float = float(ind.get("satiety", 1.0))
			var hp: float = float(ind.get("health", 1.0))
			if sat < 0.25:
				text = "STARVING"; col = Color(1.0, 0.38, 0.35)
			elif sat < 0.50:
				text = "hungry"; col = Color(1.0, 0.76, 0.36)
			elif str(ind.get("condition", "")) != "":
				var cond: String = str(ind.get("condition", ""))
				if float(ind.get("treatment_days", 0.0)) > 0.0:
					text = "treating"; col = Color(0.55, 0.95, 0.65)
				elif cond == "ich":
					text = "ICH — treat"; col = Color(1.0, 0.42, 0.78)
				elif cond == "finrot":
					text = "FIN ROT"; col = Color(1.0, 0.52, 0.38)
				else:
					text = "DROPSY"; col = Color(1.0, 0.36, 0.36)
			elif hp < 0.45:
				text = "sick"; col = Color(1.0, 0.42, 0.38)
			elif str(ind.get("sex", "F")) == "F" and str(ind.get("stage", "")) == "adult" and float(ind.get("gravid_days", 0.0)) > 0.0:
				text = "GRAVID"; col = Color(1.0, 0.72, 0.86)
			elif over:
				text = "crowded"; col = Color(1.0, 0.76, 0.36)
		f.mood_label.text = text
		f.mood_label.modulate = col
		f.mood_label.visible = text != ""

func _process(delta: float) -> void:
	if not visible or record.is_empty():
		return
	delta = minf(delta, 0.05)
	elapsed += delta
	_update_plants_anim(elapsed, delta)
	_update_food(delta)
	_update_fish(delta, elapsed)
	_mood_accum += delta
	if _mood_accum >= 0.35:
		_mood_accum = 0.0
		_update_fish_mood_bubbles()
	_update_light_effects(elapsed)
	if aerator_bubbles != null:
		var air_on := bool(record["sim"].get("air", true))
		aerator_bubbles.speed_scale = 1.0 if air_on else 0.15

func sync_from_record() -> void:
	if record.is_empty():
		return
	var sim: Dictionary = record["sim"]
	set_substrate(str(sim.get("substrate", "natural")))
	set_filter(str(sim.get("filterType", "hob")))
	set_filter_flow(bool(sim.get("filter", true)))
	set_co2_system(str(sim.get("co2System", "none")))
	set_co2_active(bool(sim.get("co2On", false)) and str(sim.get("co2System", "none")) != "none")
	apply_lighting(sim)
	set_plant_health(record.get("plantHealth", {}))
