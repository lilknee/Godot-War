class_name NetCrouch
extends NetPart


















const CROUCH_TAKE: = preload("res://scripts/units/crouch_take.gd")
const KIND: = 92
const HOLD_OFF: = 1.0
const STALE: = 1.5


var _was: = {}
var _off_at: = {}

var _heard: = {}

var _ever: = {}
var _acts: = {}


var _moving: = 0
var _walking: = 0

var _slid_by: = {}
var _moved: = {}
const SLIDE_V: = 0.35
const WALKS: = [CrouchBody.Act.START, CrouchBody.Act.MOVE, CrouchBody.Act.STOP, CrouchBody.Act.TURNSTART]


func kinds() -> Array[int]:
	return [KIND]


func reset_host() -> void :
	_was.clear()
	_off_at.clear()


func host_pack(b: StreamPeerBuffer) -> int:
	if not CROUCH_TAKE.enabled or game == null:
		return 0
	var n: = 0
	var now: = Time.get_ticks_msec()
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s):
			continue
		var f: = (1 if bool(s.get(&"crouch_lip")) else 0) | (2 if bool(s.get(&"crouch_up")) else 0)

		var cbh = s.get(&"crouch_body")
		if cbh != null and cbh.active():
			f |= int(cbh.net_flags())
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


func host_physics(_delta: float) -> void :
	if ng == null or ng._test_s <= 0.0:
		return
	_note(game.soldiers, false)


func reset_client() -> void :
	_heard.clear()


func client_unpack(_kind: int, id: int, t: int, b: StreamPeerBuffer) -> void :
	var f: = b.get_u8()
	var o = ng.obj(id)
	if o == null or not is_instance_valid(o) or not (o is Soldier):
		return
	var s: = o as Soldier
	s.set(&"crouch_lip", (f & 1) != 0)
	s.set(&"crouch_up", (f & 2) != 0)
	var cb = s.get(&"crouch_body")
	if cb != null:
		cb.net_word = f
	if f != 0:
		_heard[s] = t
	else:
		_heard.erase(s)


func client_physics(rt: int) -> void :
	for s in _heard.keys():
		if not is_instance_valid(s):
			_heard.erase(s)
			continue

		if rt - int(_heard[s]) > int(STALE * 1000000.0):
			(s as Soldier).set(&"crouch_lip", false)
			(s as Soldier).set(&"crouch_up", false)
			var cbs = (s as Soldier).get(&"crouch_body")
			if cbs != null:
				cbs.net_word = 0
			_heard.erase(s)

	if ng != null and ng._test_child and game != null:
		_note(game.soldiers, true)



func _note(men: Array, copies: bool) -> void :
	for s in men:
		if not is_instance_valid(s):
			continue
		var cb = (s as Soldier).get(&"crouch_body")
		if cb == null or not cb.active():
			continue


		if copies and not cb._pushed_lately():
			continue
		var nm: = String((s as Soldier).name)
		if copies and nm.ends_with("_n"):
			nm = nm.left(nm.length() - 2)
		_ever[nm] = true
		var a: = int(cb.act)
		var seen: Dictionary = _acts.get(nm, {})
		seen[a] = true
		_acts[nm] = seen
		if copies:
			var v: Vector3 = (s as Soldier)._planar_velocity
			if Vector2(v.x, v.z).length() > SLIDE_V:
				_moving += 1
				_moved[nm] = true
				if cb.walks_now():
					_walking += 1
				else:
					var an: = CrouchBody.Act.keys()[a] as String if a >= 0 and a < CrouchBody.Act.size() else str(a)
					_slid_by[an] = int(_slid_by.get(an, 0)) + 1


func test_report(r: Dictionary) -> void :
	var acts: = {}
	for nm in _acts:
		acts[nm] = (_acts[nm] as Dictionary).keys()
	r["crouch"] = {"ever": _ever.keys(), "acts": acts, "moving": _moving, "walking": _walking, "slid_by": _slid_by, 
		"moved": _moved.keys()}


func test_finish(last: Dictionary) -> int:
	if not CROUCH_TAKE.enabled:
		return 0
	var theirs: Dictionary = last.get("crouch", {})
	var their_ever: Array = theirs.get("ever", [])
	var mine: Array = _ever.keys()
	if mine.is_empty():
		print("[nettest] SKIP  the trench crouch set: no man of the host's came onto it")
		return 0
	var both: = 0
	for nm in mine:
		if their_ever.has(nm):
			both += 1
	var share: = float(both) / float(mine.size())
	var fails: = 0
	var ok: = share >= 0.8
	print("[nettest] %s  the joiner drew the host's men on the trench crouch set: %d of %d (%.0f%%)" % [
		"PASS" if ok else "FAIL", both, mine.size(), share * 100.0])
	if not ok:
		fails += 1

	var their_acts: Dictionary = theirs.get("acts", {})
	var their_moved: Array = theirs.get("moved", [])
	for pair in [[WALKS, "walked them along the trench (a start, the walk, a stop or a turn-start), of the host's walkers it drew on the move"], 
			[[CrouchBody.Act.HIGH], "stood them aimed over the lip"]]:
		var want: Array = pair[0]
		var n_mine: = 0
		var n_both: = 0
		var missed: = PackedStringArray()
		for nm in _acts:
			if not _any_of(_acts[nm] as Dictionary, want):
				continue

			if want == WALKS and not their_moved.has(nm):
				continue
			n_mine += 1
			var ta: Array = their_acts.get(nm, [])
			var had: = false
			for a in want:
				if ta.has(a):
					had = true
			if had:
				n_both += 1
			else:
				missed.append("%s (host %s, joiner %s)" % [nm, _names((_acts[nm] as Dictionary).keys()), _names(ta)])
		var ok2: = n_mine == 0 or float(n_both) / float(n_mine) >= 0.8
		print("[nettest] %s  ...and %s where the host's did: %d of %d%s" % ["PASS" if ok2 else "FAIL", pair[1], n_both, 
			n_mine, "" if missed.is_empty() else " -- not: " + ", ".join(missed)])
		if not ok2:
			fails += 1

	var moving: = int(theirs.get("moving", 0))
	var walking: = int(theirs.get("walking", 0))
	if moving == 0:
		print("[nettest] SKIP  ...and never slid them: no copy on the set moved over %.2f m/s" % SLIDE_V)
	else:
		var walk_share: = float(walking) / float(moving)
		var ok3: = walk_share >= 0.9
		print("[nettest] %s  ...and never slid them: %d of %d frames a copy on the set moved over %.2f m/s its take was moving him (%.0f%%)%s"
			%["PASS" if ok3 else "FAIL", walking, moving, SLIDE_V, walk_share * 100.0, 
			"" if walking == moving else " -- the rest by act: %s" % str(theirs.get("slid_by", {}))])
		if not ok3:
			fails += 1
	return fails


static func _any_of(seen: Dictionary, want: Array) -> bool:
	for a in want:
		if seen.has(a):
			return true
	return false


static func _names(acts: Array) -> String:
	var out: = PackedStringArray()
	for a in acts:
		var i: = int(a)
		out.append(CrouchBody.Act.keys()[i] if i >= 0 and i < CrouchBody.Act.size() else str(i))
	return "/".join(out)
