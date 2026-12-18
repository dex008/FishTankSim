extends SceneTree

## Stage-2 hybrid pectoral checks: extracted L/R sheets, per-kit cutout
## materials, recipe pectoral kinds/scale and swim hand-off.
## Run: godot --headless --path godot --script res://tools/test_hybrid_pectoral.gd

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
	print("[test_hybrid_pectoral] Stage 2 modular pectoral fins")
	var Cases = load("res://tools/molly_cases.gd")
	var r: Dictionary = Cases.cases()[14].duplicate(true) # calico
	r["body"]["balloon"] = 0.0
	r["fins"]["pectoral"] = "longfin"
	r["fins"]["pectoral_scale"] = 0.9
	r["swim_amp"] = 0.0
	var m = MollyHybridVisual.new()
	root.add_child(m)
	m.apply_recipe(r)
	await process_frame

	var body := m.get_molly_node("Body") as MeshInstance3D
	var body_mat := body.material_override as ShaderMaterial
	_check(str((body_mat.get_shader_parameter("uDetailTex") as Texture2D).resource_path).ends_with("molly_hybrid_detail_normal.png"), "body uses the inpainted normal detail atlas")
	var src_mesh := body.mesh as ArrayMesh
	var src_tris: int = (src_mesh.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	var pec_nodes: Array = []
	for nm in ["FinPectoralL", "FinPectoralR"]:
		var mi := m.get_molly_node(nm) as MeshInstance3D
		_check(mi != null, nm + " exists")
		if mi == null:
			continue
		pec_nodes.append(mi)
		_check(mi.visible, nm + " visible in normal kit")
		var pm := mi.material_override as ShaderMaterial
		_check(pm != null and float(pm.get_shader_parameter("uFinRole")) == 5.0, nm + " uses pectoral role 5")
		_check(float(pm.get_shader_parameter("uMeshMode")) == 1.0, nm + " uses fin shader mode")
		_check(str((pm.get_shader_parameter("uDetailTex") as Texture2D).resource_path).ends_with("molly_hybrid_pectoral_normal.png"), nm + " uses the original pectoral cutout (not the inpainted atlas)")
		_check(absf(float(pm.get_shader_parameter("uPectoralKind")) - 1.0) < 0.001, nm + " receives longfin kind")
		_check(absf(float(pm.get_shader_parameter("uPectoralScale")) - 0.9) < 0.001, nm + " receives pectoral_scale 0.9")
		var am := mi.mesh as ArrayMesh
		_check(am != null and am.get_surface_count() == 1, nm + " has one extracted surface")
		var tris: int = (am.surface_get_arrays(0)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
		_check(tris > 100 and tris < src_tris, nm + " is a subset of the body mesh (%d tris)" % tris)
		var aabb := am.get_aabb()
		if nm == "FinPectoralL":
			_check(aabb.end.x < 0.0 or aabb.position.x < 0.0, "left pectoral lies on the -X flank")
		else:
			_check(aabb.end.x > 0.0, "right pectoral lies on the +X flank")
	_check(pec_nodes.size() == 2 and pec_nodes[0].material_override == pec_nodes[1].material_override, "left/right pectorals share the role material")
	if pec_nodes.size() == 2:
		var pm0 := pec_nodes[0].material_override as ShaderMaterial
		var anchor: Vector3 = pm0.get_shader_parameter("uFinRoot")
		_check(anchor.z > 0.18 and anchor.y < 0.0, "normal pectoral root anchor sits at the flank (y=%.3f z=%.3f)" % [anchor.y, anchor.z])
		# set_swim_loop reaches the pectoral material too
		m.set_swim_loop(2.1, 0.7, 0.2)
		_check(absf(float(pm0.get_shader_parameter("uSwimPhase")) - 2.1) < 0.001, "pectoral receives swim phase")
		_check(absf(float(pm0.get_shader_parameter("uSwimAmp")) - 0.7) < 0.001, "pectoral receives swim amplitude")
		_check(absf(float(pm0.get_shader_parameter("uStress")) - 0.2) < 0.001, "pectoral receives stress")

	# Shape kind and balloon kit switching.
	r["fins"]["pectoral"] = "butterfly"
	r["fins"]["pectoral_scale"] = 1.2
	r["body"]["balloon"] = 1.0
	m.apply_recipe(r)
	await process_frame
	var bl := m.get_molly_node("FinPectoralL") as MeshInstance3D
	_check(bl != null and m.get_active_kit_name() == "balloon", "balloon pectoral node is active after kit switch")
	if bl != null:
		var pm := bl.material_override as ShaderMaterial
		_check(absf(float(pm.get_shader_parameter("uPectoralKind")) - 2.0) < 0.001, "butterfly kind reaches balloon pectoral")
		_check(absf(float(pm.get_shader_parameter("uPectoralScale")) - 1.2) < 0.001, "pectoral_scale reaches balloon pectoral")
		_check(str((pm.get_shader_parameter("uDetailTex") as Texture2D).resource_path).ends_with("molly_hybrid_pectoral_balloon.png"), "balloon pectoral uses balloon cutout")
		var a: Vector3 = pm.get_shader_parameter("uFinRoot")
		_check(a.z > 0.18 and a.y < 0.0, "balloon pectoral root anchor refreshed (y=%.3f z=%.3f)" % [a.y, a.z])
	var bb := m.get_molly_node("Body") as MeshInstance3D
	var bbm := bb.material_override as ShaderMaterial
	_check(str((bbm.get_shader_parameter("uDetailTex") as Texture2D).resource_path).ends_with("molly_hybrid_detail_balloon.png"), "balloon body uses inpainted balloon atlas")

	# Pectoral kind fallback.
	r["fins"]["pectoral"] = "not-a-fin"
	m.apply_recipe(r)
	await process_frame
	var pm3 := (m.get_molly_node("FinPectoralR") as MeshInstance3D).material_override as ShaderMaterial
	_check(absf(float(pm3.get_shader_parameter("uPectoralKind"))) < 0.001, "unknown pectoral kind falls back to normal")

	# Mesh extraction is cached/shared across fish.
	r["body"]["balloon"] = 0.0
	r["fins"]["pectoral"] = "normal"
	m.apply_recipe(r)
	await process_frame
	var m2 = MollyHybridVisual.new()
	root.add_child(m2)
	m2.apply_recipe(Cases.cases()[13])
	await process_frame
	_check((m2.get_molly_node("FinPectoralL") as MeshInstance3D).mesh == (m.get_molly_node("FinPectoralL") as MeshInstance3D).mesh, "pectoral mesh cache is shared across visual instances")

	# Cutout and detail assets exist.
	for f in ["molly_hybrid_detail_normal.png", "molly_hybrid_detail_balloon.png", "molly_hybrid_pectoral_normal.png", "molly_hybrid_pectoral_balloon.png"]:
		_check(FileAccess.file_exists("res://assets/molly/" + f), "asset exists: " + f)
	_check(FileAccess.file_exists("res://tools/molly_hybrid_swim.gd"), "swim/pectoral review tooling exists")

	m.queue_free()
	m2.queue_free()
	await process_frame
	print("[test_hybrid_pectoral] checks=%d fails=%d" % [_checks, _fails])
	quit(1 if _fails > 0 else 0)
