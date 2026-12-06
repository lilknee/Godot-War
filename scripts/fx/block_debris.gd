class_name BlockDebris
extends Node3D



































enum Shape{PANEL, STRIP, LUMP, GRAVEL, BOARD, FRAME, REBAR, SLAB, GLASS}

const SHADER: = "res://shaders/block_debris.gdshader"
const PAGE: = 256
const PAGES: = 8



const SHAPE_A: Array[Vector4] = [
	Vector4(0.08, 10.0, 0.05, 0.16), 
	Vector4(0.1, 10.0, 0.07, 0.2), 
	Vector4(0.05, 14.0, 0.1, 0.24), 
	Vector4(0.14, 16.0, 0.16, 0.32), 
	Vector4(0.55, 7.0, 0.22, 0.34), 
	Vector4(0.65, 7.0, 0.2, 0.3), 
	Vector4(0.18, 9.0, 0.24, 0.3), 
	Vector4(0.05, 12.0, 0.04, 0.12), 

	Vector4(0.42, 8.0, 0.28, 0.42), 
]

const SPIN: = [3.2, 4.0, 5.5, 9.0, 6.5, 6.0, 7.0, 2.4, 11.0]
const GRAVITY: = 9.8

const LINGER: = 70.0
const FADE: = 5.0


const FRAME_BUDGET: = 150


static var on: = not UserArgs.args.has("--oldblockhits")



static var thrown: = 0
var record: = false
var recorded: = PackedFloat32Array()

static var _kit: ArrayMesh = null
static var _rest_h: = PackedFloat32Array()
static var _mat: ShaderMaterial = null


var arena: Node = null
var _pages: Array[MultiMeshInstance3D] = []
var _fill: = PackedInt32Array()
var _until: = PackedFloat64Array()
var _ringing: = PackedByteArray()
var _box: Array[AABB] = []
var _page: = 0



var _lie: = PackedVector4Array()
var _from: = PackedVector4Array()
var _way: = PackedVector3Array()
var _lie_cd: = PackedColorArray()
var _budget_frame: = -1
var _budget_left: = FRAME_BUDGET




static func now() -> float:
	return TreeBlast.clock_pin if TreeBlast.clock_pin >= 0.0 else Time.get_ticks_msec() * 0.001


func _ready() -> void :
	name = "BlockDebris"
	var mesh: = kit()
	for i in PAGES:
		var mmi: = MultiMeshInstance3D.new()
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = PAGE
		mm.visible_instance_count = 0
		mmi.multimesh = mm
		mmi.material_override = material()
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		mmi.visible = false
		mmi.name = "Page%d" % i
		add_child(mmi)
		_pages.append(mmi)
		_box.append(AABB())
	_fill.resize(PAGES)
	_fill.fill(0)
	_until.resize(PAGES)
	_until.fill(-1.0)
	_ringing.resize(PAGES)
	_ringing.fill(0)
	_lie.resize(PAGES * PAGE)
	_from.resize(PAGES * PAGE)
	_way.resize(PAGES * PAGE)
	_lie_cd.resize(PAGES * PAGE)


static func material() -> ShaderMaterial:
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load(SHADER)
		_mat.set_shader_parameter("shape_a", PackedVector4Array(SHAPE_A))
		_mat.set_shader_parameter("gravity", GRAVITY)
		_mat.set_shader_parameter("linger", LINGER)
		_mat.set_shader_parameter("fade", FADE)
		_mat.set_shader_parameter("facade_aa", not PanelBlock.old_facade_aa)
	return _mat









func throw(shape: int, at: Vector3, vel: Vector3, scale: float, finish: int, tone: int, 
		rng: RandomNumberGenerator, spin_k: = 1.0) -> bool:
	var frame: = Engine.get_process_frames()
	if frame != _budget_frame:
		_budget_frame = frame
		_budget_left = FRAME_BUDGET
	if _budget_left <= 0:
		return false
	_budget_left -= 1
	var sa: Vector4 = SHAPE_A[shape]
	var k: = maxf(sa.x, 0.02)
	scale = clampf(scale, 0.05, 3.9)
	var h: float = _rest_h[shape] * scale


	var floor_h: = floor_under(at, at.y)
	var tl: = _land_time(at.y, vel.y, k, floor_h + h)
	var land: = _place_at(at, vel, k, tl)
	var under: = floor_under(land, maxf(at.y, land.y + 0.5))
	if absf(under - floor_h) > 0.05:
		floor_h = under
		tl = _land_time(at.y, vel.y, k, floor_h + h)
		land = _place_at(at, vel, k, tl)

	var axis: = Vector3(rng.randf_range(-1, 1), rng.randf_range(-1, 1), rng.randf_range(-1, 1))
	if axis.length_squared() < 0.01:
		axis = Vector3.RIGHT
	var rate: float = SPIN[shape] * spin_k * rng.randf_range(0.45, 1.0) / sqrt(maxf(scale, 0.3))

	rate = minf(rate, sa.y * 0.45)
	var spin: = axis.normalized() * rate


	var q: = Quaternion(Vector3.UP, rng.randf() * TAU)
	if rng.randf() < 0.5:
		q = q * Quaternion(Vector3.RIGHT, PI)
	var tilt: = Vector3(rng.randf_range(-1, 1), 0.0, rng.randf_range(-1, 1))
	if tilt.length_squared() < 0.01:
		tilt = Vector3.RIGHT
	q = Quaternion(tilt.normalized(), deg_to_rad(rng.randf_range(0.0, 6.0))) * q
	q = q.normalized()
	if q.w < 0.0:
		q = - q
	var page: = _claim()
	var mm: = _pages[page].multimesh
	var i: = _fill[page]
	_fill[page] = i + 1
	mm.visible_instance_count = _fill[page]
	var xf: = Transform3D(Basis(vel, spin, Vector3(q.x, q.y, q.z)), at)
	mm.set_instance_transform(i, xf)
	var born: = now()
	var cd: = Color(born, tl, float(shape) * 4.0 + scale, 
		float(clampi(finish, 0, 7)) + 8.0 * float(clampi(tone, 0, 31)))
	mm.set_instance_custom_data(i, cd)
	if _lie.size() == PAGES * PAGE:

		var vt: = Vector3(0.0, - GRAVITY / k, 0.0)
		var vl: = vt + (vel - vt) * exp( - k * tl)
		var rest: = land + Vector3(vl.x, 0.0, vl.z) * (sa.w / 7.0)
		var idx: = page * PAGE + i
		_lie[idx] = Vector4(rest.x, rest.y, rest.z, floor_h)
		_from[idx] = Vector4(at.x, at.y, at.z, k)
		_way[idx] = vel
		_lie_cd[idx] = cd
	if record:
		recorded.append_array([xf.basis.x.x, xf.basis.y.x, xf.basis.z.x, xf.origin.x, 
			xf.basis.x.y, xf.basis.y.y, xf.basis.z.y, xf.origin.y, 
			xf.basis.x.z, xf.basis.y.z, xf.basis.z.z, xf.origin.z, cd.r, cd.g, cd.b, cd.a])

	var apex: = at.y + maxf(vel.y, 0.0) * maxf(vel.y, 0.0) / (2.0 * GRAVITY)
	var bx: = AABB(at, Vector3.ZERO).expand(land).expand(Vector3(at.x, apex, at.z)).grow(1.5 + scale)
	_box[page] = bx if _fill[page] == 1 else _box[page].merge(bx)
	mm.custom_aabb = _box[page]
	_pages[page].custom_aabb = _box[page]
	_pages[page].visible = true
	var end: = born + tl + LINGER + FADE + 0.5
	if end > _until[page]:
		_until[page] = end

		if not _ringing[page]:
			_ringing[page] = 1
			get_tree().create_timer(end - born, true, false, true).timeout.connect(_expire.bind(page))
	thrown += 1
	return true



func _claim() -> int:
	if _fill[_page] >= PAGE:
		_page = (_page + 1) % PAGES
		_fill[_page] = 0
		_until[_page] = -1.0
		_pages[_page].multimesh.visible_instance_count = 0
	return _page




func _expire(page: int) -> void :
	if not is_instance_valid(self):
		return
	var left: = _until[page] - now()
	if left > 0.05:
		get_tree().create_timer(left, true, false, true).timeout.connect(_expire.bind(page))
		return
	_ringing[page] = 0
	_pages[page].visible = false





static func _land_time(y0: float, vy0: float, k: float, floor_h: float) -> float:
	var g: = GRAVITY
	var drop: = y0 - floor_h
	var t: = (vy0 + sqrt(maxf(vy0 * vy0 + 2.0 * g * drop, 0.0))) / g
	var vt: = - g / k
	for _i in 6:
		var e: = exp( - k * t)
		var y: = y0 + vt * t + (vy0 - vt) * (1.0 - e) / k
		var v: = vt + (vy0 - vt) * e
		if absf(v) < 0.001:
			break
		var nt: = t - (y - floor_h) / v
		if nt <= 0.0:
			break
		t = nt
	return clampf(t, 0.02, 30.0)


static func _place_at(at: Vector3, vel: Vector3, k: float, t: float) -> Vector3:
	var vt: = Vector3(0.0, - GRAVITY / k, 0.0)
	return at + vt * t + (vel - vt) * ((1.0 - exp( - k * t)) / k)








func fall_over(rect: Rect2, from_y: float) -> int:
	if _lie.size() != PAGES * PAGE:
		return 0
	var t_now: = now()
	var n: = 0
	var rng: = RandomNumberGenerator.new()
	for page in PAGES:
		var mm: = _pages[page].multimesh
		for i in _fill[page]:
			var idx: = page * PAGE + i
			var lie: = _lie[idx]
			if lie.w < from_y - 0.05 or not rect.has_point(Vector2(lie.x, lie.z)):
				continue
			var cd: = _lie_cd[idx]
			var t: = t_now - cd.r

			if t < 0.0 or t >= cd.g + LINGER:
				continue


			if floor_under(Vector3(lie.x, lie.w + 0.1, lie.z), lie.w + 0.1) >= lie.w - 0.05:
				continue
			var shape: = int(floor(cd.b * 0.25))
			var sc: = cd.b - float(shape) * 4.0
			var from: = Vector3(lie.x, lie.y, lie.z)
			var way: = Vector3(0.0, -0.3, 0.0)
			if t < cd.g:

				var f: = _from[idx]
				var k: = f.w
				var vt: = Vector3(0.0, - GRAVITY / k, 0.0)
				var ek: = exp( - k * t)
				from = Vector3(f.x, f.y, f.z) + vt * t + (_way[idx] - vt) * ((1.0 - ek) / k)
				way = vt + (_way[idx] - vt) * ek

			mm.set_instance_custom_data(i, Color(t_now + 1000000.0, cd.g, cd.b, cd.a))
			_lie[idx] = Vector4(lie.x, lie.y, lie.z, -1000000000.0)

			rng.seed = hash(Vector3i(roundi(lie.x * 8.0), roundi(lie.y * 8.0), roundi(lie.z * 8.0)))
			if throw(shape, from, way, sc, int(cd.a) % 8, int(floor(cd.a / 8.0)), rng, 0.4):
				n += 1
	return n





func floor_under(p: Vector3, from_y: float) -> float:

	if not Parliament.all.is_empty():
		var parl_y: = Parliament.floor_under(p, from_y)
		if parl_y > -100000000.0:
			return parl_y
	if arena == null or not is_instance_valid(arena) or arena.get("blocks") == null:
		return 0.0
	for blk in arena.blocks:
		if not is_instance_valid(blk):
			continue
		var L: PanelLayout = blk.layout
		if not L.rect.has_point(Vector2(p.x, p.z)):
			continue
		var s: int = blk.section_of(p)
		var k: = mini(L.storey_of_y(from_y), blk.storeys)


		var heap: = - INF
		if not PanelFall.old_fall:
			for h in blk.rubbles:
				if h != null and h.has_method("top_at"):
					var ht: float = h.top_at(p)
					if ht <= from_y + 0.05:
						heap = maxf(heap, ht)
		while k >= 0:
			var top: = L.roof_y() if k == blk.storeys else L.floor_y(k)
			if top <= from_y + 0.05 and blk.cell[blk.chunk_index(s, k)] == 1:
				return maxf(top, heap)
			k -= 1
		return maxf(0.0, heap)
	return 0.0










func from_piece(blk: PanelBlock, p: PanelPiece, share: = 1.0) -> int:
	var L: = blk.layout
	var w: PanelLayout.Wall = L.walls[p.wall]
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(L.seed, p.id, 2846))
	var bx: = p.aabb
	var out: = blk.outward(w) if w.exterior else Vector3.ZERO
	var run: = (L.to_world(w.b.x, w.b.y) - L.to_world(w.a.x, w.a.y)).normalized()
	var area: = p.width() * p.height()
	var finish: int = L.finish if w.exterior else 6
	var by_window: = p.hole >= 0 or p.role == PanelPiece.Role.SILL or p.role == PanelPiece.Role.HEAD
	if not by_window and w.exterior:
		for d in [run, - run]:
			if blk.neighbour_along(p, d) == null:
				by_window = true

	var k: = clampf(share, 0.15, 1.0) * (1.0 if w.exterior else 0.35)
	var counts: = {
		Shape.PANEL: int(round(clampf(area * 0.4, 1.0, 3.0) * k)), 
		Shape.STRIP: int(round(clampf(area * 0.35, 1.0, 2.0) * k)), 
		Shape.LUMP: int(round(clampf(area * 2.2, 3.0, 9.0) * k)), 
		Shape.GRAVEL: int(round(clampf(area * 3.0, 4.0, 12.0) * k)), 
		Shape.REBAR: int(round(rng.randf_range(0.6, 2.2) * k)), 
	}
	if by_window:
		counts[Shape.FRAME] = int(round(rng.randf_range(0.8, 2.4) * k))
		counts[Shape.BOARD] = int(round(rng.randf_range(0.4, 1.8) * k))
	var n: = 0
	for shape: int in counts:
		for _j in int(counts[shape]):
			var at: = Vector3(rng.randf_range(bx.position.x, bx.end.x), 
				rng.randf_range(bx.position.y, bx.end.y), rng.randf_range(bx.position.z, bx.end.z))
			at += out * (w.t * 0.5 + 0.05)
			var heavy: = shape == Shape.PANEL or shape == Shape.SLAB
			var speed: = rng.randf_range(1.6, 4.5) if heavy else rng.randf_range(2.5, 8.0)
			var vel: = out * speed + run * rng.randf_range(-1.8, 1.8)\
			+ Vector3(0.0, rng.randf_range(0.2, 2.8 if heavy else 4.5), 0.0)
			if out == Vector3.ZERO:
				vel = Vector3(rng.randf_range(-2.5, 2.5), rng.randf_range(0.5, 3.0), rng.randf_range(-2.5, 2.5))
			var scale: = _size_of(shape, rng)
			if throw(shape, at, vel, scale, finish if shape <= Shape.STRIP or shape == Shape.LUMP else L.finish, 
					rng.randi() % 32, rng):
				n += 1
	return n






func spray(at: Vector3, normal: Vector3, power: float, finish: int, inside: = false) -> int:
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(at.x * 4.0), roundi(at.y * 4.0), roundi(at.z * 4.0)))
	var n0: = normal.normalized() if normal.length_squared() > 0.01 else Vector3.UP
	var side: = n0.cross(Vector3.UP)
	if side.length_squared() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized()
	var up2: = side.cross(n0).normalized()
	var many: = clampf(power, 0.5, 4.0)
	var plan: = [[Shape.GRAVEL, 10.0], [Shape.LUMP, 5.0], [Shape.STRIP, 1.2], [Shape.REBAR, 0.6], 
		[Shape.PANEL, 0.7]]
	if inside:
		plan.append([Shape.BOARD, 1.4])
		plan.append([Shape.FRAME, 1.0])
	var n: = 0
	for e in plan:
		var shape: int = e[0]
		for _j in int(round(float(e[1]) * many * rng.randf_range(0.7, 1.15))):
			var cone: = rng.randf_range(0.0, 0.85)
			var ang: = rng.randf() * TAU
			var dir: = (n0 + (side * cos(ang) + up2 * sin(ang)) * cone).normalized()
			var speed: = rng.randf_range(4.0, 13.0) * (0.75 + 0.18 * many)
			if shape == Shape.PANEL or shape == Shape.STRIP:
				speed *= 0.55
			var vel: = dir * speed + Vector3(0.0, rng.randf_range(0.5, 3.0), 0.0)
			var at2: = at + Vector3(rng.randf_range(-0.3, 0.3), rng.randf_range(-0.3, 0.3), 
				rng.randf_range(-0.3, 0.3))
			if throw(shape, at2, vel, _size_of(shape, rng) * (0.75 if shape <= Shape.LUMP else 1.0), 
					finish, rng.randi() % 32, rng, 1.3):
				n += 1
	return n






func crush(blk: PanelBlock, s: int, y: float, n: int) -> int:
	var L: = blk.layout
	var sec: = L.sections[s]
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(L.seed, s, n)) ^ 3205
	var mid: = L.to_world((sec.u0 + sec.u1) * 0.5, PanelLayout.DEPTH * 0.5, y)
	var plan: = [[Shape.PANEL, 9], [Shape.STRIP, 7], [Shape.SLAB, 4], [Shape.LUMP, 14], 
		[Shape.GRAVEL, 14], [Shape.REBAR, 4], [Shape.BOARD, 4], [Shape.FRAME, 3]]
	var thrown_n: = 0
	for e in plan:
		var shape: int = e[0]
		for _j in int(e[1]):

			var u: = rng.randf_range(sec.u0, sec.u1)
			var v: = 0.0 if rng.randf() < 0.5 else PanelLayout.DEPTH
			if rng.randf() < 0.25:
				u = sec.u0 if rng.randf() < 0.5 else sec.u1
				v = rng.randf_range(0.0, PanelLayout.DEPTH)
			var at: = L.to_world(u, v, y + rng.randf_range(0.2, 1.4))
			var away: = at - mid
			away.y = 0.0
			away = away.normalized() if away.length_squared() > 0.01 else Vector3.RIGHT
			var vel: = away * rng.randf_range(1.5, 6.0) + Vector3.UP * rng.randf_range(0.5, 3.5)
			var finish: = L.finish if shape <= Shape.STRIP else 6
			if throw(shape, at, vel, _size_of(shape, rng) * rng.randf_range(0.9, 1.3), finish, 
					rng.randi() % 32, rng, 0.8):
				thrown_n += 1
	return thrown_n


static func _size_of(shape: int, rng: RandomNumberGenerator) -> float:
	match shape:
		Shape.PANEL:
			return rng.randf_range(0.5, 1.15)
		Shape.STRIP:
			return rng.randf_range(0.55, 1.1)
		Shape.LUMP:
			return rng.randf_range(0.45, 1.4)
		Shape.GRAVEL:
			return rng.randf_range(0.5, 1.6)
		Shape.BOARD:
			return rng.randf_range(0.7, 1.3)
		Shape.FRAME:
			return rng.randf_range(0.75, 1.2)
		Shape.REBAR:
			return rng.randf_range(0.7, 1.4)
		Shape.GLASS:
			return rng.randf_range(0.4, 1.25)
	return rng.randf_range(0.6, 1.2)







static func kit() -> ArrayMesh:
	if _kit != null:
		return _kit
	var b: = KitBuilder.new()
	var rng: = RandomNumberGenerator.new()
	rng.seed = 14595093
	_rest_h.resize(Shape.size())


	b.shape = Shape.PANEL
	var poly: = b.blob(rng, 7, 0.4, 0.3)
	b.slab(poly, -0.12, 0.12, PanelMesh.K_FACADE, PanelMesh.K_PLASTER, PanelMesh.K_BREAK)
	b.bars_out(rng, poly, 2, 0.0, 0.25, 0.5)

	b.shape = Shape.STRIP
	var strip: = PackedVector2Array([Vector2(-0.45, -0.12), Vector2(-0.1, -0.17), Vector2(0.4, -0.13), 
		Vector2(0.47, 0.02), Vector2(0.36, 0.14), Vector2(0.05, 0.11), Vector2(-0.25, 0.16), 
		Vector2(-0.5, 0.05)])
	b.slab(strip, -0.1, 0.1, PanelMesh.K_FACADE, PanelMesh.K_PLASTER, PanelMesh.K_BREAK)
	b.bars_out(rng, strip, 1, 0.0, 0.25, 0.45)

	b.shape = Shape.LUMP
	b.rock(rng, Vector3(0.36, 0.25, 0.31), 0.3, 20)

	b.shape = Shape.GRAVEL
	b.rock(rng, Vector3(0.14, 0.09, 0.12), 0.32, 8)

	b.shape = Shape.BOARD
	var board: = PackedVector2Array([Vector2(-0.52, -0.06), Vector2(-0.2, -0.065), Vector2(0.47, -0.06), 
		Vector2(0.56, -0.02), Vector2(0.49, 0.0), Vector2(0.6, 0.03), Vector2(0.45, 0.065), 
		Vector2(-0.4, 0.06), Vector2(-0.47, 0.03), Vector2(-0.58, 0.01), Vector2(-0.49, -0.02)])
	b.slab(board, -0.018, 0.018, 13, 13, 13)


	b.shape = Shape.FRAME
	b.obox(Vector3(0.0, 0.0, -0.25), Vector3(0.45, 0.0, 0.0), Vector3(0, 0.03, 0), Vector3(0, 0, 0.03), 
		PanelMesh.K_JOINERY)
	b.obox(Vector3(-0.42, 0.0, 0.05), Vector3(0.0, 0.0, 0.3), Vector3(0, 0.03, 0), Vector3(0.03, 0, 0), 
		PanelMesh.K_JOINERY)
	b.tri(Vector3(-0.39, 0.0, -0.22), Vector3(0.1, 0.0, -0.22), Vector3(-0.39, 0.0, 0.2), Vector3.UP, 
		PanelMesh.K_GLASS)
	b.tri(Vector3(-0.39, 0.0, -0.22), Vector3(0.1, 0.0, -0.22), Vector3(-0.39, 0.0, 0.2), Vector3.DOWN, 
		PanelMesh.K_GLASS)

	b.shape = Shape.REBAR
	var pts: = [Vector3(-0.5, 0.0, 0.0), Vector3(-0.1, 0.0, 0.06), Vector3(0.2, 0.0, -0.05), 
		Vector3(0.52, 0.0, 0.12)]
	for j in 3:
		b.rod(pts[j], pts[j + 1], 0.0125, PanelMesh.K_STEEL)

	b.shape = Shape.SLAB
	var sp: = b.blob(rng, 7, 0.6, 0.22)
	b.slab(sp, -0.1, 0.1, PanelMesh.K_FLOOR, PanelMesh.K_CEILING, PanelMesh.K_BREAK)
	b.bars_out(rng, sp, 3, 0.0, 0.3, 0.6)


	b.shape = Shape.GLASS
	b.slab(PackedVector2Array([Vector2(-0.11, -0.035), Vector2(0.02, -0.05), Vector2(0.12, 0.012), 
		Vector2(-0.03, 0.06)]), -0.0055, 0.0055, PanelMesh.K_GLASS, PanelMesh.K_GLASS, PanelMesh.K_GLASS)
	_kit = b.commit()
	_rest_h = b.rest_h
	return _kit



class KitBuilder:
	var shape: = 0
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var uv2: = PackedVector2Array()
	var idx: = PackedInt32Array()
	var rest_h: = PackedFloat32Array([0, 0, 0, 0, 0, 0, 0, 0, 0])

	func _put(p: Vector3, nn: Vector3, kind: int) -> void :
		v.append(p)
		n.append(nn)

		var ax: = absf(nn.x)
		var ay: = absf(nn.y)
		var az: = absf(nn.z)
		if ay >= ax and ay >= az:
			uv.append(Vector2(p.x, p.z) + Vector2(3.1, 1.7) * float(shape))
		elif ax >= az:
			uv.append(Vector2(p.z, p.y) + Vector2(1.3, 2.9) * float(shape))
		else:
			uv.append(Vector2(p.x, p.y) + Vector2(2.3, 0.7) * float(shape))
		uv2.append(Vector2(float(kind), float(shape)))


		if shape < rest_h.size() and (kind != PanelMesh.K_STEEL or shape == BlockDebris.Shape.REBAR):
			rest_h[shape] = maxf(rest_h[shape], - p.y)



	func tri(a: Vector3, b: Vector3, c: Vector3, nn: Vector3, kind: int) -> void :
		var base: = v.size()
		_put(a, nn, kind)
		_put(b, nn, kind)
		_put(c, nn, kind)
		if (b - a).cross(c - a).dot(nn) > 0.0:
			idx.append_array([base, base + 2, base + 1])
		else:
			idx.append_array([base, base + 1, base + 2])

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, nn: Vector3, kind: int) -> void :
		tri(a, b, c, nn, kind)
		tri(a, c, d, nn, kind)



	func blob(rng: RandomNumberGenerator, count: int, r: float, jag: float) -> PackedVector2Array:
		var out: = PackedVector2Array()
		var a0: = rng.randf() * TAU
		for i in count:
			var a: = a0 + TAU * (float(i) + rng.randf_range(-0.25, 0.25)) / float(count)
			var rr: = r * rng.randf_range(1.0 - jag, 1.0 + jag * 0.5)
			out.append(Vector2(cos(a), sin(a)) * rr * Vector2(1.0, 0.8))
		return out



	func slab(poly: PackedVector2Array, y0: float, y1: float, top: int, bot: int, edge: int) -> void :
		var c: = Vector2.ZERO
		for p in poly:
			c += p
		c /= float(poly.size())
		var m: = poly.size()
		for i in m:
			var a: = poly[i]
			var b: = poly[(i + 1) % m]
			tri(Vector3(c.x, y1, c.y), Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3.UP, top)
			tri(Vector3(c.x, y0, c.y), Vector3(b.x, y0, b.y), Vector3(a.x, y0, a.y), Vector3.DOWN, bot)
			var e: = b - a
			var nn: = Vector3(e.y, 0.0, - e.x).normalized()
			var mid: = (a + b) * 0.5 - c
			if Vector2(nn.x, nn.z).dot(mid) < 0.0:
				nn = - nn
			quad(Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), 
				nn, edge)




	func lump(rng: RandomNumberGenerator, size: Vector3, jag: float, kind: int, top_kind: int) -> void :
		var h: = size * 0.5
		var c: Array[Vector3] = []
		for i in 8:
			var s: = Vector3(-1.0 if i & 1 == 0 else 1.0, -1.0 if i & 2 == 0 else 1.0, 
				-1.0 if i & 4 == 0 else 1.0)
			c.append(s * h + Vector3(rng.randf_range( - jag, jag) * h.x, rng.randf_range( - jag, jag) * h.y, 
				rng.randf_range( - jag, jag) * h.z))

		var faces: = [[0, 1, 5, 4, Vector3.DOWN], [2, 3, 7, 6, Vector3.UP], [0, 1, 3, 2, Vector3.FORWARD], 
			[4, 5, 7, 6, Vector3.BACK], [0, 2, 6, 4, Vector3.LEFT], [1, 3, 7, 5, Vector3.RIGHT]]
		for f in faces:
			var a: Vector3 = c[f[0]]
			var b: Vector3 = c[f[1]]
			var cc: Vector3 = c[f[2]]
			var d: Vector3 = c[f[3]]
			var want: Vector3 = f[4]
			var kd: = top_kind if want == Vector3.UP else kind
			for t in [[a, b, cc], [a, cc, d]]:
				var nn: Vector3 = (t[1] - t[0]).cross(t[2] - t[0]).normalized()
				if nn.dot(want) < 0.0:
					nn = - nn
				tri(t[0], t[1], t[2], nn, kd)




	func rock(rng: RandomNumberGenerator, size: Vector3, jag: float, faces: int) -> void :
		var pts: Array[Vector3] = []
		var tris: Array = []
		if faces == 8:
			pts = [Vector3.RIGHT, Vector3.LEFT, Vector3.UP, Vector3.DOWN, Vector3.BACK, Vector3.FORWARD]
			tris = [[0, 2, 4], [2, 1, 4], [1, 3, 4], [3, 0, 4], [2, 0, 5], [1, 2, 5], [3, 1, 5], [0, 3, 5]]
		else:
			var g: = (1.0 + sqrt(5.0)) * 0.5
			for a in [-1.0, 1.0]:
				for b2 in [ - g, g]:
					pts.append(Vector3(0.0, a, b2).normalized())
					pts.append(Vector3(a, b2, 0.0).normalized())
					pts.append(Vector3(b2, 0.0, a).normalized())

			var side: = 0.0
			for i in pts.size():
				for j in range(i + 1, pts.size()):
					var d: = pts[i].distance_to(pts[j])
					side = d if side == 0.0 else minf(side, d)
			for i in pts.size():
				for j in range(i + 1, pts.size()):
					for k in range(j + 1, pts.size()):
						if absf(pts[i].distance_to(pts[j]) - side) < 0.01\
						and absf(pts[j].distance_to(pts[k]) - side) < 0.01\
						and absf(pts[i].distance_to(pts[k]) - side) < 0.01:
							tris.append([i, j, k])
		var h: = size * 0.5
		var c: Array[Vector3] = []
		for p in pts:
			c.append(Vector3(p.x * h.x, p.y * h.y, p.z * h.z) * rng.randf_range(1.0 - jag, 1.0 + jag * 0.4))
		for t: Array in tris:
			var a3: Vector3 = c[t[0]]
			var b3: Vector3 = c[t[1]]
			var c3: Vector3 = c[t[2]]
			var nn: = (b3 - a3).cross(c3 - a3).normalized()
			if nn.dot((a3 + b3 + c3) / 3.0) < 0.0:
				nn = - nn
			tri(a3, b3, c3, nn, PanelMesh.K_BREAK)


	func obox(c: Vector3, ax: Vector3, ay: Vector3, az: Vector3, kind: int) -> void :
		for s in [1.0, -1.0]:
			var nn: Vector3 = ay.normalized() * s
			var fc: Vector3 = c + ay * s
			quad(fc - ax - az, fc + ax - az, fc + ax + az, fc - ax + az, nn, kind)
			nn = az.normalized() * s
			fc = c + az * s
			quad(fc - ax - ay, fc + ax - ay, fc + ax + ay, fc - ax + ay, nn, kind)

			nn = ax.normalized() * s
			fc = c + ax * s
			quad(fc - ay - az, fc + ay - az, fc + ay + az, fc - ay + az, nn, 
				13 if kind == PanelMesh.K_JOINERY else kind)


	func rod(a: Vector3, b: Vector3, r: float, kind: int) -> void :
		var ax: = (b - a) * 0.5
		var side: = ax.cross(Vector3.UP)
		if side.length_squared() < 1e-06:
			side = ax.cross(Vector3.RIGHT)
		side = side.normalized() * r
		var up: = side.cross(ax).normalized() * r
		obox((a + b) * 0.5, ax, up, side, kind)



	func bars_out(rng: RandomNumberGenerator, poly: PackedVector2Array, count: int, y: float, 
			lo: float, hi: float) -> void :
		var m: = poly.size()
		for _i in count:
			var e: = rng.randi() % m
			var a: = poly[e]
			var b: = poly[(e + 1) % m]
			var at: = a.lerp(b, rng.randf_range(0.25, 0.75))
			var out2: = at.normalized()
			var len: = rng.randf_range(lo, hi)
			var p0: = Vector3(at.x, y, at.y) - Vector3(out2.x, 0.0, out2.y) * 0.08
			var p1: = p0 + Vector3(out2.x, 0.0, out2.y) * len * 0.55 + Vector3(0, rng.randf_range(-0.04, 0.06), 0)
			var p2: = p1 + Vector3(out2.x + rng.randf_range(-0.4, 0.4), 0.0, out2.y + rng.randf_range(-0.4, 0.4)).normalized()\
			* len * 0.45 + Vector3(0, - rng.randf_range(0.05, 0.2), 0)
			rod(p0, p1, 0.011, PanelMesh.K_STEEL)
			rod(p1, p2, 0.011, PanelMesh.K_STEEL)

	func commit() -> ArrayMesh:
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_TEX_UV2] = uv2
		arr[Mesh.ARRAY_INDEX] = idx
		var m: = ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return m
