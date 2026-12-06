class_name AmmoCookoff
extends Node3D













































static var enabled: = not UserArgs.args.has("--noammocook")

static var fill_pin: = _arg_f("--cookfill=", -1.0)

enum From{BASE, TRUCK}

const G: = 9.81




const BASE_LEAST: = 0.5



const BASE_SCALE: = 0.5


const BASE_HARM: = Vector2(0.55, 1.15)
const BASE_REACH: = Vector2(0.8, 1.1)


const MORE_WAVES: = [[0.35, 1.55, 3.3, 2.0], [0.7, 2.85, 4.5, 2.5]]


const WAVE_KICK: = 2.0
const WAVE_GLARE: = Vector2(0.55, 0.9)
const WAVE_GLARE_T: = 0.5
const LONG_RUMBLE: = 0.16
const LONG_RUMBLE_T: = 6.0

const BASE_POPS: = Vector2i(3, 14)
const BASE_ROCKETS: = Vector2i(3, 18)
const BASE_SKIPS: = Vector2i(10, 48)

const BASE_R: = 7.5
const BASE_POP_T: = Vector2(0.55, 8.5)

const BASE_ROCKET_R: = Vector2(70.0, 330.0)




const TRUCK_BURSTS: = [
	[0.18, ExplosionFX.Kind.AIR_BOMB, 1.35, 0.8, 0.0], 
	[0.62, ExplosionFX.Kind.VEHICLE, 2.0, 1.6, 0.0], 
	[1.05, ExplosionFX.Kind.AIR_BOMB, 2.2, 0.6, 0.5], 
	[1.3, ExplosionFX.Kind.HEAVY_ARTILLERY, 1.7, 2.4, 0.0], 
	[2.3, ExplosionFX.Kind.VEHICLE, 2.4, 1.2, 0.85], 
]

const TRUCK_HARM: = Vector2(0.5, 0.85)
const TRUCK_REACH: = Vector2(0.6, 0.8)

const TRUCK_KICK: = 1.2
const TRUCK_POPS: = Vector2i(1, 4)
const TRUCK_ROCKETS: = Vector2i(0, 6)
const TRUCK_SKIPS: = Vector2i(6, 22)
const TRUCK_R: = 2.5
const TRUCK_POP_T: = Vector2(1.6, 4.5)
const TRUCK_ROCKET_R: = Vector2(50.0, 220.0)




const POP_KINDS: = [
	[ExplosionFX.Kind.HEAVY_ARTILLERY, 0.9, 1.5, 3.0], 
	[ExplosionFX.Kind.SHELL, 1.0, 1.7, 3.0], 
	[ExplosionFX.Kind.VEHICLE, 0.9, 1.4, 2.0], 
	[ExplosionFX.Kind.ROCKET, 1.0, 1.4, 2.0], 
	[ExplosionFX.Kind.AIR_BOMB, 0.75, 1.15, 1.0], 
]

const POP_DB: = Vector2(-9.0, -4.0)
const POP_LETHAL: = Grenade.LETHAL * 1.3
const POP_BLAST: = Grenade.BLAST * 1.5
const POP_DAMAGE: = Grenade.MAX_DAMAGE * 1.2




const RIPPLE: = Vector2i(2, 6)
const RIPPLE_GAP: = Vector2(0.06, 0.14)
const ROCKET_T: = Vector2(0.35, 8.0)
const TRUCK_ROCKET_T: = Vector2(0.3, 4.0)

const RIPPLE_SPREAD: = 0.45
const ROCKET_ELEV: = Vector2(0.42, 1.05)

const EDGE_KEEP: = 14.0
const ROCKET_LEAST: = 40.0




const SKIP_FIRST: = 0.45

const SKIP_SPEED: = Vector2(42.0, 105.0)
const SKIP_ELEV: = Vector2(0.0, 0.16)
const SKIP_DRAG: = Vector2(0.3, 0.75)

const ARC_SHARE: = 0.22
const ARC_SPEED: = Vector2(34.0, 62.0)
const ARC_ELEV: = Vector2(0.62, 1.2)

const WILD_SHARE: = 0.2
const WILD_SPEED: = Vector2(30.0, 60.0)
const WILD_THRUST: = Vector2(18.0, 34.0)
const WILD_BURN: = Vector2(0.7, 1.6)
const WILD_WOBBLE: = Vector2(5.0, 11.0)
const WILD_SWAY: = 9.0


const SKIP_KEEP: = Vector2(0.5, 0.78)
const SKIP_BOUNCE: = Vector2(0.16, 0.4)
const SKIP_TURN: = 0.55
const SKIPS_EACH: = Vector2i(1, 3)
const SKIP_SLOWEST: = 12.0
const SKIP_LIFE: = Vector2(2.0, 4.0)

const LOW: = 9.0

const SPARKS: = Vector2i(7, 13)
const SPARK_SPEED: = Vector2(5.0, 24.0)
const SPARK_LIFE: = Vector2(0.16, 0.5)
const SPARK_DRAG: = 3.2
const SPARK_CONE: = 0.95
const SKIP_FLASH_EVERY: = 3
const SKIP_FLASH: = 3.4

const POOL: = 64
const SPARK_POOL: = 320
const ROUND_SEC: = 0.035
const SPARK_SEC: = 0.02

const TRAIL: = Vector4(0.15, 0.3, 3.4, 6.0)

enum Kind{FLAT, ARC, WILD}



static var begun: Array = []
static var rockets_fired: = 0
static var rounds_thrown: = 0
static var skips_made: = 0

static var tick_usec: = 0

var game: Node = null
var at: = Vector3.ZERO
var team: = 0
var from: int = From.BASE
var fill: = 0.0
var authority: = true
var seed: = 0

var _t: = 0.0
var _deck: = 0.0
var _half: = 1000000.0
var _drawn: = true
var _core: TosCookoff = null
var _marked: = false
var _end_t: = 0.0

var _waves: Array = []
var _pops: Array = []
var _rockets: Array = []
var _bursts: Array = []
var _skips: Array = []
var _next: = {"wave": 0, "pop": 0, "rocket": 0, "burst": 0, "skip": 0}
var _harmed: = false
var _glare_t: = -1.0

var _pos: = PackedVector3Array()
var _prev: = PackedVector3Array()
var _vel: = PackedVector3Array()
var _age: = PackedFloat32Array()
var _life: = PackedFloat32Array()
var _drag: = PackedFloat32Array()
var _burn: = PackedFloat32Array()
var _wob: = PackedFloat32Array()
var _phase: = PackedFloat32Array()
var _push: = PackedFloat32Array()
var _kind: = PackedByteArray()
var _left: = PackedByteArray()
var _live: = PackedByteArray()
var _id: = PackedInt32Array()
var _trail: Array = []
var _n: = 0

var _spos: = PackedVector3Array()
var _sprev: = PackedVector3Array()
var _svel: = PackedVector3Array()
var _sage: = PackedFloat32Array()
var _slife: = PackedFloat32Array()
var _snext: = 0
var _sn: = 0
var _flashes: = 0

var _mm: MultiMesh = null
var _smm: MultiMesh = null
var _ray: = PhysicsRayQueryParameters3D.new()
var _xf: = Transform3D()


static func _arg_f(key: String, fallback: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(key):
			return float(a.substr(key.length()))
	return fallback


static func _count(r: Vector2i, f: float) -> int:
	return roundi(lerpf(float(r.x), float(r.y), clampf(f, 0.0, 1.0)))



static func _make() -> Node3D:
	return (load("res://scripts/fx/ammo_cookoff.gd") as GDScript).new()



static func _h(a: int, b: int, c: int) -> float:
	return float(hash(Vector3i(a & 2147483647, b & 2147483647, c & 2147483647)) & 16777215) / 16777216.0






static func base_lost(f: Fob) -> void :
	if not enabled or f == null or not f.built or f.game == null:
		return
	var crates: = snappedf(f.ammo, 0.1)
	var full: = clampf(crates / maxf(Fob.ammo_max(), 0.1), 0.0, 1.0)
	if fill_pin >= 0.0:
		full = clampf(fill_pin, 0.0, 1.0)
		crates = full * Fob.ammo_max()
	if crates < BASE_LEAST:
		return
	var p: = f.global_position
	var s: = hash(Vector3i(roundi(p.x * 10.0), roundi(p.z * 10.0), 7177)) & 2147483647
	var c = _make()
	c.begin(f.game, p, f.team, From.BASE, full, not Net.puppet(), s)




static func truck_died(v: Vehicle, net: Dictionary) -> void :
	if not enabled or v == null or v.game == null or v.ammo == null:
		return
	var host: bool = net.is_empty() or not bool(net.get("puppet", false))
	var full: = 0.0
	var s: = 0
	if host:
		full = clampf(float(roundi(v.ammo.stock)) / maxf(float(roundi(AmmoTruck.stock_max())), 1.0), 0.0, 1.0)
		if fill_pin >= 0.0:
			full = clampf(fill_pin, 0.0, 1.0)
		full = roundf(full * 100.0) / 100.0
		s = randi() & 2147483647

		v.set_meta(&"ammo_cook", [roundi(full * 100.0), s])
	else:
		var ac: Array = net.get("ac", [])
		if ac.size() < 2:
			return
		full = float(ac[0]) / 100.0
		s = int(ac[1])
	var c = _make()
	c.begin(v.game, v.global_position, v.team, From.TRUCK, full, host, s)



static func net_of(v: Vehicle) -> Array:
	if v == null or not v.has_meta(&"ammo_cook"):
		return []
	return v.get_meta(&"ammo_cook")




func begin(g: Node, p: Vector3, in_team: int, kind: int, f: float, host: bool, s: int) -> void :
	game = g
	at = p
	team = in_team
	from = kind
	fill = f
	authority = host
	seed = s
	name = "AmmoCookoff"
	_deck = p.y
	var arena = g.get("arena")
	if arena != null:
		_half = float(arena.half) - 2.0
	_drawn = BlackFog.fx_ok(p)
	g.add_child(self)
	top_level = true
	global_transform = Transform3D.IDENTITY


	CondensationDomeFX.mark_scud(p)
	_marked = true
	_deal()
	_build_draws()
	_ray.collision_mask = Soldier.LAYER_WORLD
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true
	begun.append([from, fill, _pops.size(), _rockets.size(), _skips.size(), _waves.size(), authority, seed, 
		_bursts.size()])
	if from == From.BASE:

		_core = TosCookoff.picture_at(g, p, team, host, BASE_SCALE)
	print("[ammocook] %s at (%.0f, %.0f) fill %.2f: %d pops, %d rockets, %d rounds, %d waves, %d bursts%s" % [
		"base" if from == From.BASE else "truck", p.x, p.z, fill, _pops.size(), _rockets.size(), _skips.size(), 
		_waves.size(), _bursts.size(), "" if authority else " (a joiner's picture)"])




func _deal() -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = seed
	var base: = from == From.BASE
	var r: = BASE_R if base else TRUCK_R

	if base:
		for w in MORE_WAVES:
			var a: = rng.randf() * TAU
			if fill >= float(w[0]):
				_waves.append([float(w[1]), float(w[2]) * BASE_SCALE, at + Vector3(cos(a), 0.0, sin(a)) * float(w[3])])
		_end_t = maxf(_end_t, LONG_RUMBLE_T)
	else:
		for b in TRUCK_BURSTS:
			var a: = rng.randf() * TAU
			if fill >= float(b[4]):
				_bursts.append([float(b[0]), int(b[1]), float(b[2]), at + Vector3(cos(a), 0.0, sin(a)) * float(b[3])])
		_bursts.sort_custom( func(x, y) -> bool: return float(x[0]) < float(y[0]))

	var pt: = BASE_POP_T if base else TRUCK_POP_T
	var weight: = 0.0
	for k in POP_KINDS:
		weight += float(k[3])
	for i in _count(BASE_POPS if base else TRUCK_POPS, fill):
		var t: = lerpf(pt.x, pt.y, pow(rng.randf(), 1.6))
		var a: = rng.randf() * TAU
		var d: = sqrt(rng.randf()) * r
		var pick: = rng.randf() * weight
		var kd: Array = POP_KINDS[0]
		for k in POP_KINDS:
			pick -= float(k[3])
			if pick <= 0.0:
				kd = k
				break
		_pops.append([t, int(kd[0]), rng.randf_range(float(kd[1]), float(kd[2])) * (BASE_SCALE if base else 1.0), 
			at + Vector3(cos(a) * d, 0.0, sin(a) * d), rng.randf_range(POP_DB.x, POP_DB.y)])
	_pops.sort_custom( func(x, y) -> bool: return float(x[0]) < float(y[0]))

	var left: = _count(BASE_ROCKETS if base else TRUCK_ROCKETS, fill)
	var rt: = ROCKET_T if base else TRUCK_ROCKET_T
	var rr: = BASE_ROCKET_R if base else TRUCK_ROCKET_R
	var keep: = _half + 2.0 - EDGE_KEEP
	while left > 0:
		var k: = mini(left, rng.randi_range(RIPPLE.x, RIPPLE.y))
		left -= k
		var t0: = lerpf(rt.x, rt.y, pow(rng.randf(), 1.3))
		var bearing: = rng.randf() * TAU
		for j in k:
			var t: = t0 + float(j) * rng.randf_range(RIPPLE_GAP.x, RIPPLE_GAP.y)
			var b: = bearing + rng.randf_range( - RIPPLE_SPREAD, RIPPLE_SPREAD)
			var dist: = rng.randf_range(rr.x, rr.y)
			var elev: = rng.randf_range(ROCKET_ELEV.x, ROCKET_ELEV.y)
			var oa: = rng.randf() * TAU
			var od: = sqrt(rng.randf()) * minf(r, 4.0)
			var start: = at + Vector3(cos(oa) * od, 1.4, sin(oa) * od)
			var to: = at + Vector3(cos(b), 0.0, sin(b)) * dist

			to.x = clampf(to.x, - keep, keep)
			to.z = clampf(to.z, - keep, keep)
			if Vector2(to.x - at.x, to.z - at.z).length() < ROCKET_LEAST:
				continue
			_rockets.append([t, start, to, elev])
	_rockets.sort_custom( func(x, y) -> bool: return float(x[0]) < float(y[0]))

	var n: = _count(BASE_SKIPS if base else TRUCK_SKIPS, fill)
	var first: = roundi(n * SKIP_FIRST)
	for i in n:
		var t: = rng.randf_range(0.0, 0.25) + (TosCookoff.SECOND_AT if base else float(TRUCK_BURSTS[0][0]))
		var o: = at
		if i >= first:
			var src: Array = []
			if not _pops.is_empty() and (base or _bursts.is_empty() or rng.randf() < 0.5):
				src = _pops[rng.randi() % _pops.size()]
			elif not _bursts.is_empty():
				src = _bursts[rng.randi() % _bursts.size()]
			if not src.is_empty():
				t = float(src[0]) + rng.randf_range(0.0, 0.08)
				o = src[3]
		var u: = rng.randf()
		var kind: = Kind.WILD if u < WILD_SHARE else (Kind.ARC if u < WILD_SHARE + ARC_SHARE else Kind.FLAT)
		var a: = rng.randf() * TAU
		var speed: = 0.0
		var elev: = 0.0
		match kind:
			Kind.WILD:
				speed = rng.randf_range(WILD_SPEED.x, WILD_SPEED.y)
				elev = rng.randf_range(SKIP_ELEV.x, SKIP_ELEV.y * 2.5)
			Kind.ARC:
				speed = rng.randf_range(ARC_SPEED.x, ARC_SPEED.y)
				elev = rng.randf_range(ARC_ELEV.x, ARC_ELEV.y)
			_:
				speed = rng.randf_range(SKIP_SPEED.x, SKIP_SPEED.y)
				elev = rng.randf_range(SKIP_ELEV.x, SKIP_ELEV.y)
		var vel: = Vector3(cos(a) * cos(elev), sin(elev), sin(a) * cos(elev)) * speed
		var oa: = rng.randf() * TAU
		var od: = sqrt(rng.randf()) * minf(r, 3.0)
		var start: = o + Vector3(cos(oa) * od, rng.randf_range(0.8, 2.2), sin(oa) * od)
		start.y = _deck + (start.y - o.y)
		_skips.append([t, start, vel, kind, rng.randf_range(SKIP_LIFE.x, SKIP_LIFE.y), 
			rng.randf_range(SKIP_DRAG.x, SKIP_DRAG.y), rng.randi_range(SKIPS_EACH.x, SKIPS_EACH.y), 
			rng.randf_range(WILD_BURN.x, WILD_BURN.y), rng.randf_range(WILD_WOBBLE.x, WILD_WOBBLE.y), 
			rng.randf() * TAU, rng.randf_range(WILD_THRUST.x, WILD_THRUST.y), i])
	_skips.sort_custom( func(x, y) -> bool: return float(x[0]) < float(y[0]))
	for lst in [_waves, _pops, _rockets, _bursts, _skips]:
		for e in lst:
			_end_t = maxf(_end_t, float(e[0]) + 0.5)


func _build_draws() -> void :
	_pos.resize(POOL)
	_prev.resize(POOL)
	_vel.resize(POOL)
	_age.resize(POOL)
	_life.resize(POOL)
	_drag.resize(POOL)
	_burn.resize(POOL)
	_wob.resize(POOL)
	_phase.resize(POOL)
	_push.resize(POOL)
	_kind.resize(POOL)
	_left.resize(POOL)
	_live.resize(POOL)
	_id.resize(POOL)
	_trail.resize(POOL)
	_spos.resize(SPARK_POOL)
	_sprev.resize(SPARK_POOL)
	_svel.resize(SPARK_POOL)
	_sage.resize(SPARK_POOL)
	_slife.resize(SPARK_POOL)
	for i in SPARK_POOL:
		_sage[i] = -1.0
	if not _drawn or DisplayServer.get_name() == "headless":
		return
	var box: = AABB(at - Vector3(420.0, 60.0, 420.0), Vector3(840.0, 480.0, 840.0))
	_mm = _streaks("Rounds", POOL, box, 0.11, 0.1, 26.0, 48.0, Color(1.0, 0.86, 0.6), Color(1.0, 0.62, 0.28), 
		Color(1.0, 0.45, 0.12), Color(0.9, 0.2, 0.05))
	_smm = _streaks("Sparks", SPARK_POOL, box, 0.035, 0.04, 6.0, 20.0, Color(1.0, 0.9, 0.7), Color(1.0, 0.7, 0.35), 
		Color(1.0, 0.5, 0.15), Color(0.95, 0.25, 0.06))



func _streaks(nm: String, count: int, box: AABB, core: float, halo: float, min_len: float, quad: float, hot: Color, 
		day_hot: Color, body: Color, tail: Color) -> MultiMesh:
	var q: = QuadMesh.new()
	q.size = Vector2.ONE
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = count
	mm.visible_instance_count = 0
	mm.custom_aabb = box
	var mi: = MultiMeshInstance3D.new()
	mi.name = nm
	mi.multimesh = mm
	var m: = ShaderMaterial.new()
	m.shader = preload("res://shaders/flak_tracer.gdshader")
	m.set_shader_parameter(&"core_m", core)
	m.set_shader_parameter(&"halo_m", halo)
	m.set_shader_parameter(&"min_len_px", min_len)
	m.set_shader_parameter(&"quad_px", quad)
	m.set_shader_parameter(&"intensity", 2.6)
	m.set_shader_parameter(&"day_intensity", 1.5)
	m.set_shader_parameter(&"hot_col", hot)
	m.set_shader_parameter(&"day_hot_col", day_hot)
	m.set_shader_parameter(&"body_col", body)
	m.set_shader_parameter(&"tail_col", tail)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED

	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return mm




func _physics_process(delta: float) -> void :
	if game == null or not is_instance_valid(game):
		queue_free()
		return
	var t0: = Time.get_ticks_usec() if Game.prof_statics else 0
	var _pt: = _prof()
	_t += delta
	_beats()
	_fly(delta)
	_prof_end(&"ammo_cook", _pt)
	if t0 > 0:
		tick_usec += Time.get_ticks_usec() - t0
	if _t >= _end_t and _n == 0 and _sn == 0:
		_finish()


func _beats() -> void :
	var up: = Vector3.UP

	if from == From.BASE and not _harmed and _t >= TosCookoff.SECOND_AT:
		_harmed = true
		if authority:
			var k: = lerpf(BASE_HARM.x, BASE_HARM.y, fill)
			game.apply_blast(at + up * 1.2, team, null, DumpChain.LETHAL * k, DumpChain.BLAST
				* lerpf(BASE_REACH.x, BASE_REACH.y, fill), DumpChain.DAMAGE * k, DumpChain.ARMOUR * k, null, 
				Soldier.FLING_BOMB)
	while int(_next["wave"]) < _waves.size() and _t >= float(_waves[int(_next["wave"])][0]):
		var w: Array = _waves[int(_next["wave"])]
		_next["wave"] = int(_next["wave"]) + 1
		if authority:
			game.on_explosion(w[2] + up * 1.2, team, up, float(w[1]), ExplosionFX.Kind.AIR_BOMB, TosCookoff.SOUND_DB - 2.0)
		_kick(WAVE_KICK * BASE_SCALE)
		_glare_t = _t
	while int(_next["burst"]) < _bursts.size() and _t >= float(_bursts[int(_next["burst"])][0]):
		var i: = int(_next["burst"])
		var b: Array = _bursts[i]
		_next["burst"] = i + 1
		if authority:
			var p: Vector3 = b[3] + up * (1.0 if int(b[1]) != ExplosionFX.Kind.VEHICLE else 0.0)
			game.on_explosion(p, team, up, float(b[2]), int(b[1]), -2.0 if i > 0 else 0.0)
			if i == 0:
				var k: = lerpf(TRUCK_HARM.x, TRUCK_HARM.y, fill)
				game.apply_blast(p, team, null, AirBomb.LETHAL * k, AirBomb.BLAST * lerpf(TRUCK_REACH.x, 
					TRUCK_REACH.y, fill), AirBomb.DAMAGE * k, AirBomb.ARMOUR * k, null, Soldier.FLING_BOMB)
			else:
				game.apply_blast(p, team, null, POP_LETHAL, POP_BLAST, POP_DAMAGE, 0.0, null, Soldier.FLING_ARTILLERY)
		_kick(TRUCK_KICK * (1.4 if float(b[2]) >= 2.0 else 1.0))
	while int(_next["pop"]) < _pops.size() and _t >= float(_pops[int(_next["pop"])][0]):
		var pp: Array = _pops[int(_next["pop"])]
		_next["pop"] = int(_next["pop"]) + 1
		if authority:
			var k: = int(pp[1])
			var p: Vector3 = pp[3] + up * (0.0 if k == ExplosionFX.Kind.VEHICLE else 0.6)
			game.on_explosion(p, team, up, float(pp[2]), k, float(pp[4]))
			game.apply_blast(p, team, null, POP_LETHAL, POP_BLAST, POP_DAMAGE, 0.0, null, Soldier.FLING_ARTILLERY)
	while int(_next["rocket"]) < _rockets.size() and _t >= float(_rockets[int(_next["rocket"])][0]):
		var rk: Array = _rockets[int(_next["rocket"])]
		_next["rocket"] = int(_next["rocket"]) + 1
		if authority:
			_launch(rk)
	while int(_next["skip"]) < _skips.size() and _t >= float(_skips[int(_next["skip"])][0]):
		var sk: Array = _skips[int(_next["skip"])]
		_next["skip"] = int(_next["skip"]) + 1
		_throw(sk)
	_glare()




func _launch(rk: Array) -> void :
	var start: Vector3 = rk[1]
	var to: Vector3 = rk[2]
	to.y = _deck
	var vel: = GradRocket.solve(start, to, float(rk[3]))
	if vel == Vector3.ZERO or not vel.is_finite():
		return
	var r: = GradRocket.new()
	r.name = "CookRocket"
	game.add_child(r)
	r.launch(game, null, team, start, vel)
	rockets_fired += 1



func _glare() -> void :
	if from != From.BASE:
		return
	if _glare_t >= 0.0 and game.has_method("nuke_glare"):
		var tau: = _t - _glare_t
		var g: = exp( - tau / (WAVE_GLARE_T * 0.35))
		if g < 0.01:
			g = 0.0
			_glare_t = -1.0
		game.nuke_glare(WAVE_GLARE.x * g * BASE_SCALE, WAVE_GLARE.y * g * BASE_SCALE, clampf(tau / WAVE_GLARE_T, 0.0, 1.0), 
			self)
	if game.has_method("nuke_rumble"):
		var k: = clampf(1.0 - _t / LONG_RUMBLE_T, 0.0, 1.0)
		var on: = not _waves.is_empty() and _t >= TosCookoff.RUMBLE_T * 0.6
		game.nuke_rumble(LONG_RUMBLE * BASE_SCALE * k * k if on else 0.0, self)


func _kick(power: float) -> void :
	if game.has_method("kick_camera"):
		game.kick_camera(at, power)




func _throw(sk: Array) -> void :

	if not _drawn:
		return
	var i: = -1
	for k in POOL:
		if _live[k] == 0:
			i = k
			break
	if i < 0:
		return
	_live[i] = 1
	_n += 1
	rounds_thrown += 1
	_pos[i] = sk[1]
	_prev[i] = sk[1]
	_vel[i] = sk[2]
	_age[i] = 0.0
	_kind[i] = int(sk[3])
	_life[i] = float(sk[4])
	_drag[i] = float(sk[5])
	_left[i] = int(sk[6])
	_burn[i] = float(sk[7]) if int(sk[3]) == Kind.WILD else 0.0
	_wob[i] = float(sk[8])
	_phase[i] = float(sk[9])
	_push[i] = float(sk[10]) if int(sk[3]) == Kind.WILD else 0.0
	_id[i] = int(sk[11])

	if int(sk[3]) == Kind.WILD:
		_drag[i] = float(sk[5]) * 0.5
	_trail[i] = null
	if _drawn and int(sk[3]) != Kind.FLAT:
		var tr: = SmokeRibbon.make(game, SmokeRibbon.Kind.MISSILE, TRAIL.x, TRAIL.y, TRAIL.z, TRAIL.w)
		tr.add(sk[1], 1.0)
		_trail[i] = tr


func _fly(delta: float) -> void :
	if _n > 0:
		var space: = get_world_3d().direct_space_state
		for i in POOL:
			if _live[i] == 0:
				continue
			var p: = _pos[i]
			var v: = _vel[i]
			_prev[i] = p
			_age[i] += delta
			var age: = _age[i]
			var kind: = int(_kind[i])
			v -= v * (_drag[i] * delta)
			v.y -= G * delta
			if kind == Kind.WILD and age < _burn[i]:
				var sp: = v.length()
				if sp > 0.5:
					var dir: = v / sp
					var side: = dir.cross(Vector3.UP)
					if side.length_squared() < 0.0001:
						side = Vector3.RIGHT
					side = side.normalized()
					var lift: = side.cross(dir)
					var ph: = _phase[i] + age * _wob[i]
					v += dir * (_push[i] * delta) + (side * cos(ph) + lift * sin(ph)) * (WILD_SWAY * delta)
			var q: = p + v * delta
			var ended: = false
			if q.y < _deck + LOW:
				_ray.from = p
				_ray.to = q + (q - p).normalized() * 0.05 if (q - p).length_squared() > 1e-08 else q
				var hit: = space.intersect_ray(_ray)
				if not hit.is_empty():
					var hp: Vector3 = hit.position
					var nrm: Vector3 = hit.normal
					if nrm.length_squared() < 0.01:
						nrm = Vector3.UP
					nrm = nrm.normalized()
					var sp_in: = v.length()
					if int(_left[i]) > 0 and sp_in > SKIP_SLOWEST:
						_left[i] = int(_left[i]) - 1
						v = _skip_off(i, v, nrm)
						q = hp + nrm * 0.06
						_spark_burst(hp, v, nrm, i)
						skips_made += 1
					else:
						_spark_burst(hp, v.bounce(nrm), nrm, i)
						q = hp
						ended = true
			if absf(q.x) > _half or absf(q.z) > _half or q.y < _deck - 30.0:
				ended = true
			_pos[i] = q
			_vel[i] = v
			var tr = _trail[i]
			if tr != null and is_instance_valid(tr):
				var dens: = 1.0 if kind == Kind.WILD and age < _burn[i] else (0.32 if kind == Kind.WILD else 0.5)
				(tr as SmokeRibbon).add(q, dens)
				if kind == Kind.WILD and age >= _burn[i] + 0.6:
					(tr as SmokeRibbon).close()
					_trail[i] = null
			if ended or age >= _life[i]:
				_end_round(i)
	if _sn > 0:
		for j in SPARK_POOL:
			if _sage[j] < 0.0:
				continue
			_sage[j] += delta
			if _sage[j] >= _slife[j]:
				_sage[j] = -1.0
				_sn -= 1
				continue
			var sv: = _svel[j]
			sv -= sv * (SPARK_DRAG * delta)
			sv.y -= G * delta
			_sprev[j] = _spos[j]
			var sq: = _spos[j] + sv * delta
			if sq.y < _deck - 0.3:
				_sage[j] = -1.0
				_sn -= 1
				continue
			_spos[j] = sq
			_svel[j] = sv




func _skip_off(i: int, v: Vector3, nrm: Vector3) -> Vector3:
	var nth: = SKIPS_EACH.y - int(_left[i])
	var vn: = nrm * v.dot(nrm)
	var vt: = v - vn
	var keep: = lerpf(SKIP_KEEP.x, SKIP_KEEP.y, _h(seed, _id[i], nth * 3 + 1))
	var back: = lerpf(SKIP_BOUNCE.x, SKIP_BOUNCE.y, _h(seed, _id[i], nth * 3 + 2))
	var out: = vt * keep - vn * back
	out = out.rotated(nrm, (_h(seed, _id[i], nth * 3 + 3) * 2.0 - 1.0) * SKIP_TURN)
	var off: = out.dot(nrm)
	var least: = maxf(2.0, out.length() * 0.08)
	if off < least:
		out += nrm * (least - off)
	return out



func _spark_burst(p: Vector3, going: Vector3, nrm: Vector3, i: int) -> void :
	if not _drawn:
		return
	var axis: = going.normalized() if going.length_squared() > 0.01 else nrm
	var count: = SPARKS.x + int(_h(seed, _id[i], 97 + int(_left[i])) * float(SPARKS.y - SPARKS.x + 1))
	for k in count:
		var j: = _snext
		_snext = (_snext + 1) % SPARK_POOL
		if _sage[j] < 0.0:
			_sn += 1
		var d: = _cone(axis, SPARK_CONE, _h(seed * 31 + j, _id[i], k), _h(seed * 17 + k, _id[i], j))
		if d.dot(nrm) < 0.05:
			d = (d + nrm * (0.05 - d.dot(nrm) + 0.1)).normalized()
		var sp: = lerpf(SPARK_SPEED.x, SPARK_SPEED.y, _h(seed, j, k * 7 + 3))
		_spos[j] = p + nrm * 0.04
		_sprev[j] = _spos[j]
		_svel[j] = d * sp
		_sage[j] = 0.0
		_slife[j] = lerpf(SPARK_LIFE.x, SPARK_LIFE.y, _h(seed, j, k * 7 + 5))
	_flashes += 1
	if _flashes % SKIP_FLASH_EVERY == 1 and game.has_method("flash_light"):
		game.flash_light(p + nrm * 0.3, Color(1.0, 0.72, 0.42), SKIP_FLASH)
	if game.has_method("spawn_dust") and nrm.y > 0.6:
		var tint: = Color(0.84, 0.86, 0.88, 0.0) if Game.winter else Color(0.66, 0.58, 0.46, 0.0)
		game.spawn_dust(p, Vector3(going.x, 0.0, going.z).normalized(), 2, 0.55, 0.7, tint)




static func _cone(axis: Vector3, half: float, u1: float, u2: float) -> Vector3:
	var a: = axis.normalized()
	var up: = Vector3.UP if absf(a.y) < 0.94 else Vector3.RIGHT
	var x: = a.cross(up).normalized()
	var y: = a.cross(x).normalized()
	var cos_t: = lerpf(1.0, cos(half), u1)
	var sin_t: = sqrt(maxf(0.0, 1.0 - cos_t * cos_t))
	var ph: = u2 * TAU
	return (a * cos_t + (x * cos(ph) + y * sin(ph)) * sin_t).normalized()


func _end_round(i: int) -> void :
	_live[i] = 0
	_n -= 1
	var tr = _trail[i]
	if tr != null and is_instance_valid(tr):
		(tr as SmokeRibbon).close()
	_trail[i] = null




func _process(_delta: float) -> void :
	if _mm == null:
		return
	var t0: = Time.get_ticks_usec() if Game.prof_statics else 0
	var _pt: = _prof()
	_draw()
	_prof_end(&"ammo_cook_draw", _pt)
	if t0 > 0:
		tick_usec += Time.get_ticks_usec() - t0


func _draw() -> void :
	var f: = Engine.get_physics_interpolation_fraction()
	var k: = 0
	if _n > 0:
		for i in POOL:
			if _live[i] == 0:
				continue
			var head: = _prev[i].lerp(_pos[i], f)
			var v: = _vel[i]
			_xf.origin = head
			_xf.basis = Basis(v * ROUND_SEC, Vector3.UP, Vector3.BACK)
			_mm.set_instance_transform(k, _xf)
			var lifek: = clampf(_age[i] / maxf(_life[i], 0.01), 0.0, 1.0)
			var value: = 1.0 - smoothstep(0.7, 1.0, lifek)
			var burning: bool = int(_kind[i]) == Kind.WILD and _age[i] < _burn[i]
			var heat: = 1.0 if burning else lerpf(1.0, 0.62, lifek)
			_mm.set_instance_custom_data(k, Color(value, heat, float(i % 17) / 17.0, 0.3 if burning else 0.24))
			k += 1
	_mm.visible_instance_count = k
	var s: = 0
	if _sn > 0:
		for j in SPARK_POOL:
			if _sage[j] < 0.0:
				continue
			_xf.origin = _sprev[j].lerp(_spos[j], f)
			_xf.basis = Basis(_svel[j] * SPARK_SEC, Vector3.UP, Vector3.BACK)
			_smm.set_instance_transform(s, _xf)
			var lk: = clampf(_sage[j] / maxf(_slife[j], 0.01), 0.0, 1.0)
			_smm.set_instance_custom_data(s, Color(1.0 - lk * lk, lerpf(1.0, 0.55, lk), float(j % 13) / 13.0, 0.1))
			s += 1
	_smm.visible_instance_count = s




func _finish() -> void :
	set_physics_process(false)
	set_process(false)
	queue_free()


func _exit_tree() -> void :
	if _marked:
		CondensationDomeFX.unmark_scud(at)
		_marked = false
	for i in POOL:
		if i < _trail.size():
			var tr = _trail[i]
			if tr != null and is_instance_valid(tr):
				(tr as SmokeRibbon).close()
	if game != null and is_instance_valid(game):
		if game.has_method("nuke_glare"):
			game.nuke_glare(0.0, 0.0, 0.0, self)
		if game.has_method("nuke_rumble"):
			game.nuke_rumble(0.0, self)


func _prof() -> int:
	return game._prof_begin() if game is Game else 0


func _prof_end(scope: StringName, t0: int) -> void :
	if t0 > 0 and game is Game:
		game._prof_end(scope, t0)
