extends SceneTree

## B1 headless verification for the molly base kit + MollyVisual.
## Run:
##   godot --headless --path godot --script res://tools/test_molly.gd

const VisualScript := preload("res://scripts/molly_visual.gd")
const Cases := preload("res://tools/molly_cases.gd")

var _fails := 0
var _checks := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, msg: String) -> void:
	_checks += 1
	if ok:
		print("  PASS ", msg)
	else:
		_fails += 1
		print("  FAIL ", msg)


func _visible_count(names: Array) -> int:
	var n := 0
	for nm in names:
		var node = _m.get_molly_node(nm)
		if node != null and (node as Node3D).visible:
			n += 1
	return n


var _m: Node3D


func _run() -> void:
	print("[test_molly] B1 base kit")
	var packed := load("res://assets/molly/molly_base.glb") as PackedScene
	_check(packed != null, "molly_base.glb loads as PackedScene")

	_m = VisualScript.new()
	root.add_child(_m)
	await process_frame

	var body := _m.get_molly_node("Body") as MeshInstance3D
	_check(body != null, "Body MeshInstance3D exists")
	_check(body != null and body.mesh != null, "Body has a mesh")
	if body != null and body.mesh != null:
		var mesh := body.mesh
		_check(mesh.get_blend_shape_count() == 6, "Body has 6 blend shapes")
		var names: Array = []
		for i in range(mesh.get_blend_shape_count()):
			names.append(str(mesh.get_blend_shape_name(i)))
		print("  shapes: ", names)
		for want in ["body_balloon", "body_male", "body_gravid", "age_fry", "age_juvenile", "age_subadult"]:
			_check(names.has(want), "blend shape " + want)
		_check(mesh.get_surface_count() == 1, "Body has 1 surface")
		_check((mesh.surface_get_format(0) & Mesh.ARRAY_FORMAT_COLOR) != 0, "Body has vertex COLOR_0")

	var mesh_nodes := _m.find_children("*", "MeshInstance3D", true, false)
	_check(mesh_nodes.size() == 20, "20 MeshInstance3D nodes (got %d)" % mesh_nodes.size())
	var tri_total := 0
	for mn in mesh_nodes:
		var mi := mn as MeshInstance3D
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var arr := mi.mesh.surface_get_arrays(0)
			var idx = arr[Mesh.ARRAY_INDEX]
			if idx != null:
				tri_total += int(idx.size() / 3)
			else:
				tri_total += int((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3)
	print("  triangles: ", tri_total)
	_check(tri_total < 8000, "total triangle count < 8000 (got %d)" % tri_total)

	for case in Cases.cases():
		_m.apply_recipe(case)
		await process_frame
		_verify_case(case)
	for case in Cases.special_cases():
		_m.apply_recipe(case)
		await process_frame
		_verify_case(case)

	# Extra eye colour shader checks (amber is not in the preview grid).
	_m.apply_recipe({
		"stage": "adult", "sex": "F", "seed": 99,
		"fins": {"tail": "round", "dorsal": "short", "pectoral": "normal", "gonopodium": false},
		"eye": {"iris": "amber"}, "color": {"silver": 0.7}, "swim_amp": 0.0,
	})
	await process_frame
	var eye_r := _m.get_molly_node("EyeR") as MeshInstance3D
	var eye_mat := eye_r.material_override as ShaderMaterial
	_check(eye_mat != null and eye_mat.get_shader_parameter("uIrisColor") != null, "amber eye material set")

	# The advertised MollyVisual scene must load and build the same kit.
	var scene_packed := load("res://scenes/molly_visual.tscn") as PackedScene
	_check(scene_packed != null, "molly_visual.tscn loads as PackedScene")
	if scene_packed != null:
		var scene_inst = scene_packed.instantiate()
		root.add_child(scene_inst)
		await process_frame
		_check(scene_inst.get_molly_node("Body") != null, "molly_visual.tscn instantiates the Body")
		scene_inst.queue_free()
		await process_frame

	print("[test_molly] checks=%d fails=%d" % [_checks, _fails])
	_m.queue_free()
	await process_frame
	quit(1 if _fails > 0 else 0)


func _verify_case(case: Dictionary) -> void:
	var nm := str(case.get("name", "?"))
	print("- case ", nm)
	var body := _m.get_molly_node("Body") as MeshInstance3D
	var fins: Dictionary = case.get("fins", {})
	var balloon := float(case.get("body", {}).get("balloon", 0.0))
	var sex := str(case.get("sex", "F")).to_upper()
	var stage := str(case.get("stage", "adult"))

	var tail_kind := str(fins.get("tail", "round"))
	var dorsal_kind := str(fins.get("dorsal", "short"))
	var pectoral_kind := str(fins.get("pectoral", "normal"))

	var tail_nodes := {"round": "FinTailRound", "lyre": "FinTailLyre", "veil": "FinTailVeil", "butterfly": "FinTailButterfly"}
	for k in tail_nodes:
		var n = _m.get_molly_node(tail_nodes[k]) as Node3D
		_check(n.visible == (k == tail_kind), "tail visible == " + k)
	var dorsal_nodes := {"short": "FinDorsalShort", "sail": "FinDorsalSail", "veil": "FinDorsalVeil"}
	for k in dorsal_nodes:
		var n = _m.get_molly_node(dorsal_nodes[k]) as Node3D
		_check(n.visible == (k == dorsal_kind), "dorsal visible == " + k)
	var pec_nodes := {
		"normal": ["FinPectoralNormalL", "FinPectoralNormalR"],
		"longfin": ["FinPectoralLongfinL", "FinPectoralLongfinR"],
		"butterfly": ["FinPectoralButterflyL", "FinPectoralButterflyR"],
	}
	for k in pec_nodes:
		for node_name in pec_nodes[k]:
			var n = _m.get_molly_node(node_name) as Node3D
			_check(n.visible == (k == pectoral_kind), "pectoral visible == " + k)

	var gono := bool(fins.get("gonopodium", false)) or (sex == "M" and stage == "adult")
	var f_anal = _m.get_molly_node("FinAnalFemale") as Node3D
	var m_anal = _m.get_molly_node("FinAnalMaleGonopodium") as Node3D
	_check(f_anal.visible == not gono, "female anal visibility")
	_check(m_anal.visible == gono, "male gonopodium visibility")

	if body != null:
		var bi := body.find_blend_shape_by_name("body_balloon")
		var mi := body.find_blend_shape_by_name("body_male")
		_check(bi >= 0 and absf(body.get_blend_shape_value(bi) - balloon) < 0.001, "balloon shape value")
		_check(mi >= 0 and absf(body.get_blend_shape_value(mi) - (1.0 if sex == "M" else 0.0)) < 0.001, "male shape value")
		var age_key: String = {"fry": "age_fry", "juvenile": "age_juvenile", "subadult": "age_subadult"}.get(stage, "")
		if age_key != "":
			var ai := body.find_blend_shape_by_name(age_key)
			_check(ai >= 0 and absf(body.get_blend_shape_value(ai) - 1.0) < 0.001, age_key + " shape value")
	var expected_scale := float({"fry": 0.34, "juvenile": 0.52, "subadult": 0.76, "adult": 1.0}.get(stage, 1.0))
	if case.has("length_cm"):
		expected_scale = float(case["length_cm"]) / 6.0
	_check(absf(_m.scale.x - expected_scale) < 0.001, "root scale")

	var tail_node := _m.get_molly_node(tail_nodes[tail_kind]) as Node3D
	var expected_tail_visible := tail_node.visible
	_check(expected_tail_visible, "selected tail visible")
	var dorsal_node := _m.get_molly_node(dorsal_nodes[dorsal_kind]) as Node3D
	if bool(fins.get("sneaky", false)):
		_check(dorsal_node.scale.y <= 0.36, "sneaky low-dorsal scale (%.2f)" % dorsal_node.scale.y)
	var body_mat := body.material_override as ShaderMaterial
	var want_mosaic := float(case.get("mosaic", {}).get("strength", 0.0))
	_check(absf(float(body_mat.get_shader_parameter("uMosaic")) - want_mosaic) < 0.001, "mosaic overlay uniform")
	if balloon > 0.5:
		# Projected delta: y (forward) shrinks; in Godot the tail root moves +Z.
		_check(tail_node.position.z > -0.295, "balloon moves tail root forward (z=%.3f)" % tail_node.position.z)
	else:
		_check(absf(tail_node.position.z - (-0.30)) < 0.002, "normal tail root base position")

	# Eye colour / orientation.
	var iris := str(case.get("eye", {}).get("iris", "dark"))
	var er := _m.get_molly_node("EyeR") as MeshInstance3D
	var el := _m.get_molly_node("EyeL") as MeshInstance3D
	var mr := er.material_override as ShaderMaterial
	var ml := el.material_override as ShaderMaterial
	var expected_colors := {
		"dark": Color(0.055, 0.060, 0.068, 1.0),
		"ruby": Color(0.72, 0.035, 0.065, 1.0),
		"amber": Color(0.83, 0.47, 0.055, 1.0),
		"blue_diamond": Color(0.08, 0.46, 0.93, 1.0),
	}
	var ec: Color = mr.get_shader_parameter("uIrisColor")
	var want_c: Color = expected_colors.get(iris, expected_colors["dark"])
	_check(ec.is_equal_approx(want_c), "eye iris colour = " + iris)
	_check((mr.get_shader_parameter("uForward") as Vector3).is_equal_approx(Vector3(1, 0, 0)), "right eye forward +X")
	_check((ml.get_shader_parameter("uForward") as Vector3).is_equal_approx(Vector3(-1, 0, 0)), "left eye forward -X")
