class_name RoomLooks
extends RefCounted
































const DIR: = "res://Assets/Buildings/Rooms/"
const ARRAY: = "res://Assets/Buildings/Rooms/rooms_albedo.png"

static var old: bool = UserArgs.args.has("--oldroomlook")


const PARQUET: = 1
const BOARDS: = 2
const LINO: = 3
const LINO_PRINT: = 4
const TILE: = 5
const TERRAZZO: = 6
const CONCRETE: = 7
const CEMENT: = 8
const STRIPE: = 9
const LATTICE: = 10
const FLORAL: = 11
const GEO: = 12
const PAINT: = 13
const WALL_TILE: = 14
const VENEER: = 15
const FABRIC: = 16

const KITCHEN: = 17
const PAPERS: = [STRIPE, LATTICE, FLORAL, GEO]


const PARAMS: = ["rooms_on", "rooms_albedo", "rooms_m", "rooms_mean", "rooms_detail"]

static var _asked: = false
static var _tex: TextureLayered = null
static var _man: = {}
static var _baked: = -1




static func on() -> bool:
	if old:
		return false
	if _baked < 0:
		_baked = 1 if ResourceLoader.exists(ARRAY) else 0
	return _baked == 1



static func manifest() -> Dictionary:
	if _man.is_empty() and FileAccess.file_exists(DIR + "rooms.json"):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "rooms.json"))
		if parsed is Dictionary:
			_man = parsed
	return _man




static func preload_now() -> void :
	if _asked or _tex != null or not on():
		return
	_asked = true
	if ResourceLoader.load_threaded_request(ARRAY) != OK:
		_asked = false




static func texture() -> TextureLayered:
	if _tex != null or not on():
		return _tex
	if _asked:
		var st: = ResourceLoader.load_threaded_get_status(ARRAY)
		if st == ResourceLoader.THREAD_LOAD_LOADED or st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_tex = ResourceLoader.load_threaded_get(ARRAY) as TextureLayered
	if _tex == null:
		_tex = load(ARRAY) as TextureLayered
	return _tex



static func dress(m: ShaderMaterial) -> void :
	if not on():
		return
	var t: = texture()
	if t == null:
		return
	var man: = manifest()
	m.set_shader_parameter("rooms_albedo", t)
	m.set_shader_parameter("rooms_m", float(man.get("metres", 2.0)))
	m.set_shader_parameter("rooms_mean", float(man.get("mean", 0.5)))
	m.set_shader_parameter("rooms_on", 1.0)






static func _dice(seed_v: int, s: int, k: int, room: int, salt: int) -> float:
	var h: int = seed_v * 73856093 ^ s * 19349663 ^ k * 83492791 ^ room * 2654435761 ^ salt * 40503
	h = (h ^ (h >> 13)) * 1274126177
	h = h ^ (h >> 16)
	return float(h & 65535) / 65535.0


static func _pick(d: float, looks: Array, shares: Array) -> int:
	var acc: = 0.0
	for i in looks.size():
		acc += float(shares[i])
		if d < acc:
			return int(looks[i])
	return int(looks[looks.size() - 1])



static func _flat_of(room: int) -> int:
	if room == PanelLayout.Room.W_YARD or room == PanelLayout.Room.S_W:
		return 0
	if room == PanelLayout.Room.E_YARD or room == PanelLayout.Room.S_E:
		return 1
	return -1




static func use_of(L: PanelLayout, s: int, k: int, room: int) -> String:
	if room == PanelLayout.Room.STAIR:
		return "stair"
	if room == PanelLayout.Room.HALL:
		return "hall"
	if L.mall:
		return "shop" if k == 0 else "office"
	if k == 0:
		match L.ground(s):
			PanelLayout.Ground.SHOP:
				var street: = room == PanelLayout.Room.S_W or room == PanelLayout.Room.S_MID or room == PanelLayout.Room.S_E
				return "shop" if street else "stock"
			PanelLayout.Ground.HALL:
				return "canteen"
			PanelLayout.Ground.WORKS:
				return "works"
		if room == PanelLayout.Room.E_YARD:
			return "lobby"
	return "kitchen" if room == PanelLayout.Room.S_MID else "flat"



static func wall_look(L: PanelLayout, style_v: int, s: int, k: int, room: int) -> int:
	var desert: = style_v == MatchConfig.Style.DESERT
	var use: = use_of(L, s, k, room)
	match use:
		"stair", "hall":
			return 0
		"kitchen":
			return KITCHEN if _dice(L.seed, s, k, room, 3) < (0.4 if desert else 0.55) else PAINT
		"flat":
			if desert:
				return PAINT

			var mine: = int(_dice(L.seed, s, k, room, 5) * 4.0) % 4
			var other_room: = _partner(room)
			var theirs: = int(_dice(L.seed, s, k, other_room, 5) * 4.0) % 4
			if mine == theirs and room > other_room:
				mine = (mine + 1 + int(_dice(L.seed, s, k, room, 7) * 3.0)) % 4
			return int(PAPERS[mine])
		"office":
			return GEO if not desert and _dice(L.seed, s, k, room, 9) < 0.3 else PAINT
	return PAINT



static func _partner(room: int) -> int:
	match room:
		PanelLayout.Room.W_YARD:
			return PanelLayout.Room.S_W
		PanelLayout.Room.S_W:
			return PanelLayout.Room.W_YARD
		PanelLayout.Room.E_YARD:
			return PanelLayout.Room.S_E
		PanelLayout.Room.S_E:
			return PanelLayout.Room.E_YARD
	return room



static func floor_look(L: PanelLayout, style_v: int, s: int, k: int, room: int) -> int:
	var desert: = style_v == MatchConfig.Style.DESERT
	var use: = use_of(L, s, k, room)
	var d: = _dice(L.seed, s, k, room, 11)
	match use:
		"stair":
			return 0
		"hall", "lobby":
			return TERRAZZO if (k == 0 or desert) else LINO
		"kitchen":
			if desert:
				return _pick(d, [TILE, CEMENT], [0.6, 0.4])
			return _pick(d, [LINO, TILE, LINO_PRINT], [0.5, 0.35, 0.15])
		"flat":

			var fl: = _flat_of(room)
			var df: = _dice(L.seed, s, k, 100 + fl, 13)
			if _dice(L.seed, s, k, room, 17) < 0.2:
				df = d
			if desert:
				return _pick(df, [CEMENT, TERRAZZO, TILE], [0.45, 0.3, 0.25])
			return _pick(df, [PARQUET, BOARDS, LINO_PRINT], [0.45, 0.3, 0.25])
		"shop":
			return _pick(d, [TERRAZZO, TILE], [0.6, 0.4])
		"stock", "works":
			return CONCRETE
		"canteen":
			return _pick(d, [TILE, TERRAZZO], [0.5, 0.5])
		"office":
			return _pick(d, [LINO, LINO_PRINT], [0.6, 0.4])
	return LINO
