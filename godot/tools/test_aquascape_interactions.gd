extends SceneTree

## Stage-26 interaction tests: fish cannot enter rock ellipsoids; fish passing
## through a plant clump bends that clump away from the fish.

var checks := 0
var fails := 0

func _check(ok: bool, msg: String) -> void:
	checks += 1
	if ok:
		print("  PASS ", msg)
	else:
		fails += 1
		print("  FAIL ", msg)

func _q_at(p: Vector3, col: Dictionary, margin: float) -> float:
	var d: Vector3 = p - (col["center"] as Vector3)
	var ex: float = float(col["rx"]) + margin
	var ey: float = float(col["ry"]) + margin
	var ez: float = float(col["rz"]) + margin
	return sqrt((d.x * d.x) / (ex * ex) + (d.y * d.y) / (ey * ey) + (d.z * d.z) / (ez * ez))

func _run() -> void:
	print("[test_aquascape_interactions] rock collisions + fish-triggered sway")
	var Cases = load("res://tools/molly_cases.gd")
	var rec := TSModel.create_tank_record("iwagumi60")
	var world := TSWorld.new()
	root.add_child(world)
	world.build(rec)
	world.set_process(false)
	await process_frame
	_check(world.rock_colliders.size() == 6, "Iwagumi builds 6 rock colliders")
	_check(world.plant_sway.size() >= 20, "Iwagumi has swaying plant clumps")
	_check(world.fish_list.size() == 4, "Iwagumi new-tank roster has 2 pairs = 4 fish")

	# Put one fish exactly at the main stone's centre: hard correction must pop
	# it outside, never leave it inside.
	var col: Dictionary = world.rock_colliders[0]
	var f0: TSWorld.Fish = world.fish_list[0]
	f0.node.position = col["center"]
	world._update_fish(1.0 / 60.0, 0.0)
	var q0 := _q_at(f0.node.position, col, 0.07)
	_check(q0 >= 0.995, "exact-centre fish is projected out of the main stone (q=%.3f)" % q0)

	# Deterministic 900-frame steering run: every fish stays outside every rock.
	var worst := 99.0
	for i in range(900):
		world._update_fish(1.0 / 60.0, float(i) / 60.0)
		for f in world.fish_list:
			for c in world.rock_colliders:
				worst = minf(worst, _q_at(f.node.position, c, 0.06))
	_check(worst >= 0.99, "900 frames: no fish ends inside any stone (worst q=%.3f)" % worst)

	# Plant reaction: move a fish into a tall clump at 15% of its reaction
	# radius and check the vertex-shader gust spring (not a rigid holder tilt).
	var target: Dictionary = {}
	for item in world.plant_sway:
		if float(item.get("react_gain", 0.0)) > 0.3:
			target = item
			break
	_check(not target.is_empty(), "a reactive tall plant clump exists")
	if not target.is_empty():
		var holder: Node3D = target["node"]
		var wp: Vector3 = target["world_pos"]
		var rr: float = float(target["react_radius"])
		var rh: float = float(target["react_height"])
		var pm := target["mat"] as ShaderMaterial
		var yaw: float = float(target["yaw"])
		f0.node.position = wp + Vector3(rr * 0.15, rh * 0.20, 0.0)
		for i in range(45):
			world._update_plants_anim(0.0, 1.0 / 60.0)
		var gust_on: Vector2 = pm.get_shader_parameter("uGust")
		var wdir: Vector3 = Basis(Vector3.UP, yaw) * Vector3(gust_on.x, 0.0, gust_on.y)
		_check(gust_on.length() > 0.08, "fish inside a clump bends it away via shader gust (|gust|=%.3f)" % gust_on.length())
		_check(wdir.x > 0.02, "clump bends away from fish on +X side (world dx=%.3f)" % wdir.x)
		_check(absf(holder.rotation.x) < 0.001 and absf(holder.rotation.z) < 0.001, "holder stays unrotated; bend is per-vertex not rigid clump tilt")
		f0.node.position = Vector3(99.0, 99.0, 99.0)
		var rebounded := false
		for i in range(180):
			world._update_plants_anim(0.0, 1.0 / 60.0)
			var gg: Vector2 = pm.get_shader_parameter("uGust")
			var wd: Vector3 = Basis(Vector3.UP, yaw) * Vector3(gg.x, 0.0, gg.y)
			if wd.x < -0.01:
				rebounded = true
		var gust_rest: Vector2 = pm.get_shader_parameter("uGust")
		_check(rebounded, "spring overshoots/rebounds slightly when fish leaves")
		_check(gust_rest.length() < 0.02, "spring settles back near rest after fish leaves (|gust|=%.4f)" % gust_rest.length())

	world.queue_free()
	await process_frame
	print("[test_aquascape_interactions] checks=%d fails=%d" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _initialize() -> void:
	_run.call_deferred()
