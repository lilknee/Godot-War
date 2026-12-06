class_name RtsRecon
extends RefCounted





























static var enabled: = not UserArgs.args.has("--noairecon")

const RECON_TEAM: = preload("res://scripts/units/recon_team.gd")


const FIRST_MEN: = 14
const EACH_MEN: = 20


const STAND_OFF: = 85.0
const LOOKS: = 24
const SPREAD: = 36.0


const REPOST: = 30.0
const MOVED: = 40.0

const BETTER: = 1.5


static var _posts: = {}

static var stats: = {}


static func _stat(team: int, k: String) -> void :
	var st: Dictionary = stats.get(team, {})
	st[k] = int(st.get(k, 0)) + 1
	stats[team] = st





static func want(cmd, team: int) -> int:
	var men: int = cmd._men(team)
	if men < FIRST_MEN:
		return 0
	var cap: = clampi(int(RtsSettings.i().ai_recon_max), 0, 4)
	return mini(1 + (men - FIRST_MEN) / EACH_MEN, cap)



static func have(cmd, team: int) -> int:
	return int(cmd._class_count(team, SoldierClass.Kind.SNIPER))\
	+ int(cmd._queued_class(team, SoldierClass.Kind.SNIPER))




static func answer(cmd, team: int, hold: float) -> bool:
	if not enabled or not RECON_TEAM.enabled or cmd == null:
		return false
	var w: = want(cmd, team)
	var h: = have(cmd, team)
	if w <= h:
		return false
	if not cmd._can_produce(team, Facility.Kind.BARRACKS, SoldierClass.Kind.SNIPER):
		return false
	if not cmd._order_unit(team, Facility.Kind.BARRACKS, SoldierClass.Kind.SNIPER, 
			hold + float(cmd._lorry_hold(team))):
		return false
	_stat(team, "bought")
	var notes = cmd.get("_last_note")
	if notes is Dictionary:
		notes[team] = "a recon pair, its eyes and its long rifle: %d of %d" % [h + 1, w]
	return true






static func command(cmd, team: int, free: Array) -> int:
	if not enabled or cmd == null:
		return 0
	var held: = 0
	var pic = cmd._pic(team)
	var ref: Vector3 = _ref(cmd, team)
	for sq in free.duplicate():
		if not is_instance_valid(sq) or int(sq.team) != team or not sq.has_meta(&"recon")\
		or (sq.alive() as Array).is_empty():
			continue
		free.erase(sq)
		var war = cmd.get("war")
		if war != null and war.get("force") != null:
			war.force.release(sq)
		held += 1
		var known: Array = []
		if pic != null:
			for c in pic.contact_list():
				known.append(c.pos)
		var anchor: Vector3 = pic._their_anchor() if pic != null else Vector3.INF
		var target: = _target(known, ref, anchor)
		if target == Vector3.INF:
			continue
		_post(cmd.game, team, sq, target, ref, cmd._now(), func(at: Vector3) -> void :
			cmd._assign(sq, {"at": at, "task": RtsCommander.Task.SCOUT, "score": 2.0, 
				"ref": null}))
	return held






static func field_step(game: Node, team: int, seen: Dictionary, ours: Vector3, 
		their_home: Vector3, now: float) -> void :
	if not enabled or game == null:
		return
	var known: Array = []
	for id in seen:
		var r: Dictionary = seen[id]
		if not bool(r.get("hull", false)):
			known.append(r.pos)
	for sq in game.squads:
		if not is_instance_valid(sq) or int(sq.team) != team or not sq.has_meta(&"recon")\
		or (sq.alive() as Array).is_empty() or bool(sq.get("player")) or _campaign_owned(sq):
			continue
		var ref: Vector3 = ours if ours != Vector3.INF else sq.centre()
		var target: = _target(known, ref, their_home)
		if target == Vector3.INF:
			continue
		_post(game, team, sq, target, ref, now, func(at: Vector3) -> void :
			sq.objective = at
			sq.cmd = Squad.Cmd.MOVE
			sq.cmd_at = at)




static func _campaign_owned(sq) -> bool:
	for m in sq.alive():
		if m.body != null and is_instance_valid(m.body) and m.body.has_meta(&"campaign_unit"):
			return true
	return false




static func _target(known: Array, ref: Vector3, anchor: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_d: = INF
	for p in known:
		var d: float = (p as Vector3).distance_squared_to(ref)
		if d < best_d:
			best_d = d
			best = p
	return best if best != Vector3.INF else anchor



static func _ref(cmd, team: int) -> Vector3:
	var fr: Dictionary = cmd.front_line(team) if cmd.has_method("front_line") else {}
	var a = fr.get("anchor")
	if a is Fob and is_instance_valid(a):
		return (a as Fob).global_position
	if a is Vector3:
		return a
	return cmd._team_centre(team)





static func _post(game: Node, team: int, sq, target: Vector3, ref: Vector3, now: float, 
		order: Callable) -> void :
	var id: int = sq.get_instance_id()
	var t = _team_of(sq)
	if t != null and t.scoped:
		return
	if t != null and float(t.get("_break_t")) > -100000000.0 and t._clock() - float(t._break_t) < 12.0:
		return
	var p: Dictionary = _posts.get(id, {})
	if not p.is_empty() and now - float(p.t) < REPOST\
	and (p.aim as Vector3).distance_to(target) < MOVED:
		return
	var best: = spot(game, team, target, ref)
	if best.is_empty():
		return
	var at: Vector3 = best.at
	if not p.is_empty() and (p.aim as Vector3).distance_to(target) < MOVED\
	and float(best.score) < float(p.get("score", - INF)) + BETTER:
		p.t = now
		return
	order.call(at)


	if t != null:
		t.set_watch(target - at)
	_posts[id] = {"at": at, "aim": target, "t": now, "score": float(best.score)}
	_stat(team, "posted" if p.is_empty() else "moved")



static func _team_of(sq):
	for m in sq.alive():
		if m.body != null and is_instance_valid(m.body):
			var t = m.body.recon_team
			if t != null and is_instance_valid(t):
				return t
	return null






static func spot(game: Node, team: int, target: Vector3, ref: Vector3) -> Dictionary:
	if game == null or target == Vector3.INF:
		return {}
	var d: = Vector3(target.x - ref.x, 0.0, target.z - ref.z)
	var dist: = d.length()
	var dir: = d / dist if dist > 1.0 else Vector3.FORWARD
	var side: = Vector3( - dir.z, 0.0, dir.x)
	var base: = target - dir * minf(STAND_OFF, dist)
	var ar = game.get("arena")
	var tr = game.get("trench")
	var space: PhysicsDirectSpaceState3D = game.get_world_3d().direct_space_state
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector3i(int(target.x), team, int(target.z)))
	var best: = {}
	for i in LOOKS:
		var off: = side * rng.randf_range( - SPREAD, SPREAD)\
		+ dir * rng.randf_range( - SPREAD * 0.5, SPREAD * 0.35)
		var p: Vector3 = game._free_spot(base + off) if game.has_method("_free_spot")\
		else base + off
		var s: = 0.0
		if ar != null and ar.building_at(p, 0.2) != null:
			s += 3.0
		elif tr != null and tr.contains_point(p):
			s += 2.5
		elif ar != null and ar.growth != null:
			for tree in ar.growth.trees_near(p, SoldierBrain.TREE_HIDE_REACH):
				if float(tree.d) < float(tree.crown) and SoldierBrain.hides(tree.id):
					s += 2.5
					break
		var eye: = Vector3(p.x, p.y + 1.6, p.z)
		var aim: = Vector3(target.x, 1.2, target.z)
		var q: = PhysicsRayQueryParameters3D.create(eye, eye + (aim - eye).limit_length(90.0), 
			Soldier.LAYER_WORLD)
		if space.intersect_ray(q).is_empty():
			s += 2.0
		s -= absf(Vector3(p.x - target.x, 0.0, p.z - target.z).length() - STAND_OFF) * 0.03
		if best.is_empty() or s > float(best.score):
			best = {"at": p, "score": s}
	return best



static func report(team: int) -> String:
	var st: Dictionary = stats.get(team, {})
	if st.is_empty():
		return ""
	return " recon[bought=%d posted=%d moved=%d]" % [int(st.get("bought", 0)), 
		int(st.get("posted", 0)), int(st.get("moved", 0))]
