class_name HouseRubble
extends RefCounted

















const CELL: = 0.5

const MOUND_CELL: = 0.6

const SPILL: = 1.25

const SINK: = 0.05


const RISE_AT: = 0.25
const RISE_S: = 1.35
const RISE_FROM: = 2.4

const DESERT_DUST: = Color(0.661, 0.55, 0.439)

const PUMP_US: = 1800

const RUBBLE_SCANS: = preload("res://scripts/world/rubble_scans.gd")


const TRENCH_CUT: = preload("res://scripts/world/heap_trench_cut.gd")
static var off: = UserArgs.args.has("--oldhouserubble")

static var built: = 0
static var built_verts: = 0
static var built_us: = 0
static var built_frames: = 0

static var stage_us: = {}


enum K{GROUND, MASONRY, TIMBER, ROOF, PLASTER}

static var _jobs: Array = []
static var _noise_src: FastNoiseLite = null

static var _live: Array = []


static func on() -> bool:
	return not off and RUBBLE_SCANS.on()



class Emit:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var uv: = PackedVector2Array()
	var uv2: = PackedVector2Array()
	var c: = PackedColorArray()
	var idx: = PackedInt32Array()

	func vert(p: Vector3, nn: Vector3, t: Vector2, kind: int, layer: int, col: Color) -> int:
		v.append(p)
		n.append(nn)
		uv.append(t)
		uv2.append(Vector2(kind, layer))
		c.append(col)
		return v.size() - 1



	func face(a: Vector3, b: Vector3, cc: Vector3, d: Vector3, mid: Vector3, kind: int, layer: int, col: Color, 
			u: = Vector3.ZERO, w: = Vector3.ZERO) -> void :
		var nn: = (b - a).cross(cc - a) + (cc - a).cross(d - a)
		if nn.length_squared() < 1e-12:
			return
		nn = nn.normalized()
		if nn.dot((a + b + cc + d) * 0.25 - mid) < 0.0:
			nn = - nn
		if u == Vector3.ZERO:
			u = Vector3.UP.cross(nn)
			if u.length_squared() < 0.01:
				u = Vector3.RIGHT
			u = u.normalized()
			w = nn.cross(u).normalized()
		var base: = v.size()
		for p: Vector3 in [a, b, cc, d]:
			vert(p, nn, Vector2(p.dot(u), p.dot(w)), kind, layer, col)

		if (b - a).cross(cc - a).dot(nn) > 0.0:
			idx.append_array([base, base + 2, base + 1, base, base + 3, base + 2])
		else:
			idx.append_array([base, base + 1, base + 2, base, base + 2, base + 3])

	func commit(mat: Material) -> ArrayMesh:
		if idx.is_empty():
			return null
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_TEX_UV2] = uv2
		arr[Mesh.ARRAY_COLOR] = c
		arr[Mesh.ARRAY_INDEX] = idx
		var m: = ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		m.surface_set_material(0, mat)
		return m




var _mi: MeshInstance3D = null
var _style: = 0
var _born: = 0
var _parts: Array[Rect2] = []
var _piles: Array = []
var _ph: = Vector2.ZERO
var _hb: = 0.14
var _rng: = RandomNumberGenerator.new()
var _E: = Emit.new()
var _stage: = 0
var _row: = 0
var _pile: = 0
var _bound: = Rect2()
var _nx: = 0
var _nz: = 0
var _hs: = PackedFloat32Array()
var _plan: Array = []
var _ps: = PackedVector3Array()
var _at: = PackedInt32Array()
var _work_us: = 0
var _frames: = 0
var _layer: = 1
var _tone: = Color.WHITE
var _wall: = Color.WHITE
var _two: = false
var _desert: = false
var _roof_col: = Color.GRAY
var _pitched: = false

var _barn: = false

var _vhouse: = false
var _seed: = 0
var _deck: = 0.0

var _others: Array[Rect2] = []
var _runs: TrenchRuns = null
var _remade: = false






static func build(parent: Node3D, b, wings: Array, region: Rect2, piles: Array, style_v: int, 
		deck_y: = 0.0) -> MeshInstance3D:

	var H = (load("res://scripts/world/house_rubble.gd") as GDScript).new()
	for w: Rect2 in wings:
		var r: = w.intersection(region)
		if r.size.x >= 0.8 and r.size.y >= 0.8:
			H._parts.append(r)
	if H._parts.is_empty():
		return null
	H._piles = piles
	H._style = style_v
	H._born = SimClock.ms()
	H._seed = hash(Vector3(b.centre.x, region.position.x, region.position.y)) ^ 5369127
	H._reseed()
	var near: = region.grow(SPILL * 2.0 + 1.0)
	var all = parent.get("buildings")
	if all is Array:
		for o in all:
			if o == null or o == b or bool(o.get("fallen")):
				continue
			for w: Rect2 in o.wings:
				if w.intersects(near):
					H._others.append(w.grow(0.08))
	var runs = parent.get("runs")
	H._runs = runs as TrenchRuns if runs is TrenchRuns and not TRENCH_CUT.old else null
	H._two = b.has_upper
	H._hb = 0.2 if H._two else 0.14
	H._desert = style_v == MatchConfig.Style.DESERT
	var wc: Color = b.wall_col
	H._wall = wc



	H._layer = 2 if H._desert else 1
	if H._desert:
		H._tone = wc.darkened(0.25).lerp(DESERT_DUST, 0.5)
	else:
		H._tone = wc.darkened(0.35).lerp(Color(0.5, 0.49, 0.46), 0.55)
	H._roof_col = BuildingGen.roof_mat_for(style_v, b).albedo_color
	H._pitched = b.roof_finish >= 0

	H._vhouse = bool(b.get("is_vhouse"))

	var vroof = b.get("vh_roof")
	if vroof is Dictionary and not (vroof as Dictionary).is_empty():
		H._roof_col = BuildingGen.VROOF.heap_colour(vroof)

	H._barn = bool(b.get("is_barn"))
	if H._barn:
		H._roof_col = BuildingGen.BARN.SHEET_MEAN
		H._tone = wc.darkened(0.1).lerp(Color(0.4, 0.35, 0.27), 0.6) if not H._desert\
		else wc.lerp(DESERT_DUST, 0.55)
	var mi: = MeshInstance3D.new()
	mi.name = "HouseRubble"

	mi.position = Vector3(0.0, deck_y - RISE_FROM, 0.0)
	mi.visible = false
	H._deck = deck_y
	parent.add_child(mi)
	H._mi = mi
	mi.set_meta(&"house_rubble", H)
	_jobs.append(H)
	_live.append(weakref(mi))
	return mi


func _reseed() -> void :
	_rng.seed = _seed
	_ph = Vector2(_rng.randf() * 400.0, _rng.randf() * 400.0)




static func on_cut(rect: Rect2) -> void :
	var keep: Array = []
	for wr: WeakRef in _live:
		var mi = wr.get_ref()
		if mi == null or not is_instance_valid(mi):
			continue
		keep.append(wr)
		var H = mi.get_meta(&"house_rubble", null)
		if H == null or not (H is RefCounted) or not H.has_method(&"_restart"):
			continue
		var hr = H
		if hr._bound.size != Vector2.ZERO and not hr._bound.intersects(rect):
			continue
		if hr._runs == null:
			continue
		hr._restart()
	_live = keep


func _restart() -> void :
	_reseed()
	_E = Emit.new()
	_stage = 0
	_row = 0
	_pile = 0
	_plan.clear()
	_remade = true
	if not _jobs.has(self):
		_jobs.append(self)



static func pump(budget_us: = PUMP_US) -> bool:
	if _jobs.is_empty():
		return false
	var t_end: = Time.get_ticks_usec() + budget_us
	while not _jobs.is_empty() and Time.get_ticks_usec() < t_end:
		var H = _jobs[0]
		if H._mi == null or not is_instance_valid(H._mi):
			_jobs.pop_front()
			continue
		H._frames += 1
		if H._step(t_end):
			_jobs.pop_front()
	return true



static func finish_all() -> void :
	while not _jobs.is_empty():
		pump(1 << 30)



func _step(t_end: int) -> bool:
	var t0: = Time.get_ticks_usec()
	while Time.get_ticks_usec() < t_end:
		var ts: = Time.get_ticks_usec()
		var st: = _stage
		match _stage:
			0:

				if _row == 0:
					_bound = _parts[0]
					for r: Rect2 in _parts:
						_bound = _bound.merge(r)
					_bound = _bound.grow(SPILL * 1.5)
					_nx = maxi(2, int(ceil(_bound.size.x / CELL)))
					_nz = maxi(2, int(ceil(_bound.size.y / CELL)))
					_hs.resize((_nx + 1) * (_nz + 1))
				var j: = _row
				var z: = _bound.position.y + _bound.size.y * float(j) / float(_nz)
				for i in _nx + 1:
					var x: = _bound.position.x + _bound.size.x * float(i) / float(_nx)
					_hs[j * (_nx + 1) + i] = _base_h(x, z)
				_row += 1
				if _row > _nz:
					_stage = 1
			1:

				_ps = PackedVector3Array()
				_ps.resize((_nx + 1) * (_nz + 1))
				for j in _nz + 1:
					var z: = _bound.position.y + _bound.size.y * float(j) / float(_nz)
					for i in _nx + 1:
						_ps[j * (_nx + 1) + i] = Vector3(_bound.position.x + _bound.size.x * float(i) / float(_nx), 
							_hs[j * (_nx + 1) + i] - SINK, z)
				if _runs_near(_bound) and TRENCH_CUT.hold(_runs, _hs, _ps, _nx, _nz):
					for k in _ps.size():
						_ps[k].y = _hs[k] - SINK
				_at = PackedInt32Array()
				_at.resize((_nx + 1) * (_nz + 1))
				_at.fill(-1)
				_row = 0
				_stage = 5
			5:

				var j1: = mini(_row + 4, _nz)
				_mesh_rows(_nx, _nz, _hs, _ps, _at, _row, j1)
				_row = j1
				if _row >= _nz:
					_stage = 2
			2:
				if _pile < _piles.size():
					var p: Array = _piles[_pile]
					_mound(p[0], p[1])
					_pile += 1
				else:
					_plan_pieces()
					_stage = 3
			3:

				for k in 6:
					if _plan.is_empty():
						_stage = 4
						break
					_place(_plan.pop_back())
			_:
				_finish()
				stage_us[4] = int(stage_us.get(4, 0)) + Time.get_ticks_usec() - ts
				_work_us += Time.get_ticks_usec() - t0
				built += 1
				built_verts += _E.v.size()
				built_us += _work_us
				built_frames += _frames
				return true
		stage_us[st] = int(stage_us.get(st, 0)) + Time.get_ticks_usec() - ts
	_work_us += Time.get_ticks_usec() - t0
	return false


func _finish() -> void :
	var mesh: = _E.commit(RUBBLE_SCANS.heap_material(_style))
	if mesh == null or not is_instance_valid(_mi):
		return
	_mi.mesh = mesh
	_mi.visible = true
	if _remade:
		return


	var late: = float(SimClock.ms() - _born) / 1000.0
	var wait: = maxf(RISE_AT - late, 0.0)
	var dur: = clampf(RISE_S - maxf(late - RISE_AT, 0.0), 0.5, RISE_S)
	var tw: = _mi.create_tween()
	if wait > 0.0:
		tw.tween_interval(wait)
	tw.tween_property(_mi, "position:y", _deck, dur).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


static func _src() -> FastNoiseLite:
	if _noise_src == null:
		_noise_src = FastNoiseLite.new()
		_noise_src.noise_type = FastNoiseLite.TYPE_VALUE_CUBIC
		_noise_src.fractal_type = FastNoiseLite.FRACTAL_NONE
		_noise_src.frequency = 1.0
		_noise_src.seed = 7187
	return _noise_src



static func _noise(x: float, y: float) -> float:
	return clampf(0.5 + 0.5 * _src().get_noise_2d(x, y), 0.0, 1.0)



func _inside(x: float, z: float) -> float:
	var best: = - INF
	for r: Rect2 in _parts:
		var dx: = minf(x - r.position.x, r.end.x - x)
		var dz: = minf(z - r.position.y, r.end.y - z)
		var d: float
		if dx >= 0.0 and dz >= 0.0:
			d = minf(dx, dz)
		else:
			d = - Vector2(maxf( - dx, 0.0), maxf( - dz, 0.0)).length()
		best = maxf(best, d)
	return best




func _base_h(x: float, z: float) -> float:
	var d: = _inside(x, z)
	if d < - SPILL * 1.5:
		return 0.0
	for o: Rect2 in _others:
		if o.has_point(Vector2(x, z)):
			return 0.0
	var ridge: = 0.8 * exp( - pow((d - 0.2) / 0.65, 2.0))
	var prof: = 0.0
	if d >= 0.0:
		prof = 0.55 + 0.45 * smoothstep(0.0, 1.4, d) + ridge
	else:
		var reach: = SPILL * (0.5 + _noise(x * 0.33 + _ph.x, z * 0.33 + _ph.y))
		var t: = clampf(1.0 + d / reach, 0.0, 1.0)

		prof = (0.55 + ridge) * pow(t, 1.25)
	if prof <= 0.0:
		return 0.0
	return _hb * prof * (0.6 + 0.8 * _noise(x * 1.7 + _ph.y, z * 1.7 + _ph.x))




func _mound_h(c: Vector3, s: Vector3, x: float, z: float) -> float:
	var ex: = maxf(absf(x - c.x) - s.x * 0.5, 0.0)
	var ez: = maxf(absf(z - c.z) - s.z * 0.5, 0.0)
	var e: = Vector2(ex, ez).length()
	var top: = s.y + 0.05 + 0.12 * _noise(x * 1.9 + _ph.x * 0.7, z * 1.9 - _ph.y)
	if e <= 0.0:

		var kx: = absf(x - c.x) / maxf(s.x * 0.5, 0.1)
		var kz: = absf(z - c.z) / maxf(s.z * 0.5, 0.1)
		return top + 0.12 * (1.0 - maxf(kx * kx, kz * kz))
	var reach: = 0.55 + 0.4 * _noise(x * 0.8 - _ph.y, z * 0.8 + _ph.x)
	var t: = clampf(1.0 - e / reach, 0.0, 1.0)
	return top * pow(t, 1.5)



func _surface(x: float, z: float) -> float:
	var h: = _base_h(x, z)
	for p: Array in _piles:
		var c: Vector3 = p[0]
		var s: Vector3 = p[1]
		if absf(x - c.x) < s.x * 0.5 + 1.0 and absf(z - c.z) < s.z * 0.5 + 1.0:
			h = maxf(h, _mound_h(c, s, x, z))
	return h




func _mound(c: Vector3, s: Vector3) -> void :
	var xs: = _lines(c.x - s.x * 0.5, c.x + s.x * 0.5)
	var zs: = _lines(c.z - s.z * 0.5, c.z + s.z * 0.5)
	var nx: = xs.size() - 1
	var nz: = zs.size() - 1
	var hs: = PackedFloat32Array()
	hs.resize((nx + 1) * (nz + 1))
	var ps: = PackedVector3Array()
	ps.resize((nx + 1) * (nz + 1))
	for j in nz + 1:
		for i in nx + 1:
			var h: = _mound_h(c, s, xs[i], zs[j])
			hs[j * (nx + 1) + i] = h
			ps[j * (nx + 1) + i] = Vector3(xs[i], h - SINK, zs[j])

	var keep: = _layer
	_layer = 3
	_mesh_grid(nx, nz, hs, ps)
	_layer = keep




static func _lines(a: float, b: float) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	for k: float in [-0.95, -0.62, -0.3]:
		out.append(a + k)
	var n: = maxi(1, int(ceil((b - a) / MOUND_CELL)))
	for i in n + 1:
		out.append(lerpf(a, b, float(i) / float(n)))
	for k: float in [0.3, 0.62, 0.95]:
		out.append(b + k)
	return out



func _runs_near(r: Rect2) -> bool:
	if _runs == null:
		return false
	var tile: = TrenchRuns.TN * TrenchRuns.RES
	var h: float = _runs.half
	var f: Dictionary = _runs._f
	for tz in range(floori((r.position.y + h) / tile), floori((r.end.y + h) / tile) + 1):
		for tx in range(floori((r.position.x + h) / tile), floori((r.end.x + h) / tile) + 1):
			if f.has(Vector2i(tx, tz)):
				return true
	return false


func _grid(bound: Rect2, nx: int, nz: int, hs: PackedFloat32Array) -> void :
	var ps: = PackedVector3Array()
	ps.resize((nx + 1) * (nz + 1))
	for j in nz + 1:
		var z: = bound.position.y + bound.size.y * float(j) / float(nz)
		for i in nx + 1:
			ps[j * (nx + 1) + i] = Vector3(bound.position.x + bound.size.x * float(i) / float(nx), 
				hs[j * (nx + 1) + i] - SINK, z)

	if TRENCH_CUT.hold(_runs, hs, ps, nx, nz):
		for k in ps.size():
			ps[k].y = hs[k] - SINK
	_mesh_grid(nx, nz, hs, ps)



func _mesh_grid(nx: int, nz: int, hs: PackedFloat32Array, ps: PackedVector3Array) -> void :
	var at: = PackedInt32Array()
	at.resize((nx + 1) * (nz + 1))
	at.fill(-1)
	_mesh_rows(nx, nz, hs, ps, at, 0, nz)



func _mesh_rows(nx: int, nz: int, hs: PackedFloat32Array, ps: PackedVector3Array, at: PackedInt32Array, j0: int, 
		j1: int) -> void :
	for j in range(j0, j1):
		for i in nx:
			var k00: = j * (nx + 1) + i
			var k10: = k00 + 1
			var k01: = k00 + nx + 1
			var k11: = k01 + 1
			if maxf(maxf(hs[k00], hs[k10]), maxf(hs[k01], hs[k11])) <= SINK:
				continue
			for k: int in [k00, k10, k01, k11]:
				if at[k] < 0:
					var ii: = k % (nx + 1)
					var jj: = k / (nx + 1)
					var l: = ps[jj * (nx + 1) + maxi(ii - 1, 0)]
					var r: = ps[jj * (nx + 1) + mini(ii + 1, nx)]
					var d: = ps[maxi(jj - 1, 0) * (nx + 1) + ii]
					var u: = ps[mini(jj + 1, nz) * (nx + 1) + ii]
					var nn: = (u - d).cross(r - l).normalized()
					if nn.y < 0.0:
						nn = - nn
					at[k] = _E.vert(ps[k], nn, Vector2(ps[k].x, ps[k].z), K.GROUND, _layer, _tone)

			_E.idx.append_array([at[k00], at[k10], at[k01], at[k10], at[k11], at[k01]])





func _plan_pieces() -> void :
	if _barn:
		_plan_barn()
		_deal_turns()
		return
	var brick: = Color(0.46, 0.32, 0.27)
	var mud: = _wall.darkened(0.22)
	var timber: = BuildingGen.COUNTRY_TIMBER_LIGHT.lightened(0.15)
	var roof_col: = _roof_col
	var pitched: = _pitched
	var area: = 0.0
	var perim: = 0.0
	for r: Rect2 in _parts:
		area += r.get_area()
		perim += 2.0 * (r.size.x + r.size.y)
	var more: = 1.3 if _two else 1.0

	for i in clampi(int(area * 0.3 * more), 8, 80):
		var s: = lerpf(0.12, 0.55, pow(_rng.randf(), 2.0))
		var size: = Vector3(s, s * _rng.randf_range(0.4, 0.8), s * _rng.randf_range(0.6, 1.1))
		var col: Color
		var layer: int
		if _rng.randf() < 0.5:
			col = _wall.darkened(_rng.randf_range(0.0, 0.18))
			layer = 0
		elif _desert:
			col = mud.darkened(_rng.randf_range(0.0, 0.15))
			layer = 1
		else:
			col = brick.darkened(_rng.randf_range(-0.08, 0.2))
			layer = 2
		_plan.append([0, _spot_xz(0.55, 0.9), size, 0.28, K.MASONRY, layer, col, col, -1.0])

	for i in clampi(int(perim * 0.08 * more), 2, 14):
		var size: = Vector3(_rng.randf_range(0.5, 1.3), _rng.randf_range(0.2, 0.3), _rng.randf_range(0.4, 1.0))
		_plan.append([0, _spot_xz(0.85, 1.6, true), size, 0.06, K.PLASTER, 1 if _desert else 2, 
			_wall.darkened(_rng.randf_range(0.0, 0.12)), mud if _desert else brick, _rng.randf_range(0.15, 0.75)])

	for i in clampi(int(area * (0.07 if pitched else 0.05) * more), 3, 14):
		if pitched:
			var size: = Vector3(_rng.randf_range(0.6, 1.5), 0.03, _rng.randf_range(0.5, 1.1))
			_plan.append([0, _spot_xz(0.2, 0.0), size, 0.0, K.ROOF, 0, roof_col.darkened(_rng.randf_range(0.0, 0.2)), 
				roof_col.darkened(0.3), _rng.randf_range(0.1, 0.6)])
		else:
			var size: = Vector3(_rng.randf_range(0.7, 1.7), _rng.randf_range(0.12, 0.18), _rng.randf_range(0.5, 1.3))
			_plan.append([0, _spot_xz(0.2, 0.0), size, 0.07, K.MASONRY, 1, roof_col.darkened(0.08), mud, 
				_rng.randf_range(0.08, 0.5)])

	for p: Array in _piles:
		var c: Vector3 = p[0]
		var sz: Vector3 = p[1]
		var r: = Rect2(c.x - sz.x * 0.5, c.z - sz.z * 0.5, sz.x, sz.z).grow(0.25)
		for i in int(8.0 + sz.x * sz.z * 1.6):
			var s: = lerpf(0.22, 0.75, pow(_rng.randf(), 1.5))
			var size: = Vector3(s, s * _rng.randf_range(0.45, 0.8), s * _rng.randf_range(0.6, 1.1))
			var col: Color
			var layer: int
			var pick: = _rng.randf()
			if pick < 0.35:
				col = _wall.darkened(_rng.randf_range(0.15, 0.35))
				layer = 0
			elif pick < 0.7 or _desert:
				col = (mud if _desert else Color(0.6, 0.59, 0.56)).darkened(_rng.randf_range(0.0, 0.2))
				layer = 1
			else:
				col = brick.darkened(_rng.randf_range(0.0, 0.25))
				layer = 2
			var xz: = Vector2(_rng.randf_range(r.position.x, r.end.x), _rng.randf_range(r.position.y, r.end.y))
			_plan.append([0, xz, size, 0.3, K.MASONRY, layer, col, col, -1.0])
		for i in 1 + _rng.randi() % 2:
			var xz: = Vector2(_rng.randf_range(r.position.x, r.end.x), _rng.randf_range(r.position.y, r.end.y))
			_plan.append([1, xz, _rng.randf_range(1.4, 3.0), Vector2(_rng.randf_range(0.1, 0.15), 
				_rng.randf_range(0.13, 0.2)), timber.darkened(_rng.randf_range(0.0, 0.45)), _rng.randf() * TAU, 
				_rng.randf_range(0.1, 0.5)])
		if pitched:
			var xz2: = Vector2(_rng.randf_range(r.position.x, r.end.x), _rng.randf_range(r.position.y, r.end.y))
			_plan.append([0, xz2, Vector3(_rng.randf_range(0.7, 1.4), 0.03, _rng.randf_range(0.5, 1.0)), 0.0, K.ROOF, 
				0, roof_col.darkened(_rng.randf_range(0.0, 0.2)), roof_col.darkened(0.3), _rng.randf_range(0.2, 0.7)])

	for i in clampi(int(area / 13.0 * more), 2, 10):
		_plan.append([1, _spot_xz(0.4, 0.3), _rng.randf_range(1.5, 3.6), Vector2(_rng.randf_range(0.1, 0.15), 
			_rng.randf_range(0.13, 0.2)), timber.darkened(_rng.randf_range(0.0, 0.45)), _rng.randf() * TAU, 
			_rng.randf_range(0.12, 0.6)])
	if _vhouse and pitched:
		_plan_slabs(area)
	_deal_turns()





func _plan_slabs(area: float) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = _seed ^ 20907
	for i in clampi(int(area / 22.0), 2, 4):
		var size: = Vector3(r.randf_range(2.2, 3.4), 0.06, r.randf_range(1.5, 2.5))
		var xz: = _spot_xz_r(r, 0.15)
		_plan.append([0, xz, size, 0.03, K.ROOF, 0, _roof_col.darkened(r.randf_range(0.0, 0.18)), 
			_roof_col.darkened(0.35), r.randf_range(0.25, 0.5)])
	_plan_roof_bones(r, area)










func _plan_roof_bones(r: RandomNumberGenerator, area: float) -> void :
	var timber: = [Color(0.36, 0.31, 0.26), Color(0.3, 0.26, 0.22), Color(0.42, 0.37, 0.31), Color(0.27, 0.23, 0.19)]
	var lath: = Color(0.47, 0.41, 0.33)
	var splinter: = Color(0.6, 0.53, 0.42)
	for f in clampi(int(area / 25.0), 2, 4):
		var c: = _spot_xz_r(r, 0.3)
		var yaw: = r.randf() * TAU
		var along: = Vector2(cos(yaw), sin(yaw))
		var across: = Vector2( - along.y, along.x)
		var rl: = r.randf_range(2.2, 3.6)
		var tilt: = r.randf_range(0.04, 0.3)
		var n_raft: = r.randi_range(3, 4)
		for i in n_raft:
			var off: = (float(i) - float(n_raft - 1) * 0.5) * 0.62
			var at: = c + across * off - along * rl * 0.5
			_plan.append([1, at, rl * r.randf_range(0.8, 1.0), Vector2(0.075, 0.15), 
				(timber[r.randi() % timber.size()] as Color), yaw, tilt + r.randf_range(-0.04, 0.04)])
		var wide: = float(n_raft - 1) * 0.62 + 0.6
		var n_lath: = int(rl / 0.36)
		for j in n_lath:
			if r.randf() < 0.18:
				continue
			var along_off: = (float(j) - float(n_lath - 1) * 0.5) * 0.36
			var ll: = wide * (r.randf_range(0.45, 0.95) if r.randf() < 0.3 else r.randf_range(0.95, 1.2))
			var at2: = c + along * along_off - across * ll * 0.5
			_plan.append([1, at2, ll, Vector2(0.09, 0.04), lath.darkened(r.randf_range(-0.05, 0.25)), yaw + PI * 0.5, 
				tilt * r.randf_range(0.6, 1.1)])
	for i in clampi(int(area / 12.0), 4, 9):
		_plan.append([1, _spot_xz_r(r, 0.4), r.randf_range(1.4, 3.0), Vector2(0.075, r.randf_range(0.13, 0.18)), 
			(timber[r.randi() % timber.size()] as Color).darkened(r.randf_range(0.0, 0.2)), r.randf() * TAU, 
			r.randf_range(0.45, 1.15)])
	for i in clampi(int(area / 5.0), 8, 22):
		_plan.append([1, _spot_xz_r(r, -0.6), r.randf_range(0.8, 2.6), Vector2(r.randf_range(0.12, 0.22), 0.028), 
			(timber[r.randi() % timber.size()] as Color).lightened(r.randf_range(-0.05, 0.15)), r.randf() * TAU, 
			r.randf_range(0.0, 0.25)])
	for i in clampi(int(area / 6.0), 6, 16):
		_plan.append([1, _spot_xz_r(r, 0.2), r.randf_range(0.2, 0.55), Vector2(0.05, 0.035), 
			splinter.darkened(r.randf_range(0.0, 0.2)), r.randf() * TAU, r.randf_range(0.2, 0.9)])



func _spot_xz_r(r: RandomNumberGenerator, inset: float) -> Vector2:
	var p: Rect2 = _parts[r.randi() % _parts.size()]
	var q: = p.grow( - minf(inset + 1.0, minf(p.size.x, p.size.y) * 0.3))
	return Vector2(r.randf_range(q.position.x, q.end.x), r.randf_range(q.position.y, q.end.y))



func _deal_turns() -> void :
	for p: Array in _plan:
		p.append(_rng.randf() * TAU)
		p.append(_rng.randf_range(-1.0, 1.0))
		p.append(_rng.randf_range(-1.0, 1.0))
		p.append(_rng.randi())




func _plan_barn() -> void :
	var straw: = Color(0.62, 0.53, 0.38)
	var timber: = BuildingGen.COUNTRY_TIMBER_LIGHT.lightened(0.15)
	var area: = 0.0
	var perim: = 0.0
	for r: Rect2 in _parts:
		area += r.get_area()
		perim += 2.0 * (r.size.x + r.size.y)

	for i in clampi(int(area * 0.42), 12, 90):
		_plan.append([1, _spot_xz(0.6, 1.4), _rng.randf_range(0.7, 3.2), Vector2(_rng.randf_range(0.13, 0.27), 
			_rng.randf_range(0.024, 0.04)), _wall.darkened(_rng.randf_range(-0.1, 0.25)), _rng.randf() * TAU, 
			_rng.randf_range(0.0, 0.32)])

	for i in clampi(int(perim * 0.09), 3, 16):
		var size: = Vector3(_rng.randf_range(0.9, 2.0), 0.06, _rng.randf_range(0.6, 1.3))
		_plan.append([0, _spot_xz(0.85, 1.6, true), size, 0.04, K.TIMBER, 0, _wall.darkened(_rng.randf_range(0.0, 0.15)), 
			_wall.darkened(0.3), _rng.randf_range(0.1, 0.7)])

	for i in clampi(int(area * 0.08), 4, 14):
		var size2: = Vector3(_rng.randf_range(0.6, 1.4), 0.03, _rng.randf_range(0.5, 1.2))
		_plan.append([0, _spot_xz(0.2, 0.0), size2, 0.0, K.ROOF, 0, _roof_col.darkened(_rng.randf_range(0.0, 0.2)), 
			_roof_col.darkened(0.3), _rng.randf_range(0.1, 0.6)])

	for i in clampi(int(area * 0.12), 4, 24):
		var s: = _rng.randf_range(0.35, 0.95)
		var size3: = Vector3(s, s * _rng.randf_range(0.3, 0.55), s * _rng.randf_range(0.7, 1.2))
		_plan.append([0, _spot_xz(0.3, 0.6), size3, 0.4, K.PLASTER, 0, straw.darkened(_rng.randf_range(-0.05, 0.25)), 
			straw.darkened(0.3), -1.0])

	for p: Array in _piles:
		var c: Vector3 = p[0]
		var sz: Vector3 = p[1]
		var r: = Rect2(c.x - sz.x * 0.5, c.z - sz.z * 0.5, sz.x, sz.z).grow(0.25)
		for i in int(6.0 + sz.x * sz.z * 1.2):
			var xz: = Vector2(_rng.randf_range(r.position.x, r.end.x), _rng.randf_range(r.position.y, r.end.y))
			_plan.append([1, xz, _rng.randf_range(0.8, 2.6), Vector2(_rng.randf_range(0.13, 0.26), 0.035), 
				_wall.darkened(_rng.randf_range(-0.05, 0.3)), _rng.randf() * TAU, _rng.randf_range(0.05, 0.6)])
		var xz2: = Vector2(_rng.randf_range(r.position.x, r.end.x), _rng.randf_range(r.position.y, r.end.y))
		_plan.append([1, xz2, _rng.randf_range(1.8, 3.4), Vector2(0.2, 0.2), timber.darkened(_rng.randf_range(0.0, 0.4)), 
			_rng.randf() * TAU, _rng.randf_range(0.15, 0.6)])
		var xz3: = Vector2(_rng.randf_range(r.position.x, r.end.x), _rng.randf_range(r.position.y, r.end.y))
		_plan.append([0, xz3, Vector3(_rng.randf_range(0.7, 1.3), 0.03, _rng.randf_range(0.5, 1.0)), 0.0, K.ROOF, 0, 
			_roof_col.darkened(_rng.randf_range(0.0, 0.2)), _roof_col.darkened(0.3), _rng.randf_range(0.2, 0.7)])

	for i in clampi(int(area / 9.0), 3, 12):
		_plan.append([1, _spot_xz(0.4, 0.3), _rng.randf_range(2.0, 4.2), Vector2(_rng.randf_range(0.16, 0.22), 
			_rng.randf_range(0.16, 0.24)), timber.darkened(_rng.randf_range(0.0, 0.45)), _rng.randf() * TAU, 
			_rng.randf_range(0.15, 0.7)])




func _spot_xz(out: float, reach: float, walls: = false) -> Vector2:
	var r: Rect2 = _parts[_rng.randi() % _parts.size()]
	var x: = 0.0
	var z: = 0.0
	for tries in 6:
		x = _rng.randf_range(r.position.x, r.end.x)
		z = _rng.randf_range(r.position.y, r.end.y)
		if walls or _rng.randf() < out:

			var dl: = [x - r.position.x, r.end.x - x, z - r.position.y, r.end.y - z]
			var m: = 0
			for k in 4:
				if float(dl[k]) < float(dl[m]):
					m = k
			var off: = _rng.randf_range(-0.6, reach)
			match m:
				0:
					x = r.position.x - off
				1:
					x = r.end.x + off
				2:
					z = r.position.y - off
				_:
					z = r.end.y + off
		if _inside(x, z) > - SPILL * 1.2:
			break
	return Vector2(x, z)



func _place(p: Array) -> void :
	var xz: Vector2 = p[1]
	var at: = Vector3(xz.x, _surface(xz.x, xz.y), xz.y)
	if TRENCH_CUT.over(_runs, at):
		return
	for o: Rect2 in _others:
		if o.grow(0.3).has_point(xz):
			return
	var n: = p.size()
	var jit: = PackedFloat32Array([p[n - 4], p[n - 3], p[n - 2]])
	var seed_v: int = p[n - 1]
	if int(p[0]) == 0:
		_lump(at, p[2], p[3], p[4], p[5], p[6], p[7], p[8], jit, seed_v)
	else:
		_beam(at, p[2], p[3], p[4], p[5], p[6])





func _lump(at: Vector3, size: Vector3, jit: float, top_kind: int, layer: int, top_col: Color, col: Color, tip: float, 
		turn: PackedFloat32Array, seed_v: int) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = seed_v
	if tip < 0.0:
		tip = r.randf_range(0.0, 0.7)
	var basis: = Basis(Vector3.UP, turn[0]) * Basis(Vector3.RIGHT, turn[1] * tip)\
	* Basis(Vector3.FORWARD, turn[2] * tip * 0.6)
	var mid: = at + Vector3(0.0, size.y * 0.15 - 0.02, 0.0)
	var cs: Array[Vector3] = []
	for k in 8:
		var o: = Vector3(size.x * (0.5 if k & 1 else -0.5), size.y * (0.5 if k & 2 else -0.5), 
			size.z * (0.5 if k & 4 else -0.5))
		o *= Vector3(1.0 + r.randf_range( - jit, jit), 1.0 + r.randf_range( - jit, jit), 1.0 + r.randf_range( - jit, jit))
		cs.append(mid + basis * o)

	var faces: = [[2, 3, 7, 6], [0, 4, 5, 1], [0, 2, 6, 4], [1, 5, 7, 3], [0, 1, 3, 2], [4, 6, 7, 5]]
	for f in 6:
		var q: Array = faces[f]
		var kf: = top_kind if f == 0 else K.MASONRY
		var cf: = top_col if f == 0 else col
		var lf: = layer if kf == K.MASONRY else 0
		_E.face(cs[q[0]], cs[q[1]], cs[q[2]], cs[q[3]], mid, kf, lf, cf)





func _beam(at: Vector3, length: float, sec: Vector2, col: Color, yaw: float, rise: float) -> void :
	var dir: = Vector3(cos(yaw), 0.0, sin(yaw))
	var axis: = (dir * cos(rise) + Vector3.UP * sin(rise)).normalized()
	var a: = at + Vector3(0.0, -0.12, 0.0)
	var b: = a + axis * length
	var far_top: = _surface(b.x, b.z)
	if b.y < far_top + 0.05:
		b.y = far_top + 0.05
		axis = (b - a).normalized()
	var side: = axis.cross(Vector3.UP)
	if side.length_squared() < 0.01:
		side = Vector3.RIGHT
	side = side.normalized() * sec.x * 0.5
	var up: = side.cross(axis).normalized() * sec.y * 0.5
	var cs: Array[Vector3] = []
	for k in 8:
		var e: = b if k & 1 else a
		cs.append(e + (side if k & 2 else - side) + (up if k & 4 else - up))
	var mid: = (a + b) * 0.5
	var faces: = [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]
	for f in 6:
		var q: Array = faces[f]
		var nf: = (cs[q[1]] - cs[q[0]]).cross(cs[q[2]] - cs[q[0]]).normalized()
		var w: = nf.cross(axis).normalized() if absf(nf.dot(axis)) < 0.9 else side.normalized()
		_E.face(cs[q[0]], cs[q[1]], cs[q[2]], cs[q[3]], mid, K.TIMBER, 0, col, axis, w)
