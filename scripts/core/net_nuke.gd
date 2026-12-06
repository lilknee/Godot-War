class_name NetNuke
extends NetPart






































enum Ev{CALL = 232, RING = 233, RELEASE = 234, ABORT = 235}

var sent_calls: = 0
var sent_rings: = 0
var sent_releases: = 0
var applied_calls: = 0
var applied_rings: = 0
var applied_releases: = 0
var applied_aborts: = 0

const NET_SILO_TEST: = preload("res://scripts/core/net_silo_test.gd")


func event_range() -> Vector2i:
	return Vector2i(232, 239)


func reset_host() -> void :
	sent_calls = 0
	sent_rings = 0
	sent_releases = 0


func reset_client() -> void :
	applied_calls = 0
	applied_rings = 0
	applied_releases = 0
	applied_aborts = 0


func is_world(code: int) -> bool:
	return code == Ev.RING



func ev_call(n: NukeStrike) -> void :
	if not ng.is_live() or n == null:
		return
	sent_calls += 1
	ng.rec(_call(n))


func _call(n: NukeStrike) -> Array:
	var p: = n.plan()
	return [Ev.CALL, n.gz, n.team, n.seed_v, n.t, n.heading, p[0], p[1], p[2], p[3], 
		int(n.delivery)]



func ev_release(n: NukeStrike) -> void :
	if not ng.is_live() or n == null:
		return
	sent_releases += 1
	ng.rec([Ev.RELEASE, n.released_at, n.rel_from, n.rel_vel])



func ev_abort(n: NukeStrike) -> void :
	if not ng.is_live() or n == null:
		return
	ng.rec([Ev.ABORT, n.seed_v])



func ev_ring(at: Vector3, radius: float, power: float) -> void :
	if not ng.is_live():
		return
	sent_rings += 1
	ng.rec([Ev.RING, at, radius, power])


func host_join_events() -> Array:
	var out: Array = []
	for s in NukeStrike.live:
		var n: = s as NukeStrike
		if n != null and is_instance_valid(n) and not n.done and n.authority and not n.aborted:
			out.append(_call(n))
	return out


func apply_event(ev: Array) -> void :
	match int(ev[0]):
		Ev.CALL:
			applied_calls += 1
			var how: = int(ev[10]) if ev.size() > 10 else 0
			game.spawn_nuke(int(ev[2]), ev[1], int(ev[3]), float(ev[4]), false, ev[5], 
				[float(ev[6]), ev[7], ev[8], float(ev[9])], how, 
				ev[7] if how == NukeStrike.Delivery.MISSILE else Vector3.INF)
		Ev.RING:
			applied_rings += 1
			_ring(ev)
		Ev.RELEASE:
			applied_releases += 1
			var n: = NukeStrike.current()
			if n != null:
				n.net_release(float(ev[1]), ev[2], ev[3])
		Ev.ABORT:
			applied_aborts += 1
			var n: = NukeStrike.current()
			if n != null and n.seed_v == int(ev[1]):
				n.abort("the host's aircraft was shot down")


func apply_world_silently(ev: Array) -> void :
	if int(ev[0]) == Ev.RING:
		applied_rings += 1
		_ring(ev)


func _ring(ev: Array) -> void :
	var at: Vector3 = ev[1]
	var r: = float(ev[2])
	var power: = float(ev[3])
	if power == 0.0:
		game.nuke_trees(at, r)
	else:
		game.nuke_ring(at, r, absf(power), power > 0.0)


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.CALL:
			NetGame._v3(b, ev[1])
			b.put_u8(int(ev[2]))
			b.put_u32(int(ev[3]))
			b.put_float(float(ev[4]))
			NetGame._v3(b, ev[5])
			b.put_float(float(ev[6]))
			NetGame._v3(b, ev[7])
			NetGame._v3(b, ev[8])
			b.put_float(float(ev[9]))
			b.put_u8(int(ev[10]))
		Ev.RING:
			NetGame._v3(b, ev[1])
			b.put_float(float(ev[2]))
			b.put_float(float(ev[3]))
		Ev.RELEASE:
			b.put_float(float(ev[1]))
			NetGame._v3(b, ev[2])
			NetGame._v3(b, ev[3])
		Ev.ABORT:
			b.put_u32(int(ev[1]))


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.CALL:
			var at: = NetGame._gv3(b)
			var team: = b.get_u8()
			var s: = b.get_u32()
			var t: = b.get_float()
			var way: = NetGame._gv3(b)
			var t_rel: = b.get_float()
			var from: = NetGame._gv3(b)
			var vel: = NetGame._gv3(b)
			var was: = b.get_float()
			var how: = b.get_u8()
			return [code, at, team, s, t, way, t_rel, from, vel, was, how]
		Ev.RING:
			var at: = NetGame._gv3(b)
			var r: = b.get_float()
			var p: = b.get_float()
			return [code, at, r, p]
		Ev.RELEASE:
			var at_t: = b.get_float()
			var from: = NetGame._gv3(b)
			var vel: = NetGame._gv3(b)
			return [code, at_t, from, vel]
		Ev.ABORT:
			return [code, b.get_u32()]
	return []


func host_physics(delta: float) -> void :
	if NET_SILO_TEST.on and ng.test_running() and Net.is_host() and ng.is_live():
		NET_SILO_TEST.host_tick(game, delta)


func client_physics(_rt: int) -> void :
	if NET_SILO_TEST.on and Net.is_client():
		NET_SILO_TEST.child_tick(game)


func test_report(r: Dictionary) -> void :
	r["nuke_calls"] = applied_calls
	r["nuke_rings"] = applied_rings
	r["nuke_releases"] = applied_releases
	NET_SILO_TEST.report(r)


func test_finish(last: Dictionary) -> int:
	var silo: int = NET_SILO_TEST.finish(last)
	if sent_calls == 0:
		return silo
	var calls: = int(last.get("nuke_calls", 0))
	var rings: = int(last.get("nuke_rings", 0))
	var rels: = int(last.get("nuke_releases", 0))

	var ok: = calls >= sent_calls and rings >= sent_rings - 1 and rels >= sent_releases
	print("[nettest] %s  nuke: host called %d, released %d, %d rings; joiner started %d, released %d, applied %d rings" % [
		"PASS" if ok else "FAIL", sent_calls, sent_releases, sent_rings, calls, rels, rings])
	return (0 if ok else 1) + silo
