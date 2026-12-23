extends Node3D

class TankThumb extends Control:
	var tank_w := 4.5
	var tank_h := 3.0
	var active := false

	func _draw() -> void:
		var s: float = min(84.0 / tank_w, 54.0 / tank_h)
		var bw: float = maxf(18.0, tank_w * s)
		var bh: float = maxf(18.0, tank_h * s)
		var rect := Rect2((size.x - bw) * 0.5, (size.y - bh) * 0.5, bw, bh)
		draw_rect(rect, Color(0.02, 0.11, 0.16, 0.9), true)
		var border: Color = Color(0.55, 0.90, 1.0, 0.75 if active else 0.42)
		draw_rect(rect, border, false, 1.5)
		var bed_h: float = maxf(3.0, bh * 0.14)
		draw_rect(Rect2(rect.position.x + 1.5, rect.position.y + rect.size.y - bed_h, rect.size.x - 3.0, bed_h), Color(0.55, 0.44, 0.30, 0.9), true)

# TankSim — full Godot 4.8 port of the Three.js v0.2.3 simulator:
# tank library, 8 presets, 11 molly variants, water chemistry, feeding,
# 5 filters, 3 CO2 systems, 5 light models with dimmer, 5 substrates,
# 7 stones + 5 woods + 10 plants, plant care, screensaver, backup/restore
# and local autosave (plus Android SAF native file dialogs).

const STD_COLOR := Color(0.851, 0.957, 1.0)
const MUTED_COLOR := Color(0.659, 0.851, 0.91)
const ACCENT_COLOR := Color(0.561, 0.914, 1.0)
const GOOD_COLOR := Color(0.714, 1.0, 0.62)
const WARN_COLOR := Color(1.0, 0.816, 0.478)
const BAD_COLOR := Color(1.0, 0.482, 0.482)
const TANK_DEFAULT_MSG := "Low-tech plants are happy. Click the Plants row for care advice — root tabs and liquid fertilizer help the rest."

var _lib_path := TSModel.LIBRARY_PATH
var library: Dictionary = {}
var active_record: Dictionary = {}
var active_world: TSWorld = null
var worlds: Dictionary = {}
var active_id := ""
var world_root: Node3D
var camera: Camera3D
var env: Environment

var plant_factors: Dictionary = {}
var plant_summary: Dictionary = {}
var fish_status: Dictionary = {"text": "schooling", "color": STD_COLOR}

# camera / input
var yaw := 0.5
var pitch := 0.32
var dist := 8.0
var fit_dist := 8.0
var min_dist := 2.2
var max_dist := 13.0
var auto_orbit := true
var dragging := false
var touches: Dictionary = {}
var pinch_dist := 0.0

# modes / timers
var screen_mode := false
var library_open := false
var care_open := false
var clock_time := 0.0
var last_active_ms := 0
var last_save_ms := 0
var last_tick_ms := 0
var pending_restore = null
var backup_busy := false
var _pending_backup_text := ""
var _pending_backup_filename := ""

# debug / test hooks (environment variables)
var _capture_path := ""
var _capture_after := 3.0
var _captured := false
var _ui_state := ""

# UI nodes
var ui_layer: CanvasLayer
var ui_root: Control
var hud_root: Control
var wake_label: Label
var title_block: VBoxContainer
var title_tank_label: Label
var tank_select: OptionButton
var tank_select_ids: Array = []
var btn_my_tanks: Button

var stats_panel: PanelContainer
var stat_labels: Dictionary = {}
var btn_plants: Button
var val_plants: Button
var val_fish: Label
var btn_power: Dictionary = {}
var msg_label: Label

var setup_panel: PanelContainer
var setup_opts: Dictionary = {}
var setup_ids: Dictionary = {}
var dim_slider: HSlider
var dim_value_label: Label
var equip_info_label: Label
var food_opt: OptionButton
var food_ids: Array = ["mix"]
var food_choice := "mix"
var time_scale_index := 0
var time_scale := 1.0 / 60.0
var add_fish_dialog: ConfirmationDialog
var water_pct_ids: Array = [10, 25, 50, 75]
var water_pct := 25.0
var water_opt: OptionButton
var care_badge: Label
var care_bar: ProgressBar
var nutrition_label: Label
var fish_chooser: PanelContainer
var fish_chooser_list: VBoxContainer
var fish_chooser_title: Label
var fish_chooser_mode := "remove"
var stats_body: VBoxContainer
var setup_body: VBoxContainer
var stats_toggle_btn: Button
var setup_toggle_btn: Button
var stats_collapsed := false
var setup_collapsed := false
var stats_user_moved := false
var setup_user_moved := false
var _drag_panel: Control = null
var _drag_offset := Vector2.ZERO
var graphics_overlay: PanelContainer
var graphics_preset := 1
var graphics_effects := true
var graphics_status_label: Label
var graphics_preset_btn: OptionButton
var graphics_effects_btn: Button
var mobile_ui := false
var add_fish_panel: PanelContainer
var add_fish_type_list: VBoxContainer
var add_fish_templates: Array = []
var add_fish_template_index := 0
var add_fish_age_slider: HSlider
var add_fish_age_label: Label
var add_fish_capacity_label: Label
var add_fish_confirm_btn: Button
var add_fish_price_label: Label
var add_fish_sex_opt: OptionButton
var add_fish_type_group: ButtonGroup
var add_fish_close_btn: Button
var missions_panel: PanelContainer
var missions_body: VBoxContainer
var missions_list: VBoxContainer
var missions_progress_label: Label
var missions_toggle_btn: Button
var missions_collapsed := false
var missions_visible := true
var missions_user_moved := false
var missions_close_btn: Button
var sound: TSSound
var audio_enabled := true
var audio_volume := 0.7
var audio_toggle_btn: Button
var audio_slider: HSlider
var audio_label: Label
var _hunger_warned := false
var care_level_overlay: PanelContainer
var care_level_title_label: Label
var care_level_sub_label: Label
var care_level_reward_label: Label
var care_level_serial := 0
var _last_care_level := 1
var tank_grade_label: Label
var fish_card: PanelContainer
var fish_card_title: Label
var fish_card_thumb: TextureRect
var fish_card_name_edit: LineEdit
var fish_card_info: Label
var fish_card_id := ""
var _tap_pos := Vector2.ZERO
var _tap_moved := false
var _tap_candidate := false
var ui_scale := 1.0
var breed_panel: PanelContainer
var breed_sire_list: VBoxContainer
var breed_dam_list: VBoxContainer
var breed_forecast_label: Label
var breed_active_label: Label
var breed_log_label: Label
var breed_sire_id := ""
var breed_dam_id := ""
var breed_confirm_btn: Button
var breed_strain_label: Label
var pedigree_panel: PanelContainer
var pedigree_info_label: Label
var collection_panel: PanelContainer
var collection_list: GridContainer
var collection_summary: Label
var editor_panel: PanelContainer
var editor_grid: GridContainer
var editor_status_label: Label
var editor_selection_label: Label
var editor_active := false
var editor_selected_kind := ""
var editor_selected_type := ""
var editor_selected_id := ""
var editor_drag_id := ""
var editor_hidden_panels: Array = []
var editor_palette_buttons: Array = []
var btn_editor: Button
var daily_panel: PanelContainer
var daily_summary_label: Label
var daily_missions_box: VBoxContainer
var daily_shop_box: VBoxContainer
var daily_hint_label: Label
var fish_card_treat_btn: Button
var photo_mode := false
var photo_bar: PanelContainer
var photo_status_label: Label
var photo_hidden: Array = []
var photo_auto_orbit := false
var _photo_seq := 0
var last_photo_path := ""
var journal_panel: PanelContainer
var journal_summary_label: Label
var journal_entries_box: VBoxContainer
var achievements_box: VBoxContainer
var orders_panel: PanelContainer
var orders_list_box: VBoxContainer
var orders_summary_label: Label
var orders_hint_label: Label
var goal_card: PanelContainer
var goal_title_label: Label
var goal_detail_label: Label
var goal_deliver_btn: Button
var order_deliver_index := -1
var btn_orders: Button
var goal_hidden := false
var goal_user_moved := false
var orders_rep_bar: ProgressBar
var focus_mode := true
var title_full_buttons: Array = []
var title_tools_box: HBoxContainer
var title_help_label: Label
var focus_tools_btn: Button
var focus_dock: PanelContainer
var focus_msg_label: Label
var focus_tools_panel: PanelContainer
var focus_tools_box: VBoxContainer
var guide_card: PanelContainer
var guide_step_label: Label
var guide_title_label: Label
var guide_desc_label: Label
var guide_cta_btn: Button
var guide_hidden := false
var guide_current_action := ""
var toggle_focus_btn: Button
var title_decor_btn: Button
var title_photo_btn: Button
var ornament_panel: PanelContainer
var ornament_list_box: VBoxContainer
var ornament_summary_label: Label

var care_panel: PanelContainer
var care_list_vbox: VBoxContainer
var care_scroll: ScrollContainer
var care_buttons: Dictionary = {}

var zoom_hbox: HBoxContainer

var library_overlay: Control
var lib_bg_rect: ColorRect
var library_card: PanelContainer
var library_scroll: ScrollContainer
var lib_content: VBoxContainer
var lib_new_btn: Button
var lib_close_btn: Button
var lib_backup_btn: Button
var lib_restore_btn: Button
var lib_paste_toggle_btn: Button
var lib_paste_box: VBoxContainer
var backup_text_edit: TextEdit
var lib_read_paste_btn: Button
var lib_confirm_btn: Button
var backup_status_label: Label
var lib_msg_label: Label
var tank_list_vbox: VBoxContainer
var new_tank_form: PanelContainer
var new_name_edit: LineEdit
var new_opts: Dictionary = {}
var new_ids: Dictionary = {}
var new_create_btn: Button
var new_cancel_btn: Button
var _name_edited := false
var _delete_armed: Dictionary = {}

var save_dialog: FileDialog
var restore_dialog: FileDialog

# styles
var btn_on_style: StyleBoxFlat
var btn_flat_style: StyleBoxFlat
var btn_flat_hover: StyleBoxFlat
var theme_res: Theme

func _ready() -> void:
	_lib_path = TSModel.LIBRARY_PATH
	var env_lib := OS.get_environment("GODOT_LIBRARY_PATH")
	if not env_lib.is_empty():
		_lib_path = env_lib
	_capture_path = OS.get_environment("GODOT_CAPTURE")
	var env_after := OS.get_environment("GODOT_CAPTURE_AFTER")
	if not env_after.is_empty():
		_capture_after = float(env_after)
	_ui_state = OS.get_environment("GODOT_UI_STATE")

	library = TSModel.load_library(_lib_path)
	for rec in library["tanks"]:
		TSModel.sanitize_record(rec)
	if TSModel.migrate_starter_rosters(library) > 0:
		TSModel.save_library(library, _lib_path)
	if not _has_tank(library["activeTankId"]):
		library["activeTankId"] = library["tanks"][0]["id"]

	_setup_env_camera()
	world_root = Node3D.new()
	world_root.name = "worlds"
	add_child(world_root)
	_setup_ui()
	_setup_dialogs()
	_load_graphics_settings()
	_load_ui_prefs()
	sound = TSSound.new()
	add_child(sound)
	sound.set_enabled(audio_enabled)
	sound.set_volume(audio_volume)

	var dbg_preset := OS.get_environment("GODOT_DEBUG_PRESET")
	if not dbg_preset.is_empty() and TSData.TANK_PRESETS.has(dbg_preset):
		var dbg_rec := TSModel.create_tank_record(dbg_preset, {"name": "Debug " + TSData.preset_label(dbg_preset)})
		TSModel.sanitize_record(dbg_rec)
		library["tanks"].append(dbg_rec)
		library["activeTankId"] = dbg_rec["id"]

	var rec0 := _find_record(str(library["activeTankId"]))
	if rec0.is_empty():
		rec0 = library["tanks"][0]
	_bind_runtime(rec0)
	var dbg_light := OS.get_environment("GODOT_DEBUG_LIGHT")
	if not dbg_light.is_empty() and TSData.LIGHTS.has(dbg_light):
		active_record["sim"]["lightModel"] = dbg_light
		active_world.apply_lighting(active_record["sim"])
		_sync_tank_ui()
		_update_equip_info()
	var warm := OS.get_environment("GODOT_WARMUP_TICKS")
	if not warm.is_empty():
		for i in range(clampi(int(warm), 0, 500)):
			_tick_active(true)
	_persist(true)
	_apply_ui_state()
	get_viewport().size_changed.connect(_on_viewport_resized)
	_layout_ui.call_deferred()
	_apply_graphics_settings()
	_refresh_missions_panel()
	if bool(_missions_state().get("guide_closed", false)):
		missions_panel.visible = false
	_set_focus_mode(focus_mode, false)
	last_active_ms = Time.get_ticks_msec()
	last_tick_ms = Time.get_ticks_msec()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if not library.is_empty():
			_persist(true)

# ------------------------------------------------------------------ environment / worlds

func _setup_env_camera() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.035, 0.145, 0.19)
	sm.sky_horizon_color = Color(0.025, 0.095, 0.13)
	sm.ground_horizon_color = Color(0.020, 0.075, 0.10)
	sm.ground_bottom_color = Color(0.008, 0.030, 0.045)
	sm.sun_angle_max = 5.0
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	# Neutral/dim ambient so the selected lamp profile dominates the tank.
	env.ambient_light_color = Color(0.40, 0.50, 0.60)
	env.ambient_light_energy = 0.30
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_exposure = 1.35
	we.environment = env
	add_child(we)
	camera = Camera3D.new()
	camera.fov = 50.0
	camera.near = 0.05
	camera.far = 100.0
	add_child(camera)
	camera.current = true
	camera.position = Vector3(3.0, 2.6, 6.0)
	camera.look_at(Vector3.ZERO, Vector3.UP)

func _compute_fit(tank_dims: Vector3) -> float:
	var vr := get_viewport().get_visible_rect().size
	var aspect: float = vr.x / maxf(vr.y, 1.0)
	var vfov: float = deg_to_rad(camera.fov)
	var hfov: float = 2.0 * atan(tan(vfov / 2.0) * aspect)
	var use_fov: float = minf(vfov, hfov)
	var radius: float = sqrt(pow(tank_dims.x * 0.56, 2.0) + pow(tank_dims.y * 0.5 + 1.0, 2.0) + pow(tank_dims.z * 0.56, 2.0))
	return (radius / sin(use_fov / 2.0)) * 0.82

func _ensure_world(rec: Dictionary) -> TSWorld:
	var id: String = str(rec["id"])
	if worlds.has(id):
		return worlds[id]
	var w := TSWorld.new()
	w.name = "tank-" + id
	world_root.add_child(w)
	w.build(rec)
	worlds[id] = w
	return w

func _bind_runtime(rec: Dictionary) -> void:
	if rec.is_empty():
		return
	if editor_active:
		editor_active = false
		editor_drag_id = ""
		if editor_panel != null:
			editor_panel.visible = false
		editor_hidden_panels.clear()
	var world := _ensure_world(rec)
	active_record = rec
	active_id = str(rec["id"])
	_last_care_level = int(rec.get("careLevel", 1))
	library["activeTankId"] = active_id
	active_world = world
	for wid in worlds:
		worlds[wid].visible = (wid == active_id)
	world.visible = true
	_close_care()
	fit_dist = _compute_fit(TSData.dims(str(rec.get("presetId", TSData.DEFAULT_PRESET))))
	min_dist = fit_dist * 0.28
	max_dist = fit_dist * 1.65
	dist = fit_dist
	world.sync_from_record()
	_tick_active(false)
	_sync_tank_ui()
	_layout_ui.call_deferred()

func _has_tank(id: String) -> bool:
	return not _find_record(id).is_empty()

func _find_record(id: String) -> Dictionary:
	for rec in library.get("tanks", []):
		if str(rec["id"]) == id:
			return rec
	return {}

func _switch_active_tank(id: String) -> void:
	if not _has_tank(id):
		return
	if not active_record.is_empty() and active_id == id:
		if library_open:
			_close_library()
		return
	_persist(true)
	if care_open:
		_close_care()
	var rec := _find_record(id)
	_bind_runtime(rec)
	_persist(true)
	if library_open:
		_close_library()

func _persist(force := false) -> bool:
	if library.is_empty():
		return false
	var now := Time.get_ticks_msec()
	if not force and now - last_save_ms < 4000:
		return false
	last_save_ms = now
	if not active_record.is_empty():
		active_record["updatedAt"] = TSModel.now_ms()
	return TSModel.save_library(library, _lib_path)

# ------------------------------------------------------------------ simulation / actions

func _tick_active(step: bool) -> void:
	if active_record.is_empty() or active_world == null:
		return
	var tdims := TSData.dims(str(active_record["presetId"]))
	var result := TSModel.tick_sim(active_record, tdims, step)
	plant_factors = result["plants"]["factors"]
	plant_summary = result["plants"]
	fish_status = {"text": result["fishStatus"], "color": result["fishColor"]}
	active_world.set_plant_health(active_record["plantHealth"])
	if step:
		var life := TSModel.advance_life(active_record, time_scale)
		active_world.sync_individuals(bool(life["changed"]))
		if int(life["births"]) > 0 and sound != null:
			sound.play("fry_birth")
		if int(life["births"]) > 0 or int(life["deaths"]) > 0:
			var bits: Array = []
			if int(life["births"]) > 0:
				var details: Array = life.get("birth_details", [])
				if not details.is_empty():
					var parents_txt: Array = []
					for dd in details:
						parents_txt.append("%s × %s" % [str(dd.get("dam", "?")), str(dd.get("sire", "?"))])
					bits.append("%d fry born — %s" % [int(life["births"]), ", ".join(parents_txt)])
				else:
					bits.append("%d fry born" % int(life["births"]))
			if int(life["deaths"]) > 0:
				bits.append("%d fish died" % int(life["deaths"]))
			_set_msg("Life cycle: " + ", ".join(bits) + ". %s" % ("Water is foul from overstocking — reduce fish or upgrade filtration." if float(life["over"]) > 0.0 else ""))
		if int(life["births"]) > 0:
			_complete_mission("fry")
			TSModel.daily_progress(active_record, "birth", int(life["births"]))
	var stxt: String = str(fish_status.get("text", ""))
	if stxt.contains("hungry") or stxt.contains("STARVING"):
		if not _hunger_warned and sound != null:
			sound.play("hunger_chime")
		_hunger_warned = true
	else:
		_hunger_warned = false
	if float(plant_summary.get("avg", 0.0)) >= 0.80:
		_complete_mission("plants")
	if TSModel.ensure_daily_missions(active_record) and daily_panel != null and daily_panel.visible:
		_refresh_daily_panel()
	_update_stats_ui()
	_check_achievements_now()
	_refresh_fish_card()
	_refresh_goal_card()
	_check_guide_now()
	if care_open:
		_render_care_panel()
	if step:
		_persist(false)

func _set_msg(text: String) -> void:
	if msg_label != null:
		msg_label.text = text
		msg_label.tooltip_text = text
	if focus_msg_label != null:
		focus_msg_label.text = text
		focus_msg_label.tooltip_text = text

func _on_feed_pressed() -> void:
	if active_record.is_empty():
		return
	wake()
	var ws := TSModel.feed(active_record, food_choice)
	active_world.add_food(food_choice)
	active_world.sync_individuals(true)
	if sound != null:
		sound.play("feed_plop")
	var fname: String = "Mixed variety (8 foods)" if food_choice == "mix" else str(TSData.FOODS.get(food_choice, {}).get("label", food_choice))
	var eff: Dictionary = TSData.FOOD_EFFECTS.get(food_choice, {"color": 0.040, "growth": 0.045})
	var reward := TSModel.add_care_xp(active_record, 12.0 if not bool(TSModel.stocking_status(active_record)["over"]) else 2.0)
	if bool(reward["leveled_up"]) and sound != null:
		sound.play("level_up")
	var lvl_txt: String = " · LEVEL UP! Lv %d" % int(reward["level"]) if bool(reward["leveled_up"]) else ""
	_set_msg("Fed! %s — colour +%.0f%%, growth potential +%.0f%% · +%d Care XP%s" % [fname, float(eff["color"]) * 100.0, float(eff["growth"]) * 100.0, 12 if not bool(TSModel.stocking_status(active_record)["over"]) else 2, lvl_txt])
	_complete_mission("feed")
	TSModel.daily_progress(active_record, "feed")
	_daily_after_action()
	_tick_active(false)
	_persist(true)

func _on_food_selected(index: int) -> void:
	if index >= 0 and index < food_ids.size():
		food_choice = str(food_ids[index])

func _on_time_pressed() -> void:
	time_scale_index = (time_scale_index + 1) % TSData.TIME_SPEEDS.size()
	time_scale = float(TSData.TIME_SPEEDS[time_scale_index])
	if btn_power.has("time"):
		var tb: Button = btn_power["time"]
		tb.text = "TIME\n" + str(TSData.TIME_SPEED_LABELS[time_scale_index])
		tb.tooltip_text = "Time: " + str(TSData.TIME_SPEED_LABELS[time_scale_index])
	var speed_note: String = str(TSData.TIME_SPEED_NOTES[time_scale_index])
	_set_msg("Simulation time: %s. Fish need food regularly — fasting too long is fatal." % speed_note)

func _on_add_fish_pressed() -> void:
	if active_record.is_empty():
		return
	_ensure_add_fish_panel()
	var vp := get_viewport().get_visible_rect().size
	add_fish_panel.size = Vector2(minf(760.0, vp.x - 24.0), minf(610.0, vp.y - 36.0))
	add_fish_panel.reset_size()
	var actual: Vector2 = add_fish_panel.size
	add_fish_panel.position = Vector2(maxf(4.0, (vp.x - actual.x) * 0.5), maxf(4.0, (vp.y - actual.y) * 0.5))
	add_fish_panel.visible = true
	_refresh_add_fish_preview()
	wake()

func _ensure_add_fish_panel() -> void:
	if add_fish_panel != null:
		return
	add_fish_templates = active_world._hybrid_templates()
	add_fish_panel = PanelContainer.new()
	add_fish_panel.visible = false
	add_fish_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_fish_panel.add_theme_stylebox_override("panel", _sb(Color(0.016, 0.078, 0.11, 0.98), Color(0.47, 0.86, 1.0, 0.45), 12, 1, Vector4(14, 14, 12, 12)))
	hud_root.add_child(add_fish_panel)
	var rootv := VBoxContainer.new()
	rootv.add_theme_constant_override("separation", 8)
	add_fish_panel.add_child(rootv)
	var head := HBoxContainer.new()
	rootv.add_child(head)
	var title := _make_label("FISH SHOP — choose type, sex & age", 17, Color(0.875, 0.965, 1.0))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.mouse_filter = Control.MOUSE_FILTER_STOP
	title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	title.tooltip_text = "Drag to move this panel"
	title.gui_input.connect(_on_drag_header_gui_input.bind(add_fish_panel))
	head.add_child(title)
	var x := Button.new(); x.text = "Close"; x.custom_minimum_size = Vector2(70, 34); x.pressed.connect(func(): add_fish_panel.visible = false); head.add_child(x)
	add_fish_close_btn = x
	var cols := HBoxContainer.new()
	cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cols.add_theme_constant_override("separation", 10)
	rootv.add_child(cols)
	# Fixed-height wrapper: ScrollContainer must not expand the PanelContainer
	# to the full 13-row list height (which pushed the header/Close off-screen).
	var left_wrap := Control.new()
	left_wrap.custom_minimum_size = Vector2(430, 440) if mobile_ui else Vector2(430, 360)
	left_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_wrap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_wrap.clip_contents = true
	cols.add_child(left_wrap)
	var scroll := ScrollContainer.new()
	scroll.position = Vector2.ZERO
	scroll.size = Vector2(430, 360)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_wrap.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_fish_type_list = VBoxContainer.new()
	add_fish_type_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_fish_type_list.add_theme_constant_override("separation", 4)
	scroll.add_child(add_fish_type_list)
	add_fish_type_group = ButtonGroup.new()
	for i in range(add_fish_templates.size()):
		var item: Dictionary = add_fish_templates[i]
		var b := Button.new()
		b.toggle_mode = true
		b.button_group = add_fish_type_group
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 60
		b.add_theme_font_size_override("font_size", 12)
		var ip := "res://assets/ui/fish_icons/fish_%02d.png" % (i + 1)
		if ResourceLoader.exists(ip):
			b.icon = load(ip)
		b.text = "%02d  ·  %s  ·  %d coins" % [i + 1, str(item.get("label", "Molly")), TSModel.fish_price(i, 30.0)]
		b.pressed.connect(_on_add_fish_type_selected.bind(i))
		add_fish_type_list.add_child(b)
		if i == add_fish_template_index:
			b.button_pressed = true
	var side := VBoxContainer.new()
	side.custom_minimum_size.x = 250
	side.custom_minimum_size.y = 440 if mobile_ui else 360
	side.add_theme_constant_override("separation", 8)
	cols.add_child(side)
	add_fish_age_label = _make_label("Age: 30 days · adult", 14, Color(0.78, 0.94, 1.0))
	side.add_child(add_fish_age_label)
	add_fish_age_slider = HSlider.new()
	add_fish_age_slider.min_value = 0.0
	add_fish_age_slider.max_value = 60.0
	add_fish_age_slider.step = 1.0
	add_fish_age_slider.value = 30.0
	add_fish_age_slider.custom_minimum_size.y = 32
	add_fish_age_slider.value_changed.connect(_on_add_fish_age_changed)
	side.add_child(add_fish_age_slider)
	var age_note := _make_label("0–2 d fry · 3–6 d juvenile · 7–11 d subadult · 12+ d adult. Age sets stage, length and bioload weight.", 10, MUTED_COLOR)
	age_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	age_note.custom_minimum_size = Vector2(230, 86) if mobile_ui else Vector2(230, 52)
	side.add_child(age_note)
	add_fish_sex_opt = OptionButton.new()
	add_fish_sex_opt.add_item("Sex: default / random")
	add_fish_sex_opt.add_item("Male")
	add_fish_sex_opt.add_item("Female")
	add_fish_sex_opt.custom_minimum_size.y = 30
	add_fish_sex_opt.add_theme_font_size_override("font_size", 11)
	side.add_child(add_fish_sex_opt)
	add_fish_capacity_label = _make_label("", 12, Color(0.78, 0.94, 1.0))
	add_fish_capacity_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_fish_capacity_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_fish_capacity_label.custom_minimum_size = Vector2(230, 240) if mobile_ui else Vector2(230, 170)
	side.add_child(add_fish_capacity_label)
	add_fish_price_label = _make_label("", 12, Color(1.0, 0.86, 0.50))
	side.add_child(add_fish_price_label)
	add_fish_confirm_btn = Button.new()
	add_fish_confirm_btn.custom_minimum_size.y = 42
	add_fish_confirm_btn.pressed.connect(_confirm_add_fish)
	side.add_child(add_fish_confirm_btn)
	var cancel := Button.new(); cancel.text = "Cancel"; cancel.custom_minimum_size.y = 34
	cancel.pressed.connect(func(): add_fish_panel.visible = false)
	side.add_child(cancel)
	_scale_ui_fonts(add_fish_panel)

func _on_add_fish_type_selected(index: int) -> void:
	if index >= 0 and index < add_fish_templates.size():
		add_fish_template_index = index
		_refresh_add_fish_preview()

func _on_add_fish_age_changed(value: float) -> void:
	_refresh_add_fish_preview()

func _refresh_add_fish_preview() -> void:
	if add_fish_panel == null or active_record.is_empty():
		return
	var age: float = add_fish_age_slider.value if add_fish_age_slider != null else 30.0
	var stage: String = TSModel.stage_for_age(age)
	if add_fish_age_label != null:
		add_fish_age_label.text = "Age: %d days · %s · %.1f cm" % [int(round(age)), stage, TSModel.length_for_age(age) * 10.0]
	var st := TSModel.stocking_status(active_record)
	var w: float = float(TSData.STAGE_WEIGHT.get(stage, 1.0))
	var ratio: float = (float(st["load"]) + w) / maxf(1.0, float(st["capacity"]))
	var warning := "Comfortable — this fish still fits the tank's biological capacity."
	if ratio > 1.0:
		warning = "WARNING: OVERSTOCKED. Ammonia will climb, water will foul, and fish can die. You may still add it if you accept the risk."
	elif ratio > 0.85:
		warning = "CAUTION: nearing capacity. Keep filter, aeration and plants healthy."
	if add_fish_capacity_label != null:
		add_fish_capacity_label.text = "Tank %d L · filter bio %.2f · plant health %.0f%%\nCurrent load %.1f / capacity %.1f (%s)\nAfter adding 1 %s (%s, weight %.2f): %.1f / %.1f = %.0f%%\n\n%s" % [
			TSModel.water_liters(active_record), float(TSData.FILTERS.get(str(active_record["sim"]["filterType"]), TSData.FILTERS["hob"])["bio"]), _avg_plant_health() * 100.0,
			float(st["load"]), float(st["capacity"]), str(st["label"]), stage, "adult" if stage == "adult" else "immature", w,
			float(st["load"]) + w, float(st["capacity"]), ratio * 100.0, warning]
		add_fish_capacity_label.add_theme_color_override("font_color", Color(1.0, 0.48, 0.48) if ratio > 1.0 else (Color(1.0, 0.82, 0.48) if ratio > 0.85 else Color(0.78, 0.94, 1.0)))
	var price: int = TSModel.fish_price(add_fish_template_index, age)
	var coins: int = int(active_record["sim"].get("coins", 0))
	var can_buy: bool = coins >= price
	if add_fish_price_label != null:
		add_fish_price_label.text = "Price: %d coins · you have %d%s" % [price, coins, "" if can_buy else " · NOT ENOUGH COINS"]
		add_fish_price_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.50) if can_buy else Color(1.0, 0.46, 0.46))
	if add_fish_confirm_btn != null:
		add_fish_confirm_btn.text = ("Buy anyway (overstock) — %d coins" if ratio > 1.0 else "Buy this fish — %d coins") % price
		add_fish_confirm_btn.disabled = not can_buy

func _avg_plant_health() -> float:
	var total := 0.0
	for k in TSData.PLANT_ORDER:
		total += float(active_record["plantHealth"].get(k, 0.85))
	return total / float(TSData.PLANT_ORDER.size())

func _confirm_add_fish() -> void:
	if active_record.is_empty():
		return
	var ti: int = add_fish_template_index
	var age: float = add_fish_age_slider.value if add_fish_age_slider != null else 30.0
	var sex_sel: int = add_fish_sex_opt.selected if add_fish_sex_opt != null else 0
	var sex_override: String = "M" if sex_sel == 1 else ("F" if sex_sel == 2 else "")
	var bought := TSModel.buy_fish(active_record, ti, age, sex_override)
	if not bool(bought.get("ok", false)):
		_set_msg("Fish shop: " + str(bought.get("reason", "Cannot buy this fish.")))
		_refresh_add_fish_preview()
		return
	active_world.sync_individuals(true)
	_tick_active(false)
	var st := TSModel.stocking_status(active_record)
	var label: String = str(add_fish_templates[ti].get("label", "Molly")) if ti < add_fish_templates.size() else "Molly"
	_set_msg("Bought %s at %d days (%s) for %d coins. Stocking %.1f / %.1f — %s." % [label, int(round(age)), TSModel.stage_for_age(age), int(bought.get("cost", 0)), float(st["load"]), float(st["capacity"]), str(st["label"])])
	if sound != null: sound.play("ui_click")
	_complete_mission("add")
	TSModel.daily_progress(active_record, "add")
	_daily_after_action()
	if add_fish_panel != null:
		add_fish_panel.visible = false
	_persist(true)

func _on_water_pct_selected(index: int) -> void:
	if index >= 0 and index < water_pct_ids.size():
		water_pct = float(water_pct_ids[index])

func _on_water_change_pressed() -> void:
	if active_record.is_empty():
		return
	TSModel.water_change(active_record, water_pct)
	if sound != null:
		sound.play("water_change")
	var reward := TSModel.add_care_xp(active_record, 18.0)
	if bool(reward["leveled_up"]) and sound != null:
		sound.play("level_up")
	_tick_active(false)
	var lvl_txt: String = " · LEVEL UP! Lv %d" % int(reward["level"]) if bool(reward["leveled_up"]) else ""
	_set_msg("Water change %.0f%%: NH₃ %.3f, NO₃ %.2f · +18 Care XP%s" % [water_pct, float(active_record["sim"]["nh3"]), float(active_record["sim"]["no3"]), lvl_txt])
	_complete_mission("water")
	TSModel.daily_progress(active_record, "water")
	_daily_after_action()
	_persist(true)

func _on_rehome_pressed() -> void:
	if active_record.is_empty():
		return
	_open_fish_chooser("rehome")

func _on_remove_fish_pressed() -> void:
	if active_record.is_empty():
		return
	_open_fish_chooser("remove")

func _on_light_pressed() -> void:
	if active_record.is_empty():
		return
	wake()
	var sim: Dictionary = active_record["sim"]
	sim["light"] = not bool(sim["light"])
	active_world.apply_lighting(sim)
	_update_power_buttons()
	_update_equip_info()
	_tick_active(false)
	_persist(true)

func _on_filter_pressed() -> void:
	if active_record.is_empty():
		return
	wake()
	var sim: Dictionary = active_record["sim"]
	sim["filter"] = not bool(sim["filter"])
	if active_world != null:
		active_world.set_filter_flow(bool(sim["filter"]))
	_update_power_buttons()
	if not sim["filter"]:
		_set_msg("Filter OFF — ammonia will climb. Turn it back on!")
	_tick_active(false)
	_persist(true)

func _on_air_pressed() -> void:
	if active_record.is_empty():
		return
	wake()
	var sim: Dictionary = active_record["sim"]
	sim["air"] = not bool(sim["air"])
	_update_power_buttons()
	_tick_active(false)
	_persist(true)

func _on_co2_pressed() -> void:
	if active_record.is_empty():
		return
	wake()
	var sim: Dictionary = active_record["sim"]
	if sim["co2System"] == "none":
		_set_msg("No CO₂ system installed — choose one in Tank setup.")
		return
	sim["co2On"] = not bool(sim["co2On"])
	_update_power_buttons()
	if active_world != null:
		active_world.set_co2_active(bool(sim["co2On"]) and str(sim["co2System"]) != "none")
	if sim["co2On"]:
		_set_msg("CO₂ injection ON — high-tech plants respond over the next minute. Watch O₂ if the aerator is off.")
	else:
		_set_msg("CO₂ OFF — plants return to ambient CO₂.")
	_tick_active(false)
	_persist(true)

func _on_fert_pressed() -> void:
	if active_record.is_empty():
		return
	wake()
	TSModel.dose_liquid_fertilizer(active_record)
	TSModel.daily_progress(active_record, "dose")
	_daily_after_action()
	var rw := TSModel.add_care_xp(active_record, 8.0)
	_set_msg("Liquid fertilizer dosed — nutrients up · +8 Care XP%s" % (" · LEVEL UP!" if bool(rw["leveled_up"]) else ""))
	_tick_active(false)
	_persist(true)

func _on_screen_pressed() -> void:
	set_screen(not screen_mode)

func _on_setup_selected(index: int, field: String) -> void:
	if active_record.is_empty():
		return
	wake()
	var ids: Array = setup_ids.get(field, [])
	if index < 0 or index >= ids.size():
		return
	var val: String = str(ids[index])
	var sim: Dictionary = active_record["sim"]
	match field:
		"substrate":
			sim["substrate"] = val
			active_world.set_substrate(val)
			_set_msg("Substrate: %s." % str(TSData.SUBSTRATES.get(val, {}).get("label", val)))
			_tick_active(false)
			_update_equip_info()
			_persist(true)
		"filter":
			sim["filterType"] = val
			active_world.set_filter(val)
			var fdef: Dictionary = TSData.FILTERS.get(val, {})
			_set_msg("%s installed — %d L/h, bio %d%%. Watch NH₃/NO₂ respond over the next few seconds." % [
				str(fdef.get("label", val)), int(fdef.get("flow", 0)),
				int(round(float(fdef.get("bio", 0.0)) * 100.0))])
			_update_equip_info()
			_tick_active(false)
			_persist(true)
		"co2System":
			sim["co2System"] = val
			if val == "none":
				sim["co2On"] = false
			active_world.set_co2_system(val)
			active_world.set_co2_active(bool(sim["co2On"]) and val != "none")
			if val == "none":
				_set_msg("CO₂ system removed.")
			else:
				var cdef: Dictionary = TSData.CO2_SYSTEMS.get(val, {})
				_set_msg("%s installed — press the CO₂ power button to start injection (target %d ppm)." % [
					str(cdef.get("label", val)), int(cdef.get("target", 0))])
			_update_power_buttons()
			_update_equip_info()
			_tick_active(false)
			_persist(true)
		"lightModel":
			sim["lightModel"] = val
			active_world.apply_lighting(sim)
			var ldef: Dictionary = TSData.LIGHTS.get(val, {})
			_set_msg("%s installed — %d W, dimmer %d%%. Tank lighting and plant spectrum updated." % [
				str(ldef.get("label", val)), int(ldef.get("powerW", 0)),
				int(round(float(sim["lightDim"])))])
			_update_equip_info()
			_tick_active(false)
			_persist(true)

func _on_dimmer_changed(value: float) -> void:
	if active_record.is_empty():
		return
	var sim: Dictionary = active_record["sim"]
	sim["lightDim"] = clampf(value, 0.0, 100.0)
	if dim_value_label != null:
		dim_value_label.text = "%d%%" % int(round(float(sim["lightDim"])))
	if active_world != null:
		active_world.apply_lighting(sim)
	_update_equip_info()
	_tick_active(false)
	_persist(true)

func _on_tank_selected(index: int) -> void:
	if index < 0 or index >= tank_select_ids.size():
		return
	wake()
	_switch_active_tank(str(tank_select_ids[index]))

# ------------------------------------------------------------------ plant care

func _ensure_care_factors() -> void:
	if active_record.is_empty():
		return
	if plant_factors.is_empty():
		_tick_active(false)

func _toggle_care() -> void:
	if active_record.is_empty():
		return
	if care_open:
		_close_care()
	else:
		wake()
		care_open = true
		care_panel.visible = true
		_render_care_panel()
		_layout_ui.call_deferred()

func _close_care() -> void:
	care_open = false
	if care_panel != null:
		care_panel.visible = false
	if btn_plants != null:
		btn_plants.button_pressed = false

func _render_care_panel() -> void:
	if care_panel == null or active_record.is_empty():
		return
	_ensure_care_factors()
	for child in care_list_vbox.get_children():
		child.queue_free()
	var report := TSModel.care_report(active_record, plant_factors)
	if report["items"].is_empty():
		var ok_label := Label.new()
		ok_label.text = "All 10 plant species are happy. Keep light, CO₂ and nutrients steady."
		ok_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		ok_label.add_theme_font_size_override("font_size", 12)
		ok_label.add_theme_color_override("font_color", GOOD_COLOR)
		care_list_vbox.add_child(ok_label)
	else:
		for item in report["items"]:
			var v := VBoxContainer.new()
			v.add_theme_constant_override("separation", 2)
			var head := HBoxContainer.new()
			var name_l := Label.new()
			name_l.text = str(item["label"])
			name_l.add_theme_font_size_override("font_size", 12)
			name_l.add_theme_color_override("font_color", STD_COLOR)
			head.add_child(name_l)
			var sp := Control.new()
			sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			head.add_child(sp)
			var pct := Label.new()
			pct.text = "%d%%" % int(round(float(item["health"]) * 100.0))
			pct.add_theme_font_size_override("font_size", 12)
			pct.add_theme_color_override("font_color", WARN_COLOR)
			head.add_child(pct)
			v.add_child(head)
			var reason_l := Label.new()
			reason_l.text = " · ".join(item["reasons"])
			reason_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			reason_l.add_theme_font_size_override("font_size", 11)
			reason_l.add_theme_color_override("font_color", MUTED_COLOR)
			v.add_child(reason_l)
			var fix_l := Label.new()
			fix_l.text = "→ " + " · ".join(item["fixes"])
			fix_l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			fix_l.add_theme_font_size_override("font_size", 11)
			fix_l.add_theme_color_override("font_color", ACCENT_COLOR)
			v.add_child(fix_l)
			care_list_vbox.add_child(v)
			var sep := HSeparator.new()
			sep.modulate = Color(0.55, 0.86, 1.0, 0.15)
			care_list_vbox.add_child(sep)
	var sim: Dictionary = active_record["sim"]
	var b_fert: Button = care_buttons.get("fert")
	var b_root: Button = care_buttons.get("root")
	var b_co2: Button = care_buttons.get("co2")
	var b_light: Button = care_buttons.get("light")
	if b_fert != null:
		b_fert.text = "Liquid fertilizer (%d%%)" % int(round(float(sim["fert"]) * 100.0))
	if b_root != null:
		b_root.text = "Root tabs (%d%%)" % int(round(float(sim["rootTabs"]) * 100.0))
	if b_co2 != null:
		if sim["co2System"] == "none":
			b_co2.text = "CO₂: no system"
			b_co2.disabled = true
			_set_button_on(b_co2, false)
		elif sim["co2On"]:
			b_co2.text = "CO₂ ON"
			b_co2.disabled = true
			_set_button_on(b_co2, true)
		else:
			b_co2.text = "Turn CO₂ ON"
			b_co2.disabled = false
			_set_button_on(b_co2, false)
	if b_light != null:
		if not sim["light"]:
			b_light.text = "Turn Light ON"
			b_light.disabled = false
			_set_button_on(b_light, false)
		elif float(sim["lightDim"]) < 100.0:
			b_light.text = "Light 100%"
			b_light.disabled = false
			_set_button_on(b_light, true)
		else:
			b_light.text = "Light MAX"
			b_light.disabled = true
			_set_button_on(b_light, true)
	_scale_ui_fonts(care_list_vbox)

func _on_care_fert() -> void:
	if active_record.is_empty():
		return
	wake()
	TSModel.dose_liquid_fertilizer(active_record)
	TSModel.daily_progress(active_record, "dose")
	_daily_after_action()
	var rw := TSModel.add_care_xp(active_record, 8.0)
	_set_msg("Liquid fertilizer dosed — nutrients up · +8 Care XP%s" % (" · LEVEL UP!" if bool(rw["leveled_up"]) else ""))
	_tick_active(false)
	_persist(true)

func _on_care_root() -> void:
	if active_record.is_empty():
		return
	wake()
	TSModel.add_root_tabs(active_record)
	TSModel.daily_progress(active_record, "dose")
	_daily_after_action()
	var rw := TSModel.add_care_xp(active_record, 8.0)
	_set_msg("Root tabs pushed under the root feeders — nutrients up · +8 Care XP%s" % (" · LEVEL UP!" if bool(rw["leveled_up"]) else ""))
	_tick_active(false)
	_persist(true)

func _on_care_co2() -> void:
	wake()
	if active_record.is_empty():
		return
	if active_record["sim"]["co2System"] != "none":
		_on_co2_pressed()

func _on_care_light() -> void:
	wake()
	if active_record.is_empty():
		return
	var sim: Dictionary = active_record["sim"]
	if not sim["light"]:
		sim["light"] = true
	elif float(sim["lightDim"]) < 100.0:
		sim["lightDim"] = 100.0
	else:
		return
	if dim_slider != null:
		dim_slider.set_value_no_signal(float(sim["lightDim"]))
	if dim_value_label != null:
		dim_value_label.text = "%d%%" % int(round(float(sim["lightDim"])))
	active_world.apply_lighting(sim)
	_update_power_buttons()
	_update_equip_info()
	_tick_active(false)
	_persist(true)

# ------------------------------------------------------------------ tank modes / camera input

func wake() -> void:
	last_active_ms = Time.get_ticks_msec()
	if screen_mode:
		set_screen(false)

func set_screen(on: bool) -> void:
	if on and library_open:
		_close_library()
	if on and care_open:
		_close_care()
	if on:
		_release_focus()
	screen_mode = on
	last_active_ms = Time.get_ticks_msec()
	if hud_root != null:
		hud_root.visible = not on
	if wake_label != null:
		wake_label.visible = on
	if zoom_hbox != null:
		zoom_hbox.visible = not on
	_update_power_buttons()

func _toggle_fullscreen() -> void:
	var mode := DisplayServer.window_get_mode()
	if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)

func _zoom_by(factor: float) -> void:
	dist = clampf(dist * factor, min_dist, max_dist)

func _pair_distance() -> float:
	if touches.size() < 2:
		return 0.0
	var vals := touches.values()
	var a: Vector2 = vals[0]
	var b: Vector2 = vals[1]
	return a.distance_to(b)

func _unhandled_input(event: InputEvent) -> void:
	if screen_mode:
		if event is InputEventMouseButton and event.pressed:
			wake()
		elif event is InputEventScreenTouch and event.pressed:
			wake()
		return
	if editor_active:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_editor_press(event.position)
			else:
				_editor_release_drag()
			return
		elif event is InputEventMouseMotion and not editor_drag_id.is_empty():
			_editor_drag_to(event.position)
			return
		elif event is InputEventScreenTouch:
			if event.pressed:
				_editor_press(event.position)
			else:
				_editor_release_drag()
			return
		elif event is InputEventScreenDrag and not editor_drag_id.is_empty():
			_editor_drag_to(event.position)
			return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				dragging = true
				auto_orbit = false
				_tap_candidate = true
				_tap_pos = event.position
				_tap_moved = false
				wake()
			else:
				dragging = false
				if _tap_candidate and not _tap_moved:
					_pick_fish_at(event.position)
				_tap_candidate = false
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_UP:
			wake()
			_zoom_by(0.9)
		elif event.pressed and event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			wake()
			_zoom_by(1.1)
	elif event is InputEventMouseMotion:
		if dragging:
			if event.position.distance_to(_tap_pos) > 8.0:
				_tap_moved = true
			yaw -= event.relative.x * 0.005
			pitch = clampf(pitch + event.relative.y * 0.003, 0.05, 1.1)
			wake()
	elif event is InputEventScreenTouch:
		if event.pressed:
			touches[int(event.index)] = event.position
			if touches.size() == 1:
				_tap_candidate = true
				_tap_pos = event.position
				_tap_moved = false
			else:
				_tap_candidate = false
			auto_orbit = false
			wake()
			if touches.size() == 2:
				pinch_dist = _pair_distance()
		else:
			touches.erase(int(event.index))
			if _tap_candidate and not _tap_moved and touches.is_empty():
				_pick_fish_at(event.position)
			_tap_candidate = false
			pinch_dist = 0.0
	elif event is InputEventScreenDrag:
		if touches.has(int(event.index)):
			touches[int(event.index)] = event.position
			if event.position.distance_to(_tap_pos) > 10.0:
				_tap_moved = true
			if touches.size() >= 2:
				var nd := _pair_distance()
				if pinch_dist > 0.0 and nd > 0.0:
					_zoom_by(pinch_dist / nd)
				pinch_dist = nd
				wake()
			else:
				yaw -= event.relative.x * 0.005
				pitch = clampf(pitch + event.relative.y * 0.003, 0.05, 1.1)
				wake()
		else:
			touches[int(event.index)] = event.position
	elif event is InputEventMagnifyGesture:
		_zoom_by(1.0 / maxf(0.1, event.factor))

func _unhandled_key_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var key := event as InputEventKey
	if not key.pressed or key.echo:
		return
	if library_open:
		if key.keycode == KEY_ESCAPE:
			_close_library()
		wake()
		return
	if screen_mode:
		if key.keycode == KEY_F:
			_toggle_fullscreen()
		set_screen(false)
		wake()
		return
	if key.keycode == KEY_F:
		_toggle_fullscreen()
	elif key.keycode == KEY_S:
		set_screen(not screen_mode)
		return
	elif key.keycode == KEY_ESCAPE and care_open:
		_close_care()
	wake()

func _on_viewport_resized() -> void:
	if active_world != null:
		fit_dist = _compute_fit(TSData.dims(str(active_record["presetId"])))
		min_dist = fit_dist * 0.28
		max_dist = fit_dist * 1.65
		dist = clampf(dist, min_dist, max_dist)
	_layout_ui.call_deferred()

func _release_focus() -> void:
	var vp := get_viewport()
	if vp != null:
		vp.gui_release_focus()

func _process(delta: float) -> void:
	delta = minf(delta, 0.05)
	clock_time += delta
	var now := Time.get_ticks_msec()
	if not screen_mode and not library_open and not photo_mode and now - last_active_ms > 60000:
		set_screen(true)
	if screen_mode:
		yaw += delta * 0.12
	elif auto_orbit:
		yaw += delta * 0.04
	var cy := pitch
	var cd := dist
	if screen_mode:
		cy = 0.35 + sin(clock_time * 0.18) * 0.25
		cd = fit_dist * (0.94 + sin(clock_time * 0.10) * 0.06)
	camera.position = Vector3(sin(yaw) * cos(cy) * cd, sin(cy) * cd + 0.35, cos(yaw) * cos(cy) * cd)
	camera.look_at(Vector3.ZERO, Vector3.UP)

	if library_open or photo_mode:
		last_tick_ms = now
	elif active_world != null and now - last_tick_ms >= 1000:
		last_tick_ms = now
		_tick_active(true)

	if _capture_path != "" and not _captured and clock_time >= _capture_after:
		_captured = true
		_save_capture()

func _save_capture() -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img != null:
		var err := img.save_png(_capture_path)
		print("[godot] capture saved: %s err=%d size=%s" % [_capture_path, err, str(img.get_size())])
	else:
		print("[godot] capture failed")
	get_tree().quit()

func _apply_ui_state() -> void:
	match _ui_state:
		"library":
			_open_library()
		"care":
			_toggle_care()
		"newtank":
			_open_library()
			_toggle_new_tank_form()
		"screen":
			set_screen(true)
		"photo":
			_open_photo_mode()
			_take_photo.call_deferred()
		"fishshop":
			active_record["sim"]["coins"] = maxi(150, int(active_record["sim"].get("coins", 0)))
			_on_add_fish_pressed()
		"ornaments":
			active_record["sim"]["coins"] = maxi(300, int(active_record["sim"].get("coins", 0)))
			_open_ornament_shop()
		"ornamentdemo":
			active_record["sim"]["ownedOrnaments"] = TSData.ORNAMENT_ORDER.duplicate()
			active_record["customLayout"] = [
				{"id": "demo_amphora", "kind": "ornament", "type": "amphora", "x": -1.05, "z": 0.32, "yaw": 0.45, "scale": 0.78, "seed": 137},
				{"id": "demo_lantern", "kind": "ornament", "type": "lantern", "x": -0.42, "z": 0.08, "yaw": -0.3, "scale": 0.72, "seed": 142},
				{"id": "demo_bridge", "kind": "ornament", "type": "bridge", "x": 0.34, "z": 0.25, "yaw": 0.35, "scale": 0.74, "seed": 149},
				{"id": "demo_crystal", "kind": "ornament", "type": "crystal", "x": 1.0, "z": 0.12, "yaw": 0.2, "scale": 0.70, "seed": 153},
				{"id": "demo_chest", "kind": "ornament", "type": "chest", "x": 0.55, "z": -0.55, "yaw": -0.55, "scale": 0.66, "seed": 157}
			]
			active_world.rebuild_custom_aquascape()
		"tools":
			_toggle_focus_tools.call_deferred()
		"orders":
			_open_orders_panel()
		"daily":
			_open_daily_panel()
		"journal":
			_open_journal_panel()
		"breed":
			_open_breed_panel()
		"fishcard":
			for qi in active_record.get("individuals", []):
				if qi is Dictionary and bool(qi.get("alive", true)):
					_open_fish_card(str(qi.get("id", "")))
					break
		"photomode":
			_open_photo_mode.call_deferred()
		"editordemo":
			active_record["sim"]["ownedOrnaments"] = TSData.ORNAMENT_ORDER.duplicate()
			active_record["customLayout"] = [
				{"id": "demo_amphora", "kind": "ornament", "type": "amphora", "x": -1.05, "z": 0.32, "yaw": 0.45, "scale": 0.78, "seed": 137},
				{"id": "demo_lantern", "kind": "ornament", "type": "lantern", "x": -0.42, "z": 0.08, "yaw": -0.3, "scale": 0.72, "seed": 142},
				{"id": "demo_bridge", "kind": "ornament", "type": "bridge", "x": 0.34, "z": 0.25, "yaw": 0.35, "scale": 0.74, "seed": 149},
				{"id": "demo_crystal", "kind": "ornament", "type": "crystal", "x": 1.0, "z": 0.12, "yaw": 0.2, "scale": 0.70, "seed": 153},
				{"id": "demo_chest", "kind": "ornament", "type": "chest", "x": 0.55, "z": -0.55, "yaw": -0.55, "scale": 0.66, "seed": 157}
			]
			active_world.rebuild_custom_aquascape()
			_open_editor.call_deferred()
		"ornamentphoto":
			active_record["sim"]["ownedOrnaments"] = TSData.ORNAMENT_ORDER.duplicate()
			active_record["customLayout"] = [
				{"id": "demo_amphora", "kind": "ornament", "type": "amphora", "x": -1.05, "z": 0.32, "yaw": 0.45, "scale": 0.78, "seed": 137},
				{"id": "demo_lantern", "kind": "ornament", "type": "lantern", "x": -0.42, "z": 0.08, "yaw": -0.3, "scale": 0.72, "seed": 142},
				{"id": "demo_bridge", "kind": "ornament", "type": "bridge", "x": 0.34, "z": 0.25, "yaw": 0.35, "scale": 0.74, "seed": 149},
				{"id": "demo_crystal", "kind": "ornament", "type": "crystal", "x": 1.0, "z": 0.12, "yaw": 0.2, "scale": 0.70, "seed": 153},
				{"id": "demo_chest", "kind": "ornament", "type": "chest", "x": 0.55, "z": -0.55, "yaw": -0.55, "scale": 0.66, "seed": 157}
			]
			active_world.rebuild_custom_aquascape()
			_open_photo_mode.call_deferred()

# ------------------------------------------------------------------ UI helpers / theme

func _sb(bg: Color, border: Color, radius := 8, bw := 1, margin := Vector4(8, 8, 5, 5)) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.set_corner_radius_all(radius)
	s.content_margin_left = margin.x
	s.content_margin_right = margin.y
	s.content_margin_top = margin.z
	s.content_margin_bottom = margin.w
	return s

func _make_label(text: String, size := 12, color := STD_COLOR) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _small_button(text: String) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size.y = 25
	b.add_theme_font_size_override("font_size", 11)
	return b

func _build_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 12
	t.set_color("font_color", "Label", STD_COLOR)
	var b_normal := _sb(Color(0.043, 0.208, 0.278, 0.95), Color(0.47, 0.86, 1.0, 0.35), 7, 1, Vector4(8, 8, 4, 4))
	var b_hover := _sb(Color(0.060, 0.280, 0.360, 0.98), Color(0.60, 0.92, 1.0, 0.55), 7, 1, Vector4(8, 8, 4, 4))
	var b_pressed := _sb(Color(0.075, 0.380, 0.500, 1.0), Color(0.60, 0.92, 1.0, 0.65), 7, 1, Vector4(8, 8, 4, 4))
	var b_disabled := _sb(Color(0.035, 0.12, 0.16, 0.6), Color(0.4, 0.7, 0.8, 0.18), 7, 1, Vector4(8, 8, 4, 4))
	var b_focus := _sb(Color(0, 0, 0, 0), Color(0.62, 0.92, 1.0, 0.7), 7, 1, Vector4(8, 8, 4, 4))
	for type_name in ["Button", "OptionButton"]:
		t.set_stylebox("normal", type_name, b_normal)
		t.set_stylebox("hover", type_name, b_hover)
		t.set_stylebox("pressed", type_name, b_pressed)
		t.set_stylebox("disabled", type_name, b_disabled)
		t.set_stylebox("focus", type_name, b_focus)
		t.set_color("font_color", type_name, Color(0.79, 0.945, 1.0))
		t.set_color("font_hover_color", type_name, Color(0.92, 0.98, 1.0))
		t.set_color("font_pressed_color", type_name, Color(0.92, 0.98, 1.0))
		t.set_color("font_focus_color", type_name, Color(0.92, 0.98, 1.0))
		t.set_color("font_disabled_color", type_name, Color(0.50, 0.70, 0.78, 0.5))
	t.set_color("font_color", "Button", Color(0.79, 0.945, 1.0))
	t.set_stylebox("normal", "LineEdit", _sb(Color(0.043, 0.208, 0.278, 0.95), Color(0.47, 0.86, 1.0, 0.35), 6, 1, Vector4(7, 7, 4, 4)))
	t.set_stylebox("focus", "LineEdit", _sb(Color(0.043, 0.208, 0.278, 0.95), Color(0.62, 0.92, 1.0, 0.8), 6, 1, Vector4(7, 7, 4, 4)))
	t.set_color("font_color", "LineEdit", Color(0.84, 0.965, 1.0))
	t.set_color("font_placeholder_color", "LineEdit", Color(0.55, 0.72, 0.8, 0.6))
	t.set_color("caret_color", "LineEdit", ACCENT_COLOR)
	t.set_stylebox("normal", "TextEdit", _sb(Color(0.03, 0.13, 0.18, 0.95), Color(0.47, 0.86, 1.0, 0.35), 6, 1, Vector4(7, 7, 5, 5)))
	t.set_stylebox("focus", "TextEdit", _sb(Color(0.03, 0.13, 0.18, 0.95), Color(0.62, 0.92, 1.0, 0.8), 6, 1, Vector4(7, 7, 5, 5)))
	t.set_color("font_color", "TextEdit", Color(0.84, 0.965, 1.0))
	t.set_stylebox("panel", "PanelContainer", _sb(Color(0.016, 0.078, 0.11, 0.84), Color(0.47, 0.86, 1.0, 0.28), 12, 1, Vector4(12, 12, 8, 8)))
	t.set_stylebox("panel", "PopupMenu", _sb(Color(0.02, 0.10, 0.14, 0.98), Color(0.47, 0.86, 1.0, 0.35), 6, 1, Vector4(6, 6, 6, 6)))
	t.set_color("font_color", "PopupMenu", STD_COLOR)
	t.set_color("font_hover_color", "PopupMenu", Color.WHITE)
	t.set_constant("separation", "VBoxContainer", 3)
	t.set_constant("separation", "HBoxContainer", 4)
	return t

func _setup_ui() -> void:
	mobile_ui = OS.get_name() == "Android"
	ui_scale = 1.55 if mobile_ui else 1.0
	theme_res = _build_theme()
	if mobile_ui:
		theme_res.default_base_scale = 1.22
		theme_res.default_font_size = 14
	btn_on_style = _sb(Color(0.055, 0.42, 0.54, 1.0), Color(0.55, 0.90, 1.0, 0.6), 7, 1, Vector4(8, 8, 4, 4))
	btn_flat_style = _sb(Color(0, 0, 0, 0), Color(0, 0, 0, 0), 4, 0, Vector4(4, 4, 1, 1))
	btn_flat_hover = _sb(Color(0.47, 0.86, 1.0, 0.12), Color(0, 0, 0, 0), 4, 0, Vector4(4, 4, 1, 1))
	ui_layer = CanvasLayer.new()
	ui_layer.layer = 10
	add_child(ui_layer)
	ui_root = Control.new()
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.theme = theme_res
	ui_layer.add_child(ui_root)
	hud_root = Control.new()
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(hud_root)
	_build_title()
	_build_stats_panel()
	_build_setup_panel()
	_build_care_panel()
	_build_fish_chooser()
	_build_missions_panel()
	_build_focus_ui()
	_build_care_level_overlay()
	_build_zoom_controls()
	_build_wake_label()
	_build_library_overlay()
	_scale_ui_fonts(self)
	_hook_button_sounds(hud_root)

func _scale_ui_fonts(node: Node) -> void:
	if ui_scale <= 1.001:
		return
	if node is Control and not node.has_meta("_ts_font_scaled"):
		var fs: int = int((node as Control).get_theme_font_size("font_size"))
		if fs > 0:
			(node as Control).add_theme_font_size_override("font_size", int(round(float(fs) * ui_scale)))
		node.set_meta("_ts_font_scaled", true)
	for child in node.get_children():
		_scale_ui_fonts(child)

func _hook_button_sounds(node: Node) -> void:
	for child in node.get_children():
		if child is BaseButton:
			(child as BaseButton).pressed.connect(_play_ui_click)
		_hook_button_sounds(child)

func _play_ui_click() -> void:
	if sound != null:
		sound.play("ui_click")

func _build_title() -> void:
	title_block = VBoxContainer.new()
	title_block.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_block.position = Vector2(16, 10)
	title_block.add_theme_constant_override("separation", 2)
	hud_root.add_child(title_block)
	var top_row := HBoxContainer.new()
	top_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_row.add_theme_constant_override("separation", 8)
	title_block.add_child(top_row)
	var logo := _make_label("TankSim", 22, Color(0.875, 0.965, 1.0))
	top_row.add_child(logo)
	title_tank_label = _make_label("", 14, Color(0.875, 0.965, 1.0, 0.72))
	title_tank_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_row.add_child(title_tank_label)
	var tools := HBoxContainer.new()
	tools.add_theme_constant_override("separation", 6)
	title_tools_box = tools
	title_block.add_child(tools)
	tank_select = OptionButton.new()
	tank_select.custom_minimum_size = Vector2(230, 28)
	tank_select.fit_to_longest_item = false
	tank_select.clip_text = true
	tank_select.add_theme_font_size_override("font_size", 12)
	tank_select.item_selected.connect(_on_tank_selected)
	tools.add_child(tank_select)
	focus_tools_btn = Button.new()
	focus_tools_btn.text = "Tools ▾"
	focus_tools_btn.tooltip_text = "Buka semua alat, toko, pengaturan, dan mode tampilan"
	focus_tools_btn.custom_minimum_size = Vector2(78, 28)
	focus_tools_btn.add_theme_font_size_override("font_size", 12)
	focus_tools_btn.pressed.connect(_toggle_focus_tools)
	tools.add_child(focus_tools_btn)
	btn_my_tanks = Button.new()
	btn_my_tanks.text = "My Tanks"
	btn_my_tanks.custom_minimum_size = Vector2(84, 28)
	btn_my_tanks.add_theme_font_size_override("font_size", 12)
	btn_my_tanks.pressed.connect(_on_my_tanks_pressed)
	tools.add_child(btn_my_tanks)
	var btn_gfx := Button.new()
	btn_gfx.text = "Graphics"
	btn_gfx.custom_minimum_size = Vector2(76, 28)
	btn_gfx.add_theme_font_size_override("font_size", 12)
	btn_gfx.pressed.connect(_open_graphics_settings)
	tools.add_child(btn_gfx)
	var btn_missions := Button.new()
	btn_missions.text = "Missions"
	btn_missions.custom_minimum_size = Vector2(80, 28)
	btn_missions.add_theme_font_size_override("font_size", 12)
	btn_missions.pressed.connect(_toggle_missions_panel)
	tools.add_child(btn_missions)
	var btn_breed := Button.new()
	btn_breed.text = "Breed"
	btn_breed.custom_minimum_size = Vector2(68, 28)
	btn_breed.add_theme_font_size_override("font_size", 12)
	btn_breed.pressed.connect(_open_breed_panel)
	tools.add_child(btn_breed)
	btn_editor = Button.new()
	btn_editor.text = "Editor"
	btn_editor.custom_minimum_size = Vector2(68, 28)
	btn_editor.add_theme_font_size_override("font_size", 12)
	btn_editor.pressed.connect(_open_editor)
	tools.add_child(btn_editor)
	var btn_daily := Button.new()
	btn_daily.text = "Daily"
	btn_daily.custom_minimum_size = Vector2(62, 28)
	btn_daily.add_theme_font_size_override("font_size", 12)
	btn_daily.pressed.connect(_open_daily_panel)
	tools.add_child(btn_daily)
	var btn_photo := Button.new()
	btn_photo.text = "Photo"
	btn_photo.custom_minimum_size = Vector2(64, 28)
	btn_photo.add_theme_font_size_override("font_size", 12)
	btn_photo.pressed.connect(_open_photo_mode)
	tools.add_child(btn_photo)
	var btn_journal := Button.new()
	btn_journal.text = "Journal"
	btn_journal.custom_minimum_size = Vector2(72, 28)
	btn_journal.add_theme_font_size_override("font_size", 12)
	btn_journal.pressed.connect(_open_journal_panel)
	tools.add_child(btn_journal)
	btn_orders = Button.new()
	btn_orders.text = "Orders"
	btn_orders.custom_minimum_size = Vector2(68, 28)
	btn_orders.add_theme_font_size_override("font_size", 12)
	btn_orders.pressed.connect(_open_orders_panel)
	tools.add_child(btn_orders)
	var btn_decor := Button.new()
	btn_decor.text = "Decor"
	btn_decor.custom_minimum_size = Vector2(62, 28)
	btn_decor.add_theme_font_size_override("font_size", 12)
	btn_decor.pressed.connect(_open_ornament_shop)
	tools.add_child(btn_decor)
	title_full_buttons = [btn_my_tanks, btn_gfx, btn_missions, btn_breed, btn_editor, btn_daily, btn_photo, btn_journal, btn_orders, btn_decor]
	title_help_label = _make_label("Drag to look · Scroll / pinch or ± to zoom · F fullscreen · S screensaver · idle 60s auto-hides", 11, MUTED_COLOR)
	title_help_label.modulate.a = 0.85
	title_block.add_child(title_help_label)

func _add_stat_row(parent: VBoxContainer, key: String, label: String, initial: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	row.custom_minimum_size.y = 17
	parent.add_child(row)
	var l := _make_label(label, 10, MUTED_COLOR)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(l)
	var val := _make_label(initial, 11, STD_COLOR)
	val.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(val)
	stat_labels[key] = val

func _build_stats_panel() -> void:
	stats_panel = PanelContainer.new()
	stats_panel.position = Vector2(16, 84)
	stats_panel.custom_minimum_size = Vector2(390 if mobile_ui else 258, 0)
	hud_root.add_child(stats_panel)
	var rootv := VBoxContainer.new()
	rootv.add_theme_constant_override("separation", 2)
	stats_panel.add_child(rootv)
	var shead := HBoxContainer.new()
	rootv.add_child(shead)
	var stitle := _make_label("WATER & FISH  ⋮⋮", 11, Color(0.66, 0.89, 0.96))
	stitle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stitle.mouse_filter = Control.MOUSE_FILTER_STOP
	stitle.mouse_default_cursor_shape = Control.CURSOR_MOVE
	stitle.tooltip_text = "Drag to move this panel · tap − to collapse into the title bar"
	stitle.gui_input.connect(_on_drag_header_gui_input.bind(stats_panel))
	shead.add_child(stitle)
	stats_toggle_btn = Button.new()
	stats_toggle_btn.text = "▾"
	stats_toggle_btn.tooltip_text = "Collapse / expand panel"
	stats_toggle_btn.custom_minimum_size = Vector2(44, 34)
	stats_toggle_btn.add_theme_font_size_override("font_size", 17)
	stats_toggle_btn.add_theme_stylebox_override("normal", btn_flat_style)
	stats_toggle_btn.add_theme_stylebox_override("hover", btn_flat_hover)
	stats_toggle_btn.add_theme_stylebox_override("pressed", btn_flat_hover)
	stats_toggle_btn.pressed.connect(_toggle_stats_collapsed)
	shead.add_child(stats_toggle_btn)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	rootv.add_child(v)
	stats_body = v
	_add_stat_row(v, "temp", "Temp", "25.0°C")
	_add_stat_row(v, "ph", "pH", "7.00")
	_add_stat_row(v, "o2", "O₂", "7.6 mg/L")
	_add_stat_row(v, "co2", "CO₂", "3.0 ppm")
	_add_stat_row(v, "nh3", "NH₃", "0.00 ppm")
	_add_stat_row(v, "no2", "NO₂", "0.00 ppm")
	_add_stat_row(v, "no3", "NO₃", "5.0 ppm")
	var prow := HBoxContainer.new()
	prow.add_theme_constant_override("separation", 4)
	prow.custom_minimum_size.y = 20
	v.add_child(prow)
	btn_plants = Button.new()
	btn_plants.text = "Plants care"
	btn_plants.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn_plants.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_plants.custom_minimum_size.y = 20
	btn_plants.add_theme_font_size_override("font_size", 11)
	btn_plants.add_theme_color_override("font_color", Color(0.80, 0.94, 1.0))
	btn_plants.add_theme_stylebox_override("normal", btn_flat_style)
	btn_plants.add_theme_stylebox_override("hover", btn_flat_hover)
	btn_plants.add_theme_stylebox_override("pressed", btn_flat_hover)
	btn_plants.add_theme_stylebox_override("focus", btn_flat_style)
	btn_plants.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	btn_plants.pressed.connect(_toggle_care)
	prow.add_child(btn_plants)
	# The coloured status value ("needs care (3)") is also a flat button: on a
	# phone users naturally tap that value, not only the label at the left.
	val_plants = Button.new()
	val_plants.text = "growing"
	val_plants.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_plants.custom_minimum_size.y = 20
	val_plants.add_theme_font_size_override("font_size", 12)
	val_plants.add_theme_color_override("font_color", STD_COLOR)
	val_plants.add_theme_stylebox_override("normal", btn_flat_style)
	val_plants.add_theme_stylebox_override("hover", btn_flat_hover)
	val_plants.add_theme_stylebox_override("pressed", btn_flat_hover)
	val_plants.add_theme_stylebox_override("focus", btn_flat_style)
	val_plants.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	val_plants.pressed.connect(_toggle_care)
	prow.add_child(val_plants)
	stat_labels["plants"] = val_plants
	var frow := HBoxContainer.new()
	frow.add_theme_constant_override("separation", 4)
	frow.custom_minimum_size.y = 18
	v.add_child(frow)
	var fl := _make_label("Fish state", 11, MUTED_COLOR)
	fl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frow.add_child(fl)
	val_fish = _make_label("schooling", 12, STD_COLOR)
	frow.add_child(val_fish)
	stat_labels["fish"] = val_fish
	care_badge = _make_label("CARE Lv 1 · 0 XP", 11, Color(0.714, 1.0, 0.62))
	v.add_child(care_badge)
	care_bar = ProgressBar.new()
	care_bar.min_value = 0.0
	care_bar.max_value = 100.0
	care_bar.value = 0.0
	care_bar.show_percentage = false
	care_bar.custom_minimum_size.y = 8
	v.add_child(care_bar)
	nutrition_label = _make_label("Diet colour 0% · growth 0%", 10, MUTED_COLOR)
	v.add_child(nutrition_label)
	tank_grade_label = _make_label("TANK GRADE A · water/plants/fish", 10, Color(0.86, 0.96, 0.72))
	v.add_child(tank_grade_label)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	v.add_child(grid)
	var specs := [
		["feed", "Feed", _on_feed_pressed],
		["addfish", "Add fish", _on_add_fish_pressed],
		["time", "Time: 1m=1d", _on_time_pressed],
		["water", "Change water", _on_water_change_pressed],
		["rehome", "Rehome fish", _on_rehome_pressed],
		["remove", "Remove fish", _on_remove_fish_pressed],
		["light", "Light: ON", _on_light_pressed],
		["filter", "Filter: ON", _on_filter_pressed],
		["air", "Aerator: ON", _on_air_pressed],
		["co2", "CO₂: OFF", _on_co2_pressed],
		["fert", "Liquid fert", _on_fert_pressed],
		["screen", "Screensaver", _on_screen_pressed]
	]
	for spec in specs:
		var b := Button.new()
		var key: String = str(spec[0])
		b.text = ""
		b.tooltip_text = str(spec[1])
		if key == "time":
			b.text = "TIME\n" + str(TSData.TIME_SPEED_LABELS[time_scale_index])
			b.add_theme_font_size_override("font_size", 9)
		else:
			var icon_path: String = "res://assets/ui/action_icons/%s.png" % key
			if ResourceLoader.exists(icon_path):
				b.icon = load(icon_path)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size = Vector2(56, 54 if mobile_ui else 48)
		b.add_theme_font_size_override("font_size", 10)
		b.pressed.connect(spec[2] as Callable)
		grid.add_child(b)
		btn_power[str(spec[0])] = b
	msg_label = _make_label(TANK_DEFAULT_MSG, 10, MUTED_COLOR)
	msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg_label.custom_minimum_size = Vector2(0, 24)
	msg_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	msg_label.max_lines_visible = 2
	msg_label.clip_text = true
	v.add_child(msg_label)

func _labels_for_field(field: String, ids: Array) -> Array:
	var labels: Array = []
	for id_v in ids:
		var id: String = str(id_v)
		match field:
			"preset":
				labels.append(str(TSData.TANK_PRESETS.get(id, {}).get("label", id)))
			"substrate":
				labels.append(str(TSData.SUBSTRATES.get(id, {}).get("label", id)))
			"filter":
				labels.append(str(TSData.FILTERS.get(id, {}).get("label", id)))
			"co2":
				labels.append(str(TSData.CO2_SYSTEMS.get(id, {}).get("label", id)))
			"light":
				labels.append(str(TSData.LIGHTS.get(id, {}).get("label", id)))
			_:
				labels.append(id)
	return labels

func _fill_option(opt: OptionButton, ids: Array, labels: Array, current: String) -> void:
	opt.clear()
	for label in labels:
		opt.add_item(str(label))
	var cur := ids.find(current)
	if cur < 0:
		cur = 0
	if opt.item_count > 0:
		opt.select(cur)

func _opt_id(opt: OptionButton, ids: Array) -> String:
	var idx := opt.selected
	if idx < 0 or idx >= ids.size():
		if ids.is_empty():
			return ""
		return str(ids[0])
	return str(ids[idx])

func _build_setup_panel() -> void:
	setup_panel = PanelContainer.new()
	setup_panel.custom_minimum_size = Vector2(390 if mobile_ui else 258, 0)
	setup_panel.add_theme_stylebox_override("panel", _sb(Color(0.016, 0.078, 0.11, 0.84), Color(0.47, 0.86, 1.0, 0.28), 12, 1, Vector4(10, 10, 8, 8)))
	hud_root.add_child(setup_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 3)
	setup_panel.add_child(v)
	var shead := HBoxContainer.new()
	v.add_child(shead)
	var ttl := _make_label("TANK SETUP  ⋮⋮", 11, Color(0.66, 0.89, 0.96))
	ttl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ttl.mouse_filter = Control.MOUSE_FILTER_STOP
	ttl.mouse_default_cursor_shape = Control.CURSOR_MOVE
	ttl.tooltip_text = "Drag to move this panel · tap − to collapse into the title bar"
	ttl.gui_input.connect(_on_drag_header_gui_input.bind(setup_panel))
	shead.add_child(ttl)
	setup_toggle_btn = Button.new()
	setup_toggle_btn.text = "▾"
	setup_toggle_btn.tooltip_text = "Collapse / expand panel"
	setup_toggle_btn.custom_minimum_size = Vector2(44, 34)
	setup_toggle_btn.add_theme_font_size_override("font_size", 17)
	setup_toggle_btn.add_theme_stylebox_override("normal", btn_flat_style)
	setup_toggle_btn.add_theme_stylebox_override("hover", btn_flat_hover)
	setup_toggle_btn.add_theme_stylebox_override("pressed", btn_flat_hover)
	setup_toggle_btn.pressed.connect(_toggle_setup_collapsed)
	shead.add_child(setup_toggle_btn)
	# Header stays visible; only this content body collapses.
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 3)
	v.add_child(body)
	setup_body = body
	var fields := [
		["substrate", "Substrate", TSData.SUBSTRATE_ORDER],
		["filter", "Filter", TSData.FILTER_ORDER],
		["co2System", "CO₂ system", TSData.CO2_ORDER],
		["lightModel", "Light", TSData.LIGHT_ORDER]
	]
	for fdef in fields:
		var field: String = str(fdef[0])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		body.add_child(row)
		var l := _make_label(str(fdef[1]), 11, MUTED_COLOR)
		l.custom_minimum_size.x = 68
		row.add_child(l)
		var opt := OptionButton.new()
		opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		opt.custom_minimum_size.y = 24
		opt.fit_to_longest_item = false
		opt.clip_text = true
		opt.add_theme_font_size_override("font_size", 11)
		row.add_child(opt)
		var ids: Array = (fdef[2] as Array).duplicate()
		setup_ids[field] = ids
		setup_opts[field] = opt
		_fill_option(opt, ids, _labels_for_field(field, ids), "")
		opt.item_selected.connect(_on_setup_selected.bind(field))
	var dim_row := HBoxContainer.new()
	dim_row.add_theme_constant_override("separation", 5)
	body.add_child(dim_row)
	var dl := _make_label("Dimmer", 11, MUTED_COLOR)
	dl.custom_minimum_size.x = 50
	dim_row.add_child(dl)
	dim_slider = HSlider.new()
	dim_slider.min_value = 0.0
	dim_slider.max_value = 100.0
	dim_slider.step = 5.0
	dim_slider.value = 80.0
	dim_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dim_slider.custom_minimum_size.y = 20
	dim_row.add_child(dim_slider)
	dim_value_label = _make_label("80%", 11, Color(0.66, 0.89, 0.96))
	dim_value_label.custom_minimum_size.x = 36
	dim_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dim_row.add_child(dim_value_label)
	dim_slider.value_changed.connect(_on_dimmer_changed)
	var food_row := HBoxContainer.new()
	food_row.add_theme_constant_override("separation", 5)
	body.add_child(food_row)
	var flabel := _make_label("Food", 11, MUTED_COLOR)
	flabel.custom_minimum_size.x = 68
	food_row.add_child(flabel)
	food_opt = OptionButton.new()
	food_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	food_opt.custom_minimum_size.y = 24
	food_opt.fit_to_longest_item = false
	food_opt.clip_text = true
	food_opt.add_theme_font_size_override("font_size", 11)
	food_row.add_child(food_opt)
	food_ids = ["mix"]
	var food_labels: Array = ["Mixed variety"]
	for fk in TSData.FOOD_ORDER:
		food_ids.append(fk)
		food_labels.append(str(TSData.FOODS[fk]["label"]))
	_fill_option(food_opt, food_ids, food_labels, food_choice)
	food_opt.item_selected.connect(_on_food_selected)
	var wrow := HBoxContainer.new()
	wrow.add_theme_constant_override("separation", 5)
	body.add_child(wrow)
	var wl := _make_label("Water %", 11, MUTED_COLOR)
	wl.custom_minimum_size.x = 68
	wrow.add_child(wl)
	water_opt = OptionButton.new()
	water_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	water_opt.custom_minimum_size.y = 24
	water_opt.add_theme_font_size_override("font_size", 11)
	wrow.add_child(water_opt)
	var wlabels: Array = []
	for p in water_pct_ids:
		wlabels.append("%d%%" % int(p))
	_fill_option(water_opt, water_pct_ids, wlabels, "25")
	water_opt.select(1)
	water_opt.item_selected.connect(_on_water_pct_selected)
	var sep := HSeparator.new()
	sep.modulate = Color(0.55, 0.86, 1.0, 0.18)
	body.add_child(sep)
	equip_info_label = _make_label("", 10, MUTED_COLOR)
	equip_info_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	body.add_child(equip_info_label)

func _pick_fish_at(screen_pos: Vector2) -> void:
	if active_world == null or camera == null or active_record.is_empty():
		return
	var vp_size := get_viewport().get_visible_rect().size
	var max_r: float = maxf(30.0, minf(vp_size.x, vp_size.y) * 0.055)
	var best_id := ""
	var best_d := 1.0e9
	for f in active_world.fish_list:
		if f.node == null or f.individual_id.is_empty():
			continue
		var wp: Vector3 = f.node.global_position + Vector3(0.0, 0.04, 0.0)
		if camera.is_position_behind(wp):
			continue
		var sp: Vector2 = camera.unproject_position(wp)
		var d: float = sp.distance_to(screen_pos)
		if d <= max_r and d < best_d:
			best_d = d
			best_id = f.individual_id
	if not best_id.is_empty():
		_open_fish_card(best_id)

func _find_ind_by_id(ind_id: String) -> Dictionary:
	for ind in active_record.get("individuals", []):
		if ind is Dictionary and str(ind.get("id", "")) == ind_id:
			return ind
	return {}

func _ensure_fish_card() -> void:
	if fish_card != null:
		return
	fish_card = PanelContainer.new()
	fish_card.visible = false
	fish_card.mouse_filter = Control.MOUSE_FILTER_STOP
	fish_card.add_theme_stylebox_override("panel", _sb(Color(0.016, 0.078, 0.11, 0.98), Color(0.47, 0.86, 1.0, 0.55), 12, 1, Vector4(14, 14, 12, 12)))
	hud_root.add_child(fish_card)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	fish_card.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	fish_card_title = _make_label("FISH CARD", 15, Color(0.875, 0.965, 1.0))
	fish_card_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fish_card_title.mouse_filter = Control.MOUSE_FILTER_STOP
	fish_card_title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	fish_card_title.tooltip_text = "Drag to move this fish card"
	fish_card_title.gui_input.connect(_on_drag_header_gui_input.bind(fish_card))
	head.add_child(fish_card_title)
	var x := Button.new(); x.text = "Close"; x.custom_minimum_size = Vector2(60, 28); x.pressed.connect(_close_fish_card); head.add_child(x)
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 8)
	v.add_child(top)
	fish_card_thumb = TextureRect.new()
	fish_card_thumb.custom_minimum_size = Vector2(120, 80) if mobile_ui else Vector2(96, 64)
	fish_card_thumb.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fish_card_thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	top.add_child(fish_card_thumb)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(right)
	var nl := _make_label("Name", 10, MUTED_COLOR); right.add_child(nl)
	fish_card_name_edit = LineEdit.new()
	fish_card_name_edit.custom_minimum_size.y = 28
	fish_card_name_edit.max_length = 28
	fish_card_name_edit.placeholder_text = "Fish name"
	fish_card_name_edit.text_submitted.connect(func(_t): _rename_fish_from_card())
	right.add_child(fish_card_name_edit)
	var rename := Button.new(); rename.text = "Rename fish"; rename.custom_minimum_size.y = 28
	rename.pressed.connect(_rename_fish_from_card)
	right.add_child(rename)
	var pedigree := Button.new(); pedigree.text = "Pedigree"; pedigree.custom_minimum_size.y = 28
	pedigree.pressed.connect(_open_pedigree_for_card)
	right.add_child(pedigree)
	fish_card_treat_btn = Button.new(); fish_card_treat_btn.custom_minimum_size.y = 28
	fish_card_treat_btn.pressed.connect(_treat_fish_from_card)
	fish_card_treat_btn.visible = false
	right.add_child(fish_card_treat_btn)
	fish_card_info = _make_label("", 11, Color(0.82, 0.94, 0.96))
	fish_card_info.autowrap_mode = TextServer.AUTOWRAP_OFF
	fish_card_info.custom_minimum_size = Vector2(420 if mobile_ui else 300, 0)
	v.add_child(fish_card_info)
	var hint := _make_label("Tap another fish to inspect it.\nBubbles show hunger, illness, crowding or pregnancy.", 9, MUTED_COLOR)
	hint.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.add_child(hint)
	_scale_ui_fonts(fish_card)

func _open_fish_card(ind_id: String) -> void:
	if active_record.is_empty():
		return
	var ind := _find_ind_by_id(ind_id)
	if ind.is_empty():
		return
	_ensure_fish_card()
	fish_card_id = ind_id
	fish_card.size = Vector2(minf(480.0 if mobile_ui else 360.0, get_viewport().get_visible_rect().size.x - 24.0), 0.0)
	fish_card.reset_size()
	fish_card.size = fish_card.get_combined_minimum_size()
	var vp := get_viewport().get_visible_rect().size
	var actual: Vector2 = fish_card.size
	fish_card.position = Vector2(maxf(4.0, (vp.x - actual.x) * 0.5), maxf(4.0, (vp.y - actual.y) * 0.5))
	fish_card.visible = true
	_refresh_fish_card(true)
	TSModel.guide_flag(active_record, "fishcard")
	_check_guide_now()
	wake()

func _close_fish_card() -> void:
	fish_card_id = ""
	if fish_card != null:
		fish_card.visible = false
	_refresh_guide_card()

func _refresh_fish_card(force_name := false) -> void:
	if fish_card == null or not fish_card.visible or fish_card_id.is_empty():
		return
	var ind := _find_ind_by_id(fish_card_id)
	if ind.is_empty():
		_close_fish_card()
		return
	var fname: String = str(ind.get("name", "Molly"))
	fish_card_title.text = "FISH CARD  ·  " + fname
	if fish_card_name_edit != null and (force_name or not fish_card_name_edit.has_focus()):
		fish_card_name_edit.text = fname
	var icon_path: String = "res://assets/ui/fish_icons/fish_%02d.png" % (int(ind.get("template", 0)) + 1)
	if fish_card_thumb != null and ResourceLoader.exists(icon_path):
		fish_card_thumb.texture = load(icon_path)
	if fish_card_info == null:
		return
	var parents: Array = ind.get("parents", [])
	var parent_names: Array = []
	for pid in parents:
		var p := _find_ind_by_id(str(pid))
		parent_names.append(str(p.get("name", str(pid))) if not p.is_empty() else str(pid))
	var parent_txt := "unknown (starter fish)" if parent_names.is_empty() else ", ".join(parent_names)
	var sat: float = float(ind.get("satiety", 1.0))
	var hp: float = float(ind.get("health", 1.0))
	var mood: String = _mood_for_ind(ind)
	var lx: Dictionary = TSModel.individual_loci(ind)
	var cond_id: String = str(ind.get("condition", ""))
	var cond_txt: String = "healthy"
	if TSModel.DISEASES.has(cond_id):
		cond_txt = str(TSModel.DISEASES[cond_id]["label"])
		if float(ind.get("treatment_days", 0.0)) > 0.0:
			cond_txt += " — treating, %.1f days left" % float(ind.get("treatment_days", 0.0))
		else:
			cond_txt += " — needs treatment"
	if fish_card_treat_btn != null:
		fish_card_treat_btn.visible = TSModel.DISEASES.has(cond_id) and float(ind.get("treatment_days", 0.0)) <= 0.0
		fish_card_treat_btn.text = "Treat — %d coins" % TSModel.TREATMENT_COST
		fish_card_treat_btn.disabled = int(active_record["sim"].get("coins", 0)) < TSModel.TREATMENT_COST
	var genome_txt: String = "colour %s/%s · pattern %s/%s · tail %s/%s · dorsal %s/%s · body %s/%s · size %.2f/%.2f" % [
		str(lx["color"][0]), str(lx["color"][1]), str(lx["pattern"][0]), str(lx["pattern"][1]),
		str(lx["tail"][0]), str(lx["tail"][1]), str(lx["dorsal"][0]), str(lx["dorsal"][1]),
		str(lx["body"][0]), str(lx["body"][1]), float(lx["size"][0]), float(lx["size"][1])]
	var raw_info: String = "%s %s  ·  %s  ·  %.1f days  ·  %.1f cm\nHealth %d%%  ·  Satiety %d%%  ·  Generation %d\nCondition: %s\nDiet colour boost %d%%  ·  Growth boost %d%%\nGenome: %s\nParents: %s\nMood / breeding: %s\nID: %s" % [
		str(ind.get("sex", "F")), str(ind.get("stage", "adult")), _template_label(int(ind.get("template", 0))), float(ind.get("age_days", 0.0)), float(ind.get("length", 0.0)) * 10.0,
		int(round(hp * 100.0)), int(round(sat * 100.0)), int(ind.get("generation", 0)), cond_txt,
		int(round(float(ind.get("color_boost", 0.0)) * 100.0)), int(round(float(ind.get("growth_boost", 0.0)) * 100.0)),
		genome_txt, parent_txt, mood, fish_card_id]
	fish_card_info.text = _wrap_card_text(raw_info)

func _treat_fish_from_card() -> void:
	if fish_card_id.is_empty() or active_record.is_empty():
		return
	var res := TSModel.treat_fish(active_record, fish_card_id)
	if bool(res.get("ok", false)):
		_set_msg("Treated for %s — %.1f days of medicine · coins left %d." % [str(res.get("label", "disease")), float(res.get("days", 2.0)), int(res.get("coins", 0))])
		if sound != null: sound.play("ui_click")
	else:
		_set_msg("Treatment: " + str(res.get("reason", "Cannot treat.")))
	_refresh_fish_card()
	_update_stats_ui()
	_check_achievements_now()
	_persist(true)

func _wrap_card_text(txt: String, max_chars: int = 46) -> String:
	var out: Array = []
	for line in txt.split("\n"):
		var cur := ""
		for word in line.split(" "):
			if cur.is_empty():
				cur = word
			elif cur.length() + 1 + word.length() > max_chars:
				out.append(cur)
				cur = word
			else:
				cur += " " + word
		out.append(cur)
	return "\n".join(out)

func _template_label(ti: int) -> String:
	if active_world == null:
		return "Molly %02d" % (ti + 1)
	var tpls: Array = active_world._hybrid_templates()
	if ti >= 0 and ti < tpls.size():
		return str(tpls[ti].get("label", "Molly %02d" % (ti + 1)))
	return "Molly %02d" % (ti + 1)

func _possible_fry_templates(sire: Dictionary, dam: Dictionary) -> Array:
	var out: Array = []
	for oc in TSModel.cross_forecast(sire, dam).get("outcomes", []):
		out.append(int(oc.get("template", 0)))
	return out

func _mood_for_ind(ind: Dictionary) -> String:
	var sat: float = float(ind.get("satiety", 1.0))
	var hp: float = float(ind.get("health", 1.0))
	if sat < 0.25:
		return "STARVING — feed now!"
	if sat < 0.50:
		return "hungry — feed soon"
	var cond: String = str(ind.get("condition", ""))
	if TSModel.DISEASES.has(cond):
		var dlab: String = str(TSModel.DISEASES[cond]["label"])
		if float(ind.get("treatment_days", 0.0)) > 0.0:
			return "treating %s — %.1f days left" % [dlab, float(ind.get("treatment_days", 0.0))]
		return "%s — needs medicine (Treat in Fish Card)" % dlab
	if hp < 0.45:
		return "sick — check water and stress"
	if str(ind.get("sex", "F")) == "F" and str(ind.get("stage", "")) == "adult" and float(ind.get("gravid_days", 0.0)) > 0.0:
		var sire := str(ind.get("gravid_sire", ""))
		var s := _find_ind_by_id(sire)
		var due: float = maxf(0.0, 3.0 - float(ind.get("gravid_days", 0.0)))
		return "GRAVID — fry due ~%.1f days%s" % [due, (", sire " + str(s.get("name", "male"))) if not s.is_empty() else ""]
	var st := TSModel.stocking_status(active_record)
	if bool(st.get("over", false)):
		return "crowded — water is fouling from overstocking"
	if str(ind.get("stage", "")) == "adult":
		return "content — ready for community life" if hp >= 0.8 else "recovering — keep water clean and feed well"
	return "growing — eating well" if sat >= 0.6 else "peckish — try a small feed"

func _rename_fish_from_card() -> void:
	if fish_card_id.is_empty() or active_record.is_empty():
		return
	var ind := _find_ind_by_id(fish_card_id)
	if ind.is_empty():
		return
	var nm: String = fish_card_name_edit.text.strip_edges()
	if nm.is_empty():
		fish_card_name_edit.text = str(ind.get("name", "Molly"))
		_set_msg("Fish name cannot be empty.")
		return
	ind["name"] = nm.left(28)
	_set_msg("Renamed fish to %s." % ind["name"])
	_refresh_fish_card(true)
	_refresh_missions_panel()
	_persist(true)

func _open_breed_panel() -> void:
	if active_record.is_empty():
		return
	_ensure_breed_panel()
	_refresh_breed_panel()
	var vp := get_viewport().get_visible_rect().size
	breed_panel.size = Vector2(minf(880.0, vp.x - 24.0), minf(720.0, vp.y - 30.0))
	breed_panel.reset_size()
	var actual: Vector2 = breed_panel.size
	breed_panel.position = Vector2(maxf(4.0, (vp.x - actual.x) * 0.5), maxf(4.0, (vp.y - actual.y) * 0.5))
	breed_panel.visible = true
	wake()

func _ensure_breed_panel() -> void:
	if breed_panel != null:
		return
	breed_panel = PanelContainer.new()
	breed_panel.visible = false
	breed_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	breed_panel.add_theme_stylebox_override("panel", _sb(Color(0.025, 0.07, 0.11, 0.985), Color(1.0, 0.75, 0.45, 0.6), 12, 1, Vector4(14, 14, 12, 12)))
	hud_root.add_child(breed_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	breed_panel.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var title := _make_label("BREEDER MODE — choose a pair", 17, Color(1.0, 0.90, 0.74))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.mouse_filter = Control.MOUSE_FILTER_STOP
	title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	title.gui_input.connect(_on_drag_header_gui_input.bind(breed_panel))
	head.add_child(title)
	var x := Button.new(); x.text = "Close"; x.custom_minimum_size = Vector2(68, 32); x.pressed.connect(func(): breed_panel.visible = false); head.add_child(x)
	breed_active_label = _make_label("", 12, Color(1.0, 0.84, 0.62))
	breed_active_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.add_child(breed_active_label)
	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 10)
	v.add_child(cols)
	var groups: Array = []
	for side in [["MALE — sire", "sire"], ["FEMALE — dam", "dam"]]:
		var col := VBoxContainer.new()
		col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cols.add_child(col)
		col.add_child(_make_label(str(side[0]), 12, Color(0.78, 0.93, 1.0)))
		var wrap := Control.new()
		wrap.custom_minimum_size = Vector2(400, 178)
		wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wrap.clip_contents = true
		col.add_child(wrap)
		var sc := ScrollContainer.new()
		sc.position = Vector2.ZERO; sc.size = Vector2(400, 178)
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		wrap.add_child(sc)
		sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var lst := VBoxContainer.new()
		lst.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lst.add_theme_constant_override("separation", 3)
		sc.add_child(lst)
		groups.append(ButtonGroup.new())
		if str(side[1]) == "sire":
			breed_sire_list = lst
		else:
			breed_dam_list = lst
	breed_forecast_label = _make_label("", 12, Color(0.86, 0.96, 1.0))
	breed_forecast_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	breed_forecast_label.custom_minimum_size = Vector2(760, 112)
	v.add_child(breed_forecast_label)
	var btns := HBoxContainer.new(); btns.add_theme_constant_override("separation", 8)
	v.add_child(btns)
	breed_confirm_btn = Button.new(); breed_confirm_btn.text = "Pair these fish"; breed_confirm_btn.custom_minimum_size = Vector2(170, 38)
	breed_confirm_btn.pressed.connect(_confirm_breed_pair)
	btns.add_child(breed_confirm_btn)
	var clear_b := Button.new(); clear_b.text = "Clear pair"; clear_b.custom_minimum_size = Vector2(110, 38)
	clear_b.pressed.connect(_clear_breed_pair)
	btns.add_child(clear_b)
	var coll_b := Button.new(); coll_b.text = "Collection book"; coll_b.custom_minimum_size = Vector2(150, 38)
	coll_b.pressed.connect(_open_collection_book)
	btns.add_child(coll_b)
	breed_log_label = _make_label("", 11, Color(0.82, 0.92, 0.92))
	breed_log_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	breed_log_label.custom_minimum_size = Vector2(760, 128)
	v.add_child(breed_log_label)
	breed_strain_label = _make_label("", 11, Color(0.78, 1.0, 0.82))
	breed_strain_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	breed_strain_label.custom_minimum_size = Vector2(760, 48)
	v.add_child(breed_strain_label)
	_scale_ui_fonts(breed_panel)

func _breed_fish_button(ind: Dictionary, is_sire: bool, group: ButtonGroup) -> Button:
	var b := Button.new()
	b.toggle_mode = true
	b.button_group = group
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.custom_minimum_size.y = 50
	b.add_theme_font_size_override("font_size", 11)
	var ip := "res://assets/ui/fish_icons/fish_%02d.png" % (int(ind.get("template", 0)) + 1)
	if ResourceLoader.exists(ip):
		b.icon = load(ip)
	var extra := ""
	if not is_sire and float(ind.get("gravid_days", 0.0)) > 0.0:
		extra = " · GRAVID due %.1fd" % maxf(0.0, 3.0 - float(ind.get("gravid_days", 0.0)))
	elif float(ind.get("breed_cooldown", 0.0)) > 0.0:
		extra = " · resting %.1fd" % float(ind.get("breed_cooldown", 0.0))
	b.text = "%s  ·  health %d%%  ·  satiety %d%%  ·  gen %d%s" % [str(ind.get("name", "Molly")), int(round(float(ind.get("health", 1.0)) * 100.0)), int(round(float(ind.get("satiety", 1.0)) * 100.0)), int(ind.get("generation", 0)), extra]
	b.pressed.connect(_on_breed_fish_selected.bind(str(ind.get("id", "")), is_sire))
	return b

func _on_breed_fish_selected(ind_id: String, is_sire: bool) -> void:
	if is_sire:
		breed_sire_id = ind_id
	else:
		breed_dam_id = ind_id
	_refresh_breed_forecast()

func _refresh_breed_panel() -> void:
	if breed_panel == null or active_record.is_empty():
		return
	var males: Array = []
	var females: Array = []
	for ind in active_record.get("individuals", []):
		if ind is Dictionary and bool(ind.get("alive", true)) and str(ind.get("stage", "")) == "adult":
			if str(ind.get("sex", "F")) == "M":
				males.append(ind)
			else:
				females.append(ind)
	for lst in [breed_sire_list, breed_dam_list]:
		for ch in lst.get_children():
			lst.remove_child(ch)
			ch.queue_free()
	var mg: ButtonGroup = ButtonGroup.new()
	var fg: ButtonGroup = ButtonGroup.new()
	var sire_found := false
	var dam_found := false
	for ind in males:
		var b := _breed_fish_button(ind, true, mg)
		breed_sire_list.add_child(b)
		if str(ind.get("id", "")) == breed_sire_id:
			b.button_pressed = true; sire_found = true
	for ind in females:
		var b2 := _breed_fish_button(ind, false, fg)
		breed_dam_list.add_child(b2)
		if str(ind.get("id", "")) == breed_dam_id:
			b2.button_pressed = true; dam_found = true
	if not sire_found:
		breed_sire_id = str(males[0].get("id", "")) if not males.is_empty() else ""
		if not males.is_empty() and breed_sire_list.get_child_count() > 0:
			(breed_sire_list.get_child(0) as Button).button_pressed = true
	if not dam_found:
		breed_dam_id = str(females[0].get("id", "")) if not females.is_empty() else ""
		if not females.is_empty() and breed_dam_list.get_child_count() > 0:
			(breed_dam_list.get_child(0) as Button).button_pressed = true
	_scale_ui_fonts(breed_panel)
	var pair: Dictionary = active_record["sim"].get("breedPair", {}) if active_record["sim"].get("breedPair", null) is Dictionary else {}
	if pair.is_empty():
		breed_active_label.text = "Active pair: NONE — select one adult male and one adult female, then Pair these fish."
	else:
		var s := _find_ind_by_id(str(pair.get("sire", "")))
		var d := _find_ind_by_id(str(pair.get("dam", "")))
		var due_txt := ""
		if not d.is_empty() and float(d.get("gravid_days", 0.0)) > 0.0:
			due_txt = " · fry due in ~%.1f days" % maxf(0.0, 3.0 - float(d.get("gravid_days", 0.0)))
		breed_active_label.text = "Active pair: %s (M) × %s (F)%s" % [str(s.get("name", "?")), str(d.get("name", "?")), due_txt]
	_refresh_breed_forecast()
	_refresh_breed_log()

func _refresh_breed_forecast() -> void:
	if breed_forecast_label == null or active_record.is_empty():
		return
	var s := _find_ind_by_id(breed_sire_id)
	var d := _find_ind_by_id(breed_dam_id)
	if s.is_empty() or d.is_empty():
		breed_forecast_label.text = "Choose one adult male and one adult female to see the breeding forecast."
		if breed_confirm_btn != null:
			breed_confirm_btn.disabled = true
		return
	var st := TSModel.stocking_status(active_record)
	var over: float = maxf(0.0, float(st["ratio"]) - 1.0)
	var litter: int = clampi(2 + int(float(d.get("health", 1.0)) * 4.0) - int(over * 5.0), 1, 7)
	var due: float = 3.0
	var gravid_note := "ready to conceive"
	if float(d.get("gravid_days", 0.0)) > 0.0:
		due = maxf(0.0, 3.0 - float(d.get("gravid_days", 0.0)))
		gravid_note = "gravid — fry due ~%.1f days" % due
	elif float(d.get("breed_cooldown", 0.0)) > 0.0:
		gravid_note = "resting %.1f days after last brood" % float(d.get("breed_cooldown", 0.0))
	var tpls: Array = active_world._hybrid_templates() if active_world != null else []
	var sl := str(tpls[int(s.get("template", 0))].get("label", "sire")) if int(s.get("template", 0)) < tpls.size() else "sire"
	var dl := str(tpls[int(d.get("template", 0))].get("label", "dam")) if int(d.get("template", 0)) < tpls.size() else "dam"
	var fc: Dictionary = TSModel.cross_forecast(s, d)
	var pnames: Array = []
	for oc in fc.get("outcomes", []):
		pnames.append("%s %.1f%%" % [_template_label(int(oc.get("template", 0))), float(oc.get("percent", 0.0))])
	var raw := "Forecast: ~%d fry (litter 1–7) · dam %s\nGenetics (5 loci): %s · sex 50/50 · growth QTL: %s.\nHealth %d%% × %d%% · satiety %d%% × %d%% · overstock %s" % [
		litter, gravid_note, ", ".join(pnames), str(fc.get("size_label", "medium")), int(round(float(s.get("health", 1.0)) * 100.0)), int(round(float(d.get("health", 1.0)) * 100.0)),
		int(round(float(s.get("satiety", 1.0)) * 100.0)), int(round(float(d.get("satiety", 1.0)) * 100.0)), ("YES — fry survival reduced" if over > 0.0 else "no")]
	breed_forecast_label.text = _wrap_card_text(raw, 94)
	if breed_confirm_btn != null:
		breed_confirm_btn.disabled = false
		breed_confirm_btn.text = "Replace active pair" if active_record["sim"].get("breedPair", null) is Dictionary and not (active_record["sim"]["breedPair"] as Dictionary).is_empty() else "Pair these fish"

func _confirm_breed_pair() -> void:
	if active_record.is_empty():
		return
	var res := TSModel.set_breed_pair(active_record, breed_sire_id, breed_dam_id)
	_set_msg(str(res.get("reason", "Pair updated.")))
	if bool(res.get("ok", false)):
		if sound != null:
			sound.play("ui_click")
		_refresh_breed_panel()
		_refresh_missions_panel()
		_check_guide_now()
		_persist(true)

func _clear_breed_pair() -> void:
	if active_record.is_empty():
		return
	TSModel.clear_breed_pair(active_record)
	_set_msg("Breeding pair cleared — automatic community pairing resumes.")
	_refresh_breed_panel()
	_persist(true)

func _refresh_breed_log() -> void:
	if breed_log_label == null or active_record.is_empty():
		return
	var log: Array = active_record["sim"].get("breedingLog", []) if active_record["sim"].get("breedingLog", null) is Array else []
	var lines: Array = ["BREEDING LOG (latest 5):"]
	if log.is_empty():
		lines.append("No fry born yet. Pair a male + female and wait ~3 simulated days.")
	else:
		for i in range(maxi(0, log.size() - 5), log.size()):
			var e: Dictionary = log[i]
			lines.append("Day %.1f · %s × %s → %d fry (gen %d)" % [float(e.get("day", 0.0)), str(e.get("dam", "?")), str(e.get("sire", "?")), int(e.get("litter", 0)), int(e.get("generation", 1))])
	breed_log_label.text = "\n".join(lines)
	TSModel.update_discoveries(active_record)
	var seen: Dictionary = active_record["sim"].get("discovered", {}) if active_record["sim"].get("discovered", null) is Dictionary else {}
	var names: Array = []
	for ti in seen.keys():
		names.append(_template_label(int(ti)))
	names.sort()
	breed_strain_label.text = _wrap_card_text("STRAIN COLLECTION: %d / 13 discovered — %s" % [seen.size(), ", ".join(names)], 94)

func _open_collection_book() -> void:
	if active_record.is_empty():
		return
	if collection_panel == null:
		collection_panel = PanelContainer.new()
		collection_panel.visible = false
		collection_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		collection_panel.add_theme_stylebox_override("panel", _sb(Color(0.025, 0.08, 0.09, 0.99), Color(0.65, 0.95, 0.72, 0.6), 12, 1, Vector4(14, 14, 12, 12)))
		hud_root.add_child(collection_panel)
		var cv := VBoxContainer.new(); cv.add_theme_constant_override("separation", 6); collection_panel.add_child(cv)
		var ch := HBoxContainer.new(); cv.add_child(ch)
		var ct := _make_label("STRAIN COLLECTION BOOK", 17, Color(0.82, 1.0, 0.86)); ct.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ct.mouse_filter = Control.MOUSE_FILTER_STOP; ct.mouse_default_cursor_shape = Control.CURSOR_MOVE
		ct.gui_input.connect(_on_drag_header_gui_input.bind(collection_panel)); ch.add_child(ct)
		var cx := Button.new(); cx.text = "Close"; cx.custom_minimum_size = Vector2(68, 32); cx.pressed.connect(func(): collection_panel.visible = false); ch.add_child(cx)
		collection_summary = _make_label("", 12, Color(0.86, 0.96, 0.88)); cv.add_child(collection_summary)
		collection_list = GridContainer.new(); collection_list.columns = 2; collection_list.add_theme_constant_override("h_separation", 8); collection_list.add_theme_constant_override("v_separation", 5)
		cv.add_child(collection_list)
		_scale_ui_fonts(collection_panel)
	TSModel.update_discoveries(active_record)
	var disc: Dictionary = active_record["sim"].get("discovered", {}) if active_record["sim"].get("discovered", null) is Dictionary else {}
	for ch in collection_list.get_children():
		collection_list.remove_child(ch); ch.queue_free()
	var tpls: Array = active_world._hybrid_templates() if active_world != null else []
	for ti in range(tpls.size()):
		var got: bool = bool(disc.get(str(ti), false))
		var b := Button.new()
		b.custom_minimum_size = Vector2(350, 54)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 11)
		var ip := "res://assets/ui/fish_icons/fish_%02d.png" % (ti + 1)
		if ResourceLoader.exists(ip):
			b.icon = load(ip)
		b.text = "%02d  ·  %s\n%s" % [ti + 1, str(tpls[ti].get("label", "Molly")), ("DISCOVERED ✓" if got else "Undiscovered — breed to reveal")]
		if not got:
			b.modulate = Color(0.52, 0.62, 0.66, 0.75)
		b.disabled = true
		collection_list.add_child(b)
	collection_summary.text = "Discovered %d / %d strains. Discoveries are saved per tank." % [disc.size(), tpls.size()]
	_scale_ui_fonts(collection_panel)
	var vp := get_viewport().get_visible_rect().size
	collection_panel.size = Vector2(minf(760.0, vp.x - 24.0), 0.0)
	collection_panel.reset_size(); collection_panel.size = collection_panel.get_combined_minimum_size()
	collection_panel.position = Vector2((vp.x - collection_panel.size.x) * 0.5, maxf(10.0, (vp.y - collection_panel.size.y) * 0.5))
	collection_panel.visible = true

func _open_pedigree_for_card() -> void:
	if fish_card_id.is_empty() or active_record.is_empty():
		return
	var ind := _find_ind_by_id(fish_card_id)
	if ind.is_empty():
		return
	if pedigree_panel == null:
		pedigree_panel = PanelContainer.new()
		pedigree_panel.visible = false
		pedigree_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		pedigree_panel.add_theme_stylebox_override("panel", _sb(Color(0.02, 0.075, 0.10, 0.99), Color(0.55, 0.88, 1.0, 0.6), 12, 1, Vector4(14, 14, 12, 12)))
		hud_root.add_child(pedigree_panel)
		var pv := VBoxContainer.new(); pedigree_panel.add_child(pv)
		var ph := HBoxContainer.new(); pv.add_child(ph)
		var pt := _make_label("PEDIGREE", 16, Color(0.88, 0.96, 1.0)); pt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pt.mouse_filter = Control.MOUSE_FILTER_STOP; pt.mouse_default_cursor_shape = Control.CURSOR_MOVE
		pt.gui_input.connect(_on_drag_header_gui_input.bind(pedigree_panel)); ph.add_child(pt)
		var px := Button.new(); px.text = "Close"; px.custom_minimum_size = Vector2(68, 32); px.pressed.connect(func(): pedigree_panel.visible = false); ph.add_child(px)
		pedigree_info_label = _make_label("", 12, Color(0.86, 0.95, 1.0))
		pedigree_info_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		pedigree_info_label.custom_minimum_size = Vector2(420, 260)
		pv.add_child(pedigree_info_label)
		_scale_ui_fonts(pedigree_panel)
	var parents: Array = ind.get("parents", [])
	var lines: Array = ["%s · %s %s · generation %d" % [str(ind.get("name", "Molly")), str(ind.get("sex", "F")), str(ind.get("stage", "adult")), int(ind.get("generation", 0))]]
	if parents.is_empty():
		lines.append("Parents: unknown — this is a starter fish (generation 0).")
	else:
		lines.append("Parents:")
		for pi in range(parents.size()):
			var par := _find_ind_by_id(str(parents[pi]))
			var pn: String = str(par.get("name", str(parents[pi]))) if not par.is_empty() else str(parents[pi])
			lines.append("  %s  (%s %s, gen %d)" % [pn, str(par.get("sex", "?")), str(par.get("stage", "?")), int(par.get("generation", 0))])
			var gps: Array = par.get("parents", []) if not par.is_empty() else []
			if gps.is_empty():
				lines.append("      grandparents: unknown (starter line)")
			else:
				for gi in gps:
					var gp := _find_ind_by_id(str(gi))
					lines.append("      grandparent: %s" % (str(gp.get("name", str(gi))) if not gp.is_empty() else str(gi)))
	var sibs: Array = []
	for other in active_record.get("individuals", []):
		if other is Dictionary and str(other.get("id", "")) != str(ind.get("id", "")) and (other.get("parents", []) as Array) == parents and not parents.is_empty():
			sibs.append(str(other.get("name", "?")))
	lines.append("Siblings: " + (", ".join(sibs) if not sibs.is_empty() else "none recorded"))
	pedigree_info_label.text = _wrap_card_text("\n".join(lines), 68)
	var vp := get_viewport().get_visible_rect().size
	pedigree_panel.size = Vector2(minf(520.0 if mobile_ui else 460.0, vp.x - 24.0), 0.0)
	pedigree_panel.reset_size(); pedigree_panel.size = pedigree_panel.get_combined_minimum_size()
	pedigree_panel.position = Vector2((vp.x - pedigree_panel.size.x) * 0.5, maxf(10.0, (vp.y - pedigree_panel.size.y) * 0.5))
	pedigree_panel.visible = true

func _open_editor() -> void:
	if active_record.is_empty():
		return
	if editor_active:
		_close_editor()
		return
	_ensure_editor_panel()
	_populate_editor_palette()
	editor_active = true
	editor_drag_id = ""
	editor_selected_id = ""
	editor_selected_kind = ""
	editor_selected_type = ""
	editor_hidden_panels.clear()
	for p in [stats_panel, setup_panel, missions_panel, care_panel, fish_card, fish_chooser, add_fish_panel, graphics_overlay, breed_panel, collection_panel, pedigree_panel]:
		if p != null and p.visible:
			editor_hidden_panels.append(p)
			p.visible = false
	for p in [focus_dock, guide_card, focus_tools_panel]:
		if p != null and p.visible:
			editor_hidden_panels.append(p)
			p.visible = false
	var vp := get_viewport().get_visible_rect().size
	editor_panel.size = Vector2(minf(350.0 if not mobile_ui else 460.0, vp.x - 24.0), 0.0)
	editor_panel.reset_size()
	editor_panel.size = editor_panel.get_combined_minimum_size()
	editor_panel.position = Vector2(maxf(16.0, vp.x - editor_panel.size.x - 16.0), 136.0 if mobile_ui else 84.0)
	editor_panel.visible = true
	_refresh_editor_ui()
	_set_msg("Aquascape editor: choose an object, then tap inside the tank to place it. Drag placed objects to move.")
	wake()

func _close_editor() -> void:
	editor_active = false
	editor_drag_id = ""
	if editor_panel != null:
		editor_panel.visible = false
	for p in editor_hidden_panels:
		if p != null:
			p.visible = true
	editor_hidden_panels.clear()
	_refresh_guide_card()
	_layout_ui()
	_set_msg("Aquascape editor closed. Layout saved.")
	_persist(true)

func _ensure_editor_panel() -> void:
	if editor_panel != null:
		return
	editor_panel = PanelContainer.new()
	editor_panel.visible = false
	editor_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	editor_panel.add_theme_stylebox_override("panel", _sb(Color(0.03, 0.075, 0.085, 0.985), Color(0.56, 0.93, 0.70, 0.6), 12, 1, Vector4(12, 12, 10, 10)))
	hud_root.add_child(editor_panel)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 5); editor_panel.add_child(v)
	var head := HBoxContainer.new(); v.add_child(head)
	var title := _make_label("AQUASCAPE EDITOR", 15, Color(0.78, 1.0, 0.84))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.mouse_filter = Control.MOUSE_FILTER_STOP; title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	title.gui_input.connect(_on_drag_header_gui_input.bind(editor_panel)); head.add_child(title)
	var done := Button.new(); done.text = "Done"; done.custom_minimum_size = Vector2(60, 30); done.pressed.connect(_close_editor); head.add_child(done)
	var sub := _make_label("Pick an object below, tap inside the tank to place it. Drag a placed object to move. Right/left panels are hidden while editing.", 9, MUTED_COLOR)
	sub.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.add_child(sub)
	var pal_wrap := Control.new(); pal_wrap.custom_minimum_size = Vector2(320, 270); pal_wrap.clip_contents = true
	v.add_child(pal_wrap)
	var sc := ScrollContainer.new(); sc.position = Vector2.ZERO; sc.size = Vector2(320, 270); sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pal_wrap.add_child(sc); sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	editor_grid = GridContainer.new(); editor_grid.columns = 2; editor_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL; editor_grid.add_theme_constant_override("h_separation", 5); editor_grid.add_theme_constant_override("v_separation", 4)
	sc.add_child(editor_grid)
	_populate_editor_palette()
	editor_selection_label = _make_label("Selected: none", 10, Color(0.86, 0.96, 1.0))
	v.add_child(editor_selection_label)
	var ctl := GridContainer.new(); ctl.columns = 3; ctl.add_theme_constant_override("h_separation", 4); ctl.add_theme_constant_override("v_separation", 4)
	v.add_child(ctl)
	for spec in [["Rotate −45°", "rot_l"], ["Rotate +45°", "rot_r"], ["Scale −10%", "sc_d"], ["Scale +10%", "sc_u"], ["Delete selected", "del"], ["Clear all", "clear"]]:
		var cb := Button.new(); cb.text = str(spec[0]); cb.custom_minimum_size.y = 30; cb.add_theme_font_size_override("font_size", 9)
		cb.pressed.connect(_editor_action.bind(str(spec[1]))); ctl.add_child(cb)
	editor_status_label = _make_label("No custom layout yet.", 9, MUTED_COLOR)
	v.add_child(editor_status_label)
	var hint := _make_label("Custom layout is saved per tank. Clear all returns to the procedural preset layout.", 9, MUTED_COLOR)
	hint.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.add_child(hint)
	_scale_ui_fonts(editor_panel)

func _populate_editor_palette() -> void:
	if editor_grid == null:
		return
	for ch in editor_grid.get_children():
		editor_grid.remove_child(ch); ch.queue_free()
	editor_palette_buttons.clear()
	var entries: Array = []
	for st in [["seiryu_iwa", "Seiryu stone"], ["dragon", "Dragon stone"], ["lava", "Lava rock"], ["manten", "Manten stone"], ["ryuo", "Ryuoh stone"]]:
		entries.append(["rock", st[0], st[1]])
	for wd in [["driftwood", "Driftwood"], ["spiderwood", "Spider wood"], ["manzanita", "Manzanita"], ["malaysian", "Malaysian wood"]]:
		entries.append(["wood", wd[0], wd[1]])
	for kind in TSData.PLANT_ORDER:
		entries.append(["plant", str(kind), str(TSData.PLANT_CARE[kind]["label"])])
	var owned: Array = active_record["sim"].get("ownedOrnaments", []) if not active_record.is_empty() and active_record["sim"].get("ownedOrnaments", null) is Array else []
	for ornament_id in TSData.ORNAMENT_ORDER:
		if owned.has(ornament_id) and TSData.ORNAMENTS.has(ornament_id):
			entries.append(["ornament", str(ornament_id), "★ " + str(TSData.ORNAMENTS[ornament_id]["label"])])
	for e in entries:
		var b := Button.new(); b.text = str(e[2]); b.custom_minimum_size = Vector2(150, 30); b.add_theme_font_size_override("font_size", 9)
		b.pressed.connect(_editor_pick_palette.bind(str(e[0]), str(e[1])))
		editor_grid.add_child(b); editor_palette_buttons.append(b)
	if not editor_active:
		_scale_ui_fonts(editor_panel)

func _editor_pick_palette(kind: String, type_name: String) -> void:
	editor_selected_kind = kind
	editor_selected_type = type_name
	editor_selected_id = ""
	_refresh_editor_ui()
	_set_msg("Placement brush: %s. Tap inside the tank to place it." % type_name)

func _editor_items() -> Array:
	if active_record.is_empty():
		return []
	if not (active_record.get("customLayout", null) is Array):
		active_record["customLayout"] = []
	return active_record["customLayout"]

func _editor_find_item(id: String) -> Dictionary:
	if id.is_empty():
		return {}
	for it in _editor_items():
		if it is Dictionary and str(it.get("id", "")) == id:
			return it
	return {}

func _editor_ground_point(screen_pos: Vector2) -> Vector2:
	if active_world == null or camera == null:
		return Vector2(INF, INF)
	var origin: Vector3 = camera.project_ray_origin(screen_pos)
	var dir: Vector3 = camera.project_ray_normal(screen_pos)
	if absf(dir.y) < 0.0001:
		return Vector2(INF, INF)
	var gy: float = active_world.to_global(Vector3(0.0, active_world.height_design(0.0, 0.0), 0.0)).y
	var t: float = (gy - origin.y) / dir.y
	if t <= 0.0:
		return Vector2(INF, INF)
	var hit: Vector3 = origin + dir * t
	var local: Vector3 = active_world.aquascape_root.to_local(hit)
	var max_x: float = maxf(0.35, active_world.dims.x * 0.5 - 0.42)
	var max_z: float = maxf(0.35, active_world.dims.z * 0.5 - 0.42)
	return Vector2(clampf(local.x, -max_x, max_x), clampf(local.z, -max_z, max_z))

func _editor_pick_at(screen_pos: Vector2) -> String:
	if active_world == null or camera == null:
		return ""
	var best := ""
	var best_d := maxf(30.0, get_viewport().get_visible_rect().size.y * 0.05)
	for cn in active_world.custom_nodes:
		var node: Node3D = cn.get("node", null)
		if node == null or not is_instance_valid(node):
			continue
		var lift: float = 0.24 if str(cn.get("kind", "")) == "plant" else (0.12 if str(cn.get("kind", "")) == "wood" else 0.07)
		var gp: Vector3 = node.global_position + Vector3(0.0, lift, 0.0)
		if camera.is_position_behind(gp):
			continue
		var d: float = camera.unproject_position(gp).distance_to(screen_pos)
		if d < best_d:
			best_d = d; best = str(cn.get("id", ""))
	return best

func _editor_add_item(kind: String, type_name: String, x: float, z: float) -> String:
	var items := _editor_items()
	var id: String = "c%d" % int(Time.get_ticks_usec() % 1000000000)
	var sc: float = 0.9 if kind == "rock" else 1.0
	items.append({"id": id, "kind": kind, "type": type_name, "x": clampf(x, -3.0, 3.0), "z": clampf(z, -2.2, 2.2), "yaw": 0.0, "scale": sc, "seed": 137 + items.size() * 31})
	active_record["customLayout"] = items
	editor_selected_id = id
	editor_selected_kind = kind
	editor_selected_type = type_name
	active_world.rebuild_custom_aquascape()
	_refresh_editor_ui()
	if kind == "ornament":
		TSModel.bump_stat(active_record, "ornaments_placed", 1)
	_persist(true)
	_check_guide_now()
	return id

func _editor_press(screen_pos: Vector2) -> bool:
	if not editor_active or active_world == null:
		return false
	var hit := _editor_pick_at(screen_pos)
	if not hit.is_empty():
		editor_selected_id = hit
		editor_drag_id = hit
		var it := _editor_find_item(hit)
		editor_selected_kind = str(it.get("kind", ""))
		editor_selected_type = str(it.get("type", ""))
		_refresh_editor_ui()
		return true
	if editor_selected_kind.is_empty() or editor_selected_type.is_empty():
		return false
	var gp := _editor_ground_point(screen_pos)
	if gp.x == INF:
		return false
	var id := _editor_add_item(editor_selected_kind, editor_selected_type, gp.x, gp.y)
	editor_drag_id = id
	return true

func _editor_drag_to(screen_pos: Vector2) -> void:
	if editor_drag_id.is_empty():
		return
	var gp := _editor_ground_point(screen_pos)
	if gp.x == INF:
		return
	var it := _editor_find_item(editor_drag_id)
	if it.is_empty():
		return
	it["x"] = gp.x; it["z"] = gp.y
	for cn in active_world.custom_nodes:
		if str(cn.get("id", "")) == editor_drag_id:
			var node: Node3D = cn.get("node", null)
			if node != null:
				var y: float = active_world.height_design(gp.x, gp.y)
				if str(it.get("kind", "")) == "rock":
					y += float(it.get("scale", 1.0)) * 0.65
				node.position.x = gp.x; node.position.z = gp.y; node.position.y = y
			break

func _editor_release_drag() -> void:
	if editor_drag_id.is_empty():
		return
	editor_drag_id = ""
	active_world.rebuild_custom_aquascape()
	_refresh_editor_ui()
	_persist(true)

func _editor_action(action: String) -> void:
	if active_record.is_empty():
		return
	var items := _editor_items()
	if action == "clear":
		active_record["customLayout"] = []
		editor_selected_id = ""; editor_selected_kind = ""; editor_selected_type = ""
		active_world.rebuild_custom_aquascape(); _refresh_editor_ui(); _persist(true)
		_set_msg("Custom layout cleared — procedural preset layout restored.")
		return
	var it := _editor_find_item(editor_selected_id)
	if it.is_empty():
		_set_msg("Select a placed object first (tap it in the tank).")
		return
	if action == "rot_l": it["yaw"] = float(it.get("yaw", 0.0)) - PI * 0.25
	elif action == "rot_r": it["yaw"] = float(it.get("yaw", 0.0)) + PI * 0.25
	elif action == "sc_d": it["scale"] = clampf(float(it.get("scale", 1.0)) - 0.1, 0.25, 2.0)
	elif action == "sc_u": it["scale"] = clampf(float(it.get("scale", 1.0)) + 0.1, 0.25, 2.0)
	elif action == "del":
		var new_items: Array = []
		for x in items:
			if x is Dictionary and str(x.get("id", "")) != editor_selected_id:
				new_items.append(x)
		active_record["customLayout"] = new_items
		editor_selected_id = ""
		editor_selected_kind = ""; editor_selected_type = ""
	active_world.rebuild_custom_aquascape()
	_refresh_editor_ui()
	_persist(true)

func _refresh_editor_ui() -> void:
	if editor_panel == null or active_record.is_empty():
		return
	var it := _editor_find_item(editor_selected_id)
	if not it.is_empty():
		editor_selection_label.text = "Selected: %s  ·  rotate %d°  ·  scale %.2f" % [str(it.get("type", "")), int(round(rad_to_deg(float(it.get("yaw", 0.0))))), float(it.get("scale", 1.0))]
	elif not editor_selected_type.is_empty():
		editor_selection_label.text = "Brush: %s %s — tap tank to place" % [editor_selected_kind, editor_selected_type]
	else:
		editor_selection_label.text = "Selected: none (pick an object in the palette)"
	editor_status_label.text = "Placed objects: %d  ·  layout: %s" % [_editor_items().size(), ("CUSTOM" if not _editor_items().is_empty() else "PRESET")]

func _open_daily_panel() -> void:
	if active_record.is_empty():
		return
	_ensure_daily_panel()
	TSModel.ensure_daily_missions(active_record)
	_refresh_daily_panel()
	var vp := get_viewport().get_visible_rect().size
	daily_panel.size = Vector2(minf(560.0, vp.x - 24.0), minf(700.0, vp.y - 30.0))
	daily_panel.reset_size()
	var actual: Vector2 = daily_panel.size
	daily_panel.position = Vector2(maxf(4.0, (vp.x - actual.x) * 0.5), maxf(4.0, (vp.y - actual.y) * 0.5))
	daily_panel.visible = true
	wake()

func _ensure_daily_panel() -> void:
	if daily_panel != null:
		return
	daily_panel = PanelContainer.new()
	daily_panel.visible = false
	daily_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	daily_panel.add_theme_stylebox_override("panel", _sb(Color(0.045, 0.075, 0.085, 0.985), Color(1.0, 0.82, 0.42, 0.55), 12, 1, Vector4(14, 14, 12, 12)))
	hud_root.add_child(daily_panel)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); daily_panel.add_child(v)
	var head := HBoxContainer.new(); v.add_child(head)
	var title := _make_label("DAILY CARE", 17, Color(1.0, 0.90, 0.64))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.mouse_filter = Control.MOUSE_FILTER_STOP; title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	title.gui_input.connect(_on_drag_header_gui_input.bind(daily_panel)); head.add_child(title)
	var x := Button.new(); x.text = "Close"; x.custom_minimum_size = Vector2(68, 32); x.pressed.connect(func(): daily_panel.visible = false); head.add_child(x)
	daily_summary_label = _make_label("", 13, Color(0.88, 1.0, 0.80))
	v.add_child(daily_summary_label)
	v.add_child(_make_label("DAILY MISSIONS — reset each real day", 10, Color(0.74, 0.90, 1.0)))
	daily_missions_box = VBoxContainer.new(); daily_missions_box.add_theme_constant_override("separation", 5)
	v.add_child(daily_missions_box)
	v.add_child(_make_label("CARE SHOP — spend coins on optional boosts", 10, Color(1.0, 0.86, 0.62)))
	daily_shop_box = VBoxContainer.new(); daily_shop_box.add_theme_constant_override("separation", 5)
	v.add_child(daily_shop_box)
	daily_hint_label = _make_label("Earn coins by claiming daily missions. Streak bonus grows up to +20 coins/day. Shop items never block free care actions.", 9, MUTED_COLOR)
	v.add_child(daily_hint_label)
	_scale_ui_fonts(daily_panel)

func _refresh_daily_panel() -> void:
	if daily_panel == null or active_record.is_empty():
		return
	var sim: Dictionary = active_record["sim"]
	TSModel.ensure_daily_missions(active_record)
	var ms: Array = sim.get("dailyMissions", [])
	var prog: Dictionary = sim.get("dailyProgress", {}) if sim.get("dailyProgress", null) is Dictionary else {}
	daily_summary_label.text = "Coins: %d  ·  Care streak: %d day%s  ·  %s" % [int(sim.get("coins", 0)), int(sim.get("careStreak", 0)), ("" if int(sim.get("careStreak", 0)) == 1 else "s"), str(sim.get("dailyDate", ""))]
	for ch in daily_missions_box.get_children():
		daily_missions_box.remove_child(ch); ch.queue_free()
	for i in range(ms.size()):
		var m: Dictionary = ms[i]
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 6)
		var lab := _make_label(str(m.get("label", "Mission")), 11, Color(0.86, 0.95, 1.0))
		lab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lab)
		var cur: int = int(prog.get(str(m.get("key", "")), 0))
		var target: int = int(m.get("target", 1))
		var btn := Button.new(); btn.custom_minimum_size = Vector2(108, 32)
		if bool(m.get("claimed", false)):
			btn.text = "Claimed ✓"; btn.disabled = true
		elif cur >= target:
			btn.text = "Claim +%d" % int(m.get("reward", 10))
			btn.pressed.connect(_on_daily_claim.bind(i))
		else:
			btn.text = "%d / %d" % [mini(cur, target), target]; btn.disabled = true
		row.add_child(btn)
		daily_missions_box.add_child(row)
	for ch in daily_shop_box.get_children():
		daily_shop_box.remove_child(ch); ch.queue_free()
	for item_id in TSModel.SHOP_ITEMS.keys():
		var it: Dictionary = TSModel.SHOP_ITEMS[item_id]
		var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 6)
		var info := VBoxContainer.new(); info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.add_child(_make_label("%s  ·  %d coins" % [str(it["label"]), int(it["cost"])], 11, Color(1.0, 0.90, 0.68)))
		info.add_child(_make_label(str(it["desc"]), 9, MUTED_COLOR))
		row.add_child(info)
		var buy := Button.new(); buy.text = "Buy"; buy.custom_minimum_size = Vector2(74, 32)
		buy.disabled = int(sim.get("coins", 0)) < int(it["cost"])
		buy.pressed.connect(_on_daily_buy.bind(str(item_id)))
		row.add_child(buy)
		daily_shop_box.add_child(row)
	_scale_ui_fonts(daily_panel)

func _on_daily_claim(index: int) -> void:
	if active_record.is_empty():
		return
	var res := TSModel.daily_claim(active_record, index)
	if not bool(res.get("ok", false)):
		_set_msg("Daily: %s" % str(res.get("reason", "Cannot claim yet.")))
	else:
		var msg: String = "Daily reward +%d coins" % int(res.get("reward", 0))
		if int(res.get("bonus", 0)) > 0: msg += " · all-missions bonus +%d" % int(res["bonus"])
		if int(res.get("streak_bonus", 0)) > 0: msg += " · streak %d (+%d)" % [int(res.get("streak", 0)), int(res["streak_bonus"])]
		_set_msg(msg + " · Balance %d coins." % int(res.get("coins", 0)))
		if sound != null: sound.play("ui_click")
	_refresh_daily_panel()
	_update_stats_ui()
	_check_achievements_now()
	_check_guide_now()
	_persist(true)

func _on_daily_buy(item_id: String) -> void:
	if active_record.is_empty():
		return
	var res := TSModel.buy_shop_item(active_record, item_id)
	if not bool(res.get("ok", false)):
		_set_msg("Shop: " + str(res.get("reason", "Purchase failed.")))
	else:
		_set_msg("Bought %s for %d coins · balance %d." % [str(TSModel.SHOP_ITEMS[item_id]["label"]), int(res.get("cost", 0)), int(res.get("coins", 0))])
		if sound != null: sound.play("feed_plop")
		active_world.sync_individuals(true)
		_tick_active(false)
	_refresh_daily_panel()
	_check_achievements_now()
	_persist(true)

func _daily_after_action() -> void:
	if daily_panel != null and daily_panel.visible:
		_refresh_daily_panel()

func _ensure_photo_bar() -> void:
	if photo_bar != null:
		return
	photo_bar = PanelContainer.new()
	photo_bar.visible = false
	photo_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	photo_bar.add_theme_stylebox_override("panel", _sb(Color(0.02, 0.06, 0.085, 0.90), Color(0.55, 0.88, 1.0, 0.45), 14, 1, Vector4(12, 12, 9, 9)))
	hud_root.add_child(photo_bar)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 5); photo_bar.add_child(v)
	photo_status_label = _make_label("Photo mode · simulation paused · drag to orbit, wheel/pinch to zoom", 10, Color(0.84, 0.95, 1.0))
	v.add_child(photo_status_label)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 6); v.add_child(row)
	for spec in [["Front", "front"], ["Side", "side"], ["Top", "top"], ["Close", "close"], ["Auto orbit", "orbit"], ["Take photo", "shoot"], ["Exit", "exit"]]:
		var b := Button.new(); b.text = str(spec[0]); b.custom_minimum_size = Vector2(86, 34); b.add_theme_font_size_override("font_size", 10)
		var act: String = str(spec[1])
		if act == "exit":
			b.pressed.connect(_close_photo_mode)
		elif act == "shoot":
			b.pressed.connect(_take_photo)
		elif act == "orbit":
			b.pressed.connect(_toggle_photo_orbit)
		else:
			b.pressed.connect(_photo_camera_preset.bind(act))
		row.add_child(b)
	_scale_ui_fonts(photo_bar)

func _open_photo_mode() -> void:
	if active_record.is_empty() or photo_mode:
		return
	_ensure_photo_bar()
	_release_focus()
	photo_hidden.clear()
	for ch in hud_root.get_children():
		if ch == photo_bar:
			continue
		if ch is CanvasItem and (ch as CanvasItem).visible:
			photo_hidden.append(ch)
			(ch as CanvasItem).visible = false
	photo_mode = true
	photo_auto_orbit = false
	auto_orbit = false
	photo_bar.visible = true
	photo_status_label.text = "Photo mode · simulation paused · drag to orbit, wheel/pinch to zoom"
	_layout_ui()

func _close_photo_mode() -> void:
	if not photo_mode:
		return
	photo_mode = false
	photo_auto_orbit = false
	auto_orbit = false
	if photo_bar != null:
		photo_bar.visible = false
	for ch in photo_hidden:
		if ch != null and is_instance_valid(ch):
			(ch as CanvasItem).visible = true
	photo_hidden.clear()
	_set_msg("Photo mode closed — simulation resumed.")
	_refresh_guide_card()
	_layout_ui()
	_persist(false)

func _toggle_photo_orbit() -> void:
	photo_auto_orbit = not photo_auto_orbit
	auto_orbit = photo_auto_orbit
	if photo_status_label != null:
		photo_status_label.text = "Photo mode · auto orbit %s · simulation paused" % ("ON" if photo_auto_orbit else "OFF")

func _photo_camera_preset(which: String) -> void:
	photo_auto_orbit = false
	auto_orbit = false
	if which == "front":
		yaw = 0.0; pitch = 0.32; dist = fit_dist * 0.95
	elif which == "side":
		yaw = -1.05; pitch = 0.30; dist = fit_dist * 0.92
	elif which == "top":
		yaw = 0.25; pitch = 0.98; dist = fit_dist * 0.85
	elif which == "close":
		yaw = -0.55; pitch = 0.24; dist = fit_dist * 0.68
	if photo_status_label != null:
		photo_status_label.text = "Photo mode · camera: %s · simulation paused · drag / zoom to compose" % which

func _take_photo() -> void:
	if not photo_mode:
		return
	_photo_seq += 1
	var seq := _photo_seq
	if photo_bar != null:
		photo_bar.visible = false
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image() if get_viewport() != null else null
	var dir_abs: String = ProjectSettings.globalize_path("user://photos")
	DirAccess.make_dir_recursive_absolute(dir_abs)
	var safe_name: String = str(active_record.get("name", "tank")).to_lower().replace(" ", "_")
	var fname: String = "tanksim_%s_%d_%d.png" % [safe_name, Time.get_unix_time_from_system(), seq]
	var path_abs: String = dir_abs.path_join(fname)
	var err: int = ERR_UNAVAILABLE
	if img != null:
		err = img.save_png(path_abs)
	if photo_bar != null:
		photo_bar.visible = true
	if err == OK:
		last_photo_path = path_abs
		TSModel.bump_stat(active_record, "photos", 1)
		TSModel.journal_add(active_record, "Saved photo: " + fname)
		_check_achievements_now()
		_check_guide_now()
		_persist(true)
		if photo_status_label != null:
			photo_status_label.text = "Photo saved: " + path_abs
		print("[tanksim] photo saved: ", path_abs)
	else:
		if photo_status_label != null:
			photo_status_label.text = "Photo capture failed (error %d)." % err

func _open_journal_panel() -> void:
	if active_record.is_empty():
		return
	TSModel.guide_flag(active_record, "journal")
	_check_guide_now()
	_ensure_journal_panel()
	TSModel.check_achievements(active_record)
	_refresh_journal_panel()
	var vp := get_viewport().get_visible_rect().size
	journal_panel.size = Vector2(minf(860.0 if mobile_ui else 820.0, vp.x - 24.0), minf(640.0, vp.y - 30.0))
	journal_panel.reset_size()
	var actual: Vector2 = journal_panel.size
	journal_panel.position = Vector2(maxf(4.0, (vp.x - actual.x) * 0.5), maxf(4.0, (vp.y - actual.y) * 0.5))
	journal_panel.visible = true
	wake()

func _ensure_journal_panel() -> void:
	if journal_panel != null:
		return
	journal_panel = PanelContainer.new()
	journal_panel.visible = false
	journal_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	journal_panel.add_theme_stylebox_override("panel", _sb(Color(0.025, 0.07, 0.105, 0.985), Color(0.60, 0.86, 1.0, 0.55), 12, 1, Vector4(14, 14, 12, 12)))
	hud_root.add_child(journal_panel)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); journal_panel.add_child(v)
	var head := HBoxContainer.new(); v.add_child(head)
	var title := _make_label("TANK JOURNAL & ACHIEVEMENTS", 16, Color(0.88, 0.96, 1.0))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.mouse_filter = Control.MOUSE_FILTER_STOP; title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	title.gui_input.connect(_on_drag_header_gui_input.bind(journal_panel)); head.add_child(title)
	var x := Button.new(); x.text = "Close"; x.custom_minimum_size = Vector2(68, 32); x.pressed.connect(func(): journal_panel.visible = false); head.add_child(x)
	journal_summary_label = _make_label("", 12, Color(0.86, 0.95, 1.0))
	v.add_child(journal_summary_label)
	var cols := HBoxContainer.new(); cols.add_theme_constant_override("separation", 10); v.add_child(cols)
	for spec in [["JOURNAL", "journal"], ["ACHIEVEMENTS", "achievements"]]:
		var col := VBoxContainer.new(); col.size_flags_horizontal = Control.SIZE_EXPAND_FILL; col.add_theme_constant_override("separation", 4); cols.add_child(col)
		col.add_child(_make_label(str(spec[0]), 11, Color(0.74, 0.92, 1.0)))
		var wrap := Control.new(); wrap.custom_minimum_size = Vector2(388, 410) if not mobile_ui else Vector2(440, 520); wrap.clip_contents = true; col.add_child(wrap)
		var sc := ScrollContainer.new(); sc.position = Vector2.ZERO; sc.size = wrap.custom_minimum_size; sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		wrap.add_child(sc); sc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var box := VBoxContainer.new(); box.size_flags_horizontal = Control.SIZE_EXPAND_FILL; box.add_theme_constant_override("separation", 3); sc.add_child(box)
		if str(spec[1]) == "journal": journal_entries_box = box
		else: achievements_box = box
	_scale_ui_fonts(journal_panel)

func _refresh_journal_panel() -> void:
	if journal_panel == null or active_record.is_empty():
		return
	var sim: Dictionary = active_record["sim"]
	var j: Array = sim.get("journal", []) if sim.get("journal", null) is Array else []
	var unlocked: Dictionary = sim.get("achievements", {}) if sim.get("achievements", null) is Dictionary else {}
	var ach_n := 0
	for a in TSModel.ACHIEVEMENTS:
		if bool(unlocked.get(str(a["id"]), false)): ach_n += 1
	journal_summary_label.text = "Achievements %d / %d  ·  Journal entries %d  ·  Coins %d" % [ach_n, TSModel.ACHIEVEMENTS.size(), j.size(), int(sim.get("coins", 0))]
	for ch in journal_entries_box.get_children():
		journal_entries_box.remove_child(ch); ch.queue_free()
	if j.is_empty():
		journal_entries_box.add_child(_make_label("No events yet. Feed, change water, breed, treat fish or save a photo.", 10, MUTED_COLOR))
	else:
		for i in range(j.size() - 1, maxi(-1, j.size() - 61), -1):
			var e: Dictionary = j[i]
			var lab := _make_label("Day %.1f  ·  %s" % [float(e.get("day", 0.0)), str(e.get("text", ""))], 10, Color(0.84, 0.94, 0.97))
			lab.custom_minimum_size.x = 388 if not mobile_ui else 440
			journal_entries_box.add_child(lab)
	for ch in achievements_box.get_children():
		achievements_box.remove_child(ch); ch.queue_free()
	for a in TSModel.ACHIEVEMENTS:
		var got: bool = bool(unlocked.get(str(a["id"]), false))
		var lab := _make_label("%s %s  ·  +%d coins\n    %s" % ["✓" if got else "○", str(a["title"]), int(a["reward"]), str(a["desc"])], 10, Color(0.66, 1.0, 0.72) if got else Color(0.78, 0.88, 0.92))
		lab.custom_minimum_size.x = 388 if not mobile_ui else 440
		achievements_box.add_child(lab)
	_scale_ui_fonts(journal_panel)

func _check_achievements_now() -> void:
	if active_record.is_empty():
		return
	var newly := TSModel.check_achievements(active_record)
	if not newly.is_empty():
		var names: Array = []
		for a in newly:
			names.append("%s (+%d coins)" % [str(a["title"]), int(a["reward"])])
		_set_msg("Achievement unlocked: " + ", ".join(names))
		if sound != null: sound.play("level_up")
		_update_stats_ui()
		if journal_panel != null and journal_panel.visible:
			_refresh_journal_panel()
		_persist(true)

func _order_need(order: Dictionary) -> int:
	return int((order.get("req", {}) as Dictionary).get("count", 1))

func _order_done(order: Dictionary) -> bool:
	return bool(order.get("delivered", false)) or int(order.get("delivered_count", 0)) >= _order_need(order)

func _order_title_text(order: Dictionary) -> String:
	var req: Dictionary = order.get("req", {}) if order.get("req", null) is Dictionary else {}
	var sex: String = str(req.get("sex", ""))
	var sex_txt: String = ("Male" if sex == "M" else ("Female" if sex == "F" else "any sex"))
	var pattern: String = str(req.get("pattern", "solid"))
	var pattern_txt: String = "" if pattern == "solid" else (" " + pattern)
	return "%s wants %d× %s %s %s%s" % [str(order.get("customer", "Customer")), int(req.get("count", 1)), sex_txt, str(req.get("color", "")), str(req.get("body", "")), pattern_txt]

func _order_req_text(order: Dictionary) -> String:
	var req: Dictionary = order.get("req", {}) if order.get("req", null) is Dictionary else {}
	var sex: String = str(req.get("sex", ""))
	var sex_txt: String = (" Female" if sex == "F" else (" Male" if sex == "M" else ""))
	var parts: Array = ["Adult" + sex_txt, str(req.get("color", "any")), str(req.get("pattern", "any")), str(req.get("body", "any"))]
	if req.has("tail"): parts.append(str(req["tail"]) + " tail")
	if req.has("dorsal"): parts.append(str(req["dorsal"]) + " dorsal")
	return "%d× %s · health ≥%d%%" % [int(req.get("count", 1)), " / ".join(parts), int(round(float(req.get("min_health", 0.75)) * 100.0))]

func _hide_goal_card() -> void:
	goal_hidden = true
	if goal_card != null:
		goal_card.visible = false

func _ensure_goal_card() -> void:
	if goal_card != null:
		return
	goal_card = PanelContainer.new()
	goal_card.mouse_filter = Control.MOUSE_FILTER_STOP
	goal_card.add_theme_stylebox_override("panel", _sb(Color(0.035, 0.085, 0.085, 0.94), Color(1.0, 0.78, 0.36, 0.75), 13, 1, Vector4(12, 12, 9, 9)))
	hud_root.add_child(goal_card)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 3); goal_card.add_child(v)
	var top := HBoxContainer.new(); v.add_child(top)
	var cap := _make_label("NEXT CUSTOMER ORDER", 9, Color(1.0, 0.83, 0.48))
	cap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cap.mouse_filter = Control.MOUSE_FILTER_STOP; cap.mouse_default_cursor_shape = Control.CURSOR_MOVE
	cap.gui_input.connect(_on_drag_header_gui_input.bind(goal_card))
	top.add_child(cap)
	var hide := Button.new(); hide.text = "–"; hide.custom_minimum_size = Vector2(26, 24); hide.add_theme_font_size_override("font_size", 12)
	hide.pressed.connect(_hide_goal_card); top.add_child(hide)
	goal_title_label = _make_label("", 13, Color(1.0, 0.95, 0.80))
	goal_title_label.custom_minimum_size = Vector2(372 if not mobile_ui else 440, 0)
	v.add_child(goal_title_label)
	goal_detail_label = _make_label("", 10, Color(0.84, 0.94, 0.94))
	v.add_child(goal_detail_label)
	var row := HBoxContainer.new(); row.add_theme_constant_override("separation", 6); v.add_child(row)
	goal_deliver_btn = Button.new(); goal_deliver_btn.text = "Choose fish to deliver"; goal_deliver_btn.custom_minimum_size = Vector2(250, 34)
	goal_deliver_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	goal_deliver_btn.add_theme_font_size_override("font_size", 11)
	goal_deliver_btn.pressed.connect(_on_goal_deliver_pressed)
	row.add_child(goal_deliver_btn)
	var more := Button.new(); more.text = "All orders"; more.custom_minimum_size = Vector2(92, 34); more.add_theme_font_size_override("font_size", 10)
	more.pressed.connect(_open_orders_panel); row.add_child(more)
	_scale_ui_fonts(goal_card)

func _goal_card_relayout() -> void:
	if goal_card == null:
		return
	goal_card.reset_size()
	if not goal_user_moved:
		var vp := get_viewport().get_visible_rect().size
		goal_card.position = Vector2(maxf(292.0, (vp.x - goal_card.size.x) * 0.5), 136.0 if mobile_ui else 84.0)

func _refresh_goal_card() -> void:
	if active_record.is_empty():
		return
	TSModel.ensure_orders(active_record)
	_ensure_goal_card()
	var panel_open: bool = orders_panel != null and orders_panel.visible
	goal_card.visible = not goal_hidden and not photo_mode and not panel_open and not (focus_tools_panel != null and focus_tools_panel.visible)
	if not goal_card.visible:
		return
	var sim: Dictionary = active_record["sim"]
	var orders: Array = sim.get("orders", [])
	var slots: int = TSModel.order_slots(active_record)
	var pick := -1
	for i in range(mini(slots, orders.size())):
		if not _order_done(orders[i]):
			pick = i
			break
	if pick < 0:
		goal_title_label.text = "All orders delivered ✓"
		goal_detail_label.text = _wrap_card_text("New customers arrive tomorrow. Feed, breed and discover new strains to prepare.", 48 if not mobile_ui else 58)
		goal_deliver_btn.disabled = true
		goal_deliver_btn.text = "Come back tomorrow"
		_goal_card_relayout()
		return
	var order: Dictionary = orders[pick]
	var need: int = _order_need(order)
	var done_n: int = int(order.get("delivered_count", 0))
	var eligible: int = TSModel.order_matches_count(active_record, order)
	var remaining: int = maxi(0, need - done_n)
	var lvl := TSModel.reputation_level(active_record)
	goal_title_label.text = _wrap_card_text(_order_title_text(order), 48 if not mobile_ui else 60)
	var gift_txt: String = str(TSData.ORNAMENTS.get(str(order.get("bonus_ornament", "")), {}).get("label", "ornament"))
	goal_detail_label.text = _wrap_card_text("%s\nReward +%d coins · +%d rep each · eligible fish %d/%d · REP %d (%s)\nCustomer gift: %s ornament" % [_order_req_text(order), int(order.get("reward_coins", 50)), int(order.get("reward_rep", 15)), eligible, remaining, int(lvl["rep"]), str(lvl["title"]), gift_txt], 52 if not mobile_ui else 62)
	goal_deliver_btn.disabled = eligible < remaining
	goal_deliver_btn.text = "Choose fish to deliver (%d/%d)" % [done_n, need] if eligible >= remaining else "Need %d more matching fish" % maxi(0, remaining - eligible)
	goal_deliver_btn.set_meta("order_index", pick)
	_goal_card_relayout()

func _on_goal_deliver_pressed() -> void:
	if goal_deliver_btn == null:
		return
	var idx: int = int(goal_deliver_btn.get_meta("order_index", -1))
	if idx >= 0:
		_start_order_delivery(idx)

func _ensure_orders_panel() -> void:
	if orders_panel != null:
		return
	orders_panel = PanelContainer.new()
	orders_panel.visible = false
	orders_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	orders_panel.add_theme_stylebox_override("panel", _sb(Color(0.03, 0.075, 0.085, 0.985), Color(1.0, 0.80, 0.42, 0.62), 13, 1, Vector4(14, 14, 12, 12)))
	hud_root.add_child(orders_panel)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); orders_panel.add_child(v)
	var head := HBoxContainer.new(); v.add_child(head)
	var title := _make_label("CUSTOMER ORDERS", 17, Color(1.0, 0.91, 0.66))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.mouse_filter = Control.MOUSE_FILTER_STOP; title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	title.gui_input.connect(_on_drag_header_gui_input.bind(orders_panel)); head.add_child(title)
	var x := Button.new(); x.text = "Close"; x.custom_minimum_size = Vector2(68, 32); x.pressed.connect(_close_orders_panel); head.add_child(x)
	orders_summary_label = _make_label("", 11, Color(1.0, 0.92, 0.75)); v.add_child(orders_summary_label)
	orders_rep_bar = ProgressBar.new(); orders_rep_bar.custom_minimum_size = Vector2(0, 14); orders_rep_bar.show_percentage = false; v.add_child(orders_rep_bar)
	orders_hint_label = _make_label("Deliver matching adult fish. Each order pays coins + reputation; higher reputation unlocks more order slots and a Care Shop discount. New orders refresh each real day.", 9, MUTED_COLOR)
	v.add_child(orders_hint_label)
	orders_list_box = VBoxContainer.new(); orders_list_box.add_theme_constant_override("separation", 5); v.add_child(orders_list_box)
	_scale_ui_fonts(orders_panel)

func _open_orders_panel() -> void:
	if active_record.is_empty():
		return
	TSModel.ensure_orders(active_record)
	_ensure_orders_panel()
	goal_hidden = false
	if goal_card != null: goal_card.visible = false
	_refresh_orders_panel()
	orders_panel.visible = true
	var vp := get_viewport().get_visible_rect().size
	orders_panel.size = Vector2(minf(760.0 if mobile_ui else 620.0, vp.x - 20.0), minf(680.0, vp.y - 28.0))
	orders_panel.reset_size()
	var actual: Vector2 = orders_panel.size
	orders_panel.position = Vector2(maxf(4.0, (vp.x - actual.x) * 0.5), maxf(4.0, (vp.y - actual.y) * 0.5))
	orders_panel.visible = true
	wake()

func _close_orders_panel() -> void:
	if orders_panel != null:
		orders_panel.visible = false
	goal_hidden = false
	_refresh_goal_card()

func _refresh_orders_panel() -> void:
	if orders_panel == null or active_record.is_empty():
		return
	TSModel.ensure_orders(active_record)
	var sim: Dictionary = active_record["sim"]
	var orders: Array = sim.get("orders", [])
	var slots: int = TSModel.order_slots(active_record)
	var lvl := TSModel.reputation_level(active_record)
	var next_txt: String = ("next level at %d REP" % int(lvl["next"])) if int(lvl["next"]) > 0 else "maximum reputation level reached"
	var disc: int = int(round(TSModel.shop_discount(active_record) * 100.0))
	orders_summary_label.text = "REPUTATION %d  ·  %s  ·  %s  ·  completed orders %d%s" % [int(lvl["rep"]), str(lvl["title"]), next_txt, int(sim.get("ordersCompleted", 0)), ("  ·  Care Shop −%d%%" % disc if disc > 0 else "")]
	if orders_rep_bar != null:
		orders_rep_bar.max_value = float(lvl["next"]) if int(lvl["next"]) > 0 else float(TSModel.REP_THRESHOLDS[TSModel.REP_THRESHOLDS.size() - 1])
		orders_rep_bar.value = float(lvl["rep"])
	for ch in orders_list_box.get_children():
		orders_list_box.remove_child(ch); ch.queue_free()
	for i in range(orders.size()):
		var order: Dictionary = orders[i]
		var locked: bool = i >= slots
		var row_panel := PanelContainer.new()
		row_panel.add_theme_stylebox_override("panel", _sb(Color(0.075, 0.12, 0.12, 0.92) if not locked else Color(0.055, 0.07, 0.08, 0.82), Color(0.45, 0.66, 0.64, 0.4) if not locked else Color(0.3, 0.38, 0.42, 0.35), 8, 1, Vector4(9, 9, 7, 7)))
		orders_list_box.add_child(row_panel)
		var row := VBoxContainer.new(); row.add_theme_constant_override("separation", 2); row_panel.add_child(row)
		if locked:
			var need_rep: int = int(TSModel.REP_THRESHOLDS[slots]) if slots < TSModel.REP_THRESHOLDS.size() else 300
			row.add_child(_make_label("LOCKED ORDER SLOT — reach REP %d to unlock (%s)" % [need_rep, str(TSModel.REP_TITLES[mini(slots, TSModel.REP_TITLES.size() - 1)])], 10, Color(0.64, 0.72, 0.78)))
			continue
		var need: int = _order_need(order)
		var done_n: int = int(order.get("delivered_count", 0))
		var eligible: int = TSModel.order_matches_count(active_record, order)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); row.add_child(h)
		var info := VBoxContainer.new(); info.size_flags_horizontal = Control.SIZE_EXPAND_FILL; info.add_theme_constant_override("separation", 1); h.add_child(info)
		var done_txt: String = "  ·  DELIVERED ✓" if _order_done(order) else "  ·  progress %d/%d" % [done_n, need]
		info.add_child(_make_label(_order_title_text(order) + done_txt, 12, Color(1.0, 0.93, 0.72) if not _order_done(order) else Color(0.62, 0.95, 0.70)))
		info.add_child(_make_label(_order_req_text(order), 10, Color(0.86, 0.95, 1.0)))
		var discount_txt: String = "  (after −%d%% rep discount)" % disc if disc > 0 else ""
		var gift_lab: String = str(TSData.ORNAMENTS.get(str(order.get("bonus_ornament", "")), {}).get("label", "ornament"))
		info.add_child(_make_label("Reward per fish: +%d coins · +%d REP · matching fish: %d%s · gift: %s" % [int(order.get("reward_coins", 50)), int(order.get("reward_rep", 15)), eligible, discount_txt, gift_lab], 9, MUTED_COLOR))
		var b := Button.new(); b.custom_minimum_size = Vector2(128, 42)
		if _order_done(order):
			b.text = "Delivered ✓"; b.disabled = true
		elif eligible >= maxi(1, need - done_n):
			b.text = "Choose fish\n(%d/%d)" % [done_n, need]
			b.pressed.connect(_start_order_delivery.bind(i))
		else:
			b.text = "Need %d fish" % maxi(1, need - done_n - eligible); b.disabled = true
		h.add_child(b)
	_scale_ui_fonts(orders_panel)

func _start_order_delivery(index: int) -> void:
	if active_record.is_empty():
		return
	TSModel.ensure_orders(active_record)
	var orders: Array = active_record["sim"].get("orders", [])
	if index < 0 or index >= orders.size() or _order_done(orders[index]):
		return
	order_deliver_index = index
	_close_orders_panel()
	_open_fish_chooser("deliver")

func _open_ornament_shop() -> void:
	if active_record.is_empty():
		return
	_ensure_ornament_shop_panel()
	_refresh_ornament_shop()
	var vp := get_viewport().get_visible_rect().size
	ornament_panel.size = Vector2(minf(620.0, vp.x - 24.0), 0.0)
	ornament_panel.reset_size()
	ornament_panel.size = ornament_panel.get_combined_minimum_size()
	ornament_panel.position = Vector2(maxf(4.0, (vp.x - ornament_panel.size.x) * 0.5), maxf(10.0, (vp.y - ornament_panel.size.y) * 0.5))
	ornament_panel.visible = true
	wake()

func _ensure_ornament_shop_panel() -> void:
	if ornament_panel != null:
		return
	ornament_panel = PanelContainer.new()
	ornament_panel.visible = false
	ornament_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	ornament_panel.add_theme_stylebox_override("panel", _sb(Color(0.045, 0.07, 0.075, 0.985), Color(1.0, 0.80, 0.50, 0.62), 13, 1, Vector4(14, 14, 12, 12)))
	hud_root.add_child(ornament_panel)
	var v := VBoxContainer.new(); v.add_theme_constant_override("separation", 6); ornament_panel.add_child(v)
	var head := HBoxContainer.new(); v.add_child(head)
	var title := _make_label("ORNAMENT SHOP", 17, Color(1.0, 0.90, 0.66))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.mouse_filter = Control.MOUSE_FILTER_STOP; title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	title.gui_input.connect(_on_drag_header_gui_input.bind(ornament_panel)); head.add_child(title)
	var x := Button.new(); x.text = "Close"; x.custom_minimum_size = Vector2(68, 32); x.pressed.connect(func(): ornament_panel.visible = false); head.add_child(x)
	ornament_summary_label = _make_label("", 11, Color(1.0, 0.92, 0.76)); v.add_child(ornament_summary_label)
	ornament_list_box = VBoxContainer.new(); ornament_list_box.add_theme_constant_override("separation", 5); v.add_child(ornament_list_box)
	v.add_child(_make_label("Owned ornaments appear as ★ items in the Aquascape Editor palette. Customers also gift ornaments when an order is fully delivered.", 9, MUTED_COLOR))
	_scale_ui_fonts(ornament_panel)

func _refresh_ornament_shop() -> void:
	if ornament_panel == null or active_record.is_empty():
		return
	var sim: Dictionary = active_record["sim"]
	var owned: Array = sim.get("ownedOrnaments", []) if sim.get("ownedOrnaments", null) is Array else []
	ornament_summary_label.text = "Coins: %d  ·  Owned ornaments: %d / %d  ·  Fish Shop & Decor are now part of the coin loop." % [int(sim.get("coins", 0)), owned.size(), TSData.ORNAMENT_ORDER.size()]
	for ch in ornament_list_box.get_children():
		ornament_list_box.remove_child(ch); ch.queue_free()
	for oid in TSData.ORNAMENT_ORDER:
		var od: Dictionary = TSData.ORNAMENTS[oid]
		var rowp := PanelContainer.new()
		rowp.add_theme_stylebox_override("panel", _sb(Color(0.07, 0.10, 0.10, 0.92), Color(0.45, 0.56, 0.56, 0.35), 8, 1, Vector4(9, 9, 6, 6)))
		ornament_list_box.add_child(rowp)
		var h := HBoxContainer.new(); h.add_theme_constant_override("separation", 8); rowp.add_child(h)
		var info := VBoxContainer.new(); info.size_flags_horizontal = Control.SIZE_EXPAND_FILL; info.add_theme_constant_override("separation", 1); h.add_child(info)
		var is_owned: bool = owned.has(oid)
		info.add_child(_make_label("%s  ·  %d coins%s" % [str(od["label"]), int(od["price"]), "  ·  OWNED ✓" if is_owned else ""], 12, Color(0.66, 1.0, 0.72) if is_owned else Color(1.0, 0.92, 0.72)))
		info.add_child(_make_label(str(od["desc"]), 10, Color(0.80, 0.91, 0.95)))
		var b := Button.new(); b.custom_minimum_size = Vector2(112, 36)
		if is_owned:
			b.text = "Owned ✓"; b.disabled = true
		else:
			b.text = "Buy — %d" % int(od["price"]); b.disabled = int(sim.get("coins", 0)) < int(od["price"])
			b.pressed.connect(_on_buy_ornament.bind(str(oid)))
		h.add_child(b)
	_scale_ui_fonts(ornament_panel)

func _on_buy_ornament(oid: String) -> void:
	if active_record.is_empty():
		return
	var res := TSModel.buy_ornament(active_record, oid)
	if bool(res.get("ok", false)):
		_set_msg("Bought %s for %d coins — find it in the ★ Aquascape Editor palette." % [str(res.get("label", "ornament")), int(res.get("cost", 0))])
		if sound != null: sound.play("ui_click")
		_populate_editor_palette()
	else:
		_set_msg("Ornament shop: " + str(res.get("reason", "Cannot buy.")))
	_refresh_ornament_shop()
	_check_achievements_now()
	_check_guide_now()
	_persist(true)

func _build_care_level_overlay() -> void:
	care_level_overlay = PanelContainer.new()
	care_level_overlay.visible = false
	care_level_overlay.size = Vector2(580, 380) if mobile_ui else Vector2(430, 280)
	care_level_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	care_level_overlay.add_theme_stylebox_override("panel", _sb(Color(0.045, 0.13, 0.11, 0.98), Color(1.0, 0.84, 0.38, 0.85), 16, 2, Vector4(22, 22, 18, 18)))
	hud_root.add_child(care_level_overlay)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	care_level_overlay.add_child(v)
	var top := _make_label("★  CARE LEVEL UP!  ★", 22, Color(1.0, 0.88, 0.45))
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(top)
	care_level_title_label = _make_label("Tender Keeper", 26, Color(0.82, 1.0, 0.80))
	care_level_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(care_level_title_label)
	care_level_sub_label = _make_label("Care Level 2", 14, Color(0.80, 0.94, 0.96))
	care_level_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(care_level_sub_label)
	care_level_reward_label = _make_label("", 13, Color(0.96, 0.92, 0.78))
	care_level_reward_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	care_level_reward_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(care_level_reward_label)
	var cont := Button.new()
	cont.text = "Continue"
	cont.custom_minimum_size.y = 40
	cont.pressed.connect(_hide_care_level_up)
	v.add_child(cont)

func _show_care_level_up(level: int) -> void:
	if care_level_overlay == null:
		return
	care_level_serial += 1
	var serial := care_level_serial
	care_level_title_label.text = TSModel.care_title(level)
	care_level_sub_label.text = "Care Level %d reached!" % level
	care_level_reward_label.text = "New title unlocked: %s\nKeep feeding well, changing water and caring for plants to reach the next level." % TSModel.care_title(level)
	var vp := get_viewport().get_visible_rect().size
	care_level_overlay.position = Vector2((vp.x - care_level_overlay.size.x) * 0.5, maxf(40.0, (vp.y - care_level_overlay.size.y) * 0.42))
	care_level_overlay.visible = true
	if sound != null:
		sound.play("level_up")
	get_tree().create_timer(4.5).timeout.connect(func():
		if serial == care_level_serial and care_level_overlay != null:
			care_level_overlay.visible = false)

func _hide_care_level_up() -> void:
	care_level_serial += 1
	if care_level_overlay != null:
		care_level_overlay.visible = false

func _tank_grade_text() -> String:
	if active_record.is_empty():
		return ""
	var sim: Dictionary = active_record["sim"]
	var water := 100.0
	water -= clampf((float(sim.get("nh3", 0.0)) - 0.03) * 500.0, 0.0, 45.0)
	water -= clampf((float(sim.get("no2", 0.0)) - 0.02) * 500.0, 0.0, 35.0)
	if float(sim.get("o2", 7.5)) < 6.5:
		water -= (6.5 - float(sim.get("o2", 7.5))) * 12.0
	if float(sim.get("co2", 3.0)) > 32.0:
		water -= minf(20.0, (float(sim.get("co2", 3.0)) - 32.0) * 0.8)
	water = clampf(water, 0.0, 100.0)
	var plant_avg := 0.0
	for pk in TSData.PLANT_ORDER:
		plant_avg += float(active_record["plantHealth"].get(pk, 0.85))
	plant_avg = plant_avg / float(TSData.PLANT_ORDER.size()) * 100.0
	var health_sum := 0.0
	var alive_n := 0
	for ind in active_record.get("individuals", []):
		if ind is Dictionary and bool(ind.get("alive", true)):
			health_sum += float(ind.get("health", 1.0)) * 100.0
			alive_n += 1
	var fish_avg: float = health_sum / float(maxi(1, alive_n)) if alive_n > 0 else 0.0
	var stock := TSModel.stocking_status(active_record)
	if bool(stock["over"]):
		water = maxf(0.0, water - 20.0)
	var total: float = water * 0.4 + plant_avg * 0.3 + fish_avg * 0.3
	var grade := "D"
	if total >= 92.0:
		grade = "A+"
	elif total >= 84.0:
		grade = "A"
	elif total >= 75.0:
		grade = "B"
	elif total >= 65.0:
		grade = "C"
	return "TANK GRADE %s · water %d · plants %d · fish %d" % [grade, int(round(water)), int(round(plant_avg)), int(round(fish_avg))]

func _build_missions_panel() -> void:
	missions_panel = PanelContainer.new()
	missions_panel.custom_minimum_size = Vector2(470 if mobile_ui else 310, 0)
	missions_panel.add_theme_stylebox_override("panel", _sb(Color(0.035, 0.105, 0.10, 0.94), Color(0.55, 0.92, 0.68, 0.42), 12, 1, Vector4(12, 12, 9, 9)))
	hud_root.add_child(missions_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	missions_panel.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var title := _make_label("FIRST AQUARIUM  ⋮⋮", 12, Color(0.74, 1.0, 0.80))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.mouse_filter = Control.MOUSE_FILTER_STOP
	title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	title.tooltip_text = "Drag to move · tap ▾ to collapse missions"
	title.gui_input.connect(_on_drag_header_gui_input.bind(missions_panel))
	head.add_child(title)
	missions_toggle_btn = Button.new()
	missions_toggle_btn.text = "▾"
	missions_toggle_btn.custom_minimum_size = Vector2(44, 34)
	missions_toggle_btn.add_theme_font_size_override("font_size", 17)
	missions_toggle_btn.add_theme_stylebox_override("normal", btn_flat_style)
	missions_toggle_btn.add_theme_stylebox_override("hover", btn_flat_hover)
	missions_toggle_btn.add_theme_stylebox_override("pressed", btn_flat_hover)
	missions_toggle_btn.pressed.connect(_toggle_missions_collapsed)
	head.add_child(missions_toggle_btn)
	missions_close_btn = Button.new()
	missions_close_btn.text = "Close guide ×"
	missions_close_btn.tooltip_text = "Close completed guide (Missions button reopens it)"
	missions_close_btn.custom_minimum_size = Vector2(132, 34)
	missions_close_btn.add_theme_font_size_override("font_size", 12)
	missions_close_btn.visible = false
	missions_close_btn.pressed.connect(_close_missions_guide)
	head.add_child(missions_close_btn)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 5)
	v.add_child(body)
	missions_body = body
	var sub := _make_label("A guided first tank. Complete these steps to learn the controls — each gives Care XP.", 10, Color(0.72, 0.88, 0.82))
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(sub)
	missions_progress_label = _make_label("0 / 5 complete", 12, Color(0.86, 1.0, 0.78))
	body.add_child(missions_progress_label)
	missions_list = VBoxContainer.new()
	missions_list.add_theme_constant_override("separation", 3)
	body.add_child(missions_list)

func _missions_state() -> Dictionary:
	if active_record.is_empty():
		return {}
	var sim: Dictionary = active_record["sim"]
	if not (sim.get("missions", null) is Dictionary):
		sim["missions"] = {"feed": false, "water": false, "add": false, "plants": false, "fry": false, "bonus": false, "guide_closed": false}
	for k in ["feed", "water", "add", "plants", "fry", "bonus", "guide_closed"]:
		if not sim["missions"].has(k):
			sim["missions"][k] = false
	return sim["missions"]

func _refresh_missions_panel() -> void:
	if missions_list == null or active_record.is_empty():
		return
	var m := _missions_state()
	var tasks := [
		["feed", "Feed the fish once"],
		["water", "Change some water (Water %)"],
		["add", "Add a new fish to the tank"],
		["plants", "Get plant health above 80%"],
		["fry", "Welcome your first fry"]
	]
	for ch in missions_list.get_children():
		missions_list.remove_child(ch)
		ch.queue_free()
	var done := 0
	for t in tasks:
		var ok: bool = bool(m.get(str(t[0]), false))
		if ok:
			done += 1
		var row := _make_label(("✓  " if ok else "○  ") + str(t[1]), 12, Color(0.62, 1.0, 0.68) if ok else Color(0.80, 0.90, 0.90))
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.custom_minimum_size.x = 280
		missions_list.add_child(row)
	missions_progress_label.text = "%d / %d complete%s" % [done, tasks.size(), "  ·  COMPLETE!" if done == tasks.size() else ""]
	missions_progress_label.add_theme_color_override("font_color", Color(0.62, 1.0, 0.68) if done == tasks.size() else Color(0.86, 1.0, 0.78))
	if done == tasks.size():
		var sep := HSeparator.new()
		missions_list.add_child(sep)
		var next_title := _make_label("NEXT THINGS TO DO", 11, Color(1.0, 0.88, 0.58))
		missions_list.add_child(next_title)
		for line in _next_goals_text():
			var nl := _make_label(str(line), 11, Color(0.82, 0.92, 0.92))
			nl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nl.custom_minimum_size.x = 280
			missions_list.add_child(nl)
	var fw := _make_label("FRY WATCH: " + _breeding_watch_text(), 11, Color(1.0, 0.80, 0.62))
	fw.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	fw.custom_minimum_size.x = 280
	missions_list.add_child(fw)
	if missions_close_btn != null:
		missions_close_btn.visible = done == tasks.size()

func _next_goals_text() -> Array:
	var inds: Array = active_record.get("individuals", [])
	var raised := 0
	var gen2 := 0
	var healthy := 0
	var alive := 0
	for ind in inds:
		if ind is Dictionary and bool(ind.get("alive", true)):
			alive += 1
			if float(ind.get("health", 1.0)) >= 0.80:
				healthy += 1
			if int(ind.get("generation", 0)) > 0 and str(ind.get("stage", "")) == "adult":
				raised += 1
			if int(ind.get("generation", 0)) >= 2:
				gen2 += 1
	var sim: Dictionary = active_record["sim"]
	var water_ok: bool = float(sim.get("nh3", 0.0)) < 0.05 and float(sim.get("no2", 0.0)) < 0.05
	return [
		("✓ " if raised > 0 else "○ ") + "Raise a fry to adult" + (" (%d)" % raised if raised > 0 else ""),
		("✓ " if gen2 > 0 else "○ ") + "Breed a second generation" + (" (%d)" % gen2 if gen2 > 0 else ""),
		("✓ " if healthy == alive and alive > 0 else "○ ") + "Keep every fish above 80%% health (%d/%d)" % [healthy, alive],
		("✓ " if water_ok else "○ ") + "Keep NH₃ and NO₂ below 0.05 ppm",
		"Try another aquascape preset or create a new tank from My Tanks"
	]

func _breeding_watch_text() -> String:
	var inds: Array = active_record.get("individuals", [])
	var males: Array = []
	var gravid: Array = []
	var ready_f: Array = []
	for ind in inds:
		if not (ind is Dictionary) or not bool(ind.get("alive", true)) or str(ind.get("stage", "")) != "adult":
			continue
		if str(ind.get("sex", "F")) == "M" and float(ind.get("health", 1.0)) > 0.45:
			males.append(ind)
		elif str(ind.get("sex", "F")) == "F" and float(ind.get("health", 1.0)) > 0.55:
			if float(ind.get("gravid_days", 0.0)) > 0.0:
				var due: float = maxf(0.0, 3.0 - float(ind.get("gravid_days", 0.0)))
				var sire := str(ind.get("gravid_sire", ""))
				var sire_name := ""
				for mm in males:
					if str(mm.get("id", "")) == sire:
						sire_name = str(mm.get("name", "male"))
				gravid.append("%s (due ~%.1f days%s)" % [str(ind.get("name", "female")), due, (", sire " + sire_name) if not sire_name.is_empty() else ""])
			elif float(ind.get("breed_cooldown", 0.0)) <= 0.0:
				ready_f.append(str(ind.get("name", "female")))
	if not gravid.is_empty():
		return "GRAVID — will give fry: " + ", ".join(gravid) + "."
	if not males.is_empty() and not ready_f.is_empty():
		return "No gravid female yet. Adult male %s + ready females: %s — they pair automatically when healthy." % [str(males[0].get("name", "male")), ", ".join(ready_f)]
	return "Need a healthy adult male and adult female in the tank to produce fry."

func _close_missions_guide() -> void:
	if active_record.is_empty():
		return
	var m := _missions_state()
	m["guide_closed"] = true
	if missions_panel != null:
		missions_panel.visible = false
	_persist(true)

func _complete_mission(key: String) -> void:
	if active_record.is_empty():
		return
	var m := _missions_state()
	if bool(m.get(key, false)):
		return
	m[key] = true
	var reward := TSModel.add_care_xp(active_record, 15.0)
	if sound != null:
		if bool(reward["leveled_up"]):
			sound.play("level_up")
		else:
			sound.play("ui_click")
	_set_msg("Mission complete: %s  ·  +15 Care XP%s" % [_mission_label(key), "  ·  LEVEL UP!" if bool(reward["leveled_up"]) else ""])
	if not bool(m.get("bonus", false)) and bool(m.get("feed", false)) and bool(m.get("water", false)) and bool(m.get("add", false)) and bool(m.get("plants", false)) and bool(m.get("fry", false)):
		m["bonus"] = true
		TSModel.add_care_xp(active_record, 50.0)
		if sound != null:
			sound.play("level_up")
		_set_msg("FIRST AQUARIUM COMPLETE! All 5 missions done · +50 bonus Care XP")
	_refresh_missions_panel()
	_update_stats_ui()
	_persist(true)

func _mission_label(key: String) -> String:
	return str({"feed": "Feed the fish", "water": "Water change", "add": "Added a fish", "plants": "Thriving plants", "fry": "First fry"}.get(key, key))

func _toggle_missions_panel() -> void:
	if missions_panel == null:
		return
	missions_panel.visible = not missions_panel.visible
	if missions_panel.visible:
		_refresh_missions_panel()
	wake()

func _toggle_missions_collapsed() -> void:
	if missions_panel == null:
		return
	missions_collapsed = not missions_collapsed
	missions_body.visible = not missions_collapsed
	missions_toggle_btn.text = "▸" if missions_collapsed else "▾"
	missions_panel.size = Vector2.ZERO
	missions_panel.reset_size()
	missions_panel.size = missions_panel.get_combined_minimum_size()
	_layout_ui()

func _build_fish_chooser() -> void:
	fish_chooser = PanelContainer.new()
	fish_chooser.visible = false
	fish_chooser.size = Vector2(580, 470)
	fish_chooser.mouse_filter = Control.MOUSE_FILTER_STOP
	fish_chooser.add_theme_stylebox_override("panel", _sb(Color(0.016, 0.078, 0.11, 0.98), Color(0.47, 0.86, 1.0, 0.45), 12, 1, Vector4(14, 14, 10, 10)))
	hud_root.add_child(fish_chooser)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	fish_chooser.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	fish_chooser_title = _make_label("Choose a fish", 16, Color(0.875, 0.965, 1.0))
	fish_chooser_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fish_chooser_title.mouse_filter = Control.MOUSE_FILTER_STOP
	fish_chooser_title.mouse_default_cursor_shape = Control.CURSOR_MOVE
	fish_chooser_title.tooltip_text = "Drag this title bar to move the chooser"
	fish_chooser_title.gui_input.connect(_on_drag_header_gui_input.bind(fish_chooser))
	head.add_child(fish_chooser_title)
	var x := Button.new()
	x.text = "Close"
	x.custom_minimum_size.y = 24
	x.pressed.connect(_close_fish_chooser)
	head.add_child(x)
	var sub := _make_label("Tap the exact fish you want to act on. The list shows every living fish in this tank.", 10, MUTED_COLOR)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(sub)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	v.add_child(scroll)
	fish_chooser_list = VBoxContainer.new()
	fish_chooser_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fish_chooser_list.add_theme_constant_override("separation", 4)
	scroll.add_child(fish_chooser_list)

func _open_fish_chooser(mode: String) -> void:
	if active_record.is_empty() or fish_chooser == null:
		return
	fish_chooser_mode = mode
	fish_chooser_title.text = "Rehome fish — choose one" if mode == "rehome" else ("Remove fish — choose one" if mode == "remove" else "Deliver fish — choose matching fish")
	var deliver_order := {}
	if mode == "deliver":
		var ord_list: Array = active_record["sim"].get("orders", [])
		if order_deliver_index < 0 or order_deliver_index >= ord_list.size():
			return
		deliver_order = ord_list[order_deliver_index]
		fish_chooser_title.text = "Deliver to %s — %s" % [str(deliver_order.get("customer", "customer")), _order_req_text(deliver_order)]
	for ch in fish_chooser_list.get_children():
		ch.queue_free()
	var inds: Array = active_record.get("individuals", [])
	var rows: Array = []
	for ind in inds:
		if ind is Dictionary and bool(ind.get("alive", true)):
			if mode == "deliver" and not TSModel.order_matches(ind, deliver_order.get("req", {})):
				continue
			rows.append(ind)
	rows.sort_custom(func(a, b): return float(a.get("age_days", 0.0)) > float(b.get("age_days", 0.0)))
	for ind in rows:
		var b := Button.new()
		var icon_path: String = "res://assets/ui/fish_icons/fish_%02d.png" % (int(ind.get("template", 0)) + 1)
		if ResourceLoader.exists(icon_path):
			b.icon = load(icon_path)
		b.text = "%s  ·  %s %s  ·  %.1f d  ·  %.1f cm  ·  health %d%%  ·  gen %d" % [
			str(ind.get("name", "Molly")), str(ind.get("sex", "F")), str(ind.get("stage", "adult")),
			float(ind.get("age_days", 0.0)), float(ind.get("length", 0.0)) * 10.0,
			int(round(float(ind.get("health", 1.0)) * 100.0)), int(ind.get("generation", 0))]
		if str(ind.get("sex", "F")) == "F" and str(ind.get("stage", "")) == "adult" and float(ind.get("gravid_days", 0.0)) > 0.0:
			b.text += "  ·  GRAVID ~%.1f d to fry" % maxf(0.0, 3.0 - float(ind.get("gravid_days", 0.0)))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = 76 if mobile_ui else 62
		b.add_theme_font_size_override("font_size", 11)
		b.pressed.connect(_on_fish_chosen.bind(str(ind.get("id", ""))))
		fish_chooser_list.add_child(b)
	if rows.is_empty():
		fish_chooser_list.add_child(_make_label(("No matching fish. Breed or grow a suitable adult fish first." if mode == "deliver" else "No living fish in this tank."), 12, MUTED_COLOR))
	_scale_ui_fonts(fish_chooser)
	var vp := get_viewport().get_visible_rect().size
	fish_chooser.size = Vector2(minf(760.0 if mobile_ui else 580.0, vp.x - 24.0), minf(600.0 if mobile_ui else 470.0, vp.y - 40.0))
	fish_chooser.position = Vector2((vp.x - fish_chooser.size.x) * 0.5, (vp.y - fish_chooser.size.y) * 0.5)
	fish_chooser.visible = true
	wake()

func _close_fish_chooser() -> void:
	if fish_chooser != null:
		fish_chooser.visible = false

func _on_drag_header_gui_input(event: InputEvent, panel: Control) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_drag_panel = panel
		_drag_offset = panel.position - (event as InputEventMouseButton).global_position
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenTouch and event.pressed:
		_drag_panel = panel
		_drag_offset = panel.position - (event as InputEventScreenTouch).position
		get_viewport().set_input_as_handled()

func _input(event: InputEvent) -> void:
	if _drag_panel == null:
		return
	if event is InputEventMouseMotion:
		if ((event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
			_drag_panel.position = (event as InputEventMouseMotion).global_position + _drag_offset
			_mark_panel_moved(_drag_panel)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_drag_panel = null
	elif event is InputEventScreenDrag:
		_drag_panel.position += (event as InputEventScreenDrag).relative
		_mark_panel_moved(_drag_panel)
	elif event is InputEventScreenTouch and not event.pressed:
		_drag_panel = null

func _mark_panel_moved(panel: Control) -> void:
	if panel == stats_panel:
		stats_user_moved = true
	elif panel == setup_panel:
		setup_user_moved = true
	elif panel == missions_panel:
		missions_user_moved = true
	elif panel == goal_card:
		goal_user_moved = true

func _toggle_stats_collapsed() -> void:
	stats_collapsed = not stats_collapsed
	stats_body.visible = not stats_collapsed
	stats_toggle_btn.text = "▸" if stats_collapsed else "▾"
	stats_panel.size = Vector2.ZERO
	stats_panel.reset_size()
	stats_panel.size = stats_panel.get_combined_minimum_size()
	_layout_ui()

func _toggle_setup_collapsed() -> void:
	setup_collapsed = not setup_collapsed
	setup_body.visible = not setup_collapsed
	setup_toggle_btn.text = "▸" if setup_collapsed else "▾"
	setup_panel.size = Vector2.ZERO
	setup_panel.reset_size()
	setup_panel.size = setup_panel.get_combined_minimum_size()
	_layout_ui()

func _graphics_presets() -> Array:
	return [
		{"name": "Performance", "scale": 1.0, "msaa": Viewport.MSAA_DISABLED, "shadows": false, "effects": false},
		{"name": "Balanced", "scale": 1.0, "msaa": Viewport.MSAA_2X, "shadows": true, "effects": true},
		{"name": "High", "scale": 1.0, "msaa": Viewport.MSAA_4X, "shadows": true, "effects": true}
	]

func _open_graphics_settings() -> void:
	if graphics_overlay == null:
		graphics_overlay = PanelContainer.new()
		graphics_overlay.size = Vector2(560, 410) if mobile_ui else Vector2(380, 270)
		graphics_overlay.add_theme_stylebox_override("panel", _sb(Color(0.016, 0.078, 0.11, 0.98), Color(0.47, 0.86, 1.0, 0.45), 12, 1, Vector4(14, 14, 12, 12)))
		hud_root.add_child(graphics_overlay)
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 9)
		graphics_overlay.add_child(v)
		var head := HBoxContainer.new()
		v.add_child(head)
		var title := _make_label("GRAPHICS SETTINGS", 16, Color(0.875, 0.965, 1.0))
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		head.add_child(title)
		var x := Button.new(); x.text = "Close"; x.custom_minimum_size.y = 24; x.pressed.connect(func(): graphics_overlay.visible = false); head.add_child(x)
		var row := HBoxContainer.new(); v.add_child(row)
		var pl := _make_label("Quality", 12, MUTED_COLOR); pl.custom_minimum_size.x = 120; row.add_child(pl)
		graphics_preset_btn = OptionButton.new(); graphics_preset_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		for p in _graphics_presets():
			graphics_preset_btn.add_item(str(p["name"]))
		row.add_child(graphics_preset_btn)
		graphics_preset_btn.item_selected.connect(_on_graphics_preset_selected)
		graphics_effects_btn = Button.new(); graphics_effects_btn.custom_minimum_size.y = 30
		graphics_effects_btn.pressed.connect(_on_graphics_effects_pressed)
		v.add_child(graphics_effects_btn)
		audio_toggle_btn = Button.new(); audio_toggle_btn.custom_minimum_size.y = 30
		audio_toggle_btn.pressed.connect(_on_audio_toggle_pressed)
		v.add_child(audio_toggle_btn)
		var arow := HBoxContainer.new(); v.add_child(arow)
		audio_label = _make_label("Volume 70%", 11, MUTED_COLOR)
		audio_label.custom_minimum_size.x = 100
		arow.add_child(audio_label)
		audio_slider = HSlider.new(); audio_slider.min_value = 0.0; audio_slider.max_value = 100.0; audio_slider.step = 5.0
		audio_slider.value = audio_volume * 100.0; audio_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		audio_slider.value_changed.connect(_on_audio_volume_changed)
		arow.add_child(audio_slider)
		graphics_status_label = _make_label("", 11, Color(0.72, 0.9, 1.0))
		graphics_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(graphics_status_label)
		var note := _make_label("Performance turns off shadows and light effects. Balanced uses shadows + effects + 2× MSAA. High adds 4× MSAA on desktop (2× on phone). 3D render scale always stays 100%. Saved automatically.", 10, MUTED_COLOR)
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(note)
	graphics_preset_btn.select(graphics_preset)
	_scale_ui_fonts(graphics_overlay)
	if audio_slider != null:
		audio_slider.set_value_no_signal(audio_volume * 100.0)
	_refresh_graphics_overlay()
	graphics_overlay.position = Vector2((get_viewport().get_visible_rect().size.x - graphics_overlay.size.x) * 0.5, 110)
	graphics_overlay.visible = true
	wake()

func _refresh_graphics_overlay() -> void:
	if graphics_effects_btn != null:
		graphics_effects_btn.text = "Light effects & particles: " + ("ON" if graphics_effects else "OFF")
	if graphics_status_label != null:
		var p: Dictionary = _graphics_presets()[graphics_preset]
		graphics_status_label.text = "Active: %s · 3D scale 100%% · MSAA %s · shadows %s · effects %s" % [
			str(p["name"]), ("OFF" if graphics_preset == 0 else ("2×" if graphics_preset == 1 or mobile_ui else "4×")),
			("ON" if bool(p["shadows"]) else "OFF"), ("ON" if graphics_effects else "OFF")]
	if audio_toggle_btn != null:
		audio_toggle_btn.text = "Sound & tank ambience: " + ("ON" if audio_enabled else "OFF")
	if audio_label != null:
		audio_label.text = "Volume %d%%" % int(round(audio_volume * 100.0))

func _on_graphics_preset_selected(index: int) -> void:
	graphics_preset = clampi(index, 0, _graphics_presets().size() - 1)
	graphics_effects = bool(_graphics_presets()[graphics_preset]["effects"])
	_apply_graphics_settings()
	_save_graphics_settings()

func _on_graphics_effects_pressed() -> void:
	graphics_effects = not graphics_effects
	_apply_graphics_settings()
	_save_graphics_settings()

func _on_audio_toggle_pressed() -> void:
	audio_enabled = not audio_enabled
	_apply_graphics_settings()
	_save_graphics_settings()

func _on_audio_volume_changed(value: float) -> void:
	audio_volume = clampf(value / 100.0, 0.0, 1.0)
	if sound != null:
		sound.set_volume(audio_volume)
	_refresh_graphics_overlay()
	_save_graphics_settings()

func _apply_graphics_settings() -> void:
	var presets := _graphics_presets()
	graphics_preset = clampi(graphics_preset, 0, presets.size() - 1)
	var p: Dictionary = presets[graphics_preset]
	var vp := get_viewport()
	if vp != null:
		# Never change 3D scaling at runtime: it made the camera/render look
		# blurry/broken on phones. Always restore full-resolution 3D.
		vp.scaling_3d_scale = 1.0
		var msaa: int = int(p["msaa"])
		if mobile_ui and msaa > Viewport.MSAA_2X:
			msaa = Viewport.MSAA_2X
		vp.msaa_3d = msaa
	for wid in worlds:
		var w: TSWorld = worlds[wid]
		if w.dir_light != null:
			w.dir_light.shadow_enabled = bool(p["shadows"])
		w.set_graphics_effects(graphics_effects)
	if sound != null:
		sound.set_enabled(audio_enabled)
		sound.set_volume(audio_volume)
	_refresh_graphics_overlay()

func _load_graphics_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load("user://tanksim_graphics.cfg") == OK:
		graphics_preset = clampi(int(cfg.get_value("graphics", "preset", 1)), 0, 2)
		graphics_effects = bool(cfg.get_value("graphics", "effects", true))
		audio_enabled = bool(cfg.get_value("audio", "enabled", true))
		audio_volume = clampf(float(cfg.get_value("audio", "volume", 0.7)), 0.0, 1.0)

func _save_graphics_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("graphics", "preset", graphics_preset)
	cfg.set_value("graphics", "effects", graphics_effects)
	cfg.set_value("audio", "enabled", audio_enabled)
	cfg.set_value("audio", "volume", audio_volume)
	cfg.save("user://tanksim_graphics.cfg")

func _on_fish_chosen(ind_id: String) -> void:
	if active_record.is_empty():
		return
	var mode := fish_chooser_mode
	if mode == "deliver":
		var res := TSModel.deliver_order(active_record, order_deliver_index, ind_id)
		_close_fish_chooser()
		order_deliver_index = -1
		if not bool(res.get("ok", false)):
			_set_msg("Order: " + str(res.get("reason", "Cannot deliver this fish.")))
			return
		active_world.sync_individuals(true)
		var msg: String = "Delivered %s to %s: +%d coins, +%d REP." % [str(res.get("name", "fish")), str(res.get("customer", "customer")), int(res.get("reward_coins", 0)), int(res.get("reward_rep", 0))]
		if str(res.get("bonus_ornament", "")) != "":
			msg += " Customer gift: %s ornament unlocked!" % str(res.get("bonus_ornament_label", "ornament"))
		elif int(res.get("bonus_extra_coins", 0)) > 0:
			msg += " Customer thank-you: +%d extra coins!" % int(res["bonus_extra_coins"])
		if bool(res.get("all_done", false)): msg += " All current orders delivered!"
		if sound != null: sound.play("level_up" if bool(res.get("all_done", false)) else "feed_plop")
		_check_achievements_now()
		_check_guide_now()
		_set_msg(msg)
		if orders_panel != null and orders_panel.visible:
			_refresh_orders_panel()
		_refresh_goal_card()
		_persist(true)
		return
	var gone := TSModel.remove_fish(active_record, mode, ind_id)
	if gone.is_empty():
		_close_fish_chooser()
		return
	_close_fish_chooser()
	active_world.sync_individuals(true)
	if mode == "rehome":
		TSModel.add_care_xp(active_record, 10.0)
		_tick_active(false)
		_set_msg("Rehomed %s. Stocking relieved · +10 Care XP" % str(gone.get("name", "a molly")))
	else:
		_tick_active(false)
		_set_msg("Removed %s from the tank." % str(gone.get("name", "a molly")))
	_persist(true)

func _build_care_panel() -> void:
	care_panel = PanelContainer.new()
	care_panel.visible = false
	care_panel.custom_minimum_size = Vector2(450 if mobile_ui else 336, 200)
	hud_root.add_child(care_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	care_panel.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var title_l := _make_label("PLANT CARE", 11, Color(0.66, 0.89, 0.96))
	title_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title_l)
	var close_btn := _small_button("x")
	close_btn.custom_minimum_size = Vector2(26, 22)
	close_btn.pressed.connect(_close_care)
	head.add_child(close_btn)
	care_scroll = ScrollContainer.new()
	care_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	care_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	care_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	care_scroll.custom_minimum_size = Vector2(0, 140)
	v.add_child(care_scroll)
	care_list_vbox = VBoxContainer.new()
	care_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	care_list_vbox.add_theme_constant_override("separation", 4)
	care_scroll.add_child(care_list_vbox)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	v.add_child(grid)
	var cs := [
		["fert", "Liquid fertilizer (0%)", _on_care_fert],
		["root", "Root tabs (30%)", _on_care_root],
		["co2", "Turn CO₂ ON", _on_care_co2],
		["light", "Light MAX", _on_care_light]
	]
	for spec in cs:
		var b := _small_button(str(spec[1]))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.custom_minimum_size.y = 24
		b.add_theme_font_size_override("font_size", 10)
		b.pressed.connect(spec[2] as Callable)
		grid.add_child(b)
		care_buttons[str(spec[0])] = b
	var note := _make_label("Root feeders: Cryptocoryne, Vallisneria, Monte Carlo. Water-column feeders: the rest. Aqua soil also feeds roots.", 10, Color(0.52, 0.72, 0.78))
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(note)

func _build_zoom_controls() -> void:
	zoom_hbox = HBoxContainer.new()
	zoom_hbox.add_theme_constant_override("separation", 8)
	hud_root.add_child(zoom_hbox)
	var minus := _small_button("−")
	minus.custom_minimum_size = Vector2(36, 36)
	minus.add_theme_font_size_override("font_size", 20)
	minus.pressed.connect(_on_zoom_out_pressed)
	zoom_hbox.add_child(minus)
	var plus := _small_button("+")
	plus.custom_minimum_size = Vector2(36, 36)
	plus.add_theme_font_size_override("font_size", 20)
	plus.pressed.connect(_on_zoom_in_pressed)
	zoom_hbox.add_child(plus)

func _on_zoom_in_pressed() -> void:
	wake()
	_zoom_by(0.85)

func _on_zoom_out_pressed() -> void:
	wake()
	_zoom_by(1.0 / 0.85)

func _build_wake_label() -> void:
	wake_label = _make_label("move mouse / tap / press key to wake", 12, Color(0.78, 0.94, 1.0, 0.65))
	wake_label.visible = false
	wake_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ui_root.add_child(wake_label)

func _on_my_tanks_pressed() -> void:
	wake()
	if library_open:
		_close_library()
	else:
		_open_library()

# ------------------------------------------------------------------ HUD state sync

func _update_power_buttons() -> void:
	if active_record.is_empty() or btn_power.is_empty():
		return
	var sim: Dictionary = active_record["sim"]
	var b_light: Button = btn_power.get("light")
	var b_filter: Button = btn_power.get("filter")
	var b_air: Button = btn_power.get("air")
	var b_co2: Button = btn_power.get("co2")
	var b_screen: Button = btn_power.get("screen")
	if b_light != null:
		b_light.tooltip_text = "Light: " + ("ON" if sim["light"] else "OFF")
		_set_button_on(b_light, bool(sim["light"]))
	if b_filter != null:
		b_filter.tooltip_text = "Filter: " + ("ON" if sim["filter"] else "OFF")
		_set_button_on(b_filter, bool(sim["filter"]))
	if b_air != null:
		b_air.tooltip_text = "Aerator: " + ("ON" if sim["air"] else "OFF")
		_set_button_on(b_air, bool(sim["air"]))
	if b_co2 != null:
		b_co2.tooltip_text = "CO₂: " + ("ON" if sim["co2On"] else "OFF")
		b_co2.disabled = sim["co2System"] == "none"
		_set_button_on(b_co2, bool(sim["co2On"]))
	if b_screen != null:
		b_screen.tooltip_text = "Exit screensaver" if screen_mode else "Screensaver"
		_set_button_on(b_screen, screen_mode)

func _set_button_on(btn: Button, on: bool) -> void:
	if btn == null:
		return
	if on:
		btn.add_theme_stylebox_override("normal", btn_on_style)
		btn.add_theme_stylebox_override("hover", btn_on_style)
		btn.add_theme_stylebox_override("pressed", btn_on_style)
	else:
		btn.remove_theme_stylebox_override("normal")
		btn.remove_theme_stylebox_override("hover")
		btn.remove_theme_stylebox_override("pressed")

func _update_equip_info() -> void:
	if equip_info_label == null or active_record.is_empty():
		return
	var sim: Dictionary = active_record["sim"]
	var tdims := TSData.dims(str(active_record["presetId"]))
	var l: Dictionary = TSData.LIGHTS.get(str(sim["lightModel"]), TSData.LIGHTS["fullSpectrum"])
	var f: Dictionary = TSData.FILTERS.get(str(sim["filterType"]), TSData.FILTERS["hob"])
	var c: Dictionary = TSData.CO2_SYSTEMS.get(str(sim["co2System"]), TSData.CO2_SYSTEMS["none"])
	var dims_s := "%d×%d×%d cm" % [int(round(tdims.x * 10.0)), int(round(tdims.z * 10.0)), int(round(tdims.y * 10.0))]
	var light_s: String = ("%d%%" % int(round(float(sim["lightDim"])))) if sim["light"] else "OFF"
	var co2_s: String = str(c["label"])
	if int(c["target"]) > 0:
		co2_s += " → %d ppm" % int(c["target"])
	equip_info_label.text = "%s · %d L water\nLight: %s · %d W · %s\nFilter: %s · %d L/h · bio %d%%\nCO₂: %s" % [
		dims_s, TSModel.water_liters(active_record), str(l["label"]), int(l["powerW"]), light_s,
		str(f["label"]), int(f["flow"]), int(round(float(f["bio"]) * 100.0)), co2_s
	]

func _update_stats_ui() -> void:
	if active_record.is_empty() or stat_labels.is_empty():
		return
	var sim: Dictionary = active_record["sim"]
	if stat_labels.has("temp"):
		stat_labels["temp"].text = "%.1f°C" % float(sim["temp"])
	if stat_labels.has("ph"):
		stat_labels["ph"].text = "%.2f" % float(sim["ph"])
	if stat_labels.has("o2"):
		stat_labels["o2"].text = "%.1f mg/L" % float(sim["o2"])
	if stat_labels.has("co2"):
		var co2l: Label = stat_labels["co2"]
		co2l.text = "%.1f ppm" % float(sim["co2"])
		co2l.add_theme_color_override("font_color", Color(1.0, 0.608, 0.42) if float(sim["co2"]) > 32.0 else STD_COLOR)
	if stat_labels.has("nh3"):
		var nh3l: Label = stat_labels["nh3"]
		nh3l.text = "%.2f ppm" % float(sim["nh3"])
		nh3l.add_theme_color_override("font_color", BAD_COLOR if float(sim["nh3"]) > 0.15 else STD_COLOR)
	if stat_labels.has("no2"):
		stat_labels["no2"].text = "%.2f ppm" % float(sim["no2"])
	if stat_labels.has("no3"):
		stat_labels["no3"].text = "%.1f ppm" % float(sim["no3"])
	if not plant_summary.is_empty() and val_plants != null:
		val_plants.text = str(plant_summary["label"])
		val_plants.add_theme_color_override("font_color", plant_summary["color"])
		var lines: Array = []
		for kind in TSData.PLANT_ORDER:
			var label: String = str(TSData.PLANT_CARE[kind]["label"])
			var pct: int = int(round(float(active_record["plantHealth"][kind]) * 100.0))
			lines.append("%s: %d%%" % [label, pct])
		var tip := "\n".join(lines)
		val_plants.tooltip_text = tip
		if btn_plants != null:
			btn_plants.tooltip_text = tip
	if val_fish != null:
		val_fish.text = str(fish_status.get("text", "schooling"))
		val_fish.add_theme_color_override("font_color", fish_status.get("color", STD_COLOR))
	if care_badge != null:
		var cxp: float = float(active_record.get("careXP", 0.0))
		var lvl_now: int = int(active_record.get("careLevel", 1))
		care_badge.text = "CARE Lv %d %s · %d XP" % [lvl_now, TSModel.care_title(lvl_now), int(cxp)]
		if care_bar != null:
			care_bar.value = cxp
		if lvl_now > _last_care_level:
			_last_care_level = lvl_now
			_show_care_level_up(lvl_now)
		elif lvl_now < _last_care_level:
			_last_care_level = lvl_now
	if nutrition_label != null:
		var cb := 0.0
		var gb := 0.0
		var sb := 0.0
		var nfish := 0
		for ind in active_record.get("individuals", []):
			if ind is Dictionary and bool(ind.get("alive", true)):
				cb += float(ind.get("color_boost", 0.0))
				gb += float(ind.get("growth_boost", 0.0))
				sb += float(ind.get("satiety", 1.0))
				nfish += 1
		if nfish > 0:
			cb /= float(nfish)
			gb /= float(nfish)
			sb /= float(nfish)
		nutrition_label.text = "Diet colour %d%% · growth %d%% · satiety %d%%" % [int(round(cb * 100.0)), int(round(gb * 100.0)), int(round(sb * 100.0))]
	if tank_grade_label != null:
		tank_grade_label.text = _tank_grade_text()

func _refresh_tank_select() -> void:
	if tank_select == null or library.is_empty():
		return
	tank_select.clear()
	tank_select_ids.clear()
	var sel := 0
	var idx := 0
	for rec in library["tanks"]:
		tank_select.add_item(str(rec["name"]))
		tank_select_ids.append(str(rec["id"]))
		if str(rec["id"]) == str(library["activeTankId"]):
			sel = idx
		idx += 1
	if tank_select.item_count > 0:
		tank_select.select(sel)

func _sync_tank_ui() -> void:
	if active_record.is_empty():
		return
	if title_tank_label != null:
		title_tank_label.text = str(active_record["name"])
	_refresh_tank_select()
	var sim: Dictionary = active_record["sim"]
	var mapping := {
		"substrate": str(sim["substrate"]),
		"filter": str(sim["filterType"]),
		"co2System": str(sim["co2System"]),
		"lightModel": str(sim["lightModel"])
	}
	for field in setup_opts:
		var opt: OptionButton = setup_opts[field]
		var ids: Array = setup_ids.get(field, [])
		_fill_option(opt, ids, _labels_for_field(field, ids), str(mapping.get(field, "")))
	if dim_slider != null:
		dim_slider.set_value_no_signal(clampf(float(sim["lightDim"]), 0.0, 100.0))
	if dim_value_label != null:
		dim_value_label.text = "%d%%" % int(round(float(sim["lightDim"])))
	_update_power_buttons()
	_update_equip_info()
	_update_stats_ui()
	if care_open:
		_render_care_panel()

# ------------------------------------------------------------------ layout

# ------------------------------------------------------------------ Focus mode / guided path

func _load_ui_prefs() -> void:
	focus_mode = true
	var cf := ConfigFile.new()
	if cf.load("user://tanksim_ui.cfg") == OK:
		focus_mode = bool(cf.get_value("ui", "focus_mode", true))

func _save_ui_prefs() -> void:
	var cf := ConfigFile.new()
	cf.set_value("ui", "focus_mode", focus_mode)
	cf.save("user://tanksim_ui.cfg")

func _build_focus_ui() -> void:
	focus_dock = PanelContainer.new()
	focus_dock.visible = false
	focus_dock.add_theme_stylebox_override("panel", _sb(Color(0.025, 0.07, 0.085, 0.94), Color(0.50, 0.86, 1.0, 0.45), 14, 1, Vector4(12, 10, 8, 9)))
	hud_root.add_child(focus_dock)
	var dv := VBoxContainer.new(); dv.add_theme_constant_override("separation", 4); focus_dock.add_child(dv)
	focus_msg_label = _make_label(TANK_DEFAULT_MSG, 10, Color(0.86, 0.95, 1.0))
	focus_msg_label.custom_minimum_size.x = 468 if not mobile_ui else 520
	focus_msg_label.max_lines_visible = 1
	focus_msg_label.clip_text = true
	focus_msg_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	dv.add_child(focus_msg_label)
	var drow := HBoxContainer.new(); drow.add_theme_constant_override("separation", 6); dv.add_child(drow)
	for spec in [["Feed", "feed", _on_feed_pressed], ["Water", "water", _on_water_change_pressed], ["Orders", "", _open_orders_panel], ["Shop", "addfish", _on_add_fish_pressed], ["Tools", "", _toggle_focus_tools]]:
		var b := Button.new(); b.text = str(spec[0]); b.custom_minimum_size = Vector2(96, 40); b.add_theme_font_size_override("font_size", 12)
		var ikey: String = str(spec[1])
		if not ikey.is_empty():
			var ip := "res://assets/ui/action_icons/%s.png" % ikey
			if ResourceLoader.exists(ip): b.icon = load(ip)
		b.pressed.connect(spec[2] as Callable)
		drow.add_child(b)
	_scale_ui_fonts(focus_dock)

	guide_card = PanelContainer.new()
	guide_card.visible = false
	guide_card.mouse_filter = Control.MOUSE_FILTER_STOP
	guide_card.add_theme_stylebox_override("panel", _sb(Color(0.035, 0.085, 0.10, 0.94), Color(0.58, 0.95, 0.76, 0.58), 13, 1, Vector4(13, 12, 10, 10)))
	hud_root.add_child(guide_card)
	var gv := VBoxContainer.new(); gv.add_theme_constant_override("separation", 4); guide_card.add_child(gv)
	var gh := HBoxContainer.new(); gv.add_child(gh)
	guide_step_label = _make_label("PANDUAN 1 / 10", 9, Color(1.0, 0.86, 0.56))
	guide_step_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gh.add_child(guide_step_label)
	var later := Button.new(); later.text = "Nanti"; later.custom_minimum_size = Vector2(48, 24); later.add_theme_font_size_override("font_size", 9)
	later.pressed.connect(_hide_guide_card); gh.add_child(later)
	guide_title_label = _make_label("", 15, Color(0.88, 1.0, 0.90))
	gv.add_child(guide_title_label)
	guide_desc_label = _make_label("", 10, Color(0.82, 0.93, 0.95))
	gv.add_child(guide_desc_label)
	var grow := HBoxContainer.new(); gv.add_child(grow)
	guide_cta_btn = Button.new(); guide_cta_btn.text = "Mulai"; guide_cta_btn.custom_minimum_size = Vector2(230, 36); guide_cta_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide_cta_btn.add_theme_font_size_override("font_size", 11)
	guide_cta_btn.pressed.connect(_on_guide_cta_pressed)
	grow.add_child(guide_cta_btn)
	_scale_ui_fonts(guide_card)

	focus_tools_panel = PanelContainer.new()
	focus_tools_panel.visible = false
	focus_tools_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	focus_tools_panel.add_theme_stylebox_override("panel", _sb(Color(0.025, 0.07, 0.10, 0.985), Color(0.55, 0.86, 1.0, 0.52), 13, 1, Vector4(14, 12, 12, 12)))
	hud_root.add_child(focus_tools_panel)
	var tv := VBoxContainer.new(); tv.add_theme_constant_override("separation", 6); focus_tools_panel.add_child(tv)
	var th := HBoxContainer.new(); tv.add_child(th)
	var tt := _make_label("SEMUA ALAT", 15, Color(0.88, 0.97, 1.0)); tt.size_flags_horizontal = Control.SIZE_EXPAND_FILL; th.add_child(tt)
	var tx := Button.new(); tx.text = "Close"; tx.custom_minimum_size = Vector2(64, 30); tx.pressed.connect(_close_focus_tools); th.add_child(tx)
	tv.add_child(_make_label("Panel disembunyikan agar akuarium tetap lega. Pilih hanya yang kamu butuhkan sekarang.", 9, MUTED_COLOR))
	var tw := Control.new(); tw.custom_minimum_size = Vector2(420, 430) if not mobile_ui else Vector2(500, 520); tw.clip_contents = true; tv.add_child(tw)
	var tsc := ScrollContainer.new(); tsc.position = Vector2.ZERO; tsc.size = tw.custom_minimum_size; tsc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; tw.add_child(tsc); tsc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	focus_tools_box = VBoxContainer.new(); focus_tools_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL; focus_tools_box.add_theme_constant_override("separation", 4); tsc.add_child(focus_tools_box)
	_scale_ui_fonts(focus_tools_panel)

func _add_focus_tool_section(title: String, specs: Array) -> void:
	focus_tools_box.add_child(_make_label(title, 9, Color(1.0, 0.86, 0.58)))
	var g := GridContainer.new(); g.columns = 2; g.add_theme_constant_override("h_separation", 5); g.add_theme_constant_override("v_separation", 4); focus_tools_box.add_child(g)
	for spec in specs:
		var b := Button.new(); b.text = str(spec[0]); b.custom_minimum_size = Vector2(206, 34); b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 10)
		b.pressed.connect(_focus_tools_action.bind(str(spec[1])))
		g.add_child(b)

func _refresh_focus_tools() -> void:
	if focus_tools_box == null:
		return
	for ch in focus_tools_box.get_children():
		focus_tools_box.remove_child(ch); ch.queue_free()
	_add_focus_tool_section("CARE & CRITTERS", [["Feed sekarang", "feed"], ["Ganti air 25%", "water"], ["Fish Shop (beli ikan)", "fishshop"], ["Daily missions", "daily"], ["Customer Orders", "orders"], ["Ornament Shop", "decor"], ["Plant / equipment care", "care"]])
	_add_focus_tool_section("TANK & BREEDING", [["Water Lab (stats)", "stats"], ["Tank Setup", "setup"], ["Panduan / Missions", "missions"], ["Aquascape Editor", "editor"], ["Breeder Mode", "breed"], ["Journal & Achievements", "journal"], ["Photo Mode", "photo"]])
	_add_focus_tool_section("APP", [["Graphics & Sound", "gfx"], ["My Tanks", "mytanks"], ["Tampilkan Panduan", "guide"], [("Tampilan: Fokus — ganti ke Lengkap" if focus_mode else "Tampilan: Lengkap — ganti ke Fokus"), "mode"]])
	_scale_ui_fonts(focus_tools_panel)

func _toggle_focus_tools() -> void:
	if focus_tools_panel == null:
		return
	if focus_tools_panel.visible:
		_close_focus_tools()
		return
	_refresh_focus_tools()
	focus_tools_panel.reset_size()
	var vp := get_viewport().get_visible_rect().size
	focus_tools_panel.position = Vector2(16, maxf(8.0, minf(vp.y - focus_tools_panel.size.y - 10.0, 136.0 if mobile_ui else 84.0)))
	focus_tools_panel.visible = true
	if goal_card != null:
		goal_card.visible = false
	_refresh_guide_card()
	wake()

func _close_focus_tools() -> void:
	if focus_tools_panel != null:
		focus_tools_panel.visible = false
	_refresh_goal_card()
	_refresh_guide_card()

func _focus_tools_action(kind: String) -> void:
	if focus_tools_panel != null:
		focus_tools_panel.visible = false
	match kind:
		"stats":
			stats_panel.visible = not stats_panel.visible
			if stats_panel.visible: wake()
		"setup":
			setup_panel.visible = not setup_panel.visible
		"missions": _toggle_missions_panel()
		"feed": _on_feed_pressed()
		"water": _on_water_change_pressed()
		"fishshop": _on_add_fish_pressed()
		"daily": _open_daily_panel()
		"orders": _open_orders_panel()
		"decor": _open_ornament_shop()
		"care": _toggle_care()
		"editor": _open_editor()
		"breed": _open_breed_panel()
		"journal": _open_journal_panel()
		"photo": _open_photo_mode()
		"gfx": _open_graphics_settings()
		"mytanks": _on_my_tanks_pressed()
		"guide":
			guide_hidden = false
			_refresh_guide_card()
		"mode": _set_focus_mode(not focus_mode)
	_refresh_goal_card()
	_refresh_guide_card()

func _set_focus_mode(on: bool, save: bool = true) -> void:
	if editor_active:
		_close_editor()
	focus_mode = on
	if focus_tools_panel != null:
		focus_tools_panel.visible = false
	for b in title_full_buttons:
		if b != null and is_instance_valid(b):
			(b as CanvasItem).visible = not on
	if not photo_mode:
		if on:
			if stats_panel != null: stats_panel.visible = false
			if setup_panel != null: setup_panel.visible = false
			if missions_panel != null: missions_panel.visible = false
			if zoom_hbox != null: zoom_hbox.visible = false
			if focus_dock != null: focus_dock.visible = true
		else:
			if stats_panel != null: stats_panel.visible = true
			if setup_panel != null: setup_panel.visible = true
			if missions_panel != null: missions_panel.visible = not bool(_missions_state().get("guide_closed", false))
			if zoom_hbox != null: zoom_hbox.visible = true
			if focus_dock != null: focus_dock.visible = false
	if title_help_label != null:
		title_help_label.text = "Drag untuk melihat · scroll / pinch zoom · tekan Tools untuk semua panel" if on else "Drag to look · Scroll / pinch or ± to zoom · F fullscreen · S screensaver · idle 60s auto-hides"
	guide_hidden = false
	_refresh_guide_card()
	_layout_ui()
	if save:
		_save_ui_prefs()

func _hide_guide_card() -> void:
	guide_hidden = true
	if guide_card != null:
		guide_card.visible = false

func _guide_blocked() -> bool:
	if photo_mode or editor_active or library_open:
		return true
	for p in [stats_panel, setup_panel, focus_tools_panel]:
		if p != null and p.visible:
			return true
	return false

func _refresh_guide_card() -> void:
	if guide_card == null or active_record.is_empty():
		return
	var show: bool = focus_mode and not guide_hidden and not _guide_blocked()
	guide_card.visible = show
	var current := TSModel.guide_current(active_record)
	var gdone: Array = active_record["sim"].get("guideDone", []) if active_record["sim"].get("guideDone", null) is Array else []
	var done_n: int = gdone.size() if current.is_empty() else gdone.size() + 1
	if current.is_empty():
		guide_step_label.text = "PANDUAN SELESAI  ·  %d / %d" % [TSModel.GUIDE_STEPS.size(), TSModel.GUIDE_STEPS.size()]
		guide_title_label.text = "Kamu sudah siap menjelajah!"
		guide_desc_label.text = _wrap_card_text("Sekarang bebas bermain: kumpulkan 13 strain, kejar customer order, dan capai Master Hatchery.", 48 if not mobile_ui else 58)
		guide_cta_btn.text = "Buka Journal"
		guide_current_action = "journal"
	else:
		guide_step_label.text = "PANDUAN  %d / %d  ·  +%d koin" % [done_n, TSModel.GUIDE_STEPS.size(), int(current.get("reward", 0))]
		guide_title_label.text = str(current.get("title", "Langkah berikutnya"))
		guide_desc_label.text = _wrap_card_text(str(current.get("desc", "")), 48 if not mobile_ui else 58)
		guide_cta_btn.text = str(current.get("cta", "Lanjut"))
		guide_current_action = str(current.get("action", ""))
	guide_card.reset_size()

func _on_guide_cta_pressed() -> void:
	if active_record.is_empty():
		return
	var act: String = guide_current_action
	match act:
		"feed": _on_feed_pressed()
		"water": _on_water_change_pressed()
		"fishcard":
			for ind in active_record.get("individuals", []):
				if ind is Dictionary and bool(ind.get("alive", true)):
					_open_fish_card(str(ind.get("id", "")))
					break
		"daily": _open_daily_panel()
		"orders": _open_orders_panel()
		"fishshop": _on_add_fish_pressed()
		"decor": _open_ornament_shop()
		"editor": _open_editor()
		"breed": _open_breed_panel()
		"photo": _open_photo_mode()
		"journal": _open_journal_panel()
	_refresh_guide_card()

func _check_guide_now() -> void:
	if active_record.is_empty():
		return
	var newly := TSModel.check_guide(active_record)
	if newly.is_empty():
		_refresh_guide_card()
		return
	var total := 0
	var names: Array = []
	for st in newly:
		total += int(st.get("reward", 0))
		names.append(str(st.get("title", "Langkah")))
	_set_msg("Panduan selesai: %s (+%d koin)" % [", ".join(names), total])
	if sound != null: sound.play("level_up")
	_update_stats_ui()
	_refresh_guide_card()
	_refresh_goal_card()
	_persist(true)

func _layout_ui() -> void:
	if ui_root == null:
		return
	var vp := get_viewport().get_visible_rect().size
	ui_root.position = Vector2.ZERO
	ui_root.size = vp
	if hud_root != null:
		hud_root.position = Vector2.ZERO
		hud_root.size = vp
	var top_y: float = 136.0 if mobile_ui else 84.0
	if stats_panel != null and not stats_user_moved:
		stats_panel.position = Vector2(16, top_y)
	var right_x: float = 286.0
	if stats_panel != null:
		var sw: float = maxf(stats_panel.size.x, stats_panel.get_combined_minimum_size().x)
		right_x = stats_panel.position.x + sw + 10.0
	if setup_panel != null and not setup_user_moved:
		var setup_h: float = setup_panel.get_combined_minimum_size().y
		var stats_h: float = maxf(stats_panel.size.y, stats_panel.get_combined_minimum_size().y) if stats_panel != null else 0.0
		var below_y: float = (stats_panel.position.y + stats_h + 10.0) if stats_panel != null else 84.0
		if below_y + setup_h <= vp.y - 8.0:
			setup_panel.position = Vector2(16, below_y)
		else:
			# Not enough vertical room on a 720p/phone layout: dock the setup
			# panel to the right of the status panel instead of overlapping it.
			setup_panel.position = Vector2(right_x, top_y)
	if missions_panel != null and not missions_user_moved:
		var mw: float = maxf(missions_panel.size.x, missions_panel.get_combined_minimum_size().x)
		missions_panel.position = Vector2(maxf(right_x, vp.x - mw - 16.0), top_y)
	if goal_card != null and not goal_user_moved and goal_card.visible:
		goal_card.reset_size()
		goal_card.position = Vector2(maxf(292.0, (vp.x - goal_card.size.x) * 0.5), top_y)
	if care_panel != null:
		care_panel.position = Vector2(right_x, top_y)
		care_panel.size = Vector2(450 if mobile_ui else 336, clampf(vp.y - 100.0, 180.0, 800.0 if mobile_ui else 560.0))
	if guide_card != null and guide_card.visible:
		guide_card.reset_size()
		guide_card.position = Vector2(16, top_y)
	if focus_dock != null and focus_dock.visible:
		focus_dock.reset_size()
		focus_dock.position = Vector2(maxf(6.0, (vp.x - focus_dock.size.x) * 0.5), maxf(8.0, vp.y - focus_dock.size.y - 14.0))
	if zoom_hbox != null:
		var zsize: Vector2 = zoom_hbox.get_combined_minimum_size()
		zoom_hbox.position = Vector2((vp.x - zsize.x) * 0.5, vp.y - 52.0)
	if photo_bar != null:
		var psz: Vector2 = photo_bar.get_combined_minimum_size()
		photo_bar.position = Vector2((vp.x - psz.x) * 0.5, maxf(12.0, vp.y - psz.y - 16.0))
	if wake_label != null:
		wake_label.position = Vector2(0, vp.y - 34.0)
		wake_label.size = Vector2(vp.x, 24)
	if library_overlay != null:
		library_overlay.position = Vector2.ZERO
		library_overlay.size = vp
	if lib_bg_rect != null:
		lib_bg_rect.position = Vector2.ZERO
		lib_bg_rect.size = vp
	if library_card != null:
		var cw: float = minf(980.0, vp.x - 24.0)
		var ch: float = maxf(220.0, vp.y - 24.0)
		library_card.size = Vector2(cw, ch)
		library_card.position = Vector2((vp.x - cw) * 0.5, (vp.y - ch) * 0.5)

# ------------------------------------------------------------------ library overlay UI

func _build_library_overlay() -> void:
	library_overlay = Control.new()
	library_overlay.visible = false
	library_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	library_overlay.gui_input.connect(_on_library_bg_input)
	ui_root.add_child(library_overlay)
	lib_bg_rect = ColorRect.new()
	lib_bg_rect.color = Color(0.004, 0.035, 0.055, 0.82)
	lib_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	library_overlay.add_child(lib_bg_rect)

	library_card = PanelContainer.new()
	library_card.add_theme_stylebox_override("panel", _sb(Color(0.016, 0.078, 0.11, 0.97), Color(0.47, 0.86, 1.0, 0.32), 16, 1, Vector4(16, 16, 14, 14)))
	library_overlay.add_child(library_card)
	library_scroll = ScrollContainer.new()
	library_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	library_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	library_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	library_card.add_child(library_scroll)
	lib_content = VBoxContainer.new()
	lib_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lib_content.add_theme_constant_override("separation", 8)
	library_scroll.add_child(lib_content)

	# Header
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	lib_content.add_child(head)
	var hv := VBoxContainer.new()
	hv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hv.add_theme_constant_override("separation", 1)
	head.add_child(hv)
	hv.add_child(_make_label("My Tanks", 20, Color(0.875, 0.965, 1.0)))
	var sub := _make_label("Create several tanks · background tanks are paused · autosaved on this device", 11, MUTED_COLOR)
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hv.add_child(sub)
	lib_new_btn = _small_button("+ New tank")
	lib_new_btn.custom_minimum_size = Vector2(100, 28)
	lib_new_btn.add_theme_font_size_override("font_size", 12)
	lib_new_btn.add_theme_stylebox_override("normal", btn_on_style)
	lib_new_btn.add_theme_stylebox_override("hover", btn_on_style)
	lib_new_btn.add_theme_stylebox_override("pressed", btn_on_style)
	lib_new_btn.pressed.connect(_toggle_new_tank_form)
	head.add_child(lib_new_btn)
	lib_close_btn = _small_button("Back to tank")
	lib_close_btn.custom_minimum_size = Vector2(96, 28)
	lib_close_btn.add_theme_font_size_override("font_size", 12)
	lib_close_btn.pressed.connect(_close_library)
	head.add_child(lib_close_btn)

	# Backup / restore
	var bpanel := PanelContainer.new()
	bpanel.add_theme_stylebox_override("panel", _sb(Color(0.02, 0.09, 0.12, 0.55), Color(0.47, 0.86, 1.0, 0.18), 10, 1, Vector4(10, 10, 8, 8)))
	lib_content.add_child(bpanel)
	var bv := VBoxContainer.new()
	bv.add_theme_constant_override("separation", 5)
	bpanel.add_child(bv)
	bv.add_child(_make_label("Backup & restore", 13, STD_COLOR))
	var bsub := _make_label("Save every tank to one JSON file. Keep it in Downloads or Drive; after reinstalling, come back here and restore it.", 10, MUTED_COLOR)
	bsub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bv.add_child(bsub)
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 6)
	bv.add_child(brow)
	lib_backup_btn = _small_button("Backup all tanks")
	lib_backup_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lib_backup_btn.pressed.connect(_start_backup)
	brow.add_child(lib_backup_btn)
	lib_restore_btn = _small_button("Restore from file")
	lib_restore_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lib_restore_btn.pressed.connect(_start_restore_file)
	brow.add_child(lib_restore_btn)
	lib_paste_toggle_btn = _small_button("Restore by pasting backup text")
	lib_paste_toggle_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lib_paste_toggle_btn.pressed.connect(_toggle_paste_box)
	brow.add_child(lib_paste_toggle_btn)
	lib_paste_box = VBoxContainer.new()
	lib_paste_box.visible = false
	lib_paste_box.add_theme_constant_override("separation", 4)
	bv.add_child(lib_paste_box)
	backup_text_edit = TextEdit.new()
	backup_text_edit.custom_minimum_size = Vector2(0, 58)
	backup_text_edit.placeholder_text = "Paste a FishTankSim backup JSON here…"
	backup_text_edit.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	backup_text_edit.add_theme_font_size_override("font_size", 11)
	lib_paste_box.add_child(backup_text_edit)
	lib_read_paste_btn = _small_button("Read pasted backup")
	lib_read_paste_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	lib_read_paste_btn.pressed.connect(_read_pasted_backup)
	lib_paste_box.add_child(lib_read_paste_btn)
	lib_confirm_btn = _small_button("Replace my tanks with this backup")
	lib_confirm_btn.visible = false
	lib_confirm_btn.add_theme_stylebox_override("normal", btn_on_style)
	lib_confirm_btn.add_theme_stylebox_override("hover", btn_on_style)
	lib_confirm_btn.add_theme_stylebox_override("pressed", btn_on_style)
	lib_confirm_btn.pressed.connect(_confirm_restore)
	bv.add_child(lib_confirm_btn)
	backup_status_label = _make_label("", 11, MUTED_COLOR)
	backup_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	backup_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bv.add_child(backup_status_label)

	# New tank form
	_build_new_tank_form(lib_content)

	lib_msg_label = _make_label("", 11, ACCENT_COLOR)
	lib_msg_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lib_content.add_child(lib_msg_label)
	tank_list_vbox = VBoxContainer.new()
	tank_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tank_list_vbox.add_theme_constant_override("separation", 6)
	lib_content.add_child(tank_list_vbox)
	var footer := _make_label("Each tank keeps its own substrate, filter, CO₂, light, plants, fish and water chemistry. Only the tank you are viewing is simulated.", 10, Color(0.55, 0.76, 0.84))
	footer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lib_content.add_child(footer)

func _build_new_tank_form(parent: VBoxContainer) -> void:
	new_tank_form = PanelContainer.new()
	new_tank_form.visible = false
	new_tank_form.add_theme_stylebox_override("panel", _sb(Color(0.02, 0.09, 0.12, 0.7), Color(0.47, 0.86, 1.0, 0.22), 10, 1, Vector4(10, 10, 8, 8)))
	parent.add_child(new_tank_form)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 7)
	new_tank_form.add_child(v)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 6)
	v.add_child(grid)
	var fields := [
		["name", "Name"], ["preset", "Preset / size"], ["light", "Light"],
		["substrate", "Substrate"], ["filter", "Filter"], ["co2", "CO₂ system"]
	]
	for fdef in fields:
		var key: String = str(fdef[0])
		var fv := VBoxContainer.new()
		fv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fv.add_theme_constant_override("separation", 2)
		grid.add_child(fv)
		fv.add_child(_make_label(str(fdef[1]), 10, MUTED_COLOR))
		if key == "name":
			new_name_edit = LineEdit.new()
			new_name_edit.max_length = 44
			new_name_edit.custom_minimum_size.y = 26
			new_name_edit.add_theme_font_size_override("font_size", 12)
			new_name_edit.text_changed.connect(func(_t: String): _name_edited = true)
			fv.add_child(new_name_edit)
		else:
			var opt := OptionButton.new()
			opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			opt.custom_minimum_size.y = 26
			opt.fit_to_longest_item = false
			opt.clip_text = true
			opt.add_theme_font_size_override("font_size", 11)
			fv.add_child(opt)
			new_opts[key] = opt
			if key == "preset":
				opt.item_selected.connect(_on_new_preset_changed)
	var brow := HBoxContainer.new()
	brow.add_theme_constant_override("separation", 6)
	v.add_child(brow)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	brow.add_child(spacer)
	new_create_btn = _small_button("Create tank")
	new_create_btn.custom_minimum_size = Vector2(100, 27)
	new_create_btn.add_theme_stylebox_override("normal", btn_on_style)
	new_create_btn.add_theme_stylebox_override("hover", btn_on_style)
	new_create_btn.add_theme_stylebox_override("pressed", btn_on_style)
	new_create_btn.pressed.connect(_create_tank_from_form)
	brow.add_child(new_create_btn)
	new_cancel_btn = _small_button("Cancel")
	new_cancel_btn.custom_minimum_size = Vector2(76, 27)
	new_cancel_btn.pressed.connect(_cancel_new_tank_form)
	brow.add_child(new_cancel_btn)

# ------------------------------------------------------------------ library operations

func _show_lib_msg(text: String) -> void:
	if lib_msg_label != null:
		lib_msg_label.text = text

func _open_library() -> void:
	if library.is_empty():
		return
	_release_focus()
	if care_open:
		_close_care()
	_reset_restore_preview()
	_set_backup_status("", "")
	library_open = true
	if library_overlay != null:
		library_overlay.visible = true
	if library_scroll != null:
		library_scroll.scroll_vertical = 0
	if new_tank_form != null:
		new_tank_form.visible = false
	_show_lib_msg("")
	_render_library()
	_scale_ui_fonts(library_overlay)
	wake()
	_layout_ui.call_deferred()

func _close_library() -> void:
	_release_focus()
	library_open = false
	if library_overlay != null:
		library_overlay.visible = false
	if new_tank_form != null:
		new_tank_form.visible = false
	_show_lib_msg("")
	wake()

func _on_library_bg_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_close_library()
	elif event is InputEventScreenTouch and event.pressed:
		_close_library()

func _render_library() -> void:
	if tank_list_vbox == null:
		return
	_release_focus()
	for child in tank_list_vbox.get_children():
		child.queue_free()
	for tank in library.get("tanks", []):
		var card := _make_tank_card(tank)
		tank_list_vbox.add_child(card)
	_layout_ui.call_deferred()

func _make_tank_card(tank: Dictionary) -> PanelContainer:
	var tid: String = str(tank["id"])
	var is_active: bool = tid == str(library["activeTankId"])
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _sb(
		Color(0.031, 0.133, 0.18, 0.7),
		Color(0.55, 0.92, 1.0, 0.75) if is_active else Color(0.47, 0.86, 1.0, 0.2),
		12, 1, Vector4(10, 10, 8, 8)
	))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	card.add_child(h)
	var pid: String = str(tank["presetId"])
	var tdims := TSData.dims(pid)
	var thumb := TankThumb.new()
	thumb.custom_minimum_size = Vector2(100, 64)
	thumb.tank_w = tdims.x
	thumb.tank_h = tdims.y
	thumb.active = is_active
	thumb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(thumb)
	var main := VBoxContainer.new()
	main.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main.add_theme_constant_override("separation", 2)
	h.add_child(main)
	var name_edit := LineEdit.new()
	name_edit.text = str(tank["name"])
	name_edit.max_length = 44
	name_edit.add_theme_font_size_override("font_size", 13)
	name_edit.custom_minimum_size.y = 26
	main.add_child(name_edit)
	name_edit.text_submitted.connect(func(_t: String): _rename_tank(tid, name_edit))
	name_edit.focus_exited.connect(func(): _rename_tank(tid, name_edit))
	var preset_id: String = pid if TSData.TANK_PRESETS.has(pid) else TSData.DEFAULT_PRESET
	var meta1 := _make_label("%s · %s" % [str(TSData.TANK_PRESETS[preset_id]["label"]), TSData.preset_summary(preset_id)], 10, MUTED_COLOR)
	meta1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	main.add_child(meta1)
	var sim: Dictionary = tank["sim"]
	var light_spec: Dictionary = TSData.LIGHTS.get(str(sim["lightModel"]), TSData.LIGHTS["fullSpectrum"])
	var light_txt: String = ("%d%%" % int(round(float(sim["lightDim"])))) if sim["light"] else "light OFF"
	var meta2 := _make_label("%d fish · %s · %s" % [TSData.fish_count(tank), str(light_spec["label"]), light_txt], 10, MUTED_COLOR)
	main.add_child(meta2)
	var act := HBoxContainer.new()
	act.add_theme_constant_override("separation", 5)
	main.add_child(act)
	var view_btn := _small_button("Viewing" if is_active else "View")
	view_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	view_btn.disabled = is_active
	view_btn.pressed.connect(func(): _view_tank(tid))
	act.add_child(view_btn)
	var dup_btn := _small_button("Duplicate")
	dup_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dup_btn.pressed.connect(func(): _duplicate_tank(tid))
	act.add_child(dup_btn)
	var del_btn := _small_button("Delete")
	del_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	del_btn.pressed.connect(func(): _on_delete_pressed(tid, del_btn))
	act.add_child(del_btn)
	var reset_fish_btn := _small_button("Reset fish")
	reset_fish_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset_fish_btn.tooltip_text = "Replace all fish in this tank with the default 2 pairs (2M + 2F adult mollies)"
	reset_fish_btn.pressed.connect(func(): _on_reset_starter_pressed(tid))
	act.add_child(reset_fish_btn)
	return card

func _on_reset_starter_pressed(id: String) -> void:
	var rec := _find_record(id)
	if rec.is_empty():
		return
	TSModel.reset_starter_roster(rec)
	if id == active_id:
		active_world.sync_individuals(true)
		_tick_active(false)
		_refresh_missions_panel()
	_show_lib_msg("Fish reset to 2 pairs (2M + 2F adult mollies).")
	_render_library()
	_persist(true)

func _view_tank(id: String) -> void:
	if id != active_id:
		_switch_active_tank(id)

func _rename_tank(id: String, name_edit: LineEdit) -> void:
	var rec := _find_record(id)
	if rec.is_empty() or name_edit == null:
		return
	var val := name_edit.text.strip_edges()
	if val.is_empty():
		name_edit.text = str(rec["name"])
		return
	rec["name"] = val.substr(0, 44)
	rec["updatedAt"] = TSModel.now_ms()
	_persist(true)
	_refresh_tank_select()
	if active_id == id and title_tank_label != null:
		title_tank_label.text = str(rec["name"])
	_show_lib_msg("Tank renamed.")

func _duplicate_tank(id: String) -> void:
	var rec := _find_record(id)
	if rec.is_empty():
		return
	var copy := TSModel.clone_tank_record(rec)
	library["tanks"].append(copy)
	_persist(true)
	_refresh_tank_select()
	_release_focus()
	_render_library()
	_show_lib_msg("Duplicated as \"%s\"." % str(copy["name"]))

func _on_delete_pressed(id: String, btn: Button) -> void:
	var now := Time.get_ticks_msec()
	if _delete_armed.has(id) and now <= int(_delete_armed[id]):
		_delete_armed.erase(id)
		_delete_tank(id)
		return
	_delete_armed[id] = now + 2600
	if btn != null:
		btn.text = "Confirm delete?"
	get_tree().create_timer(2.6).timeout.connect(_reset_delete_button.bind(id, btn))

func _reset_delete_button(id: String, btn: Button) -> void:
	if _delete_armed.has(id) and Time.get_ticks_msec() >= int(_delete_armed[id]):
		_delete_armed.erase(id)
		if is_instance_valid(btn):
			btn.text = "Delete"

func _delete_tank(id: String) -> void:
	if library["tanks"].size() <= 1:
		_show_lib_msg("Keep at least one tank — create another first.")
		return
	var index := -1
	for i in range(library["tanks"].size()):
		if str(library["tanks"][i]["id"]) == id:
			index = i
			break
	if index < 0:
		return
	var was_active: bool = active_id == id
	var removed_name := str(library["tanks"][index]["name"])
	library["tanks"].remove_at(index)
	if worlds.has(id):
		var w: TSWorld = worlds[id]
		worlds.erase(id)
		if active_world == w:
			active_world = null
		w.queue_free()
	if was_active:
		var next_rec: Dictionary = library["tanks"][maxi(0, index - 1)]
		library["activeTankId"] = str(next_rec["id"])
		_bind_runtime(next_rec)
	else:
		if not _has_tank(str(library["activeTankId"])):
			library["activeTankId"] = str(library["tanks"][0]["id"])
		_refresh_tank_select()
	_persist(true)
	_release_focus()
	_render_library()
	_show_lib_msg("Deleted \"%s\"." % removed_name)

# ------------------------------------------------------------------ new tank form

func _toggle_new_tank_form() -> void:
	if new_tank_form.visible:
		_cancel_new_tank_form()
	else:
		_open_new_tank_form()

func _open_new_tank_form() -> void:
	if active_record.is_empty():
		return
	_release_focus()
	_fill_new_options()
	var pid: String = str(active_record["presetId"])
	if not TSData.TANK_PRESETS.has(pid):
		pid = TSData.DEFAULT_PRESET
	_apply_preset_to_new_form(pid, true)
	new_tank_form.visible = true
	_show_lib_msg("")
	wake()
	_layout_ui.call_deferred()

func _fill_new_options() -> void:
	var sim: Dictionary = active_record["sim"]
	new_ids = {
		"preset": TSData.TANK_PRESET_ORDER.duplicate(),
		"light": TSData.LIGHT_ORDER.duplicate(),
		"substrate": TSData.SUBSTRATE_ORDER.duplicate(),
		"filter": TSData.FILTER_ORDER.duplicate(),
		"co2": TSData.CO2_ORDER.duplicate()
	}
	for key in new_opts:
		var opt: OptionButton = new_opts[key]
		var ids: Array = new_ids[key]
		var cur := ""
		match key:
			"preset": cur = str(active_record["presetId"])
			"light": cur = str(sim["lightModel"])
			"substrate": cur = str(sim["substrate"])
			"filter": cur = str(sim["filterType"])
			"co2": cur = str(sim["co2System"])
		_fill_option(opt, ids, _labels_for_field(key, ids), cur)

func _set_opt_by_id(opt: OptionButton, ids: Array, target: String) -> void:
	var idx := ids.find(target)
	if idx >= 0 and opt.item_count > idx:
		opt.select(idx)

func _apply_preset_to_new_form(pid: String, update_name: bool) -> void:
	var p: Dictionary = TSData.TANK_PRESETS.get(pid, TSData.TANK_PRESETS[TSData.DEFAULT_PRESET])
	if new_opts.is_empty():
		return
	_set_opt_by_id(new_opts["light"], new_ids["light"], str(p["lightModel"]))
	_set_opt_by_id(new_opts["substrate"], new_ids["substrate"], str(p["substrate"]))
	_set_opt_by_id(new_opts["filter"], new_ids["filter"], str(p["filterType"]))
	_set_opt_by_id(new_opts["co2"], new_ids["co2"], str(p["co2System"]))
	if update_name and new_name_edit != null:
		new_name_edit.text = _suggest_tank_name(p)
		_name_edited = false

func _on_new_preset_changed(index: int) -> void:
	var ids: Array = new_ids.get("preset", [])
	if index < 0 or index >= ids.size():
		return
	_apply_preset_to_new_form(str(ids[index]), not _name_edited)

func _suggest_tank_name(p: Dictionary) -> String:
	var names := {}
	for rec in library.get("tanks", []):
		names[str(rec["name"]).to_lower()] = true
	var base := str(p.get("label", "Tank"))
	if not names.has(base.to_lower()):
		return base
	for n in range(2, 999):
		var candidate := "%s %d" % [base, n]
		if not names.has(candidate.to_lower()):
			return candidate
	return "%s %d" % [base, library["tanks"].size() + 1]

func _cancel_new_tank_form() -> void:
	_release_focus()
	if new_tank_form != null:
		new_tank_form.visible = false
	_name_edited = false
	_show_lib_msg("")

func _create_tank_from_form() -> void:
	if library.is_empty():
		return
	var pid := _opt_id(new_opts["preset"], new_ids["preset"])
	var p: Dictionary = TSData.TANK_PRESETS.get(pid, TSData.TANK_PRESETS[TSData.DEFAULT_PRESET])
	var tname := new_name_edit.text.strip_edges().substr(0, 44)
	if tname.is_empty():
		tname = _suggest_tank_name(p)
	var record := TSModel.create_tank_record(pid, {
		"name": tname,
		"lightModel": _opt_id(new_opts["light"], new_ids["light"]),
		"substrate": _opt_id(new_opts["substrate"], new_ids["substrate"]),
		"filterType": _opt_id(new_opts["filter"], new_ids["filter"]),
		"co2System": _opt_id(new_opts["co2"], new_ids["co2"])
	})
	TSModel.sanitize_record(record)
	library["tanks"].append(record)
	_release_focus()
	new_tank_form.visible = false
	_name_edited = false
	var msg := "Created \"%s\"." % str(record["name"])
	_switch_active_tank(str(record["id"]))
	_show_lib_msg(msg)
	_set_msg(msg)

# ------------------------------------------------------------------ backup / restore

func _setup_dialogs() -> void:
	var downloads := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	save_dialog = FileDialog.new()
	save_dialog.title = "Save TankSim backup"
	save_dialog.file_mode = FileDialog.FILE_MODE_SAVE_FILE
	save_dialog.access = FileDialog.ACCESS_FILESYSTEM
	save_dialog.use_native_dialog = true
	save_dialog.filters = PackedStringArray(["*.json;FishTankSim backup;application/json"])
	if not downloads.is_empty():
		save_dialog.current_dir = downloads
	save_dialog.file_selected.connect(_on_save_file_selected)
	save_dialog.canceled.connect(_on_save_canceled)
	add_child(save_dialog)

	restore_dialog = FileDialog.new()
	restore_dialog.title = "Choose a FishTankSim backup file"
	restore_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	restore_dialog.access = FileDialog.ACCESS_FILESYSTEM
	restore_dialog.use_native_dialog = true
	restore_dialog.filters = PackedStringArray(["*.json;FishTankSim backup;application/json"])
	if not downloads.is_empty():
		restore_dialog.current_dir = downloads
	restore_dialog.file_selected.connect(_on_restore_file_selected)
	restore_dialog.canceled.connect(_on_restore_canceled)
	add_child(restore_dialog)

func _create_backup_text() -> String:
	if not active_record.is_empty():
		active_record["updatedAt"] = TSModel.now_ms()
	return JSON.stringify(TSModel.make_backup(library), "  ")

func _start_backup() -> void:
	if backup_busy or library.is_empty():
		return
	wake()
	_release_focus()
	var text := _create_backup_text()
	_pending_backup_text = text
	_pending_backup_filename = TSModel.backup_filename()
	backup_busy = true
	_set_backup_status("Choose where to save \"%s\" (Downloads recommended)…" % _pending_backup_filename, "")
	save_dialog.current_file = _pending_backup_filename
	save_dialog.popup_centered_ratio(0.75)

func _on_save_file_selected(path: String) -> void:
	backup_busy = false
	var text := _pending_backup_text
	_pending_backup_text = ""
	if text.is_empty():
		text = _create_backup_text()
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		_set_backup_status("Backup failed: " + error_string(FileAccess.get_open_error()), "err")
		return
	f.store_string(text)
	f.close()
	if not library_open:
		_open_library()
	_set_backup_status("Backup saved: %s — %d tank%s. Keep it somewhere safe (Downloads, Google Drive, SD card)." % [
		_pending_backup_filename, library["tanks"].size(), "" if library["tanks"].size() == 1 else "s"
	], "ok")

func _on_save_canceled() -> void:
	backup_busy = false
	_pending_backup_text = ""
	_set_backup_status("Backup cancelled — no file was written.", "")

func _start_restore_file() -> void:
	wake()
	_release_focus()
	_reset_restore_preview()
	_set_backup_status("Choose a FishTankSim backup file…", "")
	restore_dialog.current_file = ""
	restore_dialog.popup_centered_ratio(0.75)

func _on_restore_file_selected(path: String) -> void:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		_set_backup_status("Could not open backup file: " + error_string(FileAccess.get_open_error()), "err")
		return
	if f.get_length() > 5 * 1024 * 1024:
		f.close()
		_set_backup_status("Backup file is too large (max 5 MB).", "err")
		return
	var text := f.get_as_text()
	f.close()
	_preview_restore_from_text(text)

func _on_restore_canceled() -> void:
	_set_backup_status("Restore cancelled.", "")

func _toggle_paste_box() -> void:
	if lib_paste_box != null:
		lib_paste_box.visible = not lib_paste_box.visible

func _read_pasted_backup() -> void:
	wake()
	_reset_restore_preview()
	var text := backup_text_edit.text if backup_text_edit != null else ""
	if text.strip_edges().is_empty():
		_set_backup_status("Paste a backup JSON into the box first, then press \"Read pasted backup\".", "err")
		return
	_preview_restore_from_text(text)

func _set_backup_status(text: String, kind := "") -> void:
	if backup_status_label == null:
		return
	backup_status_label.text = text
	var col := MUTED_COLOR
	if kind == "err":
		col = BAD_COLOR
	elif kind == "ok":
		col = GOOD_COLOR
	backup_status_label.add_theme_color_override("font_color", col)

func _reset_restore_preview() -> void:
	pending_restore = null
	if lib_confirm_btn != null:
		lib_confirm_btn.visible = false

func _preview_restore_from_text(text: String) -> void:
	_reset_restore_preview()
	var result := TSModel.parse_backup_text(text)
	if not result.get("ok", false):
		_set_backup_status(str(result.get("error", "That is not valid JSON.")), "err")
		return
	var lib: Dictionary = result["library"]
	for rec in lib["tanks"]:
		TSModel.sanitize_record(rec)
	pending_restore = lib
	var names: Array = []
	for rec in lib["tanks"]:
		names.append(str(rec["name"]))
	var label_parts: Array = names.slice(0, 4)
	var label := ", ".join(label_parts) + (", …" if names.size() > 4 else "")
	var when := "unknown date"
	if result.get("exportedAt") != null:
		when = str(result["exportedAt"]).replace("T", " ").replace("Z", " UTC")
	if lib_confirm_btn != null:
		lib_confirm_btn.visible = true
		lib_confirm_btn.text = "Replace my tanks with this backup (%d)" % lib["tanks"].size()
	var skipped := ""
	if int(result.get("skippedTankCount", 0)) > 0:
		skipped = " (%d unrecognised record(s) skipped)" % int(result["skippedTankCount"])
	_set_backup_status("Backup ready — %d tank%s from %s: %s%s. Restoring will replace the current %d tank%s." % [
		lib["tanks"].size(), "" if lib["tanks"].size() == 1 else "s", when, label, skipped,
		library["tanks"].size(), "" if library["tanks"].size() == 1 else "s"
	], "")

func _confirm_restore() -> void:
	if pending_restore == null:
		return
	_release_focus()
	var restored: Dictionary = pending_restore
	pending_restore = null
	if lib_confirm_btn != null:
		lib_confirm_btn.visible = false
	for wid in worlds:
		worlds[wid].queue_free()
	worlds.clear()
	active_world = null
	active_record = {}
	active_id = ""
	library = restored
	if not _has_tank(str(library["activeTankId"])):
		library["activeTankId"] = str(library["tanks"][0]["id"])
	var rec := _find_record(str(library["activeTankId"]))
	_bind_runtime(rec)
	_refresh_tank_select()
	_render_library()
	_persist(true)
	_set_backup_status("Restored %d tank%s — active: %s. Keep this backup file safe for next time." % [
		library["tanks"].size(), "" if library["tanks"].size() == 1 else "s", str(rec.get("name", ""))
	], "ok")
