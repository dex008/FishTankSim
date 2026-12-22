extends SceneTree

## Lighting / equipment feedback checks for the next pass.
## Run:
##   godot --headless --path godot --script res://tools/test_lighting_equipment.gd

var _checks := 0
var _fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, msg: String) -> void:
	_checks += 1
	if ok:
		print("  PASS ", msg)
	else:
		_fails += 1
		print("  FAIL ", msg)


func _run() -> void:
	print("[test_lighting_equipment] lamp profiles + water chemistry feedback")
	var dims := TSData.dims("standard40")
	var world := TSWorld.new()
	root.add_child(world)
	world.build(TSModel.create_tank_record("standard40"))
	await process_frame

	# --- lamp types have distinct, observable render profiles -----------------
	var sim: Dictionary = {"lightModel": "nanoClip", "lightDim": 80.0, "light": true}
	var signatures: Array = []
	var dir_by_model := {}
	var glow_by_model := {}
	var y_by_model := {}
	var beam_width := {}
	var beam_alpha := {}
	var beam_visible := {}
	for model in TSData.LIGHT_ORDER:
		sim["lightModel"] = model
		world.apply_lighting(sim)
		var d: float = world.dir_light.light_energy
		var g: float = world.glow_light.light_energy
		dir_by_model[model] = d
		glow_by_model[model] = g
		y_by_model[model] = world.glow_light.position.y
		beam_width[model] = (world.rays[1].mesh as CylinderMesh).bottom_radius
		beam_alpha[model] = (world.ray_mats[0] as StandardMaterial3D).albedo_color.a
		var bc := 0
		for r in world.rays:
			if r.visible:
				bc += 1
		beam_visible[model] = bc
		signatures.append("%s:%.3f:%.3f:%s" % [model, d, g, str(world.glow_light.light_color)])
		_check(world.light_fixtures[model].visible, model + " fixture is the visible one")
		_check(world.light_fixtures.size() == 5, "five lamp fixtures exist")
	_check(dir_by_model["nanoClip"] < dir_by_model["slimLed"] and dir_by_model["slimLed"] < dir_by_model["fullSpectrum"], "nano < slim < full-spectrum light energy")
	_check(dir_by_model["fullSpectrum"] < dir_by_model["pendant"] and dir_by_model["pendant"] < dir_by_model["twinBar"], "full-spectrum < pendant < twin-tube light energy")
	_check(dir_by_model["twinBar"] > dir_by_model["nanoClip"] * 2.0, "lamp type can more than double key light")
	_check(glow_by_model["twinBar"] > glow_by_model["nanoClip"] * 2.0, "lamp type can more than double top glow")
	_check(absf(float(y_by_model["pendant"]) - float(y_by_model["slimLed"])) > 0.3, "pendant glow sits higher than the slim bar")
	var uniq := {}
	for s in signatures:
		uniq[s] = true
	_check(uniq.size() == 5, "all five lamp profiles are visibly distinct")
	_check(beam_width["nanoClip"] < beam_width["slimLed"] and beam_width["fullSpectrum"] < beam_width["pendant"] and beam_width["fullSpectrum"] > beam_width["slimLed"] and beam_width["twinBar"] > beam_width["slimLed"], "lamp beams have distinct widths (pendant widest single cone, twin bars wide, nano narrow)")
	_check(beam_visible["nanoClip"] == 1 and beam_visible["pendant"] == 1 and beam_visible["slimLed"] == 0 and beam_visible["fullSpectrum"] == 0 and beam_visible["twinBar"] == 0, "only directed nanoClip and pendant have a visible cone; multi-LED bars use even diffuse wash (1/0/0/1/0)")
	_check(beam_alpha["twinBar"] > beam_alpha["fullSpectrum"] and beam_alpha["fullSpectrum"] > beam_alpha["slimLed"] and beam_alpha["slimLed"] > beam_alpha["nanoClip"], "beam alpha rises with lamp output")
	var cool := TSData.LIGHTS["nanoClip"]["tint"]
	var warm := TSData.LIGHTS["pendant"]["tint"]
	_check(cool.b > cool.r and warm.r > warm.b, "nano is cool-blue; pendant is warm-amber")
	sim["lightModel"] = "nanoClip"
	world.apply_lighting(sim)
	_check((world.ray_mats[0] as StandardMaterial3D).albedo_color.b > (world.ray_mats[0] as StandardMaterial3D).albedo_color.r, "rays carry the cool lamp colour when nano is selected")

	sim["lightModel"] = "fullSpectrum"
	world.apply_lighting(sim)
	var d80: float = world.dir_light.light_energy
	sim["lightDim"] = 40.0
	world.apply_lighting(sim)
	_check(world.dir_light.light_energy < d80 * 0.7, "dimmer visibly lowers the key light")
	sim["lightDim"] = 80.0
	sim["light"] = false
	world.apply_lighting(sim)
	_check(world.dir_light.light_energy < 0.08 and world.glow_light.light_energy < 0.15, "light OFF leaves only a dim ambient glow")
	sim["light"] = true
	world.apply_lighting(sim)

	# --- water chemistry responds to equipment choices -------------------------
	var base := _simulate("hob", true, "pressurized", false, "fullSpectrum", 80.0, 30)
	var can := _simulate("canister", true, "pressurized", false, "fullSpectrum", 80.0, 30)
	var toilet := _simulate("fishToilet", true, "pressurized", false, "fullSpectrum", 80.0, 30)
	var hob := base["sim"] as Dictionary
	var cs := can["sim"] as Dictionary
	var ts := toilet["sim"] as Dictionary
	_check(float(cs["nh3"]) < float(hob["nh3"]), "canister holds NH3 below HOB (%0.3f < %0.3f ppm)" % [float(cs["nh3"]), float(hob["nh3"])])
	_check(float(cs["o2"]) > float(hob["o2"]) + 0.2, "canister flow raises O2 above HOB (%0.2f > %0.2f mg/L)" % [float(cs["o2"]), float(hob["o2"])])
	_check(float(ts["nh3"]) >= float(cs["nh3"]) and float(ts["no2"]) >= float(cs["no2"]) - 0.0005, "weak-bio fish toilet is not cleaner than canister (NH3 %.3f vs %.3f, NO2 %.3f vs %.3f)" % [float(ts["nh3"]), float(cs["nh3"]), float(ts["no2"]), float(cs["no2"])])
	_check(float(ts["no3"]) < float(cs["no3"]), "canister nitrification produces more NO3 than fish toilet")

	var off := _simulate("hob", true, "pressurized", false, "fullSpectrum", 80.0, 30)
	(off["sim"] as Dictionary)["filter"] = false
	for i in range(30):
		TSModel.tick_sim(off, dims, true)
	_check(float(off["sim"]["nh3"]) > float(hob["nh3"]) * 3.0, "filter OFF makes NH3 climb sharply")
	_check(float(off["sim"]["no2"]) > float(hob["no2"]), "filter OFF makes NO2 climb")

	var air_off := _simulate("hob", false, "pressurized", false, "fullSpectrum", 80.0, 60)
	_check(float(air_off["sim"]["o2"]) < float(hob["o2"]) - 1.5, "aerator OFF drops O2 substantially")
	var can_air_off := _simulate("canister", false, "pressurized", false, "fullSpectrum", 80.0, 60)
	var hob_air_off := _simulate("hob", false, "pressurized", false, "fullSpectrum", 80.0, 60)
	_check(float(can_air_off["sim"]["o2"]) > float(hob_air_off["sim"]["o2"]) + 0.2, "canister flow lifts O2 even without aerator")

	var co2_press := _simulate("hob", true, "pressurized", true, "fullSpectrum", 80.0, 160)
	var co2_diy := _simulate("hob", true, "diy", true, "fullSpectrum", 80.0, 160)
	_check(float(co2_press["sim"]["co2"]) > 25.0, "pressurised CO2 raises dissolved CO2")
	_check(float(co2_diy["sim"]["co2"]) > 12.0 and float(co2_diy["sim"]["co2"]) < float(co2_press["sim"]["co2"]), "DIY CO2 reaches a lower CO2 level than pressurised")
	_check(float(co2_press["sim"]["ph"]) < 6.7 and float(co2_press["sim"]["ph"]) < float(co2_diy["sim"]["ph"]), "dissolved CO2 lowers pH; pressurised is lower than DIY")

	var nano_ticks := _simulate("hob", true, "pressurized", false, "nanoClip", 80.0, 120)
	var twin_ticks := _simulate("hob", true, "pressurized", false, "twinBar", 80.0, 120)
	_check(float(twin_ticks["sim"]["o2"]) > float(nano_ticks["sim"]["o2"]) + 0.05, "brighter lamp produces more O2 through photosynthesis")
	var light_off := _simulate("hob", true, "pressurized", false, "fullSpectrum", 80.0, 60)
	(light_off["sim"] as Dictionary)["light"] = false
	for i in range(60):
		TSModel.tick_sim(light_off, dims, true)
	var light_on := _simulate("hob", true, "pressurized", false, "fullSpectrum", 80.0, 60)
	_check(float(light_off["sim"]["o2"]) < float(light_on["sim"]["o2"]), "light ON raises O2 vs light OFF")
	_check(float(light_off["sim"]["ph"]) < float(light_on["sim"]["ph"]), "light OFF lowers pH slightly")

	print("[test_lighting_equipment] checks=%d fails=%d" % [_checks, _fails])
	world.queue_free()
	await process_frame
	quit(1 if _fails > 0 else 0)


func _simulate(filter_type: String, air_on: bool, co2_system: String, co2_on: bool, light_model: String, dim: float, ticks: int) -> Dictionary:
	var rec := TSModel.create_tank_record("standard40")
	var sim: Dictionary = rec["sim"]
	sim["filterType"] = filter_type
	sim["filter"] = true
	sim["air"] = air_on
	sim["co2System"] = co2_system
	sim["co2On"] = co2_on
	sim["lightModel"] = light_model
	sim["lightDim"] = dim
	sim["light"] = true
	for i in range(ticks):
		TSModel.tick_sim(rec, TSData.dims("standard40"), true)
	return rec
