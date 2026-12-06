class_name FlakShells
extends Node3D









































const G: = 9.81

const POOL: = 384
const PUFFS: = 256







const TRACE_LIT: = 0.022
const TRACE_SEC: = 0.0095
const TRACE_W: = 0.24
const TRACE_FADE: = 0.25


static var drawn: = not UserArgs.args.has("--noflakfx")

const WORLD_UNDER: = 60.0

const SHELL_REACH: = 400.0


const SD_FRAG: = 4.0
const SD_FRAG_K: = 0.22


const NEAR_AIR: = 14.0

const HIT_FLASH: = 7.5
const SD_FLASH_EVERY: = 3



const PRIORITY: = 50

const FLAK_INTERCEPT: = preload("res://scripts/weapons/flak_intercept.gd")

const CANNON_HIT_FX: = preload("res://scripts/fx/cannon_hit_fx.gd")



static var tick_usec: = 0


static var tally: = {"fired": 0, "hit": 0, "sd": 0, "world": 0, "frag": 0, "kills": 0, "prey": 0, "quiet": 0}

static var _of: = {}

var game: Node = null
var _rng: = RandomNumberGenerator.new()

var _pos: = PackedVector3Array()
var _prev: = PackedVector3Array()
var _vel: = PackedVector3Array()
var _age: = PackedFloat32Array()
var _sd: = PackedFloat32Array()
var _drag: = PackedFloat32Array()
var _harm: = PackedFloat32Array()
var _team: = PackedInt32Array()
var _cos: = PackedByteArray()

var _gnd: = PackedByteArray()



var _aa: = PackedByteArray()
var _live: = PackedByteArray()
var _owner: Array = []
var _free: = PackedInt32Array()
var _n: = 0
var _tick: = 0

var _mm: MultiMesh = null
var _mmi: MultiMeshInstance3D = null
var _pm: MultiMesh = null
var _pmi: MultiMeshInstance3D = null
var _puff_next: = 0
var _clock: = 0.0
var _sd_n: = 0
var _say_t: = 0.0
var _ray: = PhysicsRayQueryParameters3D.new()
var _xf: = Transform3D()


var _box: = AABB()
var _box_on: = false
var _box_next: = AABB()
var _box_next_on: = false



static func of(g: Node) -> FlakShells:
	if g == null:
		return null
	var key: = g.get_instance_id()
	var s = _of.get(key)
	if s != null and is_instance_valid(s):
		return s
	s = FlakShells.new()
	s.name = "FlakShells"
	s.game = g
	g.add_child(s)
	_of[key] = s
	return s





static func flight_time(d: float, v0: float, k: float) -> float:
	if k <= 0.0001:
		return d / maxf(v0, 1.0)
	var x: = 1.0 - d * k / maxf(v0, 1.0)
	if x <= 0.05:
		return INF
	return - log(x) / k




static func drop_in(t: float, k: float) -> float:
	if k <= 0.0001:
		return 0.5 * G * t * t
	return G / k * (t - (1.0 - exp( - k * t)) / k)


func _ready() -> void :
	_rng.randomize()
	_pos.resize(POOL)
	_prev.resize(POOL)
	_vel.resize(POOL)
	_age.resize(POOL)
	_sd.resize(POOL)
	_drag.resize(POOL)
	_harm.resize(POOL)
	_team.resize(POOL)
	_cos.resize(POOL)
	_gnd.resize(POOL)
	_aa.resize(POOL)
	_live.resize(POOL)
	_owner.resize(POOL)
	_free.resize(POOL)
	for i in POOL:
		_free[i] = POOL - 1 - i
	_ray.collision_mask = Soldier.LAYER_WORLD
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true
	process_physics_priority = PRIORITY
	_build_draws()


func _build_draws() -> void :
	if not drawn:
		return
	var q: = QuadMesh.new()
	q.size = Vector2.ONE
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_custom_data = true
	_mm.mesh = q
	_mm.instance_count = POOL
	_mm.visible_instance_count = 0
	_mmi = MultiMeshInstance3D.new()
	_mmi.name = "Tracers"
	_mmi.multimesh = _mm
	var tm: = ShaderMaterial.new()
	tm.shader = preload("res://shaders/flak_tracer.gdshader")
	_mmi.material_override = tm
	_mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED




	_mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_mmi)
	var pq: = QuadMesh.new()
	pq.size = Vector2.ONE
	_pm = MultiMesh.new()
	_pm.transform_format = MultiMesh.TRANSFORM_3D
	_pm.use_custom_data = true
	_pm.use_colors = true
	_pm.mesh = pq
	_pm.instance_count = PUFFS
	_pmi = MultiMeshInstance3D.new()
	_pmi.name = "Puffs"
	_pmi.multimesh = _pm
	var pmat: = ShaderMaterial.new()
	pmat.shader = preload("res://shaders/flak_puff.gdshader")
	_pmi.material_override = pmat
	_pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED


	_pmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(_pmi)

	for i in PUFFS:
		_pm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(0.0, -1000.0, 0.0)))
		_pm.set_instance_custom_data(i, Color(-100.0, 1.0, 0.0, 0.0))
		_pm.set_instance_color(i, Color(0.0, 0.0, 0.0, 0.0))

	var big: = AABB(Vector3(-4000.0, -100.0, -4000.0), Vector3(8000.0, 2200.0, 8000.0))
	_mm.custom_aabb = big
	_pm.custom_aabb = big






func fire(from: Vector3, vel: Vector3, team: int, owner: Node, harm: float, sd: float, 
		drag: float, cosmetic: = false, ground: = false, aa: = false) -> bool:
	if _free.is_empty():
		return false
	var i: = _free[_free.size() - 1]
	_free.resize(_free.size() - 1)
	_pos[i] = from
	_prev[i] = from
	_vel[i] = vel
	_age[i] = 0.0
	_sd[i] = sd
	_drag[i] = drag
	_harm[i] = harm
	_team[i] = team
	_cos[i] = 1 if cosmetic else 0
	_gnd[i] = 1 if ground and not cosmetic else 0
	_aa[i] = 1 if aa else 0
	_live[i] = 1
	_owner[i] = owner
	_n += 1
	if not cosmetic:
		tally["fired"] += 1
		_box_add(from)
	return true



func _box_add(p: Vector3) -> void :
	if _box_on:
		_box = _box.expand(p)
	else:
		_box = AABB(p, Vector3.ZERO)
		_box_on = true


func live_count() -> int:
	return _n


func _end(i: int) -> void :
	_live[i] = 0
	_owner[i] = null
	_free.append(i)
	_n -= 1


func _physics_process(delta: float) -> void :
	if Game.prof_statics:
		var t0: = Time.get_ticks_usec()
		_fly(delta)
		tick_usec += Time.get_ticks_usec() - t0
		return
	_fly(delta)


func _fly(delta: float) -> void :
	if FlakGuns.debug:
		_say_t -= delta
		if _say_t <= 0.0:
			_say_t = 2.0
			print("[flak] shells: %s" % summary())
	if _n <= 0:
		_box_on = false
		return
	_tick += 1
	var targets_by_team: = {}


	var prey_by_team: = {}
	var box: = _box.grow(SHELL_REACH * delta + 1.0)
	if Game.prof_statics and _box_on:
		FLAK_INTERCEPT.test_ticks += 1
	_box_next_on = false
	var space: PhysicsDirectSpaceState3D = null
	for i in POOL:
		if _live[i] == 0:
			continue
		var p: = _pos[i]
		var v: = _vel[i]
		var k: = _drag[i]
		_prev[i] = p
		v -= v * (k * delta)
		v.y -= G * delta
		var q: = p + v * delta
		_vel[i] = v
		_age[i] += delta
		var team: = _team[i]

		var tl = targets_by_team.get(team)
		if tl == null:
			tl = AirTarget.all(game, team) if game != null else []
			targets_by_team[team] = tl
		var struck: = _strike(i, p, q, tl)
		if struck:
			continue


		if _cos[i] == 0 and _box_on:
			var t0: = Time.get_ticks_usec() if Game.prof_statics else 0
			var nr = prey_by_team.get(team)
			if nr == null:
				nr = FLAK_INTERCEPT.near(game, team, box, delta)
				prey_by_team[team] = nr
			var j: int = FLAK_INTERCEPT.strike(nr, p, q, delta) if nr.n > 0 and nr.box.has_point(q) else -1
			if t0 > 0:
				FLAK_INTERCEPT.test_usec += Time.get_ticks_usec() - t0
			if j >= 0:
				var at: Vector3 = nr.hit_at
				tally["prey"] += 1
				_burst(at, v, 0.8, true)
				FLAK_INTERCEPT.kill(game, nr, j, at, v, _owner[i])
				_end(i)
				continue

		if q.y < WORLD_UNDER and _age[i] > 0.05 and (_tick + i) % 2 == 0:
			if space == null:
				space = get_world_3d().direct_space_state
			var back: = q - v * delta * 2.0
			_ray.from = back
			_ray.to = q
			var o = _owner[i]

			_ray.exclude = [(o as CollisionObject3D).get_rid()] if is_instance_valid(o)\
			and o is CollisionObject3D else []
			var hit: = space.intersect_ray(_ray)
			if not hit.is_empty() and not (hit.get("collider") is Vehicle\
			and (hit.get("collider") as Vehicle).heli != null):
				if _cos[i] == 0:
					tally["world"] += 1





				if _aa[i] == 1 and CannonShell.air_miss_quiet and not (hit.get("collider") is Vehicle):
					tally["quiet"] += 1
					_end(i)
					continue
				_burst(hit.position, v, 0.55, false)
				if _gnd[i] == 1:
					_ground_harm(hit.position, hit.get("normal", Vector3.UP), i)
				_end(i)
				continue
		_pos[i] = q
		if _age[i] >= _sd[i] or q.y < -20.0:
			_self_destruct(i, q, v, tl)
		elif _cos[i] == 0:
			if _box_next_on:
				_box_next = _box_next.expand(q)
			else:
				_box_next = AABB(q, Vector3.ZERO)
				_box_next_on = true
	_box = _box_next
	_box_on = _box_next_on




func _strike(i: int, a: Vector3, b: Vector3, targets: Array) -> bool:
	if targets.is_empty():
		return false
	var seg: = b - a
	var seg_l2: = maxf(seg.length_squared(), 1e-06)
	for t in targets:
		if not AirTarget.alive(t):
			continue
		var c: Vector3 = t.air_centre()

		var u: = clampf((c - a).dot(seg) / seg_l2, 0.0, 1.0)
		if (a + seg * u).distance_squared_to(c) > NEAR_AIR * NEAR_AIR:
			continue
		var at: = Vector3.INF
		if t is Vehicle:
			var veh: = t as Vehicle
			var inv: = veh.global_transform.affine_inverse()
			var o: Vector3 = inv * a
			var d: Vector3 = (inv * b) - o
			var best: = INF
			for box: Array in veh.air_boxes():
				var tt: = Vehicle._ray_box(o, d, box[0], box[1])
				if tt >= 0.0 and tt <= 1.0 and tt < best:
					best = tt
			if best != INF:
				at = a + seg * best
		else:
			var bh: = AirTarget.bomber_on_round(game, a, b, _team[i])
			if not bh.is_empty() and bh[0] == t:
				at = bh[1]
		if at == Vector3.INF:
			continue
		var cosmetic: = _cos[i] != 0
		if not cosmetic:
			tally["hit"] += 1
			_harm_it(t, _harm[i], a, _owner[i])
		_burst(at, _vel[i], 1.0, true)


		if game != null and drawn and CANNON_HIT_FX.on:
			var ground: float = game._deck_under(at) if game.has_method("_deck_under") else 0.0
			CANNON_HIT_FX.of(game).hit(at, _vel[i].normalized(), - _vel[i].normalized(), 1.15, ground, true)
		elif game != null and game.get("_ricochets") != null and drawn:
			var deck: = minf(0.0, at.y - 2.2)
			game._ricochets.airframe(at, _vel[i].normalized(), - _vel[i].normalized(), 1.25, deck)
		_end(i)
		return true
	return false




func _ground_harm(at: Vector3, n: Vector3, i: int) -> void :
	if game == null or not game.has_method("apply_blast"):
		return
	var o = _owner[i]
	var src: Node = o if is_instance_valid(o) and o is Node else null
	var c: = at + (n.normalized() if n.length_squared() > 0.01 else Vector3.UP) * CannonShell.STANDOFF
	game.apply_blast(c, _team[i], src, Grenade.LETHAL * CannonShell.LETHAL_F, Grenade.BLAST * CannonShell.BLAST_F, 
		Grenade.MAX_DAMAGE * CannonShell.DAMAGE_F, CannonShell.ARMOUR)
	tally["ground"] = int(tally.get("ground", 0)) + 1





func _harm_it(t, share: float, from: Vector3, by) -> void :
	if t is Vehicle:
		var veh: = t as Vehicle
		if veh.net_puppet or veh.dead:
			return
		if by != null and is_instance_valid(by):
			veh.hit_by = by
			veh.hit_by_ms = SimClock.ms()
		var was_dead: = veh.dead
		veh.take_fire(share * veh.max_hp(), from)
		if veh.dead and not was_dead:
			tally["kills"] += 1
	elif t != null and t.has_method("take_fire"):
		if by != null and is_instance_valid(by) and "hit_by" in t:
			t.hit_by = by
		var alive_before: bool = AirTarget.alive(t)

		var life: float = float(t.call("max_hp")) if t.has_method("max_hp") else Bomber.HP
		t.take_fire(share * life, from)
		if alive_before and not AirTarget.alive(t):
			tally["kills"] += 1




func _self_destruct(i: int, at: Vector3, v: Vector3, targets: Array) -> void :
	var cosmetic: = _cos[i] != 0
	if not cosmetic:
		tally["sd"] += 1
		for t in targets:
			if not AirTarget.alive(t):
				continue
			if t.airframe_distance(at) <= SD_FRAG:
				tally["frag"] += 1
				_harm_it(t, _harm[i] * SD_FRAG_K, at, _owner[i])
				break
	_burst(at, v, 0.75, false, true)
	_end(i)




func burst_on(at: Vector3, vel: Vector3) -> void :
	_burst(at, vel, 0.8, true)




func _burst(at: Vector3, v: Vector3, power: float, on_air: bool, sd: = false) -> void :
	if game == null:
		return
	_puff(at, v, power, on_air)
	if sd:
		_sd_n += 1
	if game.has_method("flash_light") and (on_air or (sd and _sd_n % SD_FLASH_EVERY == 0)):
		game.flash_light(at, Color(1.0, 0.72, 0.42), HIT_FLASH * (1.0 if on_air else 0.45))
	var bs = null
	if game.get("audio") != null and game.audio.gunfire != null:
		bs = game.audio.gunfire.blast
	if bs != null and bs.live():

		bs.blast(at, BlastSound.Cls.CANNON, 0.0 if on_air else -5.0, 0.62)




func _puff(at: Vector3, v: Vector3, power: float, on_air: bool) -> void :
	if _pm == null:
		return
	if game != null and game.has_method("_combat_fx_visible") and not game._combat_fx_visible(at):
		return
	var j: = _puff_next
	_puff_next = (_puff_next + 1) % PUFFS
	var drift: = v.normalized() * (2.4 if on_air else 1.2)
	_pm.set_instance_transform(j, Transform3D(Basis(drift, Vector3.UP, Vector3.BACK), at))
	var life: = 4.2 if on_air else 3.4
	var size: = (1.05 if on_air else 0.8) * power
	_pm.set_instance_custom_data(j, Color(_clock, life, _rng.randf(), size))
	_pm.set_instance_color(j, Color(1.0 if on_air else 0.0, power, 0.0, 0.0))


func _process(delta: float) -> void :
	if Game.prof_statics:
		var t0: = Time.get_ticks_usec()
		_draw(delta)
		tick_usec += Time.get_ticks_usec() - t0
		return
	_draw(delta)


func _draw(delta: float) -> void :
	_clock += delta
	if _pmi != null:
		(_pmi.material_override as ShaderMaterial).set_shader_parameter("now", _clock)
	if _mm == null:
		return
	if _n <= 0:
		_mm.visible_instance_count = 0
		return
	var f: = Engine.get_physics_interpolation_fraction()
	var k: = 0
	for i in POOL:
		if _live[i] == 0 or _age[i] < TRACE_LIT:
			continue
		var head: = _prev[i].lerp(_pos[i], f)
		var v: = _vel[i]
		var streak: = v * TRACE_SEC

		_xf.origin = head
		_xf.basis = Basis(streak, Vector3.UP, Vector3.BACK)
		_mm.set_instance_transform(k, _xf)
		var lifek: = clampf(_age[i] / maxf(_sd[i], 0.01), 0.0, 1.0)
		_mm.set_instance_custom_data(k, Color(1.0 - TRACE_FADE * lifek, 1.0, float(i % 17) / 17.0, TRACE_W))
		k += 1
	_mm.visible_instance_count = k



func summary() -> String:
	return "live %d fired %d hit %d frag %d sd %d world %d kills %d" % [_n, tally["fired"], 
		tally["hit"], tally["frag"], tally["sd"], tally["world"], tally["kills"]]
