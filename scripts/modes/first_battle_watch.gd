class_name FirstBattleWatch
extends RefCounted











const POLL: = 0.25

const CAM_MOVE: = 9.0
const CAM_ZOOM: = 5.0
const CAM_TURN: = 0.25

const FENCE_ORDER_R: = 18.0
const FENCE_COVER_R: = 16.0

const POINT_ORDER_R: = 45.0
const POINT_CLOSER: = 25.0

const PINNED: = 0.55
const PINNED_FOR: = 5.0

const PICKET_GONE_R: = 48.0


const ATTACK_GONE_R: = 70.0
const ATTACK_LEFT_R: = 110.0

const DUG_IN_MEN: = 3

const FOB_CREW_R: = 20.0

var mission: Node = null
var game: Node = null
var team: = 0

var _t: = 0.0
var _poll_t: = 0.0
var _cam0: = {}
var cam_moved: = false
var cam_zoomed: = false
var cam_turned: = false

var deliveries: = 0
var lorries_bought: = 0
var units_bought: = 0
var bases_staked: = 0
var posts_placed: = 0
var ammo_trucks: = 0
var lorries_lost: = 0
var bases_lost: = 0

var squads_before: = -1

var attack_came: = false

var attack_t0: = -1.0
const ATTACK_BROKE_S: = 75.0


var attack_best: = INF
var attack_best_t: = -1.0

var attack_n0: = 0
const ATTACK_GAIN: = 8.0

const ATTACK_HELD_R: = 45.0
const ATTACK_STALL_S: = 40.0

const ATTACK_MAX_S: = 240.0


var attack_max_s: = ATTACK_MAX_S
var attack_broke_s: = ATTACK_BROKE_S
var attack_stall_s: = ATTACK_STALL_S
var attack_held_r: = ATTACK_HELD_R

var attack_end: = ""
var attack_end_t: = -1.0


var strokes_before: = -1

var point_d0: = -1.0

var moments: = {}
var _said: = {}
var _pinned_t: = {}
var end_choice: = ""


func setup(m: Node) -> void :
	mission = m
	game = m.get("game")
	team = int(m.get("team"))
	var net = game.get("supply")
	if net == null:
		return
	net.bought.connect(_on_bought)
	net.delivered.connect(_on_delivered)
	net.lorry_lost.connect(_on_lorry_lost)
	net.fob_captured.connect(_on_fob_captured)
	net.fob_lost.connect(_on_fob_lost)


func _on_bought(t: int, what: String, kind: int, _unit: int, _price: float) -> void :
	if t != team:
		return
	match what:
		"lorry":
			lorries_bought += 1
		"unit":
			if kind == Facility.Kind.BARRACKS:
				units_bought += 1
				if squads_before < 0:
					squads_before = our_squads().size()
		"base":
			bases_staked += 1
		"outpost":
			posts_placed += 1
		"ammo truck":
			ammo_trucks += 1


func _on_delivered(f: Fob, _amount: float) -> void :
	if f != null and is_instance_valid(f) and f.team == team:
		deliveries += 1


func _on_lorry_lost(f: Fob) -> void :
	if f != null and is_instance_valid(f) and f.team == team:
		lorries_lost += 1
		_moment("C06")


func _on_fob_captured(f: Fob, from_team: int) -> void :
	if from_team == team:
		bases_lost += 1


func _on_fob_lost(f: Fob) -> void :
	if f != null and is_instance_valid(f) and f.team == team:
		bases_lost += 1



func mark_camera() -> void :
	_cam0 = {"at": game.camera_position(), "zoom": float(game.get("_cam_zoom")), "yaw": float(game.get("_cam_yaw"))}
	cam_moved = false
	cam_zoomed = false
	cam_turned = false


func tick(delta: float) -> void :
	_t += delta
	if not _cam0.is_empty():
		var p: Vector3 = game.camera_position()
		cam_moved = cam_moved or Vector2(p.x - _cam0.at.x, p.z - _cam0.at.z).length() >= CAM_MOVE
		cam_zoomed = cam_zoomed or absf(float(game.get("_cam_zoom")) - float(_cam0.zoom)) >= CAM_ZOOM
		cam_turned = cam_turned or absf(angle_difference(float(game.get("_cam_yaw")), float(_cam0.yaw))) >= CAM_TURN
	_poll_t -= delta
	if _poll_t <= 0.0:
		_poll_t = POLL
		_poll_moments()




func _ok(o) -> bool:
	return o != null and is_instance_valid(o)



func our_squads() -> Array:
	var out: Array = []
	for sq in game.squads:
		if not _ok(sq) or int(sq.team) != team or not bool(sq.formed) or bool(sq.medical):
			continue
		if (sq.alive() as Array).is_empty():
			continue
		out.append(sq)
	return out



func our_men() -> Array:
	var out: Array = []
	for s in game.soldiers:
		if _ok(s) and int(s.team) == team and not s.dead and not s.downed and not s.surrendered:
			out.append(s)
	return out


func hq() -> Fob:
	var net = game.get("supply")
	if net == null:
		return null
	var first: Fob = null
	for f in net.fobs:
		if not _ok(f) or f.team != team or f.hp <= 0.0:
			continue
		if f.og:
			return f
		if first == null:
			first = f
	return first



func fob(staked: = false) -> Fob:
	var net = game.get("supply")
	if net == null:
		return null
	var h: = hq()
	for f in net.fobs:
		if not _ok(f) or f.team != team or f.hp <= 0.0 or f == h or f.og:
			continue
		if f.built or staked:
			return f
	return null


func outpost() -> Fob:
	var net = game.get("supply")
	if net == null:
		return null
	for f in net.posts:
		if _ok(f) and f.team == team and f.hp > 0.0 and f.outpost != null:
			return f
	return null


func barracks(built_only: bool) -> Facility:
	var net = game.get("supply")
	if net == null:
		return null
	var any: Facility = null
	for fa in net.facilities:
		if not _ok(fa) or fa.team != team or fa.kind != Facility.Kind.BARRACKS or fa.hp <= 0.0:
			continue
		if fa.built:
			return fa
		if any == null:
			any = fa
	return null if built_only else any


func vehicle(kind: int) -> Vehicle:
	var anchor: Vector3 = game.camera_position()
	var best: Vehicle = null
	var best_d: = INF
	for v in game.vehicles:
		if not _ok(v) or v.team != team or v.dead or v.kind != kind:
			continue
		var d: float = v.global_position.distance_to(anchor)
		if d < best_d:
			best = v
			best_d = d
	return best




func trench_lines() -> Array:
	var out: Array = []
	var tr = game.get("trench")
	if tr == null or not _ok(tr) or not (tr.get("strokes") is Dictionary):
		return out
	var posts: = {}


	var outposts = load("res://scripts/logistics/outpost.gd")
	for o in outposts.live:
		if o != null and is_instance_valid(o):
			posts[int(o.stroke_id)] = true
			if o.link != null:
				posts[int(o.link.sid)] = true
	for id in tr.strokes:
		var s = tr.strokes[id]
		if s == null or int(s.team) != team or posts.has(int(id)):
			continue
		var w = tr.works.get(TrenchNet.section_key(int(id), 0), null)
		var meta: Dictionary = (w as Dictionary).get("meta", {}) if w is Dictionary else {}
		if meta.has("op_at"):
			continue
		if int(id) <= strokes_before and not meta.has("hand"):
			continue
		var dug: = 0
		for k in (s.dug as Array).size():
			if bool(s.dug[k]):
				dug += 1
		out.append({"id": int(id), "line": s.line, "dug": dug, "n": (s.dug as Array).size()})
	return out


func nests() -> Array:
	var out: Array = []
	for n in game.nests:
		if _ok(n) and int(n.team) == team:
			out.append(n)
	return out



func mg_work_at() -> Vector3:
	var tr = game.get("trench")
	if tr == null or not _ok(tr):
		return Vector3.INF
	for c in tr.works:
		var w: Dictionary = tr.works[c]
		if int(w.get("team", -1)) == team and String((w.get("meta", {}) as Dictionary).get("job", "")) == TrenchNet.JOB_HMG:
			return tr.centre_of(c)
	return Vector3.INF



func mg_staked() -> bool:
	if not nests().is_empty():
		return true
	var tr = game.get("trench")
	if tr == null or not _ok(tr):
		return false
	for c in tr.works:
		var w: Dictionary = tr.works[c]
		if int(w.get("team", -1)) == team and String((w.get("meta", {}) as Dictionary).get("job", "")) == TrenchNet.JOB_HMG:
			return true
	return false






func done(cond: String) -> bool:
	var cmd = game.get("command")
	var sp: Dictionary = mission.get("spots")

	if cond.contains("|"):
		for c in cond.split("|", false):
			if done(c):
				return true
		return false
	if cond.begins_with("said_"):
		return _said.has(cond.substr(5))

	var acts = mission.get("acts")
	if acts != null:
		var a: int = acts.cond(cond)
		if a >= 0:
			return a == 1
	match cond:
		"camera_all":
			return cam_moved and cam_zoomed and cam_turned
		"squad_held":
			return _ok(cmd) and ( not (cmd.held_squads() as Array).is_empty() or not (cmd.selected_men as Array).is_empty())
		"moved_fence":
			return _sent_near(sp.get("fence", Vector3.INF), FENCE_ORDER_R) or done("covered_fence")
		"covered_fence":
			return _covered_near(sp.get("fence", Vector3.INF), FENCE_COVER_R)
		"first_load":
			return deliveries >= 1
		"hq_panel":
			return _panel_on(hq())
		"lorry_bought":
			return lorries_bought >= 1
		"barracks_staked":
			return barracks(false) != null
		"barracks_built":
			return barracks(true) != null
		"squad_bought":
			return units_bought >= 1
		"squad_out":
			return squads_before >= 0 and our_squads().size() > squads_before
		"both_held":
			if not _ok(cmd):
				return false
			var want: = mini(2, our_squads().size())
			return want > 0 and (cmd.held_squads() as Array).size() >= want
		"advanced":
			return _advanced(sp.get("point", Vector3.INF)) or done("contact")
		"contact":
			for sq in our_squads():
				if sq.in_contact():
					return true
			return picket_contact() or not done("picket_up")
		"picket_up":
			return standing(mission.get("picket"), sp.get("picket", Vector3.INF), PICKET_GONE_R) > 0
		"picket_beaten":
			return not done("picket_up")
		"assault_on":
			return done("assault_running") or done("picket_beaten")
		"assault_running":
			for sq in our_squads():
				if sq.assault != null and sq.assault.active():
					return true
				if int(sq.cmd) in [Squad.Cmd.ASSAULT, Squad.Cmd.FLANK_L, Squad.Cmd.FLANK_R]:
					return true
			return false
		"point_ours":
			var p = mission.call("point_obj")
			return p != null and int(p.holder) == team
		"has_square":
			return mission.call("town_obj") != null
		"square_ours":
			var t = mission.call("town_obj")
			return t != null and int(t.holder) == team
		"fob_staked":
			return fob(true) != null
		"fob_built":
			return fob(false) != null
		"fob_crewed":


			var fs: = fob(true)
			if fs == null:
				return false
			if fs.built:
				return true
			var site: = _flat(fs.global_position)
			for s in our_men():
				if s.brain != null and bool(s.brain.build_ordered)\
				and _flat(s.brain.build_job_at).distance_to(site) < FOB_CREW_R:
					return true
			var dg: = vehicle(Vehicle.Kind.EXCAVATOR)
			return dg != null and dg.digger != null and (dg.digger.order_key == fs.site_cell or dg.digger.key == fs.site_cell)
		"post_placed":
			return outpost() != null
		"trench_drawn":
			return not trench_lines().is_empty()
		"has_trench":
			for l: Dictionary in trench_lines():
				if int(l.dug) > 0:
					return true
			return false
		"mg_placed":
			return mg_staked()
		"mg_manned":
			for n in nests():
				if n.manned():
					return true
			return false
		"ammo_bought":
			return ammo_trucks >= 1
		"dug_in":
			var n: = 0
			for s in our_men():
				if s.brain != null and s.brain.in_trench():
					n += 1
			return n >= DUG_IN_MEN or attack_contact()
		"attack_over":
			if done("target_lost"):
				return _attack_ended("the base taken")
			var atk = mission.get("attackers")
			var tgt_at = mission.get("attack_target_at")
			if standing(atk, tgt_at, ATTACK_GONE_R) > 0:
				attack_came = true
			if standing(atk, Vector3.INF, 0.0) == 0:
				return _attack_ended("every man down or given up")
			if attack_came and standing(atk, tgt_at, ATTACK_LEFT_R) == 0:
				return _attack_ended("came and went back")



			if bool(mission.call("attack_falling_back")):
				return _attack_ended("called off" if bool(mission.get("called_off")) else "fell back beaten")
			return false
		"target_lost":
			var tgt = mission.get("attack_target")
			if tgt == null:
				return false
			return not is_instance_valid(tgt) or (tgt as Fob).hp <= 0.0 or (tgt as Fob).team != team
		"end_choice":
			return end_choice != ""
	return true



func _sent_near(at: Vector3, r: float) -> bool:
	if at == Vector3.INF:
		return true
	for sq in our_squads():
		if int(sq.cmd) != Squad.Cmd.NONE and _flat(sq.cmd_at).distance_to(_flat(at)) <= r:
			return true
		if _flat(sq.centre()).distance_to(_flat(at)) <= r * 0.7:
			return true
	return false


func _covered_near(at: Vector3, r: float) -> bool:
	if at == Vector3.INF:
		return true
	for s in our_men():
		if s.brain == null or _flat(s.global_position).distance_to(_flat(at)) > r:
			continue
		if int(s.brain.state) in SoldierBrain.HOLD_STATES:
			return true
	return false


func _advanced(at: Vector3) -> bool:
	if at == Vector3.INF:
		return true
	var best: = INF
	for sq in our_squads():
		if int(sq.cmd) != Squad.Cmd.NONE and _flat(sq.cmd_at).distance_to(_flat(at)) <= POINT_ORDER_R:
			return true
		best = minf(best, _flat(sq.centre()).distance_to(_flat(at)))
	if point_d0 < 0.0:
		point_d0 = best
		return false
	return best <= point_d0 - POINT_CLOSER


func _panel_on(f: Fob) -> bool:
	var cmd = game.get("command")
	if f == null or not _ok(cmd):
		return false
	var fm = cmd.get("_fob_menu")
	return _ok(fm) and (fm as CanvasItem).is_visible_in_tree() and cmd.get("selected_fob") == f




func _attack_ended(how: String) -> bool:
	if attack_end == "":
		attack_end = how
		attack_end_t = _t - attack_t0 if attack_t0 >= 0.0 else -1.0

		if mission.has_method("_log_attack"):
			mission.call("_log_attack")
	return true





func attack_stalled() -> bool:
	if attack_t0 < 0.0:
		return false
	var d: = nearest(mission.get("attackers"), mission.get("attack_target_at"))
	if d < attack_best - ATTACK_GAIN or attack_best_t < 0.0:
		attack_best = minf(attack_best, d)
		attack_best_t = _t
	if attack_timed_out():
		return true
	return _t - attack_t0 >= attack_broke_s and _t - attack_best_t >= attack_stall_s and d > attack_held_r


func attack_timed_out() -> bool:
	return attack_t0 >= 0.0 and _t - attack_t0 >= attack_max_s


func standing(squads, at, r: float) -> int:
	if not (squads is Array):
		return 0
	var n: = 0
	for sq in squads:
		if not _ok(sq):
			continue
		for m in sq.members:
			if not _ok(m) or not _ok(m.body):
				continue
			var s = m.body
			if s.dead or s.downed or s.surrendered:
				continue
			if at is Vector3 and at != Vector3.INF and _flat(s.global_position).distance_to(_flat(at)) > r:
				continue
			n += 1
	return n



func nearest(squads, at) -> float:
	var best: = INF
	if not (squads is Array) or not (at is Vector3):
		return best
	for sq in squads:
		if not _ok(sq):
			continue
		for m in sq.members:
			if not _ok(m) or not _ok(m.body):
				continue
			var s = m.body
			if s.dead or s.downed or s.surrendered:
				continue
			best = minf(best, _flat(s.global_position).distance_to(_flat(at)))
	return best


func picket_contact() -> bool:
	var ps = mission.get("picket")
	if not (ps is Array):
		return false
	for sq in ps:
		if _ok(sq) and sq.in_contact():
			return true
	return false


func attack_contact() -> bool:
	var ps = mission.get("attackers")
	if not (ps is Array):
		return false
	for sq in ps:
		if _ok(sq) and sq.in_contact():
			return true
	return false


static func _flat(p: Vector3) -> Vector2:
	return Vector2(p.x, p.z)




func _moment(key: String) -> void :
	if _said.has(key) or moments.has(key):
		return
	moments[key] = _t



func take_moment(stale: float) -> String:
	var best: = ""
	var best_t: = INF
	for k in moments.keys():
		if _t - float(moments[k]) > stale:
			moments.erase(k)
			_said[k] = true
			continue
		if float(moments[k]) < best_t:
			best_t = float(moments[k])
			best = String(k)
	if best != "":
		moments.erase(best)
		_said[best] = true
	return best



func keep_moment(key: String) -> void :
	if moments.has(key):
		moments[key] = _t



func mark_said(key: String) -> void :
	_said[key] = true
	moments.erase(key)


func _poll_moments() -> void :
	for s in game.soldiers:
		if not _ok(s):
			continue
		if int(s.team) == team:
			if s.dead:
				_moment("C05")
			elif s.downed and (s.being_dragged or (s.rescue_holder != null and is_instance_valid(s.rescue_holder))):
				_moment("C01")
			elif s.downed and s.being_healed:
				_moment("C02")
		elif s.surrendered and not s.dead:
			_moment("C03")
	for sq in our_squads():
		var live: Array = sq.alive()
		var sum: = 0.0
		for m in live:
			if _ok(m.body):
				sum += float(m.body.suppression)
		var mean: = sum / float(maxi(live.size(), 1))
		var id: int = sq.get_instance_id()
		if mean >= PINNED and sq.in_contact():
			_pinned_t[id] = float(_pinned_t.get(id, 0.0)) + POLL
			if float(_pinned_t[id]) >= PINNED_FOR:
				_moment("C04")
		else:
			_pinned_t[id] = 0.0
