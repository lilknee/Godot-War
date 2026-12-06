class_name HouseClear
extends RefCounted





















static var on: bool = not UserArgs.args.has("--nohouseclear")


const CLEAR_MAX: = 120.0
const STEPS_MAX: = 8

const DOOR_TRIES: = 3
const ARRIVE_R: = 3.2
const ARRIVE_SHARE: = 0.4
const STACK_CAP: = 7.0
const STACK_CAP_STAIR: = 9.0
const PEEK_S: = 1.8
const ENTRY_CAP: = 6.0
const ENTRY_CAP_STAIR: = 16.0
const SAME_STOREY: = 1.6


const POST_OUT: = 0.75
const POST_PAST: = 0.5
const BEHIND_PAST: = 1.5


const STAIR_BACK: = 1.1
const STAIR_SIDE: = 0.9

const FOOT_R: = 6.0


static var begun: = 0
static var doors_taken: = 0
static var stairs_taken: = 0

var b = null
var since: = 0.0

var k: = 0

var step: = {}
var steps: = 0
var rooms_cleared: = 0
var storeys_taken: = 0
var ended: = ""

var held_last: Array = []
var _last_go: = Vector3.INF
var _progress_t: = 0.0
var _tries: = {}


var blk:
	get:
		return self
var graph:
	get:
		return self



static func fits(building) -> bool:
	return building != null and not building.fallen and building.get("block") == null\
	and building.get("hall") == null and building.get("fob_owner") == null\
	and building.get("rooms") != null and not (building.rooms as Array).is_empty()




static func make(building, into: Vector3, now: float):
	var c = new()
	c.b = building
	c.since = now
	c._progress_t = now
	c._last_go = into
	c.k = c.storey_at(into)
	return c




static func has_step(sq, building, at: Vector3) -> bool:
	if not on or not fits(building):
		return false
	var c = make(building, at, 0.0)
	return not (c._next_step(sq, at) as Dictionary).is_empty()


func storey_at(p: Vector3) -> int:
	return 1 if b.upstairs(p) else 0




func locate(p: Vector3) -> Vector3i:
	if not b.contains(p):
		return Vector3i(-1, -1, -1)
	var kk: = storey_at(p)
	return Vector3i(0, kk, _room_of(p) if kk == 0 else -1)


func _room_of(p: Vector3) -> int:
	var r = b.room_at(Vector3(p.x, 0.0, p.z))
	return (b.rooms as Array).find(r) if r != null else -1







const NEAR_ROOM: = 0.8


func _room_near(p: Vector3) -> int:
	var ri: = _room_of(p)
	if ri >= 0 or not preload("res://scripts/ai/cqb_home.gd").clear_last_on or not b.contains(p):
		return ri
	var q: = Vector2(p.x, p.z)
	var best: = NEAR_ROOM
	var rooms: Array = b.rooms
	for i in rooms.size():
		var rr: Rect2 = rooms[i].rect
		var dx: = maxf(maxf(rr.position.x - q.x, 0.0), q.x - rr.end.x)
		var dz: = maxf(maxf(rr.position.y - q.y, 0.0), q.y - rr.end.y)
		var d: = sqrt(dx * dx + dz * dz)
		if d < best:
			best = d
			ri = i
	return ri



func _foes(sq) -> Array:
	var out: Array = []
	var g = sq.game
	if g == null or g.get("soldiers") == null:
		return out
	for e in g.soldiers:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == int(sq.team):
			continue
		if b.contains(e.global_position):
			out.append(e)
	return out



func floors_held(sq) -> Array:
	var out: Array = []
	for e in _foes(sq):
		var kk: = storey_at(e.global_position)
		if not out.has(kk):
			out.append(kk)
	return out


func held_any(sq) -> bool:
	return not _foes(sq).is_empty()



func lead(sq, live: Array) -> Vector3:
	var inside: Array = []
	var mid: = Vector3.ZERO
	for m in live:
		var p: Vector3 = m.body.global_position
		if b.contains(p):
			inside.append(p)
			mid += p
	if inside.is_empty():
		return sq.centre()
	mid /= float(inside.size())
	var best: = INF
	var at: Vector3 = inside[0]
	for p: Vector3 in inside:
		var d: = p.distance_squared_to(mid)
		if d < best:
			best = d
			at = p
	return at




func advance(sq, live: Array, now: float) -> bool:
	if not step.is_empty():
		steps += 1
		if String(step.kind) == "stair":
			k = clampi(int(step.k) + int(step.get("dk", 1)), 0, 1)
			storeys_taken += 1
			stairs_taken += 1
		else:
			rooms_cleared += 1
			doors_taken += 1
		_progress_t = now
		_last_go = step.go
	if now - _progress_t > CLEAR_MAX:
		ended = "time"
		return false
	if steps >= STEPS_MAX:
		ended = "doorways"
		return false

	if live.size() < preload("res://scripts/ai/cqb_home.gd").clear_min():
		ended = "too few"
		return false
	var at: = lead(sq, live)
	k = storey_at(at) if b.contains(at) else k
	var next: = _next_step(sq, at)
	if next.is_empty():
		if ended == "":
			ended = "swept"
		return false
	var key: = "%s:%d:%d" % [String(next.kind), int(next.k), int(next.room)]
	_tries[key] = int(_tries.get(key, 0)) + 1
	if int(_tries[key]) > DOOR_TRIES:
		ended = "no way in"
		return false
	step = next
	sq.breach_at = next.at
	sq.breach_into = next.peek
	return true


func _next_step(sq, at: Vector3) -> Dictionary:
	var foes: = _foes(sq)
	held_last = []
	for e in foes:
		var kk: = storey_at(e.global_position)
		if not held_last.has(kk):
			held_last.append(kk)
	if foes.is_empty():
		return {}
	var here_k: int = storey_at(at) if b.contains(at) else k
	if held_last.has(here_k):

		if here_k == 1:
			ended = "with him"
			return {}
		var mine: = _room_near(at)
		var best: = INF
		var his: = -1
		for e in foes:
			var p: Vector3 = e.global_position
			if storey_at(p) != 0:
				continue
			var r: = _room_near(p)
			if r < 0 or r == mine:
				ended = "with him"
				return {}
			var d: = Vector2(p.x - at.x, p.z - at.z).length()
			if d < best:
				best = d
				his = r
		if his < 0 or mine < 0:

			ended = "outside" if mine < 0 and not b.contains(at) and preload("res://scripts/ai/cqb_home.gd").clear_last_on\
			else "with him"
			return {}
		var hop: = _door_toward(mine, his)
		if hop.is_empty():
			ended = "no doorway"
			return {}
		return _room_step(hop.o, at, int(hop.room))

	if not b.has_upper:
		return {}
	return _stair_step(here_k == 0)




func _door_toward(from: int, to: int) -> Dictionary:
	var edges: Array = []
	for o in b.openings:
		if not o.is_door or o.exterior:
			continue
		var n: Vector3 = o.normal
		n.y = 0.0
		if n.length() < 0.05:
			continue
		n = n.normalized()
		var ra: = _room_of(o.pos + n * 0.95)
		var rb: = _room_of(o.pos - n * 0.95)
		if ra < 0 or rb < 0 or ra == rb:
			continue
		edges.append([ra, rb, o])
	var prev: = {from: []}
	var queue: Array = [from]
	while not queue.is_empty():
		var r: int = queue.pop_front()
		if r == to:
			break
		for e: Array in edges:
			var other: = -1
			if int(e[0]) == r:
				other = int(e[1])
			elif int(e[1]) == r:
				other = int(e[0])
			if other < 0 or prev.has(other):
				continue
			prev[other] = [r, e[2]]
			queue.append(other)
	if not prev.has(to) or (prev[to] as Array).is_empty():
		return {}
	var cur: = to
	var hop: Array = prev[cur]
	while int(hop[0]) != from:
		cur = int(hop[0])
		hop = prev[cur]
		if hop.is_empty():
			return {}
	return {"o": hop[1], "room": cur}




func _room_step(o, at: Vector3, room: int) -> Dictionary:
	var n: Vector3 = o.normal
	n.y = 0.0
	n = n.normalized()

	var c: Vector3 = o.pos
	var out: Vector3 = n if Vector3(at.x - c.x, 0.0, at.z - c.z).dot(n) >= 0.0 else - n
	return {"kind": "room", "deep": true, "s": 0, "k": 0, "room": room, "c": c, "w": preload("res://scripts/ai/cqb_home.gd").door_w(o), 
		"at": c + out * 1.15, "peek": c - out * 1.0, "go": c - out * 2.3}




func _stair_step(up: bool) -> Dictionary:
	var foot: Vector3 = b.stair_foot
	var head: = Vector3(b.stair_head.x, b.upper_y, b.stair_head.z)
	var dir: = Vector3(head.x - foot.x, 0.0, head.z - foot.z)
	var line: PackedVector3Array = b.stair_line
	if dir.length() < 0.4 and line.size() >= 3:
		dir = Vector3(line[2].x - line[1].x, 0.0, line[2].z - line[1].z)
	if dir.length() < 0.05:
		return {}
	dir = dir.normalized()
	if up:

		var mid: = Vector3(b.upper_rect.get_center().x, b.upper_y, b.upper_rect.get_center().y)
		var inw: = Vector3(mid.x - head.x, 0.0, mid.z - head.z)
		inw = inw.normalized() if inw.length() > 0.3 else dir
		return {"kind": "stair", "dk": 1, "s": 0, "k": 0, "room": -1, "c": foot, "dir": dir, 
			"at": foot - dir * STAIR_BACK, "peek": head, "go": head + inw * 1.8}
	return {"kind": "stair", "dk": -1, "s": 0, "k": 1, "room": -1, "c": head, "dir": - dir, 
		"at": head + dir * STAIR_BACK, "peek": foot, "go": foot - dir * 1.5}



func hot_stair() -> bool:
	return stair_step() and int(step.get("dk", 1)) > 0








func stair_plan() -> Dictionary:
	var head: Vector3 = step.peek
	var go: Vector3 = step.go
	var inw: = Vector3(go.x - head.x, 0.0, go.z - head.z)
	inw = inw.normalized() if inw.length() > 0.05 else Vector3.ZERO
	var d: Vector3 = step.dir
	return {"from": step.at, "hold": Vector3.INF, "hold2": Vector3.INF, "toss": true, 
		"frame": (step.at as Vector3) + Vector3.UP * 1.3 + Vector3( - d.z, 0.0, d.x) * 0.5, 
		"t1": [head + inw * 0.3, head + inw * 1.0, head + inw * 1.8, head + inw * 2.6], "t2": []}


func entry_goal() -> Vector3:
	return step.go if not step.is_empty() else _last_go


func last_go() -> Vector3:
	return _last_go


func stair_step() -> bool:
	return not step.is_empty() and String(step.kind) == "stair"


func stack_cap() -> float:
	return STACK_CAP_STAIR if stair_step() else STACK_CAP


func peek_s() -> float:
	return PEEK_S


func entry_cap() -> float:
	return ENTRY_CAP_STAIR if stair_step() else ENTRY_CAP




func stack_posts(sq) -> Array:
	if step.is_empty():
		return [sq.breach_at, sq.breach_at]
	if stair_step():


		var d: Vector3 = step.dir
		var side: = Vector3( - d.z, 0.0, d.x)
		var at: Vector3 = (step.at as Vector3) - d * 1.6
		return [at + side * 1.5, at - side * 1.5]
	var c: Vector3 = step.c
	var out: Vector3 = (step.at as Vector3) - c
	out.y = 0.0
	out = out.normalized()
	var along: = Vector3( - out.z, 0.0, out.x)
	var past: float = float(step.w) * 0.5 + POST_PAST
	return [c + out * POST_OUT + along * past, c + out * POST_OUT - along * past]



func stack_behind(sq) -> Array:
	if step.is_empty():
		return [sq.breach_at, sq.breach_at]
	if stair_step():
		var d: Vector3 = step.dir
		var side: = Vector3( - d.z, 0.0, d.x)
		var at: Vector3 = (step.at as Vector3) - d * 2.8
		return [at + side * 1.8, at - side * 1.8]
	var c: Vector3 = step.c
	var out: Vector3 = (step.at as Vector3) - c
	out.y = 0.0
	out = out.normalized()
	var along: = Vector3( - out.z, 0.0, out.x)
	var past: float = float(step.w) * 0.5 + BEHIND_PAST
	return [c + out * POST_OUT + along * past, c + out * POST_OUT - along * past]



func arrived(live: Array, into: Vector3) -> bool:
	var n: = 0
	for m in live:
		var p: Vector3 = m.body.global_position
		if absf(p.y - into.y) < SAME_STOREY and Vector2(p.x - into.x, p.z - into.z).length() < ARRIVE_R:
			n += 1
	return live.size() > 0 and n >= maxi(1, int(ceil(live.size() * ARRIVE_SHARE)))




func enemy_near(sq, into: Vector3, _now: float) -> bool:
	if step.is_empty():
		return false
	if stair_step():
		if int(step.get("dk", 1)) > 0:
			return false
		for e in _foes(sq):
			var p: Vector3 = e.global_position
			if storey_at(p) == 0 and Vector2(p.x - into.x, p.z - into.z).length() < FOOT_R:
				return true
		return false
	for e in _foes(sq):
		var p: Vector3 = e.global_position
		if storey_at(p) == 0 and _room_of(p) == int(step.room):
			return true
	return false




func frag_point(sq, into: Vector3, at: Vector3, now: float) -> Vector3:
	var best: = INF
	var pick: = Vector3.INF
	for id in sq.known:
		var kn: Dictionary = sq.known[id]
		if now - float(kn.time) > 8.0:
			continue
		var p: Vector3 = kn.pos
		if absf(p.y - into.y) > SAME_STOREY or not b.contains(p):
			continue
		var d: = Vector2(p.x - into.x, p.z - into.z).length()
		if d < 7.0 and d < best:
			best = d
			pick = p
	if pick != Vector3.INF:
		return Vector3(pick.x, into.y, pick.z)
	var fwd: = into - at
	fwd.y = 0.0
	return into + (fwd.normalized() if fwd.length() > 0.05 else Vector3.ZERO) * 1.5




func same_room(here: Vector3, p: Vector3) -> bool:
	if not b.contains(here):
		return true
	if not b.contains(p):
		return false
	var ka: = storey_at(here)
	if ka != storey_at(p):
		return false
	if ka == 1:
		return true
	var ra: = _room_of(here)
	var rb: = _room_of(p)
	return ra < 0 or rb < 0 or ra == rb


func describe() -> String:
	if step.is_empty():
		return "no step"
	return "house %s%s k%d room %d held %s" % [String(step.kind), " down" if int(step.get("dk", 1)) < 0 else "", 
		int(step.k), int(step.room), str(held_last)]
