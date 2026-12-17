extends Node3D

# TankSim - Godot 4.8 prototype
# One 40 L-style tank with the 11 generated molly models (5-7 cm), baked fin
# weights in COLOR_0, the molly schooling/solo-roam steering and the same
# fin/tail vertex shader used by the web app.

const TANK_SIZE := Vector3(4.5, 3.0, 3.0)
const FISH_IDS := [
	"calico_round", "dalmatian_veil", "sakura_veil", "lemonhead_round",
	"dalmatian_lyre", "sakura_round", "lemonhead_veil", "dalmatian_round",
	"lemonhead_lyre", "sakura_lyre", "dalmatian_classic"
]
const FISH_SHADER := preload("res://shaders/molly_fish.gdshader")
const SAND_TOP := -1.5 + 0.34
const BANK_LIMIT := 0.32

class Fish:
	var node: Node3D
	var mat: ShaderMaterial
	var variant: String
	var length: float
	var heading: Vector3
	var speed: float
	var cruise: float
	var turn_rate: float
	var phase: float
	var swim_phase: float
	var throttle: float
	var bank: float
	var solo: bool
	var solo_t: float

var fish_list: Array = []
var camera: Camera3D
var yaw := 0.50
var pitch := 0.30
var dist := 8.0
var fit_dist := 8.0
var min_dist := 2.2
var max_dist := 13.0
var dragging := false
var elapsed := 0.0
var frame_count := 0
var rng := RandomNumberGenerator.new()
var label_fps: Label
var capture_path := ""
var capture_after := 3.0
var smoke_mode := false
var capturing := false
var printed_info := false
var rock_mat: StandardMaterial3D
var plants_added := 0
var touches := {}

func _ready() -> void:
	rng.seed = 20261217
	capture_path = OS.get_environment("GODOT_CAPTURE")
	if OS.get_environment("GODOT_SMOKE") == "1":
		smoke_mode = true
	if OS.get_environment("GODOT_CAPTURE_AFTER") != "":
		capture_after = float(OS.get_environment("GODOT_CAPTURE_AFTER"))
	_setup_environment()
	_setup_tank()
	_spawn_fish()
	_setup_camera()
	_setup_ui()

# ---------------------------------------------------------------- environment

func _setup_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.018, 0.070, 0.098)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.72, 0.86)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	we.environment = env
	add_child(we)

	var dl := DirectionalLight3D.new()
	dl.light_color = Color(0.90, 0.98, 1.0)
	dl.light_energy = 0.85
	dl.rotation_degrees = Vector3(-56, -28, 0)
	dl.shadow_enabled = true
	add_child(dl)

	var top_light := OmniLight3D.new()
	top_light.position = Vector3(0, 1.55, 0.2)
	top_light.light_color = Color(0.82, 0.94, 1.0)
	top_light.light_energy = 2.0
	top_light.omni_range = 7.0
	top_light.omni_attenuation = 1.2
	add_child(top_light)

	var fill := OmniLight3D.new()
	fill.position = Vector3(-1.6, 0.6, 2.2)
	fill.light_color = Color(0.55, 0.75, 1.0)
	fill.light_energy = 0.5
	fill.omni_range = 6.0
	add_child(fill)

func _std_mat(color: Color, rough := 0.8, metallic := 0.0, unshaded := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metallic
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func _add_box(parent: Node3D, size: Vector3, pos: Vector3, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi

# ---------------------------------------------------------------------- tank

func _setup_tank() -> void:
	var w := TANK_SIZE.x
	var h := TANK_SIZE.y
	var d := TANK_SIZE.z

	# Glass box.
	var glass := MeshInstance3D.new()
	var gbox := BoxMesh.new()
	gbox.size = TANK_SIZE
	glass.mesh = gbox
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.65, 0.88, 1.0, 0.05)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	gm.cull_mode = BaseMaterial3D.CULL_DISABLED
	gm.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	glass.material_override = gm
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glass)

	# Silicone edges / dark frame.
	var edge := _std_mat(Color(0.07, 0.16, 0.20), 0.5)
	var t := 0.035
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_box(self, Vector3(t, h, t), Vector3(sx * w / 2.0, 0, sz * d / 2.0), edge)
	for sy in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			_add_box(self, Vector3(w, t, t), Vector3(0, sy * h / 2.0, sz * d / 2.0), edge)
		for sx in [-1.0, 1.0]:
			_add_box(self, Vector3(t, t, d), Vector3(sx * w / 2.0, sy * h / 2.0, 0), edge)

	var black := _std_mat(Color(0.035, 0.045, 0.05), 0.55)
	_add_box(self, Vector3(w + 0.20, 0.12, d + 0.20), Vector3(0, h / 2.0 + 0.06, 0), black).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Top light hood + glowing LED strip.
	_add_box(self, Vector3(w * 0.82, 0.10, 0.34), Vector3(0, h / 2.0 + 0.28, 0), black).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var led := StandardMaterial3D.new()
	led.albedo_color = Color(0.92, 0.98, 1.0)
	led.emission_enabled = true
	led.emission = Color(0.85, 0.96, 1.0)
	led.emission_energy_multiplier = 2.5
	_add_box(self, Vector3(w * 0.70, 0.025, 0.18), Vector3(0, h / 2.0 + 0.215, 0), led)

	# Sand / substrate.
	var sand_mat := StandardMaterial3D.new()
	sand_mat.albedo_color = Color(0.50, 0.43, 0.30)
	sand_mat.roughness = 1.0
	_add_box(self, Vector3(w - 0.14, 0.34, d - 0.14), Vector3(0, -h / 2.0 + 0.17, 0), sand_mat)

	# Rocks.
	rock_mat = _std_mat(Color(0.21, 0.24, 0.27), 0.94)
	_add_rock(Vector3(0.15, SAND_TOP + 0.13, 0.10), Vector3(0.52, 0.38, 0.44), -12.0)
	_add_rock(Vector3(-0.85, SAND_TOP + 0.08, 0.55), Vector3(0.30, 0.24, 0.28), 18.0)
	_add_rock(Vector3(1.10, SAND_TOP + 0.10, 0.45), Vector3(0.40, 0.30, 0.36), 35.0)

	# Vallisneria-like ribbon plant clusters.
	_add_plant_cluster(Vector3(-1.35, SAND_TOP, 0.25), 1.45, 8, 0.08, 0.38, 0.13)
	_add_plant_cluster(Vector3(1.25, SAND_TOP, 0.15), 1.25, 7, 0.07, 0.33, 0.11)
	_add_plant_cluster(Vector3(-0.25, SAND_TOP, -0.40), 0.95, 6, 0.06, 0.28, 0.10)
	_add_plant_cluster(Vector3(0.65, SAND_TOP, -0.45), 0.80, 5, 0.08, 0.34, 0.12)
	# Moss balls / broad low leaves near the rocks.
	var moss_mat := _std_mat(Color(0.07, 0.22, 0.10), 0.95)
	for p in [Vector3(-0.35, SAND_TOP + 0.06, 0.35), Vector3(0.85, SAND_TOP + 0.05, -0.20), Vector3(0.35, SAND_TOP + 0.05, 0.65)]:
		_add_rock(p, Vector3(0.16, 0.12, 0.16), 0.0, moss_mat)

	# Small bubble stream.
	var p := CPUParticles3D.new()
	p.amount = 26
	# Keep the whole bubble path inside the water column: with the emitter near
	# the substrate and lifetime 4.5 s, max rise is 0.40*4.5 + 0.5*0.04*4.5^2
	# = 2.21 units, ending at y <= 1.32 (tank top is y = 1.5).
	p.lifetime = 4.5
	p.preprocess = 4.0
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(0.04, 0.10, 0.04)
	p.position = Vector3(-w / 2.0 + 0.32, SAND_TOP + 0.15, 0.35)
	p.direction = Vector3(0, 1, 0)
	p.spread = 4.0
	p.gravity = Vector3(0, 0.04, 0)
	p.initial_velocity_min = 0.28
	p.initial_velocity_max = 0.40
	p.scale_amount_min = 0.4
	p.scale_amount_max = 1.0
	var bmesh := SphereMesh.new()
	bmesh.radius = 0.03
	bmesh.height = 0.06
	bmesh.radial_segments = 6
	bmesh.rings = 3
	var bmat2 := StandardMaterial3D.new()
	bmat2.albedo_color = Color(0.72, 0.90, 1.0, 0.55)
	bmat2.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bmat2.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bmesh.material = bmat2
	p.mesh = bmesh
	add_child(p)

func _add_rock(pos: Vector3, sc: Vector3, rot_deg: float, mat: Material = null) -> void:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 1.0
	sm.height = 2.0
	sm.radial_segments = 16
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = mat if mat != null else rock_mat
	mi.position = pos
	mi.scale = sc
	mi.rotation_degrees = Vector3(rot_deg * 0.2, rot_deg, rot_deg * 0.15)
	add_child(mi)

func _make_blade_mesh(height: float, width: float, bend: float, seed_i: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 7
	var prev_l := Vector3.ZERO
	var prev_r := Vector3.ZERO
	var ph := float(seed_i) * 0.7
	for i in range(segs + 1):
		var tt := float(i) / float(segs)
		var center := Vector3(
			sin(tt * PI * 0.35 + ph) * bend * 0.35,
			height * tt,
			sin(tt * PI * 0.6) * bend
		)
		var w := width * (1.0 - 0.86 * tt) * (0.7 + 0.3 * sin(tt * PI))
		var left := center + Vector3(-w * 0.5, 0, 0)
		var right := center + Vector3(w * 0.5, 0, 0)
		if i > 0:
			var n := Vector3(0, 0.2, 1).normalized()
			var prev_v := float(i - 1) / float(segs)
			st.set_normal(n); st.set_uv(Vector2(0, prev_v)); st.add_vertex(prev_l)
			st.set_normal(n); st.set_uv(Vector2(1, prev_v)); st.add_vertex(prev_r)
			st.set_normal(n); st.set_uv(Vector2(0, tt)); st.add_vertex(left)
			st.set_normal(n); st.set_uv(Vector2(1, prev_v)); st.add_vertex(prev_r)
			st.set_normal(n); st.set_uv(Vector2(1, tt)); st.add_vertex(right)
			st.set_normal(n); st.set_uv(Vector2(0, tt)); st.add_vertex(left)
		prev_l = left
		prev_r = right
	return st.commit()

func _add_plant_cluster(base: Vector3, height: float, blades: int, cr: float, cg: float, cb: float) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(cr, cg, cb)
	mat.roughness = 0.8
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in range(blades):
		var h := height * rng.randf_range(0.65, 1.0)
		var mesh := _make_blade_mesh(h, 0.14, rng.randf_range(0.10, 0.30), i + plants_added * 7)
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = mat
		mi.position = base + Vector3(rng.randf_range(-0.10, 0.10), 0, rng.randf_range(-0.10, 0.10))
		mi.rotation.y = rng.randf_range(-PI, PI)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
	plants_added += 1

# ---------------------------------------------------------------------- fish

func _spawn_fish() -> void:
	var placed: Array[Vector3] = []
	var bx := TANK_SIZE.x / 2.0 - 0.58
	var bz := TANK_SIZE.z / 2.0 - 0.50
	var ymin := SAND_TOP + 0.28
	var ymax := TANK_SIZE.y / 2.0 - 0.42
	var loaded := 0
	for i in range(FISH_IDS.size()):
		var id: String = FISH_IDS[i]
		var packed: PackedScene = load("res://assets/fish/%s.glb" % id)
		if packed == null:
			push_warning("[godot] missing fish model: " + id)
			continue
		var model := packed.instantiate() as Node3D
		if model == null:
			push_warning("[godot] failed to instantiate: " + id)
			continue
		var mat := ShaderMaterial.new()
		mat.shader = FISH_SHADER
		var tex := load("res://assets/textures/%s.png" % id) as Texture2D
		mat.set_shader_parameter("albedo_tex", tex)
		mat.set_shader_parameter("uLen", 1.0)
		mat.set_shader_parameter("uSwimAmp", 0.5)
		mat.set_shader_parameter("uSwimPhase", 0.0)
		var mesh_count := 0
		for mi in model.find_children("*", "MeshInstance3D", true, false):
			mi.material_override = mat
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			mesh_count += 1
		if mesh_count == 0:
			push_warning("[godot] no meshes found in " + id)
		var f := Fish.new()
		f.node = model
		f.mat = mat
		f.variant = id
		f.length = 0.50 + rng.randf() * 0.20
		model.scale = Vector3.ONE * f.length
		var p := Vector3.ZERO
		for attempt in range(80):
			p = Vector3(rng.randf_range(-bx, bx), rng.randf_range(ymin, ymax), rng.randf_range(-bz, bz))
			var ok := true
			for q in placed:
				if p.distance_to(q) < 0.46:
					ok = false
					break
			if ok:
				break
		placed.append(p)
		f.heading = Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.12, 0.12), rng.randf_range(-1, 1)).normalized()
		f.cruise = 0.40 * (0.90 + rng.randf() * 0.20)
		f.speed = f.cruise * 0.8
		f.turn_rate = 1.55 + rng.randf() * 0.55
		f.phase = i * 1.7 + rng.randf() * TAU
		f.swim_phase = rng.randf() * TAU
		f.throttle = 0.4
		f.bank = 0.0
		f.solo = false
		f.solo_t = rng.randf() * 5.0
		add_child(model)
		model.position = p
		_face_heading(f)
		fish_list.append(f)
		loaded += 1
	print("[godot] fish loaded: %d/%d, sizes %.1f-%.1f cm" % [loaded, FISH_IDS.size(), min_size_cm(), max_size_cm()])

func min_size_cm() -> float:
	var m := 999.0
	for f in fish_list:
		m = minf(m, f.length * 10.0)
	return m

func max_size_cm() -> float:
	var m := 0.0
	for f in fish_list:
		m = maxf(m, f.length * 10.0)
	return m

func _face_heading(f: Fish) -> void:
	var h: Vector3 = f.heading
	if h.length_squared() < 1e-8:
		h = Vector3.FORWARD
	else:
		h = h.normalized()
	var up := Vector3.UP
	if absf(h.dot(Vector3.UP)) > 0.95:
		up = Vector3(0, 0, 1)
	# Godot look_at aims -Z at the target; our model's head is +Z.
	f.node.look_at(f.node.position - h, up)
	f.node.rotate_object_local(Vector3(0, 0, 1), f.bank)

func _update_fish(delta: float) -> void:
	if fish_list.is_empty():
		return
	var bx := TANK_SIZE.x / 2.0 - 0.42
	var bz := TANK_SIZE.z / 2.0 - 0.42
	var by := TANK_SIZE.y / 2.0 - 0.38
	var fy := minf(SAND_TOP + 0.28, by - 0.15)
	const SEP_R := 0.54
	const SEP_R2 := SEP_R * SEP_R
	const ALI_R2 := 1.5 * 1.5
	const COH_R2 := 2.5 * 2.5
	const WALL_BAND := 0.58
	var t := elapsed
	var shoal_mood := clampf(0.58 + 0.28 * sin(t * 0.11 + 0.4) + 0.16 * sin(t * 0.057 + 1.7), 0.18, 1.0)
	for f in fish_list:
		var p: Vector3 = f.node.position
		f.solo_t -= delta
		if f.solo_t <= 0.0:
			f.solo = rng.randf() < 0.36
			f.solo_t = (4.0 + rng.randf() * 5.0) if f.solo else (7.0 + rng.randf() * 7.0)
		var sep := Vector3.ZERO
		var ali := Vector3.ZERO
		var coh := Vector3.ZERO
		var ns := 0
		var na := 0
		var nc := 0
		for o in fish_list:
			if o == f:
				continue
			var op: Vector3 = o.node.position
			var off: Vector3 = p - op
			var d2 := off.length_squared()
			if d2 < SEP_R2 and d2 > 1e-6:
				var d := sqrt(d2)
				sep += off / d * ((SEP_R - d) / SEP_R)
				ns += 1
			if d2 < ALI_R2 and d2 > 1e-6:
				ali += o.heading
				na += 1
			if d2 < COH_R2:
				coh += op
				nc += 1
		var steer := Vector3.ZERO
		if ns > 0:
			steer += sep / float(ns) * 2.4
		var group_w: float = 0.20 if f.solo else (0.38 + 0.62 * shoal_mood)
		var wander_w: float = 1.55 if f.solo else (0.82 + 0.38 * (1.0 - shoal_mood))
		if na > 0:
			steer += ali / float(na) * 0.9 * group_w
		if nc > 0:
			steer += (coh / float(nc) - p) * 0.62 * group_w
		steer.x += sin(t * 0.55 + f.phase) * 0.30 * wander_w
		steer.z += cos(t * 0.47 + f.phase * 1.3) * 0.30 * wander_w
		steer.y += sin(t * 0.39 + f.phase * 2.1) * 0.10 * wander_w
		# soft wall / floor / surface avoidance
		if p.x > bx - WALL_BAND:
			steer.x -= ((p.x - (bx - WALL_BAND)) / WALL_BAND) * 2.4
		if p.x < -bx + WALL_BAND:
			steer.x += (((-bx + WALL_BAND) - p.x) / WALL_BAND) * 2.4
		if p.z > bz - WALL_BAND:
			steer.z -= ((p.z - (bz - WALL_BAND)) / WALL_BAND) * 2.4
		if p.z < -bz + WALL_BAND:
			steer.z += (((-bz + WALL_BAND) - p.z) / WALL_BAND) * 2.4
		if p.y > by - 0.42:
			steer.y -= ((p.y - (by - 0.42)) / 0.42) * 2.4
		if p.y < fy + 0.38:
			steer.y += (((fy + 0.38) - p.y) / 0.38) * 2.4
		if steer.length_squared() < 1e-6:
			steer = f.heading
		else:
			steer = steer.normalized()
		# rate-limited, smooth heading turn
		var old_h: Vector3 = f.heading
		var dot := clampf(f.heading.dot(steer), -1.0, 1.0)
		var angle := acos(dot)
		var max_step: float = float(f.turn_rate) * delta
		if angle > 1e-4:
			var k := minf(1.0, max_step / angle)
			f.heading = f.heading.lerp(steer, k)
			if f.heading.length_squared() < 1e-6:
				f.heading = steer
			else:
				f.heading = f.heading.normalized()
		var target_speed: float = float(f.cruise) * (0.92 + 0.08 * sin(t * 0.35 + float(f.phase) * 1.7))
		if f.solo:
			target_speed *= 0.88
		f.speed += (target_speed - f.speed) * minf(1.0, delta * 1.3)
		f.speed = maxf(f.speed, 0.05)
		var np: Vector3 = p + f.heading * f.speed * delta
		var clamped := false
		if np.x > bx:
			np.x = bx
			if f.heading.x > 0.0:
				f.heading.x *= -0.25
			clamped = true
		elif np.x < -bx:
			np.x = -bx
			if f.heading.x < 0.0:
				f.heading.x *= -0.25
			clamped = true
		if np.z > bz:
			np.z = bz
			if f.heading.z > 0.0:
				f.heading.z *= -0.25
			clamped = true
		elif np.z < -bz:
			np.z = -bz
			if f.heading.z < 0.0:
				f.heading.z *= -0.25
			clamped = true
		if np.y > by:
			np.y = by
			if f.heading.y > 0.0:
				f.heading.y *= -0.25
			clamped = true
		elif np.y < fy:
			np.y = fy
			if f.heading.y < 0.0:
				f.heading.y *= -0.25
			clamped = true
		if clamped:
			f.heading = f.heading.normalized()
		f.node.position = np
		var yaw_rate: float = (old_h.z * f.heading.x - old_h.x * f.heading.z) / maxf(delta, 0.001)
		var bank_target := clampf(-yaw_rate * 0.20, -BANK_LIMIT, BANK_LIMIT)
		f.bank += (bank_target - f.bank) * minf(1.0, delta * 3.5)
		_face_heading(f)
		var throttle_target: float = clampf(0.30 + (float(f.speed) / maxf(float(f.cruise), 0.001)) * 0.45, 0.25, 1.05)
		f.throttle += (throttle_target - f.throttle) * minf(1.0, delta * 3.0)
		var beat: float = 7.2 + float(f.throttle) * 4.2
		f.swim_phase += beat * delta
		f.mat.set_shader_parameter("uSwimPhase", f.swim_phase + f.phase)
		f.mat.set_shader_parameter("uSwimAmp", (0.16 + f.throttle * 0.55) * 1.45)

# -------------------------------------------------------------------- camera

func _setup_camera() -> void:
	camera = Camera3D.new()
	camera.fov = 50.0
	camera.near = 0.05
	camera.far = 100.0
	add_child(camera)
	camera.current = true
	var radius := sqrt(pow(TANK_SIZE.x * 0.56, 2) + pow(TANK_SIZE.y * 0.5 + 1.0, 2) + pow(TANK_SIZE.z * 0.56, 2))
	fit_dist = (radius / sin(deg_to_rad(25.0))) * 0.82
	min_dist = fit_dist * 0.28
	max_dist = fit_dist * 1.65
	dist = fit_dist
	_update_camera()

func _update_camera() -> void:
	if camera == null:
		return
	var cy := pitch
	camera.position = Vector3(
		sin(yaw) * cos(cy) * dist,
		sin(cy) * dist + 0.35,
		cos(yaw) * cos(cy) * dist
	)
	camera.look_at(Vector3.ZERO, Vector3.UP)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			dragging = event.pressed
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			dist = clampf(dist * 0.88, min_dist, max_dist)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			dist = clampf(dist * 1.14, min_dist, max_dist)
	elif event is InputEventMouseMotion and dragging:
		yaw -= event.relative.x * 0.006
		pitch = clampf(pitch + event.relative.y * 0.004, 0.06, 1.15)
	elif event is InputEventScreenDrag:
		if touches.has(event.index):
			var prev_pos: Vector2 = touches[event.index]
			if touches.size() >= 2:
				var other_idx: int = -1
				for k in touches:
					if k != event.index:
						other_idx = k
						break
				if other_idx >= 0:
					var other_pos: Vector2 = touches[other_idx]
					var new_pos: Vector2 = event.position
					var old_d: float = prev_pos.distance_to(other_pos)
					var new_d: float = new_pos.distance_to(other_pos)
					if old_d > 8.0 and new_d > 8.0:
						dist = clampf(dist * (old_d / new_d), min_dist, max_dist)
			else:
				yaw -= event.relative.x * 0.006
				pitch = clampf(pitch + event.relative.y * 0.004, 0.06, 1.15)
			touches[event.index] = event.position as Vector2
		else:
			touches[event.index] = event.position as Vector2
	elif event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position as Vector2
		else:
			touches.erase(event.index)

# ---------------------------------------------------------------------- UI

func _make_label(text: String, pos: Vector2, size: int, col := Color(0.92, 0.97, 1.0)) -> Label:
	var l := Label.new()
	l.text = text
	l.position = pos
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	l.add_theme_constant_override("outline_size", 4)
	add_child(l)
	return l

func _setup_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var title := Label.new()
	title.text = "TankSim  -  Godot prototype"
	title.position = Vector2(24, 16)
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.92, 0.97, 1.0))
	title.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.55))
	title.add_theme_constant_override("outline_size", 5)
	layer.add_child(title)
	var sub := Label.new()
	sub.text = "Balloon Mollies  -  11 variants  -  5-7 cm  -  fin/tail shader"
	sub.position = Vector2(26, 52)
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color(0.72, 0.88, 0.96))
	sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
	sub.add_theme_constant_override("outline_size", 3)
	layer.add_child(sub)
	var hint := Label.new()
	hint.text = "Drag to orbit  -  Pinch / wheel to zoom (close-up)  -  Godot 4.8  -  GL Compatibility"
	hint.position = Vector2(26, 684)
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color(0.65, 0.80, 0.88))
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
	hint.add_theme_constant_override("outline_size", 3)
	layer.add_child(hint)
	label_fps = Label.new()
	label_fps.text = "-- FPS"
	label_fps.position = Vector2(get_viewport().get_visible_rect().size.x - 104.0, 20)
	label_fps.add_theme_font_size_override("font_size", 14)
	label_fps.add_theme_color_override("font_color", Color(0.75, 0.9, 0.95))
	label_fps.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.5))
	label_fps.add_theme_constant_override("outline_size", 3)
	layer.add_child(label_fps)

# -------------------------------------------------------------------- loop

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	elapsed += delta
	frame_count += 1
	if not dragging:
		yaw += delta * 0.045
	_update_camera()
	_update_fish(delta)
	if label_fps != null:
		label_fps.text = "%d FPS" % Engine.get_frames_per_second()
		label_fps.position.x = get_viewport().get_visible_rect().size.x - 104.0
	if not printed_info and elapsed > 0.5:
		print("[godot] molly fish: %d, variants: %d, sizes: %.1f-%.1f cm, renderer: %s" % [
			fish_list.size(), _variant_count(), min_size_cm(), max_size_cm(),
			RenderingServer.get_current_rendering_driver_name()
		])
		printed_info = true
	if smoke_mode and frame_count >= 30:
		print("[godot] smoke OK: %d fish, %.2f-%.2f cm" % [fish_list.size(), min_size_cm(), max_size_cm()])
		get_tree().quit()
		return
	if capture_path != "" and elapsed >= capture_after:
		_capture_and_quit()

func _variant_count() -> int:
	var set_ids := {}
	for f in fish_list:
		set_ids[f.variant] = true
	return set_ids.size()

func _capture_and_quit() -> void:
	if capturing:
		return
	capturing = true
	print("[godot] capture requested: %s" % capture_path)
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img != null:
		var err := img.save_png(capture_path)
		print("[godot] capture saved: %s err=%d size=%s" % [capture_path, err, str(img.get_size())])
	else:
		print("[godot] capture failed: no viewport image")
	get_tree().quit()
