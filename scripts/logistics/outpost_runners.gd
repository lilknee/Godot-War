class_name OutpostRunners
extends RefCounted



























































const CT: = preload("res://scripts/units/carry_take.gd")
const CB: = preload("res://scripts/units/carry_body.gd")

static var on: bool = not UserArgs.args.has("--nooutpostrunners")

const MAX_MEN: = 3

const MEN_COST: = 1
const ENLIST_RETRY: = 2.0

const DIG_HANDS: = 8.0

const KEEP_BASE: = 4.0
const KEEP_POST: = 2.0

const SUPPLY_PER_M: = 0.083

const PICK_D: = 2.2
const LANE: = 1.9

const LAND_OUT: = 1.25
const LAND_BACK: = 0.585

const ALERT_R: = 55.0
const ALERT_NEAR: = 14.0


const FIGHT_R: = 32.0
const CALM_FOR: = 6.0

const SCARED: = 0.45

const GUARD_SIGHT: = 95.0
const GUARD_TURN: = 150.0
const ROUTE_EVERY: = 1.5
const ROUTE_CARRY: = 5.0
const STUCK_FOR: = 2.5
const STUCK_MAX: = 3

const LITTER_FOR: = 90.0

enum Act{IDLE, DIG_GO, DIG, BASE_GO, TURN, PICK_A, PICK_B, CARRY_GO, SET, DROP, RISE, GUARD_GO, GUARD, FIGHT, BACK_GO, 
	BACK_TURN, BUILD_GO, BUILD, BLOCK_GO, BLOCK}
const ACT_NAME: = ["IDLE", "TO DIG", "DIGGING", "TO BASE", "TURN", "PICK 1", "PICK 2", "CARRYING", "SET", "DOWN", "RISE", 
	"TO WATCH", "ON WATCH", "FIGHTING", "BACK FOR IT", "BACK TURN", "TO THE SITE", "BUILDING", "TO THE BLOCK", "AT THE BLOCK"]



class Man extends RefCounted:
	var brain: SoldierBrain = null
	var act: int = 0

	var t: = 0.0
	var goal: = Vector3.INF
	var route_t: = 0.0
	var stuck_t: = 0.0
	var stuck_n: = 0

	var carry: RefCounted = null

	var ammo: = 0
	var paid: = false

	var sid: = 0
	var sect: = -1

	var last: = Vector3.INF
	var still_t: = 0.0
	var watch_t: = 0.0
	var calm: = 0.0
	var trips: = 0

	var dropped: Array = []

	var dropped_dir: = Vector3.FORWARD

	var sight0: = -1.0

	var had: = PackedByteArray([0, 0])


var post: Outpost = null
var men: Array = []

var medics: RefCounted = null

var garrison: RefCounted = null

var aid: RefCounted = null

var shelter: OutpostShelter = null

var _owed: = 0
var _enlist_t: = 0.0

var _auto_due: = false
var _auto_done: = false
var _auto_t: = 0.0
var _squad: Squad = null
var _guard: Man = null
var _alert: = false

var _foe_d: = INF
var _think_t: = 0.0

var _ready: Array = [[], [], []]
var _landed: Array = []
var _landed_ammo: = 0

var _litter: Array = []
var _land_ok: = false
var _land_at: = Vector3.ZERO
var _land_dir: = Vector3.FORWARD
var _land_for: = 0

var delivered: = 0
var stores: = 0.0
var trips: = 0
var dug_work: = 0.0
var lost: = 0
var made: = 0


func _init(p: Outpost) -> void :
	post = p





func staked(_link: OutpostLink) -> void :
	if not _auto_done:
		_auto_due = true
		_auto_t = 0.0
	_free_ready()
	_land_ok = false



func dug_through(_link: OutpostLink) -> void :
	_land_ok = false
	for m: Man in men:
		if m.act == Act.DIG or m.act == Act.DIG_GO:
			_stop_dig(m)
			m.act = Act.IDLE
			m.goal = Vector3.INF

	if garrison != null and garrison.has_method("trench_through"):
		garrison.call("trench_through")



func tick(delta: float) -> void :
	if post == null or post.game == null:
		return

	PlankDuck.tick(post.game, delta)
	if not on or post.ruin or post.fob == null:
		return
	_reap()
	if _auto_due:
		_auto_t -= delta
		if _auto_t <= 0.0:
			_auto_t = ENLIST_RETRY
			if _pay():
				_auto_due = false
				_auto_done = true
				_owed += 1
	if _owed > 0:
		_enlist_t -= delta
		if _enlist_t <= 0.0:
			_enlist_t = ENLIST_RETRY
			if men.size() >= MAX_MEN:
				_owed = 0
			elif _spawn() != null:
				_owed -= 1
				_enlist_t = 0.8
	_think_t -= delta
	if _think_t <= 0.0:
		_think_t = 0.5
		_think()

		if post == null or post.runners != self or post.fob == null:
			return
	for m: Man in men:
		_tick_man(m, delta)
	_tidy(delta)
	if medics != null:
		medics.call("tick", delta)


	if medics != null:
		if aid == null:
			aid = (load("res://scripts/logistics/outpost_aid.gd") as GDScript).new(post)
		aid.call("tick", medics, delta)
	if garrison != null:
		garrison.call("tick", delta)
	if shelter == null and OutpostShelter.on:
		shelter = OutpostShelter.new(post, self)
	if shelter != null:
		shelter.tick(delta)



func shutdown() -> void :
	var g: Node = post.game if post != null else null
	if medics != null:
		medics.call("shutdown")
		medics.set("runners", null)
		medics = null
	if garrison != null:
		garrison.call("shutdown")
		garrison = null
	aid = null
	if shelter != null:
		shelter.shutdown()
		shelter = null
	for m: Man in men:
		if m.brain == null or not is_instance_valid(m.brain):
			continue
		var s: Soldier = m.brain.body
		if s != null and is_instance_valid(s):
			_stop_dig(m)
			_glasses(m, s, false)
			if m.carry != null:
				s.set(&"carry2", null)
		_free_pair(m.carry.call("give_up") if m.carry != null else [])
		m.carry = null
		_free_pair(m.dropped)
		m.dropped = []
		m.brain.suspended = false
		if g != null and is_instance_valid(g) and g.has_method("transfer_man") and g.has_method("_crew_squad")\
		and s != null and is_instance_valid(s) and not s.dead:
			var spare = g.call("_crew_squad", post.team)
			if spare != null and is_instance_valid(spare):
				g.call("transfer_man", m.brain, spare)
	men.clear()
	_guard = null
	_free_ready()
	_free_pair(_landed)
	_landed = []
	for e: Array in _litter:
		_free_pair(e[0])
	_litter.clear()
	if post != null:
		post.set(&"landed", 0)
	if _squad != null and is_instance_valid(_squad):
		var kept: = false
		for b in _squad.members:
			if b != null and is_instance_valid(b) and b.squad == _squad and b.body != null and is_instance_valid(b.body)\
			and not b.body.dead:
				kept = true
		if not kept:
			_squad.queue_free()
	_squad = null




func count() -> int:
	return men.size() + _owed + (1 if _auto_due else 0)



func can_buy() -> String:
	if not on:
		return "RUNNERS ARE OFF"
	if post == null or post.ruin or post.fob == null:
		return "THE OUTPOST IS LOST"
	if count() >= MAX_MEN:
		return "%d RUNNERS AT MOST" % MAX_MEN
	var l: = post.link
	if l == null or not l.fed():
		return "CUT OFF FROM ITS FOB"
	var net = post.game.get("supply")

	if net != null and MenCap.on() and not MenCap.room(net, post.team, 1):
		return MenCap.words(net, post.team)
	if net != null and not bool(net.has_men(post.team, MEN_COST, _force())):
		return "NO MANPOWER"
	return ""



func buy() -> bool:
	if can_buy() != "" or not _pay():
		return false
	_owed += 1
	_enlist_t = 0.0
	MenCap.forget(post.team)
	return true



func medevacs() -> RefCounted:
	if medics == null and post != null:
		var sc: GDScript = load("res://scripts/logistics/outpost_medics.gd") as GDScript
		if sc != null:
			medics = sc.new(post, self)
	return medics




func garrison_of() -> RefCounted:
	if garrison == null and post != null:
		var sc: GDScript = load("res://scripts/logistics/outpost_garrison.gd") as GDScript
		if sc != null:
			garrison = sc.new(post, self)
	return garrison



func watch() -> Soldier:
	if _guard == null or _guard.act != Act.GUARD or _guard.brain == null or not is_instance_valid(_guard.brain):
		return null
	return _guard.brain.body


func alert() -> bool:
	return _alert



func words() -> String:
	if men.is_empty():
		return "NO RUNNERS" if count() == 0 else "RUNNER COMING"
	var out: = "%d/%d RUNNERS" % [men.size(), MAX_MEN]
	for m: Man in men:
		out += " | " + String(ACT_NAME[m.act])
	if medics != null:
		out += "  " + str(medics.call("words"))
	return out



func squad() -> Squad:
	if _squad == null or not is_instance_valid(_squad):
		_squad = Squad.new()
		_squad.name = "PostSection"
		_squad.team = post.team
		_squad.game = post.game
		_squad.medical = true
		_squad.objective = post.centre
		post.game.add_child(_squad)
	return _squad




func _force() -> int:
	return int(post.fob.force) if post != null and post.fob != null and is_instance_valid(post.fob) else -1


func _pay() -> bool:
	var net = post.game.get("supply")
	if net == null:
		return true
	return bool(net.spend_men(post.team, MEN_COST, _force()))


func _tr() -> TrenchNet:
	return post.game.get("trench") as TrenchNet



func _base() -> Fob:
	var l: = post.link
	return l.to if l != null and l.fed() else null



func _root_base() -> Fob:
	var l0: = post.link
	if l0 != null and l0.has_method("base"):
		var far = l0.call("base")
		return far as Fob if far != null and is_instance_valid(far) and l0.fed() else null
	var f: = _base()
	var n: = 0
	while f != null and f.outpost != null and n < 6:
		n += 1
		var l: OutpostLink = f.outpost.link
		f = l.to if l != null and l.fed() else null
	return f


func _floor_y(q: Vector2) -> float:
	var tr: = _tr()
	if tr != null and tr.runs != null and tr.runs.sdf(q.x, q.y) < -0.3:
		return - TrenchNet.DEPTH
	return 0.0



func _spawn() -> SoldierBrain:
	var g: Node = post.game
	var base: = _root_base()
	if base == null or not g.has_method("_make_soldier") or not g.has_method("_attach_brain"):
		return null
	var at: = Vector3.INF
	var l: = post.link
	if l != null and l.to == base and l.length() > 6.0:
		var q: = l.point(0.9 + 1.1 * float(men.size()))
		at = Vector3(q.x, _floor_y(q), q.y)
	else:
		at = base.issue_point(post.centre) + Vector3(0.7 * float(men.size()), 0.0, 0.8)
	var facing: = post.centre - at
	facing.y = 0.0
	facing = facing.normalized() if facing.length_squared() > 0.001 else Vector3.FORWARD
	var names: Array = Game.TEAM_NAME
	var all: Array = g.get("soldiers")
	var id: = "%s_runner%d" % [str(names[post.team % names.size()]), all.size()]

	var was_force: int = SupplyNet.ordering_force
	if _force() >= 0:
		SupplyNet.ordering_force = _force()
	var s: Soldier = g.call("_make_soldier", post.team, id, at, facing, SoldierClass.make(SoldierClass.Kind.PORTER), false)
	SupplyNet.ordering_force = was_force
	if s == null:
		return null
	var sq: = squad()
	var brain: SoldierBrain = g.call("_attach_brain", s, sq)
	if brain == null:
		return null
	if sq.leader == null or not is_instance_valid(sq.leader):
		sq.leader = brain
	brain.lend_body()
	var m: = Man.new()
	m.brain = brain
	m.last = s.global_position
	men.append(m)
	made += 1
	return brain


func _reap() -> void :
	for i in range(men.size() - 1, -1, -1):
		var m: Man = men[i]
		var gone: = m.brain == null or not is_instance_valid(m.brain) or m.brain.body == null\
		or not is_instance_valid(m.brain.body)
		if not gone and not m.brain.body.dead:
			continue

		if m.carry != null:
			if not gone:
				var s: Soldier = m.brain.body
				m.carry.call("drop_now", s.global_position, - s.global_transform.basis.z)
				s.set(&"carry2", null)
			var pair: Array = m.carry.call("give_up")
			_litter.append([pair, LITTER_FOR])
			m.carry = null
		if not m.dropped.is_empty():
			_litter.append([m.dropped, LITTER_FOR])
			m.dropped = []
		if _guard == m:
			_guard = null
		men.remove_at(i)
		lost += 1




func _think() -> void :
	var g: Node = post.game

	var foe: = false
	_foe_d = INF
	if g.has_method("near"):
		var around: Array = g.call("near", post.centre, ALERT_R)
		for o in around:
			if o == null or not is_instance_valid(o):
				continue
			var e: Soldier = o
			if e.team == post.team or e.dead or e.downed or e.surrendered:
				continue
			var ed: = e.global_position.distance_to(post.centre)
			if ed <= ALERT_R:
				foe = true
				_foe_d = minf(_foe_d, ed)
	_alert = foe

	if _guard != null and not men.has(_guard):
		_guard = null
	if not post.built or men.size() < 2:
		_guard = null
	elif _guard == null:
		var best: Man = null
		var best_d: = INF
		for m: Man in men:
			if m.act != Act.IDLE:
				continue
			var d: float = m.brain.body.global_position.distance_to(post.centre)
			if d < best_d:
				best_d = d
				best = m
		if best != null and best_d < 30.0:
			_guard = best

	if _guard != null and _guard.act == Act.GUARD:
		var gs: Soldier = _guard.brain.body
		var busy: bool = (_alert and _guard.brain.get("_target") != null) or _guard.brain.suspended
		_glasses(_guard, gs, not busy)
	if shelter != null:
		shelter.think()


	OutpostFight.think(post)


func _glasses(m: Man, s: Soldier, up: bool) -> void :
	if s == null or not is_instance_valid(s):
		return
	if up:
		if m.sight0 < 0.0 and s.cls != null:
			m.sight0 = s.cls.sight_range
			s.cls.sight_range = maxf(s.cls.sight_range, GUARD_SIGHT)
		if not s.glassing:
			var fr: = Vector3(post.plan.front.x, 0.0, post.plan.front.y)
			s.set_glassing(post.centre + fr * 80.0, true)
	else:
		if s.glassing:
			s.set_glassing(s.global_position, false)



func _off_watch(m: Man, s: Soldier) -> void :
	_glasses(m, s, false)
	if m.sight0 >= 0.0 and s != null and is_instance_valid(s) and s.cls != null:
		s.cls.sight_range = m.sight0
	m.sight0 = -1.0




func _lend(m: Man) -> void :
	if not m.brain.suspended:
		m.brain.lend_body()


func _release(m: Man, hold: bool) -> void :
	if m.brain.suspended:
		m.brain.suspended = false
		if hold:
			m.brain.hold_here()


func _stop_dig(m: Man) -> void :
	if m.brain != null and is_instance_valid(m.brain) and m.brain.body != null and is_instance_valid(m.brain.body)\
	and m.brain.body.digging:
		m.brain.body.stop_dig()


func _go(m: Man, a: int) -> void :
	m.act = a
	m.t = 0.0
	m.goal = Vector3.INF
	m.stuck_t = 0.0
	m.stuck_n = 0


func _lane(m: Man) -> int:
	return clampi(men.find(m), 0, MAX_MEN - 1)


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _ahead(s: Soldier) -> Vector3:
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	return f.normalized() if f.length_squared() > 1e-06 else Vector3.FORWARD


func _tick_man(m: Man, delta: float) -> void :
	var b: = m.brain
	var s: Soldier = b.body
	m.t += delta
	var here: = s.global_position
	var moved: = _flat(here, m.last) if m.last != Vector3.INF else 0.0
	if moved > 1.5:
		moved = 0.0
	m.last = here
	if m.carry != null:
		m.carry.call("advance", delta, moved)
		var held: PackedByteArray = m.carry.get("held")
		for side in 2:
			if held[side] == 1 and m.had[side] == 0:
				_crate_sound(s.global_position, -9.0)
			m.had[side] = held[side]

		if Engine.get_frames_drawn() - int(m.carry.get("placed_frame")) > 20:
			m.carry.call("place_blind", here, _ahead(s))
		if not bool(m.carry.get("on")) and float(m.carry.get("w")) <= 0.0:
			if bool(m.carry.call("has_crates")):
				m.dropped = m.carry.call("give_up")
			s.set(&"carry2", null)
			m.carry = null
	if s.downed:
		if m.act != Act.FIGHT:
			_to_fight(m, s)
		m.calm = CALM_FOR
		return
	if m.act != Act.FIGHT and m.act != Act.GUARD and _must_fight(m, s):
		_to_fight(m, s)
	match m.act:
		Act.IDLE:
			_idle(m, s)
		Act.DIG_GO:
			_dig_go(m, s, delta)
		Act.DIG:
			_dig(m, s, delta)
		Act.BASE_GO:
			_base_go(m, s, delta)
		Act.TURN:
			_turn(m, s, delta)
		Act.PICK_A:
			s.face(m.dropped_dir, true)
			if m.carry == null:
				_go(m, Act.IDLE)
			elif bool(m.carry.call("upright")) and float(m.carry.get("t")) >= CT.upright(CT.Row.PICK_A) + 0.15:
				m.carry.call("pick_second")
				_go(m, Act.PICK_B)
		Act.PICK_B:
			if m.carry == null:
				_go(m, Act.IDLE)
			elif bool(m.carry.call("upright")) and float(m.carry.get("t")) >= CT.upright(CT.Row.PICK_B) + 0.1:
				m.carry.call("walk")
				_go(m, Act.CARRY_GO)
		Act.CARRY_GO:
			_carry_go(m, s, delta)
		Act.SET:
			_put(m, s)
		Act.DROP:
			_drop(m, s)
		Act.RISE:
			if m.carry == null or float(m.carry.get("w")) <= 0.02:
				if m.carry != null:
					s.set(&"carry2", null)
					m.carry = null
				_after_drop(m, s)
		Act.GUARD_GO:
			_guard_go(m, s, delta)
		Act.GUARD:
			m.watch_t += delta
			if _guard != m:
				_off_watch(m, s)
				_lend(m)
				_go(m, Act.IDLE)
		Act.FIGHT:
			_fight(m, s, delta)
		Act.BUILD_GO, Act.BUILD:
			_build(m, s, delta)
		Act.BLOCK_GO, Act.BLOCK:
			_block(m, s, delta)
		Act.BACK_GO:
			_back_go(m, s, delta)
		Act.BACK_TURN:
			if m.goal == Vector3.INF or _settle(m, s, m.goal, m.dropped_dir, delta):
				_pick_fallen(m, s)
		_:
			_go(m, Act.IDLE)



func _idle(m: Man, s: Soldier) -> void :
	var l: = post.link
	if l == null or l.sid == 0 or not l.fed():
		_release(m, true)
		return
	if not _dig_next().is_empty():
		_lend(m)
		m.sect = -1
		_go(m, Act.DIG_GO)
		return
	if not l.done():
		return
	if not post.built:

		var tr: = _tr()
		if tr != null and tr.works.has(post.fob.site_cell) and not (tr.works[post.fob.site_cell] as Dictionary).has("halt"):
			_lend(m)
			_go(m, Act.BUILD_GO)
		else:
			_release(m, true)
		return

	if _wants_block(m):
		_lend(m)
		_go(m, Act.BLOCK_GO)
		return
	_lend(m)
	if _guard == m:
		_go(m, Act.GUARD_GO)
		return
	_go(m, Act.BASE_GO)

	if s.digging:
		s.stop_dig()




func _next_section(st: TrenchNet.Stroke) -> int:
	for k in st.spans.size():
		if st.dug[k] == 0:
			return k
	return -1



func _dig_next() -> Array:
	var l: = post.link
	var st: TrenchNet.Stroke = l.stroke() if l != null else null
	if st != null:
		var k: = _next_section(st)
		if k >= 0:
			return [st, k]
	var tr: = _tr()
	if shelter != null and shelter.stroke != 0 and tr != null:
		var s2: TrenchNet.Stroke = tr.strokes.get(shelter.stroke)
		if s2 != null:
			var k2: = _next_section(s2)
			if k2 >= 0:
				return [s2, k2]
	return []



func _shelter_mid() -> Vector2:
	return shelter.centre - shelter.into * (TrenchBrush.width_of(OutpostLink.KIND) * 0.5 + FrontWorks.DUGOUT_SIZE.x * 0.5
		- OutpostShelter.BITE)




func _dig_stand(st: TrenchNet.Stroke, k: int, s: Soldier, lane: int) -> Vector3:
	if shelter != null and st.id == shelter.stroke:
		var dm: = _shelter_mid() + shelter.along * (0.8 * float(lane) - 0.4)
		return Vector3(dm.x, - TrenchNet.DEPTH, dm.y)
	var sp: Vector2 = st.spans[k]
	if k > 0 and st.dug[k - 1] == 1:
		var q: = TrenchBrush.point_at(st.line, st.arc, maxf(sp.x - 0.6 - 0.85 * float(lane), 0.2), 0.0)
		return Vector3(q.x, - TrenchNet.DEPTH, q.y)
	var p: Vector3 = _tr()._section_point(TrenchNet.section_key(st.id, k), lane, false, s.global_position)
	return p


func _dig_focus(st: TrenchNet.Stroke, k: int, s: Soldier, lane: int) -> Vector3:
	if shelter != null and st.id == shelter.stroke:
		var df: = _shelter_mid() + shelter.along * (0.8 * float(lane) - 0.4)\
		+ shelter.into * (TrenchBrush.width_of(OutpostLink.KIND) * 0.5 + 0.2)
		return Vector3(df.x, -0.28, df.y)
	var sp: Vector2 = st.spans[k]
	if k > 0 and st.dug[k - 1] == 1:
		var q: = TrenchBrush.point_at(st.line, st.arc, sp.x + 0.12, 0.0)
		return Vector3(q.x, -0.28, q.y)
	var p: Vector3 = _tr()._section_point(TrenchNet.section_key(st.id, k), lane, true, s.global_position)
	return p


func _dig_go(m: Man, s: Soldier, delta: float) -> void :
	var nx: = _dig_next()
	if nx.is_empty():
		_go(m, Act.IDLE)
		return
	var st: TrenchNet.Stroke = nx[0]
	var k: int = nx[1]
	m.sid = st.id
	m.sect = k
	var to: = _dig_stand(st, k, s, _lane(m))


	if s.global_position.y < -0.6 and to.y < -0.6 and _flat(s.global_position, to) < 7.0 and not s.traversing_trench():
		_lend(m)
		s.set_stance(1.0)
		if _flat(s.global_position, to) <= 0.75:
			_go(m, Act.DIG)
		elif m.goal.distance_to(to) > 0.4 or not s.is_moving():
			m.goal = to
			s.follow(PackedVector3Array([to]), Soldier.RUN_SPEED)
			s.route_goal = to
		return
	if _arrive(m, s, to, Soldier.RUN_SPEED * 0.8, 0.45, delta, ROUTE_EVERY):
		_go(m, Act.DIG)


func _dig(m: Man, s: Soldier, delta: float) -> void :
	var tr: = _tr()
	var st: TrenchNet.Stroke = tr.strokes.get(m.sid) if tr != null else null
	if st == null or m.sect < 0 or m.sect >= st.spans.size():
		_stop_dig(m)
		_go(m, Act.IDLE)
		return
	if st.dug[m.sect] == 1:
		_stop_dig(m)
		_go(m, Act.IDLE if _dig_next().is_empty() else Act.DIG_GO)
		return
	var key: = TrenchNet.section_key(st.id, m.sect)
	if not tr.works.has(key):
		return
	var lane: = _lane(m)
	if _flat(s.global_position, _dig_stand(st, m.sect, s, lane)) > 1.7:
		_stop_dig(m)
		_go(m, Act.DIG_GO)
		return
	if s.is_moving():
		s.halt()
	s.start_dig(_dig_focus(st, m.sect, s, lane))
	if s.digging:
		var amount: = delta * DIG_HANDS * float(tr.call("_work_rate")) / TrenchNet.DIG_TIME
		if tr.machine_work(key, amount):
			dug_work += amount




func _build(m: Man, s: Soldier, delta: float) -> void :
	var tr: = _tr()
	var f: = post.fob
	if post.built or tr == null or f == null or not tr.works.has(f.site_cell):
		_stop_dig(m)
		_go(m, Act.IDLE)
		return
	var work: Dictionary = tr.works[f.site_cell]
	if m.act == Act.BUILD_GO:
		var pts: Array = post.crew_points()
		if pts.is_empty():
			return
		var best: Vector3 = pts[0]
		for q: Vector3 in pts:
			if _flat(q, s.global_position) < _flat(best, s.global_position):
				best = q
		if _arrive(m, s, best, Soldier.RUN_SPEED * 0.8, 0.7, delta, ROUTE_EVERY):
			_go(m, Act.BUILD)
		return
	if s.is_moving():
		s.halt()
	var d: = post.centre - s.global_position
	d.y = 0.0
	s.start_dig(s.global_position + (d.normalized() if d.length_squared() > 0.01 else Vector3.FORWARD) * 1.1)
	if s.digging and not work.has("halt"):
		tr.machine_work(f.site_cell, delta * DIG_HANDS * float(work.get("speed", 1.0)) * float(tr.call("_work_rate"))
			/ TrenchNet.DIG_TIME)



func _wants_block(m: Man) -> bool:
	if _alert or not OutpostBlock.on:
		return false
	var bk: = OutpostBlock.of(post)
	if bk == null or not bk.wants_hands():
		return false
	for o: Man in men:
		if o != m and (o.act == Act.BLOCK_GO or o.act == Act.BLOCK):
			return false
	return true



func _block(m: Man, s: Soldier, delta: float) -> void :
	var bk: = OutpostBlock.of(post)
	if bk == null or not bk.wants_hands():
		_stop_dig(m)
		_go(m, Act.IDLE)
		return
	var stand: = bk.stand_at()
	if m.act == Act.BLOCK_GO:
		if _arrive(m, s, stand, Soldier.RUN_SPEED * 0.75, 0.45, delta, ROUTE_EVERY):
			_go(m, Act.BLOCK)
		return
	if _flat(s.global_position, stand) > 1.4:
		_stop_dig(m)
		_go(m, Act.BLOCK_GO)
		return
	if s.is_moving():
		s.halt()
	s.start_dig(bk.focus())
	if s.digging and bk.lay(delta):
		_stop_dig(m)
		_go(m, Act.IDLE)





func _trench_dir(d: float) -> Vector3:
	var l: = post.link
	if l == null or l.length() < 1.0:
		return Vector3.FORWARD
	var a: = l.point(d)
	var b: = l.point(d + 0.8)
	var v: = Vector3(b.x - a.x, 0.0, b.y - a.y)
	return v.normalized() if v.length_squared() > 1e-06 else Vector3.FORWARD




var _places: = PackedFloat32Array()
var _places_for: = 0


func _pick_d(lane: int) -> float:
	var l: = post.link
	if l == null:
		return PICK_D + LANE * float(lane)
	if _places_for != l.sid or _places.is_empty():
		_places_for = l.sid
		_places = PackedFloat32Array()
		var d: = PICK_D
		while d < l.length() - 6.0 and d < 34.0 and _places.size() < MAX_MEN:
			var a: = _trench_dir(d)
			var ok: = a.dot(_trench_dir(d + 0.7)) > 0.975 and a.dot(_trench_dir(d + 1.3)) > 0.95
			for pk: Vector2 in l.planks:
				if d > pk.x - 1.8 and d < pk.y + 0.8:
					ok = false
			if ok:
				_places.append(d)
				d += LANE
			else:
				d += 0.25
		while _places.size() < MAX_MEN:
			_places.append(PICK_D + LANE * float(_places.size()))
	return _places[clampi(lane, 0, _places.size() - 1)]


func _pick_stand(lane: int) -> Vector3:
	var q: = post.link.point(_pick_d(lane))
	return Vector3(q.x, - TrenchNet.DEPTH, q.y)


func _crate_mesh() -> Mesh:
	return Outpost.part("crate", HescoFob.style_of(post.fob))



func _holder() -> Node:
	return post.game



func _lay_ready(lane: int, at_once: = false) -> void :
	var l: = post.link
	if l == null or l.length() < _pick_d(lane) + 3.0:
		return
	var mesh: = _crate_mesh()
	if mesh == null:
		return
	var spots: Array[Transform3D] = CB.pick_spots(_pick_stand(lane), _trench_dir(_pick_d(lane)))
	var pair: Array = []
	for side in 2:
		var c: MeshInstance3D = CB.make_crate(_holder(), mesh)
		c.global_transform = spots[side]
		pair.append(c)
	_ready[lane] = pair

	if not at_once and _seen(_pick_stand(lane)):
		for c: MeshInstance3D in pair:
			var down: = c.global_transform
			c.global_transform = Transform3D(down.basis, down.origin + Vector3.UP * LOWER_FROM)
			_lowering.append([c, down, 0.0])



const LOWER_FROM: = 1.35
const LOWER_T: = 1.7
var _lowering: Array = []


func _lower_tick(delta: float) -> void :
	for i in range(_lowering.size() - 1, -1, -1):
		var e: Array = _lowering[i]
		var c = e[0]
		if c == null or not is_instance_valid(c):
			_lowering.remove_at(i)
			continue
		e[2] = float(e[2]) + delta
		var u: = clampf(float(e[2]) / LOWER_T, 0.0, 1.0)
		var down: Transform3D = e[1]
		var swing: = sin(float(e[2]) * 4.2) * 0.05 * (1.0 - u)
		c.global_transform = Transform3D(down.basis * Basis(Vector3.UP, swing), 
			down.origin + Vector3.UP * LOWER_FROM * (1.0 - u * u * (3.0 - 2.0 * u)))
		if u >= 1.0:
			c.global_transform = down
			_lowering.remove_at(i)



func _lower_now(pair: Array) -> void :
	for i in range(_lowering.size() - 1, -1, -1):
		var e: Array = _lowering[i]
		if pair.has(e[0]):
			if e[0] != null and is_instance_valid(e[0]):
				(e[0] as Node3D).global_transform = e[1]
			_lowering.remove_at(i)



func _seen(p: Vector3) -> bool:
	if post == null or post.game == null or not post.game.has_method("view_camera"):
		return false
	var cam: Camera3D = post.game.call("view_camera")
	return cam != null and is_instance_valid(cam) and cam.is_inside_tree() and cam.is_position_in_frustum(p)


func _free_pair(pair) -> void :
	if not (pair is Array):
		return
	for c in pair:
		if c != null and is_instance_valid(c):
			c.queue_free()


func _free_ready() -> void :
	for lane in _ready.size():
		_free_pair(_ready[lane])
		_ready[lane] = []



func _in_transit() -> int:
	var n: = 0
	for m: Man in men:
		if not m.paid and (m.carry != null or not m.dropped.is_empty()):
			n += m.ammo
	return n



func _draw(base: Fob) -> int:
	if base == null or not is_instance_valid(base) or post.fob == null:
		return 0
	var keep: = KEEP_POST if base.outpost != null else KEEP_BASE
	var spare: = int(floor(base.ammo - keep + 0.001))
	var room: = Outpost.MAX_CRATES - int(floor(post.fob.ammo + 0.001)) - _in_transit()
	var n: = clampi(mini(spare, room), 0, 2)
	for i in n:
		base.issue()
	return n


func _base_go(m: Man, s: Soldier, delta: float) -> void :
	var l: = post.link
	if l == null or not l.fed() or not l.done():
		_go(m, Act.IDLE)
		return
	var lane: = _lane(m)
	if _arrive(m, s, _pick_stand(lane), Soldier.RUN_SPEED, 0.3, delta, ROUTE_EVERY):
		s.halt()
		s.face(_trench_dir(_pick_d(lane)), true)
		_go(m, Act.TURN)




const SHIFT: = 0.12
func _settle(m: Man, s: Soldier, stand: Vector3, dir: Vector3, delta: float) -> bool:
	s.face(dir, true)
	var facing: = _ahead(s).dot(dir)
	var here: = s.global_position
	var off: = Vector2(stand.x - here.x, stand.z - here.z)
	var gap: = off.length()
	if facing < 0.98 and gap > 0.004 and gap < 0.5:
		var step: = minf(gap, SHIFT * delta)
		s.global_position = Vector3(here.x + off.x / gap * step, here.y, here.z + off.y / gap * step)
	return m.t >= 2.0 or facing > 0.995


func _turn(m: Man, s: Soldier, delta: float) -> void :
	var lane: = _lane(m)
	var dir: = _trench_dir(_pick_d(lane))

	s.set_stance(0.0)
	if not _settle(m, s, _pick_stand(lane), dir, delta):
		return

	m.dropped_dir = dir
	var base: = _base()
	if base == null:
		_go(m, Act.IDLE)
		return
	if (_ready[lane] as Array).is_empty():
		_lay_ready(lane, true)
	var pair: Array = _ready[lane]
	if pair.size() < 2:
		_go(m, Act.IDLE)
		return
	_lower_now(pair)
	_ready[lane] = []
	m.ammo = _draw(base)
	m.paid = false
	var cb = CB.new()
	cb.adopt(pair[CT.LEFT], pair[CT.RIGHT], Outpost.CRATE.y)
	cb.pick()
	m.carry = cb
	s.set(&"carry2", cb)
	_go(m, Act.PICK_A)




func _landing() -> void :
	var l: = post.link
	if _land_ok and l != null and _land_for == l.sid:
		return
	var p: = post.plan
	var toward: = Vector2(0.0, -1.0)
	if l != null and l.length() > 1.0:
		var mouth: = l.point(l.length())
		var v: = p.local_of(Vector3(mouth.x, 0.0, mouth.y)) - p.stack
		if v.length_squared() > 0.01:
			toward = v.normalized()
	var pick: = toward
	for deg: float in [0.0, 35.0, -35.0, 70.0, -70.0, 110.0, -110.0, 180.0]:
		var d: = toward.rotated(deg_to_rad(deg))
		var crates: = p.stack + d * LAND_OUT
		var stand: = crates + d * LAND_BACK
		if p.sdf(stand) > -0.55 or p.sdf(crates) > -0.6:
			continue
		if stand.distance_to(p.antenna) < 1.0 or crates.distance_to(p.antenna) < 0.95:
			continue
		pick = d
		break
	_land_at = p.w3(p.stack + pick * (LAND_OUT + LAND_BACK), Outpost.FLOOR_Y)
	var wd: = p.right * ( - pick.x) + p.front * ( - pick.y)
	_land_dir = Vector3(wd.x, 0.0, wd.y).normalized()
	_land_for = l.sid if l != null else 0
	_land_ok = true


func _landing_busy(m: Man) -> bool:
	for o: Man in men:
		if o != m and (o.act == Act.SET or o.act == Act.DROP):
			return true
	return false


func _carry_go(m: Man, s: Soldier, delta: float) -> void :
	if m.carry == null:
		_go(m, Act.IDLE)
		return
	_landing()


	var speed: = CT.stride(CT.Row.CARRY) / maxf(CT.length(CT.Row.CARRY), 0.01)
	if speed < 0.2:
		speed = 0.7
	speed /= clampf(s.cls.move_scale * s.terrain_scale, 0.35, 1.2)


	if PlankDuck.want(s) > 0.0:
		speed *= 0.75 / clampf(1.0 - 0.55 * s.crouch_amount, 0.4, 1.0)
	else:
		s.set_stance(0.0)
	var wait: = _landing_busy(m) and _flat(s.global_position, _land_at) < 3.2
	var there: = false
	if wait:
		if s.is_moving():
			s.halt()
		m.goal = Vector3.INF
	else:
		there = _arrive(m, s, _land_at, speed, 0.3, delta, ROUTE_CARRY)

		if s.is_moving():
			s.move_speed = speed

	var v: = Vector2(s.velocity.x, s.velocity.z).length()
	m.still_t = m.still_t + delta if v < 0.06 else 0.0
	var walking: bool = int(m.carry.get("act")) == CB.Act.WALK
	if walking and m.still_t > 0.4:
		m.carry.call("hold")
	elif not walking and v > 0.15 and not there:
		m.carry.call("walk")
	if there:
		s.halt()
		s.face(_land_dir, true)
		m.carry.call("hold")
		_go(m, Act.SET)


func _put(m: Man, s: Soldier) -> void :
	if m.carry == null:
		_go(m, Act.IDLE)
		return
	s.face(_land_dir, true)
	if m.t < 1.4 and _ahead(s).dot(_land_dir) < 0.975:
		return

	_free_pair(_landed)
	_landed = []
	_landed_ammo = 0
	post.set(&"landed", 0)
	m.dropped_dir = _ahead(s)
	m.carry.call("drop", CB.drop_spots(s.global_position, m.dropped_dir))
	_go(m, Act.DROP)


func _drop(m: Man, s: Soldier) -> void :
	if m.carry == null:
		_go(m, Act.IDLE)
		return
	s.face(m.dropped_dir, true)
	var down: = maxf(CT.low_t(CT.Row.DROP, CT.LEFT), CT.low_t(CT.Row.DROP, CT.RIGHT)) + 0.05
	var at: = float(m.carry.get("t"))
	if not m.paid and at >= down:
		m.paid = true
		var l: = post.link

		var op_before: float = floorf(post.fob.ammo + 0.001) if post.fob != null else 0.0
		var op_stores: float = stores
		if m.ammo > 0 and post.fob != null:
			post.fob.deliver(float(m.ammo))
		delivered += m.ammo
		var pay: = (l.length() if l != null else 0.0) * SUPPLY_PER_M
		var net = post.game.get("supply")


		var root: = _root_base()
		if net != null and pay > 0.0 and root != null and bool(net.is_live(root)):
			net.credit(post.team, pay, _force())
			stores += pay
		_landed_ammo = m.ammo
		post.set(&"landed", m.ammo)
		_crate_sound(s.global_position, -4.0)



		var op_was: Array = post.get_meta(&"op_deliv", [0, 0, 0.0])
		post.set_meta(&"op_deliv", [1 + int(op_was[0]) % 250, 
			int(floorf(post.fob.ammo + 0.001) - op_before) if post.fob != null else 0, stores - op_stores])
	if m.paid and at >= CT.upright(CT.Row.DROP) + 0.1:
		_landed = m.carry.call("give_up")
		m.carry.call("let_go")
		m.ammo = 0
		m.trips += 1
		trips += 1
		_go(m, Act.RISE)


func _crate_sound(at: Vector3, db: float) -> void :
	var audio = post.game.get("audio")
	if audio != null:
		audio.play("crate", at, 1.0, db)



func _after_drop(m: Man, _s: Soldier) -> void :
	if men.size() >= 2 and post.built and (_guard == null or (_guard != m and _guard.watch_t >= GUARD_TURN)):
		_guard = m
		m.watch_t = 0.0
		_go(m, Act.GUARD_GO)
		return
	_go(m, Act.IDLE)




func _guard_spot() -> Vector3:
	var p: = post.plan
	return p.w3(Vector2(0.0, maxf(p.radius(0.0) - 0.85, 0.6)), Outpost.FLOOR_Y)


func _guard_go(m: Man, s: Soldier, delta: float) -> void :
	if _guard != m:
		_go(m, Act.IDLE)
		return

	if _arrive(m, s, _guard_spot(), Soldier.RUN_SPEED * 0.7, 0.6, delta, ROUTE_EVERY)\
	or (m.t > 30.0 and post.contains(s.global_position, 0.2)):
		s.halt()
		s.face(Vector3(post.plan.front.x, 0.0, post.plan.front.y), true)
		_release(m, true)
		_glasses(m, s, true)
		_go(m, Act.GUARD)




func _must_fight(m: Man, s: Soldier) -> bool:

	if s.blast_state != Soldier.Blast.NONE or s.in_melee:
		return true
	if s.suppression > SCARED:
		return true
	if not _alert or _foe_d > FIGHT_R:
		return false
	return _flat(s.global_position, post.centre) < ALERT_NEAR



func _to_fight(m: Man, s: Soldier) -> void :
	_stop_dig(m)
	if m.act == Act.GUARD or m.act == Act.GUARD_GO:
		_glasses(m, s, false)
	if m.carry != null and bool(m.carry.get("on")):
		m.dropped_dir = _ahead(s)
		m.carry.call("drop_now", s.global_position, m.dropped_dir)
	if s.is_moving() and not s.downed:
		s.halt()
	_release(m, not s.downed)
	_go(m, Act.FIGHT)
	m.calm = CALM_FOR


func _fight(m: Man, s: Soldier, delta: float) -> void :
	if (_alert and _foe_d <= FIGHT_R) or s.suppression > 0.12:
		m.calm = CALM_FOR
		return
	m.calm -= delta
	if m.calm > 0.0 or m.carry != null:
		return
	_lend(m)
	if _guard == m:
		_go(m, Act.GUARD_GO)
		return
	if m.dropped.size() >= 2 and m.dropped[0] != null and is_instance_valid(m.dropped[0])\
	and m.dropped[1] != null and is_instance_valid(m.dropped[1]):
		_go(m, Act.BACK_GO)
		return
	_free_pair(m.dropped)
	m.dropped = []
	_go(m, Act.IDLE)


func _back_go(m: Man, s: Soldier, delta: float) -> void :
	if m.dropped.size() < 2 or m.dropped[0] == null or not is_instance_valid(m.dropped[0])\
	or m.dropped[1] == null or not is_instance_valid(m.dropped[1]):
		m.dropped = []
		_go(m, Act.IDLE)
		return
	var a: Node3D = m.dropped[CT.LEFT]
	var b: Node3D = m.dropped[CT.RIGHT]
	var stand: Vector3 = CB.stand_for(a.global_position, b.global_position, m.dropped_dir)
	stand.y = minf(a.global_position.y, b.global_position.y)
	if _arrive(m, s, stand, Soldier.RUN_SPEED * 0.8, 0.3, delta, ROUTE_EVERY):
		s.halt()
		s.face(m.dropped_dir, true)
		_go(m, Act.BACK_TURN)

		m.goal = stand


func _pick_fallen(m: Man, s: Soldier) -> void :
	if m.dropped.size() < 2 or m.dropped[0] == null or not is_instance_valid(m.dropped[0])\
	or m.dropped[1] == null or not is_instance_valid(m.dropped[1]):
		m.dropped = []
		_go(m, Act.IDLE)
		return
	var cb = CB.new()
	cb.adopt(m.dropped[CT.LEFT], m.dropped[CT.RIGHT], Outpost.CRATE.y)
	cb.pick()
	m.dropped = []
	m.carry = cb
	s.set(&"carry2", cb)
	_go(m, Act.PICK_A)







func _arrive(m: Man, s: Soldier, to: Vector3, speed: float, reach: float, delta: float, every: float) -> bool:
	var flat: = _flat(s.global_position, to)
	if flat <= reach and not s.traversing_trench():
		m.goal = Vector3.INF
		m.stuck_t = 0.0
		m.stuck_n = 0
		return true
	if s.traversing_trench():
		return false
	_lend(m)

	var near: = flat <= maxf(reach * 2.5, 0.6)
	var still: bool = (s.is_moving() and Vector2(s.velocity.x, s.velocity.z).length_squared() < 0.0025)\
	or (near and not s.is_moving())
	m.stuck_t = m.stuck_t + delta if still else 0.0
	if near and m.stuck_t > 1.2:
		m.goal = Vector3.INF
		m.stuck_t = 0.0
		m.stuck_n = 0
		return true
	if m.stuck_t > STUCK_FOR:
		m.stuck_t = 0.0
		m.stuck_n += 1
		if flat <= reach * 2.5:
			m.goal = Vector3.INF
			m.stuck_n = 0
			return true
		s.halt()
		m.goal = Vector3.INF
		if m.stuck_n >= STUCK_MAX:
			m.stuck_n = 0
			m.route_t = 3.0
			return false
	m.route_t -= delta


	if m.goal.distance_to(to) > 0.5 or m.route_t <= 0.0 or ( not s.is_moving() and m.route_t < every - 0.6):
		m.route_t = every
		m.goal = to
		m.brain.errand_path(to, speed)
	return false




func _tidy(delta: float) -> void :
	_lower_tick(delta)


	if not _landed.is_empty():
		var by: = false
		for m: Man in men:
			if m.act == Act.DROP or m.act == Act.RISE or m.act == Act.SET:
				by = true
		if not by and not _seen(post.centre) and not _seen(_land_at):
			_free_pair(_landed)
			_landed = []
			_landed_ammo = 0
			post.set(&"landed", 0)

	var l: = post.link
	if l != null and l.fed() and post.built and l.done():
		for lane in mini(men.size(), MAX_MEN):
			if not (_ready[lane] as Array).is_empty():
				continue
			var m: Man = men[lane]
			if m.act == Act.TURN or m.act == Act.PICK_A or m.act == Act.PICK_B or m.act == Act.BASE_GO:
				if m.act != Act.BASE_GO or _flat(m.brain.body.global_position, _pick_stand(lane)) < 9.0:
					continue
			if _flat(m.brain.body.global_position, _pick_stand(lane)) < 6.0:
				continue
			_lay_ready(lane)
	for i in range(_litter.size() - 1, -1, -1):
		var e: Array = _litter[i]
		e[1] = float(e[1]) - delta
		if float(e[1]) <= 0.0:
			_free_pair(e[0])
			_litter.remove_at(i)
