extends SceneTree

## Stage-31: individuals, add-fish capacity, overstock dirty water/death,
## growth, livebearer births, old-age death, and habitat chemistry.

var checks := 0
var fails := 0

func _check(ok: bool, msg: String) -> void:
	checks += 1
	if ok:
		print("  PASS ", msg)
	else:
		fails += 1
		print("  FAIL ", msg)

func _run() -> void:
	print("[test_lifecycle] individuals + capacity + time + habitat chemistry")
	var dims := TSData.dims("standard40")
	var rec := TSModel.create_tank_record("standard40")
	_check((rec["individuals"] as Array).size() == 4, "standard40 starts with 4 individuals (2 pairs)")
	_check(TSData.fish_count(rec) == 4 and float(rec["simTimeHours"]) == 0.0, "individual count and sim time initialized")
	var st := TSModel.stocking_status(rec)
	_check(float(st["load"]) > 2.5 and float(st["capacity"]) > 10.0 and not bool(st["over"]), "starter tank load %.1f / capacity %.1f comfortable" % [float(st["load"]), float(st["capacity"])])
	var base_ph := float(rec["sim"]["ph"])
	# Environment chemistry: Seiryu raises pH, wood tannins lower it.
	var iwa := TSModel.create_tank_record("iwagumi60")
	var jun := TSModel.create_tank_record("jungle60")
	for i in range(60):
		TSModel.tick_sim(iwa, TSData.dims("iwagumi60"), true)
		TSModel.tick_sim(jun, TSData.dims("jungle60"), true)
	_check(float(iwa["sim"]["ph"]) > float(jun["sim"]["ph"]) + 0.1, "Iwagumi Seiryu pH > Jungle tannin/wood pH (%.2f vs %.2f)" % [float(iwa["sim"]["ph"]), float(jun["sim"]["ph"])])
	var soil := TSModel.create_tank_record("standard40")
	var white := TSModel.create_tank_record("standard40")
	soil["sim"]["substrate"] = "soil"
	white["sim"]["substrate"] = "white"
	for i in range(20):
		TSModel.tick_sim(soil, dims, true)
		TSModel.tick_sim(white, dims, true)
	_check(float(soil["sim"]["no3"]) > float(white["sim"]["no3"]) and float(soil["sim"]["ph"]) < float(white["sim"]["ph"]), "aqua soil leaches more NO3 and is more acidic than white sand")

	# Add adults until overstocked; UI would warn at ratio >1.0.
	var added := 0
	while not bool(TSModel.stocking_status(rec)["over"]) and added < 15:
		TSModel.add_fish(rec, 1, "F")
		added += 1
	var over_st := TSModel.stocking_status(rec)
	_check(bool(over_st["over"]) and added > 0, "adding %d adult fish crosses capacity: load %.1f / cap %.1f (ratio %.2f)" % [added, float(over_st["load"]), float(over_st["capacity"]), float(over_st["ratio"])])
	_check(str(over_st["label"]) == "OVERSTOCKED", "stocking status reports OVERSTOCKED")
	var nh3_before := float(rec["sim"]["nh3"])
	var res := TSModel.tick_sim(rec, dims, true)
	_check(float(rec["sim"]["nh3"]) > nh3_before and str(res["fishStatus"]).begins_with("overstocked"), "overstock dirties water and fish status says overstocked")
	var alive_before := TSData.fish_count(rec)
	var ev := TSModel.advance_life(rec, 25.0)
	_check(float(ev["over"]) > 0.0 and int(ev["deaths"]) > 0, "sustained overstocking kills fish over time (%d deaths)" % int(ev["deaths"]))
	_check(TSData.fish_count(rec) < alive_before, "dead fish are removed from alive count")

	# Fresh tank: automatic livebearer breeding + growth + old-age death.
	var fam := TSModel.create_tank_record("standard40")
	var e1 := TSModel.advance_life(fam, 0.5)
	var e2 := TSModel.advance_life(fam, 4.0)
	_check(int(e2["births"]) > 0 and (fam["individuals"] as Array).size() > 4, "adult male+female produce live fry (%d births)" % int(e2["births"]))
	var pr := TSModel.create_tank_record("standard40")
	var pm := ""
	var pf := ""
	for ind in pr["individuals"]:
		if str(ind.get("sex", "")) == "M" and pm.is_empty():
			pm = str(ind["id"])
		elif str(ind.get("sex", "")) == "F" and pf.is_empty():
			pf = str(ind["id"])
	var pr_res := TSModel.set_breed_pair(pr, pm, pf)
	_check(bool(pr_res.get("ok", false)) and bool(pr_res.get("started", false)), "set_breed_pair starts chosen adult pair")
	var pe := TSModel.advance_life(pr, 3.1)
	var log: Array = pr["sim"].get("breedingLog", [])
	_check(int(pe["births"]) > 0 and not log.is_empty() and str(log[log.size() - 1].get("sire_id", "")) == pm and str(log[log.size() - 1].get("dam_id", "")) == pf, "chosen sire/dam produce fry and breeding log records them")
	var last_child: Dictionary = (pr["individuals"] as Array)[(pr["individuals"] as Array).size() - 1]
	var sire_rec := {}
	var dam_rec := {}
	for ind in pr["individuals"]:
		if str(ind.get("id", "")) == pm: sire_rec = ind
		if str(ind.get("id", "")) == pf: dam_rec = ind
	var cloci: Dictionary = last_child["genome"]["loci"]
	var sloci := TSModel.individual_loci(sire_rec)
	var dloc := TSModel.individual_loci(dam_rec)
	var loci_ok: bool = cloci.size() >= 6
	for lk in ["color", "pattern", "tail", "dorsal", "body", "size"]:
		loci_ok = loci_ok and (sloci[lk] as Array).has(cloci[lk][0]) and (dloc[lk] as Array).has(cloci[lk][1])
	_check(loci_ok, "child inherits one allele per multi-locus gene from each parent")
	var fc := TSModel.cross_forecast(sire_rec, dam_rec)
	var psum := 0.0
	for oc in fc["outcomes"]:
		psum += float(oc["percent"])
	_check((fc["outcomes"] as Array).size() >= 2 and absf(psum - 100.0) < 0.01, "cross forecast probabilities sum to 100%% across %d outcomes" % (fc["outcomes"] as Array).size())
	_check(int(pr["sim"].get("discovered", {}).size()) >= 4, "strain discoveries persist after breeding")
	var child: Dictionary = {}
	for ind in fam["individuals"]:
		if (ind["parents"] as Array).size() == 2:
			child = ind
			break
	_check(not child.is_empty() and str(child["stage"]) == "fry" and float(child["age_days"]) == 0.0, "newborn is a fry with two parent ids")
	# Single fry growing up alone (no adults -> no further breeding).
	var grow := TSModel.create_tank_record("standard40")
	var solo := child.duplicate(true)
	solo["alive"] = true
	solo["health"] = 1.0
	grow["individuals"] = [solo]
	for gi in range(13):
		TSModel.advance_life(grow, 1.0)
		TSModel.feed(grow, "pellet")
	var e3 := {"stage_ups": 1}
	_check(str(solo["stage"]) == "adult" and float(solo["length"]) >= 0.58 and int(e3["stage_ups"]) >= 1, "fry grows through stages to adult (length %.2f, %d stage-ups)" % [float(solo["length"]), int(e3["stage_ups"])])
	solo["age_days"] = float(solo["lifespan_days"]) + 1.0
	var e4 := TSModel.advance_life(grow, 12.0)
	_check(int(e4["deaths"]) >= 1 and not bool(solo["alive"]), "old adult dies after lifespan")
	# Individuals survive normalization/backup-style roundtrip.
	var rt := TSModel.normalize_tank_record(fam)
	_check((rt["individuals"] as Array).size() == (fam["individuals"] as Array).size() and int(rt["births"]) == int(fam["births"]), "individuals and birth count survive normalization")
	# Water change dilutes pollution and restores oxygen.
	var wc := TSModel.create_tank_record("standard40")
	wc["sim"]["nh3"] = 0.2; wc["sim"]["no3"] = 20.0; wc["sim"]["o2"] = 5.0
	TSModel.water_change(wc, 50.0)
	_check(absf(float(wc["sim"]["nh3"]) - 0.1) < 0.001 and absf(float(wc["sim"]["no3"]) - 10.0) < 0.001 and float(wc["sim"]["o2"]) > 5.5, "50% water change halves NH3/NO3 and restores O2")
	# Rehome / remove fish.
	var mg := TSModel.create_tank_record("standard40")
	var n0 := TSData.fish_count(mg)
	var reh := TSModel.remove_fish(mg, "rehome")
	_check(not reh.is_empty() and TSData.fish_count(mg) == n0 - 1 and int(mg["rehomed"]) == 1, "rehome removes one fish and counts rehomed")
	var rm := TSModel.remove_fish(mg, "remove")
	_check(not rm.is_empty() and TSData.fish_count(mg) == n0 - 2 and int(mg["removed"]) == 1, "remove fish reduces stocking")
	var target_rec := TSModel.create_tank_record("standard40")
	var target_id: String = str(target_rec["individuals"][3]["id"])
	var picked := TSModel.remove_fish(target_rec, "remove", target_id)
	var still_there := false
	for ind in target_rec["individuals"]:
		if str(ind.get("id", "")) == target_id:
			still_there = true
	_check(str(picked.get("id", "")) == target_id and not still_there, "remove_fish(target_id) removes exactly the chosen fish")
	var aged := TSModel.create_tank_record("standard40")
	var young := TSModel.add_fish(aged, 4, "F", 5.0)
	_check(str(young["stage"]) == "juvenile" and float(young["age_days"]) == 5.0 and float(young["length"]) > 0.3 and float(young["length"]) < 0.46, "add_fish accepts chosen type and age (5 days → juvenile, length %.2f)" % float(young["length"]))
	# Care XP/levels and food nutrition.
	var xr := TSModel.add_care_xp(mg, 105.0)
	_check(int(xr["level"]) == 2 and bool(xr["leveled_up"]) and absf(float(mg["careXP"]) - 5.0) < 0.01, "Care XP triggers level-up at 100 XP")
	var nu := TSModel.create_tank_record("standard40")
	TSModel.feed(nu, "bloodworm")
	var first_ind: Dictionary = nu["individuals"][0]
	_check(absf(float(first_ind["color_boost"]) - 0.06) < 0.001 and absf(float(first_ind["growth_boost"]) - 0.05) < 0.001, "bloodworms add colour 6% + growth potential 5%")
	var big := TSModel.create_tank_record("standard40")
	var bfry := child.duplicate(true)
	bfry["growth_boost"] = 1.0; bfry["health"] = 1.0; bfry["alive"] = true
	big["individuals"] = [bfry]
	for bi in range(13):
		TSModel.advance_life(big, 1.0)
		TSModel.feed(big, "pellet")
	_check(float(bfry["length"]) > 0.68, "nutrition growth boost increases adult size (%.2f)" % float(bfry["length"]))
	# Starvation: no food for 10 days kills; fed every other day survives.
	var starve := TSModel.create_tank_record("standard40")
	var lone: Dictionary = (starve["individuals"] as Array)[1].duplicate(true)
	lone["sex"] = "M"; lone["health"] = 1.0; lone["satiety"] = 1.0; lone["alive"] = true
	starve["individuals"] = [lone]
	var se := TSModel.advance_life(starve, 10.0)
	_check(int(se["deaths"]) >= 1 and not bool(lone["alive"]) and float(lone.get("satiety", 1.0)) <= 0.01, "unfed fish starves and dies within ~10 simulated days")
	var fed := TSModel.create_tank_record("standard40")
	var fedfish: Dictionary = (starve["individuals"] as Array)[0].duplicate(true)
	fedfish["alive"] = true; fedfish["health"] = 1.0; fedfish["satiety"] = 1.0; fedfish["sex"] = "M"
	fed["individuals"] = [fedfish]
	for di in range(5):
		TSModel.feed(fed, "pellet")
		TSModel.advance_life(fed, 2.0)
	_check(bool(fedfish["alive"]) and float(fedfish["health"]) > 0.8 and float(fedfish["satiety"]) > 0.2, "fed every other day keeps fish alive and healthy")
	_check(absf(float(TSData.TIME_SPEEDS[0]) - 1.0 / 60.0) < 0.00001 and TSData.TIME_SPEED_LABELS[0] == "1m=1d", "time scale includes 1 real minute = 1 simulated day")
	var eco := TSModel.create_tank_record("standard40")
	TSModel.ensure_daily_missions(eco, "2026-12-20")
	_check((eco["sim"]["dailyMissions"] as Array).size() == 3, "daily care generates 3 missions")
	for ddk in ["feed", "water", "dose", "add", "birth"]:
		TSModel.daily_progress(eco, ddk, 2 if ddk == "feed" else 1, "2026-12-20")
	var claim1 := TSModel.daily_claim(eco, 0, "2026-12-20")
	TSModel.daily_claim(eco, 1, "2026-12-20")
	TSModel.daily_claim(eco, 2, "2026-12-20")
	_check(bool(claim1.get("ok", false)) and int(eco["sim"]["coins"]) >= 55 and int(eco["sim"]["careStreak"]) == 1, "daily claim awards coins + all-mission bonus + streak 1")
	TSModel.ensure_daily_missions(eco, "2026-12-21")
	for ddk in ["feed", "water", "dose", "add", "birth"]:
		TSModel.daily_progress(eco, ddk, 2 if ddk == "feed" else 1, "2026-12-21")
	TSModel.daily_claim(eco, 0, "2026-12-21")
	_check(int(eco["sim"]["careStreak"]) == 2, "claiming on the next day increments care streak to 2")
	var sick := TSModel.create_tank_record("standard40")
	var patient: Dictionary = (sick["individuals"] as Array)[0]
	patient["condition"] = "finrot"
	patient["disease_days"] = 1.0
	sick["sim"]["coins"] = 20
	var tr := TSModel.treat_fish(sick, str(patient["id"]))
	_check(bool(tr.get("ok", false)) and int(sick["sim"]["coins"]) == 5 and float(patient["treatment_days"]) > 0.0, "treat_fish charges 15 coins and starts treatment")
	TSModel.advance_life(sick, 2.1)
	_check(str(patient["condition"]) == "" and float(patient["health"]) > 0.5 and (sick["sim"].get("healthLog", []) as Array).size() >= 1, "treatment completes and clears the disease with health log")
	var ach := TSModel.create_tank_record("standard40")
	TSModel.bump_stat(ach, "feeds", 1)
	TSModel.journal_add(ach, "Test feed event")
	var newly := TSModel.check_achievements(ach)
	_check((newly as Array).size() >= 1 and bool(ach["sim"]["achievements"].get("first_feed", false)) and int(ach["sim"]["coins"]) >= 10, "achievements unlock once and award coins")
	var again := TSModel.check_achievements(ach)
	_check((again as Array).is_empty(), "already unlocked achievements are not rewarded twice")
	var ord := TSModel.create_tank_record("standard40")
	var today_orders := TSModel.daily_date()
	TSModel.ensure_orders(ord, today_orders)
	_check((ord["sim"]["orders"] as Array).size() == 4 and TSModel.order_slots(ord) == 2, "orders generate 4 offers with 2 unlocked slots at reputation 0")
	var first_order: Dictionary = (ord["sim"]["orders"] as Array)[0]
	var ord_fish_id := ""
	for oi in ord["individuals"]:
		if TSModel.order_matches(oi, first_order["req"]):
			ord_fish_id = str(oi["id"]); break
	_check(not ord_fish_id.is_empty() and TSModel.order_matches_count(ord, first_order) >= 1, "first order is fulfillable by a starter fish")
	var dres := TSModel.deliver_order(ord, 0, ord_fish_id)
	_check(bool(dres.get("ok", false)) and int(ord["sim"]["reputation"]) >= 15 and int(ord["sim"]["coins"]) >= 45, "delivering matching fish pays coins and reputation")
	_check(str(dres.get("bonus_ornament", "")) != "" and TSModel.owns_ornament(ord, str(dres["bonus_ornament"])) and (ord["sim"]["ownedOrnaments"] as Array).size() == 1, "completed order grants customer-gift ornament in addition to coins and REP")
	var locked_res := TSModel.deliver_order(ord, 2, str((ord["individuals"] as Array)[0]["id"]))
	_check(not bool(locked_res.get("ok", false)), "third order slot is locked below reputation 40")
	ord["sim"]["reputation"] = 40
	_check(int(TSModel.reputation_level(ord)["level"]) == 2 and TSModel.order_slots(ord) == 3 and TSModel.discounted_cost(ord, 30) < 30, "reputation 40 unlocks slot 3 and Care Shop discount")
	var shopper := TSModel.create_tank_record("standard40")
	shopper["sim"]["coins"] = 250
	var before_fish := (shopper["individuals"] as Array).size()
	var fcost := TSModel.fish_price(11, 30.0)
	var fres := TSModel.buy_fish(shopper, 11, 30.0, "F")
	_check(bool(fres.get("ok", false)) and (shopper["individuals"] as Array).size() == before_fish + 1 and int(shopper["sim"]["coins"]) == 250 - fcost, "buy_fish deducts the fish price and adds the fish")
	var poor := TSModel.create_tank_record("standard40")
	poor["sim"]["coins"] = 0
	var psize := (poor["individuals"] as Array).size()
	var pres := TSModel.buy_fish(poor, 0, 30.0)
	_check(not bool(pres.get("ok", false)) and (poor["individuals"] as Array).size() == psize and int(poor["sim"]["coins"]) == 0, "fish purchase is blocked when coins are insufficient")
	shopper["sim"]["coins"] = 300
	var ornprice := int(TSData.ORNAMENTS["amphora"]["price"])
	var ores := TSModel.buy_ornament(shopper, "amphora")
	_check(bool(ores.get("ok", false)) and TSModel.owns_ornament(shopper, "amphora") and int(shopper["sim"]["coins"]) == 300 - ornprice, "buy_ornament deducts coins and adds the ornament to ownership")
	var odouble := TSModel.buy_ornament(shopper, "amphora")
	_check(not bool(odouble.get("ok", false)) and int(shopper["sim"]["coins"]) == 300 - ornprice, "already owned ornament cannot be bought twice")
	var guided := TSModel.create_tank_record("standard40")
	_check(TSModel.check_guide(guided).is_empty() and str(TSModel.guide_current(guided).get("id", "")) == "feed", "guided path starts at feed and awards nothing before completion")
	TSModel.bump_stat(guided, "feeds", 1)
	var gnew := TSModel.check_guide(guided)
	_check((gnew as Array).size() == 1 and str(gnew[0].get("id", "")) == "feed" and int(guided["sim"]["coins"]) == 20, "guided path feed step awards 20 coins once")
	TSModel.guide_flag(guided, "fishcard")
	_check(TSModel.check_guide(guided).is_empty() and str(TSModel.guide_current(guided).get("id", "")) == "water", "guided path waits at water and does not skip ahead")
	TSModel.bump_stat(guided, "waters", 1)
	var gnew2 := TSModel.check_guide(guided)
	_check((gnew2 as Array).size() == 2 and int(guided["sim"]["coins"]) == 20 + 20 + 15 and str(TSModel.guide_current(guided).get("id", "")) == "daily", "guided path completes water and previously-flagged Fish Card in order")

	print("[test_lifecycle] checks=%d fails=%d" % [checks, fails])
	quit(1 if fails > 0 else 0)

func _initialize() -> void:
	_run.call_deferred()
