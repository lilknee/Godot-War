class_name RoadPlanks
extends Node3D



























const LAYER: = 1 << 9
const EVERY: = 0.1

const NEAR: = 3.2
const UP_Y: = -0.35
const PITCH: = 0.247

const BEARER_L: = 1.04


const HEAD_K: = 0.5
const HEAD_Y: = -0.008
const POST_L: = 1.22


class Zone extends RefCounted:
	var a: = Vector2.ZERO
	var b: = Vector2.ZERO
	var pts: = PackedVector2Array()
	var hw: = 0.85
	var rect: = Rect2()
	var body: StaticBody3D = null
	var mms: Array[MultiMeshInstance3D] = []
	var broken: = false

	func dist(p: Vector2) -> float:
		var best: = INF
		for i in pts.size() - 1:
			var q: = Geometry2D.get_closest_point_to_segment(p, pts[i], pts[i + 1])
			best = minf(best, p.distance_to(q))
		return best

static var _by_game: = {}

var game: Node = null
var zones: Array[Zone] = []
var _t: = 0.0

var _on: = {}



static func of(g: Node, make: = false) -> Node3D:
	var id: = g.get_instance_id()
	var have = _by_game.get(id)
	if have != null and is_instance_valid(have):
		return have
	if not make:
		return null
	var n = new()
	n.name = "RoadPlanks"
	n.game = g
	var arena = g.get("arena")
	(arena if arena != null else g).add_child(n)
	_by_game[id] = n
	if arena != null and arena.get("runs") != null:
		arena.runs.planks = n
	return n


static func any(g: Node) -> bool:
	var n = of(g)
	return n != null and not n.zones.is_empty()




static func lay(g: Node, l: OutpostLink, s0: float, s1: float, first: bool, last: bool) -> void :
	var n = of(g, true)
	n._lay(l, s0, s1, first, last)


static func mat_for(kind: String, style: String) -> Material:
	var m: = Outpost.surface_mat(kind, style) as ShaderMaterial
	if m == null:
		return null
	var key: = "plank:%s:%s" % [kind, style]
	if Outpost._mats.has(key):
		return Outpost._mats[key]
	var d: = m.duplicate() as ShaderMaterial

	d.set_shader_parameter("foot_y", -0.06)
	d.set_shader_parameter("foot_h", 0.1)
	d.set_shader_parameter("mud", 0.62)
	d.set_shader_parameter("trod", 0.72)
	d.set_shader_parameter("vary", 0.55)
	Outpost._mats[key] = d
	return d


func _lay(l: OutpostLink, s0: float, s1: float, first: bool, last: bool) -> void :
	var style: = HescoFob.style_of(l.post.fob) if l.post != null and l.post.fob != null else "desert"
	var z: = Zone.new()
	var steps: = maxi(1, int(ceil((s1 - s0) / 0.6)))
	for i in steps + 1:
		z.pts.append(l.point(lerpf(s0, s1, float(i) / float(steps))))
	z.a = z.pts[0]
	z.b = z.pts[z.pts.size() - 1]
	z.hw = TrenchBrush.width_of(OutpostLink.KIND) * 0.5 + 0.2
	z.rect = Rect2(z.pts[0], Vector2.ZERO)
	for q in z.pts:
		z.rect = z.rect.expand(q)
	z.rect = z.rect.grow(z.hw + NEAR)
	var rows: = {}
	var put: = func(name: String, xf: Transform3D, c: Color) -> void :
		if not rows.has(name):
			rows[name] = []
		(rows[name] as Array).append([xf, c])
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(z.a.x * 10.0), roundi(z.a.y * 10.0)))
	var d: = s0 + PITCH * 0.5
	while d < s1 + PITCH * 0.3:
		var p: = l.point(d)
		var t: = l.point(minf(d + 0.3, l.length())) - l.point(maxf(d - 0.3, 0.0))
		if t.length_squared() < 1e-06:
			d += PITCH
			continue
		t = t.normalized()
		var tx: = Vector3(t.x, 0.0, t.y)
		var lat: = tx.cross(Vector3.UP)
		var basis: = Basis(tx, Vector3.UP, lat) * Basis(Vector3.UP, rng.randf_range(-0.03, 0.03))\
		* Basis(Vector3.BACK, rng.randf_range(-0.02, 0.02))
		var at: = Vector3(p.x, 0.05 + rng.randf_range(-0.01, 0.012), p.y) + lat * rng.randf_range(-0.1, 0.1)
		if rng.randf() < 0.5:
			basis = basis * Basis(Vector3.UP, PI)
		put.call("plank_%d" % (rng.randi() % 4), Transform3D(basis, at), Color(rng.randf(), 0.0, rng.randf() * 0.2, 0.0))
		d += PITCH

	var m: = s0
	while m < s1 - 0.1:
		var e: = minf(m + 1.0, s1)
		var p0: = l.point(m)
		var p1: = l.point(e)
		var tt: = p1 - p0
		if tt.length() > 0.15:
			var ln: = tt.length()
			tt /= ln
			var tx2: = Vector3(tt.x, 0.0, tt.y)
			var lat2: = tx2.cross(Vector3.UP)
			for sg: float in [-1.0, 1.0]:

				put.call("bearer_0", Transform3D(Basis(tx2 * ((ln - 0.008) / BEARER_L), Vector3.UP, lat2), Vector3((p0.x + p1.x) * 0.5, 
					0.012 + rng.randf_range(-0.004, 0.004), (p0.y + p1.y) * 0.5) + lat2 * (sg * (z.hw + 0.22) + rng.randf_range(-0.006, 0.006))), 
					Color(rng.randf(), 0.0, 0.2, 0.0))
		m = e

	for end in 2:
		if (end == 0 and not first) or (end == 1 and not last):
			continue
		var se: = s0 if end == 0 else s1
		var pe: = l.point(se)
		var te: = (l.point(minf(se + 0.3, l.length())) - l.point(maxf(se - 0.3, 0.0))).normalized()
		var tx3: = Vector3(te.x, 0.0, te.y)
		var lat3: = tx3.cross(Vector3.UP)
		var out3: = - tx3 if end == 0 else tx3

		put.call("kerb_%d" % end, Transform3D(Basis(lat3 * 2.55, Vector3.UP, lat3.cross(Vector3.UP)), 
			Vector3(pe.x, 0.052, pe.y) - out3 * 0.12), Color(rng.randf(), 0.0, 0.1, 0.0))


		var mouth: = Vector3(pe.x, 0.0, pe.y) - out3 * 0.25
		put.call("shore_0", Transform3D(Basis(tx3 * HEAD_K, Vector3.UP * HEAD_K, lat3 * (z.hw * 2.0 + 0.2)), mouth + Vector3(0.0, HEAD_Y, 0.0)), 
			Color(rng.randf(), 0.0, 0.2, 0.0))
		for sg2: float in [-1.0, 1.0]:
			var lean: = (Vector3.UP + lat3 * (sg2 * rng.randf_range(0.02, 0.05)) + tx3 * rng.randf_range(-0.03, 0.03)).normalized()
			var sidew: = lean.cross(tx3).normalized()
			put.call("shore_0", Transform3D(Basis(sidew.cross(lean).normalized(), sidew, lean * POST_L), mouth
				+ lat3 * (sg2 * (TrenchBrush.width_of(OutpostLink.KIND) * 0.5 - 0.03)) + Vector3(0.0, HEAD_Y - 0.02 - POST_L * 0.5, 0.0)), 
				Color(rng.randf(), 0.0, 0.5, 0.0))
	for name: String in rows:
		var mesh: = Outpost.part(name, style)
		if mesh == null:
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh
		var arr: Array = rows[name]
		mm.instance_count = arr.size()
		var box: = AABB()
		for k in arr.size():
			mm.set_instance_transform(k, arr[k][0])
			mm.set_instance_custom_data(k, arr[k][1])
			var bx: AABB = (arr[k][0] as Transform3D) * mesh.get_aabb()
			box = bx if k == 0 else box.merge(bx)
		var g: = MultiMeshInstance3D.new()
		g.name = name
		g.multimesh = mm
		g.custom_aabb = box.grow(0.1)
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		g.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		var kind: = "wood" if name.begins_with("plank") else "timber"
		var mt: = mat_for(kind, style)
		if mt != null and not name.begins_with("kerb"):
			g.material_override = mt
		add_child(g)
		z.mms.append(g)

	z.body = StaticBody3D.new()
	z.body.collision_layer = LAYER
	z.body.collision_mask = 0
	for i in z.pts.size() - 1:
		var q0: = z.pts[i]
		var q1: = z.pts[i + 1]
		var v: = q1 - q0
		var ln2: = v.length()
		if ln2 < 0.05:
			continue
		v /= ln2
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = Vector3(ln2 + 0.06, 0.24, (z.hw + 0.9) * 2.0)
		cs.shape = bs
		var tx4: = Vector3(v.x, 0.0, v.y)
		cs.transform = Transform3D(Basis(tx4, Vector3.UP, tx4.cross(Vector3.UP)), Vector3((q0.x + q1.x) * 0.5, -0.12, (q0.y + q1.y) * 0.5))
		z.body.add_child(cs)
	add_child(z.body)
	zones.append(z)
	set_physics_process(true)





func over(p: Vector2, pad: = 0.0) -> bool:
	for z in zones:
		if z.broken or not z.rect.has_point(p):
			continue
		if z.dist(p) <= z.hw + pad:
			return true
	return false



func bars(p: Vector2, slack: float) -> bool:
	return over(p, 0.35 + slack)



func shelters(feet: Vector3, burst: Vector3) -> bool:
	if feet.y > -0.5 or burst.y < -0.3:
		return false
	return over(Vector2(feet.x, feet.z), -0.1)






func _physics_process(delta: float) -> void :
	_t -= delta
	if _t > 0.0 or game == null or zones.is_empty():
		return
	_t = EVERY
	if Net.puppet():
		return
	var prof: bool = game.has_method("_prof_begin")
	var t0: int = game._prof_begin() if prof else 0
	var still: = {}
	for z in zones:
		if z.broken:
			continue
		var mid: = z.rect.get_center()
		for s in game.near(Vector3(mid.x, 0.0, mid.y), maxf(z.rect.size.x, z.rect.size.y) * 0.72):
			if not is_instance_valid(s) or s.dead or s.stowed() or s.below:
				continue
			var p: Vector3 = s.global_position
			if not z.rect.has_point(Vector2(p.x, p.z)):
				continue
			var id: int = s.get_instance_id()
			if p.y > UP_Y:
				still[id] = s
				_on[id] = s

				if (s.collision_mask & LAYER) == 0:
					s.collision_mask |= LAYER
			elif z.dist(Vector2(p.x, p.z)) < z.hw + 0.1 and s.crouch_target < 1.0 and not s.traversing_trench():
				s.crouch_target = 1.0
	for id in _on.keys():
		if still.has(id):
			continue
		var s = _on[id]
		if s != null and is_instance_valid(s):
			s.collision_mask &= ~ LAYER
		_on.erase(id)
	if prof:
		game._prof_end(&"road_planks", t0)





static func blast_all(g: Node, at: Vector3, radius: float, power: float, ramming: bool) -> void :
	if ramming or power < BREAK_POWER or at.y > 1.6 or at.y < -1.5:
		return
	var n = of(g)
	if n == null:
		return
	for z in n.zones:
		if z.broken:
			continue
		if z.dist(Vector2(at.x, at.z)) < z.hw + minf(radius * 0.22, 1.6):
			n._break(z)


const BREAK_POWER: = 4.5


func _break(z: Zone) -> void :
	z.broken = true
	if z.body != null and is_instance_valid(z.body):
		z.body.queue_free()
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(z.a.x * 10.0), roundi(z.a.y * 10.0))) ^ 153
	for g in z.mms:
		if not is_instance_valid(g) or not String(g.name).begins_with("plank"):
			continue
		var mm: = g.multimesh
		for i in mm.instance_count:
			var xf: = mm.get_instance_transform(i)
			var c: = mm.get_instance_custom_data(i)
			c.g = rng.randf_range(0.3, 0.9)

			if rng.randf() < 0.72:
				xf.basis = xf.basis * Basis(Vector3.RIGHT, rng.randf_range(0.5, 1.0) * (1.0 if rng.randf() < 0.5 else -1.0))\
				* Basis(Vector3.UP, rng.randf_range(-0.6, 0.6))
				xf.origin.y = -0.75 + rng.randf_range(-0.2, 0.2)
			mm.set_instance_transform(i, xf)
			mm.set_instance_custom_data(i, c)
	if game != null and game.has_method("spawn_dust"):
		var mid: = (z.a + z.b) * 0.5
		game.spawn_dust(Vector3(mid.x, 0.2, mid.y), Vector3.UP, 8, 1.6, 2.4)


func clear() -> void :
	for id in _on:
		var s = _on[id]
		if s != null and is_instance_valid(s):
			s.collision_mask &= ~ LAYER
	_on.clear()
	zones.clear()
