class_name NetRoomSmokeTest
extends NetPart














static var stage: = UserArgs.args.has("--nettest-roomsmoke")

const ROOM: = preload("res://scripts/fx/room_smoke.gd")

const STAGE_AFTER: = 3.0
const LINES: = 60


const ASK_AT: = 9.0

var _t: = STAGE_AFTER
var _done: = false
var _why: = ""
var _lit: Array[Vector3] = []

var _asked: Dictionary = {}

var _seen: Array[float] = []
var _clock: = 0.0
const REPORT_S: = 4.0


func host_physics(delta: float) -> void :
	if not stage:
		return
	if _done:
		_clock += delta
		while _seen.size() < ROOM.kept.size():
			_seen.append(_clock)
		_ask()
		return
	if ng._test_reports < 1 or game.get("arena") == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_done = true
	ROOM.keep_log = true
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
			var p: = Vector3(c.x, game._deck_under(Vector3(c.x, b.centre.y + 1.2, c.y)) + 0.05, c.y)
			if ROOM.room_for(game, p).is_empty():
				continue
			_light(p)

			for k: Vector2 in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
				var o: = b.rect.get_center() + Vector2(k.x * (b.rect.size.x * 0.5 + 1.8), k.y * (b.rect.size.y * 0.5 + 1.8))
				var q: = Vector3(o.x, game._deck_under(Vector3(o.x, b.centre.y + 1.2, o.y)) + 0.05, o.y)
				if CqbHome.building_of(game, q, 0.4) == null:
					_light(q)
					break

			for k2 in 8:
				var w: = p + Vector3(cos(k2 * TAU / 8.0), 0.0, sin(k2 * TAU / 8.0)) * 45.0
				if absf(w.x) > ar.half - 6.0 or absf(w.z) > ar.half - 6.0:
					continue
				w.y = game._deck_under(Vector3(w.x, p.y + 20.0, w.z)) + 0.05
				if CqbHome.building_of(game, w, 3.0) == null:
					_light(w)
					break
			return
	_why = "no room judged in the %d houses" % houses.size()


func _light(at: Vector3) -> void :
	var c: = SmokeGrenade.new()
	game.add_child(c)
	c.launch(game, null, 0, at + Vector3.UP * 0.1, Vector3.ZERO, 30.0)
	c.global_position = at + Vector3.UP * 0.1
	c.explode()
	_lit.append(at)
	print("[nettest] host: a smoke canister lit at %s" % str(at.snapped(Vector3.ONE * 0.1)))


func client_physics(_rt: int) -> void :
	if not stage:
		return
	ROOM.keep_log = true
	_ask()




func _ask() -> void :
	for e in game.smokes:
		if not is_instance_valid(e) or not (e is SmokeCloud):
			continue
		var c: SmokeCloud = e
		if not c.live or not (c.in_room or not c.keep_out.is_empty()):
			continue
		var key: = str(c.seat.snapped(Vector3.ONE * 0.05))
		if _asked.has(key) or _asked.size() >= 24:
			continue
		var rng: = RandomNumberGenerator.new()
		rng.seed = 515151
		var at: Vector3 = c.seat.snapped(Vector3.ONE * 0.05)
		var was: = c.age
		c.age = ASK_AT
		var row: Array = []
		for i in LINES:
			var a: = at + Vector3(rng.randf_range(-9, 9), rng.randf_range(0.6, 2.0), rng.randf_range(-9, 9))
			var b: = at + Vector3(rng.randf_range(-9, 9), rng.randf_range(0.6, 2.0), rng.randf_range(-9, 9))
			row.append(1 if c.blocks(a, b) else 0)
		c.age = was
		_asked[key] = row


func test_report(r: Dictionary) -> void :
	if not stage:
		return
	r["roomsmoke"] = ROOM.kept.duplicate()
	r["roomsmoke_lines"] = _asked.duplicate(true)


func test_finish(last: Dictionary) -> int:
	if not stage:
		return 0
	var mine: Array = []
	for i in mini(ROOM.kept.size(), _seen.size()):
		if _clock - _seen[i] >= REPORT_S:
			mine.append(ROOM.kept[i])
	var theirs: Array = last.get("roomsmoke", [])
	if mine.is_empty():
		print("[nettest] SKIP  the smoke in its room: no canister judged on the host%s" % ("" if _why == "" else ": " + _why))
		return 0
	var fails: = 0
	var same: = 0
	var bad: Array = []
	for m: Array in mine:
		var found: = false
		for t in theirs:
			if t is Array and (t as Array).size() == m.size() and (m[0] as Vector3).distance_to(t[0]) < 0.05:
				found = true
				var eq: = true
				for i in range(1, m.size()):
					if m[i] is Vector3:
						eq = eq and (m[i] as Vector3).distance_to(t[i]) < 0.05
					elif m[i] is Vector2:
						eq = eq and (m[i] as Vector2).distance_to(t[i]) < 0.05
					else:
						eq = eq and absf(float(m[i]) - float(t[i])) < 0.01
				if eq:
					same += 1
				else:
					bad.append("host %s, joiner %s" % [str(m), str(t)])
		if not found:
			bad.append("at %s: none on the joiner" % str(m[0]))
	var ok: = same == mine.size() and bad.is_empty()
	print("[nettest] %s  the smoke in its room: the joiner judged the host's rooms, ways out, houses kept clear and size (%d of %d)%s" % [
		"PASS" if ok else "FAIL", same, mine.size(), "" if bad.is_empty() else ": " + "; ".join(bad)])
	if not ok:
		fails += 1
	var theirs_l: Dictionary = last.get("roomsmoke_lines", {})
	var both: = 0
	var agree: = 0
	var asked: = 0
	var hid: = 0
	for key: String in _asked:
		if not theirs_l.has(key):
			continue
		both += 1
		var mine_l: Array = _asked[key]
		var their_l: Array = theirs_l[key]
		for i in mini(mine_l.size(), their_l.size()):
			asked += 1
			agree += 1 if int(mine_l[i]) == int(their_l[i]) else 0
			hid += int(mine_l[i])
	if both > 0:
		var lok: = agree == asked and hid > 0
		print("[nettest] %s  ...and hides the same men on both (%d of %d sight lines agree through %d canisters, %d hidden on the host)" % [
			"PASS" if lok else "FAIL", agree, asked, both, hid])
		if not lok:
			fails += 1
	else:
		print("[nettest] SKIP  ...the sight lines (%d canisters asked on the host, %d on the joiner, none of them the same)" % [
			_asked.size(), theirs_l.size()])
	return fails
