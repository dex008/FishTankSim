extends SceneTree

## Hybrid B1.5 hero sheet: 4 recipes shown larger on a dark backdrop for scale /
## modularity review. Run with the OpenGL renderer (non-headless).
##   MOLLY_HERO_PATH=<png>
##   MOLLY_HERO_VIEW=side|threequarter

const VisualScript := preload("res://scripts/molly_hybrid_visual.gd")
const Cases := preload("res://tools/molly_cases.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var view := OS.get_environment("MOLLY_HERO_VIEW")
	if view == "":
		view = "side"
	var cases: Array = Cases.cases()
	var specials: Array = Cases.special_cases()
	var picks := [cases[0], cases[2], cases[10], specials[4]]
	# clearer labels on the hero sheet
	picks[0]["name"] = "normal F — silver"
	picks[1]["name"] = "balloon F — silver"
	picks[2]["name"] = "dalmatian"
	picks[3]["name"] = "golden panda"

	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.014, 0.050, 0.064)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.82, 0.90, 0.97)
	env.ambient_light_energy = 0.60
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	root.add_child(world_env)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-28.0, -70.0, 0.0)
	key.light_color = Color(1.0, 0.98, 0.95)
	key.light_energy = 1.65
	key.shadow_enabled = false
	root.add_child(key)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(18.0, 115.0, 0.0)
	fill.light_color = Color(0.76, 0.86, 1.0)
	fill.light_energy = 0.52
	fill.shadow_enabled = false
	root.add_child(fill)

	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.near = 0.05
	cam.far = 50.0
	if view == "threequarter":
		cam.size = 2.72
		cam.position = Vector3(-2.45, 0.88, 1.50)
	else:
		cam.size = 2.32
		cam.position = Vector3(-6.0, 0.0, 0.0)
	root.add_child(cam)
	cam.look_at(Vector3(0, -0.03 if view == "threequarter" else 0.02, 0), Vector3.UP)
	cam.current = true

	var ys := [0.54, -0.53]
	var zs := [-0.92, 0.92]
	for i in range(4):
		var m := VisualScript.new()
		root.add_child(m)
		m.position = Vector3(0.0, ys[int(i / 2)], zs[i % 2])
		m.apply_recipe(picks[i])

		var lbl := Label3D.new()
		lbl.text = str(picks[i]["name"])
		lbl.font_size = 40
		lbl.pixel_size = 0.0022
		lbl.modulate = Color(0.88, 0.94, 0.96)
		lbl.outline_size = 0
		lbl.no_depth_test = true
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		root.add_child(lbl)
		lbl.position = Vector3(-0.45, ys[int(i / 2)] - 0.39, zs[i % 2])

	var title := Label3D.new()
	title.text = "TankSim B1.5 Hybrid — photo detail + modular fins + recipe pigment"
	title.font_size = 34
	title.pixel_size = 0.0020
	title.modulate = Color(0.82, 0.90, 0.93)
	title.no_depth_test = true
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(title)
	title.position = Vector3(-0.45, 1.12 if view == "threequarter" else 0.98, 0.0)

	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw

	var path := OS.get_environment("MOLLY_HERO_PATH")
	if path == "":
		path = ProjectSettings.globalize_path("user://molly_hybrid_hero.png")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var img := root.get_texture().get_image()
	var err := img.save_png(path)
	print("[molly_hybrid_hero] view=", view, " saved ", path, " size=", img.get_size(), " error=", err)
	quit(0)
