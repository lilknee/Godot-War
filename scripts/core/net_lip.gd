class_name NetLip
extends NetPart



















const LIP_TAKE: = preload("res://scripts/units/lip_take.gd")
const KIND: = 90
const HOLD_OFF: = 1.0
const STALE: = 1.5
static var stage: = UserArgs.args.has("--nettest-liptake")
const ST_START: = 50.0
const ST_UP: = 4.0
const ST_DOWN: = 3.0
const ST_CYCLES: = 3
var _st_t: = 0.0
var _st_staged: = false

var _st_men: Array = []


var _was: = {}
var _off_at: = {}

var _heard: = {}

var _ever: = {}
var _acts: = {}


func kinds() -> Array[int]:
	return [KIND]


func reset_host() -> void :
	_was.clear()
	_off_at.clear()


func host_pack(b: StreamPeerBuffer) -> int:
	if not LIP_TAKE.enabled or game == null:
		return 0
	var n: = 0
	var now: = Time.get_ticks_msec()
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s):
			continue
		var f: = (1 if s.lip_on else 0) | (2 if s.lip_up else 0)
		var key: = s.get_instance_id()
		if f == 0:
			if int(_was.get(key, 0)) != 0:
				_off_at[key] = now
			_was.erase(key)
			if not _off_at.has(key):
				continue
			if now - int(_off_at[key]) > int(HOLD_OFF * 1000.0):
				_off_at.erase(key)
				continue
		else:
			_was[key] = f
			_off_at.erase(key)
		var id: = ng.id_of(s)
		if id <= 0:
			continue
		b.put_u32(id)
		b.put_u8(KIND)
		b.put_u8(f)
		n += 1
	return n


func host_physics(delta: float) -> void :
	if ng == null or ng._test_s <= 0.0:
		return
	if stage and LIP_TAKE.enabled and LIP_TAKE.ready():
		_stage_tick(delta)
	_note(game.soldiers, false)



func _stage_tick(delta: float) -> void :
	_st_t += delta
	if _st_t < ST_START:
		return
	if not _st_staged:
		_st_staged = true
		_stage()
	var now: = _st_t - ST_START
	var period: = ST_UP + ST_DOWN
	for i in _st_men.size():
		var e: Array = _st_men[i]
		var b: SoldierBrain = e[0]
		var cp: CoverPoint = e[1]
		if not is_instance_valid(b) or b.body == null or b.body.dead:
			continue
		var s: Soldier = b.body
		s.brace_at = cp.brace_at
		var ts: = now - float(i)
		var k: = int(floorf(ts / period)) if ts >= 0.0 else -1
		s.lip_on = ts >= -2.0 and k < ST_CYCLES
		s.lip_up = ts >= 0.0 and k < ST_CYCLES and fposmod(ts, period) < ST_UP
		if s.ammo < 8:
			s.ammo = s.cls.mag_size



func _stage() -> void :
	var team: = int(game.player_team)
	var picked: Array = []
	if game.cover != null:
		for cp: CoverPoint in game.cover.points:
			if cp.kind != CoverPoint.Kind.TRENCH or cp.low or cp.position.y > -0.5 or cp.brace_at.x == INF\
			or cp.carrier != null or cp.window:
				continue
			var apart: = true
			for q: CoverPoint in picked:
				if q.position.distance_to(cp.position) < 2.5:
					apart = false
			if apart:
				picked.append(cp)
			if picked.size() >= 3:
				break
	if picked.is_empty():
		print("[nettest] liptake: no trench slot on this map to stage on")
		return
	for cp: CoverPoint in picked:
		var b: SoldierBrain = game.spawn_rts_infantry(team, cp.position, SoldierClass.Kind.RIFLEMAN)
		if b == null or b.body == null:
			continue
		b.suspended = true
		b.body.hp = 100000.0
		b.body.halt()
		_st_men.append([b, cp])
	print("[nettest] liptake: %d riflemen of the host's staged on trench slots (first at %s)" % [_st_men.size(), 
		str((picked[0] as CoverPoint).position.snappedf(0.1))])


func reset_client() -> void :
	_heard.clear()


func client_unpack(_kind: int, id: int, t: int, b: StreamPeerBuffer) -> void :
	var f: = b.get_u8()
	var o = ng.obj(id)
	if o == null or not is_instance_valid(o) or not (o is Soldier):
		return
	var s: = o as Soldier
	s.lip_on = (f & 1) != 0
	s.lip_up = (f & 2) != 0
	if s.lip_on:
		_heard[s] = t
	else:
		_heard.erase(s)


func client_physics(rt: int) -> void :
	for s in _heard.keys():
		if not is_instance_valid(s):
			_heard.erase(s)
			continue

		if rt - int(_heard[s]) > int(STALE * 1000000.0):
			(s as Soldier).lip_on = false
			(s as Soldier).lip_up = false
			_heard.erase(s)

	if ng != null and ng._test_child and game != null:
		_note(game.soldiers, true)



func _note(men: Array, copies: bool) -> void :
	for s in men:
		if not is_instance_valid(s):
			continue
		var lb = (s as Soldier).lip_body
		if lb == null or not lb.active():
			continue
		var nm: = String((s as Soldier).name)
		if copies and nm.ends_with("_n"):
			nm = nm.left(nm.length() - 2)
		_ever[nm] = true
		var a: = int(lb.act)
		var seen: Dictionary = _acts.get(nm, {})
		seen[a] = true
		_acts[nm] = seen


func test_report(r: Dictionary) -> void :
	var acts: = {}
	for nm in _acts:
		acts[nm] = (_acts[nm] as Dictionary).keys()
	r["lip"] = {"ever": _ever.keys(), "acts": acts}


func test_finish(last: Dictionary) -> int:
	if not LIP_TAKE.enabled:
		return 0
	var theirs: Dictionary = last.get("lip", {})
	var their_ever: Array = theirs.get("ever", [])
	var mine: Array = _ever.keys()
	if mine.is_empty():
		print("[nettest] SKIP  the trench stand-and-shoot take: no man of the host's came onto it")
		return 0
	var both: = 0
	for nm in mine:
		if their_ever.has(nm):
			both += 1
	var share: = float(both) / float(mine.size())
	var fails: = 0
	var ok: = share >= 0.8
	print("[nettest] %s  the joiner drew the host's men on the trench stand-and-shoot take: %d of %d (%.0f%%)" % [
		"PASS" if ok else "FAIL", both, mine.size(), share * 100.0])
	if not ok:
		fails += 1

	var their_acts: Dictionary = theirs.get("acts", {})
	var up_mine: = 0
	var up_both: = 0
	for nm in _acts:
		if (_acts[nm] as Dictionary).has(3):
			up_mine += 1
			var ta: Array = their_acts.get(nm, [])
			if ta.has(3):
				up_both += 1
	var ok2: = up_mine == 0 or float(up_both) / float(up_mine) >= 0.8
	print("[nettest] %s  ...and stood aimed over the lip where the host's did: %d of %d" % [
		"PASS" if ok2 else "FAIL", up_both, up_mine])
	if not ok2:
		fails += 1
	return fails
