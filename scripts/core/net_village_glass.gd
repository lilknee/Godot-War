class_name NetVillageGlass
extends NetPart























const VGLASS: = preload("res://scripts/world/village_glass.gd")

enum Ev{VGLASS = 121}
static var stage: = UserArgs.args.has("--nettest-vglass")
var _step: = 0
var _t: = 0.0
var _early: = 0
var _staged: = 0

var _was: Array = []


func event_range() -> Vector2i:
	return Vector2i(Ev.VGLASS, Ev.VGLASS)


func is_world(_code: int) -> bool:
	return true


func reset_host() -> void :
	_step = 0
	_t = 0.0
	_early = 0
	_staged = 0
	_was.clear()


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
	var bl: Array = arena.buildings
	if i < 0 or i >= bl.size() or not is_instance_valid(bl[i]):
		return
	var g = VGLASS.of(arena, bl[i])
	if g == null:
		return
	for id: int in (ev[2] as PackedInt32Array):
		if id < 0 or id >= g.list.size():
			continue
		var p = g.list[id]

		g.break_pane(id, p.xf.origin, - p.xf.basis.z.normalized(), false, at_once)



func host_join_events() -> Array:
	var out: Array = []
	var arena = game.get("arena")
	if arena == null or not is_instance_valid(arena) or not arena.has_meta(VGLASS.KEY):
		return out
	var st = arena.get_meta(VGLASS.KEY)
	for g in st.houses:
		if not is_instance_valid(g) or g.house_index() < 0:
			continue
		var ids: PackedInt32Array = g.down_ids()
		if not ids.is_empty():
			out.append([Ev.VGLASS, g.house_index(), ids])
	return out





func _state() -> Array:
	var arena = game.get("arena")
	var parts: = PackedStringArray()
	var n: = 0
	var all: = 0
	if arena != null and is_instance_valid(arena) and arena.has_meta(VGLASS.KEY):
		var st = arena.get_meta(VGLASS.KEY)
		for g in st.houses:
			if not is_instance_valid(g):
				continue
			var ids: PackedInt32Array = g.down_ids()
			n += ids.size()
			all += g.list.size()
			parts.append("h%d:%s" % [g.house_index(), str(ids)])
	return [n, hash("|".join(parts)), all]



func host_scan() -> void :
	if ng._test_s <= 0.0:
		return
	var st: = _state()
	if int(st[2]) == 0:
		return
	if not _was.is_empty() and int(_was[_was.size() - 1][1]) == int(st[1]):
		return
	_was.append([ng._tick_usec, int(st[1]), int(st[0])])
	if _was.size() > 400:
		_was.pop_front()



func _whole_pane(skip: Array) -> Array:
	var arena = game.get("arena")
	if arena == null or not arena.has_meta(VGLASS.KEY):
		return []
	var st = arena.get_meta(VGLASS.KEY)
	for g in st.houses:
		if not is_instance_valid(g):
			continue
		for p in g.list:
			if p.whole and p.shown and not skip.has(p):
				return [g, p]
	return []



func _round_through(g, p) -> bool:
	var c: Vector3 = p.xf.origin
	var n: Vector3 = p.xf.basis.z.normalized()
	var space: PhysicsDirectSpaceState3D = g.get_world_3d().direct_space_state
	IndGlass.test_round(space, c + n * 1.2, c - n * 1.2)
	return not p.whole




func host_physics(delta: float) -> void :
	if not stage or not VGLASS.vg_on:
		return
	if _step == 0:
		var hp: = _whole_pane([])
		if hp.is_empty():
			return
		_step = 1
		var did: = _round_through(hp[0], hp[1])
		_early = 1 if did else 0
		print("[netvglass] host: a round through pane %d of house %d %s: %s" % [hp[1].id, hp[0].house_index(), 
			"before the joiner is in" if not ng.is_live() else "with the joiner in already", 
			"broken" if did else "STILL WHOLE"])
		return
	if ng._test_reports < 1:
		return
	_t += delta
	if _step == 1 and _t > 2.0:
		_step = 2
		var hp: = _whole_pane([])
		if hp.is_empty():
			return
		var did: = _round_through(hp[0], hp[1])
		_staged += 1 if did else 0
		print("[netvglass] host: a round through pane %d of house %d with the joiner in: %s" % [hp[1].id, hp[0].house_index(), 
			"broken" if did else "STILL WHOLE"])

		var g = hp[0]
		var p2 = null
		for p in g.list:
			if p.whole and p.shown and p.o != hp[1].o:
				p2 = p
				break
		if p2 != null:
			var c: Vector3 = p2.xf.origin
			var out: Vector3 = p2.xf.basis.z.normalized()
			game.on_explosion(Vector3(c.x, 0.3, c.z) + out * 3.2, -1, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)
			_staged += 1 if not p2.whole else 0
			print("[netvglass] host: a grenade outside pane %d of house %d: %s" % [p2.id, g.house_index(), 
				"its glass broken" if not p2.whole else "its glass STILL WHOLE"])


func test_report(r: Dictionary) -> void :
	var st: = _state()
	if int(st[2]) == 0:
		return
	r["vglass"] = {"broken": int(st[0]), "digest": int(st[1]), "panes": int(st[2])}


func test_finish(last: Dictionary) -> int:
	var st: = _state()
	if int(st[2]) == 0:
		print("[nettest] SKIP  the village houses' glass: none on this map")
		return 0
	var theirs: Dictionary = last.get("vglass", {})
	var fails: = 0
	var same: bool = int(theirs.get("panes", -1)) == int(st[2])
	print("[nettest] %s  the joiner glazed the host's village windows: %d panes there, %d here" % [
		"PASS" if same else "FAIL", int(theirs.get("panes", -1)), int(st[2])])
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
	print("[nettest] %s  the village panes broken on the joiner are the ones broken on the host: %d there, %d here (%d words sent)" % [
		"PASS" if st_ok else "FAIL", int(theirs.get("broken", -1)), n, VGLASS.sent])
	fails += 0 if st_ok else 1
	if not stage:
		return fails
	var early_ok: = _early > 0 and int(theirs.get("broken", 0)) >= _early
	print("[nettest] %s  the pane a round broke before the joiner was in is broken on it" % ["PASS" if early_ok else "FAIL"])
	fails += 0 if early_ok else 1
	var staged_ok: = _step >= 2 and _staged >= 2 and int(theirs.get("broken", 0)) == n and n >= 3
	print("[nettest] %s  the pane a round broke and the window a grenade broke with the joiner in are broken on it: %d broken on both" % [
		"PASS" if staged_ok else "FAIL", n])
	fails += 0 if staged_ok else 1
	return fails
