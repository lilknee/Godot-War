class_name RoyaleDrop
extends Node3D





























const ALT: = 130.0
const PLANE_SPEED: = 45.0

const LINE_OFF: = 30.0

const EDGE: = 140.0


const FALL_S: = 1.1
const OPEN_S: = 0.7
const SINK: = 4.4
const GLIDE: = 10.5
const FLARE_H: = 7.0
const FLARE_SINK: = 1.7

const EXIT_GAP: = 0.5

const LYING_S: = 90.0

const SHADOW_H: = 60.0
static var sun_shadow: bool = not UserArgs.args.has("--noroyaleshadow")
const COLLAPSE_S: = 1.4

const LAND_S: = 1.05


const REACH_K: = 0.85
const RETARGET_SLACK: = 3.0
const RETARGET_EVERY: = 1.5
static var retargets: = 0


enum Item{CRATE, HULL, TENT, SMOKE, MEN}


var _copies: = {}



var copies_made: = 0
var copies_woken: = 0
var wake_jump_max: = 0.0

var _down_at: = {}


class Air:
	extends RefCounted
	var body: Soldier = null
	var team: = 0
	var i: = 0
	var net_id: = 0
	var pos: = Vector3.ZERO
	var vel: = Vector3.ZERO
	var spot: = Vector3.ZERO
	var t: = 0.0
	var wait: = 0.0
	var open: = 0.0
	var yaw: = 0.0
	var sway: = 0.0
	var gust: = 0.0
	var on_ground: = false

	var retarget_t: = - INF


class Load:
	extends RefCounted
	var kind: = 0
	var team: = 0
	var id: = 0
	var at: = Vector3.ZERO
	var pos: = Vector3.ZERO
	var from: = Vector3.ZERO
	var dir: = Vector3.ZERO
	var t0: = 0.0
	var dropped: = false
	var chutes: = 1
	var node: Node3D = null
	var hull: = -1
	var yaw: = 0.0
	var gust: = 0.0
	var scale_k: = 1.0
	var land_y: = 0.0

	var col: = -2

	var n: = 0


class Lying:
	extends RefCounted
	var at: = Vector3.ZERO
	var yaw: = 0.0
	var t: = 0.0
	var k: = 1.0
	var gust: = 0.0
	var team: = -1




var royale = null
var game: Node = null
var men: Array[Air] = []
var loads: Array[Load] = []
var lying: Array[Lying] = []
var plane_from: = Vector3.ZERO
var plane_dir: = Vector3.FORWARD
var city_at: = Vector3.ZERO
var city_r: = 176.0
var _plane: Node3D = null
var _flights: Array = []
var _mm: MultiMeshInstance3D = null
var _mm_low: MultiMeshInstance3D = null
var _low_dirty: = true
var _bed: = -1
var _next_load: = 1
var landed: = 0


func setup(r) -> void :
	royale = r
	game = r.game
	name = "RoyaleDrop"
	_mm = _multi()
	_mm_low = _multi()

	if r.has_method(&"canopy_colours"):
		var m: = (_material().duplicate() as ShaderMaterial)
		var cols: = PackedVector4Array()
		for c: Color in r.canopy_colours():
			var d: = _dyed(c)
			cols.append(Vector4(d.r, d.g, d.b, 1.0))
		while cols.size() < 20:
			cols.append(Vector4(0.3, 0.33, 0.24, 1.0))
		m.set_shader_parameter(&"squad_col", cols)
		_mm.material_override = m
		_mm_low.material_override = m


func _multi() -> MultiMeshInstance3D:
	var mi: = MultiMeshInstance3D.new()
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = canopy_mesh()
	mm.instance_count = 130
	mm.visible_instance_count = 0
	mi.multimesh = mm
	mi.material_override = _material()
	mi.custom_aabb = AABB(Vector3(-2400.0, -30.0, -2400.0), Vector3(4800.0, 500.0, 4800.0))
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(mi)
	return mi


static var _mesh: ArrayMesh = null
static var _mat: ShaderMaterial = null


static func _material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = preload("res://shaders/canopy.gdshader")
		var cols: = PackedVector4Array()
		for c: Color in Royale.SQUAD_COLORS:
			var d: = _dyed(c)
			cols.append(Vector4(d.r, d.g, d.b, 1.0))
		_mat.set_shader_parameter(&"squad_col", cols)
	return _mat






static func _dyed(c: Color) -> Color:
	var g: = c.get_luminance()
	var d: = Color(lerpf(g, c.r, 0.95), lerpf(g, c.g, 0.95), lerpf(g, c.b, 0.95)) * 0.9
	return d.srgb_to_linear()



static func _sq(team: int) -> float:
	return float(team + 1) / 32.0 if team >= 0 and team < Royale.SIDES else 0.0




static func canopy_mesh() -> ArrayMesh:
	if _mesh != null:
		return _mesh
	const GORES: = 16
	const RINGS: = 5
	const R: = 4.6
	const H: = 2.7
	const SKIRT: = 6.2
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dark: = Color(0.3, 0.33, 0.24)
	var pale: = Color(0.4, 0.43, 0.32)
	var rim: = Color(0.24, 0.26, 0.2)
	var at: = func(g: float, ring: int) -> Vector3:
		var v: = float(ring) / float(RINGS)
		var a: = TAU * g / float(GORES)
		var scallop: = 1.0 - 0.06 * v * v * (0.5 + 0.5 * cos(TAU * g))
		var rr: = sin(v * PI * 0.52) * R * scallop
		return Vector3(cos(a) * rr, SKIRT + H * cos(v * PI * 0.5) - (0.18 * v * v), sin(a) * rr)
	for g in GORES:
		var col: Color = dark if g % 2 == 0 else pale
		for ring in RINGS:
			var v0: = float(ring) / float(RINGS)
			var v1: = float(ring + 1) / float(RINGS)
			var c0: Color = col.lerp(rim, v0 * v0 * 0.45)
			var c1: Color = col.lerp(rim, v1 * v1 * 0.45)
			var a0: Vector3 = at.call(float(g), ring)
			var b0: Vector3 = at.call(float(g + 1), ring)
			var a1: Vector3 = at.call(float(g), ring + 1)
			var b1: Vector3 = at.call(float(g + 1), ring + 1)
			var ux0: = float(g) / float(GORES)
			var ux1: = float(g + 1) / float(GORES)
			var n: = ((a0 + b1) * 0.5 - Vector3(0.0, SKIRT * 0.2, 0.0)).normalized()
			for e: Array in [[a0, ux0, v0, c0], [b0, ux1, v0, c0], [a1, ux0, v1, c1], 
					[b0, ux1, v0, c0], [b1, ux1, v1, c1], [a1, ux0, v1, c1]]:
				st.set_color(e[3])
				st.set_uv(Vector2(float(e[1]), float(e[2])))
				st.set_normal(n)
				st.add_vertex(e[0])


	var line: = Color(0.16, 0.17, 0.14)
	for g in GORES:
		if g % 2 == 1:
			continue
		var top: Vector3 = at.call(float(g), RINGS)
		var side: = Vector3( - top.z, 0.0, top.x).normalized() * 0.022
		var foot: = Vector3(0.0, 0.05, 0.0) + top.normalized() * 0.0
		var ux: = float(g) / float(GORES)
		for e: Vector3 in [top - side, top + side, foot, foot, top + side, foot + side]:
			st.set_color(line)
			st.set_uv(Vector2(ux, 2.0))
			st.set_normal(Vector3.UP)
			st.add_vertex(e)
	_mesh = st.commit()
	return _mesh






func sky_top() -> float:
	if not _flights.is_empty() or not men.is_empty() or not loads.is_empty():
		return ALT + Bomber.SKY_TOP
	return 0.0



func plan_line(rng: RandomNumberGenerator) -> void :
	var half: float = float(game.arena.half)
	var city: Array = RoyaleMap.city_of(game)
	var a: = rng.randf() * TAU
	var d: = Vector3(cos(a), 0.0, sin(a))
	var side: = Vector3( - d.z, 0.0, d.x) * rng.randf_range( - LINE_OFF, LINE_OFF)
	var through: Vector3 = (city[0] as Vector3) + side
	set_line(through - d * (half / maxf(absf(d.x), absf(d.z)) + EDGE), d)



func set_line(from: Vector3, d: Vector3) -> void :
	plane_from = from
	plane_dir = d
	if _plane == null:
		_plane = _bomber_model()
		add_child(_plane)
	_plane.visible = true
	_flights.clear()
	_flights.append({"from": from, "dir": d, "t0": 0.0, "node": _plane})




func _bomber_model() -> Node3D:
	var m: = _airframe()
	if sun_shadow:
		_cast(m, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		var sh: = _airframe()
		sh.name = "Shadow"
		sh.top_level = true
		_cast(sh, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)
		m.add_child(sh)
	return m


func _airframe() -> Node3D:
	if ResourceLoader.exists(Bomber.SCENE):
		return (load(Bomber.SCENE) as PackedScene).instantiate() as Node3D
	var box: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(50.0, 6.0, 47.0)
	box.mesh = bm
	return box


static func _cast(n: Node, how: GeometryInstance3D.ShadowCastingSetting) -> void :
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = how
	for c in n.get_children():
		_cast(c, how)



func _shadow_at(n: Node3D) -> void :
	var sh: = n.get_node_or_null(^"Shadow") as Node3D
	if sh == null:
		return
	var d: = Vector3.DOWN
	var sun = game.get("_sun")
	if sun is DirectionalLight3D and is_instance_valid(sun):

		var l: Vector3 = - (sun as DirectionalLight3D).global_basis.z.normalized()
		if l.y < -0.1:
			d = l
	var p: = n.global_position
	sh.global_transform = Transform3D(n.global_basis, Vector3(p.x, 0.0, p.z) - d * (SHADOW_H / - d.y))
	if not sh.has_meta(&"placed"):
		sh.set_meta(&"placed", true)
		sh.reset_physics_interpolation()



func plane_at(clock: float) -> Vector3:
	return plane_from + plane_dir * PLANE_SPEED * clock + Vector3.UP * ALT



func plane_ground(clock: float) -> Vector3:
	var p: = plane_at(clock)
	return Vector3(p.x, 0.0, p.z)



func flight_s() -> float:
	return (float(game.arena.half) * 2.0 * 1.41 + EDGE * 2.0) / PLANE_SPEED



func last_call_s() -> float:
	return time_nearest(city_at) + city_r / PLANE_SPEED



func set_city(at: Vector3, r: float) -> void :
	city_at = at
	city_r = r



func time_nearest(at: Vector3) -> float:
	return (at - plane_from).dot(plane_dir) / PLANE_SPEED



static func reach() -> float:
	return (ALT - FLARE_H) / SINK * GLIDE





func add_man(body: Soldier, team: int, i: int, spot: Vector3, delay: float) -> Air:
	var a: = Air.new()
	a.team = team
	a.i = i
	a.spot = spot
	a.wait = delay
	a.gust = randf()
	a.sway = randf() * TAU
	a.yaw = plane_dir.signed_angle_to(Vector3.FORWARD, Vector3.UP)
	a.body = body
	a.pos = plane_at(royale.clock)
	if a.body != null:
		hang(a.body)
		a.body.visible = false
	men.append(a)
	return a




static func low_drop(a: Air) -> void :
	a.wait = 0.0
	a.t = FALL_S + OPEN_S
	a.open = 1.0
	a.pos = a.spot + Vector3.UP * 3.0
	a.vel = Vector3.ZERO





func raise_copies(datas: Array) -> void :
	var t0: = Time.get_ticks_msec()
	for d: Dictionary in datas:
		var s: Soldier = NetSoldier.spawn(game, d)
		game.soldiers.erase(s)
		_copies[str(d.get("name", ""))] = [s, s.collision_layer, s.collision_mask]
		royale._stow(s)
		copies_made += 1
	print("[royale] %d men made on this joiner in %d ms" % [datas.size(), Time.get_ticks_msec() - t0])


func copy_named(man: String) -> Soldier:
	var e = _copies.get(man)
	return e[0] if e != null and is_instance_valid(e[0]) else null




func wake_copy(d: Dictionary) -> Soldier:
	var key: = str(d.get("name", ""))
	var s: Soldier = copy_named(key)
	if s == null:
		return null
	var e: Array = _copies[key]
	_copies.erase(key)
	copies_woken += 1

	var side: Royale.Party = royale.sides[clampi(s.team, 0, royale.sides.size() - 1)]
	side.landed += 1


	var flew: = false
	for i in range(men.size() - 1, -1, -1):
		if men[i].body == s:
			men[i].body = null
			flew = men[i].t > FALL_S and men[i].pos.y - men[i].spot.y < 6.0
			_touch_down(men[i], i)
			break
	unhang(s)
	s.process_mode = Node.PROCESS_MODE_INHERIT
	s.visible = true
	s.collision_layer = e[1]
	s.collision_mask = e[2]
	s.is_leader = bool(d.get("leader", s.is_leader))
	s.force = int(d.get("f", s.force))
	s.smokes = int(d.get("smokes", s.smokes))
	s.grenades = int(d.get("grenades", s.grenades))
	s.rockets = int(d.get("rockets", s.rockets))
	var rd = d.get("rec", null)
	if rd is Dictionary:
		Veterancy.receive(game, s, rd)
	var pos: Vector3 = d.get("pos", s.global_position)



	var came: Vector3 = _down_at.get(s, Vector3.INF)
	_down_at.erase(s)
	if came == Vector3.INF and flew:
		came = s.global_position
	if came != Vector3.INF:
		wake_jump_max = maxf(wake_jump_max, Vector2(came.x - pos.x, came.z - pos.z).length())
	s.global_position = pos
	s.global_basis = Basis(Vector3.UP, float(d.get("yaw", 0.0)))
	s.desired_facing = - s.global_basis.z
	s.reset_physics_interpolation()
	s._refresh_rocket_kit()
	game.soldiers.append(s)
	return s





static func hang(s: Soldier) -> void :
	var sk: Skeleton3D = s.get("_skel")
	if sk == null:
		return
	var tree = s.get("_tree")
	if tree != null:
		tree.active = false
	var pose = s.get("_pose")
	if pose != null:
		pose.active = false
	s.set("_anim_on", false)
	s.call(&"_show_weapon", false)
	for side: String in ["Left", "Right"]:
		var o: = 1.0 if side == "Left" else -1.0
		_aim_chain(sk, [side + "UpperArm", side + "LowerArm", side + "Hand"], 
			[Vector3(o * 0.34, 0.9, 0.2).normalized(), Vector3( - o * 0.16, 0.96, 0.05).normalized()])
		_aim_chain(sk, [side + "UpperLeg", side + "LowerLeg", side + "Foot"], 
			[Vector3(o * 0.06, -0.93, 0.34).normalized(), Vector3(o * 0.02, -0.96, -0.24).normalized()])




static func _aim_chain(sk: Skeleton3D, names: Array, dirs: Array) -> void :
	var parent_new: = Basis.IDENTITY
	var first: = true
	for k in dirs.size():
		var b: = sk.find_bone(String(names[k]))
		var c: = sk.find_bone(String(names[k + 1]))
		if b < 0 or c < 0:
			return
		var g0: Transform3D = sk.get_bone_global_rest(b)
		var gc: Transform3D = sk.get_bone_global_rest(c)
		var from: = (gc.origin - g0.origin).normalized()
		var par: = sk.get_bone_parent(b)
		var pg: Basis = sk.get_bone_global_rest(par).basis if par >= 0 else Basis.IDENTITY
		if first:
			parent_new = pg
			first = false
		if from.length_squared() < 0.5:
			return
		var to: Vector3 = dirs[k]
		var q: = Quaternion(from, to)
		var new_g: Basis = (Basis(q) * g0.basis).orthonormalized()
		sk.set_bone_pose_rotation(b, (parent_new.inverse() * new_g).get_rotation_quaternion())
		parent_new = new_g



static func unhang(s: Soldier) -> void :
	var sk: Skeleton3D = s.get("_skel")
	if sk != null:
		sk.reset_bone_poses()
	var tree = s.get("_tree")
	if tree != null:
		tree.active = true
	var pose = s.get("_pose")
	if pose != null:
		pose.active = true
	s.set("_anim_on", true)
	s.call(&"_show_weapon", true)



func retarget(team: int, spots: Array) -> void :
	for a in men:
		if a.team == team and a.i < spots.size():
			a.spot = spots[a.i]


func up_count(team: int) -> int:
	var n: = 0
	for a in men:
		if a.team == team:
			n += 1
	return n


func anybody_up() -> bool:
	return not men.is_empty()






func send_load(kind: int, team: int, at: Vector3, id: = 0, hull: = -1, bearing: = -1.0, men: = 0, lead: = LEAD_S) -> Load:
	var l: = Load.new()
	l.kind = kind
	l.team = team
	l.at = at
	l.hull = hull
	l.n = men
	l.id = id if id != 0 else _next_load
	_next_load = maxi(_next_load, l.id) + 1
	l.chutes = 5 if kind == Item.HULL else (maxi(men, 1) if kind == Item.MEN else 1)
	l.scale_k = 1.0 if kind == Item.HULL or kind == Item.MEN else 0.62
	l.gust = randf()
	var a: = bearing if bearing >= 0.0 else float(l.id) * 2.399963
	l.dir = Vector3(cos(a), 0.0, sin(a))

	var from: = at - l.dir * PLANE_SPEED * lead
	l.from = from
	l.t0 = royale.clock
	l.pos = at + Vector3.UP * ALT
	l.land_y = at.y
	var n: Node3D = _bomber_model()
	add_child(n)
	_flights.append({"from": from, "dir": l.dir, "t0": l.t0, "node": n, "load": l, "lead": lead})
	loads.append(l)
	return l


const LEAD_S: = 9.0
const LOAD_SINK: = 7.0





func send_flight(at: Vector3, bearing: float, lead: float, release: Callable, alt: = ALT) -> void :
	var d: = Vector3(cos(bearing), 0.0, sin(bearing))
	var n: Node3D = _bomber_model()
	add_child(n)
	_flights.append({"from": at - d * PLANE_SPEED * lead, "dir": d, "t0": royale.clock, "node": n, "lead": lead, 
		"release": release, "alt": alt})


func _load_node(l: Load) -> Node3D:
	match l.kind:
		Item.HULL:
			var path: String = RoyaleShop.hull_scene(l.hull)

			if path == "" and l.hull >= 0:
				path = String(Vehicle.visual_of(l.hull, maxi(l.team, 0))[0])
			if path != "" and ResourceLoader.exists(path):
				return (load(path) as PackedScene).instantiate() as Node3D
		Item.MEN:
			return _men_node(l)
		Item.TENT:
			pass
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = Vector3(1.2, 0.8, 1.0)
	mi.mesh = bm
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(0.25, 0.28, 0.2)
	m.roughness = 0.9
	mi.material_override = m
	return mi




func _physics_process(delta: float) -> void :
	if royale == null:
		return
	var clock: float = royale.clock
	_tick_flights(clock)
	_tick_men(delta)
	_tick_loads(delta, clock)
	_tick_lying(delta)


func _tick_flights(clock: float) -> void :
	for i in range(_flights.size() - 1, -1, -1):
		var f: Dictionary = _flights[i]
		var n: Node3D = f.node
		var along: = (clock - float(f.t0)) * PLANE_SPEED
		var p: Vector3 = (f.from as Vector3) + (f.dir as Vector3) * along + Vector3.UP * float(f.get("alt", ALT))
		if not is_instance_valid(n):
			_flights.remove_at(i)
			continue
		n.global_position = p
		n.look_at(p + (f.dir as Vector3) * 10.0, Vector3.UP)
		_shadow_at(n)

		var l: Load = f.get("load", null)
		if l != null and not l.dropped and (clock - float(f.t0)) >= float(f.get("lead", LEAD_S)):
			_release(l)

		if f.has("release") and not bool(f.get("released", false)) and (clock - float(f.t0)) >= float(f.lead):
			f["released"] = true
			var r: Callable = f.release
			if r.is_valid():
				r.call(p, f.dir as Vector3)
		var far: float = float(game.arena.half) * 1.41 + EDGE * 2.0

		if p.length() > far and along > 300.0 and (l == null or l.dropped)\
		and ( not f.has("release") or bool(f.get("released", false))):
			if n == _plane:
				n.visible = false
			else:
				n.queue_free()
			_flights.remove_at(i)


func _release(l: Load) -> void :
	l.dropped = true
	var node: = _load_node(l)
	add_child(node)
	node.global_position = l.pos
	l.node = node


func _tick_men(delta: float) -> void :
	for i in range(men.size() - 1, -1, -1):
		var a: = men[i]
		if a.wait > 0.0:
			a.wait -= delta
			a.pos = plane_at(royale.clock)
			a.vel = plane_dir * PLANE_SPEED * 0.55
			continue
		if a.body != null and is_instance_valid(a.body) and not a.body.visible:
			a.body.visible = true
			a.body.reset_physics_interpolation()
		a.t += delta
		if a.t < FALL_S:
			a.vel.y -= 9.8 * delta
			a.vel.x = move_toward(a.vel.x, 0.0, 22.0 * delta)
			a.vel.z = move_toward(a.vel.z, 0.0, 22.0 * delta)
		else:
			a.open = minf(a.open + delta / OPEN_S, 1.0)
			var to: = Vector2(a.spot.x - a.pos.x, a.spot.z - a.pos.z)
			var d: = to.length()
			var want: = Vector2.ZERO
			if d > 0.2:
				want = to / d * minf(GLIDE, d * 0.8)
			var v: = Vector2(a.vel.x, a.vel.z).move_toward(want, 7.0 * delta)
			a.vel.x = v.x
			a.vel.z = v.y
			var h: float = a.pos.y - a.spot.y
			var sink: = SINK if h > FLARE_H else lerpf(FLARE_SINK, SINK, clampf(h / FLARE_H, 0.0, 1.0))
			a.vel.y = move_toward(a.vel.y, - sink, 16.0 * delta)
			if v.length_squared() > 1.0:
				a.yaw = lerp_angle(a.yaw, atan2( - v.x, - v.y), minf(delta * 1.4, 1.0))
		a.pos += a.vel * delta






		if a.t > FALL_S and not Net.puppet() and royale.clock - a.retarget_t > RETARGET_EVERY:
			var gap: = Vector2(a.spot.x - a.pos.x, a.spot.z - a.pos.z)
			var can: float = maxf(a.pos.y - a.spot.y, 0.0) / SINK * GLIDE * REACH_K
			if gap.length() > can + RETARGET_SLACK:
				var p: = a.pos + Vector3(gap.x, 0.0, gap.y).normalized() * maxf(can - 2.0, 0.0)
				a.spot = royale.spot_changed(a.team, a.i, RoyaleMap.land_point(game, p, true))
				a.retarget_t = royale.clock
				retargets += 1
		a.sway += delta * 1.15
		var body: = a.body
		if body != null and is_instance_valid(body):
			var tip: = sin(a.sway) * 0.09 * a.open
			var roll: = cos(a.sway * 0.8) * 0.07 * a.open
			var hb: = Basis(Vector3.UP, a.yaw) * Basis(Vector3.RIGHT, tip) * Basis(Vector3.FORWARD, roll)
			body.global_transform = Transform3D(hb, a.pos)
		if a.pos.y <= a.spot.y + 0.02:
			a.pos.y = a.spot.y
			_touch_down(a, i)


func _touch_down(a: Air, i: int) -> void :
	men.remove_at(i)
	landed += 1
	_lay(a.pos, a.yaw, a.gust, 1.0, a.team)
	if a.body == null or not is_instance_valid(a.body):
		return

	if Net.puppet():
		_down_at[a.body] = a.pos
		return
	royale.man_down(a.body, a.pos, a.yaw)


func _tick_loads(delta: float, _clock: float) -> void :
	for i in range(loads.size() - 1, -1, -1):
		var l: = loads[i]
		if not l.dropped:
			continue
		l.pos.y -= LOAD_SINK * delta
		if l.node != null and is_instance_valid(l.node):
			l.node.global_position = l.pos
		if l.pos.y <= l.land_y + 0.02:
			loads.remove_at(i)
			if l.node != null and is_instance_valid(l.node):
				l.node.queue_free()
			for k in l.chutes:
				var off: = _chute_off(k, l.chutes, l.kind)
				_lay(Vector3(l.at.x + off.x, l.land_y, l.at.z + off.z), l.gust * TAU + k, l.gust, l.scale_k, _col_of(l))

			if royale.has_method(&"load_landed"):
				royale.load_landed(l)
			if not Net.puppet():
				royale.shop.load_down(l)




func _chute_off(k: int, n: int, kind: = Item.HULL) -> Vector3:
	if n <= 1:
		return Vector3.ZERO
	if kind == Item.MEN:
		if k == 0:
			return Vector3.ZERO
		var b: = TAU * float(k) / float(n - 1) + 0.6
		return Vector3(cos(b) * 11.5, 0.0, sin(b) * 11.5)
	if k == 0:
		return Vector3(0.0, 1.2, 0.0)
	var a: = TAU * float(k) / float(n - 1) + 0.6
	return Vector3(cos(a) * 6.6, 0.0, sin(a) * 6.6)



static func _col_of(l: Load) -> int:
	return l.col if l.col != -2 else l.team




func _men_node(l: Load) -> Node3D:
	var root: = Node3D.new()
	root.name = "Section"
	var f: int = l.hull if l.hull >= 0 else Faction.Kind.BLUE
	var path: = Faction.model_path(f, 0)
	var scene: PackedScene = load(path) as PackedScene if path != "" and ResourceLoader.exists(path) else null
	for k in maxi(l.n, 1):
		var fig: Node3D = scene.instantiate() as Node3D if scene != null else Node3D.new()
		root.add_child(fig)
		fig.position = _chute_off(k, l.chutes, Item.MEN)
		fig.rotation.y = l.gust * TAU + float(k) * 0.9
		var sk: = _skeleton_in(fig)
		if sk != null:
			for side: String in ["Left", "Right"]:
				var o: = 1.0 if side == "Left" else -1.0
				_aim_chain(sk, [side + "UpperArm", side + "LowerArm", side + "Hand"], 
					[Vector3(o * 0.34, 0.9, 0.2).normalized(), Vector3( - o * 0.16, 0.96, 0.05).normalized()])
				_aim_chain(sk, [side + "UpperLeg", side + "LowerLeg", side + "Foot"], 
					[Vector3(o * 0.06, -0.93, 0.34).normalized(), Vector3(o * 0.02, -0.96, -0.24).normalized()])
	return root


static func _skeleton_in(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var s: = _skeleton_in(c)
		if s != null:
			return s
	return null


func _lay(at: Vector3, yaw: float, gust: float, k: float, team: = -1) -> void :
	var c: = Lying.new()
	c.at = at
	c.yaw = yaw
	c.gust = gust
	c.team = team

	c.k = k * (0.5 if at.y > 3.0 else 0.72)
	lying.append(c)
	if lying.size() > 118:
		lying.remove_at(0)
	_low_dirty = true


func _tick_lying(delta: float) -> void :
	for i in range(lying.size() - 1, -1, -1):
		var c: = lying[i]
		var was: = c.t
		c.t += delta
		if was < COLLAPSE_S:
			_low_dirty = true
		if c.t > LYING_S:
			lying.remove_at(i)
			_low_dirty = true


func _exit_tree() -> void :
	for e in _copies.values():
		if is_instance_valid(e[0]):
			e[0].queue_free()
	_copies.clear()
	if _bed >= 0 and game != null and is_instance_valid(game):
		var audio = game.get("audio")
		if audio != null and is_instance_valid(audio):
			audio.bed_stop(_bed)
	_bed = -1



func _sound() -> void :
	var audio = game.get("audio")
	if audio == null or not is_instance_valid(audio):
		return
	var eye: Vector3 = game.camera_focus()
	var best: = INF
	var at: = Vector3.ZERO
	for f in _flights:
		var n = f.node
		if is_instance_valid(n) and n.visible:
			var d: float = (n.global_position as Vector3).distance_to(eye)
			if d < best:
				best = d
				at = n.global_position
	if best == INF:
		if _bed >= 0:
			audio.bed_stop(_bed)
			_bed = -1
		return
	if _bed < 0:
		_bed = audio.bed_start("jet_bed")
	if _bed >= 0:
		var near: = 1.0 - clampf((best - 160.0) / 800.0, 0.0, 1.0)
		audio.bed_set(_bed, at, lerpf(Bomber.BED_FAR_DB, Bomber.BED_NEAR_DB, near), 1.0)


func _process(_delta: float) -> void :
	if royale == null:
		return
	_sound()
	var mm: = _mm.multimesh
	var n: = 0
	var cap: = mm.instance_count
	for a in men:
		if n >= cap or a.wait > 0.0:
			continue
		var body: = a.body
		var p: Vector3 = a.pos
		var b: = Basis(Vector3.UP, a.yaw)
		if body != null and is_instance_valid(body):
			var xf: Transform3D = body.get_global_transform_interpolated()
			p = xf.origin
			b = xf.basis

		mm.set_instance_transform(n, Transform3D(b, p + b.y * 1.32))
		mm.set_instance_custom_data(n, Color(a.open, a.gust, 0.0, _sq(a.team)))
		n += 1
	for l in loads:
		if not l.dropped:
			continue
		var over: = Vector3.UP * (2.6 if l.kind == Item.HULL else (1.32 if l.kind == Item.MEN else 1.0))
		for k in l.chutes:
			if n >= cap:
				break
			var off: = _chute_off(k, l.chutes, l.kind)
			var bs: = Basis(Vector3.UP, l.gust * TAU + k).scaled(Vector3.ONE * l.scale_k)
			mm.set_instance_transform(n, Transform3D(bs, l.pos + over + off))
			mm.set_instance_custom_data(n, Color(1.0, l.gust + float(k) * 0.17, 0.0, _sq(_col_of(l))))
			n += 1
	mm.visible_instance_count = n
	if _low_dirty:
		_low_dirty = false
		_fill_lying()



func _fill_lying() -> void :
	var mm: = _mm_low.multimesh
	var n: = 0
	for c in lying:
		if n >= mm.instance_count:
			break
		var u: = clampf(c.t / COLLAPSE_S, 0.0, 1.0)
		var squash: float = lerpf(0.62, 0.035, u * u)
		var open: float = lerpf(0.9, 0.46, u)
		var b: = Basis(Vector3.UP, c.yaw).scaled(Vector3(c.k * (1.0 + 0.45 * u), squash * c.k, c.k * (1.0 - 0.25 * u)))


		var at: = c.at + Vector3(sin(c.yaw) * 2.2 * c.k * u, 0.08, cos(c.yaw) * 2.2 * c.k * u)
		mm.set_instance_transform(n, Transform3D(b, at - b.y.normalized() * 0.0 - Vector3.UP * squash * c.k * 6.2))
		mm.set_instance_custom_data(n, Color(open, c.gust, u, _sq(c.team)))
		n += 1
	mm.visible_instance_count = n
