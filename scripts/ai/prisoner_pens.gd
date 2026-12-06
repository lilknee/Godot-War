class_name PrisonerPens
extends RefCounted

































const PEN_R: = 40.0
const PEN_R_IN: = 30.0
const CLEAR_R: = 4.0

const PLANT_CLEAR: = 7.0

const SLOT_GAP: = 1.6
const ROW_N: = 4


const GUARD_EVERY: = 6
const GUARD_MAX: = 3
const GUARD_R: = 70.0
const EX_CAPTOR_COOL: = 60.0

const MOVING_COST: = 150.0

const FLANK: = 3.0


const ALERT_R: = 50.0
const RAID_R: = 15.0

const WINDOW: = 240.0
const WINDOW_OFFICER: = 120.0
const OFFICER_WORTH: = 5


const UNGUARDED_MAX: = 60.0
const KEEPERS_R: = 40.0

const VIEW_WAIT_MAX: = 120.0


const MERGE_R: = 12.0
const REAR_SHARE_R: = 60.0

const TICK: = 0.25
const SIGHT_R: = 60.0



const WORTH: = [1, 1, 2, 3, 4]
const WORTH_AIR: = [5, 5, 6, 8, 10]

const BOUNTY_SHARE: = 0.5

enum State{OPEN, MOVING}


enum Freed{RAID, BASE, LET_GO}


const FREED_QUIET: = 8.0

const SEAT_R: = 12.0


const ANSWER_HOLD: = 4.0




const TALK_AFTER: = 20.0
const ASK_FOR: = 12.0
const ASK_MAX: = 60.0


const LATE_R: = 8.0
const LATE_MAX: = 120.0





static var enabled: = not UserArgs.args.has("--nopens")


class Pen extends RefCounted:
	var id: = 0
	var team: = 0
	var base: Node = null
	var at: = Vector3.INF


	var front: = Vector3.FORWARD
	var field: = false
	var holds: = false


	var had_base: = false
	var members: Array = []
	var guards: Array = []

	var drafted: = {}
	var state: = State.OPEN
	var opened: = 0.0
	var leave_at: = INF
	var unguarded_t: = 0.0
	var view_wait: = 0.0

	var seen_t: = {}
	var seen_n: = {}
	var scratch: Surrender.Captive = null





var sur: Surrender:
	get:
		return _sur_w.get_ref() if _sur_w != null else null
var _sur_w: WeakRef = null
var game: Node = null
var pens: Array = []

var rear: Array = []
var handed: = 0
var to_rear: = 0
var freed_at_base: = 0
var bounty_paid: = 0.0


var notes: Array = []
var _note_n: = 0
var _next_id: = 1
var _t: = 0.0
var _buf: Array = []

var _cool: = {}

var _freed: = {}

var _late: Array = []

var _owed: Array = []

const OWED_FOR: = 8.0


func _init(in_sur: Surrender) -> void :
	_sur_w = weakref(in_sur)
	game = in_sur.game



func clear() -> void :
	for p in pens:
		for g in (p as Pen).guards:
			sur._free_guard(g)
	pens.clear()
	rear.clear()
	_cool.clear()
	_freed.clear()
	_late.clear()
	_owed.clear()
	handed = 0
	to_rear = 0
	freed_at_base = 0
	bounty_paid = 0.0
	notes.clear()
	_t = 0.0


static func penned(c: Surrender.Captive) -> bool:
	return c != null and (c.phase == Surrender.Phase.PEN or c.phase == Surrender.Phase.COLUMN)


static func worth_of(rec: ServiceRecord) -> int:
	if rec == null:
		return 1
	var g: = clampi(rec.grade, 0, 4)
	return int(WORTH_AIR[g]) if rec.trade == ServiceRecord.Trade.AIR else int(WORTH[g])


func held_by(team: int) -> int:
	var n: = 0
	for p in pens:
		if (p as Pen).team == team:
			n += (p as Pen).members.size()
	return n


func line() -> String:
	var n: = 0
	var g: = 0
	for p in pens:
		n += (p as Pen).members.size()
		g += (p as Pen).guards.size()
	return "[pens] pens=%d penned=%d guards=%d handed=%d rear=%d freed_at_base=%d bounty=%.0f" % [
		pens.size(), n, g, handed, to_rear, freed_at_base, bounty_paid]




func _campaign() -> bool:
	var cfg = game.get("cfg")
	return cfg != null and cfg.mode == MatchConfig.Mode.CAMPAIGN




func _holds_home(team: int) -> bool:
	var cfg = game.get("cfg")
	if cfg == null or team != 0:
		return false
	return cfg.mode == MatchConfig.Mode.SIEGE or game.get("survival") != null


func pen_for(team: int, from: Vector3) -> Pen:
	var base: = _nearest_base(team, from)
	var spot: = Vector3.INF
	var front: = Vector3.FORWARD
	var share: = MERGE_R
	var holds: = false
	if base != null:
		var r: = _spot_at_base(base, team, from)
		spot = r[0]
		front = r[1]
		share = PEN_R
	elif _holds_home(team):
		spot = sur._free(game._home(team))
		front = - game._inward(team) as Vector3
		share = REAR_SHARE_R
		holds = true
	else:
		var home: Vector3 = _rear_of(team, from)
		var v: = home - from
		v.y = 0.0
		var d: = v.length()
		spot = sur._free(home if d < Surrender.REAR_WALK else from + v / d * Surrender.REAR_WALK)
		front = - v / d if d > 0.01 else Vector3.FORWARD
		share = REAR_SHARE_R
	for p in pens:
		var pen: Pen = p


		if pen.team == team and pen.state == State.OPEN and pen.base == base\
		and ( not pen.had_base or is_instance_valid(pen.base))\
		and pen.at.distance_to(spot) < share:
			return pen
	var pen: = _open(team, spot, front, base, false)
	pen.holds = holds
	return pen





func _rear_of(team: int, from: Vector3) -> Vector3:
	if _campaign():
		var cg = game.get("campaign")
		if cg != null and int(cg.live) >= 0 and cg.get("war") != null:
			var w = cg.war
			var at: Vector2 = cg.front.front_of(cg.live, from)
			var f: Dictionary = w.nearest_fob(team, at, true)
			if f.is_empty() and w.logistics != null:
				f = w.logistics.main_of(team)
			if not f.is_empty():
				return cg.front.local_of(cg.live, f.pos)
	return game._home(team)


func field_pen(c: Surrender.Captive) -> Pen:
	var team: int = c.captor.team if c.captor != null else (int(c.pen.team) if c.pen != null else 1 - c.man.team)
	var spot: = sur._free(c.man.global_position)
	for p in pens:
		var pen: Pen = p
		if pen.team == team and pen.state == State.OPEN and pen.at.distance_to(spot) < MERGE_R:
			return pen
	var f: = game._inward(team) as Vector3
	return _open(team, spot, - f if f.length_squared() > 0.01 else Vector3.FORWARD, null, true)


func _open(team: int, spot: Vector3, front: Vector3, base: Node, field: bool) -> Pen:
	var pen: = Pen.new()
	pen.id = _next_id
	_next_id += 1
	pen.team = team
	pen.base = base
	pen.had_base = base != null
	pen.at = spot
	pen.front = front.normalized() if front.length_squared() > 0.0001 else Vector3.FORWARD
	pen.field = field
	pen.opened = sur._clock
	pen.scratch = Surrender.Captive.new()
	pens.append(pen)
	print("[pens] %s opened a pen at (%.0f, %.0f)%s" % [Game.TEAM_NAME[team % Game.TEAM_NAME.size()], 
		spot.x, spot.z, " in the field" if field else (" by a base" if base != null else " behind its line")])
	return pen


func _nearest_base(team: int, from: Vector3) -> Node:
	var cfg = game.get("cfg")
	var sup = game.get("supply")
	if sup == null or not is_instance_valid(sup) or cfg == null or not cfg.has_supply_economy():
		return null
	var best: Node = null
	var bd: = INF
	for f in sup.fobs:
		if not is_instance_valid(f) or f.team != team or not f.built:
			continue
		var d: float = (f.global_position as Vector3).distance_to(from)
		if d < bd:
			bd = d
			best = f
	return best





func _spot_at_base(base: Node, team: int, from: Vector3) -> Array:
	var fp: Vector3 = base.global_position
	var away: = fp - from
	away.y = 0.0
	away = away.normalized() if away.length_squared() > 0.01 else - (game._inward(team) as Vector3)
	var arena = game.get("arena")
	var sup = game.get("supply")
	var tr = game.get("trench")
	var apron: = Rect2()
	if base.has_method("traffic_rect"):
		apron = (base.traffic_rect() as Rect2).grow(3.0)
	var best: = Vector3.INF
	for ring in [PEN_R, PEN_R_IN]:
		for k in [0, 1, -1, 2, -2, 3, -3, 4, -4, 5, -5, 6]:
			var dir: = away.rotated(Vector3.UP, float(k) * PI / 6.0)
			var p: = fp + dir * float(ring)
			var p2: = Vector2(p.x, p.z)
			if arena != null and arena.has_method("building_at") and arena.building_at(p, CLEAR_R) != null:
				continue
			if apron.size != Vector2.ZERO and apron.has_point(p2):
				continue
			if sup != null and is_instance_valid(sup) and sup.has_method("rect_clear_of_supply_roads")\
			and not sup.rect_clear_of_supply_roads(Rect2(p2 - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), CLEAR_R):
				continue
			var on_work: = false
			if sup != null and is_instance_valid(sup):
				for fac in sup.facilities:
					if is_instance_valid(fac) and (fac.footprint_rect() as Rect2).grow(CLEAR_R).has_point(p2):
						on_work = true
						break
			if on_work:
				continue
			if tr != null and tr.get("runs") != null and tr.runs.contains(p):
				continue


			if arena != null and arena.get("growth") != null and arena.growth.planted_near(p, PLANT_CLEAR):
				continue
			best = p
			break
		if best != Vector3.INF:
			break
	if best == Vector3.INF:
		best = fp + away * PEN_R
	best = sur._free(best)
	var front: = fp - best
	front.y = 0.0
	return [best, front.normalized() if front.length_squared() > 0.01 else - away]






func hand_in(c: Surrender.Captive, pen: Pen) -> void :
	var m: = c.man
	var cap: = c.captor
	if pen.state != State.OPEN or not pens.has(pen):
		pen = pen_for(pen.team, m.global_position)
	c.pen = pen
	pen.members.append(c)
	c.phase = Surrender.Phase.PEN
	m.penned = true
	c.t = 0.0
	c.leg_to = Vector3.INF
	c.goal = Vector3.INF
	var w: = worth_of(m.record)
	var window: = _window(w)
	pen.leave_at = minf(pen.leave_at, sur._clock + window)
	handed += 1
	m.set_meta(&"pow_by", pen.team)
	m.set_meta(&"pow_fob", int(pen.base.get_meta(&"campaign_fob"))\
	if pen.base != null and is_instance_valid(pen.base) and pen.base.has_meta(&"campaign_fob") else -1)
	if _campaign():
		var cg = game.get("campaign")
		if cg != null and cg.get("war") != null:
			m.set_meta(&"pow_leave", float(cg.war.clock) + window)

	if cap != null and is_instance_valid(cap):
		cap.end_station()
		cap.halt()
		if not pen.guards.has(cap):
			sur._free_guard(cap)
			_cool[cap.get_instance_id()] = sur._clock
	c.captor = null
	m.captor = null
	_pay(pen, m, w)
	_seat_captors(pen)
	print("[pens] %s %s handed in at the pen (%d held, leaves in %.0f s)" % [Surrender._side(m), 
		SoldierClass.TAG[m.cls.kind], pen.members.size(), maxf(pen.leave_at - sur._clock, 0.0)])


func _window(worth: int) -> float:
	if _campaign():
		return CampaignPrisoners.WINDOW_OFFICER if worth >= OFFICER_WORTH else CampaignPrisoners.WINDOW
	return WINDOW_OFFICER if worth >= OFFICER_WORTH else WINDOW


func _guards_wanted(pen: Pen) -> int:
	return clampi(ceili(float(pen.members.size()) / float(GUARD_EVERY)), 1, GUARD_MAX)





func _seat_captors(pen: Pen) -> void :


	var at: Array = []
	for g in pen.guards:
		if g != null and is_instance_valid(g) and Surrender._flat(g.global_position, pen.at) <= SEAT_R:
			at.append(g)
	var n: = at.size()
	for i in pen.members.size():
		var c: Surrender.Captive = pen.members[i]
		c.captor = at[i % n] if n > 0 else null
	for i in pen.guards.size():
		var g: Soldier = pen.guards[i]
		if g != null and is_instance_valid(g) and not pen.members.is_empty():
			g.guarding = (pen.members[i % pen.members.size()] as Surrender.Captive).man





func busy() -> bool:
	return not pens.is_empty() or not _freed.is_empty() or not _late.is_empty()\
	or not _owed.is_empty()


func tick(delta: float) -> void :
	if not busy():
		return
	_t += delta
	if _t < TICK:
		return
	var dt: = _t
	_t = 0.0
	if not _freed.is_empty():
		_flush_freed()
	if not _late.is_empty():
		_tick_late()
	if not _owed.is_empty():
		_tick_owed()
	for i in range(pens.size() - 1, -1, -1):
		var pen: Pen = pens[i]
		_tick_pen(pen, dt)
		if pen.members.is_empty() and not _expected(pen):
			for g in pen.guards:
				sur._free_guard(g)
			pen.guards.clear()
			pens.remove_at(i)


func _expected(pen: Pen) -> bool:
	for c in sur.captives:
		if (c as Surrender.Captive).pen == pen and not (c as Surrender.Captive).done\
		and not penned(c):
			return true
	return false


func _tick_pen(pen: Pen, dt: float) -> void :
	for i in range(pen.members.size() - 1, -1, -1):
		var c: Surrender.Captive = pen.members[i]
		if c.done or not penned(c) or c.man == null or not is_instance_valid(c.man):
			pen.members.remove_at(i)
	_note_seen(pen)
	if pen.members.is_empty():


		pen.leave_at = INF
		pen.view_wait = 0.0
		pen.unguarded_t = 0.0
		if not pen.guards.is_empty():
			for g in pen.guards:
				if g != null and is_instance_valid(g):
					sur._free_guard(g)
			pen.guards.clear()
			pen.drafted.clear()
		return

	if pen.had_base:
		var b = pen.base
		if not is_instance_valid(b) or b.team != pen.team or b.get("hp") != null and float(b.hp) <= 0.0\
		or b.has_method("being_taken_by") and _taker_of(b) >= 0:
			_free_all(pen, "their base was taken")
			return
	var changed: = false
	for i in range(pen.guards.size() - 1, -1, -1):
		var g = pen.guards[i]
		var gone: bool = g == null or not is_instance_valid(g) or g.dead or g.downed or g.retired\
		or g.surrendered or g.blast_helpless() or g.team != pen.team

		if not gone and g.brain != null and is_instance_valid(g.brain) and g.brain._obeying()\
		and g.brain.order_at != pen.drafted.get(g.get_instance_id(), Vector3.INF):
			gone = true
		if gone:
			if g != null and is_instance_valid(g) and not g.dead:
				sur._free_guard(g)
			if g != null:
				pen.drafted.erase(g.get_instance_id())
			pen.guards.remove_at(i)
			changed = true
	var want: = _guards_wanted(pen)
	while pen.guards.size() > want:
		var g: Soldier = pen.guards.pop_back()
		pen.drafted.erase(g.get_instance_id())
		sur._free_guard(g)
		changed = true


	if pen.guards.size() < want and not _raid_on(pen) and _draft(pen):
		changed = true
	if changed:
		_seat_captors(pen)
	_post_guards(pen, dt)
	_seat_captors(pen)
	_question(pen)
	if pen.guards.is_empty():
		pen.unguarded_t += dt
		if pen.field and pen.unguarded_t >= UNGUARDED_MAX and not _keepers_near(pen):
			_let_go(pen, "nobody of theirs came back for them")
			return
	else:
		pen.unguarded_t = 0.0


	if pen.holds:


		var sv = game.get("survival")
		if sv == null or int(sv.get("phase")) != Survival.Phase.BUILD or _raid_on(pen):
			return
		if _in_view(pen.at) and pen.view_wait < VIEW_WAIT_MAX:
			pen.view_wait += dt
			return
		for c in pen.members.duplicate():
			_send_to_rear(pen, c)
		return
	if sur._clock < pen.leave_at or _raid_on(pen):
		return
	if _in_view(pen.at) and pen.view_wait < VIEW_WAIT_MAX:
		pen.view_wait += dt
		return
	for c in pen.members.duplicate():
		_send_to_rear(pen, c)



func _taker_of(b) -> int:
	for t in range(Game.TEAM_NAME.size()):
		if t != b.team and b.being_taken_by(t):
			return t
	return -1



func _raid_on(pen: Pen) -> bool:
	if sur._danger_near(pen.team, pen.at, RAID_R) != Vector3.INF:
		return true
	for g in pen.guards:
		if sur._under_fire(g, false) != Vector3.INF:
			return true
	return false




func _draft(pen: Pen) -> bool:
	var best: Soldier = null
	var bs: = INF
	for o: Soldier in game.friends_near_into(pen.team, pen.at, GUARD_R, _buf):
		if pen.guards.has(o) or not _can_draft(o):
			continue
		var s: = o.global_position.distance_to(pen.at)
		if Surrender._leads(o):
			s += Surrender.LEADER_LAST
		if _on_the_move(o):
			s += MOVING_COST
		if s < bs:
			bs = s
			best = o
	if best == null:
		return false
	pen.guards.append(best)
	pen.drafted[best.get_instance_id()] = best.brain.order_at
	if best.brain.squad != null:
		sur._room.erase(best.brain.squad)
	best.brain.lend_body()
	best.set_guard_gait()
	print("[pens] %s %s stands guard over the pen" % [Surrender._side(best), SoldierClass.TAG[best.cls.kind]])
	return true


func _can_draft(o: Soldier) -> bool:
	if o.dead or o.downed or o.surrendered or o.retired or o.guarding != null or o.selected:
		return false
	if float(_cool.get(o.get_instance_id(), - INF)) > sur._clock - EX_CAPTOR_COOL:
		return false
	if o.in_melee or o.carrier != null or o.blast_helpless() or o.stowed() or o.throwing or o.digging:
		return false
	var b = o.brain
	if b == null or not is_instance_valid(b) or b.suspended or b._obeying():
		return false
	var k: int = o.cls.kind
	if k == SoldierClass.Kind.DRONE or k == SoldierClass.Kind.MORTAR or k == SoldierClass.Kind.MORTAR_AMMO:
		return false


	var st: int = b.state
	if st == SoldierBrain.State.RESCUE_GO or st == SoldierBrain.State.RESCUE_DRAG\
	or st == SoldierBrain.State.RESCUE_HEAL or st == SoldierBrain.State.ESCORT\
	or st == SoldierBrain.State.CREW_UP or st == SoldierBrain.State.REPAIR\
	or st == SoldierBrain.State.HAND_UP or st == SoldierBrain.State.ROPE\
	or st == SoldierBrain.State.RESUPPLY or st == SoldierBrain.State.DRAW_AMMO\
	or st == SoldierBrain.State.FETCH_CRATE or st == SoldierBrain.State.DEPLOY_CRATE:
		return false
	if sur._under_fire(o, false) != Vector3.INF:
		return false
	return true




func _on_the_move(o: Soldier) -> bool:
	var sq = o.brain.squad if o.brain != null else null
	if sq == null or not is_instance_valid(sq):
		return false
	var cmd = sq.get("cmd")
	return cmd != null and (int(cmd) == Squad.Cmd.ASSAULT or int(cmd) == Squad.Cmd.MOVE)


func _keepers_near(pen: Pen) -> bool:


	for o: Soldier in game.friends_near_into(pen.team, pen.at, KEEPERS_R, _buf):
		if not o.dead and not o.downed and not o.surrendered and not o.retired and not o.stowed()\
		and Surrender._flat(o.global_position, pen.at) <= KEEPERS_R:
			return true
	return false


func _let_go(pen: Pen, why: String) -> void :
	print("[pens] %s's pen let go: %s" % [Game.TEAM_NAME[pen.team % Game.TEAM_NAME.size()], why])
	for c in pen.members.duplicate():
		note_freed(pen, (c as Surrender.Captive).man, null, Freed.LET_GO)
		sur._end(c, true)
	pen.members.clear()


func _free_all(pen: Pen, why: String) -> void :
	print("[pens] %s's pen freed: %s" % [Game.TEAM_NAME[pen.team % Game.TEAM_NAME.size()], why])
	freed_at_base += pen.members.size()
	for c in pen.members.duplicate():
		sur.rescued += 1
		note_freed(pen, (c as Surrender.Captive).man, null, Freed.BASE)
		sur._end(c, true)
	pen.members.clear()





func note_freed(pen: Pen, m: Soldier, by: Soldier, how: int) -> void :
	if pen == null or m == null or not is_instance_valid(m):
		return
	var key: = "%d:%d" % [pen.id, how]
	var e: Dictionary = _freed.get(key, {})
	if e.is_empty():
		e = {"how": how, "holder": pen.team, "side": m.team, "n": 0, "name": "", "who": null, 
			"pen": pen.id}
		_freed[key] = e
	e.n = int(e.n) + 1
	e.name = m.record.short_name() if m.record != null else String(SoldierClass.TAG[m.cls.kind])
	if by != null and is_instance_valid(by):
		e.who = by
	e.t = sur._clock




func _flush_freed() -> void :
	for key in _freed.keys():
		var e: Dictionary = _freed[key]

		var pid: = int(e.get("pen", -1))
		if _holds_anyone(pid) and (sur._clock - float(e.t) < FREED_QUIET or _fight_at(pid)):
			continue
		_freed.erase(key)
		var n: = int(e.n)
		var men: String = String(e.name) if n == 1 else "%d OF OURS" % n
		var pris: String = "1 PRISONER" if n == 1 else "%d PRISONERS" % n
		match int(e.how):
			Freed.RAID:
				_note(int(e.side), "%s CUT LOOSE FROM THEIR PEN" % men, 0)
				_note(int(e.holder), "OUR PEN RAIDED  ·  %s FREED" % pris, 2)
				_line(e.who, &"pen_freed")
			Freed.BASE:
				_note(int(e.side), "%s FREED WITH THEIR BASE" % men, 0)
				_note(int(e.holder), "PEN LOST WITH THE BASE  ·  %s FREE" % pris, 2)
			Freed.LET_GO:
				_note(int(e.side), "%s LET GO  ·  NOBODY ON GUARD" % men, 0)
				_note(int(e.holder), "%s LET GO  ·  NOBODY ON GUARD" % pris, 2)



func _fight_at(id: int) -> bool:
	for p in pens:
		if (p as Pen).id == id:
			return _raid_on(p)
	return false



func _holds_anyone(id: int) -> bool:
	for p in pens:
		var pen: Pen = p
		if pen.id != id:
			continue
		for c in pen.members:
			if not (c as Surrender.Captive).done:
				return true
	return false






func _question(pen: Pen) -> void :
	var asking: = {}
	var it = game.get("interrogation") if Interrogation.enabled else null
	for c in pen.members:
		var cap: Surrender.Captive = c
		var m: = cap.man
		if m == null or not is_instance_valid(m) or m.captor == null:
			continue
		var held_for: = sur._clock - cap.ask_t
		var tk = it.talk_of(m) if it != null else null
		var answered: bool = (tk != null and tk.pen_done) or (it == null and held_for >= ASK_FOR)
		if answered and cap.answered_t < 0.0:
			cap.answered_t = sur._clock
		var over: bool = answered and sur._clock - cap.answered_t >= ANSWER_HOLD
		if not is_instance_valid(m.captor) or not pen.guards.has(m.captor) or over\
		or held_for >= ASK_MAX:
			if is_instance_valid(m.captor) and pen.guards.has(m.captor):
				cap.asked = true
			m.captor = null
			continue
		asking[m.captor.get_instance_id()] = true
	for g in pen.guards:
		if g == null or not is_instance_valid(g) or asking.has(g.get_instance_id()):
			continue
		for c in pen.members:
			var cap: Surrender.Captive = c
			if not cap.asked and not cap.done and cap.man.captor == null and cap.t >= TALK_AFTER:
				cap.man.captor = g
				cap.ask_t = sur._clock
				break




func _tick_late() -> void :
	for i in range(_late.size() - 1, -1, -1):
		var e: Dictionary = _late[i]
		var who = e.who
		if who == null or not is_instance_valid(who) or who.dead or who.downed or who.surrendered\
		or sur._clock - float(e.t) > LATE_MAX:
			_late.remove_at(i)
			continue
		if Surrender._flat(who.global_position, e.at) <= LATE_R:
			_late.remove_at(i)
			_line(who, &"pen_empty")




func _line(who, bank: StringName) -> void :
	var talk = game.get("squad_talk")
	if talk == null or who == null or not is_instance_valid(who):
		return
	if not talk.pen_line(who, bank):
		_owed.append({"who": who, "bank": bank, "until": sur._clock + OWED_FOR})


func _tick_owed() -> void :
	var talk = game.get("squad_talk")
	for i in range(_owed.size() - 1, -1, -1):
		var e: Dictionary = _owed[i]
		var who = e.who
		if talk == null or who == null or not is_instance_valid(who) or who.dead\
		or sur._clock > float(e.until) or talk.pen_line(who, e.bank):
			_owed.remove_at(i)



func _post_guards(pen: Pen, dt: float) -> void :
	var n: = pen.guards.size()
	if n == 0:
		return
	var right: = pen.front.cross(Vector3.UP).normalized()
	var half: = float(ROW_N) * SLOT_GAP * 0.5 + FLANK
	var threat: = sur._danger_near(pen.team, pen.at, ALERT_R)
	for i in n:
		var g: Soldier = pen.guards[i]
		var side: = 1.0 if i % 2 == 0 else -1.0
		var back: = - pen.front * (SLOT_GAP * float(i / 2))
		var post: = sur._free(pen.at + right * side * half + back)
		var out: = right * side
		var d: = Surrender._flat(g.global_position, post)
		if d > 1.2:
			if not g.is_moving():
				var p: = sur._path(g.global_position, post, pen.scratch, g)
				if not p.is_empty():
					g.follow(p, GaitAnim.GUARD_SPEED / maxf(g.cls.move_scale, 0.3))
			continue
		g.halt()
		if threat != Vector3.INF:
			var to: = threat - g.global_position
			to.y = 0.0
			if to.length_squared() > 0.01:
				g.face(to)
			g.aim(threat + Vector3.UP * 1.2, dt, true)
		else:
			g.face(out)
			if g.aiming:
				g.stop_aiming()




func slot_of(pen: Pen, k: int) -> Vector3:
	var right: = pen.front.cross(Vector3.UP).normalized()
	var row: = k / ROW_N
	var col: = k % ROW_N
	var jx: = sin(float(k) * 12.9898 + 1.3) * 0.35
	var jz: = cos(float(k) * 78.233 + 0.7) * 0.35
	var p: = pen.at + right * ((float(col) - float(ROW_N - 1) * 0.5) * SLOT_GAP + jx\
	+ (0.5 * SLOT_GAP if row % 2 == 1 else 0.0)) - pen.front * (float(row) * SLOT_GAP + jz)
	return sur._free(p)


func tick_member(c: Surrender.Captive, _delta: float) -> void :
	var pen: = pen_of(c)
	var m: = c.man
	if pen == null:
		c.phase = Surrender.Phase.HANDS_UP
		c.captor = null
		m.captor = null
		m.penned = false
		m.set_stance(0.0)
		return
	var k: = pen.members.find(c)
	var slot: = slot_of(pen, maxi(k, 0))
	var d: = Surrender._flat(m.global_position, slot)

	if d > 0.5 and c.t < 10.0:
		m.set_stance(0.0)
		if not m.is_moving() or c.goal.distance_to(slot) > 0.4:
			m.follow(PackedVector3Array([slot]), GaitAnim.GUARD_SPEED / maxf(m.cls.move_scale, 0.3))
			c.goal = slot
	else:
		m.halt()
		m.set_stance(1.0)
		m.face(pen.front.rotated(Vector3.UP, sin(float(k) * 3.7) * 0.25))


func pen_of(c: Surrender.Captive) -> Pen:
	for p in pens:
		if (p as Pen).members.has(c):
			return p
	return null




func _send_to_rear(pen: Pen, c: Surrender.Captive) -> void :
	var m: = c.man



	var f: = c.freer
	if f != null and is_instance_valid(f) and not f.dead and not c.freeing and m != null\
	and is_instance_valid(m):
		_late.append({"who": f, "at": m.global_position, "t": sur._clock})
		c.freer = null
		c.freer_at = Vector3.INF
	pen.members.erase(c)
	retire(c, pen.team, true)







func retire(c: Surrender.Captive, holder: int, say: bool) -> void :
	var m: = c.man
	c.done = true
	c.captor = null
	if m == null or not is_instance_valid(m):
		return
	m.captor = null
	var rec: ServiceRecord = m.record
	var w: = worth_of(rec)
	rear.append({"name": rec.short_name() if rec != null else SoldierClass.TAG[m.cls.kind], 
		"rank": rec.title(true) if rec != null else "", "worth": w, "team": m.team, "holder": holder, 
		"cls": m.cls.kind, "t": sur._clock, "rec": rec})
	to_rear += 1
	if say:
		print("[pens] %s %s%s reached %s's rear (worth %d)" % [Surrender._side(m), 
			SoldierClass.TAG[m.cls.kind], (" " + rec.short_name()) if rec != null else "", 
			Game.TEAM_NAME[holder % Game.TEAM_NAME.size()], w])
	m.set_meta(&"pow_by", holder)
	m.set_meta(&"pow_rear", true)
	game.unhook_soldier(m)
	m.vanish()






func _pay(pen: Pen, m: Soldier, w: int) -> void :
	var who: String = m.record.short_name() if m.record != null else SoldierClass.TAG[m.cls.kind]
	var before: float = _balance(m.team)
	var amount: = pay_to(pen.team, m, w)
	if amount <= 0.0:
		return
	var take: = minf(amount, before)
	_note(pen.team, "+%d SUPPLY  ·  %s TAKEN" % [int(amount), who], 0)
	_note(m.team, "-%d SUPPLY  ·  %s IN THEIR PEN" % [int(take), who], 2)








func pay_to(holder: int, m: Soldier, w: int, to_force: = -1) -> float:
	if m.has_meta(&"pow_paid") or _campaign():
		return 0.0
	var cfg = game.get("cfg")
	var sup = game.get("supply")
	if sup == null or not is_instance_valid(sup) or cfg == null or not cfg.has_supply_economy():
		return 0.0
	var amount: = roundf(sup.unit_price(holder, CommandLayer.Tool.RIFLEMAN) * BOUNTY_SHARE * float(w))
	if amount <= 0.0:
		return 0.0
	m.set_meta(&"pow_paid", true)
	sup.credit(holder, amount, to_force if to_force >= 0 else SupplyNet.SIDE)
	var take: = minf(amount, sup.balance(m.team, int(m.force)))
	if take > 0.0:
		sup.spend(m.team, take, int(m.force))
	bounty_paid += amount
	return amount


func _balance(team: int) -> float:
	var sup = game.get("supply")
	if sup == null or not is_instance_valid(sup):
		return 0.0
	return float(sup.balance(team))




func note_line(team: int, text: String, kind: int) -> void :
	_note(team, text, kind)



func _note(team: int, text: String, kind: int) -> void :
	var b = Veterancy.book(game)
	if b != null:
		b.note(team, text, kind)
	_note_n += 1
	notes.append({"n": _note_n, "team": team, "text": text, "kind": kind})
	while notes.size() > NetPens.NOTES:
		notes.pop_front()






func _note_seen(pen: Pen) -> void :
	for t in range(Game.TEAM_NAME.size()):
		if t == pen.team:
			continue
		var sees: = false
		for o: Soldier in game.friends_near_into(t, pen.at, SIGHT_R, _buf):
			if not o.dead and not o.downed and not o.surrendered and not o.retired and not o.stowed():
				sees = true
				break
		if sees:
			pen.seen_t[t] = sur._clock
			pen.seen_n[t] = pen.members.size()





func view(team: int) -> Array:

	if Net.puppet():
		return NetPens.view(game, team)
	var out: Array = []
	var sh = game.get("shroud")
	for p in pens:
		var pen: Pen = p
		if pen.members.is_empty():
			continue
		if pen.team == team:
			out.append({"at": pen.at, "n": pen.members.size(), "own": true, "moving": false, 
				"left": maxf(pen.leave_at - sur._clock, 0.0) if not pen.holds else 0.0, 
				"holds": pen.holds, "fight": _raid_on(pen)})
			continue
		var no_fog: bool = sh == null or not is_instance_valid(sh)
		if no_fog:
			out.append({"at": pen.at, "n": pen.members.size(), "own": false, "moving": false, 
				"stale": false, "ago": 0.0})
			continue


		if not pen.seen_t.has(team) or sh.explored_at(pen.at) < FogOfWar.EXPLORED_SHOW:
			continue
		var ago: float = sur._clock - float(pen.seen_t[team])
		out.append({"at": pen.at, "n": int(pen.seen_n.get(team, 0)), "own": false, 
			"moving": false, "stale": ago > 3.0 and ago > WINDOW, "ago": ago})
	return out



func _in_view(p: Vector3) -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var vp = game.get_viewport()
	var cam: Camera3D = vp.get_camera_3d() if vp != null else null
	if cam == null or cam.is_position_behind(p):
		return false
	var q: = cam.unproject_position(p)
	return (vp.get_visible_rect() as Rect2).grow(40.0).has_point(q)
