extends SceneTree

## Stage-2 pectoral review sheet: 3 pectoral kinds (normal / longfin /
## butterfly) x 4 phases of the sculling cycle, top-down view.
##   godot.exe --path godot --rendering-driver opengl3 --resolution 1600x1100 \
##       --script res://tools/molly_hybrid_pectoral.gd
## Optional: MOLLY_PECTORAL_PATH=<png>

const VisualScript := preload("res://scripts/molly_hybrid_visual.gd")
const Cases := preload("res://tools/molly_cases.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var base_recipe: Dictionary = Cases.cases()[9].duplicate(true) # gold
	base_recipe["body"]["balloon"] = 1.0
	var kinds := ["normal", "longfin", "butterfly"]

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.016, 0.028, 0.034)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.93, 0.94, 0.96)
	env.ambient_light_energy = 0.55
	var we := WorldEnvironment.new()
	we.environment = env
	root.add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-28.0, -70.0, 0.0)
	key.light_color = Color(1.0, 0.95, 0.88)
	key.light_energy = 2.05
	root.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(18.0, 115.0, 0.0)
	fill.light_color = Color(0.82, 0.89, 1.0)
	fill.light_energy = 0.38
	root.add_child(fill)

	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.05
	cam.far = 50.0
	root.add_child(cam)
	var variants := OS.get_environment("MOLLY_PECTORAL_VIEW") == "variants"
	if variants:
		# Three types, one resting pose each, 3/4 view for shape comparison.
		cam.size = 2.55
		cam.position = Vector3(-2.45, 0.88, 1.50)
		cam.look_at(Vector3(0.0, 0.0, 0.0), Vector3.UP)
	else:
		cam.size = 3.1
		cam.position = Vector3(0.0, 8.0, 0.0)
		cam.look_at(Vector3.ZERO, Vector3(0.0, 0.0, 1.0))
	cam.current = true

	var xs := [-1.29, -0.43, 0.43, 1.29]
	var zs := [0.95, 0.0, -0.95]
	var phases := [0.0, TAU * 0.25, TAU * 0.5, TAU * 0.75]
	var amp := 0.90
	for row in range(3):
		var ncols := 1 if variants else 4
		for col in range(ncols):
			var r: Dictionary = base_recipe.duplicate(true)
			r["fins"]["pectoral"] = kinds[row]
			r["fins"]["pectoral_scale"] = 1.0
			r["length_cm"] = 5.0
			r["swim_amp"] = 0.0
			var m := VisualScript.new()
			root.add_child(m)
			if variants:
				m.position = Vector3(0.0, 0.90 - float(row) * 0.90, 0.0)
			else:
				m.position = Vector3(float(xs[col]), 0.0, float(zs[row]))
			m.apply_recipe(r)
			m.set_process(false)
			m.set_swim_loop(float(phases[col]), 0.0 if variants else amp, 0.0)

	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	var path := OS.get_environment("MOLLY_PECTORAL_PATH")
	if path == "":
		path = ProjectSettings.globalize_path("user://molly_hybrid_pectoral.png")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var img := root.get_texture().get_image()
	var err := img.save_png(path)
	print("[molly_hybrid_pectoral] saved ", path, " size=", img.get_size(), " error=", err)
	quit(0)
