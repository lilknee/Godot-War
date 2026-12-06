class_name NetIndustry
extends NetPart





























enum Ev{HALL = 118, THING = 119}

static var stage: = UserArgs.args.has("--nettest-works")

static var sent_halls: = 0
static var sent_things: = 0

var _step: = 0
var _t: = 0.0
var _early_pieces: = 0


var _was: Array = []


func event_range() -> Vector2i:
	return Vector2i(Ev.HALL, Ev.THING)


func is_world(_code: int) -> bool:
	return true


func reset_host() -> void :
	_step = 0
	_t = 0.0
	_early_pieces = 0
	_was.clear()


static func _ng_of(g: Node):
	if g == null or not Net.tells():
		return null
	return g.get("net_game")



static func tell_hall(g: Node, i: int, ids: PackedInt32Array) -> void :
	var n = _ng_of(g)
	if n == null or ids.is_empty():
		return
	n.rec([Ev.HALL, i, ids])
	sent_halls += 1



static func tell_thing(g: Node, y: int, t: int, dir: Vector3) -> void :
	var n = _ng_of(g)
	if n == null:
		return
	n.rec([Ev.THING, y, t, dir.x, dir.z])
	sent_things += 1


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	if int(ev[0]) == Ev.HALL:
		var ids: PackedInt32Array = ev[2]
		b.put_u16(int(ev[1]))
		b.put_u16(ids.size())
		for id in ids:
			b.put_u16(id)
	else:
		b.put_u8(int(ev[1]))
		b.put_u16(int(ev[2]))
		b.put_half(float(ev[3]))
		b.put_half(float(ev[4]))


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	if code == Ev.HALL:
		var i: = b.get_u16()
		var n: = b.get_u16()
		var ids: = PackedInt32Array()
		for _k in n:
			ids.append(b.get_u16())
		return [code, i, ids]
	return [code, b.get_u8(), b.get_u16(), b.get_half(), b.get_half()]


func apply_event(ev: Array) -> void :
	_apply(ev, false)


func apply_world_silently(ev: Array) -> void :
	_apply(ev, true)


func _apply(ev: Array, at_once: bool) -> void :
	var arena = game.get("arena")
	if arena == null or not is_instance_valid(arena):
		return
	if int(ev[0]) == Ev.HALL:
		var i: = int(ev[1])
		if i < 0 or i >= (arena.halls as Array).size():
			return
		var hall: IndHall = arena.halls[i]
		hall.last_dirty = PackedInt32Array()
		hall.last_opened = []
		hall.quiet = true
		hall.kill(ev[2] as PackedInt32Array)
		if not hall.last_dirty.is_empty() and game.has_method("_after_geometry_change"):
			game._after_geometry_change(hall.last_dirty, hall.last_opened)
		return
	var y: = int(ev[1])
	if y < 0 or y >= (arena.ind_yards as Array).size():
		return
	var yard: IndYard = arena.ind_yards[y]
	yard.last_dirty = PackedInt32Array()
	yard.last_opened = []
	yard.down(int(ev[2]), Vector3(float(ev[3]), 0.0, float(ev[4])), at_once)
	if not yard.last_dirty.is_empty() and game.has_method("_after_geometry_change"):
		game._after_geometry_change(yard.last_dirty, yard.last_opened)



func host_join_events() -> Array:
	var out: Array = []
	var arena = game.get("arena")
	if arena == null or not is_instance_valid(arena):
		return out
	for i in (arena.halls as Array).size():
		var ids: PackedInt32Array = (arena.halls[i] as IndHall).down_ids()
		if not ids.is_empty():
			out.append([Ev.HALL, i, ids])
	for y in (arena.ind_yards as Array).size():
		var yard: IndYard = arena.ind_yards[y]
		for t in yard.down_ids():
			var d: Vector3 = yard.things[t].fell_dir
			out.append([Ev.THING, y, t, d.x, d.z])
	return out





func _state() -> Array:
	var arena = game.get("arena")
	var parts: = PackedStringArray()
	var pieces: = 0
	var things: = 0
	if arena != null and is_instance_valid(arena):
		for i in (arena.halls as Array).size():
			var ids: PackedInt32Array = (arena.halls[i] as IndHall).down_ids()
			pieces += ids.size()
			parts.append("h%d:%s" % [i, str(ids)])
		for y in (arena.ind_yards as Array).size():
			var ids: PackedInt32Array = (arena.ind_yards[y] as IndYard).down_ids()
			things += ids.size()
			parts.append("y%d:%s" % [y, str(ids)])
	return [pieces, things, hash("|".join(parts))]



func host_scan() -> void :
	if ng._test_s <= 0.0:
		return
	var arena = game.get("arena")
	if arena == null or (arena.halls as Array).is_empty():
		return
	var st: = _state()
	if not _was.is_empty() and int(_was[_was.size() - 1][1]) == int(st[2]):
		return
	_was.append([ng._tick_usec, int(st[2]), int(st[0]), int(st[1])])
	if _was.size() > 400:
		_was.pop_front()



func host_physics(delta: float) -> void :
	if not stage:
		return
	var arena = game.get("arena")
	if arena == null or (arena.halls as Array).is_empty():
		return
	var halls: Array = arena.halls
	if _step == 0:
		_step = 1
		var h: IndHall = halls[0]
		var wall: = h.origin - h.v_dir() * (h.wid_v * 0.5 + 0.5)
		game.on_explosion(Vector3(wall.x, 1.4, wall.z), -1, h.v_dir(), 1.0, ExplosionFX.Kind.SHELL)
		game.on_explosion(Vector3(h.origin.x, h.roof_y(h.len_u * 0.5, h.wid_v * 0.3) + 0.3, h.origin.z - h.v_dir().z * h.wid_v * 0.2), -1, 
			Vector3.UP, 1.0, ExplosionFX.Kind.SHELL)
		_early_pieces = h.pieces_lost
		print("[networks] host: a shell into shed 0's wall and one on its roof %s: %d pieces down" % [
			"before the joiner is in" if not ng.is_live() else "with the joiner in already", h.pieces_lost])
		return
	if ng._test_reports < 1:
		return
	_t += delta
	if _step == 1 and _t > 2.0 and halls.size() > 1:
		_step = 2
		var h: IndHall = halls[1]
		var wall: = h.origin + h.v_dir() * (h.wid_v * 0.5 + 0.5)
		game.on_explosion(Vector3(wall.x, 1.4, wall.z), -1, - h.v_dir(), 1.0, ExplosionFX.Kind.SHELL)
		print("[networks] host: a shell into shed 1's wall with the joiner in: %d pieces down" % h.pieces_lost)
	elif _step == 2 and _t > 4.0 and not (arena.ind_yards as Array).is_empty():
		_step = 3
		var yard: IndYard = arena.ind_yards[0]
		var did: = PackedStringArray()
		for what in [IndYard.What.STACK, IndYard.What.TANK, IndYard.What.FENCE]:
			for t in yard.things:
				if t.what == what and t.alive:
					var p: = t.at + Vector3(0.6, 1.0, 0.4)

					for _k in 6:
						if t.alive:
							game.on_explosion(p, -1, Vector3.UP, 1.6, ExplosionFX.Kind.SHELL)
					did.append("%s %d %s" % [String(IndYard.What.keys()[what]).to_lower(), t.index, "down" if not t.alive else "STANDING"])
					break
		print("[networks] host: shells at a stack's, a tank's and a fence's foot: %s" % ", ".join(did))


func test_report(r: Dictionary) -> void :
	var arena = game.get("arena")
	if arena == null or (arena.halls as Array).is_empty():
		return
	var st: = _state()
	var plan = arena.get("plan")
	var marks: = PackedInt32Array()
	if plan != null and plan.farm is CityPlan:
		for L: IndustrialTown.Layout in (plan.farm as CityPlan).industries:
			marks.append(L.fingerprint())
	var counts: = PackedInt32Array()
	for h: IndHall in arena.halls:
		counts.append(h.pieces.size())
	for y: IndYard in arena.ind_yards:
		counts.append(y.things.size())
	r["works"] = {"sheds": (arena.halls as Array).size(), "marks": Array(marks), "counts": Array(counts), 
		"pieces": int(st[0]), "things": int(st[1]), "digest": int(st[2])}


func test_finish(last: Dictionary) -> int:
	var arena = game.get("arena")
	if arena == null or (arena.halls as Array).is_empty():
		print("[nettest] SKIP  the works: none on this map")
		return 0
	var mine: = {}
	test_report(mine)
	var m: Dictionary = mine.works
	var theirs: Dictionary = last.get("works", {})
	var fails: = 0
	var same: bool = int(theirs.get("sheds", -1)) == int(m.sheds) and theirs.get("marks", []) == m.marks\
	and theirs.get("counts", []) == m.counts
	print("[nettest] %s  the joiner raised the host's works: %d sheds there, %d here, their pieces and the yards' things %s" % [
		"PASS" if same else "FAIL", int(theirs.get("sheds", -1)), int(m.sheds), "the same by number" if same else "DIFFERENT"])
	fails += 0 if same else 1

	var rt: = int(last.get("rt", 0))
	var digest: = int(m.digest)
	var pieces: = int(m.pieces)
	var things: = int(m.things)
	for k in range(_was.size() - 1, -1, -1):
		if int(_was[k][0]) <= rt:
			digest = int(_was[k][1])
			pieces = int(_was[k][2])
			things = int(_was[k][3])
			break
	var st_ok: = int(theirs.get("digest", 0)) == digest
	print("[nettest] %s  what is down of the works on the joiner is what was down on the host: %d pieces and %d things there, %d and %d here (%d shed words and %d thing words sent)" % [
		"PASS" if st_ok else "FAIL", int(theirs.get("pieces", -1)), int(theirs.get("things", -1)), pieces, things, 
		sent_halls, sent_things])
	fails += 0 if st_ok else 1
	if not stage:
		return fails
	var early_ok: = _early_pieces > 0 and int(theirs.get("pieces", 0)) >= _early_pieces
	print("[nettest] %s  the pieces a shell took before the joiner was in are down on it: %d taken then" % [
		"PASS" if early_ok else "FAIL", _early_pieces])
	fails += 0 if early_ok else 1
	var staged_ok: = _step >= 3 and things > 0 and int(theirs.get("things", 0)) == things
	print("[nettest] %s  the stack, the tank and the fence panel the host's shells took are down on the joiner: %d things down on both" % [
		"PASS" if staged_ok else "FAIL", things])
	fails += 0 if staged_ok else 1
	return fails
