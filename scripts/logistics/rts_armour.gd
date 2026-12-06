class_name RtsArmour
extends RefCounted



const MECH: = preload("res://scripts/ai/mech_assault.gd")

const RTS_HULL_WALK: = preload("res://scripts/logistics/rts_hull_walk.gd")


const MECH_SQUAD: = preload("res://scripts/ai/mech_squad.gd")

const TRENCH_RUSH_FS: = preload("res://scripts/logistics/rts_trench_rush.gd")

static var taxi_attack_on: bool = not UserArgs.args.has("--oldtaxi")
const CARRIER_DRIVE: = preload("res://scripts/vehicles/carrier_drive.gd")









































const TANK_POST: = 46.0








const ASSAULT_LIFT_BONUS: = 140.0
const CARRIER_POST: = 22.0






const LIFT_MIN: = 78.0
const LIFT_PICKUP: = 26.0
const LIFT_DROP: = 14.0



const LIFT_TIMEOUT: = 55.0


const LIFT_ENOUGH: = 0.6





enum Lift{GATHER, RUN, SUPPORT}
const SUPPORT_MAX: = 120.0
const SUPPORT_QUIET: = 15.0
const SUPPORT_POST_KEEP: = 6.0

var _mech_drops: = 0
var _mech_support: = 0

var game: Node = null
var net: SupplyNet = null

var pictures: = {}
var ops: RtsOps = null



var _order: = {}











var _ride: = {}
enum Ride{GATHER, RIDE}
const RIDE_MEN: = 4
const RIDE_GATHER: = 30.0
const RIDE_MAX: = 120.0
const RIDE_MIN_WALK: = 60.0
var _rides_run: = 0

var _lift: = {}

var _lifts_run: = 0



var order_life: = 5.6


func setup(g: Node, n: SupplyNet) -> void :
	game = g
	net = n







func plan(team: int, p: CommanderPersonality, main: Vector3, squads: Array) -> void :
	if game == null or p == null:
		return
	order_life = p.replan * 1.6
	_run_lifts(team, squads)
	_run_bonds(team, squads)
	_run_rides(team, p, main, squads)
	if main == Vector3.INF:
		_dig_in(team, p)
		return

	var hulls: Array = []
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.player:
			continue
		if v.tracks_dead or v.is_logistics():
			continue

		if not SupplyNet.mine(game, v):
			continue





		if v.heli != null:
			continue





		if v.is_battery():
			continue




		if _lift.has(v.get_instance_id()):
			continue

		if bonded(v) != null:
			continue
		var rd: Dictionary = _ride.get(v.get_instance_id(), {})
		if not rd.is_empty() and int(rd.stage) == Ride.GATHER:
			continue
		if ops != null and ops.holds_hull(v):
			continue
		if _theirs(v):
			continue
		hulls.append(v)
	if hulls.is_empty():
		return





	var from: = _own_bearing(team, main)



	var keep: = _pit_keep(team, p, main, hulls)
	for v in hulls:
		if keep.has(v):
			continue
		var stand: float = CARRIER_POST if v.is_transport() else TANK_POST * p.armour_post
		var post: = main + from * stand
		if game.map != null and game.map.covers(post):
			post = game.map.nearest_free_vehicle(post)
		v.order_to(Vector3(post.x, 0.0, post.z))
		_order[v.get_instance_id()] = _now()




func commanded(v: Vehicle) -> bool:
	if ops != null and ops.holds_hull(v):
		return true
	return _now() - float(_order.get(v.get_instance_id(), -999.0)) < order_life




func note_order(v: Vehicle) -> void :
	if v != null and is_instance_valid(v):
		_order[v.get_instance_id()] = _now()






var force = null

var mounted = null


func _theirs(v: Vehicle) -> bool:

	if mounted != null and mounted.holds_hull(v):
		return true
	return force != null and force.holds_hull(v)



func busy(v: Vehicle) -> bool:
	if v == null or not is_instance_valid(v):
		return false
	var id: = v.get_instance_id()
	return _lift.has(id) or _ride.has(id) or bonded(v) != null





func carry(v: Vehicle, sq, at: Vector3) -> bool:
	if v == null or not is_instance_valid(v) or v.dead or v.bay == null\
	or sq == null or not is_instance_valid(sq):
		return false
	var id: = v.get_instance_id()
	if _lift.has(id) or _ride.has(id) or v.bay.aboard() > 0:
		return false

	var own = bonded(v)
	if own != null and own != sq:
		return false
	if v.pit != null:
		v.leave_pit(sq.centre())
	_lift[id] = {"squad": sq, "stage": Lift.GATHER, "at": at, "since": _now()}
	_lifts_run += 1
	return true








const SAM_PIT_NEAR: = 24.0













func _dig_in(team: int, _p: CommanderPersonality = null) -> void :
	var tanks: = 0
	var free_tanks: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.is_tank()\
		and v.heli == null:
			tanks += 1
			if v.pit == null:
				free_tanks += 1
	var vacant: = 0
	for p: TankPit in game.pits:
		if is_instance_valid(p) and p.team == team and p.built and p.vacant():
			vacant += 1
	var old_rule: bool = TankPit.old_fit
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.tracks_dead or v.team != team\
		or v.player or v.pit != null or v.heli != null or not SupplyNet.mine(game, v):
			continue
		var sam_spot: = Vector3.INF
		if not v.is_tank():
			if v.is_logistics():
				if old_rule or v.kind != Vehicle.Kind.SAM or v.aad == null or vacant <= free_tanks:
					continue
				sam_spot = v.aad.station_spot()
				if sam_spot == Vector3.INF:
					continue
			elif v.is_battery():

				if old_rule or vacant <= free_tanks or v.launcher.on_errand():
					continue
			elif tanks > 0:
				continue
			elif not old_rule and v.bay != null and (v.bay.aboard() > 0 or bonded(v) != null):
				continue
		if _lift.has(v.get_instance_id()) or _ride.has(v.get_instance_id()):
			continue
		if ops != null and ops.holds_hull(v):
			continue
		if force != null and force.in_group(v):
			continue
		var best: TankPit = null
		var best_d: = 80.0
		for p: TankPit in game.pits:
			if not is_instance_valid(p) or p.team != team or not p.built or not p.vacant():
				continue
			if not p.fits(v.kind):
				continue
			if v.is_battery() and not old_rule and not _battery_faces(team, v, p):
				continue
			if sam_spot != Vector3.INF and p.global_position.distance_to(sam_spot) > SAM_PIT_NEAR:
				continue
			var d: float = p.global_position.distance_to(v.global_position)
			if d < best_d:
				best_d = d
				best = p
		if best != null:
			v.enter_pit(best)
			_order[v.get_instance_id()] = _now()
			_pits_taken += 1
			if v.is_tank():
				free_tanks -= 1
			vacant -= 1




func _battery_faces(team: int, v: Vehicle, p: TankPit) -> bool:
	if not game.has_method("_home"):
		return true
	var to: Vector3 = (game.enemy_home(team) if game.has_method("enemy_home")
		else game._home(1 - team if team <= 1 else 0)) - p.global_position
	to.y = 0.0
	if to.length_squared() < 1.0:
		return true
	var arc: float = GradLauncher.TRAVERSE_LIMIT
	if v.launcher is HowitzerLauncher:
		arc = PitTow.ARC
	elif v.launcher is TosLauncher:
		arc = TosLauncher.TOS_TRAVERSE_LIMIT
	return p.axis().angle_to(to) <= arc










func _pit_keep(team: int, p: CommanderPersonality, main: Vector3, hulls: Array) -> Dictionary:
	var keep: = {}
	if TankPit.old:
		return keep
	var tanks: = 0
	for v: Vehicle in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.is_tank()\
		and v.heli == null:
			tanks += 1
	var share: = clampf(RtsSettings.i().ai_pit_hold * p.pit_hold, 0.0, 1.0)
	var room: = int(round(share * float(tanks)))
	var reach_n: = 0
	var held_n: = 0
	for v: Vehicle in hulls:
		if v.pit == null or not is_instance_valid(v.pit)\
		or not v.pit_state in [Vehicle.PitState.IN, Vehicle.PitState.ENTERING]:
			continue
		var pit: TankPit = v.pit
		var to: = main - pit.global_position
		to.y = 0.0
		var reach: float = v.hull_reach() if v.is_tank() else v.weapon_range()
		var faces: bool = to.length_squared() < 1.0\
		or pit.axis().angle_to(to) <= deg_to_rad(100.0)
		if faces and to.length() <= reach:
			keep[v] = "hulldown"
			reach_n += 1
		elif held_n < room:
			keep[v] = "hold"
			held_n += 1
	_pit_kept[team] = [reach_n, held_n]
	return keep








func pit_summary(team: int) -> String:
	var built: = 0
	var held: = 0
	var torn: = 0
	for t: TankPit in game.pits:
		if is_instance_valid(t) and t.team == team and t.built:
			built += 1
			if t.needs_net():
				torn += 1
			if t.occupant != null and is_instance_valid(t.occupant)\
			and t.occupant.hull_down():
				held += 1
	if built == 0:
		return ""
	var k: Array = _pit_kept.get(team, [0, 0])
	var why: = "defend"
	if int(k[0]) > 0:
		why = "hulldown"
	elif int(k[1]) > 0:
		why = "hold"
	return "pits=%d/%d taken=%d torn=%d why=%s" % [held, built, _pits_taken, torn, why]



var _pit_kept: = {}
var _pits_taken: = 0




func _run_rides(team: int, p: CommanderPersonality, main: Vector3, squads: Array) -> void :
	_advance_rides(team, main)
	if p.riders and main != Vector3.INF:
		_maybe_start_ride(team, main, squads)


func _advance_rides(team: int, main: Vector3) -> void :
	for id in _ride.keys():
		var st: Dictionary = _ride[id]
		var v: Vehicle = instance_from_id(id) as Vehicle
		var sq = st.squad
		var now: = _now()
		if v != null and is_instance_valid(v) and v.team != team:
			continue
		if v == null or not is_instance_valid(v) or v.dead or v.tracks_dead\
		or v.bay == null or sq == null\
		or not is_instance_valid(sq) or now - float(st.since) > RIDE_MAX:
			if v != null and is_instance_valid(v) and v.bay != null:
				if v.bay.aboard() > 0:
					v.bay.unload(main if main != Vector3.INF else v.global_position)
				else:
					v.bay.release_claims()
			_ride.erase(id)
			continue
		match int(st.stage):
			Ride.GATHER:
				var here: Vector3 = sq.centre()
				v.order_to(here)
				_order[id] = now
				for m in sq.alive():
					if m.body.carrier == null and (st.men as Array).has(m):
						v.bay.order_aboard(m.body)
				var want: int = mini(2, (st.men as Array).size())
				if v.bay.aboard() >= want or now - float(st.since) > RIDE_GATHER:
					v.bay.release_claims()
					if v.bay.aboard() == 0:
						_ride.erase(id)
						continue
					st.stage = Ride.RIDE
					st.since = now
			Ride.RIDE:


				var post_near: bool = main != Vector3.INF\
				and v.global_position.distance_to(main) < TANK_POST * 1.4
				var hurt: bool = v.hp < v.max_hp() * 0.75
				if post_near or hurt or sq.in_contact() or v.bay.aboard() == 0:
					if v.bay.aboard() > 0:
						v.bay.unload(main if main != Vector3.INF else v.global_position)
					_ride.erase(id)
		if _ride.has(id):
			_ride[id] = st


func _maybe_start_ride(team: int, main: Vector3, squads: Array) -> void :
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.tracks_dead or v.team != team\
		or v.player or not v.is_tank() or v.bay == null or v.pit != null\
		or not SupplyNet.mine(game, v):
			continue
		var id: = v.get_instance_id()
		if _ride.has(id) or _lift.has(id) or not v.bay.top_room():
			continue
		if ops != null and ops.holds_hull(v):
			continue
		if _theirs(v):
			continue

		var best = null
		var best_d: = 70.0
		for sq in squads:
			if sq.in_contact() or sq.breach != Squad.Breach.NONE:
				continue
			if mounted != null and mounted.holds_squad(sq):
				continue
			if not (sq.cmd == Squad.Cmd.ASSAULT or sq.cmd == Squad.Cmd.FLANK_L\
			or sq.cmd == Squad.Cmd.FLANK_R):
				continue
			if (sq.centre() as Vector3).distance_to(sq.cmd_at) < RIDE_MIN_WALK:
				continue
			var d: float = (sq.centre() as Vector3).distance_to(v.global_position)
			if d < best_d:
				best_d = d
				best = sq
		if best == null:
			continue
		var men: Array = best.alive().duplicate()
		men.sort_custom( func(a, b):
			var ra: int = 1 if a.body.cls.kind == SoldierClass.Kind.ROCKET else 0
			var rb: int = 1 if b.body.cls.kind == SoldierClass.Kind.ROCKET else 0
			return ra > rb)
		var riders: Array = []
		for m in men:
			if riders.size() >= mini(RIDE_MEN, v.bay.top_capacity()):
				break
			if m == best.leader or m.body.cls.kind == SoldierClass.Kind.MEDIC:
				continue
			riders.append(m)
		if riders.size() < 2:
			continue
		_ride[id] = {"squad": best, "men": riders, "since": _now(), "stage": Ride.GATHER}
		_rides_run += 1
		return


func _own_bearing(team: int, at: Vector3) -> Vector3:
	var c: = Vector3.ZERO
	var n: = 0
	for s: Soldier in game.soldiers:
		if s.team != team or s.dead:
			continue
		c += s.global_position
		n += 1
	var own: = c / float(n) if n > 0 else _gate_of(team)
	var back: = own - at
	back.y = 0.0
	if back.length_squared() < 1.0:
		back = _gate_of(team) - at
		back.y = 0.0
	return back.normalized() if back.length_squared() > 0.01 else Vector3.FORWARD












const BOND_KEEP: = 40.0
const BOND_BEHIND: = 18.0
var _bonds_run: = 0



func bonded(v: Vehicle):
	if v == null or not is_instance_valid(v) or v.player or not MECH_SQUAD.on:
		return null
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != v.team or sq.player:
			continue
		if (sq.hulls as Array).has(v) and MECH_SQUAD.carrier_of(sq, false) == v\
		and not sq.alive().is_empty():
			return sq
	return null


func _run_bonds(team: int, squads: Array) -> void :
	if not MECH_SQUAD.on:
		return
	for sq in squads:
		if sq == null or not is_instance_valid(sq) or sq.player:
			continue
		var v: Vehicle = MECH_SQUAD.carrier_of(sq)
		if v == null or v.team != team or v.player or v.bay == null or v.pit != null:
			continue
		var id: = v.get_instance_id()
		if _lift.has(id) or _ride.has(id):
			continue
		if ops != null and ops.holds_hull(v):
			continue
		var men: Array = sq.alive()
		if men.is_empty():
			continue
		var here: Vector3 = sq.centre()
		var to: Vector3 = sq.cmd_at
		var has_to: = to != Vector3.ZERO and to != Vector3.INF
		var walk: float = Vector2(here.x - to.x, here.z - to.z).length() if has_to else 0.0
		var aboard: int = v.bay.aboard()
		if has_to and walk > MECH_SQUAD.MOUNT_FAR and not sq.in_contact():
			var stage: = Lift.RUN if aboard >= maxi(1, int(men.size() * LIFT_ENOUGH))\
			else Lift.GATHER
			_lift[id] = {"squad": sq, "stage": stage, "at": to, "since": _now()}
			_lifts_run += 1
			_bonds_run += 1
			continue


		if aboard > 0:
			if sq.in_contact() or has_to:
				v.bay.unload(to if has_to else v.global_position)
			_order[id] = _now()
			continue
		var gap: = Vector2(v.global_position.x - here.x, v.global_position.z - here.z).length()
		if gap > BOND_KEEP:
			var post: = here + _own_bearing(team, here) * BOND_BEHIND
			if game.map != null and game.map.covers(post):
				post = game.map.nearest_free_vehicle(post)
			v.order_to(Vector3(post.x, 0.0, post.z))
		_order[id] = _now()




func _run_lifts(team: int, squads: Array) -> void :
	_advance_lifts(team)
	_maybe_start_lift(team, squads)


func _advance_lifts(team: int) -> void :
	for id in _lift.keys():
		var st: Dictionary = _lift[id]
		var v: Vehicle = instance_from_id(id) as Vehicle
		var sq: Squad = st.squad





		if v != null and is_instance_valid(v) and v.team != team:
			continue



		var limit: = SUPPORT_MAX if int(st.stage) == Lift.SUPPORT else LIFT_TIMEOUT
		if v == null or not is_instance_valid(v) or v.dead or v.tracks_dead\
		or sq == null or not is_instance_valid(sq)\
		or sq.alive().is_empty() or _now() - float(st.since) > limit:
			if v != null and is_instance_valid(v):
				CARRIER_DRIVE.release(v)
			if v != null and is_instance_valid(v) and v.bay != null:
				if v.bay.aboard() > 0:
					v.bay.unload(st.at)
				else:




					v.bay.release_claims()
			_lift.erase(id)
			continue

		match int(st.stage):
			Lift.GATHER:
				var here: Vector3 = sq.centre()
				v.order_to(here)
				_order[id] = _now()
				if v.global_position.distance_to(here) > LIFT_PICKUP:
					continue



				for m in sq.alive():
					v.bay.order_aboard(m.body)
				var want: int = maxi(1, int(sq.alive().size() * LIFT_ENOUGH))
				if v.bay.aboard() >= want:
					st.stage = Lift.RUN
					st.since = _now()
					v.bay.release_claims()
			Lift.RUN:
				var drop: = _debus_point(st.at, v.global_position)


				if MECH.on:
					if float(st.get("drop_t", - INF)) < _now() - 4.0:
						st.drop_t = _now()
						var found: Vector3 = MECH.drop_point(game, v.global_position, st.at, 
							MECH.threats(sq, st.at))
						if found != Vector3.INF:
							st.drop = found
					if st.has("drop"):
						drop = st.drop


				CARRIER_DRIVE.drive_to(v, drop, sq)
				if MECH.on and st.has("drop"):
					CARRIER_DRIVE.screen_ahead(game, v, drop, MECH.threats(sq, st.at))
				_order[id] = _now()
				if v.global_position.distance_to(drop) <= LIFT_DROP:
					CARRIER_DRIVE.release(v)
					v.bay.unload(st.at)
					if MECH.on and st.has("drop"):
						_mech_drops += 1
						_mech_support += 1
						st.stage = Lift.SUPPORT
						st.since = _now()
						st.quiet = _now()
					else:
						_lift.erase(id)
			Lift.SUPPORT:
				_support(id, st, v, sq)







func _support(id: int, st: Dictionary, v: Vehicle, sq) -> void :
	var now: = _now()
	var mid: Vector3 = sq.centre()
	var pts: Array = MECH.threats(sq, mid)
	if pts.is_empty():
		pts = MECH.threats(sq, st.at)
	if not pts.is_empty():
		st.quiet = now
	if now - float(st.get("quiet", now)) > SUPPORT_QUIET or v.global_position.distance_to(mid) > 110.0:
		_lift.erase(id)
		return
	if pts.is_empty():
		return
	var t: Vector3 = MECH.centre_of(pts)
	var want: = Vector3.INF
	var advancing: bool = sq.cmd == Squad.Cmd.ASSAULT or sq.cmd == Squad.Cmd.CAPTURE\
	or sq.attack_moving()
	if advancing and MECH.open_ground(game, v.team, mid, t):
		want = MECH.shield_point(sq, v, t)
		if want == Vector3.INF:
			return
	else:
		if not st.has("post") or now - float(st.get("post_t", - INF)) > SUPPORT_POST_KEEP:
			var back: = Vector3(mid.x - t.x, 0.0, mid.z - t.z)
			var perp: = Vector3( - back.z, 0.0, back.x)
			var side: = 1.0 if perp.dot(v.global_position - mid) >= 0.0 else -1.0
			st.post = MECH.support_post(game, st.get("drop", v.global_position), pts, side)
			st.post_t = now
		want = st.post
	if want == Vector3.INF:
		return
	if v.dest == Vector3.INF or (v.dest as Vector3).distance_to(want) > 2.5:
		if v.global_position.distance_to(want) > 3.0:
			v.order_to(want)
			_order[id] = now




func _debus_point(objective: Vector3, from: Vector3) -> Vector3:
	var back: = from - objective
	back.y = 0.0
	if back.length() < 1.0:
		back = Vector3.FORWARD
	var p: = objective + back.normalized() * CARRIER_POST
	if game.map != null and game.map.covers(p):
		p = game.map.nearest_free_vehicle(p)
	return Vector3(p.x, 0.0, p.z)








func _maybe_start_lift(team: int, squads: Array) -> void :
	var carrier: Vehicle = null
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.tracks_dead or v.player or not SupplyNet.mine(game, v):
			continue
		if v.team != team or not v.is_transport() or v.bay == null:
			continue
		if _lift.has(v.get_instance_id()) or v.bay.aboard() > 0:
			continue
		if _theirs(v):
			continue


		if mounted != null and v.is_logistics():
			continue

		if bonded(v) != null:
			continue
		carrier = v
		break
	if carrier == null:
		return

	var best: Squad = null
	var best_gain: = LIFT_MIN
	var best_at: = Vector3.INF
	for sq in squads:
		if sq.in_contact() or sq.breach != Squad.Breach.NONE:
			continue
		if sq.cmd_at == Vector3.ZERO:
			continue



		if taxi_attack_on and TRENCH_RUSH_FS.foundation_on and not (sq.cmd == Squad.Cmd.ASSAULT or sq.cmd == Squad.Cmd.FLANK_L
				or sq.cmd == Squad.Cmd.FLANK_R):
			continue
		var here: Vector3 = sq.centre()
		var walk: float = here.distance_to(sq.cmd_at)
		if walk < LIFT_MIN:
			continue


		if carrier.global_position.distance_to(here) > walk * 0.8:
			continue














		var gain: = walk
		if sq.cmd == Squad.Cmd.ASSAULT or sq.cmd == Squad.Cmd.FLANK_L\
		or sq.cmd == Squad.Cmd.FLANK_R:
			gain += ASSAULT_LIFT_BONUS
		if gain < best_gain:
			continue
		best_gain = gain
		best = sq
		best_at = sq.cmd_at
	if best == null:
		return
	_lift[carrier.get_instance_id()] = {
		"squad": best, "stage": Lift.GATHER, "at": best_at, "since": _now()}
	_lifts_run += 1


func _gate_of(team: int) -> Vector3:
	if net != null and team < net.gates.size() and net.gates[team] != Vector3.INF:
		return net.gates[team]
	if game.arena != null and team < game.arena.spawns.size():
		return game.arena.spawns[team]
	return Vector3.ZERO


func _now() -> float:
	return float(SimClock.ms()) * 0.001














func summary(team: int) -> String:
	var hulls: = 0
	var carriers: = 0
	var grads: = 0
	var air: = 0
	var flying: = 0




	var kinds: = PackedStringArray()
	for v: Vehicle in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team:
			continue



		if v.heli != null:
			air += 1
			if v.heli.airborne():
				flying += 1
			continue
		if v.is_battery():
			grads += 1
			continue
		if v.is_logistics() or v.tracks_dead:
			continue
		hulls += 1
		kinds.append(Vehicle.KIND_NAME[v.kind])
		if v.is_transport():
			carriers += 1
	var out: = ""
	if hulls > 0:




		var job: = ""
		for id in _lift:
			var sq = (_lift[id] as Dictionary).get("squad")
			if is_instance_valid(sq):
				job += "%s " % Squad.CMD_NAME[sq.cmd]
		out += " hull=%d(%d apc) lift=%d/%d%s" % [hulls, carriers, _lift.size(), 
			_lifts_run, (" carrying:%s" % job.strip_edges()) if job != "" else ""]
		if _rides_run > 0 or not _ride.is_empty():
			out += " ride=%d/%d" % [_ride.size(), _rides_run]
		if _mech_drops > 0:
			out += " mech=%d drops %d stayed" % [_mech_drops, _mech_support]

		out += RTS_HULL_WALK.line()

		if _bonds_run > 0:
			out += " bonds=%d" % _bonds_run
		out += " kinds=%s" % "+".join(kinds)
	if grads > 0:
		out += " grad=%d" % grads






	if air > 0:
		out += " air=%d/%d" % [flying, air]
	return out
