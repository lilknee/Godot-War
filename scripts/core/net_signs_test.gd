extends RefCounted


















static var on: = UserArgs.args.has("--nettest-signs")
const TAKE: = preload("res://scripts/units/sign_take.gd")
const POSE: = preload("res://scripts/units/sign_pose.gd")

const START: = 48.0

const EVERY: = 4.4

const FAST: = 9.0

static var LIST: Array = [SoldierPose.Sign.HALT, SoldierPose.Sign.RALLY, 25, 21, SoldierPose.Sign.ENEMY_AHEAD, 45, SoldierPose.Sign.COVER_ME]

static var _t: = 0.0
static var _staged: = false
static var _men: Array = []
static var _host: = {}
static var _j: = {}
static var _where: = ""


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
		if _t < float(rec.due) or int(rec.n) >= LIST.size():
			continue
		rec.due = _t + EVERY
		var kind: int = LIST[int(rec.n)]
		rec.n = int(rec.n) + 1
		var ahead: = - s.global_transform.basis.z
		if kind == 45:
			s.sign_shown_at = -100.0
			SquadSigns.extra(s, kind, s.global_position + ahead * 6.0 + Vector3.UP * 1.4, true)
		else:
			s.signal_to(kind, s.global_position + ahead * 20.0 + s.global_transform.basis.x * -9.0 + Vector3.UP * 1.3, kind == SoldierPose.Sign.ENEMY_AHEAD)
		if s.sign_kind != SoldierPose.Sign.NONE:
			(rec.made as Array).append(int(s.sign_kind))


static func _stage(game: Node) -> void :
	var team: = int(game.player_team)
	var near: = Vector3.INF
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and not s.downed and int(s.team) == team and s.carrier == null:
			near = s.global_position
			break
	if near == Vector3.INF:
		print("[nettest] signs: no man of the host's to stage beside")
		return
	var inward: Vector3 = game._inward(team) if game.has_method("_inward") else Vector3(0, 0, 1)
	for i in 3:
		var at: Vector3 = near + Vector3(inward.z, 0.0, - inward.x) * (float(i) - 1.0) * 2.2 + inward * 3.0
		if game.has_method("_free_spot"):
			at = game._free_spot(at)
		var b: SoldierBrain = game.spawn_rts_infantry(team, at, SoldierClass.Kind.RIFLEMAN)
		if b == null or b.body == null:
			continue
		b.suspended = true
		b.body.hp = 100000.0
		b.body.halt()
		b.body.stop_aiming()
		_host[_men.size()] = {"id": 0, "n": 0, "made": [], "due": _t + 2.0 + float(i) * 0.7}
		_men.append(b)
	_where = str(near.snappedf(1.0))
	print("[nettest] signs: %d riflemen of the host's staged by %s" % [_men.size(), _where])


static func client_tick(game: Node) -> void :
	var ng = game.get("net_game")
	if ng == null:
		return
	for s: Soldier in game.soldiers:
		if not is_instance_valid(s) or s.dead or s._pose == null:
			continue
		var nm: = str(ng.id_of(s))
		var kind: = int(s.sign_kind)
		if kind == 0 and not _j.has(nm):
			continue
		if not _j.has(nm):
			_j[nm] = {"kinds": {}, "fast": 0.0, "fast_kind": 0, "sling": 0.0, "last": Vector3.INF, "frame": -1, "posed": -1.0, "hw": Vector3.ZERO, 
				"arm": 0, "tick": 0.0, "st": 0.0, "pos": Vector3.ZERO, "yaw": 0.0, "pt": 0.0, "why": ""}
		var r: Dictionary = _j[nm]
		var p: SoldierPose = s._pose
		var w: float = POSE.weight(p) if TAKE.on else p.sign_blend
		if kind != 0:
			var ks: Dictionary = r.kinds
			ks[str(kind)] = maxf(float(ks.get(str(kind), 0.0)), w)
			r.sling = maxf(float(r.sling), p.sign_sling)


		var hw: Vector3 = p.hand_world[p._sign_arm]
		if hw == r.hw and float(r.posed) >= 0.0:
			continue
		r.hw = hw
		r.posed = p._t
		var now: = Engine.get_physics_frames()
		var gone: float = float(now - int(r.frame)) / float(Engine.physics_ticks_per_second) if int(r.frame) >= 0 else 1.0
		r.frame = now
		var arm: int = p._sign_arm
		var drawn: float = p.sign_man.t if p.sign_man != null else 0.0
		var at: Vector3 = s.global_transform.affine_inverse() * hw
		var last: Vector3 = r.last
		if last.is_finite() and w > 0.01 and gone > 0.001 and gone < 0.2:



			var ran: float = drawn - float(r.st) if drawn > float(r.st) else 0.0
			var v: float = at.distance_to(last) / maxf(gone, ran)
			r.tick = maxf(float(r.tick), at.distance_to(last) / gone)
			if v > float(r.fast):
				r.fast = v
				r.fast_kind = kind

				r.why = "arm %d after %d, its clock %.2f after %.2f of %.2f, %.0f ms by the tick and %.0f by the pose, the hand %.2f m in the man's frame, the man %.2f m and %.0f deg, shown %.2f, posture %.2f" % [arm, int(r.arm), 
					drawn, float(r.st), s._sign_len, gone * 1000.0, (p._t - float(r.pt)) * 1000.0, at.distance_to(last), 
					s.global_position.distance_to(r.pos), rad_to_deg(absf(angle_difference(s.global_rotation.y, float(r.yaw)))), w, s.crouch_amount]
		r.last = at
		r.arm = arm
		r.st = drawn
		r.pos = s.global_position
		r.yaw = s.global_rotation.y
		r.pt = p._t


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	var out: = {}
	for nm in _j:
		var d: Dictionary = (_j[nm] as Dictionary).duplicate(true)
		for k in ["last", "pos", "yaw", "pt", "st", "arm", "hw"]:
			d.erase(k)
		out[nm] = d
	r["signs"] = out


static func finish(last: Dictionary, _game: Node) -> int:
	if not on:
		return 0
	if _host.is_empty():
		print("[nettest] SKIP  THE HAND SIGNALS: nothing staged -- a longer --nettest= (the stage is %d s after live)" % int(START))
		return 0
	var j: Dictionary = last.get("signs", {})
	var fails: = 0
	var made: = 0
	var drew: = 0
	var missed: = ""
	var fast: = 0.0
	var fast_kind: = 0
	var why: = ""
	var tick: = 0.0
	var sling: = 0.0
	for i in _host.keys():
		var h: Dictionary = _host[i]
		var r: Dictionary = j.get(str(int(h.id)), {})
		var ks: Dictionary = r.get("kinds", {})
		for k in h.made:
			made += 1
			if float(ks.get(str(k), 0.0)) >= 0.95:
				drew += 1
			else:
				missed += "%s %.2f; " % [TAKE.name_of(int(k)), float(ks.get(str(k), 0.0))]
		if float(r.get("fast", 0.0)) > fast:
			fast = float(r.fast)
			fast_kind = int(r.get("fast_kind", 0))
			why = str(r.get("why", ""))
		sling = maxf(sling, float(r.get("sling", 0.0)))
		tick = maxf(tick, float(r.get("tick", 0.0)))
	if not TAKE.on:
		print("[nettest] CONTROL THE HAND SIGNALS off: the old poses, %d made, %d drawn; the fastest hand %.1f m/s by its clock and %.1f by the tick, %s: %s" % [made, drew, fast, tick, TAKE.name_of(fast_kind), why])
		return 0
	var lines: = [
		[made >= _host.size() * (LIST.size() - 1), "the host's men made their signals on the takes (%d by %d men at %s)" % [made, _host.size(), _where]], 
		[made > 0 and drew == made, "the joiner drew every one of them whole (%d of %d%s)" % [drew, made, "; " + missed if missed != "" else ""]], 
		[fast < FAST, "...the signalling hand never jumped (the fastest %.1f m/s by its clock and %.1f by the tick, %s%s)" % [fast, tick, TAKE.name_of(fast_kind), "" if fast < FAST else ": " + why]], 
		[sling > 0.95, "...the rifle on its sling for the one made with both hands (%.2f)" % sling], 
	]
	for l in lines:
		print("[nettest] %s  THE HAND SIGNALS: %s" % ["PASS" if bool(l[0]) else "FAIL", l[1]])
		if not bool(l[0]):
			fails += 1
	return fails
