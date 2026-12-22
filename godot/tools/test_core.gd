extends SceneTree

var failures := 0

func check(cond: bool, msg: String) -> void:
	if not cond:
		failures += 1
		printerr("FAIL: " + msg)
	else:
		print("ok: " + msg)

func approx(a: float, b: float, eps := 0.0001) -> bool:
	return absf(a - b) <= eps

func _initialize() -> void:
	# Catalogs and presets
	check(TSData.TANK_PRESET_ORDER.size() == 12, "12 tank presets (8 sizes + 4 aquascape styles)")
	check(TSData.AQUASCAPE_ORDER.size() == 5, "5 aquascape layouts incl. classic")
	check(TSData.PLANT_ORDER.size() == 10, "10 plant species")
	check(TSData.FOOD_ORDER.size() == 8 and TSData.FOODS.size() == 8, "8 food types")
	check(TSData.LIGHT_ORDER.size() == 5, "5 light models")
	check(TSData.FILTER_ORDER.size() == 5, "5 filters")
	check(TSData.CO2_ORDER.size() == 3, "3 CO2 systems")
	check(TSData.SUBSTRATE_ORDER.size() == 5, "5 substrates")
	check(TSData.MOLLY_CATALOG.size() == 11, "11 molly variants")
	check(int(TSData.tank_volumes("standard40")["water"]) == 36, "standard40 water 36 L")
	check(int(TSData.tank_volumes("nano")["water"]) == 17, "nano water 17 L")
	check(int(TSData.tank_volumes("standard90")["water"]) == 82, "standard90 water 82 L")
	for pair in [["iwagumi60", "iwagumi"], ["jungle60", "jungle"], ["dutch60", "dutch"], ["biotope45", "biotope"]]:
		var ar := TSModel.create_tank_record(str(pair[0]))
		check(str(ar["aquascape"]) == str(pair[1]), str(pair[0]) + " has " + str(pair[1]) + " aquascape layout")
	check(str(TSModel.create_tank_record("standard40")["aquascape"]) == "classic", "legacy presets keep classic layout")
	var custom_scap := TSModel.normalize_tank_record({"id": "custom-1", "presetId": "iwagumi60", "aquascape": "jungle", "fish": {"tetra": 4}})
	check(str(custom_scap["aquascape"]) == "jungle", "per-tank aquascape override survives normalization")
	var bad_scap := TSModel.normalize_tank_record({"id": "bad-1", "presetId": "dutch60", "aquascape": "bogus"})
	check(str(bad_scap["aquascape"]) == "dutch", "invalid aquascape falls back to preset style")

	# Record creation
	var r := TSModel.create_tank_record("standard40", {"name": "Test tank"})
	check(r["name"] == "Test tank", "record name")
	check(TSData.fish_count(r) == 4, "standard40 roster is 2 pairs (4 adult mollies)")
	check(r["plantHealth"].size() == 10 and approx(float(r["plantHealth"]["rotala"]), 0.85), "default plant health 85%")
	check(approx(float(r["sim"]["temp"]), 25.2), "default temp")
	check(r["sim"]["lightModel"] == "fullSpectrum" and int(r["sim"]["lightDim"]) == 80, "preset light defaults")
	check(r["sim"]["co2System"] == "pressurized" and r["sim"]["co2On"] == false, "preset co2 default off")

	# Normalization / schema compatibility (old backup fields, strings, duplicates)
	var raw := {
		"id": "legacy-1", "name": "  Legacy  ", "presetId": "nano",
		"createdAt": "123456", "layoutSeed": 9,
		"fish": {"tetra": "6", "platy": 2.4, "angel": "x"},
		"sim": {"temp": "24.5", "ph": 6.8, "o2": 7.1, "co2": 12, "nh3": "0.02", "no2": 0.01, "no3": "7.5",
			"light": 0, "lightModel": "bogus", "lightDim": 150, "filter": true, "filterType": "nope",
			"air": 0, "co2On": 1, "co2System": "none", "fert": 0.4, "rootTabs": 0.6, "foodClock": 0.3,
			"substrate": "lava"},
		"plantHealth": {"rotala": 0.2, "invalid": 9, "javamoss": "0.4"}
	}
	var n := TSModel.normalize_tank_record(raw)
	check(n["id"] == "legacy-1", "normalize keeps id")
	check(n["name"] == "Legacy", "normalize trims name")
	check(int(n["fish"]["tetra"]) == 6 and int(n["fish"]["platy"]) == 2 and int(n["fish"]["angel"]) == 0, "normalize fish rounding/invalid")
	check(approx(float(n["sim"]["temp"]), 24.5), "normalize numeric string")
	check(n["sim"]["light"] == false and n["sim"]["air"] == false, "normalize booleans")
	check(n["sim"]["lightModel"] == "nanoClip" and n["sim"]["filterType"] == "hob" and n["sim"]["substrate"] == "natural", "sanitize enums to preset")
	check(approx(float(n["sim"]["lightDim"]), 100.0), "clamp light dim")
	check(n["sim"]["co2System"] == "none" and n["sim"]["co2On"] == false, "co2 none forces off")
	check(approx(float(n["plantHealth"]["rotala"]), 0.2) and approx(float(n["plantHealth"]["javamoss"]), 0.4), "plant health normalize")
	check(int(n["createdAt"]) == 123456 and int(n["layoutSeed"]) == 9, "timestamps and seed")
	check(TSModel.normalize_tank_record("nonsense").is_empty(), "invalid record rejected")

	# Clone
	var c := TSModel.clone_tank_record(r)
	check(c["id"] != r["id"] and c["name"] == "Test tank copy" and TSData.fish_count(c) == 4, "clone record")

	# Sim first step (matches main.js tickSim formulas)
	var rec := TSModel.create_tank_record("standard40")
	var dims := TSData.dims("standard40")
	var res := TSModel.tick_sim(rec, dims, false)
	check(approx(float(rec["sim"]["o2"]), 7.6), "tick false does not change water")
	check(approx(float(TSModel.lighting_metrics("fullSpectrum", dims, 80.0)["intensity"]), 0.896), "lighting intensity fullSpectrum@80%")
	check(approx(float(res["plants"]["factors"]["montecarlo"]["light"]), 0.896 / 0.90, 0.0001), "plant light factor Monte Carlo")
	var s: Dictionary = rec["sim"]
	TSModel.tick_sim(rec, dims, true)
	check(approx(float(s["co2"]), 2.9862912, 0.002), "co2 target ~3 when injection off, minus plant uptake")
	check(approx(float(s["ph"]), 7.0), "ph target 7 with light on")
	# O2 now includes lamp-intensity photosynthesis + filter-flow gas exchange.
	check(approx(float(s["o2"]), 7.683652, 0.002), "o2 update includes plant photosynthesis + light + flow")
	check(approx(float(s["no3"]), 4.981304, 0.002), "no3 nitrification minus plant uptake + substrate leach")
	check(approx(float(s["rootTabs"]), 0.2994), "root tabs decay")
	check(approx(float(s["no2"]), 0.0), "no2 stays zero initially")

	# Low O2 / stress labels + feed / dosing
	s["o2"] = 5.0
	var st := TSModel.tick_sim(rec, dims, false)
	check(str(st["fishStatus"]).begins_with("gasping"), "low O2 fish status")
	s["o2"] = 7.5
	s["nh3"] = 0.2
	st = TSModel.tick_sim(rec, dims, false)
	check(str(st["fishStatus"]).begins_with("stressed"), "ammonia stress status")
	s["nh3"] = 0.0
	var ws := TSModel.feed(rec)
	check(approx(ws, 1.0), "feed dose scale default 36 L = 1")
	check(approx(float(s["nh3"]), 0.03, 0.002) and approx(float(s["no3"]), 5.281304, 0.002) and approx(float(s["foodClock"]), 1.0), "feed modifies water")
	TSModel.dose_liquid_fertilizer(rec)
	check(approx(float(s["fert"]), 0.45) and approx(float(s["no3"]), 6.281304, 0.002), "liquid fertilizer")
	TSModel.add_root_tabs(rec)
	check(approx(float(s["rootTabs"]), 0.2994 + 0.5) and approx(float(s["no3"]), 6.681304, 0.002), "root tabs")

	# CO2 injection: target 28, pH drop, aerator/off interactions
	var rec2 := TSModel.create_tank_record("standard40")
	rec2["sim"]["co2On"] = true
	rec2["sim"]["air"] = true
	for i in range(200):
		TSModel.tick_sim(rec2, dims, true)
	check(float(rec2["sim"]["co2"]) > 26.0, "CO2 builds toward pressurized target")
	check(float(rec2["sim"]["ph"]) < 6.6, "CO2 lowers pH")
	check(float(rec2["sim"]["o2"]) > 7.0, "aerator maintains O2 with CO2 on")
	rec2["sim"]["air"] = false
	for i in range(200):
		TSModel.tick_sim(rec2, dims, true)
	check(float(rec2["sim"]["o2"]) < 6.0, "air off + CO2 drops O2")

	# Plant care report
	rec2["plantHealth"]["montecarlo"] = 0.3
	var plants := TSModel.update_plants(rec2, dims, false)
	check(plants["factors"].has("montecarlo"), "plant factors computed")
	var rep := TSModel.care_report(rec2, plants["factors"])
	check(not rep["items"].is_empty(), "care report lists unhappy species")

	# Backup / restore roundtrip and validation
	var lib := TSModel.default_library()
	var first: Dictionary = lib["tanks"][0]
	first["name"] = "My renamed tank"
	var extra := TSModel.create_tank_record("nano", {"name": "Nano test"})
	lib["tanks"].append(extra)
	lib["activeTankId"] = extra["id"]
	var backup := TSModel.make_backup(lib)
	check(backup["format"] == "fishtanksim-backup" and int(backup["backupVersion"]) == 1, "backup envelope")
	var backup_text := JSON.stringify(backup, "  ")
	var parsed := TSModel.parse_backup_text(backup_text)
	check(parsed["ok"] == true, "backup parses")
	if parsed["ok"]:
		check(parsed["library"]["tanks"].size() == 2, "backup restores 2 tanks")
		check(parsed["library"]["tanks"][0]["name"] == "My renamed tank", "backup preserves names")
		check(parsed["library"]["activeTankId"] == extra["id"], "backup preserves active tank")
	check(TSModel.parse_backup_text("").get("error", "") == "No backup text provided.", "empty backup rejected")
	check(TSModel.parse_backup_text("not json").get("error", "") == "That is not valid JSON.", "bad json rejected")
	check(TSModel.parse_backup_text("{\"format\":\"x\"}").get("error", "") == "This is not a FishTankSim backup file.", "wrong format rejected")
	check(TSModel.parse_backup_text("{\"format\":\"fishtanksim-backup\",\"backupVersion\":99}").get("error", "") == "This backup was made with a newer FishTankSim version.", "newer backup rejected")
	check(TSModel.parse_backup_text("{\"format\":\"fishtanksim-backup\",\"backupVersion\":1,\"library\":{\"tanks\":[]}}").get("error", "") == "The backup contains no valid tanks.", "empty backup library rejected")
	var duplicate_backup := JSON.stringify({
		"format": "fishtanksim-backup", "backupVersion": 1,
		"library": {"activeTankId": "dup", "tanks": [
			{"id": "dup", "name": "A", "presetId": "nano"},
			{"id": "dup", "name": "B", "presetId": "mini"},
			{"id": "bad", "name": "Bad", "presetId": "unknown"}
		]}
	})
	var dup_res := TSModel.parse_backup_text(duplicate_backup)
	check(dup_res["ok"] and dup_res["library"]["tanks"].size() == 2, "backup skips invalid tanks")
	if dup_res["ok"]:
		check(dup_res["library"]["tanks"][0]["id"] != dup_res["library"]["tanks"][1]["id"], "backup duplicate ids made unique")
		check(int(dup_res["skippedTankCount"]) == 1, "backup skipped count")
	# Library persistence roundtrip to a temporary user:// file
	var test_path := "user://test_library.json"
	check(TSModel.save_library(lib, test_path), "save library")
	var loaded := TSModel.load_library(test_path)
	check(loaded["tanks"].size() == 2 and loaded["activeTankId"] == extra["id"], "load library roundtrip")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(test_path))

	print("CORE TESTS: %s" % ("PASS" if failures == 0 else "FAIL (%d)" % failures))
	quit(1 if failures > 0 else 0)
