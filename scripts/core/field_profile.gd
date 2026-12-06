class_name FieldProfile
extends Node





















































static var enabled: = not UserArgs.args.has("--nofieldprofile")

static var old_sim: = UserArgs.args.has("--oldfieldsim")
const WHY_BODIES: = 6
const WHY_MINDS: = 4
static var forced: = UserArgs.args.has("--fieldprofile=force")
const FIRST_S: = 90.0
const EVERY_S: = 150.0
const WINDOW_S: = 5.0

static var last: = {}
static var count: = 0
static var _live: FieldProfile = null

var game: Game = null
var first_s: = FIRST_S
var every_s: = EVERY_S
var _arena: Node = null
var _t: = FIRST_S
var _sampling: = false
var _win_t: = 0.0
var _keep: = {}
var _prof0: = {}
var _crew0: = PackedInt64Array()
var _wall: Array = []
var _sim: Array = []
var _draw: Array = []
var _gpu: Array = []
var _t_iter: = 0
var _t_pre: = 0
var _t_post: = 0


var _t_last: = 0
var _t_sync: = 0
var _tail: Array = []
var _waits: Array = []


var _sim_q: Array = []
var _vp_rid: = RID()
var _headless: = false



static func start(g: Game) -> FieldProfile:
	if not enabled or g == null:
		return null
	if not forced and not (SentryReport.on and ReportBudget.metrics_wanted()):
		return null
	if _live != null and is_instance_valid(_live):
		_live.queue_free()
	var f: = FieldProfile.new()
	f.name = "FieldProfile"
	f.game = g
	for a in UserArgs.args:
		if String(a).begins_with("--fieldevery="):
			f.every_s = maxf(float(String(a).get_slice("=", 1)), 2.0)
			f.first_s = f.every_s
	g.add_child(f)
	return f


func _ready() -> void :
	_live = self

	process_priority = 1 << 20
	_arena = game.arena
	_t = first_s
	_headless = DisplayServer.get_name() == "headless"
	var vp: = get_viewport()
	if vp != null:
		_vp_rid = vp.get_viewport_rid()


func _exit_tree() -> void :
	if _sampling:
		_stop_window()
	if _live == self:
		_live = null


func _process(delta: float) -> void :
	if game == null or not is_instance_valid(game) or game.arena != _arena or game.tester_menu != null:
		queue_free()
		return
	if game.match_over:
		return

	if PerfLab.live != null and is_instance_valid(PerfLab.live):
		if _sampling:
			_stop_window()
			_t = every_s
		return
	if not _sampling:
		_t -= delta
		if _t <= 0.0:
			_start_window()
		return
	if _headless:
		var now: = Time.get_ticks_usec()
		if _t_post > 0:
			var w: = float(now - _t_post) * 0.001
			_take(w, w, 0.0, 0.0)
		_t_post = now
	else:


		_t_last = Time.get_ticks_usec()
		_t_sync = 0
		get_tree().create_timer(0.0, true, false, true).timeout.connect(_on_timers, CONNECT_ONE_SHOT)
	_win_t += delta
	if _win_t >= WINDOW_S:
		_finish()


func _on_timers() -> void :
	if _sampling:
		_stamp_sync.call_deferred()


func _stamp_sync() -> void :
	_t_sync = Time.get_ticks_usec()


func _start_window() -> void :
	_sampling = true
	_win_t = 0.0
	_wall.clear()
	_sim.clear()
	_draw.clear()
	_gpu.clear()
	_tail.clear()
	_waits.clear()
	_t_last = 0
	_t_sync = 0
	_t_iter = 0
	_t_pre = 0
	_t_post = 0
	_keep = {"prof_on": game._prof_on, "statics": Game.prof_statics, "pose": SoldierPose.measure, 
		"sparks": RicochetFX.measure, "bay": TroopBay.measure, "rope": RopeLine.measure}
	game._prof_on = true
	Game.prof_statics = true
	SoldierPose.measure = true
	RicochetFX.measure = true
	TroopBay.measure = true
	RopeLine.measure = true
	if _vp_rid.is_valid():
		RenderingServer.viewport_set_measure_render_time(_vp_rid, true)
	_prof0 = PerfLab.prof_snapshot(game)
	_crew0 = PerfLab.crew_now()
	_sim_q.clear()
	TickSplit.take()
	TickCrew.why_take()
	get_tree().process_frame.connect(_on_frame)
	if not _headless:
		get_tree().physics_frame.connect(_on_iter_start)
		get_tree().process_frame.connect(_on_iter_start)
		RenderingServer.frame_pre_draw.connect(_on_pre_draw)
		RenderingServer.frame_post_draw.connect(_on_post_draw)


func _stop_window() -> void :
	_sampling = false
	if get_tree().process_frame.is_connected(_on_frame):
		get_tree().process_frame.disconnect(_on_frame)
	for sig in [get_tree().physics_frame, get_tree().process_frame]:
		if (sig as Signal).is_connected(_on_iter_start):
			(sig as Signal).disconnect(_on_iter_start)
	if RenderingServer.frame_pre_draw.is_connected(_on_pre_draw):
		RenderingServer.frame_pre_draw.disconnect(_on_pre_draw)
	if RenderingServer.frame_post_draw.is_connected(_on_post_draw):
		RenderingServer.frame_post_draw.disconnect(_on_post_draw)
	if not _keep.is_empty() and game != null and is_instance_valid(game):
		game._prof_on = bool(_keep.prof_on)
		Game.prof_statics = bool(_keep.statics)
		SoldierPose.measure = bool(_keep.pose)
		RicochetFX.measure = bool(_keep.sparks)
		TroopBay.measure = bool(_keep.bay)
		RopeLine.measure = bool(_keep.rope)
	_keep = {}


func _on_iter_start() -> void :
	if _t_iter == 0:
		_t_iter = Time.get_ticks_usec()



func _on_frame() -> void :
	TickSplit.frame(Time.get_ticks_usec())



func _on_pre_draw() -> void :
	_t_pre = Time.get_ticks_usec()
	if old_sim:
		return
	var sim: = float(_t_pre - _t_iter) * 0.001 if _t_iter > 0 and _t_pre >= _t_iter else 0.0
	_t_iter = 0
	var tail: = -1.0
	var wait: = -1.0
	if _t_last > 0 and _t_sync >= _t_last and _t_pre >= _t_sync:
		tail = float(_t_sync - _t_last) * 0.001
		wait = float(_t_pre - _t_sync) * 0.001
	_t_last = 0
	_t_sync = 0
	_sim_q.append([sim, tail, wait])

	if _sim_q.size() > 8:
		_sim_q.pop_front()


func _on_post_draw() -> void :
	var now: = Time.get_ticks_usec()
	var wall: = float(now - _t_post) * 0.001 if _t_post > 0 else 0.0
	_t_post = now
	var sim: = 0.0
	if old_sim:
		sim = float(_t_pre - _t_iter) * 0.001 if _t_iter > 0 and _t_pre >= _t_iter else 0.0
		_t_iter = 0
		var t_last: = _t_last
		var t_sync: = _t_sync
		_t_last = 0
		_t_sync = 0
		if wall <= 0.0 or get_tree().paused:
			return
		if t_last > 0 and t_sync >= t_last and _t_pre >= t_sync:
			_tail.append(float(t_sync - t_last) * 0.001)
			_waits.append(float(_t_pre - t_sync) * 0.001)
	else:

		var q: Array = _sim_q.pop_front() if not _sim_q.is_empty() else [0.0, -1.0, -1.0]
		if wall <= 0.0 or get_tree().paused:
			return
		sim = float(q[0])
		if float(q[1]) >= 0.0:
			_tail.append(float(q[1]))
			_waits.append(float(q[2]))
	var draw: = RenderThread.render_time_cpu(_vp_rid) if _vp_rid.is_valid() else 0.0
	var gpu: = RenderThread.render_time_gpu(_vp_rid) if _vp_rid.is_valid() else 0.0
	_take(wall, sim, draw, gpu)


func _take(wall: float, sim: float, draw: float, gpu: float) -> void :
	_wall.append(wall)
	_sim.append(sim)
	_draw.append(draw)
	_gpu.append(gpu)


func _finish() -> void :
	var d: = PerfLab.prof_diff(PerfLab.prof_snapshot(game), _prof0)
	var frames: = _wall.size()
	_stop_window()
	_t = every_s
	if frames < 10:
		return
	var ms: = PerfLab._median(_wall)
	var sim: = PerfLab._median(_sim)
	var draw: = PerfLab._median(_draw)
	var gpu: = PerfLab._median(_gpu)
	var split: Array = PerfLab.split(d, frames, sim, draw)
	var attrs: = {"match_s": int(game._round_t), "fps": snappedf(1000.0 / maxf(ms, 0.001), 0.1), 
		"frame_ms": snappedf(ms, 0.01), "p95_ms": snappedf(PerfLab._pct(_wall, 0.95), 0.01), 
		"sim_ms": snappedf(sim, 0.01), "draw_ms": snappedf(draw, 0.01), "gpu_ms": snappedf(gpu, 0.01), 
		"bound": PerfLab.bound({"ms": ms, "sim": sim, "draw": draw, "gpu": gpu}), "frames": frames, 
		"zoom": roundi(game._zoom_to), "cap": int(game.quality.fps_cap), "vsync": bool(game.quality.vsync), 
		"draws": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)), 
		"prims": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)), 
		"vram_mb": roundi(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0), 
		"objects": int(Performance.get_monitor(Performance.OBJECT_COUNT)), 
		"nodes": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)), "net": Net.role}
	for g in split[0]:
		attrs["g_" + String(g[0]).to_lower().replace("'", "").replace(" ", "_")] = snappedf(float(g[1]), 0.01)
	if _tail.size() >= 10:
		attrs["tail_ms"] = snappedf(PerfLab._median(_tail), 0.01)
		attrs["wait_ms"] = snappedf(PerfLab._median(_waits), 0.01)
	var sc: = PerfLab.scopes_of(d, frames)
	for k in sc:
		attrs["k_" + String(k)] = sc[k]

	var top: = PerfLab.top_scopes(d, frames)
	for k in top:
		attrs["o_" + String(k)] = top[k]
	PerfLab.crew_stats(_crew0, attrs)

	var ts: Dictionary = TickSplit.take()
	attrs["ticks"] = int(ts.get("ticks", 0))
	if ts.has("tcb_ms"):
		attrs["tcb_ms"] = ts["tcb_ms"]
		attrs["teng_ms"] = ts["teng_ms"]

	var why: Dictionary = TickCrew.why_take()
	var wp: = float(maxi(int(why.get("phases", 0)), 1))
	for pair in [["cw_", why.get("bodies", {}), WHY_BODIES], ["cwm_", why.get("minds", {}), WHY_MINDS]]:
		var wd: Dictionary = pair[1]
		var keys: Array = wd.keys()
		keys.sort_custom( func(a, b): return int(wd[a]) > int(wd[b]))
		for i in mini(keys.size(), int(pair[2])):
			attrs[String(pair[0]) + String(keys[i])] = snappedf(float(int(wd[keys[i]])) / wp, 0.1)
	var men: = 0
	var down: = 0
	var hulls: = 0
	var wrecks: = 0
	for s in game.soldiers:
		if is_instance_valid(s):
			if s.dead or s.downed:
				down += 1
			else:
				men += 1
	for v in game.vehicles:
		if is_instance_valid(v):
			if v.dead:
				wrecks += 1
			else:
				hulls += 1
	attrs["men"] = men
	attrs["down"] = down
	attrs["hulls"] = hulls
	attrs["wrecks"] = wrecks
	var net = game.supply
	if net != null and is_instance_valid(net):
		var b: = 0
		for f in net.fobs:
			if is_instance_valid(f) and f.built:
				b += 1
		attrs["bases"] = b
	var words: = "m%d · %.0f fps · the battle %.1f ms · drawing %.1f ms%s · %d men %d hulls · zoom %d" % [
		int(game._round_t) / 60, 1000.0 / maxf(ms, 0.001), sim, draw, 
		" · GPU %.1f ms" % gpu if gpu > 0.05 else "", men, hulls, roundi(game._zoom_to)]
	last = attrs
	count += 1
	if PlayLog.on:
		PlayLog.note("FIELD", words)
	SentryReport.field_sample(words, attrs)
