class_name StrikeSurface
extends RefCounted












enum {SOFT, HARD, PLASTER, STONE, CONCRETE, BRICK, WOOD, METAL, BAGS, WATER}
const NAMES: = ["soft ground", "hard ground", "plaster", "stone", "concrete", "brick", "wood", "metal", "bags", "water"]


const SPARKS: = [0.0, 0.17, 0.07, 0.17, 0.17, 0.12, 0.0, 1.0, 0.0, 0.0]

const SIZE: = [1.0, 1.1, 1.0, 0.9, 0.95, 0.95, 0.75, 0.5, 0.8, 1.0]

const STONE_C: = Color(0.6, 0.58, 0.54)
const STONE_DESERT: = Color(0.72, 0.6, 0.44)
const CONCRETE_C: = Color(0.64, 0.63, 0.61)
const BRICK_C: = Color(0.62, 0.36, 0.27)
const WOOD_C: = Color(0.58, 0.47, 0.35)
const METAL_C: = Color(0.34, 0.33, 0.32)
const BAGS_C: = Color(0.56, 0.48, 0.36)
const STREET_C: = Color(0.5, 0.5, 0.5)
const STREET_SNOW: = Color(0.7, 0.71, 0.73)
const FLOOR_C: = Color(0.6, 0.57, 0.52)
const ROOF_SNOW: = Color(0.88, 0.9, 0.93)
const EARTH_C: = Color(0.4, 0.33, 0.26)

const EARTH: = -2


const POWDER: = 0.55
const POWDER_C: = Color(1.07, 1.05, 1.02)

const DECK_Y: = 0.28

static var kind: = SOFT
static var tint: = Color.WHITE
static var sparks: = 0.0


static var indoors: = false

static var snowy: = false

static var _arena: Object = null
static var _n_buildings: = -1
static var _grid: Dictionary = {}
static var _by_body: Dictionary = {}
static var _ray: = PhysicsRayQueryParameters3D.new()
const CELL: = 12.0




static func read(game: Game, at: Vector3, normal: Vector3, along: Vector3, quick: = false) -> int:
	indoors = false
	snowy = false
	if game == null or game.arena == null:
		return set_to(SOFT)
	var arena: Arena = game.arena
	if arena != _arena:
		_arena = arena
		_n_buildings = -1
		_by_body.clear()
	var up: = normal.y > StrikeFX.GROUND_Y
	indoors = _under_roof(game, arena, at + normal * 0.35, quick)
	if up and at.y < DECK_Y:
		if at.y < -0.35:

			return set_to(HARD, _tint(FLOOR_C, 0.0)) if at.y < TunnelNet.BELOW_Y else set_to(SOFT)
		var inside: Variant = _building(arena, at, 0.0)
		if inside != null:
			return set_to(HARD, _tint(FLOOR_C, 0.35))
		if street(game, at):
			snowy = game.cfg != null and int(game.cfg.style) == MatchConfig.Style.SNOW
			return set_to(HARD, _tint(STREET_SNOW if snowy else STREET_C, 0.4))
		return set_to(SOFT)
	if not quick:
		var space: = game.get_world_3d().direct_space_state if game.is_inside_tree() else null
		if space != null and along.length_squared() > 1e-06:
			var d: = along.normalized()
			_ray.from = at - d * 0.35
			_ray.to = at + d * 0.25
			_ray.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
			var h: = space.intersect_ray(_ray)
			if not h.is_empty() and h["collider"] != null:
				var c: Object = h["collider"]
				var id: = c.get_instance_id()
				var got: Variant = _by_body.get(id)
				if got == null:
					got = _class(game, c, at)
					_by_body[id] = got
				if int(got[0]) >= 0:
					return set_to(int(got[0]), got[1])
				if int(got[0]) == EARTH:
					return set_to(SOFT) if up else set_to(BAGS, _tint(BAGS_C if _desert(game) else EARTH_C, 0.1))
	var b: Variant = _building(arena, at, 0.7)
	if b != null:
		return _of_building(game, b, up)
	if up and at.y < 2.5 and not quick and _natural_top(arena, at):
		return set_to(SOFT)
	return set_to(STONE, _tint(STONE_DESERT if _desert(game) else STONE_C, POWDER))


static func set_to(k: int, t: = Color.WHITE) -> int:
	kind = k
	tint = t
	sparks = SPARKS[k]
	return k



static func size_k() -> float:
	return SIZE[kind]



static func _tint(c: Color, powder: float) -> Color:
	var l: = c.srgb_to_linear()
	var k: = StrikeMix.NEUTRAL
	var t: = Color(l.r / k, l.g / k, l.b / k).lerp(POWDER_C, powder)
	return Color(minf(t.r, 1.4), minf(t.g, 1.4), minf(t.b, 1.4))



static func stuff(t: Color) -> Color:
	var k: = StrikeMix.NEUTRAL * 0.62
	return Color(t.r * k, t.g * k, t.b * k)


static func _desert(game: Game) -> bool:
	return game.cfg != null and int(game.cfg.style) == MatchConfig.Style.DESERT



static func street(game: Game, at: Vector3) -> bool:
	var arena: Arena = game.arena
	var p: = Vector2(at.x, at.z)
	if arena.city_streets != null and not CityStreets.off:
		return arena.city_streets.read(p) < 3.6
	if arena.field != null and game.cfg != null and int(game.cfg.layout) == MatchConfig.Layout.CITY:
		return arena.field.distance_at(at) < 5.2
	return false



static func _building(arena: Arena, at: Vector3, pad: float) -> Variant:
	if _n_buildings != arena.buildings.size():
		_n_buildings = arena.buildings.size()
		_grid.clear()
		for i in _n_buildings:
			var bd: BuildingGen.Building = arena.buildings[i]
			var r: = bd.rect.grow(1.0)
			for w: Rect2 in bd.wings:
				r = r.merge(w.grow(1.0))
			var x0: = int(floor(r.position.x / CELL))
			var x1: = int(floor(r.end.x / CELL))
			var z0: = int(floor(r.position.y / CELL))
			var z1: = int(floor(r.end.y / CELL))
			for cz in range(z0, z1 + 1):
				for cx in range(x0, x1 + 1):
					var key: = Vector2i(cx, cz)
					if not _grid.has(key):
						_grid[key] = PackedInt32Array()
					var l: PackedInt32Array = _grid[key]
					l.append(i)
					_grid[key] = l
	var list: Variant = _grid.get(Vector2i(int(floor(at.x / CELL)), int(floor(at.z / CELL))))
	if list == null:
		return null
	for i: int in list:
		if i >= arena.buildings.size():
			continue
		var b: BuildingGen.Building = arena.buildings[i]
		if b != null and not b.fallen and b.contains(at, pad):
			return b
	return null


static func _of_building(game: Game, b: Variant, up: bool) -> int:
	if up:

		if game.cfg != null and int(game.cfg.style) == MatchConfig.Style.SNOW:
			snowy = true
			return set_to(HARD, _tint(ROOF_SNOW, 0.0))
		return set_to(HARD, _tint(FLOOR_C, 0.35))
	if b.get("is_barn") == true:
		return set_to(WOOD, _tint(WOOD_C, 0.25))
	var c: Color = b.wall_col
	if b.get("block") != null:
		return set_to(CONCRETE, _tint(CONCRETE_C.lerp(c, 0.4), POWDER))
	if b.get("hall") != null:
		return set_to(CONCRETE, _tint(CONCRETE_C, POWDER))
	if _desert(game):
		return set_to(STONE, _tint(STONE_DESERT.lerp(c, 0.4), POWDER))
	return set_to(PLASTER, _tint(c, POWDER))




static func _under_roof(game: Game, arena: Arena, p: Vector3, quick: bool) -> bool:
	var b: Variant = _building(arena, p, 0.0)
	if b == null:
		return false
	var bd: BuildingGen.Building = b
	if bd.block == null and bd.hall == null:
		var top: = 3.0
		for i in bd.wings.size():
			if i < bd.wing_h.size() and bd.wings[i].has_point(Vector2(p.x, p.z)):
				top = maxf(top, bd.wing_h[i])
		if bd.has_upper:
			top = maxf(top, bd.upper_y + 3.0)
		if p.y > top + 0.1:
			return false
	if quick or not game.is_inside_tree():
		return true
	_ray.from = p
	_ray.to = p + Vector3.UP * 14.0
	_ray.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
	return not game.get_world_3d().direct_space_state.intersect_ray(_ray).is_empty()



static func _natural_top(arena: Arena, at: Vector3) -> bool:
	return _building(arena, at, 0.4) == null




static func _class(game: Game, c: Object, at: Vector3) -> Array:
	if c is Vehicle:
		return [METAL, _tint(METAL_C, 0.0)]
	var n: = c as Node
	if n != null and n.name == &"FloorBody":
		return [EARTH, Color.WHITE]
	for step in 4:
		if n == null or n is Game:
			break
		if n is Arena:

			var box: = _box_of(n as Arena, c, at)
			var k: = _of_box(box)
			if k < 0 and not box.is_empty() and _building(n as Arena, at, 0.7) == null:
				k = _loose(game, box)
			return [k, _tint_of(game, k)] if k >= 0 else [-1, Color.WHITE]
		var sc: Script = n.get_script()
		if sc != null:
			var nm: = String(sc.get_global_name())
			if nm == "":
				nm = sc.resource_path.get_file().get_basename()
			var got: = _by_name(nm)
			if got == EARTH:
				return [EARTH, Color.WHITE]
			if got >= 0:
				return [got, _tint_of(game, got)]
		n = n.get_parent()
	return [-1, Color.WHITE]




static func _box_of(arena: Arena, c: Object, at: Vector3) -> Dictionary:
	for i in arena.box_indices_in(Rect2(at.x - 0.4, at.z - 0.4, 0.8, 0.8)):
		var b: Dictionary = arena.boxes[i]
		var body: Variant = b.get("body")
		if is_instance_valid(body) and body == c:
			return b
	return {}





static func _of_box(b: Dictionary) -> int:
	if b.is_empty():
		return -1
	if b.has("fence") or b.has("tree") or b.has("tree_box"):
		return WOOD
	if b.has("stone"):
		return STONE
	if b.get("mud", false):
		return PLASTER
	if b.has("bunker") or b.has("trap") or b.has("wall_rubble"):
		return CONCRETE
	if b.get("dress", true):
		return -1
	var stuff: Variant = b.get("stuff")
	if stuff is Material:
		var key: Variant = StructureMat._cache.find_key(stuff)
		if key != null and STUFF.has(key):
			return int(STUFF[key])
		var std: = stuff as StandardMaterial3D
		if std != null:

			var col: = std.albedo_color
			if std.metallic > 0.3 or col.is_equal_approx(Color(0.255, 0.267, 0.263)) or col.is_equal_approx(Color(0.36, 0.235, 0.155)):
				return METAL
			if col.is_equal_approx(Color(0.404, 0.318, 0.224)):
				return WOOD
			if col.is_equal_approx(Color(0.639, 0.596, 0.463)):
				return BAGS
	var dry: Vector3 = b.get("dry", Vector3.ZERO)
	if b.get("rammable", false) and b.get("frail", false) and dry == Vector3.UP:

		return WOOD
	return -1



static func _loose(game: Game, b: Dictionary) -> int:
	if b.get("frail", false) or b.get("dress", true):
		return -1
	if not b.get("slots", true) and not b.get("high", false) and not b.get("fixed", false) and not b.has("stuff"):

		return BAGS
	if b.get("fixed", false) and not b.get("lift", false) and not _desert(game):

		return WOOD
	return -1



const STUFF: = {"sandbag": BAGS, "sandbag_2": BAGS, "sand": BAGS, "track_dirt": BAGS, "canvas_flat": BAGS, "plank": WOOD, "beam": WOOD, 
	"crate": WOOD, "steel": METAL, "iron": METAL, "bridge_iron": METAL, "drum": METAL, "rust": METAL, "oxide": METAL, "olive": METAL, 
	"olive_2": METAL, "silo": METAL, "dish": METAL, "solar": METAL, "forge": METAL, "roof": METAL, "concrete": CONCRETE, 
	"field_concrete": CONCRETE, "bridge_concrete": CONCRETE, "tower": CONCRETE, "brick": BRICK, "stack": METAL, "hall": METAL, "masonry": STONE, 
	"bridge_stone": STONE, "glass": PLASTER}


static func _tint_of(game: Game, k: int) -> Color:
	match k:
		METAL:
			return _tint(METAL_C, 0.0)
		WOOD:
			return _tint(WOOD_C, 0.25)
		BAGS:
			return _tint(BAGS_C, 0.15)
		CONCRETE:
			return _tint(CONCRETE_C, POWDER)
		BRICK:
			return _tint(BRICK_C, POWDER)
		PLASTER:

			return _tint(STONE_DESERT if _desert(game) else CONCRETE_C, POWDER)
	return _tint(STONE_DESERT if _desert(game) else STONE_C, POWDER)



static func _by_name(nm: String) -> int:
	var l: = nm.to_lower().replace("_", "")
	for w: String in ["trench", "ditch", "tankpit", "farground", "water", "crater", "earthwork"]:
		if l.contains(w):
			return EARTH
	for w: String in ["sandbag", "parapet", "mgnest", "hesco", "dugin"]:
		if l.contains(w):
			return BAGS
	for w: String in ["vehicle", "wreck", "citycars", "container", "hatch", "helicopter", "cratefield", "tankbridge", "indhall"]:
		if l.contains(w):
			return METAL
	for w: String in ["villagedress", "villagedoor", "roofbridge", "shed", "barn", "fence", "hay", "tree", "terrainprops", "orchard", 
			"plank", "crate"]:
		if l.contains(w):
			return WOOD
	for w: String in ["bunker", "depot", "fob", "panelblock", "panelrubble", "pillbox", "barracks", "wallnet", "trapline", "tower"]:
		if l.contains(w):
			return CONCRETE
	for w: String in ["terraces", "rubble", "stone", "parl", "bridge", "hillruins"]:
		if l.contains(w):
			return STONE
	if l.contains("mudwall") or l.contains("indglass"):
		return PLASTER
	return -1



static func describe(game: Game, at: Vector3, normal: Vector3, along: Vector3) -> String:
	return NAMES[read(game, at, normal, along)]



static func forget() -> void :
	_arena = null
	_n_buildings = -1
	_grid.clear()
	_by_body.clear()
