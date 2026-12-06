class_name BuildingGen
extends RefCounted

























const WALL_T: = 0.5
const WALL_H: = 3.3
const SILL_H: = 1.05
const WINDOW_H: = 1.25

















const DOOR_W: = 2.7
const WINDOW_W: = 1.45


const CLEAR_R: = 2.2
const LINTEL: = 0.55



















const MIN_ROOM: = 7.0

const BIG_ROOM: = 12.0

const COL_WALL: = Color(0.588, 0.561, 0.502)
const COL_TRIM: = Color(0.506, 0.478, 0.427)









const COL_FLOOR: = Color(0.5, 0.455, 0.375)
const COL_INTERIOR: = Color(0.545, 0.5, 0.425)
const COL_PROP: = Color(0.545, 0.502, 0.427)



const COL_ROOF: = Color(0.245, 0.235, 0.21)
const COL_ROOF_TRIM: = Color(0.505, 0.448, 0.35)
const COL_ROOF_SEAM: = Color(0.115, 0.105, 0.092)
const COL_PIPE: = Color(0.235, 0.245, 0.235)


const COL_FRAME: = Color(0.138, 0.116, 0.094)


const COL_SILL: = Color(0.648, 0.606, 0.522)




const COL_UPPER_FLOOR: = Color(0.352, 0.31, 0.25)


















const PALETTE: = {




	MatchConfig.Style.DESERT: {











		"roof_sand": 0.52, 
	}, 
	MatchConfig.Style.GRASS: {



		"roof": Color(0.238, 0.246, 0.232), 


		"roof_rust": Color(0.315, 0.198, 0.12), 
		"roof_rust_cover": 0.44, 
		"roof_trim": Color(0.52, 0.512, 0.48), 
		"roof_seam": Color(0.108, 0.112, 0.108), 





		"interior": Color(0.62, 0.615, 0.585), 



		"brick": Color(0.94, 0.7, 0.58), 
		"mortar": Color(0.8, 0.78, 0.74), 
		"floor": Color(0.455, 0.45, 0.435), 
		"upper_floor": Color(0.33, 0.325, 0.31), 
		"prop": Color(0.505, 0.492, 0.462), 

		"frame": Color(0.112, 0.124, 0.126), 
		"sill": Color(0.6, 0.598, 0.575), 
	}, 




	MatchConfig.Style.SNOW: {


		"roof": Color(0.196, 0.204, 0.208), 
		"roof_rust": Color(0.285, 0.18, 0.115), 


		"roof_rust_cover": 0.3, 
		"roof_trim": Color(0.47, 0.478, 0.495), 
		"roof_seam": Color(0.095, 0.1, 0.105), 
		"interior": Color(0.62, 0.615, 0.585), 
		"brick": Color(0.94, 0.7, 0.58), 
		"mortar": Color(0.8, 0.78, 0.74), 
		"floor": Color(0.455, 0.45, 0.435), 
		"upper_floor": Color(0.33, 0.325, 0.31), 
		"prop": Color(0.48, 0.478, 0.47), 











		"roof_snow": 0.78, 





		"frame": Color(0.082, 0.089, 0.1), 
		"sill": Color(0.61, 0.628, 0.66), 
	}, 
}














const COUNTRY_ROOF_FINISHES: = [
	{"roof": Color(0.44, 0.115, 0.075), "rust": Color(0.21, 0.085, 0.052), 
		"rust_cover": 0.28, "snow": 0.0}, 
	{"roof": Color(0.115, 0.265, 0.175), "rust": Color(0.31, 0.145, 0.07), 
		"rust_cover": 0.22, "snow": 0.0}, 
	{"roof": Color(0.4, 0.43, 0.46), "rust": Color(0.29, 0.17, 0.105), 
		"rust_cover": 0.34, "snow": 0.0}, 
	{"roof": Color(0.285, 0.205, 0.145), "rust": Color(0.18, 0.095, 0.06), 
		"rust_cover": 0.36, "snow": 0.0}, 
	{"roof": Color(0.15, 0.225, 0.29), "rust": Color(0.26, 0.135, 0.075), 
		"rust_cover": 0.26, "snow": 0.0}, 
	{"roof": Color(0.395, 0.255, 0.095), "rust": Color(0.235, 0.115, 0.055), 
		"rust_cover": 0.3, "snow": 0.0}, 
	{"roof": Color(0.175, 0.185, 0.2), "rust": Color(0.245, 0.145, 0.09), 
		"rust_cover": 0.2, "snow": 0.0}, 
	{"roof": Color(0.335, 0.15, 0.088), "rust": Color(0.205, 0.1, 0.058), 
		"rust_cover": 0.42, "snow": 0.0}, 
	{"roof": Color(0.205, 0.245, 0.205), "rust": Color(0.185, 0.14, 0.075), 
		"rust_cover": 0.24, "snow": 0.0}, 
]



















const VILLAGES_FLAT_FINISHES: = [
	{"roof": Color(0.52, 0.48, 0.41), "rust": Color(0.46, 0.42, 0.36), "rust_cover": 0.1}, 
	{"roof": Color(0.49, 0.45, 0.38), "rust": Color(0.43, 0.39, 0.33), "rust_cover": 0.12}, 
	{"roof": Color(0.55, 0.51, 0.44), "rust": Color(0.48, 0.44, 0.38), "rust_cover": 0.08}, 
	{"roof": Color(0.47, 0.42, 0.34), "rust": Color(0.41, 0.37, 0.3), "rust_cover": 0.12}, 
]

const DESERT_FLAT_FINISHES: = [

	{"roof": Color(0.415, 0.33, 0.225), "rust": Color(0.3, 0.23, 0.155), 
		"rust_cover": 0.3}, 

	{"roof": Color(0.375, 0.33, 0.265), "rust": Color(0.27, 0.23, 0.18), 
		"rust_cover": 0.34}, 

	{"roof": Color(0.44, 0.3, 0.19), "rust": Color(0.305, 0.195, 0.125), 
		"rust_cover": 0.28}, 

	{"roof": Color(0.52, 0.47, 0.385), "rust": Color(0.345, 0.285, 0.215), 
		"rust_cover": 0.24}, 

	{"roof": Color(0.255, 0.235, 0.21), "rust": Color(0.245, 0.155, 0.1), 
		"rust_cover": 0.36}, 
]








const COUNTRY_ROOF_SAND: = 0.55

const COUNTRY_PATCH_COLS: = [
	Color(0.34, 0.36, 0.378), Color(0.255, 0.098, 0.068), 
	Color(0.088, 0.168, 0.122), Color(0.17, 0.135, 0.11), 
]




const COUNTRY_WALL_FINISHES: = [
	Color(0.79, 0.79, 0.75), 
	Color(0.73, 0.72, 0.63), 
	Color(0.64, 0.71, 0.73), 
	Color(0.69, 0.73, 0.65), 
	Color(0.74, 0.67, 0.61), 
	Color(0.78, 0.73, 0.57), 
	Color(0.66, 0.66, 0.63), 
	Color(0.75, 0.76, 0.72), 
]













const DESERT_WALL_FINISHES: = [
	Color(0.815, 0.79, 0.73), 
	Color(0.76, 0.715, 0.625), 
	Color(0.7, 0.63, 0.52), 
	Color(0.78, 0.735, 0.68), 
	Color(0.73, 0.665, 0.585), 


	Color(0.7, 0.72, 0.7), 
]





const VILLAGES_WALL_FINISHES: = [



	Color(0.78, 0.68, 0.54), 
	Color(0.74, 0.63, 0.49), 
	Color(0.82, 0.74, 0.62), 
	Color(0.68, 0.56, 0.42), 
	Color(0.76, 0.63, 0.46), 
	Color(0.62, 0.5, 0.37), 
	Color(0.72, 0.66, 0.57), 
]

const COUNTRY_TIMBER: = Color(0.155, 0.115, 0.085)
const COUNTRY_TIMBER_LIGHT: = Color(0.245, 0.185, 0.13)
const COUNTRY_FOLK_RED: = Color(0.44, 0.105, 0.072)
const COUNTRY_FOLK_GREEN: = Color(0.105, 0.285, 0.175)






static func palette(style: int) -> Dictionary:
	var p: = PALETTE.get(style, {}) as Dictionary
	return {
		"roof": p.get("roof", COL_ROOF), 
		"roof_rust": p.get("roof_rust", COL_ROOF_RUST), 
		"roof_rust_cover": p.get("roof_rust_cover", ROOF_RUST_COVER), 
		"roof_trim": p.get("roof_trim", COL_ROOF_TRIM), 
		"roof_seam": p.get("roof_seam", COL_ROOF_SEAM), 
		"interior": p.get("interior", COL_INTERIOR), 
		"brick": p.get("brick", MUL_BRICK), 
		"mortar": p.get("mortar", MUL_MORTAR), 
		"floor": p.get("floor", COL_FLOOR), 
		"upper_floor": p.get("upper_floor", COL_UPPER_FLOOR), 
		"prop": p.get("prop", COL_PROP), 



		"roof_snow": p.get("roof_snow", 0.0), 




		"roof_sand": p.get("roof_sand", 0.0), 


		"frame": p.get("frame", COL_FRAME), 
		"sill": p.get("sill", COL_SILL), 
	}

























const SLAB_T: = 0.34

const FLOOR2: = WALL_H + SLAB_T
const UPPER_H: = 2.9





const PARA_CURB: = 0.55
const PARA_LOW: = 1.2
const PARA_HIGH: = 2.45



const PARA_SEG: = 2.6








const STAIR_ANGLE: = 38.0
const STAIR_W: = 2.0



const STAIR_RISE: = 0.21




const STAIR_CLEAR: = 2.9


const LANDING: = 1.1





const UPPER_MIN: = Vector2(15.0, 13.0)





const TERRACE_MIN: = Vector2(9.5, 8.0)
const TERRACE_STAIR_ANGLE: = 42.0
const TERRACE_CLEAR: = 1.6
const TERRACE_TIGHT: = 1.25

var _stair_clear_now: = -1.0

var _landings_ok: = false




























enum Shape{
	RECT, 
	ELL, 
	TEE, 
	WINGS, 
	COURT, 
}
















const WING_MIN: = 6.1







const ANNEX_H: = 2.62




const STOREY_PITCH: = 3.05


const GLAZE_PROUD: = 0.05




const COL_GLAZING: = Color(0.105, 0.115, 0.128)





































const FRAME_W: = 0.17
const FRAME_PROUD: = 0.13
const LINTEL_H: = 0.21
const SILL_T: = 0.13
const SILL_OVER: = 0.11
const SILL_PROJ: = 0.15






const FRAME_INSET: = 0.015

static var frame_inset: float = 0.0 if UserArgs.args.has("--oldframeflush") else FRAME_INSET



const REVEAL_SET: = 0.16
const REVEAL_T: = 0.06




const GLAZE_KEEP: = 0.34



const GLAZE_RATE: = 0.55




const BOARD_RATE: = 0.22































const AO_FLOOR: = 0.44
const AO_WALL: = 0.48
const AO_PROP: = 0.56
const AO_PARTITION: = 0.58


static var _ao_cache: = {}


class Opening:
	var pos: = Vector3.ZERO
	var normal: = Vector3.ZERO
	var exterior: = false
	var is_door: = false








	var sill_id: = -1
	var head_id: = -1









	var wall_h: = WALL_H


	var w: = 0.0


	var t: = 0.0
	var off: = 0.0

	func width() -> float:
		return w if w > 0.0 else (DOOR_W if is_door else WINDOW_W)

	func wall_t() -> float:
		return t if t > 0.0 else WALL_T


	func mid() -> Vector3:
		return pos + normal * off


	func stack_point() -> Vector3:
		return pos + normal * 1.15


	func inside_point() -> Vector3:
		return pos - normal * 1.15


class Room:
	var rect: = Rect2()
	var centre: = Vector3.ZERO

	var role: = 0

	var doors: Array[Opening] = []

	func contains(p: Vector3) -> bool:
		return rect.has_point(Vector2(p.x, p.z))


class Building:

	var fob_owner: Node3D = null




	var block = null


	var hall = null







	var rect: = Rect2()
	var centre: = Vector3.ZERO



	var wings: Array[Rect2] = []

	var wing_h: = PackedFloat32Array()


	var shape: int = Shape.RECT


	var is_church: = false


	var is_barn: = false


	var is_vhouse: = false


	var stove: = AABB()

	var vh_slate: = false


	var vh_roof: = {}



	var parts: Array[Node] = []




	var fallen: = false
	var rooms: Array[Room] = []
	var doors: Array[Opening] = []
	var windows: Array[Opening] = []



	var openings: Array[Opening] = []
	var roof: MeshInstance3D = null











	var roof_finish: = -1



	var flat_finish: = -1



	var village_roof: = false





	var roof_parts: Array = []


	var chimneys: = PackedVector3Array()









	var roof_sections: Array = []









	var roof_gables: Array = []



	var shadow_roofs: Array[MeshInstance3D] = []




	var inside_parts: Array = []
	var inside_shown: = false

	var inside_open: = false




	var floor_parts: Array = []



	var shadow_floors: Array[MeshInstance3D] = []
	var floor_alpha: = 1.0




	var upper_parts: Array = []


	var wall_col: = Color(0.78, 0.75, 0.68)












	var focus_floor: = 1

	var roof_alpha: = 1.0








	var has_upper: = false
	var upper_y: = 0.0

	var upper_rect: = Rect2()
	var stair_foot: = Vector3.ZERO
	var stair_head: = Vector3.ZERO


	var stair_line: = PackedVector3Array()



	var upper_slots: Array = []



	var deck_things: Array[Rect2] = []


	var deck_walk: Array = []








	var frame_node: Node = null
	var frame_seed: = 0




	var frame_mats: Array = []




	var roof_merges: Array = []


	func upstairs(p: Vector3) -> bool:
		return has_upper and p.y > upper_y - 1.2 and contains(p)











	func contains(p: Vector3, pad: = 0.0) -> bool:
		var q: = Vector2(p.x, p.z)
		if wings.is_empty():
			return rect.grow(pad).has_point(q)
		for w in wings:
			if w.grow(pad).has_point(q):
				return true
		return false





	var roof_zone: = Rect2()

	func opens_roof(p: Vector3, pad: = 0.0) -> bool:
		if roof_zone.has_area():
			return roof_zone.grow(pad).has_point(Vector2(p.x, p.z))
		return contains(p, pad)


	func room_at(p: Vector3) -> Room:
		for r in rooms:
			if r.contains(p):
				return r
		return null



	func entries() -> Array[Opening]:
		var out: Array[Opening] = []
		out.append_array(doors)
		out.append_array(windows)
		return out




	func lift_by(dy: float) -> void :
		var up: = Vector3(0.0, dy, 0.0)
		centre += up
		upper_y += dy
		stair_foot += up
		stair_head += up
		for i in stair_line.size():
			stair_line[i] += up
		for i in chimneys.size():
			chimneys[i] += up
		for r in rooms:
			r.centre += up
		var seen: = {}
		for list: Array in [openings, doors, windows]:
			for o: Opening in list:
				if o != null and not seen.has(o.get_instance_id()):
					o.pos += up
					seen[o.get_instance_id()] = true
		for cp in upper_slots:
			CoverPoint.lift(cp, dy)
		for m in roof_merges:
			if m != null:
				m.lift_by(dy)
		RoofTerrace.lift_things(self, dy)


var _rng: = RandomNumberGenerator.new()






var _last_span_id: = -1
var _arena: Node = null
var _mat_wall: StandardMaterial3D
var _mat_trim: StandardMaterial3D
var _mat_floor: StandardMaterial3D
var _mat_prop: StandardMaterial3D
var _mat_interior: StandardMaterial3D


var _mat_cover: StandardMaterial3D


var _mat_partition: StandardMaterial3D
var _mat_church: StandardMaterial3D
var _mat_country_wall: Material


var _wall_finish: = Color.WHITE
var _mat_country_wood: StandardMaterial3D
var _mat_country_wood_light: StandardMaterial3D
var _mat_country_red: StandardMaterial3D
var _mat_country_green: StandardMaterial3D
var _country_detail_seed: = 0
var _b: Building = null





var frame: BuildingFrame = null

var _wing_drops: Array = []






var _upper_wing: = -1


var _split_h: = WALL_H

var _pal: Dictionary = {}

var _front: = -1



var _country_roof_finish: = 0











var _flat_roofed: = false


var _mat_roof_shadow: StandardMaterial3D = null


var _pitch_mats: = {}


var _house: = {}


var _drng: = RandomNumberGenerator.new()



var _church_roof_rise: = 0.0
var _church_roof_footprint: = Vector2.ZERO



















static var slice_ok: = false


func generate(arena: Node, centre: Vector3, size: Vector2, seed_v: int, 
		upper_rate: = 0.45, front: = -1) -> Building:
	_arena = arena
	_rng.seed = seed_v
	_front = front
	vhouse = look.get("vhouse", {}) if VHOUSE.on else {}
	_slate = not vhouse.is_empty() and bool(vhouse.get("slate", false))
	_vroof = {} if _slate else VROOF.of(vhouse)
	_own_skin = _slate or not _vroof.is_empty()
	_make_materials()
	_country_detail_seed = seed_v ^ 6107561
	var finishes: Array = DESERT_WALL_FINISHES\
	if _style() == MatchConfig.Style.DESERT else COUNTRY_WALL_FINISHES
	if _is_villages() and _style() == MatchConfig.Style.DESERT:
		finishes = VILLAGES_WALL_FINISHES
	if Autumn.on:
		finishes = Autumn.WALLS
	var wall_i: = posmod(_country_detail_seed, finishes.size())
	_wall_finish = finishes[wall_i]
	_mat_country_wall = plaster_material(finishes[wall_i], _style())

	if _is_villages() and _style() == MatchConfig.Style.DESERT:
		_mat_country_wall = village_plaster_material(finishes[wall_i], _style())

	if Autumn.on:
		var awm: = village_plaster_material(finishes[wall_i], _style())
		awm.set_shader_parameter("overgrowth", 0.0 if Autumn.no_overgrowth else 1.0)
		_mat_country_wall = awm


	roof_terrace = bool(look.get("terrace", false))
	_para_gaps = look.get("bridge_gaps", [])
	if look.has("walls"):
		_wall_finish = look.walls
		_mat_country_wall = village_plaster_material(look.walls, _style())

	if not vhouse.is_empty():
		_wall_finish = VHOUSE.wall_colour(self, _wall_finish)
		var vm: Material = VHOUSE.wall_material(self, _wall_finish)
		if vm != null:
			_mat_country_wall = vm

	if farm:
		var fs: = fieldstone_material(_style())
		if fs != null:
			_mat_country_wall = fs

	if barn:
		barn_look = BARN.deal(seed_v)
		_mat_country_wall = BARN.wood(_style(), str(barn_look.boards), barn_look)

		_mat_country_wall.set_meta(&"barn_wood", true)
	_mat_country_wood = _fade_mat(COUNTRY_TIMBER)
	_mat_country_wood_light = _fade_mat(COUNTRY_TIMBER_LIGHT)
	_mat_country_red = _fade_mat(COUNTRY_FOLK_RED)
	_mat_country_green = _fade_mat(COUNTRY_FOLK_GREEN)

	_b = Building.new()
	_b.wall_col = _wall_finish
	_b.is_barn = barn
	_b.is_vhouse = not vhouse.is_empty()
	_b.vh_slate = _slate
	_b.vh_roof = _vroof

	if barn:
		_b.wall_col = BARN.MEAN.get(str(barn_look.boards), Color(0.3, 0.28, 0.25))

		BARN.keep(self, _mat_country_wall)
	_b.centre = Vector3(centre.x, 0.0, centre.z)
	_b.rect = Rect2(centre.x - size.x * 0.5, centre.z - size.y * 0.5, size.x, size.y)


	_plan_wings(_b.rect)
	frame = BuildingFrame.new()
	frame.building = _b
	frame.wings = _b.wings.duplicate()

	for w in _b.wings:
		_floor_slab(w)





	await _shell()
	for i in _b.wings.size():




		_split_h = _b.wing_h[i]


		if not vhouse.is_empty():
			VHOUSE.rooms(self, i)
		elif not HOUSE_PLAN.build(self, i, (_b.wings[i] as Rect2).grow( - WALL_T)):
			_split((_b.wings[i] as Rect2).grow( - WALL_T), 0)
		if slice_ok:
			await CampaignBuild.point(&"house_rooms")






	_upper(0.0 if (church or barn or not vhouse.is_empty()) else (1.0 if roof_terrace else upper_rate))
	if slice_ok:
		await CampaignBuild.point(&"house_upper")
	_furnish()

	_interiors(seed_v)

	HOUSE_INSIDE.dress(self)
	if slice_ok:
		await CampaignBuild.point(&"house_furnish")


	var house_rng: = _rng
	if not vhouse.is_empty() and VROOF.on:
		_rng = RandomNumberGenerator.new()
		_rng.seed = hash([_country_detail_seed, 8207])
	await _roof()
	_rng = house_rng
	await _dress_exterior()
	frame.props = _b.parts
	return _b
















func _plan_wings(r: Rect2) -> void :

	if not vhouse.is_empty():
		VHOUSE.plan_wings(self, r)
		return

	if barn:
		_b.shape = Shape.RECT
		_b.wings.assign([r])
		_b.wing_h = PackedFloat32Array([float(barn_look.get("wall_h", 4.1))])
		return
	if church:
		_b.shape = Shape.RECT
		_b.is_church = true
		_b.wings.assign([r])
		_b.wing_h = PackedFloat32Array([WALL_H + 0.45])
		return
	var out: = plan_wings(r, _rng)
	_b.shape = out["shape"]
	_b.wings.assign(out["wings"])
	_b.wing_h = out["heights"]
	_raise_storeys()









var storeys: = 0


var church: = false






var farm: = false




var barn: = false

var barn_look: = {}
const BARN: = preload("res://scripts/world/barn.gd")



var vhouse: = {}
const VHOUSE: = preload("res://scripts/world/village_house.gd")



const FRAME_KEEP: = preload("res://scripts/world/frame_keep.gd")
const VHOUSE_KIT: = preload("res://scripts/world/vh_kit.gd")
const VROOF: = preload("res://scripts/world/village_roof.gd")



var _slate: = false




var _vroof: = {}
var _own_skin: = false



var look: = {}

var roof_terrace: = false

var _para_gap: = Rect2()


var _para_gaps: Array = []



var _tall: Dictionary = {}























func _raise_storeys() -> void :
	if storeys < 2 or _b.wings.is_empty():
		return
	var h: float = clampf(WALL_H * (1.0 + 0.62 * float(storeys - 1)), 
		WALL_H, WALL_H * 2.0)

	if _b.wings.size() == 1:







		if _rng.randf() < 0.45 and not roof_terrace:
			_b.wing_h[0] = h
			_tall[0] = true
		return

	var small: = -1
	var small_area: = INF
	for i in _b.wings.size():
		var a: float = (_b.wings[i] as Rect2).get_area()
		if a < small_area:
			small_area = a
			small = i
	if small < 0:
		return
	_b.wing_h[small] = h
	_tall[small] = true












static func plan_wings(r: Rect2, _rng: RandomNumberGenerator) -> Dictionary:
	var long_x: bool = r.size.x >= r.size.y
	var L: float = r.size.x if long_x else r.size.y
	var S: float = r.size.y if long_x else r.size.x
	var l0: float = r.position.x if long_x else r.position.y
	var s0: float = r.position.y if long_x else r.position.x
	var l1: = l0 + L
	var s1: = s0 + S




















	var options: Array = []
	_add_shapes(options, long_x, l0, l1, s0, s1, _rng)
	_add_shapes(options, not long_x, s0, s1, l0, l1, _rng)





	options.append([Shape.RECT, 4.5, [r]])

	var total: = 0.0
	for o in options:
		total += o[1]
	var pick: float = _rng.randf() * total
	var chosen: Array = options[options.size() - 1]
	for o in options:
		pick -= o[1]
		if pick <= 0.0:
			chosen = o
			break

	var wings: Array = chosen[2]



	var annex: bool = wings.size() > 1 and _rng.randf() < 0.48
	var heights: = PackedFloat32Array()
	for i in wings.size():
		heights.append(WALL_H if (i == 0 or not annex) else ANNEX_H)
	return {"shape": chosen[0], "wings": wings, "heights": heights}











static func _add_shapes(into: Array, long_x: bool, a0: float, a1: float, 
		b0: float, b1: float, _rng: RandomNumberGenerator) -> void :
	var L: = a1 - a0
	var S: = b1 - b0
	var f_lo: = WING_MIN / S
	var f_hi: = 1.0 - WING_MIN / S
	if f_hi > f_lo and WING_MIN / L <= 0.6:


		var f: = _rng.randf_range(maxf(f_lo, minf(0.54, f_hi)), f_hi)
		var d_core: = S * f
		var g: = _rng.randf_range(maxf(WING_MIN / L, 0.34), 0.6)
		var arm: = L * g
		var end_s: float = 1.0 if _rng.randf() < 0.5 else -1.0
		var e0: float = a0 if end_s > 0.0 else a1 - arm
		into.append([Shape.ELL, 3.0, [
			_wr(long_x, a0, a1, b0, b0 + d_core), 
			_wr(long_x, e0, e0 + arm, b0 + d_core, b1)]])
		if L - arm >= 4.0:
			var m: = (a0 + a1) * 0.5
			into.append([Shape.TEE, 2.0, [
				_wr(long_x, a0, a1, b0, b0 + d_core), 
				_wr(long_x, m - arm * 0.5, m + arm * 0.5, b0 + d_core, b1)]])



		var arm_u: float = minf(arm, (L - WING_MIN) * 0.5)
		if arm_u >= WING_MIN:
			into.append([Shape.WINGS, 1.6, [
				_wr(long_x, a0, a1, b0, b0 + d_core), 
				_wr(long_x, a0, a0 + arm_u, b0 + d_core, b1), 
				_wr(long_x, a1 - arm_u, a1, b0 + d_core, b1)]])
	var court: = _court(long_x, a0, a1, b0, b1, _rng)
	if not court.is_empty():
		into.append([Shape.COURT, 1.4, court])








static func _court(long_x: bool, a0: float, a1: float, b0: float, b1: float, 
		_rng: RandomNumberGenerator) -> Array:
	var across: = b1 - b0
	var along: = a1 - a0
	var d_hi: = (across - WING_MIN) * 0.5
	if d_hi < WING_MIN or along - WING_MIN < WING_MIN:
		return []
	var d: = _rng.randf_range(WING_MIN, d_hi)
	var link: = _rng.randf_range(WING_MIN, along - WING_MIN)
	var e: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var k0: float = a0 if e > 0.0 else a1 - link
	return [
		_wr(long_x, a0, a1, b0, b0 + d), 
		_wr(long_x, a0, a1, b1 - d, b1), 
		_wr(long_x, k0, k0 + link, b0 + d, b1 - d)]



func _inside_other(wing: int, p: Vector2) -> bool:
	for i in _b.wings.size():
		if i == wing:
			continue
		if (_b.wings[i] as Rect2).grow(WALL_T * 0.6).has_point(p):
			return true
	return false


static func _wr(long_x: bool, a0: float, a1: float, b0: float, b1: float) -> Rect2:
	if long_x:
		return Rect2(a0, b0, a1 - a0, b1 - b0)
	return Rect2(b0, a0, b1 - b0, a1 - a0)





func _prop(at: Vector3, size: Vector3, mat: Material, 
		basis: = Basis.IDENTITY) -> MeshInstance3D:
	var mi: MeshInstance3D = _arena.add_prop(at, size, mat, basis)
	_b.parts.append(mi)

	if _b.has_upper and size.y >= 0.3 and absf(at.y - size.y * 0.5 - FLOOR2) < 0.15:
		var box: = Transform3D(basis, at) * AABB( - size * 0.5, size)
		_b.deck_things.append(Rect2(box.position.x, box.position.z, box.size.x, box.size.z))
	return mi


func _decor(at: Vector3, size: Vector3, mat: Material, 
		basis: = Basis.IDENTITY) -> MeshInstance3D:
	var mi: MeshInstance3D = _arena.add_decor(at, size, mat, basis)
	_b.parts.append(mi)
	return mi


func _make_materials() -> void :
	_pal = palette(_style())
	_mat_wall = _mat(COL_WALL)
	_mat_trim = _mat(COL_TRIM)
	_mat_floor = _shaded(floor_material(_pal["floor"]), AO_FLOOR)
	_mat_prop = _shaded(_mat(_pal["prop"]), AO_PROP)
	_mat_interior = _shaded(plaster_material(_pal["interior"], _style()), AO_WALL)
	_mat_partition = _shaded(
		plaster_material(Color(_pal["interior"]).lightened(0.1), _style()), 
		AO_PARTITION)
	_mat_church = plaster_material(Color(0.7, 0.72, 0.74), _style())
	_mat_cover = _mat(Color(0.175, 0.17, 0.16))





func _style() -> int:
	if _arena == null:
		return MatchConfig.Style.DESERT




	var v: Variant = _arena.get("style")
	return MatchConfig.Style.DESERT if v == null else int(v)













const DESERT_FLAT_SHARE: = 0.58


const VILLAGES_FLAT_SHARE: = 1.0














func _wants_flat_roof() -> bool:
	if _is_city():
		return true

	if roof_terrace:
		return true
	if church or _style() != MatchConfig.Style.DESERT:
		return false




	var h: = (_country_detail_seed * 2654435761) ^ 2654435769
	var share: = VILLAGES_FLAT_SHARE if _is_villages() else DESERT_FLAT_SHARE
	return float(posmod(h >> 7, 1024)) / 1024.0 < share


func _is_city() -> bool:
	if _arena == null:
		return false
	var v: Variant = _arena.get("is_city")
	return false if v == null else bool(v)



func _is_villages() -> bool:
	if _arena == null:
		return false
	var v: Variant = _arena.get("is_villages")
	return false if v == null else bool(v)










func _shaded(m: StandardMaterial3D, ao: float) -> StandardMaterial3D:


	var s: StandardMaterial3D = (m.duplicate() as StandardMaterial3D) if shared_house_mats else m
	s.ao_enabled = true
	s.ao_texture = _ao_map(ao)
	s.ao_light_affect = 0.0
	s.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	return share(s)





static func _ao_map(v: float) -> Texture2D:
	var key: = int(round(v * 255.0))
	if _ao_cache.has(key):
		return _ao_cache[key]
	var img: = Image.create(1, 1, false, Image.FORMAT_RGB8)
	img.set_pixel(0, 0, Color(v, v, v))
	var tex: = ImageTexture.create_from_image(img)
	_ao_cache[key] = tex
	return tex





func _fade_mat(c: Color) -> StandardMaterial3D:



























	return _mat(c)


func _mat(c: Color) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.94
	m.metallic = 0.0
	return share(m)




















static var shared_house_mats: bool = not UserArgs.args.has("--oldhousemats")








static var merged_house_kit: bool = not UserArgs.args.has("--oldhousekit")

static var _shared_mats: Dictionary = {}

static var _sig_props: = PackedStringArray()

static var share_usec: = 0




static func share(m: StandardMaterial3D) -> StandardMaterial3D:
	if m == null or not shared_house_mats:
		return m
	var t0: = Time.get_ticks_usec()
	var key: = material_key(m)
	var have: StandardMaterial3D = _shared_mats.get(key)
	share_usec += Time.get_ticks_usec() - t0
	if have != null:
		return have
	_shared_mats[key] = m
	return m



static func shared_material_count() -> int:
	return _shared_mats.size()






static func material_key(m: StandardMaterial3D) -> String:
	if _sig_props.is_empty():
		for p in m.get_property_list():
			var usage: = int(p.usage)
			if usage & (PROPERTY_USAGE_GROUP | PROPERTY_USAGE_SUBGROUP | PROPERTY_USAGE_CATEGORY):
				continue
			var n: String = p.name
			if n.begins_with("resource_") or n == "script" or n.begins_with("metadata/"):
				continue
			_sig_props.append(n)
	var parts: = PackedStringArray()
	for n in _sig_props:
		var v: Variant = m.get(n)
		if n == "albedo_color":
			var c: Color = v
			parts.append("%d,%d,%d,%d" % [c.r8, c.g8, c.b8, c.a8])
		elif v is Object:
			parts.append(str((v as Object).get_instance_id()))
		else:
			parts.append(var_to_str(v))
	return ",".join(parts)










































const COL_ROOF_RUST: = Color(0.268, 0.196, 0.14)

const ROOF_MOTTLE: = 0.3


const ROOF_RUST_COVER: = 0.34










const SNOW_ROOF: = Color(0.78, 0.8, 0.845)
const SNOW_ROOF_SHADE: = Color(0.56, 0.6, 0.69)


const SNOW_ROOF_ROUGH: = 0.62

















const SAND_ROOF: = Color(0.76, 0.64, 0.455)
const SAND_ROOF_SHADE: = Color(0.545, 0.455, 0.33)



const SAND_ROOF_ROUGH: = 0.97







const SNOW_DEPTH: = 0.185





const ROOF_SECTION_W: = 2.55



const ROOF_SECTIONS_MIN: = 10


const ROOF_SHEET_T: = 0.085



const ROOF_BODY_T: = 0.14




const GABLE_FOOT: = 1.4


enum Gable{VERTICAL, HORIZONTAL, CHEVRON, SUNBURST}


enum GableHole{NONE, WINDOW, VENT, ROUND}


enum Dormer{NONE, VENT, GABLE, SHED, HIP}
enum Chimney{BRICK, RENDERED, HOODED}



const JOINERY_PAINTS: = [
	[Color(0.155, 0.115, 0.085), Color(0.245, 0.185, 0.13), 0.34], 
	[Color(0.17, 0.25, 0.33), Color(0.3, 0.4, 0.5), 0.2], 
	[Color(0.12, 0.23, 0.17), Color(0.24, 0.35, 0.27), 0.14], 
	[Color(0.38, 0.28, 0.13), Color(0.5, 0.4, 0.22), 0.1], 
	[Color(0.33, 0.12, 0.08), Color(0.45, 0.21, 0.14), 0.1], 
	[Color(0.56, 0.56, 0.52), Color(0.68, 0.68, 0.64), 0.12], 
]


const FACES_NO_BOTTOM: = 31
const FACES_NO_BACK: = 61


const FACES_SIDES_TOP: = 28



const ROOF_TEX_SCALE: = 5.5


const ROOF_BUMP: = 0.42
const ROOF_TEX_SIZE: = 512







static var _roof_maps_cache: Dictionary = {}
static var _country_roof_maps_cache: Dictionary = {}











static func roof_material(style: = MatchConfig.Style.DESERT) -> StandardMaterial3D:
	if not _roof_maps_cache.has(style):
		_roof_maps_cache[style] = _roof_maps(palette(style))
	return _roof_material_from_maps(_roof_maps_cache[style])






static func country_roof_material(style: int, finish: int) -> StandardMaterial3D:
	var index: = posmod(finish, _roof_finishes().size())
	var key: = Vector2i(_roof_key_style(style), index)
	if not _country_roof_maps_cache.has(key):
		var got: = _claim("croof:%d:%d" % [key.x, index])
		_country_roof_maps_cache[key] = got if not got.is_empty()\
		else _country_roof_maps(style, index)
	return _roof_material_from_maps(_country_roof_maps_cache[key])



static func _roof_finishes() -> Array:
	return Autumn.ROOFS if Autumn.on else COUNTRY_ROOF_FINISHES



static func _roof_key_style(style: int) -> int:
	return style + 100 if Autumn.on else style




static func _country_roof_maps(style: int, index: int) -> Array:
	var pal: = palette(style)
	var f: Dictionary = _roof_finishes()[index]
	pal["roof"] = f["roof"]
	pal["roof_rust"] = f["rust"]
	pal["roof_rust_cover"] = f["rust_cover"]
	pal["roof_broken"] = true
	if style == MatchConfig.Style.SNOW:
		pal["roof_snow"] = f["snow"]

	pal["roof_sand"] = float(pal.get("roof_sand", 0.0)) * COUNTRY_ROOF_SAND
	return _roof_maps(pal)












static var _pending: = {}


static func prewarm(style: int) -> void :
	_prewarm_one("plaster:%d" % style, func() -> Array:
		return _plaster_maps(palette(style)))
	_prewarm_one("floor", func() -> Array: return _floor_maps())
	for i in _roof_finishes().size():
		var index: = i
		_prewarm_one("croof:%d:%d" % [_roof_key_style(style), index], func() -> Array:
			return _country_roof_maps(style, index))


static func _prewarm_one(key: String, draw: Callable) -> void :
	if _pending.has(key):
		return
	var holder: Array = []
	var id: = WorkerThreadPool.add_task( func() -> void : holder.append(draw.call()), 
		false, "BuildingGen.prewarm " + key)
	_pending[key] = [id, holder]




static func _claim(key: String) -> Array:
	if not _pending.has(key):
		return []
	var e: Array = _pending[key]
	_pending.erase(key)
	WorkerThreadPool.wait_for_task_completion(int(e[0]))
	var holder: Array = e[1]
	return holder[0] if not holder.is_empty() else []





static func settle_prewarm() -> void :
	for key: String in _pending.keys():
		var maps: = _claim(key)
		if maps.is_empty():
			continue
		var bits: = key.split(":")
		if bits[0] == "plaster" and not _plaster_maps_cache.has(int(bits[1])):
			_plaster_maps_cache[int(bits[1])] = maps
		elif bits[0] == "floor" and _floor_maps_cache.is_empty():
			_floor_maps_cache = maps
		elif bits[0] == "croof":
			var k: = Vector2i(int(bits[1]), int(bits[2]))
			if not _country_roof_maps_cache.has(k):
				_country_roof_maps_cache[k] = maps








static func drop_prewarm() -> void :
	for key: String in _pending.keys():
		WorkerThreadPool.wait_for_task_completion(int(_pending[key][0]))
	_pending.clear()











static func roof_mat_for(style: int, b) -> StandardMaterial3D:

	if bool(b.get("is_barn")) or bool(b.get("vh_slate")):
		return BARN.debris_roof(style, b)

	var vr = b.get("vh_roof")
	if vr is Dictionary and not (vr as Dictionary).is_empty():
		return VROOF.debris(style, b)
	if b.roof_finish >= 0:
		return country_roof_material(style, b.roof_finish)
	if b.flat_finish >= 0:
		return desert_flat_material(style, b.flat_finish, bool(b.get("village_roof")))
	return roof_material(style)


static var _flat_roof_maps_cache: Dictionary = {}









static func desert_flat_material(style: int, finish: int, 
		villages: = false) -> StandardMaterial3D:
	var finishes: Array = VILLAGES_FLAT_FINISHES if villages else DESERT_FLAT_FINISHES
	var index: = posmod(finish, finishes.size())
	var key: = Vector3i(style, index, 1 if villages else 0)
	if not _flat_roof_maps_cache.has(key):
		var pal: = palette(style)
		var f: Dictionary = finishes[index]
		pal["roof"] = f["roof"]
		pal["roof_rust"] = f["rust"]
		pal["roof_rust_cover"] = f["rust_cover"]
		_flat_roof_maps_cache[key] = _roof_maps(pal)


	return _roof_material_from_maps(_flat_roof_maps_cache[key], 0.0 if villages else 0.08)


static func _roof_material_from_maps(maps: Array, metal: = 0.08) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color.WHITE
	m.metallic = metal
	m.roughness = 1.0
	m.albedo_texture = maps[0]
	m.normal_enabled = true
	m.normal_texture = maps[1]
	m.normal_scale = ROOF_BUMP
	m.roughness_texture = maps[2]
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.uv1_triplanar = true
	m.uv1_world_triplanar = not old_triplanar

	var s: = 1.0 / ROOF_TEX_SCALE
	m.uv1_scale = Vector3(s, s, s)



	m.uv1_triplanar_sharpness = 1.4


	return share(m)





static func _roof_maps(pal: Dictionary) -> Array:
	var n: = ROOF_TEX_SIZE
	var col_roof: Color = pal["roof"]
	var col_rust: Color = pal["roof_rust"]
	var rust_cover: float = pal["roof_rust_cover"]
	var snow_cover: float = pal["roof_snow"]
	var sand_cover: float = pal.get("roof_sand", 0.0)
	var broken_finish: = bool(pal.get("roof_broken", false))


	var swell: = FastNoiseLite.new()
	swell.seed = 20250814
	swell.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	swell.frequency = 0.01
	swell.fractal_octaves = 3
	swell.fractal_gain = 0.48


	var grain: = FastNoiseLite.new()
	grain.seed = 776411
	grain.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	grain.frequency = 0.075
	grain.fractal_octaves = 4
	grain.fractal_gain = 0.55




	var rust: = FastNoiseLite.new()
	rust.seed = 33119
	rust.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	rust.frequency = 0.017
	rust.fractal_octaves = 3
	rust.fractal_gain = 0.6



	var chips: = FastNoiseLite.new()
	chips.seed = 918271
	chips.noise_type = FastNoiseLite.TYPE_SIMPLEX
	chips.frequency = 0.034
	chips.fractal_octaves = 3
	chips.fractal_gain = 0.62

	var alb: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var rgh: = Image.create(n, n, false, Image.FORMAT_RGBA8)



	var hgt: = PackedFloat32Array()
	hgt.resize(n * n)

	for y in n:
		for x in n:
			var fx: = float(x)
			var fy: = float(y)
			var s: float = swell.get_noise_2d(fx, fy) * 0.5 + 0.5
			var g: float = grain.get_noise_2d(fx, fy) * 0.5 + 0.5
			var r: float = rust.get_noise_2d(fx, fy) * 0.5 + 0.5
			var chipped: float = chips.get_noise_2d(fx, fy) * 0.5 + 0.5


			hgt[y * n + x] = s * 0.82 + g * 0.18




			var edge: = 1.0 - rust_cover
			var t: = clampf((r - edge) / 0.22, 0.0, 1.0)
			t = t * t * (3.0 - 2.0 * t)
			if broken_finish:
				var chip_t: = clampf((chipped - 0.62) / 0.18, 0.0, 1.0)
				chip_t = chip_t * chip_t * (3.0 - 2.0 * chip_t)
				t = maxf(t, chip_t * 0.58)





			var lift: = 1.0 + (s - 0.5) * 2.0 * ROOF_MOTTLE + (g - 0.5) * 0.14
			var base: = col_roof.lerp(col_rust, t)
			alb.set_pixel(x, y, Color(
				clampf(base.r * lift, 0.0, 1.0), 
				clampf(base.g * lift, 0.0, 1.0), 
				clampf(base.b * lift, 0.0, 1.0), 1.0))



			var ro: = clampf(0.9 + t * 0.1 - (1.0 - s) * 0.16, 0.0, 1.0)















			if snow_cover > 0.0:
				var lie: = clampf((s - (0.62 - snow_cover * 0.62)) / 0.16, 
					0.0, 1.0)
				lie = lie * lie * (3.0 - 2.0 * lie)


				lie = clampf(lie * (0.82 + g * 0.36), 0.0, 1.0)
				var lit: = SNOW_ROOF.lerp(SNOW_ROOF_SHADE, 1.0 - s)
				alb.set_pixel(x, y, alb.get_pixel(x, y).lerp(lit, lie))
				hgt[y * n + x] = hgt[y * n + x] + lie * 0.3
				ro = lerpf(ro, SNOW_ROOF_ROUGH, lie)
















			if sand_cover > 0.0:
				var settle: = clampf(((1.0 - s) - (0.58 - sand_cover * 0.58))
					/ 0.2, 0.0, 1.0)
				settle = settle * settle * (3.0 - 2.0 * settle)


				settle = clampf(settle * (0.74 + g * 0.52), 0.0, 1.0)
				var laid: = SAND_ROOF.lerp(SAND_ROOF_SHADE, 1.0 - g)
				alb.set_pixel(x, y, alb.get_pixel(x, y).lerp(laid, settle))



				hgt[y * n + x] = hgt[y * n + x] + settle * 0.1
				ro = lerpf(ro, SAND_ROOF_ROUGH, settle)
			rgh.set_pixel(x, y, Color(ro, ro, ro, 1.0))

	var alb_t: = ImageTexture.create_from_image(alb)
	var rgh_t: = ImageTexture.create_from_image(rgh)
	return [alb_t, _height_to_normal(hgt, n, 0.012), rgh_t]














static func _height_to_normal(hgt: PackedFloat32Array, n: int, 
		slope: float, mip: = false) -> ImageTexture:
	var nrm: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	for y in n:
		for x in n:
			var xl: = hgt[y * n + (x + n - 1) % n]
			var xr: = hgt[y * n + (x + 1) % n]
			var yu: = hgt[((y + n - 1) % n) * n + x]
			var yd: = hgt[((y + 1) % n) * n + x]
			var dx: = (xr - xl) * float(n) * slope
			var dy: = (yd - yu) * float(n) * slope
			var v: = Vector3( - dx, - dy, 1.0).normalized()
			nrm.set_pixel(x, y, Color(v.x * 0.5 + 0.5, v.y * 0.5 + 0.5, 
				v.z * 0.5 + 0.5, 1.0))
	if mip:
		nrm.generate_mipmaps()
	return ImageTexture.create_from_image(nrm)

































const FLOOR_TILE: = 0.52










const FLOOR_TILES_PER_MAP: = 8

const FLOOR_GROUT: = 0.06





const FLOOR_TILE_VARY: = 0.13




const FLOOR_CHIP: = 0.05


const FLOOR_BUMP: = 0.5




const PLASTER_SCALE: = 3.4


const PLASTER_CELLS: = 5


const PLASTER_CRACK: = 0.022


const PLASTER_WOBBLE: = 0.16

const PLASTER_LOSS: = 0.09



const PLASTER_BRICKS: = 6
const PLASTER_COURSES: = 12


const PLASTER_BUMP: = 0.55

const INT_TEX_SIZE: = 512





const MUL_GROUT: = Color(0.72, 0.7, 0.65)
const MUL_CHIP: = Color(0.78, 0.73, 0.65)
const MUL_BRICK: = Color(0.86, 0.79, 0.68)
const MUL_MORTAR: = Color(0.76, 0.72, 0.65)
const MUL_CRACK: = Color(0.66, 0.62, 0.56)

static var _floor_maps_cache: Array = []



static var _plaster_maps_cache: Dictionary = {}



















static func rubble_material(style: = MatchConfig.Style.DESERT) -> StandardMaterial3D:
	if _rubble_cache.has(style):
		return _rubble_cache[style]
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color(palette(style)["roof_trim"]).darkened(0.16)
	m.roughness = 0.94
	m.metallic_specular = 0.05


	var scanned: StandardMaterial3D = RUBBLE_SCANS.chunk_material(m)
	if scanned != null:
		m = scanned
	_rubble_cache[style] = m
	return m



const RUBBLE_SCANS: = preload("res://scripts/world/rubble_scans.gd")


static var _rubble_cache: = {}


static func floor_material(col: Color) -> StandardMaterial3D:
	if _floor_maps_cache.is_empty():
		var got: = _claim("floor")
		_floor_maps_cache = got if not got.is_empty() else _floor_maps()
	return _skin_material(_floor_maps_cache, col, 
		FLOOR_TILE * float(FLOOR_TILES_PER_MAP), FLOOR_BUMP)



static func plaster_material(col: Color, 
		style: = MatchConfig.Style.DESERT) -> StandardMaterial3D:
	if not _plaster_maps_cache.has(style):
		var got: = _claim("plaster:%d" % style)
		_plaster_maps_cache[style] = got if not got.is_empty()\
		else _plaster_maps(palette(style))
	return _skin_material(_plaster_maps_cache[style], col, PLASTER_SCALE, 
		PLASTER_BUMP)





const FARM_ROOFS: = [3, 6, 8]



const FIELDSTONE_M: = 2.4
const FIELDSTONE_BUMP: = 0.9
const FIELDSTONE_TINT: = {
	MatchConfig.Style.SNOW: Color(0.96, 0.96, 0.98), 
	MatchConfig.Style.DESERT: Color(1.1, 1.0, 0.84), 
}
static var _fieldstone_cache: = {}






static func fieldstone_material(style: = MatchConfig.Style.DESERT) -> StandardMaterial3D:
	if _fieldstone_cache.has(style):
		return _fieldstone_cache[style]
	var maps: Array = []
	for nm: String in ["albedo", "normal", "rough"]:
		var path: = "res://Assets/Village/fieldstone_%s.png" % nm
		if not ResourceLoader.exists(path):
			return null
		maps.append(load(path))
	var tint: Color = FIELDSTONE_TINT.get(style, Color(1.0, 1.0, 0.97))
	var m: = _skin_material(maps, tint, FIELDSTONE_M, FIELDSTONE_BUMP)
	_fieldstone_cache[style] = m
	return m








const ROOF_TERRACE_M: = 9.6
const ROOF_TERRACE_BUMP: = 0.8

const ROOF_TERRACE_TINTS: = [Color(1.0, 0.98, 0.95), Color(0.9, 0.9, 0.89), Color(1.04, 0.95, 0.84), 
	Color(1.1, 1.09, 1.06)]
static var old_house_roof: = UserArgs.args.has("--oldhouseroof")
static var _roof_terrace_cache: = {}


static func roof_terrace_material(style: = MatchConfig.Style.DESERT, finish: = 0) -> StandardMaterial3D:
	var key: = style * 8 + posmod(finish, ROOF_TERRACE_TINTS.size())
	if _roof_terrace_cache.has(key):
		return _roof_terrace_cache[key]
	var maps: Array = []
	for nm: String in ["albedo", "normal", "rough"]:
		var path: = "res://Assets/Village/roof_terrace_%s.png" % nm
		if not ResourceLoader.exists(path):
			return null
		maps.append(load(path))
	var m: = _skin_material(maps, ROOF_TERRACE_TINTS[posmod(finish, ROOF_TERRACE_TINTS.size())], ROOF_TERRACE_M, 
		ROOF_TERRACE_BUMP)
	_roof_terrace_cache[key] = m
	return m






static var _village_plaster_shader: Shader = null


static func village_plaster_material(col: Color, 
		style: = MatchConfig.Style.DESERT) -> ShaderMaterial:
	if not _plaster_maps_cache.has(style):
		var got: = _claim("plaster:%d" % style)
		_plaster_maps_cache[style] = got if not got.is_empty()\
		else _plaster_maps(palette(style))
	var maps: Array = _plaster_maps_cache[style]
	if _village_plaster_shader == null:
		_village_plaster_shader = load("res://shaders/village_plaster.gdshader")
	var m: = ShaderMaterial.new()
	m.shader = _village_plaster_shader
	if UserArgs.args.has("--oldwallshade"):
		m.set_shader_parameter("shade_ao", 1.0)
	m.set_shader_parameter("plaster_albedo", maps[0])
	m.set_shader_parameter("plaster_normal", maps[1])
	m.set_shader_parameter("plaster_rough", maps[2])
	m.set_shader_parameter("tint", col)
	m.set_shader_parameter("metres", PLASTER_SCALE)
	m.set_shader_parameter("bump", PLASTER_BUMP)


	if not MudWalls.old_look and DesertMap.batch_on():
		for k: String in PLASTER_LOOK:
			m.set_shader_parameter(k, PLASTER_LOOK[k])
	return m


const PLASTER_LOOK: = {"pattern": 0.32, "stain": 0.34, "streak": 0.56, "foot_dark": 0.52, "trowel": 0.05}










static var old_triplanar: = UserArgs.args.has("--oldtriplanar")










static func _skin_material(maps: Array, col: Color, metres: float, 
		bump: float) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = 0.0
	m.roughness = 1.0
	m.albedo_texture = maps[0]
	m.normal_enabled = true
	m.normal_texture = maps[1]
	m.normal_scale = bump
	m.roughness_texture = maps[2]
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.uv1_triplanar = true
	m.uv1_world_triplanar = not old_triplanar
	var s: = 1.0 / metres
	m.uv1_scale = Vector3(s, s, s)
	m.uv1_triplanar_sharpness = 1.4
	return share(m)












static func _cell_rand(x: int, y: int, salt: int) -> float:
	var h: = (x * 374761393 + y * 668265263 + salt * 1274126177) & 2147483647
	h = ((h ^ (h >> 15)) * 1274126177) & 2147483647
	h = (h ^ (h >> 13)) & 2147483647
	return float(h >> 11) / float((1 << 20) - 1)









static func _floor_maps() -> Array:
	var n: = INT_TEX_SIZE
	var tiles: = FLOOR_TILES_PER_MAP





	var stain: = FastNoiseLite.new()
	stain.seed = 51221
	stain.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	stain.frequency = 0.006
	stain.fractal_octaves = 3


	var grit: = FastNoiseLite.new()
	grit.seed = 90210
	grit.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	grit.frequency = 0.09
	grit.fractal_octaves = 3

	var alb: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var rgh: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var hgt: = PackedFloat32Array()
	hgt.resize(n * n)

	var per: = float(n) / float(tiles)
	for y in n:
		for x in n:
			var tx: = int(float(x) / per)
			var ty: = int(float(y) / per)
			var u: = float(x) / per - float(tx)
			var v: = float(y) / per - float(ty)

			var g: = FLOOR_GROUT
			var in_grout: bool = u < g or u > 1.0 - g or v < g or v > 1.0 - g
			var chipped: bool = _cell_rand(tx, ty, 7) < FLOOR_CHIP

			var s: float = stain.get_noise_2d(float(x), float(y)) * 0.5 + 0.5
			var gr: float = grit.get_noise_2d(float(x), float(y)) * 0.5 + 0.5




			var tone: = 1.0 + (_cell_rand(tx, ty, 1) - 0.5) * 2.0 * FLOOR_TILE_VARY
			var mul: = Color(1.0, 1.0, 1.0)
			var h: = 1.0 + (_cell_rand(tx, ty, 3) - 0.5) * 0.09
			var ro: = 0.74
			if in_grout:
				mul = MUL_GROUT
				h = 0.55
				ro = 0.96
			elif chipped:
				mul = MUL_CHIP
				h = 0.72 + gr * 0.1
				ro = 0.97




			var lift: = tone * (0.86 + s * 0.14) * (0.96 + gr * 0.08)
			hgt[y * n + x] = h
			alb.set_pixel(x, y, Color(
				clampf(mul.r * lift, 0.0, 1.0), 
				clampf(mul.g * lift, 0.0, 1.0), 
				clampf(mul.b * lift, 0.0, 1.0), 1.0))
			rgh.set_pixel(x, y, Color(ro, ro, ro, 1.0))

	return _finish_skin(alb, rgh, hgt, n, 0.01)


























static func _plaster_maps(pal: Dictionary) -> Array:
	var mul_brick: Color = pal["brick"]
	var mul_mortar: Color = pal["mortar"]
	var n: = INT_TEX_SIZE
	var cells: = PLASTER_CELLS



	var mottle: = FastNoiseLite.new()
	mottle.seed = 4471
	mottle.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	mottle.frequency = 0.013
	mottle.fractal_octaves = 3

	var grit: = FastNoiseLite.new()
	grit.seed = 13377
	grit.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	grit.frequency = 0.11
	grit.fractal_octaves = 3

	var alb: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var rgh: = Image.create(n, n, false, Image.FORMAT_RGBA8)
	var hgt: = PackedFloat32Array()
	hgt.resize(n * n)

	var bw: = float(n) / float(PLASTER_BRICKS)
	var bh: = float(n) / float(PLASTER_COURSES)





	var jitter: = PackedVector2Array()
	var gone_at: = PackedByteArray()
	jitter.resize(cells * cells)
	gone_at.resize(cells * cells)
	for j in cells:
		for i in cells:
			jitter[j * cells + i] = Vector2(
				0.18 + _cell_rand(i, j, 11) * 0.64, 
				0.18 + _cell_rand(i, j, 12) * 0.64)
			gone_at[j * cells + i] = \
			1 if _cell_rand(i, j, 9) < PLASTER_LOSS else 0











	var wob_x: = PackedFloat32Array()
	var wob_y: = PackedFloat32Array()
	wob_x.resize(n)
	wob_y.resize(n)
	for i in n:
		var a: = TAU * float(i) / float(n)
		wob_x[i] = (sin(a * 3.0 + 1.3) * 0.62 + sin(a * 7.0 + 2.9) * 0.26)\
		* PLASTER_WOBBLE
		wob_y[i] = (sin(a * 3.0 + 0.7) * 0.62 + sin(a * 5.0 + 4.1) * 0.26)\
		* PLASTER_WOBBLE

	var to_cell: = float(cells) / float(n)
	for y in n:
		for x in n:
			var fx: = float(x)
			var fy: = float(y)
			var mo: float = mottle.get_noise_2d(fx, fy) * 0.5 + 0.5
			var gr: float = grit.get_noise_2d(fx, fy) * 0.5 + 0.5


			var p: = Vector2(fx * to_cell + wob_x[y], fy * to_cell + wob_y[x])




			var bx0: = floori(p.x)
			var by0: = floori(p.y)
			var d1: = 1000000000.0
			var d2: = 1000000000.0
			var cell: = 0
			for oy in range(-1, 2):
				for ox in range(-1, 2):
					var ci: = bx0 + ox
					var cj: = by0 + oy


					var k: = posmod(cj, cells) * cells + posmod(ci, cells)
					var j2: Vector2 = jitter[k]
					var d: = p.distance_to(
						Vector2(float(ci) + j2.x, float(cj) + j2.y))
					if d < d1:
						d2 = d1
						d1 = d
						cell = k
					elif d < d2:
						d2 = d

			var edge: = d2 - d1
			var gone: bool = gone_at[cell] == 1

			var lift: = 0.9 + mo * 0.16 + (gr - 0.5) * 0.05
			var mul: = Color(lift, lift, lift)
			var h: = 1.0 + (mo - 0.5) * 0.22
			var ro: = 0.9





			var lt: = smoothstep(0.0, 0.035, edge) if gone else 0.0
			if lt > 0.0:


				var course: = int(fy / bh)
				var off: = 0.5 * float(course & 1)
				var brick: = int(fx / bw + off)
				var iu: = fx / bw + off - float(brick)
				var iv: = fy / bh - float(course)

				var joint: bool = iu < 0.045 or iu > 0.955\
				or iv < 0.085 or iv > 0.915
				var btone: = 0.84 + _cell_rand(brick, course, 5) * 0.3
				var bmul: = (mul_mortar if joint else mul_brick) * btone
				bmul.a = 1.0


				mul = mul.lerp(bmul, lt)
				h = lerpf(h, 0.6 if joint else 0.78, lt)
				ro = lerpf(ro, 0.97, lt)




			var cs: = (1.0 - smoothstep(0.0, PLASTER_CRACK, edge)) * (1.0 - lt)
			if cs > 0.0:
				mul = mul.lerp(MUL_CRACK, cs)
				h -= cs * 0.12
				ro = lerpf(ro, 0.98, cs)

			hgt[y * n + x] = h
			alb.set_pixel(x, y, Color(
				clampf(mul.r, 0.0, 1.0), 
				clampf(mul.g, 0.0, 1.0), 
				clampf(mul.b, 0.0, 1.0), 1.0))
			rgh.set_pixel(x, y, Color(ro, ro, ro, 1.0))

	return _finish_skin(alb, rgh, hgt, n, 0.013)











static func _finish_skin(alb: Image, rgh: Image, hgt: PackedFloat32Array, 
		n: int, slope: float) -> Array:
	var nrm: = _height_to_normal(hgt, n, slope, true)
	alb.generate_mipmaps()
	rgh.generate_mipmaps()
	return [ImageTexture.create_from_image(alb), nrm, 
		ImageTexture.create_from_image(rgh)]











func _split(r: Rect2, depth: int) -> void :

	if barn:
		_add_room(r)
		return
	var long_x: bool = r.size.x >= r.size.y
	var span: float = r.size.x if long_x else r.size.y
	var other: float = r.size.y if long_x else r.size.x



	var can_split: bool = span >= MIN_ROOM * 2.0 + WALL_T and depth < 4
	if can_split and depth >= 2 and _rng.randf() < 0.28:
		can_split = false
	if not can_split or other < MIN_ROOM * 0.9:
		_add_room(r)
		return

	var lo: = MIN_ROOM + WALL_T * 0.5
	var hi: = span - MIN_ROOM - WALL_T * 0.5










	var at: = -1.0
	for attempt in 10:
		var t: float = _rng.randf_range(lo, hi)
		if _cut_clear(r, long_x, t):
			at = t
			break
	if at < 0.0:
		_add_room(r)
		return

	var a: Rect2
	var b: Rect2
	if long_x:
		a = Rect2(r.position.x, r.position.y, at - WALL_T * 0.5, r.size.y)
		b = Rect2(r.position.x + at + WALL_T * 0.5, r.position.y, 
			r.size.x - at - WALL_T * 0.5, r.size.y)
	else:
		a = Rect2(r.position.x, r.position.y, r.size.x, at - WALL_T * 0.5)
		b = Rect2(r.position.x, r.position.y + at + WALL_T * 0.5, 
			r.size.x, r.size.y - at - WALL_T * 0.5)




	var wall_c: Vector3
	var wall_dir: Vector3
	var wall_len: float
	if long_x:
		wall_c = Vector3(r.position.x + at, 0.0, r.position.y + r.size.y * 0.5)
		wall_dir = Vector3(0, 0, 1)
		wall_len = r.size.y
	else:
		wall_c = Vector3(r.position.x + r.size.x * 0.5, 0.0, r.position.y + at)
		wall_dir = Vector3(1, 0, 0)
		wall_len = r.size.x

	var door_at: = _rng.randf_range(-0.34, 0.34) * (wall_len - DOOR_W)
	_pierced_wall(wall_c, wall_dir, wall_len, [
		{"at": door_at, "w": DOOR_W, "door": true}, 
	], false, Vector3.ZERO, _split_h)

	_split(a, depth + 1)
	_split(b, depth + 1)





func _cut_clear(r: Rect2, long_x: bool, t: float) -> bool:
	var a: Vector2
	var b: Vector2
	if long_x:
		a = Vector2(r.position.x + t, r.position.y)
		b = Vector2(r.position.x + t, r.position.y + r.size.y)
	else:
		a = Vector2(r.position.x, r.position.y + t)
		b = Vector2(r.position.x + r.size.x, r.position.y + t)

	for o in _b.openings:




		if not o.is_door:
			continue
		var p: = Vector2(o.pos.x, o.pos.z)
		var ab: = b - a
		var l2: = ab.length_squared()
		var proj: = a if l2 < 0.0001\
		else a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		if p.distance_to(proj) < CLEAR_R:
			return false
	return true


func _add_room(r: Rect2) -> void :
	var room: = Room.new()
	room.rect = r
	room.centre = Vector3(r.position.x + r.size.x * 0.5, 0.0, 
		r.position.y + r.size.y * 0.5)
	_b.rooms.append(room)








func _shell() -> void :


	var spans: = _exterior_spans()

	if not vhouse.is_empty():
		VHOUSE.plan(self, spans)
		for sp in spans:
			VHOUSE.pierce(self, sp)
			if slice_ok:
				await CampaignBuild.point(&"house_walls")
		VHOUSE.party_walls(self)
		return
	_choose_doors(spans)

	HOUSE_PLAN.plan(self, spans)
	for sp in spans:
		_pierce_span(sp)

		if slice_ok:
			await CampaignBuild.point(&"house_walls")
	_party_walls()















func _exterior_spans() -> Array:
	var out: Array = []
	for i in _b.wings.size():
		var r: Rect2 = _b.wings[i]
		var h: float = _b.wing_h[i]
		for face in 4:
			var span: = _face_span(r, face)
			var lo: float = span[0]
			var hi: float = span[1]

			var blocked: Array = []
			for j in _b.wings.size():
				if j == i:
					continue
				var o: Rect2 = _b.wings[j]
				if not _faces_meet(r, o, face):
					continue
				var os: = _face_span(o, _opposite(face))
				var a: = maxf(lo, os[0])
				var bb: = minf(hi, os[1])
				if bb - a > 0.05:
					blocked.append(Vector2(a, bb))
			for iv in _subtract(lo, hi, blocked):
				var length: float = iv.y - iv.x
				if length < 0.3:
					continue
				out.append(_span_entry(i, face, r, h, iv.x, iv.y))
	return out




func _face_span(r: Rect2, face: int) -> Array:
	if face <= 1:
		return [r.position.x, r.position.x + r.size.x]
	return [r.position.y, r.position.y + r.size.y]


static func _opposite(face: int) -> int:
	return [1, 0, 3, 2][face]









static func _faces_meet(r: Rect2, o: Rect2, face: int) -> bool:
	const EPS: = 0.005
	match face:
		0: return absf((o.position.y + o.size.y) - r.position.y) < EPS
		1: return absf(o.position.y - (r.position.y + r.size.y)) < EPS
		2: return absf((o.position.x + o.size.x) - r.position.x) < EPS
		_: return absf(o.position.x - (r.position.x + r.size.x)) < EPS




static func _subtract(lo: float, hi: float, cuts: Array) -> Array:
	var out: Array = [Vector2(lo, hi)]
	for c: Vector2 in cuts:
		var next: Array = []
		for iv: Vector2 in out:
			if c.y <= iv.x or c.x >= iv.y:
				next.append(iv)
				continue
			if c.x > iv.x:
				next.append(Vector2(iv.x, c.x))
			if c.y < iv.y:
				next.append(Vector2(c.y, iv.y))
		out = next
	return out



func _span_entry(wing: int, face: int, r: Rect2, h: float, 
		a: float, bb: float) -> Dictionary:
	var mid: = (a + bb) * 0.5
	var c: Vector3
	var dir: Vector3
	var n: Vector3
	match face:
		0:
			c = Vector3(mid, 0, r.position.y)
			dir = Vector3(1, 0, 0)
			n = Vector3(0, 0, -1)
		1:
			c = Vector3(mid, 0, r.position.y + r.size.y)
			dir = Vector3(1, 0, 0)
			n = Vector3(0, 0, 1)
		2:
			c = Vector3(r.position.x, 0, mid)
			dir = Vector3(0, 0, 1)
			n = Vector3(-1, 0, 0)
		_:
			c = Vector3(r.position.x + r.size.x, 0, mid)
			dir = Vector3(0, 0, 1)
			n = Vector3(1, 0, 0)
	return {"wing": wing, "face": face, "c": c, "dir": dir, "n": n, 
		"len": bb - a, "h": h, "door": false}









func _choose_doors(spans: Array) -> void :

	if barn:
		BARN.choose_doors(self, spans)
		return

	var best: = {}
	for i in spans.size():
		var sp: Dictionary = spans[i]
		if sp.len <= DOOR_W + 2.4:
			continue
		var f: int = sp.face
		if not best.has(f) or spans[best[f]].len < sp.len:
			best[f] = i
	if best.is_empty():
		return

	var faces: Array = best.keys()
	for i in range(faces.size() - 1, 0, -1):
		var j: = _rng.randi_range(0, i)
		var tmp = faces[i]
		faces[i] = faces[j]
		faces[j] = tmp



	if _front >= 0 and best.has(_front) and not (_front in faces.slice(0, 2)):
		faces[0] = _front

	var want: = 2 if _rng.randf() >= 0.45 else 3
	for k in mini(want, faces.size()):
		spans[best[faces[k]]].door = true



func _pierce_span(sp: Dictionary) -> void :

	if barn:
		BARN.pierce(self, sp)
		return
	var length: float = sp.len
	var openings: = []
	if sp.door:

		var d_at: float = _rng.randf_range(-0.3, 0.3) * (length - DOOR_W)
		if sp.has("door_at"):
			d_at = float(sp.door_at)
		openings.append({
			"at": d_at, 
			"w": DOOR_W, "door": true, 
		})




	if length >= 2.9:
		var n_win: = maxi(1, int(length / 3.4))
		for k in n_win:
			var t: = (float(k) + 0.5) / float(n_win)
			var at: = (t - 0.5) * (length - WINDOW_W - 0.8)
			var clash: = false
			for o in openings:
				if absf(o.at - at) < (o.w + WINDOW_W) * 0.5 + 0.45:
					clash = true
					break
			if clash or _rng.randf() < 0.18:
				continue

			if not HOUSE_PLAN.window_ok(self, sp, at):
				continue
			openings.append({"at": at, "w": WINDOW_W, "door": false})

	_pierced_wall(sp.c, sp.dir, length, openings, true, sp.n, sp.h)









func _party_walls() -> void :
	for i in _b.wings.size():
		var r: Rect2 = _b.wings[i]
		for j in range(i + 1, _b.wings.size()):
			var o: Rect2 = _b.wings[j]
			for face in 4:
				if not _faces_meet(r, o, face):
					continue
				var a: = _face_span(r, face)
				var bb: = _face_span(o, _opposite(face))
				var lo: = maxf(a[0], bb[0])
				var hi: = minf(a[1], bb[1])
				if hi - lo < 0.3:
					continue
				var sp: = _span_entry(i, face, r, minf(_b.wing_h[i], 
					_b.wing_h[j]), lo, hi)
				var openings: = []
				if hi - lo > DOOR_W + 1.6:
					openings.append({
						"at": _rng.randf_range(-0.26, 0.26) * (hi - lo - DOOR_W), 
						"w": DOOR_W, "door": true})
				_pierced_wall(sp.c, sp.dir, hi - lo, openings, false, sp.n, sp.h)









func _pierced_wall(c: Vector3, dir: Vector3, len: float, openings: Array, 
		exterior: bool, normal: = Vector3.ZERO, h: = WALL_H) -> void :
	openings.sort_custom( func(a, b): return a.at < b.at)


	if not vhouse.is_empty():
		var outer: bool = normal.length_squared() > 0.5
		_span_t = VHOUSE.thick(outer)
		_span_off = normal.normalized() * ((WALL_T - _span_t) * 0.5) if outer else Vector3.ZERO

	var past: = VHOUSE.corners(_b.wings, c, dir, len) if exterior and not vhouse.is_empty() else Vector2.ZERO



	var cursor: = - len * 0.5 - past.x
	var first: = true
	for o in openings:
		var o_lo: float = o.at - o.w * 0.5
		if o_lo > cursor + 0.05:
			_wall_span(c, dir, cursor, o_lo, h, _mat_wall, 
				{"interior": exterior, "inward": - normal, "exterior": exterior, 
				"support": true, "skin_past": Vector2(past.x if first else 0.0, 0.0)})
		cursor = o.at + o.w * 0.5
		first = false
	if cursor < len * 0.5 + past.y - 0.05:
		_wall_span(c, dir, cursor, len * 0.5 + past.y, h, _mat_wall, 
			{"interior": exterior, "inward": - normal, "exterior": exterior, 
			"support": true, "skin_past": Vector2(past.x if first else 0.0, past.y)})


	for o in openings:
		var lo: float = o.at - o.w * 0.5
		var hi: float = o.at + o.w * 0.5
		var at: Vector3 = c + dir * float(o.at)

		var sill_id: = -1
		var head_id: = -1
		if o.door:

			_wall_span(c, dir, lo, hi, LINTEL, _mat_trim, 
				{"base": h - LINTEL, "walk": false, "slots": false, "sight": false, 
				"interior": exterior, "inward": - normal, "exterior": exterior})
			head_id = _last_span_id
		else:














			_wall_span(c, dir, lo, hi, SILL_H, _mat_wall, 
				{"interior": exterior, "inward": - normal, "exterior": exterior, 
				"window": - normal if exterior else Vector3.ZERO})
			sill_id = _last_span_id


			if not vhouse.is_empty() and sill_id >= 0 and sill_id < _arena.boxes.size():
				_arena.boxes[sill_id]["vh_sill"] = true
			var head_base: = SILL_H + WINDOW_H
			_wall_span(c, dir, lo, hi, maxf(h - head_base, 0.15), _mat_trim, 
				{"base": head_base, "walk": false, "slots": false, "sight": false, 
				"interior": exterior, "inward": - normal, "exterior": exterior})
			head_id = _last_span_id

		var op: = Opening.new()
		op.w = float(o.w)
		op.pos = Vector3(at.x, 0.0, at.z)


		op.normal = normal if exterior else Vector3( - dir.z, 0.0, dir.x)
		op.exterior = exterior
		op.is_door = o.door
		op.wall_h = h
		op.sill_id = sill_id
		op.head_id = head_id
		if not vhouse.is_empty():
			op.t = _span_t
			op.off = _span_off.dot(op.normal)
		_b.openings.append(op)
		if not exterior:
			continue
		if o.door:
			_b.doors.append(op)
		else:
			_b.windows.append(op)
	_span_t = WALL_T
	_span_off = Vector3.ZERO



var _span_t: = WALL_T
var _span_off: = Vector3.ZERO

















func _wall_span(c: Vector3, dir: Vector3, from: float, to: float, h: float, 
		mat: Material, opts: Dictionary) -> void :
	_last_span_id = -1
	var mid: float = (from + to) * 0.5
	var span: float = to - from
	if span <= 0.02 or h <= 0.02:
		return
	var base: float = opts.get("base", 0.0)
	var at: = c + dir * mid + Vector3(0, base, 0) + _span_off
	var along_x: bool = absf(dir.x) > absf(dir.z)
	var size: = Vector3(span, h, _span_t) if along_x else Vector3(_span_t, h, span)
	var reg: = opts.duplicate()
	reg.erase("skin_past")
	reg["frail"] = true

	if _span_t < WALL_T:
		reg["as_thick"] = WALL_T



	if HOUSE_INSIDE.plain_on and _arena.get("skin") != null and not _is_city():
		reg["plain"] = true
		if opts.get("exterior", false):
			mat = _mat_church if church else _mat_country_wall

			if not vhouse.is_empty():
				mat = VHOUSE.span_material(self, at, mat)
		else:
			if _inside_paint.is_empty():
				_inside_paint = HOUSE_INSIDE.paints(self)
			mat = _inside_paint.upper






	if opts.get("exterior", false):
		var inward: Vector3 = opts.get("inward", Vector3.ZERO)
		if inward.length_squared() > 0.01:
			reg["dry"] = inward.normalized()
	else:
		reg["dry"] = Vector3.UP
	var id: int = _arena.add_box(at, size, mat, reg)
	_last_span_id = id

	if id >= 0:
		_inside_spans.append({"id": id, "at": at, "span": span, "h": h, "along_x": along_x, 
			"exterior": bool(opts.get("exterior", false)), "t": _span_t, 
			"inward": (opts.get("inward", Vector3.ZERO) as Vector3)})
	if frame != null and id >= 0:
		frame.own(id)
		if opts.get("support", false):


			frame.add_support(id, span * h, opts.get("exterior", false), 
				Rect2(at.x - size.x * 0.5, at.z - size.z * 0.5, size.x, size.z))




	if opts.get("interior", false):
		var inward: Vector3 = opts.get("inward", Vector3.ZERO)
		if inward.length_squared() > 0.01:
			if not _is_city():
				var outer_mat: Material = _mat_church if church else _mat_country_wall
				if not vhouse.is_empty():
					outer_mat = VHOUSE.span_material(self, at, outer_mat)
				var outward: = - inward.normalized()


				var sp: Vector2 = opts.get("skin_past", Vector2.ZERO)
				if dir.x + dir.z < 0.0:
					sp = Vector2(sp.y, sp.x)
				_breakable_wall_face(id, at, span, h, along_x, outward, outer_mat, VHOUSE.wrap(sp, 0.044, 0.016))






				if float(opts.get("base", 0.0)) < 0.02 and not _is_villages() and not farm:
					_breakable_wall_band(id, at, span, minf(0.48, h), along_x, 
						outward, _mat_country_wood if vhouse.is_empty() else VHOUSE.plinth_material(self), VHOUSE.wrap(sp, 0.1125, 0.044))
			_line_wall(id, at, span, h, along_x, inward.normalized(), _mat_interior)
	else:














		var side: = Vector3(0, 0, 1) if along_x else Vector3(1, 0, 0)
		_line_wall(id, at, span, h, along_x, side, _mat_partition)
		_line_wall(id, at, span, h, along_x, - side, _mat_partition)





		if _arena.skin == null:
			var cap_off: = Vector3(0, h + 0.02, 0)
			var cap_size: = Vector3(span, 0.03, _span_t + 0.05) if along_x\
			else Vector3(_span_t + 0.05, 0.03, span)
			var cap: MeshInstance3D = _decor(at + cap_off, cap_size, 
				_mat_partition)
			cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_arena.attach_skin(id, cap, cap_off)







func _breakable_wall_face(id: int, at: Vector3, span: float, h: float, 
		along_x: bool, outward: Vector3, mat: Material, past: = Vector2.ZERO) -> void :
	if id < 0:
		return
	var run: = span + past.x + past.y
	var size: = Vector3(run, h, 0.028) if along_x else Vector3(0.028, h, run)
	var off: = Vector3(0, h * 0.5, 0) + outward * (_span_t * 0.5 + 0.03)
	var face: MeshInstance3D = _decor(at + off + (Vector3(1, 0, 0) if along_x else Vector3(0, 0, 1)) * ((past.y - past.x) * 0.5), size, mat)
	face.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arena.attach_skin(id, face, off, past)





func _breakable_wall_band(id: int, at: Vector3, span: float, band_h: float, 
		along_x: bool, outward: Vector3, mat: Material, past: = Vector2.ZERO) -> void :
	if id < 0 or band_h <= 0.04:
		return
	var run: = span + past.x + past.y



	var back: = 0.0375 if FaceFix.old else 0.044
	var thick: = 0.1125 - back
	var size: = Vector3(run, band_h, thick) if along_x\
	else Vector3(thick, band_h, run)
	var off: = Vector3(0, band_h * 0.5, 0)\
	+ outward * (_span_t * 0.5 + back + thick * 0.5)
	var band: MeshInstance3D = _decor(at + off + (Vector3(1, 0, 0) if along_x else Vector3(0, 0, 1)) * ((past.y - past.x) * 0.5), size, mat)
	_arena.attach_skin(id, band, off, past)































func _line_wall(id: int, at: Vector3, span: float, h: float, along_x: bool, 
		outward: Vector3, mat: Material) -> void :
	if _arena.skin != null:
		return
	var size: = Vector3(span, h, 0.035) if along_x else Vector3(0.035, h, span)
	var off: = Vector3(0, h * 0.5, 0) + outward * (_span_t * 0.5 + 0.024)
	var lining: MeshInstance3D = _decor(at + off, size, mat)
	lining.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arena.attach_skin(id, lining, off)








func _furnish() -> void :

	if barn:
		BARN.furnish(self)
		return
	for room in _b.rooms:
		_cur_role = room.role
		var r: = room.rect
		var big: bool = maxf(r.size.x, r.size.y) > BIG_ROOM

		var n: = 1 if not big else 2
		if r.size.x * r.size.y > 34.0:
			n += 1
		for i in n:
			if _rng.randf() < 0.22:
				continue


			var inset: = 1.25
			if r.size.x < inset * 2.4 or r.size.y < inset * 2.4:
				continue
			var p: = Vector3(
				_rng.randf_range(r.position.x + inset, r.position.x + r.size.x - inset), 
				0.0, 
				_rng.randf_range(r.position.y + inset, r.position.y + r.size.y - inset))
			if _near_opening(p) or _near_stairs(p):
				continue
			var tall: bool = _rng.randf() < 0.2
			var s: = Vector3(
				_rng.randf_range(0.85, 1.7), 
				2.3 if tall else _rng.randf_range(0.75, 1.15), 
				_rng.randf_range(0.85, 1.7))





			if not old_roof_places and _blocks_door(p, s):
				door_props_dropped += 1
				continue





			var fid: int = _stand(p, s, tall, Vector3.ZERO, false)
			if frame != null:
				frame.own(fid)
			if fid >= 0:
				_props.append(Rect2(p.x - s.x * 0.5, p.z - s.z * 0.5, s.x, s.z))



		if big and _rng.randf() < 0.6:
			var along_x: bool = r.size.x >= r.size.y
			var l: float = minf((r.size.x if along_x else r.size.y) * 0.42, 3.4)
			var p2: = Vector3(
				r.position.x + r.size.x * _rng.randf_range(0.3, 0.7), 0.0, 
				r.position.y + r.size.y * _rng.randf_range(0.3, 0.7))
			var s2: = Vector3(l, WALL_H, WALL_T) if along_x\
			else Vector3(WALL_T, WALL_H, l)


			var half_v: = (Vector3(l, 0, 0) if along_x else Vector3(0, 0, l)) * 0.5
			if _near_opening(p2) or _near_opening(p2 + half_v)\
			or _near_opening(p2 - half_v) or _near_stairs(p2)\
			or _near_stairs(p2 + half_v) or _near_stairs(p2 - half_v):
				continue
			if not old_roof_places and _blocks_door(p2, s2):
				door_props_dropped += 1
				continue

			var stub_o: = {"frail": true}
			var stub_m: Material = _mat_wall
			var stub_plain: bool = HOUSE_INSIDE.plain_on and _arena.get("skin") != null and not _is_city()
			if stub_plain:
				stub_o["plain"] = true
				stub_o["dry"] = Vector3.UP
				if _inside_paint.is_empty():
					_inside_paint = HOUSE_INSIDE.paints(self)
				stub_m = _inside_paint.upper

			var st: = WALL_T if vhouse.is_empty() else VHOUSE.thick(false)
			var sb: = Vector3(l, WALL_H, st) if along_x else Vector3(st, WALL_H, l)
			if st < WALL_T:
				stub_o["as_thick"] = WALL_T
			var sid: int = _arena.add_box(p2, sb, stub_m, stub_o)
			if sid >= 0:
				_props.append(Rect2(p2.x - s2.x * 0.5, p2.z - s2.z * 0.5, s2.x, s2.z))
				if stub_plain:
					_inside_spans.append({"id": sid, "at": p2, "span": l, "h": WALL_H, "along_x": along_x, 
						"exterior": false, "inward": Vector3.ZERO, "t": st})
			if frame != null and sid >= 0:
				frame.own(sid)


				frame.add_support(sid, l * WALL_H, false, 
					Rect2(p2.x - sb.x * 0.5, p2.z - sb.z * 0.5, sb.x, sb.z))

























static var rooms_on: bool = not UserArgs.args.has("--oldhouserooms")



const END_MIN: = 3.6
const END_MAX: = 5.6
const MID_MIN: = 5.2
const ACROSS_MIN: = 5.2
const TWO_DOORS: = 9.5

static var end_rooms_made: = 0
static var cover_made: = 0

var _props: Array[Rect2] = []

var _inside_spans: Array = []

var _inside_paint: Dictionary = {}

const HOUSE_INSIDE: = preload("res://scripts/world/house_inside.gd")
var _in_rng: = RandomNumberGenerator.new()


func _interiors(seed_v: int) -> void :
	if not rooms_on or _b == null:
		return

	if barn:
		return
	_in_rng.seed = (seed_v ^ 3101127) * 31 + 17

	var n: = _b.rooms.size()
	var planned: bool = not _plan.is_empty()
	for ri in n:


		if planned:
			if (_plan.cuts as Array).is_empty():
				_stubs(_b.rooms[ri])
			continue

		if not _end_rooms(ri):
			_stubs(_b.rooms[ri])
	for room in _b.rooms:
		_cover_room(room)

	HOUSE_INSIDE.floors(self)



func _room_h(r: Rect2) -> float:
	for i in _b.wings.size():
		if (_b.wings[i] as Rect2).grow(0.2).encloses(r):
			return _b.wing_h[i]
	return WALL_H



func _wall_line_free(r: Rect2, long_x: bool, t: float) -> bool:
	var a: Vector2
	var b: Vector2
	if long_x:
		a = Vector2(r.position.x + t, r.position.y)
		b = Vector2(r.position.x + t, r.end.y)
	else:
		a = Vector2(r.position.x, r.position.y + t)
		b = Vector2(r.end.x, r.position.y + t)
	var steps: = maxi(2, int(ceil(a.distance_to(b) / 0.6)))
	for i in steps + 1:
		var q: = a.lerp(b, float(i) / float(steps))
		if _near_stairs(Vector3(q.x, 0.0, q.y)):
			return false
	var band: = Rect2(minf(a.x, b.x), minf(a.y, b.y), absf(b.x - a.x), absf(b.y - a.y)).grow(WALL_T * 0.5 + 0.75)
	for pr in _props:
		if band.intersects(pr):
			return false

	for o in _b.windows:
		var w: = Vector2(o.pos.x, o.pos.z)
		if w.distance_to(a) < WINDOW_W * 0.5 + WALL_T * 0.5 + 0.06 or w.distance_to(b) < WINDOW_W * 0.5 + WALL_T * 0.5 + 0.06:
			return false
	return true




func _wall_places(r: Rect2, long_x: bool) -> Array[float]:
	var span: float = r.size.x if long_x else r.size.y
	var free: Array[float] = []
	var t: = END_MIN + WALL_T * 0.5
	while t <= span - END_MIN - WALL_T * 0.5 + 0.001:
		if _cut_clear(r, long_x, t) and _wall_line_free(r, long_x, t):
			free.append(t)
		t += 0.15
	return free




func _wall_doors(wall_c: Vector3, wall_dir: Vector3, across: float) -> Array:
	var two: bool = across > TWO_DOORS
	for attempt in 8:
		var ats: Array[float] = []
		if two:
			var off: = maxf(DOOR_W * 0.5 + 0.45, across * 0.5 - (DOOR_W * 0.5 + 1.1) - _in_rng.randf() * across * 0.08)
			ats = [ - off, off]
		else:
			ats = [_in_rng.randf_range(-0.32, 0.32) * maxf(across - DOOR_W - 1.6, 0.0)]
		var ok: = true
		for at: float in ats:
			var dc: = wall_c + wall_dir * at
			var half: = Vector2(DOOR_W * 0.5 + 0.6, DOOR_APRON) if absf(wall_dir.x) > 0.5\
			else Vector2(DOOR_APRON, DOOR_W * 0.5 + 0.6)
			var apron: = Rect2(Vector2(dc.x, dc.z) - half, half * 2.0)
			for pr in _props:
				if apron.intersects(pr):
					ok = false
					break
			if not ok:
				break
		if ok:
			var out: Array = []
			for at: float in ats:
				out.append({"at": at, "w": DOOR_W, "door": true})
			return out
	return []


func _end_rooms(ri: int) -> bool:
	var room: Room = _b.rooms[ri]
	var r: Rect2 = room.rect


	var long_x: bool = r.size.x >= r.size.y
	var free: Array[float] = []
	for pass_i in 2:
		var lx: bool = long_x if pass_i == 0 else not long_x
		var sp: float = r.size.x if lx else r.size.y
		var ac: float = r.size.y if lx else r.size.x
		if ac < ACROSS_MIN or sp < END_MIN * 2.0 + WALL_T:
			continue
		free = _wall_places(r, lx)
		if not free.is_empty():
			long_x = lx
			break
	if free.is_empty():
		return false
	var span: float = r.size.x if long_x else r.size.y
	var across: float = r.size.y if long_x else r.size.x
	var h: = _room_h(r)



	var want: Array[float] = []
	var ends: Array[float] = []
	for f in free:
		if f <= END_MAX + WALL_T * 0.5 or f >= span - END_MAX - WALL_T * 0.5:
			ends.append(f)
	var first: float = ends[_in_rng.randi() % ends.size()] if not ends.is_empty() else free[_in_rng.randi() % free.size()]
	want.append(first)
	if not church and span >= END_MIN * 2.0 + MID_MIN + WALL_T * 2.0:
		var second: = -1.0
		var far: = 0.0
		for f in free:
			var gap: = absf(f - first) - WALL_T
			if gap < MID_MIN:
				continue
			if gap > far:
				far = gap
				second = f
		if second >= 0.0:
			want.append(second)
	want.sort()
	var cuts: Array[float] = []
	for c in want:
		var wall_c: Vector3
		var wall_dir: Vector3
		if long_x:
			wall_c = Vector3(r.position.x + c, 0.0, r.position.y + r.size.y * 0.5)
			wall_dir = Vector3(0, 0, 1)
		else:
			wall_c = Vector3(r.position.x + r.size.x * 0.5, 0.0, r.position.y + c)
			wall_dir = Vector3(1, 0, 0)
		var doors: = _wall_doors(wall_c, wall_dir, across)
		if doors.is_empty():
			continue
		_pierced_wall(wall_c, wall_dir, across, doors, false, Vector3.ZERO, h)
		cuts.append(c)
		end_rooms_made += 1
	if cuts.is_empty():
		return false

	var edges: Array[float] = [0.0]
	for c in cuts:
		edges.append(c - WALL_T * 0.5)
		edges.append(c + WALL_T * 0.5)
	edges.append(span)
	var rects: Array[Rect2] = []
	for i in range(0, edges.size(), 2):
		var lo: float = edges[i]
		var hi: float = edges[i + 1]
		if long_x:
			rects.append(Rect2(r.position.x + lo, r.position.y, hi - lo, r.size.y))
		else:
			rects.append(Rect2(r.position.x, r.position.y + lo, r.size.x, hi - lo))
	rects.sort_custom( func(x, y): return x.get_area() > y.get_area())
	room.rect = rects[0]
	room.centre = Vector3(room.rect.get_center().x, 0.0, room.rect.get_center().y)
	for i in range(1, rects.size()):
		_add_room(rects[i])
	return true







const STUB_MIN: = 2.4
const STUB_MAX: = 3.6
const STUB_PASS: = 3.2
const STUB_SIDE: = 2.6
static var stubs_made: = 0


func _stubs(room: Room) -> void :
	var r: Rect2 = room.rect
	var want: = 1 if r.get_area() < 75.0 else 2
	var made: Array[Rect2] = []
	var h: = _room_h(r)
	for attempt in 60:
		if made.size() >= want:
			break

		var side: = _in_rng.randi() % 4
		var along_x: bool = side < 2
		var run: float = r.size.x if along_x else r.size.y
		var deep: float = r.size.y if along_x else r.size.x
		var top: = minf(STUB_MAX, deep - STUB_PASS)
		if top < STUB_MIN or run < STUB_SIDE * 2.0 + WALL_T:
			continue
		var l: = _in_rng.randf_range(STUB_MIN, top)
		var t: = _in_rng.randf_range(STUB_SIDE + WALL_T * 0.5, run - STUB_SIDE - WALL_T * 0.5)
		var a: Vector2
		var b: Vector2
		if along_x:
			var x: = r.position.x + t
			a = Vector2(x, r.position.y if side == 0 else r.end.y)
			b = Vector2(x, r.position.y + l if side == 0 else r.end.y - l)
		else:
			var z: = r.position.y + t
			a = Vector2(r.position.x if side == 2 else r.end.x, z)
			b = Vector2(r.position.x + l if side == 2 else r.end.x - l, z)
		var fp: = Rect2(minf(a.x, b.x), minf(a.y, b.y), absf(b.x - a.x), absf(b.y - a.y)).grow(WALL_T * 0.5)
		if not _stub_free(a, b, fp, made):
			continue
		var mid: = (a + b) * 0.5
		_pierced_wall(Vector3(mid.x, 0.0, mid.y), Vector3(0, 0, 1) if along_x else Vector3(1, 0, 0), l, [], false, 
			Vector3.ZERO, h)
		made.append(fp)
		_props.append(fp)
		stubs_made += 1




func _stub_free(a: Vector2, b: Vector2, fp: Rect2, made: Array[Rect2]) -> bool:
	var ab: = b - a
	var l2: = ab.length_squared()
	for o in _b.openings:
		var p: = Vector2(o.pos.x, o.pos.z)
		var proj: = a if l2 < 0.0001 else a + ab * clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		var d: = p.distance_to(proj)
		if d < (CLEAR_R + 0.2 if o.is_door else WINDOW_W * 0.5 + WALL_T * 0.5 + 0.06):
			return false
	var c: = fp.get_center()
	if _blocks_door(Vector3(c.x, 0.0, c.y), Vector3(fp.size.x, WALL_H, fp.size.y)):
		return false
	var steps: = maxi(2, int(ceil(a.distance_to(b) / 0.6)))
	for i in steps + 1:
		var q: = a.lerp(b, float(i) / float(steps))
		if _near_stairs(Vector3(q.x, 0.0, q.y)):
			return false
	var roomy: = fp.grow(0.95)
	for pr in _props:
		if roomy.intersects(pr):
			return false
	var apart: = fp.grow(STUB_SIDE)
	for m in made:
		if apart.intersects(m):
			return false
	return true



func _cover_room(room: Room) -> void :
	var r: Rect2 = room.rect
	if minf(r.size.x, r.size.y) < 3.6:
		return
	var area: = r.size.x * r.size.y

	var pieces: Array = [[1.3, 0.6, 1.95, true], [1.5, 0.6, 0.92, false]]
	if area > 30.0:
		pieces.append([1.9, 0.75, 0.82, false])
	if area > 70.0:
		pieces.append([1.3, 0.6, 1.95, true])


	if not _plan.is_empty():
		if room.role == HOUSE_PLAN.Role.ANY or room.role == HOUSE_PLAN.Role.KITCHEN:
			pieces.append([1.35, 1.35, 2.3, true])
		if room.role == HOUSE_PLAN.Role.LIVING and area > 40.0:
			pieces.append([1.5, 0.6, 0.92, false])
	_cur_role = room.role
	for pc: Array in pieces:
		if _in_rng.randf() < 0.14:
			continue
		for attempt in 14:


			var side: = _in_rng.randi() % 4
			var along_x: bool = side < 2
			var run: float = r.size.x if along_x else r.size.y
			var deep: float = r.size.y if along_x else r.size.x
			var la: float = pc[0]
			var out: float = pc[1]
			if run < la + 1.6:
				continue
			var t: = _in_rng.randf_range(0.5 + la * 0.5, run - 0.5 - la * 0.5)
			var off: = 0.08 + out * 0.5
			if not bool(pc[3]) and attempt >= 6 and deep > 5.0:
				off = _in_rng.randf_range(1.5, deep * 0.5)
			var p: Vector3
			var sz: Vector3
			if along_x:
				var z: = r.position.y + off if side == 0 else r.end.y - off
				p = Vector3(r.position.x + t, 0.0, z)
				sz = Vector3(la, float(pc[2]), out)
			else:
				var x: = r.position.x + off if side == 2 else r.end.x - off
				p = Vector3(x, 0.0, r.position.y + t)
				sz = Vector3(out, float(pc[2]), la)
			var fp: = Rect2(p.x - sz.x * 0.5, p.z - sz.z * 0.5, sz.x, sz.z)


			var bad: = false
			for o in _b.openings:
				var q: = Vector2(o.pos.x, o.pos.z)
				var near: = Vector2(clampf(q.x, fp.position.x, fp.end.x), clampf(q.y, fp.position.y, fp.end.y))
				if near.distance_to(q) < (CLEAR_R if o.is_door else 1.15):
					bad = true
					break
			if bad or _near_stairs(p) or _near_stairs(Vector3(fp.position.x, 0.0, fp.position.y))\
			or _near_stairs(Vector3(fp.end.x, 0.0, fp.end.y)) or _blocks_door(p, sz):
				continue
			var roomy: = fp.grow(0.95)
			for pr in _props:
				if roomy.intersects(pr):
					bad = true
					break
			if bad:
				continue


			var front: = (Vector3(0, 0, 1) if side == 0 else Vector3(0, 0, -1)) if along_x\
			else (Vector3(1, 0, 0) if side == 2 else Vector3(-1, 0, 0))

			if not vhouse.is_empty() and off < 0.09 + out * 0.5:
				p -= front * VHOUSE.gain(self, r, side)
			var fid: int = _stand(p, sz, bool(pc[3]), front, true)
			if fid >= 0:
				if frame != null:
					frame.own(fid)
				_props.append(fp)
				cover_made += 1
			break



var _cur_role: = 0

var _plan: Dictionary = {}
const HOUSE_PLAN: = preload("res://scripts/world/house_plan.gd")




func _stand(p: Vector3, s: Vector3, tall: bool, front: Vector3, dry: bool) -> int:
	if HOUSE_FURNITURE.on and _arena.get("skin") != null:
		return HOUSE_FURNITURE.stand(self, p, s, front, _cur_role)
	var o: = {"frail": true}
	if dry:
		o["dry"] = Vector3.UP
	return _arena.add_box(p, s, _mat_trim if tall else _mat_prop, o)



const HOUSE_FURNITURE: = preload("res://scripts/world/house_furniture.gd")











func _near_stairs(p: Vector3) -> bool:
	if not _b.has_upper:
		return false
	var a: = Vector2(_b.stair_foot.x, _b.stair_foot.z)
	var b: = Vector2(_b.stair_head.x, _b.stair_head.z)
	var q: = Vector2(p.x, p.z)
	var ab: = b - a
	var l2: = ab.length_squared()
	var proj: = a if l2 < 0.0001 else a + ab * clampf((q - a).dot(ab) / l2, 0.0, 1.0)
	return q.distance_to(proj) < STAIR_W * 0.5 + CLEAR_R






const DOOR_APRON: = 2.3
static var door_props_dropped: = 0


func _blocks_door(p: Vector3, s: Vector3) -> bool:
	var fp: = Rect2(p.x - s.x * 0.5, p.z - s.z * 0.5, s.x, s.z)
	for o in _b.openings:
		if not o.is_door:
			continue
		var w: = 1.2
		if o.head_id >= 0 and o.head_id < _arena.boxes.size():
			var hs: Vector3 = _arena.boxes[o.head_id].size
			w = maxf(hs.x, hs.z)
		var n: Vector3 = o.normal
		var across_x: = absf(n.x) > absf(n.z)
		var half: = Vector2(DOOR_APRON, w * 0.5 + 0.6) if across_x else Vector2(w * 0.5 + 0.6, DOOR_APRON)
		if Rect2(Vector2(o.pos.x, o.pos.z) - half, half * 2.0).intersects(fp):
			return true
	return false


func _near_opening(p: Vector3) -> bool:
	for o in _b.openings:
		if Vector2(p.x - o.pos.x, p.z - o.pos.z).length() < CLEAR_R:
			return true
	return false





func _upper(rate: float) -> void :
	if _rng.randf() > rate:
		return



	var best: = -1
	var best_area: = 0.0
	for i in _b.wings.size():
		var r: Rect2 = _b.wings[i]
		if _b.wing_h[i] < WALL_H - 0.01:
			continue

		if _tall.has(i):
			continue
		if roof_terrace and DesertMap.batch_on() and not UserArgs.args.has("--oldterracestairs"):
			if minf(r.size.x, r.size.y) < TERRACE_MIN.y or maxf(r.size.x, r.size.y) < TERRACE_MIN.x:
				continue
		elif r.size.x < UPPER_MIN.x or r.size.y < UPPER_MIN.y:
			continue
		if r.get_area() <= best_area:
			continue
		best_area = r.get_area()
		best = i
	var room: = {}


	var none_n: = RoofTerrace.none_at.size()
	if best < 0:


		if not roof_terrace or RoofTerrace.outside_stair(self):
			return
		var t: = _tight_inside()
		if t.is_empty():
			return
		best = t.wing
		room = t.room
		RoofTerrace.tally.tight += 1
		RoofTerrace.none_at.resize(none_n)
	else:
		room = _stair_room(_b.wings[best])
	if room.is_empty():


		if roof_terrace and not RoofTerrace.outside_stair(self, best):
			room = _tight_room(best)
			if not room.is_empty():
				RoofTerrace.none_at.resize(none_n)
		if room.is_empty():
			return
		RoofTerrace.tally.tight += 1

	_upper_wing = best
	_b.has_upper = true
	_b.upper_y = FLOOR2
	_b.upper_rect = _b.wings[best]
	if roof_terrace:
		RoofTerrace.tally.inside += 1
	_stairs(room)


	var well: = _stair_opening(room)
	_slab(_b.wings[best], well)
	_stairwell_guard(room, well)
	_parapet(_b.wings[best])
	_upper_rubble(_b.wings[best])





func _tight_inside() -> Dictionary:
	if not DesertMap.batch_on() or UserArgs.args.has("--oldterracestairs"):
		return {}
	var got: = {}
	var got_area: = 0.0
	for i in _b.wings.size():
		var r: Rect2 = _b.wings[i]
		if _b.wing_h[i] < WALL_H - 0.01 or _tall.has(i) or r.get_area() <= got_area:
			continue
		var room: = _tight_room(i)
		if not room.is_empty():
			got = {"wing": i, "room": room}
			got_area = r.get_area()
	return got




func _tight_room(i: int) -> Dictionary:
	_stair_clear_now = TERRACE_TIGHT
	var room: = _stair_room(_b.wings[i])
	if room.is_empty() and not _para_gaps.is_empty():
		_landings_ok = true
		room = _stair_room(_b.wings[i])
		_landings_ok = false
	_stair_clear_now = -1.0
	return room









func _stair_room(within: Rect2) -> Dictionary:
	var compact: = roof_terrace and DesertMap.batch_on() and not UserArgs.args.has("--oldterracestairs")
	var angle: = TERRACE_STAIR_ANGLE if compact else STAIR_ANGLE
	var run: float = FLOOR2 / tan(deg_to_rad(angle))









	var need: float = run + (TERRACE_CLEAR if compact else STAIR_CLEAR) * 2.0
	if compact and _stair_clear_now > 0.0:
		need = run + _stair_clear_now * 2.0

	var best: = {}
	var best_area: = 0.0
	for room in _b.rooms:
		var rr: = room.rect




		if not within.grow(0.2).encloses(rr):
			continue

		var along_x: bool = rr.size.x >= rr.size.y
		var span: float = rr.size.x if along_x else rr.size.y
		var across: float = rr.size.y if along_x else rr.size.x
		if span < need or across < STAIR_W + 2.2:
			continue


		var area: float = rr.size.x * rr.size.y
		if area <= best_area:
			continue




		var slides: Array[float] = [0.0]
		if compact and _stair_clear_now > 0.0 and span - need > 0.4:
			slides.append_array([(span - need) * 0.5, - (span - need) * 0.5])
		for slide: float in slides:
			var got: = _flight_in(room, rr, within, along_x, across, run, angle, slide)
			if not got.is_empty():
				best_area = area
				best = got
				break
	return best





static var old_roof_places: = UserArgs.args.has("--oldroofplaces")
static var well_slots_dropped: = 0
static var peek_slots_dropped: = 0


static var thing_slots_dropped: = 0

var _para_rect: = Rect2()



static func lean_blocked(deck: Rect2, lean: Vector3, pk: Vector3) -> bool:
	const M: = WALL_T + 0.38
	if absf(lean.x) > absf(lean.z):
		return pk.x < deck.position.x + M or pk.x > deck.end.x - M
	return pk.z < deck.position.y + M or pk.z > deck.end.y - M


static var old_stair_head: = UserArgs.args.has("--oldstairhead")


static var old_stair_foot: = UserArgs.args.has("--oldstairfoot")
static var feet_moved: = 0


const FOOT_ROOM: = 1.0



static func _floor_in(rr: Rect2, p: Vector3) -> float:
	return minf(minf(p.x - rr.position.x, rr.end.x - p.x), minf(p.z - rr.position.y, rr.end.y - p.z))





func _flight_in(room, rr: Rect2, within: Rect2, along_x: bool, across: float, run: float, angle: float, 
		slide: float) -> Dictionary:
	var along: = Vector3(1, 0, 0) if along_x else Vector3(0, 0, 1)
	for dir_s in [1.0, -1.0]:
		for side_s in [1.0, -1.0]:
			var axis: Vector3 = along * dir_s
			var perp: = Vector3(0, 0, side_s) if along_x else Vector3(side_s, 0, 0)
			var mid: = Vector3(rr.position.x + rr.size.x * 0.5, 0.0, rr.position.y + rr.size.y * 0.5) + along * slide

			var off: = (across * 0.5 - STAIR_W * 0.5 - 0.35)
			var base: = mid + perp * off


			var foot: = base - axis * (run * 0.5)
			var head: = base + axis * (run * 0.5)
			if not _run_clear(foot, head, perp) or not _clear_of_bridges(foot, head, within):
				continue






			if not old_stair_head:
				var step_out: = head + axis * (0.05 + 0.28 + RoofWalk.CLEAR + RoofWalk.OUT)
				if not within.grow( - RoofWalk.DECK_IN).has_point(Vector2(step_out.x, step_out.z)):
					continue
			return {"foot": foot, "head": head, "axis": axis, "perp": perp, "run": run, "room": room, "angle": angle}
	return {}



func _stairs(s: Dictionary) -> void :
	var axis: Vector3 = s.axis
	var foot: Vector3 = s.foot
	var run: float = s.run
	var along_x: bool = absf(axis.x) > 0.5







	var pitch: = deg_to_rad(float(s.get("angle", STAIR_ANGLE)))
	var basis: = Basis(Vector3.UP, atan2(axis.x, axis.z))\
	* Basis(Vector3(1, 0, 0), - pitch)
	var slope: = axis * cos(pitch) + Vector3.UP * sin(pitch)





	var extend: = 0.7
	var length: = sqrt(run * run + FLOOR2 * FLOOR2) + extend













	var sink: = (0.34 * 0.5) / cos(pitch)
	_b.parts.append(_arena.add_collider(
		foot + axis * (run * 0.5) + Vector3(0, FLOOR2 * 0.5 - sink, 0)
			- slope * (extend * 0.5), 
		Vector3(STAIR_W, 0.34, length), basis))










	var head: Vector3 = s.head
	_b.parts.append(_arena.add_collider(
		Vector3(head.x, FLOOR2 - 0.17, head.z) + axis * (LANDING * 0.5 - 0.1), 
		Vector3(LANDING, 0.34, STAIR_W) if along_x
			else Vector3(STAIR_W, 0.34, LANDING)))










	var steps: = maxi(3, int(round(FLOOR2 / STAIR_RISE)))
	var tread: float = run / float(steps)
	var rise: float = FLOOR2 / float(steps)
	var stone: Material = _arena.stone_material()
	for i in steps:





		var top: float = minf(rise * float(i + 1), FLOOR2 - 0.012)
		var at: Vector3 = foot + axis * (tread * (float(i) + 0.5))




		var wide: = STAIR_W - (0.0 if FaceFix.old else 0.003 * float(i))
		_decor(Vector3(at.x, top * 0.5, at.z), 
			Vector3(tread + 0.02, top, wide) if along_x
				else Vector3(wide, top, tread + 0.02), stone)



	var perp: Vector3 = s.perp
	_decor(
		foot + axis * (run * 0.5) - perp * (STAIR_W * 0.5 + 0.06)
			+ Vector3(0, FLOOR2 * 0.5, 0), 
		Vector3(length, 0.3, 0.12) if along_x else Vector3(0.12, 0.3, length), 
		stone, basis)





	_arena.add_box(foot + axis * (run * 0.5), 
		Vector3(run + 0.4, 1.0, STAIR_W) if along_x
			else Vector3(STAIR_W, 1.0, run + 0.4), 
		stone, {"phantom": true})






	_b.stair_foot = Vector3(foot.x, 0.0, foot.z) - axis * 1.35








	if not old_stair_foot and s.get("room") != null:
		var rr: Rect2 = s.room.rect
		var back: Vector3 = _b.stair_foot
		if _floor_in(rr, back) < FOOT_ROOM:
			var side: Vector3 = Vector3(foot.x, 0.0, foot.z) - (s.perp as Vector3) * (STAIR_W * 0.5 + 0.9) + axis * 0.35
			if _floor_in(rr, side) > _floor_in(rr, back):
				_b.stair_foot = side
				feet_moved += 1



	_b.stair_head = Vector3(s.head.x, FLOOR2, s.head.z) + axis * 1.6
	_b.stair_line = PackedVector3Array([_b.stair_foot, Vector3(foot.x, 0.0, foot.z), Vector3(s.head.x, FLOOR2, s.head.z), 
		_b.stair_head])










func _stair_opening(s: Dictionary) -> Rect2:
	var axis: Vector3 = s.axis
	var head: Vector3 = s.head
	var foot: Vector3 = s.foot
	var along_x: bool = absf(axis.x) > 0.5
	var pad: = STAIR_W * 0.6












	var a: = foot - axis * 0.9














	var b: = head + axis * 0.05
	var lo: = Vector2(minf(a.x, b.x), minf(a.z, b.z))
	var hi: = Vector2(maxf(a.x, b.x), maxf(a.z, b.z))
	if along_x:
		return Rect2(lo.x, lo.y - pad, hi.x - lo.x, pad * 2.0)
	return Rect2(lo.x - pad, lo.y, pad * 2.0, hi.y - lo.y)




















func _run_clear(foot: Vector3, head: Vector3, perp: Vector3) -> bool:
	const STEPS: = 7
	for i in range(STEPS + 1):
		var t: = float(i) / float(STEPS)
		var mid: Vector3 = foot.lerp(head, t)
		for side in [-1.0, 0.0, 1.0]:
			if _near_door(mid + perp * (side * STAIR_W * 0.5)):
				return false
	return true



const BRIDGE_LANDING_IN: = 3.0





func _clear_of_bridges(foot: Vector3, head: Vector3, within: Rect2) -> bool:
	if _para_gaps.is_empty() or _landings_ok or UserArgs.args.has("--oldterracestairs"):
		return true
	var well: = well_rect(foot, head)
	for gr: Rect2 in _para_gaps:
		if well.intersects(landing_rect(gr, within.get_center())):
			return false
	return true



static func well_rect(foot: Vector3, head: Vector3) -> Rect2:
	var lo: = Vector2(minf(foot.x, head.x), minf(foot.z, head.z))
	return Rect2(lo, Vector2(absf(head.x - foot.x), absf(head.z - foot.z))).grow(STAIR_W * 0.5 + 0.4)




static func landing_rect(gap: Rect2, inward_of: Vector2) -> Rect2:
	var gc: = gap.get_center()
	var inn: = BRIDGE_LANDING_IN
	if gap.size.x < gap.size.y:
		return gap.grow_individual(0.0 if inward_of.x > gc.x else inn, 0.3, inn if inward_of.x > gc.x else 0.0, 0.3)
	return gap.grow_individual(0.3, 0.0 if inward_of.y > gc.y else inn, 0.3, inn if inward_of.y > gc.y else 0.0)





const TIGHT_DOOR_R: = 1.9



func _near_door(p: Vector3) -> bool:
	var r: = TIGHT_DOOR_R if _stair_clear_now > 0.0 and roof_terrace and DesertMap.batch_on() else CLEAR_R
	for o in _b.openings:
		if not o.is_door:
			continue
		if Vector2(p.x - o.pos.x, p.z - o.pos.z).length() < r:
			return true
	return false










func _stairwell_guard(s: Dictionary, open: Rect2) -> void :
	var axis: Vector3 = s.axis
	var along_x: bool = absf(axis.x) > 0.5
	var mat: Material = _parapet_material()
	var h: = PARA_CURB
	var y: = FLOOR2 + h * 0.5
	var c: = open.get_center()


	for side in [-1.0, 1.0]:
		var at: = Vector3(c.x, y, c.y + side * (open.size.y * 0.5)) if along_x\
		else Vector3(c.x + side * (open.size.x * 0.5), y, c.y)
		var size: = Vector3(open.size.x, h, 0.28) if along_x\
		else Vector3(0.28, h, open.size.y)
		_b.upper_parts.append(_prop(at, size, mat))



	var back: = -1.0 if (axis.x + axis.z) > 0.0 else 1.0
	var end_at: = Vector3(c.x + back * (open.size.x * 0.5), y, c.y) if along_x\
	else Vector3(c.x, y, c.y + back * (open.size.y * 0.5))
	var end_size: = Vector3(0.28, h, open.size.y) if along_x\
	else Vector3(open.size.x, h, 0.28)
	_b.upper_parts.append(_prop(end_at, end_size, mat))














func _slab(r: Rect2, open: Rect2) -> void :















	var mat: = floor_material(_pal["upper_floor"])

	if roof_terrace and _style() == MatchConfig.Style.DESERT and not old_house_roof:
		var rt: = roof_terrace_material(_style(), _country_detail_seed >> 3)
		if rt != null:
			mat = rt

	var y: = WALL_H + SLAB_T * 0.5


	var x0: = r.position.x
	var x1: = r.position.x + r.size.x
	var z0: = r.position.y
	var z1: = r.position.y + r.size.y
	var ox0: = clampf(open.position.x, x0, x1)
	var ox1: = clampf(open.position.x + open.size.x, x0, x1)
	var oz0: = clampf(open.position.y, z0, z1)
	var oz1: = clampf(open.position.y + open.size.y, z0, z1)

	_slab_span(Rect2(x0, z0, x1 - x0, oz0 - z0), y, mat)
	_slab_span(Rect2(x0, oz1, x1 - x0, z1 - oz1), y, mat)
	_slab_span(Rect2(x0, oz0, ox0 - x0, oz1 - oz0), y, mat)
	_slab_span(Rect2(ox1, oz0, x1 - ox1, oz1 - oz0), y, mat)
	_slab_band(r)






func _slab_band(r: Rect2) -> void :
	if old_parapet or _arena.skin == null or _mat_country_wall == null:
		return
	const T: = 0.028
	const OFF: = 0.03
	var y0: = WALL_H + 0.002

	var h: = SLAB_T - 0.006
	var y: = y0 + h * 0.5



	if _para_flush():
		var ext: = _para_out(r)
		var d: = WALL_T * 0.5 + PARA_SKIN
		var lo: = d if ext[2] else 0.0
		var hi: = d if ext[3] else 0.0
		for k in 2:
			if not ext[k]:
				continue
			var z: float = r.position.y - d * 0.5 if k == 0 else r.end.y + d * 0.5
			var band: = _decor(Vector3(r.get_center().x + (hi - lo) * 0.5, y, z), 
				Vector3(r.size.x + lo + hi, h, d), _mat_country_wall)
			band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for k in [2, 3]:
			if not ext[k]:
				continue
			var x: float = r.position.x - d * 0.5 if k == 2 else r.end.x + d * 0.5
			var band: = _decor(Vector3(x, y, r.get_center().y), Vector3(d, h, r.size.y), _mat_country_wall)
			band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		return
	for e: Array in [[r.position.y, -1.0], [r.end.y, 1.0]]:
		var band: = _decor(Vector3(r.get_center().x, y, float(e[0]) + float(e[1]) * OFF), 
			Vector3(r.size.x + 2.0 * (OFF + T * 0.5), h, T), _mat_country_wall)
		band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for e: Array in [[r.position.x, -1.0], [r.end.x, 1.0]]:
		var band: = _decor(Vector3(float(e[0]) + float(e[1]) * OFF, y, r.get_center().y), 
			Vector3(T, h, r.size.y + 2.0 * (OFF - T * 0.5)), _mat_country_wall)
		band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _slab_span(r: Rect2, y: float, mat: Material) -> void :
	if r.size.x < 0.05 or r.size.y < 0.05:
		return
	var at: = Vector3(r.position.x + r.size.x * 0.5, y, r.position.y + r.size.y * 0.5)
	var size: = Vector3(r.size.x, SLAB_T, r.size.y)
	_b.floor_parts.append(_prop(at, size, mat))
	var shade: = Arena.box_mesh_instance(size, at)
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	_arena.add_child(shade)
	_b.shadow_floors.append(shade)
	_b.parts.append(shade)












func _parapet(r: Rect2) -> void :
	_para_rect = r
	var y: = FLOOR2
	var faces: = [
		{"c": Vector3(r.position.x + r.size.x * 0.5, y, r.position.y + WALL_T * 0.5), 
			"dir": Vector3(1, 0, 0), "n": Vector3(0, 0, -1), "len": r.size.x}, 
		{"c": Vector3(r.position.x + r.size.x * 0.5, y, r.position.y + r.size.y - WALL_T * 0.5), 
			"dir": Vector3(1, 0, 0), "n": Vector3(0, 0, 1), "len": r.size.x}, 


		{"c": Vector3(r.position.x + WALL_T * 0.5, y, r.position.y + r.size.y * 0.5), 
			"dir": Vector3(0, 0, 1), "n": Vector3(-1, 0, 0), "len": r.size.y - 2.0 * WALL_T}, 
		{"c": Vector3(r.position.x + r.size.x - WALL_T * 0.5, y, r.position.y + r.size.y * 0.5), 
			"dir": Vector3(0, 0, 1), "n": Vector3(1, 0, 0), "len": r.size.y - 2.0 * WALL_T}, 
	]



	var ext: = _para_out(r)
	var reach: = WALL_T * 0.5 + PARA_SKIN

	var para_mat: Material = _parapet_material()
	for fi in faces.size():
		var f: Dictionary = faces[fi]
		var length: float = f.len

		var segs: = maxi(2, int(round(length / PARA_SEG)))
		var out_by: = (WALL_T * 0.5 + PARA_SKIN * 0.5) if ext[fi] else 0.0
		var thick: = WALL_T + (PARA_SKIN if ext[fi] else 0.0)

		var lo_by: = 0.0
		var hi_by: = 0.0
		if fi < 2:
			lo_by = reach if ext[2] else 0.0
			hi_by = reach if ext[3] else 0.0
		else:
			lo_by = (WALL_T * 0.5) if ext[0] else 0.0
			hi_by = (WALL_T * 0.5) if ext[1] else 0.0
		var drawn_len: = length + lo_by + hi_by
		var drawn_c: Vector3 = (f.c as Vector3) + (f.dir as Vector3) * ((hi_by - lo_by) * 0.5)
		var seg: float = length / float(segs)
		var drawn_seg: float = drawn_len / float(segs)
		for i in segs:
			var t: = (float(i) + 0.5) / float(segs) - 0.5
			var at: Vector3 = (f.c as Vector3) + (f.dir as Vector3) * (t * length)
			var at_drawn: Vector3 = drawn_c + (f.dir as Vector3) * (t * drawn_len) + (f.n as Vector3) * out_by

			if _para_gap.size.x > 0.0:
				var gc: = _para_gap.get_center()
				var off: = Vector2(at.x - gc.x, at.z - gc.y)
				var fd: Vector3 = f.dir
				var fn: Vector3 = f.n
				if absf(off.dot(Vector2(fd.x, fd.z))) < seg * 0.5 + RoofTerrace.WIDTH * 0.5 + 0.1\
				and absf(off.dot(Vector2(fn.x, fn.z))) < 1.4:
					continue

			var bridged: = false
			for gr: Rect2 in _para_gaps:
				var fd2: Vector3 = f.dir
				var half_seg: = Vector2(absf(fd2.x), absf(fd2.z)) * (seg * 0.5) + Vector2(0.3, 0.3)
				if Rect2(Vector2(at.x, at.z) - half_seg, half_seg * 2.0).intersects(gr):
					bridged = true
					break
			if bridged:
				continue



			var edge: bool = i == 0 or i == segs - 1
			var roll: = _rng.randf()
			var h: = PARA_LOW
			if edge and roll < 0.62:
				h = PARA_HIGH
			elif roll < 0.2:
				h = PARA_CURB
			elif roll > 0.88:
				h = PARA_HIGH

			var along_x: bool = absf(f.dir.x) > absf(f.dir.z)
			var size: = Vector3(drawn_seg, h, thick) if along_x\
			else Vector3(thick, h, drawn_seg)
			_para_piece(_prop(at_drawn + Vector3(0, h * 0.5, 0), size, para_mat), along_x, 
				Vector3(drawn_seg, h, thick), para_mat)








			if h == PARA_CURB:
				continue
			_hang_upper_slot(at, f.n, h, seg)
	_para_rect = Rect2()








const _PARAPET_MESH: = preload("res://scripts/world/parapet_mesh.gd")



func _para_piece(mi: MeshInstance3D, along_x: bool, size: Vector3, mat: Material) -> bool:
	var pm: ArrayMesh = _PARAPET_MESH.unit()
	if pm == null or mi == null or not (mat is ShaderMaterial)\
	or (mat as ShaderMaterial).shader != _village_plaster_shader:
		return false
	mi.mesh = pm
	var b: = Basis.IDENTITY if along_x else Basis(Vector3.UP, PI * 0.5)
	mi.transform = Transform3D(b.scaled_local(size), mi.transform.origin)
	return true







static var old_parapet: = UserArgs.args.has("--oldparapet")


func _parapet_material() -> Material:
	if old_parapet or _arena.skin == null or _mat_country_wall == null:
		return _arena.stone_material()
	return _mat_country_wall










static var old_para_line: = UserArgs.args.has("--oldparapetline")

const PARA_SKIN: = 0.044


func _para_flush() -> bool:
	return not old_para_line and not old_parapet and not _is_city() and _arena.skin != null\
	and _mat_country_wall != null




func _para_out(r: Rect2) -> Array:
	var out: = [false, false, false, false]
	if not _para_flush():
		return out
	var strips: = [Rect2(r.position.x, r.position.y - 0.3, r.size.x, 0.3), Rect2(r.position.x, r.end.y, r.size.x, 0.3), 
		Rect2(r.position.x - 0.3, r.position.y, 0.3, r.size.y), Rect2(r.end.x, r.position.y, 0.3, r.size.y)]
	for k in 4:
		var open: = true
		for w: Rect2 in _b.wings:
			if w.is_equal_approx(r):
				continue
			if w.intersects((strips[k] as Rect2).grow(-0.05)):
				open = false
				break
		out[k] = open
	return out





















func _hang_upper_slot(wall: Vector3, outward: Vector3, h: float, seg: float) -> void :
	var into: = - outward
	var base: = Vector3(wall.x, FLOOR2, wall.z) + into * CoverSystem.STANDOFF

	if h >= PARA_HIGH:

		var t: = Vector3( - outward.z, 0.0, outward.x)
		var lateral: float = seg * 0.5 - CoverSystem.END_INSET
		if lateral < 0.3:
			return
		_add_upper(base + t * lateral, into, CoverPoint.Kind.HIGH, t, seg * 0.5)
		_add_upper(base - t * lateral, into, CoverPoint.Kind.HIGH, - t, seg * 0.5)
	else:
		_add_upper(base, into, CoverPoint.Kind.LOW, Vector3.ZERO, seg * 0.5, 
			FLOOR2 + h)


func _add_upper(pos: Vector3, normal: Vector3, kind: int, lean: Vector3, 
		hw: float, support_y: float = INF) -> void :









	if not old_roof_places and _b.has_upper and _b.stair_line.size() >= 4\
	and RoofWalk.well_of(_b).has_point(Vector2(pos.x, pos.z)):
		well_slots_dropped += 1
		return






	if not old_roof_places and kind == CoverPoint.Kind.HIGH and lean != Vector3.ZERO and _para_rect.size != Vector2.ZERO:
		var pk: = pos + lean * CoverPoint.STEP_OUT
		var q: = Vector2(pk.x, pk.z)
		if lean_blocked(_para_rect, lean, pk)\
		or (_b.has_upper and _b.stair_line.size() >= 4 and RoofWalk.well_of(_b).has_point(q)):
			peek_slots_dropped += 1
			return
	var cp: = CoverPoint.new()
	cp.position = pos
	cp.normal = normal
	cp.kind = kind
	cp.lean_axis = lean
	cp.half_width = hw
	cp.upper = true
	cp.access = _b.stair_foot





	if kind == CoverPoint.Kind.LOW and support_y < INF:
		cp.brace_at = Vector3(pos.x, support_y, pos.z)\
		- normal * CoverSystem.STANDOFF
		cp.mount_at = cp.brace_at






		cp.set_mass_slab(cp.brace_at)
	_b.upper_slots.append(cp)






func _upper_rubble(wing: Rect2) -> void :
	var r: = wing.grow(-2.6)
	if r.size.x < 3.0 or r.size.y < 3.0:
		return
	var rubble_mat: Material = _arena.stone_material()
	var n: = clampi(int(r.size.x * r.size.y / 44.0), 1, 5)
	for i in n:
		var p: = Vector3(
			_rng.randf_range(r.position.x, r.position.x + r.size.x), FLOOR2, 
			_rng.randf_range(r.position.y, r.position.y + r.size.y))


		if p.distance_to(_b.stair_head) < 3.2:
			continue
		var beam: bool = _rng.randf() < 0.35
		var s: = Vector3(_rng.randf_range(2.4, 4.2), 0.95, _rng.randf_range(0.5, 0.8))\
		if beam else Vector3(_rng.randf_range(1.1, 2.0), 
			_rng.randf_range(0.85, 1.25), _rng.randf_range(1.1, 2.0))
		if beam and _rng.randf() < 0.5:
			s = Vector3(s.z, s.y, s.x)


		if not old_roof_places and RoofWalk.well_of(_b).intersects(
				Rect2(p.x - s.x * 0.5, p.z - s.z * 0.5, s.x, s.z).grow(CoverSystem.STANDOFF)):
			continue
		_b.upper_parts.append(_prop(p + Vector3(0, s.y * 0.5, 0), s, rubble_mat))



		for n_dir: Vector3 in [Vector3(1, 0, 0), Vector3(-1, 0, 0), 
				Vector3(0, 0, 1), Vector3(0, 0, -1)]:
			var depth: float = (s.x if absf(n_dir.x) > 0.5 else s.z) * 0.5
			var half: float = (s.z if absf(n_dir.x) > 0.5 else s.x) * 0.5
			if half < 0.45:
				continue
			var at: = p + n_dir * (depth + CoverSystem.STANDOFF)
			if not _b.contains(at, -1.0):
				continue
			_add_upper(at, n_dir, CoverPoint.Kind.LOW, Vector3.ZERO, half, 
				FLOOR2 + s.y)




func _floor_slab(r: Rect2) -> void :
	var mi: = Arena.box_mesh_instance(Vector3(r.size.x, 0.08, r.size.y), 
		Vector3(r.position.x + r.size.x * 0.5, 0.04, r.position.y + r.size.y * 0.5))

	mi.material_override = BARN.floor_material(self) if barn else _mat_floor
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arena.add_child(mi)
	_b.parts.append(mi)



























func _roof() -> void :
	_church_roof_rise = 0.0
	_church_roof_footprint = Vector2.ZERO










	_flat_roofed = _wants_flat_roof() and not farm and not barn
	var m: StandardMaterial3D
	if _is_city():
		m = roof_material(_style())
	elif _flat_roofed:
		_country_roof_finish = posmod(_country_detail_seed * 7 + 3, 
			DESERT_FLAT_FINISHES.size())


		_b.flat_finish = _country_roof_finish

		_b.village_roof = (_is_villages() and _style() == MatchConfig.Style.DESERT)\
		or bool(look.get("village_roof", false))
		m = desert_flat_material(_style(), _country_roof_finish, _b.village_roof)
	else:
		_country_roof_finish = _rng.randi_range(0, COUNTRY_ROOF_FINISHES.size() - 1)


		if farm:
			_country_roof_finish = FARM_ROOFS[_country_roof_finish % FARM_ROOFS.size()]
		_b.roof_finish = _country_roof_finish
		m = country_roof_material(_style(), _country_roof_finish)


	if roof_terrace and _flat_roofed and _style() == MatchConfig.Style.DESERT and not old_house_roof:
		var rt: = roof_terrace_material(_style(), _country_detail_seed >> 3)
		if rt != null:
			m = rt




	_house = {}


	var skin: Material = m
	if barn:
		skin = BARN.roof(_style(), barn_look)
	elif _slate:
		skin = BARN.roof(_style(), VHOUSE.slate_look(vhouse))
	elif not _vroof.is_empty():
		skin = VROOF.material(_style(), _vroof)
	if not _flat_roofed:
		_house = _house_look()

		if not vhouse.is_empty():
			VHOUSE.house_look(self, _house)
		_pitch_mats = _pitch_materials(skin)
	_wing_drops.resize(_b.wings.size())

	for i in _b.wings.size():
		_wing_drops[i] = []
		if i == _upper_wing and _b.has_upper:

			if roof_terrace:
				RoofTerrace.dress(self, _b.wings[i])
			else:
				_open_roof(_b.wings[i], m)
		elif _flat_roofed:
			_flat_roof(_b.wings[i], _b.wing_h[i], m, i)
		else:


			var wskin: Material = skin
			if _slate and i > 0:
				wskin = skin.duplicate()
			if _slate:
				_pitch_mats["skin"] = wskin
			await _pitched_roof(_b.wings[i], _b.wing_h[i], wskin, i)
		if slice_ok:
			await CampaignBuild.point(&"house_roof")

	if church and not _flat_roofed:
		_church_tower(_b.wings[0], _b.wing_h[0], m)

	if not vhouse.is_empty() and bool(vhouse.get("hall", false)) and not _flat_roofed:
		VHOUSE.belfry(self)










func _take_roof(mi: MeshInstance3D) -> void :
	if _b.roof == null:
		_b.roof = mi
	else:
		_b.roof_parts.append(mi)




func _open_roof(r: Rect2, m: Material) -> void :
	var frag: = _rng.randf_range(0.22, 0.4)
	var along_x: bool = r.size.x >= r.size.y
	var size: = Vector3(r.size.x + 0.5, 0.3, r.size.y * frag) if along_x\
	else Vector3(r.size.x * frag, 0.3, r.size.y + 0.5)
	var edge: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var off: = Vector3(0, 0, edge * (r.size.y - size.z) * 0.5) if along_x\
	else Vector3(edge * (r.size.x - size.x) * 0.5, 0, 0)
	_take_roof(_roof_piece(
		Vector3(r.position.x + r.size.x * 0.5, FLOOR2 + UPPER_H + 0.15, 
			r.position.y + r.size.y * 0.5) + off, size, m))





	var pier: Material = _arena.stone_material()
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var pp: = Vector3(
				r.position.x + r.size.x * 0.5 + off.x + sx * (size.x * 0.5 - 0.5), 
				FLOOR2 + UPPER_H * 0.5, 
				r.position.y + r.size.y * 0.5 + off.z + sz * (size.z * 0.5 - 0.5))
			_prop(pp, Vector3(0.62, UPPER_H, 0.62), pier)


	for i in _rng.randi_range(2, 4):
		var t: = (float(i) + 0.5) / 4.0
		var jsize: = Vector3(r.size.x + 0.4, 0.22, 0.3) if along_x\
		else Vector3(0.3, 0.22, r.size.y + 0.4)
		_b.roof_parts.append(_decor(
			Vector3(r.position.x + (r.size.x * t if not along_x else r.size.x * 0.5), 
				FLOOR2 + UPPER_H + 0.15, 
				r.position.y + (r.size.y * t if along_x else r.size.y * 0.5)), 
			jsize, m))
	_dress_upper_deck(r, off, size)











func _dress_upper_deck(r: Rect2, off: Vector3, slab: Vector3) -> void :
	var c: = r.get_center()
	var blocked: Array[Rect2] = [
		Rect2(c.x + off.x - slab.x * 0.5, c.y + off.z - slab.z * 0.5, 
			slab.x, slab.z), 
		Rect2(_b.stair_head.x - 2.4, _b.stair_head.z - 2.4, 4.8, 4.8), 
	]


	var well: = RoofWalk.well_of(_b)
	if not old_roof_places and well.size != Vector2.ZERO:
		blocked.append(well)
	var props: = BuildingProps.new()
	props.dress_deck(_arena, r.grow( - WALL_T - 0.3), FLOOR2, _rng.randi(), 
		blocked)
	deck_done(props.feet, props)
















func deck_done(feet: Array[Rect2], props = null) -> void :
	_b.deck_things.append_array(feet)
	if props != null and not PanelFall.old_fall:
		for n in props.drawn():
			if n is Node and is_instance_valid(n):
				_b.parts.append(n)
				_b.upper_parts.append(n)
	if RoofWalk.old_things:
		return
	var keep: Array = []
	for cp in _b.upper_slots:
		var q: = Vector2(cp.position.x, cp.position.z)
		var hit: = false
		for t: Rect2 in _b.deck_things:
			if t.grow(MAN_R).has_point(q):
				hit = true
				break
		if hit:
			thing_slots_dropped += 1
		else:
			keep.append(cp)
	_b.upper_slots = keep



const MAN_R: = 0.42



















func _pitched_roof(r: Rect2, wall_h: float, m: Material, wing: int) -> void :
	var c: = r.get_center()
	var long_x: bool = r.size.x >= r.size.y
	var short_span: float = r.size.y if long_x else r.size.x
	var rise: = clampf(short_span * _rng.randf_range(0.5, 0.58), 2.8, 6.4)

	if not vhouse.is_empty():
		rise = VHOUSE.rise(self, short_span)

	if barn:
		rise = clampf(short_span * float(barn_look.get("pitch", 0.66)), 3.6, 6.8)
	var footprint: = r.size + Vector2(1.15, 1.15)
	if church and wing == 0:
		_church_roof_rise = rise
		_church_roof_footprint = footprint
	var at: = Vector3(c.x, wall_h + 0.06, c.y)
	var long_span: float = footprint.x if long_x else footprint.y
	var half_short: float = (footprint.y if long_x else footprint.x) * 0.5





	var bays: = maxi(ROOF_SECTIONS_MIN / 2, 
		int(round(long_span / ROOF_SECTION_W)))
	var slope_len: = Vector2(half_short, rise).length()
	var ctx: = {
		"long_x": long_x, 
		"ridge_dir": Vector3.RIGHT if long_x else Vector3.FORWARD, 
		"across_dir": Vector3.FORWARD if long_x else Vector3.RIGHT, 
		"rise": rise, 
		"half_short": half_short, 
		"long_span": long_span, 
		"slope_len": slope_len, 
		"bays": bays, 



		"bands": clampi(int(round(slope_len / 1.15)), 4, 8), 
		"salt": posmod(_country_detail_seed ^ (wing * 7717), 100003), 


		"sag": _rng.randf_range(0.035, 0.105) * clampf(long_span / 14.0, 0.5, 1.6), 
		"at": at, 
		"wing_rect": r, 
		"mats": _pitch_mats, 
		"winter": _style() == MatchConfig.Style.SNOW, 


		"vent_bay": _rng.randi_range(0, bays - 1), 
		"vent_side": 0 if _rng.randf() < 0.5 else 1, 
		"vent": not church and not barn and _rng.randf() < 0.62, 




		"kits": [], 
		"dormers": {}, 
		"drng": _drng, 


		"pieces": [], 
		"wing": wing, 
	}
	_drng.seed = hash([_country_detail_seed, wing, 3342])
	_plan_hip(ctx)

	if wing == 0 and not vhouse.is_empty():
		_b.set_meta(&"vroof_ctx", {"rise": rise, "half_short": half_short, "long_span": long_span, "long_x": long_x, 
			"at": at, "h_in": float(ctx.h_in), "full": bool(ctx.full), "hip": bool(ctx.hip), "bays": bays, 
			"first": _b.roof_sections.size()})
	if not church and not barn and wing == 0:
		ctx.dormers = _plan_dormers(ctx)


		if bool(ctx.get("full", false)):
			var keep_d: = {}
			for dk in ctx.dormers:
				var dm: Dictionary = ctx.dormers[dk]
				var lim: float = float(ctx.long_span) * 0.5\
				- float(ctx.h_in) * (1.0 - float(dm.d_back) / float(ctx.slope_len)) - 0.25
				if absf(float(dm.a_c)) + float(dm.w) * 0.5 + float(dm.so) <= lim:
					keep_d[dk] = dm
			ctx.dormers = keep_d

	if barn or _slate:
		BARN.shape_roof(m, ctx)

	for side_i in 2:
		var pc: = _pitch_side(ctx, side_i)
		for k in bays:
			_pitch_section(ctx, pc, k)
	if slice_ok:
		await CampaignBuild.point(&"house_roof")

	if barn:
		BARN.gable(self, ctx)
	elif bool(ctx.get("full", false)):

		_rng.randf()
		_rng.randf()
	else:
		_country_gable_boarding(ctx)
	if not church and not barn and wing == 0:
		_spend_old_dormer_draws(long_span)



	if not church and not barn and _rng.randf() < 0.82:
		var along: = _rng.randf_range(-0.28, 0.28) * long_span
		var across: = _rng.randf_range(-0.24, 0.24) * short_span
		along = _chimney_along(ctx, along, across)
		var surface_y: = at.y + rise * (1.0 - absf(across) / (short_span * 0.5))
		var cp: = Vector3(c.x + along, surface_y + 0.75, c.y + across) if long_x\
		else Vector3(c.x + across, surface_y + 0.75, c.y + along)
		_country_chimney(cp, ctx)
	if slice_ok:
		await CampaignBuild.point(&"house_roof")
	for entry in ctx.kits:
		_add_pitch_section(ctx, entry)
	ctx.kits = []
	if slice_ok:
		await CampaignBuild.point(&"house_roof")
	_merge_roof(at, ctx.pieces)
	ctx.pieces = []
	_wing_drops[wing] = []











func _pitch_materials(skin: Material) -> Dictionary:
	var patch_col: Color
	if _country_roof_finish == 2 or _country_roof_finish == 6:
		patch_col = COUNTRY_PATCH_COLS[1 + _rng.randi_range(0, 1)]
	else:



		patch_col = COUNTRY_PATCH_COLS[0]










	var trim: = _vertex_mat(0.9)
	var snow: = _vertex_mat(SNOW_ROOF_ROUGH)
	var paint: Color = _house.get("paint", COUNTRY_TIMBER)
	var paint_light: Color = _house.get("paint_light", COUNTRY_TIMBER_LIGHT)
	return {
		"skin": skin, 
		"trim": trim, 
		"snow_mat": snow, 
		"seam": Color(_pal["roof_seam"]).lightened(0.08), 
		"wood": COUNTRY_TIMBER, 
		"board": COUNTRY_TIMBER_LIGHT.darkened(0.12), 
		"patch": patch_col, 
		"wear": Color(_pal["roof_rust"]).darkened(0.1), 





		"gutter": Color(0.272, 0.286, 0.296), 


		"moss": Color(0.112, 0.132, 0.088), 
		"snow": SNOW_ROOF, 
		"ice": SNOW_ROOF_SHADE.lightened(0.1), 
		"paint": paint, 
		"paint_light": paint_light, 
		"sash": paint_light.lightened(0.22), 
		"glass": Color(0.05, 0.064, 0.078), 
		"louvre": Color(0.035, 0.034, 0.033), 


		"rafter": Color(0.275, 0.215, 0.16), 
		"batten": Color(0.37, 0.305, 0.23), 
		"splinter": Color(0.56, 0.49, 0.385), 
		"brick": Color(0.245, 0.125, 0.08), 
		"mortar": Color(0.49, 0.43, 0.38), 
		"render": Color(0.66, 0.65, 0.61), 
		"soot": Color(0.045, 0.042, 0.04), 
		"metal": Color(0.2, 0.21, 0.22), 
	}




func _vertex_mat(rough: float) -> StandardMaterial3D:
	return vertex_material(rough)



static func vertex_material(rough: float) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = Color.WHITE
	m.roughness = rough
	m.metallic = 0.0
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	return share(m)












func _house_look() -> Dictionary:
	var r: = RandomNumberGenerator.new()
	r.seed = hash([_country_detail_seed, 31249])
	var shares: = PackedFloat32Array()
	var paints: Array = Autumn.JOINERY if Autumn.on else JOINERY_PAINTS
	for p: Array in paints:
		shares.append(float(p[2]))
	var paint: Array = paints[_weighted(r, shares)]
	var look: = {
		"paint": paint[0], 
		"paint_light": paint[1], 
		"gable": _weighted(r, PackedFloat32Array([0.34, 0.2, 0.28, 0.18])), 
		"hole": _weighted(r, PackedFloat32Array([0.28, 0.3, 0.27, 0.15])), 
		"carved": r.randf() < 0.42, 
		"finial": r.randf() < 0.36, 
		"dormer": _weighted(r, PackedFloat32Array([0.14, 0.34, 0.26, 0.13, 0.13])), 
		"chimney": _weighted(r, PackedFloat32Array([0.56, 0.28, 0.16])), 
		"aerial": r.randf() < 0.38, 
		"sash": r.randi_range(0, 2), 
		"hip": r.randf() < 0.36, 
	}



	if farm:
		var fp: Array = JOINERY_PAINTS[[0, 0, 2, 4][r.randi() % 4]]
		look["paint"] = fp[0]
		look["paint_light"] = fp[1]
		look["carved"] = false
		look["finial"] = false
		look["aerial"] = false
		look["dormer"] = Dormer.VENT if r.randf() < 0.5 else Dormer.NONE
		look["chimney"] = Chimney.BRICK
		look["hip"] = false

	if barn:
		look["carved"] = false
		look["finial"] = false
		look["aerial"] = false
		look["dormer"] = Dormer.NONE
		look["hip"] = false
		look["paint"] = COUNTRY_TIMBER
		look["paint_light"] = COUNTRY_TIMBER_LIGHT
	return look


static func _weighted(r: RandomNumberGenerator, shares: PackedFloat32Array) -> int:
	var total: = 0.0
	for s in shares:
		total += s
	var x: = r.randf() * total
	for i in shares.size():
		x -= shares[i]
		if x <= 0.0:
			return i
	return shares.size() - 1







class Pitch:
	extends RefCounted
	var side: = 0.0
	var side_i: = 0
	var slope: = Vector3.ZERO
	var normal: = Vector3.ZERO
	var basis: = Basis.IDENTITY
	var ridge_dir: = Vector3.ZERO
	var rise: = 0.0
	var span: = 0.0
	var slope_len: = 0.0
	var sag: = 0.0
	var bands: = 1

	var eave_ph: = 0.0
	var cracks: Array[PackedFloat32Array] = []





func _pitch_side(ctx: Dictionary, side_i: int, with_cracks: = true) -> Pitch:
	var side: = -1.0 if side_i == 0 else 1.0
	var across: Vector3 = ctx.across_dir
	var slope: Vector3 = (across * (side * float(ctx.half_short))
		- Vector3.UP * float(ctx.rise)).normalized()
	var normal: Vector3 = (across * (side * float(ctx.rise))
		+ Vector3.UP * float(ctx.half_short)).normalized()



	var sheet_x: Vector3 = normal.cross(slope).normalized()
	var pc: = Pitch.new()
	pc.side = side
	pc.side_i = side_i
	pc.slope = slope
	pc.normal = normal
	pc.basis = Basis(sheet_x, normal, slope)
	pc.ridge_dir = ctx.ridge_dir
	pc.rise = ctx.rise
	pc.span = ctx.long_span
	pc.slope_len = ctx.slope_len
	pc.sag = ctx.sag
	pc.bands = ctx.bands
	pc.eave_ph = float(posmod(int(ctx.salt), 811)) * 0.017 + float(side_i) * 2.13
	var bays: int = ctx.bays if with_cracks else -1
	var hip: bool = ctx.get("hip", false)
	var full: bool = ctx.get("full", false)
	for k in bays + 1:
		var row: = PackedFloat32Array()
		row.resize(pc.bands + 1)
		for j in pc.bands + 1:
			row[j] = _pitch_edge(ctx, side_i, k, j)



			if hip and (k == 0 or k == bays):
				var inward: float = float(ctx.h_in) * maxf(1.0 - float(j)
					/ float(ctx.j_clip), 0.0)
				row[j] += inward if k == 0 else - inward


			if full:
				var inw: float = float(ctx.h_in) * maxf(1.0 - float(j) / float(ctx.j_clip), 0.0)
				row[j] = clampf(row[j], - pc.span * 0.5 + inw, pc.span * 0.5 - inw)
		pc.cracks.append(row)
	return pc














func _pitch_edge(ctx: Dictionary, side_i: int, k: int, j: int) -> float:
	var bays: int = ctx.bays
	var span: float = ctx.long_span
	var nominal: = - span * 0.5 + span * float(k) / float(bays)
	if k <= 0 or k >= bays:
		return nominal


	var amp: = minf(0.34, span / float(bays) * 0.3)
	var tooth: = -1.0 if ((j + k + int(ctx.salt) + side_i * 3) & 1) == 0 else 1.0
	var noise: = sin(float(k * 47 + j * 89 + side_i * 311
		+ posmod(int(ctx.salt), 997)) * 0.731)
	return nominal + clampf(tooth * 0.62 + noise * 0.44, -1.0, 1.0) * amp








static func _pitch_d(pc: Pitch, a: float, j: int) -> float:
	if j < pc.bands:
		return pc.slope_len * float(j) / float(pc.bands)
	var ph: = pc.eave_ph
	return pc.slope_len + 0.05 * sin(a * 1.31 + ph) + 0.028 * sin(a * 3.17 - ph * 1.7)




func _pitch_pt(_ctx: Dictionary, pc: Pitch, a: float, d: float) -> Vector3:
	var u: = clampf(2.0 * a / maxf(pc.span, 0.01), -1.0, 1.0)
	var droop: = pc.sag * (1.0 - u * u) * clampf(1.0 - d / maxf(pc.slope_len, 0.01), 
		0.0, 1.0)
	return pc.ridge_dir * a + pc.slope * d + Vector3.UP * (pc.rise - droop)






















func _pitch_section(ctx: Dictionary, pc: Pitch, k: int) -> void :
	var kit: = MeshKit.new()
	var mats: Dictionary = ctx.mats


	if bool(ctx.winter):
		kit.reserve(mats.snow_mat)
	var skin: Material = mats.skin
	var trim: Material = mats.trim
	var side_i: int = pc.side_i
	var bands: int = ctx.bands
	var bays: int = ctx.bays
	var slope_len: float = ctx.slope_len
	var normal: Vector3 = pc.normal
	var ridge_dir: Vector3 = ctx.ridge_dir
	var slope: Vector3 = pc.slope
	var basis: Basis = pc.basis
	var nominal_a0: = - float(ctx.long_span) * 0.5\
	+ float(ctx.long_span) * float(k) / float(bays)
	var nominal_a1: = - float(ctx.long_span) * 0.5\
	+ float(ctx.long_span) * float(k + 1) / float(bays)
	var bay_w: = nominal_a1 - nominal_a0
	var mid_a: = (nominal_a0 + nominal_a1) * 0.5
	var dormer: Dictionary = (ctx.dormers as Dictionary).get(side_i * 64 + k, {})






	var back: = normal * - ROOF_SHEET_T
	for j in bands:
		var l0: = pc.cracks[k][j]
		var l1: = pc.cracks[k][j + 1]
		var r0: = pc.cracks[k + 1][j]
		var r1: = pc.cracks[k + 1][j + 1]
		var dl0: = _pitch_d(pc, l0, j)
		var dl1: = _pitch_d(pc, l1, j + 1)
		var dr0: = _pitch_d(pc, r0, j)
		var dr1: = _pitch_d(pc, r1, j + 1)
		var lt0: = _pitch_pt(ctx, pc, l0, dl0)
		var lt1: = _pitch_pt(ctx, pc, l1, dl1)
		var rt0: = _pitch_pt(ctx, pc, r0, dr0)
		var rt1: = _pitch_pt(ctx, pc, r1, dr1)
		kit.quad(skin, lt0, rt0, rt1, lt1, normal)
		kit.quad(skin, lt1 + back, rt1 + back, rt0 + back, lt0 + back, 
			- normal)
		kit.quad(trim, lt0 + back, lt0, lt1, lt1 + back, - ridge_dir, mats.seam)
		kit.quad(trim, rt1 + back, rt1, rt0, rt0 + back, ridge_dir, mats.seam)
		if j == 0:
			kit.quad(trim, lt0 + back, rt0 + back, rt0, lt0, slope * -1.0, 
				mats.seam)
		if j == bands - 1:
			kit.quad(trim, rt1 + back, lt1 + back, lt1, rt1, slope, mats.seam)







	if not barn and not _own_skin:
		_pitch_seam(kit, ctx, pc, k, k)
		_pitch_seam(kit, ctx, pc, k, k + 1)
	if bay_w > 1.5 and not barn and not _own_skin:
		if dormer.is_empty():
			_seam_run(kit, ctx, pc, mid_a, -0.02, slope_len + 0.02)
		else:

			_seam_run(kit, ctx, pc, mid_a, -0.02, float(dormer.d_back) - 0.04)
			_seam_run(kit, ctx, pc, mid_a, float(dormer.d_f) + 0.3, 
				slope_len + 0.02)











	var cap_d: = 0.17


	var cap_l: = _crack_at(pc, k, cap_d)
	var cap_r: = _crack_at(pc, k + 1, cap_d)
	if cap_r - cap_l > 0.05 or not bool(ctx.get("full", false)):
		_beam(kit, skin, VROOF.cap_colour(ridge_dir) if not _vroof.is_empty() else Color.WHITE, 
			_pitch_pt(ctx, pc, cap_l - 0.012, cap_d) + normal * 0.078, 
			_pitch_pt(ctx, pc, cap_r + 0.012, cap_d) + normal * 0.078, 
			normal, 0.38, 0.07, FACES_NO_BOTTOM)





	var el: = pc.cracks[k][bands]
	var er: = pc.cracks[k + 1][bands]
	var em: = (el + er) * 0.5
	var eave_pt: = _pitch_pt(ctx, pc, em, _pitch_d(pc, em, bands))
	var out: Vector3 = (ctx.across_dir as Vector3) * float(pc.side)
	var lx: bool = ctx.long_x
	kit.box(trim, eave_pt - Vector3.UP * 0.1 + out * 0.015, 
		_along_size(lx, er - el + 0.02, 0.19, 0.055), Basis.IDENTITY, mats.wood)
	if not barn:
		kit.box(trim, eave_pt - Vector3.UP * 0.21 + out * 0.115, 
			_along_size(lx, er - el + 0.02, 0.115, 0.135), Basis.IDENTITY, 
			mats.gutter)
	for b_i in (0 if barn else 2):
		var ba: = clampf(nominal_a0 + bay_w * (0.24 + 0.52 * float(b_i)), 
			el + 0.1, er - 0.1)
		kit.box(trim, 
			_pitch_pt(ctx, pc, ba, slope_len - 0.1) + out * 0.06
				- Vector3.UP * 0.1, 
			_along_size(lx, 0.035, 0.045, 0.42), Basis.IDENTITY, mats.gutter)



	if not barn and (k == 0 or k == bays - 1) and _rng.randf() < 0.72:
		var pa: = nominal_a0 + bay_w * (0.12 if k == 0 else 0.88)
		var drop: float = float(ctx.at.y) - 0.18
		var pipe: = _pitch_pt(ctx, pc, pa, slope_len) + out * 0.1
		kit.box(trim, Vector3(pipe.x, - drop * 0.5 - 0.05, pipe.z), 
			_along_size(lx, 0.085, drop, 0.085), Basis.IDENTITY, mats.gutter)









	var patch: = PackedFloat32Array()
	if not barn and not _own_skin and _rng.randf() < 0.34:
		var pw: = minf(_rng.randf_range(0.55, 1.05), bay_w * 0.72)
		var pl: = _rng.randf_range(slope_len * 0.22, slope_len * 0.52)
		var pd: = _rng.randf_range(pl * 0.62, slope_len - pl * 0.55)
		var pa2: = mid_a + _rng.randf_range(-0.18, 0.18) * bay_w
		patch = PackedFloat32Array([pa2, pd, pw, pl])
	var runs: Array = []
	for unused in (0 if (barn or _own_skin) else _rng.randi_range(3, 6)):
		var sw: = minf(_rng.randf_range(0.055, 0.18), bay_w * 0.5)
		var sl: = _rng.randf_range(0.18, minf(0.82, slope_len * 0.13))
		var sa: = _rng.randf_range(nominal_a0 + 0.1, nominal_a1 - 0.1)
		var sd: = _rng.randf_range(slope_len * 0.1, slope_len * 0.9)
		var turn: = _rng.randf_range(-0.5, 0.5)
		var blot: = PackedFloat32Array()
		if _rng.randf() < 0.42:
			blot.append(_rng.randf_range(-0.16, 0.16))
			blot.append(_rng.randf_range(-0.2, 0.2))
			blot.append(_rng.randf_range(0.45, 0.85))
			blot.append(_rng.randf_range(0.22, 0.48))
			blot.append(_rng.randf_range(-0.7, 0.7))
		runs.append([sa, sd, sw, sl, turn, blot])


	var blooms: Array = []
	if not barn and not _own_skin and not bool(ctx.winter) and _rng.randf() < 0.46:
		for unused in _rng.randi_range(2, 4):
			var ma: = _rng.randf_range(nominal_a0 + 0.15, nominal_a1 - 0.15)
			var md: = _rng.randf_range(slope_len * 0.74, slope_len * 0.98)
			var mw: = _rng.randf_range(0.14, minf(0.36, bay_w * 0.34))
			var ml: = _rng.randf_range(0.14, 0.4)
			var t1: = _rng.randf_range(-0.8, 0.8)
			var oa: = mw * _rng.randf_range(-0.6, 0.6)
			var od: = ml * _rng.randf_range(-0.6, 0.6)
			var t2: = _rng.randf_range(-0.8, 0.8)
			blooms.append([ma, md, mw, ml, t1, oa, od, t2])



	var hip_end: = bool(ctx.hip) and (k == 0 or k == bays - 1)
	if bool(ctx.vent) and k == int(ctx.vent_bay) and side_i == int(ctx.vent_side)\
	and dormer.is_empty() and not hip_end and ( not bool(ctx.get("full", false))
			or _in_bay(pc, k, mid_a - 0.35, mid_a + 0.35, slope_len * 0.34 - 0.35, slope_len * 0.34 + 0.35, 0.05)):
		var vd: = slope_len * 0.34
		var vp: = _pitch_pt(ctx, pc, mid_a, vd)
		kit.box(trim, vp + normal * 0.1 + Vector3.UP * 0.3, 
			Vector3(0.17, 0.72, 0.17), Basis.IDENTITY, mats.gutter)
		kit.box(trim, vp + normal * 0.09 + Vector3.UP * 0.68, 
			Vector3(0.27, 0.055, 0.27), Basis.IDENTITY, mats.seam)
		kit.box(trim, vp + normal * 0.05, 
			Vector3(0.42, 0.03, 0.42), basis, mats.seam)

	if not dormer.is_empty():
		_dormer(kit, ctx, pc, dormer)
	var hip_pts: = PackedVector3Array()
	if hip_end:
		hip_pts = _hip_half(kit, ctx, pc, k, -1.0 if k == 0 else 1.0)


	if bool(ctx.get("full", false)):
		for j in bands + 1:
			for kk: int in [k, k + 1]:
				var aa: float = pc.cracks[kk][j]
				var hp: = _pitch_pt(ctx, pc, aa, _pitch_d(pc, aa, j))
				hip_pts.append(hp)
				hip_pts.append(hp - normal * ROOF_BODY_T)

	if bool(ctx.winter):
		_pitch_snow(kit, ctx, pc, k, nominal_a0, nominal_a1, dormer)


	kit.shadow_off()

	if not vhouse.is_empty():
		_pitch_timber_rich(kit, ctx, pc, k, nominal_a0, nominal_a1)
	else:
		_pitch_timber(kit, ctx, pc, k, nominal_a0, nominal_a1)
	_torn_tongues(kit, ctx, pc, k)
	if not patch.is_empty():
		_roof_patch(kit, ctx, pc, k, patch[0], patch[1], patch[2], patch[3], dormer)
	for r: Array in runs:
		_rust_run(kit, ctx, pc, k, r[0], r[1], r[2], r[3], r[4], r[5], dormer)
	for m: Array in blooms:


		_blot(kit, ctx, pc, k, Vector2(m[0], m[1]), float(m[2]) * 0.5, 
			float(m[3]) * 0.5, m[4], mats.moss, 0.055)
		_blot(kit, ctx, pc, k, Vector2(float(m[0]) + float(m[5]), 
			float(m[1]) + float(m[6])), float(m[2]) * 0.36, float(m[3]) * 0.39, m[7], 
			mats.moss, 0.056)
	kit.shadow_on()

	var entry: = {"kit": kit, "pc": pc, "k": k, "a0": nominal_a0, "a1": nominal_a1}
	if not hip_pts.is_empty():
		entry["hull"] = hip_pts
	if not dormer.is_empty():
		entry["dormer_at"] = (ctx.at as Vector3)\
		+ _pitch_pt(ctx, pc, float(dormer.a_c), float(dormer.d_f))
	(ctx.kits as Array).append(entry)






static func _pitch_grad(pc: Pitch, a: float, d: float) -> Transform3D:
	var u: = clampf(2.0 * a / maxf(pc.span, 0.01), -1.0, 1.0)
	var down: = clampf(1.0 - d / maxf(pc.slope_len, 0.01), 0.0, 1.0)
	var p: = pc.ridge_dir * a + pc.slope * d\
	+ Vector3.UP * (pc.rise - pc.sag * (1.0 - u * u) * down)
	var da: = pc.ridge_dir + Vector3.UP * (4.0 * pc.sag * u * down / maxf(pc.span, 0.01))
	var dd: = pc.slope + Vector3.UP * (pc.sag * (1.0 - u * u) / maxf(pc.slope_len, 0.01))
	return Transform3D(Basis(da, dd, Vector3.ZERO), p)





static func _in_bay(pc: Pitch, k: int, a0: float, a1: float, d0: float, d1: float, 
		pad: float) -> bool:
	var left: = maxf(_crack_at(pc, k, d0), _crack_at(pc, k, d1))
	var right: = minf(_crack_at(pc, k + 1, d0), _crack_at(pc, k + 1, d1))
	var step: = pc.slope_len / float(pc.bands)
	for j in range(maxi(int(ceil(d0 / step)), 0), mini(int(d1 / step), pc.bands) + 1):
		left = maxf(left, pc.cracks[k][j])
		right = minf(right, pc.cracks[k + 1][j])
	return a0 >= left + pad and a1 <= right - pad



static func _along_size(long_x: bool, w: float, h: float, t: float) -> Vector3:
	return Vector3(w, h, t) if long_x else Vector3(t, h, w)




static func _bay_a(pc: Pitch, k: int, t: float, d: float) -> float:
	return lerpf(_crack_at(pc, k, d), _crack_at(pc, k + 1, d), t)



static func _keep_a(pc: Pitch, k: int, a: float, d: float) -> float:
	return clampf(a, _crack_at(pc, k, d) + 0.03, _crack_at(pc, k + 1, d) - 0.03)






static func _crack_at(pc: Pitch, k: int, d: float) -> float:
	var f: = clampf(d * float(pc.bands) / pc.slope_len, 0.0, float(pc.bands))
	var j: = mini(int(f), pc.bands - 1)
	var row: = pc.cracks[k]
	return lerpf(row[j], row[j + 1], f - float(j))









static func _beam(kit: MeshKit, mat: Material, col: Color, p0: Vector3, 
		p1: Vector3, up: Vector3, w: float, h: float, faces: = 63) -> void :
	var axis: = p1 - p0
	var length: = axis.length()
	if length < 0.004:
		return
	var z: = axis / length
	var y: = up - z * up.dot(z)
	if y.length_squared() < 1e-06:
		y = z.cross(Vector3.RIGHT if absf(z.x) < 0.9 else Vector3.FORWARD)
	y = y.normalized()
	var x: = y.cross(z)
	var hx: = x * (w * 0.5)
	var hy: = y * (h * 0.5)
	var a0: = p0 - hx - hy
	var b0: = p0 + hx - hy
	var c0: = p0 + hx + hy
	var d0: = p0 - hx + hy
	var a1: = p1 - hx - hy
	var b1: = p1 + hx - hy
	var c1: = p1 + hx + hy
	var d1: = p1 - hx + hy
	if faces & 16:
		kit.quad(mat, d0, c0, c1, d1, y, col)
	if faces & 4:
		kit.quad(mat, b0, b1, c1, c0, x, col)
	if faces & 8:
		kit.quad(mat, a0, d0, d1, a1, - x, col)
	if faces & 1:
		kit.quad(mat, a1, d1, c1, b1, z, col)
	if faces & 2:
		kit.quad(mat, a0, b0, c0, d0, - z, col)
	if faces & 32:
		kit.quad(mat, a0, a1, b1, b0, - y, col)








func _pitch_seam(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int, 
		b: int) -> void :
	var bays: int = ctx.bays
	var bands: int = ctx.bands
	var slope_len: float = ctx.slope_len
	var span: float = ctx.long_span
	var nom: = - span * 0.5 + span * float(b) / float(bays)
	if b == 0 or b == bays:
		_seam_run(kit, ctx, pc, nom, float(ctx.d_clip) if ctx.hip else -0.02, 
			slope_len + 0.02)
		return
	var side_i: int = pc.side_i


	var right: = b == k + 1
	var start: = INF
	for j in bands:
		var d0: = -0.02 if j == 0 else slope_len * float(j) / float(bands)
		var d1: = slope_len + 0.02 if j == bands - 1\
		else slope_len * float(j + 1) / float(bands)
		var c0: = pc.cracks[b][j] - nom
		var c1: = pc.cracks[b][j + 1] - nom
		var own0: = (c0 >= 0.0) if right else (c0 < 0.0)
		var own1: = (c1 >= 0.0) if right else (c1 < 0.0)
		if own0 and start == INF:
			start = d0
		if own0 != own1:
			var cross: = lerpf(d0, d1, c0 / (c0 - c1))
			if own0:
				_seam_run(kit, ctx, pc, nom, start, cross)
				start = INF
			else:
				start = cross
	if start != INF:
		_seam_run(kit, ctx, pc, nom, start, slope_len + 0.02)


func _seam_run(kit: MeshKit, ctx: Dictionary, pc: Pitch, a: float, 
		d0: float, d1: float) -> void :
	if d1 - d0 < 0.03:
		return
	var n: Vector3 = pc.normal
	var mats: Dictionary = ctx.mats
	_beam(kit, mats.trim, mats.seam, _pitch_pt(ctx, pc, a, d0) + n * 0.088, 
		_pitch_pt(ctx, pc, a, d1) + n * 0.088, n, 0.052, 0.052, FACES_SIDES_TOP)














func _pitch_timber(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int, 
		a0: float, a1: float) -> void :
	var mats: Dictionary = ctx.mats
	var trim: Material = mats.trim
	var r: RandomNumberGenerator = ctx.drng
	var slope_len: float = ctx.slope_len
	var bays: int = ctx.bays
	var side_i: int = pc.side_i
	var n: Vector3 = pc.normal
	var ridge_dir: Vector3 = ctx.ridge_dir
	var slope: Vector3 = pc.slope
	var half: float = float(ctx.long_span) * 0.5
	var under: = ROOF_SHEET_T + 0.006
	var bay_w: = a1 - a0




	var rafters: Array[float] = []
	if k >= 1:
		rafters.append(a0 - bay_w * 0.5)
	if k == bays - 2:
		rafters.append(a1 + bay_w * 0.5)
	var roff: = n * - (under + 0.075)
	for ra: float in rafters:


		var top: = 0.12
		if bool(ctx.hip):
			var from_end: = half - absf(ra) - 0.1
			var h_in: float = ctx.h_in
			if from_end < h_in:
				top = maxf(top, float(ctx.d_clip) * (1.0 - from_end / h_in))
		if top > slope_len - 0.4:
			continue
		_beam(kit, trim, mats.rafter, _pitch_pt(ctx, pc, ra, top) + roff, 
			_pitch_pt(ctx, pc, ra, slope_len - 0.08) + roff, n, 0.075, 0.15, 
			FACES_SIDES_TOP)
	var count: = clampi(int(round(slope_len / 1.05)), 3, 6)


	var stagger: = 0.08 if (k & 1) == 1 else 0.0
	var boff: = n * - (under + 0.024)
	for i in count:
		var d: = slope_len * (float(i) + 0.5) / float(count) + stagger\
		+ r.randf_range(-0.05, 0.05)
		var lo: = _crack_at(pc, k, d)
		var hi: = _crack_at(pc, k + 1, d)
		if k > 0:
			lo -= r.randf_range(0.18, 0.78)
		if k < bays - 1:
			hi += r.randf_range(0.18, 0.78)
		var p0: = _pitch_pt(ctx, pc, maxf(lo, - half + 0.04), d) + boff
		var p1: = _pitch_pt(ctx, pc, minf(hi, half - 0.04), d) + boff
		_beam(kit, trim, mats.batten, p0, p1, n, 0.09, 0.045, FACES_SIDES_TOP)
		for e in 2:
			if (e == 0 and k == 0) or (e == 1 and k == bays - 1):
				continue
			if r.randf() > 0.45:
				continue
			var tip: Vector3 = p0 if e == 0 else p1
			var dir: = (ridge_dir * (-1.0 if e == 0 else 1.0)).rotated(n, 
				r.randf_range(-0.45, 0.45))
			var s0: = tip + slope * r.randf_range(-0.03, 0.03)
			_beam(kit, trim, mats.splinter, s0 - dir * 0.04, 
				s0 + dir * r.randf_range(0.1, 0.24), n, 0.032, 0.028, 
				FACES_SIDES_TOP)








func _pitch_timber_rich(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int, a0: float, a1: float) -> void :
	var mats: Dictionary = ctx.mats
	var trim: Material = mats.trim
	var r: RandomNumberGenerator = ctx.drng
	var slope_len: float = ctx.slope_len
	var bays: int = ctx.bays
	var n: Vector3 = pc.normal
	var ridge_dir: Vector3 = ctx.ridge_dir
	var slope: Vector3 = pc.slope
	var half: float = float(ctx.long_span) * 0.5
	var under: = ROOF_SHEET_T + 0.006
	var bay_w: = a1 - a0
	var full: bool = bool(ctx.get("full", false))
	var rafters: Array[float] = []
	if k >= 1:
		rafters.append(a0 - bay_w * 0.5)
	if k == bays - 2:
		rafters.append(a1 + bay_w * 0.5)
	rafters.append(a0 + bay_w * 0.25)
	var roff: = n * - (under + 0.075)
	for ra: float in rafters:
		var top: = 0.12
		if bool(ctx.hip):
			var from_end: = half - absf(ra) - 0.1
			var h_in: float = ctx.h_in
			if from_end < h_in:
				top = maxf(top, float(ctx.d_clip) * (1.0 - from_end / h_in))
		if top > slope_len - 0.4:
			continue
		var bot: = slope_len - 0.08
		var p_top: = _pitch_pt(ctx, pc, ra, top) + roff
		var p_bot: = _pitch_pt(ctx, pc, ra, bot) + roff
		if r.randf() < 0.3:

			var cut: = lerpf(top, bot, r.randf_range(0.35, 0.7))
			var p_cut: = _pitch_pt(ctx, pc, ra, cut) + roff
			_beam(kit, trim, mats.rafter, p_top, p_cut, n, 0.075, 0.15, FACES_SIDES_TOP)
			var drop: = n * - r.randf_range(0.25, 0.6) + ridge_dir * r.randf_range(-0.15, 0.15)
			_beam(kit, trim, (mats.rafter as Color).darkened(0.08), p_cut + drop * 0.3, p_bot + drop, n, 0.075, 
				0.15, FACES_SIDES_TOP)
			_beam(kit, trim, mats.splinter, p_cut, p_cut + slope * 0.16 + n * -0.05, n, 0.04, 0.05, FACES_SIDES_TOP)
		else:
			_beam(kit, trim, mats.rafter, p_top, p_bot, n, 0.075, 0.15, FACES_SIDES_TOP)
	var count: = clampi(int(round(slope_len / 0.42)), 6, 13)
	var stagger: = 0.07 if (k & 1) == 1 else 0.0
	var boff: = n * - (under + 0.024)
	for i in count:
		var d: = slope_len * (float(i) + 0.5) / float(count) + stagger + r.randf_range(-0.04, 0.04)
		var lo: = _crack_at(pc, k, d)
		var hi: = _crack_at(pc, k + 1, d)
		var cut_lo: = lo
		var cut_hi: = hi
		if k > 0:
			cut_lo = lo - r.randf_range(0.25, 1.25)
		if k < bays - 1:
			cut_hi = hi + r.randf_range(0.25, 1.25)

		if full:
			var inw: float = float(ctx.h_in) * maxf(1.0 - d / slope_len, 0.0)
			cut_lo = maxf(cut_lo, - half + inw + 0.02)
			cut_hi = minf(cut_hi, half - inw - 0.02)
		var lim_lo: = maxf(cut_lo, - half + 0.04)
		var lim_hi: = minf(cut_hi, half - 0.04)
		for e in 2:
			var past: = ((e == 0 and k > 0) or (e == 1 and k < bays - 1))\
			and absf((lim_lo if e == 0 else lim_hi) - (lo if e == 0 else hi)) > 0.2
			var tear: float = lo if e == 0 else hi
			var end_a: float = lim_lo if e == 0 else lim_hi
			if not past or r.randf() > 0.34:
				continue

			var snap_a: = lerpf(tear, end_a, r.randf_range(0.25, 0.7))
			if e == 0:
				lim_lo = snap_a
			else:
				lim_hi = snap_a
			var sp: = _pitch_pt(ctx, pc, snap_a, d) + boff
			var hang_dir: = (ridge_dir * (-1.0 if e == 0 else 1.0) * r.randf_range(0.4, 0.8)
				- n * r.randf_range(0.5, 1.0) + slope * r.randf_range(-0.2, 0.2)).normalized()
			_beam(kit, trim, (mats.batten as Color).darkened(0.06), sp, sp + hang_dir * absf(end_a - snap_a), n, 
				0.09, 0.045, FACES_SIDES_TOP)
		var p0: = _pitch_pt(ctx, pc, lim_lo, d) + boff
		var p1: = _pitch_pt(ctx, pc, lim_hi, d) + boff
		_beam(kit, trim, mats.batten, p0, p1, n, 0.09, 0.045, FACES_SIDES_TOP)
		for e in 2:
			if (e == 0 and k == 0) or (e == 1 and k == bays - 1):
				continue
			if r.randf() > 0.7:
				continue
			var tip: Vector3 = p0 if e == 0 else p1
			for sk in r.randi_range(1, 2):
				var dir: = (ridge_dir * (-1.0 if e == 0 else 1.0)).rotated(n, r.randf_range(-0.6, 0.6))
				var s0: = tip + slope * r.randf_range(-0.03, 0.03)
				_beam(kit, trim, mats.splinter, s0 - dir * 0.04, s0 + dir * r.randf_range(0.12, 0.35)
					- n * r.randf_range(0.0, 0.08), n, 0.03, 0.026, FACES_SIDES_TOP)





func _torn_tongues(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int) -> void :
	var r: RandomNumberGenerator = ctx.drng
	var skin: Material = (ctx.mats as Dictionary).skin
	var bands: int = ctx.bands
	var bays: int = ctx.bays
	var slope_len: float = ctx.slope_len
	var side_i: int = pc.side_i
	var n: Vector3 = pc.normal
	var slope: Vector3 = pc.slope
	var ridge_dir: Vector3 = ctx.ridge_dir
	if bands < 4:
		return
	for e in 2:
		if (e == 0 and k == 0) or (e == 1 and k == bays - 1):
			continue
		var b: = k if e == 0 else k + 1
		var out: = ridge_dir * (-1.0 if e == 0 else 1.0)
		for unused in r.randi_range(2, 3):
			var j: = r.randi_range(1, bands - 2)
			var t0: = r.randf_range(0.05, 0.4)
			var t1: = minf(t0 + r.randf_range(0.3, 0.55), 0.97)
			var dj0: = slope_len * float(j) / float(bands)
			var dj1: = slope_len * float(j + 1) / float(bands)
			var e0: = pc.cracks[b][j]
			var e1: = pc.cracks[b][j + 1]
			var h0: = _pitch_pt(ctx, pc, lerpf(e0, e1, t0), lerpf(dj0, dj1, t0))\
			- n * 0.014
			var h1: = _pitch_pt(ctx, pc, lerpf(e0, e1, t1), lerpf(dj0, dj1, t1))\
			- n * 0.014
			var len0: = r.randf_range(0.2, 0.46)
			var len1: = len0 * r.randf_range(0.45, 1.15)
			var b0: = r.randf_range(0.55, 1.2)
			var b1: = b0 + r.randf_range(-0.25, 0.25)
			var tip0: = h0 + out * (len0 * cos(b0)) - n * (len0 * sin(b0))\
			+ slope * r.randf_range(-0.07, 0.07)
			var tip1: = h1 + out * (len1 * cos(b1)) - n * (len1 * sin(b1))
			var fn: = (h1 - h0).cross(tip0 - h0).normalized()
			if fn.dot(n) < 0.0:
				fn = - fn
			kit.quad(skin, h0, h1, tip1, tip0, fn)
			kit.quad(skin, h0, h1, tip1, tip0, - fn)






func _roof_patch(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int, 
		pa: float, pd: float, pw: float, pl: float, dormer: Dictionary) -> void :
	var mats: Dictionary = ctx.mats
	var trim: Material = mats.trim
	var side_i: int = pc.side_i
	var n: Vector3 = pc.normal
	var slope: Vector3 = pc.slope
	var d0: = pd - pl * 0.5
	var d1: = pd + pl * 0.5
	var lo: = maxf(_crack_at(pc, k, d0), _crack_at(pc, k, d1)) + 0.07
	var hi: = minf(_crack_at(pc, k + 1, d0), 
		_crack_at(pc, k + 1, d1)) - 0.07
	if hi - lo < 0.32:
		return


	var w: = minf(minf(pw, hi - lo), 0.95)
	var l: = minf(pl, w * 1.25)
	var c: = clampf(pa, lo + w * 0.5, hi - w * 0.5)
	if _in_dormer(dormer, c, pd, maxf(w, l) * 0.5):
		return
	var corners: = [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), 
		Vector2(-0.5, 0.5)]
	var rim: = PackedVector3Array()
	var sheet: = PackedVector3Array()
	for i in 4:
		var q: Vector2 = corners[i]

		var a: = c + q.x * w + 0.035 * sin(float(i) * 2.17 + c * 5.3 + pd * 3.1)
		var d: = pd + q.y * l + 0.035 * sin(float(i) * 1.37 + c * 2.9 - pd * 4.3)
		rim.append(_pitch_pt(ctx, pc, a + signf(q.x) * 0.045, d + signf(q.y) * 0.045)
			+ n * 0.053)
		sheet.append(_pitch_pt(ctx, pc, a, d) + n * 0.06)
	var zinc: = (mats.patch as Color).lerp(mats.wear, 0.22)
	kit.poly(trim, rim, n, mats.wear)
	kit.poly(trim, sheet, n, zinc)
	kit.quad(trim, sheet[0] + n * 0.002, sheet[1] + n * 0.002, 
		sheet[1] + slope * 0.055 + n * 0.002, sheet[0] + slope * 0.055 + n * 0.002, 
		n, zinc.darkened(0.32))

	for e: float in [-0.26, 0.24]:
		var ra: = c + e * w
		var rd: = pd + l * 0.5
		var run: = PackedVector3Array()
		for q: Vector2 in [Vector2(-0.07, -0.02), Vector2(0.07, -0.02), 
				Vector2(0.018, 0.34 + 0.08 * sin(c * 9.0 + e * 7.0)), Vector2(-0.018, 0.3)]:
			run.append(_pitch_pt(ctx, pc, ra + q.x, rd + q.y) + n * 0.0565)
		kit.poly(trim, run, n, mats.wear)






func _rust_run(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int, 
		sa: float, sd: float, sw: float, sl: float, turn: float, 
		blot: PackedFloat32Array, dormer: Dictionary) -> void :
	var mats: Dictionary = ctx.mats
	var side_i: int = pc.side_i
	var n: Vector3 = pc.normal
	var lo: = _crack_at(pc, k, sd) + sw
	var hi: = _crack_at(pc, k + 1, sd) - sw
	if hi <= lo:
		return
	var a: = clampf(sa, lo, hi)
	if _in_dormer(dormer, a, sd, sl * 0.5):
		return
	var t: = turn * 0.22
	var down: = Vector2(sin(t), cos(t))
	var across: = Vector2(cos(t), - sin(t))
	var g: = _pitch_grad(pc, a, sd)
	var lift: = g.origin + n * 0.056
	var pts: = PackedVector3Array()
	for q: Vector2 in [Vector2(-0.5, -0.3), Vector2(-0.3, -0.5), Vector2(0.3, -0.5), 
			Vector2(0.5, -0.3), Vector2(0.1, 0.5), Vector2(-0.1, 0.5)]:
		var o: = across * (q.x * sw) + down * (q.y * sl)
		pts.append(lift + g.basis.x * o.x + g.basis.y * o.y)
	kit.poly(mats.trim, pts, n, mats.wear)
	if blot.size() == 5:
		_blot(kit, ctx, pc, k, Vector2(a + blot[0], sd - sl * 0.5 + blot[1] * 0.5), 
			sw * blot[2] * 0.75 + 0.03, sl * blot[3] * 0.45 + 0.03, blot[4], 
			(mats.wear as Color).darkened(0.08), 0.057)





func _blot(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int, at: Vector2, 
		rx: float, rz: float, turn: float, col: Color, lift: float) -> void :
	var n: Vector3 = pc.normal
	var pts: = PackedVector3Array()
	var c: = cos(turn)
	var s: = sin(turn)
	var reach: = maxf(rx, rz) * 1.08
	var clear: = _in_bay(pc, k, at.x - reach, at.x + reach, at.y - reach, 
		at.y + reach, 0.02)
	var g: = _pitch_grad(pc, at.x, at.y)
	var base: = g.origin + n * lift
	for i in 7:
		var ang: = TAU * float(i) / 7.0
		var wob: = 0.78 + 0.3 * sin(float(i) * 2.4 + at.x * 7.1 + at.y * 3.7)
		var ox: = cos(ang) * rx * wob
		var oz: = sin(ang) * rz * wob
		var d: = at.y + ox * s + oz * c
		var a: = at.x + ox * c - oz * s
		if not clear:
			a = clampf(a, _crack_at(pc, k, d) + 0.02, _crack_at(pc, k + 1, d) - 0.02)
		pts.append(base + g.basis.x * (a - at.x) + g.basis.y * (d - at.y))
	kit.poly(ctx.mats.trim, pts, n, col)



static func _in_dormer(dormer: Dictionary, a: float, d: float, pad: float) -> bool:
	if dormer.is_empty():
		return false
	var half: float = float(dormer.w) * 0.5 + float(dormer.so) + pad
	return absf(a - float(dormer.a_c)) < half and d > float(dormer.d_back) - pad\
	and d < float(dormer.d_f) + 0.3 + pad




















func _pitch_snow(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int, 
		a0: float, a1: float, dormer: Dictionary) -> void :
	var mats: Dictionary = ctx.mats
	var snow: Material = mats.snow_mat
	var white: Color = mats.snow
	var side_i: int = pc.side_i
	var normal: Vector3 = pc.normal
	var slope: Vector3 = pc.slope
	var ridge_dir: Vector3 = ctx.ridge_dir
	var slope_len: float = ctx.slope_len
	var bands: int = ctx.bands
	var ph: = float(posmod(int(ctx.salt), 733)) * 0.021 + float(side_i) * 1.77






	var samples: = maxi(3, int(ceil((a1 - a0) / 0.32)))
	var bed: = PackedVector3Array()
	var lip: = PackedVector3Array()
	var deeps: = PackedFloat32Array()


	if barn or _own_skin:
		_barn_icicles(kit, ctx, pc, k, a0, a1, mats)
		return
	for i in samples + 1:
		var t: = float(i) / float(samples)
		var na: = lerpf(a0, a1, t)
		var ia: = _snow_inner(na, ph, slope_len)
		var ea: = _pitch_d(pc, na, bands)



		bed.append(_pitch_pt(ctx, pc, _bay_a(pc, k, t, ia), ia) + normal * 0.05)
		lip.append(_pitch_pt(ctx, pc, _bay_a(pc, k, t, ea), ea + 0.09) + normal * 0.05)
		deeps.append(SNOW_DEPTH * (0.78 + 0.3 * sin(na * 0.83 - ph)))
	for i in samples:
		var ba: = bed[i]
		var bb: = bed[i + 1]
		var oa: = lip[i]
		var ob: = lip[i + 1]
		var da: = deeps[i]
		var db: = deeps[i + 1]
		var top_a: = ba + normal * da
		var top_b: = bb + normal * db
		var ua: = oa + normal * (da * 0.86)
		var ub: = ob + normal * (db * 0.86)
		kit.quad(snow, top_a, top_b, ub, ua, normal, white)
		kit.quad(snow, ba, bb, top_b, top_a, - slope, white)
		kit.quad(snow, ub, ua, oa, ob, slope, white)
		if i == 0:
			kit.quad(snow, ba, top_a, ua, oa, - ridge_dir, white)
		if i == samples - 1:
			kit.quad(snow, bb, top_b, ub, ob, ridge_dir, white)




	var cap_deep: = SNOW_DEPTH * 0.72
	var crest: = PackedVector3Array()
	var foot: = PackedVector3Array()
	for i in samples + 1:
		var t: = float(i) / float(samples)
		var lo: = slope_len * clampf(0.145 + 0.085 * _snow_wave(lerpf(a0, a1, t) * 1.37, 
			ph * 2.1 + 1.9), 0.04, 0.32)
		crest.append(_pitch_pt(ctx, pc, _bay_a(pc, k, t, 0.02), 0.02) + normal * 0.05)
		foot.append(_pitch_pt(ctx, pc, _bay_a(pc, k, t, lo), lo) + normal * 0.05)
	for i in samples:
		var ra: = crest[i]
		var rb: = crest[i + 1]
		var ea2: = foot[i]
		var eb2: = foot[i + 1]
		var up: = normal * cap_deep
		kit.quad(snow, ra + up, rb + up, eb2 + up, ea2 + up, normal, white)
		kit.quad(snow, ea2 + up, eb2 + up, eb2, ea2, slope, white)
		if i == 0:
			kit.quad(snow, ra, ra + up, ea2 + up, ea2, - ridge_dir, white)
		if i == samples - 1:
			kit.quad(snow, rb, rb + up, eb2 + up, eb2, ridge_dir, white)















	for t_i in _rng.randi_range(1, 2):
		var ta2: = _rng.randf_range(a0 + 0.15, a1 - 0.15)
		var td: float = _snow_inner(ta2, ph, slope_len)\
		- _rng.randf_range(0.1, slope_len * 0.11)
		var rx: = _rng.randf_range(0.16, maxf(0.2, (a1 - a0) * 0.26))
		var rz: = _rng.randf_range(0.2, slope_len * 0.13)
		var dp: = SNOW_DEPTH * _rng.randf_range(0.55, 0.85)
		_snow_lobe(kit, ctx, pc, k, ta2, td, rx, rz, dp, 
			not _in_dormer(dormer, ta2, td, maxf(rx, rz)))
	for unused in (1 if _rng.randf() < 0.42 else 0):
		var la2: = _rng.randf_range(a0 + 0.2, a1 - 0.2)
		var ld: = _rng.randf_range(slope_len * 0.26, slope_len * 0.62)
		var lrx: = _rng.randf_range(0.22, maxf(0.26, (a1 - a0) * 0.3))
		var lrz: = _rng.randf_range(0.18, slope_len * 0.1)
		var ldp: = SNOW_DEPTH * _rng.randf_range(0.42, 0.72)
		_snow_lobe(kit, ctx, pc, k, la2, ld, lrx, lrz, ldp, 
			not _in_dormer(dormer, la2, ld, maxf(lrx, lrz)))




	kit.shadow_off()
	var icicle_step: = _rng.randf_range(0.3, 0.44)
	var n_ice: = maxi(2, int((a1 - a0) / icicle_step))
	var lo_e: = pc.cracks[k][bands] + 0.03
	var hi_e: = pc.cracks[k + 1][bands] - 0.03
	for i in n_ice + 1:
		if _rng.randf() < 0.42:
			continue
		var ia2: = a0 + (a1 - a0) * float(i) / float(n_ice)
		var ih: = _rng.randf_range(0.12, 0.42)
		var iw: = _rng.randf_range(0.028, 0.058)
		if ia2 < lo_e or ia2 > hi_e:
			continue
		var hang: = _pitch_pt(ctx, pc, ia2, 
			_pitch_d(pc, ia2, bands) + 0.1) + normal * 0.05
		_icicle(kit, snow, mats.ice, hang, iw, ih)




func _barn_icicles(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int, a0: float, a1: float, mats: Dictionary) -> void :
	var bands: int = ctx.bands
	kit.shadow_off()
	var step: = _rng.randf_range(0.26, 0.4)
	var n_ice: = maxi(2, int((a1 - a0) / step))
	var lo_e: = pc.cracks[k][bands] + 0.03
	var hi_e: = pc.cracks[k + 1][bands] - 0.03
	for i in n_ice + 1:
		if _rng.randf() < 0.35:
			continue
		var ia: = a0 + (a1 - a0) * float(i) / float(n_ice)
		var ih: = _rng.randf_range(0.1, 0.48)
		var iw: = _rng.randf_range(0.026, 0.055)
		if ia < lo_e or ia > hi_e:
			continue
		var hang: = _pitch_pt(ctx, pc, ia, _pitch_d(pc, ia, bands) - 0.02) - pc.normal * 0.04
		_icicle(kit, mats.snow_mat, mats.ice, hang, iw, ih)
	kit.shadow_on()













func _snow_lobe(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int, ca: float, 
		cd: float, rx: float, rz: float, depth: float, build: = true) -> void :
	var mats: Dictionary = ctx.mats
	var snow: Material = mats.snow_mat
	var white: Color = mats.snow
	var side_i: int = pc.side_i
	var normal: Vector3 = pc.normal
	var sides: = _rng.randi_range(11, 15)
	var wobs: = PackedFloat32Array()
	for s_i in sides:
		wobs.append(_rng.randf_range(0.7, 1.24))
	if not build:
		return
	var ac: = _keep_a(pc, k, ca, cd)
	var clear: = _in_bay(pc, k, ac - rx * 1.25, ac + rx * 1.25, cd - rz * 1.25, 
		cd + rz * 1.25, 0.03)
	var g: = _pitch_grad(pc, ac, cd)
	var rim: = PackedVector3Array()
	var shoulder: = PackedVector3Array()
	for s_i in sides:
		var ang: = TAU * float(s_i) / float(sides)
		var cx: = cos(ang) * wobs[s_i]
		var cz: = sin(ang) * wobs[s_i]
		var ra: = ac + cx * rx
		var sa: = ac + cx * rx * 0.52
		var rd: = cz * rz
		var sd: = cz * rz * 0.52
		if not clear:
			ra = _keep_a(pc, k, ra, cd + rd)
			sa = _keep_a(pc, k, sa, cd + sd)
		rim.append(g.origin + g.basis.x * (ra - ac) + g.basis.y * rd
			+ normal * 0.052)
		shoulder.append(g.origin + g.basis.x * (sa - ac) + g.basis.y * sd
			+ normal * (0.052 + depth))
	var top: = g.origin + normal * (0.052 + depth * 1.12)
	var fan: = PackedVector3Array([top])
	fan.append_array(shoulder)
	fan.append(shoulder[0])
	kit.poly(snow, fan, normal, white)
	var lip: = PackedVector3Array()
	var outs: = PackedVector3Array()
	for s_i in sides:
		lip.append(rim[s_i] + normal * depth * 0.3)
		outs.append((rim[s_i] - top).normalized())
	kit.band(snow, shoulder, lip, PackedVector3Array([normal]), white)
	kit.band(snow, lip, rim, outs, white)



static func _snow_inner(a: float, ph: float, slope_len: float) -> float:
	return slope_len * clampf(0.8 + 0.15 * _snow_wave(a, ph), 0.5, 0.99)









static func _snow_wave(a: float, ph: float) -> float:
	return 0.5 * sin(a * 0.41 + ph) + 0.28 * sin(a * 0.97 - ph * 1.6)\
	+ 0.15 * sin(a * 2.33 + ph * 0.7) + 0.07 * sin(a * 5.17 - ph * 2.2)







static var old_house: = false




func _add_pitch_section(ctx: Dictionary, entry: Dictionary) -> void :
	var kit: MeshKit = entry.kit
	if kit.is_empty():
		return
	var pc: Pitch = entry.pc
	var a0: float = entry.a0
	var a1: float = entry.a1
	var mesh: = kit.commit()
	var at: Vector3 = ctx.at
	var xform: = Transform3D(Basis.IDENTITY, at)
	var mi: MeshInstance3D = _arena.add_mesh(mesh, xform)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("roof_section", true)
	mi.set_meta("roof_visible", true)

	if entry.has("chimney_top"):
		mi.set_meta("chimney_top", entry.chimney_top)


	if entry.has("dormer_at"):
		mi.set_meta("dormer_at", entry.dormer_at)




	var r: Rect2 = ctx.wing_rect






	var w_lo: float = r.position.x if bool(ctx.long_x) else r.position.y
	var w_hi: float = r.end.x if bool(ctx.long_x) else r.end.y
	var base: float = at.x if bool(ctx.long_x) else at.z
	var lo: = clampf(base + a0, w_lo, w_hi)
	var hi: = clampf(base + a1, w_lo, w_hi)
	var near: float = r.position.y if bool(ctx.long_x) else r.position.x
	var far: float = r.end.y if bool(ctx.long_x) else r.end.x
	var mid: float = (near + far) * 0.5







	var down: Vector3 = (ctx.across_dir as Vector3) * float(pc.side)
	var to_near: bool = (down.z if bool(ctx.long_x) else down.x) < 0.0
	if old_house:
		to_near = float(pc.side) < 0.0
	var c0: float = near if to_near else mid
	var c1: float = mid if to_near else far
	var foot: = Rect2(lo, c0, hi - lo, c1 - c0) if bool(ctx.long_x)\
	else Rect2(c0, lo, c1 - c0, hi - lo)
	mi.set_meta("roof_foot", foot)



	var slope_len: float = ctx.slope_len
	var nrm: Vector3 = pc.normal
	var bas: Basis = pc.basis
	var sheet_mid: = _pitch_pt(ctx, pc, (a0 + a1) * 0.5, slope_len * 0.5)
	if entry.has("hull"):


		var hull: = ConvexPolygonShape3D.new()
		hull.points = entry.hull
		mi.set_meta("roof_body", _arena.add_roof_body(
			Transform3D(Basis.IDENTITY, at), Vector3.ZERO, hull))
	else:
		mi.set_meta("roof_body", _arena.add_roof_body(
			Transform3D(bas, at + sheet_mid - nrm * (ROOF_BODY_T * 0.5)), 
			Vector3(absf(a1 - a0), ROOF_BODY_T, slope_len)))
	_b.parts.append(mi)
	_b.roof_sections.append(mi)













	var shade: MeshInstance3D = _arena.add_mesh(kit.commit_merged(), xform)
	shade.material_override = _pitch_shadow_material()
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	shade.set_meta("roof_section", true)
	mi.set_meta("roof_shade", shade)
	_b.shadow_roofs.append(shade)
	_b.parts.append(shade)
	(ctx.pieces as Array).append([mi, shade])
	_take_roof(mi)




func _pitch_shadow_material() -> StandardMaterial3D:
	if _mat_roof_shadow == null:
		var m: = StandardMaterial3D.new()
		m.albedo_color = Color(0.1, 0.1, 0.1)
		_mat_roof_shadow = share(m)
	return _mat_roof_shadow



















func _country_gable_boarding(ctx: Dictionary) -> void :
	var mats: Dictionary = ctx.mats
	var trim: Material = mats.trim
	var long_span: float = ctx.long_span
	var half_short: float = ctx.half_short
	var rise: float = ctx.rise
	var ridge_dir: Vector3 = ctx.ridge_dir
	var across_dir: Vector3 = ctx.across_dir
	var long_x: bool = ctx.long_x
	var paint: Color = mats.paint
	var batten: Color = (mats.paint_light as Color).darkened(0.12)
	var style: int = Gable.VERTICAL if church else int(_house.get("gable", Gable.VERTICAL))
	var hole: int = GableHole.NONE if church else int(_house.get("hole", GableHole.NONE))
	var carved: bool = not church and bool(_house.get("carved", false))

	var hip: bool = ctx.get("hip", false)
	var y_top: float = ctx.y_clip if hip else rise
	var top_w: = half_short * (1.0 - y_top / rise)
	var d_from: float = ctx.d_clip if hip else 0.0
	var finial: bool = not church and not hip and bool(_house.get("finial", false))
	for end: float in [-1.0, 1.0]:
		var kit: = MeshKit.new()
		var end_c: Vector3 = ridge_dir * (end * (long_span * 0.5 + 0.035))
		var normal: Vector3 = ridge_dir * end
		if hip:
			kit.quad(trim, end_c - across_dir * half_short, 
				end_c + across_dir * half_short, 
				end_c + across_dir * top_w + Vector3.UP * y_top, 
				end_c - across_dir * top_w + Vector3.UP * y_top, normal, paint)
		else:
			kit.tri(trim, end_c - across_dir * half_short, 
				end_c + across_dir * half_short, 
				end_c + Vector3.UP * rise, normal, paint)
		var spacing: = _rng.randf_range(0.52, 0.76)
		_gable_boards(kit, ctx, end_c, normal, spacing, style, batten, y_top)
		if hole != GableHole.NONE and rise > 2.2:
			_gable_hole(kit, ctx, end_c, normal, hole, y_top)


		for side_i in 2:
			var pc: = _pitch_side(ctx, side_i, false)
			var run: = float(ctx.slope_len) - d_from
			var mid: = _pitch_pt(ctx, pc, end * (long_span * 0.5), 
				d_from + run * 0.5)
			kit.box(trim, mid + (pc.normal as Vector3) * 0.1
				+ normal * 0.045, 
				Vector3(0.1, 0.2, run + (0.07 if hip else 0.14)), pc.basis, batten)
			if carved:
				_verge_lace(kit, ctx, pc, end, normal, batten, d_from)
		if finial:
			var apex: = end_c + Vector3.UP * rise + normal * 0.05
			kit.box(trim, apex + Vector3.UP * 0.3, Vector3(0.075, 0.62, 0.075), 
				Basis.IDENTITY, batten)
			var tip: = apex + Vector3.UP * 0.86
			var ring: Array[Vector3] = []
			for q in 4:
				var ang: = TAU * (float(q) + 0.5) / 4.0
				ring.append(apex + Vector3.UP * 0.62
					+ Vector3(cos(ang), 0.0, sin(ang)) * 0.075)
			for q in 4:
				var qa: Vector3 = ring[q]
				var qb: Vector3 = ring[(q + 1) % 4]
				var fnrm: = (qa + qb) * 0.5 - (apex + Vector3.UP * 0.62)
				kit.tri(trim, qa, qb, tip, (fnrm + Vector3.UP * 0.4).normalized(), batten)
		var beam_size: = Vector3(0.13, 0.18, half_short * 2.08) if long_x\
		else Vector3(half_short * 2.08, 0.18, 0.13)
		kit.box(trim, end_c + Vector3.UP * 0.1 + normal * 0.025, 
			beam_size, Basis.IDENTITY, batten)
		var node: MeshInstance3D = _arena.add_mesh(kit.commit(), 
			Transform3D(Basis.IDENTITY, ctx.at))
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_b.parts.append(node)
		_b.roof_parts.append(node)










		var r: Rect2 = ctx.wing_rect
		var w_lo: float = r.position.x if long_x else r.position.y
		var w_hi: float = r.end.x if long_x else r.end.y
		var depth: = minf(GABLE_FOOT, w_hi - w_lo)
		var lo: float = w_lo if end < 0.0 else w_hi - depth
		node.set_meta("roof_foot", 
			Rect2(lo, r.position.y, depth, r.size.y) if long_x
			else Rect2(r.position.x, lo, r.size.x, depth))




		var tri: = ConvexPolygonShape3D.new()
		var th: = normal * 0.06
		var g0: = end_c - across_dir * half_short
		var g1: = end_c + across_dir * half_short
		var tops: Array[Vector3] = [end_c + Vector3.UP * rise]
		if hip:
			tops = [end_c + across_dir * top_w + Vector3.UP * y_top, 
				end_c - across_dir * top_w + Vector3.UP * y_top]
		var gpts: = PackedVector3Array([g0 - th, g1 - th, g0 + th, g1 + th])
		for g2 in tops:
			gpts.append(g2 - th)
			gpts.append(g2 + th)
		tri.points = gpts
		node.set_meta("roof_body", _arena.add_roof_body(
			Transform3D(Basis.IDENTITY, ctx.at), Vector3.ZERO, tri))
		_b.roof_gables.append(node)
		(ctx.pieces as Array).append([node, null])




func _gable_boards(kit: MeshKit, ctx: Dictionary, end_c: Vector3, normal: Vector3, 
		spacing: float, style: int, col: Color, y_top: float) -> void :
	var trim: Material = (ctx.mats as Dictionary).trim
	var half_short: float = ctx.half_short
	var rise: float = ctx.rise
	var across_dir: Vector3 = ctx.across_dir
	var face: = normal * 0.018
	match style:
		Gable.HORIZONTAL:
			var y: = 0.24
			while y < y_top - 0.2:
				var l: = half_short * (1.0 - y / rise) - 0.04
				_beam(kit, trim, col, end_c - across_dir * l + Vector3.UP * y + face, 
					end_c + across_dir * l + Vector3.UP * y + face, Vector3.UP, 0.045, 
					0.05)
				y += spacing * 0.52
		Gable.CHEVRON:


			var i: = 1
			while true:
				var b: = half_short - float(i) * spacing * 0.85
				if b < 0.3:
					break
				var h: = rise * b / half_short
				var top: = end_c + Vector3.UP * (h - 0.02) + face
				for s: float in [-1.0, 1.0]:
					var foot: = end_c + across_dir * (s * b) + Vector3.UP * 0.05 + face
					var head: = top
					if h - 0.02 > y_top - 0.03:

						head = foot.lerp(top, (y_top - 0.08) / (h - 0.07))
					_beam(kit, trim, col, foot, head, normal, 0.055, 0.045)
				i += 1
		Gable.SUNBURST:

			var hub: = end_c + Vector3.UP * (rise * 0.1) + face
			var rays: = 9
			for i in rays:
				var th: = deg_to_rad(lerpf(14.0, 166.0, float(i) / float(rays - 1)))
				var c: = cos(th)
				var s: = sin(th)


				var t: = rise * 0.9 / (absf(c) * rise / half_short + s)
				if s > 0.01:
					t = minf(t, (y_top - 0.06 - rise * 0.1) / s)
				var dir: = across_dir * c + Vector3.UP * s
				_beam(kit, trim, col, hub + dir * 0.18, hub + dir * (t - 0.06), 
					normal, 0.05, 0.045)
			var fan: = PackedVector3Array([hub + normal * 0.006])
			for i in 7:
				var th2: = PI * float(i) / 6.0
				fan.append(hub + normal * 0.006 + across_dir * (cos(th2) * 0.3)
					+ Vector3.UP * (sin(th2) * 0.3))
			kit.poly(trim, fan, normal, col.lightened(0.12))
		_:
			var boards: = maxi(5, int(floor((half_short * 2.0) / spacing)))
			for k in range(1, boards):
				var u: = - half_short + half_short * 2.0 * float(k) / float(boards)
				var bh: = minf(rise * (1.0 - absf(u) / half_short), y_top)
				if bh < 0.1:
					continue
				var foot: = end_c + across_dir * u + face
				_beam(kit, trim, col, foot, foot + Vector3.UP * bh, normal, 0.055, 0.045, 
					29)




func _gable_hole(kit: MeshKit, ctx: Dictionary, end_c: Vector3, normal: Vector3, 
		hole: int, y_top: float) -> void :
	var mats: Dictionary = ctx.mats
	var trim: Material = mats.trim
	var rise: float = ctx.rise
	var fb: = Basis(Vector3.UP.cross(normal), Vector3.UP, normal)
	var c: = end_c + Vector3.UP * minf(rise * 0.4, y_top * 0.58) + normal * 0.06
	match hole:
		GableHole.WINDOW:
			var ww: = clampf(rise * 0.15, 0.42, 0.6)
			_dormer_window(kit, ctx, fb, c, ww, ww * 1.18)
		GableHole.VENT:
			var hw: = clampf(rise * 0.13, 0.36, 0.52)
			var a: = c - fb.x * hw - Vector3.UP * (hw * 0.55)
			var b: = c + fb.x * hw - Vector3.UP * (hw * 0.55)
			var t: = c + Vector3.UP * (hw * 0.75)
			kit.tri(trim, a - fb.x * 0.06 - Vector3.UP * 0.04, 
				b + fb.x * 0.06 - Vector3.UP * 0.04, t + Vector3.UP * 0.07, normal, 
				mats.sash)
			_dormer_louvre(kit, ctx, fb, a + normal * 0.004, b + normal * 0.004, 
				t + normal * 0.004)
		_:
			var rad: = clampf(rise * 0.075, 0.22, 0.32)
			var ring: = PackedVector3Array()
			var dark: = PackedVector3Array()
			for i in 10:
				var ang: = TAU * float(i) / 10.0
				var o: = fb.x * cos(ang) + Vector3.UP * sin(ang)
				ring.append(c + o * (rad + 0.07))
				dark.append(c + o * rad + normal * 0.005)
			kit.poly(trim, ring, normal, mats.sash)
			kit.poly(trim, dark, normal, mats.louvre)
			for y in [-0.45, 0.0, 0.45]:
				var half: = rad * sqrt(maxf(1.0 - y * y, 0.0))
				kit.box(trim, c + Vector3.UP * (y * rad) + normal * 0.02, 
					Vector3(half * 2.0, 0.03, 0.04), fb, mats.paint_light, FACES_NO_BACK)





func _verge_lace(kit: MeshKit, ctx: Dictionary, pc: Pitch, end: float, 
		normal: Vector3, col: Color, d_from: float) -> void :
	var trim: Material = (ctx.mats as Dictionary).trim
	var slope_len: float = ctx.slope_len
	var a: = end * float(ctx.long_span) * 0.5
	var down: = Vector3.UP * -1.0
	var lift: = (pc.normal as Vector3) * -0.1 + normal * 0.07
	var p0: = _pitch_pt(ctx, pc, a, d_from + 0.1) + lift
	var p1: = _pitch_pt(ctx, pc, a, slope_len - 0.06) + lift
	kit.quad(trim, p0, p1, p1 + down * 0.07, p0 + down * 0.07, normal, col)
	var teeth: = maxi(6, int((slope_len - d_from) / 0.24))
	for i in teeth:
		var q0: = p0.lerp(p1, float(i) / float(teeth)) + down * 0.07
		var q1: = p0.lerp(p1, float(i + 1) / float(teeth)) + down * 0.07
		kit.tri(trim, q0, q1, (q0 + q1) * 0.5 + down * 0.11, normal, col)











func _plan_hip(ctx: Dictionary) -> void :
	ctx.hip = false
	ctx.full = false
	ctx.j_clip = 0
	ctx.d_clip = 0.0
	ctx.h_in = 0.0
	ctx.y_clip = float(ctx.rise)
	if church or not bool(_house.get("hip", false)):
		return
	var r: RandomNumberGenerator = ctx.drng
	var bands: int = ctx.bands
	var bays: int = ctx.bays
	var span: float = ctx.long_span
	var bay_w: = span / float(bays)
	var j_clip: = clampi(int(round(float(bands) * r.randf_range(0.28, 0.42))), 1, 
		bands - 2)
	var f: = float(j_clip) / float(bands)
	var h_in: = minf(f * float(ctx.half_short) * r.randf_range(0.92, 1.12), 
		bay_w - minf(0.34, bay_w * 0.3) - 0.35)





	if bool(_house.get("full_hip", false)):
		if int(ctx.get("wing", 0)) != 0:
			return
		var rise_f: float = ctx.rise
		var side_a: = atan2(rise_f, float(ctx.half_short))
		var end_a: = minf(side_a + deg_to_rad(float(_house.get("end_steeper", 3.0))), deg_to_rad(62.0))
		var deep: = minf(rise_f / tan(end_a), span * 0.5 - 1.2)
		if deep >= 1.0:
			ctx.hip = true
			ctx.full = true
			ctx.j_clip = bands
			ctx.d_clip = float(ctx.slope_len)
			ctx.h_in = deep
			ctx.y_clip = 0.0
		return
	if h_in < 0.55 or bays < 3:
		return
	ctx.hip = true
	ctx.j_clip = j_clip
	ctx.d_clip = float(ctx.slope_len) * f
	ctx.h_in = h_in
	ctx.y_clip = float(ctx.rise) * (1.0 - f)







func _hip_half(kit: MeshKit, ctx: Dictionary, pc: Pitch, k: int, 
		end: float) -> PackedVector3Array:
	var mats: Dictionary = ctx.mats
	var skin: Material = mats.skin
	var trim: Material = mats.trim
	var span: float = ctx.long_span
	var slope_len: float = ctx.slope_len
	var h_in: float = ctx.h_in
	var d_clip: float = ctx.d_clip
	var a_end: = end * span * 0.5
	var full: bool = bool(ctx.get("full", false))
	var re: = _pitch_pt(ctx, pc, end * (span * 0.5 - h_in), 0.0)

	var cc: = _pitch_pt(ctx, pc, a_end, _pitch_d(pc, a_end, int(ctx.bands)) if full else d_clip)
	var cm: = pc.ridge_dir * a_end + Vector3.UP * float(ctx.y_clip)
	var nh: = _up_roof_normal(re, cc, cm)
	var back: = nh * - ROOF_SHEET_T
	kit.tri(skin, re, cc, cm, nh)
	kit.tri(skin, re + back, cc + back, cm + back, - nh)
	var mid_e: = (cc + cm) * 0.5
	var out: = mid_e - (re + cc + cm) / 3.0
	out = (out - nh * out.dot(nh)).normalized()
	kit.quad(trim, cc, cm, cm + back, cc + back, out, mats.seam)

	var nmix: = (pc.normal + nh).normalized()
	_beam(kit, skin, VROOF.cap_colour(cc - re) if not _vroof.is_empty() else Color.WHITE, 
		re + nmix * 0.07, cc + nmix * 0.07, nmix, 0.3, 0.065, FACES_NO_BOTTOM)


	if not _own_skin:
		_beam(kit, trim, mats.seam, cm.lerp(cc, 0.5) + nh * 0.088, 
			re.lerp(cc, 0.5) + nh * 0.088, nh, 0.052, 0.052, FACES_SIDES_TOP)
	if full:


		var oe: = pc.ridge_dir * end
		var round_c: = (cc - cm).normalized() * 0.18
		_beam(kit, trim, mats.wood, cc - Vector3.UP * 0.1 + oe * 0.015, 
			cm - Vector3.UP * 0.1 + oe * 0.015, Vector3.UP, 0.055, 0.19)
		_beam(kit, trim, mats.gutter, cc + round_c - Vector3.UP * 0.21 + oe * 0.115, 
			cm - Vector3.UP * 0.21 + oe * 0.115, Vector3.UP, 0.135, 0.115)
	else:
		_beam(kit, trim, (mats.paint_light as Color).darkened(0.12), 
			cc - Vector3.UP * 0.07 + out * 0.02, cm - Vector3.UP * 0.07 + out * 0.02, 
			Vector3.UP, 0.05, 0.14)
	if bool(ctx.winter):
		var r: RandomNumberGenerator = ctx.drng
		var fs: = r.randf_range(0.4, 0.8)
		var across_hip: = (cc + re) * 0.5 - cm
		across_hip = (across_hip - nh * across_hip.dot(nh)).normalized()

		if not _own_skin:
			_snow_slab(kit, mats, cc, cm, cm.lerp(re, fs), cc.lerp(re, fs), nh, 0.11, 
				across_hip)
	if full:

		return PackedVector3Array([re, cc, cm, re - nh * ROOF_BODY_T, cc - nh * ROOF_BODY_T, 
			cm - nh * ROOF_BODY_T])



	var a1: = - span * 0.5 + span * float(k + 1) / float(ctx.bays) if end < 0.0\
	else - span * 0.5 + span * float(k) / float(ctx.bays)
	var pts: = PackedVector3Array()
	for p in [re, _pitch_pt(ctx, pc, a1, 0.0), _pitch_pt(ctx, pc, a1, slope_len), 
			_pitch_pt(ctx, pc, a_end, slope_len), cc]:
		pts.append(p)
		pts.append(p - pc.normal * ROOF_BODY_T)
	pts.append(cm)
	pts.append(cm - nh * ROOF_BODY_T)
	pts.append(re - nh * ROOF_BODY_T)
	pts.append(cc - nh * ROOF_BODY_T)
	return pts










func _plan_dormers(ctx: Dictionary) -> Dictionary:
	var out: = {}
	var kind: int = _house.get("dormer", Dormer.NONE)
	if kind == Dormer.NONE:
		return out
	var r: RandomNumberGenerator = ctx.drng
	var bays: int = ctx.bays
	var span: float = ctx.long_span
	var bay_w: = span / float(bays)
	var slope_len: float = ctx.slope_len
	var g: = float(ctx.rise) / float(ctx.half_short)
	var to_d: = slope_len / float(ctx.half_short)
	var amp: = minf(0.34, bay_w * 0.3)
	var room: = bay_w - 2.0 * (amp + 0.1)
	if room < 0.8 or bays < 4:
		return out
	for side_i in 2:
		var want: = 1
		if kind == Dormer.VENT:
			want = 2 if bays >= 7 and r.randf() < 0.4 else 1
		elif side_i == 0:
			want = 2 if bays >= 6 and r.randf() < 0.55 else 1
		else:
			want = 1 if r.randf() < 0.45 else 0
		var picked: Array[int] = []
		for unused in 12:
			if picked.size() >= want:
				break
			var k: = r.randi_range(1, bays - 2)
			var ok: = true
			for p in picked:
				if absi(p - k) < 2:
					ok = false
			if ok:
				picked.append(k)
		for k in picked:
			var w: float
			var wall_h: float
			var cap: float
			match kind:
				Dormer.VENT:
					w = r.randf_range(0.82, 1.1)
					wall_h = r.randf_range(0.04, 0.12)
					cap = r.randf_range(0.55, 0.78)
				Dormer.GABLE:
					w = r.randf_range(1.12, 1.46)
					wall_h = r.randf_range(0.8, 0.98)
					cap = r.randf_range(0.4, 0.56)
				Dormer.HIP:
					w = r.randf_range(1.18, 1.5)
					wall_h = r.randf_range(0.78, 0.94)
					cap = r.randf_range(0.36, 0.48)
				_:
					w = r.randf_range(1.3, 1.64)
					wall_h = r.randf_range(0.66, 0.82)
					cap = r.randf_range(0.14, 0.24)


			var so: = 0.03 if kind == Dormer.VENT else 0.08
			w = minf(w, room - 2.0 * so)



			var run: = (wall_h / (g - cap) if kind == Dormer.SHED\
			else (wall_h + cap) / g) * to_d
			var d_f: = clampf(slope_len * r.randf_range(0.46, 0.6), 
				0.22 * slope_len + run, 0.7 * slope_len)
			if d_f - run < 0.2 * slope_len:
				var fit: = (d_f - 0.2 * slope_len) / run
				if fit < 0.55:
					continue
				wall_h *= fit
				if kind != Dormer.SHED:
					cap *= fit
				run *= fit
			out[side_i * 64 + k] = {
				"kind": kind, 
				"a_c": - span * 0.5 + bay_w * (float(k) + 0.5) + r.randf_range(-0.06, 0.06), 
				"w": w, 
				"d_f": d_f, 
				"d_back": d_f - run, 
				"wall_h": wall_h, 
				"cap": cap, 
				"so": so, 
				"ov": r.randf_range(0.1, 0.15), 
				"hip": r.randf_range(0.85, 1.05), 


				"snow_l": r.randf_range(0.35, 0.8), 
				"snow_r": r.randf_range(0.35, 0.8), 
				"ice": r.randi_range(0, 3), 
			}
	return out





func _spend_old_dormer_draws(long_span: float) -> void :
	var per_pitch: = 2 if long_span >= 12.5 else 1
	var each: = 7 if _style() == MatchConfig.Style.SNOW else 6
	for unused in 2 * per_pitch * each:
		_rng.randf()















func _dormer(kit: MeshKit, ctx: Dictionary, pc: Pitch, s: Dictionary) -> void :
	var mats: Dictionary = ctx.mats
	var skin: Material = mats.skin
	var trim: Material = mats.trim
	var ridge_dir: Vector3 = ctx.ridge_dir
	var out: Vector3 = (ctx.across_dir as Vector3) * float(pc.side)
	var n: Vector3 = pc.normal
	var g: = float(ctx.rise) / float(ctx.half_short)
	var to_d: = float(ctx.slope_len) / float(ctx.half_short)
	var kind: int = s.kind
	var a_c: float = s.a_c
	var w: float = s.w
	var a_l: = a_c - w * 0.5
	var a_r: = a_c + w * 0.5
	var d_f: float = s.d_f
	var wall_h: float = s.wall_h
	var so: float = s.so
	var ov: float = s.ov
	var paint: Color = mats.paint
	var paint_l: Color = mats.paint_light
	var winter: bool = ctx.winter
	var foot: = _pitch_pt(ctx, pc, a_c, d_f)
	var y_e: = foot.y + wall_h
	var bl: = _pitch_pt(ctx, pc, a_l, d_f)
	var br: = _pitch_pt(ctx, pc, a_r, d_f)
	var tl: = Vector3(bl.x, y_e, bl.z)
	var tr: = Vector3(br.x, y_e, br.z)
	var sink: = Vector3.UP * 0.08


	var on: = func(a: float, y: float) -> Vector3:
		var f: = _pitch_pt(ctx, pc, a, d_f)
		return _pitch_pt(ctx, pc, a, d_f - (y - f.y) / g * to_d)
	var front: = Basis(Vector3.UP.cross(out), Vector3.UP, out)
	var r: RandomNumberGenerator = ctx.drng


	kit.quad(trim, bl - sink, br - sink, tr, tl, out, paint)
	var apron: = PackedVector3Array()
	for q: Vector2 in [Vector2(a_l - so - 0.06, d_f - 0.02), 
			Vector2(a_r + so + 0.06, d_f - 0.02), Vector2(a_r + so + 0.06, d_f + 0.24), 
			Vector2(a_l - so - 0.06, d_f + 0.24)]:
		apron.append(_pitch_pt(ctx, pc, q.x, q.y) + n * 0.014)
	kit.poly(trim, apron, n, mats.gutter)

	if kind == Dormer.SHED:
		var t: float = s.cap
		var y_cf: = y_e - ov * t
		var cl_f: = Vector3(bl.x, y_cf, bl.z) + out * ov - ridge_dir * so
		var cr_f: = Vector3(br.x, y_cf, br.z) + out * ov + ridge_dir * so
		var back_of: = func(a: float) -> Vector3:
			var f: = _pitch_pt(ctx, pc, a, d_f)
			return _pitch_pt(ctx, pc, a, d_f - (y_e - f.y) / (g - t) * to_d)
		var cl_b: Vector3 = back_of.call(a_l - so)
		var cr_b: Vector3 = back_of.call(a_r + so)
		var nc: = _up_roof_normal(cl_f, cr_f, cr_b)
		kit.quad(skin, cl_f, cr_f, cr_b, cl_b, nc)
		_beam(kit, trim, paint_l, cl_f - Vector3.UP * 0.055 + out * 0.004, 
			cr_f - Vector3.UP * 0.055 + out * 0.004, Vector3.UP, 0.035, 0.11)
		kit.tri(skin, tl, bl - sink, back_of.call(a_l), ridge_dir * -1.0)
		kit.tri(skin, tr, br - sink, back_of.call(a_r), ridge_dir)
		var lights: = 2 if w >= 1.4 else 1
		var wh: = clampf(wall_h - 0.3, 0.34, 0.56)
		for li in lights:
			var ca: = a_c + (float(li) - float(lights - 1) * 0.5) * (w / float(lights))
			var ww: = minf(w / float(lights) - 0.3, 0.7)
			var wc: = _pitch_pt(ctx, pc, ca, d_f)
			_dormer_window(kit, ctx, front, 
				Vector3(wc.x, foot.y + 0.18 + wh * 0.5, wc.z), ww, wh)
		if winter:
			var f: = 0.82
			_snow_slab(kit, mats, cl_f, cr_f, cr_f.lerp(cr_b, f), cl_f.lerp(cl_b, f), 
				nc, 0.1, out)
			_dormer_icicles(kit, mats, r, cl_f, cr_f, int(s.ice))
		return

	var cap: float = s.cap
	var y_r: = y_e + cap
	var y_ee: = y_e - minf(so * cap / (w * 0.5), maxf(wall_h - 0.05, 0.0))
	var apex_f: = Vector3(foot.x, y_r, foot.z) + out * ov
	var el_f: = Vector3(bl.x, y_ee, bl.z) + out * ov - ridge_dir * so
	var er_f: = Vector3(br.x, y_ee, br.z) + out * ov + ridge_dir * so
	var rb: Vector3 = on.call(a_c, y_r)
	var ml: Vector3 = on.call(a_l - so, y_ee)
	var mr: Vector3 = on.call(a_r + so, y_ee)
	var apex: = apex_f
	if kind == Dormer.HIP:
		apex = apex_f - out * (cap * float(s.hip))
	var nl: = _up_roof_normal(apex, el_f, ml)
	var nr: = _up_roof_normal(apex, er_f, mr)
	kit.quad(skin, apex, el_f, ml, rb, nl)
	kit.quad(skin, apex, rb, mr, er_f, nr)

	_beam(kit, trim, paint_l, el_f - Vector3.UP * 0.03, ml - Vector3.UP * 0.03, 
		Vector3.UP, 0.03, 0.06)
	_beam(kit, trim, paint_l, er_f - Vector3.UP * 0.03, mr - Vector3.UP * 0.03, 
		Vector3.UP, 0.03, 0.06)

	kit.tri(skin, tl, bl - sink, on.call(a_l, y_e), ridge_dir * -1.0)
	kit.tri(skin, tr, br - sink, on.call(a_r, y_e), ridge_dir)
	var gable_top: = Vector3(foot.x, y_r, foot.z)
	if kind == Dormer.HIP:
		kit.tri(skin, el_f, er_f, apex, _up_roof_normal(el_f, er_f, apex))
	else:
		kit.tri(trim, tl, tr, gable_top, out, paint)

		for e: Vector3 in [el_f, er_f]:
			_beam(kit, trim, paint_l, apex_f - Vector3.UP * 0.05 + out * 0.012, 
				e - Vector3.UP * 0.05 + out * 0.012, Vector3.UP, 0.04, 0.11)
	if kind == Dormer.VENT:
		_dormer_louvre(kit, ctx, front, tl, tr, gable_top)
	else:
		var wh: = clampf(wall_h - 0.3, 0.36, 0.62)
		var ww: = clampf(w - 0.42, 0.48, 0.92)
		_dormer_window(kit, ctx, front, 
			Vector3(foot.x, foot.y + 0.18 + wh * 0.5, foot.z), ww, wh)
	if winter:

		var fl: float = s.snow_l
		var fr: float = s.snow_r
		_snow_slab(kit, mats, el_f, ml, ml.lerp(rb, fl), el_f.lerp(apex, fl), nl, 
			0.065, out)
		_snow_slab(kit, mats, er_f, mr, mr.lerp(rb, fr), er_f.lerp(apex, fr), nr, 
			0.065, out)
		if kind == Dormer.HIP:
			var fh: = minf(fl, fr) * 0.8
			_snow_slab(kit, mats, el_f, er_f, er_f.lerp(apex, fh), el_f.lerp(apex, fh), 
				_up_roof_normal(el_f, er_f, apex), 0.08, out)
			_dormer_icicles(kit, mats, r, el_f, er_f, int(s.ice))
		else:


			var ice: = int(s.ice)
			_dormer_icicles(kit, mats, r, el_f, el_f.lerp(ml, 0.5), (ice + 1) / 2)
			_dormer_icicles(kit, mats, r, er_f, er_f.lerp(mr, 0.5), ice / 2)





func _dormer_window(kit: MeshKit, ctx: Dictionary, fb: Basis, c: Vector3, 
		ww: float, wh: float) -> void :
	var mats: Dictionary = ctx.mats
	var trim: Material = mats.trim
	var x: = fb.x
	var up: = fb.y
	var o: = fb.z
	var sash: Color = mats.sash
	kit.shadow_off()
	var g: = c + o * 0.006
	kit.quad(trim, g - x * (ww * 0.5) - up * (wh * 0.5), g + x * (ww * 0.5) - up * (wh * 0.5), 
		g + x * (ww * 0.5) + up * (wh * 0.5), g - x * (ww * 0.5) + up * (wh * 0.5), o, 
		mats.glass)
	var fw: = 0.06
	var z: = o * 0.025
	for sy in [-1.0, 1.0]:
		kit.box(trim, c + up * (sy * (wh * 0.5 + fw * 0.5)) + z, 
			Vector3(ww + fw * 2.0, fw, 0.05), fb, sash, FACES_NO_BACK)
	for sx in [-1.0, 1.0]:
		kit.box(trim, c + x * (sx * (ww * 0.5 + fw * 0.5)) + z, 
			Vector3(fw, wh, 0.05), fb, sash, FACES_NO_BACK)
	var bar: = 0.032
	var bz: = o * 0.02
	match int(_house.get("sash", 0)):
		0:
			kit.box(trim, c + up * (wh * 0.1) + bz, Vector3(ww, bar, 0.03), fb, sash, 
				FACES_NO_BACK)
			kit.box(trim, c + bz, Vector3(bar, wh, 0.03), fb, sash, FACES_NO_BACK)
		1:
			for sx in [-1.0, 1.0]:
				kit.box(trim, c + x * (sx * ww / 6.0) + bz, Vector3(bar, wh, 0.03), fb, 
					sash, FACES_NO_BACK)
		_:
			kit.box(trim, c + up * (wh * 0.18) + bz, Vector3(ww, bar, 0.03), fb, sash, 
				FACES_NO_BACK)
			kit.box(trim, c - up * (wh * 0.16) + bz, Vector3(bar, wh * 0.68, 0.03), fb, 
				sash, FACES_NO_BACK)
	var sill: = c - up * (wh * 0.5 + fw + 0.018) + o * 0.06
	kit.box(trim, sill, Vector3(ww + fw * 2.0 + 0.08, 0.036, 0.12), fb, 
		sash.darkened(0.15))
	if bool(ctx.winter):
		kit.box(mats.snow_mat, sill + up * 0.034, 
			Vector3(ww + fw * 2.0 + 0.04, 0.034, 0.1), fb, mats.snow)
	kit.shadow_on()




func _dormer_louvre(kit: MeshKit, ctx: Dictionary, fb: Basis, a: Vector3, 
		b: Vector3, top: Vector3) -> void :
	var mats: Dictionary = ctx.mats
	var trim: Material = mats.trim
	var o: = fb.z
	var mid: = (a + b + top) / 3.0
	var ia: = mid + (a - mid) * 0.74 + o * 0.006
	var ib: = mid + (b - mid) * 0.74 + o * 0.006
	var it: = mid + (top - mid) * 0.74 + o * 0.006
	kit.tri(trim, ia, ib, it, o, mats.louvre)
	var slats: = 4
	var tilt: = fb.rotated(fb.x, -0.6)
	var half: = (ib - ia).length() * 0.5
	for i in slats:
		var t: = (float(i) + 0.55) / (float(slats) + 0.4)
		var y: = lerpf(ia.y, it.y, t)
		var w: = half * (1.0 - t) * 2.0 - 0.03
		if w < 0.1:
			continue
		var p: = Vector3(it.x, y, it.z) + o * 0.03
		kit.box(trim, p, Vector3(w, 0.022, 0.11), tilt, mats.paint_light, FACES_NO_BACK)




static func _snow_slab(kit: MeshKit, mats: Dictionary, e0: Vector3, e1: Vector3, 
		u1: Vector3, u0: Vector3, nn: Vector3, depth: float, front: Vector3) -> void :
	var snow: Material = mats.snow_mat
	var white: Color = mats.snow
	var up: = nn * depth
	var lip: = (e0 - u0)
	lip = (lip - nn * lip.dot(nn)).normalized() * 0.035
	var t0: = e0 + up + lip
	var t1: = e1 + up + lip
	kit.quad(snow, t0, t1, u1 + up, u0 + up, nn, white)
	kit.quad(snow, e0, e1, t1, t0, lip.normalized(), white)
	kit.quad(snow, e0, t0, u0 + up, u0, front, white)
	kit.quad(snow, u0, u0 + up, u1 + up, u1, - lip.normalized(), white)



static func _dormer_icicles(kit: MeshKit, mats: Dictionary, r: RandomNumberGenerator, 
		a: Vector3, b: Vector3, count: int) -> void :
	for i in count:
		var p: = a.lerp(b, r.randf_range(0.08, 0.92))
		_icicle(kit, mats.snow_mat, mats.ice, p - Vector3.UP * 0.02, 
			r.randf_range(0.025, 0.045), r.randf_range(0.08, 0.26))





static func _icicle(kit: MeshKit, mat: Material, col: Color, top: Vector3, w: float, 
		h: float) -> void :
	var tip: = top - Vector3.UP * h
	var c: = [top + Vector3(w * 0.58, 0.0, 0.0), top + Vector3( - w * 0.29, 0.0, w * 0.5), 
		top + Vector3( - w * 0.29, 0.0, - w * 0.5)]
	for q in 3:
		var a: Vector3 = c[q]
		var b: Vector3 = c[(q + 1) % 3]
		var out: = ((a + b) * 0.5 - top)
		out.y = 0.0
		kit.tri(mat, a, b, tip, out.normalized(), col)






func _chimney_along(ctx: Dictionary, along: float, across: float) -> float:
	var span: float = ctx.long_span
	var bays: int = ctx.bays
	var bay_w: = span / float(bays)
	var keep: = minf(0.34, bay_w * 0.3) + 0.44
	var long_x: bool = ctx.long_x
	var side_i: = (0 if across > 0.0 else 1) if long_x else (0 if across < 0.0 else 1)
	var d: = absf(across) * float(ctx.slope_len) / float(ctx.half_short)
	var best: = along
	var best_cost: = INF
	for k in bays:
		if bool(ctx.get("hip", false)) and (k == 0 or k == bays - 1):
			continue
		var lo: = - span * 0.5 + bay_w * float(k) + keep
		var hi: = - span * 0.5 + bay_w * float(k + 1) - keep

		if not vhouse.is_empty() and bool(vhouse.get("hall", false)):
			if lo < 1.5 and hi > -1.5:
				if absf(lo) < absf(hi):
					hi = minf(hi, -1.5)
				else:
					lo = maxf(lo, 1.5)

		if bool(ctx.get("full", false)):
			var inw: float = float(ctx.h_in) * maxf(1.0 - d / float(ctx.slope_len), 0.0) + 0.55
			lo = maxf(lo, - span * 0.5 + inw + keep)
			hi = minf(hi, span * 0.5 - inw - keep)
		var cand: = clampf(along, lo, hi) if hi > lo else (lo + hi) * 0.5
		var dm: Dictionary = (ctx.dormers as Dictionary).get(side_i * 64 + k, {})
		if _in_dormer(dm, cand, d, 0.55):
			continue
		var cost: = absf(cand - along)
		if cost < best_cost:
			best_cost = cost
			best = cand
	return best




func _kit_under(ctx: Dictionary, p: Vector3) -> Dictionary:
	if ctx.is_empty() or (ctx.get("kits", []) as Array).is_empty():
		return {}
	var local: = p - (ctx.at as Vector3)
	var span: float = ctx.long_span
	var bays: int = ctx.bays
	var k: = clampi(int(floor((local.dot(ctx.ridge_dir) + span * 0.5)
		/ (span / float(bays)))), 0, bays - 1)
	var side_i: = 0 if local.dot(ctx.across_dir) < 0.0 else 1
	var kits: Array = ctx.kits
	var i: = side_i * bays + k
	return kits[i] if i < kits.size() else {}












func _country_chimney(cp: Vector3, ctx: Dictionary = {}) -> void :
	var mats: Dictionary = _pitch_mats
	var trim: Material = mats.trim
	var snow: Material = mats.snow_mat
	var entry: Dictionary = _kit_under(ctx, cp)
	var kit: MeshKit = entry.kit if not entry.is_empty() else MeshKit.new()
	var p: = cp - ((ctx.at as Vector3) if not entry.is_empty() else Vector3.ZERO)
	var winter: = _style() == MatchConfig.Style.SNOW
	var kind: int = _house.get("chimney", Chimney.BRICK)
	var h: = 1.72
	var body: Color = mats.render if kind == Chimney.RENDERED else mats.brick
	kit.box(trim, p, Vector3(0.78, h, 0.78), Basis.IDENTITY, body)
	var top: = p.y + h * 0.5
	if kind == Chimney.RENDERED:




		var crown: = 0.0 if FaceFix.old else 0.01
		kit.box(trim, Vector3(p.x, top - 0.22 - crown * 0.5, p.z), 
			Vector3(0.8, 0.44 - crown, 0.8), Basis.IDENTITY, mats.brick)
		kit.box(trim, Vector3(p.x, top - 0.52, p.z), Vector3(0.79, 0.16, 0.79), 
			Basis.IDENTITY, (mats.render as Color).darkened(0.35))
	else:
		for k in 7:
			var y: = p.y - h * 0.5 + 0.16 + float(k) * 0.23
			kit.box(trim, Vector3(p.x, y, p.z), Vector3(0.815, 0.028, 0.815), 
				Basis.IDENTITY, mats.mortar)
			var shift: = 0.18 if k % 2 == 0 else -0.18
			kit.box(trim, Vector3(p.x + shift, y + 0.105, p.z + 0.401), 
				Vector3(0.025, 0.18, 0.025), Basis.IDENTITY, mats.mortar)
			kit.box(trim, Vector3(p.x - shift, y + 0.105, p.z - 0.401), 
				Vector3(0.025, 0.18, 0.025), Basis.IDENTITY, mats.mortar)
	kit.box(trim, Vector3(p.x, top + 0.035, p.z), Vector3(0.5, 0.035, 0.5), 
		Basis.IDENTITY, mats.soot)
	for side in [-1.0, 1.0]:
		kit.box(trim, Vector3(p.x + side * 0.335, top + 0.1, p.z), 
			Vector3(0.16, 0.2, 0.82), Basis.IDENTITY, mats.brick)
		kit.box(trim, Vector3(p.x, top + 0.1, p.z + side * 0.335), 
			Vector3(0.5, 0.2, 0.16), Basis.IDENTITY, mats.brick)
		if winter and kind != Chimney.HOODED:
			kit.box(snow, Vector3(p.x + side * 0.335, top + 0.225, p.z), 
				Vector3(0.18, 0.075, 0.86), Basis.IDENTITY, mats.snow)
			kit.box(snow, Vector3(p.x, top + 0.225, p.z + side * 0.335), 
				Vector3(0.54, 0.075, 0.18), Basis.IDENTITY, mats.snow)
	if kind == Chimney.HOODED:

		for sx in [-1.0, 1.0]:
			for sz in [-1.0, 1.0]:
				kit.box(trim, Vector3(p.x + sx * 0.33, top + 0.32, p.z + sz * 0.33), 
					Vector3(0.035, 0.24, 0.035), Basis.IDENTITY, mats.metal)
		var hy: = top + 0.46
		var ridge_a: = Vector3(p.x - 0.52, hy + 0.2, p.z)
		var ridge_b: = Vector3(p.x + 0.52, hy + 0.2, p.z)
		for sz in [-1.0, 1.0]:
			var ea: = Vector3(p.x - 0.52, hy, p.z + sz * 0.56)
			var eb: = Vector3(p.x + 0.52, hy, p.z + sz * 0.56)
			var hn: = _up_roof_normal(ridge_a, ridge_b, ea)
			kit.quad(trim, ridge_a, ridge_b, eb, ea, hn, mats.metal)
			kit.quad(trim, ridge_a, ridge_b, eb, ea, - hn, (mats.metal as Color).darkened(0.3))
			if winter:
				_snow_slab(kit, mats, ea, eb, eb.lerp(ridge_b, 0.85), 
					ea.lerp(ridge_a, 0.85), hn, 0.05, Vector3.LEFT)
	if bool(_house.get("aerial", false)):
		_aerial(kit, mats, Vector3(p.x + 0.43, top - 0.55, p.z + 0.12))
	var top_w: = Vector3(cp.x, top + (cp.y - p.y) + 0.2, cp.z)
	_b.chimneys.append(top_w)
	if not entry.is_empty():
		entry["chimney_top"] = top_w
		return
	var node: MeshInstance3D = _arena.add_mesh(kit.commit(), Transform3D.IDENTITY)

	node.set_meta("chimney_top", top_w)
	_on_section(node, _section_under(Vector2(cp.x, cp.z)))




func _aerial(kit: MeshKit, mats: Dictionary, foot: Vector3) -> void :
	var trim: Material = mats.trim
	var col: Color = mats.metal
	var r: = RandomNumberGenerator.new()
	r.seed = hash([_country_detail_seed, 44577])
	var mast_h: = r.randf_range(2.2, 3.1)
	var head: = foot + Vector3.UP * mast_h
	_beam(kit, trim, col, foot, head, Vector3.RIGHT, 0.035, 0.035)
	for y in [0.2, 0.55]:
		kit.box(trim, foot + Vector3.UP * y + Vector3(-0.03, 0.0, 0.0), 
			Vector3(0.09, 0.04, 0.12), Basis.IDENTITY, col)
	var yaw: = r.randf_range(0.0, TAU)
	var along: = Vector3(cos(yaw), 0.0, sin(yaw))
	var cross: = Vector3( - along.z, 0.0, along.x)
	var boom: = r.randf_range(0.9, 1.35)
	var b0: = head - Vector3.UP * 0.08 - along * (boom * 0.35)
	var b1: = b0 + along * boom
	_beam(kit, trim, col, b0, b1, Vector3.UP, 0.025, 0.025)
	var elements: = r.randi_range(5, 8)
	for i in elements:
		var t: = float(i) / float(elements - 1)
		var half: = lerpf(0.36, 0.2, t)
		var at: = b0.lerp(b1, t)
		_beam(kit, trim, col, at - cross * half, at + cross * half, Vector3.UP, 
			0.014, 0.014)




func _section_under(p: Vector2) -> Node:
	for i in range(_b.roof_sections.size() - 1, -1, -1):
		var sec = _b.roof_sections[i]
		if sec != null and is_instance_valid(sec)\
		and (sec.get_meta("roof_foot", Rect2()) as Rect2).has_point(p):
			return sec
	return null








func _on_section(node: Node3D, sec: Node) -> void :
	if sec != null:
		node.set_meta("rests_on", sec)
	if not _b.parts.has(node):
		_b.parts.append(node)
	_b.roof_parts.append(node)


static func _up_roof_normal(a: Vector3, b: Vector3, c: Vector3) -> Vector3:
	var n: = (b - a).cross(c - a).normalized()
	return - n if n.y < 0.0 else n





func _church_tower(r: Rect2, wall_h: float, roof_mat: Material) -> void :
	var c: = r.get_center()
	var front2: = Vector2.ZERO
	match _front:
		0: front2 = Vector2(0.0, -1.0)
		1: front2 = Vector2(0.0, 1.0)
		2: front2 = Vector2(-1.0, 0.0)
		3: front2 = Vector2(1.0, 0.0)


	var inset: = minf(r.size.x, r.size.y) * 0.16
	var p2: = c - front2 * inset



	var long_x: = r.size.x >= r.size.y
	var footprint: = _church_roof_footprint
	if footprint == Vector2.ZERO:
		footprint = r.size + Vector2(1.15, 1.15)
	var roof_rise: = _church_roof_rise
	if roof_rise <= 0.0:
		roof_rise = clampf(minf(r.size.x, r.size.y) * 0.55, 2.8, 6.4)
	var half_short: = (footprint.y if long_x else footprint.x) * 0.5
	var across_centre: = absf(p2.y - c.y) if long_x else absf(p2.x - c.x)
	var across_low: = minf(half_short, across_centre + 3.15 * 0.5)
	var low_surface: = wall_h + 0.06 + roof_rise * (1.0 - across_low / half_short)
	var tower_bottom: = low_surface - 0.24
	var tower_h: = 3.65
	var tower_col: = Color(0.72, 0.73, 0.72)
	if _style() == MatchConfig.Style.SNOW:
		tower_col = Color(0.76, 0.79, 0.84)
	elif _style() == MatchConfig.Style.DESERT:
		tower_col = Color(0.66, 0.59, 0.47)
	var tower: = _decor(Vector3(p2.x, tower_bottom + tower_h * 0.5, p2.y), 
		Vector3(3.15, tower_h, 3.15), _fade_mat(tower_col))


	var nave: = _section_under(p2)
	_on_section(tower, nave)




	var dark: = _fade_mat(Color(0.075, 0.08, 0.086))
	var tower_trim: = _fade_mat(Color(tower_col).darkened(0.16))
	var louvre_wood: = _fade_mat(COUNTRY_TIMBER)
	var tower_detail: = MeshKit.new()
	for y in [tower_bottom + 0.3, tower_bottom + tower_h - 0.2]:
		tower_detail.box(tower_trim, Vector3(p2.x, y, p2.y), 
			Vector3(3.34, 0.18, 3.34))
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			tower_detail.box(tower_trim, 
				Vector3(p2.x + sx * 1.49, tower_bottom + tower_h * 0.51, 
					p2.y + sz * 1.49), Vector3(0.18, tower_h * 0.78, 0.18))
	var wy: = tower_bottom + tower_h * 0.58
	for d in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var wp: = Vector3(p2.x + d.x * 1.59, wy, p2.y + d.y * 1.59)
		var ws: = Vector3(0.08, 0.92, 0.72) if d.x != 0.0\
		else Vector3(0.72, 0.92, 0.08)
		tower_detail.box(dark, wp, ws)
		var n: = Vector3(d.x, 0, d.y)
		var t: = Vector3( - n.z, 0, n.x)
		for side in [-1.0, 1.0]:
			var jamb: Vector3 = wp + t * (side * 0.41) + n * 0.045
			var js: = Vector3(0.1, 1.08, 0.11) if d.y != 0.0\
			else Vector3(0.11, 1.08, 0.1)
			tower_detail.box(louvre_wood, jamb, js)
		for edge in [-1.0, 1.0]:
			var head: Vector3 = wp + Vector3.UP * (edge * 0.51) + n * 0.045
			var hs: = Vector3(0.92, 0.1, 0.11) if d.y != 0.0\
			else Vector3(0.11, 0.1, 0.92)
			tower_detail.box(louvre_wood, head, hs)
		for k in 4:
			var slat: = wp + Vector3.UP * (-0.31 + float(k) * 0.21) + n * 0.075
			var ss: = Vector3(0.68, 0.065, 0.1) if d.y != 0.0\
			else Vector3(0.1, 0.065, 0.68)
			tower_detail.box(louvre_wood, slat, ss)
	var tower_detail_node: MeshInstance3D = _arena.add_mesh(
		tower_detail.commit(), Transform3D.IDENTITY)
	_on_section(tower_detail_node, nave)

	var dome_profile: = PackedVector2Array([
		Vector2(0.0, 0.0), Vector2(1.18, 0.0), Vector2(1.34, 0.38), 
		Vector2(1.12, 0.92), Vector2(0.67, 1.48), Vector2(0.2, 1.92), 
		Vector2(0.0, 2.18), 
	])
	var dome: MeshInstance3D = _arena.add_mesh(ShapedMesh.revolve(dome_profile, 24), 
		Transform3D(Basis.IDENTITY, 
			Vector3(p2.x, tower_bottom + tower_h, p2.y)))
	dome.material_override = roof_mat
	_on_section(dome, nave)
	if _style() == MatchConfig.Style.SNOW:



		var snow_profile: = PackedVector2Array()
		for point: Vector2 in dome_profile:
			snow_profile.append(point * 1.018)
		var dome_snow: MeshInstance3D = _arena.add_mesh(
			ShapedMesh.revolve(snow_profile, 24), 
			Transform3D(Basis.IDENTITY, 
				Vector3(p2.x, tower_bottom + tower_h, p2.y)))
		dome_snow.material_override = _fade_mat(SNOW_ROOF)
		_on_section(dome_snow, nave)





	_church_roof_ladder(c, p2, wall_h, footprint, roof_rise, long_x)


	var long_span: float = footprint.x if long_x else footprint.y
	var short_span: float = footprint.y if long_x else footprint.x
	var ridge_dir: = Vector3.RIGHT if long_x else Vector3.FORWARD
	var across_dir: = Vector3.FORWARD if long_x else Vector3.RIGHT
	var tower_along: = (p2.x - c.x) if long_x else (p2.y - c.y)
	var chimney_along: = (-0.3 if tower_along >= 0.0 else 0.3) * long_span
	var chimney_across: = (0.18 if (_country_detail_seed & 1) == 0 else -0.18)\
	* short_span
	var chimney_surface: = wall_h + 0.06 + roof_rise * \
	(1.0 - absf(chimney_across) / (short_span * 0.5))
	var church_cp: = Vector3(c.x, chimney_surface + 0.92, c.y)\
	+ ridge_dir * chimney_along + across_dir * chimney_across
	_country_chimney(church_cp)




func _church_roof_ladder(c: Vector2, p2: Vector2, wall_h: float, 
		footprint: Vector2, roof_rise: float, long_x: bool) -> void :
	var half_short: float = (footprint.y if long_x else footprint.x) * 0.5
	var slope_len: = Vector2(half_short, roof_rise).length()
	var ridge: = Vector3(c.x, wall_h + 0.06 + roof_rise, c.y)
	var ridge_dir: = Vector3.RIGHT if long_x else Vector3.FORWARD
	var across_offset: = (p2.y - c.y) if long_x else (p2.x - c.x)
	var side: = signf(across_offset)
	if absf(side) < 0.5:
		side = 1.0 if (_country_detail_seed & 2) == 0 else -1.0
	var slope: = (Vector3(0, - roof_rise, side * half_short) if long_x\
	else Vector3(side * half_short, - roof_rise, 0)).normalized()
	var normal: = (Vector3(0, half_short, side * roof_rise) if long_x\
	else Vector3(side * roof_rise, half_short, 0)).normalized()
	var sheet_x: = normal.cross(slope).normalized()
	var basis: = Basis(sheet_x, normal, slope)
	var along: = (p2.x - c.x) if long_x else (p2.y - c.y)
	var start: = clampf(absf(across_offset) / half_short * slope_len + 1.05, 
		slope_len * 0.2, slope_len * 0.48)
	var finish: = slope_len * 0.88
	var length: = finish - start
	if length < 1.2:
		return
	var mid: = ridge + ridge_dir * along + slope * (start + length * 0.5)\
	+ normal * 0.13
	var kit: = MeshKit.new()
	var wood: = _fade_mat(COUNTRY_TIMBER_LIGHT)
	for rail in [-1.0, 1.0]:
		kit.box(wood, mid + ridge_dir * (rail * 0.34), 
			Vector3(0.075, 0.075, length), basis)
	var rungs: = maxi(7, int(floor(length / 0.42)))
	for k in rungs + 1:
		var down: = start + length * float(k) / float(rungs)
		var rp: = ridge + ridge_dir * along + slope * down + normal * 0.16
		kit.box(wood, rp, Vector3(0.78, 0.07, 0.095), basis)
	var node: MeshInstance3D = _arena.add_mesh(kit.commit(), Transform3D.IDENTITY)
	_on_section(node, _section_under(Vector2(mid.x, mid.z)))
















func _flat_roof(r: Rect2, wall_h: float, m: Material, wing: int) -> void :
	var c: = Vector3(r.position.x + r.size.x * 0.5, 0.0, r.position.y + r.size.y * 0.5)



	var y: = wall_h + 0.17 + 0.004 * float(wing + 1)
	var slab: = Vector2(r.size.x + 0.5, r.size.y + 0.5)
	if maxf(slab.x, slab.y) >= 10.5:
		_sectioned_flat_roof(Vector3(c.x, y, c.z), slab, m, _rng.randi())
	else:
		_take_roof(_roof_piece(Vector3(c.x, y, c.z), 
			Vector3(slab.x, 0.34, slab.y), m))

	var deck: = y + 0.17
	var trim: Material = _fade_mat(_pal["roof_trim"])
	var cap_mat: Material = _fade_mat(COL_WALL.lightened(0.05))




	var village: = _is_villages() and _style() == MatchConfig.Style.DESERT
	if village:
		trim = plaster_material(_wall_finish.darkened(0.05), _style())
		cap_mat = plaster_material(_wall_finish.lightened(0.07), _style())



	elif not old_parapet and look.has("walls") and _arena.skin != null and _mat_country_wall != null:
		village = true
		trim = _mat_country_wall
		cap_mat = plaster_material(_wall_finish.lightened(0.07), _style())

	var blocked: Array[Rect2] = []

	_roof_parapet(r, c, deck, trim, cap_mat, village)
	_head_house(r, c, deck, trim, m, blocked)
	_fallen_section(r, deck, trim, blocked)

	var props: = BuildingProps.new()

	var dressing: = props.dress_roof(_arena, r, deck, _rng.randi(), blocked, not _is_city())
	_b.roof_parts.append_array(dressing["parts"])
	_b.parts.append_array(dressing["parts"])
	_wing_drops[wing] = dressing["drops"]







func _sectioned_flat_roof(at: Vector3, size: Vector2, mat: Material, 
		salt: int) -> void :
	var long_x: bool = size.x >= size.y
	var length: float = size.x if long_x else size.y
	var width: float = size.y if long_x else size.x
	var bays: = maxi(2, int(ceil(length / BuildingFrame.ROOF_BAY)))
	var bay_len: = length / float(bays)
	var pieces: Array = []
	for bay in bays:
		var mesh: = _roof_bay_mesh(size, 0.34, long_x, bay, bays, salt)
		var mi: = _roof_mesh(mesh, Transform3D(Basis.IDENTITY, at), mat)
		mi.set_meta("roof_section", true)
		mi.set_meta("roof_slab", true)
		mi.set_meta("roof_visible", true)



		var along: = - length * 0.5 + bay_len * (float(bay) + 0.5)
		var off: = Vector3(along, 0.0, 0.0) if long_x else Vector3(0.0, 0.0, along)
		var box: = Vector3(bay_len, 0.34, width) if long_x\
		else Vector3(width, 0.34, bay_len)
		mi.set_meta("roof_body", _arena.add_roof_body(
			Transform3D(Basis.IDENTITY, at + off), box))
		var twin: MeshInstance3D = null
		if not _b.shadow_roofs.is_empty():
			var shade: MeshInstance3D = _b.shadow_roofs[-1]
			shade.set_meta("roof_section", true)
			shade.set_meta("roof_slab", true)
			twin = shade
		pieces.append([mi, twin])
		_take_roof(mi)
	_merge_roof(at, pieces)






func _merge_roof(at: Vector3, pairs: Array) -> void :
	if not merged_house_kit or pairs.size() < 2:
		return
	var m: = RoofMerge.new()
	m.setup(_arena, _b, at, _pitch_shadow_material())
	for pr in pairs:
		m.add(pr[0], pr[1])
	m.build()










class FrameKit extends MeshKit:
	var ink: Material

	func _init(m: Material) -> void :
		ink = m

	func box(mat: Material, at: Vector3, size: Vector3, 
			basis: = Basis.IDENTITY, col: = Color.WHITE, faces: = 63) -> void :
		var c: = col
		if mat is StandardMaterial3D:
			c = (mat as StandardMaterial3D).albedo_color
		super.box(ink, at, size, basis, c, faces)


















func _roof_parapet(r: Rect2, c: Vector3, deck: float, trim: Material, 
		cap_mat: Material, village: = false) -> void :
	var ph: = _rng.randf_range(0.62, 0.92)
	var thick: = 0.44

	var lip: = 0.06 if village else 0.18
	var lip_h: = 0.07 if village else 0.12
	for axis in 2:
		for s in [-1.0, 1.0]:
			var length: float = r.size.x if axis == 0 else r.size.y
			var runs: = maxi(2, int(length / 3.4))



			var out: float = (r.size.y if axis == 0 else r.size.x) * 0.5\
			+ 0.25 - thick * 0.5
			for k in runs:



				if _rng.randf() < 0.12:
					continue
				var t: = (float(k) + 0.5) / float(runs) - 0.5
				var seg: float = length / float(runs) - 0.1
				var h: = ph * _rng.randf_range(0.94, 1.08)
				var pos: Vector3
				var size: Vector3
				var cap: Vector3
				if axis == 0:
					pos = Vector3(c.x + t * length, deck + h * 0.5, c.z + s * out)
					size = Vector3(seg, h, thick)
					cap = Vector3(seg, lip_h, thick + lip)
				else:
					pos = Vector3(c.x + s * out, deck + h * 0.5, c.z + t * length)
					size = Vector3(thick, h, seg)
					cap = Vector3(thick + lip, lip_h, seg)
				var run_mi: = _decor(pos, size, trim)
				_b.roof_parts.append(run_mi)



				var laid: = village and _para_piece(run_mi, axis == 0, 
					Vector3(seg, h, thick), trim)




				if not laid:
					_b.roof_parts.append(_decor(
						pos + Vector3(0, h * 0.5 + lip_h * 0.5, 0), cap, cap_mat))

				if _rng.randf() < 0.24:
					var dir: = Vector3(0, 0, s) if axis == 0 else Vector3(s, 0, 0)
					_b.roof_parts.append(_decor(
						pos + dir * (thick * 0.5 + 0.16)\
						- Vector3(0, h * 0.5 - 0.14, 0), 
						Vector3(0.3, 0.14, 0.3), cap_mat))


	if village and _rng.randf() < 0.75:
		return
	for sx in [-1.0, 1.0]:
		for sz in [-1.0, 1.0]:
			var pier: = Vector3(c.x + sx * (r.size.x * 0.5 - 0.16), deck, 
				c.z + sz * (r.size.y * 0.5 - 0.16))
			var hh: = ph * _rng.randf_range(1.45, 1.85)
			var pier_mi: = _decor(pier + Vector3(0, hh * 0.5, 0), Vector3(0.92, hh, 0.92), trim)
			_b.roof_parts.append(pier_mi)

			if village and _para_piece(pier_mi, true, Vector3(0.92, hh, 0.92), trim):
				continue
			_b.roof_parts.append(_decor(
				pier + Vector3(0, hh + 0.06, 0), Vector3(1.1, 0.13, 1.1), cap_mat))





func _head_house(r: Rect2, c: Vector3, deck: float, trim: Material, 
		cap_mat: Material, blocked: Array[Rect2]) -> void :


	if r.size.x <= 12.0 or r.size.y <= 10.0 or _rng.randf() < 0.32:
		return
	var hs: = Vector3(_rng.randf_range(3.0, 4.6), _rng.randf_range(1.9, 2.8), 
		_rng.randf_range(2.6, 3.8))
	var hp: = Vector3(c.x + _rng.randf_range(-1.0, 1.0) * (r.size.x * 0.2), 
		deck + hs.y * 0.5, 
		c.z + _rng.randf_range(-1.0, 1.0) * (r.size.y * 0.2))
	_b.roof_parts.append(_decor(hp, hs, trim))
	_b.roof_parts.append(_decor(
		hp + Vector3(0, hs.y * 0.5 + 0.09, 0), 
		Vector3(hs.x + 0.4, 0.18, hs.z + 0.4), cap_mat))


	var face: float = 1.0 if _rng.randf() < 0.5 else -1.0
	_b.roof_parts.append(_decor(
		hp + Vector3(0, - hs.y * 0.5 + 0.95, face * (hs.z * 0.5 + 0.03)), 
		Vector3(1.05, 1.9, 0.08), _fade_mat(_pal["roof_seam"])))
	_b.roof_parts.append(_decor(
		hp + Vector3(0, - hs.y * 0.5 + 2.0, face * (hs.z * 0.5 + 0.07)), 
		Vector3(1.35, 0.2, 0.16), cap_mat))
	blocked.append(Rect2(hp.x - hs.x * 0.5 - 0.9, hp.z - hs.z * 0.5 - 0.9, 
		hs.x + 1.8, hs.z + 1.8))







func _fallen_section(r: Rect2, deck: float, trim: Material, 
		blocked: Array[Rect2]) -> void :




	var village: = (_is_villages() and _style() == MatchConfig.Style.DESERT)\
	or ( not BuildingProps.old_roof_clutter and not _is_city())
	if _rng.randf() >= (0.15 if village else 0.55):
		return
	var hw: = _rng.randf_range(2.0, 4.0)
	var hd: = _rng.randf_range(1.8, 3.4)
	var hc: = Vector3(
		_rng.randf_range(r.position.x + hw, r.position.x + r.size.x - hw), 
		deck + 0.03, 
		_rng.randf_range(r.position.y + hd, r.position.y + r.size.y - hd))
	_b.roof_parts.append(_decor(hc, Vector3(hw, 0.06, hd), 



		_fade_mat(Color(_pal["floor"]).darkened(0.68))))
	if village:
		for k in _rng.randi_range(2, 3):
			var t2: = _rng.randf_range(-0.4, 0.4)
			_b.roof_parts.append(_decor(
				hc + Vector3(_rng.randf_range(-0.2, 0.2), 0.08, t2 * hd), 
				Vector3(hw * _rng.randf_range(0.8, 1.05), 0.12, 0.13), 
				_mat_country_wood, Basis(Vector3.UP, _rng.randf_range(-0.35, 0.35))))
	else:
		for k in 3:
			var t2: = (float(k) + 0.5) / 3.0 - 0.5
			_b.roof_parts.append(_decor(
				hc + Vector3(0, 0.06, t2 * hd), Vector3(hw, 0.11, 0.16), trim))
	blocked.append(Rect2(hc.x - hw * 0.5 - 0.4, hc.z - hd * 0.5 - 0.4, 
		hw + 0.8, hd + 0.8))










func _dress_exterior() -> void :
	var openings: = PackedVector3Array()
	for o in _b.doors:
		openings.append(o.pos)
	for o in _b.windows:
		openings.append(o.pos)
	var props: = BuildingProps.new()





	for i in _b.wings.size():
		var h: float = _b.wing_h[i]
		var eaves: float = (FLOOR2 + UPPER_H + 0.3) if (i == _upper_wing
			and _b.has_upper) else (h + 0.34)
		var drops: Array = _wing_drops[i] if i < _wing_drops.size() else []
		if _is_city():
			_b.parts.append_array(props.dress_facade(_arena, _b.wings[i], h, eaves, 
				openings, _rng.randi(), drops, _mat_cover))
		elif barn:

			if i == 0:
				BARN.dress_outside(self)
		elif i == 0:


			props.keep_off.assign(_b.wings.slice(1))
			_b.parts.append_array(props.dress_country_facade(_arena, _b.wings[i], 
				openings, _rng.randi()))
			if slice_ok:
				await CampaignBuild.point(&"house_facade")
		_facade_rows(i, h)
		if slice_ok:
			await CampaignBuild.point(&"house_facade")
	_opening_frames()
	if slice_ok:
		await CampaignBuild.point(&"house_frames")
















func _opening_frames() -> void :
	_b.frame_seed = hash(Vector2i(int(_b.centre.x * 16.0), int(_b.centre.z * 16.0)))



	_b.frame_mats = [_fade_mat(_pal["frame"]), _fade_mat(_pal["sill"]), 
		_fade_mat(COL_GLAZING), _fade_mat(_house.get("paint", COUNTRY_TIMBER)), 
		_fade_mat(_house.get("paint_light", COUNTRY_TIMBER_LIGHT)), 
		_fade_mat(COUNTRY_FOLK_RED), _fade_mat(COUNTRY_FOLK_GREEN)]

	if barn:
		var bd: ShaderMaterial = BARN.wood(_style(), str(barn_look.door), barn_look)
		bd.set_shader_parameter("board_foot", -1.0)
		_b.frame_mats = [bd, BARN.timber(_style(), barn_look), BARN.iron()]
	rebuild_frames(_arena, _b, _style())














static func blown(arena: Node, o: Opening) -> bool:
	var boxes: Array = arena.boxes
	var want: float = o.width() * 0.7
	for id in [o.sill_id, o.head_id]:
		if id < 0 or id >= boxes.size():
			continue
		var b: Dictionary = boxes[id]
		if b.get("dead", false):
			return true


		var sz: Vector3 = b["size"]
		if maxf(sz.x, sz.z) < want:
			return true
	return false

















static func rebuild_frames(arena: Node, b: Building, style: int) -> void :
	if b.frame_mats.size() < 3:
		return

	FRAME_KEEP.note(arena, b)
	if b.frame_node != null and is_instance_valid(b.frame_node):
		b.parts.erase(b.frame_node)
		b.frame_node.queue_free()
	b.frame_node = null


	var vkit: bool = b.is_vhouse and VHOUSE_KIT.ready()
	if vkit:
		VHOUSE_KIT.refresh(arena, b, VHOUSE_KIT.paints_of(b))
	if b.fallen:
		return

	if b.is_barn:
		BARN.frames(arena, b, style)
		return
	var kit: MeshKit = FrameKit.new(vertex_material(0.94)) if merged_house_kit\
	else MeshKit.new()
	var r: = RandomNumberGenerator.new()




	r.seed = b.frame_seed
	var country: = b.roof_finish >= 0
	var timber: Material = b.frame_mats[3] if b.frame_mats.size() > 3\
	else b.frame_mats[0]
	var timber_light: Material = b.frame_mats[4] if b.frame_mats.size() > 4\
	else b.frame_mats[1]
	var folk_red: Material = b.frame_mats[5] if b.frame_mats.size() > 5\
	else b.frame_mats[0]
	var folk_green: Material = b.frame_mats[6] if b.frame_mats.size() > 6\
	else b.frame_mats[0]
	for o in b.windows:




		var roll: = r.randf()
		var nudge: = r.randf_range(-0.06, 0.06)
		var detail_roll: = r.randf()
		if blown(arena, o) or vkit:
			continue
		_frame_window(kit, o, b.frame_mats[0], b.frame_mats[1], 
			b.frame_mats[2], roll, nudge, country, detail_roll, 
			timber, timber_light, folk_red, folk_green)
	for o in b.doors:
		var porch_roll: = r.randf()
		if blown(arena, o) or (vkit and not VHOUSE_KIT.modules_for(b, o).is_empty()):
			continue


		_frame_door(kit, o, timber_light if b.is_vhouse and VHOUSE.thin_on else b.frame_mats[0], country, b.is_church, 
			porch_roll, timber, timber_light)

	if b.is_vhouse:
		VHOUSE.frames(kit, arena, b, b.frame_mats)
	if kit.is_empty():
		return
	var node: Node = arena.add_mesh(kit.commit(), Transform3D.IDENTITY)




	SnowCap.apply(node, style == MatchConfig.Style.SNOW)
	b.frame_node = node
	b.parts.append(node)





static func _frame_box(kit: MeshKit, o: Opening, t: Vector3, n: Vector3, 
		du: float, dv: float, dw: float, su: float, sv: float, sw: float, 
		m: Material) -> void :
	kit.box(m, o.mid() + t * du + Vector3.UP * dv + n * dw, 
		Vector3(absf(t.x) * su + absf(n.x) * sw, sv, 
			absf(t.z) * su + absf(n.z) * sw))



static func _frame_window(kit: MeshKit, o: Opening, frame_m: Material, 
		sill_m: Material, glaze_m: Material, roll: float, nudge: float, 
		country: bool, detail_roll: float, timber_m: Material, 
		timber_light_m: Material, folk_red: Material, folk_green: Material) -> void :
	var n: Vector3 = o.normal
	if n.length_squared() < 0.5:
		return
	n = n.normalized()
	var t: = Vector3( - n.z, 0.0, n.x)
	var wt: = o.wall_t()
	var head: = SILL_H + WINDOW_H

	var ww: = o.width()
	var uh: = ww * 0.5



	var thru: = o.wall_t() + FRAME_PROUD * 2.0






	var jamb_lo: = SILL_H - SILL_T if FaceFix.old else SILL_H + frame_inset
	var jamb_hi: = head + LINTEL_H if FaceFix.old else head
	var jamb_mid: = (jamb_lo + jamb_hi) * 0.5
	for side in [-1.0, 1.0]:
		_frame_box(kit, o, t, n, side * (uh + (FRAME_W - frame_inset) * 0.5), jamb_mid, 
			0.0, FRAME_W + frame_inset, jamb_hi - jamb_lo, thru, frame_m)



	_frame_box(kit, o, t, n, 0.0, head + LINTEL_H * 0.5, 0.0, 
		ww + FRAME_W * 2.0, LINTEL_H, thru, frame_m)











	_frame_box(kit, o, t, n, 0.0, SILL_H + (frame_inset - SILL_T) * 0.5, SILL_PROJ * 0.5, 
		ww + (FRAME_W + SILL_OVER) * 2.0, SILL_T + frame_inset, thru + SILL_PROJ, 
		sill_m)







	var rw: = ww - REVEAL_T * 2.0
	_frame_box(kit, o, t, n, 0.0, head - REVEAL_T * 0.5, - REVEAL_SET, 
		ww, REVEAL_T, REVEAL_T, glaze_m)
	var under: = 0.0 if FaceFix.old else REVEAL_T
	for side in [-1.0, 1.0]:
		_frame_box(kit, o, t, n, side * (uh - REVEAL_T * 0.5), 
			(SILL_H + head - under) * 0.5, - REVEAL_SET, 
			REVEAL_T, WINDOW_H - under, REVEAL_T, glaze_m)


	if roll < GLAZE_RATE:
		var gh: = WINDOW_H * GLAZE_KEEP
		_frame_box(kit, o, t, n, 0.0, head - gh * 0.5, wt * 0.25, 
			rw, gh, 0.04, glaze_m)
		if country:



			_frame_box(kit, o, t, n, 0.0, head - gh * 0.5, wt * 0.31, 
				0.055, gh, 0.065, timber_light_m)


			_frame_box(kit, o, t, n, 0.0, head - gh * 0.52, wt * 0.31, 
				rw, 0.055, 0.065 if FaceFix.old else 0.061, timber_light_m)
	elif roll < GLAZE_RATE + BOARD_RATE:


		for k in 3:
			var y: = lerpf(SILL_H + 0.24, head - 0.24, float(k) / 2.0)
			_frame_box(kit, o, t, n, nudge, y, wt * 0.5 - 0.02, 
				ww + 0.12, 0.16, 0.05, frame_m)

	if not country:
		return


	var shutter_w: = 0.38
	var shutter_h: = WINDOW_H * 0.78
	var shutter_y: = SILL_H + WINDOW_H * 0.52
	var keep_left: = detail_roll > 0.08
	var keep_right: = detail_roll < 0.92
	for side in [-1.0, 1.0]:
		if (side < 0.0 and not keep_left) or (side > 0.0 and not keep_right):
			continue
		var su: float = side * (uh + FRAME_W + shutter_w * 0.5 + 0.055)
		_frame_box(kit, o, t, n, su, shutter_y, wt * 0.5 + 0.1, 
			shutter_w, shutter_h, 0.085, timber_m)
		for brace in [-0.27, 0.27]:
			_frame_box(kit, o, t, n, su, shutter_y + brace * shutter_h, 
				wt * 0.5 + 0.15, shutter_w + 0.055, 0.065, 0.045, 
				timber_light_m)


	if detail_roll < 0.56:
		_frame_box(kit, o, t, n, 0.0, SILL_H - 0.22, wt * 0.5 + 0.22, 
			ww * 0.78, 0.26, 0.32, timber_m)


	if detail_roll > 0.22 and detail_roll < 0.72:
		for side in [-1.0, 1.0]:
			for k in 3:
				var motif_m: Material = folk_red if (k + (0 if side < 0.0 else 1)) % 2 == 0\
				else folk_green
				_frame_box(kit, o, t, n, 
					side * (uh + FRAME_W + shutter_w + 0.13), 
					SILL_H + 0.18 + float(k) * 0.27, wt * 0.5 + 0.075, 
					0.095, 0.15, 0.035, motif_m)





static func _frame_door(kit: MeshKit, o: Opening, frame_m: Material, 
		country: bool, is_church: bool, porch_roll: float, timber_m: Material, 
		timber_light_m: Material) -> void :
	var n: Vector3 = o.normal
	if n.length_squared() < 0.5:
		return
	n = n.normalized()
	var t: = Vector3( - n.z, 0.0, n.x)
	var head: float = maxf(o.wall_h - LINTEL, 1.9)

	var dw: = o.width()
	var uh: = dw * 0.5
	var thru: = o.wall_t() + FRAME_PROUD * 2.0

	for side in [-1.0, 1.0]:
		_frame_box(kit, o, t, n, side * (uh + (FRAME_W - frame_inset) * 0.5), head * 0.5, 
			0.0, FRAME_W + frame_inset, head, thru, frame_m)
	_frame_box(kit, o, t, n, 0.0, head + LINTEL_H * 0.5, 0.0, 
		dw + FRAME_W * 2.0, LINTEL_H, thru, frame_m)
	if not country:
		return



	var porch_w: = dw + (1.05 if is_church else 0.72)
	var porch_d: = 1.05 if is_church else 0.72
	var wall_out: = o.wall_t() * 0.5
	_frame_box(kit, o, t, n, 0.0, head + 0.31, wall_out + porch_d * 0.45, 
		porch_w, 0.14, porch_d, timber_m)




	for k in 3:
		var depth: = 0.34 + float(k) * 0.24
		var back: = 0.0 if FaceFix.old else 0.002 * float(k)
		_frame_box(kit, o, t, n, 0.0, 0.055 + float(k) * 0.075, 
			wall_out + (depth - back) * 0.5, dw + 0.42 + float(k) * 0.18, 
			0.11 + float(k) * 0.04, depth + back, timber_light_m)
	if porch_roll < (0.82 if is_church else 0.52):
		for side in [-1.0, 1.0]:
			_frame_box(kit, o, t, n, side * (porch_w * 0.5 - 0.12), 
				head * 0.49, wall_out + porch_d * 0.82, 
				0.12, head * 0.98, 0.12, timber_m)



			for j in 2:
				_frame_box(kit, o, t, n, 
					side * (porch_w * 0.5 - 0.12 - float(j) * 0.1), 
					head + 0.02 - float(j) * 0.13, 
					wall_out + porch_d * (0.72 - float(j) * 0.16), 
					0.13, 0.12, 0.28, timber_light_m)






















func _facade_rows(wing: int, h: float) -> void :
	if h < WALL_H + STOREY_PITCH * 0.7:
		return
	var r: Rect2 = _b.wings[wing]
	var rows: = int(floor((h - WALL_H) / STOREY_PITCH))
	if rows < 1:
		return
	var mat: = _fade_mat(COL_GLAZING)




	var kit: = MeshKit.new()
	for face in 4:
		var along_x: bool = face < 2
		var run: float = r.size.x if along_x else r.size.y
		var n: = maxi(1, int(run / 3.2))
		for k in n:
			var t: = (float(k) + 0.5) / float(n)
			var u: float = (r.position.x if along_x else r.position.y) + run * t
			for row in rows:
				var y: float = WALL_H + STOREY_PITCH * float(row) + SILL_H
				if y + WINDOW_H * 0.5 > h - 0.35:
					continue
				var at: Vector3
				var size: Vector3
				if along_x:
					var z: float = r.position.y if face == 0 else r.end.y
					at = Vector3(u, y, z)
					size = Vector3(WINDOW_W, WINDOW_H, WALL_T + GLAZE_PROUD)
				else:
					var x: float = r.position.x if face == 2 else r.end.x
					at = Vector3(x, y, u)
					size = Vector3(WALL_T + GLAZE_PROUD, WINDOW_H, WINDOW_W)




				if _inside_other(wing, Vector2(at.x, at.z)):
					continue
				kit.box(mat, at, size)
	if kit.is_empty():
		return




	_b.parts.append(_arena.add_mesh(kit.commit(), Transform3D.IDENTITY))


static func _roof_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, 
		d: Vector3, normal: Vector3) -> void :
	_roof_tri(st, a, b, c, normal)
	_roof_tri(st, a, c, d, normal)




static func _roof_tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, 
		normal: Vector3) -> void :
	var order: = [a, b, c]
	if (b - a).cross(c - a).dot(normal) > 0.0:
		order = [a, c, b]
	for p: Vector3 in order:
		st.set_normal(normal)
		st.set_uv(Vector2(p.x, p.z))
		st.add_vertex(p)







static func _roof_bay_mesh(size: Vector2, height: float, long_x: bool, 
		bay: int, bays: int, salt: int) -> ArrayMesh:
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var length: float = size.x if long_x else size.y
	var width: float = size.y if long_x else size.x
	var bands: = maxi(4, int(ceil(width / 1.25)))
	var top: = height * 0.5
	var bottom: = - top


	var point: = func(along: float, y: float, across: float) -> Vector3:
		return Vector3(along, y, across) if long_x else Vector3(across, y, along)
	var edge: = func(k: int, j: int) -> float:
		var nominal: = - length * 0.5 + length * float(k) / float(bays)
		if k <= 0 or k >= bays:
			return nominal


		var tooth: = -1.0 if ((j + k + salt) & 1) == 0 else 1.0
		var noise: = sin(float(k * 47 + j * 89 + posmod(salt, 997)) * 0.731)
		return nominal + clampf(tooth * 0.23 + noise * 0.11, -0.34, 0.34)
	var n_long_neg: = Vector3(-1, 0, 0) if long_x else Vector3(0, 0, -1)
	var n_long_pos: = - n_long_neg
	var n_cross_neg: = Vector3(0, 0, -1) if long_x else Vector3(-1, 0, 0)
	var n_cross_pos: = - n_cross_neg

	for j in bands:
		var c0: = - width * 0.5 + width * float(j) / float(bands)
		var c1: = - width * 0.5 + width * float(j + 1) / float(bands)
		var l0: float = edge.call(bay, j)
		var l1: float = edge.call(bay, j + 1)
		var r0: float = edge.call(bay + 1, j)
		var r1: float = edge.call(bay + 1, j + 1)
		var lt0: Vector3 = point.call(l0, top, c0)
		var lt1: Vector3 = point.call(l1, top, c1)
		var rt0: Vector3 = point.call(r0, top, c0)
		var rt1: Vector3 = point.call(r1, top, c1)
		var lb0: Vector3 = point.call(l0, bottom, c0)
		var lb1: Vector3 = point.call(l1, bottom, c1)
		var rb0: Vector3 = point.call(r0, bottom, c0)
		var rb1: Vector3 = point.call(r1, bottom, c1)
		_roof_quad(st, lt0, rt0, rt1, lt1, Vector3.UP)
		_roof_quad(st, lb1, rb1, rb0, lb0, Vector3.DOWN)
		_roof_quad(st, lb0, lt0, lt1, lb1, n_long_neg)
		_roof_quad(st, rb1, rt1, rt0, rb0, n_long_pos)
		if j == 0:
			_roof_quad(st, lb0, rb0, rt0, lt0, n_cross_neg)
		if j == bands - 1:
			_roof_quad(st, rb1, lb1, lt1, rt1, n_cross_pos)
	st.index()


	if MeshRead.held_on:
		var arrs: = st.commit_to_arrays()
		var bay_mesh: = ArrayMesh.new()
		bay_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrs)
		MeshRead.keep(bay_mesh, 0, arrs)
		return bay_mesh
	return st.commit()





func _roof_mesh(mesh: Mesh, xform: Transform3D, m: Material) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.transform = xform
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_arena.add_child(mi)
	_b.parts.append(mi)
	var shade: = MeshInstance3D.new()
	shade.mesh = mesh
	shade.transform = xform
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	_arena.add_child(shade)
	_b.shadow_roofs.append(shade)
	_b.parts.append(shade)
	return mi


func _roof_piece(at: Vector3, size: Vector3, m: Material) -> MeshInstance3D:



	var mi: = Arena.box_mesh_instance(size, at)
	mi.material_override = m




	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("roof_slab", true)
	_arena.add_child(mi)
	_b.parts.append(mi)

	mi.set_meta("roof_body", _arena.add_roof_body(Transform3D(Basis.IDENTITY, at), 
		size))



	var shade: = Arena.box_mesh_instance(size, at)
	shade.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	shade.set_meta("roof_slab", true)
	_arena.add_child(shade)
	_b.shadow_roofs.append(shade)
	_b.parts.append(shade)
	return mi
















static func free_roof_body(n) -> void :
	if not is_instance_valid(n):
		return




	if n.has_meta("roof_merge"):
		(n.get_meta("roof_merge") as RoofMerge).release_piece(n)
	if not n.has_meta("roof_body"):
		return
	var body = n.get_meta("roof_body")
	n.remove_meta("roof_body")
	if is_instance_valid(body):
		(body as CollisionObject3D).collision_layer = 0
		(body as Node).queue_free()





static func release_roof_merges(b) -> void :
	for m in b.roof_merges.duplicate():
		(m as RoofMerge).release_all()
	b.roof_merges.clear()



static func free_roof_bodies(b) -> void :
	free_roof_body(b.roof)
	for n in b.roof_parts:
		free_roof_body(n)
	for n in b.roof_sections:
		free_roof_body(n)






static func refit_roof_body(arena: Node, mi: MeshInstance3D) -> void :
	if mi == null or not is_instance_valid(mi) or not mi.has_meta("roof_body"):
		return
	free_roof_body(mi)
	if not Arena.is_box_mesh(mi) or not mi.visible:
		return

	var gx: = mi.global_transform
	mi.set_meta("roof_body", arena.add_roof_body(
		Transform3D(gx.basis.orthonormalized(), gx.origin), Arena.box_mesh_size(mi)))
