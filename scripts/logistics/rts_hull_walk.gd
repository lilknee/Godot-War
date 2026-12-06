class_name RtsHullWalk
extends RefCounted























const HULL_WALK: = preload("res://scripts/ai/hull_walk.gd")
const MECH: = preload("res://scripts/ai/mech_assault.gd")

static var on: bool = UserArgs.args.has("--aihullwalk")


const BREAK: = 34.0

const NEAR: = 32.0

const LANE_MIN: = 38.0

const MAX_S: = 150.0
const LOSS: = 0.5

static var led: = 0
static var broke: = 0
static var called_off: = 0


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


static func _key(at: Vector3) -> String:
	return "%d,%d" % [roundi(at.x / 8.0), roundi(at.z / 8.0)]




static func attack_pass(force, g: Dictionary, at: Vector3, weak: bool) -> void :
	if not on or not HULL_WALK.on:
		return
	var now: = float(SimClock.ms()) * 0.001
	if g.has("walk"):
		var st: Dictionary = g.walk
		var hv: = instance_from_id(int(st.hull)) as Vehicle
		var w = hv.hull_walk if hv != null and is_instance_valid(hv) else null
		var why: = ""
		if hv == null or not is_instance_valid(hv) or hv.dead or hv.tracks_dead:
			why = "the hull is lost"
		elif w == null or w.men.is_empty():
			why = "its men are out of it"
		elif weak:
			why = "nobody there"
		elif _flat(st.at, at) > 12.0:
			why = "another objective"
		elif now - float(st.since) > MAX_S:
			why = "too long on the way"
		elif w.men.size() <= int(float(st.n) * (1.0 - LOSS)):
			why = "half of them down"
		elif _flat(hv.global_position, st.stop) < 5.0 or _flat(hv.global_position, at) <= BREAK + 3.0:
			why = "at the break"
		if why == "":
			w.keep(now)
			return
		if w != null:
			w.end(why)
		if why == "at the break":
			broke += 1
		else:
			called_off += 1
		g.erase("walk")
		g["walk_done"] = _key(at)
		if force != null and force.has_method(&"_event"):
			force._event(int(st.team), "F%d THE WALK BEHIND: %s -- %s" % [int(g.get("id", 0)), 
				"the section goes in from behind the hull" if why == "at the break" else "called off", why])
		return
	if weak or String(g.get("walk_done", "")) == _key(at):
		return
	var game: Node = force.game
	var cmd = force.cmd
	var back: Vector3 = force._back(g)
	var roles: Dictionary = g.get("roles", {})

	var lead: Vehicle = null
	for v in g.hulls:
		var hv2: Vehicle = v
		if hv2 == null or not is_instance_valid(hv2) or hv2.dead or hv2.tracks_dead or hv2.hull_walk != null\
		or not HULL_WALK.can_cover(hv2) or cmd.armour.busy(hv2) or hv2.pit != null:
			continue
		var r: = String(roles.get(hv2.get_instance_id(), "armour"))
		if r == "tech":
			continue
		if _flat(hv2.global_position, at) < BREAK + LANE_MIN:
			continue
		lead = hv2
		break
	if lead == null:
		return

	var pick = null
	var best: = NEAR
	for sq in g.secs:
		if sq == null or not is_instance_valid(sq) or sq.in_contact() or (sq.alive() as Array).size() < 3:
			continue
		if sq.cmd != Squad.Cmd.ASSAULT and sq.cmd != Squad.Cmd.CAPTURE:
			continue
		var c: Vector3 = sq.centre()
		var d: = _flat(c, lead.global_position)
		if d >= best or _flat(c, at) < BREAK + LANE_MIN:
			continue
		if not MECH.open_ground(game, lead.team, c, at):
			continue
		best = d
		pick = sq
	if pick == null:
		return
	var w2 = HULL_WALK.attach(game, lead, pick.alive(), false)
	if w2 == null:
		return
	w2.keep(now)
	var stop: Vector3 = force._free_vehicle(at + back * BREAK)
	g["walk"] = {"hull": lead.get_instance_id(), "sq": pick.get_instance_id(), "at": at, "stop": stop, 
		"since": now, "n": (pick.alive() as Array).size(), "team": lead.team}
	led += 1
	if force.has_method(&"_event"):
		force._event(lead.team, "F%d THE WALK BEHIND: a section of %d goes in behind the %s, open ground to %d m short"
			%[int(g.get("id", 0)), (pick.alive() as Array).size(), str(Vehicle.KIND_NAME[lead.kind]), int(BREAK)])




static func driven(force, g: Dictionary, hv: Vehicle) -> bool:
	if not on or not g.has("walk"):
		return false
	var st: Dictionary = g.walk
	if int(st.hull) != hv.get_instance_id():
		return false
	force._drive(hv, st.stop)
	return true



static func line() -> String:
	if led == 0:
		return ""
	return " walk=%d led %d at the break %d called off" % [led, broke, called_off]
