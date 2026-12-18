extends SceneTree

## Stage-1 swim review sheet: 3 adult recipes x 6 fixed phases, top-down view so
## the lateral S-wave and the tail/fin secondary motion are visible.
##   godot.exe --path godot --rendering-driver opengl3 --resolution 1920x1200 \
##       --script res://tools/molly_hybrid_swim.gd
## Optional: MOLLY_SWIM_PATH=<png>

const VisualScript := preload("res://scripts/molly_hybrid_visual.gd")
const Cases := preload("res://tools/molly_cases.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var cases: Array = Cases.cases()
	var r0: Dictionary = cases[16].duplicate(true)   # silver, lyre + sail
	var r1: Dictionary = cases[10].duplicate(true)   # dalmatian, balloon veil + sail
	var r2: Dictionary = cases[13].duplicate(true)   # platinum blue-eye, balloon butterfly + sail
	r1["body"]["balloon"] = 1.0
	r1["fins"]["tail"] = "veil"
	r1["fins"]["dorsal"] = "sail"
	r2["body"]["balloon"] = 1.0
	r2["fins"]["tail"] = "butterfly"
	r2["fins"]["dorsal"] = "sail"
	var picks := [r0, r1, r2]
	for r in picks:
		r["length_cm"] = 5.0
		r["swim_amp"] = 0.0

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.016, 0.028, 0.036)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.93, 0.94, 0.96)
	env.ambient_light_energy = 0.55
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	root.add_child(world_env)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-28.0, -70.0, 0.0)
	key.light_color = Color(1.0, 0.95, 0.88)
	key.light_energy = 2.05
	key.shadow_enabled = false
	root.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(18.0, 115.0, 0.0)
	fill.light_color = Color(0.82, 0.89, 1.0)
	fill.light_energy = 0.38
	fill.shadow_enabled = false
	root.add_child(fill)

	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 3.0
	cam.near = 0.05
	cam.far = 50.0
	root.add_child(cam)
	cam.position = Vector3(0.0, 8.0, 0.0)
	cam.look_at(Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0))
	cam.current = true

	var xs := [-1.75, -1.05, -0.35, 0.35, 1.05, 1.75]
	var zs := [0.92, 0.0, -0.92]
	var phases := [0.0, TAU * 0.167, TAU * 0.333, TAU * 0.5, TAU * 0.667, TAU * 0.833]
	var amp := 0.82
	for row in range(3):
		for col in range(6):
			var m := VisualScript.new()
			root.add_child(m)
			m.position = Vector3(float(xs[col]), 0.0, float(zs[row]))
			m.apply_recipe(picks[row])
			m.set_process(false)
			m.set_swim_loop(float(phases[col]), amp, 0.0)

	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	var path := OS.get_environment("MOLLY_SWIM_PATH")
	if path == "":
		path = ProjectSettings.globalize_path("user://molly_hybrid_swim.png")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var img := root.get_texture().get_image()
	var err := img.save_png(path)
	print("[molly_hybrid_swim] saved ", path, " size=", img.get_size(), " error=", err)
	quit(0)
