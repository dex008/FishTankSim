class_name TSModel
extends RefCounted

# Tank record schema, library persistence, backup/restore and the once-per-second
# simulation, ported from src/tanks.js + src/main.js (TankSim v0.2.3).

const LIBRARY_PATH := "user://tanksim_library.json"
const COLOR_RANK := {"silver": 0, "sakura": 1, "gold": 2, "sunkist": 3, "platinum": 4, "blue": 5}
const PATTERN_RANK := {"dalmatian": 0, "calico": 1, "solid": 2}
const TAIL_RANK := {"lyre": 0, "veil": 1, "round": 2}
const DORSAL_RANK := {"sail": 0, "short": 2}
const LOCUS_KEYS := ["color", "pattern", "tail", "dorsal", "body", "size"]
const DISEASES := {
	"ich": {"label": "Ich (white spot)", "penalty": 0.030, "treat_days": 2.0},
	"finrot": {"label": "Fin rot", "penalty": 0.045, "treat_days": 2.0},
	"dropsy": {"label": "Dropsy", "penalty": 0.065, "treat_days": 3.0}
}
const TREATMENT_COST := 15
const FISH_BASE_PRICES := [85, 90, 70, 160, 40, 60, 130, 150, 90, 40, 60, 30, 40]
const ACHIEVEMENTS := [
	{"id": "first_feed", "title": "First Meal", "desc": "Feed the fish once", "reward": 10},
	{"id": "first_water", "title": "Fresh Water", "desc": "Do your first water change", "reward": 10},
	{"id": "first_fry", "title": "New Life", "desc": "Welcome your first fry", "reward": 25},
	{"id": "aquascaper", "title": "Aquascaper", "desc": "Reach Care Level 3", "reward": 25},
	{"id": "breeder", "title": "Breeder", "desc": "Reach Care Level 4", "reward": 40},
	{"id": "collector", "title": "Collector", "desc": "Discover 8 strains", "reward": 25},
	{"id": "master_collector", "title": "Master Collector", "desc": "Discover all 13 strains", "reward": 60},
	{"id": "streak7", "title": "Seven-Day Keeper", "desc": "Reach a 7-day care streak", "reward": 35},
	{"id": "gentle", "title": "Gentle Keeper", "desc": "Keep 4+ fish alive above 80% health", "reward": 30},
	{"id": "generous", "title": "Generous", "desc": "Rehome a fish", "reward": 15},
	{"id": "healer", "title": "Fish Doctor", "desc": "Treat a sick fish", "reward": 20},
	{"id": "shutterbug", "title": "Shutterbug", "desc": "Save a photo in Photo Mode", "reward": 15},
	{"id": "rich", "title": "Coin Collector", "desc": "Hold 100 care coins", "reward": 25},
	{"id": "veteran", "title": "Veteran Keeper", "desc": "Run a tank for 30 simulated days", "reward": 40}
]
const GUIDE_STEPS := [
	{"id": "feed", "title": "Beri makan pertama", "desc": "Tekan Feed di dock bawah. Ikan yang makan akan lebih berwarna dan bertumbuh.", "cta": "Feed sekarang", "action": "feed", "reward": 20},
	{"id": "water", "title": "Segarkan air", "desc": "Tekan Water untuk mengganti 25% air dan menurunkan limbah.", "cta": "Ganti air", "action": "water", "reward": 20},
	{"id": "fishcard", "title": "Kenali ikanmu", "desc": "Buka Fish Card untuk melihat health, sifat, dan genome ikan. Di tank, kamu juga bisa tap ikan langsung.", "cta": "Lihat ikan pertama", "action": "fishcard", "reward": 15},
	{"id": "daily", "title": "Ambil hadiah Daily", "desc": "Buka Daily, selesaikan misi harian, lalu tekan Claim untuk mendapatkan koin.", "cta": "Buka Daily", "action": "daily", "reward": 25},
	{"id": "orders", "title": "Kirim ikan ke pelanggan", "desc": "Lihat Goal Card di atas. Tekan Choose fish to deliver, lalu pilih ikan yang cocok.", "cta": "Buka Orders", "action": "orders", "reward": 25},
	{"id": "fishshop", "title": "Beli ikan pertama", "desc": "Koin dari order dan Daily bisa dipakai di Fish Shop. Pilih tipe, sex, umur, lalu beli.", "cta": "Buka Fish Shop", "action": "fishshop", "reward": 35},
	{"id": "decor", "title": "Dapatkan ornamen", "desc": "Order yang selesai memberi gift ornamen, atau kamu bisa membeli ornamen di Decor.", "cta": "Buka Decor", "action": "decor", "reward": 25},
	{"id": "editor", "title": "Pasang ornamenmu", "desc": "Buka Editor, pilih ornamen ★ di palet, lalu tap tank untuk menempatkannya.", "cta": "Buka Editor", "action": "editor", "reward": 30},
	{"id": "breed", "title": "Pilih pasangan breeding", "desc": "Buka Breed, pilih Male dan Female sehat, lalu tekan Pair these fish. Fry lahir setelah ~3 hari.", "cta": "Buka Breed", "action": "breed", "reward": 35},
	{"id": "photo", "title": "Abadikan akuariummu", "desc": "Buka Photo, atur kamera, lalu Take photo untuk menyimpan PNG tanpa HUD.", "cta": "Buka Photo Mode", "action": "photo", "reward": 20},
	{"id": "journal", "title": "Lihat perjalananmu", "desc": "Buka Journal untuk membaca catatan tank dan melihat 14 achievement yang bisa dikejar.", "cta": "Buka Journal", "action": "journal", "reward": 15}
]
const ORDER_CUSTOMERS := ["Café Nautilus", "Dr. Anjani's Clinic", "Toko Hijau", "Sekolah Ceria", "Akira's Aquascape"]
const REP_THRESHOLDS := [0, 40, 100, 180, 300]
const REP_TITLES := ["New Keeper", "Local Supplier", "Trusted Breeder", "Aquascape Star", "Master Hatchery"]
const ORDER_ALL_TARGETS := [3, 6, 7, 8, 9, 10, 5, 11, 12, 0, 1, 2, 4]
const TEMPLATE_TRAITS := [
	{"color": "platinum", "pattern": "solid", "tail": "round", "dorsal": "short", "body": "balloon"},
	{"color": "blue", "pattern": "solid", "tail": "round", "dorsal": "short", "body": "balloon"},
	{"color": "sunkist", "pattern": "solid", "tail": "round", "dorsal": "short", "body": "balloon"},
	{"color": "platinum", "pattern": "dalmatian", "tail": "veil", "dorsal": "sail", "body": "balloon"},
	{"color": "gold", "pattern": "solid", "tail": "round", "dorsal": "short", "body": "normal"},
	{"color": "sakura", "pattern": "solid", "tail": "round", "dorsal": "short", "body": "balloon"},
	{"color": "calico", "pattern": "calico", "tail": "round", "dorsal": "short", "body": "balloon"},
	{"color": "silver", "pattern": "solid", "tail": "lyre", "dorsal": "sail", "body": "normal"},
	{"color": "silver", "pattern": "dalmatian", "tail": "round", "dorsal": "short", "body": "balloon"},
	{"color": "gold", "pattern": "solid", "tail": "round", "dorsal": "short", "body": "normal"},
	{"color": "sakura", "pattern": "solid", "tail": "round", "dorsal": "short", "body": "balloon"},
	{"color": "silver", "pattern": "solid", "tail": "round", "dorsal": "short", "body": "normal"},
	{"color": "gold", "pattern": "solid", "tail": "round", "dorsal": "short", "body": "normal"}
]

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
		"substrate": substrate,
		"missions": {"feed": false, "water": false, "add": false, "plants": false, "fry": false, "bonus": false}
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

static func _loci_from_template_pair(expressed_ti: int, hidden_ti: int = -1) -> Dictionary:
	var t: Dictionary = TEMPLATE_TRAITS[clampi(expressed_ti, 0, TEMPLATE_TRAITS.size() - 1)]
	var h: Dictionary = TEMPLATE_TRAITS[clampi(hidden_ti if hidden_ti >= 0 else expressed_ti, 0, TEMPLATE_TRAITS.size() - 1)]
	return {
		"color": [str(t["color"]), str(h["color"])],
		"pattern": [str(t["pattern"]), str(h["pattern"])],
		"tail": [str(t["tail"]), str(h["tail"])],
		"dorsal": [str(t["dorsal"]), str(h["dorsal"])],
		"body": [str(t["body"]), str(h["body"])],
		"size": [0.5, 0.5]
	}

static func _normalize_loci(raw: Variant, template: int) -> Dictionary:
	var base := _loci_from_template_pair(template)
	if not (raw is Dictionary):
		return base
	for key in ["color", "pattern", "tail", "dorsal", "body"]:
		var arr = (raw as Dictionary).get(key, null)
		if not (arr is Array) or (arr as Array).size() != 2:
			continue
		var a: String = str(arr[0]); var b: String = str(arr[1])
		var valid := false
		if key == "color": valid = COLOR_RANK.has(a) and COLOR_RANK.has(b)
		elif key == "pattern": valid = PATTERN_RANK.has(a) and PATTERN_RANK.has(b)
		elif key == "tail": valid = TAIL_RANK.has(a) and TAIL_RANK.has(b)
		elif key == "dorsal": valid = DORSAL_RANK.has(a) and DORSAL_RANK.has(b)
		elif key == "body": valid = a in ["balloon", "normal"] and b in ["balloon", "normal"]
		if valid:
			base[key] = [a, b]
	var sz = (raw as Dictionary).get("size", null)
	if sz is Array and (sz as Array).size() == 2:
		base["size"] = [clampf(_num_or(sz[0], 0.5), 0.0, 1.0), clampf(_num_or(sz[1], 0.5), 0.0, 1.0)]
	return base

static func individual_loci(ind: Dictionary) -> Dictionary:
	var gd = ind.get("genome", null)
	if gd is Dictionary and (gd as Dictionary).get("loci", null) is Dictionary:
		return _normalize_loci((gd as Dictionary)["loci"], int(ind.get("template", 0)))
	# Upgrade v1 genome {alleles:[expressed,hidden]} to multi-locus pairs.
	if gd is Dictionary and (gd as Dictionary).get("alleles", null) is Array and ((gd as Dictionary)["alleles"] as Array).size() == 2:
		var al: Array = (gd as Dictionary)["alleles"]
		return _loci_from_template_pair(int(al[0]), int(al[1]))
	return _loci_from_template_pair(int(ind.get("template", 0)))

static func _locus_winner(pair: Array, ranks: Dictionary) -> String:
	var a: String = str(pair[0]) if pair.size() > 0 else "silver"
	var b: String = str(pair[1]) if pair.size() > 1 else a
	var ra: int = int(ranks.get(a, 0))
	var rb: int = int(ranks.get(b, 0))
	return a if ra >= rb else b

static func traits_from_loci(loci: Dictionary) -> Dictionary:
	var color: String = _locus_winner(loci.get("color", ["silver", "silver"]), COLOR_RANK)
	var pattern: String = _locus_winner(loci.get("pattern", ["solid", "solid"]), PATTERN_RANK)
	var tail: String = _locus_winner(loci.get("tail", ["round", "round"]), TAIL_RANK)
	var dorsal: String = _locus_winner(loci.get("dorsal", ["short", "short"]), DORSAL_RANK)
	var body: String = "balloon" if ("balloon" in (loci.get("body", ["normal", "normal"]) as Array)) else "normal"
	# Calico pattern presents as the calico composite colour phenotype.
	if pattern == "calico":
		color = "calico"
	return {"color": color, "pattern": pattern, "tail": tail, "dorsal": dorsal, "body": body}

static func resolve_template_from_loci(loci: Dictionary) -> int:
	var tr := traits_from_loci(loci)
	var best := 0
	var best_score := -1
	for i in range(TEMPLATE_TRAITS.size()):
		var t: Dictionary = TEMPLATE_TRAITS[i]
		var score := 0
		if str(t["color"]) == str(tr["color"]): score += 3
		if str(t["pattern"]) == str(tr["pattern"]): score += 3
		if str(t["tail"]) == str(tr["tail"]): score += 2
		if str(t["dorsal"]) == str(tr["dorsal"]): score += 2
		if str(t["body"]) == str(tr["body"]): score += 2
		if score > best_score:
			best_score = score
			best = i
	return best

static func _gametes(loci: Dictionary) -> Array:
	var gs: Array = [{}]
	for key in ["color", "pattern", "tail", "dorsal", "body"]:
		var arr: Array = loci.get(key, ["silver", "silver"])
		var nxt: Array = []
		for g in gs:
			for allele in arr:
				var c: Dictionary = (g as Dictionary).duplicate()
				c[key] = str(allele)
				nxt.append(c)
		gs = nxt
	return gs

static func cross_forecast(sire: Dictionary, dam: Dictionary) -> Dictionary:
	var sl := individual_loci(sire)
	var dl := individual_loci(dam)
	var sg := _gametes(sl)
	var dg := _gametes(dl)
	var counts := {}
	var total_states: int = maxi(1, sg.size() * dg.size())
	for a in sg:
		for b in dg:
			var child_loci := {}
			for key in ["color", "pattern", "tail", "dorsal", "body"]:
				child_loci[key] = [str((a as Dictionary).get(key, "")), str((b as Dictionary).get(key, ""))]
			var ti := resolve_template_from_loci(child_loci)
			counts[ti] = int(counts.get(ti, 0)) + 1
	var outcomes: Array = []
	for ti in counts.keys():
		var chance: float = float(counts[ti]) / float(total_states)
		outcomes.append({"template": int(ti), "chance": chance, "percent": chance * 100.0})
	outcomes.sort_custom(func(x, y): return float(x["chance"]) > float(y["chance"]))
	var sz_sum := 0.0
	for v in sl["size"]: sz_sum += float(v)
	for v in dl["size"]: sz_sum += float(v)
	var size_score: float = sz_sum / 4.0
	return {"outcomes": outcomes, "size_score": size_score, "size_label": ("large" if size_score >= 0.62 else ("small" if size_score <= 0.38 else "medium"))}

static func _make_starter_individuals(total: int) -> Array:
	var out: Array = []
	if total <= 0:
		return out
	var prefix := "i%s" % _base36(randi() % 46656)
	# Default stocking: two adult pairs (2 males + 2 females) of mollies.
	# Pair A: platinum female + blue-electric male; Pair B: gold male + sunkist female.
	var pairs := [
		{"template": 0, "sex": "F", "length": 0.64, "loci": {"color": ["platinum", "sakura"], "pattern": ["solid", "calico"], "tail": ["round", "veil"], "dorsal": ["short", "sail"], "body": ["balloon", "normal"], "size": [0.45, 0.55]}},
		{"template": 1, "sex": "M", "length": 0.60, "loci": {"color": ["blue", "gold"], "pattern": ["solid", "dalmatian"], "tail": ["round", "lyre"], "dorsal": ["short", "short"], "body": ["balloon", "normal"], "size": [0.50, 0.60]}},
		{"template": 4, "sex": "M", "length": 0.60, "loci": {"color": ["gold", "silver"], "pattern": ["solid", "dalmatian"], "tail": ["round", "veil"], "dorsal": ["short", "sail"], "body": ["normal", "normal"], "size": [0.50, 0.55]}},
		{"template": 2, "sex": "F", "length": 0.62, "loci": {"color": ["sunkist", "gold"], "pattern": ["solid", "calico"], "tail": ["round", "lyre"], "dorsal": ["short", "sail"], "body": ["balloon", "balloon"], "size": [0.45, 0.50]}}
	]
	for i in range(pairs.size()):
		var a: Dictionary = pairs[i]
		var st := "adult"
		out.append({
			"id": "%s_%d" % [prefix, i], "template": int(a["template"]),
			"name": "Molly %02d" % (i + 1), "sex": str(a["sex"]), "stage": st,
			"age_days": float(TSData.STAGE_AGE_DAYS[st]), "length": float(a["length"]),
			"adult_length": 0.62, "health": 1.0, "alive": true, "parents": [],
			"generation": 0, "gravid_days": 0.0, "gravid_sire": "", "breed_cooldown": 0.0,
			"color_boost": 0.0, "growth_boost": 0.0, "satiety": 1.0,
			"condition": "", "disease_days": 0.0, "treatment_days": 0.0,
			"genome": {"loci": (a["loci"] as Dictionary).duplicate(true)},
			"lifespan_days": 80.0 + float((i * 7) % 20)
		})
	return out

static func _legacy_total(record: Dictionary) -> int:
	var n := 0
	var f: Dictionary = record.get("fish", {})
	for k in TSData.FISH_ORDER:
		n += int(f.get(k, 0))
	return n

static func reset_starter_roster(record: Dictionary) -> bool:
	record["individuals"] = _make_starter_individuals(4)
	record["births"] = 0
	record["deaths"] = 0
	if record.get("sim", null) is Dictionary:
		(record["sim"] as Dictionary).erase("breedPair")
		(record["sim"] as Dictionary).erase("breedingLog")
		(record["sim"] as Dictionary)["discovered"] = {}
	update_discoveries(record)
	record["sim"]["rosterVersion"] = 2
	return true

static func migrate_starter_rosters(lib: Dictionary) -> int:
	var changed := 0
	for rec in lib.get("tanks", []):
		if not (rec is Dictionary):
			continue
		var sim: Dictionary = rec["sim"]
		if int(sim.get("rosterVersion", 0)) < 2:
			if TSData.fish_count(rec) > 4:
				reset_starter_roster(rec)
			else:
				sim["rosterVersion"] = 2
			changed += 1
	return changed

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
	var starter_n := 0
	for k in TSData.FISH_ORDER:
		starter_n += int(preset["fish"].get(k, 0))
	record["individuals"] = _make_starter_individuals(starter_n)
	update_discoveries(record)
	record["simTimeHours"] = 0.0
	record["sim"]["rosterVersion"] = 2
	record["births"] = 0
	record["deaths"] = 0
	record["careXP"] = 0.0
	record["careLevel"] = 1
	record["rehomed"] = 0
	record["removed"] = 0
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
		"plantHealth": base["plantHealth"].duplicate(true),
		"individuals": base["individuals"].duplicate(true),
		"simTimeHours": base["simTimeHours"], "births": base["births"], "deaths": base["deaths"],
		"careXP": 0.0, "careLevel": 1, "rehomed": 0, "removed": 0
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
	if r.get("customLayout", null) is Array:
		rec["customLayout"] = _sanitize_custom_layout(r["customLayout"])

	# Fish: raw keys overwrite, missing/invalid kinds become 0 (same as JS).
	var raw_fish = r.get("fish", null)
	if raw_fish is Dictionary:
		for kind in TSData.FISH_ORDER:
			var n := _num_or((raw_fish as Dictionary).get(kind, null), 0.0)
			rec["fish"][kind] = clampi(int(round(n)), 0, 40)
	var raw_inds = r.get("individuals", null)
	if raw_inds is Array and not (raw_inds as Array).is_empty():
		rec["individuals"] = (raw_inds as Array).duplicate(true)
	else:
		rec["individuals"] = _make_starter_individuals(_legacy_total(rec))
	rec["simTimeHours"] = maxf(0.0, _num_or(r.get("simTimeHours", null), 0.0))
	rec["births"] = maxi(0, int(_num_or(r.get("births", null), 0.0)))
	rec["deaths"] = maxi(0, int(_num_or(r.get("deaths", null), 0.0)))
	rec["careXP"] = maxf(0.0, _num_or(r.get("careXP", null), 0.0))
	rec["careLevel"] = maxi(1, int(_num_or(r.get("careLevel", null), 1.0)))
	rec["rehomed"] = maxi(0, int(_num_or(r.get("rehomed", null), 0.0)))
	rec["removed"] = maxi(0, int(_num_or(r.get("removed", null), 0.0)))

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
	record["customLayout"] = _sanitize_custom_layout(record.get("customLayout", []))
	var inds = record.get("individuals", null)
	if not (inds is Array) or (inds as Array).is_empty():
		record["individuals"] = _make_starter_individuals(_legacy_total(record))
	else:
		var fixed: Array = []
		for raw_i in inds:
			if not (raw_i is Dictionary):
				continue
			var ind: Dictionary = raw_i
			if str(ind.get("id", "")).is_empty():
				ind["id"] = "i%s" % _base36(randi() % 46656)
			if not TSData.INDIVIDUAL_STAGES.has(str(ind.get("stage", ""))):
				ind["stage"] = "adult"
			ind["alive"] = bool(ind.get("alive", true))
			ind["template"] = clampi(int(_num_or(ind.get("template", 0), 0.0)), 0, TSData.STARTER_ARCHETYPES.size() - 1)
			ind["genome"] = {"loci": individual_loci(ind)}
			ind["age_days"] = maxf(0.0, _num_or(ind.get("age_days", 0.0), 0.0))
			ind["length"] = clampf(_num_or(ind.get("length", 0.3), 0.3), 0.10, 1.0)
			ind["adult_length"] = clampf(_num_or(ind.get("adult_length", 0.62), 0.62), 0.35, 0.95)
			ind["health"] = clampf(_num_or(ind.get("health", 1.0), 1.0), 0.0, 1.0)
			ind["lifespan_days"] = maxf(10.0, _num_or(ind.get("lifespan_days", 90.0), 90.0))
			ind["gravid_days"] = maxf(0.0, _num_or(ind.get("gravid_days", 0.0), 0.0))
			ind["breed_cooldown"] = maxf(0.0, _num_or(ind.get("breed_cooldown", 0.0), 0.0))
			ind["color_boost"] = clampf(_num_or(ind.get("color_boost", 0.0), 0.0), 0.0, 1.0)
			ind["growth_boost"] = clampf(_num_or(ind.get("growth_boost", 0.0), 0.0), 0.0, 1.0)
			ind["satiety"] = clampf(_num_or(ind.get("satiety", 1.0), 1.0), 0.0, 1.0)
			var cond: String = str(ind.get("condition", ""))
			ind["condition"] = cond if DISEASES.has(cond) else ""
			ind["disease_days"] = maxf(0.0, _num_or(ind.get("disease_days", 0.0), 0.0))
			ind["treatment_days"] = maxf(0.0, _num_or(ind.get("treatment_days", 0.0), 0.0))
			fixed.append(ind)
		record["individuals"] = fixed if not fixed.is_empty() else _make_starter_individuals(_legacy_total(record))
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

static func _sanitize_custom_layout(raw: Variant) -> Array:
	var out: Array = []
	if not (raw is Array):
		return out
	var n := 0
	for it in raw:
		if not (it is Dictionary) or n >= 80:
			continue
		var kind: String = str((it as Dictionary).get("kind", ""))
		var type: String = str((it as Dictionary).get("type", ""))
		if not kind in ["rock", "wood", "plant", "ornament"]:
			continue
		if kind == "rock" and not TSData.STONES.has(type):
			continue
		if kind == "wood" and not TSData.WOODS.has(type):
			continue
		if kind == "plant" and not TSData.PLANT_CARE.has(type):
			continue
		if kind == "ornament" and not TSData.ORNAMENTS.has(type):
			continue
		out.append({
			"id": str((it as Dictionary).get("id", "item_%d" % n)).left(24),
			"kind": kind, "type": type,
			"x": clampf(_num_or((it as Dictionary).get("x", 0.0), 0.0), -3.5, 3.5),
			"z": clampf(_num_or((it as Dictionary).get("z", 0.0), 0.0), -3.5, 3.5),
			"yaw": _num_or((it as Dictionary).get("yaw", 0.0), 0.0),
			"scale": clampf(_num_or((it as Dictionary).get("scale", 1.0), 1.0), 0.25, 2.5),
			"seed": int(_num_or((it as Dictionary).get("seed", 137 + n * 31), 137.0))
		})
		n += 1
	return out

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
		var sub_spec: Dictionary = TSData.SUBSTRATES.get(str(sim["substrate"]), TSData.SUBSTRATES["natural"])
		var hard: Dictionary = TSData.AQUASCAPE_CHEMISTRY.get(str(record.get("aquascape", "classic")), TSData.AQUASCAPE_CHEMISTRY["classic"])
		# Substrate and hardscape leach/release chemistry every tick. Aqua soil
		# is nutrient-rich and acidifying; Seiryu stone lifts pH; wood tannins
		# lower pH and shed a little ammonia.
		sim["nh3"] = float(sim["nh3"]) + (float(sub_spec.get("nh3", 0.0)) + float(hard.get("nh3", 0.0))) * (36.0 / water_l)
		sim["no3"] = float(sim["no3"]) + (float(sub_spec.get("no3", 0.0)) + float(hard.get("no3", 0.0))) * (36.0 / water_l)
		var stock_now := stocking_status(record)
		var over_now: float = maxf(0.0, float(stock_now["ratio"]) - 1.0)
		if over_now > 0.0:
			sim["nh3"] = float(sim["nh3"]) + over_now * 0.010
			sim["no3"] = float(sim["no3"]) + over_now * 0.015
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
		var plant_avg := 0.0
		for pk in TSData.PLANT_ORDER:
			plant_avg += float(record["plantHealth"].get(pk, 0.85))
		plant_avg /= float(TSData.PLANT_ORDER.size())
		var plant_light: float = light_factor * plant_avg
		# pH follows actual dissolved CO2, not the on/off switch: it only drops
		# as CO2 dissolves. Lamp intensity drives photosynthesis/O2 as well.
		var ph_target: float = 7.0 - 0.024 * (float(sim["co2"]) - 3.0) - (0.0 if sim["light"] else 0.08) + float(sub_spec.get("ph", 0.0)) + float(hard.get("ph", 0.0))
		sim["ph"] = float(sim["ph"]) + (ph_target - float(sim["ph"])) * 0.04
		var o2_target: float = 5.55 + (2.20 if sim["air"] else 0.0) + 0.38 * (flow_factor - 1.0) - (0.35 if sim["co2On"] else 0.0)
		sim["o2"] = float(sim["o2"]) + (o2_target - float(sim["o2"])) * 0.15 + (0.075 * light_factor * (0.4 + 0.6 * plant_avg) if sim["light"] else -0.05 - 0.01 * plant_avg)
		sim["o2"] = clampf(float(sim["o2"]), 4.5, 8.6)
		sim["temp"] = float(sim["temp"]) + (25.2 - float(sim["temp"])) * 0.05
		sim["no3"] = maxf(0.0, float(sim["no3"]) - ((0.02 + 0.06 * plant_avg * light_factor) if sim["light"] else 0.01))
		# Photosynthesis consumes CO2; at night plants respire it back.
		sim["co2"] = maxf(0.2, float(sim["co2"]) - 0.018 * plant_light + (0.0 if sim["light"] else 0.004 * plant_avg))
		var decay: float = maxf(0.0, 0.65 - plant_avg)
		sim["nh3"] = float(sim["nh3"]) + decay * 0.0015
		sim["no3"] = float(sim["no3"]) + decay * 0.002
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
	var stock_end := stocking_status(record)
	if bool(stock_end["over"]):
		status_text = "overstocked — water fouling"
		status_color = Color(1.0, 0.482, 0.482)
	var min_sat := 1.0
	for ind in record.get("individuals", []):
		if ind is Dictionary and bool(ind.get("alive", true)):
			min_sat = minf(min_sat, float(ind.get("satiety", 1.0)))
	if min_sat < 0.25:
		status_text = "STARVING — feed now!"
		status_color = Color(1.0, 0.35, 0.35)
	elif min_sat < 0.5:
		status_text = "hungry — feed soon"
		status_color = Color(1.0, 0.76, 0.42)
	return {"plants": plants, "fishStatus": status_text, "fishColor": status_color}

static func water_liters(record: Dictionary) -> int:
	return int(TSData.tank_volumes(str(record["presetId"]))["water"])

static func feed(record: Dictionary, food_kind: String = "mix") -> float:
	var sim: Dictionary = record["sim"]
	var ws: float = clampf(36.0 / float(maxi(1, water_liters(record))), 0.45, 2.2)
	sim["nh3"] = float(sim["nh3"]) + 0.03 * ws
	sim["no3"] = float(sim["no3"]) + 0.3 * ws
	sim["foodClock"] = 1.0
	var eff: Dictionary = TSData.FOOD_EFFECTS.get(food_kind, {"color": 0.040, "growth": 0.045, "satiety": 0.55})
	for ind in record.get("individuals", []):
		if ind is Dictionary and bool(ind.get("alive", true)):
			ind["color_boost"] = clampf(float(ind.get("color_boost", 0.0)) + float(eff["color"]), 0.0, 1.0)
			ind["growth_boost"] = clampf(float(ind.get("growth_boost", 0.0)) + float(eff["growth"]), 0.0, 1.0)
			ind["health"] = minf(1.0, float(ind.get("health", 1.0)) + 0.015)
			ind["satiety"] = minf(1.0, float(ind.get("satiety", 0.0)) + float(eff.get("satiety", 0.5)))
	bump_stat(record, "feeds")
	var f_label: String = str(TSData.FOODS[food_kind]["label"]) if TSData.FOODS.has(food_kind) else "Mixed variety"
	journal_add(record, "Fed fish: %s" % f_label)
	return ws

static func water_change(record: Dictionary, percent: float) -> Dictionary:
	var frac: float = clampf(percent / 100.0, 0.05, 0.90)
	var sim: Dictionary = record["sim"]
	var keep: float = 1.0 - frac
	for k in ["nh3", "no2", "no3", "fert", "rootTabs", "foodClock"]:
		sim[k] = float(sim[k]) * keep
	sim["o2"] = lerpf(float(sim["o2"]), 7.9, frac * 0.75)
	sim["co2"] = lerpf(float(sim["co2"]), 3.0, frac * 0.75)
	sim["ph"] = lerpf(float(sim["ph"]), 7.0, frac * 0.55)
	sim["temp"] = lerpf(float(sim["temp"]), 25.2, frac * 0.65)
	bump_stat(record, "waters")
	journal_add(record, "Water change %.0f%%" % percent)
	return {"percent": percent, "nh3_after": float(sim["nh3"]), "no3_after": float(sim["no3"])}

static func remove_fish(record: Dictionary, mode: String = "rehome", target_id: String = "") -> Dictionary:
	var inds: Array = record.get("individuals", [])
	var pick := -1
	if not target_id.is_empty():
		for i in range(inds.size()):
			if inds[i] is Dictionary and bool(inds[i].get("alive", true)) and str(inds[i].get("id", "")) == target_id:
				pick = i
				break
	else:
		var best_age := -1.0
		for i in range(inds.size()):
			var ind = inds[i]
			if ind is Dictionary and bool(ind.get("alive", true)) and str(ind.get("stage", "")) == "adult" and float(ind.get("age_days", 0.0)) > best_age:
				best_age = float(ind.get("age_days", 0.0))
				pick = i
	if pick < 0:
		for i in range(inds.size()):
			if inds[i] is Dictionary and bool(inds[i].get("alive", true)):
				pick = i
				break
	if pick < 0:
		return {}
	var gone: Dictionary = inds[pick]
	inds.remove_at(pick)
	record["individuals"] = inds
	if mode == "remove":
		record["removed"] = int(record.get("removed", 0)) + 1
	else:
		record["rehomed"] = int(record.get("rehomed", 0)) + 1
	return gone

static func add_care_xp(record: Dictionary, amount: float) -> Dictionary:
	var xp: float = float(record.get("careXP", 0.0)) + amount
	var level: int = int(record.get("careLevel", 1))
	var leveled := false
	while xp >= 100.0:
		xp -= 100.0
		level += 1
		leveled = true
	record["careXP"] = xp
	record["careLevel"] = level
	return {"xp": xp, "level": level, "leveled_up": leveled}

static func care_title(level: int) -> String:
	var titles := ["Novice Keeper", "Tender Keeper", "Aquascaper", "Breeder", "Master Aquarist", "Legendary Keeper"]
	return titles[clampi(level - 1, 0, titles.size() - 1)]

# ------------------------------------------------------------------ individuals / time

static func fish_load(record: Dictionary) -> float:
	var load := 0.0
	for ind in record.get("individuals", []):
		if ind is Dictionary and bool(ind.get("alive", true)):
			load += float(TSData.STAGE_WEIGHT.get(str(ind.get("stage", "adult")), 1.0))
	return load

static func tank_capacity(record: Dictionary) -> float:
	var sim: Dictionary = record.get("sim", {})
	var fs: Dictionary = TSData.FILTERS.get(str(sim.get("filterType", "hob")), TSData.FILTERS["hob"])
	var filter_factor: float = 0.72 + 0.58 * float(fs.get("bio", 0.55))
	var avg_h := 0.0
	var health: Dictionary = record.get("plantHealth", {})
	for k in TSData.PLANT_ORDER:
		avg_h += float(health.get(k, 0.85))
	avg_h /= float(maxi(1, TSData.PLANT_ORDER.size()))
	var plant_factor: float = 0.86 + 0.28 * avg_h
	return float(maxi(1, water_liters(record))) * 0.32 * filter_factor * plant_factor

static func stocking_status(record: Dictionary) -> Dictionary:
	var load := fish_load(record)
	var cap := maxf(1.0, tank_capacity(record))
	var ratio := load / cap
	var label := "comfortable"
	var color := Color(0.714, 1.0, 0.62)
	if ratio > 1.0:
		label = "OVERSTOCKED"
		color = Color(1.0, 0.482, 0.482)
	elif ratio > 0.85:
		label = "nearing capacity"
		color = Color(1.0, 0.816, 0.478)
	return {"load": load, "capacity": cap, "ratio": ratio, "label": label, "color": color, "over": ratio > 1.0}

static func stage_for_age(age_days: float) -> String:
	if age_days < 3.0:
		return "fry"
	if age_days < 7.0:
		return "juvenile"
	if age_days < 12.0:
		return "subadult"
	return "adult"

static func length_for_age(age_days: float, adult_length: float = 0.62) -> float:
	if age_days < 3.0:
		return lerpf(0.165, 0.32, clampf(age_days / 3.0, 0.0, 1.0))
	if age_days < 7.0:
		return lerpf(0.32, 0.46, (age_days - 3.0) / 4.0)
	if age_days < 12.0:
		return lerpf(0.46, adult_length, (age_days - 7.0) / 5.0)
	return adult_length

static func add_fish(record: Dictionary, template_index: int = -1, sex_override: String = "", age_days: float = 30.0) -> Dictionary:
	if not (record.get("individuals", null) is Array):
		record["individuals"] = _make_starter_individuals(_legacy_total(record))
	var ti: int = template_index
	if ti < 0 or ti >= TSData.STARTER_ARCHETYPES.size():
		ti = randi() % 6
	var a: Dictionary = TSData.STARTER_ARCHETYPES[ti]
	var sex: String = sex_override if sex_override in ["M", "F"] else str(a.get("sex", "F"))
	var age: float = clampf(age_days, 0.0, 80.0)
	var stage: String = stage_for_age(age)
	var ind := {
		"id": "i%s" % _base36(randi() % 46656), "template": ti,
		"name": "New molly %d" % (int(record.get("births", 0)) + (record["individuals"] as Array).size() + 1),
		"sex": sex, "stage": stage, "age_days": age, "length": length_for_age(age, 0.62),
		"adult_length": 0.62, "health": 0.95, "alive": true, "parents": [],
		"generation": 0, "gravid_days": 0.0, "gravid_sire": "", "breed_cooldown": 0.0,
		"color_boost": 0.0, "growth_boost": 0.0, "satiety": 1.0,
		"condition": "", "disease_days": 0.0, "treatment_days": 0.0,
		"genome": {"loci": _loci_from_template_pair(ti)},
		"lifespan_days": 88.0 + float(randi() % 14)
	}
	(record["individuals"] as Array).append(ind)
	bump_stat(record, "added")
	journal_add(record, "Added %s (%s, %.0f days)" % [str(ind["name"]), str(ind["stage"]), float(age)])
	return ind

static func fish_price(template_index: int, age_days: float = 30.0) -> int:
	var ti: int = clampi(template_index, 0, FISH_BASE_PRICES.size() - 1)
	var age_factor: float = 0.60 + 0.80 * clampf(age_days / 60.0, 0.0, 1.0)
	return maxi(8, int(round(float(FISH_BASE_PRICES[ti]) * age_factor)))

static func buy_fish(record: Dictionary, template_index: int, age_days: float = 30.0, sex_override: String = "") -> Dictionary:
	if template_index < 0 or template_index >= FISH_BASE_PRICES.size():
		return {"ok": false, "reason": "Unknown fish type."}
	var cost: int = fish_price(template_index, age_days)
	var sim: Dictionary = record["sim"]
	if int(sim.get("coins", 0)) < cost:
		return {"ok": false, "reason": "Not enough coins (need %d)." % cost, "cost": cost, "coins": int(sim.get("coins", 0))}
	sim["coins"] = int(sim.get("coins", 0)) - cost
	var ind: Dictionary = add_fish(record, template_index, sex_override, age_days)
	ind["name"] = "Bought %s %02d" % [str(TSData.STARTER_ARCHETYPES[template_index].get("label", "Molly")), int(sim.get("stats", {}).get("bought_fish", 0)) + 1]
	bump_stat(record, "bought_fish", 1)
	journal_add(record, "Bought %s (%d days) for %d coins" % [str(ind["name"]), int(round(age_days)), cost])
	return {"ok": true, "ind": ind, "cost": cost, "coins": int(sim["coins"])}

static func owns_ornament(record: Dictionary, ornament_id: String) -> bool:
	var owned: Array = record["sim"].get("ownedOrnaments", []) if record["sim"].get("ownedOrnaments", null) is Array else []
	return owned.has(ornament_id)

static func buy_ornament(record: Dictionary, ornament_id: String) -> Dictionary:
	if not TSData.ORNAMENTS.has(ornament_id):
		return {"ok": false, "reason": "Unknown ornament."}
	var sim: Dictionary = record["sim"]
	if owns_ornament(record, ornament_id):
		return {"ok": false, "reason": "You already own this ornament."}
	var cost: int = int(TSData.ORNAMENTS[ornament_id].get("price", 100))
	if int(sim.get("coins", 0)) < cost:
		return {"ok": false, "reason": "Not enough coins (need %d)." % cost, "cost": cost}
	sim["coins"] = int(sim.get("coins", 0)) - cost
	var owned: Array = sim.get("ownedOrnaments", []) if sim.get("ownedOrnaments", null) is Array else []
	owned.append(ornament_id)
	sim["ownedOrnaments"] = owned
	bump_stat(record, "bought_ornaments", 1)
	journal_add(record, "Bought ornament: %s (%d coins)" % [str(TSData.ORNAMENTS[ornament_id]["label"]), cost])
	return {"ok": true, "cost": cost, "coins": int(sim["coins"]), "label": str(TSData.ORNAMENTS[ornament_id]["label"])}

static func advance_life(record: Dictionary, days: float) -> Dictionary:
	var events := {"births": 0, "deaths": 0, "stage_ups": 0, "changed": false, "over": 0.0, "birth_details": []}
	if days <= 0.0:
		return events
	var inds: Array = record.get("individuals", [])
	if inds.is_empty():
		return events
	var sim: Dictionary = record["sim"]
	record["simTimeHours"] = float(record.get("simTimeHours", 0.0)) + days * 24.0
	var st := stocking_status(record)
	var ratio: float = float(st["ratio"])
	var over: float = maxf(0.0, ratio - 1.0)
	events["over"] = over
	if over > 0.0:
		# Overstock: extra ammonia + turbidity. The filter cannot keep up.
		sim["nh3"] = float(sim["nh3"]) + over * days * 0.55
		sim["no3"] = float(sim["no3"]) + over * days * 0.80
	var adult_males: Array = []
	for ind in inds:
		if ind is Dictionary and bool(ind.get("alive", true)) and str(ind.get("stage", "")) == "adult" and str(ind.get("sex", "F")) == "M" and float(ind.get("health", 1.0)) > 0.45:
			adult_males.append(ind)
	var pair: Dictionary = sim.get("breedPair", {}) if sim.get("breedPair", null) is Dictionary else {}
	var pair_sire_id: String = str(pair.get("sire", ""))
	var pair_dam_id: String = str(pair.get("dam", ""))
	var pair_has_sire := false
	for pm in adult_males:
		if str(pm.get("id", "")) == pair_sire_id:
			pair_has_sire = true
			break
	var new_births: Array = []
	for ind in inds:
		if not (ind is Dictionary) or not bool(ind.get("alive", true)):
			continue
		var age: float = float(ind.get("age_days", 0.0)) + days
		ind["age_days"] = age
		var st_old: String = str(ind.get("stage", "adult"))
		var st_new: String = "fry" if age < 3.0 else ("juvenile" if age < 7.0 else ("subadult" if age < 12.0 else "adult"))
		if st_new != st_old:
			ind["stage"] = st_new
			events["stage_ups"] = int(events["stage_ups"]) + 1
			events["changed"] = true
		var alen: float = float(ind.get("adult_length", 0.62)) * (1.0 + 0.12 * float(ind.get("growth_boost", 0.0)))
		var target_len: float
		if age < 3.0:
			target_len = lerpf(0.165, 0.32, age / 3.0)
		elif age < 7.0:
			target_len = lerpf(0.32, 0.46, (age - 3.0) / 4.0)
		elif age < 12.0:
			target_len = lerpf(0.46, alen, (age - 7.0) / 5.0)
		else:
			target_len = alen
		ind["length"] = clampf(target_len, 0.12, 0.90)
		var health: float = float(ind.get("health", 1.0))
		if over > 0.0:
			health -= days * (0.05 + 0.35 * over) * (1.25 if st_new in ["fry", "juvenile"] else 1.0)
		else:
			health = minf(1.0, health + 0.012 * days)
		var sat0: float = float(ind.get("satiety", 1.0))
		var sat: float = maxf(0.0, sat0 - days * (0.20 + 0.03 * over))
		ind["satiety"] = sat
		if sat < 0.25:
			# Starvation integrated over the interval: only the time spent below
			# 25% satiety drains health, at up to 0.28 health/day at zero.
			var t_below: float = days
			var avg_below: float = (sat0 + sat) * 0.5
			if sat0 > 0.25 and sat0 > sat:
				t_below = days * (sat0 - 0.25) / (sat0 - sat)
				avg_below = (0.25 + sat) * 0.5
			var deficiency: float = clampf(1.0 - avg_below / 0.25, 0.0, 1.0)
			health -= t_below * 0.28 * deficiency
		var cond: String = str(ind.get("condition", ""))
		var trt: float = maxf(0.0, float(ind.get("treatment_days", 0.0)))
		var ddays: float = maxf(0.0, float(ind.get("disease_days", 0.0)))
		if DISEASES.has(cond):
			var dinfo: Dictionary = DISEASES[cond]
			if trt > 0.0:
				trt = maxf(0.0, trt - days)
				health = minf(1.0, health + 0.022 * days)
				if trt <= 0.0:
					_log_health(sim, "treated: %s recovered from %s" % [str(ind.get("name", "fish")), str(dinfo["label"])], float(record.get("simTimeHours", 0.0)) / 24.0)
					cond = ""
					ddays = 0.0
			else:
				ddays += days
				health -= days * float(dinfo.get("penalty", 0.03))
		else:
			cond = ""
			ddays = 0.0
			trt = 0.0
			var risk: float = 0.0
			if over > 0.0: risk += minf(0.10, 0.02 + 0.05 * over)
			if health < 0.60: risk += (0.60 - health) * 0.20
			if sat < 0.25: risk += 0.05
			if float(sim.get("nh3", 0.0)) > 0.15: risk += 0.08
			if float(sim.get("no2", 0.0)) > 0.05: risk += 0.05
			if risk > 0.0:
				var day_idx: int = int(floor(float(record.get("simTimeHours", 0.0)) / 24.0))
				var hroll: int = int(absf(float(hash(str(ind.get("id", "")) + "disease" + str(day_idx))))) % 1000
				if hroll < int(risk * 1000.0):
					var pool: Array = ["ich", "finrot"]
					if health < 0.55: pool.append("dropsy")
					cond = str(pool[hroll % pool.size()])
					ddays = 0.0; trt = 0.0
					_log_health(sim, "%s caught %s" % [str(ind.get("name", "fish")), str(DISEASES[cond]["label"])], float(record.get("simTimeHours", 0.0)) / 24.0)
		ind["condition"] = cond
		ind["disease_days"] = ddays
		ind["treatment_days"] = trt
		if age > float(ind.get("lifespan_days", 90.0)):
			health -= days * 0.16
		health = clampf(health, 0.0, 1.0)
		ind["health"] = health
		ind["breed_cooldown"] = maxf(0.0, float(ind.get("breed_cooldown", 0.0)) - days)
		if health <= 0.0:
			ind["alive"] = false
			ind["gravid_days"] = 0.0
			events["deaths"] = int(events["deaths"]) + 1
			events["changed"] = true
			continue
		if str(ind.get("sex", "F")) == "F" and st_new == "adult" and health > 0.55:
			if float(ind.get("gravid_days", 0.0)) > 0.0:
				ind["gravid_days"] = float(ind["gravid_days"]) + days
				if float(ind["gravid_days"]) >= 3.0 and not adult_males.is_empty():
					var sire: Dictionary = {}
					for mm in adult_males:
						if str(mm.get("id", "")) == str(ind.get("gravid_sire", "")):
							sire = mm
							break
					if sire.is_empty() and str(ind.get("id", "")) == pair_dam_id and pair_has_sire:
						for mm in adult_males:
							if str(mm.get("id", "")) == pair_sire_id:
								sire = mm
								break
					if sire.is_empty():
						sire = adult_males[int(absf(float(hash(str(ind["id"]))))) % adult_males.size()]
					var litter: int = clampi(2 + int(health * 4.0) - int(over * 5.0), 1, 7)
					for b in range(litter):
						var hb: int = int(absf(float(hash(str(ind["id"]) + str(b) + str(int(record["simTimeHours"]))))))
						var sloci := individual_loci(sire)
						var dlocl := individual_loci(ind)
						var child_loci := {}
						for lk in ["color", "pattern", "tail", "dorsal", "body"]:
							var sa: Array = sloci.get(lk, ["", ""])
							var da: Array = dlocl.get(lk, ["", ""])
							var ia: int = int(absf(float(hash(str(ind["id"]) + str(b) + lk + "s")))) % 2
							var ib: int = int(absf(float(hash(str(ind["id"]) + str(b) + lk + "d")))) % 2
							child_loci[lk] = [str(sa[ia]), str(da[ib])]
						var ssz: Array = sloci.get("size", [0.5, 0.5])
						var dsz: Array = dlocl.get("size", [0.5, 0.5])
						var ssz_pick: float = float(ssz[int(absf(float(hb / 3))) % 2])
						var dsz_pick: float = float(dsz[int(absf(float(hb / 11))) % 2])
						child_loci["size"] = [ssz_pick, dsz_pick]
						var tmpl: int = resolve_template_from_loci(child_loci)
						var sz_score: float = (ssz_pick + dsz_pick) * 0.5
						var adult_len: float = clampf((float(ind.get("adult_length", 0.62)) + float(sire.get("adult_length", 0.62))) * 0.5 * (0.88 + 0.24 * sz_score), 0.45, 0.78)
						var child := {
							"id": ("i%s_%d" % [_base36(hb % 46656), inds.size() + new_births.size()]),
							"template": tmpl, "name": "Fry %d" % (new_births.size() + 1),
							"sex": "M" if (hb / 7) % 2 == 0 else "F", "stage": "fry",
							"age_days": 0.0, "length": 0.165,
							"adult_length": adult_len,
							"health": 0.9, "alive": true, "parents": [str(ind["id"]), str(sire["id"])],
							"generation": maxi(int(ind.get("generation", 0)), int(sire.get("generation", 0))) + 1,
							"gravid_days": 0.0, "gravid_sire": "", "breed_cooldown": 0.0,
							"color_boost": float(ind.get("color_boost", 0.0)) * 0.5, "growth_boost": float(ind.get("growth_boost", 0.0)) * 0.5,
							"satiety": 1.0,
							"condition": "", "disease_days": 0.0, "treatment_days": 0.0,
							"genome": {"loci": child_loci},
							"lifespan_days": 80.0 + float(hb % 20)
						}
						new_births.append(child)
					events["births"] = int(events["births"]) + litter
					var log: Array = sim.get("breedingLog", []) if sim.get("breedingLog", null) is Array else []
					log.append({"day": float(record.get("simTimeHours", 0.0)) / 24.0, "dam": str(ind.get("name", "female")), "sire": str(sire.get("name", "male")), "dam_id": str(ind.get("id", "")), "sire_id": str(sire.get("id", "")), "litter": litter, "generation": maxi(int(ind.get("generation", 0)), int(sire.get("generation", 0))) + 1})
					if log.size() > 20:
						log = log.slice(log.size() - 20)
					sim["breedingLog"] = log
					journal_add(record, "%d fry born — %s × %s" % [litter, str(ind.get("name", "female")), str(sire.get("name", "male"))])
					(events["birth_details"] as Array).append({"dam": str(ind.get("name", "female")), "sire": str(sire.get("name", "male")), "litter": litter})
					ind["gravid_days"] = 0.0
					ind["breed_cooldown"] = 4.0
					ind["health"] = maxf(0.05, health - 0.06)
					events["changed"] = true
			elif float(ind.get("breed_cooldown", 0.0)) <= 0.0 and not adult_males.is_empty():
				# If a breeder pair is selected, only its chosen dam/sire pair.
				# With no explicit pair, healthy adults still pair automatically.
				var sire2: Dictionary = {}
				if not pair.is_empty():
					if str(ind.get("id", "")) == pair_dam_id and pair_has_sire:
						for mm in adult_males:
							if str(mm.get("id", "")) == pair_sire_id:
								sire2 = mm
								break
				else:
					sire2 = adult_males[int(absf(float(hash(str(ind["id"]) + "sire")))) % adult_males.size()]
				if not sire2.is_empty():
					ind["gravid_days"] = 0.001
					ind["gravid_sire"] = str(sire2["id"])
	for child in new_births:
		inds.append(child)
	record["individuals"] = inds
	record["births"] = int(record.get("births", 0)) + int(events["births"])
	record["deaths"] = int(record.get("deaths", 0)) + int(events["deaths"])
	if int(events["deaths"]) > 0:
		journal_add(record, "%d fish died" % int(events["deaths"]))
	update_discoveries(record)
	return events

static func update_discoveries(record: Dictionary) -> int:
	var sim: Dictionary = record["sim"]
	var disc: Dictionary = sim.get("discovered", {}) if sim.get("discovered", null) is Dictionary else {}
	for ind in record.get("individuals", []):
		if ind is Dictionary and bool(ind.get("alive", true)):
			disc[str(int(ind.get("template", 0)))] = true
	sim["discovered"] = disc
	return disc.size()

static func set_breed_pair(record: Dictionary, sire_id: String, dam_id: String) -> Dictionary:
	var sire := {}
	var dam := {}
	for ind in record.get("individuals", []):
		if ind is Dictionary and bool(ind.get("alive", true)) and str(ind.get("stage", "")) == "adult":
			if str(ind.get("id", "")) == sire_id and str(ind.get("sex", "F")) == "M":
				sire = ind
			elif str(ind.get("id", "")) == dam_id and str(ind.get("sex", "F")) == "F":
				dam = ind
	if sire.is_empty() or dam.is_empty():
		return {"ok": false, "reason": "Choose one adult male and one adult female."}
	if float(sire.get("health", 1.0)) <= 0.45 or float(dam.get("health", 1.0)) <= 0.55:
		return {"ok": false, "reason": "Both parents need better health before breeding."}
	if record["sim"].get("breedPair", null) is Dictionary and not (record["sim"]["breedPair"] as Dictionary).is_empty():
		# Replacing a pair is allowed; the new pair takes effect for the next cycle.
		pass
	record["sim"]["breedPair"] = {"sire": sire_id, "dam": dam_id}
	journal_add(record, "Breeding pair: %s × %s" % [str(dam.get("name", "dam")), str(sire.get("name", "sire"))])
	var started := false
	if float(dam.get("gravid_days", 0.0)) <= 0.0 and float(dam.get("breed_cooldown", 0.0)) <= 0.0:
		dam["gravid_days"] = 0.001
		dam["gravid_sire"] = sire_id
		started = true
	return {"ok": true, "started": started, "reason": "Pair active — fry due in about 3 days." if started else "Pair saved; dam is already gravid or resting and will use this sire next cycle."}

static func clear_breed_pair(record: Dictionary) -> void:
	if record["sim"].get("breedPair", null) is Dictionary:
		record["sim"].erase("breedPair")
		journal_add(record, "Breeding pair cleared")

# ------------------------------------------------------------------ daily care / economy

const SHOP_ITEMS := {
	"polish": {"label": "Water polish", "cost": 30, "desc": "Lowers NH₃/NO₂/NO₃ by 30–40% and raises O₂."},
	"tonic": {"label": "Health tonic", "cost": 35, "desc": "All living fish gain +10% health."},
	"colorboost": {"label": "Colour & growth feed", "cost": 40, "desc": "All living fish gain +5% colour and growth boost."}
}

static func daily_date() -> String:
	return Time.get_date_string_from_system()

static func bump_stat(record: Dictionary, key: String, amount: int = 1) -> void:
	var sim: Dictionary = record["sim"]
	var stats: Dictionary = sim.get("stats", {}) if sim.get("stats", null) is Dictionary else {}
	stats[key] = int(stats.get(key, 0)) + amount
	sim["stats"] = stats

static func journal_add(record: Dictionary, text: String) -> void:
	var sim: Dictionary = record["sim"]
	var j: Array = sim.get("journal", []) if sim.get("journal", null) is Array else []
	j.append({"day": float(record.get("simTimeHours", 0.0)) / 24.0, "text": text})
	if j.size() > 150:
		j = j.slice(j.size() - 150)
	sim["journal"] = j

static func _achievement_met(record: Dictionary, id: String) -> bool:
	var sim: Dictionary = record["sim"]
	var st: Dictionary = sim.get("stats", {}) if sim.get("stats", null) is Dictionary else {}
	if id == "first_feed": return int(st.get("feeds", 0)) >= 1
	if id == "first_water": return int(st.get("waters", 0)) >= 1
	if id == "first_fry": return int(record.get("births", 0)) >= 1
	if id == "aquascaper": return int(record.get("careLevel", 1)) >= 3
	if id == "breeder": return int(record.get("careLevel", 1)) >= 4
	if id == "collector": return (sim.get("discovered", {}) as Dictionary).size() >= 8 if sim.get("discovered", null) is Dictionary else false
	if id == "master_collector": return (sim.get("discovered", {}) as Dictionary).size() >= 13 if sim.get("discovered", null) is Dictionary else false
	if id == "streak7": return int(sim.get("careStreak", 0)) >= 7
	if id == "gentle":
		var alive := 0
		for ind in record.get("individuals", []):
			if ind is Dictionary and bool(ind.get("alive", true)):
				if float(ind.get("health", 1.0)) < 0.80: return false
				alive += 1
		return alive >= 4
	if id == "generous": return int(record.get("rehomed", 0)) >= 1
	if id == "healer": return int(st.get("treatments", 0)) >= 1
	if id == "shutterbug": return int(st.get("photos", 0)) >= 1
	if id == "rich": return int(sim.get("coins", 0)) >= 100
	if id == "veteran": return float(record.get("simTimeHours", 0.0)) >= 720.0
	return false

static func check_achievements(record: Dictionary) -> Array:
	var sim: Dictionary = record["sim"]
	var unlocked: Dictionary = sim.get("achievements", {}) if sim.get("achievements", null) is Dictionary else {}
	var newly: Array = []
	for a in ACHIEVEMENTS:
		var id: String = str(a["id"])
		if bool(unlocked.get(id, false)):
			continue
		if _achievement_met(record, id):
			unlocked[id] = true
			sim["coins"] = int(sim.get("coins", 0)) + int(a["reward"])
			newly.append(a)
			journal_add(record, "Achievement: %s (+%d coins)" % [str(a["title"]), int(a["reward"])])
	sim["achievements"] = unlocked
	return newly

static func guide_flag(record: Dictionary, key: String) -> void:
	var sim: Dictionary = record["sim"]
	var flags: Dictionary = sim.get("guideFlags", {}) if sim.get("guideFlags", null) is Dictionary else {}
	flags[key] = true
	sim["guideFlags"] = flags

static func _guide_met(record: Dictionary, step: Dictionary) -> bool:
	var sim: Dictionary = record["sim"]
	var st: Dictionary = sim.get("stats", {}) if sim.get("stats", null) is Dictionary else {}
	var flags: Dictionary = sim.get("guideFlags", {}) if sim.get("guideFlags", null) is Dictionary else {}
	var id: String = str(step.get("id", ""))
	if id == "feed": return int(st.get("feeds", 0)) >= 1
	if id == "water": return int(st.get("waters", 0)) >= 1
	if id == "fishcard": return bool(flags.get("fishcard", false))
	if id == "daily": return int(st.get("daily_claims", 0)) >= 1
	if id == "orders": return int(sim.get("ordersCompleted", 0)) >= 1
	if id == "fishshop": return int(st.get("bought_fish", 0)) >= 1
	if id == "decor":
		var owned: Array = sim.get("ownedOrnaments", []) if sim.get("ownedOrnaments", null) is Array else []
		return not owned.is_empty() or int(st.get("bought_ornaments", 0)) >= 1
	if id == "editor": return int(st.get("ornaments_placed", 0)) >= 1
	if id == "breed": return sim.get("breedPair", null) is Dictionary and not (sim["breedPair"] as Dictionary).is_empty() or int(record.get("births", 0)) >= 1
	if id == "photo": return int(st.get("photos", 0)) >= 1
	if id == "journal": return bool(flags.get("journal", false))
	return false

static func guide_current(record: Dictionary) -> Dictionary:
	var sim: Dictionary = record["sim"]
	var done: Array = sim.get("guideDone", []) if sim.get("guideDone", null) is Array else []
	for step in GUIDE_STEPS:
		if not done.has(str(step["id"])):
			return step
	return {}

static func check_guide(record: Dictionary) -> Array:
	var sim: Dictionary = record["sim"]
	var done: Array = sim.get("guideDone", []) if sim.get("guideDone", null) is Array else []
	var newly: Array = []
	for step in GUIDE_STEPS:
		var id: String = str(step["id"])
		if done.has(id):
			continue
		if not _guide_met(record, step):
			break
		done.append(id)
		sim["coins"] = int(sim.get("coins", 0)) + int(step.get("reward", 0))
		bump_stat(record, "guide_steps", 1)
		journal_add(record, "Panduan selesai: %s (+%d koin)" % [str(step["title"]), int(step.get("reward", 0))])
		newly.append(step)
	sim["guideDone"] = done
	return newly

# ------------------------------------------------------------------ cozy breeder orders / reputation

static func reputation_level(record: Dictionary) -> Dictionary:
	var rep: int = int(record["sim"].get("reputation", 0))
	var lvl := 1
	for i in range(REP_THRESHOLDS.size()):
		if rep >= int(REP_THRESHOLDS[i]):
			lvl = i + 1
	var next_rep: int = int(REP_THRESHOLDS[lvl]) if lvl < REP_THRESHOLDS.size() else -1
	return {"level": lvl, "title": str(REP_TITLES[clampi(lvl - 1, 0, REP_TITLES.size() - 1)]), "rep": rep, "next": next_rep}

static func order_slots(record: Dictionary) -> int:
	return 2 + mini(2, int(reputation_level(record)["level"]) - 1)

static func shop_discount(record: Dictionary) -> float:
	var lvl: int = int(reputation_level(record)["level"])
	return [0.0, 0.15, 0.25, 0.35][clampi(lvl - 1, 0, 3)] if lvl >= 2 else 0.0

static func discounted_cost(record: Dictionary, base: int) -> int:
	var d: float = shop_discount(record)
	return maxi(1, int(round(float(base) * (1.0 - d))))

static func _make_order(record: Dictionary, index: int, target_ti: int, seed_val: int) -> Dictionary:
	var tr: Dictionary = TEMPLATE_TRAITS[clampi(target_ti, 0, TEMPLATE_TRAITS.size() - 1)]
	var starter_map := {0: "F", 1: "M", 2: "F", 4: "M"}
	var sex: String = str(starter_map[target_ti]) if starter_map.has(target_ti) else ""
	var count: int = 1
	if not starter_map.has(target_ti) and (seed_val + index) % 4 == 0:
		count = 2
	var req: Dictionary = {"color": str(tr["color"]), "pattern": str(tr["pattern"]), "body": str(tr["body"]), "stage": "adult", "sex": sex, "min_health": 0.75, "count": count}
	if str(tr["tail"]) != "round": req["tail"] = str(tr["tail"])
	if str(tr["dorsal"]) != "short": req["dorsal"] = str(tr["dorsal"])
	var bonus := 0
	if str(tr["pattern"]) == "calico": bonus += 20
	elif str(tr["pattern"]) == "dalmatian": bonus += 15
	if str(tr["tail"]) != "round": bonus += 15
	if str(tr["dorsal"]) != "short": bonus += 10
	var coins: int = 45 + (count - 1) * 20 + bonus
	var rep: int = 15 + int((coins - 45) / 5.0)
	return {
		"id": "ord_%d_%d" % [seed_val % 100000, index],
		"customer": str(ORDER_CUSTOMERS[(seed_val + index * 2) % ORDER_CUSTOMERS.size()]),
		"template": target_ti, "req": req, "reward_coins": coins, "reward_rep": rep,
		"bonus_ornament": str(TSData.ORNAMENT_ORDER[(seed_val + index * 2) % TSData.ORNAMENT_ORDER.size()]),
		"delivered": false, "delivered_count": 0, "date": str(record["sim"].get("ordersDate", ""))
	}

static func ensure_orders(record: Dictionary, date: String = "") -> bool:
	var d: String = date if not date.is_empty() else daily_date()
	var sim: Dictionary = record["sim"]
	if str(sim.get("ordersDate", "")) == d and sim.get("orders", null) is Array and (sim["orders"] as Array).size() >= 4:
		return false
	var seed_val: int = int(absf(float(hash(d + "|" + str(record.get("id", "tank"))))))
	var starter_targets: Array = [0, 1, 2, 4]
	var targets: Array = [int(starter_targets[seed_val % starter_targets.size()])]
	var tries := 0
	while targets.size() < 4 and tries < 40:
		var ti: int = int(ORDER_ALL_TARGETS[(seed_val + tries * 3 + targets.size() * 5) % ORDER_ALL_TARGETS.size()])
		if not targets.has(ti):
			targets.append(ti)
		tries += 1
	var orders: Array = []
	for i in range(4):
		var ti2: int = int(targets[i % targets.size()])
		orders.append(_make_order(record, i, ti2, seed_val + i * 17))
	sim["ordersDate"] = d
	sim["orders"] = orders
	sim["reputation"] = int(sim.get("reputation", 0))
	if not sim.has("ordersCompleted"): sim["ordersCompleted"] = 0
	return true

static func order_matches(ind: Dictionary, req: Dictionary) -> bool:
	if not bool(ind.get("alive", true)):
		return false
	if str(ind.get("stage", "")) != str(req.get("stage", "adult")):
		return false
	var sex: String = str(req.get("sex", ""))
	if not sex.is_empty() and str(ind.get("sex", "F")) != sex:
		return false
	if float(ind.get("health", 1.0)) < float(req.get("min_health", 0.0)):
		return false
	var tr := traits_from_loci(individual_loci(ind))
	for key in ["color", "pattern", "tail", "dorsal", "body"]:
		if req.has(key) and str(tr.get(key, "")) != str(req[key]):
			return false
	return true

static func order_matches_count(record: Dictionary, order: Dictionary) -> int:
	var n := 0
	for ind in record.get("individuals", []):
		if ind is Dictionary and order_matches(ind, order.get("req", {})):
			n += 1
	return n

static func deliver_order(record: Dictionary, order_index: int, ind_id: String) -> Dictionary:
	ensure_orders(record)
	var sim: Dictionary = record["sim"]
	var orders: Array = sim.get("orders", [])
	if order_index < 0 or order_index >= orders.size() or order_index >= order_slots(record):
		return {"ok": false, "reason": "Order slot is locked or invalid."}
	var order: Dictionary = orders[order_index]
	var need: int = int((order.get("req", {}) as Dictionary).get("count", 1))
	if bool(order.get("delivered", false)) or int(order.get("delivered_count", 0)) >= need:
		return {"ok": false, "reason": "Order already delivered."}
	var ind := {}
	for it in record.get("individuals", []):
		if it is Dictionary and str(it.get("id", "")) == ind_id:
			ind = it
			break
	if ind.is_empty() or not order_matches(ind, order.get("req", {})):
		return {"ok": false, "reason": "This fish does not match the customer's requirement."}
	ind["alive"] = false
	ind["delivered"] = true
	order["delivered_count"] = int(order.get("delivered_count", 0)) + 1
	order["delivered"] = int(order["delivered_count"]) >= need
	var rc: int = int(order.get("reward_coins", 50))
	var rr: int = int(order.get("reward_rep", 15))
	sim["coins"] = int(sim.get("coins", 0)) + rc
	sim["reputation"] = int(sim.get("reputation", 0)) + rr
	sim["ordersCompleted"] = int(sim.get("ordersCompleted", 0)) + 1
	bump_stat(record, "delivered", 1)
	journal_add(record, "Delivered %s to %s (+%d coins, +%d rep)" % [str(ind.get("name", "fish")), str(order.get("customer", "customer")), rc, rr])
	var bonus_orn: String = ""
	var bonus_extra: int = 0
	if bool(order.get("delivered", false)):
		var bo: String = str(order.get("bonus_ornament", ""))
		if TSData.ORNAMENTS.has(bo):
			if not owns_ornament(record, bo):
				var owned: Array = sim.get("ownedOrnaments", []) if sim.get("ownedOrnaments", null) is Array else []
				owned.append(bo)
				sim["ownedOrnaments"] = owned
				bonus_orn = bo
				journal_add(record, "Customer gift: %s ornament unlocked" % str(TSData.ORNAMENTS[bo]["label"]))
			else:
				bonus_extra = 35
				sim["coins"] = int(sim.get("coins", 0)) + bonus_extra
				journal_add(record, "Customer thank-you: +35 coins (ornament already owned)")
	return {"ok": true, "coins": int(sim["coins"]), "reputation": int(sim["reputation"]), "reward_coins": rc, "reward_rep": rr, "customer": str(order.get("customer", "customer")), "name": str(ind.get("name", "fish")), "bonus_ornament": bonus_orn, "bonus_ornament_label": str(TSData.ORNAMENTS[bonus_orn]["label"]) if TSData.ORNAMENTS.has(bonus_orn) else "", "bonus_extra_coins": bonus_extra, "all_done": order_matches_count(record, order) >= 0 and _unlocked_orders_all_done(record)}

static func _unlocked_orders_all_done(record: Dictionary) -> bool:
	var orders: Array = record["sim"].get("orders", [])
	var slots: int = order_slots(record)
	for i in range(mini(slots, orders.size())):
		if not bool((orders[i] as Dictionary).get("delivered", false)):
			return false
	return true

static func _log_health(sim: Dictionary, text: String, day: float = 0.0) -> void:
	var log: Array = sim.get("healthLog", []) if sim.get("healthLog", null) is Array else []
	log.append({"day": day, "text": text})
	if log.size() > 30:
		log = log.slice(log.size() - 30)
	sim["healthLog"] = log

static func treat_fish(record: Dictionary, ind_id: String) -> Dictionary:
	var ind := {}
	for it in record.get("individuals", []):
		if it is Dictionary and str(it.get("id", "")) == ind_id:
			ind = it
			break
	if ind.is_empty() or not bool(ind.get("alive", true)):
		return {"ok": false, "reason": "Fish not found."}
	var cond: String = str(ind.get("condition", ""))
	if not DISEASES.has(cond):
		return {"ok": false, "reason": "This fish is not sick."}
	if float(ind.get("treatment_days", 0.0)) > 0.0:
		return {"ok": false, "reason": "Already being treated (%.1f days left)." % float(ind.get("treatment_days", 0.0))}
	var sim: Dictionary = record["sim"]
	var tcost: int = discounted_cost(record, TREATMENT_COST)
	if int(sim.get("coins", 0)) < tcost:
		return {"ok": false, "reason": "Need %d care coins for medicine." % tcost}
	sim["coins"] = int(sim.get("coins", 0)) - tcost
	var dinfo: Dictionary = DISEASES[cond]
	ind["treatment_days"] = float(dinfo.get("treat_days", 2.0))
	ind["disease_days"] = float(ind.get("disease_days", 0.0))
	_log_health(sim, "treated %s for %s" % [str(ind.get("name", "fish")), str(dinfo["label"])], float(record.get("simTimeHours", 0.0)) / 24.0)
	bump_stat(record, "treatments")
	journal_add(record, "Treated %s for %s" % [str(ind.get("name", "fish")), str(dinfo["label"])])
	return {"ok": true, "coins": int(sim["coins"]), "cost": tcost, "days": float(ind["treatment_days"]), "label": str(dinfo["label"])}

static func ensure_daily_missions(record: Dictionary, date: String = "") -> bool:
	var d: String = date if not date.is_empty() else daily_date()
	var sim: Dictionary = record["sim"]
	if str(sim.get("dailyDate", "")) == d and sim.get("dailyMissions", null) is Array and not (sim["dailyMissions"] as Array).is_empty():
		return false
	var h: int = int(absf(float(hash(d))))
	var extras := ["dose", "add", "birth"]
	var pick: String = extras[h % extras.size()]
	var missions: Array = [
		{"id": "feed", "key": "feed", "label": "Feed the fish twice", "target": 2, "reward": 15, "claimed": false},
		{"id": "water", "key": "water", "label": "Change water once", "target": 1, "reward": 20, "claimed": false}
	]
	if pick == "dose":
		missions.append({"id": "dose", "key": "dose", "label": "Dose fertilizer or root tabs once", "target": 1, "reward": 12, "claimed": false})
	elif pick == "add":
		missions.append({"id": "add", "key": "add", "label": "Add one new fish", "target": 1, "reward": 18, "claimed": false})
	else:
		missions.append({"id": "birth", "key": "birth", "label": "Welcome a newborn fry", "target": 1, "reward": 30, "claimed": false})
	sim["dailyDate"] = d
	sim["dailyMissions"] = missions
	sim["dailyProgress"] = {}
	sim["dailyBonusClaimed"] = false
	if not sim.has("coins"): sim["coins"] = 0
	if not sim.has("careStreak"): sim["careStreak"] = 0
	if not sim.has("lastClaimDayNum"): sim["lastClaimDayNum"] = -999
	return true

static func daily_progress(record: Dictionary, key: String, amount: int = 1, date: String = "") -> void:
	ensure_daily_missions(record, date)
	var prog: Dictionary = record["sim"].get("dailyProgress", {}) if record["sim"].get("dailyProgress", null) is Dictionary else {}
	prog[key] = int(prog.get(key, 0)) + amount
	record["sim"]["dailyProgress"] = prog

static func daily_claim(record: Dictionary, index: int, date: String = "") -> Dictionary:
	ensure_daily_missions(record, date)
	var sim: Dictionary = record["sim"]
	var ms: Array = sim.get("dailyMissions", [])
	if index < 0 or index >= ms.size():
		return {"ok": false, "reason": "Invalid mission"}
	var m: Dictionary = ms[index]
	if bool(m.get("claimed", false)):
		return {"ok": false, "reason": "Already claimed"}
	var prog: Dictionary = sim.get("dailyProgress", {})
	if int(prog.get(str(m.get("key", "")), 0)) < int(m.get("target", 1)):
		return {"ok": false, "reason": "Mission not complete yet"}
	m["claimed"] = true
	var reward: int = int(m.get("reward", 10))
	var bonus := 0
	var streak_bonus := 0
	var d: String = date if not date.is_empty() else str(sim.get("dailyDate", daily_date()))
	var day_num: int = int(floor(Time.get_unix_time_from_datetime_string(d + "T12:00:00") / 86400.0))
	var last_num: int = int(sim.get("lastClaimDayNum", -999))
	if last_num != day_num:
		var streak: int = int(sim.get("careStreak", 0))
		streak = streak + 1 if last_num == day_num - 1 else 1
		sim["careStreak"] = streak
		sim["lastClaimDayNum"] = day_num
		streak_bonus = mini(streak * 2, 20)
		sim["coins"] = int(sim.get("coins", 0)) + streak_bonus
	var all_claimed := true
	for mm in ms:
		if not bool(mm.get("claimed", false)):
			all_claimed = false
	if all_claimed and not bool(sim.get("dailyBonusClaimed", false)):
		sim["dailyBonusClaimed"] = true
		bonus = 20
	sim["coins"] = int(sim.get("coins", 0)) + reward + bonus
	bump_stat(record, "daily_claims")
	journal_add(record, "Daily mission claimed: %s (+%d coins)" % [str(m.get("label", "mission")), reward + bonus])
	return {"ok": true, "reward": reward, "bonus": bonus, "streak_bonus": streak_bonus, "coins": int(sim.get("coins", 0)), "streak": int(sim.get("careStreak", 0))}

static func buy_shop_item(record: Dictionary, item_id: String) -> Dictionary:
	if not SHOP_ITEMS.has(item_id):
		return {"ok": false, "reason": "Unknown item"}
	var sim: Dictionary = record["sim"]
	var cost: int = discounted_cost(record, int(SHOP_ITEMS[item_id]["cost"]))
	if int(sim.get("coins", 0)) < cost:
		return {"ok": false, "reason": "Not enough care coins"}
	sim["coins"] = int(sim.get("coins", 0)) - cost
	if item_id == "polish":
		sim["nh3"] = float(sim.get("nh3", 0.0)) * 0.6
		sim["no2"] = float(sim.get("no2", 0.0)) * 0.6
		sim["no3"] = float(sim.get("no3", 0.0)) * 0.7
		sim["o2"] = minf(9.2, float(sim.get("o2", 7.5)) + 0.6)
	elif item_id == "tonic":
		for ind in record.get("individuals", []):
			if ind is Dictionary and bool(ind.get("alive", true)):
				ind["health"] = minf(1.0, float(ind.get("health", 1.0)) + 0.10)
	elif item_id == "colorboost":
		for ind in record.get("individuals", []):
			if ind is Dictionary and bool(ind.get("alive", true)):
				ind["color_boost"] = clampf(float(ind.get("color_boost", 0.0)) + 0.05, 0.0, 1.0)
				ind["growth_boost"] = clampf(float(ind.get("growth_boost", 0.0)) + 0.05, 0.0, 1.0)
	journal_add(record, "Bought shop item: %s" % str(SHOP_ITEMS[item_id]["label"]))
	return {"ok": true, "coins": int(sim["coins"]), "cost": cost}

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
