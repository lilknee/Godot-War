class_name NetGlass
extends NetPart






















enum Ev{GLASS = 120}

static var stage: = UserArgs.args.has("--nettest-glass")

static var sent: = 0

var _step: = 0
var _t: = 0.0
var _early: = 0
var _staged: = 0

var _was: Array = []


func event_range() -> Vector2i:
	return Vector2i(Ev.GLASS, Ev.GLASS)


func is_world(_code: int) -> bool:
	return true


func reset_host() -> void :
	_step = 0
	_t = 0.0
	_early = 0
	_staged = 0
	_was.clear()



static func tell(g: Node, hall: IndHall, ids: PackedInt32Array) -> void :
	if g == null or not Net.tells() or ids.is_empty():
		return
	var n = g.get("net_game")
	var arena = g.get("arena")
	if n == null or arena == null:
		return
	var i: int = (arena.halls as Array).find(hall)
	if i < 0:
		return
	n.rec([Ev.GLASS, i, ids])
	sent += 1


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	var ids: PackedInt32Array = ev[2]
	b.put_u16(int(ev[1]))
	b.put_u16(ids.size())
	for id in ids:
		b.put_u16(id)


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	var i: = b.get_u16()
	var n: = b.get_u16()
	var ids: = PackedInt32Array()
	for _k in n:
		ids.append(b.get_u16())
	return [code, i, ids]


func apply_event(ev: Array) -> void :
	_apply(ev, false)


func apply_world_silently(ev: Array) -> void :
	_apply(ev, true)


func _apply(ev: Array, at_once: bool) -> void :
	var arena = game.get("arena")
	if arena == null or not is_instance_valid(arena):
		return
	var i: = int(ev[1])
	if i < 0 or i >= (arena.halls as Array).size():
		return
	var hall: IndHall = arena.halls[i]
	if not is_instance_valid(hall):
		return
	for id: int in (ev[2] as PackedInt32Array):
		if hall.break_glass(id) and not at_once and hall.glass != null:

			game.spawn_dust(hall.glass.pane_at(id), Vector3.ZERO, 3, 0.5, 0.55, Color(0.8, 0.84, 0.86, 0.0))



func host_join_events() -> Array:
	var out: Array = []
	var arena = game.get("arena")
	if arena == null or not is_instance_valid(arena):
		return out
	for i in (arena.halls as Array).size():
		var ids: PackedInt32Array = (arena.halls[i] as IndHall).glass_down_ids()
		if not ids.is_empty():
			out.append([Ev.GLASS, i, ids])
	return out





func _state() -> Array:
	var arena = game.get("arena")
	var parts: = PackedStringArray()
	var n: = 0
	var glazed: = 0
	if arena != null and is_instance_valid(arena):
		for i in (arena.halls as Array).size():
			var hall: IndHall = arena.halls[i]
			var ids: PackedInt32Array = hall.glass_down_ids()
			n += ids.size()
			glazed += hall.glass.panes if hall.glass != null else 0
			parts.append("h%d:%s" % [i, str(ids)])
	return [n, hash("|".join(parts)), glazed]



func host_scan() -> void :
	if ng._test_s <= 0.0:
		return
	var arena = game.get("arena")
	if arena == null or (arena.halls as Array).is_empty():
		return
	var st: = _state()
	if not _was.is_empty() and int(_was[_was.size() - 1][1]) == int(st[1]):
		return
	_was.append([ng._tick_usec, int(st[1]), int(st[0])])
	if _was.size() > 400:
		_was.pop_front()



static func _whole_window(hall: IndHall, skip: Array) -> IndHall.Piece:
	for p: IndHall.Piece in hall.pieces:
		if p.glazed and p.alive and not skip.has(p.id):
			return p
	return null



func _round_through(hall: IndHall, p: IndHall.Piece) -> bool:
	var c: Vector3 = hall.glass.pane_at(p.id)
	var n: Vector3 = hall.outward(p.wall)
	var space: = hall.get_world_3d().direct_space_state
	IndGlass.test_round(space, c + n * 1.2, c - n * 1.2)
	return not p.glazed




func host_physics(delta: float) -> void :
	if not stage or not IndGlass.on:
		return
	var arena = game.get("arena")
	if arena == null or (arena.halls as Array).is_empty():
		return
	var halls: Array = arena.halls
	if _step == 0:
		_step = 1
		for hall: IndHall in halls:
			var p: = _whole_window(hall, [])
			if p == null:
				continue
			var did: = _round_through(hall, p)
			_early = 1 if did else 0
			print("[netglass] host: a round through window %d of shed %d %s: %s" % [p.id, halls.find(hall), 
				"before the joiner is in" if not ng.is_live() else "with the joiner in already", 
				"broken" if did else "STILL WHOLE"])
			break
		return
	if ng._test_reports < 1:
		return
	_t += delta
	if _step == 1 and _t > 2.0:
		_step = 2
		for k in range(halls.size() - 1, -1, -1):
			var hall: IndHall = halls[k]
			var p: = _whole_window(hall, [])
			if p == null:
				continue
			var did: = _round_through(hall, p)
			_staged += 1 if did else 0
			print("[netglass] host: a round through window %d of shed %d with the joiner in: %s" % [p.id, k, 
				"broken" if did else "STILL WHOLE"])

			var p2: = _whole_window(hall, [p.id])
			if p2 != null:
				var c: Vector3 = hall.glass.pane_at(p2.id)
				var out: Vector3 = hall.outward(p2.wall)
				var walls: = hall.pieces_lost
				game.on_explosion(Vector3(c.x, 0.3, c.z) + out * 3.2, -1, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)
				_staged += 1 if not p2.glazed else 0
				print("[netglass] host: a grenade outside window %d of shed %d: %s, %d wall pieces down with it" % [p2.id, k, 
					"its glass broken" if not p2.glazed else "its glass STILL WHOLE", hall.pieces_lost - walls])
			break


func test_report(r: Dictionary) -> void :
	var arena = game.get("arena")
	if arena == null or (arena.halls as Array).is_empty():
		return
	var st: = _state()
	r["glass"] = {"broken": int(st[0]), "digest": int(st[1]), "glazed": int(st[2])}


func test_finish(last: Dictionary) -> int:
	var arena = game.get("arena")
	if arena == null or (arena.halls as Array).is_empty():
		print("[nettest] SKIP  the works' glass: no works on this map")
		return 0
	var st: = _state()
	if int(st[2]) == 0:
		print("[nettest] SKIP  the works' glass: none on this map (--noglass)")
		return 0
	var theirs: Dictionary = last.get("glass", {})
	var fails: = 0
	var same: bool = int(theirs.get("glazed", -1)) == int(st[2])
	print("[nettest] %s  the joiner glazed the host's windows: %d there, %d here" % ["PASS" if same else "FAIL", 
		int(theirs.get("glazed", -1)), int(st[2])])
	fails += 0 if same else 1

	var rt: = int(last.get("rt", 0))
	var digest: = int(st[1])
	var n: = int(st[0])
	for k in range(_was.size() - 1, -1, -1):
		if int(_was[k][0]) <= rt:
			digest = int(_was[k][1])
			n = int(_was[k][2])
			break
	var st_ok: = int(theirs.get("digest", 0)) == digest
	print("[nettest] %s  the windows broken on the joiner are the ones broken on the host: %d there, %d here (%d words sent)" % [
		"PASS" if st_ok else "FAIL", int(theirs.get("broken", -1)), n, sent])
	fails += 0 if st_ok else 1
	if not stage:
		return fails
	var early_ok: = _early > 0 and int(theirs.get("broken", 0)) >= _early
	print("[nettest] %s  the window a round broke before the joiner was in is broken on it" % ["PASS" if early_ok else "FAIL"])
	fails += 0 if early_ok else 1
	var staged_ok: = _step >= 2 and _staged >= 2 and int(theirs.get("broken", 0)) == n and n >= 3
	print("[nettest] %s  the window a round broke and the one a grenade broke with the joiner in are broken on it: %d broken on both" % [
		"PASS" if staged_ok else "FAIL", n])
	fails += 0 if staged_ok else 1
	return fails
