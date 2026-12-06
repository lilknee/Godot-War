class_name NetParl
extends NetPart






























enum Ev{PIECES = 124, GLASS = 125}

static var stage: = UserArgs.args.has("--nettest-parl")

static var sent: = 0

var _step: = 0
var _t: = 0.0

var _was: Array = []


func event_range() -> Vector2i:
	return Vector2i(Ev.PIECES, Ev.GLASS)


func is_world(_code: int) -> bool:
	return true


func reset_host() -> void :
	_step = 0
	_t = 0.0
	_was.clear()




static func tell_pieces(pl: Node, at: Vector3, power: float, ids: PackedInt32Array, warn: bool) -> void :
	if not Net.tells() or ids.is_empty() or pl == null:
		return
	var g = pl.call("game")
	var n = g.get("net_game") if g != null else null
	var i: int = Parliament.all.find(pl)
	if n == null or i < 0:
		return
	n.rec([Ev.PIECES, i, at, power, warn, ids])
	sent += 1



static func tell_glass(pl: Node, pids: PackedInt32Array) -> void :
	if not Net.tells() or pids.is_empty() or pl == null:
		return
	var g = pl.call("game")
	var n = g.get("net_game") if g != null else null
	var i: int = Parliament.all.find(pl)
	if n == null or i < 0:
		return
	n.rec([Ev.GLASS, i, pids])
	sent += 1


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	b.put_u8(int(ev[1]))
	if int(ev[0]) == Ev.PIECES:
		var at: Vector3 = ev[2]
		var has_at: = at != Vector3.INF
		b.put_u8((1 if has_at else 0) | (2 if bool(ev[4]) else 0))
		if has_at:
			b.put_float(at.x)
			b.put_float(at.y)
			b.put_float(at.z)
			b.put_float(float(ev[3]))
		var ids: PackedInt32Array = ev[5]
		b.put_u16(ids.size())
		for id in ids:
			b.put_u16(id)
		return
	var pids: PackedInt32Array = ev[2]
	b.put_u16(pids.size())
	for id in pids:
		b.put_u16(id)


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	var i: = b.get_u8()
	if code == Ev.PIECES:
		var flags: = b.get_u8()
		var at: = Vector3.INF
		var power: = 0.0
		if flags & 1:
			at = Vector3(b.get_float(), b.get_float(), b.get_float())
			power = b.get_float()
		var n: = b.get_u16()
		var ids: = PackedInt32Array()
		for _k in n:
			ids.append(b.get_u16())
		return [code, i, at, power, (flags & 2) != 0, ids]
	var m: = b.get_u16()
	var pids: = PackedInt32Array()
	for _k in m:
		pids.append(b.get_u16())
	return [code, i, pids]


func apply_event(ev: Array) -> void :
	_apply(ev, false)


func apply_world_silently(ev: Array) -> void :
	_apply(ev, true)


func _apply(ev: Array, at_once: bool) -> void :
	var i: = int(ev[1])
	if i < 0 or i >= Parliament.all.size():
		return
	var pl = Parliament.all[i]
	if not is_instance_valid(pl):
		return
	if int(ev[0]) == Ev.PIECES:
		var at: Vector3 = ev[2]
		var ids: PackedInt32Array = ev[5]

		pl.kill(ids, at, bool(ev[4]) and not at_once)
		if not at_once and at != Vector3.INF:
			pl._burn(at, float(ev[3]), ids)
		return
	for pid: int in (ev[2] as PackedInt32Array):
		if pl.break_glass(pid) and not at_once and pl.glass != null:

			game.spawn_dust(pl.glass.pane_at(pid), Vector3.ZERO, 3, 0.5, 0.55, Color(0.8, 0.84, 0.86, 0.0))



func host_join_events() -> Array:
	var out: Array = []
	for i in Parliament.all.size():
		var pl = Parliament.all[i]
		if not is_instance_valid(pl):
			continue
		var down: PackedInt32Array = pl.down_ids()
		if not down.is_empty():
			out.append([Ev.PIECES, i, Vector3.INF, 0.0, false, down])
		var broken: = _glass_ids(pl)
		if not broken.is_empty():
			out.append([Ev.GLASS, i, broken])
	return out



static func _glass_ids(pl) -> PackedInt32Array:
	var out: = PackedInt32Array()
	if pl.glass == null:
		return out
	for pid: int in pl.glass._piece_of:
		if pid > 0 and pid <= pl.pieces.size() and pl.pieces[pid - 1].alive and ParlTiles.byte(pl.row, pid) != 0:
			out.append(pid)
	return out





func _state() -> Array:
	var parts: = PackedStringArray()
	var down: = 0
	var broken: = 0
	var total: = 0
	for i in Parliament.all.size():
		var pl = Parliament.all[i]
		if not is_instance_valid(pl):
			continue
		var d: PackedInt32Array = pl.down_ids()
		var gl: = _glass_ids(pl)
		down += d.size()
		broken += gl.size()
		total += pl.pieces.size()
		parts.append("p%d:%s|%s" % [i, str(d), str(gl)])
	return [down, hash("|".join(parts)), broken, total]



func host_scan() -> void :
	if ng._test_s <= 0.0 or Parliament.all.is_empty():
		return
	var st: = _state()
	if not _was.is_empty() and int(_was[_was.size() - 1][1]) == int(st[1]):
		return
	_was.append([ng._tick_usec, int(st[1]), int(st[0]), int(st[2])])
	if _was.size() > 400:
		_was.pop_front()




func host_physics(delta: float) -> void :
	if not stage or Parliament.all.is_empty():
		return
	var pl = Parliament.all[0]
	if not is_instance_valid(pl):
		return
	if _step == 0:
		_step = 1
		var at: Vector3 = pl.wp(Vector3(-30.0, 3.0, 4.6))
		game.on_explosion(at, -1, Vector3.UP, 3.0, ExplosionFX.Kind.SHELL)
		print("[netparl] host: a shell on the front's left wing %s: %d pieces down" % [
			"before the joiner is in" if not ng.is_live() else "with the joiner in already", pl.pieces_lost])
		return
	if ng._test_reports < 1:
		return
	_t += delta
	if _step == 1 and _t > 2.0:
		_step = 2
		var before: int = pl.pieces_lost
		game.on_explosion(pl.wp(Vector3(32.0, 3.0, 4.6)), -1, Vector3.UP, 3.0, ExplosionFX.Kind.SHELL)
		print("[netparl] host: a shell on the right wing with the joiner in: %d pieces down" % (pl.pieces_lost - before))

		var shot: = false
		var g0: int = pl.glass_broken
		if pl.glass != null:
			for pid: int in pl.glass._piece_of:
				if pid <= 0 or not pl.pieces[pid - 1].alive or ParlTiles.byte(pl.row, pid) != 0:
					continue
				var c: Vector3 = pl.glass.pane_at(pid)
				var inner: Vector3 = pl.wp(Vector3(0.0, c.y - pl.global_position.y, -12.0))
				var out: Vector3 = c - inner
				out.y = 0.0
				out = out.normalized()
				var space: PhysicsDirectSpaceState3D = pl.get_world_3d().direct_space_state
				IndGlass.test_round(space, c + out * 1.5, c - out * 1.5)
				shot = pl.glass_broken > g0
				print("[netparl] host: a round through window %d: %s" % [pid, "broken" if shot else "STILL WHOLE"])
				break
		game.on_explosion(pl.wp(Vector3(0.0, 0.3, 9.0)), -1, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)
		print("[netparl] host: a grenade under the loggia: %d windows broken now" % pl.glass_broken)


func test_report(r: Dictionary) -> void :
	if Parliament.all.is_empty():
		return
	var st: = _state()
	r["parl"] = {"down": int(st[0]), "digest": int(st[1]), "glass": int(st[2]), "total": int(st[3])}


func test_finish(last: Dictionary) -> int:
	if Parliament.all.is_empty():
		print("[nettest] SKIP  the parliament: none on this map")
		return 0
	var st: = _state()
	var theirs: Dictionary = last.get("parl", {})
	var fails: = 0
	var same: bool = int(theirs.get("total", -1)) == int(st[3])
	print("[nettest] %s  the joiner raised the host's parliament: %d pieces there, %d here" % ["PASS" if same else "FAIL", 
		int(theirs.get("total", -1)), int(st[3])])
	fails += 0 if same else 1

	var rt: = int(last.get("rt", 0))
	var digest: = int(st[1])
	var down: = int(st[0])
	var glass: = int(st[2])
	for k in range(_was.size() - 1, -1, -1):
		if int(_was[k][0]) <= rt:
			digest = int(_was[k][1])
			down = int(_was[k][2])
			glass = int(_was[k][3])
			break
	var st_ok: = int(theirs.get("digest", 0)) == digest
	print("[nettest] %s  the pieces down and the glass broken on the joiner are the host's: %d down and %d windows there, %d and %d here (%d words sent)" % [
		"PASS" if st_ok else "FAIL", int(theirs.get("down", -1)), int(theirs.get("glass", -1)), down, glass, sent])
	fails += 0 if st_ok else 1
	if stage:
		var staged_ok: = _step >= 2 and down > 0 and int(theirs.get("down", 0)) == down
		print("[nettest] %s  the shells before and after the joiner came in took the same pieces on both: %d" % [
			"PASS" if staged_ok else "FAIL", down])
		fails += 0 if staged_ok else 1
	return fails
