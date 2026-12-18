extends SceneTree

## B1 visual preview: 16 fixed recipes (4 x 4) with labels.
## Run non-headless (needs the OpenGL renderer):
##   godot.exe --path godot --rendering-driver opengl3 --resolution 1920x1080 \
##       --script res://tools/molly_preview.gd
## Optional: set MOLLY_PREVIEW_PATH to the PNG output path.

const VisualScript := preload("res://scripts/molly_visual.gd")
const Cases := preload("res://tools/molly_cases.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.93, 0.94, 0.93)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 1.0, 1.0)
	env.ambient_light_energy = 0.70
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	root.add_child(world_env)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-28.0, -75.0, 0.0)
	key.light_color = Color(1.0, 0.985, 0.96)
	key.light_energy = 1.25
	key.shadow_enabled = false
	root.add_child(key)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(18.0, 115.0, 0.0)
	fill.light_color = Color(0.76, 0.86, 1.0)
	fill.light_energy = 0.40
	fill.shadow_enabled = false
	root.add_child(fill)

	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 5.40
	cam.position = Vector3(-6.0, 0.0, 0.0)
	cam.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	cam.near = 0.05
	cam.far = 50.0
	cam.current = true
	root.add_child(cam)

	var cases: Array = Cases.cases()
	var cols := 4
	var zs := [-2.45, -0.82, 0.82, 2.45]
	var ys := [2.05, 1.03, 0.01, -1.01, -2.03]
	for i in range(cases.size()):
		var c: Dictionary = cases[i]
		var col: int = i % cols
		var row: int = int(i / cols)
		var m := VisualScript.new()
		root.add_child(m)
		m.position = Vector3(0.0, ys[row], zs[col])
		m.apply_recipe(c)

		var lbl := Label3D.new()
		lbl.text = str(c.get("name", "case"))
		lbl.font_size = 44
		lbl.pixel_size = 0.0026
		lbl.modulate = Color(0.10, 0.12, 0.13)
		lbl.outline_size = 0
		lbl.no_depth_test = true
		lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		root.add_child(lbl)
		lbl.position = Vector3(-0.45, ys[row] - 0.39, zs[col])

	var title := Label3D.new()
	title.text = "TankSim B1 - molly base kit (normal, balloon, stage, fins, eyes, colour)"
	title.font_size = 38
	title.pixel_size = 0.0024
	title.modulate = Color(0.10, 0.12, 0.13)
	title.no_depth_test = true
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(title)
	title.position = Vector3(-0.45, 2.55, 0.0)

	for i in range(8):
		await process_frame
	await RenderingServer.frame_post_draw

	var path := OS.get_environment("MOLLY_PREVIEW_PATH")
	if path == "":
		path = ProjectSettings.globalize_path("user://molly_b1_preview.png")
	else:
		path = OS.get_environment("MOLLY_PREVIEW_PATH")
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var img := root.get_texture().get_image()
	var err := img.save_png(path)
	print("[molly_preview] saved ", path, " size=", img.get_size(), " error=", err)
	quit(0)
