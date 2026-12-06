class_name OutpostMedics
extends RefCounted




























static var on: bool = not UserArgs.args.has("--nooutpostmedics")

const PAIR: = 2

const MEN_COST: = 1

const REACH: = 75.0
const ROPE_REACH: = 20.0


const ROPE_TRY: = 12.0

enum Act{COMING, POSTED, TO_ROPE, AT_ROPE, OUT, BACK}
const ACT_NAME: = ["COMING", "AT THE POST", "TO THE ROPE", "ON THE ROPE", "OUT", "BACK"]

var post: Outpost = null

var runners: OutpostRunners = null

var men: Array = []
var _owed: = 0
var _enlist_t: = 0.0
var _squad: Squad = null
var _think_t: = 0.0

var _roped: = {}

var sent: = 0
var roped: = 0
var made: = 0


func _init(p: Outpost, r: OutpostRunners) -> void :
	post = p
	runners = r


func count() -> int:
	return men.size() + _owed


func price() -> float:
	return RtsSettings.cost(CommandLayer.Tool.MEDEVAC)


func _force() -> int:
	return int(post.fob.force) if post != null and post.fob != null and is_instance_valid(post.fob) else -1



func can_buy() -> String:
	if not on or not Outpost.on:
		return "MEDEVACS ARE OFF"
	if post == null or post.ruin or post.fob == null or not post.built:
		return "THE OUTPOST IS NOT UP"
	if count() > 0:
		return "ITS PAIR IS HERE" if _owed == 0 else "ON THEIR WAY"
	var l: = post.link
	if l == null or not l.fed():
		return "CUT OFF FROM ITS FOB"
	var net = post.game.get("supply")
	if net != null:

		if MenCap.on() and not MenCap.room(net, post.team, PAIR):
			return MenCap.words(net, post.team)
		if not bool(net.has_men(post.team, MEN_COST * PAIR, _force())):
			return "NO MANPOWER"
		if float(net.balance(post.team, _force())) + 0.0005 < price():
			return "NOT ENOUGH SUPPLY"
	return ""



func buy() -> bool:
	if can_buy() != "":
		return false
	var net = post.game.get("supply")
	if net != null:
		if not bool(net.spend(post.team, price(), _force())):
			return false
		if not bool(net.spend_men(post.team, MEN_COST * PAIR, _force())):
			net.credit(post.team, price(), _force())
			return false
	_owed = PAIR
	_enlist_t = 0.0
	MenCap.forget(post.team)
	return true


func squad() -> Squad:
	if _squad == null or not is_instance_valid(_squad):
		_squad = Squad.new()
		_squad.name = "PostMedevacs"
		_squad.team = post.team
		_squad.game = post.game
		_squad.medical = true
		_squad.objective = post.centre
		post.game.add_child(_squad)
	return _squad



func _spot(i: int) -> Vector3:
	var p: = post.plan
	var deg: = 104.0 if i % 2 == 0 else -104.0
	return p.w3(OutpostPlan.dir_at(deg) * maxf(p.radius(deg) - 0.95, 0.8), Outpost.FLOOR_Y)


func _spawn() -> bool:
	var g: Node = post.game
	var base: Fob = runners._root_base()
	if base == null or not g.has_method("_make_soldier") or not g.has_method("_attach_brain"):
		return false
	var at: = Vector3.INF
	var l: = post.link
	if l != null and l.to == base and l.length() > 6.0:
		var q: = l.point(5.6 + 1.1 * float(men.size()))
		at = Vector3(q.x, runners._floor_y(q), q.y)
	else:
		at = base.issue_point(post.centre) + Vector3(-0.8 - 0.7 * float(men.size()), 0.0, 0.9)
	var facing: = post.centre - at
	facing.y = 0.0
	facing = facing.normalized() if facing.length_squared() > 0.001 else Vector3.FORWARD
	var names: Array = Game.TEAM_NAME
	var all: Array = g.get("soldiers")
	var id: = "%s_postmedevac%d" % [str(names[post.team % names.size()]), all.size()]
	var s: Soldier = g.call("_make_soldier", post.team, id, at, facing, SoldierClass.make(SoldierClass.Kind.MEDEVAC), false)
	if s == null:
		return false
	var sq: = squad()
	var brain: SoldierBrain = g.call("_attach_brain", s, sq)
	if brain == null:
		return false
	if sq.leader == null or not is_instance_valid(sq.leader):
		sq.leader = brain
	brain.lend_body()
	var m: = OutpostRunners.Man.new()
	m.brain = brain
	m.last = s.global_position
	m.act = Act.COMING
	men.append(m)
	made += 1
	return true


func tick(delta: float) -> void :
	if not on or post == null or post.game == null or post.ruin or post.fob == null:
		return
	for i in range(men.size() - 1, -1, -1):
		var gone: OutpostRunners.Man = men[i]
		if gone.brain == null or not is_instance_valid(gone.brain) or gone.brain.body == null\
		or not is_instance_valid(gone.brain.body) or gone.brain.body.dead:
			men.remove_at(i)
	if _owed > 0:
		_enlist_t -= delta
		if _enlist_t <= 0.0:
			_enlist_t = 1.2
			if _spawn():
				_owed -= 1
	if men.is_empty():
		return
	_think_t -= delta
	if _think_t <= 0.0:
		_think_t = 0.5
		_think()
	for i in men.size():
		_tick_man(men[i], i, delta)


func _free(m: OutpostRunners.Man) -> bool:
	if m.act != Act.POSTED:
		return false
	var s: Soldier = m.brain.body
	return not s.downed and not s.dead and squad().my_casualty(m.brain) == null




func _think() -> void :
	var g: Node = post.game
	var tr: TrenchNet = g.get("trench") as TrenchNet
	if tr == null or tr.runs == null or not g.has_method("near"):
		return
	var sq: = squad()



	for c0 in sq.rescuer.keys():
		var r0 = sq.rescuer[c0]
		if c0 == null or r0 == null or not is_instance_valid(c0) or not is_instance_valid(r0):
			sq.end_rescue(c0)
		elif c0.body.dead or not c0.body.downed or r0.body.dead or r0.body.downed:
			if (r0.body.dead or r0.body.downed) and not c0.body.dead and c0.body.downed:
				RopeRescue.rescuer_hit(sq, c0, r0)
			sq.end_rescue(c0)

	for cb in _roped.keys():
		if cb == null or not is_instance_valid(cb) or cb.body == null or not is_instance_valid(cb.body)\
		or cb.body.dead or not cb.body.downed or cb.body.being_healed:
			_roped.erase(cb)
			sq.rope_wanted.erase(cb)
	if RopeRescue.enabled and not sq.rope_wanted.is_empty():
		RopeRescue.assign(sq)
	var free: Array = []
	for m in men:
		if _free(m):
			free.append(m)
	if free.is_empty():
		return
	var around: Array = g.call("near", post.centre, REACH)


	around = load("res://scripts/logistics/outpost_aid.gd").widen(post, around, REACH)
	var down: Array = []
	for o in around:
		if o == null or not is_instance_valid(o):
			continue
		var c: Soldier = o
		if c.team != post.team or c.dead or not c.downed or c.surrendered:
			continue
		if c.being_healed or c.being_dragged or c.evac_job != null or c.evac_claim != null or c.rope_by != null\
		or c.rescue_holder != null or c.carrier != null:
			continue
		if c.brain == null or not is_instance_valid(c.brain) or _roped.has(c.brain):
			continue
		if not c.rescue_ready():
			continue
		down.append(c)
	if down.is_empty():
		return
	down.sort_custom( func(a: Soldier, b: Soldier) -> bool:
		return a.global_position.distance_squared_to(post.centre) < b.global_position.distance_squared_to(post.centre))
	for c: Soldier in down:
		if free.is_empty():
			break
		var at: = c.global_position
		var out: float = tr.runs.sdf(at.x, at.z)

		var best: OutpostRunners.Man = null
		var best_d: = INF
		for m in free:
			var d: float = (m as OutpostRunners.Man).brain.body.global_position.distance_to(at)
			if d < best_d:
				best_d = d
				best = m
		if best == null:
			break
		if out < 0.0:
			if sq.order_rescue(best.brain, c.brain):
				best.act = Act.OUT
				best.t = 0.0
				free.erase(best)
				sent += 1
		elif out <= ROPE_REACH and RopeRescue.enabled:
			var mid: Vector2 = tr.runs.ridge_point(Vector2(at.x, at.z), ROPE_REACH + 2.0)
			if mid == Vector2.INF:
				continue
			best.goal = Vector3.INF
			best.dropped_dir = Vector3(mid.x, - TrenchNet.DEPTH, mid.y)
			best.act = Act.TO_ROPE
			best.t = 0.0
			_roped[c.brain] = best
			free.erase(best)
			roped += 1


func _tick_man(m: OutpostRunners.Man, i: int, delta: float) -> void :
	var s: Soldier = m.brain.body
	m.t += delta
	if s.downed:
		if m.brain.suspended:
			m.brain.suspended = false
		return
	match m.act:
		Act.COMING, Act.BACK:
			if runners._arrive(m, s, _spot(i), Soldier.RUN_SPEED * 0.75, 0.7, delta, OutpostRunners.ROUTE_EVERY):
				s.halt()
				s.face(Vector3(post.plan.front.x, 0.0, post.plan.front.y), true)
				runners._release(m, true)
				m.act = Act.POSTED
				m.t = 0.0
		Act.POSTED:

			if m.t > 4.0 and squad().my_casualty(m.brain) == null and not runners.alert()\
			and runners._flat(s.global_position, _spot(i)) > 6.0:
				runners._lend(m)
				m.goal = Vector3.INF
				m.act = Act.BACK
				m.t = 0.0
		Act.TO_ROPE:

			runners._lend(m)
			if runners._arrive(m, s, m.dropped_dir, Soldier.RUN_SPEED * 0.8, 0.8, delta, OutpostRunners.ROUTE_EVERY)\
			or m.t > 30.0:
				s.halt()
				runners._release(m, true)
				var sq: = squad()
				for cb in _roped.keys():
					if _roped[cb] == m and cb != null and is_instance_valid(cb):
						sq.rope_wanted[cb] = SimClock.ms()
				m.act = Act.AT_ROPE
				m.t = 0.0
		Act.AT_ROPE:
			var busy: = false
			for cb in _roped.keys():
				if _roped[cb] == m:
					busy = true
			if busy and m.t > ROPE_TRY and not runners.alert() and _on_foot(m):
				return

			if not busy or m.t > 60.0:
				for cb in _roped.keys():
					if _roped[cb] == m:
						_roped.erase(cb)
						squad().rope_wanted.erase(cb)
				runners._lend(m)
				m.goal = Vector3.INF
				m.act = Act.BACK
				m.t = 0.0
		Act.OUT:
			if squad().my_casualty(m.brain) == null and m.t > 1.0:
				runners._lend(m)
				m.goal = Vector3.INF
				m.act = Act.BACK
				m.t = 0.0
		_:
			m.act = Act.BACK



func _on_foot(m: OutpostRunners.Man) -> bool:
	var sq: = squad()
	for cb in _roped.keys():
		if _roped[cb] != m or cb == null or not is_instance_valid(cb) or cb.body == null or not is_instance_valid(cb.body):
			continue
		var c: Soldier = cb.body
		if c.rope_by != null or c.dead or not c.downed or c.being_dragged or c.being_healed or not c.rescue_ready():
			return false
		_roped.erase(cb)
		sq.rope_wanted.erase(cb)
		if sq.order_rescue(m.brain, cb):
			m.act = Act.OUT
			m.t = 0.0
			sent += 1
			return true
		return false
	return false


func shutdown() -> void :
	var g: Node = post.game if post != null else null
	for m in men:
		var mm: OutpostRunners.Man = m
		if mm.brain == null or not is_instance_valid(mm.brain):
			continue
		mm.brain.suspended = false
		var s: Soldier = mm.brain.body
		if g != null and is_instance_valid(g) and g.has_method("transfer_man") and g.has_method("_crew_squad")\
		and s != null and is_instance_valid(s) and not s.dead:
			var spare = g.call("_crew_squad", post.team)
			if spare != null and is_instance_valid(spare):
				g.call("transfer_man", mm.brain, spare)
	men.clear()
	_roped.clear()
	if _squad != null and is_instance_valid(_squad):
		var kept: = false
		for b in _squad.members:
			if b != null and is_instance_valid(b) and b.squad == _squad and b.body != null and is_instance_valid(b.body)\
			and not b.body.dead:
				kept = true
		if not kept:
			_squad.queue_free()
	_squad = null


func words() -> String:
	if men.is_empty():
		return "NO MEDEVACS" if _owed == 0 else "MEDEVACS COMING"
	var out: = "%d MEDEVACS" % men.size()
	for m in men:
		out += " | " + String(ACT_NAME[(m as OutpostRunners.Man).act])
	return out
