class_name NetStrikeMix
extends NetPart










var _stage: = UserArgs.args.has("--nettest-impacts")
var _men: Array[Soldier] = []
var _fired: = 0
var _join_t0: = -1
var _cam_next: = 0


func _first_man() -> Soldier:
	var best: Soldier = null
	var best_id: = 1 << 62
	for o in game.soldiers:
		if not is_instance_valid(o):
			continue
		var s: = o as Soldier
		if s == null or s.dead or s.downed or s.below or s.stowed() or s.on_hull:
			continue
		var id: = ng.id_of(s)
		if id >= 0 and id < best_id:
			best_id = id
			best = s
	return best


func _look(at: Vector3) -> void :
	game._zoom_to = 46.0
	game._cam_zoom = 46.0
	game.look_at_ground(at)
	game._apply_camera()


func host_physics(_delta: float) -> void :
	if not _stage or ng._test_t0 < 0:
		return
	var el: = Time.get_ticks_msec() - ng._test_t0
	if el < 6000 or el > 16000:
		return
	if _men.is_empty():
		var first: = _first_man()
		if first == null:
			return
		var near: Array = []
		for o in game.soldiers:
			if not is_instance_valid(o):
				continue
			var s: = o as Soldier
			if s == null or s.dead or s.downed or s.below or s.stowed() or s.on_hull or s.on_gun != null\
			or s.global_position.distance_to(first.global_position) > 25.0:
				continue
			near.append([ng.id_of(s), s])
		near.sort_custom( func(a: Array, b: Array) -> bool: return int(a[0]) < int(b[0]))
		for e: Array in near:
			if _men.size() >= 3:
				break
			_men.append(e[1])
		print("[nettest] host: %d men fire for the impacts, the first at %s" % [_men.size(), first.global_position])
	if not _men.is_empty() and is_instance_valid(_men[0]):
		_look(_men[0].global_position)
	for s in _men:
		if not is_instance_valid(s) or s.dead or s.downed:
			continue
		if s.ammo < 8:
			s.ammo = s.cls.mag_size
		var before: = s.ammo
		var fwd: = - s.global_transform.basis.z
		fwd.y = 0.0
		if fwd.length_squared() < 0.01:
			fwd = Vector3.FORWARD
		s.fire_at(s.global_position + fwd.normalized() * 18.0, 0.3)
		if s.ammo < before:
			_fired += 1


func client_physics(_rt: int) -> void :
	if not _stage:
		return
	var now: = Time.get_ticks_msec()
	if _join_t0 < 0:
		_join_t0 = now
	if now - _join_t0 < 3000 or now - _join_t0 > 40000 or now < _cam_next:
		return
	_cam_next = now + 500
	var first: = _first_man()
	if first != null:
		_look(first.global_position)


func test_report(r: Dictionary) -> void :
	r["impacts"] = StrikeMix.test_line(game)


func test_finish(last: Dictionary) -> int:
	var here: = StrikeMix.test_line(game)
	var there: Array = last.get("impacts", [])
	var shots: = int(last.get("shots", 0))
	var drawn: = int(there[0]) if not there.is_empty() else -1
	var ok: = true
	if here.is_empty():

		ok = there.is_empty()
	elif _stage:
		ok = not there.is_empty() and _fired >= 10 and drawn >= 8
	else:

		ok = not there.is_empty() and (drawn > 0 or shots < 100)
	print("[nettest] %s  THE BULLET IMPACTS' MIX: the joiner drew %s strikes off %d rounds it replayed (earth, skim, spurt, light, hard, wall, water %s)%s; the host drew %s" % [
		"PASS" if ok else "FAIL", str(drawn) if drawn >= 0 else "none of its", shots, str(there.slice(2)) if there.size() > 2 else "-", 
		" (the host's staged men fired %d)" % _fired if _stage else "", str(here) if not here.is_empty() else "none of its"])
	return 0 if ok else 1
