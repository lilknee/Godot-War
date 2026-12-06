extends RefCounted






















static var on: = UserArgs.args.has("--nettest-droptake")
const TAKE: = preload("res://scripts/units/trench_drop_take.gd")


const START: = 50.0

const JUMPS: = 3
const REST: = 1.2

const JUMP: = 0.04
const JUMP_X: = 2.5


static var _t: = 0.0
static var _staged: = false
static var _men: Array = []


static var _host: = {}
static var _where: = ""



static var _j: = {}
static var _jprev: = {}
static var _wired: = {}



static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	if _t < START:
		return
	if not _staged:
		_staged = true
		_stage(game)
	var ng = game.get("net_game")
	for i in _men.size():
		var b: SoldierBrain = _men[i]
		if not is_instance_valid(b) or b.body == null or b.body.dead:
			continue
		var s: Soldier = b.body
		var rec: Dictionary = _host[i]
		if ng != null and int(rec.id) == 0:
			rec.id = int(ng.id_of(s))
		var now: = s.traversing_trench()
		if now and not bool(rec.was) and s.trench_traverse == Soldier.TrenchTraverse.JUMP_IN:
			rec.jumps = int(rec.jumps) + 1
			if TAKE.on():
				rec.take = int(rec.take) + 1
		rec.was = now
		if now or int(rec.jumps) >= JUMPS:
			continue
		if s.global_position.y < -0.9:
			rec.in_t = float(rec.in_t) + delta
			if float(rec.in_t) >= REST:
				rec.in_t = 0.0
				_send(s, rec)


static func _send(s: Soldier, rec: Dictionary) -> void :
	var deck: Vector3 = rec.deck
	var goal: Vector3 = rec.goal
	s.halt()
	s.global_position = deck
	var way: = Vector3(goal.x - deck.x, 0.0, goal.z - deck.z).normalized()
	s.face(way, true)
	s.rotation.y = atan2( - way.x, - way.z)
	s.follow(PackedVector3Array([goal]), Soldier.WALK_SPEED)



static func _stage(game: Node) -> void :
	var team: = int(game.player_team)
	var near: = Vector3.INF
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and not s.downed and int(s.team) == team and s.carrier == null:
			near = s.global_position
			break
	var tn = game.get("trench")
	if near == Vector3.INF or tn == null:
		print("[nettest] droptake: no man of the host's, or no trench net, to stage beside")
		return
	var lips: = _open_lips(game, tn, near)
	if lips.is_empty() and game.has_method("_home"):

		var home: Vector3 = game._home(team)
		var inward: Vector3 = game._inward(team)
		var across: = Vector3(inward.z, 0.0, - inward.x)
		var mid: Vector3 = game._free_spot(home + inward * 40.0) if game.has_method("_free_spot") else home + inward * 40.0
		var line: = PackedVector2Array()
		for k in range(-3, 4):
			line.append(Vector2(mid.x, mid.z) + Vector2(across.x, across.z) * 3.0 * float(k))
		var id: int = tn.plan_stroke(line, FrontWorks.Kind.FIRE, Vector2(inward.x, inward.z), team)
		tn.dig_stroke_now(id, true)
		lips = _open_lips(game, tn, mid)
		_where = "a fire trench dug at %s" % str(mid.snappedf(0.1))
	else:
		_where = "the map's own trench"
	if lips.is_empty():
		print("[nettest] droptake: no open lip to stage at (%s)" % _where)
		return
	for i in mini(2, lips.size()):
		var cp: CoverPoint = lips[(i * maxi(1, int(lips.size() * 0.5))) % lips.size()]
		var out: = Vector3( - cp.normal.x, 0.0, - cp.normal.z).normalized()
		var deck: = Vector3(cp.brace_at.x, 0.0, cp.brace_at.z) + out * 3.2
		var goal: = Vector3(cp.brace_at.x, - TrenchNet.DEPTH, cp.brace_at.z) - out * 0.8
		var b: SoldierBrain = game.spawn_rts_infantry(team, deck, SoldierClass.Kind.RIFLEMAN)
		if b == null or b.body == null:
			continue
		b.suspended = true
		b.body.hp = 100000.0
		var rec: = {"id": 0, "jumps": 0, "take": 0, "in_t": 0.0, "deck": deck, "goal": goal, "was": false}
		_host[_men.size()] = rec
		_men.append(b)
		_send(b.body, rec)
	print("[nettest] droptake: %d riflemen of the host's staged at %s, %d open lips there" % [_men.size(), _where, lips.size()])



static func _open_lips(game: Node, tn, at: Vector3) -> Array:
	var found: = []
	for cp: CoverPoint in tn.slots:
		if cp.brace_at.x == INF or Vector2(cp.position.x - at.x, cp.position.z - at.z).length() > 120.0:
			continue
		var q: = PhysicsRayQueryParameters3D.create(cp.brace_at + Vector3.UP * 0.25, cp.brace_at + Vector3.UP * 2.5)
		q.collide_with_areas = false
		if not (game as Node3D).get_world_3d().direct_space_state.intersect_ray(q).is_empty():
			continue
		found.append(cp)
	found.sort_custom( func(a: CoverPoint, b: CoverPoint):
		return Vector2(a.position.x - at.x, a.position.z - at.z).length() < Vector2(b.position.x - at.x, b.position.z - at.z).length())
	return found



static func client_tick(game: Node) -> void :
	var ng = game.get("net_game")
	if ng == null:
		return
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var jumping: bool = s.trench_traverse == Soldier.TrenchTraverse.JUMP_IN
		var nm: = str(ng.id_of(s))
		if not jumping and not _j.has(nm):
			continue
		if not _j.has(nm):
			_j[nm] = {"frames": 0, "take": 0, "jumps": 0, "len": [], "jumps_drawn": 0, "step_worst": 0.0, "low": INF, 
				"draws": 0, "gap_worst": 0, "at": []}
		var r: Dictionary = _j[nm]
		var was: bool = bool(_jprev.get(nm, false))
		if jumping:
			var lens: Array = r.len
			if not was:
				r.jumps = int(r.jumps) + 1
				lens.append(0)
			r.frames = int(r.frames) + 1
			if not lens.is_empty():
				lens[lens.size() - 1] = int(lens[lens.size() - 1]) + 1
			if s._pose != null and s._pose.drop_take:
				r.take = int(r.take) + 1
			if not _wired.has(nm) and s._skel != null:
				_wired[nm] = {"prev": Vector3.INF, "step": 0.0, "frame": -1}
				var man: Soldier = s
				s._skel.skeleton_updated.connect( func(): _drawn(man, nm))
		_jprev[nm] = jumping






static func _drawn(s: Soldier, nm: String) -> void :
	if not is_instance_valid(s) or s._skel == null or s._pose == null or not _j.has(nm):
		return
	var r: Dictionary = _j[nm]
	var w: Dictionary = _wired[nm]
	if s.trench_traverse != Soldier.TrenchTraverse.JUMP_IN:
		w.prev = Vector3.INF
		return
	var sk: = s._skel
	var to: = sk.global_transform
	var h: = to * sk.get_bone_global_pose(sk.find_bone("Hips")).origin
	var frame: = int(Engine.get_process_frames())
	var gap: = maxi(1, frame - int(w.frame))
	var prev: Vector3 = w.prev
	r.draws = int(r.draws) + 1
	if prev.is_finite():
		var step: = h.distance_to(prev) / float(gap)
		r.gap_worst = maxi(int(r.gap_worst), gap)
		if step > JUMP and step > float(w.step) * JUMP_X:
			r.jumps_drawn = int(r.jumps_drawn) + 1
			var at: Array = r.at
			if at.size() < 8:
				at.append("u %.2f step %.3f last %.3f gap %d" % [s.trench_traverse_phase, step, float(w.step), gap])
		r.step_worst = maxf(float(r.step_worst), step)
		w.step = step
	w.prev = h
	w.frame = frame
	r.low = minf(float(r.low), h.y)


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["droptake"] = _j.duplicate(true)



static func finish(last: Dictionary, game: Node) -> int:
	if not on:
		return 0
	var control: = not TAKE.on()
	if _host.is_empty():
		print("[nettest] SKIP  THE JUMP INTO A TRENCH: nothing staged -- a longer --nettest= (the stage is %d s after live)" % int(START))
		return 0
	var j: Dictionary = last.get("droptake", {})
	var fails: = 0
	var host_jumps: = 0
	var host_take: = 0
	var seen: = 0
	var drew_all: = true
	var drew_s: = ""
	var jumps: = 0
	var step_worst: = 0.0
	var low: = INF
	var gap_worst: = 0
	var draws: = 0
	var at_s: = ""
	var len_ok: = true
	var len_s: = ""
	var want_frames: = TAKE.length() * float(Engine.physics_ticks_per_second)
	for i in _host.keys():
		var h: Dictionary = _host[i]
		host_jumps += int(h.jumps)
		host_take += int(h.take)
		var r: Dictionary = j.get(str(int(h.id)), {})
		var frames: = int(r.get("frames", 0))
		var take: = int(r.get("take", 0))
		seen += int(r.get("jumps", 0))
		drew_all = drew_all and frames > 0 and float(take) / float(maxi(frames, 1)) >= 0.9
		drew_s += "man %d: %d of %d frames, %d jumps; " % [int(i), take, frames, int(r.get("jumps", 0))]
		jumps += int(r.get("jumps_drawn", 0))
		gap_worst = maxi(gap_worst, int(r.get("gap_worst", 0)))
		draws += int(r.get("draws", 0))
		for a in r.get("at", []):
			at_s += "[%s] " % str(a)
		step_worst = maxf(step_worst, float(r.get("step_worst", 0.0)))
		low = minf(low, float(r.get("low", INF)))
		for n in r.get("len", []):
			len_ok = len_ok and absf(float(n) - want_frames) <= want_frames * 0.15
			len_s += "%d " % int(n)
	print("[nettest] droptake: the joiner posed the jumpers %d times, at most %d frames apart; jumps at %s" % [draws, gap_worst, 
		at_s if at_s != "" else "none"])
	if control:

		print("[nettest] CONTROL THE JUMP INTO A TRENCH off: the old arc, %d jumps on the host; on the joiner its drawn pelvis jumped %d times, the longest step %.3f m a frame, the lowest %.2f m" % [
			host_jumps, jumps, step_worst, low])
		return 0
	var lines: = [
		[host_jumps > 0 and host_take == host_jumps, "the host jumped the staged men in on the take (%d of %d jumps, at %s)" % [host_take, host_jumps, _where]], 
		[drew_all and seen >= host_jumps - 1, "the joiner drew the take on every jump in of theirs (%s)" % drew_s], 
		[jumps == 0, "...its drawn pelvis never jumped while he dropped (%d jumps, the longest step %.3f m a frame)" % [jumps, step_worst]], 
		[low < - TrenchNet.DEPTH + 0.6, "...and came down into the trench (the drawn pelvis's lowest %.2f m, the floor %.2f)" % [low, - TrenchNet.DEPTH]], 
		[len_ok and len_s != "", "...each jump the take's length, %.0f ticks (%s)" % [want_frames, len_s.strip_edges()]], 
	]
	for l in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(l[0]) else "FAIL", l[1]])
		if not bool(l[0]):
			fails += 1
	return fails
