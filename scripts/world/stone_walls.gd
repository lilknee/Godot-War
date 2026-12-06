class_name StoneWalls
extends Node3D





















































enum Kind{FIELD, FRONT, KIRK, FOLD, RUIN, CAIRN}
const KIND_NAME: = ["field", "front", "kirk", "fold", "ruin", "cairn"]

static var enabled: = not UserArgs.args.has("--nostonewalls")
static var breakable: = not UserArgs.args.has("--nostonebreak")























static var far_on: = not SpeedSwitch.old("wallfar")



static var far_mesh: = far_on

const FAR_ON: = 80.0
const FAR_OFF: = 66.0




static var far_at: Vector2 = _far_at_arg()

static var far_round: = 1.0




const H: = [1.1, 1.05, 1.12, 1.12, 1.08, 1.06]


const W0: = [0.62, 0.52, 0.64, 0.62, 0.6, 0.0]
const PROUD: = 0.035

const BATTER: = 0.16

const COPE: = Vector2(0.2, 0.3)


const COPE_MEAN: = 0.24
const BAY: = 1.8
const MIN_RUN: = 3.6


const PIER: = 0.62
const PIER_H: = 1.46
const CHUNK: = 64.0
const RUN_CELL: = 16.0
const SOLID_CELL: = 8.0


const PAD: = [2.3, 2.0, 2.0, 3.0, 3.0, 2.5]

const OWN_GAP: = 3.0

const SPAN_STEP: = 0.75
const GATE: = Vector2(2.8, 3.4)
const GARDEN_SHARE: = 0.3
const GARDEN_RETURN: = 0.35

const SLAP_LEN: = 14.0
const SLAP_SHARE: = 0.55
const SLAP_W: = Vector2(2.6, 3.2)

const TUMBLED_SHARE: = 0.28
const FRONT_PIERS: = 0.6
const FRONT_SIDE: = 0.45


var yard_sides: = 0
const SIDE_PAD: = 0.45
const SIDE_RUN: = 2.4
const FOLD_SIZE: = Vector2(7.5, 10.5)
const FOLD_DEPTH: = Vector2(6.0, 8.5)
const CAIRN_R: = Vector2(0.75, 0.95)

const WIND_FROM: = Vector2(-0.8, -0.6)






const STONE_POWER: = 0.7



const STONE_BLAST: = 0.5
const STONE_BLAST_POWER: = 0.06
const STONE_BLAST_MAX: = 1.0


const STONE_SHARE: = 0.5
const STONE_CORE: = 0.3

const STONE_RAM: = 0.8

const CAIRN_BITE: = 0.25
const BAY_BITS: = 12
const BAY_CODE: = 4096
const STRIDE: = 20







const STONE_COLS: = [Color(0.42, 0.425, 0.435), Color(0.48, 0.46, 0.43), 
	Color(0.45, 0.41, 0.36), Color(0.34, 0.34, 0.35), Color(0.56, 0.55, 0.52), 
	Color(0.51, 0.42, 0.34)]
const STONE_ODDS: = [0.25, 0.24, 0.2, 0.15, 0.11, 0.05]

const SAND_COLS: = [Color(0.76, 0.68, 0.56), Color(0.71, 0.62, 0.5), 
	Color(0.8, 0.74, 0.64), Color(0.64, 0.56, 0.46), Color(0.84, 0.78, 0.68), 
	Color(0.72, 0.6, 0.47)]


const CORE: = Color(0.028, 0.026, 0.024, -1.0)


class Wall:
	var kind: = 0
	var a: = Vector2.ZERO
	var b: = Vector2.ZERO
	var dir: = Vector2.ZERO
	var side: = Vector2.ZERO
	var run_len: = 0.0
	var along_x: = true
	var h: = 1.1
	var t: = 0.66
	var w0: = 0.62
	var hf: = 0.86
	var bays: = 1
	var bay_len: = 0.0
	var seed: = 0
	var chunk: = Vector2i.ZERO
	var pier_a: = false
	var pier_b: = false
	var down: = PackedByteArray()

	var boxes: Array[Vector3i] = []
	var a3: = Vector3.ZERO
	var u3: = Vector3.ZERO
	var v3: = Vector3.ZERO
	var bw: = Basis.IDENTITY

	var centre: = Vector2.ZERO
	var rad: = 0.0
	var foot: = Rect2()





class Chunk:
	var key: = Vector2i.ZERO
	var stones: = PackedFloat32Array()
	var snow: = PackedFloat32Array()
	var owner: = PackedInt32Array()
	var sowner: = PackedInt32Array()
	var mm: MultiMesh = null
	var smm: MultiMesh = null

	var mmi: MultiMeshInstance3D = null
	var smmi: MultiMeshInstance3D = null
	var lo: = Vector3(INF, INF, INF)
	var hi: = Vector3( - INF, - INF, - INF)



var walls: Array[Wall] = []
var runs: = 0
var heaps: = 0
var wall_m: = 0.0
var tumbled: = 0
var bays_down: = 0
var hits: = 0
var blast_usec: = 0
var place_ms: = 0.0
var draw_ms: = 0.0
var by_kind: = [0, 0, 0, 0, 0, 0]

var _arena: Arena = null
var _v: VillagePlan = null
var _rng: = RandomNumberGenerator.new()
var _winter: = false
var _desert: = false
var _chunks: = {}
var _cells: = {}
var _bounds: = Rect2()
var _solid: = {}
var _own: Array[Rect2] = []
var _mat: ShaderMaterial = null
var _moving: Array = []
var _clock: = 0.0


var _farm_walls: = false

static var _block: ArrayMesh = null
static var _lump: ArrayMesh = null
static var _rots: Array[Basis] = []


static var _made_far: = false
var _far: = false
var _far_band: = false


func _ready() -> void :
	set_process( not _moving.is_empty())


func build(arena: Arena, v: VillagePlan, map_seed: int, fronts: Array, sides: Array = []) -> void :
	_arena = arena
	_v = v
	_rng.seed = map_seed ^ 381413
	_winter = arena.style == MatchConfig.Style.SNOW
	_desert = arena.style == MatchConfig.Style.DESERT
	set_process(false)
	var t0: = Time.get_ticks_usec()


	var cut: = CampaignBuild.timing
	var waited: = 0
	var w0: = CampaignBuild.waited_us
	_lap_us = 0
	_lap("start")
	await _index_solids()
	waited += CampaignBuild.waited_us - w0
	if cut:
		waited += await _cut()
	_lap("solids")
	w0 = CampaignBuild.waited_us
	await _kirkyard()
	waited += CampaignBuild.waited_us - w0
	_lap("kirkyard")
	if cut:
		waited += await _cut()
	w0 = CampaignBuild.waited_us
	await _fronts(fronts)
	_lap("fronts")
	waited += CampaignBuild.waited_us - w0
	if cut:
		waited += await _cut()
	w0 = CampaignBuild.waited_us
	await _gardens()
	_lap("gardens")
	waited += CampaignBuild.waited_us - w0
	if cut:
		waited += await _cut()
	if not VillagePlan.backdrop:
		_folds()
		_lap("folds")
		if cut:
			waited += await _cut()
		_remnants()
		_lap("remnants")
		if cut:
			waited += await _cut()
	_cairns()


	_farmyard()
	_lap("cairns+farmyard")


	_sides(sides)
	if cut:
		waited += await _cut()
	var t1: = Time.get_ticks_usec()
	place_ms = (t1 - t0 - waited) / 1000.0
	await _draw()
	draw_ms = (Time.get_ticks_usec() - t1) / 1000.0



var _lap_us: = 0
var _lap_w: = 0


func _lap(name: String) -> void :
	if not UserArgs.args.has("--stonelog"):
		return
	var now: = Time.get_ticks_usec()
	if _lap_us > 0:
		print("[stonelog] %s %.1f ms" % [name, float(now - _lap_us - (CampaignBuild.waited_us - _lap_w)) / 1000.0])
	_lap_us = now
	_lap_w = CampaignBuild.waited_us



func _cut() -> int:
	var w0: = CampaignBuild.waited_us
	await CampaignBuild.point(&"v_stone")
	return CampaignBuild.waited_us - w0


func summary() -> String:
	return "stone walls: %d runs (%s), %.0f m, %d cairns, %d bays tumbled, %d stones; placed %.1f ms, drawn %.1f ms"\
	%[runs, _kinds(), wall_m, heaps, tumbled, stone_count(), place_ms, draw_ms]


func _kinds() -> String:
	var parts: PackedStringArray = []
	for k in 5:
		if by_kind[k] > 0:
			parts.append("%d %s" % [by_kind[k], KIND_NAME[k]])
	return ", ".join(parts)






func _index_solids() -> void :
	_solid.clear()
	var k: = 0
	for bx: Dictionary in _arena.boxes:
		k += 1
		if CampaignBuild.timing and k % 1024 == 0:
			await CampaignBuild.point(&"v_stone")
		if bx.dead:
			continue
		var sz: Vector3 = bx.size
		if sz.y < 0.25:
			continue
		var c: Vector3 = bx.center
		_file_solid(Rect2(c.x - sz.x * 0.5, c.z - sz.z * 0.5, sz.x, sz.z))
	for r: Rect2 in _arena._no_build:


		if _farm_post(r):
			continue
		_file_solid(r)


	var works: = _v.works
	if works != null:
		for list in [works.wreck_sites, works.nest_sites, works.rock_sites]:
			for e: Array in list:
				var q: Vector2 = e[0]
				_file_solid(Rect2(q - Vector2(5.0, 5.0), Vector2(10.0, 10.0)))
		for pts: PackedVector2Array in [works.wire_pts, works.trap_pts]:
			for q in pts:
				_file_solid(Rect2(q - Vector2(4.0, 4.0), Vector2(8.0, 8.0)))


func _file_solid(r: Rect2) -> void :
	for cx in range(floori(r.position.x / SOLID_CELL), floori(r.end.x / SOLID_CELL) + 1):
		for cz in range(floori(r.position.y / SOLID_CELL), floori(r.end.y / SOLID_CELL) + 1):
			var key: = Vector2i(cx, cz)
			if not _solid.has(key):
				_solid[key] = []
			(_solid[key] as Array).append(r)






func _clear(r: Rect2, pad: float) -> bool:
	var half: = _arena.half
	if absf(r.position.x) > half - 6.0 or absf(r.end.x) > half - 6.0\
	or absf(r.position.y) > half - 6.0 or absf(r.end.y) > half - 6.0:
		return false
	if _arena.water != null and not _arena.water.rect_dry(r.grow(0.4), Arena.WATER_MARGIN):
		return false
	for sp in _arena.spawns:
		if r.grow(Arena.SPAWN_CLEAR).has_point(Vector2(sp.x, sp.z)):
			return false
	var g: = r.grow(pad)
	for cx in range(floori(g.position.x / SOLID_CELL), floori(g.end.x / SOLID_CELL) + 1):
		for cz in range(floori(g.position.y / SOLID_CELL), floori(g.end.y / SOLID_CELL) + 1):
			for o: Rect2 in _solid.get(Vector2i(cx, cz), []):
				if g.intersects(o):
					return false
	var go: = r.grow(OWN_GAP)
	for o in _own:
		if go.intersects(o):
			return false
	if _arena.plan != null and not _arena.plan.rect_clear_of_roads(r, 0.4):
		return false
	if _v.works != null and _v.works.near(r.get_center(), maxf(r.size.x, r.size.y) * 0.5 + 3.0):
		return false


	if not _farm_walls and PointSites.look and _v.point_sites != null\
	and _v.point_sites.gap(r.get_center()) < maxf(r.size.x, r.size.y) * 0.5 + pad:
		return false
	return true





func _spans(a: Vector2, b: Vector2, t: float, pad: float, min_len: float) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var len: = a.distance_to(b)
	if len < min_len:
		return out
	var dir: = (b - a) / len
	var n: = int(ceil(len / SPAN_STEP))
	var s0: = -1.0
	for i in n:
		var q0: = a + dir * (float(i) * SPAN_STEP)
		var q1: = a + dir * minf(float(i + 1) * SPAN_STEP, len)
		var ok: = _clear(_seg_rect(q0, q1, t), pad)
		if ok and s0 < 0.0:
			s0 = float(i) * SPAN_STEP
		elif not ok and s0 >= 0.0:
			if float(i) * SPAN_STEP - s0 >= min_len:
				out.append(Vector2(s0, float(i) * SPAN_STEP))
			s0 = -1.0
	if s0 >= 0.0 and len - s0 >= min_len:
		out.append(Vector2(s0, len))
	return out


static func _seg_rect(a: Vector2, b: Vector2, t: float) -> Rect2:
	var lo: = Vector2(minf(a.x, b.x), minf(a.y, b.y))
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.y, b.y))
	if absf(b.x - a.x) >= absf(b.y - a.y):
		return Rect2(lo.x, lo.y - t * 0.5, hi.x - lo.x, t)
	return Rect2(lo.x - t * 0.5, lo.y, t, hi.y - lo.y)




static func _frame(p: TownPlan.Plot) -> Array:
	var r: = p.rect
	var b: = - p.front
	var a: = Vector2(1.0, 0.0) if p.front.x == 0.0 else Vector2(0.0, 1.0)
	var o: = r.position
	if b.y < 0.0:
		o = Vector2(r.position.x, r.end.y)
	elif b.x < 0.0:
		o = Vector2(r.end.x, r.position.y)
	var frontage: = r.size.x if p.front.x == 0.0 else r.size.y
	var depth: = r.size.y if p.front.x == 0.0 else r.size.x
	return [o, a, b, frontage, depth]


static func _lpt(fr: Array, a: float, b: float) -> Vector2:
	return (fr[0] as Vector2) + (fr[1] as Vector2) * a + (fr[2] as Vector2) * b







func _kirkyard() -> void :
	for p: TownPlan.Plot in _v.plots:
		if not p.church:
			continue
		var c: = p.rect.get_center()
		if _arena.building_at(Vector3(c.x, 0.0, c.y), 2.0) == null:
			continue
		var fr: = _frame(p)
		var fw: float = fr[3]
		var dp: float = fr[4]
		var inset: = W0[Kind.KIRK] * 0.5 + PROUD + 0.02
		var gw: = _rng.randf_range(GATE.x, GATE.y)
		var gc: = fw * 0.5
		var plan: Array = []
		var lines: = [[_lpt(fr, inset, inset), _lpt(fr, gc - gw * 0.5, inset), false, true], 
			[_lpt(fr, gc + gw * 0.5, inset), _lpt(fr, fw - inset, inset), true, false], 
			[_lpt(fr, inset, inset), _lpt(fr, inset, dp - inset), false, false], 
			[_lpt(fr, fw - inset, inset), _lpt(fr, fw - inset, dp - inset), false, false], 
			[_lpt(fr, inset, dp - inset), _lpt(fr, fw - inset, dp - inset), false, false]]
		for ln: Array in lines:
			_plan_line(plan, Kind.KIRK, ln[0], ln[1], ln[2], ln[3])
			if CampaignBuild.timing:
				await CampaignBuild.point(&"v_stone")
		for e: Array in plan:
			_commit_wall(e)
			if CampaignBuild.timing:
				await CampaignBuild.point(&"v_stone")




func _plan_line(plan: Array, kind: int, a: Vector2, b: Vector2, pier_a: bool, pier_b: bool, 
		tumble: = 0.0) -> void :
	var t: float = W0[kind] + PROUD * 2.0
	var len: = a.distance_to(b)
	if len < MIN_RUN:
		return
	var dir: = (b - a) / len
	for sp in _spans(a, b, t, PAD[kind], MIN_RUN):
		plan.append([kind, a + dir * sp.x, a + dir * sp.y, pier_a and sp.x < 0.01, 
			pier_b and sp.y > len - 0.01, tumble])





func _fronts(fronts: Array) -> void :
	var k: = 0
	for f: Array in fronts:
		k += 1
		if CampaignBuild.timing and k % 3 == 0:
			await CampaignBuild.point(&"v_stone")
		var fr: Array = f[0]
		var fw: float = fr[3]
		var dp: float = fr[4]
		var gc: float = f[1]
		var gw: = maxf(float(f[2]), GATE.x)
		var inset: = W0[Kind.FRONT] * 0.5 + PROUD + 0.05
		var piers: = _rng.randf() < FRONT_PIERS
		var plan: Array = []
		_plan_line(plan, Kind.FRONT, _lpt(fr, 0.3, inset), _lpt(fr, gc - gw * 0.5, inset), false, piers)
		_plan_line(plan, Kind.FRONT, _lpt(fr, gc + gw * 0.5, inset), _lpt(fr, fw - 0.3, inset), piers, false)
		if _rng.randf() < FRONT_SIDE:
			_plan_line(plan, Kind.FRONT, _lpt(fr, fw - inset, inset + 2.6), _lpt(fr, fw - inset, dp - 0.4), 
				false, false)
		for e: Array in plan:
			_commit_wall(e)
			if CampaignBuild.timing:
				await CampaignBuild.point(&"v_stone")





func _sides(sides: Array) -> void :
	for sd: Array in sides:
		var held: Rect2 = sd[2]
		var g: = held
		for cx in range(floori(g.position.x / SOLID_CELL), floori(g.end.x / SOLID_CELL) + 1):
			for cz in range(floori(g.position.y / SOLID_CELL), floori(g.end.y / SOLID_CELL) + 1):
				var key: = Vector2i(cx, cz)
				if _solid.has(key):
					var keep: Array = []
					for o: Rect2 in _solid[key]:
						if not o.is_equal_approx(held):
							keep.append(o)
					_solid[key] = keep


	var t: float = W0[Kind.FRONT] + PROUD * 2.0
	for sd: Array in sides:
		var a: Vector2 = sd[0]
		var b: Vector2 = sd[1]
		var len: = a.distance_to(b)
		if len < SIDE_RUN:
			continue
		var dir: = (b - a) / len
		for sp in _spans(a, b, t, SIDE_PAD, SIDE_RUN):
			_commit_wall([Kind.FRONT, a + dir * sp.x, a + dir * sp.y, false, false, 0.0])
			yard_sides += 1





func _gardens() -> void :
	var k: = 0
	for g: VillagePlan.Garden in _v.gardens:
		k += 1
		if CampaignBuild.timing and k % 3 == 0:
			await CampaignBuild.point(&"v_stone")
		if _rng.randf() >= GARDEN_SHARE:
			continue
		var r: = g.rect
		var inset: = W0[Kind.FIELD] * 0.5 + PROUD + 0.9
		var a: Vector2
		var b: Vector2
		var back_in: Vector2
		if g.front.x == 0.0:
			var z: = r.position.y + inset if g.front.y > 0.0 else r.end.y - inset
			a = Vector2(r.position.x + 0.6, z)
			b = Vector2(r.end.x - 0.6, z)
			back_in = Vector2(0.0, signf(g.front.y))
		else:
			var x: = r.position.x + inset if g.front.x > 0.0 else r.end.x - inset
			a = Vector2(x, r.position.y + 0.6)
			b = Vector2(x, r.end.y - 0.6)
			back_in = Vector2(signf(g.front.x), 0.0)
		var tumble: = _rng.randf_range(0.2, 0.8) if _rng.randf() < TUMBLED_SHARE else 0.0
		var plan: Array = []
		var len: = a.distance_to(b)
		if len > SLAP_LEN and _rng.randf() < SLAP_SHARE:
			var at: = _rng.randf_range(0.3, 0.7) * len
			var sw: = _rng.randf_range(SLAP_W.x, SLAP_W.y)
			var dir: = (b - a) / len
			_plan_line(plan, Kind.FIELD, a, a + dir * (at - sw * 0.5), false, false, tumble)
			_plan_line(plan, Kind.FIELD, a + dir * (at + sw * 0.5), b, false, false, 0.0)
		else:
			_plan_line(plan, Kind.FIELD, a, b, false, false, tumble)
		if not plan.is_empty() and _rng.randf() < GARDEN_RETURN:


			var e0: Array = plan[0] if _rng.randf() < 0.5 else plan[plan.size() - 1]
			var end: Vector2 = e0[1] if e0 == plan[0] else e0[2]
			var th: float = W0[Kind.FIELD] * 0.5 + PROUD
			var from: = end + back_in * th
			var reach: = _rng.randf_range(4.5, 9.0)
			_plan_line(plan, Kind.FIELD, from, from + back_in * reach, false, false)
		for e: Array in plan:
			_commit_wall(e)
			if CampaignBuild.timing:
				await CampaignBuild.point(&"v_stone")




func _folds() -> void :
	var want: = 1 if _arena.half < 260.0 else 2
	var placed: = 0
	var tries: = 0
	while placed < want and tries < 80:
		tries += 1
		var th: = _rng.randf() * TAU
		var dist: = _v.outline_at(th) + _rng.randf_range(15.0, 32.0)
		var p: = _v.centre + Vector2.from_angle(th) * dist
		var w: = _rng.randf_range(FOLD_SIZE.x, FOLD_SIZE.y)
		var d: = _rng.randf_range(FOLD_DEPTH.x, FOLD_DEPTH.y)
		var t: float = W0[Kind.FOLD] + PROUD * 2.0
		var rect: = Rect2(p - Vector2(w, d) * 0.5, Vector2(w, d))
		if not _clear(rect, PAD[Kind.FOLD]):
			continue

		var to_v: = (_v.centre - p)
		var gate_side: = 0
		if absf(to_v.x) > absf(to_v.y):
			gate_side = 1 if to_v.x > 0.0 else 3
		else:
			gate_side = 2 if to_v.y > 0.0 else 0
		var x0: = rect.position.x + t * 0.5
		var x1: = rect.end.x - t * 0.5
		var z0: = rect.position.y + t * 0.5
		var z1: = rect.end.y - t * 0.5


		var sides: = [[Vector2(x0 - t * 0.5, z0), Vector2(x1 + t * 0.5, z0)], 
			[Vector2(x1, z0 + t * 0.5), Vector2(x1, z1 - t * 0.5)], 
			[Vector2(x0 - t * 0.5, z1), Vector2(x1 + t * 0.5, z1)], 
			[Vector2(x0, z0 + t * 0.5), Vector2(x0, z1 - t * 0.5)]]
		var plan: Array = []
		for i in 4:
			var sa: Vector2 = sides[i][0]
			var sb: Vector2 = sides[i][1]
			if i != gate_side:
				plan.append([Kind.FOLD, sa, sb, false, false, 0.0])
				continue
			var len: = sa.distance_to(sb)
			var gw: = _rng.randf_range(GATE.x, GATE.y)
			var at: = _rng.randf_range(0.35, 0.65) * len
			var dir: = (sb - sa) / len
			var p0: = at - gw * 0.5
			var p1: = at + gw * 0.5
			if p0 >= 1.2:
				plan.append([Kind.FOLD, sa, sa + dir * p0, false, false, 0.0])
			if len - p1 >= 1.2:
				plan.append([Kind.FOLD, sa + dir * p1, sb, false, false, 0.0])
		for e: Array in plan:
			_commit_wall(e)
		placed += 1










func _farmyard() -> void :
	if not PointSites.look or _v.point_sites == null:
		return
	for s: PointSites.Site in _v.point_sites.sites:
		if s.kind != PointSites.Kind.ROCKS or s.walls.is_empty():
			continue
		var keep: = _rng
		_rng = RandomNumberGenerator.new()
		_rng.seed = hash([roundi(s.at.x * 10.0), roundi(s.at.y * 10.0), 53710])
		_farm_walls = true
		var plan: Array = []
		for e: Array in s.walls:

			var kind: = Kind.FRONT if e.size() > 5 and bool(e[5]) else Kind.FIELD
			_plan_line(plan, kind, e[0], e[1], bool(e[3]), bool(e[4]), float(e[2]))
		var before: = runs
		var m0: = wall_m
		for e: Array in plan:
			_commit_wall(e)
		_farm_walls = false
		_rng = keep
		if UserArgs.args.has("--sitelog"):
			var asked: = 0.0
			for e: Array in s.walls:
				asked += (e[0] as Vector2).distance_to(e[1])
			print("[sitelog] %s: farmyard walls %d runs, %.0f m laid of %.0f m planned"
				%[s.letter, runs - before, wall_m - m0, asked])



func _farm_post(r: Rect2) -> bool:
	if not PointSites.look or _v.point_sites == null:
		return false
	for s: PointSites.Site in _v.point_sites.sites:
		if s.kind == PointSites.Kind.ROCKS and r.get_center().distance_to(s.at) < 0.5:
			return true
	return false




func _remnants() -> void :
	var want: = 1 + (1 if _rng.randf() < 0.5 else 0)
	var placed: = 0
	var tries: = 0
	while placed < want and tries < 60:
		tries += 1
		var th: = _rng.randf() * TAU
		var p: = _v.centre + Vector2.from_angle(th) * (_v.outline_at(th) + _rng.randf_range(10.0, 40.0))
		var len: = _rng.randf_range(6.0, 10.5)
		var dir: = Vector2(1.0, 0.0) if _rng.randf() < 0.5 else Vector2(0.0, 1.0)
		var a: = p - dir * len * 0.5
		var b: = p + dir * len * 0.5
		var t: float = W0[Kind.RUIN] + PROUD * 2.0
		if not _clear(_seg_rect(a, b, t), PAD[Kind.RUIN]):
			continue
		_commit_wall([Kind.RUIN, a, b, false, false, _rng.randf_range(0.5, 1.0)])
		placed += 1





func _cairns() -> void :
	var want: = _rng.randi_range(3, 6)
	var tries: = 0
	while heaps < want and tries < 90:
		tries += 1
		var p: Vector2
		if tries % 3 != 0 and not _v.gardens.is_empty():
			var g: VillagePlan.Garden = _v.gardens[_rng.randi() % _v.gardens.size()]
			var r: = g.rect.grow(-2.6)
			if r.size.x < 1.0 or r.size.y < 1.0:
				continue
			p = r.position + Vector2(_rng.randf() * r.size.x, _rng.randf() * r.size.y)
		elif not VillagePlan.backdrop:
			var th: = _rng.randf() * TAU
			p = _v.centre + Vector2.from_angle(th) * (_v.outline_at(th) + _rng.randf_range(4.0, 18.0))
		else:
			continue
		var rad: = _rng.randf_range(CAIRN_R.x, CAIRN_R.y)
		var side: = rad * 1.5
		var foot: = Rect2(p - Vector2(side, side) * 0.5, Vector2(side, side))
		if not _clear(foot.grow(rad * 0.25), PAD[Kind.CAIRN]):
			continue
		var w: = Wall.new()
		w.kind = Kind.CAIRN
		w.centre = p
		w.rad = rad
		w.foot = foot
		w.a = p
		w.b = p
		w.h = H[Kind.CAIRN]
		w.t = side
		w.bays = 1
		w.bay_len = side
		w.run_len = side
		w.seed = _rng.randi()
		w.down.resize(1)
		w.a3 = Vector3(p.x, 0.0, p.y)
		w.u3 = Vector3.RIGHT
		w.v3 = Vector3.BACK
		w.bw = Basis.IDENTITY
		w.chunk = Vector2i(floori(p.x / CHUNK), floori(p.y / CHUNK))
		var id: = _register(p, Vector3(side, w.h, side))
		if id < 0:
			continue
		w.boxes.append(Vector3i(id, 0, 1))
		_arena.reserve(foot)
		_own.append(foot)
		_file_wall(w, foot)
		heaps += 1




func _commit_wall(e: Array) -> void :
	var kind: int = e[0]
	var a: Vector2 = e[1]
	var b: Vector2 = e[2]
	var len: = a.distance_to(b)
	if len < 1.2:
		return
	var w: = Wall.new()
	w.kind = kind
	w.a = a
	w.b = b
	w.run_len = len
	w.dir = (b - a) / len
	w.side = Vector2( - w.dir.y, w.dir.x)
	w.along_x = absf(w.dir.x) > 0.5
	w.h = H[kind]
	w.w0 = W0[kind]
	w.t = w.w0 + PROUD * 2.0
	w.hf = w.h - COPE_MEAN
	w.pier_a = e[3]
	w.pier_b = e[4]
	w.bays = maxi(1, int(round(len / BAY)))
	w.bay_len = len / float(w.bays)
	w.seed = _rng.randi()
	w.down.resize(w.bays)
	var c: = (a + b) * 0.5
	w.chunk = Vector2i(floori(c.x / CHUNK), floori(c.y / CHUNK))
	w.a3 = Vector3(a.x, 0.0, a.y)
	w.u3 = Vector3(w.dir.x, 0.0, w.dir.y)
	w.v3 = Vector3(w.side.x, 0.0, w.side.y)
	w.bw = Basis(w.u3, Vector3.UP, w.v3)


	var tumble: float = e[5]
	if tumble > 0.0 and w.bays >= 3:
		var k: = clampi(int(tumble * float(w.bays)), 1, w.bays - 2) if kind != Kind.RUIN\
		else clampi(int(tumble * float(w.bays)), 0, w.bays - 1)
		w.down[k] = 1
		if w.bays >= 5 and (w.seed & 1) == 1 and k + 1 < w.bays - 1:
			w.down[k + 1] = 1
		if kind == Kind.RUIN:

			w.down[w.bays - 1 if k * 2 < w.bays else 0] = 1
	for k in w.bays:
		tumbled += int(w.down[k])
	_register_standing(w)
	if w.boxes.is_empty():
		return
	var r: = _seg_rect(a, b, w.t)
	_arena.reserve(r)
	_own.append(r)
	_file_wall(w, r)
	runs += 1
	wall_m += len
	by_kind[kind] += 1


func _file_wall(w: Wall, r: Rect2) -> void :
	var wi: = walls.size()
	walls.append(w)
	_bounds = r if wi == 0 else _bounds.merge(r)
	for cx in range(floori(r.position.x / RUN_CELL), floori(r.end.x / RUN_CELL) + 1):
		for cz in range(floori(r.position.y / RUN_CELL), floori(r.end.y / RUN_CELL) + 1):
			var key: = Vector2i(cx, cz)
			var ids: PackedInt32Array = _cells.get(key, PackedInt32Array())
			ids.append(wi)
			_cells[key] = ids





func _register(c: Vector2, size: Vector3) -> int:
	var id: = _arena.add_box(Vector3(c.x, 0.0, c.y), size, null, {"dress": false, "fixed": true})
	if breakable and id >= 0:
		_arena.boxes[id]["stone"] = true
	return id


func _register_standing(w: Wall) -> void :
	w.boxes.clear()
	var k: = 0
	while k < w.bays:
		if w.down[k] != 0:
			k += 1
			continue
		var e: = k
		while e < w.bays and w.down[e] == 0:
			e += 1
		var id: = _add_stretch(w, k, e)
		if id >= 0:
			w.boxes.append(Vector3i(id, k, e))
		k = e


func _add_stretch(w: Wall, k0: int, k1: int) -> int:
	var q0: = w.a + w.dir * (w.bay_len * float(k0))
	var q1: = w.a + w.dir * (w.bay_len * float(k1))
	var c: = (q0 + q1) * 0.5
	var l: = q0.distance_to(q1)
	var size: = Vector3(l, w.h, w.t) if w.along_x else Vector3(w.t, w.h, l)
	return _register(c, size)


func _bay_rect(w: Wall, k0: int, k1: int) -> Rect2:
	return _seg_rect(w.a + w.dir * (w.bay_len * float(k0)), w.a + w.dir * (w.bay_len * float(k1)), w.t)




func _draw() -> void :
	if walls.is_empty():
		return
	if _block == null or _made_far != far_mesh:
		_block = _block_mesh()
		_lump = _lump_mesh()
		_made_far = far_mesh
	if _rots.is_empty():
		_rots = _cube_rots()
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://shaders/stone_wall.gdshader")
	if _winter:
		_mat.set_shader_parameter("snow_amount", 1.0)
	elif _desert:
		_mat.set_shader_parameter("catch_colour", Color(0.76, 0.67, 0.5))
		_mat.set_shader_parameter("catch_amount", 0.55)
	else:
		_mat.set_shader_parameter("catch_amount", 0.0)
	for wi in walls.size():
		var w: = walls[wi]
		var tl: = Time.get_ticks_usec()
		if w.kind == Kind.CAIRN:
			_lay_cairn(wi, w)
		else:
			_lay_wall(wi, w)
		if UserArgs.args.has("--stonelog") and Time.get_ticks_usec() - tl > 5000:
			print("[stonelog] laying wall %d (kind %d, %.0f m): %.1f ms" % [wi, w.kind, w.run_len, 
				float(Time.get_ticks_usec() - tl) / 1000.0])
		if CampaignBuild.timing:
			await CampaignBuild.point(&"v_stone")
	for key in _chunks:
		var ch: Chunk = _chunks[key]
		ch.mm = _make_mm(ch.stones, _block, "StoneWall_%d_%d" % [key.x, key.y], ch)
		if not ch.snow.is_empty():
			ch.smm = _make_mm(ch.snow, _lump, "StoneWallSnow_%d_%d" % [key.x, key.y], ch)
		if CampaignBuild.timing:
			await CampaignBuild.point(&"v_stone")


func _make_mm(buf: PackedFloat32Array, mesh: Mesh, nm: String, ch: Chunk) -> MultiMesh:
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = int(float(buf.size()) / float(STRIDE))
	mm.buffer = buf


	mm.custom_aabb = AABB(ch.lo - Vector3(5.0, 1.0, 5.0), ch.hi - ch.lo + Vector3(10.0, 3.0, 10.0))
	var mi: = MultiMeshInstance3D.new()
	mi.name = nm
	mi.multimesh = mm
	mi.material_override = _mat

	if mesh == _lump:
		ch.smmi = mi
	else:
		ch.mmi = mi
	if _far:
		mi.lod_bias = 0.0
	add_child(mi)
	return mm


func _chunk(key: Vector2i) -> Chunk:
	var ch: Chunk = _chunks.get(key)
	if ch == null:
		ch = Chunk.new()
		ch.key = key
		_chunks[key] = ch
	return ch




func view(zoom: float) -> void :
	if zoom > far_at.x:
		_far_band = true
	elif zoom < far_at.y:
		_far_band = false
	set_far(_far_band and far_on)


static func _far_at_arg() -> Vector2:
	for a in UserArgs.args:
		if String(a).begins_with("--wallfarat="):
			var on_z: = maxf(float(String(a).get_slice("=", 1)), 20.0)
			return Vector2(on_z, on_z * (FAR_OFF / FAR_ON))
	return Vector2(FAR_ON, FAR_OFF)




func set_far(on: bool) -> void :
	if on == _far:
		return
	_far = on
	var bias: = 0.0 if on else 1.0
	for key in _chunks:
		var ch: Chunk = _chunks[key]
		if ch.mmi != null and is_instance_valid(ch.mmi):
			ch.mmi.lod_bias = bias
		if ch.smmi != null and is_instance_valid(ch.smmi):
			ch.smmi.lod_bias = bias


static func _put(buf: PackedFloat32Array, b: Basis, o: Vector3, col: Color, cu: Color) -> void :
	buf.append(b.x.x)
	buf.append(b.y.x)
	buf.append(b.z.x)
	buf.append(o.x)
	buf.append(b.x.y)
	buf.append(b.y.y)
	buf.append(b.z.y)
	buf.append(o.y)
	buf.append(b.x.z)
	buf.append(b.y.z)
	buf.append(b.z.z)
	buf.append(o.z)
	buf.append(col.r)
	buf.append(col.g)
	buf.append(col.b)
	buf.append(col.a)
	buf.append(cu.r)
	buf.append(cu.g)
	buf.append(cu.b)
	buf.append(cu.a)


static func _set_xf(buf: PackedFloat32Array, i: int, b: Basis, o: Vector3) -> void :
	var k: = i * STRIDE
	buf[k] = b.x.x
	buf[k + 1] = b.y.x
	buf[k + 2] = b.z.x
	buf[k + 3] = o.x
	buf[k + 4] = b.x.y
	buf[k + 5] = b.y.y
	buf[k + 6] = b.z.y
	buf[k + 7] = o.y
	buf[k + 8] = b.x.z
	buf[k + 9] = b.y.z
	buf[k + 10] = b.z.z
	buf[k + 11] = o.z


static func _xf_at(buf: PackedFloat32Array, i: int) -> Transform3D:
	var k: = i * STRIDE
	return Transform3D(Vector3(buf[k], buf[k + 4], buf[k + 8]), 
		Vector3(buf[k + 1], buf[k + 5], buf[k + 9]), 
		Vector3(buf[k + 2], buf[k + 6], buf[k + 10]), 
		Vector3(buf[k + 3], buf[k + 7], buf[k + 11]))




func _stone(wi: int, w: Wall, k: int, b: Basis, o: Vector3, col: Color, cu: Color, 
		rr: RandomNumberGenerator) -> void :
	var ch: = _chunk(w.chunk)
	if w.down[k] != 0:
		if col.a < 0.0:
			return
		var res: = _rubble(w, k, b, o, 0.0, 0.0, rr)
		b = res[0]
		o = res[1]
	_put(ch.stones, b, o, col, cu)
	ch.owner.append(wi * BAY_CODE + k)
	ch.lo = ch.lo.min(o)
	ch.hi = ch.hi.max(o)


func _snow(wi: int, w: Wall, k: int, b: Basis, o: Vector3) -> void :
	if w.down[k] != 0:
		return
	var ch: = _chunk(w.chunk)
	_put(ch.snow, b, o, Color(1, 1, 1, 1), Color(0.0, 0.0, 0.0, 1.0))
	ch.sowner.append(wi * BAY_CODE + k)





const CATCH_FACE: = 0.42
const CATCH_FOOT: = 0.25
const CATCH_COPE: = 0.85
const CATCH_THROUGH: = 1.0


func _stone_col(r: RandomNumberGenerator, shade: = 1.0, catch: = CATCH_FACE) -> Color:
	var cols: Array = SAND_COLS if _desert else STONE_COLS
	var x: = r.randf()
	var i: = 0
	while i < STONE_ODDS.size() - 1 and x > float(STONE_ODDS[i]):
		x -= float(STONE_ODDS[i])
		i += 1
	var c: Color = cols[i]
	var j: = r.randf_range(-0.035, 0.035)
	var lin: = Color(clampf((c.r + j) * shade, 0.0, 1.0), clampf((c.g + j) * shade, 0.0, 1.0), 
		clampf((c.b + j * 0.8) * shade, 0.0, 1.0)).srgb_to_linear()
	lin.a = catch
	return lin


func _custom(r: RandomNumberGenerator, lichen: float, moss: float) -> Color:
	return Color(r.randf(), lichen if r.randf() < 0.45 else lichen * 0.2, 
		moss * r.randf(), 0.0)


func _bay_of(w: Wall, along: float) -> int:
	return clampi(floori(along / w.bay_len), 0, w.bays - 1)



func _half_w(w: Wall, y: float) -> float:
	return w.w0 * 0.5 - BATTER * clampf(y, 0.0, w.hf)




func _courses(r: RandomNumberGenerator, y0: float, y1: float, foundation: bool) -> Array[Vector2]:
	var out: Array[Vector2] = []
	var y: = y0
	var first: = foundation
	while y < y1 - 0.02:
		var hc: = r.randf_range(0.2, 0.27) if first\
		else r.randf_range(0.11, 0.19) * lerpf(1.08, 0.86, clampf(y, 0.0, 1.0))
		first = false
		if y + hc > y1 - 0.07:
			hc = y1 - y
		out.append(Vector2(y, hc))
		y += hc
	return out


func _lay_wall(wi: int, w: Wall) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = w.seed
	var rr: = RandomNumberGenerator.new()
	rr.seed = w.seed ^ 32331
	var s_lo: = PIER if w.pier_a else 0.0
	var s_hi: = w.run_len - (PIER if w.pier_b else 0.0)
	var hf: = w.hf
	var batter_ang: = atan(BATTER)
	var yt0: = r.randf_range(0.4, 0.5)
	var ht: = r.randf_range(0.11, 0.14)

	var thr: = PackedFloat32Array()
	var tl: = PackedFloat32Array()
	var s: = s_lo + r.randf_range(0.5, 0.9)
	while s < s_hi - 0.45:
		thr.append(s)
		tl.append(r.randf_range(0.2, 0.3))
		s += r.randf_range(0.95, 1.45)
	var lichen_run: = r.randf_range(0.3, 1.0)
	for face: float in [-1.0, 1.0]:
		var courses: = _courses(r, -0.05, yt0, true)
		var ci_through: = courses.size()
		courses.append(Vector2(yt0, ht))
		courses.append_array(_courses(r, yt0 + ht, hf, false))
		for ci in courses.size():
			var cv: = courses[ci]
			var through: = ci == ci_through
			var foundation: = ci == 0
			var sx: = s_lo + 0.01
			var first: = true
			var hole: = 0
			while sx < s_hi - 0.06:
				var L: = r.randf_range(0.42, 0.78) if foundation else r.randf_range(0.22, 0.5)
				if first:
					L *= r.randf_range(0.35, 1.0)
					first = false
				var jump: = -1.0
				if through:
					while hole < thr.size() and thr[hole] + tl[hole] * 0.5 < sx:
						hole += 1
					if hole < thr.size():
						var h0: = thr[hole] - tl[hole] * 0.5 - 0.015
						if sx + L > h0:
							L = h0 - sx
							jump = thr[hole] + tl[hole] * 0.5 + 0.015
				L = minf(L, s_hi - 0.01 - sx)
				if L >= 0.07:
					var hc: = cv.y - r.randf_range(0.012, 0.028)
					var d: = r.randf_range(0.26, 0.34) if foundation else r.randf_range(0.2, 0.3)
					var ym: = cv.x + cv.y * 0.5
					var proud: = r.randf_range(-0.014, 0.02) + (PROUD if foundation else 0.0)
					var across: float = face * (_half_w(w, ym) - d * 0.5 + proud)
					var along: = sx + L * 0.5
					var tilt: = Vector3( - face * batter_ang + r.randf_range(-0.05, 0.05), 
						r.randf_range(-0.06, 0.06), r.randf_range(-0.045, 0.045))
					var b: = w.bw * Basis.from_euler(tilt)\
					* Basis.from_scale(Vector3(L - r.randf_range(0.01, 0.03), hc, d))\
					* _rots[r.randi() % 24]
					var o: = w.a3 + w.u3 * along + Vector3.UP * ym + w.v3 * across
					var col: = _stone_col(r, 0.9 if foundation else 1.0, CATCH_FOOT if foundation else CATCH_FACE)
					var cu: = _custom(r, lichen_run * clampf(ym + 0.3, 0.3, 1.0), 
						0.9 if foundation else (0.45 if ym < 0.4 else 0.0))
					_stone(wi, w, _bay_of(w, along), b, o, col, cu, rr)
				if jump > 0.0:
					sx = jump
				else:
					sx += maxf(L, 0.07)

	for i in thr.size():
		var ym: = yt0 + ht * 0.5
		var proj: = r.randf_range(0.06, 0.12)
		var wd: = _half_w(w, ym) * 2.0 + proj * 2.0
		var b: = w.bw * Basis.from_euler(Vector3(r.randf_range(-0.03, 0.03), r.randf_range(-0.05, 0.05), 
			r.randf_range(-0.03, 0.03))) * Basis.from_scale(Vector3(tl[i], ht - 0.01, wd)) * _rots[r.randi() % 24]
		var shift: = r.randf_range(-0.03, 0.03)
		var o: = w.a3 + w.u3 * thr[i] + Vector3.UP * ym + w.v3 * shift
		var k: = _bay_of(w, thr[i])
		_stone(wi, w, k, b, o, _stone_col(r, 1.04, CATCH_THROUGH), _custom(r, lichen_run, 0.0), rr)
		if _winter:
			for face: float in [-1.0, 1.0]:
				var sb: = w.bw * Basis.from_scale(Vector3(tl[i] * 0.95, r.randf_range(0.035, 0.055), 
					proj + 0.05))
				var so: = w.a3 + w.u3 * thr[i] + Vector3.UP * (yt0 + ht - 0.01)\
				+ w.v3 * (shift + face * (_half_w(w, ym) + proj * 0.5))
				_snow(wi, w, k, sb, so)

	for k in w.bays:
		var k0: = maxf(w.bay_len * float(k) + 0.1, s_lo + 0.05)
		var k1: = minf(w.bay_len * float(k + 1) - 0.1, s_hi - 0.05)
		if k1 - k0 < 0.2:
			continue
		var cw: = (w.w0 + (w.w0 - 2.0 * BATTER * hf)) * 0.5 - 0.14
		var b: = w.bw * Basis.from_scale(Vector3(k1 - k0, hf - 0.03, cw))
		var o: = w.a3 + w.u3 * ((k0 + k1) * 0.5) + Vector3.UP * ((hf - 0.03) * 0.5)
		_stone(wi, w, k, b, o, CORE, Color(r.randf(), 0.0, 0.0, 0.0), rr)

	for end in 2:
		if (end == 0 and w.pier_a) or (end == 1 and w.pier_b):
			continue
		var y: = -0.05
		while y < hf - 0.05:
			var hc: = minf(r.randf_range(0.14, 0.2), hf - y)
			var L: = r.randf_range(0.24, 0.34)
			var ym: = y + hc * 0.5
			var along: = (0.01 + L * 0.5) if end == 0 else (w.run_len - 0.01 - L * 0.5)
			var b: = w.bw * Basis.from_euler(Vector3(r.randf_range(-0.03, 0.03), r.randf_range(-0.04, 0.04), 
				r.randf_range(-0.03, 0.03)))\
				* Basis.from_scale(Vector3(L, hc - 0.02, _half_w(w, ym) * 2.0 + 0.01)) * _rots[r.randi() % 24]
			var o: = w.a3 + w.u3 * along + Vector3.UP * ym
			_stone(wi, w, _bay_of(w, along), b, o, _stone_col(r), _custom(r, lichen_run, 0.2), rr)
			y += hc

	var top_w: = w.w0 - 2.0 * BATTER * hf
	var lean: = r.randf_range(0.04, 0.13) * (1.0 if r.randf() < 0.5 else -1.0)
	var tops: = PackedVector2Array()
	s = s_lo + 0.02
	while s < s_hi - 0.06:
		var th: = r.randf_range(0.075, 0.19)
		if s + th > s_hi - 0.02:
			break
		var hc: = r.randf_range(COPE.x, COPE.y)
		if r.randf() < 0.08:
			hc = r.randf_range(0.31, 0.37)
		var wd: = top_w + r.randf_range(0.02, 0.08)
		var ang: = lean + r.randf_range(-0.07, 0.07)
		var along: = s + th * 0.5
		var b: = w.bw * Basis.from_euler(Vector3(r.randf_range(-0.04, 0.04), r.randf_range(-0.06, 0.06), ang))\
		* Basis.from_scale(Vector3(th, hc, wd)) * _rots[r.randi() % 24]
		var o: = w.a3 + w.u3 * along + Vector3.UP * (hf - 0.035 + hc * 0.5)
		_stone(wi, w, _bay_of(w, along), b, o, _stone_col(r, 0.95, CATCH_COPE), 
			_custom(r, clampf(lichen_run + 0.3, 0.0, 1.0), 0.0), rr)
		tops.append(Vector2(along, hf - 0.035 + hc * cos(ang) + th * 0.5 * absf(sin(ang))))
		s += th + r.randf_range(0.004, 0.02)

	if w.pier_a:
		_lay_pier(wi, w, PIER * 0.5, r, rr)
	if w.pier_b:
		_lay_pier(wi, w, w.run_len - PIER * 0.5, r, rr)
	if _winter:
		_lay_snow(wi, w, tops, s_lo, s_hi, top_w, r)

	if _winter:
		for k in w.bays:
			if w.down[k] == 0:
				continue
			var ch: = _chunk(w.chunk)
			for i in 2:
				var along: = w.bay_len * (float(k) + r.randf_range(0.25, 0.75))
				var b: = w.bw * Basis.from_euler(Vector3(0.0, r.randf_range(-0.4, 0.4), 0.0))\
				* Basis.from_scale(Vector3(r.randf_range(0.7, 1.1), r.randf_range(0.14, 0.24), 
					r.randf_range(0.8, 1.3)))
				var o: = w.a3 + w.u3 * along + w.v3 * r.randf_range(-0.3, 0.3) + Vector3.UP * r.randf_range(0.0, 0.12)
				_put(ch.snow, b, o, Color(1, 1, 1, 1), Color(0.0, 0.0, 0.0, 1.0))
				ch.sowner.append(-1)


func _lay_pier(wi: int, w: Wall, along: float, r: RandomNumberGenerator, rr: RandomNumberGenerator) -> void :
	var k: = _bay_of(w, along)
	var y: = -0.05
	var n: = 0
	var tone: = r.randf_range(1.02, 1.12)
	while y < PIER_H - 0.2:
		var hc: = minf(r.randf_range(0.2, 0.28), PIER_H - 0.12 - y)
		var ym: = y + hc * 0.5
		for half: float in [-1.0, 1.0]:
			var size: Vector3
			var off: Vector3
			if n % 2 == 0:
				size = Vector3(PIER * 0.5 - 0.012, hc - 0.015, PIER - 0.01)
				off = w.u3 * (half * PIER * 0.25)
			else:
				size = Vector3(PIER - 0.01, hc - 0.015, PIER * 0.5 - 0.012)
				off = w.v3 * (half * PIER * 0.25)
			var b: = w.bw * Basis.from_euler(Vector3(r.randf_range(-0.015, 0.015), r.randf_range(-0.02, 0.02), 
				r.randf_range(-0.015, 0.015))) * Basis.from_scale(size) * _rots[r.randi() % 24]
			var o: = w.a3 + w.u3 * along + off + Vector3.UP * ym
			_stone(wi, w, k, b, o, _stone_col(r, tone), _custom(r, 0.5, 0.2), rr)
		y += hc
		n += 1
	var cap: = w.bw * Basis.from_scale(Vector3(PIER + 0.1, 0.12, PIER + 0.1))
	var co: = w.a3 + w.u3 * along + Vector3.UP * (y + 0.06)
	_stone(wi, w, k, cap, co, _stone_col(r, tone * 0.96, CATCH_COPE), _custom(r, 0.6, 0.0), rr)
	if _winter:
		var sb: = w.bw * Basis.from_scale(Vector3(PIER + 0.12, r.randf_range(0.12, 0.17), PIER + 0.12))
		_snow(wi, w, k, sb, co + Vector3.UP * 0.04)



func _lay_snow(wi: int, w: Wall, tops: PackedVector2Array, s_lo: float, s_hi: float, 
		top_w: float, r: RandomNumberGenerator) -> void :
	var s: = s_lo + 0.04
	var ti: = 0
	while s < s_hi - 0.08:
		var len: = r.randf_range(0.55, 0.85)
		var mid: = minf(s + len * 0.5, s_hi - len * 0.3)
		var top: = w.hf + 0.2
		var any: = false
		while ti < tops.size() and tops[ti].x < mid - len * 0.4:
			ti += 1
		var j: = ti
		while j < tops.size() and tops[j].x <= mid + len * 0.4:
			top = tops[j].y if not any else maxf(top, tops[j].y)
			any = true
			j += 1
		var edge: = s < s_lo + 0.3 or s > s_hi - 0.5
		if r.randf() < 0.12 and not edge:
			s += len * 0.5
			continue
		var th: = r.randf_range(0.035, 0.07) + (0.04 if r.randf() < 0.15 else 0.0)
		var wd: = top_w + r.randf_range(0.03, 0.1)
		var b: = w.bw * Basis.from_euler(Vector3(0.0, r.randf_range(-0.06, 0.06), r.randf_range(-0.04, 0.04)))\
		* Basis.from_scale(Vector3(len, th + 0.05, wd))
		var o: = w.a3 + w.u3 * mid + Vector3.UP * (top - 0.05) + w.v3 * r.randf_range(-0.02, 0.02)
		_snow(wi, w, _bay_of(w, mid), b, o)
		s += len * r.randf_range(0.4, 0.55)
	var wind: = WIND_FROM.normalized()
	for face: float in [-1.0, 1.0]:

		var lee: bool = w.side.dot(wind) * face < 0.0
		var deep: = 1.3 if lee else 0.8
		s = s_lo - 0.05
		while s < s_hi:
			var len: = r.randf_range(0.8, 1.3)
			var mid: = clampf(s + len * 0.5, s_lo + 0.2, s_hi - 0.2)
			var hgt: = r.randf_range(0.1, 0.2) * deep
			var out: = r.randf_range(0.34, 0.6) * deep
			var b: = w.bw * Basis.from_euler(Vector3(0.0, r.randf_range(-0.08, 0.08), 0.0))\
			* Basis.from_scale(Vector3(len, hgt, out * 2.0))
			var o: = w.a3 + w.u3 * mid + Vector3.UP * -0.03 + w.v3 * (face * (w.w0 * 0.5 + out * 0.12))
			_snow(wi, w, _bay_of(w, mid), b, o)
			s += len * r.randf_range(0.5, 0.7)





func _lay_cairn(wi: int, w: Wall) -> void :
	var r: = RandomNumberGenerator.new()
	r.seed = w.seed
	var rr: = RandomNumberGenerator.new()
	rr.seed = w.seed ^ 32331
	var hc: = w.h
	var ch0: = _chunk(w.chunk)
	_put(ch0.snow, Basis.from_euler(Vector3(0.0, r.randf() * TAU, 0.0))
		* Basis.from_scale(Vector3(w.rad * 1.75, hc * 0.9, w.rad * 1.75)), w.a3 + Vector3.UP * -0.02, 
		CORE, Color(r.randf(), 0.0, 0.0, 0.0))
	ch0.sowner.append(wi * BAY_CODE)
	var y: = -0.05
	var ring: = 0
	while y < hc - 0.26:
		var ch: = r.randf_range(0.17, 0.25) * (1.0 - 0.25 * y / hc)
		var f: = clampf((y + ch * 0.5) / hc, 0.0, 1.0)
		var rad: = w.rad * (1.0 - 0.8 * pow(f, 1.4)) + 0.06
		var n: = maxi(4, int(TAU * rad / r.randf_range(0.3, 0.38)))
		var ph: = r.randf() * TAU

		var lean: = atan(0.8 * 1.4 * pow(maxf(f, 0.05), 0.4) * w.rad / hc) * 0.8
		for i in n:
			var a: = ph + TAU * (float(i) + r.randf_range(-0.22, 0.22)) / float(n)
			var d: = r.randf_range(0.24, 0.34)
			var L: = minf(TAU * rad / float(n) * r.randf_range(0.95, 1.2), 0.52)
			var out: = Vector3(cos(a), 0.0, sin(a))
			var tang: = Vector3( - sin(a), 0.0, cos(a))
			var b: = Basis( - tang, Vector3.UP, out)\
			* Basis.from_euler(Vector3( - lean + r.randf_range(-0.12, 0.12), r.randf_range(-0.12, 0.12), 
				r.randf_range(-0.12, 0.12)))\
				* Basis.from_scale(Vector3(L, ch - 0.01, d)) * _rots[r.randi() % 24]
			var o: = w.a3 + out * (rad - d * 0.42) + Vector3.UP * (y + ch * 0.5)
			_stone(wi, w, 0, b, o, _stone_col(r, 0.97 if ring > 0 else 0.9, CATCH_COPE if ring > 1 else CATCH_FACE), 
				_custom(r, r.randf_range(0.2, 0.9), 0.5 if ring == 0 else 0.0), rr)
		y += ch * 0.82
		ring += 1
	var top_y: = y
	for i in r.randi_range(2, 3):
		var b: = Basis.from_euler(Vector3(r.randf_range(-0.25, 0.25), r.randf() * TAU, r.randf_range(-0.25, 0.25)))\
		* Basis.from_scale(Vector3(r.randf_range(0.28, 0.42), r.randf_range(0.13, 0.19), r.randf_range(0.22, 0.32)))
		var o: = w.a3 + Vector3(r.randf_range(-0.14, 0.14), top_y + 0.05 + float(i) * 0.06, r.randf_range(-0.14, 0.14))
		_stone(wi, w, 0, b, o, _stone_col(r, 1.0, CATCH_COPE), _custom(r, 0.8, 0.0), rr)
	if _winter:
		_snow(wi, w, 0, Basis.from_euler(Vector3(0.0, r.randf() * TAU, 0.0))
			* Basis.from_scale(Vector3(w.rad * 0.95, 0.15, w.rad * 0.85)), w.a3 + Vector3.UP * (top_y + 0.08))
		for i in 5:
			var a: = TAU * float(i) / 5.0 + r.randf_range(-0.3, 0.3)
			var out: = Vector3(cos(a), 0.0, sin(a))
			var b: = Basis(Vector3(sin(a), 0.0, - cos(a)), Vector3.UP, out)\
			* Basis.from_scale(Vector3(w.rad * 0.9, r.randf_range(0.08, 0.16), r.randf_range(0.35, 0.55)))
			_snow(wi, w, 0, b, w.a3 + out * (w.rad * 0.9) + Vector3.UP * -0.03)







static func _block_mesh() -> ArrayMesh:
	var near: = _block_arrays()
	var m: = ArrayMesh.new()
	if not far_mesh:
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, near[0])
		return m


	var far: = _block_far_arrays()
	_add_with_far(m, near[0], far[0])
	var sm: = ArrayMesh.new()
	_add_with_far(sm, _points_arrays(near[1], near[2]), _points_arrays(far[1], far[2]))
	m.shadow_mesh = sm
	return m




static func _block_arrays() -> Array:
	var pts: = _block_points()
	var vp: Array[Vector3] = pts[0]
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()

	var idx: = PackedInt32Array()
	for ax in 3:
		var o1: = (ax + 1) % 3
		var o2: = (ax + 2) % 3
		for s: int in [-1, 1]:
			var ring: Array[Vector3] = []
			var ri: = PackedInt32Array()
			for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				ri.append(_corner(ax, s, o1, q[0], o2, q[1]) * 3 + ax)
				ring.append(vp[ri[ri.size() - 1]])
			_tri_out(verts, norms, ring[0], ring[1], ring[2])
			_tri_out(verts, norms, ring[0], ring[2], ring[3])
			_tri_idx(vp, idx, ri[0], ri[1], ri[2])
			_tri_idx(vp, idx, ri[0], ri[2], ri[3])
	for ax in 3:
		for bx in range(ax + 1, 3):
			var cx: = 3 - ax - bx
			for sa: int in [-1, 1]:
				for sb: int in [-1, 1]:
					var k1: = _corner(ax, sa, bx, sb, cx, -1)
					var k2: = _corner(ax, sa, bx, sb, cx, 1)
					var p0: = vp[k1 * 3 + ax]
					var p1: = vp[k2 * 3 + ax]
					var p2: = vp[k2 * 3 + bx]
					var p3: = vp[k1 * 3 + bx]
					_tri_out(verts, norms, p0, p1, p2)
					_tri_out(verts, norms, p0, p2, p3)
					_tri_idx(vp, idx, k1 * 3 + ax, k2 * 3 + ax, k2 * 3 + bx)
					_tri_idx(vp, idx, k1 * 3 + ax, k2 * 3 + bx, k1 * 3 + bx)
	for k in 8:
		_tri_out(verts, norms, vp[k * 3], vp[k * 3 + 1], vp[k * 3 + 2])
		_tri_idx(vp, idx, k * 3, k * 3 + 1, k * 3 + 2)
	var cols: = PackedColorArray()
	cols.resize(verts.size())
	cols.fill(Color(1, 1, 1, 1))
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	return [arr, PackedVector3Array(vp), idx]






static func _add_with_far(m: ArrayMesh, near: Array, far: Array) -> void :
	var n: int = (near[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	for slot in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_COLOR]:
		if near[slot] == null:
			continue
		var both = near[slot].duplicate()
		both.append_array(far[slot])
		arr[slot] = both
	var idx: = PackedInt32Array()
	if near[Mesh.ARRAY_INDEX] != null:
		idx = near[Mesh.ARRAY_INDEX]
	else:
		idx.resize(n)
		for i in n:
			idx[i] = i
	arr[Mesh.ARRAY_INDEX] = idx
	var fi: PackedInt32Array = far[Mesh.ARRAY_INDEX]
	var level: = PackedInt32Array()
	level.resize(fi.size())
	for i in fi.size():
		level[i] = fi[i] + n
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {TerrainProps.FAR_LOD_KEY: level})



static func _points_arrays(points: PackedVector3Array, idx: PackedInt32Array) -> Array:
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = points
	arr[Mesh.ARRAY_INDEX] = idx
	return arr




static func _block_points() -> Array:
	var r: = RandomNumberGenerator.new()
	r.seed = 356478
	var c: = 0.16
	var vp: Array[Vector3] = []
	vp.resize(24)
	var shifts: Array[Vector3] = []
	for k in 8:
		var sg: = Vector3(1.0 if k & 1 else -1.0, 1.0 if k & 2 else -1.0, 1.0 if k & 4 else -1.0)
		var shift: = Vector3(r.randf_range(-0.05, 0.05), r.randf_range(-0.04, 0.04), r.randf_range(-0.05, 0.05))
		shifts.append(shift)
		for ax in 3:
			var p: = sg * (0.5 - c)
			p[ax] = sg[ax] * 0.5
			vp[k * 3 + ax] = p + shift + Vector3(r.randf_range(-0.02, 0.02), r.randf_range(-0.02, 0.02), 
				r.randf_range(-0.02, 0.02))
	return [vp, shifts]



static func _tri_idx(vp: Array[Vector3], idx: PackedInt32Array, a: int, b: int, c: int) -> void :
	var n: = (vp[b] - vp[a]).cross(vp[c] - vp[a])
	var mid: = (vp[a] + vp[b] + vp[c]) / 3.0
	if n.dot(mid) > 0.0:
		var t: = b
		b = c
		c = t
	idx.append(a)
	idx.append(b)
	idx.append(c)




static func _welded(points: PackedVector3Array, idx: PackedInt32Array) -> ArrayMesh:
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = points
	arr[Mesh.ARRAY_INDEX] = idx
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m






static func _block_far_mesh() -> ArrayMesh:
	var far: = _block_far_arrays()
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, far[0])
	m.shadow_mesh = _welded(far[1], far[2])
	return m



static func _block_far_arrays() -> Array:
	var shifts: Array[Vector3] = _block_points()[1]
	var h: = 0.487
	var corner: Array[Vector3] = []
	for k in 8:
		var sg: = Vector3(1.0 if k & 1 else -1.0, 1.0 if k & 2 else -1.0, 1.0 if k & 4 else -1.0)
		corner.append(sg * h + shifts[k])
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var idx: = PackedInt32Array()
	var sidx: = PackedInt32Array()
	for ax in 3:
		var o1: = (ax + 1) % 3
		var o2: = (ax + 2) % 3
		for s: int in [-1, 1]:
			var ks: = PackedInt32Array()
			var base: = verts.size()
			for q in [[-1, -1], [1, -1], [1, 1], [-1, 1]]:
				var k: = _corner(ax, s, o1, q[0], o2, q[1])
				ks.append(k)
				verts.append(corner[k])
				var n: = Vector3.ZERO
				n[ax] = float(s)
				n[o1] = float(q[0]) * far_round
				n[o2] = float(q[1]) * far_round
				norms.append(n.normalized())
			for t in [[0, 1, 2], [0, 2, 3]]:
				var a: int = t[0]
				var b: int = t[1]
				var c: int = t[2]
				var gn: = (corner[ks[b]] - corner[ks[a]]).cross(corner[ks[c]] - corner[ks[a]])
				var mid: = (corner[ks[a]] + corner[ks[b]] + corner[ks[c]]) / 3.0
				if gn.dot(mid) > 0.0:
					var sw: = b
					b = c
					c = sw
				idx.append_array(PackedInt32Array([base + a, base + b, base + c]))
				sidx.append_array(PackedInt32Array([ks[a], ks[b], ks[c]]))
	var cols: = PackedColorArray()
	cols.resize(verts.size())
	cols.fill(Color(1, 1, 1, 1))
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	return [arr, PackedVector3Array(corner), sidx]



static func _corner(a: int, sa: int, b: int, sb: int, c: int, sc: int) -> int:
	var sg: = [0, 0, 0]
	sg[a] = sa
	sg[b] = sb
	sg[c] = sc
	return (1 if sg[0] > 0 else 0) | (2 if sg[1] > 0 else 0) | (4 if sg[2] > 0 else 0)




static func _tri_out(verts: PackedVector3Array, norms: PackedVector3Array, a: Vector3, b: Vector3, 
		c: Vector3) -> void :
	var n: = (b - a).cross(c - a)
	var mid: = (a + b + c) / 3.0
	if n.dot(mid) > 0.0:
		var t: = b
		b = c
		c = t
	else:
		n = - n
	var nn: = n.normalized()
	verts.append(a)
	verts.append(b)
	verts.append(c)
	norms.append(nn)
	norms.append(nn)
	norms.append(nn)




static func _lump_mesh() -> ArrayMesh:
	var m: = ArrayMesh.new()
	if far_mesh:

		_add_with_far(m, _lump_arrays(), _lump_far_arrays())
	else:
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _lump_arrays())
	return m


static func _lump_arrays() -> Array:
	var nx: = 8
	var nz: = 6
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var idx: = PackedInt32Array()
	var e: = 0.01
	for j in nz + 1:
		for i in nx + 1:
			var x: = -0.5 + float(i) / float(nx)
			var z: = -0.5 + float(j) / float(nz)
			verts.append(Vector3(x, _lump_h(x, z), z))
			var dx: = (_lump_h(x + e, z) - _lump_h(x - e, z)) / (2.0 * e)
			var dz: = (_lump_h(x, z + e) - _lump_h(x, z - e)) / (2.0 * e)
			norms.append(Vector3( - dx, 1.0, - dz).normalized())
	for j in nz:
		for i in nx:
			var p00: = j * (nx + 1) + i
			var p10: = p00 + 1
			var p01: = p00 + nx + 1
			var p11: = p01 + 1
			idx.append_array(PackedInt32Array([p00, p10, p11, p00, p11, p01]))
	var cols: = PackedColorArray()
	cols.resize(verts.size())
	cols.fill(Color(1, 1, 1, 1))
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	return arr


static func _lump_h(x: float, z: float) -> float:
	var ex: = 1.0 - pow(minf(absf(2.0 * x), 1.0), 2.6)
	var ez: = 1.0 - pow(minf(absf(2.0 * z), 1.0), 2.0)
	return sqrt(maxf(ex, 0.0)) * pow(maxf(ez, 0.0), 0.7)




static func _lump_far_mesh() -> ArrayMesh:
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _lump_far_arrays())
	return m


static func _lump_far_arrays() -> Array:
	var xs: = [-0.5, -0.44, -0.25, 0.25, 0.44, 0.5]
	var zs: = [-0.5, -0.35, 0.0, 0.35, 0.5]
	var verts: = PackedVector3Array()
	var norms: = PackedVector3Array()
	var idx: = PackedInt32Array()
	var e: = 0.01
	for z: float in zs:
		for x: float in xs:
			verts.append(Vector3(x, _lump_h(x, z), z))
			var dx: = (_lump_h(x + e, z) - _lump_h(x - e, z)) / (2.0 * e)
			var dz: = (_lump_h(x, z + e) - _lump_h(x, z - e)) / (2.0 * e)
			norms.append(Vector3( - dx, 1.0, - dz).normalized())
	var nx: = xs.size() - 1
	for j in zs.size() - 1:
		for i in nx:
			var p00: = j * (nx + 1) + i
			var p10: = p00 + 1
			var p01: = p00 + nx + 1
			var p11: = p01 + 1
			idx.append_array(PackedInt32Array([p00, p10, p11, p00, p11, p01]))
	var cols: = PackedColorArray()
	cols.resize(verts.size())
	cols.fill(Color(1, 1, 1, 1))
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	return arr



static func _cube_rots() -> Array[Basis]:
	var out: Array[Basis] = []
	var axes: = [Vector3.RIGHT, Vector3.UP, Vector3.BACK]
	for pm in [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]:
		for sg in 8:
			var bx: = Basis((axes[pm[0]] as Vector3) * (-1.0 if sg & 1 else 1.0), 
				(axes[pm[1]] as Vector3) * (-1.0 if sg & 2 else 1.0), 
				(axes[pm[2]] as Vector3) * (-1.0 if sg & 4 else 1.0))
			if bx.determinant() > 0.0:
				out.append(bx)
	return out







func blast(at: Vector3, radius: float, power: float, ramming: bool, out: Array) -> void :
	if not breakable or walls.is_empty() or radius <= 0.0 or power < STONE_POWER:
		return
	var reach: = radius * (STONE_RAM if ramming
		else minf(STONE_BLAST + STONE_BLAST_POWER * power, STONE_BLAST_MAX))
	var p: = Vector2(at.x, at.z)
	if not _bounds.grow(reach + 1.0).has_point(p):
		return
	var t0: = Time.get_ticks_usec()
	var hit: = {}
	for cx in range(floori((p.x - reach) / RUN_CELL), floori((p.x + reach) / RUN_CELL) + 1):
		for cz in range(floori((p.y - reach) / RUN_CELL), floori((p.y + reach) / RUN_CELL) + 1):
			for wi in _cells.get(Vector2i(cx, cz), PackedInt32Array()) as PackedInt32Array:
				if not hit.has(wi):
					hit[wi] = _reached(walls[wi], at, reach, ramming)
	var by_chunk: = {}
	for wi in hit:
		var bays: PackedInt32Array = hit[wi]
		if bays.is_empty():
			continue
		var w: = walls[wi]
		for k in bays:
			w.down[k] = 1
			bays_down += 1
		_restretch(w, out)
		var codes: Dictionary = by_chunk.get(w.chunk, {})
		for k in bays:
			codes[int(wi) * BAY_CODE + k] = true
		by_chunk[w.chunk] = codes
	if by_chunk.is_empty():
		return
	hits += 1
	var strong: = 0.35 if ramming else clampf(power / 4.0, 0.25, 1.0)
	for key in by_chunk:
		_tumble(_chunks[key], by_chunk[key], at, strong)
	if not _moving.is_empty():
		set_process(true)
	blast_usec = Time.get_ticks_usec() - t0





func _reached(w: Wall, at: Vector3, reach: float, ramming: bool) -> PackedInt32Array:
	var out: = PackedInt32Array()
	var dy: = maxf(at.y - w.h, 0.0)
	if w.kind == Kind.CAIRN:
		if w.down[0] != 0:
			return out
		var q: = Vector2(at.x, at.z)
		var dx: = maxf(maxf(w.foot.position.x - q.x, q.x - w.foot.end.x), 0.0)
		var dz: = maxf(maxf(w.foot.position.y - q.y, q.y - w.foot.end.y), 0.0)
		var d: = sqrt(dx * dx + dz * dz + dy * dy)
		if (ramming and d < reach - 0.15) or ( not ramming and d + CAIRN_BITE <= reach):
			out.append(0)
		return out
	var rel: = Vector2(at.x, at.z) - w.a
	var t: = rel.dot(w.dir)
	var off: = maxf(absf(rel.dot(w.side)) - w.t * 0.5, 0.0)
	var d2: = off * off + dy * dy
	if d2 >= reach * reach or t < - reach or t > w.run_len + reach:
		return out
	var hc: = sqrt(reach * reach - d2)
	var k0: = clampi(floori((t - hc) / w.bay_len), 0, w.bays - 1)
	var k1: = clampi(floori((t + hc) / w.bay_len), 0, w.bays - 1)
	var own: = clampi(floori(t / w.bay_len), 0, w.bays - 1)
	for k in range(k0, k1 + 1):
		if w.down[k] != 0:
			continue
		var s0: = w.bay_len * float(k)
		var s1: = s0 + w.bay_len
		var covered: = minf(t + hc, s1) - maxf(t - hc, s0)
		if covered <= 0.0:
			continue
		if ramming:
			if covered > 0.15:
				out.append(k)
			continue
		if covered >= STONE_SHARE * w.bay_len\
		or (k == own and t >= -0.1 and t <= w.run_len + 0.1 and d2 <= STONE_CORE * STONE_CORE):
			out.append(k)
	return out




func _restretch(w: Wall, out: Array) -> void :
	var keep: Array[Vector3i] = []
	for s in w.boxes:
		var broke: = false
		for k in range(s.y, s.z):
			if w.down[k] != 0:
				broke = true
				break
		if not broke:
			keep.append(s)
			continue
		_arena.remove_box(s.x)
		var told: = false
		var k: = s.y
		while k < s.z:
			if w.down[k] == 0:
				var e: = k
				while e < s.z and w.down[e] == 0:
					e += 1
				var id: = _add_stretch(w, k, e)
				if id >= 0:
					keep.append(Vector3i(id, k, e))
					out.append({"box": id, "rect": Rect2()})
				k = e
				continue
			var gap: = w.foot if w.kind == Kind.CAIRN else _bay_rect(w, k, k + 1)
			out.append({"box": -1 if told else s.x, "rect": gap})
			told = true
			k += 1
	w.boxes = keep





func _rubble(w: Wall, k: int, b0: Basis, o0: Vector3, away: float, strong: float, 
		r: RandomNumberGenerator) -> Array:




	var len: = Vector3(b0.x.length(), b0.y.length(), b0.z.length())
	var up_i: = 0 if len.x <= len.y and len.x <= len.z else (1 if len.y <= len.z else 2)
	var yaw: = r.randf() * TAU
	var h1: = Vector3(cos(yaw), 0.0, sin(yaw))
	var h2: = Vector3( - sin(yaw), 0.0, cos(yaw))
	var e1: Array[Vector3] = [h1, h2, Vector3.UP]
	if up_i == 0:
		e1 = [Vector3.UP, h1, h2]
	elif up_i == 1:
		e1 = [h2, Vector3.UP, h1]
	var tip: = Basis(Vector3(r.randf_range(-1.0, 1.0), 0.0, r.randf_range(-1.0, 1.0)).normalized(), 
		r.randf_range(0.0, 0.32))
	var ef: = tip * Basis(e1[0], e1[1], e1[2])
	if ef.determinant() < 0.0:
		ef = Basis( - ef.x, ef.y, ef.z)
	var e0: = Basis(b0.x / maxf(len.x, 1e-05), b0.y / maxf(len.y, 1e-05), b0.z / maxf(len.z, 1e-05))
	var turn: = Quaternion((ef * e0.transposed()).orthonormalized())
	var b1: = Basis(ef.x * len.x, ef.y * len.y, ef.z * len.z)
	var hy: = 0.5 * (absf(b1.x.y) + absf(b1.y.y) + absf(b1.z.y))
	var thrown: = strong > 0.0 and r.randf() < 0.14 * strong
	var o1: Vector3
	if w.kind == Kind.CAIRN:
		var dir: = Vector2.from_angle(r.randf() * TAU)
		var dist: = r.randf() * w.rad * 1.6
		if thrown:
			dist = r.randf_range(1.8, 3.6)
		var heap: = 0.0 if thrown else maxf(0.0, 0.34 * (1.0 - dist / (w.rad * 1.7))) * r.randf()
		o1 = w.a3 + Vector3(dir.x, 0.0, dir.y) * dist + Vector3.UP * (hy * 0.85 + heap)
	else:
		var rel: = o0 - w.a3
		var along: = clampf(rel.dot(w.u3) + r.randf_range(-0.35, 0.35), 
			w.bay_len * float(k) - 0.4, w.bay_len * float(k + 1) + 0.4)
		var across: float
		var spread: = 1.2
		if thrown:
			across = (away if away != 0.0 else (1.0 if r.randf() < 0.5 else -1.0)) * r.randf_range(1.6, 3.6)
			along += r.randf_range(-1.0, 1.0)
		else:
			across = (r.randf() + r.randf() - 1.0) * spread + away * r.randf_range(0.1, 0.5) * (0.5 + strong)
		var heap: = 0.0 if thrown else maxf(0.0, 0.26 * (1.0 - absf(across) / (spread + 0.25))) * r.randf()
		o1 = w.a3 + w.u3 * along + w.v3 * across + Vector3.UP * (hy * 0.85 + heap)
	return [b1, o1, turn]




func _tumble(ch: Chunk, codes: Dictionary, at: Vector3, strong: float) -> void :
	var p: = Vector2(at.x, at.z)
	var rng: = {}
	for i in ch.owner.size():
		var code: = ch.owner[i]
		if not codes.has(code):
			continue
		var wi: = code >> BAY_BITS
		var k: = code & (BAY_CODE - 1)
		var w: = walls[wi]
		var r: RandomNumberGenerator = rng.get(code)
		if r == null:
			r = RandomNumberGenerator.new()
			r.seed = hash([w.seed, k, int(round(at.x * 8.0)), int(round(at.z * 8.0))])
			rng[code] = r
		var xf: = _xf_at(ch.stones, i)
		if ch.stones[i * STRIDE + 15] < 0.0:
			var gone: = Transform3D(Basis.from_scale(Vector3.ZERO), xf.origin)
			_set_xf(ch.stones, i, gone.basis, gone.origin)
			ch.mm.set_instance_transform(i, gone)
			continue
		var away: = 0.0
		if w.kind != Kind.CAIRN:
			away = -1.0 if (p - w.a).dot(w.side) > 0.0 else 1.0
		var res: = _rubble(w, k, xf.basis, xf.origin, away, strong, r)
		var o1: Vector3 = res[1]
		var dist: = xf.origin.distance_to(o1)
		var delay: = r.randf_range(0.0, 0.09) + (r.randf() * 0.12 if xf.origin.y < 0.3 else 0.0)
		var dur: = 0.32 + dist * 0.11 + r.randf_range(0.0, 0.18)
		var arc: = r.randf_range(0.05, 0.35) + (dist * 0.22 if dist > 1.5 else 0.0)
		_moving.append([ch, i, xf.basis, xf.origin, res[2], o1, _clock + delay, dur, arc])

		_set_xf(ch.stones, i, res[0], o1)
	if ch.smm != null:
		for i in ch.sowner.size():
			if codes.has(ch.sowner[i]):
				var o: = Vector3(ch.snow[i * STRIDE + 3], ch.snow[i * STRIDE + 7], ch.snow[i * STRIDE + 11])
				_set_xf(ch.snow, i, Basis.from_scale(Vector3.ZERO), o)
				ch.smm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), o))


func _process(delta: float) -> void :
	_clock += delta
	var i: = 0
	while i < _moving.size():
		var m: Array = _moving[i]
		var start: float = m[6]
		if _clock < start:
			i += 1
			continue
		var e: = minf((_clock - start) / float(m[7]), 1.0)
		var b0: Basis = m[2]
		var o0: Vector3 = m[3]
		var turn: Quaternion = m[4]
		var o1: Vector3 = m[5]
		var o: = o0.lerp(o1, e)
		o.y = lerpf(o0.y, o1.y, e * e) + float(m[8]) * 4.0 * e * (1.0 - e)
		var b: = Basis(Quaternion.IDENTITY.slerp(turn, e)) * b0
		((m[0] as Chunk).mm).set_instance_transform(int(m[1]), Transform3D(b, o))
		if e >= 1.0:
			_moving[i] = _moving.back()
			_moving.pop_back()
			continue
		i += 1
	if _moving.is_empty():
		set_process(false)




func wall_count() -> int:
	return walls.size()


func wall_info(i: int) -> Dictionary:
	var w: = walls[i]
	return {"kind": w.kind, "a": w.a, "b": w.b, "dir": w.dir, "side": w.side, "bays": w.bays, 
		"bay_len": w.bay_len, "down": w.down.duplicate(), "boxes": w.boxes.duplicate(), 
		"h": w.h, "t": w.t, "run_len": w.run_len, "centre": w.centre, "rad": w.rad, 
		"foot": w.foot}


func moving() -> int:
	return _moving.size()


func stone_count() -> int:
	var n: = 0
	for key in _chunks:
		n += (_chunks[key] as Chunk).owner.size()
	return n


func snow_count() -> int:
	var n: = 0
	for key in _chunks:
		n += (_chunks[key] as Chunk).sowner.size()
	return n




func rubble_top() -> float:
	var top: = 0.0
	for key in _chunks:
		var ch: Chunk = _chunks[key]
		for i in ch.owner.size():
			var code: = ch.owner[i]
			var w: = walls[code >> BAY_BITS]
			if w.down[code & (BAY_CODE - 1)] == 0:
				continue
			var xf: = _xf_at(ch.stones, i)
			var hy: = 0.5 * (absf(xf.basis.x.y) + absf(xf.basis.y.y) + absf(xf.basis.z.y))
			top = maxf(top, xf.origin.y + hy)
	return top




func standing_in(i: int, k: int) -> int:
	var n: = 0
	var code: = i * BAY_CODE + k
	var w: = walls[i]
	for key in _chunks:
		var ch: Chunk = _chunks[key]
		for j in ch.owner.size():
			if ch.owner[j] != code:
				continue
			var xf: = _xf_at(ch.stones, j)
			if xf.origin.y > 0.7 and ch.stones[j * STRIDE + 15] >= 0.0:
				n += 1
	return n
