class_name DirectBound
extends RefCounted











const DIRECT: = preload("res://scripts/ai/direct_control.gd")


const LEAP: = 16.0
const SPACING: = 2.6

const TEAM_GAP: = 3.2
const ARRIVED: = 1.8

const RUSH_MAX: = 26.0

const SETTLE_S: = 0.7

static var bounds: = 0








static var limp_hold_on: = not UserArgs.args.has("--oldboundlimp")

static var limp_held: = 0
static var limp_unwaited: = 0


static func limping(m) -> bool:
	var s = m.body if m != null else null
	return s != null and is_instance_valid(s) and (bool(s._hurt_gait) or float(s.limp_w) > 0.0)



static func start(men: Array, at: Vector3, fire_at: Vector3, r: float) -> bool:
	var live: Array = DIRECT.men_of(men)
	if live.is_empty() or at == Vector3.INF:
		return false
	if live.size() == 1:
		DIRECT.send(live[0], at, null)
		return true
	var op: = Op.new()
	op.begin(live, at, fire_at, r)
	bounds += 1
	return true



class Op:
	extends RefCounted
	var teams: Array = [[], []]
	var at: = Vector3.INF
	var fire_at: = Vector3.INF
	var r: = 0.0
	var from: = Vector3.ZERO
	var dir: = Vector3.FORWARD
	var across: = Vector3.RIGHT
	var total: = 0.0

	var rush: = 0
	var since: = 0.0
	var waiting: = false
	var _last: = - INF
	var spots: = {}
	var done: = false

	var limpers: Array = []

	func begin(live: Array, to: Vector3, f: Vector3, rr: float) -> void :
		at = to
		fire_at = f
		r = rr
		var c: = Vector3.ZERO
		for m in live:
			c += m.body.global_position
		c /= float(live.size())
		from = c
		var d: = Vector3(to.x - c.x, 0.0, to.z - c.z)
		total = d.length()
		dir = d.normalized() if total > 0.01 else - live[0].body.global_transform.basis.z
		across = dir.cross(Vector3.UP).normalized()

		live.sort_custom( func(x, y): return (x.body.global_position - c).dot(across) < (y.body.global_position - c).dot(across))

		var held: Array = []
		if DirectBound.limp_hold_on:
			var sound: = live.filter( func(m): return not DirectBound.limping(m))
			if sound.size() >= 2:
				held = live.filter( func(m): return DirectBound.limping(m))
				live = sound
		var half: = live.size() / 2
		teams = [live.slice(0, maxi(half, 1)), live.slice(maxi(half, 1))]
		for m in live:
			DIRECT.leave_op(m)
			m.direct_op = self
		limpers = held
		for m in held:
			if not TickCrew.phase or TickCrew.tally(&"DirectBound.limp_held"):
				DirectBound.limp_held += 1
			DIRECT.leave_op(m)
			if fire_at != Vector3.INF and not m.body.dry():
				DIRECT.start_suppress(m, fire_at, r)
				m.direct_job.stay = true
			else:
				DIRECT.send(m, m.body.global_position, null, true)
		_go()

	func _alive(i: int) -> Array:
		return teams[i].filter( func(m): return is_instance_valid(m) and m.direct_on and m.direct_op == self and DIRECT.can(m))


	func _stop(k: int) -> float:
		return minf(total, DirectBound.LEAP * (1.0 + float(k) * 0.5))

	func _spot(i: int, n: int, k: int, d: float, map) -> Vector3:
		var off: = (float(i) - float(n - 1) * 0.5) * DirectBound.SPACING + (DirectBound.TEAM_GAP * 0.5 if k % 2 == 1 else - DirectBound.TEAM_GAP * 0.5)
		var p: = from + dir * d + across * off
		p.y = at.y
		if map != null and map.is_solid_world(p):
			var q: Vector3 = at if d >= total - 0.01 else from + dir * d
			if not map.is_solid_world(q):
				p = q
		return p


	func _go() -> void :
		var movers: = _alive(rush % 2)
		var firers: = _alive((rush + 1) % 2)
		var d: = _stop(rush)
		for i in movers.size():
			var m = movers[i]
			var map = m.map
			var p: = _spot(i, movers.size(), rush, d, map)
			spots[m] = p
			DIRECT.send(m, p, null, true)
		for m in firers:
			if fire_at != Vector3.INF and not m.body.dry():
				DIRECT.start_suppress(m, fire_at, r)
				m.direct_job.stay = true
		since = DIRECT._now()
		waiting = false

	func _men_down(i: int) -> bool:
		for m in _alive(i):
			if m._obeying() and m.body.global_position.distance_to(spots.get(m, m.body.global_position)) > DirectBound.ARRIVED:

				if DirectBound.limp_hold_on and DirectBound.limping(m):
					if not TickCrew.phase or TickCrew.tally(&"DirectBound.limp_unwaited"):
						DirectBound.limp_unwaited += 1
					continue
				return false
		return true

	func _step() -> void :
		if done:
			return
		var now: = DIRECT._now()
		if now - _last < 0.2:
			return
		_last = now
		if _alive(0).is_empty() and _alive(1).is_empty():
			_end()
			return
		var i: = rush % 2
		if not waiting:
			if _men_down(i) or now - since > DirectBound.RUSH_MAX:

				if _stop(rush) >= total - 0.01 and rush >= 1:
					_end()
					return
				waiting = true
				since = now

				for m in _alive(i):
					if fire_at != Vector3.INF and not m.body.dry():
						DIRECT.start_suppress(m, fire_at, r)
						m.direct_job.stay = true
		elif now - since > DirectBound.SETTLE_S:
			rush += 1
			_go()

	func _end() -> void :
		done = true
		for t in teams:
			for m in t:
				if is_instance_valid(m):
					if m.direct_job != null and m.direct_job.get("stay") == true:
						DIRECT.end_job(m)
					if m.direct_op == self:
						m.direct_op = null
		teams = [[], []]

		for m in limpers:
			if is_instance_valid(m) and DIRECT.can(m) and m.direct_on:
				if m.direct_job != null and m.direct_job.get("stay") == true:
					DIRECT.end_job(m)
				DIRECT.send(m, at, null, true)
		limpers = []

	func leave(m) -> void :
		teams[0].erase(m)
		teams[1].erase(m)
		if m.direct_op == self:
			m.direct_op = null
		if m.direct_job != null and m.direct_job.get("stay") == true:
			DIRECT.end_job(m)

	func pulse() -> void :
		_step()

	func think(_b) -> bool:
		_step()
		return false
