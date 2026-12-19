extends SceneTree

## Stage-6 hybrid per-fin-type motion profiles: tail/dorsal/pectoral species
## kinds get distinct flex/lag multipliers while sharing the same swim loop.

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


func _flex(m, node_name: String) -> float:
	var mi := m.get_molly_node(node_name) as MeshInstance3D
	if mi == null or mi.material_override == null:
		return -999.0
	return float((mi.material_override as ShaderMaterial).get_shader_parameter("uFinFlex"))


func _run() -> void:
	print("[test_hybrid_fin_flex] per-fin-type motion profiles")
	var Cases = load("res://tools/molly_cases.gd")
	var base: Dictionary = Cases.cases()[16].duplicate(true)
	base["sex"] = "F"
	base["swim_amp"] = 0.0
	base["length_cm"] = 5.0
	var m = MollyHybridVisual.new()
	root.add_child(m)
	m.apply_recipe(base)
	await process_frame

	_check(float((m.get_molly_node("Body").material_override as ShaderMaterial).get_shader_parameter("uFinFlex")) == 1.0,
		"body material keeps neutral uFinFlex 1.0")

	var tail_expect := {"round": 0.80, "lyre": 1.04, "veil": 1.20, "butterfly": 1.32}
	var tail_nodes := {"round": "FinTailRound", "lyre": "FinTailLyre", "veil": "FinTailVeil", "butterfly": "FinTailButterfly"}
	var prev := 0.0
	for k in ["round", "lyre", "veil", "butterfly"]:
		var r: Dictionary = base.duplicate(true)
		r["fins"]["tail"] = k
		m.apply_recipe(r)
		await process_frame
		var got := _flex(m, tail_nodes[k])
		_check(is_equal_approx(got, float(tail_expect[k])), "tail %s uFinFlex = %.2f (got %.2f)" % [k, float(tail_expect[k]), got])
		_check(got > prev, "tail %s flex increases with fin softness" % k)
		prev = got

	var dorsal_expect := {"short": 0.74, "sail": 1.12, "veil": 1.30}
	var dorsal_nodes := {"short": "FinDorsalShort", "sail": "FinDorsalSail", "veil": "FinDorsalVeil"}
	prev = 0.0
	for k in ["short", "sail", "veil"]:
		var r: Dictionary = base.duplicate(true)
		r["fins"]["dorsal"] = k
		m.apply_recipe(r)
		await process_frame
		var got := _flex(m, dorsal_nodes[k])
		_check(is_equal_approx(got, float(dorsal_expect[k])), "dorsal %s uFinFlex = %.2f (got %.2f)" % [k, float(dorsal_expect[k]), got])
		_check(got > prev, "dorsal %s flex increases with fin size" % k)
		prev = got

	var pec_expect := {"normal": 0.90, "longfin": 1.06, "butterfly": 1.18}
	for k in ["normal", "longfin", "butterfly"]:
		var r: Dictionary = base.duplicate(true)
		r["fins"]["pectoral"] = k
		m.apply_recipe(r)
		await process_frame
		var got := _flex(m, "FinPectoralL")
		_check(is_equal_approx(got, float(pec_expect[k])), "pectoral %s uFinFlex = %.2f (got %.2f)" % [k, float(pec_expect[k]), got])
		_check(is_equal_approx(got, _flex(m, "FinPectoralR")), "pectoral %s L/R share uFinFlex" % k)

	# Unknown pectoral kind falls back to normal; unknown tail/dorsal fall back
	# to round/short nodes and their flex values.
	var bad: Dictionary = base.duplicate(true)
	bad["fins"]["tail"] = "bogus"
	bad["fins"]["dorsal"] = "bogus"
	bad["fins"]["pectoral"] = "bogus"
	m.apply_recipe(bad)
	await process_frame
	_check(is_equal_approx(_flex(m, "FinTailRound"), 0.80), "unknown tail falls back to round flex")
	_check(is_equal_approx(_flex(m, "FinDorsalShort"), 0.74), "unknown dorsal falls back to short flex")
	_check(is_equal_approx(_flex(m, "FinPectoralL"), 0.90), "unknown pectoral falls back to normal flex")

	# Swim loop must reach flex-bearing materials without overwriting uFinFlex.
	var rv: Dictionary = base.duplicate(true)
	rv["fins"]["tail"] = "veil"
	rv["fins"]["dorsal"] = "sail"
	m.apply_recipe(rv)
	await process_frame
	m.set_swim_loop(1.1, 0.9, 0.2)
	_check(is_equal_approx(_flex(m, "FinTailVeil"), 1.20), "set_swim_loop preserves tail flex")
	_check(is_equal_approx(_flex(m, "FinDorsalSail"), 1.12), "set_swim_loop preserves dorsal flex")
	_check(is_equal_approx(_flex(m, "FinAnalFemale"), 0.92), "anal role gets its flex profile")
	_check(is_equal_approx(_flex(m, "FinPelvic"), 0.84), "pelvic role gets its flex profile")

	# Kit switch must refresh anchors/flex without losing the tail profile.
	var rb: Dictionary = rv.duplicate(true)
	rb["body"]["balloon"] = 1.0
	m.apply_recipe(rb)
	await process_frame
	_check(m.get_active_kit_name() == "balloon", "balloon kit active after switch")
	_check(is_equal_approx(_flex(m, "FinTailVeil"), 1.20), "tail flex survives kit switch")

	print("[test_hybrid_fin_flex] checks=%d fails=%d" % [_checks, _fails])
	quit(0 if _fails == 0 else 1)
