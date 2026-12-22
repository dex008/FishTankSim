extends SceneTree

## Stage-29 feeding tests: mixed food pinch (flakes/pellets/bloodworms/wafer),
## real bite/chew consumption, shrinking food, and flake float-then-sink.

var checks := 0
var fails := 0

func _check(ok: bool, msg: String) -> void:
	checks += 1
	if ok:
		print("  PASS ", msg)
	else:
		fails += 1
		print("  FAIL ", msg)

func _clear_food(world: TSWorld) -> void:
	for item in world.food_items:
		(item["node"] as Node).queue_free()
	world.food_items.clear()

func _only_fish(world: TSWorld) -> TSWorld.Fish:
	while world.fish_list.size() > 1:
		world.fish_list.pop_back()
	return world.fish_list[0]

func _run() -> void:
	print("[test_feeding_behavior] mixed food + real bite/chew")
	var rec := TSModel.create_tank_record("standard40")
	var world := TSWorld.new()
	root.add_child(world)
	world.build(rec)
	world.set_process(false)
	await process_frame
	world.add_food()
	_check(world.food_items.size() == 10, "Feed adds 10 mixed food items")
	var counts := {}
	for item in world.food_items:
		var k: String = str(item["kind"])
		counts[k] = int(counts.get(k, 0)) + 1
	_check(int(counts.get("flake", 0)) == 2 and int(counts.get("pellet", 0)) == 2 and int(counts.get("wafer", 0)) == 1 and int(counts.get("bloodworm", 0)) == 1 and int(counts.get("earthworm", 0)) == 1 and int(counts.get("mosquito", 0)) == 1 and int(counts.get("daphnia", 0)) == 1 and int(counts.get("brine_shrimp", 0)) == 1, "mixed pinch has all 8 foods: 2 flakes, 2 pellets, wafer, bloodworm, earthworm, mosquito larvae, daphnia, brine shrimp")
	_clear_food(world)
	world.add_food("daphnia")
	var all_daphnia := world.food_items.size() == 10
	for item in world.food_items:
		if str(item["kind"]) != "daphnia":
			all_daphnia = false
	_check(all_daphnia, "single-food Feed spawns 10 daphnia")

	var f := _only_fish(world)
	# ---- pellet: two bites, shrink, fully eaten ----
	_clear_food(world)
	world.add_food()
	var pellet: Dictionary = {}
	for item in world.food_items:
		if str(item["kind"]) == "pellet":
			pellet = item
			break
	_check(not pellet.is_empty(), "pellet exists in mixed pinch")
	_clear_food(world)
	pellet["age"] = 0.0
	world.food_items.append(pellet)
	pellet["node"].position = Vector3(0.0, world.fish_floor_y + 0.50, 0.90)
	f.node.position = Vector3(0.32, world.fish_floor_y + 0.50, 0.90)
	f.heading = Vector3(-1, 0, 0)
	f.speed = 0.2
	var saw_eating := false
	var saw_shrink := false
	var start_scale: Vector3 = pellet["base_scale"]
	for i in range(600):
		world._update_food(1.0 / 60.0)
		world._update_fish(1.0 / 60.0, float(i) / 60.0)
		if f.eating:
			saw_eating = true
		if pellet["node"].scale.x < start_scale.x * 0.85:
			saw_shrink = true
		if world.food_items.is_empty():
			break
	_check(saw_eating, "fish locks onto pellet and enters eating state")
	_check(saw_shrink, "pellet visibly shrinks between bites")
	_check(world.food_items.is_empty() and not f.eating, "pellet is fully consumed and eating state ends")

	# ---- wafer: multi-bite, longer chew ----
	_clear_food(world)
	world.add_food()
	var wafer: Dictionary = {}
	for item in world.food_items:
		if str(item["kind"]) == "wafer":
			wafer = item
			break
	_clear_food(world)
	wafer["age"] = 0.0
	world.food_items.append(wafer)
	wafer["node"].position = Vector3(0.0, world.fish_floor_y + 0.50, 0.90)
	f.node.position = Vector3(0.32, world.fish_floor_y + 0.50, 0.90)
	f.heading = Vector3(-1, 0, 0)
	f.speed = 0.2
	var max_bites := 0
	var eating_frames := 0
	for i in range(1200):
		world._update_food(1.0 / 60.0)
		world._update_fish(1.0 / 60.0, 2.0 + float(i) / 60.0)
		if f.eating:
			eating_frames += 1
		max_bites = maxi(max_bites, f.eat_bites_done)
		if world.food_items.is_empty():
			break
	_check(max_bites >= 3, "wafer takes multiple bites (max bites=%d)" % max_bites)
	_check(eating_frames >= 50, "wafer eating lasts longer / chew sequence visible (%d frames)" % eating_frames)
	_check(world.food_items.is_empty(), "wafer is fully consumed")

	# ---- flake floats at surface before getting waterlogged ----
	_clear_food(world)
	world.fish_list.clear()
	world.add_food()
	var flake: Dictionary = {}
	for item in world.food_items:
		if str(item["kind"]) == "flake":
			flake = item
			break
	var flake_y0: float = flake["node"].position.y
	for i in range(60):
		world._update_food(1.0 / 60.0)
	_check(absf(flake["node"].position.y - flake_y0) < 0.03, "flake floats near the surface during first second")
	for i in range(180):
		world._update_food(1.0 / 60.0)
	_check(flake["node"].position.y < flake_y0 - 0.03, "flake eventually sinks after floating")
	_check(not bool(flake["resting"]) or flake["node"].position.y <= world.fish_floor_y + 0.03, "food never sinks below tank floor")

	world.queue_free()
	await process_frame
	print("[test_feeding_behavior] checks=%d fails=%d" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _initialize() -> void:
	_run.call_deferred()
