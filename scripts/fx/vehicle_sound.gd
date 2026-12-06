class_name VehicleSound
extends RefCounted



















































const BANK: = "res://Assets/Audio/vehicles/bank.json"
const DIR: = "res://Assets/Audio/vehicles/"

enum Fam{NONE, HEAVY, TRACKED, WHEELED, LIGHT}



const FAMILY: = [
	Fam.HEAVY, 
	Fam.TRACKED, 
	Fam.WHEELED, 
	Fam.WHEELED, 
	Fam.LIGHT, 
	Fam.HEAVY, 
	Fam.NONE, 
	Fam.HEAVY, 
	Fam.TRACKED, 
	Fam.TRACKED, 
	Fam.WHEELED, 
	Fam.WHEELED, 
	Fam.HEAVY, 
	Fam.TRACKED, 
	Fam.HEAVY, 
	Fam.NONE, 
	Fam.NONE, 
	Fam.TRACKED, 
	Fam.HEAVY, 
	Fam.WHEELED, 
	Fam.WHEELED, 
	Fam.WHEELED, 
	Fam.WHEELED, 
	Fam.LIGHT, 
	Fam.HEAVY, 
	Fam.NONE, 

	Fam.WHEELED, 
	Fam.HEAVY, 

	Fam.WHEELED, 
]
const PITCH: = [0.97, 1.16, 1.24, 1.2, 1.58, 0.9, 1.0, 0.94, 1.1, 1.06, 1.18, 1.3, 0.95, 1.08, 
	0.92, 1.0, 1.0, 1.18, 0.96, 1.14, 1.2, 1.16, 1.1, 1.7, 1.02, 1.0, 0.92, 0.96, 1.28]

const DETUNE: = 0.045


const POOLS: = {
	Fam.HEAVY: [["idle"], ["drive", "engine"], ["tracks"], ["crawl"], ["far"]], 
	Fam.TRACKED: [["idle"], ["drive", "engine"], ["tracks"], ["crawl"], ["far"]], 
	Fam.WHEELED: [["fastidle", "idle"], ["truck"], [], [], ["truckfar"]], 
	Fam.LIGHT: [["fastidle", "idle"], ["truck"], [], [], ["truckfar"]], 
}

enum L{IDLE, MOTOR, TRACKS, CRAWL}

const FAM_DB: = {Fam.HEAVY: 0.0, Fam.TRACKED: -2.0, Fam.WHEELED: -4.5, Fam.LIGHT: -7.0}


const IDLE_DB: = -3.0
const MOTOR_DB: = Vector2(-5.0, 2.5)
const TRACKS_DB: = 0.5
const CRAWL_DB: = -1.5
const FAR_DB: = 0.0

const TRACK_PITCH: = {Fam.HEAVY: 0.94, Fam.TRACKED: 1.12}



const ACCENT: = {
	"rev": ["rev", 1.0, -9.0, ""], 
	"bigrev": ["bigrev", 3.0, -12.0, ""], 
	"squeal": ["squeal", -3.0, 0.0, "farsqueal"], 
	"brake": ["brake", -2.0, 0.0, "farsqueal"], 
	"clank": ["clank", -5.0, 0.0, "farclank"], 
	"start": ["start", 1.0, -60.0, ""], 
	"shutdown": ["shutdown", 0.0, -60.0, ""], 
	"turret": ["turret", -11.0, 0.0, ""], 
}


const VEH_DB: = -9.0


const H_K: = 0.8
const REF_M: = 26.0
const LAW_DB: = 6.0

const NEAR_GAIN: = 3.0
const NEAR_M: = 60.0
const FAR_M: = 160.0
const _INV_LN_HAND: = 1.0 / 0.98082925301
const SHELF_HZ: = 2800.0
const SHELF_DB: = -16.0
const SHELF_NEAR: = 35.0
const SHELF_FAR: = 500.0

const FAR_REC_M: = 200.0

const FOLD_ZOOM: = 110.0
const ZOOM_GONE: = 176.0

const SOUND_MS: = 343.0
const LATE_MAX: = 0.8

const FLOOR_DB: = -60.0

const CULL_DB: = -48.0

const NEAR_HULLS: = 5
const FAR_HULLS: = 5
const ACCENT_VOICES: = 10
const SWEEP_FRAMES: = 12

const ASSIGN_FRAMES: = 24



const VOICE_DT: = 1.0 / 20.0

const ACCENT_DT: = 1.0 / 30.0

const SLOT_HOLD_DB: = 4.0

const EASE_S: = 0.07


const DROP_FADE: = 0.12


const PITCH_STEP: = 0.002
const PLACE_STEP: = 0.09


const IDLE_RPM: = 0.06
const RPM_UP: = 3.0
const RPM_DOWN: = 1.4

const MOVE_ON: = 0.5
const MOVE_OFF: = 0.22



const PULL_STILL: = 2.0
const STOP_MOVED: = 3.0
const MOMENT_GAP: = 6.0

const TURN_ON: = 0.28
const TURN_OFF: = 0.14
const SQUEAL_GAP: = Vector2(1.1, 2.6)


const GEARS: = {Fam.WHEELED: [1.6, 3.4, 5.6, 8.4, 12.0, 16.0], Fam.LIGHT: [1.9, 4.2, 7.0, 10.5, 14.5, 18.5]}
const SHIFT_DOWN_GAP: = 0.6
const SHIFT_S: = 0.2
const SHIFT_DB: = -6.0


const QUIET_SHUTDOWN: = 90.0

const ROUGH_FROM: = 0.65
const ROUGH_FULL: = 0.2

const RUNDOWN_S: = 1.8

const NEW_AFTER: = 4.0

static var on: bool = not UserArgs.args.has("--novehiclesound")
static var shutdown_on: bool = not UserArgs.args.has("--novehicleshutdown")

static var prof_on: = false
static var prof: = {}

static var log_on: bool = UserArgs.args.has("--log")
const LOG_EVERY: = 30.0



class Hull:
	extends RefCounted
	var v: Vehicle
	var id: = 0
	var fam: = Fam.NONE
	var rate: = 1.0
	var trk: = 1.0
	var top: = 4.0
	var accel: = 3.0
	var turn_max: = 0.9

	var pick: Array = []

	var level: = -99.0
	var near_w: = 0.0
	var far_w: = 0.0
	var near_db: = -80.0
	var far_db: = -80.0
	var dist: = 1000000000.0
	var dir: = Vector3.FORWARD
	var active_t: = 0.0
	var hp: = 1.0
	var engine_on: = true
	var born: = 0.0
	var started: = false
	var sweep_pos: = Vector3.INF
	var sweep_t: = 0.0

	var tick_dt: = 0.0
	var hp_m: = -1.0
	var recoil: = 0.0
	var pos: = Vector3.INF
	var yaw: = 0.0
	var spd: = 0.0
	var acc: = 0.0
	var turn: = 0.0
	var rpm: = IDLE_RPM
	var gear: = 0
	var shift: = 0.0
	var moving: = false
	var still_t: = 99.0
	var move_t: = 0.0
	var pull_t: = -99.0
	var brake_t: = -99.0
	var ordered_t: = -99.0
	var turning: = false
	var squeal_t: = 0.0
	var tur: = 0.0
	var tur_still: = 0.0
	var tur_t: = -99.0
	var duck: = 0.0
	var duck_from: = 0.0
	var duck_until: = 0.0
	var duck_db: = 0.0
	var stumble: = 0.0
	var stumble_next: = 0.0
	var dying: = -1.0
	var limp_t: = 0.0
	var slot: = -1
	var far: = -1


var audio: Audio
var _rng: = RandomNumberGenerator.new()
var _loops: = {}
var _accents: = {}
var _deck: = {}

var fired: = {}
var fired_log: Array = []
var _hulls: = {}
var _voiced: Array[Hull] = []
var _order: Array[int] = []
var _sweep_i: = 0
var _frame: = 0
var _db_trim: = 0.0


var _match_t: = 0.0
var _sel_ids: = {}
var _ear_at: = Vector3.ZERO
var _fold_db: = 0.0




var _vp: Array[AudioStreamPlayer3D] = []
var _vvol: = PackedFloat32Array()
var _von: = PackedByteArray()
var _vrate: = PackedFloat32Array()
var _vat: = PackedVector3Array()
var _vset: = PackedFloat32Array()
var _vair: = PackedFloat32Array()
var _vhas: = PackedByteArray()
var _far0: = 0
var _nowner: = PackedInt64Array()
var _nfree: = PackedFloat64Array()
var _fowner: = PackedInt64Array()
var _ffree: = PackedFloat64Array()

var _letting: = PackedByteArray()


var _ap: Array[AudioStreamPlayer3D] = []
var _aowner: = PackedInt64Array()
var _adb: = PackedFloat32Array()
var _alv: = PackedFloat32Array()
var _astart: = PackedFloat64Array()
var _aend: = PackedFloat64Array()
var _afar: = PackedByteArray()
var _arate: = PackedFloat32Array()
var _aat: Array[Vector3] = []
var _apending: Array = []
var _alive: = 0
var _accent_dt: = 0.0
var _log_t: = 0.0


func _init(owner: Audio) -> void :
	audio = owner
	_rng.seed = 20261104
	_db_trim = float(_arg("--vehdb", "0"))
	if not on or not FileAccess.file_exists(BANK):
		return
	var f: = FileAccess.open(BANK, FileAccess.READ)
	if f == null:
		push_warning("VehicleSound: no %s -- run tools/bake_vehicle_audio.py. The vehicles run silent." % BANK)
		return
	var bank = JSON.parse_string(f.get_as_text())
	if typeof(bank) != TYPE_DICTIONARY:
		return
	for pool in (bank.get("loops", {}) as Dictionary):
		var arr: Array = []
		for name in bank["loops"][pool]:
			var s: = load(DIR + str(name)) as AudioStreamWAV
			if s != null:

				s.loop_mode = AudioStreamWAV.LOOP_FORWARD
				s.loop_begin = 0
				s.loop_end = int(round(s.get_length() * float(s.mix_rate)))
				arr.append(s)
		if not arr.is_empty():
			_loops[pool] = arr
	for pool in (bank.get("accents", {}) as Dictionary):
		var arr: Array = []
		for name in bank["accents"][pool]:
			var s: = load(DIR + str(name)) as AudioStream
			if s != null:
				arr.append(s)
		if not arr.is_empty():
			_accents[pool] = arr
	if _loops.is_empty():
		return
	for i in NEAR_HULLS * 4 + FAR_HULLS * 2:
		_vp.append(_player())
		_vvol.append(FLOOR_DB)
		_von.append(0)
		_vrate.append(1.0)
		_vat.append(Vector3.ZERO)
		_vset.append(FLOOR_DB)
		_vair.append(0.0)
		_vhas.append(0)
	_far0 = NEAR_HULLS * 4
	for i in NEAR_HULLS:
		_nowner.append(0)
		_nfree.append(-1.0)
	for i in FAR_HULLS:
		_fowner.append(0)
		_ffree.append(-1.0)
	for i in NEAR_HULLS + FAR_HULLS:
		_letting.append(0)
	for i in ACCENT_VOICES:
		_ap.append(_player())
		_aowner.append(0)
		_adb.append(FLOOR_DB)
		_alv.append(FLOOR_DB)
		_astart.append(-1.0)
		_aend.append(-1.0)
		_afar.append(0)
		_arate.append(1.0)
		_aat.append(Vector3.ZERO)
		_apending.append(null)


func ready() -> bool:
	return not _loops.is_empty()


static func _arg(name: String, fallback: String) -> String:
	for a in UserArgs.args:
		if a.begins_with(name + "="):
			return a.get_slice("=", 1)
	return fallback


static func _prof(part: String, t0: int) -> void :
	var us: = Time.get_ticks_usec() - t0
	var e: Array = prof.get(part, [0, 0, 0])
	e[0] += us
	e[1] = maxi(int(e[1]), us)
	e[2] += 1
	prof[part] = e




func _player() -> AudioStreamPlayer3D:
	var p: = AudioStreamPlayer3D.new()
	p.bus = MenuMusic.sfx_bus()
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	p.max_distance = 0.0
	p.max_db = 0.0
	p.attenuation_filter_cutoff_hz = SHELF_HZ
	p.attenuation_filter_db = 0.0
	p.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	p.panning_strength = 1.15
	p.volume_db = FLOOR_DB
	audio.add_child(p)
	return p





func tick(delta: float) -> void :
	if _loops.is_empty() or audio.game == null or delta <= 0.0:
		return
	var game: Node = audio.game
	var vs = game.get("vehicles")
	if vs == null:
		return
	_frame += 1
	_match_t += delta
	var now: = audio.now()
	_ear_at = audio.listener_at + Vector3(0.0, 1.6, 0.0)
	_fold_db = _fold()
	var t0: = Time.get_ticks_usec() if prof_on else 0
	_sweep(vs as Array, now)
	if prof_on:
		_prof("sweep", t0)
		t0 = Time.get_ticks_usec()
	_selections(game, now)
	if _frame % ASSIGN_FRAMES == 0:
		_assign(now)
		if prof_on:
			_prof("assign", t0)
	if prof_on:
		t0 = Time.get_ticks_usec()
	_tick_letting(delta)

	for h in _voiced:
		h.tick_dt += delta
		if h.tick_dt >= VOICE_DT:
			_tick_hull(h, h.tick_dt, now)
			h.tick_dt = 0.0
	if prof_on:
		_prof("hulls", t0)
		t0 = Time.get_ticks_usec()
	_accent_dt += delta
	if _alive > 0 and (_accent_dt >= ACCENT_DT or _any_due(now)):
		_tick_accents(now)
		_accent_dt = 0.0
	if prof_on:
		_prof("accents", t0)
	if log_on:
		_log_t += delta
		if _log_t >= LOG_EVERY:
			_log_t = 0.0
			var b: = busy()
			print("[vehsound] %d hulls, %d heard; voices near %d, far %d, accents %d; fired %s"
				%[_hulls.size(), _voiced.size(), b.x, b.y, b.z, str(fired)])




func _sweep(vs: Array, now: float) -> void :
	if _frame % SWEEP_FRAMES == 1 or _order.is_empty():
		var seen: = {}
		for v in vs:
			if not is_instance_valid(v) or v.heli != null:
				continue
			var fam: int = FAMILY[v.kind] if v.kind < FAMILY.size() else Fam.HEAVY
			if fam == Fam.NONE:
				continue
			var id: int = v.get_instance_id()
			seen[id] = true
			if not _hulls.has(id):
				_hulls[id] = _new_hull(v, fam, now)
		for id in _hulls.keys():
			if not seen.has(id):
				_forget(_hulls[id])
		_order.assign(_hulls.keys())
		_sweep_i = 0
	var n: = ceili(float(_order.size()) / float(SWEEP_FRAMES))
	var lis: = audio.listener_at
	var hz: = H_K * audio.zoom
	for k in n:
		if _sweep_i >= _order.size():
			break
		var h: Hull = _hulls.get(_order[_sweep_i])
		_sweep_i += 1
		if h == null or not is_instance_valid(h.v):
			continue
		var v: Vehicle = h.v
		var at: = v.global_position
		var d: = sqrt((at.x - lis.x) * (at.x - lis.x) + (at.z - lis.z) * (at.z - lis.z) + hz * hz)
		_weigh(h, d)


		var seen: = absf(v._speed)
		if h.sweep_pos != Vector3.INF and now > h.sweep_t:
			var went: = Vector2(at.x - h.sweep_pos.x, at.z - h.sweep_pos.z).length()
			if went < 8.0:
				seen = maxf(seen, went / maxf(now - h.sweep_t, 0.05))
		h.sweep_pos = at
		h.sweep_t = now

		if v.digger_rig != null and v.digger_rig.phase != DiggerRig.Ph.REST:
			seen = maxf(seen, 0.4)
		if seen > 0.3 or v._recoil > 0.5 or v.hp < h.hp - 0.5 or _sel_ids.has(h.id) or v.has_orders():
			h.active_t = now
		h.hp = v.hp

		if not v.dead:
			if h.engine_on and shutdown_on and now - h.active_t > QUIET_SHUTDOWN + float(h.id % 41):
				h.engine_on = false
				_accent(h, "shutdown", 0.0)
			elif not h.engine_on and now - h.active_t < 0.5:
				_wake(h)

		var lv: = _law(d) + _fold_db + float(FAM_DB[h.fam]) + VEH_DB + _db_trim
		if v.dead:
			if h.dying < 0.0 or h.dying > RUNDOWN_S + 0.5:
				lv = -99.0
		elif not h.engine_on:
			lv -= 30.0
		elif seen < 0.3:
			lv -= 5.0
		h.level = lv



func _weigh(h: Hull, d: float) -> void :
	h.dist = d
	if d <= NEAR_M:
		h.near_w = 1.0
		h.far_w = 0.0
		h.near_db = 0.0
		h.far_db = -80.0
		return
	if d >= FAR_M:
		h.near_w = 0.0
		h.far_w = 1.0
		h.near_db = -80.0
		h.far_db = 0.0
		return
	h.near_w = 1.0 - smoothstep(0.0, 1.0, log(d / NEAR_M) * _INV_LN_HAND)
	h.far_w = sqrt(maxf(0.0, 1.0 - h.near_w * h.near_w))
	h.near_db = _db(h.near_w)
	h.far_db = _db(h.far_w)



func strain(v: Vehicle) -> void :
	var h: Hull = _hulls.get(v.get_instance_id())
	if h != null and h.dist < NEAR_M * 2.0:
		_accent(h, "rev", -3.0)


func _new_hull(v: Vehicle, fam: int, now: float) -> Hull:
	var h: = Hull.new()
	h.v = v
	h.id = v.get_instance_id()
	h.fam = fam
	var r: = RandomNumberGenerator.new()
	r.seed = h.id
	h.rate = float(PITCH[v.kind]) * (1.0 + r.randf_range( - DETUNE, DETUNE))
	h.trk = float(TRACK_PITCH.get(fam, 1.0)) * (1.0 + r.randf_range( - DETUNE, DETUNE))
	h.top = maxf(1.0, float(Vehicle.TOP_SPEED[v.kind]))
	h.accel = maxf(0.5, float(Vehicle.ACCEL[v.kind]))
	h.turn_max = maxf(0.2, float(Vehicle.TURN_RATE[v.kind]))
	for layer in POOLS[fam]:
		h.pick.append(_draw_loop(layer))
	h.tick_dt = r.randf() * VOICE_DT
	h.active_t = now
	h.hp = v.hp
	h.born = _match_t
	h.yaw = v.global_rotation.y
	return h



func _draw_loop(pools: Array) -> Array:
	if pools.is_empty():
		return []
	var total: = 0
	for p in pools:
		total += (_loops.get(p, []) as Array).size()
	if total == 0:
		return []
	var key: = "+".join(PackedStringArray(pools))
	var i: = _draw(key, total)
	for p in pools:
		var n: = (_loops.get(p, []) as Array).size()
		if i < n:
			return [p, i]
		i -= n
	return []



func _draw(key: String, n: int) -> int:
	var deck: PackedInt32Array = _deck.get(key, PackedInt32Array())
	if deck.is_empty():
		var last: = int(_deck.get(key + "#", -1))
		var order: = range(n)
		order.shuffle()
		if n > 1 and order[order.size() - 1] == last:
			order.reverse()
		deck = PackedInt32Array(order)
	var i: = deck[deck.size() - 1]
	deck.remove_at(deck.size() - 1)
	_deck[key] = deck
	_deck[key + "#"] = i
	return i


func _forget(h: Hull) -> void :
	_release(h)
	for i in _ap.size():
		if _aowner[i] == h.id:
			_aowner[i] = 0
	_hulls.erase(h.id)


func _wake(h: Hull) -> void :
	h.engine_on = true
	h.active_t = audio.now()
	h.rpm = 0.0

	h.duck = -60.0
	_accent(h, "start", 0.0)




func _selections(game: Node, now: float) -> void :
	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl):
		return
	var held = cl.get("selected_vehicles")
	if held == null:
		return
	if (held as Array).is_empty():
		if not _sel_ids.is_empty():
			_sel_ids = {}
		return
	var ids: = {}
	var fresh: Array[Hull] = []
	for v in held:
		if not is_instance_valid(v):
			continue
		var id: int = v.get_instance_id()
		ids[id] = true
		if not _sel_ids.has(id) and _hulls.has(id):
			fresh.append(_hulls[id])
	_sel_ids = ids
	for k in mini(fresh.size(), 2):
		var h: Hull = fresh[k]
		h.active_t = now
		if h.v.dead:
			continue
		if not h.engine_on:
			_wake(h)
		else:
			_accent(h, "rev", 0.0, 1.0, 0.18 * k)





func ordered(hulls: Array) -> void :
	var now: = audio.now()
	var k: = 0
	for v in hulls:
		if not is_instance_valid(v):
			continue
		var h: Hull = _hulls.get(v.get_instance_id())
		if h == null or h.v.dead:
			continue
		h.active_t = now
		h.ordered_t = now
		if not h.engine_on:
			_wake(h)
		elif h.moving and k < 2:
			_accent(h, "rev", -2.0, 1.0, 0.15 * k)
		k += 1






func _assign(now: float) -> void :
	_assign_kind(true, now)
	_assign_kind(false, now)


func _assign_kind(near: bool, now: float) -> void :
	var cap: = NEAR_HULLS if near else FAR_HULLS

	var best: Array[Hull] = []
	var best_lv: = PackedFloat32Array()
	for id in _hulls:
		var h: Hull = _hulls[id]
		var w_db: = h.near_db if near else h.far_db
		if w_db < -30.0:
			continue
		var lv: = h.level + w_db
		if lv < CULL_DB and h.dying < 0.0:
			continue
		if (h.slot if near else h.far) >= 0:
			lv += SLOT_HOLD_DB
		if best.size() == cap and lv <= best_lv[cap - 1]:
			continue
		var at: = best.size()
		while at > 0 and best_lv[at - 1] < lv:
			at -= 1
		best.insert(at, h)
		best_lv.insert(at, lv)
		if best.size() > cap:
			best.resize(cap)
			best_lv.resize(cap)
	var keep: = {}
	for h in best:
		keep[h.id] = true
	for s in cap:
		var id: int = _nowner[s] if near else _fowner[s]
		if id != 0 and not keep.has(id):
			var h: Hull = _hulls.get(id)
			if h != null:
				if near:
					h.slot = -1
				else:
					h.far = -1
				if h.slot < 0 and h.far < 0:
					_voiced.erase(h)
			_let_go(near, s, now)
	for h in best:
		if (h.slot if near else h.far) >= 0:
			continue
		for s in cap:
			var free: = _nowner[s] == 0 and now >= _nfree[s] if near else _fowner[s] == 0 and now >= _ffree[s]
			if not free:
				continue

			if h.slot < 0 and h.far < 0:
				h.pos = Vector3.INF
				_voiced.append(h)
			if near:
				_nowner[s] = h.id
				h.slot = s
			else:
				_fowner[s] = h.id
				h.far = s
			_arm_slot(h, near, s)
			break




func _arm_slot(h: Hull, near: bool, s: int) -> void :
	var n: = 4 if near else 2
	var base: = s * 4 if near else _far0 + s * 2
	_letting[s if near else NEAR_HULLS + s] = 0
	for k in n:
		var i: = base + k
		var p: = _vp[i]
		var pick: Array = []
		if near:
			pick = h.pick[k] if k < h.pick.size() else []
		else:
			pick = h.pick[L.IDLE] if k == 0 else (h.pick[4] if h.pick.size() > 4 else [])
		if _von[i] == 1:
			p.stop()
			_von[i] = 0
		p.stream = null if pick.is_empty() else (_loops[pick[0]] as Array)[pick[1]]
		_vhas[i] = 0 if pick.is_empty() else 1
		_vvol[i] = FLOOR_DB
	if near and not h.started:
		h.started = true
		if h.born > NEW_AFTER and _match_t - h.born < 3.0 and h.engine_on:
			_accent(h, "start", 0.0)




func _let_go(near: bool, s: int, now: float) -> void :
	if near:
		_nowner[s] = 0
		_nfree[s] = now + 6.0 * DROP_FADE
	else:
		_fowner[s] = 0
		_ffree[s] = now + 6.0 * DROP_FADE
	_letting[s if near else NEAR_HULLS + s] = 1


func _tick_letting(dt: float) -> void :
	var k: = 1.0 - exp( - dt / DROP_FADE)
	for j in _letting.size():
		if _letting[j] == 0:
			continue
		var near: = j < NEAR_HULLS
		var s: = j if near else j - NEAR_HULLS
		var n: = 4 if near else 2
		var base: = s * 4 if near else _far0 + s * 2
		var any: = false
		for q in n:
			var i: = base + q
			if _von[i] == 0:
				continue
			_vvol[i] = lerpf(_vvol[i], FLOOR_DB - 6.0, k)
			if _vvol[i] <= FLOOR_DB:
				_vp[i].stop()
				_von[i] = 0
			else:
				_vp[i].volume_db = _vvol[i]
				_vset[i] = _vvol[i]
				any = true
		if not any:
			_letting[j] = 0


func _release(h: Hull) -> void :
	var now: = audio.now()
	if h.slot >= 0:
		_let_go(true, h.slot, now)
		h.slot = -1
	if h.far >= 0:
		_let_go(false, h.far, now)
		h.far = -1
	_voiced.erase(h)




func _tick_hull(h: Hull, dt: float, now: float) -> void :
	var v: = h.v
	if not is_instance_valid(v):
		return
	var tm: = Time.get_ticks_usec() if prof_on else 0
	_motion(h, dt, now)
	if prof_on:
		_prof("motion", tm)
		tm = Time.get_ticks_usec()
	var lis: = audio.listener_at
	var hz: = H_K * audio.zoom
	var at: = h.pos
	var to: = Vector3(at.x - lis.x, - hz, at.z - lis.z)
	var d: = to.length()
	_weigh(h, d)
	h.dir = to / d if d > 0.01 else Vector3.DOWN
	var place: = _ear_at + h.dir * 10.0
	var base: = _law(d) + float(FAM_DB[h.fam]) + VEH_DB + _db_trim + _fold_db
	var shelf: = SHELF_DB * _logstep(SHELF_NEAR, SHELF_FAR, d)

	var on_k: = 1.0
	if h.dying >= 0.0:
		on_k = clampf(1.0 - h.dying / RUNDOWN_S, 0.0, 1.0)
	elif not h.engine_on:
		on_k = 0.0
	var wi: = (1.0 - smoothstep(0.08, 0.34, h.rpm)) * on_k
	var wm: = smoothstep(0.05, 0.3, h.rpm) * on_k
	var rough: = _rough(h)
	var wobble: = 1.0 + 0.022 * rough * sin(now * TAU * 0.71 + float(h.id % 97))
	var run: = 1.0
	if h.dying >= 0.0:
		run = lerpf(1.0, 0.45, clampf(h.dying / RUNDOWN_S, 0.0, 1.0))
	var r: = h.rate * (1.0 - 0.06 * rough) * wobble * run
	var eng_db: = h.duck + h.stumble
	if h.slot >= 0:
		var s: = h.slot * 4
		var w: = h.near_w
		if wi > 0.0005 or _von[s + L.IDLE] == 1:
			_voice(s + L.IDLE, base + IDLE_DB + _db(wi * w) + eng_db, r * (1.0 + 0.18 * h.rpm), shelf, place, dt)
		if wm > 0.0005 or _von[s + L.MOTOR] == 1:
			var mdb: = lerpf(MOTOR_DB.x, MOTOR_DB.y, clampf(h.rpm, 0.0, 1.0))
			_voice(s + L.MOTOR, base + mdb + _db(wm * w) + eng_db + h.shift, r * (0.8 + 0.36 * h.rpm), shelf, 
				place, dt)
		if h.fam == Fam.HEAVY or h.fam == Fam.TRACKED:
			var spd: = absf(h.spd)
			var vn: = spd / h.top
			var gone_l: bool = v.track_gone[0]
			var gone_r: bool = v.track_gone[1]
			var tracks_ok: = not v.tracks_dead and not (gone_l and gone_r)
			var tk: = smoothstep(0.15, 1.2, spd) * (1.0 + 0.35 * clampf(absf(h.turn) / h.turn_max, 0.0, 1.0))
			if not tracks_ok:
				tk = 0.0
			elif gone_l or gone_r:
				tk *= 0.5
			if tk > 0.0005 or _von[s + L.TRACKS] == 1:
				var tdb: = TRACKS_DB + 10.0 * log(maxf(vn, 0.05)) / log(10.0)
				_voice(s + L.TRACKS, base + tdb + _db(tk * w) + _db(on_k * 0.7 + 0.3), 
					h.trk * lerpf(0.62, 1.12, clampf(vn, 0.0, 1.2)), shelf, place, dt)

			var creep: = smoothstep(0.08, 0.45, spd + absf(h.turn) * 1.6) * (1.0 - smoothstep(1.4, 2.4, spd))
			if not tracks_ok:
				creep = 0.0
			if creep > 0.0005 or _von[s + L.CRAWL] == 1:
				_voice(s + L.CRAWL, base + CRAWL_DB + _db(creep * w), 
					h.trk * lerpf(0.86, 1.08, clampf(spd / 2.0, 0.0, 1.0)), shelf, place, dt)
	if h.far >= 0:
		var s: = _far0 + h.far * 2
		var far_shelf: = minf(0.0, shelf - SHELF_DB * _logstep(SHELF_NEAR, SHELF_FAR, FAR_REC_M))
		if wi > 0.0005 or _von[s] == 1:
			_voice(s, base + FAR_DB - 6.0 + _db(wi * h.far_w), r, shelf, place, dt)
		if wm > 0.0005 or _von[s + 1] == 1:
			_voice(s + 1, base + FAR_DB + _db(wm * h.far_w) + h.shift, r * (0.9 + 0.18 * h.rpm), far_shelf, place, dt)
	if prof_on:
		_prof("voices", tm)




func _motion(h: Hull, dt: float, now: float) -> void :
	var v: = h.v

	var xf: = v.global_transform
	var p: = xf.origin
	var back: = xf.basis.z
	var yaw: = atan2(back.x, back.z)
	if h.pos == Vector3.INF or p.distance_squared_to(h.pos) > 64.0:
		h.pos = p
		h.yaw = yaw
		h.moving = absf(v._speed) > MOVE_ON
		h.still_t = 0.0 if h.moving else 99.0
		return
	var nose: = Vector2( - back.x, - back.z)
	var nl: = nose.length()
	var raw: = (Vector2(p.x - h.pos.x, p.z - h.pos.z).dot(nose / nl) if nl > 0.001 else 0.0) / dt
	raw = clampf(raw, -2.5 * h.top, 2.5 * h.top)
	var w: = wrapf(yaw - h.yaw, - PI, PI) / dt
	h.pos = p
	h.yaw = yaw
	var prev: = h.spd
	h.spd = lerpf(h.spd, raw, 1.0 - exp( - dt / 0.2))
	h.acc = lerpf(h.acc, (h.spd - prev) / dt, 1.0 - exp( - dt / 0.3))
	h.turn = lerpf(h.turn, clampf(w, -3.0, 3.0), 1.0 - exp( - dt / 0.25))
	if v.dead:
		if h.dying < 0.0:
			h.dying = 0.0
			_accent(h, "clank", 0.0)
		h.dying += dt
		return
	var spd: = absf(h.spd)
	var tracked: = h.fam == Fam.HEAVY or h.fam == Fam.TRACKED

	var target: = IDLE_RPM
	if tracked:
		target += 0.62 * clampf(spd / h.top, 0.0, 1.4) + 0.3 * clampf(h.acc / h.accel, 0.0, 1.0)\
		+ 0.25 * clampf(absf(h.turn) / h.turn_max, 0.0, 1.0) + (0.08 if h.spd < -0.3 else 0.0)
	else:
		target = _gears(h, spd)
	if not h.engine_on:
		target = 0.0
	var rise: = RPM_UP if target > h.rpm else RPM_DOWN
	if not tracked and h.shift < -0.5:
		rise = 6.0
	h.rpm = move_toward(h.rpm, clampf(target, 0.0, 1.15), rise * dt)
	h.shift = move_toward(h.shift, 0.0, absf(SHIFT_DB) / SHIFT_S * dt)

	if h.duck_db < -40.0 and h.moving and now > h.duck_from + 1.6:
		h.duck_until = minf(h.duck_until, now)
	if now < h.duck_from:
		pass
	elif now >= h.duck_until:
		h.duck = move_toward(h.duck, 0.0, 45.0 * dt)
	elif h.duck_db < -40.0:
		h.duck = h.duck_db
	else:
		h.duck = move_toward(h.duck, h.duck_db, 90.0 * dt)
	h.stumble = move_toward(h.stumble, 0.0, 70.0 * dt)

	var was: = h.moving
	if not h.moving and spd > MOVE_ON:
		h.moving = true
	elif h.moving and spd < MOVE_OFF:
		h.moving = false
	if h.moving:
		h.move_t += dt
	else:
		h.still_t += dt
	if h.moving and not was:
		if h.still_t > PULL_STILL and h.engine_on:
			_pull_away(h, now)
		h.still_t = 0.0
	elif was and not h.moving:
		if h.move_t > STOP_MOVED and tracked and now - h.brake_t > MOMENT_GAP:
			_accent(h, "brake", 0.0)
			h.brake_t = now
		h.move_t = 0.0

	if tracked and h.engine_on:
		var tw: = absf(h.turn)
		if not h.turning and tw > TURN_ON:
			h.turning = true
			h.squeal_t = now + _rng.randf_range(0.05, 0.35)
		elif h.turning and tw < TURN_OFF:
			h.turning = false
		if h.turning and now >= h.squeal_t and not v.tracks_dead:
			var k: = clampf(tw / h.turn_max, 0.3, 1.0)

			var db: = 20.0 * log(k) / log(10.0) + (2.5 if spd < 0.8 else 0.0)
			_accent(h, "squeal", db)
			h.squeal_t = now + _rng.randf_range(SQUEAL_GAP.x, SQUEAL_GAP.y)

	if tracked and h.moving and (v.track_gone[0] or v.track_gone[1]) and now >= h.limp_t:
		_accent(h, "clank", -2.0)
		h.limp_t = now + _rng.randf_range(0.35, 0.65) * clampf(2.0 / maxf(spd, 0.5), 0.6, 2.5)

	var rough: = _rough(h)
	if rough > 0.45 and h.engine_on and now >= h.stumble_next:
		h.stumble = -10.0 * rough
		h.stumble_next = now + _rng.randf_range(1.8, 5.5) / rough

	if v._turret != null and h.near_w > 0.4:
		var tdelta: = absf(wrapf(v._turret_yaw - h.tur, - PI, PI)) / dt
		h.tur = v._turret_yaw
		if tdelta > 0.25:
			if h.tur_still > 1.5 and now - h.tur_t > 2.5:
				_accent(h, "turret", 0.0)
				h.tur_t = now
			h.tur_still = 0.0
		else:
			h.tur_still += dt

	if h.hp_m >= 0.0 and v.hp < h.hp_m - 0.02 * v.max_hp():
		h.stumble = -12.0
		h.rpm = minf(1.1, h.rpm + 0.2)
	h.hp_m = v.hp
	if v._recoil > 0.85 and h.recoil < 0.5:
		h.active_t = now
	h.recoil = v._recoil





func _gears(h: Hull, spd: float) -> float:
	var ups: Array = GEARS[h.fam]
	if spd < 0.35:
		h.gear = 0
		return IDLE_RPM
	if h.spd < -0.3:
		h.gear = -1
		return 0.3 + 0.6 * clampf(spd / maxf(1.0, float(Vehicle.REVERSE_SPEED[h.v.kind])), 0.0, 1.0)
	if h.gear <= 0:
		h.gear = 1
	while h.gear < ups.size() and spd > float(ups[h.gear - 1]):
		h.gear += 1
		h.shift = SHIFT_DB
	while h.gear > 1 and spd < float(ups[h.gear - 2]) - SHIFT_DOWN_GAP:
		h.gear -= 1
	var lo: = 0.0 if h.gear == 1 else float(ups[h.gear - 2])
	var hi: = float(ups[mini(h.gear - 1, ups.size() - 1)])
	var k: = clampf((spd - lo) / maxf(0.1, hi - lo), 0.0, 1.1)
	return 0.3 + 0.62 * k + 0.15 * clampf(h.acc / h.accel, 0.0, 1.0)




func _pull_away(h: Hull, now: float) -> void :
	var by_order: = now - h.ordered_t < 4.0
	h.rpm = minf(1.0, h.rpm + 0.25)
	if now - h.pull_t < MOMENT_GAP and not by_order:
		return
	h.pull_t = now
	if by_order and _rng.randf() < 0.35 and _accents.has("bigrev"):
		_accent(h, "bigrev", 0.0)
	else:
		_accent(h, "rev", 1.5 if by_order else 0.0)
	if h.fam == Fam.HEAVY or h.fam == Fam.TRACKED:
		_accent(h, "clank", -2.0, 0.85 + 0.3 * _rng.randf(), 0.22 + 0.12 * _rng.randf())


func _rough(h: Hull) -> float:
	var frac: = h.v.hp / maxf(1.0, h.v.max_hp())
	return clampf((ROUGH_FROM - frac) / (ROUGH_FROM - ROUGH_FULL), 0.0, 1.0)





func _voice(i: int, db: float, rate: float, shelf: float, place: Vector3, dt: float) -> void :
	if _vhas[i] == 0:
		return
	var p: = _vp[i]
	var want: = maxf(db, FLOOR_DB)
	var cur: = _vvol[i]
	if want <= FLOOR_DB and cur <= FLOOR_DB + 0.5:
		if _von[i] == 1:
			p.stop()
			_von[i] = 0
		_vvol[i] = FLOOR_DB
		return
	var lv: = lerpf(cur, want, 1.0 - exp( - dt / EASE_S))
	_vvol[i] = lv
	var r: = clampf(rate, 0.25, 2.5)
	if _von[i] == 0:
		p.volume_db = lv
		_vset[i] = lv
		p.pitch_scale = r
		p.global_position = place
		_vrate[i] = r
		_vat[i] = place
		var tp: = Time.get_ticks_usec() if prof_on else 0
		p.play(_rng.randf() * maxf(0.0, p.stream.get_length() - 0.1))
		if prof_on:
			_prof("play_loop", tp)
		_von[i] = 1
		_air(i, lv, shelf)
		return
	if absf(_vset[i] - lv) > 0.05:
		p.volume_db = lv
		_vset[i] = lv
	_air(i, lv, shelf)
	if absf(_vrate[i] - r) > PITCH_STEP:
		p.pitch_scale = r
		_vrate[i] = r
	if _vat[i].distance_squared_to(place) > PLACE_STEP:
		p.global_position = place
		_vat[i] = place






static func _shelf_db(vol_db: float, want: float) -> float:
	if want >= -0.1:
		return 0.0
	var lin: = db_to_linear(vol_db)
	return clampf(want / (1.0 - lin), -80.0, 0.0) if lin < 0.98 else 0.0



func _air(i: int, vol_db: float, want: float) -> void :
	var fdb: = _shelf_db(vol_db, want)
	if absf(_vair[i] - fdb) > 0.25:
		_vp[i].attenuation_filter_db = fdb
		_vair[i] = fdb



func _shelf(p: AudioStreamPlayer3D, vol_db: float, want: float) -> void :
	var fdb: = _shelf_db(vol_db, want)
	if absf(p.attenuation_filter_db - fdb) > 0.25:
		p.attenuation_filter_db = fdb







func _accent(h: Hull, kind: String, db: float, rate_k: = 1.0, late: = 0.0) -> void :
	var spec: Array = ACCENT.get(kind, [])
	if spec.is_empty() or not is_instance_valid(h.v):
		return
	var pool: String = spec[0]
	var far_twin: String = spec[3]
	var use_far: = far_twin != "" and h.far_w > 0.75 and _accents.has(far_twin)
	if use_far:
		pool = far_twin
	var streams: Array = _accents.get(pool, [])
	if streams.is_empty():
		return
	var trim: = float(FAM_DB[h.fam]) + VEH_DB + _db_trim + float(spec[1]) + db
	var lv: = trim + _law(h.dist) + _fold_db
	if lv < CULL_DB:
		return
	var now: = audio.now()
	var slot: = -1
	var quiet: = INF
	for i in _ap.size():
		if _apending[i] == null and now >= _aend[i]:
			slot = i
			break
		if _alv[i] < quiet:
			quiet = _alv[i]
			slot = i
	if slot < 0 or (now < _aend[slot] and quiet > lv):
		return
	var s: AudioStream = streams[_draw("a:" + pool, streams.size())]
	var rate: = h.rate * rate_k * _rng.randf_range(0.97, 1.03)
	if kind == "squeal" or kind == "clank" or kind == "brake" or kind == "turret":
		rate = rate_k * _rng.randf_range(0.93, 1.07) * (h.trk if h.fam != Fam.WHEELED else 1.0)
	var delay: = minf(LATE_MAX, h.dist / SOUND_MS) + late
	var p: = _ap[slot]
	if now < _aend[slot] or _apending[slot] != null:
		p.stop()
	else:
		_alive += 1
	var length: = s.get_length() / rate
	_aowner[slot] = h.id
	_adb[slot] = trim
	_alv[slot] = lv
	_astart[slot] = now + delay
	_aend[slot] = now + delay + length
	_afar[slot] = 1 if use_far else 0
	_arate[slot] = rate
	_aat[slot] = h.v.global_position
	_apending[slot] = s
	fired[kind] = int(fired.get(kind, 0)) + 1
	fired_log.append([h.id, kind])
	if fired_log.size() > 64:
		fired_log.pop_front()
	var duck: float = spec[2]
	if duck < 0.0:
		h.duck_db = duck
		h.duck_from = now + delay

		h.duck_until = now + delay + maxf(0.2, length - (1.4 if kind == "start" else 0.5))




func _any_due(now: float) -> bool:
	for i in _ap.size():
		if _apending[i] != null and now >= _astart[i]:
			return true
	return false




func _tick_accents(now: float) -> void :
	var lis: = audio.listener_at
	var hz: = H_K * audio.zoom
	var alive: = 0
	for i in _ap.size():
		if _apending[i] == null and now >= _aend[i]:
			continue
		alive += 1
		var p: = _ap[i]
		var h: Hull = _hulls.get(_aowner[i])
		if h != null and is_instance_valid(h.v):
			_aat[i] = h.v.global_position
		if _apending[i] != null:
			if now < _astart[i]:
				continue
			p.stream = _apending[i]
			_apending[i] = null
			p.pitch_scale = clampf(_arate[i], 0.25, 2.5)
			p.volume_db = FLOOR_DB
			var tp: = Time.get_ticks_usec() if prof_on else 0
			p.play()
			if prof_on:
				_prof("play_accent", tp)
		var to: = Vector3(_aat[i].x - lis.x, - hz, _aat[i].z - lis.z)
		var d: = to.length()
		var lv: = maxf(_adb[i] + _law(d) + _fold_db, FLOOR_DB)
		_alv[i] = lv

		if lv <= FLOOR_DB + 0.5:
			p.stop()
			_aend[i] = now
			alive -= 1
			continue
		if absf(p.volume_db - lv) > 0.05:
			p.volume_db = lv
		var shelf: = SHELF_DB * _logstep(SHELF_NEAR, SHELF_FAR, d)
		if _afar[i] == 1:
			shelf = minf(0.0, shelf - SHELF_DB * _logstep(SHELF_NEAR, SHELF_FAR, FAR_REC_M))
		_shelf(p, lv, shelf)
		p.global_position = _ear_at + (to / d if d > 0.01 else Vector3.DOWN) * 10.0
	_alive = alive





static func _law(d: float) -> float:
	return minf(NEAR_GAIN, - LAW_DB * log(maxf(d, 1.0) / REF_M) / log(2.0))



func _fold() -> float:
	var z: = audio.zoom if audio.zoom_audio else 33.0
	if z <= FOLD_ZOOM:
		return 0.0
	return _db(1.0 - _logstep(FOLD_ZOOM, ZOOM_GONE, z))


static func _db(k: float) -> float:
	return -80.0 if k <= 0.0001 else 20.0 * log(k) / log(10.0)



static func _logstep(a: float, b: float, x: float) -> float:
	if x <= a:
		return 0.0
	if x >= b:
		return 1.0
	return smoothstep(0.0, 1.0, log(x / a) / log(b / a))



func busy() -> Vector3i:
	var n: = 0
	var f: = 0
	for i in _vp.size():
		if _von[i] == 1:
			if i < _far0:
				n += 1
			else:
				f += 1
	var a: = 0
	for p in _ap:
		if p.playing:
			a += 1
	return Vector3i(n, f, a)



func clear() -> void :
	for id in _hulls.keys():
		_release(_hulls[id])
	_hulls.clear()
	_voiced.clear()
	_order.clear()
	_sel_ids.clear()
	_match_t = 0.0
	for i in _ap.size():
		_aowner[i] = 0
		_apending[i] = null
		_astart[i] = -1.0
		_aend[i] = -1.0
		var p: = _ap[i]
		if p.playing:
			var tw: = audio.create_tween()
			tw.tween_property(p, "volume_db", FLOOR_DB, 0.22)
			tw.tween_callback(p.stop)
	_alive = 0


func stop() -> void :
	for p in _vp:
		p.stop()
	for p in _ap:
		p.stop()
	for i in _von.size():
		_von[i] = 0
