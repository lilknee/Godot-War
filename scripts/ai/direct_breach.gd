class_name DirectBreach
extends RefCounted
























enum Phase{APPROACH, STACK, PEEK, FRAG, THROW, WAIT, ENTRY, DONE}


class Hole:
	extends RefCounted
	var b = null
	var door: = false

	var pos: = Vector3.ZERO

	var normal: = Vector3.ZERO
	var along: = Vector3.ZERO
	var w: = 1.4

	var lo: = 0.0
	var hi: = 2.0
	var floor_y: = 0.0
	var storey: = 0

	var t: = 0.25

	var idx: = -1

	func middle() -> Vector3:
		return Vector3(pos.x, (lo + hi) * 0.5, pos.z)


	func inside(deep: float) -> Vector3:
		return Vector3(pos.x, floor_y + 0.08, pos.z) - normal * deep


const DIRECT: = preload("res://scripts/ai/direct_control.gd")


const CLEAR: = Grenade.RADIUS + 0.05

const LOFTS: = [14.0, 20.0, 26.0, 32.0, 38.0, 44.0, 50.0, 56.0, 62.0, 68.0]
const DEEP: = [1.6, 2.3, 3.0]

const STAND_D: = [1.5, 2.1, 2.8, 3.6, 4.5, 5.5, 6.5, 7.5, 8.5, 9.5, 10.5, 12.0, 13.5]


const SCATTER: = Vector2(1.6, 3.4)







static var margin_on: = not UserArgs.args.has("--oldbreachmargin")


const NEED_SHARE: = 0.75
const NEED_FLOOR: = 0.04

const SPEED_SOFT: = 0.97
const SPEED_HARD: = 1.03


const APPROACH_S: = 45.0
const SETTLE_S: = 0.5
const PEEK_S: = 1.7
const FRAG_S: = 4.9
const WAIT_S: = 5.0

const ON_POST: = 1.4

const REACH_S: = 12.0

const SHORT_D: = 3.6

const POST_ALONG: = 0.28
const POST_OUT: = 0.62

static var breaches: = 0
static var force_miss: = false
static var _holes: = {}





static func holes_of(b) -> Array:
	if b == null:
		return []
	var key: int = b.get_instance_id()
	var got = _holes.get(key)
	if got != null:
		return got
	var out: Array = []
	var block = b.get("block")
	if block != null:
		_block_holes(b, block, out)
	else:
		_house_holes(b, out)
	for i in out.size():
		out[i].idx = i
	_holes[key] = out
	return out


static func hole_at(b, idx: int):
	var all: = holes_of(b)
	return all[idx] if idx >= 0 and idx < all.size() else null


static func _house_holes(b, out: Array) -> void :
	for o in b.doors + b.windows:
		var h: = Hole.new()
		h.b = b
		h.door = o.is_door
		h.normal = Vector3(o.normal.x, 0.0, o.normal.z).normalized()
		h.along = Vector3( - h.normal.z, 0.0, h.normal.x)
		h.floor_y = o.pos.y
		h.pos = Vector3(o.pos.x, o.pos.y, o.pos.z) + h.normal * BuildingGen.WALL_T * 0.5
		h.w = preload("res://scripts/ai/cqb_home.gd").door_w(o)
		h.lo = o.pos.y + (0.0 if o.is_door else BuildingGen.SILL_H)
		h.hi = o.pos.y + (o.wall_h - BuildingGen.LINTEL if o.is_door else BuildingGen.SILL_H + BuildingGen.WINDOW_H)
		h.t = o.wall_t()
		out.append(h)


static func _block_holes(b, block, out: Array) -> void :
	var L = block.layout
	for wi in L.walls.size():
		var w = L.walls[wi]
		if not w.exterior:
			continue
		var run0: Vector3 = L.to_world(w.a.x, w.a.y)
		var run1: Vector3 = L.to_world(w.b.x, w.b.y)
		var dir: Vector3 = (run1 - run0).normalized()
		var n: Vector3 = block._outward_of(w)
		for k in block.storeys:
			for o: Dictionary in L.openings(w, k):
				var hole: = int(o.hole)

				if hole == PanelLayout.Hole.STAIR_WINDOW:
					continue
				var at: Vector3 = run0 + dir * float(o.at)
				var y: float = L.floor_y(k)
				var h: = Hole.new()
				h.b = b
				h.door = hole == PanelLayout.Hole.ENTRANCE
				h.normal = n
				h.along = Vector3( - n.z, 0.0, n.x)
				h.floor_y = y
				h.storey = k
				h.pos = Vector3(at.x, y, at.z) + n * w.t * 0.5
				h.w = float(o.w)
				h.lo = y + float(o.lo)
				h.hi = y + float(o.hi)
				h.t = w.t
				out.append(h)



static func hole_stands(h) -> bool:
	return h != null and h.b != null and not h.b.fallen






static func margin(hand: Vector3, v: Vector3, h) -> float:
	var n: Vector3 = h.normal
	var vn: = v.dot(n)
	if vn > -0.01:
		return -1.0
	var best: = INF
	for depth: float in [0.0, h.t]:
		var d0: float = (hand - h.pos).dot(n) + depth
		if d0 < 0.0:
			continue
		var t: = d0 / - vn
		var p: Vector3 = hand + v * t - Vector3.UP * (0.5 * Grenade.GRAVITY * t * t)
		var lat: float = absf((p - h.pos).dot(h.along))
		best = minf(best, minf(h.w * 0.5 - lat, minf(p.y - h.lo, h.hi - p.y)))
	return best - Grenade.RADIUS if best < INF else 1.0




static func _clear_to_wall(space, hand: Vector3, v: Vector3, h) -> bool:
	if space == null:
		return true
	var n: Vector3 = h.normal
	var d0: float = (hand - h.pos).dot(n) - 0.12
	var vn: = v.dot(n)
	if d0 <= 0.05 or vn > -0.01:
		return true
	var end: = d0 / - vn
	var prev: = hand
	for i in range(1, 7):
		var t: = end * float(i) / 6.0
		var p: Vector3 = hand + v * t - Vector3.UP * (0.5 * Grenade.GRAVITY * t * t)
		var q: = PhysicsRayQueryParameters3D.create(prev, p, Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
		if not space.intersect_ray(q).is_empty():
			return false
		prev = p
	return true



static func arc_through(space, hand: Vector3, h, cap: float = Grenade.THROW_CAP, want: = -1.0) -> Vector3:
	var best: = Vector3.ZERO
	var best_m: = maxf(CLEAR - Grenade.RADIUS, want)
	for deep: float in DEEP:
		var to: Vector3 = h.inside(deep)
		if not Grenade.can_reach(hand, to, cap):
			continue
		for deg: float in LOFTS:
			var v: Vector3 = Grenade.make_arc_at(hand, to, deg, cap)
			var m: = margin(hand, v, h)



			if margin_on:
				m = minf(m, minf(margin(hand, v * SPEED_SOFT, h), margin(hand, v * SPEED_HARD, h)))
			if m > best_m and _clear_to_wall(space, hand, v, h):
				best_m = m
				best = v
	return best




static func hand_at(stand: Vector3, h) -> Vector3:
	var d: = Vector3(h.pos.x - stand.x, 0.0, h.pos.z - stand.z)
	var dir: Vector3 = d.normalized() if d.length_squared() > 0.01 else - h.normal
	if tosses(d.length(), h):
		return stand + Vector3.UP * Soldier.TOSS_RELEASE_H + dir * Soldier.TOSS_RELEASE_OUT
	return stand + Vector3.UP * Soldier.THROW_RELEASE_H + dir * Soldier.THROW_RELEASE_OUT




static func stand_for(space, map, h, ground_y: = 0.0) -> Vector3:
	for d: float in STAND_D:
		var at: Vector3 = Vector3(h.pos.x, ground_y, h.pos.z) + h.normal * d
		if map != null and map.is_solid_world(at):
			continue
		var hand: = hand_at(at, h)
		if arc_through(space, hand, h, Grenade.THROW_CAP, need(hand.distance_to(h.middle()))) != Vector3.ZERO:
			return at
	return Vector3.INF



static func reachable(game, h) -> bool:
	if h.door:
		return h.storey == 0
	if game == null or game.map == null or h.b == null:
		return false
	return stand_for(game.get_tree().root.get_world_3d().direct_space_state, game.map, h) != Vector3.INF



static func tosses(dist: float, h) -> bool:
	return dist < SHORT_D and h.storey == 0




static func release_velocity(s, from: Vector3, h) -> Vector3:

	if force_miss:
		return Grenade.make_arc_at(from, Vector3(h.pos.x, h.lo - 0.3, h.pos.z), 24.0)
	var space = s.get_world_3d().direct_space_state
	var v: = arc_through(space, from, h)
	if v == Vector3.ZERO:

		if margin_on:
			return Vector3.ZERO
		v = Grenade.make_arc_at(from, h.inside(1.8), 42.0)
	return scatter(v, from.distance_to(h.middle()))



static func scatter(v: Vector3, dist: float) -> Vector3:
	var k: = clampf(dist / 12.0, 0.0, 1.0)
	var spread: = deg_to_rad(lerpf(SCATTER.x, SCATTER.y, k))
	var up: = Vector3.UP
	var side: = v.cross(up).normalized()
	var a: = (randf() + randf() - 1.0) * spread
	var b: = (randf() + randf() - 1.0) * spread
	return (v.rotated(side, a).rotated(up, b)) * randf_range(0.97, 1.03)




static func need(dist: float) -> float:
	var base: = CLEAR - Grenade.RADIUS
	if not margin_on:
		return base
	var k: = clampf(dist / 12.0, 0.0, 1.0)
	var spread: = deg_to_rad(lerpf(SCATTER.x, SCATTER.y, k))
	return maxf(base, NEED_FLOOR + dist * tan(spread) * NEED_SHARE)





static func start(men: Array, h) -> bool:
	if h == null or h.b == null or h.b.fallen:
		return false
	var live: Array = DIRECT.men_of(men)
	if live.is_empty():
		return false
	if not h.door:
		var any: = false
		for m in live:
			if m.body.grenades > 0:
				any = true
		if not any:
			return false
	var op = load("res://scripts/ai/direct_breach.gd").Op.new()
	op.begin(live, h)
	breaches += 1
	return true



class Op:
	extends RefCounted
	var hole = null
	var men: Array = []
	var phase: = Phase.APPROACH
	var since: = 0.0
	var posts: = {}
	var thrower = null
	var second = null
	var stand: = Vector3.INF
	var into: = Vector3.INF
	var _last: = - INF
	var seen: = false

	func begin(live: Array, h) -> void :
		hole = h
		var p: Vector3 = h.pos
		live.sort_custom( func(x, y):
			return x.body.global_position.distance_squared_to(p) < y.body.global_position.distance_squared_to(p))
		men = live.duplicate()
		for m in men:
			DIRECT.leave_op(m)
			m.direct_op = self
		if h.door:
			_door_posts()
		else:
			_window_posts()
		for m in men:
			if posts.has(m):
				DIRECT.send(m, posts[m], null, true)
		_to(Phase.APPROACH)

	func _to(ph: int) -> void :
		phase = ph
		since = DIRECT._now()

	func _ok(m) -> bool:
		return is_instance_valid(m) and m.direct_on and m.direct_op == self and DIRECT.can(m)


	func _right_of_in() -> Vector3:
		return ( - hole.normal as Vector3).cross(Vector3.UP).normalized()

	func _door_posts() -> void :
		var h = hole
		var right: = _right_of_in()
		into = h.inside(2.2)


		var off: float = h.w * 0.5 + DirectBreach.POST_ALONG
		var left_post: Vector3 = h.pos - right * off + h.normal * DirectBreach.POST_OUT
		var right_post: Vector3 = h.pos + right * off + h.normal * DirectBreach.POST_OUT

		var nades: Array = men.filter( func(m): return m.body.grenades > 0)
		thrower = nades[0] if not nades.is_empty() else men[0]
		var rest: Array = men.filter( func(m): return m != thrower)
		posts[thrower] = left_post
		if not rest.is_empty():
			second = rest.pop_front()
			posts[second] = right_post
		var i: = 1
		for m in rest:

			var sg: = 1.0 if i % 2 == 0 else -1.0
			var base: Vector3 = right_post if sg > 0.0 else left_post
			var row: = float((i + 1) / 2)
			posts[m] = base + right * sg * 1.05 * row
			i += 1

	func _window_posts() -> void :
		var h = hole
		var nades: Array = men.filter( func(m): return m.body.grenades > 0)
		thrower = nades[0]
		var g = thrower.game
		stand = DirectBreach.stand_for(thrower.body.get_world_3d().direct_space_state, g.map if g != null else null, h)
		if stand == Vector3.INF:
			stand = Vector3(h.pos.x, 0.0, h.pos.z) + h.normal * 2.1
		posts[thrower] = stand
		var rest: Array = men.filter( func(m): return m != thrower)
		var i: = 0
		for m in rest:
			var sg: = 1.0 if i % 2 == 0 else -1.0
			var row: = float(i / 2)
			var d: float = minf(stand.distance_to(Vector3(h.pos.x, 0.0, h.pos.z)), 2.2) if h.storey == 0 else 0.5
			posts[m] = Vector3(h.pos.x, 0.0, h.pos.z) + h.normal * d * 0.5 + h.along * sg * (h.w * 0.5 + 0.9 + row * 1.05)
			i += 1

	func _on_post(m) -> bool:
		if not _ok(m):
			return true
		if m._obeying():
			return false
		return m.body.global_position.distance_to(posts.get(m, m.body.global_position)) < DirectBreach.ON_POST

	func _men_ok() -> Array:
		return men.filter( func(m): return _ok(m))

	func _end_all() -> void :
		for m in men:
			if is_instance_valid(m):
				_stand_down(m)
				if m.direct_op == self:
					m.direct_op = null
		men.clear()
		phase = Phase.DONE

	func _stand_down(m) -> void :
		m.peek_through = Vector3.INF
		m.peek_post = Vector3.INF
		m.stack_at = Vector3.INF
		if m.body != null and is_instance_valid(m.body) and not m.body.throwing:
			m.body.toss_style = Soldier.TossStyle.NONE
			m.body.toss_frame = Vector3.ZERO

	func pulse() -> void :
		_step()



	func shelters(n) -> bool:
		return hole != null and hole.b != null and not hole.b.fallen and hole.b.contains(n.global_position, 0.2)


	func leave(m) -> void :
		_stand_down(m)
		if m.direct_op == self:
			m.direct_op = null
		men.erase(m)
		if m == thrower:
			thrower = null

	func _enemy_inside() -> bool:
		var now: = DIRECT._now()
		for m in _men_ok():
			for id in m.contacts:
				var c = m.contacts[id]
				if c.enemy == null or c.enemy.dead or c.enemy.downed or c.enemy.surrendered:
					continue
				if now - float(c.last_seen) < 8.0 and hole.b.contains(c.last_pos, 0.6):
					return true
		return false


	func _step() -> void :
		var now: = DIRECT._now()
		if now - _last < 0.12:
			return
		_last = now
		var live: = _men_ok()
		if live.is_empty() or hole.b.fallen:
			_end_all()
			return
		var el: = now - since
		match phase:
			Phase.APPROACH:
				var there: = 0
				for m in live:
					if _on_post(m):
						there += 1
				var thrower_there: bool = thrower != null and _on_post(thrower)

				if there >= live.size() or (thrower_there and there >= ceili(float(live.size()) * 0.6) and el > 6.0) or el > DirectBreach.APPROACH_S\
				or ( not hole.door and el > DirectBreach.REACH_S):
					if hole.door:
						_stack()
					else:
						_to(Phase.THROW)
			Phase.STACK:
				if el > DirectBreach.SETTLE_S:
					_look()
			Phase.PEEK:
				if el > DirectBreach.PEEK_S:
					seen = _enemy_inside()
					if seen and thrower != null and _ok(thrower) and thrower.body.grenades > 0:
						_to(Phase.FRAG)
						_toss()
					else:
						_entry()
			Phase.FRAG:
				if thrower != null and _ok(thrower) and thrower.body._throw_released:
					_head_back(thrower)
				if el > DirectBreach.FRAG_S:
					_entry()
			Phase.THROW:
				_window_throw(el)
			Phase.WAIT:
				if el > DirectBreach.WAIT_S:
					_end_all()
			Phase.ENTRY:
				_end_all()

	func _stack() -> void :
		_to(Phase.STACK)
		for m in _men_ok():
			m.direct_job = null
			if m == thrower or m == second:
				continue
			m.stack_at = posts[m]

	func _look() -> void :
		_to(Phase.PEEK)
		for m in [thrower, second]:
			if m != null and _ok(m):
				m.peek_post = posts[m]
				m.peek_through = hole.inside(2.6)
				m.peek_side = m == thrower

	func _head_back(m) -> void :
		m.peek_through = Vector3.INF
		m.stack_at = posts.get(m, Vector3.INF)


	func _toss() -> void :
		var s = thrower.body
		s.toss_style = Soldier.TossStyle.CORNER
		s.toss_frame = hole.pos - _right_of_in() * (hole.w * 0.5 + 0.06) + hole.normal * 0.03 + Vector3.UP * 1.3
		s.throw_through = hole
		s.throw_pin = true
		if not s.start_throw(hole.inside(2.4)):
			s.toss_style = Soldier.TossStyle.NONE
			s.toss_frame = Vector3.ZERO
			s.throw_through = null
			s.throw_pin = false
			_entry()

	func _window_throw(el: float) -> void :
		if thrower == null or not _ok(thrower):

			var nades: Array = _men_ok().filter( func(m): return m.body.grenades > 0)
			if nades.is_empty():
				_end_all()
				return
			thrower = nades[0]
			DIRECT.send(thrower, stand, null, true)
			posts[thrower] = stand
			return
		var s = thrower.body
		if s.throwing:
			return
		if thrower._obeying() or s.is_moving():


			if el < DirectBreach.REACH_S:
				return
			var space = s.get_world_3d().direct_space_state
			var hand: = DirectBreach.hand_at(s.global_position, hole)
			if DirectBreach.arc_through(space, hand, hole, Grenade.THROW_CAP, DirectBreach.need(hand.distance_to(hole.middle()))) == Vector3.ZERO:
				if el > DirectBreach.REACH_S * 2.0:
					_end_all()
				return
			s.halt()
			DIRECT.stand_at_feet(thrower)
		if s.grenades <= 0:
			_end_all()
			return
		var near: bool = DirectBreach.tosses(s.global_position.distance_to(Vector3(hole.pos.x, s.global_position.y, hole.pos.z)), hole)
		s.toss_style = Soldier.TossStyle.SHORT if near else Soldier.TossStyle.NONE
		s.throw_through = hole
		s.throw_pin = true
		s.face(thrower._flat_dir(s.global_position, hole.pos))
		if s.start_throw(hole.inside(2.3)):
			_to(Phase.WAIT)
		else:
			s.toss_style = Soldier.TossStyle.NONE
			s.throw_through = null
			s.throw_pin = false
			if el > 6.0:
				_end_all()

	func _entry() -> void :
		_to(Phase.ENTRY)
		var live: = _men_ok()
		var spots: = _inside_spots(live.size())
		var i: = 0
		for m in live:
			_stand_down(m)
			var e: Array = spots[i] if i < spots.size() else [hole.inside(1.5), null]
			i += 1
			DIRECT.send_into(m, hole.b, e[0], e[1])


	func _inside_spots(n: int) -> Array:
		var out: Array = []
		var at: Vector3 = hole.inside(1.4)
		var taken: = {}
		var cov = null
		if not men.is_empty():
			cov = men[0].cover
		if cov != null and cov.has_method("near"):
			var team: int = men[0].body.team
			for p in cov.near(at, 9.0, team):
				if out.size() >= n:
					break
				if p == null or taken.has(p) or p.carrier != null or not p.is_valid() or p.reserved_by != null:
					continue
				if absf(p.position.y - hole.floor_y) > 0.7 or not hole.b.contains(p.position, -0.2):
					continue
				taken[p] = true
				out.append([p.position, p])
		var i: = 0
		while out.size() < n:
			var a: = TAU * float(i) * 0.618034
			var r: = 1.1 * sqrt(float(i + 1))
			var q: Vector3 = at + Vector3(cos(a), 0.0, sin(a)) * r
			var mp = men[0].map if not men.is_empty() else null
			if mp != null and mp.is_solid_world(q):
				q = at
			out.append([q, null])
			i += 1
		return out


	func think(b) -> bool:
		_step()
		if phase == Phase.DONE or b.direct_op != self:
			return false
		match phase:
			Phase.STACK, Phase.PEEK, Phase.FRAG:
				return true
			Phase.THROW, Phase.WAIT:
				return b == thrower and not b._obeying()
		return false
