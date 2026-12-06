class_name Blood
extends RefCounted





























static var enabled: = not UserArgs.args.has("--noblood")
static var _no_body: = UserArgs.args.has("--nobloodbody")
static var _no_ground: = UserArgs.args.has("--nobloodground")


static var old: = UserArgs.args.has("--oldblood")


static var old_spatter: = UserArgs.args.has("--oldspatter")

const SPATTER_REACH: = 1.4


const DRIP_S: = 45.0


const POOL_R: = Vector2(0.55, 0.95)
const POOL_ASPECT: = 1.35







const POOL_LEAST: = 0.15
const POOL_MOST: = 0.32
const POOL_RARE: = 0.24
const POOL_BODY: = 1.45



const POOL_CAP: = 0.85



const POOL_HEAD: = 0.4
const POOL_LEGS: = -0.5
const POOL_SIDE: = Vector2(0.17, 0.22)

const PART_HEAD: = 1
const PART_TORSO: = 2
const PART_LEGS: = 4




const STILL_TICKS: = 20
const CHECK_TICKS: = 10






static var SMEAR_W: = 0.28 if UserArgs.args.has("--oldblood") else 0.3
static var CRAWL_W: = 0.22 if UserArgs.args.has("--oldblood") else 0.24
const SMEAR_STEP: = 0.22
const SMEAR_MAX: = 2.6
const SMEAR_TURN: = 0.94
const SMEAR_EMPTY_M: = 9.0



const SMEAR_FADE_M: = 4.0
const SMEAR_KEEP: = Vector2(0.42, 0.14)



const SMEAR_PAUSE_S: = 0.6
const SMEAR_PAUSE_REFILL: = 0.7
const DRIP_MAX: = 2.4

static var _rng: = RandomNumberGenerator.new()
static var _bodies: Array[WeakRef] = []
const SELF_AID: = preload("res://scripts/units/self_aid.gd")

const BLOOD_MIST: = preload("res://scripts/fx/blood_mist.gd")

const BLOOD_SPLAT: = preload("res://scripts/fx/blood_splat.gd")

const BLOOD_FLOORS: = preload("res://scripts/fx/blood_floors.gd")


static func clock() -> float:

	return TreeBlast.clock_pin if TreeBlast.clock_pin >= 0.0 else Time.get_ticks_msec() * 0.001



static func showing() -> bool:
	return enabled





static func bodies() -> bool:
	return not _no_body and not Quality.is_compat()




static func field(g: Node) -> BloodField:
	if g == null or not is_instance_valid(g) or not (g is Game) or (g as Game).arena == null:
		return null
	return (g as Game).arena.blood





static func _recording(g: Node) -> bool:
	if g == null or not (g is Game) or Net.role == Net.Role.CLIENT:
		return false
	return enabled or Net.role == Net.Role.HOST


static func of(s: Soldier) -> BloodBody:
	if s.blood == null:
		var b: = BloodBody.new(s)
		s.blood = b
		if _bodies.size() >= 512:
			var keep: Array[WeakRef] = []
			for w in _bodies:
				if w.get_ref() != null:
					keep.append(w)
			_bodies = keep
		_bodies.append(weakref(b))
	return s.blood as BloodBody



static func reset() -> void :
	_bodies.clear()
	_rng.seed = 25482170381




static func set_enabled(on: bool, g: Node) -> void :
	enabled = on
	var f: = field(g)
	if f != null:
		f.set_shown(on)
	var sp = BLOOD_SPLAT.have(g)
	if sp != null:
		sp.set_shown(on)
	var fl = BLOOD_FLOORS.have(g)
	if fl != null:
		fl.set_shown(on)
	SELF_AID.set_seep(on)
	var keep: Array[WeakRef] = []
	for w in _bodies:
		var b: = w.get_ref() as BloodBody
		if b == null or not is_instance_valid(b.man):
			continue
		keep.append(w)
		if on:
			if b.wounds > 0 or b.pool >= 0:
				if b.draw_on():
					b.push()
		else:
			b.draw_off()
	_bodies = keep







static func hit(s: Soldier, at: Vector3, dir: Vector3, dmg: float) -> void :
	var g: = s.game
	if not _recording(g) or s.dead:
		return
	var b: = of(s)
	var now: = clock()
	_bleed(b, now, dmg)
	_mark(s, b, at)
	if enabled and bodies():
		b.wound(at, dir, dmg, now)

	if enabled and not s.below:
		BLOOD_MIST.spray(g, at, dir, dmg, s)

	if not _no_ground and not BLOOD_SPLAT.hit(g, s, b, at, dir, dmg, now):
		_spatter(g, s, b, at, dir, dmg, now)
	var nb: = _net(g)
	if nb != null:
		nb.ev_wound(s, at, dir, dmg)



static func hit_seen(s: Soldier, at: Vector3, dir: Vector3, dmg: float) -> void :
	if not enabled or s == null or not is_instance_valid(s):
		return
	var b: = of(s)
	var now: = clock()
	_bleed(b, now, dmg)
	if bodies():
		b.wound(at, dir, dmg, now)
	if not s.below:
		BLOOD_MIST.spray(s.game, at, dir, dmg, s)




static func blast(s: Soldier, from: Vector3, dmg: float) -> void :
	var g: = s.game
	if not _recording(g) or s.dead:
		return
	var away: = s.global_position - from
	away.y = 0.0
	away = away.normalized() if away.length_squared() > 0.0001 else Vector3.FORWARD
	var side: = Vector3( - away.z, 0.0, away.x)
	var n: = clampi(1 + int(dmg / 35.0), 1, 3)
	for i in n:
		var h: = _rng.randf_range(0.25, 1.45) * (0.3 if s.downed else 1.0)
		var at: = s.global_position + Vector3.UP * h + side * _rng.randf_range(-0.16, 0.16)\
		- away * 0.14
		var dir: = (away + Vector3(_rng.randf_range(-0.25, 0.25), _rng.randf_range(-0.2, 0.3), 
			_rng.randf_range(-0.25, 0.25))).normalized()
		hit(s, at, dir, dmg / float(n))


static func _bleed(b: BloodBody, now: float, dmg: float) -> void :
	b.drip_until = maxf(b.drip_until, now + DRIP_S * clampf(0.6 + dmg * 0.012, 0.6, 1.4))
	b.drip_from = now





static func _mark(s: Soldier, b: BloodBody, at: Vector3) -> void :
	b.hits += 1
	if s.downed:
		b.parts |= PART_TORSO
		return
	var feet: = s.global_position.y
	var chest: = maxf(s.chest_position().y - feet, 0.3)
	var h: = at.y - feet
	if h > chest + 0.2:
		b.parts |= PART_HEAD
	elif h < chest - 0.45:
		b.parts |= PART_LEGS
	else:
		b.parts |= PART_TORSO


static func _spatter(g: Node, s: Soldier, b: BloodBody, at: Vector3, dir: Vector3, 
		dmg: float, now: float) -> void :
	var f: = field(g)
	if f == null or s.on_hull or s.below:
		return
	var feet: = s.global_position
	if not s.downed and not s.is_on_floor():
		return

	if now - b.spat_t < 0.8 and feet.distance_to(b.spat_at) < 0.35:
		return
	b.spat_t = now
	b.spat_at = feet
	var fl: = Vector2(dir.x, dir.z)
	fl = fl.normalized() if fl.length_squared() > 1e-06\
	else Vector2.from_angle(_rng.randf() * TAU)
	var hgt: = clampf(at.y - feet.y, 0.0, 1.9)
	var reach: = (0.3 + 0.8 * hgt / 1.6) * clampf(0.7 + dmg * 0.01, 0.7, 1.3)
	if not old_spatter:
		reach *= SPATTER_REACH
	var origin: = feet + Vector3(fl.x, 0.0, fl.y) * 0.1
	if s.downed:

		reach = 0.3 if old_spatter else 0.36
		origin = Vector3(at.x, feet.y, at.z)
	var amount: = clampf(0.5 + dmg * 0.012, 0.45, 1.0) if old_spatter\
	else clampf(0.62 + dmg * 0.012, 0.6, 1.0)
	_sent(g, f.add_spatter(origin, fl, reach, amount, now))




static func downed(s: Soldier) -> void :
	var b: = s.blood as BloodBody
	var ms: = Engine.get_physics_frames()
	if b != null and ms < b.next_ms:
		return
	var g: = s.game
	if not _recording(g) or _no_ground:
		return
	b = of(s)
	b.next_ms = ms + CHECK_TICKS


	var moving: = s.crawling or s.being_dragged or s.shot_fall != Soldier.ShotFall.NONE\
	or s.blast_state != Soldier.Blast.NONE or s.on_stretcher != null\
	or s.evac_job != null or s.on_hull or s.below or s.rig_posed
	if moving or s.being_healed:
		b.still_ms = -1
		_close_pool(g, b)
		return
	if b.still_ms < 0:
		b.still_ms = ms
		return
	if ms - b.still_ms < STILL_TICKS:
		return
	var c: = _torso(s)
	if b.pool >= 0 and b.pool_open and c.distance_to(b.pool_at) < 0.45 + b.pool_off:
		return
	_open_pool(g, s, b, c, clock() - 0.3, false)






static func corpse(s: Soldier) -> void :
	var g: = s.game
	if not _recording(g) or _no_ground or s.on_hull or s.below:
		return
	var b: = of(s)
	var f: = field(g)
	if f == null:
		return
	var c: = _torso(s)
	if b.pool >= 0 and b.pool_open and c.distance_to(b.pool_at) < 0.6 + b.pool_off:
		f.grow_to(b.pool, POOL_R.y * _rng.randf_range(0.85, 1.15) if old\
		else _pool_reach(b, true))
		_sent(g, b.pool)
		return
	var t0: = clock() - maxf(s._dead_t - 1.0, 0.0)
	_open_pool(g, s, b, c, t0, true)






static func moved(s: Soldier, crawl: bool) -> void :
	var g: = s.game
	if not _recording(g) or _no_ground or s.on_hull or s.below:
		return
	var b: = of(s)
	var from: = b.moved_from
	var to: = s.global_position
	b.moved_from = to
	if from == Vector3.INF:
		return
	var step: = Vector2(to.x - from.x, to.z - from.z).length()


	if step > 1.5:
		return
	b.moved_acc += step
	if b.moved_acc < SMEAR_STEP:
		return
	b.moved_acc = 0.0
	var f: = field(g)
	if f == null:
		return
	_close_pool(g, b)
	var now: = clock()
	var p: = _torso(s)
	var near: = b.trail >= 0 and b.trail_kind == BloodField.Kind.SMEAR\
	and p.distance_to(b.trail_b) < 0.9
	var gone: = Vector2(p.x - b.trail_b.x, p.z - b.trail_b.z).length() if near else 0.0
	b.smeared_m += gone if near else SMEAR_STEP



	var tick: = Engine.get_physics_frames()
	var lay: = float(tick - b.moved_tick) / float(maxi(Engine.physics_ticks_per_second, 1))
	var paused: = not old and near and b.moved_tick >= 0 and lay > SMEAR_PAUSE_S
	if paused:
		b.smeared_m = maxf(b.smeared_m - minf(lay, 4.0) * SMEAR_PAUSE_REFILL, 0.0)
	b.moved_tick = tick
	var amt: = _smear_amount(s, b)
	b.lie_follow(p)
	if near and not paused:
		var seg: = Vector2(p.x - b.trail_a.x, p.z - b.trail_a.z)
		var dir: = seg.normalized() if seg.length_squared() > 1e-06 else b.trail_dir
		if seg.length() < SMEAR_MAX and (b.trail_dir == Vector2.ZERO\
		or dir.dot(b.trail_dir) > SMEAR_TURN):
			f.extend(b.trail, p, amt)
			b.trail_b = p
			b.smear_s += gone
			b.trail_amt = amt
			if b.trail_dir == Vector2.ZERO:
				b.trail_dir = dir
			_sent(g, b.trail)
			return

	var a: = p
	if near:
		a = b.trail_b
	elif b.pool_at != Vector3.INF and p.distance_to(b.pool_at) < 1.2 + b.pool_off:
		a = b.pool_at
	var d: = Vector2(p.x - a.x, p.z - a.z)
	if d.length_squared() < 0.0001:
		a = p - Vector3(to.x - from.x, 0.0, to.z - from.z).normalized() * SMEAR_STEP
		d = Vector2(p.x - a.x, p.z - a.z)


	var amt_a: = clampf(amt + 0.08, 0.12, 1.0)
	if not old:
		amt_a = clampf(amt + 0.22, 0.12, 1.0) if paused\
		else (b.trail_amt if near else 1.0)
	if not near:
		b.smear_s = 0.0

	if b.smear_seed < 0.0 and not old:
		b.smear_seed = _rng.randf()
	var idx: = f.add_trail(BloodField.Kind.SMEAR, a, p, CRAWL_W if crawl else SMEAR_W, 
		amt_a, amt, now, fmod(b.smear_s, 64.0), b.smear_seed)
	b.smear_s += d.length()
	b.trail_amt = amt
	b.trail = idx
	b.trail_kind = BloodField.Kind.SMEAR
	b.trail_a = a
	b.trail_b = p
	b.trail_dir = d.normalized() if d.length_squared() > 1e-06 else Vector2.ZERO
	_sent(g, idx)





static func walked(s: Soldier, from: Vector3, to: Vector3) -> void :

	if TickCrew.phase:
		TickCrew.note(Blood.walked.bind(s, from, to))
		return
	var b: = s.blood as BloodBody
	if b == null:
		return
	var now: = clock()
	var g: = s.game

	if b.pool_open:
		_close_pool(g, b)
	if now > b.drip_until or not _recording(g) or _no_ground or s.on_hull or s.below:
		return
	var f: = field(g)
	if f == null:
		return
	var k: = clampf((b.drip_until - now) / DRIP_S, 0.15, 1.0)
	var amt: = 0.16 + 0.6 * k
	var p: = to
	if b.trail >= 0 and b.trail_kind == BloodField.Kind.DRIPS\
	and p.distance_to(b.trail_b) < 1.6 and p.distance_to(b.trail_a) < DRIP_MAX:
		f.extend(b.trail, p, amt)
		b.trail_b = p
		_sent(g, b.trail)
		return
	var idx: = f.add_trail(BloodField.Kind.DRIPS, from, p, 0.09, amt, amt, now)
	b.trail = idx
	b.trail_kind = BloodField.Kind.DRIPS
	b.trail_a = from
	b.trail_b = p
	_sent(g, idx)




static func _open_pool(g: Node, s: Soldier, b: BloodBody, c: Vector3, t0: float, 
		body: bool) -> void :
	var f: = field(g)
	if f == null:
		return
	var axis: = _axis(s)
	var idx: = -1
	var soak: = 0.0
	var c0: = c
	if old:
		var r0: = (POOL_R.y if body else POOL_R.x) * _rng.randf_range(0.85, 1.15)


		var across0: = Vector2( - axis.y, axis.x) * (_rng.randf_range(0.14, 0.3)
			* (1.0 if _rng.randf() < 0.5 else -1.0))
		c += Vector3(across0.x, 0.0, across0.y) + Vector3(axis.x, 0.0, axis.y) * _rng.randf_range(-0.12, 0.12)
		idx = f.add_pool(c, axis, POOL_ASPECT, r0, t0)
		soak = r0 * POOL_ASPECT
	else:
		var r: = _pool_reach(b, body)


		var lo: = INF
		var hi: = - INF
		for k: Array in [[PART_HEAD, POOL_HEAD], [PART_TORSO, 0.0], [PART_LEGS, POOL_LEGS]]:
			if b.parts & int(k[0]):
				lo = minf(lo, float(k[1]))
				hi = maxf(hi, float(k[1]))
		if lo == INF:
			lo = 0.0
			hi = 0.0
		var along: = (lo + hi) * 0.5 + _rng.randf_range(-0.08, 0.08)
		var spread: = (hi - lo) * 0.5 + (0.05 + 0.06 * float(mini(b.hits, 4))) * r


		var run: = _run_off(g, c + Vector3(axis.x, 0.0, axis.y) * along, r)
		var side: = Vector2( - axis.y, axis.x)
		var sgn: = (1.0 if side.dot(run) >= 0.0 else -1.0) if run.length() > 0.05\
		else (1.0 if _rng.randf() < 0.5 else -1.0)


		var out: = (POOL_SIDE.x + POOL_SIDE.y * r) * _rng.randf_range(0.8, 1.2)\
		* (0.55 if b.parts == PART_HEAD else 1.0)
		var off: = side * out * sgn

		var on_axis: = Vector3(axis.x, 0.0, axis.y) * along
		c += BLOOD_FLOORS.this_side(g, c, Vector3(off.x, 0.0, off.y) + on_axis, Vector3( - off.x, 0.0, - off.y) + on_axis)
		var asp: = _rng.randf_range(1.0, 1.3)
		idx = f.add_pool(c, axis, asp, r, t0, spread, run)
		soak = r * asp + spread + 0.1
	b.pool = idx
	b.pool_at = c
	b.pool_off = c.distance_to(c0)
	b.pool_open = true
	b.smeared_m = 0.0
	b.trail = -1
	if enabled and bodies():
		b.lie_in(c, soak, t0, 1.0)
	_sent(g, idx)





static func _pool_reach(b: BloodBody, body: bool) -> float:
	if b.bleed < 0.0:
		b.bleed = _rng.randf()
	var u: = b.bleed
	var r: = lerpf(POOL_LEAST, POOL_MOST, u) + POOL_RARE * pow(u, 4.0)
	r *= 1.0 + 0.06 * float(clampi(b.hits - 1, 0, 3))
	if b.parts & PART_HEAD:
		r *= 1.1
	return minf(r * POOL_BODY, POOL_CAP) if body else minf(r, POOL_CAP / POOL_BODY)





static func _run_off(g: Node, c: Vector3, r: float) -> Vector2:
	var down: = Vector2.ZERO
	if g is Node3D and (g as Node3D).is_inside_tree():
		var space: = (g as Node3D).get_world_3d().direct_space_state
		var q: = PhysicsRayQueryParameters3D.create(c + Vector3.UP * 0.6, c + Vector3.DOWN * 0.6, 
			Soldier.LAYER_WORLD)
		var hit: = space.intersect_ray(q)
		if not hit.is_empty():
			var n: Vector3 = hit.normal
			down = Vector2(n.x, n.z)
	var sl: = down.length()
	if sl > 0.025:
		return down / sl * (0.12 + 1.3 * r) * clampf((sl - 0.025) / 0.1, 0.3, 1.0)
	if _rng.randf() < 0.5:
		return Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.1, 0.35) * (0.4 + r)
	return Vector2.ZERO




static func _smear_amount(s: Soldier, b: BloodBody) -> float:
	if old:
		return clampf(1.0 - b.smeared_m / SMEAR_EMPTY_M, 0.12, 1.0) * (0.65 if s.dead else 1.0)
	var keep: = SMEAR_KEEP.y if s.dead else SMEAR_KEEP.x
	return keep + (1.0 - keep) * exp( - b.smeared_m / SMEAR_FADE_M)


static func _close_pool(g: Node, b: BloodBody) -> void :
	if b.pool < 0 or not b.pool_open:
		return
	b.pool_open = false
	var t: = clock()
	var f: = field(g)
	if f != null:
		f.stop(b.pool, t)
		_sent(g, b.pool)
	b.lie_stop(t)




static func _torso(s: Soldier) -> Vector3:
	var chest: = s.wound_point()
	var root: = s.global_position
	var c: = chest.lerp(root, 0.22)
	c.y = root.y
	return c




static func _axis(s: Soldier) -> Vector2:
	var d: = s.wound_point() - s.global_position
	var v: = Vector2(d.x, d.z)
	if v.length_squared() < 0.04:
		var z: = s.global_transform.basis.z
		v = Vector2(z.x, z.z)
	return v.normalized() if v.length_squared() > 1e-06 else Vector2(1.0, 0.0)


static func _net(g: Node) -> NetBlood:
	if not Net.tells() or not (g is Game) or (g as Game).net_game == null:
		return null
	return (g as Game).net_game.blood


static func _sent(g: Node, idx: int) -> void :
	if idx < 0:
		return
	BLOOD_FLOORS.sync(g, idx)
	var nb: = _net(g)
	if nb != null:
		nb.ev_prim(idx)
