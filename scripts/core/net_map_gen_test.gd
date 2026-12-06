class_name NetMapGenTest
extends RefCounted





















const MAP_TOWNS: = preload("res://scripts/ui/campaign_map_towns.gd")





static func seen(game: Node) -> Dictionary:
	var rows: MapGen.Settings = MapGen.active
	var out: = {"code": rows.code() if rows != null else "", "half": 0.0, "places": 0, "roads": 0, "front": "", 
		"look": "%.2f/%s/%s/%s/%s" % [NightLight.hour_now, "village" if VillageDress.photoreal() else "old", 
			"natural" if bool(preload("res://scripts/world/map_gen_look.gd").city_natural()) or SovietCity.on else "grid", 
			"east" if bool(preload("res://scripts/world/real_east.gd").on) else "-", 
			"autumn" if bool(preload("res://scripts/world/real_autumn.gd").on) else "-"]}
	var ar = game.get("arena")
	if ar != null:
		out.half = snappedf(float(ar.half), 0.1)
	var c = game.get("campaign")
	if c != null and c.get("front") != null and c.front != null and c.front.nature != null:
		var v: = PackedFloat32Array()
		for t in c.front.nature.towns:
			v.append(snappedf((t.centre as Vector2).x, 0.1))
			v.append(snappedf((t.centre as Vector2).y, 0.1))
			v.append(1.0 if bool(t.get("city", false)) else 0.0)
			v.append(1.0 if bool(t.get("industrial", false)) else 0.0)
		for r in c.front.roads:
			v.append(float((r as PackedVector2Array).size()))
		out.places = (c.front.nature.towns as Array).size()
		out.roads = (c.front.roads as Array).size()
		out.front = "%x" % hash(v)
	return out





static func zones_seen(game: Node) -> Dictionary:
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c) or not (c.get("snap") is Dictionary):
		return {}
	var v: Dictionary = FrontZones.view(c.snap)
	var list: Array = v.get("list", [])
	if list.is_empty():
		return {}
	var letters: = ""
	var names: = PackedStringArray()
	for z in list:
		letters += String(z.letter)
		names.append(String(z.name))
	var towns: Array = (c.snap.get("towns", {}) as Dictionary).get("towns", [])
	var ringed: = 0
	for t in towns:
		if not MAP_TOWNS.zone_of(c.snap, int(t.sector)).is_empty():
			ringed += 1
	var sn = game.get("supply")
	return {"n": list.size(), "limit": int(v.get("limit", 0)), "letters": letters, "names": "%x" % hash(names), 
		"cap": int(sn.base_cap()) if sn != null and is_instance_valid(sn) else -1, "towns": towns.size(), "ringed": ringed}



static func report(game: Node, r: Dictionary) -> void :
	if not Net.is_client() or MapGen.active == null:
		return
	r["mapgen"] = seen(game)
	var zs: = zones_seen(game)
	if not zs.is_empty():
		r["genzones"] = zs



static func finish(last: Dictionary, game: Node) -> int:
	var j: Dictionary = last.get("mapgen", {})
	if MapGen.active == null and String(j.get("code", "")) == "":
		return 0
	var h: = seen(game)
	var same: = String(h.code) != "" and String(j.get("code", "")) == String(h.code)\
	and is_equal_approx(float(j.get("half", -1.0)), float(h.half))\
	and int(j.get("places", -1)) == int(h.places) and int(j.get("roads", -1)) == int(h.roads)\
	and String(j.get("front", "?")) == String(h.front)
	var war: = String(h.front) != ""
	print("[nettest] %s  MAP GENERATOR: the joiner laid the host's map, off its code: %s, %.0f m across%s (the host's %s, %.0f m%s)" % [
		"PASS" if same else "FAIL", 
		String(j.get("code", "")) if String(j.get("code", "")) != "" else "no code", float(j.get("half", 0.0)) * 2.0, 
		(", %d places and %d roads, front %s" % [int(j.get("places", 0)), int(j.get("roads", 0)), String(j.get("front", ""))]) if war else "", 
		String(h.code) if String(h.code) != "" else "no code", float(h.half) * 2.0, 
		(", %d places and %d roads, front %s" % [int(h.places), int(h.roads), String(h.front)]) if war else ""])
	var fails: = 0 if same else 1

	var look_same: = String(j.get("look", "?")) == String(h.look)
	print("[nettest] %s  MAP GENERATOR: the joiner lit and built the host's look: %s (the host's %s; hour/towns/city/snow/autumn)" % [
		"PASS" if look_same else "FAIL", String(j.get("look", "none")), String(h.look)])
	fails += 0 if look_same else 1

	var hz: = zones_seen(game)
	var jz: Dictionary = last.get("genzones", {})
	if MapGen.active != null and not CityAssault.on and ( not hz.is_empty() or not jz.is_empty()):
		var zsame: bool = not hz.is_empty() and int(jz.get("n", -1)) == int(hz.n) and int(jz.get("limit", -1)) == int(hz.limit)\
		and String(jz.get("letters", "")) == String(hz.letters) and String(jz.get("names", "")) == String(hz.names)\
		and int(jz.get("cap", -1)) == int(hz.limit) + 1 and int(jz.get("towns", -1)) == int(hz.n)\
		and ( not MAP_TOWNS.one_ring_on or int(jz.get("ringed", -1)) == int(hz.n))\
		and int(hz.limit) == FrontZones.limit_of(int(hz.n))
		print("[nettest] %s  THE GENERATOR'S ZONES: the joiner has the host's zones: %d lettered %s, %d forward bases a side, its base card counts against %d, %d of %d towns drawn as their zone (the host's %d lettered %s, %d a side)" % [
			"PASS" if zsame else "FAIL", int(jz.get("n", 0)), String(jz.get("letters", "")), int(jz.get("limit", 0)), 
			int(jz.get("cap", 0)), int(jz.get("ringed", 0)), int(jz.get("towns", 0)), 
			int(hz.get("n", 0)), String(hz.get("letters", "")), int(hz.get("limit", 0))])
		fails += 0 if zsame else 1
	return fails
