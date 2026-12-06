class_name DirectBlow
extends RefCounted
















const DIRECT: = preload("res://scripts/ai/direct_control.gd")

enum Phase{APPROACH, SET, FUSE, DUST, DONE}

static var on: bool = not UserArgs.args.has("--noblowwall")

const SET_S: = 2.4
const FUSE_S: = 4.5
const DUST_S: = 0.8

const APPROACH_S: = 40.0

const STAND: = 0.62
const STACK_ALONG: = 3.6
const STACK_STEP: = 1.05

const LETHAL: = 2.6
const BLAST: = 3.3
const DAMAGE: = 120.0
const WALL_R: = 1.9
const WALL_POWER: = 8.0
const HOLE_W: = 2.0

const FLOOR_H: = 2.8


const GENERAL_CHANCE: = 0.35


static var general_chance: = GENERAL_CHANCE
static var blown: = 0

static var fuse_waits: bool = not UserArgs.args.has("--oldblowfuse")
const FUSE_HOLD: = 4.0
static var fuse_held: = 0
static var general_blown: = 0


static var live: Array = []


static func tick() -> void :
	if live.is_empty():
		return
	for op in live.duplicate():
		if op != null and op.phase != Phase.DONE:
			op._step()
		else:
			live.erase(op)



static func wall_under(game, from: Vector3, to: Vector3) -> Dictionary:
	if game == null or game.arena == null:
		return {}
	var space = game.get_viewport().get_world_3d().direct_space_state

	var q: = PhysicsRayQueryParameters3D.create(from, to, Soldier.LAYER_WORLD)
	var hit: Dictionary = space.intersect_ray(q)
	if hit.is_empty():
		return {}
	var n: Vector3 = hit.normal
	if absf(n.y) > 0.4:
		return {}
	var p: Vector3 = hit.position
	var b = game.arena.building_at(p, 0.8)
	if b == null or not (b is BuildingGen.Building) or b.fallen or p.y > FLOOR_H:
		return {}
	var flat: = Vector3(n.x, 0.0, n.z).normalized()

	flat = Vector3(signf(flat.x), 0.0, 0.0) if absf(flat.x) > absf(flat.z) else Vector3(0.0, 0.0, signf(flat.z))
	return {"b": b, "at": Vector3(p.x, 1.05, p.z), "normal": flat}



static func start(men: Array, b, at: Vector3, normal: Vector3) -> bool:
	if not on or b == null or b.fallen:
		return false
	var live: Array = DIRECT.men_of(men)
	if live.is_empty():
		return false
	var op: = Op.new()
	op.begin(live, b, at, normal, false)
	return true




static func general_try(sq, b, live: Array, mid: Vector3) -> bool:
	if not on or b == null or b.fallen or live.size() < 3 or randf() > general_chance or sq == null or sq.game == null\
	or mid == Vector3.INF:
		return false
	var c: Vector3 = sq.centre()
	var space = sq.game.get_viewport().get_world_3d().direct_space_state


	var to_mid: = Vector3(mid.x - c.x, 0.0, mid.z - c.z)
	if to_mid.length_squared() < 0.25:
		return false
	var perp: = to_mid.normalized().cross(Vector3.UP)
	var hit: Dictionary = {}
	for off: float in [0.0, 3.0, -3.0, 6.0, -6.0]:
		var q: = PhysicsRayQueryParameters3D.create(c + Vector3.UP * 1.05, Vector3(mid.x, 1.05, mid.z) + perp * off, Soldier.LAYER_WORLD)
		var got: Dictionary = space.intersect_ray(q)
		if not got.is_empty() and absf(got.normal.y) <= 0.4 and c.distance_to(got.position) <= 40.0 and b.contains(got.position, 0.8):
			hit = got
			break
	if hit.is_empty():
		return false
	var n: Vector3 = hit.normal
	var flat: = Vector3(signf(n.x), 0.0, 0.0) if absf(n.x) > absf(n.z) else Vector3(0.0, 0.0, signf(n.z))
	for m in live:
		DIRECT.set_on(m, true)
	var men: Array = DIRECT.men_of(live)
	if men.size() < 3:
		for m in live:
			DIRECT.set_on(m, false)
		return false
	var op: = Op.new()
	op.begin(men, b, Vector3(hit.position.x, 1.05, hit.position.z), flat, true)
	if not TickCrew.phase or TickCrew.tally(&"DirectBlow.general_blown"):
		general_blown += 1
	return true


class Op:
	extends RefCounted
	var b = null
	var at: = Vector3.ZERO

	var side: = Vector3.ZERO
	var along: = Vector3.ZERO
	var into: = Vector3.INF
	var men: Array = []
	var setter = null
	var posts: = {}
	var stack_post: = Vector3.INF
	var phase: = Phase.APPROACH
	var since: = 0.0
	var set_t: = INF
	var charge: MeshInstance3D = null
	var general: = false
	var team: = 0
	var _last: = - INF

	var game = null

	func begin(live: Array, in_b, p: Vector3, n: Vector3, by_general: bool) -> void :
		b = in_b
		at = p
		general = by_general
		game = live[0].game
		DirectBlow.live.append(self)
		var c: = Vector3.ZERO
		for m in live:
			c += m.body.global_position
		c /= float(live.size())

		side = n if (c - p).dot(n) >= 0.0 else - n
		along = Vector3( - side.z, 0.0, side.x)
		into = p - side * 2.2
		team = live[0].body.team
		live.sort_custom( func(x, y):
			return x.body.global_position.distance_squared_to(p) < y.body.global_position.distance_squared_to(p))
		men = live.duplicate()
		setter = men[0]
		var map = setter.map
		var ground: = Vector3(p.x, setter.body.global_position.y, p.z)
		posts[setter] = ground + side * DirectBlow.STAND
		var i: = 0
		for m in men:
			DIRECT.leave_op(m)
			m.direct_op = self
			if m == setter:
				continue
			posts[m] = _stack_spot(ground, i, map)
			i += 1
		stack_post = _stack_spot(ground, i, map)
		for m in men:
			DIRECT.send(m, posts[m], null, true)
		since = DIRECT._now()

	func _stack_spot(ground: Vector3, i: int, map) -> Vector3:
		var sg: = 1.0 if i % 2 == 0 else -1.0
		var row: = float(i / 2)
		for k in 2:
			var q: Vector3 = ground + side * DirectBlow.STAND + along * sg * (DirectBlow.STACK_ALONG + row * DirectBlow.STACK_STEP)
			if map == null or not map.is_solid_world(q):
				return q
			sg = - sg
		return ground + side * (DirectBlow.STACK_ALONG + row * DirectBlow.STACK_STEP)

	func _ok(m) -> bool:
		return is_instance_valid(m) and m.direct_on and m.direct_op == self and DIRECT.can(m)

	func _live() -> Array:
		return men.filter( func(m): return _ok(m))

	func _to(ph: int) -> void :
		phase = ph
		since = DIRECT._now()

	func _on_post(m) -> bool:
		return not m._obeying() and m.body.global_position.distance_to(posts.get(m, m.body.global_position)) < 1.2

	func pulse() -> void :
		_step()

	func _step() -> void :
		var now: = DIRECT._now()
		if now - _last < 0.1:
			return
		_last = now
		var live: = _live()
		var el: = now - since
		match phase:
			Phase.APPROACH:
				if live.is_empty() or b == null or b.fallen:
					_end()
					return
				if setter == null or not _ok(setter):
					setter = live[0]
					posts[setter] = Vector3(at.x, setter.body.global_position.y, at.z) + side * DirectBlow.STAND
					DIRECT.send(setter, posts[setter], null, true)
					return
				if _on_post(setter):
					_to(Phase.SET)
					for m in live:
						if m != setter:
							m.stack_at = posts[m]
				elif el > DirectBlow.APPROACH_S:
					_end()
			Phase.SET:
				if setter == null or not _ok(setter):


					if setter != null and is_instance_valid(setter) and setter.body != null\
					and is_instance_valid(setter.body):
						setter.body.plant_on = false
					if charge != null:
						_to(Phase.FUSE)
						set_t = now
					elif live.is_empty():
						_end()
					else:
						_to(Phase.APPROACH)
					return
				var s = setter.body
				s.plant_at = at
				s.plant_on = true
				s.halt()
				s.set_stance(0.94)
				s.face( - side)
				if el > DirectBlow.SET_S * 0.6 and charge == null:
					_place_charge(s)
				if el > DirectBlow.SET_S:
					s.plant_on = false
					set_t = now
					_to(Phase.FUSE)
					posts[setter] = stack_post
					DIRECT.send(setter, stack_post, null, true)
			Phase.FUSE:
				if setter != null and _ok(setter) and not setter._obeying():
					setter.stack_at = stack_post
				if now - set_t > DirectBlow.FUSE_S:




					if DirectBlow.fuse_waits and now - set_t < DirectBlow.FUSE_S + DirectBlow.FUSE_HOLD and _own_in_ring():
						DirectBlow.fuse_held += 1
						return
					_boom()
					_to(Phase.DUST)
			Phase.DUST:
				if el > DirectBlow.DUST_S:
					_entry()



	func _own_in_ring() -> bool:
		var g = game if game != null and is_instance_valid(game) else null
		if g == null or g.get("soldiers") == null:
			return false
		var any: = false
		var r: float = DirectBlow.LETHAL + 0.4
		for s in g.soldiers:
			if not is_instance_valid(s) or s.dead or s.downed or int(s.team) != team:
				continue
			var d: Vector3 = s.global_position - at
			if absf(d.y) > 2.0 or Vector2(d.x, d.z).length() > r:
				continue
			any = true
		if any:
			for m in DIRECT.men_of(men):
				if _ok(m) and posts.has(m):
					m.stack_at = posts[m]
		return any


	func _place_charge(s) -> void :
		var bx: = BoxMesh.new()
		bx.size = Vector3(0.34, 0.24, 0.1)
		charge = MeshInstance3D.new()
		charge.name = "WallCharge"
		charge.mesh = bx
		charge.material_override = Grenade._shared_body_material()
		s.game.add_child(charge)
		charge.global_position = at + side * 0.05
		charge.look_at(at + side, Vector3.UP)

	func _boom() -> void :
		var g = game if game != null and is_instance_valid(game) else null
		if charge != null and is_instance_valid(charge):
			if g == null:
				g = charge.get_parent()
			charge.queue_free()
		charge = null
		if g == null or b == null or b.fallen:
			return
		var src: Node = setter.body if setter != null and is_instance_valid(setter) and setter.body != null else null
		var p: Vector3 = at - side * 0.1
		g.on_explosion(p, team, side, 1.0, ExplosionFX.Kind.GRENADE)


		g.apply_blast(at - side * 0.8, team, src, DirectBlow.LETHAL, DirectBlow.BLAST, DirectBlow.DAMAGE, Vehicle.GRENADE_ARMOUR)
		g._break_ground(p, DirectBlow.WALL_R, DirectBlow.WALL_POWER, 1.0, false, DirectBlow.HOLE_W)
		DirectBlow.blown += 1



	func _entry() -> void :
		var live: = _live()
		var beyond: Vector3 = at - side * 2.0
		var g = game if game != null and is_instance_valid(game) else (live[0].game if not live.is_empty() else null)
		var through = b
		if g != null and g.arena != null and not b.contains(beyond, 0.0):





			var from_inside: bool = b.contains(at + side * 1.0, 0.0)
			var rr: Rect2 = b.rect.grow(-1.2)
			var cl: = Vector3(clampf(beyond.x, rr.position.x, rr.end.x), beyond.y, clampf(beyond.z, rr.position.y, rr.end.y))
			if not from_inside and rr.size.x > 0.0 and rr.size.y > 0.0 and b.contains(cl, 0.0):
				beyond = cl
			else:
				through = null
			for d: float in ([] if through != null else [2.0, 3.5, 5.0, 7.0]):
				var q: Vector3 = at - side * d
				if b.contains(q, 0.0):
					through = b
					beyond = q
					break
				var other = g.arena.building_at(q, 0.3)
				if other != null:
					through = other
					beyond = q
					break
		var spots: = _inside(live.size(), through, beyond)
		var i: = 0
		for m in live:
			m.stack_at = Vector3.INF
			if m.body != null:
				m.body.plant_on = false
			var e: Array = spots[i] if i < spots.size() else [into, null]
			i += 1
			if through != null:
				DIRECT.send_into(m, through, e[0], e[1])
			else:
				DIRECT.send(m, e[0], null, true)
		_end()


	func _inside(n: int, in_b, room: = Vector3.INF) -> Array:
		var out: Array = []
		var from: Vector3 = room if room != Vector3.INF else at - side * 1.6
		from.y = men[0].body.global_position.y if not men.is_empty() and is_instance_valid(men[0]) else 0.0
		var cov = men[0].cover if not men.is_empty() and is_instance_valid(men[0]) else null

		var blk = in_b.get("block") if in_b != null else null
		var pad: float = 0.3 if blk != null else -0.2
		if cov != null and cov.has_method("near"):
			for p in cov.near(from, 8.0, team):
				if out.size() >= n:
					break
				if p == null or p.carrier != null or not p.is_valid() or p.reserved_by != null:
					continue
				if in_b != null and not in_b.contains(p.position, pad):
					continue
				if blk != null and (p.position.y > BlockRoute.UPPER_Y or p.upper):
					continue

				if in_b == null and (b.contains(p.position, 0.0) or (p.position - at).dot(side) > 0.0):
					continue
				out.append([p.position, p])
		var i: = 0
		while out.size() < n:
			var a: = TAU * float(i) * 0.618034
			var q: Vector3 = from + Vector3(cos(a), 0.0, sin(a)) * 1.1 * sqrt(float(i + 1))
			var mp = men[0].map if not men.is_empty() and is_instance_valid(men[0]) else null
			if mp != null and mp.is_solid_world(q):
				q = from
			out.append([q, null])
			i += 1
		return out

	func _end() -> void :
		phase = Phase.DONE
		DirectBlow.live.erase(self)
		if charge != null and is_instance_valid(charge):
			charge.queue_free()
		charge = null
		for m in men:
			if is_instance_valid(m):
				m.stack_at = Vector3.INF
				if m.body != null and is_instance_valid(m.body):
					m.body.plant_on = false
				if m.direct_op == self:
					m.direct_op = null
				if general and m.direct_on:



					DIRECT.set_on(m, false)
					m.clear_order(true)
		men.clear()

	func leave(m) -> void :
		if m.body != null and is_instance_valid(m.body):
			m.body.plant_on = false
		m.stack_at = Vector3.INF
		if m.direct_op == self:
			m.direct_op = null
		men.erase(m)
		if m == setter:
			setter = null

	func think(b_) -> bool:
		_step()
		if phase == Phase.DONE or b_.direct_op != self:
			return false
		match phase:
			Phase.SET:
				return b_ == setter or b_.stack_at != Vector3.INF
			Phase.FUSE, Phase.DUST:
				return true
		return false
