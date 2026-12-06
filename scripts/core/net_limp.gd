class_name NetLimp
extends NetPart











const LIMP_TAKE: = preload("res://scripts/units/limp_take.gd")

var _stage: = UserArgs.args.has("--nettest-limp")
var _men: Array = []
var _tries: = 0
var _seen: = {}
var _drawn: = {}
var _leg_ok: = {}
var _moving: = {}


func host_physics(_delta: float) -> void :
	if not _stage or ng._test_t0 < 0 or _men.size() >= 4 or _tries >= 12:
		return
	if Time.get_ticks_msec() - ng._test_t0 < 6000 + 2000 * _tries:
		return
	_tries += 1
	var was: = _men.size()
	for side: int in [1, 0, 2]:
		for o in game.soldiers:
			if _men.size() >= 4:
				break
			if not is_instance_valid(o):
				continue
			var s: = o as Soldier
			if s.team != side or _men.has(s) or s.dead or s.downed or s.below or s.stowed() or s.on_hull\
			or s.ladder != Soldier.Ladder.NONE or s.seated or s.on_gun != null\
			or s.blast_state != Soldier.Blast.NONE:
				continue
			s.hit_limp = 0.8
			s.hit_limp_leg = _men.size() % 2
			s.wound_hurt_gait()
			var fwd: = - s.global_transform.basis.z
			fwd.y = 0.0
			if s.brain != null and fwd.length_squared() > 0.01:
				s.brain.take_order(s.global_position + fwd.normalized() * 20.0, null, 1.0, true)
			_men.append(s)
	if _men.size() > was or _tries >= 12:
		print("[nettest] host: %d men given a round's limp, two a leg (try %d)" % [_men.size(), _tries])


func test_report(r: Dictionary) -> void :
	r["limp_on"] = 1 if LIMP_TAKE.on() else 0
	for o in game.soldiers:
		if not is_instance_valid(o):
			continue
		var s: = o as Soldier
		if s.dead or s.downed or s.limp_leg < 0 or s.limp_w < 0.5:
			continue
		var id: int = s.get_instance_id()
		_seen[id] = true
		if not s._limp_tree_ok or s._limp_take_w < 0.9:
			continue
		_drawn[id] = true
		var want: = 1 if s.limp_leg != LIMP_TAKE.TAKE_LEG else 0
		if s._limp_mirror_set == want:
			_leg_ok[id] = true
		if Vector2(s._planar_velocity.x, s._planar_velocity.z).length() > 0.5:
			_moving[id] = true
	r["limp_seen"] = _seen.size()
	r["limp_drawn"] = _drawn.size()
	r["limp_leg_ok"] = _leg_ok.size()
	r["limp_moving"] = _moving.size()


func test_finish(last: Dictionary) -> int:
	var seen: = int(last.get("limp_seen", 0))
	if not _stage and seen == 0:
		return 0
	var drawn: = int(last.get("limp_drawn", 0))
	var leg: = int(last.get("limp_leg_ok", 0))
	var moving: = int(last.get("limp_moving", 0))
	var on: = int(last.get("limp_on", 0)) == 1
	var ok: = on and seen > 0 and float(drawn) >= 0.8 * float(seen) and leg == drawn\
	and ( not _stage or _men.size() > 0)
	print("[nettest] %s  limping men on the joiner %d%s: drawn on the injured pack %d, on the right leg's set %d, seen walking on it %d%s" % [
		"PASS" if ok else "FAIL", seen, " (the host gave %d a round's limp)" % _men.size() if _stage else "", 
		drawn, leg, moving, "" if on else "; the joiner has NO takes (LimpTake.on false)"])
	return 0 if ok else 1
