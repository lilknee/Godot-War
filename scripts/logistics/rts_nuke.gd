class_name RtsNuke
extends RefCounted


















































const HEADROOM: = 600.0


const MIN_VALUE: = 12.0

const CLEAR_PAD: = 30.0



const TOPPLED: = 0.15

const GAP: = 300.0



const SILO_AFTER: = 420.0
const SILO_BANK: = 1800.0

const AIM_EVERY: = 12.0


const RUN_PAST: = 25.0

const NUKE_SILO: = preload("res://scripts/logistics/nuke_silo.gd")

static var ai_nukes: = not UserArgs.args.has("--noainukes")

var game: Node = null
var net: SupplyNet = null

var pictures: = {}
var bought: = 0
var called: = 0

var why: = {}
var _last: = {}


func setup(g: Node, n: SupplyNet) -> void :
	game = g
	net = n


func _now() -> float:
	return float(SimClock.ms()) * 0.001




func buy_wanted(team: int) -> bool:

	if not ai_nukes or not NukeStrike.offered() or net == null or game == null:
		return false
	if net.nuke_pending(team) or not net.tech_open(team):
		return false
	var trainer: = int(CommandLayer.TOOL_TRAINER[CommandLayer.Tool.NUKE])
	if trainer == Facility.Kind.HELIPAD and NukeStrike.any_live():
		return false
	if net.producer(team, trainer, false) == null:
		return false
	return net.balance(team) >= RtsSettings.cost(CommandLayer.Tool.NUKE) + HEADROOM





func silo_wanted(team: int, match_t: float) -> bool:
	if not ai_nukes or not NukeStrike.offered() or not NUKE_SILO.enabled or net == null:
		return false
	if not Faction.builds(Game.faction_of(team), Facility.Kind.SILO) or not net.tech_open(team):
		return false
	if net.facility_count(team, Facility.Kind.SILO) > 0:
		return false
	for f in net.facilities:
		if is_instance_valid(f) and f.team == team and f.kind == Facility.Kind.SILO:
			return false
	if match_t < SILO_AFTER:
		return false
	return net.balance(team) >= float(Facility.cost(Facility.Kind.SILO)) + SILO_BANK




static func enemy_silo(team: int) -> Dictionary:
	if not NUKE_SILO.enabled or not NukeStrike.offered():
		return {}
	var best: = {}
	for s in NUKE_SILO.live:
		if s == null or not is_instance_valid(s.fac) or int(s.fac.team) == team\
		or not bool(s.counting()):
			continue
		var f: Node3D = s.fac
		if best.is_empty() or float(s.left) < float(best.left):
			best = {"at": f.target_centre() if f.has_method("target_centre") else f.global_position, 
				"ref": f, "left": float(s.left)}
	return best


var _aimed: = {}





func plan(team: int) -> void :
	if Net.puppet() or net == null or game == null or not NukeStrike.offered():
		return
	_evacuate(team)
	if not ai_nukes:
		return
	if NUKE_SILO.enabled:
		_aim(team)
		return
	if net.nukes_ready(team) <= 0 or NukeStrike.any_live():
		return
	if _now() - float(_last.get(team, - INF)) < GAP:
		return
	var pic: RtsPicture = pictures.get(team)
	if pic == null:
		return
	var best: = target(team, pic)
	if best.is_empty():
		why[team] = "holding: nothing seen worth it"
		return
	var heading: = Vector3.FORWARD
	if game.has_method("inward_of"):
		heading = game.inward_of(team)
	if not net.take_nuke(team):
		return
	if game.call_nuke(team, best.at, heading):
		_last[team] = _now()
		called += 1
		why[team] = "dropped on (%.0f, %.0f), worth %.1f" % [best.at.x, best.at.z, float(best.value)]
		if game.get("_log"):
			print("[nuke-ai] team %d %s" % [team, why[team]])
	else:
		net.stock_nuke(team)







func _aim(team: int) -> void :
	var s = NUKE_SILO.armed_of(team)
	if s == null:
		return
	if _now() - float(_aimed.get(team, - INF)) < AIM_EVERY and bool(s.target_set):
		return
	_aimed[team] = _now()
	var pic: RtsPicture = pictures.get(team)
	var at: = Vector3.INF
	var worth: = 0.0
	if pic != null:
		var best: = target(team, pic)
		if not best.is_empty():
			at = best.at
			worth = float(best.value)
		else:
			var here: Vector3 = s.fac.global_position
			var near: = INF
			for table: Dictionary in [pic.bases, pic.sheds]:
				for id in table:
					var m: Dictionary = table[id]
					if int(m.team) == team or not clear(team, m.at):
						continue
					var d: = here.distance_to(m.at)
					if d < near:
						near = d
						at = Vector3((m.at as Vector3).x, 0.0, (m.at as Vector3).z)
	if at == Vector3.INF and game.has_method("inward_of"):
		var from: Vector3 = s.fac.global_position
		var guess: Vector3 = from + (game.inward_of(team) as Vector3) * 220.0
		if clear(team, guess):
			at = guess
	if at == Vector3.INF:
		return
	if bool(s.target_set) and (s.target as Vector3).distance_to(at) < 20.0:
		return
	s.set_target(at)
	why[team] = "silo aimed at (%.0f, %.0f), worth %.1f, %.0f s to go" % [at.x, at.z, worth, float(s.left)]
	if game.get("_log"):
		print("[nuke-ai] team %d %s" % [team, why[team]])






var evacuated: = 0


func _evacuate(team: int) -> void :
	var n: = NukeStrike.current()
	if n == null or n.burst or n.team == team or not NukeStrike.enabled:
		return
	if int(n.delivery) != NukeStrike.Delivery.MISSILE:
		return
	var gz: Vector3 = n.gz
	var r: = NukeStrike.DOWN_R + RUN_PAST
	var cmd = game.get("rts_commander") if game != null else null
	if cmd == null:
		return
	for sq in cmd._my_squads(team):
		var c: Vector3 = sq.centre()
		var off: = Vector3(c.x - gz.x, 0.0, c.z - gz.z)
		if off.length() >= r:
			continue
		var way: = off.normalized() if off.length() > 1.0 else Vector3.RIGHT
		var to: = Vector3(gz.x, 0.0, gz.z) + way * (r + 10.0)
		cmd._assign(sq, {"at": to, "task": RtsCommander.Task.SCOUT, "score": 99.0, "ref": null})
		evacuated += 1
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead or v.team != team or v.heli != null:
			continue
		var o: Vector3 = v.global_position - gz
		o.y = 0.0
		if o.length() >= r:
			continue
		var w: = o.normalized() if o.length() > 1.0 else Vector3.RIGHT
		var dest: = Vector3(gz.x, 0.0, gz.z) + w * (r + 14.0)
		if v.dest == Vector3.INF or (v.dest as Vector3).distance_to(dest) > 6.0:
			v.order_to(dest)





func target(team: int, pic: RtsPicture) -> Dictionary:
	var pts: Array = []
	for c in pic.contact_list():
		pts.append([c.pos, 0])
	for h in pic.hull_list():
		pts.append([h.at, 1])
	for id in pic.bases:
		pts.append([(pic.bases[id] as Dictionary).at, 2])
	for id in pic.sheds:
		pts.append([(pic.sheds[id] as Dictionary).at, 2])
	var best: = {}
	var best_v: = MIN_VALUE - 0.001
	for cand in pts:
		var c: Vector3 = cand[0]
		var v: = 0.0
		for q in pts:
			var p: Vector3 = q[0]
			var d: = Vector2(p.x - c.x, p.z - c.z).length()
			match int(q[1]):
				0:
					v += 1.0 if d <= NukeStrike.KILL_R else (0.5 if d <= NukeStrike.DOWN_R
						else (TOPPLED if d <= NukeStrike.STUN_R and NukeStrike.topple_on else 0.0))
				1:
					v += 4.0 if d <= NukeStrike.HULL_KILL_R else (1.5 if d <= NukeStrike.HULL_HURT_R else 0.0)
				_:
					v += 6.0 if d <= NukeStrike.HOUSE_R else 0.0
		if v > best_v and clear(team, c):
			best_v = v
			best = {"at": Vector3(c.x, 0.0, c.z), "value": v}
	return best




func clear(team: int, at: Vector3) -> bool:
	var r: = NukeStrike.DOWN_R + CLEAR_PAD
	var flat: = Vector2(at.x, at.z)
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and s.team == team\
		and Vector2(s.global_position.x, s.global_position.z).distance_to(flat) < r:
			return false
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team\
		and Vector2(v.global_position.x, v.global_position.z).distance_to(flat) < r:
			return false
	for f in net.fobs:
		if is_instance_valid(f) and f.team == team\
		and Vector2(f.global_position.x, f.global_position.z).distance_to(flat) < r:
			return false
	for f in net.facilities:
		if is_instance_valid(f) and f.team == team\
		and Vector2(f.global_position.x, f.global_position.z).distance_to(flat) < r:
			return false
	return true
