extends Node3D
class_name MollyHybridVisual

## TankSim B1.5 Phase 2 — runtime for the hybrid molly base kit.
##
## The kit contains two approved photographic body shapes, Normal and Balloon
## (NB-01 / NB-03), each with its own fitted modular fin set, two eyes and a
## neutral photo-detail map. Recipes remain the B1 temporary contract; colours,
## patterns and seed-driven variation are applied in the hybrid shader, so a
## single shared kit renders every fish.
##
## Node names on the active kit are the B1 suffixes: Body, FinTailRound etc.
## Pectoral fins stay painted on the photographic body in this first hybrid
## integration pass; tail/dorsal/anal/pelvic/eyes are separate modules.

const BASE_SCENE := preload("res://assets/molly/molly_hybrid_base.glb")
const VIS_SHADER := preload("res://shaders/molly_hybrid.gdshader")
const EYE_SHADER := preload("res://shaders/molly_eye.gdshader")
const DETAIL_TEX := {
	"normal": preload("res://assets/molly/molly_hybrid_detail_normal.png"),
	"balloon": preload("res://assets/molly/molly_hybrid_detail_balloon.png"),
}
const KIT_INFO := {
	"normal": {"root": "KitNormal", "prefix": "Normal_"},
	"balloon": {"root": "KitBalloon", "prefix": "Balloon_"},
}

const TAIL_NODES := {
	"round": "FinTailRound", "lyre": "FinTailLyre", "veil": "FinTailVeil", "butterfly": "FinTailButterfly",
}
const DORSAL_NODES := {
	"short": "FinDorsalShort", "sail": "FinDorsalSail", "veil": "FinDorsalVeil",
}
const FIN_ROLES := ["tail", "dorsal", "anal", "pelvic"]
const FIN_ROLE_IDS := {"tail": 1.0, "dorsal": 2.0, "anal": 3.0, "pelvic": 4.0}
const NODE_SUFFIXES := [
	"Body",
	"FinTailRound", "FinTailLyre", "FinTailVeil", "FinTailButterfly",
	"FinDorsalShort", "FinDorsalSail", "FinDorsalVeil",
	"FinAnalFemale", "FinAnalMaleGonopodium", "FinPelvic",
	"EyeL", "EyeR",
]
const STAGE_ROOT_SCALE := {"fry": 0.34, "juvenile": 0.52, "subadult": 0.76, "adult": 1.0}
const STAGE_EYE_SCALE := {"fry": 1.42, "juvenile": 1.30, "subadult": 1.22, "adult": 1.16}
const STAGE_AGE_KEY := {"fry": "age_fry", "juvenile": "age_juvenile", "subadult": "age_subadult", "adult": ""}
const EYE_COLORS := {
	"dark": Color(0.055, 0.060, 0.068, 1.0),
	"ruby": Color(0.72, 0.035, 0.065, 1.0),
	"amber": Color(0.83, 0.47, 0.055, 1.0),
	"blue_diamond": Color(0.08, 0.46, 0.93, 1.0),
}

var _base: Node3D
var _kit_roots: Dictionary = {}
var _kit_nodes: Dictionary = {}
var _kit_mats: Dictionary = {}
var _active_kind := ""
var _kit_root: Node3D
var _nodes: Dictionary = {}
var _body: MeshInstance3D
var _body_mat: ShaderMaterial
var _fin_mats: Array = []
var _all_mats: Array = []
var _eye_mats: Dictionary = {}
var _recipe: Dictionary = {}
var _swim_phase := 0.0
var _swim_amp := 0.0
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


func get_active_kit_name() -> String:
	return _active_kind


## Called by TSWorld every simulation frame for fish that use this runtime as
## a tank inhabitant. It keeps the hand-off between the existing school/feed
## behaviour and the hybrid shader's lateral swim wave in sync.
func set_swim_loop(phase: float, amp: float, stress: float = 0.0) -> void:
	_swim_phase = phase
	_swim_amp = maxf(0.0, amp)
	for mat in _all_mats:
		if mat != null:
			mat.set_shader_parameter("uSwimPhase", _swim_phase)
			mat.set_shader_parameter("uSwimAmp", _swim_amp)
			mat.set_shader_parameter("uStress", clampf(stress, 0.0, 1.0))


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
		push_error("[MollyHybridVisual] could not instantiate molly_hybrid_base.glb")
		return
	add_child(_base)

	for kind in KIT_INFO:
		var info: Dictionary = KIT_INFO[kind]
		var root := _base.find_child(str(info["root"]), true, false) as Node3D
		if root == null:
			push_error("[MollyHybridVisual] missing kit root: " + str(info["root"]))
			continue
		_kit_roots[kind] = root
		root.visible = false
		var body_mat := _new_vis_material(kind, 0.0)
		# Each fin role gets its own material so the vertex shader can add
		# root-anchored secondary motion (tail fan, dorsal flutter, anal/pelvic
		# trail) without moving the body or breaking the fin root attachment.
		var fin_mats := {}
		for role in FIN_ROLES:
			fin_mats[role] = _new_vis_material(kind, 1.0, str(role))
		var eye_mats := {
			"EyeL": _new_eye_material(Vector3(-1.0, 0.0, 0.0)),
			"EyeR": _new_eye_material(Vector3(1.0, 0.0, 0.0)),
		}
		_kit_mats[kind] = {"body": body_mat, "fins": fin_mats, "eyes": eye_mats}
		var nodes := {}
		for suffix in NODE_SUFFIXES:
			var n := root.find_child(str(info["prefix"]) + suffix, true, false)
			if n == null:
				push_warning("[MollyHybridVisual] missing node: " + str(info["prefix"]) + suffix)
				continue
			nodes[suffix] = n
			if n is MeshInstance3D:
				var mi := n as MeshInstance3D
				if suffix == "Body":
					mi.material_override = body_mat
				elif suffix == "EyeL" or suffix == "EyeR":
					mi.material_override = eye_mats[suffix]
				else:
					var role := _fin_role_for_suffix(suffix)
					if role != "" and fin_mats.has(role):
						mi.material_override = fin_mats[role]
		_kit_nodes[kind] = nodes
	_activate_kind("normal")
	_last_root_transform = global_transform
	_update_root_uniforms()


func _activate_kind(kind: String) -> void:
	if not _kit_roots.has(kind):
		kind = "normal" if _kit_roots.has("normal") else str(_kit_roots.keys()[0])
	if kind == _active_kind:
		return
	if _active_kind != "":
		(_kit_roots[_active_kind] as Node3D).visible = false
	_active_kind = kind
	_kit_root = _kit_roots[kind] as Node3D
	_kit_root.visible = true
	_nodes = _kit_nodes.get(kind, {})
	var mats: Dictionary = _kit_mats.get(kind, {})
	_body = _nodes.get("Body") as MeshInstance3D
	_body_mat = mats.get("body") as ShaderMaterial
	_fin_mats = []
	var role_mats: Dictionary = mats.get("fins", {})
	for role in FIN_ROLES:
		_fin_mats.append(role_mats.get(role))
	_all_mats = []
	if _body_mat != null:
		_all_mats.append(_body_mat)
	for mat in _fin_mats:
		if mat != null:
			_all_mats.append(mat)
	_eye_mats = mats.get("eyes", {})


func _fin_role_for_suffix(suffix: String) -> String:
	if suffix.begins_with("FinTail"):
		return "tail"
	if suffix.begins_with("FinDorsal"):
		return "dorsal"
	if suffix.begins_with("FinAnal"):
		return "anal"
	if suffix == "FinPelvic":
		return "pelvic"
	return ""


func _new_vis_material(kind: String, mesh_mode: float, role: String = "") -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	mat.shader = VIS_SHADER
	mat.set_shader_parameter("uMeshMode", mesh_mode)
	mat.set_shader_parameter("uFinRole", float(FIN_ROLE_IDS.get(role, 0.0)))
	mat.set_shader_parameter("uFinRoot", Vector3.ZERO)
	mat.set_shader_parameter("uSwimAmp", 0.0)
	mat.set_shader_parameter("uDetailTex", DETAIL_TEX[kind])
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
	var row_x := Vector3(b.x.x, b.y.x, b.z.x)
	var row_y := Vector3(b.x.y, b.y.y, b.z.y)
	var row_z := Vector3(b.x.z, b.y.z, b.z.z)
	for mat in _all_mats:
		if mat == null:
			continue
		mat.set_shader_parameter("uRootInvOrigin", inv.origin)
		mat.set_shader_parameter("uRootInvRowX", row_x)
		mat.set_shader_parameter("uRootInvRowY", row_y)
		mat.set_shader_parameter("uRootInvRowZ", row_z)


func _update_fin_anchors() -> void:
	# Fin nodes have their origins at the fin roots. Pass each root position in
	# the same root-local space the shader uses for v_fish_pos, so secondary
	# motion is zero at the attachment and grows toward the fin edge.
	if _active_kind == "" or not _kit_mats.has(_active_kind):
		return
	var mats: Dictionary = _kit_mats[_active_kind].get("fins", {})
	var tail_kind := "round"
	for kind in TAIL_NODES:
		var n = _nodes.get(TAIL_NODES[kind]) as Node3D
		if n != null and n.visible:
			tail_kind = kind
			break
	var dorsal_kind := "short"
	for kind in DORSAL_NODES:
		var dn = _nodes.get(DORSAL_NODES[kind]) as Node3D
		if dn != null and dn.visible:
			dorsal_kind = kind
			break
	var anal_node = _nodes.get("FinAnalMaleGonopodium") as Node3D
	if anal_node == null or not anal_node.visible:
		anal_node = _nodes.get("FinAnalFemale") as Node3D
	var reps := {
		"tail": _nodes.get(TAIL_NODES[tail_kind]),
		"dorsal": _nodes.get(DORSAL_NODES[dorsal_kind]),
		"anal": anal_node,
		"pelvic": _nodes.get("FinPelvic"),
	}
	for role in FIN_ROLES:
		var mat = mats.get(role) as ShaderMaterial
		var node = reps.get(role) as Node3D
		if mat == null or node == null:
			continue
		mat.set_shader_parameter("uFinRoot", to_local(node.global_position))


func _apply_recipe_now() -> void:
	if _base == null:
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

	# ---- body variant: approved normal / balloon hybrid kit -------------------
	var balloon := clampf(float(body.get("balloon", 0.0)), 0.0, 1.0)
	_activate_kind("balloon" if balloon >= 0.5 else "normal")
	if _body == null:
		return
	var male := 1.0 if sex == "M" else 0.0
	var gravid := clampf(float(body.get("gravid", 0.0)), 0.0, 1.0)
	# The hybrid kit uses two approved photo bodies instead of B1 blend shapes.
	# Male/gravid variation is applied as a subtle whole-kit proportion change.
	(_kit_root as Node3D).scale = Vector3(
		1.0 - 0.04 * male + 0.01 * gravid,
		1.0 - 0.045 * male + 0.075 * gravid,
		1.0 - 0.015 * male + 0.015 * gravid
	)

	# ---- root scale: stage fallback or actual standard length -----------------
	var root_scale := float(STAGE_ROOT_SCALE.get(stage, 1.0))
	var length_cm := float(r.get("length_cm", 0.0))
	if length_cm > 0.0:
		root_scale = length_cm / 6.0
	scale = Vector3.ONE * root_scale
	var eye_scale := float(STAGE_EYE_SCALE.get(stage, 1.0)) / 1.16

	# ---- fins -----------------------------------------------------------------
	var tail_kind := str(fins.get("tail", "round"))
	if not TAIL_NODES.has(tail_kind):
		tail_kind = "round"
	var dorsal_kind := str(fins.get("dorsal", "short"))
	if not DORSAL_NODES.has(dorsal_kind):
		dorsal_kind = "short"
	var show_gonopodium := bool(fins.get("gonopodium", false)) or (sex == "M" and stage == "adult")
	for kind in TAIL_NODES:
		var n = _nodes.get(TAIL_NODES[kind])
		if n != null:
			n.visible = kind == tail_kind
	for kind in DORSAL_NODES:
		var n = _nodes.get(DORSAL_NODES[kind])
		if n != null:
			n.visible = kind == dorsal_kind
	var anal_f = _nodes.get("FinAnalFemale")
	var anal_m = _nodes.get("FinAnalMaleGonopodium")
	if anal_f != null:
		anal_f.visible = not show_gonopodium
	if anal_m != null:
		anal_m.visible = show_gonopodium

	var tail_scale := maxf(0.05, float(fins.get("tail_scale", 1.0)))
	var dorsal_scale := maxf(0.05, float(fins.get("dorsal_scale", 1.0)))
	if bool(fins.get("sneaky", false)):
		dorsal_scale = minf(dorsal_scale, 0.35)
	var tail_node = _nodes.get(TAIL_NODES[tail_kind])
	if tail_node != null:
		(tail_node as Node3D).scale = Vector3(1.0, tail_scale, tail_scale)
	var dorsal_node = _nodes.get(DORSAL_NODES[dorsal_kind])
	if dorsal_node != null:
		(dorsal_node as Node3D).scale = Vector3(1.0, dorsal_scale, 1.0)
	for eye_name in ["EyeL", "EyeR"]:
		var n = _nodes.get(eye_name)
		if n != null:
			(n as Node3D).scale = Vector3.ONE * eye_scale
	_update_fin_anchors()

	# ---- pigment uniforms -----------------------------------------------------
	for mat in _all_mats:
		_set_pigment(mat, color, seed_val)
	var mosaic: Dictionary = r.get("mosaic", {})
	var mosaic_strength := clampf(float(mosaic.get("strength", 0.0)), 0.0, 1.0)
	var mosaic_seed := float(mosaic.get("seed", seed_val + 101.0))
	for mat in _all_mats:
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
	for mat in _all_mats:
		if mat != null:
			mat.set_shader_parameter("uSwimAmp", _swim_amp)
			mat.set_shader_parameter("uSwimPhase", _swim_phase)
