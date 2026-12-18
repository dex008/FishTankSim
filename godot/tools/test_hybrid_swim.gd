extends SceneTree

## Stage-1 hybrid swim runtime checks: per-role fin materials, root anchors,
## and the shared swim-loop hand-off (body + tail/dorsal/anal/pelvic).

var _checks := 0
var _fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, msg: String) -> void:
	_checks += 1
	if ok:
		print("  PASS ", msg)
	else:
		_fails += 1
		print("  FAIL ", msg)


func _run() -> void:
	print("[test_hybrid_swim] Stage 1 articulated swim")
	var Cases = load("res://tools/molly_cases.gd")
	var r: Dictionary = Cases.cases()[14].duplicate(true) # calico
	r["body"]["balloon"] = 1.0
	r["fins"]["tail"] = "veil"
	r["fins"]["dorsal"] = "sail"
	r["sex"] = "F"
	r["swim_amp"] = 0.0
	var m = MollyHybridVisual.new()
	root.add_child(m)
	m.apply_recipe(r)
	await process_frame

	var body := m.get_molly_node("Body") as MeshInstance3D
	var bm := body.material_override as ShaderMaterial
	_check(bm != null and float(bm.get_shader_parameter("uFinRole")) == 0.0, "body material is role 0")
	_check(float(bm.get_shader_parameter("uMeshMode")) == 0.0, "body still has body shader mode")

	var roles := {
		"FinTailVeil": 1.0, "FinDorsalSail": 2.0, "FinAnalFemale": 3.0, "FinPelvic": 4.0,
	}
	var anchors := {}
	for nm in roles:
		var mi := m.get_molly_node(nm) as MeshInstance3D
		_check(mi != null, nm + " node exists")
		var mat := mi.material_override as ShaderMaterial
		_check(mat != null and float(mat.get_shader_parameter("uFinRole")) == roles[nm], nm + " uses its own fin role material")
		_check(float(mat.get_shader_parameter("uMeshMode")) == 1.0, nm + " uses fin shader mode")
		var anchor: Vector3 = mat.get_shader_parameter("uFinRoot")
		anchors[nm] = anchor
	var tail_root: Vector3 = anchors["FinTailVeil"]
	var dorsal_root: Vector3 = anchors["FinDorsalSail"]
	var anal_root: Vector3 = anchors["FinAnalFemale"]
	var pelvic_root: Vector3 = anchors["FinPelvic"]
	_check(tail_root.z < -0.20, "tail anchor is at the peduncle root (z=%.3f)" % tail_root.z)
	_check(dorsal_root.y > 0.12, "dorsal anchor sits on the back (y=%.3f)" % dorsal_root.y)
	_check(anal_root.y < -0.10, "anal anchor hangs below the body (y=%.3f)" % anal_root.y)
	_check(pelvic_root.z > 0.0 and pelvic_root.y < -0.10, "pelvic anchor sits at the belly/vent")

	# All tail variants share the tail role material and the same anchor.
	for nm in ["FinTailRound", "FinTailLyre", "FinTailButterfly"]:
		var tmat := (m.get_molly_node(nm) as MeshInstance3D).material_override as ShaderMaterial
		_check(tmat == m.get_molly_node("FinTailVeil").material_override, nm + " shares the tail-role material")
		var tv: Vector3 = tmat.get_shader_parameter("uFinRoot")
		_check(tv.distance_to(tail_root) < 0.001, nm + " uses the same tail root anchor")

	# set_swim_loop must reach body AND every fin role.
	m.set_swim_loop(1.25, 0.8, 0.35)
	for nm in ["Body", "FinTailVeil", "FinDorsalSail", "FinAnalFemale", "FinPelvic"]:
		var sm := (m.get_molly_node(nm) as MeshInstance3D).material_override as ShaderMaterial
		_check(absf(float(sm.get_shader_parameter("uSwimAmp")) - 0.8) < 0.0001, nm + " gets swim amplitude")
		_check(absf(float(sm.get_shader_parameter("uSwimPhase")) - 1.25) < 0.0001, nm + " gets swim phase")
		_check(absf(float(sm.get_shader_parameter("uStress")) - 0.35) < 0.0001, nm + " gets stress value")

	# Male gonopodium takes the anal role; switching kit refreshes anchors/roles.
	var r2: Dictionary = Cases.cases()[12].duplicate(true) # blue electric
	r2["body"]["balloon"] = 1.0
	r2["sex"] = "M"
	r2["fins"]["gonopodium"] = true
	m.apply_recipe(r2)
	await process_frame
	var gm := m.get_molly_node("FinAnalMaleGonopodium") as MeshInstance3D
	var gmat := gm.material_override as ShaderMaterial
	_check(gm.visible, "gonopodium visible for adult male")
	_check(float(gmat.get_shader_parameter("uFinRole")) == 3.0, "gonopodium uses the anal role")
	_check((gmat.get_shader_parameter("uFinRoot") as Vector3).y < -0.10, "balloon male gonopodium anchor refreshed")
	_check(m.get_active_kit_name() == "balloon", "balloon kit active after recipe switch")

	# Static recipe previews (swim_amp 0) must remain static.
	var r3: Dictionary = Cases.cases()[13].duplicate(true)
	m.apply_recipe(r3)
	await process_frame
	var body3 := m.get_molly_node("Body") as MeshInstance3D
	var bm3 := body3.material_override as ShaderMaterial
	_check(absf(float(bm3.get_shader_parameter("uSwimAmp"))) < 0.0001, "static recipe preview stays static")
	_check(m.get_parent() == root, "visual remains a standalone scene node")

	# The swim sheet tool is part of the repo and referenced by docs.
	_check(FileAccess.file_exists("res://tools/molly_hybrid_swim.gd"), "swim phase review tool exists")
	m.queue_free()
	await process_frame
	print("[test_hybrid_swim] checks=%d fails=%d" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
