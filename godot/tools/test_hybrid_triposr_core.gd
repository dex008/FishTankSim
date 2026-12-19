extends SceneTree

## Stage-10 TripoSR safety core: a hidden, opaque watertight mesh inside each
## kit. It must never replace the visible photo body or break material wiring.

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
	print("[test_hybrid_triposr_core] hidden closed-body safety core")
	var Cases = load("res://tools/molly_cases.gd")
	var m := MollyHybridVisual.new()
	root.add_child(m)
	var r: Dictionary = Cases.cases()[2].duplicate(true) # balloon silver F
	r["sex"] = "F"
	r["swim_amp"] = 0.0
	m.apply_recipe(r)
	await process_frame

	var all_cores := m.find_children("*_Core", "MeshInstance3D", true, false)
	_check(all_cores.size() == 2, "one hidden core node per kit (got %d)" % all_cores.size())
	var core := m.get_molly_node("Core") as MeshInstance3D
	_check(core != null, "active kit exposes Core in get_molly_node")
	_check(core != null and core.visible, "active kit core visible (internal)")
	_check(core != null and core.name == "Balloon_Core", "balloon recipe selects Balloon_Core")
	var normal_core := m.find_child("Normal_Core", true, false) as MeshInstance3D
	_check(normal_core != null and not normal_core.visible, "inactive Normal_Core hidden")
	if core == null:
		print("[test_hybrid_triposr_core] checks=%d fails=%d" % [_checks, _fails])
		quit(1)
		return

	var arr := core.mesh.surface_get_arrays(0)
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	_check(idx.size() / 3 == 2500, "core mesh is 2,500 triangles (got %d)" % (idx.size() / 3))
	_check(arr[Mesh.ARRAY_VERTEX].size() == 1252, "core mesh uses 1,252 shared vertices")
	var sm := core.material_override as ShaderMaterial
	_check(sm != null, "core uses ShaderMaterial override")
	if sm != null:
		_check(is_equal_approx(float(sm.get_shader_parameter("uMeshMode")), 2.0), "core material mode = 2.0")
		_check(float(sm.get_shader_parameter("uFinRole")) == 0.0, "core material is not a fin role")
		_check(core.transform.basis.is_equal_approx(Basis.IDENTITY), "core axis correction reset (no +90° X rotation)")
	_check(core.global_transform.basis.is_equal_approx(Basis.IDENTITY), "core global basis aligned with body")

	var body := m.get_molly_node("Body") as MeshInstance3D
	var ba := body.mesh.get_aabb()
	var ca := core.mesh.get_aabb()
	_check(ba.encloses(ca), "balloon core AABB fits inside balloon body AABB")

	# The safety core receives the same recipe pigment and swim loop as the body.
	var body_mat := body.material_override as ShaderMaterial
	if sm != null and body_mat != null:
		_check(is_equal_approx(float(sm.get_shader_parameter("uSilver")), float(body_mat.get_shader_parameter("uSilver"))),
			"core receives same silver recipe value")
		_check(is_equal_approx(float(sm.get_shader_parameter("uMelaninCover")), float(body_mat.get_shader_parameter("uMelaninCover"))),
			"core receives same melanin cover")
		m.set_swim_loop(0.75, 0.83, 0.22)
		_check(absf(float(sm.get_shader_parameter("uSwimAmp")) - 0.83) < 0.0001, "core follows swim amplitude")
		_check(absf(float(sm.get_shader_parameter("uSwimPhase")) - 0.75) < 0.0001, "core follows swim phase")

	# Switch to the normal kit: visible core swaps, old one hides, bounds fit.
	var rn: Dictionary = Cases.cases()[0].duplicate(true) # normal silver F
	rn["sex"] = "F"
	rn["swim_amp"] = 0.0
	m.apply_recipe(rn)
	await process_frame
	var ncore := m.get_molly_node("Core") as MeshInstance3D
	_check(ncore != null and ncore.name == "Normal_Core" and ncore.visible, "normal recipe selects visible Normal_Core")
	_check(not core.visible, "previous Balloon_Core hidden after kit switch")
	var nbody := m.get_molly_node("Body") as MeshInstance3D
	_check(nbody.mesh.get_aabb().encloses(ncore.mesh.get_aabb()), "normal core AABB fits inside normal body AABB")
	_check(is_equal_approx(float((ncore.material_override as ShaderMaterial).get_shader_parameter("uMeshMode")), 2.0),
		"normal core material mode = 2.0")

	print("[test_hybrid_triposr_core] checks=%d fails=%d" % [_checks, _fails])
	quit(0 if _fails == 0 else 1)
