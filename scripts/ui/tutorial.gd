class_name Tutorial
extends CanvasLayer


















































































static var enabled: = UserArgs.args.has("--oldtutorial") and not UserArgs.args.has("--notutorial")

const DIR: = "res://Assets/Audio/tutorial/"
const SCRIPT_FILE: = DIR + "tutorial.json"
const SPOT_SHADER: = "res://shaders/tutorial_spotlight.gdshader"



const LAYER: = 36


const ICON_W: = 84.0
const ICON_INSET: = PauseMenu.ICON_INSET
const ICON_GAP: = 6.0

const GAP: = 0.7

const DUCK_DB: = -9.0

const GLIDE: = 0.85

const DIM_A: = 0.52
const HOLE_PAD: = 5.0

const POP: = 0.28
const POP_T: = 0.14

const CAPTION_PX: = 24
const HEAD_PX: = 11
const PLATE_PAD: = Vector2(22.0, 14.0)
const LINE_H: = 32.0
const CAPTION_W_MAX: = 760.0

const CAPTION_BOTTOM: = 66.0

const TEST_AFTER: = 2.0

static var INK: Color:
	get: return MenuStyle.INK
static var ACCENT: Color:
	get: return MenuStyle.ACCENT
static var MUTE: Color:
	get: return MenuStyle.MUTE
static var PLATE: = Color(0.025, 0.032, 0.04, 0.8)
static var RING: = Color(0.87, 0.73, 0.44, 0.95)
static var ROAD: = Color(0.97, 0.86, 0.55, 0.9)

var game: Node = null
var command: Node = null
var sidebar: Node = null

var _root: Control
var _dim: ColorRect
var _dim_mat: ShaderMaterial
var _marks: Control
var _caption: Control
var _button: Button
var _glyph: Control
var _player: AudioStreamPlayer


var _clips: Array = []
var _running: = false
var _clip_i: = -1


var _clip_t: = 0.0
var _cue_i: = -1
var _t: = 0.0

var _ui_controls: Array = []
var _world: = {}
var _glide_from: = Vector3.ZERO
var _glide_to: = Vector3.INF
var _glide_t: = 1000000000.0

var _opened_menu: = false
var _category_was: = -1
var _tucked_was: = false
var _bus_was: = 0.0
var _ducked: = false

var _layout: = {}
var _pause_beside: = false
var _test_t: = -1.0
var _stream_cache: = {}




var clock_only: = DisplayServer.get_name() == "headless"


func _ready() -> void :
	layer = LAYER

	process_mode = Node.PROCESS_MODE_PAUSABLE
	_root = Control.new()
	_root.name = "TutorialRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_dim = ColorRect.new()
	_dim.name = "Spotlight"
	_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dim.color = Color.WHITE
	_dim_mat = ShaderMaterial.new()
	_dim_mat.shader = load(SPOT_SHADER)
	_dim.material = _dim_mat
	_dim.visible = false
	_root.add_child(_dim)

	_marks = Control.new()
	_marks.name = "Marks"
	_marks.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_marks.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_marks.draw.connect(_draw_marks)
	_marks.visible = false
	_root.add_child(_marks)

	_caption = Control.new()
	_caption.name = "Captions"
	_caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption.draw.connect(_draw_caption)
	_caption.visible = false
	_root.add_child(_caption)

	_player = AudioStreamPlayer.new()
	_player.name = "Voice"

	_player.bus = &"Master"
	add_child(_player)

	_build_button()
	_test_t = TEST_AFTER if _test_clip() >= 0 else -1.0


func _exit_tree() -> void :




	if _running:
		stop()
	if _player != null:
		_player.stop()
		_player.stream = null
	_stream_cache.clear()


func _build_button() -> void :
	_button = Button.new()
	_button.name = "TutorialButton"


	MenuStyle.chip(_button, "TUTORIAL")
	_button.pressed.connect(toggle)
	_root.add_child(_button)


	_button.size = Vector2(ICON_W, PauseMenu.ICON_SIZE)

	_glyph = Control.new()
	_glyph.name = "Glyph"
	_glyph.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glyph.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glyph.draw.connect(_draw_glyph)
	_button.add_child(_glyph)
	_place_button()



func _place_button() -> void :
	var beside: = game != null and game.get("pause_menu") != null\
	and is_instance_valid(game.get("pause_menu"))
	_pause_beside = beside

	if TopRow.on:
		TopRow.join(_button, TopRow.VOICE)
		return
	var x: = ICON_INSET + (PauseMenu.ICON_W + ICON_GAP if beside else 0.0)
	_button.position = Vector2(x, ICON_INSET)


func setup(g: Node, cmd: Node, side: Node) -> void :
	game = g
	command = cmd
	sidebar = side
	_place_button()



static func _test_clip() -> int:
	for a in UserArgs.args:
		if a == "--tutorialtest":
			return 0
		if a.begins_with("--tutorialtest="):
			return maxi(int(a.substr(15)) - 1, 0)
	return -1


func is_running() -> bool:
	return _running


func clip_index() -> int:
	return _clip_i



func toggle() -> void :
	if _running:
		stop()
	else:
		start()



func _load() -> bool:
	if not _clips.is_empty():
		return true
	if not FileAccess.file_exists(SCRIPT_FILE):
		push_warning("[tutorial] no script at %s -- run tools/bake_tutorial.py" % SCRIPT_FILE)
		return false
	var f: = FileAccess.open(SCRIPT_FILE, FileAccess.READ)
	var data = JSON.parse_string(f.get_as_text())
	f.close()
	if not (data is Dictionary) or not (data.get("clips") is Array):
		push_warning("[tutorial] %s is not a tutorial script" % SCRIPT_FILE)
		return false
	_clips = data.clips
	return not _clips.is_empty()


func clips() -> Array:
	_load()
	return _clips


func start(at_clip: = 0) -> void :
	if _running or not _load():
		return
	_running = true
	_t = 0.0
	_root.visible = true
	_dim.visible = true
	_marks.visible = true
	_caption.visible = true


	if _game_ok() and game.get("hud") != null:
		_tucked_was = bool(game.hud.get("panels_tucked"))
		if _tucked_was:
			game.hud.set_panels_tucked(false)
	if sidebar != null and is_instance_valid(sidebar):
		_category_was = int(sidebar.get("_category"))



	if _game_ok() and game.has_method("_end_intro"):
		game._end_intro()
	var help = command.get("_help_panel") if command != null and is_instance_valid(command) else null
	if help != null and is_instance_valid(help) and help.has_method("disarm"):
		help.disarm()
	_duck(true)
	_play_clip(clampi(at_clip, 0, _clips.size() - 1))
	_glyph.queue_redraw()
	_button.text = "STOP"
	if _log():
		print("[tutorial] start at clip %d of %d" % [_clip_i + 1, _clips.size()])


func stop() -> void :
	if not _running:
		return
	_running = false
	_player.stop()
	_duck(false)
	_apply_cue("none")
	_ui_controls.clear()
	_world = {}
	_glide_t = 1000000000.0
	_layout = {}
	_dim.visible = false
	_marks.visible = false
	_caption.visible = false
	if _opened_menu and command != null and is_instance_valid(command)\
	and command.has_method("_drop_fob"):
		command._drop_fob()
	_opened_menu = false
	if _category_was >= 0 and sidebar != null and is_instance_valid(sidebar):
		sidebar.show_category(_category_was)
	_category_was = -1
	if _tucked_was and _game_ok() and game.get("hud") != null\
	and is_instance_valid(game.get("hud")):
		game.hud.set_panels_tucked(true)
	_tucked_was = false
	_glyph.queue_redraw()
	_button.text = "TUTORIAL"
	if _log():
		print("[tutorial] stop")



func seek(clip: int, t: float) -> void :
	if not _running:
		start(clip)
	elif clip != _clip_i:
		_play_clip(clip)
	_clip_t = t
	if _player.playing and _player.stream != null:
		_player.seek(minf(t, _player.stream.get_length() - 0.01))
	_cue_i = -1
	_sync_cues()





func _duck(on: bool) -> void :
	var i: = AudioServer.get_bus_index(MenuMusic.sfx_bus())
	if i < 0:
		return
	var theme = game.get("music") if _game_ok() else null
	if on:
		if theme != null and is_instance_valid(theme) and theme.is_playing():
			return
		_bus_was = AudioServer.get_bus_volume_db(i)
		AudioServer.set_bus_volume_db(i, _bus_was + DUCK_DB)
		_ducked = true
	elif _ducked:
		AudioServer.set_bus_volume_db(i, _bus_was)
		_ducked = false


func _play_clip(i: int) -> void :
	_clip_i = i
	_clip_t = 0.0
	_cue_i = -1
	_layout = {}
	var clip: Dictionary = _clips[i]
	var path: String = DIR + String(clip.get("file", ""))
	var stream: AudioStream = null
	if _stream_cache.has(path):
		stream = _stream_cache[path]
	elif ResourceLoader.exists(path):
		stream = load(path) as AudioStream
		_stream_cache[path] = stream
	if stream == null:
		push_warning("[tutorial] missing %s" % path)
	_player.stream = stream
	if stream != null:
		_player.play()
	if _log():
		print("[tutorial] clip %d/%d  %s  %.1fs  %d words" % [i + 1, _clips.size(), 
			clip.get("file", "?"), float(clip.get("duration", 0.0)), 
			(clip.get("words", []) as Array).size()])


func _log() -> bool:
	return UserArgs.args.has("--log")


func _game_ok() -> bool:
	return game != null and is_instance_valid(game)


func _process(delta: float) -> void :

	var beside: = game != null and game.get("pause_menu") != null\
	and is_instance_valid(game.get("pause_menu"))
	if beside != _pause_beside:
		_place_button()
	var ui_on: = true
	if game != null and game.get("hud") != null:
		ui_on = bool(game.hud.ui_on)
	_button.visible = ui_on
	if _test_t >= 0.0:
		_test_t -= delta
		if _test_t < 0.0 and not _running:
			start(_test_clip())
	if not _running:
		return
	tick(delta)




func tick(delta: float) -> void :
	if not _running:
		return

	if _game_ok() and bool(game.get("match_over")):
		stop()
		return
	_t += delta
	_clip_t += delta


	if _player.playing and not clock_only:
		var p: = _player.get_playback_position() + AudioServer.get_time_since_last_mix()
		if p > 0.05 and absf(p - _clip_t) > 0.08:
			_clip_t = p
	var clip: Dictionary = _clips[_clip_i]
	var dur: = float(clip.get("duration", 0.0))
	if _clip_t >= dur + GAP or ( not _player.playing and not clock_only and _clip_t >= dur):
		if _clip_i + 1 < _clips.size():
			_play_clip(_clip_i + 1)
		else:
			stop()
			return
	_sync_cues()
	_step_glide(delta)
	_follow()
	_feed_spotlight()
	_marks.queue_redraw()
	_caption.queue_redraw()
	_glyph.queue_redraw()


func _sync_cues() -> void :
	var cues: Array = (_clips[_clip_i] as Dictionary).get("cues", [])
	var want: = -1
	for k in cues.size():
		if float((cues[k] as Dictionary).get("t", 0.0)) <= _clip_t:
			want = k
	if want != _cue_i:
		_cue_i = want
		if want >= 0:
			_apply_cue(String((cues[want] as Dictionary).get("target", "none")))





func _apply_cue(target: String) -> void :
	_ui_controls.clear()
	_world = {}
	var kind: = target.get_slice(":", 0)
	var what: = target.get_slice(":", 1)
	var keep_menu: = kind == "ui" and (what == "lorry_button" or what == "ammo_button")
	if _opened_menu and not keep_menu and command != null and is_instance_valid(command):
		command._drop_fob()
		_opened_menu = false
	if kind == "ui":
		_ui_target(what)
	elif kind == "world":
		_world_target(what)


	var dim: = DIM_A if not _ui_controls.is_empty() and what != "tutorial" else 0.0
	_dim_mat.set_shader_parameter("dim", dim)
	_feed_spotlight()
	if _log():
		print("[tutorial]   cue %s -> %d control(s), world %s" % [target, 
			_ui_controls.size(), str(_world.keys())])


func _add_control(c: Object) -> void :
	if c != null and is_instance_valid(c) and c is Control:
		_ui_controls.append(c)


func _ui_target(what: String) -> void :
	var side: = sidebar if sidebar != null and is_instance_valid(sidebar) else null
	match what:
		"supply", "help", "radar", "tab_base", "tab_inf", "tab_armor", "tab_def":
			if side != null:
				_add_control(side.tutorial_control(what))
		"card_fob", "card_barracks", "card_factory", "card_research", "card_helipad":
			if side != null:
				side.show_category(RtsSidebar.CAT_BUILDINGS)
				var c = side.tutorial_control(what)
				if c == null:
					c = side.tutorial_control("tab_base")
				_add_control(c)
		"army_bar":
			var bar = command.get("_army_bar") if command != null else null
			if bar != null and is_instance_valid(bar):
				for c in bar.get("_cards"):
					_add_control(c)
			if _ui_controls.is_empty() and side != null:
				_add_control(side.tutorial_control("tab_inf"))
		"town_banner":
			var banner = game.hud.get("_town") if game != null and game.get("hud") != null else null
			if banner != null and is_instance_valid(banner) and banner.is_visible_in_tree():
				_add_control(banner)
			elif side != null:
				_add_control(side.tutorial_control("supply"))
		"lorry_button", "ammo_button":
			var f: = _our_base(true)
			var menu = command.get("_fob_menu") if command != null else null
			if f != null and menu != null and is_instance_valid(menu):
				command.selected_fob = f
				menu.open_on(game, f)
				_opened_menu = true
				_add_control(menu.tutorial_control("ammo" if what == "ammo_button" else "lorry"))
				_ring_base(f)
				_glide(f.global_position)
			elif side != null:
				side.show_category(RtsSidebar.CAT_BUILDINGS)
				var c = side.tutorial_control("card_fob")
				_add_control(c if c != null else side.tutorial_control("tab_base"))
		"tutorial":
			_add_control(_button)


func _world_target(what: String) -> void :
	var net = game.get("supply") if game != null else null
	match what:
		"men":
			var men: = _our_men()
			if men.is_empty():
				return
			_world = {"men": men}
			_glide(_centroid(men))
		"base":
			var f: = _our_base(false)
			if f == null:
				_world_target("men")
				return
			_ring_base(f)
			_glide(f.global_position)
		"road":
			var f: = _our_base(true)
			var path: = PackedVector3Array()
			if f != null and net != null and net.has_method("haul_path"):
				path = net.haul_path(f)
			if f == null or path.size() < 2:
				_world_target("base")
				return
			_world = {"path": path, "rings": [[f.global_position, Fob.PAD * 0.75]]}
			_glide(f.global_position)
		"lorry", "ammo_truck":
			var v: = _our_vehicle(Vehicle.Kind.AMMO if what == "ammo_truck" else Vehicle.Kind.TRUCK)
			if v == null:
				if what == "ammo_truck":
					_ui_target("ammo_button")
				else:
					_world_target("road")
				return
			_world = {"follow": v, "follow_r": 3.6}
			_glide(v.global_position)
		"flags":
			var pts: Array = []
			if game.get("arena") != null:
				for p in game.arena.flags:
					pts.append(p)
			if pts.is_empty() and net != null:
				for t in net.towns:
					pts.append(t.at)
			if pts.is_empty():
				_world_target("base")
				return
			var rings: Array = []
			for p in pts:
				rings.append([p, 6.0])
			_world = {"pins": pts, "rings": rings}
			_glide(_nearest_point(pts, _anchor()))
		"spacing":
			var rings: Array = []
			var near: = Vector3.INF
			var anchor: = _anchor()
			if net != null and net.has_method("own_spacing"):
				var r: float = net.own_spacing()
				for f in _our_bases(false):
					rings.append([f.global_position, r])
					if near == Vector3.INF or f.global_position.distance_to(anchor)\
					< near.distance_to(anchor):
						near = f.global_position
			if rings.is_empty():
				_world_target("base")
				return
			_world = {"rings": rings, "dashed": true}
			_glide(near)
		"crates":
			var f: = _our_base(true)
			if f == null:
				_world_target("base")
				return
			var readout = f.get("_readout")
			var pins: Array = []
			if readout != null and is_instance_valid(readout):
				pins.append(readout.global_position)
			_world = {"rings": [[f.global_position, Fob.PAD * 0.45]], "pins": pins}
			_glide(f.global_position)
		"town":
			var t = _nearest_town()
			if t == null:
				_world_target("flags")
				return
			_world = {"rings": [[t.at, 7.0]], "pins": [t.at]}
			_glide(t.at)
		"house":
			var b = _nearest_house()
			if b == null:
				_world_target("base")
				return
			var r: float = maxf(b.rect.size.x, b.rect.size.y) * 0.62 + 1.5
			var foot: = Vector3(b.centre.x, 0.0, b.centre.z)
			_world = {"rings": [[foot, r]]}
			_glide(foot)


func _ring_base(f: Fob) -> void :
	_world = {"rings": [[f.global_position, Fob.PAD * 0.75]]}




func _team() -> int:
	var v = game.get("player_team") if game != null else null
	return v if v is int else 0


func _our_men() -> Array:
	var out: Array = []
	if game == null:
		return out
	var t: = _team()
	for s in game.soldiers:
		if is_instance_valid(s) and s.team == t and not s.dead and not s.downed:
			out.append(s)
	return out


func _our_bases(built_only: bool) -> Array:
	var out: Array = []
	var net = game.get("supply") if game != null else null
	if net == null:
		return out
	var t: = _team()
	for f in net.fobs:
		if is_instance_valid(f) and f.team == t and f.hp > 0.0 and (f.built or not built_only):
			out.append(f)
	return out




func _our_base(built_only: bool) -> Fob:
	var anchor: = _anchor()
	var best: Fob = null
	var best_d: = INF
	for f in _our_bases(true):
		var d: float = f.global_position.distance_to(anchor)
		if d < best_d:
			best = f
			best_d = d
	if best == null and not built_only:
		for f in _our_bases(false):
			var d: float = f.global_position.distance_to(anchor)
			if d < best_d:
				best = f
				best_d = d
	return best


func _our_vehicle(kind: int) -> Vehicle:
	if game == null:
		return null
	var t: = _team()
	var anchor: = _anchor()
	var best: Vehicle = null
	var best_d: = INF
	for v in game.vehicles:
		if not is_instance_valid(v) or v.team != t or v.dead or v.kind != kind:
			continue
		var d: float = v.global_position.distance_to(anchor)
		if d < best_d:
			best = v
			best_d = d
	return best


func _nearest_town():
	var net = game.get("supply") if game != null else null
	if net == null:
		return null
	var anchor: = _anchor()
	var best = null
	var best_d: = INF
	for t in net.towns:
		var d: float = t.at.distance_to(anchor)
		if d < best_d:
			best = t
			best_d = d
	return best


func _nearest_house():
	if game == null or game.get("arena") == null:
		return null
	var anchor: = _anchor()
	var best = null
	var best_d: = INF
	for b in game.arena.buildings:
		if b.get("fob_owner") != null:
			continue
		var d: float = b.centre.distance_to(anchor)
		if d < best_d:
			best = b
			best_d = d
	return best



func _anchor() -> Vector3:
	var men: = _our_men()
	if not men.is_empty():
		return _centroid(men)
	return game.camera_position() if game != null and game.has_method("camera_position")\
	else Vector3.ZERO


func _centroid(men: Array) -> Vector3:
	var c: = Vector3.ZERO
	for m in men:
		c += m.global_position
	return c / float(men.size())


func _nearest_point(pts: Array, to: Vector3) -> Vector3:
	var best: = Vector3.ZERO
	var best_d: = INF
	for p in pts:
		var d: float = (p as Vector3).distance_to(to)
		if d < best_d:
			best = p
			best_d = d
	return best




func _glide(to: Vector3) -> void :
	if game == null or not game.has_method("camera_position"):
		return
	_glide_from = game.camera_position()
	_glide_to = Vector3(to.x, 0.0, to.z)
	_glide_t = 0.0


func _step_glide(delta: float) -> void :
	if _glide_t >= GLIDE or _glide_to == Vector3.INF:
		return
	_glide_t += delta
	var k: = clampf(_glide_t / GLIDE, 0.0, 1.0)
	k = 1.0 - (1.0 - k) * (1.0 - k) * (1.0 - k)
	game.look_at_ground(_glide_from.lerp(_glide_to, k))




func _follow() -> void :
	var v = _world.get("follow", null)
	if v == null:
		return
	if not is_instance_valid(v) or v.dead:
		_world = {}
		return
	if _glide_t < GLIDE:
		return
	var cam: Camera3D = game.view_camera() if game != null else null
	if cam == null:
		return
	var s: = cam.unproject_position(v.global_position)
	var vp: = _marks.get_viewport_rect().size
	var inner: = Rect2(vp * 0.15, vp * 0.7)
	if not inner.has_point(s):
		_glide(v.global_position)




func _feed_spotlight() -> void :
	var holes: = PackedVector4Array()
	for c in _ui_controls:
		if not is_instance_valid(c) or not (c as Control).is_visible_in_tree():
			continue
		var r: Rect2 = (c as Control).get_global_rect().grow(HOLE_PAD)
		holes.append(Vector4(r.position.x, r.position.y, r.size.x, r.size.y))
		if holes.size() >= 6:
			break
	_dim_mat.set_shader_parameter("rect_size", _dim.size)
	_dim_mat.set_shader_parameter("holes", holes)
	_dim_mat.set_shader_parameter("hole_count", holes.size())
	_dim_mat.set_shader_parameter("time", _t)




func _draw_marks() -> void :
	if not _running or game == null or _world.is_empty():
		return
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	var pulse: = 0.5 + 0.5 * sin(_t * 3.4)
	var men: Array = _world.get("men", [])
	for m in men:
		if is_instance_valid(m) and not m.dead:
			_ground_ring(cam, m.global_position, 1.2, RING, 2.0, false)
	var rings: Array = _world.get("rings", [])
	var dashed: = bool(_world.get("dashed", false))
	for r in rings:
		var c: Vector3 = r[0]
		var rad: float = r[1]
		_ground_ring(cam, c, rad, RING, 2.5, dashed)

		var k: = fmod(_t * 0.8, 1.0)
		_ground_ring(cam, c, rad * (1.0 + 0.45 * k), Color(RING, (1.0 - k) * 0.55), 1.5, false)
	var v = _world.get("follow", null)
	if v != null and is_instance_valid(v):
		_ground_ring(cam, v.global_position, float(_world.get("follow_r", 3.0)), RING, 2.5, false)
		var k: = fmod(_t * 0.8, 1.0)
		_ground_ring(cam, v.global_position, float(_world.get("follow_r", 3.0)) * (1.0 + 0.45 * k), 
			Color(RING, (1.0 - k) * 0.55), 1.5, false)
	var pins: Array = _world.get("pins", [])
	for p in pins:
		if cam.is_position_behind(p):
			continue
		var s: = cam.unproject_position(p)
		var top: = s - Vector2(0.0, 46.0 + 6.0 * pulse)
		_marks.draw_line(s, top, RING, 2.0)
		_marks.draw_circle(top, 5.0, RING)
		_marks.draw_circle(top, 9.0, Color(RING, 0.25 + 0.25 * pulse))
	var path: PackedVector3Array = _world.get("path", PackedVector3Array())
	if path.size() >= 2:
		_draw_road(cam, path)




func _ground_ring(cam: Camera3D, c: Vector3, r: float, col: Color, width: float, 
		dashed: bool) -> void :
	var n: = 56 if r > 20.0 else 40
	var pts: = PackedVector2Array()
	for i in n + 1:
		var a: = TAU * float(i) / float(n)
		var p: = Vector3(c.x + cos(a) * r, c.y + 0.1, c.z + sin(a) * r)
		if cam.is_position_behind(p):
			return
		pts.append(cam.unproject_position(p))
	if dashed:
		var phase: = int(_t * 6.0)
		for i in n:
			if (i + phase) % 4 < 2:
				_marks.draw_line(pts[i], pts[i + 1], col, width)
	else:
		_marks.draw_polyline(pts, col, width, true)



func _draw_road(cam: Camera3D, path: PackedVector3Array) -> void :
	var pts: = PackedVector2Array()
	for p in path:
		if cam.is_position_behind(p):
			continue
		pts.append(cam.unproject_position(p + Vector3.UP * 0.15))
	if pts.size() < 2:
		return
	_marks.draw_polyline(pts, Color(ROAD, 0.3), 11.0, true)
	var dash: = 18.0
	var period: = dash * 2.0
	var offset: = fmod(_t * 60.0, period)
	var carried: = - offset
	for i in pts.size() - 1:
		var a: = pts[i]
		var b: = pts[i + 1]
		var seg: = a.distance_to(b)
		if seg <= 0.001:
			continue
		var dir: = (b - a) / seg
		var s: = carried
		while s < seg:
			var d0: = maxf(s, 0.0)
			var d1: = minf(s + dash, seg)
			if d1 > d0:
				_marks.draw_line(a + dir * d0, a + dir * d1, ROAD, 4.0)
			s += period
		carried = s - seg






func _chunk_now(clip: Dictionary) -> int:
	var words: Array = clip.get("words", [])
	var chunks: Array = clip.get("chunks", [])
	var out: = -1
	for k in chunks.size():
		var idx: Array = chunks[k]
		if idx.is_empty():
			continue
		var first: Dictionary = words[int(idx[0])]
		if float(first.get("t", 0.0)) <= _clip_t:
			out = k
	return out


func _caption_font() -> Font:
	return MenuStyle.font(600, 24)



func _layout_chunk(clip: Dictionary, k: int) -> Dictionary:
	var font: = _caption_font()
	var words: Array = clip.get("words", [])
	var idx: Array = (clip.get("chunks", []) as Array)[k]
	var vp: = _caption.get_viewport_rect().size
	var console: = 0.0
	if command != null and is_instance_valid(command) and command.has_method("console_width"):
		console = float(command.console_width())
	var play_w: = vp.x - console
	var max_w: = minf(CAPTION_W_MAX, play_w - 80.0)
	var space: = font.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, CAPTION_PX).x
	var lines: Array = []
	var line: Array = []
	var line_w: = 0.0
	for i in idx:
		var w: Dictionary = words[int(i)]
		var text: = String(w.get("w", ""))
		var ww: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, CAPTION_PX).x
		var add: = ww if line.is_empty() else space + ww
		if not line.is_empty() and line_w + add > max_w:
			lines.append({"words": line, "w": line_w})
			line = []
			line_w = 0.0
			add = ww
		line.append({"i": int(i), "text": text, "w": ww, "x": line_w + add - ww})
		line_w += add
	if not line.is_empty():
		lines.append({"words": line, "w": line_w})
	var widest: = 0.0
	for l in lines:
		widest = maxf(widest, float(l.w))
	var plate_w: = maxf(widest, 420.0 if k == 0 and _clip_i == 0 else 220.0) + PLATE_PAD.x * 2.0
	var plate_h: = float(lines.size()) * LINE_H + PLATE_PAD.y * 2.0 + 18.0
	var plate: = Rect2(Vector2((play_w - plate_w) * 0.5, vp.y - CAPTION_BOTTOM - plate_h), 
		Vector2(plate_w, plate_h))
	return {"chunk": k, "lines": lines, "plate": plate, "vp": vp}


func _draw_caption() -> void :
	if not _running or _clip_i < 0 or _clip_i >= _clips.size():
		return
	var clip: Dictionary = _clips[_clip_i]
	var k: = _chunk_now(clip)
	if k < 0:
		return
	if int(_layout.get("chunk", -1)) != k or _layout.get("vp") != _caption.get_viewport_rect().size:
		_layout = _layout_chunk(clip, k)
	var plate: Rect2 = _layout.plate

	if HudLook.on and HudLook.u2_rest:
		HudLook.pane(_caption, plate, 1.0, true)
	else:
		var sb: = StyleBoxFlat.new()
		sb.bg_color = PLATE
		sb.set_corner_radius_all(6)
		sb.anti_aliasing = true
		_caption.draw_style_box(sb, plate)

	var head: = MenuStyle.font(700, 14, 1.6)
	_caption.draw_string(head, plate.position + Vector2(PLATE_PAD.x, PLATE_PAD.y + 2.0), 
		"TUTORIAL  %d / %d" % [_clip_i + 1, _clips.size()], HORIZONTAL_ALIGNMENT_LEFT, -1, 
		HEAD_PX, MUTE)
	if _clip_i == 0:
		var hint: = "THE CORNER BUTTON STOPS THIS"
		var hw: = head.get_string_size(hint, HORIZONTAL_ALIGNMENT_LEFT, -1, HEAD_PX).x
		_caption.draw_string(head, plate.position + Vector2(plate.size.x - PLATE_PAD.x - hw, 
			PLATE_PAD.y + 2.0), hint, HORIZONTAL_ALIGNMENT_LEFT, -1, HEAD_PX, Color(MUTE, 0.7))
	var total: = 0.0
	var done: = 0.0
	for i in _clips.size():
		var d: = float((_clips[i] as Dictionary).get("duration", 0.0)) + GAP
		total += d
		if i < _clip_i:
			done += d
	done += clampf(_clip_t, 0.0, float(clip.get("duration", 0.0)) + GAP)
	var bar: = Rect2(plate.position + Vector2(0.0, plate.size.y - 2.0), Vector2(plate.size.x, 2.0))
	_caption.draw_rect(bar, Color(1, 1, 1, 0.08))
	_caption.draw_rect(Rect2(bar.position, Vector2(bar.size.x * clampf(done / maxf(total, 0.01), 
		0.0, 1.0), 2.0)), ACCENT)

	var font: = _caption_font()
	var words: Array = clip.get("words", [])
	var ascent: = font.get_ascent(CAPTION_PX)
	var lines: Array = _layout.lines
	for li in lines.size():
		var l: Dictionary = lines[li]
		var x0: = plate.position.x + (plate.size.x - float(l.w)) * 0.5
		var y: = plate.position.y + PLATE_PAD.y + 18.0 + LINE_H * float(li) + ascent
		for e in l.words:
			var w: Dictionary = words[int(e.i)]
			var t0: = float(w.get("t", 0.0))
			if _clip_t < t0:
				continue
			var age: = _clip_t - t0
			var k2: = clampf(age / POP_T, 0.0, 1.0)
			var pop: = 1.0 + POP * (1.0 - k2) * (1.0 - k2)
			var said: = _clip_t >= t0 + float(w.get("d", 0.2)) + 0.05
			var col: = INK if said else ACCENT
			col.a = clampf(age / 0.05, 0.0, 1.0)
			var centre: = Vector2(x0 + float(e.x) + float(e.w) * 0.5, y - ascent * 0.38)
			centre.y -= 3.0 * (1.0 - k2)
			_caption.draw_set_transform(centre, 0.0, Vector2(pop, pop))
			_caption.draw_string(font, Vector2( - float(e.w) * 0.5 + 1.0, ascent * 0.38 + 1.0), 
				String(e.text), HORIZONTAL_ALIGNMENT_LEFT, -1, CAPTION_PX, Color(0, 0, 0, col.a * 0.7))
			_caption.draw_string(font, Vector2( - float(e.w) * 0.5, ascent * 0.38), String(e.text), 
				HORIZONTAL_ALIGNMENT_LEFT, -1, CAPTION_PX, col)
			_caption.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)




func _draw_glyph() -> void :
	if not _running:
		return
	var total: = 0.0
	var done: = 0.0
	for i in _clips.size():
		var d: = float((_clips[i] as Dictionary).get("duration", 0.0)) + GAP
		total += d
		if i < _clip_i:
			done += d
	done += clampf(_clip_t, 0.0, float((_clips[_clip_i] as Dictionary).get("duration", 0.0)) + GAP)
	var frac: = clampf(done / maxf(total, 0.01), 0.0, 1.0)
	if frac > 0.0:
		var y: = _button.size.y - 1.0
		_glyph.draw_line(Vector2(0.0, y), Vector2(_button.size.x * frac, y), ACCENT, 2.0)
