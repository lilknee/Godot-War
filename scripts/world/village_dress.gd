class_name VillageDress
extends Node3D













































enum Fence{NONE, PICKET, PLANK, SHEET, WATTLE, TALL}
const FENCE_ODDS: = [[Fence.PICKET, 0.42], [Fence.PLANK, 0.22], [Fence.SHEET, 0.15], 
	[Fence.WATTLE, 0.09], [Fence.NONE, 0.12]]


const FENCE_H: = [0.0, 1.15, 1.4, 1.62, 1.0, 2.2]






static var yard_walls_on: bool = not UserArgs.args.has("--oldyardwalls")
const TALL_FRONT: = 0.65


const STONE_FRONT: = 0.2
const SIDE_STONE: = 0.3
const SIDE_TALL: = 0.45

const STONE_SIDE: = -2

const TALL_WOOD: = [Color(0.42, 0.39, 0.35), Color(0.34, 0.3, 0.26), Color(0.47, 0.43, 0.37), 
	Color(0.24, 0.21, 0.18), Color(0.37, 0.34, 0.31)]


const FENCE_T: = 0.24













const FAR_SPAN: = 44.0
const NEAR_SPAN: = 40.0

const FAR_T: = 0.05
static var fence_lod: = not UserArgs.args.has("--nofencelod")
var _far_on: = false
const POST_EVERY: = 2.4
const GATE_W: = Vector2(3.0, 3.8)

const PAINT: = {
	Fence.PICKET: [Color(0.2, 0.34, 0.24), Color(0.24, 0.38, 0.5), Color(0.74, 0.74, 0.68), 
		Color(0.44, 0.4, 0.35), Color(0.36, 0.26, 0.18), Color(0.62, 0.55, 0.34)], 
	Fence.PLANK: [Color(0.4, 0.37, 0.33), Color(0.33, 0.25, 0.18), Color(0.27, 0.32, 0.24)], 
	Fence.SHEET: [Color(0.34, 0.2, 0.14), Color(0.15, 0.27, 0.19), Color(0.36, 0.13, 0.1), 
		Color(0.45, 0.47, 0.49), Color(0.19, 0.28, 0.42)], 
	Fence.WATTLE: [Color(0.36, 0.29, 0.21), Color(0.31, 0.25, 0.19)], 
}

const HOUSE_W: = Vector2(10.0, 13.6)
const HOUSE_D: = Vector2(9.0, 11.2)
const HOUSE_SET: = Vector2(2.3, 3.9)



const VACANT_SHARE: = 0.05
const SHED_SHARE: = 0.94
const SECOND_SHED: = 0.45
const BARN_SHARE: = 0.3
const WOOD_SHARE: = 0.5
const RICK_SHARE: = 0.45

static var real_east_ricks: bool = UserArgs.args.has("--realeastricks")


const TIMBER: = [Color(0.36, 0.31, 0.26), Color(0.3, 0.25, 0.2), Color(0.42, 0.36, 0.29), 
	Color(0.27, 0.23, 0.19), Color(0.39, 0.35, 0.31)]
const TIMBER_SHARE: = 0.62

const SHED_ROOFS: = [2, 3, 6, 0, 8]
const STRAW: = Color(0.53, 0.44, 0.29)


const HAY: = Color(0.6, 0.46, 0.24)
const SNOW: = Color(0.86, 0.88, 0.92)
const CHUNK: = 64.0





const FENCE_POWER: = 0.34






const FENCE_BLAST: = 1.0
const FENCE_BLAST_POWER: = 0.06
const FENCE_BLAST_MAX: = 1.35
const FENCE_SHARE: = 0.35
const FENCE_CORE: = 0.5



const FENCE_RAM: = 0.8

const RUN_CELL: = 16.0


const FALL_ACC: = 12.0

const RAW_WOOD: = Color(0.66, 0.55, 0.4)





static var fences_break: = not UserArgs.args.has("--nofencebreak")






static var owe_on: bool = not UserArgs.args.has("--oldfencenow")






enum PropKind{SHED, RICK, WOOD}




const SHED_POWER: = 0.7
const RICK_POWER: = 0.6
const WOOD_POWER: = 0.6







const SHED_BITE: = 1.0
const PLASTER_BITE: = 1.25
const RICK_BITE: = 0.25
const WOOD_BITE: = 0.35



const PROP_RAM_BITE: = 0.15

const SHEET_FALL: = 0.55




static var sheds_break: = not UserArgs.args.has("--noshedbreak")
















static var old_rick: = UserArgs.args.has("--oldrick")


static var rick_test: = UserArgs.args.has("--ricktest")


const RICK_TILE: = 0.5

const RICK_SEGS: = 40


const RICK_WEATHER: = Vector2(-0.8, -0.6)

const RICK_PLATES: = ["hay_mat_albedo", "hay_mat_normal", "hay_wisp_albedo", "hay_wisp_normal"]




class Run:
	var a: = Vector2.ZERO
	var b: = Vector2.ZERO
	var dir: = Vector2.ZERO
	var side: = Vector2.ZERO
	var run_len: = 0.0
	var kind: = 0
	var h: = 0.0
	var col: = Color.WHITE
	var dark: = Color.WHITE
	var along_x: = true
	var bays: = 1
	var bay_len: = 0.0
	var chunk: = Vector2i.ZERO



	var p0: = PackedFloat32Array()
	var p1: = PackedFloat32Array()
	var ph: = PackedFloat32Array()
	var pu: = PackedFloat32Array()
	var pc: = PackedColorArray()

	var cap: = false
	var wset: = 0

	var row_y: = PackedFloat32Array()
	var row_c: = PackedColorArray()

	var bay_p: = PackedInt32Array()
	var down: = PackedByteArray()
	var post_down: = PackedByteArray()


	var boxes: Array[Vector3i] = []





class FenceChunk:
	var key: = Vector2i.ZERO
	var st: SurfaceTool = null
	var count: = 0
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var c: = PackedColorArray()

	var uv: = PackedVector2Array()
	var it_v0: = PackedInt32Array()
	var it_v1: = PackedInt32Array()
	var it_run: = PackedInt32Array()
	var it_k: = PackedInt32Array()
	var it_post: = PackedByteArray()
	var mesh: ArrayMesh = null
	var mi: MeshInstance3D = null



	var far_st: SurfaceTool = null
	var far_count: = 0
	var far_v: = PackedVector3Array()
	var far_n: = PackedVector3Array()
	var far_c: = PackedColorArray()
	var far_uv: = PackedVector2Array()
	var far_v0: = PackedInt32Array()
	var far_v1: = PackedInt32Array()
	var far_mesh: ArrayMesh = null
	var far_mi: MeshInstance3D = null
	var dv: = PackedVector3Array()
	var dn: = PackedVector3Array()
	var dc: = PackedColorArray()
	var du: = PackedVector2Array()
	var dmesh: ArrayMesh = null
	var dmi: MeshInstance3D = null




class Buf:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var c: = PackedColorArray()
	var uv: = PackedVector2Array()







class Prop:

	var body: StaticBody3D = null
	var kind: = 0
	var c: = Vector2.ZERO
	var rect: = Rect2()
	var h: = 0.0
	var box: = -1
	var chunk: = Vector2i.ZERO
	var down: = false
	var ranges: = {}
	var barn: = false
	var timber: = true
	var wall: = Color.WHITE
	var wall_key: = "vc"
	var roof_key: = "roof_0"
	var face: = Vector2.ZERO
	var door: = Vector2.ZERO
	var door_h: = 1.9
	var door_w: = 1.0
	var door_col: = Color.WHITE
	var window: = Vector2.INF
	var long_x: = true
	var run: = 0.0
	var span: = 0.0
	var rise: = 0.0
	var cover: = 0.0
	var rad: = 0.0
	var side: = Vector2.ZERO
	var size: = Vector3.ZERO


	var finished: = false





class PropChunk:
	var key: = Vector2i.ZERO
	var mesh: ArrayMesh = null
	var keys: Array = []
	var arr: = {}
	var items: = PackedInt32Array()
	var dk: = {}
	var dmesh: ArrayMesh = null
	var dmi: MeshInstance3D = null

var houses: = 0
var vacant: = 0
var sheds: = 0
var fence_m: = 0.0
var ricks: = 0


var rick_at: = PackedVector2Array()
var shed_at: = PackedVector2Array()
var woodpiles: = 0
var church: = 0



var bays_down: = 0
var posts_down: = 0
var fence_hits: = 0
var blast_usec: = 0
var settle_usec: = 0


const SMOKE_SHARE: = 0.5
var smoke: ChimneySmoke = null

var walls: StoneWalls = null


var park: VillagePark = null


var _open_fronts: Array = []

var _stone_sides: Array = []
var _chimneys: = PackedVector3Array()

var _arena: Arena = null
var _v: VillagePlan = null
var _rng: = RandomNumberGenerator.new()
var _winter: = false
var _seed: = 0

var _chunks: = {}
var _mats: = {}


var _rick_tex: = {}
var _rick_ok: = -1


var house_ms: = 0.0

var phase_ms: = {}


var _emitted: = 0

var _runs: Array[Run] = []

var _fence_chunks: = {}

var _run_cells: = {}
var _fence_bounds: = Rect2()


var _falling: Array[Dictionary] = []
var _flying: Array[Dictionary] = []
var _unit_box: BoxMesh = null

var _ev_tools: = {}



var sheds_down: = 0
var ricks_down: = 0
var woodpiles_down: = 0
var prop_usec: = 0

var prop_rebuild_usec: = 0
var _props: Array[Prop] = []

var _prop_chunks: = {}

var _prop_cells: = {}
var _prop_bounds: = Rect2()

var _dropping: Array[Dictionary] = []

var _pd_tools: = {}



var _tallying: = false
var _st_n: = {}
var _cur_st: SurfaceTool = null
var _cur_from: = 0


func _ready() -> void :
	set_process(moving() > 0)


func _phase(k: String, since: int) -> int:
	var now: = Time.get_ticks_usec()

	var waited: = CampaignBuild.waited_us - _ph_waited
	_ph_waited = CampaignBuild.waited_us
	phase_ms[k] = float(phase_ms.get(k, 0.0)) + maxf(float(now - since - waited), 0.0) / 1000.0
	return now


var _ph_waited: = 0



func _restart() -> int:
	_ph_waited = CampaignBuild.waited_us
	return Time.get_ticks_usec()





const HOUSE_US: = 5000



var _desert: DesertTownDress = null


func build(arena: Arena, v: VillagePlan, map_seed: int) -> void :
	_arena = arena
	_v = v
	_seed = map_seed
	_rng.seed = map_seed ^ 265310
	_winter = arena.style == MatchConfig.Style.SNOW



	_desert = null
	if arena.style == MatchConfig.Style.DESERT and not DesertTownDress.old:
		_desert = DesertTownDress.new()
		_desert.begin(arena, v, map_seed)
	set_process(false)

	_tallying = sheds_break

	var garden_of: = {}
	for g in v.gardens:
		garden_of[g.plot] = g.rect.size.y if g.front.x == 0.0 else g.rect.size.x
	var n: = 0
	var t: = _restart()



	var cut: = CampaignBuild.timing

	BuildingGen.slice_ok = cut and CampaignBuild.slicing
	for i in v.plots.size():
		var p: TownPlan.Plot = v.plots[i]
		if cut:
			await CampaignBuild.point(&"v_yards", HOUSE_US)
			t = _restart()
		if p.square:
			arena.reserve(p.rect)

			if p.park and park == null:
				park = VillagePark.new()
				park.name = "VillagePark"

				if _desert != null and MarketSquare.on:
					park.market = MarketSquare.new(_desert.dv)
				add_child(park)
				park.build(arena, v, map_seed)
				t = _phase("park", t)
			continue
		n += 1


		if p.block:
			continue
		if _desert != null:
			await _desert.yard(p, map_seed + 977 * n)
			t = _phase("yards", t)
			continue
		if p.church:
			await _church(p, map_seed + 977 * n)
			t = _phase("church", t)
			continue
		await _homestead(p, map_seed + 977 * n, float(garden_of.get(i, 0.0)))
		t = _phase("yards", t)

	if _desert != null:
		await _desert.infill(v, map_seed, cut)
		t = _phase("infill", t)

	if _desert != null:
		await _desert.hamlets(v, cut)
		t = _phase("hamlets", t)
	BuildingGen.slice_ok = false
	if _desert != null:
		_desert.gardens(v, map_seed)
		_desert.finish()
		await _commit()
		_phase("commit", t)
		return
	for g in v.gardens:
		if _rng.randf() < RICK_SHARE:
			_rick_in(g)
			if cut:
				t = _phase("ricks", t)
				await CampaignBuild.point(&"v_ricks")
				t = _restart()
	t = _phase("ricks", t)

	_farm()
	t = _phase("farm", t)
	if cut:
		await CampaignBuild.point(&"v_farm")
		t = _restart()
	await _commit()
	t = _phase("commit", t)
	if cut:
		await CampaignBuild.point(&"v_commit")
		t = _restart()


	if StoneWalls.enabled:
		walls = StoneWalls.new()
		walls.name = "StoneWalls"
		add_child(walls)
		await walls.build(arena, v, map_seed, _open_fronts, _stone_sides)
		t = _phase("stone", t)
		if cut:
			await CampaignBuild.point(&"v_stone")
			t = _restart()

	if ChimneySmoke.enabled and not _chimneys.is_empty():
		smoke = ChimneySmoke.new()
		smoke.name = "ChimneySmoke"
		add_child(smoke)
		smoke.light(_chimneys, Weather.wind)
	_phase("smoke", t)


func summary() -> String:
	return "village: %d houses, %d empty yards, church %d, %d sheds, %.0f m of fence, %d ricks, %d woodpiles%s%s"\
	%[houses, vacant, church, sheds, fence_m, ricks, woodpiles, 
		(" · " + park.summary()) if park != null else "", 
		(" · " + _desert.summary()) if _desert != null else ""]






func _frame(p: TownPlan.Plot) -> Array:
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


func _lrect(fr: Array, a0: float, b0: float, wa: float, wb: float) -> Rect2:
	var o: Vector2 = fr[0]
	var a: Vector2 = fr[1]
	var b: Vector2 = fr[2]
	var p0: = o + a * a0 + b * b0
	var p1: = o + a * (a0 + wa) + b * (b0 + wb)
	return Rect2(Vector2(minf(p0.x, p1.x), minf(p0.y, p1.y)), (p1 - p0).abs())


func _lpt(fr: Array, a: float, b: float) -> Vector2:
	return (fr[0] as Vector2) + (fr[1] as Vector2) * a + (fr[2] as Vector2) * b


func _homestead(p: TownPlan.Plot, seed_v: int, garden_depth: float) -> void :
	var fr: = _frame(p)
	var frontage: float = fr[3]
	var depth: float = fr[4]
	_yard_keep.clear()
	var w: = minf(_rng.randf_range(HOUSE_W.x, HOUSE_W.y), frontage - 3.4)
	var d: = minf(_rng.randf_range(HOUSE_D.x, HOUSE_D.y), depth - HOUSE_SET.x - 3.2)
	var set_roll: = _rng.randf_range(HOUSE_SET.x, HOUSE_SET.y)
	var setback: = minf(set_roll, depth - d - 2.6)

	var left: = _rng.randf() < 0.5



	var vlook: = {}
	if VHOUSE.on and photoreal():
		vlook = VHOUSE.deal(seed_v, frontage - 3.4, depth - HOUSE_SET.x - 3.2, 1 if left else -1)
		if not vlook.is_empty():
			var sz: Vector2 = VHOUSE.size_ab(vlook)
			w = sz.x
			d = sz.y
			setback = minf(set_roll, depth - d - 2.6)
	var a0: = 1.2 if left else frontage - 1.2 - w
	var built: = false
	var roll: = _rng.randf()
	var house: = _lrect(fr, a0, setback, w, d)



	if EastTowns.active() and not vlook.is_empty():
		var hc0: = house.get_center()
		if not _arena.building_fits(Vector3(hc0.x, 0.0, hc0.y), house.size, false):
			var flip: = VHOUSE.deal(seed_v, frontage - 3.4, depth - HOUSE_SET.x - 3.2, -1 if left else 1)
			if not flip.is_empty():
				var fsz: Vector2 = VHOUSE.size_ab(flip)
				var fa0: = frontage - 1.2 - fsz.x if left else 1.2
				var fset: = minf(set_roll, depth - fsz.y - 2.6)
				var fh: = _lrect(fr, fa0, fset, fsz.x, fsz.y)
				var fc: = fh.get_center()
				if _arena.building_fits(Vector3(fc.x, 0.0, fc.y), fh.size, false):
					left = not left
					vlook = flip
					w = fsz.x
					d = fsz.y
					setback = fset
					a0 = fa0
					house = fh




	var no_old: bool = vlook.is_empty() and VHOUSE.on and photoreal() and bool(preload("res://scripts/world/map_gen_look.gd").towns_photoreal())
	if not no_old and ( not vlook.is_empty() or (w >= Arena.B_MIN.x and d >= Arena.B_MIN.y)):


		if roll < VACANT_SHARE and not EastTowns.active():
			vacant += 1
		else:
			var c: = house.get_center()
			var c3: = Vector3(c.x, 0.0, c.y)
			if _arena.building_fits(c3, house.size, false):
				var t_house: = Time.get_ticks_usec()
				var w_house: = CampaignBuild.waited_us

				if not vlook.is_empty():
					VHOUSE.orient(vlook, fr[1], fr[2])
					_arena.next_house_look = {"vhouse": vlook}
				await _arena.spawn_building(c3, house.size, seed_v, _arena.front_face(p.front))
				_arena.next_house_look = {}
				house_ms += (Time.get_ticks_usec() - t_house - (CampaignBuild.waited_us - w_house)) / 1000.0
				houses += 1
				built = true

				var b = _arena.buildings.back()
				if b != null and _rng.randf() < (SMOKE_SHARE if _winter else SMOKE_SHARE * 0.4):
					_chimneys.append_array(b.chimneys)


				if not vlook.is_empty() and b != null:
					_keep_doors(b)
			elif EastTowns.active() and UserArgs.args.has("--log"):

				print("[easttowns] a yard's house would not stand at %.1f, %.1f (%.1f x %.1f m): %s" % [c.x, c.y, house.size.x, 
					house.size.y, _arena.fit_refusal(c3, house.size)])
	else:
		vacant += 1

	var yard_a0: = a0 + w + 1.0 if left else 0.6
	var yard_a1: = frontage - 0.6 if left else a0 - 1.0
	var yard_w: = yard_a1 - yard_a0
	var gate_c: = (yard_a0 + yard_a1) * 0.5




	var reach: = depth + garden_depth
	var behind: = setback + d
	var placed: = 0
	if _rng.randf() < SHED_SHARE:
		var ws: = _rng.randf_range(3.2, 5.4)
		var ds: = _rng.randf_range(3.0, 4.8)
		if yard_w >= 3.8 and built:
			ws = minf(ws, yard_w - 0.6)
			var sa: = yard_a1 - ws - 0.3 if left else yard_a0 + 0.3
			placed += _try_shed(fr, sa, behind - ds + _rng.randf_range(0.0, 3.0), ws, ds, 
				reach, p.front)
		if placed == 0 or _rng.randf() < SECOND_SHED:
			ws = _rng.randf_range(3.4, 6.0)
			ds = _rng.randf_range(3.0, 4.6)
			placed += _try_shed(fr, _rng.randf_range(0.8, maxf(frontage - ws - 0.8, 0.9)), 
				behind + _rng.randf_range(1.2, 2.6), ws, ds, reach, p.front)
	if _rng.randf() < BARN_SHARE:
		var wb: = minf(_rng.randf_range(6.0, 9.0), frontage - 2.0)
		var db: = _rng.randf_range(4.6, 6.2)
		_try_shed(fr, (frontage - wb) * _rng.randf(), behind + _rng.randf_range(5.0, 9.0), 
			wb, db, reach, p.front, true)
	var gate_w: = clampf(yard_w * 0.8, GATE_W.x, GATE_W.y)
	_fences(p, fr, gate_c, gate_w)

	_dress_plot(p, fr, house if built else Rect2(), gate_c, gate_w, left)




func _dress_plot(p: TownPlan.Plot, fr: Array, house: Rect2, gate_c: float, gate_w: float, left: bool) -> void :
	var pd: = PLOT_DRESS.new()
	pd.gate_at = gate_c
	pd.gate_w = gate_w
	pd.gate_kind = PLOT_DRESS.Gate.VEHICLE if gate_w >= 2.4 else PLOT_DRESS.Gate.WICKET
	pd.gate_pos = _lpt(fr, gate_c, 0.0)
	if house.has_area():
		pd.house_xf = Transform2D(fr[1] as Vector2, fr[2] as Vector2, house.get_center())
		var along_x: bool = absf((fr[1] as Vector2).x) > 0.5
		pd.house_size = Vector2(house.size.x, house.size.y) if along_x else Vector2(house.size.y, house.size.x)
		var b = _arena.buildings.back() if not _arena.buildings.is_empty() else null
		if b != null and b is BuildingGen.Building and (b.rect as Rect2).grow(0.05).encloses(house.grow(-0.05)):
			for r: Rect2 in b.wings:
				pd.house_rects.append(r)
		if pd.house_rects.is_empty():
			pd.house_rects.append(house)
		pd.ruin_out = house.grow(RUIN_SPREAD)
		pd.wire_at = _wire_at(pd.house_rects[0], fr[1] as Vector2, fr[2] as Vector2, left)
	for r in _yard_keep:
		pd.keep_out.append(r)
	p.dress = pd





func _wire_at(main: Rect2, a: Vector2, b: Vector2, left: bool) -> Vector3:
	var corners: = [main.position, Vector2(main.end.x, main.position.y), main.end, Vector2(main.position.x, main.end.y)]
	corners.sort_custom( func(p, q): return (p as Vector2).dot(b) < (q as Vector2).dot(b))
	var street: = [corners[0], corners[1]]
	street.sort_custom( func(p, q): return (p as Vector2).dot(a) < (q as Vector2).dot(a))
	var c: Vector2 = street[0] if left else street[1]
	var inward: Vector2 = a if left else - a
	var q2: Vector2 = c + inward * 0.5 - b * 0.28
	return Vector3(q2.x, WIRE_Y, q2.y)



const WIRE_Y: = 3.05

const RUIN_SPREAD: = 3.0


const DOOR_KEEP_OUT: = 2.6
const DOOR_KEEP_SIDE: = 0.5




func _keep_doors(b) -> void :
	for o in b.doors:
		var n: Vector3 = o.normal
		if n.length_squared() < 0.5:
			continue
		n = n.normalized()
		var t: = Vector3( - n.z, 0.0, n.x)
		var hw: float = o.width() * 0.5 + DOOR_KEEP_SIDE
		var face: Vector3 = o.pos + n * (BuildingGen.WALL_T * 0.5)
		var p0: Vector3 = face - t * hw
		var p1: Vector3 = face + t * hw + n * DOOR_KEEP_OUT
		var r: = Rect2(Vector2(minf(p0.x, p1.x), minf(p0.z, p1.z)), Vector2(absf(p1.x - p0.x), absf(p1.z - p0.z)))
		_arena.reserve(r)
		_yard_keep.append(r)
const VHOUSE: = preload("res://scripts/world/village_house.gd")
const SHED: = preload("res://scripts/world/village_shed.gd")


const REAL_EAST: = preload("res://scripts/world/real_east.gd")
const REAL_AUTUMN: = preload("res://scripts/world/real_autumn.gd")





static func photoreal() -> bool:


	return REAL_EAST.on or REAL_AUTUMN.village_on() or bool(preload("res://scripts/world/map_gen_look.gd").towns_photoreal())
const PLOT_DRESS: = preload("res://scripts/world/plot_dress.gd")

var _yard_keep: Array[Rect2] = []



func _free(r: Rect2) -> bool:
	return _arena.ground_free(r, 0.3)




func _try_shed(fr: Array, a0: float, b0: float, wa: float, wb: float, reach: float, 
		front: Vector2, barn: = false) -> int:
	if b0 < 0.5 or b0 + wb > reach - 0.6 or a0 < 0.3 or a0 + wa > float(fr[3]) - 0.3:
		return 0
	var r: = _lrect(fr, a0, b0, wa, wb)
	if not _free(r):
		return 0
	_yard_keep.append(r.grow(1.2))
	_shed(r, front, barn)
	if not barn and _rng.randf() < WOOD_SHARE:
		_woodpile_by(r, front)
	return 1


func _church(p: TownPlan.Plot, seed_v: int) -> void :
	var fr: = _frame(p)
	var frontage: float = fr[3]
	var depth: float = fr[4]
	var w: = minf(_rng.randf_range(15.0, 18.0), frontage - 3.0)
	var d: = minf(_rng.randf_range(12.6, 14.4), depth - 5.0)


	if photoreal() and VHOUSE.on and VHOUSE.hall_on:
		var vlook: = VHOUSE.deal_hall(seed_v, w, d)
		if not vlook.is_empty():
			var sz: Vector2 = VHOUSE.size_ab(vlook)
			var hr: = _lrect(fr, (frontage - sz.x) * 0.5, minf(4.5, depth - sz.y - 0.5), sz.x, sz.y)
			var hc: = hr.get_center()
			var hc3: = Vector3(hc.x, 0.0, hc.y)
			if _arena.building_fits(hc3, hr.size, true):
				VHOUSE.orient(vlook, fr[1], fr[2])
				_arena.next_house_look = {"vhouse": vlook}
				await _arena.spawn_building(hc3, hr.size, seed_v, _arena.front_face(p.front))
				_arena.next_house_look = {}
				church += 1
				var hb = _arena.buildings.back()
				if hb != null:
					_keep_doors(hb)
			else:
				_arena.reserve(p.rect)
			return


		if bool(preload("res://scripts/world/map_gen_look.gd").towns_photoreal()):
			_arena.reserve(p.rect)
			return
	var r: = _lrect(fr, (frontage - w) * 0.5, minf(4.5, depth - d - 0.5), w, d)
	var c: = r.get_center()
	var c3: = Vector3(c.x, 0.0, c.y)
	if _arena.building_fits(c3, r.size, true):
		await _arena.spawn_building(c3, r.size, seed_v, _arena.front_face(p.front), 0, true)
		church += 1
	else:
		_arena.reserve(p.rect)






func _fences(p: TownPlan.Plot, fr: Array, gate_c: float, gate_w: float) -> void :
	var kind: int = _pick(FENCE_ODDS)
	if kind == Fence.NONE:

		_open_fronts.append([fr, gate_c, gate_w])
		return

	var cols: Array = Autumn.FENCES if Autumn.on else PAINT[kind]
	var col: Color = cols[_rng.randi() % cols.size()]
	var frontage: float = fr[3]
	var depth: float = fr[4]

	var yr: = _detail_rng(_lpt(fr, frontage * 0.5, depth * 0.5))
	var walls_here: = yard_walls_on and photoreal()
	var front_roll: = yr.randf() if walls_here else 1.0
	var front_as: = Fence.TALL if front_roll < TALL_FRONT else (STONE_SIDE if front_roll < TALL_FRONT + STONE_FRONT
		else -1)
	var tall_col: Color = TALL_WOOD[yr.randi() % TALL_WOOD.size()]
	var side_roll: = yr.randf()
	var g0: = clampf(gate_c - gate_w * 0.5, 0.0, frontage)
	var g1: = clampf(gate_c + gate_w * 0.5, 0.0, frontage)
	_fence_run(_lpt(fr, 0.0, 0.2), _lpt(fr, g0, 0.2), kind, col, front_as, tall_col)
	_fence_run(_lpt(fr, g1, 0.2), _lpt(fr, frontage, 0.2), kind, col, front_as, tall_col)
	if _rng.randf() < 0.72:

		var side_kind: int = kind if kind != Fence.SHEET else Fence.PLANK
		var scol: Color = col if side_kind == kind or Autumn.on else (PAINT[Fence.PLANK][0] as Color)
		var side_as: = -1
		if walls_here:
			side_as = STONE_SIDE if side_roll < SIDE_STONE else (Fence.TALL if side_roll < SIDE_STONE + SIDE_TALL
				else -1)
		_fence_run(_lpt(fr, frontage - 0.1, 0.2), _lpt(fr, frontage - 0.1, depth - 0.2), 
			side_kind, scol, side_as, tall_col)




func _fence_opts() -> Dictionary:
	return {"dress": false, "fixed": true}





func _register_fence(base: Vector3, size: Vector3) -> int:
	var id: = _arena.add_box(base, size, null, _fence_opts())
	if fences_break and id >= 0:
		_arena.boxes[id]["fence"] = true
	return id







func _fence_run(a: Vector2, b: Vector2, kind: int, col: Color, as_kind: = -1, as_col: = Color.WHITE) -> void :
	var len: = a.distance_to(b)
	if len < 1.2:
		return


	var h: float = FENCE_H[as_kind if as_kind > 0 else kind]
	var dir: = (b - a) / len
	var c: = (a + b) * 0.5
	var along_x: = absf(dir.x) > 0.5
	var size: = Vector3(len, h, FENCE_T) if along_x else Vector3(FENCE_T, h, len)
	var r: = Rect2(c.x - size.x * 0.5, c.y - size.z * 0.5, size.x, size.z)


	if not _arena.ground_free(r.grow(-0.05), 0.0):
		return
	var id: = -1
	if as_kind != STONE_SIDE:
		id = _register_fence(Vector3(c.x, 0.0, c.y), size)
		fence_m += len
	_arena.reserve(r)
	var run: = Run.new()
	run.a = a
	run.b = b
	run.dir = dir
	run.side = Vector2( - dir.y, dir.x)
	run.run_len = len
	run.kind = kind
	run.h = h
	run.col = col
	run.dark = col.darkened(0.42)
	run.along_x = along_x
	run.bays = maxi(1, int(round(len / POST_EVERY)))
	run.bay_len = len / float(run.bays)
	run.chunk = Vector2i(floori(c.x / CHUNK), floori(c.y / CHUNK))
	match kind:
		Fence.PICKET:
			var x: = 0.1
			while x < len - 0.05:
				var ph: = h - 0.06 + _rng.randf_range(-0.03, 0.03)
				run.pc.append(col.lightened(_rng.randf_range(-0.05, 0.05)))
				run.p0.append(x - 0.037)
				run.p1.append(x + 0.037)
				run.ph.append(ph)
				run.pu.append(0.0)
				x += 0.14
		Fence.PLANK:
			var x: = 0.0
			while x < len - 0.02:
				var ph: = h + _rng.randf_range(-0.05, 0.03)
				run.pc.append(col.lightened(_rng.randf_range(-0.07, 0.07)))
				run.p0.append(x)
				run.p1.append(minf(x + 0.15, len))
				run.ph.append(ph)
				run.pu.append(0.0)
				x += 0.165
		Fence.SHEET:
			var x: = 0.0
			var k: = 0
			while x < len - 0.05:
				run.pc.append(col.darkened(0.08) if k % 2 == 0 else col)
				run.p0.append(x)
				run.p1.append(minf(x + 0.2, len))
				run.ph.append(h)
				run.pu.append(0.012 if k % 2 == 0 else -0.012)
				x += 0.2
				k += 1
		Fence.WATTLE:
			for row in 7:
				var y: = 0.18 + (h - 0.25) * float(row) / 6.0 + _rng.randf_range(-0.03, 0.03)
				run.row_c.append(col.lightened(_rng.randf_range(-0.08, 0.06)))
				run.row_y.append(y)

	if as_kind == STONE_SIDE:
		_stone_sides.append([a, b, r])
		return
	if as_kind == Fence.TALL:
		_tall_pieces(run, as_col)

	run.bay_p.resize(run.bays + 1)
	var pi: = 0
	for k in run.bays + 1:
		while pi < run.p0.size() and k < run.bays\
		and (run.p0[pi] + run.p1[pi]) * 0.5 < run.bay_len * float(k):
			pi += 1
		run.bay_p[k] = pi if k < run.bays else run.p0.size()
	run.down.resize(run.bays)
	run.down.fill(0)
	run.post_down.resize(run.bays + 1)
	run.post_down.fill(0)
	if not fences_break:

		var st: = _tool(c, "vc")
		for k in run.bays + 1:
			_emit_post(st, run, k)
			if k < run.bays:
				_emit_bay(st, run, k)
		return
	run.boxes.append(Vector3i(id, 0, run.bays))
	var ri: = _runs.size()
	_runs.append(run)
	var fc: = _fence_chunk(run.chunk)
	for k in run.bays + 1:
		_item(fc, ri, k, true)
		if k < run.bays:
			_item(fc, ri, k, false)

	_fence_bounds = r if _fence_bounds.size == Vector2.ZERO else _fence_bounds.merge(r)
	for cx in range(floori(r.position.x / RUN_CELL), floori(r.end.x / RUN_CELL) + 1):
		for cz in range(floori(r.position.y / RUN_CELL), floori(r.end.y / RUN_CELL) + 1):
			var key: = Vector2i(cx, cz)
			var bucket: PackedInt32Array = _run_cells.get(key, PackedInt32Array())
			bucket.append(ri)
			_run_cells[key] = bucket





func _tall_pieces(run: Run, wood: Color) -> void :
	var tr: = _detail_rng(run.a * 0.5 + run.b * 0.5 + Vector2(3.1, 7.7))
	run.kind = Fence.TALL
	run.h = FENCE_H[Fence.TALL]
	run.col = wood
	run.dark = wood.darkened(0.42)
	run.cap = tr.randf() < 0.45

	run.wset = 1 if tr.randf() < 0.4 else 0
	var info: Dictionary = SHED.BARN.SETS["barn_boards_brown" if run.wset == 1 else "barn_boards_grey"]
	var m: float = info.m
	var joints: Array = info.joints
	run.p0.clear()
	run.p1.clear()
	run.ph.clear()
	run.pu.clear()
	run.pc.clear()
	run.row_y.clear()
	run.row_c.clear()
	var x: = 0.0
	while x < run.run_len - 0.02:
		var bi: = tr.randi() % (joints.size() - 1)
		var w: = clampf((float(joints[bi + 1]) - float(joints[bi])) * m * tr.randf_range(0.85, 1.05), 0.12, 0.34)
		var gap: = 0.0 if tr.randf() < 0.65 else tr.randf_range(0.004, 0.02)
		var ph: = run.h + tr.randf_range(-0.09, 0.05)
		var roll: = tr.randf()
		if roll < 0.06:

			x += w + gap
			continue
		if roll < 0.16:

			ph *= tr.randf_range(0.45, 0.85)


		var board: = wood.lightened(tr.randf_range(-0.09, 0.08))
		board.a = 0.35 if run.wset == 1 else 0.15
		run.pc.append(board)
		run.p0.append(x)
		run.p1.append(minf(x + w, run.run_len))
		run.ph.append(ph)
		run.pu.append(float(bi))
		x += w + gap




func _fence_board(st: SurfaceTool, run: Run, i: int, closed: = false) -> void :
	var info: Dictionary = SHED.BARN.SETS["barn_boards_brown" if run.wset == 1 else "barn_boards_grey"]
	var m: float = info.m
	var joints: Array = info.joints
	var bi: = int(run.pu[i]) % (joints.size() - 1)
	var u0: float = float(joints[bi]) + 0.01
	var u1: float = float(joints[bi + 1]) - 0.01
	var v0: = fposmod(float(bi) * 0.37 + run.p0[i] * 0.71, 1.0)
	var a: = run.a + run.dir * run.p0[i]
	var e1: float = run.p1[i]

	if closed and i + 1 < run.p0.size() and run.p0[i + 1] - e1 < 0.03:
		e1 = run.p0[i + 1]
	var b: = run.a + run.dir * e1
	var o: = run.side * 0.014
	var y0: = 0.04
	var y1: float = run.ph[i]
	var col: Color = run.pc[i]
	var dark: = Color(col.r * 0.6, col.g * 0.6, col.b * 0.6, col.a)
	var n3: = Vector3(run.side.x, 0.0, run.side.y)
	var d3: = Vector3(run.dir.x, 0.0, run.dir.y)
	var va: = v0 + (3.2 - y0) / m
	var vb: = v0 + (3.2 - y1) / m
	var a0: = Vector3(a.x + o.x, y0, a.y + o.y)
	var b0: = Vector3(b.x + o.x, y0, b.y + o.y)
	var a1: = Vector3(a.x + o.x, y1, a.y + o.y)
	var b1: = Vector3(b.x + o.x, y1, b.y + o.y)
	var a0i: = Vector3(a.x - o.x, y0, a.y - o.y)
	var b0i: = Vector3(b.x - o.x, y0, b.y - o.y)
	var a1i: = Vector3(a.x - o.x, y1, a.y - o.y)
	var b1i: = Vector3(b.x - o.x, y1, b.y - o.y)
	_quad_uv(st, a0, b0, b1, a1, Vector2(u0, va), Vector2(u1, va), Vector2(u1, vb), Vector2(u0, vb), n3, col)
	_quad_uv(st, a0i, b0i, b1i, a1i, Vector2(u0, va), Vector2(u1, va), Vector2(u1, vb), Vector2(u0, vb), - n3, dark)
	_quad_uv(st, a1i, b1i, b1, a1, Vector2(u0, vb), Vector2(u1, vb), Vector2(u1, vb + 0.01), Vector2(u0, vb + 0.01), 
		Vector3.UP, col)
	var du: = (u1 - u0) * 0.1
	_quad_uv(st, a0i, a0, a1, a1i, Vector2(u0, va), Vector2(u0 + du, va), Vector2(u0 + du, vb), Vector2(u0, vb), - d3, 
		dark)
	_quad_uv(st, b0, b0i, b1i, b1, Vector2(u1 - du, va), Vector2(u1, va), Vector2(u1, vb), Vector2(u1 - du, vb), d3, 
		dark)


func _fence_chunk(key: Vector2i) -> FenceChunk:
	if not _fence_chunks.has(key):
		var fc: = FenceChunk.new()
		fc.key = key
		fc.st = SurfaceTool.new()
		fc.st.begin(Mesh.PRIMITIVE_TRIANGLES)
		fc.far_st = SurfaceTool.new()
		fc.far_st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_fence_chunks[key] = fc
	return _fence_chunks[key]




func _item(fc: FenceChunk, ri: int, k: int, post: bool) -> void :
	var e0: = _emitted
	if post:
		_emit_post(fc.st, _runs[ri], k)
	else:
		_emit_bay(fc.st, _runs[ri], k)
	fc.it_v0.append(fc.count)
	fc.count += _emitted - e0
	fc.it_v1.append(fc.count)
	fc.it_run.append(ri)
	fc.it_k.append(k)
	fc.it_post.append(1 if post else 0)


	e0 = _emitted
	if not post:
		_emit_far_bay(fc.far_st, _runs[ri], k)
	fc.far_v0.append(fc.far_count)
	fc.far_count += _emitted - e0
	fc.far_v1.append(fc.far_count)


func _post_at(run: Run, k: int) -> Vector2:
	return run.a.lerp(run.b, float(k) / float(run.bays))


func _emit_post(st: SurfaceTool, run: Run, k: int) -> void :
	var q: = _post_at(run, k)
	var pw: = 0.07 if run.kind == Fence.SHEET else 0.11
	_box(st, Vector3(q.x, (run.h + 0.08) * 0.5, q.y), Vector3(pw, run.h + 0.08, pw), run.dark)


func _emit_bay(st: SurfaceTool, run: Run, k: int) -> void :
	var q0: = _post_at(run, k)
	var q1: = _post_at(run, k + 1)
	var h: = run.h
	var side: = run.side
	match run.kind:
		Fence.PICKET:
			for y: float in [h * 0.28, h * 0.78]:
				_bar(st, q0 - side * 0.035, q1 - side * 0.035, y, 0.07, 0.045, 
					run.dark.lightened(0.1))
			for i in range(run.bay_p[k], run.bay_p[k + 1]):
				_bar(st, run.a + run.dir * run.p0[i], run.a + run.dir * run.p1[i], 
					run.ph[i] * 0.5 + 0.04, run.ph[i] - 0.04, 0.026, run.pc[i])
			if _winter:
				_bar(st, q0 - side * 0.035, q1 - side * 0.035, h * 0.78 + 0.05, 0.03, 0.06, SNOW)
		Fence.PLANK:
			for i in range(run.bay_p[k], run.bay_p[k + 1]):
				_bar(st, run.a + run.dir * run.p0[i], run.a + run.dir * run.p1[i], 
					run.ph[i] * 0.5 + 0.04, run.ph[i] - 0.06, 0.03, run.pc[i])
			if _winter:
				_bar(st, q0, q1, h + 0.03, 0.035, 0.06, SNOW)
		Fence.SHEET:
			for i in range(run.bay_p[k], run.bay_p[k + 1]):
				var off: = side * run.pu[i]
				_bar(st, run.a + run.dir * run.p0[i] + off, run.a + run.dir * run.p1[i] + off, 
					h * 0.5 + 0.05, h - 0.1, 0.02, run.pc[i])
			if _winter:
				_bar(st, q0, q1, h + 0.02, 0.03, 0.05, SNOW)
		Fence.WATTLE:
			for j in run.row_y.size():
				_bar(st, q0, q1, run.row_y[j], 0.05, 0.05, run.row_c[j])
			if _winter:
				_bar(st, q0, q1, h + 0.02, 0.04, 0.07, SNOW)
		Fence.TALL:

			for y: float in [0.45, h - 0.42]:
				_bar(st, q0 - side * 0.05, q1 - side * 0.05, y, 0.09, 0.05, run.dark.lightened(0.08))
			for i in range(run.bay_p[k], run.bay_p[k + 1]):
				_fence_board(st, run, i)
			if run.cap:
				_bar(st, q0, q1, h + 0.025, 0.04, 0.15, run.dark.lightened(0.05))
			if _winter:
				_bar(st, q0, q1, h + (0.07 if run.cap else 0.03), 0.03, 0.08 if run.cap else 0.05, SNOW)





func _emit_far_bay(st: SurfaceTool, run: Run, k: int) -> void :
	var q0: = _post_at(run, k)
	var q1: = _post_at(run, k + 1)
	if run.kind == Fence.TALL:





		for i in range(run.bay_p[k], run.bay_p[k + 1]):
			_fence_board(st, run, i, true)
		if run.cap:
			_bar(st, q0, q1, run.h + 0.025, 0.04, 0.15, run.dark.lightened(0.05))
	else:
		_bar(st, q0, q1, run.h * 0.5, run.h, FAR_T, _far_colour(run))
	if _winter:
		_bar(st, q0, q1, run.h + 0.015, 0.03, FAR_T + 0.01, SNOW)



func _far_colour(run: Run) -> Color:
	var ground: = Color(0.4, 0.42, 0.28)
	if _winter:
		ground = Color(0.86, 0.88, 0.91)
	elif _arena != null and _arena.style == MatchConfig.Style.DESERT:
		ground = Color(0.71, 0.62, 0.46)
	match run.kind:
		Fence.PICKET:
			return run.col.lerp(ground, 0.42)
		Fence.WATTLE:
			return run.col.lerp(ground, 0.3)
		Fence.SHEET:
			return run.col.darkened(0.04)
	return run.col.darkened(0.03)




func set_view_span(span: float) -> void :
	var want: = _far_on
	if not fence_lod:
		want = false
	elif span > FAR_SPAN:
		want = true
	elif span < NEAR_SPAN:
		want = false
	if want == _far_on:
		return
	_far_on = want
	for key in _fence_chunks:
		var fc: FenceChunk = _fence_chunks[key]
		if fc.mi != null:
			fc.mi.visible = not want
		if fc.far_mi != null:
			fc.far_mi.visible = want




func run_count() -> int:
	return _runs.size()


func run_info(i: int) -> Dictionary:
	var run: Run = _runs[i]
	var boxes: Array = []
	for s in run.boxes:
		boxes.append(s)
	return {"a": run.a, "b": run.b, "kind": run.kind, "bays": run.bays, 
		"bay_len": run.bay_len, "h": run.h, "down": run.down.duplicate(), 
		"post_down": run.post_down.duplicate(), "boxes": boxes, "side": run.side}



func moving() -> int:
	var n: = _falling.size() + _dropping.size()
	for e in _flying:
		n += (e.pieces as Array).size()
	return n




func fence_verts() -> Vector2i:
	var out: = Vector2i.ZERO
	for key in _fence_chunks:
		var fc: FenceChunk = _fence_chunks[key]
		if fc.mesh != null and fc.mesh.get_surface_count() > 0:
			out.x += fc.mesh.surface_get_array_len(0)
		out.y += fc.dv.size()
	return out




func prop_count() -> int:
	return _props.size()


func prop_info(i: int) -> Dictionary:
	var pr: Prop = _props[i]
	return {"kind": pr.kind, "c": pr.c, "rect": pr.rect, "h": pr.h, "box": pr.box, 
		"down": pr.down, "timber": pr.timber, "barn": pr.barn, "chunk": pr.chunk, 
		"keys": pr.ranges.keys(), "rad": pr.rad}




func prop_verts() -> Vector3i:
	var out: = Vector3i.ZERO
	for key in _prop_chunks:
		var pc: PropChunk = _prop_chunks[key]
		if pc.mesh != null:
			for s in pc.mesh.get_surface_count():
				out.x += pc.mesh.surface_get_array_len(s)
		for k in pc.dk:
			out.y += (pc.dk[k] as Buf).v.size()
		for k in pc.arr:
			out.z += (pc.arr[k] as Buf).v.size()
	return out




func prop_debris_top() -> float:
	var top: = 0.0
	for key in _prop_chunks:
		var pc: PropChunk = _prop_chunks[key]
		for k in pc.dk:
			for p in (pc.dk[k] as Buf).v:
				top = maxf(top, p.y)
	return top


















func blast(at: Vector3, radius: float, power: float, ramming: = false) -> Array:
	var out: Array = []
	if radius <= 0.0:
		return out
	_blast_fences(at, radius, power, ramming, out)
	_blast_props(at, radius, power, ramming, out)
	if walls != null:
		walls.blast(at, radius, power, ramming, out)

	if not ramming:
		RoofBridge.blast(at, radius)
	if park != null:
		park.blast(at, radius, power, ramming, out)
	if farm_props != null:
		farm_props.blast(at, radius, power, ramming, out)
	return out



func _blast_fences(at: Vector3, radius: float, power: float, ramming: bool, out: Array) -> void :
	if not fences_break or _runs.is_empty() or power < FENCE_POWER:
		return
	var reach: = radius * (FENCE_RAM if ramming
		else minf(FENCE_BLAST + FENCE_BLAST_POWER * power, FENCE_BLAST_MAX))
	var p: = Vector2(at.x, at.z)
	if not _fence_bounds.grow(reach).has_point(p):
		return
	var t0: = Time.get_ticks_usec()


	if not Game.in_nuke_ring and not owe_on and not _owed_fence.is_empty():
		_pay_owed(true)
	var hit: = {}


	var inner: = Game.ring_inner * reach / maxf(radius, 0.001)
	var in2: = inner * inner - at.y * at.y if inner > 0.0 else -1.0
	for cx in range(floori((p.x - reach) / RUN_CELL), floori((p.x + reach) / RUN_CELL) + 1):
		for cz in range(floori((p.y - reach) / RUN_CELL), floori((p.y + reach) / RUN_CELL) + 1):
			if in2 > 0.0:
				var fx: = maxf(absf(float(cx) * RUN_CELL - p.x), absf(float(cx + 1) * RUN_CELL - p.x))
				var fz: = maxf(absf(float(cz) * RUN_CELL - p.y), absf(float(cz + 1) * RUN_CELL - p.y))
				if fx * fx + fz * fz < in2:
					continue
			for ri in _run_cells.get(Vector2i(cx, cz), PackedInt32Array()) as PackedInt32Array:
				if hit.has(ri):
					continue
				hit[ri] = _reached(_runs[ri], at, reach, ramming)
	var any: = false
	for ri in hit:
		if not (hit[ri] as PackedInt32Array).is_empty():
			any = true
			break
	if not any:
		return
	fence_hits += 1
	_ev_tools.clear()
	var fly: Array[Dictionary] = []
	var touched: = {}


	var order: Array = hit.keys()
	order.sort()
	for ri in order:
		var bays: PackedInt32Array = hit[ri]
		if bays.is_empty():
			continue
		var run: Run = _runs[ri]
		touched[run.chunk] = true
		for k in bays:
			run.down[k] = 1
			bays_down += 1
		_restretch(run, out)


		var owe: bool = Game.in_nuke_ring or owe_on
		for k in bays:
			if owe:
				_owe_down(run.chunk, [ri, k, false, at, reach, ramming])
			else:
				_bring_down(run, k, at, reach, ramming, fly)

		for j in range(bays[0], bays[bays.size() - 1] + 2):
			if run.post_down[j] != 0:
				continue
			var left_up: = j > 0 and run.down[j - 1] == 0
			var right_up: = j < run.bays and run.down[j] == 0
			if not left_up and not right_up:
				run.post_down[j] = 1
				posts_down += 1
				if owe:
					_owe_down(run.chunk, [ri, j, true, at, reach, ramming])
				else:
					_snap_post(run, j, at, ramming, fly)
	if Game.in_nuke_ring and not owe_on:
		set_process(true)
	elif owe_on:
		pass
	else:
		for key in touched:
			_rebuild_fence(_fence_chunks[key])
		for key in _ev_tools:
			_take_debris(_fence_chunks[key], _ev_tools[key])
			_rebuild_debris(_fence_chunks[key])
	_ev_tools.clear()
	if not fly.is_empty():
		_throw(fly, at)
	if not _falling.is_empty() or not _flying.is_empty():
		set_process(true)
	blast_usec = Time.get_ticks_usec() - t0




func _reached(run: Run, at: Vector3, reach: float, ramming: bool) -> PackedInt32Array:
	var out: = PackedInt32Array()
	var rel: = Vector2(at.x, at.z) - run.a
	var t: = rel.dot(run.dir)
	var off: = rel.dot(run.side)

	var dy: = maxf(at.y - run.h, 0.0)
	var d2: = off * off + dy * dy
	if d2 >= reach * reach or t < - reach or t > run.run_len + reach:
		return out
	var hc: = sqrt(reach * reach - d2)
	var k0: = clampi(floori((t - hc) / run.bay_len), 0, run.bays - 1)
	var k1: = clampi(floori((t + hc) / run.bay_len), 0, run.bays - 1)
	for k in range(k0, k1 + 1):
		if run.down[k] != 0:
			continue
		var s0: = run.bay_len * float(k)
		var s1: = s0 + run.bay_len
		var covered: = minf(t + hc, s1) - maxf(t - hc, s0)
		if covered <= 0.0:
			continue
		if ramming:
			if covered > 0.15:
				out.append(k)
			continue
		var dx: = maxf(maxf(s0 - t, t - s1), 0.0)
		if covered >= FENCE_SHARE * run.bay_len or dx * dx + d2 <= FENCE_CORE * FENCE_CORE:
			out.append(k)
	return out




func _restretch(run: Run, out: Array) -> void :
	var keep: Array[Vector3i] = []
	for s in run.boxes:
		var broke: = false
		for k in range(s.y, s.z):
			if run.down[k] != 0:
				broke = true
				break
		if not broke:
			keep.append(s)
			continue
		_arena.remove_box(s.x)
		var told: = false
		var k: = s.y
		while k < s.z:
			if run.down[k] == 0:
				var e: = k
				while e < s.z and run.down[e] == 0:
					e += 1
				var id: = _add_stretch(run, k, e)
				if id >= 0:
					keep.append(Vector3i(id, k, e))
					out.append({"box": id, "rect": Rect2()})
				k = e
				continue
			out.append({"box": -1 if told else s.x, "rect": _bay_rect(run, k, k + 1)})
			told = true
			k += 1
	run.boxes = keep


func _add_stretch(run: Run, k0: int, k1: int) -> int:
	var q0: = _post_at(run, k0)
	var q1: = _post_at(run, k1)
	var c: = (q0 + q1) * 0.5
	var l: = q0.distance_to(q1)
	var size: = Vector3(l, run.h, FENCE_T) if run.along_x else Vector3(FENCE_T, run.h, l)
	return _register_fence(Vector3(c.x, 0.0, c.y), size)



func _bay_rect(run: Run, k0: int, k1: int) -> Rect2:
	var q0: = _post_at(run, k0)
	var q1: = _post_at(run, k1)
	var lo: = Vector2(minf(q0.x, q1.x), minf(q0.y, q1.y))
	var hi: = Vector2(maxf(q0.x, q1.x), maxf(q0.y, q1.y))
	if run.along_x:
		return Rect2(lo.x, lo.y - FENCE_T * 0.5, hi.x - lo.x, FENCE_T)
	return Rect2(lo.x - FENCE_T * 0.5, lo.y, FENCE_T, hi.y - lo.y)


func _ev_tool(key: Vector2i) -> SurfaceTool:
	if not _ev_tools.has(key):
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_ev_tools[key] = [st, 0]
	return (_ev_tools[key] as Array)[0]




func _ev_count(key: Vector2i, n: int) -> void :
	(_ev_tools[key] as Array)[1] = int((_ev_tools[key] as Array)[1]) + n





func _bring_down(run: Run, k: int, at: Vector3, reach: float, ramming: bool, 
		fly: Array[Dictionary]) -> void :
	var s0: = run.bay_len * float(k)
	var s1: = s0 + run.bay_len
	var mid: = run.a + run.dir * ((s0 + s1) * 0.5)
	var dr: = _detail_rng(mid)
	var rel: = Vector2(at.x, at.z) - mid
	var off: = rel.dot(run.side)
	var sgn: = - signf(off)
	if absf(off) < 0.05:
		sgn = 1.0 if dr.randf() < 0.5 else -1.0
	var f2: = run.side * sgn
	var near: = clampf(1.0 - rel.length() / maxf(reach, 0.01), 0.0, 1.0)


	var cut0: = s1
	var cut1: = s1
	if not ramming and dr.randf() < 0.8:
		var cm: = dr.randf_range(s0 + run.bay_len * 0.3, s0 + run.bay_len * 0.7)
		var gap: = dr.randf_range(0.14, 0.42)
		cut0 = cm - gap * 0.5
		cut1 = cm + gap * 0.5
	var loose: = 0.06 if ramming else 0.12 + 0.18 * near
	var left: = PackedInt32Array()
	var right: = PackedInt32Array()
	for i in range(run.bay_p[k], run.bay_p[k + 1]):
		var m: = (run.p0[i] + run.p1[i]) * 0.5
		if (m > cut0 and m < cut1) or dr.randf() < loose:
			fly.append(_loose_piece(run, i, at, f2, near, ramming, dr))
			continue
		if m <= cut0:
			left.append(i)
		else:
			right.append(i)
	if run.kind == Fence.WATTLE and cut0 < s1:

		for _n in dr.randi_range(2, 4):
			fly.append(_loose_rod(run, dr.randi() % run.row_y.size(), 
				dr.randf_range(cut0, cut1), at, f2, near, dr))
	_fall_section(run, s0, cut0, left, f2, near, ramming, false, cut0 < s1, dr)
	if cut1 < s1:
		_fall_section(run, cut1, s1, right, f2, near, ramming, true, false, dr)





func _fall_section(run: Run, e0: float, e1: float, idx: PackedInt32Array, f2: Vector2, 
		near: float, ramming: bool, cut0: bool, cut1: bool, dr: RandomNumberGenerator) -> void :
	if e1 - e0 < 0.2 or (idx.is_empty() and run.kind != Fence.WATTLE):
		return
	var piv: = run.a + run.dir * ((e0 + e1) * 0.5)
	var o: = run.a - piv
	var q0: = o + run.dir * e0
	var q1: = o + run.dir * e1
	var h: = run.h
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var e_start: = _emitted
	var d: = run.dir
	match run.kind:
		Fence.PICKET:
			for y: float in [h * 0.28, h * 0.78]:
				var j0: = dr.randf_range(0.03, 0.16) if cut0 else 0.0
				var j1: = dr.randf_range(0.03, 0.16) if cut1 else 0.0
				_bar(st, q0 - d * j0 - run.side * 0.035, q1 + d * j1 - run.side * 0.035, y, 
					0.07, 0.045, run.dark.lightened(0.1))
			for i in idx:
				var ph: = run.ph[i]
				if dr.randf() < (0.3 if ramming else 0.22):
					ph *= dr.randf_range(0.45, 0.8)
				_hung(st, run, o + d * ((run.p0[i] + run.p1[i]) * 0.5), 0.06, ph + 0.02, 
					run.p1[i] - run.p0[i], 0.026, run.pc[i], ramming, dr)
		Fence.PLANK, Fence.SHEET, Fence.TALL:


			var back: = - f2 * (0.035 if run.kind == Fence.SHEET else 0.04)
			for y: float in [h * 0.22, h * 0.76]:
				_bar(st, q0 + back, q1 + back, y, 0.09, 0.05, run.dark)
			for i in idx:
				var off: = run.side * run.pu[i]
				if run.kind == Fence.SHEET:
					_hung(st, run, o + d * ((run.p0[i] + run.p1[i]) * 0.5) + off, 0.1, h, 
						run.p1[i] - run.p0[i], 0.02, run.pc[i], ramming, dr)
				else:
					var ph: = run.ph[i]
					if dr.randf() < (0.25 if ramming else 0.18):
						ph *= dr.randf_range(0.5, 0.85)
					_hung(st, run, o + d * ((run.p0[i] + run.p1[i]) * 0.5), 0.07, ph + 0.01, 
						run.p1[i] - run.p0[i], 0.03, run.pc[i], ramming, dr)
		Fence.WATTLE:
			for j in run.row_y.size():
				if not ramming and dr.randf() < 0.12:
					continue
				_bar(st, q0, q1, run.row_y[j], 0.05, 0.05, run.row_c[j])
	if _emitted == e_start:
		return
	var arr: = st.commit_to_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var f3: = Vector3(f2.x, 0.0, f2.y)
	var e_max: = 0.0
	for vv in verts:
		e_max = maxf(e_max, vv.dot(f3))
	var mesh: = ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mesh.surface_set_material(0, _mat("vc"))
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var pivot: = Vector3(piv.x, 0.0, piv.y)
	mi.transform = Transform3D(Basis.IDENTITY, pivot)
	add_child(mi)
	var axis: = Vector3.UP.cross(f3).normalized()
	_falling.append({
		"node": mi, "arr": arr, "pivot": pivot, "axis": axis, "chunk": run.chunk, 
		"lift": e_max + 0.004, 
		"rest": dr.randf_range(1.5, 1.57) if ramming else dr.randf_range(1.38, 1.57), 
		"yaw": dr.randf_range(-0.12, 0.12) if ramming else dr.randf_range(-0.22, 0.22), 
		"push": f3 * (dr.randf_range(0.3, 0.8) if ramming
			else (0.12 + 0.6 * near) * dr.randf_range(0.6, 1.2)), 
		"ang": 0.0, 
		"vel": 4.5 if ramming else 2.2 + 4.0 * near, 
	})






func _hung(st: SurfaceTool, run: Run, q: Vector2, y0: float, y1: float, w: float, t: float, 
		col: Color, ramming: bool, dr: RandomNumberGenerator) -> void :
	var d3: = Vector3(run.dir.x, 0.0, run.dir.y)
	var s3: = Vector3(run.side.x, 0.0, run.side.y)
	var a: = dr.randf_range(-0.07, 0.07)
	if dr.randf() < (0.2 if ramming else 0.16):
		a = dr.randf_range(0.25, 0.6) * (1.0 if dr.randf() < 0.5 else -1.0)
	var turn: = Basis(s3, a)
	var piv: = Vector3(q.x, run.h * 0.28, q.y)
	var c: = Vector3(q.x, (y0 + y1) * 0.5, q.y)
	_rbox(st, turn * Basis(d3, Vector3.UP, s3), piv + turn * (c - piv), 
		Vector3(w, y1 - y0, t), col)


func _section_xf(f: Dictionary) -> Transform3D:
	var ang: float = f.ang
	var u: = clampf(ang / float(f.rest), 0.0, 1.0)
	var r: = Basis(Vector3.UP, float(f.yaw) * u) * Basis(f.axis, ang)
	return Transform3D(r, (f.pivot as Vector3) + (f.push as Vector3) * u
		+ Vector3(0.0, float(f.lift) * sin(ang), 0.0))




func _loose_piece(run: Run, i: int, at: Vector3, f2: Vector2, near: float, ramming: bool, 
		dr: RandomNumberGenerator) -> Dictionary:
	var m: = (run.p0[i] + run.p1[i]) * 0.5
	var w: = run.p1[i] - run.p0[i]
	var full: = run.ph[i] - (0.1 if run.kind == Fence.SHEET else 0.05)
	var t: = 0.026
	match run.kind:
		Fence.PLANK, Fence.TALL:
			t = 0.03
		Fence.SHEET:
			t = 0.02
	var l: = full * (1.0 if ramming else dr.randf_range(0.35, 1.0))
	var q: = run.a + run.dir * m + run.side * run.pu[i]
	var start: = Vector3(q.x, run.ph[i] - l * 0.5, q.y)
	var up: = Basis(Vector3(run.dir.x, 0.0, run.dir.y), Vector3.UP, 
		Vector3(run.side.x, 0.0, run.side.y))
	return _flight(start, up, Vector3(w, l, t), run.pc[i], run.chunk, at, f2, near, ramming, 
		1.3 if run.kind == Fence.SHEET else 1.0, dr)



func _loose_rod(run: Run, j: int, along: float, at: Vector3, f2: Vector2, near: float, 
		dr: RandomNumberGenerator) -> Dictionary:
	var q: = run.a + run.dir * along
	var l: = dr.randf_range(0.35, 1.1)
	var basis: = Basis(Vector3(run.side.x, 0.0, run.side.y), Vector3(run.dir.x, 0.0, run.dir.y), 
		Vector3.UP)
	return _flight(Vector3(q.x, run.row_y[j], q.y), basis, Vector3(0.05, l, 0.05), 
		run.row_c[j], run.chunk, at, f2, near, false, 1.0, dr)





func _flight(start: Vector3, r0: Basis, size: Vector3, col: Color, chunk: Vector2i, 
		at: Vector3, f2: Vector2, near: float, ramming: bool, light: float, 
		dr: RandomNumberGenerator) -> Dictionary:
	var out2: = Vector2(start.x - at.x, start.z - at.z)
	if out2.length() < 0.2 or ramming:
		out2 = f2
	out2 = out2.normalized()
	var dist: = dr.randf_range(0.2, 0.9) if ramming\
	else (dr.randf_range(0.4, 1.0) + near * dr.randf_range(1.0, 3.0)) * light
	var lat: = Vector2( - out2.y, out2.x) * dr.randf_range(-0.5, 0.5)
	var land2: = Vector2(start.x, start.z) + out2 * dist + lat
	var psi: = dr.randf() * TAU
	var h2: = Vector3(cos(psi), 0.0, sin(psi))
	var h1: = Vector3( - sin(psi), 0.0, cos(psi))
	var r1: = Basis(h2, dr.randf_range(-0.08, 0.08)) * Basis(h1, h2, Vector3.UP)
	var spin_axis: = Vector3(dr.randf_range(-1, 1), dr.randf_range(-1, 1), 
		dr.randf_range(-1, 1)).normalized()
	if spin_axis.length_squared() < 0.01:
		spin_axis = Vector3.RIGHT
	return {
		"c0": start, "q0": r0.get_rotation_quaternion(), 
		"c1": Vector3(land2.x, size.z * 0.5 + 0.004, land2.y), 
		"q1": r1.orthonormalized().get_rotation_quaternion(), 
		"size": size, "col": col, "chunk": chunk, 
		"t": 0.2 if ramming else 0.28 + 0.1 * dist, 
		"apex": 0.06 if ramming else clampf(0.2 + 0.3 * dist, 0.2, 1.4), 
		"axis": spin_axis, "turns": 0 if ramming else dr.randi_range(1, 2), 
	}


func _piece_xf(pc: Dictionary, time: float) -> Transform3D:
	var u: = clampf(time / float(pc.t), 0.0, 1.0)
	var q: Quaternion = (pc.q0 as Quaternion).slerp(pc.q1, u)
	var r: = Basis(q)
	if int(pc.turns) > 0 and u < 1.0:
		r = Basis(pc.axis, TAU * float(pc.turns) * u) * r
	var c: Vector3 = (pc.c0 as Vector3).lerp(pc.c1, u)
	c.y += float(pc.apex) * 4.0 * u * (1.0 - u)
	return Transform3D(r * Basis.from_scale(pc.size), c)





func _snap_post(run: Run, j: int, at: Vector3, ramming: bool, fly: Array[Dictionary]) -> void :
	var q: = _post_at(run, j)
	var dr: = _detail_rng(q + Vector2(0.17, 0.29))
	var pw: = 0.07 if run.kind == Fence.SHEET else 0.11
	var hp: = run.h + 0.08
	var rel: = q - Vector2(at.x, at.z)
	var f2: = rel.normalized() if rel.length() > 0.05 else run.side
	var f3: = Vector3(f2.x, 0.0, f2.y)
	var axis: = Vector3.UP.cross(f3).normalized()
	if axis.length_squared() < 0.5:
		axis = Vector3(run.dir.x, 0.0, run.dir.y)
	var st: = _ev_tool(run.chunk)
	var e0: = _emitted
	if not ramming and dr.randf() < (0.5 if run.kind == Fence.SHEET else 0.3):
		var r: = Basis(axis, dr.randf_range(0.35, 0.8))
		_rbox(st, r, Vector3(q.x, -0.05, q.y) + r.y * (hp * 0.5), Vector3(pw, hp, pw), run.dark)
		_ev_count(run.chunk, _emitted - e0)
		return
	var hs: = dr.randf_range(0.1, 0.3)
	_rbox(st, Basis.IDENTITY, Vector3(q.x, hs * 0.5, q.y), Vector3(pw, hs, pw), run.dark)

	var sr: = Basis(axis, dr.randf_range(0.1, 0.45))
	_rbox(st, sr, Vector3(q.x, hs, q.y) + sr.y * 0.06 + f3 * (pw * 0.15), 
		Vector3(pw * 0.5, 0.12, pw * 0.45), RAW_WOOD)
	_ev_count(run.chunk, _emitted - e0)
	var up: = Basis(Vector3(run.dir.x, 0.0, run.dir.y), Vector3.UP, 
		Vector3(run.side.x, 0.0, run.side.y))
	fly.append(_flight(Vector3(q.x, hs + (hp - hs) * 0.5, q.y), up, Vector3(pw, hp - hs, pw), 
		run.dark, run.chunk, at, f2, 0.4, ramming, 0.7, dr))




func _throw(fly: Array[Dictionary], at: Vector3, mat: = "vc", prop: = false) -> void :
	if _unit_box == null:
		_unit_box = BoxMesh.new()
		_unit_box.size = Vector3.ONE
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _unit_box
	mm.instance_count = fly.size()

	var w: = 14.0 if prop else 9.0
	mm.custom_aabb = AABB(at - Vector3(w, 2.0, w), Vector3(w * 2.0, 14.0 if prop else 8.0, w * 2.0))
	var end: = 0.0
	for j in fly.size():
		mm.set_instance_transform(j, _piece_xf(fly[j], 0.0))
		mm.set_instance_color(j, fly[j].col)
		end = maxf(end, float(fly[j].t))
	var mmi: = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = _mat(mat)
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mmi)
	_flying.append({"node": mmi, "pieces": fly, "time": 0.0, "end": end, "prop": prop, 
		"mat": mat})





const OWED_US: = 2500

var _owed_fence: = {}


func _owe_down(chunk, e: Array) -> void :
	if not _owed_fence.has(chunk):
		_owed_fence[chunk] = []
	(_owed_fence[chunk] as Array).append(e)




func _pay_owed(all: = false) -> void :
	var t0: = Time.get_ticks_usec()
	for key in _owed_fence.keys():
		var downs: Array = _owed_fence[key]
		_owed_fence.erase(key)
		if not _fence_chunks.has(key):
			continue
		_pay_chunk(key, downs)
		if not all and Time.get_ticks_usec() - t0 > OWED_US:
			return



func _pay_chunk(key, downs: Array) -> void :
	_ev_tools.clear()
	var fly: Array[Dictionary] = []
	var from: = Vector3.INF
	for e in downs:
		var run: Run = _runs[int(e[0])]
		if from == Vector3.INF:
			from = e[3]
		if bool(e[2]):
			_snap_post(run, int(e[1]), e[3], bool(e[5]), fly)
		else:
			_bring_down(run, int(e[1]), e[3], float(e[4]), bool(e[5]), fly)
	_rebuild_fence(_fence_chunks[key])
	for tk in _ev_tools:
		_take_debris(_fence_chunks[tk], _ev_tools[tk])
		_rebuild_debris(_fence_chunks[tk])
	_ev_tools.clear()
	if not fly.is_empty():
		_throw(fly, from)



func owed_any() -> bool:
	return not _owed_fence.is_empty()




func pay_owed_idle(budget_us: int) -> bool:
	if _owed_fence.is_empty():
		return false
	var t0: = Time.get_ticks_usec()
	var paid: = false
	for key in _owed_fence.keys():
		var downs: Array = _owed_fence[key]
		_owed_fence.erase(key)
		paid = true
		if not _fence_chunks.has(key):
			continue
		_pay_chunk(key, downs)
		if Time.get_ticks_usec() - t0 > budget_us:
			break
	if not _falling.is_empty() or not _flying.is_empty() or not _dropping.is_empty():
		set_process(true)
	return paid




func _process(delta: float) -> void :
	if not _owed_fence.is_empty() and not owe_on:
		_pay_owed()
	if _falling.is_empty() and _flying.is_empty() and _dropping.is_empty():
		if _owed_fence.is_empty() or owe_on:
			set_process(false)
		return
	var t0: = Time.get_ticks_usec()
	var baked: = {}
	var baked_props: = {}


	var going: Array[Dictionary] = []
	for f in _dropping:
		if _drop_step(f, delta):
			_bake_drop(f)
			baked_props[f.chunk] = true
			continue
		(f.node as Node3D).transform = _drop_xf(f)
		going.append(f)
	_dropping = going
	var still: Array[Dictionary] = []
	for f in _falling:
		var ang: float = f.ang
		var vel: float = f.vel
		vel += FALL_ACC * sin(clampf(ang, 0.08, PI * 0.5)) * delta
		ang += vel * delta
		f.vel = vel
		if ang >= float(f.rest):
			f.ang = float(f.rest)
			_bake_section(f)
			baked[f.chunk] = true
			continue
		f.ang = ang
		(f.node as Node3D).transform = _section_xf(f)
		still.append(f)
	_falling = still
	var up: Array[Dictionary] = []
	for e in _flying:
		var time: float = float(e.time) + delta
		e.time = time
		var mmi: MultiMeshInstance3D = e.node
		var pieces: Array = e.pieces
		if time >= float(e.end):
			if e.get("prop", false):


				_tallying = true
				var cards: = {}
				for pc: Dictionary in pieces:
					if e.mat == "rick_down":

						_rick_card(cards, pc)
					elif e.mat == "hay":

						_tuft(_pd_tool(pc.chunk, "hay"), pc.c1, pc.size, pc.col, pc.q1)
					else:
						_rbox(_pd_tool(pc.chunk, e.mat), Basis(pc.q1 as Quaternion), pc.c1, 
							pc.size, pc.col)
					baked_props[pc.chunk] = true
				for ck2: Vector2i in cards:
					var b: Array = cards[ck2]
					_rick_bulk(_pd_tool(ck2, "rick_fringe"), b[0], b[1], b[2], b[3], b[4])
				mmi.queue_free()
				continue
			for pc: Dictionary in pieces:
				var st: = _ev_tool(pc.chunk)
				var e0: = _emitted
				_rbox(st, Basis(pc.q1 as Quaternion), pc.c1, pc.size, pc.col)
				_ev_count(pc.chunk, _emitted - e0)
				baked[pc.chunk] = true
			mmi.queue_free()
			continue
		for j in pieces.size():
			mmi.multimesh.set_instance_transform(j, _piece_xf(pieces[j], time))
		up.append(e)
	_flying = up
	if not baked.is_empty():
		for key in _ev_tools:
			_take_debris(_fence_chunks[key], _ev_tools[key])
		_ev_tools.clear()
		for key in baked:
			_rebuild_debris(_fence_chunks[key])
		settle_usec = Time.get_ticks_usec() - t0
	if not baked_props.is_empty():
		_flush_prop_debris(baked_props)
		_tally_reset()
		settle_usec = Time.get_ticks_usec() - t0
	if _falling.is_empty() and _flying.is_empty() and _dropping.is_empty():
		set_process(false)




func _bake_section(f: Dictionary) -> void :
	var xf: = _section_xf(f)
	var arr: Array = f.arr
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var fc: FenceChunk = _fence_chunks[f.chunk]
	var base: = fc.dv.size()
	fc.dv.resize(base + v.size())
	fc.dn.resize(base + v.size())
	for i in v.size():
		fc.dv[base + i] = xf * v[i]
		fc.dn[base + i] = xf.basis * n[i]
	fc.dc.append_array(c)
	fc.du.append_array(_uv_of(arr, v.size()))
	(f.node as Node).queue_free()


func _take_debris(fc: FenceChunk, entry: Array) -> void :
	if int(entry[1]) <= 0:
		return
	var arr: = (entry[0] as SurfaceTool).commit_to_arrays()
	var tv: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	fc.dv.append_array(tv)
	fc.dn.append_array(arr[Mesh.ARRAY_NORMAL])
	fc.dc.append_array(arr[Mesh.ARRAY_COLOR])
	fc.du.append_array(_uv_of(arr, tv.size()))




func _rebuild_fence(fc: FenceChunk) -> void :
	if fc.mesh == null or fc.it_v0.is_empty():
		return
	_rebuild_standing(fc, fc.mesh, fc.v, fc.n, fc.c, fc.it_v0, fc.it_v1, fc.uv)
	if fc.far_mesh != null and fc.far_v0.size() == fc.it_v0.size():
		_rebuild_standing(fc, fc.far_mesh, fc.far_v, fc.far_n, fc.far_c, fc.far_v0, fc.far_v1, fc.far_uv)



func _rebuild_standing(fc: FenceChunk, mesh: ArrayMesh, bv: PackedVector3Array, 
		bn: PackedVector3Array, bc: PackedColorArray, v0: PackedInt32Array, 
		v1: PackedInt32Array, bu: = PackedVector2Array()) -> void :
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var c: = PackedColorArray()
	var u: = PackedVector2Array()
	var has_u: = bu.size() == bv.size()
	var s0: = -1
	var s1: = -1
	for i in fc.it_v0.size():
		var run: Run = _runs[fc.it_run[i]]
		var k: = fc.it_k[i]
		var stands: = (run.post_down[k] if fc.it_post[i] == 1 else run.down[k]) == 0
		if stands:
			if s0 < 0:
				s0 = v0[i]
			s1 = v1[i]
		elif s0 >= 0:
			v.append_array(bv.slice(s0, s1))
			n.append_array(bn.slice(s0, s1))
			c.append_array(bc.slice(s0, s1))
			if has_u:
				u.append_array(bu.slice(s0, s1))
			s0 = -1
	if s0 >= 0:
		v.append_array(bv.slice(s0, s1))
		n.append_array(bn.slice(s0, s1))
		c.append_array(bc.slice(s0, s1))
		if has_u:
			u.append_array(bu.slice(s0, s1))
	mesh.clear_surfaces()
	if not v.is_empty():
		_surface(mesh, v, n, c, u)


func _rebuild_debris(fc: FenceChunk) -> void :
	if fc.dv.is_empty():
		return
	if fc.dmesh == null:
		fc.dmesh = ArrayMesh.new()
		fc.dmi = MeshInstance3D.new()
		fc.dmi.name = "VillageFenceDown_%d_%d" % [fc.key.x, fc.key.y]
		fc.dmi.mesh = fc.dmesh
		add_child(fc.dmi)
	fc.dmesh.clear_surfaces()
	_surface(fc.dmesh, fc.dv, fc.dn, fc.dc, fc.du)


func _surface(mesh: ArrayMesh, v: PackedVector3Array, n: PackedVector3Array, 
		c: PackedColorArray, uv: = PackedVector2Array()) -> void :
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	if uv.size() == v.size():
		arr[Mesh.ARRAY_TEX_UV] = uv
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)


	mesh.surface_set_material(0, _mat("vc_fence") if photoreal() else _mat("vc"))



static func _uv_of(arr: Array, count: int) -> PackedVector2Array:
	var u = arr[Mesh.ARRAY_TEX_UV] if arr.size() > Mesh.ARRAY_TEX_UV else null
	if u is PackedVector2Array and (u as PackedVector2Array).size() == count:
		return u
	var z: = PackedVector2Array()
	z.resize(count)
	return z




func _rbox(st: SurfaceTool, r: Basis, c: Vector3, s: Vector3, col: Color) -> void :
	var hx: = r.x * (s.x * 0.5)
	var hy: = r.y * (s.y * 0.5)
	var hz: = r.z * (s.z * 0.5)
	var nx: = r.x.normalized()
	var ny: = r.y.normalized()
	var nz: = r.z.normalized()
	_quad(st, c + hy - hx - hz, c + hy + hx - hz, c + hy + hx + hz, c + hy - hx + hz, ny, 
		col.lightened(0.04))
	_quad(st, c - hy - hx + hz, c - hy + hx + hz, c + hy + hx + hz, c + hy - hx + hz, nz, col)
	_quad(st, c - hy - hx - hz, c - hy + hx - hz, c + hy + hx - hz, c + hy - hx - hz, - nz, col)
	_quad(st, c - hy + hx - hz, c - hy + hx + hz, c + hy + hx + hz, c + hy + hx - hz, nx, 
		col.darkened(0.04))
	_quad(st, c - hy - hx - hz, c - hy - hx + hz, c + hy - hx + hz, c + hy - hx - hz, - nx, 
		col.darkened(0.04))







func _blast_props(at: Vector3, radius: float, power: float, ramming: bool, out: Array) -> void :
	if not sheds_break or _props.is_empty() or power < minf(RICK_POWER, WOOD_POWER):
		return
	var reach: = radius * (FENCE_RAM if ramming
		else minf(FENCE_BLAST + FENCE_BLAST_POWER * power, FENCE_BLAST_MAX))
	var p: = Vector2(at.x, at.z)
	if not _prop_bounds.grow(reach).has_point(p):
		return
	var t0: = Time.get_ticks_usec()
	var hits: = PackedInt32Array()
	var seen: = {}
	for cx in range(floori((p.x - reach) / RUN_CELL), floori((p.x + reach) / RUN_CELL) + 1):
		for cz in range(floori((p.y - reach) / RUN_CELL), floori((p.y + reach) / RUN_CELL) + 1):
			for pi in _prop_cells.get(Vector2i(cx, cz), PackedInt32Array()) as PackedInt32Array:
				if seen.has(pi):
					continue
				seen[pi] = true
				if _prop_hit(_props[pi], at, reach, power, ramming):
					hits.append(pi)
	if hits.is_empty():
		return
	_tallying = true
	var fly: = {}
	var touched: = {}
	for pi in hits:
		var pr: Prop = _props[pi]
		pr.down = true
		_arena.remove_box(pr.box)
		if pr.body != null and is_instance_valid(pr.body):
			pr.body.queue_free()
		pr.body = null
		out.append({"box": pr.box, "rect": pr.rect})
		touched[pr.chunk] = true
		_prop_down(pr, at, reach, ramming, fly)
	var t1: = Time.get_ticks_usec()
	for key in touched:
		_rebuild_props(_prop_chunks[key])
	prop_rebuild_usec = Time.get_ticks_usec() - t1
	_flush_prop_debris()
	_tally_reset()
	for key: String in fly:
		_throw(fly[key], at, key, true)
	if moving() > 0:
		set_process(true)
	prop_usec = Time.get_ticks_usec() - t0




func _prop_hit(pr: Prop, at: Vector3, reach: float, power: float, ramming: bool) -> bool:
	if pr.down or pr.box < 0:
		return false
	var need: = SHED_POWER
	var bite: = SHED_BITE if pr.timber else PLASTER_BITE
	match pr.kind:
		PropKind.RICK:
			need = RICK_POWER
			bite = RICK_BITE
		PropKind.WOOD:
			need = WOOD_POWER
			bite = WOOD_BITE
	if power < need:
		return false
	if ramming:
		bite = PROP_RAM_BITE
	var g: = _rect_gap(pr.rect, Vector2(at.x, at.z))
	var dy: = maxf(at.y - pr.h, 0.0)
	return reach - sqrt(g * g + dy * dy) >= bite



func _rect_gap(r: Rect2, p: Vector2) -> float:
	var dx: = maxf(maxf(r.position.x - p.x, p.x - r.end.x), 0.0)
	var dz: = maxf(maxf(r.position.y - p.y, p.y - r.end.y), 0.0)
	return sqrt(dx * dx + dz * dz)


func _prop_down(pr: Prop, at: Vector3, reach: float, ramming: bool, fly: Dictionary) -> void :
	var at2: = Vector2(at.x, at.z)
	var rel: = pr.c - at2
	var f2: = rel.normalized() if rel.length() > 0.05\
	else Vector2.RIGHT.rotated(_detail_rng(pr.c + Vector2(0.9, 0.1)).randf() * TAU)
	var near: = clampf(1.0 - _rect_gap(pr.rect, at2) / maxf(reach, 0.01), 0.0, 1.0)
	match pr.kind:
		PropKind.SHED:
			sheds_down += 1
			_shed_down(pr, at, f2, near, ramming, fly)
		PropKind.RICK:
			ricks_down += 1
			_rick_down(pr, at, f2, near, ramming, fly)
		_:
			woodpiles_down += 1
			_wood_down(pr, at, f2, near, ramming, fly)


func _fly_add(fly: Dictionary, key: String, d: Dictionary) -> void :
	if not fly.has(key):
		var a: Array[Dictionary] = []
		fly[key] = a
	(fly[key] as Array).append(d)


func _pd_tool(ck: Vector2i, key: String) -> SurfaceTool:
	if not _pd_tools.has(ck):
		_pd_tools[ck] = {}
	var tools: Dictionary = _pd_tools[ck]
	if not tools.has(key):
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools[key] = st
	return tools[key]




func _flush_prop_debris(extra: = {}) -> void :
	var dirty: = extra.duplicate()
	for ck: Vector2i in _pd_tools:
		var tools: Dictionary = _pd_tools[ck]
		for key: String in tools:
			var st: SurfaceTool = tools[key]
			if _st_count(st) <= 0:
				continue
			var arr: = st.commit_to_arrays()
			_debris_add(_prop_chunks[ck], key, arr[Mesh.ARRAY_VERTEX], arr[Mesh.ARRAY_NORMAL], 
				arr[Mesh.ARRAY_COLOR], arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null
				else PackedVector2Array())
			dirty[ck] = true
	_pd_tools.clear()
	for ck: Vector2i in dirty:
		_rebuild_prop_debris(_prop_chunks[ck])


func _debris_add(pc: PropChunk, key: String, v: PackedVector3Array, n: PackedVector3Array, 
		c: PackedColorArray, uv: = PackedVector2Array()) -> void :
	if not pc.dk.has(key):
		pc.dk[key] = Buf.new()
	var b: Buf = pc.dk[key]
	b.v.append_array(v)
	b.n.append_array(n)
	b.c.append_array(c)

	b.uv.append_array(uv)




func _rebuild_props(pc: PropChunk) -> void :
	if pc.mesh == null or pc.arr.is_empty():
		return
	pc.mesh.clear_surfaces()
	for key: String in pc.keys:
		var b: Buf = pc.arr[key]
		var holes: Array[Vector2i] = []
		for i in pc.items:
			var pr: Prop = _props[i]
			if pr.down and pr.ranges.has(key):
				holes.append(pr.ranges[key])
		if holes.is_empty():
			_surface_k(pc.mesh, b.v, b.n, b.c, key, b.uv)
			continue
		holes.sort()
		var v: = PackedVector3Array()
		var n: = PackedVector3Array()
		var c: = PackedColorArray()
		var uv: = PackedVector2Array()
		var has_uv: = not b.uv.is_empty()
		var from: = 0
		for hole in holes:
			if hole.x > from:
				v.append_array(b.v.slice(from, hole.x))
				n.append_array(b.n.slice(from, hole.x))
				c.append_array(b.c.slice(from, hole.x))
				if has_uv:
					uv.append_array(b.uv.slice(from, hole.x))
			from = maxi(from, hole.y)
		if from < b.v.size():
			v.append_array(b.v.slice(from))
			n.append_array(b.n.slice(from))
			c.append_array(b.c.slice(from))
			if has_uv:
				uv.append_array(b.uv.slice(from))
		if not v.is_empty():
			_surface_k(pc.mesh, v, n, c, key, uv)


func _rebuild_prop_debris(pc: PropChunk) -> void :
	if pc.dk.is_empty():
		return
	if pc.dmesh == null:
		pc.dmesh = ArrayMesh.new()
		pc.dmi = MeshInstance3D.new()
		pc.dmi.name = "VillageShedDown_%d_%d" % [pc.key.x, pc.key.y]
		pc.dmi.mesh = pc.dmesh
		add_child(pc.dmi)
	pc.dmesh.clear_surfaces()
	var keys: Array = pc.dk.keys()
	keys.sort()
	for key: String in keys:
		var b: Buf = pc.dk[key]
		if not b.v.is_empty():
			_surface_k(pc.dmesh, b.v, b.n, b.c, key, b.uv)


func _surface_k(mesh: ArrayMesh, v: PackedVector3Array, n: PackedVector3Array, 
		c: PackedColorArray, key: String, uv: = PackedVector2Array()) -> void :
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	if uv.size() == v.size():
		arr[Mesh.ARRAY_TEX_UV] = uv
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	mesh.surface_set_material(mesh.get_surface_count() - 1, _mat(key))




func _part_tool(part: Dictionary, key: String) -> SurfaceTool:
	if not part.has(key):
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		part[key] = st
	return part[key]




func _part_node(part: Dictionary) -> Array:
	var mesh: = ArrayMesh.new()
	var surfs: Array = []
	var keys: Array = part.keys()
	keys.sort()
	for key: String in keys:
		var st: SurfaceTool = part[key]
		if _st_count(st) <= 0:
			continue
		var arr: = st.commit_to_arrays()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh.surface_set_material(mesh.get_surface_count() - 1, _mat(key))
		surfs.append([key, arr])
	if surfs.is_empty():
		return []
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(mi)
	return [mi, surfs]



func _hinge(part: Dictionary, ck: Vector2i, pivot: Vector3, f3: Vector3, lift: float, 
		rest: float, yaw: float, push: Vector3, vel: float, acc: float) -> void :
	var got: = _part_node(part)
	if got.is_empty():
		return
	_dropping.append({"node": got[0], "surfs": got[1], "chunk": ck, "hinge": true, 
		"pivot": pivot, "axis": Vector3.UP.cross(f3).normalized(), "lift": lift, 
		"rest": rest, "yaw": yaw, "push": push, "ang": 0.0, "vel": vel, "acc": acc})




func _drop_xf(f: Dictionary) -> Transform3D:
	if f.hinge:
		var ang: float = f.ang
		var u: = clampf(ang / float(f.rest), 0.0, 1.0)
		var r: = Basis(Vector3.UP, float(f.yaw) * u) * Basis(f.axis as Vector3, ang)
		var piv: Vector3 = f.pivot
		return Transform3D(r, piv + (f.push as Vector3) * u
			+ Vector3(0.0, float(f.lift) * sin(ang), 0.0) - r * piv)
	var t: = clampf(float(f.time) / float(f.t), 0.0, 1.0)
	var r2: = Basis(Quaternion.IDENTITY.slerp(f.q1 as Quaternion, t))
	var c0: Vector3 = f.c0
	var c1: Vector3 = f.c1
	var c: = c0.lerp(c1, t)
	c.y = lerpf(c0.y, c1.y, t * t)
	return Transform3D(r2, c - r2 * c0)



func _drop_step(f: Dictionary, delta: float) -> bool:
	if f.hinge:
		var ang: float = f.ang
		var vel: float = f.vel
		vel += float(f.acc) * sin(clampf(ang, 0.08, PI * 0.5)) * delta
		ang += vel * delta
		f.vel = vel
		if ang >= float(f.rest):
			f.ang = float(f.rest)
			return true
		f.ang = ang
		return false
	f.time = float(f.time) + delta
	return float(f.time) >= float(f.t)




func _bake_drop(f: Dictionary) -> void :
	var xf: = _drop_xf(f)
	var nx: = Transform3D(xf.basis, Vector3.ZERO)
	var pc: PropChunk = _prop_chunks[f.chunk]
	for s: Array in f.surfs:
		var arr: Array = s[1]
		_debris_add(pc, s[0], xf * (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array), 
			nx * (arr[Mesh.ARRAY_NORMAL] as PackedVector3Array), arr[Mesh.ARRAY_COLOR])
	(f.node as Node).queue_free()







func _shed_down(pr: Prop, at: Vector3, f2: Vector2, near: float, ramming: bool, 
		fly: Dictionary) -> void :
	var dr: = _detail_rng(pr.c + Vector2(0.37, 0.61))
	var r: = pr.rect
	var c: = pr.c
	var vc: = _pd_tool(pr.chunk, "vc")
	var wood: Color = pr.wall if pr.timber else (TIMBER[1] as Color)


	if pr.finished:
		SHED.footing_down(self, _pd_tool(pr.chunk, SHED.wood_key_of(c)), r)
	else:
		var d0: = _detail_rng(c)
		_box(vc, Vector3(c.x, 0.12, c.y), Vector3(r.size.x + 0.08, 0.24, r.size.y + 0.08), 
			Color(0.4, 0.39, 0.37).lightened(d0.randf_range(-0.06, 0.05)))
	_heap(pr, vc, dr, f2, wood)
	if pr.timber:
		_shed_posts(pr, vc, dr)
	var cs: = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	var ns: = [Vector2(0.0, -1.0), Vector2(1.0, 0.0), Vector2(0.0, 1.0), Vector2(-1.0, 0.0)]
	for k in 4:
		_shed_wall(pr, cs[k], cs[(k + 1) % 4], ns[k], at, f2, near, ramming, dr, fly)
	for s: float in [-1.0, 1.0]:
		_shed_sheet(pr, s, f2, near, ramming, dr)





func _heap(pr: Prop, st: SurfaceTool, dr: RandomNumberGenerator, f2: Vector2, 
		wood: Color) -> void :
	var r: = pr.rect
	var half: = r.size * 0.5 - Vector2(0.2, 0.2)
	var c: = pr.c + f2 * 0.2
	var n: = int(clampf(r.get_area() * (1.8 if pr.timber else 1.0), 14.0, 60.0))
	for i in n:
		var q: = Vector2(dr.randf_range(-1.0, 1.0) * half.x, dr.randf_range(-1.0, 1.0) * half.y)
		var mid: = 1.0 - maxf(absf(q.x) / maxf(half.x, 0.1), absf(q.y) / maxf(half.y, 0.1))
		var p: = c + q
		var y: = (0.06 if pr.finished else 0.26) + (0.06 + 0.4 * mid) * dr.randf()
		var b: = Basis(Vector3.UP, dr.randf() * TAU)\
		* Basis(Vector3.RIGHT, dr.randf_range(-0.32, 0.32))\
		* Basis(Vector3.BACK, dr.randf_range(-0.2, 0.2))
		var col: = wood.lightened(dr.randf_range(-0.1, 0.08))
		if dr.randf() < 0.12:
			col = RAW_WOOD.darkened(dr.randf_range(0.05, 0.25))
		_rbox(st, b, Vector3(p.x, y, p.y), Vector3(dr.randf_range(0.14, 0.24), 0.035, 
			dr.randf_range(0.9, 2.3)), col)
	if pr.timber:
		return
	var pl: = _pd_tool(pr.chunk, pr.wall_key)
	var grown: = r.grow(0.35)
	for i in 72:
		var t: = dr.randf()
		var q: = Vector2.ZERO
		match dr.randi() % 4:
			0:
				q = Vector2(lerpf(grown.position.x, grown.end.x, t), r.position.y + dr.randf_range(-0.4, 0.5))
			1:
				q = Vector2(r.end.x + dr.randf_range(-0.5, 0.4), lerpf(grown.position.y, grown.end.y, t))
			2:
				q = Vector2(lerpf(grown.position.x, grown.end.x, t), r.end.y + dr.randf_range(-0.5, 0.4))
			_:
				q = Vector2(r.position.x + dr.randf_range(-0.4, 0.5), lerpf(grown.position.y, grown.end.y, t))
		var s: = Vector3(dr.randf_range(0.14, 0.5), dr.randf_range(0.1, 0.3), dr.randf_range(0.14, 0.45))
		var b2: = Basis(Vector3.UP, dr.randf() * TAU) * Basis(Vector3.RIGHT, dr.randf_range(-0.4, 0.4))
		var y0: = (0.24 if r.has_point(q) else 0.0) + s.y * 0.4
		if dr.randf() < 0.3:
			_rbox(st, b2, Vector3(q.x, y0, q.y), s, 
				Color(0.47, 0.41, 0.34).lightened(dr.randf_range(-0.08, 0.06)))
		else:
			_rbox(pl, b2, Vector3(q.x, y0, q.y), s, Color.WHITE)





func _shed_posts(pr: Prop, st: SurfaceTool, dr: RandomNumberGenerator) -> void :
	var r: = pr.rect
	var cs: = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	var col: = pr.wall.darkened(0.38)
	var stand: = dr.randi() % 4 if dr.randf() < 0.65 else -1
	for k in 4:
		var q: Vector2 = cs[k]
		var out3: = Vector3(q.x - pr.c.x, 0.0, q.y - pr.c.y).normalized()
		if k == stand:


			var hp: = dr.randf_range(0.6, 1.1)
			var lean: = Basis(Vector3.UP.cross(out3).normalized(), dr.randf_range(0.25, 0.55))
			_rbox(st, lean, Vector3(q.x, -0.04, q.y) + lean.y * (hp * 0.5), 
				Vector3(0.16, hp, 0.16), col)
			continue
		var hs: = dr.randf_range(0.3, 0.65)
		_rbox(st, Basis.IDENTITY, Vector3(q.x, hs * 0.5, q.y), Vector3(0.16, hs, 0.16), col)
		var a: = dr.randf() * TAU
		var sr: = Basis(Vector3(cos(a), 0.0, sin(a)), dr.randf_range(0.1, 0.4))
		_rbox(st, sr, Vector3(q.x, hs, q.y) + sr.y * 0.07, Vector3(0.08, 0.14, 0.07), RAW_WOOD)





func _shed_wall(pr: Prop, a: Vector2, b: Vector2, n2: Vector2, at: Vector3, f2: Vector2, 
		near: float, ramming: bool, dr: RandomNumberGenerator, fly: Dictionary) -> void :
	var len: = a.distance_to(b)
	if len < 0.3:
		return
	var dir: = (b - a) / len
	var mid: = (a + b) * 0.5
	var at2: = Vector2(at.x, at.z)
	var n3: = Vector3(n2.x, 0.0, n2.y)
	var gable: = absf(n2.x) > 0.5 if pr.long_x else absf(n2.y) > 0.5
	var sgn: = 1.0
	if ramming:
		var dd: = f2.dot(n2)
		sgn = signf(dd) if absf(dd) > 0.3 else 1.0
	else:
		var dd2: = (mid - at2).dot(n2)
		sgn = signf(dd2) if absf(dd2) > 0.05 else 1.0
	var facing: = not ramming and (at2 - mid).dot(n2) > 0.0
	var f3: = n3 * sgn
	var cuts: Array = [Vector2(0.0, len)]


	if not pr.timber:
		gable = false
	if facing and not gable:
		var cm: = clampf((at2 - a).dot(dir), len * 0.25, len * 0.75) + dr.randf_range(-0.3, 0.3)
		var gap: = dr.randf_range(0.35, 0.8) * (0.7 + 0.8 * near)
		cuts = [Vector2(0.0, cm - gap * 0.5), Vector2(cm + gap * 0.5, len)]
		_torn(pr, a, dir, n2, cm - gap * 0.5, cm + gap * 0.5, at, f2, near, dr, fly)
	elif not gable and dr.randf() < 0.75:

		var pieces: = 3 if len > 3.5 and dr.randf() < 0.4 else 2
		if not pr.timber:
			pieces = 4 if len > 3.2 else 3
		cuts = []
		var from: = 0.0
		for k in pieces:
			var end: = len if k == pieces - 1\
			else len * float(k + 1) / float(pieces) + dr.randf_range(-0.3, 0.3)
			cuts.append(Vector2(from, end - (0.0 if k == pieces - 1 else dr.randf_range(0.0, 0.12))))
			from = end
	elif facing:
		_torn(pr, a, dir, n2, len * 0.4, len * 0.6, at, f2, near * 0.6, dr, fly)
	for cut: Vector2 in cuts:
		if cut.y - cut.x < 0.25:
			continue
		var part: = {}
		var feat: = false
		var q0: = a + dir * cut.x
		var q1: = a + dir * cut.y



		var foot: = 0.0
		var rest: = 0.0
		var lift: = 0.004
		if pr.timber:
			_wall_boards(_part_tool(part, "vc"), a, dir, n2, cut.x, cut.y, pr.h, pr.wall, dr)
			if pr.face.is_equal_approx(n2):
				var td: = (pr.door - a).dot(dir)
				if td >= cut.x and td <= cut.y:
					_door(_part_tool(part, "vc"), pr.door, n2, pr.door_h, pr.door_w, 
						pr.door_col, dr)
					feat = true
			if pr.window != Vector2.INF and ( - pr.face).is_equal_approx(n2):
				var tw: = (pr.window - a).dot(dir)
				if tw >= cut.x and tw <= cut.y:
					_window(_part_tool(part, "vc"), pr.window, n2, pr.h, dr)
					feat = true
			if gable:
				var o: = Vector3(mid.x, pr.h, mid.y)
				var d3: = Vector3(dir.x, 0.0, dir.y)
				_gable_end(_part_tool(part, pr.wall_key), o, d3, len * 0.5, pr.span, pr.rise, 
					n3, pr.wall.darkened(0.08))
			lift = (0.085 if feat else 0.03) if sgn > 0.0 else 0.07


			var propped: = acos(clampf(0.75 / maxf(pr.h, 0.8), 0.0, 1.0))
			if ramming:
				rest = dr.randf_range(1.5, 1.57)
			elif sgn > 0.0:

				rest = dr.randf_range(1.42, 1.57) if dr.randf() < 0.7\
				else dr.randf_range(propped, maxf(propped, 1.4))
			else:
				rest = dr.randf_range(propped, maxf(propped, 1.38))
		else:




			foot = dr.randf_range(0.2, 0.45)
			var hs: = (pr.h - foot) * dr.randf_range(0.35, 0.65)
			var cc: = (q0 + q1) * 0.5 - n2 * 0.07
			_box(_part_tool(part, pr.wall_key), Vector3(cc.x, foot + hs * 0.5, cc.y), 
				Vector3(absf(q1.x - q0.x) + absf(n2.x) * 0.14, hs, 
					absf(q1.y - q0.y) + absf(n2.y) * 0.14), Color.WHITE)
			_stub(pr, a, dir, n2, cut.x, cut.y, foot, dr)
			if pr.face.is_equal_approx(n2):
				var td2: = (pr.door - a).dot(dir)
				if td2 >= cut.x and td2 <= cut.y:
					var dq: = pr.door + n2 * dr.randf_range(0.6, 1.4)
					var db: = Basis(Vector3.UP, atan2( - dir.y, dir.x) + dr.randf_range(-0.4, 0.4))\
					* Basis(Vector3.RIGHT, dr.randf_range(0.05, 0.2))
					_rbox(_pd_tool(pr.chunk, "vc"), db, Vector3(dq.x, 0.12, dq.y), 
						Vector3(pr.door_w, 0.05, pr.door_h), pr.door_col)
			lift = 0.004 if sgn > 0.0 else 0.144
			var below: = 0.0 if sgn > 0.0 else 0.24
			rest = PI * 0.5 + asin(clampf((foot - below) / hs, 0.0, 0.9))
		var pm: = a + dir * ((cut.x + cut.y) * 0.5)
		var push: = f3 * ((0.3 if ramming else 0.05 + 0.45 * near) * dr.randf_range(0.6, 1.2))
		_hinge(part, pr.chunk, Vector3(pm.x, foot, pm.y), f3, lift, rest, 
			dr.randf_range(-0.12, 0.12) if ramming else dr.randf_range(-0.3, 0.3), push, 
			3.0 if ramming else 1.4 + 3.2 * near, FALL_ACC * 1.2 / maxf(pr.h, 1.0))





func _stub(pr: Prop, a: Vector2, dir: Vector2, n2: Vector2, e0: float, e1: float, foot: float, 
		dr: RandomNumberGenerator) -> void :
	var pl: = _pd_tool(pr.chunk, pr.wall_key)
	var x: = e0
	while x < e1 - 0.05:
		var sl: = minf(dr.randf_range(0.35, 0.9), e1 - x)
		var sh: = clampf(foot * dr.randf_range(0.5, 1.3), 0.1, 0.5)
		var sc: = a + dir * (x + sl * 0.5) - n2 * 0.07
		_box(pl, Vector3(sc.x, sh * 0.5, sc.y), Vector3(absf(dir.x) * sl + absf(n2.x) * 0.14, sh, 
			absf(dir.y) * sl + absf(n2.y) * 0.14), Color.WHITE)
		x += sl





func _wall_boards(st: SurfaceTool, a: Vector2, dir: Vector2, n2: Vector2, e0: float, 
		e1: float, h: float, col: Color, dr: RandomNumberGenerator) -> void :
	var t3: = Vector3(dir.x, 0.0, dir.y)
	var n3: = Vector3(n2.x, 0.0, n2.y)
	var face: = Basis(t3, Vector3.UP, n3)
	var x: = e0
	while x < e1 - 0.02:
		var w: = minf(dr.randf_range(0.16, 0.25), e1 - x)
		x += w



		if dr.randf() < 0.12:
			continue
		var hb: = h * (dr.randf_range(0.45, 0.9) if dr.randf() < 0.3 else 1.0)
		var q: = a + dir * (x - w * 0.5)
		var ang: = dr.randf_range(-0.06, 0.06)
		if dr.randf() < 0.14:
			ang = dr.randf_range(0.2, 0.55) * (1.0 if dr.randf() < 0.5 else -1.0)
		var turn: = Basis(n3, ang)
		var piv: = Vector3(q.x, h * 0.25, q.y) + n3 * 0.0125
		var c: = Vector3(q.x, hb * 0.5, q.y) + n3 * 0.0125
		_rbox(st, turn * face, piv + turn * (c - piv), Vector3(w - 0.01, hb, 0.025), 
			col.darkened(0.12).lightened(dr.randf_range(-0.12, 0.06)))
	var qm: = a + dir * ((e0 + e1) * 0.5)
	for y: float in [h * 0.25, h * 0.75]:
		_obox(st, Vector3(qm.x, y, qm.y) - n3 * 0.04, t3, n3, e1 - e0, 0.1, 0.05, col.darkened(0.35))





func _torn(pr: Prop, a: Vector2, dir: Vector2, n2: Vector2, e0: float, e1: float, at: Vector3, 
		f2: Vector2, near: float, dr: RandomNumberGenerator, fly: Dictionary) -> void :
	var up: = Basis(Vector3(dir.x, 0.0, dir.y), Vector3.UP, Vector3(n2.x, 0.0, n2.y))
	var inside: = pr.rect.grow(0.05)
	var x: = e0
	while x < e1:
		var w: = dr.randf_range(0.16, 0.25)
		var q: = a + dir * minf(x + w * 0.5, e1)
		var l: = pr.h * dr.randf_range(0.3, 0.9)
		var start: = Vector3(q.x, dr.randf_range(l * 0.5, pr.h - l * 0.5), q.y)
		var got: Array[Dictionary] = []
		var key: = "vc"
		if pr.timber:
			got.append(_flight(start, up, Vector3(w, l, 0.025), 
				pr.wall.lightened(dr.randf_range(-0.09, 0.07)), pr.chunk, at, f2, near, false, 
				1.0, dr))
		else:
			key = pr.wall_key
			for _j in 2:
				var s: = dr.randf_range(0.14, 0.34)
				got.append(_flight(start + Vector3(0.0, dr.randf_range(-0.6, 0.6), 0.0), up, 
					Vector3(s, s * dr.randf_range(0.8, 1.4), s * dr.randf_range(0.5, 0.9)), 
					Color.WHITE, pr.chunk, at, f2, near, false, 0.8, dr))
		for fl in got:
			var c1: Vector3 = fl.c1
			if inside.has_point(Vector2(c1.x, c1.z)):
				c1.y += (0.04 if pr.finished else 0.24) + dr.randf_range(0.05, 0.3)
				fl.c1 = c1
			_fly_add(fly, key, fl)
		x += w






func _shed_sheet(pr: Prop, s: float, f2: Vector2, near: float, ramming: bool, 
		dr: RandomNumberGenerator) -> void :
	var part: = {}
	var base: = Vector3(pr.c.x, pr.h, pr.c.y)
	_gable(_part_tool(part, pr.roof_key), _part_tool(part, pr.wall_key), base, pr.long_x, 
		pr.run, pr.span, pr.rise, pr.wall, s)
	_barge(_part_tool(part, "vc"), base, pr.long_x, pr.run, pr.span, pr.rise, 
		((pr.wall if pr.timber else TIMBER[1]) as Color).darkened(0.3), s)
	if _winter:
		_gable_snow(_part_tool(part, "vc"), base, pr.long_x, pr.run, pr.span, pr.rise, dr, 
			pr.cover, s)
	var got: = _part_node(part)
	if got.is_empty():
		return
	var along: = Vector3(1, 0, 0) if pr.long_x else Vector3(0, 0, 1)
	var across: = Vector3(0, 0, 1) if pr.long_x else Vector3(1, 0, 0)
	var hs: = pr.span * 0.5
	var drop: = pr.rise + 0.08
	var l: = sqrt(hs * hs + drop * drop)
	var alpha: = atan2(drop, hs)
	var f3: = Vector3(f2.x, 0.0, f2.y)
	var blown: = not ramming and near > 0.3 and (across * s).dot(f3) < -0.3
	var e: = hs * dr.randf_range(1.2, 1.45)
	var foot: = hs - EAVE + 0.04
	var tau: = dr.randf_range(0.08, 0.2) if blown else dr.randf_range(0.2, 0.42)
	if not blown:

		tau = maxf(tau, atan2(0.22, maxf(e - foot, 0.3)) + 0.02)


	tau = minf(tau, asin(clampf(0.75 / l, 0.05, 1.0)))
	var d0: = across * (s * cos(alpha)) - Vector3.UP * sin(alpha)
	var d1: = across * (s * cos(tau)) - Vector3.UP * sin(tau)
	var yaw: = dr.randf_range(-0.5, 0.5) if blown else dr.randf_range(-0.18, 0.18)
	var r0: = Basis(along, d0, along.cross(d0))
	var r1: = Basis(Vector3.UP, yaw) * Basis(along, d1, along.cross(d1))
	var rel: = r1 * r0.inverse()
	var c0: = base + Vector3(0.0, pr.rise * 0.5 - 0.04, 0.0) + across * (s * hs * 0.5)
	var c1: = Vector3(pr.c.x, 0.1 + l * 0.5 * sin(tau), pr.c.y)\
	+ across * (s * (e - l * 0.5 * cos(tau))) + along * dr.randf_range(-0.25, 0.25)
	if blown:
		c1 += f3 * dr.randf_range(0.8, 1.6) + Vector3(0.0, 0.12, 0.0)
	elif ramming:
		c1 += f3 * dr.randf_range(0.2, 0.6)
	_dropping.append({"node": got[0], "surfs": got[1], "chunk": pr.chunk, "hinge": false, 
		"c0": c0, "c1": c1, "q1": rel.get_rotation_quaternion(), 
		"t": SHEET_FALL * dr.randf_range(0.85, 1.2), "time": - dr.randf_range(0.08, 0.22)})






func _rick_down(pr: Prop, at: Vector3, f2: Vector2, near: float, ramming: bool, 
		fly: Dictionary) -> void :
	var dr: = _detail_rng(pr.c + Vector2(0.53, 0.19))
	if not old_rick and _rick_ok == 1:

		_rick_down_real(pr, at, f2, near, ramming, fly, dr)
		return
	var ck: = pr.chunk
	var rad: = pr.rad
	var hay: = _pd_tool(ck, "hay")
	var sd: = Vector2( - f2.y, f2.x)
	var mc: = pr.c + f2 * rad * (0.15 + 0.35 * near)
	var big: = rad * dr.randf_range(1.12, 1.3)
	var hh: = dr.randf_range(0.4, 0.62) * (0.75 if ramming else 1.0)
	var stretch: = 1.15 + 0.25 * near
	var segs: = 22
	var prof: = [Vector2(1.0, 0.0), Vector2(0.95, 0.2), Vector2(0.83, 0.45), Vector2(0.64, 0.68), 
		Vector2(0.4, 0.87), Vector2(0.17, 0.97), Vector2(0.0, 1.0)]
	var ph: = Vector3(dr.randf() * TAU, dr.randf() * TAU, dr.randf() * TAU)
	var weathered: = HAY.lerp(Color(0.45, 0.39, 0.3), dr.randf_range(0.15, 0.3))
	var fresh: = HAY.lightened(0.1)
	var grid: Array = []
	for j in prof.size():
		var p: Vector2 = prof[j]
		var pa: Vector2 = prof[maxi(j - 1, 0)]
		var pb: Vector2 = prof[mini(j + 1, prof.size() - 1)]
		var tg: = Vector2((pb.x - pa.x) * big, (pb.y - pa.y) * hh)
		var n2: = Vector2(tg.y, - tg.x).normalized()
		if j == prof.size() - 1:
			n2 = Vector2(0.0, 1.0)
		var ring: Array = []
		for k in segs:
			var a: = TAU * float(k) / float(segs)
			var wob: = 1.0 + 0.1 * sin(3.0 * a + ph.x) + 0.06 * sin(5.0 * a + ph.y)\
			+ 0.04 * sin(9.0 * a + ph.z)
			var hw: = 1.0 + 0.2 * sin(2.0 * a + ph.z) + 0.1 * sin(7.0 * a + ph.x)
			var d2: = Vector2(cos(a), sin(a))
			var v2: = f2 * (d2.dot(f2) * stretch) + sd * d2.dot(sd)
			var rr: = p.x * big * wob
			var pos: = Vector3(mc.x + v2.x * rr, 0.02 + p.y * hh * hw, mc.y + v2.y * rr)
			var nrm: = Vector3(d2.x * n2.x, n2.y, d2.y * n2.x).normalized()
			var mixv: = clampf(0.5 + 0.5 * sin(4.0 * a + ph.y + p.y * 5.0), 0.0, 1.0)
			var col: = weathered.lerp(fresh, mixv * 0.75)
			if p.y < 0.25:
				col = col.darkened(0.22 * (1.0 - p.y / 0.25))
			if _winter:


				var sn: = 0.45 * sin(3.0 * a + ph.x + 4.0 * p.y)\
				+ 0.3 * sin(7.0 * a + ph.z - 6.0 * p.y) + 0.5 * p.y


				var band: = 1.0 - smoothstep(0.7, 0.92, p.y)
				col = col.lerp(SNOW, clampf((sn - 0.6) / 0.15, 0.0, 1.0) * band)
			ring.append([pos, nrm, col])
		grid.append(ring)
	for j in prof.size() - 1:
		for k in segs:
			var k1: = (k + 1) % segs
			var v00: Array = grid[j][k]
			var v01: Array = grid[j][k1]
			var v10: Array = grid[j + 1][k]
			var v11: Array = grid[j + 1][k1]
			_tri_s(hay, v00[0], v01[0], v11[0], v00[1], v01[1], v11[1], v00[2], v01[2], v11[2])
			_tri_s(hay, v00[0], v11[0], v10[0], v00[1], v11[1], v10[1], v00[2], v11[2], v10[2])

	var skirt: = STRAW.darkened(0.1).lerp(HAY, 0.4)
	var outer: = PackedVector3Array()
	for k in segs:
		var a2: = TAU * float(k) / float(segs)
		var dd: = Vector2(cos(a2), sin(a2))
		var ro: = big * dr.randf_range(1.25, 1.55) * (1.0 + 0.7 * maxf(dd.dot(f2), 0.0) * (0.4 + near))
		outer.append(Vector3(mc.x + dd.x * ro, 0.025, mc.y + dd.y * ro))


	var ground: = SNOW if _winter else Color(0.4, 0.38, 0.28)
	var thin: = skirt.lerp(ground, 0.7)
	for k in segs:
		var k1: = (k + 1) % segs
		var i0: Vector3 = (grid[0][k] as Array)[0]
		var i1: Vector3 = (grid[0][k1] as Array)[0]
		var sk: = skirt.lightened(0.05 * float(k % 2))
		_tri_s(hay, i0, i1, outer[k1], Vector3.UP, Vector3.UP, Vector3.UP, sk, sk, thin)
		_tri_s(hay, i0, outer[k1], outer[k], Vector3.UP, Vector3.UP, Vector3.UP, sk, thin, thin)


	var np: = 10 if ramming else 16 + int(18.0 * near)
	var base_a: = atan2(f2.y, f2.x)
	for i in np:
		var ang: = base_a + dr.randfn(0.0, 1.0)
		var ax: = Vector2(cos(ang), sin(ang))
		var q: = mc + ax * big * dr.randf_range(1.2, 2.0 + 1.6 * near)
		var sz: = dr.randf_range(0.25, 0.7)
		var col2: = STRAW.lightened(dr.randf_range(0.04, 0.2)).lerp(HAY, 0.4)
		var edge: = col2.lerp(ground, 0.6)
		var y: = 0.03 + 0.002 * float(i % 5)
		var ctr: = Vector3(q.x, y + 0.008, q.y)
		var rim: = PackedVector3Array()
		for m in 10:
			var am: = TAU * float(m) / 10.0
			var rm: = sz * dr.randf_range(0.45, 1.0)
			var pt: = q + ax * (cos(am) * rm * 1.5) + Vector2( - ax.y, ax.x) * (sin(am) * rm)
			rim.append(Vector3(pt.x, y, pt.y))
		for m in 10:
			_tri_s(hay, ctr, rim[m], rim[(m + 1) % 10], Vector3.UP, Vector3.UP, Vector3.UP, 
				col2, edge, edge)

	var pb3: = Basis(Vector3.UP, dr.randf() * TAU) * Basis(Vector3.RIGHT, dr.randf_range(0.12, 0.3))
	_rbox(_pd_tool(ck, "vc"), pb3, Vector3(mc.x, hh * 0.75, mc.y), 
		Vector3(0.1, 0.1, dr.randf_range(1.4, 2.0)), Color(0.24, 0.2, 0.16))

	var top: = pr.size.y
	var nf: = 10 if ramming else 20 + int(24.0 * near)
	for i in nf:
		var a3: = dr.randf() * TAU
		var y2: = dr.randf_range(0.3, top * 0.9)
		var rr2: = rad * (0.95 - 0.6 * (y2 / top) * (y2 / top))
		var start: = Vector3(pr.c.x + cos(a3) * rr2, y2, pr.c.y + sin(a3) * rr2)
		var sz3: = Vector3(dr.randf_range(0.15, 0.35), dr.randf_range(0.25, 0.55), dr.randf_range(0.03, 0.06))
		_fly_add(fly, "hay", _flight(start, Basis(Vector3.UP, a3), sz3, 
			HAY.lightened(dr.randf_range(-0.12, 0.15)), ck, at, f2, near, ramming, 1.6, dr))
	if _winter:
		for i in 4 + int(5.0 * near):
			var a4: = dr.randf() * TAU
			var start2: = Vector3(pr.c.x + cos(a4) * rad * 0.4, top * dr.randf_range(0.75, 0.95), 
				pr.c.y + sin(a4) * rad * 0.4)
			var s4: = dr.randf_range(0.2, 0.42)
			_fly_add(fly, "vc", _flight(start2, Basis(Vector3.UP, a4), Vector3(s4, s4 * 1.3, 0.06), 
				SNOW, ck, at, f2, near, ramming, 1.2, dr))










func _rick_down_real(pr: Prop, at: Vector3, f2: Vector2, near: float, ramming: bool, 
		fly: Dictionary, dr: RandomNumberGenerator) -> void :
	var ck: = pr.chunk
	var rad: = pr.rad
	var sd: = Vector2( - f2.y, f2.x)
	var mc: = pr.c + f2 * rad * (0.15 + 0.35 * near)
	var big: = rad * dr.randf_range(1.05, 1.25)
	var hh: = dr.randf_range(0.5, 0.75) * (0.75 if ramming else 1.0)
	var stretch: = 1.15 + 0.25 * near
	var sh: = RickShape.new()
	sh.at = Vector3(mc.x, 0.0, mc.y)
	sh.rad = big
	sh.h = hh
	sh.foot = 1.0
	sh.belly = 0.04
	sh.shoulder = 1.25
	sh.crown = 1.15
	sh.slump = 0.15
	sh.slump_a = atan2(f2.y, f2.x)
	sh.noise = FastNoiseLite.new()
	sh.noise.seed = dr.randi()
	sh.noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	sh.noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	sh.noise.frequency = 1.0


	var segs: = 24
	var cols: = segs + 1
	var arc: = _rick_arc(sh)
	var ts: = _rick_rings(sh, arc, 7)
	var rows: = ts.size()
	var pos: = PackedVector3Array()
	pos.resize(rows * cols)
	for j in rows:
		for k in cols:
			var p: = sh.point(TAU * float(k % segs) / float(segs), ts[j])


			var d: = Vector2(p.x - mc.x, p.z - mc.y)
			var d2: = f2 * (d.dot(f2) * stretch) + sd * d.dot(sd)
			var heap: = sh.noise.get_noise_3d(p.x * 2.2 - 40.0, 0.0, p.z * 2.2) * 0.14 * ts[j]
			pos[j * cols + k] = Vector3(mc.x + d2.x, p.y + 0.01 + maxf(heap, - p.y * 0.5), mc.y + d2.y)
	var nrm: = _rick_normals(pos, rows, cols, sh.at)


	var lay: = dr.randf() * TAU
	var ax: = Vector2(cos(lay), sin(lay))
	var uv: = PackedVector2Array()
	uv.resize(rows * cols)
	var col: = PackedColorArray()
	col.resize(rows * cols)
	for k in cols:
		for j in rows:
			var i: = j * cols + k
			var w2: = Vector2(pos[i].x, pos[i].z)
			uv[i] = Vector2(w2.dot(Vector2( - ax.y, ax.x)), w2.dot(ax) + pos[i].y) / RICK_TILE
			var p: = pos[i]
			var t: = ts[j]

			var mix: = sh.noise.get_noise_3d(p.x * 1.6 + 200.0, p.y * 1.6, p.z * 1.6)
			var wv: = 0.45 + 0.45 * mix
			var damp: = clampf(1.0 - t / 0.25, 0.0, 1.0) * 0.5
			var snow: = 0.0
			if _winter:
				snow = clampf(sh.noise.get_noise_3d(p.x * 2.4, p.y * 2.4 + 50.0, p.z * 2.4) * 1.4
					+ 0.1, 0.0, 1.0) * clampf(nrm[i].y, 0.0, 1.0) * 0.9
			col[i] = Color(clampf(wv, 0.0, 1.0), damp, snow, 
				1.0 - 0.3 * clampf(1.0 - t / 0.12, 0.0, 1.0))
	_rick_grid(_pd_tool(ck, "rick"), pos, nrm, col, uv, rows, cols)



	var sv: = PackedVector3Array()
	var sn: = PackedVector3Array()
	var sc: = PackedColorArray()
	var suv: = PackedVector2Array()
	var sidx: = PackedInt32Array()
	var sk: = Vector2(dr.randf() * TAU, dr.randf() * TAU)
	for k in cols:
		var kk: = k % segs
		var a: = TAU * float(kk) / float(segs)
		var row: = _rick_row(ts, 0.3)
		var p: = _rick_lerp3(pos, cols, kk, row)
		var q: = _rick_lerp3(nrm, cols, kk, row).normalized()
		var foot: = _rick_lerp3(pos, cols, kk, float(rows - 1))
		var out: = Vector3(foot.x - mc.x, 0.0, foot.z - mc.y).normalized()
		var reach: = 0.32 + 0.14 * sin(3.0 * a + sk.x) + 0.07 * sin(7.0 * a + sk.y)
		var cc: = _rick_lerpc(col, cols, kk, row)
		var pts: = [p - q * 0.012, foot + out * (reach * 0.4) + Vector3(0.0, 0.06, 0.0), 
			foot + out * reach + Vector3(0.0, 0.018, 0.0)]
		var vv: = [0.0, 0.25, 0.49]
		for r in 3:
			sv.append(pts[r])
			sn.append(q.lerp(Vector3.UP, 0.45 + 0.2 * float(r)).normalized())
			sc.append(cc)
			suv.append(Vector2(sk.x + float(k) / float(segs) * TAU * big / RICK_TILE, float(vv[r])))
	_rick_strip(sidx, 0, cols, 3)
	_rick_bulk(_pd_tool(ck, "rick_fringe"), sv, sn, sc, suv, sidx)
	_rick_strewn(ck, mc, big, hh, f2, near, ramming, dr)

	var pb3: = Basis(Vector3.UP, dr.randf() * TAU) * Basis(Vector3.RIGHT, dr.randf_range(0.12, 0.3))
	_rbox(_pd_tool(ck, "vc"), pb3, Vector3(mc.x, hh * 0.75, mc.y), 
		Vector3(0.11, 0.11, dr.randf_range(1.4, 2.0)), Color(0.15, 0.13, 0.1))

	var top: = pr.size.y
	var nf: = 10 if ramming else 20 + int(24.0 * near)
	for i in nf:
		var a3: = dr.randf() * TAU
		var y2: = dr.randf_range(0.3, top * 0.9)
		var rr2: = rad * (0.95 - 0.6 * (y2 / top) * (y2 / top))
		var start: = Vector3(pr.c.x + cos(a3) * rr2, y2, pr.c.y + sin(a3) * rr2)
		var sz3: = Vector3(dr.randf_range(0.15, 0.35), dr.randf_range(0.25, 0.55), 
			dr.randf_range(0.03, 0.06))
		_fly_add(fly, "rick_down", _flight(start, Basis(Vector3.UP, a3), sz3, 
			HAY.lightened(dr.randf_range(-0.12, 0.15)), ck, at, f2, near, ramming, 1.6, dr))
	if _winter:
		for i in 4 + int(5.0 * near):
			var a4: = dr.randf() * TAU
			var start2: = Vector3(pr.c.x + cos(a4) * rad * 0.4, top * dr.randf_range(0.75, 0.95), 
				pr.c.y + sin(a4) * rad * 0.4)
			var s4: = dr.randf_range(0.2, 0.42)
			_fly_add(fly, "vc", _flight(start2, Basis(Vector3.UP, a4), Vector3(s4, s4 * 1.3, 0.06), 
				SNOW, ck, at, f2, near, ramming, 1.2, dr))






func _rick_card(cards: Dictionary, pc: Dictionary) -> void :
	var ck: Vector2i = pc.chunk
	if not cards.has(ck):
		cards[ck] = [PackedVector3Array(), PackedVector3Array(), PackedColorArray(), 
			PackedVector2Array(), PackedInt32Array()]
	var b: Array = cards[ck]
	var at: Vector3 = pc.c1
	var size: = maxf((pc.size as Vector3).x, (pc.size as Vector3).y) * 1.6
	var fwd: = Basis(pc.q1 as Quaternion) * Vector3.FORWARD
	var rot: = atan2(fwd.z, fwd.x)
	var h: = absf(fmod(at.x * 12.9898 + at.z * 78.233, 1.0))
	var ex: = Vector3(cos(rot), 0.0, sin(rot)) * size * 0.5
	var ez: = Vector3( - sin(rot), 0.0, cos(rot)) * size * 0.5
	var ctr: = Vector3(at.x, 0.02 + 0.006 * h, at.z)
	var u0: = 0.5 if h > 0.5 else 0.0
	var cc: = Color(0.3 + 0.45 * h, 0.2, 0.12 if _winter else 0.0, 0.95)


	var v: PackedVector3Array = b[0]
	var n: PackedVector3Array = b[1]
	var c: PackedColorArray = b[2]
	var uv: PackedVector2Array = b[3]
	var idx: PackedInt32Array = b[4]
	var b0: = v.size()
	var corners: = [ctr - ex - ez, ctr + ex - ez, ctr + ex + ez, ctr - ex + ez]
	var uvs: = [Vector2(u0, 0.5), Vector2(u0 + 0.5, 0.5), Vector2(u0 + 0.5, 1.0), Vector2(u0, 1.0)]
	for k in 4:
		v.append(corners[k])
		n.append(Vector3.UP)
		c.append(cc)
		uv.append(uvs[k])
	idx.append_array(PackedInt32Array([b0, b0 + 1, b0 + 2, b0, b0 + 2, b0 + 3]))
	cards[ck] = [v, n, c, uv, idx]






func _rick_strewn(ck: Vector2i, mc: Vector2, big: float, hh: float, f2: Vector2, near: float, 
		ramming: bool, dr: RandomNumberGenerator) -> void :
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var c: = PackedColorArray()
	var uv: = PackedVector2Array()
	var idx: = PackedInt32Array()
	var base_a: = atan2(f2.y, f2.x)
	var count: = 30 if ramming else 44 + int(30.0 * near)
	for i in count:
		var on_mound: = i < 12
		var a: = dr.randf() * TAU if on_mound else base_a + dr.randfn(0.0, 1.1)
		var dist: = big * dr.randf_range(0.0, 0.85) if on_mound\
		else big * dr.randf_range(0.8, 1.6 + 1.8 * near * dr.randf())
		var q: = mc + Vector2(cos(a), sin(a)) * dist

		var y: = 0.016 + 0.003 * float(i % 5)
		if on_mound:
			y += hh * sqrt(maxf(0.0, 1.0 - (dist / big) * (dist / big))) * 0.9
		var rot: = dr.randf() * TAU
		var ctr: = Vector3(q.x, y, q.y)



		var size: = dr.randf_range(0.22, 0.48)
		var ex: = Vector3(cos(rot), 0.0, sin(rot)) * size * 0.5 * dr.randf_range(1.0, 1.9)
		var ez: = Vector3( - sin(rot), 0.0, cos(rot)) * size * 0.5
		var u0: = 0.5 * float(i % 2)
		var uvs: = [Vector2(u0, 0.5), Vector2(u0 + 0.5, 0.5), Vector2(u0 + 0.5, 1.0), 
			Vector2(u0, 1.0)]


		var cc: = Color(dr.randf_range(0.3, 0.85), 0.25, dr.randf_range(0.15, 0.4) if _winter
			else 0.0, 0.95)
		var b0: = v.size()
		var corners: = [ctr - ex - ez, ctr + ex - ez, ctr + ex + ez, ctr - ex + ez]
		for k in 4:
			v.append(corners[k])
			n.append(Vector3.UP)
			c.append(cc)
			uv.append(uvs[k])
		idx.append_array(PackedInt32Array([b0, b0 + 1, b0 + 2, b0, b0 + 2, b0 + 3]))
	_rick_bulk(_pd_tool(ck, "rick_fringe"), v, n, c, uv, idx)




func _wood_down(pr: Prop, at: Vector3, f2: Vector2, near: float, ramming: bool, 
		fly: Dictionary) -> void :
	var dr: = _detail_rng(pr.c + Vector2(0.71, 0.23))
	var ck: = pr.chunk
	var vc: = _pd_tool(ck, "vc")
	var along: = Vector2( - pr.side.y, pr.side.x)
	var len: = maxf(pr.size.x, pr.size.z)
	var deep: = minf(pr.size.x, pr.size.z)
	var rc: = pr.c + f2 * dr.randf_range(0.15, 0.4)
	var rh: = dr.randf_range(0.22, 0.4) * (0.7 if ramming else 1.0)
	var rb: = Basis(Vector3.UP, atan2( - along.y, along.x) + dr.randf_range(-0.2, 0.2))
	_rbox(vc, rb, Vector3(rc.x, rh * 0.5, rc.y), Vector3(len * dr.randf_range(0.5, 0.8), rh, 
		deep * 0.9), Color(0.36, 0.27, 0.19))
	var base_a: = atan2(f2.y, f2.x)
	for i in 7 + int(9.0 * near):
		var ang: = base_a + dr.randf_range(-1.5, 1.5)
		var q: = pr.c + Vector2(cos(ang), sin(ang)) * dr.randf_range(0.5, 1.3 + 1.2 * near)
		_log(vc, q, 0.07 + (0.13 if dr.randf() < 0.25 else 0.0), dr.randf() * TAU, 
			dr.randf_range(0.7, 0.95), dr)
	for i in (2 if ramming else 4 + int(5.0 * near)):
		var start: = Vector3(pr.c.x + dr.randf_range(-0.3, 0.3), dr.randf_range(0.4, 1.0), 
			pr.c.y + dr.randf_range(-0.3, 0.3))
		_fly_add(fly, "vc", _flight(start, Basis(Vector3.UP, dr.randf() * TAU), 
			Vector3(0.14, dr.randf_range(0.7, 0.95), 0.14), 
			Color(0.34, 0.26, 0.18).lightened(dr.randf_range(-0.05, 0.08)), ck, at, f2, near, 
			ramming, 0.8, dr))
	if _winter:
		for i in 3:
			var q2: = rc + Vector2(dr.randf_range(-0.4, 0.4), dr.randf_range(-0.3, 0.3))
			_rbox(vc, Basis(Vector3.UP, dr.randf() * TAU), Vector3(q2.x, rh + 0.02, q2.y), 
				Vector3(dr.randf_range(0.25, 0.5), 0.05, dr.randf_range(0.2, 0.35)), SNOW)
		for i in 3:
			var q3: = pr.c + Vector2(dr.randf_range(-1.2, 1.2), dr.randf_range(-1.2, 1.2))
			_rbox(vc, Basis(Vector3.UP, dr.randf() * TAU), Vector3(q3.x, 0.03, q3.y), 
				Vector3(dr.randf_range(0.25, 0.5), 0.05, dr.randf_range(0.2, 0.35)), SNOW)





func _tuft(st: SurfaceTool, c: Vector3, size: Vector3, col: Color, q: Quaternion) -> void :
	var ground: = SNOW if _winter else Color(0.4, 0.38, 0.28)
	var edge: = col.lerp(ground, 0.65)
	var ax3: = Basis(q).y
	var ax: = Vector2(ax3.x, ax3.z)
	ax = ax.normalized() if ax.length_squared() > 0.0001 else Vector2.RIGHT
	var dr: = _detail_rng(Vector2(c.x, c.z) + Vector2(0.13, 0.77))
	var y: = 0.035
	var ctr: = Vector3(c.x, y + 0.006, c.z)
	var rim: = PackedVector3Array()
	for m in 8:
		var am: = TAU * float(m) / 8.0
		var k: = dr.randf_range(0.5, 1.0)
		var pt: = Vector2(c.x, c.z) + ax * (cos(am) * size.y * 0.6 * k)\
		+ Vector2( - ax.y, ax.x) * (sin(am) * size.x * 0.6 * k)
		rim.append(Vector3(pt.x, y, pt.y))
	for m in 8:
		_tri_s(st, ctr, rim[m], rim[(m + 1) % 8], Vector3.UP, Vector3.UP, Vector3.UP, col, edge, 
			edge)



func _log(st: SurfaceTool, q: Vector2, y: float, yaw: float, l: float, 
		dr: RandomNumberGenerator) -> void :
	var b: = Basis(Vector3.UP, yaw)
	var c: = Vector3(q.x, y, q.y)
	_rbox(st, b, c, Vector3(0.14, 0.14, l - 0.04), 
		Color(0.34, 0.26, 0.18).lightened(dr.randf_range(-0.06, 0.08)))
	var cut: = Color(0.62, 0.5, 0.36).darkened(dr.randf_range(0.0, 0.25))
	for s: float in [-1.0, 1.0]:
		_rbox(st, b, c + b.z * (s * (l * 0.5 - 0.01)), Vector3(0.13, 0.13, 0.02), cut)





const FARM_PROPS: = preload("res://scripts/world/farm_props.gd")
var farm_props: VillagePark = null


const FARM_BARN_H: = Vector2(3.7, 4.3)
const FARM_BARN_WOOD: = [Color(0.17, 0.14, 0.12), Color(0.3, 0.13, 0.1), Color(0.24, 0.22, 0.2), 
	Color(0.2, 0.16, 0.13)]

const FARM_DOOR: = [Color(0.44, 0.42, 0.38), Color(0.24, 0.32, 0.25), Color(0.46, 0.2, 0.15), 
	Color(0.4, 0.38, 0.33)]


const FARM_SMOKE: = 1.0









func _farm() -> void :
	var ps: = _v.point_sites if _v != null else null
	if ps == null or not PointSites.look:
		return
	for s: PointSites.Site in ps.sites:
		if s.kind != PointSites.Kind.ROCKS:
			continue
		var village_rng: = _rng
		_rng = RandomNumberGenerator.new()
		_rng.seed = hash([_seed, roundi(s.at.x * 10.0), roundi(s.at.y * 10.0), 64074])

		if s.barn.size.x > 0.0 and not s.barn_raised:
			_shed(s.barn, s.barn_front, true, true)
		for e: Array in s.ricks:
			var c: Vector2 = e[0]
			var rad: float = e[1]
			if _arena.ground_free(Rect2(c - Vector2(rad, rad) * 0.75, Vector2(rad, rad) * 1.5), 0.2):
				_rick_at(c, rad, _rng.randf_range(3.2, 4.1))
		if not s.woodpile.is_empty():
			var wr: Rect2 = s.woodpile[0]
			var side: Vector2 = s.woodpile[1]
			var size: = Vector3(wr.size.x, 1.1, wr.size.y)
			if _arena.ground_free(wr, 0.05):
				_woodpile_lay(wr.get_center(), size, side)
		var hc: = s.house.get_center()
		var b = _arena.building_at(Vector3(hc.x, 0.0, hc.y), 2.0)
		if b != null and _rng.randf() < FARM_SMOKE:
			_chimneys.append_array(b.chimneys)
		_rng = village_rng


		if farm_props == null:
			farm_props = FARM_PROPS.new()
			farm_props.name = "FarmProps"
			add_child(farm_props)
			farm_props.build_farm(_arena, s, _seed)
			if UserArgs.args.has("--sitelog"):
				print("[sitelog] %s: %s" % [s.letter, farm_props.summary()])




func _hay_door(st: SurfaceTool, c: Vector2, face: Vector2, r: Rect2, wh: float, col: Color, 
		dr: RandomNumberGenerator) -> void :

	var long_x: = r.size.x >= r.size.y
	var along: = Vector3(1, 0, 0) if long_x else Vector3(0, 0, 1)
	var across: = Vector3(0, 0, 1) if long_x else Vector3(1, 0, 0)
	var half: = (r.size.x if long_x else r.size.y) * 0.5
	var e: = 1.0 if dr.randf() < 0.5 else -1.0
	var n: = along * e
	var o: = Vector3(c.x, 0.0, c.y) + n * (half + 0.03)
	var w: = 1.25
	var h: = 1.15
	var y: = wh + 0.12

	for s: float in [-1.0, 1.0]:
		_obox(st, o + across * (s * (w * 0.5 + 0.06)) + Vector3(0, y + h * 0.5, 0), across, n, 0.1, 
			h + 0.12, 0.08, col.darkened(0.3))
	_obox(st, o + Vector3(0, y + h + 0.05, 0), across, n, w + 0.24, 0.1, 0.08, col.darkened(0.3))
	_obox(st, o + Vector3(0, y + h * 0.5, 0) + n * 0.02, across, n, w, h, 0.04, col.darkened(0.12))
	_box(st, o + n * 0.45 + Vector3(0, y + h + 0.32, 0), 
		Vector3(absf(n.x) * 1.0 + absf(across.x) * 0.16, 0.16, absf(n.z) * 1.0 + absf(across.z) * 0.16), 
		col.darkened(0.35))







func _shed(r: Rect2, front: Vector2, barn: = false, farm: = false) -> void :
	var wh: = _rng.randf_range(2.9, 3.4) if barn else _rng.randf_range(2.2, 2.6)

	if farm:
		wh = _rng.randf_range(FARM_BARN_H.x, FARM_BARN_H.y)
	var c: = r.get_center()
	var id: = _arena.add_box(Vector3(c.x, 0.0, c.y), Vector3(r.size.x, wh, r.size.y), null, 
		{"dress": false, "fixed": true})
	_arena.reserve(r)
	sheds += 1
	shed_at.append(c)


	var pr: Prop = null
	var snap: = {}
	if sheds_break and id >= 0:
		pr = Prop.new()
		pr.kind = PropKind.SHED
		pr.c = c
		pr.rect = r
		pr.h = wh
		pr.box = id
		pr.barn = barn
		pr.chunk = _chunk_of(c)
		snap = _begin_prop(pr.chunk)





	var dr: = _detail_rng(c)
	var st: = _tool(c, "vc")
	var wall: = Color.WHITE
	var wall_key: = "vc"
	var timber: = barn or _rng.randf() < TIMBER_SHARE




	var boards: = SHED.on and photoreal() and not farm
	if timber:
		wall = TIMBER[_rng.randi() % TIMBER.size()]

		if farm:
			wall = FARM_BARN_WOOD[_rng.randi() % FARM_BARN_WOOD.size()]
		if boards:
			var spent: = SurfaceTool.new()
			spent.begin(Mesh.PRIMITIVE_TRIANGLES)
			_plank_box(spent, r, wh, wall)
		else:
			_plank_box(st, r, wh, wall)
	else:
		wall_key = "plaster_%d" % (_rng.randi() % BuildingGen.COUNTRY_WALL_FINISHES.size())
		if not boards:
			_box(_tool(c, wall_key), Vector3(c.x, wh * 0.5, c.y), Vector3(r.size.x, wh, r.size.y), 
				wall)



	var foot_h: = 0.5 if farm else 0.24
	var foot_col: = Color(0.4, 0.39, 0.37).lightened(dr.randf_range(-0.06, 0.05))



	if not (boards and SHED.finish):
		_box(st, Vector3(c.x, foot_h * 0.5, c.y), Vector3(r.size.x + (0.18 if farm else 0.08), foot_h, 
			r.size.y + (0.18 if farm else 0.08)), foot_col)
	if timber and not boards:

		for px: float in [r.position.x, r.end.x]:
			for pz: float in [r.position.y, r.end.y]:
				_box(st, Vector3(px, wh * 0.5, pz), Vector3(0.16, wh, 0.16), 
					wall.darkened(0.38))


	var face: = - front if _rng.randf() < 0.5 else front
	if farm:
		face = front
	var half_along: = (r.size.y if face.x != 0.0 else r.size.x) * 0.5
	var half_across: = (r.size.x if face.x != 0.0 else r.size.y) * 0.5
	var slide: = _rng.randf_range( - half_along * 0.4, half_along * 0.4)
	if farm:
		slide *= 0.35
	var dp: = c + face * (half_across + 0.02) + Vector2( - face.y, face.x) * slide
	var door_h: = 2.3 if barn else 1.9
	var door_w: = minf(1.7 if barn else 1.0, half_along * 1.4)
	if farm:
		door_h = minf(3.1, wh - 0.4)
		door_w = minf(3.4, half_along * 1.2)
	var door_col: = wall.darkened(0.42) if timber else Color(0.3, 0.24, 0.18)
	if farm:


		door_col = FARM_DOOR[_rng.randi() % FARM_DOOR.size()]
		var t2: = Vector2( - face.y, face.x)
		for k: float in [-1.0, 1.0]:
			_door(st, dp + t2 * (k * door_w * 0.25), face, door_h, door_w * 0.5 - 0.04, 
				door_col.darkened(0.05 * (k + 1.0)), dr)
		_hay_door(st, c, face, r, wh, door_col, dr)
	elif not boards:
		_door(st, dp, face, door_h, door_w, door_col, dr)

	if not boards and half_along > 1.3 and dr.randf() < 0.6:
		var wp: = c - face * (half_across + 0.02)\
		+ Vector2( - face.y, face.x) * dr.randf_range( - half_along * 0.35, half_along * 0.35)
		_window(st, wp, - face, wh, dr)
		if pr != null:
			pr.window = wp


	var long_x: = r.size.x >= r.size.y
	var span: = (r.size.y if long_x else r.size.x) + EAVE * 2.0
	var run: = (r.size.x if long_x else r.size.y) + GABLE_OUT * 2.0
	var rise: = span * _rng.randf_range(0.26, 0.38)
	var key: = "roof_%d" % int(SHED_ROOFS[_rng.randi() % SHED_ROOFS.size()])
	if farm:

		rise = span * _rng.randf_range(0.44, 0.54)
		key = "roof_%d" % int([3, 6, 8, 2][_rng.randi() % 4])
	var base: = Vector3(c.x, wh, c.y)
	if not boards:
		_gable(_tool(c, key), _tool(c, wall_key), base, long_x, run, span, rise, wall)
		_barge(st, base, long_x, run, span, rise, (wall if timber else TIMBER[1]).darkened(0.3))
	var cover: = 0.0
	if _winter:
		cover = _rng.randf_range(0.62, 0.9)
		if not boards:
			_gable_snow(_tool(c, "vc"), base, long_x, run, span, rise, dr, cover)
	if boards:
		var bi: Dictionary = SHED.build(self, r, c, wh, face, dp, door_w, door_h, long_x, run, span, rise)
		if pr != null:
			pr.finished = SHED.finish

		timber = true
		wall = bi.wall
		wall_key = "vc"
		key = bi.roof_key
		if pr != null and bi.window != Vector2.INF:
			pr.window = bi.window
	if pr != null:
		pr.timber = timber
		pr.wall = wall
		pr.wall_key = wall_key
		pr.roof_key = key
		pr.face = face
		pr.door = dp
		pr.door_h = door_h
		pr.door_w = door_w
		pr.door_col = door_col
		pr.long_x = long_x
		pr.run = run
		pr.span = span
		pr.rise = rise
		pr.cover = cover
		_end_prop(pr, snap)
		_add_prop(pr)





const EAVE: = 0.42
const GABLE_OUT: = 0.32




func _gable(roof: SurfaceTool, walls: SurfaceTool, base: Vector3, long_x: bool, 
		run: float, span: float, rise: float, wall: Color, only: = 0.0) -> void :
	var along: = Vector3(1, 0, 0) if long_x else Vector3(0, 0, 1)
	var across: = Vector3(0, 0, 1) if long_x else Vector3(1, 0, 0)
	var ridge0: = base + Vector3(0, rise, 0) - along * run * 0.5
	var ridge1: = base + Vector3(0, rise, 0) + along * run * 0.5


	var sides: Array = [-1.0, 1.0] if only == 0.0 else [only]
	for s: float in sides:
		var e0: = base + across * (s * span * 0.5) - along * run * 0.5 - Vector3(0, 0.08, 0)
		var e1: = base + across * (s * span * 0.5) + along * run * 0.5 - Vector3(0, 0.08, 0)
		var nrm: = (across * s * rise + Vector3(0, span * 0.5, 0)).normalized()
		_quad(roof, ridge0, ridge1, e1, e0, nrm, Color.WHITE)

		_quad(roof, e0, e1, e1 - Vector3(0, 0.07, 0), e0 - Vector3(0, 0.07, 0), 
			across * s, Color.WHITE)

		var w0: = base + across * (s * (span * 0.5 - EAVE)) - along * run * 0.5
		var w1: = base + across * (s * (span * 0.5 - EAVE)) + along * run * 0.5
		_quad(walls, e0 - Vector3(0, 0.07, 0), e1 - Vector3(0, 0.07, 0), w1, w0, 
			Vector3.DOWN, wall.darkened(0.45))
	if only != 0.0:
		return

	for s: float in [-1.0, 1.0]:
		var o: = base + along * (s * (run * 0.5 - GABLE_OUT))
		_gable_end(walls, o, across, span * 0.5 - EAVE, span, rise, along * s, 
			wall.darkened(0.08))








func _gable_end(st: SurfaceTool, o: Vector3, across: Vector3, half_w: float, span: float, 
		rise: float, nrm: Vector3, col: Color) -> void :


	var side: = rise - (rise + 0.08) * half_w / maxf(span * 0.5, 0.01) - 0.03
	var l0: = o - across * half_w
	var r0: = o + across * half_w
	var peak: = o + Vector3(0.0, rise - 0.03, 0.0)
	_tri(st, l0, r0, peak, nrm, col)
	if side > 0.0:
		_tri(st, r0, r0 + Vector3(0.0, side, 0.0), peak, nrm, col)
		_tri(st, l0, peak, l0 + Vector3(0.0, side, 0.0), nrm, col)




func _barge(st: SurfaceTool, base: Vector3, long_x: bool, run: float, span: float, 
		rise: float, col: Color, only: = 0.0) -> void :
	var along: = Vector3(1, 0, 0) if long_x else Vector3(0, 0, 1)
	var across: = Vector3(0, 0, 1) if long_x else Vector3(1, 0, 0)
	var drop: = Vector3(0, 0.17, 0)
	var sides: Array = [-1.0, 1.0] if only == 0.0 else [only]
	for e: float in [-1.0, 1.0]:
		var out: = along * (e * (run * 0.5 + 0.012))
		var ridge: = base + Vector3(0, rise, 0) + out
		for s: float in sides:
			var eave: = base + across * (s * span * 0.5) + out - Vector3(0, 0.08, 0)
			_quad(st, ridge, eave, eave - drop, ridge - drop, along * e, col)





func _gable_snow(st: SurfaceTool, base: Vector3, long_x: bool, run: float, span: float, 
		rise: float, dr: RandomNumberGenerator, cover: float, only: = 0.0) -> void :
	var along: = Vector3(1, 0, 0) if long_x else Vector3(0, 0, 1)
	var across: = Vector3(0, 0, 1) if long_x else Vector3(1, 0, 0)


	var lift: = Vector3(0, 0.05, 0)
	var segs: = maxi(3, int(ceil(run / 1.1)))
	var sides: Array = [-1.0, 1.0] if only == 0.0 else [only]
	for s: float in sides:
		var nrm: = (across * s * rise + Vector3(0, span * 0.5, 0)).normalized()
		var covers: = PackedFloat32Array()
		for k in segs + 1:
			covers.append(clampf(cover + dr.randf_range(-0.16, 0.08), 0.35, 0.97))
		for k in segs:
			var t0: = - run * 0.5 + 0.05 + (run - 0.1) * float(k) / float(segs)
			var t1: = - run * 0.5 + 0.05 + (run - 0.1) * float(k + 1) / float(segs)
			var r0: = base + Vector3(0, rise, 0) + along * t0 + lift
			var r1: = base + Vector3(0, rise, 0) + along * t1 + lift
			var e0: = r0.lerp(base + across * (s * span * 0.5) + along * t0
				- Vector3(0, 0.08, 0) + lift, covers[k])
			var e1: = r1.lerp(base + across * (s * span * 0.5) + along * t1
				- Vector3(0, 0.08, 0) + lift, covers[k + 1])
			_quad(st, r0, r1, e1, e0, nrm, SNOW)




func _door(st: SurfaceTool, p2: Vector2, face: Vector2, h: float, w: float, col: Color, 
		dr: RandomNumberGenerator) -> void :
	var n: = Vector3(face.x, 0.0, face.y)
	var t: = Vector3( - face.y, 0.0, face.x)
	var o: = Vector3(p2.x, 0.0, p2.y)
	var frame: = col.darkened(0.25)
	for s: float in [-1.0, 1.0]:
		_obox(st, o + t * (s * (w * 0.5 + 0.05)) + Vector3(0, h * 0.5, 0) + n * 0.03, 
			t, n, 0.1, h, 0.06, frame)
	_obox(st, o + Vector3(0, h + 0.05, 0) + n * 0.03, t, n, w + 0.2, 0.1, 0.06, frame)
	var boards: = maxi(3, int(round(w / 0.24)))
	var bw: = w / float(boards)
	for k in boards:
		var x: = - w * 0.5 + bw * (float(k) + 0.5)
		_obox(st, o + t * x + Vector3(0, h * 0.5, 0) + n * 0.015, t, n, bw - 0.014, h, 0.03, 
			col.lightened(dr.randf_range(-0.07, 0.06)))
	var rail: = col.darkened(0.14)
	for y: float in [h * 0.2, h * 0.8]:
		_obox(st, o + Vector3(0, y, 0) + n * 0.045, t, n, w * 0.92, 0.11, 0.03, rail)
	var a: = o + t * ( - w * 0.4) + Vector3(0, h * 0.24, 0) + n * 0.05
	var b: = o + t * (w * 0.4) + Vector3(0, h * 0.76, 0) + n * 0.05
	var up: = (b - a).cross(n).normalized() * 0.055
	_quad(st, a - up, b - up, b + up, a + up, n, rail)



func _window(st: SurfaceTool, p2: Vector2, face: Vector2, wh: float, 
		dr: RandomNumberGenerator) -> void :
	var n: = Vector3(face.x, 0.0, face.y)
	var t: = Vector3( - face.y, 0.0, face.x)
	var o: = Vector3(p2.x, 0.0, p2.y)
	var y: = minf(wh * 0.62, wh - 0.45)
	var w: = dr.randf_range(0.5, 0.75)
	var h: = w * dr.randf_range(0.7, 0.9)
	var frame: = Color(0.62, 0.6, 0.55).darkened(dr.randf_range(0.0, 0.25))
	_obox(st, o + Vector3(0, y, 0) + n * 0.02, t, n, w + 0.12, h + 0.12, 0.04, frame)
	_obox(st, o + Vector3(0, y, 0) + n * 0.035, t, n, w, h, 0.02, Color(0.07, 0.08, 0.09))
	_obox(st, o + Vector3(0, y, 0) + n * 0.045, t, n, 0.05, h, 0.02, frame)
	_obox(st, o + Vector3(0, y - h * 0.5 - 0.07, 0) + n * 0.06, t, n, w + 0.2, 0.05, 0.12, 
		frame.darkened(0.2))




func _obox(st: SurfaceTool, c: Vector3, t: Vector3, n: Vector3, w: float, h: float, 
		d: float, col: Color) -> void :
	_box(st, c, Vector3(absf(t.x) * w + absf(n.x) * d, h, absf(t.z) * w + absf(n.z) * d), col)




func _detail_rng(at: Vector2) -> RandomNumberGenerator:
	var r: = RandomNumberGenerator.new()
	r.seed = hash(Vector3i(roundi(at.x * 8.0), roundi(at.y * 8.0), _seed))
	return r


func _woodpile_by(shed: Rect2, front: Vector2) -> void :
	var c: = shed.get_center()
	var side: = Vector2( - front.y, front.x) * (1.0 if _rng.randf() < 0.5 else -1.0)
	var out: = (shed.size.x if side.x != 0.0 else shed.size.y) * 0.5 + 0.55
	var p: = c + side * out
	var len: = _rng.randf_range(2.2, 3.2)
	var size: = Vector3(0.9, 1.1, len) if side.x != 0.0 else Vector3(len, 1.1, 0.9)
	var r: = Rect2(p.x - size.x * 0.5, p.y - size.z * 0.5, size.x, size.z)
	if not _arena.ground_free(r, 0.1):
		return
	_woodpile_lay(p, size, side)




func _woodpile_lay(p: Vector2, size: Vector3, side: Vector2) -> void :
	var r: = Rect2(p.x - size.x * 0.5, p.y - size.z * 0.5, size.x, size.z)
	var len: = maxf(size.x, size.z)
	var id: = _arena.add_box(Vector3(p.x, 0.0, p.y), size, null, {"dress": false, "fixed": true})
	_arena.reserve(r)
	woodpiles += 1
	var pr: Prop = null
	var snap: = {}
	if sheds_break and id >= 0:
		pr = Prop.new()
		pr.kind = PropKind.WOOD
		pr.c = p
		pr.rect = r
		pr.h = size.y
		pr.box = id
		pr.side = side
		pr.size = size
		pr.chunk = _chunk_of(p)
		snap = _begin_prop(pr.chunk)
	var st: = _tool(p, "vc")
	_box(st, Vector3(p.x, 0.55, p.y), size, Color(0.36, 0.27, 0.19))

	for k in 12:
		var t: = _rng.randf_range(-0.45, 0.45)
		var y: = _rng.randf_range(0.15, 0.95)
		var q: = p + side * 0.46 + Vector2( - side.y, side.x) * (t * len)
		_box(st, Vector3(q.x, y, q.y), Vector3(0.16, 0.16, 0.16), 
			Color(0.62, 0.5, 0.36).darkened(_rng.randf_range(0.0, 0.3)))
	if _winter:
		_box(st, Vector3(p.x, 1.12, p.y), Vector3(size.x + 0.06, 0.06, size.z + 0.06), SNOW)
	if pr != null:
		_end_prop(pr, snap)
		_add_prop(pr)




func _rick_in(g: VillagePlan.Garden) -> void :
	var r: = g.rect
	var rad: = _rng.randf_range(1.5, 2.1)
	if r.size.x < rad * 2.0 + 2.0 or r.size.y < rad * 2.0 + 2.0:
		return
	var back: = r.get_center() - g.front * ((r.size.y if g.front.x == 0.0 else r.size.x) * 0.5
		- rad - 1.5)
	var side: = Vector2( - g.front.y, g.front.x)
	var along: = (r.size.x if g.front.x == 0.0 else r.size.y) * 0.5 - rad - 1.0
	var c: = back + side * _rng.randf_range( - along, along)
	var rr: = Rect2(c.x - rad * 0.75, c.y - rad * 0.75, rad * 1.5, rad * 1.5)
	if not _arena.ground_free(rr, 0.2):
		return
	_rick_at(c, rad, _rng.randf_range(3.0, 3.9))








static var old_rick_body: = UserArgs.args.has("--oldrickbody")
const RICK_BODY: = 0.97
static var rick_bodies: = 0

func _rick_body(c: Vector2, rad: float, h: float) -> StaticBody3D:
	if old_rick_body:
		return null
	var b: = StaticBody3D.new()
	b.name = "RickBody"
	b.collision_layer = Soldier.LAYER_WORLD
	b.collision_mask = 0
	var cyl: = CylinderShape3D.new()
	cyl.radius = rad * RICK_BODY
	cyl.height = h
	var cs: = CollisionShape3D.new()
	cs.shape = cyl
	cs.position = Vector3(0.0, h * 0.5, 0.0)
	b.add_child(cs)
	b.position = Vector3(c.x, 0.0, c.y)
	add_child(b)
	rick_bodies += 1
	return b




func _rick_at(c: Vector2, rad: float, h: float) -> void :
	var rr: = Rect2(c.x - rad * 0.75, c.y - rad * 0.75, rad * 1.5, rad * 1.5)


	if photoreal() and not real_east_ricks:
		_arena.reserve(rr)
		for _k in 12:
			_rng.randf()
		return
	var id: = _arena.add_box(Vector3(c.x, 0.0, c.y), Vector3(rad * 1.5, h * 0.72, rad * 1.5), 
		null, {"dress": false, "fixed": true})
	_arena.reserve(rr)
	ricks += 1
	rick_at.append(c)



	for _k in 12:
		_rng.randf()
	var pr: Prop = null
	var snap: = {}
	if sheds_break and id >= 0:
		pr = Prop.new()
		pr.kind = PropKind.RICK
		pr.c = c
		pr.rect = rr
		pr.h = h * 0.72
		pr.box = id
		pr.rad = rad
		pr.body = _rick_body(c, rad, h * 0.72) if id >= 0 else null

		pr.size = Vector3(rad, h * 1.2, rad)
		pr.chunk = _chunk_of(c)
		snap = _begin_prop(pr.chunk)
	if old_rick or not _rick_plates():
		_rick_mesh(_tool(c, "hay"), Vector3(c.x, 0.0, c.y), rad, h, _detail_rng(c))
	else:
		_rick_real(c, rad, h, _detail_rng(c))
	if pr != null:
		_end_prop(pr, snap)
		_add_prop(pr)










func _rick_mesh(st: SurfaceTool, at: Vector3, rad: float, h: float, 
		dr: RandomNumberGenerator) -> void :



	h *= 1.2
	var prof: = [Vector2(0.84, 0.0), Vector2(0.95, 0.07), Vector2(1.02, 0.17), 
		Vector2(1.04, 0.28), Vector2(1.0, 0.4), Vector2(0.91, 0.51), 
		Vector2(0.78, 0.62), Vector2(0.62, 0.72), Vector2(0.45, 0.81), 
		Vector2(0.28, 0.89), Vector2(0.12, 0.955), Vector2(0.0, 1.0)]
	var segs: = 28
	var ph: = Vector3(dr.randf() * TAU, dr.randf() * TAU, dr.randf() * TAU)
	var lean: = Vector2(dr.randf_range(-1.0, 1.0), dr.randf_range(-1.0, 1.0)).normalized()\
	* dr.randf_range(0.03, 0.1) * h


	var weather: = dr.randf_range(0.1, 0.25)
	var snow_at: = dr.randf_range(0.7, 0.8)
	var streak: = PackedFloat32Array()
	for k in segs:
		streak.append(dr.randf_range(-1.0, 1.0))
	var grid: Array = []
	for j in prof.size():
		var p: Vector2 = prof[j]
		var pa: Vector2 = prof[maxi(j - 1, 0)]
		var pb: Vector2 = prof[mini(j + 1, prof.size() - 1)]

		var tg: = Vector2((pb.x - pa.x) * rad, (pb.y - pa.y) * h)
		var n2: = Vector2(tg.y, - tg.x).normalized()
		if j == prof.size() - 1:
			n2 = Vector2(0.0, 1.0)
		var ring: Array = []
		for k in segs:
			var a: = TAU * float(k) / float(segs)

			var wob: = 1.0 + 0.045 * sin(3.0 * a + ph.x) + 0.03 * sin(5.0 * a + ph.y)\
			+ 0.018 * sin(8.0 * a + ph.z)
			var rr: = p.x * rad * wob
			var pos: = at + Vector3(cos(a) * rr + lean.x * p.y * p.y, p.y * h, 
				sin(a) * rr + lean.y * p.y * p.y)
			var nrm: = Vector3(cos(a) * n2.x, n2.y, sin(a) * n2.x).normalized()
			var sv: = streak[k] * 0.5 + streak[(k + 1) % segs] * 0.25\
			+ streak[(k + segs - 1) % segs] * 0.25
			var col: = HAY.lerp(Color(0.45, 0.39, 0.3), weather * clampf(0.4 + p.y, 0.0, 1.0))
			col = col.lightened(0.14 * sv) if sv > 0.0 else col.darkened(-0.22 * sv)
			if p.y < 0.12:
				col = col.darkened(0.3 * (1.0 - p.y / 0.12))
			if _winter:

				var line: = snow_at + 0.06 * sin(2.0 * a + ph.y) + 0.03 * sv
				var ks: = clampf((p.y - line) / 0.07 + 0.5, 0.0, 1.0)
				col = col.lerp(SNOW.darkened(0.1 * (1.0 - clampf(n2.y, 0.0, 1.0))), ks)
			ring.append([pos, nrm, col])
		grid.append(ring)
	for j in prof.size() - 1:
		for k in segs:
			var k1: = (k + 1) % segs
			var v00: Array = grid[j][k]
			var v01: Array = grid[j][k1]
			var v10: Array = grid[j + 1][k]
			var v11: Array = grid[j + 1][k1]
			_tri_s(st, v00[0], v01[0], v11[0], v00[1], v01[1], v11[1], v00[2], v01[2], v11[2])
			_tri_s(st, v00[0], v11[0], v10[0], v00[1], v11[1], v10[1], v00[2], v11[2], v10[2])

	var hay_st: = st
	st = _tool(Vector2(at.x, at.z), "vc")
	var top: = at + Vector3(lean.x, h, lean.y)
	var tip: = Vector3(lean.x * 0.15, dr.randf_range(0.5, 1.0), lean.y * 0.15)
	var pole: = Color(0.24, 0.2, 0.16)
	for k in 6:
		var a0: = TAU * float(k) / 6.0
		var a1: = TAU * float(k + 1) / 6.0
		var o0: = Vector3(cos(a0), 0.0, sin(a0)) * 0.05
		var o1: = Vector3(cos(a1), 0.0, sin(a1)) * 0.05
		_quad(st, top + o0 - Vector3(0, 0.3, 0), top + o1 - Vector3(0, 0.3, 0), 
			top + o1 + tip, top + o0 + tip, 
			Vector3(cos((a0 + a1) * 0.5), 0.0, sin((a0 + a1) * 0.5)), pole)

	st = hay_st
	var skirt: = STRAW.darkened(0.18).lerp(Color(0.44, 0.4, 0.33), 0.3)
	if _winter:
		skirt = skirt.lerp(SNOW, 0.35)
	var outer: = PackedFloat32Array()
	for k in segs:
		outer.append(rad * dr.randf_range(1.1, 1.34))
	var p0: Vector2 = prof[0]
	for k in segs:
		var k1: = (k + 1) % segs
		var a0: = TAU * float(k) / float(segs)
		var a1: = TAU * float(k1) / float(segs)
		var i0: = at + Vector3(cos(a0) * p0.x * rad * 0.97, 0.04, sin(a0) * p0.x * rad * 0.97)
		var i1: = at + Vector3(cos(a1) * p0.x * rad * 0.97, 0.04, sin(a1) * p0.x * rad * 0.97)
		var q0: = at + Vector3(cos(a0) * outer[k], 0.02, sin(a0) * outer[k])
		var q1: = at + Vector3(cos(a1) * outer[k1], 0.02, sin(a1) * outer[k1])
		_quad(st, i0, i1, q1, q0, Vector3.UP, skirt.lightened(0.04 * float(k % 2)))




class RickShape:
	var at: = Vector3.ZERO
	var rad: = 1.8
	var h: = 4.2

	var foot: = 0.85

	var belly: = 0.3


	var shoulder: = 2.0
	var crown: = 1.6
	var lean: = Vector2.ZERO

	var slump: = 0.0
	var slump_a: = 0.0



	var bite: = false
	var bite_a: = 0.0
	var bite_w: = 0.5
	var bite_top: = 0.3
	var bite_d: = 0.4
	var noise: FastNoiseLite = null



	func r(t: float) -> float:
		if t <= belly:
			var s: = t / belly
			return lerpf(foot, 1.0, 1.0 - (1.0 - s) * (1.0 - s))
		var u: = clampf((t - belly) / (1.0 - belly), 0.0, 1.0)
		return pow(maxf(0.0, 1.0 - pow(u, shoulder)), 1.0 / crown)



	func bitten(a: float, t: float) -> float:
		if not bite:
			return 0.0
		var m: = clampf(1.0 - absf(wrapf(a - bite_a, - PI, PI)) / bite_w, 0.0, 1.0)
		return m * m * (3.0 - 2.0 * m) * (1.0 - smoothstep(bite_top - 0.015, bite_top + 0.01, t))


	func point(a: float, t: float) -> Vector3:
		var ca: = cos(a)
		var sa: = sin(a)
		var rr: = r(t) * rad
		var y: = t * h
		var px: = ca * rr
		var pz: = sa * rr


		var calm: = 1.0 - smoothstep(0.8, 0.97, t)
		rr += calm * (noise.get_noise_3d(px * 1.2, y, pz * 1.2) * 0.11
			+ noise.get_noise_3d(px * 3.1 + 31.0, y * 2.6, pz * 3.1) * 0.04)
		rr *= 1.0 + slump * cos(a - slump_a) * exp( - pow((t - 0.3) / 0.25, 2.0))
		var b: = bitten(a, t)
		if b > 0.0:

			rr -= b * (bite_d + noise.get_noise_3d(px * 4.0 + 7.0, y * 4.0, pz * 4.0) * 0.07)
		rr = maxf(rr, 0.0)
		return at + Vector3(ca * rr + lean.x * t * t, y, sa * rr + lean.y * t * t)









func _rick_real(c: Vector2, rad: float, h: float, dr: RandomNumberGenerator) -> void :

	h *= 1.2
	var sh: = RickShape.new()
	sh.at = Vector3(c.x, 0.0, c.y)
	sh.rad = rad
	sh.h = h
	sh.foot = dr.randf_range(0.8, 0.9)
	sh.belly = dr.randf_range(0.24, 0.36)
	sh.shoulder = dr.randf_range(1.7, 2.5)
	sh.crown = dr.randf_range(1.45, 1.9)
	sh.lean = Vector2(dr.randf_range(-1.0, 1.0), dr.randf_range(-1.0, 1.0)).normalized()\
	* dr.randf_range(0.03, 0.08) * h
	sh.slump = dr.randf_range(0.02, 0.08)
	sh.slump_a = dr.randf() * TAU
	sh.bite = dr.randf() < 0.38
	sh.bite_a = dr.randf() * TAU
	sh.bite_w = dr.randf_range(0.4, 0.65)


	sh.bite_top = dr.randf_range(0.26, 0.38)
	sh.bite_d = dr.randf_range(0.42, 0.7)
	if rick_test:
		sh.bite = true
		sh.bite_a = PI * 0.25
	sh.noise = FastNoiseLite.new()
	sh.noise.seed = dr.randi()
	sh.noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	sh.noise.fractal_type = FastNoiseLite.FRACTAL_NONE
	sh.noise.frequency = 1.0
	var segs: = RICK_SEGS
	var cols: = segs + 1
	var arc: = _rick_arc(sh)
	var ts: = _rick_rings(sh, arc, 26)
	var rows: = ts.size()

	var pos: = PackedVector3Array()
	pos.resize(rows * cols)
	for j in rows:
		for k in cols:
			pos[j * cols + k] = sh.point(TAU * float(k % segs) / float(segs), ts[j])
	var nrm: = _rick_normals(pos, rows, cols, sh.at)
	var u_tiles: = float(maxi(4, roundi(TAU * rad / RICK_TILE)))
	var uv: = PackedVector2Array()
	uv.resize(rows * cols)
	for k in cols:
		var down: = 0.0
		for j in rows:
			if j > 0:
				down += pos[j * cols + k].distance_to(pos[(j - 1) * cols + k])
			uv[j * cols + k] = Vector2(float(k) / float(segs) * u_tiles, down / RICK_TILE)


	var snow_t: = PackedFloat32Array()
	if _winter:
		var at0: = dr.randf_range(0.7, 0.79)
		var ph: = Vector2(dr.randf() * TAU, dr.randf() * TAU)
		for k in segs:
			var a: = TAU * float(k) / float(segs)
			snow_t.append(at0 + 0.045 * sin(2.0 * a + ph.x) + 0.03 * sin(3.0 * a + ph.y)
				+ 0.02 * sh.noise.get_noise_2d(cos(a) * 2.0 + 90.0, sin(a) * 2.0))
		snow_t.append(snow_t[0])
	var ws: = RICK_WEATHER.normalized()
	var col: = PackedColorArray()
	col.resize(rows * cols)
	for j in rows:
		var t: = ts[j]
		for k in cols:
			var a: = TAU * float(k % segs) / float(segs)
			var n: = nrm[j * cols + k]
			var b: = sh.bitten(a, t)


			var wv: = 0.6 + 0.2 * t + 0.14 * maxf(0.0, Vector2(cos(a), sin(a)).dot(ws)) - 0.62 * b
			var damp: = clampf(1.0 - t / 0.09, 0.0, 1.0) * 0.8\
			+ b * clampf(1.0 - t / 0.12, 0.0, 1.0) * 0.25
			var snow: = 0.0
			if _winter:


				snow = clampf((n.y - 0.25) * 2.2, 0.0, 1.0) * smoothstep(0.22, 0.6, t) * 0.62
				snow = maxf(snow, 0.62 * smoothstep(snow_t[k] - 0.2, snow_t[k], t))
			var ao: = 1.0 - 0.32 * clampf(1.0 - t / 0.05, 0.0, 1.0)\
			- 0.5 * b * smoothstep(sh.bite_top - 0.14, sh.bite_top, t)
			col[j * cols + k] = Color(clampf(wv, 0.0, 1.0), clampf(damp, 0.0, 1.0), snow, 
				clampf(ao, 0.0, 1.0))
	var body: = _tool(c, "rick")
	_rick_grid(body, pos, nrm, col, uv, rows, cols)
	var apex: = sh.point(0.0, 1.0)
	var top: = apex
	if _winter:
		top = _rick_snow(body, sh, pos, nrm, ts, cols, snow_t, u_tiles, dr)
	_rick_fringe(_tool(c, "rick_fringe"), sh, arc, pos, nrm, col, ts, cols, snow_t, top, dr)
	_rick_pole(_tool(c, "vc"), apex, dr)
	if dr.randf() < 0.2 or rick_test:
		_rick_riders(_tool(c, "vc"), apex, pos, nrm, ts, cols, dr)




func _rick_arc(sh: RickShape) -> PackedFloat32Array:
	var cum: = PackedFloat32Array([0.0])
	var prev: = Vector2(sh.r(0.0) * sh.rad, 0.0)
	for i in range(1, 161):
		var t: = float(i) / 160.0
		var p: = Vector2(sh.r(t) * sh.rad, t * sh.h)
		cum.append(cum[i - 1] + p.distance_to(prev))
		prev = p
	return cum



func _rick_t_at(arc: PackedFloat32Array, m: float) -> float:
	var n: = arc.size() - 1
	m = clampf(m, 0.0, arc[n])
	var lo: = 0
	var hi: = n
	while hi - lo > 1:
		var mid: = (lo + hi) >> 1
		if arc[mid] <= m:
			lo = mid
		else:
			hi = mid
	var span: = maxf(arc[hi] - arc[lo], 1e-06)
	return (float(lo) + (m - arc[lo]) / span) / float(n)



func _rick_arc_at(arc: PackedFloat32Array, t: float) -> float:
	var n: = arc.size() - 1
	var f: = clampf(t, 0.0, 1.0) * float(n)
	var i: = mini(int(f), n - 1)
	return lerpf(arc[i], arc[i + 1], f - float(i))




func _rick_rings(sh: RickShape, arc: PackedFloat32Array, n: int) -> PackedFloat32Array:
	var ts: Array[float] = []
	var total: = arc[arc.size() - 1]
	for j in n + 1:
		ts.append(_rick_t_at(arc, total * (1.0 - float(j) / float(n))))
	ts[0] = 1.0
	ts[n] = 0.0
	if sh.bite:
		for e in [sh.bite_top - 0.015, sh.bite_top + 0.01]:
			var keep: Array[float] = []
			for t in ts:
				if absf(t - e) > 0.008:
					keep.append(t)
			keep.append(e)
			ts = keep
		ts.sort()
		ts.reverse()
	return PackedFloat32Array(ts)




func _rick_row(ts: PackedFloat32Array, t: float) -> float:
	var last: = ts.size() - 1
	for j in last:
		if t >= ts[j + 1]:
			return float(j) + clampf((ts[j] - t) / maxf(ts[j] - ts[j + 1], 1e-06), 0.0, 1.0)
	return float(last)




func _rick_lerp3(g: PackedVector3Array, cols: int, k: int, row: float) -> Vector3:
	var last: = floori(float(g.size()) / float(cols)) - 1
	var j: = mini(int(row), last)
	return g[j * cols + k].lerp(g[mini(j + 1, last) * cols + k], row - float(j))



func _rick_bi3(g: PackedVector3Array, cols: int, kc: float, row: float) -> Vector3:
	var segs: = cols - 1
	var k0: = floori(kc)
	var f: = kc - float(k0)
	k0 = wrapi(k0, 0, segs)
	return _rick_lerp3(g, cols, k0, row).lerp(_rick_lerp3(g, cols, (k0 + 1) % segs, row), f)


func _rick_bic(g: PackedColorArray, cols: int, kc: float, row: float) -> Color:
	var segs: = cols - 1
	var k0: = floori(kc)
	var f: = kc - float(k0)
	k0 = wrapi(k0, 0, segs)
	return _rick_lerpc(g, cols, k0, row).lerp(_rick_lerpc(g, cols, (k0 + 1) % segs, row), f)


func _rick_lerpc(g: PackedColorArray, cols: int, k: int, row: float) -> Color:
	var last: = floori(float(g.size()) / float(cols)) - 1
	var j: = mini(int(row), last)
	return g[j * cols + k].lerp(g[mini(j + 1, last) * cols + k], row - float(j))





func _rick_normals(pos: PackedVector3Array, rows: int, cols: int, centre: Vector3) -> PackedVector3Array:
	var segs: = cols - 1
	var nrm: = PackedVector3Array()
	nrm.resize(rows * cols)
	for j in rows:
		var ju: = maxi(j - 1, 0)
		var jd: = mini(j + 1, rows - 1)
		for k in cols:
			var kk: = k % segs
			var ta: = pos[j * cols + (kk + 1) % segs] - pos[j * cols + (kk + segs - 1) % segs]
			var tt: = pos[ju * cols + kk] - pos[jd * cols + kk]
			var n: = tt.cross(ta)
			if n.length_squared() < 1e-10:
				var out: = pos[j * cols + kk] - centre
				n = Vector3.UP if j == 0 else Vector3(out.x, 0.0, out.z)
			nrm[j * cols + k] = n.normalized()
	return nrm





func _rick_grid(st: SurfaceTool, v: PackedVector3Array, n: PackedVector3Array, 
		c: PackedColorArray, uv: PackedVector2Array, rows: int, cols: int) -> void :
	var jm: = (rows - 1) >> 1
	var km: = (cols - 1) >> 1
	var i0: = jm * cols + km
	var a: = v[i0]
	var b: = v[i0 + 1]
	var cc: = v[i0 + cols + 1]
	var flip: = (b - a).cross(cc - a).dot(n[i0] + n[i0 + 1] + n[i0 + cols + 1]) > 0.0
	var idx: = PackedInt32Array()
	idx.resize((rows - 1) * (cols - 1) * 6)
	var w: = 0
	for j in rows - 1:
		for k in cols - 1:
			var i00: = j * cols + k
			var i01: = i00 + 1
			var i10: = i00 + cols
			var i11: = i10 + 1
			idx[w] = i00
			idx[w + 1] = i11 if flip else i01
			idx[w + 2] = i01 if flip else i11
			idx[w + 3] = i00
			idx[w + 4] = i10 if flip else i11
			idx[w + 5] = i11 if flip else i10
			w += 6
	_rick_bulk(st, v, n, c, uv, idx)







func _rick_bulk(st: SurfaceTool, v: PackedVector3Array, n: PackedVector3Array, 
		c: PackedColorArray, uv: PackedVector2Array, idx: PackedInt32Array) -> void :
	if idx.is_empty():
		return
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = c
	arr[Mesh.ARRAY_TEX_UV] = uv
	arr[Mesh.ARRAY_INDEX] = idx
	var tmp: = SurfaceTool.new()
	tmp.create_from_arrays(arr)
	tmp.deindex()
	if _tallying and st != _cur_st:
		_switch_st(st)


	if MeshRead.held_on:
		if MeshRead.append_arrays(st, tmp.commit_to_arrays(), Transform3D.IDENTITY):
			_emitted += idx.size()
	elif MeshRead.append(st, tmp.commit(), 0, Transform3D.IDENTITY):
		_emitted += idx.size()









func _rick_snow(st: SurfaceTool, sh: RickShape, pos: PackedVector3Array, nrm: PackedVector3Array, 
		ts: PackedFloat32Array, cols: int, snow_t: PackedFloat32Array, u_tiles: float, 
		dr: RandomNumberGenerator) -> Vector3:

	var share: = [1.0, 0.85, 0.7, 0.55, 0.42, 0.3, 0.2, 0.11, 0.05, 0.015, 0.0]
	var thick: = [1.0, 1.0, 0.98, 0.95, 0.9, 0.84, 0.76, 0.66, 0.5, 0.26, -0.04]
	var rows: = share.size()
	var segs: = cols - 1
	var deep: = dr.randf_range(0.08, 0.15)
	var lee: = dr.randf() * TAU
	var v: = PackedVector3Array()
	v.resize(rows * cols)
	var c: = PackedColorArray()
	c.resize(rows * cols)
	for i in rows:
		var s: = float(share[i])
		for k in cols:
			var a: = TAU * float(k % segs) / float(segs)
			var t: = lerpf(snow_t[k], 1.0, s)
			var row: = _rick_row(ts, t)
			var p: = _rick_lerp3(pos, cols, k % segs, row)
			var n: = _rick_lerp3(nrm, cols, k % segs, row).normalized()
			if i == 0:
				p = sh.point(0.0, 1.0)
				n = Vector3.UP
			var lump: = sh.noise.get_noise_3d(p.x * 3.4 + 50.0, p.y * 3.4, p.z * 3.4) * 0.6\
			+ sh.noise.get_noise_3d(p.x * 1.3 - 20.0, p.y * 1.3, p.z * 1.3) * 0.4
			var drift: = 1.0 + 0.3 * cos(a - lee)
			var th: = deep * float(thick[i]) * drift * (1.0 + 0.45 * lump)
			v[i * cols + k] = p + n * th


			var lie: = 1.0 - 0.4 * smoothstep(0.3, 0.0, s) + 0.05 * lump
			c[i * cols + k] = Color(0.0, 0.0, clampf(lie, 0.0, 1.0), 1.0)
	var n2: = _rick_normals(v, rows, cols, sh.at)
	var uv: = PackedVector2Array()
	uv.resize(rows * cols)
	for k in cols:
		var down: = 0.0
		for i in rows:
			if i > 0:
				down += v[i * cols + k].distance_to(v[(i - 1) * cols + k])
			uv[i * cols + k] = Vector2(float(k) / float(segs) * u_tiles, down / RICK_TILE)
	_rick_grid(st, v, n2, c, uv, rows, cols)
	return v[0]







func _rick_patches(v: PackedVector3Array, n: PackedVector3Array, c: PackedColorArray, 
		uv: PackedVector2Array, idx: PackedInt32Array, sh: RickShape, arc: PackedFloat32Array, 
		pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray, 
		ts: PackedFloat32Array, cols: int, snow_t: PackedFloat32Array, from_m: float, 
		top_m: float, per_m2: float, dr: RandomNumberGenerator) -> void :
	var segs: = cols - 1
	var vs: = [0.0, 0.25, 0.49]



	var round_m: = TAU * sh.rad
	var want: = int((top_m - from_m) * round_m / per_m2)
	var spots: Array[Vector2] = []
	var tries: = 0
	while spots.size() < want and tries < want * 12:
		tries += 1
		var q: = Vector2(dr.randf() * round_m, dr.randf_range(from_m, top_m))
		var free: = true
		for o in spots:
			var dx: = absf(q.x - o.x)
			if Vector2(minf(dx, round_m - dx) * 0.6, q.y - o.y).length() < 0.36:
				free = false
				break
		if free:
			spots.append(q)
	for spot in spots:
		var m0: = spot.y
		var span: = dr.randi_range(2, 10)
		var k0: = roundi(spot.x / round_m * float(segs)) - (span >> 1)

		if sh.bite and sh.bitten(TAU * float(k0 + (span >> 1)) / float(segs), 
				_rick_t_at(arc, m0)) > 0.2:
			continue
		var ln: = dr.randf_range(0.15, 0.4)
		var off: = dr.randf_range(0.015, 0.04)
		var bow: = dr.randf_range(-0.04, 0.06)

		var shear: = dr.randf_range(-0.9, 0.9)
		var u0: = dr.randf() * 4.0
		var dir: = 1.0 if dr.randf() < 0.5 else -1.0


		var tone: = dr.randf_range(-0.09, 0.09)
		var shade: = 1.0 - dr.randf_range(0.0, 0.07)

		var turn: = TAU * sh.r(_rick_t_at(arc, m0)) * sh.rad / RICK_TILE
		var base: = v.size()
		for i in span + 1:
			var x: = float(i) / float(span)
			var lens: = pow(sin(PI * x), 0.6)
			var kc: = float(k0 + i)
			var kk: = wrapi(k0 + i, 0, segs)
			var t_top: = _rick_t_at(arc, m0 + bow * sin(PI * x))
			if not snow_t.is_empty():


				t_top = minf(t_top, snow_t[kk] + 0.012)
			var l: = ln * lens + 0.015
			var m_top: = _rick_arc_at(arc, t_top)
			var rws: = [_rick_row(ts, t_top), _rick_row(ts, _rick_t_at(arc, m_top - l * 0.5)), 
				_rick_row(ts, _rick_t_at(arc, m_top - l))]
			var kcs: = [kc, kc + shear * 0.5 * lens, kc + shear * lens]
			var push: = [-0.012, off * 0.45 * lens, off * lens]
			for r in 3:
				var p: = _rick_bi3(pos, cols, kcs[r], rws[r])
				var q: = _rick_bi3(nrm, cols, kcs[r], rws[r]).normalized()


				var cc: = _rick_bic(col, cols, kcs[r], rws[r])
				cc.r = clampf(cc.r + tone, 0.0, 1.0)
				cc.a *= shade
				v.append(p + q * float(push[r]))
				n.append(q)
				c.append(cc)
				uv.append(Vector2(u0 + dir * x * float(span) / float(segs) * turn, float(vs[r])))
		_rick_strip(idx, base, span + 1, 3)












func _rick_fringe(st: SurfaceTool, sh: RickShape, arc: PackedFloat32Array, 
		pos: PackedVector3Array, nrm: PackedVector3Array, col: PackedColorArray, 
		ts: PackedFloat32Array, cols: int, snow_t: PackedFloat32Array, top: Vector3, 
		dr: RandomNumberGenerator) -> void :
	var segs: = cols - 1
	var total: = arc[arc.size() - 1]


	var top_m: = total * 0.9
	if not snow_t.is_empty():
		var lowest: = 1.0
		for t in snow_t:
			lowest = minf(lowest, t)
		top_m = _rick_arc_at(arc, lowest) + 0.1
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var c: = PackedColorArray()
	var uv: = PackedVector2Array()
	var idx: = PackedInt32Array()
	var vs: = [0.0, 0.25, 0.49]
	_rick_patches(v, n, c, uv, idx, sh, arc, pos, nrm, col, ts, cols, snow_t, 0.3, top_m, 0.62, dr)

	var base2: = v.size()
	var sk: = Vector3(dr.randf() * TAU, dr.randf() * TAU, dr.randf())
	var foot_turn: = float(maxi(4, roundi(TAU * sh.r(0.0) * sh.rad / RICK_TILE)))
	for k in cols:
		var kk: = k % segs
		var a: = TAU * float(kk) / float(segs)
		var out: = Vector3(cos(a), 0.0, sin(a))
		var row: = _rick_row(ts, 0.07)
		var p: = _rick_lerp3(pos, cols, kk, row)
		var q: = _rick_lerp3(nrm, cols, kk, row).normalized()
		var foot: = _rick_lerp3(pos, cols, kk, float(ts.size() - 1))
		var reach: = 0.3 + 0.12 * sin(3.0 * a + sk.x) + 0.06 * sin(8.0 * a + sk.y)
		var cc: = _rick_lerpc(col, cols, kk, row)
		cc.g = 0.55
		if _winter:
			cc.b = 0.35
		var pts: = [p - q * 0.012, foot + out * (reach * 0.45) + Vector3(0.0, 0.07, 0.0), 
			foot + out * reach + Vector3(0.0, 0.018, 0.0)]
		for r in 3:
			v.append(pts[r])
			n.append(q.lerp(Vector3.UP, 0.4 + 0.25 * float(r)).normalized())
			c.append(cc)
			uv.append(Vector2(sk.z + float(k) / float(segs) * foot_turn, float(vs[r])))
	_rick_strip(idx, base2, cols, 3)



	if snow_t.is_empty():
		var crown: = [0.9, 0.86, 0.78]
		var reach: = [0.995, 0.93, 0.83]
		for layer in 2:
			var base5: = v.size()
			var u0: = dr.randf() * 3.0
			var tilt: = dr.randf_range(-0.5, 0.5)
			for k in cols:
				var kk: = k % segs
				var a: = TAU * float(kk) / float(segs)
				var wob: = 0.025 * sin(3.0 * a + u0 * 2.0) + 0.015 * sin(7.0 * a + u0)
				var ts3: = [reach[0] if layer == 0 else crown[0], 
					(reach[1] if layer == 0 else crown[1]) + wob, 
					(reach[2] if layer == 0 else crown[2]) + wob * 1.5]
				var push: = [-0.008, 0.035, 0.055]
				for r in 3:
					var kc: = float(k) + tilt * float(r)
					var row: = _rick_row(ts, ts3[r])
					var q: = _rick_bi3(nrm, cols, kc, row).normalized()
					v.append(_rick_bi3(pos, cols, kc, row) + q * float(push[r]))
					n.append(q)
					var cc: = _rick_bic(col, cols, kc, row)
					cc.r = minf(cc.r + 0.05, 1.0)
					c.append(cc)
					uv.append(Vector2(u0 + float(k) / float(segs) * (5.0 if layer == 0 else 9.0), 
						float(vs[r])))
			_rick_strip(idx, base5, cols, 3)


	var base3: = v.size()
	var kn: = 12
	var knot_r: = [0.05, 0.17, 0.31]
	var knot_y: = [0.27, 0.13, -0.03]
	var ka: = dr.randf() * TAU
	for k in kn + 1:
		var a: = ka + TAU * float(k) / float(kn)
		var d: = Vector3(cos(a), 0.0, sin(a))
		for r in 3:
			v.append(top + d * float(knot_r[r]) + Vector3.UP * float(knot_y[r]))
			n.append((d * 0.55 + Vector3.UP * 0.85).normalized())
			c.append(Color(0.85, 0.0, 0.45 if _winter else 0.0, 1.0))
			uv.append(Vector2(float(k) / float(kn) * 2.0, float(vs[r])))
	_rick_strip(idx, base3, kn + 1, 3)


	var loose: = dr.randi_range(24, 34)
	var heap: = 8 if sh.bite else 0
	for i in loose + heap:
		var a: = dr.randf() * TAU
		var dist: = sh.rad * sh.foot + dr.randf_range(-0.2, 0.2) + pow(dr.randf(), 2.5) * 1.2
		var size: = dr.randf_range(0.22, 0.45)
		if i >= loose:
			a = sh.bite_a + dr.randf_range(-0.7, 0.7) * sh.bite_w
			dist = sh.rad * sh.foot - sh.bite_d * 0.4 + dr.randf_range(0.0, 0.8)
			size = dr.randf_range(0.5, 0.9)
		var ctr: = sh.at + Vector3(cos(a) * dist, 0.014 + 0.004 * float(i % 4), sin(a) * dist)
		var rot: = dr.randf() * TAU
		var ex: = Vector3(cos(rot), 0.0, sin(rot)) * size * 0.5 * dr.randf_range(1.0, 1.7)
		var ez: = Vector3( - sin(rot), 0.0, cos(rot)) * size * 0.5
		var u0: = 0.5 * float(i % 2)


		var cc: = Color(dr.randf_range(0.45, 0.85), 0.35, 
			dr.randf_range(0.25, 0.5) if _winter else 0.0, 0.9)
		if i >= loose:
			cc = Color(dr.randf_range(0.1, 0.4), 0.2, dr.randf_range(0.05, 0.25) if _winter else 0.0, 0.92)
		var base4: = v.size()
		var corners: = [ctr - ex - ez, ctr + ex - ez, ctr + ex + ez, ctr - ex + ez]
		var uvs: = [Vector2(u0, 0.5), Vector2(u0 + 0.5, 0.5), Vector2(u0 + 0.5, 1.0), 
			Vector2(u0, 1.0)]
		for q in 4:
			v.append(corners[q])
			n.append(Vector3.UP)
			c.append(cc)
			uv.append(uvs[q])
		idx.append_array(PackedInt32Array([base4, base4 + 1, base4 + 2, base4, base4 + 2, 
			base4 + 3]))
	_rick_bulk(st, v, n, c, uv, idx)




func _rick_strip(idx: PackedInt32Array, base: int, cols: int, rows: int) -> void :
	for k in cols - 1:
		for r in rows - 1:
			var i00: = base + k * rows + r
			var i01: = i00 + 1
			var i10: = i00 + rows
			var i11: = i10 + 1
			idx.append_array(PackedInt32Array([i00, i10, i11, i00, i11, i01]))




func _rick_pole(st: SurfaceTool, apex: Vector3, dr: RandomNumberGenerator) -> void :
	var up: = Vector3(dr.randf_range(-0.1, 0.1), 1.0, dr.randf_range(-0.1, 0.1)).normalized()
	var bend: = Vector3(dr.randf_range(-0.07, 0.07), 0.0, dr.randf_range(-0.07, 0.07))
	var length: = 0.6 + dr.randf_range(0.3, 0.75)
	var pts: Array[Vector3] = []
	var rads: = PackedFloat32Array()
	for i in 5:
		var s: = float(i) / 4.0
		pts.append(apex - up * 0.6 + up * length * s + bend * s * s)
		rads.append(lerpf(0.075, 0.048, s))


	var bark: = Color(0.15, 0.13, 0.1).darkened(dr.randf_range(0.0, 0.2))
	_rick_tube(st, pts, rads, 7, bark, bark.lightened(0.15))

	var tip: = pts[4]
	var d: = (pts[4] - pts[3]).normalized()
	var s0: = d.cross(Vector3.RIGHT if absf(d.x) < 0.9 else Vector3.FORWARD).normalized()
	var s1: = d.cross(s0)
	for k in 7:
		var a0: = TAU * float(k) / 7.0
		var a1: = TAU * float(k + 1) / 7.0
		_tri(st, tip, tip + (s0 * cos(a0) + s1 * sin(a0)) * rads[4], 
			tip + (s0 * cos(a1) + s1 * sin(a1)) * rads[4], d, Color(0.36, 0.3, 0.22))






func _rick_riders(st: SurfaceTool, apex: Vector3, pos: PackedVector3Array, 
		nrm: PackedVector3Array, ts: PackedFloat32Array, cols: int, 
		dr: RandomNumberGenerator) -> void :
	var segs: = cols - 1
	var a0: = dr.randf() * TAU
	var wood: = Color(0.12, 0.09, 0.065).darkened(dr.randf_range(0.0, 0.15))
	for pair in 2:
		var ap: = a0 + PI * 0.5 * float(pair) + dr.randf_range(-0.2, 0.2)
		for leg in 2:
			var a: = ap + PI * float(leg)
			var k: = wrapi(roundi(a / TAU * float(segs)), 0, segs)
			var ka: = TAU * float(k) / float(segs)
			var t_end: = dr.randf_range(0.48, 0.6)

			var pts: Array[Vector3] = [apex + Vector3( - cos(ka), 0.0, - sin(ka)) * 0.18
				+ Vector3(0.0, 0.1, 0.0)]
			var rads: = PackedFloat32Array([0.016])


			for i in 4:
				var t: = lerpf(0.95, t_end, float(i) / 3.0)
				var row: = _rick_row(ts, t)
				var p: = _rick_lerp3(pos, cols, k, row)
				var q: = _rick_lerp3(nrm, cols, k, row).normalized()
				pts.append(p + q * (0.05 + 0.02 * float(i % 2)) + Vector3(dr.randf_range(-0.03, 
					0.03), 0.0, dr.randf_range(-0.03, 0.03)))
				rads.append(lerpf(0.017, 0.021, float(i) / 3.0))
			_rick_tube(st, pts, rads, 5, wood, wood.lightened(0.06))




func _rick_tube(st: SurfaceTool, pts: Array[Vector3], rads: PackedFloat32Array, sides: int, 
		col: Color, tip: Color) -> void :
	var rings: Array = []
	var last: = pts.size() - 1
	for i in pts.size():
		var d: = (pts[mini(i + 1, last)] - pts[maxi(i - 1, 0)]).normalized()
		var s0: = d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
		var s1: = d.cross(s0).normalized()
		var ring: Array = []
		for k in sides:
			var a: = TAU * float(k) / float(sides)
			var o: = s0 * cos(a) + s1 * sin(a)
			ring.append([pts[i] + o * rads[i], o])
		rings.append(ring)
	for i in last:
		var ca: = col.lerp(tip, float(i) / float(last))
		var cb: = col.lerp(tip, float(i + 1) / float(last))
		for k in sides:
			var k1: = (k + 1) % sides
			var p00: Array = rings[i][k]
			var p01: Array = rings[i][k1]
			var p10: Array = rings[i + 1][k]
			var p11: Array = rings[i + 1][k1]
			_tri_s(st, p00[0], p01[0], p11[0], p00[1], p01[1], p11[1], ca, ca, cb)
			_tri_s(st, p00[0], p11[0], p10[0], p00[1], p11[1], p10[1], ca, cb, cb)





func _rick_plates() -> bool:
	if _rick_ok < 0:
		_rick_ok = 1
		for k: String in RICK_PLATES:
			var p: = "res://Assets/Village/%s.png" % k
			var t: Texture2D = load(p) as Texture2D if ResourceLoader.exists(p) else null
			_rick_tex[k] = t
			if t == null:
				_rick_ok = 0
		if _rick_ok == 0:
			push_warning("VillageDress: the ricks' plates are not imported; drawing the old stacks")
	return _rick_ok == 1






func _rick_material(fringe: bool) -> Material:
	var shm: = ShaderMaterial.new()
	if fringe:
		shm.shader = preload("res://shaders/rick_fringe.gdshader")
		shm.set_shader_parameter("rick_albedo", _rick_tex["hay_wisp_albedo"])
		shm.set_shader_parameter("rick_normal", _rick_tex["hay_wisp_normal"])
	else:
		shm.shader = preload("res://shaders/rick.gdshader")
		shm.set_shader_parameter("rick_albedo", _rick_tex["hay_mat_albedo"])
		shm.set_shader_parameter("rick_normal", _rick_tex["hay_mat_normal"])
	if _arena.style == MatchConfig.Style.DESERT:
		shm.set_shader_parameter("weathered_col", Color(0.76, 0.71, 0.6))
		shm.set_shader_parameter("weather_gain", 0.85)
	elif _arena.style != MatchConfig.Style.SNOW:
		shm.set_shader_parameter("weathered_col", Color(0.58, 0.53, 0.43))
		shm.set_shader_parameter("weather_gain", 0.7)
	return shm





func _rick_down_material() -> Material:
	var shm: = ShaderMaterial.new()
	shm.shader = preload("res://shaders/rick_down.gdshader")
	shm.set_shader_parameter("rick_albedo", _rick_tex["hay_mat_albedo"])
	shm.set_shader_parameter("rick_normal", _rick_tex["hay_mat_normal"])
	shm.set_shader_parameter("hay_ref", Vector3(HAY.r, HAY.g, HAY.b))
	shm.set_shader_parameter("tile_m", RICK_TILE)
	return shm




func _tri_s(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, 
		nc: Vector3, ca: Color, cb: Color, cc: Color) -> void :
	if _tallying and st != _cur_st:
		_switch_st(st)
	if (b - a).cross(c - a).dot(na + nb + nc) > 0.0:
		var tv: = b
		b = c
		c = tv
		var tn: = nb
		nb = nc
		nc = tn
		var tc: = cb
		cb = cc
		cc = tc
	st.set_color(ca)
	st.set_normal(na)
	st.set_uv(Vector2.ZERO)
	st.add_vertex(a)
	st.set_color(cb)
	st.set_normal(nb)
	st.add_vertex(b)
	st.set_color(cc)
	st.set_normal(nc)
	st.add_vertex(c)
	_emitted += 3






func _switch_st(st: SurfaceTool) -> void :
	if _cur_st != null:
		_st_n[_cur_st] = int(_st_n.get(_cur_st, 0)) + _emitted - _cur_from
	_cur_st = st
	_cur_from = _emitted



func _st_count(st: SurfaceTool) -> int:
	var n: = int(_st_n.get(st, 0))
	if st == _cur_st:
		n += _emitted - _cur_from
	return n



func _tally_reset() -> void :
	_st_n.clear()
	_cur_st = null
	_tallying = false


func _chunk_of(at: Vector2) -> Vector2i:
	return Vector2i(floori(at.x / CHUNK), floori(at.y / CHUNK))



func _begin_prop(ck: Vector2i) -> Dictionary:
	var snap: = {}
	var tools: Dictionary = _chunks.get(ck, {})
	for key in tools:
		snap[key] = _st_count(tools[key])
	return snap





func _end_prop(pr: Prop, snap: Dictionary) -> void :
	var tools: Dictionary = _chunks.get(pr.chunk, {})
	for key in tools:
		var n1: = _st_count(tools[key])
		var n0: = int(snap.get(key, 0))
		if n1 > n0:
			pr.ranges[key] = Vector2i(n0, n1)



func _add_prop(pr: Prop) -> void :
	var i: = _props.size()
	_props.append(pr)
	if not _prop_chunks.has(pr.chunk):
		var fresh: = PropChunk.new()
		fresh.key = pr.chunk
		_prop_chunks[pr.chunk] = fresh
	var pc: PropChunk = _prop_chunks[pr.chunk]
	pc.items.append(i)
	var r: = pr.rect
	_prop_bounds = r if _prop_bounds.size == Vector2.ZERO else _prop_bounds.merge(r)
	for cx in range(floori(r.position.x / RUN_CELL), floori(r.end.x / RUN_CELL) + 1):
		for cz in range(floori(r.position.y / RUN_CELL), floori(r.end.y / RUN_CELL) + 1):
			var key: = Vector2i(cx, cz)
			var bucket: PackedInt32Array = _prop_cells.get(key, PackedInt32Array())
			bucket.append(i)
			_prop_cells[key] = bucket




func _pick(odds: Array) -> int:
	var total: = 0.0
	for e in odds:
		total += float(e[1])
	var r: = _rng.randf() * total
	for e in odds:
		r -= float(e[1])
		if r <= 0.0:
			return int(e[0])
	return int(odds[odds.size() - 1][0])


func _tool(at: Vector2, key: String) -> SurfaceTool:
	var ck: = Vector2i(floori(at.x / CHUNK), floori(at.y / CHUNK))
	if not _chunks.has(ck):
		_chunks[ck] = {}
	var tools: Dictionary = _chunks[ck]
	if not tools.has(key):
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		tools[key] = st
	return tools[key]




func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, nrm: Vector3, col: Color) -> void :
	if _tallying and st != _cur_st:
		_switch_st(st)
	if (b - a).cross(c - a).dot(nrm) > 0.0:
		var t: = b
		b = c
		c = t


	st.set_color(col)
	st.set_normal(nrm)


	st.set_uv(Vector2.ZERO)
	st.add_vertex(a)
	st.add_vertex(b)
	st.add_vertex(c)
	_emitted += 3


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, nrm: Vector3, 
		col: Color) -> void :
	_tri(st, a, b, c, nrm, col)
	_tri(st, a, c, d, nrm, col)



func _tri_uv(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ua: Vector2, ub: Vector2, uc: Vector2, 
		nrm: Vector3, col: Color) -> void :
	if _tallying and st != _cur_st:
		_switch_st(st)
	if (b - a).cross(c - a).dot(nrm) > 0.0:
		var t: = b
		b = c
		c = t
		var tu: = ub
		ub = uc
		uc = tu
	st.set_color(col)
	st.set_normal(nrm)
	st.set_uv(ua)
	st.add_vertex(a)
	st.set_uv(ub)
	st.add_vertex(b)
	st.set_uv(uc)
	st.add_vertex(c)
	_emitted += 3


func _quad_uv(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ua: Vector2, ub: Vector2, 
		uc: Vector2, ud: Vector2, nrm: Vector3, col: Color) -> void :
	_tri_uv(st, a, b, c, ua, ub, uc, nrm, col)
	_tri_uv(st, a, c, d, ua, uc, ud, nrm, col)



func _box(st: SurfaceTool, c: Vector3, s: Vector3, col: Color) -> void :
	var h: = s * 0.5
	var x0: = c.x - h.x
	var x1: = c.x + h.x
	var y0: = c.y - h.y
	var y1: = c.y + h.y
	var z0: = c.z - h.z
	var z1: = c.z + h.z
	_quad(st, Vector3(x0, y1, z0), Vector3(x1, y1, z0), Vector3(x1, y1, z1), 
		Vector3(x0, y1, z1), Vector3.UP, col.lightened(0.04))
	_quad(st, Vector3(x0, y0, z1), Vector3(x1, y0, z1), Vector3(x1, y1, z1), 
		Vector3(x0, y1, z1), Vector3.BACK, col)
	_quad(st, Vector3(x0, y0, z0), Vector3(x1, y0, z0), Vector3(x1, y1, z0), 
		Vector3(x0, y1, z0), Vector3.FORWARD, col)
	_quad(st, Vector3(x1, y0, z0), Vector3(x1, y0, z1), Vector3(x1, y1, z1), 
		Vector3(x1, y1, z0), Vector3.RIGHT, col.darkened(0.04))
	_quad(st, Vector3(x0, y0, z0), Vector3(x0, y0, z1), Vector3(x0, y1, z1), 
		Vector3(x0, y1, z0), Vector3.LEFT, col.darkened(0.04))





func _plank_box(st: SurfaceTool, r: Rect2, h: float, col: Color) -> void :
	var cs: = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	var ns: = [Vector3.FORWARD, Vector3.RIGHT, Vector3.BACK, Vector3.LEFT]
	for k in 4:
		var a: Vector2 = cs[k]
		var b: Vector2 = cs[(k + 1) % 4]
		var len: = a.distance_to(b)
		var dir: = (b - a) / maxf(len, 0.001)
		var x: = 0.0
		while x < len - 0.001:
			var w: = minf(_rng.randf_range(0.16, 0.25), len - x)
			var p0: = a + dir * x
			var p1: = a + dir * (x + w)
			var shade: = col.lightened(_rng.randf_range(-0.09, 0.07))
			_quad(st, Vector3(p0.x, 0.0, p0.y), Vector3(p1.x, 0.0, p1.y), 
				Vector3(p1.x, h, p1.y), Vector3(p0.x, h, p0.y), ns[k], shade)
			x += w




func _bar(st: SurfaceTool, a: Vector2, b: Vector2, y: float, h: float, t: float, 
		col: Color) -> void :
	var c: = (a + b) * 0.5
	var len: = a.distance_to(b)
	var along_x: = absf(b.x - a.x) >= absf(b.y - a.y)
	var s: = Vector3(len, h, t) if along_x else Vector3(t, h, len)
	_box(st, Vector3(c.x, y, c.y), s, col)


func _mat(key: String) -> Material:
	if _mats.has(key):
		return _mats[key]
	var m: Material
	if key.begins_with("roof_"):
		m = BuildingGen.country_roof_material(_arena.style, int(key.substr(5)))
	elif key.begins_with("plaster_"):
		m = BuildingGen.plaster_material(
			BuildingGen.COUNTRY_WALL_FINISHES[int(key.substr(8))], _arena.style)
	elif key == "hay":


		var shm: = ShaderMaterial.new()
		shm.shader = preload("res://shaders/hay.gdshader")
		m = shm
	elif key == "rick" or key == "rick_fringe":
		m = _rick_material(key == "rick_fringe")
	elif key == "rick_down":
		m = _rick_down_material()
	elif key == "vc_fence":

		var fm: = ShaderMaterial.new()
		fm.shader = preload("res://shaders/vh_fence.gdshader")
		fm.set_shader_parameter("grey_albedo", load("res://Assets/Village/Barn/barn_boards_grey_albedo.png"))
		fm.set_shader_parameter("grey_nrm", load("res://Assets/Village/Barn/barn_boards_grey_nrm.png"))
		fm.set_shader_parameter("brown_albedo", load("res://Assets/Village/Barn/barn_boards_brown_albedo.png"))
		fm.set_shader_parameter("brown_nrm", load("res://Assets/Village/Barn/barn_boards_brown_nrm.png"))
		if _winter:
			fm.set_shader_parameter("ledge_snow", 0.9)
		m = fm
	elif key.begins_with("vsw_"):

		m = SHED.wood_material(_arena.style, key.substr(4))
	elif key.begins_with("vsr_"):

		m = SHED.roof_material(_arena.style, key.substr(4))
	else:
		var sm: = StandardMaterial3D.new()
		sm.vertex_color_use_as_albedo = true
		sm.roughness = 0.9
		m = sm
	_mats[key] = m
	return m


func _commit() -> void :
	for ck in _chunks:
		var tools: Dictionary = _chunks[ck]
		var mesh: = ArrayMesh.new()
		var keys: Array = tools.keys()
		keys.sort()


		var pc: PropChunk = _prop_chunks.get(ck)
		var whole: = true



		var kept: Array = []
		for key in keys:
			var st: SurfaceTool = tools[key]
			if pc == null:
				st.commit(mesh)
			else:
				var arr: = st.commit_to_arrays()


				if arr[Mesh.ARRAY_VERTEX] == null:
					continue
				kept.append(key)
				var b: = Buf.new()
				b.v = arr[Mesh.ARRAY_VERTEX]
				b.n = arr[Mesh.ARRAY_NORMAL]
				b.c = arr[Mesh.ARRAY_COLOR]
				if arr[Mesh.ARRAY_TEX_UV] != null:
					b.uv = arr[Mesh.ARRAY_TEX_UV]
				if b.v.size() != _st_count(st):
					whole = false
				pc.arr[key] = b
				mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			mesh.surface_set_material(mesh.get_surface_count() - 1, _mat(key))
		if pc != null:
			pc.keys = kept
			pc.mesh = mesh
			if not whole:



				push_warning("VillageDress: chunk %s's surfaces do not match their counts; its sheds stay unbreakable" % ck)
				for i in pc.items:
					_props[i].box = -1
				pc.arr.clear()
		var mi: = MeshInstance3D.new()
		mi.name = "Village_%d_%d" % [ck.x, ck.y]
		mi.mesh = mesh
		add_child(mi)

		if CampaignBuild.timing:
			await CampaignBuild.point(&"v_commit")
	_chunks.clear()
	_tally_reset()


	for ck: Vector2i in _fence_chunks:
		var fc: FenceChunk = _fence_chunks[ck]
		if fc.st == null or fc.count == 0:
			continue
		if CampaignBuild.timing:
			await CampaignBuild.point(&"v_commit")
		var arr: = fc.st.commit_to_arrays()
		fc.st = null
		fc.v = arr[Mesh.ARRAY_VERTEX]
		fc.n = arr[Mesh.ARRAY_NORMAL]
		fc.c = arr[Mesh.ARRAY_COLOR]
		fc.uv = _uv_of(arr, fc.v.size())
		if fc.v.size() != fc.count:

			push_warning("VillageDress: fence chunk %s drew %d vertices, counted %d"
				%[ck, fc.v.size(), fc.count])
			fc.it_v0.clear()
			fc.it_v1.clear()
			fc.it_run.clear()
			fc.it_k.clear()
			fc.it_post.clear()
		fc.mesh = ArrayMesh.new()
		_surface(fc.mesh, fc.v, fc.n, fc.c, fc.uv)
		fc.mi = MeshInstance3D.new()
		fc.mi.name = "VillageFence_%d_%d" % [ck.x, ck.y]
		fc.mi.mesh = fc.mesh
		fc.mi.visible = not _far_on
		add_child(fc.mi)

		if fc.far_st != null and fc.far_count > 0:
			var farr: = fc.far_st.commit_to_arrays()
			fc.far_v = farr[Mesh.ARRAY_VERTEX]
			fc.far_n = farr[Mesh.ARRAY_NORMAL]
			fc.far_c = farr[Mesh.ARRAY_COLOR]
			fc.far_uv = _uv_of(farr, fc.far_v.size())
			if fc.far_v.size() != fc.far_count or fc.far_v0.size() != fc.it_v0.size():
				push_warning("VillageDress: fence chunk %s's far copy drew %d vertices, counted %d"
					%[ck, fc.far_v.size(), fc.far_count])
				fc.far_v0.clear()
				fc.far_v1.clear()
			fc.far_mesh = ArrayMesh.new()
			_surface(fc.far_mesh, fc.far_v, fc.far_n, fc.far_c, fc.far_uv)
			fc.far_mi = MeshInstance3D.new()
			fc.far_mi.name = "VillageFenceFar_%d_%d" % [ck.x, ck.y]
			fc.far_mi.mesh = fc.far_mesh
			fc.far_mi.visible = _far_on
			add_child(fc.far_mi)
		fc.far_st = null
