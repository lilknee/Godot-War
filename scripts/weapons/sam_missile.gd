class_name SamMissile
extends Node3D

















































































enum Type{MANPADS, KUB}



enum Seeker{IR, COMMAND, RADAR}
enum Phase{EJECT, BOOST, SUSTAIN, COAST}

enum End{NONE, HIT, NEAR, FLARE, LOST, GROUND, SELF}




































const SPEC: = {
	Type.MANPADS: {
		"name": "9M336", "seeker": Seeker.IR, 
		"eject_t": 0.24, "eject_v": 22.0, "launch_v": 0.0, 
		"boost_t": 0.85, "boost_a": 90.0, "sustain_t": 2.4, "sustain_a": 14.5, 
		"v_max": 96.0, "drag": 0.00158, "g_lim": 16.0, "nav": 4.0, 
		"fuse": 4.0, "lethal": 2.4, "frag": 9.0, "damage": 0.72, "crit": 0.22, 
		"sigma": 1.7, "seduce": 0.33, "fov": deg_to_rad(38.0), "reach": 190.0, 
		"life": 8.0, 
		"trail_w0": 0.26, "trail_grow": 0.46, "trail_fade": 7.5, "trail_life": 16.0, 
		"flame_len": 2.3, "flame_w": 0.4, "light": 3.4, 
		"corkscrew": 0.2, "spin_hz": 3.1, 
		"body": Vector2(1.57, 0.036), "power": 0.8, 
	}, 




	Type.KUB: {
		"name": "3M9", "seeker": Seeker.RADAR, 
		"eject_t": 0.0, "eject_v": 0.0, "launch_v": 8.0, 
		"boost_t": 1.5, "boost_a": 80.0, "sustain_t": 3.0, "sustain_a": 12.5, 
		"v_max": 128.0, "drag": 0.00068, "g_lim": 15.0, "nav": 3.8, 
		"fuse": 6.0, "lethal": 4.0, "frag": 15.0, "damage": 1.06, "crit": 0.0, 
		"sigma": 1.55, "seduce": 0.0, "fov": deg_to_rad(30.0), "reach": 260.0, 
		"life": 9.5, 
		"rail_len": 2.8, "trail_step": 0.5, 
		"boost_kind": SmokeRibbon.Kind.BOOSTER, 
		"boost_w0": 0.95, "boost_grow": 0.95, "boost_fade": 10.0, "boost_life": 26.0, 
		"trail_w0": 0.3, "trail_grow": 0.42, "trail_fade": 5.5, "trail_life": 14.0, 
		"sustain_smoke": 0.34, "sustain_flame": 0.42, 
		"flame_len": 6.4, "flame_w": 1.25, "light": 9.0, "flash": 26.0, "light_range": 18.0, 
		"corkscrew": 0.0, "spin_hz": 0.0, 
		"body": Vector2(5.55, 0.17), "power": 1.55, 
	}, 
}


const ENDGAME_T: = 1.05


const BREAK_K: = 2.6
const RANGE_K: = 0.9


const MISS_EASE: = 0.5

const CONTACT: = 1.2


const SD_AFTER: = 1.1

const FLARE_FUSE: = 3.2


const LINK_GRACE: = 0.5
const LINK_EVERY: = 0.12




const FRESH_K: = 1.5

const CRIT_K: = 1.55


const SKIN: = 1.1

const EJECT_SAG: = 4.0



static var live: Array[SamMissile] = []


signal ended(how: int, at: Vector3)


static var tally: = {"fired": 0, "hit": 0, "near": 0, "flare": 0, "lost": 0, 
	"ground": 0, "self": 0, "kills": 0}

static var _bodies: = {}

static var _baked: = {}

static var _body_len: = {}
static var _body_mat: StandardMaterial3D = null
static var _flame_mat: ShaderMaterial = null
static var _quad: QuadMesh = null

var type: = Type.MANPADS
var team: = 0

var shooter: Node = null



var target = null

var guide: Node3D = null
var flying: = true

var fresh: = 0.0


var miss_sigma: = -1.0
var end: = End.NONE

var net_cosmetic: = false

var _game: Node = null
var _s: Dictionary = {}
var _pos: = Vector3.ZERO
var _vel: = Vector3.ZERO
var _t: = 0.0
var _phase: = Phase.EJECT
var _range0: = 0.0
var _decoy: HeliFlares = null
var _decoy_i: = -1
var _offered: = {}
var _miss: = Vector3.ZERO
var _miss_set: = false
var _miss_k: = 0.0
var _last_c: = Vector3.INF
var _passed_t: = -1.0
var _closest: = INF
var _lost: = false
var _lost_t: = 0.0
var _link_t: = 0.0
var _trail: SmokeRibbon = null
var _flame: MeshInstance3D = null
var _light: OmniLight3D = null
var _body: MeshInstance3D = null
var _rng: = RandomNumberGenerator.new()
var _roll: = 0.0
var _ray: = PhysicsRayQueryParameters3D.new()
var _exclude: Array[RID] = []

var _net_t: = 0.0
var _net_err: = Vector3.ZERO



var _from0: = Vector3.ZERO
var _rail_len: = 0.0
var _last_nozzle: = Vector3.INF


var _last_lay: = Vector3.INF


static func prewarm_resources() -> void :
	_shared()
	for t in SPEC:
		body_mesh(t)


static func _shared() -> void :
	if _flame_mat != null:
		return
	_flame_mat = ShaderMaterial.new()
	_flame_mat.shader = preload("res://shaders/missile_flame.gdshader")
	_quad = QuadMesh.new()
	_quad.size = Vector2.ONE
	_body_mat = StandardMaterial3D.new()
	_body_mat.vertex_color_use_as_albedo = true
	_body_mat.roughness = 0.62
	_body_mat.metallic = 0.15
	_body_mat.cull_mode = BaseMaterial3D.CULL_DISABLED






static func body_mesh(t: int) -> Mesh:
	if _bodies.has(t):
		return _bodies[t]
	var s: Dictionary = SPEC[t]
	var dims: Vector2 = s["body"]


	var baked: Mesh = null
	if t == Type.MANPADS:
		baked = _mesh_from(ManpadsGunner.MODEL, "Missile")
	elif t == Type.KUB:
		baked = _mesh_from(SamHull.SPEC["kub"]["scene"], "Turret/Launcher/Missile0/Mesh")
	if baked != null:
		_baked[t] = true
		_body_len[t] = baked.get_aabb().size.z
		_bodies[t] = baked
		return baked
	_body_len[t] = dims.x
	var paint: = Color(0.36, 0.4, 0.27)
	var nose: = Color(0.16, 0.16, 0.15)
	if t == Type.KUB:
		paint = Color(0.27, 0.3, 0.2)
		nose = Color(0.72, 0.73, 0.72)
	var m: = _turned_missile(dims.x, dims.y, paint, nose, t == Type.MANPADS)
	_bodies[t] = m
	return m



static func _mesh_from(path: String, node: String) -> Mesh:
	if not ResourceLoader.exists(path):
		return null
	var ps: = load(path) as PackedScene
	if ps == null:
		return null
	var root: = ps.instantiate()
	var mi: = root.get_node_or_null(node) as MeshInstance3D
	if mi == null:
		mi = root.find_child(node, true, false) as MeshInstance3D
	var m: Mesh = mi.mesh if mi != null else null
	root.free()
	return m



static func body_length(t: int) -> float:
	body_mesh(t)
	return float(_body_len.get(t, (SPEC[t]["body"] as Vector2).x))




static func _turned_missile(length: float, r: float, paint: Color, nose_col: Color, 
		canards: bool) -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg: = 8
	var z_tail: = length * 0.5
	var z_nose_base: = - length * 0.5 + r * 4.0
	var z_tip: = - length * 0.5
	for i in seg:
		var a0: = TAU * float(i) / float(seg)
		var a1: = TAU * float(i + 1) / float(seg)
		var p0: = Vector3(cos(a0) * r, sin(a0) * r, 0.0)
		var p1: = Vector3(cos(a1) * r, sin(a1) * r, 0.0)
		var n0: = Vector3(cos(a0), sin(a0), 0.0)
		var n1: = Vector3(cos(a1), sin(a1), 0.0)

		st.set_color(paint)
		st.set_normal(n0);st.add_vertex(p0 + Vector3(0, 0, z_tail))
		st.set_normal(n1);st.add_vertex(p1 + Vector3(0, 0, z_tail))
		st.set_normal(n1);st.add_vertex(p1 + Vector3(0, 0, z_nose_base))
		st.set_normal(n0);st.add_vertex(p0 + Vector3(0, 0, z_tail))
		st.set_normal(n1);st.add_vertex(p1 + Vector3(0, 0, z_nose_base))
		st.set_normal(n0);st.add_vertex(p0 + Vector3(0, 0, z_nose_base))

		st.set_color(nose_col)
		st.set_normal(n0);st.add_vertex(p0 + Vector3(0, 0, z_nose_base))
		st.set_normal(n1);st.add_vertex(p1 + Vector3(0, 0, z_nose_base))
		st.set_normal(Vector3(0, 0, -1));st.add_vertex(Vector3(0, 0, z_tip))

		st.set_color(nose_col * 0.6)
		st.set_normal(Vector3(0, 0, 1))
		st.add_vertex(Vector3(0, 0, z_tail))
		st.add_vertex(p1 + Vector3(0, 0, z_tail))
		st.add_vertex(p0 + Vector3(0, 0, z_tail))


	var sets: = [[z_tail - r * 5.0, z_tail, r * 3.4]]
	if canards:
		sets.append([z_nose_base + r * 0.5, z_nose_base + r * 2.5, r * 1.8])
	st.set_color(paint * 0.85)
	for fs in sets:
		for k in 4:
			var a: = TAU * float(k) / 4.0 + PI * 0.25
			var out: = Vector3(cos(a), sin(a), 0.0)
			var n: = Vector3( - sin(a), cos(a), 0.0)
			var za: float = fs[0]
			var zb: float = fs[1]
			var span: float = fs[2]
			var q: = [out * r + Vector3(0, 0, za), out * r + Vector3(0, 0, zb), 
				out * span + Vector3(0, 0, zb), out * span + Vector3(0, 0, za + (zb - za) * 0.5)]
			st.set_normal(n)
			st.add_vertex(q[0]);st.add_vertex(q[1]);st.add_vertex(q[2])
			st.add_vertex(q[0]);st.add_vertex(q[2]);st.add_vertex(q[3])
	return st.commit()






func launch(g: Node, by: Node, in_team: int, t: int, from: Vector3, dir: Vector3, 
		at = null, tracker: Node3D = null) -> void :
	_game = g
	shooter = by
	team = in_team
	type = t
	target = at
	guide = tracker
	_s = SPEC[t]
	_pos = from
	_from0 = from
	_rail_len = float(_s.get("rail_len", 0.0))
	var d: = dir.normalized() if dir.length_squared() > 1e-06 else Vector3.UP
	var v0: float = _s["eject_v"] if float(_s["eject_t"]) > 0.0 else _s["launch_v"]
	_vel = d * maxf(v0, 8.0)
	_phase = Phase.EJECT if float(_s["eject_t"]) > 0.0 else Phase.BOOST
	if at != null and is_instance_valid(at):
		_range0 = from.distance_to(at.air_centre())
	if not net_cosmetic:
		_rng.randomize()
	if by is CollisionObject3D:
		_exclude.append((by as CollisionObject3D).get_rid())


	if by != null and is_instance_valid(by) and by.get("carrier") is CollisionObject3D:
		_exclude.append((by.get("carrier") as CollisionObject3D).get_rid())
	_build()
	global_position = _pos
	_face(d)
	reset_physics_interpolation()
	live.append(self)
	if not net_cosmetic:
		tally["fired"] += 1


		AirTarget.warn(at, self)


func _exit_tree() -> void :
	live.erase(self)


func spec() -> Dictionary:
	return _s


func velocity() -> Vector3:
	return _vel


func phase() -> int:
	return _phase


func flight_time() -> float:
	return _t



func time_to(p: Vector3, target_vel: = Vector3.ZERO) -> float:
	var r: = p - _pos
	var d: = r.length()
	var vc: = - (target_vel - _vel).dot(r / maxf(d, 0.01))
	return d / maxf(vc, 20.0)


func _build() -> void :
	_shared()
	_body = MeshInstance3D.new()
	_body.mesh = body_mesh(type)
	if not _baked.get(type, false):
		_body.material_override = _body_mat
	_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(_body)
	var blen: = body_length(type)
	_flame = MeshInstance3D.new()
	_flame.mesh = _quad
	_flame.material_override = _flame_mat
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


	_flame.rotation = Vector3(PI * 0.5, 0.0, 0.0)
	_flame.position = Vector3(0.0, 0.0, blen * 0.5)
	_flame.set_instance_shader_parameter("seed", randf())
	_flame.set_instance_shader_parameter("power", 0.0)
	_flame.visible = false
	add_child(_flame)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.66, 0.32)
	_light.light_energy = 0.0
	_light.omni_range = float(_s.get("light_range", 9.0))
	_light.shadow_enabled = false
	_light.position = Vector3(0.0, 0.0, blen * 0.5 + 0.6)
	add_child(_light)
	var parent: Node = _game if _game != null else get_parent()


	if _s.has("boost_kind"):
		_trail = SmokeRibbon.make(parent, int(_s["boost_kind"]), 
			_s["boost_w0"], _s["boost_grow"], _s["boost_fade"], _s["boost_life"])
	else:
		_trail = SmokeRibbon.make(parent, SmokeRibbon.Kind.MISSILE, 
			_s["trail_w0"], _s["trail_grow"], _s["trail_fade"], _s["trail_life"])


func _face(d: Vector3) -> void :
	if d.length_squared() < 1e-06:
		return
	var up: = Vector3.UP if absf(d.normalized().y) < 0.98 else Vector3.RIGHT
	look_at(global_position + d, up)
	if _roll != 0.0:
		rotate_object_local(Vector3.FORWARD, _roll)


func _physics_process(delta: float) -> void :

	if net_cosmetic:
		delta = NetCopyClock.step(delta)
	if Game.prof_statics:
		var _t0: = Time.get_ticks_usec()
		_tick(delta)
		var _dt: = Time.get_ticks_usec() - _t0
		Game.proj_usec += _dt
		Game.proj_frame_usec += _dt
		return
	_tick(delta)


func _process(_delta: float) -> void :


	if _trail != null and is_instance_valid(_trail) and _trail.open and flying:
		var xf: = get_global_transform_interpolated()
		var nozzle: = xf.origin + xf.basis.z * (body_length(type) * 0.5)





		if _s.has("trail_step"):
			return
		_trail.head(nozzle)


func _tick(delta: float) -> void :
	if not flying:
		return
	if net_cosmetic:
		_tick_cosmetic(delta)
		return
	_t += delta
	var was: = _phase
	_phase = _phase_at(_t)
	if _phase != was:
		_on_phase(was)
	var sp: = _vel.length()
	var dir: = _vel / maxf(sp, 0.01)
	var thrust: = 0.0
	if _phase == Phase.BOOST:
		thrust = _s["boost_a"]
	elif _phase == Phase.SUSTAIN:
		thrust = _s["sustain_a"]
	var along: = thrust - float(_s["drag"]) * sp * sp
	var lat: = Vector3.ZERO
	if _phase == Phase.EJECT:

		lat = Vector3.DOWN * EJECT_SAG
	elif _pos.distance_squared_to(_from0) < _rail_len * _rail_len:

		pass
	else:
		var aim: = _aim_point(delta)
		if aim != Vector3.INF:
			lat = _steer(aim, _aim_vel(), sp, dir)
	sp = clampf(sp + along * delta, 8.0, float(_s["v_max"]) * 1.03)
	_vel = (dir * sp + lat * delta).normalized() * sp
	var from: = _pos
	var to: = from + _vel * delta
	if _hits_world(from, to):
		return
	if _fuse(from, to):
		return
	_pos = to
	if _t > float(_s["life"]) or (_passed_t >= 0.0 and _t - _passed_t > SD_AFTER)\
	or (_lost and _lost_t > LINK_GRACE + 1.2):
		_detonate(_pos, End.SELF if not _lost else End.LOST)
		return
	_draw_tick(from)


func _phase_at(t: float) -> int:
	var e: float = _s["eject_t"]
	if t < e:
		return Phase.EJECT
	t -= e
	if t < float(_s["boost_t"]):
		return Phase.BOOST
	t -= float(_s["boost_t"])
	if t < float(_s["sustain_t"]):
		return Phase.SUSTAIN
	return Phase.COAST



func _on_phase(was: int) -> void :
	if was == Phase.EJECT and _game != null:

		if _game.has_method("flash_light"):
			_game.flash_light(_pos, Color(1.0, 0.72, 0.36), 8.0)
		if _game.has_method("spawn_gun_smoke"):
			_game.spawn_gun_smoke(_pos, - _vel.normalized(), 6, 0.9, 6.0)
	if _phase == Phase.SUSTAIN and was == Phase.BOOST and _s.has("boost_kind"):


		if _trail != null and is_instance_valid(_trail):
			_trail.close()
		var parent: Node = _game if _game != null else get_parent()
		_trail = SmokeRibbon.make(parent, SmokeRibbon.Kind.MISSILE, 
			_s["trail_w0"], _s["trail_grow"], _s["trail_fade"], _s["trail_life"])
		if _last_nozzle != Vector3.INF:
			_trail.add(_last_nozzle, float(_s.get("sustain_smoke", 0.72)))
			_last_lay = _last_nozzle
	if _phase == Phase.COAST:
		if _trail != null and is_instance_valid(_trail):
			_trail.close()




func _aim_point(delta: float) -> Vector3:
	if _decoy != null:
		if is_instance_valid(_decoy) and _decoy.heat_of(_decoy_i) > 0.0:
			return _decoy.position_of(_decoy_i)
		_decoy = null
		_decoy_i = -1
		_lost = true
		return Vector3.INF
	if _lost:
		_lost_t += delta
		return Vector3.INF
	if target == null or not is_instance_valid(target) or target.dead:
		_lost = true
		return Vector3.INF
	var c: = aim_on(target, int(_s["seeker"]))
	if int(_s["seeker"]) == Seeker.IR:
		_offer_flares()
		if _decoy != null:
			return _decoy.position_of(_decoy_i)
	else:
		_check_link(delta, c)
		if _lost:
			return Vector3.INF
	if not _miss_set and time_to(c, AirTarget.velocity(target)) < ENDGAME_T:
		_set_miss(c)
	if _miss_set:
		_miss_k = move_toward(_miss_k, 1.0, delta / MISS_EASE)
		return c + _miss * _miss_k
	return c


func _aim_vel() -> Vector3:
	if _decoy != null and is_instance_valid(_decoy):
		return _decoy.velocity_of(_decoy_i)
	if target != null and is_instance_valid(target):
		return AirTarget.velocity(target)
	return Vector3.ZERO





static func aim_on(v, seeker: int) -> Vector3:
	if v is Bomber:
		return (v as Bomber).ir_point() if seeker == Seeker.IR else (v as Bomber).air_centre()
	if seeker == Seeker.IR:
		return (v as Node3D).global_transform * Vector3(0.0, 3.1, -0.4)
	return v.air_centre()




func _steer(aim: Vector3, aim_v: Vector3, sp: float, dir: Vector3) -> Vector3:
	var r: = aim - _pos
	var d2: = r.length_squared()
	if d2 < 0.25:
		return Vector3.ZERO
	var dist: = sqrt(d2)
	var rhat: = r / dist
	var vr: = aim_v - _vel
	var omega: = r.cross(vr) / maxf(d2, 1.0)
	var vc: = maxf( - vr.dot(rhat), sp * 0.5)
	var a: = omega.cross(rhat) * (float(_s["nav"]) * vc)


	var off: = dir.cross(rhat)
	if off.length_squared() > 0.04:
		a += (rhat - dir * dir.dot(rhat)) * sp * 2.2
	a -= dir * a.dot(dir)
	var q: = clampf(sp / float(_s["v_max"]), 0.25, 1.0)
	return a.limit_length(float(_s["g_lim"]) * 9.81 * q * q)




func _offer_flares() -> void :
	var look: = _vel.normalized()
	for f: HeliFlares in HeliFlares.live:
		if not is_instance_valid(f) or f.team == team:
			continue
		var id: = f.get_instance_id()
		if _offered.has(id):
			continue
		var i: = f.hottest(_pos, look, float(_s["fov"]), 240.0)
		if i < 0:
			continue
		_offered[id] = true
		var p: float = _s["seduce"]


		var c: = aim_on(target, Seeker.IR) if target != null and is_instance_valid(target)\
		else _pos
		p *= clampf((_pos.distance_to(c) - 8.0) / 22.0, 0.25, 1.0)
		if _rng.randf() < p:
			_decoy = f
			_decoy_i = i
			return



func _check_link(delta: float, c: Vector3) -> void :
	_link_t -= delta
	if _link_t > 0.0:
		return
	_link_t = LINK_EVERY
	if guide == null or not is_instance_valid(guide) or not guide.is_inside_tree():
		_lost = true
		return
	var space: = get_world_3d().direct_space_state
	_ray.from = guide.global_position
	_ray.to = c
	_ray.collision_mask = Soldier.LAYER_WORLD
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true
	_ray.exclude = _exclude
	var hit: = space.intersect_ray(_ray)
	var seen: bool = hit.is_empty() or hit.get("collider") == target
	if seen:
		_lost_t = 0.0
	else:
		_lost_t += LINK_EVERY
		if _lost_t > LINK_GRACE:
			_lost = true
			_lost_t = 0.0



func _set_miss(c: Vector3) -> void :
	_miss_set = true
	var sig: float = _s["sigma"]


	var ev: = AirTarget.against(target) if int(_s["seeker"]) != Seeker.IR else AirTarget.evading(target)
	sig *= 1.0 + BREAK_K * ev
	sig *= 1.0 + RANGE_K * clampf(_range0 / float(_s["reach"]), 0.0, 1.0)

	sig *= 1.0 + FRESH_K * fresh
	miss_sigma = sig
	var los: = (c - _pos).normalized()
	var way: = - AirTarget.velocity(target)
	way -= los * way.dot(los)
	if way.length_squared() < 0.25:
		way = los.cross(Vector3.UP)
		if way.length_squared() < 0.0001:
			way = Vector3.RIGHT
		if _rng.randf() < 0.5:
			way = - way
	_miss = way.normalized() * absf(_rng.randfn(0.0, sig))



func _hits_world(from: Vector3, to: Vector3) -> bool:
	if _t < 0.18:
		return false
	var space: = get_world_3d().direct_space_state
	_ray.from = from
	_ray.to = to
	_ray.collision_mask = Soldier.LAYER_WORLD
	_ray.collide_with_areas = false
	_ray.collide_with_bodies = true
	_ray.exclude = _exclude
	var hit: = space.intersect_ray(_ray)
	if hit.is_empty():
		return false
	var col = hit.get("collider")
	if col is Vehicle and (col as Vehicle).heli != null:

		return false
	_detonate(hit.position, End.GROUND, hit.normal)
	return true




func _fuse(from: Vector3, to: Vector3) -> bool:
	if _phase == Phase.EJECT:
		return false
	if _decoy != null and is_instance_valid(_decoy):
		var fp: = _decoy.position_of(_decoy_i)
		if fp != Vector3.INF and _closest_on(from, to, fp, fp)[0] < FLARE_FUSE:
			_detonate(to, End.FLARE)
			return true
		return false
	if target == null or not is_instance_valid(target) or target.dead or _lost:
		return false
	var c1: = aim_on(target, int(_s["seeker"]))
	var c0: = _last_c if _last_c != Vector3.INF else c1
	_last_c = c1
	var got: = _closest_on(from, to, c0, c1)
	var dmin: float = got[0] - SKIN
	var tt: float = got[1]
	_closest = minf(_closest, dmin)
	if dmin <= CONTACT or (dmin <= float(_s["fuse"]) and tt < 1.0):
		_detonate(from.lerp(to, tt), End.HIT)
		return true
	if tt <= 0.0 and _passed_t < 0.0 and _miss_set:
		_passed_t = _t
		tally["near"] += 1
		end = End.NEAR
	return false



static func _closest_on(a0: Vector3, a1: Vector3, b0: Vector3, b1: Vector3) -> Array:
	var r0: = b0 - a0
	var dr: = (b1 - a1) - r0
	var tt: = 0.0
	var l2: = dr.length_squared()
	if l2 > 1e-09:
		tt = clampf( - r0.dot(dr) / l2, 0.0, 1.0)
	return [(r0 + dr * tt).length(), tt]


func _draw_tick(_from: Vector3) -> void :
	var sp: = _vel.length()
	var dir: = _vel / maxf(sp, 0.01)


	var draw: = _pos
	var amp: float = _s["corkscrew"]
	if amp > 0.0 and _phase != Phase.EJECT:
		var basis: = Basis.looking_at(dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.RIGHT)
		var ph: = TAU * float(_s["spin_hz"]) * _t
		var grow: = clampf((_t - float(_s["eject_t"])) / 0.6, 0.0, 1.0)
		draw += (basis.x * cos(ph) + basis.y * sin(ph)) * amp * grow
	global_position = draw
	_roll += delta_roll()
	_face(dir)
	var nozzle: = draw + dir * ( - body_length(type) * 0.5)
	var burning: = _phase == Phase.BOOST or _phase == Phase.SUSTAIN
	if burning and _trail != null and is_instance_valid(_trail) and _trail.open:
		var dens: = 1.0 if _phase == Phase.BOOST else float(_s.get("sustain_smoke", 0.72))
		var step: = float(_s.get("trail_step", 0.0))
		if step <= 0.0:
			_trail.add(nozzle, dens)
		elif _last_lay == Vector3.INF or nozzle.distance_to(_last_lay) >= step:

			_trail.add(nozzle, dens)
			_last_lay = nozzle
		_last_nozzle = nozzle
	var power: = 0.0
	if _phase == Phase.BOOST:
		power = 1.0
	elif _phase == Phase.SUSTAIN:
		power = float(_s.get("sustain_flame", 0.55))
	_flame.visible = power > 0.0
	if power > 0.0:
		var ramp: = clampf((_t - float(_s["eject_t"])) / 0.08, 0.0, 1.0)
		_flame.set_instance_shader_parameter("power", power * ramp)
		_flame.scale = Vector3(float(_s["flame_w"]) * (0.7 + 0.3 * power), 
			float(_s["flame_len"]) * sqrt(power) * ramp, 1.0)
	var energy: = float(_s["light"]) * power * (0.85 + 0.15 * sin(_t * 71.0))


	var flash: = float(_s.get("flash", 0.0))
	if flash > 0.0 and _t < 0.32:
		energy = maxf(energy, flash * (1.0 - _t / 0.32))
	_light.light_energy = energy



func delta_roll() -> float:
	return TAU * float(_s["spin_hz"]) * get_physics_process_delta_time()


func _detonate(at: Vector3, how: int, normal: = Vector3.UP) -> void :
	if not flying:
		return
	flying = false

	end = End.NEAR if how == End.SELF and _passed_t >= 0.0 else how
	var key: String = String(End.keys()[how]).to_lower()
	if not net_cosmetic and tally.has(key):


		if not (how == End.SELF and _passed_t >= 0.0):
			tally[key] += 1
	global_position = at
	if how == End.GROUND:
		if _game != null and _game.has_method("on_explosion") and not net_cosmetic:
			_game.on_explosion(at, team, normal, 0.7, ExplosionFX.Kind.ROCKET)
			var src: Node = shooter if is_instance_valid(shooter) else null
			_game.apply_blast(at, team, src, Grenade.LETHAL * 0.6, Grenade.BLAST * 0.8, 
				Grenade.MAX_DAMAGE * 0.7, 20.0, null, Soldier.FLING_ROCKET)
	else:
		var power: float = _s.get("power", 1.0)
		if how == End.SELF or how == End.LOST:
			power *= 0.7
		AirburstFX.burst(_game, at, power, _vel)
		if _game != null and "audio" in _game and _game.audio != null:
			_game.audio.play("sam_burst", at)
		if not net_cosmetic:
			_harm(at)
	if not net_cosmetic:
		NetVehicles.sam_ended(_game, self, at, how)

	ended.emit(end, at)
	_finish()




func _harm(at: Vector3) -> void :
	if _game == null or not ("vehicles" in _game):
		return



	var by: Node = shooter if is_instance_valid(shooter) else null
	for v: Vehicle in _game.vehicles:
		if v.dead or v.heli == null or v.team == team or not v.heli.airborne():
			continue
		var d: = v.airframe_distance(at)
		var frag: float = _s["frag"]
		if d >= frag:
			continue
		var lethal: float = _s["lethal"]
		var k: = 1.0 if d <= lethal else 1.0 - (d - lethal) / (frag - lethal)
		var through: = float(_s["damage"]) * v.max_hp() * k * k
		if d <= lethal and _rng.randf() < float(_s["crit"]):
			through *= CRIT_K
		var was_dead: = v.dead
		v.take_warhead(through, at, by)
		if v.dead and not was_dead:
			tally["kills"] += 1

	tally["kills"] += AirTarget.harm_bombers(_game, at, team, _s, by, _rng)


func _finish() -> void :
	if _trail != null and is_instance_valid(_trail):
		_trail.close()
	_flame.visible = false
	_light.light_energy = 0.0
	queue_free()






func net_state(p: Vector3, v: Vector3, flown: float) -> void :
	if _net_t <= 0.0:
		_pos = p
	else:


		_net_err = p - _pos
	_net_t = flown
	_t = flown
	_vel = v


func _tick_cosmetic(delta: float) -> void :


	var k: = minf(1.0, delta * 10.0)
	_pos += _vel * delta + _net_err * k
	_net_err *= 1.0 - k
	var was: = _phase
	_phase = _phase_at(_t)
	_t += delta
	if _phase != was:
		_on_phase(was)
	_draw_tick(_pos)



func net_end(at: Vector3, how: int) -> void :
	_detonate(at, how)
