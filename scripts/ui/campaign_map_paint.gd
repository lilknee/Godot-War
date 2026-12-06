class_name CampaignMapPaint
extends RefCounted


static var _cut_8692d4_1: bool = false
static var _cut_8692d4_2: bool = false
static var _cut_8692d4_3: bool = false
static var _cut_8692d4_4: bool = false
static var _cut_8692d4_5: bool = false
static var _cut_8692d4_6: bool = false
static var _cut_8692d4_7: bool = false
static var _cut_8692d4_8: bool = false
static var _cut_8692d4_9: bool = false
static var _cut_8692d4_10: bool = false
static var _cut_8692d4_11: bool = false
static var _cut_8692d4_12: bool = false
static var _cut_8692d4_13: bool = false
static var _cut_8692d4_14: bool = false
static var _cut_8692d4_15: bool = false
static var _cut_8692d4_16: bool = false
static var _cut_8692d4_17: bool = false
static var _cut_8692d4_18: bool = false
static var _cut_8692d4_19: bool = false
static var _cut_8692d4_20: bool = false
static var _cut_8692d4_21: bool = false
static var _cut_8692d4_22: bool = false
static var _cut_8692d4_23: bool = false
const GROUND: = preload("res://shaders/campaign_ground.gdshader")
const SPRITES: = preload("res://shaders/campaign_sprites.gdshader")
const CROWNS: = preload("res://Assets/Campaign/map/crowns.png")
const CRATER: = preload("res://Assets/Campaign/map/crater.png")
const ROOFS: = preload("res://Assets/Campaign/map/roofs.png")
const BLOCKS: = preload("res://Assets/Campaign/map/blocks.png")
const MASK_M: = 2.5
const SDF_SCALE: = 10.0
const SDF_REACH: = 7.0
const CROWN_R: = 0.26
const CROWN_GRID: = Vector2(4, 2)
const HOUSE: = Vector2(12.0, 9.0)
static var old_canopy: = UserArgs.args.has("--oldmapcanopy")
const FRONT_ROAD_W: = 7.0
const WORKS_W: = 5.5
static func plan_of(front: CampaignFront, i: int, style: int) -> FarmPlan:
	if not _cut_8692d4_1:
		_cut_8692d4_1 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:plan_of")
	var _cut: FarmPlan
	return _cut
static func paint(front: CampaignFront, i: int, style: int, craters: PackedFloat32Array, 
		works: Array, front_roads: bool, given: FarmPlan = null) -> Dictionary:
	if not _cut_8692d4_2:
		_cut_8692d4_2 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:paint")
	var _cut: Dictionary
	return _cut
const MAP_PAINT: = &"campaign map paint"
static func _picture(front: CampaignFront, i: int, plan: FarmPlan, craters: PackedFloat32Array, 
		works: Array, front_roads: bool, style: = MatchConfig.Style.SNOW) -> Dictionary:
	if not _cut_8692d4_3:
		_cut_8692d4_3 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_picture")
	var _cut: Dictionary
	return _cut
static func _cover(plan: FarmPlan, nat: FrontNature, centre: Vector2, px: int, m: float, half: float, 
		vtrees: Array) -> PackedByteArray:
	if not _cut_8692d4_4:
		_cut_8692d4_4 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_cover")
	var _cut: PackedByteArray
	return _cut
static func _widen_lines(cover: PackedByteArray, px: int) -> PackedByteArray:
	if not _cut_8692d4_5:
		_cut_8692d4_5 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_widen_lines")
	var _cut: PackedByteArray
	return _cut
static var FAR_SNOW: = [Color(0.926, 0.924, 0.917), Color(0.893, 0.883, 0.868), Color(0.922, 0.913, 0.895), 
	Color(0.95, 0.949, 0.942), Color(0.938, 0.941, 0.934), Color(0.878, 0.867, 0.852), 
	Color(0.42, 0.405, 0.39), Color(0.93, 0.929, 0.922)]
static var FAR_GRASS: = [Color(0.53, 0.5, 0.37), Color(0.42, 0.35, 0.26), Color(0.66, 0.58, 0.38), 
	Color(0.51, 0.54, 0.34), Color(0.41, 0.52, 0.27), Color(0.53, 0.5, 0.29), 
	Color(0.25, 0.23, 0.21), Color(0.5, 0.52, 0.34)]
static var FAR_DESERT: = [Color(0.73, 0.65, 0.51), Color(0.6, 0.49, 0.37), Color(0.77, 0.67, 0.48), 
	Color(0.75, 0.67, 0.52), Color(0.61, 0.62, 0.41), Color(0.67, 0.59, 0.39), 
	Color(0.28, 0.25, 0.22), Color(0.75, 0.67, 0.52)]
static var GARDEN_EARTH: = {MatchConfig.Style.SNOW: Color(0.7, 0.66, 0.61), 
	MatchConfig.Style.GRASS: Color(0.36, 0.3, 0.22), MatchConfig.Style.DESERT: Color(0.55, 0.44, 0.32)}
const YARD_A: = 150
const DESERT_FIELD_TONE: = 0.18
const SQUARE_A: = 40
static func _far_colours(plan: FarmPlan, nat: FrontNature, centre: Vector2, px: int, m: float, 
		half: float, style: int, cover: PackedByteArray) -> PackedByteArray:
	if not _cut_8692d4_6:
		_cut_8692d4_6 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_far_colours")
	var _cut: PackedByteArray
	return _cut
static func _village_trees(plan: FarmPlan) -> Array:
	if not _cut_8692d4_7:
		_cut_8692d4_7 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_village_trees")
	var _cut: Array
	return _cut
static func _seg(mb: PackedByteArray, n: int, ch: int, a: Vector2, b: Vector2, hw: float, half: float) -> void :
	if not _cut_8692d4_8:
		_cut_8692d4_8 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_seg")
static func _churn(mb: PackedByteArray, n: int, c: Vector2, r: float, half: float) -> void :
	if not _cut_8692d4_9:
		_cut_8692d4_9 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_churn")
static func _crowns(plan: FarmPlan, nat: FrontNature, centre: Vector2, px: int, half: float, 
		cover: PackedByteArray, vtrees: Array) -> Array:
	if not _cut_8692d4_10:
		_cut_8692d4_10 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_crowns")
	var _cut: Array
	return _cut
static func _crown(buf: PackedFloat32Array, at: Vector2, r: float, hh: float, cell: int, row: int) -> void :
	if not _cut_8692d4_11:
		_cut_8692d4_11 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_crown")
static func _roofs(plan: FarmPlan) -> Array:
	if not _cut_8692d4_12:
		_cut_8692d4_12 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_roofs")
	var _cut: Array
	return _cut
static func _blocks(plan: FarmPlan) -> Array:
	if not _cut_8692d4_13:
		_cut_8692d4_13 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_blocks")
	var _cut: Array
	return _cut
static func _h(k: int) -> float:
	if not _cut_8692d4_14:
		_cut_8692d4_14 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:_h")
	var _cut: float
	return _cut
static func ground_material() -> ShaderMaterial:
	if not _cut_8692d4_15:
		_cut_8692d4_15 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:ground_material")
	var _cut: ShaderMaterial
	return _cut
static func sprites(buf: PackedFloat32Array, count: int, tex: Texture2D, grid: Vector2, 
		mesh: Mesh, mat: ShaderMaterial, half: float) -> MultiMeshInstance2D:
	if not _cut_8692d4_16:
		_cut_8692d4_16 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:sprites")
	var _cut: MultiMeshInstance2D
	return _cut
static func sprite_material(grid: Vector2) -> ShaderMaterial:
	if not _cut_8692d4_17:
		_cut_8692d4_17 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:sprite_material")
	var _cut: ShaderMaterial
	return _cut
static func roof_material() -> ShaderMaterial:
	if not _cut_8692d4_18:
		_cut_8692d4_18 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:roof_material")
	var _cut: ShaderMaterial
	return _cut
static func crater_buffer(craters: PackedFloat32Array) -> Array:
	if not _cut_8692d4_19:
		_cut_8692d4_19 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:crater_buffer")
	var _cut: Array
	return _cut
static func works_of(sc: CampaignFront.Sector) -> Array:
	if not _cut_8692d4_20:
		_cut_8692d4_20 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:works_of")
	var _cut: Array
	return _cut
static func collect(map: CampaignMap, s: int, out: Dictionary) -> void :
	if not _cut_8692d4_21:
		_cut_8692d4_21 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:collect")
static func set_craters(map: CampaignMap, g: CampaignSectorGround, sc: CampaignFront.Sector) -> void :
	if not _cut_8692d4_22:
		_cut_8692d4_22 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:set_craters")
static func keep_craters(map: CampaignMap) -> void :
	if not _cut_8692d4_23:
		_cut_8692d4_23 = true
		print("[demo-cut] res://scripts/ui/campaign_map_paint.gd:keep_craters")
