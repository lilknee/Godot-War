class_name NetScud
extends NetPart





















const KIND: = 70
const TAIL_MS: = 2500

static var stage: = UserArgs.args.has("--nettest-scud")


var _active: = {}
var _t: = 6.0
var _staged: = false
var _scud = null

var _state: = {}
var _drawn: = {}
var _usec: = 0

var seen_erect: = 0.0
var seen_jacks: = 0.0
var seen_cap_off: = false
var seen_missiles: = 0
var seen_kind: = false
var seen_hold: = false


var seen_marked: = false


func kinds() -> Array[int]:
	return [KIND]


func reset_host() -> void :
	_active.clear()
	_t = 6.0
	_staged = false
	_scud = null


func reset_client() -> void :
	_state.clear()
	_drawn.clear()
	_usec = 0




func host_pack(b: StreamPeerBuffer) -> int:
	var n: = 0
	var now: = Time.get_ticks_msec()
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or not (v.launcher is ScudLauncher):
			continue
		var L: ScudLauncher = v.launcher
		var id: int = ng.assign_id(v)
		var rec: Dictionary = L.launch_rec
		var flying: = not rec.is_empty() and now - int(rec.get("ms", 0)) < int((float(rec.get("fly", 0.0)) + 3.0) * 1000.0)
		var out: = L.stance != ScudLauncher.Stance.TRAVEL or L.jack_p > 0.0 or L.erect_p > 0.0 or not L.cap_on\
		or flying
		if out:
			_active[id] = now
		elif now - int(_active.get(id, -100000)) > TAIL_MS:
			continue
		var st: = L.net_state()
		b.put_u32(id)
		b.put_u8(KIND)
		b.put_u8(int(st[0]))
		b.put_half(minf(float(st[1]), 600.0))
		b.put_half(float(st[2]))
		b.put_half(float(st[3]))
		b.put_u8((1 if bool(st[4]) else 0) | (clampi(int(st[5]), 0, 7) << 1))
		b.put_u8(int(st[6]))
		b.put_u16(int(rec.get("n", 0)) if flying else 0)
		if flying:
			var f: Vector3 = rec["from"]
			var a: Vector3 = rec["axis"]
			var to: Vector3 = rec["to"]
			b.put_float(f.x)
			b.put_float(f.y)
			b.put_float(f.z)
			b.put_half(a.x)
			b.put_half(a.y)
			b.put_half(a.z)
			b.put_float(to.x)
			b.put_float(to.y)
			b.put_float(to.z)
			b.put_half(float(rec["fly"]))
			b.put_u32(clampi(now - int(rec["ms"]), 0, 600000))
		n += 1
	return n



func host_physics(delta: float) -> void :
	if not stage or game.get("arena") == null or (game.soldiers as Array).is_empty():
		return
	if not _staged:


		var t0: int = int(ng.get("_test_t0")) if ng.get("_test_t0") != null else -1
		if t0 < 0 or Time.get_ticks_msec() - t0 < 8000:
			return
		_staged = true
		var at: Vector3 = game._home(0) - game._inward(0) * 22.0
		_scud = game.spawn_rts_vehicle(0, at, Vehicle.Kind.SCUD)
		if _scud != null and _scud.launcher is ScudLauncher:
			_scud.hp = 100000.0
			print("[netscud] staged a Scud at %v (side 0)" % at)
		else:
			print("[netscud] could not stage a Scud: %s" % str(_scud))
		return
	if _scud == null or not is_instance_valid(_scud) or not (_scud.launcher is ScudLauncher):
		return
	var L: ScudLauncher = _scud.launcher
	if L.missions == 0 and L.state == GradLauncher.State.IDLE:
		var to: Vector3 = _scud.global_position + (game._inward(0) as Vector3) * 260.0
		if L.fire_mission(Vector3(to.x, 0.0, to.z), ScudLauncher.SCUD_SHEAF):
			print("[netscud] fire mission 260 m ahead")
		else:
			print("[netscud] the staged mission was refused: %s" % L.refusal(to))
			L.missions = 1




func client_unpack(kind: int, id: int, t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND:
		return
	var d: Dictionary = _state.get(id, {})
	d["st"] = b.get_u8()
	d["st_t"] = b.get_half()
	d["jp"] = b.get_half()
	d["ep"] = b.get_half()
	var fl: = b.get_u8()
	d["cap"] = (fl & 1) != 0
	d["rounds"] = (fl >> 1) & 7
	d["state"] = b.get_u8()
	d["fresh"] = true
	var n: = b.get_u16()
	if n > 0:
		var f: = Vector3(b.get_float(), b.get_float(), b.get_float())
		var a: = Vector3(b.get_half(), b.get_half(), b.get_half())
		var to: = Vector3(b.get_float(), b.get_float(), b.get_float())
		var fly: = b.get_half()
		var age: = b.get_u32()
		if int(d.get("n", 0)) != n:
			d["n"] = n
			d["from"] = f
			d["axis"] = a
			d["to"] = to
			d["fly"] = fly
			d["launch_t"] = t - age
	_state[id] = d



func client_physics(rt: int) -> void :
	var now: = Time.get_ticks_usec()
	var dt: = clampf(float(now - _usec) * 1e-06, 0.0, 0.1) if _usec > 0 else 0.0
	_usec = now
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or not (v.launcher is ScudLauncher):
			continue
		seen_kind = true
		var L: ScudLauncher = v.launcher
		var id: int = ng.id_of(v)
		var d: Dictionary = _state.get(id, {})
		if d.is_empty():
			continue
		if bool(d.get("fresh", false)):
			d["fresh"] = false
			L.net_apply(int(d["st"]), float(d["st_t"]), float(d["jp"]), float(d["ep"]), bool(d["cap"]), 
				int(d["rounds"]), int(d["state"]))
		else:
			L.net_advance(dt)
		seen_erect = maxf(seen_erect, L.erect_p)
		seen_jacks = maxf(seen_jacks, L.jack_p)
		seen_hold = seen_hold or L.stance == ScudLauncher.Stance.HOLD
		seen_cap_off = seen_cap_off or not L.cap_on
		var n: = int(d.get("n", 0))
		if n > 0 and int(_drawn.get(id, 0)) != n and rt >= int(d.get("launch_t", 0)):
			_drawn[id] = n
			var age: = float(rt - int(d["launch_t"])) * 0.001
			if age < float(d["fly"]):
				var m: = ScudMissile.new()
				m.net_cosmetic = true
				m.setup(game, v, int(v.team), d["from"], d["axis"], d["to"], float(d["fly"]), age)
				game.add_child(m)
				seen_missiles += 1
				seen_marked = seen_marked or CondensationDomeFX.is_scud(d["to"])




func test_report(r: Dictionary) -> void :
	if not stage:
		return
	r["scud"] = [seen_kind, seen_jacks, seen_erect, seen_hold, seen_cap_off, seen_missiles, seen_marked]


func test_finish(last: Dictionary) -> int:
	if not stage:
		return 0
	var e = last.get("scud")
	if not (e is Array) or (e as Array).size() < 6:
		print("[nettest] FAIL  THE SCUD: the joiner sent no report")
		return 1
	var fails: = 0
	var host_launched: = 0
	if _scud != null and is_instance_valid(_scud) and _scud.launcher is ScudLauncher:
		host_launched = (_scud.launcher as ScudLauncher).launches
	var lines: = [
		[bool(e[0]), "THE SCUD on the joiner's screen as a Scud (its own launcher)"], 
		[float(e[1]) >= 0.99, "...its jacks drawn down (%.2f of their stroke)" % float(e[1])], 
		[float(e[2]) >= 0.99, "...its canister drawn upright (%.2f of its stroke)" % float(e[2])], 
		[bool(e[3]), "...its countdown held upright"], 
		[bool(e[4]), "...its cap drawn blown off"], 
		[int(e[5]) >= host_launched and host_launched >= 1, 
			"...its missile drawn in the air (%d drawn, %d launched on the host)" % [int(e[5]), host_launched]], 
	]
	if e.size() >= 7:
		lines.append([bool(e[6]) or not CondensationDomeFX.scud_on, 
			"...the ground it came down on marked for its shockwaves, on the joiner as on the host (%s)"
			%str(bool(e[6]))])
	for l in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(l[0]) else "FAIL", l[1]])
		if not bool(l[0]):
			fails += 1
	return fails
