class_name NightFire
extends RefCounted


















const EVERY_MS: = 700

const CONTACT_S: = 8.0

const REACH: = 150.0
const BEYOND: = 12.0
const GAP_S: = 26.0
const PER_SECTION: = 3

const WANT_K: = 0.75

static var _next_ms: = 0

static var fired: = 0





static var _test: = -2
static var _test_at_ms: = 0



static func idle_step(g: Node) -> bool:
	if not IllumFlare.enabled or NightSight.k > WANT_K or g == null:
		return false


	if Net.role != Net.Role.OFF:
		return false
	if _test == -2:
		_test = -1
		for a in UserArgs.args:
			if String(a).begins_with("--flaretest"):
				_test = int(String(a).get_slice("=", 1)) if String(a).contains("=") else 3
				_test_at_ms = SimClock.ms() + 2000
	if _test > 0 and SimClock.ms() >= _test_at_ms:
		_stage(g)
		return true
	var now_ms: = SimClock.ms()
	if now_ms < _next_ms:
		return false
	_next_ms = now_ms + EVERY_MS
	var now: = float(now_ms) * 0.001
	for sq in g.squads:
		if not is_instance_valid(sq):
			continue
		var at: = _wants(sq, now)
		if at == Vector3.INF:
			continue
		var lb = sq.leader.body
		var hand: Vector3 = lb.global_position + Vector3.UP * 1.6
		var away: = Vector3(at.x - hand.x, 0.0, at.z - hand.z)
		var over: = at + (away.normalized() * BEYOND if away.length_squared() > 1.0 else Vector3.ZERO)
		if IllumFlare.launch(g, hand, over, int(sq.team)) == null:
			return false
		sq.set_meta(&"night_flares", int(sq.get_meta(&"night_flares", 0)) + 1)
		sq.set_meta(&"night_flare_t", now)
		if not TickCrew.phase or TickCrew.tally(&"NightFire.fired"):
			fired += 1
		return true
	return true



static func _wants(sq, now: float) -> Vector3:
	if int(sq.get_meta(&"night_flares", 0)) >= PER_SECTION:
		return Vector3.INF
	if now - float(sq.get_meta(&"night_flare_t", - INF)) < GAP_S:
		return Vector3.INF
	var ld = sq.leader
	if ld == null or not is_instance_valid(ld) or ld.body == null or not is_instance_valid(ld.body):
		return Vector3.INF
	var b = ld.body
	if b.dead or b.downed or b.surrendered or b.below or b.stowed():
		return Vector3.INF
	var sum: = Vector3.ZERO
	var n: = 0
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		if now - float(k.get("time", - INF)) > CONTACT_S:
			continue
		var e = k.get("enemy")
		if e == null or not is_instance_valid(e) or e.dead:
			continue
		sum += k.pos as Vector3
		n += 1
	if n == 0:
		return Vector3.INF
	var c: = sum / float(n)
	c.y = 0.0
	if Vector2(c.x - b.global_position.x, c.z - b.global_position.z).length() > REACH:
		return Vector3.INF
	if NightSight.lit(c):
		return Vector3.INF

	for f in IllumFlare.live:
		if is_instance_valid(f) and int(f.team) == int(sq.team) and not f.burning()\
		and Vector2(f.at.x - c.x, f.at.z - c.z).length() < 45.0:
			return Vector3.INF
	return c


static func _stage(g: Node) -> void :
	var c: Vector3 = g._cam_pivot.position
	c.y = 0.0
	IllumFlare.burst(g, c + Vector3(6.0, 0.0, -8.0), 0)
	var n: = _test - 1
	_test = 0
	var men: Array = []
	for s in g.soldiers:
		if is_instance_valid(s) and not s.dead:
			men.append(s)
	men.sort_custom( func(a, b): return a.global_position.distance_squared_to(c)\
	< b.global_position.distance_squared_to(c))
	for i in mini(n, men.size()):
		var m = men[i * 3 % men.size()]
		var over: Vector3 = c + Vector3(randf_range(-30.0, 30.0), 0.0, randf_range(-30.0, 30.0))
		IllumFlare.launch(g, m.global_position + Vector3.UP * 1.6, over, int(m.team))
