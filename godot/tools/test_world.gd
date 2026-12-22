extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	await process_frame
	var failures := 0
	for pid in TSData.TANK_PRESET_ORDER:
		var rec := TSModel.create_tank_record(pid)
		var world := TSWorld.new()
		root.add_child(world)
		world.build(rec)
		await process_frame
		if world.filter_flow_nodes.size() != 5:
			failures += 1
			printerr("FAIL %s: filter flow nodes %d" % [pid, world.filter_flow_nodes.size()])
		var expected_fish := TSData.fish_count(rec)
		if world.fish_list.size() != expected_fish:
			failures += 1
			printerr("FAIL %s: fish %d != %d" % [pid, world.fish_list.size(), expected_fish])
		if world.light_fixtures.size() != 5 or world.filter_groups.size() != 5 or world.co2_groups.size() != 3:
			failures += 1
			printerr("FAIL %s: fixture/equipment counts" % pid)
		if world.plant_sway.size() < 20:
			failures += 1
			printerr("FAIL %s: plant count %d" % [pid, world.plant_sway.size()])
		world.record["sim"]["lightModel"] = "twinBar"
		world.record["sim"]["substrate"] = "gravel"
		world.record["sim"]["filterType"] = "fishToilet"
		world.record["sim"]["co2System"] = "diy"
		world.record["sim"]["co2On"] = true
		world.sync_from_record()
		world.add_food()
		TSModel.feed(rec)
		for i in range(5):
			TSModel.tick_sim(rec, TSData.dims(pid), true)
			world.set_plant_health(rec["plantHealth"])
			world.apply_lighting(rec["sim"])
			await process_frame
		print("[world test] %s: %d fish, %d sway plants, %d food, top %.2f floor %.2f" % [
			pid, world.fish_list.size(), world.plant_sway.size(), world.food_items.size(),
			world.substrate_top_y, world.fish_floor_y
		])
		world.queue_free()
		await process_frame
	print("WORLD TESTS: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(1 if failures > 0 else 0)
