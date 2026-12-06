class_name SquadHulls
extends RefCounted
































static var point_on: bool = not UserArgs.args.has("--oldhullpoint")
static var detach_on: bool = not UserArgs.args.has("--nohulldetach")

const SQUAD_FORMATION: = preload("res://scripts/ai/squad_formation.gd")

static var detached: = 0





static func ordered(drill, at: Vector3, face: Vector3) -> int:
	drill._to_point.clear()
	if not point_on or Net.puppet():
		return 0
	var sq = drill.sq
	if sq == null or not is_instance_valid(sq) or not sq.player or (sq.hulls as Array).is_empty():
		return 0
	var L = sq.leader
	if L == null or not is_instance_valid(L) or L.body == null:
		return 0
	var lp: Vector3 = L.body.global_position
	var f: = Vector3(face.x, 0.0, face.z)
	if f.length_squared() < 0.0001:
		f = Vector3(at.x - lp.x, 0.0, at.z - lp.z)
	if f.length_squared() < 0.0001:
		f = drill.heading
	var sent: = 0
	var k: = 0
	for v in sq.hulls:
		if v == null or not is_instance_valid(v) or v.dead:
			continue


		if v == drill.ride_hull and drill.riding():
			continue
		if v.heli != null or v.bridger != null:
			continue
		var side: = -1.0 if k % 2 == 0 else 1.0
		var row: = float(k / 2)
		k += 1
		if v.tracks_dead or drill._flat(v.global_position, lp) <= drill.HULL_FAR:
			continue
		var off: = Vector2(side * drill.HULL_SIDE * (0.6 if v.is_transport() else 1.0), 
			- (drill.HULL_BEHIND + row * 9.0))
		var spot: Vector3 = SQUAD_FORMATION.place(at, f, off)
		var id: int = v.get_instance_id()
		drill._to_point[id] = spot
		drill._hull_at[id] = spot
		v.order_to(spot)
		sent += 1
	return sent





static func keeps(drill, v, lp: Vector3) -> bool:
	if drill._to_point.is_empty():
		return false
	var sq = drill.sq
	if drill.firm or sq == null or int(sq.cmd) != Squad.Cmd.MOVE:
		drill._to_point.clear()
		return false
	var id: int = v.get_instance_id()
	if not drill._to_point.has(id):
		return false
	if drill._flat(v.global_position, lp) <= drill.HULL_FAR:
		drill._to_point.erase(id)
		return false
	return true





static func detach(cl, v) -> bool:
	if not detach_on or v == null or not is_instance_valid(v) or not (v is Vehicle) or v.dead:
		return false
	var game = cl.game
	var sq = SquadBook.squad_of_hull(game, v)
	if sq == null or int(sq.team) != int(cl.team):
		return false
	var id: int = v.get_instance_id()
	var driven: = false
	var d = sq.drill
	if d != null:
		var had: Vector3 = d._hull_at.get(id, Vector3.INF)
		driven = had != Vector3.INF and v.dest != Vector3.INF and d._flat(v.dest, had) < d.HULL_MOVE
		if d.ride_hull == v and d.riding():
			d._end_ride(false)
		d.hull_alone.erase(id)
		d._hull_at.erase(id)
		d._to_point.erase(id)
	SquadBook.detach_hull(game, v)
	if driven and (v.bay == null or v.bay.aboard() == 0):
		v.stop()
	detached += 1

	if not (cl.net_held is Array):
		cl.selected_vehicles.erase(v)
	if PlayLog.on:
		PlayLog.note("SQUAD", "squad %d let its %s go: %d hulls left" % [int(sq.callsign), PlayLog.thing(v), 
			(sq.hulls as Array).size()])
	return true
