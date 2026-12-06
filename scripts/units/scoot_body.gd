class_name ScootBody
extends RefCounted















































const ST: = preload("res://scripts/units/scoot_take.gd")

static var old_trench: = UserArgs.args.has("--oldscoottrench")

enum Act{NONE, TURN, PLAY, LETGO}



const TURN_S: = 0.55


const PRIME: = 0.1


const REACH: = Vector2(1.2, 6.0)

const MAX_SWING: = deg_to_rad(100.0)

const ENTRY_SRC: = Vector2(2.55, 4.55)

const SWING_SRC: = Vector2(3.35, 4.75)

const SWING_MIN: = 0.9

const STEER: = deg_to_rad(16.0)

const RATE: = Vector2(0.95, 1.03)
const RATE_WEAK: = 0.82

const XFADE: = 0.35

const SHORT: = 0.3

const FRESH: = 6.0

const EFFORT: = 0.15

const FLAT: = 0.16

const PER_PUMP: = 2


const LAY_S: = 0.45
const LAY_UP: = 0.035




const EARLY_T: = 0.8
const EARLY_V: = 0.3
const EARLY_W: = 1.5

static var _noted: Array = []



static var _prefall: = {}


static var _early: = {}
static var _asked: = {}


static var staged: = {}
static var stats: = {"noted": 0, "early": 0, "begun": 0, "refused": 0, "arrived": 0, "let_go": 0, "spliced": 0}
static var why: = {}

static var log_on: = UserArgs.args.has("--scootlog")

var man: Soldier = null
var act: = Act.NONE

var used: = false

var w: = 0.0
var sw: = 0.0
var t: = 0.0

var keys: Array[int] = [0, 0]
var ps: Array[float] = [0.0, 0.0]
var cur: = 0
var ab: = 0.0
var rate: = 1.0


var spot: = Vector3.ZERO
var yaw: = 0.0
var s0: = Transform3D.IDENTITY

var yaw0: = 0.0
var yaw1: = 0.0
var swing: = Vector2.ZERO
var entry_p: = 0.0

var side: = ""

var cover_at: = Vector3.ZERO
var stop_at: = Vector3.ZERO

var laps: = 0

var kept: = false

var turn_on: = false
var turn_ready: = false
var t_from: Array[Quaternion] = []
var t_axis: = PackedVector3Array()
var t_ang: = PackedFloat32Array()
var t_pos_from: = Vector3.ZERO
var t_pos_to: = Vector3.ZERO




var rifle_on: = false
var rifle_laid: = false
var rifle_start: = Transform3D.IDENTITY
var rifle_at: = Transform3D.IDENTITY
var _spliced: = false
var _node: Array = [null, null]
var _clip: Array = [&"", &""]
var _ab_set: = -1.0
var _mix_set: = -1.0
var _seed: = 0
const SEEK: Array[StringName] = [&"parameters/sseek0/seek_request", &"parameters/sseek1/seek_request"]


func setup(s: Soldier) -> ScootBody:
	man = s
	_seed = absi(hash(String(s.name) + "#scoot"))
	return self


func _deal(k: int) -> float:
	return float(absi(hash([_seed, k])) % 10007) / 10006.0



func has_him() -> bool:
	return act != Act.NONE


func say(what: String) -> void :
	if log_on and man != null:
		print("[scoot] %s f%d %s" % [man.name, Engine.get_physics_frames(), what])


static func _refuse(s: Soldier, reason: String) -> void :
	TickCrew.stat(stats, "refused")
	why[reason] = int(why.get(reason, 0)) + 1
	if log_on:
		print("[scoot] %s lies as he fell: %s" % [s.name, reason])



static func on() -> bool:
	return ST.enabled and ST.ready()



static func note(s: Soldier) -> void :
	if not on() or s == null:
		return
	if s.scoot_body != null and s.scoot_body.has_him():
		return
	_noted.append(weakref(s))
	TickCrew.stat(stats, "noted")


static func reset() -> void :
	_noted.clear()
	_early.clear()
	_asked.clear()
	_prefall.clear()
	staged.clear()





static func holds(s: Soldier) -> bool:
	if not on() or s == null or s.dead or not s.downed:
		return false
	if s.scoot_body != null and s.scoot_body.has_him():
		return false
	_prefall[s.get_instance_id()] = weakref(s)
	return true



static func early(s: Soldier) -> void :
	if s == null or not on():
		return
	var id: = s.get_instance_id()
	if _early.has(id) or (_asked.has(id) and s.downed_t >= float(_asked[id])):
		return
	if s.scoot_body != null and s.scoot_body.has_him():
		return
	_early[id] = weakref(s)



static func pump(_game: Node) -> bool:
	if _noted.is_empty() and _early.is_empty() and _prefall.is_empty():
		return false
	var n: = 0
	for id in _prefall.keys():
		if n >= PER_PUMP:
			break
		var pr: WeakRef = _prefall[id]
		_prefall.erase(id)
		var ps_: = pr.get_ref() as Soldier
		if ps_ == null or not is_instance_valid(ps_):
			continue
		n += 1
		_prefall_check(ps_)

	for id in _early.keys():
		if n >= PER_PUMP:
			break
		var wr: WeakRef = _early[id]
		_early.erase(id)
		var es: = wr.get_ref() as Soldier
		if es == null or not is_instance_valid(es):
			continue
		_asked[id] = es.downed_t
		n += 1
		_let_go_early(es)
	while not _noted.is_empty() and n < PER_PUMP:
		var r: WeakRef = _noted.pop_front()
		var s: = r.get_ref() as Soldier
		if s == null or not is_instance_valid(s):
			continue
		n += 1
		consider(s)
	return n > 0


static func _held(s: Soldier, rig_ok: = false) -> String:
	if s.dead or not s.downed:
		return "not down"
	if s.being_dragged or s.rescue_holder != null or s.on_stretcher != null or s.evac_job != null:
		return "somebody has him"
	if s.being_healed:
		return "a medic has him"
	if s.rope_by != null or s.rope_w > 0.0 or s.rope_grab_t >= 0.0:
		return "a rope is his"
	if s.rag_hold != Soldier.RagHold.NONE or s.revive_due or s.drown_t >= 0.0:
		return "something has his body"
	if s.blast_state != Soldier.Blast.NONE or (s.rig_posed and not rig_ok):
		return "a blast has him"
	if s.crawling or s.crawl_blend > 0.0:
		return "he crawls"
	return ""




static func _let_go_early(s: Soldier) -> void :
	var f = s.body_fall
	if f == null or f.phase != BodyFall.Phase.FALL or f.rig == null or not s.downed or s.dead:
		return
	if _held(s, true) != "" or s.brain == null or s.downed_t > FRESH or s.crawl_effort() < EFFORT:
		_drop_rifle(s)
		return
	var pel: Vector3 = f.rig.xf[BodyRig.PELVIS].origin
	var space: = s.get_world_3d().direct_space_state
	var gy = _ground(space, pel)
	if gy == null:
		_drop_rifle(s)
		return
	if s.scoot_body == null:
		s.scoot_body = Soldier.SCOOT_BODY.new().setup(s)
	var found = s.scoot_body._find_cover(space, Vector3(pel.x, float(gy), pel.z))
	if found == null:
		_drop_rifle(s)
		return
	TickCrew.stat(stats, "early")
	f._settle("let go of to scoot to cover")
	if s.lying_in_lie():
		consider(s)



static func _prefall_check(s: Soldier) -> void :
	var f = s.body_fall
	if f == null or not bool(f.scoot_hold) or f.phase != BodyFall.Phase.FALL or f.rig == null:
		return
	var keep: bool = s.downed and not s.dead and s.brain != null and _held(s, true) == ""
	if keep:
		var pel: Vector3 = f.rig.xf[BodyRig.PELVIS].origin
		var space: = s.get_world_3d().direct_space_state
		var gy = _ground(space, pel)
		keep = gy != null
		if keep:
			if s.scoot_body == null:
				s.scoot_body = Soldier.SCOOT_BODY.new().setup(s)
			keep = s.scoot_body._find_cover(space, Vector3(pel.x, float(gy), pel.z)) != null
	if not keep:
		_drop_rifle(s)




static func _drop_rifle(s: Soldier) -> void :
	var f = s.body_fall
	if f == null or not bool(f.scoot_hold):
		return
	f.scoot_hold = false
	if f.phase == BodyFall.Phase.FALL and f.rig != null:

		f.rig.unpin_prop()
		return
	var lie = f.lie
	var rn: Node3D = s._pose.rifle_node if s._pose != null else null
	if lie == null or rn == null or not is_instance_valid(rn):
		return


	lie.rifle = s.global_transform.affine_inverse() * lay_flat(s.get_world_3d().direct_space_state, rn.global_transform)
	lie.has_rifle = true



static func lay_flat(space: PhysicsDirectSpaceState3D, x: Transform3D) -> Transform3D:
	var sc: = x.basis.get_scale()
	var bore: = x.basis.z
	bore.y = 0.0
	if bore.length() < 0.05:
		bore = x.basis.y
		bore.y = 0.0
	if bore.length() < 0.05:
		bore = Vector3.FORWARD
	bore = bore.normalized()
	var b: = Basis(Vector3.UP * sc.x, bore.cross(Vector3.UP) * sc.y, bore * sc.z)
	var gy = _ground(space, x.origin)
	var o: = x.origin
	if gy != null:
		o.y = float(gy) + LAY_UP * sc.y
	return Transform3D(b, o)




static func consider(s: Soldier) -> bool:
	var ok: = _consider(s)
	if not ok and not (s.scoot_body != null and s.scoot_body.has_him()):
		_drop_rifle(s)
	return ok


static func _consider(s: Soldier) -> bool:
	if not on():
		return false
	if s.scoot_body != null and s.scoot_body.has_him():
		return false
	var held: = _held(s)
	if held != "":
		_refuse(s, held)
		return false
	if s.downed_t > FRESH:
		_refuse(s, "down too long (%.1f s)" % s.downed_t)
		return false
	if s.crawl_effort() < EFFORT:
		_refuse(s, "nothing left to haul himself with")
		return false
	if not s.lying_in_lie():
		_refuse(s, "not lying in a pose of his own")
		return false
	var skel: = s.skeleton()
	if skel == null or s._tree == null or s._pose == null or s._fall == null or s.brain == null:
		_refuse(s, "no body to draw it on")
		return false
	if s.scoot_body == null:
		s.scoot_body = Soldier.SCOOT_BODY.new().setup(s)
	return s.scoot_body._plan(skel)




static func stage(s: Soldier, to: Vector3) -> bool:
	if not on() or s == null:
		return false
	var held: = _held(s)
	if held != "":
		_refuse(s, held)
		return false
	var skel: = s.skeleton()
	if not s.lying_in_lie() or skel == null or s._tree == null or s._pose == null or s._fall == null:
		_refuse(s, "not lying in a pose of his own")
		return false
	if s.scoot_body == null:
		s.scoot_body = Soldier.SCOOT_BODY.new().setup(s)
	if s.scoot_body.has_him():
		return false
	return s.scoot_body._plan(skel, to)



func _plan(skel: Skeleton3D, forced: = Vector3.INF) -> bool:
	var s: = man
	var lie = s.body_fall.lie
	var hips: = skel.find_bone("Hips")
	if lie == null or hips < 0 or lie.rel.size() != skel.get_bone_count():
		_refuse(s, "no lie")
		return false
	var row: ST.Row = ST.row("in")
	if row == null:
		_refuse(s, "no take")
		return false
	var g_m: = s.global_transform

	s0 = s._fall.transform.affine_inverse() * g_m.affine_inverse() * skel.global_transform
	var lp: Vector3 = (lie.rel[hips] as Transform3D).origin
	var lpw: Vector3 = g_m * lp
	var space: = s.get_world_3d().direct_space_state
	var gy = _ground(space, lpw)
	if gy == null:
		_refuse(s, "no ground under him")
		return false
	if lpw.y - float(gy) > 0.45:
		_refuse(s, "lies on something")
		return false
	var here: = Vector3(lpw.x, float(gy), lpw.z)
	if forced.is_finite():
		cover_at = forced
	else:
		var found = _find_cover(space, here)
		if found == null:
			return false
		cover_at = found
	var to_c: Vector3 = cover_at - here
	to_c.y = 0.0
	var dir_c: = to_c.normalized()
	stop_at = cover_at - dir_c * SHORT
	stop_at.y = here.y

	var feat: = _features(lie, skel, hips, float(gy))
	var line: = _body_line(lie, skel, hips)

	var v0: Vector3 = g_m.basis * (s0.basis * Vector3(0.0, 0.0, -1.0))
	v0.y = 0.0
	v0 = v0.normalized()
	var want: = _turn_about_y(v0, dir_c)




	var best_score: = INF
	var best_swing: = 0.0
	for sd: String in ["", "_m"]:
		var rr: ST.Row = ST.row("in" + sd)
		if rr == null:
			continue
		var ep: = rr.best_phase(feat, rr.phase_of(ENTRY_SRC.x), rr.phase_of(ENTRY_SRC.y))
		var y0: = wrapf(line - rr.axis_at(ep), - PI, PI)
		var by: = wrapf(want - y0, - PI, PI)
		var score: = FluidTake.pose_distance(rr.feature_at(ep), feat) + 0.12 * absf(by)
		say("  %s: enters at %.2f s of the file (body %.3f), swings %+.0f deg" % ["as filmed" if sd == "" else "mirrored", 
			rr.from + ep * rr.length, FluidTake.pose_distance(rr.feature_at(ep), feat), rad_to_deg(by)])
		if absf(by) <= MAX_SWING and score < best_score:
			best_score = score
			side = sd
			entry_p = ep
			yaw0 = y0
			best_swing = by
	if best_score == INF:
		_refuse(s, "lies the wrong way round for his cover, either way he swings")
		return false
	row = ST.row("in" + side)
	yaw1 = yaw0 + best_swing

	var src_in: = row.from + entry_p * row.length
	var sw0: = maxf(SWING_SRC.x, src_in)
	swing = Vector2(row.phase_of(sw0), row.phase_of(maxf(SWING_SRC.y, sw0 + SWING_MIN)))
	spot = g_m.affine_inverse() * here
	yaw = yaw0

	var f = s.body_fall
	var rn: Node3D = s._pose.rifle_node
	rifle_on = f != null and bool(f.scoot_hold) and rn != null and is_instance_valid(rn) and rn.visible
	rifle_laid = not rifle_on and bool(lie.has_rifle)
	if rifle_on:
		rifle_start = rn.global_transform
	elif rifle_laid:
		rifle_at = g_m * lie.rifle
	return _begin(row)




func _find_cover(space: PhysicsDirectSpaceState3D, here: Vector3) -> Variant:
	var s: = man
	if staged.has(s.get_instance_id()):
		return staged[s.get_instance_id()]

	var br = s.brain


	if br == null or br.get("map") == null or br.get("cover") == null:
		return null
	var threats: Array = br.squad.threat_positions(br._storey()) if br.squad != null else []
	var away: = Vector3.ZERO
	for th in threats:
		var d: Vector3 = here - (th as Vector3)
		d.y = 0.0
		if d.length() > 0.5:
			away += d.normalized()
	away = away.normalized() if away.length() > 0.2 else Vector3.ZERO
	var runs: TrenchRuns = s.game.trench.runs if Soldier.prone_lip_on and s.game != null\
	and s.game.trench != null and s.game.trench.runs != null else null
	var in_line: bool = runs != null and here.y < -0.5 and s.game.trench.contains_point(here)




	if in_line and not old_trench:
		return null
	var low: = here + Vector3.UP * 0.3
	var seen_now: = 0
	for th in threats:
		if br._clear(space, low, (th as Vector3) + Vector3.UP * 1.2):
			seen_now += 1
	var exp_now: float = br.map.exposure_at(s.team, here) if threats.is_empty() else 0.0
	var best: CoverPoint = null
	var best_d: = INF
	var best_why: = "no cover in reach"
	for p: CoverPoint in br.cover.near(here, REACH.y + SHORT, s.team):
		var to: Vector3 = p.position - here
		to.y = 0.0
		var d: = to.length()
		if d < REACH.x or d > REACH.y + SHORT or d >= best_d:
			continue
		var dir: = to / d

		if away != Vector3.ZERO and dir.dot(away) < -0.2:
			best_why = "the only cover in reach is toward the enemy"
			continue
		if not br.map.walk_clear(here, p.position):
			best_why = "no straight way to his cover"
			continue
		if runs != null:
			if in_line != br._is_dug(p):
				continue
			if not in_line and SoldierBrain._crosses_channel(runs, here, p.position):
				continue
		if Soldier.prone_lip_on and not s.prone_ground_ok(dir, p.position):
			best_why = "his cover is over a drop"
			continue

		if threats.is_empty():
			if br.map.exposure_at(s.team, p.position) >= exp_now - 0.05:
				continue
		else:
			var seen_there: = 0
			for th in threats:
				if br._clear(space, p.position + Vector3.UP * 0.3, (th as Vector3) + Vector3.UP * 1.2):
					seen_there += 1
			if seen_there >= seen_now and seen_now > 0:
				best_why = "no cover in reach hides him better"
				continue
		if not _flat_way(space, here, p.position):
			best_why = "the ground on his way is not flat"
			continue
		best = p
		best_d = d
	if best == null:
		_refuse(s, best_why)
		return null
	return best.position



func _begin(row: ST.Row) -> bool:
	var s: = man
	var root: = s._tree.tree_root as AnimationNodeBlendTree
	if _spliced and (root == null or not root.has_node(&"smix")):
		_spliced = false
	if not _spliced and not _splice(row):
		_refuse(s, "his tree cannot take it")
		return false
	act = Act.TURN
	used = true
	t = 0.0
	w = 0.0
	sw = 0.0
	kept = false
	laps = 0
	cur = 0
	keys = [ST.clip_index("in" + side), 0]
	ps = [entry_p, 0.0]
	ab = 0.0
	rate = lerpf(RATE.x, RATE.y, _deal(1)) * lerpf(RATE_WEAK, 1.0, clampf(s.crawl_effort(), 0.0, 1.0))
	turn_on = false
	turn_ready = false
	_set_mix(1.0)
	_set_ab(0.0)
	var p: = s._pose
	p.scoot_ref = self
	p.scoot_w = 0.0
	p.scoot_keep = false
	p.scoot_on = true
	TickCrew.stat(stats, "begun")
	say("scoots to cover %.1f m off (%.1f s down), entered at %.2f s of the file, turned %+.0f -> %+.0f deg as he sits back"
		%[Vector2(cover_at.x - s.global_position.x, cover_at.z - s.global_position.z).length(), s.downed_t, 
			row.from + entry_p * row.length, rad_to_deg(yaw0), rad_to_deg(yaw1)])
	return true




func tick(delta: float) -> void :
	var s: = man
	if act == Act.LETGO:
		s.velocity.x = 0.0
		s.velocity.z = 0.0
		if kept or sw <= 0.002:
			_off()
		return
	var held: = _held(s)
	if held != "":
		say("let go: " + held)
		_let_go()
		return
	t += delta
	if act == Act.TURN:
		if t >= PRIME and not turn_on and w <= 0.0:
			turn_on = true
			turn_ready = false
		w = clampf((t - PRIME) / TURN_S, 0.0, 1.0)
		if w >= 1.0:
			act = Act.PLAY
			turn_on = false
			say("on the take")
		s.velocity = Vector3(0.0, -1.0 if s.is_on_floor() else s.velocity.y - 18.0 * delta, 0.0)
		s.move_and_slide()
		return

	var r: ST.Row = ST.row_at(keys[cur])
	if r == null:
		_let_go()
		return
	var p_was: = ps[cur]
	var dp: = delta * rate / maxf(r.length, 0.01)
	var p_now: = p_was + dp
	var moved: = Vector3.ZERO
	if r.key.begins_with("in"):

		var u: = 0.0
		if swing.y > swing.x:
			u = clampf((p_now - swing.x) / (swing.y - swing.x), 0.0, 1.0)
		elif p_now >= swing.y:
			u = 1.0
		yaw = lerpf(yaw0, yaw1, u * u * (3.0 - 2.0 * u))
		moved = r.path_at(minf(p_now, 1.0)) - r.path_at(p_was)
		ps[cur] = minf(p_now, 1.0)
		if p_now >= 1.0:
			_next()
	elif r.key.begins_with("push"):
		_steer(delta)
		moved = r.path_at(p_now) - r.path_at(p_was)
		ps[cur] = p_now

		if floorf(p_now) > floorf(p_was):
			laps += 1
			if not _wants_lap():
				_to_out()
	else:
		moved = r.path_at(minf(p_now, 1.0)) - r.path_at(p_was)
		ps[cur] = minf(p_now, 1.0)
		if p_now >= 1.0:
			TickCrew.stat(stats, "arrived")
			say("there: %.2f m from where his pelvis was to stop, after %d laps" % [
				Vector2(stop_at.x - (s.global_transform * spot).x, stop_at.z - (s.global_transform * spot).z).length(), 
				laps])
			_let_go()
			return

	if absf(ab - float(cur)) > 0.0001:
		var o: = 1 - cur
		var ro: ST.Row = ST.row_at(keys[o])
		if ro != null:
			ps[o] = ps[o] + delta * rate / maxf(ro.length, 0.01)
	ab = move_toward(ab, float(cur), delta / XFADE)

	var step: Vector3 = s.global_transform.basis * (Basis(Vector3.UP, yaw) * (s0.basis * moved))
	step.y = 0.0
	var v: = step / maxf(delta, 0.0001)
	s.velocity.x = v.x
	s.velocity.z = v.z
	s.velocity.y = -1.0 if s.is_on_floor() else s.velocity.y - 18.0 * delta
	s.move_and_slide()
	if step.length_squared() > 1e-08:
		Blood.moved(s, true)



func src_time() -> float:
	var r: ST.Row = ST.row_at(keys[cur])
	if r == null:
		return 0.0
	var ph: = fposmod(ps[cur], 1.0) if r.loop else clampf(ps[cur], 0.0, 1.0)
	return r.from + ph * r.length



func _next() -> void :
	if _wants_lap():
		keys[cur] = ST.clip_index("push" + side)
		ps[cur] = 0.0
		say("pushes")
	else:
		_to_out()



func _wants_lap() -> bool:
	var s: = man
	var lap_r: ST.Row = ST.row("push" + side)
	var out_r: ST.Row = ST.row("out" + side)
	if lap_r == null or out_r == null:
		return false
	var scale: = s0.basis.get_scale().x
	var here: Vector3 = s.global_transform * spot
	var dir: Vector3 = s.global_transform.basis * (Basis(Vector3.UP, yaw) * (s0.basis * Vector3(0.0, 0.0, -1.0)))
	dir.y = 0.0
	dir = dir.normalized()
	var left: = (stop_at - here).dot(dir)
	return left > (out_r.travel + lap_r.travel * 0.5) * scale and laps < 24



func _to_out() -> void :
	var o: = 1 - cur
	keys[o] = ST.clip_index("out" + side)
	ps[o] = 0.0
	cur = o
	say("the last push and the settle")



func _steer(delta: float) -> void :
	var s: = man
	var here: Vector3 = s.global_transform * spot
	var to: = stop_at - here
	to.y = 0.0
	if to.length() < 0.25:
		return
	var v: Vector3 = s.global_transform.basis * (Basis(Vector3.UP, yaw) * (s0.basis * Vector3(0.0, 0.0, -1.0)))
	v.y = 0.0
	if v.length_squared() < 1e-06:
		return
	var off: = _turn_about_y(v.normalized(), to.normalized())
	yaw += clampf(off, - STEER * delta, STEER * delta)



func _let_go() -> void :
	if act == Act.NONE:
		return
	if sw <= 0.002:
		_off()
		return
	act = Act.LETGO
	kept = false
	man._pose.scoot_keep = true
	TickCrew.stat(stats, "let_go")


func _off() -> void :
	act = Act.NONE
	w = 0.0
	sw = 0.0
	turn_on = false
	turn_ready = false
	keys = [0, 0]
	_unsplice()
	var p: = man._pose if man != null else null
	if p != null:
		p.scoot_w = 0.0
		p.scoot_keep = false
		p.scoot_on = false
		if p.scoot_ref == self:
			p.scoot_ref = null
	if man != null:
		man.velocity.x = 0.0
		man.velocity.z = 0.0

		if man.downed and not man.dead:
			HurtLife.note(man, 0.3)




func push(_delta: float) -> void :
	if act == Act.NONE:
		return
	var s: = man
	var p: = s._pose
	if p == null or s._tree == null:
		return
	if s.rig_posed or p.lie_clip == null:
		_off()
		return
	var root: = s._tree.tree_root as AnimationNodeBlendTree
	if _spliced and (root == null or not root.has_node(&"smix")):

		_spliced = false
		_off()
		return
	for i in 2:
		var r: ST.Row = ST.row_at(keys[i])
		if r == null:
			continue
		if _clip[i] != r.clip:
			_clip[i] = r.clip
			(_node[i] as AnimationNodeAnimation).animation = StringName("robot/" + String(r.clip))
		var ph: = fposmod(ps[i], 1.0) if r.loop else clampf(ps[i], 0.0, 1.0)
		s._tree.set(SEEK[i], ph * r.length)
	_set_ab(ab * ab * (3.0 - 2.0 * ab))
	if act != Act.LETGO:
		sw = w * w * (3.0 - 2.0 * w)
	p.scoot_w = sw
	p.scoot_ref = self
	p.scoot_on = true




const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")


func _splice(row: ST.Row) -> bool:
	var tree: = man._tree
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null or not root.has_node(&"dmix") or not root.has_node(&"downclip") or root.has_node(&"smix"):
		return false

	for i in 2:
		var a: = AnimationNodeAnimation.new()
		a.animation = StringName("robot/" + String(row.clip))
		var hold: = AnimationNodeTimeScale.new()
		var seek: = AnimationNodeTimeSeek.new()
		seek.explicit_elapse = false
		root.add_node(StringName("sact%d" % i), a)
		root.add_node(StringName("shold%d" % i), hold)
		root.add_node(StringName("sseek%d" % i), seek)
		root.connect_node(StringName("shold%d" % i), 0, StringName("sact%d" % i))
		root.connect_node(StringName("sseek%d" % i), 0, StringName("shold%d" % i))
		_node[i] = a
		_clip[i] = row.clip
	root.add_node(&"sab", AnimationNodeBlend2.new())
	root.connect_node(&"sab", 0, &"sseek0")
	root.connect_node(&"sab", 1, &"sseek1")
	root.add_node(&"smix", AnimationNodeBlend2.new())
	root.connect_node(&"smix", 1, &"sab")

	if not ACT_SPLICE.insert(root, &"smix", ACT_SPLICE.two_slots("s", &"smix")):
		return false
	_spliced = true
	tree.set(&"parameters/shold0/scale", 0.0)
	tree.set(&"parameters/shold1/scale", 0.0)
	tree.set(&"parameters/smix/blend_amount", 0.0)
	tree.set(&"parameters/sab/blend_amount", 0.0)
	_mix_set = 0.0
	_ab_set = 0.0
	TickCrew.stat(stats, "spliced")
	return true






func _unsplice() -> void :
	if not _spliced or man == null or man._tree == null:
		_spliced = false
		return
	_spliced = false
	_node = [null, null]
	_clip = [&"", &""]
	_mix_set = -1.0
	_ab_set = -1.0
	var root: = man._tree.tree_root as AnimationNodeBlendTree
	if root == null or not root.has_node(&"smix"):
		return

	ACT_SPLICE.remove(root, &"smix", ACT_SPLICE.two_slots("s", &"smix"))


func _set_ab(v: float) -> void :
	if v == _ab_set or man == null or man._tree == null:
		return
	_ab_set = v
	man._tree.set(&"parameters/sab/blend_amount", v)


func _set_mix(v: float) -> void :
	if v == _mix_set or man == null or man._tree == null:
		return
	_mix_set = v
	man._tree.set(&"parameters/smix/blend_amount", v)




func placed(m: Transform3D) -> Transform3D:
	var c: = Vector3(m.origin.x, s0.origin.y, m.origin.z)
	return Transform3D(Basis(Vector3.UP, yaw), spot) * Transform3D(Basis.IDENTITY, - c) * m






func _features(lie, skel: Skeleton3D, hips: int, ground_y: float) -> PackedVector3Array:
	var inv: = s0.affine_inverse()
	var hp: Transform3D = inv * (lie.rel[hips] as Transform3D)
	var tw: = FluidTake.twist_y(hp.basis.orthonormalized())
	var unturn: = Basis(Vector3.UP, - tw)
	var out: = PackedVector3Array()
	out.resize(FluidTake.FEATURE_BONES.size() + 1)
	for j in FluidTake.FEATURE_BONES.size():
		var b: = skel.find_bone(FluidTake.FEATURE_BONES[j])
		out[j] = Vector3.ZERO if b < 0 else unturn * ((inv * (lie.rel[b] as Transform3D).origin) - hp.origin)
	var scale: = s0.basis.get_scale().y
	var pw: Vector3 = man.global_transform * (lie.rel[hips] as Transform3D).origin
	out[out.size() - 1] = Vector3(0.0, (pw.y - ground_y) / maxf(scale, 0.0001), 0.0)
	return out




func _body_line(lie, skel: Skeleton3D, hips: int) -> float:
	var inv: = s0.affine_inverse()
	var hp: Vector3 = inv * (lie.rel[hips] as Transform3D).origin
	for nm in ["Head", "UpperChest"]:
		var b: = skel.find_bone(nm)
		if b < 0:
			continue
		var d: Vector3 = inv * (lie.rel[b] as Transform3D).origin - hp
		d.y = 0.0
		if d.length() > 0.12:
			return atan2(d.x, d.z)
	return FluidTake.twist_y((inv.basis * (lie.rel[hips] as Transform3D).basis).orthonormalized())



static func _ground(space: PhysicsDirectSpaceState3D, at: Vector3):
	var hit: = space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.6, 
		at + Vector3.DOWN * 1.2, Soldier.LAYER_WORLD))
	if hit.is_empty():
		return null
	return (hit.position as Vector3).y



static func _flat_way(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3) -> bool:
	var d: = Vector2(b.x - a.x, b.z - a.z).length()
	var n: = maxi(2, int(ceil(d / 0.5)))
	for i in range(1, n + 1):
		var q: = a.lerp(b, float(i) / float(n))
		var gy = _ground(space, Vector3(q.x, a.y + 0.3, q.z))
		if gy == null or absf(float(gy) - a.y) > FLAT:
			return false
	return true



static func _turn_about_y(a: Vector3, b: Vector3) -> float:
	return atan2(a.cross(b).y, a.dot(b))
