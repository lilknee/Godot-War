class_name WaterNet
extends Node3D


























































const WATER_Y: = -2.25




const SHORE_Y: = WATER_Y - 0.1





const BANK_RUN: = 5.6


































const LIP: = 4.0
const LIP_Y: = 0.035


const BED_DEEP: = WATER_Y - 2.6






const HW_HEAD: = 7.5
const HW_MOUTH: = 16.0


const STEP: = 3.2











const BANK_WOB: = 2.3





const HW_THROUGH_A: = 9.6
const HW_THROUGH_B: = 12.2



const FORK_SHARE: = 0.8
const FORK_HW: = 6.2






const CELL: = 1.2















const HOLE_PAD: = BANK_RUN + LIP - 1.0








const WADE_DEPTH: = 0.55



const BEACH: = 0.17





const SD_RANGE: = 22.0


















const WET_RUN: = 0.22
const COL_WET: = Color(0.33, 0.278, 0.204)




const PALETTE: = {
	MatchConfig.Style.DESERT: {





		"shallow": Color(0.362, 0.905, 0.87), 
		"mid": Color(0.045, 0.735, 0.706), 
		"deep": Color(0.006, 0.132, 0.286), 
		"absorb": Vector3(0.9, 0.4, 0.1), 
		"clarity": 0.92, 
		"bed": Color(0.756, 0.682, 0.52), 
		"bank": Color(0.688, 0.612, 0.468), 




		"moss": Color(0.412, 0.486, 0.238), 
		"moss_amount": 0.54, 









		"leaf_lift": 1.46, 
	}, 
	MatchConfig.Style.GRASS: {










		"shallow": Color(0.28, 0.31, 0.26), 
		"mid": Color(0.15, 0.22, 0.215), 
		"deep": Color(0.09, 0.15, 0.155), 
		"absorb": Vector3(0.78, 0.34, 0.3), 
		"clarity": 0.55, 
		"bed": Color(0.47, 0.44, 0.36), 
		"bank": Color(0.512, 0.512, 0.372), 
		"moss": Color(0.322, 0.412, 0.212), 
		"moss_amount": 0.56, 
		"leaf_lift": 1.08, 
	}, 
	MatchConfig.Style.SNOW: {
		"shallow": Color(0.318, 0.606, 0.672), 
		"mid": Color(0.098, 0.31, 0.408), 
		"deep": Color(0.03, 0.126, 0.216), 
		"absorb": Vector3(0.72, 0.28, 0.16), 
		"clarity": 1.9, 
		"bed": Color(0.646, 0.638, 0.622), 
		"bank": Color(0.792, 0.808, 0.836), 




		"moss": Color(0.238, 0.268, 0.222), 
		"moss_amount": 0.2, 
		"leaf_lift": 1.06, 
	}, 
}












































const BELT_SHINGLE: = 1.3
const BELT_ROCKS: = 0.46
const BELT_SLABS: = 0.048
const BELT_REEDS: = 1.3
const BELT_BUSH: = 0.52











const BELT_TREES: = 0.058




const TREE_DRY: = 0.9











const BELT_SCRUB: = 0.105
const BELT_SEDGE: = 0.135
const BELT_TURF: = 1.05









const BELT_COVER: = 0.058















const COVER_STONES: = Vector2i(4, 8)




const COVER_PITCH: = 0.78
const COVER_RUN: = Vector2(2.6, 4.8)
const COVER_THICK: = Vector2(1.15, 1.9)



const COVER_LOW: = Vector2(1.02, 1.42)




const COVER_HIGH: = Vector2(1.95, 2.45)
const COVER_HIGH_SHARE: = 0.2




const BARK_LIFT: = 1.1















const SHORE_LIFT_DEFAULT: = 1.0















const SHORE_DIR: = "res://Assets/River map/lowpoly/"



const DATE_PALM_DIR: = "res://Assets/Terrain props/lowpoly/"



static func shore_path(e: Dictionary) -> String:
	return String(e.get("dir", SHORE_DIR)) + String(e.file)


const SHORE_CATALOG: = {




















	&"date_palm_e": {
		"styles": [MatchConfig.Style.DESERT], "dir": DATE_PALM_DIR, 
		"file": "date_palm_e.res", "role": "tree", 
		"size": Vector3(9.714, 18.194, 10.271), "fit_m": 12.0, 
		"lift": 1.0, "bark": 1.0, 
	}, 
	&"date_palm_f": {
		"styles": [MatchConfig.Style.DESERT], "dir": DATE_PALM_DIR, 
		"file": "date_palm_f.res", "role": "tree", 
		"size": Vector3(11.366, 14.498, 10.363), "fit_m": 10.0, 
		"lift": 1.0, "bark": 1.0, 
	}, 
	&"date_palm_b": {
		"styles": [MatchConfig.Style.DESERT], "dir": DATE_PALM_DIR, 
		"file": "date_palm_b.res", "role": "tree", 
		"size": Vector3(9.126, 15.964, 10.419), "fit_m": 10.5, 
		"lift": 1.0, "bark": 1.0, 
	}, 
	&"date_palm_young_a": {
		"styles": [MatchConfig.Style.DESERT], "dir": DATE_PALM_DIR, 
		"file": "date_palm_young_a.res", "role": "tree", 
		"size": Vector3(9.503, 8.466, 10.184), "fit_m": 4.4, 
		"lift": 1.0, "bark": 1.0, 
	}, 



	&"willow": {
		"file": "willow.res", "role": "scrub", 
		"size": Vector3(0.267, 0.223, 0.274), "fit_m": 2.6, 

		"lift": 1.05, "bark": 1.18, 
	}, 


	&"bush": {
		"file": "bush.res", "role": "scrub", 
		"size": Vector3(1.634, 0.989, 1.476), "fit_m": 1.55, 
		"lift": 1.18, "bark": 1.2, 
	}, 





	&"sedge": {"file": "sedge.res", "role": "sedge", 
		"size": Vector3(0.111, 0.065, 0.106), "fit_m": 1.15, "lift": 1.04}, 



	&"turf": {"file": "turf.res", "role": "turf", 
		"size": Vector3(0.02, 0.015, 0.021), "fit_m": 0.42, "lift": 1.22}, 
}



const ROCK_DIR: = "res://Assets/river rocks/lowpoly/"
const ROCK_SET: = {


























	"shingle": {"n": 3, "lo": 0.26, "hi": 1.05, "in": -1.6, "out": 3.1, 
		"tall": 1.05}, 
	"boulder": {"n": 4, "lo": 0.75, "hi": 2.6, "in": -2.4, "out": 5.0, 
		"tall": 1.8}, 
	"slab": {"n": 3, "lo": 1.9, "hi": 4.4, "in": -1.8, "out": 4.6, 
		"tall": 1.45}, 
}



class River:
	var pts: PackedVector2Array = PackedVector2Array()
	var hw: PackedFloat32Array = PackedFloat32Array()
	var dir: PackedVector2Array = PackedVector2Array()

	var into: = -1


	var from: = -1


	var closed: = false

	func length_m() -> float:
		return float(maxi(pts.size() - 1, 0)) * WaterNet.STEP


var rivers: Array[River] = []





static var next_course: = PackedVector2Array()
static var next_hw: = 0.0



static var next_net: Array = []







static var next_coast: = PackedVector2Array()

var coast: = PackedVector2Array()

const SEA_DEEP: = 5.0
const SEA_SHELF: = 16.0


const SEA_OPEN: = SD_RANGE - 0.5


static var sea_tiles: bool = not UserArgs.args.has("--seafine")




const ABYSS_UNDER: = -0.35
var _abyss: MeshInstance3D = null
var _abyss_bodies: Array = []
var half: = 130.0
var style: int = MatchConfig.Style.DESERT





var open_edge: = false

var _rng: = RandomNumberGenerator.new()

var _n: = 0
var _origin: = 0.0






const TILE: = 16
var _tn: = 0
var _tile: = PackedByteArray()

var _sd: = PackedFloat32Array()

var _dep: = PackedFloat32Array()


var _flx: = PackedFloat32Array()
var _flz: = PackedFloat32Array()





var _wade_cache: Array[Rect2] = []
var _bank_cache: Array[Rect2] = []
var _blocks_ok: = false

var _dep_tex: ImageTexture = null
var _bed: MeshInstance3D = null
var _bank: MeshInstance3D = null
var _surface: MeshInstance3D = null
var _body: StaticBody3D = null
var _mat_surface: ShaderMaterial = null






var _mat_bed: ShaderMaterial = null







const WATER_KEY: = &"water build"
static var old_build: = UserArgs.args.has("--oldwaterbuild")
var _dep_img: Image = null


var _bed_cuts: = PackedInt32Array()
var _bank_cuts: = PackedInt32Array()
const BED_SQUARE: = 96

static var bed_squares: = not UserArgs.args.has("--oldbedmesh")
var _bed_v: = PackedVector3Array()
var _bed_n: = PackedVector3Array()
var _bed_c: = PackedColorArray()
var _bank_v: = PackedVector3Array()
var _bank_n: = PackedVector3Array()
var _bank_c: = PackedColorArray()
var _sf_v: = PackedVector3Array()
var _sf_n: = PackedVector3Array()
var _sf_c: = PackedColorArray()
var _sf_uv: = PackedVector2Array()

const BODY_PIECE: = 6000

const BODY_TILE: = 128.0
var _mat_rock: ShaderMaterial = null
var _detail: = 1.0
var _refract: = true





var debug_depth: = false






var debug_channel: = 1.0
var _sun_dir: = Vector3(0.62, 0.62, 0.48)
var _sun_col: = Color(1.0, 0.96, 0.88)


var _holes: Array[Rect2] = []


var _brighten_cache: = {}

var _winter: TerrainProps = null










static var belt_far_level: = not UserArgs.args.has("--oldbeltfar")
var _far_help: TerrainProps = null

var _levelled: = {}
var _level_of: = {}
var _level_nodes: Array[MultiMeshInstance3D] = []
var _far_plants: = false

var _far_asked: = {}










static var stone_far: = not UserArgs.args.has("--oldstonefar")

const STONE_FAR_TRIS: = 48
const PEBBLE_FAR_TRIS: = 16




const STONES_FAR_ON: = 110.0
const STONES_FAR_OFF: = 96.0

static var _stone_far_cache: = {}
var _stone_level: = {}
var _stone_nodes: Array[MultiMeshInstance3D] = []
var _far_stones: = false





var cover_runs: = 0


var cover_rate: = 1.0


static var shore_plants: = true














static var cover_audit: = false
var cover_log: Array[Dictionary] = []









var belt_tris: = 0
var belt_draws: = 0









func generate(map_seed: int, map_half: float, map_style: int) -> void :
	half = maxf(map_half, 40.0)
	style = map_style
	_rng.seed = map_seed ^ 22305
	rivers.clear()
	_spans.clear()
	_live_spans.clear()
	_depth_final = false
	_holes.clear()

	coast = PackedVector2Array()
	if not next_coast.is_empty():

		coast = next_coast
		next_coast = PackedVector2Array()
		next_net = []
		next_course = PackedVector2Array()
		next_hw = 0.0
	elif not next_net.is_empty():
		_plan_net(next_net)
		next_net = []
	elif next_course.size() >= 2:
		_plan_course(next_course, next_hw)
		next_course = PackedVector2Array()
		next_hw = 0.0
	else:
		_plan_through()
	if CampaignBuild.slicing and not old_build:
		await CampaignBuild.on_worker( func() -> void : ColdCode.alone(WATER_KEY, _lay_data), &"water")
	else:
		_lay_data()
	_dep_tex = ImageTexture.create_from_image(_dep_img)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"water_dep")
	await _make_bed()
	if CampaignBuild.timing:
		await CampaignBuild.point(&"water_bed")
	_make_surface()





func _lay_data() -> void :
	_rasterise()
	_dep_img = _depth_image()
	_bed_data()
	_surface_data()
	_mesh_holes()

	_land = PackedInt32Array()
	_label_land()





func _plan_course(course: PackedVector2Array, hw: float) -> void :
	var r: = River.new()
	r.pts = _resample(course, STEP)
	var m: = r.pts.size()
	for i in m:
		var f: = float(i) / float(maxi(m - 1, 1))
		r.hw.append(hw if hw > 0.0 else lerpf(HW_THROUGH_A, HW_THROUGH_B, f * f * (3.0 - 2.0 * f)))
		var a: = r.pts[maxi(i - 1, 0)]
		var b: = r.pts[mini(i + 1, m - 1)]
		var t2: = b - a
		r.dir.append(t2.normalized() if t2.length() > 0.001 else Vector2(1, 0))
	rivers.append(r)




func _plan_net(courses: Array) -> void :
	for c: Array in courses:
		var r: = River.new()
		r.pts = c[0]
		r.hw = c[1]
		r.closed = bool(c[3])
		r.from = int(c[4])
		r.into = int(c[5])
		var m: = r.pts.size()
		for i in m:
			var a: Vector2
			var b: Vector2
			if r.closed:
				a = r.pts[posmod(i - 1, m - 1)]
				b = r.pts[posmod(i + 1, m - 1)]
			else:
				a = r.pts[maxi(i - 1, 0)]
				b = r.pts[mini(i + 1, m - 1)]
			var t2: = b - a
			r.dir.append(t2.normalized() if t2.length() > 0.001 else Vector2(1, 0))
		rivers.append(r)








func generate_straight(map_half: float, hw: float, map_style: int) -> void :
	half = maxf(map_half, 20.0)
	style = map_style
	_rng.seed = 4242
	rivers.clear()
	_spans.clear()
	_live_spans.clear()
	_depth_final = false
	_holes.clear()
	var r: = River.new()
	var n: = int(half * 2.4 / STEP)
	for i in range(n + 1):
		var t: = - half * 1.2 + float(i) * STEP
		r.pts.append(Vector2(t * 0.62, t))
		r.hw.append(hw)
		r.dir.append(Vector2(0.62, 1.0).normalized())
	rivers.append(r)
	_lay_data()
	_dep_tex = ImageTexture.create_from_image(_dep_img)
	_make_bed()
	_make_surface()






func deck_land(reach: float) -> Array[Rect2]:
	var out: Array[Rect2] = []
	var rects: Array = [Rect2( - reach, - reach, reach * 2.0, reach * 2.0)]
	for cut: Rect2 in _holes:
		var next: Array = []
		for rr: Rect2 in rects:
			if not rr.intersects(cut):
				next.append(rr)
				continue
			var x0: = maxf(rr.position.x, cut.position.x)
			var x1: = minf(rr.end.x, cut.end.x)
			var z0: = maxf(rr.position.y, cut.position.y)
			var z1: = minf(rr.end.y, cut.end.y)
			if z0 - rr.position.y > 0.01:
				next.append(Rect2(rr.position.x, rr.position.y, rr.size.x, 
					z0 - rr.position.y))
			if rr.end.y - z1 > 0.01:
				next.append(Rect2(rr.position.x, z1, rr.size.x, rr.end.y - z1))
			if x0 - rr.position.x > 0.01:
				next.append(Rect2(rr.position.x, z0, x0 - rr.position.x, z1 - z0))
			if rr.end.x - x1 > 0.01:
				next.append(Rect2(x1, z0, rr.end.x - x1, z1 - z0))
		rects = next
	for rr: Rect2 in rects:
		out.append(rr)
	return out





















func bank_wobble(c: Vector2, side: float) -> float:
	var ph: = 0.0 if side < 0.0 else 2.394
	return sin(c.x * 0.0417 + c.y * 0.0231 + ph) * BANK_WOB\
	+ sin(c.x * 0.0146 - c.y * 0.0338 + ph * 1.7 + 0.9) * BANK_WOB * 0.62\
	+ sin(c.x * 0.1013 - c.y * 0.0871 + ph * 0.6 + 2.2) * BANK_WOB * 0.24
















func half_width_at(c: Vector2, hw: float, sd: float) -> float:
	return maxf(hw + bank_wobble(c, sd), hw * 0.55)















func _plan_through() -> void :
	var e: = _rng.randi_range(0, 3)
	var inw: Vector2 = [Vector2(0.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, -1.0), 
		Vector2(-1.0, 0.0)][e]
	var along: = Vector2( - inw.y, inw.x)
	var reach: = half + HOLE_PAD + HW_THROUGH_B + 6.0
	var best: River = null
	for attempt in 8:
		var u0: = _rng.randf_range( - half * 0.3, half * 0.3)
		var u1: = clampf(u0 + _rng.randf_range( - half * 0.42, half * 0.42), 
			- half * 0.38, half * 0.38)
		var head: = - inw * reach + along * u0
		var mouth: = inw * reach + along * u1
		var r: = _make_river(head, mouth, HW_THROUGH_A, HW_THROUGH_B, 3, 0.85)
		best = r
		var worst: = 0.0
		for p: Vector2 in r.pts:
			if absf(p.dot(inw)) > half:
				continue
			worst = maxf(worst, absf(p.dot(along)))
		if worst < half - 70.0:
			break
	rivers.append(best)
	_plan_fork(best)















func _plan_fork(main: River) -> void :
	if _rng.randf() > FORK_SHARE:
		return
	var n: = main.pts.size()
	if n < 60:
		return
	for attempt in 16:
		var a: = _rng.randi_range(int(n * 0.2), int(n * 0.5))
		var b: = a + _rng.randi_range(44, 64)
		if b >= n - int(n * 0.18):
			continue
		var pa: Vector2 = main.pts[a]
		var pb: Vector2 = main.pts[b]
		if absf(pa.x) > half - 60.0 or absf(pa.y) > half - 60.0\
		or absf(pb.x) > half - 60.0 or absf(pb.y) > half - 60.0:
			continue
		var mid: = (a + b) / 2
		var side: Vector2 = main.dir[mid].orthogonal()
		if main.pts[mid].dot(side) > 0.0:
			side = - side
		var chord: = pa.distance_to(pb)


		var bulge: = chord * _rng.randf_range(0.34, 0.48)
		var p1: Vector2 = pa + main.dir[a] * chord * 0.34 + side * bulge
		var p2: Vector2 = pb - main.dir[b] * chord * 0.34 + side * bulge
		var ph: = _rng.randf() * TAU
		var amp: = _rng.randf_range(3.0, 6.0)
		var fine: = PackedVector2Array()
		var steps: = 120
		for k in range(steps + 1):
			var t: = float(k) / float(steps)
			var u: = 1.0 - t
			var q: Vector2 = pa * (u * u * u) + p1 * (3.0 * u * u * t)\
			+ p2 * (3.0 * u * t * t) + pb * (t * t * t)

			var d1: Vector2 = (p1 - pa) * (3.0 * u * u) + (p2 - p1) * (6.0 * u * t)\
			+ (pb - p2) * (3.0 * t * t)
			var nn: = Vector2( - d1.y, d1.x).normalized() if d1.length() > 0.0001\
			else Vector2.ZERO
			q += nn * sin(t * TAU * 1.5 + ph) * amp * sin(t * PI)
			fine.append(q)
		var r: = River.new()
		r.pts = _resample(fine, STEP)
		var m: = r.pts.size()
		if m < 12:
			continue
		var ok: = true
		for i in m:
			var q: Vector2 = r.pts[i]
			if absf(q.x) > half - 30.0 or absf(q.y) > half - 30.0:
				ok = false
				break


			var f: = float(i) / float(m - 1)
			if f > 0.3 and f < 0.7:
				var near: = INF
				var hhw: = HW_THROUGH_A
				for k in range(maxi(a - 10, 0), mini(b + 10, n)):
					var d: = q.distance_to(main.pts[k])
					if d < near:
						near = d
						hhw = main.hw[k]
				if near < hhw + FORK_HW + BANK_RUN * 2.0 + 16.0:
					ok = false
					break
		if not ok:
			continue
		for i in m:

			var f: = float(i) / float(maxi(m - 1, 1))
			r.hw.append(FORK_HW * (1.0 - 0.12 * sin(f * PI)))
			var qa: = r.pts[maxi(i - 1, 0)]
			var qb: = r.pts[mini(i + 1, m - 1)]
			var t2: = qb - qa
			r.dir.append(t2.normalized() if t2.length() > 0.001 else main.dir[a])
		r.from = 0
		r.into = 0
		rivers.append(r)
		return








func course_range(r: River) -> Vector2i:
	var a: = 0
	var b: = r.pts.size()
	if r.from >= 0 and r.from < rivers.size() and rivers[r.from] != r:
		a = _start_after(r, rivers[r.from])
	if r.into >= 0 and r.into < rivers.size() and rivers[r.into] != r:
		b = _stop_before(r, rivers[r.into])
	return Vector2i(a, maxi(b, a))











func _make_river(from: Vector2, to: Vector2, hw_a: float, hw_b: float, 
		octaves: int, wander: = 1.0) -> River:
	var d: = to - from
	var len: = d.length()
	var r: = River.new()
	if len < 20.0:
		return r
	var n: = Vector2( - d.y, d.x) / len
	var amp: = minf(len * 0.16, half * 0.3) * wander
	var phase: = PackedFloat32Array()
	var gain: = PackedFloat32Array()
	for k in octaves:
		phase.append(_rng.randf() * TAU)
		gain.append(_rng.randf_range(-1.0, 1.0) * amp * pow(0.52, float(k)))




	var fine: = PackedVector2Array()
	var steps: = maxi(40, int(len / 4.0))
	for k in range(steps + 1):
		var t: = float(k) / float(steps)
		var bow: = 0.0
		for o in octaves:
			bow += sin(t * PI * float(o + 1) + phase[o]) * gain[o]
		fine.append(from + d * t + n * bow)

	r.pts = _resample(fine, STEP)
	var m: = r.pts.size()
	for i in m:
		var f: = float(i) / float(maxi(m - 1, 1))


		r.hw.append(lerpf(hw_a, hw_b, f * f * (3.0 - 2.0 * f)))
		var a: = r.pts[maxi(i - 1, 0)]
		var b: = r.pts[mini(i + 1, m - 1)]
		var t2: = b - a
		r.dir.append(t2.normalized() if t2.length() > 0.001 else Vector2(1, 0))
	return r


func _resample(src: PackedVector2Array, step: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	if src.size() < 2:
		return out
	out.append(src[0])
	var carry: = 0.0
	for i in range(1, src.size()):
		var a: Vector2 = src[i - 1]
		var b: Vector2 = src[i]
		var seg: = a.distance_to(b)
		if seg < 1e-05:
			continue
		var t: = step - carry
		while t <= seg:
			out.append(a.lerp(b, t / seg))
			t += step
		carry = fmod(carry + seg, step)
	if out[out.size() - 1].distance_to(src[src.size() - 1]) > step * 0.4:
		out.append(src[src.size() - 1])
	return out











func _rasterise() -> void :
	_n = int(ceil(half * 2.0 / CELL)) + 2
	_origin = - half - CELL
	_blocks_ok = false
	var total: = _n * _n
	_sd = PackedFloat32Array()
	_sd.resize(total)
	_sd.fill(SD_RANGE)
	_dep = PackedFloat32Array()
	_dep.resize(total)
	_dep.fill(0.0)
	_flx = PackedFloat32Array()
	_flx.resize(total)
	_flx.fill(1.0)
	_flz = PackedFloat32Array()
	_flz.resize(total)
	_flz.fill(0.0)

	_tn = int(ceil(float(_n) / float(TILE)))
	_tile = PackedByteArray()
	_tile.resize(_tn * _tn)
	_tile.fill(0)
	for r in rivers:
		_burn_river(r)
	if not coast.is_empty():
		_burn_coast()
	_mark_tiles()



func _mark_tiles() -> void :
	var grown: = _tile.duplicate()
	for tj in _tn:
		for ti in _tn:
			if _tile[tj * _tn + ti] == 0:
				continue
			for dj in range(-1, 2):
				for di in range(-1, 2):
					var a: = ti + di
					var b: = tj + dj
					if a >= 0 and b >= 0 and a < _tn and b < _tn:
						grown[b * _tn + a] = 1
	_tile = grown



func _cell_live(i: int, j: int) -> bool:
	if _tile.is_empty():
		return true
	return _tile[(clampi(j, 0, _n - 1) / TILE) * _tn + clampi(i, 0, _n - 1) / TILE] == 1



func _corner_live(i: int, j: int) -> bool:
	return _cell_live(i - 1, j - 1) or _cell_live(i, j - 1) or _cell_live(i - 1, j) or _cell_live(i, j)



func _row_spans(j: int) -> PackedInt32Array:
	var out: = PackedInt32Array()
	if _tile.is_empty():
		out.append(0)
		out.append(_n)
		return out
	var tj: = clampi(j, 0, _n - 1) / TILE
	var ti: = 0
	while ti < _tn:
		if _tile[tj * _tn + ti] == 0:
			ti += 1
			continue
		var t1: = ti
		while t1 + 1 < _tn and _tile[tj * _tn + t1 + 1] == 1:
			t1 += 1
		out.append(ti * TILE)
		out.append(mini((t1 + 1) * TILE, _n))
		ti = t1 + 1
	return out




func _live_corners() -> PackedByteArray:
	var cn: = _n + 1
	var live: = PackedByteArray()
	live.resize(cn * cn)
	if _tile.is_empty():
		live.fill(1)
		return live
	for tj in _tn:
		for ti in _tn:
			if _tile[tj * _tn + ti] == 0:
				continue
			for j in range(tj * TILE, mini(tj * TILE + TILE, _n) + 1):
				for i in range(ti * TILE, mini(ti * TILE + TILE, _n) + 1):
					live[j * cn + i] = 1
	return live




func _corner_spans(_live: PackedByteArray, j: int) -> PackedInt32Array:
	var cn: = _n + 1
	var out: = PackedInt32Array()
	if _tile.is_empty():
		out.append(0)
		out.append(cn)
		return out
	var on: = PackedByteArray()
	on.resize(_tn)
	var tj: = mini(j / TILE, _tn - 1)
	for ti in _tn:
		on[ti] = _tile[tj * _tn + ti]

	if j % TILE == 0 and j > 0 and j / TILE <= _tn - 1:
		for ti in _tn:
			on[ti] = on[ti] | _tile[(j / TILE - 1) * _tn + ti]
	var ti: = 0
	while ti < _tn:
		if on[ti] == 0:
			ti += 1
			continue
		var t1: = ti
		while t1 + 1 < _tn and on[t1 + 1] == 1:
			t1 += 1
		out.append(ti * TILE)
		out.append(mini((t1 + 1) * TILE, _n) + 1)
		ti = t1 + 1
	return out



const WOB_MOST: = BANK_WOB * (1.0 + 0.62 + 0.24) + 0.05


func _burn_river(r: River) -> void :
	var m: = r.pts.size()
	if m < 2:
		return
	for i in range(m - 1):
		var a: Vector2 = r.pts[i]
		var b: Vector2 = r.pts[i + 1]
		var ha: float = r.hw[i]
		var hb: float = r.hw[i + 1]
		var reach: float = maxf(ha, hb) + SD_RANGE
		var lo: = Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2(reach, reach)
		var hi: = Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2(reach, reach)
		var i0: = _cx(lo.x)
		var i1: = _cx(hi.x)
		var j0: = _cz(lo.y)
		var j1: = _cz(hi.y)
		for tj in range(j0 / TILE, j1 / TILE + 1):
			for ti in range(i0 / TILE, i1 / TILE + 1):
				_tile[tj * _tn + ti] = 1
		var ab: = b - a
		var l2: = maxf(ab.length_squared(), 1e-06)
		for gj in range(j0, j1 + 1):
			for gi in range(i0, i1 + 1):
				var p: = _cell_world(gi, gj)
				var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
				var d: = p.distance_to(a + ab * t)
				var hw: = lerpf(ha, hb, t)


				if d >= hw + WOB_MOST and d - hw - WOB_MOST >= _sd[gj * _n + gi]:
					continue




				var foot: = a + ab * t
				hw = half_width_at(foot, hw, signf(ab.cross(p - a)))
				var k: = gj * _n + gi
				if d - hw < _sd[k]:
					_sd[k] = d - hw
					_flx[k] = ab.x / sqrt(l2)
					_flz[k] = ab.y / sqrt(l2)
				if d < hw:
					_dep[k] = maxf(_dep[k], _channel_depth(d / hw, hw))






func _burn_coast() -> void :
	var m: = coast.size()
	if m < 3:
		return
	var rows: Array = []
	rows.resize(_n)
	for j in _n:
		rows[j] = []
	for e in m:
		var a: = coast[e]
		var b: = coast[(e + 1) % m]
		var j0: = clampi(int(floor((minf(a.y, b.y) - _origin) / CELL - 0.5)), 0, _n - 1)
		var j1: = clampi(int(ceil((maxf(a.y, b.y) - _origin) / CELL - 0.5)), 0, _n - 1)
		for j in range(j0, j1 + 1):
			(rows[j] as Array).append(e)
	for j in _n:
		var z: = _origin + (float(j) + 0.5) * CELL
		var xs: = PackedFloat32Array()
		for e: int in rows[j]:
			var a: = coast[e]
			var b: = coast[(e + 1) % m]
			if (a.y <= z) != (b.y <= z):
				xs.append(a.x + (z - a.y) / (b.y - a.y) * (b.x - a.x))
		xs.sort()
		var inside: = false
		var k: = 0
		var row: = j * _n
		for i in _n:
			var x: = _origin + (float(i) + 0.5) * CELL
			while k < xs.size() and x >= xs[k]:
				inside = not inside
				k += 1
			if inside:
				continue
			_sd[row + i] = - SD_RANGE
			_dep[row + i] = SEA_DEEP
			_tile[(j / TILE) * _tn + i / TILE] = 1
	var reach: = SD_RANGE + 1.0
	for e in m:
		var a: = coast[e]
		var b: = coast[(e + 1) % m]
		var lo: = Vector2(minf(a.x, b.x), minf(a.y, b.y)) - Vector2(reach, reach)
		var hi: = Vector2(maxf(a.x, b.x), maxf(a.y, b.y)) + Vector2(reach, reach)
		var i0: = _cx(lo.x)
		var i1: = _cx(hi.x)
		var j0: = _cz(lo.y)
		var j1: = _cz(hi.y)
		for tj in range(j0 / TILE, j1 / TILE + 1):
			for ti in range(i0 / TILE, i1 / TILE + 1):
				_tile[tj * _tn + ti] = 1
		var ab: = b - a
		var l2: = maxf(ab.length_squared(), 1e-06)
		var along: = ab / sqrt(l2)
		for gj in range(j0, j1 + 1):
			for gi in range(i0, i1 + 1):
				var p: = _cell_world(gi, gj)
				var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
				var d: = p.distance_to(a + ab * t)
				var c: = gj * _n + gi
				if d >= absf(_sd[c]):
					continue
				var at_sea: = _sd[c] < 0.0
				_sd[c] = - d if at_sea else d
				_flx[c] = along.x
				_flz[c] = along.y
				if at_sea:
					_dep[c] = _sea_depth(d)




func _sea_depth(d: float) -> float:
	var f: = clampf(d / SEA_SHELF, 0.0, 1.0)
	return SEA_DEEP * pow(f, 0.8)










func _channel_depth(f: float, hw: float) -> float:
	var scale: = clampf(hw / HW_MOUTH, 0.42, 1.0)
	var d: = (WATER_Y - BED_DEEP) * scale





















	var beach: = smoothstep(0.0, BEACH, 1.0 - f)
	return maxf(d * sqrt(maxf(1.0 - f * f, 0.0)) * beach, 0.0)











const DEP_RANGE: = 6.0

func _upload_depth() -> void :
	if _dep.is_empty():
		return
	_dep_img = _depth_image()
	_dep_tex = ImageTexture.create_from_image(_dep_img)





func _depth_image() -> Image:
	var f: = PackedFloat32Array()
	f.resize(_n * _n * 2)
	for k in _n * _n:
		f[k * 2] = clampf(_dep[k] / DEP_RANGE, 0.0, 1.0)
		f[k * 2 + 1] = clampf( - _sd[k] - FREE_OVER, 0.0, FREE_MAX)
	for sp: PackedFloat32Array in _spans:
		_stamp_span(f, sp)
	return Image.create_from_data(_n, _n, false, Image.FORMAT_RGF, f.to_byte_array())













static var old_refl_skip: bool = UserArgs.args.has("--oldreflskip")
const FREE_OVER: = 7.2
const FREE_MAX: = 16.0

const SPAN_PAD: = 7.0


var _spans: Array[PackedFloat32Array] = []



const LIVE_SPANS: = 8
var _live_spans: Array[PackedFloat32Array] = []

var _depth_final: = false




func note_span(o: Vector2, ax: Vector2, half_len: float, half_w: float, live: = false) -> void :
	var a: = ax.normalized() if ax.length_squared() > 1e-06 else Vector2(1.0, 0.0)
	var sp: = PackedFloat32Array([o.x, o.y, a.x, a.y, half_len, half_w])
	if not (live or _depth_final):
		_spans.append(sp)
		return

	if _live_spans.size() >= LIVE_SPANS:
		_live_spans.remove_at(0)
	_live_spans.append(sp)
	_push_live_spans()


func _push_live_spans() -> void :
	if _mat_surface == null:
		return
	var sa: Array[Vector4] = []
	var sb: Array[Vector4] = []
	for k in LIVE_SPANS:
		if k < _live_spans.size():
			var sp: PackedFloat32Array = _live_spans[k]
			sa.append(Vector4(sp[0], sp[1], sp[2], sp[3]))
			sb.append(Vector4(sp[4], sp[5], 0.0, 0.0))
		else:
			sa.append(Vector4(0.0, 0.0, 1.0, 0.0))
			sb.append(Vector4.ZERO)
	_mat_surface.set_shader_parameter("live_span_a", sa)
	_mat_surface.set_shader_parameter("live_span_b", sb)
	_mat_surface.set_shader_parameter("live_spans", _live_spans.size())
	_mat_surface.set_shader_parameter("refl_span_pad", SPAN_PAD)




func _stamp_span(f: PackedFloat32Array, sp: PackedFloat32Array) -> void :
	var o: = Vector2(sp[0], sp[1])
	var a: = Vector2(sp[2], sp[3])
	var b: = Vector2( - a.y, a.x)
	var hl: float = sp[4]
	var hw: float = sp[5]
	var reach: = hl + hw + SPAN_PAD + FREE_MAX
	var i0: = _cx(o.x - reach)
	var i1: = _cx(o.x + reach)
	var j0: = _cz(o.y - reach)
	var j1: = _cz(o.y + reach)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var q: = _cell_world(i, j) - o
			var dx: = maxf(absf(q.dot(a)) - hl, 0.0)
			var dz: = maxf(absf(q.dot(b)) - hw, 0.0)
			var d: = maxf(sqrt(dx * dx + dz * dz) - SPAN_PAD, 0.0)
			var k: = (j * _n + i) * 2 + 1
			if d < f[k]:
				f[k] = d











func shoal(p: Vector2, radius: float, top_y: float) -> void :
	if _dep.is_empty() or radius <= 0.0:
		return
	_blocks_ok = false
	var i0: = _cx(p.x - radius)
	var i1: = _cx(p.x + radius)
	var j0: = _cz(p.y - radius)
	var j1: = _cz(p.y + radius)
	var want: float = maxf(WATER_Y - top_y, 0.0)
	for j in range(j0, j1 + 1):
		for i in range(i0, i1 + 1):
			var q: = _cell_world(i, j)
			var d: = q.distance_to(p)
			if d > radius:
				continue


			var f: = clampf(d / radius, 0.0, 1.0)














			var cover: = clampf(radius / (CELL * 0.72), 0.0, 1.0)
			var k: = j * _n + i
			var here: = lerpf(_dep[k], want, cover * (1.0 - f * f))
			_dep[k] = minf(_dep[k], here)



func refresh_depth() -> void :
	_upload_depth()
	if _mat_surface != null:
		_mat_surface.set_shader_parameter("water_dep", _dep_tex)


func _cx(x: float) -> int:
	return clampi(int(floor((x - _origin) / CELL)), 0, _n - 1)


func _cz(z: float) -> int:
	return clampi(int(floor((z - _origin) / CELL)), 0, _n - 1)


func _cell_world(i: int, j: int) -> Vector2:
	return Vector2(_origin + (float(i) + 0.5) * CELL, 
		_origin + (float(j) + 0.5) * CELL)









func edge_at(p: Vector2) -> float:
	return _sample(_sd, p, SD_RANGE)



func depth_at(p: Vector2) -> float:
	return _sample(_dep, p, 0.0)



func _flow_at(p: Vector2) -> Vector2:
	var f: = Vector2(_sample(_flx, p, 1.0), _sample(_flz, p, 0.0))
	return f.normalized() if f.length_squared() > 1e-06 else Vector2(1.0, 0.0)


func _sample(src: PackedFloat32Array, p: Vector2, outside: float) -> float:
	if src.is_empty():
		return outside
	var fx: = (p.x - _origin) / CELL - 0.5
	var fz: = (p.y - _origin) / CELL - 0.5
	var i: = int(floor(fx))
	var j: = int(floor(fz))
	if i < 0 or j < 0 or i >= _n - 1 or j >= _n - 1:
		return outside
	var tx: = fx - float(i)
	var tz: = fz - float(j)
	var a: float = src[j * _n + i]
	var b: float = src[j * _n + i + 1]
	var c: float = src[(j + 1) * _n + i]
	var d: float = src[(j + 1) * _n + i + 1]
	return lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)






func grid_span() -> Vector2:
	return Vector2(_origin, _origin + float(_n) * CELL)







func edge_texture() -> ImageTexture:
	if _sd.is_empty():
		return null
	var img: = Image.create_from_data(_n, _n, false, Image.FORMAT_RF, _sd.to_byte_array())
	return ImageTexture.create_from_image(img)





func held(p: Vector2) -> Vector2:


	var lo: = _origin + CELL * 0.5 + 0.001
	var hi: = _origin + (float(_n) - 0.5) * CELL - 0.001
	return Vector2(clampf(p.x, lo, hi), clampf(p.y, lo, hi))



func wet(p: Vector2, pad: = 0.0) -> bool:
	return edge_at(p) < pad



func has_water() -> bool:
	return not rivers.is_empty() or not coast.is_empty()







func rect_dry(r: Rect2, pad: float) -> bool:
	if not has_water():
		return true
	var pts: = [r.position, Vector2(r.end.x, r.position.y), 
		Vector2(r.position.x, r.end.y), r.end, r.get_center()]
	for q: Vector2 in pts:
		if edge_at(q) < pad:
			return false
	return true











func ground_y(p: Vector2) -> float:
	var e: = edge_at(p)
	if e <= 0.0:
		return SHORE_Y - depth_at(p)
	var run: = BANK_RUN + _crest_at(p)
	if e >= run:
		return LIP_Y
	return lerpf(SHORE_Y, LIP_Y, bank_rise(e / run))







func apron_at(p: Vector2) -> bool:
	if not has_water() or _n <= 0:
		return false
	var i: = floori((p.x - _origin) / CELL)
	var j: = floori((p.y - _origin) / CELL)
	if i < 0 or j < 0 or i >= _n or j >= _n or not _cell_live(i, j):
		return false
	var reach: = HOLE_PAD + CELL * 1.5
	for c: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 1)]:
		var q: = Vector2(_origin + float(i + c.x) * CELL, _origin + float(j + c.y) * CELL)
		if edge_at(held(q) if open_edge else q) < reach:
			return true
	return false




func _crest_at(p: Vector2) -> float:
	var raw: = sin(p.x * 0.0729 - p.y * 0.0518 + 1.13)\
	+ sin(p.x * 0.0231 + p.y * 0.0197 + 2.6) * 0.55
	return raw / 1.55 * 0.9 - 0.5






static func bank_rise(f: float) -> float:
	f = clampf(f, 0.0, 1.0)
	var x0: = 0.0
	var y0: = 0.0
	for k in range(BANK_ROWS.size() - 1, -1, -1):
		var q: Vector2 = BANK_ROWS[k]
		if f <= q.x:
			return lerpf(y0, q.y, (f - x0) / maxf(q.x - x0, 0.0001))
		x0 = q.x
		y0 = q.y
	return lerpf(y0, 1.0, (f - x0) / maxf(1.0 - x0, 0.0001))



func clearance(y: float) -> float:
	return y - WATER_Y









func deck_holes() -> Array[Rect2]:
	return _holes












func _mesh_holes() -> void :






















	var cn: = _n + 1
	var corner: = PackedFloat32Array()
	corner.resize(cn * cn)
	corner.fill(SD_RANGE)
	var live: = _live_corners()
	for j in cn:
		var cs: = _corner_spans(live, j)
		for si in range(0, cs.size(), 2):
			for i in range(cs[si], cs[si + 1]):
				var acc: = 0.0
				for dj in 2:
					for di in 2:
						var ci: = clampi(i + di - 1, 0, _n - 1)
						var cj: = clampi(j + dj - 1, 0, _n - 1)
						acc += _sd[cj * _n + ci]
				corner[j * cn + i] = acc * 0.25
	_holes = _mesh_cells( func(k: int) -> bool:
		var i: = k % _n
		var j: = k / _n
		return corner[j * cn + i] < HOLE_PAD\
		and corner[j * cn + i + 1] < HOLE_PAD\
		and corner[(j + 1) * cn + i] < HOLE_PAD\
		and corner[(j + 1) * cn + i + 1] < HOLE_PAD)











func wade_blocks() -> Array[Rect2]:
	_mesh_blocks()
	return _wade_cache











func land_at(p: Vector2) -> int:
	if _sd.is_empty():
		return 0
	if _land.is_empty():
		_label_land()
	var i: = clampi(int(floor((p.x - _origin) / (CELL * LAND_STRIDE))), 0, _ln - 1)
	var j: = clampi(int(floor((p.y - _origin) / (CELL * LAND_STRIDE))), 0, _ln - 1)
	var k: = j * _ln + i
	if _land[k] >= 0:
		return _land[k]


	if edge_at(p) <= 0.0:
		return -1



	if old_bank_land:
		for r in range(1, 3):
			for dj in range( - r, r + 1):
				for di in range( - r, r + 1):
					var ii: = clampi(i + di, 0, _ln - 1)
					var jj: = clampi(j + dj, 0, _ln - 1)
					if _land[jj * _ln + ii] >= 0:
						return _land[jj * _ln + ii]
		return -1
	var best: = -1
	var best_d: = INF
	var side: = CELL * LAND_STRIDE
	for dj in range(-2, 3):
		for di in range(-2, 3):
			var ii: = i + di
			var jj: = j + dj
			if ii < 0 or jj < 0 or ii >= _ln or jj >= _ln or _land[jj * _ln + ii] < 0:
				continue
			var c: = Vector2(_origin + (float(ii) + 0.5) * side, _origin + (float(jj) + 0.5) * side)
			var d: = p.distance_squared_to(c)
			if d < best_d and dry_between(p, c):
				best_d = d
				best = _land[jj * _ln + ii]
	if best >= 0:
		return best
	for dj in range(-2, 3):
		for di in range(-2, 3):
			var ii: = i + di
			var jj: = j + dj
			if ii < 0 or jj < 0 or ii >= _ln or jj >= _ln or _land[jj * _ln + ii] < 0:
				continue
			var d: = p.distance_squared_to(Vector2(_origin + (float(ii) + 0.5) * side, _origin + (float(jj) + 0.5) * side))
			if d < best_d:
				best_d = d
				best = _land[jj * _ln + ii]
	return best



func dry_between(a: Vector2, b: Vector2) -> bool:
	var n: = maxi(int(ceil(a.distance_to(b) / 1.5)), 1)
	for k in n + 1:
		if depth_at(a.lerp(b, float(k) / float(n))) > WADE_DEPTH:
			return false
	return true


const LAND_STRIDE: = 2
static var old_bank_land: bool = UserArgs.args.has("--oldbankland")

static var old_land_edge: = UserArgs.args.has("--oldlandedge")
var _land: = PackedInt32Array()
var _ln: = 0








func land_path(from: Vector2, to: Vector2, keep: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var land: = land_at(from)
	if land < 0 or land != land_at(to):
		return out
	var cs: = CELL * LAND_STRIDE
	var g: = AStarGrid2D.new()
	g.region = Rect2i(0, 0, _ln, _ln)
	g.cell_size = Vector2(cs, cs)
	g.offset = Vector2(_origin + cs * 0.5, _origin + cs * 0.5)
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	g.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	g.update()
	for j in _ln:
		for i in _ln:
			var c: = Vector2(_origin + (float(i) + 0.5) * cs, _origin + (float(j) + 0.5) * cs)
			if _land[j * _ln + i] != land or edge_at(c) < keep\
			or absf(c.x) > half - 2.0 or absf(c.y) > half - 2.0:
				g.set_point_solid(Vector2i(i, j), true)
	var a: = _open_cell(g, from)
	var b: = _open_cell(g, to)
	if a.x < 0 or b.x < 0:
		return out
	var ids: Array[Vector2i] = g.get_id_path(a, b)
	if ids.is_empty():
		return out
	var raw: = PackedVector2Array([from])
	for id in ids:
		raw.append(Vector2(_origin + (float(id.x) + 0.5) * cs, _origin + (float(id.y) + 0.5) * cs))
	raw.append(to)
	return _chaikin(_simplify(raw, cs * 1.4), 2)


func _open_cell(g: AStarGrid2D, p: Vector2) -> Vector2i:
	var cs: = CELL * LAND_STRIDE
	var i: = clampi(int(floor((p.x - _origin) / cs)), 0, _ln - 1)
	var j: = clampi(int(floor((p.y - _origin) / cs)), 0, _ln - 1)
	for r in range(0, 5):
		for dj in range( - r, r + 1):
			for di in range( - r, r + 1):
				var c: = Vector2i(clampi(i + di, 0, _ln - 1), clampi(j + dj, 0, _ln - 1))
				if not g.is_point_solid(c):
					return c
	return Vector2i(-1, -1)



static func _simplify(pts: PackedVector2Array, tol: float) -> PackedVector2Array:
	if pts.size() < 3:
		return pts
	var keep: = PackedByteArray()
	keep.resize(pts.size())
	keep.fill(0)
	keep[0] = 1
	keep[pts.size() - 1] = 1
	var stack: Array[Vector2i] = [Vector2i(0, pts.size() - 1)]
	while not stack.is_empty():
		var seg: Vector2i = stack.pop_back()
		var a: Vector2 = pts[seg.x]
		var b: Vector2 = pts[seg.y]
		var far: = -1.0
		var at: = -1
		for k in range(seg.x + 1, seg.y):
			var d: = Arena._closest_on(pts[k], a, b).distance_to(pts[k])
			if d > far:
				far = d
				at = k
		if at >= 0 and far > tol:
			keep[at] = 1
			stack.append(Vector2i(seg.x, at))
			stack.append(Vector2i(at, seg.y))
	var out: = PackedVector2Array()
	for k in pts.size():
		if keep[k] == 1:
			out.append(pts[k])
	return out




static func _chaikin(pts: PackedVector2Array, rounds: int) -> PackedVector2Array:
	var p: = pts
	for r in rounds:
		if p.size() < 3:
			return p
		var q: = PackedVector2Array([p[0]])
		for k in range(p.size() - 1):
			q.append(p[k].lerp(p[k + 1], 0.25))
			q.append(p[k].lerp(p[k + 1], 0.75))
		q.append(p[p.size() - 1])
		p = q
	return p


func _label_land() -> void :
	_ln = int(ceil(float(_n) / float(LAND_STRIDE)))
	_land.resize(_ln * _ln)
	_land.fill(-2)
	for j in _ln:

		var spans: = _row_spans(j * LAND_STRIDE)
		for si in range(0, spans.size(), 2):
			for i in range(spans[si] / LAND_STRIDE, mini((spans[si + 1] + LAND_STRIDE - 1) / LAND_STRIDE, _ln)):
				var p: = Vector2(_origin + (float(i) + 0.5) * CELL * LAND_STRIDE, 
					_origin + (float(j) + 0.5) * CELL * LAND_STRIDE)



				if edge_at(held(p) if open_edge and not old_land_edge else p) <= 0.0:
					_land[j * _ln + i] = -1
	var next: = 0
	var stack: = PackedInt32Array()
	for k0 in _ln * _ln:
		if _land[k0] != -2:
			continue
		_land[k0] = next
		stack.append(k0)
		while not stack.is_empty():
			var k: = stack[stack.size() - 1]
			stack.resize(stack.size() - 1)
			var i: = k % _ln
			var j: = k / _ln
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), 
					Vector2i(0, -1)]:
				var ii: = i + d.x
				var jj: = j + d.y
				if ii < 0 or jj < 0 or ii >= _ln or jj >= _ln:
					continue
				var kk: = jj * _ln + ii
				if _land[kk] == -2:
					_land[kk] = next
					stack.append(kk)
		next += 1








const HULL_KEEP: = BANK_RUN + 1.9

func bank_blocks() -> Array[Rect2]:
	_mesh_blocks()
	return _bank_cache





var _bank_veh: Array = []
var _bank_veh_ok: = false

func bank_veh_blocks() -> Array:
	_mesh_blocks()
	if not _bank_veh_ok:
		_bank_veh = []
		for r: Rect2 in _bank_cache:
			_bank_veh.append({"veh_only": r})
		_bank_veh_ok = true
	return _bank_veh




func prepare_blocks() -> void :
	_mesh_blocks()




func _mesh_blocks() -> void :
	if _blocks_ok:
		return
	_blocks_ok = true
	_bank_veh_ok = false
	_wade_cache = _mesh_cells( func(k: int) -> bool: return _dep[k] > WADE_DEPTH)
	_bank_cache = _mesh_cells( func(k: int) -> bool:
		return _sd[k] < HULL_KEEP and _dep[k] <= WADE_DEPTH)





func _mesh_cells(want: Callable) -> Array[Rect2]:
	var out: Array[Rect2] = []
	if _sd.is_empty():
		return out
	var used: = PackedByteArray()
	used.resize(_n * _n)
	used.fill(0)
	for j in _n:
		var spans: = _row_spans(j)
		for si in range(0, spans.size(), 2):
			for i in range(spans[si], spans[si + 1]):
				var k: = j * _n + i
				if used[k] == 1 or not want.call(k):
					continue
				var w: = 1
				while i + w < _n and used[j * _n + i + w] == 0\
				and want.call(j * _n + i + w):
					w += 1
				var h: = 1
				while j + h < _n:
					var ok: = true
					for c in w:
						var q: = (j + h) * _n + i + c
						if used[q] == 1 or not want.call(q):
							ok = false
							break
					if not ok:
						break
					h += 1
				for dj in h:
					for di in w:
						used[(j + dj) * _n + i + di] = 1
				var x0: = _origin + float(i) * CELL
				var z0: = _origin + float(j) * CELL
				out.append(Rect2(x0, z0, float(w) * CELL, float(h) * CELL))
	return out











func _mesh_bed() -> void :
	_bed_data()
	_make_bed()



func _bed_data() -> void :

















	var bed_v: = PackedVector3Array()
	var bed_n: = PackedVector3Array()
	var bed_c: = PackedColorArray()
	var bank_v: = PackedVector3Array()
	var bank_n: = PackedVector3Array()
	var bank_c: = PackedColorArray()
	var pal: Dictionary = PALETTE.get(style, PALETTE[MatchConfig.Style.DESERT])
	var bank_col: Color = pal.bank
	var bed_col: Color = pal.bed



	var cn: = _n + 1
	var hy: = PackedFloat32Array()
	hy.resize(cn * cn)

	hy.fill(LIP_Y)
	var ee: = PackedFloat32Array()
	ee.resize(cn * cn)
	ee.fill(SD_RANGE)
	var live: = _live_corners()
	for j in cn:
		var cs: = _corner_spans(live, j)
		for si in range(0, cs.size(), 2):
			for i in range(cs[si], cs[si + 1]):
				var p: = Vector2(_origin + float(i) * CELL, _origin + float(j) * CELL)


				var q: = held(p) if open_edge else p
				ee[j * cn + i] = edge_at(q)
				hy[j * cn + i] = ground_y(q)
	var nrm: = PackedVector3Array()
	nrm.resize(cn * cn)
	for j in cn:
		var cs: = _corner_spans(live, j)
		for si in range(0, cs.size(), 2):
			for i in range(cs[si], cs[si + 1]):
				var hl: float = hy[j * cn + maxi(i - 1, 0)]
				var hr: float = hy[j * cn + mini(i + 1, cn - 1)]
				var hd: float = hy[maxi(j - 1, 0) * cn + i]
				var hu: float = hy[mini(j + 1, cn - 1) * cn + i]
				nrm[j * cn + i] = Vector3(hl - hr, CELL * 2.0, hd - hu).normalized()



	var reach: = HOLE_PAD + CELL * 1.5
	var open_sea: = not coast.is_empty()




	var sq: = BED_SQUARE if (half > BELT_CHUNK_FROM and bed_squares) else maxi(_n, 1)
	var nsq: = maxi(1, ceili(float(_n) / float(sq)))
	var row_spans: Array = []
	for tj in maxi(1, ceili(float(_n) / float(TILE))):
		row_spans.append(_row_spans(tj * TILE))
	var runs: = PackedInt32Array()
	var run_at: = PackedInt32Array()
	for sz in nsq:
		for sx in nsq:
			run_at.append(runs.size())
			for rj in range(sz * sq, mini((sz + 1) * sq, _n)):
				var rs: PackedInt32Array = row_spans[rj / TILE]
				for si in range(0, rs.size(), 2):
					var a0: = maxi(rs[si], sx * sq)
					var a1: = mini(rs[si + 1], (sx + 1) * sq)
					if a1 > a0:
						runs.append(rj)
						runs.append(a0)
						runs.append(a1)
	run_at.append(runs.size())
	_bed_cuts = PackedInt32Array()
	_bank_cuts = PackedInt32Array()
	for sqk in run_at.size() - 1:
		_bed_cuts.append(bed_v.size())
		_bank_cuts.append(bank_v.size())
		for ri in range(run_at[sqk], run_at[sqk + 1], 3):
			var j: = runs[ri]
			for i in range(runs[ri + 1], runs[ri + 2]):
				var ka: = j * cn + i
				var kb: = ka + 1
				var kc: = ka + cn + 1
				var kd: = ka + cn
				if minf(minf(ee[ka], ee[kb]), minf(ee[kc], ee[kd])) >= reach:
					continue

				if open_sea and maxf(maxf(ee[ka], ee[kb]), maxf(ee[kc], ee[kd])) <= - SEA_OPEN:
					continue
				var pa: = Vector3(_origin + float(i) * CELL, hy[ka], _origin + float(j) * CELL)
				var pb: = Vector3(pa.x + CELL, hy[kb], pa.z)
				var pc: = Vector3(pa.x + CELL, hy[kc], pa.z + CELL)
				var pd: = Vector3(pa.x, hy[kd], pa.z + CELL)


				var tris: Array
				if absf(hy[ka] - hy[kc]) <= absf(hy[kb] - hy[kd]):
					tris = [[pa, pb, pc, ka, kb, kc], [pa, pc, pd, ka, kc, kd]]
				else:
					tris = [[pa, pb, pd, ka, kb, kd], [pb, pc, pd, kb, kc, kd]]
				for t: Array in tris:



					var q: Array = [t[0], t[1], t[2]]
					var qn: Array = [nrm[int(t[3])], nrm[int(t[4])], nrm[int(t[5])]]
					var below: = 0
					for k in 3:
						if (q[k] as Vector3).y < SPLIT_Y:
							below += 1
					if below == 0 or below == 3:
						var dry: = below == 0
						var mid_y: = ((q[0] as Vector3).y + (q[1] as Vector3).y
							+ (q[2] as Vector3).y) / 3.0
						_tri(bank_v if dry else bed_v, bank_n if dry else bed_n, 
							bank_c if dry else bed_c, q[0], q[1], q[2], qn[0], qn[1], 
							qn[2], _earth_col(mid_y, bank_col, bed_col))
						continue


					var lone: = 0
					for k in 3:
						var a_below: bool = (q[k] as Vector3).y < SPLIT_Y
						var b_below: bool = (q[(k + 1) % 3] as Vector3).y < SPLIT_Y
						var c_below: bool = (q[(k + 2) % 3] as Vector3).y < SPLIT_Y
						if a_below != b_below and a_below != c_below:
							lone = k
					var a: Vector3 = q[lone]
					var b: Vector3 = q[(lone + 1) % 3]
					var c: Vector3 = q[(lone + 2) % 3]
					var na: Vector3 = qn[lone]
					var nb: Vector3 = qn[(lone + 1) % 3]
					var nc: Vector3 = qn[(lone + 2) % 3]
					var tb: = (SPLIT_Y - a.y) / (b.y - a.y)
					var tc: = (SPLIT_Y - a.y) / (c.y - a.y)
					var ab: = a.lerp(b, tb)
					var ac: = a.lerp(c, tc)
					var nab: = na.lerp(nb, tb).normalized()
					var nac: = na.lerp(nc, tc).normalized()
					var lone_dry: = a.y >= SPLIT_Y
					var dry_col: = _earth_col(SPLIT_Y + 0.02, bank_col, bed_col)
					var wet_col: = _earth_col(SPLIT_Y - 0.02, bank_col, bed_col)
					var lv: = bank_v if lone_dry else bed_v
					var ln: = bank_n if lone_dry else bed_n
					var lc: = bank_c if lone_dry else bed_c
					var ov: = bed_v if lone_dry else bank_v
					var on: = bed_n if lone_dry else bank_n
					var oc: = bed_c if lone_dry else bank_c
					_tri(lv, ln, lc, a, ab, ac, na, nab, nac, 
						dry_col if lone_dry else wet_col)
					_tri(ov, on, oc, ab, b, c, nab, nb, nc, 
						wet_col if lone_dry else dry_col)
					_tri(ov, on, oc, ab, c, ac, nab, nc, nac, 
						wet_col if lone_dry else dry_col)

	_bed_cuts.append(bed_v.size())
	_bank_cuts.append(bank_v.size())
	_bed_v = bed_v
	_bed_n = bed_n
	_bed_c = bed_c
	_bank_v = bank_v
	_bank_n = bank_n
	_bank_c = bank_c






func _make_bed() -> void :
	if not coast.is_empty():
		_make_abyss()
	var bed_v: = _bed_v
	var bank_v: = _bank_v
	if bed_v.is_empty() and bank_v.is_empty():
		return

	_mat_bed = _bed_material()
	_bed = _bed_node("WaterBed", bed_v, _bed_n, _bed_c, _bed_cuts, _mat_bed)
	if CampaignBuild.timing:
		await CampaignBuild.point(&"water_bed")

	_bank = _bed_node("WaterBank", bank_v, _bank_n, _bank_c, _bank_cuts, _bed_material())
	if CampaignBuild.timing:
		await CampaignBuild.point(&"water_bed")


	var all: = PackedVector3Array(bed_v)
	all.append_array(bank_v)
	_body = StaticBody3D.new()
	_body.name = "WaterBody"
	_body.collision_layer = 1
	_body.collision_mask = 0



	if half > BELT_CHUNK_FROM:
		var tiles: = {}
		for t in range(0, all.size(), 3):
			var m3: Vector3 = (all[t] + all[t + 1] + all[t + 2]) / 3.0
			var key: = Vector2i(floori(m3.x / BODY_TILE), floori(m3.z / BODY_TILE))
			if not tiles.has(key):
				tiles[key] = PackedVector3Array()
			var f: PackedVector3Array = tiles[key]
			f.append(all[t])
			f.append(all[t + 1])
			f.append(all[t + 2])
			tiles[key] = f
		for key: Vector2i in tiles:
			var shape: = ConcavePolygonShape3D.new()
			shape.set_faces(tiles[key])
			var cs: = CollisionShape3D.new()
			cs.shape = shape
			_body.add_child(cs)
			if CampaignBuild.timing:
				await CampaignBuild.point(&"water_body")
		add_child(_body)
	else:
		var pieces: = 1
		if CampaignBuild.slicing and not old_build:
			pieces = maxi(1, int(ceil(float(all.size() / 3) / float(BODY_PIECE))))
		var per: = int(ceil(float(all.size() / 3) / float(pieces))) * 3
		for k in pieces:
			var shape: = ConcavePolygonShape3D.new()
			shape.set_faces(all.slice(k * per, mini((k + 1) * per, all.size())))
			var cs: = CollisionShape3D.new()
			cs.shape = shape
			_body.add_child(cs)
			if CampaignBuild.timing and pieces > 1:
				await CampaignBuild.point(&"water_body")
		add_child(_body)
	_bed_v = PackedVector3Array()
	_bed_n = PackedVector3Array()
	_bed_c = PackedColorArray()
	_bank_v = PackedVector3Array()
	_bank_n = PackedVector3Array()
	_bank_c = PackedColorArray()




const SPLIT_Y: = WATER_Y - 0.06




func _earth_col(y: float, bank_col: Color, bed_col: Color) -> Color:
	var lin: = _bank_colour(0, 0, y, bank_col, bed_col).srgb_to_linear()
	return Color(lin.r, lin.g, lin.b, TrenchNet.KIND_EARTH)





func _tri(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, 
		nc: Vector3, col: Color) -> void :
	var up: = (b - a).cross(c - a).y > 0.0
	if up:
		v.append(a)
		v.append(c)
		v.append(b)
		n.append(na)
		n.append(nc)
		n.append(nb)
	else:
		v.append(a)
		v.append(b)
		v.append(c)
		n.append(na)
		n.append(nb)
		n.append(nc)
	cl.append(col)
	cl.append(col)
	cl.append(col)









func _bed_node(node_name: String, v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		cuts: PackedInt32Array, mat: Material) -> MeshInstance3D:
	if v.is_empty():
		return null
	if cuts.size() <= 2:
		return _bed_mesh(node_name, v, n, cl, mat)
	var holder: = MeshInstance3D.new()
	holder.name = node_name
	add_child(holder)
	for k in cuts.size() - 1:
		if cuts[k + 1] > cuts[k]:
			_bed_mesh("%s%d" % [node_name, k], v.slice(cuts[k], cuts[k + 1]), n.slice(cuts[k], cuts[k + 1]), 
				cl.slice(cuts[k], cuts[k + 1]), mat, holder)
	return holder


func _bed_mesh(node_name: String, v: PackedVector3Array, 
		n: PackedVector3Array, cl: PackedColorArray, 
		mat: Material, into: Node = null) -> MeshInstance3D:
	if v.is_empty():
		return null
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: = MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = mat


	mi.layers |= ExplosionFX.DECAL_LAYER
	(into if into != null else self).add_child(mi)
	return mi







func _bed_material() -> ShaderMaterial:
	var mat: = ShaderMaterial.new()
	mat.shader = load("res://shaders/trench_surface.gdshader")
	TrenchRuns.skip_to(mat)



	mat.set_shader_parameter("earth_clod", 0.305)
	mat.set_shader_parameter("earth_clod_m", 1.057)
	mat.set_shader_parameter("earth_grit_m", 0.273)
	mat.set_shader_parameter("rough", 1.0)
	mat.set_shader_parameter("spec", 0.381)
	mat.set_shader_parameter("earth_grit", 0.085)
	mat.set_shader_parameter("earth_speck", 0.06)
	mat.set_shader_parameter("earth_bump", 0.34)
	mat.set_shader_parameter("earth_damp", 0.16)
	mat.set_shader_parameter("earth_stone", 0.07)
	mat.set_shader_parameter("earth_dust", 0.04)
	return mat











func set_bank_material(mat: ShaderMaterial) -> void :
	if mat == null or _bank == null or not is_instance_valid(_bank):
		return
	mat.set_shader_parameter("wet_amount", 1.0)
	mat.set_shader_parameter("wet_y", WATER_Y)
	mat.set_shader_parameter("wet_run", WET_RUN)
	var pal: Dictionary = PALETTE.get(style, PALETTE[MatchConfig.Style.DESERT])


	mat.set_shader_parameter("wet_col", COL_WET)


	mat.set_shader_parameter("bank_earth", 1.0)
	mat.set_shader_parameter("bank_earth_col", Color(pal.get("earth", Color(0.3, 0.25, 0.19))))
	_bank.material_override = mat

	for ch in _bank.get_children():
		if ch is MeshInstance3D:
			(ch as MeshInstance3D).material_override = mat











const BANK_ROWS: Array[Vector2] = [
	Vector2(0.86, 0.95), Vector2(0.62, 0.74), Vector2(0.36, 0.36), 
	Vector2(0.14, 0.1), 
]







func _bank_colour(k: int, n: int, y: float, bank_col: Color, 
		bed_col: Color) -> Color:
	if y <= WATER_Y - 0.02:













		var over: = WATER_Y - y
		var edge: = COL_WET.lerp(bed_col, clampf(over / 0.16, 0.0, 1.0))
		var deep: = clampf(over / 2.2, 0.0, 1.0)
		return edge.lerp(bed_col.darkened(0.3), deep)



	var wet: = clampf((y - WATER_Y) / WET_RUN, 0.0, 1.0)
	return COL_WET.lerp(bank_col, wet * wet * (3.0 - 2.0 * wet))


func _quad(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		a: Vector3, b: Vector3, c: Vector3, d: Vector3, col: Color, 
		want: Vector3) -> void :
	var fn: = (b - a).cross(d - a)
	if fn.length_squared() < 1e-12:
		return
	fn = fn.normalized()
	var flip: = fn.dot(want) < 0.0
	if flip:
		fn = - fn


	var shade: = 0.78 + 0.22 * clampf(fn.dot(Vector3(0.35, 0.86, 0.36)), 0.0, 1.0)








	var lin: = Color(col.r * shade, col.g * shade, col.b * shade).srgb_to_linear()
	var fc: = Color(lin.r, lin.g, lin.b, TrenchNet.KIND_EARTH)






	var order: Array = [a, b, c, a, c, d] if flip else [d, c, b, d, b, a]
	for p: Vector3 in order:
		v.append(p)
		n.append(fn)
		cl.append(fc)











func _mesh_surface() -> void :
	_surface_data()
	_make_surface()



func _surface_data() -> void :
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var uv: = PackedVector2Array()








	var cn: = _n + 1
	var s2: = 2


	var open_t: = _open_tiles() if sea_tiles else PackedByteArray()
	for j in range(0, _n, s2):
		var spans: = _row_spans(j)
		for si in range(0, spans.size(), 2):
			for i in range(spans[si], spans[si + 1], s2):
				if not open_t.is_empty() and open_t[(j / TILE) * _tn + i / TILE] == 1:
					continue
				var i1: = mini(i + s2, _n)
				var j1: = mini(j + s2, _n)
				var cs: Array = [Vector2i(i, j), Vector2i(i1, j), Vector2i(i1, j1), 
					Vector2i(i, j1)]
				var near: = INF
				var pts: Array = []
				var cols: Array = []
				for c: Vector2i in cs:
					var p: = Vector2(_origin + float(c.x) * CELL, _origin + float(c.y) * CELL)

					var q: = held(p) if open_edge else p
					var e: = edge_at(q)
					near = minf(near, e)
					pts.append(Vector3(p.x, WATER_Y, p.y))
					var fl: = _flow_at(q)
					var open: = clampf( - e / 4.0, 0.0, 1.0)
					open = open * open * (3.0 - 2.0 * open)
					cols.append(Color(fl.x * 0.5 + 0.5, fl.y * 0.5 + 0.5, open, 0.0))
				if near >= TUCK:
					continue
				_quad_c(v, n, cl, uv, pts[0], pts[1], pts[2], pts[3], 
					cols[0], cols[1], cols[2], cols[3])
	for tj in _tn:
		for ti in _tn:
			if open_t.is_empty() or open_t[tj * _tn + ti] == 0:
				continue
			var i0: = ti * TILE
			var j0: = tj * TILE
			var i1: = mini((ti + 1) * TILE, _n)
			var j1: = mini((tj + 1) * TILE, _n)
			var oc: = Color(1.0, 0.5, 1.0, 0.0)



			var ring: = PackedVector3Array()
			for i in _steps(i0, i1, s2):
				ring.append(_cell_pt(i, j0))
			for j in _steps(j0, j1, s2):
				ring.append(_cell_pt(i1, j))
			for i in _steps(i1, i0, s2):
				ring.append(_cell_pt(i, j1))
			for j in _steps(j1, j0, s2):
				ring.append(_cell_pt(i0, j))
			var mid: = (_cell_pt(i0, j0) + _cell_pt(i1, j1)) * 0.5
			_fan_c(v, n, cl, uv, mid, ring, oc)
	_sf_v = v
	_sf_n = n
	_sf_c = cl
	_sf_uv = uv




func _open_tiles() -> PackedByteArray:
	var out: = PackedByteArray()
	if coast.is_empty():
		return out
	out.resize(_tn * _tn)
	out.fill(0)
	for tj in _tn:
		for ti in _tn:
			if _tile[tj * _tn + ti] == 0:
				continue
			var all_open: = true
			for j in range(tj * TILE, mini((tj + 1) * TILE, _n)):
				for i in range(ti * TILE, mini((ti + 1) * TILE, _n)):
					if _sd[j * _n + i] > - SEA_OPEN:
						all_open = false
						break
				if not all_open:
					break
			if all_open:
				out[tj * _tn + ti] = 1
	return out



func _make_surface() -> void :
	var v: = _sf_v
	var n: = _sf_n
	var cl: = _sf_c
	var uv: = _sf_uv
	_sf_v = PackedVector3Array()
	_sf_n = PackedVector3Array()
	_sf_c = PackedColorArray()
	_sf_uv = PackedVector2Array()
	if v.is_empty():
		return

	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	arr[Mesh.ARRAY_TEX_UV] = uv
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)

	_mat_surface = ShaderMaterial.new()
	_mat_surface.shader = surface_shader(true)





	_mat_surface.render_priority = -50
	var pal: Dictionary = PALETTE.get(style, PALETTE[MatchConfig.Style.DESERT])
	_mat_surface.set_shader_parameter("deep_tint", pal.deep)
	_mat_surface.set_shader_parameter("mid_tint", pal.mid)
	_mat_surface.set_shader_parameter("shallow_tint", pal.shallow)
	_mat_surface.set_shader_parameter("absorb", pal.absorb as Vector3)
	_mat_surface.set_shader_parameter("clarity", float(pal.clarity))



	_mat_surface.set_shader_parameter("water_dep", _dep_tex)
	_mat_surface.set_shader_parameter("water_half", 
		float(_n) * CELL * 0.5)
	_mat_surface.set_shader_parameter("water_range", DEP_RANGE)
	_apply_quality()
	_apply_sun()

	_surface = MeshInstance3D.new()
	_surface.name = "WaterSurface"
	_surface.mesh = mesh
	_surface.material_override = _mat_surface



	_surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_surface)
	if not coast.is_empty():
		_make_far_sea()
	_claim_level()






func _make_far_sea() -> void :
	var span: = grid_span()
	var lo: = span.x
	var hi: = span.y
	var r: = FarGround.REACH
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var uv: = PackedVector2Array()
	var oc: = Color(1.0, 0.5, 1.0, 0.0)
	var y: = WATER_Y



	var ks: = _steps(0, _n, 2)
	ks.append(_n)
	for k in ks.size() - 1:
		var a: = _origin + float(ks[k]) * CELL
		var b: = _origin + float(ks[k + 1]) * CELL
		_quad_c(v, n, cl, uv, Vector3(lo - r, y, a), Vector3(lo, y, a), Vector3(lo, y, b), Vector3(lo - r, y, b), oc, oc, oc, oc)
		_quad_c(v, n, cl, uv, Vector3(hi, y, a), Vector3(hi + r, y, a), Vector3(hi + r, y, b), Vector3(hi, y, b), oc, oc, oc, oc)
		_quad_c(v, n, cl, uv, Vector3(a, y, lo - r), Vector3(b, y, lo - r), Vector3(b, y, lo), Vector3(a, y, lo), oc, oc, oc, oc)
		_quad_c(v, n, cl, uv, Vector3(a, y, hi), Vector3(b, y, hi), Vector3(b, y, hi + r), Vector3(a, y, hi + r), oc, oc, oc, oc)
	for q: Array in [[lo - r, lo, lo - r, lo], [hi, hi + r, lo - r, lo], [lo - r, lo, hi, hi + r], [hi, hi + r, hi, hi + r]]:
		var x0: float = q[0]
		var x1: float = q[1]
		var z0: float = q[2]
		var z1: float = q[3]
		_quad_c(v, n, cl, uv, Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1), oc, oc, oc, oc)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	arr[Mesh.ARRAY_TEX_UV] = uv
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: = MeshInstance3D.new()
	mi.name = "FarSea"
	mi.mesh = mesh
	mi.material_override = _mat_surface
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)





func _make_abyss() -> void :
	var y: = SHORE_Y - SEA_DEEP - ABYSS_UNDER
	var span: = grid_span()
	var size: = span.y - span.x
	var pm: = PlaneMesh.new()



	pm.size = Vector2(size, size) + Vector2.ONE * FarGround.REACH * 2.0
	var mat: = StandardMaterial3D.new()
	var pal: Dictionary = PALETTE.get(style, PALETTE[MatchConfig.Style.DESERT])
	mat.albedo_color = (pal.bed as Color).darkened(0.55)
	mat.roughness = 1.0
	_abyss = MeshInstance3D.new()
	_abyss.name = "SeaFloor"
	_abyss.mesh = pm
	_abyss.material_override = mat
	_abyss.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_abyss.position = Vector3((span.x + span.y) * 0.5, y, (span.x + span.y) * 0.5)
	add_child(_abyss)
	var q: = size * 0.5
	for k in 4:
		var body: = StaticBody3D.new()
		body.name = "SeaFloorBody%d" % k
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = Vector3(span.x + q * (0.5 + float(k % 2)), y - 0.5, span.x + q * (0.5 + float(k / 2)))
		var cs: = CollisionShape3D.new()
		var box: = BoxShape3D.new()
		box.size = Vector3(q, 1.0, q)
		cs.shape = box
		body.add_child(cs)
		add_child(body)
		_abyss_bodies.append(body)










const LEVEL_GLOBAL: = &"water_level"
const NO_LEVEL: = -100000.0


static var _level_owner: WaterNet = null


func _claim_level() -> void :

	if UserArgs.args.has("--nolensfade"):
		return
	_level_owner = self
	RenderingServer.global_shader_parameter_set(LEVEL_GLOBAL, WATER_Y)


func _enter_tree() -> void :
	if _surface != null and _level_owner == null:
		_claim_level()


func _exit_tree() -> void :
	if _level_owner == self:
		_level_owner = null
		RenderingServer.global_shader_parameter_set(LEVEL_GLOBAL, NO_LEVEL)






const SURF_ACROSS: = 3.0
const SURF_STEP: = 3.0



const TUCK: = 2.2





func _start_after(r: River, host: River) -> int:
	var m: = r.pts.size()
	for i in range(0, m - 1):
		var p: Vector2 = r.pts[i]
		var near: = INF
		var hw: = HW_HEAD
		for k in host.pts.size():
			var d: float = p.distance_to(host.pts[k])
			if d < near:
				near = d
				hw = host.hw[k]
		if near > hw * 0.55:
			return maxi(i - 1, 0)
	return m



func _stop_before(r: River, host: River) -> int:
	var m: = r.pts.size()
	for i in range(m - 1, 0, -1):
		var p: Vector2 = r.pts[i]
		var near: = INF
		var hw: = HW_HEAD
		for k in host.pts.size():
			var d: float = p.distance_to(host.pts[k])
			if d < near:
				near = d
				hw = host.hw[k]







		if near > hw * 0.55:
			return i + 1
	return 0




func _quad_c(v: PackedVector3Array, n: PackedVector3Array, 
		cl: PackedColorArray, uv: PackedVector2Array, 
		a: Vector3, b: Vector3, c: Vector3, d: Vector3, 
		ca: Color, cb: Color, cc: Color, cd: Color, 
		w: = [1.0, 1.0, 1.0, 1.0]) -> void :
	var order: Array = [[a, ca, w[0]], [b, cb, w[1]], [c, cc, w[2]], 
		[a, ca, w[0]], [c, cc, w[2]], [d, cd, w[3]]]
	for e: Array in order:
		var p: Vector3 = e[0]
		v.append(p)
		n.append(Vector3.UP)
		cl.append(e[1])
		uv.append(Vector2(float(e[2]), 0.0))





func _steps(a: int, b: int, step: int) -> PackedInt32Array:
	var out: = PackedInt32Array()
	if a == b:
		return out
	var up: = PackedInt32Array()
	var lo: = mini(a, b)
	var hi: = maxi(a, b)
	up.append(lo)
	var c: = (lo / step + 1) * step
	while c < hi:
		up.append(c)
		c += step
	if a < b:
		return up

	out.append(hi)
	for k in range(up.size() - 1, 0, -1):
		out.append(up[k])
	return out



func _cell_pt(i: int, j: int) -> Vector3:
	return Vector3(_origin + float(i) * CELL, WATER_Y, _origin + float(j) * CELL)




func _fan_c(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, uv: PackedVector2Array, 
		mid: Vector3, ring: PackedVector3Array, col: Color) -> void :
	var m: = ring.size()
	for k in m:
		for p: Vector3 in [mid, ring[k], ring[(k + 1) % m]]:
			v.append(p)
			n.append(Vector3.UP)
			cl.append(col)
			uv.append(Vector2(1.0, 0.0))









func show_parts(surface: bool, bed: bool) -> void :
	if _surface != null and is_instance_valid(_surface):
		_surface.visible = surface
	if _bed != null and is_instance_valid(_bed):
		_bed.visible = bed
	if _bank != null and is_instance_valid(_bank):
		_bank.visible = bed









const SURFACE_SHADER: = "res://shaders/water.gdshader"








static var _flat_shader: Shader = null


static func flat_shader() -> Shader:
	if _flat_shader == null:
		var code: String = (load(SURFACE_SHADER) as Shader).code
		var at: = code.find("\n", code.find("shader_type"))
		var sh: = Shader.new()
		sh.code = code.substr(0, at + 1) + "#define WATER_FLAT\n" + code.substr(at + 1)
		_flat_shader = sh
	return _flat_shader







static var old_water: bool = UserArgs.args.has("--oldwater")
const WAVE_TEX: = "res://Assets/River map/water_waves.png"
const DETAIL_TEX: = "res://Assets/River map/water_detail.png"
static var _tex_shaders: = {}




static var _baked: Array = []
static var _baked_tried: = false


static func baked_tex() -> Array:
	if not _baked_tried:
		_baked_tried = true
		if ResourceLoader.exists(WAVE_TEX, "Texture2D") and ResourceLoader.exists(DETAIL_TEX, "Texture2D")\
		and FileAccess.file_exists(WAVE_TEX + ".import") and _imported(WAVE_TEX) and _imported(DETAIL_TEX):
			var a = load(WAVE_TEX)
			var b = load(DETAIL_TEX)
			if a is Texture2D and b is Texture2D:
				_baked = [a, b]
	return _baked




static func _imported(path: String) -> bool:
	var cf: = ConfigFile.new()
	if cf.load(path + ".import") != OK:
		return false
	var dest: = String(cf.get_value("remap", "path", ""))
	return dest != "" and FileAccess.file_exists(dest)


static func surface_shader(refl: bool) -> Shader:
	if old_water or baked_tex().is_empty():
		return (load(SURFACE_SHADER) as Shader) if refl else flat_shader()
	if not _tex_shaders.has(refl):
		var code: String = (load(SURFACE_SHADER) as Shader).code
		var at: = code.find("\n", code.find("shader_type"))
		var sh: = Shader.new()
		sh.code = code.substr(0, at + 1) + "#define WATER_TEX\n" + ("" if refl else "#define WATER_FLAT\n")\
		+ code.substr(at + 1)
		_tex_shaders[refl] = sh
	return _tex_shaders[refl]



func _set_water_tex() -> void :
	if _mat_surface == null or old_water or baked_tex().is_empty():
		return
	_mat_surface.set_shader_parameter("wave_tex", baked_tex()[0])
	_mat_surface.set_shader_parameter("detail_tex", baked_tex()[1])


func set_quality(detail_f: float, refract: bool) -> void :
	_detail = clampf(detail_f, 0.0, 1.0)
	_refract = refract
	_apply_quality()


func _apply_quality() -> void :
	if _mat_surface == null:
		return
	_mat_surface.set_shader_parameter("detail", _detail)











	_mat_surface.set_shader_parameter("iter_fragment", 
		2 if _detail < 0.5 else (3 if _detail < 0.9 else 4))




	var want: Shader = surface_shader(_refract)
	if _mat_surface.shader != want:


		var keep: = {}
		for u: Dictionary in _mat_surface.shader.get_shader_uniform_list():
			var nm: = String(u.get("name", ""))
			if nm != "":
				keep[nm] = _mat_surface.get_shader_parameter(nm)
		_mat_surface.shader = want
		for nm: String in keep:
			if keep[nm] != null:
				_mat_surface.set_shader_parameter(nm, keep[nm])
	_set_water_tex()
	_mat_surface.set_shader_parameter("refl_skip", 0.0 if (old_refl_skip or old_water) else 1.0)
	_mat_surface.set_shader_parameter("refl_on", 1.0 if _refract else 0.0)
	_mat_surface.set_shader_parameter("debug", 
		debug_channel if debug_depth else 0.0)









func set_sun(dir: Vector3, col: Color) -> void :
	_sun_dir = dir.normalized()
	_sun_col = col
	_apply_sun()


func _apply_sun() -> void :
	if _mat_surface == null:
		return
	_mat_surface.set_shader_parameter("sun_dir", _sun_dir)
	_mat_surface.set_shader_parameter("sun_col", _sun_col)
	_mat_surface.set_shader_parameter("shade_left", Vector3(_shade.r, _shade.g, _shade.b))




var _shade: = Color.WHITE


func set_shade(c: Color) -> void :
	_shade = c
	_apply_sun()
























func surface_material() -> ShaderMaterial:
	return _mat_surface


func bed_material() -> ShaderMaterial:
	return _mat_bed


func rock_material() -> ShaderMaterial:
	return _mat_rock














func plant_banks(arena, crossings: Array) -> void :
	if rivers.is_empty():
		_depth_final = true
		return
	cover_runs = 0
	cover_log.clear()
	belt_tris = 0
	belt_draws = 0









	var cat: Dictionary = TerrainProps.catalogue(style)
	var dir: String = TerrainProps.dir_for(style)




















	var trees: = _shore_meshes("tree")
	trees.append_array(_pick_meshes(cat, dir, 3.0, 99.0, 1, true))









	var reeds: Array = [_reed_mesh(0), _reed_mesh(1), _reed_mesh(2)]
	var bushes: Array = [_bush_mesh(0), _bush_mesh(1), _bush_mesh(2)]



	var scrub: = _shore_meshes("scrub")
	var sedges: = _shore_meshes("sedge")
	var turfs: = _shore_meshes("turf")






	var bins: = {}
	for kind: String in ROCK_SET.keys():
		bins[kind] = _bin(_rock_meshes(kind), ROCK_SET[kind])
	bins["cover"] = _bin(_rock_meshes("boulder") + _rock_meshes("slab"))
	bins["reed"] = _bin(reeds)
	bins["bush"] = _bin(bushes)
	bins["scrub"] = _bin(scrub)
	bins["sedge"] = _bin(sedges)
	bins["turf"] = _bin(turfs)
	bins["tree"] = _bin(trees)

	if CampaignBuild.timing:
		await CampaignBuild.point(&"banks_meshes")
	for r in rivers:
		await _belt_along(r, crossings, arena, bins)

	var pal: Dictionary = PALETTE.get(style, PALETTE[MatchConfig.Style.DESERT])






	var stone: = ShaderMaterial.new()
	stone.shader = load("res://shaders/river_rock.gdshader")




	_mat_rock = stone











	var base: = Color(pal.bank).darkened(0.05)\
	.lerp(Color(0.685, 0.618, 0.502), 0.55)
	stone.set_shader_parameter("rock_colour", base)
	stone.set_shader_parameter("rock_shade", base.darkened(0.34))


	stone.set_shader_parameter("sand_colour", Color(pal.bank).lightened(0.06))



	stone.set_shader_parameter("wet_y", WATER_Y)
	stone.set_shader_parameter("wet_run", WET_RUN + 0.12)
	stone.set_shader_parameter("wet_mul", COL_WET)







	stone.set_shader_parameter("moss_colour", Color(pal.moss))
	stone.set_shader_parameter("moss_amount", float(pal.moss_amount))








	stone.set_shader_parameter("moss_run", COVER_LOW.y + 0.6)
	for kind: String in ROCK_SET.keys():
		var b: Dictionary = bins[kind]
		for i in b.mesh.size():
			_multi("Rock_%s%d" % [kind, i], b.mesh[i], b.xf[i], stone, 
				b.col[i], bool(BELT_SHADOW.get(kind, true)))
			if CampaignBuild.timing:
				await CampaignBuild.point(&"banks_mm")




	var cb: Dictionary = bins["cover"]
	for i in cb.mesh.size():
		_multi("RockCover%d" % i, cb.mesh[i], cb.xf[i], stone, cb.col[i], 
			bool(BELT_SHADOW.cover))
		if CampaignBuild.timing:
			await CampaignBuild.point(&"banks_mm")





	var green: = StandardMaterial3D.new()
	green.albedo_color = Color(0.362, 0.47, 0.245)
	green.roughness = 0.94
	green.cull_mode = BaseMaterial3D.CULL_DISABLED
	green.vertex_color_use_as_albedo = true
	for key: String in ["reed", "bush"]:
		var gb: Dictionary = bins[key]
		for i in gb.mesh.size():
			_multi("%s%d" % [key.capitalize(), i], gb.mesh[i], gb.xf[i], 
				green, [], bool(BELT_SHADOW.get(key, true)))
			if CampaignBuild.timing:
				await CampaignBuild.point(&"banks_mm")





	for key: String in ["scrub", "sedge", "turf", "tree"]:
		var sb: Dictionary = bins[key]
		for i in sb.mesh.size():
			_multi("Bank%s%d" % [key.capitalize(), i], sb.mesh[i], sb.xf[i], 
				null, [], bool(BELT_SHADOW.get(key, true)))
			if CampaignBuild.timing:
				await CampaignBuild.point(&"banks_mm")
	_brighten_cache.clear()
	if _winter != null:
		_winter.free()
		_winter = null
	if _far_help != null:
		_far_help.free()
		_far_help = null
	refresh_depth()

	_depth_final = true


func _belt_along(r: River, crossings: Array, arena, bins: Dictionary) -> void :
	var rg: = course_range(r)
	for i in range(rg.x, rg.y):

		if CampaignBuild.timing and (i - rg.x) % 6 == 5:
			await CampaignBuild.point(&"banks_lay")
		var c: Vector2 = r.pts[i]
		var side: = r.dir[i].orthogonal()
		var hw: float = r.hw[i]
		for w: float in [-1.0, 1.0]:





			_belt_at(c, side * w, half_width_at(c, hw, - w), crossings, arena, 
				bins, STEP)



func _bin(meshes: Array, spec: = {}) -> Dictionary:
	var xf: Array = []
	var col: Array = []
	var tall: Array = []
	for i in meshes.size():
		xf.append([])
		col.append([])










		var e: Variant = meshes[i]
		if e is Mesh:
			tall.append(maxf(((e as Mesh).get_aabb() as AABB).size.y, 0.05))
		else:
			tall.append(0.5)
	return {"mesh": meshes, "xf": xf, "col": col, "spec": spec, "tall": tall}










func _rock_meshes(kind: String) -> Array:
	var spec: Dictionary = ROCK_SET[kind]
	var out: Array = []
	for i in int(spec.n):
		var path: = "%s%s_%d.res" % [ROCK_DIR, kind, i]
		if not ResourceLoader.exists(path):
			continue
		var m: = load(path) as Mesh
		if m != null:


			out.append(_stone_far(m, path, PEBBLE_FAR_TRIS if kind == "shingle" else STONE_FAR_TRIS))
	if out.is_empty():
		push_warning("river rocks: no %s bake, falling back to the "
			%kind + "procedural stones -- run tools/bake_river_rocks.gd")
		return [_rock_mesh(0), _rock_mesh(1), _rock_mesh(2)]
	return out







static func bank_resources(map_style: int) -> Array:
	var out: Array = []
	for kind: String in ROCK_SET.keys():
		for i in int(ROCK_SET[kind].n):
			var path: = "%s%s_%d.res" % [ROCK_DIR, kind, i]
			if ResourceLoader.exists(path):
				out.append(load(path))
	if not shore_plants:
		return out
	for id in SHORE_CATALOG.keys():
		var e: Dictionary = SHORE_CATALOG[id]
		var only: Array = e.get("styles", [])
		if not only.is_empty() and not only.has(map_style):
			continue
		var path: String = shore_path(e)
		if ResourceLoader.exists(path):
			out.append(load(path))
	return out






















func _shore_meshes(role: String) -> Array:
	var out: Array = []
	if not shore_plants:
		return out
	for id in SHORE_CATALOG.keys():
		var e: Dictionary = SHORE_CATALOG[id]
		if String(e.get("role", "")) != role:
			continue
		var only: Array = e.get("styles", [])
		if not only.is_empty() and not only.has(style):
			continue
		var path: String = shore_path(e)
		if not ResourceLoader.exists(path):
			continue
		var mesh: = load(path) as Mesh
		if mesh == null:
			continue
		var src: Vector3 = e.get("size", Vector3.ONE)
		var lift: = float(e.get("lift", SHORE_LIFT_DEFAULT))
		var drawn: Mesh = _winterise(_brighten(_drawn_once(mesh), lift, float(e.get("bark", lift))))

		if role == "tree":
			drawn = _far_levelled(drawn, path, String(e.file).begins_with("date_palm"))
		out.append({
			"mesh": drawn, 
			"scale": float(e.fit_m) / maxf(src.y, 0.0001)})
	if out.is_empty():
		push_warning("river bank: no %s in the shore bake -- run "
			%role + "tools/bake_terrain_props.gd -- shore")
	return out










static var _once: = {}

static func _drawn_once(mesh: Mesh) -> Mesh:
	if FaceFix.old or not (mesh is ArrayMesh):
		return mesh
	var id: = mesh.get_instance_id()
	if _once.has(id):
		return _once[id]
	var out: = ArrayMesh.new()
	var dropped: = 0
	for s in mesh.get_surface_count():
		var arr: Array = MeshRead.arrays(mesh, s)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var src: = PackedInt32Array()
		if arr[Mesh.ARRAY_INDEX] != null:
			src = arr[Mesh.ARRAY_INDEX]
		else:
			src.resize(v.size() - v.size() % 3)
			for k in src.size():
				src[k] = k
		var keep: = PackedInt32Array()
		var seen: = {}
		for t in range(0, src.size() - 2, 3):
			var c: Array = [v[src[t]].snappedf(0.0001), v[src[t + 1]].snappedf(0.0001), 
				v[src[t + 2]].snappedf(0.0001)]
			c.sort()
			var key: = str(c)
			if seen.has(key):
				dropped += 1
				continue
			seen[key] = true
			keep.append(src[t])
			keep.append(src[t + 1])
			keep.append(src[t + 2])
		arr[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		out.surface_set_material(s, mesh.surface_get_material(s))
		out.surface_set_name(s, mesh.surface_get_name(s))
	if dropped == 0:
		_once[id] = mesh
		return mesh
	out.resource_name = mesh.resource_name
	_once[id] = out
	return out









func _rock_clump(c: Vector2) -> float:
	var a: = sin(c.x * 0.0197 + c.y * 0.0271 + 0.7) * 0.5 + 0.5
	var b: = sin(c.x * 0.0561 - c.y * 0.0433 + 2.3) * 0.5 + 0.5













	return clampf(smoothstep(0.16, 0.8, a * 0.62 + b * 0.38), 0.58, 1.0)



func _belt_at(c: Vector2, out: Vector2, hw: float, crossings: Array, arena, 
		bins: Dictionary, step: float) -> void :


	if absf(c.x) > half - 2.0 or absf(c.y) > half - 2.0:
		return
	var clump: = _rock_clump(c)





	_lay_rock(bins["shingle"], c, out, hw, crossings, 
		BELT_SHINGLE * step * clump * clump, 3.0, false, step)
	_lay_rock(bins["boulder"], c, out, hw, crossings, 
		BELT_ROCKS * step * clump, 5.0, true, step)
	_lay_rock(bins["slab"], c, out, hw, crossings, 
		BELT_SLABS * step * clump, 7.0, true, step)








	_lay_plant(bins["reed"], c, out, hw, crossings, BELT_REEDS * step * clump, 
		-1.5, BANK_RUN + 0.6, 0.85, 2.05, -0.06, step)




	_lay_plant(bins["bush"], c, out, hw, crossings, 
		BELT_BUSH * step * clump, -0.4, BANK_RUN + 1.8, 1.15, 2.55, -0.05, 
		step)





	_lay_plant(bins["sedge"], c, out, hw, crossings, 
		BELT_SEDGE * step * clump, -1.1, 2.2, 0.8, 1.3, -0.04, step)
	_lay_plant(bins["scrub"], c, out, hw, crossings, 
		BELT_SCRUB * step * clump, 0.2, BANK_RUN + 3.4, 0.78, 1.28, -0.06, 
		step)




	_lay_plant(bins["turf"], c, out, hw, crossings, 
		BELT_TURF * step * clump, -0.9, BANK_RUN + 1.2, 0.75, 1.55, -0.03, 
		step)

	_lay_rock_cover(bins["cover"], c, out, hw, crossings, arena, 
		BELT_COVER * cover_rate * step * clump)








	var tb: Dictionary = bins["tree"]




	if style != MatchConfig.Style.DESERT:
		return
	if _rng.randf() < BELT_TREES * step * clump and not tb.mesh.is_empty():
		var o: = _rng.randf_range(BANK_RUN * 0.12, BANK_RUN + 7.0)
		var p: = c + out * (hw + o)
		if _bridge_near(p, crossings, 9.0):
			return










		if edge_at(p) < TREE_DRY:
			return
		var k: int = _rng.randi() % int((tb.mesh as Array).size())
		var sc: = _rng.randf_range(0.72, 1.18)






		if arena != null and not arena.bank_free(
				Rect2(p.x - 1.4, p.y - 1.4, 2.8, 2.8), 0.4):
			return
		tb.xf[k].append(Transform3D(
			Basis(Vector3.UP, _rng.randf() * TAU).scaled(Vector3(sc, sc, sc)), 
			Vector3(p.x, ground_y(p), p.y)))
















func _draw_count(expect: float) -> int:
	var n: = int(floor(expect))
	if _rng.randf() < expect - float(n):
		n += 1
	return n






func _lay_plant(bin: Dictionary, c: Vector2, out: Vector2, hw: float, 
		crossings: Array, chance: float, o_lo: float, o_hi: float, 
		s_lo: float, s_hi: float, bed: float, step: = STEP) -> void :
	if bin.mesh.is_empty():
		return





	var along: = out.orthogonal()
	for i in _draw_count(chance):
		var p: = c + along * _rng.randf_range( - step * 0.5, step * 0.5)\
		+ out * (hw + _rng.randf_range(o_lo, o_hi))
		if _bridge_near(p, crossings, 4.0):
			continue



		if edge_at(p) < o_lo - 0.5:
			continue
		var k: int = _rng.randi() % int((bin.mesh as Array).size())
		var sc: = _rng.randf_range(s_lo, s_hi)
		bin.xf[k].append(Transform3D(
			Basis(Vector3.UP, _rng.randf() * TAU).scaled(
				Vector3(sc, sc * _rng.randf_range(0.9, 1.45), sc)), 
			Vector3(p.x, ground_y(p) + bed, p.y)))










func _lay_rock(bin: Dictionary, c: Vector2, out: Vector2, hw: float, 
		crossings: Array, chance: float, clear: float, 
		displaces: bool, step: = STEP) -> void :
	if bin.mesh.is_empty():
		return
	var along: = out.orthogonal()
	for i in _draw_count(chance):
		_one_rock(bin, c + along * _rng.randf_range( - step * 0.5, step * 0.5), 
			out, hw, crossings, clear, displaces)



func _one_rock(bin: Dictionary, c: Vector2, out: Vector2, hw: float, 
		crossings: Array, clear: float, displaces: bool) -> void :


	var spec: Dictionary = bin.spec
	var p: = c + out * (hw + _rng.randf_range(float(spec["in"]), 
		float(spec["out"])))
	if _bridge_near(p, crossings, clear):
		return
	if edge_at(p) < float(spec["in"]) - 0.8:
		return
	var k: int = _rng.randi() % int((bin.mesh as Array).size())












	var r: = _rng.randf()
	var sc: = lerpf(float(spec.lo), float(spec.hi), r * r)
	var tf: = float(spec.get("tall", 1.0)) * _rng.randf_range(0.78, 1.3)
	var b: = Basis(Vector3.UP, _rng.randf() * TAU)\
	* Basis(Vector3.RIGHT, _rng.randf_range(-0.26, 0.26))\
	* Basis(Vector3.FORWARD, _rng.randf_range(-0.2, 0.2))



	var high: float = float(bin.tall[k]) * sc * tf
	var y: = ground_y(p) + high * _rng.randf_range(0.02, 0.2)
	bin.xf[k].append(Transform3D(b.scaled(Vector3(sc, sc * tf, sc)), 
		Vector3(p.x, y, p.y)))




	if displaces and sc >= CELL:
		shoal(p, sc * 0.46, y + high * 0.5)
	var g: = _rng.randf_range(-0.24, 0.24)
	bin.col[k].append(Color(1.0 + g, 1.0 + g * 0.94, 1.0 + g * 0.82))




















































func _lay_rock_cover(bin: Dictionary, c: Vector2, out: Vector2, hw: float, 
		crossings: Array, arena, chance: float) -> void :
	if bin.mesh.is_empty() or arena == null or _rng.randf() >= chance:
		return
	var o: = _rng.randf_range(BANK_RUN * 0.62, BANK_RUN + 3.0)
	var p: = c + out * (hw + o)


	if _bridge_near(p, crossings, 13.0):
		return



	var along_x: = absf(out.y) >= absf(out.x)
	var run: = _rng.randf_range(COVER_RUN.x, COVER_RUN.y)
	var thick: = _rng.randf_range(COVER_THICK.x, COVER_THICK.y)
	var high: = _rng.randf() < COVER_HIGH_SHARE
	var h: = _rng.randf_range(COVER_HIGH.x, COVER_HIGH.y) if high\
	else _rng.randf_range(COVER_LOW.x, COVER_LOW.y)
	var size: = Vector3(run, h, thick) if along_x else Vector3(thick, h, run)
	var foot: = Rect2(p.x - size.x * 0.5, p.y - size.z * 0.5, size.x, size.z)


	if not arena.bank_free(foot, 0.8):
		return




	for q: Vector2 in [foot.position, Vector2(foot.end.x, foot.position.y), 
			Vector2(foot.position.x, foot.end.y), foot.end]:
		if edge_at(q) < 1.0:
			return




	var base: = ground_y(p)
	for q: Vector2 in [foot.position, foot.end, Vector2(foot.end.x, 
			foot.position.y), Vector2(foot.position.x, foot.end.y)]:
		base = minf(base, ground_y(q))
	if arena.add_box(Vector3(p.x, base, p.y), size, null, 
			{"dress": false, "fixed": true}) < 0:
		return
	cover_runs += 1
	var seen: Array[Rect2] = []


	var along: = Vector2(1.0, 0.0) if along_x else Vector2(0.0, 1.0)
	var across: = Vector2(0.0, 1.0) if along_x else Vector2(1.0, 0.0)

	if across.dot(out) > 0.0:
		across = - across







	var n: = clampi(int(round(run / COVER_PITCH)), COVER_STONES.x, 
		COVER_STONES.y)
	for i in n:





		var u: = (float(i) + 0.5) / float(n) - 0.5






		var q: = p + along * (u * run * 0.98)\
		+ across * _rng.randf_range( - thick * 0.1, thick * 0.1)
		var got: = _place_cover_stone(bin, q, h * _rng.randf_range(1.06, 1.4), 
			thick * _rng.randf_range(1.14, 1.44), base, false)
		if cover_audit:
			seen.append(got)




	for i in _rng.randi_range(1, 3):
		var q: = p + across * _rng.randf_range(thick * 0.6, thick * 0.6 + 3.4)\
		+ along * _rng.randf_range( - run * 0.55, run * 0.55)
		_place_cover_stone(bin, q, h * _rng.randf_range(0.34, 0.78), 
			thick * _rng.randf_range(0.6, 1.05), ground_y(q), true)
	if cover_audit:
		cover_log.append({"box": foot, "stones": seen})











func _place_cover_stone(bin: Dictionary, q: Vector2, top: float, width: float, 
		base: float, shoals: bool) -> Rect2:
	var k: int = _rng.randi() % int((bin.mesh as Array).size())
	var tall: = maxf(float(bin.tall[k]), 0.05)











	var tf: = _rng.randf_range(1.9, 2.85)









	var bed: = _rng.randf_range(0.05, 0.14)







	var plan: Vector3 = ((bin.mesh[k] as Mesh).get_aabb() as AABB).size
	var narrow: = maxf(minf(plan.x, plan.z), 0.15)
	var sc: = maxf(top / (1.0 - bed) / (tall * tf), width / narrow)
	var b: = Basis(Vector3.UP, _rng.randf() * TAU)\
	* Basis(Vector3.RIGHT, _rng.randf_range(-0.16, 0.16))\
	* Basis(Vector3.FORWARD, _rng.randf_range(-0.13, 0.13))
	var full: = tall * sc * tf
	var y: = base - full * bed
	bin.xf[k].append(Transform3D(b.scaled(Vector3(sc, sc * tf, sc)), 
		Vector3(q.x, y, q.y)))



	if shoals and sc >= CELL:
		shoal(q, sc * 0.46, y + full * 0.5)
	var g: = _rng.randf_range(-0.2, 0.2)
	bin.col[k].append(Color(1.0 + g, 1.0 + g * 0.94, 1.0 + g * 0.82))



	var world: AABB = Transform3D(b.scaled(Vector3(sc, sc * tf, sc)), 
		Vector3(q.x, y, q.y)) * (bin.mesh[k] as Mesh).get_aabb()
	return Rect2(world.position.x, world.position.z, world.size.x, world.size.z)





func _bridge_near(p: Vector2, crossings: Array, pad: float) -> bool:
	for b in crossings:
		if not is_instance_valid(b):
			continue
		var l: Vector2 = b.local(Vector3(p.x, 0.0, p.y))
		if absf(l.y) < Bridge.DECK_W * 0.5 + pad\
		and absf(l.x) < b.ramp_end() + pad:
			return true
	return false









func _pick_meshes(cat: Dictionary, dir: String, lo: float, hi: float, 
		want: int, tallest: = false) -> Array:
	var rows: Array = []
	for key in cat.keys():
		var e: Dictionary = cat[key]
		var fit: = float(e.get("fit_m", 0.0))
		if fit < lo or fit > hi:
			continue
		rows.append({"e": e, "fit": fit})





	if tallest:
		rows.sort_custom( func(a, b): return float(a.fit) > float(b.fit))
	var out: Array = []
	for row: Dictionary in rows:
		if out.size() >= want:
			break
		var e: Dictionary = row.e



		if String(e.get("file", "")) == "":
			continue
		var mesh = load(String(e.get("dir", dir)) + String(e.file))
		if mesh == null:
			continue




		var src: Vector3 = e.get("size", Vector3.ONE)
		var drawn: Mesh = _winterise(_brighten(mesh))

		var fronds: = bool(e.get("far_fronds", false))
		if float(row.fit) >= TerrainProps.FAR_MIN_FIT or fronds:
			drawn = _far_levelled(drawn, String(e.get("dir", dir)) + String(e.file), fronds)
		out.append({"mesh": drawn, 
			"scale": float(row.fit) / maxf(src.y, 0.0001)})
	return out























func _brighten(mesh: Mesh, leaf_lift: = -1.0, bark_lift: = BARK_LIFT) -> Mesh:
	var pal: Dictionary = PALETTE.get(style, PALETTE[MatchConfig.Style.DESERT])
	var lift: = float(pal.get("leaf_lift", 1.0)) if leaf_lift < 0.0\
	else leaf_lift
	if mesh == null or lift <= 1.001:
		return mesh




	var key: = "%d/%.3f" % [mesh.get_instance_id(), lift]
	var have: Mesh = _brighten_cache.get(key)
	if have != null:
		return have
	var out: = mesh.duplicate() as ArrayMesh
	if out == null:
		return mesh
	for i in out.get_surface_count():
		var src: = out.surface_get_material(i) as BaseMaterial3D
		if src == null:
			continue
		var m: = src.duplicate() as BaseMaterial3D
		if m == null:
			continue
		var leaf: = src.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
		var f: = lift if leaf else bark_lift
		var c: = m.albedo_color



		m.albedo_color = Color(c.r * f * 0.92, c.g * f, c.b * f * 0.88, c.a)
		out.surface_set_material(i, m)
	_brighten_cache[key] = out
	return out

















const BELT_SHADOW: = {
	"tree": true, "scrub": true, "cover": true, 
	"boulder": true, "slab": true, 
	"shingle": false, "reed": false, "bush": false, "sedge": false, 
	"turf": false, 
}


















func _winterise(mesh: Mesh) -> Mesh:
	if style != MatchConfig.Style.SNOW or mesh == null:
		return mesh
	if _winter == null:
		_winter = TerrainProps.new()
		_winter.style = style
	return _winter._winterise(mesh)








const BELT_CHUNK: = 112.0
const BELT_CHUNK_FROM: = 400.0



const BELT_FAR_ON: = 140.0
const BELT_FAR_OFF: = 126.0
var _fine_nodes: Array[MultiMeshInstance3D] = []
var _far: = false


func _multi(node_name: String, entry, xf: Array, mat: Material, 
		cols: Array, casts: = true) -> void :
	if xf.is_empty():
		return
	if half <= BELT_CHUNK_FROM:
		_multi_one(node_name, entry, xf, mat, cols, casts)
		return
	var groups: = {}
	for i in xf.size():
		var o: Vector3 = (xf[i] as Transform3D).origin
		var key: = Vector2i(floori(o.x / BELT_CHUNK), floori(o.z / BELT_CHUNK))
		if not groups.has(key):
			groups[key] = []
		(groups[key] as Array).append(i)
	for key: Vector2i in groups.keys():
		var sub_xf: Array = []
		var sub_col: Array = []
		for i: int in groups[key]:
			sub_xf.append(xf[i])
			if not cols.is_empty():
				sub_col.append(cols[i])
		var mi: = _multi_one("%s_%d_%d" % [node_name, key.x, key.y], entry, sub_xf, mat, sub_col, casts)
		if not casts and mi != null:
			_fine_nodes.append(mi)
			mi.visible = not _far




func set_far_plants(on: bool) -> void :
	if on == _far_plants:
		return
	_far_plants = on
	var b: = 0.0 if on else 1.0
	for mi in _level_nodes:
		if is_instance_valid(mi):
			mi.lod_bias = b




func set_far_stones(on: bool) -> void :
	if on == _far_stones:
		return
	_far_stones = on
	var b: = 0.0 if on else 1.0
	for mi in _stone_nodes:
		if is_instance_valid(mi):
			mi.lod_bias = b




func _stone_far(mesh: Mesh, path: String, want: int) -> Mesh:
	if mesh == null or not stone_far or not TerrainProps.far_level:
		return mesh
	if _stone_far_cache.has(path):
		var have: Mesh = _stone_far_cache[path]
		if have != mesh:
			_stone_level[have.get_instance_id()] = true
		return have
	var am: = mesh as ArrayMesh
	var out: Mesh = _stone_far_build(am, want) if am != null else mesh
	_stone_far_cache[path] = out
	if out != mesh:
		_stone_level[out.get_instance_id()] = true
	return out


static func _stone_far_build(src: ArrayMesh, want: int) -> Mesh:
	if src == null or src.get_surface_count() != 1\
	or src.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return src
	var arr: = MeshRead.arrays(src, 0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]

	if arr[Mesh.ARRAY_INDEX] != null or arr[Mesh.ARRAY_NORMAL] == null or v.size() % 3 != 0\
	or v.size() / 3 <= want * 2:
		return src
	for slot in [Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, 
			Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
		if arr[slot] != null:
			return src
	var nrm: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]


	var at: = {}
	var wpos: = PackedVector3Array()
	var wn: = PackedVector3Array()
	var widx: = PackedInt32Array()
	widx.resize(v.size())
	for i in v.size():
		var p: = v[i]
		var key: = Vector3i(roundi(p.x * 4096.0), roundi(p.y * 4096.0), roundi(p.z * 4096.0))
		var w: int = at.get(key, -1)
		if w < 0:
			w = wpos.size()
			at[key] = w
			wpos.append(p)
			wn.append(Vector3.ZERO)
		wn[w] += nrm[i]
		widx[i] = w
	for i in wn.size():
		wn[i] = wn[i].normalized() if wn[i].length_squared() > 1e-12 else Vector3.UP

	var a2: = []
	a2.resize(Mesh.ARRAY_MAX)
	a2[Mesh.ARRAY_VERTEX] = wpos
	a2[Mesh.ARRAY_NORMAL] = wn
	a2[Mesh.ARRAY_INDEX] = widx
	var im: = ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a2)
	im.generate_lods(60.0, 0.0, [])
	var best: = PackedInt32Array()
	for l in im.get_surface_lod_count(0):
		best = im.get_surface_lod_indices(0, l)
		if best.size() / 3 <= want:
			break
	if best.is_empty() or best.size() * 2 > widx.size():
		return src



	var nv: = PackedVector3Array(v)
	var nn: = PackedVector3Array(nrm)
	var has_tan: bool = arr[Mesh.ARRAY_TANGENT] != null
	var nt: = PackedFloat32Array(arr[Mesh.ARRAY_TANGENT]) if has_tan else PackedFloat32Array()
	var far_idx: = PackedInt32Array()
	for t in range(0, best.size() - 2, 3):
		var a: = wpos[best[t]]
		var b: = wpos[best[t + 1]]
		var c: = wpos[best[t + 2]]
		var fn: = (b - a).cross(c - a)
		if fn.length_squared() < 1e-14:
			continue
		fn = fn.normalized()
		if fn.dot(wn[best[t]] + wn[best[t + 1]] + wn[best[t + 2]]) < 0.0:
			fn = - fn
		var tg: = (b - a).normalized()
		for p2: Vector3 in [a, b, c]:
			far_idx.append(nv.size())
			nv.append(p2)
			nn.append(fn)
			if has_tan:
				nt.append_array([tg.x, tg.y, tg.z, 1.0])
	if far_idx.is_empty():
		return src

	var own: = PackedInt32Array()
	own.resize(v.size())
	for i in v.size():
		own[i] = i
	arr[Mesh.ARRAY_VERTEX] = nv
	arr[Mesh.ARRAY_NORMAL] = nn
	if has_tan:
		arr[Mesh.ARRAY_TANGENT] = nt
	arr[Mesh.ARRAY_INDEX] = own
	var out: = ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {TerrainProps.FAR_LOD_KEY: far_idx})
	out.surface_set_material(0, src.surface_get_material(0))
	out.surface_set_name(0, src.surface_get_name(0))
	if src.custom_aabb != AABB():
		out.custom_aabb = src.custom_aabb
	return out





func _far_levelled(mesh: Mesh, path: String, fronds: bool) -> Mesh:
	if mesh == null or not belt_far_level or not TerrainProps.far_level:
		return mesh
	var id: = mesh.get_instance_id()
	if _levelled.has(id):
		return mesh

	if _level_of.has(id):
		return _level_of[id]
	if _far_help == null:
		_far_help = TerrainProps.new()
		_far_help.style = style
	var out: Mesh = _far_help._with_far_level(mesh, path, fronds)
	_far_asked[path] = out != mesh
	if out != mesh:
		_levelled[out.get_instance_id()] = true
	_level_of[id] = out
	return out




func set_far(on: bool) -> void :
	if on == _far:
		return
	_far = on
	for mi in _fine_nodes:
		if is_instance_valid(mi):
			mi.visible = not on


func _multi_one(node_name: String, entry, xf: Array, mat: Material, 
		cols: Array, casts: = true) -> MultiMeshInstance3D:
	if xf.is_empty():
		return null
	var mesh: Mesh = entry.mesh if entry is Dictionary else entry
	var f: float = float(entry.scale) if entry is Dictionary else 1.0
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not cols.is_empty()
	mm.mesh = mesh
	mm.instance_count = xf.size()
	for i in xf.size():
		var t: Transform3D = xf[i]
		mm.set_instance_transform(i, Transform3D(t.basis.scaled(
			Vector3(f, f, f)), t.origin))
		if not cols.is_empty():
			mm.set_instance_color(i, cols[i])
	var mi: = MultiMeshInstance3D.new()
	mi.name = node_name
	mi.multimesh = mm
	if mat != null:
		mi.material_override = mat





	var box: = AABB()
	for i in xf.size():
		var t: Transform3D = xf[i]
		var g: AABB = Transform3D(t.basis.scaled(Vector3(f, f, f)), 
			Vector3.ZERO) * mesh.get_aabb()
		var one: = AABB(t.origin + g.position, g.size)
		box = one if i == 0 else box.merge(one)
	mm.custom_aabb = box
	mi.custom_aabb = box



	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF

	if _levelled.has(mesh.get_instance_id()):
		_level_nodes.append(mi)
		mi.lod_bias = 0.0 if _far_plants else 1.0
	elif _stone_level.has(mesh.get_instance_id()):
		_stone_nodes.append(mi)
		mi.lod_bias = 0.0 if _far_stones else 1.0
	if not casts:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	belt_tris += _tri_count(mesh) * xf.size()
	belt_draws += mesh.get_surface_count()
	return mi














func _tri_count(mesh: Mesh) -> int:
	var tri: = 0



	if mesh is ArrayMesh:
		var am: = mesh as ArrayMesh
		for s in am.get_surface_count():
			var il: = am.surface_get_array_index_len(s)
			tri += (il if il > 0 else am.surface_get_array_len(s)) / 3
		return tri
	for s in mesh.get_surface_count():
		var a: = MeshRead.arrays(mesh, s)
		var ix = a[Mesh.ARRAY_INDEX]
		if ix is PackedInt32Array and (ix as PackedInt32Array).size() > 0:
			tri += (ix as PackedInt32Array).size() / 3
			continue
		var vx = a[Mesh.ARRAY_VERTEX]
		if vx is PackedVector3Array:
			tri += (vx as PackedVector3Array).size() / 3
	return tri









func _reed_mesh(variant: int) -> ArrayMesh:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 12013 + variant * 5077
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var blades: = rng.randi_range(7, 11)
	for b in blades:
		var a: = TAU * float(b) / float(blades) + rng.randf_range(-0.4, 0.4)
		var dir: = Vector2(cos(a), sin(a))
		var h: = rng.randf_range(0.75, 1.55)
		var lean: = rng.randf_range(0.24, 0.62)
		var w: = rng.randf_range(0.036, 0.062)
		var root: = Vector3(dir.x * rng.randf_range(0.0, 0.28), 0.0, 
			dir.y * rng.randf_range(0.0, 0.28))


		var mid: = root + Vector3(dir.x * lean * 0.35, h * 0.6, 
			dir.y * lean * 0.35)
		var tip: = root + Vector3(dir.x * lean, h, dir.y * lean)
		var side: = Vector3( - dir.y, 0.0, dir.x)


		var dark: = Color(0.42, 0.52, 0.34).srgb_to_linear()
		var pale: = Color(1.15, 1.18, 0.92)
		var quad: = func(p0: Vector3, p1: Vector3, wa: float, wb: float, 
				ca: Color, cb: Color) -> void :
			var fn: = (p1 - p0).cross(side).normalized()
			for e: Array in [[p0 - side * wa, ca], [p0 + side * wa, ca], 
					[p1 + side * wb, cb], [p0 - side * wa, ca], 
					[p1 + side * wb, cb], [p1 - side * wb, cb]]:
				v.append(e[0])
				n.append(fn)
				cl.append(e[1])
		quad.call(root, mid, w, w * 0.7, dark, dark.lerp(pale, 0.45))
		quad.call(mid, tip, w * 0.7, w * 0.12, dark.lerp(pale, 0.45), pale)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh














func _bush_mesh(variant: int) -> ArrayMesh:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 45061 + variant * 6421
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var fronds: = rng.randi_range(15, 21)
	for b in fronds:



		var a: = TAU * float(b) / float(fronds) + rng.randf_range(-0.5, 0.5)
		var dir: = Vector2(cos(a), sin(a))
		var reach: = rng.randf_range(0.22, 1.0)
		var h: = rng.randf_range(0.34, 0.62) * (1.25 - reach * 0.55)
		var lean: = rng.randf_range(0.3, 0.85) * reach
		var w: = rng.randf_range(0.075, 0.135)
		var root: = Vector3(dir.x * rng.randf_range(0.0, 0.18), 0.0, 
			dir.y * rng.randf_range(0.0, 0.18))


		var mid: = root + Vector3(dir.x * lean * 0.42, h * 0.74, 
			dir.y * lean * 0.42)
		var tip: = root + Vector3(dir.x * lean, h * (1.0 - reach * 0.42), 
			dir.y * lean)
		var side: = Vector3( - dir.y, 0.0, dir.x)


		var dark: = Color(0.34, 0.44, 0.26).srgb_to_linear()
		var pale: = Color(1.16, 1.2, 0.94)
		var quad: = func(p0: Vector3, p1: Vector3, wa: float, wb: float, 
				ca: Color, cb: Color) -> void :
			var fn: = (p1 - p0).cross(side).normalized()
			for e: Array in [[p0 - side * wa, ca], [p0 + side * wa, ca], 
					[p1 + side * wb, cb], [p0 - side * wa, ca], 
					[p1 + side * wb, cb], [p1 - side * wb, cb]]:
				v.append(e[0])
				n.append(fn)
				cl.append(e[1])
		quad.call(root, mid, w * 0.62, w, dark, dark.lerp(pale, 0.4))
		quad.call(mid, tip, w, w * 0.3, dark.lerp(pale, 0.4), pale)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh









func _rock_mesh(variant: int) -> ArrayMesh:
	var rng: = RandomNumberGenerator.new()
	rng.seed = 2829 + variant * 7919
	var rings: = 3
	var seg: = 8
	var pts: Array = []
	for r in rings:
		var ring: Array = []
		var f: = (float(r) + 1.0) / float(rings + 1)




		var ry: = cos(f * PI)
		var rr: = sin(f * PI)
		for k in seg:
			var a: = TAU * float(k) / float(seg) + rng.randf_range(-0.1, 0.1)
			var q: = rr * rng.randf_range(0.82, 1.14)
			ring.append(Vector3(cos(a) * q, ry * rng.randf_range(0.86, 1.1), 
				sin(a) * q))
		pts.append(ring)
	var top: = Vector3(rng.randf_range(-0.16, 0.16), rng.randf_range(0.84, 1.02), 
		rng.randf_range(-0.16, 0.16))
	var bot: = Vector3(rng.randf_range(-0.16, 0.16), -1.0, 
		rng.randf_range(-0.16, 0.16))

	var v: = PackedVector3Array()
	var n: = PackedVector3Array()



	var tri: = func(a: Vector3, b: Vector3, c: Vector3) -> void :
		var fn: = (b - a).cross(c - a) if FaceFix.old else (c - a).cross(b - a)
		if fn.length_squared() < 1e-10:
			return
		fn = fn.normalized()
		for q: Vector3 in [a, b, c]:
			v.append(q)
			n.append(fn)
	for k in seg:
		var k2: = (k + 1) % seg
		tri.call(top, pts[0][k], pts[0][k2])
		for r in range(rings - 1):
			tri.call(pts[r][k], pts[r + 1][k], pts[r + 1][k2])
			tri.call(pts[r][k], pts[r + 1][k2], pts[r][k2])
		tri.call(pts[rings - 1][k], bot, pts[rings - 1][k2])


	var squash: = rng.randf_range(0.52, 0.72)
	for i in v.size():
		v[i] = Vector3(v[i].x, v[i].y * squash, v[i].z) * 0.5
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh










func crossing_sites(min_gap: float) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for ri in rivers.size():
		var r: River = rivers[ri]
		var m: = r.pts.size()
		if m < 8:
			continue



		var lo: = int(float(m) * 0.1) + 2
		var hi: = m - int(float(m) * 0.08) - 3
		var last: = -1000000000.0
		for i in range(lo, hi):
			var p: Vector2 = r.pts[i]
			if absf(p.x) > half - 24.0 or absf(p.y) > half - 24.0:
				continue
			var d: = float(i) * STEP
			if d - last < min_gap:
				continue
			var site: = _site_check(ri, i)
			if site.is_empty():
				continue
			last = d
			out.append(site)
	return out




func _site_check(ri: int, i: int) -> Dictionary:
	var r: River = rivers[ri]
	var m: = r.pts.size()
	var p: Vector2 = r.pts[i]


	var d0: Vector2 = r.dir[posmod(i - 3, m - 1)] if r.closed else r.dir[maxi(i - 3, 0)]
	var d1: Vector2 = r.dir[posmod(i + 3, m - 1)] if r.closed else r.dir[mini(i + 3, m - 1)]
	var bend: = absf(d0.angle_to(d1))
	if bend > 0.34:
		return {}






	var hwx: = maxf(half_width_at(p, r.hw[i], 1.0), half_width_at(p, r.hw[i], -1.0))
	var reach: = hwx + BANK_RUN + 0.7 + Bridge.ABUT_LEN + Bridge.RAMP_LEN + 3.0
	var acr: = r.dir[i].orthogonal()
	var runs: = 0
	var was_wet: = false
	var t: = - reach
	while t <= reach:
		var wet_here: = edge_at(p + acr * t) < 0.5
		if wet_here and not was_wet:
			runs += 1
		was_wet = wet_here
		t += 1.5



	if runs != 1 or edge_at(p + acr * reach) < HULL_KEEP + 1.0\
	or edge_at(p - acr * reach) < HULL_KEEP + 1.0:
		return {}
	return {
		"at": p, 
		"dir": r.dir[i], 







		"hw": hwx, 
		"river": ri, 
		"station": i, 
	}




func site_at(p: Vector2, along: = 24.0) -> Dictionary:
	var best_ri: = -1
	var best_i: = -1
	var best_d: = INF
	for ri in rivers.size():
		var r: River = rivers[ri]
		for i in r.pts.size():
			var d: = p.distance_squared_to(r.pts[i])
			if d < best_d:
				best_d = d
				best_ri = ri
				best_i = i
	if best_ri < 0 or best_d > 30.0 * 30.0:
		return {}
	var r: River = rivers[best_ri]
	var m: = r.pts.size()
	for k in int(along / STEP) + 1:
		for sgn in ([1] if k == 0 else [-1, 1]):
			var i: int = best_i + k * int(sgn)
			if r.closed:
				i = posmod(i, m - 1)
			elif i < 3 or i > m - 4:
				continue
			var site: = _site_check(best_ri, i)
			if not site.is_empty():
				return site
	return {}




func set_debug_channel(c: float) -> void :
	debug_channel = c
	if _mat_surface != null:
		_mat_surface.set_shader_parameter("debug", c)


func summary() -> String:
	var lens: = ""
	for r in rivers:
		lens += " %.0fm" % r.length_m()
	return "rivers=%d%s rockcover=%d belt=%dk/%d" % [rivers.size(), lens, 
		cover_runs, belt_tris / 1000, belt_draws]
