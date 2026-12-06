class_name PrisonerWalk
extends RefCounted














































const HULL_RESCUE_R: = 9.0


const REVEAL_S: = 10.0
const REVEAL_R: = 60.0

const ARRIVE_R: = 2.6


const REPLAN: = 12.0

const WALK_K: = 1.6
const WALK_MIN: = 60.0




const QUIET_AFTER: = 8.0

static var enabled: = not UserArgs.args.has("--oldprisoners")


var sur: Surrender:
	get:
		return _sur_w.get_ref() if _sur_w != null else null
var _sur_w: WeakRef = null
var game: Node = null


var walks: = 0
var taken_in: = 0
var to_rear: = 0
var hull_freed: = 0
var stuck: = 0
var paid: = 0.0
var last_paid: = 0.0
var _buf: Array = []


func _init(in_sur: Surrender) -> void :
	_sur_w = weakref(in_sur)
	game = in_sur.game


func clear() -> void :
	walks = 0
	taken_in = 0
	to_rear = 0
	hull_freed = 0
	stuck = 0
	paid = 0.0
	last_paid = 0.0


func line() -> String:
	return "[walk] walks=%d taken_in=%d rear=%d hull_freed=%d stuck=%d paid=%.0f" % [
		walks, taken_in, to_rear, hull_freed, stuck, paid]





func begin(c: Surrender.Captive, who: Soldier) -> void :
	var m: = c.man
	c.walk_team = who.team
	c.captor = null
	m.captor = null
	c.phase = Surrender.Phase.WALK
	c.t = 0.0
	c.walk_t = 0.0
	c.walk_wait = false
	c.walk_quiet = false
	c.leg_to = Vector3.INF
	c.goal = Vector3.INF
	c.path_t = 0.0
	c.deferred = 0
	c.best_d = INF
	c.stuck_t = 0.0
	c.stuck_n = 0
	walks += 1
	_plan(c)
	var d: = Surrender._flat(m.global_position, c.dest) if c.dest != Vector3.INF else 0.0
	print("[surrender] %s %s gives up to %s and walks in on his own: %s, %.0f m" % [
		Surrender._side(m), SoldierClass.TAG[m.cls.kind], _team(c.walk_team), _where(c), d])



func _plan(c: Surrender.Captive) -> void :
	var m: = c.man
	var p: = m.global_position
	var pens: PrisonerPens = sur.pens
	c.base = _nearest_live_base(c.walk_team, p)
	c.home = Vector3.INF
	if c.base != null and is_instance_valid(c.base):
		var at: Vector3 = c.base.approach_point(p) if c.base.has_method("approach_point")\
		else (c.base.global_position as Vector3)
		c.dest = sur._free(at)
		c.home = c.base.global_position
	else:
		var home: Vector3 = pens._rear_of(c.walk_team, p) if pens != null else game._home(c.walk_team)
		c.dest = sur._free(_inside(home))
		c.home = c.dest
	c.leg_to = Vector3.INF
	c.best_d = INF
	c.stuck_t = 0.0
	c.stuck_n = 0
	c.march_max = maxf(Surrender._flat(p, c.dest) / GaitAnim.GUARD_SPEED * WALK_K + WALK_MIN, 
		Surrender.MARCH_MAX)




func _nearest_live_base(team: int, p: Vector3) -> Node:
	var cfg = game.get("cfg")
	var sup = game.get("supply")
	if sup == null or not is_instance_valid(sup) or cfg == null or not cfg.has_supply_economy():
		return null
	var best: Node = null
	var bd: = INF
	for f in sup.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built or f.hp <= 0.0:
			continue
		var d: float = (f.global_position as Vector3).distance_to(p)
		if d < bd:
			bd = d
			best = f
	return best



func _inside(p: Vector3) -> Vector3:
	var arena = game.get("arena")
	if arena == null:
		return p
	var h: float = float(arena.half) - 3.0
	return Vector3(clampf(p.x, - h, h), p.y, clampf(p.z, - h, h))



func _base_ok(c: Surrender.Captive) -> bool:
	var b = c.base
	if b == null or not is_instance_valid(b):
		return false
	if int(b.team) != c.walk_team or not bool(b.get("built")):
		return false
	var hp = b.get("hp")
	return hp == null or float(hp) > 0.0


func tick(c: Surrender.Captive, dt: float) -> void :
	var m: = c.man

	if c.freeing:
		m.halt()
		return


	if c.freer == null and sur._try_rescue(c):
		return
	if hull_rescue(c):
		return
	c.walk_t += dt
	if not c.walk_quiet and c.t >= QUIET_AFTER:
		c.walk_quiet = true
		m.penned = true

	if c.base != null and not _base_ok(c):
		_plan(c)
		print("[surrender] %s %s walks on: the base he was going to is gone (%s)" % [
			Surrender._side(m), SoldierClass.TAG[m.cls.kind], _where(c)])
	var here: = m.global_position
	var to_dest: = c.dest - here
	to_dest.y = 0.0
	var dd: = to_dest.length()
	var at_base: bool = c.base != null and is_instance_valid(c.base)\
	and c.base.has_method("in_zone") and c.base.in_zone(here, 0.6)
	if dd <= ARRIVE_R or at_base:
		arrive(c)
		return
	c.path_t -= dt
	if c.leg_to == Vector3.INF or not m.is_moving() or c.path_t <= 0.0:
		var leg: = c.dest if dd <= Surrender.LEG else here + to_dest / dd * Surrender.LEG
		var p: = sur._path(here, leg, c, m)
		if not p.is_empty():
			m.follow(p, GaitAnim.GUARD_SPEED / maxf(m.cls.move_scale, 0.3))
			c.leg_to = leg
		c.path_t = Surrender.REPATH if not p.is_empty() else 0.4
	if m.path_index < m.path.size():
		var nxt: Vector3 = m.path[m.path_index] - here
		nxt.y = 0.0
		if nxt.length_squared() > 0.01:
			m.face(nxt)

	if dd < c.best_d - 1.0:
		c.best_d = dd
		c.stuck_t = 0.0
	else:
		c.stuck_t += dt
	if c.stuck_t > Surrender.STUCK_T:
		c.stuck_t = 0.0
		c.stuck_n += 1
		c.leg_to = Vector3.INF
	if c.stuck_n >= Surrender.STUCK_GIVE_UP or c.t > c.march_max:
		_stop(c)





func _stop(c: Surrender.Captive) -> void :
	var m: = c.man
	m.halt()
	stuck += 1
	c.phase = Surrender.Phase.HANDS_UP
	c.walk_wait = true
	c.walk_t = 0.0
	c.t = 0.0
	c.leg_to = Vector3.INF
	print("[surrender] %s %s stopped on his walk in, %.0f m short: waits where he is" % [
		Surrender._side(m), SoldierClass.TAG[m.cls.kind], 
		Surrender._flat(m.global_position, c.dest) if c.dest != Vector3.INF else 0.0])



func replan(c: Surrender.Captive, dt: float) -> void :
	c.walk_t += dt
	if c.walk_t < REPLAN:
		return
	c.walk_t = 0.0
	var b = _nearest_live_base(c.walk_team, c.man.global_position)
	if b == null:
		return
	c.walk_wait = false
	c.phase = Surrender.Phase.WALK
	c.t = 0.0
	_plan(c)
	print("[surrender] %s %s walks in again: %s" % [Surrender._side(c.man), 
		SoldierClass.TAG[c.man.cls.kind], _where(c)])




func hull_rescue(c: Surrender.Captive) -> bool:
	if not Surrender.rescue_on:
		return false
	var m: = c.man
	if m == null or not is_instance_valid(m) or m.dead or m.downed or m.below:
		return false
	var p: = m.global_position
	var r2: = HULL_RESCUE_R * HULL_RESCUE_R
	for v in game.vehicles:
		if v == null or not is_instance_valid(v) or v.team != m.team or v.dead:
			continue
		if v.get("net_puppet") == true:
			continue
		if (v.global_position as Vector3).distance_squared_to(p) > r2:
			continue
		hull_freed += 1
		sur.rescued += 1
		sur.last_rescue_gap = Surrender._flat(v.global_position, p)
		print("[surrender] %s %s freed by a %s of his own, %.1f m off" % [Surrender._side(m), 
			SoldierClass.TAG[m.cls.kind], Vehicle.KIND_NAME[v.kind], sur.last_rescue_gap])
		m.penned = false
		sur._end(c, true)
		return true
	return false






func arrive(c: Surrender.Captive) -> void :
	var m: = c.man
	var team: = c.walk_team
	var base = c.base if c.base != null and is_instance_valid(c.base) else null
	m.halt()
	m.penned = false
	var pens: PrisonerPens = sur.pens
	var w: = PrisonerPens.worth_of(m.record)
	var who: String = m.record.short_name() if m.record != null else String(SoldierClass.TAG[m.cls.kind])
	var lost: = m.team
	var at: Vector3 = m.global_position
	if base == null:
		to_rear += 1
		print("[surrender] %s %s left the battle at %s's rear" % [Surrender._side(m), 
			SoldierClass.TAG[m.cls.kind], _team(team)])
		pens.retire(c, team, false)
		return

	var bf = base.get("force")
	var amount: float = pens.pay_to(team, m, w, int(bf) if bf != null else -1)


	if amount <= 0.0 and pens._campaign():
		amount = _paper_bounty(w)
	taken_in += 1
	paid += amount
	last_paid = amount
	var base_at: Vector3 = base.global_position
	print("[surrender] %s %s %s taken in at %s by %s: +%d supply" % [Surrender._side(m), 
		SoldierClass.TAG[m.cls.kind], who, _base_name(base), _team(team), int(amount)])
	if m.record != null:
		m.record.status = ServiceRecord.Status.CAPTURED
	if amount > 0.0:
		pens.note_line(team, "+%d SUPPLY  ·  %s TAKEN IN" % [int(amount), who], 0)
		pens.note_line(lost, "-%d SUPPLY  ·  %s TAKEN IN AT THEIR BASE" % [int(amount), who], 2)
	else:
		pens.note_line(team, "%s TAKEN IN" % who, 0)
		pens.note_line(lost, "%s TAKEN IN AT THEIR BASE" % who, 2)
	pens.retire(c, team, true)

	var leak: = _leak_target(lost, at)
	var f = leak[0]
	var rv_at: Vector3 = leak[1]
	_reveal(team, lost, f, rv_at)
	var intel = PrisonerIntel.of(game)
	if intel != null:
		intel.taken_in(team, lost, base_at, int(amount), who, rv_at, REVEAL_R, REVEAL_S)
	var net = NetPens.of(game)
	if net != null:
		net.ev_taken_in(team, lost, base_at, int(amount), who, rv_at, REVEAL_R, REVEAL_S)



func _paper_bounty(w: int) -> float:
	var cg = game.get("campaign")
	if cg == null or cg.get("war") == null:
		return 0.0
	var sy = cg.war.system("prisoners")
	if sy != null and sy.has_method("bounty_for"):
		return float(sy.bounty_for(w))
	return 0.0





func _leak_target(lost: int, from: Vector3) -> Array:
	var sup = game.get("supply")
	var cfg = game.get("cfg")
	if sup != null and is_instance_valid(sup) and cfg != null and cfg.has_supply_economy():
		for f in sup.fobs:
			if is_instance_valid(f) and f.team == lost and f.built and f.hp > 0.0\
			and sup.has_method("is_main_fob") and sup.is_main_fob(f):
				return [f, f.global_position]
	var near = _nearest_live_base(lost, from)
	if near != null:
		return [near, near.global_position]
	var at: Vector3 = sur.pens._rear_of(lost, from) if sur.pens != null else game._home(lost)
	return [null, _inside(at)]





func _reveal(team: int, lost: int, f, at: Vector3) -> void :
	if f != null and is_instance_valid(f):
		RtsRadar.report_fob(f, team)
	var rc = game.get("rts_commander")
	if rc == null or not is_instance_valid(rc) or not rc.has_method("_pic"):
		return
	if game.has_method("human_team") and bool(game.human_team(team)):
		return
	var pic = rc._pic(team)
	if pic == null:
		return
	if f != null and is_instance_valid(f) and f is Fob:
		pic.told_by_prisoner(&"base", {"base": f}, 1.0)
	var men: Array = []
	for o: Soldier in game.friends_near_into(lost, at, REVEAL_R, _buf):
		if not o.dead and not o.downed and not o.surrendered and not o.retired\
		and Surrender._flat(o.global_position, at) <= REVEAL_R:
			men.append(o)
	if not men.is_empty():
		pic.told_by_prisoner(&"men", {"men_list": men}, 1.0)




static func _team(t: int) -> String:
	return Game.TEAM_NAME[t % Game.TEAM_NAME.size()]


func _where(c: Surrender.Captive) -> String:
	if c.base != null and is_instance_valid(c.base):
		return "%s's %s" % [_team(c.walk_team), _base_name(c.base)]
	return "%s's rear at (%.0f, %.0f)" % [_team(c.walk_team), c.dest.x, c.dest.z]


static func _base_name(b) -> String:
	if b == null or not is_instance_valid(b):
		return "no base"
	var sup = b.get("net")
	if sup != null and is_instance_valid(sup) and sup.has_method("is_main_fob") and sup.is_main_fob(b):
		return "the main base"
	return "the base at (%.0f, %.0f)" % [b.global_position.x, b.global_position.z]
