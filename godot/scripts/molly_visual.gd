extends Node3D
class_name MollyVisual

## TankSim v0.3 B1 — runtime wrapper for molly_base.glb.
##
## It assembles the Blender base kit: body blend shapes, modular fins, eyes,
## per-fish shader materials and procedural pigment. It does NOT run genetics;
## callers pass a simple recipe dictionary (see tools/molly_cases.gd).
##
## Example:
##   var m := MollyVisual.new()
##   add_child(m)
##   m.apply_recipe({...})

const BASE_SCENE := preload("res://assets/molly/molly_base.glb")
const META_PATH := "res://assets/molly/molly_base_meta.json"
const VIS_SHADER := preload("res://shaders/molly_visual.gdshader")
const EYE_SHADER := preload("res://shaders/molly_eye.gdshader")

const TAIL_NODES := {
	"round": "FinTailRound",
	"lyre": "FinTailLyre",
	"veil": "FinTailVeil",
	"butterfly": "FinTailButterfly",
}
const DORSAL_NODES := {
	"short": "FinDorsalShort",
	"sail": "FinDorsalSail",
	"veil": "FinDorsalVeil",
}
const PECTORAL_NODES := {
	"normal": ["FinPectoralNormalL", "FinPectoralNormalR"],
	"longfin": ["FinPectoralLongfinL", "FinPectoralLongfinR"],
	"butterfly": ["FinPectoralButterflyL", "FinPectoralButterflyR"],
}
const FIN_ANCHOR_NAMES := [
	"FinTailRound", "FinTailVeil", "FinTailLyre", "FinTailButterfly",
	"FinDorsalShort", "FinDorsalSail", "FinDorsalVeil",
	"FinAnalFemale", "FinAnalMaleGonopodium",
	"FinPelvicL", "FinPelvicR",
	"FinPectoralNormalL", "FinPectoralNormalR",
	"FinPectoralLongfinL", "FinPectoralLongfinR",
	"FinPectoralButterflyL", "FinPectoralButterflyR",
	"EyeL", "EyeR",
]
const STAGE_ROOT_SCALE := {"fry": 0.34, "juvenile": 0.52, "subadult": 0.76, "adult": 1.0}
const STAGE_EYE_SCALE := {"fry": 1.42, "juvenile": 1.30, "subadult": 1.22, "adult": 1.16}
const STAGE_AGE_KEY := {"fry": "age_fry", "juvenile": "age_juvenile", "subadult": "age_subadult", "adult": ""}
const SHAPE_ORDER := ["body_balloon", "body_male", "body_gravid", "age_fry", "age_juvenile", "age_subadult"]
const EYE_COLORS := {
	"dark": Color(0.055, 0.060, 0.068, 1.0),
	"ruby": Color(0.72, 0.035, 0.065, 1.0),
	"amber": Color(0.83, 0.47, 0.055, 1.0),
	"blue_diamond": Color(0.08, 0.46, 0.93, 1.0),
}

var _base: Node3D
var _nodes: Dictionary = {}
var _base_pos: Dictionary = {}
var _shape_deltas: Dictionary = {}
var _body: MeshInstance3D
var _body_mat: ShaderMaterial
var _fin_mat: ShaderMaterial
var _eye_mats: Dictionary = {}
var _recipe: Dictionary = {}
var _swim_phase := 0.0
var _swim_amp := 0.0
var _meta_ok := false
var _last_root_transform := Transform3D()


func _ready() -> void:
	_build_base()
	if _recipe.is_empty():
		_recipe = _default_recipe()
	_apply_recipe_now()


func apply_recipe(recipe: Dictionary) -> void:
	_recipe = recipe.duplicate(true)
	if is_inside_tree() and _base != null:
		_apply_recipe_now()


func get_recipe() -> Dictionary:
	return _recipe.duplicate(true)


func get_molly_node(node_name: String) -> Node:
	return _nodes.get(node_name)


func _default_recipe() -> Dictionary:
	return {
		"stage": "adult",
		"sex": "F",
		"seed": 11,
		"body": {"balloon": 0.0, "gravid": 0.0},
		"fins": {
			"tail": "round", "dorsal": "short", "pectoral": "normal",
			"gonopodium": false, "tail_scale": 1.0, "dorsal_scale": 1.0, "pectoral_scale": 1.0,
		},
		"eye": {"iris": "dark"},
		"color": {
			"silver": 0.65, "melanin": true, "cover": 0.0, "pattern": "spots",
			"piebald": 0.0, "xantho": 0.0, "xantho_patchy": 0.0, "xantho_hue": 0.0,
			"blue": 0.0, "head_boost": 1.0, "head_hue": 0.0, "maturity": 1.0, "saturation": 1.0,
			"gravid_spot": 0.0, "stress": 0.0,
		},
		"mosaic": {"strength": 0.0, "seed": 0.0},
		"swim_amp": 0.0,
	}


func _build_base() -> void:
	_base = BASE_SCENE.instantiate() as Node3D
	if _base == null:
		push_error("[MollyVisual] could not instantiate molly_base.glb")
		return
	add_child(_base)

	var all_names: Array = []
	all_names.append_array(FIN_ANCHOR_NAMES)
	all_names.append("Body")
	for node_name in all_names:
		var n := _base.find_child(node_name, true, false)
		if n != null:
			_nodes[node_name] = n
		else:
			push_warning("[MollyVisual] missing base node: " + str(node_name))

	_body = _nodes.get("Body") as MeshInstance3D
	_body_mat = _new_vis_material(0.0)
	_fin_mat = _new_vis_material(1.0)
	_eye_mats["EyeL"] = _new_eye_material(Vector3(-1.0, 0.0, 0.0))
	_eye_mats["EyeR"] = _new_eye_material(Vector3(1.0, 0.0, 0.0))

	for node_name in _nodes:
		var n = _nodes[node_name]
		if not (n is MeshInstance3D):
			continue
		var mi := n as MeshInstance3D
		if node_name == "Body":
			mi.material_override = _body_mat
		elif node_name == "EyeL" or node_name == "EyeR":
			mi.material_override = _eye_mats[node_name]
		elif str(node_name).begins_with("Fin"):
			mi.material_override = _fin_mat
		if not _base_pos.has(node_name):
			_base_pos[node_name] = mi.position

	_load_meta()
	_last_root_transform = global_transform
	_update_root_uniforms()


func _load_meta() -> void:
	_meta_ok = false
	if not FileAccess.file_exists(META_PATH):
		push_warning("[MollyVisual] meta file missing: " + META_PATH)
		return
	var parsed = JSON.parse_string(FileAccess.get_file_as_string(META_PATH))
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("[MollyVisual] meta JSON is invalid")
		return
	var deltas: Dictionary = parsed.get("shape_deltas", {})
	for shape in SHAPE_ORDER:
		var src: Dictionary = deltas.get(shape, {})
		var d: Dictionary = {}
		for node_name in src:
			var v = src[node_name]
			d[node_name] = Vector3(float(v[0]), float(v[1]), float(v[2]))
		_shape_deltas[shape] = d
	_meta_ok = true


func _new_vis_material(mesh_mode: float) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = VIS_SHADER
	mat.set_shader_parameter("uMeshMode", mesh_mode)
	mat.set_shader_parameter("uSwimAmp", 0.0)
	return mat


func _new_eye_material(forward: Vector3) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = EYE_SHADER
	mat.set_shader_parameter("uForward", forward)
	mat.set_shader_parameter("uIrisColor", EYE_COLORS["dark"])
	mat.set_shader_parameter("uPupilAngle", 0.34)
	mat.set_shader_parameter("uIrisAngle", 1.02)
	mat.set_shader_parameter("uFacetStrength", 0.04)
	return mat


func _process(delta: float) -> void:
	if _base == null:
		return
	if _swim_amp > 0.0:
		_swim_phase += delta * (2.0 + 4.0 * _swim_amp)
		_set_swim_parameters()
	if not global_transform.is_equal_approx(_last_root_transform):
		_last_root_transform = global_transform
		_update_root_uniforms()


func _update_root_uniforms() -> void:
	if _body_mat == null:
		return
	var inv := global_transform.affine_inverse()
	var b := inv.basis
	# local = inverse_basis * world + inv.origin; rows are used as dot products.
	var row_x := Vector3(b.x.x, b.y.x, b.z.x)
	var row_y := Vector3(b.x.y, b.y.y, b.z.y)
	var row_z := Vector3(b.x.z, b.y.z, b.z.z)
	for mat in [_body_mat, _fin_mat]:
		mat.set_shader_parameter("uRootInvOrigin", inv.origin)
		mat.set_shader_parameter("uRootInvRowX", row_x)
		mat.set_shader_parameter("uRootInvRowY", row_y)
		mat.set_shader_parameter("uRootInvRowZ", row_z)


func _apply_recipe_now() -> void:
	if _base == null or _body == null:
		return
	var r := _recipe
	var stage := str(r.get("stage", "adult"))
	if not STAGE_ROOT_SCALE.has(stage):
		stage = "adult"
	var sex := str(r.get("sex", "F")).to_upper()
	var body: Dictionary = r.get("body", {})
	var fins: Dictionary = r.get("fins", {})
	var eye: Dictionary = r.get("eye", {})
	var color: Dictionary = r.get("color", {})
	var seed_val := float(r.get("seed", 11.0))

	# ---- stage / body blend shapes ------------------------------------------
	var shape_values := {
		"body_balloon": clampf(float(body.get("balloon", 0.0)), 0.0, 1.0),
		"body_male": 1.0 if sex == "M" else 0.0,
		"body_gravid": clampf(float(body.get("gravid", 0.0)), 0.0, 1.0),
		"age_fry": 0.0, "age_juvenile": 0.0, "age_subadult": 0.0,
	}
	var age_key: String = STAGE_AGE_KEY.get(stage, "")
	if age_key != "":
		shape_values[age_key] = 1.0
	for shape in SHAPE_ORDER:
		var idx := _body.find_blend_shape_by_name(shape)
		if idx >= 0:
			_body.set_blend_shape_value(idx, float(shape_values[shape]))

	var root_scale := float(STAGE_ROOT_SCALE.get(stage, 1.0))
	var length_cm := float(r.get("length_cm", 0.0))
	if length_cm > 0.0:
		# Final-game path: adult female base is 6.0 cm = 1.0 unit. Passing an
		# actual standard length makes a 7 cm balloon genuinely larger at the
		# same balloon shape, while a stunted 4.8 cm fish keeps the shape but
		# renders smaller.
		root_scale = length_cm / 6.0
	scale = Vector3.ONE * root_scale
	var eye_scale := float(STAGE_EYE_SCALE.get(stage, 1.0))

	# ---- anchors follow the body shape deltas --------------------------------
	for node_name in FIN_ANCHOR_NAMES:
		var node = _nodes.get(node_name)
		if node == null or not (node is Node3D):
			continue
		var p: Vector3 = _base_pos.get(node_name, Vector3.ZERO)
		for shape in SHAPE_ORDER:
			var d: Dictionary = _shape_deltas.get(shape, {})
			if d.has(node_name):
				p += (d[node_name] as Vector3) * float(shape_values[shape])
		(node as Node3D).position = p

	# ---- fins -----------------------------------------------------------------
	var tail_kind := str(fins.get("tail", "round"))
	if not TAIL_NODES.has(tail_kind):
		tail_kind = "round"
	var dorsal_kind := str(fins.get("dorsal", "short"))
	if not DORSAL_NODES.has(dorsal_kind):
		dorsal_kind = "short"
	var pectoral_kind := str(fins.get("pectoral", "normal"))
	if not PECTORAL_NODES.has(pectoral_kind):
		pectoral_kind = "normal"
	var show_gonopodium := bool(fins.get("gonopodium", false)) or (sex == "M" and stage == "adult")

	for kind in TAIL_NODES:
		var n = _nodes.get(TAIL_NODES[kind])
		if n != null:
			n.visible = kind == tail_kind
	for kind in DORSAL_NODES:
		var n = _nodes.get(DORSAL_NODES[kind])
		if n != null:
			n.visible = kind == dorsal_kind
	for kind in PECTORAL_NODES:
		for node_name in PECTORAL_NODES[kind]:
			var n = _nodes.get(node_name)
			if n != null:
				n.visible = kind == pectoral_kind

	var anal_f = _nodes.get("FinAnalFemale")
	var anal_m = _nodes.get("FinAnalMaleGonopodium")
	if anal_f != null:
		anal_f.visible = not show_gonopodium
	if anal_m != null:
		anal_m.visible = show_gonopodium

	# ---- fin scales -----------------------------------------------------------
	var tail_scale := maxf(0.05, float(fins.get("tail_scale", 1.0)))
	var dorsal_scale := maxf(0.05, float(fins.get("dorsal_scale", 1.0)))
	var pectoral_scale := maxf(0.05, float(fins.get("pectoral_scale", 1.0)))
	if bool(fins.get("sneaky", false)):
		# Sneaky low-dorsal males: same base kit, deliberately low dorsal.
		dorsal_scale = minf(dorsal_scale, 0.35)
	var tail_node = _nodes.get(TAIL_NODES[tail_kind])
	if tail_node != null:
		(tail_node as Node3D).scale = Vector3(1.0, tail_scale, tail_scale)
	var dorsal_node = _nodes.get(DORSAL_NODES[dorsal_kind])
	if dorsal_node != null:
		(dorsal_node as Node3D).scale = Vector3(1.0, dorsal_scale, 1.0)
	for node_name in PECTORAL_NODES[pectoral_kind]:
		var n = _nodes.get(node_name)
		if n != null:
			(n as Node3D).scale = Vector3(1.0, pectoral_scale, pectoral_scale)

	for eye_name in ["EyeL", "EyeR"]:
		var n = _nodes.get(eye_name)
		if n != null:
			(n as Node3D).scale = Vector3.ONE * eye_scale

	# ---- pigment uniforms -----------------------------------------------------
	_set_pigment(_body_mat, color, seed_val)
	_set_pigment(_fin_mat, color, seed_val)
	var mosaic: Dictionary = r.get("mosaic", {})
	var mosaic_strength := clampf(float(mosaic.get("strength", 0.0)), 0.0, 1.0)
	var mosaic_seed := float(mosaic.get("seed", seed_val + 101.0))
	for mat in [_body_mat, _fin_mat]:
		mat.set_shader_parameter("uMosaic", mosaic_strength)
		mat.set_shader_parameter("uMosaicSeed", mosaic_seed)

	# ---- eyes -----------------------------------------------------------------
	var iris_name := str(eye.get("iris", "dark"))
	var iris_col: Color = EYE_COLORS.get(iris_name, EYE_COLORS["dark"])
	for eye_name in _eye_mats:
		var em: ShaderMaterial = _eye_mats[eye_name]
		em.set_shader_parameter("uIrisColor", iris_col)
		em.set_shader_parameter("uFacetStrength", 0.16 if iris_name == "blue_diamond" else 0.04)

	# ---- swim -----------------------------------------------------------------
	_swim_amp = maxf(0.0, float(r.get("swim_amp", 0.0)))
	_set_swim_parameters()
	_update_root_uniforms()
	_last_root_transform = global_transform


func _set_pigment(mat: ShaderMaterial, c: Dictionary, seed_val: float) -> void:
	mat.set_shader_parameter("uSilver", float(c.get("silver", 0.65)))
	mat.set_shader_parameter("uMelaninOn", 1.0 if bool(c.get("melanin", true)) else 0.0)
	mat.set_shader_parameter("uMelaninCover", clampf(float(c.get("cover", 0.0)), 0.0, 1.0))
	var pstr := str(c.get("pattern", "spots"))
	var pmode := 0.0
	if pstr == "bars":
		pmode = 1.0
	elif pstr == "streaks":
		pmode = 2.0
	mat.set_shader_parameter("uPatternMode", pmode)
	mat.set_shader_parameter("uPiebaldCover", clampf(float(c.get("piebald", 0.0)), 0.0, 1.0))
	mat.set_shader_parameter("uXantho", maxf(0.0, float(c.get("xantho", 0.0))))
	mat.set_shader_parameter("uXanthoPatchy", clampf(float(c.get("xantho_patchy", 0.0)), 0.0, 1.0))
	mat.set_shader_parameter("uXanthoHue", clampf(float(c.get("xantho_hue", 0.0)), 0.0, 1.0))
	mat.set_shader_parameter("uBlue", clampf(float(c.get("blue", 0.0)), 0.0, 1.0))
	mat.set_shader_parameter("uHeadBoost", maxf(1.0, float(c.get("head_boost", 1.0))))
	mat.set_shader_parameter("uHeadHue", clampf(float(c.get("head_hue", 0.0)), 0.0, 1.0))
	mat.set_shader_parameter("uMaturity", clampf(float(c.get("maturity", 1.0)), 0.0, 1.0))
	mat.set_shader_parameter("uSaturation", clampf(float(c.get("saturation", 1.0)), 0.0, 1.5))
	mat.set_shader_parameter("uGravidSpot", clampf(float(c.get("gravid_spot", 0.0)), 0.0, 1.0))
	mat.set_shader_parameter("uStress", clampf(float(c.get("stress", 0.0)), 0.0, 1.0))
	mat.set_shader_parameter("uSeed", seed_val)


func _set_swim_parameters() -> void:
	for mat in [_body_mat, _fin_mat]:
		if mat != null:
			mat.set_shader_parameter("uSwimAmp", _swim_amp)
			mat.set_shader_parameter("uSwimPhase", _swim_phase)
