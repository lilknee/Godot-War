class_name RoomSense
extends RefCounted




























static var on: bool = not UserArgs.args.has("--oldroomsearch")
static var last_on: bool = not UserArgs.args.has("--oldblocklast")
static var log_on: = UserArgs.args.has("--roomsenselog")
static var stats: = {"asked": 0, "room": 0, "hall": 0, "stair": 0, "own_room": 0, "none": 0, "alone_on": 0}



static func _on_storey(bc, sq, k: int) -> Array:
	var out: Array = []
	var g = sq.game
	if g == null or g.get("soldiers") == null:
		return out
	for e in g.soldiers:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == int(sq.team):
			continue
		var p: Vector3 = e.global_position
		if not bc.b.contains(p) or int(bc.blk.storey_of(p)) != k:
			continue
		var loc: Vector3i = bc.blk.graph.locate(p)
		if loc.x < 0:
			continue
		out.append({"loc": loc, "pos": p})
	return out





static func step(bc, sq, at: Vector3) -> Dictionary:
	if not on or bc == null or bc.blk == null or bc.L == null:
		return {}
	stats["asked"] = int(stats["asked"]) + 1
	var here: Vector2 = bc.L.to_local(at)
	var mine: Vector3i = bc.blk.graph.locate(at)
	var best: = INF
	var pick: Dictionary = {}
	for f: Dictionary in _on_storey(bc, sq, int(bc.k)):
		var d: float = absf(bc.L.to_local(f.pos).x - here.x)
		if d < best:
			best = d
			pick = f
	if pick.is_empty():
		stats["none"] = int(stats["none"]) + 1
		return {}
	var loc: Vector3i = pick.loc
	var in_room: bool = mine.x >= 0 and mine.z >= 0 and mine.z != PanelLayout.Room.HALL and mine.y == int(bc.k)
	var st: Dictionary = {}
	var what: = "room"
	if loc.z == PanelLayout.Room.HALL:

		st = bc._door_step(mine.x, mine.z, pick.pos) if in_room else bc._hall_step(loc.x, pick.pos, here)
		what = "hall"
	elif loc.z == PanelLayout.Room.STAIR or loc.z < 0:
		var s_here: int = clampi(mine.x if mine.x >= 0 else int(floor(here.x / PanelLayout.SECTION_L)), 0, 
			bc.L.sections.size() - 1)
		st = bc._stair_step(loc.x, s_here)
		what = "stair"
	else:
		if in_room and mine.x == loc.x and mine.z == loc.z:
			stats["own_room"] = int(stats["own_room"]) + 1
			return {}
		st = bc._room_step(loc.x, loc.z)
		if not st.is_empty():
			st["deep"] = true
	if st.is_empty():
		stats["none"] = int(stats["none"]) + 1
		return {}
	st["heard"] = true
	stats[what] = int(stats[what]) + 1
	if log_on:
		print("[roomsense] %s: one of theirs heard in %s (section %d, storey %d, room %d), %.1f m along the hall: straight to it" % [
			sq.name, what, loc.x, loc.y, loc.z, best])
	return st




static func min_men(bc, sq) -> int:
	return min_for(bc.b if bc != null else null, sq)



static func min_for(b, sq) -> int:
	if not last_on or b == null or sq == null or sq.game == null or sq.game.get("soldiers") == null:
		return 2
	var n: = 0
	for e in sq.game.soldiers:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == int(sq.team):
			continue
		if b.contains(e.global_position):
			n += 1
			if n > 1:
				return 2
	if n == 1:
		stats["alone_on"] = int(stats["alone_on"]) + 1
	return 1 if n == 1 else 2
