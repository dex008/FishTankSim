extends SceneTree

## B1 visual preview: 20 main recipes (4 x 5) or 12 special recipes (6 x 2).
## Run non-headless (needs the OpenGL renderer):
##   godot.exe --path godot --rendering-driver opengl3 --resolution 1920x1080 \
##       --script res://tools/molly_preview.gd
## Optional env:
##   MOLLY_PREVIEW_SET=main|specials   (default main; 20 main recipes, 12 special)
##   MOLLY_PREVIEW_PATH=<png path>     (default user://molly_b1_preview.png)

const VisualScript := preload("res://scripts/molly_visual.gd")
const Cases := preload("res://tools/molly_cases.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var set_name := OS.get_environment("MOLLY_PREVIEW_SET")
	var cases: Array
	var cols: int
	var zs: Array
	var ys: Array
	var ortho_size: float
	var title_text: String
	var title_y: float
	if set_name == "specials":
		cases = Cases.special_cases()
		cols = 6
		zs = [-3.6, -2.16, -0.72, 0.72, 2.16, 3.6]
		ys = [0.95, -0.95]
		ortho_size = 5.00
		title_text = "TankSim B1 - special recipes (fins, colour, head hue, sneaky, mosaic, cm scaling)"
		title_y = 2.15
	else:
		cases = Cases.cases()
		cols = 4
		zs = [-2.45, -0.82, 0.82, 2.45]
		ys = [2.05, 1.03, 0.01, -1.01, -2.03]
		ortho_size = 5.40
		title_text = "TankSim B1 - molly base kit (normal, balloon, stage, fins, eyes, colour)"
		title_y = 2.55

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
	cam.size = ortho_size
	cam.position = Vector3(-6.0, 0.0, 0.0)
	cam.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	cam.near = 0.05
	cam.far = 50.0
	cam.current = true
	root.add_child(cam)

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
	title.text = title_text
	title.font_size = 38
	title.pixel_size = 0.0024
	title.modulate = Color(0.10, 0.12, 0.13)
	title.no_depth_test = true
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(title)
	title.position = Vector3(-0.45, title_y, 0.0)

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
