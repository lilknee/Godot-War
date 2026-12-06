class_name RtsForce
extends RefCounted



















































const PRESS: = preload("res://scripts/logistics/rts_press.gd")


const TRENCH_RUSH: = preload("res://scripts/logistics/rts_trench_rush.gd")

const FLANK: = preload("res://scripts/logistics/rts_flank.gd")
enum Plan{PROBE, RAID, ASSAULT, ARMOUR, AIRBORNE, COMBINED}
const PLAN_NAME: = ["PROBE", "RAID", "ASSAULT", "ARMOUR", "AIRBORNE", "COMBINED"]
enum Phase{FORM, MOVE, ATTACK, HOLD}
const PHASE_NAME: = ["FORM", "MOVE", "ATTACK", "HOLD"]



const RUSH_SMOKE: = preload("res://scripts/logistics/rts_rush_smoke.gd")


const SECTION_MIN_MEN: = 3

const SECTION_MEN: = 5

const HULL_MEN: = 4


const GATHER_R: = 45.0
const GATHERED: = 0.75


const LD_DIST: = 100.0
const LD_REACHED: = 35.0
const LD_SHARE: = 0.7

const MOVE_PACE: = 0.9
const MOVE_SLACK: = 60.0




const MOVE_PACE_CMD: = 1.6
const MOVE_SLACK_CMD: = 40.0


func _march_time(dist: float) -> float:
	if cmd != null and cmd.brain != null:
		return dist / MOVE_PACE_CMD + MOVE_SLACK_CMD
	return dist / MOVE_PACE + MOVE_SLACK

const ATTACK_STALL: = 240.0


const HOLD_TIME: = 20.0
const EXPLOIT_R: = 220.0
const EXPLOIT_AT: = 0.6

const WEAK_THREAT: = 1.0

const MAX_OUT: = 2









































static var gather_fix: = not UserArgs.args.has("--oldgather")









static var guns_on: = not UserArgs.args.has("--oldgunline")
static var ground_stall_on: = not UserArgs.args.has("--oldgroundstall")
static var blind_sweep_on: = not UserArgs.args.has("--oldblindlook")



static var answer_goes_on: = not UserArgs.args.has("--oldanswerend")











static var fill_on: = not UserArgs.args.has("--oldfill")
static var dig_wait_on: = not UserArgs.args.has("--olddigwait")
const DIG_WAIT_R: = 70.0
const MUSTER_NEARER: = 50.0

const GUNS_ID: = -2000
const GUNS_R: = 45.0
const GUNS_MIN: = 2


const CLOSE_WALK_UP: = 130.0

const GROUND_STALL: = 150.0


const FLAG_FRESH: = 12.0

const BLIND_SWEEP_FROM: = 4.0

var _blind_turn: = {}



const ANSWER_R: = 130.0
const ANSWER_QUIET: = 20.0
const ANSWER_LIFE: = 150.0

const ANSWER_FRESH: = 15.0

const ASSEMBLY_BACK: = 22.0


const MAIN_SHARE: = 0.75


const LOOK_LIFE: = 150.0




static func _max_out() -> int:
	return maxi(RtsSettings.i().ai_max_ops - 1, 1) if RtsBrain.on else MAX_OUT

const SLOW_US: = 20000

const TANK_POST: = 46.0



const CARRIER_BACK: = 85.0
const TECH_FLANK: = 60.0
const OVERWATCH: = 45.0

const NUKE_AI: = preload("res://scripts/logistics/rts_nuke.gd")

const SQUAD_CARDS: = preload("res://scripts/logistics/squad_cards.gd")


const RTS_HULL_WALK: = preload("res://scripts/logistics/rts_hull_walk.gd")


const RTS_BEHIND: = preload("res://scripts/logistics/rts_behind.gd")

const EXP_V2: = preload("res://scripts/logistics/exp_v2.gd")

var war: RtsWar = null
var cmd: RtsCommander = null
var game: Node = null
var net: SupplyNet = null


var _groups: = {}

var _history: = {}

var _rng: = {}

var _parked: = {}

var _launched: = {}
var _ended: = {}
var _next_id: = 1


var _pool_men: = {}
var dig_waits: = {}
var remusters: = {}


func setup(w: RtsWar) -> void :
	war = w
	cmd = w.cmd
	game = w.game
	net = w.net






func _k(team: int) -> int:
	var f: = SupplyNet.ordering_force
	return team if f < 1 or net == null or not net.split(team) else team + 2 * f







func command(team: int, p: CommanderPersonality, free: Array) -> int:
	var t0: = Time.get_ticks_usec()
	var n: = _command(team, p, free)
	var dt: = Time.get_ticks_usec() - t0
	_us[_k(team)] = dt
	_us_max[_k(team)] = maxi(int(_us_max.get(_k(team), 0)), dt)
	return n




var _us: = {}
var _us_max: = {}


func _command(team: int, p: CommanderPersonality, free: Array) -> int:
	var groups: Array = _groups.get(_k(team), [])
	var committed: = 0


	var pool_n: = 0
	for sq in free:
		if sq != null and is_instance_valid(sq):
			pool_n += (sq.alive() as Array).size()
	_pool_men[_k(team)] = pool_n



	var here: = {}
	for g: Dictionary in groups:
		_prune(g)
		var present: Array = []
		for sq in g.secs:
			if free.has(sq):
				present.append(sq)
				free.erase(sq)


		if gather_fix and cmd.brain != null and int(g.phase) == Phase.FORM:
			_cannot_come(team, g, present)
		here[int(g.id)] = present





	var closer = cmd.brain.closer if cmd.brain != null else null
	if closer != null and closer.is_on(team, self):
		var staying: Array = []
		for g: Dictionary in groups:
			if not bool(g.get("close", false)) and not g.has("answer"):
				for sq in here.get(int(g.id), []):
					if not free.has(sq):
						free.append(sq)
				here.erase(int(g.id))
				_end(team, g, "stood down: everything goes at their base")
			else:
				staying.append(g)
		groups = staying
		closer.reinforce(team, self, groups, here, free)




	var forming: Dictionary = _forming(groups)

	if forming.is_empty() and _feint_due.has(_k(team)):
		forming = _open_feint(team, p, groups)
		if not forming.is_empty():
			groups.append(forming)
			here[int(forming.id)] = []


	if cmd.brain != null:
		RTS_BEHIND.of(cmd.brain).idle_due(self, team, groups)
	if forming.is_empty() and _out(groups) < _max_out():
		var tc: = Time.get_ticks_usec()
		forming = _choose(team, p, groups)
		var dc: = Time.get_ticks_usec() - tc
		if dc > SLOW_US:
			print("[force] slow: choosing a plan took %d ms" % (dc / 1000))
		if not forming.is_empty():
			groups.append(forming)
			here[int(forming.id)] = []
	if not forming.is_empty():
		var got: Array = here[int(forming.id)]
		var tr: = Time.get_ticks_usec()
		_recruit(team, p, forming, free, got)
		var dr: = Time.get_ticks_usec() - tr
		if dr > SLOW_US:
			print("[force] slow: recruiting took %d ms" % (dr / 1000))



	var es: Dictionary = NUKE_AI.enemy_silo(team)
	if not es.is_empty():
		var st: = _silo_target(team, es)
		for g: Dictionary in groups:
			if int(g.plan) == Plan.PROBE or int((g.target as Dictionary).get("id", 0)) == int(st.id):
				continue
			g.target = st
			g.posts = {}
			if int(g.phase) == Phase.FORM:
				g.assembly = _assembly(team, st.at, g)
			else:
				_launch(team, p, g, "their silo is counting down")

	var keep: Array = []
	for g: Dictionary in groups:
		var present: Array = here.get(int(g.id), [])
		var ta: = Time.get_ticks_usec()
		var was: = "F%d %s/%s" % [int(g.id), PLAN_NAME[int(g.plan)], PHASE_NAME[int(g.phase)]]
		var going: = _advance(team, p, g, present)
		var da: = Time.get_ticks_usec() - ta
		if da > SLOW_US:
			print("[force] slow: %s took %d ms" % [was, da / 1000])
		if going:
			keep.append(g)
			committed += present.size()
		else:

			for sq in present:
				if not free.has(sq):
					free.append(sq)
	_groups[_k(team)] = keep
	_park_loose_hulls(team, keep)
	return committed



func _prune(g: Dictionary) -> void :
	var secs: Array = []
	for sq in g.secs:
		if sq != null and is_instance_valid(sq) and not (sq.alive() as Array).is_empty():
			secs.append(sq)
	g.secs = secs
	var hulls: Array = []
	for v in g.hulls:
		if v != null and is_instance_valid(v) and not (v as Vehicle).dead\
		and not (v as Vehicle).tracks_dead:
			hulls.append(v)
	g.hulls = hulls
	var h = g.get("hind")
	if h != null and ( not is_instance_valid(h) or (h as Vehicle).dead):
		g.hind = null




func short_of(team: int) -> int:
	var g: = _forming(_groups.get(_k(team), []))
	if g.is_empty():
		return 0
	var h: = _have(team, g)
	return maxi(int((g.want as Dictionary).get("sec", 0)) - int(h.sec), 0)




func targets_point(team: int, i: int) -> bool:
	for g: Dictionary in _groups.get(_k(team), []):
		var t: Dictionary = g.target
		if String(t.get("kind", "")) == "point" and int(t.get("point", -1)) == i:
			return true
	return false



func forming_sections(team: int) -> Array:
	var g: = _forming(_groups.get(_k(team), []))
	return (g.secs as Array).duplicate() if not g.is_empty() else []



func _sections(team: int) -> int:
	var n: = 0
	for sq in cmd._my_squads(team):
		if (sq.alive() as Array).size() >= SECTION_MIN_MEN:
			n += 1
	return n


func _forming(groups: Array) -> Dictionary:
	for g: Dictionary in groups:
		if int(g.phase) == Phase.FORM:
			return g
	return {}


func _out(groups: Array) -> int:
	var n: = 0
	for g: Dictionary in groups:
		if int(g.phase) != Phase.FORM:
			n += 1
	return n


func _men(g: Dictionary) -> int:
	var n: = 0
	for sq in g.secs:


		if not is_instance_valid(sq):
			continue
		n += (sq.alive() as Array).size()
	return n


func _strength(g: Dictionary) -> int:
	return _men(g) + HULL_MEN * (g.hulls as Array).size()\
	+ (HULL_MEN if g.get("hind") != null else 0)




func holds_hull(v: Vehicle) -> bool:
	if v == null:
		return false
	for gk in _groups:
		for g: Dictionary in _groups[gk]:
			if (g.hulls as Array).has(v) or g.get("hind") == v:
				return true
	for gk in _parked:
		if (_parked[gk] as Dictionary).has(v.get_instance_id()):
			return true
	return false



func in_group(v: Vehicle) -> bool:
	if v == null:
		return false
	for gk in _groups:
		for g: Dictionary in _groups[gk]:
			if (g.hulls as Array).has(v) or g.get("hind") == v:
				return true
	return false


func holds_section(sq) -> bool:
	for gk in _groups:
		for g: Dictionary in _groups[gk]:
			if (g.secs as Array).has(sq):
				return true
	return false





func out_with_group(sq) -> bool:
	for gk in _groups:
		for g: Dictionary in _groups[gk]:
			if int(g.phase) != Phase.FORM and (g.secs as Array).has(sq):
				return true
	return false



func release(sq) -> void :
	for gk in _groups:
		for g: Dictionary in _groups[gk]:
			(g.secs as Array).erase(sq)






const AWAY_PASSES: = 2






func _cannot_come(team: int, g: Dictionary, present: Array) -> void :
	var away: Dictionary = g.get("away", {})
	g["away"] = away


	for sid in away.keys():
		var held: = false
		for sq in g.secs:
			if sq.get_instance_id() == int(sid):
				held = true
				break
		if not held:
			away.erase(sid)
	var gone: Array = []
	for sq in g.secs:
		var sid: int = sq.get_instance_id()
		if present.has(sq):
			away.erase(sid)
			continue
		away[sid] = int(away.get(sid, 0)) + 1
		if int(away[sid]) >= AWAY_PASSES:
			gone.append(sq)
	for sq in gone:
		away.erase(sq.get_instance_id())
		drop_section(team, sq, "held off it %d passes running" % AWAY_PASSES)






func drop_section(team: int, sq, why: String) -> void :
	for g: Dictionary in _groups.get(_k(team), []):
		if not (g.secs as Array).has(sq):
			continue
		var n: int = (sq.alive() as Array).size() if is_instance_valid(sq) else 0


		if int(g.phase) != Phase.FORM:
			g.peak = maxi(int(g.peak) - n, 0)
			if g.has("peak_eq"):
				g["peak_eq"] = maxf(float(g.peak_eq)
					- RtsEstimator.men_equiv(RtsEstimator.mix_of([sq], [])), 0.0)
		(g.secs as Array).erase(sq)
		g["dropped"] = int(g.get("dropped", 0)) + 1



		if int(g.phase) != Phase.FORM:
			g["dropped_out"] = int(g.get("dropped_out", 0)) + 1
		_event(team, "F%d %s lets a section of %d go: %s" % [int(g.id), 
			PLAN_NAME[int(g.plan)], n, why])




func men_called_off(team: int, sq, n: int, eq: float) -> void :
	for g: Dictionary in _groups.get(_k(team), []):
		if int(g.phase) == Phase.FORM or not (g.secs as Array).has(sq):
			continue
		g.peak = maxi(int(g.peak) - n, 0)
		if g.has("peak_eq"):
			g["peak_eq"] = maxf(float(g.peak_eq) - eq, 0.0)







func lend_rocket_section(team: int):
	for g: Dictionary in _groups.get(_k(team), []):
		if int(g.phase) != Phase.FORM:
			continue
		for sq in g.secs:
			if not is_instance_valid(sq) or sq.in_contact():
				continue
			if (sq.alive() as Array).size() < RtsOps.GUARD_MEN:
				continue
			var rockets: = 0
			for m in sq.alive():
				if m.body != null and m.body.cls != null\
				and m.body.cls.kind == SoldierClass.Kind.ROCKET:
					rockets += 1
			if rockets > 0:
				drop_section(team, sq, "lent to the road guard against their armour")
				return sq
	return null



func forming_assembly(team: int) -> Vector3:
	var g: = _forming(_groups.get(_k(team), []))
	return Vector3.INF if g.is_empty() else (g.assembly as Vector3)







func closing(team: int, sq) -> bool:
	if not gather_fix:
		return false
	var g: = _forming(_groups.get(_k(team), []))
	if g.is_empty() or not (g.secs as Array).has(sq):
		return false
	if (sq.centre() as Vector3).distance_to(g.assembly) < GATHER_R:
		return true
	var cl: Dictionary = g.get("closing", {})



	return bool((cl.get(sq.get_instance_id(), {}) as Dictionary).get("on", 
		int(g.plan) != Plan.PROBE))







func lendable_hull(team: int) -> Vehicle:
	var g: = _forming(_groups.get(_k(team), []))
	if g.is_empty() or (g.hulls as Array).size() < 2:
		return null
	var best: Vehicle = null
	for v: Vehicle in g.hulls:
		if not is_instance_valid(v) or v.dead or v.tracks_dead:
			continue

		if Vehicle.ROLE[v.kind] == Vehicle.Kind.TECHNICAL and (v.bay == null or v.bay.aboard() == 0):
			return v
		if best == null and (v.is_ifv() or v.is_apc()) and (v.bay == null or v.bay.aboard() == 0):
			best = v
	return best



func take_hull(v: Vehicle) -> void :
	for gk in _groups:
		for g: Dictionary in _groups[gk]:
			(g.hulls as Array).erase(v)





func _sim() -> float:

	if game != null and game.get("sim_time") != null:
		return float(game.sim_time)
	return float(Engine.get_physics_frames()) / float(Engine.physics_ticks_per_second)


func _minutes() -> float:
	return _sim() / 60.0










func _targets(team: int, groups: Array) -> Array:


	var es: Dictionary = NUKE_AI.enemy_silo(team)
	if not es.is_empty():
		return [_silo_target(team, es)]
	var out: = _structs(team, groups)
	if RtsWar.pressure:
		out.append_array(_ground(team, groups))
	var gt: = _guns_target(team, groups)
	if not gt.is_empty():
		out.append(gt)
	return out








func _guns_target(team: int, groups: Array) -> Dictionary:
	if not guns_on or cmd.brain == null or not cmd.opponent(team).has("ARTY"):
		return {}
	for g: Dictionary in groups:
		if int((g.target as Dictionary).get("id", 0)) == GUNS_ID:
			return {}
	var R: = RtsEstimator.Role
	var k: Dictionary = cmd.brain.intel.knot(team, [R.MORTAR, R.ARTY], GUNS_R)
	if int(k.n) < GUNS_MIN:
		return {}
	var at: Vector3 = _free(k.at)
	return {"at": at, "kind": "guns", "ref": null, "id": GUNS_ID, "d": _defence(team, at), 
		"shed": true, "cut": false, "last": false, "guns": int(k.n)}




const GROUND_ID: = -1000


const GROUND_PULL: = 0.35

const GROUND_MAX: = 3












func _ground(team: int, groups: Array) -> Array:
	var out: Array = []
	if net == null:
		return out
	var taken: = {}
	for g: Dictionary in groups:
		taken[int((g.target as Dictionary).get("id", 0))] = true
	var intel = cmd.intel(team)
	var posted: = {}
	var all: Array = []
	if net.points != null:
		for pt in net.points.points:
			if int(pt.town) >= 0:
				posted[int(pt.town)] = true





			var pk = war.picket_of(team, int(pt.index)) if war != null else null
			if pk != null and not _party_stale(team, pk, pt):
				continue
			all.append([pt, "point", GROUND_ID - int(pt.index)])
	for t in net.towns:
		if not posted.has(int(t.index)):
			all.append([t, "town", GROUND_ID - 100 - int(t.index)])
	for e in all:
		var o = e[0]
		var id: int = e[2]
		if taken.has(id):
			continue
		var ours: bool = int(o.holder) == team
		if ours and not (o.being_taken() and int(o.capture_team) != team):
			continue
		if not ours and int(o.holder) < 0\
		and cmd.threat_at(intel, o.at, 40.0) < RtsWar.TOWN_THREAT_MAX:
			continue
		var t: = {"at": o.at, "kind": String(e[1]), "ref": null, "id": id, 
			"d": _defence(team, o.at), "shed": false, "cut": false, "last": false}
		t[String(e[1])] = int(o.index)
		if String(e[1]) == "point":
			t["letter"] = String(o.letter)
		out.append(t)
	return out










static var hostage_on: bool = not UserArgs.args.has("--oldflagparty")
const HOSTAGE_MEN: = 2
const HOSTAGE_S: = 150.0


func _party_stale(team: int, sq, pt) -> bool:
	if not hostage_on or int(pt.holder) == team or int(pt.holder) < 0:
		return false
	if (sq.alive() as Array).size() <= HOSTAGE_MEN:
		return true
	var st: Dictionary = cmd._plan.get(sq.get_instance_id(), {})
	return int(st.get("point", -1)) == int(pt.index) and cmd._now() - float(st.get("since", cmd._now())) > HOSTAGE_S









static var base_in_on: bool = not UserArgs.args.has("--oldbaseassault")
const INTO_NEAR: = 35.0


func _into_base(team: int, pool: Array, tgt: Dictionary):
	if not base_in_on or war == null:
		return null
	var f = tgt.get("ref")
	if f == null or not is_instance_valid(f) or not (f is Fob):
		return null
	var base: Fob = f
	if not base.built or base.team == team or base.invulnerable:
		return null
	var near: Array = []
	for sq in pool:
		if sq != null and is_instance_valid(sq) and not (sq.alive() as Array).is_empty()\
		and (sq.centre() as Vector3).distance_to(base.global_position) <= INTO_NEAR:
			near.append(sq)
	if near.is_empty():
		return null
	return war._taker(team, {"at": tgt.at, "kind": "struct", "ref": base, "id": int(tgt.get("id", 0))}, near)



func _ground_obj(t: Dictionary):
	if String(t.get("kind", "")) == "point":
		var i: = int(t.get("point", -1))
		if net.points != null and i >= 0 and i < net.points.points.size():
			return net.points.points[i]
	elif String(t.get("kind", "")) == "town":
		var j: = int(t.get("town", -1))
		if j >= 0 and j < net.towns.size():
			return net.towns[j]
	return null


static func _is_ground(t: Dictionary) -> bool:
	var k: = String(t.get("kind", ""))
	return k == "point" or k == "town"





func _silo_target(team: int, es: Dictionary) -> Dictionary:
	var f: Node3D = es.ref
	return {"at": es.at, "kind": "struct", "ref": f, "id": f.get_instance_id(), 
		"d": _defence(team, es.at), "shed": true, "cut": false, "last": false, "silo": true}







func _structs(team: int, groups: Array, rule_too: = false) -> Array:
	var pic: RtsPicture = cmd._pic(team)
	var taken: = {}
	for g: Dictionary in groups:
		var gt: Dictionary = g.target
		taken[int(gt.get("id", 0))] = true
	var cut: Dictionary = pic.believed_articulation()
	var theirs: = 0
	for bid in pic.bases:
		var b = instance_from_id(bid)
		if b != null and is_instance_valid(b) and float(b.hp) > 0.0 and int(b.team) != team:
			theirs += 1
	var out: Array = []
	if rule_too:
		theirs += pic.rule_bases.size()
		for id in pic.rule_bases:
			var rm: Dictionary = pic.rule_bases[id]
			var ro = instance_from_id(id)
			if taken.has(int(id)) or ro == null or not is_instance_valid(ro)\
			or float(ro.hp) <= 0.0 or int(ro.team) == team:
				continue
			var rat: Vector3 = rm.at
			out.append({"at": rat, "kind": "struct", "ref": ro, "id": int(id), 
				"d": _defence(team, rat), "shed": false, "cut": false, 
				"last": theirs == 1 and RtsConquest.of(game) == null, "rule": true})
	for k in 2:
		var table: Dictionary = pic.bases if k == 0 else pic.sheds
		for id in table:
			var m: Dictionary = table[id]
			if int(m.team) == team or taken.has(int(id)):
				continue
			var o = instance_from_id(id)
			if o == null or not is_instance_valid(o) or float(o.hp) <= 0.0\
			or int(o.team) == team:
				continue
			var at: Vector3 = m.at
			out.append({"at": at, "kind": "struct", "ref": o, "id": int(id), 
				"d": _defence(team, at), "shed": k == 1, "cut": cut.has(id), 

				"last": k == 0 and theirs == 1 and RtsConquest.of(game) == null})
	return out





func _defence(team: int, at: Vector3) -> float:
	var pic: RtsPicture = cmd._pic(team)
	var d: float = pic.threat_at(at, 60.0)




	if RtsIntel.post_memory and cmd.brain != null:
		d = maxf(d, RtsEstimator.men_equiv(cmd.brain.intel.near(team, at, 60.0).mix))
	for h in pic.hull_list():
		var hd: Dictionary = h
		var v = hd.get("v")
		if v == null or not is_instance_valid(v) or (v as Vehicle).dead\
		or (v as Vehicle).is_logistics():
			continue
		if (hd.at as Vector3).distance_to(at) < 90.0:
			d += HULL_MEN
	d += float(cmd._known_line_near(team, at, 40.0)) * 0.12
	for id in pic.works:
		var w: Dictionary = pic.works[id]
		if int(w.team) != team and (w.at as Vector3).distance_to(at) < 60.0:
			d += 2.0
	return d



func _choose(team: int, p: CommanderPersonality, groups: Array) -> Dictionary:
	var pic: RtsPicture = cmd._pic(team)
	var t_min: = _minutes()

	var factory: bool = net.facility_count(team, Facility.Kind.FACTORY) > 0\
	or (cmd._by_radar(team) and net.radar_of(team) != null)


	var hind: bool = RTS_BEHIND.lifter_to_hand(cmd, team) if RTS_BEHIND.airborne_fit_on else _hind_count(team) > 0
	var rockets: int = int(pic.composition().get(SoldierClass.Kind.ROCKET, 0))
	var army: int = cmd._men(team)



	var es: Dictionary = NUKE_AI.enemy_silo(team)
	if not es.is_empty():
		var st: = _silo_target(team, es)
		var best_plan: = int(Plan.ASSAULT)
		var best_fit: = 0.0
		for plan in [Plan.RAID, Plan.ASSAULT, Plan.ARMOUR, Plan.COMBINED]:
			var f: = _fit(team, plan, st, t_min, factory, hind, rockets, army)
			if f > best_fit:
				best_fit = f
				best_plan = int(plan)
		_event(team, "their silo is counting down (%.0f s): %s at it" % [float(es.left), 
			PLAN_NAME[best_plan]])
		return _open(team, p, best_plan, st, t_min)


	if cmd.brain != null and cmd.brain.closer != null:
		var cp: Dictionary = cmd.brain.closer.pick(team, self, groups)
		if bool(cp.get("busy", false)):
			return {}
		if not cp.is_empty():
			return _open(team, p, int(cp.plan), cp.target, t_min, true)
	var tgts: = _targets(team, groups)


	var blind: = true
	for t: Dictionary in tgts:
		if String(t.kind) == "struct":
			blind = false
			break




	if tgts.size() > 6:
		tgts.sort_custom( func(a, b): return _from_front(team, a.at) < _from_front(team, b.at))
		var kept: Array = []
		var ground_n: = 0
		for t: Dictionary in tgts:
			if _is_ground(t):
				if ground_n >= GROUND_MAX:
					continue
				ground_n += 1
			kept.append(t)
			if kept.size() >= 6:
				break
		tgts = kept
	var cands: Array = []
	if blind:


		for plan in [Plan.RAID, Plan.ASSAULT]:
			var gbest: = {}
			var gbest_s: = 0.0
			for t: Dictionary in tgts:
				var gs: = _fit(team, plan, t, t_min, factory, hind, rockets, army)
				if gs > gbest_s:
					gbest_s = gs
					gbest = t
			if not gbest.is_empty():
				cands.append(_cand(team, p, plan, gbest, gbest_s))


		var look: = _blind_target(team)




		var enough: bool = _sections(team) >= 2
		if not look.is_empty() and enough and not _running(groups, Plan.PROBE)\
		and _sim() >= float(_probe_cool.get(_k(team), 0.0)):
			cands.append(_cand(team, p, Plan.PROBE, look, 1.0))


		var others: = 0
		for og: Dictionary in groups:
			if int(og.plan) != Plan.PROBE:
				others += 1
		if not look.is_empty() and army >= 16 and others == 0:
			cands.append(_cand(team, p, Plan.ASSAULT, look, 0.8))
	else:
		for plan in [Plan.RAID, Plan.ASSAULT, Plan.ARMOUR, Plan.AIRBORNE, Plan.COMBINED]:
			var best: = {}
			var best_s: = 0.0
			for t: Dictionary in tgts:
				var s: = _fit(team, plan, t, t_min, factory, hind, rockets, army)
				if s > best_s:
					best_s = s
					best = t
			if not best.is_empty():
				cands.append(_cand(team, p, plan, best, best_s))
	if cands.is_empty():
		return {}



	if cmd.brain != null:
		var bp: Dictionary = cmd.brain.choose(team, p, cands)
		if bp.is_empty():
			return {}

		if int(bp.plan) == Plan.PROBE and _running(groups, Plan.PROBE):
			return {}

		for og: Dictionary in groups:
			if int(og.plan) == Plan.PROBE and RtsBrain._key({"target": og.target})\
			== RtsBrain._key({"target": bp.target}):
				return {}
		return _open(team, p, int(bp.plan), bp.target, t_min)
	var pick: = _draw(team, p, cands)
	if pick.is_empty():
		return {}
	var tgt: Dictionary = pick.target
	return _open(team, p, int(pick.plan), tgt, t_min)



func _fit(team: int, plan: int, t: Dictionary, t_min: float, factory: bool, 
		hind: bool, rockets: int, army: int) -> float:
	var d: float = float(t.d)
	var s: = 0.0


	if _is_ground(t):
		if plan == Plan.AIRBORNE or plan == Plan.COMBINED:
			return 0.0
	match plan:
		Plan.RAID:


			if d > 5.0:
				return 0.0
			s = 1.3 - 0.15 * d
			if bool(t.shed):
				s += 0.3
			if bool(t.cut):
				s += 0.4
			if t_min < 8.0:
				s += 0.3
		Plan.ASSAULT:

			s = 0.9 + 0.06 * d
			if rockets >= 2:
				s += 0.35
			if _flank_open(team, t):
				s += 0.25

			if d < WEAK_THREAT:
				s -= 0.6
		Plan.ARMOUR:
			if not factory:
				return 0.0

			if RTS_BEHIND.needs_fit_on and not RTS_BEHIND.armour_to_hand(self, team, 2):
				return 0.0
			s = 1.0 + 0.05 * d - 0.2 * minf(float(rockets), 4.0)
			if net.researched(team):
				s += 0.3
			if _flank_open(team, t):
				s += 0.2

			s += 0.2 * minf(float(_loose_roles(team).get("armour", 0)), 3.0)
		Plan.AIRBORNE:

			if not hind:
				return 0.0


			var dc: Dictionary = _open_cache.get(team, {})
			var dk: = "drop%d" % int(t.get("id", 0))
			var dh: Dictionary = dc.get(dk, {})
			var clear: = false
			if not dh.is_empty() and _sim() - float(dh.t) < 30.0:
				clear = bool(dh.open)
			else:
				clear = _drop_point(team, t.at) != Vector3.INF
				dc[dk] = {"open": clear, "t": _sim()}
				_open_cache[team] = dc
			if not clear:
				return 0.0
			s = 1.5
			if _from_front(team, t.at) > 220.0:
				s += 0.3
			if rockets >= 2:
				s *= 0.5
		Plan.COMBINED:


			if not factory or (t_min < 8.0 and army < 30):
				return 0.0


			if RTS_BEHIND.needs_fit_on and not RTS_BEHIND.armour_to_hand(self, team, 1):
				return 0.0
			s = 0.7 + 0.08 * d
			if bool(t.last):
				s += 0.6
			if bool(t.cut):
				s += 0.3
	if bool(t.last) and plan != Plan.RAID:
		s += 0.3
	if s > 0.0 and _is_ground(t):
		s += GROUND_PULL * (0.5 if plan == Plan.ARMOUR else 1.0)



		if String(t.kind) == "point":
			s += war.point_pull(team) * (0.5 if plan == Plan.ARMOUR else 1.0)
	return maxf(s, 0.0)


func _cand(team: int, p: CommanderPersonality, plan: int, t: Dictionary, 
		fit: float) -> Dictionary:
	var s: = fit * _prior(p, plan)



	var hist: Array = _history.get(_k(team), [])
	if float(t.get("d", 0.0)) < 3.0:
		pass
	elif not hist.is_empty() and int(hist[hist.size() - 1]) == plan:
		s *= 0.55
	elif hist.size() >= 2 and int(hist[hist.size() - 2]) == plan:
		s *= 0.8
	return {"plan": plan, "target": t, "score": s}


func _prior(p: CommanderPersonality, plan: int) -> float:
	match plan:
		Plan.RAID:
			return p.plan_raid
		Plan.ASSAULT:
			return p.plan_assault
		Plan.ARMOUR:
			return p.plan_armour
		Plan.AIRBORNE:
			return p.plan_air
		Plan.COMBINED:
			return p.plan_combined
	return 1.0





func _draw(team: int, p: CommanderPersonality, cands: Array) -> Dictionary:
	var rng: RandomNumberGenerator = _rng.get(team)
	if rng == null:
		rng = RandomNumberGenerator.new()
		rng.seed = int(game.cfg.map_seed) * 17 + team * 3 + 11
		_rng[team] = rng
	var tmp: float = maxf(p.temperature, 0.05)
	var best: = - INF
	for c: Dictionary in cands:
		best = maxf(best, float(c.score))
	if best <= 0.0:
		return {}
	var weights: Array = []
	var total: = 0.0
	for c: Dictionary in cands:
		var w: float = exp((float(c.score) - best) / tmp) if float(c.score) > 0.0 else 0.0
		weights.append(w)
		total += w
	var r: float = rng.randf() * total
	for i in cands.size():
		r -= float(weights[i])
		if r <= 0.0 and float(weights[i]) > 0.0:
			return cands[i]
	return cands[cands.size() - 1]





func _hind_count(team: int) -> int:
	var n: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.heli != null\
		and not v.heli.down() and not v.heli.damaged()\
		and (cmd.air == null or cmd.air.can_lift(v)):
			n += 1
	return n


func _running(groups: Array, plan: int) -> bool:
	for g: Dictionary in groups:
		if int(g.plan) == plan:
			return true
	return false




var _sweep: = {}
var _looked: = {}







func _blind_target(team: int) -> Dictionary:
	var peak: Vector3 = cmd._pic(team).heat_peak()







	if peak != Vector3.INF and not _sweep_turn_due(int(_blind_turn.get(team, 0)), 
			not cmd._pic(team).bases.is_empty(), _minutes()):
		var fresh: = true
		for q: Vector3 in _looked.get(team, []):
			if q.distance_to(peak) < 80.0:
				fresh = false
				break
		if fresh:
			return {"at": _free(peak), "kind": "heat", "ref": null, "id": 0, 
				"d": 0.0, "shed": false, "cut": false, "last": false}
	var gate: Vector3 = _look_home(cmd._enemy_of(team))
	var k: int = int(_sweep.get(team, 0))
	var at: Vector3 = war._sweep_point(gate, k)
	return {"at": at, "kind": "gate" if k == 0 else "sweep", "ref": null, "id": 0, 
		"d": 0.0, "shed": false, "cut": false, "last": false}








static var start_look_on: bool = not UserArgs.args.has("--oldgatelook")
const START_LOOK_IN: = 150.0



func _look_home(enemy: int) -> Vector3:
	var gate: Vector3 = cmd._gate_of(enemy)
	if start_look_on and game.arena != null and enemy >= 0 and enemy < game.arena.spawns.size():
		var s: Vector3 = game.arena.spawns[enemy]
		if Vector2(s.x - gate.x, s.z - gate.z).length() > START_LOOK_IN:
			return Vector3(s.x, 0.0, s.z)
	return gate





static func _sweep_turn_due(turn: int, base_known: bool, minutes: float) -> bool:
	return blind_sweep_on and not base_known and minutes >= BLIND_SWEEP_FROM and turn % 2 == 1



func _arrived_blind(team: int, t: Dictionary) -> void :
	var looked: Array = _looked.get(team, [])
	looked.append(t.at)
	if looked.size() > 12:
		looked.pop_front()
	_looked[team] = looked
	if String(t.kind) != "heat":
		_sweep[team] = int(_sweep.get(team, 0)) + 1




func _flank_open(team: int, t: Dictionary) -> bool:
	if t.has("open"):
		return bool(t.open)


	var cache: Dictionary = _open_cache.get(team, {})
	var id: int = int(t.get("id", 0))
	var hit: Dictionary = cache.get(id, {})
	if not hit.is_empty() and _sim() - float(hit.t) < 30.0:
		t["open"] = bool(hit.open)
		return bool(hit.open)
	var at: Vector3 = t.at
	var back: = _assembly(team, at) - at
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 0.01 else Vector3.FORWARD
	var open: bool = not cmd._hook_point(team, at, back, 1.0).is_empty()\
	or not cmd._hook_point(team, at, back, -1.0).is_empty()
	cache[id] = {"open": open, "t": _sim()}
	_open_cache[team] = cache
	t["open"] = open
	return open



var _open_cache: = {}





func _drop_point(team: int, at: Vector3) -> Vector3:
	var pic: RtsPicture = cmd._pic(team)
	var sum: = Vector3.ZERO
	var n: = 0
	for c in pic.contact_list():
		var cp: Vector3 = c.pos
		if cp.distance_to(at) < 80.0:
			sum += cp
			n += 1
	var away: Vector3 = at - sum / float(n) if n > 0 else at - cmd._gate_of(team)
	away.y = 0.0
	if away.length_squared() < 1.0:
		return Vector3.INF
	away = away.normalized()
	var drop: = at + away * RtsOps.DROP_PAST
	var half: float = float(game.arena.half) - 10.0
	drop.x = clampf(drop.x, - half, half)
	drop.z = clampf(drop.z, - half, half)
	drop = _free_vehicle(drop)
	if pic.threat_at(drop, RtsOps.DROP_CLEAR) > RtsOps.DROP_THREAT:
		return Vector3.INF
	return drop



func _from_front(team: int, at: Vector3) -> float:
	var best: = INF
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
			best = minf(best, f.global_position.distance_to(at))
	return best



func _open(team: int, p: CommanderPersonality, plan: int, target: Dictionary, 
		t_min: float, close: = false) -> Dictionary:
	var comp: = _compose(team, p, plan, float(target.d), t_min)



	if cmd.brain != null:
		var sz: Dictionary = cmd.brain.size(team, plan, target)
		comp.men = int(sz.men)
		comp.min = int(sz.min)




		if plan == Plan.ASSAULT or plan == Plan.ARMOUR or plan == Plan.COMBINED:
			var all_men: float = RtsEstimator.men_equiv(cmd.brain.available(team))
			comp.men = maxi(int(comp.men), roundi(all_men * MAIN_SHARE))




		if fill_on:
			var have_n: int = int(_pool_men.get(_k(team), int(comp.men)))
			comp.men = clampi(int(comp.men), int(comp.min), maxi(have_n, int(comp.min)))
		var wnt: Dictionary = comp.want
		wnt["sec"] = maxi(int((comp.need as Dictionary).get("sec", 1)), 
			int(ceil(float(comp.men) / float(SECTION_MEN))))


		if close and cmd.brain.closer != null:
			cmd.brain.closer.shape(team, self, comp, int(_pool_men.get(_k(team), int(comp.men))))
	TRENCH_RUSH.shape(self, team, p, plan, target, comp)
	var asm: = _assembly(team, target.at)
	var now: = _sim()
	var g: = {"id": _next_id, "team": team, "plan": plan, "phase": Phase.FORM, 
		"t0": now, "pt": now, "target": target, "want": comp.want, "need": comp.need, 
		"men_want": int(comp.men), "men_min": int(comp.min), "secs": [], "hulls": [], 
		"hind": null, "peak": 0, "assembly": asm, "ld": Vector3.INF, "from": asm, 
		"posts": {}, "lift_sq": null, "lifted": false, "carried": {}, 
		"hhour": false, "hp_mark": -1.0, "hp_t": now, "taken": 0}
	if close:
		g["close"] = true
	_next_id += 1
	_event(team, "F%d %s forming against %s (defence %.0f): wants %s, %d men; assembling at (%d,%d)" % [
		int(g.id), PLAN_NAME[plan], _tname(target), float(target.d), 
		_roles(comp.want), int(comp.men), roundi(asm.x), roundi(asm.z)])
	return g




func _compose(team: int, p: CommanderPersonality, plan: int, d: float, 
		t_min: float) -> Dictionary:
	var size: float = maxf(p.force_size, 0.3)


	var floor_men: float = minf(8.0 + 1.2 * t_min, 30.0)
	var cap: float = maxf(net.force_cap(team) * 0.8, 8.0)
	var fac: bool = net.facility_count(team, Facility.Kind.FACTORY) > 0\
	or (cmd._by_radar(team) and net.radar_of(team) != null)
	var men: = 5.0
	var lo: = 3
	var want: = {}
	var need: = {}
	match plan:
		Plan.PROBE:
			want = {"sec": 1, "tech": 1 if fac else 0}
			need = {"sec": 1}
		Plan.RAID:
			men = clampf(2.0 * d + 7.0, 8.0, 14.0) * size
			lo = 7
			want = {"sec": 2, "tech": 1 if fac else 0, "carrier": 1 if fac else 0}
			need = {"sec": 2}




			if RtsWar.pressure and d < 3.0:
				men = clampf(men, 5.0, 8.0)
				lo = 4
				want["sec"] = 1
				need = {"sec": 1}
		Plan.ASSAULT:
			men = clampf(3.0 * d + floor_men, 12.0, 32.0) * size
			lo = 11
			want = {"sec": 3, "mortar": 1, "drone": 1}
			need = {"sec": 3}
		Plan.ARMOUR:
			men = clampf(2.0 * d + 7.0, 9.0, 22.0) * size
			lo = 8
			want = {"armour": 3 if d > 8.0 else 2, "carrier": 1, "sec": 2, "drone": 1}
			need = {"armour": 2, "sec": 2}
		Plan.AIRBORNE:
			men = clampf(2.5 * d + floor_men * 0.8, 12.0, 26.0) * size
			lo = 10
			want = {"hind": 1, "sec": 3, "mortar": 1}
			need = {"hind": 1, "sec": 2}
		Plan.COMBINED:
			men = clampf(3.0 * d + floor_men, 18.0, 40.0) * size
			lo = 16
			want = {"armour": 2, "carrier": 1, "tech": 1, "sec": 4, "mortar": 1, 
				"drone": 1, "gun": 1, "hind": 1}
			need = {"armour": 1, "sec": 4}




	if plan == Plan.ASSAULT or plan == Plan.RAID or plan == Plan.AIRBORNE:
		var loose: = _loose_roles(team)
		var la: int = mini(int(loose.get("armour", 0)), 2)
		if la > int(want.get("armour", 0)):
			want["armour"] = la
		if int(loose.get("carrier", 0)) > 0 and int(want.get("carrier", 0)) == 0:
			want["carrier"] = 1










	var pool: float = net.men(team) if SupplyNet.manpower_enabled() else 30.0
	if RtsWar.pressure and war != null and war._teching(team, p):
		pool = 0.0


	var home_men: int = cmd._men(team) - (war.picket_men(team) if war != null else 0)
	cap = minf(cap, maxf((float(home_men) + pool) * 0.7, float(lo)))
	men = minf(men, cap)
	want["sec"] = maxi(int(want.get("sec", 1)), int(ceil(men / float(SECTION_MEN))))
	return {"want": want, "need": need, "men": roundi(men), "min": mini(lo, roundi(men))}













static var muster_meet_on: bool = not UserArgs.args.has("--oldmuster")









static var far_march_on: bool = not UserArgs.args.has("--oldstraightin")
const STRAIGHT_IN_MAX: = 250.0

const LATE_COUNT_R: = 120.0







static var base_weak_gap_on: bool = not UserArgs.args.has("--oldbaseweak")













static var muster_fwd_on: bool = not UserArgs.args.has("--oldmusterback")
const FWD_STEP: = 40.0
const FWD_TRIES: = 3
const FWD_QUIET_R: = 90.0
const FWD_CLEAR: = 130.0

const MUSTER_FROM: = 150.0

const MUSTER_SAVE_M: = 60.0



static func _muster_cost(froms: PackedVector3Array, c: Vector3, at: Vector3) -> float:
	var walk: = 0.0
	for f: Vector3 in froms:
		walk = maxf(walk, Vector2(f.x - c.x, f.z - c.z).length())
	return walk + Vector2(at.x - c.x, at.z - c.z).length()



func _muster_froms(team: int, g: Dictionary) -> PackedVector3Array:
	var out: = PackedVector3Array()
	for sq in g.get("secs", []):
		if is_instance_valid(sq) and not (sq.alive() as Array).is_empty():
			out.append(sq.centre() as Vector3)
	if out.is_empty():
		out.append(cmd._team_centre(team))
	return out




func _muster_spot(team: int, at: Vector3, g: Dictionary) -> Vector3:
	var froms: = _muster_froms(team, g)
	var best: = Vector3.INF
	var best_c: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0\
		or cmd.base_contested(team, f):
			continue
		var c: = _muster_cost(froms, f.global_position, at)
		if c < best_c:
			best_c = c
			best = f.global_position
	var pts = net.points if net != null else null
	if pts != null and war != null:
		for pt in pts.points:
			var pa: Vector3 = pt.at
			if Vector2(pa.x - at.x, pa.z - at.z).length() < MUSTER_FROM or not war.point_quiet(team, pt):
				continue
			var c: = _muster_cost(froms, pa, at)
			if c < best_c:
				best_c = c
				best = pa

	if muster_fwd_on and not (g.get("secs", []) as Array).is_empty():
		var fw: = _muster_forward(team, at, froms)
		if fw != Vector3.INF and _muster_cost(froms, fw, at) < best_c:
			best = fw
	return best




func _muster_forward(team: int, at: Vector3, froms: PackedVector3Array) -> Vector3:
	if froms.is_empty():
		return Vector3.INF
	var c: = Vector3.ZERO
	for f: Vector3 in froms:
		c += f
	c /= float(froms.size())
	var back: = c - at
	back.y = 0.0
	var d: = back.length()
	if d < 1.0:
		return Vector3.INF
	back /= d
	var pic: RtsPicture = cmd._pic(team)
	var contacts: Array = cmd.intel(team)
	var half: float = game.arena.half - 14.0 if game != null and game.arena != null else INF
	for i in FWD_TRIES:
		var dd: float = maxf(d, MUSTER_FROM) + FWD_STEP * float(i)
		var spot: = at + back * dd
		spot.y = 0.0
		if absf(spot.x) > half or absf(spot.z) > half:
			break
		if cmd.threat_at(contacts, spot, FWD_QUIET_R) >= 1.0:
			continue
		var clear: = true
		if pic != null:
			for table: Dictionary in [pic.bases, pic.sheds]:
				for id in table:
					if ((table[id] as Dictionary).at as Vector3).distance_to(spot) < FWD_CLEAR:
						clear = false
						break
				if not clear:
					break
		if clear:
			return spot
	return Vector3.INF





func _assembly(team: int, at: Vector3, g: = {}) -> Vector3:
	if muster_meet_on and cmd.brain != null:
		var spot: = _muster_spot(team, at, g)
		if spot != Vector3.INF:
			var away: = at - spot
			away.y = 0.0
			var la: = away.length()
			if la > 1.0:
				away /= la
			return _free(spot - away * ASSEMBLY_BACK)
	var best: Fob = _assembly_base(team, at)
	var base: Vector3 = best.global_position if best != null else cmd._team_centre(team)
	var dir: = at - base
	dir.y = 0.0
	var l: = dir.length()
	if l > 1.0:
		dir /= l


	if cmd.brain != null and best != null:
		return _free(base - dir * ASSEMBLY_BACK)
	return _free(base + dir * minf(35.0, l * 0.3))





func _assembly_base(team: int, at: Vector3) -> Fob:
	var best: Fob = null
	var best_d: = INF
	var safe: Fob = null
	var safe_d: = INF
	for f: Fob in net.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var d: float = f.global_position.distance_to(at)
		if d < best_d:
			best_d = d
			best = f
		if fill_on and cmd.brain != null and d < safe_d and not cmd.base_contested(team, f):
			safe_d = d
			safe = f
	return safe if safe != null else best


func _free(p: Vector3) -> Vector3:
	if game.map == null:
		return Vector3(p.x, 0.0, p.z)
	var fc: Vector2i = game.map.nearest_free(p)
	var fw: Vector3 = game.map.fine_to_world(fc.x, fc.y)
	return Vector3(fw.x, 0.0, fw.z)


func _free_vehicle(p: Vector3) -> Vector3:
	var q: = p
	if game.map != null and game.map.covers(q):
		q = game.map.nearest_free_vehicle(q)
	return Vector3(q.x, 0.0, q.z)




func _event(team: int, text: String) -> void :
	var tn: String = Game.TEAM_NAME[team] if team < Game.TEAM_NAME.size() else str(team)
	print("[force] %s %s %s" % [_clock(), tn, text])
	cmd._last_note[team] = text


func _clock() -> String:
	var t: = int(_sim())
	return "%d:%02d" % [t / 60, t % 60]


func _tname(t: Dictionary) -> String:
	var at: Vector3 = t.get("at", Vector3.ZERO)
	var what: = "their ground"
	match String(t.get("kind", "")):
		"struct":

			var o = t.get("ref")
			if o == null or not is_instance_valid(o):
				what = "their structure"
			elif o is Fob:
				what = "their base"
			elif o is Facility:
				what = "their %s" % String(Facility.KIND_NAME[int(o.kind)]).to_lower()
			else:
				what = "their structure"
		"gate":
			what = "their gate"
		"sweep":
			what = "a sweep of their ground"
		"heat":
			what = "where they were seen"
		"point":
			what = "point %s" % String(t.get("letter", "?"))
		"town":
			what = "the town"
		"guns":
			what = "their guns, %d crews" % int(t.get("guns", 0))
	return "%s (%d,%d)" % [what, roundi(at.x), roundi(at.z)]


func _roles(r: Dictionary) -> String:
	var parts: PackedStringArray = []
	for k in ["sec", "armour", "carrier", "tech", "hind", "mortar", "drone", "gun"]:
		var n: int = int(r.get(k, 0))
		if n > 0:
			parts.append("%d %s" % [n, k])
	return " ".join(parts)






func _have(team: int, g: Dictionary) -> Dictionary:
	var h: = {"sec": 0, "armour": 0, "carrier": 0, "tech": 0, "hind": 0, 
		"mortar": 0, "drone": 0, "gun": mini(cmd._batteries(team), 1)}
	for sq in g.secs:
		h["sec"] = int(h["sec"]) + 1

		if SupplyNet.MECH_SQUAD.carrier_of(sq) != null:
			h["carrier"] = int(h["carrier"]) + 1
		for m in sq.alive():
			var k: int = m.body.cls.kind
			if k == SoldierClass.Kind.MORTAR:
				h["mortar"] = int(h["mortar"]) + 1
			elif k == SoldierClass.Kind.DRONE:
				h["drone"] = int(h["drone"]) + 1
	var roles: Dictionary = g.get("roles", {})
	for v in g.hulls:
		var r: = String(roles.get((v as Vehicle).get_instance_id(), "armour"))
		h[r] = int(h.get(r, 0)) + 1
	if g.get("hind") != null:
		h["hind"] = 1
	return h


func _needs_met(team: int, g: Dictionary) -> bool:
	var h: = _have(team, g)
	var need: Dictionary = g.need
	for k in need:
		if int(h.get(k, 0)) < int(need[k]):
			return false
	return true


func _has_class(sq, kind: int) -> bool:
	for m in sq.alive():
		if m.body.cls.kind == kind:
			return true
	return false






func _recruit(team: int, p: CommanderPersonality, g: Dictionary, free: Array, 
		present: Array) -> void :
	var want: Dictionary = g.want
	var asm: Vector3 = g.assembly
	var h: = _have(team, g)
	var guard: = 0


	var rej: = {"small": 0, "ammo": 0, "contact": 0}




	var bar: float = p.attack_ammo
	if RtsBrain.ammo_brain_on and cmd.brain != null and cmd.bases_dry(team, p):
		bar *= 0.5
	if int(h.sec) < int(want.get("sec", 0)):
		for sq in free:
			if (sq.alive() as Array).size() < SECTION_MIN_MEN:
				rej.small += 1
			elif sq.ammo_state() < bar:
				rej.ammo += 1
			elif sq.in_contact():
				rej.contact += 1
	g["rej"] = rej


	while int(h.sec) < int(want.get("sec", 0)) and _men(g) < int(g.men_want)\
	and guard < 12:
		guard += 1
		var best = null
		var best_s: = - INF
		for sq in free:
			var n: int = (sq.alive() as Array).size()



			if n < SECTION_MIN_MEN or sq.ammo_state() < bar or sq.in_contact():
				continue

			if gather_fix and war != null and war.stuck_out(sq):
				continue
			var s: float = float(n) * 0.3 - (sq.centre() as Vector3).distance_to(asm) / 100.0
			if int(h.mortar) < int(want.get("mortar", 0))\
			and _has_class(sq, SoldierClass.Kind.MORTAR):
				s += 2.0
			if int(h.drone) < int(want.get("drone", 0))\
			and _has_class(sq, SoldierClass.Kind.DRONE):
				s += 2.0

			if int(g.plan) == Plan.PROBE and (_has_class(sq, SoldierClass.Kind.MORTAR)
					or _has_class(sq, SoldierClass.Kind.DRONE)):
				s -= 2.0
			if s > best_s:
				best_s = s
				best = sq
		if best == null:
			break
		free.erase(best)
		(g.secs as Array).append(best)
		present.append(best)
		h = _have(team, g)


	for role in ["mortar", "drone"]:
		if int(h[role]) >= int(want.get(role, 0)):
			continue
		var kind: int = SoldierClass.Kind.MORTAR if role == "mortar" else SoldierClass.Kind.DRONE
		var pick = null
		var pick_d: = INF
		for sq in free:
			if not _has_class(sq, kind) or (gather_fix and war != null and war.stuck_out(sq)):
				continue
			var d: float = (sq.centre() as Vector3).distance_to(asm)
			if d < pick_d:
				pick_d = d
				pick = sq
		if pick != null:
			free.erase(pick)
			(g.secs as Array).append(pick)
			present.append(pick)
			h = _have(team, g)

	var roles: Dictionary = g.get("roles", {})
	for v: Vehicle in game.vehicles:
		if not _hull_free(team, v):
			continue
		var role: = _role_for(v, want, h)
		if role == "":
			continue
		(g.hulls as Array).append(v)
		roles[v.get_instance_id()] = role
		h[role] = int(h.get(role, 0)) + 1
	g["roles"] = roles

	if int(want.get("hind", 0)) > 0 and g.get("hind") == null and cmd.air != null:
		for v: Vehicle in game.vehicles:
			if is_instance_valid(v) and not v.dead and v.team == team and not v.player\
			and v.heli != null and not in_group(v) and cmd.air.idle(v)\
			and (int(g.plan) != Plan.AIRBORNE or cmd.air.can_lift(v)):
				g.hind = v
				break




func _hull_free(team: int, v: Vehicle) -> bool:
	if not is_instance_valid(v) or v.dead or v.tracks_dead or v.team != team or v.player:
		return false
	if v.heli != null or v.is_battery() or v.is_logistics():
		return false
	if in_group(v):
		return false
	if cmd.ops != null and cmd.ops.holds_hull(v):
		return false

	if cmd.mounted != null and cmd.mounted.holds_hull(v):
		return false
	if cmd.armour != null and cmd.armour.busy(v):
		return false
	return true



func _role_for(v: Vehicle, want: Dictionary, h: Dictionary) -> String:


	if v.is_mrap():
		if int(h.tech) < int(want.get("tech", 0)):
			return "tech"
		return "carrier" if int(h.carrier) < int(want.get("carrier", 0)) else ""

	if v.kind == Vehicle.Kind.TECHNICAL or v.is_jeep():
		return "tech" if int(h.tech) < int(want.get("tech", 0)) else ""
	if v.is_transport():
		if int(h.carrier) < int(want.get("carrier", 0)):
			return "carrier"
	if int(h.armour) < int(want.get("armour", 0)):
		return "armour"
	return ""







func tech_kind(team: int) -> int:
	var f: = Game.faction_of(team)
	var first: int = Faction.hull_for(f, Vehicle.Kind.TECHNICAL, 0, true)
	if not Faction.fields(f, Vehicle.Kind.JEEP) or first == Vehicle.Kind.JEEP:
		return first
	var jeeps: = 0
	var others: = 0
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team\
		or Vehicle.ROLE[v.kind] != Vehicle.Kind.TECHNICAL:
			continue
		if v.is_jeep():
			jeeps += 1
		else:
			others += 1
	return Vehicle.Kind.JEEP if others > jeeps else first






func _park_loose_hulls(team: int, groups: Array) -> void :
	var fg: = _forming(groups)
	var at: Vector3 = fg.assembly if not fg.is_empty() else _home(team)
	var ids: = {}
	if at == Vector3.INF or cmd.armour == null:
		_parked[_k(team)] = ids
		return




	var key: = "%d,%d" % [roundi(at.x), roundi(at.z)]
	var old: Dictionary = _parked.get(_k(team), {})
	var same: bool = String(old.get("k", "")) == key
	ids["k"] = key
	var i: = 0
	for v: Vehicle in game.vehicles:
		if not _hull_free(team, v) or v.pit != null:
			continue
		var vid: = v.get_instance_id()
		var post: Vector3 = old.get(vid, Vector3.INF) if same else Vector3.INF
		if post == Vector3.INF:
			var a: = float(i) * 2.4
			post = _free_vehicle(at + Vector3(cos(a), 0.0, sin(a))
				* (16.0 + 4.0 * float(mini(i, 12))))
		ids[vid] = post
		i += 1
		_drive(v, post)
	_parked[_k(team)] = ids


func _home(team: int) -> Vector3:
	var f: Fob = war._front_base(team)
	return _free(f.global_position) if f != null else Vector3.INF











static var own_section_on: bool = not UserArgs.args.has("--oldownsection")

static var own_sections: = 0






func next_buy(team: int, p: CommanderPersonality) -> Dictionary:


	if cmd.mounted != null:
		var mb: Dictionary = cmd.mounted.next_buy(team, p)
		if not mb.is_empty():
			return mb
	var g: = _forming(_groups.get(_k(team), []))
	if g.is_empty():
		return {}
	var want: Dictionary = g.want
	var h: = _have(team, g)
	var loose: = _loose_roles(team)

	var q_fac: = _queued(team, Facility.Kind.FACTORY)\
	+ (net.pending_calls(team) if cmd._by_radar(team) else 0)
	var q_bar: = _queued(team, Facility.Kind.BARRACKS)
	var hw: float = RtsSettings.i().hull_cap_weight


	if own_section_on and TRENCH_RUSH.foundation_on and int(want.get("carrier", 0)) > 0 and q_bar == 0:
		var cars_have: int = int(h.carrier) + int(loose.get("carrier", 0))
		if cars_have > 0 and int(h.sec) < mini(cars_have, maxi(int(want.get("sec", 1)), 1)):
			var rifles: int = SQUAD_CARDS.unit_for(game, Facility.Kind.BARRACKS, SoldierClass.Kind.RIFLEMAN)
			if cmd._can_produce(team, Facility.Kind.BARRACKS, rifles):
				own_sections += 1
				return {"trainer": Facility.Kind.BARRACKS, "unit": rifles, "weight": 1.0}


	var short: = 0
	for role in ["armour", "carrier", "tech"]:
		short += maxi(int(want.get(role, 0)) - int(h[role]) - int(loose.get(role, 0)), 0)
	if short - q_fac > 0:
		for role in ["armour", "carrier", "tech"]:
			if int(want.get(role, 0)) - int(h[role]) - int(loose.get(role, 0)) <= 0:
				continue


			if role != "armour" and cmd.mounted != null:
				continue

			var kind: int = tech_kind(team)
			if role == "armour":
				kind = Vehicle.Kind.TANK\
				if cmd._can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.TANK)\
				else _carrier(team)

				if kind != Vehicle.Kind.TANK and cmd.mounted != null:
					continue
			elif role == "carrier":

				kind = _carrier(team)




				if cmd._can_produce(team, Facility.Kind.FACTORY, SupplyNet.MECH_UNIT)\
				and net.has_men(team, SupplyNet.men_for(Facility.Kind.FACTORY, SupplyNet.MECH_UNIT)):
					return {"trainer": Facility.Kind.FACTORY, "unit": SupplyNet.MECH_UNIT, 
						"weight": hw}
			if cmd._can_produce(team, Facility.Kind.FACTORY, kind):
				return {"trainer": Facility.Kind.FACTORY, "unit": kind, "weight": hw}



	if int(want.get("hind", 0)) > 0 and g.get("hind") == null\
	and not net.hinds_over_pads(team):
		var air_unit: int = cmd.pad_aircraft(team)
		if int(g.plan) == Plan.AIRBORNE and cmd.air != null and cmd.air.lift_unit(team) >= 0:
			air_unit = cmd.air.lift_unit(team)
		if cmd._can_produce(team, Facility.Kind.HELIPAD, air_unit):
			return {"trainer": Facility.Kind.HELIPAD, "unit": air_unit, "weight": hw}

	if int(want.get("gun", 0)) > 0 and cmd._batteries(team) == 0 and q_fac == 0\
	and cmd._can_produce(team, Facility.Kind.FACTORY, cmd.battery_unit(team)):
		return {"trainer": Facility.Kind.FACTORY, "unit": cmd.battery_unit(team), "weight": hw}

	for role in ["mortar", "drone"]:
		var kind: int = SoldierClass.Kind.MORTAR if role == "mortar" else SoldierClass.Kind.DRONE
		var outside: int = cmd._class_count(team, kind) - int(h[role])
		if int(want.get(role, 0)) > int(h[role]) + maxi(outside, 0) and q_bar == 0\
		and cmd._can_produce(team, Facility.Kind.BARRACKS, kind):


			return {"trainer": Facility.Kind.BARRACKS, 
				"unit": SQUAD_CARDS.unit_for(game, Facility.Kind.BARRACKS, kind), 
				"weight": 2.0 if role == "mortar" else 1.0}

	var men_short: int = int(g.men_want) - _men(g) - _loose_men(team) - q_bar






	if men_short > 0:
		return {"infantry": true}
	return {}







func _carrier(team: int) -> int:
	var k: = Faction.hull_for(Game.faction_of(team), Vehicle.Kind.APC, game.carrier_turn(team), true)
	return k if not Vehicle.utility_kind(k) else Vehicle.Kind.BMP



func _loose_roles(team: int) -> Dictionary:
	var out: = {}
	for v: Vehicle in game.vehicles:
		if not _hull_free(team, v):
			continue
		var r: = "armour"
		if Vehicle.ROLE[v.kind] == Vehicle.Kind.TECHNICAL:
			r = "tech"
		elif v.is_transport():
			r = "carrier"
		out[r] = int(out.get(r, 0)) + 1
	return out



func _loose_men(team: int) -> int:
	var n: = 0
	for sq in cmd._my_squads(team):
		if not holds_section(sq):
			n += (sq.alive() as Array).size()
	return n


func _queued(team: int, kind: int) -> int:
	var n: = 0
	for f: Facility in net.facilities:
		if is_instance_valid(f) and f.team == team and f.kind == kind:
			n += f.queued()
	return n





func _advance(team: int, p: CommanderPersonality, g: Dictionary, present: Array) -> bool:
	var now: = _sim()
	var tgt: Dictionary = g.target

	if gather_fix and int(g.phase) != Phase.FORM and int(g.get("dropped_out", 0)) > 0\
	and (g.secs as Array).is_empty() and (g.hulls as Array).is_empty()\
	and g.get("hind") == null:
		_end(team, g, "its sections stood still")
		return false






	if int(g.phase) == Phase.FORM and String(tgt.kind) != "struct" and not _is_ground(tgt)\
	and String(tgt.kind) != "guns":
		var others: Array = []
		for o: Dictionary in _groups.get(_k(team), []):
			if int(o.id) != int(g.id):
				others.append(o)
		if not _structs(team, others).is_empty():
			_end(team, g, "stood down: something of theirs is known -- replanning")
			return false
	if (String(tgt.kind) == "struct" or _is_ground(tgt)) and not _target_alive(team, tgt):
		if int(g.phase) == Phase.FORM:
			if not _retarget(team, g):
				_end(team, g, "its target went and there is no other")
				return false
		elif int(g.phase) != Phase.HOLD:
			g.taken = int(g.taken) + 1
			if cmd.brain != null:
				cmd.brain.note_taken(team, g)
			_event(team, "F%d %s: %s is down or ours" % [int(g.id), PLAN_NAME[int(g.plan)], 
				_tname(tgt)])
			_phase(g, Phase.HOLD)
	PRESS.step(self, team, p, g, present, now)
	TRENCH_RUSH.carry_on(self, team, g, now)
	match int(g.phase):
		Phase.FORM:
			return _form(team, p, g, present, now)
		Phase.MOVE:
			return _move(team, p, g, present, now)
		Phase.ATTACK:
			return _attack(team, p, g, present, now)
		Phase.HOLD:
			return _hold(team, p, g, present, now)
	return false


func _phase(g: Dictionary, ph: int) -> void :
	g.phase = ph
	g.pt = _sim()
	g.posts = {}


func _target_alive(team: int, t: Dictionary) -> bool:

	if _is_ground(t):
		var o = _ground_obj(t)
		return o != null and (int(o.holder) != team
			or (o.being_taken() and int(o.capture_team) != team))
	var r = t.get("ref")
	return r != null and is_instance_valid(r) and float(r.hp) > 0.0 and int(r.team) != team



func _retarget(team: int, g: Dictionary) -> bool:
	var tgts: = _targets(team, _groups.get(_k(team), []))
	if tgts.is_empty():
		return false
	var best: = {}
	var best_d: = INF
	for t: Dictionary in tgts:
		var d: float = (g.assembly as Vector3).distance_to(t.at)
		if d < best_d:
			best_d = d
			best = t
	g.target = best
	g.assembly = _assembly(team, best.at, g)
	g.posts = {}
	return true


func _form(team: int, p: CommanderPersonality, g: Dictionary, present: Array, 
		now: float) -> bool:
	var asm: Vector3 = g.assembly








	if fill_on and cmd.brain != null and not (muster_fwd_on and (g.secs as Array).is_empty()):
		var tat: Vector3 = (g.target as Dictionary).at
		var asm2: = _assembly(team, tat, g)


		var saved: = asm.distance_to(tat) - asm2.distance_to(tat)
		var better: bool = saved > MUSTER_NEARER
		if muster_meet_on:
			var froms: = _muster_froms(team, g)
			saved = _muster_cost(froms, asm, tat) - _muster_cost(froms, asm2, tat)
			better = saved > MUSTER_SAVE_M
		if asm2.distance_to(asm) > 30.0 and better:
			g.assembly = asm2
			g.from = asm2
			g.erase("closing")
			g.erase("due")
			remusters[team] = int(remusters.get(team, 0)) + 1
			_event(team, "F%d %s musters at (%d,%d) now, %d m %s %s" % [int(g.id), 
				PLAN_NAME[int(g.plan)], roundi(asm2.x), roundi(asm2.z), roundi(saved), 
				"less walk to" if muster_meet_on else "nearer", _tname(g.target)])
			asm = asm2
	var n: = present.size()





	var dig_at: = Vector3.INF
	if dig_wait_on and cmd.engineer != null:
		dig_at = cmd.engineer.work_point(team)
		if dig_at != Vector3.INF\
		and Vector2(dig_at.x - asm.x, dig_at.z - asm.z).length() > DIG_WAIT_R:
			dig_at = Vector3.INF
	g["dig_at"] = dig_at
	for i in n:
		var sq = present[i]
		if dig_at != Vector3.INF and not sq.in_contact() and _sec_here(sq, asm, dig_at):
			cmd._assign(sq, {"at": dig_at, "task": RtsCommander.Task.DIG, "score": 1.0, 
				"ref": null})
			dig_waits[team] = int(dig_waits.get(team, 0)) + 1
		else:
			cmd._assign(sq, {"at": _post_ring(g, sq, "asm", asm, i, n, 10.0), 
				"task": RtsCommander.Task.MUSTER, "score": 1.0, "ref": null})
	var j: = 0
	for v in g.hulls:
		_drive(v, _hull_ring(g, v, "asm", asm, j, 22.0))
		j += 1
	var men: = _men(g)
	var h: = _have(team, g)
	var gathered: = _gathered(g, asm)
	var needs: = _needs_met(team, g)



	if not needs and men >= int(g.men_want):
		var nd: Dictionary = g.need
		var keep: int = int(nd.get("sec", 0))
		nd["sec"] = mini(keep, int(h.sec))
		needs = _needs_met(team, g)
		nd["sec"] = keep
	var full: bool = men >= int(round(float(g.men_want) * 0.85))
	var waited: float = now - float(g.t0)
	var fmax: float = maxf(p.form_max, 30.0)



	if RtsWar.pressure:
		if int(g.plan) == Plan.RAID or int(g.plan) == Plan.PROBE:
			fmax *= 0.5
		if war != null and war._teching(team, p):
			fmax = minf(fmax, 60.0)



	if bool((g.target as Dictionary).get("silo", false)) and men >= 3\
	and (gathered >= 0.4 or now - float(g.t0) > 20.0):
		_launch(team, p, g, "their silo is counting down")
		return true

	if cmd.brain != null:
		return _form_gate(team, p, g, gathered, needs, now)
	var why: = ""
	var tg: Dictionary = g.target
	if int(g.plan) == Plan.PROBE and needs:
		why = "a look"
	elif needs and men >= int(g.men_min) and gathered >= 0.5\
	and (String(tg.kind) == "struct" or _is_ground(tg))\
	and _defence(team, tg.at) < WEAK_THREAT:



		why = "nobody home, straight in"
	elif needs and full and gathered >= GATHERED:
		why = "complete"
	elif needs and men >= int(g.men_min) and waited > fmax and gathered >= 0.5:
		why = "waited %ds for the rest" % int(waited)
	elif (men >= int(g.men_min) or (RtsWar.pressure
			and men >= maxi(int(ceil(float(g.men_min) * 0.75)), 4)))\
			and waited > fmax * 1.6:




		why = "without its %s" % _downgrade(g)
	elif waited > fmax * 2.5:



		var hist: Array = _history.get(_k(team), [])
		hist.append(int(g.plan))
		while hist.size() > 4:
			hist.pop_front()
		_history[_k(team)] = hist
		_end(team, g, "never formed: %d of %d men" % [men, int(g.men_min)])
		return false
	if why != "":
		_launch(team, p, g, why)
	return true









func _form_gate(team: int, p: CommanderPersonality, g: Dictionary, gathered: float, 
		needs: bool, now: float) -> bool:
	var s: = RtsSettings.i()
	var waited: = now - float(g.t0)
	var plan: = int(g.plan)
	var quick: bool = plan == Plan.RAID or plan == Plan.PROBE
	var deadline: float = maxf(s.ai_mass_wait, 20.0) * (0.5 if quick else 1.0)
	var late: bool = waited > deadline
	if plan != Plan.PROBE:

		for sq in g.secs:
			if sq.in_contact() and (sq.centre() as Vector3).distance_to(g.assembly) < GATHER_R * 1.5:
				var seen: = _nearest_theirs(team, _centre(g), g.assembly, ANSWER_R)
				if seen != Vector3.INF and answer(team, seen, "hit where it was gathering"):
					return true
				break




		var rem: = 0.0
		for sq in g.secs:
			var d: float = (sq.centre() as Vector3).distance_to(g.assembly)
			if d > GATHER_R and ( not gather_fix or _on_its_way(g, sq, d, now)):
				rem = maxf(rem, (d - GATHER_R) / MOVE_PACE_CMD)


		var due: float = float(g.get("due", float(g.t0) + deadline))
		if rem > 0.0:
			due = maxf(due, now + rem + 30.0)
		due = minf(due, float(g.t0) + deadline * 3.0)
		g["due"] = due
		late = now > due
	if not needs and waited < deadline * 0.5 and plan != Plan.PROBE:
		g["gate"] = "waiting for its %s" % _roles(g.need)
		return true
	if not needs and plan != Plan.PROBE:
		_downgrade(g)
	var gt: Dictionary = cmd.brain.gate(team, g, gathered)
	g["gate"] = String(gt.why)
	if bool(gt.go):
		if not (g.secs as Array).is_empty():
			cmd.brain.bark(team, g.secs[0], &"cmd_probe" if plan == Plan.PROBE else &"cmd_go")
		_launch(team, p, g, String(gt.why))
		return true
	if not bool(g.get("staged", false)) and gathered >= 0.5\
	and not (g.secs as Array).is_empty():
		g["staged"] = true
		cmd.brain.bark(team, g.secs[0], &"cmd_stage")




	if fill_on and plan != Plan.PROBE and not late and waited >= deadline * 0.5\
	and _go_with_gathered(team, p, g, 2.0):
		return true


	if late and plan != Plan.PROBE and _go_with_gathered(team, p, g):
		return true
	if late:
		var hist: Array = _history.get(_k(team), [])
		hist.append(plan)
		while hist.size() > 4:
			hist.pop_front()
		_history[_k(team)] = hist


		var why_end: = String(gt.why)
		if gather_fix and (g.secs as Array).is_empty() and (g.hulls as Array).is_empty():
			why_end = "no section came (%s)" % why_end
		_end(team, g, "not strong enough to win: %s" % why_end)
		return false
	return true





const WAY_SAMPLE: = 6.0
const WAY_GAIN: = 3.0
const WAY_MOVE: = 6.0






func _on_its_way(g: Dictionary, sq, d: float, now: float) -> bool:
	var cl: Dictionary = g.get("closing", {})
	g["closing"] = cl
	var sid: int = sq.get_instance_id()
	var c: Vector3 = sq.centre()
	var e: Dictionary = cl.get(sid, {})
	if e.is_empty():
		cl[sid] = {"d": d, "pos": c, "t": now, "on": true}
		return true
	if now - float(e.t) >= WAY_SAMPLE:
		e.on = float(e.d) - d >= WAY_GAIN or c.distance_to(e.pos as Vector3) >= WAY_MOVE
		e.d = d
		e.pos = c
		e.t = now
	return bool(e.on)





func _go_with_gathered(team: int, p: CommanderPersonality, g: Dictionary, mul: = 1.0) -> bool:
	var asm: Vector3 = g.assembly
	var here: Array = []
	for sq in g.secs:
		if _sec_here(sq, asm, g.get("dig_at", Vector3.INF)):
			here.append(sq)
	var hulls: Array = []
	for v in g.hulls:
		if (v as Node3D).global_position.distance_to(asm) < GATHER_R * 1.5:
			hulls.append(v)
	if here.is_empty() or here.size() == (g.secs as Array).size():
		return false
	var mix: = RtsEstimator.mix_of(here, hulls)
	var tgt: Dictionary = g.target
	var def: Dictionary = cmd.brain.defence(team, tgt.at, 70.0, RtsBrain._prior_share(tgt))
	var r: = RtsEstimator.ratio(mix, def.mix, def.fort, def.unc)
	var lo: float = float(RtsSettings.i().ai_min_group) * (0.6 if int(g.plan) == Plan.RAID else 1.0)
	if RtsEstimator.men_equiv(mix) < lo\
	or r < cmd.brain.threshold(team, int(g.plan), tgt.at) * maxf(mul, 1.0):
		return false
	var left: = (g.secs as Array).size() - here.size()
	g.secs = here
	g.hulls = hulls
	_launch(team, p, g, "with the %d sections that came (odds %.1f%s), %d left behind" % [
		here.size(), r, ", twice the gate" if mul > 1.0 else "", left])
	return true







func answer(team: int, at: Vector3, why: String) -> bool:
	if cmd.brain == null or at == Vector3.INF:
		return false
	var g: = _forming(_groups.get(_k(team), []))
	if g.is_empty() or (g.secs as Array).is_empty():
		return false
	var mix: = RtsEstimator.mix_of(g.secs, g.hulls)
	if RtsEstimator.men_equiv(mix) < float(SECTION_MIN_MEN * 2):
		return false







	if not _answer_home(team, g, at):
		return false


	if bool(g.get("close", false)) and cmd.brain.closer != null and not cmd.brain.closer.home_pressed(team, mix):
		return false




	var def: Dictionary = cmd.brain.defence(team, at, 70.0, 0.25)
	var r: = RtsEstimator.ratio(mix, def.mix, def.fort, def.unc)
	if r < 0.8:
		return false
	g.target = {"kind": "heat", "at": at, "d": float(RtsEstimator.men_equiv(def.mix)), 
		"answer": true}
	g["answer"] = why
	g["answer_at"] = at
	g["answer_seen"] = _sim()
	g.assembly = _centre(g)
	g.posts = {}
	_launch(team, cmd.general(team), g, "answering: %s (odds %.1f)" % [why, r])
	return true






func _answer_home(team: int, g: Dictionary, at: Vector3) -> bool:
	var plan: = int(g.plan)
	var main: bool = int(g.get("men_want", 0)) >= ANSWER_MAIN and (plan == Plan.ASSAULT
		or plan == Plan.COMBINED or plan == Plan.ARMOUR or plan == Plan.AIRBORNE)
	if not main or float(_men(g)) < 0.5 * float(g.men_want)\
	or _gathered(g, g.assembly) < 0.5:
		return true
	if at.distance_to(g.assembly) < GATHER_R * 1.5:
		return true
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.global_position.distance_to(at) < 70.0:
			return true
	return false



const ANSWER_MAIN: = 16




func _nearest_theirs(team: int, from: Vector3, near: Vector3, r: float) -> Vector3:
	var pic = cmd._pic(team)
	if pic == null:
		return Vector3.INF
	var now: float = pic._now()
	var best: = Vector3.INF
	var best_d: = INF
	for id in pic.contacts:
		var k: Dictionary = pic.contacts[id]
		if now - float(k.time) > ANSWER_FRESH:
			continue
		var p: Vector3 = k.pos
		if p.distance_to(near) > r:
			continue
		var d: = p.distance_to(from)
		if d < best_d:
			best_d = d
			best = p
	for id in pic.hulls:
		var k: Dictionary = pic.hulls[id]
		if now - float(k. when ) > ANSWER_FRESH:
			continue
		var p: Vector3 = k.at
		if p.distance_to(near) > r:
			continue
		var d: = p.distance_to(from)
		if d < best_d:
			best_d = d
			best = p
	return best






func _answer(team: int, p: CommanderPersonality, g: Dictionary, present: Array, 
		now: float) -> bool:
	if _broken(p, g):
		_end(team, g, "broken answering, %d of %d" % [_strength(g), int(g.peak)])
		return false
	g.peak = maxi(int(g.peak), _strength(g))
	var home: Vector3 = g.answer_at
	var seen: = _nearest_theirs(team, _centre(g), home, ANSWER_R)
	var tgt: Dictionary = g.target
	if seen != Vector3.INF:
		g.answer_seen = now
		tgt.at = seen
	elif now - float(g.answer_seen) > ANSWER_QUIET:
		if _answer_goes_on(team, g, now, "nothing of theirs left round (%d,%d)" % [
				roundi(home.x), roundi(home.z)]):
			return true
		_end(team, g, "answered: nothing of theirs left round (%d,%d)" % [roundi(home.x), 
			roundi(home.z)])
		return false
	if now - float(g.pt) > ANSWER_LIFE:
		if _answer_goes_on(team, g, now, "%ds up" % int(ANSWER_LIFE)):
			return true
		_end(team, g, "answered for %ds" % int(ANSWER_LIFE))
		return false
	var at: Vector3 = tgt.at



	if seen != Vector3.INF:
		var def: Dictionary = cmd.brain.defence(team, at, 70.0, 0.25)
		if RtsEstimator.ratio(RtsEstimator.mix_of(present, g.hulls), def.mix, def.fort, 
				def.unc) < 0.8:
			_end(team, g, "answered: more of theirs round (%d,%d) than it can take" % [
				roundi(at.x), roundi(at.z)])
			return false
	for sq in present:
		cmd._assign(sq, {"at": at, "task": RtsCommander.Task.RAID, "score": 99.0, "ref": null})
	_hulls_attack(p, g, at, false)
	return true









func _answer_goes_on(team: int, g: Dictionary, now: float, why: String) -> bool:
	if not answer_goes_on or _strength(g) < int(round(float(g.peak) * EXPLOIT_AT)):
		return false
	var nt: = _next_target(team, _centre(g))
	if nt.is_empty():
		return false
	g.erase("answer")
	g.erase("answer_at")
	g.erase("answer_seen")
	if int(g.plan) == Plan.PROBE:
		g.plan = Plan.RAID
	_go_on(g, nt, now)
	if cmd.brain != null:
		cmd.brain._stat(team, "answer_on")
	_event(team, "F%d %s answered (%s) -- goes on to %s, %d of %d strong" % [int(g.id), 
		PLAN_NAME[int(g.plan)], why, _tname(nt), _strength(g), int(g.peak)])
	return true




func _downgrade(g: Dictionary) -> String:
	var need: Dictionary = g.need
	var missing: PackedStringArray = []
	for k in need.keys():
		if k != "sec":
			missing.append(String(k))
			need.erase(k)
	if int(g.plan) == Plan.ARMOUR or int(g.plan) == Plan.AIRBORNE:
		g.plan = Plan.ASSAULT
	return "/".join(missing) if not missing.is_empty() else "last men"


func _launch(team: int, p: CommanderPersonality, g: Dictionary, why: String) -> void :
	var tgt: Dictionary = g.target
	var at: Vector3 = tgt.at
	var from: = _centre(g)
	g.from = from
	var back: = _back(g)
	var dist: = from.distance_to(at)
	var plan: = int(g.plan)
	g.ld = _free(at + back * LD_DIST) if dist > LD_DIST + 40.0 else Vector3.INF


	if cmd.brain != null and g.ld != Vector3.INF:
		g.ld = _ld_point(team, from, at, back)
		g.ld = FLANK.ld(self, team, p, g, from, at, back, g.ld)



	if g.has("answer") or bool(tgt.get("silo", false)):
		g.ld = Vector3.INF

	elif cmd.brain != null and (plan == Plan.ASSAULT or plan == Plan.ARMOUR
			or plan == Plan.COMBINED)\
			and not bool(g.get("close", false))\
			and _feint_rng(team).randf() < RtsSettings.i().ai_feint:

		_feint_due[_k(team)] = tgt
	g.peak = _strength(g)
	g.move_due = _sim() + _march_time(dist)
	g.hp_t = _sim()
	var hist: Array = _history.get(_k(team), [])
	hist.append(plan)
	while hist.size() > 4:
		hist.pop_front()
	_history[_k(team)] = hist
	var lt: Dictionary = _launched.get(_k(team), {})
	lt[PLAN_NAME[plan]] = int(lt.get(PLAN_NAME[plan], 0)) + 1
	_launched[_k(team)] = lt


	var marching: bool = g.ld != Vector3.INF and plan != Plan.RAID and plan != Plan.PROBE\
	and not (String(tgt.kind) == "struct" and _defence(team, at) < WEAK_THREAT
		and ( not far_march_on or dist <= STRAIGHT_IN_MAX))


	if TRENCH_RUSH.mounted_go(self, team, g, _defence(team, at) >= WEAK_THREAT):
		marching = false
		g["mounted"] = true
	_phase(g, Phase.MOVE if marching else Phase.ATTACK)


	if far_march_on:
		var went: = {}
		for sq in g.secs:
			if is_instance_valid(sq):
				went[sq.get_instance_id()] = true
		g["went_with"] = went
	_event(team, "F%d %s goes (%s): %s, %d men -> %s, defence %.0f%s" % [int(g.id), 
		PLAN_NAME[plan], why, _roles(_have(team, g)), _men(g), _tname(tgt), 
		float(tgt.d), ", by the line of departure" if marching else (", mounted in its carriers where it stands"
			if bool(g.get("mounted", false)) else "")])
	if plan == Plan.AIRBORNE:
		_start_air_lift(team, g)





func _ld_point(team: int, from: Vector3, at: Vector3, back: Vector3) -> Vector3:
	var s: = RtsSettings.i()
	var dg: RtsDanger = cmd.brain.danger
	var best: = Vector3.INF
	var opts: Array = []
	for a in [0.0, -0.61, 0.61]:
		var dir: = back.rotated(Vector3.UP, a)
		var ld: = _free(at + dir * LD_DIST)
		var d1: Dictionary = dg.along(team, from, ld)
		var d2: Dictionary = dg.along(team, ld, at)
		var cost: float = s.ai_danger_avoid * (float(d1.sum) + float(d2.sum)) * 0.1\
		+ from.distance_to(ld) / 400.0
		opts.append([ld, cost])
	var tmp: float = maxf(s.ai_route_spread, 0.02)
	var lo: = INF
	for o in opts:
		lo = minf(lo, float(o[1]))
	var total: = 0.0
	var ws: Array = []
	for o in opts:
		var w: = exp( - (float(o[1]) - lo) / tmp)
		ws.append(w)
		total += w
	var r: = _feint_rng(team).randf() * total
	for i in opts.size():
		r -= float(ws[i])
		if r <= 0.0:
			best = opts[i][0]
			break
	return best if best != Vector3.INF else opts[0][0]



var _feint_due: = {}
var _feint_r: = {}


func _feint_rng(team: int) -> RandomNumberGenerator:
	var r: RandomNumberGenerator = _feint_r.get(team)
	if r == null:
		r = RandomNumberGenerator.new()
		r.seed = int(game.cfg.map_seed) * 37 + team * 5 + 1
		_feint_r[team] = r
	return r




func _open_feint(team: int, p: CommanderPersonality, groups: Array) -> Dictionary:
	var main: Dictionary = _feint_due[_k(team)]
	_feint_due.erase(_k(team))
	var best: = {}
	var best_d: = INF
	for t: Dictionary in _targets(team, groups):
		var d: float = (t.at as Vector3).distance_to(main.at)
		if d < 80.0:
			continue
		var f: = _from_front(team, t.at)
		if f < best_d:
			best_d = f
			best = t
	if best.is_empty():
		return {}
	var g: = _open(team, p, Plan.PROBE, best, _minutes())
	g["feint"] = true
	_event(team, "F%d PROBE is a feint for the attack on %s" % [int(g.id), _tname(main)])
	return g


func _move(team: int, p: CommanderPersonality, g: Dictionary, present: Array, 
		now: float) -> bool:
	if _broken(p, g):
		_end(team, g, "broken on the approach, %d of %d" % [_strength(g), int(g.peak)])
		return false



	var tk: = String((g.target as Dictionary).kind)
	if tk == "gate" or tk == "sweep" or tk == "heat":
		var others: Array = []
		for o: Dictionary in _groups.get(_k(team), []):
			if int(o.id) != int(g.id):
				others.append(o)
		var found: = _structs(team, others)
		if not found.is_empty():
			var c: = _centre(g)
			var best: Dictionary = found[0]
			for t: Dictionary in found:
				if c.distance_to(t.at) < c.distance_to(best.at):
					best = t
			_go_on(g, best, now)
			_event(team, "F%d %s found %s on the way -- going in" % [int(g.id), 
				PLAN_NAME[int(g.plan)], _tname(best)])
			return true


		if tk != "heat":
			var bt: = _blind_target(team)
			if String(bt.kind) == "heat":
				_go_on(g, bt, now)
				_event(team, "F%d %s turns for %s" % [int(g.id), PLAN_NAME[int(g.plan)], 
					_tname(bt)])
				return true
	var ld: Vector3 = g.ld
	var back: = _back(g)
	var perp: = Vector3( - back.z, 0.0, back.x)
	var lifted = g.get("lift_sq")
	var n: = present.size()
	var there: = 0
	var counted: = 0
	for i in n:
		var sq = present[i]
		if sq == lifted and cmd.air != null and cmd.air.lifting(sq):
			continue
		var post: = _post_line(g, sq, "ld", ld, perp, i, n, 20.0)
		cmd._assign(sq, {"at": post, "task": RtsCommander.Task.APPROACH, "score": 2.0, 
			"ref": null})


		if g.has("went_with") and not (g.went_with as Dictionary).has(sq.get_instance_id())\
		and (sq.centre() as Vector3).distance_to(post) > LATE_COUNT_R:
			continue
		counted += 1
		if (sq.centre() as Vector3).distance_to(post) < LD_REACHED or sq.in_contact():
			there += 1


	var j: = 0
	var roles: Dictionary = g.get("roles", {})
	var col: = _column(g, ld)
	for v in g.hulls:
		var r: = String(roles.get((v as Vehicle).get_instance_id(), "armour"))
		var off: float = (float(j) - float((g.hulls as Array).size() - 1) * 0.5) * 16.0
		var post: Vector3 = ld + perp * off + back * (14.0 if r == "carrier" else 0.0)

		var vid: int = (v as Vehicle).get_instance_id()
		var k: = "ld@%d,%d" % [roundi(ld.x), roundi(ld.z)]
		var have: Dictionary = (g.posts as Dictionary).get(vid, {})
		if String(have.get("k", "")) != k:
			have = {"k": k, "at": _free_vehicle(post)}
			(g.posts as Dictionary)[vid] = have
		if col.is_empty() or col.has(vid):
			_drive(v, have.at)
		j += 1
	if int(g.plan) == Plan.AIRBORNE and g.get("lift_sq") == null:
		_start_air_lift(team, g)
	if counted == 0 or float(there) / float(counted) >= LD_SHARE or now > float(g.move_due):


		if EXP_V2.barrage_holds(cmd, team, g, now):
			return true
		_phase(g, Phase.ATTACK)
	return true









const COLUMN_GAP: = 28.0


func _column(g: Dictionary, ld: Vector3) -> Dictionary:
	if cmd.brain == null:
		return {}
	var hs: Array = []
	for v in g.hulls:
		if is_instance_valid(v) and not (v as Vehicle).dead:
			hs.append(v)
	if hs.size() < 2:
		return {}
	hs.sort_custom( func(a, b) -> bool:
		return (a as Node3D).global_position.distance_to(ld)\
		< (b as Node3D).global_position.distance_to(ld))
	var go: Dictionary = g.get("column", {})
	var prev: Node3D = null
	for v in hs:
		var vid: int = (v as Vehicle).get_instance_id()
		if prev == null:
			go[vid] = true
		elif not go.has(vid):

			if go.has(prev.get_instance_id())\
			and prev.global_position.distance_to((v as Node3D).global_position) >= COLUMN_GAP:
				go[vid] = true
			else:
				break
		prev = v
	g["column"] = go
	return go







func _gathered(g: Dictionary, at: Vector3) -> float:



	if cmd != null and cmd.brain != null:
		var tot: = 0.0
		var here: = 0.0
		for sq in g.secs:

			if not is_instance_valid(sq):
				continue
			var m: = float((sq.alive() as Array).size())
			tot += m




			if gather_fix:
				here += _men_here(sq, at, g.get("dig_at", Vector3.INF))
			elif (sq.centre() as Vector3).distance_to(at) < GATHER_R:
				here += m
		for v in g.hulls:
			if not is_instance_valid(v):
				continue
			tot += float(HULL_MEN)
			if (v as Node3D).global_position.distance_to(at) < GATHER_R * 1.5:
				here += float(HULL_MEN)
		return here / tot if tot > 0.0 else 0.0
	var n: = 0
	var near: = 0
	for sq in g.secs:
		if not is_instance_valid(sq):
			continue
		n += 1
		if (sq.centre() as Vector3).distance_to(at) < GATHER_R:
			near += 1
	return float(near) / float(n) if n > 0 else 0.0






func _men_here(sq, at: Vector3, alt: = Vector3.INF) -> float:
	var walkers: = 0
	var walkers_here: = 0
	var stay: = 0
	for m in sq.alive():
		if _stays_behind(m):
			stay += 1
			continue
		walkers += 1
		var pos: Vector3 = m.body.global_position

		if pos.distance_to(at) < GATHER_R or (alt != Vector3.INF and pos.distance_to(alt) < GATHER_R):
			walkers_here += 1
	if stay == 0:
		return float(walkers_here)
	var c: Vector3 = sq.centre()
	var with_them: bool = (walkers > 0 and walkers_here * 2 >= walkers)\
	or c.distance_to(at) < GATHER_R or (alt != Vector3.INF and c.distance_to(alt) < GATHER_R)
	return float(walkers_here + (stay if with_them else 0))




func _sec_here(sq, at: Vector3, alt: = Vector3.INF) -> bool:
	if not gather_fix:
		return (sq.centre() as Vector3).distance_to(at) < GATHER_R
	var n: int = (sq.alive() as Array).size()
	return n > 0 and _men_here(sq, at, alt) * 2.0 >= float(n)


static func _stays_behind(m) -> bool:
	if m == null or m.body == null:
		return false
	if m.body.on_gun != null:
		return true
	var k: int = m.body.cls.kind
	return k == SoldierClass.Kind.MORTAR or k == SoldierClass.Kind.MORTAR_AMMO\
	or k == SoldierClass.Kind.DRONE or k == SoldierClass.Kind.ATGM\
	or k == SoldierClass.Kind.ATGM_AMMO or SoldierClass.is_recon(k)


func _centre(g: Dictionary) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for sq in g.secs:
		c += sq.centre() as Vector3
		n += 1
	return c / float(n) if n > 0 else (g.assembly as Vector3)



func _back(g: Dictionary) -> Vector3:
	var at: Vector3 = (g.target as Dictionary).at
	var b: Vector3 = (g.from as Vector3) - at
	b.y = 0.0
	return b.normalized() if b.length_squared() > 1.0 else Vector3.FORWARD


func _broken(p: CommanderPersonality, g: Dictionary) -> bool:


	if cmd.brain != null:
		var why: String = cmd.brain.abort(int(g.team), g)
		if why == "":
			return false
		g["abort"] = why
		if not (g.secs as Array).is_empty():
			cmd.brain.bark(int(g.team), g.secs[0], &"cmd_abort")
		return true
	return int(g.peak) > 0 and _strength(g) < int(round(float(g.peak) * p.wave_break))


func _end(team: int, g: Dictionary, why: String) -> void :
	TRENCH_RUSH.ended(g)
	if g.has("abort"):
		why += " (%s)" % String(g.abort)

	if int(g.plan) == Plan.PROBE:
		_blind_turn[team] = int(_blind_turn.get(team, 0)) + 1


	if cmd.brain != null:
		cmd.brain.group_ended(team, g, why)
	_event(team, "F%d %s ends: %s" % [int(g.id), PLAN_NAME[int(g.plan)], why])
	var key: = why.get_slice(":", 0).get_slice(",", 0)
	_ended[key] = int(_ended.get(key, 0)) + 1





func _post_ring(g: Dictionary, sq, key: String, at: Vector3, i: int, n: int, 
		r: float) -> Vector3:
	var posts: Dictionary = g.posts
	var sid: int = sq.get_instance_id()
	var k: = "%s@%d,%d" % [key, roundi(at.x), roundi(at.z)]
	var have: Dictionary = posts.get(sid, {})
	if String(have.get("k", "")) == k:
		return have.at
	var a: = TAU * float(i) / float(maxi(n, 1))
	var pt: = _free(at + Vector3(cos(a), 0.0, sin(a)) * (r + 5.0 * float(i % 3)))
	posts[sid] = {"k": k, "at": pt}
	return pt



func _post_line(g: Dictionary, sq, key: String, at: Vector3, perp: Vector3, i: int, 
		n: int, gap: float) -> Vector3:
	var posts: Dictionary = g.posts
	var sid: int = sq.get_instance_id()
	var k: = "%s@%d,%d" % [key, roundi(at.x), roundi(at.z)]
	var have: Dictionary = posts.get(sid, {})
	if String(have.get("k", "")) == k:
		return have.at
	var pt: = _free(at + perp * (float(i) - float(n - 1) * 0.5) * gap)
	posts[sid] = {"k": k, "at": pt}
	return pt


func _hull_ring(g: Dictionary, v, key: String, at: Vector3, i: int, r: float) -> Vector3:
	var posts: Dictionary = g.posts
	var vid: int = (v as Vehicle).get_instance_id()
	var k: = "%s@%d,%d" % [key, roundi(at.x), roundi(at.z)]
	var have: Dictionary = posts.get(vid, {})
	if String(have.get("k", "")) == k:
		return have.at
	var a: = float(i) * 2.4 + 0.6
	var pt: = _free_vehicle(at + Vector3(cos(a), 0.0, sin(a)) * r)
	posts[vid] = {"k": k, "at": pt}
	return pt


func _attack(team: int, p: CommanderPersonality, g: Dictionary, present: Array, 
		now: float) -> bool:
	var tgt: Dictionary = g.target

	if g.has("answer"):
		return _answer(team, p, g, present, now)


	if int(g.plan) == Plan.PROBE and (String(tgt.kind) == "struct" or _is_ground(tgt)):
		return _observe(team, p, g, present, now)
	if _is_ground(tgt):
		return _take_ground(team, p, g, present, now)
	if String(tgt.kind) != "struct":
		return _look(team, p, g, present, now)
	if _broken(p, g):
		_end(team, g, "broken, %d of %d" % [_strength(g), int(g.peak)])
		return false


	g.peak = maxi(int(g.peak), _strength(g))
	var at: Vector3 = tgt.at
	_track_progress(g, tgt, now)

	if TRENCH_RUSH.driving(g):
		g.hp_t = now
	if now - float(g.hp_t) > ATTACK_STALL:
		_end(team, g, "stalled: nothing off %s in %ds" % [_tname(tgt), int(ATTACK_STALL)])
		return false
	var dfc: = _defence(team, at)
	var weak: bool = dfc < WEAK_THREAT

	if base_weak_gap_on and g.has("weak") and bool(g.hhour):
		weak = dfc < (WEAK_THREAT * 2.0 if bool(g.weak) else WEAK_THREAT * 0.5)
	g.weak = weak
	if not bool(g.hhour):
		g.hhour = true
		_event(team, "F%d %s: H-hour on %s, %s" % [int(g.id), PLAN_NAME[int(g.plan)], 
			_tname(tgt), "nobody home -- taking it" if weak
			else "defended -- firebase, flank, assault"])
		if not weak and cmd.air != null:
			cmd.air.request_run(team, at)
	var obj: = {"at": at, "kind": "struct", "ref": tgt.ref, "id": int(tgt.id)}
	var pool: Array = []
	var dropped: Array = []
	var lifted = g.get("lift_sq")
	for sq in present:
		if cmd.air != null and cmd.air.lifting(sq):
			continue
		if lifted != null and sq == lifted:
			dropped.append(sq)
			continue
		pool.append(sq)
	if weak:



		var t0: = Time.get_ticks_usec()
		var taker = war._taker(team, obj, pool) if tgt.ref is Fob else null
		var dt0: = Time.get_ticks_usec() - t0
		if dt0 > SLOW_US:
			print("[force] slow: the garrison order into their base took %d ms" % (dt0 / 1000))
		var t1: = Time.get_ticks_usec()
		var n: = pool.size()
		for i in n:
			var sq = pool[i]
			if taker != null and sq == taker:
				continue
			if taker != null:
				cmd._assign(sq, {"at": war._post(team, sq, obj, i, n), 
					"task": RtsCommander.Task.SCOUT, "score": 99.0, "ref": null})
			else:
				cmd._assign(sq, {"at": war._post(team, sq, obj, i, n), 
					"task": RtsCommander.Task.DEMOLISH, "score": 99.0, "ref": tgt.ref})
		var dt1: = Time.get_ticks_usec() - t1
		if dt1 > SLOW_US:
			print("[force] slow: the screen's posts round it took %d ms" % (dt1 / 1000))
	else:
		pool = TRENCH_RUSH.riders_out(self, team, p, g, pool, tgt, now)

		var into = _into_base(team, pool, tgt)
		if into != null:
			pool = pool.filter( func(s) -> bool: return s != into)
		_assault(team, p, g, pool, tgt)

	for sq in dropped:
		cmd._assign(sq, {"at": at, "task": RtsCommander.Task.RAID, "score": 99.0, 
			"ref": tgt.ref})
	_hulls_attack(p, g, at, weak)
	if not weak:
		_carry(g, pool, at)
		_support(team, g, at)
	return true







func _take_ground(team: int, p: CommanderPersonality, g: Dictionary, present: Array, 
		now: float) -> bool:
	if _broken(p, g):
		_end(team, g, "broken, %d of %d" % [_strength(g), int(g.peak)])
		return false
	g.peak = maxi(int(g.peak), _strength(g))
	var tgt: Dictionary = g.target
	var at: Vector3 = tgt.at
	var d: = _defence(team, at)
	_track_ground(team, g, tgt, d, now)

	if TRENCH_RUSH.driving(g):
		g.hp_t = now
	var stall: float = GROUND_STALL if ground_stall_on else ATTACK_STALL
	if now - float(g.hp_t) > stall:
		if cmd.brain != null:
			cmd.brain._stat(team, "ground_stall")
		_end(team, g, "stalled: nothing off %s in %ds" % [_tname(tgt), int(stall)])
		return false



	var weak: bool = d < (WEAK_THREAT * 2.0 if bool(g.get("weak", false))
		else WEAK_THREAT * 0.5)
	g.weak = weak
	if not bool(g.hhour):
		g.hhour = true
		_event(team, "F%d %s: H-hour on %s, %s" % [int(g.id), PLAN_NAME[int(g.plan)], 
			_tname(tgt), "nobody on it -- onto the flag" if weak
			else "held -- firebase, flank, assault"])
		if not weak and cmd.air != null:
			cmd.air.request_run(team, at)
	var pool: Array = []
	for sq in present:
		if cmd.air != null and cmd.air.lifting(sq):
			continue
		pool.append(sq)
	if weak:
		var obj: = {"at": at, "kind": "hold", "ref": null, "id": 0}
		var n: = pool.size()
		for i in n:
			var sq = pool[i]
			if i == 0:


				if not ((sq.cmd == Squad.Cmd.MOVE or sq.cmd == Squad.Cmd.HOLD)
						and (sq.cmd_at as Vector3).distance_to(at) < 1.0):
					cmd._assign(sq, {"at": at, "task": RtsCommander.Task.CAPTURE, 
						"score": 99.0, "ref": null})
			else:
				cmd._assign(sq, {"at": war._post(team, sq, obj, i, n), 
					"task": RtsCommander.Task.SCOUT, "score": 99.0, "ref": null})
	else:
		pool = TRENCH_RUSH.riders_out(self, team, p, g, pool, tgt, now)
		_assault(team, p, g, pool, tgt)
	_hulls_attack(p, g, at, weak)
	if not weak:
		_carry(g, pool, at)
		_support(team, g, at)
	return true




func _track_ground(team: int, g: Dictionary, tgt: Dictionary, d: float, now: float) -> void :
	var o = _ground_obj(tgt)
	if o == null:
		return
	var mark: float = d * 10.0
	if int(o.capture_team) == team:
		mark -= float(o.capture_t) * 5.0





	if ground_stall_on and cmd.brain != null and float(g.hp_mark) >= 0.0\
	and mark < float(g.hp_mark) - 1.0 and int(o.capture_team) != team\
	and cmd.brain.intel.staleness(team, tgt.at) > FLAG_FRESH:
		return
	if float(g.hp_mark) < 0.0 or mark < float(g.hp_mark) - 1.0:
		g.hp_mark = mark
		g.hp_t = now







func _assault(team: int, p: CommanderPersonality, g: Dictionary, pool: Array, 
		tgt: Dictionary) -> void :
	if RUSH_SMOKE.step(self, team, p, g, tgt, pool, _sim()):
		return
	var at: Vector3 = tgt.at
	var job: = {"at": at, "task": RtsCommander.Task.RAID, "score": 99.0, "ref": tgt.ref}
	var back: = _back(g)
	var perp: = Vector3( - back.z, 0.0, back.x)








	var closing: bool = bool(g.get("close", false))
	if closing:
		var up: Array = []
		var ld: = _free(at + back * LD_DIST)
		var n0: = pool.size()
		for i in n0:
			var sq = pool[i]
			if not sq.in_contact() and (sq.centre() as Vector3).distance_to(at) > CLOSE_WALK_UP:
				cmd._assign(sq, {"at": _post_line(g, sq, "up", ld, perp, i, n0, 18.0), 
					"task": RtsCommander.Task.APPROACH, "score": 99.0, "ref": null})
			else:
				up.append(sq)
		pool = up
		if pool.is_empty():
			return
	var left: Array = pool.duplicate()
	if left.size() >= 2:
		cmd._deliberate_attack(team, p, [job], left, g.from)
	var took: = pool.size() - left.size()
	var fire_at: Vector3 = at + back * RtsCommander.FIREBASE_STANDOFF
	var k: = 0
	for sq in left:
		var firing: bool = took > 0 or (k == 0 and left.size() >= 2)
		if closing:
			firing = k == 0 and left.size() >= 3
		if firing:
			var off: Vector3 = perp * (16.0 * (floorf(float(k) * 0.5) + 1.0))\
			* (1.0 if k % 2 == 0 else -1.0)
			cmd._assign(sq, {"at": _free(fire_at + off), "task": RtsCommander.Task.FIREBASE, 
				"score": 99.0, "ref": tgt.ref})
		else:
			cmd._assign(sq, job)
		k += 1





func _hulls_attack(p: CommanderPersonality, g: Dictionary, at: Vector3, weak: bool) -> void :
	var back: = _back(g)
	var perp: = Vector3( - back.z, 0.0, back.x)
	var roles: Dictionary = g.get("roles", {})
	var hulls: Array = g.hulls
	var n: = hulls.size()
	var i: = 0
	var tech: = 0


	RTS_HULL_WALK.attack_pass(self, g, at, weak)
	for v in hulls:
		var hv: Vehicle = v
		i += 1
		if cmd.armour.busy(hv):
			continue

		if TRENCH_RUSH.drives(g, hv):
			continue
		if RTS_HULL_WALK.driven(self, g, hv):
			continue
		var r: = String(roles.get(hv.get_instance_id(), "armour"))
		var post: = Vector3.ZERO

		var stand_back: bool = TRENCH_RUSH.foundation_on and hv.is_transport() and not hv.is_ifv()\
		and hv.bay != null and hv.bay.aboard() == 0
		if stand_back:
			post = at + back * CARRIER_BACK + perp * (float(i) - float(n + 1) * 0.5) * 12.0
		elif weak:
			var a: = atan2(back.z, back.x) + (float(i) - float(n + 1) * 0.5) * 0.7
			post = at + Vector3(cos(a), 0.0, sin(a)) * OVERWATCH
		elif r == "tech":
			var s: = 1.0 if tech % 2 == 0 else -1.0
			tech += 1
			post = at + perp * TECH_FLANK * s + back * 18.0
		else:
			post = at + back * TANK_POST * p.armour_post\
			+ perp * (float(i) - float(n + 1) * 0.5) * 14.0

		var k: = "atk%s@%d,%d" % ["w" if weak else "", roundi(at.x), roundi(at.z)]
		var have: Dictionary = (g.posts as Dictionary).get(hv.get_instance_id(), {})
		if String(have.get("k", "")) != k:
			have = {"k": k, "at": _free_vehicle(post)}
			(g.posts as Dictionary)[hv.get_instance_id()] = have
		_drive(hv, have.at)




func _carry(g: Dictionary, pool: Array, at: Vector3) -> void :
	if TRENCH_RUSH.running(g):
		return

	if TRENCH_RUSH.holding_carriers(g, at):
		return
	var carried: Dictionary = g.carried
	var roles: Dictionary = g.get("roles", {})
	for v in g.hulls:
		var hv: Vehicle = v
		var id: = hv.get_instance_id()

		if (String(roles.get(id, "")) != "carrier" and not hv.is_mrap()) or carried.has(id)\
		or not hv.is_transport():
			continue
		var best = null
		var best_d: = RtsArmour.LIFT_MIN
		for sq in pool:
			if sq.in_contact() or sq.cmd == Squad.Cmd.SUPPRESS\
			or carried.values().has(sq.get_instance_id()):
				continue
			var d: float = (sq.centre() as Vector3).distance_to(at)
			if d > best_d and (sq.centre() as Vector3).distance_to(hv.global_position) < d:
				best_d = d
				best = sq
		if best != null and cmd.armour.carry(hv, best, at):
			carried[id] = best.get_instance_id()
	g.carried = carried





func _support(team: int, g: Dictionary, at: Vector3) -> void :
	var aim: = _aim_near(team, at)
	for sq in g.secs:
		for m in sq.alive():
			var body: Soldier = m.body
			if body.cls.kind == SoldierClass.Kind.MORTAR and body.mortar_team != null:
				var mt = body.mortar_team
				if mt.ready_to_fire() and not mt.busy() and String(mt.refusal(at)) == ""\
				and not RUSH_SMOKE.keeps_rounds(g, mt)\
				and not Surrender.holds_fire(game, team, at, MortarTeam.SHEAF_MIN + MortarBomb.BLAST):
					if mt.fire_mission(at):
						g.fired = int(g.get("fired", 0)) + 1
			elif body.cls.kind == SoldierClass.Kind.DRONE and body.drone_op != null\
			and aim != Vector3.INF:
				var op = body.drone_op
				if op.ready_to_launch() and not op.busy()\
				and not Surrender.holds_fire(game, team, aim, 26.0 + FPVDrone.BLAST)\
				and op.launch_at(aim, 26.0, true):
					g.drones = int(g.get("drones", 0)) + 1




func _aim_near(team: int, at: Vector3) -> Vector3:
	var pic: RtsPicture = cmd._pic(team)
	for h in pic.hull_list():
		var hd: Dictionary = h
		if (hd.at as Vector3).distance_to(at) < 80.0:
			return hd.at
	var best: = Vector3.INF
	var best_d: = 60.0
	for c in pic.contact_list():
		var cp: Vector3 = c.pos
		var d: = cp.distance_to(at)
		if d < best_d:
			best_d = d
			best = cp
	return best






func _start_air_lift(team: int, g: Dictionary) -> void :
	var h = g.get("hind")
	if h == null or cmd.air == null or g.get("lift_sq") != null:
		return
	var at: Vector3 = (g.target as Dictionary).at
	var drop: = _drop_point(team, at)
	if drop == Vector3.INF:
		return
	var best = null
	var best_n: = RtsOps.AIR_MIN_MEN - 1
	for sq in g.secs:
		var n: int = (sq.alive() as Array).size()
		if sq.in_contact() or n <= best_n:
			continue
		best_n = n
		best = sq
	if best != null and cmd.air.start_lift(team, h, best, at, drop):
		g.lift_sq = best
		_event(team, "F%d AIRBORNE: the Hind lifts a section of %d to drop behind %s" % [
			int(g.id), best_n, _tname(g.target)])



func _track_progress(g: Dictionary, tgt: Dictionary, now: float) -> void :
	var r = tgt.get("ref")
	if r == null or not is_instance_valid(r):
		return
	var mark: float = float(r.hp)
	if r is Fob:
		mark -= float((r as Fob).capture_t) * 20.0
	if float(g.hp_mark) < 0.0 or mark < float(g.hp_mark) - 1.0:
		g.hp_mark = mark
		g.hp_t = now




func _drive(v, at: Vector3) -> void :
	var hv: Vehicle = v
	if hv == null or not is_instance_valid(hv) or at == Vector3.INF:
		return
	if hv.pit != null:
		hv.leave_pit(at)
	elif hv.global_position.distance_to(at) > 6.0\
	and (hv.dest == Vector3.INF or (hv.dest as Vector3).distance_to(at) > 4.0):



		hv.order_to(at)
	cmd.armour.note_order(hv)




func _hold(team: int, p: CommanderPersonality, g: Dictionary, present: Array, 
		now: float) -> bool:
	var at: Vector3 = (g.target as Dictionary).at
	var obj: = {"at": at, "kind": "hold", "ref": null, "id": 0}
	var n: = present.size()
	for i in n:
		cmd._assign(present[i], {"at": war._post(team, present[i], obj, i, n), 
			"task": RtsCommander.Task.SCOUT, "score": 2.0, "ref": null})
	var j: = 0
	for v in g.hulls:
		_drive(v, _hull_ring(g, v, "hold", at, j, OVERWATCH))
		j += 1
	if now - float(g.pt) < HOLD_TIME:
		return true
	if _strength(g) >= int(round(float(g.peak) * EXPLOIT_AT)):
		var nt: = _next_target(team, at)


		if bool(g.get("close", false)) and cmd.brain != null and cmd.brain.closer != null:
			var cn: Dictionary = cmd.brain.closer.next(team, self, g)
			if not cn.is_empty():
				nt = cn
		if not nt.is_empty():
			_go_on(g, nt, now)
			_event(team, "F%d %s goes on to %s, %d of %d strong" % [int(g.id), 
				PLAN_NAME[int(g.plan)], _tname(nt), _strength(g), int(g.peak)])
			return true
	_end(team, g, "took %d, home at %d of %d" % [int(g.taken), _strength(g), int(g.peak)])
	return false



func _go_on(g: Dictionary, nt: Dictionary, now: float) -> void :
	g.target = nt
	g.hhour = false
	g.hp_mark = -1.0
	g.hp_t = now
	g.carried = {}
	g.from = _centre(g)
	var at: Vector3 = nt.at
	var dist: float = (g.from as Vector3).distance_to(at)
	g.ld = _free(at + _back(g) * LD_DIST) if dist > LD_DIST + 40.0 else Vector3.INF
	g.move_due = now + _march_time(dist)
	_phase(g, Phase.MOVE if g.ld != Vector3.INF else Phase.ATTACK)




func _next_target(team: int, near: Vector3) -> Dictionary:
	var best: = {}
	var best_d: = EXPLOIT_R
	for t: Dictionary in _targets(team, _groups.get(_k(team), [])):
		var d: float = near.distance_to(t.at)
		if d < best_d:
			best_d = d
			best = t
	return best




var _probe_cool: = {}
const PROBE_COOL: = 90.0



static func _probe_cool_s() -> float:
	return RtsSettings.i().ai_rescout if RtsBrain.on else PROBE_COOL






const OBSERVE_STANDOFF: = 45.0
const OBSERVE_MAX: = 150.0


func _observe(team: int, p: CommanderPersonality, g: Dictionary, present: Array, 
		now: float) -> bool:
	var tgt: Dictionary = g.target
	if _broken(p, g):
		_probe_cool[_k(team)] = now + _probe_cool_s()
		_end(team, g, "broken looking, %d of %d" % [_strength(g), int(g.peak)])
		return false
	var at: Vector3 = tgt.at
	var post: = _free(at + _back(g) * OBSERVE_STANDOFF)
	var n: = present.size()
	for i in n:
		cmd._assign(present[i], {"at": _post_ring(g, present[i], "obs", post, i, n, 6.0), 
			"task": RtsCommander.Task.SCOUT, "score": 2.0, "ref": null})
	var seen: bool = cmd._pic(team).known_point(at, 6.0)
	for sq in present:
		if sq.in_contact():
			seen = true
	if seen or now - float(g.pt) > OBSERVE_MAX:
		_probe_cool[_k(team)] = now + _probe_cool_s()
		_end(team, g, ("looked at %s" if seen else "looked: never got near %s") % _tname(tgt))
		return false
	return true








func _look(team: int, p: CommanderPersonality, g: Dictionary, present: Array, 
		now: float) -> bool:
	if _broken(p, g):
		_probe_cool[_k(team)] = now + _probe_cool_s()
		_end(team, g, "broken looking, %d of %d" % [_strength(g), int(g.peak)])
		return false
	if int(g.plan) == Plan.PROBE:
		for sq in present:
			if sq.in_contact():
				_probe_cool[_k(team)] = now + _probe_cool_s()
				_end(team, g, "met them -- back with what it saw")
				return false
	var others: Array = []
	for o: Dictionary in _groups.get(_k(team), []):
		if int(o.id) != int(g.id):
			others.append(o)
	var found: = _structs(team, others)



	if int(g.plan) != Plan.PROBE and found.is_empty()\
	and now - float(g.pt) > LOOK_LIFE:
		var fighting: = false
		for sq in present:
			if sq.in_contact():
				fighting = true
				break
		if not fighting:
			_end(team, g, "found nobody in %ds -- back to the army" % int(LOOK_LIFE))
			return false
	if not found.is_empty():
		if int(g.plan) == Plan.PROBE:
			_end(team, g, "found them")
			return false
		var c: = _centre(g)
		var best: Dictionary = found[0]
		for t: Dictionary in found:
			if c.distance_to(t.at) < c.distance_to(best.at):
				best = t
		_go_on(g, best, now)
		_event(team, "F%d %s found %s -- going in" % [int(g.id), PLAN_NAME[int(g.plan)], 
			_tname(best)])
		return true
	var tgt: Dictionary = g.target
	var at: Vector3 = tgt.at


	if String(tgt.kind) != "heat" and String(tgt.kind) != "guns":
		var bt: = _blind_target(team)
		if String(bt.kind) == "heat":
			_go_on(g, bt, now)
			_event(team, "F%d %s turns for %s" % [int(g.id), PLAN_NAME[int(g.plan)], 
				_tname(bt)])
			return true
	if String(tgt.kind) != "guns" and _centre(g).distance_to(at) < RtsWar.ARRIVED:
		_arrived_blind(team, tgt)
		if int(_sweep.get(team, 0)) > RtsWar.SWEEP_N + 1:
			_end(team, g, "swept their ground and found nothing")
			return false
		tgt = _blind_target(team)
		g.target = tgt
		g.posts = {}
		at = tgt.at
	var obj: = {"at": at, "kind": String(tgt.kind), "ref": null, "id": 0}
	var n: = present.size()
	for i in n:
		cmd._assign(present[i], {"at": war._post(team, present[i], obj, i, n), 
			"task": RtsCommander.Task.SCOUT, "score": 2.0, "ref": null})
	var back: = _back(g)
	var lk: = "look@%d,%d" % [roundi(at.x), roundi(at.z)]
	for v in g.hulls:
		var vid: int = (v as Vehicle).get_instance_id()
		var have: Dictionary = (g.posts as Dictionary).get(vid, {})
		if String(have.get("k", "")) != lk:
			have = {"k": lk, "at": _free_vehicle(at + back * 20.0)}
			(g.posts as Dictionary)[vid] = have
		_drive(v, have.at)
	return true







func attack_jobs(team: int) -> Array:
	var out: Array = []
	var gs: Array = (_groups.get(_k(team), []) as Array).duplicate()
	gs.sort_custom( func(a, b): return _strength(a) > _strength(b))
	for g: Dictionary in gs:
		var ph: = int(g.phase)
		if ph != Phase.MOVE and ph != Phase.ATTACK:
			continue
		var t: Dictionary = g.target


		if (String(t.kind) != "struct" and not _is_ground(t)) or bool(g.get("weak", false)):
			continue
		out.append({"at": t.at, "task": RtsCommander.Task.RAID, "score": 99.0, 
			"ref": t.get("ref")})
	return out




func main_target(team: int) -> Dictionary:
	var best: = {}
	var best_s: = -1
	for g: Dictionary in _groups.get(_k(team), []):
		if int(g.phase) == Phase.FORM:
			continue
		var t: Dictionary = g.target
		if String(t.kind) == "struct" and _strength(g) > best_s:
			best_s = _strength(g)
			best = t
	return best




func summary(team: int) -> String:
	var parts: PackedStringArray = []
	for g: Dictionary in _groups.get(_k(team), []):
		var at: Vector3 = (g.target as Dictionary).at
		var hs: int = (g.hulls as Array).size() + (1 if g.get("hind") != null else 0)
		var s: = "F%d:%s/%s %ds/%dm" % [int(g.id), PLAN_NAME[int(g.plan)], 
			PHASE_NAME[int(g.phase)], (g.secs as Array).size(), _men(g)]
		if hs > 0:
			s += " %dh" % hs
		if int(g.phase) == Phase.FORM:



			s += " of %dm w%ds g%d%%" % [int(g.men_want), int(_sim() - float(g.t0)), 
				roundi(_gathered(g, g.assembly) * 100.0)]


			var rj: Dictionary = g.get("rej", {})
			if int(rj.get("small", 0)) + int(rj.get("ammo", 0)) + int(rj.get("contact", 0)) > 0:
				s += " x=%d/%d/%d" % [int(rj.small), int(rj.ammo), int(rj.contact)]
		elif _is_ground(g.target):


			var o = _ground_obj(g.target)
			if o != null:
				s += " flag=%d/%d clk=%d:%.0f%s" % [int(o.present.get(team, 0)), 
					int(o.present.get(1 - team, 0)), int(o.capture_team), float(o.capture_t), 
					"w" if bool(g.get("weak", false)) else ""]
		s += "->(%d,%d)" % [roundi(at.x), roundi(at.z)]
		parts.append(s)
	var l: PackedStringArray = []
	var lt: Dictionary = _launched.get(_k(team), {})
	for k in lt:
		l.append("%s=%d" % [String(k).to_lower(), int(lt[k])])
	if int(dig_waits.get(team, 0)) > 0:
		l.append("dig_wait=%d" % int(dig_waits[team]))
	if int(remusters.get(team, 0)) > 0:
		l.append("remuster=%d" % int(remusters[team]))
	return "force[%s | out %s us=%d/%d]" % [" ".join(parts) if not parts.is_empty() else "-", 
		",".join(l) if not l.is_empty() else "-", int(_us.get(_k(team), 0)), 
		int(_us_max.get(_k(team), 0))]
