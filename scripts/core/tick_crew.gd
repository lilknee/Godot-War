class_name TickCrew
extends RefCounted































static var engine_ok: bool = WorkerThreadPool.has_method(&"defilade_crew_phase")\
and int(String(Engine.get_version_info().get("build", "")).trim_prefix("defilade_mt")) >= 5






static var on: bool = engine_ok and not UserArgs.args.has("--nomulticore")\
and OS.get_environment("DEFILADE_NOMULTICORE").strip_edges() != "1"\
and OS.get_environment("DEFILADE_PLAIN").strip_edges() != "1"

static var minds_on: bool = not UserArgs.args.has("--nocrewminds")












static var small_minds: bool = not UserArgs.args.has("--nosmallminds")

static var small_thinks: = 0













static var mp_on: bool = not UserArgs.args.has("--nompcrews") and not UserArgs.args.has("--nompcrewtick")\
and OS.get_environment("DEFILADE_NOMPCREW").strip_edges() != "1"



















static var pick_on_crew: bool = not SpeedSwitch.old("crewpick")
static var pick_verify: bool = UserArgs.args.has("--crewpickverify")

static var pick_checked: = 0
static var pick_differed: = 0
static var _v_body: = PackedByteArray()
static var _v_mind: = PackedByteArray()

static var _pick_w: = false
static var _pick_mass: = false



static var min_men: int = _min_arg()


static var tasks: = -1


static var look_tasks: = -1



static var audit: int = 2 if UserArgs.args.has("--crewauditstrict") else (1 if UserArgs.args.has("--crewaudit") else 0)

static func _min_arg() -> int:
	for a in UserArgs.args:
		if a.begins_with("--crewmin="):
			return maxi(int(a.substr(10)), 1)
	return 12



static var phase: = false



static var _men: Array = []
static var _ids: = PackedInt32Array()
static var _groups: Array = []
static var _rngs: Array = []
static var _delta: = 0.0

static var _by_id: Array = [null]
static var _main_thread: int = OS.get_main_thread_id()
static var _pool: = WorkerThreadPool


static var _calls: GDScript = null


static func _calls_load() -> void :
	_calls = load("res://scripts/core/tick_crew_calls.gd")

	_calls.enter(0, [], null)
	_calls.owner()
	_calls.leave()
static var _audit_set: = -1
static var _ray: PhysicsRayQueryParameters3D = null

static var phases: = 0
static var ticked: = 0
static var minds: = 0
static var noted: = 0
static var landed: = 0
static var late: = 0

static var dropped: = 0

static var last_men: = 0
static var last_us: = 0



static var trace: = false
static var tr_t0: = 0
static var tr_start: = PackedInt64Array()
static var tr_in: = PackedInt64Array()
static var tr_body: = PackedInt64Array()
static var tr_end: = PackedInt64Array()
static var tr_thread: = PackedInt64Array()









static var why_bodies: = {}
static var why_minds: = {}
static var why_phases: = 0

static var _land_prof = null


static func _why_add(d: Dictionary, k: StringName) -> void :
	d[k] = int(d.get(k, 0)) + 1



static func why_take() -> Dictionary:
	var out: = {"phases": why_phases, "bodies": why_bodies, "minds": why_minds, "us": why_us}
	why_bodies = {}
	why_minds = {}
	why_us = {}
	why_phases = 0
	return out





static var why_cost: = false
static var why_us: = {}

static var land_kinds: = {}


static func why_timed(k: StringName, us: int) -> void :
	why_us[k] = int(why_us.get(k, 0)) + us














static var owed_first: bool = not UserArgs.args.has("--oldowedpose")

static var owed_served: = 0
static var owed_passes: = 0


static func _serve_owed(g: Game) -> void :
	var served: = 0
	var t0: int = g._prof_begin()
	for s in g.soldiers:
		if not is_instance_valid(s):
			continue

		if s._pose_owed_ticks < 1 or not s._pose_due or not s._anim_deferred or s.frame_posed\
		or not s._anim_on or s._tree == null:
			continue

		var owed: int = s._pose_owed_ticks
		s._pose_owed_ticks = 0
		var plain: bool = s.crew_ok()
		s._pose_owed_ticks = owed
		if not plain:
			continue
		s._serve_pose_now()
		served += 1
	if served > 0:
		g.count_tick_fallback(&"anim", served)
		if PoseCrew.pending() > 0:
			if g.arena != null:
				g.arena.index_now()
			PoseCrew.run()
		owed_served += served
		owed_passes += 1
	g._prof_end(&"owed_pose", t0)




static func run(g: Game, delta: float) -> void :

	if not _men.is_empty():


		for s in _men:
			if is_instance_valid(s) and s.crew_ticked:
				s.crew_ticked = false
				s.crew_mind = false
				late += 1
				land(s)
		_men.clear()
	if g != null and (_game_ref == null or _game_ref.get_ref() != g):
		_game_ref = weakref(g)
	_land_prof = null
	if not on or PerfLab.no_multicore or g == null or (Net.role != Net.Role.OFF and not mp_on):
		return
	if _calls == null:
		_calls_load()
	if _audit_set != audit:
		_audit_set = audit
		_pool.call(&"defilade_crew_audit", audit)
	if owed_first:
		_serve_owed(g)


	var pk0: int = g._prof_begin()
	var large: bool = g.large_battle_ai()

	var mass: bool = minds_on and (large or (small_minds and Net.role == Net.Role.OFF))

	var why_on: bool = g._prof_on
	if why_on:
		why_phases += 1

	_pick_w = pick_on_crew and large
	_pick_mass = mass
	for s in g.soldiers:
		if _pick_w:

			if is_instance_valid(s) and not s.dead and not s.downed and ( not s.net_puppet or Soldier.pup_crew_on):

				if s.crew_regroup:
					if s.crew_id == 0:
						_number(s, g)
					s.crew_group_keep()
				_men.append(s)
		elif is_instance_valid(s) and s.crew_ok():
			if s.crew_id == 0:
				_number(s, g)
			s.crew_group_keep()
			s.crew_mind = mass and s.brain != null and s.brain.crew_ok()
			if s.crew_mind:
				minds += 1
			elif why_on and mass and s.brain != null:
				_why_add(why_minds, s.brain.crew_why())
			_men.append(s)
		elif why_on and is_instance_valid(s):
			_why_add(why_bodies, s.crew_why())
	var n: = _men.size()
	_ids.resize(n)
	_groups.resize(n)
	_rngs.resize(n)
	for i in n:
		var m: Soldier = _men[i]
		_ids[i] = m.crew_id
		_groups[i] = m.crew_group
		_rngs[i] = m.crew_rng
	if n < min_men:
		for s in _men:
			s.crew_mind = false
		_men.clear()
		return

	if _pick_w and pick_verify:
		_v_body.resize(n)
		_v_mind.resize(n)
		for i in n:
			var vm: Soldier = _men[i]
			var vb: bool = vm.crew_group_same() and vm.crew_ok()
			_v_body[i] = 1 if vb else 0
			_v_mind[i] = 1 if (vb and mass and vm.brain != null and vm.brain.crew_ok()) else 0

	PoseCrew.warm()
	if g.arena != null:
		g.arena.index_now()
	(_men[0] as Soldier).crew_warm()



	if mass and not large:
		var squads: = {}
		for i in n:
			var m: Soldier = _men[i]
			if m.crew_mind:
				var bb: SoldierBrain = m.brain
				squads[bb.squad] = true
				if audit > 0 and not bb.contacts.is_empty():
					_pool.call(&"defilade_crew_tag", _ids[i], bb.contacts.values())
		for sq in squads:
			sq.contact_ids()


	TrenchRuns.warm(g)

	BlockRoute.block_over(g, Vector3.ZERO)

	StairWalk._house_flight_at(g, Vector3.ZERO)


	if _ray == null:
		_ray = PhysicsRayQueryParameters3D.create(Vector3(0.0, 900.0, 0.0), Vector3(0.0, 901.0, 0.0), 1)
	var world: = g.get_world_3d()
	if world != null:
		world.direct_space_state.intersect_ray(_ray)
	_delta = delta
	if trace:
		tr_start.resize(n)
		tr_in.resize(n)
		tr_body.resize(n)
		tr_end.resize(n)
		tr_thread.resize(n)
	g._prof_end(&"crew_pick", pk0)
	var t0: = Time.get_ticks_usec()
	tr_t0 = t0

	var prof: bool = g._prof_on
	g._prof_on = false
	if audit > 0:
		_statics_before()
	phase = true
	_pool.call(&"defilade_crew_phase", true)
	if tasks == 1:
		for i in n:
			_work(i)
	else:
		var id: = WorkerThreadPool.add_group_task(_work, n, tasks, true, "tick crew")
		if PoseCrew.help:
			_pool.call(&"wait_for_group_task_completion_helping", id)
		else:
			WorkerThreadPool.wait_for_group_task_completion(id)
	_pool.call(&"defilade_crew_phase", false)
	phase = false
	if audit > 0:
		_statics_after()
		if (phases & 31) == 0:
			_audit_say()
	keep_flush()
	g._prof_on = prof

	_land_prof = g if prof else null
	last_us = Time.get_ticks_usec() - t0

	if _pick_w:
		var nt: = 0
		for s in _men:
			if s.crew_ticked:
				nt += 1
				if s.crew_mind:
					minds += 1
				elif why_on and mass and s.brain != null:
					_why_add(why_minds, s.brain.crew_why())
		if pick_verify:
			for i in _men.size():
				var cm: Soldier = _men[i]
				pick_checked += 1
				if (1 if cm.crew_ticked else 0) != _v_body[i] or (1 if cm.crew_mind else 0) != _v_mind[i]:
					pick_differed += 1
					if pick_differed <= 5:
						print("[crewpick] DIFFERS: %s body %d (the game's thread said %d), mind %d (%d)" % [
							cm.name, 1 if cm.crew_ticked else 0, _v_body[i], 1 if cm.crew_mind else 0, _v_mind[i]])
		if why_on:
			for s in g.soldiers:
				if is_instance_valid(s) and not s.crew_ticked:
					_why_add(why_bodies, s.crew_why())
		n = nt
	last_men = n
	phases += 1
	ticked += n
	Soldier.tick_count += n
	if g._prof_on:
		g._prof[&"tick_crew"] = int(g._prof.get(&"tick_crew", 0)) + last_us
		g._prof_frame[&"tick_crew"] = int(g._prof_frame.get(&"tick_crew", 0)) + last_us



static func _work(i: int) -> void :
	if OS.get_thread_caller_id() != _main_thread:
		Thread.set_thread_safety_checks_enabled(false)
	var s: Soldier = _men[i]
	if trace:
		tr_start[i] = Time.get_ticks_usec()
		tr_thread[i] = OS.get_thread_caller_id()
		_calls.enter(_ids[i], _groups[i], _rngs[i])
		tr_in[i] = Time.get_ticks_usec()
		if _pick_w:
			if not s.crew_group_same():
				s.crew_regroup = true
			if s.crew_regroup or not s.crew_ok():
				s.crew_mind = false
				_calls.leave()
				tr_body[i] = tr_in[i]
				tr_end[i] = tr_in[i]
				return
			s.crew_mind = _pick_mass and s.brain != null and s.brain.crew_ok()
		s.crew_ticked = true
		s._physics_tick(_delta)
		tr_body[i] = Time.get_ticks_usec()
		if s.crew_mind:
			s.brain._physics_tick(_delta)
		_calls.leave()
		tr_end[i] = Time.get_ticks_usec()
		return
	_calls.enter(_ids[i], _groups[i], _rngs[i])

	if _pick_w:


		if not s.crew_group_same():
			s.crew_regroup = true
		if s.crew_regroup or not s.crew_ok():
			s.crew_mind = false
			_calls.leave()
			return
		s.crew_mind = _pick_mass and s.brain != null and s.brain.crew_ok()
	s.crew_ticked = true
	s._physics_tick(_delta)
	if s.crew_mind:
		s.brain._physics_tick(_delta)
	_calls.leave()



static func _number(s: Soldier, g: Game) -> void :
	s.crew_id = _by_id.size()
	_by_id.append(s)
	s.crew_rng = RandomNumberGenerator.new()


	s.crew_rng.seed = hash([s.crew_id, String(s.name), randi()])




static func note(c: Callable) -> void :
	var s: Soldier = _by_id[_calls.owner()]
	if s == null:


		_late_mx.lock()
		_late.append([3, c, null, null])
		_late_mx.unlock()
		return
	s.crew_out.append(c)



static func owed() -> bool:
	return not _men.is_empty()



static func man() -> Soldier:
	return _by_id[_calls.owner()]



static func land(s: Soldier) -> void :
	var lt: = Time.get_ticks_usec() if trace else 0


	var lp = _land_prof
	var lp0: int = Time.get_ticks_usec() if lp != null else 0
	var out: Array = s.crew_out
	var k: = 0
	while k < out.size():
		var c: Callable = out[k]
		k += 1


		if not c.is_valid():
			dropped += 1
			continue
		var gone: = false
		for a in c.get_bound_arguments():
			if typeof(a) == TYPE_OBJECT and not is_instance_valid(a):
				gone = true
				break
		if gone:
			dropped += 1
			continue

		if why_cost:
			var m: = c.get_method()
			var t0: = Time.get_ticks_usec()
			c.call()
			var row: Array = land_kinds.get(m, [0, 0])
			row[0] = int(row[0]) + 1
			row[1] = int(row[1]) + Time.get_ticks_usec() - t0
			land_kinds[m] = row
			continue
		c.call()
	landed += k
	out.clear()
	if not s.crew_tally.is_empty():
		for key in s.crew_tally:
			_tally_add(key, s.crew_tally[key])
		s.crew_tally.clear()
	if lp != null:
		lp._prof_end(&"land", lp0)
	if trace:
		land_us += Time.get_ticks_usec() - lt
		lands += 1




static func stats() -> PackedInt64Array:
	return _pool.call(&"defilade_crew_stats") if engine_ok else PackedInt64Array([0, 0, 0, 0, 0])


static func audit_names() -> PackedStringArray:
	var out: PackedStringArray = _pool.call(&"defilade_crew_foreign_calls") if engine_ok else PackedStringArray()
	out.append_array(static_written)
	return out









static var looks_on: bool = UserArgs.args.has("--crewlooks") and not UserArgs.args.has("--nocrewlooks")

static var looks_flag: bool = UserArgs.args.has("--crewlooks") and not UserArgs.args.has("--nocrewlooks")








static var looks_open: bool = not UserArgs.args.has("--lookscopies")


static var look_space: PhysicsDirectSpaceState3D = null
static var _l_open: = false
static var _l_none: Array = []
static var _l_sink: = Vector3.ZERO

static var looks_min: = 8

static var looks: = 0
static var look_phases: = 0
static var last_look_us: = 0


static var look_warm_us: = 0
static var look_phase_us: = 0
static var look_land_us: = 0


static var lk_own_us: = 0
static var lk_enter_us: = 0
static var lk_threads: = 0
static var lk_last_start_us: = 0

static var land_us: = 0
static var lands: = 0
static var _lt_start: = PackedInt64Array()
static var _lt_in: = PackedInt64Array()
static var _lt_end: = PackedInt64Array()
static var _lt_thread: = PackedInt64Array()
static var _lk: Array = []
static var _l_ids: = PackedInt32Array()
static var _l_groups: Array = []
static var _l_rngs: Array = []



static func looks_ready(waiting: int) -> bool:
	if not looks_on or not on or waiting < looks_min or PerfLab.no_multicore or MindDials.on\
	or (Net.role != Net.Role.OFF and not mp_on) or _game_ref == null:
		return false
	var g: Game = _game_ref.get_ref()
	return g != null and g.large_battle_ai()



static func run_looks(brains: Array) -> void :
	var g: Game = _game_ref.get_ref() if _game_ref != null else null
	_lk.clear()
	var squads: = {}
	for b in brains:
		if b == null or not is_instance_valid(b):
			continue
		var s = b.body
		if g == null or s == null or not is_instance_valid(s) or b.squad == null or not is_instance_valid(b.squad):
			b.run_scheduled_perception()
			continue
		_lk.append(b)
		squads[b.squad] = true
	var n: = _lk.size()
	if n < looks_min:
		for b in _lk:
			b.run_scheduled_perception()
		_lk.clear()
		return
	var tw: = Time.get_ticks_usec()
	if _calls == null:
		_calls_load()
	if _audit_set != audit:
		_audit_set = audit
		_pool.call(&"defilade_crew_audit", audit)
	_l_ids.resize(n)
	_l_groups.resize(n)
	_l_rngs.resize(n)
	for i in n:
		var m: Soldier = (_lk[i] as SoldierBrain).body
		if m.crew_id == 0:
			_number(m, g)
		m.crew_group_keep()
		_l_ids[i] = m.crew_id
		_l_groups[i] = m.crew_group
		_l_rngs[i] = m.crew_rng

	if audit > 0:
		for i in n:
			var bb: SoldierBrain = _lk[i]
			if not bb.contacts.is_empty():
				_pool.call(&"defilade_crew_tag", _l_ids[i], bb.contacts.values())

	for sq in squads:
		sq.contact_ids()
	if g.arena != null:
		g.arena.index_now()

	TrenchRuns.warm(g)
	if _ray == null:
		_ray = PhysicsRayQueryParameters3D.create(Vector3(0.0, 900.0, 0.0), Vector3(0.0, 901.0, 0.0), 1)
	var world: = g.get_world_3d()
	if world != null:
		world.direct_space_state.intersect_ray(_ray)
	_l_open = looks_open and audit == 0 and world != null
	if _l_open:

		for s in g.soldiers:
			if is_instance_valid(s):
				_l_sink = s.global_position
		look_space = world.direct_space_state
	if trace:
		_lt_start.resize(n)
		_lt_in.resize(n)
		_lt_end.resize(n)
		_lt_thread.resize(n)
	var t0: = Time.get_ticks_usec()
	var prof: bool = g._prof_on
	g._prof_on = false
	if audit > 0:
		_statics_before()
	phase = true
	if not _l_open:
		_pool.call(&"defilade_crew_phase", true)
	if tasks == 1:
		for i in n:
			_look_work(i)
	else:
		var id: = WorkerThreadPool.add_group_task(_look_work, n, look_tasks if tasks < 0 else tasks, true, "look crew")
		if PoseCrew.help:
			_pool.call(&"wait_for_group_task_completion_helping", id)
		else:
			WorkerThreadPool.wait_for_group_task_completion(id)
	if not _l_open:
		_pool.call(&"defilade_crew_phase", false)
	phase = false
	look_space = null
	if audit > 0:
		_statics_after(" (looks)")
		if (look_phases & 31) == 0:
			_audit_say()
	keep_flush()
	g._prof_on = prof
	var t1: = Time.get_ticks_usec()

	for b in _lk:
		if is_instance_valid(b) and b.body != null and is_instance_valid(b.body):
			land(b.body)
	var t2: = Time.get_ticks_usec()
	if trace:
		var ths: = {}
		var late: = 0
		for i in n:
			lk_own_us += _lt_end[i] - _lt_start[i]
			lk_enter_us += _lt_in[i] - _lt_start[i]
			ths[_lt_thread[i]] = true
			late = maxi(late, _lt_start[i] - t0)
		lk_threads += ths.size()
		lk_last_start_us += late
	look_warm_us += t0 - tw
	look_phase_us += t1 - t0
	look_land_us += t2 - t1
	last_look_us = t2 - tw
	looks += n
	look_phases += 1
	if g._prof_on:
		g._prof[&"perceive"] = int(g._prof.get(&"perceive", 0)) + last_look_us
		g._prof_frame[&"perceive"] = int(g._prof_frame.get(&"perceive", 0)) + last_look_us
	_lk.clear()



static func mine(o: Object) -> void :
	_pool.call(&"defilade_crew_tag", _calls.owner(), [o])


static func _look_work(i: int) -> void :
	if OS.get_thread_caller_id() != _main_thread:
		Thread.set_thread_safety_checks_enabled(false)
	if trace:
		_lt_start[i] = Time.get_ticks_usec()
		_lt_thread[i] = OS.get_thread_caller_id()
		_calls.enter(_l_ids[i], _l_none if _l_open else _l_groups[i], _l_rngs[i])
		_lt_in[i] = Time.get_ticks_usec()
		(_lk[i] as SoldierBrain).run_scheduled_perception()
		_calls.leave()
		_lt_end[i] = Time.get_ticks_usec()
		return
	_calls.enter(_l_ids[i], _l_none if _l_open else _l_groups[i], _l_rngs[i])
	(_lk[i] as SoldierBrain).run_scheduled_perception()
	_calls.leave()









static var _late: Array = []
static var _late_mx: = Mutex.new()

static var kept_late: = 0



static func keep(table: Dictionary, key: Variant, value: Variant) -> void :
	if phase:
		note(_keep.bind(table, key, value))
	elif PoseCrew.passing:
		_late_mx.lock()
		_late.append([0, table, key, value])
		_late_mx.unlock()
	else:
		table[key] = value



static func count(table: Dictionary, key: Variant, n: = 1) -> void :
	if phase:
		note(_count.bind(table, key, n))
	elif PoseCrew.passing:
		_late_mx.lock()
		_late.append([1, table, key, n])
		_late_mx.unlock()
	else:
		table[key] = int(table.get(key, 0)) + n



static func push(list: Array, value: Variant) -> void :
	if phase:
		note(_push.bind(list, value))
	elif PoseCrew.passing:
		_late_mx.lock()
		_late.append([2, list, value, null])
		_late_mx.unlock()
	else:
		list.append(value)








static func stat(table: Dictionary, key: Variant, n: Variant = 1) -> void :
	if not phase and not PoseCrew.passing:
		table[key] = table.get(key, 0) + n
		return
	if not tally_on:
		return
	if phase:
		note(_stat.bind(table, key, n))
	else:
		_late_mx.lock()
		_late.append([3, _stat.bind(table, key, n), null, null])
		_late_mx.unlock()


static func _stat(table: Dictionary, key: Variant, n: Variant) -> void :
	kept_late += 1
	table[key] = table.get(key, 0) + n


static func _keep(table: Dictionary, key: Variant, value: Variant) -> void :
	kept_late += 1
	table[key] = value


static func _count(table: Dictionary, key: Variant, n: int) -> void :
	kept_late += 1
	table[key] = int(table.get(key, 0)) + n


static func _push(list: Array, value: Variant) -> void :
	kept_late += 1
	list.append(value)










static var tallied: = 0

static var _game_ref: WeakRef = null
static var _tally_at: = {}
static var _tally_cls: = {}







static var tally_on: bool = (OS.has_feature("editor") or UserArgs.args.has("--crewtally"))\
and not UserArgs.args.has("--nocrewtally")


static func tally(key: StringName, n: Variant = 1) -> bool:
	if not tally_on:
		return false
	var s: Soldier = _by_id[_calls.owner()]
	if s == null:
		_late_mx.lock()
		_late.append([4, key, n, null])
		_late_mx.unlock()
		return false
	var d: Dictionary = s.crew_tally
	var was = d.get(key)
	d[key] = n if was == null else was + n
	return false



static func _tally_add(key: StringName, n: Variant) -> void :
	var at = _tally_at.get(key)
	if at == null:
		if _tally_cls.is_empty():
			for c in ProjectSettings.get_global_class_list():
				_tally_cls[StringName(c["class"])] = String(c["path"])
		var k: = String(key)
		if k.begins_with("game."):

			at = [null, StringName(k.substr(5)), true]
		elif k.begins_with("res://"):

			var cut: = k.rfind(":")
			at = [load(k.left(cut)) as GDScript, StringName(k.substr(cut + 1))]
		else:
			var parts: = k.split(".")
			var sc: GDScript = load(String(_tally_cls.get(StringName(parts[0]), ""))) as GDScript\
			if _tally_cls.has(StringName(parts[0])) else null
			at = [sc, StringName(parts[1] if parts.size() > 1 else "")]
		_tally_at[key] = at
	var holder: Object = at[0]
	if holder == null:
		var own: bool = (at as Array).size() > 2
		holder = _game_ref.get_ref() if own and _game_ref != null else null
		if holder == null:
			if not own:
				push_error("TickCrew.tally: no script for %s" % key)
			return
	holder.set(at[1], holder.get(at[1]) + n)
	tallied += 1



static func keep_flush() -> void :
	if _late.is_empty():
		return
	for r in _late:
		match int(r[0]):
			0: _keep(r[1], r[2], r[3])
			1: _count(r[1], r[2], int(r[3]))
			2: _push(r[1], r[2])
			3:
				if (r[1] as Callable).is_valid():
					(r[1] as Callable).call()
			4: _tally_add(r[1], r[2])
	_late.clear()









static var static_written: = PackedStringArray()
static var _sw: Array = []
static var _sw_before: = PackedInt64Array()
static var _sw_seen: = {}


static func _statics_scan(dir: String) -> void :
	for f in DirAccess.get_files_at(dir):
		if not f.ends_with(".gd") or f == "tick_crew.gd":
			continue
		var sc: = load(dir + "/" + f) as GDScript
		if sc == null:
			continue
		var names: = PackedStringArray()
		for p in sc.get_property_list():
			if int(p.usage) & PROPERTY_USAGE_SCRIPT_VARIABLE == 0:
				continue
			var t: = int(p.type)

			if t == TYPE_ARRAY or t == TYPE_DICTIONARY or t >= TYPE_PACKED_BYTE_ARRAY or t == TYPE_NIL:
				names.append(String(p.name))
		if not names.is_empty():
			_sw.append([sc, names, f])
	for d in DirAccess.get_directories_at(dir):
		_statics_scan(dir + "/" + d)



static func _one(e) -> int:
	match typeof(e):
		TYPE_OBJECT:
			return int((e as Object).get_instance_id()) if is_instance_valid(e) else 7
		TYPE_ARRAY:
			return (e as Array).size() + 11
		TYPE_DICTIONARY:
			return (e as Dictionary).size() + 13
		TYPE_NIL:
			return 3
	return hash(e)


static func _shallow(v) -> int:
	var t: = typeof(v)
	if t == TYPE_ARRAY:
		var a: Array = v
		var h: = a.size() * 1000003 + 1
		for e in a:
			h = (h * 31 + _one(e)) & 4611686018427387903
		return h
	if t == TYPE_DICTIONARY:
		var d: Dictionary = v
		var h: = d.size() * 1000003 + 2
		for k in d:
			h = (h + (_one(k) & 4294967295) * 131 + (_one(d[k]) & 4294967295)) & 4611686018427387903
		return h
	if t >= TYPE_PACKED_BYTE_ARRAY:
		return hash(v)
	return 0


static func _statics_hashes() -> PackedInt64Array:
	var out: = PackedInt64Array()
	for row in _sw:
		var sc: GDScript = row[0]
		for nm in (row[1] as PackedStringArray):
			out.append(_shallow(sc.get(nm)))
	return out





static var _said: = {}


static func _audit_say() -> void :
	for nm in audit_names():
		var s: = String(nm)
		if _said.has(s):
			continue
		_said[s] = true
		if s.begins_with("static ") or s.begins_with("written by name") or s.begins_with("copy written")\
		or s.begins_with("container "):
			push_error("Defilade crew: " + s)


static func _statics_before() -> void :
	if _sw.is_empty():
		_statics_scan("res://scripts")
	_sw_before = _statics_hashes()


static func _statics_after(where: = "") -> void :
	var now: = _statics_hashes()
	if now.size() != _sw_before.size():
		return
	var i: = 0
	for row in _sw:
		for nm in (row[1] as PackedStringArray):
			if now[i] != _sw_before[i]:
				var key: = "%s:%s%s" % [String(row[2]), nm, where]
				if not _sw_seen.has(key):
					_sw_seen[key] = true
					static_written.append("static container written in place " + key)

					_said["static container written in place " + key] = true
					push_error("Defilade crew: static container written in place %s" % key)
			i += 1


static func line() -> String:
	return "tick crew: %s | %d phases, %d bodies and %d minds on the workers, %d effects landed in turn (%d late) | last phase %d men, %.2f ms" % [
		"on" if on else ("off" if engine_ok else "off (the engine has no fifteenth part)"), phases, ticked, minds, landed, late, 
		last_men, float(last_us) / 1000.0]
