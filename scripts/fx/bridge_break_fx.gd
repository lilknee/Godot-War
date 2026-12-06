class_name BridgeBreakFX
extends Node3D



























































const DEBRIS_SHADER: = preload("res://shaders/bridge_debris.gdshader")
const SPRAY_SHADER: = preload("res://shaders/bridge_spray.gdshader")

const G: = 9.8

const DRAG: = 3.4
const SINK: = 1.35


const LINGER: = 38.0
const FADE: = 3.5


const PN: = 4096
const PSTRIDE: = 20


const BUDGET: = 520

enum Kind{DROP, MIST, DUST, FOAM, SHEET}
enum Shape{ROCK, BLOCK, SHARD, BAR}
enum Mat{STONE, CONCRETE, DECK, IRON}




const TONES: = {
	Mat.STONE: [Color(0.47, 0.445, 0.4), Color(0.59, 0.55, 0.49), 0.93, 0.0], 
	Mat.CONCRETE: [Color(0.45, 0.43, 0.39), Color(0.6, 0.585, 0.55), 0.94, 0.0], 
	Mat.DECK: [Color(0.42, 0.37, 0.31), Color(0.53, 0.47, 0.38), 0.97, 0.0], 
	Mat.IRON: [Color(0.21, 0.21, 0.2), Color(0.36, 0.27, 0.2), 0.62, 0.45], 
}

const DUST: = {
	Mat.STONE: Color(0.64, 0.59, 0.51), 
	Mat.CONCRETE: Color(0.7, 0.68, 0.63), 
	Mat.DECK: Color(0.56, 0.48, 0.38), 
}


const WHITE: = {
	MatchConfig.Style.GRASS: Color(0.88, 0.89, 0.84), 
	MatchConfig.Style.DESERT: Color(0.92, 0.9, 0.84), 
	MatchConfig.Style.SNOW: Color(0.86, 0.9, 0.94), 
}

const PLUME_SPAN: = {Bridge.Kind.ARCH: 8, Bridge.Kind.BEAM: 1}
const PLUME_SPAN_FROM_END: = 6
const PLUME_PARAPET: = 5



const PLUME_LIFT: = 0.5


static var _log: = UserArgs.args.has("--log")


static var keep_data: = false
var kept: Array[PackedFloat32Array] = []



var _meshes: = {}




var clock: = 0.0

var pieces: = 0
var splashes: = 0
var quads: = 0
var plumes: = 0
var movers_made: = 0

var _game = null
var _net: WaterNet = null
var _style: int = MatchConfig.Style.GRASS
var _white: = Color(0.88, 0.89, 0.84)
var _mats: = {}
var _spray_mat: ShaderMaterial = null
var _pmm: MultiMesh = null
var _pmi: MultiMeshInstance3D = null
var _pbuf: = PackedFloat32Array()
var _pcur: = 0
var _pdirty: = false
var _plive: = 0.0
var _written: = 0
var _clouds: Array = []
var _build: = {}
var _pending: Array = []
var _due: Array = []
var _due_dirty: = false
var _movers: Array[Mover] = []
var _rng: = RandomNumberGenerator.new()



class Builder:
	var buf: = PackedFloat32Array()
	var n: = 0
	var lo: = Vector3(INF, INF, INF)
	var hi: = Vector3( - INF, - INF, - INF)
	var last: = 0.0
	var shadows: = false

	func add(vals: Array, p: Vector3, reach: float, t_end: float) -> void :
		buf.append_array(PackedFloat32Array(vals))
		n += 1
		lo = lo.min(p - Vector3(reach, reach, reach))
		hi = hi.max(p + Vector3(reach, reach, reach))
		last = maxf(last, t_end)



class Mover:
	var b: Bridge
	var span: = 0
	var node: Node3D
	var piece: Dictionary
	var ang: = 0.0
	var vel: = 0.0
	var hold: = 0.0
	var wet: = false
	var rest: = 0.0
	var done: = false



static func of(b: Node) -> BridgeBreakFX:
	var host: = b.get_parent()
	if host == null:
		return null
	var fx: = host.get_node_or_null(^"BridgeBreakFX") as BridgeBreakFX
	if fx == null:
		fx = BridgeBreakFX.new()
		fx.name = "BridgeBreakFX"
		host.add_child(fx)
	return fx


func _ready() -> void :
	top_level = true
	global_transform = Transform3D.IDENTITY
	_rng.randomize()
	set_process(false)








func hit(b: Bridge, chunks: Array[Vector3i], rails: Array[Vector3i], piers: Array[int], 
		downs: Array[int], at: Vector3, before: = PackedByteArray()) -> void :
	_ensure(b)
	var p0: = pieces
	var s0: = splashes
	for k in piers:
		_pier(b, k, at)
	for i in downs:
		if b.kind == Bridge.Kind.BEAM:
			_span_beam(b, i, at)
		else:
			_span_arch(b, i, at, before)
	for g in chunks:
		_chunk(b, g.x, g.y, g.z, at, 0.0)
	if not chunks.is_empty():
		_hole_dust(b, chunks, at)
	for g in rails:
		_rail(b, g.x, g.y, g.z, at)
	_commit()
	if _log:
		print("[bridgefx] %s: %d chunks, %d runs, %d piers, %d spans -> %d pieces, %d splashes due"
			%[b.name, chunks.size(), rails.size(), piers.size(), downs.size(), 
				pieces - p0, splashes - s0])
	set_process(true)








func _chunk(b: Bridge, i: int, r: int, c: int, blast: Vector3, hold0: float, 
		thin: = 1.0, ring: = true) -> void :
	var row_len: = b.span_len / float(Bridge.ROWS)
	var s0: = - b.half_len + float(i) * b.span_len
	var mid: = s0 + b.span_len * 0.5
	var x0: = s0 + float(r) * row_len
	var x1: = x0 + row_len
	var zr: = b.column_z(c)
	var soffit: = b._soffit()
	var arch: = b.kind == Bridge.Kind.ARCH
	var body: = Mat.STONE if arch else Mat.CONCRETE
	var road: = Mat.DECK if arch else Mat.CONCRETE
	var f: = b.frame()

	for j in _n(5, thin):
		var p: = _w(b, _rng.randf_range(x0, x1), b.deck_y - 0.035, _rng.randf_range(zr.x, zr.y))
		var s: = Vector3(_rng.randf_range(0.32, 0.78), _rng.randf_range(0.05, 0.09), 
			_rng.randf_range(0.28, 0.66))
		_piece(b, Shape.SHARD, road, p, s, f * Basis(Vector3.UP, _rng.randf() * TAU), 
			_kick(p, blast, 1.4), _spin(6.0), hold0 + _rng.randf_range(0.0, 0.04))

	for j in _n(6 if arch else 8, thin):
		var p: = _w(b, _rng.randf_range(x0 + 0.1, x1 - 0.1), 
			_rng.randf_range(soffit + 0.06, b.deck_y - 0.1), _rng.randf_range(zr.x + 0.1, zr.y - 0.1))
		var s: = Vector3(_rng.randf_range(0.3, 0.55), _rng.randf_range(0.18, 0.3), 
			_rng.randf_range(0.25, 0.5)) if arch else Vector3(_rng.randf_range(0.35, 0.9), 
			_rng.randf_range(0.14, 0.34), _rng.randf_range(0.3, 0.72))
		_piece(b, Shape.BLOCK if arch else Shape.SHARD, body, p, s, f * _tumble(0.5), 
			_kick(p, blast, 0.5), _spin(3.5), hold0 + _rng.randf_range(0.01, 0.06))

	for j in _n(8 if arch else 4, thin):
		var x: = _rng.randf_range(x0, x1)
		var bottom: = _extrados(b, mid, x)
		if soffit - bottom < 0.12:
			continue
		var p: = _w(b, x, _rng.randf_range(bottom + 0.1, soffit - 0.05), _rng.randf_range(zr.x, zr.y))
		var d: = _rng.randf_range(0.18, 0.46)
		_piece(b, Shape.ROCK, body, p, Vector3(d, d * _rng.randf_range(0.6, 0.9), 
			d * _rng.randf_range(0.7, 1.1)), _tumble(PI), _kick(p, blast, 0.0), _spin(6.5), 
			hold0 + _rng.randf_range(0.03, 0.1))

	for j in _n(12, thin):
		var x: = _rng.randf_range(x0, x1)
		var p: = _w(b, x, _rng.randf_range(maxf(_extrados(b, mid, x), soffit - 0.8), b.deck_y - 0.05), 
			_rng.randf_range(zr.x, zr.y))
		var d: = _rng.randf_range(0.06, 0.15)
		_piece(b, Shape.ROCK, road if j % 3 == 0 else body, p, Vector3(d, d * 0.8, d), 
			_tumble(PI), _kick(p, blast, 0.6) * 1.15, _spin(9.0), 
			hold0 + _rng.randf_range(0.0, 0.12))
	if ring:

		for k in b.ring_count():
			if b.ring_row(i, k) != r or not b.ring_lost(i, k, c):
				continue
			var st: = b.ring_stone(i, k)
			var p: = _w(b, st.x, st.y, (zr.x + zr.y) * 0.5)
			_piece(b, Shape.BLOCK, body, p, Vector3(st.w, b.ring_t(), zr.y - zr.x - 0.03), 
				f * Basis(Vector3(0.0, 0.0, 1.0), - st.z), _kick(p, blast, -0.2) * 0.45, 
				_spin(1.4), hold0 + _rng.randf_range(0.1, 0.2))
	if not arch:

		for j in _n(4, thin):
			var p: = _w(b, _rng.randf_range(x0, x1), b.deck_y - 0.15, _rng.randf_range(zr.x, zr.y))
			_piece(b, Shape.BAR, Mat.IRON, p, Vector3(0.035, 0.035, _rng.randf_range(0.5, 1.3)), 
				f * _tumble(PI), _kick(p, blast, 0.9), _spin(5.0), hold0 + _rng.randf_range(0.0, 0.05))






func _hole_dust(b: Bridge, chunks: Array[Vector3i], blast: Vector3) -> void :
	var arch: = b.kind == Bridge.Kind.ARCH
	var tint: = _lit(DUST[Mat.STONE if arch else Mat.CONCRETE])
	var row_len: = b.span_len / float(Bridge.ROWS)
	var soffit: = b._soffit()
	var mid: = Vector3.ZERO
	for g in chunks:
		var s0: = - b.half_len + float(g.x) * b.span_len
		var zr: = b.column_z(g.z)
		var xc: = s0 + (float(g.y) + 0.5) * row_len
		var zc: = (zr.x + zr.y) * 0.5
		var hw: = Vector2(row_len * 0.5, (zr.y - zr.x) * 0.5)
		var top: = _w(b, xc, b.deck_y, zc)
		mid += top
		var away: = Vector3.ZERO
		if blast != Vector3.INF:
			away = Vector3(top.x - blast.x, 0.0, top.z - blast.z).limit_length(1.0)
		for j in 6:
			var p: = _w(b, xc + _rng.randf_range( - hw.x, hw.x), b.deck_y + 0.15, 
				zc + _rng.randf_range( - hw.y, hw.y))
			var v: = Vector3(_rng.randf_range(-1.1, 1.1), _rng.randf_range(1.6, 4.2), 
				_rng.randf_range(-1.1, 1.1)) + away * 1.6
			_p(Kind.DUST, p, v, _rng.randf_range(0.7, 1.1), _rng.randf_range(3.0, 4.8), 
				_rng.randf_range(3.6, 6.0), 0.55, 1.9, Color(tint, 0.36), 
				_rng.randf_range(0.0, 0.08))

		for j in 9:
			var p: = _w(b, xc + _rng.randf_range( - hw.x, hw.x) * 0.8, soffit - _rng.randf_range(0.05, 0.4), 
				zc + _rng.randf_range( - hw.y, hw.y) * 0.8)
			_p(Kind.DUST, p, Vector3(_rng.randf_range(-0.25, 0.25), _rng.randf_range(-1.5, -0.5), 
				_rng.randf_range(-0.25, 0.25)), _rng.randf_range(0.32, 0.55), 
				_rng.randf_range(1.3, 2.4), _rng.randf_range(2.0, 3.2), 0.9, 1.5, 
				Color(tint, 0.32), _rng.randf_range(0.05, 2.4))

		for j in 14:
			var side: = _rng.randi() % 4
			var u: = _rng.randf_range(-1.0, 1.0)
			var e: = Vector2(hw.x * (u if side >= 2 else (-1.0 if side == 0 else 1.0)), 
				hw.y * (u if side < 2 else (-1.0 if side == 2 else 1.0)))
			var p: = _w(b, xc + e.x, soffit - 0.02, zc + e.y)
			_p(Kind.DROP, p, Vector3(0.0, _rng.randf_range(-0.6, 0.0), 0.0), 
				_rng.randf_range(0.025, 0.05), 0.03, 1.5, G, 0.6, Color(tint * 0.92, 0.7), 
				_rng.randf_range(0.15, 3.0), 0.09)
	mid /= float(chunks.size())
	_sound("impact_stone", mid, 0.62, 2.0)
	_sound("impact_stone", mid, 0.5, 0.0)






func _rail(b: Bridge, i: int, side: int, g: int, blast: Vector3) -> void :
	var seg: = b.span_len / float(Bridge.SEGS)
	var s0: = - b.half_len + float(i) * b.span_len
	var xg: = s0 + (float(g) + 0.5) * seg
	var w: = -1.0 if side == 0 else 1.0
	var f: = b.frame()
	var arch: = b.kind == Bridge.Kind.ARCH
	var out: = b.sd * w
	if arch:
		var z: = w * (Bridge.LANE_W * 0.5 + Bridge.PARAPET_W * 0.5)
		for j in 9:
			var p: = _w(b, xg + _rng.randf_range( - seg * 0.45, seg * 0.45), 
				b.deck_y + _rng.randf_range(0.15, Bridge.PARAPET_H), z + _rng.randf_range(-0.15, 0.15))
			var s: = Vector3(_rng.randf_range(0.28, 0.6), _rng.randf_range(0.2, 0.36), 
				_rng.randf_range(0.26, 0.46))
			var v: = _kick(p, blast, 0.9)
			if blast == Vector3.INF:
				v += out * _rng.randf_range(0.8, 2.2)
			_piece(b, Shape.BLOCK, Mat.STONE, p, s, f * _tumble(0.4), v, _spin(4.0), 
				_rng.randf_range(0.0, 0.06))
		var tint: = _lit(DUST[Mat.STONE])
		for j in 7:
			var p: = _w(b, xg + _rng.randf_range( - seg * 0.4, seg * 0.4), b.deck_y + 0.5, z)
			_p(Kind.DUST, p, out * _rng.randf_range(0.4, 1.6) + Vector3(0.0, _rng.randf_range(0.4, 2.0), 0.0), 
				_rng.randf_range(0.6, 0.9), _rng.randf_range(2.2, 3.6), _rng.randf_range(3.0, 5.0), 
				0.7, 1.8, Color(tint, 0.34), _rng.randf_range(0.0, 0.1))
		var at: = _w(b, xg, 0.0, z)
		_plume(&"breach", Vector3(at.x, b.deck_y, at.z), 0.7, out, PLUME_PARAPET)
	else:
		var z: = w * (Bridge.LANE_W * 0.5 + Bridge.KERB_W * 0.5)
		for j in 6:
			var p: = _w(b, xg + _rng.randf_range( - seg * 0.45, seg * 0.45), 
				b.deck_y + Bridge.KERB_H + _rng.randf_range(0.1, Bridge.RAIL_H), z)
			var s: = Vector3(0.05, 0.05, _rng.randf_range(0.6, 1.7))
			_piece(b, Shape.BAR, Mat.IRON, p, s, f * _tumble(PI), _kick(p, blast, 1.2) + out * 0.8, 
				_spin(4.0), _rng.randf_range(0.0, 0.05))
		for j in 3:
			var p: = _w(b, xg + _rng.randf_range( - seg * 0.4, seg * 0.4), b.deck_y + 0.1, z)
			_piece(b, Shape.BLOCK, Mat.CONCRETE, p, Vector3(_rng.randf_range(0.3, 0.6), 0.2, 
				Bridge.KERB_W), f * _tumble(0.3), _kick(p, blast, 0.6), _spin(3.0), 0.0)
	_sound("impact_stone", _w(b, xg, b.deck_y, 0.0), 0.75, 0.0)




func _pier(b: Bridge, k: int, blast: Vector3) -> void :
	var x: = - b.half_len + float(k + 1) * b.span_len
	var c: = _w(b, x, 0.0, 0.0)
	var bed: = b._ground_under(Vector2(c.x, c.z)) - 0.35
	var stump: = bed + maxf((WaterNet.WATER_Y - bed) * 0.55, 0.6)
	var top: = b.spring_y
	if top - stump < 0.3:
		return
	var arch: = b.kind == Bridge.Kind.ARCH
	var pw: = Bridge.ARCH_PIER if arch else Bridge.BEAM_PIER
	var pl: = b.deck_w + (0.3 if arch else 0.5)
	var f: = b.frame()
	for j in 22:
		var p: = _w(b, x + _rng.randf_range( - pw * 0.5, pw * 0.5), 
			_rng.randf_range(stump, top), _rng.randf_range( - pl * 0.5, pl * 0.5))
		var s: = Vector3(_rng.randf_range(0.35, 0.8), _rng.randf_range(0.3, 0.6), 
			_rng.randf_range(0.35, 0.9))
		_piece(b, Shape.BLOCK, Mat.STONE if arch else Mat.CONCRETE, p, s, f * _tumble(0.3), 
			_kick(p, blast, 0.2) * 0.7, _spin(2.5), _rng.randf_range(0.0, 0.25))
	_splash_at(0.25, Vector3(c.x, WaterNet.WATER_Y, c.z), 2.2)







func _span_arch(b: Bridge, i: int, blast: Vector3, before: PackedByteArray) -> void :
	var s0: = - b.half_len + float(i) * b.span_len
	var mid: = s0 + b.span_len * 0.5
	var half: = b.span_len * 0.5
	var fail: = mid
	if blast != Vector3.INF:
		fail = clampf(b.local(blast).x, s0, s0 + b.span_len)
	var mask: PackedByteArray = b.fallen_mask[i]
	var row_len: = b.span_len / float(Bridge.ROWS)
	var f: = b.frame()
	var crack: = 0.16

	for r in Bridge.ROWS:
		var x: = s0 + (float(r) + 0.5) * row_len
		var hold: = crack + 0.5 * clampf(absf(x - fail) / half, 0.0, 1.0)
		for c in Bridge.COLS:
			if mask[r * Bridge.COLS + c] != 0:
				_chunk(b, i, r, c, Vector3.INF, hold + _rng.randf_range(0.0, 0.08), 0.5, false)


	for k in b.ring_count():
		var st: = b.ring_stone(i, k)
		var hold: = crack + 0.06 + 0.5 * clampf(absf(st.x - fail) / half, 0.0, 1.0)
		for c in Bridge.COLS:
			if b.ring_lost(i, k, c, mask):
				continue
			var zr: = b.column_z(c)
			var p: = _w(b, st.x, st.y, (zr.x + zr.y) * 0.5)
			var inward: = clampf((mid - st.x) / half, -1.0, 1.0)
			var v: = b.ax * inward * _rng.randf_range(0.4, 1.3)\
			+ Vector3(0.0, _rng.randf_range(-0.6, 0.1), 0.0)\
			+ b.sd * _rng.randf_range(-0.25, 0.25)
			_piece(b, Shape.BLOCK, Mat.STONE, p, Vector3(st.w, b.ring_t(), zr.y - zr.x - 0.03), 
				f * Basis(Vector3(0.0, 0.0, 1.0), - st.z), v, _spin(1.8), 
				hold + _rng.randf_range(0.0, 0.06), true)

	var per: = 1 + Bridge.ROWS * Bridge.COLS + Bridge.SEGS * 2
	var seg: = b.span_len / float(Bridge.SEGS)
	for side in 2:
		var w: = -1.0 if side == 0 else 1.0
		var z: = w * (Bridge.LANE_W * 0.5 + Bridge.PARAPET_W * 0.5)
		for g in Bridge.SEGS:
			var q: = i * per + 1 + Bridge.ROWS * Bridge.COLS + side * Bridge.SEGS + g
			if not before.is_empty() and (q >= before.size() or before[q] == 0):
				continue
			var xg: = s0 + (float(g) + 0.5) * seg
			var hold: = crack + 0.45 * clampf(absf(xg - fail) / half, 0.0, 1.0) + 0.05
			for j in 3:
				var u: = (float(j) - 1.0) * seg / 3.0
				var p: = _w(b, xg + u, b.deck_y + Bridge.PARAPET_H * 0.5, z)
				var v: = b.sd * w * _rng.randf_range(0.5, 1.4) + Vector3(0.0, _rng.randf_range(-0.2, 0.4), 0.0)
				_piece(b, Shape.BLOCK, Mat.STONE, p, Vector3(seg / 3.0 - 0.06, Bridge.PARAPET_H, 
					Bridge.PARAPET_W), f, v, b.ax * w * _rng.randf_range(0.6, 1.6)
					+ Vector3(0.0, _rng.randf_range(-0.3, 0.3), 0.0), 
					hold + _rng.randf_range(0.0, 0.08), true)
	_span_dust(b, i, fail, crack, Mat.STONE)
	var c: = _w(b, mid, 0.0, 0.0)
	_due_at(crack + 0.75, "plume", [&"building", Vector3(c.x, b.deck_y + PLUME_LIFT, c.z), 
		clampf(b.span_len / 8.0, 0.9, 1.5), PLUME_SPAN[Bridge.Kind.ARCH]])
	_due_at(crack + 0.7, "slam", [c, 1.0])
	_due_at(crack + 2.6, "landed", [b, i])
	_sound("collapse", c, 0.9, 4.0, "blast", 0.5)
	if _game != null and _game.has_method("kick_camera"):
		_game.kick_camera(c, 0.55)






func _span_beam(b: Bridge, i: int, blast: Vector3) -> void :
	var s0: = - b.half_len + float(i) * b.span_len
	var mid: = s0 + b.span_len * 0.5
	var crack: = 0.2
	var parts: = b.fall_pieces(i)
	for k in parts.size():
		var piece: Dictionary = parts[k]
		var node: = Node3D.new()
		node.name = "Falling%d_%d" % [i, k]
		add_child(node)
		node.top_level = true
		node.global_transform = Transform3D.IDENTITY
		var batch: = BoxBatch.new()
		b.draw_fall_piece(batch, i, piece)
		batch.flush(node)
		for ch in node.get_children():
			if ch is GeometryInstance3D:
				(ch as GeometryInstance3D).layers |= ExplosionFX.DECAL_LAYER
		var m: = Mover.new()
		m.b = b
		m.span = i
		m.node = node
		m.piece = piece
		m.hold = crack + 0.07 * float(k) + _rng.randf_range(0.0, 0.05)
		_movers.append(m)
		movers_made += 1

	var mask: PackedByteArray = b.fallen_mask[i]
	var row_len: = b.span_len / float(Bridge.ROWS)
	var breaks: Array[int] = []
	if parts.size() == 2:
		breaks = [Bridge.ROWS / 2 - 1, Bridge.ROWS / 2]
	elif parts.size() == 1 and not bool(parts[0].flat):
		var dir: = 1.0 if (b.local(parts[0].hinge).x < mid) else -1.0
		breaks = [Bridge.ROWS - 1 if dir > 0.0 else 0]
	for r in breaks:
		for c in Bridge.COLS:
			if mask[r * Bridge.COLS + c] != 0:
				_chunk(b, i, r, c, blast, crack + _rng.randf_range(0.0, 0.06), 0.45, false)
	var fail: = mid
	if parts.size() == 1 and not breaks.is_empty():
		fail = s0 + (float(breaks[0]) + 0.5) * row_len
	_span_dust(b, i, fail, crack, Mat.CONCRETE)
	var c: = _w(b, mid, 0.0, 0.0)
	_due_at(crack + 0.65, "plume", [&"building", Vector3(c.x, b.deck_y + PLUME_LIFT, c.z), 
		clampf(b.span_len / 8.5, 0.9, 1.5), 
		PLUME_SPAN[Bridge.Kind.BEAM] if parts.size() == 2 else PLUME_SPAN_FROM_END])
	_sound("collapse", c, 0.85, 4.0, "blast", 0.5)
	if _game != null and _game.has_method("kick_camera"):
		_game.kick_camera(c, 0.5)





func _span_dust(b: Bridge, i: int, fail: float, crack: float, mat: int) -> void :
	var s0: = - b.half_len + float(i) * b.span_len
	var tint: = _lit(DUST[mat])
	for j in 16:
		var x: = _rng.randf_range(s0 + 0.3, s0 + b.span_len - 0.3)
		var side: = -1.0 if _rng.randf() < 0.5 else 1.0
		var p: = _w(b, x, b.deck_y - _rng.randf_range(0.1, 0.9), side * b.deck_w * 0.5)
		var v: = b.sd * side * _rng.randf_range(1.5, 4.0) + Vector3(0.0, _rng.randf_range(0.3, 1.6), 0.0)
		_p(Kind.DUST, p, v, _rng.randf_range(0.55, 0.9), _rng.randf_range(2.6, 4.2), 
			_rng.randf_range(3.2, 5.6), 0.4, 2.2, Color(tint, 0.4), 
			_rng.randf_range(0.0, crack + 0.25) * clampf(absf(x - fail) / b.span_len + 0.3, 0.0, 1.0))
	for e in 2:
		var x: = s0 if e == 0 else s0 + b.span_len
		for j in 10:
			var p: = _w(b, x + (0.25 if e == 0 else -0.25), b._soffit() - _rng.randf_range(0.0, 0.3), 
				_rng.randf_range( - b.deck_w * 0.45, b.deck_w * 0.45))
			_p(Kind.DUST, p, Vector3(0.0, _rng.randf_range(-1.3, -0.4), 0.0), 
				_rng.randf_range(0.35, 0.6), _rng.randf_range(1.3, 2.4), _rng.randf_range(2.2, 3.4), 
				0.8, 1.4, Color(tint, 0.3), crack + _rng.randf_range(0.2, 4.0))
	for j in 9:
		var p: = _w(b, _rng.randf_range(s0, s0 + b.span_len), WaterNet.WATER_Y + _rng.randf_range(0.6, 1.8), 
			_rng.randf_range( - b.deck_w, b.deck_w))
		_p(Kind.DUST, p, Vector3(_rng.randf_range(-0.6, 0.6), _rng.randf_range(0.1, 0.6), 
			_rng.randf_range(-0.6, 0.6)), _rng.randf_range(1.6, 2.6), _rng.randf_range(5.0, 7.5), 
			_rng.randf_range(9.0, 14.0), -0.05, 1.0, Color(tint * 1.03, 0.22), 
			crack + _rng.randf_range(0.5, 1.4))








func _piece(b: Bridge, shape: int, mat: int, p: Vector3, size: Vector3, basis: Basis, 
		v: Vector3, spin: Vector3, hold: float, shadow: = false) -> void :
	var h: = minf(minf(size.x, size.y), size.z) * 0.5
	var land: = _land(b, p, v, h)
	var y_rest: float = land[0]
	var t_w: float = land[1]
	var key: = Vector2i(shape, mat)
	var bd: Builder = _build.get(key)
	if bd == null:
		bd = Builder.new()
		_build[key] = bd
	bd.shadows = bd.shadows or shadow
	var m: = basis * Basis.from_scale(size)
	var reach: = maxf(maxf(size.x, size.y), size.z)
	var apex: = p.y + maxf(v.y, 0.0) * maxf(v.y, 0.0) / (2.0 * G)
	bd.add([m.x.x, m.y.x, m.z.x, p.x, m.x.y, m.y.y, m.z.y, p.y, m.x.z, m.y.z, m.z.z, p.z, 
		spin.x, spin.y, spin.z, y_rest, v.x, v.y, v.z, hold], p, reach, hold)
	var end: Vector2 = land[2]
	bd.lo = bd.lo.min(Vector3(end.x, y_rest, end.y) - Vector3(reach + 2.0, reach, reach + 2.0))
	bd.hi = bd.hi.max(Vector3(end.x, apex, end.y) + Vector3(reach + 2.0, reach, reach + 2.0))
	pieces += 1
	if t_w >= 0.0:
		var speed: = Vector3(v.x, v.y - G * t_w, v.z).length()
		var vol: = size.x * size.y * size.z
		var s: = pow(vol, 1.0 / 3.0) * clampf(speed / 6.0, 0.35, 1.6)
		_splash_at(hold + t_w, Vector3(end.x, WaterNet.WATER_Y, end.y), s)








func _land(b: Bridge, p: Vector3, v: Vector3, h: float) -> Array:
	var xz: = Vector2(p.x, p.z)
	var floor_y: = _floor(b, xz, p.y)
	var t: = 0.0
	for k in 3:
		t = _fall_time(p.y, v.y, maxf(floor_y + h, WaterNet.WATER_Y))
		xz = Vector2(p.x + v.x * t, p.z + v.z * t)
		floor_y = _floor(b, xz, p.y)
	if floor_y + h >= WaterNet.WATER_Y:

		return [minf(floor_y + h * 0.7, p.y), -1.0, xz]
	var rest: = xz + Vector2(v.x, v.z) / DRAG
	var bed: = b._ground_under(rest)
	return [minf(bed + h, WaterNet.WATER_Y - 0.05), t, xz]



static func _fall_time(y0: float, vy: float, stop: float) -> float:
	return (vy + sqrt(vy * vy + 2.0 * G * maxf(y0 - stop, 0.0))) / G





func _floor(b: Bridge, xz: Vector2, from_y: float) -> float:
	var at: = Vector3(xz.x, 0.0, xz.y)
	var l: = b.local(at)
	if absf(l.y) <= b.deck_w * 0.5 and from_y > b.deck_y - 0.05:
		if absf(l.x) <= b.half_len:
			if b._whole_at(l):
				return b.deck_y
		elif absf(l.x) <= b.ramp_end():
			return b.ride_y(at)
	return b._ground_under(xz)




static func _extrados(b: Bridge, mid: float, x: float) -> float:
	var dx: = x - mid
	if absf(dx) >= b.arch_span * 0.5:
		return b.spring_y - 0.4
	var e: = b.arch_r + b.ring_t()
	return b.arch_cy + sqrt(maxf(e * e - dx * dx, 0.0))




func _kick(p: Vector3, blast: Vector3, up: float) -> Vector3:
	var v: = Vector3(_rng.randf_range(-0.7, 0.7), up + _rng.randf_range(-0.6, 0.6), 
		_rng.randf_range(-0.7, 0.7))
	if _rng.randf() < 0.12:
		v.y += _rng.randf_range(1.5, 3.5)
	if blast != Vector3.INF:
		var d: = p - blast
		var dist: = d.length()
		if dist < 6.0 and dist > 0.01:
			v += d / dist * (1.0 - dist / 6.0) * _rng.randf_range(2.0, 5.5)
	return v


func _spin(rate: float) -> Vector3:
	var a: = Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(-1.0, 1.0), 
		_rng.randf_range(-1.0, 1.0))
	if a.length_squared() < 0.0001:
		a = Vector3.RIGHT
	return a.normalized() * rate * _rng.randf_range(0.4, 1.0)


func _tumble(most: float) -> Basis:
	return Basis.from_euler(Vector3(_rng.randf_range( - most, most), _rng.randf() * TAU, 
		_rng.randf_range( - most, most)))


func _n(base: int, thin: float) -> int:
	return maxi(1, int(round(float(base) * thin * _rng.randf_range(0.8, 1.25))))


static func _w(b: Bridge, x: float, y: float, z: float) -> Vector3:
	return b.origin + b.ax * x + b.sd * z + Vector3(0.0, y, 0.0)




func _commit() -> void :
	for key: Vector2i in _build:
		var bd: Builder = _build[key]
		if bd.n == 0:
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = _mesh(key.x)
		mm.instance_count = bd.n
		mm.buffer = bd.buf
		if keep_data:
			kept.append(bd.buf)
		var box: = AABB(bd.lo, (bd.hi - bd.lo).max(Vector3.ONE * 0.1))
		mm.custom_aabb = box
		var mi: = MultiMeshInstance3D.new()
		mi.name = "Debris"
		mi.multimesh = mm
		mi.material_override = _mats[key.y]
		mi.custom_aabb = box
		mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bd.shadows\
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
		mi.set_instance_shader_parameter(&"t_base", clock)
		_clouds.append([mi, clock + bd.last + LINGER + FADE + 0.5])
	_build.clear()
	_cluster()






func _splash_at(after: float, at: Vector3, s: float) -> void :
	_pending.append(Vector4(at.x, at.z, s, clock + after))





func _cluster() -> void :
	if _pending.is_empty():
		return
	_pending.sort_custom( func(a: Vector4, b: Vector4) -> bool: return a.w < b.w)
	var out: Array[Vector4] = []
	for q: Vector4 in _pending:
		var merged: = false
		for k in range(out.size() - 1, -1, -1):
			var o: = out[k]
			if q.w - o.w > 0.12:
				break
			var reach: = 0.9 + 0.5 * minf(o.z, 3.0)
			if Vector2(q.x - o.x, q.y - o.y).length() < reach:
				var vol: = o.z * o.z * o.z + q.z * q.z * q.z
				var wsum: = o.z + q.z
				out[k] = Vector4((o.x * o.z + q.x * q.z) / wsum, (o.y * o.z + q.y * q.z) / wsum, 
					pow(vol, 1.0 / 3.0), o.w)
				merged = true
				break
		if not merged:
			out.append(q)
	_pending.clear()
	for q in out:
		if q.z < 0.07:
			continue
		_due.append([q.w, "splash", [Vector3(q.x, WaterNet.WATER_Y, q.y), q.z]])
		splashes += 1
	_due_dirty = true





func _splash(at: Vector3, s: float) -> void :
	s = clampf(s, 0.05, 6.0)
	var k: = minf(s, 3.0)

	var drops: = clampi(int(6.0 + 24.0 * s), 4, 80)
	for j in drops:
		var a: = _rng.randf() * TAU
		var out: = _rng.randf_range(0.5, 2.6) * (0.55 + 0.4 * k)
		var up: = _rng.randf_range(1.6, 4.6) * (0.5 + 0.38 * minf(s, 2.6))
		var r0: = _rng.randf_range(0.05, 0.35) * sqrt(s)
		var w: = _rng.randf_range(0.03, 0.07) * (0.8 + 0.3 * minf(s, 2.0))
		_p(Kind.DROP, at + Vector3(cos(a) * r0, 0.05, sin(a) * r0), 
			Vector3(cos(a) * out, up, sin(a) * out), w, w * 0.6, _rng.randf_range(0.8, 1.5), 
			G, 0.35, Color(_white, 0.8), _rng.randf_range(0.0, 0.06), 0.07)
	if s > 0.35:


		var sheets: = 1 + int(k)
		for j in sheets:
			var a: = _rng.randf() * TAU
			var out: = _rng.randf_range(0.1, 0.7) * sqrt(s)
			var w: = (0.16 + 0.12 * k) * _rng.randf_range(0.8, 1.2)
			_p(Kind.SHEET, at + Vector3(cos(a), 0.0, sin(a)) * _rng.randf_range(0.0, 0.25) * sqrt(s), 
				Vector3(cos(a) * out, _rng.randf_range(2.6, 4.8) * (0.6 + 0.25 * k), 
				sin(a) * out), w, w * 1.5, _rng.randf_range(0.7, 1.1), G, 0.8, 
				Color(_white, 0.62), _rng.randf_range(0.0, 0.05), 0.2)


	var drift: = _current(at) * _rng.randf_range(0.35, 0.55)
	var f: = pow(s, 0.7)
	var foam: = Color(_white * 0.9, 0.36)
	_p(Kind.FOAM, at, drift, 0.25 + 0.3 * f, 0.8 + 1.2 * minf(f, 2.6), 
		3.0 + 2.0 * minf(s, 2.0), 0.0, 0.05, foam, 0.04)
	if s > 0.4:
		_p(Kind.FOAM, at, drift * 0.6, 0.3, 1.6 + 2.6 * minf(f, 2.6), 1.8 + 0.5 * k, 
			0.0, 0.05, Color(_white * 0.9, 0.16), 0.0, 0.0, 1.0)
	if s > 0.8:

		_p(Kind.MIST, at + Vector3(_rng.randf_range(-0.3, 0.3) * s, 0.3, 
			_rng.randf_range(-0.3, 0.3) * s), Vector3(_rng.randf_range(-0.4, 0.4), 
			_rng.randf_range(0.4, 1.0), _rng.randf_range(-0.4, 0.4)) + drift, 0.8 + 0.3 * k, 
			2.0 + 1.2 * k, _rng.randf_range(2.8, 4.4), -0.12, 1.4, 
			Color(_white, 0.14), _rng.randf_range(0.15, 0.35))
	if s > 0.5:
		_sound("splash", at, clampf(1.25 - 0.18 * s, 0.6, 1.2), -6.0 + 4.0 * minf(s, 2.5), 
			"impact_stone", 0.45)




func _current(at: Vector3) -> Vector3:
	if _net == null:
		return Vector3.ZERO
	var d: Vector2 = _net._flow_at(Vector2(at.x, at.z))
	return Vector3(d.x, 0.0, d.y)




func _slam_at(b: Bridge, edge: Vector3, s: float) -> void :
	for k in 7:
		var u: = (float(k) / 6.0 - 0.5) * b.deck_w * 0.95
		var at: = edge + b.sd * u
		_due.append([clock + _rng.randf_range(0.0, 0.07), "splash", 
			[Vector3(at.x, WaterNet.WATER_Y, at.z), s * _rng.randf_range(0.8, 1.25)]])
		splashes += 1
	_due_dirty = true
	_sound("splash", edge, 0.62, 6.0, "blast", 0.42)




func _process(delta: float) -> void :
	clock += delta
	_written = 0
	for m: ShaderMaterial in _mats.values():
		m.set_shader_parameter(&"fx_clock", clock)
	if _spray_mat != null:
		_spray_mat.set_shader_parameter(&"fx_clock", clock)
		var w: = Weather.dir() * (Weather.strength * MuzzleBlastFX.WIND_MS)
		_spray_mat.set_shader_parameter(&"wind", w)
	_drain()
	_tick_movers(delta)
	_reap()
	if _pdirty and _pmm != null:
		_pmm.buffer = _pbuf
		_pdirty = false
	if _pmi != null:
		_pmi.visible = clock < _plive
	if _clouds.is_empty() and _due.is_empty() and _movers.is_empty() and clock >= _plive:
		set_process(false)




func _drain() -> void :
	if _due.is_empty():
		return
	if _due_dirty:
		_due.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		_due_dirty = false
	while not _due.is_empty() and float(_due[0][0]) <= clock and _written < BUDGET:
		var e: Array = _due.pop_front()
		var a: Array = e[2]
		match String(e[1]):
			"splash":
				_splash(a[0], float(a[1]))
			"plume":
				_plume(a[0], a[1], float(a[2]), Vector3.RIGHT, int(a[3]))
			"slam":
				var at: Vector3 = a[0]
				_slam_spray(at, float(a[1]))
			"landed":
				var b = a[0]
				if is_instance_valid(b):
					(b as Bridge).landed(int(a[1]))




func _slam_spray(at: Vector3, s: float) -> void :
	for j in 7:
		var p: = at + Vector3(_rng.randf_range(-4.0, 4.0), 0.0, _rng.randf_range(-4.0, 4.0))
		_p(Kind.SHEET, Vector3(p.x, WaterNet.WATER_Y, p.z), Vector3(_rng.randf_range(-0.8, 0.8), 
			_rng.randf_range(3.2, 6.0) * s, _rng.randf_range(-0.8, 0.8)), 
			_rng.randf_range(0.3, 0.5), _rng.randf_range(0.6, 0.9), _rng.randf_range(0.9, 1.3), 
			G, 0.7, Color(_white, 0.55), _rng.randf_range(0.0, 0.2), 0.22)
	for j in 6:
		var p: = at + Vector3(_rng.randf_range(-5.0, 5.0), 0.0, _rng.randf_range(-5.0, 5.0))
		_p(Kind.MIST, Vector3(p.x, WaterNet.WATER_Y + 0.5, p.z), Vector3(_rng.randf_range(-0.6, 0.6), 
			_rng.randf_range(0.5, 1.5), _rng.randf_range(-0.6, 0.6)) + _current(p) * 0.4, 
			1.4, _rng.randf_range(4.5, 6.5), _rng.randf_range(6.0, 9.0), -0.1, 1.4, 
			Color(_white, 0.18), _rng.randf_range(0.2, 0.6))


func _tick_movers(delta: float) -> void :
	if _movers.is_empty():
		return
	var keep: Array[Mover] = []
	var finished: Array = []
	for m in _movers:
		if m.done or not is_instance_valid(m.b) or not is_instance_valid(m.node):
			if is_instance_valid(m.node):
				m.node.queue_free()
			continue
		var p: = m.piece
		if m.hold > 0.0:
			m.hold -= delta
			keep.append(m)
			continue
		var end: = float(p.end)
		if bool(p.flat):
			m.vel += G / maxf(float(p.drop), 0.3) * delta * (0.3 if m.wet else 1.0)
			if m.wet:
				m.vel *= exp(-2.0 * delta)
		else:
			var acc: = 1.5 * G / maxf(float(p.len), 0.5) * cos(m.ang)
			if m.wet:
				acc *= 0.35
				m.vel *= exp(-2.4 * delta)
			m.vel += acc * delta
		m.ang += m.vel * delta
		if not m.wet and m.ang >= float(p.wet):
			m.wet = true
			_slam(m)
		if m.ang >= end:
			m.ang = end
			m.vel = - m.vel * 0.12 if m.vel > 0.6 else 0.0
			m.rest += delta
		m.node.global_transform = m.b.pose_xf(p, m.ang)
		if m.rest > 0.45 and not m.done:
			m.done = true
			finished.append([m.b, m.span])
		keep.append(m)
	_movers = keep

	for fin: Array in finished:
		var fb: Bridge = fin[0]
		var i: int = fin[1]
		var still: = false
		for m in _movers:
			if m.span == i and m.b == fb and not m.done:
				still = true
		if still:
			continue
		fb.landed(i)
		var left: Array[Mover] = []
		for m in _movers:
			if m.span == i and m.b == fb:
				if is_instance_valid(m.node):
					m.node.queue_free()
			else:
				left.append(m)
		_movers = left




func _slam(m: Mover) -> void :
	var p: = m.piece
	var b: = m.b
	var xf: = b.pose_xf(p, float(p.wet))
	var edge: Vector3 = xf * (p.free as Vector3)
	_slam_at(b, edge, 1.9 if not bool(p.flat) else 1.5)
	var f: = xf.basis * b.frame()
	for j in 14:
		var at: = edge + b.sd * _rng.randf_range( - b.deck_w * 0.45, b.deck_w * 0.45)\
		+ Vector3(0.0, _rng.randf_range(-0.3, 0.2), 0.0)
		_piece(b, Shape.SHARD if j % 3 else Shape.BLOCK, Mat.CONCRETE, at, 
			Vector3(_rng.randf_range(0.3, 0.8), _rng.randf_range(0.15, 0.3), _rng.randf_range(0.3, 0.7)), 
			f * _tumble(0.6), Vector3(_rng.randf_range(-1.2, 1.2), _rng.randf_range(0.8, 3.2), 
			_rng.randf_range(-1.2, 1.2)), _spin(5.0), 0.0)
	var tint: = _lit(DUST[Mat.CONCRETE])
	for j in 8:
		var at: = edge + b.sd * _rng.randf_range( - b.deck_w * 0.5, b.deck_w * 0.5)
		_p(Kind.DUST, at + Vector3(0.0, 0.3, 0.0), Vector3(_rng.randf_range(-1.0, 1.0), 
			_rng.randf_range(0.8, 2.4), _rng.randf_range(-1.0, 1.0)), 0.9, _rng.randf_range(3.0, 4.6), 
			_rng.randf_range(4.0, 6.5), 0.3, 1.8, Color(tint, 0.34), _rng.randf_range(0.0, 0.15))
	_commit()
	if _game != null and _game.has_method("kick_camera"):
		_game.kick_camera(edge, 0.35)


func _reap() -> void :
	if _clouds.is_empty():
		return
	var keep: Array = []
	for cl: Array in _clouds:
		var mi: MultiMeshInstance3D = cl[0]
		if clock >= float(cl[1]) or not is_instance_valid(mi):
			if is_instance_valid(mi):
				mi.queue_free()
			continue
		keep.append(cl)
	_clouds = keep



func _due_at(after: float, what: String, args: Array) -> void :
	_due.append([clock + after, what, args])
	_due_dirty = true









func _p(kind: int, at: Vector3, v: Vector3, s0: float, s1: float, life: float, grav: float, 
		drag: float, col: Color, delay: = 0.0, stretch: = 0.0, variant: = 0.0) -> void :
	if _pmm == null:
		return
	var o: = _pcur * PSTRIDE
	_pcur = (_pcur + 1) % PN
	var t0: = clock + delay
	_pbuf[o] = v.x
	_pbuf[o + 1] = t0
	_pbuf[o + 2] = s0
	_pbuf[o + 3] = at.x
	_pbuf[o + 4] = v.y
	_pbuf[o + 5] = life
	_pbuf[o + 6] = s1
	_pbuf[o + 7] = at.y
	_pbuf[o + 8] = v.z
	_pbuf[o + 9] = float(kind)
	_pbuf[o + 10] = grav
	_pbuf[o + 11] = at.z
	_pbuf[o + 12] = col.r
	_pbuf[o + 13] = col.g
	_pbuf[o + 14] = col.b
	_pbuf[o + 15] = col.a
	_pbuf[o + 16] = _rng.randf()
	_pbuf[o + 17] = stretch
	_pbuf[o + 18] = variant
	_pbuf[o + 19] = drag
	_pdirty = true
	_plive = maxf(_plive, t0 + life)
	_written += 1
	quads += 1



func _plume(family: StringName, at: Vector3, scale: float, face: Vector3, take: int) -> void :
	if _game == null:
		return
	var cd = _game.get("_collapse_dust_fx")
	if cd == null or not is_instance_valid(cd) or not cd.ready_for(family):
		return
	if cd.play(family, at, scale, face, take):
		plumes += 1


func _sound(stem: String, at: Vector3, pitch: float, db: float, fallback: = "", 
		fallback_pitch: = 1.0) -> void :
	if _game == null:
		return
	var au = _game.get("audio")
	if au == null or not is_instance_valid(au):
		return
	var bank: Dictionary = au.get("_bank")
	if bank != null and bank.has(stem):
		au.play(stem, at, pitch, db)
	elif fallback != "":
		au.play(fallback, at, fallback_pitch, db - 3.0)



func _lit(c: Color) -> Color:
	match _style:
		MatchConfig.Style.GRASS:
			return Color(c.r * 1.03, c.g * 0.99, c.b * 0.9)
		MatchConfig.Style.SNOW:
			return Color(c.r * 0.97, c.g * 0.99, c.b * 1.03)
	return c




func _ensure(b: Bridge) -> void :
	if b.game != null:
		_game = b.game
	if b.net != null:
		_net = b.net
	if _spray_mat != null:
		return
	if _game != null and _game.get("cfg") != null:
		_style = int(_game.cfg.style)
	elif b.net != null:
		_style = int(b.net.style)
	_white = WHITE.get(_style, WHITE[MatchConfig.Style.GRASS])
	for m: int in TONES:
		var sm: = ShaderMaterial.new()
		sm.shader = DEBRIS_SHADER
		var tone: Array = TONES[m]
		sm.set_shader_parameter(&"albedo", tone[0])
		sm.set_shader_parameter(&"fresh", tone[1])
		sm.set_shader_parameter(&"roughness", tone[2])
		sm.set_shader_parameter(&"metallic", tone[3])
		sm.set_shader_parameter(&"water_y", WaterNet.WATER_Y)
		sm.set_shader_parameter(&"gravity", G)
		sm.set_shader_parameter(&"drag", DRAG)
		sm.set_shader_parameter(&"sink", SINK)
		sm.set_shader_parameter(&"linger", LINGER)
		sm.set_shader_parameter(&"fade", FADE)
		sm.set_shader_parameter(&"fx_clock", clock)
		_mats[m] = sm
	_spray_mat = ShaderMaterial.new()
	_spray_mat.shader = SPRAY_SHADER

	_spray_mat.render_priority = 1
	_spray_mat.set_shader_parameter(&"water_y", WaterNet.WATER_Y)
	_spray_mat.set_shader_parameter(&"fx_clock", clock)
	var quad: = QuadMesh.new()
	quad.size = Vector2.ONE
	_pmm = MultiMesh.new()
	_pmm.transform_format = MultiMesh.TRANSFORM_3D
	_pmm.use_colors = true
	_pmm.use_custom_data = true
	_pmm.mesh = quad
	_pmm.instance_count = PN
	_pbuf.resize(PN * PSTRIDE)
	_pbuf.fill(0.0)
	_pmm.buffer = _pbuf
	var box: = AABB(Vector3(-2000.0, -60.0, -2000.0), Vector3(4000.0, 200.0, 4000.0))
	_pmm.custom_aabb = box
	_pmi = MultiMeshInstance3D.new()
	_pmi.name = "Spray"
	_pmi.multimesh = _pmm
	_pmi.material_override = _spray_mat
	_pmi.custom_aabb = box
	_pmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_pmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_pmi.visible = false
	add_child(_pmi)





func warm(b: Bridge) -> void :
	_ensure(b)
	for shape in [Shape.ROCK, Shape.BLOCK, Shape.SHARD, Shape.BAR]:
		_mesh(shape)





static func of_map(game) -> BridgeBreakFX:
	if game == null:
		return null
	var a = game.get("arena")
	if a == null or not is_instance_valid(a):
		return null
	var fx: = (a as Node).get_node_or_null(^"BridgeBreakFX") as BridgeBreakFX
	if fx != null and fx._game == null:
		fx._game = game
	return fx





func splash(at: Vector3, s: float, after: = 0.0) -> void :
	if _pmm == null:
		return
	_due_at(after, "splash", [Vector3(at.x, WaterNet.WATER_Y, at.z), s])
	splashes += 1
	set_process(true)



func busy() -> bool:
	return not _clouds.is_empty() or not _due.is_empty() or not _movers.is_empty()\
	or clock < _plive


func live_clouds() -> int:
	return _clouds.size()


func summary() -> String:
	return "bridge fx: %d pieces, %d splashes, %d quads, %d plumes, %d swung; live %d clouds, %d due, %d movers"\
	%[pieces, splashes, quads, plumes, movers_made, _clouds.size(), _due.size(), _movers.size()]






func _mesh(shape: int) -> ArrayMesh:
	if _meshes.has(shape):
		return _meshes[shape]
	var rng: = RandomNumberGenerator.new()
	rng.seed = 7919 + shape * 101
	var tris: = PackedVector3Array()
	match shape:
		Shape.ROCK:
			tris = _rock(rng)
		Shape.BLOCK:
			tris = _block(rng, 0.13)
		Shape.SHARD:
			tris = _shard(rng)
		_:
			tris = _block(rng, 0.0)
	var m: = _tri_mesh(tris)
	_meshes[shape] = m
	return m


static func _rock(rng: RandomNumberGenerator) -> PackedVector3Array:
	var t: = (1.0 + sqrt(5.0)) * 0.5
	var v: Array[Vector3] = [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, - t, 0), 
		Vector3(1, - t, 0), Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, - t), 
		Vector3(0, 1, - t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3( - t, 0, -1), 
		Vector3( - t, 0, 1)]
	for i in v.size():
		v[i] = v[i].normalized() * 0.5 * rng.randf_range(0.74, 1.0)
	var faces: = [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], 
		[5, 11, 4], [11, 10, 2], [10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], 
		[3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11], [6, 2, 10], [8, 6, 7], [9, 8, 1]]
	var out: = PackedVector3Array()
	for fc: Array in faces:
		out.append_array([v[fc[0]], v[fc[1]], v[fc[2]]])
	return out


static func _block(rng: RandomNumberGenerator, jitter: float) -> PackedVector3Array:
	var c: Array[Vector3] = []
	for i in 8:
		var p: = Vector3(-0.5 if i & 1 == 0 else 0.5, -0.5 if i & 2 == 0 else 0.5, 
			-0.5 if i & 4 == 0 else 0.5)
		c.append(p + Vector3(rng.randf_range( - jitter, jitter), rng.randf_range( - jitter, jitter), 
			rng.randf_range( - jitter, jitter)))
	var quads_i: = [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], 
		[1, 5, 7, 3]]
	var out: = PackedVector3Array()
	for q: Array in quads_i:
		out.append_array([c[q[0]], c[q[1]], c[q[2]], c[q[0]], c[q[2]], c[q[3]]])
	return out


static func _shard(rng: RandomNumberGenerator) -> PackedVector3Array:
	var rim: Array[Vector2] = []
	var n: = 7
	for i in n:
		var a: = TAU * (float(i) + rng.randf_range(-0.25, 0.25)) / float(n)
		var r: = 0.5 * rng.randf_range(0.7, 1.0)
		rim.append(Vector2(cos(a), sin(a)) * r)
	var out: = PackedVector3Array()
	for i in range(1, n - 1):
		out.append_array([Vector3(rim[0].x, 0.5, rim[0].y), Vector3(rim[i].x, 0.5, rim[i].y), 
			Vector3(rim[i + 1].x, 0.5, rim[i + 1].y)])
		out.append_array([Vector3(rim[0].x, -0.5, rim[0].y), Vector3(rim[i + 1].x, -0.5, rim[i + 1].y), 
			Vector3(rim[i].x, -0.5, rim[i].y)])
	for i in n:
		var j: = (i + 1) % n
		var a: = Vector3(rim[i].x, -0.5, rim[i].y)
		var b2: = Vector3(rim[j].x, -0.5, rim[j].y)
		var c: = Vector3(rim[j].x, 0.5, rim[j].y)
		var d: = Vector3(rim[i].x, 0.5, rim[i].y)
		out.append_array([a, b2, c, a, c, d])
	return out





static func _tri_mesh(tris: PackedVector3Array) -> ArrayMesh:
	var v: = PackedVector3Array()
	var nrm: = PackedVector3Array()
	var i: = 0
	while i + 2 < tris.size():
		var a: = tris[i]
		var b: = tris[i + 1]
		var c: = tris[i + 2]
		i += 3
		var rh: = (b - a).cross(c - a)
		if rh.length_squared() < 1e-12:
			continue
		var outward: = rh.normalized()
		if outward.dot((a + b + c) / 3.0) < 0.0:
			outward = - outward
		if rh.dot(outward) > 0.0:
			v.append_array([a, c, b])
		else:
			v.append_array([a, b, c])
		nrm.append_array([outward, outward, outward])
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = nrm
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m
