class_name FrontStage
extends RefCounted

























const EAST_COUNTRY: = preload("res://scripts/world/east_country.gd")

static var front: CampaignFront = null
static var sector: = -1


static func apply(g, cfg: MatchConfig) -> void :
	var which: = ""
	var at: = ""
	var seed: = 4242
	var size: = 0
	var half: = CampaignFront.SECTOR * 0.5
	var as_what: = ""
	for a: String in UserArgs.args:
		if a.begins_with("--frontsector="):
			which = a.substr(14)
		elif a.begins_with("--frontstageas="):
			as_what = a.substr(15)
		elif a.begins_with("--frontstagehalf="):
			half = maxf(float(a.substr(17)), CampaignFront.SECTOR * 0.5)
		elif a.begins_with("--frontat="):
			at = a.substr(10)
		elif a.begins_with("--campaignseed="):
			seed = int(a.substr(15))
		elif a.begins_with("--campaignsize="):
			size = clampi(int(a.substr(15)), 0, CampaignFront.SIZE_GRID.size() - 1)
	if which == "" or cfg.mode == MatchConfig.Mode.CAMPAIGN:
		return
	stage(g, cfg, which, seed, size, half, as_what, at)





static func stage(g, cfg: MatchConfig, which: String, seed: int, size: int, half: float, 
		as_what: = "", at: = "") -> void :

	if which == "onemap":
		OneMapFront.on = true
		half = CampaignFront.SECTOR * 0.5 + OneMapFront.band()

		Autumn.on = bool(cfg.autumn)

		DesertMap.on = bool(cfg.desert_map)
		DesertRiver.on = DesertMap.on and bool(cfg.desert_river)
		if (Autumn.on or DesertMap.on) and not EAST_COUNTRY.country():
			FarmPlan.campaign_warp = Autumn.make_warp(seed, Vector2(OneMapFront.GRID, OneMapFront.GRID) * CampaignFront.SECTOR)


		elif EAST_COUNTRY.country():
			FarmPlan.campaign_warp = EAST_COUNTRY.make_warp(seed, Vector2(OneMapFront.GRID, OneMapFront.GRID) * CampaignFront.SECTOR)
	if front == null:
		front = CampaignFront.new()
		front.generate(seed, size)

		var bearing: = RandomNumberGenerator.new()
		bearing.seed = seed ^ 45986
		FarmPlan.campaign_angle = deg_to_rad(bearing.randf_range(-14.0, 14.0))
		if (Autumn.on or DesertMap.on) and not EAST_COUNTRY.country():
			FarmPlan.campaign_angle = Autumn.bearing_of(bearing)
		elif EAST_COUNTRY.country():
			FarmPlan.campaign_angle = EAST_COUNTRY.bearing_of(bearing)
		FarmPlan.campaign_seed = seed
		FarmPlan.campaign_nature = front.nature
		sector = _pick(which)
		if as_what != "" and sector >= 0:
			_stage_as(sector, as_what)
	var i: = sector
	if i < 0:
		push_error("[frontstage] no sector '%s' on this front" % which)
		return
	var sc: = front.sectors[i]
	FarmPlan.campaign_next_origin = sc.centre
	FarmPlan.campaign_next_runs = []
	cfg.layout = MatchConfig.Layout.TOWNS if front.is_town(i) else MatchConfig.Layout.FARMLAND
	cfg.farm_size = 0
	cfg.campaign_half = half
	cfg.map_seed = sc.seed
	Arena.next_plan = front.plan_for.bind(i, CampaignFront.Purpose.BATTLE, {}, [], half)


	var ins: = front.rivers_in(i)
	if not ins.is_empty():
		var ri: int = ins[0]
		var h: = half
		var course: = PackedVector2Array()
		for q in (front.rivers[ri].pts as PackedVector2Array):
			var l: = q - sc.centre
			if absf(l.x) < h + 140.0 and absf(l.y) < h + 90.0:
				course.append(l)
		if course.size() >= 2:
			WaterNet.next_course = course
			WaterNet.next_hw = float(front.rivers[ri].w)
			Arena.campaign_bridges = true
			var want: Array = []
			for b: Dictionary in front.bridges:
				if int(b.river) != ri:
					continue
				var l2: Vector2 = (b.at as Vector2) - sc.centre
				if absf(l2.x) < h - 30.0 and absf(l2.y) < h - 30.0:
					want.append(l2)
			Arena.next_bridges = want

	DesertRiverBattle.prepare(front, i)
	var nat: = front.nature
	var woods: Array = []
	if nat != null:
		for w in nat.woods_in(i):
			var l: = w.centre - sc.centre
			woods.append("(%.0f,%.0f)" % [l.x, l.y])
	print("[frontstage] sector %s (%d) of front %d %s: %s, density at its middle %.2f, woods at %s" % [sc.name, i, 
		seed, CampaignFront.SIZE_NAME[size], "a town, %s" % sc.town if front.is_town(i) else "farmland", 
		nat.density_at(sc.centre) if nat != null else -1.0, ", ".join(woods)])
	if at != "" and g != null:
		var p: = Vector2.ZERO
		if at == "wood" and nat != null and not nat.woods_in(i).is_empty():
			var best: FrontNature.Wood = nat.woods_in(i)[0]
			for w in nat.woods_in(i):
				if w.rect.get_area() > best.rect.get_area():
					best = w
			p = best.centre - sc.centre
		elif at.contains(","):
			var xz: = at.split(",")
			p = Vector2(float(xz[0]), float(xz[1]))
		g.set("_pending_at", Vector3(clampf(p.x, -260.0, 260.0), 0.0, clampf(p.y, -260.0, 260.0)))





static func _stage_as(i: int, what: String) -> void :
	var nat: = front.nature
	var sc: = front.sectors[i]
	if nat == null:
		return
	if what == "farm":
		sc.town = ""
		sc.city = false
		nat._town_of.erase(i)
		return
	if not nat._town_of.has(i):
		nat._town_of[i] = nat.towns.size()
		nat.towns.append({"sector": i, "centre": sc.centre, "name": "Stage", "radius": 84.0, "city": false})
		sc.town = "Stage"
	var t: Dictionary = nat.town_of(i)
	sc.city = what == "city"
	t["city"] = sc.city
	if sc.city:
		t["radius"] = CityPlan.radius_for(CampaignFront.SECTOR * 0.5)
		for k in ["size", "park", "blocks", "block_reach", "frontage", "point_clear", "orchards", "yard_trees", 
				"street_trees", "edge_trees"]:
			t.erase(k)
	elif front.gen >= 4:

		var rr: Array = nat.dials.get("town_r", [64.0, 50.0])
		var small: = what == "smalltown"
		FrontLighter.deal(nat)
		t["size"] = FrontLighter.SMALL if small else FrontLighter.BIG
		t["radius"] = float(rr[1 if small else 0])
		t["park"] = bool((nat.dials.get("town_parks", [true, false]) as Array)[1 if small else 0])
		if small:
			t["blocks"] = 1


static func _pick(which: String) -> int:
	var f: = front
	if which.contains(","):
		var cr: = which.split(",")
		return f.sector_index(int(cr[0]), int(cr[1]))
	match which:
		"onemap":
			return OneMapFront.centre_sector(f)
		"town":
			var t: = f.towns()
			return t[0] if not t.is_empty() else -1
		"city", "rivercity":

			for ci in f.cities():
				if which == "city" or not f.rivers_in(ci).is_empty():
					return ci
			return -1
		"dense", "sparse":
			var best: = -1
			var best_d: = -1.0 if which == "dense" else 2.0
			for sc in f.sectors:
				if f.is_town(sc.i) or not f.rivers_in(sc.i).is_empty() or f.nature == null:
					continue
				var d: = f.nature.density_at(sc.centre)
				if (which == "dense" and d > best_d) or (which == "sparse" and d < best_d):
					best_d = d
					best = sc.i
			return best
		"wood":
			if f.nature == null or f.nature.woods.is_empty():
				return -1
			var big: FrontNature.Wood = f.nature.woods[0]
			for w in f.nature.woods:
				if w.rect.get_area() > big.rect.get_area():
					big = w
			return f.sector_at(big.centre)
	for sc in f.sectors:
		if sc.name == which:
			return sc.i
	return -1
