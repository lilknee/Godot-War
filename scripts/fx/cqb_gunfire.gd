class_name CqbGunfire
extends RefCounted
















































const BANK: = "res://Assets/Audio/cqb_gunfire/bank.json"
const DIR: = "res://Assets/Audio/cqb_gunfire/"

enum Room{HALL, CAFETERIA, CATACOMBS, CORRIDOR}
const ROOM_NAMES: = ["hall", "cafeteria", "catacombs", "corridor"]
enum Tier{NEAR, ROOM, NEXT}
const TIER_NAMES: = ["near", "room", "next"]



const FROM_PCT: = 50.0

const FULL_PCT: = 72.0


const NEAR_D: = 8.0
const ROOM_D: = 14.0
const NEXT_D: = 20.0


const SCREEN_IN: = 0.6
const SCREEN_OUT: = 1.1

const LEAST: = 0.03
const ALONE: = 0.97




const REF_LOUD: = -22.0
const PUNCH_DB: = 1.5
const PUNCH_FALL: = 12.0
const SPACE_DB: = -0.5
const SPACE_ALONE_DB: = 1.0
const NEXT_DB: = -4.0




const ROOM_DB: = [-2.0, 0.0, 0.0, 0.0]

const JITTER_DB: = 1.0
const JITTER_ST: = 0.6


const RING: = 4
const RING_FADE: = 0.8
const PUNCH_RING: = 3
const PUNCH_FADE: = 0.12


const HALL_M2: = 320.0
const BIG_M2: = 110.0

const INSET: = 0.15







static func guns_table() -> Dictionary:
	return {
		Gunfire.Fam.AK: [["ak47", 1.0, 0.0]], 
		Gunfire.Fam.R556: [["ak5", 1.0, 0.0], ["ak47", 1.04, -0.5]], 
		Gunfire.Fam.R308: [["ak4", 1.0, 1.0], ["ak47", 0.917, 1.0]], 
		Gunfire.Fam.MG: [["ak4", 0.944, 1.5], ["ak47", 0.89, 1.5]], 
		Gunfire.Fam.PKM: [["ak4", 0.917, 2.5], ["ak47", 0.87, 2.5]], 
		Gunfire.Fam.R338: [["ak4", 0.84, 4.0], ["ak47", 0.8, 4.0]], 
		Gunfire.Fam.PISTOL: [["sig", 1.0, -2.0], ["ppk", 0.944, -2.0]], 
	}
const BUS: = &"CqbRoom"

const RIFLE_GUNS: = ["ak47", "ak4", "ak5"]

static var on: bool = not UserArgs.args.has("--nocqbgunfire")
static var from_pct: float = _arg("--cqbfrom=", FROM_PCT)
static var full_pct: float = _arg("--cqbfull=", FULL_PCT)
static var trim_db: float = _arg("--cqbdb=", 0.0)


var force_room: = -1

var force_next: = false

var gunfire = null
var audio = null
var _guns: = {}
var _rifles: Array = []
var _gunner: = -1
var _loaded: = false
var _groups: = {}
var _loading: Array = []
var _rooms_have: = {}
var _ring: = {}
var _punch: = {}
var _made: = false
var _ring_swept: = 0.0

var stats: = {"room": 0, "alone": 0, "blend": 0, "field_cut": 0, "none": 0, "closed": 0}
var room_n: = PackedInt32Array([0, 0, 0, 0])
var tier_n: = PackedInt32Array([0, 0, 0])


var last: = [0.0, -1, -1, 0.0, 0]

var total: = 0
var total_alone: = 0


static func _arg(flag: String, fallback: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(flag):
			return float(a.substr(flag.length()))
	return fallback


func _init(gf) -> void :
	gunfire = gf
	audio = gf.audio
	_guns = guns_table()
	_rifles = [Gunfire.Fam.R556, Gunfire.Fam.AK, Gunfire.Fam.R308]
	_gunner = Gunfire.Fam.PKM
	if not FileAccess.file_exists(BANK):
		push_warning("CqbGunfire: no bank at %s -- run tools/bake_cqb_gunfire.py. Shots indoors stay the field's." % BANK)
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(BANK))
	if typeof(data) != TYPE_DICTIONARY:
		return
	for e: Dictionary in data.get("samples", []):
		var key: = "%s|%s|%s" % [e.get("room", ""), e.get("gun", ""), e.get("tier", "")]
		var g: Dictionary = _groups.get(key, {})
		if g.is_empty():

			g = {"streams": [], "loud": [], "order": PackedInt32Array(), "next": 0}
			_groups[key] = g
		_loading.append([DIR + String(e["file"]), g, (g["streams"] as Array).size()])
		(g["streams"] as Array).append(null)
		(g["loud"] as Array).append(float(e.get("loud", REF_LOUD)))
	for item in _loading:
		ResourceLoader.load_threaded_request(item[0], "AudioStream")



func live() -> bool:
	return on and _loaded



func tick() -> void :
	if not _loaded:
		_poll()
		return
	var now: float = audio._t
	if now - _ring_swept > 2.0 and not (_ring.is_empty() and _punch.is_empty()):
		_ring_swept = now
		for rings: Dictionary in [_ring, _punch]:
			var gone: Array = []
			for key in rings:
				var any: = false
				for v in rings[key]:
					if audio.gun_alive(v[0], v[1]):
						any = true
						break
				if not any:
					gone.append(key)
			for key in gone:
				rings.erase(key)



func loading() -> bool:
	for item in _loading:
		if ResourceLoader.load_threaded_get_status(item[0]) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			return true
	return false


func _poll() -> void :
	if _loading.is_empty():
		return
	var still: Array = []
	for item in _loading:
		var st: = ResourceLoader.load_threaded_get_status(item[0])
		if st == ResourceLoader.THREAD_LOAD_LOADED:
			(item[1]["streams"] as Array)[int(item[2])] = ResourceLoader.load_threaded_get(item[0]) as AudioStream
		elif st == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			still.append(item)
		else:
			push_warning("CqbGunfire: could not load %s" % item[0])
	_loading = still
	if not _loading.is_empty():
		return
	for key in _groups.keys():
		var g: Dictionary = _groups[key]
		var keep: Array = []
		var loud: Array = []
		for i in (g["streams"] as Array).size():
			if g["streams"][i] != null:
				keep.append(g["streams"][i])
				loud.append(float(g["loud"][i]))
		if keep.is_empty():
			_groups.erase(key)
			continue
		g["streams"] = keep
		g["loud"] = loud
	for key in _groups:
		var parts: PackedStringArray = String(key).split("|")
		_rooms_have["%s|%s" % [parts[0], parts[1]]] = true



	for rn in ROOM_NAMES:
		for tn in ["room", "next"]:
			var streams: Array = []
			var loud: Array = []
			for gun in RIFLE_GUNS:
				var g: Dictionary = _groups.get("%s|%s|%s" % [rn, gun, tn], {})
				if not g.is_empty():
					streams.append_array(g["streams"])
					loud.append_array(g["loud"])
			if not streams.is_empty():
				_groups["%s|rifle|%s" % [rn, tn]] = {"streams": streams, "loud": loud, "order": PackedInt32Array(), "next": 0}
	_loaded = not _groups.is_empty()



static func wheel(zoom: float) -> float:
	return clampf(log(Game.ZOOM_MAX / maxf(zoom, 0.01)) / log(Game.ZOOM_MAX / Game.ZOOM_MIN), 0.0, 1.0)



static func zoom_w(zoom: float) -> float:
	var lo: = from_pct / 100.0
	var hi: = maxf(full_pct / 100.0, lo + 0.01)
	return smoothstep(lo, hi, wheel(zoom))



static func screen_w(h: float, zoom: float) -> float:
	return 1.0 - smoothstep(SCREEN_IN * zoom, SCREEN_OUT * zoom, h)



static func field_db(w: float) -> float:
	if w <= 0.0:
		return 0.0
	return linear_to_db(maxf(cos(w * PI * 0.5), 0.0001))



static func room_of(b) -> int:
	if b == null:
		return Room.CAFETERIA
	if b.hall != null or b.is_church or b.has_meta("parliament"):
		return Room.HALL
	if b.block != null:
		return Room.CORRIDOR
	if b.fob_owner != null:
		return Room.CATACOMBS
	if b.is_barn:
		return Room.CAFETERIA
	var area: = 0.0
	for w: Rect2 in b.wings:
		area += w.get_area()
	if area <= 0.0:
		area = b.rect.get_area()

	var two: bool = b.has_upper and not RoofView.deck_house(b)
	if area >= HALL_M2 and not two:
		return Room.HALL
	if two or area >= BIG_M2:
		return Room.CAFETERIA
	return Room.CATACOMBS




func indoors(at: Vector3) -> Array:
	if force_room >= 0:
		return [force_room, 1 if force_next else 0]
	var game = audio.game
	if game == null or not is_instance_valid(game):
		return []
	if TunnelSound.enabled and at.y < TunnelNet.BELOW_Y:
		return []
	var b = CqbHome.building_of(game, at, - INSET)
	if b == null:
		return []
	if b.hall != null:
		var h = b.hall
		if not is_instance_valid(h) or not h.open:
			return []
		return [Room.HALL, 0]
	if b.block != null:
		var blk = b.block
		if not is_instance_valid(blk) or blk.layout == null or int(blk.focus) < 0:
			return []
		var k: int = blk.layout.storey_of_y(at.y)
		if k >= int(blk.storeys):
			return []
		var off: = absi(k - int(blk.focus))
		if off > 1:
			return []
		return [Room.CORRIDOR, off]


	if b.has_meta("parliament"):
		if b.has_meta("parl_tower"):
			return []
		var pl = Parliament.of_building(b)
		if pl == null or int(pl.cut) >= 3:
			return []
		var upstairs: bool = at.y > float(b.upper_y) - 1.2
		return [Room.HALL, 0 if upstairs == (int(pl.cut) == 2) else 1]



	var rv = game.get("roof_view")
	if rv == null:
		return []
	var deck: bool = RoofView.deck_house(b)
	if deck and at.y > float(b.upper_y) - 0.8:
		return []
	var lid: bool = (b.roof != null and is_instance_valid(b.roof)) or deck
	if lid:

		if not b.opens_roof(at, - INSET) or not rv.is_open(b):
			return []
	elif not rv.roofless_now().has(b):
		return []
	return [room_of(b), 0]





func weight(fam: int, at: Vector3) -> Array:
	last = [0.0, -1, -1, 0.0, 0]
	if not on or not _loaded or not _guns.has(fam):
		return last
	var zoom: float = audio.zoom if audio.zoom_audio else 33.0
	var wz: = zoom_w(zoom)
	if wz <= 0.0:
		return last
	var h: = Vector2(at.x - audio.listener_at.x, at.z - audio.listener_at.z).length()
	var ws: = 1.0 if force_room >= 0 else screen_w(h, zoom)
	if ws <= 0.0:
		return last
	var where: = indoors(at)
	if where.is_empty():
		stats["closed"] += 1
		return last
	var room: int = where[0]
	var off: int = where[1]
	var d: float = audio.gun_distance(h)


	var tier: = Tier.NEXT
	if off == 0:
		if d <= ROOM_D:
			tier = Tier.ROOM
		elif d <= NEXT_D:
			tier = Tier.NEXT if randf() < (d - ROOM_D) / (NEXT_D - ROOM_D) else Tier.ROOM
	last = [wz * ws, room, tier, d, off]
	return last



func gun_for(fam: int, room: int) -> Array:
	var rn: String = ROOM_NAMES[room]
	for row: Array in _guns.get(fam, []):
		if _rooms_have.has("%s|%s" % [rn, row[0]]):
			return row
	return []





func start(fam: int, at: Vector3, key: int, w: float, room: int, tier: int) -> bool:
	if w < LEAST or room < 0:
		stats["none"] += 1
		return false
	var row: = gun_for(fam, room)
	if row.is_empty():
		stats["none"] += 1
		return false
	var rn: String = ROOM_NAMES[room]
	var d: float = float(last[3])
	var off: int = int(last[4])
	var blend: = linear_to_db(maxf(sin(w * PI * 0.5), 0.0001))
	var bus: = bus_for(fam, at)

	var k: = clampf((d - NEAR_D) / (ROOM_D - NEAR_D), 0.0, 1.0)
	var punched: = false
	if off == 0 and k < 1.0:
		var gp: Dictionary = _groups.get("%s|%s|near" % [rn, row[0]], {})
		if not gp.is_empty():
			var vp: = _play(gp, row, room, at, PUNCH_DB - PUNCH_FALL * k + blend, bus)
			if not vp.is_empty():
				_keep(_punch, key, vp, PUNCH_RING, PUNCH_FADE)
				punched = true
				tier_n[Tier.NEAR] += 1


	var sg: String = "rifle" if RIFLE_GUNS.has(row[0]) else String(row[0])
	var gs: Dictionary = _groups.get("%s|%s|%s" % [rn, sg, TIER_NAMES[tier]], {})
	if gs.is_empty():
		tier = Tier.NEXT if tier == Tier.ROOM else Tier.ROOM
		gs = _groups.get("%s|%s|%s" % [rn, sg, TIER_NAMES[tier]], {})
	var spaced: = false
	if not gs.is_empty():
		var sdb: = NEXT_DB
		if tier == Tier.ROOM:
			sdb = lerpf(SPACE_DB, SPACE_ALONE_DB, k) if punched else SPACE_ALONE_DB
		var vs: = _play(gs, row, room, at, sdb + blend, bus)
		if not vs.is_empty():
			_keep(_ring, key, vs, RING, RING_FADE)
			spaced = true
			tier_n[tier] += 1
	if not (punched or spaced):
		stats["none"] += 1
		return false
	stats["room"] += 1
	total += 1
	if w >= ALONE:
		stats["alone"] += 1
		total_alone += 1
	else:
		stats["blend"] += 1
	room_n[room] += 1
	return true





func _play(g: Dictionary, row: Array, room: int, at: Vector3, layer_db: float, bus: StringName) -> Array:
	var s: AudioStream = gunfire._draw(g)
	var i: int = (g["streams"] as Array).find(s)
	var loud: float = g["loud"][i] if i >= 0 else REF_LOUD
	var jitter: = randf_range( - JITTER_ST, JITTER_ST) if gunfire.pitch_spread else randf_range(-0.3, 0.3)
	var rate: float = float(row[1]) * pow(2.0, jitter / 12.0)
	var db: float = Gunfire.SHOT_DB + (REF_LOUD - loud) + layer_db + float(ROOM_DB[room]) + float(row[2]) + trim_db\
	+ randf_range( - JITTER_DB, JITTER_DB)
	var wav: = s as AudioStreamWAV
	var pan: = 0.7 if (wav != null and wav.stereo) else 1.0
	return audio.play_gun(s, at, db, rate, 7, pan, 0.0, Audio.GUN_LAW, Audio.GUN_REF, 0.0, bus)




func _keep(rings: Dictionary, key: int, v: Array, cap: int, fade: float) -> void :
	var live: Array = []
	for o in rings.get(key, []):
		if audio.gun_alive(o[0], o[1]):
			live.append(o)
	while live.size() >= cap:
		var old: Array = live.pop_front()
		audio.fade_gun(old[0], old[1], fade)
	live.append(v)
	rings[key] = live






func bus_for(fam: int, at: Vector3) -> StringName:
	if _rifles.has(fam):
		var rb: StringName = RifleBass.bus_for(at)
		if rb != &"":
			return rb
	elif fam == _gunner:
		var gb: StringName = GunnerLook.bus_for(at)
		if gb != &"":
			return gb
	if not _made:
		if AudioServer.get_bus_index(BUS) < 0:
			var send: = MenuMusic.sfx_bus()
			var i: = AudioServer.bus_count
			SoundLevels.new_bus(i, BUS, send)
		_made = true
	return BUS



func clear() -> void :
	_ring.clear()
	_punch.clear()



func summary() -> String:
	var s: = "%s rooms=%d (alone %d, blend %d) field-cut=%d closed=%d none=%d room[hall=%d cafeteria=%d catacombs=%d corridor=%d] tier[near=%d room=%d next=%d] zoom=%.0f w=%.2f wheel=%.0f%% from=%.0f%% full=%.0f%%" % [
		"on" if on else "OFF (--nocqbgunfire)", stats["room"], stats["alone"], stats["blend"], stats["field_cut"], 
		stats["closed"], stats["none"], room_n[0], room_n[1], room_n[2], room_n[3], tier_n[0], tier_n[1], tier_n[2], 
		audio.zoom, zoom_w(audio.zoom), wheel(audio.zoom) * 100.0, from_pct, full_pct]
	for k in stats:
		stats[k] = 0
	room_n.fill(0)
	tier_n.fill(0)
	return s
