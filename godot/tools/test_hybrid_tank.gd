extends SceneTree

## B1.5 Phase 2 tank integration check (default 40 L tank).
## Run:
##   godot --headless --path godot --script res://tools/test_hybrid_tank.gd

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


func _run() -> void:
	print("[test_hybrid_tank] default 40 L tank all-hybrid roster")
	var old_env := OS.get_environment("TANKSIM_HYBRID")
	OS.set_environment("TANKSIM_HYBRID", "")
	var rec := TSModel.create_tank_record("standard40")
	var world := TSWorld.new()
	root.add_child(world)
	world.build(rec)
	await process_frame
	var total := TSData.fish_count(rec)
	_check(world.fish_list.size() == total, "world fish count matches tank record (%d)" % total)
	var hybrids: Array = []
	var legacy := 0
	for f in world.fish_list:
		if f.hybrid != null:
			hybrids.append(f)
		else:
			legacy += 1
	_check(hybrids.size() == total, "all %d resident fish are hybrid mollies" % total)
	_check(legacy == 0, "legacy mollies are temporarily removed from the tank")

	var stages: Array = []
	var labels: Array = []
	var sizes: Array = []
	var ballots := 0
	for f in hybrids:
		var vis = f.hybrid
		var r: Dictionary = vis.call("get_recipe")
		stages.append(str(r.get("stage", "")))
		labels.append(str(f.variant))
		sizes.append(float(f.length))
		if float(r.get("body", {}).get("balloon", 0.0)) >= 0.5:
			ballots += 1
		_check(vis.get_parent() == world, "hybrid visual is in the tank scene")
		_check(f.mat == null and f.hybrid != null, "hybrid fish uses the hybrid path, not the legacy mat")
		_check(vis.get_molly_node("Body") != null, "hybrid Body node exists")
	for s in ["fry", "juvenile", "subadult", "adult"]:
		_check(stages.has(s), "life stage present: " + s)
	_check(stages.count("fry") == 2 and stages.count("juvenile") == 3, "2 fry + 3 juvenile hybrids in the 13-slot roster")
	_check(stages.count("subadult") == 2 and stages.count("adult") == 6, "2 subadult + 6 adult hybrids in the 13-slot roster")
	_check(sizes.min() <= 0.20, "fry world size is small (%.3f)" % sizes.min())
	_check(sizes.max() >= 0.60, "adult world size is large (%.3f)" % sizes.max())
	_check(ballots >= 8, "mix includes balloon and normal hybrid kits (balloon=%d)" % ballots)
	print("  hybrids: ", labels)
	print("  stages: ", stages)
	print("  world lengths: ", sizes)

	# Let the existing tank update drive the hybrid swim phase once.
	for i in range(4):
		await process_frame
	var body0 = hybrids[0].hybrid.get_molly_node("Body") as MeshInstance3D
	var mat0 = body0.material_override as ShaderMaterial
	var amp = float(mat0.get_shader_parameter("uSwimAmp"))
	var phase_before = float(mat0.get_shader_parameter("uSwimPhase"))
	_check(amp > 0.05, "tank update drives hybrid swim amplitude (%.3f)" % amp)
	for i in range(4):
		await process_frame
	var phase_after = float(mat0.get_shader_parameter("uSwimPhase"))
	_check(absf(phase_after - phase_before) > 0.001, "hybrid swim phase advances with tank movement")

	# Roster modes: default all-hybrid; partial = old 46% mix; 0 = legacy-only.
	OS.set_environment("TANKSIM_HYBRID", "0")
	_check(world._hybrid_plan(13).is_empty(), "TANKSIM_HYBRID=0 yields legacy-only roster")
	OS.set_environment("TANKSIM_HYBRID", "partial")
	var partial: Array = world._hybrid_plan(13)
	_check(partial.size() == 6, "TANKSIM_HYBRID=partial yields the 6-hybrid A/B roster")
	OS.set_environment("TANKSIM_HYBRID", "")
	_check(world._hybrid_plan(13).size() == 13, "default mode yields a full 13-fish hybrid roster")
	OS.set_environment("TANKSIM_HYBRID", old_env)

	print("[test_hybrid_tank] checks=%d fails=%d" % [_checks, _fails])
	world.queue_free()
	await process_frame
	quit(1 if _fails > 0 else 0)
