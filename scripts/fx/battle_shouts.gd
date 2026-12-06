class_name BattleShouts
extends Node






























































































const BANK: = "res://Assets/Audio/shouts/bank.json"
const DIR: = "res://Assets/Audio/shouts/"


const ZOOM_MIN: = 8.0


const NEAR_M: = 25.0


const FADE_FROM_M: = 100.0
const FADE_TO_M: = 160.0

const MIN_D: = 16.0

const CULL_M: = 230.0



const TALK_RING_K: = 2.2
const TALK_RING_M: = 10.0




const VOICE_DB: = 8.0

const MAX_DB: = 18.0
const VOICES: = 4
const START_GAP: = 0.12


const PREVIEW_EVERY: = 0.7
const PREVIEW_LINES: = ["BS001", "BS002", "BS011", "BS010", "BS012", "BS014"]
const STEAL_FADE: = 0.06


const FOLLOW: = 25.0

const TAIL_GRACE: = 0.12

const CHAIN_GAP: = 0.07
const C_AIR: = 343.0
const OCCLUDE_EVERY: = 0.25


const WIND_DB: = 3.0
const WIND_FULL_M: = 100.0

const REST: = 2.2


const PRI: = {"BS006": 4, "BS011": 4, "BS005": 4, "BS001": 3, "BS002": 3, "BS003": 3, "BS004": 3, 
	"BS007": 3, "BS008": 3, "BS009": 3, "BS010": 3, "BS012": 3, "BS016": 3, "BS013": 2, "BS014": 2, 
	"BS015": 2, 


	"BS048": 4, "BS049": 4, "BS056": 4, "BS026": 3, "BS027": 3, "BS028": 3, "BS033": 3, "BS034": 3, 
	"BS036": 3, "BS037": 3, "BS042": 3, "BS045": 3, "BS046": 3, "BS047": 3, "BS050": 3, "BS051": 3, 
	"BS052": 3, "BS053": 3, "BS054": 3, "BS055": 3}


const VOICED: = {&"contact": true, &"contact_close": true, &"contact_more": true, &"contact_where": true, 
	&"contact_ack": true, &"bumped": true, &"who": true, &"who_reply": true, &"fix": true, 
	&"assault_base": true, &"ap_lift": true, &"ap_cease": true, 


	&"moving": true, &"moving_reply": true, &"cover_reply": true, &"set": true, &"team_moving": true, 
	&"team_set": true, &"in_position": true, &"base_cover": true, &"ap_rush": true, &"ap_moving": true, 
	&"ap_set": true, &"c_ack": true, &"c_propose_alone": true, &"c_propose_self": true, &"sq_lead": true, 
	&"regroup": true, &"assault": true, &"ap_plan_rush": true, &"ap_back": true, &"sq_firm": true, 
	&"sq_spread": true, &"ap_online": true, &"ap_taken": true, &"sq_mount": true, &"sq_dismount": true, 
	&"ap_fire": true, &"fix_ack": true, &"rope_cover": true, &"ap_plan_support": true, &"reload": true, 
	&"ap_frag": true, &"dive_nade": true, &"ap_smoke": true, &"ap_rocket": true, &"sniper": true, 
	&"cease": true}




const ONLY: = {&"fix": ["BS010", "BS011", "BS029", "BS025", "BS036"], &"who_reply": ["BS011"], 
	&"assault_base": ["BS016"], &"ap_lift": ["BS016", "BS037"], &"ap_cease": ["BS016"], 
	&"moving": ["BS017", "BS018"], &"moving_reply": ["BS019", "BS020"], &"cover_reply": ["BS019"], 
	&"set": ["BS021"], &"team_moving": ["BS017", "BS025"], &"team_set": ["BS021"], &"in_position": ["BS021"], 
	&"base_cover": ["BS034"], &"ap_rush": ["BS022", "BS018", "BS017"], &"ap_moving": ["BS017"], 
	&"ap_set": ["BS021"], &"c_ack": ["BS017", "BS023", "BS024", "BS025"], &"c_propose_alone": ["BS018"], 
	&"c_propose_self": ["BS025"], &"sq_lead": ["BS025"], &"regroup": ["BS025"], 
	&"assault": ["BS033", "BS026", "BS037"], &"ap_plan_rush": ["BS033"], &"ap_back": ["BS027"], 
	&"sq_firm": ["BS029", "BS021"], &"sq_spread": ["BS030"], &"ap_online": ["BS030"], &"ap_taken": ["BS030"], 
	&"sq_mount": ["BS031"], &"sq_dismount": ["BS032", "BS030"], &"ap_fire": ["BS034"], &"fix_ack": ["BS034"], 
	&"rope_cover": ["BS019", "BS034", "BS035"], &"ap_plan_support": ["BS035"], &"reload": ["BS039", "BS040"], 
	&"ap_frag": ["BS047"], &"dive_nade": ["BS048", "BS049"], &"ap_smoke": ["BS051"], 
	&"ap_rocket": ["BS053", "BS054"], &"sniper": ["BS056", "BS003", "BS004", "BS005", "BS011"], 
	&"cease": ["BS038"]}





const OWN: = {&"grenade": ["BS047", "BS055"], &"smoke": ["BS051", "BS052"], &"rpg": ["BS053", "BS054"], 
	&"dry": ["BS042", "BS043"], &"lastmag": ["BS041"], &"withdraw": ["BS027", "BS028", "BS033"], 
	&"drop": ["BS044"], &"jam": ["BS045", "BS046"], &"throwback": ["BS050"]}

const WHOLE: = {"GO! GO! GO!": "GO GO GO!", "GO, GO, GO": "GO GO GO", "PUSH! PUSH!": "PUSH PUSH!", 
	"BACK! BACK!": "BACK BACK!", "GRENADE! GET DOWN!": "GRENADE, GET DOWN!", 
	"SMOKE! GO WHEN IT'S UP!": "SMOKE, GO WHEN IT'S UP!"}


const STYLES: = ["PROTOTYPE", "DESERT", "GRASS", "SNOW"]


const PLACE_WET: = ["farm", "farm", "forest", "farm", "farm"]
const PLACE_WET_DB: = [-4.0, -2.5, 0.0, 0.5, 0.0]
const PLACE_GROUND: = ["", "", "forest", "dirt", ""]

const MOUTH_BELOW_EYE: = 0.08

static var enabled: = not UserArgs.args.has("--noshouts")

var game: Node = null
var wet_on: = true
var flat: = false
var radio_too: = false
var log_lines: = false
var near_m: = NEAR_M
var fade_from: = FADE_FROM_M
var fade_to: = FADE_TO_M
var started: = 0
var talked: = 0
var heard_lines: = 0
var own_said: = 0
var own_heard: = 0
var dropped: = 0
var _why: = {}

var last_said: = ""
var last_said_t: = - INF
var last_line: = ""

var _bank: = {}
var _eq: = {}
var _d_ref: = 25.0
var _wet_law: = 10.0
var _voices_of: = {}
var _by_line: = {}
var _streams: = {}
var _requested: = {}
var _warm_done: = ""

var _pv_dry: AudioStreamPlayer = null
var _pv_wet: AudioStreamPlayer = null
var _pv_at: = - INF
var _pv_n: = 0
var _pv_gen: = 0
var previews: = 0

var _dry: Array[AudioStreamPlayer3D] = []
var _wet: Array[AudioStreamPlayer] = []


var _eq_dry: Array = []
var _eq_wet: Array[AudioEffectEQ10] = []
var _who: Array = []
var _at: Array[Vector3] = []
var _mouth: = PackedFloat32Array()
var _face: Array[Vector3] = []
var _pri: = PackedInt32Array()
var _ends: = PackedFloat64Array()
var _said_end: = PackedFloat64Array()
var _stop_dry: = PackedFloat64Array()
var _line: Array[String] = []
var _occ: Array[String] = []
var _occ_at: = PackedFloat64Array()
var _phase: = PackedFloat32Array()
var _pl: Array = []
var _pl_key: Array = []
var _gen: = PackedInt32Array()
var _fresh: = PackedByteArray()
var _g_dry: Array = []
var _g_wet: Array = []
var _v_dry: = PackedFloat32Array()
var _v_wet: = PackedFloat32Array()
var _tw: Array = []

var _queue: Array = []
var _last_start: = - INF
var _last_line_at: = {}
var _last_take: = {}
var _deals: = {}
var _t: = 0.0


var _pivot: = Vector3.ZERO
var _back: = Vector3(0, 0, 1)
var _zoom: = 33.0
var _listener: = Vector3.ZERO
var _lback: = NEAR_M
var _style: = 2
var _gone: = true


const _EQ_REST: = preload("res://scripts/fx/shout_eq_rest.gd")
var _eq_rest = null


func _init(in_game: Node = null) -> void :
	game = in_game
	name = "BattleShouts"


func _ready() -> void :
	var args: = UserArgs.args
	wet_on = not args.has("--noshoutwet")
	flat = args.has("--shoutsflat")
	radio_too = args.has("--shoutsradio")
	log_lines = args.has("--shoutlog")
	for a in args:
		if a.begins_with("--shoutnear="):
			near_m = clampf(float(a.get_slice("=", 1)), 5.0, 120.0)
		elif a.begins_with("--shoutfade="):
			var p: = a.get_slice("=", 1).split(",")
			if p.size() == 2:
				fade_from = float(p[0])
				fade_to = maxf(float(p[1]), fade_from + 1.0)
	if not enabled:
		return
	if not _load():
		enabled = false
		return
	var parent: = _ensure_bus(SoundLevels.SHOUTS_BUS, MenuMusic.sfx_bus())

	SoundLevels.set_shouts(SoundLevels.shouts)

	_eq_rest = _EQ_REST.new(_dry, _wet)
	add_child(_eq_rest)
	for i in VOICES:
		var bd: = _ensure_bus(StringName("ShoutDry%d" % i), parent)
		var bw: = _ensure_bus(StringName("ShoutWet%d" % i), parent)
		_eq_dry.append(_eqs_on(bd, 6))
		_eq_wet.append(_eqs_on(bw, 1)[0])
		var d: = AudioStreamPlayer3D.new()
		d.bus = bd
		d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		d.max_distance = 0.0
		d.max_db = MAX_DB
		d.attenuation_filter_cutoff_hz = 20500.0
		d.attenuation_filter_db = 0.0
		d.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
		d.panning_strength = 1.0
		add_child(d)
		_dry.append(d)
		var w: = AudioStreamPlayer.new()
		w.bus = bw
		add_child(w)
		_wet.append(w)
		_who.append(null)
		_at.append(Vector3.ZERO)
		_mouth.append(1.55)
		_face.append(Vector3.FORWARD)
		_pri.append(-1)
		_ends.append(-1.0)
		_said_end.append(-1.0)
		_stop_dry.append(-1.0)
		_line.append("")
		_occ.append("none")
		_occ_at.append( - INF)
		_phase.append(float(i) * 2.1)
		_pl.append([])
		_pl_key.append([])
		_gen.append(0)
		_fresh.append(1)
		var gd: = PackedFloat32Array()
		gd.resize(30)
		var gw: = PackedFloat32Array()
		gw.resize(10)
		_g_dry.append(gd)
		_g_wet.append(gw)
		_v_dry.append(-80.0)
		_v_wet.append(-80.0)
		_tw.append(null)


	_pv_dry = AudioStreamPlayer.new()
	_pv_wet = AudioStreamPlayer.new()
	for p: AudioStreamPlayer in [_pv_dry, _pv_wet]:
		p.bus = parent
		p.process_mode = Node.PROCESS_MODE_ALWAYS
		add_child(p)


func _load() -> bool:
	if not FileAccess.file_exists(BANK):
		push_warning("BattleShouts: no bank at %s -- run tools/bake_shouts.py bake" % BANK)
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(BANK))
	if not (data is Dictionary):
		return false
	_bank = data
	_eq = data.get("eq", {})
	_d_ref = float(data.get("d_ref", 25.0))
	_wet_law = float(data.get("wet_law", 10.0))
	var vs: Dictionary = data.get("voices", {})
	for v in vs:
		var side: = String((vs[v] as Dictionary).get("side", ""))
		if not _voices_of.has(side):
			_voices_of[side] = []
		_voices_of[side].append(String(v))
		var by: = {}
		var takes: Array = (vs[v] as Dictionary).get("takes", [])
		for i in takes.size():
			var ln: = String((takes[i] as Dictionary).get("line", ""))
			if not by.has(ln):
				by[ln] = []
			by[ln].append(i)
		_by_line[String(v)] = by
	return not _voices_of.is_empty() and not _eq.is_empty()




func _stream(voice: String, layer: String) -> AudioStream:
	var files: Dictionary = ((_bank["voices"] as Dictionary)[voice] as Dictionary).get("files", {})
	if not files.has(layer):
		return null
	var path: = DIR + String(files[layer])
	var s: AudioStream = _streams.get(path)
	if s != null:
		return s
	if not _requested.has(path):
		if ResourceLoader.exists(path):
			ResourceLoader.load_threaded_request(path, "AudioStream")
			_requested[path] = true
		return null
	var st: = ResourceLoader.load_threaded_get_status(path)
	if st == ResourceLoader.THREAD_LOAD_LOADED:
		s = ResourceLoader.load_threaded_get(path) as AudioStream
		_streams[path] = s
		return s
	return null



func _stream_now(voice: String, layer: String) -> AudioStream:
	var s: = _stream(voice, layer)
	if s != null:
		return s
	var files: Dictionary = ((_bank["voices"] as Dictionary)[voice] as Dictionary).get("files", {})
	if not files.has(layer):
		return null
	var path: = DIR + String(files[layer])
	if _requested.has(path):
		s = ResourceLoader.load_threaded_get(path) as AudioStream
	elif ResourceLoader.exists(path):
		s = load(path) as AudioStream
	if s != null:
		_streams[path] = s
	return s





func preview() -> void :
	if not enabled or _pv_dry == null or (_voices_of.get("BLUE", []) as Array).is_empty():
		return
	var now: = Time.get_ticks_msec()
	if float(now) - _pv_at < PREVIEW_EVERY * 1000.0:
		return
	_pv_at = float(now)
	var voice: = String(_voices_of["BLUE"][0])
	var line: = String(PREVIEW_LINES[_pv_n % PREVIEW_LINES.size()])
	var takes: Array = (_by_line.get(voice, {}) as Dictionary).get(line, [])
	if takes.is_empty():
		return
	var take: = int(takes[(_pv_n / PREVIEW_LINES.size()) % takes.size()])
	_pv_n += 1
	var variant: = "snow" if _style == MatchConfig.Style.SNOW else "grass"
	var dry: = _stream_now(voice, "dry_" + variant)
	var wet: = _stream_now(voice, "wet_farm_" + variant)
	if dry == null:
		return
	var tk: Dictionary = ((_bank["voices"][voice] as Dictionary)["takes"] as Array)[take]
	_pv_gen += 1
	var gen: = _pv_gen
	_pv_dry.stream = dry
	_pv_dry.volume_db = VOICE_DB
	_pv_dry.play(float(tk["at"]))
	previews += 1
	if wet != null and wet_on:
		_pv_wet.stream = wet
		_pv_wet.volume_db = VOICE_DB + float(PLACE_WET_DB[3])
		_pv_wet.play(float(tk["at"]))

	get_tree().create_timer(float(tk["ring"]), true).timeout.connect(_preview_end.bind(gen))


func _preview_end(gen: int) -> void :
	if _pv_gen == gen:
		_pv_dry.stop()
		_pv_wet.stop()



func _warm() -> void :
	var variant: = "snow" if _style == MatchConfig.Style.SNOW else "grass"
	if _warm_done == variant:
		return
	var all_in: = true
	for side in _voices_of:
		for v in _voices_of[side]:
			if _stream(v, "dry_" + variant) == null:
				all_in = false
			for place in ["farm", "forest"]:
				if _stream(v, "wet_%s_%s" % [place, variant]) == null:
					all_in = false
	if all_in:
		_warm_done = variant


static func _ensure_bus(bus_name: StringName, send: StringName) -> StringName:
	if AudioServer.get_bus_index(bus_name) < 0:
		var i: = AudioServer.bus_count
		SoundLevels.new_bus(i, bus_name, send)
	return bus_name



static func _eqs_on(bus_name: StringName, n: int) -> Array[AudioEffectEQ10]:
	var bi: = AudioServer.get_bus_index(bus_name)
	var out: Array[AudioEffectEQ10] = []
	for k in AudioServer.get_bus_effect_count(bi):
		var e: = AudioServer.get_bus_effect(bi, k)
		if e is AudioEffectEQ10:
			out.append(e as AudioEffectEQ10)
	while out.size() < n:
		var eq: = AudioEffectEQ10.new()
		AudioServer.add_bus_effect(bi, eq)
		out.append(eq)
	return out






static func listener_back(zoom: float, near: = NEAR_M) -> float:
	return near * maxf(zoom, ZOOM_MIN) / ZOOM_MIN



static func fade_db(back: float, from: = FADE_FROM_M, to: = FADE_TO_M) -> float:
	if back <= from:
		return 0.0
	if back >= to:
		return -120.0
	var u: = (back - from) / (to - from)
	return linear_to_db(maxf(0.5 + 0.5 * cos(PI * u), 1e-06))


func _view() -> void :
	var pivot = game.get("_cam_pivot") if game != null else null
	if pivot == null or not is_instance_valid(pivot):
		_gone = true
		return
	_pivot = (pivot as Node3D).global_position
	var b: Vector3 = (pivot as Node3D).global_transform.basis.z
	b.y = 0.0
	_back = b.normalized() if b.length_squared() > 0.0001 else Vector3(0, 0, 1)
	_zoom = float(game.call("camera_zoom"))
	_lback = listener_back(_zoom, near_m)
	_gone = _lback >= fade_to
	_listener = Vector3(_pivot.x, 0.0, _pivot.z) + _back * _lback
	var arena = game.get("arena")
	if arena != null and is_instance_valid(arena):
		var st: = int(arena.style)
		if st != _style:
			_style = st
			_pl_key.fill([])




func _process(delta: float) -> void :
	_t += delta
	if not enabled or game == null:
		return
	_view()
	if not _gone:
		_warm()
	_pump()
	for i in VOICES:
		if _t < _ends[i]:
			if _stop_dry[i] > 0.0 and _t >= _stop_dry[i]:
				_dry[i].stop()
				_stop_dry[i] = -1.0
			_place(i, delta)
		elif _who[i] != null or _dry[i].playing or _wet[i].playing:
			_dry[i].stop()
			_wet[i].stop()
			_who[i] = null
			_pri[i] = -1



func _pump() -> void :
	if _queue.is_empty():
		return
	var i: = 0
	while i < _queue.size():
		var q: Array = _queue[i]
		if _t < float(q[0]):
			i += 1
			continue
		_queue.remove_at(i)
		if _t - _last_start < START_GAP:
			if _t - float(q[4]) < 0.45:
				_queue.append([_last_start + START_GAP, q[1], q[2], q[3], q[4], q[5]])
			else:
				_drop(&"gap")
			continue
		_start(q[1], String(q[2]), int(q[3]), String(q[5]))


func _drop(why: StringName) -> void :
	dropped += 1
	_why[why] = int(_why.get(why, 0)) + 1







static func lines_for(bank: StringName, text: String) -> PackedStringArray:
	if not VOICED.has(bank):
		return PackedStringArray()
	return _read(text, ONLY.get(bank, []))




static func own_lines_for(id: StringName, text: String) -> PackedStringArray:
	if not OWN.has(id):
		return PackedStringArray()
	return _read(text, OWN[id])


static func _read(text: String, only: Array) -> PackedStringArray:
	var out: = PackedStringArray()
	var phrases: = _phrases(text.to_upper())
	for i in mini(phrases.size(), 4):
		var id: = phrase_line(phrases[i])
		if id != "" and not only.is_empty() and not only.has(id):
			id = ""
		if id == "":
			if out.is_empty() and i >= 1:
				break
			continue
		if not out.has(id):
			out.append(id)
		if out.size() >= 2:
			break
	return out


static func _phrases(up: String) -> PackedStringArray:
	for k in WHOLE:
		up = up.replace(k, WHOLE[k])
	var out: = PackedStringArray()
	var cur: = ""
	for ch in up:
		if ch == "!" or ch == "?" or ch == ".":
			var s: = cur.strip_edges()
			if s != "":
				out.append(s)
			cur = ""
		else:
			cur += ch
	var last: = cur.strip_edges()
	if last != "":
		out.append(last)
	return out



static func phrase_line(ph: String) -> String:
	var more: = _phrase_more(ph)
	if more != "":
		return more
	if ph.begins_with("CHECK FIRE") or ph.begins_with("CHECK YOUR FIRE") or ph == "BLUE ON BLUE":
		return "BS016"
	if ph.begins_with("WHO'S SHOOTING") or ph.begins_with("WHO IS SHOOTING"):
		return "BS014"
	if ph.begins_with("IS THAT US"):
		return "BS015"
	if ph.begins_with("WHERE'S THAT COMING FROM") or ph.begins_with("WHERE'S IT COMING FROM")\
	or ph == "WHERE" or ph == "WHERE, WHERE":
		return "BS013"
	if ph.contains("TAKING FIRE"):
		return "BS012"
	if ph.contains("RETURN FIRE"):
		return "BS010"
	if ph.begins_with("GET DOWN") or ph.begins_with("EVERYBODY DOWN"):
		return "BS011"
	if ph.contains("RIGHT THERE") or ph.contains("RIGHT HERE") or ph.contains("ON TOP OF US")\
	or ph.contains("RIGHT IN FRONT") or ph == "THEY'RE HERE" or ph == "ON US":
		return "BS006"
	if ph.contains("ON THE ROOF"):
		return "BS009"
	if ph.contains("WINDOW") or ph.contains("UPSTAIRS"):
		return "BS008"
	if ph.contains("TREE LINE"):
		return "BS007"


	var called: = ph.begins_with("CONTACT") or ph.begins_with("ENEMY") or ph.begins_with("MOVEMENT")\
	or ph.begins_with("ANOTHER ONE") or ph.begins_with("THERE'S MORE") or ph.begins_with("NEW CONTACT")\
	or ph.begins_with("SECOND CONTACT") or ph.begins_with("EYES ON")
	var dir: = _bearing(ph)
	var bare: = ph in ["FRONT", "FRONT LEFT", "FRONT RIGHT", "LEFT", "RIGHT", "REAR", "REAR LEFT", "REAR RIGHT"]
	var tail: = false
	for w in [", FRONT", ", LEFT", ", RIGHT", ", REAR"]:
		if ph.contains(w):
			tail = true
	if not (called or bare or tail):
		return ""
	match dir:
		"REAR":
			return "BS005"
		"LEFT":
			return "BS003"
		"RIGHT":
			return "BS004"
		"FRONT":
			return "BS002"
	if ph.begins_with("CONTACT") or ph.begins_with("ENEMY") or ph.begins_with("NEW CONTACT")\
	or ph.begins_with("SECOND CONTACT") or ph.begins_with("EYES ON"):
		return "BS001"
	return ""







static func _phrase_more(ph: String) -> String:
	match ph:
		"MOVING":
			return "BS017"
		"COVER ME":
			return "BS018"
		"COVERING", "COVERING YOU":
			return "BS019"
		"GO, I'VE GOT YOU":
			return "BS020"
		"SET":
			return "BS021"
		"BOUNDING":
			return "BS022"
		"FLANKING LEFT":
			return "BS023"
		"FLANKING RIGHT":
			return "BS024"
		"ON ME":
			return "BS025"
		"PUSH PUSH":
			return "BS026"
		"BACK BACK":
			return "BS028"
		"HOLD HERE":
			return "BS029"
		"MOUNT UP":
			return "BS031"
		"DISMOUNT":
			return "BS032"
		"GO GO GO":
			return "BS033"
		"SUPPRESSING":
			return "BS034"
		"KEEP THEIR HEADS DOWN":
			return "BS035"
		"PUT ROUNDS ON HIM":
			return "BS036"
		"SHIFT FIRE":
			return "BS037"
		"CEASE FIRE":
			return "BS038"
		"RELOADING":
			return "BS039"
		"LAST MAG":
			return "BS041"
		"I'M OUT":
			return "BS042"
		"AMMO HERE":
			return "BS044"
		"STOPPAGE":
			return "BS045"
		"IT'S JAMMED":
			return "BS046"
		"FRAG OUT":
			return "BS047"
		"GRENADE":
			return "BS048"
		"GRENADE, GET DOWN":
			return "BS049"
		"THROWING IT BACK":
			return "BS050"
		"SMOKE OUT", "SMOKE'S OUT":
			return "BS051"
		"SMOKE, GO WHEN IT'S UP":
			return "BS052"
		"BACKBLAST CLEAR":
			return "BS053"
		"ROCKET":
			return "BS054"
		"FIRE IN THE HOLE":
			return "BS055"
		"SNIPER":
			return "BS056"


	if ph.ends_with(" MOVING") or ph.ends_with(", MOVING"):
		return "BS017"
	if ph.ends_with(" SET"):
		return "BS021"
	if ph.ends_with(" ON ME") or ph.ends_with(", ON ME"):
		return "BS025"
	if ph.begins_with("FALL BACK"):
		return "BS027"
	if ph.begins_with("SPREAD OUT"):
		return "BS030"
	if ph.contains("RELOADING"):
		return "BS039"
	if ph.begins_with("CHANGING MAG"):
		return "BS040"
	if ph.begins_with("ANYONE GOT A MAG"):
		return "BS043"
	if ph.begins_with("SNIPER,"):
		return "BS056"
	return ""




static func _bearing(ph: String) -> String:
	if ph.contains("REAR"):
		return "REAR"
	if ph.contains("LEFT"):
		return "LEFT"
	if ph.contains("RIGHT"):
		return "RIGHT"
	if ph.contains("FRONT"):
		return "FRONT"
	return ""




func talk(who, bank: StringName, text: String) -> bool:
	if not enabled or _gone or who == null or not is_instance_valid(who) or not (who is Soldier):
		return false
	return _ask(who, lines_for(bank, text), 0.0, false) and not radio_too




func said(who, id: StringName, text: String, delay: = 0.0) -> bool:
	if not enabled or _gone or who == null or not is_instance_valid(who) or not (who is Soldier):
		return false
	return _ask(who, own_lines_for(id, text), delay, true)



func listening() -> bool:
	return enabled and not _gone





func _ask(who, ids: PackedStringArray, delay: float, own: bool) -> bool:
	if ids.is_empty():
		return false
	var voice: = _voice_of(who)
	if voice == "":
		return false
	var by: Dictionary = _by_line.get(voice, {})
	if not by.has(ids[0]):
		return false
	if own:
		own_said += 1
	else:
		talked += 1
	var at: Vector3 = (who as Node3D).global_position
	if Vector2(at.x - _pivot.x, at.z - _pivot.z).length() > TALK_RING_K * _zoom + TALK_RING_M:
		return false
	if not _audible(who):
		return false


	var d: = _dist_to(at)
	var due: = _t + maxf(delay, 0.0)
	var arrive: = due + d / C_AIR
	if arrive - float(_last_line_at.get(ids[0], - INF)) < REST:
		_drop(&"rest")
		return false
	var pri: = int(PRI.get(ids[0], 2))
	for i in VOICES:
		if _who[i] == who and arrive < _said_end[i] and pri <= _pri[i]:
			_drop(&"man")
			return false

	var then: = ids[1] if ids.size() > 1 and by.has(ids[1]) else ""
	_queue.append([arrive, who, ids[0], pri, due, then])
	if own:
		own_heard += 1
	else:
		heard_lines += 1
	return true



func _voice_of(who) -> String:
	var side: = ""
	match _faction(who):
		Faction.Kind.BLUE:
			side = "BLUE"
		Faction.Kind.RED:
			side = "RED"
	var vs: Array = _voices_of.get(side, [])
	if vs.is_empty():
		return ""
	return String(vs[Interrogation.mix(Interrogation.seed_of(game, who), 404, 3) % vs.size()])


func _faction(who) -> int:
	if game != null and game.has_method("faction_of"):
		return int(game.faction_of(int(who.team)))
	return Faction.of(Faction.DEFAULT, int(who.team))


func _audible(who) -> bool:
	if who == null or not is_instance_valid(who) or who.retired or who.dead:
		return false
	if who.carrier != null:
		return false
	if bool(who.below) != TunnelSound.view_below:
		return false
	if not (who as Node3D).is_visible_in_tree():
		return false
	return _dist_to((who as Node3D).global_position) < CULL_M


func _dist_to(p: Vector3) -> float:
	return maxf(MIN_D, Vector2(p.x - _listener.x, p.z - _listener.z).length())


func _start(who, line: String, pri: int, then: String) -> void :
	if _gone or not _audible(who):
		_drop(&"gone")
		return
	if _t - float(_last_line_at.get(line, - INF)) < REST:
		_drop(&"rest")
		return

	var slot: = -1
	for i in VOICES:
		if _who[i] == who and _t < _said_end[i]:
			if pri <= _pri[i]:
				_drop(&"man")
				return
			slot = i
	if slot < 0:
		slot = _claim(pri)
	if slot < 0:
		_drop(&"pool")
		return
	var voice: = _voice_of(who)
	var take: = _deal(who, voice, line)
	if take < 0:
		_drop(&"take")
		return
	var variant: = "snow" if _style == MatchConfig.Style.SNOW else "grass"
	var p: = (who as Node3D).global_position
	var place: = _place_of(p)
	var wet_place: String = PLACE_WET[place] if place >= 0 and place < PLACE_WET.size() else "farm"
	var dry: = _stream(voice, "dry_" + variant)
	var wet: = _stream(voice, "wet_%s_%s" % [wet_place, variant])
	if dry == null:
		_drop(&"loading")
		return
	var tk: Dictionary = ((_bank["voices"][voice] as Dictionary)["takes"] as Array)[take]
	var from: = float(tk["at"])
	var said: = float(tk["len"])
	var ring: = float(tk["ring"])
	_last_line_at[line] = _t
	_last_start = _t
	_gen[slot] += 1
	var gen: = _gen[slot]
	_who[slot] = who
	_pri[slot] = pri
	_line[slot] = line
	_occ_at[slot] = - INF
	_pl[slot] = []
	var seed: = Interrogation.seed_of(game, who)
	_phase[slot] = float(Interrogation.mix(seed, 303, started) % 6283) / 1000.0
	_said_end[slot] = _t + STEAL_FADE + said
	_stop_dry[slot] = _t + STEAL_FADE + said + 0.22
	_ends[slot] = _t + STEAL_FADE + (ring if wet_on and not flat and wet != null else said + 0.22)
	_remember(slot, who)
	started += 1
	last_line = line
	var words: = String(tk.get("heard", ""))
	last_said = "%s   (%s take %d, %s, %.0f m)" % [words, line, int(tk.get("take", 0)), voice, _dist(slot)]
	last_said_t = _t
	if log_lines:
		print("[shouts] %s take %d \"%s\" by %s at %.0f m (listener %.0f m, zoom %.1f) %s" % [line, 
			int(tk.get("take", 0)), words, str(who.name), _dist(slot), _lback, _zoom, wet_place])

	if then != "":
		_queue.append([_t + STEAL_FADE + said + CHAIN_GAP, who, then, pri, _t + STEAL_FADE + said, ""])
	var tw = _tw[slot]
	if tw != null and (tw as Tween).is_valid():
		(tw as Tween).kill()
	if _dry[slot].playing or _wet[slot].playing:
		var t: = create_tween().set_parallel(true)
		_tw[slot] = t
		t.tween_property(_dry[slot], "volume_db", -60.0, STEAL_FADE)
		t.tween_property(_wet[slot], "volume_db", -60.0, STEAL_FADE)
		t.chain().tween_callback(_arm.bind(slot, gen, dry, wet, from))
	else:
		_arm(slot, gen, dry, wet, from)


func _arm(slot: int, gen: int, dry: AudioStream, wet: AudioStream, from: float) -> void :
	if _gen[slot] != gen:
		return
	_tw[slot] = null
	_fresh[slot] = 1
	_place(slot, 0.0)

	if _eq_rest != null:
		_eq_rest.wake(slot, _said_end[slot] - _t)
	var d: = _dry[slot]
	d.stream = dry
	d.play(from)
	var w: = _wet[slot]
	if wet_on and not flat and wet != null:
		w.stream = wet
		w.play(from)
	else:
		w.stop()




func _claim(pri: int) -> int:
	var tail: = -1
	var worst: = -1
	var worst_pri: = pri
	for i in VOICES:
		if _t >= _ends[i]:
			return i
		if _t >= _said_end[i] + TAIL_GRACE:
			if tail < 0 or _said_end[i] < _said_end[tail]:
				tail = i
			continue
		if _pri[i] < worst_pri:
			worst_pri = _pri[i]
			worst = i
	return tail if tail >= 0 else worst




func _deal(who, voice: String, line: String) -> int:
	var takes: Array = (_by_line.get(voice, {}) as Dictionary).get(line, [])
	var n: = takes.size()
	if n == 0:
		return -1
	var seed: = Interrogation.seed_of(game, who)
	var key: = "%d|%s" % [seed, line]
	var d: Array = _deals.get(key, [0, -1])
	var k: = Interrogation.mix(seed, hash(line), int(d[0])) % n
	var lk: = voice + "|" + line
	var avoid: = [int(d[1]), int(_last_take.get(lk, -1))]
	var tries: = 0
	while n > 1 and avoid.has(int(takes[k])) and tries < n:
		k = (k + 1) % n
		tries += 1
	_deals[key] = [int(d[0]) + 1, int(takes[k])]
	_last_take[lk] = int(takes[k])
	return int(takes[k])


func _remember(slot: int, who) -> void :
	var s: = who as Soldier
	_at[slot] = s.global_position
	_mouth[slot] = clampf(s.eye_height() - MOUTH_BELOW_EYE, 0.3, 1.55)
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	_face[slot] = f.normalized() if f.length_squared() > 0.0001 else Vector3.FORWARD


func _dist(slot: int) -> float:
	return _dist_to(_at[slot])





func _place(slot: int, delta: float) -> void :
	var who = _who[slot]
	if who != null and is_instance_valid(who) and not who.retired:
		_remember(slot, who)
	var p: = _at[slot]
	var to: = Vector2(p.x - _listener.x, p.z - _listener.z)
	var d: = maxf(MIN_D, to.length())
	var fade: = fade_db(_lback, fade_from, fade_to)
	var dry_eq: = PackedFloat32Array()
	dry_eq.resize(30)
	var wet_eq: = PackedFloat32Array()
	wet_eq.resize(10)
	var dry_db: = VOICE_DB
	var wet_db: = VOICE_DB
	if not flat:
		if _t - _occ_at[slot] >= OCCLUDE_EVERY:
			_occ_at[slot] = _t
			_occ[slot] = _occlusion(who, p)
		var to_l: = Vector3(_listener.x - p.x, 0.0, _listener.z - p.z)
		var cosphi: = _face[slot].dot(to_l.normalized()) if to_l.length_squared() > 0.01 else 1.0
		var ground: = _ground_name(p)
		var style: String = STYLES[clampi(_style, 0, STYLES.size() - 1)]
		var key: Array = _pl_key[slot]
		var pl: Array = _pl[slot]
		if pl.is_empty() or key.is_empty() or absf(d - float(key[0])) > 0.005 * d\
		or absf(_mouth[slot] - float(key[1])) > 0.02 or absf(cosphi - float(key[2])) > 0.02\
		or ground != String(key[3]) or style != String(key[4]) or _occ[slot] != String(key[5]):
			pl = placement(d, _mouth[slot], cosphi, ground, style, _occ[slot])
			_pl[slot] = pl
			_pl_key[slot] = [d, _mouth[slot], cosphi, ground, style, _occ[slot]]
		dry_eq = pl[0]
		wet_eq = pl[1]
		dry_db += float(pl[2]) + fade
		wet_db += float(pl[3]) + fade + _place_wet_db(p)

		var depth: = WIND_DB * clampf(Weather.strength, 0.0, 1.0)\
		* clampf((d - 15.0) / (WIND_FULL_M - 15.0), 0.0, 1.0)
		var ph: = _phase[slot] + _t
		dry_db += depth * (0.6 * sin(ph * 2.31) + 0.4 * sin(ph * 5.73 + 1.3))
	else:
		dry_db += fade
		wet_db = -80.0
	var k: = 1.0 if _fresh[slot] == 1 else 1.0 - exp( - FOLLOW * delta)
	_fresh[slot] = 0
	var gd: PackedFloat32Array = _g_dry[slot]
	var gw: PackedFloat32Array = _g_wet[slot]
	var eqs: Array = _eq_dry[slot]
	var all_bands: = k >= 1.0
	for i in 30:
		var was: = gd[i]
		gd[i] = SoundKeeper.ok(lerpf(was, dry_eq[i], k), 0.0)
		if not all_bands and absf(gd[i] - was) < 0.01:
			continue
		var gv: = clampf(gd[i], -60.0, 24.0)

		var b: = (i / 10) * 2
		(eqs[b] as AudioEffectEQ10).set_band_gain_db(i % 10, gv)
		(eqs[b + 1] as AudioEffectEQ10).set_band_gain_db(i % 10, gv)
	for b in 10:
		var was: = gw[b]
		gw[b] = SoundKeeper.ok(lerpf(was, wet_eq[b], k), 0.0)
		if all_bands or absf(gw[b] - was) >= 0.01:
			_eq_wet[slot].set_band_gain_db(b, clampf(gw[b], -60.0, 24.0))
	_g_dry[slot] = gd
	_g_wet[slot] = gw
	_v_dry[slot] = SoundKeeper.ok(lerpf(_v_dry[slot], dry_db, k), -80.0)
	_v_wet[slot] = SoundKeeper.ok(lerpf(_v_wet[slot], wet_db, k), -80.0)
	var tw = _tw[slot]
	if tw == null or not (tw as Tween).is_valid():
		_dry[slot].volume_db = clampf(_v_dry[slot], -80.0, MAX_DB)
		_wet[slot].volume_db = clampf(_v_wet[slot], -80.0, MAX_DB)


	var dir: = Vector3(to.x, 0.0, to.y)
	if dir.length_squared() < 0.0001:
		dir = - _back
	_dry[slot].global_position = _pivot + Vector3(0.0, 1.6, 0.0) + dir.normalized() * 10.0
	if _gone and fade <= -100.0:
		_dry[slot].stop()
		_wet[slot].stop()
		_ends[slot] = -1.0






func law(d: float, mouth: float, cosphi: float, ground: String, style: String, occ: = "none") -> PackedFloat32Array:
	var lw: Dictionary = _eq["law"]
	var g: = _interp_h(lw["ground"], ground, mouth, d)
	var a: = _interp_d((lw["air"] as Dictionary).get(style, lw["air"]["GRASS"]), d)
	var phi: = rad_to_deg(acos(clampf(cosphi, -1.0, 1.0)))
	var bm: = _interp_phi((lw["beam"] as Dictionary).get(occ, lw["beam"]["none"]), phi)
	var out: = PackedFloat32Array()
	out.resize(10)
	for i in 10:
		out[i] = g[i] + a[i] + bm[i]
	return out




func placement(d: float, mouth: float, cosphi: float, ground: String, style: String, occ: = "none") -> Array:
	var eq: Dictionary = _eq["eq"]
	var st: = style if (eq["air"] as Dictionary).has(style) else "GRASS"
	var dry: = PackedFloat32Array()
	dry.append_array(_interp_h(eq["ground"], ground, mouth, d))
	dry.append_array(_interp_d(eq["air"][st], d))
	var phi: = rad_to_deg(acos(clampf(cosphi, -1.0, 1.0)))
	dry.append_array(_interp_phi((eq["beam"] as Dictionary).get(occ, eq["beam"]["none"]), phi))
	var wet: = _interp_d(eq["wet_air"][st], d)
	var lg: = log(d / _d_ref) / log(10.0)
	return [dry, wet, -20.0 * lg, - _wet_law * lg]




func _occlusion(who, p: Vector3) -> String:
	var arena = game.get("arena") if game != null else null
	if arena != null and is_instance_valid(arena) and arena.building_at(p) != null:
		if SoldierBrain.ROOF_REACH.block_under(game, p) != null:
			return "none"
		return "house"
	if who != null and is_instance_valid(who) and who.brain != null and is_instance_valid(who.brain)\
	and who.brain.in_trench():
		return "trench"
	return "none"



func _ground_name(p: Vector3) -> String:
	if _style == MatchConfig.Style.SNOW:
		return "snow"
	var place: = _place_of(p)
	var by_place: String = PLACE_GROUND[place] if place >= 0 and place < PLACE_GROUND.size() else ""
	if by_place != "":
		return by_place
	return "sand" if _style == MatchConfig.Style.DESERT else "grass"


func _place_of(p: Vector3) -> int:
	var audio = game.get("audio") if game != null else null
	if audio == null or not is_instance_valid(audio) or audio.gunfire == null:
		return -1
	return int(audio.gunfire._place_at(p))


func _place_wet_db(p: Vector3) -> float:
	var place: = _place_of(p)
	return PLACE_WET_DB[place] if place >= 0 and place < PLACE_WET_DB.size() else 0.0


func _interp_d(rows: Array, d: float) -> PackedFloat32Array:
	var dist: Array = _eq["dist"]
	var ld: = log(clampf(d, float(dist[0]), float(dist[dist.size() - 1])))
	var j: = 0
	while j < dist.size() - 2 and log(float(dist[j + 1])) < ld:
		j += 1
	var u: = clampf((ld - log(float(dist[j]))) / (log(float(dist[j + 1])) - log(float(dist[j]))), 0.0, 1.0)
	var a: Array = rows[j]
	var b: Array = rows[j + 1]
	var out: = PackedFloat32Array()
	out.resize(10)
	for k in 10:
		out[k] = lerpf(float(a[k]), float(b[k]), u)
	return out



func _interp_h(tables: Dictionary, ground: String, h: float, d: float) -> PackedFloat32Array:
	var by_h: Array = tables[ground] if tables.has(ground) else tables["grass"]
	var hs: Array = _eq["mouth"]
	var hi: = 0
	var hu: = 0.0
	if h >= float(hs[0]):
		hi = 0
		hu = 0.0
	elif h <= float(hs[hs.size() - 1]):
		hi = hs.size() - 2
		hu = 1.0
	else:
		while hi < hs.size() - 2 and h < float(hs[hi + 1]):
			hi += 1
		hu = (float(hs[hi]) - h) / (float(hs[hi]) - float(hs[hi + 1]))
	var top: = _interp_d(by_h[hi], d)
	var low: = _interp_d(by_h[hi + 1], d)
	for k in 10:
		top[k] = lerpf(top[k], low[k], hu)
	return top


func _interp_phi(rows: Array, phi: float) -> PackedFloat32Array:
	var phis: Array = _eq["phi"]
	var j: = clampi(int(phi / 15.0), 0, phis.size() - 2)
	var u: = clampf((phi - float(phis[j])) / (float(phis[j + 1]) - float(phis[j])), 0.0, 1.0)
	var a: Array = rows[j]
	var b: Array = rows[j + 1]
	var out: = PackedFloat32Array()
	out.resize(10)
	for k in 10:
		out[k] = lerpf(float(a[k]), float(b[k]), u)
	return out





func busy() -> int:
	var n: = 0
	for i in VOICES:
		if _t < _ends[i]:
			n += 1
	return n



func clear() -> void :
	_queue.clear()
	_deals.clear()
	_last_take.clear()
	_last_line_at.clear()
	for i in _dry.size():
		_gen[i] += 1
		_who[i] = null
		_ends[i] = -1.0
		_said_end[i] = -1.0
		_stop_dry[i] = -1.0
		_line[i] = ""
		_dry[i].stop()
		_wet[i].stop()




func _exit_tree() -> void :
	for i in _dry.size():
		_dry[i].stop()
		_wet[i].stop()
	if _pv_dry != null:
		_pv_dry.stop()
		_pv_wet.stop()
	for path in _requested:
		if not _streams.has(path):
			ResourceLoader.load_threaded_get(path)
	_requested.clear()
	_streams.clear()



func line() -> String:
	var why: Array = []
	for k in _why:
		why.append("%s %d" % [k, int(_why[k])])
	return "[shouts] started=%d talked=%d heard=%d dropped=%d {%s} busy=%d listener=%.0fm zoom=%.1f own=%d/%d" % [
		started, talked, heard_lines, dropped, ", ".join(why), busy(), _lback, _zoom, own_heard, own_said]
