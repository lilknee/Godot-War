class_name CoverTakeStage
extends RefCounted











const CB: = preload("res://scripts/units/cover_body.gd")

static var on: = UserArgs.args.has("--covertaketest") or UserArgs.args.has("--covertaketest=trench")
static var trench_first: = UserArgs.args.has("--covertaketest=trench")
static var _men: Array = []
static var _slots: Array = []
static var _staged: = false
static var _t: = 0.0


static func tick(game, delta: float) -> void :
	_t += delta
	if not _staged:
		if _t >= 6.0:
			_staged = true
			_stage(game)
		return
	var up: = int(_t / 3.0) % 2 == 1
	for i in _men.size():
		var s: Soldier = _men[i]
		if not is_instance_valid(s) or s.dead or s.downed:
			continue
		var cp: CoverPoint = _slots[i]
		var mark: = cp.position - cp.normal * 20.0 + Vector3.UP * 0.5
		if cp.kind == CoverPoint.Kind.HIGH and not cp.low:
			var right: = cp.normal.cross(Vector3.UP)
			s.cover_body.say(CB.Want.HIGH, up, 1.0 if cp.lean_axis.dot(right) >= 0.0 else -1.0, 
				cp.position, cp.normal, CB._edge_of(cp))
			s.set_stance(0.0)
			mark += cp.lean_axis * 8.0
		else:
			s.cover_body.say(CB.Want.LOW, up, 1.0, cp.position, cp.normal, Vector3.INF, cp.brace_at)
			s.set_stance(0.06 if up else 1.0)
			s.set_brace(cp.brace_at, up)
		s.face( - cp.normal)
		if up:
			s.aim(mark, delta, true)
		else:
			s.stop_aiming()


static func _stage(game) -> void :
	var at: Vector3 = game._cam_pivot.position
	var taken: = {}
	var men: Array = []
	for s in game.soldiers:
		if s.cover_body != null and not s.cover_body._dealt:
			s.cover_body.deal()
		if s.dead or s.downed or s.carrier != null or s.below or s.brain == null\
		or s.cover_body == null or not s.cover_body.mine:
			continue
		men.append(s)
	men.sort_custom( func(a, b): return a.global_position.distance_squared_to(at)\
	< b.global_position.distance_squared_to(at))
	var lows: = 0
	var highs: = 0
	var bays: = 0


	if trench_first:
		for s in men:
			if bays >= 3:
				break
			var best: CoverPoint = null
			for cp: CoverPoint in game.cover.points:
				if taken.has(cp) or cp.kind != CoverPoint.Kind.TRENCH or cp.brace_at.y == INF\
				or cp.brace_at.y - cp.position.y > CB.MAX_TOP:
					continue
				if best == null or cp.position.distance_squared_to(at) < best.position.distance_squared_to(at):
					best = cp
			if best == null:
				break
			taken[best] = true
			s.brain.suspended = true
			s.halt()
			s.global_position = best.position + Vector3.UP * 0.05
			_men.append(s)
			_slots.append(best)
			bays += 1
			at = best.position
	for s in men:
		if _men.has(s):
			continue
		if lows >= 3 and highs >= 2:
			break
		var want_high: = lows >= 3
		var best: CoverPoint = null
		for cp: CoverPoint in game.cover.points:
			if taken.has(cp) or cp.window or cp.upper or cp.carrier != null or cp.is_tree():
				continue
			if want_high:
				if cp.kind != CoverPoint.Kind.HIGH or cp.low or cp.lean_axis.length_squared() < 0.01:
					continue
			elif cp.kind != CoverPoint.Kind.LOW or cp.brace_at.y == INF\
			or cp.brace_at.y - cp.position.y > CB.MAX_TOP:
				continue
			if best == null or cp.position.distance_squared_to(at) < best.position.distance_squared_to(at):
				best = cp
		if best == null:
			if want_high:
				break
			lows = 3
			continue
		taken[best] = true
		s.brain.suspended = true
		s.halt()
		s.global_position = best.position + Vector3.UP * 0.05
		_men.append(s)
		_slots.append(best)
		if want_high:
			highs += 1
		else:
			lows += 1
	if not _men.is_empty():
		game._cam_pivot.position = Vector3(_men[0].global_position.x, 0.0, _men[0].global_position.z)
	print("[covertaketest] %d men of Kubold's cover set in a trench's bays, %d on low walls and %d at tall walls' corners near %s"
		%[bays, lows, highs, str(at.snapped(Vector3.ONE))])
