class_name NetHelmet
extends NetPart
















const HELMET_OFF: = preload("res://scripts/units/helmet_off.gd")

enum Ev{OFF = 248, BARE = 249}

var sent: = 0
var applied: = 0



var _stage: = UserArgs.args.has("--nettest-helmet")
var _staged: = -1
var _first_ms: = -1


func event_range() -> Vector2i:
	return Vector2i(248, 249)


func host_physics(_delta: float) -> void :
	if not _stage or _staged >= 0:
		return
	var now: = Time.get_ticks_msec()
	if _first_ms < 0:
		_first_ms = now
	if ng._test_late > 0.0:


		if now - _first_ms < int(ng._test_late * 500.0):
			return
	elif ng._test_t0 < 0 or now - ng._test_t0 < 4000:
		return
	_staged = 0
	HELMET_OFF.always = true
	for o in game.soldiers:
		if _staged >= 4:
			break
		if not is_instance_valid(o):
			continue
		var s: = o as Soldier
		if s.team != 0 or s.dead or s.downed or s.below or s.stowed():
			continue
		s.knock_back(s.global_position + Vector3(0.8, 0.0, 0.6), 7.5, false, Soldier.FLING_ROCKET)
		_staged += 1
	print("[nettest] host: %d men thrown for their helmets" % _staged)


func reset_host() -> void :
	sent = 0


func reset_client() -> void :
	applied = 0




func ev_off(s: Soldier, vel: Vector3, spin: Vector3, g: float) -> void :
	if not ng.is_live():
		return
	var id: = ng.id_of(s)
	if id == 0:
		return
	sent += 1
	ng.rec([Ev.OFF, id, vel, spin, g])


func host_join_events() -> Array:
	var out: Array = []
	for list in [game.soldiers, game.retired]:

		for o in list:
			if not is_instance_valid(o) or not (o as Soldier).helmet_off:
				continue
			var s: = o as Soldier
			var id: = ng.id_of(s)
			if id == 0:
				continue
			var d: = HELMET_OFF.drop_of(s)
			var lying: bool = d != null and d.get("resting") == true
			var xf: = d.global_transform if lying else Transform3D.IDENTITY
			out.append([Ev.BARE, id, lying, xf.origin, xf.basis.get_rotation_quaternion()])
	return out


func apply_event(ev: Array) -> void :
	var s = ng.obj(int(ev[1]))
	if s == null or not is_instance_valid(s) or not (s is Soldier):
		return
	match int(ev[0]):
		Ev.OFF:
			HELMET_OFF.knock(s, ev[2], ev[3], float(ev[4]))
		Ev.BARE:
			HELMET_OFF.lie(s, bool(ev[2]), ev[3], ev[4])
	applied += 1


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.OFF:
			b.put_u32(int(ev[1]))
			NetGame._v3(b, ev[2])
			NetGame._v3(b, ev[3])
			b.put_float(float(ev[4]))
		Ev.BARE:
			b.put_u32(int(ev[1]))
			b.put_u8(1 if ev[2] else 0)
			NetGame._v3(b, ev[3])
			var q: Quaternion = ev[4]
			b.put_float(q.x)
			b.put_float(q.y)
			b.put_float(q.z)
			b.put_float(q.w)


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.OFF:
			var id: = b.get_u32()
			var vel: = NetGame._gv3(b)
			var spin: = NetGame._gv3(b)
			var g: = b.get_float()
			return [code, id, vel, spin, g]
		Ev.BARE:
			var id: = b.get_u32()
			var lying: = b.get_u8() == 1
			var at: = NetGame._gv3(b)
			var x: = b.get_float()
			var y: = b.get_float()
			var z: = b.get_float()
			var w: = b.get_float()
			return [code, id, lying, at, Quaternion(x, y, z, w)]
	return []



func test_report(r: Dictionary) -> void :
	r["helmets_off"] = _bare()
	r["helmet_applied"] = applied
	r["balaclavas"] = _cloth()


func test_finish(last: Dictionary) -> int:
	var host: = _bare()
	var joiner: = int(last.get("helmets_off", 0))



	var ok: = host == 0 or (joiner > 0 and absi(host - joiner) <= maxi(2, host / 5))

	if _stage:
		ok = ok and _staged > 0 and host > 0
	print("[nettest] %s  helmets blown off host %d joiner %d (applied %d, sent %d%s)" % [
		"PASS" if ok else "FAIL", host, joiner, int(last.get("helmet_applied", 0)), sent, 
		", %d thrown for it" % _staged if _stage else ""])

	var hc: = _cloth()
	var jc: = int(last.get("balaclavas", 0))
	var ok2: = hc == jc or (joiner < host and jc <= hc)
	print("[nettest] %s  balaclavas under them host %d joiner %d" % ["PASS" if ok2 else "FAIL", hc, jc])
	return (0 if ok else 1) + (0 if ok2 else 1)


func _cloth() -> int:
	var n: = 0
	for list in [game.soldiers, game.retired]:
		for o in list:
			if not is_instance_valid(o) or not (o as Soldier).helmet_off:
				continue
			var mi: = HELMET_OFF.body_of(o as Soldier)
			if mi != null and mi.get_parent() != null and mi.get_parent().get_node_or_null(^"Balaclava") != null:
				n += 1
	return n


func _bare() -> int:
	var n: = 0
	for list in [game.soldiers, game.retired]:
		for o in list:
			if is_instance_valid(o) and (o as Soldier).helmet_off:
				n += 1
	return n
