extends Node3D

## B1.5 hybrid performance benchmark: 30 molly recipes on screen with swim animation.
## Desktop:
##   godot --path godot --rendering-driver opengl3 --resolution 1600x900 \
##       res://tools/molly_bench.tscn
## Prints one line:
##   [molly_hybrid_bench] result fish=30 ... avg_fps=... worst_frame_ms=...
## and quits.

const VisualScript := preload("res://scripts/molly_hybrid_visual.gd")
const Cases := preload("res://tools/molly_cases.gd")

const WARMUP_SECONDS := 1.5
const MEASURE_SECONDS := 5.0

var _warmup := 0.0
var _measure := 0.0
var _frames := 0
var _worst_delta := 0.0
var _done := false
var _fish: Array = []


func _ready() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	_setup_scene()
	_spawn()


func _setup_scene() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.93, 0.94, 0.93)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(1.0, 1.0, 1.0)
	env.ambient_light_energy = 0.70
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-28.0, -75.0, 0.0)
	key.light_energy = 1.25
	key.shadow_enabled = false
	add_child(key)

	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(18.0, 115.0, 0.0)
	fill.light_color = Color(0.76, 0.86, 1.0)
	fill.light_energy = 0.40
	fill.shadow_enabled = false
	add_child(fill)

	var cam := Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 5.60
	cam.position = Vector3(-6.0, 0.0, 0.0)
	cam.rotation_degrees = Vector3(0.0, -90.0, 0.0)
	cam.near = 0.05
	cam.far = 50.0
	cam.current = true
	add_child(cam)


func _spawn() -> void:
	var all_cases: Array = []
	all_cases.append_array(Cases.cases())
	all_cases.append_array(Cases.special_cases())
	var cols := 6
	var zs := [-3.45, -2.07, -0.69, 0.69, 2.07, 3.45]
	var ys := [1.70, 0.85, 0.0, -0.85, -1.70]
	for i in range(30):
		var case_dict: Dictionary = all_cases[i % all_cases.size()].duplicate(true)
		case_dict["swim_amp"] = 0.35
		var m := VisualScript.new()
		add_child(m)
		m.position = Vector3(0.0, ys[int(i / cols)], zs[i % cols])
		m.apply_recipe(case_dict)
		_fish.append(m)
	print("[molly_hybrid_bench] start fish=%d warmup=%.1fs measure=%.1fs" % [_fish.size(), WARMUP_SECONDS, MEASURE_SECONDS])


func _process(delta: float) -> void:
	if _done:
		return
	if _warmup < WARMUP_SECONDS:
		_warmup += delta
		return
	if _measure < MEASURE_SECONDS:
		_measure += delta
		_frames += 1
		_worst_delta = maxf(_worst_delta, delta)
		return
	var avg_fps := float(_frames) / maxf(_measure, 0.001)
	var worst_fps := 1.0 / maxf(_worst_delta, 0.001)
	print("[molly_hybrid_bench] result fish=%d frames=%d time=%.3f avg_fps=%.2f worst_frame_ms=%.2f worst_fps=%.1f viewport=%s" % [
		_fish.size(), _frames, _measure, avg_fps, _worst_delta * 1000.0, worst_fps, str(get_viewport().get_visible_rect().size)
	])
	_done = true
	get_tree().quit()

