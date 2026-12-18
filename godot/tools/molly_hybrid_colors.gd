extends SceneTree

## Reference-calibrated colour sheet: six high-value balloon molly colour morphs
## on a neutral dark backdrop, larger than the main contact sheet.
##   MOLLY_COLORS_PATH=<png>
## Run non-headless with the OpenGL renderer.

const VisualScript := preload("res://scripts/molly_hybrid_visual.gd")
const Cases := preload("res://tools/molly_cases.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var cases: Array = Cases.cases()
	var specials: Array = Cases.special_cases()
	var picks := [
		cases[13], cases[9], specials[1],
		cases[10], cases[14], cases[12],
	]
	var names := ["platinum blue-eye", "24K gold", "sunkist", "dalmatian", "calico", "blue electric"]
	for i in range(picks.size()):
		picks[i]["name"] = names[i]

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.014, 0.024, 0.030)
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
	cam.size = 2.72
	cam.near = 0.05
	cam.far = 50.0
	cam.position = Vector3(-6.0, 0.0, 0.0)
	root.add_child(cam)
	cam.look_at(Vector3(0, 0.02, 0), Vector3.UP)
	cam.current = true

	var zs := [-1.22, 0.0, 1.22]
	var ys := [0.58, -0.50]
	for i in range(picks.size()):
		var m := VisualScript.new()
		root.add_child(m)
		m.position = Vector3(0.0, ys[int(i / 3)], zs[i % 3])
		m.apply_recipe(picks[i])
		var lbl := Label3D.new()
		lbl.text = str(picks[i]["name"])
		lbl.font_size = 42
		lbl.pixel_size = 0.0022
		lbl.modulate = Color(0.88, 0.94, 0.96)
		lbl.outline_size = 0
		lbl.no_depth_test = true
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		root.add_child(lbl)
		lbl.position = Vector3(-0.45, ys[int(i / 3)] - 0.39, zs[i % 3])

	var title := Label3D.new()
	title.text = "TankSim B1.5 Hybrid - reference-led balloon molly coloration"
	title.font_size = 36
	title.pixel_size = 0.0021
	title.modulate = Color(0.84, 0.91, 0.94)
	title.no_depth_test = true
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(title)
	title.position = Vector3(-0.45, 1.16, 0.0)

	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw

	var path := OS.get_environment("MOLLY_COLORS_PATH")
	if path == "":
		path = ProjectSettings.globalize_path("user://molly_hybrid_colors.png")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var img := root.get_texture().get_image()
	var err := img.save_png(path)
	print("[molly_hybrid_colors] saved ", path, " size=", img.get_size(), " error=", err)
	quit(0)
