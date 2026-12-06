class_name NetStartBase
extends NetPart







const START_BASE: = preload("res://scripts/logistics/start_base.gd")


func test_report(r: Dictionary) -> void :
	var sn = game.supply
	if sn == null or not is_instance_valid(sn):
		return
	var list: Array = []
	for f in sn.fobs:
		if is_instance_valid(f) and f.built and f.hp > 0.0:
			var link: Dictionary = sn.links.get(f.get_instance_id(), {})
			list.append([int(f.team), f.global_position.x, f.global_position.z, 
				(link.get("roads", []) as Array).size(), link.get("to") == null, _body(f)])
	r["startbase"] = list


func test_finish(last: Dictionary) -> int:
	var sites: Dictionary = START_BASE.sites
	if sites.is_empty():
		return 0
	var theirs: Array = last.get("startbase", [])
	var sn = game.supply
	var fails: = 0
	for key: Vector2i in sites:
		var at: Vector3 = sites[key]
		var mine: Fob = null
		for f in sn.fobs:
			if is_instance_valid(f) and f.built and f.hp > 0.0 and int(f.team) == key.x\
			and f.global_position.distance_to(at) < 0.5:
				mine = f

		if mine == null:
			continue
		var there: Array = []
		for b: Array in theirs:
			if int(b[0]) == key.x and Vector2(float(b[1]), float(b[2])).distance_to(Vector2(at.x, at.z)) < 0.5:
				there = b
		fails += ng._test_check( not there.is_empty(), 
			"START BASE: side %d force %d's base standing on the joiner as on the host at (%.0f, %.0f)" % [
				key.x, key.y, at.x, at.z])
		if there.is_empty():
			continue
		var link: Dictionary = sn.links.get(mine.get_instance_id(), {})
		var legs: = (link.get("roads", []) as Array).size()
		fails += ng._test_check(int(there[3]) == legs and legs > 0, 
			"START BASE: side %d force %d's road home on the joiner as on the host (%d legs, %d)" % [
				key.x, key.y, int(there[3]), legs])
		fails += ng._test_check(bool(there[4]) and link.get("to") == null, 
			"START BASE: side %d force %d's road goes to its own depot on both" % [key.x, key.y])


		var body: = _body(mine)
		fails += ng._test_check(there.size() > 5 and int(there[5]) == body and (body != 1 or not OgHq.on), 
			"START BASE: side %d force %d's base the %s on the joiner as on the host" % [key.x, key.y, 
				["OG compound", "bunker", "house"][body]])
	return fails



static func _body(f: Fob) -> int:
	return 2 if f.house != null else (1 if f.dug != null else 0)
