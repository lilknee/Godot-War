class_name HescoFob
extends RefCounted





















































static var on: bool = not UserArgs.args.has("--nohescofob")

static var live: Array = []

static var bursts: = 0
static var dents: = 0

const PARTS: = "res://Assets/Buildings/HescoFob/hesco_fob_parts.glb"
const DIR: = "res://Assets/Buildings/HescoFob/"
const SHADER: = preload("res://shaders/hesco_fob.gdshader")
const NET_SHADER: = preload("res://shaders/hesco_net.gdshader")
const PROP_SHADER: = preload("res://shaders/hesco_prop.gdshader")
const WIRE_SHADER: = preload("res://shaders/fob_wire.gdshader")

enum State{WHOLE, HIT, BURST}





const BLOCK_K: Array[float] = [0.24, 0.27]
const REACH_K: = 0.5

const HIT_AT: = 0.6



const NET_K: = Vector3(1.46, 1.55, 1.42)

const CRATE_K: = 0.86
const PALLET: = Vector3(1.24, 0.13, 1.16)

const MAST_K: = [1.25, 1.0]

const SHARDS_MAX: = 36

const WALL_DIRT: = 0.62


const YARD_WEIGHT: = {"desert": 0.72, "snow": 0.12, "grass": 0.3, "proto": 0.35}

var fob: Node3D = null
var game: Node = null
var big: = false
var plan: HescoPlan = null
var centre: = Vector3.ZERO
var lift: = false
var built: = false
var ruin: = false
var antenna_down: = false
var net_down: = false
var team: = 0

var _root: Node3D = null
var _state: = PackedByteArray()
var _hp: = PackedFloat32Array()

var _runs: Array = []
var _pools: = {}
var _top_wire: = {}
var _ground_wire: Array = []
var _boxes: Array[int] = []
var _rects: = {}
var _registered: = false
var _crate_rows: Array = []
var _crates_shown: = -1
var _nets: Array[Node3D] = []
var _net_mats: Array[ShaderMaterial] = []
var _antenna: Node3D = null
var _build_order: Array[int] = []
var _grow_seen: = PackedFloat32Array()
var _shards: Array[Node3D] = []
var _style: = "desert"



class Pool:
	var mm: MultiMesh = null
	var mmi: MultiMeshInstance3D = null
	var ids: Array[int] = []
	var at: = {}

	func _init(parent: Node3D, mesh: Mesh, mat: Material, cap: int, shadows: bool, name: String, aabb: AABB) -> void :
		mm = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = mesh
		mm.instance_count = maxi(cap, 1)
		mm.visible_instance_count = 0
		mmi = MultiMeshInstance3D.new()
		mmi.name = name
		mmi.multimesh = mm
		mmi.material_override = mat
		mmi.custom_aabb = aabb
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows\
		else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		parent.add_child(mmi)

	func put(id: int, xf: Transform3D, custom: = Color(0, 0, 0, 0)) -> void :
		var slot: int = at.get(id, -1)
		if slot < 0:
			if ids.size() >= mm.instance_count:
				return
			slot = ids.size()
			ids.append(id)
			at[id] = slot
			mm.visible_instance_count = ids.size()
		mm.set_instance_transform(slot, xf)
		mm.set_instance_custom_data(slot, custom)

	func drop(id: int) -> void :
		var slot: int = at.get(id, -1)
		if slot < 0:
			return
		var last: = ids.size() - 1
		if slot != last:
			var moved: int = ids[last]
			mm.set_instance_transform(slot, mm.get_instance_transform(last))
			mm.set_instance_custom_data(slot, mm.get_instance_custom_data(last))
			ids[slot] = moved
			at[moved] = slot
		ids.pop_back()
		at.erase(id)
		mm.visible_instance_count = ids.size()

	func has(id: int) -> bool:
		return at.has(id)

	func clear() -> void :
		ids.clear()
		at.clear()
		mm.visible_instance_count = 0


func _init(f: Node3D, main: bool) -> void :
	fob = f
	game = f.get("game")
	big = main
	team = int(f.get("team"))
	centre = f.global_position if f.is_inside_tree() else f.position
	lift = centre.y > 0.1
	plan = HescoPlan.make(big, centre)
	_state.resize(plan.spots.size())
	_hp.resize(plan.spots.size())
	_grow_seen.resize(plan.spots.size())
	for i in plan.spots.size():
		_state[i] = State.WHOLE
		_hp[i] = 1.0
		_grow_seen[i] = -1.0
	_order_build()




static var _parts: = {}
static var _parts_tried: = false
static var _mats: = {}
static var _bake: = {}



static func part(name: String) -> Mesh:
	if not _parts_tried:
		_parts_tried = true
		var ps: = load(PARTS) as PackedScene
		if ps == null:
			push_warning("HescoFob: %s did not load" % PARTS)
		else:
			var root: = ps.instantiate()
			for mi in root.find_children("*", "MeshInstance3D", true, false):
				var m: = mi as MeshInstance3D
				if m.mesh != null:
					_parts[String(m.name)] = m.mesh
			root.free()
	return _parts.get(name)


static func _tex(name: String) -> Texture2D:
	var p: = DIR + name + ".png"
	return load(p) as Texture2D if ResourceLoader.exists(p) else null



static func style_of(f: Node) -> String:
	if f != null and f.has_method("style_key"):
		return String(f.call("style_key"))
	return "snow" if StructureMat.winter else "desert"



static func net_pattern(style: String) -> String:
	match style:
		"snow", "desert":
			return "au"
		"grass":
			return "fg"
	return "mc"


static func _catch(m: ShaderMaterial, style: String, snow_k: = 0.85, sand_k: = 0.38) -> void :
	match style:
		"snow":
			m.set_shader_parameter("catch_amount", snow_k)
			m.set_shader_parameter("catch_colour", Color(0.9, 0.92, 0.96))
			m.set_shader_parameter("snow_amount", 1.0)
		"desert":
			m.set_shader_parameter("catch_amount", sand_k)
			m.set_shader_parameter("catch_colour", Color(0.8, 0.68, 0.5))
		_:
			m.set_shader_parameter("catch_amount", 0.0)



static func block_mat(tex: int, style: String, earth: Color) -> ShaderMaterial:
	var key: = "block:%d:%s:%s" % [tex, style, earth.to_html()]
	if _mats.has(key):
		return _mats[key]
	var m: = ShaderMaterial.new()
	m.shader = SHADER
	var k: = "ab"[clampi(tex, 0, 1)]
	m.set_shader_parameter("albedo_tex", _tex("hesco_%s_albedo" % k))
	m.set_shader_parameter("normal_tex", _tex("hesco_%s_normal" % k))
	m.set_shader_parameter("orm_tex", _tex("hesco_%s_orm" % k))
	m.set_shader_parameter("earth_tint", earth)
	match style:
		"snow":
			m.set_shader_parameter("moss_keep", 0.25)

			m.set_shader_parameter("liner_tint", Color(0.98, 0.97, 0.96))
			m.set_shader_parameter("earth_k", 0.6)
			m.set_shader_parameter("mud", 0.55)
		"desert":
			m.set_shader_parameter("moss_keep", 0.0)
			m.set_shader_parameter("liner_tint", Color(1.07, 1.0, 0.88))
			m.set_shader_parameter("earth_k", 0.7)
			m.set_shader_parameter("mud", 0.32)
			m.set_shader_parameter("mud_colour", Color(0.55, 0.45, 0.33))
		"grass":
			m.set_shader_parameter("moss_keep", 1.0)
			m.set_shader_parameter("earth_k", 0.45)
		_:
			m.set_shader_parameter("moss_keep", 0.6)
			m.set_shader_parameter("earth_k", 0.4)
	_catch(m, style)


	m.set_shader_parameter("catch_face", 0.28)
	m.set_shader_parameter("catch_patch_m", 0.55)
	m.set_shader_parameter("catch_spread", 0.45)
	_mats[key] = m
	return m


static func net_mat(style: String) -> ShaderMaterial:
	var key: = "net:" + style
	if _mats.has(key):
		return _mats[key]
	var m: = ShaderMaterial.new()
	m.shader = NET_SHADER
	m.set_shader_parameter("albedo_tex", _tex("net_%s_albedo" % net_pattern(style)))
	if style == "snow":
		m.set_shader_parameter("tint", Color(0.97, 0.99, 1.04))
	_catch(m, style, 0.7, 0.3)
	_mats[key] = m
	return m


static func box_mat(wood: bool, style: String) -> ShaderMaterial:
	var key: = "box:%s:%s" % [wood, style]
	if _mats.has(key):
		return _mats[key]
	var m: = ShaderMaterial.new()
	m.shader = PROP_SHADER
	m.set_shader_parameter("albedo_tex", _tex("box_wood_albedo" if wood else "box_olive_albedo"))
	m.set_shader_parameter("normal_tex", _tex("box_normal"))
	m.set_shader_parameter("mr_tex", _tex("box_orm"))
	m.set_shader_parameter("orm", true)
	_catch(m, style, 0.6, 0.3)
	_mats[key] = m
	return m






const ANT_LOOK: = {"platform": [1.75, 0.25, 1.35], "mast": [1.25, 0.3, 1.3], "cables": [1.0, 0.15, 1.2]}


static func antenna_mats(style: String) -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	for s in ["platform", "mast", "cables"]:
		var key: = "ant:%s:%s" % [s, style]
		if not _mats.has(key):
			var m: = ShaderMaterial.new()
			m.shader = PROP_SHADER
			m.set_shader_parameter("albedo_tex", _tex("antenna_%s_albedo" % s))
			m.set_shader_parameter("normal_tex", _tex("antenna_%s_normal" % s))
			m.set_shader_parameter("mr_tex", _tex("antenna_%s_mr" % s))
			var look: Array = ANT_LOOK[s]
			var k: = float(look[0])
			m.set_shader_parameter("tint", Color(k, k, k * 0.98))
			m.set_shader_parameter("metal_k", float(look[1]))
			m.set_shader_parameter("rough_k", float(look[2]))
			_catch(m, style, 0.1, 0.08)
			_mats[key] = m
		out.append(_mats[key])
	return out


static func plain_mat(col: Color, rough: float, metal: float, style: String) -> ShaderMaterial:
	var key: = "plain:%s:%.2f:%.2f:%s" % [col.to_html(), rough, metal, style]
	if _mats.has(key):
		return _mats[key]
	var m: = ShaderMaterial.new()
	m.shader = PROP_SHADER
	m.set_shader_parameter("use_tex", false)
	m.set_shader_parameter("tint", col)
	m.set_shader_parameter("plain_rough", rough)
	m.set_shader_parameter("plain_metal", metal)
	_catch(m, style, 0.7, 0.35)
	_mats[key] = m
	return m


static func wire_mat() -> ShaderMaterial:
	var key: = "wire:%s" % StructureMat.winter
	if _mats.has(key):
		return _mats[key]
	var m: = ShaderMaterial.new()
	m.shader = WIRE_SHADER
	m.set_shader_parameter("frost", 0.22 if StructureMat.winter else 0.0)
	_mats[key] = m
	return m





func layout(faction: = 0) -> Dictionary:
	var fl: Dictionary = FobBunker.layout(faction).get("flag", {})
	var inner: = plan.line - HescoPlan.FOOT * 0.5
	return {
		"pad": 2.0 * plan.half, 
		"bunker_rect": [ - plan.line, - plan.line, 2.0 * plan.line, 2.0 * plan.line], 
		"wings": [[ - plan.line, - plan.line, 2.0 * plan.line, 2.0 * plan.line]], 
		"centre": [0.0, 0.0, 0.0], 
		"wall_h": HescoPlan.TALL_H, 
		"dropoff": [plan.dropoff.x, 0.0, plan.dropoff.z], 
		"readout": [FobBunker.HALF - 1.3, FobBunker.TOP + 2.4, - (FobBunker.HALF - 1.3)], 
		"canvas": "", 
		"roof_box": {}, 
		"west_fill": false, 
		"flag": fl, 
		"stoves": [], 
		"yard": [ - inner, - inner, 2.0 * inner, 2.0 * inner], 


		"yard_weight": YARD_WEIGHT.get(style_of(fob), 0.3), 
		"shed": [], 
		"dress": {}, 
		"boxes": [], 
		"openings": [], 

		"earth_tints": {"desert": [0.78, 0.64, 0.47], "grass": [0.47, 0.39, 0.29], "snow": [0.38, 0.35, 0.31], 
			"proto": [0.62, 0.57, 0.5]}, 
	}



func reach() -> float:
	return plan.reach()



func pad() -> float:
	return 2.0 * plan.half + 1.2


static func pad_of(main: bool) -> float:
	return 2.0 * (HescoPlan.HALF_MAIN if main else HescoPlan.HALF_SMALL) + 1.2



static var placing_main: = false



static func main_now() -> bool:
	return OgHq.raising or placing_main



static func door_of(main: bool) -> float:
	return HescoPlan.door_z(main)



static func door_vec(main: bool) -> Vector3:
	return Vector3(HescoPlan.gate_x(main), 0.0, HescoPlan.door_z(main))


static func reach_of(main: bool) -> float:
	return (HescoPlan.HALF_MAIN if main else HescoPlan.HALF_SMALL) + HescoPlan.WIRE_OUT + 0.6



func contains(p: Vector3, pad: = 0.0) -> bool:
	var r: = plan.line + pad
	return absf(p.x - centre.x) <= r and absf(p.z - centre.z) <= r



func crew_points() -> Array:
	var out: Array = []
	var r: = plan.half + 1.0
	var n: = 24
	var map = game.get("map") if game != null else null
	for i in n:
		var k: = (i * 7) % n
		var s: = (float(k) + 0.5) / float(n) * 8.0 * r
		var side: = mini(int(s / (2.0 * r)), 3)
		var u: = s - float(side) * 2.0 * r - r
		var q: Vector3 = [Vector3(u, 0, r), Vector3(r, 0, - u), Vector3( - u, 0, - r), Vector3( - r, 0, u)][side]
		q += Vector3(centre.x, 0.0, centre.z)
		if map != null and ( not map.covers(q) or map.is_solid_world(q)):
			continue
		out.append(q)
	return out



func issue_point(from: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_d: = INF
	for n: Array in plan.nets:
		var c: Vector3 = n[0]
		var e: Vector2 = n[1]
		for sx in [-1.0, 1.0]:
			var q: = centre + Vector3(c.x + sx * (e.x + 0.7), 0.0, c.z)
			var d: = Vector2(q.x - from.x, q.z - from.z).length_squared()
			if d < best_d:
				best_d = d
				best = q
	return Vector3(best.x, 0.0, best.z) if best != Vector3.INF else centre



func rects() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for r: Rect2 in _rects.values():
		out.append(r)
	return out








































static var pit_way_on: bool = not UserArgs.args.has("--oldpitway")



const PIT_WAY_BODY: = 0.9
const PIT_WAY_SHUT: = 2.0 * TacticalMap.SOLDIER_RADIUS + TacticalMap.CELL


var _ways: Array = []
var _ways_made: = false


var _ways_near: Array = []
var _ways_seen: = -1



static func pit_ways_of(g: Node) -> Array:
	var out: Array = []
	if not pit_way_on or live.is_empty():
		return out
	for h in live:
		var hf: = h as HescoFob
		if hf == null or hf.game != g or hf._root == null or not is_instance_valid(hf._root)\
		or not hf._registered or hf._boxes.is_empty():
			continue
		out.append_array(hf.pit_ways())
	return out




func pit_ways() -> Array:
	var out: Array = []
	if plan == null:
		return out
	if not _ways_made:
		_ways_made = true
		_make_ways()
	if _ways.is_empty():
		return out
	var arena = game.get("arena") if game != null else null
	if arena != null:
		_read_near(arena)
	var reach: = Rect2(centre.x - plan.half, centre.z - plan.half, 2.0 * plan.half, 2.0 * plan.half).grow(
		TacticalMap.SOLDIER_RADIUS + TacticalMap.CELL)
	for i in _ways.size():
		var blocked: = false
		if arena != null and i < _ways_near.size():
			for k: int in _ways_near[i]:
				if not bool((arena.boxes[k] as Dictionary).get("dead", false)):
					blocked = true
					break
		if not blocked:
			out.append({"spine": (_ways[i] as Dictionary).spine, "reach": reach})
	return out




func _make_ways() -> void :
	_ways.clear()
	var inner: = plan.line - HescoPlan.FOOT * 0.5
	var r: = TacticalMap.SOLDIER_RADIUS
	var c: = TacticalMap.CELL
	var all: = rects()
	for k in all.size():
		var b: Rect2 = all[k]


		var faces: Array = [
			[b.position.x, centre.x - inner, -1.0, true, b.position.y, b.end.y], 
			[b.end.x, centre.x + inner, 1.0, true, b.position.y, b.end.y], 
			[b.position.y, centre.z - inner, -1.0, false, b.position.x, b.end.x], 
			[b.end.y, centre.z + inner, 1.0, false, b.position.x, b.end.x], 
		]
		for fc: Array in faces:
			var f: float = fc[0]
			var ring: float = fc[1]
			var gap: float = (ring - f) * float(fc[2])
			if gap < PIT_WAY_BODY or gap > PIT_WAY_SHUT:
				continue
			var across_x: bool = fc[3]
			var e0: float = fc[4]
			var e1: float = fc[5]
			var between: = (Rect2(f, e0, ring - f, e1 - e0) if across_x else Rect2(e0, f, e1 - e0, ring - f)).abs()
			between = between.grow(-0.01)
			var clear: = true
			for k2 in all.size():
				if k2 != k and between.intersects(all[k2]):
					clear = false
					break
			if not clear:
				continue
			var mid: = (f + ring) * 0.5

			var ext: = r + c + r
			var spine: = Rect2(mid, e0 - ext, 0.0, e1 - e0 + 2.0 * ext) if across_x\
			else Rect2(e0 - ext, mid, e1 - e0 + 2.0 * ext, 0.0)
			var q: = c * 0.5
			var band: = Rect2(mid - q, e0 - r - c, 2.0 * q, e1 - e0 + 2.0 * (r + c)) if across_x\
			else Rect2(e0 - r - c, mid - q, e1 - e0 + 2.0 * (r + c), 2.0 * q)
			_ways.append({"spine": spine, "band": band.grow(r)})
	_ways_near.clear()
	for i in _ways.size():
		_ways_near.append(PackedInt32Array())
	_ways_seen = -1




func _read_near(arena) -> void :
	var boxes: Array = arena.boxes
	var n: = boxes.size()
	if _ways_seen < 0 or n < _ways_seen:
		for i in _ways.size():
			var found: = PackedInt32Array()
			var band: Rect2 = (_ways[i] as Dictionary).band
			for k: int in arena.box_indices_in(band):
				if k >= 0 and k < n and not found.has(k) and _reaches(boxes[k], k, band):
					found.append(k)
			_ways_near[i] = found
	elif n > _ways_seen:
		for k in range(_ways_seen, n):
			for i in _ways.size():
				if _reaches(boxes[k], k, (_ways[i] as Dictionary).band):
					var found2: PackedInt32Array = _ways_near[i]
					found2.append(k)
					_ways_near[i] = found2
	_ways_seen = n



func _reaches(bx: Dictionary, k: int, band: Rect2) -> bool:
	if _boxes.has(k) or bool(bx.get("dead", false)) or not bool(bx.get("walk", true)):
		return false
	var s: Vector3 = bx.size
	if s.y < TacticalMap.STEP_OVER:
		return false
	var at: Vector3 = bx.center
	return band.intersects(Rect2(at.x - s.x * 0.5, at.z - s.z * 0.5, s.x, s.z))




func _order_build() -> void :

	var order: Array = []
	for i in plan.spots.size():
		var sp: HescoPlan.Spot = plan.spots[i]
		order.append([sp.slot + (100 if sp.wall >= 4 else 0), sp.wall, i])
	order.sort_custom(_by_first_two)
	for e: Array in order:
		_build_order.append(int(e[2]))




func dress(structure: Node3D, sections: Dictionary) -> void :
	for name: String in sections.keys():
		if name == "mast":
			continue
		var node = sections[name]
		if node != null and is_instance_valid(node):
			node.queue_free()
		sections.erase(name)
	for child in structure.get_children():
		if child is MeshInstance3D and String(child.name).ends_with(Fob.SNOW_SUFFIX):
			if String(child.name).trim_suffix(Fob.SNOW_SUFFIX) != "mast":
				child.queue_free()
	var mast_foot: = Vector3(FobBunker.MAST_X, 1.842, - FobBunker.MAST_X)
	var bk: = FobBunker.bake()
	if bk.has("mast"):
		var m: Array = bk.mast
		mast_foot = Vector3(float(m[0]), float(m[1]), float(m[2]))
	if sections.has("mast"):
		var mk: float = MAST_K[0 if big else 1]
		var mast: = sections["mast"] as Node3D
		mast.scale = Vector3.ONE * mk
		mast.position = Vector3(plan.mast.x, - Fob.STRUCTURE_LIFT, plan.mast.z) - mast_foot * mk
		var ro: = mast.find_child("Ammo", true, false) as Node3D
		if ro != null and mk != 1.0 and ro.get_parent() == mast:
			ro.position = mast_foot + (ro.position - mast_foot) / mk
			ro.scale = Vector3.ONE / mk
	_build_root()


func _build_root() -> void :
	if _root != null:
		return
	var arena: Node = game.get("arena") if game != null else null
	_root = Node3D.new()
	_root.name = "HescoFob"
	if arena != null:
		arena.add_child(_root)
	elif fob != null:
		fob.add_child(_root)
	_root.global_position = centre
	_style = style_of(fob)
	var earth: = Color(0.55, 0.46, 0.35)
	if fob != null and fob.has_method("earth_tint"):
		earth = fob.call("earth_tint")
	var r: = plan.reach() + 1.0
	var box: = AABB(Vector3( - r, -1.0, - r), Vector3(2.0 * r, 14.0, 2.0 * r))

	var caps: = {}
	for sp: HescoPlan.Spot in plan.spots:
		var k: = "%d:%d" % [sp.kind, sp.tex]
		caps[k] = int(caps.get(k, 0)) + 1
	for kind in 2:
		for tex in 2:
			var cap: int = caps.get("%d:%d" % [kind, tex], 0)
			if cap == 0:
				continue
			var stem: = "hesco_tall" if kind == HescoPlan.Kind.TALL else "hesco_med"
			var mat: = block_mat(tex, _style, earth)
			for st in 3:
				var mesh: = part(stem + ["", "_hit", "_burst"][st])
				if mesh == null:
					continue
				_pools[_pk(kind, st, tex)] = Pool.new(_root, mesh, mat, cap, true, "%s_%d_%d" % [stem, st, tex], box)

	if arena != null and arena.get("growth") != null and arena.growth.has_method("_flatten_scrub"):

		arena.growth._flatten_scrub(centre, plan.reach() * 1.42)
	_lay_nets(box)
	_lay_pallets_and_crates(box)
	_lay_bags(box)
	_lay_antenna()
	_lay_wire(box)
	_lay_props(box)

	live = live.filter( func(h): return h != null and h._root != null and is_instance_valid(h._root))
	live.append(self)


static func _by_first_two(a: Array, b: Array) -> bool:
	if int(a[0]) != int(b[0]):
		return int(a[0]) < int(b[0])
	return int(a[1]) < int(b[1])


static func _pk(kind: int, st: int, tex: int) -> String:
	return "b%d%d%d" % [kind, st, tex]






const ALONG_K: = 1.07


func _block_xf(i: int, grow: = 1.0, st: = State.WHOLE, spill_yaw: = 0.0) -> Transform3D:
	var sp: HescoPlan.Spot = plan.spots[i]
	var b: = Basis(Vector3.UP, sp.yaw + sp.turn) * Basis.from_scale(Vector3(1.0, sp.rise, ALONG_K))
	if st == State.BURST:
		b = Basis(Vector3.UP, spill_yaw)
	else:
		b = Basis(Vector3(1, 0, 0), sp.lean.x) * Basis(Vector3(0, 0, 1), sp.lean.y) * b
	b = b.scaled(Vector3(1.0, clampf(grow, 0.02, 1.0), 1.0))
	var along: = Vector3(sin(sp.yaw), 0.0, cos(sp.yaw))
	var across: = Vector3(along.z, 0.0, - along.x)
	var at: = sp.at + along * sp.nudge.x + across * sp.nudge.y
	return Transform3D(b, at)


func _custom(i: int, st: int) -> Color:
	var sp: HescoPlan.Spot = plan.spots[i]
	var scorch: = 0.0
	if st == State.HIT:
		scorch = 0.3
	elif st == State.BURST:
		scorch = 0.75
	if ruin:
		scorch = minf(scorch + 0.35, 1.0)
	return Color(sp.seed, scorch, 0.0, 0.0)



func show_build(frac: float) -> void :
	if built or _root == null:
		return
	var n: = _build_order.size()
	var blocks_part: = 0.82
	var at: = clampf(frac / blocks_part, 0.0, 1.0) * float(n)
	for j in n:
		var i: int = _build_order[j]
		var g: = clampf((at - float(j)) / 1.6, 0.0, 1.0)
		if absf(g - _grow_seen[i]) < 0.01:
			continue
		_grow_seen[i] = g
		var sp: HescoPlan.Spot = plan.spots[i]
		var pool: Pool = _pools.get(_pk(sp.kind, State.WHOLE, sp.tex))
		if pool == null:
			continue
		if g <= 0.0:
			pool.drop(i)
		else:
			pool.put(i, _block_xf(i, lerpf(0.12, 1.0, g)), _custom(i, State.WHOLE))
	var late: = clampf((frac - blocks_part) / (1.0 - blocks_part), 0.0, 1.0)
	_show_bags(late > 0.05)
	for nd in _nets:
		nd.visible = late > 0.4
	for g in _props:
		g.visible = late > 0.55
	if _antenna != null:
		_antenna.visible = late > 0.7



func raise() -> void :
	if built:
		return
	built = true
	if _root == null:
		_build_root()
	for i in plan.spots.size():
		_set_state(i, _state[i], Vector3.ZERO, true)
		if plan.spots[i].wire:
			_put_top_wire(i)
	_show_bags(true)
	for nd in _nets:
		nd.visible = true
	for g in _props:
		g.visible = true
	if _antenna != null:
		_antenna.visible = true
	for w: Dictionary in _ground_wire:
		_put_ground_wire(w)
	_crates_shown = -1
	if fob != null and fob.has_method("ammo_fraction"):
		poll_stock(float(fob.call("ammo_fraction")))
	_register()




func _lay_nets(_box: AABB) -> void :
	var net: = part("camo_net")
	var poles: = part("camo_poles")
	if net == null:
		return
	var mat: = net_mat(_style)
	var pole_mat: = plain_mat(Color(0.2, 0.21, 0.17), 0.65, 0.4, _style)
	for k in plan.nets.size():
		var e: Array = plan.nets[k]
		var holder: = Node3D.new()
		holder.name = "Net%d" % k
		_root.add_child(holder)
		holder.position = e[0]

		holder.rotation.y = PI if k % 2 == 1 else 0.0
		var ext: Vector2 = e[1]
		holder.scale = Vector3(ext.x / HescoPlan.NET_CANOPY.x, NET_K.y, ext.y / HescoPlan.NET_CANOPY.y)
		var mi: = MeshInstance3D.new()
		mi.mesh = net
		var m: = mat.duplicate() as ShaderMaterial
		mi.material_override = m
		mi.custom_aabb = net.get_aabb().grow(0.6)
		holder.add_child(mi)
		_net_mats.append(m)
		if poles != null:
			var pm: = MeshInstance3D.new()
			pm.mesh = poles
			pm.material_override = pole_mat
			holder.add_child(pm)
		holder.visible = false
		_nets.append(holder)

	for e: Array in plan.small_nets:
		var holder2: = Node3D.new()
		holder2.name = "PitNet"
		_root.add_child(holder2)
		holder2.position = e[0]
		holder2.rotation.y = float(e[1])
		holder2.scale = e[2]
		var mi2: = MeshInstance3D.new()
		mi2.mesh = net
		var m2: = mat.duplicate() as ShaderMaterial
		mi2.material_override = m2
		mi2.custom_aabb = net.get_aabb().grow(0.6)
		holder2.add_child(mi2)
		_net_mats.append(m2)
		if poles != null:
			var pm2: = MeshInstance3D.new()
			pm2.mesh = poles
			pm2.material_override = pole_mat
			holder2.add_child(pm2)
		holder2.visible = false
		_nets.append(holder2)




func _lay_pallets_and_crates(box: AABB) -> void :
	var crate: = part("ammo_box")
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(centre.x * 10.0), roundi(centre.z * 10.0))) ^ 20817
	var pallet_pool: = Pool.new(_root, _pallet_mesh(), plain_mat(Color(0.42, 0.33, 0.22), 0.92, 0.0, _style), 
		plan.pallets.size(), true, "Pallets", box)
	_pools["pallet"] = pallet_pool
	for k in plan.pallets.size():
		var pe: Array = plan.pallets[k]
		pallet_pool.put(k, Transform3D(Basis(Vector3.UP, float(pe[1])), pe[0]), Color(rng.randf(), 0, 0, 0))
	pallet_pool.mmi.visible = false
	if crate == null:
		return
	var cap: = plan.pallets.size() * HescoPlan.CRATES_A_PALLET
	_pools["crate0"] = Pool.new(_root, crate, box_mat(false, _style), cap, false, "Crates", box)
	_pools["crate1"] = Pool.new(_root, crate, box_mat(true, _style), cap, false, "CratesWood", box)
	var csz: = Vector3(1.254, 0.293, 0.645) * CRATE_K
	var per_layer: = 2
	var layers: = HescoPlan.CRATES_A_PALLET / per_layer


	var order: Array[int] = []
	var under: Array[int] = []
	var open: Array[int] = []
	for k in plan.pallets.size():
		if (plan.pallets[k] as Array).size() > 2 and bool(plan.pallets[k][2]):
			open.append(k)
		else:
			under.append(k)
	var ui: = 0
	var oi: = 0
	while ui < under.size() or oi < open.size():
		if oi < open.size() and (ui >= under.size() or ui * open.size() >= oi * under.size()):
			order.append(open[oi])
			oi += 1
		else:
			order.append(under[ui])
			ui += 1
	for layer in layers:
		for k in order:
			var pe: Array = plan.pallets[k]
			var b: = Basis(Vector3.UP, float(pe[1]))
			for c in per_layer:
				var off: = Vector3(0.0, PALLET.y + float(layer) * csz.y, (float(c) - 0.5) * (csz.z + 0.02))

				var yaw: = rng.randf_range(-0.025, 0.025) + (PI if rng.randf() < 0.5 else 0.0)
				var cb: = (b * Basis(Vector3.UP, yaw)).scaled(Vector3.ONE * CRATE_K)
				var at: Vector3 = pe[0] + b * (off + Vector3(rng.randf_range(-0.015, 0.015), 0.0, rng.randf_range(-0.01, 0.01)))
				_crate_rows.append([Transform3D(cb, at), rng.randf() < 0.28, rng.randf()])



static var _pallet: ArrayMesh = null


static func _pallet_mesh() -> ArrayMesh:
	if _pallet != null:
		return _pallet
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var hx: = PALLET.x * 0.5
	var hz: = PALLET.z * 0.5
	for k in 3:
		var z: = lerpf( - hz + 0.05, hz - 0.05, float(k) / 2.0)
		_cube(st, Vector3(0.0, 0.045, z), Vector3(PALLET.x, 0.09, 0.09))
	for k in 7:
		var x: = lerpf( - hx + 0.06, hx - 0.06, float(k) / 6.0)
		_cube(st, Vector3(x, 0.11, 0.0), Vector3(0.12, 0.022, PALLET.z))
	_pallet = st.commit()
	return _pallet


static func _cube(st: SurfaceTool, c: Vector3, s: Vector3) -> void :
	var h: = s * 0.5
	var faces: = [
		[Vector3(1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1)], 
		[Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1)], 
		[Vector3(0, 1, 0), Vector3(0, 0, 1), Vector3(1, 0, 0)], 
		[Vector3(0, -1, 0), Vector3(0, 0, -1), Vector3(1, 0, 0)], 
		[Vector3(0, 0, 1), Vector3(0, 1, 0), Vector3(-1, 0, 0)], 
		[Vector3(0, 0, -1), Vector3(0, 1, 0), Vector3(1, 0, 0)], 
	]
	for f: Array in faces:
		var n: Vector3 = f[0]
		var u: Vector3 = f[1]
		var v: Vector3 = f[2]
		var o: = c + n * Vector3(h.x, h.y, h.z).dot(n.abs())
		var du: = u * Vector3(h.x, h.y, h.z).dot(u.abs())
		var dv: = v * Vector3(h.x, h.y, h.z).dot(v.abs())
		var p: = [o - du - dv, o + du - dv, o + du + dv, o - du + dv]

		for idx in [0, 2, 1, 0, 3, 2]:
			st.set_normal(n)
			st.set_uv(Vector2(p[idx].x + p[idx].y, p[idx].z + p[idx].y))
			st.add_vertex(p[idx])





const DRUM_COLS: = [Color(0.27, 0.29, 0.2), Color(0.33, 0.33, 0.24), Color(0.36, 0.22, 0.13), Color(0.22, 0.27, 0.31)]
const CAN_COLS: = [Color(0.29, 0.31, 0.21), Color(0.52, 0.45, 0.32), Color(0.24, 0.26, 0.19)]

const WOOD: = Color(0.31, 0.25, 0.19)
var _props: Array[GeometryInstance3D] = []




func _lay_props(box: AABB) -> void :
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(centre.x * 10.0), roundi(centre.z * 10.0))) ^ 31354
	var drums: Array = []
	var cans: Array = []
	var gens: Array = []
	var cartons: Array = []
	for e: Array in plan.drums:
		var at: Vector3 = e[0]
		var yaw: = float(e[1])
		match int(e[2]):
			0:
				drums.append([Transform3D(Basis(Vector3.UP, yaw), at), DRUM_COLS[rng.randi() % DRUM_COLS.size()]])
			2:
				var lying: = Basis(Vector3.UP, yaw) * Basis(Vector3(0, 0, 1), PI * 0.5)
				drums.append([Transform3D(lying, at + Vector3(0.0, DRUM_R, 0.0)), DRUM_COLS[rng.randi() % DRUM_COLS.size()]])
			3:
				gens.append([Transform3D(Basis(Vector3.UP, yaw), at), Color(0.3, 0.32, 0.22)])
			4:
				var tone: = rng.randf_range(0.85, 1.08)
				cartons.append([Transform3D(Basis(Vector3.UP, yaw), at), 
					Color(0.62 * tone, 0.52 * tone, 0.36 * tone) if rng.randf() < 0.75 else Color(0.36, 0.4, 0.3)])
			_:
				cans.append([Transform3D(Basis(Vector3.UP, yaw), at), CAN_COLS[rng.randi() % CAN_COLS.size()]])
	_static_mm("Drums", _drum_mesh(), drums, plain_mat(Color(1, 1, 1), 0.72, 0.25, _style), true, box)
	_static_mm("Cans", _can_mesh(), cans, plain_mat(Color(1, 1, 1), 0.65, 0.2, _style), true, box)
	_static_mm("Generator", _gen_mesh(), gens, plain_mat(Color(1, 1, 1), 0.6, 0.35, _style), true, box)
	_static_mm("Cartons", _carton_mesh(), cartons, plain_mat(Color(1, 1, 1), 0.95, 0.0, _style), true, box)

	var boards: Array = []
	for e: Array in plan.boards:
		var a: Vector3 = e[0]
		var b: Vector3 = e[1]
		var d: = b - a
		d.y = 0.0
		var length: = d.length()
		if length < 0.5:
			continue
		var dir: = d / length
		var yaw: = atan2(dir.x, dir.z)
		var n: = int(floor(length / 1.02))
		for i in n:
			var at: = a + dir * (0.51 + float(i) * 1.02) + dir.cross(Vector3.UP) * rng.randf_range(-0.06, 0.06)
			var tw: = rng.randf_range(-0.05, 0.05)
			var shade: = rng.randf_range(0.78, 1.12)
			boards.append([Transform3D(Basis(Vector3.UP, yaw + tw), at), 
				Color(WOOD.r * shade, WOOD.g * shade, WOOD.b * shade * rng.randf_range(0.95, 1.05))])


	var board_mat: = plain_mat(Color(1, 1, 1), 0.9, 0.0, _style).duplicate() as ShaderMaterial
	board_mat.set_shader_parameter("catch_amount", 0.12 if _style == "snow" else 0.08)
	_static_mm("Boards", _board_mesh(), boards, board_mat, false, box)

	for v in 3:
		var m: = part("wire_top_%d" % v)
		if m == null:
			continue
		var xs: Array = []
		for k in plan.coils.size():
			if k % 3 != v:
				continue
			var e: Array = plan.coils[k]
			xs.append([Transform3D(Basis(Vector3.UP, float(e[1])), e[0]), Color(1, 1, 1)])
		_static_mm("Coils%d" % v, m, xs, wire_mat(), false, box, false)

	var crate: = part("ammo_box")
	if crate != null:
		var pc0: Array = []
		var pc1: Array = []
		for k in plan.pit_crates.size():
			var e: Array = plan.pit_crates[k]
			var xf: = Transform3D(Basis(Vector3.UP, float(e[1])).scaled(Vector3.ONE * CRATE_K), e[0])
			(pc1 if k % 3 == 2 else pc0).append([xf, Color(1, 1, 1)])
		_static_mm("PitCrates", crate, pc0, box_mat(false, _style), false, box, false)
		_static_mm("PitCratesWood", crate, pc1, box_mat(true, _style), false, box, false)
	for g in _props:
		g.visible = false



func _static_mm(name: String, mesh: Mesh, rows: Array, mat: ShaderMaterial, shadows: bool, box: AABB, 
		colours: = true) -> void :
	if mesh == null or rows.is_empty():
		return
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = colours
	mm.mesh = mesh
	mm.instance_count = rows.size()
	for k in rows.size():
		mm.set_instance_transform(k, rows[k][0])
		if colours:


			mm.set_instance_color(k, (rows[k][1] as Color).srgb_to_linear())
	var mmi: = MultiMeshInstance3D.new()
	mmi.name = name
	mmi.multimesh = mm
	var m: = mat
	if colours:
		m = mat.duplicate() as ShaderMaterial
		m.set_shader_parameter("use_color", true)
	mmi.material_override = m
	mmi.custom_aabb = box
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows\
	else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_root.add_child(mmi)
	_props.append(mmi)


const DRUM_R: = 0.29
const DRUM_H: = 0.88
static var _drum: ArrayMesh = null
static var _can: ArrayMesh = null
static var _board: ArrayMesh = null



static func _drum_mesh() -> ArrayMesh:
	if _drum != null:
		return _drum
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg: = 16

	var prof: Array = [[0.0, DRUM_R - 0.012], [0.02, DRUM_R], [0.27, DRUM_R], [0.285, DRUM_R + 0.012], 
		[0.3, DRUM_R], [0.58, DRUM_R], [0.595, DRUM_R + 0.012], [0.61, DRUM_R], [DRUM_H - 0.02, DRUM_R], 
		[DRUM_H, DRUM_R - 0.006]]
	for j in prof.size() - 1:
		var h0: = float(prof[j][0])
		var r0: = float(prof[j][1])
		var h1: = float(prof[j + 1][0])
		var r1: = float(prof[j + 1][1])
		for i in seg:
			var a0: = TAU * float(i) / float(seg)
			var a1: = TAU * float(i + 1) / float(seg)
			var p00: = Vector3(cos(a0) * r0, h0, sin(a0) * r0)
			var p10: = Vector3(cos(a1) * r0, h0, sin(a1) * r0)
			var p01: = Vector3(cos(a0) * r1, h1, sin(a0) * r1)
			var p11: = Vector3(cos(a1) * r1, h1, sin(a1) * r1)
			var n0: = Vector3(cos(a0), 0.0, sin(a0))
			var n1: = Vector3(cos(a1), 0.0, sin(a1))

			_tri(st, p00, p10, p01, n0, n1, n0)
			_tri(st, p10, p11, p01, n1, n1, n0)

	var top: = DRUM_H - 0.02
	for i in seg:
		var a0: = TAU * float(i) / float(seg)
		var a1: = TAU * float(i + 1) / float(seg)
		var r: = DRUM_R - 0.01
		_tri(st, Vector3(0, top, 0), Vector3(cos(a0) * r, top, sin(a0) * r), Vector3(cos(a1) * r, top, sin(a1) * r), 
			Vector3.UP, Vector3.UP, Vector3.UP)
	_drum = st.commit()
	return _drum


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, na: Vector3, nb: Vector3, nc: Vector3) -> void :
	st.set_normal(na)
	st.set_uv(Vector2(a.x + a.z, a.y))
	st.add_vertex(a)
	st.set_normal(nb)
	st.set_uv(Vector2(b.x + b.z, b.y))
	st.add_vertex(b)
	st.set_normal(nc)
	st.set_uv(Vector2(c.x + c.z, c.y))
	st.add_vertex(c)



static func _can_mesh() -> ArrayMesh:
	if _can != null:
		return _can
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cube(st, Vector3(0.0, 0.215, 0.0), Vector3(0.165, 0.43, 0.345))
	for k in 3:
		_cube(st, Vector3(0.0, 0.455, -0.1 + float(k) * 0.1), Vector3(0.035, 0.05, 0.02))


	_cube(st, Vector3(0.0, 0.487, 0.0), Vector3(0.03, 0.012, 0.24))
	_cube(st, Vector3(0.0, 0.46, 0.15), Vector3(0.05, 0.06, 0.05))
	_can = st.commit()
	return _can



static var _gen: ArrayMesh = null
static var _carton: ArrayMesh = null


static func _gen_mesh() -> ArrayMesh:
	if _gen != null:
		return _gen





	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in [-0.36, 0.36]:
		_cube(st, Vector3(0.0, 0.045, z), Vector3(1.5, 0.09, 0.08))
	for x in [-0.65, 0.0, 0.65]:
		_cube(st, Vector3(x, 0.035, 0.0), Vector3(0.06, 0.07, 0.8))
	_cube(st, Vector3(0.0, 0.495, 0.0), Vector3(1.32, 0.82, 0.78))
	_cube(st, Vector3(0.0, 0.92, 0.0), Vector3(1.38, 0.04, 0.84))
	for x in [-0.655, 0.655]:
		for z in [-0.385, 0.385]:
			_cube(st, Vector3(x, 0.5, z), Vector3(0.04, 0.82, 0.04))
	for z in [-0.395, 0.395]:
		for k in 6:
			_cube(st, Vector3(0.35, 0.35 + float(k) * 0.07, z), Vector3(0.46, 0.025, 0.03))
	_cube(st, Vector3(-0.665, 0.6, 0.0), Vector3(0.02, 0.32, 0.42))
	for z in [-0.1, 0.1]:
		_cube(st, Vector3(-0.68, 0.66, z), Vector3(0.02, 0.04, 0.04))
	_cube(st, Vector3(0.67, 0.5, 0.0), Vector3(0.03, 0.6, 0.62))
	for k in 7:
		_cube(st, Vector3(0.69, 0.5, -0.27 + float(k) * 0.09), Vector3(0.015, 0.56, 0.02))
	_cube(st, Vector3(-0.42, 1.12, 0.22), Vector3(0.07, 0.42, 0.07))
	_cube(st, Vector3(-0.42, 1.345, 0.22), Vector3(0.1, 0.02, 0.1))
	for x in [-0.3, 0.3]:
		_cube(st, Vector3(x, 0.995, 0.0), Vector3(0.04, 0.13, 0.04))
	_cube(st, Vector3(0.0, 1.07, 0.0), Vector3(0.66, 0.035, 0.035))
	_cube(st, Vector3(0.3, 0.96, -0.22), Vector3(0.1, 0.05, 0.1))
	_gen = st.commit()
	return _gen



static func _carton_mesh() -> ArrayMesh:
	if _carton != null:
		return _carton
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_cube(st, Vector3(0.0, 0.14, 0.0), Vector3(0.44, 0.28, 0.31))
	_carton = st.commit()
	return _carton



static func _board_mesh() -> ArrayMesh:
	if _board != null:
		return _board
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in [-0.36, 0.36]:
		_cube(st, Vector3(x, 0.025, 0.0), Vector3(0.07, 0.07, 1.0))
	for k in 4:
		_cube(st, Vector3(0.0, 0.075, -0.375 + float(k) * 0.25), Vector3(1.0, 0.03, 0.19))
	_board = st.commit()
	return _board



func poll_stock(frac: float) -> void :
	if not built or _crate_rows.is_empty() or ruin:
		return
	var n: = _crate_rows.size()
	var want: = int(round(clampf(frac, 0.0, 1.0) * float(n)))
	if frac > 0.015 and want == 0:
		want = 1
	if want == _crates_shown:
		return
	_crates_shown = want
	var p0: Pool = _pools.get("crate0")
	var p1: Pool = _pools.get("crate1")
	if p0 == null or p1 == null:
		return
	p0.clear()
	p1.clear()
	for k in want:
		var row: Array = _crate_rows[k]
		(p1 if bool(row[1]) else p0).put(k, row[0], Color(float(row[2]), 0.0, 0.0, 0.0))
	var pallets: Pool = _pools.get("pallet")
	if pallets != null:
		pallets.mmi.visible = true



func crates_shown() -> int:
	return maxi(_crates_shown, 0)


func crate_capacity() -> int:
	return _crate_rows.size()


var _bag_mmis: Array[MultiMeshInstance3D] = []

var bags_laid: = 0


func _lay_bags(box: AABB) -> void :
	var ms: = TrenchBags.meshes_wall() if not UserArgs.args.has("--hfbagslite") else TrenchBags.meshes_lite()
	if ms.is_empty():
		return
	var per: Array = []
	per.resize(ms.size())
	for i in ms.size():
		per[i] = []



	for bg: HescoPlan.Bags in plan.bags:
		for e: Array in BagWall.lay(bg.line, bg.courses, bg.rows, bg.seed, bg.closed, _style):
			(per[int(e[0]) % ms.size()] as Array).append([e[1], e[2]])
	var mat: = TrenchBags.material_own()
	for i in ms.size():
		var xs: Array = per[i]
		if xs.is_empty():
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D

		mm.use_custom_data = true
		mm.mesh = ms[i]
		mm.instance_count = xs.size()
		for k in xs.size():
			mm.set_instance_transform(k, xs[k][0])
			mm.set_instance_custom_data(k, xs[k][1])
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "Bags%d" % i
		mmi.multimesh = mm
		mmi.material_override = mat
		mmi.custom_aabb = box
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mmi.visible = false
		_root.add_child(mmi)
		_bag_mmis.append(mmi)
		bags_laid += xs.size()


func _show_bags(on: bool) -> void :
	for m in _bag_mmis:
		m.visible = on


func _lay_antenna() -> void :
	var mesh: = part("antenna")
	if mesh == null:
		return
	_antenna = Node3D.new()
	_antenna.name = "Antenna"
	_root.add_child(_antenna)
	_antenna.position = plan.antenna
	_antenna.scale = Vector3.ONE * plan.antenna_k

	_antenna.rotation.y = fposmod(centre.x * 0.37 + centre.z * 0.71, TAU)
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	var mats: = antenna_mats(_style)
	for s in mini(mesh.get_surface_count(), mats.size()):
		mi.set_surface_override_material(s, mats[s])
	_antenna.add_child(mi)
	_antenna.visible = false




func _lay_wire(box: AABB) -> void :
	var mat: = wire_mat()
	for v in 4:
		var m: = part("wire_ground_%d" % v)
		if m != null:
			_pools["wg%d" % v] = Pool.new(_root, m, mat, 64, false, "WireGround%d" % v, box)
	for v in 3:
		var m: = part("wire_top_%d" % v)
		if m != null:
			_pools["wt%d" % v] = Pool.new(_root, m, mat, plan.spots.size(), false, "WireTop%d" % v, box)
	var seg: = 3.0
	var k: = 0
	for line: Array in plan.wire_lines:
		var a: Vector3 = line[0]
		var b: Vector3 = line[1]
		var d: = b - a
		var length: = d.length()
		if length < 0.6:
			continue
		var n: = maxi(1, int(ceil(length / seg)))
		var dir: = d / length
		for i in n:
			var t0: = float(i) / float(n)
			var t1: = float(i + 1) / float(n)
			var mid: = a.lerp(b, (t0 + t1) * 0.5)
			var h: = hash(Vector2i(roundi((centre.x + mid.x) * 4.0), roundi((centre.z + mid.z) * 4.0)))

			var yaw: = atan2( - dir.z, dir.x)
			yaw += float((h >> 4) % 100 - 50) * 0.0012
			var flip: = (h >> 9) % 2 == 1
			var basis: = Basis(Vector3.UP, yaw + (PI if flip else 0.0))
			var scale_x: = (length / float(n)) / 3.2 + 0.04
			_ground_wire.append({"id": k, "at": mid, "basis": basis * Basis.from_scale(Vector3(scale_x, 1.0, 1.0)), 
				"v": h % 4, "len": length / float(n), "dir": dir, "cut": false, "box": -1})
			k += 1


func _put_ground_wire(w: Dictionary) -> void :
	var pool: Pool = _pools.get("wg%d" % int(w.v))
	if pool != null and not bool(w.cut):
		pool.put(int(w.id), Transform3D(w.basis, w.at))


func _put_top_wire(i: int) -> void :
	var sp: HescoPlan.Spot = plan.spots[i]
	var v: = int(sp.seed * 1000.0) % 3
	var pool: Pool = _pools.get("wt%d" % v)
	if pool == null:
		return
	var along: = Vector3(sin(sp.yaw), 0.0, cos(sp.yaw))
	var yaw: = atan2( - along.z, along.x)
	var top: = HescoPlan.height_of(sp.kind) - 0.06
	pool.put(i, Transform3D(Basis(Vector3.UP, yaw + (PI if sp.seed > 0.5 else 0.0)), sp.at + Vector3(0.0, top, 0.0)))
	_top_wire[i] = v


func _drop_top_wire(i: int) -> void :
	if not _top_wire.has(i):
		return
	var pool: Pool = _pools.get("wt%d" % int(_top_wire[i]))
	if pool != null:
		pool.drop(i)
	_top_wire.erase(i)




func _register() -> void :
	var arena = game.get("arena") if game != null else null
	if arena == null:
		return
	_registered = true
	_runs.clear()
	for wall in 6:
		_runs_of_wall(wall)
	for r: Dictionary in _runs:
		_register_run(r)
	var opts: = {"walk": true, "slots": true, "dress": false, "fixed": true, "lift": lift}

	var solid: = {"walk": true, "slots": false, "dress": false, "fixed": true, "sight": false, "body": false, "lift": lift}



	for bg: HescoPlan.Bags in plan.bags:
		var h: = BagWall.height(bg.courses)
		var t: = BagWall.thick(bg.rows)
		var legs: Array = bg.legs()
		for i in legs.size():
			var a: Vector3 = legs[i][0]
			var b: Vector3 = legs[i][1]
			var d: = b - a
			d.y = 0.0
			var length: = d.length()
			if length < 0.2:
				continue
			var dir: = d / length
			var s0: = 0.0 if ( not bg.closed and i == 0) else t * 0.5
			var s1: = length if ( not bg.closed and i == legs.size() - 1) else length + t * 0.5
			var mid: = a + dir * ((s0 + s1) * 0.5)
			var size: = Vector3(absf(dir.x) * (s1 - s0) + absf(dir.z) * t + 0.01, h, 
				absf(dir.z) * (s1 - s0) + absf(dir.x) * t + 0.01)
			_add(arena, mid, size, opts if bg.cover else solid)
	for pe: Array in plan.pallets:
		_add(arena, pe[0], Vector3(PALLET.x + 0.1, 0.9, PALLET.z + 0.1), solid)
	_add(arena, plan.antenna, Vector3(0.9, 2.0, 0.9) * maxf(plan.antenna_k, 0.8), solid)

	for e: Array in plan.drums:
		if int(e[2]) == 0:
			_add(arena, e[0], Vector3(DRUM_R * 2.1, DRUM_H, DRUM_R * 2.1), solid)
		elif int(e[2]) == 3:
			_add(arena, e[0], Vector3(1.5, 1.1, 1.5), solid)

	for w: Dictionary in _ground_wire:
		_register_wire(arena, w)

	if arena.has_method("settle_ground"):
		var skirt: Array = []
		for r: Dictionary in _runs:
			if int(r.box) >= 0 and _rects.has(int(r.box)):
				var rr: Rect2 = _rects[int(r.box)]
				skirt.append({"center": Vector3(rr.get_center().x, centre.y, rr.get_center().y), 
					"size": Vector3(rr.size.x, 1.0, rr.size.y)})
		if not lift:


			arena.settle_ground(skirt, 0.55, WALL_DIRT)
			var field = arena.get("settle")
			if field != null:
				for pr: Array in plan.paths:
					field.stamp_path(centre + (pr[0] as Vector3), centre + (pr[1] as Vector3))


func _add(arena, local_mid: Vector3, size: Vector3, opts: Dictionary) -> int:
	var at: = Vector3(centre.x + local_mid.x, centre.y if lift else 0.0, centre.z + local_mid.z)
	var id: int = arena.add_box(at, size, null, opts)
	if id >= 0:
		_boxes.append(id)
		_rects[id] = Rect2(at.x - size.x * 0.5, at.z - size.z * 0.5, size.x, size.z)
	return id


func _register_wire(arena, w: Dictionary) -> void :
	var dir: Vector3 = w.dir
	var length: = float(w.len)
	var size: = Vector3(absf(dir.x) * length + absf(dir.z) * 0.7 + 0.05, 0.55, absf(dir.z) * length + absf(dir.x) * 0.7 + 0.05)
	w.box = _add(arena, w.at, size, {"walk": true, "slots": false, "dress": false, "fixed": true, "sight": false, 
		"body": false, "lift": lift})


func _runs_of_wall(wall: int) -> void :
	var idx: Array = []
	for i in plan.spots.size():
		if plan.spots[i].wall == wall and _state[i] != State.BURST:
			idx.append([plan.spots[i].slot, i])
	idx.sort_custom(_by_first_two)
	var cur: Array[int] = []
	var last_slot: = -99
	var last_kind: = -1
	for e: Array in idx:
		var slot: int = e[0]
		var i: int = e[1]
		var kind: = plan.spots[i].kind
		if not cur.is_empty() and (slot != last_slot + 1 or kind != last_kind):
			_runs.append({"spots": cur, "box": -1, "wall": wall})
			cur = []
		cur.append(i)
		last_slot = slot
		last_kind = kind
	if not cur.is_empty():
		_runs.append({"spots": cur, "box": -1, "wall": wall})


func _register_run(r: Dictionary) -> void :
	var arena = game.get("arena") if game != null else null
	if arena == null:
		return
	var spots: Array[int] = r.spots
	var a: Vector3 = plan.spots[spots[0]].at
	var b: Vector3 = plan.spots[spots[spots.size() - 1]].at
	var d: = b - a
	var h: = HescoPlan.height_of(plan.spots[spots[0]].kind)
	var f: = HescoPlan.FOOT
	var size: = Vector3(absf(d.x) + f, h, absf(d.z) + f)
	r.box = _add(arena, (a + b) * 0.5, size, {"walk": true, "slots": true, "dress": false, "fixed": true, 
		"sight": true, "lift": lift})

	if int(r.box) >= 0 and h > HescoPlan.MED_H + 0.1:
		(arena.boxes[int(r.box)] as Dictionary)["hesco_tall"] = true


func _drop_box(id: int, out: Array) -> void :
	var arena = game.get("arena") if game != null else null
	if arena == null or id < 0:
		return
	var gone: Rect2 = arena.remove_box(id)
	_boxes.erase(id)
	_rects.erase(id)
	if out != null:
		out.append({"box": id, "rect": gone})






static func blast_all(g: Node, at: Vector3, radius: float, power: float, ramming: bool) -> Array:
	var out: Array = []
	if live.is_empty():
		return out
	for h in live.duplicate():
		var hf: = h as HescoFob
		if hf == null or hf._root == null or not is_instance_valid(hf._root):
			live.erase(h)
			continue
		if hf.game != g:
			continue
		hf.blast(at, radius, power, ramming, out)
	return out


func blast(at: Vector3, radius: float, power: float, ramming: bool, out: Array) -> void :
	if not built or radius <= 0.0 or power <= 0.0 or ramming:
		return
	var lp: = at - Vector3(centre.x, centre.y if lift else 0.0, centre.z)
	if absf(lp.x) > plan.reach() + radius + 1.0 or absf(lp.z) > plan.reach() + radius + 1.0:
		return

	if lp.y < -0.8 or lp.y > radius + 2.0:
		return
	var half: = HescoPlan.FOOT * 0.5
	var burst_now: Array[int] = []
	for i in plan.spots.size():
		if _state[i] == State.BURST:
			continue
		var sp: HescoPlan.Spot = plan.spots[i]
		var h: = HescoPlan.height_of(sp.kind)
		var dx: = maxf(absf(lp.x - sp.at.x) - half, 0.0)
		var dz: = maxf(absf(lp.z - sp.at.z) - half, 0.0)
		var dy: = maxf(lp.y - h, 0.0)
		var d: = sqrt(dx * dx + dy * dy + dz * dz)
		var reach: = radius * REACH_K
		if d >= reach:
			continue
		var f: = 1.0 - d / reach
		_hp[i] -= power * BLOCK_K[sp.kind] * f * sqrt(f)
		var now: = State.WHOLE
		if _hp[i] <= 0.0:
			now = State.BURST
		elif _hp[i] <= HIT_AT:
			now = State.HIT
		if now <= _state[i]:
			continue
		_set_state(i, now, lp)
		if now == State.BURST:
			burst_now.append(i)
			bursts += 1
		else:
			dents += 1
	if not burst_now.is_empty():
		_rerun(burst_now, out)
		for i in burst_now:
			_burst_fx(i, lp)

	for w: Dictionary in _ground_wire:
		if bool(w.cut):
			continue
		var wp: Vector3 = w.at
		if Vector2(lp.x - wp.x, lp.z - wp.z).length() < radius * 0.45 + 0.6 and lp.y < 2.0:
			w.cut = true
			var pool: Pool = _pools.get("wg%d" % int(w.v))
			if pool != null:
				pool.drop(int(w.id))
			if int(w.box) >= 0:
				_drop_box(int(w.box), out)
				w.box = -1



func _set_state(i: int, st: int, from: Vector3, force: = false) -> void :
	var was: = _state[i]
	if st == was and not force:
		return
	var sp: HescoPlan.Spot = plan.spots[i]
	for s in 3:
		if s != st:
			var p: Pool = _pools.get(_pk(sp.kind, s, sp.tex))
			if p != null:
				p.drop(i)
	_state[i] = st
	var spill: = 0.0
	if st == State.BURST:
		var away: = Vector2(sp.at.x - from.x, sp.at.z - from.z)
		if away.length() < 0.05:
			away = Vector2(sp.at.x, sp.at.z)
		away = away.normalized()
		spill = atan2( - away.y, away.x)
		_drop_top_wire(i)
	var pool: Pool = _pools.get(_pk(sp.kind, st, sp.tex))
	if pool != null:
		pool.put(i, _block_xf(i, 1.0, st, spill), _custom(i, st))



func _rerun(gone: Array[int], out: Array) -> void :
	if not _registered:
		return
	var walls: = {}
	for i in gone:
		walls[plan.spots[i].wall] = true
	var kept: Array = []
	for r: Dictionary in _runs:
		if walls.has(int(r.wall)):
			_drop_box(int(r.box), out)
		else:
			kept.append(r)
	_runs = kept
	var before: = _runs.size()
	for wall: int in walls.keys():
		_runs_of_wall(wall)
	for k in range(before, _runs.size()):
		var r: Dictionary = _runs[k]
		_register_run(r)
		if int(r.box) >= 0 and _rects.has(int(r.box)):
			out.append({"box": int(r.box), "rect": _rects[int(r.box)]})




func _burst_fx(i: int, from: Vector3) -> void :
	if game == null or _root == null:
		return
	var sp: HescoPlan.Spot = plan.spots[i]
	var at: = centre + sp.at + Vector3(0.0, HescoPlan.height_of(sp.kind) * 0.5, 0.0)
	var away: = (sp.at - from)
	away.y = 0.0
	away = away.normalized() if away.length() > 0.05 else Vector3.FORWARD
	if game.has_method("spawn_dust"):
		game.spawn_dust(at, away + Vector3.UP * 0.7, 9, 1.8, 3.0)
	var fx: = BlockHitFX.of(game)
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(roundi(at.x * 4.0), roundi(at.y * 4.0), roundi(at.z * 4.0)))
	if fx != null and fx.debris != null:
		var finish: = 3 if _style == "desert" else 7
		var side: = away.cross(Vector3.UP).normalized()
		for e: Array in [[BlockDebris.Shape.GRAVEL, 14], [BlockDebris.Shape.LUMP, 9]]:
			var shape: int = e[0]
			for _j in int(e[1]):
				var cone: = rng.randf_range(0.0, 0.9)
				var ang: = rng.randf() * TAU
				var dir: = (away + (side * cos(ang) + Vector3.UP * sin(ang)) * cone).normalized()
				var vel: = dir * rng.randf_range(3.0, 9.0) + Vector3(0.0, rng.randf_range(1.5, 4.5), 0.0)
				var p: = at + Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.5, 0.5), rng.randf_range(-0.6, 0.6))
				fx.debris.throw(shape, p, vel, BlockDebris._size_of(shape, rng) * 0.9, finish, rng.randi() % 32, rng, 1.3)
	_throw_shards(at, away, rng)


func _throw_shards(at: Vector3, away: Vector3, rng: RandomNumberGenerator) -> void :
	var mat: ShaderMaterial = null
	for k in _mats.keys():
		if String(k).begins_with("block:0:"):
			mat = _mats[k]
			break
	if mat == null:
		return
	for j in rng.randi_range(2, 4):
		var mesh: = part("hesco_shard_%d" % (rng.randi() % 4))
		if mesh == null:
			continue
		var mi: = MeshInstance3D.new()
		mi.mesh = mesh
		mi.material_override = _shard_mat(mat)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_root.add_child(mi)
		mi.global_position = at + Vector3(rng.randf_range(-0.4, 0.4), rng.randf_range(0.0, 0.5), rng.randf_range(-0.4, 0.4))
		var v: = (away + Vector3(rng.randf_range(-0.6, 0.6), 0.0, rng.randf_range(-0.6, 0.6))).normalized()\
		* rng.randf_range(2.5, 6.5) + Vector3(0.0, rng.randf_range(3.0, 6.5), 0.0)
		var spin: = Vector3(rng.randf_range(-9, 9), rng.randf_range(-6, 6), rng.randf_range(-9, 9))
		var ground: = (centre.y if lift else 0.0) + 0.03
		var y0: = mi.global_position.y - ground

		var tl: = (v.y + sqrt(v.y * v.y + 2.0 * 9.8 * maxf(y0, 0.0))) / 9.8
		var p0: = mi.global_position
		var land: = p0 + Vector3(v.x, 0.0, v.z) * tl
		land.y = ground
		var tw: = mi.create_tween()
		tw.tween_method(_fly.bind(mi, p0, v, spin), 0.0, tl, tl)
		tw.tween_callback(_lie.bind(mi, land, Vector3(rng.randf_range(-0.15, 0.15), rng.randf() * TAU, 
			rng.randf_range(-0.15, 0.15))))
		_shards.append(mi)
	while _shards.size() > SHARDS_MAX:
		var old: Node3D = _shards.pop_front()
		if is_instance_valid(old):
			old.queue_free()


var _shard_m: ShaderMaterial = null



func _fly(t: float, mi: Node3D, p0: Vector3, v: Vector3, spin: Vector3) -> void :
	if not is_instance_valid(mi):
		return
	mi.global_position = p0 + Vector3(v.x * t, v.y * t - 4.9 * t * t, v.z * t)
	mi.rotation = spin * t



func _lie(mi: Node3D, at: Vector3, rot: Vector3) -> void :
	if is_instance_valid(mi):
		mi.global_position = at
		mi.rotation = rot


func _shard_mat(src: ShaderMaterial) -> ShaderMaterial:
	if _shard_m == null:
		_shard_m = src.duplicate() as ShaderMaterial
	return _shard_m






func set_integrity(frac: float) -> void :
	if _root == null or not built:
		return
	var torn: = clampf((0.7 - frac) / 0.6, 0.0, 1.0)
	for m in _net_mats:
		m.set_shader_parameter("torn", torn * 0.8)
		m.set_shader_parameter("scorch", torn * 0.45)
	if frac <= 0.5 and not antenna_down:
		drop_antenna()
	if frac <= 0.2 and not net_down:
		drop_net()



func drop_antenna() -> void :
	if antenna_down or _antenna == null:
		return
	antenna_down = true
	var away: = Vector3(plan.antenna.x, 0.0, plan.antenna.z)
	if away.length() < 0.1:
		away = Vector3.RIGHT
	away = away.normalized()
	var axis: = Vector3.UP.cross(away).normalized()
	var from: = _antenna.transform.basis
	var to: = Basis(axis, deg_to_rad(84.0)) * from
	var tw: = _antenna.create_tween()
	tw.tween_method(_tilt.bind(from.get_rotation_quaternion(), to.get_rotation_quaternion()), 0.0, 1.0, 1.5)
	tw.tween_callback(_landed.bind(centre + plan.antenna + away * ANTENNA_REACH * plan.antenna_k))



const ANTENNA_REACH: = 10.8


func _tilt(t: float, q0: Quaternion, q1: Quaternion) -> void :
	if _antenna != null and is_instance_valid(_antenna):
		_antenna.transform.basis = Basis(q0.slerp(q1, t * t)).scaled(Vector3.ONE * plan.antenna_k)


func _landed(tip: Vector3) -> void :
	if game != null and game.has_method("spawn_dust") and _root != null:
		game.spawn_dust(tip, Vector3.UP, 8, 1.6, 2.6)



func drop_net() -> void :
	if net_down:
		return
	net_down = true
	for k in _nets.size():
		var nd: = _nets[k]
		var to: = Vector3(nd.scale.x, nd.scale.y * 0.42, nd.scale.z)
		var tilt: = 0.09 if k % 2 == 0 else -0.07
		var tw: = nd.create_tween()
		tw.set_parallel(true)
		tw.tween_property(nd, "scale", to, 0.9).set_ease(Tween.EASE_IN)
		tw.tween_property(nd, "rotation:z", tilt, 0.9).set_ease(Tween.EASE_IN)
	for m in _net_mats:
		m.set_shader_parameter("torn", 0.9)
		m.set_shader_parameter("scorch", 0.8)







func release(destroyed: bool) -> void :
	if _root == null:
		return
	if not destroyed or not built:
		dispose()
		return
	ruin = true
	drop_antenna()
	drop_net()
	var p0: Pool = _pools.get("crate0")
	var p1: Pool = _pools.get("crate1")
	if p0 != null:
		p0.clear()
	if p1 != null:
		p1.clear()
	_crates_shown = 0
	for i in plan.spots.size():
		var st: = _state[i]
		var pool: Pool = _pools.get(_pk(plan.spots[i].kind, st, plan.spots[i].tex))
		if pool != null and pool.has(i):
			pool.mm.set_instance_custom_data(pool.at[i], _custom(i, st))
	fob = null



func dispose() -> void :
	var dirty: = PackedInt32Array()
	var opened: Array = []
	var arena = game.get("arena") if game != null else null
	if arena != null:
		for id in _boxes.duplicate():
			dirty.append(id)
			opened.append(arena.remove_box(id))
	_boxes.clear()
	_rects.clear()
	_runs.clear()
	if game != null and game.has_method("_after_geometry_change") and not dirty.is_empty():
		game._after_geometry_change(dirty, opened)
	for s in _shards:
		if is_instance_valid(s):
			s.queue_free()
	_shards.clear()
	if _root != null and is_instance_valid(_root):
		_root.queue_free()
	_root = null
	live.erase(self)



static func clear_in(g: Node, rect: Rect2) -> void :
	for h in live.duplicate():
		var hf: = h as HescoFob
		if hf == null or hf.game != g or not hf.ruin:
			continue
		var r: = hf.plan.reach()
		var own: = Rect2(hf.centre.x - r, hf.centre.z - r, 2.0 * r, 2.0 * r)
		if own.intersects(rect):
			hf.dispose()





func counts() -> Array[int]:
	var out: Array[int] = [0, 0, 0]
	for i in plan.spots.size():
		out[_state[i]] += 1
	return out


func state_of(i: int) -> int:
	return _state[i]


func run_boxes() -> Array[int]:
	var out: Array[int] = []
	for r: Dictionary in _runs:
		out.append(int(r.box))
	return out


func ground_wire_left() -> int:
	var n: = 0
	for w: Dictionary in _ground_wire:
		if not bool(w.cut):
			n += 1
	return n


func root() -> Node3D:
	return _root
