extends RefCounted












































static var on: = UserArgs.args.has("--mechsquads") and not UserArgs.args.has("--nomechsquad")





















static var made_on: = on and not UserArgs.args.has("--nomechmade")


const BONDED: = 240.0

const SQUAD_NUMBERS: = preload("res://scripts/core/squad_numbers.gd")



const ROSTER: = [
	SoldierClass.Kind.RIFLEMAN, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.ROCKET, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.MEDIC, SoldierClass.Kind.ROCKET, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.RIFLEMAN, 
	SoldierClass.Kind.ROCKET, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.ROCKET, 
	SoldierClass.Kind.RIFLEMAN]
const SIZE: = 14

const MIN_MEN: = 7


const MOUNT_FAR: = 60.0

const REMOUNT_AFTER: = 20.0



const RIDE_THREAT: = 40.0


const UNIT: = 210


const OWED_EVERY: = 3.0



const MEND_EVERY: = 2.0
const MEND_BELOW: = 0.6
const MEND_CLEAR: = 70.0
const MEND_ARMOUR_CLEAR: = 160.0
const MEND_NEAR: = 80.0


static var spawned: = 0
static var owed_joined: = 0
static var mends: = 0
static var made: = 0
static var bonded: = 0






static func carrier_kind(team: int) -> int:
	var k: = Vehicle.team_kind(Vehicle.Kind.BMP, team)
	if team >= 0 and team < Game.factions.size()\
	and not Faction.fields(Game.faction_of(team), k):
		return -1
	if Vehicle.ROLE[k] != Vehicle.Kind.APC:
		return -1
	return k



static func fields(team: int) -> bool:
	return on and carrier_kind(team) >= 0




static func carrier_of(sq, mobile: = true) -> Vehicle:
	if sq == null or not is_instance_valid(sq):
		return null
	for v in sq.hulls:
		if v == null or not is_instance_valid(v) or not (v is Vehicle) or v.dead:
			continue
		if v.heli != null or v.bay == null or not v.is_transport():
			continue
		if mobile and v.tracks_dead:
			continue
		return v
	return null



static func is_mech(sq) -> bool:
	if not on or sq == null or not is_instance_valid(sq):
		return false
	return sq.has_meta(&"mech") or carrier_of(sq, false) != null




static func wants_roof(s: Soldier, v: Vehicle) -> bool:
	if not on or s == null or v == null or v.bay == null or s.cls == null:
		return false
	if v.heli != null or v.bay.top_capacity() <= 0 or v.bay.inside_capacity() <= 0:
		return false
	return s.cls.kind == SoldierClass.Kind.ROCKET




static func cap(sq) -> int:
	var n: = SquadBook.CAP
	if not on:
		return n
	var v: = carrier_of(sq, false)
	if v != null and v.bay != null:
		n = maxi(n, v.bay.inside_capacity() + v.bay.top_capacity())
	elif sq != null and is_instance_valid(sq) and sq.has_meta(&"mech"):
		n = maxi(n, SIZE)
	return n





static func mount_far(sq, fallback: float) -> float:
	if sq != null and is_instance_valid(sq) and sq.has_meta(&"mind_on_foot"):
		return INF
	return MOUNT_FAR if is_mech(sq) else fallback



static func ride_threat(sq, fallback: float) -> float:
	return RIDE_THREAT if is_mech(sq) else fallback




static func load_text(v: Vehicle) -> String:
	if v == null or not is_instance_valid(v) or v.bay == null:
		return ""
	var inside: = 0
	var top: = 0
	if v.net_puppet:
		return ""
	inside = v.bay.inside.size()
	top = v.bay.on_top.size()
	if inside + top == 0:
		return ""
	if top == 0:
		return "%d IN" % inside
	return "%d IN · %d ON TOP" % [inside, top]







static func spawn(game: Node, team: int, at: Vector3, factory: Node, men: int) -> Vehicle:
	if game == null:
		return null
	var k: = carrier_kind(team)
	if k < 0:
		k = Vehicle.Kind.APC
	var v: Vehicle = game.spawn_rts_vehicle(team, at, k, factory)
	if v == null:
		return null
	men = clampi(men, 1, SIZE)
	var kinds: Array = ROSTER.slice(0, men)
	var owed: Array = ROSTER.slice(men)
	var sq: Squad = game._spawn_squad(team, game.squads.size(), at, kinds)
	if sq == null:
		return v
	sq.set_meta(&"mech", true)
	if not owed.is_empty():
		sq.set_meta(&"mech_owed", owed)
	sq.player = game.human_team(team)
	sq.hulls.append(v)
	if sq.player:
		_made(game, sq)
	bond(sq)
	board_all(sq, v)
	spawned += 1
	return v





static func premade(game: Node, sq: Squad, u) -> void :
	if not made_on or game == null or sq == null or not is_instance_valid(sq)\
	or carrier_of(sq, false) == null:
		return
	sq.set_meta(&"mech", true)
	bond(sq)
	if not sq.player or sq.formed:
		return
	_made(game, sq, int(u.get_meta(&"callsign", 0)) if u != null else 0)



	sq.set_meta(&"premade", true)
	if u != null and sq.callsign > 0:
		u.set_meta(&"callsign", sq.callsign)
	made += 1




static func _made(game: Node, sq: Squad, want: = 0) -> void :

	var nf: int = SQUAD_NUMBERS.force_of(sq)
	var n: = want if want > 0 and SQUAD_NUMBERS.of_number(game, sq.team, want, nf) == null\
	else SQUAD_NUMBERS.free_number(game, sq.team, nf)
	sq.name = "%s_Squad_%d" % [Game.TEAM_NAME[sq.team % Game.TEAM_NAME.size()], n]
	sq.formed = true
	sq.callsign = n
	sq.standing = 0
	sq.standing_until = 0
	SquadBook._lead_by_rank(sq)




static func bond(sq) -> void :
	if not made_on or sq == null or not is_instance_valid(sq):
		return
	for m in sq.alive():
		m.served = maxf(m.served, BONDED)
	sq.bond = maxf(sq.bond, BONDED + sq.fight_xp)
	bonded += 1




static func squad_of_carrier(game: Node, v, team: int) -> Squad:
	if not made_on or v == null or not is_instance_valid(v) or not (v is Vehicle):
		return null
	var sq: = SquadBook.squad_of_hull(game, v)
	if sq == null or sq.team != team or sq.alive().is_empty() or not is_mech(sq):
		return null
	return sq if carrier_of(sq, false) == v else null




static func board_all(sq: Squad, v: Vehicle) -> void :
	if v == null or v.bay == null:
		return
	for m in sq.alive():
		if m.body == null or m.body.carrier != null:
			continue
		var top: = wants_roof(m.body, v) and v.bay.top_room()


		if not v.bay.embark(m.body, top, false):
			v.bay.embark(m.body, not top, false)






static func board_own(sq: Squad) -> int:
	if sq == null or not is_instance_valid(sq):
		return 0
	var n: = 0
	for m in sq.alive():
		if m.body == null or m.body.carrier != null or m.body.dead or m.body.downed:
			continue
		for v in sq.hulls:
			if v == null or not is_instance_valid(v) or v.dead or v.bay == null or v.heli != null:
				continue
			var top: bool = wants_roof(m.body, v) and v.bay.top_room()
			if v.bay.embark(m.body, top, false) or v.bay.embark(m.body, not top, false):
				n += 1
				break
	return n





static func tick(sq, drill) -> void :
	if not on or sq == null or not is_instance_valid(sq) or sq.game == null:
		return
	var now: = float(SimClock.ms()) * 0.001
	if sq.has_meta(&"mech_owed") and now >= float(sq.get_meta(&"mech_owed_t", 0.0)):
		sq.set_meta(&"mech_owed_t", now + OWED_EVERY)
		_owed(sq)
	if now >= float(sq.get_meta(&"mech_mend_t", 0.0)):
		sq.set_meta(&"mech_mend_t", now + MEND_EVERY)
		_mend(sq, drill)




static func _owed(sq) -> void :
	var owed: Array = sq.get_meta(&"mech_owed", [])
	if owed.is_empty() or sq.alive().is_empty():
		sq.remove_meta(&"mech_owed")
		return
	var game: Node = sq.game
	var net = game.get("supply")
	if net == null or not net.has_method(&"has_men"):
		return
	if not net.has_men(sq.team, 1):
		return
	var from: = _home_door(game, sq)
	if from == Vector3.INF:
		return
	net.spend_men(sq.team, 1)
	var b = game.spawn_rts_infantry(sq.team, from, int(owed[0]))
	owed.remove_at(0)
	if owed.is_empty():
		sq.remove_meta(&"mech_owed")
	else:
		sq.set_meta(&"mech_owed", owed)
	if b == null:
		return
	SquadBook.join(game, sq, [b])
	owed_joined += 1


static func _home_door(game: Node, sq) -> Vector3:
	var net = game.get("supply")
	if net == null:
		return Vector3.INF
	var c: Vector3 = sq.centre()
	var best: = Vector3.INF
	var best_d: = INF
	for want in [Facility.Kind.BARRACKS, Facility.Kind.FACTORY]:
		for f in net.facilities:
			if not is_instance_valid(f) or f.team != sq.team or not f.built or f.kind != want:
				continue
			var d: float = c.distance_squared_to(f.global_position)
			if d < best_d:
				best_d = d
				best = f.spawn_point()
		if best != Vector3.INF:
			return best
	for f in net.fobs:
		if is_instance_valid(f) and f.team == sq.team and f.built:
			var d: float = c.distance_squared_to(f.global_position)
			if d < best_d:
				best_d = d
				best = f.global_position

	if best == Vector3.INF and game.has_method("_home"):
		best = game._home(sq.team)
	return best









static func _mend(sq, drill) -> void :
	var game: Node = sq.game
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null or L.body.dead:
		return
	if drill != null and (drill.riding() or drill.marching()):
		return

	if not sq.player and (sq.cmd == Squad.Cmd.ASSAULT or sq.cmd == Squad.Cmd.FLANK_L
			or sq.cmd == Squad.Cmd.FLANK_R):
		return
	var jobs: = RepairJobs.of(game)
	if jobs == null:
		return
	for v in sq.hulls:
		if v == null or not is_instance_valid(v) or not (v is Vehicle) or v.dead or v.heli != null:
			continue
		if not RepairJobs.needs(v):
			continue
		if not v.tracks_dead and float(v.hp) >= v.max_hp() * MEND_BELOW:
			continue
		if v.global_position.distance_to(L.body.global_position) > MEND_NEAR:
			continue
		if _enemy_near(sq, v.global_position):
			if jobs.active(v) and int(sq.cmd) == Squad.Cmd.HOLD:
				jobs.cancel(v)
			continue
		var fresh: = not jobs.active(v)
		if jobs.start(v, sq.team) == TrenchNet.NONE:
			continue
		var at: = jobs.order_point(v)

		if fresh or int(sq.cmd) != Squad.Cmd.HOLD or (sq.cmd_at as Vector3).distance_to(at) > 1.0:
			if Squad.work_on:
				sq.order_work(at)
			for m in sq.alive():
				if m.body == null or m.body.carrier != null or m.body.downed:
					continue
				if m.build_ordered and m.build_job_at.distance_to(at) < 0.5:
					continue
				m.order_build_at(at)
			mends += 1
		return


static func _enemy_near(sq, at: Vector3) -> bool:
	var r2: = MEND_CLEAR * MEND_CLEAR
	for id in sq.known:
		var p: Vector3 = (sq.known[id] as Dictionary).get("pos", Vector3.INF)
		if p != Vector3.INF and Vector2(p.x - at.x, p.z - at.z).length_squared() < r2:
			return true
	var a2: = MEND_ARMOUR_CLEAR * MEND_ARMOUR_CLEAR
	for p: Vector3 in sq.armour_positions():
		if Vector2(p.x - at.x, p.z - at.z).length_squared() < a2:
			return true
	return false
