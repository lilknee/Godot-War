class_name RtsUgv
extends RefCounted




















static var enabled: = not UserArgs.args.has("--noaiugv")


const ARMOUR_PER: = 2

const HULL_FOR: = [Vehicle.Kind.TANK, Vehicle.Kind.APC, Vehicle.Kind.TECHNICAL, Vehicle.Kind.GRAD, 
	Vehicle.Kind.ARTILLERY, Vehicle.Kind.SAM]


static var stats: = {}


static func _stat(team: int, k: String, n: = 1) -> void :
	var st: Dictionary = stats.get(team, {})
	st[k] = int(st.get(k, 0)) + n
	stats[team] = st



static func want(cmd, team: int) -> int:
	if not enabled or not Vehicle.UGV_HULL.enabled or cmd == null:
		return 0
	if not Faction.fields(Game.faction_of(team), Vehicle.Kind.UGV):
		return 0
	var pic = cmd._pic(team)
	if pic == null:
		return 0
	var armour: = 0
	for id in pic.hulls:
		var h: Dictionary = pic.hulls[id]
		if int(h.get("team", team)) == team or bool(h.get("heli", false)):
			continue
		var k: = int(h.get("kind", -1))
		if k >= 0 and k < Vehicle.ROLE.size() and HULL_FOR.has(Vehicle.ROLE[k]):
			armour += 1
	var n: = ceili(float(armour) / float(ARMOUR_PER))
	if n == 0:
		var dug: = false
		for id in pic.works:
			if int((pic.works[id] as Dictionary).get("team", team)) != team:
				dug = true
				break
		if dug or not (pic.sheds as Dictionary).is_empty():
			n = 1
	return clampi(n, 0, int(RtsSettings.i().ai_ugv_max))



static func have(cmd, team: int) -> int:
	var n: = 0
	for v: Vehicle in cmd.game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team == team and v.kind == Vehicle.Kind.UGV:
			n += 1
	for fac: Facility in cmd.net.facilities:
		if is_instance_valid(fac) and fac.team == team and fac.kind == Facility.Kind.FACTORY:
			n += fac.queue.count(Vehicle.Kind.UGV)

	for c: Dictionary in cmd.net._calls.get(team, []):
		if int(c.get("kind", -1)) == Vehicle.Kind.UGV:
			n += 1
	return n




static func answer(cmd, team: int, hold: float) -> bool:
	var w: = want(cmd, team)
	if w <= 0:
		return false
	var h: = have(cmd, team)
	if w <= h:
		return false
	if not cmd._can_produce(team, Facility.Kind.FACTORY, Vehicle.Kind.UGV):
		return false
	if not cmd._order_unit(team, Facility.Kind.FACTORY, Vehicle.Kind.UGV, hold + float(cmd._lorry_hold(team))):
		return false
	_stat(team, "bought")
	var notes = cmd.get("_last_note")
	if notes is Dictionary:
		notes[team] = "a land drone, for the armour and the works it has seen: %d of %d" % [h + 1, w]
	return true
