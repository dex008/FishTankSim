extends SceneTree

var failures := 0
var main: Node

func check(cond: bool, msg: String) -> void:
	if not cond:
		failures += 1
		printerr("FAIL: " + msg)
	else:
		print("ok: " + msg)

func _initialize() -> void:
	_run.call_deferred()

func _find_index(ids: Array, val: String) -> int:
	return ids.find(val)

func _run() -> void:
	var test_path := "user://test_ui_library.json"
	OS.set_environment("GODOT_LIBRARY_PATH", test_path)
	var abs_test := ProjectSettings.globalize_path(test_path)
	if FileAccess.file_exists(test_path):
		DirAccess.remove_absolute(abs_test)
	OS.set_environment("GODOT_CAPTURE", "")
	OS.set_environment("GODOT_UI_STATE", "")
	OS.set_environment("GODOT_DEBUG_PRESET", "")
	var packed := load("res://main.tscn") as PackedScene
	main = packed.instantiate()
	root.add_child(main)
	await process_frame
	await process_frame
	await process_frame
	await process_frame
	# Existing regressions exercise the full (Pro) HUD; Focus/guided path is tested at the end.
	main._set_focus_mode(false, false)
	var legacy_guide: Array = []
	for gs in TSModel.GUIDE_STEPS:
		legacy_guide.append(str(gs["id"]))
	main.active_record["sim"]["guideDone"] = legacy_guide

	check(main.library["tanks"].size() == 1, "starts with one default tank")
	check(main.active_world != null and main.active_id == main.library["activeTankId"], "active world bound")
	check(main.active_world.fish_list.size() == 4, "default tank starts with 2 pairs = 4 adult mollies")
	check(main.stats_panel != null and main.tank_select != null, "UI built")
	check(main.btn_power.has("addfish") and main.btn_power.has("time"), "Add fish and time-speed buttons exist")
	main._on_time_pressed()
	check(absf(main.time_scale - 1.0 / 48.0) < 0.0001, "time button cycles 1m=1d → 1s=30m")
	main._on_time_pressed()
	check(absf(main.time_scale - 1.0 / 24.0) < 0.0001, "time button cycles → 1s=60m")
	main._on_time_pressed()
	check(absf(main.time_scale - 0.25) < 0.0001, "time button cycles → 1s=6h (maximum)")
	main._on_time_pressed()
	check(absf(main.time_scale - 1.0 / 60.0) < 0.0001, "time button wraps back to 1 real minute = 1 sim day")
	check(TSData.TIME_SPEEDS.max() <= 0.25 + 0.00001, "no time option faster than 1 second = 6 simulated hours")
	check(main.btn_power["time"].text.contains("TIME") and main.btn_power["time"].text.contains("1m=1d"), "TIME button visibly shows its current ratio label")
	main._on_add_fish_pressed()
	check(main.add_fish_panel != null and main.add_fish_panel.visible and main.add_fish_type_list.get_child_count() == 13, "Add fish opens a panel listing 13 fish types with icons")
	check(main.add_fish_capacity_label.text.contains("capacity"), "Add fish panel shows capacity preview")
	main._on_add_fish_type_selected(4)
	main.add_fish_age_slider.value = 5.0
	main._on_add_fish_age_changed(5.0)
	check(main.add_fish_age_label.text.contains("juvenile") and main.add_fish_capacity_label.text.contains("weight 0.45"), "choosing age 5 days previews juvenile stage and bioload weight")
	var vp_add := main.get_viewport().get_visible_rect().size
	check(main.add_fish_panel.position.y >= 0.0 and main.add_fish_panel.position.y + main.add_fish_panel.size.y <= vp_add.y + 1.0, "Add fish panel fits inside the screen with header visible")
	main.add_fish_close_btn.pressed.emit()
	check(not main.add_fish_panel.visible, "Add fish Close button closes the panel")
	main._on_remove_fish_pressed()
	check(main.fish_chooser.visible and main.fish_chooser_list.get_child_count() == 4, "Remove fish opens a chooser listing all 4 living fish")
	var chosen_id: String = str(main.active_record["individuals"][0]["id"])
	var before_remove: int = TSData.fish_count(main.active_record)
	main._on_fish_chosen(chosen_id)
	check(not main.fish_chooser.visible and TSData.fish_count(main.active_record) == before_remove - 1 and int(main.active_record["removed"]) == 1, "choosing a listed fish removes exactly that individual")
	# Draggable/collapsible panels.
	check(main.stats_toggle_btn != null and main.setup_toggle_btn != null, "floating panels have collapse buttons")
	main._toggle_stats_collapsed()
	check(main.stats_collapsed and not main.stats_body.visible, "stats panel collapses into its title bar")
	check(main.stats_toggle_btn.is_visible_in_tree() and main.stats_panel.size.y >= 34.0, "collapsed stats panel keeps its header and expand button visible")
	main.stats_toggle_btn.pressed.emit()
	check(not main.stats_collapsed and main.stats_body.visible, "stats panel expands again")
	check(main.stats_toggle_btn.get_global_rect().position.y < main.stats_panel.position.y + 60.0, "stats header is at the top of the panel")
	main._toggle_setup_collapsed()
	check(main.setup_collapsed and not main.setup_body.visible, "setup panel collapses into its title bar")
	check(main.setup_toggle_btn.is_visible_in_tree() and main.setup_panel.size.y >= 34.0, "collapsed setup keeps its title bar and expand button visible")
	main.setup_toggle_btn.pressed.emit()
	check(not main.setup_collapsed and main.setup_body.visible, "setup panel expands again via its header button")
	check(main.setup_panel.size.y > 100.0, "expanded setup restores full panel size")
	var press := InputEventMouseButton.new(); press.button_index = MOUSE_BUTTON_LEFT; press.pressed = true; press.global_position = Vector2(50, 95)
	main._on_drag_header_gui_input(press, main.stats_panel)
	var drag := InputEventMouseMotion.new(); drag.button_mask = MOUSE_BUTTON_MASK_LEFT; drag.global_position = Vector2(250, 200); drag.relative = Vector2(200, 105)
	main._input(drag)
	var rel := InputEventMouseButton.new(); rel.button_index = MOUSE_BUTTON_LEFT; rel.pressed = false; main._input(rel)
	check(main.stats_user_moved and main.stats_panel.position.x > 100.0, "dragging the stats title bar moves the panel")
	main.stats_panel.position = Vector2(16, 84); main.stats_user_moved = false
	# Graphics settings.
	main._open_graphics_settings()
	check(main.graphics_overlay.visible and main.graphics_preset_btn.item_count == 3, "Graphics button opens Performance/Balanced/High settings")
	main._on_graphics_preset_selected(0)
	check(main.graphics_preset == 0 and absf(main.get_viewport().scaling_3d_scale - 1.0) < 0.001 and not main.active_world.dir_light.shadow_enabled and not main.graphics_effects and not main.active_world.effects_enabled, "Performance keeps 3D scale 100% and disables shadows/effects")
	main._on_graphics_effects_pressed()
	check(main.graphics_effects and main.active_world.effects_enabled, "graphics effects toggle re-enables caustics/rays/particles")
	main._on_graphics_effects_pressed()
	check(not main.graphics_effects and not main.active_world.effects_enabled, "graphics effects toggle disables caustics/rays/particles")
	main._on_graphics_effects_pressed()
	main._on_graphics_preset_selected(1)
	check(main.graphics_preset == 1 and main.get_viewport().msaa_3d == Viewport.MSAA_2X, "Balanced preset restores 2× MSAA and shadows")
	check(main.sound != null and main.sound.enabled, "sound manager with ambient loop is active")
	main._on_audio_toggle_pressed()
	check(not main.audio_enabled and not main.sound.enabled, "Sound toggle stops ambience")
	main._on_audio_toggle_pressed()
	main._on_audio_volume_changed(50.0)
	check(main.audio_enabled and absf(main.sound.volume - 0.5) < 0.001, "volume slider updates sound manager")
	main._on_audio_volume_changed(70.0)
	main.graphics_overlay.visible = false

	# Sim + feed
	var sim: Dictionary = main.active_record["sim"]
	var nh3_before := float(sim["nh3"])
	main._on_feed_pressed()
	check(float(sim["nh3"]) > nh3_before and main.active_world.food_items.size() == 10, "feed adds ammonia and 10 food items")
	check(main.msg_label.text.contains("Mission complete") or main.msg_label.text.begins_with("Fed!") or main.msg_label.text.contains("Achievement unlocked"), "feed / mission / achievement message shown")
	check(main.missions_panel != null and main.missions_list.get_child_count() >= 5, "FIRST AQUARIUM mission panel lists 5 guided tasks plus FRY WATCH")
	check(bool(main._missions_state().get("feed", false)), "feeding completes the Feed mission")
	var gravid_name := ""
	for ind in main.active_record["individuals"]:
		if str(ind.get("sex", "")) == "F" and str(ind.get("stage", "")) == "adult":
			ind["gravid_days"] = 1.5
			gravid_name = str(ind.get("name", ""))
			break
	main._refresh_missions_panel()
	check(main._breeding_watch_text().contains("GRAVID") and main._breeding_watch_text().contains(gravid_name), "FRY WATCH names the gravid female that will give fry")
	for mk in ["water", "add", "plants", "fry"]:
		main._complete_mission(mk)
	check(main.missions_progress_label.text.contains("COMPLETE") and main.missions_close_btn.visible, "completed guide shows NEXT THINGS TO DO and Close guide")
	check(main._next_goals_text().size() >= 4, "completed guide lists next goals")
	main._close_missions_guide()
	check(not main.missions_panel.visible and bool(main._missions_state().get("guide_closed", false)), "Close guide hides completed mission panel and saves state")
	main._toggle_missions_panel()
	check(main.missions_panel.visible, "Missions button reopens the completed guide")
	main.missions_panel.visible = false
	main.active_record["careLevel"] = 3
	main.active_record["careXP"] = 12.0
	main._last_care_level = 2
	main._update_stats_ui()
	check(main.care_level_overlay.visible and main.care_level_title_label.text == "Aquascaper", "Care level-up shows visible LEVEL UP overlay with new title")
	main._hide_care_level_up()
	check(not main.care_level_overlay.visible, "Continue closes LEVEL UP overlay")
	check(main.tank_grade_label.text.contains("TANK GRADE") and main.care_badge.text.contains("Aquascaper"), "stats show care title and live TANK GRADE")
	var card_ind: Dictionary = main.active_record["individuals"][0]
	var card_id: String = str(card_ind["id"])
	main._open_fish_card(card_id)
	check(main.fish_card.visible and main.fish_card_info.text.contains("Satiety") and main.fish_card_info.text.contains("Mood / breeding") and main.fish_card_info.text.contains("Genome"), "tap/open fish card shows profile, satiety, genome and mood")
	check(main.fish_card.size.x <= 380.0 and main.fish_card.size.y <= 430.0, "fish card is compact and fits its content")
	check(main.active_world.fish_list[0].mood_label != null, "fish have 3D mood bubble labels")
	main.fish_card_name_edit.text = "Molly Test"
	main._rename_fish_from_card()
	check(str(main._find_ind_by_id(card_id).get("name", "")) == "Molly Test", "Rename fish updates individual name")
	main._find_ind_by_id(card_id)["condition"] = "finrot"
	main.active_record["sim"]["coins"] = 50
	if not (main.active_record["sim"].get("achievements", null) is Dictionary):
		main.active_record["sim"]["achievements"] = {}
	for ach_def in TSModel.ACHIEVEMENTS:
		main.active_record["sim"]["achievements"][str(ach_def["id"])] = true
	main._refresh_fish_card()
	check(main.fish_card_info.text.contains("Fin rot") and main.fish_card_treat_btn.visible, "Fish Card shows disease and Treat button")
	main._treat_fish_from_card()
	check(float(main._find_ind_by_id(card_id).get("treatment_days", 0.0)) > 0.0 and int(main.active_record["sim"]["coins"]) == 35, "Treat deducts 15 coins and starts treatment")
	main._close_fish_card()
	check(not main.fish_card.visible, "Close fish card hides it")
	main._open_breed_panel()
	check(main.breed_panel.visible and main.breed_sire_list.get_child_count() >= 1 and main.breed_dam_list.get_child_count() >= 1, "Breed opens panel with adult male and female lists")
	check(main.breed_forecast_label.text.contains("Forecast") and main.breed_forecast_label.text.contains("Genetics") and main.breed_log_label.text.contains("BREEDING LOG") and main.breed_strain_label.text.contains("STRAIN COLLECTION"), "Breeder panel shows genetic forecast, breeding log and strain collection")
	main._confirm_breed_pair()
	check(main.active_record["sim"].get("breedPair", null) is Dictionary and str(main.active_record["sim"]["breedPair"].get("sire", "")) == main.breed_sire_id and main.breed_active_label.text.contains("Active pair"), "Pair these fish saves active sire and dam")
	main._open_collection_book()
	check(main.collection_panel.visible and main.collection_list.get_child_count() == 13 and main.collection_summary.text.contains("Discovered"), "Collection book shows 13 strains with discovered state")
	main.collection_panel.visible = false
	main.breed_panel.visible = false
	main._open_fish_card(card_id)
	main._open_pedigree_for_card()
	check(main.pedigree_panel.visible and main.pedigree_info_label.text.contains("Parents"), "Fish Card Pedigree opens parent tree")
	main.pedigree_panel.visible = false
	main._close_fish_card()
	main._open_editor()
	check(main.editor_panel.visible and main.editor_palette_buttons.size() >= 19 and not main.stats_panel.visible, "Aquascape Editor opens with rock/wood/plant palette and hides HUD panels")
	var ed_rock: String = main._editor_add_item("rock", "seiryu_iwa", 0.0, 0.0)
	check(main._editor_items().size() == 1 and main.active_world.custom_nodes.size() == 1, "placing a rock adds it to custom layout and world")
	var ed_rot0: float = float(main._editor_find_item(ed_rock).get("yaw", 0.0))
	main._editor_action("rot_r")
	check(float(main._editor_find_item(ed_rock).get("yaw", 0.0)) != ed_rot0, "Rotate action updates selected object yaw")
	main._editor_add_item("plant", "rotala", 1.0, 0.2)
	check(main._editor_items().size() == 2 and main.active_world.custom_nodes.size() == 2, "placing a plant adds a swaying custom plant")
	main._editor_action("clear")
	check(main._editor_items().is_empty() and main.active_world.custom_nodes.is_empty(), "Clear all restores procedural preset layout")
	main._close_editor()
	check(not main.editor_panel.visible and main.stats_panel.visible, "Closing Aquascape Editor restores HUD panels")
	main.active_record["sim"]["coins"] = 0
	main._open_daily_panel()
	check(main.daily_panel.visible and main.daily_missions_box.get_child_count() == 3 and main.daily_summary_label.text.contains("Coins"), "Daily panel shows 3 missions, coins and streak")
	for dk in ["feed", "water", "dose", "add", "birth"]:
		TSModel.daily_progress(main.active_record, dk, 2 if dk == "feed" else 1)
	main._refresh_daily_panel()
	main._on_daily_claim(0)
	check(int(main.active_record["sim"].get("coins", 0)) > 0 and bool(main.active_record["sim"]["dailyMissions"][0]["claimed"]), "Claiming completed daily mission awards coins")
	main.active_record["sim"]["coins"] = 100
	main._on_daily_buy("polish")
	check(int(main.active_record["sim"]["coins"]) == 70, "Care shop purchase deducts coins")
	main.daily_panel.visible = false
	main._open_journal_panel()
	check(main.journal_panel.visible and main.achievements_box.get_child_count() == TSModel.ACHIEVEMENTS.size() and main.journal_summary_label.text.contains("Achievements"), "Journal panel shows journal entries and 14 achievements")
	check(main.journal_entries_box.get_child_count() > 0 and main.journal_summary_label.text.contains("Journal entries"), "Journal records feed/water/daily events")
	main.journal_panel.visible = false
	main._open_photo_mode()
	check(main.photo_mode and main.photo_bar.visible and not main.title_block.visible, "Photo mode hides HUD and shows photo toolbar")
	main._photo_camera_preset("front")
	main._toggle_photo_orbit()
	check(main.photo_auto_orbit, "Photo mode auto orbit toggle works")
	main._close_photo_mode()
	check(not main.photo_mode and main.title_block.visible, "Exit photo mode restores HUD")
	check(main.food_opt != null and main.food_opt.item_count == 9, "food selector lists Mixed variety + 8 foods")
	main._on_food_selected(7)
	check(main.food_choice == "daphnia" and str(main.food_ids[7]) == "daphnia", "selecting daphnia sets the next feed type")
	main._on_food_selected(0)
	check(main.food_choice == "mix", "food selector can return to mixed variety")

	# Power buttons
	main._on_light_pressed()
	check(sim["light"] == false and main.active_world.dir_light.light_energy < 0.2, "light toggles and lighting updates")
	main._on_light_pressed()
	check(sim["light"] == true, "light back on")
	main._on_filter_pressed()
	check(sim["filter"] == false and main.msg_label.text.begins_with("Filter OFF"), "filter toggle message")
	main._on_filter_pressed()
	main._on_air_pressed()
	check(sim["air"] == false, "aerator toggles")
	main._on_air_pressed()
	main._on_co2_pressed()
	check(sim["co2On"] == true and main.active_world.co2_bubbles.emitting == true, "CO2 toggles with bubbles")
	main._on_fert_pressed()
	check(float(sim["fert"]) > 0.4, "liquid fertilizer from HUD")
	main._on_air_pressed()
	check(sim["air"] == false, "aerator off again")

	# Setup options
	var sub_ids: Array = main.setup_ids["substrate"]
	main._on_setup_selected(_find_index(sub_ids, "gravel"), "substrate")
	check(sim["substrate"] == "gravel", "substrate selection")
	check(main.active_world.substrate_top_material.albedo_color.is_equal_approx(TSData.SUBSTRATES["gravel"]["base"]), "substrate material updates")
	var filter_ids: Array = main.setup_ids["filter"]
	main._on_setup_selected(_find_index(filter_ids, "fishToilet"), "filter")
	check(sim["filterType"] == "fishToilet" and main.active_world.filter_groups["fishToilet"].visible, "filter selection + model")
	var co2_ids: Array = main.setup_ids["co2System"]
	main._on_setup_selected(_find_index(co2_ids, "diy"), "co2System")
	check(sim["co2System"] == "diy", "CO2 system selection")
	var light_ids: Array = main.setup_ids["lightModel"]
	main._on_setup_selected(_find_index(light_ids, "twinBar"), "lightModel")
	check(sim["lightModel"] == "twinBar" and main.active_world.light_fixtures["twinBar"].visible, "light model selection + fixture")
	main._on_dimmer_changed(55.0)
	check(absf(float(sim["lightDim"]) - 55.0) < 0.01, "dimmer change applies")
	check(main.dim_value_label.text == "55%", "dimmer label")

	# Ticks + plant care
	for i in range(30):
		main._tick_active(true)
	check(not main.plant_factors.is_empty(), "plant factors populated")
	check(main.care_panel.visible == false, "care panel starts closed")
	main._toggle_care()
	await process_frame
	check(main.care_open and main.care_panel.visible, "care panel opens")
	check(main.care_list_vbox.get_child_count() > 0, "care panel lists plant status")
	main._on_care_fert()
	main._on_care_root()
	check(float(sim["fert"]) > 0.0 and float(sim["rootTabs"]) > 0.3, "care dosing buttons work")
	main._on_care_light()
	check(float(sim["lightDim"]) == 100.0, "care Light 100% button works")
	main._close_care()
	check(main.val_plants is Button, "Plants care value is a real button")
	main.val_plants.pressed.emit()
	await process_frame
	check(main.care_open and main.care_panel.visible, "tapping the coloured needs-care value opens the care panel")
	main._close_care()

	# New tank form
	main._open_library()
	await process_frame
	check(main.library_open and main.library_overlay.visible, "library opens")
	main._toggle_new_tank_form()
	await process_frame
	check(main.new_tank_form.visible, "new tank form opens")
	var preset_ids: Array = main.new_ids["preset"]
	var nano_idx := _find_index(preset_ids, "nano")
	main.new_opts["preset"].select(nano_idx)
	main._on_new_preset_changed(nano_idx)
	check(main.new_name_edit.text == "Nano cube", "preset change suggests name")
	main.new_name_edit.text = "Second tank"
	main._name_edited = true
	main._create_tank_from_form()
	await process_frame
	await process_frame
	check(main.library["tanks"].size() == 2, "new tank added")
	check(str(main.active_record["presetId"]) == "nano" and main.active_world.fish_list.size() == 4, "new nano tank active with 2 pairs = 4 fish")
	check(main.title_tank_label.text == "Second tank", "title updates to new tank")
	check(main.library_open == false, "library closes after create")

	# Duplicate, rename, delete
	main._open_library()
	await process_frame
	var active_rec: Dictionary = main._find_record(main.active_id)
	main._duplicate_tank(main.active_id)
	await process_frame
	check(main.library["tanks"].size() == 3, "duplicate adds tank")
	var copy_id := ""
	for rec in main.library["tanks"]:
		if str(rec["name"]).ends_with("copy"):
			copy_id = str(rec["id"])
	check(copy_id != "", "copy record exists")
	check(main.worlds.size() == 2, "only active/new worlds cached so far")
	var le := LineEdit.new()
	le.text = "Renamed copy"
	main._rename_tank(copy_id, le)
	check(str(main._find_record(copy_id)["name"]) == "Renamed copy", "rename tank")
	le.text = "   "
	main._rename_tank(copy_id, le)
	check(le.text == "Renamed copy", "empty rename reverts")
	var temp_btn := Button.new()
	main._on_delete_pressed(copy_id, temp_btn)
	check(temp_btn.text == "Confirm delete?", "delete requires confirmation")
	main._on_delete_pressed(copy_id, temp_btn)
	check(main.library["tanks"].size() == 2, "confirmed delete removes tank")

	# Switch active tank + screensaver
	main._close_library()
	var before_active: String = str(main.active_id)
	var other_id := ""
	for rec in main.library["tanks"]:
		if str(rec["id"]) != before_active:
			other_id = str(rec["id"])
	main._switch_active_tank(other_id)
	await process_frame
	check(main.active_id == other_id, "switch active tank")
	check(main.title_tank_label.text == "My 40 L planted tank", "switched tank title")
	main.set_screen(true)
	check(main.screen_mode and main.hud_root.visible == false and main.wake_label.visible, "screensaver hides HUD and shows wake hint")
	main.set_screen(false)
	check(main.screen_mode == false and main.hud_root.visible, "screensaver exits")

	# Cozy Breeder Orders: goal card, panel, filtered delivery via fish chooser, reputation unlock.
	var orders_today := TSModel.daily_date()
	TSModel.ensure_orders(main.active_record, orders_today)
	var donor := {}
	for di in main.active_record["individuals"]:
		if di is Dictionary and bool(di.get("alive", true)):
			donor = di; break
	check(not donor.is_empty(), "UI test has a living fish for order delivery")
	var dtr := TSModel.traits_from_loci(TSModel.individual_loci(donor))
	var dreq := {"color": str(dtr["color"]), "pattern": str(dtr["pattern"]), "body": str(dtr["body"]), "stage": str(donor.get("stage", "adult")), "sex": str(donor.get("sex", "F")), "min_health": 0.0, "count": 1}
	if str(dtr["tail"]) != "round": dreq["tail"] = str(dtr["tail"])
	if str(dtr["dorsal"]) != "short": dreq["dorsal"] = str(dtr["dorsal"])
	main.active_record["sim"]["orders"][0] = {"id": "ui_ord", "customer": "Café Nautilus", "template": int(donor.get("template", 0)), "req": dreq, "reward_coins": 55, "reward_rep": 20, "delivered": false, "delivered_count": 0, "date": orders_today}
	main.active_record["sim"]["reputation"] = 0
	main._refresh_goal_card()
	check(main.goal_card != null and main.goal_card.visible and main.goal_title_label.text.length() > 3, "Goal Card is visible with next customer order")
	main._open_orders_panel()
	check(main.orders_panel.visible and main.orders_list_box.get_child_count() == 4 and main.orders_summary_label.text.contains("REPUTATION"), "Orders panel shows reputation summary and 4 order rows")
	check(not main.goal_card.visible, "Goal Card hides while Orders panel is open")
	var first_ord: Dictionary = main.active_record["sim"]["orders"][0]
	var give_id := ""
	for oi in main.active_record["individuals"]:
		if oi is Dictionary and TSModel.order_matches(oi, first_ord["req"]):
			give_id = str(oi["id"]); break
	check(not give_id.is_empty(), "first customer order has a matching starter fish")
	var pre_coins: int = int(main.active_record["sim"].get("coins", 0))
	var pre_rep: int = int(main.active_record["sim"].get("reputation", 0))
	main._start_order_delivery(0)
	check(main.fish_chooser.visible and main.fish_chooser_mode == "deliver", "delivery opens filtered fish chooser")
	main._on_fish_chosen(give_id)
	check(not main.fish_chooser.visible and int(main.active_record["sim"]["reputation"]) > pre_rep and int(main.active_record["sim"]["coins"]) > pre_coins, "delivering fish pays coins and reputation")
	check(bool(main.active_record["sim"]["orders"][0].get("delivered", false)) and main.goal_card.visible, "delivered order completes and Goal Card returns")
	main.active_record["sim"]["reputation"] = 40
	main._open_orders_panel()
	main._refresh_orders_panel()
	check(TSModel.order_slots(main.active_record) == 3 and main.orders_summary_label.text.contains("Local Supplier"), "reputation 40 unlocks third slot and Local Supplier title")
	main._close_orders_panel()
	# Economy: Fish Shop uses coins; Ornament Shop sells decor that appears in the Editor.
	main.active_record["sim"]["coins"] = 500
	main._on_add_fish_pressed()
	main._on_add_fish_type_selected(11)
	main.add_fish_age_slider.value = 30.0
	main._refresh_add_fish_preview()
	var shop_price: int = TSModel.fish_price(11, 30.0)
	var count_before_buy: int = (main.active_record["individuals"] as Array).size()
	check(main.add_fish_price_label.text.contains("Price") and not main.add_fish_confirm_btn.disabled, "Fish Shop shows price and enables Buy when coins are enough")
	main._confirm_add_fish()
	check((main.active_record["individuals"] as Array).size() == count_before_buy + 1 and int(main.active_record["sim"]["coins"]) == 500 - shop_price, "buying fish in UI deducts coins and adds fish")
	main.active_record["sim"]["coins"] = 0
	main._on_add_fish_pressed()
	main._on_add_fish_type_selected(0)
	main._refresh_add_fish_preview()
	check(main.add_fish_confirm_btn.disabled and main.add_fish_price_label.text.contains("NOT ENOUGH COINS"), "Fish Shop disables Buy when coins are insufficient")
	main.add_fish_panel.visible = false
	main.active_record["sim"]["coins"] = 500
	main._open_ornament_shop()
	var orn_cost: int = int(TSData.ORNAMENTS["amphora"]["price"])
	check(main.ornament_panel.visible and main.ornament_summary_label.text.contains("Coins: 500"), "Ornament Shop opens with coin balance")
	main._on_buy_ornament("amphora")
	check(TSModel.owns_ornament(main.active_record, "amphora") and int(main.active_record["sim"]["coins"]) == 500 - orn_cost, "buying ornament deducts coins and records ownership")
	main.ornament_panel.visible = false
	main._open_editor()
	check(main.editor_palette_buttons.size() >= 20, "Editor palette includes newly owned ornament")
	var orn_item: String = main._editor_add_item("ornament", "amphora", 0.0, 0.0)
	var orn_world := false
	for cn in main.active_world.custom_nodes:
		if str(cn.get("kind", "")) == "ornament" and str(cn.get("type", "")) == "amphora": orn_world = true
	check(not orn_item.is_empty() and orn_world, "placing owned ornament builds a 3D ornament node")
	main._editor_action("clear")
	main._close_editor()

	# Backup / restore UI flow
	main._open_library()
	await process_frame
	var backup_text: String = main._create_backup_text()
	var parsed := TSModel.parse_backup_text(backup_text)
	check(parsed.get("ok", false) and parsed["library"]["tanks"].size() == 2, "backup text roundtrip")
	main._preview_restore_from_text(backup_text)
	check(main.pending_restore != null and main.lib_confirm_btn.visible, "restore preview shows confirm button")
	main._preview_restore_from_text("not json")
	check(main.pending_restore == null and not main.lib_confirm_btn.visible, "invalid restore clears preview")
	main.backup_text_edit.text = backup_text
	main._read_pasted_backup()
	check(main.pending_restore != null, "pasted backup previews")
	main._confirm_restore()
	await process_frame
	check(main.library["tanks"].size() == 2 and main.active_world != null, "restore replaces library and rebuilds active world")
	check(main.backup_status_label.text.begins_with("Restored"), "restore status")
	main._close_library()
	# Focus mode + guided path: one coach card, one compact dock, Tools drawer for every hidden panel.
	var fs: Dictionary = main.active_record["sim"]
	fs["guideDone"] = []
	fs["guideFlags"] = {}
	fs["ownedOrnaments"] = []
	fs["ordersCompleted"] = 0
	if fs.get("breedPair", null) is Dictionary:
		fs.erase("breedPair")
	var guide_stats: Dictionary = fs.get("stats", {}) if fs.get("stats", null) is Dictionary else {}
	for sk in ["feeds", "waters", "daily_claims", "bought_fish", "bought_ornaments", "ornaments_placed", "photos"]:
		guide_stats[sk] = 0
	fs["stats"] = guide_stats
	fs["coins"] = 0
	main._set_focus_mode(true, false)
	main.guide_hidden = false
	main._check_guide_now()
	check(main.focus_mode and main.focus_dock.visible and main.guide_card.visible, "Focus mode shows compact dock and guided coach card")
	check(not main.stats_panel.visible and not main.setup_panel.visible and not main.missions_panel.visible, "Focus mode hides dense stats, setup and missions panels")
	check(not main.title_full_buttons[0].visible and not main.zoom_hbox.visible, "Focus mode hides extra title buttons and zoom widgets")
	check(main.guide_step_label.text.contains("1 /") and main.guide_title_label.text.contains("Beri makan"), "Guide starts at step 1 (feed) for a fresh path")
	main._on_guide_cta_pressed()
	check(main.guide_title_label.text.contains("Segarkan air") and int(main.active_record["sim"]["coins"]) >= 20, "Guide CTA feeds fish, awards coins and advances to water step")
	main._on_guide_cta_pressed()
	check(main.guide_title_label.text.contains("Kenali ikanmu"), "Guide CTA changes water and advances to Fish Card step")
	main._on_guide_cta_pressed()
	check(main.fish_card.visible and main.guide_title_label.text.contains("Daily"), "Guide CTA opens Fish Card, flags tutorial and advances to Daily step")
	main._close_fish_card()
	main._toggle_focus_tools()
	check(main.focus_tools_panel.visible and not main.guide_card.visible and main.focus_tools_box.get_child_count() >= 6, "Tools drawer opens grouped hidden tools and hides coach card")
	main._focus_tools_action("stats")
	check(main.stats_panel.visible and not main.focus_tools_panel.visible and not main.guide_card.visible, "Tools can temporarily show Water Lab stats in Focus mode")
	main._toggle_focus_tools()
	main._focus_tools_action("stats")
	check(not main.stats_panel.visible and main.guide_card.visible, "Hiding optional stats brings the coach card back")
	main._hide_guide_card()
	check(not main.guide_card.visible, "Nanti hides the guide card")
	main._toggle_focus_tools()
	main._focus_tools_action("guide")
	check(main.guide_card.visible, "Tools > Tampilkan Panduan restores the guide card")
	main._set_focus_mode(false, false)
	check(not main.focus_dock.visible and main.stats_panel.visible and main.setup_panel.visible and main.title_full_buttons[0].visible and not main.guide_card.visible, "Switching to Full mode restores all panels and title buttons")
	main._set_focus_mode(true, false)
	check(main.focus_dock.visible and not main.stats_panel.visible and main.guide_card.visible, "Switching back to Focus mode hides the dense HUD again")
	main._set_focus_mode(false, false)

	# Persistence roundtrip through temp file
	main._persist(true)
	var saved := TSModel.load_library(test_path)
	check(saved["tanks"].size() == 2, "library persisted to disk")
	check(str(saved["activeTankId"]) == main.active_id, "active tank persisted")

	# Save/emit a final log
	main.queue_free()
	await process_frame
	DirAccess.remove_absolute(abs_test)
	print("UI TESTS: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(1 if failures > 0 else 0)
