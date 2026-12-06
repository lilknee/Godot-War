class_name TrenchRuns
extends Node3D











































const RES: = 0.5

const TILE: = 32.0

const TN: = 64
const NODES: = 65

const CHUNK: = 2


const BAND: = 3.4
const DEPTH: = TrenchNet.DEPTH


const DECK_ISO: = 0.35





const BLEND: = 1.0




const KIND_REVET: = 0.64


const SIMPLIFY: = 0.035
const STATION: = 0.6



const FILLET: = 0.2
const BATTER: = 0.07
const LIP_DROP: = 0.11




const LIP_FLAT: = 0.3
const LIP_REACH: = 0.58
const LIP_SINK: = 0.004



const EARTH_FRONT: = 2.45

const BANK_SINK: = 0.22






const WOBBLE: = 0.12







const COL_FACE: = Color(0.118, 0.088, 0.06)
const COL_FOOT: = Color(0.09, 0.068, 0.048)
const COL_FILLET: = Color(0.128, 0.098, 0.068)
const COL_FLOOR: = Color(0.08, 0.064, 0.048)





const SUNLIT: = 0.6
const BOARD_FRONT: = 0.4
const BOARD_BACK: = 0.16
const BOARD_PIT: = 0.5
const BOARD_PATCH: = 4.5










static var look_on: = not UserArgs.args.has("--oldtrenchlook")





const KIND_SWEPT: = 0.12
const KIND_FLOOR: = 0.18
const KIND_WATTLE: = 0.625
const KIND_SHEET: = 0.655


const KIND_POST: = 0.207



const PLANK_PITCH: = 0.36
const PLANK_STRETCH: = 5.0
const PLANK_GAPS: = 0.62

var half: = 736.0

var nt: = 46
var works: FrontWorks = null

var loops: Array[PackedVector2Array] = []

var build_ms: = PackedFloat32Array()
var verts: = 0

var _f: = {}
var _near: = {}








var _pieces: Array = []
var _tile_pieces: = {}
var _f2: = {}
var _near2: = {}
var _raw: Array[PackedVector2Array] = []


var _raw_closed: = PackedByteArray()
var _loop_closed: = PackedByteArray()

var _chunk_st: = {}




var _chunk_sites: = {}
var _chunk_steps: = {}
var _chunk_raw: = {}
var _chunk_nodes: = {}
var _chunk_verts: = {}

var _run_boxes: Array[Rect2] = []



var _extra: = {}

var _synth: Array = []

var _last_mat: Material = null
var _last_rects: Array = []
var _bufs: = {}
var _holes: Array = []
var _deck_meshes: Array[MeshInstance3D] = []
var _seed: = 0
var _style: = 0


var _sunlit: = SUNLIT
var _mat: ShaderMaterial = null



var _sec_fillet: = FILLET
var _sec_batter: = BATTER
var _sec_drop: = LIP_DROP
var _sec_mid: = 0.5
var _sec_sod: = 0.0





class Buf extends RefCounted:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()






	var uv: = PackedVector2Array()
	var uv_on: = false



	var cut: = PackedInt32Array()
	var far: = PackedInt32Array()




	func quad_full(a: Vector3, b: Vector3, c: Vector3, d: Vector3, na: Vector3, 
			nb: Vector3, nc: Vector3, nd: Vector3, ca: Color, cb: Color, cc: Color, 
			cd: Color, ua: Vector2, ub: Vector2, uc: Vector2, ud: Vector2, 
			want: Vector3, kind: float) -> void :
		var fn: = (b - a).cross(d - a)
		if fn.length_squared() < 1e-12:
			return
		var sa: = _shade(ca, na, kind)
		var sb: = _shade(cb, nb, kind)
		var sc: = _shade(cc, nc, kind)
		var sd: = _shade(cd, nd, kind)
		if fn.dot(want) > 0.0:
			_put_f(a, c, b, na, nc, nb, sa, sc, sb, ua, uc, ub)
			_put_f(a, d, c, na, nd, nc, sa, sd, sc, ua, ud, uc)
		else:
			_put_f(a, b, c, na, nb, nc, sa, sb, sc, ua, ub, uc)
			_put_f(a, c, d, na, nc, nd, sa, sc, sd, ua, uc, ud)

	func _put_f(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, 
			nc: Vector3, fa: Color, fb: Color, fc: Color, ua: Vector2, ub: Vector2, 
			uc: Vector2) -> void :
		v.append(a)
		v.append(b)
		v.append(c)
		n.append(na)
		n.append(nb)
		n.append(nc)
		cl.append(fa)
		cl.append(fb)
		cl.append(fc)
		if uv_on:
			uv.append(ua)
			uv.append(ub)
			uv.append(uc)


	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, 
			want: Vector3, kind: float) -> void :
		var fn: = (b - a).cross(d - a)
		if fn.length_squared() < 1e-12:
			return
		fn = fn.normalized()
		var toward: = fn.dot(want) > 0.0
		var sn: = fn if toward else - fn
		var fc: = _shade(col, sn, kind)


		if toward:
			_put(a, c, b, sn, fc)
			_put(a, d, c, sn, fc)
		else:
			_put(a, b, c, sn, fc)
			_put(a, c, d, sn, fc)





	func quad_n(a: Vector3, b: Vector3, c: Vector3, d: Vector3, na: Vector3, 
			nb: Vector3, nc: Vector3, nd: Vector3, col: Color, want: Vector3, 
			kind: float) -> void :
		var fn: = (b - a).cross(d - a)
		if fn.length_squared() < 1e-12:
			return
		fn = fn.normalized()
		var toward: = fn.dot(want) > 0.0
		var fc: = _shade(col, fn if toward else - fn, kind)
		if toward:
			_put_n(a, c, b, na, nc, nb, fc)
			_put_n(a, d, c, na, nd, nc, fc)
		else:
			_put_n(a, b, c, na, nb, nc, fc)
			_put_n(a, c, d, na, nc, nd, fc)

	func _put_n(a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, 
			nc: Vector3, fc: Color) -> void :
		v.append(a)
		v.append(b)
		v.append(c)
		n.append(na)
		n.append(nb)
		n.append(nc)
		cl.append(fc)
		cl.append(fc)
		cl.append(fc)
		if uv_on:
			uv.append(Vector2.ZERO)
			uv.append(Vector2.ZERO)
			uv.append(Vector2.ZERO)

	func tri(a: Vector3, b: Vector3, c: Vector3, col: Color, want: Vector3, 
			kind: float) -> void :
		var fn: = (b - a).cross(c - a)
		if fn.length_squared() < 1e-12:
			return
		fn = fn.normalized()
		var toward: = fn.dot(want) > 0.0
		var sn: = fn if toward else - fn
		var fc: = _shade(col, sn, kind)
		if toward:
			_put(a, c, b, sn, fc)
		else:
			_put(a, b, c, sn, fc)


	func box(centre: Vector3, size: Vector3, col: Color, basis: Basis, 
			kind: float) -> void :
		var h: = size * 0.5
		const FACES: = [
			[Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(0, 1, 0)], 
			[Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, 1, 0)], 
			[Vector3(0, 1, 0), Vector3(1, 0, 0), Vector3(0, 0, 1)], 
			[Vector3(0, -1, 0), Vector3(1, 0, 0), Vector3(0, 0, -1)], 
			[Vector3(0, 0, 1), Vector3(-1, 0, 0), Vector3(0, 1, 0)], 
			[Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 1, 0)], 
		]
		for f in FACES:
			var fn: Vector3 = f[0]
			var fu: Vector3 = f[1]
			var fv: Vector3 = f[2]
			var o: = fn * (fn.abs() * h)
			var a: = o - fu * (fu.abs() * h) - fv * (fv.abs() * h)
			var b: = o + fu * (fu.abs() * h) - fv * (fv.abs() * h)
			var d: = o + fu * (fu.abs() * h) + fv * (fv.abs() * h)
			var e: = o - fu * (fu.abs() * h) + fv * (fv.abs() * h)
			var wn: = (basis * fn).normalized()
			var fc: = _shade(col, wn, kind)
			_put(centre + basis * a, centre + basis * b, centre + basis * d, wn, fc)
			_put(centre + basis * a, centre + basis * d, centre + basis * e, wn, fc)

	func _put(a: Vector3, b: Vector3, c: Vector3, sn: Vector3, fc: Color) -> void :
		v.append(a)
		v.append(b)
		v.append(c)
		n.append(sn)
		n.append(sn)
		n.append(sn)
		cl.append(fc)
		cl.append(fc)
		cl.append(fc)
		if uv_on:
			uv.append(Vector2.ZERO)
			uv.append(Vector2.ZERO)
			uv.append(Vector2.ZERO)



	static func _shade(col: Color, sn: Vector3, kind: float) -> Color:
		var s: = 0.78 + 0.22 * clampf(sn.dot(Vector3(0.35, 0.86, 0.36)), 0.0, 1.0)
		return Color(col.r * s, col.g * s, col.b * s, kind)








static var sand_on: = not UserArgs.args.has("--notrenchsand")





static func winterise(mat: ShaderMaterial, style_v: int) -> void :
	if mat == null:
		return
	mat.set_shader_parameter("snow_cover", 
		1.0 if style_v == MatchConfig.Style.SNOW else 0.0)
	mat.set_shader_parameter("sand_cover", 
		1.0 if style_v == MatchConfig.Style.DESERT and sand_on else 0.0)








	var desert: = style_v == MatchConfig.Style.DESERT
	var snow: = style_v == MatchConfig.Style.SNOW
	var grass: = style_v == MatchConfig.Style.GRASS
	mat.set_shader_parameter("trench_detail", 1.0 if look_on else 0.0)
	mat.set_shader_parameter("dug_roots", 0.0 if desert else (0.55 if grass else 0.35))
	mat.set_shader_parameter("dug_roots_m", 0.06 if grass else 0.03)
	mat.set_shader_parameter("dug_topsoil", 0.3 if desert else 0.85)
	mat.set_shader_parameter("dug_topsoil_h", 0.3 if grass else 0.26)
	mat.set_shader_parameter("dug_damp", 0.25 if desert else 0.7)
	mat.set_shader_parameter("floor_puddle", 0.0 if desert else 0.6)
	mat.set_shader_parameter("puddle_ice", 1.0 if snow else 0.0)
	mat.set_shader_parameter("face_rime", 0.2 if snow else 0.0)
	mat.set_shader_parameter("face_runnel", 0.3 if desert else 0.45)

	mat.set_shader_parameter("post_snow", 0.58 if snow else 0.0)
	mat.set_shader_parameter("post_straw_amt", 0.28 if desert else (0.5 if snow else 0.6))


	if BloodField.current != null:
		BloodField.current.apply_to(mat)


func build(w: FrontWorks, map_half: float, map_seed: int, style_v: = 0) -> void :
	works = w



	works_dressed_to = w.runs.size() if (REAL_EAST.works_dressed() and (w is VillageWorks or EastTowns.active())) else 0
	half = map_half
	_style = style_v
	_sunlit = 1.0 if style_v == MatchConfig.Style.DESERT else SUNLIT
	_section_style()
	nt = int(ceil(half * 2.0 / TILE))
	_seed = map_seed
	var t0: = Time.get_ticks_usec()
	_rasterise()
	var t1: = Time.get_ticks_usec()
	_bufs.clear()
	loops.clear()
	_raw.clear()
	_raw_closed = PackedByteArray()
	_loop_closed = PackedByteArray()
	_chunk_st.clear()
	_chunk_sites.clear()
	_chunk_steps.clear()
	_chunk_raw.clear()
	_bend_geo.clear()
	bend_fail.clear()
	_run_boxes = _run_bounds()
	_st_pos = PackedVector2Array()
	_st_nrm = PackedVector2Array()
	_st_run = PackedInt32Array()
	_st_loop = PackedInt32Array()
	_st_prof = PackedFloat32Array()
	_st_board = PackedByteArray()



	var trace_us: = 0
	var chunks: = {}
	for k: Vector2i in _f:
		chunks[Vector2i(k.x / CHUNK, k.y / CHUNK)] = true
	for ck: Vector2i in chunks:
		trace_us += _gen_chunk(ck)
	_index_stations()
	_index_dug()
	var t3: = Time.get_ticks_usec()
	_commit()
	_holes = _hole_rects()
	build_ms = PackedFloat32Array([(t1 - t0) / 1000.0, trace_us / 1000.0, 
		(t3 - t1 - trace_us) / 1000.0, (Time.get_ticks_usec() - t3) / 1000.0])






func _section_style() -> void :
	_sec_fillet = FILLET
	_sec_batter = BATTER
	_sec_drop = LIP_DROP
	_sec_mid = 0.5
	_sec_sod = 0.0
	if not look_on:
		return
	match _style:
		MatchConfig.Style.DESERT:
			_sec_fillet = 0.3
			_sec_batter = 0.09
			_sec_drop = 0.13
			_sec_mid = 0.85
		MatchConfig.Style.SNOW:
			_sec_fillet = 0.16
			_sec_batter = 0.055
			_sec_drop = 0.09
		MatchConfig.Style.GRASS:
			_sec_sod = 1.0








func _gen_chunk(ck: Vector2i) -> int:
	_chunk_ver[ck] = int(_chunk_ver.get(ck, 0)) + 1
	_bufs.erase(ck)
	_bufs_floor.erase(ck)
	_bufs_detail.erase(ck)
	_bufs_lip.erase(ck)
	_bags_detail.erase(ck)
	_gen_ck = ck
	var s0: = _st_pos.size()
	var ts: = Time.get_ticks_usec()
	var pieces: = _trace_chunk(ck)
	var traced: = Time.get_ticks_usec() - ts
	var raws: = PackedInt32Array()
	for pc: Array in pieces:
		var raw: PackedVector2Array = pc[0]
		var closed: bool = pc[1]
		raws.append(_raw.size())
		_raw.append(raw)
		_raw_closed.append(1 if closed else 0)
		var pts: = _resample(_simplify(raw), STATION) if closed\
		else _resample_open(_simplify_open(raw), STATION)
		if pts.size() < (4 if closed else 2):
			continue
		loops.append(pts)
		_loop_closed.append(1 if closed else 0)
		_sweep(pts, closed, loops.size() - 1, ck)
	var s1: = _st_pos.size()
	_chunk_st[ck] = Vector2i(s0, s1)
	_chunk_raw[ck] = raws
	var sites: = _site_slots(s0, s1)
	_chunk_sites[ck] = sites
	_chunk_steps[ck] = _fire_steps(sites, ck)

	if logs_on and not debug_bands:
		_dress(s0, s1, sites)
	_posts(s0, s1, sites, ck)
	_litter(s0, s1, sites, ck)
	_pit_bags(s0, s1, ck)
	_floors(ck)
	_duckboards(ck)
	_dugout_roofs(ck)
	return traced


func _run_bounds() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for r: FrontWorks.Run in works.runs:
		var lo: = Vector2(INF, INF)
		var hi: = Vector2( - INF, - INF)
		for q in r.pts:
			lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
			hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
		out.append(Rect2(lo, hi - lo) if lo.x != INF else Rect2())
	return out






func facing_run(p: Vector2) -> int:
	_ensure_synth()
	return works.runs.size() + (0 if p.dot(_front_n()) < 0.0 else 1)



func _front_n() -> Vector2:
	if works != null and works._farm != null:
		return works._farm.n


	return TrenchBrush.enemy_front(get_parent() as Arena, 0)




func _ensure_synth() -> void :
	var n: = _front_n()
	while _synth.size() < 2:
		var r: = FrontWorks.Run.new()
		r.kind = FrontWorks.Kind.FIRE
		r.width = TrenchNet.CHANNEL
		r.front = n if _synth.is_empty() else - n
		_synth.append(r)



func _run(ri: int) -> FrontWorks.Run:
	return works.runs[ri] if ri < works.runs.size() else _synth[ri - works.runs.size()]



func _chunk_of(p: Vector2) -> Vector2i:
	var span: = TILE * float(CHUNK)
	return Vector2i(int(floor((p.x + half) / span)), int(floor((p.y + half) / span)))






func set_extra(boxes: Dictionary) -> float:
	var t0: = Time.get_ticks_usec()
	var changed: = Rect2()
	var any: = false
	for key in _extra:
		if not boxes.has(key) or not _same_box(boxes[key], _extra[key]):
			var add: = _piece_rect([2, 0, _extra[key][0]])
			changed = changed.merge(add) if any else add
			any = true
	for key in boxes:
		if not _extra.has(key) or not _same_box(boxes[key], _extra[key]):
			var add: = _piece_rect([2, 0, boxes[key][0]])
			changed = changed.merge(add) if any else add
			any = true
	if not any:
		return 0.0
	_extra = boxes.duplicate()
	_update_rect(changed)
	return (Time.get_ticks_usec() - t0) / 1000.0


static func _same_box(a: Array, b: Array) -> bool:
	return int(a[1]) == int(b[1]) and (a[0] as PackedVector2Array) == (b[0] as PackedVector2Array)














func painted_from() -> int:
	return works.runs.size() + 2


func is_painted(ri: int) -> bool:
	return ri >= painted_from()



func add_run(r: FrontWorks.Run) -> int:
	_ensure_synth()
	_synth.append(r)
	var ri: = works.runs.size() + _synth.size() - 1
	while _run_boxes.size() < ri:
		_run_boxes.append(Rect2())
	_run_boxes.append(_box_of(r.pts))
	return ri


static func _box_of(pts: PackedVector2Array) -> Rect2:
	if pts.is_empty():
		return Rect2()
	var lo: = pts[0]
	var hi: = pts[0]
	for q in pts:
		lo = Vector2(minf(lo.x, q.x), minf(lo.y, q.y))
		hi = Vector2(maxf(hi.x, q.x), maxf(hi.y, q.y))
	return Rect2(lo, hi - lo)






func add_pieces(ri: int, pts: PackedVector2Array) -> Rect2:
	var run: = _run(ri)
	var recs: Array = []
	match run.kind:
		FrontWorks.Kind.PIT:
			recs.append([1, ri, _centroid(pts), FrontWorks.PIT_R])
		FrontWorks.Kind.DUGOUT:
			recs.append([2, ri, pts])

		FrontWorks.Kind.POST:
			for i in mini(pts.size() / 2, FrontWorks.POST_HW.size()):
				recs.append([0, ri, pts[i * 2], pts[i * 2 + 1], FrontWorks.POST_HW[i]])
		_:
			for i in pts.size() - 1:
				if pts[i].distance_squared_to(pts[i + 1]) > 1e-06:
					recs.append([0, ri, pts[i], pts[i + 1], run.width * 0.5])
	var out: = Rect2()
	var any: = false
	for rec: Array in recs:
		var r: = _file_piece(rec)
		out = out.merge(r) if any else r
		any = true
	return out





func _file_piece(rec: Array) -> Rect2:
	var idx: = _pieces.size()
	_pieces.append(rec)
	var r: = _piece_rect(rec)
	var tx0: = clampi(int(floor((r.position.x + half) / TILE)), 0, nt - 1)
	var tx1: = clampi(int(floor((r.end.x + half) / TILE)), 0, nt - 1)
	var tz0: = clampi(int(floor((r.position.y + half) / TILE)), 0, nt - 1)
	var tz1: = clampi(int(floor((r.end.y + half) / TILE)), 0, nt - 1)
	for tz in range(tz0, tz1 + 1):
		for tx in range(tx0, tx1 + 1):
			var k: = Vector2i(tx, tz)
			if not _tile_pieces.has(k):
				_tile_pieces[k] = []
			(_tile_pieces[k] as Array).append(idx)
	return r




func remove_run(ri: int) -> Rect2:
	var out: = Rect2()
	var any: = false
	for idx in _pieces.size():
		var rec: Array = _pieces[idx]
		if int(rec[0]) < 0 or int(rec[1]) != ri:
			continue
		var r: = _piece_rect(rec)
		out = out.merge(r) if any else r
		any = true
		_pieces[idx] = [-1, ri]
	if ri < _run_boxes.size():
		_run_boxes[ri] = Rect2()
	if is_painted(ri):
		_run(ri).pts = PackedVector2Array()
	return out






func cut(r: Rect2) -> Array:
	var t0: = Time.get_ticks_usec()
	var had: = _f.size()
	_update_rect(r)
	return [(Time.get_ticks_usec() - t0) / 1000.0, _f.size() - had]







const RIDGE_DEEP: = 1.55


func ridge_point(p: Vector2, reach: float) -> Vector2:
	if sdf(p.x, p.y) >= reach:
		return Vector2.INF
	var q: = p
	for _i in 60:
		var here: = sdf(q.x, q.y)


		if here < - RIDGE_DEEP:
			break
		var g: = normal_at(q.x, q.y)
		if g == Vector2.ZERO:
			break
		var step: = clampf(here * 0.5, 0.1, 0.5) if here > 0.0 else 0.12
		var nq: = q - g * step
		if sdf(nq.x, nq.y) >= here - 0.004:
			break
		q = nq
	return q










static var log_on: = UserArgs.args.has("--log")








static var band_keep_on: = not UserArgs.args.has("--oldbandtiles")

static var untaken: = 0


func _update_rect(r: Rect2) -> void :
	var _u0: = Time.get_ticks_usec()
	var _us: = PackedInt32Array()
	_us.resize(12)
	_update_rect_inner(r, _us)
	var _tot: = Time.get_ticks_usec() - _u0
	if log_on and _tot > 4000:
		print("[runs] update %.1f ms: alloc %.1f pieces %.1f boxes %.1f blend %.1f chunks %.1f(%d: gen %.1f commit %.1f) verts %.1f dug %.1f tex %.1f deck %.1f holes+stations %.1f" % [
			_tot * 0.001, _us[0] * 0.001, _us[1] * 0.001, _us[2] * 0.001, _us[3] * 0.001, 
			_us[4] * 0.001, _us[9], _us[10] * 0.001, _us[11] * 0.001, _us[5] * 0.001, _us[6] * 0.001, _us[7] * 0.001, 
			_us[8] * 0.001, (_tot - _us[0] - _us[1] - _us[2] - _us[3] - _us[4] - _us[5] - _us[6] - _us[7] - _us[8]) * 0.001])








static var cut_index_on: bool = not SpeedSwitch.old("cutindex")

var _st_indexed: = false

static var reindexed: = 0


func _update_rect_inner(r: Rect2, _us: PackedInt32Array) -> void :
	var _t: = Time.get_ticks_usec()
	var tiles_before: = _f.size()
	var dirty: = {}
	var tx0: = clampi(int(floor((r.position.x + half) / TILE)), 0, nt - 1)
	var tx1: = clampi(int(floor((r.end.x + half) / TILE)), 0, nt - 1)
	var tz0: = clampi(int(floor((r.position.y + half) / TILE)), 0, nt - 1)
	var tz1: = clampi(int(floor((r.end.y + half) / TILE)), 0, nt - 1)
	for tz in range(tz0, tz1 + 1):
		for tx in range(tx0, tx1 + 1):
			dirty[Vector2i(tx, tz)] = true

	var fresh: = {}
	for k: Vector2i in dirty:
		if not _f.has(k):
			fresh[k] = true
	for k: Vector2i in dirty:
		var f: = PackedFloat32Array()
		f.resize(NODES * NODES)
		f.fill(BAND)
		var nr: = PackedInt32Array()
		nr.resize(NODES * NODES)
		nr.fill(-1)
		_f[k] = f
		_near[k] = nr
		_f2[k] = f.duplicate()
		_near2[k] = nr.duplicate()
	_us[0] = Time.get_ticks_usec() - _t
	_t = Time.get_ticks_usec()
	var pieces: = {}
	for k: Vector2i in dirty:
		for idx in _tile_pieces.get(k, []):
			pieces[idx] = true
	for idx in pieces:
		_stamp_piece(_pieces[idx], dirty)
	_us[1] = Time.get_ticks_usec() - _t
	_t = Time.get_ticks_usec()
	var reach: = r.grow(TILE)
	for key in _extra:
		var e: Array = _extra[key]
		if _piece_rect([2, 0, e[0]]).intersects(reach):
			_stamp_box(e[0], int(e[1]), dirty)
	_us[2] = Time.get_ticks_usec() - _t
	_t = Time.get_ticks_usec()



	if band_keep_on:
		for k: Vector2i in fresh:
			var f: PackedFloat32Array = _f[k]
			if f.count(BAND) == f.size():
				_f.erase(k)
				_near.erase(k)
				_f2.erase(k)
				_near2.erase(k)
				dirty.erase(k)
				untaken += 1

	if not dirty.is_empty():
		_blend_pairs(dirty)
		_roughen(dirty)
		_top_field(dirty)
	else:
		_f2.clear()
		_near2.clear()
	_us[3] = Time.get_ticks_usec() - _t
	_t = Time.get_ticks_usec()


	var grown: = r.grow(EARTH_FRONT + 0.5)
	var chunks: = {}
	for k: Vector2i in _f:
		var ck: = Vector2i(k.x / CHUNK, k.y / CHUNK)
		if not chunks.has(ck) and _chunk_rect(ck).intersects(grown):
			chunks[ck] = true

	var old_st: = {}
	if cut_index_on:
		for ck: Vector2i in chunks:
			old_st[ck] = _chunk_st.get(ck, Vector2i(-1, -1))
	for ck: Vector2i in chunks:
		var tg: = Time.get_ticks_usec()
		_gen_chunk(ck)
		_file_walls_chunk(ck)
		var tc: = Time.get_ticks_usec()
		_us[10] += tc - tg
		_commit_chunk(ck)
		_us[11] += Time.get_ticks_usec() - tc
	_us[4] = Time.get_ticks_usec() - _t
	_us[9] = chunks.size()
	_t = Time.get_ticks_usec()
	_count_verts()
	_us[5] = Time.get_ticks_usec() - _t
	_t = Time.get_ticks_usec()
	for k: Vector2i in dirty:
		var have: Array = _deck_tiles.get(k, [])
		if not have.is_empty():
			have[2] = -1
		_index_dug_tile(k)
		if _dug_px > 0:
			_bake_dug_tile(k)
	_gather_dead()
	_us[6] = Time.get_ticks_usec() - _t
	_t = Time.get_ticks_usec()
	if _dug_tex != null:
		_dug_tex.update(Image.create_from_data(_dug_px, _dug_px, false, 
			Image.FORMAT_R8, _dug_bytes))


	if _dug_tex == null and not _f.is_empty():
		for m in _dug_mats:
			apply_to(m)
	_us[7] = Time.get_ticks_usec() - _t
	_t = Time.get_ticks_usec()
	if _last_mat != null:
		lay_deck(_last_mat, _last_rects)
	_us[8] = Time.get_ticks_usec() - _t
	if not cut_index_on or _f.size() != tiles_before:
		_holes = _hole_rects()
	if cut_index_on and _st_indexed:
		_reindex_chunks(old_st)
	else:
		_index_stations()
	_dead_cells_n = -1

	_g_ok = false
	_gp = PackedVector2Array()



func _chunk_rect(ck: Vector2i) -> Rect2:
	var span: = TILE * float(CHUNK)
	return Rect2( - half + float(ck.x) * span, - half + float(ck.y) * span, span, span)


func summary() -> String:
	var wall: = 0.0
	var closed_n: = 0
	for li in loops.size():
		var l: = loops[li]
		var closed: = _loop_closed[li] == 1
		if closed:
			closed_n += 1
		for i in (l.size() if closed else l.size() - 1):
			wall += l[i].distance_to(l[(i + 1) % l.size()])
	return "trench runs: %d walls (%d loops, %d pieces between chunk lines), %.0f m of cut face, %d tiles, %d verts (%d floor, %d detail); "\
	%[loops.size(), closed_n, loops.size() - closed_n, wall, _f.size(), verts, 
		verts_floor, verts_detail]\
		+ "rasterise %.0f  trace %.0f  dress %.0f  commit %.0f ms"\
		%[build_ms[0], build_ms[1], build_ms[2], build_ms[3]]




func _rasterise() -> void :
	_f.clear()
	_near.clear()
	_ft.clear()
	_ft_mark.clear()
	_blent.clear()
	_pieces.clear()
	_tile_pieces.clear()
	for ri in works.runs.size():
		var r: FrontWorks.Run = _run(ri)
		if r.closed:
			if r.kind == FrontWorks.Kind.PIT:
				_stamp_piece([1, ri, _centroid(r.pts), FrontWorks.PIT_R])
			else:
				_stamp_piece([2, ri, r.pts])
			continue
		var hw: = r.width * 0.5
		for i in r.pts.size() - 1:
			_stamp_piece([0, ri, r.pts[i], r.pts[i + 1], hw])
	_blend_pairs()
	_roughen()
	_top_field()





func _stamp_piece(rec: Array, only: = {}) -> void :

	if int(rec[0]) < 0:
		return
	if only.is_empty():
		var idx: = _pieces.size()
		_pieces.append(rec)
		var r: = _piece_rect(rec)
		var tx0: = clampi(int(floor((r.position.x + half) / TILE)), 0, nt - 1)
		var tx1: = clampi(int(floor((r.end.x + half) / TILE)), 0, nt - 1)
		var tz0: = clampi(int(floor((r.position.y + half) / TILE)), 0, nt - 1)
		var tz1: = clampi(int(floor((r.end.y + half) / TILE)), 0, nt - 1)
		for tz in range(tz0, tz1 + 1):
			for tx in range(tx0, tx1 + 1):
				var k: = Vector2i(tx, tz)
				if not _tile_pieces.has(k):
					_tile_pieces[k] = []
				(_tile_pieces[k] as Array).append(idx)
	match int(rec[0]):
		0:
			_stamp_segment(rec[2], rec[3], float(rec[4]), int(rec[1]), only)
		1:
			_stamp_disc(rec[2], float(rec[3]), int(rec[1]), only)
		_:
			_stamp_box(rec[2], int(rec[1]), only)




func _piece_rect(rec: Array) -> Rect2:
	if int(rec[0]) < 0:
		return Rect2()
	match int(rec[0]):
		0:
			var a: Vector2 = rec[2]
			var b: Vector2 = rec[3]
			var reach: float = float(rec[4]) + BAND
			var lo: = Vector2(minf(a.x, b.x) - reach, minf(a.y, b.y) - reach)
			var hi: = Vector2(maxf(a.x, b.x) + reach, maxf(a.y, b.y) + reach)
			return Rect2(lo, hi - lo)
		1:
			var c: Vector2 = rec[2]
			var rr: float = float(rec[3]) + BAND
			return Rect2(c - Vector2(rr, rr), Vector2(rr, rr) * 2.0)
	var pts: PackedVector2Array = rec[2]
	var cb: = _centroid(pts)
	var rb: = (pts[1] - pts[0]).length() * 0.5 + (pts[3] - pts[0]).length() * 0.5 + BAND
	return Rect2(cb - Vector2(rb, rb), Vector2(rb, rb) * 2.0)




func _tiles_only(lo: Vector2, hi: Vector2, only: Dictionary) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var tx0: = clampi(int(floor((lo.x + half) / TILE)), 0, nt - 1)
	var tx1: = clampi(int(floor((hi.x + half) / TILE)), 0, nt - 1)
	var tz0: = clampi(int(floor((lo.y + half) / TILE)), 0, nt - 1)
	var tz1: = clampi(int(floor((hi.y + half) / TILE)), 0, nt - 1)
	for tz in range(tz0, tz1 + 1):
		for tx in range(tx0, tx1 + 1):
			var k: = Vector2i(tx, tz)
			if only.has(k):
				out.append(k)
	return out







func _blend_pairs(only: = {}) -> void :






	const EARTH_MIN: = 1.0
	for k: Vector2i in (_f if only.is_empty() else only):
		var f: PackedFloat32Array = _f[k]
		var f2: PackedFloat32Array = _f2[k]
		var nr2: PackedInt32Array = _near2[k]
		_f[k] = PackedFloat32Array()

		var low: = PackedInt32Array()
		for n in NODES * NODES:
			if nr2[n] < 0:
				continue
			var a: = f[n]
			var b: = f2[n]
			if b - a >= BLEND:
				continue
			var h: = clampf(0.5 + 0.5 * (b - a) / BLEND, 0.0, 1.0)
			var v: = minf(lerpf(b, a, h) - BLEND * h * (1.0 - h), 
				0.5 * (a + b - EARTH_MIN))
			f[n] = v
			if meet_on and v < a - 0.001 and v > - WOBBLE and v < TOP_BELOW:
				low.append(n)
		_f[k] = f
		if low.is_empty():
			_blent.erase(k)
		else:
			_blent[k] = low
	_f2.clear()
	_near2.clear()









const TOP_BELOW: = 0.6


const TOP_CELLS: = 2
var _blent: = {}
var _ft: = {}
var _ft_mark: = {}

static var top_raised: = 0



func _top_field(only: = {}) -> void :
	var keys: Array = _f.keys() if only.is_empty() else only.keys()
	for k: Vector2i in keys:
		var low: PackedInt32Array = _blent.get(k, PackedInt32Array())
		if low.is_empty() or not _f.has(k):
			_ft.erase(k)
			_ft_mark.erase(k)
			continue
		var f: PackedFloat32Array = _f[k]
		var ft: = PackedFloat32Array()
		var mark: = PackedByteArray()
		var gx0: = k.x * TN
		var gz0: = k.y * TN
		for n in low:
			var v: = f[n]
			if v <= 0.0:
				continue
			var d: = _face_dist(k, f, gx0, gz0, n % NODES, n / NODES)
			if d <= v:
				continue
			if ft.is_empty():
				ft = f.duplicate()
				mark.resize(NODES * NODES)
				mark.fill(0)
			ft[n] = d
			mark[n] = 1
			top_raised += 1
		if ft.is_empty():
			_ft.erase(k)
			_ft_mark.erase(k)
		else:
			_ft[k] = ft
			_ft_mark[k] = mark






func _face_dist(k: Vector2i, f: PackedFloat32Array, gx0: int, gz0: int, i: int, j: int, 
		off: = Vector2.ZERO) -> float:
	const W: = TOP_CELLS * 2 + 1
	var w: = PackedFloat32Array()
	w.resize(W * W)
	var inside: = i >= TOP_CELLS and j >= TOP_CELLS and i <= TN - TOP_CELLS and j <= TN - TOP_CELLS
	for dj in W:
		for di in W:
			if inside:
				w[dj * W + di] = f[(j + dj - TOP_CELLS) * NODES + i + di - TOP_CELLS]
			else:
				w[dj * W + di] = _node_f(gx0 + i + di - TOP_CELLS, gz0 + j + dj - TOP_CELLS, k, f)
	var c: = float(TOP_CELLS)
	var p: = Vector2(c, c) + off
	var best: = (c - maxf(absf(off.x), absf(off.y))) ** 2
	var e: = PackedVector2Array()
	e.resize(4)
	var has: = PackedByteArray()
	has.resize(4)
	for cj in W - 1:
		for ci in W - 1:
			var v0: = w[cj * W + ci]
			var v1: = w[cj * W + ci + 1]
			var v2: = w[(cj + 1) * W + ci + 1]
			var v3: = w[(cj + 1) * W + ci]
			var s0: = v0 < 0.0
			var s1: = v1 < 0.0
			var s2: = v2 < 0.0
			var s3: = v3 < 0.0
			if s0 == s1 and s1 == s2 and s2 == s3:
				continue
			var x: = float(ci)
			var z: = float(cj)

			has.fill(0)
			if s0 != s1:
				e[0] = Vector2(x + v0 / (v0 - v1), z)
				has[0] = 1
			if s1 != s2:
				e[1] = Vector2(x + 1.0, z + v1 / (v1 - v2))
				has[1] = 1
			if s2 != s3:
				e[2] = Vector2(x + 1.0 - v2 / (v2 - v3), z + 1.0)
				has[2] = 1
			if s3 != s0:
				e[3] = Vector2(x, z + 1.0 - v3 / (v3 - v0))
				has[3] = 1
			if has[0] + has[1] + has[2] + has[3] == 4:

				if ((v0 + v1 + v2 + v3) < 0.0) == s0:
					best = minf(best, _seg_d2(p, e[0], e[1]))
					best = minf(best, _seg_d2(p, e[2], e[3]))
				else:
					best = minf(best, _seg_d2(p, e[3], e[0]))
					best = minf(best, _seg_d2(p, e[1], e[2]))
				continue
			var a: = Vector2.INF
			for q in 4:
				if has[q] == 1:
					if a == Vector2.INF:
						a = e[q]
					else:
						best = minf(best, _seg_d2(p, a, e[q]))
	return sqrt(best) * RES




func _node_f(gx: int, gz: int, k: Vector2i, f: PackedFloat32Array) -> float:
	if gx < 0 or gz < 0:
		return BAND
	var tx: = mini(gx / TN, nt - 1)
	var tz: = mini(gz / TN, nt - 1)
	var i: = gx - tx * TN
	var j: = gz - tz * TN
	if i > TN or j > TN:
		return BAND
	if tx == k.x and tz == k.y:
		return f[j * NODES + i]
	var g: PackedFloat32Array = _f.get(Vector2i(tx, tz), PackedFloat32Array())
	return BAND if g.is_empty() else g[j * NODES + i]


static func _seg_d2(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: = b - a
	var l2: = ab.length_squared()
	var t: = 0.0 if l2 < 1e-12 else clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_squared_to(a + ab * t)



func top_sdf(x: float, z: float) -> float:
	var gx: = (x + half) / RES
	var gz: = (z + half) / RES
	if gx < 0.0 or gz < 0.0:
		return BAND
	var ix: = int(gx)
	var iz: = int(gz)
	var tx: = ix / TN
	var tz: = iz / TN
	var kk: = Vector2i(tx, tz)
	var f: PackedFloat32Array = _ft.get(kk, PackedFloat32Array())
	if f.is_empty():
		f = _f.get(kk, PackedFloat32Array())
		if f.is_empty():
			return BAND
	var r0: = (iz - tz * TN) * NODES + (ix - tx * TN)
	var fx: = gx - float(ix)
	var fz: = gz - float(iz)
	return lerpf(lerpf(f[r0], f[r0 + 1], fx), 
		lerpf(f[r0 + NODES], f[r0 + NODES + 1], fx), fz)



func _tile_of(p: Vector2) -> Vector2i:
	return Vector2i(int(floor((p.x + half) / TILE)), int(floor((p.y + half) / TILE)))












const WOB_OUT: = 1.6
const WOB_PA: = 64
const WOB_PB: = 46
static var _wob_a: = PackedFloat32Array()
static var _wob_b: = PackedFloat32Array()


func _roughen(only: = {}) -> void :
	if WOBBLE <= 0.0:
		return
	if _wob_a.is_empty():
		_wob_a = _wob_table(WOB_PA, [16, 8], [0.65, 0.35], 31)
		_wob_b = _wob_table(WOB_PB, [15, 8], [0.6, 0.4], 37)
	for k: Vector2i in (_f if only.is_empty() else only):
		var f: PackedFloat32Array = _f[k]
		_f[k] = PackedFloat32Array()
		var gx0: = k.x * TN
		var gz0: = k.y * TN
		for j in NODES:
			var row: = j * NODES
			var ja: = ((gz0 + j) % WOB_PA) * WOB_PA
			var jb: = ((gz0 + j) % WOB_PB) * WOB_PB
			for i in NODES:
				var v: = f[row + i]
				if v >= WOB_OUT:
					continue
				var g: = gx0 + i
				var w: = minf(WOB_OUT - v, 1.0)
				f[row + i] = v - WOBBLE * w * (0.62 * _wob_a[ja + g % WOB_PA]
					+ 0.38 * _wob_b[jb + g % WOB_PB])
		_f[k] = f






static func _wob_table(period: int, cells: Array, weights: Array, sd: int) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	out.resize(period * period)
	out.fill(0.0)
	for o in cells.size():
		var c: int = cells[o]
		var wgt: float = weights[o]
		for j in period:
			var u: = float(j) * float(c) / float(period)
			var jz: = int(u)
			var fz: = u - float(jz)
			fz = fz * fz * (3.0 - 2.0 * fz)
			for i in period:
				var t: = float(i) * float(c) / float(period)
				var ix: = int(t)
				var fx: = t - float(ix)
				fx = fx * fx * (3.0 - 2.0 * fx)
				var a: = _h(ix % c + sd * 977 + o * 131, jz % c)
				var b: = _h((ix + 1) % c + sd * 977 + o * 131, jz % c)
				var cc: = _h(ix % c + sd * 977 + o * 131, (jz + 1) % c)
				var d: = _h((ix + 1) % c + sd * 977 + o * 131, (jz + 1) % c)
				var v: = lerpf(lerpf(a, b, fx), lerpf(cc, d, fx), fz)
				out[j * period + i] += wgt * (v * 2.0 - 1.0)
	return out



func _tiles_over(lo: Vector2, hi: Vector2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var tx0: = clampi(int(floor((lo.x + half) / TILE)), 0, nt - 1)
	var tx1: = clampi(int(floor((hi.x + half) / TILE)), 0, nt - 1)
	var tz0: = clampi(int(floor((lo.y + half) / TILE)), 0, nt - 1)
	var tz1: = clampi(int(floor((hi.y + half) / TILE)), 0, nt - 1)
	for tz in range(tz0, tz1 + 1):
		for tx in range(tx0, tx1 + 1):
			var k: = Vector2i(tx, tz)
			if not _f.has(k):
				var f: = PackedFloat32Array()
				f.resize(NODES * NODES)
				f.fill(BAND)
				_f[k] = f
				var nr: = PackedInt32Array()
				nr.resize(NODES * NODES)
				nr.fill(-1)
				_near[k] = nr
				var f2: = PackedFloat32Array()
				f2.resize(NODES * NODES)
				f2.fill(BAND)
				_f2[k] = f2
				var nr2: = PackedInt32Array()
				nr2.resize(NODES * NODES)
				nr2.fill(-1)
				_near2[k] = nr2
			out.append(k)
	return out





func _stamp_segment(a: Vector2, b: Vector2, hw: float, ri: int, only: = {}) -> void :
	var reach: = hw + BAND
	var lo: = Vector2(minf(a.x, b.x) - reach, minf(a.y, b.y) - reach)
	var hi: = Vector2(maxf(a.x, b.x) + reach, maxf(a.y, b.y) + reach)
	var ab: = b - a
	var inv_l2: = 1.0 / maxf(ab.length_squared(), 1e-09)
	for k: Vector2i in (_tiles_over(lo, hi) if only.is_empty() else _tiles_only(lo, hi, only)):


		var f: PackedFloat32Array = _f[k]
		var nr: PackedInt32Array = _near[k]
		_f[k] = PackedFloat32Array()
		_near[k] = PackedInt32Array()
		var f2: PackedFloat32Array = _f2[k]
		var nr2: PackedInt32Array = _near2[k]
		_f2[k] = PackedFloat32Array()
		_near2[k] = PackedInt32Array()
		var gx0: = k.x * TN
		var gz0: = k.y * TN
		var j0: = clampi(int(ceil((lo.y + half) / RES)) - gz0, 0, TN)
		var j1: = clampi(int(floor((hi.y + half) / RES)) - gz0, 0, TN)
		for j in range(j0, j1 + 1):
			var pz: = - half + float(gz0 + j) * RES


			var t0: = 0.0
			var t1: = 1.0
			if absf(ab.y) > 1e-06:
				var ta: = (pz - reach - a.y) / ab.y
				var tb: = (pz + reach - a.y) / ab.y
				t0 = clampf(minf(ta, tb), 0.0, 1.0)
				t1 = clampf(maxf(ta, tb), 0.0, 1.0)
			elif absf(pz - a.y) > reach:
				continue
			var xa: = a.x + ab.x * t0
			var xb: = a.x + ab.x * t1
			var i0: = clampi(int(ceil((minf(xa, xb) - reach + half) / RES)) - gx0, 0, TN)
			var i1: = clampi(int(floor((maxf(xa, xb) + reach + half) / RES)) - gx0, 0, TN)
			var row: = j * NODES
			var qz: = pz - a.y
			for i in range(i0, i1 + 1):
				var qx: = - half + float(gx0 + i) * RES - a.x
				var t: = clampf((qx * ab.x + qz * ab.y) * inv_l2, 0.0, 1.0)
				var dx: = qx - ab.x * t
				var dz: = qz - ab.y * t
				var d: = sqrt(dx * dx + dz * dz) - hw


				var cur: = f[row + i]
				var o: = nr[row + i]
				if o == ri:
					if d < cur:
						f[row + i] = d
				elif nr2[row + i] == ri:
					if d < cur:
						f2[row + i] = cur
						nr2[row + i] = o
						f[row + i] = d
						nr[row + i] = ri
					elif d < f2[row + i]:
						f2[row + i] = d
				elif d < cur:
					f2[row + i] = cur
					nr2[row + i] = o
					f[row + i] = d
					nr[row + i] = ri
				elif d < f2[row + i]:
					f2[row + i] = d
					nr2[row + i] = ri
		_f[k] = f
		_near[k] = nr
		_f2[k] = f2
		_near2[k] = nr2


func _stamp_disc(c: Vector2, r: float, ri: int, only: = {}) -> void :
	var reach: = r + BAND
	var lo: = c - Vector2(reach, reach)
	var hi: = c + Vector2(reach, reach)
	for k: Vector2i in (_tiles_over(lo, hi) if only.is_empty() else _tiles_only(lo, hi, only)):
		var f: PackedFloat32Array = _f[k]
		var nr: PackedInt32Array = _near[k]
		_f[k] = PackedFloat32Array()
		_near[k] = PackedInt32Array()
		var f2: PackedFloat32Array = _f2[k]
		var nr2: PackedInt32Array = _near2[k]
		_f2[k] = PackedFloat32Array()
		_near2[k] = PackedInt32Array()
		var gx0: = k.x * TN
		var gz0: = k.y * TN
		var i0: = clampi(int(ceil((lo.x + half) / RES)) - gx0, 0, TN)
		var i1: = clampi(int(floor((hi.x + half) / RES)) - gx0, 0, TN)
		var j0: = clampi(int(ceil((lo.y + half) / RES)) - gz0, 0, TN)
		var j1: = clampi(int(floor((hi.y + half) / RES)) - gz0, 0, TN)
		for j in range(j0, j1 + 1):
			var qz: = - half + float(gz0 + j) * RES - c.y
			var row: = j * NODES
			for i in range(i0, i1 + 1):
				var qx: = - half + float(gx0 + i) * RES - c.x
				var d: = sqrt(qx * qx + qz * qz) - r


				var cur: = f[row + i]
				var o: = nr[row + i]
				if o == ri:
					if d < cur:
						f[row + i] = d
				elif nr2[row + i] == ri:
					if d < cur:
						f2[row + i] = cur
						nr2[row + i] = o
						f[row + i] = d
						nr[row + i] = ri
					elif d < f2[row + i]:
						f2[row + i] = d
				elif d < cur:
					f2[row + i] = cur
					nr2[row + i] = o
					f[row + i] = d
					nr[row + i] = ri
				elif d < f2[row + i]:
					f2[row + i] = d
					nr2[row + i] = ri
		_f[k] = f
		_near[k] = nr
		_f2[k] = f2
		_near2[k] = nr2



func _stamp_box(pts: PackedVector2Array, ri: int, only: = {}) -> void :
	var c: = _centroid(pts)
	var ax: = pts[1] - pts[0]
	var az: = pts[3] - pts[0]
	var hx: = ax.length() * 0.5
	var hz: = az.length() * 0.5
	ax = ax.normalized()
	az = az.normalized()
	var reach: = hx + hz + BAND
	var lo: = c - Vector2(reach, reach)
	var hi: = c + Vector2(reach, reach)
	for k: Vector2i in (_tiles_over(lo, hi) if only.is_empty() else _tiles_only(lo, hi, only)):
		var f: PackedFloat32Array = _f[k]
		var nr: PackedInt32Array = _near[k]
		_f[k] = PackedFloat32Array()
		_near[k] = PackedInt32Array()
		var f2: PackedFloat32Array = _f2[k]
		var nr2: PackedInt32Array = _near2[k]
		_f2[k] = PackedFloat32Array()
		_near2[k] = PackedInt32Array()
		var gx0: = k.x * TN
		var gz0: = k.y * TN
		var i0: = clampi(int(ceil((lo.x + half) / RES)) - gx0, 0, TN)
		var i1: = clampi(int(floor((hi.x + half) / RES)) - gx0, 0, TN)
		var j0: = clampi(int(ceil((lo.y + half) / RES)) - gz0, 0, TN)
		var j1: = clampi(int(floor((hi.y + half) / RES)) - gz0, 0, TN)
		for j in range(j0, j1 + 1):
			var row: = j * NODES
			for i in range(i0, i1 + 1):
				var q: = Vector2( - half + float(gx0 + i) * RES, 
					- half + float(gz0 + j) * RES) - c
				var ux: = absf(q.dot(ax)) - hx
				var uz: = absf(q.dot(az)) - hz
				var d: = Vector2(maxf(ux, 0.0), maxf(uz, 0.0)).length()\
				+ minf(maxf(ux, uz), 0.0)


				var cur: = f[row + i]
				var o: = nr[row + i]
				if o == ri:
					if d < cur:
						f[row + i] = d
				elif nr2[row + i] == ri:
					if d < cur:
						f2[row + i] = cur
						nr2[row + i] = o
						f[row + i] = d
						nr[row + i] = ri
					elif d < f2[row + i]:
						f2[row + i] = d
				elif d < cur:
					f2[row + i] = cur
					nr2[row + i] = o
					f[row + i] = d
					nr[row + i] = ri
				elif d < f2[row + i]:
					f2[row + i] = d
					nr2[row + i] = ri
		_f[k] = f
		_near[k] = nr
		_f2[k] = f2
		_near2[k] = nr2


static func _centroid(pts: PackedVector2Array) -> Vector2:
	var c: = Vector2.ZERO
	for q in pts:
		c += q
	return c / float(maxi(pts.size(), 1))





func sdf(x: float, z: float) -> float:
	var gx: = (x + half) / RES
	var gz: = (z + half) / RES
	if gx < 0.0 or gz < 0.0:
		return BAND
	var ix: = int(gx)
	var iz: = int(gz)
	var tx: = ix / TN
	var tz: = iz / TN
	var f: PackedFloat32Array = _f.get(Vector2i(tx, tz), PackedFloat32Array())
	if f.is_empty():
		return BAND
	var r0: = (iz - tz * TN) * NODES + (ix - tx * TN)
	var fx: = gx - float(ix)
	var fz: = gz - float(iz)
	return lerpf(lerpf(f[r0], f[r0 + 1], fx), 
		lerpf(f[r0 + NODES], f[r0 + NODES + 1], fx), fz)


func contains(p: Vector3) -> bool:
	return sdf(p.x, p.z) < 0.0


func floor_y(p: Vector3) -> float:
	return - DEPTH if sdf(p.x, p.z) < 0.0 else 0.0




func tile_d(p: Vector3, r: float) -> float:
	var best: = INF
	var c: = Vector2i(floori((p.x + half) / TILE), floori((p.z + half) / TILE))
	var span: = ceili(r / TILE) + 1
	for dx in range( - span, span + 1):
		for dz in range( - span, span + 1):
			var k: = c + Vector2i(dx, dz)
			if (_f.get(k, PackedFloat32Array()) as PackedFloat32Array).is_empty():
				continue
			var lo: = Vector2(float(k.x) * TILE - half, float(k.y) * TILE - half)
			var q: = Vector2(clampf(p.x, lo.x, lo.x + TILE), clampf(p.z, lo.y, lo.y + TILE))
			best = minf(best, q.distance_to(Vector2(p.x, p.z)))
	return best if best <= r else INF



func near(p: Vector3, r: float) -> bool:
	return sdf(p.x, p.z) < r



func normal_at(x: float, z: float) -> Vector2:
	var e: = RES * 0.5
	var g: = Vector2(sdf(x + e, z) - sdf(x - e, z), sdf(x, z + e) - sdf(x, z - e))
	return g.normalized() if g.length_squared() > 1e-10 else Vector2.ZERO



func run_at(p: Vector2) -> int:
	var gx: = int(round((p.x + half) / RES))
	var gz: = int(round((p.y + half) / RES))
	if gx < 0 or gz < 0:
		return -1
	var tx: = mini(gx / TN, nt - 1)
	var tz: = mini(gz / TN, nt - 1)
	for d: Vector2i in [Vector2i(0, 0), Vector2i(-1, 0), Vector2i(0, -1), Vector2i(-1, -1)]:
		var k: = Vector2i(tx + d.x, tz + d.y)
		var li: = gx - k.x * TN
		var lj: = gz - k.y * TN
		if li < 0 or lj < 0 or li > TN or lj > TN or not _near.has(k):
			continue
		var nr: PackedInt32Array = _near[k]
		return nr[lj * NODES + li]
	return -1












func _trace_chunk(ck: Vector2i) -> Array:
	var nxt: = {}
	var pos: = {}
	for dz in CHUNK:
		for dx in CHUNK:
			var k: = Vector2i(ck.x * CHUNK + dx, ck.y * CHUNK + dz)
			if _f.has(k):
				_trace_tile(k, nxt, pos)
	var has_pred: = {}
	for key in nxt:
		has_pred[nxt[key]] = true
	var out: Array = []
	var seen: = {}


	for start in nxt:
		if has_pred.has(start):
			continue
		var pts: = PackedVector2Array([pos[start]])
		var key = start
		while nxt.has(key) and not seen.has(key):
			seen[key] = true
			key = nxt[key]
			pts.append(pos[key])
		if pts.size() >= 2:
			out.append([pts, false])

	for start in nxt:
		if seen.has(start):
			continue
		var pts: = PackedVector2Array()
		var key = start
		while not seen.has(key) and nxt.has(key):
			seen[key] = true
			pts.append(pos[key])
			key = nxt[key]
		if pts.size() >= 6:
			out.append([pts, true])
	return out


func _trace_tile(k: Vector2i, nxt: Dictionary, pos: Dictionary) -> void :
	var f: PackedFloat32Array = _f[k]
	var gx0: = k.x * TN
	var gz0: = k.y * TN
	for j in TN:
		var row: = j * NODES
		for i in TN:
			var v0: = f[row + i]



			if v0 > 0.95 or v0 < -0.95:
				continue
			var v1: = f[row + i + 1]
			var v2: = f[row + NODES + i + 1]
			var v3: = f[row + NODES + i]
			if v0 == 0.0: v0 = 1e-06
			if v1 == 0.0: v1 = 1e-06
			if v2 == 0.0: v2 = 1e-06
			if v3 == 0.0: v3 = 1e-06
			var m: = (1 if v0 < 0.0 else 0) | (2 if v1 < 0.0 else 0)\
			| (4 if v2 < 0.0 else 0) | (8 if v3 < 0.0 else 0)
			if m == 0 or m == 15:
				continue
			_cell(gx0 + i, gz0 + j, v0, v1, v2, v3, m, nxt, pos)















func _cell(gx: int, gz: int, v0: float, v1: float, v2: float, v3: float, m: int, 
		nxt: Dictionary, pos: Dictionary) -> void :
	var pairs: Array[Vector2i] = []
	if m == 5:
		if v0 + v1 + v2 + v3 < 0.0:
			pairs = [Vector2i(0, 1), Vector2i(2, 3)]
		else:
			pairs = [Vector2i(0, 3), Vector2i(2, 1)]
	elif m == 10:
		if v0 + v1 + v2 + v3 < 0.0:
			pairs = [Vector2i(3, 0), Vector2i(1, 2)]
		else:
			pairs = [Vector2i(1, 0), Vector2i(3, 2)]
	else:
		var in0: = v0 < 0.0
		var in1: = v1 < 0.0
		var in2: = v2 < 0.0
		var in3: = v3 < 0.0
		var ex: = -1
		var en: = -1
		if in0 != in1:
			if in0:
				ex = 0
			else:
				en = 0
		if in1 != in2:
			if in1:
				ex = 1
			else:
				en = 1
		if in2 != in3:
			if in2:
				ex = 2
			else:
				en = 2
		if in3 != in0:
			if in3:
				ex = 3
			else:
				en = 3
		if ex < 0 or en < 0:
			return
		pairs = [Vector2i(ex, en)]
	var x0: = - half + float(gx) * RES
	var z0: = - half + float(gz) * RES
	for pr in pairs:
		var ka: = _edge_key(gx, gz, pr.x)
		var kb: = _edge_key(gx, gz, pr.y)
		nxt[ka] = kb
		pos[ka] = _edge_point(x0, z0, pr.x, v0, v1, v2, v3)
		pos[kb] = _edge_point(x0, z0, pr.y, v0, v1, v2, v3)


static func _edge_key(gx: int, gz: int, e: int) -> Vector3i:
	match e:
		0: return Vector3i(gx, gz, 0)
		1: return Vector3i(gx + 1, gz, 1)
		2: return Vector3i(gx, gz + 1, 0)
	return Vector3i(gx, gz, 1)


func _edge_point(x0: float, z0: float, e: int, v0: float, v1: float, v2: float, 
		v3: float) -> Vector2:
	match e:
		0: return Vector2(x0 + RES * v0 / (v0 - v1), z0)
		1: return Vector2(x0 + RES, z0 + RES * v1 / (v1 - v2))
		2: return Vector2(x0 + RES * v3 / (v3 - v2), z0 + RES)
	return Vector2(x0, z0 + RES * v0 / (v0 - v3))



static func _simplify(pts: PackedVector2Array) -> PackedVector2Array:
	var n: = pts.size()
	if n < 6:
		return pts
	var far: = 0
	var best: = -1.0
	for i in n:
		var d: = pts[i].distance_squared_to(pts[0])
		if d > best:
			best = d
			far = i
	var keep: = PackedByteArray()
	keep.resize(n)
	keep[0] = 1
	keep[far] = 1
	var stack: Array[Vector2i] = [Vector2i(0, far), Vector2i(far, n)]
	while not stack.is_empty():
		var s: Vector2i = stack.pop_back()
		var a: = pts[s.x]
		var b: = pts[s.y % n]
		var worst: = -1.0
		var wi: = -1
		for i in range(s.x + 1, s.y):
			var d: = FrontWorks._seg_dist(pts[i], a, b)
			if d > worst:
				worst = d
				wi = i
		if wi >= 0 and worst > SIMPLIFY:
			keep[wi] = 1
			stack.append(Vector2i(s.x, wi))
			stack.append(Vector2i(wi, s.y))
	var out: = PackedVector2Array()
	for i in n:
		if keep[i] == 1:
			out.append(pts[i])
	return out


static func _resample(pts: PackedVector2Array, step: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var n: = pts.size()
	for i in n:
		var a: = pts[i]
		var b: = pts[(i + 1) % n]
		out.append(a)
		var k: = int(ceil(a.distance_to(b) / step))
		for s in range(1, k):
			out.append(a.lerp(b, float(s) / float(k)))
	return out




static func _simplify_open(pts: PackedVector2Array) -> PackedVector2Array:
	var n: = pts.size()
	if n < 3:
		return pts
	var keep: = PackedByteArray()
	keep.resize(n)
	keep[0] = 1
	keep[n - 1] = 1
	var stack: Array[Vector2i] = [Vector2i(0, n - 1)]
	while not stack.is_empty():
		var sp: Vector2i = stack.pop_back()
		var a: = pts[sp.x]
		var b: = pts[sp.y]
		var worst: = -1.0
		var wi: = -1
		for i in range(sp.x + 1, sp.y):
			var d: = FrontWorks._seg_dist(pts[i], a, b)
			if d > worst:
				worst = d
				wi = i
		if wi >= 0 and worst > SIMPLIFY:
			keep[wi] = 1
			stack.append(Vector2i(sp.x, wi))
			stack.append(Vector2i(wi, sp.y))
	var out: = PackedVector2Array()
	for i in n:
		if keep[i] == 1:
			out.append(pts[i])
	return out



static func _resample_open(pts: PackedVector2Array, step: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var n: = pts.size()
	for i in n - 1:
		var a: = pts[i]
		var b: = pts[i + 1]
		out.append(a)
		var k: = int(ceil(a.distance_to(b) / step))
		for sd in range(1, k):
			out.append(a.lerp(b, float(sd) / float(k)))
	if n > 0:
		out.append(pts[n - 1])
	return out






































func _sweep(pts: PackedVector2Array, closed: bool, loop_i: int, ck: Vector2i) -> void :
	var n: = pts.size()
	var segs: = n if closed else n - 1


	var ris: = PackedInt32Array()
	ris.resize(n)
	var seg_n: = PackedVector2Array()
	seg_n.resize(n)
	for i in segs:
		var d: = pts[(i + 1) % n] - pts[i]
		seg_n[i] = Vector2(d.y, - d.x).normalized()
	var nrm: = PackedVector2Array()
	nrm.resize(n)
	for i in n:
		if not closed and (i == 0 or i == n - 1):
			var g: = normal_at(pts[i].x, pts[i].y)
			nrm[i] = g if g != Vector2.ZERO else seg_n[mini(i, segs - 1)]
			continue
		var sm: = seg_n[(i - 1 + n) % n] + seg_n[i]
		nrm[i] = sm.normalized() if sm.length_squared() > 1e-06 else seg_n[i]
	var board: = PackedByteArray()
	board.resize(n)
	for i in n:
		ris[i] = run_at(pts[i])
		board[i] = 1 if _boarded(pts[i], nrm[i], ris[i]) else 0

	var rows: Array[PackedVector3Array] = []

	var scar: = PackedFloat32Array()
	if look_on:
		scar.resize(n)
	for i in n:
		var s: = pts[i]
		var m: = nrm[i]
		var m3: = Vector3(m.x, 0.0, m.y)
		var p0: = Vector3(s.x, 0.0, s.y)




		var room: = _room(s, m, EARTH_FRONT)
		var apron: = minf(room, LIP_REACH)




		var reach: = apron
		var meet: = 0.0
		if meet_on:
			reach = minf(room, LIP_DRAWN)
			if not _ft.is_empty() and (_ft.has(_tile_of(s)) or _ft.has(_tile_of(s + m * EARTH_FRONT))):
				reach = minf(_room(s, m, EARTH_FRONT, true), LIP_DRAWN)

			if room < MEET_ROOM:
				var end: = _meet(s, m)
				if end < INF:
					meet = minf(maxf(end, reach), MEET_MAX)
		var row: = PackedVector3Array()
		row.resize(6)


		var sec: = section(s, board[i] == 1)
		row[0] = p0 + m3 * sec[0] + Vector3.UP * sec[1]
		row[1] = p0 + m3 * sec[2] + Vector3.UP * sec[3]
		row[2] = p0 + m3 * sec[4] + Vector3.UP * sec[5]
		row[3] = p0 + m3 * sec[6] + Vector3.UP * sec[7]
		var lip_x: = sec[6]
		if look_on:
			scar[i] = sec[9]


		var x4: = maxf(lip_x + 0.1, minf(LIP_FLAT, reach - 0.06))
		var x5: = maxf(reach, x4 + 0.04)
		row[4] = p0 + m3 * x4 + Vector3.UP * ( - LIP_SINK)
		row[5] = p0 + m3 * x5 + Vector3.UP * ( - LIP_SINK)
		if meet > 0.0:


			row[5] = p0 + m3 * maxf(meet, x4 + 0.04) + Vector3.UP * ( - LIP_SINK - MEET_DIP)


		if look_on:
			var r3: = row[3]
			r3.y = maxf(r3.y, - LIP_SINK - (x4 - lip_x) * APRON_RISE)
			row[3] = r3
		rows.append(row)






		var nl: = sec[10]
		var nx4: = maxf(nl + 0.1, minf(LIP_FLAT, apron - 0.06))
		var nx5: = maxf(apron, nx4 + 0.04)
		_st_pos.append(s)
		_st_nrm.append(m)
		_st_run.append(ris[i])
		_st_loop.append(loop_i)
		_st_board.append(board[i])
		_st_prof.append_array(PackedFloat32Array([nl, 0.0, nx4, 0.0, 
			nx4 + 0.01, 0.0, nx5, 0.0, room, 0.0]))

	var fillet_c: = COL_FILLET
	var foot_c: = COL_FOOT
	var wall_c: = COL_FACE
	var kind: = TrenchNet.KIND_EARTH


	if debug_bands:
		fillet_c = Color(0.1, 0.85, 0.1)
		foot_c = Color(0.9, 0.1, 0.1)
		wall_c = Color(0.1, 0.2, 0.95)
		kind = TrenchNet.KIND_BARE



	var fnrm: Array[PackedVector3Array] = []
	for i in n:
		var ip: = (i - 1 + n) % n if closed else maxi(i - 1, 0)
		var iq: = (i + 1) % n if closed else mini(i + 1, n - 1)
		var into: = Vector3( - nrm[i].x, 0.0, - nrm[i].y)
		var col_n: = PackedVector3Array()
		col_n.resize(4)
		for r in 4:
			var t_al: = rows[iq][r] - rows[ip][r]
			var t_up: = rows[i][mini(r + 1, 3)] - rows[i][maxi(r - 1, 0)]
			var nn: = t_al.cross(t_up)
			if nn.length_squared() < 1e-10:
				nn = into
			nn = nn.normalized()
			if nn.dot(into) < 0.0:
				nn = - nn
			col_n[r] = nn
		fnrm.append(col_n)
	var buf: = _buf_at(ck)
	var lip: = _layer_at(_bufs_lip, ck)
	if look_on:
		_sweep_detail(pts, closed, nrm, seg_n, board, rows, fnrm, scar, 
			fillet_c, foot_c, wall_c, kind, buf, lip)
		return
	for i in segs:
		var j: = (i + 1) % n
		var a: = rows[i]
		var b: = rows[j]
		var na: = fnrm[i]
		var nb: = fnrm[j]
		var sn: = nrm[i] + nrm[j]
		sn = sn.normalized() if sn.length_squared() > 1e-06 else seg_n[i]
		var m3: = Vector3(sn.x, 0.0, sn.y)


		var t: = 0.84 + _hp((pts[i] + pts[j]) * 0.5, 5) * 0.32
		if not debug_bands and board[i] == 1 and board[j] == 1:
			var plank: = _wood(TrenchNet.COL_PLANK, 0.4) * t
			buf.quad(a[0], b[0], b[1], a[1], plank, - m3, KIND_REVET)
			buf.quad(a[1], b[1], b[2], a[2], plank, - m3, KIND_REVET)
			buf.quad(a[2], b[2], b[3], a[3], plank, - m3, KIND_REVET)
		else:
			buf.quad_n(a[0], b[0], b[1], a[1], na[0], nb[0], nb[1], na[1], 
				fillet_c * t, (Vector3.UP * 1.2 - m3).normalized(), kind)
			buf.quad_n(a[1], b[1], b[2], a[2], na[1], nb[1], nb[2], na[2], 
				foot_c * t, - m3, kind)
			buf.quad_n(a[2], b[2], b[3], a[3], na[2], nb[2], nb[3], na[3], 
				wall_c * t, - m3, kind)
		lip.quad(a[3], b[3], b[4], a[4], Color.WHITE, 
			(Vector3.UP * 1.6 - m3).normalized(), 1.0)
		if meet_on:
			_lip_flat(lip, a[4], b[4], b[5], a[5])
		else:
			lip.quad(a[4], b[4], b[5], a[5], Color.WHITE, Vector3.UP, 1.0)



































static var logs_on: bool = not UserArgs.args.has("--notrenchlogs")


const LOG_PATCH: = 0.46
const LOG_SHARE: = 0.85
const LOG_R: = 0.082
const LOG_SIDES: = 5
const STAKE_R: = 0.042
const PANEL_L: = Vector2(2.1, 3.0)
const FOOT_BAGS: = 0.035


const LOG_COL: = Color(0.15, 0.096, 0.052)
const STAKE_COL: = Color(0.116, 0.066, 0.034)

static var logs_laid: = 0
static var bags_laid: = 0










var works_dressed_to: = 0


static var works_panels: = 0
static var works_stacks: = 0
const LOG_PATCH_WORKS: = 0.62
const LIP_STACKS_WORKS: = 0.4
const FOOT_STACKS_WORKS: = 0.022
const REAL_EAST: = preload("res://scripts/world/real_east.gd")




func _dressed(ri: int, pf: int) -> bool:
	return ri >= pf or (ri >= 0 and ri < works_dressed_to)






func _dress(s0: int, s1: int, sites: PackedInt32Array) -> void :
	if s1 - s0 < 3:
		return
	var pf: = painted_from()
	var near_site: = {}
	for si in sites:
		for d in range(-2, 3):
			near_site[si + d] = true


	var patch: = PackedByteArray()
	patch.resize(s1 - s0)
	for q in range(s0, s1):
		var rq: = _st_run[q]
		if _dressed(rq, pf) and _log_patch(_st_pos[q], LOG_PATCH if rq >= pf else LOG_PATCH_WORKS)\
		and not _own_timber(rq):
			patch[q - s0] = 1
	var i: = s0
	var last_foot: = -1000
	while i < s1 - 1:
		var ok: = patch[i - s0] == 1
		if not ok:
			if _dressed(_st_run[i], pf) and _st_board[i] == 0 and not near_site.has(i) and not _own_timber(_st_run[i])\
			and _hp(_st_pos[i], 61) < (FOOT_BAGS if not TrenchBags.on
						else (FOOT_STACKS if _st_run[i] >= pf else FOOT_STACKS_WORKS)):
				if not TrenchBags.on:
					_foot_bags(_st_pos[i], _st_nrm[i])
				elif i - last_foot > 8:

					_foot_stack(_st_pos[i], _st_nrm[i])
					last_foot = i
					if _st_run[i] < pf:
						works_stacks += 1
			i += 1
			continue
		var start: = i
		var length: = 0.0
		var want: = lerpf(PANEL_L.x, PANEL_L.y, _hp(_st_pos[i], 62))
		var j: = i
		while j < s1 - 1:
			var k: = j + 1
			if _st_loop[k] != _st_loop[start] or patch[k - s0] == 0:
				break



			var bent: = false
			var chord: = _st_pos[k] - _st_pos[start]
			if chord.length_squared() > 0.0001:
				var cn: = Vector2( - chord.y, chord.x).normalized()
				for q in range(start + 1, k):
					if absf((_st_pos[q] - _st_pos[start]).dot(cn)) > 0.2:
						bent = true
						break
			if bent:
				break
			length += _st_pos[j].distance_to(_st_pos[k])
			j = k
			if length >= want:
				break
		if j > start and length > 1.2 and _hp(_st_pos[start], 63) < LOG_SHARE:
			var on_step: = false
			for q in range(start, j + 1):
				if near_site.has(q):
					on_step = true
					break
			_log_panel(_st_pos[start], _st_pos[j], _st_nrm[start], _st_nrm[j], on_step, 
				_st_board[start] == 1 and _st_board[j] == 1, _st_run[start] < pf)
			if _st_run[start] < pf:
				works_panels += 1
		i = maxi(j, i + 1)






func _own_timber(ri: int) -> bool:
	return ri >= 0 and _run(ri).kind == FrontWorks.Kind.POST



func _log_patch(p: Vector2, share: = LOG_PATCH) -> bool:
	return _vnoise(p.x / 7.0 + 31.7, p.y / 7.0 - 12.3, 88) < share





func _log_panel(a2: Vector2, b2: Vector2, na2: Vector2, nb2: Vector2, on_step: = false, 
		plumb: = false, works: = false) -> void :
	var m2: = na2 + nb2
	if m2.length_squared() < 1e-06:
		return
	m2 = m2.normalized()
	var into: = Vector3( - m2.x, 0.0, - m2.y)
	var t: = Vector3(b2.x - a2.x, 0.0, b2.y - a2.y)
	var ln: = t.length()
	if ln < 0.6:
		return
	t /= ln
	var buf: = _detail((a2 + b2) * 0.5)
	var A: = Vector3(a2.x, 0.0, a2.y)
	var B: = Vector3(b2.x, 0.0, b2.y)
	var fl: = - DEPTH + (TrenchNet.STEP_H + 0.01 if on_step else 0.0)
	var courses: = (5 if on_step else 7) if plumb else (4 if on_step else 6)
	for c in courses:
		var q: = a2 + Vector2(float(c) * 1.37, 0.41)
		var r: = LOG_R * (0.86 + 0.28 * _hp(q, 65))
		var y: = fl + LOG_R + float(c) * LOG_R * 1.94
		var e0: = 0.03 + 0.22 * _hp(q, 66)
		var e1: = 0.03 + 0.22 * _hp(q + Vector2(3.3, 1.1), 67)
		var p0: = A - t * e0 + into * (r + 0.012) + Vector3(0.0, y + 0.024 * (_hp(q, 68) - 0.5), 0.0)
		var p1: = B + t * e1 + into * (r + 0.012) + Vector3(0.0, y + 0.024 * (_hp(q, 69) - 0.5), 0.0)



		_log(buf, p0, p1, r, _wood(LOG_COL, _hp(q, 70) * 0.45) * _sunlit)
		logs_laid += 1
	var stakes: = 2 if ln < 2.4 else 3
	for k in stakes:
		var f: = float(k) / float(stakes - 1)
		var q2: = a2.lerp(b2, f) + Vector2(0.7, float(k))
		var base: = A.lerp(B, f) + t * (0.14 if k == 0 else (-0.14 if k == stakes - 1 else 0.0))\
		+ into * (2.0 * LOG_R + STAKE_R + 0.02)
		base.y = fl - 0.02
		var top: = base + Vector3(0.0, DEPTH + 0.06 + 0.16 * _hp(q2, 71), 0.0)\
		+ t * 0.06 * (_hp(q2, 72) - 0.5) - into * 0.035
		_log(buf, base, top, STAKE_R, _wood(STAKE_COL, _hp(q2, 73) * 0.45) * _sunlit)



	if TrenchBags.on:
		_lip_stack(a2, b2, A, B, t, into, LIP_STACKS_WORKS if works else LIP_STACKS)
	elif _hp(a2, 74) < 0.75 and not _under_base(A.lerp(B, 0.5) - into * 0.36):
		var nb: = 2 + int(_hp(b2, 75) * 3.0)
		for k in nb:
			var f: = (float(k) + 0.5) / float(nb)
			var q3: = a2.lerp(b2, f)
			var c3: = A.lerp(B, f) - into * (0.3 + 0.12 * _hp(q3, 76))
			c3.y = 0.065
			var yaw: = atan2(t.x, t.z) + PI * 0.5 + 0.35 * (_hp(q3, 77) - 0.5)
			_sack(buf, c3, yaw, _hp(q3, 78))



func _under_base(p: Vector3) -> bool:
	var g: = _game_node()
	if g == null or g.get("supply") == null:
		return false
	for f in g.supply.fobs:
		if is_instance_valid(f) and f.dug != null and f.dug.covers(p, 0.4):
			return true
	return false



func _foot_bags(p2: Vector2, n2: Vector2) -> void :
	var into: = Vector3( - n2.x, 0.0, - n2.y)
	var along: = Vector3( - into.z, 0.0, into.x)
	var buf: = _detail(p2)
	var base: = Vector3(p2.x, - DEPTH + 0.065, p2.y) + into * 0.2
	var yaw: = atan2(along.x, along.z) + PI * 0.5
	_sack(buf, base - along * 0.27, yaw + 0.2 * (_hp(p2, 80) - 0.5), _hp(p2, 81))
	_sack(buf, base + along * 0.27, yaw + 0.2 * (_hp(p2, 82) - 0.5), _hp(p2, 83))
	if _hp(p2, 84) < 0.7:
		_sack(buf, base + Vector3(0.0, 0.13, 0.0) + along * 0.05 * (_hp(p2, 85) - 0.5), yaw + 0.3 * (_hp(p2, 86) - 0.5), _hp(p2, 87))









const LIP_STACKS: = 0.22
const FOOT_STACKS: = 0.012



func _bag(ck: Vector2i, xf: Transform3D, shape: int) -> void :
	var a: Array = _bags_detail.get(ck, [])
	if a.is_empty():
		_bags_detail[ck] = a
	a.append([shape, xf])
	bags_laid += 1



static func _shape(h: float) -> int:
	return int(h * 97.0) % TrenchBags.SHAPES




static func _slump(along: Vector3, into: Vector3, h: float) -> float:
	var side: = along.normalized().cross(Vector3.UP)
	return signf(side.dot(into)) * (0.04 + 0.05 * h)






func _lip_stack(a2: Vector2, b2: Vector2, A: Vector3, B: Vector3, t: Vector3, into: Vector3, 
		share: = LIP_STACKS) -> void :
	if _hp(a2, 74) >= share:
		return
	var f: = 0.3 + 0.4 * _hp(b2, 75)
	var q: = a2.lerp(b2, f)
	var c: = A.lerp(B, f) - into * (TrenchBags.WIDTH * 0.5 + 0.13 + 0.08 * _hp(q, 76))
	if _under_base(c):
		return
	c.y = -0.025
	var half: = TrenchBags.LEN * 0.51
	for k in 2:
		var hk: = _hp(q + Vector2(0.7 * float(k), 0.3), 77)
		var al: = t.rotated(Vector3.UP, 0.22 * (hk - 0.5))
		var p: = c + t * ((half if k == 1 else - half) + 0.04 * (hk - 0.5))
		_bag(_gen_ck, TrenchBags.at(p, al, 0.94 + 0.12 * hk, _slump(al, into, hk)), _shape(hk))
	var h3: = _hp(q, 78)
	if h3 < 0.5:
		var al3: = t.rotated(Vector3.UP, 0.5 * (h3 - 0.3))
		var p3: = c + Vector3(0.0, TrenchBags.NEST, 0.0) + t * 0.1 * (h3 - 0.3) - into * 0.03
		_bag(_gen_ck, TrenchBags.at(p3, al3, 0.92 + 0.14 * h3, 0.1 * (h3 - 0.3)), _shape(_hp(q, 79)))




func _foot_stack(p2: Vector2, n2: Vector2) -> void :
	var into: = Vector3( - n2.x, 0.0, - n2.y)
	var along: = Vector3( - into.z, 0.0, into.x)
	var base: = Vector3(p2.x, - DEPTH - 0.02, p2.y) + into * (TrenchBags.WIDTH * 0.5 + 0.06)
	var half: = TrenchBags.LEN * 0.51
	for k in 2:
		var hk: = _hp(p2 + Vector2(0.6 * float(k), 0.0), 80 + k)
		var al: = along.rotated(Vector3.UP, 0.2 * (hk - 0.5))
		_bag(_gen_ck, TrenchBags.at(base + along * (half if k == 1 else - half), al, 0.94 + 0.1 * hk), _shape(hk))
	if _hp(p2, 84) < 0.5:
		var h3: = _hp(p2, 86)
		_bag(_gen_ck, TrenchBags.at(base + Vector3(0.0, TrenchBags.NEST, 0.0) + along * 0.08 * (h3 - 0.5), 
			along.rotated(Vector3.UP, 0.3 * (h3 - 0.5)), 0.92 + 0.1 * h3, 0.06 * (h3 - 0.5)), _shape(_hp(p2, 87)))










func _log(buf: Buf, p0: Vector3, p1: Vector3, r: float, col: Color) -> void :
	var ax: = p1 - p0
	var lng: = ax.length()
	if lng < 0.05:
		return
	ax /= lng
	var u: = ax.cross(Vector3.UP)
	if u.length_squared() < 0.0001:
		u = ax.cross(Vector3.RIGHT)
	u = u.normalized()
	var w: = ax.cross(u).normalized()
	if _ring_cs.is_empty():
		for k in LOG_SIDES:
			var a: = TAU * float(k) / float(LOG_SIDES) + 0.3
			_ring_cs.append(Vector2(cos(a), sin(a)))
	var dn: = PackedVector3Array()
	var r0: = PackedVector3Array()
	var r1: = PackedVector3Array()
	dn.resize(LOG_SIDES)
	r0.resize(LOG_SIDES)
	r1.resize(LOG_SIDES)
	for k in LOG_SIDES:
		var d: = u * _ring_cs[k].x + w * _ring_cs[k].y
		dn[k] = d
		r0[k] = p0 + d * r
		r1[k] = p1 + d * r
	var nv: = LOG_SIDES * 6 + (LOG_SIDES - 2) * 6
	var vv: = PackedVector3Array()
	var nn: = PackedVector3Array()
	var cc: = PackedColorArray()
	vv.resize(nv)
	nn.resize(nv)
	cc.resize(nv)
	var kind: = TrenchNet.KIND_TIMBER
	var i: = 0
	for k in LOG_SIDES:
		var k2: = (k + 1) % LOG_SIDES

		var fs: = 0.78 + 0.22 * clampf((dn[k] + dn[k2]).normalized().dot(_LOG_SUN), 0.0, 1.0)
		var fc: = Color(col.r * fs, col.g * fs, col.b * fs, kind)
		vv[i] = r0[k]
		vv[i + 1] = r1[k]
		vv[i + 2] = r1[k2]
		vv[i + 3] = r0[k]
		vv[i + 4] = r1[k2]
		vv[i + 5] = r0[k2]
		nn[i] = dn[k]
		nn[i + 1] = dn[k]
		nn[i + 2] = dn[k2]
		nn[i + 3] = dn[k]
		nn[i + 4] = dn[k2]
		nn[i + 5] = dn[k2]
		for q in 6:
			cc[i + q] = fc
		i += 6
	var endc: = col.lightened(0.09)
	var s0: = 0.78 + 0.22 * clampf(( - ax).dot(_LOG_SUN), 0.0, 1.0)
	var s1: = 0.78 + 0.22 * clampf(ax.dot(_LOG_SUN), 0.0, 1.0)
	var c0: = Color(endc.r * s0, endc.g * s0, endc.b * s0, kind)
	var c1: = Color(endc.r * s1, endc.g * s1, endc.b * s1, kind)
	for k in range(1, LOG_SIDES - 1):
		vv[i] = r0[0]
		vv[i + 1] = r0[k]
		vv[i + 2] = r0[k + 1]
		vv[i + 3] = r1[0]
		vv[i + 4] = r1[k + 1]
		vv[i + 5] = r1[k]
		for q in 3:
			nn[i + q] = - ax
			cc[i + q] = c0
			nn[i + 3 + q] = ax
			cc[i + 3 + q] = c1
		i += 6
	buf.v.append_array(vv)
	buf.n.append_array(nn)
	buf.cl.append_array(cc)
	if buf.uv_on:
		var z: = PackedVector2Array()
		z.resize(nv)
		buf.uv.append_array(z)



const _LOG_SUN: = Vector3(0.35, 0.86, 0.36)
static var _ring_cs: = PackedVector2Array()




func _sack(buf: Buf, c: Vector3, yaw: float, h: float) -> void :
	var b: = Basis(Vector3.UP, yaw)
	var col: = TrenchNet.COL_SANDBAG * (0.82 + 0.3 * h)
	col.a = 1.0
	buf.box(c, Vector3(0.3, 0.13, 0.52), col, b, TrenchNet.KIND_BAG)
	buf.box(c + Vector3(0.0, 0.06, 0.0), Vector3(0.24, 0.05, 0.42), col, b, TrenchNet.KIND_BAG)
	bags_laid += 1


func section(s: Vector2, board: bool) -> PackedFloat64Array:
	var out: = PackedFloat64Array()
	out.resize(11)
	if board:

		out[1] = - DEPTH - 0.06
		out[3] = - DEPTH + 0.18
		out[5] = - DEPTH * 0.5
		out[7] = -0.05
		return out



	var crumble: = _vnoise(s.x / 1.7, s.y / 1.7, 5)
	var f6: = _vnoise(s.x / 1.1, s.y / 1.1, 6)
	var b1: = (_vnoise(s.x / 0.9, s.y / 0.9, 2) - 0.5) * 0.14
	var b2: = (_vnoise(s.x / 1.3 + 7.1, s.y / 1.3, 3) - 0.5) * 0.22
	var b3: = (_vnoise(s.x / 0.7, s.y / 0.7 + 3.3, 4) - 0.5) * 0.16
	out[10] = BATTER + b3
	if not look_on:

		var fil: = FILLET * (0.45 + 0.9 * f6)
		out[0] = - fil
		out[1] = - DEPTH + 0.004
		out[2] = b1 - 0.02
		out[3] = - DEPTH + 0.14 + 0.14 * crumble
		out[4] = BATTER * 0.5 + b2
		out[5] = - DEPTH * 0.48
		out[6] = BATTER + b3
		out[7] = - LIP_DROP * (0.45 + 1.1 * crumble)
		out[8] = fil
		return out
	var scar: = smoothstep(0.74, 0.92, crumble)
	var fil: = _sec_fillet * (0.45 + 0.9 * (0.6 * crumble + 0.4 * f6)) + 0.07 * scar
	var lx: = _sec_batter + b3 + 0.06 * scar
	var mx: = _sec_batter * _sec_mid + b2 + 0.035 * scar
	if _sec_sod > 0.0:



		var sod: = smoothstep(0.6, 0.72, _vnoise(s.x / 2.2, s.y / 2.2, 33)) * _sec_sod
		lx -= (0.03 + 0.03 * _vnoise(s.x / 0.5, s.y / 0.5, 34)) * sod
		mx += 0.04 * sod



	lx = minf(lx, LIP_FLAT - 0.12)
	var ly: = - _sec_drop * (0.45 + 1.1 * crumble) - 0.03 * scar
	ly = maxf(ly, - LIP_SINK - (LIP_FLAT - lx) * APRON_RISE)
	out[0] = - fil
	out[1] = - DEPTH + 0.004
	out[2] = b1 - 0.02
	out[3] = - DEPTH + 0.14 + 0.14 * crumble + 0.05 * scar
	out[4] = mx
	out[5] = - DEPTH * 0.48
	out[6] = lx
	out[7] = ly
	out[8] = fil
	out[9] = scar
	return out











const APRON_RISE: = 0.62






func _revet_kind(s: Vector2) -> float:
	var h: = _vnoise(s.x / BOARD_PATCH + 11.3, s.y / BOARD_PATCH, 22)
	if _style == MatchConfig.Style.DESERT:
		return KIND_REVET if h < 0.55 else KIND_SHEET
	if h < 0.45:
		return KIND_REVET
	return KIND_WATTLE if h < 0.7 else KIND_SHEET




static func _revet_colour(k: float) -> Color:
	if k == KIND_WATTLE:
		return Color(0.15, 0.118, 0.085)
	if k == KIND_SHEET:
		return Color(0.185, 0.178, 0.165)
	return _wood(TrenchNet.COL_PLANK, 0.4)








const ROW_CAV: Array[float] = [1.0, 1.0, 0.7, 0.4]

const SHADE_SUN: = Vector3(0.35, 0.86, 0.36)








func _sweep_detail(pts: PackedVector2Array, closed: bool, nrm: PackedVector2Array, 
		seg_n: PackedVector2Array, board: PackedByteArray, 
		rows: Array[PackedVector3Array], fnrm: Array[PackedVector3Array], 
		scar: PackedFloat32Array, fillet_c: Color, foot_c: Color, wall_c: Color, 
		kind: float, buf: Buf, lip: Buf) -> void :
	var n: = pts.size()
	var segs: = n if closed else n - 1
	var face_kind: = kind if debug_bands else KIND_SWEPT
	var tone: = PackedFloat32Array()
	tone.resize(n)
	var cav: = PackedFloat32Array()
	cav.resize(n * 4)
	var rk: = PackedFloat32Array()
	rk.resize(n)
	var ln3: = PackedVector3Array()
	ln3.resize(n)








	var ecol: = PackedColorArray()
	ecol.resize(n * 6)
	for i in n:
		var s: = pts[i]
		var ip: = (i - 1 + n) % n if closed else maxi(i - 1, 0)
		var iq: = (i + 1) % n if closed else mini(i + 1, n - 1)
		var chord: = pts[iq] - pts[ip]
		var c2: = chord.length_squared()
		var k: = (nrm[iq] - nrm[ip]).dot(chord) / c2 if c2 > 1e-06 else 0.0



		var c_in: = smoothstep(0.12, 1.1, k)
		var c_out: = smoothstep(0.2, 1.2, - k)
		var i4: = i * 4
		cav[i4] = (1.0 - 0.25 * c_in * ROW_CAV[0]) * (1.0 + 0.05 * c_out * ROW_CAV[0])
		cav[i4 + 1] = (1.0 - 0.25 * c_in * ROW_CAV[1]) * (1.0 + 0.05 * c_out * ROW_CAV[1])
		cav[i4 + 2] = (1.0 - 0.25 * c_in * ROW_CAV[2]) * (1.0 + 0.05 * c_out * ROW_CAV[2])
		cav[i4 + 3] = (1.0 - 0.25 * c_in * ROW_CAV[3]) * (1.0 + 0.05 * c_out * ROW_CAV[3])


		tone[i] = (0.86 + 0.28 * (0.55 * _vnoise(s.x / 1.4, s.y / 1.4, 35)
			+ 0.45 * _hp(s, 5))) * (1.0 + 0.1 * scar[i])
		if board[i] == 1:
			rk[i] = _revet_kind(s)
		else:
			rk[i] = KIND_REVET
		var ti: = tone[i]
		var fi: = fnrm[i]

		var sh0: = 0.78 + 0.22 * clampf(fi[0].dot(SHADE_SUN), 0.0, 1.0)
		var sh1: = 0.78 + 0.22 * clampf(fi[1].dot(SHADE_SUN), 0.0, 1.0)
		var sh2: = 0.78 + 0.22 * clampf(fi[2].dot(SHADE_SUN), 0.0, 1.0)
		var sh3: = 0.78 + 0.22 * clampf(fi[3].dot(SHADE_SUN), 0.0, 1.0)
		var t1: = ti * cav[i4 + 1]
		var t2: = ti * cav[i4 + 2]
		var i6: = i * 6
		var cc: = fillet_c * (ti * cav[i4])
		ecol[i6] = Color(cc.r * sh0, cc.g * sh0, cc.b * sh0, face_kind)
		cc = fillet_c * t1
		ecol[i6 + 1] = Color(cc.r * sh1, cc.g * sh1, cc.b * sh1, face_kind)
		cc = foot_c * t1
		ecol[i6 + 2] = Color(cc.r * sh1, cc.g * sh1, cc.b * sh1, face_kind)
		cc = foot_c * t2
		ecol[i6 + 3] = Color(cc.r * sh2, cc.g * sh2, cc.b * sh2, face_kind)
		cc = wall_c * t2
		ecol[i6 + 4] = Color(cc.r * sh2, cc.g * sh2, cc.b * sh2, face_kind)
		cc = wall_c * (ti * cav[i4 + 3])
		ecol[i6 + 5] = Color(cc.r * sh3, cc.g * sh3, cc.b * sh3, face_kind)





		var nn: = (rows[iq][3] - rows[ip][3]).cross(rows[i][4] - rows[i][3])
		if nn.length_squared() < 1e-10:
			nn = Vector3.UP
		nn = nn.normalized()
		if nn.y < 0.0:
			nn = - nn
		ln3[i] = nn


	var bv: = buf.v
	var bn: = buf.n
	var bcl: = buf.cl
	var bu: = buf.uv
	var with_uv: = buf.uv_on
	var arc: = 0.0


	var far: = far_on and not debug_bands and segs >= 2
	var blv: = lip.v
	var fv: = PackedInt32Array()
	var fl: = PackedInt32Array()
	var fok: = PackedByteArray()
	var fkd: = PackedFloat32Array()
	if far:
		fv.resize(segs + 1)
		fl.resize(segs + 1)
		fok.resize(segs)
		fkd.resize(segs)
	for i in segs:
		var j: = (i + 1) % n
		var a: = rows[i]
		var b: = rows[j]
		var na: = fnrm[i]
		var nb: = fnrm[j]
		var sn: = nrm[i] + nrm[j]
		sn = sn.normalized() if sn.length_squared() > 1e-06 else seg_n[i]
		var m3: = Vector3(sn.x, 0.0, sn.y)
		var ua: = arc
		arc += pts[i].distance_to(pts[j])
		var ub: = arc
		var ti: = tone[i]
		var tj: = tone[j]
		var bits: = 0
		var laid: = 0
		if far:
			fv[i] = bv.size()
			fl[i] = blv.size()
		if not debug_bands and board[i] == 1 and board[j] == 1:
			var kd: = rk[i]
			var pc: = _revet_colour(kd)
			for r in 3:
				var q0: = bv.size()
				buf.quad_full(a[r], b[r], b[r + 1], a[r + 1], na[r], nb[r], nb[r + 1], 
					na[r + 1], pc * ti, pc * tj, pc * tj, pc * ti, 
					Vector2(ua, a[r].y + DEPTH), Vector2(ub, b[r].y + DEPTH), 
					Vector2(ub, b[r + 1].y + DEPTH), Vector2(ua, a[r + 1].y + DEPTH), 
					- m3, kd)

				if far and bv.size() - q0 == 6:
					laid += 1
					if (b[r] - a[r]).cross(a[r + 1] - a[r]).dot( - m3) > 0.0:
						bits |= 2 << r
			if far:
				fkd[i] = kd
		else:
			if far:
				fkd[i] = -1.0


			for r in 3:
				var a0: = a[r]
				var b0: = b[r]
				var b1: = b[r + 1]
				var a1: = a[r + 1]
				var fn: = (b0 - a0).cross(a1 - a0)
				if fn.length_squared() < 1e-12:
					continue
				laid += 1
				var want: = (Vector3.UP * 1.2 - m3).normalized() if r == 0 else - m3
				var sa: = ecol[i * 6 + r * 2]
				var sd: = ecol[i * 6 + r * 2 + 1]
				var sb: = ecol[j * 6 + r * 2]
				var sc: = ecol[j * 6 + r * 2 + 1]
				var na0: = na[r]
				var na1: = na[r + 1]
				var nb0: = nb[r]
				var nb1: = nb[r + 1]
				var ua0: = Vector2(ua, a0.y + DEPTH)
				var ub0: = Vector2(ub, b0.y + DEPTH)
				var ub1: = Vector2(ub, b1.y + DEPTH)
				var ua1: = Vector2(ua, a1.y + DEPTH)
				if fn.dot(want) > 0.0:
					bits |= 2 << r
					bv.append(a0)
					bv.append(b1)
					bv.append(b0)
					bv.append(a0)
					bv.append(a1)
					bv.append(b1)
					bn.append(na0)
					bn.append(nb1)
					bn.append(nb0)
					bn.append(na0)
					bn.append(na1)
					bn.append(nb1)
					bcl.append(sa)
					bcl.append(sc)
					bcl.append(sb)
					bcl.append(sa)
					bcl.append(sd)
					bcl.append(sc)
					if with_uv:
						bu.append(ua0)
						bu.append(ub1)
						bu.append(ub0)
						bu.append(ua0)
						bu.append(ua1)
						bu.append(ub1)
				else:
					bv.append(a0)
					bv.append(b0)
					bv.append(b1)
					bv.append(a0)
					bv.append(b1)
					bv.append(a1)
					bn.append(na0)
					bn.append(nb0)
					bn.append(nb1)
					bn.append(na0)
					bn.append(nb1)
					bn.append(na1)
					bcl.append(sa)
					bcl.append(sb)
					bcl.append(sc)
					bcl.append(sa)
					bcl.append(sc)
					bcl.append(sd)
					if with_uv:
						bu.append(ua0)
						bu.append(ub0)
						bu.append(ub1)
						bu.append(ua0)
						bu.append(ub1)
						bu.append(ua1)
		lip.quad_n(a[3], b[3], b[4], a[4], ln3[i], ln3[j], ln3[j], ln3[i], Color.WHITE, 
			(Vector3.UP * 1.6 - m3).normalized(), 1.0)
		var l1: = blv.size()
		if meet_on:
			_lip_flat(lip, a[4], b[4], b[5], a[5])
		else:
			lip.quad(a[4], b[4], b[5], a[5], Color.WHITE, Vector3.UP, 1.0)
		if far:

			if laid == 3 and l1 - fl[i] == 6 and blv.size() - l1 == 6\
			and ( not meet_on or _flat_plain(a[4], b[4], b[5], a[5])):
				bits |= 1

			if (b[3] - a[3]).cross(a[4] - a[3]).normalized().dot((Vector3.UP * 1.6 - m3).normalized()) > 0.0:
				bits |= 16
			if (b[4] - a[4]).cross(a[5] - a[4]).normalized().dot(Vector3.UP) > 0.0:
				bits |= 32
			fok[i] = bits
	if far:
		fv[segs] = bv.size()
		fl[segs] = blv.size()
		_far_piece(pts, rows, nrm, seg_n, fv, fl, fok, fkd, buf, lip)








func _boarded(s: Vector2, m: Vector2, ri: int) -> bool:
	if ri < 0 or debug_bands:
		return false
	var run: FrontWorks.Run = _run(ri)


	if run.kind == FrontWorks.Kind.POST:
		return true
	if run.kind != FrontWorks.Kind.FIRE and run.kind != FrontWorks.Kind.PIT:
		return false
	var facing: = m.dot(run.front)
	var want: = BOARD_BACK
	if run.kind == FrontWorks.Kind.PIT:
		want = BOARD_PIT if facing > 0.0 else BOARD_BACK
	elif facing > 0.3:
		want = BOARD_FRONT
	return _vnoise(s.x / BOARD_PATCH, s.y / BOARD_PATCH, 21) < want



func _room(s: Vector2, m: Vector2, full: float, top: = false) -> float:
	var x: = 0.45
	while x < full:
		var q: = s + m * x
		if (top_sdf(q.x, q.y) if top else sdf(q.x, q.y)) < x - 0.3:
			return maxf(x - 0.2, 0.3)
		x += 0.3
	return full































static var meet_on: = not UserArgs.args.has("--oldtrenchgap")


const MEET_REACH: = 2.0
const MEET_STEP: = 0.1

const MEET_ROOM: = 1.25


const MEET_OVER: = 0.12
const MEET_MAX: = 1.1
const MEET_DIP: = 0.004


const LIP_DRAWN: = 0.7










const FOLD_SINK: = 0.003
static func _lip_flat(lip: Buf, a4: Vector3, b4: Vector3, b5: Vector3, a5: Vector3) -> void :


	var o1: = (b4.x - a4.x) * (b5.z - a4.z) - (b4.z - a4.z) * (b5.x - a4.x)
	var o2: = (b5.x - a4.x) * (a5.z - a4.z) - (b5.z - a4.z) * (a5.x - a4.x)
	var o3: = (b4.x - a4.x) * (a5.z - a4.z) - (b4.z - a4.z) * (a5.x - a4.x)
	var o4: = (b5.x - b4.x) * (a5.z - b4.z) - (b5.z - b4.z) * (a5.x - b4.x)
	var s1: = o1 * o2 > 0.0
	var s2: = o3 * o4 > 0.0
	if s1 and s2:
		lip.quad(a4, b4, b5, a5, Color.WHITE, Vector3.UP, 1.0)
		return
	if s1:
		lip.tri(a4, b4, b5, Color.WHITE, Vector3.UP, 1.0)
		lip.tri(a4, b5, a5, Color.WHITE, Vector3.UP, 1.0)
		return
	if s2:
		lip.tri(a4, b4, a5, Color.WHITE, Vector3.UP, 1.0)
		lip.tri(b4, b5, a5, Color.WHITE, Vector3.UP, 1.0)
		return

	var p: = Vector2(a4.x, a4.z)
	var r: = Vector2(a5.x, a5.z) - p
	var q: = Vector2(b4.x, b4.z)
	var sv: = Vector2(b5.x, b5.z) - q
	var den: = r.cross(sv)
	var u: = (q - p).cross(sv) / den if absf(den) > 1e-09 else -1.0
	if u <= 0.0 or u >= 1.0:
		lip.quad(a4, b4, b5, a5, Color.WHITE, Vector3.UP, 1.0)
		return
	var x: = a4.lerp(a5, u)
	var dn: = Vector3(0.0, FOLD_SINK, 0.0)
	lip.tri(a4, b4, x, Color.WHITE, Vector3.UP, 1.0)
	lip.tri(x, b5 - dn, a5 - dn, Color.WHITE, Vector3.UP, 1.0)






func _meet(s: Vector2, m: Vector2) -> float:
	var prev: = MEET_STEP
	var fp: = sdf(s.x + m.x * prev, s.y + m.y * prev)
	if fp <= 0.0:
		return INF
	var x: = prev + MEET_STEP
	while x <= MEET_REACH + 0.001:
		var f: = sdf(s.x + m.x * x, s.y + m.y * x)
		if f < 0.0:


			var d: = prev + (x - prev) * fp / (fp - f)
			var g: = normal_at(s.x + m.x * d, s.y + m.y * d)
			var cs: = 1.0 if g == Vector2.ZERO else clampf( - m.dot(g), 0.15, 1.0)
			var mid: = d * cs / (1.0 + cs)
			return minf(mid + MEET_OVER, maxf(mid + 0.03, d - (LIP_FLAT + 0.05) / cs))
		prev = x
		fp = f
		x += MEET_STEP
	return INF




func _floors(ck: Vector2i) -> void :
	var col: = COL_FLOOR



	var fk: = KIND_FLOOR if look_on and not debug_bands else TrenchNet.KIND_EARTH
	var pits: Array = _post_pits(ck) if look_on and not debug_bands else []
	for dz in CHUNK:
		for dx in CHUNK:
			var k: = Vector2i(ck.x * CHUNK + dx, ck.y * CHUNK + dz)
			if not _f.has(k):
				continue
			var tris: = _region(k, 0.0, -1.0, - DEPTH)
			if tris.is_empty():
				continue
			var buf: = _layer_at(_bufs_floor, ck)
			for i in range(0, tris.size(), 3):
				if not pits.is_empty() and _in_pits(pits, (tris[i] + tris[i + 1] + tris[i + 2]) / 3.0):
					buf.tri(tris[i], tris[i + 1], tris[i + 2], _post_floor(_style), Vector3.UP, KIND_POST)
					continue
				buf.tri(tris[i], tris[i + 1], tris[i + 2], col, Vector3.UP, fk)



static func _post_floor(style_v: int) -> Color:
	match style_v:
		MatchConfig.Style.SNOW:
			return Color(0.152, 0.128, 0.105)
		MatchConfig.Style.DESERT:
			return Color(0.12, 0.098, 0.072)
	return Color(0.12, 0.097, 0.07)



func _post_pits(ck: Vector2i) -> Array:
	var out: Array = []
	var box: = _chunk_rect(ck)
	for ri in range(works.runs.size(), mini(works.runs.size() + _synth.size(), _run_boxes.size())):
		var r: FrontWorks.Run = _run(ri)
		if r.kind == FrontWorks.Kind.POST and r.pts.size() >= 2 and _run_boxes[ri].size != Vector2.ZERO\
		and _run_boxes[ri].grow(4.0).intersects(box):
			out.append(r.pts)
	return out



static func _in_pits(pits: Array, p: Vector3) -> bool:
	var q: = Vector2(p.x, p.z)
	for pts: PackedVector2Array in pits:
		for i in mini(pts.size() / 2, FrontWorks.POST_HW.size()):
			var a: = pts[i * 2]
			var ab: = pts[i * 2 + 1] - a
			var t: = clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-06), 0.0, 1.0)
			if q.distance_to(a + ab * t) < FrontWorks.POST_HW[i] + 0.2:
				return true
	return false





func _duckboards(ck: Vector2i) -> void :
	var box: = _chunk_rect(ck)
	for ri in works.runs.size() + _synth.size():

		if ri >= works.runs.size() and not is_painted(ri):
			continue
		var r: FrontWorks.Run = _run(ri)
		if r.closed or r.pts.size() < 2 or (r.kind != FrontWorks.Kind.FIRE
				and r.kind != FrontWorks.Kind.COMMS):
			continue
		var painted: = is_painted(ri)


		if not _run_boxes[ri].grow(r.width).intersects(box):
			continue
		var pts: = r.pts
		var seg: = 0
		var seg_from: = 0.0
		var seg_len: = pts[0].distance_to(pts[1])
		var s: = 0.4
		var total: = 0.0
		for i in pts.size() - 1:
			total += pts[i].distance_to(pts[i + 1])
		while s < total - 0.4:
			while s > seg_from + seg_len and seg < pts.size() - 2:
				seg_from += seg_len
				seg += 1
				seg_len = pts[seg].distance_to(pts[seg + 1])
			var stretch: = int(floor(s / PLANK_STRETCH))
			if _h(ri * 977 + stretch, 71) < PLANK_GAPS:
				s += PLANK_PITCH
				continue
			var h: = _h(ri * 4099 + int(s * 100.0), 73)
			if h < 0.08:
				s += PLANK_PITCH
				continue
			var dir: = (pts[seg + 1] - pts[seg]) / maxf(seg_len, 0.001)
			var p: = pts[seg] + dir * (s - seg_from)


			if painted and sdf(p.x, p.y) > -0.3:
				s += PLANK_PITCH
				continue



			var al: = Vector3(dir.x, 0.0, dir.y).rotated(Vector3.UP, (h - 0.5) * 0.16)
			var ac: = Vector3( - al.z, 0.0, al.x)
			var c: = Vector3(p.x, - DEPTH + 0.08 + h * 0.015, p.y)
			var hw: = (0.22 + h * 0.08) * 0.5
			var hl: = r.width * (0.64 + h * 0.1) * 0.5
			if box.has_point(p):
				_layer_at(_bufs_detail, ck).quad(c - al * hw - ac * hl, 
					c + al * hw - ac * hl, c + al * hw + ac * hl, c - al * hw + ac * hl, 
					_wood(TrenchNet.COL_PLANK, h * 0.55).lerp(TrenchNet.COL_MUD, 
						0.42 + h * 0.3) * _sunlit, Vector3.UP, TrenchNet.KIND_TIMBER)
			s += PLANK_PITCH + (h - 0.5) * 0.06


	for key in _extra:
		var e: Array = _extra[key]
		if e.size() < 3:
			continue
		var mid: = _centroid(e[0])
		if not box.has_point(mid):
			continue
		var along: Vector2 = e[2]
		var half_len: = TrenchNet.CELL * 0.5
		var s: = - half_len + PLANK_PITCH * 0.5
		while s < half_len:
			var p: = mid + along * s
			var h: = _hp(p, 73)
			if h >= 0.08:
				var al: = Vector3(along.x, 0.0, along.y).rotated(Vector3.UP, (h - 0.5) * 0.16)
				var ac: = Vector3( - al.z, 0.0, al.x)
				var c: = Vector3(p.x, - DEPTH + 0.08 + h * 0.015, p.y)
				var hw: = (0.22 + h * 0.08) * 0.5
				var hl: = TrenchNet.CHANNEL * (0.64 + h * 0.1) * 0.5
				_layer_at(_bufs_detail, ck).quad(c - al * hw - ac * hl, 
					c + al * hw - ac * hl, c + al * hw + ac * hl, c - al * hw + ac * hl, 
					_wood(TrenchNet.COL_PLANK, h * 0.55).lerp(TrenchNet.COL_MUD, 
						0.16 + h * 0.22), Vector3.UP, TrenchNet.KIND_TIMBER)
			s += PLANK_PITCH + (h - 0.5) * 0.06




func _buf_at(ck: Vector2i) -> Buf:
	var b: Buf = _bufs.get(ck)
	if b == null:
		b = Buf.new()
		b.uv_on = look_on
		_bufs[ck] = b
	return b




func _vnoise(x: float, z: float, sd: int) -> float:
	var ix: = floori(x)
	var iz: = floori(z)
	var fx: = x - float(ix)
	var fz: = z - float(iz)
	fx = fx * fx * (3.0 - 2.0 * fx)
	fz = fz * fz * (3.0 - 2.0 * fz)
	var o: = sd * 7919 + _seed * 131
	return lerpf(lerpf(_h(ix + o, iz), _h(ix + 1 + o, iz), fx), 
		lerpf(_h(ix + o, iz + 1), _h(ix + 1 + o, iz + 1), fx), fz)



func _hp(p: Vector2, sd: int) -> float:
	return _h(roundi(p.x * 4.0) + sd * 7919 + _seed * 131, roundi(p.y * 4.0))


func _buf(p: Vector2) -> Buf:
	var span: = TILE * float(CHUNK)
	var ck: = Vector2i(int(floor((p.x + half) / span)), int(floor((p.y + half) / span)))
	var b: Buf = _bufs.get(ck)
	if b == null:
		b = Buf.new()
		b.uv_on = look_on
		_bufs[ck] = b
	return b





static var enabled: = true


static var debug_bands: = false


func _commit() -> void :
	if _mat == null:
		_mat = ShaderMaterial.new()
		_mat.shader = load("res://shaders/trench_surface.gdshader")
		skip_to(_mat)
		winterise(_mat, _style)
		if debug_bands:
			_mat.set_shader_parameter("snow_cover", 0.0)
			_mat.set_shader_parameter("sand_cover", 0.0)
	var cks: = {}
	for d: Dictionary in [_bufs, _bufs_floor, _bufs_detail, _bufs_lip, _chunk_steps, _bags_detail]:
		for ck in d:
			cks[ck] = true
	for ck: Vector2i in cks:
		_commit_chunk(ck)
	_count_verts()





func _commit_chunk(ck: Vector2i) -> void :
	var old: Array = _chunk_nodes.get(ck, [])
	for nd in old:
		if nd != null and is_instance_valid(nd):
			if nd is GeometryInstance3D:
				_detail_nodes.erase(nd)
			if nd is MeshInstance3D:
				_lip_meshes.erase(nd)
				_far_meshes.erase(nd)
			(nd as Node).free()
	var works_mi: = _chunk_mesh(_bufs.get(ck), "Works_%d_%d" % [ck.x, ck.y], true)
	var floor_mi: = _chunk_mesh(_bufs_floor.get(ck), "Floor_%d_%d" % [ck.x, ck.y], false)
	var detail_mi: = _chunk_mesh(_bufs_detail.get(ck), "Detail_%d_%d" % [ck.x, ck.y], false)
	if detail_mi != null:
		_detail_nodes.append(detail_mi)
		detail_mi.visible = _detail_on
	var lip_mi: = _lip_mesh(_bufs_lip.get(ck), "Lip_%d_%d" % [ck.x, ck.y])
	var body: StaticBody3D = null
	var shapes: Array = _chunk_steps.get(ck, [])
	if not shapes.is_empty():
		body = StaticBody3D.new()
		body.name = "FireSteps_%d_%d" % [ck.x, ck.y]
		body.collision_layer = Soldier.LAYER_WORLD
		body.collision_mask = 0
		for sh: Array in shapes:
			var cs: = CollisionShape3D.new()
			var bs: = BoxShape3D.new()
			bs.size = sh[1]
			cs.shape = bs
			cs.transform = Transform3D(sh[2] as Basis, sh[0] as Vector3)
			body.add_child(cs)
		add_child(body)
	_chunk_nodes[ck] = [works_mi, floor_mi, detail_mi, body, lip_mi]

	var bags: Array = _bags_detail.get(ck, [])
	if not bags.is_empty():
		for bmi in TrenchBags.lay(self, bags, "Bags_%d_%d" % [ck.x, ck.y]):
			bmi.visible = _detail_on
			_detail_nodes.append(bmi)
			(_chunk_nodes[ck] as Array).append(bmi)
	_chunk_verts[ck] = Vector3i(_nv(works_mi) + _nv(floor_mi) + _nv(detail_mi)
		+ _nv(lip_mi), _nv(floor_mi), _nv(detail_mi))
	_bufs.erase(ck)
	_bufs_floor.erase(ck)
	_bufs_detail.erase(ck)
	_bufs_lip.erase(ck)
	_bags_detail.erase(ck)


func _chunk_mesh(b: Buf, nm: String, shadows: bool) -> MeshInstance3D:
	if b == null or b.v.is_empty():
		return null
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = b.v
	arr[Mesh.ARRAY_NORMAL] = b.n
	arr[Mesh.ARRAY_COLOR] = b.cl

	if b.uv_on and b.uv.size() == b.v.size():
		arr[Mesh.ARRAY_TEX_UV] = b.uv

	var lods: = {}
	if far_on and not b.cut.is_empty():
		var level: = _far_list(b)
		if not level.is_empty():
			arr[Mesh.ARRAY_INDEX] = _own_list(b.v.size())
			lods[TerrainProps.FAR_LOD_KEY] = level
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], lods)
	var mi: = MeshInstance3D.new()
	mi.name = nm
	mi.mesh = am
	mi.material_override = _mat
	if not shadows:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not lods.is_empty():

		mi.set_meta(&"far_tris", (lods[TerrainProps.FAR_LOD_KEY] as PackedInt32Array).size() / 3)
		_far_keep(mi)
	add_child(mi)
	return mi







func _lip_mesh(b: Buf, nm: String) -> MeshInstance3D:
	if b == null or b.v.is_empty():
		return null
	if _top_tan == Vector4.INF:
		_top_tan = _top_tangent()
	var tt: = PackedFloat32Array()
	tt.resize(b.v.size() * 4)
	for i in b.v.size():
		tt[i * 4] = _top_tan.x
		tt[i * 4 + 1] = _top_tan.y
		tt[i * 4 + 2] = _top_tan.z
		tt[i * 4 + 3] = _top_tan.w
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = b.v
	arr[Mesh.ARRAY_NORMAL] = b.n
	arr[Mesh.ARRAY_TANGENT] = tt

	var lods: = {}
	if far_on and not b.cut.is_empty():
		var level: = _far_list(b)
		if not level.is_empty():
			arr[Mesh.ARRAY_INDEX] = _own_list(b.v.size())
			lods[TerrainProps.FAR_LOD_KEY] = level
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], lods)
	var mi: = MeshInstance3D.new()
	mi.name = nm
	mi.mesh = am
	mi.material_override = _last_mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers |= ExplosionFX.DECAL_LAYER
	if not lods.is_empty():

		mi.set_meta(&"far_tris", (lods[TerrainProps.FAR_LOD_KEY] as PackedInt32Array).size() / 3)
		_far_keep(mi)
	add_child(mi)
	_lip_meshes.append(mi)
	return mi


static func _nv(mi: MeshInstance3D) -> int:
	return mi.mesh.surface_get_array_len(0) if mi != null and mi.mesh != null else 0


func _count_verts() -> void :
	verts = 0
	verts_floor = 0
	verts_detail = 0
	for ck in _chunk_verts:
		var v: Vector3i = _chunk_verts[ck]
		verts += v.x
		verts_floor += v.y
		verts_detail += v.z



func use_material(m: ShaderMaterial) -> void :
	if m == null:
		return
	_mat = m
	skip_to(m)


	if look_on:
		var ar: = get_parent()
		var tf: TrackField = ar.get("tracks") if ar != null else null
		if tf != null:
			tf.apply_to_trench(m)
	for ch in get_children():
		if ch is MeshInstance3D and not _deck_meshes.has(ch) and not _lip_meshes.has(ch):
			(ch as MeshInstance3D).material_override = m


























static var deck_quads_on: bool = not SpeedSwitch.old("deckquads")



static var skip_on: bool = not SpeedSwitch.old("trenchskip")



static func skip_to(m: ShaderMaterial) -> void :
	if m != null:
		m.set_shader_parameter(&"far_skip", 1.0 if skip_on else 0.0)


































static var far_on: bool = not SpeedSwitch.old("trenchfar")


const FAR_SPAN: = 110.0
const FAR_GAP: = 14.0
static var far_from: float = _far_arg("--trenchfarspan=", FAR_SPAN)









const FAR_LINE: = 0.04
const FAR_EDGE: = 0.06
const FAR_ERR: = 0.1
const FAR_TOE: = 0.15
const FAR_PLUMB: = 0.002
static var far_k: float = _far_arg("--trenchfark=", 1.0)

const FAR_RUN: = 16


static var far_made: = 0
static var far_tris: = 0
static var far_tris_far: = 0
static var far_segs: = 0
static var far_laid: = 0
static var far_us: = 0


static var far_proof: = false
static var far_bad: = 0


static var far_why: = PackedInt32Array([0, 0, 0, 0, 0, 0])
static var _iota: = PackedInt32Array()
var _far_now: = false
var _far_meshes: Array[MeshInstance3D] = []



static func _far_arg(key: String, d: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(key):
			return a.substr(key.length()).to_float()
	return d



static func _iota_to(n: int) -> void :
	if _iota.size() < n:
		var from: = _iota.size()
		_iota.resize(n)
		for i in range(from, n):
			_iota[i] = i



static func _own_list(n: int) -> PackedInt32Array:
	_iota_to(n)
	return _iota.slice(0, n)



static func _flat_plain(a4: Vector3, b4: Vector3, b5: Vector3, a5: Vector3) -> bool:
	var o1: = (b4.x - a4.x) * (b5.z - a4.z) - (b4.z - a4.z) * (b5.x - a4.x)
	var o2: = (b5.x - a4.x) * (a5.z - a4.z) - (b5.z - a4.z) * (a5.x - a4.x)
	var o3: = (b4.x - a4.x) * (a5.z - a4.z) - (b4.z - a4.z) * (a5.x - a4.x)
	var o4: = (b5.x - b4.x) * (a5.z - b4.z) - (b5.z - b4.z) * (a5.x - b4.x)
	return o1 * o2 > 0.0 and o3 * o4 > 0.0



static func _off2(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab: = b - a
	var l2: = ab.length_squared()
	if l2 < 1e-12:
		return p.distance_squared_to(a)
	return p.distance_squared_to(a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0))







static func _far_piece(pts: PackedVector2Array, rows: Array[PackedVector3Array], nrm: PackedVector2Array, 
		seg_n: PackedVector2Array, fv: PackedInt32Array, fl: PackedInt32Array, fok: PackedByteArray, 
		fkd: PackedFloat32Array, buf: Buf, lip: Buf) -> void :
	var t0: = Time.get_ticks_usec()
	var n: = rows.size()
	var segs: = fok.size()
	var i: = 0
	while i < segs:
		var lo: = i + 1
		if (fok[i] & 1) == 1:

			var kd: = fkd[i]
			var lim: = mini(i + FAR_RUN, segs)
			var s: = i + 1
			while s < lim and fkd[s] == kd:
				s += 1
			lim = s

			var hi: = lim + 1
			var k: = i + 2
			while k <= lim:
				if not _far_ok(pts, rows, n, i, k, fok, kd):
					hi = k
					break
				lo = k
				if k == lim:
					break
				k = mini(i + (k - i) * 2, lim)
			while hi - lo > 1:
				var mid: = (lo + hi) >> 1
				if _far_ok(pts, rows, n, i, mid, fok, kd):
					lo = mid
				else:
					hi = mid
			if lo > i + 1:
				_far_lay(rows, nrm, seg_n, n, i, lo, fv, fl, fok, kd >= 0.0, buf, lip)
		far_laid += 1
		i = lo
	far_segs += segs
	far_us += Time.get_ticks_usec() - t0



static func _far_ok(pts: PackedVector2Array, rows: Array[PackedVector3Array], n: int, i: int, k: int, 
		fok: PackedByteArray, kd: float) -> bool:
	if (fok[k - 1] & 1) == 0:
		if far_proof:
			far_why[0] += 1
		return false
	var e_line: = FAR_PLUMB
	var e_lip: = FAR_PLUMB
	var e_toe: = FAR_PLUMB
	var e_edge: = FAR_PLUMB
	if kd < 0.0:
		e_line = FAR_LINE
		e_edge = FAR_EDGE
		e_lip = FAR_ERR * far_k
		e_toe = FAR_TOE * far_k
	e_line *= e_line
	e_lip *= e_lip
	e_toe *= e_toe
	e_edge *= e_edge
	var pa: = pts[i]
	var pb: = pts[k % n]
	var a: = rows[i]
	var b: = rows[k % n]
	if not _flat_plain(a[4], b[4], b[5], a[5]):
		if far_proof:
			far_why[1] += 1
		return false
	var a0: = a[0]
	var a3: = a[3]
	var a5: = a[5]
	var b0: = b[0]
	var b3: = b[3]
	var b5: = b[5]
	for m in range(i + 1, k):
		var p: = rows[m]
		if _seg_d2(pts[m], pa, pb) > e_line:
			if far_proof:
				far_why[5] += 1
			return false
		if _off2(p[3], a3, b3) > e_lip or _off2(p[0], a0, b0) > e_toe or _off2(p[5], a5, b5) > e_edge:
			if far_proof:
				far_why[2 if _off2(p[3], a3, b3) > e_lip else (3 if _off2(p[0], a0, b0) > e_toe else 4)] += 1
			return false
	return true





static func _far_lay(rows: Array[PackedVector3Array], nrm: PackedVector2Array, seg_n: PackedVector2Array, n: int, 
		i: int, k: int, fv: PackedInt32Array, fl: PackedInt32Array, fok: PackedByteArray, plumb: bool, 
		buf: Buf, lip: Buf) -> void :
	var a: = rows[i]
	var b: = rows[k % n]
	var sn: = nrm[i] + nrm[k % n]
	sn = sn.normalized() if sn.length_squared() > 1e-06 else seg_n[i]
	var m3: = Vector3(sn.x, 0.0, sn.y)
	var fa: = fok[i]
	var fb: = fok[k - 1]
	for r in 3:
		var fn: = (b[r] - a[r]).cross(a[r + 1] - a[r])
		if fn.length_squared() < 1e-12:
			continue
		var want: = (Vector3.UP * 1.2 - m3) if r == 0 and not plumb else - m3
		var wa: = (fa >> (r + 1)) & 1
		var wb: = (fb >> (r + 1)) & 1
		var qa: = fv[i] + r * 6
		var qb: = fv[k - 1] + r * 6
		_far_quad(buf.far, qa, qa + 5 - wa, qb + 1 + wb, qb + 2 - wb, fn.dot(want) > 0.0)
		if far_proof:
			_far_prove(buf.v, qa, qa + 5 - wa, qb + 1 + wb, qb + 2 - wb, a[r], a[r + 1], b[r], b[r + 1])
	buf.cut.append(fv[i])
	buf.cut.append(fv[k])
	var f3: = (b[3] - a[3]).cross(a[4] - a[3])
	if f3.length_squared() >= 1e-12:
		var wa: = (fa >> 4) & 1
		var wb: = (fb >> 4) & 1
		var qa: = fl[i]
		var qb: = fl[k - 1]
		_far_quad(lip.far, qa, qa + 5 - wa, qb + 1 + wb, qb + 2 - wb, f3.dot(Vector3.UP * 1.6 - m3) > 0.0)
		if far_proof:
			_far_prove(lip.v, qa, qa + 5 - wa, qb + 1 + wb, qb + 2 - wb, a[3], a[4], b[3], b[4])
	var f4: = (b[4] - a[4]).cross(a[5] - a[4])
	if f4.length_squared() >= 1e-12:
		var wa: = (fa >> 5) & 1
		var wb: = (fb >> 5) & 1
		var qa: = fl[i] + 6
		var qb: = fl[k - 1] + 6
		_far_quad(lip.far, qa, qa + 5 - wa, qb + 1 + wb, qb + 2 - wb, f4.y > 0.0)
		if far_proof:
			_far_prove(lip.v, qa, qa + 5 - wa, qb + 1 + wb, qb + 2 - wb, a[4], a[5], b[4], b[5])
	lip.cut.append(fl[i])
	lip.cut.append(fl[k])




static func _far_quad(out: PackedInt32Array, a0: int, a1: int, b0: int, b1: int, toward: bool) -> void :
	if toward:
		out.append(a0)
		out.append(b1)
		out.append(b0)
		out.append(a0)
		out.append(a1)
		out.append(b1)
	else:
		out.append(a0)
		out.append(b0)
		out.append(b1)
		out.append(a0)
		out.append(b1)
		out.append(a1)



static func _far_prove(v: PackedVector3Array, a0: int, a1: int, b0: int, b1: int, pa0: Vector3, pa1: Vector3, 
		pb0: Vector3, pb1: Vector3) -> void :
	var top: = v.size()
	if a0 < 0 or a1 >= top or b0 < 0 or b1 >= top or a1 < 0 or b0 >= top or a0 >= top or b1 < 0:
		far_bad += 4
		return
	if v[a0] != pa0:
		far_bad += 1
	if v[a1] != pa1:
		far_bad += 1
	if v[b0] != pb0:
		far_bad += 1
	if v[b1] != pb1:
		far_bad += 1




static func _far_list(b: Buf) -> PackedInt32Array:
	var t0: = Time.get_ticks_usec()
	var n: = b.v.size()
	_iota_to(n)
	var out: = PackedInt32Array()
	var at: = 0
	for c in range(0, b.cut.size(), 2):
		var from: = b.cut[c]
		var to: = b.cut[c + 1]
		if from < at or to < from or to > n:
			return PackedInt32Array()
		if from > at:
			out.append_array(_iota.slice(at, from))
		at = to
	if at < n:
		out.append_array(_iota.slice(at, n))
	out.append_array(b.far)
	far_us += Time.get_ticks_usec() - t0
	far_made += 1
	far_tris += n / 3
	far_tris_far += out.size() / 3
	return out



func _far_keep(mi: MeshInstance3D) -> void :
	mi.lod_bias = 0.0 if _far_now else 1.0
	_far_meshes.append(mi)



func _far_span(span: float) -> void :
	if not far_on:
		return
	var want: = _far_now
	if span >= far_from:
		want = true
	elif span < far_from - FAR_GAP:
		want = false
	if want == _far_now:
		return
	_far_now = want
	var kept: Array[MeshInstance3D] = []
	for mi in _far_meshes:
		if is_instance_valid(mi):
			mi.lod_bias = 0.0 if want else 1.0
			kept.append(mi)
	_far_meshes = kept



static var quads_laid: = 0
static var quad_cells: = 0





func _region(k: Vector2i, iso: float, sgn: float, y: float, top: = false) -> PackedVector3Array:
	var out: = PackedVector3Array()

	var quads: = top and deck_quads_on
	var whole_at: = PackedInt32Array()
	if quads:

		whole_at.resize((TN + 1) * (TN + 1))

	var f: PackedFloat32Array = _ft[k] if top and _ft.has(k) else _f[k]


	var mark: PackedByteArray = _ft_mark.get(k, PackedByteArray()) if top and meet_on and sgn > 0.0\
	else PackedByteArray()
	var gx0: = k.x * TN
	var gz0: = k.y * TN
	for j in TN:
		var row: = j * NODES
		var z0: = - half + float(gz0 + j) * RES
		var run_from: = -1
		for i in TN + 1:
			var g0: = 0.0
			var g1: = 0.0
			var g2: = 0.0
			var g3: = 0.0
			var full: = false
			if i < TN:
				g0 = sgn * (f[row + i] - iso)
				g1 = sgn * (f[row + i + 1] - iso)
				g2 = sgn * (f[row + NODES + i + 1] - iso)
				g3 = sgn * (f[row + NODES + i] - iso)
				full = g0 > 0.0 and g1 > 0.0 and g2 > 0.0 and g3 > 0.0
			if quads and i < TN:
				whole_at[(j + 1) * (TN + 1) + i + 1] = (1 if full else 0) + whole_at[j * (TN + 1) + i + 1]\
				+ whole_at[(j + 1) * (TN + 1) + i] - whole_at[j * (TN + 1) + i]
				if full:
					continue
			if full:
				if run_from < 0:
					run_from = i
				continue
			if run_from >= 0:
				var xa: = - half + float(gx0 + run_from) * RES
				var xb: = - half + float(gx0 + i) * RES
				var c0: = Vector3(xa, y, z0)
				var c1: = Vector3(xb, y, z0)
				var c2: = Vector3(xb, y, z0 + RES)
				var c3: = Vector3(xa, y, z0 + RES)
				out.append_array(PackedVector3Array([c0, c1, c2, c0, c2, c3]))
				run_from = -1
			if i == TN:
				break
			if not mark.is_empty() and (mark[row + i] == 1 or mark[row + i + 1] == 1
					or mark[row + NODES + i + 1] == 1 or mark[row + NODES + i] == 1)\
					and maxf(maxf(g0, g1), maxf(g2, g3)) > -0.36:
				var fm: PackedFloat32Array = _f[k]
				_cell_mid(out, - half + float(gx0 + i) * RES, z0, g0, g1, g2, g3, 
					_face_dist(k, fm, gx0, gz0, i, j, Vector2(0.5, 0.5)) - iso, y)
				continue
			if g0 <= 0.0 and g1 <= 0.0 and g2 <= 0.0 and g3 <= 0.0:
				continue



			var mid: = 0
			if top and meet_on and sgn > 0.0 and (g0 > 0.0) == (g2 > 0.0)\
			and (g1 > 0.0) == (g3 > 0.0) and (g0 > 0.0) != (g1 > 0.0):
				var fk: PackedFloat32Array = _f[k]
				mid = 1 if _face_dist(k, fk, gx0, gz0, i, j, Vector2(0.5, 0.5)) > iso else -1
			_cell_poly(out, - half + float(gx0 + i) * RES, z0, g0, g1, g2, g3, y, mid)
	if quads and whole_at[(TN + 1) * (TN + 1) - 1] > 0:
		_whole_squares(out, whole_at, gx0, gz0, 0, 0, TN, y)
	return out




static func _whole_in(whole_at: PackedInt32Array, i0: int, j0: int, s: int) -> int:
	var w: = TN + 1
	return whole_at[(j0 + s) * w + i0 + s] - whole_at[j0 * w + i0 + s] - whole_at[(j0 + s) * w + i0]\
	+ whole_at[j0 * w + i0]




func _whole_squares(out: PackedVector3Array, whole_at: PackedInt32Array, gx0: int, gz0: int, i0: int, j0: int, 
		s: int, y: float) -> void :
	var n: = _whole_in(whole_at, i0, j0, s)
	if n == 0:
		return
	if n == s * s:
		var xa: = - half + float(gx0 + i0) * RES
		var xb: = - half + float(gx0 + i0 + s) * RES
		var za: = - half + float(gz0 + j0) * RES
		var zb: = - half + float(gz0 + j0 + s) * RES
		var c0: = Vector3(xa, y, za)
		var c1: = Vector3(xb, y, za)
		var c2: = Vector3(xb, y, zb)
		var c3: = Vector3(xa, y, zb)
		out.append_array(PackedVector3Array([c0, c1, c2, c0, c2, c3]))
		quads_laid += 1
		quad_cells += n
		return
	var h: = s >> 1
	_whole_squares(out, whole_at, gx0, gz0, i0, j0, h, y)
	_whole_squares(out, whole_at, gx0, gz0, i0 + h, j0, h, y)
	_whole_squares(out, whole_at, gx0, gz0, i0, j0 + h, h, y)
	_whole_squares(out, whole_at, gx0, gz0, i0 + h, j0 + h, h, y)





func _cell_poly(out: PackedVector3Array, x0: float, z0: float, g0: float, 
		g1: float, g2: float, g3: float, y: float, mid: = 0) -> void :
	var cs: = [Vector3(x0, y, z0), Vector3(x0 + RES, y, z0), 
		Vector3(x0 + RES, y, z0 + RES), Vector3(x0, y, z0 + RES)]
	var gs: = [g0, g1, g2, g3]
	var saddle: = (g0 > 0.0) == (g2 > 0.0) and (g1 > 0.0) == (g3 > 0.0)\
	and (g0 > 0.0) != (g1 > 0.0)

	if saddle and (mid < 0 or (mid == 0 and g0 + g1 + g2 + g3 <= 0.0)):
		for c in 4:
			if gs[c] > 0.0:
				var pv: = (c + 3) % 4
				var nx: = (c + 1) % 4
				out.append(_cross_pt(cs[pv], gs[pv], cs[c], gs[c]))
				out.append(cs[c])
				out.append(_cross_pt(cs[c], gs[c], cs[nx], gs[nx]))
		return
	var poly: = PackedVector3Array()
	for c in 4:
		var nx: = (c + 1) % 4
		if gs[c] > 0.0:
			poly.append(cs[c])
		if (gs[c] > 0.0) != (gs[nx] > 0.0):
			poly.append(_cross_pt(cs[c], gs[c], cs[nx], gs[nx]))
	for t in range(1, poly.size() - 1):
		out.append(poly[0])
		out.append(poly[t])
		out.append(poly[t + 1])


static func _cross_pt(pa: Vector3, ga: float, pb: Vector3, gb: float) -> Vector3:
	return pa.lerp(pb, ga / (ga - gb))





func _cell_mid(out: PackedVector3Array, x0: float, z0: float, g0: float, g1: float, g2: float, 
		g3: float, gm: float, y: float) -> void :
	var cs: = [Vector3(x0, y, z0), Vector3(x0 + RES, y, z0), 
		Vector3(x0 + RES, y, z0 + RES), Vector3(x0, y, z0 + RES)]
	var gs: = [g0, g1, g2, g3]
	var cm: = Vector3(x0 + RES * 0.5, y, z0 + RES * 0.5)
	for c in 4:
		var nx: = (c + 1) % 4
		var vs: = [cs[c], cs[nx], cm]
		var vg: = [gs[c], gs[nx], gm]
		var poly: = PackedVector3Array()
		for q in 3:
			var q2: = (q + 1) % 3
			if vg[q] > 0.0:
				poly.append(vs[q])
			if (vg[q] > 0.0) != (vg[q2] > 0.0):
				poly.append(_cross_pt(vs[q], vg[q], vs[q2], vg[q2]))
		for t in range(1, poly.size() - 1):
			out.append(poly[0])
			out.append(poly[t])
			out.append(poly[t + 1])














func lay_deck(mat: Material, rects: Array = []) -> void :
	_last_mat = mat
	_last_rects = rects
	for lm in _lip_meshes:
		if is_instance_valid(lm):
			lm.material_override = mat
	if _walls_k.is_empty() and not _raw.is_empty():
		_file_walls()


	var by_tile: = {}
	for r: Rect2 in rects:
		var tx0: = clampi(int(floor((r.position.x + half) / TILE)), 0, nt - 1)
		var tx1: = clampi(int(floor((r.end.x + half - 0.001) / TILE)), 0, nt - 1)
		var tz0: = clampi(int(floor((r.position.y + half) / TILE)), 0, nt - 1)
		var tz1: = clampi(int(floor((r.end.y + half - 0.001) / TILE)), 0, nt - 1)
		for tz in range(tz0, tz1 + 1):
			for tx in range(tx0, tx1 + 1):
				var tk: = Vector2i(tx, tz)
				if not _f.has(tk):
					continue
				if not by_tile.has(tk):
					by_tile[tk] = []
				(by_tile[tk] as Array).append(r)
	for k: Vector2i in _f:
		var tile: = Rect2( - half + float(k.x) * TILE, - half + float(k.y) * TILE, 
			TILE, TILE)
		var whole: = rects.is_empty()
		var over: Array = []
		if not whole:
			for r: Rect2 in by_tile.get(k, []):
				if r.encloses(tile):
					whole = true
					break
				if r.intersects(tile):
					over.append(r.intersection(tile))



		if (pit_cut_on and not cuts.is_empty()) or (water_cut_on and not water.is_empty()):
			var hit: Array = []
			if pit_cut_on:
				for cut: Rect2 in cuts:
					if cut.intersects(tile):
						hit.append(cut)
			if water_cut_on:
				for wr: Rect2 in water:
					if wr.intersects(tile):
						hit.append(wr)
			if not hit.is_empty():
				over = _minus_rects([tile] if whole else over, hit)
				whole = false
		var sig: = 0 if whole else (hash(over) | 1)
		var have: Array = _deck_tiles.get(k, [])
		if not have.is_empty() and int(have[2]) == sig:
			if have[0] != null:
				(have[0] as MeshInstance3D).material_override = mat
			if _picture_owed.has(k):
				(_picture_owed[k] as Array)[0] = mat
			continue
		_lay_tile(k, mat, over, whole, sig)



var _deck_tiles: = {}











var cuts: Array[Rect2] = []
static var pit_cut_on: = not UserArgs.args.has("--nopitcut")





var water: Array[Rect2] = []
static var water_cut_on: = not UserArgs.args.has("--olddryruns")











static var split_on: = not UserArgs.args.has("--nodigsplit")

var _picture_owed: = {}
var _pic_ok: = -1

var _walls_k: = {}
static var _top_tan: = Vector4.INF


func _file_walls() -> void :
	_walls_k.clear()
	for ck: Vector2i in _chunk_raw:
		for li in _chunk_raw[ck]:
			_file_wall_piece(li)



func _file_walls_chunk(ck: Vector2i) -> void :
	for dz in CHUNK:
		for dx in CHUNK:
			_walls_k.erase(Vector2i(ck.x * CHUNK + dx, ck.y * CHUNK + dz))
	for li in _chunk_raw.get(ck, PackedInt32Array()):
		_file_wall_piece(li)


func _file_wall_piece(li: int) -> void :
	var loop: = _raw[li]
	var n: = loop.size()
	var closed: = li >= _raw_closed.size() or _raw_closed[li] == 1
	for i in (n if closed else n - 1):
		var a: = loop[i]
		var b: = loop[(i + 1) % n]
		var mid: = (a + b) * 0.5
		var k: = Vector2i(clampi(int(floor((mid.x + half) / TILE)), 0, nt - 1), 
			clampi(int(floor((mid.y + half) / TILE)), 0, nt - 1))
		if not _walls_k.has(k):
			_walls_k[k] = []
		(_walls_k[k] as Array).append(a)
		(_walls_k[k] as Array).append(b)







var _prof_ok: = -1
var _prof_game: Node = null


func _pb() -> int:
	if _prof_ok < 0:



		if not is_inside_tree():
			return 0
		_prof_game = _game_node()
		_prof_ok = 1 if _prof_game != null and _prof_game.has_method("_prof_begin") else 0
	return _prof_game._prof_begin() if _prof_ok == 1 else 0




func _game_node() -> Node:
	if not is_inside_tree():
		return null
	var g: Node = get_tree().current_scene
	if g != null and g.has_method("_prof_begin"):
		return g
	var p: = get_parent()
	while p != null:
		if p.has_method("_prof_begin"):
			return p
		p = p.get_parent()
	return null


func _pe(key: StringName, t0: int) -> void :
	if _prof_ok == 1:
		_prof_game._prof_end(key, t0)


func _lay_tile(k: Vector2i, mat: Material, clip: Array, whole: bool, sig: int) -> void :
	var have: Array = _deck_tiles.get(k, [])
	var old_mi: MeshInstance3D = null
	var old_body: StaticBody3D = null
	if not have.is_empty():
		if have[0] != null and is_instance_valid(have[0]):
			old_mi = have[0]
		if have[1] != null and is_instance_valid(have[1]):
			old_body = have[1]
	if _top_tan == Vector4.INF:
		_top_tan = _top_tangent()

	var tls: = _pb()
	var twc: = _pb()
	var faces: = _region(k, 0.0, 1.0, 0.0)
	if not whole:
		faces = _inside_rects(faces, clip)
	faces.append_array(_region(k, 0.0, -1.0, - DEPTH))
	_pe(&"lay_walk_col", twc)
	var ws: Array = _walls_k.get(k, [])
	for i in range(0, ws.size(), 2):
		var a: Vector2 = ws[i]
		var b: Vector2 = ws[i + 1]
		var a0: = Vector3(a.x, 0.0, a.y)
		var b0: = Vector3(b.x, 0.0, b.y)
		var a1: = Vector3(a.x, - DEPTH, a.y)
		var b1: = Vector3(b.x, - DEPTH, b.y)
		faces.append_array(PackedVector3Array([a0, b0, b1, a0, b1, a1]))
	var body: StaticBody3D = null
	if not faces.is_empty():
		var tfc: = _pb()
		var shape: = ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(faces)
		_pe(&"lay_faces", tfc)
		if old_body != null and old_body.get_child_count() > 0:


			(old_body.get_child(0) as CollisionShape3D).shape = shape
			body = old_body
			old_body = null
		else:
			body = StaticBody3D.new()
			body.name = "Ground_%d_%d" % [k.x, k.y]
			body.collision_layer = Soldier.LAYER_WORLD
			body.collision_mask = 0
			var cs: = CollisionShape3D.new()
			cs.shape = shape
			body.add_child(cs)
			add_child(body)
	if old_body != null:
		old_body.free()
	_pe(&"lay_shape", tls)
	_deck_tiles[k] = [old_mi, body, sig]


	if split_on and _picture_ok():
		if not _bare_now(old_mi):
			_picture_owed[k] = [mat, clip, whole]
			return
		_picture_owed.erase(k)
		var tb: = Time.get_ticks_usec()
		_lay_picture(k, mat, clip, whole)
		bare_n += 1
		bare_us += Time.get_ticks_usec() - tb
		return
	_lay_picture(k, mat, clip, whole)









static var bare_now_on: = not UserArgs.args.has("--oldbaretile")
const BARE_NOW_MAX: = 4
var _bare_frame: = -1
var _bare_n: = 0

static var bare_n: = 0
static var bare_us: = 0


func _bare_now(old_mi: MeshInstance3D) -> bool:
	if not bare_now_on or old_mi != null:
		return false
	var f: = Engine.get_process_frames()
	if f != _bare_frame:
		_bare_frame = f
		_bare_n = 0
	if _bare_n >= BARE_NOW_MAX:
		return false
	_bare_n += 1
	return true





func _lay_picture(k: Vector2i, mat: Material, clip: Array, whole: bool) -> void :
	var have: Array = _deck_tiles.get(k, [])
	if have.is_empty() or not _f.has(k):
		return
	var old_mi: MeshInstance3D = null
	if have[0] != null and is_instance_valid(have[0]):
		old_mi = have[0]
	if _top_tan == Vector4.INF:
		_top_tan = _top_tangent()
	var tlm: = _pb()
	var twk: = _pb()
	var top: = _region(k, DECK_ISO, 1.0, 0.0, true)
	_pe(&"lay_walk_top", twk)
	if not whole:
		top = _inside_rects(top, clip)
	var mi: MeshInstance3D = null
	if not top.is_empty():
		var tup: = _pb()
		var nn: = PackedVector3Array()
		nn.resize(top.size())
		nn.fill(Vector3.UP)
		var tt: = PackedFloat32Array()
		tt.resize(top.size() * 4)
		for i in top.size():
			tt[i * 4] = _top_tan.x
			tt[i * 4 + 1] = _top_tan.y
			tt[i * 4 + 2] = _top_tan.z
			tt[i * 4 + 3] = _top_tan.w
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = top
		arr[Mesh.ARRAY_NORMAL] = nn
		arr[Mesh.ARRAY_TANGENT] = tt
		var am: = ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		if old_mi != null:
			mi = old_mi
			old_mi = null
			mi.mesh = am
			mi.material_override = mat
		else:
			mi = MeshInstance3D.new()
			mi.name = "Deck_%d_%d" % [k.x, k.y]
			mi.mesh = am
			mi.material_override = mat

			mi.layers |= ExplosionFX.DECAL_LAYER
			add_child(mi)
			_deck_meshes.append(mi)
		_pe(&"lay_upload", tup)
	if old_mi != null:
		_deck_meshes.erase(old_mi)
		old_mi.free()
	_pe(&"lay_mesh", tlm)
	have[0] = mi



func _picture_ok() -> bool:
	if _pic_ok < 0:
		if not is_inside_tree():
			return false
		var g: = _game_node()
		_pic_ok = 1 if g != null and g.has_method("_idle_work") else 0
	return _pic_ok == 1



func picture_owed() -> bool:
	return not _picture_owed.is_empty()












static var old_pay: = UserArgs.args.has("--olddeckpay")

const PAY_US: = 2500

static var paid_n: = 0
static var paid_us: = 0


func pay_picture(all: = false, until_us: = 0) -> bool:
	if _picture_owed.is_empty():
		return false
	var paid: = 0
	if all or old_pay:
		for k: Vector2i in _picture_owed.keys():
			var o: Array = _picture_owed[k]
			_picture_owed.erase(k)
			_lay_picture(k, o[0], o[1], bool(o[2]))
			paid += 1
			if not all:
				break
		return paid > 0
	var t0: = Time.get_ticks_usec()
	var eye: = _eye_ground()
	while not _picture_owed.is_empty():
		var k: = _next_owed(eye)
		var o: Array = _picture_owed[k]
		_picture_owed.erase(k)
		_lay_picture(k, o[0], o[1], bool(o[2]))
		paid += 1

		var now: = Time.get_ticks_usec()
		if now - t0 >= PAY_US or (until_us > 0 and now >= until_us):
			break
	paid_n += paid
	paid_us += Time.get_ticks_usec() - t0
	return paid > 0



func _next_owed(eye: Vector2) -> Vector2i:
	var best: = Vector2i.MAX
	var best_bare: = false
	var best_d: = INF
	for k: Vector2i in _picture_owed:
		var have: Array = _deck_tiles.get(k, [])
		var bare: = have.is_empty() or have[0] == null or not is_instance_valid(have[0])
		if best_bare and not bare:
			continue
		var mid: = Vector2( - half + (float(k.x) + 0.5) * TILE, - half + (float(k.y) + 0.5) * TILE)
		var d: = mid.distance_squared_to(eye) if eye.x != INF else 0.0
		if (bare and not best_bare) or d < best_d:
			best = k
			best_bare = bare
			best_d = d

	if best == Vector2i.MAX:
		for k: Vector2i in _picture_owed:
			return k
	return best



func _eye_ground() -> Vector2:
	if not is_inside_tree():
		return Vector2.INF
	var cam: = get_viewport().get_camera_3d()
	if cam == null:
		return Vector2.INF
	var p: = cam.global_position
	var fwd: = - cam.global_transform.basis.z
	if fwd.y > -0.01:
		return Vector2(p.x, p.z)
	var t: = - p.y / fwd.y
	return Vector2(p.x + fwd.x * t, p.z + fwd.z * t)



func flush_picture() -> void :
	pay_picture(true)






static func _inside_rects(tris: PackedVector3Array, rects: Array) -> PackedVector3Array:
	var out: = PackedVector3Array()
	for t in range(0, tris.size(), 3):
		var a: = tris[t]
		var b: = tris[t + 1]
		var c: = tris[t + 2]
		var lo: = Vector2(minf(a.x, minf(b.x, c.x)), minf(a.z, minf(b.z, c.z)))
		var hi: = Vector2(maxf(a.x, maxf(b.x, c.x)), maxf(a.z, maxf(b.z, c.z)))
		for r: Rect2 in rects:
			if hi.x <= r.position.x or lo.x >= r.end.x\
			or hi.y <= r.position.y or lo.y >= r.end.y:
				continue
			if lo.x >= r.position.x and hi.x <= r.end.x\
			and lo.y >= r.position.y and hi.y <= r.end.y:
				out.append(a)
				out.append(b)
				out.append(c)
				break
			var poly: = PackedVector3Array([a, b, c])
			poly = _clip_half(poly, 0, r.position.x, false)
			poly = _clip_half(poly, 0, r.end.x, true)
			poly = _clip_half(poly, 2, r.position.y, false)
			poly = _clip_half(poly, 2, r.end.y, true)
			for i in range(1, poly.size() - 1):
				out.append(poly[0])
				out.append(poly[i])
				out.append(poly[i + 1])
	return out




static func _clip_half(poly: PackedVector3Array, axis: int, v: float, 
		keep_less: bool) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var n: = poly.size()
	for i in n:
		var p: = poly[i]
		var q: = poly[(i + 1) % n]
		var dp: = (p.x if axis == 0 else p.z) - v
		var dq: = (q.x if axis == 0 else q.z) - v
		if keep_less:
			dp = - dp
			dq = - dq
		if dp >= 0.0:
			out.append(p)
		if (dp >= 0.0) != (dq >= 0.0):
			out.append(p.lerp(q, dp / (dp - dq)))
	return out




static func _top_tangent() -> Vector4:
	var arrs: = BoxMesh.new().get_mesh_arrays()
	var nn: PackedVector3Array = arrs[Mesh.ARRAY_NORMAL]
	var tt: PackedFloat32Array = arrs[Mesh.ARRAY_TANGENT]
	for i in nn.size():
		if nn[i].y > 0.9:
			return Vector4(tt[i * 4], tt[i * 4 + 1], tt[i * 4 + 2], tt[i * 4 + 3])
	return Vector4(1.0, 0.0, 0.0, 1.0)




func _hole_rects() -> Array:
	var rows: = {}
	for k: Vector2i in _f:
		if not rows.has(k.y):
			rows[k.y] = []
		(rows[k.y] as Array).append(k.x)
	var out: Array = []
	for tz: int in rows:
		var xs: Array = rows[tz]
		xs.sort()
		var start: int = xs[0]
		var prev: int = xs[0]
		for idx in range(1, xs.size() + 1):
			if idx < xs.size() and int(xs[idx]) == prev + 1:
				prev = xs[idx]
				continue
			out.append(Rect2( - half + float(start) * TILE, - half + float(tz) * TILE, 
				float(prev - start + 1) * TILE, TILE))
			if idx < xs.size():
				start = xs[idx]
				prev = xs[idx]
	return out



func minus_tiles(rects: Array) -> Array:
	return _minus_rects(rects, _holes)




static func _minus_rects(rects: Array, cut_by: Array) -> Array:
	for cut: Rect2 in cut_by:
		var next: Array = []
		for r: Rect2 in rects:
			if not r.intersects(cut):
				next.append(r)
				continue
			var x0: = maxf(r.position.x, cut.position.x)
			var x1: = minf(r.end.x, cut.end.x)
			var z0: = maxf(r.position.y, cut.position.y)
			var z1: = minf(r.end.y, cut.end.y)
			if z0 - r.position.y > 0.01:
				next.append(Rect2(r.position.x, r.position.y, r.size.x, z0 - r.position.y))
			if r.end.y - z1 > 0.01:
				next.append(Rect2(r.position.x, z1, r.size.x, r.end.y - z1))
			if x0 - r.position.x > 0.01:
				next.append(Rect2(r.position.x, z0, x0 - r.position.x, z1 - z0))
			if r.end.x - x1 > 0.01:
				next.append(Rect2(x1, z0, r.end.x - x1, z1 - z0))
		rects = next
	return rects



func owns(x: float, z: float) -> bool:
	var tx: = int(floor((x + half) / TILE))
	var tz: = int(floor((z + half) / TILE))
	return _f.has(Vector2i(tx, tz))





static func _h(a: int, b: int) -> float:
	var x: = (a * 73856093) ^ (b * 19349663)
	x = (x ^ (x >> 13)) * 1274126177
	x = x ^ (x >> 16)
	return float(x & 65535) / 65535.0




static func _wood(base: Color, h: float) -> Color:



	var d: = base.lightened(0.03 + 0.15 * h)
	var dg: = (d.r + d.g + d.b) / 3.0
	return d.lerp(Color(dg, dg, dg), 0.22 * h)













const DUG_CELL: = 4.0

const ST_CELL: = 2.0




const SLOT_EVERY: = 3.2
const SLOT_EVERY_PIT: = 1.7
const SLOT_EVERY_POST: = 2.3

var _dug: = {}


var _dead: = PackedVector3Array()



var _st_pos: = PackedVector2Array()
var _st_nrm: = PackedVector2Array()
var _st_run: = PackedInt32Array()
var _st_loop: = PackedInt32Array()
var _st_prof: = PackedFloat32Array()

var _st_board: = PackedByteArray()
var _st_grid: = {}


func _index_dug() -> void :
	_dug.clear()
	_dead_by_tile.clear()
	for k: Vector2i in _f:
		_index_dug_tile(k)
	_gather_dead()




func _index_dug_tile(k: Vector2i) -> void :
	var per: = int(TILE / DUG_CELL)
	var cx0: = floori(( - half + float(k.x) * TILE) / DUG_CELL)
	var cz0: = floori(( - half + float(k.y) * TILE) / DUG_CELL)
	for cz in range(cz0, cz0 + per):
		for cx in range(cx0, cx0 + per):
			_dug.erase(Vector2i(cx, cz))
	var dead: = PackedVector3Array()
	var f: PackedFloat32Array = _f[k]
	var gx0: = k.x * TN
	var gz0: = k.y * TN
	for j in range(0, NODES, 2):
		for i in range(0, NODES, 2):
			var v: = f[j * NODES + i]
			if v >= 0.0:
				continue
			var x: = - half + float(gx0 + i) * RES
			var z: = - half + float(gz0 + j) * RES
			_dug[Vector2i(floori(x / DUG_CELL), floori(z / DUG_CELL))] = true
			if v < -0.25:
				dead.append(Vector3(x, 0.0, z))
	_dead_by_tile[k] = dead


func _gather_dead() -> void :
	_dead = PackedVector3Array()
	for k in _dead_by_tile:
		_dead.append_array(_dead_by_tile[k])



var _dead_by_tile: = {}


func _index_stations() -> void :
	_st_indexed = true
	_st_grid.clear()


	for ck: Vector2i in _chunk_st:
		var r: Vector2i = _chunk_st[ck]
		for i in range(r.x, r.y):
			var k: = Vector2i(floori(_st_pos[i].x / ST_CELL), floori(_st_pos[i].y / ST_CELL))
			if not _st_grid.has(k):
				_st_grid[k] = []
			(_st_grid[k] as Array).append(i)




func _reindex_chunks(old_st: Dictionary) -> void :
	for ck: Vector2i in old_st:
		var was: Vector2i = old_st[ck]
		for i in range(maxi(was.x, 0), maxi(was.y, 0)):
			var k: = Vector2i(floori(_st_pos[i].x / ST_CELL), floori(_st_pos[i].y / ST_CELL))
			var cell = _st_grid.get(k)
			if cell != null:
				(cell as Array).erase(i)
				if (cell as Array).is_empty():
					_st_grid.erase(k)
		var now: Vector2i = _chunk_st.get(ck, Vector2i.ZERO)
		for i in range(now.x, now.y):
			var k2: = Vector2i(floori(_st_pos[i].x / ST_CELL), floori(_st_pos[i].y / ST_CELL))
			if not _st_grid.has(k2):
				_st_grid[k2] = []
			(_st_grid[k2] as Array).append(i)
	reindexed += 1




func _station_near(p: Vector2) -> int:
	var c: = Vector2i(floori(p.x / ST_CELL), floori(p.y / ST_CELL))
	var best: = -1
	var gap: = INF
	for dz in range(-2, 3):
		for dx in range(-2, 3):
			for i: int in _st_grid.get(Vector2i(c.x + dx, c.y + dz), []):
				var r: = p - _st_pos[i]
				if r.dot(_st_nrm[i]) < -0.2:
					continue
				var d: = r.length_squared()
				if d < gap:
					gap = d
					best = i
	return best




func near_dug(p: Vector3, r: float) -> bool:
	var d: = sdf(p.x, p.z)
	if d < minf(r, BAND - 0.2):
		return true
	if r <= BAND - 0.2:
		return false
	var c0: = Vector2i(floori((p.x - r) / DUG_CELL), floori((p.z - r) / DUG_CELL))
	var c1: = Vector2i(floori((p.x + r) / DUG_CELL), floori((p.z + r) / DUG_CELL))
	var r2: = r * r
	for cz in range(c0.y, c1.y + 1):
		for cx in range(c0.x, c1.x + 1):
			if not _dug.has(Vector2i(cx, cz)):
				continue
			var ex: = maxf(maxf(float(cx) * DUG_CELL - p.x, p.x - float(cx + 1) * DUG_CELL), 0.0)
			var ez: = maxf(maxf(float(cz) * DUG_CELL - p.z, p.z - float(cz + 1) * DUG_CELL), 0.0)
			if ex * ex + ez * ez <= r2:
				return true
	return false





func bank_y(p: Vector3) -> float:
	var d: = sdf(p.x, p.z)
	if d < 0.0:
		return - DEPTH
	if d > BAND - 0.2:
		return 0.0
	var i: = _station_near(Vector2(p.x, p.z))
	if i < 0:
		return 0.0
	var o: = i * 10
	var y: = - BANK_SINK
	for s in 4:
		var x0: = _st_prof[o + s * 2]
		var x1: = _st_prof[o + s * 2 + 2]
		if d <= x1 or s == 3:
			if d > x1:
				break
			y = lerpf(_st_prof[o + s * 2 + 1], _st_prof[o + s * 2 + 3], 
				clampf((d - x0) / maxf(x1 - x0, 0.001), 0.0, 1.0))
			break
	return maxf(y, 0.0)




func lip_height(at: Vector3, out: Vector3) -> float:
	return bank_y(at + out * 0.05)






func crossing(from: Vector3, to: Vector3, inside_now: bool, probe: float) -> Dictionary:
	var flat: = Vector3(to.x - from.x, 0.0, to.z - from.z)
	var total: = minf(flat.length(), probe)
	if total < 0.05:
		return {}
	var dir: = flat.normalized()
	var base: = Vector3(from.x, 0.0, from.z)
	var steps: = maxi(2, int(ceil(total / 0.12)))
	var prev: = base
	for i in range(1, steps + 1):
		var p: = base + dir * (total * float(i) / float(steps))
		var now_in: = sdf(p.x, p.z) < 0.0
		if now_in == inside_now:
			prev = p
			continue
		var a: = prev
		var b: = p
		for _k in 7:
			var m: = a.lerp(b, 0.5)
			if (sdf(m.x, m.z) < 0.0) == inside_now:
				a = m
			else:
				b = m
		var boundary: = a.lerp(b, 0.5)
		var g: = normal_at(boundary.x, boundary.z)
		var out: = Vector3(g.x, 0.0, g.y)
		if out.length_squared() < 0.25:
			out = dir if inside_now else - dir
		var inside: = boundary - out * 0.5
		inside.y = - DEPTH
		var outside: = boundary + out * 0.75
		outside.y = 0.0
		var got: = {
			"entering": now_in, 
			"inside": inside, 
			"outside": outside, 
			"direction": - out if now_in else out, 
			"crest": boundary + Vector3.UP * lip_height(boundary, out), 
		}







		if planks != null and is_instance_valid(planks) and planks.over(Vector2(boundary.x, boundary.z), 0.4):
			if not inside_now:
				return {}
			got["barred"] = true
			return got
		if barred_at(Vector2(boundary.x, boundary.z), BAR_LIP_SLACK):




			var here: = sdf(base.x, base.z)
			var first: = base + dir * (total / float(steps))
			if not inside_now and here < 0.0 and sdf(first.x, first.z) >= here - 0.005:
				return {}
			got["barred"] = true
		return got
	return {}








const OPEN_IN_R: = [0.45, 0.75, 1.05, 1.35, 1.65]

const OPEN_IN_DEEP: = -0.3


func open_way_in(from: Vector3, toward: Vector3) -> Vector3:
	var base: = Vector3(from.x, 0.0, from.z)
	for r: float in OPEN_IN_R:
		var best: = Vector3.INF
		var best_d: = INF
		for i in 16:
			var a: = TAU * float(i) / 16.0
			var q: = base + Vector3(cos(a) * r, 0.0, sin(a) * r)
			if sdf(q.x, q.z) > OPEN_IN_DEEP:
				continue
			var fl: = Vector3(q.x, - DEPTH, q.z)
			var c: = crossing(from, fl, false, r + 0.5)
			if c.is_empty() or bool(c.get("barred", false)) or not bool(c.get("entering", false)):
				continue
			var d: = Vector2(toward.x - q.x, toward.z - q.z).length()
			if d < best_d:
				best_d = d
				best = fl
		if best != Vector3.INF:
			return best
	return Vector3.INF






func wall_side(p: Vector3, facing: Vector3, side: int, reach: float, 
		wc: TrenchNet.WallContact) -> bool:
	if sdf(p.x, p.z) >= 0.0:
		return false
	var fl: = sqrt(facing.x * facing.x + facing.z * facing.z)
	if fl < 0.001:
		return false

	var sd: = Vector2(facing.z / fl, - facing.x / fl)
	if side != 0:
		sd = - sd
	var o: = Vector2(p.x, p.z)
	var t: = 0.0
	var q: = o
	for _i in 16:
		var d: = sdf(q.x, q.y)
		if d >= -0.01:
			break
		t += maxf( - d, 0.02)
		if t > reach + 0.4:
			return false
		q = o + sd * t
	var n: = normal_at(q.x, q.y)


	if n.dot(sd) < 0.35:
		return false
	var gap: = (q - o).dot(n)
	if gap > reach:
		return false
	wc.gap = maxf(gap, 0.0)
	wc.normal = Vector3( - n.x, 0.0, - n.y)
	wc.along = Vector3( - n.y, 0.0, n.x)
	wc.point = Vector3(p.x + n.x * gap, p.y, p.z + n.y * gap)
	return true





func make_slots() -> Array[CoverPoint]:
	var out: Array[CoverPoint] = []
	for ck in _chunk_sites:
		for i in _chunk_sites[ck]:
			var s: = _st_pos[i]

			if planks != null and is_instance_valid(planks) and planks.over(s, 0.6):
				continue
			var m: = _st_nrm[i]
			var o: int = i * 10
			var m3: = Vector3(m.x, 0.0, m.y)
			var lip: = Vector3(s.x, _st_prof[o + 1], s.y) + m3 * _st_prof[o]
			var foot: = s - m * (FLOOR_POST if floor_posts else STEP_TREAD * 0.5 + 0.08)
			var cp: = CoverPoint.new()



			cp.position = Vector3(foot.x, - DEPTH + (0.0 if floor_posts else STEP_H), foot.y)
			cp.normal = - m3
			cp.kind = CoverPoint.Kind.TRENCH
			cp.half_width = 0.9
			cp.brace_at = lip
			cp.mount_at = lip
			cp.mass_lip = lip
			cp.mass_crown = Vector3(s.x, _st_prof[o + 5], s.y) + m3 * _st_prof[o + 4]
			cp.mass_depth = _st_prof[o + 8] - _st_prof[o]
			out.append(cp)
	if bends_on:
		_bend_slots(out)
	return out


















static var bends_on: = not UserArgs.args.has("--nobends")

const BEND_ARM: = 3.5




const BEND_MIN: = 20.0

const BEND_APART: = 4.0

const BEND_BACK: = 1.2

const BEND_WALL: = 0.42



const BEND_PROBES: Array[float] = [4.0, 6.5, 9.0, 12.0, 15.0]


const BEND_TURNS: Array[float] = [0.0, 30.0, 55.0]
const BEND_SAMPLE: = 0.5


const BEND_CLEAR: = 0.8



var _bend_geo: = {}


var _chunk_ver: = {}

var bend_found: = 0
var bend_proved: = 0
var bend_laid: = 0


func _bend_slots(out: Array[CoverPoint]) -> void :
	bend_found = 0
	bend_proved = 0
	bend_laid = 0


	var near: = {}
	var filed: = false
	for ri in works.runs.size() + _synth.size():
		var r: = _run(ri)
		if r.closed or r.pts.size() < 2 or r.kind == FrontWorks.Kind.PIT\
		or r.kind == FrontWorks.Kind.DUGOUT:
			continue
		var a: = r.pts[0]
		var z: = r.pts[r.pts.size() - 1]
		var sig: = Vector3(float(r.pts.size()), a.x + a.y * 7.0, z.x * 3.0 + z.y)
		var have: Array = _bend_geo.get(ri, [])
		if have.is_empty() or have[0] != sig:
			have = [sig, _bends_of(r)]
			_bend_geo[ri] = have
		for g: Array in have[1]:
			bend_found += 1
			var ver: int = int(_chunk_ver.get(g[6], 0)) + int(_chunk_ver.get(g[7], 0)) * 7919
			if int(g[4]) != ver:
				g[4] = ver
				var proved = _prove_bend(g)
				if proved != null:
					if not filed:
						filed = true
						for cp in out:
							if cp.kind != CoverPoint.Kind.TRENCH:
								continue
							var k: = Vector2i(floori(cp.position.x), floori(cp.position.z))
							if not near.has(k):
								near[k] = PackedVector2Array()
							(near[k] as PackedVector2Array).append(Vector2(cp.position.x, cp.position.z))
					var p: Vector2 = proved[0]
					for dz in range(-1, 2):
						for dx in range(-1, 2):
							for q: Vector2 in near.get(Vector2i(floori(p.x) + dx, floori(p.y) + dz), 
									PackedVector2Array()):
								if q.distance_to(p) < BEND_CLEAR:
									proved = _bend_no(&"crowded")
				g[5] = proved
			var d = g[5]
			if d == null:
				continue

			if planks != null and is_instance_valid(planks) and planks.over(Vector2(d[5].x, d[5].z), 0.6):
				continue
			bend_proved += 1
			var cp: = CoverPoint.new()
			cp.position = d[5]
			cp.normal = d[1]
			cp.kind = CoverPoint.Kind.HIGH
			cp.low = true
			cp.lean_axis = d[2]
			cp.step = float(d[3])
			cp.half_width = 0.5
			out.append(cp)
			bend_laid += 1






func _bends_of(r: FrontWorks.Run) -> Array:
	var pts: = _resample_open(r.pts, BEND_SAMPLE)
	var n: = pts.size()
	var out: Array = []
	if n < 5:
		return out
	var s: = PackedFloat32Array()
	s.resize(n)
	for i in range(1, n):
		s[i] = s[i - 1] + pts[i].distance_to(pts[i - 1])
	var length: = s[n - 1]
	var turn: = PackedFloat32Array()
	turn.resize(n)
	for i in n:
		if s[i] < BEND_ARM or s[i] > length - BEND_ARM:
			continue
		var u: = (pts[i] - _along(pts, s, s[i] - BEND_ARM)).normalized()
		var v: = (_along(pts, s, s[i] + BEND_ARM) - pts[i]).normalized()
		turn[i] = rad_to_deg(atan2(u.x * v.y - u.y * v.x, u.dot(v)))


	var order: Array[int] = []
	for i in n:
		if absf(turn[i]) >= BEND_MIN:
			order.append(i)
	order.sort_custom( func(x: int, y: int) -> bool: return absf(turn[x]) > absf(turn[y]))
	var apex: Array[int] = []
	for i in order:
		var free: = true
		for j in apex:
			if absf(s[i] - s[j]) < BEND_APART:
				free = false
				break
		if free:
			apex.append(i)
	for i in apex:
		var sa: = s[i]
		var u: = (pts[i] - _along(pts, s, sa - BEND_ARM)).normalized()
		var v: = (_along(pts, s, sa + BEND_ARM) - pts[i]).normalized()

		var b1: = _along(pts, s, sa - BEND_BACK)
		var l1: = (b1 - _along(pts, s, sa - BEND_BACK - 1.5)).normalized()
		var in1: = v - l1 * v.dot(l1)
		if in1.length() > 0.2 and l1.length() > 0.5:
			var pr1: = PackedVector2Array()
			for k: float in BEND_PROBES:
				if sa + k <= length:
					pr1.append(_along(pts, s, sa + k))
			if not pr1.is_empty():
				out.append([b1, l1, in1.normalized(), pr1, -1, null, _chunk_of(b1), 
					_chunk_of(pr1[pr1.size() - 1])])

		var b2: = _along(pts, s, sa + BEND_BACK)
		var l2: = (b2 - _along(pts, s, sa + BEND_BACK + 1.5)).normalized()
		var in2: = - u - l2 * ( - u).dot(l2)
		if in2.length() > 0.2 and l2.length() > 0.5:
			var pr2: = PackedVector2Array()
			for k: float in BEND_PROBES:
				if sa - k >= 0.0:
					pr2.append(_along(pts, s, sa - k))
			if not pr2.is_empty():
				out.append([b2, l2, in2.normalized(), pr2, -1, null, _chunk_of(b2), 
					_chunk_of(pr2[pr2.size() - 1])])
	return out




static func _along(pts: PackedVector2Array, s: PackedFloat32Array, d: float) -> Vector2:
	var n: = pts.size()
	if d <= 0.0:
		return pts[0]
	if d >= s[n - 1]:
		return pts[n - 1]
	var lo: = 0
	var hi: = n - 1
	while hi - lo > 1:
		var mid: = (lo + hi) >> 1
		if s[mid] <= d:
			lo = mid
		else:
			hi = mid
	var span: = maxf(s[hi] - s[lo], 0.0001)
	return pts[lo].lerp(pts[hi], (d - s[lo]) / span)








func _prove_bend(g: Array) -> Variant:
	var base: Vector2 = g[0]
	var along: Vector2 = g[1]
	var inner: Vector2 = g[2]
	var probes: PackedVector2Array = g[3]
	if sdf(base.x, base.y) > -0.3:
		return _bend_no(&"undug")
	var gap: = 0.0
	while gap < 1.6 and sdf(base.x + inner.x * (gap + 0.1), base.y + inner.y * (gap + 0.1)) < 0.0:
		gap += 0.1
	var p: = base + inner * maxf(gap - BEND_WALL, 0.0)
	if sdf(p.x, p.y) > -0.32:
		return _bend_no(&"narrow")
	var why: = &"open"
	for probe in probes:
		if sdf(probe.x, probe.y) > -0.2:
			why = &"undug"
			break
		if _all_channel(p, probe):
			continue
		why = &"blind"
		for deg: float in BEND_TURNS:
			var lean: = along.rotated(deg_to_rad(deg) * signf(along.cross( - inner))).normalized()
			var step: = CoverPoint.STEP_OUT
			while step > 0.45 and sdf(p.x + lean.x * step, p.y + lean.y * step) > -0.3:
				step -= 0.12
			if step <= 0.45:
				why = &"no_step"
				continue
			if _all_channel(p + lean * (step + CoverPoint.LEAN_HEAD), probe):
				return [p, Vector3( - inner.x, 0.0, - inner.y), Vector3(lean.x, 0.0, lean.y), 
					step, probe, Vector3(p.x, - DEPTH, p.y)]
		break
	return _bend_no(why)




var bend_fail: = {}
func _bend_no(why: StringName) -> Variant:
	bend_fail[why] = int(bend_fail.get(why, 0)) + 1
	return null




func _all_channel(a: Vector2, b: Vector2) -> bool:
	var k: = maxi(2, int(ceil(a.distance_to(b) / 0.25)))
	for i in range(1, k):
		var q: = a.lerp(b, float(i) / float(k))
		if sdf(q.x, q.y) > 0.08:
			return false
	return true








func stamp_defilade(map: TacticalMap) -> void :
	if map == null:
		return
	if _dead_cells_for != map.CN or _dead_cells_n != _dead.size():
		var seen: = {}
		_dead_cells = PackedInt32Array()
		for q in _dead:
			var c: Vector2i = map.world_to_coarse(q)
			var i: int = c.y * map.CN + c.x
			if not seen.has(i):
				seen[i] = true
				_dead_cells.append(i)
		_dead_cells_for = map.CN
		_dead_cells_n = _dead.size()
	map.stamp_defilade_cells(_dead_cells)



var _dead_cells: = PackedInt32Array()
var _dead_cells_for: = -1
var _dead_cells_n: = -1










var _dug_tex: ImageTexture = null

var _dug_mats: Array[ShaderMaterial] = []


func apply_to(mat: ShaderMaterial) -> void :
	if mat == null:
		return
	if not _dug_mats.has(mat):
		_dug_mats.append(mat)



	mat.set_shader_parameter("trench_look", 1.0 if look_on else 0.0)
	mat.set_shader_parameter("trench_crumbs", 1.0 if look_on else 0.0)




	if _dug_tex == null and _f.is_empty():
		mat.set_shader_parameter("farm_dug_on", 0.0)
		return
	if _dug_tex == null:
		_dug_tex = _bake_dug()
	mat.set_shader_parameter("farm_dug", _dug_tex)
	mat.set_shader_parameter("farm_dug_range", BAND)


	mat.set_shader_parameter("farm_half", half)
	mat.set_shader_parameter("farm_dug_on", 1.0)


func _bake_dug() -> ImageTexture:
	_dug_px = int(ceil(half * 2.0))
	_dug_bytes = PackedByteArray()
	_dug_bytes.resize(_dug_px * _dug_px)
	_dug_bytes.fill(255)


	for k: Vector2i in _f:
		_bake_dug_tile(k)
	return ImageTexture.create_from_image(
		Image.create_from_data(_dug_px, _dug_px, false, Image.FORMAT_R8, _dug_bytes))






func _bake_dug_tile(k: Vector2i) -> void :
	var px: = _dug_px
	var m: = half * 2.0 / float(px)
	var x0: = - half + float(k.x) * TILE
	var z0: = - half + float(k.y) * TILE
	var ix0: = clampi(int(floor((x0 + half) / m)), 0, px - 1)
	var ix1: = clampi(int(ceil((x0 + TILE + half) / m)), 0, px)
	var iz0: = clampi(int(floor((z0 + half) / m)), 0, px - 1)
	var iz1: = clampi(int(ceil((z0 + TILE + half) / m)), 0, px)
	for iz in range(iz0, iz1):
		var wz: = - half + (float(iz) + 0.5) * m
		var row: = iz * px
		for ix in range(ix0, ix1):
			_dug_bytes[row + ix] = int(clampf(sdf( - half + (float(ix) + 0.5) * m, wz)
				/ BAND, 0.0, 1.0) * 255.0)


var _dug_bytes: = PackedByteArray()
var _dug_px: = 0







const STEP_H: = TrenchNet.STEP_H





const STEP_TREAD: = 0.32
const STEP_RUN: = 0.42











static var floor_posts: = not UserArgs.args.has("--nofloorposts")


const FLOOR_POST: = 0.48
const STEP_LEN: = 1.9
const STEP_LEN_PIT: = 1.3


const POST_EVERY: = 2.7
const POST_OFF: = 0.16
const REVET_TOP: = 0.18

const BAG: = Vector3(0.44, 0.14, 0.26)





func _site_slots(s0: int, s1: int) -> PackedInt32Array:
	var sites: = PackedInt32Array()
	var since: = 99.0
	var to_end: = _arc_to_end(s0, s1)
	for i in range(s0, s1):
		if i == s0 or _st_loop[i] != _st_loop[i - 1]:




			since = 99.0 if _loop_closed[_st_loop[i]] == 1 else 0.0
		else:
			since += _st_pos[i].distance_to(_st_pos[i - 1])
		var ri: = _st_run[i]
		if ri < 0:
			continue
		var run: FrontWorks.Run = _run(ri)
		var m: = _st_nrm[i]
		var facing: = m.dot(run.front)
		var every: = SLOT_EVERY
		var pit: = run.kind == FrontWorks.Kind.PIT
		if run.kind == FrontWorks.Kind.FIRE:
			if facing < 0.4:
				continue
		elif pit:
			if facing < 0.25:
				continue
			every = SLOT_EVERY_PIT

		elif run.kind == FrontWorks.Kind.POST:
			if facing < -0.25:
				continue
			every = SLOT_EVERY_POST
		else:
			continue
		if since < every:
			continue


		if _st_prof[i * 10 + 8] - _st_prof[i * 10] < 0.6:
			continue
		var s: = _st_pos[i]



		var reach: = FLOOR_POST + 0.4 if floor_posts else STEP_TREAD + STEP_RUN + 0.1
		var stand: = FLOOR_POST if floor_posts else STEP_TREAD * 0.5 + 0.08
		if sdf(s.x - m.x * reach, s.y - m.y * reach) > -0.25\
		or sdf(s.x - m.x * stand, s.y - m.y * stand)\
		> (-0.4 if floor_posts else -0.22):
			continue
		if not pit and run.kind != FrontWorks.Kind.POST and i >= s0 + 2 and i + 2 < s1 and _st_loop[i - 2] == _st_loop[i]\
		and _st_loop[i + 2] == _st_loop[i]\
		and _st_nrm[i - 2].dot(_st_nrm[i + 2]) < 0.85:
			continue
		if _loop_closed[_st_loop[i]] == 0 and to_end[i - s0] < every * 0.5:
			continue
		since = 0.0
		sites.append(i)
	return sites





func _arc_to_end(s0: int, s1: int) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	out.resize(maxi(s1 - s0, 0))
	var i: = s1 - 1
	while i >= s0:
		if i < s1 - 1 and _st_loop[i + 1] == _st_loop[i]:
			out[i - s0] = out[i + 1 - s0] + _st_pos[i].distance_to(_st_pos[i + 1])
		i -= 1
	return out










func _fire_steps(sites: PackedInt32Array, ck: Vector2i) -> Array:
	var shapes: Array = []

	if floor_posts:
		return shapes
	var pitch: = atan2(STEP_H, STEP_RUN)
	var slope: = sqrt(STEP_H * STEP_H + STEP_RUN * STEP_RUN)
	var top: = - DEPTH + STEP_H
	var buf: = _layer_at(_bufs_detail, ck)
	for i in sites:
		var s: = _st_pos[i]
		var m: = _st_nrm[i]
		var run: FrontWorks.Run = _run(_st_run[i])
		var length: = STEP_LEN if run.kind == FrontWorks.Kind.FIRE else STEP_LEN_PIT
		var m3: = Vector3(m.x, 0.0, m.y)

		var bx: = Vector3(m.y, 0.0, - m.x)
		var basis: = Basis(bx, Vector3.UP, m3)
		var s3: = Vector3(s.x, 0.0, s.y)
		var h: = _hp(s, 211)
		var tread_c: = s3 + m3 * ((0.1 - STEP_TREAD) * 0.5)\
		+ Vector3.UP * (top - (STEP_H + 0.12) * 0.5)
		var tread_s: = Vector3(length, STEP_H + 0.12, STEP_TREAD + 0.1)
		buf.box(tread_c, tread_s, COL_FOOT * _sunlit, basis, TrenchNet.KIND_EARTH)
		shapes.append([tread_c, tread_s, basis])

		var rb: = basis.rotated(bx, - pitch)
		var top_mid: = s3 - m3 * (STEP_TREAD + STEP_RUN * 0.5)\
		+ Vector3.UP * ( - DEPTH + STEP_H * 0.5)
		var ramp_c: = top_mid - rb.y * 0.15 + m3 * 0.02
		var ramp_s: = Vector3(length - 0.06, 0.3, slope + 0.1)
		buf.box(ramp_c, ramp_s, COL_FOOT * _sunlit, rb, TrenchNet.KIND_EARTH)
		shapes.append([ramp_c, ramp_s, rb])
		buf.box(s3 - m3 * (STEP_TREAD + 0.03) + Vector3.UP * (top - 0.09), 
			Vector3(length - 0.12, 0.16, 0.06), 
			_wood(TrenchNet.COL_PLANK, h * 0.5) * _sunlit, 
			basis, TrenchNet.KIND_TIMBER)
	return shapes






func _posts(s0: int, s1: int, sites: PackedInt32Array, ck: Vector2i) -> void :
	var blocked: = {}
	for i in sites:
		for d in range(-3, 4):
			blocked[i + d] = true
	var arc: = 0.0
	var next: = 0.0
	var to_end: = _arc_to_end(s0, s1)
	var buf: = _layer_at(_bufs_detail, ck)
	for i in range(s0, s1):
		if i == s0 or _st_loop[i] != _st_loop[i - 1]:
			arc = 0.0


			next = _hp(_st_pos[i], 223) * POST_EVERY\
			if _loop_closed[_st_loop[i]] == 1 else POST_EVERY * 0.5
		else:
			arc += _st_pos[i].distance_to(_st_pos[i - 1])
		if arc < next:
			continue
		if _loop_closed[_st_loop[i]] == 0 and to_end[i - s0] < POST_EVERY * 0.5:
			continue


		var wat: = look_on and i < _st_board.size() and _st_board[i] == 1\
		and _revet_kind(_st_pos[i]) == KIND_WATTLE
		next = arc + POST_EVERY * (0.5 if wat else 1.0) * (0.85 + _hp(_st_pos[i], 227) * 0.3)
		var ri: = _st_run[i]
		if ri < 0 or blocked.has(i):
			continue
		var k: int = (_run(ri) as FrontWorks.Run).kind
		if k != FrontWorks.Kind.FIRE and k != FrontWorks.Kind.PIT:
			continue

		if i < _st_board.size() and _st_board[i] == 0:
			continue
		var s: = _st_pos[i]
		var m: = _st_nrm[i]
		var h: = _hp(s, 229)
		var m3: = Vector3(m.x, 0.0, m.y)
		var bx: = Vector3(m.y, 0.0, - m.x)
		var foot: = - DEPTH - 0.1
		var ptop: = REVET_TOP + 0.08 + h * 0.14

		var basis: = Basis(Vector3.UP, (h - 0.5) * 0.2) * Basis(bx, Vector3.UP, m3)
		if wat:
			ptop += 0.1
			buf.box(Vector3(s.x, (foot + ptop) * 0.5, s.y) - m3 * (POST_OFF * 0.55), 
				Vector3(0.075, ptop - foot, 0.075), 
				_wood(TrenchNet.COL_BEAM, h * 0.3) * _sunlit, basis, TrenchNet.KIND_TIMBER)
			continue
		buf.box(Vector3(s.x, (foot + ptop) * 0.5, s.y) - m3 * POST_OFF, 
			Vector3(0.14, ptop - foot, 0.15), 
			_wood(TrenchNet.COL_PLANK, h * 0.45) * _sunlit, 
			basis, TrenchNet.KIND_TIMBER)








const LITTER_EVERY: = 2.8
const LITTER_SHARE: = 0.42


func _litter(s0: int, s1: int, sites: PackedInt32Array, ck: Vector2i) -> void :
	var blocked: = {}
	for i in sites:
		for d in range(-4, 5):
			blocked[i + d] = true
	var buf: = _layer_at(_bufs_detail, ck)
	var arc: = 0.0
	var next: = 0.0
	for i in range(s0, s1):
		if i == s0 or _st_loop[i] != _st_loop[i - 1]:
			arc = 0.0
			next = _hp(_st_pos[i], 241) * LITTER_EVERY
		else:
			arc += _st_pos[i].distance_to(_st_pos[i - 1])
		if arc < next:
			continue
		next = arc + LITTER_EVERY * (0.7 + _hp(_st_pos[i], 243) * 0.6)
		if blocked.has(i) or _st_run[i] < 0 or _own_timber(_st_run[i]):
			continue
		var s: = _st_pos[i]
		var h: = _hp(s, 245)
		if h > LITTER_SHARE:
			continue
		var m: = _st_nrm[i]
		var m3: = Vector3(m.x, 0.0, m.y)
		var al: = Vector3(m.y, 0.0, - m.x)
		var h2: = _hp(s, 247)
		var h3: = _hp(s, 249)

		var yaw: = (h2 - 0.5) * 0.9
		var basis: = Basis(Vector3.UP, yaw) * Basis(al, Vector3.UP, m3)
		var foot: = Vector3(s.x, - DEPTH, s.y) - m3 * (0.22 + h3 * 0.22)
		var pick: = h / LITTER_SHARE
		if look_on:



			if pick >= 0.6:
				_litter_more((pick - 0.6) / 0.4, s, m3, al, basis, foot, h2, h3, buf)
				continue
			pick /= 0.6
		if pick < 0.34:


			var len: = 0.8 + h2 * 0.9
			var tilt: = Basis(al, (h3 - 0.5) * 0.12)
			buf.box(foot + Vector3.UP * 0.035, Vector3(len, 0.03, 0.16 + h3 * 0.07), 
				_wood(TrenchNet.COL_PLANK, 0.2 + h3 * 0.5).lerp(TrenchNet.COL_MUD, 0.25), 
				tilt * basis, TrenchNet.KIND_TIMBER)
		elif pick < 0.56:

			var len2: = 0.7 + h2 * 1.0
			var thick: = 0.07 + h3 * 0.06
			buf.box(foot + Vector3.UP * (thick * 0.5 + 0.01), Vector3(len2, thick, thick), 
				_wood(TrenchNet.COL_BEAM, 0.15 + h3 * 0.3), basis, TrenchNet.KIND_TIMBER)
		elif pick < 0.74:

			buf.box(foot + Vector3.UP * 0.085, Vector3(0.34, 0.17, 0.2), 
				Color(0.17, 0.18, 0.11).lerp(TrenchNet.COL_MUD, 0.2 + h3 * 0.3), 
				basis, TrenchNet.KIND_TIMBER)
		elif pick < 0.88:

			if TrenchBags.on:
				_bag(ck, TrenchBags.at(foot - Vector3(0.0, 0.02, 0.0), basis.x, 0.9 + 0.14 * h3, 
					0.12 * (h2 - 0.5)), _shape(h3))
			else:
				buf.box(foot + Vector3.UP * 0.065, Vector3(BAG.x, BAG.y, BAG.z), 
					TrenchNet.COL_SANDBAG * (0.8 + h3 * 0.3), basis, TrenchNet.KIND_BAG)
		else:

			for b in 2:
				var bb: = Basis(Vector3.UP, (float(b) - 0.5) * 0.7) * basis
				buf.box(foot + Vector3.UP * (0.02 + 0.03 * float(b)), 
					Vector3(0.9 + h2 * 0.3, 0.03, 0.15), 
					_wood(TrenchNet.COL_PLANK, 0.3 + h3 * 0.4).lerp(TrenchNet.COL_MUD, 0.3), 
					bb, TrenchNet.KIND_TIMBER)








func _litter_more(q: float, s: Vector2, m3: Vector3, al: Vector3, basis: Basis, 
		foot: Vector3, h2: float, h3: float, buf: Buf) -> void :
	var desert: = _style == MatchConfig.Style.DESERT
	var mud: = TrenchNet.COL_MUD
	if q < 0.22:


		var p0: = Vector3(s.x, - DEPTH + 0.01, s.y) - m3 * 0.32 + al * ((h2 - 0.5) * 0.4)
		var bz: = (m3 * 0.3 + Vector3.UP * 0.9).normalized()
		var by: = bz.cross(al).normalized()
		var sb: = Basis(al, by, bz)
		buf.box(p0 + bz * 0.14, Vector3(0.21, 0.02, 0.28), 
			Color(0.1, 0.1, 0.095).lerp(mud, 0.35 + h3 * 0.3), sb, TrenchNet.KIND_BARE)
		buf.box(p0 + bz * 0.62, Vector3(0.04, 0.04, 0.68), 
			_wood(TrenchNet.COL_PLANK, 0.45 + h3 * 0.3), sb, TrenchNet.KIND_TIMBER)
	elif q < 0.42:

		var side: = h3 < 0.33
		var can: = Color(0.29, 0.25, 0.17) if desert else Color(0.135, 0.145, 0.085)
		var size: = Vector3(0.35, 0.17, 0.47) if side else Vector3(0.35, 0.47, 0.17)
		buf.box(foot + Vector3.UP * (size.y * 0.5 + 0.005), size, 
			can.lerp(mud, 0.15 + h2 * 0.25), basis, TrenchNet.KIND_BARE)
	elif q < 0.6:

		buf.box(foot + Vector3.UP * 0.055, Vector3(0.08, 0.11, 0.08), 
			Color(0.2, 0.19, 0.16).lerp(mud, 0.3), basis, TrenchNet.KIND_BARE)
		buf.box(foot + basis.x * 0.16 + basis.z * 0.05 + Vector3.UP * 0.015, 
			Vector3(0.11, 0.03, 0.09), Color(0.13, 0.14, 0.09).lerp(mud, 0.35 + h3 * 0.3), 
			Basis(Vector3.UP, h2 * 2.0) * basis, TrenchNet.KIND_BARE)
	elif q < 0.8 or desert:

		var tarp: = Color(0.33, 0.29, 0.21) if desert else Color(0.12, 0.13, 0.095)
		buf.box(foot + Vector3.UP * 0.085, Vector3(0.85 + h2 * 0.3, 0.15, 0.17), 
			tarp.lerp(mud, 0.2 + h3 * 0.2), basis, TrenchNet.KIND_BAG)
	else:

		var c: = Vector3(s.x, 0.0, s.y) - m3 * 0.62
		if sdf(c.x, c.z) > -0.45:
			return
		var hw: = al * 0.24
		var hd: = m3 * 0.19
		var y: = Vector3.UP * ( - DEPTH + 0.004)
		buf.quad(c + y - hw - hd, c + y + hw - hd, c + y + hw + hd, c + y - hw + hd, 
			Color(0.022, 0.019, 0.016), Vector3.UP, TrenchNet.KIND_EARTH)
		buf.box(c + Vector3.UP * ( - DEPTH + 0.03), Vector3(0.7, 0.03, 0.17), 
			_wood(TrenchNet.COL_PLANK, 0.2 + h3 * 0.4).lerp(mud, 0.35), 
			Basis(Vector3.UP, (h2 - 0.5) * 0.5) * Basis(m3, Vector3.UP, - al), 
			TrenchNet.KIND_TIMBER)






func _pit_bags(s0: int, s1: int, ck: Vector2i) -> void :
	var arc: = 0.0
	var next: = 0.0
	var to_end: = _arc_to_end(s0, s1)
	var buf: = _layer_at(_bufs_detail, ck)
	for i in range(s0, s1):
		if i == s0 or _st_loop[i] != _st_loop[i - 1]:
			arc = 0.0
			next = 0.0 if _loop_closed[_st_loop[i]] == 1 else BAG.x * 0.46
		else:
			arc += _st_pos[i].distance_to(_st_pos[i - 1])
		var ri: = _st_run[i]
		if ri < 0 or arc < next:
			continue
		if _loop_closed[_st_loop[i]] == 0 and to_end[i - s0] < BAG.x * 0.46:
			continue
		var run: FrontWorks.Run = _run(ri)
		if run.kind != FrontWorks.Kind.PIT:
			continue
		var m: = _st_nrm[i]
		if m.dot(run.front) < -0.35:
			continue
		next = arc + BAG.x * 0.92
		var s: = _st_pos[i]


		if _vnoise(s.x / 1.5, s.y / 1.5, 31) < 0.6:
			continue
		var berm: = _st_prof[i * 10 + 1]
		var m3: = Vector3(m.x, 0.0, m.y)
		var bx: = Vector3(m.y, 0.0, - m.x)
		for course in 2:
			var h: = _hp(s, 233 + course)
			if course == 1 and h < 0.3:
				continue
			var basis: = Basis(Vector3.UP, (h - 0.5) * 0.3 + float(course) * 0.12)\
			* Basis(bx, Vector3.UP, m3)
			if TrenchBags.on:

				var size: = BAG.x * (0.9 + h * 0.15) / TrenchBags.LEN
				var bottom: = Vector3(s.x, berm - 0.03 + float(course) * TrenchBags.NEST * size, s.y)\
				+ m3 * (0.24 + h * 0.06) + bx * (float(course) * BAG.x * 0.5)
				_bag(ck, TrenchBags.at(bottom, basis.x, size, 0.06 * (h - 0.5)), _shape(h))
				continue
			var c: = Vector3(s.x, berm + BAG.y * (float(course) + 0.5) - 0.02, s.y)\
			+ m3 * (0.24 + h * 0.06) + bx * (float(course) * BAG.x * 0.5)
			var tone: = (0.86 + h * 0.26) * _sunlit
			buf.box(c, 
				Vector3(BAG.x * (0.9 + h * 0.15), BAG.y * (0.85 + h * 0.3), BAG.z), 
				Color(TrenchNet.COL_SANDBAG.r * tone, TrenchNet.COL_SANDBAG.g * tone, 
					TrenchNet.COL_SANDBAG.b * tone), basis, TrenchNet.KIND_BAG)






func _dugout_roofs(ck: Vector2i) -> void :
	for ri in works.runs.size() + _synth.size():
		if ri >= works.runs.size() and not is_painted(ri):
			continue
		var r: FrontWorks.Run = _run(ri)
		if r.kind != FrontWorks.Kind.DUGOUT or r.pts.size() < 4:
			continue
		var c: = _centroid(r.pts)

		if is_painted(ri) and sdf(c.x, c.y) > -0.5:
			continue
		if _chunk_of(c) != ck:
			continue
		var along: = r.pts[1] - r.pts[0]
		var across: = r.pts[3] - r.pts[0]
		var hl: = along.length() * 0.5
		var hx: = across.length() * 0.5
		along = along.normalized()
		across = across.normalized()

		if across.dot(r.front) < 0.0:
			across = - across
		var a3: = Vector3(along.x, 0.0, along.y)
		var x3: = Vector3(across.x, 0.0, across.y)
		var basis: = Basis(a3, Vector3.UP, a3.cross(Vector3.UP))
		var log_len: = hl * 2.0 + 0.5
		var from: = - hx - 0.15
		var to: = hx * 0.35
		var logs: = int((to - from) / 0.27)
		var buf: = _buf_at(ck)
		for k in logs:
			var h: = _h(ri * 31 + k, 239)
			var t: = from + (float(k) + 0.5) * (to - from) / float(logs)
			var p: = Vector3(c.x, 0.05 + h * 0.03, c.y) + x3 * t + a3 * ((h - 0.5) * 0.3)
			buf.box(p, Vector3(log_len - h * 0.4, 0.22, 0.25), 
				_wood(TrenchNet.COL_BEAM, h * 0.3) * _sunlit, 
				Basis(Vector3.UP, (h - 0.5) * 0.06) * basis, TrenchNet.KIND_TIMBER)
		var mid: = (from + to) * 0.5



		for e in 3:
			var he: = _h(ri * 53 + e, 251)
			var off: = (float(e) - 1.0) * (to - from) * 0.26
			buf.box(Vector3(c.x, 0.17 + he * 0.06, c.y) + x3 * (mid + off)
				+ a3 * ((he - 0.5) * 0.6), 
				Vector3((log_len - 0.9) * (0.62 + he * 0.3), 0.16 + he * 0.08, 
					(to - from) * (0.36 + he * 0.12)), 
				COL_FOOT * _sunlit * (0.85 + he * 0.3), 
				Basis(Vector3.UP, (he - 0.5) * 0.5) * basis, TrenchNet.KIND_EARTH)









const DETAIL_SPAN: = 80.0

var _bufs_floor: = {}
var _bufs_detail: = {}



var _bags_detail: = {}
var _gen_ck: = Vector2i.ZERO

var _bufs_lip: = {}
var _lip_meshes: Array[MeshInstance3D] = []
var _detail_nodes: Array[GeometryInstance3D] = []
var _detail_on: = true
var verts_floor: = 0
var verts_detail: = 0


func _floor(p: Vector2) -> Buf:
	return _layer(_bufs_floor, p)


func _detail(p: Vector2) -> Buf:
	return _layer(_bufs_detail, p)


func _layer(bufs: Dictionary, p: Vector2) -> Buf:
	var span: = TILE * float(CHUNK)
	var ck: = Vector2i(int(floor((p.x + half) / span)), int(floor((p.y + half) / span)))
	var b: Buf = bufs.get(ck)
	if b == null:
		b = Buf.new()
		bufs[ck] = b
	return b



func _layer_at(bufs: Dictionary, ck: Vector2i) -> Buf:
	var b: Buf = bufs.get(ck)
	if b == null:
		b = Buf.new()
		bufs[ck] = b
	return b







func set_view_span(span: float) -> void :
	_far_span(span)
	var want: = span < DETAIL_SPAN
	if want == _detail_on:
		return
	_detail_on = want
	for mi in _detail_nodes:
		mi.visible = want

















static var no_route: = false

static var polish_on: = not UserArgs.args.has("--notrenchpolish")

static var stable_on: = polish_on and not UserArgs.args.has("--notrenchstable")



static var no_gate: = false



const LANE_WALL: = 0.7

const GRAPH_STEP: = 1.5

const POST_NODES: = 12








const CHAIN_CLEAR: = 0.2
const SEE_CLEAR: = 0.2

const ROUTE_SNAP: = 1.2
const GGRID: = 4.0

const JOIN_REACH: = 4.5






const JOIN_PAINTED: = 2.5

const GATE_REACH: = 40.0


const OPEN_COST: = 1.4



var bar: Object = null





const BAR_LIP_SLACK: = 0.35
const BAR_NODE_SLACK: = -0.3


const GATE_TRIES: = 8

var _gp: = PackedVector2Array()
var _gadj: Array = []
var _gsys: = PackedInt32Array()
var _ggrid: = {}
var _grun: = PackedInt32Array()

var graph_ms: = 0.0















var _g_ok: = false
var _g_mx: = Mutex.new()
static var graph_safe: = not UserArgs.args.has("--oldtrenchgraph")

static var graph_late: = 0

static var graph_builds: = 0



func graph_ready() -> void :
	if not graph_safe:

		if _gp.is_empty():
			if TickCrew.phase or OS.get_thread_caller_id() != OS.get_main_thread_id():
				graph_late += 1
			_build_graph()
		return
	if _g_ok:
		return
	_g_mx.lock()
	if not _g_ok:
		if TickCrew.phase or OS.get_thread_caller_id() != OS.get_main_thread_id():
			graph_late += 1
		_build_graph()
	_g_mx.unlock()



static func warm(g: Game) -> void :
	if graph_safe and g != null and g.trench != null and g.trench.runs != null:
		g.trench.runs.graph_ready()







func _build_graph() -> void :
	var t0: = Time.get_ticks_usec()
	_g_ok = false
	graph_builds += 1
	_gp = PackedVector2Array()
	_gadj = []
	_grun = PackedInt32Array()
	_ggrid.clear()
	var key_of: = {}
	for ri in works.runs.size():
		var r: FrontWorks.Run = works.runs[ri]
		if r.closed:
			continue
		var prev: = -1
		for i in r.pts.size():
			var a: = r.pts[i]
			if i > 0:
				var b: = r.pts[i - 1]
				var steps: = int(ceil(a.distance_to(b) / GRAPH_STEP))
				for s in range(1, steps):
					var id: = _gnode(b.lerp(a, float(s) / float(steps)), key_of, ri)
					_glink(prev, id)
					prev = id
			var id2: = _gnode(a, key_of, ri)
			_glink(prev, id2)
			prev = id2
	for ri in works.runs.size():
		var r: FrontWorks.Run = works.runs[ri]
		if r.kind != FrontWorks.Kind.DUGOUT:
			continue
		var c: = _centroid(r.pts)

		var near_id: = _gnearest_in(c, 3.5, false)
		if near_id >= 0:
			_glink(near_id, _gnode(c, key_of, ri))






	var painted: Array[int] = []
	for ri in range(painted_from(), works.runs.size() + _synth.size()):
		var r: FrontWorks.Run = _run(ri)
		if r.pts.is_empty():
			continue


		if r.kind == FrontWorks.Kind.POST:
			var cp: = _centroid(r.pts)
			if sdf(cp.x, cp.y) < -1.0:
				var ring: Array[int] = []
				for k in POST_NODES:
					var d: = Vector2.from_angle(TAU * float(k) / float(POST_NODES))
					var t: = 1.4
					while t < 6.0 and sdf(cp.x + d.x * t, cp.y + d.y * t) < -1.15:
						t += 0.1
					ring.append(_gnode(cp + d * t, key_of, ri))
				for k in POST_NODES:
					_glink(ring[k], ring[(k + 1) % POST_NODES])
					painted.append(ring[k])
			continue
		if r.closed:
			var c: = _centroid(r.pts)
			if sdf(c.x, c.y) < - CHAIN_CLEAR:
				painted.append(_gnode(c, key_of, ri))
			continue
		var prev: = -1
		for i in r.pts.size():
			var a: = r.pts[i]
			var here: Array[Vector2] = []
			if i > 0:
				var b: = r.pts[i - 1]
				var steps: = int(ceil(a.distance_to(b) / GRAPH_STEP))
				for s in range(1, steps):
					here.append(b.lerp(a, float(s) / float(steps)))
			here.append(a)
			for p in here:
				if sdf(p.x, p.y) > - CHAIN_CLEAR:
					prev = -1
					continue
				var id: = _gnode(p, key_of, ri)
				if prev >= 0 and _clear(_gp[prev], p, CHAIN_CLEAR):
					_glink(prev, id)
				prev = id
				painted.append(id)
	for id in painted:
		_gjoin(id)






	var plan_n: = _gp.size()
	var cell_node: = {}
	for key in _extra:
		var e: Array = _extra[key]
		if e.size() >= 3:
			cell_node[key] = _gnode(_centroid(e[0]), key_of, -1)
	for key in _extra:
		if not key is Vector3i:
			continue
		var k: Vector3i = key
		var c0: = Vector2i(k.x, k.y)
		var c1: = c0 + (Vector2i(1, 0) if k.z == 1 else Vector2i(0, 1))
		if cell_node.has(c0) and cell_node.has(c1):
			_glink(cell_node[c0], cell_node[c1])
	for key in cell_node:
		var id: int = cell_node[key]
		var p: = _gp[id]
		var gc: = Vector2i(floori(p.x / GGRID), floori(p.y / GGRID))
		var cands: Array = []
		for dz in range(-1, 2):
			for dx in range(-1, 2):
				for j: int in _ggrid.get(Vector2i(gc.x + dx, gc.y + dz), []):
					if j < plan_n and _gp[j].distance_to(p) < JOIN_REACH:
						cands.append(j)
		cands.sort_custom( func(x: int, y: int) -> bool:
			return _gp[x].distance_squared_to(p) < _gp[y].distance_squared_to(p))
		for j: int in cands:
			if _clear(p, _gp[j], CHAIN_CLEAR):
				_glink(id, j)
				break
	_gsys = PackedInt32Array()
	_gsys.resize(_gp.size())
	_gsys.fill(-1)
	var sys: = 0
	for s in _gp.size():
		if _gsys[s] >= 0:
			continue
		_gsys[s] = sys
		var stack: Array[int] = [s]
		while not stack.is_empty():
			var u: int = stack.pop_back()
			for v: int in _gadj[u]:
				if _gsys[v] < 0:
					_gsys[v] = sys
					stack.append(v)
		sys += 1
	graph_ms = (Time.get_ticks_usec() - t0) / 1000.0

	_g_ok = true







func _gjoin(id: int) -> void :
	var p: = _gp[id]
	var own: = _grun[id]
	var by_run: = {}
	var gc: = Vector2i(floori(p.x / GGRID), floori(p.y / GGRID))
	for dz in range(-1, 2):
		for dx in range(-1, 2):
			for j: int in _ggrid.get(Vector2i(gc.x + dx, gc.y + dz), []):
				if j == id or _grun[j] == own:
					continue
				var d: = _gp[j].distance_to(p)
				if d > JOIN_PAINTED:
					continue
				if not by_run.has(_grun[j]):
					by_run[_grun[j]] = []
				(by_run[_grun[j]] as Array).append(j)
	for ri in by_run:
		var cands: Array = by_run[ri]
		cands.sort_custom( func(x: int, y: int) -> bool:
			return _gp[x].distance_squared_to(p) < _gp[y].distance_squared_to(p))
		for j: int in cands:
			if _clear(p, _gp[j], CHAIN_CLEAR):
				_glink(id, j)
				break


func _gnode(p: Vector2, key_of: Dictionary, ri: = -1) -> int:
	var k: = Vector2i(roundi(p.x * 20.0), roundi(p.y * 20.0))
	if key_of.has(k):
		return key_of[k]
	var id: = _gp.size()
	_gp.append(p)
	_gadj.append([])
	_grun.append(ri)
	key_of[k] = id
	var gk: = Vector2i(floori(p.x / GGRID), floori(p.y / GGRID))
	if not _ggrid.has(gk):
		_ggrid[gk] = []
	(_ggrid[gk] as Array).append(id)
	return id


func _glink(a: int, b: int) -> void :
	if a < 0 or b < 0 or a == b:
		return
	var la: Array = _gadj[a]
	if not la.has(b):
		la.append(b)
		(_gadj[b] as Array).append(a)


func _gnearest(p: Vector2, reach: float, visible: = false) -> int:




	graph_ready()
	return _gnearest_in(p, reach, visible)



func _gnearest_in(p: Vector2, reach: float, visible: bool) -> int:
	var best: = -1
	var gap: = reach * reach
	var c: = Vector2i(floori(p.x / GGRID), floori(p.y / GGRID))
	var r: = int(ceil(reach / GGRID))
	for dz in range( - r, r + 1):
		for dx in range( - r, r + 1):
			for id: int in _ggrid.get(Vector2i(c.x + dx, c.y + dz), []):
				var d: = _gp[id].distance_squared_to(p)
				if d < gap and ( not visible or _clear(p, _gp[id], SEE_CLEAR)):
					gap = d
					best = id
	return best










func route(from: Vector3, to: Vector3, team: = -1) -> PackedVector3Array:
	var none: = PackedVector3Array()
	if no_route or works == null:
		return none
	var a: = Vector2(from.x, from.z)
	var b: = Vector2(to.x, to.z)



	if stable_on and ( not contains(from) or not contains(to)):
		return none
	if stable_on and to.y >= -0.5:
		to.y = - DEPTH
	if sdf(a.x, a.y) > ROUTE_SNAP or sdf(b.x, b.y) > ROUTE_SNAP:
		return none
	graph_ready()
	var s: = _gnearest(a, 3.0, polish_on and sdf(a.x, a.y) < -0.28)
	var t: = _gnearest(b, 3.0, polish_on and sdf(b.x, b.y) < -0.28)
	if s < 0 or t < 0 or _gsys[s] != _gsys[t]:
		return none

	var bl: = OutpostBlock.against(_game_node(), team)
	if a.distance_to(b) < 3.0 and _clear(a, b) and (bl.is_empty() or not OutpostBlock.cuts(bl, a, b)):
		return PackedVector3Array([to])
	var ids: = _astar(s, t, bl)
	if ids.is_empty():
		return none

	if ids.size() >= 2 and (_gp[ids[1]] - _gp[ids[0]]).dot(a - _gp[ids[0]]) > 0.0\
	and ( not polish_on or _clear(a, _gp[ids[1]], SEE_CLEAR)):
		ids.remove_at(0)
	var n: = ids.size()
	if n >= 2 and (_gp[ids[n - 2]] - _gp[ids[n - 1]]).dot(b - _gp[ids[n - 1]]) > 0.0\
	and ( not polish_on or _clear(b, _gp[ids[n - 2]], 0.28)):
		ids.remove_at(n - 1)
	var pts: = PackedVector2Array([a])
	for id in ids:
		pts.append(_gp[id])
	pts.append(b)
	if lane_fix_on:
		pts = _despike(pts)
	pts = _straighten(pts)
	if keep_centre:
		last_centre = pts.duplicate()
	pts = _lane(pts)
	if lane_fix_on:
		pts = _ease(pts)
	var out: = PackedVector3Array()
	for i in range(1, pts.size()):
		out.append(Vector3(pts[i].x, - DEPTH if polish_on else 0.0, pts[i].y))
	out[out.size() - 1] = to
	return out




func system_at(p: Vector2) -> int:
	if no_route or works == null or sdf(p.x, p.y) > ROUTE_SNAP:
		return -1
	graph_ready()
	var n: = _gnearest(p, 3.0)
	return _gsys[n] if n >= 0 else -1






func nodes_near(p: Vector2, r: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var sys: = system_at(p)
	if sys < 0:
		return out
	var gc: = Vector2i(floori(p.x / GGRID), floori(p.y / GGRID))
	var k: = int(ceil(r / GGRID))
	for dz in range( - k, k + 1):
		for dx in range( - k, k + 1):
			for j: int in _ggrid.get(Vector2i(gc.x + dx, gc.y + dz), []):
				if _gsys[j] == sys and _gp[j].distance_to(p) <= r:
					out.append(_gp[j])
	return out








func under_roof(feet: Vector3, burst: Vector3) -> bool:
	if feet.y > TrenchNet.SHELTER_FLOOR:
		return false
	var p: = Vector2(feet.x, feet.z)
	if sdf(p.x, p.y) >= 0.0:
		return false
	var ri: = run_at(p)
	if ri < 0:
		return false
	var r: = _run(ri)
	if r.kind != FrontWorks.Kind.DUGOUT or r.pts.size() < 4:
		return false
	var c: = _centroid(r.pts)
	var across: = r.pts[3] - r.pts[0]
	var hx: = across.length() * 0.5
	across = across.normalized()
	if across.dot(r.front) < 0.0:
		across = - across
	if (p - c).dot(across) > hx * 0.35:
		return false
	var b: = Vector2(burst.x, burst.z)
	return not (burst.y < 0.2 and sdf(b.x, b.y) < 0.0 and run_at(b) == ri)













func gate(sys: int, inside: Vector2, outside: Vector2) -> Array:
	graph_ready()



	var shut: = {}
	for _try in GATE_TRIES:
		var g: = _gate_once(sys, inside, outside, shut)
		if g.size() != 3:
			return g
		shut[int(g[2])] = true
	return []





func _gate_once(sys: int, inside: Vector2, outside: Vector2, shut: Dictionary) -> Array:
	var best: = -1
	var best_c: = INF
	var seen: = {}
	var r: = int(ceil(GATE_REACH / GGRID))
	for c: Vector2 in [outside, inside]:
		var gc: = Vector2i(floori(c.x / GGRID), floori(c.y / GGRID))
		for dz in range( - r, r + 1):
			for dx in range( - r, r + 1):
				for j: int in _ggrid.get(Vector2i(gc.x + dx, gc.y + dz), []):
					if seen.has(j) or _gsys[j] != sys or (_gadj[j] as Array).size() > 2:
						continue
					seen[j] = true
					if shut.has(j):
						continue
					var q: = _gp[j]
					if barred_at(q, BAR_NODE_SLACK):
						continue
					var cost: = q.distance_to(outside) * OPEN_COST + q.distance_to(inside) * 1.15
					if cost < best_c:
						best_c = cost
						best = j
	if best < 0:
		return []
	var q: = _gp[best]
	var u: = outside - q
	if u.length_squared() < 1e-06:
		return []
	u = u.normalized()


	var adj: Array = _gadj[best]
	var dir: = u
	if not adj.is_empty():
		var t: = Vector2.ZERO
		for v: int in adj:
			t += (_gp[v] - q).normalized() * (1.0 if (_gp[v] - q).dot(t) >= 0.0 else -1.0)
		if t.length_squared() > 1e-06:
			var nrm: = Vector2( - t.y, t.x).normalized()
			dir = nrm if nrm.dot(u) >= 0.0 else - nrm
	var lip: = q
	var x: = 0.0
	var netted: = false
	while x < 4.0:
		x += 0.2
		lip = q + dir * x


		if not netted and barred_at(lip, BAR_NODE_SLACK):
			netted = true
		if sdf(lip.x, lip.y) > 0.6:
			if netted:
				return [Vector3(q.x, - DEPTH, q.y), Vector3(lip.x, 0.0, lip.y), best]
			return [Vector3(q.x, - DEPTH, q.y), Vector3(lip.x, 0.0, lip.y)]
	if netted:
		return [Vector3(q.x, - DEPTH, q.y), Vector3(lip.x, 0.0, lip.y), best]
	return []




func _astar(s: int, t: int, bl: = PackedVector2Array()) -> PackedInt32Array:
	var goal: = _gp[t]
	var g: = {s: 0.0}
	var came: = {}
	var closed: = {}
	var hk: = PackedFloat32Array([_gp[s].distance_to(goal)])
	var hv: = PackedInt32Array([s])
	while not hv.is_empty():
		var u: = hv[0]
		var last: = hv.size() - 1
		hk[0] = hk[last]
		hv[0] = hv[last]
		hk.resize(last)
		hv.resize(last)
		var i: = 0
		while true:
			var l: = i * 2 + 1
			if l >= last:
				break
			var m: = l
			if l + 1 < last and hk[l + 1] < hk[l]:
				m = l + 1
			if hk[i] <= hk[m]:
				break
			var tk: = hk[i]
			hk[i] = hk[m]
			hk[m] = tk
			var tv: = hv[i]
			hv[i] = hv[m]
			hv[m] = tv
			i = m
		if closed.has(u):
			continue
		if u == t:
			break
		closed[u] = true
		var gu: float = g[u]
		for v: int in _gadj[u]:
			if closed.has(v):
				continue
			if not bl.is_empty() and OutpostBlock.cuts(bl, _gp[u], _gp[v]):
				continue
			var ng: = gu + _gp[u].distance_to(_gp[v])
			if ng < float(g.get(v, INF)):
				g[v] = ng
				came[v] = u
				hk.append(ng + _gp[v].distance_to(goal))
				hv.append(v)
				var j: = hv.size() - 1
				while j > 0:
					var p: = (j - 1) >> 1
					if hk[p] <= hk[j]:
						break
					var tk2: = hk[p]
					hk[p] = hk[j]
					hk[j] = tk2
					var tv2: = hv[p]
					hv[p] = hv[j]
					hv[j] = tv2
					j = p
	if s != t and not came.has(t):
		return PackedInt32Array()
	var out: = PackedInt32Array([t])
	var c: = t
	while c != s:
		c = came[c]
		out.append(c)
	out.reverse()
	return out




static func _straighten(pts: PackedVector2Array) -> PackedVector2Array:
	if pts.size() < 3:
		return pts
	var out: = PackedVector2Array([pts[0]])
	for i in range(1, pts.size() - 1):
		var d1: = pts[i] - out[out.size() - 1]
		var d2: = pts[i + 1] - pts[i]
		if d1.length_squared() < 0.01:
			continue
		if d2.length_squared() > 0.0001 and d1.normalized().dot(d2.normalized()) > 0.995:
			continue
		out.append(pts[i])
	out.append(pts[pts.size() - 1])
	return out










func _lane(pts: PackedVector2Array) -> PackedVector2Array:
	var n: = pts.size()
	if n < 3:
		return pts
	var dirs: = PackedVector2Array()
	var lefts: = PackedVector2Array()
	var lanes: = PackedFloat32Array()
	for k in n - 1:
		var d: = pts[k + 1] - pts[k]
		var l: = d.length()
		d = d / l if l > 0.0001 else Vector2(1.0, 0.0)
		dirs.append(d)

		lefts.append(Vector2(d.y, - d.x))






		var mid: = (pts[k] + pts[k + 1]) * 0.5
		lanes.append(clampf(_wall_dist(mid, Vector2(d.y, - d.x)) - LANE_WALL, 0.0, 0.6))
	var out: = pts.duplicate()
	for i in range(1, n - 1):
		var d1: = dirs[i - 1]
		var d2: = dirs[i]
		var p1: = pts[i] + lefts[i - 1] * lanes[i - 1]
		var p2: = pts[i] + lefts[i] * lanes[i]
		var q: = (p1 + p2) * 0.5
		var cr: = d1.x * d2.y - d1.y * d2.x
		if absf(cr) > 0.05:
			var w: = p2 - p1
			var m: = p1 + d1 * ((w.x * d2.y - w.y * d2.x) / cr)

			if m.distance_to(pts[i]) < 2.0 * maxf(lanes[i - 1], lanes[i]) + 0.3:
				q = m
		for _k in 4:
			if sdf(q.x, q.y) < -0.45:
				out[i] = q
				break
			q = q.lerp(pts[i], 0.5)
	if polish_on:


		for attempt in 5:
			var clean: = true
			for i in n - 1:
				if _clear(out[i], out[i + 1], 0.38):
					continue
				clean = false
				if i > 0:
					out[i] = out[i].lerp(pts[i], 0.5) if attempt < 4 else pts[i]
				if i + 1 < n - 1:
					out[i + 1] = out[i + 1].lerp(pts[i + 1], 0.5) if attempt < 4 else pts[i + 1]
			if clean:
				break
	if lane_fix_on:
		out = _unfold(out, pts, dirs)
	return out






















static var lane_fix_on: = not UserArgs.args.has("--oldtrenchlane")
const LANE_ADVANCE: = 0.12
const LANE_SKEW: = deg_to_rad(60.0)
const FOLD_TURN: = deg_to_rad(100.0)
const FOLD_EXTRA: = deg_to_rad(10.0)


static var lane_centred: = 0
static var lane_whole: = 0

static var keep_centre: = false
static var last_centre: = PackedVector2Array()











const EASE_REACH: = 2.6
const EASE_SKIP: = 4
const EASE_MARGIN: = 0.42
const EASE_TURN: = deg_to_rad(100.0)
static var lane_eased: = 0


func _ease(p: PackedVector2Array) -> PackedVector2Array:
	var n: = p.size()
	if n < 3:
		return p
	var out: = PackedVector2Array([p[0]])
	var a: = 0
	var prev: = Vector2.INF
	while a < n - 1:
		var nxt: = a + 1
		var k: = a + 2
		while k < n and k <= a + EASE_SKIP + 1 and p[a].distance_to(p[k]) <= EASE_REACH:
			if _clear(p[a], p[k], EASE_MARGIN)\
			and (prev == Vector2.INF or _turn_at(prev, p[a], p[k])\
			<= maxf(EASE_TURN, _turn_at(prev, p[a], p[a + 1])))\
			and (k + 1 >= n or _turn_at(p[a], p[k], p[k + 1])\
			<= maxf(EASE_TURN, _turn_at(p[k - 1], p[k], p[k + 1]))):
				nxt = k
			k += 1
		lane_eased += nxt - a - 1
		out.append(p[nxt])
		prev = p[a]
		a = nxt
	return out




static func _turn_at(a: Vector2, b: Vector2, c: Vector2) -> float:
	var d1: = b - a
	var d2: = c - b
	if d1.length_squared() < 1e-06 or d2.length_squared() < 1e-06:
		return 0.0
	return absf(d1.angle_to(d2))







const SPIKE_TURN: = deg_to_rad(135.0)
static var lane_despiked: = 0


func _despike(pts: PackedVector2Array) -> PackedVector2Array:
	var out: = PackedVector2Array([pts[0]])
	for i in range(1, pts.size() - 1):
		var prev: = out[out.size() - 1]
		var din: = pts[i] - prev
		var dout: = pts[i + 1] - pts[i]
		if din.length_squared() > 0.0004 and dout.length_squared() > 0.0004\
		and absf(din.angle_to(dout)) > SPIKE_TURN and _clear(prev, pts[i + 1], CHAIN_CLEAR):
			lane_despiked += 1
			continue
		out.append(pts[i])
	out.append(pts[pts.size() - 1])
	return out


func _unfold(lane: PackedVector2Array, pts: PackedVector2Array, dirs: PackedVector2Array) -> PackedVector2Array:
	var out: = lane.duplicate()
	var n: = out.size()
	var skew: = cos(LANE_SKEW)
	for _pass in 8:
		var fixed: = false
		for k in n - 1:
			var d: = out[k + 1] - out[k]
			if d.dot(dirs[k]) >= maxf(minf(LANE_ADVANCE, 0.5 * pts[k].distance_to(pts[k + 1])), 
					d.length() * skew):
				continue
			if k > 0 and out[k] != pts[k]:
				out[k] = pts[k]
				lane_centred += 1
				fixed = true
			if k + 1 < n - 1 and out[k + 1] != pts[k + 1]:
				out[k + 1] = pts[k + 1]
				lane_centred += 1
				fixed = true
		for i in range(1, n - 1):
			var din: = out[i] - out[i - 1]
			var dout: = out[i + 1] - out[i]
			if din.length_squared() < 0.0004 or dout.length_squared() < 0.0004:
				continue
			var turn: = absf(din.angle_to(dout))
			if turn <= FOLD_TURN or turn <= absf(dirs[i - 1].angle_to(dirs[i])) + FOLD_EXTRA:
				continue

			for j: int in [i, i + 1, i - 1]:
				if j > 0 and j < n - 1 and out[j] != pts[j]:
					out[j] = pts[j]
					lane_centred += 1
					fixed = true
					break
		if not fixed:
			return out
	lane_whole += 1
	return pts.duplicate()








func line_dips(a: Vector2, b: Vector2) -> bool:
	var d: = b - a
	var len: = d.length()
	if len < 0.01:
		return sdf(a.x, a.y) < 0.0
	var u: = d / len
	var t: = 0.0
	while true:
		var q: = a + u * minf(t, len)
		var s: = sdf(q.x, q.y)
		if s < 0.0:
			return true
		if t >= len:
			return false
		t += maxf(s, 0.1)
	return false



func _clear(a: Vector2, b: Vector2, margin: = 0.45) -> bool:
	var n: = int(ceil(a.distance_to(b) / 0.4))
	for i in range(1, n):
		var q: = a.lerp(b, float(i) / float(n))
		if sdf(q.x, q.y) > - margin:
			return false
	return true





func _wall_dist(p: Vector2, dirv: Vector2) -> float:
	var t: = 0.0
	for _i in 12:
		var q: = p + dirv * t
		var d: = sdf(q.x, q.y)
		if d >= -0.02:
			return t
		t += maxf( - d, 0.05)
		if t > 3.0:
			return 3.0
	return t






















const GUN_LIP_MIN_W: = 1.45
const GUN_LIP_ROOM: = 1.5
const GUN_LIP_STRAIGHT: = 0.8
const GUN_LIP_REACH: = 1.8


func lip_site(p: Vector2, prefer: Vector2, reach: = GUN_LIP_REACH) -> Dictionary:
	var d: = sdf(p.x, p.y)
	if d >= reach or d >= BAND - 0.2:
		return {}
	var q: = p
	if d >= 0.0:

		for _i in 4:
			var g: = normal_at(q.x, q.y)
			if g == Vector2.ZERO:
				return {}
			q -= g * sdf(q.x, q.y)
	else:

		var dir: = prefer.normalized() if prefer.length_squared() > 1e-06 else Vector2(0.0, 1.0)
		var t: = 0.0
		while t < 3.0 and sdf(p.x + dir.x * t, p.y + dir.y * t) < 0.0:
			t += 0.05
		if t >= 3.0:
			return {}
		q = p + dir * t
		for _j in 2:
			var g2: = normal_at(q.x, q.y)
			if g2 == Vector2.ZERO:
				break
			q -= g2 * sdf(q.x, q.y)
	var m: = normal_at(q.x + 0.0, q.y + 0.0)
	var i: = _station_near(q + m * 0.1)
	if i >= 0 and _st_nrm[i].dot(m) > 0.5:
		m = _st_nrm[i]
	if m.length_squared() < 0.5:
		return {}
	m = m.normalized()

	var width: = 0.0
	while width < 4.0 and sdf(q.x - m.x * (width + 0.05), q.y - m.y * (width + 0.05)) < 0.0:
		width += 0.05

	var room: = GUN_LIP_ROOM
	var x: = 0.2
	while x <= GUN_LIP_ROOM:
		var r: = q + m * x
		if sdf(r.x, r.y) < x - 0.25:
			room = x - 0.2
			break
		x += 0.1


	var tan: = Vector2( - m.y, m.x)
	var straight: = 1.0
	for side: float in [-1.0, 1.0]:
		var a: = q + tan * (0.8 * side) + m * 0.15
		var na: = normal_at(a.x, a.y)
		if na != Vector2.ZERO:
			straight = minf(straight, na.dot(m))
	var ri: = _st_run[i] if i >= 0 else run_at(q - m * 0.3)
	var kind: = -1
	if ri >= 0 and works != null and ri < works.runs.size() + _synth.size():
		kind = _run(ri).kind
	var fl: = q - m * FLOOR_POST
	var why: = ""
	if width < GUN_LIP_MIN_W and kind != FrontWorks.Kind.PIT and kind != FrontWorks.Kind.DUGOUT:
		why = "TOO NARROW TO STAND AT"
	elif room < 1.2:
		why = "NO EARTH IN FRONT"
	elif straight < GUN_LIP_STRAIGHT:
		why = "ON A CORNER"
	elif sdf(fl.x, fl.y) > -0.3:
		why = "NO FLOOR TO STAND ON"
	return {"lip": Vector3(q.x, 0.0, q.y), "out": Vector3(m.x, 0.0, m.y), 
		"floor": Vector3(fl.x, - DEPTH, fl.y), "width": width, "room": room, 
		"kind": kind, "why": why}







func bag_material() -> ShaderMaterial:
	return _mat


func bag_tone() -> float:
	return _sunlit














var roofs: Array = []



var planks: Node3D = null





func barred_at(p: Vector2, slack: float) -> bool:
	if bar != null and bar.barred(p, slack):
		return true
	if planks != null and is_instance_valid(planks) and planks.bars(p, slack):
		return true
	for b in roofs:
		if is_instance_valid(b) and b.bars(p, slack):
			return true
	return false






func tangent_at(p: Vector2) -> Vector2:
	if sdf(p.x, p.y) >= 0.0:
		return Vector2.ZERO
	var ri: = run_at(p)
	if ri >= 0:
		var r: = _run(ri)
		if not r.closed and r.pts.size() >= 2:
			var best_d: = INF
			var best: = Vector2.ZERO
			for i in r.pts.size() - 1:
				var a: = r.pts[i]
				var b: = r.pts[i + 1]
				if a.distance_squared_to(b) < 1e-06:
					continue
				var q: = Geometry2D.get_closest_point_to_segment(p, a, b)
				var d: = q.distance_squared_to(p)
				if d < best_d:
					best_d = d
					best = (b - a).normalized()


			if best != Vector2.ZERO and best_d < 1.6 * 1.6:
				return best

	var best_a: = 0.0
	var best_v: = INF
	for k in 24:
		var a: = PI * float(k) / 24.0
		var d: = Vector2(cos(a), sin(a)) * 0.6
		var v: = sdf(p.x + d.x, p.y + d.y) + sdf(p.x - d.x, p.y - d.y)
		if v < best_v:
			best_v = v
			best_a = a
	return Vector2(cos(best_a), sin(best_a))




func junction_near(p: Vector2, r: float) -> bool:
	graph_ready()
	var gc: = Vector2i(floori(p.x / GGRID), floori(p.y / GGRID))
	var k: = int(ceil(r / GGRID))
	for dz in range( - k, k + 1):
		for dx in range( - k, k + 1):
			for j: int in _ggrid.get(Vector2i(gc.x + dx, gc.y + dz), []):
				if (_gadj[j] as Array).size() > 2 and _gp[j].distance_to(p) <= r:
					return true
	return false



func mark_roof(b: Object) -> void :
	if b != null and not roofs.has(b):
		roofs.append(b)


func roof_off(b: Object) -> void :
	roofs.erase(b)
