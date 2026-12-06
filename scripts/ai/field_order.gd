class_name FieldOrder
extends RefCounted






















































enum Kind{ATTACK, SECURE}
enum Phase{ADVANCE, TAKE, CLEAR, HOLD, DONE}
enum Goal{GROUND, FOB, POINT, HOUSE, TRENCH}
const KIND_NAME: = ["ATTACK MOVE", "SECURE AREA"]
const PHASE_NAME: = ["ADVANCE", "TAKE", "CLEAR", "HOLD", "DONE"]
const GOAL_NAME: = ["GROUND", "BASE", "POINT", "HOUSE", "TRENCH"]


const CLEAR_R: = 22.0

const CLEAR_HOLD: = 5.0
const CLEAR_ON: = 10.0

const TRENCH_CLEAR_R: = 16.0


const HOUSE_HOLD: = 5.0
const HOUSE_CLEAR_R: = 15.0




const TAKE_STALL: = 35.0
const TAKE_FORCE: = 20.0


const TAKE_CALM: = 5.0




const FIGHT_STALL: = 45.0
const FIGHT_PROGRESS: = 10.0
const FIGHT_NEAR: = 40.0


const WARY_R: = 55.0


const TAKE_CLOSE: = 14.0






const SECURE_MIN_R: = 8.0
const SECURE_MAX_R: = 50.0
const SECURE_BASE_R: = 14.0
const SECURE_PER_MAN: = 3.0

const SWEEP_SEEN_R: = 12.0


const SWEEP_MAX: = 6
const SWEEP_RING: = 0.55
const SWEEP_GROUND_R: = 16.0


const BREAK_IN: = 1.5
const QUIET: = 4.0


const WATCH_R: = 22.0
const PATROL_EVERY: = 40.0
const PATROL_LOOK: = 5.0
const PATROL_MAX: = 45.0


static var live: Array = []

static var given: = 0
static var taken: = 0
static var released: = 0
static var parties_made: = 0
static var patrols: = 0



static var _pool: = {}

var kind: int = Kind.ATTACK
var team: = 0
var game: Node = null

var at: = Vector3.INF

var radius: = 0.0
var goal: int = Goal.GROUND

var target = null

var squad: Squad = null
var party: = false

var came_from: = {}

var solos: Array = []

var _serial: = {}
var phase: int = Phase.ADVANCE
var since: = 0.0
var _phase_t: = 0.0
var _quiet_t: = -1.0
var _inside_t: = -1.0

var _fight_t: = -1.0
var _fight_d: = INF
var _push: = false


var _fighting: = false
var _fight_since: = -1.0
var _force_until: = -1.0
var _calm_since: = -1.0

var sweep: Array = []
var plan: Array = []
var structure = null


var named = null



var ambush: = false
var _patrol_t: = 0.0
var _patrol: Array = []







static func give_attack(g: Node, tm: int, men: Array, whole: Array, to: Vector3, thing = null) -> Array:
	return _give(g, tm, men, whole, to, Kind.ATTACK, 0.0, thing, false)




static func give_secure(g: Node, tm: int, men: Array, whole: Array, c: Vector3, r: float, 
		thing = null, lay: = false) -> Array:
	return _give(g, tm, men, whole, c, Kind.SECURE, r, thing, lay)


static func _give(g: Node, tm: int, men: Array, whole: Array, to: Vector3, k: int, 
		r: float, thing, lay: bool) -> Array:
	var out: Array = []
	if g == null or to == Vector3.INF or men.is_empty():
		return out
	var live_men: Array = []
	for m in men:
		if _usable(m, tm):
			live_men.append(m)
	if live_men.is_empty():
		return out

	for m in live_men:
		if m.field_order != null and is_instance_valid(m.field_order):
			m.field_order.release(m)
	var rest: Array = live_men.duplicate()
	for sq in whole:
		if sq == null or not is_instance_valid(sq) or sq.team != tm:
			continue
		var mine: Array = []
		for m in sq.alive():
			if rest.has(m):
				mine.append(m)
				rest.erase(m)
		if mine.is_empty():
			continue
		var fo = _new(g, tm, k, to, r, thing)
		fo._take_squad(sq)
		out.append(fo)
	if not rest.is_empty():
		var fo = _new(g, tm, k, to, r, thing)


		var loose: Array = []
		for m in rest:
			if m.squad != null and is_instance_valid(m.squad) and m.squad.formed:
				fo._take_solo(m)
			else:
				loose.append(m)
		if not loose.is_empty():
			fo._take_party(loose)
		if fo.squad != null or not fo.solos.is_empty():
			out.append(fo)


	if k == Kind.ATTACK:
		load("res://scripts/ai/infantry_fight.gd").frontage(out.filter( func(fo): return fo.squad != null and fo.solos.is_empty()), to)
	for fo in out:
		fo.ambush = lay
		live.append(fo)
		given += 1
		fo._begin()
	return out






static func _new(g: Node, tm: int, k: int, to: Vector3, r: float, thing) -> RefCounted:
	var fo = load("res://scripts/ai/field_order.gd").new()
	fo.game = g
	fo.team = tm
	fo.kind = k
	fo.since = _now()
	fo._phase_t = fo.since
	fo.at = Vector3(to.x, 0.0, to.z)
	if k == Kind.SECURE:
		fo.radius = clampf(r, SECURE_MIN_R, SECURE_MAX_R)
		fo.structure = thing
		fo.phase = Phase.CLEAR
	else:
		fo.named = thing
	fo._classify()
	return fo


static func _usable(m, tm: int) -> bool:
	return m != null and is_instance_valid(m) and m is SoldierBrain and m.body != null\
	and is_instance_valid(m.body) and not m.body.dead and not m.body.surrendered\
	and m.body.team == tm and not m.net_stub



static func max_radius(n: int) -> float:
	return clampf(SECURE_BASE_R + SECURE_PER_MAN * float(maxi(n, 1)), SECURE_MIN_R, 
		SECURE_MAX_R)






func _classify() -> void :
	goal = Goal.GROUND
	target = null
	if game == null:
		return



	if kind == Kind.ATTACK and named != null and is_instance_valid(named):
		if named is BuildingGen.Building:
			if not named.fallen:
				goal = Goal.HOUSE
				target = named
				at = Vector3(named.centre.x, 0.0, named.centre.z)
				return
		else:
			var arena0 = game.get("arena")
			if arena0 != null:
				for b0 in arena0.buildings:
					if b0 is BuildingGen.Building and not b0.fallen and b0.contains(at, 1.0):
						goal = Goal.HOUSE
						target = b0
						at = Vector3(b0.centre.x, 0.0, b0.centre.z)
						return
			if game.get("trench") != null and game.trench.contains_point(at):
				goal = Goal.TRENCH
			return
	var supply = game.get("supply")
	if kind == Kind.SECURE and structure != null and is_instance_valid(structure):
		if structure is BuildingGen.Building:
			goal = Goal.HOUSE
			target = structure
			var b: BuildingGen.Building = structure
			at = Vector3(b.centre.x, 0.0, b.centre.z)
			radius = maxf(radius, _house_r(b))
		return
	if supply != null:
		var best: Fob = null
		var best_d: = INF
		for f in supply.fobs:
			if not is_instance_valid(f) or not f.built or f.hp <= 0.0:
				continue
			var d: float = Vector2(f.global_position.x - at.x, f.global_position.z - at.z).length()
			if d < Fob.CAPTURE_REACH + 6.0 and d < best_d and (kind == Kind.SECURE or f.team != team):
				best_d = d
				best = f
		if best != null:
			goal = Goal.FOB
			target = best
			if kind == Kind.ATTACK:
				at = Vector3(best.global_position.x, 0.0, best.global_position.z)
			return
		var pts = supply.get("points")
		if pts != null:
			for p in pts.points:

				if kind == Kind.ATTACK and int(p.holder) == team:
					continue
				if Vector2(p.at.x - at.x, p.at.z - at.z).length() < float(p.reach) + 4.0:
					goal = Goal.POINT
					target = p
					if kind == Kind.ATTACK:
						at = Vector3(p.at.x, 0.0, p.at.z)
					return
	var arena = game.get("arena")
	if kind == Kind.ATTACK and arena != null:
		for b in arena.buildings:
			if b is BuildingGen.Building and not b.fallen and b.contains(at, 1.0):
				goal = Goal.HOUSE
				target = b
				return
	if game.get("trench") != null and game.trench.contains_point(at):
		goal = Goal.TRENCH


static func _house_r(b) -> float:
	var r: = 6.0
	for o in b.entries():
		r = maxf(r, Vector2(o.stack_point().x - b.centre.x, o.stack_point().z - b.centre.z).length())
	return r + 2.0




func _take_squad(sq: Squad) -> void :
	squad = sq
	party = false
	sq.field_order = self
	for m in sq.alive():
		_join(m)


func _take_solo(m) -> void :
	solos.append(m)
	_join(m)


func _take_party(men: Array) -> void :
	var sq: = _make_party(men)
	if sq == null:
		for m in men:
			_take_solo(m)
		return
	squad = sq
	party = true
	sq.field_order = self
	for m in men:
		came_from[m] = [m.squad, m.served]
		_move(m, sq, 0.0)

		m.clear_order(true)
		_join(m)
	_lead_by_rank(sq)


func _join(m) -> void :
	m.field_order = self
	m.order_goal = at


	if m.body != null and m.body.drone_op != null and is_instance_valid(m.body.drone_op)\
	and m.body.drone_op.busy():
		m.body.drone_op.stand_down()
	m.order_kind = SoldierBrain.OrderKind.ATTACK if kind == Kind.ATTACK\
	else SoldierBrain.OrderKind.SECURE
	if kind == Kind.SECURE:
		m.secure_at = at
		m.secure_r = radius
		m.secure_hold = false
	_serial[m] = m.direct_serial




func _make_party(men: Array) -> Squad:
	if game == null or men.is_empty():
		return null
	var sq: Squad = null
	var free: Array = _pool.get(team, [])
	while not free.is_empty() and sq == null:
		var c = free.pop_back()
		if c != null and is_instance_valid(c) and c.members.is_empty() and c.field_order == null:
			sq = c
	if sq == null:
		sq = Squad.new()
		sq.name = "%s_Party%d" % [Game.TEAM_NAME[team % Game.TEAM_NAME.size()], 
			game.squads.size()]
		sq.team = team
		sq.game = game
		game.add_child(sq)
		game.squads.append(sq)
		parties_made += 1
	sq.set_physics_process(true)
	sq.members.clear()
	sq.leader = null
	sq.known.clear()
	sq.focus = null
	sq.player = game.human_team(team) if game.has_method("human_team") else true
	sq.formed = false
	sq.callsign = 0


	sq.cmd = Squad.Cmd.MOVE
	sq.cmd_at = at
	sq.objective = at
	sq.breach_at = Vector3.INF
	sq.breach_into = Vector3.INF
	sq.breach = Squad.Breach.NONE
	return sq





static func _move(m: SoldierBrain, to: Squad, served: float) -> void :
	if m == null or not is_instance_valid(m) or to == null or not is_instance_valid(to):
		return
	if m.squad == to or m.body == null or to.team != m.body.team:
		return
	var from = m.squad
	if from != null and is_instance_valid(from):
		from.forget(m.body)
		if from.formed and from.sent_alone.has(m):
			from.sent_alone.erase(m)
	if m.body.is_leader:
		m.body.set_leader(false)
	m.squad = to
	m.served = served
	if not to.members.has(m):
		to.members.append(m)
	if to.leader == null or not is_instance_valid(to.leader) or to.leader.body == null\
	or to.leader.body.dead:
		to.leader = m
		m.body.set_leader(true)


static func _lead_by_rank(sq: Squad) -> void :
	var best: SoldierBrain = null
	for m in sq.alive():
		if best == null or Squad._outranks(m, best):
			best = m
	if best == null:
		return
	for m in sq.alive():
		if m != best and m.body.is_leader:
			m.body.set_leader(false)
	sq.leader = best
	best.body.set_leader(true)





func release(m) -> void :
	if m == null or not is_instance_valid(m):
		return
	_let_go(m, false)
	released += 1
	if _men().is_empty():
		finish(false)


func _let_go(m, held: bool) -> void :
	if m.field_order == self:
		m.field_order = null
		m.order_kind = SoldierBrain.OrderKind.MOVE
		m.order_goal = Vector3.INF
		m.secure_at = Vector3.INF
		m.secure_hold = false
		if ambush and m.stance == SoldierBrain.Stance.AMBUSH:
			m.stance = SoldierBrain.Stance.ATTACK_MOVE
	_serial.erase(m)
	solos.erase(m)
	if party and came_from.has(m):
		var was: Array = came_from[m]
		came_from.erase(m)
		if m.body != null and is_instance_valid(m.body) and not m.body.dead\
		and not m.body.surrendered:
			var home = was[0]
			if home == null or not is_instance_valid(home) or home.team != team\
			or home.medical:
				home = _home_for(m)
			if home != null:
				_move(m, home, float(was[1]))
			if held and m._holds_when_released():
				m.hold_here()
	for p in _patrol.duplicate():
		if p[0] == m:
			_patrol.erase(p)



func _home_for(m) -> Squad:
	if game == null:
		return null
	var best: Squad = null
	var best_d: = INF
	for sq in game.squads:
		if not is_instance_valid(sq) or sq == squad or sq.team != team or sq.medical\
		or sq.formed or sq.field_order != null:
			continue
		var live: Array = sq.alive()
		if live.is_empty():
			continue
		var d: float = (live[0] as SoldierBrain).body.global_position.distance_squared_to(
			m.body.global_position)
		if d < best_d:
			best_d = d
			best = sq
	return best




func finish(done: bool) -> void :
	if phase == Phase.DONE:
		return
	phase = Phase.DONE
	if done:
		taken += 1


	var all: Array = _men()
	for m in came_from.keys():
		if is_instance_valid(m) and not all.has(m):
			all.append(m)
	for m in solos.duplicate():
		if is_instance_valid(m) and not all.has(m):
			all.append(m)
	for m in all:
		_let_go(m, m.body != null and is_instance_valid(m.body) and not m.body.dead
			and not m.body.downed)
	if squad != null and is_instance_valid(squad):
		if squad.field_order == self:
			squad.field_order = null
			if party:
				squad.cmd = Squad.Cmd.NONE
			elif done:

				squad.cmd = Squad.Cmd.HOLD
				squad.cmd_at = squad.centre()
		if party:
			squad.breach_at = Vector3.INF
			squad.breach_into = Vector3.INF
			squad.breach = Squad.Breach.NONE
			if squad.members.is_empty() or squad.alive().is_empty():
				squad.set_physics_process(false)
				var free: Array = _pool.get(team, [])
				if not free.has(squad):
					free.append(squad)
				_pool[team] = free
	live.erase(self)



func let_squad_go() -> void :
	if squad == null or party:
		return
	for m in squad.alive():
		if m.field_order == self:
			m.field_order = null
			m.order_kind = SoldierBrain.OrderKind.MOVE
			m.order_goal = Vector3.INF
			m.secure_at = Vector3.INF
			m.secure_hold = false
			if ambush and m.stance == SoldierBrain.Stance.AMBUSH:
				m.stance = SoldierBrain.Stance.ATTACK_MOVE
	if squad.field_order == self:
		squad.field_order = null
	squad = null
	if solos.is_empty():
		phase = Phase.DONE
		live.erase(self)


func _men() -> Array:
	var out: Array = []
	if squad != null and is_instance_valid(squad):
		for m in squad.alive():
			if m.field_order == self:
				out.append(m)
	for m in solos:
		if is_instance_valid(m) and m.body != null and not m.body.dead and not out.has(m):
			out.append(m)
	return out



func men() -> Array:
	return _men()






static func snapshot(men: Array) -> Dictionary:
	var out: = {}
	if live.is_empty():
		return out
	for m in men:
		if not is_instance_valid(m) or not (m is SoldierBrain) or m.field_order == null:
			continue
		var sq = m.squad
		out[m] = [m.field_order, CommandLayer._order_sig(m), m.direct_serial, 
			[sq.cmd, sq.cmd_at, sq.breach_at] if sq != null and is_instance_valid(sq) else []]
	return out





static func settle(before: Dictionary) -> void :
	for m in before:
		if not is_instance_valid(m) or m.body == null:
			continue
		var was: Array = before[m]
		var fo = was[0]
		if fo == null or not is_instance_valid(m) or m.field_order != fo:
			continue
		var sq = m.squad
		if not fo.party and fo.squad != null and sq == fo.squad and not fo.solos.has(m):
			var now_sig: Array = [sq.cmd, sq.cmd_at, sq.breach_at]
			if now_sig != was[3]:
				fo.let_squad_go()
			continue
		if was[1] != CommandLayer._order_sig(m) or was[2] != m.direct_serial:
			fo.release(m)





func _nearest(men: Array, to: Vector3) -> float:
	var best: = INF
	for m in men:
		var p: Vector3 = m.body.global_position
		best = minf(best, Vector2(p.x - to.x, p.z - to.z).length())
	return best



func man_kind() -> int:
	return SoldierBrain.OrderKind.ATTACK if kind == Kind.ATTACK else SoldierBrain.OrderKind.SECURE




func fights() -> bool:
	return (kind == Kind.ATTACK and (phase == Phase.ADVANCE or _fighting))\
	or (kind == Kind.SECURE and phase == Phase.CLEAR)



func pushing() -> bool:
	return _push


func _begin() -> void :
	if squad != null and is_instance_valid(squad) and not party:
		if kind == Kind.ATTACK:
			squad.order_move(at)
		else:
			squad.order_move(_clear_target())
	elif party:
		squad.cmd = Squad.Cmd.MOVE
		squad.cmd_at = at if kind == Kind.ATTACK else _clear_target()
		squad.objective = squad.cmd_at
	for m in solos:
		m.take_order(at, null, SoldierBrain.ORDER_COVER_RADIUS, true, 
			SoldierBrain.OrderKind.ATTACK if kind == Kind.ATTACK else SoldierBrain.OrderKind.SECURE)
		_serial[m] = m.direct_serial
	if kind == Kind.SECURE:
		_plan_sweep()




func step(live_men: Array) -> void :
	if phase == Phase.DONE:
		return
	var now: = _now()


	var mine: Array = live_men.duplicate() if party else []
	mine.append_array(solos)
	for m in mine:
		if not is_instance_valid(m) or m.field_order != self:
			continue
		if m.direct_serial != int(_serial.get(m, m.direct_serial)) or m.build_ordered:
			release(m)
			if phase == Phase.DONE:
				return




	if Squad.work_on and not party and squad != null and is_instance_valid(squad):
		for m in squad.alive():
			if m.field_order == self and (m.build_ordered or squad.away(m)):
				release(m)
				if phase == Phase.DONE:
					return
	var men: = _men()
	if men.is_empty():
		finish(false)
		return

	for m in men:
		m.order_kind = SoldierBrain.OrderKind.ATTACK if kind == Kind.ATTACK\
		else SoldierBrain.OrderKind.SECURE
	if kind == Kind.ATTACK:
		_step_attack(men, now)
	else:
		_step_secure(men, now)


func _step_attack(men: Array, now: float) -> void :
	if _taken():
		finish(true)
		return
	var near: = _nearest(men, at)
	match phase:
		Phase.ADVANCE:
			if party and squad != null:

				squad.cmd = Squad.Cmd.MOVE
				squad.cmd_at = at
				squad.objective = at
			_stall_clock(near, now)
			if near <= _take_reach():
				_to(Phase.TAKE)
		Phase.TAKE:
			_push = false






			if squad != null and is_instance_valid(squad) and squad.assault != null\
			and (squad.assault.phase != 0 or squad.assault.holds_take()):
				return
			var contact: bool = squad != null and is_instance_valid(squad) and squad.in_contact()

			if contact:
				_calm_since = -1.0
			elif _fighting:
				if _calm_since < 0.0:
					_calm_since = now
				contact = now - _calm_since < TAKE_CALM
			if contact and now >= _force_until:
				if not _fighting:
					_fighting = true
					_fight_since = now
					_fight_for_it()
				elif now - _fight_since >= TAKE_STALL:
					_force_until = now + TAKE_FORCE
					_fighting = false
					_order_take(men)
				elif party:
					squad.cmd = Squad.Cmd.MOVE
					squad.cmd_at = at
					squad.objective = at
			else:
				_fighting = false
				_order_take(men)





func _fight_for_it() -> void :
	if squad == null or not is_instance_valid(squad):
		return
	squad.breach = Squad.Breach.NONE
	squad.breach_at = Vector3.INF
	squad.breach_into = Vector3.INF
	if party:
		squad.cmd = Squad.Cmd.MOVE
		squad.cmd_at = at
		squad.objective = at
	else:
		squad.order_move(at)



func _take_reach() -> float:
	match goal:
		Goal.FOB:
			return Fob.CAPTURE_REACH + 6.0
		Goal.HOUSE:
			return Squad.CLOSE_IN
	return TAKE_CLOSE





func wary(p: Vector3) -> bool:
	if kind != Kind.ATTACK or phase != Phase.ADVANCE:
		return false
	var d: = Vector2(p.x - at.x, p.z - at.z).length()
	return d < WARY_R and d > _take_reach()





func _order_take(men: Array) -> void :
	if squad == null or not is_instance_valid(squad):
		return
	match goal:
		Goal.FOB, Goal.POINT, Goal.GROUND:
			if squad.cmd != Squad.Cmd.CAPTURE or squad.cmd_at.distance_to(at) > 1.0:
				squad.cmd = Squad.Cmd.CAPTURE
				squad.cmd_at = at
			squad.objective = at
		Goal.TRENCH:
			squad.cmd = Squad.Cmd.ASSAULT
			squad.cmd_at = at
			squad.objective = at
		Goal.HOUSE:
			var b = target
			if b == null or not is_instance_valid(b) or b.fallen:
				squad.cmd = Squad.Cmd.CAPTURE
				squad.cmd_at = at
				return





			if squad.block_clear != null and squad.block_clear.b == b:
				return
			if squad.breach_at == Vector3.INF and not _any_inside(men, b):
				var doors: Array = b.doors if not b.doors.is_empty() else b.entries()
				if not doors.is_empty():
					var from: Vector3 = squad.centre()
					var best = doors[0]
					var best_d: = INF
					for o in doors:
						var d: float = from.distance_squared_to(o.stack_point())
						if d < best_d:
							best_d = d
							best = o
					squad.breach = Squad.Breach.NONE
					squad.breach_at = best.stack_point()
					squad.breach_into = best.inside_point()
			elif inside_clear_on and kind == Kind.ATTACK and squad.breach_at == Vector3.INF:





				if squad.clear_block(b):
					return
			squad.cmd = Squad.Cmd.ASSAULT
			squad.cmd_at = Vector3(b.centre.x, 0.0, b.centre.z)
			squad.objective = squad.cmd_at



static var inside_clear_on: bool = not UserArgs.args.has("--oldinsidehold")



func _taken() -> bool:
	var now: = _now()
	match goal:
		Goal.FOB:
			var f = target
			if f == null or not is_instance_valid(f) or f.hp <= 0.0:
				return true
			return f.team == team
		Goal.POINT:
			return target != null and int(target.holder) == team
		Goal.HOUSE:
			var b = target
			if b == null or not is_instance_valid(b) or b.fallen:
				return true
			if phase != Phase.TAKE:
				return false
			var men: = _men()
			if _any_inside(men, b) and not _enemy_in_house(b)\
			and not _enemy_near(Vector3(b.centre.x, 0.0, b.centre.z), HOUSE_CLEAR_R):








				if house_held_on and _held_in(b) > 0:
					_inside_t = -1.0
					held_kept += 1
					if not _held_said:
						_held_said = true
						PlayLog.note("ORDER", "%s: the house at (%.0f, %.0f) is not taken yet, %d of theirs still in it" % [
							_squad_name(), b.centre.x, b.centre.z, _held_in(b)])
					return false
				if _inside_t < 0.0:
					_inside_t = now
				if now - _inside_t < HOUSE_HOLD:
					return false

				if not house_held_on:
					var still: = _held_in(b)
					if still > 0:
						taken_held += 1
						PlayLog.note("ORDER", "%s takes the house at (%.0f, %.0f) with %d of theirs still in it" % [
							_squad_name(), b.centre.x, b.centre.z, still])
				return true
			_inside_t = -1.0
			return false
		Goal.TRENCH:
			return phase == Phase.TAKE and _quiet_for(TRENCH_CLEAR_R, 6.0, now)
	return phase == Phase.TAKE and _quiet_for(CLEAR_R, CLEAR_ON, now)




static var house_held_on: bool = not UserArgs.args.has("--oldhousetaken")
static var held_kept: = 0
static var taken_held: = 0
var _held_said: = false




func _held_in(b) -> int:
	if squad == null or not is_instance_valid(squad) or squad.game == null:
		return 0
	var sol = squad.game.get("soldiers")
	if sol == null:
		return 0
	var n: = 0
	for e in sol:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == team:
			continue
		if b.contains(e.global_position):
			n += 1
	return n


func _squad_name() -> String:
	return String(squad.name) if squad != null and is_instance_valid(squad) else "?"




func _quiet_for(r: float, on: float, now: float) -> bool:
	if _nearest(_men(), at) > on or _enemy_near(at, r):
		_quiet_t = -1.0
		return false
	if _quiet_t < 0.0:
		_quiet_t = now
	return now - _quiet_t >= CLEAR_HOLD




func _stall_clock(near: float, now: float) -> void :
	var sq: = squad
	var contact: bool = sq != null and is_instance_valid(sq) and sq.in_contact()
	if not contact:
		_fight_t = -1.0
		_push = false
		return
	if _fight_t < 0.0:
		_fight_t = now
		_fight_d = near
	if _fight_d - near >= FIGHT_PROGRESS:
		_fight_t = now
		_fight_d = near
	if now - _fight_t >= FIGHT_STALL and _enemy_dist(sq) > FIGHT_NEAR:
		_push = true


func _enemy_dist(sq: Squad) -> float:
	var c: Vector3 = sq.centre()
	var best: = INF
	for id in sq.known:
		var k: Dictionary = sq.known[id]
		var p: Vector3 = k.pos
		best = minf(best, Vector2(p.x - c.x, p.z - c.z).length())
	return best


func _to(p: int) -> void :
	if phase == p:
		return
	phase = p
	_phase_t = _now()
	_quiet_t = -1.0
	_inside_t = -1.0




func _step_secure(men: Array, now: float) -> void :
	for m in men:
		m.secure_at = at
		m.secure_r = radius
	var inside: = _enemy_inside()
	match phase:
		Phase.CLEAR:
			_mark_sweep(men)

			var left: = _sweep_left() if squad != null and is_instance_valid(squad) else Vector3.INF
			if inside != Vector3.INF or left != Vector3.INF:
				_quiet_t = -1.0
				_set_clear_cmd(inside)
				_stall_clock(_nearest(men, squad.cmd_at if squad != null else at), now)
			else:
				if _quiet_t < 0.0:
					_quiet_t = now
				if now - _quiet_t >= QUIET:
					_hold(men)
		Phase.HOLD:
			if inside != Vector3.INF:
				if _quiet_t < 0.0:
					_quiet_t = now
				if now - _quiet_t >= BREAK_IN:
					_break(men)
					_set_clear_cmd(inside)
				return
			_quiet_t = -1.0
			_step_patrol(men, now)




func _clear_target() -> Vector3:
	var e: = _enemy_inside()
	if e != Vector3.INF:
		return e
	var s: = _sweep_left()
	return s if s != Vector3.INF else at


func _set_clear_cmd(enemy: Vector3) -> void :
	if squad == null or not is_instance_valid(squad):
		return
	var to: = enemy if enemy != Vector3.INF else _clear_target()
	to = _inside(to)

	var house = _house_at(enemy) if enemy != Vector3.INF else null
	if house != null:
		var saved_t = target
		var saved_g: = goal
		target = house
		goal = Goal.HOUSE
		_order_take(_men())
		target = saved_t
		goal = saved_g
		return
	if party:
		if squad.cmd != Squad.Cmd.MOVE or squad.cmd_at.distance_to(to) > 3.0:
			squad.cmd = Squad.Cmd.MOVE
			squad.cmd_at = to
		squad.objective = to
	elif squad.cmd != Squad.Cmd.MOVE or squad.cmd_at.distance_to(to) > 6.0:
		squad.order_move(to)



func _inside(p: Vector3) -> Vector3:
	var d: = Vector2(p.x - at.x, p.z - at.z)
	var lim: = maxf(radius - 1.0, 0.5)
	if d.length() <= lim:
		return Vector3(p.x, 0.0, p.z)
	d = d.normalized() * lim
	return Vector3(at.x + d.x, 0.0, at.z + d.y)



func _enemy_inside() -> Vector3:
	if squad == null or not is_instance_valid(squad):
		return Vector3.INF
	var best: = Vector3.INF
	var best_d: = INF
	for id in squad.known:
		var k: Dictionary = squad.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var p: Vector3 = k.pos
		var d: = Vector2(p.x - at.x, p.z - at.z).length()
		if d <= radius + SoldierBrain.SECURE_RIM and d < best_d:
			best_d = d
			best = p
	return best


func _enemy_near(p: Vector3, r: float) -> bool:
	if squad == null or not is_instance_valid(squad):
		return false
	for id in squad.known:
		var k: Dictionary = squad.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		var q: Vector3 = k.pos
		if Vector2(q.x - p.x, q.z - p.z).length() <= r:
			return true
	return false


func _enemy_in_house(b) -> bool:
	if squad == null or not is_instance_valid(squad):
		return false
	for id in squad.known:
		var k: Dictionary = squad.known[id]
		var e = k.enemy
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered:
			continue
		if b.contains(e.global_position, 0.5):
			return true
	return false


func _any_inside(men: Array, b) -> bool:
	for m in men:
		if b.contains(m.body.global_position, 0.0):
			return true
	return false


func _house_at(p: Vector3):
	var arena = game.get("arena") if game != null else null
	if arena == null or p == Vector3.INF:
		return null
	for b in arena.buildings:
		if b is BuildingGen.Building and not b.fallen and b.contains(p, 0.5):
			return b
	return null





func _plan_sweep() -> void :
	sweep.clear()
	var pts: Array = []
	var arena = game.get("arena") if game != null else null
	if arena != null:
		for b in arena.buildings:
			if not (b is BuildingGen.Building) or b.fallen:
				continue
			if Vector2(b.centre.x - at.x, b.centre.z - at.z).length() > radius:
				continue
			var doors: Array = b.doors if not b.doors.is_empty() else b.entries()
			if doors.is_empty():
				pts.append(Vector3(b.centre.x, 0.0, b.centre.z))
			else:
				pts.append(_inside(doors[0].stack_point()))
	if game != null and game.get("trench") != null and game.trench.near_dug(at, radius):
		pts.append(at)
	if radius > SWEEP_GROUND_R:
		for k in 4:
			var a: = TAU * float(k) / 4.0 + 0.4
			var q: = at + Vector3(cos(a), 0.0, sin(a)) * radius * SWEEP_RING
			if game != null and game.get("map") != null:
				var f: Vector2i = game.map.nearest_free(q)
				var w: Vector3 = game.map.fine_to_world(f.x, f.y)
				q = Vector3(w.x, 0.0, w.z)
			if Vector2(q.x - at.x, q.z - at.z).length() <= radius:
				pts.append(q)
	else:
		pts.append(at)

	var from: = _centre()
	while not pts.is_empty() and sweep.size() < SWEEP_MAX:
		var bi: = 0
		var bd: = INF
		for i in pts.size():
			var d: float = from.distance_squared_to(pts[i])
			if d < bd:
				bd = d
				bi = i
		var p: Vector3 = pts[bi]
		pts.remove_at(bi)
		sweep.append([p, - INF])
		from = p


func _centre() -> Vector3:
	var men: = _men()
	if men.is_empty():
		return at
	var c: = Vector3.ZERO
	for m in men:
		c += m.body.global_position
	return c / float(men.size())


func _mark_sweep(men: Array) -> void :
	var now: = _now()
	for s in sweep:
		for m in men:
			var p: Vector3 = m.body.global_position
			if Vector2(p.x - s[0].x, p.z - s[0].z).length() <= SWEEP_SEEN_R:
				s[1] = now
				break


func _sweep_left() -> Vector3:
	for s in sweep:
		if float(s[1]) == - INF:
			return s[0]
	return Vector3.INF



func _hold(men: Array) -> void :
	_to(Phase.HOLD)
	_patrol.clear()
	_patrol_t = _now()
	var cl = game.get("command") if game != null else null
	if cl != null and cl.has_method("_secure_plan"):
		plan = cl._secure_plan(at, radius, men, structure)
	else:
		plan = []
	if squad != null and is_instance_valid(squad):
		squad.breach_at = Vector3.INF
		squad.breach_into = Vector3.INF
		squad.breach = Squad.Breach.NONE
		if party:
			squad.cmd = Squad.Cmd.HOLD
			squad.cmd_at = at
			squad.objective = at
		else:
			squad.cmd = Squad.Cmd.HOLD
			squad.cmd_at = at
	var posted: = {}
	for e in plan:
		var m = e[0]
		if not is_instance_valid(m) or not men.has(m):
			continue
		posted[m] = true
		_post(m, e)
	for m in men:
		m.secure_hold = true
		if ambush and SoldierBrain.stance_allowed(SoldierBrain.Stance.AMBUSH, team):
			m.stance = SoldierBrain.Stance.AMBUSH
		if not posted.has(m):
			m.take_order(m.body.global_position, null, maxf(radius, 6.0), true, 
				SoldierBrain.OrderKind.SECURE)
			_serial[m] = m.direct_serial
		m.secure_hold = true



func _post(m, e: Array) -> void :
	var slot: CoverPoint = e[1]
	var spot: Vector3 = e[2]
	var job: String = e[4] if e.size() > 4 else ""
	var thing = e[5] if e.size() > 5 else null
	match job:
		"nest":
			if thing != null and is_instance_valid(thing) and not thing.manned():
				thing.order_to_man(m.body, m, true)
				m.secure_hold = true
				_serial[m] = m.direct_serial
				return
		"window", "tower":
			if thing != null and is_instance_valid(thing):
				m.hold_building(thing, slot.position if slot != null else spot, slot, true)
				m.order_kind = SoldierBrain.OrderKind.SECURE
				m.secure_hold = true
				_serial[m] = m.direct_serial
				return
	if slot != null and is_instance_valid(slot) and slot.is_valid()\
	and (slot.reserved_by == null or slot.reserved_by == m.body):
		m.take_order(slot.position, slot, maxf(radius, 6.0), true, SoldierBrain.OrderKind.SECURE)
	else:
		m.take_order(spot, null, maxf(radius, 6.0), true, SoldierBrain.OrderKind.SECURE)
	m.secure_hold = true
	_serial[m] = m.direct_serial



func _break(men: Array) -> void :
	_to(Phase.CLEAR)
	_patrol.clear()
	for m in men:
		m.secure_hold = false
		if solos.has(m):
			m.take_order(_clear_target(), null, SoldierBrain.ORDER_COVER_RADIUS, true, 
				SoldierBrain.OrderKind.SECURE)
		else:
			m.clear_order(true)
		_serial[m] = m.direct_serial
	if squad != null and is_instance_valid(squad) and not party:
		squad.order_move(_inside(_clear_target()))
	_quiet_t = -1.0




func _step_patrol(men: Array, now: float) -> void :
	for p in _patrol.duplicate():
		var m = p[0]
		if not is_instance_valid(m) or m.body == null or m.body.dead:
			_patrol.erase(p)
			continue
		var there: bool = Vector2(m.body.global_position.x - p[1].x, 
			m.body.global_position.z - p[1].z).length() < 4.0
		if (there and p[3] < 0.0):
			p[3] = now + PATROL_LOOK
		if (p[3] >= 0.0 and now >= p[3]) or now - _patrol_t > PATROL_MAX:
			_patrol.erase(p)
			var home: Array = p[2]
			_post(m, home)
	if not _patrol.is_empty() or now - _patrol_t < PATROL_EVERY or men.size() < 3:
		return
	_patrol_t = now
	var posts: Array = []
	for e in plan:
		posts.append(e[2] if e[1] == null else (e[1] as CoverPoint).position)
	var far: = Vector3.INF
	var far_d: = WATCH_R
	for s in sweep:
		var q: Vector3 = s[0]
		var d: = INF
		for p in posts:
			d = minf(d, Vector2(q.x - p.x, q.z - p.z).length())
		if d > far_d:
			far_d = d
			far = q
	if far == Vector3.INF:
		return

	var pick: Array = []
	for e in plan:
		if e.size() > 4 and (e[4] == "nest" or e[4] == "tower"):
			continue
		var m = e[0]
		if is_instance_valid(m) and men.has(m):
			pick.append(e)
	pick.sort_custom( func(a, b):
		return a[0].body.global_position.distance_squared_to(far)\
		< b[0].body.global_position.distance_squared_to(far))


	if Squad.fire_teams_on and squad != null and is_instance_valid(squad)\
	and squad.team_count >= 2 and pick.size() >= 2:
		var t0: int = squad.team_index(pick[0][0])
		var of_t: = 0
		for e in plan:
			if is_instance_valid(e[0]) and men.has(e[0]) and squad.team_index(e[0]) == t0:
				of_t += 1
		if of_t >= 3:
			var mate: = -1
			for i in range(1, pick.size()):
				if squad.team_index(pick[i][0]) == t0:
					mate = i
					break
			if mate > 1:
				var e2 = pick[mate]
				pick.remove_at(mate)
				pick.insert(1, e2)
	if not pick.is_empty():
		patrols += 1
	for i in mini(2, pick.size()):
		var e: Array = pick[i]
		var m = e[0]
		m.take_order(far, null, 6.0, true, SoldierBrain.OrderKind.SECURE)
		m.secure_hold = true
		_serial[m] = m.direct_serial
		_patrol.append([m, far, e, -1.0])
	for s in sweep:
		if s[0] == far:
			s[1] = now





static var _loose_t: = 0.0
static func tick_loose() -> void :
	if live.is_empty():
		return
	var now: = _now()
	if now - _loose_t < Squad.PLAN_INTERVAL:
		return
	_loose_t = now
	for fo in live.duplicate():
		if fo.squad == null or not is_instance_valid(fo.squad) or fo.squad.field_order != fo:
			fo.step([])


static func _now() -> float:
	return SimClock.ms() * 0.001



static func line() -> String:
	var n: = 0
	for fo in live:
		n += fo._men().size()
	return "[orders] live=%d men=%d given=%d taken=%d released=%d parties=%d patrols=%d" % [
		live.size(), n, given, taken, released, parties_made, patrols]
