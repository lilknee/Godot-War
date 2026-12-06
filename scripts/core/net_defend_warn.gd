class_name NetDefendWarn
extends NetPart











const KIND_WAYS: = 57
const EVERY_MS: = 1000

const MOST: = 12

var _sent_at: = -1000000
var _sent_serial: = -1


var _t_got: = 0
var _t_drift: = 0.0
var _t_quiet: = 0


func kinds() -> Array[int]:
	return [KIND_WAYS]


func reset_host() -> void :
	_sent_at = -1000000
	_sent_serial = -1


func reset_client() -> void :
	_t_got = 0
	_t_drift = 0.0
	_t_quiet = 0


func _defend() -> Defend:
	var d: = Defend.i
	return d if d != null and is_instance_valid(d) and d.game == game else null


func host_pack(b: StreamPeerBuffer) -> int:
	var d: = _defend()
	if d == null or d.hunt == null or not d.hunt.begun or d.incoming == null:
		return 0
	var inc: DefendIncoming = d.incoming
	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS and inc.serial == _sent_serial:
		return 0
	_sent_at = now
	_sent_serial = inc.serial
	b.put_u32(0)
	b.put_u8(KIND_WAYS)
	b.put_u32(inc.serial)
	b.put_u16(clampi(inc.wave, 0, 65535))
	b.put_u8(clampi(inc.point, 0, 255))
	var n: = mini(inc.ways.size(), MOST) if inc.has_plan() else 0
	b.put_u8(n)
	for j in n:
		var w: Dictionary = inc.ways[j]
		for v3: Vector3 in [Vector3(w.from), Vector3(w.by), Vector3(w.at)]:
			b.put_float(v3.x)
			b.put_float(v3.z)
		b.put_u8(clampi(roundi(float(w.share) * 200.0), 0, 255))
		b.put_8(clampi(int(w.lane), -1, 1))
		b.put_float(float(w.bearing))
	return 1


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_WAYS:
		return
	var ser: = b.get_u32()
	var wv: = b.get_u16()
	var pt: = b.get_u8()
	var n: = b.get_u8()
	var got: Array = []
	for _j in n:
		var vs: Array = []
		for _k in 3:
			var x: = b.get_float()
			var z: = b.get_float()
			vs.append(Vector3(x, 0.0, z))
		var share: = float(b.get_u8()) / 200.0
		var lane: = b.get_8()
		var bearing: = b.get_float()
		got.append({"from": vs[0], "by": vs[1], "at": vs[2], "share": share, "lane": lane, "bearing": bearing})
	var d: = _defend()
	if d == null or d.incoming == null:
		return
	_t_got += 1
	d.incoming.from_host(ser, wv, pt, got)




func test_report(r: Dictionary) -> void :
	var d: = _defend()
	if d == null or d.incoming == null:
		return
	var ws: Array = []
	for w: Dictionary in d.incoming.ways:
		ws.append([roundi(Vector3(w.from).x), roundi(Vector3(w.from).z), roundi(Vector3(w.at).x), roundi(Vector3(w.at).z)])
	if d.hud != null and d.hud.quiet_now():
		_t_quiet += 1
		_t_drift = maxf(_t_drift, absf(d.hud.left_view - d.phase_left))
	r["defend_warn"] = {"serial": d.incoming.serial, "ways": ws, "got": _t_got, "words": d.incoming.words(0), 
		"phase": d.phase, "left": d.hud.left_view if d.hud != null else -1.0, "quiet": d.hud != null and d.hud.quiet_now(), 
		"drift": _t_drift, "quiets": _t_quiet}


func test_finish(last: Dictionary) -> int:
	var d: = _defend()
	if d == null or not DefendIncoming.enabled:
		return 0
	var dr: Dictionary = last.get("defend_warn", {})
	if dr.is_empty():
		return ng._test_check(false, "DEFEND WARNING: the joiner's report holds no warning")
	var fails: = 0
	fails += ng._test_check(int(dr.get("got", 0)) >= 3, "DEFEND WARNING: the plan reached the joiner (%d heard)" % int(
		dr.get("got", 0)))
	var mine: Array = []
	for w: Dictionary in d.incoming.ways:
		mine.append([roundi(Vector3(w.from).x), roundi(Vector3(w.from).z), roundi(Vector3(w.at).x), roundi(Vector3(w.at).z)])
	var theirs: Array = dr.get("ways", [])

	if int(dr.get("serial", -1)) == d.incoming.serial:
		var same: = mine.size() == theirs.size()
		if same:
			for n in mine.size():
				for k in 4:
					if absi(int(mine[n][k]) - int(theirs[n][k])) > 2:
						same = false
		fails += ng._test_check(same, "DEFEND WARNING: the joiner's ways are the host's (%d, %d; %s)" % [mine.size(), 
			theirs.size(), String(dr.get("words", ""))])
	else:
		print("[nettest] SKIP  DEFEND WARNING: the plan turned over in the report's second (serial %d, host %d)" % [
			int(dr.get("serial", -1)), d.incoming.serial])
	if bool(dr.get("quiet", false)) and d.hud != null and d.hud.quiet_now() and int(dr.get("phase", -1)) == d.phase:
		fails += ng._test_check(absf(float(dr.get("left", -1.0)) - d.phase_left) <= 2.5, 
			"DEFEND WARNING: the joiner's countdown is the host's (%.1f s, host %.1f s, a report up to a second old)" % [
				float(dr.get("left", -1.0)), d.phase_left])
	else:
		print("[nettest] SKIP  DEFEND WARNING: the countdown at the end, the match not in the same quiet on both (%s, %s)" % [
			Defend.PHASE_NAME[clampi(int(dr.get("phase", 0)), 0, 4)], Defend.PHASE_NAME[d.phase]])

	if int(dr.get("quiets", 0)) >= 3:
		fails += ng._test_check(float(dr.get("drift", 99.0)) <= 1.0, 
			"DEFEND WARNING: the joiner's countdown runs with the host's states (at most %.2f s off, %d quiet reports)" % [
				float(dr.get("drift", 99.0)), int(dr.get("quiets", 0))])
	else:
		print("[nettest] SKIP  DEFEND WARNING: the countdown's run, %d quiet reports" % int(dr.get("quiets", 0)))
	return fails
