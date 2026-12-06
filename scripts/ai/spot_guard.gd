class_name SpotGuard
extends RefCounted
































static var on: = not UserArgs.args.has("--nospotguard")


const LEGS: = 0.5
const LEGS_SQ: = LEGS * LEGS

const SHARE: = 0.7

const GAIN: = 0.25


const WINDOW: = 1.0



const FIRE_AT: = 2.0


const VETO_S: = 6.0
const VETO_SPOT: = 0.6

const VETO_MOVERS_S: = 1.5

const VETO_SLOW: = 0.35


static var fired: = 0


static func count_fired() -> void :
	if not TickCrew.phase or TickCrew.tally(&"SpotGuard.fired"):
		fired += 1


static var vetoed: = 0


var _w0: = Vector3.INF

var spot_t: = 0.0

var _acts: = 0
var _act_at: = Vector3.INF

var _lifts: = 0
var _lift_at: = -1000000
const LIFT_RUN_MS: = 90000



static var win_ticks: = 30








func close(br: SoldierBrain) -> void :
	var b: Soldier = br.body
	var ticks: = b.spot_ticks
	var legs: = b.spot_legs
	b.spot_ticks = 0
	b.spot_legs = 0
	var here: = b.global_position

	var wt: = maxi(int(round(WINDOW * float(Engine.physics_ticks_per_second))), 1)
	if win_ticks != wt:
		win_ticks = wt
	if not on or br.net_stub or _out(b) or _w0 == Vector3.INF:
		_w0 = here
		spot_t = 0.0
		return
	var gain: = Vector2(here.x - _w0.x, here.z - _w0.z).length()
	_w0 = here
	if float(legs) >= SHARE * float(ticks) and gain < GAIN and not _there(b):
		spot_t += float(ticks) / float(Engine.physics_ticks_per_second)
	else:
		spot_t = 0.0

		b.spot_faces.clear()

		if _act_at != Vector3.INF and Vector2(here.x - _act_at.x, 
				here.z - _act_at.z).length() > 1.0:
			_acts = 0
			_act_at = Vector3.INF
	if spot_t >= FIRE_AT:
		spot_t = 0.0
		_act(br, b)







static var near_on: bool = not UserArgs.args.has("--oldspotnear")
const THERE_M: = 0.9


static func _there(b: Soldier) -> bool:

	if not near_on or not b.spot_faces.is_empty() or b.is_on_wall():
		return false
	var here: = b.global_position
	var goal: = Vector3.INF
	if b.keeping_station():
		goal = b.station_at
	elif b.path_index < b.path.size():
		goal = b.path[b.path.size() - 1]
	if goal == Vector3.INF or goal.x == INF:
		return false
	return Vector2(goal.x - here.x, goal.z - here.z).length() <= THERE_M



static func _out(b: Soldier) -> bool:
	return b.dead or b.downed or b.carrier != null or b.seated or b.rope_by != null\
	or b.drowning()


func _act(br: SoldierBrain, b: Soldier) -> void :
	if b.crew_ticked and TickCrew.phase:
		TickCrew.note(SpotGuard.count_fired)
	else:
		fired += 1
	_acts += 1
	_act_at = b.global_position
	var against: = PackedStringArray()
	var normals: = PackedVector3Array()
	var movers: = 0
	for i in b.get_slide_collision_count():
		var c: = b.get_slide_collision(i)
		var n: = c.get_normal()
		if absf(n.y) > 0.6:
			continue
		var coll: = c.get_collider()
		var what: = _name_of(coll, br.game, b.global_position)

		if coll is Soldier or coll is Vehicle:
			movers += 1
			if not against.has(what):
				against.append(what)
			continue
		var flat: = Vector3(n.x, 0.0, n.z).normalized()
		var dup: = false
		for m in normals:
			if m.dot(flat) > 0.97:
				dup = true
		if not dup:
			normals.append(flat)
			against.append(what)





	var hold: = VETO_S * float(_acts)
	var pressed: = 0
	for f in b.spot_faces:
		var dup: = false
		for m in normals:
			if m.dot(f) > 0.97:
				dup = true
		if not dup:
			normals.append(f)
			pressed += 1
	if pressed > 0 and against.is_empty():
		against.append("the wall he was walking into" if pressed == 1 else "two faces of a corner")


	var pv: = Vector3(b._planar_velocity.x, 0.0, b._planar_velocity.z)
	if pv.length_squared() <= 0.0001:
		pv = Vector3(b._route_dir.x, 0.0, b._route_dir.z)
	if normals.is_empty() and pv.length_squared() > 0.0001:
		normals.append( - pv.normalized())
		if movers == 0:




			against.append("nothing he touched (body: real %.2f m/s, slide %.2f, floor %s, y %.2f, stride %d/%d, tick %s, paused %s)" % [
				b.get_real_velocity().length(), Vector2(b.velocity.x, b.velocity.z).length(), str(b.is_on_floor()), 
				b.global_position.y, int(b.lod_stride), int(b._lod_k), str(b.is_physics_processing()), 
				str(b.get_tree().paused if b.is_inside_tree() else false)])
		else:
			hold = VETO_MOVERS_S
	var was: = _doing(br, b)
	var done: = _release(br, b)


	b.spot_veto = normals
	b.spot_veto_at = b.global_position
	b.spot_veto_until = SimClock.ms() + int(hold * 1000.0)
	var line: = "%s %s ran on the spot %.0f s at %s%s: %s; against %s; %s" % [
		PlayLog.thing(b), b.name, FIRE_AT, PlayLog.at(b), 
		(" (time %d there)" % _acts) if _acts > 1 else "", was, 
		", ".join(against) if not against.is_empty() else "-", done]

	if _acts >= SpotFree.AFTER_ACTS:
		var put: = SpotFree.lift(br, b, _lifts if SimClock.ms() - _lift_at < LIFT_RUN_MS else 0)
		if put != Vector3.INF:
			line += "; lifted over it to %.1f,%.1f,%.1f" % [put.x, put.y, put.z]
			_lifts = _lifts + 1 if SimClock.ms() - _lift_at < LIFT_RUN_MS else 1
			_lift_at = SimClock.ms()
			_acts = 0
			_act_at = Vector3.INF
	if PlayLog.on:
		PlayLog.note("STUCK", line)
	else:
		print("[stuck] " + line)




static func _doing(br: SoldierBrain, b: Soldier) -> String:
	var s: = "state %s" % br.state_name()
	if b.keeping_station():
		s += ", steered at (%.1f,%.1f)" % [b.station_at.x, b.station_at.z]
	elif b.path_index < b.path.size():
		var e: Vector3 = b.path[b.path.size() - 1]
		s += ", route to (%.1f,%.1f)" % [e.x, e.z]
	if br.cp != null:
		s += ", slot (%.1f,%.1f)" % [br.cp.position.x, br.cp.position.z]
	if br.squad != null and br.squad.escort.has(br):
		s += ", escorting"
	if br.has_order():
		s += ", under an order"


	if br.suspended:
		s += ", brain off"
	var team = b.mortar_team if b.mortar_team != null else b.atgm_team
	if team != null and is_instance_valid(team):
		s += ", crew %s" % str(team.status() if team.has_method("status") else team.get("state"))
	return s





static func _release(br: SoldierBrain, b: Soldier) -> String:
	if br.squad != null and br.squad.escort.has(br):
		br.squad._drop_escort(br)
		return "let go of the escort"
	var st: = br.state
	if st in [SoldierBrain.State.ADVANCE, SoldierBrain.State.MOVE_TO_COVER, 
			SoldierBrain.State.REPOSITION, SoldierBrain.State.MANOEUVRE]:
		br._mass_path_failed()
		return "the place given up, re-deciding"
	if st in [SoldierBrain.State.IN_COVER, SoldierBrain.State.PEEK]:
		if br.cp != null:
			br.cp.reserved_by = null
			br.cp.last_released_at = br._now() + 5.0
			br.cp = null
		b.halt()
		br._goto(SoldierBrain.State.ADVANCE)
		return "the slot given up, re-deciding"
	if st in [SoldierBrain.State.RESUPPLY, SoldierBrain.State.FETCH_CRATE]:


		br._crate_target = null
		b.halt()
		if br.gun_run != null:
			br._back_to_gun()
		else:
			br._goto(SoldierBrain.State.ADVANCE)
		return "the crate given up"
	b.end_station()
	return "held off it"







static func _name_of(coll, game, at: Vector3) -> String:
	if coll == null or not is_instance_valid(coll):
		return "?"
	if coll is Soldier:
		return "a man"
	if coll is Vehicle:
		return "a hull"
	var p = coll.get_parent()
	var pn: = String(p.name) if p != null else ""
	if String(coll.name).begins_with("Trunks"):
		return "a tree"
	if pn.begins_with("Trench"):
		return "a trench's side"
	var arena = game.get("arena") if game != null else null
	if arena != null:
		for i in arena._near_boxes(at, 3.0, arena.boxes.size()):
			var b: Dictionary = arena.boxes[i]
			if b.get("body") != coll:
				continue
			if (b.get("window", Vector3.ZERO) as Vector3).length_squared() > 0.5:
				return "a window's sill"
			if b.get("fence", false):
				return "a fence"


			if b.get("frail", false) and b.get("rammable", false) and not b.get("dress", true):
				return "sandbags (box %d)" % int(b.id)
			if arena.building_at(b.center, 0.3) != null:
				return "a house's wall"
			return "a wall (box %d)" % int(b.id)
	return (pn + "/" + String(coll.name)).left(40)




static func holding(b: Soldier) -> bool:
	var here: = b.global_position
	if SimClock.ms() > b.spot_veto_until\
	or Vector2(here.x - b.spot_veto_at.x, here.z - b.spot_veto_at.z).length() > VETO_SPOT:
		b.spot_veto = PackedVector3Array()
		return false
	return true




static func note_face(b: Soldier, n: Vector3) -> void :
	for m in b.spot_faces:
		if m.dot(n) > 0.97:
			return
	if b.spot_faces.size() >= 3:
		b.spot_faces.remove_at(0)
	b.spot_faces.append(n)





static func veto(b: Soldier, v: Vector3) -> Vector3:
	if not holding(b):
		return v
	var cut: = false
	for n in b.spot_veto:
		var d: = v.x * n.x + v.z * n.z
		if d < 0.0:
			v.x -= n.x * d
			v.z -= n.z * d
			cut = true
	if cut:
		if not TickCrew.phase or TickCrew.tally(&"SpotGuard.vetoed"):
			vetoed += 1
		if v.x * v.x + v.z * v.z < VETO_SLOW * VETO_SLOW:
			v.x = 0.0
			v.z = 0.0
	return v
