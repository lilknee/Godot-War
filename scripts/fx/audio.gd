class_name Audio
extends Node3D


































const DIR: = "res://Assets/Audio/"







const VOICES: = 64


const CULL: = 96.0












const NEAR_FLOOR: = 34.0

















const DISTANCE_COMPRESS: = 0.35















const FILTER_UNIT: = 10.0






const ZOOM_K: = 0.8





const ZOOM_FLOOR_POW: = 0.6




const GUN_LAW: = 5.0
const GUN_REF: = 20.0


const GUN_ZOOM_K: = 0.5


const GUN_VOICES: = 80



const GUN_RESERVE: = 8
const GUN_GIVE_FADE: = 0.5


const GUN_STEAL_FADE: = 0.05

const GUN_FILTER_OFF: = 20500.0



const PANNING: = 1.4





const STEAL_FADE: = 0.055


const FADE_FLOOR: = -46.0



























const SPEC: = {
	"shot_rifleman": {"db": -5.0, "unit": 13.0, "carry": 68.0, "pri": 6, "gap": 0.024, "hold": 0.34}, 
	"shot_lmg": {"db": -3.0, "unit": 16.0, "carry": 80.0, "pri": 8, "gap": 0.028, "hold": 0.34}, 
	"shot_marksman": {"db": -4.0, "unit": 15.0, "carry": 86.0, "pri": 8, "gap": 0.0, "hold": 0.42}, 
	"shot_medic": {"db": -6.0, "unit": 12.0, "carry": 62.0, "pri": 5, "gap": 0.024, "hold": 0.32}, 
	"shot_support": {"db": -6.0, "unit": 12.0, "carry": 63.0, "pri": 5, "gap": 0.024, "hold": 0.32}, 











	"rpg": {"db": -2.5, "unit": 20.0, "carry": 90.0, "pri": 9, "gap": 0.0, "hold": 0.9, "var": 0.09}, 





	"mortar": {"db": 3.0, "unit": 20.0, "carry": 90.0, "pri": 9, "gap": 0.0, "hold": 0.7, "var": 0.07, 
		"bank": "blast", "take": [0, 2, 6]}, 
	"impact_stone": {"db": -10.0, "unit": 6.0, "carry": 34.0, "pri": 3, "gap": 0.03, "hold": 0.2}, 


	"kick_thump": {"db": -8.0, "unit": 5.0, "carry": 40.0, "pri": 4, "gap": 0.05, "hold": 0.3, "var": 0.06}, 
	"ricochet": {"db": -12.0, "unit": 7.0, "carry": 38.0, "pri": 3, "gap": 0.09, "hold": 0.25}, 
	"flesh": {"db": -8.0, "unit": 5.0, "carry": 24.0, "pri": 5, "gap": 0.03, "hold": 0.2}, 
	"down": {"db": -5.0, "unit": 6.0, "carry": 30.0, "pri": 7, "gap": 0.0, "hold": 0.3}, 







	"blast": {"db": 2.0, "unit": 26.0, "carry": 96.0, "pri": 10, "gap": 0.04, "hold": 1.6, "var": 0.13}, 
	"bounce": {"db": -11.0, "unit": 4.0, "carry": 20.0, "pri": 3, "gap": 0.04, "hold": 0.2}, 
	"reload": {"db": -12.0, "unit": 3.5, "carry": 17.0, "pri": 4, "gap": 0.0, "hold": 0.5}, 



	"jam_dry": {"db": -15.0, "unit": 3.0, "carry": 12.0, "pri": 3, "gap": 0.0, "hold": 0.12}, 
	"mag_slap": {"db": -12.0, "unit": 3.5, "carry": 16.0, "pri": 4, "gap": 0.0, "hold": 0.2}, 
	"rack": {"db": -10.0, "unit": 3.5, "carry": 18.0, "pri": 4, "gap": 0.0, "hold": 0.3}, 
	"footstep": {"db": -19.0, "unit": 2.2, "carry": 11.0, "pri": 1, "gap": 0.05, "hold": 0.12}, 
	"radio_up": {"db": -11.0, "unit": 3.0, "carry": 14.0, "pri": 4, "gap": 0.0, "hold": 0.2}, 
	"radio_down": {"db": -11.0, "unit": 3.0, "carry": 14.0, "pri": 4, "gap": 0.0, "hold": 0.2}, 
	"crate": {"db": -6.0, "unit": 5.0, "carry": 26.0, "pri": 6, "gap": 0.0, "hold": 0.4}, 











	"ui_tick": {"db": -8.0, "unit": 5.0, "carry": 30.0, "pri": 4, "gap": 0.0, 
		"hold": 0.14, "var": 0.02}, 




















	"rotor": {"db": -4.0, "unit": 22.0, "carry": 190.0, "pri": 4, "gap": 0.0, 
		"hold": 0.07, "var": 0.045}, 







	"rotor_bed": {"db": -7.0, "unit": 22.0, "carry": 190.0, "var": 0.0}, 



	"bomb": {"db": 5.0, "unit": 40.0, "carry": 260.0, "pri": 10, "gap": 0.05, 
		"hold": 3.2, "var": 0.1}, 
	"jet_bed": {"db": -5.0, "unit": 30.0, "carry": 520.0, "var": 0.0}, 




	"sam_launch": {"db": 4.0, "unit": 22.0, "carry": 160.0, "pri": 9, "gap": 0.0, 
		"hold": 1.8, "var": 0.06}, 
	"sam_burst": {"db": 4.0, "unit": 30.0, "carry": 220.0, "pri": 10, "gap": 0.03, 
		"hold": 1.4, "var": 0.1}, 
	"flares": {"db": -1.0, "unit": 16.0, "carry": 120.0, "pri": 7, "gap": 0.0, 
		"hold": 0.9, "var": 0.05}, 



	"splash": {"db": -5.0, "unit": 10.0, "carry": 70.0, "pri": 5, "gap": 0.06, "hold": 1.4, "var": 0.12}, 
	"collapse": {"db": 4.0, "unit": 32.0, "carry": 200.0, "pri": 10, "gap": 0.4, "hold": 4.6, "var": 0.07}, 




	"minigun_bed": {"db": -1.0, "unit": 18.0, "carry": 120.0, "var": 0.0}, 
	"minigun_tail": {"db": -4.0, "unit": 14.0, "carry": 100.0, "pri": 6, "gap": 0.05, 
		"hold": 1.2, "var": 0.06}, 






	"silo_alarm": {"db": -6.0, "unit": 16.0, "carry": 60.0, "var": 0.0}, 
	"silo_doors": {"db": -9.0, "unit": 12.0, "carry": 50.0, "var": 0.0}, 


	"digger_soil": {"db": -5.0, "unit": 10.0, "carry": 90.0, "pri": 4, "gap": 0.12, "hold": 0.5, "var": 0.1}, 
	"digger_bite": {"db": -6.0, "unit": 9.0, "carry": 80.0, "pri": 4, "gap": 0.12, "hold": 0.4, "var": 0.08}, 
	"digger_clank": {"db": -9.0, "unit": 7.0, "carry": 60.0, "pri": 3, "gap": 0.06, "hold": 0.2, "var": 0.1}, 
	"digger_hyd": {"db": -14.0, "unit": 9.0, "carry": 55.0, "var": 0.0}, 




	"car_alarm": {"db": -9.0, "unit": 9.0, "carry": 45.0, "var": 0.0}, 
}




const BED_FADE: = 0.45






const BED_EASE: = 0.22

var enabled: = true
var listener_at: = Vector3.ZERO

var zoom: = 33.0

var zoom_audio: = true

var delay_scale: = 1.0


var far_delay: = true
var _later: Array = []

var game: Node = null


var gunfire = null
const _GUNFIRE: = preload("res://scripts/fx/gunfire.gd")


var vehicles = null
const _VEHICLES: = preload("res://scripts/fx/vehicle_sound.gd")


var helis = null
const _HELIS: = preload("res://scripts/fx/heli_sound.gd")

var _bank: = {}
var _players: Array[AudioStreamPlayer3D] = []
var _free_at: = PackedFloat64Array()
var _ends_at: = PackedFloat64Array()
var _src: = PackedVector3Array()
var _pri: = PackedInt32Array()
var _gen: = PackedInt32Array()
var _tw: Array[Tween] = []
var _last: = {}
var _t: = 0.0
var _warned: = false

var _cam_seen: = Vector4(INF, INF, INF, INF)
var _cam_frame: = 0


var _gp: Array[AudioStreamPlayer3D] = []
var _gsrc: = PackedVector3Array()
var _gdb: = PackedFloat32Array()
var _gd: = PackedFloat32Array()
var _ggen: = PackedInt32Array()
var _gpri: = PackedInt32Array()
var _gend: = PackedFloat64Array()
var _glev: = PackedFloat32Array()
var _glaw: = PackedFloat32Array()
var _gref: = PackedFloat32Array()
var _gtw: Array[Tween] = []


var _beds: Array[AudioStreamPlayer3D] = []
var _bed_src: = PackedVector3Array()
var _bed_stem: Array[String] = []
var _bed_live: = PackedByteArray()
var _bed_tw: Array[Tween] = []
var _loops: = {}


func _ready() -> void :
	name = "Audio"
	for stem in SPEC:
		var streams: Array = []


		var spec: Dictionary = SPEC[stem]
		var take: Array = spec.get("take", range(8))
		for i in take:
			var p: = "%s%s_%d.wav" % [DIR, spec.get("bank", stem), i]
			if not ResourceLoader.exists(p):
				break
			var s: = ResourceLoader.load(p) as AudioStream
			if s != null:
				streams.append(s)
		if not streams.is_empty():
			_bank[stem] = streams

	if _bank.is_empty():
		push_warning("Audio: no baked sounds in %s -- run tools/bake_audio.py. "
			%DIR + "The game runs silent.")
		enabled = false
		return

	for i in VOICES:
		var p: = _new_player()
		add_child(p)
		_players.append(p)
		_free_at.append(-1.0)
		_ends_at.append(-1.0)
		_src.append(Vector3.ZERO)
		_pri.append(-1)
		_gen.append(0)
		_tw.append(null)

	for i in GUN_VOICES:
		var p: = _new_gun_player()
		add_child(p)
		_gp.append(p)
		_gsrc.append(Vector3.ZERO)
		_gdb.append(0.0)
		_gd.append(0.0)
		_ggen.append(0)
		_gpri.append(0)
		_gend.append(-1.0)
		_glev.append(-99.0)
		_glaw.append(GUN_LAW)
		_gref.append(GUN_REF)
		_gtw.append(null)
	gunfire = _GUNFIRE.new(self)
	var vs = _VEHICLES.new(self)
	if vs.ready():
		vehicles = vs
	var hs = _HELIS.new(self)
	if hs.ready():
		helis = hs


func _process(delta: float) -> void :
	_t += delta
	if not enabled:
		return


	if gunfire != null:
		gunfire.tick()
		_reserve()

	if vehicles != null:
		vehicles.tick(delta)
	if helis != null:
		helis.tick(delta)
	if not _later.is_empty():
		var i: = 0
		while i < _later.size():
			var ev: Array = _later[i]
			if _t < float(ev[0]):
				i += 1
				continue
			_later.remove_at(i)
			play(ev[1], ev[2], ev[3], ev[4])

















	var cam: = Vector4(listener_at.x, listener_at.y, listener_at.z, zoom)
	var step: = Vector3(cam.x - _cam_seen.x, cam.y - _cam_seen.y, cam.z - _cam_seen.z)
	if step.length_squared() < 2.5e-05 * zoom * zoom\
	and absf(zoom - _cam_seen.w) < 0.01 * zoom:
		return
	_cam_seen = cam




	_cam_frame += 1
	for i in _players.size():
		var p: = _players[i]
		if p.playing:
			p.global_position = _placed(_src[i])
	for i in _gp.size():
		if _t < _gend[i]:
			var every: = 2 if _gd[i] < 110.0 else (3 if _gd[i] < 230.0 else 6)
			if (_cam_frame + i) % every == 0:
				_place_gun(i)
	for i in _beds.size():
		var p: = _beds[i]
		if p.playing:
			p.global_position = _placed(_bed_src[i])




func play(stem: String, at: Vector3, pitch: = 1.0, db: = 0.0) -> void :
	if not enabled:
		return



	if (stem == "sam_burst" or stem == "sam_launch") and gunfire != null and gunfire.blast != null\
	and gunfire.blast.live():
		if stem == "sam_burst":
			gunfire.blast.air(at, pitch, db)
		else:
			gunfire.blast.sound(Game.Sfx.SAM, at, db, -1, 1.0)
		return
	var streams: Array = _bank.get(stem, [])
	if streams.is_empty():
		return
	var spec: Dictionary = SPEC.get(stem, {})
	if at.distance_to(listener_at) > minf(float(spec.get("carry", 30.0)), CULL):
		return
	var gap: float = spec.get("gap", 0.0)
	if gap > 0.0 and _t - float(_last.get(stem, -99.0)) < gap:
		return
	_last[stem] = _t

	var pri: int = spec.get("pri", 5)
	var slot: = _claim(pri)
	if slot < 0:
		return

	var stream: AudioStream = streams[randi() % streams.size()]



	var spread: float = spec.get("var", 0.065)
	var rate: = clampf(pitch * randf_range(1.0 - spread, 1.0 + spread), 0.4, 2.4)












	var vol: = _level(spec, db)

	var p: = _players[slot]
	p.unit_size = FILTER_UNIT




	p.max_distance = 0.0
	_gen[slot] += 1
	_pri[slot] = pri
	_src[slot] = at
	var len_s: = stream.get_length() / rate

	_free_at[slot] = _t + minf(len_s, float(spec.get("hold", 0.35)))
	_ends_at[slot] = _t + len_s

	_kill_tween(slot)
	if p.playing:



		_free_at[slot] += STEAL_FADE
		_ends_at[slot] += STEAL_FADE
		var gen: = _gen[slot]
		var tw: = create_tween()
		_tw[slot] = tw
		tw.tween_property(p, "volume_db", FADE_FLOOR, STEAL_FADE)
		tw.tween_callback(_arm.bind(slot, gen, stream, _placed(at), vol, rate, 
			TunnelSound.bus_for(at)))
	else:
		_arm(slot, _gen[slot], stream, _placed(at), vol, rate, TunnelSound.bus_for(at))






func _level(spec: Dictionary, db: float) -> float:
	var unit: float = spec.get("unit", 10.0)
	var reach: float = spec.get("carry", 30.0)
	var anchor: float = reach / 3.0


	return float(spec.get("db", -6.0)) + db\
	+ 20.0 * (log(_virtual(anchor, NEAR_FLOOR) / anchor) / log(10.0))\
	+ 20.0 * (log(unit / FILTER_UNIT) / log(10.0))







func _placed(at: Vector3) -> Vector3:
	var to: = at - listener_at
	var d: = to.length()
	var floor_m: = _floor()
	if d < 0.01:
		return listener_at + Vector3(0.0, 0.0, floor_m)
	return listener_at + to * (_virtual(d, floor_m) / d)







func _virtual(d: float, floor_m: float) -> float:
	var far: = sqrt(d * d + floor_m * floor_m)
	return floor_m * pow(far / floor_m, DISTANCE_COMPRESS)




func _floor() -> float:
	if not zoom_audio:
		return NEAR_FLOOR
	var h: = ZOOM_K * zoom
	if h <= NEAR_FLOOR:
		return NEAR_FLOOR
	return NEAR_FLOOR * pow(h / NEAR_FLOOR, ZOOM_FLOOR_POW)



























func gun_distance(h: float) -> float:
	var hz: = GUN_ZOOM_K * (zoom if zoom_audio else 33.0)
	return sqrt(h * h + hz * hz)



func gun_level(d: float) -> float:
	return - GUN_LAW * log(maxf(d, GUN_REF) / GUN_REF) / log(2.0)










func play_gun(stream: AudioStream, at: Vector3, db: float, rate: float, pri: int, 
		pan: float, dull: = 0.0, law: = GUN_LAW, ref: = GUN_REF, from: = 0.0, 
		bus_name: = &"") -> Array:
	if not enabled or stream == null or _gp.is_empty():
		return []



	var slot: = -1
	for i in _gp.size():
		if _t >= _gend[i]:
			slot = i
			break
	if slot < 0:
		slot = _quietest(pri)
		if slot < 0:
			return []
	var p: = _gp[slot]
	_ggen[slot] += 1
	var gen: = _ggen[slot]
	_gpri[slot] = pri
	_gsrc[slot] = at
	_gdb[slot] = db
	_glaw[slot] = law
	_gref[slot] = ref
	_kill_gun_tween(slot)
	var bus: = TunnelSound.bus_for(at) if bus_name == &"" else bus_name
	var left: = maxf(stream.get_length() - from, 0.0)
	if _t < _gend[slot]:
		_gend[slot] = _t + GUN_STEAL_FADE + left / rate
		var tw: = create_tween()
		_gtw[slot] = tw
		tw.tween_property(p, "volume_db", FADE_FLOOR, GUN_STEAL_FADE)
		tw.tween_callback(_arm_gun.bind(slot, gen, stream, rate, pan, dull, bus, from))
	else:
		_gend[slot] = _t + left / rate
		_arm_gun(slot, gen, stream, rate, pan, dull, bus, from)
	return [slot, gen]


func _arm_gun(slot: int, gen: int, stream: AudioStream, rate: float, pan: float, 
		dull: float, bus_name: StringName, from: = 0.0) -> void :
	if _ggen[slot] != gen:
		return
	var p: = _gp[slot]
	_gtw[slot] = null
	if p.bus != bus_name:
		p.bus = bus_name
	p.stream = stream
	p.pitch_scale = rate
	p.panning_strength = pan
	if dull < 0.0:
		p.attenuation_filter_cutoff_hz = 4500.0
		p.attenuation_filter_db = dull
	else:
		p.attenuation_filter_cutoff_hz = GUN_FILTER_OFF
	_place_gun(slot)
	p.play(from)




func _quietest(pri: int) -> int:
	var best: = -1
	var best_db: = INF
	for i in _gp.size():
		if _t >= _gend[i] or _gpri[i] > pri:
			continue
		var tw: = _gtw[i]
		if tw != null and tw.is_valid():
			continue
		if _glev[i] < best_db:
			best_db = _glev[i]
			best = i
	return best





func _reserve() -> void :
	var free: = 0
	for i in _gp.size():
		if _t >= _gend[i]:
			free += 1
			if free > GUN_RESERVE:
				return
	var q: = _quietest(1000)
	if q >= 0:
		_give(q, GUN_GIVE_FADE)



func _give(i: int, time: float) -> void :
	var p: = _gp[i]
	_kill_gun_tween(i)
	_gend[i] = minf(_gend[i], _t + time)
	var tw: = create_tween()
	_gtw[i] = tw
	tw.tween_property(p, "volume_db", FADE_FLOOR, time)
	tw.tween_callback(p.stop)


func _kill_gun_tween(i: int) -> void :
	var tw: = _gtw[i]
	if tw != null and tw.is_valid():
		tw.kill()
	_gtw[i] = null



func gun_free() -> bool:
	for i in _gp.size():
		if _t >= _gend[i]:
			return true
	return false



func gun_alive(slot: int, gen: int) -> bool:
	return _ggen[slot] == gen and _t < _gend[slot]




func move_gun(slot: int, gen: int, at: Vector3) -> void :
	if not gun_alive(slot, gen):
		return
	_gsrc[slot] = at
	_place_gun(slot)




func keep_gun(slot: int, gen: int, until: float) -> void :
	if gun_alive(slot, gen):
		_gend[slot] = maxf(_gend[slot], until)




func fade_gun(slot: int, gen: int, time: float) -> void :
	if not gun_alive(slot, gen):
		return
	var tw: = _gtw[slot]
	if tw != null and tw.is_valid():
		return
	_give(slot, time)




func _place_gun(i: int) -> void :
	var p: = _gp[i]
	var to: = _gsrc[i] - listener_at
	var h: = Vector2(to.x, to.z).length()
	var hz: = GUN_ZOOM_K * (zoom if zoom_audio else 33.0)
	var d: = sqrt(h * h + hz * hz)
	_gd[i] = d
	var tw: = _gtw[i]


	_glev[i] = _gdb[i] - _glaw[i] * log(maxf(d, _gref[i]) / _gref[i]) / log(2.0)
	if tw == null or not tw.is_valid():
		p.volume_db = _glev[i]
	var dir: = Vector3(to.x, - hz, to.z)
	if dir.length_squared() < 0.0001:
		dir = Vector3.DOWN



	p.global_position = listener_at + Vector3(0.0, 1.6, 0.0) + dir.normalized() * 10.0



func gun_voices_busy() -> int:
	var n: = 0
	for i in _gp.size():
		if _t < _gend[i]:
			n += 1
	return n









const LIMIT_CEILING: = -0.5
const LIMIT_RELEASE: = 0.1


func master_limit(on: bool) -> void :
	var bus: = AudioServer.get_bus_index(&"Master")
	if bus < 0:
		return
	for i in range(AudioServer.get_bus_effect_count(bus) - 1, -1, -1):
		if AudioServer.get_bus_effect(bus, i) is AudioEffectHardLimiter:
			if on:
				return
			AudioServer.remove_bus_effect(bus, i)
	if on:
		var lim: = AudioEffectHardLimiter.new()
		lim.ceiling_db = LIMIT_CEILING
		lim.release = LIMIT_RELEASE
		AudioServer.add_bus_effect(bus, lim)






func play_far(stem: String, at: Vector3, pitch: = 1.0, db: = 0.0) -> void :
	var h: = Vector2(at.x - listener_at.x, at.z - listener_at.z).length()


	if far_delay:
		var hz: = GUN_ZOOM_K * (zoom if zoom_audio else 33.0)
		h = sqrt(h * h + hz * hz)
	var late: = minf(delay_scale * h / 343.0, 1.5)
	if late < 0.02:
		play(stem, at, pitch, db)
		return
	_later.append([_t + late, stem, at, pitch, db])




func now() -> float:
	return _t



func voices_busy() -> int:
	var n: = 0
	for p in _players:
		if p.playing:
			n += 1
	return n





func _arm(slot: int, gen: int, stream: AudioStream, pos: Vector3, 
		vol: float, rate: float, bus_name: StringName = &"") -> void :
	if _gen[slot] != gen:
		return
	var p: = _players[slot]



	if bus_name != &"" and p.bus != bus_name:
		p.bus = bus_name
	p.stream = stream
	p.global_position = pos
	p.volume_db = vol
	p.pitch_scale = rate
	p.play()


func _kill_tween(slot: int) -> void :
	var tw: = _tw[slot]
	if tw != null and tw.is_valid():
		tw.kill()
	_tw[slot] = null











func _claim(pri: int) -> int:
	var ringing: = -1
	var ringing_since: = 1e+30
	var worst: = -1
	var worst_pri: = pri
	for i in _players.size():
		if _t >= _free_at[i]:
			if _t >= _ends_at[i]:



				return i
			elif _free_at[i] < ringing_since:
				ringing_since = _free_at[i]
				ringing = i
			continue
		if _pri[i] < worst_pri:
			worst_pri = _pri[i]
			worst = i
	return ringing if ringing >= 0 else worst


























func bed_start(stem: String) -> int:
	if not enabled:
		return -1
	var streams: Array = _bank.get(stem, [])
	if streams.is_empty():
		return -1
	var slot: = -1
	for i in _beds.size():
		if _bed_live[i] == 0 and not _beds[i].playing:
			slot = i
			break
	if slot < 0:
		var np: = _new_player()
		add_child(np)
		_beds.append(np)
		_bed_src.append(Vector3.ZERO)
		_bed_stem.append("")
		_bed_live.append(0)
		_bed_tw.append(null)
		slot = _beds.size() - 1
	var p: = _beds[slot]
	_kill_bed_tween(slot)
	var stream: AudioStream = _looped(stem, streams[randi() % streams.size()])
	p.stream = stream
	p.unit_size = FILTER_UNIT
	p.max_distance = 0.0
	p.volume_db = FADE_FLOOR
	p.pitch_scale = 1.0
	_bed_src[slot] = listener_at + Vector3(0.0, 0.0, CULL)
	_bed_stem[slot] = stem
	_bed_live[slot] = 1
	p.global_position = _placed(_bed_src[slot])


	p.play(randf() * stream.get_length())
	return slot







func bed_set(id: int, at: Vector3, db: = 0.0, pitch: = 1.0) -> void :
	if id < 0 or id >= _beds.size() or _bed_live[id] == 0:
		return
	var p: = _beds[id]
	var spec: Dictionary = SPEC.get(_bed_stem[id], {})
	_bed_src[id] = at
	p.global_position = _placed(at)
	var want: = FADE_FLOOR
	if at.distance_to(listener_at) <= float(spec.get("carry", 30.0)):
		want = maxf(_level(spec, db), FADE_FLOOR)
	p.volume_db = lerpf(p.volume_db, want, BED_EASE)
	p.pitch_scale = clampf(pitch, 0.25, 2.4)




func bed_stop(id: int, fade: = BED_FADE) -> void :
	if id < 0 or id >= _beds.size() or _bed_live[id] == 0:
		return
	_bed_live[id] = 0
	var p: = _beds[id]
	_kill_bed_tween(id)
	if not p.playing:
		return
	var tw: = create_tween()
	_bed_tw[id] = tw
	tw.tween_property(p, "volume_db", FADE_FLOOR, fade)
	tw.tween_callback(p.stop)



func beds_live() -> int:
	var n: = 0
	for b in _bed_live:
		n += int(b)
	return n



func _looped(stem: String, base: AudioStream) -> AudioStream:
	if _loops.has(stem):
		return _loops[stem]
	var w: = base as AudioStreamWAV
	if w == null:
		return base
	var s: = w
	if w.loop_mode != AudioStreamWAV.LOOP_FORWARD:
		s = w.duplicate() as AudioStreamWAV
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = int(round(s.get_length() * s.mix_rate))
	_loops[stem] = s
	return s


func _kill_bed_tween(slot: int) -> void :
	var tw: = _bed_tw[slot]
	if tw != null and tw.is_valid():
		tw.kill()
	_bed_tw[slot] = null





func _new_player() -> AudioStreamPlayer3D:
	var p: = AudioStreamPlayer3D.new()

	p.bus = MenuMusic.sfx_bus()
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	p.max_distance = 0.0





	p.attenuation_filter_cutoff_hz = 2600.0
	p.attenuation_filter_db = -30.0



	p.max_db = 0.0




	p.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED



	p.panning_strength = PANNING
	return p




func _new_gun_player() -> AudioStreamPlayer3D:
	var p: = AudioStreamPlayer3D.new()
	p.bus = MenuMusic.sfx_bus()
	p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
	p.max_distance = 0.0
	p.max_db = 0.0
	p.attenuation_filter_cutoff_hz = GUN_FILTER_OFF
	p.attenuation_filter_db = 0.0
	p.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
	p.panning_strength = 1.25
	return p




func summary() -> String:
	if not enabled:
		return "audio OFF (run tools/bake_audio.py)"
	var n: = 0
	for k in _bank:
		n += (_bank[k] as Array).size()
	return "audio %d voices / %d samples" % [_bank.size(), n]






func _exit_tree() -> void :
	if vehicles != null:
		vehicles.stop()
	if helis != null:
		helis.stop()
	for p in _gp:
		p.stop()
	for p in _players:
		p.stop()
	for p in _beds:
		p.stop()





func stop_all() -> void :
	if gunfire != null:
		gunfire.clear()
	if vehicles != null:
		vehicles.clear()
	if helis != null:
		helis.clear()
	_later.clear()
	for i in _gp.size():
		_ggen[i] += 1
		if _gp[i].playing:
			_give(i, 0.22)
	for i in _players.size():
		var p: = _players[i]
		_kill_tween(i)
		_gen[i] += 1
		_free_at[i] = -1.0
		_ends_at[i] = -1.0
		_pri[i] = -1
		if not p.playing:
			continue
		var tw: = create_tween()
		_tw[i] = tw
		tw.tween_property(p, "volume_db", FADE_FLOOR, 0.22)
		tw.tween_callback(p.stop)



	for i in _beds.size():
		if _bed_live[i] == 1:
			bed_stop(i)
