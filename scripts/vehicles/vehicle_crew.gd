class_name VehicleCrew
extends Node









































enum {DRIVER = 0, GUNNER = 1}
const ROLE_NAME: = ["DRIVER", "GUNNER"]




const SEATS_OF: = [2, 2, 1, 1, 1, 2, 0, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 2, 2, 2, 2, 2, 2, 1, 1, 0, 1, 2, 1]



















const MEN_OF: = [4, 2, 0, 3, 2, 3, 3, 4, 3, 3, 0, 0, 3, 3, 2, 2, 4, 2, 3, 3, 3, 2, 2, 1, 1, 0, 3, 3, 3]


const HATCH: = {



	Vehicle.Kind.LEOPARD: [Vector3(0.22, 0.61, -0.288), Vector3(0.0, 0.93, -0.091)], 


	Vehicle.Kind.APC: [Vector3(-0.3, 0.88, -0.3), Vector3(0.006, 0.91, -0.09)], 


	Vehicle.Kind.MTLB: [Vector3(-0.23, 0.9, -0.21), Vector3(0.198, 0.99, -0.2)], 

	Vehicle.Kind.BMP: [Vector3(0.0, 0.72, -0.21), Vector3(0.12, 0.93, -0.02)], 


	Vehicle.Kind.STRYKER: [Vector3(-0.19, 0.76, -0.21), Vector3(0.16, 0.9, 0.02)], 
	Vehicle.Kind.BTR: [Vector3(-0.148, 0.82, -0.26), Vector3(0.0, 0.97, -0.119)], 



	Vehicle.Kind.BRADLEY: [Vector3(-0.192, 0.719, -0.229), Vector3(0.055, 0.952, 0.055)], 
	Vehicle.Kind.TRUCK: [Vector3(-0.3, 0.72, -0.28)], 

	Vehicle.Kind.GRAD: [Vector3(-0.3, 0.59, -0.156)], 

	Vehicle.Kind.BM13: [Vector3(-0.3, 0.55, -0.18)], 
	Vehicle.Kind.TECHNICAL: [Vector3(-0.3, 0.62, -0.22)], 
	Vehicle.Kind.ARTILLERY: [Vector3(-0.25, 0.55, -0.3), Vector3(0.0, 0.9, 0.0)], 
	Vehicle.Kind.AMMO: [Vector3(-0.3, 0.68, -0.26), Vector3(0.0, 0.86, -0.02)], 

	Vehicle.Kind.RADAR: [Vector3(-0.34, 0.55, -0.3), Vector3(0.0, 0.42, 0.48)], 





	Vehicle.Kind.T90: [Vector3(-0.08, 0.48, -0.296), Vector3(-0.13, 0.77, 0.015)], 


	Vehicle.Kind.T72: [Vector3(0.068, 0.556, -0.2205), Vector3(-0.2, 0.79, 0.0)], 


	Vehicle.Kind.SAM: [Vector3(-0.22, 0.6, -0.4), Vector3(0.1, 0.98, 0.04)], 


	Vehicle.Kind.BRIDGE: [Vector3(-0.22, 0.5, -0.34), Vector3(0.3, 0.58, -0.12)], 


	Vehicle.Kind.TOS: [Vector3(-0.06, 0.37, -0.32), Vector3(-0.17, 0.55, -0.02)], 


	Vehicle.Kind.KOZAK: [Vector3(-0.22, 0.97, -0.16), Vector3(0.0, 1.0, 0.02)], 
	Vehicle.Kind.MAXXPRO: [Vector3(-0.22, 0.9, -0.22), Vector3(0.0, 0.92, -0.09)], 

	Vehicle.Kind.JEEP: [Vector3(-0.23, 0.47, 0.06)], 

	Vehicle.Kind.EXCAVATOR: [Vector3(-0.44, 0.46, -0.14)], 
}

const REACH: = 70.0
const SCAN_EVERY: = 1.5


const FILLERS: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.SUPPORT, 
	SoldierClass.Kind.MEDIC, SoldierClass.Kind.CREW]

const ESCAPE_GAP: = 0.55























const AWAY_DIST: = 26.0
const AWAY_TIME: = 14.0

static var enabled: = not UserArgs.args.has("--nocrew")




static func stays(game: Node, team: int) -> bool:
	return enabled and game != null and is_instance_valid(game)\
	and game.has_method("human_team") and game.human_team(team)

var vehicle: Vehicle = null
var game: Node = null


var alive: Array = [true, true]
var men: Array = [null, null]



var records: Array = [null, null]

var filler: Array = [null, null]
var _pending: = {}
var _scan_t: = 0.0
var _escape_queue: Array = []
var _escape_t: = 0.0
var _escaped: = 0

var _out: Array = []
var got_away: = 0

var stayed: = 0


var killed: = 0
var replaced: = 0


func setup(v: Vehicle, g: Node) -> void :
	vehicle = v
	game = g
	var n: int = seats()
	alive = [n >= 1, n >= 2]


	Veterancy.man_hull(g, self)


func seats() -> int:
	return SEATS_OF[vehicle.kind] if vehicle != null and vehicle.kind < SEATS_OF.size() else 0


func has(role: int) -> bool:
	return role < seats() and alive[role]


func can_drive() -> bool:
	return seats() == 0 or alive[DRIVER]


func can_shoot() -> bool:
	return seats() < 2 or alive[GUNNER]



func wants(role: int) -> bool:
	return role < seats() and not alive[role] and vehicle != null\
	and is_instance_valid(vehicle) and not vehicle.dead


func hatch_world(role: int) -> Vector3:
	var box: Vector3 = Vehicle.HULL[vehicle.kind]
	var f: Vector3 = HATCH[vehicle.kind][mini(role, HATCH[vehicle.kind].size() - 1)]\
	if HATCH.has(vehicle.kind) else Vector3(-0.25, 0.7, -0.3)
	return vehicle.to_global(Vector3(f.x * box.x, f.y * box.y, f.z * box.z))




func hatch_ground(role: int) -> Vector3:
	var box: Vector3 = Vehicle.HULL[vehicle.kind]
	var f: Vector3 = HATCH[vehicle.kind][mini(role, HATCH[vehicle.kind].size() - 1)]\
	if HATCH.has(vehicle.kind) else Vector3(-0.25, 0.7, -0.3)
	var side: = -1.0 if f.x < 0.0 else 1.0
	return vehicle.to_global(Vector3(side * (box.x * 0.5 + 1.0), 0.0, f.z * box.z))














func approach(role: int, from: Vector3) -> Vector3:
	var at: = hatch_ground(role)
	if vehicle == null or not is_instance_valid(vehicle):
		return at
	var box: Vector3 = Vehicle.HULL[vehicle.kind]
	var hx: = box.x * 0.5 + 0.4
	var hz: = box.z * 0.5 + 0.4
	var a: = vehicle.to_local(from)
	var b: = vehicle.to_local(at)
	var man: = Vector2(a.x, a.z)
	var foot: = Vector2(b.x, b.z)


	if absf(man.x) < hx and absf(man.y) < hz:
		hx = box.x * 0.5 + 0.05
		hz = box.z * 0.5 + 0.05
	if not _through_hull(man, foot, hx, hz):
		return at
	var cx: = box.x * 0.5 + 1.0
	var cz: = box.z * 0.5 + 1.0
	var best: = at
	var best_d: = INF
	for c: Vector2 in [Vector2(cx, cz), Vector2(cx, - cz), Vector2( - cx, cz), Vector2( - cx, - cz)]:

		if man.distance_to(c) < 1.0 or _through_hull(man, c, hx, hz):
			continue
		var d: = man.distance_to(c) + c.distance_to(foot)
		if d < best_d:
			best_d = d
			best = vehicle.to_global(Vector3(c.x, 0.0, c.y))
	return best





static func _through_hull(a: Vector2, b: Vector2, hx: float, hz: float) -> bool:
	var d: = b - a
	var t0: = 0.0
	var t1: = 1.0
	for axis in 2:
		var p: = a.x if axis == 0 else a.y
		var q: = d.x if axis == 0 else d.y
		var h: = hx if axis == 0 else hz
		if absf(q) < 1e-06:
			if p < - h or p > h:
				return false
			continue
		var u: = ( - h - p) / q
		var w: = (h - p) / q
		if u > w:
			var s: = u
			u = w
			w = s
		t0 = maxf(t0, u)
		t1 = minf(t1, w)
		if t0 > t1:
			return false
	return true






func kill(role: int, at: Vector3, in_seat: = false) -> void :
	if not enabled or role >= seats() or not alive[role]:
		return
	alive[role] = false
	killed += 1
	var s = men[role]
	men[role] = null

	var rec = records[role] if role < records.size() else null
	records[role] = null
	if rec != null and (s == null or not is_instance_valid(s)):
		Veterancy.seat_killed(game, rec)
	if vehicle != null:
		vehicle.crew_skill_changed()
	if s != null and is_instance_valid(s) and not s.dead:
		if in_seat:
			if vehicle.bay != null:
				vehicle.bay.crew_men.erase(s)
			s.take_damage(s.hp + 1.0, null)
		else:
			_put_out(s, hatch_ground(role))
			s.take_damage(s.hp + 1.0, null)
	if role == DRIVER:
		vehicle.cancel_orders()
		vehicle.stop()
		vehicle._speed = 0.0
	if game != null and game.has_method("spawn_engine_smoke"):
		game.spawn_engine_smoke(hatch_world(role))
	if Net.tells() and game != null and game.get("net_game") != null:
		game.net_game.vehicles_part.on_crew(vehicle)



func _seek(role: int) -> void :
	if game == null or not game.has_method("near"):
		return
	var best: Soldier = null
	var best_d: = REACH
	for s in game.near(vehicle.global_position, REACH):
		if s.team != vehicle.team or s.dead or s.downed or s.carrier != null\
		or s.net_puppet or s.cls == null or not (s.cls.kind in FILLERS):
			continue
		var br = s.brain
		if br == null or not is_instance_valid(br) or br.suspended\
		or br.hull_errand() != null or br.has_order() or br.has_target():
			continue
		var d: float = s.global_position.distance_to(vehicle.global_position)
		if d < best_d:
			best_d = d
			best = s
	if best == null:
		return
	if best.brain.crew_order(vehicle, role):
		filler[role] = best



func board(s: Soldier, role: int) -> void :
	if s == null or s.dead or not wants(role):
		return
	_pending[s] = role
	if vehicle.bay != null:
		vehicle.bay.crew_in(s, hatch_world(role))
	else:

		if s.brain != null:
			s.brain.lend_body()
		s.carrier = vehicle
		s.on_hull = false
		s.visible = false
		s.collision_layer = 0
		s.collision_mask = 0
		boarded(s)



func boarded(s: Soldier) -> void :
	var role: int = _pending.get(s, -1)
	_pending.erase(s)
	if role < 0 or s == null or not is_instance_valid(s):
		return
	if not wants(role):
		_put_out(s, hatch_ground(role))
		return
	men[role] = s
	alive[role] = true
	filler[role] = null
	replaced += 1

	records[role] = s.record
	vehicle.crew_skill_changed()
	if Net.tells() and game != null and game.get("net_game") != null:
		game.net_game.vehicles_part.on_crew(vehicle)



func _put_out(s: Soldier, at: Vector3) -> void :
	if vehicle.bay != null:
		vehicle.bay.crew_men.erase(s)
	s.carrier = null
	s.on_hull = false
	s.visible = true
	s.global_position = at
	s.collision_layer = Soldier.LAYER_SOLDIER
	s.collision_mask = Soldier.LAYER_WORLD
	if s.brain != null:
		s.brain.take_body_back()




func escape(from: Vector3) -> void :
	if not enabled or vehicle == null or seats() == 0:
		return
	_escape_queue.clear()
	for role in range(seats() - 1, -1, -1):
		if not alive[role]:
			continue
		alive[role] = false
		_escape_queue.append(role)
	_escape_t = 0.0
	_escape_from = from


var _escape_from: = Vector3.INF


func _escape_one(role: int) -> void :
	var s: Soldier = men[role]
	men[role] = null
	var rec = records[role] if role < records.size() else null
	records[role] = null
	if s == null or not is_instance_valid(s) or s.dead:
		s = null
		if game != null and game.has_method("spawn_crewman"):
			s = game.spawn_crewman(vehicle.team, vehicle.global_position, vehicle, rec)
	if s == null:
		return
	_escaped += 1
	var hatch: = hatch_world(role)
	var box: Vector3 = Vehicle.HULL[vehicle.kind]

	var lx: float = vehicle.to_local(_escape_from).x if _escape_from != Vector3.INF else 0.0
	var side: = -1.0 if lx > 0.0 else 1.0
	var land: = vehicle.to_global(Vector3(side * (box.x * 0.5 + 1.6), 0.0, 
		vehicle.to_local(hatch).z + randf_range(-0.5, 0.5)))
	if vehicle.bay != null:
		vehicle.bay.crew_out(s, hatch, land, _escape_from)
	else:
		_put_out(s, land)
		if s.brain != null:
			s.brain.flee_from(_escape_from)
	if s.cls != null and s.cls.kind == SoldierClass.Kind.CREW:
		_out.append([s, 0.0])


func escaped() -> int:
	return _escaped




func lost_with_hull() -> void :
	for role in records.size():
		var rec = records[role]
		records[role] = null
		var s = men[role] if role < men.size() else null
		if rec != null and (s == null or not is_instance_valid(s)):
			Veterancy.seat_killed(game, rec)









var _men_back: = 0


func _man_back(s: Soldier) -> void :
	if vehicle == null or _men_back >= vehicle.men_paid or Net.puppet():
		return
	var net = game.get("supply") if game != null else null
	if net == null or not is_instance_valid(net) or not net.has_method(&"credit_men"):
		return
	_men_back += 1
	net.credit_men(vehicle.team, 1.0)
	net.men_back[vehicle.team] = int(net.men_back.get(vehicle.team, 0)) + 1
	if vehicle.team == int(game.get("player_team") if game.get("player_team") != null else 0):
		net.announce(s.global_position + Vector3.UP * 1.0, 
			[["+1", "CREW SAFE", DeliveryTally.COL_AMMO]])


func _tick_out(delta: float) -> void :
	for i in range(_out.size() - 1, -1, -1):
		var e: Array = _out[i]
		var s = e[0]
		if s == null or not is_instance_valid(s) or s.dead or s.retired:
			_out.remove_at(i)
			continue
		if s.carrier != null:
			continue
		e[1] = float(e[1]) + delta
		var d: float = s.global_position.distance_to(vehicle.global_position)
		if d >= AWAY_DIST or float(e[1]) >= AWAY_TIME:
			_out.remove_at(i)
			got_away += 1
			var give: = 1 if vehicle != null and _men_back < vehicle.men_paid else 0

			if stays(game, s.team):
				_stay(s, give)
				continue




			var book = Veterancy.book(game) if Veterancy.homeward_on else null
			if book != null and book.go_home(s, give, vehicle.kind if vehicle != null else 0):
				_men_back += give
				continue
			_man_back(s)
			if game.has_method("unhook_soldier"):
				game.unhook_soldier(s)
			s.vanish()








func _stay(s: Soldier, give: int) -> void :
	stayed += 1
	_men_back += give
	var b = s.brain
	if b != null and is_instance_valid(b) and not b.has_order()\
	and (b.squad == null or not is_instance_valid(b.squad)\
	or b.squad.cmd == Squad.Cmd.NONE):
		b.hold_here()
	var book = Veterancy.book(game) if Veterancy.homeward_on else null
	if book != null:
		book.stay(s, give, vehicle.kind if vehicle != null else 0)


func _physics_process(delta: float) -> void :
	if vehicle == null or not is_instance_valid(vehicle) or game == null:
		return
	if not _escape_queue.is_empty():
		_escape_t -= delta
		if _escape_t <= 0.0:
			_escape_t = ESCAPE_GAP
			_escape_one(_escape_queue.pop_front())
	if not _out.is_empty():
		_tick_out(delta)

	if vehicle.bay == null:
		for s in men:
			if s != null and is_instance_valid(s) and s.carrier == vehicle:
				s.global_position = vehicle.global_position
	if vehicle.dead or vehicle.net_puppet or Net.puppet():
		return
	_scan_t -= delta
	if _scan_t > 0.0:
		return
	_scan_t = SCAN_EVERY
	for role in seats():
		if alive[role]:
			continue
		var f = filler[role]
		if f != null and is_instance_valid(f) and not f.dead and f.brain != null\
		and (f.brain.hull_errand() == vehicle or _pending.has(f)):
			continue
		filler[role] = null
		_seek(role)



func status() -> String:
	var out: = PackedStringArray()
	for role in seats():
		if not alive[role]:
			out.append("NO " + ROLE_NAME[role] + (" -- MAN COMING" if filler[role] != null else ""))
	return " / ".join(out)



func net_state() -> int:
	var b: = 0
	for role in seats():
		if not alive[role]:
			b |= 1 << role
	return b


func net_apply(bits: int) -> void :
	for role in seats():
		alive[role] = (bits & (1 << role)) == 0
