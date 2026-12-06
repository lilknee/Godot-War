class_name NetFrontModeTest
extends RefCounted















static func seen(game: Node) -> Dictionary:
	var c = game.get("campaign")
	if c == null or not is_instance_valid(c) or not OneMapFront.on:
		return {}
	var bk: = CampaignBook.i()
	var may: = PackedStringArray()
	for side in 2:
		var n: = 0
		for id in CityAssault.BANNED:
			var i: = bk.unit_index(String(id))
			if i >= 0 and CampaignBook.side_may(bk.unit(i), side):
				n += 1
		may.append(str(n))
	var aa: = 0
	var panel = c.map.base_panel if c.get("map") != null and c.map != null else null
	if panel != null and is_instance_valid(panel):
		for d in bk.units:
			if panel.offered(d) and CampaignBook.is_aa(d):
				aa += 1
	return {"inf": FrontInfantry.on, "units": CityAssault.units(), "may": "/".join(may), "aa": aa, 
		"cfg": bool(c.cfg.front_infantry) if c.get("cfg") != null and c.cfg != null else false}



static func report(game: Node, r: Dictionary) -> void :
	if not Net.is_client():
		return
	var s: = seen(game)
	if not s.is_empty():
		r["fmode"] = s



static func finish(last: Dictionary, game: Node) -> int:
	var h: = seen(game)
	if h.is_empty():
		return 0
	var j: Dictionary = last.get("fmode", {})
	var same: bool = not j.is_empty() and bool(j.get("inf", false)) == bool(h.inf) and bool(j.get("units", false)) == bool(h.units)\
	and String(j.get("may", "?")) == String(h.may) and int(j.get("aa", -1)) == int(h.aa) and bool(j.get("cfg", false)) == bool(h.cfg)
	print("[nettest] %s  FRONTLINES' MODE: the joiner plays the host's %s off the match's config: CITY ASSAULT's rules for the units %s, %s (WEST/EAST) of the %d banned units let through its book, %d anti-air cards on its panel (the host's %s, %s, %s, %d)" % [
		"PASS" if same else "FAIL", FrontInfantry.WORD if bool(j.get("inf", false)) else FrontInfantry.DEFAULT_WORD, 
		"on" if bool(j.get("units", false)) else "off", String(j.get("may", "?")), CityAssault.BANNED.size(), int(j.get("aa", -1)), 
		FrontInfantry.WORD if bool(h.inf) else FrontInfantry.DEFAULT_WORD, "on" if bool(h.units) else "off", String(h.may), int(h.aa)])
	return 0 if same else 1
