class_name OutpostGarrison
extends RefCounted



















































static var on: bool = not UserArgs.args.has("--nooutpostgarrison")
static var resend_on: bool = not UserArgs.args.has("--oldgarrisonwait")

const OWN_ORDER: = 1.5

enum Role{GUNNER, OBSERVER, MORTAR, PILOT}
const ROLES: = 4
const ROLE_NAME: Array[String] = ["GUNNER", "OBSERVER", "MORTAR CREW", "DRONE PILOT"]

const ROLE_GIVES: Array[String] = [
	"Runs from the base and mans one of the outpost's two guns", 
	"On the glasses at the front: sees 150 m, and the mortar falls tighter on what he has eyes on", 
	"A tube in the middle of the pit, fed from the outpost's own crates; it never walks back for rounds", 
	"Flies from the back corner of the pit, below the lip", 
]

const MAX: Array[int] = [2, 1, 1, 1]

const SIGHT: = 150.0


const AT_PLACE: = 1.7
const GUN_NEAR: = 22.0
const RESEND: = 8.0


class Unit:
	extends RefCounted
	var role: = 0
	var brains: Array = []
	var squad: Squad = null
	var spot: = Vector3.INF
	var posted: = false

	var gun = null

	var sight0: = -1.0
	var sent_t: = -99.0

var post: Outpost = null
var runners: OutpostRunners = null
var units: Array = []
var _owed: Array[int] = [0, 0, 0, 0]
var _enlist_t: = 0.0
var _think_t: = 0.0


static var trained: = 0

static var _eyes: Array = []


func _init(p: Outpost, r: OutpostRunners) -> void :
	post = p
	runners = r


static func tool_of(role: int) -> int:
	if role == Role.MORTAR:
		return CommandLayer.Tool.MORTAR
	if role == Role.PILOT:
		return CommandLayer.Tool.DRONE
	return CommandLayer.Tool.RIFLEMAN


static func kinds_of(role: int) -> Array:
	if role == Role.MORTAR:
		return [SoldierClass.Kind.MORTAR, SoldierClass.Kind.MORTAR_AMMO]
	if role == Role.PILOT:
		return [SoldierClass.Kind.DRONE]
	return [SoldierClass.Kind.RIFLEMAN]


static func price(role: int) -> float:
	return RtsSettings.cost(tool_of(role))



static func men_cost(role: int) -> int:
	return maxi(SupplyNet.men_for_tool(tool_of(role)), kinds_of(role).size())


func _force() -> int:
	return int(post.fob.force) if post != null and post.fob != null and is_instance_valid(post.fob) else -1



func have(role: int) -> int:
	var n: = 0
	for u: Unit in units:
		if u.role == role and _alive(u):
			n += 1
	return n


func coming(role: int) -> int:
	var n: = _owed[role]
	for u: Unit in units:
		if u.role == role and _alive(u) and not u.posted:
			n += 1
	return n


func count(role: int) -> int:
	return have(role) + _owed[role]


func _alive(u: Unit) -> bool:
	for b in u.brains:
		if b != null and is_instance_valid(b) and b.body != null and is_instance_valid(b.body) and not b.body.dead:
			return true
	return false



func can_buy(role: int) -> String:
	if not on or not Outpost.on:
		return "TRAINING IS OFF"
	if role < 0 or role >= ROLES:
		return "NO SUCH MAN"
	if post == null or post.ruin or post.fob == null or not post.built:
		return "THE OUTPOST IS NOT UP"
	if count(role) >= MAX[role]:
		return "ON THE WAY" if coming(role) > 0 else "IN PLACE"
	if role == Role.GUNNER and _guns().is_empty():
		return "ITS GUNS ARE GONE"
	var l: = post.link
	if l == null or not l.fed():
		return "CUT OFF FROM ITS FOB"
	var net = post.game.get("supply")
	if net != null:

		if MenCap.on() and not MenCap.room(net, post.team, men_cost(role)):
			return MenCap.words(net, post.team)
		if not bool(net.has_men(post.team, men_cost(role), _force())):
			return "NO MANPOWER"
		if float(net.balance(post.team, _force())) + 0.0005 < price(role):
			return "NOT ENOUGH SUPPLY"
	return ""



func buy(role: int) -> bool:
	if can_buy(role) != "":
		return false
	var net = post.game.get("supply")
	if net != null:
		if not bool(net.spend(post.team, price(role), _force())):
			return false
		if not bool(net.spend_men(post.team, men_cost(role), _force())):
			net.credit(post.team, price(role), _force())
			return false
	_owed[role] += 1
	_enlist_t = 0.0
	MenCap.forget(post.team)
	return true




func _mx() -> float:
	return -1.0 if post.plan.mirror else 1.0



func _mouth_deg() -> float:
	var l: = post.link
	if l == null or l.length() < 2.0:
		return 180.0
	var q: = l.point(l.length() - 0.5)
	return OutpostPlan.angle_of(post.plan.local_of(Vector3(q.x, 0.0, q.y)))




static func mortar_spot(o: Outpost, second: bool) -> Vector3:
	var side: = -1.0 if o.plan.mirror else 1.0
	return o.plan.w3(Vector2((1.35 if second else 0.25) * side, 0.7), Outpost.FLOOR_Y)



func spot(role: int, i: = 0, second: = false) -> Vector3:
	var p: = post.plan
	var mx: = _mx()
	if role == Role.OBSERVER:
		var deg: = 9.0 * mx
		return p.w3(OutpostPlan.dir_at(deg) * maxf(p.radius(deg) - 0.85, 0.6), Outpost.FLOOR_Y)
	if role == Role.MORTAR:
		return mortar_spot(post, second)
	if role == Role.PILOT:
		var mouth: = _mouth_deg()
		var best: = 138.0 * - mx
		var best_gap: = -1.0
		for deg2: float in [138.0 * - mx, 138.0 * mx, 122.0 * - mx, 122.0 * mx]:
			var gap: = absf(wrapf(deg2 - mouth, -180.0, 180.0))
			if gap > best_gap:
				best_gap = gap
				best = deg2
		return p.w3(OutpostPlan.dir_at(best) * maxf(p.radius(best) - 0.95, 0.8), Outpost.FLOOR_Y)

	var gs: = _guns()
	if gs.is_empty():
		return p.w3(Vector2(0.0, 0.3), Outpost.FLOOR_Y)
	var gun = gs[i % gs.size()]
	var gl: = p.local_of(gun.global_position)
	var gd: = OutpostPlan.angle_of(gl)
	return p.w3(OutpostPlan.dir_at(gd) * maxf(p.radius(gd) - 1.1, 0.8), Outpost.FLOOR_Y)


func _guns() -> Array:
	var out: Array = []
	for n in post.guns:
		if n != null and is_instance_valid(n):
			out.append(n)
	return out




func _spawn(role: int) -> bool:
	var g: Node = post.game
	var base: Fob = runners._root_base()
	if base == null or not g.has_method("_spawn_squad"):
		return false
	var at: = Vector3.INF
	var l: = post.link
	if l != null and l.to == base and l.length() > 8.0:
		var q: = l.point(3.4 + 1.2 * float(units.size() % 4))
		at = Vector3(q.x, 0.0, q.y)
	else:
		at = base.issue_point(post.centre) + Vector3(0.9, 0.0, -0.8)
	var was_force: int = SupplyNet.ordering_force
	if _force() >= 0:
		SupplyNet.ordering_force = _force()
	var sq: Squad = g.call("_spawn_squad", post.team, (g.get("squads") as Array).size(), at, kinds_of(role))
	SupplyNet.ordering_force = was_force
	if sq == null:
		return false
	sq.player = bool(g.call("human_team", post.team)) if g.has_method("human_team") else false
	sq.objective = post.centre
	sq.set_meta(&"op_garrison", post.fob.get_instance_id())
	if role == Role.MORTAR and g.has_method("_pair_mortars"):
		g.call("_pair_mortars", post.team)
	var u: = Unit.new()
	u.role = role
	u.squad = sq
	for m in sq.alive():
		u.brains.append(m)

		if l != null and l.to == base and l.length() > 8.0 and m.body != null:
			var p: Vector3 = m.body.global_position
			var tr: TrenchNet = g.get("trench") as TrenchNet
			if tr != null and tr.runs != null:
				var on_floor: Vector2 = tr.runs.ridge_point(Vector2(p.x, p.z), 3.0)
				if on_floor != Vector2.INF and tr.runs.sdf(on_floor.x, on_floor.y) < -0.3:
					m.body.global_position = Vector3(on_floor.x, - TrenchNet.DEPTH, on_floor.y)
	if role == Role.GUNNER:
		u.gun = _gun_for(u)
	units.append(u)
	_send(u)
	trained += 1
	return true



func _gun_for(u: Unit):
	var gs: = _guns()
	for n in gs:
		var taken: = false
		for o: Unit in units:
			if o != u and o.role == Role.GUNNER and o.gun == n and _alive(o):
				taken = true
		if not taken:
			return n
	return gs[0] if not gs.is_empty() else null



func _send(u: Unit) -> void :
	u.sent_t = float(SimClock.ms()) * 0.001
	var k: = 0
	for b in u.brains:
		var to: = spot(u.role, _index_in_role(u), k > 0)
		if k == 0:
			u.spot = to
		k += 1
		if b == null or not is_instance_valid(b) or b.body == null or b.body.dead or b.suspended:
			continue
		b.take_order(to, null, 2.0, true)


func _index_in_role(u: Unit) -> int:
	var i: = 0
	for o: Unit in units:
		if o == u:
			return i
		if o.role == u.role:
			i += 1
	return i




func tick(delta: float) -> void :
	if not on or post == null or post.game == null or post.ruin or post.fob == null:
		return
	for i in range(units.size() - 1, -1, -1):
		var gone: Unit = units[i]
		if not _alive(gone):
			_off_glasses(gone)
			units.remove_at(i)
	for role in ROLES:
		if _owed[role] <= 0:
			continue
		_enlist_t -= delta
		if _enlist_t <= 0.0:
			_enlist_t = 1.4
			if have(role) >= MAX[role]:
				_owed[role] = 0
			elif _spawn(role):
				_owed[role] -= 1
		break
	_think_t -= delta
	if _think_t <= 0.0:
		_think_t = 0.5
		_think()


func _first(u: Unit) -> SoldierBrain:
	for b in u.brains:
		if b != null and is_instance_valid(b) and b.body != null and is_instance_valid(b.body) and not b.body.dead:
			return b
	return null


func _think() -> void :
	var now: = float(SimClock.ms()) * 0.001

	for i in range(_eyes.size() - 1, -1, -1):
		var e: Array = _eyes[i]
		if e[0] == null or not is_instance_valid(e[0]) or e[0].dead or not e[0].glassing:
			_eyes.remove_at(i)
	for u: Unit in units:
		var b: = _first(u)
		if b == null:
			continue
		var s: Soldier = b.body
		var d: = Vector2(s.global_position.x - u.spot.x, s.global_position.z - u.spot.z).length()\
		if u.spot != Vector3.INF else INF
		if u.role == Role.GUNNER:
			_think_gunner(u, b, s, d, now)
		elif u.role == Role.OBSERVER:
			u.posted = d < AT_PLACE and not s.is_moving()
			_glasses(u, b, s, u.posted)
			_resend(u, b, s, d, now)
		else:

			u.posted = (d < AT_PLACE + 1.5 and not s.is_moving()) or (b.suspended and d < 6.0)
			_resend(u, b, s, d, now)




func _resend(u: Unit, b: SoldierBrain, s: Soldier, d: float, now: float) -> void :
	if u.posted or d < AT_PLACE or s.is_moving() or s.downed or b.suspended:
		return
	if b.has_order() and not (resend_on and _stopped_short(u, b, s)):
		return
	if now - u.sent_t < RESEND:
		return
	_send(u)



func _own_order(u: Unit, b: SoldierBrain) -> bool:
	if not b.has_order():
		return false
	var k: = u.brains.find(b)
	var to: = spot(u.role, _index_in_role(u), k > 0)
	return Vector2(b.order_at.x - to.x, b.order_at.z - to.z).length() < OWN_ORDER






func _stopped_short(u: Unit, b: SoldierBrain, s: Soldier) -> bool:
	return _own_order(u, b) and _way_dug() and s.path_index >= s.path.size() and b._path_pending_dest == Vector3.INF\
	and not s.traversing_trench()\
	and Vector2(s.global_position.x - b.order_at.x, s.global_position.z - b.order_at.z).length() > SHORT_OF


const SHORT_OF: = 2.5



func _way_dug() -> bool:
	var l: = post.link
	for _i in 16:
		if l == null or not l.done():
			return false
		var f: = l.to
		if f == null or not is_instance_valid(f) or f.outpost == null:
			return true
		l = f.outpost.link
	return true




func trench_through() -> void :
	if not resend_on:
		return
	for u: Unit in units:
		if u.posted:
			continue
		var b: = _first(u)
		if b == null or b.body.downed or b.suspended or b.body.is_moving():
			continue

		if b.has_order() and not _stopped_short(u, b, b.body):
			continue
		_send(u)


func _think_gunner(u: Unit, b: SoldierBrain, s: Soldier, d: float, now: float) -> void :
	if u.gun == null or not is_instance_valid(u.gun):
		u.gun = _gun_for(u)
	var gun = u.gun
	if gun == null:
		u.posted = d < AT_PLACE + 1.5
		_resend(u, b, s, d, now)
		return
	if gun.gunner == s:
		u.posted = true
		return
	u.posted = false

	if bool(gun.get(&"left_empty")):
		u.posted = d < AT_PLACE + 1.5
		_resend(u, b, s, d, now)
		return
	if gun.manned() or gun.walker == s or s.downed or b.suspended:
		return
	if s.global_position.distance_to(gun.global_position) <= GUN_NEAR:
		gun.order_to_man(s, b, true)
	else:
		_resend(u, b, s, d, now)


func _glasses(u: Unit, b: SoldierBrain, s: Soldier, at_place: bool) -> void :
	var busy: bool = b.suspended or s.downed or b.has_target() or b.in_danger()
	if at_place and not busy:
		if u.sight0 < 0.0 and s.cls != null:
			u.sight0 = s.cls.sight_range
			s.cls.sight_range = maxf(s.cls.sight_range, SIGHT * SoldierClass.reach_scale)
		if not s.glassing:
			var fr: = Vector3(post.plan.front.x, 0.0, post.plan.front.y)
			s.set_glassing(post.centre + fr * 90.0, true)
		var found: = false
		for e: Array in _eyes:
			if e[0] == s:
				found = true
		if not found:
			_eyes.append([s, post.team])
	elif s.glassing and (busy or not at_place):
		s.set_glassing(s.global_position, false)


func _off_glasses(u: Unit) -> void :
	if u.role != Role.OBSERVER:
		return
	for b in u.brains:
		if b == null or not is_instance_valid(b) or b.body == null or not is_instance_valid(b.body):
			continue
		var s: Soldier = b.body
		if s.glassing:
			s.set_glassing(s.global_position, false)
		if u.sight0 >= 0.0 and s.cls != null:
			s.cls.sight_range = u.sight0
	u.sight0 = -1.0



static func observed(team: int, at: Vector3) -> bool:
	for e: Array in _eyes:
		var s = e[0]
		if s == null or not is_instance_valid(s) or int(e[1]) != team or s.dead or not s.glassing:
			continue
		if s.cls != null and Vector2(s.global_position.x - at.x, s.global_position.z - at.z).length() <= s.cls.sight_range:
			return true
	return false



static func reset() -> void :
	_eyes.clear()



func shutdown() -> void :
	for u: Unit in units:
		_off_glasses(u)

		if u.squad != null and is_instance_valid(u.squad) and u.squad.has_meta(&"op_garrison"):
			u.squad.remove_meta(&"op_garrison")
	units.clear()
	_owed = [0, 0, 0, 0]



func row(role: int) -> Array:
	return [have(role) - (coming(role) - _owed[role]), coming(role), can_buy(role)]
