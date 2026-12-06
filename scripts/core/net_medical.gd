class_name NetMedical
extends NetPart


















enum Ev{SPAWN = 192, DESPAWN = 193}
enum K{STRETCHER = 30}

const RING: = 8


const NET_DRAG_TEST: = preload("res://scripts/core/net_drag_test.gd")
const KEEPALIVE_MS: = 1000

var _track: = {}
var _rings: = {}


var _hist: Array = []
var _hist_every: = 0


var _judged_rt: = -1
var _t_n: = 0
var _t_ok: = 0
var _t_moving: = 0
var _t_bad: Array = []


func event_range() -> Vector2i:
	return Vector2i(192, 199)


func kinds() -> Array[int]:
	return [K.STRETCHER]




func reset_host() -> void :
	_track.clear()
	_hist.clear()


func host_scan() -> void :
	var seen: = {}
	for st in game.stretchers:
		if st == null or not is_instance_valid(st):
			continue
		var iid: int = st.get_instance_id()
		seen[iid] = true
		if _track.has(iid):
			continue
		var id: = ng.assign_id(st)
		_track[iid] = {"id": id, "last": [], "at": 0}
		ng.rec([Ev.SPAWN, id, {"team": st.team, "state": _state_of(st)}])
	for iid in _track.keys():
		if not seen.has(iid):
			var id: int = _track[iid].id
			_track.erase(iid)
			ng.forget_id(id)
			ng.rec([Ev.DESPAWN, id])


func _state_of(st: Stretcher) -> Array:
	var q: = st.rest.basis.get_rotation_quaternion()
	return [int(st.mode), _ref(st.holder_a), _ref(st.holder_b), _ref(st.casualty), 
		snappedf(st.lift, 0.004), snappedf(st.fold, 0.004), snappedf(st.back_mix, 0.004), 
		st.rest.origin, q]


func _ref(o) -> int:
	return ng.id_of(o) if o != null and is_instance_valid(o) else 0


func host_pack(b: StreamPeerBuffer) -> int:
	var n: = 0
	var now: = Time.get_ticks_msec()
	for iid in _track:
		var e: Dictionary = _track[iid]
		var st = ng.obj(e.id)
		if st == null or not is_instance_valid(st):
			continue
		var s: = _state_of(st)
		if s == e.last and now - int(e.at) < KEEPALIVE_MS:
			continue
		e.last = s
		e.at = now
		b.put_u32(e.id)
		b.put_u8(K.STRETCHER)
		_put_state(b, s)
		n += 1
	return n


func host_physics(_delta: float) -> void :
	if NET_DRAG_TEST.on and ng.is_live():
		NET_DRAG_TEST.host_tick(game, _delta)
	if not ng.test_running():
		return
	_hist_every += 1
	if _hist_every % 6 == 0:
		_hist.append([ng.tick_usec(), summary()])
		if _hist.size() > 900:
			_hist.pop_front()
	_judge_latest()


func _judge_latest() -> void :
	var r: Dictionary = ng._test_last
	if r.is_empty() or not r.has("med_sum"):
		return
	var rt: = int(r.get("rt", 0))
	if rt == _judged_rt:
		return
	_judged_rt = rt
	var host: = _hist_at(rt)
	if host == "":
		return
	_t_n += 1
	if host == str(r.med_sum):
		_t_ok += 1
		if not host.begins_with("ground %d side 0 pair 0 back 0 | holding 0 lying 0 "
				%int(r.get("med_n", 0))):
			_t_moving += 1
	elif _t_bad.size() < 4:
		_t_bad.append([host, str(r.med_sum)])


func host_join_events() -> Array:
	var out: Array = []
	for iid in _track:
		var e: Dictionary = _track[iid]
		var st = ng.obj(e.id)
		if st != null and is_instance_valid(st):
			out.append([Ev.SPAWN, e.id, {"team": st.team, "state": _state_of(st)}])
	return out




func reset_client() -> void :
	_rings.clear()


func client_unpack(_kind: int, id: int, t: int, b: StreamPeerBuffer) -> void :
	var s: = _get_state(b)
	if not _rings.has(id):
		_rings[id] = []
	var ring: Array = _rings[id]
	ring.append([t, s])
	if ring.size() > RING:
		ring.pop_front()





func client_physics(rt: int) -> void :
	if NET_DRAG_TEST.on:
		NET_DRAG_TEST.client_tick(game, game.get_physics_process_delta_time())
	for id in _rings:
		var st = ng.obj(id)
		if not (st is Stretcher):
			continue
		var ring: Array = _rings[id]
		var pick = null
		while not ring.is_empty() and int(ring[0][0]) <= rt:
			pick = ring.pop_front()
		if pick != null:
			_apply(st, pick[1])


func apply_event(ev: Array) -> void :
	match int(ev[0]):
		Ev.SPAWN:
			var id: = int(ev[1])
			if ng.obj(id) != null:
				return
			var d: Dictionary = ev[2]
			var st: = Stretcher.new()
			st.team = int(d.get("team", 0))
			game.add_child(st)
			game.stretchers.append(st)
			ng.bind(id, st)
			if d.has("state"):
				_apply(st, d.state)
		Ev.DESPAWN:
			var id: = int(ev[1])
			var o = ng.obj(id)
			ng.unbind(id)
			_rings.erase(id)
			if o != null and is_instance_valid(o):
				game.stretchers.erase(o)
				(o as Node).queue_free()


func _apply(st: Stretcher, s: Array) -> void :
	st.mode = int(s[0])
	st.holder_a = _soldier(int(s[1]))
	st.holder_b = _soldier(int(s[2]))
	st.casualty = _soldier(int(s[3]))
	st.lift = float(s[4])
	st.fold = float(s[5])
	st.back_mix = float(s[6])
	st.rest = Transform3D(Basis(s[8] as Quaternion), s[7])

	if st.mode == Stretcher.Mode.BACK:
		st.sling_from = st.rest


	var at: Vector3 = st.rest.origin
	if st.mode != Stretcher.Mode.GROUND and st.holder_a != null and is_instance_valid(st.holder_a):
		at = st.holder_a.global_position
	TunnelNet.relayer(st, TunnelNet.fx_layer(at))


func _soldier(id: int) -> Soldier:
	if id == 0:
		return null
	var o = ng.obj(id)
	return o as Soldier if o is Soldier else null




func _put_state(b: StreamPeerBuffer, s: Array) -> void :
	b.put_u8(int(s[0]))
	b.put_u32(int(s[1]))
	b.put_u32(int(s[2]))
	b.put_u32(int(s[3]))
	b.put_u8(clampi(roundi(float(s[4]) * 255.0), 0, 255))
	b.put_u8(clampi(roundi(float(s[5]) * 255.0), 0, 255))
	b.put_u8(clampi(roundi(float(s[6]) * 255.0), 0, 255))
	NetGame.put_v3(b, s[7])
	var q: Quaternion = s[8]
	b.put_half(q.x)
	b.put_half(q.y)
	b.put_half(q.z)
	b.put_half(q.w)


func _get_state(b: StreamPeerBuffer) -> Array:
	var mode: = b.get_u8()
	var ha: = b.get_u32()
	var hb: = b.get_u32()
	var c: = b.get_u32()
	var lift: = b.get_u8() / 255.0
	var fold: = b.get_u8() / 255.0
	var back: = b.get_u8() / 255.0
	var at: = NetGame.get_v3(b)
	var q: = Quaternion(b.get_half(), b.get_half(), b.get_half(), b.get_half())
	q = q.normalized() if q.length_squared() > 0.0001 else Quaternion.IDENTITY
	return [mode, ha, hb, c, lift, fold, back, at, q]


func put_event(b: StreamPeerBuffer, ev: Array) -> void :
	match int(ev[0]):
		Ev.SPAWN:
			b.put_u32(ev[1])
			b.put_var(ev[2], false)
		Ev.DESPAWN:
			b.put_u32(ev[1])


func get_event(code: int, b: StreamPeerBuffer) -> Array:
	match code:
		Ev.SPAWN:
			var id: = b.get_u32()
			var d = b.get_var(false)
			return [code, id, d if d is Dictionary else {}]
		Ev.DESPAWN:
			return [code, b.get_u32()]
	return [code]







func summary() -> String:
	var modes: = [0, 0, 0, 0, 0]
	var holding: = 0
	var lying: = 0
	for st in game.stretchers:
		if st != null and is_instance_valid(st):
			modes[clampi(int(st.mode), 0, modes.size() - 1)] += 1
	for s in game.soldiers:
		if s == null or not is_instance_valid(s) or s.retired:
			continue
		if s.stretcher_role != Soldier.StretcherRole.NONE:
			holding += 1
		if s.on_stretcher != null:
			lying += 1
	return "ground %d side %d pair %d back %d | holding %d lying %d | rolls %s" % [
		modes[0], modes[1], modes[2], modes[3], holding, lying, " ".join(_rolls())]


func _rolls() -> Array:
	var out: Array = []
	var tents: = _tents(-1)
	tents.sort_custom( func(x: Facility, y: Facility) -> bool:
		if x.team != y.team:
			return x.team < y.team
		return x.global_position.x < y.global_position.x)
	for f: Facility in tents:
		out.append("t%d:%d" % [f.team, f.medic_count()])
	return out



func _tents(team: int) -> Array:
	var out: Array = []
	var net = game.get("supply")
	if net == null:
		return out
	for f in net.facilities:
		if is_instance_valid(f) and f.kind == Facility.Kind.MEDIC_TENT and f.built\
		and (team < 0 or f.team == team):
			out.append(f)
	return out


func test_report(r: Dictionary) -> void :
	r["med_sum"] = summary()
	r["med_n"] = game.stretchers.size()
	NET_DRAG_TEST.report(game, r)


func test_finish(last: Dictionary) -> int:
	_judge_latest()
	var drag_fails: int = NET_DRAG_TEST.finish(last)
	var host_n: = 0
	for st in game.stretchers:
		if st != null and is_instance_valid(st):
			host_n += 1
	if host_n == 0 and int(last.get("med_n", 0)) == 0 and _t_n == 0:
		print("[nettest] SKIP  stretchers: no medic tent in this run (--medictest)")
		return drag_fails
	var ok: = _t_n >= 10 and _t_ok * 100 >= _t_n * 95
	print("[nettest] %s  joiner's stretchers matched the host's: %d of %d reports, %d of them with a stretcher in use%s" % [
		"PASS" if ok else "FAIL", _t_ok, _t_n, _t_moving, 
		"" if _t_n >= 10 else " -- too few to judge; run --nettest=30 or longer"])
	for b in _t_bad:
		print("        host   %s" % str(b[0]))
		print("        joiner %s" % str(b[1]))
	var ok_n: = int(last.get("med_n", -1)) == host_n
	print("[nettest] %s  stretchers on the joiner: %d, host %d" % [
		"PASS" if ok_n else "FAIL", int(last.get("med_n", -1)), host_n])
	var fails: = (0 if ok else 1) + (0 if ok_n else 1) + drag_fails


	var theirs: = _tents(1) if game.cfg != null and game.cfg.versus else []
	if not theirs.is_empty():
		var f: Facility = theirs[0]
		var bought: = str(last.get("cmd_buy", ""))\
		== CommandLayer.TOOL_NAME[CommandLayer.Tool.MEDEVAC]
		var joined: = str(last.get("med_sum", ""))
		var want: = "t1:%d" % Facility.MEDICS_PER_TENT
		var ok_vs: = bought and f.medic_count() == Facility.MEDICS_PER_TENT\
		and joined.contains(want)
		print("[nettest] %s  the joiner bought a medevac man through its command layer (bought: %s) and team 1's tent reads %d of %d on the host; the joiner's last report: rolls %s" % [
			"PASS" if ok_vs else "FAIL", str(last.get("cmd_buy", "")), 
			f.medic_count(), Facility.MEDICS_PER_TENT, joined.get_slice("| rolls ", 1)])
		fails += 0 if ok_vs else 1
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
