class_name NetAssaultPlan
extends NetPart





















const KIND_STATE: = 83
const EVERY_MS: = 400
const KEEP_MS: = 2000
const MAX: = 24
const MAX_MEN: = 24
const MAX_PTS: = 10

const HAS_DOOR: = 1
const HAS_TRENCH: = 2
const HAS_LOA: = 4

var _sent_at: = -1000000
var _sent_sig: = ""

var _sums: Array = []
var _h_plans: = 0

var _told: = {}
var _t_states: = 0
var _t_sum: = 0
var _t_rows: = 0
var _t_els: = 0
var _t_men: = 0
var _t_found: = 0
var _t_own: = 0

static var stage_on: bool = UserArgs.args.has("--nettest-plan")
const STAGE_MS: = 8000
var _stage_live: = 0
var _staged: = false


func kinds() -> Array[int]:
	return [KIND_STATE]


func reset_host() -> void :
	_sent_at = -1000000
	_sent_sig = ""
	_sums.clear()
	_h_plans = 0
	_stage_live = 0
	_staged = false




func host_physics(_delta: float) -> void :
	if not _on() or not stage_on or _staged or not ng.test_running():
		return
	var now: = Time.get_ticks_msec()
	if _stage_live == 0:
		_stage_live = now
	if now - _stage_live < STAGE_MS:
		return
	_staged = true
	var best = null
	var best_e = null
	var best_d: = INF
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.alive().size() < 4 or not game.human_team(int(sq.team)):
			continue
		var c: Vector3 = sq.centre()
		for e in game.soldiers:
			if not is_instance_valid(e) or e.dead or e.downed or int(e.team) == int(sq.team):
				continue

			var d: = Vector2(e.global_position.x - c.x, e.global_position.z - c.z).length() + (600.0 if sq.formed else 0.0)
			if d < best_d:
				best_d = d
				best = sq
				best_e = e
	if best == null:
		print("[nettest] host: THE PLAN DRAWN's stage: no squad of a person's side with a man of theirs on the map")
		return
	best.set_play_named("assault")
	FieldOrder.give_attack(game, int(best.team), best.alive(), [best], Vector3(best_e.global_position.x, 0.0, 
		best_e.global_position.z))
	print("[nettest] host: THE PLAN DRAWN's stage: %s (team %d, %d men%s) sent at a man of theirs %d m off on SQUAD ASSAULT" % [
		best.name, int(best.team), best.alive().size(), ", made" if best.formed else "", int(best_d) % 600])


func reset_client() -> void :
	_told.clear()
	_t_states = 0
	_t_sum = 0
	_t_rows = 0
	_t_els = 0
	_t_men = 0
	_t_found = 0
	_t_own = 0


func _on() -> bool:
	return AssaultPlanInk.on and Squad.ASSAULT_PLAY.on and game != null


static func _dm(x: float) -> int:
	return clampi(int(round(x * 10.0)), -32767, 32767)


func _ids(men: Array) -> Array:
	var out: Array = []
	for s in men:
		var id: int = ng.id_of(s)
		if id != 0:
			out.append(id)
		if out.size() >= MAX_MEN:
			break
	return out


func _xz(p: Vector3) -> Array:
	return [_dm(p.x), _dm(p.z)]




func _rows() -> Array:
	var out: Array = []
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.assault == null or not sq.assault.active():
			continue
		if game.has_method("human_team") and not game.human_team(int(sq.team)):
			continue
		var id: int = ng.id_of(sq)
		if id == 0:
			continue
		var v: Dictionary = sq.assault.plan_view()
		if v.is_empty():
			continue
		var els: Array = []
		for el: Array in v.get("els", []):
			var pts: Array = []
			for p in el[2]:
				pts.append(_xz(p))
				if pts.size() >= MAX_PTS:
					break
			var ap: Vector3 = el[3]
			els.append([int(el[0]), _ids(el[1]), pts, _xz(ap) if ap != Vector3.INF else [32767, 32767]])
		var flags: = 0
		var door: Array = []
		var trench: Array = []
		var loa: Array = []
		if v.has("door"):
			flags |= HAS_DOOR
			door = [_xz(v["door"][0]), _xz(v["door"][1])]
		if v.has("trench"):
			flags |= HAS_TRENCH
			var al: Vector3 = v["trench"][1]
			trench = [_xz(v["trench"][0]), clampi(int(round(al.x * 127.0)), -127, 127), clampi(int(round(al.z * 127.0)), -127, 127), 
				clampi(int(round(float(v["trench"][2]))), 0, 255)]
		if v.has("loa"):
			flags |= HAS_LOA
			loa = [_xz(v["loa"][0]), _xz(v["loa"][1])]
		out.append([id, int(v["key"]), int(v["play"]), int(v["phase"]), _xz(v["obj"]), flags, _ids(v.get("base", [])), els, door, 
			trench, loa])
		if out.size() >= MAX:
			break
	return out


func host_pack(b: StreamPeerBuffer) -> int:
	if not _on():
		return 0
	var now: = Time.get_ticks_msec()
	if now - _sent_at < EVERY_MS:
		return 0
	var rows: = _rows()
	var sig: = str(rows)
	if sig == _sent_sig and (rows.is_empty() or now - _sent_at < KEEP_MS):
		return 0

	if rows.is_empty() and _sent_sig == "":
		return 0
	_sent_sig = sig
	_sent_at = now
	_sums.append(sig.hash())
	if _sums.size() > 40:
		_sums.pop_front()
	_h_plans = maxi(_h_plans, rows.size())
	b.put_u32(0)
	b.put_u8(KIND_STATE)
	b.put_u8(rows.size())
	for r: Array in rows:
		b.put_u32(int(r[0]))
		b.put_u32(int(r[1]))
		b.put_u8(int(r[2]))
		b.put_u8(int(r[3]))
		_put_xz(b, r[4])
		b.put_u8(int(r[5]))
		_put_ids(b, r[6])
		var els: Array = r[7]
		b.put_u8(els.size())
		for el: Array in els:
			b.put_u8(int(el[0]))
			_put_ids(b, el[1])
			var pts: Array = el[2]
			b.put_u8(pts.size())
			for p: Array in pts:
				_put_xz(b, p)
			_put_xz(b, el[3])
		if int(r[5]) & HAS_DOOR:
			_put_xz(b, r[8][0])
			_put_xz(b, r[8][1])
		if int(r[5]) & HAS_TRENCH:
			_put_xz(b, r[9][0])
			b.put_8(int(r[9][1]))
			b.put_8(int(r[9][2]))
			b.put_u8(int(r[9][3]))
		if int(r[5]) & HAS_LOA:
			_put_xz(b, r[10][0])
			_put_xz(b, r[10][1])
	return 1


static func _put_xz(b: StreamPeerBuffer, p: Array) -> void :
	b.put_16(int(p[0]))
	b.put_16(int(p[1]))


static func _put_ids(b: StreamPeerBuffer, ids: Array) -> void :
	b.put_u8(ids.size())
	for id in ids:
		b.put_u32(int(id))


static func _get_xz(b: StreamPeerBuffer) -> Array:
	var x: = b.get_16()
	var z: = b.get_16()
	return [x, z]


static func _v3(p: Array) -> Vector3:
	if int(p[0]) == 32767 and int(p[1]) == 32767:
		return Vector3.INF
	return Vector3(float(p[0]) * 0.1, 0.0, float(p[1]) * 0.1)


static func _get_ids(b: StreamPeerBuffer) -> Array:
	var n: = b.get_u8()
	var out: Array = []
	for i in n:
		out.append(b.get_u32())
	return out


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var n: = b.get_u8()
	var seen: = {}
	var rows: Array = []
	for i in n:
		var id: = b.get_u32()
		var key: = b.get_u32()
		var play: = b.get_u8()
		var phase: = b.get_u8()
		var obj: = _get_xz(b)
		var flags: = b.get_u8()
		var base: = _get_ids(b)
		var ne: = b.get_u8()
		var els: Array = []
		for j in ne:
			var e: = b.get_u8()
			var men: = _get_ids(b)
			var np: = b.get_u8()
			var pts: Array = []
			for k in np:
				pts.append(_get_xz(b))
			var ap: = _get_xz(b)
			els.append([e, men, pts, ap])
		var door: Array = []
		var trench: Array = []
		var loa: Array = []
		if flags & HAS_DOOR:
			door = [_get_xz(b), _get_xz(b)]
		if flags & HAS_TRENCH:
			var end: = _get_xz(b)
			var ax: = b.get_8()
			var az: = b.get_8()
			var ln: = b.get_u8()
			trench = [end, ax, az, ln]
		if flags & HAS_LOA:
			loa = [_get_xz(b), _get_xz(b)]
		var row: = [id, key, play, phase, obj, flags, base, els, door, trench, loa]
		rows.append(row)
		seen[id] = true
		_tell(row)

	for id in _told:
		if not seen.has(id):
			var sq = ng.obj(int(id))
			if sq is Squad and sq.assault != null:
				sq.assault.net_view = {}
	_told = seen
	_t_states += 1
	_t_sum = str(rows).hash()
	_t_rows = n



func _tell(r: Array) -> void :
	var sq = ng.obj(int(r[0]))
	if not (sq is Squad):
		return
	if sq.assault == null:
		sq.assault = Squad.ASSAULT_PLAY.new(sq)
	var els: Array = []
	for el: Array in r[7]:
		var way: Array = []
		for p: Array in el[2]:
			way.append(_v3(p))
		els.append([int(el[0]), _men(el[1]), way, _v3(el[3])])
	var v: = {"key": int(r[1]), "play": int(r[2]), "phase": int(r[3]), "obj": _v3(r[4]), "els": els, 
		"base": _men(r[6]), "ids": r[6]}
	if int(r[5]) & HAS_DOOR:
		v["door"] = [_v3(r[8][0]), _v3(r[8][1])]
	if int(r[5]) & HAS_TRENCH:
		var al: = Vector3(float(r[9][1]) / 127.0, 0.0, float(r[9][2]) / 127.0)
		v["trench"] = [_v3(r[9][0]), al.normalized() if al.length() > 0.01 else Vector3.FORWARD, float(r[9][3])]
	if int(r[5]) & HAS_LOA:
		v["loa"] = [_v3(r[10][0]), _v3(r[10][1])]
	sq.assault.net_view = v



func _men(ids: Array) -> Array:
	var out: Array = []
	for id in ids:
		var s = ng.obj(int(id))
		if s is Soldier and is_instance_valid(s):
			out.append(s)
	return out




func client_physics(_rt: int) -> void :
	if not _on() or not ng.test_running() or game.command == null:
		return
	if Engine.get_physics_frames() % 30 != 0:
		return
	var els: = 0
	var men: = 0
	var found: = 0
	var own: = 0
	for id in _told:
		var sq = ng.obj(int(id))
		if not (sq is Squad) or sq.assault == null:
			continue
		var v: Dictionary = sq.assault.net_view
		if v.is_empty():
			continue
		if int(sq.team) == int(game.command.team):
			own += 1
		for el: Array in v.get("els", []):
			els += 1
			found += (el[1] as Array).size()
		found += (v.get("base", []) as Array).size()
		men += (v.get("ids", []) as Array).size()
	_t_els = maxi(_t_els, els)
	_t_men = maxi(_t_men, men)
	_t_found = maxi(_t_found, found)
	_t_own = maxi(_t_own, own)


func test_report(r: Dictionary) -> void :
	r["pl_states"] = _t_states
	r["pl_sum"] = _t_sum
	r["pl_rows"] = _t_rows
	r["pl_els"] = _t_els
	r["pl_men"] = _t_men
	r["pl_found"] = _t_found
	r["pl_own"] = _t_own


func test_finish(last: Dictionary) -> int:
	if not _on():
		return 0
	var fails: = 0
	var states: = int(last.get("pl_states", 0))
	var sent: = _sums.size()

	var ok: bool = (sent == 0 and states == 0) or (states > 0 and _sums.has(int(last.get("pl_sum", -1))))
	print("[nettest] %s THE PLAN DRAWN: the joiner's plans are the host's (%d lists sent, %d read, %d plans in the last, %d at the most)"
		%["PASS" if ok else "FAIL", sent, states, int(last.get("pl_rows", 0)), _h_plans])
	if not ok:
		fails += 1
	if states > 0 and _h_plans > 0:
		var found: = int(last.get("pl_found", 0))
		var ok2: = found > 0
		print("[nettest] %s THE PLAN DRAWN: the men of the plans found on the joiner's screen (%d found; %d elements; %d of its own side's plans)"
			%["PASS" if ok2 else "FAIL", found, int(last.get("pl_els", 0)), int(last.get("pl_own", 0))])
		if not ok2:
			fails += 1
	else:
		print("[nettest] SKIP  THE PLAN DRAWN: no squad of a person's side ran a drill in the test (nothing to draw)")
	return fails
