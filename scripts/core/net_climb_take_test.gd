extends RefCounted





















static var on: = UserArgs.args.has("--nettest-climbtake")
const TAKE: = preload("res://scripts/units/trench_climb_take.gd")
const BODY: = preload("res://scripts/units/trench_climb_body.gd")


const START: = 50.0

const CLIMBS: = 3
const REST: = 1.5
const SETTLE: = 1.0




const JUMP: = 0.06
const JUMP_X: = 2.5


static var _t: = 0.0
static var _staged: = false
static var _men: Array = []


static var _host: = {}
static var _where: = ""

static var _dug_t: = -1.0
static var _where_at: = Vector3.ZERO



static var _j: = {}
static var _jprev: = {}
static var _wired: = {}



static func host_tick(game: Node, delta: float) -> void :
	if not TAKE.enabled or not TAKE.ready():
		return
	_t += delta
	if _t < START:
		return
	if not _staged and (_dug_t < 0.0 or _t >= _dug_t + 4.0):
		_staged = true
		_stage(game)
	var ng = game.get("net_game")
	for i in _men.size():
		var bv = _men[i]
		if not is_instance_valid(bv):
			continue
		var b: SoldierBrain = bv
		if b.body == null or not is_instance_valid(b.body) or b.body.dead:
			continue
		var s: Soldier = b.body
		var rec: Dictionary = _host[i]
		if ng != null and int(rec.id) == 0:
			rec.id = int(ng.id_of(s))
		var now: = s.traversing_trench()
		if now and not bool(rec.was) and s.trench_traverse == Soldier.TrenchTraverse.CLIMB_OUT:
			rec.climbs = int(rec.climbs) + 1
			if BODY.on(s):
				rec.take = int(rec.take) + 1
		rec.was = now
		if now or int(rec.climbs) >= CLIMBS:
			continue
		if float(rec.get("go_t", -1.0)) >= 0.0 and _t >= float(rec.go_t):

			rec.go_t = -1.0
			s.follow(PackedVector3Array([rec["goal"]]), Soldier.WALK_SPEED)
		elif s.global_position.y > -0.3:
			rec.out_t = float(rec.out_t) + delta
			if float(rec.out_t) >= REST:
				rec.out_t = 0.0
				_send(s, rec)





static func _send(s: Soldier, rec: Dictionary) -> void :
	var fl: Vector3 = rec["floor"]
	var goal: Vector3 = rec["goal"]
	s.halt()
	s.global_position = fl
	var out: = Vector3(goal.x - fl.x, 0.0, goal.z - fl.z).normalized()
	s.face(out, true)
	s.rotation.y = atan2( - out.x, - out.z)
	rec.go_t = _t + (SETTLE if int(rec.climbs) > 0 else 0.0)



static func _stage(game: Node) -> void :
	var team: = int(game.player_team)
	var near: = Vector3.INF
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and not s.downed and int(s.team) == team and s.carrier == null:
			near = s.global_position
			break
	var tn = game.get("trench")
	if near == Vector3.INF or tn == null:
		print("[nettest] climbtake: no man of the host's, or no trench net, to stage beside")
		return
	var lips: = _open_lips(game, tn, near)
	if lips.is_empty() and _dug_t >= 0.0:
		lips = _open_lips(game, tn, Vector3(_where_at.x, 0.0, _where_at.z))
	if lips.is_empty() and _dug_t < 0.0 and game.has_method("_home"):

		var home: Vector3 = game._home(team)
		var inward: Vector3 = game._inward(team)
		var across: = Vector3(inward.z, 0.0, - inward.x)
		var mid: Vector3 = game._free_spot(home + inward * 40.0) if game.has_method("_free_spot") else home + inward * 40.0
		var line: = PackedVector2Array()
		for k in range(-3, 4):
			line.append(Vector2(mid.x, mid.z) + Vector2(across.x, across.z) * 3.0 * float(k))
		var id: int = tn.plan_stroke(line, FrontWorks.Kind.FIRE, Vector2(inward.x, inward.z), team)
		tn.dig_stroke_now(id, true)
		_where = "a fire trench dug at %s" % str(mid.snappedf(0.1))
		_where_at = mid
		_dug_t = _t
		_staged = false
		print("[nettest] climbtake: no trench of the map's near the host's men: %s" % _where)
		return
	elif _dug_t < 0.0:
		_where = "the map's own trench"
	if lips.is_empty():
		print("[nettest] climbtake: no open lip to stage at (%s)" % _where)
		return
	for k in lips.size():
		if _men.size() >= 2:
			break
		var cp: CoverPoint = lips[(k * 7) % lips.size()]
		var out: = Vector3( - cp.normal.x, 0.0, - cp.normal.z).normalized()
		var fl: = Vector3(cp.position.x, - TrenchNet.DEPTH, cp.position.z) - out * 0.3
		if not tn.contains_point(fl):
			continue
		var goal: = Vector3(cp.brace_at.x, 0.0, cp.brace_at.z) + out * 3.0
		var b: SoldierBrain = game.spawn_rts_infantry(team, fl, SoldierClass.Kind.RIFLEMAN)
		if b == null or b.body == null:
			continue
		b.suspended = true
		b.body.hp = 100000.0
		var rec: = {"id": 0, "climbs": 0, "take": 0, "out_t": 0.0, "floor": fl, "goal": goal, "was": false, "go_t": -1.0}
		_host[_men.size()] = rec
		_men.append(b)
		_send(b.body, rec)
	print("[nettest] climbtake: %d riflemen of the host's staged at %s, %d open lips there" % [_men.size(), _where, lips.size()])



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
		var climbing: bool = s.trench_traverse == Soldier.TrenchTraverse.CLIMB_OUT
		var nm: = str(ng.id_of(s))
		if not climbing and not _j.has(nm):
			continue
		if not _j.has(nm):
			_j[nm] = {"frames": 0, "take": 0, "climbs": 0, "len": [], "grip_n": 0, "grip_worst": 0.0, "jumps": 0, 
				"step_worst": 0.0, "at": []}
		var r: Dictionary = _j[nm]
		var was: bool = bool(_jprev.get(nm, false))
		if climbing:
			var lens: Array = r.len
			if not was:
				r.climbs = int(r.climbs) + 1
				lens.append(0)
			r.frames = int(r.frames) + 1
			if not lens.is_empty():
				lens[lens.size() - 1] = int(lens[lens.size() - 1]) + 1
			if s._pose != null and s._pose.climb_take:
				r.take = int(r.take) + 1
			if not _wired.has(nm) and s._skel != null:
				_wired[nm] = {"prev": Vector3.INF, "step": 0.0, "f": 0, "solves": -1}
				var man: Soldier = s
				s._skel.skeleton_updated.connect( func(): _drawn(man, nm))
		_jprev[nm] = climbing



static func _drawn(s: Soldier, nm: String) -> void :
	if not is_instance_valid(s) or s._skel == null or s._pose == null or not _j.has(nm):
		return
	var r: Dictionary = _j[nm]
	var w: Dictionary = _wired[nm]
	if s.trench_traverse != Soldier.TrenchTraverse.CLIMB_OUT or not s._pose.climb_take:
		w.prev = Vector3.INF
		return


	if int(s._pose.climb_solves) == int(w.solves):
		r.raw = int(r.get("raw", 0)) + 1
		return
	w.solves = int(s._pose.climb_solves)
	var sk: = s._skel
	var to: = sk.global_transform
	var hb: = sk.find_bone("Hips")
	var h: = to * sk.get_bone_global_pose(hb).origin
	var prev: Vector3 = w.prev
	var f: = Engine.get_physics_frames()
	if prev.is_finite():
		var ticks: = maxi(1, f - int(w.f))
		var pace: = h.distance_to(prev) / float(ticks)
		if pace > JUMP and pace > float(w.step) * JUMP_X:
			r.jumps = int(r.jumps) + 1
			(r.at as Array).append("t %.2f w %.2f %.3f m a tick over %d" % [s._pose.climb_take_t, 
				s._pose.trench_traverse, pace, ticks])
		r.step_worst = maxf(float(r.step_worst), pace)
		w.step = pace
	w.prev = h
	w.f = f
	var t: float = s._pose.climb_take_t
	if TAKE.grip_w(t) >= 0.95 and s._pose.trench_traverse >= 0.95:
		var crest: Vector3 = s._pose.trench_crest
		for side in ["LeftHand", "RightHand"]:
			var wr: = to * sk.get_bone_global_pose(sk.find_bone(side)).origin
			var off: = absf(wr.y - (crest.y + TAKE.WRIST_OVER))
			if off > float(r.grip_worst):
				r.grip_worst = off


				var hp: = h - crest
				r.grip_at = "t %.2f w %.2f t0 %.2f seen %s | wrist %+.2f | pelvis up %+.2f out %+.2f | cap y %.2f crest y %.2f | phase %.3f" % [
					t, s._pose.trench_traverse, s.climb_t0, str(s.climb_seen), wr.y - crest.y, hp.y, 
					Vector2(hp.x, hp.z).length(), s.global_position.y, crest.y, s.trench_traverse_phase]
		r.grip_n = int(r.grip_n) + 1


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["climbtake"] = _j.duplicate(true)



static func finish(last: Dictionary, game: Node) -> int:
	if not on:
		return 0
	if not TAKE.enabled:
		print("[nettest] SKIP  THE CLIMB OUT TAKE: --climbtake is not on")
		return 0
	if _host.is_empty():
		print("[nettest] SKIP  THE CLIMB OUT TAKE: nothing staged -- a longer --nettest= (the stage is %d s after live)" % int(START))
		return 0
	var j: Dictionary = last.get("climbtake", {})
	var fails: = 0
	var host_climbs: = 0
	var host_take: = 0
	var seen: = 0
	var drew_all: = true
	var drew_s: = ""
	var grip_worst: = 0.0
	var grip_n: = 0
	var raw_n: = 0
	var jumps: = 0
	var step_worst: = 0.0
	var len_ok: = true
	var len_s: = ""
	var want_frames: = TAKE.length() * float(Engine.physics_ticks_per_second)
	for i in _host.keys():
		var h: Dictionary = _host[i]
		host_climbs += int(h.climbs)
		host_take += int(h.take)
		var r: Dictionary = j.get(str(int(h.id)), {})
		var frames: = int(r.get("frames", 0))
		var take: = int(r.get("take", 0))
		seen += int(r.get("climbs", 0))
		drew_all = drew_all and frames > 0 and float(take) / float(maxi(frames, 1)) >= 0.9
		drew_s += "man %d: %d of %d frames, %d climbs; " % [int(i), take, frames, int(r.get("climbs", 0))]
		grip_worst = maxf(grip_worst, float(r.get("grip_worst", 0.0)))
		grip_n += int(r.get("grip_n", 0))
		raw_n += int(r.get("raw", 0))
		jumps += int(r.get("jumps", 0))
		for a in r.get("at", []):
			print("[nettest] climbtake: the joiner's man %d stepped at %s" % [int(i), str(a)])
		if r.has("grip_at"):
			print("[nettest] climbtake: the joiner's man %d's worst grip frame: %s" % [int(i), str(r.grip_at)])
		step_worst = maxf(step_worst, float(r.get("step_worst", 0.0)))
		for n in r.get("len", []):
			len_ok = len_ok and absf(float(n) - want_frames) <= want_frames * 0.15
			len_s += "%d " % int(n)
	var lines: = [
		[host_climbs > 0 and host_take == host_climbs, "the host climbed the staged men out on the take (%d of %d climbs, at %s)" % [host_take, host_climbs, _where]], 
		[drew_all and seen >= host_climbs - 1, "the joiner drew the take on every climb out of theirs (%s)" % drew_s], 
		[grip_n > 0 and grip_worst <= 0.05, "...its drawn wrists on the lip while the take gripped (%d drawn frames, the worst %.3f m off; %d skeleton updates the take did not draw, not measured)" % [grip_n, grip_worst, raw_n]], 
		[jumps == 0, "...its drawn pelvis never jumped while he climbed (%d jumps; the fastest %.3f m a tick, %.1f m/s)" % [jumps, 
			step_worst, step_worst * float(Engine.physics_ticks_per_second)]], 
		[len_ok and len_s != "", "...each climb the take's length, %.0f ticks (%s)" % [want_frames, len_s.strip_edges()]], 
	]
	for l in lines:
		print("[nettest] %s  %s" % ["PASS" if bool(l[0]) else "FAIL", l[1]])
		if not bool(l[0]):
			fails += 1
	return fails
