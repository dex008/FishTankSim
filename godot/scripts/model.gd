class_name TSModel
extends RefCounted

# Tank record schema, library persistence, backup/restore and the once-per-second
# simulation, ported from src/tanks.js + src/main.js (TankSim v0.2.3).

const LIBRARY_PATH := "user://tanksim_library.json"

static func now_ms() -> int:
	return int(Time.get_unix_time_from_system() * 1000.0)

static func _try_num(value: Variant) -> Variant:
	if typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
		var f := float(value)
		if is_finite(f):
			return f
	elif typeof(value) == TYPE_STRING:
		var s: String = String(value).strip_edges()
		if s.is_valid_float():
			return s.to_float()
	return null

static func _num_or(value: Variant, fallback: float) -> float:
	var v: Variant = _try_num(value)
	if v == null:
		return fallback
	return float(v)

static func default_plant_health() -> Dictionary:
	var h := {}
	for kind in TSData.PLANT_ORDER:
		h[kind] = 0.85
	return h

static func default_sim(preset_id: String, opts: Dictionary = {}) -> Dictionary:
	var p: Dictionary = TSData.TANK_PRESETS.get(preset_id, TSData.TANK_PRESETS[TSData.DEFAULT_PRESET])
	var light_model: String = str(opts.get("lightModel", p["lightModel"]))
	if not TSData.LIGHTS.has(light_model):
		light_model = p["lightModel"]
	var dim := _num_or(opts.get("lightDim", null), float(p["lightDim"]))
	if not opts.has("lightDim"):
		dim = float(p["lightDim"])
	dim = clampf(dim, 0.0, 100.0)
	var substrate: String = str(opts.get("substrate", p["substrate"]))
	if not TSData.SUBSTRATES.has(substrate):
		substrate = p["substrate"]
	var filter_type: String = str(opts.get("filterType", p["filterType"]))
	if not TSData.FILTERS.has(filter_type):
		filter_type = p["filterType"]
	var co2_system: String = str(opts.get("co2System", p["co2System"]))
	if not TSData.CO2_SYSTEMS.has(co2_system):
		co2_system = p["co2System"]
	return {
		"temp": 25.2, "ph": 7.0, "o2": 7.6, "co2": 3.0, "nh3": 0.0,
		"no2": 0.0, "no3": 5.0,
		"light": true, "lightModel": light_model, "lightDim": dim,
		"filter": true, "filterType": filter_type, "air": true,
		"co2On": false, "co2System": co2_system,
		"fert": 0.0, "rootTabs": 0.3, "foodClock": 0.0,
		"substrate": substrate
	}

static func new_tank_id() -> String:
	var ms := now_ms()
	return "t%d%s" % [ms, _base36(randi() % 46656)]

static func _base36(value: int) -> String:
	var digits := "0123456789abcdefghijklmnopqrstuvwxyz"
	var n := value
	if n <= 0:
		return "0"
	var out := ""
	while n > 0:
		out = digits[n % 36] + out
		n = n / 36
	return out

static func create_tank_record(preset_id: String, opts: Dictionary = {}) -> Dictionary:
	var pid: String = preset_id if TSData.TANK_PRESETS.has(preset_id) else TSData.DEFAULT_PRESET
	var preset: Dictionary = TSData.TANK_PRESETS[pid]
	var now := now_ms()
	var raw_name: String = str(opts.get("name", "")).strip_edges()
	if raw_name.is_empty():
		raw_name = preset["label"]
	var record := {
		"id": new_tank_id(),
		"name": raw_name,
		"presetId": pid,
		"aquascape": str(preset.get("aquascape", "classic")),
		"createdAt": now,
		"updatedAt": now,
		"layoutSeed": 7,
		"fish": preset["fish"].duplicate(true),
		"sim": default_sim(pid, opts),
		"plantHealth": default_plant_health()
	}
	if record["sim"]["co2System"] == "none":
		record["sim"]["co2On"] = false
	return record

static func normalize_tank_record(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return {}
	var r: Dictionary = raw
	var raw_pid: String = str(r.get("presetId", ""))
	var pid: String = raw_pid if TSData.TANK_PRESETS.has(raw_pid) else TSData.DEFAULT_PRESET
	var preset: Dictionary = TSData.TANK_PRESETS[pid]
	var base := create_tank_record(pid)
	base["id"] = new_tank_id()
	var now := now_ms()
	base["createdAt"] = now
	base["updatedAt"] = now
	var rec := {
		"id": base["id"],
		"name": preset["label"],
		"presetId": pid,
		"aquascape": str(base.get("aquascape", "classic")),
		"createdAt": base["createdAt"],
		"updatedAt": base["updatedAt"],
		"layoutSeed": 7,
		"fish": base["fish"].duplicate(true),
		"sim": base["sim"].duplicate(true),
		"plantHealth": base["plantHealth"].duplicate(true)
	}
	var raw_id = r.get("id", null)
	if raw_id is String and not String(raw_id).is_empty():
		rec["id"] = String(raw_id)
	var raw_name = r.get("name", null)
	if raw_name is String and not String(raw_name).strip_edges().is_empty():
		rec["name"] = String(raw_name).strip_edges().substr(0, 48)
	else:
		rec["name"] = preset["label"]
	var created := _num_or(r.get("createdAt", null), 0.0)
	if created != 0.0:
		rec["createdAt"] = int(created)
	var updated := _num_or(r.get("updatedAt", null), 0.0)
	if updated != 0.0:
		rec["updatedAt"] = int(updated)
	var seed_val := _num_or(r.get("layoutSeed", null), 0.0)
	if seed_val != 0.0:
		rec["layoutSeed"] = int(seed_val)
	var raw_aquascape := str(r.get("aquascape", ""))
	if TSData.AQUASCAPE_ORDER.has(raw_aquascape):
		rec["aquascape"] = raw_aquascape

	# Fish: raw keys overwrite, missing/invalid kinds become 0 (same as JS).
	var raw_fish = r.get("fish", null)
	if raw_fish is Dictionary:
		for kind in TSData.FISH_ORDER:
			var n := _num_or((raw_fish as Dictionary).get(kind, null), 0.0)
			rec["fish"][kind] = clampi(int(round(n)), 0, 40)

	# Sim: merge base + raw, then validate numerics/booleans.
	var base_sim: Dictionary = base["sim"]
	var sim: Dictionary = base_sim.duplicate(true)
	var raw_sim = r.get("sim", null)
	if raw_sim is Dictionary:
		for key in (raw_sim as Dictionary).keys():
			sim[key] = raw_sim[key]
	for key in ["temp", "ph", "o2", "co2", "nh3", "no2", "no3", "fert", "rootTabs", "foodClock", "lightDim"]:
		sim[key] = _num_or(sim.get(key, null), float(base_sim[key]))
	sim["lightDim"] = clampf(float(sim["lightDim"]), 0.0, 100.0)
	for key in ["light", "filter", "air", "co2On"]:
		sim[key] = bool(sim.get(key, base_sim[key]))
	rec["sim"] = sim

	# Plant health: valid numbers overwrite base, invalid/missing stay at 85%.
	var raw_ph = r.get("plantHealth", null)
	if raw_ph is Dictionary:
		for kind in TSData.PLANT_ORDER:
			if (raw_ph as Dictionary).has(kind):
				var v: Variant = _try_num((raw_ph as Dictionary)[kind])
				if v != null:
					rec["plantHealth"][kind] = clampf(float(v), 0.0, 1.0)
	return sanitize_record(rec)

static func sanitize_record(record: Dictionary) -> Dictionary:
	var pid: String = str(record.get("presetId", TSData.DEFAULT_PRESET))
	if not TSData.TANK_PRESETS.has(pid):
		pid = TSData.DEFAULT_PRESET
	record["presetId"] = pid
	var p: Dictionary = TSData.TANK_PRESETS[pid]
	if not TSData.AQUASCAPE_ORDER.has(str(record.get("aquascape", ""))):
		record["aquascape"] = str(p.get("aquascape", "classic"))
	var s: Dictionary = record["sim"]
	if not TSData.SUBSTRATES.has(str(s.get("substrate", ""))):
		s["substrate"] = p["substrate"]
	if not TSData.FILTERS.has(str(s.get("filterType", ""))):
		s["filterType"] = p["filterType"]
	if not TSData.CO2_SYSTEMS.has(str(s.get("co2System", ""))):
		s["co2System"] = p["co2System"]
	if not TSData.LIGHTS.has(str(s.get("lightModel", ""))):
		s["lightModel"] = p["lightModel"]
	s["lightDim"] = clampf(_num_or(s.get("lightDim", 0.0), 0.0), 0.0, 100.0)
	if s["co2System"] == "none":
		s["co2On"] = false
	for key in ["light", "filter", "air", "co2On"]:
		s[key] = bool(s.get(key, false))
	return record

static func clone_tank_record(record: Dictionary) -> Dictionary:
	var copy: Dictionary = record.duplicate(true)
	copy["id"] = new_tank_id()
	copy["name"] = (str(record.get("name", "")) + " copy").substr(0, 48)
	var now := now_ms()
	copy["createdAt"] = now
	copy["updatedAt"] = now
	return normalize_tank_record(copy)

static func default_library() -> Dictionary:
	var first := create_tank_record(TSData.DEFAULT_PRESET, {"name": "My 40 L planted tank"})
	return {"version": TSData.LIBRARY_VERSION, "activeTankId": first["id"], "tanks": [first]}

static func normalize_library(raw: Variant) -> Dictionary:
	if not (raw is Dictionary):
		return default_library()
	var r: Dictionary = raw
	var raw_tanks = r.get("tanks", null)
	if not (raw_tanks is Array):
		return default_library()
	var tanks: Array = []
	for item in raw_tanks:
		var rec := normalize_tank_record(item)
		if not rec.is_empty():
			tanks.append(rec)
	if tanks.is_empty():
		return default_library()
	var active_id: String = str(r.get("activeTankId", ""))
	var found := false
	for t in tanks:
		if t["id"] == active_id:
			found = true
			break
	if not found:
		active_id = tanks[0]["id"]
	return {"version": TSData.LIBRARY_VERSION, "activeTankId": active_id, "tanks": tanks}

static func load_library(path: String = LIBRARY_PATH) -> Dictionary:
	if FileAccess.file_exists(path):
		var text := FileAccess.get_file_as_string(path)
		if not text.strip_edges().is_empty():
			var json := JSON.new()
			if json.parse(text) == OK:
				return normalize_library(json.data)
			push_warning("[tanksim] could not read tank library, starting fresh")
	return default_library()

static func save_library(lib: Dictionary, path: String = LIBRARY_PATH) -> bool:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_warning("[tanksim] could not save tank library: %s" % error_string(FileAccess.get_open_error()))
		return false
	f.store_string(JSON.stringify(lib))
	f.close()
	return true

static func backup_filename() -> String:
	var d := Time.get_datetime_dict_from_system()
	return "fishtanksim-backup-%04d%02d%02d-%02d%02d.json" % [
		int(d["year"]), int(d["month"]), int(d["day"]), int(d["hour"]), int(d["minute"])
	]

static func make_backup(lib: Dictionary, app_version: String = TSData.APP_VERSION) -> Dictionary:
	var iso := Time.get_datetime_string_from_system(true, false) + ".000Z"
	return {
		"format": TSData.BACKUP_FORMAT,
		"backupVersion": TSData.BACKUP_VERSION,
		"appVersion": app_version,
		"exportedAt": iso,
		"library": normalize_library(lib)
	}

static func parse_backup_text(text: String) -> Dictionary:
	if text.strip_edges().is_empty():
		return {"ok": false, "error": "No backup text provided."}
	var json := JSON.new()
	if json.parse(text) != OK:
		return {"ok": false, "error": "That is not valid JSON."}
	var data = json.data
	if not (data is Dictionary) or data.get("format", "") != TSData.BACKUP_FORMAT:
		return {"ok": false, "error": "This is not a FishTankSim backup file."}
	var bv := int(_num_or(data.get("backupVersion", null), 0.0))
	if bv < 1:
		return {"ok": false, "error": "Backup version is missing or unsupported."}
	if bv > TSData.BACKUP_VERSION:
		return {"ok": false, "error": "This backup was made with a newer FishTankSim version."}
	var raw_lib = data.get("library", null)
	if not (raw_lib is Dictionary) or not (raw_lib.get("tanks", null) is Array):
		return {"ok": false, "error": "The backup does not contain a tank library."}
	var raw_tanks: Array = raw_lib["tanks"]
	var valid: Array = []
	for t in raw_tanks:
		if t is Dictionary and TSData.TANK_PRESETS.has(str(t.get("presetId", ""))):
			valid.append(t)
	if valid.is_empty():
		return {"ok": false, "error": "The backup contains no valid tanks."}
	var raw_merged: Dictionary = raw_lib.duplicate(true)
	raw_merged["tanks"] = valid
	var library := normalize_library(raw_merged)
	# Duplicate ids would share cached scenes; make them unique.
	var seen := {}
	for t in library["tanks"]:
		var tid: String = t["id"]
		if seen.has(tid):
			t["id"] = new_tank_id()
		seen[t["id"]] = true
	var active_ok := false
	for t in library["tanks"]:
		if t["id"] == library["activeTankId"]:
			active_ok = true
			break
	if not active_ok:
		library["activeTankId"] = library["tanks"][0]["id"]
	return {
		"ok": true,
		"library": library,
		"exportedAt": data.get("exportedAt", null),
		"appVersion": data.get("appVersion", null),
		"backupVersion": bv,
		"originalTankCount": raw_tanks.size(),
		"skippedTankCount": raw_tanks.size() - valid.size()
	}

# ------------------------------------------------------------------ simulation

static func lighting_metrics(model_id: String, tank_dims: Vector3, dim_value: float) -> Dictionary:
	var light: Dictionary = TSData.LIGHTS.get(model_id, TSData.LIGHTS["fullSpectrum"])
	var width: float = tank_dims.x
	var depth_cm: float = tank_dims.y * 10.0
	var coverage: float = clampf(float(light["coverage"]) / width, 0.5, 1.0)
	var depth_factor: float = clampf(30.0 / depth_cm, 0.7, 1.4)
	var d: float = clampf(dim_value, 0.0, 100.0) / 100.0
	var intensity: float = float(light["factor"]) * coverage * depth_factor * d
	return {"light": light, "coverage": coverage, "depthFactor": depth_factor, "dim": d, "intensity": intensity}

static func update_plants(record: Dictionary, tank_dims: Vector3, step: bool = true) -> Dictionary:
	var sim: Dictionary = record["sim"]
	var health: Dictionary = record["plantHealth"]
	var metrics := lighting_metrics(str(sim["lightModel"]), tank_dims, float(sim["lightDim"]))
	var light_avail: float = minf(1.25, float(metrics["intensity"])) if sim["light"] else 0.2
	var co2_avail: float = clampf(0.35 + 0.65 * ((float(sim["co2"]) - 3.0) / 25.0), 0.0, 1.0)
	var no3_score: float = clampf((float(sim["no3"]) - 1.0) / 18.0, 0.0, 1.0)
	var water_nut: float = minf(1.0, maxf(0.0, 0.20 + 0.45 * float(sim["fert"]) + 0.25 * no3_score))
	var root_base: float = 0.14
	match str(sim["substrate"]):
		"white": root_base = 0.10
		"black": root_base = 0.12
		"soil": root_base = 0.42
		"gravel": root_base = 0.18
		"natural": root_base = 0.14
		_: root_base = 0.12
	var root_nut: float = minf(1.0, maxf(0.0, root_base + 0.55 * float(sim["rootTabs"]) + 0.20 * no3_score))
	var factors := {}
	var total := 0.0
	var worst := 1.0
	var weak: Array = []
	for kind in TSData.PLANT_ORDER:
		var care: Dictionary = TSData.PLANT_CARE[kind]
		var nut_avail: float = root_nut if care["feed"] == "root" else water_nut
		var fl: float = minf(1.0, light_avail / float(care["light"]))
		var fc: float = minf(1.0, co2_avail / float(care["co2"]))
		var fn: float = minf(1.0, nut_avail / float(care["nutrients"]))
		var target: float = 0.4 * fl + 0.3 * fc + 0.3 * fn
		if step:
			var next_val: float = float(health[kind]) + (target - float(health[kind])) * 0.04
			health[kind] = clampf(next_val, 0.0, 1.0)
		factors[kind] = {"light": fl, "co2": fc, "nutrients": fn, "feed": care["feed"]}
		var hv: float = float(health[kind])
		if hv < worst:
			worst = hv
		if hv < 0.75:
			weak.append(kind)
		total += hv
	var avg: float = total / float(TSData.PLANT_ORDER.size())
	var label := "growing"
	var color := Color(0.851, 0.957, 1.0)
	if worst < 0.45:
		label = "melting (%d)" % weak.size()
		color = Color(1.0, 0.482, 0.482)
	elif not weak.is_empty():
		label = "needs care (%d)" % weak.size()
		color = Color(1.0, 0.816, 0.478)
	elif avg > 0.88 and worst > 0.82:
		label = "thriving"
		color = Color(0.714, 1.0, 0.62)
	elif avg > 0.65:
		label = "growing"
		color = Color(0.851, 0.957, 1.0)
	else:
		label = "stressed"
		color = Color(1.0, 0.698, 0.478)
	return {"avg": avg, "worst": worst, "weak": weak, "label": label, "color": color, "factors": factors}

static func tick_sim(record: Dictionary, tank_dims: Vector3, step: bool = true) -> Dictionary:
	var sim: Dictionary = record["sim"]
	if step:
		var filter_spec: Dictionary = TSData.FILTERS.get(str(sim["filterType"]), TSData.FILTERS["hob"])
		var bio: float = float(filter_spec["bio"])
		# Fish always excrete a little ammonia, even between feedings. This
		# steady bioload is what makes biofilter capacity visible: a canister
		# holds NH3 lower than a fish toilet, and a switched-off filter climbs.
		# 13 fish in 36 L produce ~0.0065 ppm NH3 per 1 s simulation tick.
		var fish_n: int = TSData.fish_count(record)
		var water_l: float = float(maxi(1, water_liters(record)))
		sim["nh3"] = float(sim["nh3"]) + 0.0005 * float(fish_n) * (36.0 / water_l)
		# Filter flow drives surface gas exchange too; bio media drives NH3/NO2.
		var flow_factor: float = clampf(float(filter_spec.get("flow", 300.0)) / 300.0, 0.70, 2.0)
		if not sim["filter"]:
			flow_factor = 0.55
		if sim["filter"]:
			sim["nh3"] = float(sim["nh3"]) * (1.0 - 0.20 * bio)
			sim["no2"] = float(sim["no2"]) * (1.0 - 0.16 * bio)
			sim["no3"] = float(sim["no3"]) + 0.03 + 0.03 * bio
		else:
			sim["nh3"] = float(sim["nh3"]) + 0.02
		if float(sim["nh3"]) > 0.05:
			sim["no2"] = float(sim["no2"]) + float(sim["nh3"]) * 0.06
			sim["nh3"] = float(sim["nh3"]) * 0.97
		if float(sim["no2"]) > 0.05:
			sim["no3"] = float(sim["no3"]) + float(sim["no2"]) * 0.08
			sim["no2"] = float(sim["no2"]) * 0.97
		var system: Dictionary = TSData.CO2_SYSTEMS.get(str(sim["co2System"]), TSData.CO2_SYSTEMS["none"])
		var target_co2: float = float(system["target"]) if (sim["co2On"] and float(system["target"]) > 0.0) else 3.0
		sim["co2"] = float(sim["co2"]) + (target_co2 - float(sim["co2"])) * 0.025
		var light_metrics := lighting_metrics(str(sim["lightModel"]), tank_dims, float(sim["lightDim"]))
		var light_intensity: float = clampf(float(light_metrics["intensity"]), 0.0, 1.25)
		var light_factor: float = light_intensity if sim["light"] else 0.0
		# pH follows actual dissolved CO2, not the on/off switch: it only drops
		# as CO2 dissolves. Lamp intensity drives photosynthesis/O2 as well.
		var ph_target: float = 7.0 - 0.024 * (float(sim["co2"]) - 3.0) - (0.0 if sim["light"] else 0.08)
		sim["ph"] = float(sim["ph"]) + (ph_target - float(sim["ph"])) * 0.04
		var o2_target: float = 5.55 + (2.20 if sim["air"] else 0.0) + 0.38 * (flow_factor - 1.0) - (0.35 if sim["co2On"] else 0.0)
		sim["o2"] = float(sim["o2"]) + (o2_target - float(sim["o2"])) * 0.15 + (0.045 * light_factor if sim["light"] else -0.05)
		sim["o2"] = clampf(float(sim["o2"]), 4.5, 8.6)
		sim["temp"] = float(sim["temp"]) + (25.2 - float(sim["temp"])) * 0.05
		sim["no3"] = maxf(0.0, float(sim["no3"]) - (0.06 if sim["light"] else 0.01))
		sim["fert"] = maxf(0.0, float(sim["fert"]) - 0.0025)
		sim["rootTabs"] = maxf(0.0, float(sim["rootTabs"]) - 0.0006)
		sim["foodClock"] = maxf(0.0, float(sim["foodClock"]) - 0.2)
	var plants := update_plants(record, tank_dims, step)
	var status_text := "schooling"
	var status_color := Color(0.851, 0.957, 1.0)
	if float(sim["o2"]) < 6.0:
		status_text = "gasping at surface! (turn aerator ON)"
		status_color = Color(1.0, 0.608, 0.420)
	elif float(sim["nh3"]) > 0.15:
		status_text = "stressed — darting"
		status_color = Color(1.0, 0.482, 0.482)
	elif float(sim["foodClock"]) > 0.0:
		status_text = "feeding frenzy"
		status_color = Color(0.714, 1.0, 0.62)
	return {"plants": plants, "fishStatus": status_text, "fishColor": status_color}

static func water_liters(record: Dictionary) -> int:
	return int(TSData.tank_volumes(str(record["presetId"]))["water"])

static func feed(record: Dictionary) -> float:
	var sim: Dictionary = record["sim"]
	var ws: float = clampf(36.0 / float(maxi(1, water_liters(record))), 0.45, 2.2)
	sim["nh3"] = float(sim["nh3"]) + 0.03 * ws
	sim["no3"] = float(sim["no3"]) + 0.3 * ws
	sim["foodClock"] = 1.0
	return ws

static func dose_liquid_fertilizer(record: Dictionary) -> void:
	var sim: Dictionary = record["sim"]
	sim["fert"] = minf(1.0, float(sim["fert"]) + 0.45)
	sim["no3"] = float(sim["no3"]) + 1.0

static func add_root_tabs(record: Dictionary) -> void:
	var sim: Dictionary = record["sim"]
	sim["rootTabs"] = minf(1.0, float(sim["rootTabs"]) + 0.5)
	sim["no3"] = float(sim["no3"]) + 0.4

# ------------------------------------------------------------------ plant care

static func care_report(record: Dictionary, factors: Dictionary) -> Dictionary:
	var sim: Dictionary = record["sim"]
	var health: Dictionary = record["plantHealth"]
	var weak: Array = []
	for kind in TSData.PLANT_ORDER:
		if float(health[kind]) < 0.75:
			weak.append(kind)
	weak.sort_custom(func(a, b): return float(health[a]) < float(health[b]))
	var items: Array = []
	for kind in weak:
		var care: Dictionary = TSData.PLANT_CARE[kind]
		var f: Dictionary = factors.get(kind, {})
		var reasons: Array = []
		var fixes: Array = []
		if not f.is_empty():
			if float(f.get("light", 1.0)) < 0.85:
				reasons.append("low light")
				if not sim["light"]:
					fixes.append("turn Light ON")
				elif float(sim["lightDim"]) < 100.0:
					fixes.append("raise the light dimmer")
				else:
					fixes.append("upgrade the light or choose a stronger model")
			if float(f.get("co2", 1.0)) < 0.85:
				reasons.append("low CO₂")
				if sim["co2System"] == "none":
					fixes.append("install a CO₂ system in Tank setup")
				elif not sim["co2On"]:
					fixes.append("turn CO₂ ON")
				elif sim["co2System"] == "diy":
					fixes.append("upgrade DIY CO₂ to pressurised")
				else:
					fixes.append("wait for CO₂ to build up")
			if float(f.get("nutrients", 1.0)) < 0.85:
				if care["feed"] == "root":
					reasons.append("low root nutrients")
					fixes.append("push in root tabs")
				else:
					reasons.append("low water-column nutrients")
					fixes.append("dose liquid fertilizer")
		if reasons.is_empty():
			reasons.append("recovering")
		if fixes.is_empty():
			fixes.append("keep conditions steady")
		items.append({
			"kind": kind, "label": care["label"],
			"health": float(health[kind]), "reasons": reasons, "fixes": fixes
		})
	return {"weak": weak, "items": items}
