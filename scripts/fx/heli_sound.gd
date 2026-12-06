class_name HeliSound
extends RefCounted

































const BANK: = "res://Assets/Audio/helicopters/bank.json"
const DIR: = "res://Assets/Audio/helicopters/"


enum L{IDLE, FULL, HOVER, CHOP, TOWARD, AWAY}
const NEAR_POOLS: = ["idle", "full", "hover", "chop", "toward", "away"]
const FAR_POOLS: = ["mid", "far"]





const FRAME: = {
	Vehicle.Kind.HIND: [0.89, 1.5, -2.5], 
	Vehicle.Kind.BLACKHAWK: [0.93, 1.0, -1.5], 
	Vehicle.Kind.APACHE: [0.96, 0.5, 0.0], 
}

const DETUNE: = 0.025




const IDLE_DB: = -8.0
const FULL_DB: = 0.0
const HOVER_DB: = 1.5
const CHOP_DB: = 1.0
const TOWARD_DB: = 1.0
const AWAY_DB: = Vector2(-2.0, -7.0)
const MID_DB: = 0.0
const FAR_DB: = 0.0

const ACCENT: = {
	"start": ["start", 0.0, -60.0, ""], 
	"throttle": ["throttle", 0.0, -10.0, ""], 
	"lift": ["lift", 0.0, -4.0, ""], 
	"settle": ["settle", -1.0, -60.0, ""], 
	"shutdown": ["shutdown", -1.0, -60.0, ""], 
	"slap": ["slap", 2.0, -3.0, "farslap"], 
}



const HELI_DB: = -5.0


const H_K: = 0.8
const UNDER_K: = 0.4
const REF_M: = 26.0
const LAW_DB: = 6.0
const NEAR_GAIN: = 4.0


const NEAR_IN: = 55.0
const NEAR_OUT: = 150.0
const MID_IN: = 200.0
const MID_OUT: = 480.0
const GROUND_REACH: = 2.5
const SHELF_HZ: = 2800.0
const SHELF_DB: = -16.0
const SHELF_NEAR: = 35.0
const SHELF_FAR: = 520.0

const MID_REC_M: = 150.0
const FAR_REC_M: = 450.0


const FOLD_ZOOM: = 110.0
const ZOOM_GONE: = 176.0
const FOLD_DB: = -12.0


const SOUND_MS: = 343.0
const DOPPLER_MAX: = 0.09
const DOPPLER_EASE: = 0.3

const LATE_MAX: = 1.2
const FLOOR_DB: = -60.0
const CULL_DB: = -50.0

const NEAR_SLOTS: = 3
const FAR_SLOTS: = 4
const ACCENT_VOICES: = 8

const ASSIGN_FRAMES: = 12

const VOICE_DT: = 1.0 / 20.0
const ACCENT_DT: = 1.0 / 30.0
const SLOT_HOLD_DB: = 4.0
const EASE_S: = 0.08
const DROP_FADE: = 0.15
const PITCH_STEP: = 0.002
const PLACE_STEP: = 0.09


const FLY: = Vector2(5.0, 13.0)
const AIR: = Vector2(0.3, 3.5)

const FACING: = Vector2(-0.35, 0.45)

const LOAD_ACC: = Vector2(2.2, 6.5)
const LOAD_BANK: = Vector2(0.2, 0.5)
const LOAD_SINK: = Vector2(2.4, 4.8)


const SLAP_ON: = 0.7
const SLAP_OFF: = 0.4
const SLAP_GAP: = 5.0


const IDLE_RPM: = 0.32
const SHUT_AT: = 0.29
const COLD_RPM: = 0.15


const CRASH_PITCH: = 0.86
const CRASH_SWING_DB: = 2.5

const ROUGH_WANDER: = 0.012
const SURGE_DB: = -6.0
const SURGE_GAP: = Vector2(2.5, 6.0)

static var on: bool = not UserArgs.args.has("--nohelisound") and not UserArgs.args.has("--oldhelisound")

static var log_on: bool = UserArgs.args.has("--log")
const LOG_EVERY: = 30.0

static var prof_on: = false
static var prof: = {}



class Heli:
	extends RefCounted
	var h: Helicopter
	var v: Vehicle
	var id: = 0
	var pitch: = 1.0
	var frame_db: = 0.0
	var frame_air: = 0.0

	var pick: Array = []
	var level: = -99.0
	var near_w: = 0.0
	var far_w: = 0.0
	var near_db: = -80.0
	var far_db: = -80.0
	var mid_k: = 1.0
	var dist: = 1000000000.0
	var ground: = 1.0
	var slot: = -1
	var far: = -1
	var tick_dt: = 0.0
	var pos: = Vector3.INF
	var vel: = Vector3.ZERO
	var acc: = 0.0
	var sink: = 0.0
	var bank: = 0.0
	var nose: = Vector3.FORWARD
	var load: = 0.0
	var slap_armed: = true
	var slap_t: = -99.0
	var doppler: = 0.0
	var state: = -1
	var rpm: = 0.0
	var hp: = -1.0
	var duck: = 0.0
	var duck_db: = 0.0
	var duck_from: = 0.0
	var duck_until: = 0.0
	var surge: = 0.0
	var surge_next: = 0.0
	var accent_end: = -1.0
	var down: = false


var audio: Audio
var _rng: = RandomNumberGenerator.new()
var _loops: = {}
var _accents: = {}
var _deck: = {}

var fired: = {}
var fired_log: Array = []
var _helis: = {}
var _frame: = 0
var _db_trim: = 0.0
var _ear_at: = Vector3.ZERO
var _fold_db: = 0.0
var _follow: Node3D = null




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
	_rng.seed = 20261105
	_db_trim = float(_arg("--helidb", "0"))
	if not on or not FileAccess.file_exists(BANK):
		return
	var f: = FileAccess.open(BANK, FileAccess.READ)
	if f == null:
		push_warning("HeliSound: no %s -- run tools/bake_heli_audio.py. The helicopters keep the old rotor." % BANK)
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
	for pool in NEAR_POOLS + FAR_POOLS:
		if not _loops.has(pool):
			push_warning("HeliSound: the bank has no %s loops -- the helicopters keep the old rotor." % pool)
			_loops.clear()
			return
	for i in NEAR_SLOTS * 6 + FAR_SLOTS * 2:
		_vp.append(_player())
		_vvol.append(FLOOR_DB)
		_von.append(0)
		_vrate.append(1.0)
		_vat.append(Vector3.ZERO)
		_vset.append(FLOOR_DB)
		_vair.append(0.0)
		_vhas.append(0)
	_far0 = NEAR_SLOTS * 6
	for i in NEAR_SLOTS:
		_nowner.append(0)
		_nfree.append(-1.0)
	for i in FAR_SLOTS:
		_fowner.append(0)
		_ffree.append(-1.0)
	for i in NEAR_SLOTS + FAR_SLOTS:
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
	_frame += 1
	var now: = audio.now()
	_ear_at = audio.listener_at + Vector3(0.0, 1.6, 0.0)
	_fold_db = _fold()
	var t0: = Time.get_ticks_usec() if prof_on else 0
	if _frame % ASSIGN_FRAMES == 1:
		_sweep(game, now)
		_assign(now)
		if prof_on:
			_prof("assign", t0)
			t0 = Time.get_ticks_usec()
	_follow = game.camera_follow_target() if game.has_method("camera_follow_target") else null
	_tick_letting(delta)
	for id in _helis:
		var hh: Heli = _helis[id]
		hh.tick_dt += delta
		if hh.tick_dt >= VOICE_DT:
			_tick_heli(hh, hh.tick_dt, now)
			hh.tick_dt = 0.0
	if prof_on:
		_prof("helis", t0)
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
			print("[helisound] %d aircraft, %d heard; voices near %d, far %d, accents %d; fired %s"
				%[_helis.size(), heard(), b.x, b.y, b.z, str(fired)])



func _sweep(game: Node, now: float) -> void :
	var vs = game.get("vehicles")
	if vs == null:
		return
	var seen: = {}
	for v in vs as Array:
		if not is_instance_valid(v) or v.heli == null:
			continue
		var id: int = v.get_instance_id()
		seen[id] = true
		if not _helis.has(id):
			_helis[id] = _new_heli(v)
	for id in _helis.keys():
		if not seen.has(id):
			_forget(_helis[id])


func _new_heli(v: Vehicle) -> Heli:
	var hh: = Heli.new()
	hh.v = v
	hh.h = v.heli
	hh.id = v.get_instance_id()
	var r: = RandomNumberGenerator.new()
	r.seed = hh.id
	var fr: Array = FRAME.get(v.kind, FRAME[Vehicle.Kind.HIND])
	hh.pitch = float(fr[0]) * (1.0 + r.randf_range( - DETUNE, DETUNE))
	hh.frame_db = float(fr[1])
	hh.frame_air = float(fr[2])
	for pool in NEAR_POOLS + FAR_POOLS:
		hh.pick.append([pool, _draw(pool, (_loops[pool] as Array).size())])
	hh.tick_dt = r.randf() * VOICE_DT
	hh.surge_next = audio.now() + r.randf_range(SURGE_GAP.x, SURGE_GAP.y)
	return hh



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


func _forget(hh: Heli) -> void :
	_release(hh)
	for i in _ap.size():
		if _aowner[i] == hh.id:
			_aowner[i] = 0
	_helis.erase(hh.id)






func _assign(now: float) -> void :
	_assign_kind(true, now)
	_assign_kind(false, now)


func _assign_kind(near: bool, now: float) -> void :
	var cap: = NEAR_SLOTS if near else FAR_SLOTS
	var best: Array[Heli] = []
	var best_lv: = PackedFloat32Array()
	for id in _helis:
		var hh: Heli = _helis[id]
		var w_db: = hh.near_db if near else hh.far_db
		if w_db < -30.0:
			continue
		var lv: = hh.level + w_db
		if lv < CULL_DB:
			continue
		if (hh.slot if near else hh.far) >= 0:
			lv += SLOT_HOLD_DB
		if best.size() == cap and lv <= best_lv[cap - 1]:
			continue
		var at: = best.size()
		while at > 0 and best_lv[at - 1] < lv:
			at -= 1
		best.insert(at, hh)
		best_lv.insert(at, lv)
		if best.size() > cap:
			best.resize(cap)
			best_lv.resize(cap)
	var keep: = {}
	for hh in best:
		keep[hh.id] = true
	for s in cap:
		var id: int = _nowner[s] if near else _fowner[s]
		if id != 0 and not keep.has(id):
			var hh: Heli = _helis.get(id)
			if hh != null:
				if near:
					hh.slot = -1
				else:
					hh.far = -1
			_let_go(near, s, now)
	for hh in best:
		if (hh.slot if near else hh.far) >= 0:
			continue
		for s in cap:
			var free: = _nowner[s] == 0 and now >= _nfree[s] if near else _fowner[s] == 0 and now >= _ffree[s]
			if not free:
				continue
			if near:
				_nowner[s] = hh.id
				hh.slot = s
			else:
				_fowner[s] = hh.id
				hh.far = s
			_arm_slot(hh, near, s)
			break


func _arm_slot(hh: Heli, near: bool, s: int) -> void :
	var n: = 6 if near else 2
	var base: = s * 6 if near else _far0 + s * 2
	_letting[s if near else NEAR_SLOTS + s] = 0
	for k in n:
		var i: = base + k
		var pick: Array = hh.pick[k if near else 6 + k]
		if _von[i] == 1:
			_vp[i].stop()
			_von[i] = 0
		_vp[i].stream = (_loops[pick[0]] as Array)[pick[1]]
		_vhas[i] = 1
		_vvol[i] = FLOOR_DB


func _let_go(near: bool, s: int, now: float) -> void :
	if near:
		_nowner[s] = 0
		_nfree[s] = now + 6.0 * DROP_FADE
	else:
		_fowner[s] = 0
		_ffree[s] = now + 6.0 * DROP_FADE
	_letting[s if near else NEAR_SLOTS + s] = 1


func _tick_letting(dt: float) -> void :
	var k: = 1.0 - exp( - dt / DROP_FADE)
	for j in _letting.size():
		if _letting[j] == 0:
			continue
		var near: = j < NEAR_SLOTS
		var s: = j if near else j - NEAR_SLOTS
		var n: = 6 if near else 2
		var base: = s * 6 if near else _far0 + s * 2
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


func _release(hh: Heli) -> void :
	var now: = audio.now()
	if hh.slot >= 0:
		_let_go(true, hh.slot, now)
		hh.slot = -1
	if hh.far >= 0:
		_let_go(false, hh.far, now)
		hh.far = -1




func _tick_heli(hh: Heli, dt: float, now: float) -> void :
	var v: = hh.v
	var h: = hh.h
	if not is_instance_valid(v) or not is_instance_valid(h):
		return
	var tm: = Time.get_ticks_usec() if prof_on else 0
	_motion(hh, dt, now)
	_moments(hh, now)
	if prof_on:
		_prof("motion", tm)
		tm = Time.get_ticks_usec()
	var lis: = audio.listener_at
	var hz: = H_K * (audio.zoom if audio.zoom_audio else 33.0)
	var alt: = maxf(0.0, h._alt)
	var at: = hh.pos
	var to: = Vector3(at.x - lis.x, - maxf(hz - alt, hz * UNDER_K), at.z - lis.z)
	var d: = to.length()
	var dir: = to / d if d > 0.01 else Vector3.DOWN
	var rpm: = h._rpm
	var crashing: = h.state == Helicopter.State.CRASHING and not h._crashed

	var gw: = 1.0
	if h.airborne() or crashing:
		gw = 1.0 - smoothstep(AIR.x, AIR.y, alt)
	hh.ground = gw
	_weigh(hh, d)



	var base: = _law(d) + _fold_db + HELI_DB + hh.frame_db + _db_trim
	var audible: = not hh.down and (rpm >= Helicopter.SOUND_RPM or crashing)
	hh.level = base if audible else -99.0
	if not audible and (hh.slot >= 0 or hh.far >= 0):
		_release(hh)
	if hh.slot < 0 and hh.far < 0:
		return

	var riding: = _follow == v
	var closing: = 0.0 if riding else - hh.vel.dot(dir)
	hh.doppler = lerpf(hh.doppler, clampf(closing / SOUND_MS, - DOPPLER_MAX, DOPPLER_MAX), 
		1.0 - exp( - dt / DOPPLER_EASE))
	var shelf: = SHELF_DB * _logstep(SHELF_NEAR, SHELF_FAR, d) + hh.frame_air
	var place: = _ear_at + dir * 10.0

	var r_air: = lerpf(0.9, 1.0, smoothstep(0.42, 1.0, rpm))
	if crashing:
		r_air = lerpf(CRASH_PITCH, 1.0, clampf((rpm - Helicopter.CRASH_ROTOR_KEEP) / (1.0 - Helicopter.CRASH_ROTOR_KEEP), 
			0.0, 1.0))
	var r_idle: = lerpf(0.62, 1.0, clampf(rpm / IDLE_RPM, 0.0, 1.0)) * (1.0 + 0.12 * smoothstep(IDLE_RPM, 0.78, rpm))
	var r_full: = lerpf(0.9, 1.0, smoothstep(0.42, 1.0, rpm))
	var wobble: = 1.0 + hh.doppler
	if h._damaged and not crashing:

		var t: = now + float(hh.id % 97)
		wobble *= 1.0 + ROUGH_WANDER * sin(t * TAU * 1.3) + 0.6 * ROUGH_WANDER * sin(t * TAU * 3.1)\
		- 0.025 * (hh.surge / SURGE_DB)
	var rate: = hh.pitch * wobble

	var rpm_db: = 0.0
	if rpm < IDLE_RPM:
		rpm_db = 24.0 * log(clampf(rpm / IDLE_RPM, 0.05, 1.0)) / log(10.0)
	var eng_db: = hh.duck + hh.surge + rpm_db

	var facing: = 0.5
	var spd: = Vector2(hh.vel.x, hh.vel.z).length()
	var flat: = Vector2( - dir.x, - dir.z)
	if flat.length_squared() > 0.0001:
		flat = flat.normalized()
		if crashing:
			facing = smoothstep(FACING.x, FACING.y, Vector2(hh.nose.x, hh.nose.z).normalized().dot(flat))
		elif spd > 1.0 and not riding:
			facing = smoothstep(FACING.x, FACING.y, Vector2(hh.vel.x, hh.vel.z).normalized().dot(flat))
	var fly: = smoothstep(FLY.x, FLY.y, spd)
	if crashing:
		fly = maxf(fly, 0.75)
		var swing: = (facing - 0.5) * 2.0
		eng_db += CRASH_SWING_DB * swing
		shelf += 3.0 * minf(0.0, swing)
	var load: = hh.load
	if hh.slot >= 0:
		var s: = hh.slot * 6
		var w: = hh.near_w
		var a_ground: = sqrt(gw)
		var a_air: = sqrt(1.0 - gw)
		var idle_k: = 1.0 - smoothstep(0.42, 0.78, rpm)
		var away_db: = lerpf(AWAY_DB.x, AWAY_DB.y, clampf(spd / 24.0, 0.0, 1.0))
		var under: = -2.0 * load
		_voice(s + L.IDLE, base + IDLE_DB + _db(a_ground * sqrt(idle_k) * w) + eng_db, rate * r_idle, shelf, place, dt)
		_voice(s + L.FULL, base + FULL_DB + _db(a_ground * sqrt(1.0 - idle_k) * w) + eng_db, rate * r_full, shelf, 
			place, dt)
		_voice(s + L.HOVER, base + HOVER_DB + _db(a_air * sqrt(1.0 - fly) * w) + eng_db + under, rate * r_air, shelf, 
			place, dt)
		_voice(s + L.CHOP, base + CHOP_DB + _db(a_air * load * w) + eng_db, rate * r_air, shelf, place, dt)
		_voice(s + L.TOWARD, base + TOWARD_DB + _db(a_air * sqrt(fly * facing) * w) + eng_db + under, rate * r_air, 
			shelf, place, dt)
		_voice(s + L.AWAY, base + away_db + _db(a_air * sqrt(fly * (1.0 - facing)) * w) + eng_db + under, 
			rate * r_air, shelf, place, dt)
	if hh.far >= 0:
		var s: = _far0 + hh.far * 2

		var mid_shelf: = minf(0.0, shelf - SHELF_DB * _logstep(SHELF_NEAR, SHELF_FAR, MID_REC_M))
		var far_shelf: = minf(0.0, shelf - SHELF_DB * _logstep(SHELF_NEAR, SHELF_FAR, FAR_REC_M))

		var grounded_db: = -10.0 * gw
		var r_far: = rate * lerpf(r_air, r_idle * 0.92, gw)
		_voice(s, base + MID_DB + grounded_db + _db(sqrt(hh.mid_k) * hh.far_w) + eng_db, r_far, mid_shelf, place, dt)
		_voice(s + 1, base + FAR_DB + grounded_db + _db(sqrt(1.0 - hh.mid_k) * hh.far_w) + eng_db, r_far, far_shelf, 
			place, dt)
	if prof_on:
		_prof("voices", tm)



func _weigh(hh: Heli, d: float) -> void :
	hh.dist = d
	var reach: = lerpf(1.0, GROUND_REACH, hh.ground)
	var k: = _logstep(NEAR_IN * reach, NEAR_OUT * reach, d)
	hh.near_w = cos(k * PI * 0.5)
	hh.far_w = sin(k * PI * 0.5)
	hh.near_db = _db(hh.near_w)
	hh.far_db = _db(hh.far_w)
	hh.mid_k = 1.0 - _logstep(MID_IN, MID_OUT, d)




func _motion(hh: Heli, dt: float, now: float) -> void :
	var v: = hh.v
	var h: = hh.h
	var xf: = v.global_transform
	var p: = xf.origin
	if hh.pos == Vector3.INF or p.distance_squared_to(hh.pos) > 400.0:
		hh.pos = p
		hh.vel = Vector3.ZERO
		return
	var raw: = (p - hh.pos) / dt
	hh.pos = p
	var prev: = hh.vel
	hh.vel = hh.vel.lerp(raw, 1.0 - exp( - dt / 0.15))
	var a: = Vector2(hh.vel.x - prev.x, hh.vel.z - prev.z).length() / dt
	hh.acc = lerpf(hh.acc, a, 1.0 - exp( - dt / 0.3))
	hh.sink = lerpf(hh.sink, - hh.vel.y, 1.0 - exp( - dt / 0.4))
	var b: = xf.basis.orthonormalized()
	hh.nose = - b.z

	hh.bank = absf(asin(clampf(b.x.y, -1.0, 1.0)))
	var load: = 0.0
	if h.airborne():
		load = maxf(smoothstep(LOAD_ACC.x, LOAD_ACC.y, hh.acc), smoothstep(LOAD_BANK.x, LOAD_BANK.y, hh.bank))

		load = maxf(load, smoothstep(LOAD_SINK.x, LOAD_SINK.y, hh.sink) * 0.8)
		if h.state == Helicopter.State.CRASHING:
			load = 0.85
	hh.load = lerpf(hh.load, load, 1.0 - exp( - dt / 0.35))

	if now < hh.duck_from:
		pass
	elif now >= hh.duck_until:
		hh.duck = move_toward(hh.duck, 0.0, 40.0 * dt)
	elif hh.duck_db < -40.0:
		hh.duck = hh.duck_db
	else:
		hh.duck = move_toward(hh.duck, hh.duck_db, 90.0 * dt)
	hh.surge = move_toward(hh.surge, 0.0, 22.0 * dt)
	if h._damaged and now >= hh.surge_next:
		hh.surge = SURGE_DB * _rng.randf_range(0.6, 1.0)
		hh.surge_next = now + _rng.randf_range(SURGE_GAP.x, SURGE_GAP.y)




func _moments(hh: Heli, now: float) -> void :
	var h: = hh.h
	var st: int = h.state
	var rpm: = h._rpm
	if h._crashed and not hh.down:
		hh.down = true
		hh.level = -99.0
	if hh.state < 0:
		hh.state = st
		hh.rpm = rpm
		hh.hp = hh.v.hp
		return
	if st != hh.state:
		_on_state(hh, hh.state, st, now)
		hh.state = st

	if st == Helicopter.State.GROUNDED and hh.rpm >= SHUT_AT and rpm < SHUT_AT and rpm < hh.rpm and not hh.down:
		_accent(hh, "shutdown", 0.0)
	hh.rpm = rpm

	var hurt: = hh.hp >= 0.0 and hh.v.hp < hh.hp - 0.04 * hh.v.max_hp()
	hh.hp = hh.v.hp
	if hh.load < SLAP_OFF:
		hh.slap_armed = true
	if h.airborne() and not hh.down and now - hh.slap_t >= SLAP_GAP\
	and ((hh.slap_armed and hh.load >= SLAP_ON) or hurt):
		hh.slap_armed = false
		hh.slap_t = now
		_accent(hh, "slap", 0.0 if not hurt else 2.0)


func _on_state(hh: Heli, was: int, st: int, now: float) -> void :
	if st == Helicopter.State.SPOOLING and was == Helicopter.State.GROUNDED:
		_accent(hh, "start" if hh.rpm < COLD_RPM else "throttle", 0.0)
	elif st == Helicopter.State.LIFTING\
	and (was == Helicopter.State.SPOOLING or was == Helicopter.State.GROUNDED):

		_accent(hh, "lift", 0.0, maxf(0.0, hh.accent_end - now - 1.0))
	elif st == Helicopter.State.GROUNDED and was == Helicopter.State.LANDING:
		_accent(hh, "settle", 0.0)
	elif st == Helicopter.State.CRASHING:
		hh.slap_t = now
		_accent(hh, "slap", 3.0)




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







func _accent(hh: Heli, kind: String, db: float, late: = 0.0) -> void :
	var spec: Array = ACCENT.get(kind, [])
	if spec.is_empty() or not is_instance_valid(hh.v):
		return
	var pool: String = spec[0]
	var far_twin: String = spec[3]
	var use_far: = far_twin != "" and hh.far_w > 0.75 and _accents.has(far_twin)
	if use_far:
		pool = far_twin
	var streams: Array = _accents.get(pool, [])
	if streams.is_empty():
		return
	fired[kind] = int(fired.get(kind, 0)) + 1
	fired_log.append([hh.id, kind])
	if fired_log.size() > 64:
		fired_log.pop_front()
	var trim: = HELI_DB + hh.frame_db + _db_trim + float(spec[1]) + db
	var lv: = trim + _law(hh.dist) + _fold_db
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
	var rate: = hh.pitch * _rng.randf_range(0.985, 1.015)
	var delay: = minf(LATE_MAX, hh.dist / SOUND_MS) + late
	var p: = _ap[slot]
	if now < _aend[slot] or _apending[slot] != null:
		p.stop()
	else:
		_alive += 1
	var length: = s.get_length() / rate
	_aowner[slot] = hh.id
	_adb[slot] = trim
	_alv[slot] = lv
	_astart[slot] = now + delay
	_aend[slot] = now + delay + length
	_afar[slot] = 1 if use_far else 0
	_arate[slot] = rate
	_aat[slot] = hh.v.global_position
	_apending[slot] = s
	if kind != "slap":
		hh.accent_end = maxf(hh.accent_end, now + delay + length)
	var duck: float = spec[2]
	if duck < 0.0:
		hh.duck_db = duck
		hh.duck_from = now + delay

		hh.duck_until = now + delay + maxf(0.2, length - (0.8 if kind == "slap" else 1.5))


func _any_due(now: float) -> bool:
	for i in _ap.size():
		if _apending[i] != null and now >= _astart[i]:
			return true
	return false




func _tick_accents(now: float) -> void :
	var lis: = audio.listener_at
	var hz: = H_K * (audio.zoom if audio.zoom_audio else 33.0)
	var alive: = 0
	for i in _ap.size():
		if _apending[i] == null and now >= _aend[i]:
			continue
		alive += 1
		var p: = _ap[i]
		var hh: Heli = _helis.get(_aowner[i])
		var alt: = 0.0
		if hh != null and is_instance_valid(hh.v):
			_aat[i] = hh.v.global_position
			alt = maxf(0.0, hh.h._alt) if is_instance_valid(hh.h) else 0.0
			if hh.down:
				p.stop()
				_apending[i] = null
				_aend[i] = now
				alive -= 1
				continue
		if _apending[i] != null:
			if now < _astart[i]:
				continue
			p.stream = _apending[i]
			_apending[i] = null
			p.pitch_scale = clampf(_arate[i], 0.25, 2.5)
			p.volume_db = FLOOR_DB
			p.play()
		var to: = Vector3(_aat[i].x - lis.x, - maxf(hz - alt, hz * UNDER_K), _aat[i].z - lis.z)
		var d: = to.length()
		var lv: = maxf(_adb[i] + _law(d) + _fold_db, FLOOR_DB)
		_alv[i] = lv
		if absf(p.volume_db - lv) > 0.05:
			p.volume_db = lv
		var shelf: = SHELF_DB * _logstep(SHELF_NEAR, SHELF_FAR, d)
		if _afar[i] == 1:
			shelf = minf(0.0, shelf - SHELF_DB * _logstep(SHELF_NEAR, SHELF_FAR, FAR_REC_M))
		var fdb: = _shelf_db(lv, shelf)
		if absf(p.attenuation_filter_db - fdb) > 0.25:
			p.attenuation_filter_db = fdb
		p.global_position = _ear_at + (to / d if d > 0.01 else Vector3.DOWN) * 10.0
	_alive = alive




static func _law(d: float) -> float:
	return minf(NEAR_GAIN, - LAW_DB * log(maxf(d, 1.0) / REF_M) / log(2.0))


func _fold() -> float:
	var z: = audio.zoom if audio.zoom_audio else 33.0
	if z <= FOLD_ZOOM:
		return 0.0
	return FOLD_DB * _logstep(FOLD_ZOOM, ZOOM_GONE, z)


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



func heard() -> int:
	var n: = 0
	for id in _helis:
		var hh: Heli = _helis[id]
		if hh.slot >= 0 or hh.far >= 0:
			n += 1
	return n



func loudest(v: Vehicle) -> float:
	var hh: Heli = _helis.get(v.get_instance_id()) if v != null else null
	if hh == null:
		return -99.0
	var best: = -99.0
	if hh.slot >= 0:
		for k in 6:
			var i: = hh.slot * 6 + k
			if _von[i] == 1:
				best = maxf(best, _vvol[i])
	if hh.far >= 0:
		for k in 2:
			var i: = _far0 + hh.far * 2 + k
			if _von[i] == 1:
				best = maxf(best, _vvol[i])
	return best



func layer_db(v: Vehicle, layer: int) -> float:
	var hh: Heli = _helis.get(v.get_instance_id()) if v != null else null
	if hh == null or hh.slot < 0:
		return -99.0
	var i: = hh.slot * 6 + layer
	return _vvol[i] if _von[i] == 1 else -99.0



func clear() -> void :
	for id in _helis.keys():
		_release(_helis[id])
	_helis.clear()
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
