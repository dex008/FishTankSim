extends SceneTree

## Stage-6 fin-type motion review: top-down sheets with one fixed body/colour,
## 4 fixed swim phases per sheet.
##   MOLLY_FLEX_PREFIX=<path prefix> (writes _tail.png and _dorsal.png)
## Tail rows: round / veil / butterfly. Dorsal rows: short / sail / veil.

const VisualScript := preload("res://scripts/molly_hybrid_visual.gd")
const Cases := preload("res://tools/molly_cases.gd")


func _initialize() -> void:
	call_deferred("_run")


func _setup_env() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.016, 0.028, 0.036)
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
	key.shadow_enabled = false
	root.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(18.0, 115.0, 0.0)
	fill.light_color = Color(0.82, 0.89, 1.0)
	fill.light_energy = 0.38
	fill.shadow_enabled = false
	root.add_child(fill)


func _sheet(kind: String, base: Dictionary, path: String) -> void:
	var kinds: Array = ["round", "veil", "butterfly"] if kind == "tail" else ["short", "sail", "veil"]
	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 3.15
	cam.near = 0.05
	cam.far = 50.0
	cam.position = Vector3(0.0, 8.0, 0.0)
	root.add_child(cam)
	cam.look_at(Vector3(0.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0))
	cam.current = true
	var xs := [-1.50, -0.50, 0.50, 1.50]
	var zs := [0.90, 0.0, -0.90]
	var phases := [0.0, TAU * 0.25, TAU * 0.5, TAU * 0.75]
	var made: Array = []
	for row in range(3):
		for col in range(4):
			var r: Dictionary = base.duplicate(true)
			if kind == "tail":
				r["fins"]["tail"] = str(kinds[row])
				r["fins"]["dorsal"] = "short"
			else:
				r["fins"]["tail"] = "round"
				r["fins"]["dorsal"] = str(kinds[row])
			r["fins"]["pectoral"] = "normal"
			r["sex"] = "F"
			r["length_cm"] = 5.0
			r["swim_amp"] = 0.0
			var m := VisualScript.new()
			root.add_child(m)
			m.position = Vector3(float(xs[col]), 0.0, float(zs[row]))
			m.apply_recipe(r)
			m.set_process(false)
			m.set_swim_loop(float(phases[col]), 0.86, 0.0)
			made.append(m)
	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var err := img.save_png(path)
	print("[molly_hybrid_fin_flex] ", kind, " saved ", path, " size=", img.get_size(), " err=", err)
	for n in made:
		n.queue_free()
	cam.queue_free()
	await process_frame


func _run() -> void:
	_setup_env()
	var base: Dictionary = Cases.cases()[2].duplicate(true) # balloon F silver
	var prefix := OS.get_environment("MOLLY_FLEX_PREFIX")
	if prefix == "":
		prefix = ProjectSettings.globalize_path("user://molly_hybrid_fin_flex")
	await _sheet("tail", base, prefix + "_tail.png")
	await _sheet("dorsal", base, prefix + "_dorsal.png")
	quit(0)
