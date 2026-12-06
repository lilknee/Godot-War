class_name CampaignBuild
extends RefCounted

















































const LOAD_PROGRESS: = preload("res://scripts/ui/load_progress.gd")


static var enabled: = not UserArgs.args.has("--oldcampaignbuild")



static var slicing: = false



static var dive: = false


static var slice_us: = SLICE_US


static var timing: = false


const SLICE_US: = 9000


const MAP_LAYER: = 37

const FADE_S: = 0.45

static var skip_world_rebuild: = false

static var trace: = UserArgs.args.has("--buildtrace")

static var no_worker: = UserArgs.args.has("--buildnoworker")






static func workers() -> bool:
	if no_worker:
		return false
	return dive or (LoadSlices.active and wait_held)







const WAIT_FRAME_US: = 16000



const DIVE_WAIT_US: = 2000


static var wait_held: = not UserArgs.args.has("--oldworkerwait")




static func _wait_frame() -> void :
	if wait_held:
		var floor_us: = WAIT_FRAME_US if LoadSlices.active else DIVE_WAIT_US
		var spent: = Time.get_ticks_usec() - _slice_t0
		if spent < floor_us:
			OS.delay_usec(floor_us - spent)
	await next_frame()

static var phase: = &""


static var parts: = {}

static var longest: = {}
static var frames: = 0
static var wall_ms: = 0.0
static var _slice_t0: = 0


static var waited_us: = 0

static var last_slice_ms: = 0.0
static var _part_t: = 0
static var _tree: SceneTree = null

static var _shown_ms: = 0
static var _building: = false

static var _kept: Array = []



static func building() -> bool:
	return _building









const STUCK_MS: = 10000

const LAYER_BACK_FRAMES: = 3
static var _layer_back_at: = 0
static var _began_ms: = 0
static var _beat_ms: = 0
static var _map_layer: = 4
static var _campaign: Campaign = null


static func _rescue_if_stuck() -> void :
	if not _building or Time.get_ticks_msec() - _beat_ms < STUCK_MS:
		return
	push_error("[campaign] a sector's build has not moved in %d s: given up" % (STUCK_MS / 1000))
	slicing = false
	dive = false
	timing = false
	skip_world_rebuild = false
	_building = false
	if _tree != null:
		_tree.paused = false
	if _campaign != null and is_instance_valid(_campaign) and _campaign.map != null:
		_campaign.map.layer = _map_layer
		_campaign._waiting = false

		if _campaign.descent != null:
			_campaign.descent.abort()
	_let_go()




static func layer_back() -> void :
	if _map_layer != MAP_LAYER and _campaign != null and is_instance_valid(_campaign)\
	and _campaign.map != null and _campaign.map.layer == MAP_LAYER:
		_layer_back_at = Engine.get_process_frames()




static func map_zoom(z: float, full: float, map_in: float) -> float:
	_rescue_if_stuck()


	if _layer_back_at > 0 and Engine.get_process_frames() >= _layer_back_at:
		_layer_back_at = 0
		if _campaign != null and is_instance_valid(_campaign) and _campaign.map != null:
			_campaign.map.layer = _map_layer
	if _building:
		return maxf(z, full)
	if _shown_ms <= 0:
		return z
	var t: = float(Time.get_ticks_msec() - _shown_ms) / (FADE_S * 1000.0)

	if t >= 1.0 or z >= full:
		_shown_ms = 0
		return z
	return maxf(z, lerpf(full, map_in, t * t * (3.0 - 2.0 * t)))







static func point(label: StringName, next_us: = 0) -> void :
	if not timing:
		return
	if trace:
		print("[buildtrace] %s" % label)
	LOAD_PROGRESS.at(label)
	var now: = Time.get_ticks_usec()
	_beat_ms = Time.get_ticks_msec()
	parts[label] = float(parts.get(label, 0.0)) + float(now - _part_t) / 1000.0


	var stretch: = float(now - _part_t) / 1000.0
	if stretch > float(longest.get(label, 0.0)):
		longest[label] = stretch
	_part_t = now
	phase = label
	var spent: = now - _slice_t0
	if slicing and not _doomed.is_empty() and spent < slice_us / 2:
		_drain_doomed()
		now = Time.get_ticks_usec()
		parts[&"free_men"] = float(parts.get(&"free_men", 0.0)) + float(now - _part_t) / 1000.0
		_part_t = now
		spent = now - _slice_t0
	if slicing and (spent >= slice_us
			or (next_us > 0 and spent > 1000 and spent + next_us >= slice_us)):
		await next_frame()




static func mark(label: StringName) -> void :
	if not timing:
		return
	LOAD_PROGRESS.at(label)
	var now: = Time.get_ticks_usec()
	parts[label] = float(parts.get(label, 0.0)) + float(now - _part_t) / 1000.0
	_part_t = now
	phase = label



static func next_frame() -> void :

	_tree.paused = true
	var t0: = Time.get_ticks_usec()
	last_slice_ms = float(t0 - _slice_t0) / 1000.0
	await _tree.process_frame
	frames += 1
	_beat_ms = Time.get_ticks_msec()
	_slice_t0 = Time.get_ticks_usec()
	waited_us += _slice_t0 - t0
	_part_t = _slice_t0




static func on_worker(job: Callable, label: StringName) -> void :
	if not slicing or not workers():
		job.call()
		await point(label)
		return
	await point(phase)
	var t0: = Time.get_ticks_usec()
	var task: = WorkerThreadPool.add_task(_ran.bind(job, label), true, "campaign build: %s" % label)
	_live_add(task)
	while _live_has(task) and not WorkerThreadPool.is_task_completed(task):
		await _wait_frame()
	if _live_take(task):
		WorkerThreadPool.wait_for_task_completion(task)
	var w: = StringName("w_" + String(label))
	parts[w] = float(parts.get(w, 0.0)) + float(Time.get_ticks_usec() - t0) / 1000.0
	LOAD_PROGRESS.at(w)
	_part_t = Time.get_ticks_usec()





static func start(job: Callable, label: StringName) -> int:
	if not slicing or not workers():
		job.call()
		mark(label)
		return -1
	_started[label] = Time.get_ticks_usec()
	var task: = WorkerThreadPool.add_task(_ran.bind(job, label), true, "campaign build: %s" % label)
	_live_add(task)
	return task











static var wait_out_on: bool = not UserArgs.args.has("--oldworkerexit")
static var _live: Array = []
static var _live_lock: = Mutex.new()

static var waited_out: = 0


static func _live_add(task: int) -> void :
	_live_lock.lock()
	_live.append(task)
	_live_lock.unlock()


static func _live_has(task: int) -> bool:
	_live_lock.lock()
	var has: = _live.has(task)
	_live_lock.unlock()
	return has



static func _live_take(task: int) -> bool:
	_live_lock.lock()
	var had: = _live.has(task)
	_live.erase(task)
	_live_lock.unlock()
	return had



static func in_flight() -> int:
	_live_lock.lock()
	var n: = _live.size()
	_live_lock.unlock()
	return n



static func wait_out() -> void :
	if not wait_out_on:
		return
	_live_lock.lock()
	var mine: = _live.duplicate()
	_live.clear()
	_live_lock.unlock()
	for task in mine:
		WorkerThreadPool.wait_for_task_completion(int(task))
		waited_out += 1
	if not mine.is_empty():
		print("[build] %d worker job(s) waited out before the map was freed" % mine.size())


static var _started: = {}


static var ran: = {}
static var _ran_lock: = Mutex.new()


static func _ran(job: Callable, label: StringName) -> void :
	var t0: = Time.get_ticks_usec()
	job.call()
	_ran_lock.lock()
	ran[label] = float(ran.get(label, 0.0)) + float(Time.get_ticks_usec() - t0) / 1000.0
	_ran_lock.unlock()



static func join(task: int, label: StringName) -> void :
	if task < 0:
		await point(label)
		return
	await point(phase)
	while _live_has(task) and not WorkerThreadPool.is_task_completed(task):
		await _wait_frame()
	if _live_take(task):
		WorkerThreadPool.wait_for_task_completion(task)
	var w: = StringName("w_" + String(label))
	parts[w] = float(parts.get(w, 0.0)) + float(Time.get_ticks_usec() - int(_started.get(label, 0))) / 1000.0
	LOAD_PROGRESS.at(w)
	_part_t = Time.get_ticks_usec()




static func build(c: Campaign, s: int) -> void :


	while _building or LoadSlices.active:
		await c.get_tree().process_frame
	var g: Game = c.game
	_tree = c.get_tree()
	parts.clear()
	longest.clear()
	_ran_lock.lock()
	ran.clear()
	_ran_lock.unlock()
	frames = 0
	timing = true
	var t0: = Time.get_ticks_usec()
	_part_t = t0
	_slice_t0 = t0
	if not enabled:
		if c.live >= 0:
			c.fold()
		await point(&"fold")
		c._next = s
		g._start_match(c.cfg)
		timing = false
		_finish(c, s, t0)
		return



	c._waiting = true
	_building = true

	if _layer_back_at > 0:
		_layer_back_at = 0
		c.map.layer = _map_layer
	_began_ms = Time.get_ticks_msec()
	_beat_ms = _began_ms
	_campaign = c
	_shown_ms = 0
	slicing = true
	dive = true
	slice_us = SLICE_US
	_keep_running([c, g.get("wind"), g.get("music")])



	_map_layer = c.map.layer
	c.map.layer = MAP_LAYER
	if c.live >= 0:
		c.fold()





		for ch in c.map.get_children():
			if ch is SubViewport:
				ch.queue_free()

		await point(&"fold", SLICE_US)
	c._next = s
	skip_world_rebuild = true


	var zoom_set: bool = g._zoom_set
	g._zoom_set = true
	await g._start_match(c.cfg)
	g._zoom_set = zoom_set
	skip_world_rebuild = false
	await point(&"tail")
	await _drain_doomed(true)


	await preload("res://scripts/ui/map_photo.gd").take(g)


	await next_frame()
	slicing = false
	dive = false
	timing = false
	_tree.paused = false


	var through: bool = c.descent != null and c.descent.falling()
	if through:
		c.descent.break_through()
	else:
		_layer_back_at = Engine.get_process_frames() + LAYER_BACK_FRAMES
	_let_go()
	_building = false
	_shown_ms = 0 if through else Time.get_ticks_msec()
	_finish(c, s, t0)


static func _finish(c: Campaign, s: int, t0: int) -> void :
	wall_ms = float(Time.get_ticks_usec() - t0) / 1000.0
	c.last_build_ms = wall_ms
	c._built_frame = Engine.get_process_frames()
	print("[campaign] built %s in %.0f ms%s" % [c.front.sectors[s].name, wall_ms, 
		(" over %d frames" % frames) if frames > 0 else ""])
	if c.game._log:
		var keys: = parts.keys()
		keys.sort_custom( func(a, b) -> bool: return float(parts[a]) > float(parts[b]))
		var words: = PackedStringArray()
		var main: = 0.0
		for k in keys:
			if not String(k).begins_with("w_"):
				main += float(parts[k])
			if float(parts[k]) >= 1.0:
				words.append("%s=%.0f" % [k, float(parts[k])])
		print("[dive] parts (%s, main thread %.0f ms): %s" % ["sliced" if enabled else "one frame", 
			main, " ".join(words)])
		var lk: = longest.keys()
		lk.sort_custom( func(a, b) -> bool: return float(longest[a]) > float(longest[b]))
		var lw: = PackedStringArray()
		for k in lk.slice(0, 16):
			lw.append("%s=%.1f" % [k, float(longest[k])])
		print("[dive] longest stretch between checkpoints (ms): %s" % " ".join(lw))
		_ran_lock.lock()
		var rw: = PackedStringArray()
		for k in ran:
			rw.append("%s=%.0f" % [k, float(ran[k])])
		_ran_lock.unlock()
		print("[dive] workers' own running time (ms; their wall time is w_...): %s" % " ".join(rw))
		var m = c.game.map
		if m != null and is_instance_valid(m):
			var nw: = PackedStringArray()
			for k in m.build_ms:
				nw.append("%s=%.0f" % [k, float(m.build_ms[k])])
			print("[dive] nav grid: %s" % " ".join(nw))












static func take_down_world(ground: Array, layers: Array) -> void :
	if not slicing:
		return
	for n in ground:
		if n is Node and is_instance_valid(n):
			await take_down(n)
	await _drain_doomed(true)
	for n in layers:
		if n is Node and is_instance_valid(n):
			var label: = StringName("free_" + String((n as Node).name).to_lower())
			if n is TacticalMap:
				while (n as TacticalMap).release_step():
					await point(label)
			(n as Node).free()
			await point(label)




static func take_down(root: Node) -> void :
	if not slicing or root == null or not is_instance_valid(root):
		return
	var plain: Array[Node] = []
	for c in root.get_children():
		_plain(c, plain)
	for i in plain.size():
		if is_instance_valid(plain[i]):
			plain[i].free()
		if i % 32 == 31:
			await point(&"take_down")
	await point(&"take_down")




static func _plain(n: Node, out: Array[Node]) -> bool:
	var plain: = n.get_script() == null
	for c in n.get_children():
		if not _plain(c, out):
			plain = false
	if plain:
		out.append(n)
	return plain







static var _warmed: = false
static var _winds: Array = []

static var _hulls: Array = []


static func warm(g: Game) -> void :
	if not enabled or _warmed:
		return
	_warmed = true
	for p: String in WindAmbience.PATHS:
		if ResourceLoader.exists(p):
			_winds.append(load(p))


	if LoadSlices.active:
		await point(&"warm_winds")


	var c = g.get("campaign")
	if c != null and c.front != null and c.front.nature != null and not c.front.nature.towns.is_empty():
		var tt: = Time.get_ticks_usec()
		var nt: = TerrainProps.warm_town(Autumn.campaign_style())
		if c.front.nature.town_park:
			nt += VillagePark.warm(true)
		print("[campaign] the towns' plants made ready (%d) in %.0f ms" % [nt, 
			float(Time.get_ticks_usec() - tt) / 1000.0])
	if LoadSlices.active:
		await point(&"warm_towns")
	_warm_hulls(g)
	if LoadSlices.active:
		await point(&"warm_hulls")

	if c != null and c.front != null and not c.front.rivers.is_empty():
		var tb: = Time.get_ticks_usec()
		var banks: = WaterNet.bank_resources(Autumn.campaign_style())
		_hulls.append_array(banks)



		Bridge.lip_shader()
		print("[campaign] the river banks' meshes made ready (%d) in %.0f ms" % [banks.size(), 
			float(Time.get_ticks_usec() - tb) / 1000.0])
		if LoadSlices.active:
			await point(&"warm_banks")

	var f: = TerrainProps.near_force
	if f < 0 or (f == 0 and g.quality != null and not g.quality.near_trees()):
		return
	var t0: = Time.get_ticks_usec()
	var n: = TerrainProps.warm_near(Autumn.campaign_style())
	if n > 0:
		print("[campaign] %d near copies of the snow's trees made in %.0f ms" % [n, 
			float(Time.get_ticks_usec() - t0) / 1000.0])








static func _warm_hulls(g: Game) -> void :
	if UserArgs.args.has("--nohullwarm"):
		return
	var c = g.get("campaign")
	if c == null or c.war == null:
		return
	var t0: = Time.get_ticks_usec()
	var want: = {}
	for side in 2:
		for k in [Vehicle.Kind.TANK, Vehicle.Kind.APC, Vehicle.Kind.TRUCK, Vehicle.Kind.AMMO]:
			want[Vector2i(g.rts_hull_kind(k, side), side)] = true

		if Faction.fields(Game.faction_of(side), Vehicle.Kind.TOS):
			want[Vector2i(Vehicle.Kind.TOS, side)] = true

		if DiggerWork.enabled:
			want[Vector2i(Vehicle.Kind.EXCAVATOR, side)] = true

		for k in [Vehicle.Kind.KOZAK, Vehicle.Kind.MAXXPRO]:
			if Faction.fields(Game.faction_of(side), k):
				want[Vector2i(k, side)] = true

		want[Vector2i(Faction.apc_kind(Game.faction_of(side)), side)] = true
		want[Vector2i(g.rts_hull_kind(Vehicle.Kind.BMP, side), side)] = true
	for u in c.war.units:
		for h in u.hulls:
			want[Vector2i(g.rts_hull_kind(int(h.kind), int(u.side)), int(u.side))] = true
	var paths: = {}
	for key: Vector2i in want:
		var p: = _hull_scene(key.x, key.y)
		if p != "" and ResourceLoader.exists(p):
			paths[p] = true

		if key.x == Vehicle.Kind.ARTILLERY and M35Truck.on and ResourceLoader.exists(HowitzerRig.SCENE):
			paths[HowitzerRig.SCENE] = true
	for p: String in paths:
		var r: = load(p)
		if r != null:
			_hulls.append(r)
	print("[campaign] %d hulls' models made ready in %.0f ms" % [_hulls.size(), 
		float(Time.get_ticks_usec() - t0) / 1000.0])




static func _hull_scene(k: int, team: int) -> String:
	var f: = Game.faction_of(team)

	k = Vehicle.tank_of(k, team)
	match k:
		Vehicle.Kind.APC, Vehicle.Kind.MTLB:


			return Vehicle.MTLB_SCENE if Faction.utility_kind(f) == Vehicle.Kind.MTLB\
			else Vehicle.APC_SCENE
		Vehicle.Kind.TRUCK:

			return M35Truck.SCENE if M35Truck.on and f != Faction.Kind.REBELS else Vehicle.TRUCK_SCENE
		Vehicle.Kind.GRAD:
			return Vehicle.GRAD_SCENE
		Vehicle.Kind.TOS:
			return Vehicle.TOS_SCENE
		Vehicle.Kind.TECHNICAL:

			return Vehicle.TECHNICAL_SCENE if Vehicle.ZU.enabled else Vehicle.OLD_TECHNICAL_SCENE
		Vehicle.Kind.STRYKER, Vehicle.Kind.BTR:

			return Vehicle.BTR_SCENE if Faction.apc_kind(f) == Vehicle.Kind.BTR else Vehicle.STRYKER_SCENE
		Vehicle.Kind.KOZAK:
			return Vehicle.KOZAK_SCENE
		Vehicle.Kind.MAXXPRO:
			return Vehicle.MAXXPRO_SCENE
		Vehicle.Kind.EXCAVATOR:
			return Vehicle.EXCAVATOR_SCENE
		Vehicle.Kind.ARTILLERY:

			return M35Truck.SCENE
		Vehicle.Kind.LEOPARD:
			return Vehicle.LEOPARD_SCENE
		Vehicle.Kind.BMP:
			return Vehicle.BMP_SCENE
		Vehicle.Kind.BRADLEY:
			return Vehicle.BRADLEY_SCENE
		Vehicle.Kind.T90:
			return Vehicle.T90_SCENE
		Vehicle.Kind.T72:
			return Vehicle.T72_SCENE
		Vehicle.Kind.AMMO:
			return AmmoHull.scene_path(f)
		Vehicle.Kind.RADAR:
			return Vehicle.RADAR_SCENE
		Vehicle.Kind.SAM:
			return SamHull.scene_path(f)
	return ""






static var _doomed: Array = []


static func free_later(n: Node) -> void :
	if n is Node3D:
		(n as Node3D).visible = false
	_doomed.append(n)




static func _drain_doomed(all: = false) -> void :
	while not _doomed.is_empty():
		var n = _doomed.pop_back()
		if is_instance_valid(n):
			(n as Node).free()
		if not all:
			return
		await point(&"free_men")



static func _keep_running(nodes: Array) -> void :
	_kept.clear()
	for n in nodes:
		if n is Node and is_instance_valid(n):
			_kept.append([n, (n as Node).process_mode])
			(n as Node).process_mode = Node.PROCESS_MODE_ALWAYS


static func _let_go() -> void :
	for e in _kept:
		if is_instance_valid(e[0]):
			(e[0] as Node).process_mode = e[1]
	_kept.clear()
