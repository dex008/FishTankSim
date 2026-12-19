extends SceneTree

## B1.5 Phase 2 headless verification for the hybrid molly kit + runtime.
## Run:
##   godot --headless --path godot --script res://tools/test_molly_hybrid.gd

const VisualScript := preload("res://scripts/molly_hybrid_visual.gd")
const Cases := preload("res://tools/molly_cases.gd")

var _fails := 0
var _checks := 0
var _m: Node3D


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, msg: String) -> void:
	_checks += 1
	if ok:
		print("  PASS ", msg)
	else:
		_fails += 1
		print("  FAIL ", msg)


func _visible_tris() -> int:
	var total := 0
	for mn in _m.find_children("*", "MeshInstance3D", true, false):
		var mi := mn as MeshInstance3D
		if not mi.is_visible_in_tree() or mi.mesh == null:
			continue
		for s in range(mi.mesh.get_surface_count()):
			var arr := mi.mesh.surface_get_arrays(s)
			var idx = arr[Mesh.ARRAY_INDEX]
			if idx != null:
				total += int(idx.size() / 3)
			else:
				total += int((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3)
	return total


func _run() -> void:
	print("[test_molly_hybrid] B1.5 Phase 2 hybrid kit")
	var packed := load("res://assets/molly/molly_hybrid_base.glb") as PackedScene
	_check(packed != null, "molly_hybrid_base.glb loads as PackedScene")
	var _probe = packed.instantiate()
	var all_names: Array = []
	for n in _probe.find_children("*", "MeshInstance3D", true, false):
		all_names.append(str(n.name))
	_check(_probe.find_child("KitNormal", true, false) != null, "KitNormal root exists")
	_check(_probe.find_child("KitBalloon", true, false) != null, "KitBalloon root exists")
	_check(all_names.size() == 26, "26 mesh nodes across both kits (got %d)" % all_names.size())
	_check(all_names.has("Normal_Body") and all_names.has("Balloon_Body"), "both hybrid Body meshes exist")
	_check(all_names.has("Normal_FinTailVeil") and all_names.has("Balloon_FinTailVeil"), "tail modules exist in both kits")
	_check(all_names.has("Normal_FinDorsalSail") and all_names.has("Balloon_FinDorsalSail"), "dorsal modules exist in both kits")
	_check(all_names.has("Normal_EyeL") and all_names.has("Balloon_EyeR"), "modular eye nodes exist")
	_probe.free()

	_m = VisualScript.new()
	root.add_child(_m)
	await process_frame
	_check(_m.get_active_kit_name() == "normal", "default kit is normal")
	_check(_m.get_molly_node("Body") != null, "Body exists on active kit")
	var body := _m.get_molly_node("Body") as MeshInstance3D
	_check(body != null and body.mesh != null, "active Body has a mesh")
	_check(body != null and body.mesh.get_surface_count() == 1, "hybrid Body has 1 surface")
	_check(body != null and body.mesh.get_blend_shape_count() == 0, "hybrid Body is a photo mesh (no legacy blend shapes)")
	var body_mat := body.material_override as ShaderMaterial
	_check(body_mat != null and body_mat.shader != null, "Body uses hybrid shader material")
	_check(body_mat != null and body_mat.shader.resource_path == "res://shaders/molly_hybrid.gdshader", "body shader path")
	_check(body_mat != null and body_mat.get_shader_parameter("uDetailTex") != null, "body detail texture bound")
	_check(body_mat != null and body_mat.get_shader_parameter("uMeshMode") == 0.0, "body shader mode = body")

	var normal_kit := _m.find_child("KitNormal", true, false) as Node3D
	var balloon_kit := _m.find_child("KitBalloon", true, false) as Node3D
	_check(normal_kit != null and normal_kit.visible, "normal kit visible at start")
	_check(balloon_kit != null and not balloon_kit.visible, "balloon kit hidden at start")

	_m.apply_recipe({"stage": "adult", "sex": "F", "seed": 13, "body": {"balloon": 1.0}, "fins": {"tail": "veil", "dorsal": "sail"}, "eye": {"iris": "blue_diamond"}})
	await process_frame
	_check(_m.get_active_kit_name() == "balloon", "balloon recipe selects balloon kit")
	_check(balloon_kit.visible and not normal_kit.visible, "balloon kit visible / normal hidden")
	_check(_m.get_molly_node("Body").name == "Balloon_Body", "active Body switches to Balloon_Body")
	_check((_m.get_molly_node("FinTailVeil") as Node3D).visible, "veil tail visible on balloon kit")
	_check(not (_m.get_molly_node("FinTailRound") as Node3D).visible, "round tail hidden on balloon kit")
	_check((_m.get_molly_node("FinDorsalSail") as Node3D).visible, "sail dorsal visible on balloon kit")
	_m.apply_recipe({"stage": "adult", "sex": "F", "seed": 11, "body": {"balloon": 0.0}, "fins": {"tail": "round", "dorsal": "short"}})
	await process_frame
	_check(_m.get_active_kit_name() == "normal", "normal recipe switches back to normal kit")

	var max_tris := 0
	for case in Cases.cases():
		_m.apply_recipe(case)
		await process_frame
		_verify_case(case)
		max_tris = maxi(max_tris, _visible_tris())
	for case in Cases.special_cases():
		_m.apply_recipe(case)
		await process_frame
		_verify_case(case)
		max_tris = maxi(max_tris, _visible_tris())
	print("  max visible hybrid triangles in a recipe: ", max_tris)
	# Stage 2 added pectoral sheets. The fin-root cut-gap fix keeps the original
	# body underlap beneath fin roots (223 more body faces than the Stage-3
	# duplicate-removal experiment), so the budget is 29k again.
	_check(max_tris <= 29000, "all recipes stay at <= 29k visible triangles (got %d)" % max_tris)

	# Seed determinism and pattern/colour uniform coverage.
	var a := {"stage": "adult", "sex": "F", "seed": 77, "color": {"silver": 0.3, "cover": 0.6, "pattern": "bars", "xantho": 0.8, "piebald": 0.2}, "mosaic": {"strength": 0.5, "seed": 4.0}, "swim_amp": 0.3}
	_m.apply_recipe(a)
	await process_frame
	body = _m.get_molly_node("Body") as MeshInstance3D
	body_mat = body.material_override as ShaderMaterial
	_check(absf(float(body_mat.get_shader_parameter("uSilver")) - 0.3) < 0.001, "silver uniform")
	_check(absf(float(body_mat.get_shader_parameter("uMelaninCover")) - 0.6) < 0.001, "melanin cover uniform")
	_check(int(body_mat.get_shader_parameter("uPatternMode")) == 1, "bars pattern mode")
	_check(absf(float(body_mat.get_shader_parameter("uXantho")) - 0.8) < 0.001, "xanthophore uniform")
	_check(absf(float(body_mat.get_shader_parameter("uPiebaldCover")) - 0.2) < 0.001, "piebald uniform")
	_check(absf(float(body_mat.get_shader_parameter("uMosaic")) - 0.5) < 0.001, "mosaic uniform")
	_check(absf(float(body_mat.get_shader_parameter("uSwimAmp")) - 0.3) < 0.001, "swim amp uniform")

	# Eye colour / orientation, plus no colour on legacy B1 asset mutated.
	_m.apply_recipe({"stage": "adult", "sex": "F", "seed": 99, "eye": {"iris": "amber"}, "color": {"silver": 0.7}})
	await process_frame
	var er := _m.get_molly_node("EyeR") as MeshInstance3D
	var el := _m.get_molly_node("EyeL") as MeshInstance3D
	var mr := er.material_override as ShaderMaterial
	var ml := el.material_override as ShaderMaterial
	_check(mr != null and ml != null, "modular eye materials exist")
	if mr != null and ml != null:
		_check((mr.get_shader_parameter("uIrisColor") as Color).is_equal_approx(Color(0.83, 0.47, 0.055, 1.0)), "amber iris colour")
		_check((mr.get_shader_parameter("uForward") as Vector3).is_equal_approx(Vector3(1, 0, 0)), "right eye forward +X")
		_check((ml.get_shader_parameter("uForward") as Vector3).is_equal_approx(Vector3(-1, 0, 0)), "left eye forward -X")

	# Asset contract: hybrid scene stays an independent class; B1 still loads.
	var legacy := load("res://assets/molly/molly_base.glb") as PackedScene
	_check(legacy != null, "legacy B1 molly_base.glb remains loadable for rollback")
	print("[test_molly_hybrid] checks=%d fails=%d" % [_checks, _fails])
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
	_check(_m.get_active_kit_name() == ("balloon" if balloon >= 0.5 else "normal"), "kit matches balloon flag")
	_check(body != null and body.mesh != null, "Body exists")

	var tail_kind := str(fins.get("tail", "round"))
	if not ["round", "lyre", "veil", "butterfly"].has(tail_kind):
		tail_kind = "round"
	var tail_nodes := {"round": "FinTailRound", "lyre": "FinTailLyre", "veil": "FinTailVeil", "butterfly": "FinTailButterfly"}
	for k in tail_nodes:
		var n = _m.get_molly_node(tail_nodes[k]) as Node3D
		_check(n != null and n.visible == (k == tail_kind), "tail visible == " + k)
	var dorsal_kind := str(fins.get("dorsal", "short"))
	if not ["short", "sail", "veil"].has(dorsal_kind):
		dorsal_kind = "short"
	var dorsal_nodes := {"short": "FinDorsalShort", "sail": "FinDorsalSail", "veil": "FinDorsalVeil"}
	for k in dorsal_nodes:
		var n = _m.get_molly_node(dorsal_nodes[k]) as Node3D
		_check(n != null and n.visible == (k == dorsal_kind), "dorsal visible == " + k)

	var gono := bool(fins.get("gonopodium", false)) or (sex == "M" and stage == "adult")
	var f_anal = _m.get_molly_node("FinAnalFemale") as Node3D
	var m_anal = _m.get_molly_node("FinAnalMaleGonopodium") as Node3D
	_check(f_anal != null and f_anal.visible == not gono, "female anal visibility")
	_check(m_anal != null and m_anal.visible == gono, "male gonopodium visibility")
	_check(_m.get_molly_node("FinPelvic") != null, "pelvic fin module present")

	var expected_scale := float({"fry": 0.34, "juvenile": 0.52, "subadult": 0.76, "adult": 1.0}.get(stage, 1.0))
	if case.has("length_cm"):
		expected_scale = float(case["length_cm"]) / 6.0
	_check(absf(_m.scale.x - expected_scale) < 0.001, "root scale")

	var dorsal_node := _m.get_molly_node(dorsal_nodes[dorsal_kind]) as Node3D
	if bool(fins.get("sneaky", false)):
		_check(dorsal_node.scale.y <= 0.36, "sneaky low-dorsal scale (%.2f)" % dorsal_node.scale.y)
	# tail / dorsal scales applied
	var tail_node := _m.get_molly_node(tail_nodes[tail_kind]) as Node3D
	if case.has("fins") and (case["fins"] as Dictionary).has("tail_scale"):
		_check(absf(tail_node.scale.y - float(case["fins"]["tail_scale"])) < 0.001, "tail scale")
	var body_mat := body.material_override as ShaderMaterial
	var want_mosaic := float(case.get("mosaic", {}).get("strength", 0.0))
	_check(absf(float(body_mat.get_shader_parameter("uMosaic")) - want_mosaic) < 0.001, "mosaic overlay uniform")

	var iris := str(case.get("eye", {}).get("iris", "dark"))
	var er := _m.get_molly_node("EyeR") as MeshInstance3D
	var mr := er.material_override as ShaderMaterial
	var expected_colors := {
		"dark": Color(0.055, 0.060, 0.068, 1.0),
		"ruby": Color(0.72, 0.035, 0.065, 1.0),
		"amber": Color(0.83, 0.47, 0.055, 1.0),
		"blue_diamond": Color(0.08, 0.46, 0.93, 1.0),
	}
	var want_c: Color = expected_colors.get(iris, expected_colors["dark"])
	_check((mr.get_shader_parameter("uIrisColor") as Color).is_equal_approx(want_c), "eye iris colour = " + iris)
