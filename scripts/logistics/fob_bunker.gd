class_name FobBunker
extends RefCounted























































































static var enabled: bool = not UserArgs.args.has("--oldfob")

static var holes_on: bool = not UserArgs.args.has("--oldfobroof")
static var antenna_on: bool = not UserArgs.args.has("--nofobantenna")

static var forced_roof: int = int(_arg_num("--fobroof=", -1.0))



const GHOST: = 0.02
static var ghost: float = 0.0 if UserArgs.args.has("--noroofghost") else _arg_num("--fobghost=", GHOST)


static var ghost_rim: float = _arg_num("--fobghostrim=", 9.0)

static var place_on: bool = not UserArgs.args.has("--oldfobplace")




static var wire_on: bool = not UserArgs.args.has("--nofobwire")




static var clear_on: bool = not UserArgs.args.has("--oldfobbuildmen")

static var raise_moved: = 0






static var late_moved: = 0
const LATE_S: = 8.0
const LATE_EVERY_S: = 0.25

const MODEL: = "res://Assets/Buildings/BunkerFob/bunker_fob.glb"

const ROOFS_SCENE: = "res://Assets/Buildings/BunkerFob/bunker_fob_roofs.glb"
const ROOF_COUNT: = 5

const CONCRETE_TEX: = "res://Assets/Buildings/BunkerFob/bunker_fob_bunker_fob_%s.png"
const CRACK_TEX: = "res://Assets/Buildings/BunkerFob/bunker_fob_crack_v%d.png"

const BREAK_TEX: = "res://Assets/Buildings/Rubble/rubble_chunk_%s.png"





const TOP_TEX: = "res://Assets/Buildings/BunkerFob/bunker_fob_top_%s.png"
const LAYOUT_PATH: = "res://Assets/Buildings/BunkerFob/bunker_fob_layout.json"
const DAMAGED_DIR: = "res://Assets/Buildings/BunkerFob/"
const SHADER: = preload("res://shaders/fob_concrete.gdshader")
const STEEL_SHADER: = preload("res://shaders/fob_steel.gdshader")
const GHOST_SHADER: = preload("res://shaders/fob_roof_ghost.gdshader")
const WIRE_SHADER: = preload("res://shaders/fob_wire.gdshader")


const WIRE_FLAT_AT: = 0.45
const WIRE_PIVOT: = 1.79








const HALF: = 7.2
const WALL: = 0.61
const SETBACK: = 0.25
const FOOT: = -0.3
const SILL: = 0.12
const ROOF_UNDER: = 0.62
const CEIL: = 1.25
const TOP: = 1.87
const DOOR_HW: = 0.925
const CORNER: = HALF - 0.9
const SLITS: = [Vector2(1.525, 3.55), Vector2(4.25, 6.3)]
const DEPTH: = 1.2
const MAST_X: = HALF - 1.85
const POST_IN: = 0.42
const MOUTH_SILL: = 0.03

const RING_W: = 1.65
const EXIT_W: = 1.35
const EXIT_OUT: = 3.6
const RING_OUT: = HALF - WALL - SETBACK
const RING_C: = RING_OUT - RING_W * 0.5
const RING_IN: = RING_OUT - RING_W
const REACH: = HALF + EXIT_OUT


const OLD_RING: = 1.25

const HP_MUL: = 1.6

const WEAR_FROM: = 0.92
const DAMAGED_AT: = 0.3

const OPEN_INSET: = -0.2
const KEEP_PAD: = 0.8
const HOLD_S: = 1.5
const FADE_RATE: = 3.2

var fob: Node3D = null
var game: Node = null
var built: = false
var fallen: = false
var centre: = Vector3.ZERO

var rect: = Rect2()
var roof_hit_point: = Vector3.ZERO

var team: int:
	get:
		return int(fob.team) if fob != null and is_instance_valid(fob) else -1

var _slots: Array[CoverPoint] = []
var _roof_meshes: Array[MeshInstance3D] = []
var _concrete: Array[MeshInstance3D] = []
var _phys: StaticBody3D = null
var _roof_body: StaticBody3D = null
var _boxes: Array[int] = []
var _ghost: = 1.0
var _ghost_seen: = -99.0
var _ghost_mat: ShaderMaterial = null
var _ghost_plain: ShaderMaterial = null

var _wire: Node3D = null
var wire_flat: = false
var _view_t: = -1.0
var _damage: = -1.0

var _dug: = PackedByteArray()

var roof: = 0


var _holes: Array[Vector3] = []
var _open: Array[Rect2] = []

var _antenna: Node3D = null
var antenna_down: = false


var _rubble: MultiMeshInstance3D = null
var _rubble_rows: Array[Transform3D] = []
var _rubble_seen: = -1

static var _mats: = {}
static var _layouts: = {}
static var _bake: = {}
static var _bake_read: = false
static var _parts: = {}


func _init(f: Node3D) -> void :
	fob = f
	game = f.get("game")
	centre = f.global_position
	rect = Rect2(centre.x - HALF - 0.4, centre.z - HALF - 0.4, 2.0 * HALF + 0.8, 2.0 * HALF + 0.8)
	_dug.resize(8)
	roof = roof_for(centre)
	_read_open()


static func _arg_num(prefix: String, fallback: float) -> float:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return float(a.substr(prefix.length()))
	return fallback




static func bake() -> Dictionary:
	if not _bake_read:
		_bake_read = true
		if FileAccess.file_exists(LAYOUT_PATH):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT_PATH))
			if parsed is Dictionary:
				_bake = parsed
	return _bake





static func roof_for(c: Vector3) -> int:
	if not holes_on or not ResourceLoader.exists(ROOFS_SCENE) or not bake().has("variants"):
		return 0
	if forced_roof >= 0:
		return clampi(forced_roof, 0, ROOF_COUNT)
	var x: = int(round(c.x * 2.0))
	var z: = int(round(c.z * 2.0))
	var h: = (x * 73856093) ^ (z * 19349663)
	h = (h ^ (h >> 13)) * 1274126177
	return 1 + posmod(h ^ (h >> 16), ROOF_COUNT)



func _read_open() -> void :
	_holes.clear()
	_open.clear()
	if roof <= 0:
		return
	var v: Dictionary = (bake().get("variants", {}) as Dictionary).get(str(roof), {})
	for h: Array in v.get("holes", []):
		_holes.append(Vector3(centre.x + float(h[0]), centre.z + float(h[1]), float(h[2])))
	for r: Array in v.get("open", []):
		_open.append(Rect2(centre.x + float(r[0]), centre.z + float(r[1]), float(r[2]) - float(r[0]), 
			float(r[3]) - float(r[1])))



func open_over(p: Vector3) -> bool:
	for h in _holes:
		var dx: = p.x - h.x
		var dz: = p.z - h.y
		if dx * dx + dz * dz < h.z * h.z:
			return true
	var q: = Vector2(p.x, p.z)
	for r in _open:
		if r.has_point(q):
			return true
	return false



static func _roof_parts() -> Dictionary:
	if _parts.is_empty() and ResourceLoader.exists(ROOFS_SCENE):
		var ps: = load(ROOFS_SCENE) as PackedScene
		if ps != null:



			var own: = {}
			var base_ps: = load(MODEL) as PackedScene
			if base_ps != null:
				var base: = base_ps.instantiate()
				for c in base.get_children():
					var bm: = c as MeshInstance3D
					if bm != null and bm.mesh != null:
						for i in bm.mesh.get_surface_count():
							var m: = bm.mesh.surface_get_material(i)
							if m != null and not own.has(m.resource_name):
								own[m.resource_name] = m
				base.free()
			var root: = ps.instantiate()
			for c in root.get_children():
				var mi: = c as MeshInstance3D
				if mi != null and mi.mesh != null:
					for i in mi.mesh.get_surface_count():
						var m: = mi.mesh.surface_get_material(i)
						if m != null and own.has(m.resource_name):
							mi.mesh.surface_set_material(i, own[m.resource_name])
					_parts[String(mi.name)] = [mi.mesh, mi.transform]
			root.free()
	return _parts




func pick_roof(structure: Node3D) -> void :
	if not antenna_on:
		var a: = structure.get_node_or_null("antenna")
		if a != null:
			structure.remove_child(a)
			a.queue_free()
	if roof <= 0:
		return
	var parts: = _roof_parts()
	if not parts.has("roof_v%d" % roof):
		roof = 0
		_read_open()
		return
	for key: String in ["roof", "roof_bags"]:
		var src: Array = parts.get("%s_v%d" % [key, roof], [])
		if src.is_empty():
			continue
		var old: = structure.get_node_or_null(key)
		if old != null:
			structure.remove_child(old)
			old.queue_free()
		var mi: = MeshInstance3D.new()
		mi.name = key
		mi.mesh = src[0]
		mi.transform = src[1]
		structure.add_child(mi)

	var ws: Array = parts.get("wire_v%d" % roof, []) if wire_on else []
	if not ws.is_empty() and structure.get_node_or_null("wire") == null:
		var wm: = MeshInstance3D.new()
		wm.name = "wire"
		wm.mesh = ws[0]
		wm.transform = ws[1]
		structure.add_child(wm)





static func layout(faction: = 0) -> Dictionary:
	if _layouts.has(faction):
		return _layouts[faction]
	var lay: = {
		"pad": 2.0 * HALF, 
		"bunker_rect": [ - HALF, - HALF, 2.0 * HALF, 2.0 * HALF], 
		"wings": [[ - HALF, - HALF, 2.0 * HALF, 2.0 * HALF]], 
		"centre": [0.0, 0.0, 0.0], 
		"wall_h": TOP, 



		"dropoff": [0.0, 0.0, REACH + 0.4 + SupplyNet.GRADE_W * 0.5 + 1.0], 
		"readout": [HALF - 1.3, TOP + 2.4, - (HALF - 1.3)], 
		"canvas": "", 
		"roof_box": {}, 
		"west_fill": false, 
		"flag": {"x0": MAST_X + 0.06, "w": 1.55, "star": faction == Faction.Kind.RED, 
			"rifle": faction == Faction.Kind.REBELS}, 
		"stoves": [], 


		"yard": [ - RING_IN, - RING_IN, 2.0 * RING_IN, 2.0 * RING_IN], 
		"yard_weight": 1.0, 


		"shed": ["roof_bags", "antenna", "bags_s", "bags_e", "bags_n", "bags_w"], 
		"dress": {}, 
		"boxes": [], 
		"openings": [], 
	}
	_layouts[faction] = lay
	return lay







static func parts(c: Vector3) -> Array:
	var o: = Vector2(c.x, c.z)
	var r: = RING_C
	var out: Array = []
	var corners: = [Vector2( - r, r), Vector2(r, r), Vector2(r, - r), Vector2( - r, - r)]
	var fronts: = [Vector2(0, 1), Vector2(1, 0), Vector2(0, -1), Vector2(-1, 0)]
	for k in 4:
		var a: Vector2 = corners[k]
		var b: Vector2 = corners[(k + 1) % 4]
		out.append([PackedVector2Array([o + a, o + a.lerp(b, 0.5), o + b]), FrontWorks.Kind.FIRE, fronts[k]])
	for k in 4:
		var n: Vector2 = fronts[k]
		var side: = Vector2( - n.y, n.x)
		out.append([PackedVector2Array([o + n * r, o + n * (HALF + 0.4), o + n * REACH]), 
			FrontWorks.Kind.COMMS, side])
	return out




func _stroke_of(k: int) -> int:
	var tr = game.get("trench") if game != null else null
	if tr == null:
		return 0
	var line: PackedVector2Array = parts(centre)[k][0]

	var near: = 0
	for id: int in tr.strokes:
		var s = tr.strokes[id]
		if s.line.size() < 2:
			continue
		var d0: float = s.line[0].distance_squared_to(line[0])
		var d1: float = s.line[1].distance_squared_to(line[1])
		if d0 < 0.0001 and d1 < 0.0001:
			return id



		if d0 < OLD_RING * OLD_RING and d1 < OLD_RING * OLD_RING:
			near = id
	return near



func _cut(k: int) -> void :
	var tr = game.get("trench") if game != null else null
	var id: = _plan(k, tr)
	if id != 0:
		tr.dig_stroke_now(id)




func _plan(k: int, tr) -> int:
	if _dug[k] == 1:
		return 0
	_dug[k] = 1
	if tr == null or tr.get("runs") == null or _stroke_of(k) != 0:
		return 0
	var p: Array = parts(centre)[k]
	var line: PackedVector2Array = p[0]
	if k >= 4:
		line = _trim_exit(tr, line)
		if line.size() < 2:
			return 0
	return int(tr.plan_stroke(line, int(p[1]), p[2], team, {"fob_trench": true}))




func _trim_exit(tr, line: PackedVector2Array) -> PackedVector2Array:
	var a: = line[0]
	var b: = line[line.size() - 1]
	var dir: = (b - a).normalized()
	var start: = HALF + 1.0
	var last: = RING_C
	var d: = start
	while d <= REACH + 0.001:
		var q: = Vector2(centre.x, centre.z) + dir * d
		if tr.blocked_at(Vector3(q.x, 0.0, q.y), EXIT_W * 0.5 + 0.1):
			break
		last = d
		d += 0.5
	if last < start - 0.001:

		return PackedVector2Array([a, Vector2(centre.x, centre.z) + dir * (HALF + 0.4)])
	return PackedVector2Array([a, Vector2(centre.x, centre.z) + dir * (HALF + 0.4), 
		Vector2(centre.x, centre.z) + dir * last])





















const CLEAR_PAD: = 0.55

const CLEAR_EVERY_MS: = 500

const CLEAR_RESEND_MS: = 4000

var _clear_next: = 0

var _ring_pts: Array = []

var _sent: = {}



static func _counts(s) -> bool:
	return is_instance_valid(s) and not s.dead and not s.stowed() and not s.below



func _on_piece(p: Vector3, k: int) -> bool:
	var line: PackedVector2Array = parts(centre)[k][0]
	var hw: = (RING_W if k < 4 else EXIT_W) * 0.5 + CLEAR_PAD
	var q: = Vector2(p.x, p.z)
	for i in line.size() - 1:
		var a: = line[i]
		var ab: = line[i + 1] - a
		var u: = clampf((q - a).dot(ab) / maxf(ab.length_squared(), 1e-06), 0.0, 1.0)
		if q.distance_to(a + ab * u) <= hw:
			return true
	return false



func _on_middle(p: Vector3) -> bool:
	var l: = _local(p)
	return maxf(absf(l.x), absf(l.y)) < RING_IN + CLEAR_PAD and p.y > centre.y - 0.5



func _on_ground(p: Vector3) -> bool:
	var l: = _local(p)
	if maxf(absf(l.x), absf(l.y)) <= HALF + CLEAR_PAD:
		return true
	for k in range(4, 8):
		if _on_piece(p, k):
			return true
	return false



func _held(k: int) -> bool:
	if game == null or not game.has_method("near"):
		return false
	for s in game.near(centre, REACH + 2.0):
		if not _counts(s):
			continue
		var p: Vector3 = s.global_position
		if _on_piece(p, k) or (k < 4 and _on_middle(p)):
			return true
	return false





func clear_ground() -> void :
	var now: = SimClock.ms()
	if now < _clear_next or game == null or not game.has_method("near") or fob == null or not is_instance_valid(fob):
		return
	_clear_next = now + CLEAR_EVERY_MS
	if _ring_pts.is_empty() and fob.has_method("crew_points"):
		_ring_pts = fob.crew_points()
	if _ring_pts.is_empty():
		return
	var taken: = {}
	for s in game.near(centre, REACH + 2.0):
		if not _counts(s) or s.downed or s.get("surrendered") or int(s.team) != team:
			continue
		var p: Vector3 = s.global_position
		if not _on_ground(p):
			continue
		var br = s.get("brain")
		if br == null or not is_instance_valid(br) or br.build_ordered or br.get("direct_on"):
			continue
		var id: int = s.get_instance_id()
		if now - int(_sent.get(id, - CLEAR_RESEND_MS)) < CLEAR_RESEND_MS and s.is_moving():
			continue

		if s.is_moving() and s.path.size() > 0 and not _on_ground(s.path[s.path.size() - 1]):
			continue
		var best: = -1
		var best_d: = INF
		for i in _ring_pts.size():
			if taken.has(i):
				continue
			var q: Vector3 = _ring_pts[i]
			var d: = Vector2(q.x - p.x, q.z - p.z).length_squared()
			if d < best_d:
				best_d = d
				best = i
		if best < 0:
			taken.clear()
			continue
		taken[best] = true
		var to: Vector3 = _ring_pts[best]
		br.take_order(Vector3(to.x, centre.y, to.z), null, 1.5, false)
		_sent[id] = now
		cleared += 1



static var cleared: = 0




func step(frac: float) -> void :
	if Net.puppet():
		return
	var due: = clampi(int(floor(frac * 9.0)), 0, 8)

	if clear_on and not built:
		clear_ground()
	for k in due:
		if _dug[k] == 0:
			if clear_on and _held(k):
				continue
			_cut(k)
			return






func finish_trench() -> bool:
	var tr = game.get("trench") if game != null else null
	var ids: Array = []
	for k in 8:
		var id: = _plan(k, tr)
		if id != 0:
			ids.append(id)
	if ids.is_empty():
		return false

	if NetWorks.outer(game) and Net.role == Net.Role.HOST:
		for id: int in ids:
			tr.dig_stroke_now(id)
		return false
	if ReplayRec.solo and NetWorks.outer(game):
		for id: int in ids:
			NetWorks.note(game, [NetWorks.Ev.DIGSTROKE, id, true, PackedInt32Array()])
	return bool(tr.dig_strokes_now(ids, false))








func dress(structure: Node3D) -> void :
	_roof_meshes.clear()
	_concrete.clear()
	_antenna = null
	_wire = null
	wire_flat = false
	for mi: MeshInstance3D in structure.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null:
			continue
		var holder: = mi.get_parent()
		var sec: = String(holder.name).trim_suffix("Section") if holder != null else ""
		for i in mi.mesh.get_surface_count():
			var src: = mi.mesh.surface_get_material(i)
			var nm: = String(src.resource_name) if src != null else ""


			if nm.begins_with("Sandbag"):
				mi.set_surface_override_material(i, bag_material())
			elif nm.begins_with("Concrete"):
				mi.set_surface_override_material(i, concrete_material(roof if sec == "roof" else 0))
				if not _concrete.has(mi):
					_concrete.append(mi)
			elif nm.begins_with("Antenna"):
				mi.set_surface_override_material(i, antenna_material())
			elif nm.begins_with("Rebar"):
				mi.set_surface_override_material(i, rebar_material())
			elif nm.begins_with("Wire"):
				mi.set_surface_override_material(i, wire_material())
		if sec == "roof" or sec == "roof_bags" or sec == "antenna" or sec == "wire":
			_roof_meshes.append(mi)
		if sec == "wire" and holder is Node3D and _wire == null:

			_wire = holder as Node3D
			_wire.position = Vector3(0.0, WIRE_PIVOT, 0.0)
			for c in _wire.get_children():
				if c is Node3D:
					(c as Node3D).position.y -= WIRE_PIVOT
		if sec == "antenna" and holder is Node3D and _antenna == null:

			var at: Array = (bake().get("antenna", {}) as Dictionary).get("at", [0.0, TOP, 0.0])
			var foot: = Vector3(float(at[0]), float(at[1]), float(at[2]))
			_antenna = holder as Node3D
			_antenna.position = foot
			for c in _antenna.get_children():
				if c is Node3D:
					(c as Node3D).position -= foot
	_set_damage(0.0)



const BAG_TEX: = "res://Assets/Buildings/BunkerFob/bunker_fob_bunker_fob_bag_%s.png"





static func bag_material() -> ShaderMaterial:
	var winter: bool = StructureMat.winter
	var key: = "bag:%s" % ("w" if winter else "s")
	var have: ShaderMaterial = _mats.get(key)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("albedo_a", load(BAG_TEX % "albedo"))
	m.set_shader_parameter("normal_a", load(BAG_TEX % "normal"))
	m.set_shader_parameter("orm_a", load(BAG_TEX % "orm"))
	m.set_shader_parameter("has_b", 0.0)
	m.set_shader_parameter("tone", 0.92)
	m.set_shader_parameter("snow", 1.0 if winter else 0.0)
	_mats[key] = m
	return m





static func concrete_material(roof_i: = 0, lumps: = false) -> ShaderMaterial:
	var winter: bool = StructureMat.winter
	var key: = "%s:%s" % ["lump" if lumps else ("roof%d" % roof_i if roof_i > 0 else "concrete"), "w" if winter else "s"]
	var have: ShaderMaterial = _mats.get(key)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("albedo_a", load(CONCRETE_TEX % "albedo"))
	m.set_shader_parameter("normal_a", load(CONCRETE_TEX % "normal"))
	m.set_shader_parameter("orm_a", load(CONCRETE_TEX % "orm"))
	m.set_shader_parameter("albedo_b", load(DAMAGED_DIR + "bunker_fob_damaged_albedo.png"))
	m.set_shader_parameter("normal_b", load(DAMAGED_DIR + "bunker_fob_damaged_normal.png"))
	m.set_shader_parameter("orm_b", load(DAMAGED_DIR + "bunker_fob_damaged_orm.png"))
	m.set_shader_parameter("has_b", 1.0)
	m.set_shader_parameter("snow", 1.0 if winter else 0.0)
	if ResourceLoader.exists(BREAK_TEX % "albedo") and ResourceLoader.exists(BREAK_TEX % "normal"):
		m.set_shader_parameter("break_albedo", load(BREAK_TEX % "albedo"))
		m.set_shader_parameter("break_normal", load(BREAK_TEX % "normal"))
	else:

		m.set_shader_parameter("break_tone", Color(0.26, 0.25, 0.23))
	if lumps:
		m.set_shader_parameter("break_deep", 0.92)

		m.set_shader_parameter("snow_lie", 0.3)
	elif roof_i > 0 and ResourceLoader.exists(CRACK_TEX % roof_i):
		m.set_shader_parameter("crack_map", load(CRACK_TEX % roof_i))
		m.set_shader_parameter("has_crack", 1.0)


	var top_v: Variant = bake().get("roof_top")
	var top: Dictionary = top_v if top_v is Dictionary else {}
	if roof_i > 0 and not lumps and not top.is_empty() and ResourceLoader.exists(TOP_TEX % "albedo")\
	and ResourceLoader.exists(TOP_TEX % "normal"):


		m.set_shader_parameter("albedo_a", load(TOP_TEX % "albedo"))
		m.set_shader_parameter("orm_a", load(TOP_TEX % "normal"))
		m.set_shader_parameter("has_top", 1.0)
		m.set_shader_parameter("break_uv_scale", 2.0 * float(top.get("ext", 7.9)) / float(top.get("brk_m", 1.6)))
	_mats[key] = m
	return m




static func wire_material() -> ShaderMaterial:
	var winter: bool = StructureMat.winter
	var key: = "wire:%s" % ("w" if winter else "s")
	var have: ShaderMaterial = _mats.get(key)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = WIRE_SHADER

	m.set_shader_parameter("frost", 0.22 if winter else 0.0)
	_mats[key] = m
	return m





static func antenna_material() -> ShaderMaterial:
	var winter: bool = StructureMat.winter
	var key: = "antenna:%s" % ("w" if winter else "s")
	var have: ShaderMaterial = _mats.get(key)
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = STEEL_SHADER

	m.set_shader_parameter("tint", Color(0.72, 0.72, 0.72))
	m.set_shader_parameter("snow", 0.4 if winter else 0.0)

	m.set_shader_parameter("metal", 0.2)
	m.set_shader_parameter("rough", 0.72)
	_mats[key] = m
	return m




static func rebar_material() -> ShaderMaterial:
	var have: ShaderMaterial = _mats.get("rebar")
	if have != null:
		return have
	var m: = ShaderMaterial.new()
	m.shader = STEEL_SHADER


	m.set_shader_parameter("tint", Color(0.34, 0.205, 0.145))
	m.set_shader_parameter("metal", 0.15)
	m.set_shader_parameter("rough", 0.9)
	m.set_shader_parameter("snow", 0.0)
	_mats["rebar"] = m
	return m



static func reset() -> void :
	_mats.clear()




func set_integrity(frac: float) -> void :
	_set_damage(clampf((WEAR_FROM - frac) / (WEAR_FROM - DAMAGED_AT), 0.0, 1.0))


func _set_damage(d: float) -> void :
	if absf(d - _damage) < 0.004:
		return
	_damage = d
	for mi in _concrete:
		if is_instance_valid(mi):
			mi.set_instance_shader_parameter(&"damage", d)
	if d >= WIRE_FLAT_AT and not wire_flat:
		_flatten_wire()




func _flatten_wire() -> void :
	wire_flat = true
	if _wire == null or not is_instance_valid(_wire):
		return
	var end: = Vector3(1.02, 0.2, 1.02)
	if game == null or not is_instance_valid(game) or not _wire.is_inside_tree():
		_wire.scale = end
		return
	var tw: Tween = _wire.create_tween()
	tw.tween_property(_wire, "scale", end, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if game.has_method("spawn_dust"):
		for k in 4:
			game.spawn_dust(centre + _side_n(k) * (HALF - 0.5) + Vector3(0.0, TOP, 0.0), Vector3(0.0, 0.4, 0.0), 3, 1.2, 1.6)



func has_wire() -> bool:
	return _wire != null and is_instance_valid(_wire)



func show_build(frac: float) -> void :
	var f: = clampf(frac, 0.0, 1.0)
	for mi in _roof_meshes:
		if is_instance_valid(mi):
			mi.visible = f >= 1.0






func raise() -> void :
	if built:
		return
	built = true
	show_build(1.0)
	_make_slots()
	_build_physics()
	_register()
	_lay_rubble()
	if clear_on:
		_late_left = LATE_S
		_late_wait = LATE_EVERY_S
	var tr = game.get("trench") if game != null else null
	if tr != null:
		tr.add_bunker(self)



func release() -> void :
	var tr = game.get("trench") if game != null else null
	if tr != null:
		tr.drop_bunker(self)
	for b in [_phys, _roof_body]:
		if b != null and is_instance_valid(b):
			b.queue_free()
	_phys = null
	_roof_body = null
	if _rubble != null and is_instance_valid(_rubble):
		_rubble.queue_free()
	_rubble = null
	_rubble_rows.clear()
	if game != null and game.get("arena") != null:
		for id in _boxes:
			game.arena.remove_box(id)
	_boxes.clear()
	built = false




func collapse() -> void :
	if fallen:
		return
	fallen = true
	if game == null:
		return

	drop_antenna()
	var fx = game.get("collapse_fx")
	var mat: Material = _mats.get("concrete:%s" % ("w" if StructureMat.winter else "s"))
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2(centre.x, centre.z))
	if fx != null and mat != null:


		for k in 5:
			var q: = Vector2(centre.x, centre.z) + (Vector2(rng.randf_range(-1, 1), rng.randf_range(-1, 1)) * HALF * 0.55 if k > 0 else Vector2.ZERO)
			var foot: = Rect2(q - Vector2(4.0, 4.0), Vector2(8.0, 8.0))
			fx.burst(foot, centre.y + TOP, 24, 0.75, mat, rng, 4.0, 3.0, 0.0, Vector3.INF, 1.0, 0.0, true)
	if game.has_method("spawn_dust"):
		for k in 6:
			var a: = TAU * float(k) / 6.0
			game.spawn_dust(centre + Vector3(cos(a) * 5.0, 0.6, sin(a) * 5.0), Vector3.UP, 10, 3.0, 3.2)
	if game.has_method("on_sound"):
		game.on_sound(null, centre, Game.Sfx.IMPACT, false)







func evict() -> void :
	if game == null or Net.puppet() or fob == null or not is_instance_valid(fob):
		return
	var rects: Array[Rect2] = [fob.traffic_rect()]
	FobHullClear.clear(game, centre, rects, 60.0)
	if not ("soldiers" in game):
		return
	raise_moved += _men_down(false)



var _late_left: = 0.0
var _late_wait: = 0.0



func late_look(delta: float) -> void :
	if _late_left <= 0.0:
		return
	_late_left -= delta
	_late_wait -= delta
	if _late_wait > 0.0:
		return
	_late_wait = LATE_EVERY_S
	if game == null or Net.puppet() or fob == null or not is_instance_valid(fob) or not built\
	or not game.has_method("near"):
		return
	late_moved += _men_down(true)





func _men_down(late: bool) -> int:
	var n: = 0
	for s in game.near(centre, HALF * 1.5):
		if not is_instance_valid(s) or s.dead:
			continue
		if late and (s.stowed() or s.below or s.traversing_trench() or s.traversing_ladder() or s.vault_committed()
				or s.ragdoll_driving() or s.blast_helpless() or s.being_dragged or s.carrier != null):
			continue
		var p: Vector3 = s.global_position
		var l: = _local(p)


		var in_earth: = late and maxf(absf(l.x), absf(l.y)) < RING_IN - 0.15 and p.y - centre.y > - DEPTH - 1.0
		if p.y - centre.y < -0.5 and not in_earth:
			continue
		if absf(l.x) > HALF + 0.3 or absf(l.y) > HALF + 0.3:
			continue
		var k: = (1 if l.x > 0.0 else 3) if absf(l.x) >= absf(l.y) else (0 if l.y > 0.0 else 2)
		var t: = _side_t(k)
		var along: = clampf(Vector3(l.x, 0.0, l.y).dot(t), - RING_C + 0.6, RING_C - 0.6)
		s.global_position = centre + _side_n(k) * RING_C + t * along + Vector3(0.0, - DEPTH + 0.05, 0.0)
		if late:
			s.velocity = Vector3.ZERO
			s.reset_physics_interpolation()
		n += 1
	return n






func _make_slots() -> void :
	_slots.clear()
	for k in 4:
		var n: = _side_n(k)
		var t: = _side_t(k)
		for sl: Vector2 in SLITS:
			for sg: float in [-1.0, 1.0]:
				var s: = sg * (sl.x + sl.y) * 0.5
				var cp: = CoverPoint.new()
				cp.position = centre + n * (RING_OUT - POST_IN) + t * s + Vector3(0.0, - DEPTH, 0.0)
				cp.normal = - n
				cp.kind = CoverPoint.Kind.TRENCH
				cp.half_width = 0.45
				cp.window = true
				cp.roofed = true
				var sill_in: = centre + n * (HALF - WALL) + t * s + Vector3(0.0, SILL, 0.0)
				cp.brace_at = sill_in - n * 0.04
				cp.mount_at = cp.brace_at
				cp.mass_lip = sill_in
				cp.mass_crown = centre + n * HALF + t * s + Vector3(0.0, MOUTH_SILL, 0.0)
				cp.mass_depth = WALL
				_slots.append(cp)


static func _side_n(k: int) -> Vector3:
	return [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)][k]


static func _side_t(k: int) -> Vector3:
	return [Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0), Vector3(0, 0, 1)][k]



func embrasures() -> Array[CoverPoint]:
	if not built or fallen:
		var none: Array[CoverPoint] = []
		return none
	return _slots



func roof_slots(keep: Array = []) -> Array:
	var out: Array = []
	for cp: CoverPoint in embrasures():
		var by: Node = cp.reserved_by
		if by != null and is_instance_valid(by):
			var his: bool = (by in keep) or (by.get("brain") != null and by.get("brain") in keep)
			if not his:
				continue
		out.append(cp)
	return out




func ground_spot(i: int) -> Vector3:
	var spots: = floor_spots()
	return spots[posmod(i * 5, spots.size())]






func floor_spots() -> PackedVector3Array:
	var out: = PackedVector3Array()
	var pil: = (SLITS[0].y + SLITS[1].x) * 0.5
	for k in 4:
		for s: float in [ - pil, pil, - (DOOR_HW + 0.3), DOOR_HW + 0.3]:
			out.append(centre + _side_n(k) * RING_C + _side_t(k) * s + Vector3(0.0, - DEPTH, 0.0))
	return out



const MID_R: = 2.2

const CORNER_R: = 1.6

const WALL_FIRST: = 40.0




const POST_LEASH: = 2.0














func place(men: Array, at: = Vector3.INF, face: = Vector3.ZERO) -> Array:
	var out: Array = []
	var who: Array = []
	for m in men:
		if is_instance_valid(m) and m.get("body") != null and is_instance_valid(m.body):
			who.append(m)
	if who.is_empty() or not built or fallen:
		return out
	var click: = at if at != Vector3.INF else centre
	var l: = _local(click)
	var mid: bool = at == Vector3.INF or (absf(l.x) < MID_R and absf(l.y) < MID_R)
	var f2: = Vector2(face.x, face.z)
	var facing: = f2.length_squared() > 0.01
	if facing:
		f2 = f2.normalized()

	var wall: = -1
	if not mid and not facing and absf(absf(l.x) - absf(l.y)) > CORNER_R:
		wall = (1 if l.x > 0.0 else 3) if absf(l.x) > absf(l.y) else (0 if l.y > 0.0 else 2)
	var scored: Array = []
	for cp: CoverPoint in roof_slots(who):
		var i: = _slots.find(cp)
		var d: = Vector2(cp.position.x - click.x, cp.position.z - click.z).length()
		var key: = d
		if facing:

			key = d - 20.0 * Vector2( - cp.normal.x, - cp.normal.z).dot(f2)
		elif mid:

			key = float((i % 4) * 4 + i / 4)
		elif i / 4 == wall:
			key = d - WALL_FIRST
		scored.append([key, cp])
	scored.sort_custom( func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var take: Array = []
	for e: Array in scored:
		if take.size() >= who.size():
			break
		take.append(e[1])

	var pairs: Array = []
	for cp: CoverPoint in take:
		for m in who:
			pairs.append([m.body.global_position.distance_squared_to(cp.position), m, cp])
	pairs.sort_custom( func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var placed: = {}
	var used: = {}
	for e: Array in pairs:
		if placed.has(e[1]) or used.has(e[2]):
			continue
		placed[e[1]] = true
		used[e[2]] = true
		out.append([e[1], e[2], (e[2] as CoverPoint).position])

	var spots: Array = Array(floor_spots())
	spots.sort_custom( func(a: Vector3, b: Vector3) -> bool:
		return a.distance_squared_to(click) < b.distance_squared_to(click))
	var k: = 0
	for m in who:
		if placed.has(m):
			continue
		var p: Vector3 = spots[k % spots.size()]
		if k >= spots.size():
			p += (centre - p).normalized() * 0.5
		out.append([m, null, p])
		k += 1
	return out







func pick(o: Vector3, d: Vector3) -> Vector3:
	if fallen or absf(d.y) < 0.0001:
		return Vector3.INF
	if built and _ghost > 0.5:

		var tr: = (centre.y + TOP - o.y) / d.y
		if tr <= 0.0:
			return Vector3.INF
		var pr: = o + d * tr
		var qr: = _local(pr)
		return pr if maxf(absf(qr.x), absf(qr.y)) <= HALF + 0.3 else Vector3.INF

	var t0: = (centre.y - o.y) / d.y
	if t0 <= 0.0:
		return Vector3.INF
	var p0: = o + d * t0
	var q0: = _local(p0)
	var m0: = maxf(absf(q0.x), absf(q0.y))
	if m0 > HALF + 0.5:
		return Vector3.INF
	if m0 >= RING_IN - 0.05 and m0 <= RING_OUT + 0.25:
		var p1: = o + d * ((centre.y - DEPTH - o.y) / d.y)
		var q1: = _local(p1)
		var m1: = maxf(absf(q1.x), absf(q1.y))
		if m1 >= RING_IN - 0.05 and m1 <= RING_OUT + 0.25:
			return p1
	return p0



func mouths() -> PackedVector3Array:
	var out: = PackedVector3Array()
	for cp in _slots:
		out.append(cp.mass_crown + Vector3(0.0, 0.3, 0.0))
	return out





func _local(p: Vector3) -> Vector2:
	return Vector2(p.x - centre.x, p.z - centre.z)




func contains(p: Vector3, pad: = 0.0) -> bool:
	if not built or fallen or p.y - centre.y > ROOF_UNDER:
		return false
	var l: = _local(p)
	var h: = HALF - WALL + pad
	if absf(l.x) <= h and absf(l.y) <= h:
		return true

	return (absf(l.x) <= DOOR_HW + pad and absf(l.y) <= HALF + pad)\
	or (absf(l.y) <= DOOR_HW + pad and absf(l.x) <= HALF + pad)



func same_storey(at: Vector3, p: Vector3, pad: = 0.0) -> bool:
	return contains(p, pad) and (at.y - centre.y < -0.5) == (p.y - centre.y < -0.5)



func roofed(feet: Vector3) -> bool:
	if not built or fallen or not Bunker.shelter_on or feet.y - centre.y > TrenchNet.SHELTER_FLOOR:
		return false

	return contains(feet) and not open_over(feet)





func shields(feet: Vector3, burst: Vector3) -> bool:
	if not roofed(feet):
		return false
	var lb: = _local(burst)
	var by: = burst.y - centre.y
	if by < ROOF_UNDER and absf(lb.x) <= HALF + 0.1 and absf(lb.y) <= HALF + 0.1:
		return false

	if open_over(burst):
		return false
	if by < 1.2:
		for cp in _slots:
			var m: = cp.mass_crown
			if Vector2(burst.x - m.x, burst.z - m.z).length() < 1.6:
				return false
	var tr = game.get("trench") if game != null else null
	if tr != null and tr.runs != null and by < ROOF_UNDER - 0.2 and tr.runs.sdf(burst.x, burst.z) < 0.0:
		return false
	return true



func covers(p: Vector3, grow: = 0.5) -> bool:
	if fallen:
		return false
	var l: = _local(p)
	return absf(l.x) <= HALF + grow and absf(l.y) <= HALF + grow



func covers_post(p: Vector3) -> bool:
	if not built or fallen:
		return false
	var l: = _local(p)
	return absf(l.x) <= HALF + 0.3 and absf(l.y) <= HALF + 0.3





func bars(p: Vector2, slack: float) -> bool:
	if not built:
		return false
	var l: = p - Vector2(centre.x, centre.z)
	var h: = HALF + 0.2 - slack
	return absf(l.x) <= h and absf(l.y) <= h



func roof_hit(a: Vector3, b: Vector3) -> bool:
	if not built or fallen or not Bunker.shelter_on:
		return false
	var box: = AABB(centre + Vector3( - HALF - 0.1, ROOF_UNDER, - HALF - 0.1), 
		Vector3(2.0 * HALF + 0.2, TOP - ROOF_UNDER + 0.3, 2.0 * HALF + 0.2))
	var hit = box.intersects_segment(a, b)
	if hit == null:
		return false

	if open_over(hit as Vector3):
		return false
	roof_hit_point = hit as Vector3
	return true



func roof_top() -> Vector3:
	return centre + Vector3.UP * TOP


func cue_height() -> float:
	return TOP + 1.6








func nav_blocks() -> Array:
	var out: Array = []
	if not built or fallen:
		return out
	var w0: = RING_OUT
	var w1: = HALF + 0.3
	for k in 4:
		var n: = _side_n(k)
		var t: = _side_t(k)
		var b: = Basis(t, Vector3.UP, n)
		for sg: float in [-1.0, 1.0]:
			var s0: = DOOR_HW
			var s1: = HALF + 0.3
			var mid: = sg * (s0 + s1) * 0.5
			out.append({"at": centre + n * (w0 + w1) * 0.5 + t * mid, "basis": b, 
				"size": Vector3(s1 - s0, 1.0, w1 - w0)})
	out.append({"at": centre, "basis": Basis.IDENTITY, 
		"size": Vector3(2.0 * (RING_IN - 0.15), 1.0, 2.0 * (RING_IN - 0.15))})
	return out




func lanes() -> Array:
	var out: Array = []
	if not built or fallen:
		return out
	var c2: = Vector3(centre.x, 0.0, centre.z)
	var r: = RING_C
	var cs: = [Vector3( - r, 0, r), Vector3(r, 0, r), Vector3(r, 0, - r), Vector3( - r, 0, - r)]
	for k in 4:
		out.append({"a": c2 + cs[k], "b": c2 + cs[(k + 1) % 4], "hw": RING_W * 0.5 + 0.3})
	for k in 4:
		if _stroke_of(4 + k) == 0:
			continue
		var n: = _side_n(k)
		out.append({"a": c2 + n * r, "b": c2 + n * (HALF + 0.8), "hw": EXIT_W * 0.5 + 0.2})
	return out






func _build_physics() -> void :
	if fob == null or not is_instance_valid(fob):
		return
	_phys = StaticBody3D.new()
	_phys.name = "BunkerFobWalls"
	_phys.collision_layer = Soldier.LAYER_WORLD
	_phys.collision_mask = 0
	_phys.set_meta("bunker", self)
	fob.add_child(_phys)
	_roof_body = StaticBody3D.new()
	_roof_body.name = "BunkerFobRoof"
	_roof_body.collision_layer = Soldier.LAYER_ROOF
	_roof_body.collision_mask = 0
	_roof_body.set_meta("bunker", self)
	fob.add_child(_roof_body)
	var wi: = HALF - WALL
	for k in 4:
		var n: = _side_n(k)
		var t: = _side_t(k)
		for sg: float in [-1.0, 1.0]:

			_wall_box(_phys, n, t, sg * DOOR_HW, sg * HALF, wi, HALF, FOOT, SILL)

			_wall_box(_phys, n, t, sg * DOOR_HW, sg * SLITS[0].x, wi, HALF, SILL, ROOF_UNDER)
			_wall_box(_phys, n, t, sg * SLITS[0].y, sg * SLITS[1].x, wi, HALF, SILL, ROOF_UNDER)
			_wall_box(_phys, n, t, sg * SLITS[1].y, sg * HALF, wi, HALF, SILL, ROOF_UNDER)


	for r in roof_slabs():
		var cs: = CollisionShape3D.new()
		var bs: = BoxShape3D.new()
		bs.size = Vector3(r.size.x, TOP - ROOF_UNDER, r.size.y)
		cs.shape = bs
		cs.position = Vector3(r.get_center().x, (TOP + ROOF_UNDER) * 0.5, r.get_center().y)
		_roof_body.add_child(cs)



func roof_slabs() -> Array[Rect2]:
	var out: Array[Rect2] = [Rect2( - HALF, - HALF, 2.0 * HALF, 2.0 * HALF)]
	for o in _open:
		var hole: = Rect2(o.position - Vector2(centre.x, centre.z), o.size)
		var next: Array[Rect2] = []
		for r in out:
			if not r.intersects(hole):
				next.append(r)
				continue
			var c: = r.intersection(hole)

			if c.position.x - r.position.x > 0.02:
				next.append(Rect2(r.position.x, r.position.y, c.position.x - r.position.x, r.size.y))
			if r.end.x - c.end.x > 0.02:
				next.append(Rect2(c.end.x, r.position.y, r.end.x - c.end.x, r.size.y))
			if c.position.y - r.position.y > 0.02:
				next.append(Rect2(c.position.x, r.position.y, c.size.x, c.position.y - r.position.y))
			if r.end.y - c.end.y > 0.02:
				next.append(Rect2(c.position.x, c.end.y, c.size.x, r.end.y - c.end.y))
		out = next
	return out


func _wall_box(body: StaticBody3D, n: Vector3, t: Vector3, s0: float, s1: float, d0: float, 
		d1: float, y0: float, y1: float) -> void :
	var lo: = minf(s0, s1)
	var hi: = maxf(s0, s1)
	if hi - lo < 0.02:
		return
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	var along: = (t * (hi - lo)).abs()
	var across: = (n * (d1 - d0)).abs()
	bs.size = Vector3(along.x + across.x, y1 - y0, along.z + across.z)
	cs.shape = bs
	cs.position = n * (d0 + d1) * 0.5 + t * (lo + hi) * 0.5 + Vector3(0.0, (y0 + y1) * 0.5, 0.0)
	body.add_child(cs)




func _register() -> void :
	if game == null or game.get("arena") == null:
		return
	var wi: = HALF - WALL
	for k in 4:
		var n: = _side_n(k)
		var t: = _side_t(k)
		for sg: float in [-1.0, 1.0]:
			var mid: = sg * (DOOR_HW + HALF) * 0.5
			var p: = centre + n * (wi + HALF) * 0.5 + t * mid
			var along: = (t * (HALF - DOOR_HW)).abs()
			var across: = (n * WALL).abs()
			var id: int = game.arena.add_box(p, Vector3(along.x + across.x, ROOF_UNDER, along.z + across.z), 
				null, {"phantom": true, "walk": false})
			if id >= 0:
				game.arena.boxes[id]["bunker"] = true
				_boxes.append(id)








func tick_view(watcher: int) -> void :
	if not built or fallen or game == null:
		return
	var now: = float(SimClock.ms()) * 0.001
	var dt: = clampf(now - _view_t, 0.0, 0.25) if _view_t > 0.0 else 0.0
	_view_t = now
	var open: = _ghost < 0.999
	var any: = false
	for s in game.near(centre, HALF + 2.0):
		if not is_instance_valid(s) or s.dead or (watcher >= 0 and s.team != watcher):
			continue
		if contains(s.global_position, KEEP_PAD if open else OPEN_INSET):
			any = true
			break
	if any:
		_ghost_seen = now

	var tr = game.get("trench")
	if _rubble != null and tr != null and tr.strokes.size() != _rubble_seen:
		_place_rubble()
	var want: = ghost if now - _ghost_seen < HOLD_S else 1.0
	if absf(_ghost - want) < 0.001:
		return
	_ghost = move_toward(_ghost, want, FADE_RATE * maxf(dt, 1.0 / 60.0))
	_apply_ghost()


func _apply_ghost() -> void :
	var on: = _ghost < 0.999
	if on and _ghost_mat == null:


		_ghost_mat = ShaderMaterial.new()
		_ghost_mat.shader = GHOST_SHADER
		_ghost_mat.render_priority = RoofView.RANK_FIRST
		_ghost_mat.set_shader_parameter("rim", ghost_rim)


		_ghost_plain = ShaderMaterial.new()
		_ghost_plain.shader = GHOST_SHADER
		_ghost_plain.render_priority = RoofView.RANK_FIRST
		_ghost_plain.set_shader_parameter("rim", 0.0)
	if on:
		var tint: = Color(0.66, 0.65, 0.62)
		if StructureMat.winter:
			tint = tint.lerp(Color(0.86, 0.88, 0.9), 0.55)
		for gm: ShaderMaterial in [_ghost_mat, _ghost_plain]:
			gm.set_shader_parameter("tint", tint)
			gm.set_shader_parameter("alpha", _ghost)
	for mi in _roof_meshes:
		if not is_instance_valid(mi):
			continue
		mi.material_override = (_ghost_mat if _concrete.has(mi) else _ghost_plain) if on else null
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if on\
		else GeometryInstance3D.SHADOW_CASTING_SETTING_ON



func ghost_alpha() -> float:
	return _ghost








func drop_antenna(lean: = Vector3.ZERO, quiet: = false) -> void :
	if antenna_down or _antenna == null or not is_instance_valid(_antenna):
		return
	antenna_down = true
	var node: = _antenna
	_antenna = null
	for mi: MeshInstance3D in node.find_children("*", "MeshInstance3D", true, false):
		_roof_meshes.erase(mi)
		mi.material_override = null
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mi.visible = true
	if quiet or game == null or not is_instance_valid(game) or not node.is_inside_tree():
		node.queue_free()
		return

	var base: = node.global_transform
	node.get_parent().remove_child(node)
	game.add_child(node)
	node.global_transform = base
	var ld: = Vector3(lean.x, 0.0, lean.z)
	if ld.length_squared() < 0.0001:
		ld = Vector3(base.origin.x - centre.x, 0.0, base.origin.z - centre.z)
	if ld.length_squared() < 0.0001:
		ld = Vector3.RIGHT
	ld = ld.normalized()
	var axis: = Vector3.UP.cross(ld).normalized()
	var h: float = float((bake().get("antenna", {}) as Dictionary).get("h", 5.3))

	var end_ang: = clampf(acos(clampf( - (base.origin.y - centre.y) / h, -0.95, 0.2)), deg_to_rad(80.0), deg_to_rad(118.0))
	var tw: Tween = game.create_tween()
	tw.tween_method(_antenna_pose.bind(node, base, axis, end_ang), 0.0, 1.0, 1.1 + 0.05 * h)\
	.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(_antenna_broke.bind(game, node, ld, h))


static func _antenna_pose(x: float, node: Node3D, base: Transform3D, axis: Vector3, end_ang: float) -> void :
	if is_instance_valid(node):
		node.global_transform = Transform3D(Basis(axis, end_ang * x) * base.basis, base.origin)


static func _antenna_broke(g: Node, node: Node3D, ld: Vector3, h: float) -> void :
	if not is_instance_valid(node):
		return
	if g != null and is_instance_valid(g) and g.has_method("spawn_dust"):
		var foot: = node.global_position
		var tip: = foot + node.global_transform.basis.y.normalized() * h
		for p: Vector3 in [tip, foot.lerp(tip, 0.5)]:
			g.spawn_dust(Vector3(p.x, maxf(p.y, 0.2), p.z), ld + Vector3(0.0, 0.3, 0.0), 4, 1.6, 2.2)
		g.on_sound(null, tip, Game.Sfx.IMPACT, true, 3.0)
	node.queue_free()




func sheds(section: String) -> bool:
	if section != "antenna":
		return false
	drop_antenna()
	return true







func _lay_rubble() -> void :
	if roof <= 0 or fob == null or not is_instance_valid(fob) or _rubble != null:
		return
	var src: Array = _roof_parts().get("rubble_lump", [])
	var rows: Array = ((bake().get("variants", {}) as Dictionary).get(str(roof), {}) as Dictionary).get("rubble", [])
	if src.is_empty() or rows.is_empty():
		return
	_rubble_rows.clear()
	for r: Array in rows:
		var b: = Basis.from_euler(Vector3(float(r[4]), float(r[3]), float(r[5]))).scaled_local(
			Vector3(float(r[6]), float(r[7]), float(r[8])))
		_rubble_rows.append(Transform3D(b, Vector3(float(r[0]), float(r[1]), float(r[2]))))
	var mm: = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = src[0]
	mm.instance_count = _rubble_rows.size()
	_rubble = MultiMeshInstance3D.new()
	_rubble.name = "BunkerFobRubble"
	_rubble.multimesh = mm
	_rubble.material_override = concrete_material(0, true)
	_rubble.custom_aabb = AABB(Vector3( - HALF - 2.0, -0.2, - HALF - 2.0), Vector3(2.0 * HALF + 4.0, 1.4, 2.0 * HALF + 4.0))
	fob.add_child(_rubble)
	_place_rubble()




func _place_rubble() -> void :
	if _rubble == null or not is_instance_valid(_rubble):
		return
	var tr = game.get("trench") if game != null else null
	_rubble_seen = tr.strokes.size() if tr != null else -1
	var runs = tr.get("runs") if tr != null else null
	var mm: = _rubble.multimesh
	for i in _rubble_rows.size():
		var t: = _rubble_rows[i]
		var w: = centre + t.origin
		if runs != null and runs.sdf(w.x, w.z) < 0.3:
			t = Transform3D(Basis.from_scale(Vector3.ZERO), t.origin)
		mm.set_instance_transform(i, t)



func rubble_lying() -> int:
	var tr = game.get("trench") if game != null else null
	var runs = tr.get("runs") if tr != null else null
	var n: = 0
	for t in _rubble_rows:
		var w: = centre + t.origin
		if runs == null or runs.sdf(w.x, w.z) >= 0.3:
			n += 1
	return n if _rubble != null else 0
