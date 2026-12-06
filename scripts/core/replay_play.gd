class_name ReplayPlay
extends Node

























static var path: String = _arg("--replay=")



static var active: bool = path != "" and ReplayFile.ENABLED and not OS.has_feature("earlyaccess")
static var check_on: bool = UserArgs.args.has("--replaycheck")

static var check_csv: String = _arg("--replaycheckcsv=")
static var quit_on: bool = UserArgs.args.has("--replayquit")
static var tour_on: bool = UserArgs.args.has("--replaytour")
static var film_dir: String = _arg("--replayfilm=")
static var _built: = false
static var _me: ReplayPlay = null


static var running: = false
static var speed: = 1.0
static var paused: = false
static var _base_host: = 0
static var _base_ticks: = 0
static var _base_frame: = 0

const SPEEDS: Array[float] = [0.25, 0.5, 1.0, 2.0, 4.0, 8.0]









static var from_menu: = false


static var _put_back: = {}
const MENU_OFFER_S: = 0.15
const SCRATCH_SAVE: = "user://replays/watching/campaign.json"
const FILM_FPS: = 30.0
const FILM_JPEG_Q: = 0.92

const CHECK_MEDIAN_M: = 0.1
const CHECK_P95_M: = 0.5

const QUIT_AFTER_S: = 1.5

const OFFER_AFTER_S: = 1.0

const CHECK_SETTLE_US: = 3000000

var game: Game = null
var net: NetGame = null
var head: Dictionary = {}
var _recs: Array = []
var _i: = 0
var _live_i: = -1
var _offer_t: = -1.0
var _offered: = false
var _started: = false
var _done: = false
var _t0_host: = 0
var _t_end_host: = 0
var _quit_t: = -1.0
var fed: = 0
var fed_kinds: = {}
var _keys: Keys = null
var _film_n: = 0
var _f0: = 0

var _errs: = PackedFloat32Array()
var _late_ms: = PackedFloat32Array()

var _solo_file: = false
var _trace_q: Array = []

var _pauses: Array = []

var _map_differs: = false
var _csv_lines: PackedStringArray = []

var _skip_snaps_until: = 0
var _missing: = 0
var _extra: = 0
var _checks: = 0

var _tour_phase: = -1
var _tour_yaw: = 0.0
var _tour_hull: Vehicle = null
var _tour_man: Soldier = null
var _tour_at: = Vector3.ZERO
var _tour_cands: = {}
var _tour_pick_t: = 0.0

var _why: = ""

var _time_scale0: = 1.0
var _follow0: = false
var _ended: = false


static func _arg(prefix: String) -> String:
	for a in UserArgs.args:
		if a.begins_with(prefix):
			return a.substr(prefix.length())
	return ""



static func on_built() -> void :
	_built = true



static func dress(c: MatchConfig) -> void :
	c.fog = false
	c.rts_fog = false



static func clock_usec() -> int:
	if paused:
		return _base_host
	if film_dir != "":
		return _base_host + int(float(Engine.get_process_frames() - _base_frame) * 1000000.0 / FILM_FPS * speed)
	return _base_host + int(float(Time.get_ticks_usec() - _base_ticks) * speed)



static func banner() -> String:
	if _me == null or not running:
		return "REPLAY"
	var st: = state_words()
	return "REPLAY · %s%s" % [time_words(), (" · " + st) if st != "" else ""]



static func time_words() -> String:
	if _me == null or not running:
		return ""
	return "%s / %s" % [_mmss(_me.war_s(clock_usec())), _mmss(_me.war_s(_me._t_end_host))]




static func state_words() -> String:
	if _me == null:
		return ""
	var w: Array[String] = []
	if _me._map_differs:
		w.append("ANOTHER BUILD")
	if _me._done:
		w.append("THE END")
	elif paused:
		w.append("PAUSED")
	elif not is_equal_approx(speed, 1.0):
		w.append(_speed_words(speed))
	if _me.net != null and _me.net._follow_cam:
		w.append("THEIR VIEW")
	return " · ".join(w)



static func progress() -> float:
	if _me == null or not running:
		return 0.0
	var whole: = _me.war_s(_me._t_end_host)
	return clampf(_me.war_s(clock_usec()) / whole, 0.0, 1.0) if whole > 0.0 else 0.0


static func _mmss(t: float) -> String:
	var n: = maxi(0, int(t))
	return "%d:%02d" % [n / 60, n % 60]


static func _speed_words(s: float) -> String:
	if is_equal_approx(s, 0.25):
		return "¼×"
	if is_equal_approx(s, 0.5):
		return "½×"
	return "%d×" % int(s)


func setup(g: Game) -> bool:
	game = g
	net = get_parent() as NetGame
	name = "ReplayPlay"
	process_mode = Node.PROCESS_MODE_ALWAYS

	process_priority = 20
	_me = self
	_time_scale0 = Engine.time_scale
	var r: = ReplayFile.read(path)
	if r.has("error"):
		print("[replay] cannot play %s: %s" % [path, r.error])
		_why = String(r.error)
		active = false
		_me = null
		return false
	head = r.head



	if not TesterMenu.DEMO_FRONT.replay_ok(head):
		print("[replay] cannot play %s: %s" % [path, TesterMenu.DEMO_FRONT.REPLAY_REFUSED])
		_why = TesterMenu.DEMO_FRONT.REPLAY_REFUSED
		active = false
		_me = null
		return false
	_recs = r.recs
	for i in _recs.size():
		var rec: Array = _recs[i]
		if int(rec[0]) == ReplayFile.Kind.PACKET and _kind(rec) == Net.Msg.LIVE:
			_live_i = i
			break
	if not _recs.is_empty():
		_t_end_host = int(_recs[_recs.size() - 1][1])
	_solo_file = str(head.get("by", "")) == "solo"

	var open_at: = -1
	for rec in _recs:
		if int(rec[0]) != ReplayFile.Kind.MARK or (rec[2] as PackedByteArray).is_empty():
			continue
		var m: = int((rec[2] as PackedByteArray)[0])
		if m == ReplayFile.MARK_PAUSE and open_at < 0:
			open_at = int(rec[1])
		elif m == ReplayFile.MARK_PLAY and open_at >= 0:
			_pauses.append([open_at, int(rec[1])])
			open_at = -1
	if open_at >= 0:
		_pauses.append([open_at, _t_end_host])
	var proto: = int(head.get("protocol", -1))
	print("[replay] %s: %d records, %.2f MB, recorded %s at protocol %d (this build %d)%s" % [
		path, _recs.size(), float(r.bytes) / 1048576.0, str(head.get("made", "?")), proto, Net.PROTOCOL, 
		"" if proto == Net.PROTOCOL else " -- ANOTHER PROTOCOL, it may not read"])
	if _live_i < 0:
		print("[replay] the file never reached LIVE: nothing to play")
		_why = "the match never began in it"
		active = false
		_me = null
		return false
	if film_dir != "":
		DirAccess.make_dir_recursive_absolute(film_dir)
	return true




static func watch(g: Game, file: String) -> String:
	if not ReplayRec.allowed:
		return "replays are not in this build"
	if g == null or not is_instance_valid(g) or g.net_game == null or Net.session == null:
		return "the game is not ready"
	if active or (_me != null and is_instance_valid(_me)):
		return "a replay is already on"
	if Net.role != Net.Role.OFF:
		return "leave the multiplayer game first"
	if NetLobby.i != null and NetLobby.i.in_lobby():
		return "leave the lobby first"
	if not FileAccess.file_exists(file):
		return "the file is gone"


	var hd: = ReplayFile.head_of(file)
	if not hd.has("error"):
		var hd_head: Dictionary = hd.get("head", {})
		if not TesterMenu.DEMO_FRONT.replay_ok(hd_head):
			return TesterMenu.DEMO_FRONT.REPLAY_REFUSED

	ReplayRec.solo_close("a replay is being watched")
	path = file
	active = true
	from_menu = true
	_reset_static_clock()
	var rp: = ReplayPlay.new()
	g.net_game.add_child(rp)
	if not rp.setup(g):
		var why: = rp._why if rp._why != "" else "it could not be read"
		rp.queue_free()
		_me = null
		path = ""
		active = false
		from_menu = false
		return why
	rp.start()
	rp._offer_t = MENU_OFFER_S
	print("[replay] from the menu: %s" % file)
	return ""


static func _reset_static_clock() -> void :
	_built = false
	running = false
	speed = 1.0
	paused = false
	_base_host = 0
	_base_ticks = 0
	_base_frame = 0



func _keep() -> void :
	_follow0 = net._follow_cam if net != null else false

	if _put_back.is_empty():
		_put_back = {
			"rts": NetGame._dump(RtsSettings.i()), 
			"statics": net._statics() if net != null else {}, 
			"onemap": OneMapFront.on, 
			"campaign_save": CampaignSave.path, 
		}


	_drop_scratch()
	CampaignSave.path = SCRATCH_SAVE


func _on_closed(_reason: String) -> void :
	_end()



func _end() -> void :
	if _ended:
		return
	_ended = true
	var was_paused: = paused
	running = false
	active = false
	paused = false
	speed = 1.0
	Engine.time_scale = _time_scale0
	if net != null and is_instance_valid(net):
		net._follow_cam = _follow0
	if _keys != null and is_instance_valid(_keys):
		_keys.queue_free()
	_keys = null
	if was_paused and is_inside_tree():
		get_tree().paused = false

	if not _put_back.is_empty():
		NetGame._load(RtsSettings.i(), _put_back.get("rts", {}))
		if net != null and is_instance_valid(net) and not (_put_back.get("statics", {}) as Dictionary).is_empty():
			net._apply_statics(_put_back.get("statics", {}))

		var c = game.campaign if game != null and is_instance_valid(game) else null
		if c != null and is_instance_valid(c) and (c as Node).is_inside_tree():
			_give_back_when_gone(c as Node)
		else:
			_give_campaign_back()

	if Net.session != null:
		Net.session.last_reason = ""


	if from_menu and _started:
		TesterMenu.next_page = "replays"
	if Net.session != null and Net.session.closed.is_connected(_on_closed):
		Net.session.closed.disconnect(_on_closed)
	path = ""
	from_menu = false
	_built = false
	if _me == self:
		_me = null
	print("[replay] ended")
	queue_free()




static func _give_campaign_back() -> void :
	if _put_back.is_empty():
		return
	var d: = _put_back
	_put_back = {}
	OneMapFront.on = bool(d.get("onemap", OneMapFront.on))
	CampaignSave.path = String(d.get("campaign_save", CampaignSave.PATH))
	_drop_scratch()
	print("[replay] the game's own settings back after the replay")




static func _give_back_when_gone(c: Node) -> void :
	c.tree_exited.connect( func() -> void : _give_campaign_back(), CONNECT_ONE_SHOT)


static func _drop_scratch() -> void :
	for f in [SCRATCH_SAVE, SCRATCH_SAVE + ".tmp"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


static func _kind(rec: Array) -> int:
	var data: PackedByteArray = rec[2]
	return (data[0] & 127) if not data.is_empty() else -1




func start() -> void :
	if not active:
		return
	var s: = Net.session
	if s == null:
		print("[replay] no session to play into")
		active = false
		return


	_keep()
	Net.role = Net.Role.CLIENT
	s.stage = Net.Stage.WAITING
	_offer_t = OFFER_AFTER_S

	if not s.closed.is_connected(_on_closed):
		s.closed.connect(_on_closed)




func _offer() -> void :
	_offered = true
	var welcome: = -1
	for i in _live_i:
		if int(_recs[i][0]) == ReplayFile.Kind.PACKET and _kind(_recs[i]) == Net.Msg.WELCOME:
			welcome = i
	while _i <= welcome:
		var rec: Array = _recs[_i]
		_i += 1
		if int(rec[0]) == ReplayFile.Kind.PACKET:
			_feed(rec)
	print("[replay] the host's match offered; building it")


func _process(delta: float) -> void :
	if not active:
		return
	if not _offered:
		if _offer_t >= 0.0:
			_offer_t -= delta
			if _offer_t < 0.0:
				_offer()
		return
	if not _started:
		if not _built:
			return
		_begin()
	if _done:
		if _quit_t >= 0.0:
			_quit_t -= delta
			if _quit_t < 0.0:
				get_tree().quit()
	else:
		var now: = Net.host_usec()
		while _i < _recs.size() and int(_recs[_i][1]) <= now:
			var rec: Array = _recs[_i]
			_i += 1
			match int(rec[0]):
				ReplayFile.Kind.PACKET:
					_feed(rec)
				ReplayFile.Kind.TRACE:
					if check_on:
						if _solo_file:
							_trace_q.append(rec)
						else:
							_check(rec, now)
				ReplayFile.Kind.MARK:
					now = _cut_pause(rec, now)

		while not _trace_q.is_empty() and net != null and int(_trace_q[0][1]) <= net._last_rt:
			_check(_trace_q.pop_front(), net._last_rt)
		if _i >= _recs.size():
			_finish()

	if paused and not get_tree().paused and not _menu_up():
		get_tree().paused = true


	if game.hud != null and bool(game.hud.get("ui_on")):
		game.hud.set("ui_on", false)
	if tour_on:
		_tour(delta)
	if film_dir != "":
		_film()



func _begin() -> void :
	_t0_host = int(_recs[_live_i][1])
	_base_host = _t0_host
	_base_ticks = Time.get_ticks_usec()
	_base_frame = Engine.get_process_frames()
	_f0 = Engine.get_process_frames()
	running = true
	_started = true
	_keys = Keys.new(self)
	get_tree().root.add_child(_keys)
	var layer: = CanvasLayer.new()
	layer.name = "ReplayStripLayer"
	layer.layer = 40
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)
	layer.add_child(Strip.new(self))


	var fp = head.get("fp", {})
	if fp is Dictionary and not (fp as Dictionary).is_empty() and net != null:
		var diff: = Net.fingerprint_diff(fp, net.fingerprint_now())
		if diff != "":
			_map_differs = true
			print("[replay] this build made the map differently from the one recorded (%s): %s" % [
				str(head.get("build", "?")), diff])
	print("[replay] built; playing from the LIVE packet: %.1f s of the host's war in the file" % [
		float(_t_end_host - _t0_host) / 1000000.0])


func set_paused(p: bool) -> void :
	if p == paused:
		return
	if p:
		_base_host = clock_usec()
		paused = true
	else:
		_base_ticks = Time.get_ticks_usec()
		_base_frame = Engine.get_process_frames()
		paused = false
	get_tree().paused = p
	print("[replay] %s at %s" % ["paused" if p else "plays on", banner()])


func set_speed(s: float) -> void :
	if not paused:
		_base_host = clock_usec()
		_base_ticks = Time.get_ticks_usec()
		_base_frame = Engine.get_process_frames()
	speed = s
	Engine.time_scale = s
	print("[replay] speed %s" % _speed_words(s))


func step_speed(dir: int) -> void :
	var at: = SPEEDS.find(speed)
	if at < 0:
		at = SPEEDS.find(1.0)
	set_speed(SPEEDS[clampi(at + dir, 0, SPEEDS.size() - 1)])



func toggle_view() -> void :
	if net != null:
		net._follow_cam = not net._follow_cam


func _feed(rec: Array) -> void :
	var k: = _kind(rec)
	if k < 0 or k == Net.Msg.ENDMATCH:
		return
	if k == Net.Msg.SNAP and int(rec[1]) < _skip_snaps_until:
		return
	fed += 1
	fed_kinds[k] = int(fed_kinds.get(k, 0)) + 1
	Net.session._on_packet_now(1, rec[2])




func war_s(t: int) -> float:
	var us: = t - _t0_host
	for p in _pauses:
		var a: int = maxi(int(p[0]), _t0_host)
		var b: int = mini(int(p[1]), t)
		if b > a:
			us -= b - a
	return maxf(0.0, float(us) / 1000000.0)




func _cut_pause(rec: Array, now: int) -> int:
	var data: PackedByteArray = rec[2]
	if data.is_empty() or int(data[0]) != ReplayFile.MARK_PAUSE:
		return now
	var t: = int(rec[1])
	var to: = _t_end_host
	for p in _pauses:
		if int(p[0]) == t:
			to = int(p[1])
			break


	_skip_snaps_until = maxi(_skip_snaps_until, to)
	if to > now:
		_base_host += to - now
		return to
	return now



func _check(rec: Array, now: int) -> void :
	if not NetSoldier.ider.is_valid() or int(rec[1]) < _t0_host + CHECK_SETTLE_US:
		return
	var b: = StreamPeerBuffer.new()
	b.data_array = rec[2]
	var n: = b.get_u32()
	var live: = {}
	for j in n:
		var id: = b.get_u32()
		var x: = b.get_float()
		var y: = b.get_float()
		var z: = b.get_float()
		live[id] = Vector3(x, y, z)
	var here: = {}
	for s in game.soldiers:
		if not is_instance_valid(s) or not s.net_puppet:
			continue
		var id: = int(NetSoldier.ider.call(s))
		if id > 0:
			here[id] = s.global_position
	var these: = PackedFloat32Array()
	for id in live:
		if here.has(id):
			var e: = (live[id] as Vector3).distance_to(here[id] as Vector3)
			_errs.append(e)
			these.append(e)
		else:
			_missing += 1
	if check_csv != "" and not these.is_empty():
		these.sort()
		var sum: = 0.0
		for e in these:
			sum += e
		_csv_lines.append("%.2f,%d,%.4f,%.4f,%.4f" % [war_s(int(rec[1])), these.size(), sum / these.size(), 
			these[int(these.size() * 0.9)], these[these.size() - 1]])
	for id in here:
		if not live.has(id):
			_extra += 1
	_late_ms.append(float(now - int(rec[1])) / 1000.0)
	_checks += 1


func _finish() -> void :
	_done = true
	var kinds: Array[String] = []
	for k in fed_kinds:
		kinds.append("%s %d" % [_kind_name(int(k)), int(fed_kinds[k])])
	print("[replay] the end: fed %d packets over %.1f s of the host's war (%s)" % [
		fed, float(_t_end_host - _t0_host) / 1000000.0, ", ".join(kinds)])
	if check_on:
		_report_check()
	if check_csv != "":
		var f: = FileAccess.open(check_csv, FileAccess.WRITE)
		if f != null:
			f.store_string("war_s,men,mean,p90,max\n" + "\n".join(_csv_lines) + "\n")
			f.close()
	if film_dir != "":
		print("[replay] filmed %d frames to %s" % [_film_n, film_dir])
	if quit_on:
		_quit_t = QUIT_AFTER_S


func _report_check() -> void :
	if _errs.is_empty():
		print("[replay] check FAIL: no man of the recording was found on this screen (%d traces, %d missing)" % [
			_checks, _missing])
		return
	var e: = _errs.duplicate()
	e.sort()
	var med: float = e[int(e.size() / 2.0)]
	var p95: float = e[mini(e.size() - 1, int(e.size() * 0.95))]
	var l: = _late_ms.duplicate()
	l.sort()
	var ok: = med <= CHECK_MEDIAN_M and p95 <= CHECK_P95_M
	print("[replay] check: %d traces, %d men compared: median %.3f m, 95th %.3f m, max %.3f m; missing %d, extra %d; this frame %.1f ms past the trace (median)" % [
		_checks, e.size(), med, p95, e[e.size() - 1], _missing, _extra, l[int(l.size() / 2.0)]])
	print("[replay] check %s (median under %.2f m, 95th under %.2f m: what a joiner's men are held to against the host's)" % [
		"PASS" if ok else "FAIL", CHECK_MEDIAN_M, CHECK_P95_M])


static func _kind_name(k: int) -> String:
	for key in Net.Msg.keys():
		if int(Net.Msg[key]) == k:
			return String(key)
	return str(k)



func _menu_up() -> bool:
	if game == null:
		return false
	if game.menu != null and is_instance_valid(game.menu) and game.menu.visible:
		return true
	var pm = game.pause_menu
	return pm != null and is_instance_valid(pm) and bool(pm.is_open)



func camera_input(e: InputEvent) -> void :
	if e is InputEventMouseButton:
		var mb: = e as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			game.studio_zoom(0.92)
			get_viewport().set_input_as_handled()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			game.studio_zoom(1.0 / 0.92)
			get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseMotion:
		var mm: = e as InputEventMouseMotion
		if mm.button_mask & MOUSE_BUTTON_MASK_MIDDLE\
		or (mm.button_mask & MOUSE_BUTTON_MASK_LEFT and Input.is_key_pressed(KEY_SHIFT)):
			game.studio_drag(mm.relative)
			get_viewport().set_input_as_handled()
		return
	if e is InputEventMagnifyGesture:
		game.studio_zoom(1.0 / maxf((e as InputEventMagnifyGesture).factor, 0.05))
		get_viewport().set_input_as_handled()
		return
	if e is InputEventPanGesture:
		game.studio_gesture_pan((e as InputEventPanGesture).delta)
		get_viewport().set_input_as_handled()



func _film() -> void :
	if not _started or (_done and _quit_t < 0.0):
		return
	var tex: = get_viewport().get_texture()
	if tex == null:
		return
	var img: = tex.get_image()
	if img == null or img.is_empty():
		return
	img.save_jpg("%s/f_%05d.jpg" % [film_dir, _film_n], FILM_JPEG_Q)
	_film_n += 1





func _tour(delta: float) -> void :
	if not _started or game == null or game._cam_pivot == null:
		return
	var f: = float(Engine.get_process_frames() - _f0) / FILM_FPS if film_dir != "" else\
	float(Time.get_ticks_usec() - _base_ticks) / 1000000.0
	var phase: = 0
	if f >= 5.0:
		phase = 1
	if f >= 24.0:
		phase = 2
	if f >= 30.0:
		phase = 3
	if f >= 42.0:
		phase = 4
	if f >= 56.0:
		phase = 5
	var dt: = clampf(delta, 0.0, 0.1) if not paused else 1.0 / FILM_FPS
	if phase != _tour_phase:
		_tour_phase = phase
		_tour_yaw = game._cam_yaw
		match phase:
			0:
				net._follow_cam = true
			1:
				net._follow_cam = false
				_tour_hull = _nearest_hull(game._cam_pivot.position)
			2:
				set_paused(true)
			3:
				set_paused(false)

				_tour_man = null
				_tour_cands = _men_near(_tour_at, 45.0)
				_tour_pick_t = 0.5
			4:
				set_speed(2.0)
			5:
				set_speed(1.0)
		print("[replay] tour: part %d at film %.1f s" % [phase, f])
	match phase:
		0:
			return
		1:
			if _tour_hull != null and is_instance_valid(_tour_hull):
				_tour_at = _tour_hull.global_position
			_tour_yaw += 6.0 * dt
			_ease_cam(_tour_at, 18.0, _tour_yaw, dt, 1.4)
		2:
			_tour_yaw += 14.0 * dt
			_ease_cam(_tour_at, 12.0, _tour_yaw, dt, 1.2)
		3:
			if _tour_man == null:
				_tour_pick_t -= dt
				if _tour_pick_t <= 0.0:
					_tour_man = _runner(_tour_cands)
					if _tour_man == null:
						_tour_man = _nearest_man(_tour_at)
			if _tour_man != null and is_instance_valid(_tour_man):
				_tour_at = _tour_man.global_position
			_tour_yaw -= 5.0 * dt
			_ease_cam(_tour_at, 11.0, _tour_yaw, dt, 1.6)
		_:
			_tour_yaw += 3.0 * dt
			_ease_cam(_men_middle(), 70.0, _tour_yaw, dt, 0.7)


func _ease_cam(at: Vector3, zoom: float, yaw: float, dt: float, rate: float) -> void :
	var k: = 1.0 - exp( - rate * dt)
	var p: = game._cam_pivot.position
	game._cam_pivot.position = Vector3(lerpf(p.x, at.x, k), p.y, lerpf(p.z, at.z, k))
	game._cam_zoom = lerpf(game._cam_zoom, zoom, k)
	game._zoom_to = game._cam_zoom
	game._cam_yaw = yaw
	game._apply_camera()


func _nearest_hull(to: Vector3) -> Vehicle:
	var best: Vehicle = null
	var bd: = INF
	for v in game.vehicles:
		if not is_instance_valid(v) or not v.net_puppet or v.dead:
			continue
		var d: = v.global_position.distance_squared_to(to)
		if d < bd:
			bd = d
			best = v
	if best != null:
		_tour_at = best.global_position
	return best


func _nearest_man(to: Vector3) -> Soldier:
	var best: Soldier = null
	var bd: = INF
	for s in game.soldiers:
		if not is_instance_valid(s) or not s.net_puppet or s.dead:
			continue
		var d: = s.global_position.distance_squared_to(to)
		if d < bd:
			bd = d
			best = s
	return best



func _men_near(at: Vector3, r: float) -> Dictionary:
	var out: = {}
	for s in game.soldiers:
		if is_instance_valid(s) and s.net_puppet and not s.dead and s.global_position.distance_to(at) <= r:
			out[s] = s.global_position
	return out




func _runner(was: Dictionary) -> Soldier:
	var best: Soldier = null
	var bd: = 0.3
	for s in was:
		if not is_instance_valid(s) or (s as Soldier).dead:
			continue
		var d: float = (s as Soldier).global_position.distance_to(was[s] as Vector3)
		if d > bd:
			bd = d
			best = s
	return best


func _men_middle() -> Vector3:
	var sum: = Vector3.ZERO
	var n: = 0
	for s in game.soldiers:
		if is_instance_valid(s) and s.net_puppet and not s.dead:
			sum += s.global_position
			n += 1
	return sum / float(n) if n > 0 else _tour_at




class Keys extends Node:
	var play: ReplayPlay = null

	func _init(p: ReplayPlay) -> void :
		play = p
		name = "ReplayKeys"
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _process(d: float) -> void :
		var par: = get_parent()
		if par != null and get_index() != par.get_child_count() - 1:
			par.move_child(self, -1)
		if ReplayPlay.paused and play != null and play.game != null and not play._menu_up():


			play.game.studio_camera_tick(clampf(d, 0.0, 0.25 * maxf(Engine.time_scale, 1.0)))

	func _input(e: InputEvent) -> void :
		if play == null or play.game == null or play._menu_up():
			return
		if e is InputEventKey and e.pressed and not e.echo:
			match (e as InputEventKey).keycode:
				KEY_SPACE:
					play.set_paused( not ReplayPlay.paused)
				KEY_PERIOD:
					play.step_speed(1)
				KEY_COMMA:
					play.step_speed(-1)
				KEY_V:
					play.toggle_view()
				KEY_ESCAPE:

					if ReplayPlay.paused:
						play.set_paused(false)
					return
				_:


					if ReplayPlay.paused and play.game.studio_turn_key(e):
						get_viewport().set_input_as_handled()
					return
			get_viewport().set_input_as_handled()
			return
		if ReplayPlay.paused:
			play.camera_input(e)




	func _unhandled_input(e: InputEvent) -> void :
		if play == null or play.game == null or play._menu_up():
			return
		if e is InputEventMouseButton:
			var b: = (e as InputEventMouseButton).button_index
			if b == MOUSE_BUTTON_LEFT or b == MOUSE_BUTTON_RIGHT:
				get_viewport().set_input_as_handled()





class Strip extends Control:
	const W: = 440.0
	const H: = 58.0
	const FROM_FOOT: = 22.0
	const AMBER: = Color(0.83, 0.68, 0.36)
	var play: ReplayPlay = null

	func _init(p: ReplayPlay) -> void :
		play = p
		name = "ReplayStrip"
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		process_mode = Node.PROCESS_MODE_ALWAYS
		set_anchors_preset(Control.PRESET_FULL_RECT)

	func _process(_d: float) -> void :
		queue_redraw()

	func _draw() -> void :
		if play == null or not ReplayPlay.running:
			return
		var vp: = get_viewport_rect().size
		var r: = Rect2(Vector2(roundf((vp.x - W) * 0.5), vp.y - H - FROM_FOOT), Vector2(W, H))
		Dossier.glass(self, r)
		var f: Font = Dossier.caps_font if Dossier.caps_font != null else ThemeDB.fallback_font
		var x: = r.position.x + 16.0
		var y: = r.position.y + 21.0
		x += Dossier.words(self, f, Vector2(x, y), "REPLAY", 11, AMBER) + 14.0
		Dossier.words(self, f, Vector2(x, y), ReplayPlay.time_words(), 11, MenuStyle.INK)
		Dossier.words(self, f, Vector2(r.end.x - 16.0, y), ReplayPlay.state_words(), 11, MenuStyle.DIM, true)
		var ly: = r.position.y + 31.0
		var full: = r.size.x - 32.0
		draw_line(Vector2(r.position.x + 16.0, ly), Vector2(r.position.x + 16.0 + full, ly), Color(1, 1, 1, 0.16), 2.0)
		draw_line(Vector2(r.position.x + 16.0, ly), 
			Vector2(r.position.x + 16.0 + full * ReplayPlay.progress(), ly), AMBER, 2.0)
		Dossier.words(self, f, Vector2(r.position.x + 16.0, r.position.y + 48.0), 
			"PAUSE  SPACE      SPEED  ,  .      THEIR VIEW  V      MENU  ESC", 9, Color(MenuStyle.DIM, 0.75))
