class_name FarmPlan
extends RefCounted


































const EAST_COUNTRY: = preload("res://scripts/world/east_country.gd")




enum Kind{NONE, PLOUGH, STUBBLE, FALLOW, SHOOTS, SUNFLOWER, SCORCH, HEDGE}


class Line:
	var pts: = PackedVector2Array()

	var arc: = PackedFloat32Array()
	var length: = 0.0

	var width: = 16.0
	var primary: = true

	var index: = 0

	var cross: = -1



	var gaps: Array[Vector2] = []

	var belt: = -1


class Field:
	var kind: = 3

	var angle: = 0.0

	var tint: = 0.5




	var sub_x: = PackedFloat32Array()
	var sub_axis: = 0
	var sub_slant: = 0.0
	var sub_mid: = 0.0
	var subs: Array = []



const EDGE: = 6.0

const STEP: = 6.0

const LUT_STEP: = 2.0

const KNOT: = 95.0







const PRIMARY_SPACING: = Vector2(200.0, 300.0)
const CROSS_SPACING: = Vector2(260.0, 440.0)


const PRIMARY_WIDTH: = Vector2(14.0, 21.0)
const CROSS_WIDTH: = Vector2(10.0, 15.0)


const BEND: = 6.5
const SLANT: = 0.018
const CROSS_SLANT: = 0.06


const CROSS_SKIP: = 0.16


const ROAD_W: = 4.4
const ROAD_GAP: = 3.0
const ROAD_SEG: = 30.0

const ROAD_REACH: = 9.5

const FIELD_MARGIN: = 1.8

const GAP_RUN: = Vector2(170.0, 380.0)
const GAP_W: = Vector2(9.0, 16.0)



const FIELD_TEXEL: = 5.0

const EDGE_RANGE: = 63.75









const EDGE_BIAS: = 16.0

static var old_field_edge: bool = UserArgs.args.has("--oldfieldedge")\
or UserArgs.args.has("--oldtracks")

static var old_row_filter: bool = UserArgs.args.has("--oldrowfilter")



static func enc_edge(e: float) -> int:
	if old_field_edge:
		return clampi(int(clampf(e, 0.0, EDGE_RANGE) * 4.0), 0, 255)
	return clampi(int(roundf((e + EDGE_BIAS) * 4.0)), 0, 255)



static func dec_edge(b: int) -> float:
	return float(b) * 0.25 - (0.0 if old_field_edge else EDGE_BIAS)




static func kind_of(bytes: PackedByteArray, i: int) -> int:
	if old_field_edge or int(bytes[i + 3]) >= int(EDGE_BIAS * 4.0):
		return int(bytes[i])
	return Kind.NONE




static func unsigned_copy(bytes: PackedByteArray) -> PackedByteArray:
	if old_field_edge:
		return bytes
	var out: = bytes.duplicate()
	var floor_b: = int(EDGE_BIAS * 4.0)
	for i in range(0, out.size(), 4):
		var a: = int(out[i + 3])
		if a < floor_b:
			out[i] = Kind.NONE
			out[i + 3] = 0
		elif int(out[i]) == Kind.HEDGE:
			out[i + 3] = 0
		else:
			out[i + 3] = a - floor_b
	return out



const KIND_ODDS: = {
	MatchConfig.Style.DESERT: [[Kind.PLOUGH, 0.34], [Kind.STUBBLE, 0.26], 
		[Kind.FALLOW, 0.3], [Kind.SUNFLOWER, 0.1]], 
	MatchConfig.Style.GRASS: [[Kind.PLOUGH, 0.27], [Kind.STUBBLE, 0.2], 
		[Kind.SHOOTS, 0.19], [Kind.FALLOW, 0.22], [Kind.SUNFLOWER, 0.12]], 
	MatchConfig.Style.SNOW: [[Kind.PLOUGH, 0.3], [Kind.STUBBLE, 0.26], 
		[Kind.FALLOW, 0.26], [Kind.SUNFLOWER, 0.18]], 
}

var half: = 736.0
var style: = 0

var u: = Vector2(1.0, 0.0)
var n: = Vector2(0.0, 1.0)
var angle: = 0.0

var lines: Array[Line] = []

var roads: Array = []

var junctions: Array[Vector2] = []

var squares: Array[Vector3] = []



var map_px: = 0
var map_bytes: = PackedByteArray()
var texture: ImageTexture = null

var _rng: = RandomNumberGenerator.new()

var _ext: = 0.0

var _p_off: = PackedFloat32Array()
var _p_w: = PackedFloat32Array()
var _p_lut: Array[PackedFloat32Array] = []


var _c_at: Array[PackedFloat32Array] = []
var _c_w: Array[PackedFloat32Array] = []
var _c_lut: Array = []

var _fields: Array = []

var _edge: = 0.0
var _band: = 0.0

var scars: WarScars = null



var no_textures: = false




static var campaign_angle: = INF



static var campaign_seed: = 0
static var campaign_next_origin: = Vector2.INF




static var campaign_warp: FieldWarp = null

var warp: FieldWarp = null
var origin: = Vector2.INF




var belts_wanted: = {}


var layout_only: = false





static var campaign_next_runs: Array = []
var _front: = false


var _em: = EDGE
var _org_s: = 0.0
var _org_t: = 0.0


var _p_g: = PackedInt32Array()
var _c_g: Array[PackedInt32Array] = []
var _c_below: = PackedInt32Array()


const F_PRIMARY: = 250.0
const F_PRIMARY_JIT: = 45.0
const F_CROSS: = 350.0
const F_CROSS_JIT: = 85.0
const F_GAP: = 275.0
const F_GAP_JIT: = 95.0

var works: FrontWorks = null







static var campaign_nature: FrontNature = null

var nature: FrontNature = null


var extra_runs: Array = []


var woods: Array = []


var front_roads: Array[PackedVector2Array] = []

var _org: = Vector2.ZERO



var _road_gaps: = {}




var _free_segs: Array = []


var _line_of: = {}


const LONG_GAP: = 26.0

const WOOD_MARGIN: = 3.0

const ROAD_GAP_PAD: = 2.6







const TRACK_CUT: = 0.4
const TRACK_FULL: = 0.65






const BALK: = 2.6
const BALK_GAIN: = 4.0

const SHARE_STEP: = 5.0
static var old_tracks: = UserArgs.args.has("--oldtracks")

var _track_w: = ROAD_W



var _shares: = {}

const FRONT_LINK: = 300


func generate(map_seed: int, map_half: float, style_v: int) -> void :
	half = map_half
	style = style_v












	_front = campaign_angle != INF
	_em = 0.5 if _front else EDGE
	if _front:
		_rng.seed = map_seed ^ 64035
		nature = campaign_nature
		angle = campaign_angle
		u = Vector2(cos(angle), sin(angle))
		n = Vector2( - u.y, u.x)
		warp = campaign_warp
		_ext = half * (absf(u.x) + absf(u.y)) + 12.0 + (warp.reach * 1.05 if warp != null else 0.0)
		var org: = origin if origin != Vector2.INF else campaign_next_origin
		if org == Vector2.INF:
			org = Vector2.ZERO
		_org = org
		_org_s = org.dot(n)
		_org_t = org.dot(u)
		lines.clear()
		roads.clear()
		junctions.clear()
		squares.clear()
		_road_gaps.clear()
		_free_segs.clear()
		_line_of.clear()
		_shares.clear()
		woods.clear()
		front_roads.clear()
		_lay_primaries_front()
		_lay_crosses_front()
		_sow_fields_front()
		_build_lines()
		_lay_tracks()


		if nature != null:
			_lay_front_roads()
			woods = nature.woods_near(Rect2(_org - Vector2(half, half), Vector2(half, half) * 2.0))
		for ln in lines:
			if ln.primary and ln.index < _p_g.size() and belts_wanted.has(_p_g[ln.index]):
				ln.belt = int(belts_wanted[_p_g[ln.index]])
	for attempt in (0 if _front else 16):
		_rng.seed = (map_seed ^ 64035) + attempt * 7919
		angle = deg_to_rad(_rng.randf_range(-22.0, 22.0))
		u = Vector2(cos(angle), sin(angle))
		n = Vector2( - u.y, u.x)
		_ext = half * (absf(u.x) + absf(u.y)) + 12.0
		lines.clear()
		roads.clear()
		junctions.clear()
		squares.clear()
		_lay_primaries()
		_lay_crosses()
		_sow_fields()
		_build_lines()
		_lay_tracks()
		_pick_belts()
		if half >= MatchConfig.FARM_HALF or _belts_ok():
			break
	_pick_squares()


	works = FrontWorks.new()
	works.generate(self, map_seed)
	if _front and origin == Vector2.INF and not campaign_next_runs.is_empty():
		works.runs.append_array(campaign_next_runs)
	if _front and not extra_runs.is_empty():
		works.runs.append_array(extra_runs)
	if _front and ( not extra_runs.is_empty() or (origin == Vector2.INF and not campaign_next_runs.is_empty())):
		works.took_runs()
	if layout_only:
		return
	_bake_map()


	scars = WarScars.new()
	scars.no_textures = no_textures

	scars.seeded = not _front
	scars.generate(self, map_seed, 1.0)




func _lay_primaries() -> void :
	_p_off = PackedFloat32Array()
	_p_w = PackedFloat32Array()
	_p_lut.clear()
	var s: = - _ext + _rng.randf_range(0.35, 0.8) * PRIMARY_SPACING.x
	while s < _ext - 40.0:
		_p_off.append(s)
		_p_w.append(_rng.randf_range(PRIMARY_WIDTH.x, PRIMARY_WIDTH.y) * (DesertMap.LINE_K if DesertMap.on else 1.0))
		_p_lut.append(_bend_lut(_rng.randf_range( - SLANT, SLANT), BEND, 0.0))
		s += _rng.randf_range(PRIMARY_SPACING.x, PRIMARY_SPACING.y)


func _lay_crosses() -> void :
	_c_at.clear()
	_c_w.clear()
	_c_lut.clear()
	for k in _p_off.size() + 1:
		var lo: float = _p_off[k - 1] if k > 0 else - _ext
		var hi: float = _p_off[k] if k < _p_off.size() else _ext
		var mid: = (lo + hi) * 0.5
		var at: = PackedFloat32Array()
		var ws: = PackedFloat32Array()
		var luts: Array = []
		var t: = - _ext + _rng.randf_range(0.2, 1.0) * CROSS_SPACING.x
		while t < _ext - 40.0:
			if _rng.randf() >= CROSS_SKIP:
				at.append(t)
				ws.append(_rng.randf_range(CROSS_WIDTH.x, CROSS_WIDTH.y) * (DesertMap.LINE_K if DesertMap.on else 1.0))


				luts.append(_bend_lut(_rng.randf_range( - CROSS_SLANT, CROSS_SLANT), 
					BEND * 0.7, mid))
			t += _rng.randf_range(CROSS_SPACING.x, CROSS_SPACING.y)
		_c_at.append(at)
		_c_w.append(ws)
		_c_lut.append(luts)






static func _fh(a: int, b: = 0, c: = 0, d: = 0, e: = 0) -> float:
	var h: = hash(Vector4i(campaign_seed ^ (a * 73856093), b, c, d ^ (e * 19349663)))
	return float(h & 2147483647) / 2147483647.0







static func grain() -> float:
	return MapGen.grain()



static func _f_prim(k: int) -> float:
	var g: = grain()
	if campaign_warp != null:

		return (float(k) * F_PRIMARY + sin(float(k) * 0.83 + _fh(31) * TAU) * 88.0\
		+ (_fh(1, k) - 0.5) * 2.0 * 34.0) * g
	return (float(k) * F_PRIMARY + (_fh(1, k) - 0.5) * 2.0 * F_PRIMARY_JIT) * g




static func front_primary_near(p: Vector2) -> int:
	var a: = campaign_angle if campaign_angle != INF else 0.0
	var s: = (campaign_warp.inv(p) if campaign_warp != null else p).dot(Vector2( - sin(a), cos(a)))
	var k0: = int(round(s / (F_PRIMARY * grain())))
	var best: = k0
	for k in [k0 - 2, k0 - 1, k0 + 1, k0 + 2]:
		if absf(_f_prim(k) - s) < absf(_f_prim(best) - s):
			best = k
	return best




static func _f_cross(strip: int, j: int) -> float:
	if campaign_warp != null:
		var sp: = _cross_sp(strip)
		return (float(j) + _fh(22, strip)) * sp + (_fh(4, strip, j) - 0.5) * 2.0 * sp * 0.24
	return (float(j) * F_CROSS + (_fh(4, strip, j) - 0.5) * 2.0 * F_CROSS_JIT) * grain()




static func _cross_sp(strip: int) -> float:
	if campaign_warp == null:
		return F_CROSS * grain()
	return lerpf(170.0, 560.0, pow(_fh(21, strip), 1.25)) * grain()


static func _f_skip(strip: int, j: int) -> bool:
	return _fh(5, strip, j) < CROSS_SKIP





func _skip_cross(strip: int, j: int) -> bool:
	if nature == null:
		return _f_skip(strip, j)
	var sm: = (_f_prim(strip) + _f_prim(strip + 1)) * 0.5
	var d: = nature.density_at(_fp(_f_cross(strip, j), sm))
	var sk: Array = nature.dials.get("skip", [0.5, 0.04])
	return _fh(5, strip, j) < lerpf(float(sk[0]), float(sk[1]), smoothstep(0.1, 0.9, d))









func _natural_gaps(ln: Line, gk: int, t0: float, t1: float) -> void :
	var every: = float(nature.dials.get("gap_every", 92.0))
	var gs: Array = nature.dials.get("gap_share", [0.62, 0.1])
	var gl: Array = nature.dials.get("gap_long", [5.0, 1.0])
	var m0: = int(floor((t0 + _org_t) / every)) - 2
	var m1: = int(ceil((t1 + _org_t) / every)) + 2
	var sf: = _f_prim(gk)
	for m in range(m0, m1 + 1):
		var gf: = float(m) * every + (_fh(17, gk, m) - 0.5) * every * 0.6
		var g: = gf - _org_t
		if g < t0 - 60.0 or g > t1 + 60.0:
			continue
		var d: = nature.density_at(_fp(gf, sf))
		if _fh(18, gk, m) >= lerpf(float(gs[0]), float(gs[1]), smoothstep(0.08, 0.95, d)):
			continue
		var gw: = lerpf(GAP_W.x, GAP_W.y, _fh(13, gk, m))\
		* lerpf(float(gl[0]), float(gl[1]), smoothstep(0.05, 0.5, d))
		ln.gaps.append(Vector2(g - gw * 0.5, g + gw * 0.5))




func _natural_cross_gaps(ln: Line, sid: int, gj: int) -> void :
	var gs: Array = nature.dials.get("gap_share", [0.62, 0.1])
	var gl: Array = nature.dials.get("gap_long", [5.0, 1.0])
	var lo: = _f_prim(sid)
	var hi: = _f_prim(sid + 1)
	var tf: = _f_cross(sid, gj)
	for q in 3:
		var f: = 0.2 + 0.3 * float(q) + (_fh(19, sid, gj, q) - 0.5) * 0.16
		var sf: = lerpf(lo, hi, f)
		var d: = nature.density_at(_fp(tf, sf))
		if _fh(20, sid, gj, q) >= lerpf(float(gs[0]), float(gs[1]), smoothstep(0.08, 0.95, d)):
			continue
		var gw: = lerpf(GAP_W.x, GAP_W.y, _fh(16, sid, gj, q))\
		* lerpf(float(gl[0]), float(gl[1]), smoothstep(0.05, 0.5, d))
		var g: = sf - _org_s
		ln.gaps.append(Vector2(g - gw * 0.5, g + gw * 0.5))






func _f_bend(kind: int, x: int, y: int, amp: float, slant: float, mid: float, 
		org: float) -> PackedFloat32Array:
	var i0: = int(floor((org - _ext) / KNOT)) - 3
	var i1: = int(ceil((org + _ext) / KNOT)) + 3
	var raw: = PackedFloat32Array()
	for i in range(i0 - 1, i1 + 2):
		raw.append((_fh(3 + kind, x, y, i) * 2.0 - 1.0) * amp)
	var knots: = PackedFloat32Array()
	for i in range(1, raw.size() - 1):
		knots.append(raw[i] * 0.5 + (raw[i - 1] + raw[i + 1]) * 0.25)
	var cnt: = int(ceil(_ext * 2.0 / LUT_STEP)) + 2
	var lut: = PackedFloat32Array()
	lut.resize(cnt)
	for i in cnt:
		var xg: = - _ext + float(i) * LUT_STEP + org
		lut[i] = slant * (xg - mid) + _catmull(knots, xg / KNOT - float(i0))
	return lut


func _lay_primaries_front() -> void :
	_p_off = PackedFloat32Array()
	_p_w = PackedFloat32Array()
	_p_lut.clear()
	_p_g = PackedInt32Array()
	var k0: = int(floor((_org_s - _ext) / (F_PRIMARY * grain()))) - 1
	var k1: = int(ceil((_org_s + _ext) / (F_PRIMARY * grain()))) + 1
	for k in range(k0, k1 + 1):
		var s: = _f_prim(k) - _org_s
		if s < - _ext or s > _ext:
			continue
		_p_off.append(s)
		_p_g.append(k)
		_p_w.append(lerpf(PRIMARY_WIDTH.x, PRIMARY_WIDTH.y, _fh(2, k)) * (DesertMap.LINE_K if DesertMap.on else 1.0))

		_p_lut.append(_f_bend(0, k, 0, BEND, 0.0, 0.0, _org_t))




func _strip(k: int) -> int:
	return (_p_g[0] if not _p_g.is_empty() else 0) - 1 + k


func _lay_crosses_front() -> void :
	_c_at.clear()
	_c_w.clear()
	_c_lut.clear()
	_c_g.clear()
	_c_below = PackedInt32Array()
	for k in _p_off.size() + 1:
		var sid: = _strip(k)
		var mid: = (_f_prim(sid) + _f_prim(sid + 1)) * 0.5
		var sp: = _cross_sp(sid)
		var j0: = int(floor((_org_t - _ext) / sp)) - 2
		var j1: = int(ceil((_org_t + _ext) / sp)) + 2
		var at: = PackedFloat32Array()
		var ws: = PackedFloat32Array()
		var luts: Array = []
		var gj: = PackedInt32Array()
		var below: = j0 - 1
		for j in range(j0, j1 + 1):
			if _skip_cross(sid, j):
				continue
			var tl: = _f_cross(sid, j) - _org_t
			if tl < - _ext:
				below = j
				continue
			if tl > _ext:
				break
			at.append(tl)
			ws.append(lerpf(CROSS_WIDTH.x, CROSS_WIDTH.y, _fh(6, sid, j)) * (DesertMap.LINE_K if DesertMap.on else 1.0))
			luts.append(_f_bend(1, sid, j, BEND * 0.7, (_fh(7, sid, j) * 2.0 - 1.0) * CROSS_SLANT, 
				mid, _org_s))
			gj.append(j)
		_c_at.append(at)
		_c_w.append(ws)
		_c_lut.append(luts)
		_c_g.append(gj)
		_c_below.append(below)




func _sow_fields_front() -> void :
	_fields.clear()
	var odds: Array = Autumn.KIND_ODDS if warp != null\
	else KIND_ODDS.get(style, KIND_ODDS[MatchConfig.Style.GRASS])


	if warp != null and EAST_COUNTRY.country() and not Autumn.on:
		odds = EAST_COUNTRY.ODDS

	if DesertMap.on:
		odds = DesertMap.field_odds()
	var total: = 0.0
	for e in odds:
		total += float(e[1])
	for k in _c_at.size():
		var sid: = _strip(k)
		var row: Array = []
		for c in _c_at[k].size() + 1:
			var id: int = _c_below[k] if c == 0 else _c_g[k][c - 1]
			var f: = Field.new()
			var r: = _fh(8, sid, id) * total
			f.kind = int(odds[odds.size() - 1][0])
			for e in odds:
				r -= float(e[1])
				if r <= 0.0:
					f.kind = int(e[0])
					break
			var along: = _fh(9, sid, id) < 0.64
			f.angle = angle + (0.0 if along else PI * 0.5) + (_fh(10, sid, id) - 0.5) * 0.1
			f.tint = _fh(11, sid, id)
			if warp != null:
				_sow_patches(f, sid, id, odds, total)
			row.append(f)
		_fields.append(row)






const PATCH_SHARE: = 0.78


const SUB_BALK: = 3.6
const SUB_GAIN: = 3.0


func _sow_patches(f: Field, sid: int, id: int, odds: Array, total: float) -> void :
	if _fh(32, sid, id) > PATCH_SHARE:
		return
	var t0: = _f_cross(sid, id)
	var t1: = _f_cross(sid, id + 1)
	var s0: = _f_prim(sid)
	var s1: = _f_prim(sid + 1)
	var lt: = t1 - t0
	var ls: = s1 - s0

	var cut_t: = lt >= ls
	var narrow: = _fh(33, sid, id) < 0.34
	if narrow:
		cut_t = not cut_t
	var a: = t0 if cut_t else s0
	var b: = t1 if cut_t else s1
	var span: = b - a
	var parts: = 2 + int(_fh(34, sid, id) * 3.0) if not narrow else 3 + int(_fh(34, sid, id) * 4.0)

	parts = mini(parts, int(span / 26.0))
	if parts < 2:
		return
	f.sub_axis = 0 if cut_t else 1
	f.sub_slant = (_fh(35, sid, id) - 0.5) * 0.16
	f.sub_mid = (s0 + s1) * 0.5 if cut_t else (t0 + t1) * 0.5
	var at: = a
	for q in parts:

		var patch: = Field.new()
		var r: = _fh(36, sid, id, q) * total
		patch.kind = int(odds[odds.size() - 1][0])
		for e in odds:
			r -= float(e[1])
			if r <= 0.0:
				patch.kind = int(e[0])
				break

		if _fh(37, sid, id, q) < 0.4:
			patch.kind = f.kind

		var along_t: = not cut_t if span / float(parts) < (s1 - s0 if cut_t else t1 - t0) else cut_t
		patch.angle = angle + (0.0 if along_t else PI * 0.5) + (_fh(38, sid, id, q) - 0.5) * 0.12
		patch.tint = _fh(39, sid, id, q)
		f.subs.append(patch)
		if q < parts - 1:
			at += span / float(parts) * lerpf(0.62, 1.38, _fh(40, sid, id, q))
			f.sub_x.append(minf(at, b - 20.0))




func _sub_of(f: Field, t: float, s: float) -> Field:
	var ax: = (t + _org_t) if f.sub_axis == 0 else (s + _org_s)
	var ot: = (s + _org_s) if f.sub_axis == 0 else (t + _org_t)
	ax += f.sub_slant * (ot - f.sub_mid)
	var i: = f.sub_x.bsearch(ax)
	var d: = INF
	if i > 0:
		d = ax - f.sub_x[i - 1]
	if i < f.sub_x.size():
		d = minf(d, f.sub_x[i] - ax)
	_edge = minf(_edge, (d - SUB_BALK) * SUB_GAIN)
	return f.subs[i]


func _sow_fields() -> void :
	_fields.clear()
	var odds: Array = KIND_ODDS.get(style, KIND_ODDS[MatchConfig.Style.GRASS])
	for k in _c_at.size():
		var row: Array = []
		for _j in _c_at[k].size() + 1:
			var f: = Field.new()
			f.kind = _pick_kind(odds)



			var along: = _rng.randf() < 0.64
			f.angle = angle + (0.0 if along else PI * 0.5)\
			+ _rng.randf_range(-0.05, 0.05)
			f.tint = _rng.randf()
			row.append(f)
		_fields.append(row)


func _pick_kind(odds: Array) -> int:
	var total: = 0.0
	for e in odds:
		total += float(e[1])
	var r: = _rng.randf() * total
	for e in odds:
		r -= float(e[1])
		if r <= 0.0:
			return int(e[0])
	return int(odds[odds.size() - 1][0])




func _pt(t: float, s: float) -> Vector2:
	if warp == null:
		return u * t + n * s
	return warp.f(u * (t + _org_t) + n * (s + _org_s)) - _org



func _ts(p: Vector2) -> Vector2:
	if warp == null:
		return Vector2(p.dot(u), p.dot(n))
	var q: = warp.inv(p + _org)
	return Vector2(q.dot(u) - _org_t, q.dot(n) - _org_s)



func _fp(t: float, s: float) -> Vector2:
	var q: = u * t + n * s
	return q if warp == null else warp.f(q)



func _prim_s(k: int, t: float) -> float:
	return _p_off[k] + _lut(_p_lut[k], t)



func _cross_t(k: int, j: int, s: float) -> float:
	var lut: PackedFloat32Array = _c_lut[k][j]
	return _c_at[k][j] + _lut(lut, s)






func _bend_lut(slant: float, amp: float, origin: float) -> PackedFloat32Array:
	var nk: = int(ceil(_ext * 2.0 / KNOT)) + 4
	var raw: = PackedFloat32Array()
	raw.resize(nk)
	for i in nk:
		raw[i] = _rng.randf_range( - amp, amp)
	var knots: = raw.duplicate()
	for i in range(1, nk - 1):
		knots[i] = raw[i] * 0.5 + (raw[i - 1] + raw[i + 1]) * 0.25
	var cnt: = int(ceil(_ext * 2.0 / LUT_STEP)) + 2
	var lut: = PackedFloat32Array()
	lut.resize(cnt)
	for i in cnt:
		var x: = - _ext + float(i) * LUT_STEP
		lut[i] = slant * (x - origin) + _catmull(knots, (x + _ext) / KNOT)
	return lut


static func _catmull(k: PackedFloat32Array, f: float) -> float:
	var i: = int(floor(f))
	var a: = f - float(i)
	var m: = k.size() - 1
	var p0: = k[clampi(i - 1, 0, m)]
	var p1: = k[clampi(i, 0, m)]
	var p2: = k[clampi(i + 1, 0, m)]
	var p3: = k[clampi(i + 2, 0, m)]
	return 0.5 * ((2.0 * p1) + (p2 - p0) * a
		+ (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * a * a
		+ (3.0 * p1 - p0 - 3.0 * p2 + p3) * a * a * a)


func _lut(lut: PackedFloat32Array, x: float) -> float:
	var f: = (x + _ext) / LUT_STEP
	var i: = clampi(int(f), 0, lut.size() - 2)
	var a: = clampf(f - float(i), 0.0, 1.0)
	return lut[i] + (lut[i + 1] - lut[i]) * a






func _cross_end(k: int, j: int, lower: bool, inset: float) -> float:
	var p: = k - 1 if lower else k
	if p < 0:
		return - _ext
	if p >= _p_off.size():
		return _ext
	var s: = _p_off[p]
	for _i in 4:
		var t: = _cross_t(k, j, s)
		s = _prim_s(p, t) + (inset if lower else - inset)
	return s


func _inside(p: Vector2, margin: float) -> bool:
	return absf(p.x) <= half - margin and absf(p.y) <= half - margin





var _split_runs: = false



func _line_keep(_p: Vector2) -> bool:
	return true


func _build_lines() -> void :
	for k in _p_off.size():
		var t: = - _ext
		var run: = PackedVector2Array()
		var best: = PackedVector2Array()
		var runs: Array[PackedVector2Array] = []
		while t <= _ext:
			var p: = _pt(t, _prim_s(k, t))
			if _inside(p, _em) and ( not _split_runs or _line_keep(p)):
				run.append(p)
			elif not run.is_empty():
				if _split_runs:
					runs.append(run)
				elif run.size() > best.size():
					best = run
				run = PackedVector2Array()
			t += STEP
		if _split_runs:
			if not run.is_empty():
				runs.append(run)
		else:
			if run.size() > best.size():
				best = run
			runs.append(best)
		for pts in runs:
			if pts.size() < 4:
				continue
			var ln: = Line.new()
			ln.primary = true
			ln.index = k
			ln.width = _p_w[k]
			ln.pts = pts
			_measure(ln)
			var t0: = _ts(pts[0]).x
			var t1: = _ts(pts[pts.size() - 1]).x
			if _front:
				var gk: = _p_g[k]
				if nature != null:

					_natural_gaps(ln, gk, t0, t1)
					_line_of[Vector3i(0, k, 0)] = ln
				else:

					var m0: = int(floor((t0 + _org_t) / F_GAP)) - 1
					var m1: = int(ceil((t1 + _org_t) / F_GAP)) + 1
					for m in range(m0, m1 + 1):
						var g: = float(m) * F_GAP + (_fh(12, gk, m) - 0.5) * 2.0 * F_GAP_JIT - _org_t
						if g < t0 or g > t1:
							continue
						var gw: = lerpf(GAP_W.x, GAP_W.y, _fh(13, gk, m))
						ln.gaps.append(Vector2(g - gw * 0.5, g + gw * 0.5))
				lines.append(ln)
				continue
			var g: = t0 + _rng.randf_range(0.3, 1.0) * GAP_RUN.x
			while g < t1 - 20.0:
				var gw: = _rng.randf_range(GAP_W.x, GAP_W.y)
				ln.gaps.append(Vector2(g - gw * 0.5, g + gw * 0.5))
				g += _rng.randf_range(GAP_RUN.x, GAP_RUN.y)
			lines.append(ln)

	for k in _c_at.size():
		for j in _c_at[k].size():
			var ln: = Line.new()
			ln.primary = false
			ln.index = k
			ln.cross = j
			ln.width = _c_w[k][j]


			var s0: = _cross_end(k, j, true, _track_off_p(k - 1) + ROAD_W)
			var s1: = _cross_end(k, j, false, _track_off_p(k) + ROAD_W)
			if s1 - s0 < 30.0:
				continue
			var pts: = PackedVector2Array()
			var s: = s0
			if _split_runs:

				var run: = PackedVector2Array()
				while s <= s1:
					var p: = _pt(_cross_t(k, j, s), s)
					if _inside(p, _em) and _line_keep(p):
						run.append(p)
					else:
						if run.size() > pts.size():
							pts = run
						run = PackedVector2Array()
					s += STEP
				if run.size() > pts.size():
					pts = run
			else:
				while s <= s1:
					var p: = _pt(_cross_t(k, j, s), s)
					if _inside(p, _em):
						pts.append(p)
					s += STEP
			if pts.size() < 4:
				continue
			ln.pts = pts
			_measure(ln)
			if _front and nature != null:
				_natural_cross_gaps(ln, _strip(k), _c_g[k][j])
				_line_of[Vector3i(1, k, j)] = ln
				lines.append(ln)
				continue
			if _front:


				var sid: = _strip(k)
				var gj: = _c_g[k][j]
				if _fh(14, sid, gj) < 0.55:
					var gs: = lerpf(_f_prim(sid), _f_prim(sid + 1), 0.25 + 0.5 * _fh(15, sid, gj)) - _org_s
					var gw: = lerpf(GAP_W.x, GAP_W.y, _fh(16, sid, gj))
					ln.gaps.append(Vector2(gs - gw * 0.5, gs + gw * 0.5))
			elif _rng.randf() < 0.55:
				var gs: = lerpf(s0, s1, _rng.randf_range(0.25, 0.75))
				var gw: = _rng.randf_range(GAP_W.x, GAP_W.y)
				ln.gaps.append(Vector2(gs - gw * 0.5, gs + gw * 0.5))
			lines.append(ln)


func _measure(ln: Line) -> void :
	var arc: = PackedFloat32Array()
	arc.resize(ln.pts.size())
	var d: = 0.0
	arc[0] = 0.0
	for i in range(1, ln.pts.size()):
		d += ln.pts[i].distance_to(ln.pts[i - 1])
		arc[i] = d
	ln.arc = arc
	ln.length = d



func _track_off_p(k: int) -> float:
	if k < 0 or k >= _p_off.size():
		return 0.0
	return _p_w[k] * 0.5 + ROAD_GAP + ROAD_W * 0.5


func _track_off_c(k: int, j: int) -> float:
	return _c_w[k][j] * 0.5 + ROAD_GAP + ROAD_W * 0.5




func _road(a: Vector2, b: Vector2) -> void :
	if a.distance_to(b) < 0.5:
		return
	var r: = TownPlan.Road.new(a, b, _track_w, false, -1, TownPlan.Road.Kind.PATH)
	r.reach = ROAD_REACH
	roads.append(r)




func _track(points: PackedVector2Array) -> void :
	var prev: = Vector2.INF
	for p in points:
		if not _inside(p, _em):
			prev = Vector2.INF
			continue
		if prev != Vector2.INF:
			_road(prev, p)
		prev = p


func _lay_tracks() -> void :
	for ln in lines:
		if ln.primary:
			var k: = ln.index
			var off: = _track_off_p(k)
			var t0: = _ts(ln.pts[0]).x - 12.0
			var t1: = _ts(ln.pts[ln.pts.size() - 1]).x + 12.0
			for side: float in _track_sides(ln):
				var pts: = PackedVector2Array()
				var xs: = PackedFloat32Array()
				var t: = t0
				while t < t1:
					pts.append(_pt(t, _prim_s(k, t) + off * side))
					xs.append(t)
					t += ROAD_SEG
				pts.append(_pt(t1, _prim_s(k, t1) + off * side))
				xs.append(t1)
				_track_along(ln, pts, xs)


			var lo_t: = _ts(ln.pts[0]).x
			var hi_t: = _ts(ln.pts[ln.pts.size() - 1]).x
			for g in ln.gaps:
				var tc: = (g.x + g.y) * 0.5
				if nature != null and (tc < minf(lo_t, hi_t) - 1.0 or tc > maxf(lo_t, hi_t) + 1.0):
					continue
				if not _crossing_kept(ln, g):
					continue
				var sc: = _prim_s(k, tc)
				var a: = _pt(tc, sc - off)
				var b: = _pt(tc, sc + off)
				if _inside(a, _em) and _inside(b, _em):
					_road(a, b)
		else:
			var k: = ln.index
			var j: = ln.cross
			var off: = _track_off_c(k, j)

			var s0: = _cross_end(k, j, true, _track_off_p(k - 1))
			var s1: = _cross_end(k, j, false, _track_off_p(k))
			for side: float in _track_sides(ln):
				var pts: = PackedVector2Array()
				var xs: = PackedFloat32Array()
				var s: = s0
				while s < s1:
					pts.append(_pt(_cross_t(k, j, s) + off * side, s))
					xs.append(s)
					s += ROAD_SEG
				var end: = _pt(_cross_t(k, j, s1) + off * side, s1)
				pts.append(end)
				xs.append(s1)
				_track_along(ln, pts, xs)
				var start: = pts[0]
				if k > 0 and _inside(start, _em):
					junctions.append(start)
				if k < _p_off.size() and _inside(end, _em):
					junctions.append(end)
			var lo_s: = _ts(ln.pts[0]).y
			var hi_s: = _ts(ln.pts[ln.pts.size() - 1]).y
			for g in ln.gaps:
				var sc: = (g.x + g.y) * 0.5
				if nature != null and (sc < minf(lo_s, hi_s) - 1.0 or sc > maxf(lo_s, hi_s) + 1.0):
					continue
				if not _crossing_kept(ln, g):
					continue
				var tc: = _cross_t(k, j, sc)
				var a: = _pt(tc - off, sc)
				var b: = _pt(tc + off, sc)
				if _inside(a, _em) and _inside(b, _em):
					_road(a, b)





func _track_sides(ln: Line) -> Array:
	if warp == null:
		return [-1.0, 1.0]
	var r: = _fh(41, _p_g[ln.index] if ln.primary else _strip(ln.index), 0 if ln.primary else _c_g[ln.index][ln.cross])
	if r < 0.2:
		return []
	if r < 0.4:
		return [-1.0, 1.0]
	return [-1.0] if r < 0.7 else [1.0]







func _track_along(ln: Line, pts: PackedVector2Array, xs: PackedFloat32Array) -> void :
	if nature == null or old_tracks:
		_track(pts)
		return
	var run: = PackedVector2Array()
	var run_w: = -1.0
	for i in pts.size() - 1:
		var a: = pts[i]
		var b: = pts[i + 1]
		var xa: = xs[i]
		var xb: = xs[i + 1]
		var sa: = line_share(ln, xa)
		var sb: = line_share(ln, xb)
		var pieces: = 1
		if minf(sa, sb) < TRACK_FULL:
			pieces = maxi(1, int(ceil(a.distance_to(b) / 8.0)))
		for q in pieces:
			var f0: = float(q) / float(pieces)
			var f1: = float(q + 1) / float(pieces)
			var sm: = sa if pieces == 1 else line_share(ln, lerpf(xa, xb, (f0 + f1) * 0.5))
			var w: = -1.0
			if sm >= TRACK_CUT:
				w = ROAD_W * lerpf(0.5, 1.0, smoothstep(TRACK_CUT, TRACK_FULL, sm))
				w = snappedf(w, 0.2)
			if w != run_w and run.size() >= 2:
				_track_w = run_w
				_track(run)
			if w != run_w:
				run = PackedVector2Array()
				if w > 0.0:
					run.append(a.lerp(b, f0))
			if w > 0.0:
				run.append(a.lerp(b, f1))
			run_w = w
	if run.size() >= 2 and run_w > 0.0:
		_track_w = run_w
		_track(run)
	_track_w = ROAD_W




func _crossing_kept(ln: Line, g: Vector2) -> bool:
	if nature == null or old_tracks:
		return true
	if g.y - g.x > LONG_GAP:
		return false
	return line_share(ln, g.x - 3.0) >= TRACK_CUT and line_share(ln, g.y + 3.0) >= TRACK_CUT









func line_share(ln: Line, x: float, soft: = false) -> float:
	var key: = Vector3i(0, ln.index, 0) if ln.primary else Vector3i(1, ln.index, ln.cross)
	var tab: Array = _shares.get(key, [])
	if tab.is_empty():
		tab = _share_table(ln)
		_shares[key] = tab
	var x0: float = tab[0]
	var v: PackedFloat32Array = tab[1]
	var f: = (x - x0) / SHARE_STEP
	var i: = clampi(int(floor(f)), 0, v.size() - 2)
	var a: = clampf(f - float(i), 0.0, 1.0)
	var sh: = lerpf(v[i], v[i + 1], a)
	for g in ln.gaps:
		if g.y - g.x > LONG_GAP and x > g.x + 3.0 and x < g.y - 3.0:
			if not soft:
				return 0.0
			sh *= 1.0 - smoothstep(3.0, 3.0 + GAP_RAMP, minf(x - g.x, g.y - x))
	return sh


const GAP_RAMP: = 12.0


func _share_table(ln: Line) -> Array:
	var lo: = - _ext - 20.0
	var hi: = _ext + 20.0
	var cnt: = int(ceil((hi - lo) / SHARE_STEP)) + 2
	var v: = PackedFloat32Array()
	v.resize(cnt)
	for i in cnt:
		var x: = lo + float(i) * SHARE_STEP
		var c: = _pt(x, _prim_s(ln.index, x)) if ln.primary\
		else _pt(_cross_t(ln.index, ln.cross, x), x)
		v[i] = nature.keep_share(nature.density_at(c + _org))
	return [lo, v]




func _any_fizzle() -> bool:
	if nature == null or old_tracks:
		return false
	for ln in lines:
		for g in ln.gaps:
			if g.y - g.x > LONG_GAP:
				return true
		var key: = Vector3i(0, ln.index, 0) if ln.primary else Vector3i(1, ln.index, ln.cross)
		var tab: Array = _shares.get(key, [])
		if tab.is_empty():
			tab = _share_table(ln)
			_shares[key] = tab
		for v in (tab[1] as PackedFloat32Array):
			if v < TRACK_CUT:
				return true
	return false




func _fizzled_at(p: Vector2) -> Line:
	var ln: = _band_line_at(p)
	if ln == null:
		return null
	var q: = _ts(p)
	var x: = q.x if ln.primary else q.y
	return ln if line_share(ln, x) < TRACK_CUT else null








func _lay_front_roads() -> void :
	var w: = float(nature.dials.get("road_w", 6.0))
	var box: = Rect2(_org - Vector2(half, half), Vector2(half, half) * 2.0)
	for line in nature.roads_near(box.grow(24.0)):
		var run: = PackedVector2Array()
		var prev: = Vector2.INF
		var prev_in: = false
		for q in line:
			var p: = q - _org
			var inside: = _inside(p, _em)
			if inside:
				if not prev_in and prev != Vector2.INF:
					run.append(_to_edge(p, prev))
				run.append(p)
			elif prev_in:
				run.append(_to_edge(prev, p))
				_take_front_road(run, w)
				run = PackedVector2Array()
			prev = p
			prev_in = inside
		if run.size() >= 2:
			_take_front_road(run, w)
	for pts in front_roads:
		_cut_gaps_along(pts, w, ROAD_GAP_PAD, [])




func _to_edge(inside_p: Vector2, outside_p: Vector2) -> Vector2:
	var a: = inside_p
	var b: = outside_p
	for _i in 16:
		var m: = (a + b) * 0.5
		if _inside(m, _em):
			a = m
		else:
			b = m
	return a


func _take_front_road(run: PackedVector2Array, w: float) -> void :
	if run.size() < 2:
		return
	var link: = FRONT_LINK + front_roads.size()
	front_roads.append(run)
	for i in run.size() - 1:
		if run[i].distance_to(run[i + 1]) < 0.3:
			continue
		var r: = TownPlan.Road.new(run[i], run[i + 1], w, true, link, TownPlan.Road.Kind.HIGHWAY)
		roads.append(r)
		_free_segs.append([run[i], run[i + 1], w * 0.5])



func _line_off(ln: Line, p: Vector2) -> float:
	var q: = _ts(p)
	if ln.primary:
		return q.y - _prim_s(ln.index, q.x)
	return q.x - _cross_t(ln.index, ln.cross, q.y)



func _crossing(ln: Line, a: Vector2, b: Vector2) -> Vector2:
	var fa: = _line_off(ln, a)
	var fb: = _line_off(ln, b)
	if (fa > 0.0) == (fb > 0.0):
		return Vector2.INF
	var p: = a.lerp(b, fa / (fa - fb))
	var x: = _axis_of(ln, p)
	var x0: = _axis_of(ln, ln.pts[0])
	var x1: = _axis_of(ln, ln.pts[ln.pts.size() - 1])
	if x < minf(x0, x1) - 1.0 or x > maxf(x0, x1) + 1.0:
		return Vector2.INF
	return p



func _axis_of(ln: Line, p: Vector2) -> float:
	var q: = _ts(p)
	return q.x if ln.primary else q.y





func _cut_gaps_along(pts: PackedVector2Array, w: float, pad: float, crosses: Array) -> void :
	for i in pts.size() - 1:
		var a: = pts[i]
		var b: = pts[i + 1]
		for ln in lines:
			var hit: = _crossing(ln, a, b)
			if hit == Vector2.INF:
				continue
			var rd: = (b - a).normalized()
			var x: = _axis_of(ln, hit)
			var ld: = u if ln.primary else n
			if warp != null:

				var q: = _ts(hit)
				ld = (_pt(q.x + 4.0, q.y) - _pt(q.x, q.y)).normalized() if ln.primary\
				else (_pt(q.x, q.y + 4.0) - _pt(q.x, q.y)).normalized()
			var sn: = maxf(absf(rd.cross(ld)), 0.35)
			var cs: = absf(rd.dot(ld))
			var span: = (w + pad * 2.0) / sn + ln.width * cs / sn
			var list: Array = _road_gaps.get(ln, [])
			list.append(Vector2(x - span * 0.5, x + span * 0.5))
			_road_gaps[ln] = list
			if ln.primary:
				crosses.append(hit)





func _rasterise_free(m: float) -> PackedFloat32Array:
	var out: = PackedFloat32Array()
	out.resize(map_px * map_px)
	out.fill(1000000.0)
	var inv: = 1.0 / m
	for sg: Array in _free_segs:
		var a: Vector2 = sg[0]
		var b: Vector2 = sg[1]
		var hw: float = sg[2]
		var reach: = hw + 14.0
		var ix0: = clampi(int(floor((minf(a.x, b.x) - reach + half) * inv)), 0, map_px - 1)
		var ix1: = clampi(int(ceil((maxf(a.x, b.x) + reach + half) * inv)), 0, map_px - 1)
		var iz0: = clampi(int(floor((minf(a.y, b.y) - reach + half) * inv)), 0, map_px - 1)
		var iz1: = clampi(int(ceil((maxf(a.y, b.y) + reach + half) * inv)), 0, map_px - 1)
		var ab: = b - a
		var l2: = maxf(ab.length_squared(), 1e-06)
		for iz in range(iz0, iz1 + 1):
			var wz: = - half + (float(iz) + 0.5) * m
			var row: = iz * map_px
			for ix in range(ix0, ix1 + 1):
				var p: = Vector2( - half + (float(ix) + 0.5) * m, wz)
				var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
				var d: = p.distance_to(a + ab * t) - hw
				if d < out[row + ix]:
					out[row + ix] = d
	return out





func _rasterise_lowlands(m: float) -> PackedFloat32Array:
	if nature == null or (nature.get("lowlands") as Array).is_empty()\
	or not bool(preload("res://scripts/world/map_gen_look.gd").lowlands()):
		return PackedFloat32Array()
	var bw: Vector2 = preload("res://scripts/world/map_gen_look.gd").LOWLAND_BAND
	var out: = PackedFloat32Array()
	out.resize(map_px * map_px)
	out.fill(1000000.0)
	var inv: = 1.0 / m
	var box: = Rect2( - half, - half, half * 2.0, half * 2.0).grow(bw.y + 20.0)
	for ll: Array in nature.get("lowlands"):
		var line: PackedVector2Array = ll[0]
		var rank: = int(ll[1])
		var n: = line.size()
		for k in range(1, n):
			var a: Vector2 = line[k - 1] - _org
			var b: Vector2 = line[k] - _org
			if not box.has_point(a) and not box.has_point(b):
				continue
			var f: = float(k) / float(maxi(n - 1, 1))
			var hw: = lerpf(bw.y, bw.x, f) * (1.0 if rank == 0 else (0.75 if rank == 1 else 0.6))
			var reach: = hw + 14.0
			var ix0: = clampi(int(floor((minf(a.x, b.x) - reach + half) * inv)), 0, map_px - 1)
			var ix1: = clampi(int(ceil((maxf(a.x, b.x) + reach + half) * inv)), 0, map_px - 1)
			var iz0: = clampi(int(floor((minf(a.y, b.y) - reach + half) * inv)), 0, map_px - 1)
			var iz1: = clampi(int(ceil((maxf(a.y, b.y) + reach + half) * inv)), 0, map_px - 1)
			var ab: = b - a
			var l2: = maxf(ab.length_squared(), 1e-06)
			for iz in range(iz0, iz1 + 1):
				var wz: = - half + (float(iz) + 0.5) * m
				var row: = iz * map_px
				for ix in range(ix0, ix1 + 1):
					var p: = Vector2( - half + (float(ix) + 0.5) * m, wz)
					var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
					var d: = p.distance_to(a + ab * t) - hw
					if d < out[row + ix]:
						out[row + ix] = d
	return out




func wood_gap(p: Vector2) -> float:
	var fp: = p + _org
	var best: = INF

	if warp != null:
		if _wood_cells.is_empty():
			_index_woods()
		var at: = Vector2i(int(floor(fp.x / WOOD_CELL)), int(floor(fp.y / WOOD_CELL)))
		var near: Array = _wood_cells.get(at, [])
		for w: FrontNature.Wood in near:
			best = minf(best, w.gap(fp))
		return best
	for w: FrontNature.Wood in woods:
		if w.rect.grow(16.0).has_point(fp):
			best = minf(best, w.gap(fp))
	return best


const WOOD_CELL: = 64.0
var _wood_cells: = {}


func _index_woods() -> void :
	_wood_cells[Vector2i(-1000000, 0)] = []
	for w: FrontNature.Wood in woods:
		var r: = w.rect.grow(16.0)
		for iy in range(int(floor(r.position.y / WOOD_CELL)), int(floor(r.end.y / WOOD_CELL)) + 1):
			for ix in range(int(floor(r.position.x / WOOD_CELL)), int(floor(r.end.x / WOOD_CELL)) + 1):
				var key: = Vector2i(ix, iy)
				if not _wood_cells.has(key):
					_wood_cells[key] = []
				(_wood_cells[key] as Array).append(w)



func front_point(p: Vector2) -> Vector2:
	return p + _org



func _band_line_at(p: Vector2) -> Line:
	var q: = _ts(p)
	var t: = q.x
	var s: = q.y
	var np: = _p_off.size()
	var k: = np
	for i in np:
		if s < _prim_s(i, t):
			k = i
			break
	var best: = INF
	var key: = Vector3i(-1, 0, 0)
	if k > 0:
		var c: = s - _prim_s(k - 1, t) - _p_w[k - 1] * 0.5
		if c < best:
			best = c
			key = Vector3i(0, k - 1, 0)
	if k < np:
		var c: = _prim_s(k, t) - s - _p_w[k] * 0.5
		if c < best:
			best = c
			key = Vector3i(0, k, 0)
	var at: PackedFloat32Array = _c_at[k]
	var ws: PackedFloat32Array = _c_w[k]
	for i in at.size():
		var c: = absf(t - (at[i] + _lut(_c_lut[k][i], s))) - ws[i] * 0.5
		if c < best:
			best = c
			key = Vector3i(1, k, i)
	return _line_of.get(key)





func _open_band(p: Vector2) -> bool:
	if nature.density_at(p + _org) < nature.open_under:
		return true
	var ln: = _band_line_at(p)
	if ln == null:
		return false
	var x: = _axis_of(ln, p)
	for g in ln.gaps:
		if g.y - g.x > LONG_GAP and x >= g.x and x <= g.y:
			return true
	return false







func _pick_belts() -> void :
	var want: = [-0.34 * half, 0.34 * half]
	for team in 2:
		var best: Line = null
		var gap: = INF
		for ln in lines:
			if not ln.primary or ln.belt >= 0:
				continue
			var d: = absf(_p_off[ln.index] - float(want[team]))
			if d < gap and ln.length > half * 0.8:
				gap = d
				best = ln
		if best != null:
			best.belt = team





func _belts_ok() -> bool:
	var s: = [INF, INF]
	for ln in lines:
		if ln.primary and ln.belt >= 0 and ln.belt < 2:
			s[ln.belt] = _p_off[ln.index]
	if s[0] == INF or s[1] == INF:
		return false
	var reach: = (half - 30.0) / maxf(absf(n.x), absf(n.y))
	var room: = 90.0
	return float(s[0]) < -0.08 * half and float(s[1]) > 0.08 * half\
	and - float(s[0]) + room < reach and float(s[1]) + room < reach





func _pick_squares() -> void :
	var targets: Array[Vector2] = [Vector2.ZERO, n * (-0.5 * half), n * (0.5 * half)]
	for want in targets:
		var best: = want
		var gap: = INF
		for jn in junctions:
			if not _inside(jn, 40.0):
				continue
			var taken: = false
			for s in squares:
				if Vector2(s.x, s.z).distance_to(jn) < half * 0.3:
					taken = true
					break
			if taken:
				continue
			var d: = jn.distance_to(want)
			if d < gap:
				gap = d
				best = jn
		squares.append(Vector3(best.x, 0.0, best.y))




func spawn_for(team: int, teams: int) -> Vector3:
	if teams != 2:
		return Vector3.INF
	var sgn: = -1.0 if team == 0 else 1.0




	var reach: = (half - 30.0) / maxf(absf(n.x), absf(n.y))




	for ln in lines:
		if not ln.primary or ln.belt != team:
			continue
		var sb: = absf(_p_off[ln.index]) + ln.width * 0.5 + 18.0
		while sb <= reach:
			for step in 50:
				var off: = float((step + 1) >> 1) * 14.0 * (1.0 if step % 2 == 0 else -1.0)
				var p: = n * (sb * sgn) + u * off
				if _inside(p, 24.0) and edge_at(Vector3(p.x, 0.0, p.y)) > 14.0:
					return Vector3(p.x, 0.0, p.y)
			sb += 12.0
		break
	var s: = reach
	while s > half * 0.3:
		for step in 50:
			var off: = float((step + 1) >> 1) * 14.0 * (1.0 if step % 2 == 0 else -1.0)
			var p: = n * (s * sgn) + u * off
			if _inside(p, 24.0) and edge_at(Vector3(p.x, 0.0, p.y)) > 14.0:
				return Vector3(p.x, 0.0, p.y)
		s -= 12.0
	var base: = n * (reach * sgn)
	return Vector3(base.x, 0.0, base.y)






const EDGE_SPAWN_IN: = 30.0
const EDGE_SPAWN_DEEP: = 110.0
const EDGE_SPAWN_SIDE: = 0.45


















func edge_spawn(team: int, teams: int) -> Vector3:
	if teams != 2:
		return Vector3.INF
	var dir: = n * (-1.0 if team == 0 else 1.0)


	var on_z: = absf(dir.y) >= absf(dir.x)
	var out: = signf(dir.y) if on_z else signf(dir.x)
	var hit: = dir * (half / maxf(absf(dir.x), absf(dir.y)))
	var mid: = hit.x if on_z else hit.y
	for pass_i in 2:
		var deep: = EDGE_SPAWN_DEEP if pass_i == 0 else half * 0.7
		var side: = half * EDGE_SPAWN_SIDE if pass_i == 0 else half
		var d: = EDGE_SPAWN_IN
		while d <= deep:
			for step in 2 * int(ceil(side / 14.0)) + 1:
				var off: = float((step + 1) >> 1) * 14.0 * (1.0 if step % 2 == 0 else -1.0)
				var along: = mid + off
				var p: = Vector2(along, out * (half - d)) if on_z\
				else Vector2(out * (half - d), along)
				if _inside(p, 24.0) and edge_at(Vector3(p.x, 0.0, p.y)) > 14.0:
					return Vector3(p.x, 0.0, p.y)
			d += 12.0
	return spawn_for(team, teams)







func _classify(p: Vector2) -> Field:
	var t: = p.dot(u)
	var s: = p.dot(n)
	if warp != null:
		var q: = warp.inv(p + _org)
		t = q.dot(u) - _org_t
		s = q.dot(n) - _org_s
	var np: = _p_off.size()
	var k: = np
	for i in np:
		if s < _prim_s(i, t):
			k = i
			break
	var d: = INF
	var band: = INF
	if k > 0:
		var c: = s - _prim_s(k - 1, t)
		d = minf(d, c - (_p_w[k - 1] * 0.5 + ROAD_GAP + ROAD_W + FIELD_MARGIN))
		band = minf(band, c - _p_w[k - 1] * 0.5)
	if k < np:
		var c: = _prim_s(k, t) - s
		d = minf(d, c - (_p_w[k] * 0.5 + ROAD_GAP + ROAD_W + FIELD_MARGIN))
		band = minf(band, c - _p_w[k] * 0.5)
	var at: PackedFloat32Array = _c_at[k]
	var ws: PackedFloat32Array = _c_w[k]
	var luts: Array = _c_lut[k]
	var j: = at.size()
	for i in at.size():
		var lut: PackedFloat32Array = luts[i]
		var ct: = at[i] + _lut(lut, s)
		if t < ct:
			j = i
			var c: = ct - t
			d = minf(d, c - (ws[i] * 0.5 + ROAD_GAP + ROAD_W + FIELD_MARGIN))
			band = minf(band, c - ws[i] * 0.5)
			break
	if j > 0:
		var lut: PackedFloat32Array = luts[j - 1]
		var c: = t - (at[j - 1] + _lut(lut, s))
		d = minf(d, c - (ws[j - 1] * 0.5 + ROAD_GAP + ROAD_W + FIELD_MARGIN))
		band = minf(band, c - ws[j - 1] * 0.5)

	if not _front:
		d = minf(d, half - EDGE - maxf(absf(p.x), absf(p.y)) - 4.0)
	_edge = d
	_band = band
	var fld: Field = _fields[k][j]
	return fld if fld.subs.is_empty() else _sub_of(fld, t, s)




var _p_ln: Array = []
var _c_ln: Array = []
var _lines_indexed: = false


var _le: = 0.0
var _lb: = 0.0
var _lg: = 1.0



const CROSS_END: = 8.0


const FIZZ_NEAR: = 34.0




const BAND_GAP: = 5.0










func _classify_nat(p: Vector2) -> Field:
	if not _lines_indexed:
		_index_lines()
	var t: = p.dot(u)
	var s: = p.dot(n)
	if warp != null:
		var q: = warp.inv(p + _org)
		t = q.dot(u) - _org_t
		s = q.dot(n) - _org_s
	var np: = _p_off.size()
	var k: = np
	for i in np:
		if s < _prim_s(i, t):
			k = i
			break
	var d: = INF
	var band: = INF

	var cap: = - INF
	if k > 0:
		var dl: = s - _prim_s(k - 1, t)
		_line_edge(_p_ln[k - 1], t, dl, _p_w[k - 1])
		d = minf(d, _le)
		band = minf(band, _lb)
		cap = maxf(cap, lerpf(CROSS_END, _p_w[k - 1] * 0.5, _lg) - dl)
	if k < np:
		var dh: = _prim_s(k, t) - s
		_line_edge(_p_ln[k], t, dh, _p_w[k])
		d = minf(d, _le)
		band = minf(band, _lb)
		cap = maxf(cap, lerpf(CROSS_END, _p_w[k] * 0.5, _lg) - dh)
	var at: PackedFloat32Array = _c_at[k]
	var ws: PackedFloat32Array = _c_w[k]
	var luts: Array = _c_lut[k]
	var lns: Array = _c_ln[k]
	var j: = at.size()
	for i in at.size():
		var lut: PackedFloat32Array = luts[i]
		var ct: = at[i] + _lut(lut, s)
		if t < ct:
			j = i
			_line_edge(lns[i], s, ct - t, ws[i])
			d = minf(d, _le)
			band = minf(band, maxf(_lb, cap))
			break
	if j > 0:
		var lut: PackedFloat32Array = luts[j - 1]
		_line_edge(lns[j - 1], s, t - (at[j - 1] + _lut(lut, s)), ws[j - 1])
		d = minf(d, _le)
		band = minf(band, maxf(_lb, cap))
	if not _front:
		d = minf(d, half - EDGE - maxf(absf(p.x), absf(p.y)) - 4.0)
	_edge = d
	_band = band
	var fld: Field = _fields[k][j]
	return fld if fld.subs.is_empty() else _sub_of(fld, t, s)




func _line_edge(ln: Line, x: float, c: float, w: float) -> void :
	_lb = c - w * 0.5
	_le = c - (w * 0.5 + ROAD_GAP + ROAD_W + FIELD_MARGIN)
	_lg = 1.0
	if ln == null or _lb > FIZZ_NEAR:
		return
	var sh: = line_share(ln, x, true)
	if sh >= TRACK_FULL:
		return
	var tw: = ROAD_W * lerpf(0.5, 1.0, smoothstep(TRACK_CUT, TRACK_FULL, sh))
	var stand: = c - (w * 0.5 + ROAD_GAP + ROAD_W * 0.5 + tw * 0.5 + FIELD_MARGIN)
	var g: = smoothstep(TRACK_CUT - 0.12, TRACK_CUT, sh)
	_lg = g
	if g >= 1.0:
		_le = stand
		return
	_le = lerpf((c - BALK) * BALK_GAIN, stand, g)
	_lb = INF if g <= 0.0 else c - w * 0.5 * g


func _index_lines() -> void :
	_lines_indexed = true
	_p_ln.clear()
	for i in _p_off.size():
		_p_ln.append(_line_of.get(Vector3i(0, i, 0)))
	_c_ln.clear()
	for k in _c_at.size():
		var row: Array = []
		for i in (_c_at[k] as PackedFloat32Array).size():
			row.append(_line_of.get(Vector3i(1, k, i)))
		_c_ln.append(row)







var _tk: = 0
var _te: = 0.0


func _texel_kind(f: Field, edge: float, band: float) -> void :
	if old_field_edge:
		_tk = f.kind if edge >= 0.0 else (Kind.HEDGE if band < 0.0 else Kind.NONE)
		_te = edge
		return
	if edge >= 0.0:
		_tk = f.kind
		_te = edge
	elif band < - edge:
		_tk = Kind.HEDGE
		_te = - band
	else:
		_tk = f.kind
		_te = edge


func _bake_map() -> void :
	map_px = int(ceil(half * 2.0 / FIELD_TEXEL))
	map_bytes = PackedByteArray()
	map_bytes.resize(map_px * map_px * 4)
	var m: = half * 2.0 / float(map_px)
	if _front and nature != null:
		_bake_natural(m)
	else:
		var i: = 0
		for iz in map_px:
			var wz: = - half + (float(iz) + 0.5) * m
			for ix in map_px:
				var wx: = - half + (float(ix) + 0.5) * m
				var f: = _classify(Vector2(wx, wz))
				_texel_kind(f, _edge, _band)
				map_bytes[i] = _tk
				map_bytes[i + 1] = int(fposmod(f.angle, PI) / PI * 255.0)
				map_bytes[i + 2] = int(f.tint * 255.0)
				map_bytes[i + 3] = enc_edge(_te)
				i += 4
	if no_textures:
		return
	var img: = Image.create_from_data(map_px, map_px, false, Image.FORMAT_RGBA8, 
		map_bytes)
	texture = ImageTexture.create_from_image(img)






func _bake_natural(m: float) -> void :
	var free_d: = _rasterise_free(m) if not _free_segs.is_empty() else PackedFloat32Array()
	var fizzles: = _any_fizzle()
	var any_wood: = not woods.is_empty()
	var wood_box: = Rect2()
	for w: FrontNature.Wood in woods:
		var r: = Rect2(w.rect.position - _org, w.rect.size).grow(WOOD_MARGIN + 16.0)
		wood_box = r if wood_box.size == Vector2.ZERO else wood_box.merge(r)
	if not old_field_edge and not old_tracks:
		_bake_natural_signed(m, free_d, fizzles, any_wood, wood_box)
		return
	var i: = 0
	for iz in map_px:
		var wz: = - half + (float(iz) + 0.5) * m
		for ix in map_px:
			var wx: = - half + (float(ix) + 0.5) * m
			var p: = Vector2(wx, wz)
			var f: = _classify(p)
			var edge: = _edge
			var band: = _band
			var in_wood: = false
			if any_wood and wood_box.has_point(p):
				var wg: = wood_gap(p)
				if wg < INF:
					in_wood = wg < 0.0
					band = minf(band, wg)
					edge = minf(edge, wg - WOOD_MARGIN)
			var on_road: = false
			if not free_d.is_empty():
				var rd: float = free_d[iz * map_px + ix]
				edge = minf(edge, rd - FIELD_MARGIN)
				on_road = rd < 0.5
			var kind: = f.kind
			if edge < 0.0:
				kind = Kind.HEDGE if band < 0.0 else Kind.NONE
				if kind == Kind.HEDGE and on_road:
					kind = Kind.NONE
				elif old_tracks:
					if kind == Kind.HEDGE and not in_wood and _open_band(p):


						kind = Kind.FALLOW
						edge = 0.0
				elif fizzles and not in_wood and not on_road:



					var gone: = _fizzled_at(p)
					if gone != null:
						var off: = absf(_line_off(gone, p))
						if off < BALK:
							kind = Kind.NONE
							edge = 0.0
						else:
							kind = f.kind
							edge = (off - BALK) * BALK_GAIN
			map_bytes[i] = kind
			map_bytes[i + 1] = int(fposmod(f.angle, PI) / PI * 255.0)
			map_bytes[i + 2] = int(f.tint * 255.0)
			map_bytes[i + 3] = int(clampf(edge, 0.0, EDGE_RANGE) * 4.0)
			i += 4






func _bake_natural_signed(m: float, free_d: PackedFloat32Array, fizzles: bool, any_wood: bool, 
		wood_box: Rect2) -> void :
	var i: = 0


	var desert_open: = DesertMap.on and nature != null
	var open_of: = _desert_fields(m, fizzles) if desert_open else {}



	var low_d: = _rasterise_lowlands(m)
	for iz in map_px:
		var wz: = - half + (float(iz) + 0.5) * m
		for ix in map_px:
			var p: = Vector2( - half + (float(ix) + 0.5) * m, wz)
			var f: = _classify_nat(p) if fizzles else _classify(p)
			var edge: = _edge
			var band: = _band
			if any_wood and wood_box.has_point(p):
				var wg: = wood_gap(p)
				if wg < INF:
					band = minf(band, wg)
					edge = minf(edge, wg - WOOD_MARGIN)
			if not low_d.is_empty():
				var ld: float = low_d[iz * map_px + ix]

				if ld < 100000.0 and _line_keep(p):
					band = minf(band, ld)
					edge = minf(edge, ld - WOOD_MARGIN)
			edge = minf(edge, band - BAND_GAP)
			if not free_d.is_empty():
				var rd: float = free_d[iz * map_px + ix]
				edge = minf(edge, rd - FIELD_MARGIN)
				band = maxf(band, 0.5 - rd)
			_texel_kind(f, edge, band)
			if desert_open and _tk != Kind.HEDGE:
				var keep = open_of.get(f)
				if keep == null:
					keep = DesertMap.field_near(nature, front_point(p))
					open_of[f] = keep
				if not keep:
					_tk = Kind.NONE
			map_bytes[i] = _tk
			map_bytes[i + 1] = int(fposmod(f.angle, PI) / PI * 255.0)
			map_bytes[i + 2] = int(f.tint * 255.0)
			map_bytes[i + 3] = enc_edge(_te)
			i += 4







func _desert_fields(m: float, fizzles: bool) -> Dictionary:
	var near: = {}
	var tot: = {}
	var stride: = 8
	for iz in range(stride / 2, map_px, stride):
		var wz: = - half + (float(iz) + 0.5) * m
		for ix in range(stride / 2, map_px, stride):
			var p: = Vector2( - half + (float(ix) + 0.5) * m, wz)
			var f: = _classify_nat(p) if fizzles else _classify(p)
			if f == null:
				continue
			tot[f] = int(tot.get(f, 0)) + 1
			if DesertMap.field_near(nature, front_point(p)):
				near[f] = int(near.get(f, 0)) + 1
	var out: = {}
	for f in tot:
		out[f] = float(near.get(f, 0)) >= float(tot[f]) * 0.6
	return out





func make_textures() -> void :
	if not no_textures:
		return
	no_textures = false
	if not map_bytes.is_empty():
		var img: = Image.create_from_data(map_px, map_px, false, Image.FORMAT_RGBA8, 
			map_bytes)
		texture = ImageTexture.create_from_image(img)
	if scars != null:
		scars.make_texture()


func _texel(p: Vector3) -> int:
	var f: = float(map_px) / (half * 2.0)
	var ix: = clampi(int((p.x + half) * f), 0, map_px - 1)
	var iz: = clampi(int((p.z + half) * f), 0, map_px - 1)
	return (iz * map_px + ix) * 4



func kind_at(p: Vector3) -> int:
	if map_bytes.is_empty():
		return Kind.NONE
	return kind_of(map_bytes, _texel(p))




func edge_at(p: Vector3) -> float:
	if map_bytes.is_empty():
		return 0.0
	return dec_edge(int(map_bytes[_texel(p) + 3]))




func in_field(p: Vector3, margin: = 0.0) -> bool:
	var k: = kind_at(p)
	return k != Kind.NONE and k != Kind.HEDGE and edge_at(p) >= margin




func apply_to(mat: ShaderMaterial) -> void :
	if mat == null or texture == null:
		return
	mat.set_shader_parameter("farm_map", texture)
	mat.set_shader_parameter("farm_active", 1.0)
	mat.set_shader_parameter("farm_half", half)
	mat.set_shader_parameter("farm_px", float(map_px))
	mat.set_shader_parameter("farm_edge_bias", 0.0 if old_field_edge else EDGE_BIAS)


	mat.set_shader_parameter("farm_row_filter", 1 if old_row_filter else 0)







func gap_at(ln: Line, p: Vector2) -> bool:
	var x: = _axis_of(ln, p)
	for g in ln.gaps:
		if x >= g.x and x <= g.y:
			return true
	if _road_gaps.is_empty():
		return false
	var list: Array = _road_gaps.get(ln, [])
	for g: Vector2 in list:
		if x >= g.x and x <= g.y:
			return true
	return false



func line_point(ln: Line, d: float, lat: float) -> Vector2:
	var i: = clampi(ln.arc.bsearch(d) - 1, 0, ln.pts.size() - 2)
	var a: = ln.pts[i]
	var b: = ln.pts[i + 1]
	var seg: = maxf(ln.arc[i + 1] - ln.arc[i], 0.001)
	var f: = clampf((d - ln.arc[i]) / seg, 0.0, 1.0)
	var dir: = (b - a) / seg
	return a.lerp(b, f) + Vector2( - dir.y, dir.x) * lat



func tree_line_m() -> float:
	var total: = 0.0
	for ln in lines:
		total += ln.length
	return total


func summary() -> String:
	var fields: = 0
	for row in _fields:
		fields += (row as Array).size()
	var belts: = 0
	for ln in lines:
		if ln.belt >= 0:
			belts += 1
	return "farmland: %d tree lines (%.1f km), %d fields, %d track segments, "\
	%[lines.size(), tree_line_m() / 1000.0, fields, roads.size()]\
	+ "%d junctions, %d belts, %.0f deg" % [junctions.size(), belts, 
		rad_to_deg(angle)]





func plan_image() -> Image:
	var img: = Image.create(map_px, map_px, false, Image.FORMAT_RGB8)
	var cols: = {
		Kind.NONE: Color(0.72, 0.66, 0.54), 
		Kind.PLOUGH: Color(0.36, 0.28, 0.2), 
		Kind.STUBBLE: Color(0.8, 0.71, 0.46), 
		Kind.FALLOW: Color(0.55, 0.56, 0.38), 
		Kind.SHOOTS: Color(0.36, 0.5, 0.26), 
		Kind.SUNFLOWER: Color(0.3, 0.26, 0.22), 
		Kind.SCORCH: Color(0.18, 0.16, 0.14), 
		Kind.HEDGE: Color(0.12, 0.22, 0.1), 
	}
	for iz in map_px:
		for ix in map_px:
			var i: = (iz * map_px + ix) * 4
			var kind: = kind_of(map_bytes, i)
			var c: Color = cols.get(kind, Color.MAGENTA)
			var shade: = (float(map_bytes[i + 2]) / 255.0 - 0.5) * 0.12
			if kind != Kind.HEDGE and kind != Kind.NONE:
				c = c.lightened(shade) if shade > 0.0 else c.darkened( - shade)
			img.set_pixel(ix, iz, c)
	var f: = float(map_px) / (half * 2.0)
	for ln in lines:
		if ln.belt < 0:
			continue
		for p in ln.pts:
			var ix: = int((p.x + half) * f)
			var iz: = int((p.y + half) * f)
			if ix >= 0 and iz >= 0 and ix < map_px and iz < map_px:
				img.set_pixel(ix, iz, Color(0.85, 0.12, 0.1))
	for sq in squares:
		var cx: = int((sq.x + half) * f)
		var cz: = int((sq.z + half) * f)
		for dz in range(-3, 4):
			for dx in range(-3, 4):
				var x: = cx + dx
				var z: = cz + dz
				if x >= 0 and z >= 0 and x < map_px and z < map_px:
					img.set_pixel(x, z, Color(1.0, 0.85, 0.1))
	return img






func release() -> void :
	if works != null:
		works.release()
	if scars != null:
		scars.release()
