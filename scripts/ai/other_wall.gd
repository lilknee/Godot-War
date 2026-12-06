class_name OtherWall
extends RefCounted



































static var on: = not UserArgs.args.has("--nootherwall")



const TURN_ON: = 0.45
const TURN_OFF: = 0.15

const HOLD: = 2.5


const PROBE: = 3.6


const STANDOFF: = 0.48

const FACE_MIN: = 0.3


const CREST_BEHIND: = -0.25

const ARRIVED: = 0.45

const CROWN_REACH: = 1.0






const CROSS_MAX: = 6.0
const GIVE_UP_HOLD: = 12.0


var slot: CoverPoint = null

var _for: CoverPoint = null
var _since: = -100.0


var _at_t: = -100.0
var _think_t: = -100.0
var _gave_up: = -100.0

static var turns: = 0
static var given_up: = 0



func fight_slot(cp: CoverPoint) -> CoverPoint:
	if slot != null and _for == cp and cp != null:
		return slot
	return cp




func crossing(body: Node3D) -> bool:
	if slot == null:
		return false
	var p: = body.global_position
	if Vector2(p.x - slot.position.x, p.z - slot.position.z).length() > ARRIVED:
		return true
	_at_t = float(SimClock.ms()) * 0.001
	return false


func clear() -> void :
	slot = null
	_for = null




func think(game: Node, cp: CoverPoint, mark: Vector3, peeking: bool, now: float) -> void :
	if not on or cp == null or not _turnable(game, cp):
		clear()
		return
	if slot != null and _for != cp:
		clear()


	if now - _think_t > 1.0:
		_at_t = now
	_think_t = now
	if slot != null and now - maxf(_since, _at_t) > CROSS_MAX:
		clear()
		_gave_up = now
		if not TickCrew.phase or TickCrew.tally(&"OtherWall.given_up"):
			given_up += 1
		return

	if peeking or mark == Vector3.INF or now - _since < HOLD:
		return
	var e: = cp.exposure_from(mark)
	if slot != null:
		if e < TURN_OFF:
			clear()
			_since = now
		return
	if e > TURN_ON and now - _gave_up >= GIVE_UP_HOLD:
		var s: = find(game, cp, mark)
		if s != null:
			slot = s
			_for = cp
			_since = now
			if not TickCrew.phase or TickCrew.tally(&"OtherWall.turns"):
				turns += 1





static func _turnable(game: Node, cp: CoverPoint) -> bool:
	return cp.kind != CoverPoint.Kind.HIGH and not cp.low and cp.position.y < -0.5\
	and not cp.roofed and not cp.window and not cp.upper\
	and cp.carrier == null and game != null and game.trench != null\
	and game.trench.contains_point(cp.position)





static func find(game: Node, cp: CoverPoint, mark: Vector3) -> CoverPoint:
	var tr = game.trench
	var n: = Vector3(cp.normal.x, 0.0, cp.normal.z)
	if n.length_squared() < 0.0001:
		return null
	n = n.normalized()
	var from: = cp.position
	var x: Dictionary = tr.traversal_between(from, from + n * PROBE, true, PROBE)
	if x.is_empty() or bool(x.get("entering", true)):
		return null
	var crest: Vector3 = x["crest"]
	var out: Vector3 = x["direction"]
	out.y = 0.0
	if out.length_squared() < 0.0001:
		return null
	out = out.normalized()
	var to_mark: = Vector3(mark.x - from.x, 0.0, mark.z - from.z)
	if to_mark.length_squared() < 0.01 or out.dot(to_mark.normalized()) < FACE_MIN:
		return null
	var floor_y: float = (x["inside"] as Vector3).y
	var s: = CoverPoint.new()
	s.kind = CoverPoint.Kind.TRENCH
	s.position = Vector3(crest.x - out.x * STANDOFF, floor_y, crest.z - out.z * STANDOFF)
	s.normal = - out
	s.half_width = cp.half_width
	s.brace_at = crest
	s.mount_at = crest


	s.mass_lip = crest
	var crown: = crest
	var depth: = CROWN_REACH
	for i in range(1, 11):
		var d: = CROWN_REACH * float(i) / 10.0
		var q: = Vector3(crest.x + out.x * d, 0.0, crest.z + out.z * d)
		var y: float = tr.drawn_ground_y(q)
		if y > crown.y:
			crown = Vector3(q.x, y, q.z)
	s.mass_crown = crown
	s.mass_depth = depth
	return s




static func crest_toward(crest: Vector3, here: Vector3, mark: Vector3) -> Vector3:
	if not on or crest.x == INF or mark == Vector3.INF:
		return crest
	var to_c: = Vector2(crest.x - here.x, crest.z - here.z)
	var to_m: = Vector2(mark.x - here.x, mark.z - here.z)
	if to_c.length_squared() < 0.0001 or to_m.length_squared() < 0.01:
		return crest
	if to_c.normalized().dot(to_m.normalized()) < CREST_BEHIND:
		return Vector3.INF
	return crest
