class_name PerfLab
extends Node










































static var enabled: = not UserArgs.args.has("--noperflab")

static var live: PerfLab = null














static var keep_screen: bool = (OS.get_name() == "Windows" or UserArgs.args.has("--labkeepvsync"))\
and not UserArgs.args.has("--oldlabvsync")
static var work_mark_on: bool = not UserArgs.args.has("--oldlabvsync")

static var vsync_turns: = 0



static var no_sight: = false
static var no_cover: = false
static var no_animation: = false
static var no_generals: = false
static var no_destruction: = false



static var no_multicore: = false




const SWITCH_LINES_CAP: = 60
static var switch_lines: = 0
static var last_switch: = {}

static var _opened_id: = ""


const READ_EVERY: = 0.5
const PILES_EVERY: = 2.0

const RING: = 240
const LIVE_SAVE_FRAMES: = 45


const TEST_SETTLE: = 8
const TEST_FRAMES: = 30
const TEST_WINDOWS: = 4
const SIM_SETTLE_S: = 0.6
const SIM_WINDOW_S: = 1.4

const BASE_S: = 4.0

const TEST_WINDOW_MAX_S: = 6.0


const VIEW_ZOOMS: = [40.0, 110.0, 176.0]
const PRESET_ZOOMS: = [110.0, 176.0]
const VIEW_RUN_S: = 1.6






const GROUPS: = [


	["THE MEN'S BODIES", [&"soldier", &"idle_anim", &"land", &"crew_pick"], [], "movement, animation, poses"], 
	["THE MEN'S MINDS", [&"brain", &"ai_queue", &"squad"], [], "sight, decisions, acting, squads"], 
	["VEHICLES AND AIRCRAFT", [&"vehicle", &"bay", &"drone", &"drone_op", &"flares", &"flak"], [], 
		"driving, guns, crews, rotors"], 
	["EFFECTS", [&"fx", &"proj", &"sparks", &"trail", &"illum", &"rope"], [], 
		"blasts, shells in the air, sparks, smoke"], 
	["THE GAME'S OWN TICK", [&"game_physics", &"game_process"], [&"idle_anim", &"ai_queue", &"fx"], 
		"the camera, the economy, the world's upkeep"], 




	[NET_WORD, [&"net", &"net_tick", &"net_join", &"net_catchup", &"nj_read"], [], 
		"sending the battle to the others, a joiner's copy of it"], 
]
const NET_WORD: = "THE NETWORK"




static var net_row_shown: = false


static func net_row(us: int = 0) -> bool:
	return us > 0 or net_row_shown or Net.role != Net.Role.OFF



static func rows_shown() -> int:
	return GROUPS.size() + 2 - (0 if net_row() else 1)

const DETAIL: = {
	"THE MEN'S BODIES": [["poses", [&"pose"]], ["animation", [&"anim", &"tree", &"animlod"]], 
		["movement", [&"body", &"slide"]], ["their ticks' effects landing", [&"land"]]], 
	"THE MEN'S MINDS": [["acting", [&"act"]], ["sight", [&"perceive", &"rays"]], ["decisions", [&"think"]], 
		["paths", [&"path"]], ["danger", [&"danger"]], ["squads", [&"squad"]]], 
	"VEHICLES AND AIRCRAFT": [["driving", [&"veh_drive", &"veh_move"]], ["plans", [&"veh_plan"]], 
		["guns", [&"veh_gun"]], ["helicopters", [&"veh_heli"]]], 
	"EFFECTS": [["shells and rockets", [&"proj"]], ["blasts", [&"explosion"]], ["blood", [&"blood"]], 
		["sparks", [&"sparks"]]], 
}



const REST_WORD: = "THE REST OF THE BATTLE"
const REST_LINE: = "the physics step, transforms, waits, everything not timed by name"
const DRAW_WORD: = "PREPARING THE DRAWING"
const DRAW_LINE: = "the CPU culling and sending the draw calls"


const SIM_SCOPES: = {
	"sight": [&"perceive", &"rays"], 
	"cover": [&"think", &"act"], 
	"animation": [&"anim", &"tree", &"pose", &"animlod"], 
	"generals": [&"mode_tick", &"idle_general"], 
	"destruction": [&"explosion_terrain", &"terrain_rebuild", &"rb_nav", &"rb_cover", &"rb_dig", 
		&"rb_trench", &"rb_stamp", &"rb_deck", &"rb_release"], 
}

var game: Game = null
var panel: PerfLabPanel = null

var off: = {}


var saving: = {}



var frame: = {}

var groups: Array = []

var detail: = {}

var piles: Array = []
var _piles_at_open: = {}


var test_phase: = ""
var test_row: = ""
var test_done: = 0
var test_total: = 0
var test_result: = {}
var _test_queue: Array = []
var _test_win: = 0
var _test_frames: = 0
var _test_settle: = 0
var _test_t: = 0.0

var _test_w: Array = []
var _test_base: = {}
var _test_paused_by_me: = false

var with_views: = not UserArgs.args.has("--pl-rowsonly")
var _view: Array = []
var _view_stage: = ""
var _view_samples: = {}
var _test_zoom_was: = -1.0
var _test_preset_was: = -1


var _keep: = {}

var _hidden: = {}

var _row_ids: = {}
var _render_was: = {}
var _plane: MeshInstance3D = null
var _hooked_added: = false


var _wall: = PackedFloat32Array()
var _sim: = PackedFloat32Array()
var _draw: = PackedFloat32Array()
var _gpu: = PackedFloat32Array()
var _ri: = 0
var _rn: = 0
var _t_iter: = 0
var _t_pre: = 0
var _t_post: = 0


var _sim_work: = -1.0
var _paced: = false
var _mark: Node = null
var _read_t: = 0.0
var _piles_t: = 0.0
var _prof_last: = {}
var _statics_last: = {}
var _frames_since: = 0
var _live_pending: Array = []
var _vp_rid: = RID()
var _headless: = false
var _test_window_age: = 0.0


var _win: = false
var _w_wall: Array = []
var _w_sim: Array = []
var _w_draw: Array = []
var _w_gpu: Array = []
var _w_prof: = {}
var _w_crew: = PackedInt64Array()





static func open_in(g: Game) -> PerfLab:
	if not enabled or g == null:
		return null
	if live != null and is_instance_valid(live):
		if live.panel != null:
			live.panel.show_panel(true)
		return live
	var lab: = PerfLab.new()
	lab.name = "PerfLab"
	lab.game = g
	g.add_child(lab)
	return lab



static func shut() -> void :
	if live != null and is_instance_valid(live):
		live.queue_free()



static func rows_off() -> int:
	return live.off.size() if live != null and is_instance_valid(live) else 0




static func mind_down() -> int:
	if live == null or not is_instance_valid(live):
		return 0
	var n: = 0
	for k in MindDials.rate:
		if k < 1.0:
			n += 1
	return n


var _arena_at_open: Node = null


func _ready() -> void :
	live = self
	process_mode = Node.PROCESS_MODE_ALWAYS
	_opened_id = "%d-%d" % [int(Time.get_unix_time_from_system()), randi() % 1000]
	_arena_at_open = game.arena
	_headless = DisplayServer.get_name() == "headless"
	_wall.resize(RING)
	_sim.resize(RING)
	_draw.resize(RING)
	_gpu.resize(RING)
	_measure_on()

	MindDials.reset()
	MindDials.begin()
	get_tree().physics_frame.connect(_on_iter_start)
	get_tree().process_frame.connect(_on_iter_start)
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	RenderingServer.frame_post_draw.connect(_on_post_draw)
	_uncap()
	if work_mark_on and not _headless:
		_mark = _WorkMark.new()
		_mark.name = "WorkMark"
		_mark.set("lab", self)
		add_child(_mark)
	_piles_at_open = _count_piles()
	_read_piles()
	panel = PerfLabPanel.new()
	panel.lab = self
	add_child(panel)
	if PlayLog.on:
		PlayLog.note("BENCH", "the performance lab opened")


func _exit_tree() -> void :
	for sig in [get_tree().physics_frame, get_tree().process_frame]:
		if (sig as Signal).is_connected(_on_iter_start):
			(sig as Signal).disconnect(_on_iter_start)
	if RenderingServer.frame_pre_draw.is_connected(_on_pre_draw):
		RenderingServer.frame_pre_draw.disconnect(_on_pre_draw)
	if RenderingServer.frame_post_draw.is_connected(_on_post_draw):
		RenderingServer.frame_post_draw.disconnect(_on_post_draw)
	_put_everything_back()
	if live == self:
		live = null


func _put_everything_back() -> void :
	if test_phase != "":
		_test_stop(false)
	for id in off.keys():
		_apply(String(id), false)
	off.clear()
	no_sight = false
	no_cover = false
	no_animation = false
	no_generals = false
	no_destruction = false
	no_multicore = false

	MindDials.reset()
	_unhook_added()
	_plane_show(false)
	_recap()
	_measure_off()






func set_off(id: String, is_off: bool, live_saving: = true) -> void :
	if is_off == off.has(id):
		return
	if is_off and not PerfLabSwitches.usable(game, id):
		return
	if live_saving and test_phase == "":
		_live_pending.append({"id": id, "off": is_off, "before": _recent(), "wait": TEST_SETTLE, "frames": 0})
	if is_off:
		off[id] = true
	else:
		off.erase(id)
	_apply(id, is_off)
	if PlayLog.on:
		PlayLog.note("BENCH", "%s %s" % [PerfLabSwitches.word_of(id), "off" if is_off else "on"])


func _apply(id: String, is_off: bool) -> void :
	match PerfLabSwitches.kind_of(id):
		PerfLabSwitches.Kind.DRAW:
			if is_off:
				_hide_row(id)
			else:
				_show_row(id)
			if id == "map" or id == "ground":
				_plane_show(off.has("map") or off.has("ground"))
		PerfLabSwitches.Kind.SIM:
			match id:
				"sight": no_sight = is_off
				"cover": no_cover = is_off
				"animation": no_animation = is_off
				"generals": no_generals = is_off
				"destruction": no_destruction = is_off
				"multicore": no_multicore = is_off

				"looks": TickCrew.looks_on = is_off or TickCrew.looks_flag
		PerfLabSwitches.Kind.RENDER:
			_render(id, is_off)
		PerfLabSwitches.Kind.UI:
			var hud = game.get("hud")
			if hud != null and is_instance_valid(hud):
				if is_off:
					_render_was["ui"] = hud.get("ui_on")
					hud.set("ui_on", false)
				elif _render_was.has("ui"):
					hud.set("ui_on", _render_was["ui"])
					_render_was.erase("ui")
		PerfLabSwitches.Kind.SOUND:
			if is_off:
				_render_was["sound"] = AudioServer.is_bus_mute(0)
				AudioServer.set_bus_mute(0, true)
			elif _render_was.has("sound"):
				AudioServer.set_bus_mute(0, bool(_render_was["sound"]))
				_render_was.erase("sound")




func _hide_row(id: String) -> void :
	var mine: Array = []
	for r in PerfLabSwitches.roots(game, id):
		var stack: Array = [r]
		while not stack.is_empty():
			var n: Node = stack.pop_back()
			if n == self:
				continue
			if _hide(n):
				mine.append(n.get_instance_id())
			stack.append_array(n.get_children())
	_row_ids[id] = mine
	_hook_added()


func _show_row(id: String) -> void :
	for iid in _row_ids.get(id, []):
		_unhide(int(iid))
	_row_ids.erase(id)
	var any_draw: = false
	for k in off:
		if PerfLabSwitches.kind_of(String(k)) == PerfLabSwitches.Kind.DRAW:
			any_draw = true
	if not any_draw:
		_unhook_added()



func _hide(n: Node) -> bool:
	var iid: = n.get_instance_id()
	if _hidden.has(iid):
		var e: Array = _hidden[iid]
		e[e.size() - 1] = int(e[e.size() - 1]) + 1
		return true
	if n is GeometryInstance3D:
		var gi: = n as GeometryInstance3D
		_hidden[iid] = [gi, 0, gi.visibility_range_begin, 1]
		gi.visibility_range_begin = PerfLabSwitches.HIDE_FAR
		return true


	return false


func _unhide(iid: int) -> void :
	if not _hidden.has(iid):
		return
	var e: Array = _hidden[iid]
	var n = e[0]
	var left: = int(e[e.size() - 1]) - 1
	if left > 0:
		e[e.size() - 1] = left
		return
	_hidden.erase(iid)
	if n == null or not is_instance_valid(n):
		return
	(n as GeometryInstance3D).visibility_range_begin = float(e[2])


func _hook_added() -> void :
	if _hooked_added:
		return
	_hooked_added = true
	get_tree().node_added.connect(_added)


func _unhook_added() -> void :
	if not _hooked_added:
		return
	_hooked_added = false
	if get_tree().node_added.is_connected(_added):
		get_tree().node_added.disconnect(_added)



func _added(n: Node) -> void :
	if not (n is GeometryInstance3D):
		return
	if game == null or not is_instance_valid(game) or not game.is_ancestor_of(n):
		return
	if n == _plane or (panel != null and panel.is_ancestor_of(n)):
		return
	for id in off:
		var sid: = String(id)
		if PerfLabSwitches.kind_of(sid) != PerfLabSwitches.Kind.DRAW:
			continue
		if PerfLabSwitches.owns(game, sid, n):
			if _hide(n):
				(_row_ids[sid] as Array).append(n.get_instance_id())




func _plane_show(on: bool) -> void :
	if on:
		if _plane != null and is_instance_valid(_plane):
			return
		var half: = 600.0
		var arena = game.get("arena")
		if arena != null and is_instance_valid(arena) and arena.get("half") != null:
			half = maxf(float(arena.get("half")) * 2.5, 300.0)
		var pm: = PlaneMesh.new()
		pm.size = Vector2(half * 2.0, half * 2.0)
		var m: = StandardMaterial3D.new()
		m.albedo_color = Color(0.46, 0.47, 0.48)
		m.roughness = 1.0
		m.metallic_specular = 0.2
		pm.material = m
		_plane = MeshInstance3D.new()
		_plane.name = "PerfLabPlane"
		_plane.mesh = pm
		_plane.position = Vector3(0.0, -0.03, 0.0)
		_plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		game.add_child(_plane)
	elif _plane != null:
		if is_instance_valid(_plane):
			_plane.queue_free()
		_plane = null




func _render(id: String, is_off: bool) -> void :
	var vp: = get_viewport()
	var env = game.get("_env")
	match id:
		"shadows":
			if is_off:
				_render_was["shadows"] = game.get("_no_sun_shadow")
				game.set("_no_sun_shadow", true)
			elif _render_was.has("shadows"):
				game.set("_no_sun_shadow", _render_was["shadows"])
				_render_was.erase("shadows")
			game.call("_apply_render_overrides")
			_reassert_render()
		"resolution":
			if is_off:
				_render_was["resolution"] = game.get("_rscale_force")
				game.set("_rscale_force", 0.5)
			elif _render_was.has("resolution"):
				game.set("_rscale_force", _render_was["resolution"])
				_render_was.erase("resolution")
			game.call("_apply_render_overrides")
			_reassert_render()
		"aa":
			if vp == null:
				return
			if is_off:
				_render_was["aa"] = [vp.msaa_3d, vp.screen_space_aa, vp.use_taa]
				vp.msaa_3d = Viewport.MSAA_DISABLED
				vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED
				vp.use_taa = false
			elif _render_was.has("aa"):
				var w: Array = _render_was["aa"]
				vp.msaa_3d = w[0]
				vp.screen_space_aa = w[1]
				vp.use_taa = w[2]
				_render_was.erase("aa")
		"post":
			var layers: Array = []
			for nm in ["FilmLook", "EdgeBokeh", "TurnBlur"]:
				var n: = game.get_node_or_null(nm)
				if n is CanvasLayer:
					layers.append(n)
			if is_off:
				var was: = {"layers": [], "env": []}
				for l in layers:
					(was.layers as Array).append([l, (l as CanvasLayer).visible])
					(l as CanvasLayer).visible = false
				if env != null:
					was.env = [env.glow_enabled, env.ssao_enabled, env.ssil_enabled, env.ssr_enabled]
				_render_was["post"] = was
				_reassert_render()
			elif _render_was.has("post"):
				var was2: Dictionary = _render_was["post"]
				for pair in was2.layers:
					if is_instance_valid(pair[0]):
						(pair[0] as CanvasLayer).visible = bool(pair[1])
				if env != null and (was2.env as Array).size() == 4:
					env.glow_enabled = was2.env[0]
					env.ssao_enabled = was2.env[1]
					env.ssil_enabled = was2.env[2]
					env.ssr_enabled = was2.env[3]
				_render_was.erase("post")
		"haze":
			if env == null:
				return
			if is_off:
				_render_was["haze"] = [env.fog_enabled, env.volumetric_fog_enabled]
				_reassert_render()
			elif _render_was.has("haze"):
				var h: Array = _render_was["haze"]
				env.fog_enabled = h[0]
				env.volumetric_fog_enabled = h[1]
				_render_was.erase("haze")
		"3d":
			if vp == null:
				return
			if is_off:
				_render_was["3d"] = vp.disable_3d
				vp.disable_3d = true
			elif _render_was.has("3d"):
				vp.disable_3d = bool(_render_was["3d"])
				_render_was.erase("3d")





func _reassert_render() -> void :
	var env = game.get("_env")
	if env == null:
		return
	if off.has("post"):
		env.glow_enabled = false
		env.ssao_enabled = false
		env.ssil_enabled = false
		env.ssr_enabled = false
	if off.has("haze"):
		env.fog_enabled = false
		env.volumetric_fog_enabled = false





func _measure_on() -> void :
	_keep["prof_on"] = game._prof_on
	_keep["prof_statics"] = Game.prof_statics
	_keep["pose_measure"] = SoldierPose.measure
	_keep["sparks_measure"] = RicochetFX.measure
	_keep["bay_measure"] = TroopBay.measure
	_keep["rope_measure"] = RopeLine.measure
	game._prof_on = true
	Game.prof_statics = true
	SoldierPose.measure = true
	RicochetFX.measure = true
	TroopBay.measure = true
	RopeLine.measure = true
	var vp: = get_viewport()
	if vp != null:
		_vp_rid = vp.get_viewport_rid()
		RenderingServer.viewport_set_measure_render_time(_vp_rid, true)
	_prof_last = game._prof.duplicate()
	_statics_last = _statics()


func _measure_off() -> void :
	if game != null and is_instance_valid(game) and _keep.has("prof_on"):
		game._prof_on = bool(_keep["prof_on"])
	if _keep.has("prof_statics"):
		Game.prof_statics = bool(_keep["prof_statics"])
		SoldierPose.measure = bool(_keep["pose_measure"])
		RicochetFX.measure = bool(_keep["sparks_measure"])
		TroopBay.measure = bool(_keep["bay_measure"])
		RopeLine.measure = bool(_keep["rope_measure"])


	_keep.erase("prof_on")






func _uncap() -> void :
	var q = game.get("quality")
	if q == null:
		return
	_keep["fps_cap"] = q.fps_cap
	_keep["vsync"] = q.vsync
	_keep["max_fps"] = Engine.max_fps
	q.fps_cap = 0
	Engine.max_fps = 0
	if keep_screen:
		_paced = bool(q.vsync) and not _headless
		return
	q.vsync = false
	if DisplayServer.get_name() != "headless":
		_keep["vsync_mode"] = DisplayServer.window_get_vsync_mode()
		if int(_keep["vsync_mode"]) != DisplayServer.VSYNC_DISABLED:

			WindowKeeper.change_screen( func() -> void : DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED), 
				"V-Sync off for the lab")
			vsync_turns += 1


func _recap() -> void :
	var q = game.get("quality") if game != null and is_instance_valid(game) else null
	if q == null or not _keep.has("fps_cap"):
		return

	if int(q.fps_cap) == 0:
		q.fps_cap = int(_keep["fps_cap"])
	if not bool(q.vsync):
		q.vsync = bool(_keep["vsync"])
	Engine.max_fps = FramePacer.engine_cap(q.fps_cap, q.vsync)
	if _keep.has("vsync_mode") and DisplayServer.get_name() != "headless":
		var back: = int(_keep["vsync_mode"]) as DisplayServer.VSyncMode
		if DisplayServer.window_get_vsync_mode() != back:
			WindowKeeper.change_screen( func() -> void : DisplayServer.window_set_vsync_mode(back), "V-Sync back after the lab")
			vsync_turns += 1
	_keep.erase("fps_cap")
	_keep.erase("vsync_mode")
	_paced = false


static func _statics() -> Dictionary:
	return {&"pose": SoldierPose.solve_usec, &"sparks": RicochetFX.tick_usec, &"drone": FPVDrone.tick_usec, 
		&"drone_op": DroneOperator.tick_usec, &"bay": TroopBay.tick_usec, &"rope": RopeLine.tick_usec, 
		&"trail": SmokeRibbon.tick_usec, &"flares": HeliFlares.tick_usec, &"flak": FlakShells.tick_usec, 
		&"illum": IllumFlare.tick_usec, &"proj": Game.proj_usec}









func _on_iter_start() -> void :
	if _t_iter == 0:
		_t_iter = Time.get_ticks_usec()


func _on_pre_draw() -> void :
	_t_pre = Time.get_ticks_usec()


func _on_post_draw() -> void :
	var now: = Time.get_ticks_usec()
	var wall: = float(now - _t_post) * 0.001 if _t_post > 0 else 0.0
	_t_post = now
	var sim: = 0.0
	if _mark != null:


		sim = maxf(_sim_work, 0.0)
	else:
		sim = float(_t_pre - _t_iter) * 0.001 if _t_iter > 0 and _t_pre >= _t_iter else 0.0
		_t_iter = 0
	if wall <= 0.0:
		return
	var draw: = 0.0
	var gpu: = 0.0
	if _vp_rid.is_valid():
		draw = RenderThread.render_time_cpu(_vp_rid)
		gpu = RenderThread.render_time_gpu(_vp_rid)
	_sample(wall, sim, draw, gpu)




func _work_done() -> void :
	if _t_iter > 0:
		_sim_work = float(Time.get_ticks_usec() - _t_iter) * 0.001
	_t_iter = 0





class _WorkMark extends Node:
	var lab = null

	func _ready() -> void :
		process_mode = Node.PROCESS_MODE_ALWAYS
		process_priority = 2147483647

	func _process(_delta: float) -> void :
		_stamp.call_deferred()

	func _stamp() -> void :
		if lab != null and is_instance_valid(lab):
			lab._work_done()



func _sample(wall: float, sim: float, draw: float, gpu: float) -> void :
	_wall[_ri] = wall
	_sim[_ri] = sim
	_draw[_ri] = draw
	_gpu[_ri] = gpu
	_ri = (_ri + 1) % RING
	_rn = mini(_rn + 1, RING)
	_frames_since += 1
	if test_phase != "":
		_test_sample(wall, sim, draw, gpu)
	if _win and not get_tree().paused:
		_w_wall.append(wall)
		_w_sim.append(sim)
		_w_draw.append(draw)
		_w_gpu.append(gpu)


func _process(_delta: float) -> void :

	if game == null or not is_instance_valid(game) or game.arena != _arena_at_open or game.tester_menu != null:
		queue_free()
		return
	var dt: = maxf(_delta, 0.0)


	if _headless:
		var now: = Time.get_ticks_usec()
		if _t_post > 0:
			var w: = float(now - _t_post) * 0.001
			_sample(w, w, 0.0, 0.0)
		_t_post = now
	if test_phase != "":
		_test_window_age += dt


		if test_phase == "draw" and _test_window_age > TEST_WINDOW_MAX_S:
			_test_window_done()
		_test_tick(dt)
	else:
		_live_savings()
	_read_t -= dt
	if _read_t <= 0.0:
		_read_t = READ_EVERY
		_read_frame()
		_read_groups()
		_reassert_render()
		_prune()
		if panel != null:
			panel.refresh()
	_piles_t -= dt
	if _piles_t <= 0.0:
		_piles_t = PILES_EVERY
		_read_piles()


func _read_frame() -> void :

	if keep_screen and not _headless:
		var q = game.get("quality")
		_paced = q != null and bool(q.vsync)
	var n: = maxi(_rn, 1)
	var recent: = mini(n, 60)
	frame = {"fps": Engine.get_frames_per_second(), "ms": _median(_last(_wall, recent)), 
		"p95": _pct(_last(_wall, n), 0.95), "worst": _pct(_last(_wall, n), 1.0), 
		"sim": _median(_last(_sim, recent)), "draw": _median(_last(_draw, recent)), 
		"gpu": _median(_last(_gpu, recent)), 
		"draws": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), 
		"prims": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)), 
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)), 
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), 
		"vram": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0}
	frame["bound"] = bound(frame)





static func bound(f: Dictionary) -> String:
	var ms: = float(f.get("ms", 0.0))
	var sim: = float(f.get("sim", 0.0))
	var draw: = float(f.get("draw", 0.0))
	var gpu: = float(f.get("gpu", 0.0))
	if ms <= 0.0:
		return "?"
	var cpu: = sim + draw
	if gpu > 0.05 and gpu >= cpu * 1.05:
		return "gpu"
	if gpu > 0.05 or cpu >= ms * 0.75:
		return "battle" if sim >= draw else "drawing"
	return "display"


static func _bound_word(b: String) -> String:
	match b:
		"battle":
			return "the CPU: the battle itself"
		"drawing":
			return "the CPU: preparing the drawing"
		"gpu":
			return "the GPU: the drawing"
		"display":
			return "the GPU or the screen (the CPU has room)"
	return "nothing told apart yet"



func _read_groups() -> void :
	var d: = _prof_delta(true)
	var frames: = maxi(_frames_since, 1)
	_frames_since = 0
	var both: = split(d, frames, float(frame.get("sim", 0.0)), float(frame.get("draw", 0.0)))
	groups = both[0]
	detail = both[1]

	if MindDials.on:
		MindDials.read(d, frames, game)





static func split(d: Dictionary, frames: int, sim_ms: float, draw_ms: float) -> Array:
	var per: = 0.001 / float(maxi(frames, 1))
	var out: Array = []
	var dt: = {}
	var scoped: = 0.0
	for g in GROUPS:
		var us: = 0
		for k in g[1]:
			us += int(d.get(k, 0))
		for k in g[2]:
			us -= int(d.get(k, 0))
		var ms: = maxf(float(us) * per, 0.0)
		scoped += ms
		if String(g[0]) == NET_WORD and not net_row(us):
			continue
		out.append([String(g[0]), ms, String(g[3])])
		var lines: Array = []
		for row in DETAIL.get(String(g[0]), []):
			var us2: = 0
			for k in row[1]:
				us2 += int(d.get(k, 0))
			if us2 > 0:
				lines.append([String(row[0]), float(us2) * per])
		dt[String(g[0])] = lines
	out.append([REST_WORD, maxf(sim_ms - scoped, 0.0), REST_LINE])
	out.append([DRAW_WORD, draw_ms, DRAW_LINE])
	return [out, dt]






const SENT_SCOPES: Array[StringName] = [&"tick_crew", &"crew", &"idle_anim", &"anim", &"pose", &"ai_queue", &"perceive", 
	&"think", &"path", &"act", &"squad", &"soldier", &"brain", &"body", &"game_physics", &"game_process", &"vehicle", &"fx", 

	&"sq_radio", &"sq_supp", &"sq_assign", &"sq_tactic", &"sq_command", &"sq_drill", 

	&"owed_pose", 


	&"land", &"crew_pick", 

	&"net", &"net_tick", &"net_join", &"nj_events", &"nj_men", &"nj_parts", 

	&"nj_read"]


static func scopes_of(d: Dictionary, frames: int) -> Dictionary:
	var per: = 0.001 / float(maxi(frames, 1))
	var out: = {}
	for k in SENT_SCOPES:
		var us: = int(d.get(k, 0))
		if us > 0:
			out[String(k)] = snappedf(float(us) * per, 0.01)
	return out









const TOP_SENT: = 12
const TOP_MIN_MS: = 0.15
const TOP_SKIP: Array[StringName] = [&"body", &"slide", &"tree", &"animlod", &"rays", &"bodyrig", &"gunmount", &"prof_marks"]
const TOP_SKIP_PREFIX: = ["veh_", "sq_", "sqa_", "crew"]


static func top_scopes(d: Dictionary, frames: int) -> Dictionary:
	var per: = 0.001 / float(maxi(frames, 1))
	var rows: Array = []
	for k in d:
		var name: = String(k)
		if SENT_SCOPES.has(k) or TOP_SKIP.has(k):
			continue
		var skip: = false
		for pre in TOP_SKIP_PREFIX:
			if name.begins_with(pre):
				skip = true
				break
		if skip:
			continue
		var ms: = float(int(d[k])) * per
		if ms >= TOP_MIN_MS:
			rows.append([ms, name])
	rows.sort_custom( func(a, b): return a[0] > b[0])
	var out: = {}
	for i in mini(rows.size(), TOP_SENT):
		out[String(rows[i][1])] = snappedf(float(rows[i][0]), 0.01)
	return out




static func crew_now() -> PackedInt64Array:
	return PackedInt64Array([TickCrew.phases, TickCrew.ticked, TickCrew.minds, TickCrew.looks, TickCrew.look_phases, 
		PoseCrew.passes, PoseCrew.crewed, Soldier.skel_stuck, Soldier.skel_kicks, TickCrew.owed_served])


static func crew_stats(since: PackedInt64Array, into: Dictionary) -> void :
	var now: = crew_now()
	if since.size() != now.size():
		return
	into["threads"] = OS.get_processor_count()



	if NetPack.trials > 0:
		into["np_pool"] = 1 if NetPack.use_pool else 0
		into["np_p"] = NetPack.trial_pool_us / NetPack.TRY
		into["np_l"] = NetPack.trial_loop_us / NetPack.TRY
	if NetUnpack.trials > 0:
		into["nu_pool"] = 1 if NetUnpack.use_pool else 0
		into["nu_p"] = NetUnpack.trial_pool_us / NetUnpack.TRY
		into["nu_l"] = NetUnpack.trial_loop_us / NetUnpack.TRY
	into["crew_phases"] = int(now[0] - since[0])
	into["crew_bodies"] = int(now[1] - since[1])
	into["crew_minds"] = int(now[2] - since[2])
	into["crew_looks"] = int(now[3] - since[3])
	into["crew_look_phases"] = int(now[4] - since[4])
	into["pose_passes"] = int(now[5] - since[5])
	into["pose_poses"] = int(now[6] - since[6])


	into["skel_stuck"] = int(now[7] - since[7])
	into["skel_kicks"] = int(now[8] - since[8])

	into["owed_poses"] = int(now[9] - since[9])



static func prof_snapshot(g: Game) -> Dictionary:
	var now: Dictionary = g._prof.duplicate()
	var st: = _statics()
	for k in st:
		now[k] = int(now.get(k, 0)) + int(st[k])
	return now




static func prof_diff(now: Dictionary, base: Dictionary) -> Dictionary:
	var d: = {}
	for k in now:
		var was: = int(base.get(k, 0))
		var v: = int(now[k])
		d[k] = v - was if v >= was else v
	return d





func _prof_delta(advance: bool, since: Dictionary = {}) -> Dictionary:
	var now: Dictionary = game._prof.duplicate()
	var st: = _statics()
	for k in st:
		now[k] = int(now.get(k, 0)) + int(st[k])
	var base: Dictionary = since if not since.is_empty() else _prof_last
	var d: = {}
	for k in now:
		var was: = int(base.get(k, 0))
		var v: = int(now[k])
		d[k] = v - was if v >= was else v
	if advance:
		_prof_last = now
	return d



func _prof_now() -> Dictionary:
	var now: Dictionary = game._prof.duplicate()
	var st: = _statics()
	for k in st:
		now[k] = int(now.get(k, 0)) + int(st[k])
	return now


func _prune() -> void :
	var gone: Array = []
	for iid in _hidden:
		var e: Array = _hidden[iid]
		if e[0] == null or not is_instance_valid(e[0]):
			gone.append(iid)
	for iid in gone:
		_hidden.erase(iid)




func _live_savings() -> void :
	if _live_pending.is_empty():
		return
	var keep: Array = []
	for p in _live_pending:
		if int(p.wait) > 0:
			p.wait = int(p.wait) - 1
			keep.append(p)
			continue
		p.frames = int(p.frames) + 1
		if int(p.frames) < LIVE_SAVE_FRAMES:
			keep.append(p)
			continue
		var after: = _recent()
		var sign: = 1.0 if bool(p.off) else -1.0
		var before: Dictionary = p.before
		var r: = {"how": "live", "at": Time.get_ticks_msec()}
		for k in ["wall", "sim", "draw", "gpu"]:
			r[k] = (float(before[k]) - float(after[k])) * sign
		r["ms"] = _headline(String(p.id), r, {})
		saving[String(p.id)] = r
		_send_switch(p, before, after, r)
	_live_pending = keep





func _send_switch(p: Dictionary, before: Dictionary, after: Dictionary, r: Dictionary) -> void :
	if switch_lines >= SWITCH_LINES_CAP:
		return
	switch_lines += 1
	var id: = String(p.id)
	var word: = PerfLabSwitches.word_of(id)
	var men: = 0
	for sv in game.soldiers:
		if is_instance_valid(sv) and not sv.dead:
			men += 1
	var hulls: = 0
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead:
			hulls += 1
	var others: = PackedStringArray()
	for k in off:
		if String(k) != id:
			others.append(String(k))
	var attrs: = {"row": id, "word": word, "off": bool(p.off), "saving_ms": snappedf(float(r.ms), 0.01), 
		"before_ms": snappedf(float(before.wall), 0.01), "after_ms": snappedf(float(after.wall), 0.01), 
		"before_sim_ms": snappedf(float(before.sim), 0.01), "after_sim_ms": snappedf(float(after.sim), 0.01), 
		"before_draw_ms": snappedf(float(before.draw), 0.01), "after_draw_ms": snappedf(float(after.draw), 0.01), 
		"before_gpu_ms": snappedf(float(before.gpu), 0.01), "after_gpu_ms": snappedf(float(after.gpu), 0.01), 
		"others_off": ",".join(others), "men": men, "hulls": hulls, "zoom": roundi(game._zoom_to), 
		"net": Net.role, "lab": _opened_id, "benchmark": Benchmark.active, "battle": BenchBattles.current, 
		"match_s": int(game._round_t)}
	var words: = "%s %s · about %s · the frame %.1f -> %.1f ms · %d men %d hulls" % [word, 
		"off" if bool(p.off) else "back on", PerfLabPanel.ms_word(float(r.ms)), float(before.wall), float(after.wall), 
		men, hulls]
	attrs["sent"] = SentryReport.bench_line("switch", words, attrs)
	last_switch = attrs
	if PlayLog.on:
		PlayLog.note("BENCH", "switch " + words)



func _recent() -> Dictionary:
	var n: = mini(LIVE_SAVE_FRAMES, maxi(_rn, 1))
	return {"wall": _median(_last(_wall, n)), "sim": _median(_last(_sim, n)), 
		"draw": _median(_last(_draw, n)), "gpu": _median(_last(_gpu, n))}






static func _headline(id: String, r: Dictionary, own: Dictionary) -> float:
	match PerfLabSwitches.kind_of(id):
		PerfLabSwitches.Kind.SIM:
			if own.has("ms"):
				return float(own.ms)
			return float(r.get("sim", 0.0))
		PerfLabSwitches.Kind.UI, PerfLabSwitches.Kind.SOUND:
			return float(r.get("sim", 0.0)) + float(r.get("draw", 0.0)) + float(r.get("gpu", 0.0))
	var drawing: = float(r.get("draw", 0.0)) + float(r.get("gpu", 0.0))

	if live != null and live._paced and float(live.frame.get("gpu", 0.0)) > 0.05:
		return drawing
	return maxf(drawing, float(r.get("wall", 0.0)))




func _count_piles() -> Dictionary:
	var c: = {"men": 0, "bodies": 0, "hulls": 0, "wrecks": 0}
	for s in game.get("soldiers"):
		if is_instance_valid(s):
			if s.dead:
				c.bodies += 1
			else:
				c.men += 1
	for v in game.get("vehicles"):
		if is_instance_valid(v):
			if v.dead:
				c.wrecks += 1
			else:
				c.hulls += 1
	c["nodes"] = int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	c["objects"] = int(Performance.get_monitor(Performance.OBJECT_COUNT))
	var arena = game.get("arena")
	if arena != null and is_instance_valid(arena):
		c["boxes"] = (arena.get("boxes") as Array).size()
		var cr = arena.get("craters")
		if cr != null:
			c["craters"] = int(cr.get("count"))
		var bl = arena.get("blood")
		if bl != null:
			c["blood"] = int(bl.get("count"))
	var cv = game.get("cover")
	if cv != null and is_instance_valid(cv):
		c["cover"] = (cv.get("points") as Array).size()
	var net = game.get("supply")
	if net != null and is_instance_valid(net):
		var b: = 0
		var sh: = 0
		for f in net.get("fobs"):
			if is_instance_valid(f) and bool(f.get("built")):
				b += 1
		for f in net.get("facilities"):
			if is_instance_valid(f) and bool(f.get("built")):
				sh += 1
		c["bases"] = b
		c["sheds"] = sh
	c["fx"] = _fx_live()
	return c



func _fx_live() -> int:
	var fx = game.get("_fx")
	if fx == null or not is_instance_valid(fx):
		return 0
	var n: = 0
	var stack: Array = [fx]
	while not stack.is_empty():
		var x: Node = stack.pop_back()
		if x is GeometryInstance3D and (x as GeometryInstance3D).is_visible_in_tree():
			n += 1
		stack.append_array(x.get_children())
	return n


const PILE_WORDS: = [["men", "men on their feet"], ["bodies", "men down or dead"], ["hulls", "vehicles"], 
	["wrecks", "wrecks"], ["bases", "bases"], ["sheds", "sheds"], ["boxes", "map pieces (walls, boxes)"], 
	["cover", "cover spots"], ["craters", "craters"], ["blood", "blood marks"], ["fx", "effects drawn"], 
	["nodes", "scene nodes"], ["objects", "objects"]]


func _read_piles() -> void :
	var now: = _count_piles()
	var out: Array = []
	for w in PILE_WORDS:
		var k: = String(w[0])
		if now.has(k):
			out.append([String(w[1]), int(now[k]), int(_piles_at_open.get(k, now[k]))])
	piles = out






func test_start(rows: Array = [], views: = -1) -> void :
	if test_phase != "":
		return
	var draw_rows: Array = []
	var sim_rows: Array = []
	for r in PerfLabSwitches.ALL:
		var id: = String(r[0])
		if not rows.is_empty() and not rows.has(id):
			continue
		if off.has(id) or not PerfLabSwitches.usable(game, id):
			continue
		if int(r[3]) == PerfLabSwitches.Kind.SIM:
			sim_rows.append(id)
		else:
			draw_rows.append(id)

	for r in PerfLabSwitches.TEST_ONLY:
		var hid: = String(r[0])
		if (rows.is_empty() or rows.has(hid)) and not off.has(hid) and PerfLabSwitches.usable(game, hid):
			sim_rows.append(hid)
	_test_queue = []





	var do_views: = (rows.is_empty() and with_views) if views < 0 else views > 0
	_test_zoom_was = game._zoom_to
	_test_preset_was = int(game.quality.preset)
	if do_views:
		for id in off.keys():
			set_off(String(id), false, false)
		for z in VIEW_ZOOMS:
			_test_queue.append(["view", "zoom", float(z), -1])
		for pr in range(int(TesterMenu.FIRST_PRESET), mini(int(Quality.Preset.ULTRA), int(TesterMenu.LAST_PRESET)) + 1):
			for z in PRESET_ZOOMS:
				_test_queue.append(["view", "preset", float(z), pr])
		_test_queue.append(["view", "restore", _test_zoom_was, _test_preset_was])
	for id in draw_rows:
		_test_queue.append(["draw", id])
	for id in sim_rows:
		_test_queue.append(["sim", id])
	test_total = _test_queue.size()
	test_done = 0
	test_result = {"rows": {}, "views": [], "started_ms": Time.get_ticks_msec(), "whole": do_views}
	test_phase = "base"
	test_row = ""
	_test_t = BASE_S
	_test_base = {"wall": [], "sim": [], "draw": [], "gpu": []}
	if PlayLog.on:
		PlayLog.note("BENCH", "THE TEST started: %d rows" % test_total)



func test_stop() -> void :
	_test_stop(true)


func _test_stop(report: bool) -> void :
	_minds_hold(false)
	if test_row != "" and off.has(test_row):
		off.erase(test_row)
		_apply(test_row, false)
	if test_phase == "view" or (test_result.get("whole", false) and _test_preset_was >= 0):
		_views_put_back()
	test_row = ""
	if _test_paused_by_me:
		get_tree().paused = false
		_test_paused_by_me = false
	var was: = test_phase
	test_phase = ""
	if report and was != "" and not (test_result.get("rows", {}) as Dictionary).is_empty():
		_test_report(true)



var _minds_held: = false
var _minds_was: = true


func _minds_hold(hold: bool) -> void :
	if hold == _minds_held:
		return
	_minds_held = hold
	if hold:
		_minds_was = TickCrew.minds_on
		TickCrew.minds_on = false
	else:
		TickCrew.minds_on = _minds_was



func _test_sample(wall: float, sim: float, draw: float, gpu: float) -> void :
	if test_phase == "base":
		(_test_base.wall as Array).append(wall)
		(_test_base.sim as Array).append(sim)
		(_test_base.draw as Array).append(draw)
		(_test_base.gpu as Array).append(gpu)
		return
	if test_phase == "view":
		_view_sample(wall, draw, gpu)
		return
	if test_row == "" or _test_win >= _test_w.size():
		return

	if test_phase == "sim" and get_tree().paused:
		return
	if test_phase == "draw":
		if _test_settle > 0:
			_test_settle -= 1
			if _test_settle == 0:
				(_test_w[_test_win] as Dictionary).prof0 = _prof_now()
			return
	elif _test_t > SIM_WINDOW_S:
		return
	var w: Dictionary = _test_w[_test_win]
	if w.prof0.is_empty():
		w.prof0 = _prof_now()
	(w.wall as Array).append(wall)
	(w.sim as Array).append(sim)
	(w.draw as Array).append(draw)
	(w.gpu as Array).append(gpu)
	w.frames = int(w.frames) + 1
	if test_phase == "draw" and int(w.frames) >= TEST_FRAMES:
		_test_window_done()



func _test_tick(dt: float) -> void :
	match test_phase:
		"base":
			_test_t -= dt
			if _test_t <= 0.0:
				test_result["frame_ms"] = _median(_test_base.wall)
				test_result["p95_ms"] = _pct(_test_base.wall, 0.95)
				test_result["sim_ms"] = _median(_test_base.sim)
				test_result["draw_ms"] = _median(_test_base.draw)
				test_result["gpu_ms"] = _median(_test_base.gpu)
				test_result["groups"] = groups.duplicate(true)
				_test_next()
		"sim":
			if get_tree().paused:
				return
			_test_t -= dt
			if _test_t <= 0.0:
				_test_window_done()
		"view":


			if _view_stage == "run":
				_test_t -= dt
				if _test_t <= 0.0:
					if Net.role == Net.Role.OFF and not get_tree().paused:
						get_tree().paused = true
						_test_paused_by_me = true
					_view_stage = "settle"
					_test_settle = TEST_SETTLE


func _test_next() -> void :
	if test_row != "" and off.has(test_row):
		off.erase(test_row)
		_apply(test_row, false)
	test_row = ""
	_minds_hold(false)
	if _test_queue.is_empty():
		if _test_paused_by_me:
			get_tree().paused = false
			_test_paused_by_me = false
		test_phase = ""
		_test_report(false)
		return
	var next: Array = _test_queue.pop_front()
	test_phase = String(next[0])
	if test_phase == "view":
		_view_begin(next)
		return
	test_row = String(next[1])
	_test_settle = TEST_SETTLE





	_minds_hold(test_phase == "sim" and (test_row == "sight" or test_row == "cover"))

	var can_pause: = Net.role == Net.Role.OFF
	if test_phase == "draw" and can_pause and not get_tree().paused:
		get_tree().paused = true
		_test_paused_by_me = true
		_test_settle = TEST_SETTLE * 3
	elif test_phase == "sim" and _test_paused_by_me:
		get_tree().paused = false
		_test_paused_by_me = false
	_test_win = 0
	_test_t = SIM_SETTLE_S + SIM_WINDOW_S
	_test_window_age = 0.0
	_test_w = []
	for i in TEST_WINDOWS:
		_test_w.append({"wall": [], "sim": [], "draw": [], "gpu": [], "prof0": {}, "prof1": {}, "frames": 0})






func _view_begin(v: Array) -> void :
	_view = v
	test_row = String(v[1])
	var z: = clampf(float(v[2]), Game.ZOOM_MIN, game.zoom_max())
	game._zoom_to = z
	game._cam_zoom = z
	var pr: = int(v[3])
	if pr >= 0 and pr != int(game.quality.preset):
		_apply_preset(pr)
	if _test_paused_by_me:
		get_tree().paused = false
		_test_paused_by_me = false
	_view_stage = "run"
	_view_samples = {"wall": [], "draw": [], "gpu": []}
	_test_t = VIEW_RUN_S if String(v[1]) != "restore" else 1.0
	_test_window_age = 0.0


func _apply_preset(pr: int) -> void :
	SentryReport.preset_switch_ms = Time.get_ticks_msec()
	var q: Quality = game.quality
	q.preset = clampi(pr, 0, Quality.LEVELS - 1)
	q.apply(get_viewport())
	game._apply_fx_quality()
	game._apply_render_overrides()
	game._release_fx_for_tier(q.preset)

	q.fps_cap = 0
	q.vsync = false
	Engine.max_fps = 0


func _view_sample(wall: float, draw: float, gpu: float) -> void :
	if _view_stage == "settle":
		_test_settle -= 1
		if _test_settle <= 0:
			_view_stage = "measure"
		return
	if _view_stage != "measure":
		return
	(_view_samples.wall as Array).append(wall)
	(_view_samples.draw as Array).append(draw)
	(_view_samples.gpu as Array).append(gpu)
	if (_view_samples.wall as Array).size() >= TEST_FRAMES:
		_view_done()


func _view_done() -> void :
	var kind: = String(_view[1])
	if kind != "restore":
		var vp: = get_viewport()
		var r: = {"kind": kind, "zoom": snappedf(float(_view[2]), 0.1), 
			"preset": String(Quality.PRESET_NAME[clampi(int(game.quality.preset), 0, Quality.PRESET_NAME.size() - 1)]), 
			"wall": _median(_view_samples.wall), "draw": _median(_view_samples.draw), "gpu": _median(_view_samples.gpu), 
			"draws": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), 
			"prims": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)), 
			"vram": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0, 
			"px": Quality.target_px(vp) if vp != null else Vector2i.ZERO}
		(test_result.views as Array).append(r)
	_view_stage = ""
	test_done += 1
	_test_next()



func _views_put_back() -> void :
	if _test_preset_was >= 0 and int(game.quality.preset) != _test_preset_was:
		_apply_preset(_test_preset_was)
	if _test_zoom_was > 0.0:
		game._zoom_to = _test_zoom_was


func _test_switch_for(win: int) -> void :
	var want_off: = win % 2 == 1
	if want_off != off.has(test_row):
		if want_off:
			off[test_row] = true
		else:
			off.erase(test_row)
		_apply(test_row, want_off)


func _test_window_done() -> void :
	(_test_w[_test_win] as Dictionary).prof1 = _prof_now()
	_test_win += 1
	if _test_win >= TEST_WINDOWS:
		_test_row_done()
		return
	_test_switch_for(_test_win)
	_test_settle = TEST_SETTLE
	_test_t = SIM_SETTLE_S + SIM_WINDOW_S
	_test_window_age = 0.0



func _test_row_done() -> void :
	var r: = {"how": "test", "at": Time.get_ticks_msec(), "paused": test_phase == "draw" and _test_paused_by_me}
	var sums: = {"wall": 0.0, "sim": 0.0, "draw": 0.0, "gpu": 0.0}
	var own_sum: = 0.0
	var pairs: = 0
	var scopes: Array = SIM_SCOPES.get(test_row, [])
	for k in [0, 2]:
		var on_w: Dictionary = _test_w[k]
		var off_w: Dictionary = _test_w[k + 1]
		if (on_w.wall as Array).is_empty() or (off_w.wall as Array).is_empty():
			continue
		for key in sums:
			sums[key] = float(sums[key]) + _median(on_w[key]) - _median(off_w[key])
		if not scopes.is_empty():
			own_sum += _scope_ms(on_w, scopes) - _scope_ms(off_w, scopes)
		pairs += 1
	if pairs > 0:
		for key in sums:
			r[key] = float(sums[key]) / pairs
		var own: = {}
		if not scopes.is_empty():
			own["ms"] = own_sum / pairs
			r["own"] = own.ms
		r["on_ms"] = _median((_test_w[0] as Dictionary).wall)
		r["ms"] = _headline(test_row, r, own)
		saving[test_row] = r
		(test_result.rows as Dictionary)[test_row] = r
	test_done += 1
	_test_next()



func _scope_ms(w: Dictionary, scopes: Array) -> float:
	var p0: Dictionary = w.prof0
	var p1: Dictionary = w.prof1
	if p0.is_empty() or p1.is_empty() or int(w.frames) <= 0:
		return 0.0
	var us: = 0
	for k in scopes:
		var a: = int(p0.get(k, 0))
		var b: = int(p1.get(k, 0))
		us += b - a if b >= a else b
	return float(us) * 0.001 / float(w.frames)



func _test_report(cut_short: bool) -> void :
	var rows: Dictionary = test_result.get("rows", {})
	var ranked: Array = []
	for id in rows:

		if PerfLabSwitches.hidden(String(id)):
			continue
		ranked.append([String(id), float((rows[id] as Dictionary).ms)])
	ranked.sort_custom( func(a, b): return a[1] > b[1])
	test_result["ranked"] = ranked
	test_result["cut_short"] = cut_short
	test_result["bound"] = bound({"ms": test_result.get("frame_ms", 0.0), "sim": test_result.get("sim_ms", 0.0), 
		"draw": test_result.get("draw_ms", 0.0), "gpu": test_result.get("gpu_ms", 0.0)})
	test_result["machine"] = machine()
	var counted: = _count_piles()
	test_result["men"] = int(counted.men)
	test_result["hulls"] = int(counted.hulls)
	var words: = PackedStringArray()
	for r in ranked.slice(0, 8):
		words.append("%s %.1f ms" % [PerfLabSwitches.word_of(String(r[0])), float(r[1])])
	var ms: = float(test_result.get("frame_ms", 0.0))
	var gpu: = float(test_result.get("gpu_ms", 0.0))
	var line: = "THE TEST%s: %.1f ms a frame (%.0f fps), the battle %.1f ms, drawing %.1f ms, GPU %s, held up by %s  |  %s  |  %s" % [
		" (stopped early)" if cut_short else "", ms, 1000.0 / maxf(ms, 0.001), float(test_result.get("sim_ms", 0.0)), 
		float(test_result.get("draw_ms", 0.0)), "%.1f ms" % gpu if gpu > 0.05 else "not timed", 
		_bound_word(String(test_result.bound)), "  ".join(words), String(test_result.machine)]
	if PlayLog.on:
		PlayLog.note("BENCH", line)
	var attrs: = {"frame_ms": ms, "p95_ms": float(test_result.get("p95_ms", 0.0)), 
		"sim_ms": float(test_result.get("sim_ms", 0.0)), "draw_ms": float(test_result.get("draw_ms", 0.0)), 
		"gpu_ms": gpu, "bound": String(test_result.bound), "men": int(test_result.men), "hulls": int(test_result.hulls), 
		"rows": rows.size(), "cut_short": cut_short, "benchmark": Benchmark.active, "vsync": _paced, 
		"preset": int(game.quality.preset) if game.quality != null else -1}
	for id in rows:
		var rr: Dictionary = rows[id]
		attrs["s_" + String(id)] = snappedf(float(rr.ms), 0.01)
		attrs["w_" + String(id)] = snappedf(float(rr.get("wall", 0.0)), 0.01)
	for g in test_result.get("groups", []):
		attrs["g_" + String(g[0]).to_lower().replace("'", "").replace(" ", "_")] = snappedf(float(g[1]), 0.01)


	var check_id: = "%d-%04d" % [int(Time.get_unix_time_from_system()), randi() % 10000]
	attrs["check"] = check_id
	var sent_views: = 0
	for v in test_result.get("views", []):
		var vr: Dictionary = v
		var cost: = view_cost(vr)
		var key: = "%s_%d" % [String(vr.preset).to_lower().replace(" ", "_"), roundi(float(vr.zoom))]
		attrs[("p_" if String(vr.kind) == "preset" else "z_") + key] = snappedf(cost, 0.01)
		var vwords: = "%s at zoom %d: drawing %.1f ms%s, %s draws, %.1f M triangles" % [String(vr.preset), 
			roundi(float(vr.zoom)), cost, " (GPU %.1f)" % float(vr.gpu) if float(vr.gpu) > 0.05 else "", 
			PerfLabPanel.thousands(int(vr.draws)), float(vr.prims) / 1000000.0]
		if PlayLog.on:
			PlayLog.note("BENCH", "%s %s" % [String(vr.kind), vwords])
		var px: Vector2i = vr.px
		if SentryReport.bench_line(String(vr.kind), vwords, {"check": check_id, "kind": String(vr.kind), 
				"preset": String(vr.preset), "zoom": float(vr.zoom), "cost_ms": snappedf(cost, 0.01), 
				"wall_ms": snappedf(float(vr.wall), 0.01), "draw_ms": snappedf(float(vr.draw), 0.01), 
				"gpu_ms": snappedf(float(vr.gpu), 0.01), "draws": int(vr.draws), "prims": int(vr.prims), 
				"vram_mb": roundi(float(vr.vram)), "px_w": px.x, "px_h": px.y, "benchmark": Benchmark.active}):
			sent_views += 1
	test_result["sent"] = SentryReport.bench(line, attrs)
	test_result["sent_views"] = sent_views
	if panel != null:
		panel.refresh()




static func view_cost(v: Dictionary) -> float:
	var gpu: = float(v.get("gpu", 0.0))
	if gpu > 0.05:
		return float(v.get("draw", 0.0)) + gpu
	return float(v.get("wall", 0.0))




func machine() -> String:
	var parts: = PackedStringArray()
	parts.append(OS.get_processor_name())
	parts.append(RenderingServer.get_video_adapter_name())
	var vp: = get_viewport()
	if vp != null:
		var px: = Quality.target_px(vp)
		parts.append("%dx%d" % [px.x, px.y])
	var q = game.get("quality")
	if q != null:
		parts.append(String(Quality.PRESET_NAME[clampi(int(q.preset), 0, Quality.PRESET_NAME.size() - 1)]))
	if _paced:
		parts.append("VSYNC")
	return " · ".join(parts)




func window_start() -> void :
	_win = true
	_w_wall = []
	_w_sim = []
	_w_draw = []
	_w_gpu = []
	_w_prof = _prof_now()
	_w_crew = crew_now()



func window_cancel() -> void :
	_win = false
	_w_wall = []
	_w_sim = []
	_w_draw = []
	_w_gpu = []





func window_end() -> Dictionary:
	var was: = _win
	_win = false
	var n: = _w_wall.size()
	if not was or n < 10:
		window_cancel()
		return {}
	var ms: = _median(_w_wall)
	var sim: = _median(_w_sim)
	var draw: = _median(_w_draw)
	var gpu: = _median(_w_gpu)
	var dd: = _prof_delta(false, _w_prof)
	var groups: Array = split(dd, n, sim, draw)[0]
	var crew: = {}
	crew_stats(_w_crew, crew)
	var out: = {"frames": n, "ms": ms, "p95": _pct(_w_wall, 0.95), "sim": sim, "draw": draw, "gpu": gpu, 
		"fps": 1000.0 / maxf(ms, 0.001), "bound": bound({"ms": ms, "sim": sim, "draw": draw, "gpu": gpu}), 
		"groups": groups, "scopes": scopes_of(dd, n), "crew": crew}
	window_cancel()
	return out




static func _median(a: Array) -> float:
	if a.is_empty():
		return 0.0
	var s: = a.duplicate()
	s.sort()
	return float(s[s.size() / 2])


static func _pct(a: Array, p: float) -> float:
	if a.is_empty():
		return 0.0
	var s: = a.duplicate()
	s.sort()
	return float(s[clampi(int(floor(float(s.size() - 1) * p)), 0, s.size() - 1)])


func _last(ring: PackedFloat32Array, n: int) -> Array:
	var out: Array = []
	for i in n:
		out.append(ring[(_ri - 1 - i + RING * 2) % RING])
	return out
