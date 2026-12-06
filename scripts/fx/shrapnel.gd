class_name Shrapnel
extends Node








































































const EDGE: = 0.18

const LAMBDA_EDGE: = 0.198451


const TAIL: = 1.0

const REACH_X: = 3.0

const CROUCH: = 0.55

const OVERKILL: = 20.0

const WOUND: = 30.0


const HIT_K: = 0.02
const HIT_V0: = 1200.0

const HIT_NOW: = 0.02


static var rate: = 1.0




static func expected(d: float, radius: float) -> float:
	var x: = d / maxf(radius, 0.5)
	if x <= 1.0:
		return LAMBDA_EDGE * rate
	if x > REACH_X:
		return 0.0
	return LAMBDA_EDGE * rate / (x * x) * exp( - (x - 1.0) / TAIL)



static func hit_chance(d: float, radius: float) -> float:
	return 1.0 - exp( - expected(d, radius))



static func reach(radius: float) -> float:
	return maxf(radius, 0.5) * REACH_X




static func exposed(s: Soldier) -> float:
	var e: = lerpf(1.0, CROUCH, clampf(s.crouch_amount, 0.0, 1.0))
	if s.prone != null and s.prone.low > 0.0:
		e = lerpf(e, PRONE, s.prone.low)
	return e







const PRONE: = 0.3



static func flight_time(d: float) -> float:
	return (exp(HIT_K * d) - 1.0) / (HIT_K * HIT_V0)














const GRAD: = -1




const AIR_SHELL: = -2
const PROFILE: = {
	AIR_SHELL: [170, 1150.0, 1.2, 36.0, 0.12, 0, 0.0, 0.0], 
	ExplosionFX.Kind.GRENADE: [26, 1350.0, 0.35, 30.0, 0.1, 5, 0.0, 1.0], 
	ExplosionFX.Kind.ROCKET: [24, 1500.0, 0.5, 34.0, 0.08, 6, 0.35, 1.2], 
	GRAD: [54, 1200.0, 2.0, 62.0, 0.14, 12, 0.5, 2.2], 
	ExplosionFX.Kind.SHELL: [40, 1150.0, 1.4, 48.0, 0.12, 9, 0.45, 1.6], 


	ExplosionFX.Kind.VEHICLE: [10, 380.0, 25.0, 26.0, 0.35, 3, 0.0, 1.8], 
	ExplosionFX.Kind.BOMB: [30, 650.0, 12.0, 42.0, 0.35, 8, 0.0, 2.4], 
	ExplosionFX.Kind.BOMB_SMALL: [22, 600.0, 8.0, 32.0, 0.35, 6, 0.0, 1.8], 
	ExplosionFX.Kind.HEAVY_ARTILLERY: [70, 1100.0, 3.0, 82.0, 0.15, 14, 0.5, 3.0], 
	ExplosionFX.Kind.AIR_BOMB: [96, 1500.0, 5.0, 105.0, 0.16, 20, 0.3, 4.0], 
}



const K_DRAG: = 0.0027



const SIZE_E: = 0.22
const SIZE_MIN: = 0.26
const SIZE_MAX: = 1.4





const D_MIN: = 1.6
const NEAR_FRAC: = 0.07

const NEAR_SKIP: = 1.2

const SCAR_SHARE: = 0.55

const ROOM_EDGE: = 0.45


const AIR_H: = 1.4

const STEEL: = 0
const LOFT: = 1
const CLOD: = 2



const DRAIN_US: = 1500
const STALE: = 0.35



const FALLBACK_MAX: = 10
const LOOKAHEAD: = 0.02

const MAX_PENDING: = 1400



class Burst:

	var spray: = 0
	var kind: = 0
	var shock: = false
	var air: = false
	var rel: = 1.0
	var at: = Vector3.ZERO
	var gy: = 0.0
	var n: = Vector3.UP
	var t0: = 0.0
	var built: = false

	var c: = 0
	var drawn: = 0
	var fam: = PackedByteArray()
	var keep: = PackedByteArray()
	var dir: = PackedVector3Array()
	var dist: = PackedFloat32Array()
	var time: = PackedFloat32Array()
	var size: = PackedFloat32Array()
	var dip: = PackedFloat32Array()
	var k: = PackedFloat32Array()
	var v: = PackedFloat32Array()
	var m: = PackedFloat32Array()
	var jit: = PackedFloat32Array()
	var order: = PackedInt32Array()



	var room: = false


	var box: Dictionary = {}


	var lean: = Vector2.ZERO
	var oval: = 1.0


	var thin: = 1.0



var bursts: = 0
var drawn: = 0
var on_walls: = 0
var stopped: = 0


var density: = 1.0


var log_bursts: = false

var last: Burst = null


var record: = false
var landed: Array = []

var _strikes: StrikeFX
var _impacts: ImpactFX
var _jobs: Array[Burst] = []
var _pending: = 0
var _seeder: = RandomNumberGenerator.new()
var _q: = PhysicsRayQueryParameters3D.new()


func setup(strikes: StrikeFX, impacts: ImpactFX) -> void :
	_strikes = strikes
	_impacts = impacts
	_seeder.randomize()
	_q.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
	_q.collide_with_areas = false
	_q.collide_with_bodies = true



func next_seed() -> int:
	return int(_seeder.randi() & 2147483647)



func seed_with(s: int) -> void :
	_seeder.seed = s






func burst(at: Vector3, gy: float, n: Vector3, rel: float, kind: int, shock: bool, 
		air: bool, spray: int, room: Dictionary = {}, lean: = Vector2.ZERO, oval: = 1.0, thin: = 1.0) -> void :
	if log_bursts:


		print("[frags]%s burst seed %d %s rel %.2f" % [_role(), spray, 
			"AIRBURST" if kind == AIR_SHELL else ("GRAD" if kind == ExplosionFX.Kind.ROCKET and shock
				else ExplosionFX.Kind.keys()[kind]), rel])



	if TunnelNet.fx_layer(at) != 1:
		return
	var p: = _profile(kind, shock)
	var r: float = float(p[3]) * pow(maxf(rel, 0.1), 0.7)

	if kind == AIR_SHELL:
		r *= maxf(oval, 1.0)
	if not _in_view(Vector3(at.x, gy, at.z), r):
		return
	if _pending > MAX_PENDING:
		return
	var b: = Burst.new()
	b.spray = spray
	b.kind = kind
	b.shock = shock
	b.air = air
	b.rel = rel
	b.at = at
	b.gy = gy
	b.n = n.normalized() if n.length_squared() > 0.01 else Vector3.UP
	b.t0 = _now()
	b.room = not room.is_empty()
	b.box = room
	b.lean = lean
	b.oval = oval
	b.thin = clampf(thin, 0.0, 1.0)
	_jobs.append(b)

	_pending += int(p[0]) + int(p[5])
	bursts += 1



func owed() -> bool:
	return not _jobs.is_empty()




func drain(budget_us: int) -> int:
	var end: = Time.get_ticks_usec() + budget_us
	var done: = 0
	var now: = _now()
	var atlas: = _atlas()
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	var space: PhysicsDirectSpaceState3D = get_viewport().world_3d.direct_space_state\
	if is_inside_tree() else null
	var i: = 0
	while i < _jobs.size():
		var b: = _jobs[i]
		if not b.built:
			_build(b)
			done += 1
		var waiting: = false
		while b.c < b.order.size():
			if done > 0 and Time.get_ticks_usec() >= end:
				return done
			var f: = b.order[b.c]
			if not atlas:


				if b.t0 + b.time[f] > now + LOOKAHEAD:
					waiting = true
					break
			b.c += 1
			_pending -= 1
			done += 1
			if not atlas and b.drawn >= FALLBACK_MAX:
				continue
			if _land(b, f, now, atlas, cam, space):
				b.drawn += 1
		if waiting:
			i += 1
			continue
		_jobs.remove_at(i)
	return done


func clear() -> void :
	_jobs.clear()
	_pending = 0


func summary() -> String:
	return "shrapnel %s: %d bursts, %d fragments drawn (%d on walls, %d stopped by hulls)" % [
		"strikes" if _atlas() else "old dust", bursts, drawn, on_walls, stopped]




func _profile(kind: int, shock: bool) -> Array:
	if kind == AIR_SHELL:
		return PROFILE[AIR_SHELL]
	if kind == ExplosionFX.Kind.ROCKET and shock:
		return PROFILE[GRAD]
	return PROFILE.get(kind, PROFILE[ExplosionFX.Kind.GRENADE])




func _build(b: Burst) -> void :
	b.built = true
	var rng: = RandomNumberGenerator.new()
	rng.seed = b.spray
	var p: = _profile(b.kind, b.shock)

	var rel: = b.rel / (1.3 if b.kind == ExplosionFX.Kind.VEHICLE else 1.0)
	rel = clampf(rel, 0.15, 3.0)
	var v0: = float(p[1])
	var m0: = float(p[2]) * 0.001 * rel
	var reach: = float(p[3]) * pow(rel, 0.7)
	var loft: = 0.0 if b.room else float(p[4])
	var lobes: = float(p[6])
	var crater: = float(p[7]) * sqrt(rel)
	var h: = maxf(b.at.y - b.gy, 0.05)
	var airburst: = h > AIR_H

	var n_steel: = maxi(int(round(float(p[0]) * pow(rel, 1.5) * rng.randf_range(0.7, 1.35)
		* (1.2 if b.air else 1.0))), 3)

	var air_shell: = b.kind == AIR_SHELL
	if air_shell:
		n_steel = int(round(float(p[0]) * rng.randf_range(0.85, 1.15)))

		if b.thin < 1.0:
			n_steel = maxi(int(round(float(n_steel) * b.thin)), 6)


	var lean: = Vector2.RIGHT
	if air_shell:
		lean = b.lean.normalized() if b.lean.length_squared() > 1.0 else Vector2.from_angle(rng.randf() * TAU)
	var n_clod: = 0 if airburst or b.room else maxi(int(round(float(p[5]) * rel * rng.randf_range(0.6, 1.4))), 0)
	var total: = n_steel + n_clod


	var axis: = rng.randf() * TAU
	var seams: = PackedFloat32Array()
	for _s in 2 + rng.randi() % 4:
		seams.append(rng.randf() * TAU)

	var wall: = absf(b.n.y) < 0.5
	var face: = atan2(b.n.z, b.n.x)
	var dmin: = maxf(D_MIN * sqrt(maxf(rel * _tier(b.kind), 0.3)), NEAR_FRAC * reach)

	var fam_a: = PackedByteArray()
	var keep: = PackedByteArray()
	var dir_a: = PackedVector3Array()
	var dist_a: = PackedFloat32Array()
	var time_a: = PackedFloat32Array()
	var size_a: = PackedFloat32Array()
	var dip_a: = PackedFloat32Array()
	var k_a: = PackedFloat32Array()
	var v_a: = PackedFloat32Array()
	var m_a: = PackedFloat32Array()
	var jit_a: = PackedFloat32Array()
	fam_a.resize(total)
	keep.resize(total)
	dir_a.resize(total)
	dist_a.resize(total)
	time_a.resize(total)
	size_a.resize(total)
	dip_a.resize(total)
	k_a.resize(total)
	v_a.resize(total)
	m_a.resize(total)
	jit_a.resize(total)
	var sum: = 0.0
	for i in total:
		var fam: = CLOD if i >= n_steel else (LOFT if rng.randf() < loft else STEEL)

		var az: float
		var u: = rng.randf()
		if wall:
			az = face + asin(clampf(2.0 * rng.randf() - 1.0, -1.0, 1.0))
		elif u < lobes:
			az = axis + (PI if rng.randf() < 0.5 else 0.0) + rng.randfn(0.0, 0.3)
		elif u < lobes + 0.22:
			az = seams[rng.randi() % seams.size()] + rng.randfn(0.0, 0.07)
		else:
			az = rng.randf() * TAU
		var dir: = Vector3(cos(az), 0.0, sin(az))
		var m: = clampf(m0 * pow( - log(1.0 - rng.randf() * 0.995), 2.0), m0 * 0.02, m0 * 30.0)
		var k: = K_DRAG / pow(m, 1.0 / 3.0)
		var v: = v0 * rng.randf_range(0.88, 1.1)
		var jit: = rng.randf_range(0.85, 1.15)
		var d: float
		var t: float
		var size: float
		var dip: float
		match fam:
			STEEL:
				if b.room:


					dip = asin(rng.randf_range(-0.12, 0.88))
					d = maxf(reach, 3.0)
				elif air_shell:


					var o: = _air_spray(rng, az, lean, b.oval)
					d = maxf(o.length(), 0.3)
					dir = Vector3(o.x, 0.0, o.y) / d
					dip = atan2(h, d)
				elif airburst and rng.randf() < 0.35:

					var el: = deg_to_rad(rng.randf_range(8.0, 60.0))
					d = maxf(h / tan(el), 0.5)
					dip = el
				else:



					var own: = maxf(reach * clampf(pow(m / m0, 0.3), 0.35, 1.7), dmin * 1.5)
					d = dmin * pow(own / dmin, pow(rng.randf(), 1.15))

					dip = atan2(h, d) + deg_to_rad(rng.randf_range(0.0, 14.0))
				var s: = d if b.room else sqrt(d * d + h * h)
				t = (exp(k * s) - 1.0) / (k * v)
				size = _size_of(m, v * exp( - k * s)) * jit
			LOFT:
				d = rng.randf_range(0.15, 0.6) * reach
				t = rng.randf_range(0.9, 2.8) * sqrt(maxf(rel, 0.3))
				size = rng.randf_range(0.24, 0.4)
				dip = deg_to_rad(rng.randf_range(55.0, 80.0))
			_:
				d = crater * rng.randf_range(1.5, 6.0)
				var th: = deg_to_rad(rng.randf_range(38.0, 72.0))
				var vv: = sqrt(d * 9.8 / maxf(sin(2.0 * th), 0.1))
				t = 2.0 * vv * sin(th) / 9.8
				size = rng.randf_range(0.32, 0.6) * clampf(sqrt(rel), 0.6, 1.3)
				dip = th
		fam_a[i] = fam
		dir_a[i] = dir
		dist_a[i] = d
		time_a[i] = t
		size_a[i] = size
		dip_a[i] = dip
		k_a[i] = k
		v_a[i] = v
		m_a[i] = m
		jit_a[i] = jit


		keep[i] = 1 if float(hash(b.spray * 1000003 + i) & 65535) / 65536.0 < density else 0

		sum += dir.x + 2.0 * dir.z + m * 1000.0

	var idx: Array[int] = []
	for i in total:
		idx.append(i)
	idx.sort_custom( func(x: int, y: int) -> bool: return time_a[x] < time_a[y])
	b.order = PackedInt32Array(idx)
	b.fam = fam_a
	b.keep = keep
	b.dir = dir_a
	b.dist = dist_a
	b.time = time_a
	b.size = size_a
	b.dip = dip_a
	b.k = k_a
	b.v = v_a
	b.m = m_a
	b.jit = jit_a
	_pending += total - (int(p[0]) + int(p[5]))
	last = b
	if log_bursts:
		print("[frags]%s spray seed %d: %d steel, %d clods, sum %.2f" % [_role(), b.spray, 
			n_steel, n_clod, sum])




func _land(b: Burst, f: int, now: float, atlas: bool, cam: Camera3D, 
		space: PhysicsDirectSpaceState3D) -> bool:
	if b.keep[f] == 0:
		return false
	var fam: = b.fam[f]
	if not atlas and fam == LOFT:
		return false
	var dir: = b.dir[f]
	var g: = Vector3(b.at.x, b.gy, b.at.z)
	var p: = g + dir * b.dist[f]


	if fam != STEEL and cam != null and not cam.is_position_in_frustum(p):
		return false
	var t: = b.time[f]
	var size: = b.size[f]
	var dip: = b.dip[f]
	var normal: = Vector3.UP
	var along: = (dir * cos(dip) + Vector3.DOWN * sin(dip)).normalized()


	var scar: = false
	if b.room and fam == STEEL:
		if space == null:
			return false
		var d3: = Vector3(dir.x * cos(dip), sin(dip), dir.z * cos(dip))
		var from_r: = b.at + Vector3.UP * 0.12
		_q.from = from_r
		_q.to = from_r + d3 * b.dist[f]
		var hit_r: = space.intersect_ray(_q)
		if hit_r.is_empty() or hit_r.collider is Vehicle:
			return false
		var hp_r: Vector3 = hit_r.position
		if not RoomBlast.inside(b.box, hp_r, - ROOM_EDGE) or hp_r.y < float(b.box.floor) - 0.3\
		or hp_r.y > float(b.box.ceil) + 0.6:
			return false
		var s_r: = from_r.distance_to(hp_r)
		if s_r < NEAR_SKIP * 0.75:
			return false
		t = (exp(b.k[f] * s_r) - 1.0) / (b.k[f] * b.v[f])
		size = _size_of(b.m[f], b.v[f] * exp( - b.k[f] * s_r)) * b.jit[f]
		p = hp_r
		normal = hit_r.normal
		along = d3
		if normal.y < StrikeFX.GROUND_Y:
			on_walls += 1

		scar = float(hash(b.spray * 7919 + f) & 65535) / 65536.0 < SCAR_SHARE
	elif fam == STEEL and space != null:
		var from: = b.at + b.n * 0.2
		var to: = p + (p - from).normalized() * 0.6
		_q.from = from
		_q.to = to
		var hit: = space.intersect_ray(_q)
		if not hit.is_empty():
			var hp: Vector3 = hit.position
			var s: = from.distance_to(hp)
			if s < NEAR_SKIP:
				return false
			if hit.collider is Vehicle:
				stopped += 1
				return false
			var hn: Vector3 = hit.normal
			if hn.y < StrikeFX.GROUND_Y or s < from.distance_to(p) - 0.8:

				t = (exp(b.k[f] * s) - 1.0) / (b.k[f] * b.v[f])
				size = _size_of(b.m[f], b.v[f] * exp( - b.k[f] * s)) * b.jit[f]
				if hn.y < StrikeFX.GROUND_Y:
					along = (hp - from).normalized()
					on_walls += 1
			p = hp
			normal = hn
	if fam == STEEL and cam != null and not cam.is_position_in_frustum(p):
		return false
	var due: = b.t0 + t
	if now - due > STALE:
		return false
	if atlas:

		if not _strikes.fragment(p, normal, along, size * (RoomBlast.SMALL_STRIKE if b.room and RoomBlast.small else 1.0), due):
			return false
	else:
		_impacts.dust(p, normal, size * 1.1, fposmod(float(b.spray) * 0.618 + float(f) * 2.39996, TAU))
	if scar and _impacts != null:
		_impacts.scar(p, normal, size, fposmod(float(b.spray) * 0.618 + float(f) * 2.39996, TAU), due)
	drawn += 1
	if record:
		landed.append([p, normal, due, fam, size])
	return true


func _size_of(m: float, v: float) -> float:
	return clampf(SIZE_E * pow(maxf(0.5 * m * v * v, 1.0), 0.2), SIZE_MIN, SIZE_MAX)








const AIR_CORE: = 7.0
const AIR_BAND: = 30.0
const AIR_EDGE: = 14.0
const AIR_ON: = 3.0
const AIR_ALONG: = 1.16
const AIR_ACROSS: = 0.92


static func _air_spray(rng: RandomNumberGenerator, az: float, lean: Vector2, k: = 1.0) -> Vector2:
	var u: = rng.randf()
	var r: float
	if u < 0.16:
		r = AIR_CORE * sqrt(rng.randf())
	elif u < 0.84:
		r = lerpf(AIR_CORE, AIR_BAND, pow(rng.randf(), 0.85))
	else:
		r = AIR_BAND + AIR_EDGE * pow(rng.randf(), 1.4)
	var o: = Vector2.from_angle(az) * r
	var across: = Vector2( - lean.y, lean.x)


	return (lean * (o.dot(lean) * AIR_ALONG + AIR_ON) + across * (o.dot(across) * AIR_ACROSS)) * ShellAirburst.SCALE * k




func _tier(kind: int) -> float:
	match kind:
		AIR_SHELL:
			return 1.0
		ExplosionFX.Kind.HEAVY_ARTILLERY, ExplosionFX.Kind.AIR_BOMB:
			return 2.4
		ExplosionFX.Kind.SHELL, ExplosionFX.Kind.BOMB:
			return 1.7
		ExplosionFX.Kind.ROCKET, ExplosionFX.Kind.BOMB_SMALL, ExplosionFX.Kind.VEHICLE:
			return 1.4
	return 1.15


func _role() -> String:
	return "" if Net.role == Net.Role.OFF else (" host" if Net.role == Net.Role.HOST else " joiner")


func _atlas() -> bool:
	return _strikes != null and _strikes.enabled




func _in_view(c: Vector3, r: float) -> bool:
	if not is_inside_tree():
		return false
	var cam: = get_viewport().get_camera_3d()
	if cam == null:
		return false
	for pl: Plane in cam.get_frustum():
		if pl.distance_to(c) > r:
			return false
	return true


func _now() -> float:
	return _strikes.now() if _strikes != null else Time.get_ticks_msec() * 0.001
