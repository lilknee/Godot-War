class_name NetRoomBlastTest
extends NetPart













static var stage: = UserArgs.args.has("--nettest-roomblast")

const STAGE_AFTER: = 3.0
const SEED: = 616161

var _t: = STAGE_AFTER
var _done: = false
var _why: = ""
var _room_at: = Vector3.INF
var _open_at: = Vector3.INF


func host_physics(delta: float) -> void :
	if not stage or _done or ng._test_reports < 1 or game.get("arena") == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_done = true
	RoomBlast.keep = true
	var ar: Arena = game.arena
	var mid: = Vector3.ZERO
	var houses: Array = []
	for b: BuildingGen.Building in ar.buildings:
		if b.fallen or b.block != null or b.hall != null or b.fob_owner != null or b.rooms.is_empty():
			continue
		houses.append(b)
		mid += b.centre
	if houses.is_empty():
		_why = "no planned house on this map"
		return
	mid /= float(houses.size())
	houses.sort_custom( func(x, y): return x.centre.distance_to(mid) < y.centre.distance_to(mid))
	for b: BuildingGen.Building in houses:
		for r: BuildingGen.Room in b.rooms:
			var c: = r.rect.get_center()
			var fy: float = game._deck_under(Vector3(c.x, b.centre.y + 1.2, c.y))
			var p: = Vector3(c.x, fy + 0.05, c.y)
			if not RoomBlast.seat_of(game, p, ExplosionFX.Kind.GRENADE, fy).is_empty():
				_room_at = p
				break
		if _room_at != Vector3.INF:
			break
	if _room_at == Vector3.INF:
		_why = "no room judged in the %d houses" % houses.size()
		return
	game.shrapnel.seed_with(SEED)
	game.on_explosion(_room_at, 0, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)
	print("[nettest] host: a grenade in a room at %s" % str(_room_at.snapped(Vector3.ONE * 0.1)))

	for k in 8:
		var o: = _room_at + Vector3(cos(k * TAU / 8.0), 0.0, sin(k * TAU / 8.0)) * 12.0
		o.y = game._deck_under(Vector3(o.x, _room_at.y + 20.0, o.z))
		if CqbHome.building_of(game, o, 2.0) == null:
			_open_at = o
			game.shrapnel.seed_with(SEED + 1)
			game.on_explosion(o + Vector3.UP * 0.05, 0, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)
			print("[nettest] host: a grenade in the open at %s" % str(o.snapped(Vector3.ONE * 0.1)))
			break


func client_physics(_rt: int) -> void :
	if stage:
		RoomBlast.keep = true


func test_report(r: Dictionary) -> void :
	if not stage:
		return
	r["roomblast"] = RoomBlast.kept.duplicate()


func test_finish(last: Dictionary) -> int:
	if not stage:
		return 0
	var mine: Array = RoomBlast.kept
	var theirs: Array = last.get("roomblast", [])
	if mine.is_empty():
		print("[nettest] SKIP  the grenade in a room: no room blast on the host%s" % ("" if _why == "" else ": " + _why))
		return 0
	var fails: = 0
	var same: = 0
	var bad: Array = []
	for m: Array in mine:
		var found: = false
		for t in theirs:
			if not (t is Array) or (t as Array).size() < 5:
				continue
			if (m[0] as Vector3).distance_to(t[0]) > 0.05:
				continue
			found = true
			if (m[1] as Vector3).distance_to(t[1]) < 0.05 and (m[2] as Vector2).distance_to(t[2]) < 0.05\
			and absf(float(m[3]) - float(t[3])) < 0.05 and int(m[4]) == int(t[4]):
				same += 1
			else:
				bad.append("at %s: host room %s %s ceiling %.2f %d ways, joiner %s %s %.2f %d" % [m[0], m[1], m[2], m[3], 
					m[4], t[1], t[2], t[3], t[4]])
		if not found:
			bad.append("at %s: no room blast on the joiner" % str(m[0]))
	var ok: = same == mine.size() and bad.is_empty()
	print("[nettest] %s  the grenade in a room: the joiner judged the host's room, ceiling and ways out (%d of %d)%s" % [
		"PASS" if ok else "FAIL", same, mine.size(), "" if bad.is_empty() else ": " + "; ".join(bad)])
	if not ok:
		fails += 1

	if _open_at != Vector3.INF:
		var stray: = 0
		for t in theirs + mine:
			if t is Array and (t as Array).size() >= 1 and (t[0] as Vector3).distance_to(_open_at) < 0.5:
				stray += 1
		print("[nettest] %s  a grenade in the open is no room on either machine (%d were)" % [
			"PASS" if stray == 0 else "FAIL", stray])
		if stray > 0:
			fails += 1
	return fails
