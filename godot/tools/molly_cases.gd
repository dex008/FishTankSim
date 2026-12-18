extends RefCounted

## B1 test recipes. These are deliberately a small hand-authored "B1 recipe"
## (not the final v0.3 genetics recipe): they exercise the base kit, blend
## shapes, fin modules, eyes and shader before the genetics core exists.

static func _base_recipe() -> Dictionary:
	return {
		"stage": "adult",
		"sex": "F",
		"seed": 11,
		"body": {"balloon": 0.0, "gravid": 0.0},
		"fins": {
			"tail": "round", "dorsal": "short", "pectoral": "normal",
			"gonopodium": false, "tail_scale": 1.0, "dorsal_scale": 1.0, "pectoral_scale": 1.0,
		},
		"eye": {"iris": "dark"},
		"color": {
			"silver": 0.65, "melanin": true, "cover": 0.0, "pattern": "spots",
			"piebald": 0.0, "xantho": 0.0, "xantho_patchy": 0.0, "xantho_hue": 0.0,
			"blue": 0.0, "head_boost": 1.0, "maturity": 1.0, "saturation": 1.0,
			"gravid_spot": 0.0, "stress": 0.0,
		},
		"swim_amp": 0.0,
	}


static func _mk(name: String, stage: String, sex: String, color: Dictionary, opts: Dictionary = {}) -> Dictionary:
	var r := _base_recipe()
	r["name"] = name
	r["stage"] = stage
	r["sex"] = sex
	r["seed"] = int(opts.get("seed", 11))
	r["body"]["balloon"] = float(opts.get("balloon", 0.0))
	r["body"]["gravid"] = float(opts.get("gravid", 0.0))
	var fins: Dictionary = opts.get("fins", {})
	for k in fins:
		r["fins"][k] = fins[k]
	r["eye"]["iris"] = str(opts.get("iris", "dark"))
	for k in color:
		r["color"][k] = color[k]
	return r


static func cases() -> Array:
	return [
		_mk("normal F", "adult", "F", {"silver": 0.72}, {"seed": 11}),
		_mk("normal M", "adult", "M", {"silver": 0.72}, {"seed": 12, "fins": {"gonopodium": true}}),
		_mk("balloon F", "adult", "F", {"silver": 0.72}, {"seed": 13, "balloon": 1.0}),
		_mk("balloon M", "adult", "M", {"silver": 0.72}, {"seed": 14, "balloon": 1.0, "fins": {"gonopodium": true}}),
		_mk("fry", "fry", "F", {"silver": 0.55, "maturity": 0.0}, {"seed": 15}),
		_mk("juvenile", "juvenile", "F", {"silver": 0.60, "maturity": 0.35}, {"seed": 16}),
		_mk("subadult", "subadult", "F", {"silver": 0.68, "maturity": 0.80}, {"seed": 17}),
		_mk("veil + sail", "adult", "F", {"silver": 0.70, "xantho": 0.10}, {"seed": 18, "fins": {"tail": "veil", "dorsal": "sail"}}),
		_mk("butterfly + longfin", "adult", "F", {"silver": 0.66, "xantho": 0.18}, {"seed": 19, "fins": {"tail": "butterfly", "pectoral": "longfin"}}),
		_mk("gold", "adult", "F", {"silver": 0.42, "xantho": 0.90, "xantho_hue": 0.25}, {"seed": 20}),
		_mk("dalmatian", "adult", "F", {"silver": 0.78, "cover": 0.38, "pattern": "spots"}, {"seed": 21}),
		_mk("albino ruby", "adult", "F", {"silver": 0.35, "melanin": false, "cover": 0.0, "xantho": 0.35}, {"seed": 22, "iris": "ruby"}),
		_mk("blue electric", "adult", "F", {"silver": 0.85, "blue": 0.75, "melanin": false}, {"seed": 23}),
		_mk("platinum blue-eye", "adult", "F", {"silver": 1.0, "melanin": false}, {"seed": 24, "iris": "blue_diamond"}),
		_mk("calico", "adult", "F", {"silver": 0.55, "cover": 0.30, "piebald": 0.45, "xantho": 0.75, "xantho_patchy": 0.7, "xantho_hue": 0.35}, {"seed": 25}),
		_mk("black", "adult", "F", {"silver": 0.15, "cover": 0.95}, {"seed": 26}),
		_mk("lyre + sail", "adult", "F", {"silver": 0.70, "xantho": 0.10}, {"seed": 27, "fins": {"tail": "lyre", "dorsal": "sail"}}),
		_mk("gravid balloon", "adult", "F", {"silver": 0.72}, {"seed": 28, "balloon": 1.0, "gravid": 1.0}),
		_mk("amber eye", "adult", "F", {"silver": 0.90, "melanin": false}, {"seed": 29, "iris": "amber"}),
		_mk("zebra", "adult", "F", {"silver": 0.72, "cover": 0.50, "pattern": "bars", "xantho": 0.0}, {"seed": 30}),
	]
