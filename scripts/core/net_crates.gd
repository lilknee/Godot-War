class_name NetCrates
extends NetPart

















enum Ev{PUT = 224, GONE = 225}
enum K{CRATE = 34}

const RING: = 8
const KEEPALIVE_MS: = 1000

var _track: = {}
var _rings: = {}

var _hist: Array = []
var _hist_every: = 0
var _judged_rt: = -1
var _t_n: = 0
var _t_ok: = 0
var _t_with: = 0
var _t_bad: Array = []


func event_range() -> Vector2i:
	return Vector2i(224, 231)


func kinds() -> Array[int]:
	return [K.CRATE]




func reset_host() -> void :
	_track.clear()
	_hist.clear()


func host_scan() -> void :
	var seen: = {}
	for c in game.crates:
		if not is_instance_valid(c) or not (c as AmmoCrate).on_ground():
			continue
		var iid: int = c.get_instance_id()
		seen[iid] = true
		if _track.has(iid):
			continue
		var id: = ng.assign_id(c)
		_track[iid] = {"id": id, "n": int(c.charges), "at": Time.get_ticks_msec()}
		ng.rec([Ev.PUT, id, _state(c)])
	for iid in _track.keys():
		if seen.has(iid):
			continue
		var id: int = _track[iid].id
		var o = ng.obj(id)
		var spent: bool = o == null or not is_instance_valid(o) or (o as AmmoCrate).spent()
		_track.erase(iid)
		ng.forget_id(id)
		ng.rec([Ev.GONE, id, spent])


func _state(c: AmmoCrate) -> Dictionary:
	return {"team": c.team, "at": c.global_position, "yaw": c.rotation.y, 
		"n": c.charges, "truck": c.depot != null}


func host_pack(b: StreamPeerBuffer) -> int:
	var n: = 0
	var now: = Time.get_ticks_msec()
	for iid in _track:
		var e: Dictionary = _track[iid]
		var c = ng.obj(e.id)
		if c == null or not is_instance_valid(c):
			continue
		var have: = int(c.charges)
		if have == int(e.n) and now - int(e.at) < KEEPALIVE_MS:
			continue
		e.n = have
		e.at = now
		b.put_u32(e.id)
		b.put_u8(K.CRATE)
		b.put_u8(clampi(have, 0, 255))
		n += 1
	return n


func host_join_events() -> Array:
	var out: Array = []
	for iid in _track:
		var e: Dictionary = _track[iid]
		var c = ng.obj(e.id)
		if c != null and is_instance_valid(c):
			out.append([Ev.PUT, e.id, _state(c)])
	return out


func host_physics(_delta: float) -> void :
	if not ng.test_running():
		return
	_hist_every += 1
	if _hist_every % 6 == 0:
		_hist.append([ng.tick_usec(), summary()])
		if _hist.size() > 900:
			_hist.pop_front()
	_judge_latest()




func reset_client() -> void :
	_rings.clear()


func client_unpack(_kind: int, id: int, t: int, b: StreamPeerBuffer) -> void :
	var n: = b.get_u8()
	if not _rings.has(id):
		_rings[id] = []
	var ring: Array = _rings[id]
	ring.append([t, n])
	if ring.size() > RING:
		ring.pop_front()



func client_physics(rt: int) -> void :
	for id in _rings:
		var c = ng.obj(id)
		if not (c is AmmoCrate) or not is_instance_valid(c):
			continue
		var ring: Array = _rings[id]
		var pick = null
		while not ring.is_empty() and int(ring[0][0]) <= rt:
			pick = ring.pop_front()
		if pick != null and int(pick[1]) != (c as AmmoCrate).charges and int(pick[1]) > 0:
			(c as AmmoCrate).show_charges(int(pick[1]))


func apply_event(ev: Array) -> void :
	match int(ev[0]):
		Ev.PUT:
			var id: = int(ev[1])
			if ng.obj(id) != null:
				return
			var d: Dictionary = ev[2]
			var at: Vector3 = d.get("at", Vector3.ZERO)
			var c: = AmmoCrate.new()
			c.name = "NetCrate%d" % id
			game.add_child(c)
			c.setup(int(d.get("team", 0)), at)
			c.cosmetic = true
			c.place(at)
			c.rotation.y = float(d.get("yaw", 0.0))
			c.show_charges(maxi(int(d.get("n", 1)), 1))
			if bool(d.get("truck", false)):
				c.depot = game
			game.crates.append(c)
			ng.bind(id, c)
		Ev.GONE:
			var id: = int(ev[1])
			var o = ng.obj(id)
			ng.unbind(id)
			_rings.erase(id)
			if o != null and is_instance_valid(o):
				game.crates.erase(o)
				if bool(ev[2]):
					(o as AmmoCrate).vanish()
				else:
					(o as Node).queue_free()




func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.PUT:
			b.put_u32(ev[1])
			b.put_var(ev[2], false)
		Ev.GONE:
			b.put_u32(ev[1])
			b.put_u8(1 if ev[2] else 0)


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.PUT:
			var id: = b.get_u32()
			var d = b.get_var(false)
			return [code, id, d if d is Dictionary else {}]
		Ev.GONE:
			var id: = b.get_u32()
			return [code, id, b.get_u8() != 0]
	return [code]







func summary() -> String:
	var boxes: = 0
	var charges: = 0
	var truck: = 0
	for c in game.crates:
		if not is_instance_valid(c) or c.carried_by != null or c.charges <= 0:
			continue
		boxes += 1
		charges += int(c.charges)
		if c.depot != null:
			truck += 1
	var drilling: = 0
	for s in game.soldiers:
		if s != null and is_instance_valid(s) and not s.retired and s.crate_drill:
			drilling += 1
	return "boxes %d charges %d truck %d | drilling %d" % [boxes, charges, truck, drilling]


func test_report(r: Dictionary) -> void :
	r["crate_sum"] = summary()



	var props: = 0
	for s in game.soldiers:
		if s != null and is_instance_valid(s) and s._box_prop != null and s._mag_prop != null:
			props += 1
	r["crate_props"] = props


func _judge_latest() -> void :
	var r: Dictionary = ng._test_last
	if r.is_empty() or not r.has("crate_sum"):
		return
	var rt: = int(r.get("rt", 0))
	if rt == _judged_rt:
		return
	_judged_rt = rt
	var host: = _hist_at(rt)
	if host == "":
		return
	_t_n += 1
	if host == str(r.crate_sum):
		_t_ok += 1
		if not host.begins_with("boxes 0 "):
			_t_with += 1
	elif _t_bad.size() < 4:
		_t_bad.append([host, str(r.crate_sum)])


func test_finish(_last: Dictionary) -> int:
	_judge_latest()
	if _t_n == 0:
		print("[nettest] SKIP  ammunition boxes: nothing stable enough to judge in this run")
		return 0
	var ok: = _t_n >= 10 and _t_ok * 100 >= _t_n * 90
	print("[nettest] %s  joiner's boxes on the ground and men at them matched the host's: %d of %d reports, %d of them with a box down%s" % [
		"PASS" if ok else "FAIL", _t_ok, _t_n, _t_with, 
		"" if _t_n >= 10 else " -- too few to judge; run --nettest=30 or longer"])
	for b in _t_bad:
		print("        host   %s" % str(b[0]))
		print("        joiner %s" % str(b[1]))
	var unloads: = 0
	for v in game.vehicles:
		if is_instance_valid(v) and v.ammo != null:
			unloads += v.ammo.unloads
	var fails: = 0 if ok else 1
	if unloads == 0:
		print("[nettest] SKIP  the drill's props on the joiner: no box came out of a truck (--ammotest)")
	else:
		var props: = int(_last.get("crate_props", 0))
		var ok_p: = props >= 1
		print("[nettest] %s  the drill's props on the joiner: %d men with the box and the magazine built (the host's trucks set down %d)"
			%["PASS" if ok_p else "FAIL", props, unloads])
		fails += 0 if ok_p else 1
	return fails



func _hist_at(rt: int) -> String:
	var before: = ""
	var after: = ""
	for e in _hist:
		if int(e[0]) <= rt - 300000:
			before = str(e[1])
		elif int(e[0]) >= rt + 300000:
			after = str(e[1])
			break
	return before if before != "" and before == after else ""
