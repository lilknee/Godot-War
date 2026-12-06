class_name ParlFrontStage
extends Node




















const STEP_S: = 0.25

const PHASES: = [
	["loggia", Vector3(-0.4, 5.6, 1.9), 30.0], 
	["door", Vector3(-3.7, 5.6, -10.4), 30.0], 
	["deep", Vector3(-5.0, 5.6, -19.3), 30.0], 
	["right", Vector3(15.5, 5.6, -20.0), 35.0], 
	["loggia again", Vector3(-0.4, 5.6, 1.9), 35.0], 
	["down", Vector3(4.2, 0.0, 24.3), 35.0], 
]
const KINDS: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.ROCKET, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.MEDIC, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.MARKSMAN, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.SUPPORT]

var game: Node = null
var parl = null
var stair_men: Array = []
var tower_men: Array = []


var stair_sq: Squad = null
var loose: = UserArgs.args.has("--pfs-loose")

var tower_of: = {}
var _t: = 0.0
var _acc: = 0.0
var _phase: = -1
var _phase_t: = 0.0
var _phase_len: = 0.0
var _k: = 1.0
var _done: = false

var _m: = {}

var _tally: = {}
var _fired0: = 0
var _freed0: = 0
var _walks0: = 0
var _arrive: = {}


func _ready() -> void :
	parl = ParliamentStage.parl
	for a: String in UserArgs.args:
		if a.begins_with("--pfs-secs="):
			_k = maxf(0.2, float(a.substr(11)))
	_stand_squads()
	game.look_at_ground(parl.wp(Vector3(0.0, 0.0, 8.0)))
	print("[front] his case: %d of his men in the courtyard for the stair (%s), %d inside the gate for its towers" % [
		stair_men.size(), "sent loose" if loose else "his squad held whole", tower_men.size()])


func _stand_squads() -> void :
	var foot_z: float = parl.get_meta("stair_foot_z", 16.2)
	var sq: Squad = game._spawn_squad(0, game.squads.size(), parl.wp(Vector3(0.0, 0.0, foot_z + 10.0)), KINDS.duplicate())
	stair_sq = sq
	var i: = 0
	for br in sq.members:
		var s = br.body
		s.global_position = parl.wp(Vector3((float(i % 5) - 2.0) * 1.8, 0.1, foot_z + 8.0 + float(i / 5) * 2.2))
		s.reset_physics_interpolation()
		stair_men.append(s)
		i += 1
	var sq2: Squad = game._spawn_squad(0, game.squads.size(), parl.wp(Vector3(0.0, 0.0, 52.0)), KINDS.duplicate())
	i = 0
	for br in sq2.members:
		var s = br.body
		s.global_position = parl.wp(Vector3((float(i % 5) - 2.0) * 1.8, 0.1, 50.0 + float(i / 5) * 2.2))
		s.reset_physics_interpolation()
		tower_men.append(s)
		i += 1
	for s in stair_men + tower_men:
		ParliamentStage.sent.append(s)


func _order(men: Array, at_frame: Vector3) -> void :
	var cl = game.get("command")
	var at: Vector3 = parl.wp(at_frame)
	if cl == null:
		for s in men:
			s.brain.take_order(at, null, 2.0, true)
		return
	if loose or stair_sq == null or not is_instance_valid(stair_sq) or men != stair_men:
		cl.selected_men = men.filter( func(s): return is_instance_valid(s) and not s.dead).map( func(s): return s.brain)
	else:
		cl.select_squad(stair_sq)
	cl._order_men_to(cl._storey_target(at))
	cl.selected_men = []
	cl._held_with.clear()


func _towers_go() -> void :
	var towers: Array = [parl.get_meta("tower_gate_l"), parl.get_meta("tower_gate_r")]
	var cl = game.get("command")
	var cam: Camera3D = game.view_camera()


	var groups: = [[], []]
	for i in tower_men.size():
		groups[i % 2].append(tower_men[i])
	for k in 2:
		var t = towers[k]
		var deck: Vector3 = Vector3(t.centre.x, float(t.upper_y) + 0.2, t.centre.z)
		var from: Vector3 = cam.global_position if cam != null else deck + Vector3(40.0, 60.0, 40.0)
		var dir: Vector3 = (deck - from).normalized()
		var tg: = (0.0 - from.y) / dir.y if absf(dir.y) > 0.0001 else INF
		var ground: Vector3 = from + dir * tg if tg < INF else Vector3.INF
		var on_ground = game.arena.building_at(ground) if ground != Vector3.INF else null
		var hit = Parliament.tower_under_ray(from, dir)
		var b = hit if hit != null else on_ground
		print("[front] tower %d: the cursor on its deck reads the ground at %s (%s); the ray meets %s -> %s" % [k, 
			str(parl.lp(ground).snapped(Vector3(0.1, 0.1, 0.1))) if ground != Vector3.INF else "-", 
			"a building" if on_ground != null else "no building", "the tower" if hit == t else str(hit), 
			"its garrison" if b != null else "a walk to the ground there"])
		var men: Array = groups[k]
		if b != null and cl != null:
			cl._garrison(b, men.map( func(s): return s.brain), false)
		elif cl != null:
			cl.selected_men = men.map( func(s): return s.brain)
			cl._order_men_to(ground)
			cl.selected_men = []
		for s in men:
			var own: Vector3 = s.brain.order_at if s.brain.order_at != Vector3.INF else deck
			tower_of[s.get_instance_id()] = [t, own]
	print("[front] towers: %d men right-clicked onto the gate towers' decks" % tower_men.size())


func _next_phase() -> void :
	if _phase >= 0:
		_report(_phase == PHASES.size() - 1)
	_phase += 1
	if _phase >= PHASES.size():
		_done = true
		return
	var ph: Array = PHASES[_phase]
	_phase_t = 0.0
	_phase_len = float(ph[2]) * _k
	_tally = {"under": {}, "stone": {}, "stone_walked": 0.0, "jumps": 0, "still": {}}
	_arrive.clear()
	_fired0 = SpotGuard.fired
	_freed0 = SpotFree.freed
	_walks0 = StairWalk.walks
	_order(stair_men, ph[1])
	if _phase == 0:
		_towers_go()
	print("[front] t=%.1f phase %d '%s': nine sent to %s (the frame's)" % [_t, _phase, ph[0], str(ph[1])])


func _process(delta: float) -> void :
	if _done or parl == null or not is_instance_valid(parl):
		return
	_t += delta
	_acc += delta
	if _phase < 0:
		if _t > 2.0:
			_next_phase()
		return
	_phase_t += delta
	if _acc < STEP_S:
		return
	_acc = 0.0
	_look()
	if _phase_t >= _phase_len:
		_next_phase()


func _ramp_y(q: Vector3) -> float:
	var g = parl.get_meta("grand_stair", null)
	if g == null:
		return - INF
	if absf(q.x) > float(g.hw) or q.z < float(g.top_z) or q.z > float(g.foot_z):
		return - INF
	return (float(g.foot_z) - q.z) / float(g.going) * float(g.rise)


func _look() -> void :
	var space: PhysicsDirectSpaceState3D = parl.get_world_3d().direct_space_state
	var pq: = PhysicsPointQueryParameters3D.new()
	pq.collision_mask = 1
	pq.collide_with_areas = false
	var ph: Array = PHASES[_phase]
	for s in stair_men + tower_men:
		if s == null or not is_instance_valid(s) or s.dead:
			continue
		var id: int = s.get_instance_id()
		var p: Vector3 = s.global_position
		var q: Vector3 = parl.lp(p)
		var e: Dictionary = _m.get(id, {"last": p, "still": 0.0, "trail": [], "told": false})

		var tr: Array = e.trail
		var st: String = SoldierBrain.State.keys()[s.brain.state] if s.brain != null else "-"
		tr.append("%.2f %s %s walk=%s path=%d/%d%s" % [_t, str(q.snapped(Vector3(0.1, 0.01, 0.1))), st, str(s.stairs != null), 
			int(s.path_index), (s.path as PackedVector3Array).size(), 
			((" station %s" % str(parl.lp(s.station_at).snapped(Vector3(0.1, 0.1, 0.1)))) if s.keeping_station() else "")
			+ (" VAULTING" if s.vaulting() else "")])
		if tr.size() > 16:
			tr.pop_front()

		var ry: = _ramp_y(q)
		if ry > - INF and q.y < ry - 0.7:
			if not _tally.under.has(id):
				print("[front] t=%.1f UNDER %s at %s (the ramp %.2f over him)" % [_t, s.name, str(q.snapped(Vector3(0.1, 0.01, 0.1))), 
					ry - q.y])
				_tell(e, s)
			_tally.under[id] = float(_tally.under.get(id, 0.0)) + STEP_S

		pq.position = p + Vector3(0.0, 0.9, 0.0)
		var hits: = space.intersect_point(pq, 4)
		var solid: = false
		var what: = ""
		for h in hits:
			var c = h.get("collider")
			if c == null or c == s or (c is Soldier):
				continue
			solid = true
			what = str(c.name)
			break
		if solid:
			if not _tally.stone.has(id):
				print("[front] t=%.1f STONE %s inside %s at %s (stair walk %s)" % [_t, s.name, what, 
					str(q.snapped(Vector3(0.1, 0.01, 0.1))), str(s.stairs != null)])
				_tell(e, s)
			_tally.stone[id] = float(_tally.stone.get(id, 0.0)) + STEP_S
			if s.stairs != null:
				_tally.stone_walked = float(_tally.stone_walked) + STEP_S

		var mv: Vector3 = p - (e.last as Vector3)
		if mv.length() > 2.0:
			_tally.jumps = int(_tally.jumps) + 1
			print("[front] t=%.1f JUMP %s %.1f m to %s" % [_t, s.name, mv.length(), str(q.snapped(Vector3(0.1, 0.01, 0.1)))])
			_tell(e, s)

		var own: Vector3 = s.brain.order_at if s.brain != null and s.brain.order_at != Vector3.INF else Vector3.INF
		if tower_of.has(id):
			own = tower_of[id][1]
		var far: bool = own != Vector3.INF and p.distance_to(own) > 2.0
		if mv.length() < 0.05 and far and not s.downed:
			e.still = float(e.still) + STEP_S
			_tally.still[id] = maxf(float(_tally.still.get(id, 0.0)), float(e.still))
		else:
			e.still = 0.0

		if own != Vector3.INF and not far and absf(p.y - own.y) < 1.2 and not _arrive.has(id):
			_arrive[id] = _phase_t
		e.last = p
		_m[id] = e



func _tell(e: Dictionary, s) -> void :
	if bool(e.told):
		return
	e.told = true
	for line: String in e.trail:
		print("[front]     %s trail %s" % [s.name, line])


func _report(final: bool) -> void :
	var ph: Array = PHASES[mini(_phase, PHASES.size() - 1)]
	var there: = 0
	var firsts: Array = []
	for s in stair_men:
		if is_instance_valid(s) and _arrive.has(s.get_instance_id()):
			there += 1
			firsts.append(float(_arrive[s.get_instance_id()]))
	firsts.sort()
	var still_max: = 0.0
	var still_n: = 0
	for id in _tally.still:
		still_max = maxf(still_max, float(_tally.still[id]))
		if float(_tally.still[id]) >= 2.0:
			still_n += 1
	var under_s: = 0.0
	for id in _tally.under:
		under_s += float(_tally.under[id])
	var stone_s: = 0.0
	for id in _tally.stone:
		stone_s += float(_tally.stone[id])
	print("[front] phase %d '%s' (%.0f s): there %d/9%s; UNDER the stair %d men (%.1f man-s); STONE %d men (%.1f man-s, %.1f of it on the stair's walk); jumps %d; still 2 s+ while sent %d men (longest %.1f s); stuck %d, lifted %d; stair walks %d" % [
		_phase, ph[0], _phase_len, there, 
		(" (first %.1f s, last %.1f s)" % [firsts[0], firsts[firsts.size() - 1]]) if not firsts.is_empty() else "", 
		_tally.under.size(), under_s, _tally.stone.size(), stone_s, float(_tally.stone_walked), int(_tally.jumps), 
		still_n, still_max, SpotGuard.fired - _fired0, SpotFree.freed - _freed0, StairWalk.walks - _walks0])

	var click: Vector3 = parl.wp(ph[1])
	if ParlRoute.upper(parl, click):
		var r = ParlRoute.of(parl)
		if r.dirty or r.grid == null:
			r.build()
		var ca: Vector2i = r._open_near(r._cell(ph[1]))
		var on_floor: = 0
		var in_sight: = 0
		var odd: Array = []
		for s in stair_men:
			if not is_instance_valid(s) or s.dead or s.brain == null or s.brain.order_at == Vector3.INF:
				continue
			var own: Vector3 = s.brain.order_at
			var up: bool = ParlRoute.upper(parl, own)
			var seen: = false
			if up and ca.x >= 0:
				var cb: Vector2i = r._open_near(r._cell(parl.lp(own)))
				seen = cb.x >= 0 and r._clear(ca, cb)
			if up:
				on_floor += 1
			if seen:
				in_sight += 1
			if not (up and seen):
				odd.append("%s %s" % [s.name, str(parl.lp(own).snapped(Vector3(0.1, 0.1, 0.1)))])
		print("[front]   places: on the floor %d/9, in sight of the click %d/9%s" % [on_floor, in_sight, 
			("; off: " + ", ".join(odd)) if not odd.is_empty() else ""])

	for s in stair_men:
		if not is_instance_valid(s) or s.dead or _arrive.has(s.get_instance_id()):
			continue
		var own: Vector3 = s.brain.order_at if s.brain.order_at != Vector3.INF else Vector3.INF
		print("[front]   not there: %s at %s, his place %s, %s, walk %s, path %d/%d, why %s" % [s.name, 
			str(parl.lp(s.global_position).snapped(Vector3(0.1, 0.01, 0.1))), 
			str(parl.lp(own).snapped(Vector3(0.1, 0.1, 0.1))) if own != Vector3.INF else "-", 
			SoldierBrain.State.keys()[s.brain.state], str(s.stairs != null), int(s.path_index), 
			(s.path as PackedVector3Array).size(), str(s.brain._why)])
	if _phase == 0 or final:
		var on_deck: = 0
		for s in tower_men:
			if not is_instance_valid(s) or s.dead:
				continue
			var t = tower_of[s.get_instance_id()][0]
			if ParlRoute.on_tower(parl, s.global_position) == t:
				on_deck += 1
		print("[front] towers: on their deck %d/%d" % [on_deck, tower_men.size()])
	if final:
		var where: = []
		for s in stair_men:
			if is_instance_valid(s):
				where.append("%s %s" % [s.name, str(parl.lp(s.global_position).snapped(Vector3(0.1, 0.1, 0.1)))])
		print("[front] done: %s" % ", ".join(where))
