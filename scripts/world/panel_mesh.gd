class_name PanelMesh
extends RefCounted




















const K_FACADE: = 0
const K_PLASTER: = 2
const K_FLOOR: = 3
const K_CEILING: = 4
const K_CONCRETE: = 5
const K_JOINERY: = 6
const K_ROOF: = 7
const K_BREAK: = 8
const K_STAIR: = 9
const K_GLASS: = 10
const K_STEEL: = 11
const K_RUBBLE: = 12

const K_SHEET: = 13


const K_HEAP: = 14

const K_STEP: = 15



const BLOCK_TOPS: = preload("res://scripts/world/block_tops.gd")



const ROOM_LOOKS: = preload("res://scripts/world/room_looks.gd")


const ROOM_REAL: = preload("res://scripts/world/room_real.gd")





static var old_stair_look: = UserArgs.args.has("--oldstairlook")




const FRESH: = 0.3
const FRAME_BAR: = 0.06

const PARAPET_COPE: = 0.04
const FRAME_DEPTH: = 0.07

const STEPS: = 8

const LINO: = [Color(0.42, 0.25, 0.18), Color(0.5, 0.33, 0.22), Color(0.36, 0.3, 0.26), 
	Color(0.48, 0.4, 0.3), Color(0.33, 0.22, 0.17), Color(0.55, 0.47, 0.37)]
const FRAME_PAINT: = [Color(0.62, 0.6, 0.56), Color(0.52, 0.5, 0.46), Color(0.35, 0.27, 0.2), 
	Color(0.7, 0.7, 0.68)]

var _v: = PackedVector3Array()
var _n: = PackedVector3Array()
var _uv: = PackedVector2Array()
var _uv2: = PackedVector2Array()
var _c: = PackedColorArray()
var _i: = PackedInt32Array()
var _org: = Vector2.ZERO
var _code_y: = 0.0
var _L: PanelLayout = null

var _open_sky: = false


var _furn: = 0


var _holes: Array = []


func _init(layout: PanelLayout) -> void :
	_L = layout
	_org = layout.rect.position
	_code_y = float((layout.war * 8 + layout.finish) * 65536 + (layout.seed & 65535))


func is_empty() -> bool:
	return _i.is_empty()


func vertex_count() -> int:
	return _v.size()


func commit(mat: Material) -> ArrayMesh:
	if _i.is_empty():
		return null
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = _v
	arr[Mesh.ARRAY_NORMAL] = _n
	arr[Mesh.ARRAY_TEX_UV] = _uv
	arr[Mesh.ARRAY_TEX_UV2] = _uv2
	arr[Mesh.ARRAY_COLOR] = _c
	arr[Mesh.ARRAY_INDEX] = _i
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, mat)
	return m





func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, kind: int, 
		side: = 0, tint: = Color.WHITE, outside: = 0.0) -> void :
	if _open_sky and outside < FRESH:
		outside = FRESH
	var base: = _v.size()


	if kind == K_ROOF and _L != null:
		side = _roof_side()
	var code: = float(kind + 16 * (side | _furn))
	for p in [a, b, c, d]:
		_v.append(p)
		_n.append(n)
		_uv.append(_plane_uv(p, n))
		_uv2.append(Vector2(code, _code_y))
		_c.append(Color(tint.r, tint.g, tint.b, outside))


	var r: = (b - a).cross(c - a)
	if r.dot(n) > 0.0:
		_i.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
	else:
		_i.append_array([base, base + 1, base + 2, base, base + 2, base + 3])






func _roof_side() -> int:
	return (0 if _L.long_x else 1) + (0 if _L.yard_lo else 2) + 4 * _L.sections.size()




func quad_smooth(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, na: Vector3, nb: Vector3, nc: Vector3, 
		nd: Vector3, kind: int, side: = 0, tint: = Color.WHITE, outside: = 0.0) -> void :
	if _open_sky and outside < FRESH:
		outside = FRESH
	var base: = _v.size()
	var code: = float(kind + 16 * side)
	var ns: = [na, nb, nc, nd]
	var i: = 0
	for p in [a, b, c, d]:
		_v.append(p)
		_n.append(ns[i])
		_uv.append(_plane_uv(p, n))
		_uv2.append(Vector2(code, _code_y))
		_c.append(Color(tint.r, tint.g, tint.b, outside))
		i += 1
	var r: = (b - a).cross(c - a)
	if r.dot(n) > 0.0:
		_i.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
	else:
		_i.append_array([base, base + 1, base + 2, base, base + 2, base + 3])




func quad_uv(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, kind: int, side: int, tint: Color, 
		outside: float, uvs: PackedVector2Array) -> void :
	if _open_sky and outside < FRESH:
		outside = FRESH
	var base: = _v.size()
	var code: = float(kind + 16 * side)
	var i: = 0
	for p: Vector3 in [a, b, c, d]:
		_v.append(p)
		_n.append(n)
		_uv.append(uvs[i])
		_uv2.append(Vector2(code, _code_y))
		_c.append(Color(tint.r, tint.g, tint.b, outside))
		i += 1
	var r: = (b - a).cross(c - a)
	if r.dot(n) > 0.0:
		_i.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
	else:
		_i.append_array([base, base + 1, base + 2, base, base + 2, base + 3])




func quad_tinted(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, kind: int, 
		side: int, tints: Array[Color], outside: = 0.0) -> void :
	var base: = _v.size()
	if kind == K_ROOF and _L != null:
		side = _roof_side()
	var code: = float(kind + 16 * side)
	var i: = 0
	for p in [a, b, c, d]:
		_v.append(p)
		_n.append(n)
		_uv.append(_plane_uv(p, n))
		_uv2.append(Vector2(code, _code_y))
		var t: Color = tints[i]
		_c.append(Color(t.r, t.g, t.b, outside))
		i += 1
	var r: = (b - a).cross(c - a)
	if r.dot(n) > 0.0:
		_i.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
	else:
		_i.append_array([base, base + 1, base + 2, base, base + 2, base + 3])



func tri_tinted(a: Vector3, b: Vector3, c: Vector3, n: Vector3, kind: int, side: int, 
		tints: Array[Color], outside: = 0.0) -> void :
	if _open_sky and outside < FRESH:
		outside = FRESH
	var base: = _v.size()
	if kind == K_ROOF and _L != null:
		side = _roof_side()
	var code: = float(kind + 16 * side)
	var i: = 0
	for p in [a, b, c]:
		_v.append(p)
		_n.append(n)
		_uv.append(_plane_uv(p, n))
		_uv2.append(Vector2(code, _code_y))
		var t: Color = tints[i]
		_c.append(Color(t.r, t.g, t.b, outside))
		i += 1
	if (b - a).cross(c - a).dot(n) > 0.0:
		_i.append_array([base, base + 2, base + 1])
	else:
		_i.append_array([base, base + 1, base + 2])




func face(lo: Vector3, hi: Vector3, axis: int, sgn: int, kind: int, side: = 0, 
		tint: = Color.WHITE, outside: = 0.0) -> void :
	var a1: = (axis + 1) % 3
	var a2: = (axis + 2) % 3
	var at: float = hi[axis] if sgn > 0 else lo[axis]
	var p0: = Vector3()
	var p1: = Vector3()
	var p2: = Vector3()
	var p3: = Vector3()
	p0[axis] = at
	p1[axis] = at
	p2[axis] = at
	p3[axis] = at
	p0[a1] = lo[a1]
	p0[a2] = lo[a2]
	p1[a1] = hi[a1]
	p1[a2] = lo[a2]
	p2[a1] = hi[a1]
	p2[a2] = hi[a2]
	p3[a1] = lo[a1]
	p3[a2] = hi[a2]
	var n: = Vector3()
	n[axis] = float(sgn)
	quad(p0, p1, p2, p3, n, kind, side, tint, outside)



func face_to(lo: Vector3, hi: Vector3, d: Vector3, kind: int, side: = 0, 
		tint: = Color.WHITE, outside: = 0.0) -> void :
	var ax: = axis_of(d)
	face(lo, hi, ax.x, ax.y, kind, side, tint, outside)




func solid(lo: Vector3, hi: Vector3, kind: int, tint: = Color.WHITE, outside: = 0.0, 
		mask: = 63, side: = 0) -> void :
	if mask & 1:
		face(lo, hi, 0, 1, kind, side, tint, outside)
	if mask & 2:
		face(lo, hi, 0, -1, kind, side, tint, outside)
	if mask & 4:
		face(lo, hi, 1, 1, kind, side, tint, outside)
	if mask & 8:
		face(lo, hi, 1, -1, kind, side, tint, outside)
	if mask & 16:
		face(lo, hi, 2, 1, kind, side, tint, outside)
	if mask & 32:
		face(lo, hi, 2, -1, kind, side, tint, outside)


static func axis_of(d: Vector3) -> Vector2i:
	if absf(d.x) >= absf(d.y) and absf(d.x) >= absf(d.z):
		return Vector2i(0, 1 if d.x > 0.0 else -1)
	if absf(d.y) >= absf(d.z):
		return Vector2i(1, 1 if d.y > 0.0 else -1)
	return Vector2i(2, 1 if d.z > 0.0 else -1)





func _plane_uv(p: Vector3, n: Vector3) -> Vector2:
	var ax: = absf(n.x)
	var ay: = absf(n.y)
	var az: = absf(n.z)
	if ay >= ax and ay >= az:
		return Vector2(p.x - _org.x, p.z - _org.y)
	if ax >= az:
		return Vector2(p.z - _org.y, p.y)
	return Vector2(p.x - _org.x, p.y)



func local_box(u0: float, v0: float, u1: float, v1: float, y0: float, y1: float) -> AABB:
	var a: = _L.to_world(u0, v0, y0)
	var b: = _L.to_world(u1, v1, y1)
	var lo: = Vector3(minf(a.x, b.x), minf(y0, y1), minf(a.z, b.z))
	var hi: = Vector3(maxf(a.x, b.x), maxf(y0, y1), maxf(a.z, b.z))
	return AABB(lo, hi - lo)


func box_face(bx: AABB, d: Vector3, kind: int, side: = 0, tint: = Color.WHITE, 
		outside: = 0.0) -> void :
	face_to(bx.position, bx.end, d, kind, side, tint, outside)








func draw_storey(B, s: int, k: int) -> void :
	begin_storey(B, s, k)
	while not step_storey():
		pass







var _st_b = null
var _st_s: = 0
var _st_k: = 0
var _st_pieces: Array = []
var _st_i: = 0
var _st_part: = 0


func begin_storey(B, s: int, k: int) -> void :


	_open_sky = k == _L.storeys - 1 and not B.roof_alive(s)
	_holes = PanelTear.holes_near(B, s, k)
	_st_b = B
	_st_s = s
	_st_k = k
	_st_pieces = B.chunk_pieces(s, k)
	_st_i = 0
	_st_part = 0


func step_storey() -> bool:
	var B = _st_b
	var s: = _st_s
	var k: = _st_k
	if _st_i < _st_pieces.size():
		var p: PanelPiece = _st_pieces[_st_i]
		_st_i += 1
		if p.alive:
			_piece(B, p)
		else:


			PanelTear.dead_piece(self, B, p, _holes)
		return false
	match _st_part:
		0:
			_joinery(B, s, k)
		1:
			_slab(B, s, k)
		2:
			if k < _L.storeys:
				_stairs(B, s, k)
		3:
			if k > 0:
				_balconies(B, s, k)
			else:
				_entrance(B, s)
		4:
			_furn = ROOM_REAL.FURN
			_dressing(B, s, k)
			_furn = 0
		5:

			if k == _L.storeys - 1:
				PanelTear.under_roof_holes(self, B, s, k)
		6:

			PanelRuin.ledges(self, B, s, k)
		7:

			PanelRuin.debris(self, B, s, k)
	_st_part += 1
	if _st_part <= 7:
		return false
	_open_sky = false
	_st_b = null
	return true


func _piece(B, p: PanelPiece) -> void :
	var w: PanelLayout.Wall = _L.walls[p.wall]
	var lo: = p.aabb.position
	var hi: = p.aabb.end
	var along_u: = w.along_u()
	var broad: = _L.v_dir() if along_u else _L.u_dir()
	var ends: = _L.u_dir() if along_u else _L.v_dir()
	var out_dir: = _outward(w)
	var k: = p.k


	var reach: = _L.end_reach(p.wall)
	var run_ax: = axis_of(_L.to_world(w.b.x, w.b.y) - _L.to_world(w.a.x, w.a.y))
	if p.t0 <= 0.01 and reach.x != 0.0:
		if run_ax.y > 0:
			lo[run_ax.x] -= reach.x
		else:
			hi[run_ax.x] += reach.x
	if p.t1 >= w.length() - 0.01 and reach.y != 0.0:
		if run_ax.y > 0:
			hi[run_ax.x] += reach.y
		else:
			lo[run_ax.x] -= reach.y

	for sgn in [1.0, -1.0]:
		var d: Vector3 = broad * sgn
		if w.exterior and d.dot(out_dir) > 0.5:

			PanelTear.facade(self, lo, hi, d, w.side, _holes)
			continue
		var room: = _room_toward(p, d)


		var bare: bool = room.x >= 0 and room.x != p.section\
		and B.section_open(p.section, signf(float(room.x - p.section)), k)
		var tint: = _room_tint(B, room, k)

		if not _holes.is_empty():
			tint = _charred(tint, (lo + hi) * 0.5)
		var ik: = _inner_kind(room)
		face_to(lo, hi, d, ik, _wall_look(B, room, k) if ik == K_PLASTER or ROOM_REAL.on() else 0, tint, FRESH if bare else 0.0)

	for sgn in [1.0, -1.0]:
		var d: Vector3 = ends * sgn
		var t_end: float = p.t1 if _along_sign(w, d) > 0.0 else p.t0
		if t_end <= 0.01 or t_end >= w.length() - 0.01:

			if not B.end_open(p, d):


				if (reach.y if t_end > 0.01 else reach.x) > 0.0:
					var gable: = PanelLayout.Side.GABLE_LO if d.dot(_L.u_dir()) < 0.0\
					else PanelLayout.Side.GABLE_HI
					face_to(lo, hi, d, K_FACADE, gable, Color.WHITE, 1.0)
				continue
			face_to(lo, hi, d, K_BREAK, 0, Color.WHITE, FRESH if w.exterior else 0.0)
			continue
		var against = B.neighbour_along(p, d)
		if against != null and (against as PanelPiece).alive:
			continue
		if against == null:

			var kind: = K_CONCRETE if w.exterior else _inner_kind(_room_toward(p, broad))
			var tint: = Color.WHITE if w.exterior else _room_tint(B, _room_toward(p, broad), k)
			var rl: = _wall_look(B, _room_toward(p, broad), k) if kind == K_PLASTER or (kind == K_STAIR and ROOM_REAL.on()) else 0
			face_to(lo, hi, d, kind, rl, tint, 1.0 if w.exterior else 0.0)
		else:
			face_to(lo, hi, d, K_BREAK, 0, Color.WHITE, FRESH if w.exterior else 0.0)

	match p.role:
		PanelPiece.Role.SILL:
			_sill_top(B, p, w, out_dir)
		PanelPiece.Role.HEAD, PanelPiece.Role.LINTEL:
			var tint: = Color.WHITE
			var kind: = K_CONCRETE
			if not w.exterior:
				var room: = _room_toward(p, broad)
				kind = _inner_kind(room)
				tint = _room_tint(B, room, k)
			face_to(lo, hi, Vector3.DOWN, kind, 0, tint, 0.0)
			if B.top_open(p):
				_broken_top(B, p, w, lo, hi, out_dir)
		_:
			if B.top_open(p):
				_broken_top(B, p, w, lo, hi, out_dir)
			if B.bottom_open(p):
				face_to(lo, hi, Vector3.DOWN, K_BREAK, 0, Color.WHITE, 0.0)





func _broken_top(B, p: PanelPiece, w: PanelLayout.Wall, lo: Vector3, hi: Vector3, 
		out_dir: Vector3) -> void :
	var tlo: = lo
	var thi: = hi
	if not FaceFix.old and w.exterior and p.k + 1 < _L.storeys and B.slab_alive(p.section, p.k + 1)\
	and absf(hi.y - _L.floor_y(p.k + 1)) < 0.01:
		var ax: = axis_of(out_dir)
		var mid: = (lo[ax.x] + hi[ax.x]) * 0.5
		if ax.y > 0:
			tlo[ax.x] = mid
		else:
			thi[ax.x] = mid
	face_to(tlo, thi, Vector3.UP, K_BREAK, 0, Color.WHITE, FRESH)




func _sill_top(B, p: PanelPiece, w: PanelLayout.Wall, out_dir: Vector3) -> void :
	var lo: = p.aabb.position
	var hi: = p.aabb.end
	var mid: = (lo + hi) * 0.5
	var olo: = lo
	var ohi: = hi
	var ilo: = lo
	var ihi: = hi
	var ax: = axis_of(out_dir)
	if ax.y > 0:
		olo[ax.x] = mid[ax.x]
		ihi[ax.x] = mid[ax.x]
	else:
		ohi[ax.x] = mid[ax.x]
		ilo[ax.x] = mid[ax.x]
	if w.exterior:
		face_to(olo, ohi, Vector3.UP, K_CONCRETE, 0, Color.WHITE, 1.0)
		face_to(ilo, ihi, Vector3.UP, K_PLASTER, 0, Color(0.78, 0.77, 0.74), 0.0)
	else:
		face_to(lo, hi, Vector3.UP, K_CONCRETE, 0, Color.WHITE, 0.0)



func _along_sign(w: PanelLayout.Wall, d: Vector3) -> float:
	var run: = _L.to_world(w.b.x, w.b.y) - _L.to_world(w.a.x, w.a.y)
	return 1.0 if run.dot(d) > 0.0 else -1.0


func _outward(w: PanelLayout.Wall) -> Vector3:
	match w.side:
		PanelLayout.Side.YARD:
			return - _L.v_dir()
		PanelLayout.Side.STREET:
			return _L.v_dir()
		PanelLayout.Side.GABLE_LO:
			return - _L.u_dir()
		PanelLayout.Side.GABLE_HI:
			return _L.u_dir()
	return Vector3.ZERO



func _room_toward(p: PanelPiece, d: Vector3) -> Vector2i:
	var c: = p.aabb.get_center() + d * 0.45
	return _L.room_at_local(_L.to_local(c))



func _charred(c: Color, at: Vector3) -> Color:
	var k: = 1.0 - PanelTear.CHAR_DIM * PanelTear.char_at(at, _holes)
	return Color(c.r * k, c.g * k, c.b * k, c.a)


func _inner_kind(room: Vector2i) -> int:

	return K_STAIR if room.y == PanelLayout.Room.STAIR or room.y == PanelLayout.Room.HALL else K_PLASTER


func _room_tint(B, room: Vector2i, k: int) -> Color:
	if room.x < 0:
		return Color(0.7, 0.69, 0.66)
	var sec: = _L.sections[room.x]
	var kk: = clampi(k, 0, _L.storeys - 1)
	var c: Color = sec.tint[kk * PanelLayout.ROOMS + room.y]
	if B.room_burnt(room.x, kk, room.y):
		c = c * 0.22
		c.a = 1.0
	return c





func _wall_look(B, room: Vector2i, k: int) -> int:
	if room.x < 0:
		return 0
	if ROOM_REAL.on():
		var kr: = clampi(k, 0, _L.storeys - 1)
		return ROOM_REAL.wall_side(_L, B.style, room.x, kr, room.y, B.room_burnt(room.x, kr, room.y))
	if not ROOM_LOOKS.on():
		return 0
	return ROOM_LOOKS.wall_look(_L, B.style, room.x, clampi(k, 0, _L.storeys - 1), room.y)


func _floor_look(B, s: int, k: int, room: int) -> int:
	if ROOM_REAL.on():
		return ROOM_REAL.floor_side(_L, B.style, s, k, room, B.room_burnt(s, mini(k, _L.storeys - 1), room))
	if not ROOM_LOOKS.on():
		return 0
	return ROOM_LOOKS.floor_look(_L, B.style, s, k, room)



func _veneer() -> int:
	return ROOM_LOOKS.VENEER if ROOM_LOOKS.on() and not ROOM_REAL.on() else 0


func _cloth() -> int:
	return ROOM_LOOKS.FABRIC if ROOM_LOOKS.on() and not ROOM_REAL.on() else 0






func _joinery(B, s: int, k: int) -> void :
	for wi in _L.walls.size():
		var w: PanelLayout.Wall = _L.walls[wi]
		if w.section != s or not w.exterior:
			continue
		var out_dir: = _outward(w)
		for o: Dictionary in _L.openings(w, k):
			var hole: int = o.hole
			var burnt: = _L.is_burnt(w, int(o.i), k)
			var paint: Color = FRAME_PAINT[(_L.seed + wi * 7 + k * 3 + int(o.i)) % FRAME_PAINT.size()]
			if burnt:
				paint = Color(0.09, 0.08, 0.075)
			if not B.opening_framed(wi, k, int(o.i)):

				if hole != PanelLayout.Hole.ENTRANCE:
					PanelTear.broken_frame(self, B, wi, w, o, k, paint)
				continue
			if hole == PanelLayout.Hole.ENTRANCE:
				continue
			var glass: = _L.has_glass(w, int(o.i), k)

			if glass and not _holes.is_empty():
				var run0: = _L.to_world(w.a.x, w.a.y)
				var at: = run0 + (_L.to_world(w.b.x, w.b.y) - run0).normalized() * float(o.at)
				at.y = _L.floor_y(k) + (float(o.lo) + float(o.hi)) * 0.5
				glass = PanelTear.glass_survives(at, out_dir, _holes)
			var y0: float = _L.floor_y(k) + float(o.lo)
			var y1: float = _L.floor_y(k) + float(o.hi)
			var t0: float = float(o.at) - float(o.w) * 0.5
			var t1: float = float(o.at) + float(o.w) * 0.5
			var mull: float = lerpf(t0, t1, 0.58)
			var tran: float = lerpf(y0, y1, 0.7) if hole != PanelLayout.Hole.BALCONY else y1 - 0.45



			var sill: = hole != PanelLayout.Hole.BALCONY
			var fb: = 0.0 if FaceFix.old else FRAME_BAR
			_bar(w, t0, t0 + FRAME_BAR, y0, y1, out_dir, paint)
			_bar(w, t1 - FRAME_BAR, t1, y0, y1, out_dir, paint)
			_bar(w, t0 + fb, t1 - fb, y1 - FRAME_BAR, y1, out_dir, paint)
			if sill:
				_bar(w, t0 + fb, t1 - fb, y0, y0 + FRAME_BAR, out_dir, paint)
			if not burnt:
				_bar(w, mull - 0.025, mull + 0.025, y0 + (fb if sill else 0.0), 
					y1 - fb, out_dir, paint)
				_bar(w, t0 + fb, mull - (0.0 if FaceFix.old else 0.025), tran - 0.025, tran + 0.025, 
					out_dir, paint)
			if glass:
				_pane(w, t0 + FRAME_BAR, t1 - FRAME_BAR, y0 + FRAME_BAR, y1 - FRAME_BAR, out_dir)
			if hole == PanelLayout.Hole.WINDOW:
				_radiator(w, float(o.at), k, burnt, out_dir)




func _bar(w: PanelLayout.Wall, t0: float, t1: float, y0: float, y1: float, 
		out_dir: Vector3, paint: Color) -> void :
	var bx: = _wall_box(w, t0, t1, y0, y1, FRAME_DEPTH, 0.0)
	box_face(bx, out_dir, K_JOINERY, 0, paint, 1.0)
	box_face(bx, - out_dir, K_JOINERY, 0, paint, 0.0)


func _pane(w: PanelLayout.Wall, t0: float, t1: float, y0: float, y1: float, 
		out_dir: Vector3) -> void :
	var bx: = _wall_box(w, t0, t1, y0, y1, 0.004, 0.0)
	box_face(bx, out_dir, K_GLASS, 0, Color.WHITE, 0.0)
	box_face(bx, - out_dir, K_GLASS, 0, Color.WHITE, 0.0)



func _radiator(w: PanelLayout.Wall, at: float, k: int, burnt: bool, out_dir: Vector3) -> void :
	var y0: = _L.floor_y(k) + 0.14
	var inset: = w.t * 0.5 + 0.05
	var bx: = _wall_box(w, at - 0.42, at + 0.42, y0, y0 + 0.5, 0.09, - (inset + 0.045))
	var c: = Color(0.62, 0.62, 0.6) if not burnt else Color(0.2, 0.18, 0.17)
	_furn = ROOM_REAL.FURN
	box_face(bx, - out_dir, K_STEEL, 0, c, 0.0)
	box_face(bx, Vector3.UP, K_STEEL, 0, c, 0.0)
	_furn = 0





func _wall_box(w: PanelLayout.Wall, t0: float, t1: float, y0: float, y1: float, 
		depth: float, off: float) -> AABB:
	var out_l: = Vector2.ZERO
	if w.along_u():
		out_l = Vector2(0.0, -1.0 if w.side == PanelLayout.Side.YARD else 1.0)
		if not w.exterior:
			out_l = Vector2(0.0, 1.0)
		var vv: = w.a.y + out_l.y * off
		return local_box(w.a.x + t0, vv - depth * 0.5, w.a.x + t1, vv + depth * 0.5, y0, y1)
	out_l = Vector2(-1.0 if w.side == PanelLayout.Side.GABLE_LO else 1.0, 0.0)
	var uu: = w.a.x + out_l.x * off
	return local_box(uu - depth * 0.5, w.a.y + t0, uu + depth * 0.5, w.a.y + t1, y0, y1)







func _slab(B, s: int, k: int) -> void :
	if not B.slab_alive(s, k):
		return
	var sec: = _L.sections[s]
	var y: = _L.floor_y(k)
	var g: = _L.stair_geometry(s)
	var grey: = Color(0.85, 0.83, 0.8)
	for room in PanelLayout.ROOMS:
		var r: = _L.room_rect(s, room)
		var stair: = room == PanelLayout.Room.STAIR
		var hall: = room == PanelLayout.Room.HALL
		var lino: Color = LINO[(_L.seed + s * 13 + k * 5 + room * 3) % LINO.size()]
		if hall:
			lino = Color(0.4, 0.33, 0.27) if (s + k) % 3 != 0 else Color(0.47, 0.44, 0.4)
		if B.room_burnt(s, mini(k, _L.storeys - 1), room):
			lino = lino * 0.35
			lino.a = 1.0
		if k == 0:
			var fb: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, 0.0, 0.025)
			box_face(fb, Vector3.UP, K_CONCRETE if stair else K_FLOOR, 0 if stair else _floor_look(B, s, k, room), 
				grey if stair else lino, 0.0)
			continue
		if stair:

			var land: = local_box(r.position.x, PanelLayout.LANDING_V, r.end.x, r.end.y, 
				y - PanelLayout.SLAB_T, y)
			box_face(land, Vector3.UP, K_CONCRETE, 0, grey, 0.0)
			box_face(land, Vector3.DOWN, K_CONCRETE, 0, Color(0.9, 0.9, 0.88), 0.0)
			box_face(land, - _L.v_dir(), K_CONCRETE, 0, Color.WHITE, 0.0)
			continue
		var bx: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y - PanelLayout.SLAB_T, y)
		var ceil_c: = Color.WHITE
		if not _holes.is_empty():
			lino = _charred(lino, bx.get_center())
			ceil_c = _charred(ceil_c, bx.get_center())
		box_face(bx, Vector3.UP, K_FLOOR, _floor_look(B, s, k, room), lino, 0.0)
		box_face(bx, Vector3.DOWN, K_CEILING, 0, ceil_c, 0.0)

	if k > 0:
		for sgn in [1.0, -1.0]:


			if B.section_open(s, sgn, k):
				var u: float = sec.u1 if sgn > 0.0 else sec.u0
				var eb: = local_box(u - 0.01, 0.0, u + 0.01, PanelLayout.DEPTH, 
					y - PanelLayout.SLAB_T, y)
				box_face(eb, _L.u_dir() * sgn, K_BREAK, 0, Color.WHITE, FRESH)
				_stubs(s, k, u, sgn, y)




func _stubs(s: int, k: int, u: float, sgn: float, y: float) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = _L.seed * 59 + s * 7 + k * 13 + (1 if sgn > 0.0 else 0)
	var n: = rng.randi_range(2, 4)
	var out: = _L.u_dir() * sgn
	var axis: = _L.v_dir()
	for i in n:
		var v0: = rng.randf_range(0.3, PanelLayout.DEPTH - 2.6)
		var wv: = rng.randf_range(1.2, 2.8)
		var reach: = rng.randf_range(0.35, 1.2)
		var sag: = deg_to_rad(rng.randf_range(4.0, 38.0))


		var hinge: = _L.to_world(u, v0 + wv * 0.5, y - PanelLayout.SLAB_T * 0.5)
		var turn: = out.cross(Vector3.UP).normalized()
		var along: = (out * cos(sag) - Vector3.UP * sin(sag)).normalized()
		var c: = hinge + along * (reach * 0.5)
		_turned(c, along, turn, Vector3(reach, PanelLayout.SLAB_T, wv), K_CONCRETE, Color(0.8, 0.79, 0.76))
		var tip: = hinge + along * reach
		for j in 3:
			var o: = turn * (float(j) - 1.0) * wv * 0.3
			var a0: = tip + o
			var a1: = a0 + along * rng.randf_range(0.2, 0.6) + Vector3(0, - rng.randf_range(0.2, 0.7), 0)
			var rn: = (a1 - a0).cross(turn).normalized()
			quad(a0, a1, a1 + Vector3(0, 0.025, 0), a0 + Vector3(0, 0.025, 0), rn, K_STEEL, 0, 
				Color(0.32, 0.2, 0.13), FRESH)




func _turned(c: Vector3, along: Vector3, side: Vector3, size: Vector3, kind: int, tint: Color) -> void :
	var ax: = along.normalized()
	var az: = side.normalized()
	var ay: = az.cross(ax).normalized()
	if ay.y < 0.0:
		ay = - ay
	var hx: = ax * size.x * 0.5
	var hy: = ay * size.y * 0.5
	var hz: = az * size.z * 0.5
	var faces: = [[hy, hx, hz, kind], [ - hy, hx, hz, kind], [hx, hy, hz, K_BREAK], [ - hx, hy, hz, K_BREAK], 
		[hz, hx, hy, K_BREAK], [ - hz, hx, hy, K_BREAK]]
	for f in faces:
		var n: Vector3 = f[0]
		var e1: Vector3 = f[1]
		var e2: Vector3 = f[2]
		var fc: = c + n
		quad(fc - e1 - e2, fc + e1 - e2, fc + e1 + e2, fc - e1 + e2, n.normalized(), int(f[3]), 0, 
			tint, FRESH)







func _stairs(B, s: int, k: int) -> void :
	if not B.stair_alive(s, k):
		return
	var g: = _L.stair_geometry(s)
	var y0: = _L.floor_y(k)
	var yh: = y0 + PanelLayout.STOREY_H * 0.5
	var y1: = _L.floor_y(k + 1)
	var grey: = Color(0.8, 0.79, 0.76)
	if old_stair_look:
		_flight(g.a.x, g.a.y, PanelLayout.LANDING_V, PanelLayout.HALF_V, y0, yh, grey)
		_flight(g.b.x, g.b.y, PanelLayout.HALF_V, PanelLayout.LANDING_V, yh, y1, grey)
	else:

		var rng: = RandomNumberGenerator.new()
		rng.seed = _L.seed * 977 + s * 131 + k * 17 + 3
		var tone: = _step_tone(B, s, k, g)
		_steps(g.a.x, g.a.y, PanelLayout.LANDING_V, PanelLayout.HALF_V, y0, yh, g.a.y, rng, tone)
		_steps(g.b.x, g.b.y, PanelLayout.HALF_V, PanelLayout.LANDING_V, yh, y1, g.b.x, rng, tone)
	var hl: Rect2 = g.half
	var hb: = local_box(hl.position.x, hl.position.y, hl.end.x, hl.end.y, yh - 0.18, yh)
	box_face(hb, Vector3.UP, K_CONCRETE, 0, grey, 0.0)
	box_face(hb, Vector3.DOWN, K_CONCRETE, 0, Color(0.88, 0.88, 0.86), 0.0)
	box_face(hb, _L.v_dir(), K_CONCRETE, 0, grey, 0.0)

	var um: float = (g.a.y + g.b.x) * 0.5
	_rail(um, PanelLayout.LANDING_V, PanelLayout.HALF_V, y0, yh, y1)


func _flight(ua: float, ub: float, va: float, vb: float, ya: float, yb: float, 
		tint: Color) -> void :
	var dv: = (vb - va) / float(STEPS)
	var dy: = (yb - ya) / float(STEPS)
	var climb: = _L.v_dir() * signf(vb - va)
	for i in STEPS:
		var v_lo: = va + dv * float(i)
		var v_hi: = va + dv * float(i + 1)
		var top: = ya + dy * float(i + 1)

		var t0: = _L.to_world(ua, v_lo, top)
		var t1: = _L.to_world(ub, v_lo, top)
		var t2: = _L.to_world(ub, v_hi, top)
		var t3: = _L.to_world(ua, v_hi, top)
		quad(t0, t1, t2, t3, Vector3.UP, K_CONCRETE, 0, tint, 0.0)

		var r0: = _L.to_world(ua, v_lo, top - dy)
		var r1: = _L.to_world(ub, v_lo, top - dy)
		quad(r0, r1, t1, t0, - climb, K_CONCRETE, 0, tint * 0.92, 0.0)
	_flight_under(ua, ub, va, vb, ya, yb, tint)






func _steps(ua: float, ub: float, va: float, vb: float, ya: float, yb: float, well_u: float, 
		rng: RandomNumberGenerator, tone: float) -> void :
	var dv: = (vb - va) / float(STEPS)
	var dy: = (yb - ya) / float(STEPS)
	var climb: = _L.v_dir() * signf(vb - va)
	var xa: = absf(ua - well_u)
	var xb: = absf(ub - well_u)
	var uvs: = PackedVector2Array([Vector2(xa, 0.0), Vector2(xb, 0.0), Vector2(xb, 1.0), Vector2(xa, 1.0)])
	var light: = rng.randf() < 0.5
	for i in STEPS:
		var v_lo: = va + dv * float(i)
		var v_hi: = va + dv * float(i + 1)
		var top: = ya + dy * float(i + 1)

		var shade: = 0.5 + (0.5 if light else -0.5) * rng.randf_range(0.3, 1.0)
		light = not light
		var t: = Color(shade, rng.randf(), tone)

		var t0: = _L.to_world(ua, v_lo, top)
		var t1: = _L.to_world(ub, v_lo, top)
		var t2: = _L.to_world(ub, v_hi, top)
		var t3: = _L.to_world(ua, v_hi, top)
		quad_uv(t0, t1, t2, t3, Vector3.UP, K_STEP, 0, t, 0.0, uvs)

		var r0: = _L.to_world(ua, v_lo, top - dy)
		var r1: = _L.to_world(ub, v_lo, top - dy)
		quad_uv(r0, r1, t1, t0, - climb, K_STEP, 1, t, 0.0, uvs)
	_flight_under(ua, ub, va, vb, ya, yb, Color(0.8, 0.79, 0.76))



func _step_tone(B, s: int, k: int, g: Dictionary) -> float:
	var tone: = 1.0
	if B.room_burnt(s, mini(k, _L.storeys - 1), PanelLayout.Room.STAIR):
		tone = 0.35
	if not _holes.is_empty():
		var inner: Vector2 = g.inner
		var c: = _L.to_world((inner.x + inner.y) * 0.5, (PanelLayout.HALF_V + PanelLayout.LANDING_V) * 0.5, 
			_L.floor_y(k) + PanelLayout.STOREY_H * 0.5)
		tone *= 1.0 - PanelTear.CHAR_DIM * PanelTear.char_at(c, _holes)
	return tone



func _flight_under(ua: float, ub: float, va: float, vb: float, ya: float, yb: float, tint: Color) -> void :

	var s0: = _L.to_world(ua, va, ya - 0.16)
	var s1: = _L.to_world(ub, va, ya - 0.16)
	var s2: = _L.to_world(ub, vb, yb - 0.16)
	var s3: = _L.to_world(ua, vb, yb - 0.16)
	var slope: = (s2 - s1).normalized()
	var across: = (s1 - s0).normalized()
	var down: = slope.cross(across)
	if down.y > 0.0:
		down = - down
	quad(s0, s1, s2, s3, down, K_CONCRETE, 0, Color(0.88, 0.88, 0.86), 0.0)

	for side_u in [ua, ub]:
		var n: = _L.u_dir() * (1.0 if side_u == ub else -1.0)
		var a0: = _L.to_world(side_u, va, ya - 0.16)
		var a1: = _L.to_world(side_u, vb, yb - 0.16)
		var a2: = _L.to_world(side_u, vb, yb)
		var a3: = _L.to_world(side_u, va, ya)
		quad(a0, a1, a2, a3, n, K_CONCRETE, 0, tint * 0.95, 0.0)


func _rail(u: float, va: float, vb: float, y0: float, yh: float, y1: float) -> void :
	var c: = Color(0.2, 0.17, 0.15)
	for pair in [[va, vb, y0, yh], [vb, va, yh, y1]]:
		var a: = _L.to_world(u, float(pair[0]), float(pair[2]) + 0.9)
		var b: = _L.to_world(u, float(pair[1]), float(pair[3]) + 0.9)
		var up: = Vector3(0, 0.05, 0)
		var n: = _L.u_dir()
		quad(a, b, b + up, a + up, n, K_STEEL, 0, c, 0.0)
		quad(a, b, b + up, a + up, - n, K_STEEL, 0, c, 0.0)




func _balconies(B, s: int, k: int) -> void :
	var sec: = _L.sections[s]
	if k >= sec.balcony.size():
		return
	for side in 2:
		if not sec.balcony[k][side]:
			continue


		if not B.balcony_alive(s, k, side):
			if B.slab_alive(s, k) and not PanelBalcony.old:
				PanelBalcony.stub(self, B, s, k, side)
			continue
		if PanelSkin.on(B.style) and not PanelBalcony.old:
			PanelBalcony.draw(self, B, s, k, side)
			continue
		var uc: = sec.u0 + (PanelLayout.WINDOW_PITCH * 1.5 if side == 0 else PanelLayout.WINDOW_PITCH * 3.5)
		var v0: = PanelLayout.DEPTH + PanelLayout.FACADE_T * 0.5
		var v1: = v0 + PanelLayout.BALCONY_D
		var y: = _L.floor_y(k)
		var hw: = PanelLayout.BALCONY_W * 0.5
		var slab: = local_box(uc - hw, v0, uc + hw, v1, y - 0.15, y)
		solid(slab.position, slab.end, K_CONCRETE, Color(0.86, 0.85, 0.82), 1.0)
		var dice: = PanelLayout.win_hash(_L.seed ^ 81, 7, s * 2 + side, k)
		var glazed: = dice < _L.glazed_share
		var steel: = (_L.seed % 3) == 0
		var rail_h: = 1.0


		var back: = 0.0 if FaceFix.old else 0.06
		var front: = local_box(uc - hw, v1 - 0.06, uc + hw, v1, y, y + rail_h)
		var ends_lo: = local_box(uc - hw, v0, uc - hw + 0.06, v1 - back, y, y + rail_h)
		var ends_hi: = local_box(uc + hw - 0.06, v0, uc + hw, v1 - back, y, y + rail_h)
		var kind: = K_STEEL if steel else K_CONCRETE
		var tint: = Color(0.42, 0.4, 0.38) if steel else Color(0.8, 0.79, 0.76)
		for bx in [front, ends_lo, ends_hi]:
			solid(bx.position, bx.end, kind, tint, 1.0, 63)
		if glazed:


			var top_y: = y + PanelLayout.STOREY_H - 0.16
			var paint: Color = FRAME_PAINT[(s + k) % FRAME_PAINT.size()]
			for j in 5:
				var uu: = lerpf(uc - hw + 0.03, uc + hw - 0.03, float(j) / 4.0)
				var post: = local_box(uu - 0.03, v1 - 0.05, uu + 0.03, v1 - 0.01, y + rail_h, 
					top_y - (0.0 if FaceFix.old else 0.06))
				solid(post.position, post.end, K_JOINERY, paint, 1.0, 63 & ~ 12)
			var head: = local_box(uc - hw, v1 - 0.06, uc + hw, v1, top_y - 0.06, top_y)
			solid(head.position, head.end, K_JOINERY, paint, 1.0, 63)
			if dice < _L.glazed_share * 0.4:
				var pane: = local_box(uc - hw + 0.06, v1 - 0.032, uc + hw - 0.06, v1 - 0.028, 
					y + rail_h + 0.05, top_y - 0.08)
				box_face(pane, _L.v_dir(), K_GLASS, 0, Color.WHITE, 0.0)
			if k == _L.storeys - 1:
				var roof: = local_box(uc - hw, v0, uc + hw, v1 + 0.05, top_y, top_y + 0.06)
				solid(roof.position, roof.end, K_STEEL, Color(0.35, 0.33, 0.3), 1.0)






func _entrance(B, s: int) -> void :

	if _L.mall:
		_shop_signs(B, s)
	var um: float = _L.entrance_at(s)
	var c: = local_box(um - 1.45, -1.55, um + 1.45, - PanelLayout.FACADE_T * 0.5, 2.48, 2.64)
	solid(c.position, c.end, K_CONCRETE, Color(0.82, 0.81, 0.78), 1.0)
	var st: = local_box(um - 1.3, -1.25, um + 1.3, - PanelLayout.FACADE_T * 0.5, 0.0, 0.12)
	solid(st.position, st.end, K_CONCRETE, Color(0.7, 0.69, 0.66), 1.0, 63 & ~ 8)
	var hall_mid: = (PanelLayout.YARD_V + PanelLayout.HALL_V) * 0.5
	if s == 0:
		var e: = local_box(-1.2, hall_mid - 1.3, - PanelLayout.FACADE_T * 0.5, hall_mid + 1.3, 0.0, 0.12)
		solid(e.position, e.end, K_CONCRETE, Color(0.7, 0.69, 0.66), 1.0, 63 & ~ 8)
	if s == _L.sections.size() - 1:
		var e2: = local_box(_L.length + PanelLayout.FACADE_T * 0.5, hall_mid - 1.3, _L.length + 1.2, 
			hall_mid + 1.3, 0.0, 0.12)
		solid(e2.position, e2.end, K_CONCRETE, Color(0.7, 0.69, 0.66), 1.0, 63 & ~ 8)



const SHOP_PAINT: = [Color(0.62, 0.22, 0.18), Color(0.22, 0.34, 0.52), Color(0.24, 0.45, 0.31), Color(0.74, 0.58, 0.24), 
	Color(0.86, 0.82, 0.72)]






func _shop_signs(B, s: int) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = _L.seed * 53 + s * 1013
	for wi in _L.walls.size():
		var w: PanelLayout.Wall = _L.walls[wi]
		if w.section != s or not w.exterior or (w.side != PanelLayout.Side.YARD and w.side != PanelLayout.Side.STREET):
			continue
		var yard: = w.side == PanelLayout.Side.YARD
		for o: Dictionary in _L.openings(w, 0):
			if int(o.hole) != PanelLayout.Hole.ENTRANCE:
				continue
			var paint: Color = SHOP_PAINT[rng.randi() % SHOP_PAINT.size()]
			var dark: = rng.randf_range(0.0, 0.3)
			if rng.randf() < 0.2:
				continue
			var head = B._keyed.get(Vector4i(wi, 0, PanelPiece.Role.HEAD, int(o.i)))
			if head != null and not (head as PanelPiece).alive:
				continue
			var u: = w.a.x + float(o.at)
			var hw: = float(o.w) * 0.5 + 0.15
			var v0: = - PanelLayout.FACADE_T * 0.5 - 0.11 if yard else PanelLayout.DEPTH + PanelLayout.FACADE_T * 0.5 + 0.03
			var bx: = local_box(u - hw, v0, u + hw, v0 + 0.08, 2.72, 3.24)
			solid(bx.position, bx.end, K_PLASTER, paint.darkened(dark), 1.0)








func _dressing(B, s: int, k: int) -> void :
	if not B.slab_alive(s, k):
		return

	if _L.mall:
		_shop_dressing(B, s, k)
		return
	var y: = _L.floor_y(k)
	var rng: = RandomNumberGenerator.new()
	rng.seed = _L.seed * 31 + s * 977 + k * 131


	var real: bool = k == 0 and not _L.ground_of.is_empty()
	if real:
		_ground_dressing(B, s)
	for room in [PanelLayout.Room.W_YARD, PanelLayout.Room.E_YARD, PanelLayout.Room.S_W, 
			PanelLayout.Room.S_MID, PanelLayout.Room.S_E]:

		if k == 0 and room == PanelLayout.Room.E_YARD:
			continue
		var r: = _L.room_rect(s, room).grow(-0.2)
		var burnt: bool = B.room_burnt(s, mini(k, _L.storeys - 1), room)
		var wood: = Color(0.36, 0.24, 0.16) if not burnt else Color(0.08, 0.07, 0.065)
		var west: bool = room == PanelLayout.Room.W_YARD or room == PanelLayout.Room.S_W
		var mid_v: = (r.position.y + r.end.y) * 0.5
		if real:

			rng.randf()
			if room != PanelLayout.Room.S_MID:
				rng.randf()
		elif room == PanelLayout.Room.S_MID:
			if rng.randf() < 0.7:

				var kb: = local_box(r.position.x, mid_v - 0.8, r.position.x + 0.6, mid_v + 0.8, y, y + 0.9)
				solid(kb.position, kb.end, K_JOINERY, wood, 0.0, 63 & ~ 8, _veneer())
		else:


			if rng.randf() < 0.75:
				var wu0: = r.position.x if west else r.end.x - 0.6
				var wb: = local_box(wu0, mid_v - 0.6, wu0 + 0.6, mid_v + 0.6, y, y + 1.9)
				solid(wb.position, wb.end, K_JOINERY, wood, 0.0, 63 & ~ 8, _veneer())
			if rng.randf() < 0.6:
				var bu0: = r.end.x - 0.95 if west else r.position.x
				var bb: = local_box(bu0, mid_v - 0.95, bu0 + 0.95, mid_v + 0.95, y, y + 0.45)
				var cloth: = Color(0.4, 0.33, 0.3) if not burnt else Color(0.09, 0.08, 0.07)
				solid(bb.position, bb.end, K_PLASTER, cloth, 0.0, 63 & ~ 8, _cloth())
		var heaps: = 3 if burnt else 1
		for _h in heaps:
			if rng.randf() > 0.65:
				continue
			var hx: = rng.randf_range(r.position.x, r.end.x - 0.8)
			var hy: = rng.randf_range(r.position.y, r.end.y - 0.8)
			var hb: = local_box(hx, hy, hx + rng.randf_range(0.4, 0.9), hy + rng.randf_range(0.3, 0.7), 
				y, y + rng.randf_range(0.04, 0.12))
			solid(hb.position, hb.end, K_RUBBLE, Color.WHITE, 0.0, 63 & ~ 8)



	var hall: = _L.room_rect(s, PanelLayout.Room.HALL)
	for _i in 3:
		if rng.randf() > 0.55:
			continue
		var hx: = rng.randf_range(hall.position.x + 0.4, hall.end.x - 1.4)
		var side_v: = hall.position.y + 0.12 if rng.randf() < 0.5 else hall.end.y - 0.62
		var hb: = local_box(hx, side_v, hx + rng.randf_range(0.5, 1.2), side_v + 0.5, y, 
			y + rng.randf_range(0.05, 0.16))
		solid(hb.position, hb.end, K_RUBBLE, Color.WHITE, 0.0, 63 & ~ 8)






func _ground_dressing(B, s: int) -> void :
	var y: = _L.floor_y(0)
	var rng: = RandomNumberGenerator.new()
	rng.seed = _L.seed * 43 + s * 1019
	var dark: = Color(0.08, 0.07, 0.065)
	var sides: = 63 & ~ 8
	for f: Array in _L.ground_fittings(s):
		var r: Rect2 = f[0]
		var h: = float(f[1])
		var kind: = String(f[2])
		var room: Vector2i = _L.room_at_local(r.get_center())
		var burnt: bool = room.y >= 0 and B.room_burnt(s, 0, room.y)
		var wood: = Color(0.36, 0.24, 0.16) if not burnt else dark
		var steel: = Color(0.56, 0.57, 0.56) if not burnt else dark
		var j: = rng.randf_range(-0.04, 0.04)
		match kind:
			"wardrobe", "lockers":
				var c: = (wood if kind == "wardrobe" else Color(0.38 + j, 0.44 + j, 0.42 + j)) if not burnt else dark
				var bx: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y, y + h)
				solid(bx.position, bx.end, K_JOINERY if kind == "wardrobe" else K_STEEL, c, 0.0, sides, 
					_veneer() if kind == "wardrobe" else 0)
			"table", "bench":

				var top: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y + h - 0.07, y + h)
				solid(top.position, top.end, K_JOINERY, Color(0.44 + j, 0.34 + j, 0.24 + j) if not burnt else dark, 0.0, 63, 
					_veneer())
				var fr: = local_box(r.position.x + 0.06, r.position.y + 0.06, r.end.x - 0.06, r.end.y - 0.06, y, y + h - 0.07)
				solid(fr.position, fr.end, K_JOINERY, (wood if kind == "table" else steel).darkened(0.25), 0.0, sides & ~ 4, 
					_veneer() if kind == "table" else 0)
			"sofa":
				var seat: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y, y + 0.44)
				solid(seat.position, seat.end, K_PLASTER, Color(0.36 + j, 0.3 + j, 0.28 + j) if not burnt else dark, 0.0, sides, 
					_cloth())
				var back: = local_box(r.position.x + 0.02, r.end.y - 0.26, r.end.x - 0.02, r.end.y - 0.02, y + 0.44, y + h)
				solid(back.position, back.end, K_PLASTER, Color(0.33 + j, 0.27 + j, 0.25 + j) if not burnt else dark, 0.0, sides, 
					_cloth())
			"dresser", "counter", "post":
				var body: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y, y + h - 0.05)
				var bc: = Color(0.3, 0.24, 0.19) if kind != "post" else Color(0.34 + j, 0.42 + j, 0.46 + j)
				solid(body.position, body.end, K_JOINERY if kind != "post" else K_STEEL, bc if not burnt else dark, 0.0, sides & ~ 4, 
					_veneer() if kind != "post" else 0)
				var ct: = local_box(r.position.x - 0.03, r.position.y - 0.03, r.end.x + 0.03, r.end.y + 0.03, y + h - 0.05, y + h)
				solid(ct.position, ct.end, K_STEEL if kind != "dresser" else K_JOINERY, 
					(Color(0.66, 0.62, 0.56) if kind != "dresser" else wood.lightened(0.12)) if not burnt else dark, 0.0, 63, 
					_veneer() if kind == "dresser" else 0)
			"shelving", "gondola", "racking":
				var fb: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y, y + h)
				solid(fb.position, fb.end, K_STEEL, steel, 0.0, sides)
				if not burnt:

					var along_v: bool = r.size.y >= r.size.x
					for side: float in [-1.0, 1.0]:
						for tier in int(h / 0.5):
							if rng.randf() < 0.3:
								continue
							var ty: = y + 0.28 + float(tier) * 0.48
							var stock: = Color(rng.randf_range(0.3, 0.8), rng.randf_range(0.25, 0.7), rng.randf_range(0.2, 0.6))
							var sb: AABB
							if along_v:
								var x0: = r.position.x - 0.04 if side < 0.0 else r.end.x + 0.02
								sb = local_box(x0, r.position.y + 0.12, x0 + 0.02, r.end.y - 0.12, ty, ty + 0.3)
							else:
								var v0: = r.position.y - 0.04 if side < 0.0 else r.end.y + 0.02
								sb = local_box(r.position.x + 0.12, v0, r.end.x - 0.12, v0 + 0.02, ty, ty + 0.3)
							solid(sb.position, sb.end, K_PLASTER, stock, 0.0, sides)
			"crate", "pallet":
				var cb: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y, y + h)
				solid(cb.position, cb.end, K_JOINERY, Color(0.5 + j, 0.42 + j, 0.3 + j) if not burnt else dark, 0.0, sides)
			"boiler":
				var bb: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y, y + h)
				solid(bb.position, bb.end, K_STEEL, Color(0.4 + j, 0.33 + j, 0.27 + j) if not burnt else dark, 0.0, sides)

				for by: float in [0.5, 1.3]:
					var band: = local_box(r.position.x - 0.02, r.position.y - 0.02, r.end.x + 0.02, r.end.y + 0.02, y + by, y + by + 0.09)
					solid(band.position, band.end, K_STEEL, Color(0.2, 0.19, 0.18), 0.0, sides)
			_:

				var db: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y, y + h)
				solid(db.position, db.end, K_STEEL, Color(0.24 + j, 0.32 + j, 0.4 + j) if not burnt else dark, 0.0, sides)






func _shop_dressing(B, s: int, k: int) -> void :
	if _L.open_floors():
		_open_floor_dressing(B, s, k)
		return
	var y: = _L.floor_y(k)
	var rng: = RandomNumberGenerator.new()
	rng.seed = _L.seed * 37 + s * 1009 + k * 151
	for room in [PanelLayout.Room.W_YARD, PanelLayout.Room.E_YARD, PanelLayout.Room.S_W, PanelLayout.Room.S_E]:
		var r: = _L.room_rect(s, room).grow(-0.2)
		var burnt: bool = B.room_burnt(s, mini(k, _L.storeys - 1), room)
		var dark: = Color(0.08, 0.07, 0.065)

		var yard: bool = room == PanelLayout.Room.W_YARD or room == PanelLayout.Room.E_YARD
		var back_v: = r.end.y - 0.15 if yard else r.position.y + 0.15
		var into: = -1.0 if yard else 1.0
		var mid_u: = (r.position.x + r.end.x) * 0.5
		if k == 0:
			var top: = Color(0.66, 0.62, 0.56) if not burnt else dark
			var face_c: = Color(0.3, 0.24, 0.19) if not burnt else dark

			for side: float in [-1.0, 1.0]:
				var u0: = mid_u + side * 1.35
				var u1: = r.position.x + 0.5 if side < 0.0 else r.end.x - 0.5
				if absf(u1 - u0) < 0.8:
					continue
				var cb: = local_box(minf(u0, u1), minf(back_v, back_v + into * 0.62), maxf(u0, u1), 
					maxf(back_v, back_v + into * 0.62), y, y + 0.98)
				solid(cb.position, cb.end, K_JOINERY, face_c, 0.0, 63 & ~ 8, _veneer())
				var ct: = local_box(minf(u0, u1), minf(back_v, back_v + into * 0.66), maxf(u0, u1), 
					maxf(back_v, back_v + into * 0.66), y + 0.98, y + 1.03)
				solid(ct.position, ct.end, K_STEEL, top, 0.0, 63 & ~ 8)

			for side: float in [-1.0, 1.0]:
				var u_w: = r.position.x + 0.05 if side < 0.0 else r.end.x - 0.5
				var v0: = r.position.y + 0.9
				var v1: = r.end.y - 0.9
				if v1 - v0 < 1.0:
					continue
				var sb: = local_box(u_w, v0, u_w + 0.45, v1, y, y + 1.95)
				solid(sb.position, sb.end, K_STEEL, Color(0.58, 0.58, 0.56) if not burnt else dark, 0.0, 63 & ~ 8)
				if burnt:
					continue
				for tier in 3:
					if rng.randf() < 0.3:
						continue
					var ty: = y + 0.35 + float(tier) * 0.55
					var stock: = Color(rng.randf_range(0.3, 0.8), rng.randf_range(0.25, 0.7), rng.randf_range(0.2, 0.6))

					var gb: = local_box(u_w + (0.47 if side < 0.0 else -0.04), v0 + 0.1, 
						u_w + (0.49 if side < 0.0 else -0.02), v1 - 0.1, ty, ty + 0.3)
					solid(gb.position, gb.end, K_PLASTER, stock, 0.0, 63 & ~ 8)

			if rng.randf() < 0.45:
				var tv: = (r.position.y + r.end.y) * 0.5 - into * 0.6
				var tb: = local_box(mid_u - 0.9, tv - 0.45, mid_u + 0.9, tv + 0.45, y, y + 0.82)
				solid(tb.position, tb.end, K_JOINERY, Color(0.5, 0.45, 0.4) if not burnt else dark, 0.0, 63 & ~ 8, _veneer())
		else:

			var desk: = Color(0.42, 0.35, 0.28) if not burnt else dark
			for side: float in [-1.0, 1.0]:
				if rng.randf() < 0.25:
					continue
				var du: = mid_u + side * 1.4
				var dv: = (r.position.y + r.end.y) * 0.5
				var db: = local_box(du - 0.6, dv - 0.35, du + 0.6, dv + 0.35, y, y + 0.74)
				solid(db.position, db.end, K_JOINERY, desk, 0.0, 63 & ~ 8, _veneer())
			if rng.randf() < 0.7:
				var cu: = r.position.x + 0.05
				var cab: = local_box(cu, back_v + into * 0.2 - 0.25, cu + 0.5, back_v + into * 0.2 + 0.25, y, y + 1.3)
				solid(cab.position, cab.end, K_STEEL, Color(0.45, 0.46, 0.44) if not burnt else dark, 0.0, 63 & ~ 8)

		for _h in (3 if burnt else 1):
			if rng.randf() > 0.6:
				continue
			var hx: = rng.randf_range(r.position.x, r.end.x - 0.8)
			var hy: = rng.randf_range(r.position.y, r.end.y - 0.8)
			var hb: = local_box(hx, hy, hx + rng.randf_range(0.4, 0.9), hy + rng.randf_range(0.3, 0.7), y, 
				y + rng.randf_range(0.04, 0.12))
			solid(hb.position, hb.end, K_RUBBLE, Color.WHITE, 0.0, 63 & ~ 8)








func _open_floor_dressing(B, s: int, k: int) -> void :
	var y: = _L.floor_y(k)
	var sec: = _L.sections[s]
	var rng: = RandomNumberGenerator.new()
	rng.seed = _L.seed * 41 + s * 1013 + k * 157
	var burnt: bool = B.room_burnt(s, mini(k, _L.storeys - 1), PanelLayout.Room.S_W)
	var dark: = Color(0.08, 0.07, 0.065)
	if k == 0:
		for f: Array in _L.mall_fittings(s):
			var r: Rect2 = f[0]
			var h: = float(f[1])
			var kind: = String(f[2])
			match kind:
				"desk":
					var cb: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y, y + h - 0.05)
					solid(cb.position, cb.end, K_JOINERY, Color(0.3, 0.24, 0.19) if not burnt else dark, 0.0, 63 & ~ 8, _veneer())
					var ct: = local_box(r.position.x - 0.03, r.position.y - 0.03, r.end.x + 0.03, r.end.y + 0.03, y + h - 0.05, y + h)
					solid(ct.position, ct.end, K_STEEL, Color(0.66, 0.62, 0.56) if not burnt else dark, 0.0, 63 & ~ 8)
				"down":

					var db: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y, y + h)
					solid(db.position, db.end, K_STEEL, Color(0.52, 0.52, 0.5) if not burnt else dark, 0.0, 63 & ~ 8)
					if not burnt:
						var sx: = r.end.x + 0.08
						var sp: = local_box(sx, r.position.y + 0.3, sx + 0.7, r.end.y - 0.4, y, y + 0.1)
						solid(sp.position, sp.end, K_PLASTER, Color(rng.randf_range(0.3, 0.7), rng.randf_range(0.25, 0.6), 
							rng.randf_range(0.2, 0.5)), 0.0, 63 & ~ 8)
				_:


					var gb: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, y, y + h)
					solid(gb.position, gb.end, K_STEEL, Color(0.58, 0.58, 0.56) if not burnt else dark, 0.0, 63 & ~ 8)
					if burnt:
						continue
					for side: float in [-1.0, 1.0]:
						for tier in 3:
							if rng.randf() < 0.32:
								continue
							var ty: = y + 0.3 + float(tier) * 0.42
							var x0: = r.position.x - 0.04 if side < 0.0 else r.end.x + 0.02
							var stock: = Color(rng.randf_range(0.3, 0.8), rng.randf_range(0.25, 0.7), rng.randf_range(0.2, 0.6))
							var sb: = local_box(x0, r.position.y + 0.12, x0 + 0.02, r.end.y - 0.12, ty, ty + 0.28)
							solid(sb.position, sb.end, K_PLASTER, stock, 0.0, 63 & ~ 8)
	else:

		var furn: = Color(0.42, 0.35, 0.28) if not burnt else dark
		for band in 2:
			var vm: = PanelLayout.YARD_V * 0.5 if band == 0 else (PanelLayout.HALL_V + PanelLayout.DEPTH) * 0.5
			for u_mid: float in [1.5, 4.5, 10.5, 13.5]:
				if rng.randf() < 0.35:
					continue
				var du: = sec.u0 + u_mid
				var off: = 1.0 if rng.randf() < 0.5 else -1.0
				var db: = local_box(du - 0.7, vm + off * 0.55 - 0.38, du + 0.7, vm + off * 0.55 + 0.38, y, y + 0.74)
				solid(db.position, db.end, K_JOINERY, furn, 0.0, 63 & ~ 8, _veneer())
		if rng.randf() < 0.75:
			var cu: = sec.u0 + PanelLayout.FLAT_W - 0.62
			var cab: = local_box(cu, PanelLayout.YARD_V * 0.5 - 0.3, cu + 0.5, PanelLayout.YARD_V * 0.5 + 0.3, y, y + 1.3)
			solid(cab.position, cab.end, K_STEEL, Color(0.45, 0.46, 0.44) if not burnt else dark, 0.0, 63 & ~ 8)

	for _h in (4 if burnt else 2):
		if rng.randf() > 0.6:
			continue
		var hx: = sec.u0 + rng.randf_range(0.5, PanelLayout.SECTION_L - 1.3)
		var hv: = rng.randf_range(0.6, PanelLayout.DEPTH - 1.4)
		var hb: = local_box(hx, hv, hx + rng.randf_range(0.4, 0.9), hv + rng.randf_range(0.3, 0.7), y, 
			y + rng.randf_range(0.04, 0.12))
		solid(hb.position, hb.end, K_RUBBLE, Color.WHITE, 0.0, 63 & ~ 8)







func draw_roof(B, s: int) -> void :
	if not B.roof_alive(s):
		return
	var sec: = _L.sections[s]
	var top: = _L.roof_y()
	var uw: = sec.u0 + PanelLayout.FLAT_W
	var ue: = uw + PanelLayout.STAIR_W

	for room in PanelLayout.ROOMS:
		var r: = _L.room_rect(s, room)
		if room == PanelLayout.Room.STAIR:
			var land: = local_box(r.position.x, PanelLayout.LANDING_V, r.end.x, r.end.y, 
				top - PanelLayout.SLAB_T, top)
			box_face(land, Vector3.UP, K_CONCRETE, 0, Color(0.82, 0.81, 0.78), 0.0)
			box_face(land, Vector3.DOWN, K_CONCRETE, 0, Color(0.9, 0.9, 0.88), 0.0)
			box_face(land, - _L.v_dir(), K_CONCRETE, 0, Color.WHITE, 0.0)
			continue

		if PanelTear.holed_slab(self, B, s, r, top):
			continue
		var bx: = local_box(r.position.x, r.position.y, r.end.x, r.end.y, 
			top - PanelLayout.SLAB_T, top)
		box_face(bx, Vector3.UP, K_ROOF, 0, Color.WHITE, 1.0)
		box_face(bx, Vector3.DOWN, K_CEILING, 0, Color.WHITE, 0.0)




	var pt: = PanelLayout.FACADE_T
	var ph: = PanelLayout.PARAPET_H
	var first: = s == 0 and not FaceFix.old
	var last: = s == _L.sections.size() - 1 and not FaceFix.old
	var u_lo: = sec.u0 - (pt * 0.5 if first else 0.0)
	var u_hi: = sec.u1 + (pt * 0.5 if last else 0.0)
	var over: = PARAPET_COPE
	_parapet(local_box(u_lo, - pt * 0.5, uw, pt * 0.5, top, top + ph), PanelLayout.Side.YARD, 
		over if first else 0.0, 0.0)
	_parapet(local_box(ue, - pt * 0.5, u_hi, pt * 0.5, top, top + ph), PanelLayout.Side.YARD, 
		0.0, over if last else 0.0)
	_parapet(local_box(u_lo, PanelLayout.DEPTH - pt * 0.5, u_hi, PanelLayout.DEPTH + pt * 0.5, 
		top, top + ph), PanelLayout.Side.STREET, over if first else 0.0, over if last else 0.0)
	if FaceFix.old:
		if s == 0:
			_parapet(local_box( - pt * 0.5, 0.0, pt * 0.5, PanelLayout.DEPTH, top, top + ph), 
				PanelLayout.Side.GABLE_LO)
		if s == _L.sections.size() - 1:
			_parapet(local_box(_L.length - pt * 0.5, 0.0, _L.length + pt * 0.5, PanelLayout.DEPTH, 
				top, top + ph), PanelLayout.Side.GABLE_HI)
	if first:
		_parapet(local_box( - pt * 0.5, - pt * 0.5, pt * 0.5, PanelLayout.DEPTH + pt * 0.5, top, 
			top + ph), PanelLayout.Side.GABLE_LO, - (pt + over), - (pt + over))
	if last:
		_parapet(local_box(_L.length - pt * 0.5, - pt * 0.5, _L.length + pt * 0.5, 
			PanelLayout.DEPTH + pt * 0.5, top, top + ph), PanelLayout.Side.GABLE_HI, 
			- (pt + over), - (pt + over))


	var parts: Array = _L.hut_parts(s)
	for i in parts.size():
		var hp: Array = parts[i]
		var bx: = local_box(hp[0], hp[1], hp[2], hp[3], hp[4], hp[5])
		var o: Vector3 = _L.dir_of(String(hp[6]))
		if String(hp[6]) == "up":
			box_face(bx, Vector3.UP, K_ROOF, 0, Color.WHITE, 1.0)
			box_face(bx, Vector3.DOWN, K_CONCRETE, 0, Color.WHITE, 0.0)

			for d in [_L.u_dir(), - _L.u_dir(), _L.v_dir(), - _L.v_dir()]:
				box_face(bx, d, K_CONCRETE, 1, Color(0.7, 0.69, 0.66), 1.0)
			continue
		var side: = PanelLayout.Side.YARD if String(hp[6]) == "-v" else PanelLayout.Side.GABLE_LO
		box_face(bx, o, K_FACADE, side, Color.WHITE, 1.0)
		box_face(bx, - o, K_STAIR, 0, Color(0.44, 0.54, 0.5), 0.0)
		box_face(bx, Vector3.UP, K_CONCRETE, 1, Color.WHITE, 1.0)
		if i >= 3 and i <= 4:

			var into_door: = _L.u_dir() * (1.0 if i == 3 else -1.0)
			box_face(bx, into_door, K_CONCRETE, 1, Color.WHITE, 1.0)
		if i == 5:
			box_face(bx, Vector3.DOWN, K_CONCRETE, 0, Color.WHITE, 0.0)

	var rng: = RandomNumberGenerator.new()
	rng.seed = _L.seed * 17 + s * 101
	for u in [sec.u0 + 1.2, uw - 0.6, ue + 0.6, sec.u1 - 1.2]:
		if rng.randf() < 0.35:
			continue
		var v: = rng.randf_range(PanelLayout.HALL_V + 0.8, PanelLayout.DEPTH - 1.2)
		_vent(u, v, top, rng.randf_range(0.6, 1.1))



	if not PanelSkin.roof_off:
		var rng2: = RandomNumberGenerator.new()
		rng2.seed = _L.seed * 29 + s * 211
		for u in [sec.u0 + PanelLayout.FLAT_W * 0.5, sec.u1 - PanelLayout.FLAT_W * 0.5]:
			if rng2.randf() < 0.3:
				continue
			_vent(u + rng2.randf_range(-1.2, 1.2), rng2.randf_range(1.2, PanelLayout.HALL_V - 2.4), top, 
				rng2.randf_range(0.55, 0.95))
	if rng.randf() < 0.6:
		var au: = rng.randf_range(sec.u0 + 1.5, sec.u1 - 1.5)
		var av: = rng.randf_range(PanelLayout.HALL_V + 1.0, PanelLayout.DEPTH - 1.0)
		var mast: = local_box(au - 0.03, av - 0.03, au + 0.03, av + 0.03, top, top + 2.6)
		solid(mast.position, mast.end, K_STEEL, Color(0.3, 0.28, 0.26), 1.0, 63 & ~ 12)
		for j in 3:
			var cy: = top + 1.6 + 0.35 * float(j)
			var cross: = local_box(au - 0.6 + 0.12 * float(j), av - 0.015, au + 0.6 - 0.12 * float(j), av + 0.015, cy, cy + 0.03)
			solid(cross.position, cross.end, K_STEEL, Color(0.3, 0.28, 0.26), 1.0, 63 & ~ 12)




func _vent(u: float, v: float, top: float, h: float) -> void :
	var vb: = local_box(u - 0.35, v - 0.35, u + 0.35, v + 0.35, top, top + h)
	if PanelSkin.roof_off:
		solid(vb.position, vb.end, K_CONCRETE, Color(0.62, 0.6, 0.57), 1.0, 63 & ~ 8, 1)
		return
	solid(vb.position, vb.end, K_CONCRETE, Color(0.62, 0.6, 0.57), 1.0, 63 & ~ 8 & ~ 4, 1)
	var cap: = local_box(u - 0.46, v - 0.46, u + 0.46, v + 0.46, top + h, top + h + 0.08)
	solid(cap.position, cap.end, K_CONCRETE, Color(0.55, 0.53, 0.5), 1.0, 63, 1)




func _parapet(bx: AABB, side: int, cope_lo: = 0.0, cope_hi: = 0.0) -> void :
	var c: = bx.get_center()
	var into: = Vector3.ZERO

	var mid: = _L.to_world(_L.length * 0.5, PanelLayout.DEPTH * 0.5, 0.0)
	var thin_x: = bx.size.x < bx.size.z
	if thin_x:
		into = Vector3(signf(mid.x - c.x), 0, 0)
	else:
		into = Vector3(0, 0, signf(mid.z - c.z))
	box_face(bx, - into, K_FACADE, side, Color.WHITE, 1.0)
	if BLOCK_TOPS.old:
		box_face(bx, into, K_CONCRETE, 1, Color(0.72, 0.71, 0.68), 1.0)
	else:


		_face_rising(bx, into, K_CONCRETE, 1, Color(0.72, 0.0, 0.0), Color(0.72, 1.0, 0.0))

	var cp: = AABB(bx.position + Vector3(0, bx.size.y, 0) - Vector3(PARAPET_COPE, 0, PARAPET_COPE) * Vector3(1 if thin_x else 0, 0, 0 if thin_x else 1), 
		Vector3(bx.size.x + (PARAPET_COPE * 2.0 if thin_x else 0.0), 0.06, bx.size.z + (0.0 if thin_x else PARAPET_COPE * 2.0)))
	if thin_x:
		cp.position.z -= cope_lo
		cp.size.z += cope_lo + cope_hi
	else:
		cp.position.x -= cope_lo
		cp.size.x += cope_lo + cope_hi
	if BLOCK_TOPS.old:
		solid(cp.position, cp.end, K_CONCRETE, Color(0.62, 0.61, 0.58), 1.0, 63 & ~ 8, 1)
	else:
		_coping(cp, thin_x)




func _face_rising(bx: AABB, d: Vector3, kind: int, side: int, lo: Color, hi: Color) -> void :
	var ax: = axis_of(d)
	var at: float = bx.end[ax.x] if ax.y > 0 else bx.position[ax.x]
	var a2: = 2 if ax.x == 0 else 0
	var p0: = Vector3.ZERO
	p0[ax.x] = at
	p0[a2] = bx.position[a2]
	p0.y = bx.position.y
	var p1: = p0
	p1[a2] = bx.end[a2]
	var p2: = p1
	p2.y = bx.end.y
	var p3: = p0
	p3.y = bx.end.y
	var n: = Vector3.ZERO
	n[ax.x] = float(ax.y)
	var tints: Array[Color] = [lo, lo, hi, hi]
	quad_tinted(p0, p1, p2, p3, n, kind, side, tints, 1.0)











const COPE_SLAB: = Vector2(1.0, 1.8)
const COPE_JOINT: = 0.014
const COPE_CHAMFER: = 0.016


const COPE_TILT: = Vector3(0.009, 0.03, 0.012)
const COPE_SINK: = 0.01
const COPE_SHIFT: = 0.01


func _coping(cp: AABB, thin_x: bool) -> void :
	var ax: = 2 if thin_x else 0
	var cx: = 0 if thin_x else 2
	var a_dir: = Vector3.ZERO
	a_dir[ax] = 1.0
	var c_dir: = Vector3.ZERO
	c_dir[cx] = 1.0
	var a0: float = cp.position[ax]
	var a1: float = cp.end[ax]
	var w: = cp.size[cx]
	var wc: float = cp.position[cx] + w * 0.5
	var y0: = cp.position.y
	var h: = cp.size.y
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(a0 * 64.0), roundi(wc * 64.0), _L.seed & 16777215))


	var bw: = w * 0.5 - PARAPET_COPE
	var by: = y0 - 0.003
	var b0: = Vector3.ZERO
	b0[ax] = a0
	b0[cx] = wc - bw
	b0.y = by
	var b1: = b0
	b1[ax] = a1
	var b2: = b1
	b2[cx] = wc + bw
	var b3: = b0
	b3[cx] = wc + bw
	quad(b0, b1, b2, b3, Vector3.UP, K_CONCRETE, 1, Color(0.34, 0.33, 0.32), 1.0)
	var u: = a0
	while u < a1 - 0.02:
		var ln: = rng.randf_range(COPE_SLAB.x, COPE_SLAB.y)

		if a1 - (u + ln) < COPE_SLAB.x * 0.5:
			ln = a1 - u
		var lo: = u + (COPE_JOINT * 0.5 if u > a0 + 0.001 else 0.0)
		var hi: = u + ln - (COPE_JOINT * 0.5 if u + ln < a1 - 0.001 else 0.0)
		var pitch: = rng.randf_range( - COPE_TILT.x, COPE_TILT.x)
		var roll: = rng.randf_range( - COPE_TILT.y, COPE_TILT.y)
		var yaw: = rng.randf_range( - COPE_TILT.z, COPE_TILT.z) * (1.0 if rng.randf() < 0.35 else 0.25)
		var shift: = rng.randf_range( - COPE_SHIFT, COPE_SHIFT)
		var tone: = rng.randf_range(0.86, 1.1)


		var keep: = rng.randf_range(0.7, 1.0) if rng.randf() < 0.7 else rng.randf_range(0.0, 0.5)
		_cope_slab(a_dir, c_dir, (lo + hi) * 0.5, hi - lo, wc + shift, w, y0, h, pitch, roll, yaw, 
			rng.randf_range(0.0, COPE_SINK), Color(0.62 * tone, keep, 0.58 * tone))
		u += ln








func _cope_slab(a_dir: Vector3, c_dir: Vector3, mid: float, length: float, wc: float, width: float, y0: float, h: float, 
		pitch: float, roll: float, yaw: float, sink: float, tint: Color) -> void :
	var basis: = Basis(c_dir, pitch) * Basis(a_dir, roll) * Basis(Vector3.UP, yaw)
	var ba: = basis * a_dir
	var bc: = basis * c_dir
	var bu: = basis * Vector3.UP
	var hl: = length * 0.5
	var hw: = width * 0.5
	var ch: = minf(COPE_CHAMFER, h * 0.4)

	var lift: = absf(ba.y) * hl + absf(bc.y) * hw
	var o: = a_dir * mid + c_dir * wc + Vector3(0.0, y0 - lift - sink, 0.0)


	var e0: = o - ba * hl
	var e1: = o + ba * hl
	var q0: = bc * - hw
	var q1: = bc * hw
	var q2: = bc * hw + bu * (h - ch)
	var q3: = bc * (hw - ch) + bu * h
	var q4: = bc * ( - hw + ch) + bu * h
	var q5: = bc * - hw + bu * (h - ch)
	var code: = Vector2(float(K_CONCRETE + 16), _code_y)
	var col: = Color(tint.r, tint.g, tint.b, 1.0)
	var dg: = 0.70710678

	_cope_face(e0 + q1, e1 + q1, e1 + q2, e0 + q2, bc, code, col)
	_cope_face(e0 + q2, e1 + q2, e1 + q3, e0 + q3, bc * dg + bu * dg, code, col)
	_cope_face(e0 + q3, e1 + q3, e1 + q4, e0 + q4, bu, code, col)
	_cope_face(e0 + q4, e1 + q4, e1 + q5, e0 + q5, bc * - dg + bu * dg, code, col)
	_cope_face(e0 + q5, e1 + q5, e1 + q0, e0 + q0, - bc, code, col)

	_cope_end(PackedVector3Array([e0 + q0, e0 + q1, e0 + q2, e0 + q3, e0 + q4, e0 + q5]), - ba, code, col)
	_cope_end(PackedVector3Array([e1 + q0, e1 + q1, e1 + q2, e1 + q3, e1 + q4, e1 + q5]), ba, code, col)




func _cope_face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, code: Vector2, col: Color) -> void :
	var base: = _v.size()
	var pp: = PackedVector3Array([a, b, c, d])
	_v.append_array(pp)
	_n.append_array(PackedVector3Array([n, n, n, n]))
	_uv.append_array(_cope_uvs(pp, n))
	_uv2.append_array(PackedVector2Array([code, code, code, code]))
	_c.append_array(PackedColorArray([col, col, col, col]))
	if (b - a).cross(c - a).dot(n) > 0.0:
		_i.append_array(PackedInt32Array([base, base + 2, base + 1, base, base + 3, base + 2]))
	else:
		_i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3]))



func _cope_end(pp: PackedVector3Array, n: Vector3, code: Vector2, col: Color) -> void :
	var base: = _v.size()
	_v.append_array(pp)
	_n.append_array(PackedVector3Array([n, n, n, n, n, n]))
	_uv.append_array(_cope_uvs(pp, n))
	_uv2.append_array(PackedVector2Array([code, code, code, code, code, code]))
	_c.append_array(PackedColorArray([col, col, col, col, col, col]))
	if (pp[1] - pp[0]).cross(pp[2] - pp[0]).dot(n) > 0.0:
		_i.append_array(PackedInt32Array([base, base + 2, base + 1, base, base + 3, base + 2, base, base + 4, base + 3, 
			base, base + 5, base + 4]))
	else:
		_i.append_array(PackedInt32Array([base, base + 1, base + 2, base, base + 2, base + 3, base, base + 3, base + 4, 
			base, base + 4, base + 5]))



func _cope_uvs(pp: PackedVector3Array, n: Vector3) -> PackedVector2Array:
	var out: = PackedVector2Array()
	out.resize(pp.size())
	var ax: = absf(n.x)
	var ay: = absf(n.y)
	var az: = absf(n.z)
	if ay >= ax and ay >= az:
		for i in pp.size():
			out[i] = Vector2(pp[i].x - _org.x, pp[i].z - _org.y)
	elif ax >= az:
		for i in pp.size():
			out[i] = Vector2(pp[i].z - _org.y, pp[i].y)
	else:
		for i in pp.size():
			out[i] = Vector2(pp[i].x - _org.x, pp[i].y)
	return out
