class_name RoomReal
extends RefCounted
































const LOOKS: = preload("res://scripts/world/room_looks.gd")
const DIR: = "res://Assets/Buildings/Rooms/"
const FULL: = {"rooms_albedo": "rooms_surf_albedo.png", "rooms_normal": "rooms_surf_normal.png", "kit_albedo": "kit_albedo.png", 
	"kit_normal": "kit_normal.png"}
const SHAPES: = DIR + "kit_shapes.res"
static var off: bool = UserArgs.args.has("--oldroomkit") or UserArgs.args.has("--oldroomlook")

const HALF_TO: = 3

const HOLD_MS: = 20000


const PARQUET: = 1
const STRIP: = 2
const BOARDS: = 3
const LAMINATE: = 4
const LINO_PRINT: = 5
const LINO: = 6
const TILE_BROWN: = 7
const TILE_CHECK: = 8
const MOSAIC: = 9
const TILE_SMALL: = 10
const CONCRETE: = 11
const TERRACOTTA: = 12
const TILE_CHECK2: = 13
const DEBRIS: = 14
const P_STRIPE: = 15
const P_DAMASK: = 16
const P_LEAVES: = 17
const P_OGEE: = 18
const PAINT: = 19
const PEEL: = 20
const FLAKED: = 21
const WHITE: = 22
const WALL_TILE: = 23
const PLASTER: = 24
const BURNT: = 25
const PANEL: = 26
const KITCHEN: = 31
const PAPERS: = [P_STRIPE, P_DAMASK, P_LEAVES, P_OGEE]

const ALONG_Z: = 32
const YARD_HI: = 64
const LEVEL_AT: = 7
const OPEN_FLOOR: = 3

const FURN: = 512

const PARAMS: = ["rooms_real", "rooms_kit", "rooms_normal", "rooms_metres", "rooms_on", "rooms_albedo", "rooms_m", "rooms_mean"]

static var _have: = -1



static func on() -> bool:
	if off:
		return false
	if _have < 0:
		_have = 1
		for f: String in FULL.values():
			if not ResourceLoader.exists(DIR + f):
				_have = 0
		if not ResourceLoader.exists(SHAPES) or Quality.is_compat():
			_have = 0
	return _have == 1





static func bits(L: PanelLayout) -> int:
	return (0 if L.long_x else ALONG_Z) | (0 if L.yard_lo else YARD_HI)



static func level(L: PanelLayout, s: int, k: int, room: int) -> int:
	if L.open_floors():
		return OPEN_FLOOR
	var d: float = LOOKS._dice(L.seed, s, k, room, 23) + float(L.war) * 0.13
	return 0 if d < 0.42 else (1 if d < 0.84 else 2)


static func _side(L: PanelLayout, s: int, k: int, room: int, look: int) -> int:
	return look | bits(L) | (level(L, s, k, room) << LEVEL_AT)



static func wall_side(L: PanelLayout, style_v: int, s: int, k: int, room: int, burnt: bool) -> int:
	return _side(L, s, k, room, wall_look(L, style_v, s, k, room, burnt))


static func floor_side(L: PanelLayout, style_v: int, s: int, k: int, room: int, burnt: bool) -> int:
	return _side(L, s, k, room, floor_look(L, style_v, s, k, room, burnt))


static func wall_look(L: PanelLayout, style_v: int, s: int, k: int, room: int, burnt: bool) -> int:
	var desert: = style_v == MatchConfig.Style.DESERT
	var use: String = LOOKS.use_of(L, s, k, room)
	var d: float = LOOKS._dice(L.seed, s, k, room, 3)
	if burnt and use != "hall" and use != "stair":
		return BURNT
	match use:
		"hall", "stair":

			var b: float = LOOKS._dice(L.seed, 0, k, 91, 5)
			return PEEL if b < 0.65 else PAINT
		"kitchen":
			return KITCHEN if d < 0.75 else PEEL
		"flat":
			if desert:
				return PAINT if d < 0.5 else PEEL

			if LOOKS._dice(L.seed, s, k, room, 9) < 0.14:
				return PEEL
			var mine: = int(LOOKS._dice(L.seed, s, k, room, 5) * 4.0) % 4
			var other_room: int = LOOKS._partner(room)
			var theirs: = int(LOOKS._dice(L.seed, s, k, other_room, 5) * 4.0) % 4
			if mine == theirs and room > other_room:
				mine = (mine + 1 + int(LOOKS._dice(L.seed, s, k, room, 7) * 3.0)) % 4
			return int(PAPERS[mine])
		"shop":
			return PAINT if d < 0.6 else WHITE
		"stock", "works":
			return WHITE if d < 0.7 else PEEL
		"canteen":
			return PEEL if d < 0.5 else PAINT
		"lobby":
			return PEEL if d < 0.7 else PAINT
		"office":
			return PAINT if d < 0.7 else P_OGEE
	return PAINT


static func floor_look(L: PanelLayout, style_v: int, s: int, k: int, room: int, burnt: bool) -> int:
	var desert: = style_v == MatchConfig.Style.DESERT
	var use: String = LOOKS.use_of(L, s, k, room)
	var d: float = LOOKS._dice(L.seed, s, k, room, 11)

	var dh: float = LOOKS._dice(L.seed, 0, k, 77, 11)
	if burnt and use != "hall" and use != "stair":
		return DEBRIS
	match use:
		"stair":
			return 0
		"hall", "lobby":
			if k == 0:
				return MOSAIC if dh < 0.7 else TILE_CHECK
			if desert:
				return TERRACOTTA if dh < 0.6 else TILE_SMALL
			return LINO if dh < 0.45 else (TILE_SMALL if dh < 0.75 else MOSAIC)
		"kitchen":
			if desert:
				return TILE_BROWN if d < 0.6 else TERRACOTTA
			return LINO_PRINT if d < 0.45 else (TILE_BROWN if d < 0.8 else TILE_CHECK2)
		"flat":

			var fl: int = LOOKS._flat_of(room)
			var df: float = LOOKS._dice(L.seed, s, k, 100 + fl, 13)
			if LOOKS._dice(L.seed, s, k, room, 17) < 0.25:
				df = d
			if desert:
				return TERRACOTTA if df < 0.4 else (MOSAIC if df < 0.65 else TILE_BROWN)
			if df < 0.3:
				return PARQUET
			if df < 0.52:
				return STRIP
			if df < 0.72:
				return BOARDS
			if df < 0.82:
				return LAMINATE
			return LINO_PRINT
		"shop":
			return TILE_CHECK if d < 0.4 else (MOSAIC if d < 0.75 else TILE_SMALL)
		"stock", "works":
			return CONCRETE
		"canteen":
			return TILE_BROWN if d < 0.5 else TILE_SMALL
		"office":
			return LINO if d < 0.45 else (LAMINATE if d < 0.8 else TILE_SMALL)
	return LINO




enum Load{NONE, ASKED, READY}
static var state: = Load.NONE

static var res: = {}
static var half: = false
static var _paths: = {}

static var _mats: Array = []

static var _kits: = {}
static var _last_open: = 0

static var far: = false
static var _folded: = false

static var loads: = 0
static var releases: = 0
static var load_ms: = 0.0
static var _asked_at: = 0

const KIT: = preload("res://scripts/world/room_kit.gd")



static func register(m: ShaderMaterial) -> void :
	if not on():
		return
	if not _mats.has(m):
		_mats.append(m)
	_dress(m)


static func _dress(m: ShaderMaterial) -> void :
	if state == Load.READY:
		m.set_shader_parameter("rooms_albedo", res["rooms_albedo"])
		m.set_shader_parameter("rooms_normal", res["rooms_normal"])
		m.set_shader_parameter("rooms_metres", _metres())
		m.set_shader_parameter("rooms_real", 1.0)
		m.set_shader_parameter("rooms_kit", 1.0 if _folded else 0.0)
		m.set_shader_parameter("rooms_on", 0.0)

		var st: Variant = m.get_shader_parameter("style")
		if st != null and int(st) == MatchConfig.Style.DESERT:
			m.set_shader_parameter("rooms_floor_tone", 1.06)
			m.set_shader_parameter("rooms_wall_tone", 0.88)
			m.set_shader_parameter("rooms_bump", 0.6)
	else:
		m.set_shader_parameter("rooms_real", 0.0)
		m.set_shader_parameter("rooms_kit", 0.0)
		m.set_shader_parameter("rooms_on", 0.0)
		m.set_shader_parameter("rooms_albedo", null)
		m.set_shader_parameter("rooms_normal", null)


static var _m: = PackedFloat32Array()



static func _metres() -> PackedFloat32Array:
	if _m.is_empty():
		_m.resize(28)
		_m.fill(2.0)
		var p: = DIR + "rooms_surf.json"
		var rows: Array = METRES
		if FileAccess.file_exists(p):
			var man: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
			if man is Dictionary:
				rows = []
				for l: Dictionary in (man as Dictionary).get("layers", []):
					rows.append(float(l["metres"]))
		for i in mini(rows.size(), 28):
			_m[i] = float(rows[i])
	return _m



const METRES: = [3.4, 2.0, 2.0, 1.7, 2.0, 2.4, 1.7, 3.0, 2.0, 2.4, 3.0, 2.2, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 2.0, 1.8, 2.0, 2.0, 1.5, 1.9, 
	2.0, 2.1, 2.4]




static func touch(blk, s: int, k: int, cut: bool) -> void :
	var id: int = blk.get_instance_id()
	var kit = _kits.get(id)
	if kit != null and not is_instance_valid(kit):
		_kits.erase(id)
		kit = null
	if not cut:
		if kit != null:
			kit.close(s, k)
			if kit.empty():
				_kits.erase(id)
				kit.queue_free()
				_last_open = SimClock.ms()
		return
	if not on():
		return
	if kit == null:
		kit = KIT.new()
		kit.name = "RoomKit"
		kit.blk = blk
		blk.add_child(kit)
		_kits[id] = kit
	kit.open(s, k)
	ask()



static func house(id: int, kit) -> void :
	if not on():
		return
	_kits[id] = kit
	ask()


static func house_closed(id: int) -> void :
	if _kits.erase(id):
		_last_open = SimClock.ms()



static func ask(preset: = -1) -> void :
	if state != Load.NONE or not on():
		return
	if preset < 0:
		preset = _preset()
	half = preset <= HALF_TO
	_paths.clear()
	for key: String in FULL:
		var f: String = FULL[key]
		if half and ResourceLoader.exists(DIR + f.replace(".png", "_half.png")):
			f = f.replace(".png", "_half.png")
		_paths[key] = DIR + f
	_paths["shapes"] = SHAPES
	for p: String in _paths.values():
		ResourceLoader.load_threaded_request(p)
	state = Load.ASKED
	_asked_at = Time.get_ticks_usec()
	_last_open = SimClock.ms()


static func _preset() -> int:
	var tree: = Engine.get_main_loop() as SceneTree
	if tree != null:
		for n in tree.root.get_children():
			var q: Variant = n.get("quality")
			if q != null:
				return int(q.preset)
	return Quality.Preset.HIGH




static func pump(game) -> bool:

	if _kits.is_empty() and game != null:
		var fv = game.get("floor_view")
		if fv != null and is_instance_valid(fv):
			var cl: Variant = fv.get("_clicked")


			if cl != null and is_instance_valid(cl) and (cl is PanelBlock or (cl is BuildingGen.Building and bool(cl.get("is_vhouse")))):
				ask(int(game.quality.preset) if game.get("quality") != null else -1)
				_last_open = SimClock.ms()
	if state == Load.NONE and _kits.is_empty():
		return false
	if state == Load.ASKED:
		for p: String in _paths.values():
			var st: = ResourceLoader.load_threaded_get_status(p)
			if st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				return false
		_take()
		return true
	if _kits.is_empty():
		if state == Load.READY and SimClock.ms() - _last_open > HOLD_MS:
			release()
			return true
		return false
	if state == Load.NONE:
		ask()
		return false
	var zoom: = 30.0
	var cam: Camera3D = game.get("camera") if game != null else null
	if cam != null and cam.projection == Camera3D.PROJECTION_ORTHOGONAL:
		zoom = cam.size
	return _step(STEP_US, zoom, cam)


static func _step(budget_us: int, zoom: float, cam: Camera3D) -> bool:
	var did: = false
	if ( not far and zoom > KIT.FAR) or (far and zoom < KIT.FAR_IN):
		far = not far
		for id in _kits:
			if is_instance_valid(_kits[id]):
				_kits[id]._show()
		did = true
	var whole: = true
	var blocks: = false
	var t0: = Time.get_ticks_usec()
	for id in _kits.keys():
		var kit = _kits[id]
		if not is_instance_valid(kit):
			_kits.erase(id)
			continue
		if not far and Time.get_ticks_usec() - t0 < budget_us:
			did = kit.step(budget_us, zoom, cam) or did
		if kit.house:

			kit.fold(kit.whole() and not far)
			continue
		blocks = true
		whole = whole and kit.whole()

	var fold: = blocks and whole and not far
	if fold != _folded:
		_folded = fold
		for m: ShaderMaterial in _mats:
			m.set_shader_parameter("rooms_kit", 1.0 if _folded else 0.0)
		did = true
	return did



const STEP_US: = 900


static func _take() -> void :
	res.clear()
	for key: String in _paths:
		res[key] = ResourceLoader.load_threaded_get(_paths[key])
	for key: String in res:
		if res[key] == null:

			res.clear()
			state = Load.NONE
			_have = 0
			return
	state = Load.READY
	loads += 1
	load_ms = float(Time.get_ticks_usec() - _asked_at) / 1000.0
	for m: ShaderMaterial in _mats:
		_dress(m)



static func release() -> void :
	for id in _kits:
		if is_instance_valid(_kits[id]):
			_kits[id].clear()
	res.clear()
	_paths.clear()
	KIT.forget()
	_folded = false
	state = Load.NONE
	releases += 1
	for m: ShaderMaterial in _mats:
		_dress(m)










const WARM_FRAMES: = 4
static var warm_on: bool = not UserArgs.args.has("--noroomwarm")
static var warmed: = false


static func warm(game) -> void :
	if warmed or not warm_on or not on() or game == null or not game.is_inside_tree():
		return
	var arena = game.get("arena")
	var blocks = arena.get("blocks") if arena != null else null
	var block = blocks[0] if blocks != null and not (blocks as Array).is_empty() and is_instance_valid(blocks[0]) else null

	var houses = load("res://scripts/world/room_house.gd")
	var vhouse: bool = houses.any(arena)

	var roofs = load("res://scripts/ui/roof_wipe.gd")
	if block == null and not vhouse and not roofs.any(arena):
		return
	warmed = true
	var holder: = Node3D.new()
	holder.name = "RoomWarm"
	holder.process_mode = Node.PROCESS_MODE_DISABLED
	var pivot: Node3D = game.get("_cam_pivot")
	var cam: Camera3D = game.get_viewport().get_camera_3d()
	(pivot if pivot != null else game).add_child(holder)
	if pivot != null and not BuildWarm.covered and cam != null:
		holder.global_position = pivot.global_position - cam.global_transform.basis.z * BuildWarm.BEHIND_M
	var kit: Array = KIT.materials()
	if block != null:
		_twin(holder, block.cut_material(block.style, 0), true, GeometryInstance3D.SHADOW_CASTING_SETTING_ON)
	if vhouse:
		houses.warm(holder, arena)
	roofs.warm(holder, arena)
	_twin(holder, kit[0], true, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	_twin(holder, kit[1], true, GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	_twin(holder, kit[0], false, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY)

	for n in holder.get_children():
		if n is GeometryInstance3D:
			(n as GeometryInstance3D).layers = 1 | RoomLights.CAST_LAYER
	var lamp: = SpotLight3D.new()
	lamp.set_script(RoomLights.DOUSED)
	lamp.rotation = Vector3( - PI * 0.5, 0.0, 0.0)
	lamp.position = Vector3(0.2, 0.6, 0.2)
	lamp.spot_range = 2.0
	lamp.spot_angle = 60.0
	lamp.light_energy = 0.001
	lamp.shadow_enabled = true
	lamp.shadow_caster_mask = RoomLights.CAST_LAYER
	holder.add_child(lamp)
	game.get_tree().process_frame.connect(Callable(load("res://scripts/world/room_real.gd"), "_warm_down").bind(holder, WARM_FRAMES), 
		CONNECT_ONE_SHOT)


static func _warm_down(holder: Node3D, left: int) -> void :
	if not is_instance_valid(holder):
		return
	if left <= 1 or not holder.is_inside_tree():
		holder.queue_free()
		return
	holder.get_tree().process_frame.connect(Callable(load("res://scripts/world/room_real.gd"), "_warm_down").bind(holder, left - 1), 
		CONNECT_ONE_SHOT)



static func _twin(holder: Node3D, mat: Material, whole: bool, cast: int) -> void :
	var v: = PackedVector3Array([Vector3(0, 0, 0), Vector3(1, 0, 0), Vector3(1, 0, 1), Vector3(0, 0, 1)])
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	if whole:
		var n: = PackedVector3Array()
		n.resize(4)
		n.fill(Vector3.UP)
		var c: = PackedColorArray()
		c.resize(4)
		c.fill(Color(0.6, 0.6, 0.6, 0.0))
		var uv: = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		var uv2: = PackedVector2Array()
		uv2.resize(4)
		uv2.fill(Vector2(3.0 + 16.0, 0.0))
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_COLOR] = c
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_TEX_UV2] = uv2
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: = MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = mat
	mi.cast_shadow = cast
	holder.add_child(mi)



static func flush() -> void :
	if not on() or _kits.is_empty():
		return
	ask()
	if state == Load.ASKED:
		_take()
	while _step(1000000, 14.0, null):
		pass
