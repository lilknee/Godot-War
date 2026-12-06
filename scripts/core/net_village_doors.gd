class_name NetVillageDoors
extends NetPart





















const VDOORS: = preload("res://scripts/world/village_doors.gd")
const KICK: = preload("res://scripts/units/door_kick.gd")

enum Ev{KICK = 122, OPEN = 123}
static var stage: = UserArgs.args.has("--nettest-vdoors")

var _kicking: Array = []

var kicks_seen: = 0
var _step: = 0
var _t: = 0.0
var _early: = 0
var _staged: = 0
var _kicker: Soldier = null
var _door2 = null
var _was: Array = []


func event_range() -> Vector2i:
	return Vector2i(Ev.KICK, Ev.OPEN)


func is_world(code: int) -> bool:
	return code == Ev.OPEN


func reset_host() -> void :
	_step = 0
	_t = 0.0
	_early = 0
	_staged = 0
	_kicker = null
	_door2 = null
	_was.clear()


func reset_client() -> void :
	_kicking.clear()


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	b.put_u16(int(ev[1]))
	if int(ev[0]) == Ev.KICK:
		b.put_u32(int(ev[2]))
	else:
		b.put_8(int(ev[2]))


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	var id: = b.get_u16()
	if code == Ev.KICK:
		return [code, id, b.get_u32()]
	return [code, id, b.get_8()]


func apply_event(ev: Array) -> void :
	_apply(ev, false)


func apply_world_silently(ev: Array) -> void :
	_apply(ev, true)


func _apply(ev: Array, at_once: bool) -> void :
	var arena = game.get("arena")
	var v = VDOORS.of(arena)
	if v == null:
		return
	var id: = int(ev[1])
	if id < 0 or id >= v.doors.size():
		return
	var d = v.doors[id]
	if int(ev[0]) == Ev.KICK:
		if at_once:
			return
		var s = ng.obj(int(ev[2]))
		if s == null or not is_instance_valid(s) or not (s is Soldier):
			return
		var a: = KICK.Act.new()
		a.door = d
		a.from = (s as Soldier).global_position
		var side: = 1.0 if (a.from - d.centre).dot(d.normal) >= 0.0 else -1.0
		a.face = - d.normal * side
		a.spot = a.from
		(s as Soldier).dk_act = a
		if not _kicking.has(s):
			_kicking.append(s)
		kicks_seen += 1
		return

	var from: Vector3 = d.centre - d.normal * float(signi(int(ev[2])))
	if v.open(d, from, at_once) and not at_once:
		v.bang(d, false, false)



func client_physics(_rt: int) -> void :
	if _kicking.is_empty():
		return
	var dt: = game.get_physics_process_delta_time()
	var i: = _kicking.size() - 1
	while i >= 0:
		var s = _kicking[i]
		if s == null or not is_instance_valid(s) or (s as Soldier).dk_act == null:
			_kicking.remove_at(i)
			i -= 1
			continue
		var a = (s as Soldier).dk_act
		a.t += dt
		if a.t >= KICK.TO - KICK.FROM:
			(s as Soldier).dk_act = null
			_kicking.remove_at(i)
		i -= 1



func host_join_events() -> Array:
	var out: Array = []
	var v = VDOORS.of(game.get("arena"))
	if v == null:
		return out
	for e: Array in v.opened():
		out.append([Ev.OPEN, int(e[0]), int(e[1])])
	return out





func _state() -> Array:
	var v = VDOORS.of(game.get("arena"))
	if v == null:
		return [0, 0, 0]
	var open_ids: = PackedInt32Array()
	var shut: = 0
	for d in v.doors:
		if d.shut and d.shown:
			shut += 1
		elif d.shown and absf(d.target - PI) > 0.001:
			open_ids.append(d.id)
	return [shut, hash(open_ids), v.doors.size()]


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



func _shut_door(skip: Array):
	var v = VDOORS.of(game.get("arena"))
	if v == null:
		return null
	for d in v.doors:
		if d.shut and d.shown and not skip.has(d):
			return d
	return null




func host_physics(delta: float) -> void :
	if not stage or not VDOORS.on:
		return
	var v = VDOORS.of(game.get("arena"))
	if v == null:
		return
	if _step == 0:
		var d = _shut_door([])
		if d == null:
			return
		_step = 1
		var did: bool = v.open(d, d.centre + d.normal)
		if did:
			v.tell_open(d)
		_early = 1 if did else 0
		print("[netvdoors] host: door %d pushed open %s: %s" % [d.id, "before the joiner is in" if not ng.is_live()
			else "with the joiner in already", "open" if did else "STILL SHUT"])


		_door2 = _shut_door([])
		if _door2 != null:
			for s in game.get("soldiers"):
				if s is Soldier and is_instance_valid(s) and not s.dead and not s.downed and s.brain != null:
					_kicker = s
					break


		if _kicker == null and _door2 != null and game.has_method("spawn_rts_infantry"):
			var sb = game.spawn_rts_infantry(0, _door2.centre + _door2.normal * 6.0)
			if sb != null and is_instance_valid(sb) and sb.get("body") is Soldier:
				_kicker = sb.body
				print("[netvdoors] host: no man on the map yet: one raised 6 m out from door %d" % _door2.id)
		if _kicker != null:
			var at: Vector3 = _door2.centre + _door2.normal * 6.0
			_kicker.global_position = Vector3(at.x, _kicker.global_position.y, at.z)
			_kicker.velocity = Vector3.ZERO
			_kicker.brain.clear_order(true)
			_kicker.brain.take_order(_kicker.global_position, null, 0.5, true)
			print("[netvdoors] host: man %s stood 6 m out from door %d before the joiner is in" % [_kicker.name, _door2.id])
		return
	if ng._test_reports < 1:
		return
	_t += delta
	if _step == 1 and _t > 2.0:
		_step = 2
		var d2 = _door2


		if _kicker == null or not is_instance_valid(_kicker) or _kicker.dead:
			_kicker = null
			var best: = INF
			for sd in game.get("soldiers"):
				if not (sd is Soldier) or not is_instance_valid(sd) or sd.dead or sd.downed or sd.brain == null:
					continue
				for dd in v.doors:
					if not dd.shut or not dd.shown:
						continue
					var dist: float = (sd as Soldier).global_position.distance_to(dd.centre)
					if dist < best and dist < 45.0:
						best = dist
						_kicker = sd
						d2 = dd
			if _kicker != null:
				print("[netvdoors] host: no man stood out at the start; man %s, %.0f m from door %d, sent through it" % [
					_kicker.name, best, d2.id])
		if d2 == null or not d2.shut:
			return
		_door2 = d2

		if _kicker != null and is_instance_valid(_kicker) and not _kicker.dead:
			_kicker.brain.take_order(d2.centre - d2.normal * 2.0, null, 0.5, true)
			print("[netvdoors] host: man %s sent through door %d (%.1f m out)" % [_kicker.name, d2.id, 
				(_kicker.global_position - d2.centre).dot(d2.normal)])
		var d3 = _shut_door([d2])
		if d3 != null:
			game.on_explosion(d3.centre + d3.normal * 3.0 + Vector3.UP * 0.3, -1, Vector3.UP, 1.0, ExplosionFX.Kind.GRENADE)
			_staged += 1 if not d3.shut else 0
			print("[netvdoors] host: a grenade by door %d: %s" % [d3.id, "thrown open" if not d3.shut else "STILL SHUT"])
	if _step == 2 and (_t > 40.0 or KICK.landed > 0 and _t > 6.0):
		_step = 3
		print("[netvdoors] host: kicks begun %d, landed %d, doors kicked open %d" % [KICK.begun, KICK.landed, 
			VDOORS.kicked])
		_staged += 1 if KICK.landed > 0 else 0


func test_report(r: Dictionary) -> void :
	var st: = _state()
	if int(st[2]) == 0:
		return
	r["vdoors"] = {"shut": int(st[0]), "digest": int(st[1]), "doors": int(st[2]), "kicks": kicks_seen, "lie": _lies()}





func _lies() -> Dictionary:
	var out: = {}
	var v = VDOORS.of(game.get("arena"))
	if v == null:
		return out
	for d in v.doors:
		if int(d.flat) == 0 or not d.shown:
			continue

		var mid: Vector3 = v._flat_pose(d, d.flat_rest, 1.0) * Vector3(0.0, VDOORS.LEAF_FOOT + VDOORS.LEAF_LEN * 0.5, 
			VDOORS.HINGE.z)
		out[str(d.id)] = [int(d.flat), roundi(float(d.flat_rest) * 1000.0), roundi(float(d.flat_yaw) * 1000.0), 
			roundi(mid.x * 100.0), roundi(mid.y * 100.0), roundi(mid.z * 100.0)]
	return out


func test_finish(last: Dictionary) -> int:
	var st: = _state()
	if int(st[2]) == 0:
		print("[nettest] SKIP  the village houses' doors: none on this map")
		return 0
	var theirs: Dictionary = last.get("vdoors", {})
	var fails: = 0
	var same: bool = int(theirs.get("doors", -1)) == int(st[2])
	print("[nettest] %s  the joiner hung the host's village doors: %d there, %d here" % ["PASS" if same else "FAIL", 
		int(theirs.get("doors", -1)), int(st[2])])
	fails += 0 if same else 1
	var rt: = int(last.get("rt", 0))
	var digest: = int(st[1])
	var n: = int(st[0])
	for k in range(_was.size() - 1, -1, -1):
		if int(_was[k][0]) <= rt:
			digest = int(_was[k][1])
			n = int(_was[k][2])
			break
	var ok: = int(theirs.get("digest", 0)) == digest
	print("[nettest] %s  the doors open on the joiner are the ones open on the host: %d shut there, %d here" % [
		"PASS" if ok else "FAIL", int(theirs.get("shut", -1)), n])
	fails += 0 if ok else 1

	var lies_there: Dictionary = theirs.get("lie", {})
	var lies_here: = _lies()
	var lie_same: = 0
	var lie_diff: = PackedStringArray()
	for id in lies_there:
		if not lies_here.has(id):
			continue
		if lies_here[id] == lies_there[id]:
			lie_same += 1
		else:
			lie_diff.append("%s %s / %s" % [id, str(lies_here[id]), str(lies_there[id])])
	if VDOORS.knock_flat:
		var lie_ok: = lie_diff.is_empty() and lie_same > 0
		print("[nettest] %s  the doors knocked flat lie on the joiner as on the host: %d the same%s" % [
			"PASS" if lie_ok else ("SKIP" if lie_same == 0 and lie_diff.is_empty() else "FAIL"), lie_same, 
			(", differ: " + "; ".join(lie_diff)) if not lie_diff.is_empty() else ""])
		fails += 0 if lie_ok or (lie_same == 0 and lie_diff.is_empty()) else 1
	if not stage:
		return fails
	var early_ok: = _early > 0
	print("[nettest] %s  the door pushed open before the joiner was in is open on it" % ["PASS" if early_ok and ok else "FAIL"])
	fails += 0 if early_ok and ok else 1
	var kick_ok: = KICK.landed > 0 and int(theirs.get("kicks", 0)) > 0
	print("[nettest] %s  the host's man kicked a door open and the joiner played his kick: %d landed, %d seen there" % [
		"PASS" if kick_ok else "FAIL", KICK.landed, int(theirs.get("kicks", 0))])
	fails += 0 if kick_ok else 1
	return fails
