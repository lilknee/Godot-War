class_name BlockClear
extends RefCounted






















static var on: bool = not UserArgs.args.has("--noblockclear")















static var floors_on: bool = not UserArgs.args.has("--oldblocksweep")


const CLEAR_MAX: = 420.0

const KNOWN_FRESH: = 14.0



const ARRIVE_R: = 3.2
const ARRIVE_SHARE: = 0.4


const DOOR_R: = 4.0

const STACK_CAP: = 7.0
const STACK_CAP_STAIR: = 9.0
const PEEK_S: = 1.8
const ENTRY_CAP: = 6.0
const ENTRY_CAP_STAIR: = 15.0
const APPROACH_CAP: = 45.0




const POST_SIDE: = 1.0
const BEHIND_OUT: = 0.7
const BEHIND_SIDE: = 0.6


const HALL_SHORT: = 4.5
const HALL_SIDE: = 0.7


const ENEMY_R: = 5.0
const SAME_STOREY: = 1.5


const ROOM_SENSE: = preload("res://scripts/ai/room_sense.gd")
const _ROOMS: = [PanelLayout.Room.W_YARD, PanelLayout.Room.E_YARD, PanelLayout.Room.S_W, 
	PanelLayout.Room.S_MID, PanelLayout.Room.S_E]

var b = null
var blk = null
var L: PanelLayout = null
var since: = 0.0

var k: = 0

var step: = {}
var done: = {}
var steps: = 0
var rooms_cleared: = 0
var storeys_taken: = 0
var ended: = ""
var _hall_mid: = 0.0
var _last_go: = Vector3.INF

var _progress_t: = 0.0

var _seen: = {}

var _deep: = {}


var _sweeps: = 0
const SWEEPS_MAX: = 6

var held_last: Array = []



static var resync_on: bool = not UserArgs.args.has("--oldclearstorey")
static var resyncs: = 0



func _men_storey(live: Array) -> int:
	var count: = {}
	for m in live:
		if m == null or m.body == null or not is_instance_valid(m.body):
			continue
		var p: Vector3 = m.body.global_position
		if not b.contains(p):
			continue
		var kk: int = blk.storey_of(p)
		if kk >= 0:
			count[kk] = int(count.get(kk, 0)) + 1
	var best: = -1
	var best_n: = 0
	for kk: int in count:
		if int(count[kk]) > best_n:
			best_n = int(count[kk])
			best = kk
	return best




func _roof_down(sq, live: Array) -> Dictionary:
	var held: = floors_held(sq)
	var below: = false
	for hk: int in held:
		if hk < L.storeys:
			below = true
	if not below:
		return {}
	var here: Vector2 = L.to_local(lead(sq, live))
	var near: int = clampi(int(floor(here.x / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)
	var order: Array = []
	for s in L.sections.size():
		order.append(s)
	order.sort_custom( func(x, y): return absi(int(x) - near) < absi(int(y) - near))
	for s: int in order:
		if blk.stair_alive(s, L.storeys - 1) and blk.cell[blk.chunk_index(s, L.storeys - 1)] == 1:
			return {"kind": "stair", "dk": -1, "s": s, "k": L.storeys, "room": PanelLayout.Room.STAIR, 
				"at": L.roof_door(s), "peek": L.landing_point(s, L.storeys - 1), "go": L.landing_point(s, L.storeys - 1)}
	return {}


static func make(building, into: Vector3, now: float) -> BlockClear:
	var c: = BlockClear.new()
	c.b = building
	c.blk = building.block
	c.L = c.blk.layout
	c.since = now
	c._progress_t = now
	c._hall_mid = (PanelLayout.YARD_V + PanelLayout.HALL_V) * 0.5
	c.k = clampi(c.L.storey_of_y(into.y), 0, c.L.storeys - 1)
	c._last_go = into

	var loc: Vector3i = c.blk.graph.locate(into)
	if loc.x >= 0 and loc.z >= 0:
		c.done[c._key(loc.x, loc.y, loc.z)] = true
	return c


func _key(s: int, kk: int, room: int) -> String:
	return "%d:%d:%d" % [s, kk, room]





func lead(sq, live: Array) -> Vector3:
	var inside: Array = []
	var mid: = Vector3.ZERO
	for m in live:
		var p: Vector3 = m.body.global_position
		if blk.graph.locate(p).x >= 0:
			inside.append(p)
			mid += p
	var to: Vector3 = step.go if not step.is_empty() else _last_go
	if not inside.is_empty():
		to = mid / float(inside.size())
	var best: = INF
	var at: Vector3 = sq.centre()
	for m in live:
		var p: Vector3 = m.body.global_position
		if not inside.is_empty() and blk.graph.locate(p).x < 0:
			continue
		var d: float = p.distance_squared_to(to)
		if d < best:
			best = d
			at = p
	return at




func floors_held(sq) -> Array:
	var out: Array = []
	var g = sq.game
	if g == null or g.get("soldiers") == null:
		return out
	for e in g.soldiers:
		if not is_instance_valid(e) or e.dead or e.downed or e.surrendered or int(e.team) == int(sq.team):
			continue
		var p: Vector3 = e.global_position
		if not b.contains(p):
			continue
		var kk: int = blk.storey_of(p)
		if kk >= 0 and not out.has(kk):
			out.append(kk)
	return out




func held_any(sq) -> bool:
	return not floors_held(sq).is_empty()



func _remember(sq) -> void :
	for id in sq.known:
		var kn: Dictionary = sq.known[id]
		var p: Vector3 = kn.pos
		var loc: Vector3i = blk.graph.locate(p)
		if loc.x >= 0:
			_seen[loc.y] = p

	for id in sq.perches:
		var pp: Vector3 = sq.perches[id].pos
		var ploc: Vector3i = blk.graph.locate(pp)
		if ploc.x >= 0 and not _seen.has(ploc.y):
			_seen[ploc.y] = pp





func known_inside(sq, now: float) -> Array:
	var out: Array = []
	for id in sq.known:
		var kn: Dictionary = sq.known[id]
		if now - float(kn.time) > KNOWN_FRESH:
			continue
		var p: Vector3 = kn.pos
		var loc: Vector3i = blk.graph.locate(p)
		if loc.x < 0:
			continue
		out.append({"loc": loc, "pos": p})
	if sq.has_method("threat_positions"):
		for p: Vector3 in sq.threat_positions():
			var loc: Vector3i = blk.graph.locate(p)
			if loc.x < 0:
				continue
			out.append({"loc": loc, "pos": p})
	return out





func advance(sq, live: Array, now: float) -> bool:
	if not step.is_empty():
		steps += 1
		match String(step.kind):
			"room":
				done[_key(int(step.s), int(step.k), int(step.room))] = true
				rooms_cleared += 1
			"stair":
				k = clampi(int(step.k) + int(step.get("dk", 1)), 0, L.storeys - 1)
				storeys_taken += 1
			"roof":
				k = L.storeys
				storeys_taken += 1
		if String(step.kind) != "door" and String(step.kind) != "hall":
			_progress_t = now
		_last_go = step.go
	if floors_on:
		_remember(sq)
	if now - (_progress_t if floors_on else since) > CLEAR_MAX:
		ended = "time"
		return false
	if live.size() < ROOM_SENSE.min_men(self, sq):
		ended = "too few"
		return false






	if resync_on:
		var kk: = _men_storey(live)
		if kk >= 0 and kk != k:
			k = kk
			resyncs += 1
	if k >= L.storeys:

		var down: = _roof_down(sq, live) if (resync_on and floors_on) else {}
		if down.is_empty():
			ended = "roof"
			return false
		step = down
		sq.breach_at = down.at
		sq.breach_into = down.peek
		return true
	var at: = lead(sq, live)
	var next: = _next_step(sq, at, now)
	if next.is_empty():
		ended = "swept"
		return false




	var mine: Vector3i = blk.graph.locate(at)
	if mine.x >= 0 and mine.z >= 0 and mine.z != PanelLayout.Room.HALL and mine.y == k\
	and String(next.kind) != "door" and not done.has("door:" + _key(mine.x, k, mine.z)):
		var dstep: = _door_step(mine.x, mine.z, next.at)
		if not dstep.is_empty():
			done["door:" + _key(mine.x, k, mine.z)] = true
			next = dstep

	if floors_on and String(next.kind) == "stair" and int(next.get("dk", 1)) > 0\
	and floors_held(sq).has(int(next.k) + 1):
		next["hot"] = true
	step = next
	sq.breach_at = next.at
	sq.breach_into = next.peek
	return true



func hot_stair() -> bool:
	return not step.is_empty() and bool(step.get("hot", false))









func stair_plan() -> Dictionary:
	var s: int = int(step.s)
	var kk: int = int(step.k)
	var pts: = L.stair_points(s, kk)
	var in0: float = (L.stair_geometry(s).inner as Vector2).x
	var y1: = L.floor_y(kk + 1)
	return {"hold": pts[1].lerp(pts[2], 0.82), "hold2": pts[2].lerp(pts[3], 0.5), "toss": true, 
		"frame": pts[2] + Vector3.UP * 1.3, 
		"t1": [L.to_world(in0 + 2.4, 4.0, y1), L.to_world(in0 + 2.4, 4.3, y1), L.to_world(in0 + 2.4, 3.7, y1), 
			L.to_world(in0 + 2.1, 3.7, y1)], 
		"t2": [L.to_world(in0 + 2.1, 6.0, y1), L.to_world(in0 + 2.4, 6.0, y1), L.to_world(in0 + 2.1, 6.4, y1), 
			L.to_world(in0 + 2.1, 5.6, y1)]}




static var empty_ends: bool = not UserArgs.args.has("--oldperchchase")
static var ended_empty: = 0


func _next_step(sq, at: Vector3, now: float) -> Dictionary:






	if floors_on and empty_ends and floors_held(sq).is_empty():
		held_last = []
		ended_empty += 1
		return {}



	var heard: Dictionary = ROOM_SENSE.step(self, sq, at)
	if not heard.is_empty():
		held_last = floors_held(sq)
		return heard
	var here: Vector2 = L.to_local(at)
	var mine: Vector3i = blk.graph.locate(at)
	var s_here: int = clampi(mine.x if mine.x >= 0 else int(floor(here.x / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)

	var foes: = known_inside(sq, now)
	var best: = INF
	var pick: Dictionary = {}
	var other_k: = -1
	for f in foes:
		var loc: Vector3i = f.loc
		var dk: int = loc.y - k
		if dk == 0:
			var d: float = absf(L.to_local(f.pos).x - here.x)
			if d < best:
				best = d
				pick = f
		elif other_k < 0 or absi(dk) < absi(other_k - k):
			other_k = loc.y
	if not pick.is_empty():
		var loc: Vector3i = pick.loc
		if loc.z == PanelLayout.Room.HALL:




			if mine.x >= 0 and mine.z >= 0 and mine.z != PanelLayout.Room.HALL and mine.y == k:
				return _door_step(mine.x, mine.z, pick.pos)
			return _hall_step(loc.x, pick.pos, here)
		if loc.z == PanelLayout.Room.STAIR or loc.z < 0:
			return _stair_step(loc.x, s_here)
		var st: = _room_step(loc.x, loc.z)
		if not st.is_empty():
			return st


	var held: Array = []
	if floors_on:
		held = floors_held(sq)
		held_last = held
		if not held.has(k):
			var to_k: = other_k
			for hk: int in held:
				if to_k < 0 or absi(hk - k) < absi(to_k - k):
					to_k = hk
			if to_k < 0:
				return {}
			return _stair_step(s_here, s_here, to_k < k)
	elif other_k >= 0 and other_k > k:
		return _stair_step(s_here, s_here)


	var from_u: float = here.x
	if floors_on and _seen.has(k):
		from_u = L.to_local(_seen[k]).x
	var deep: bool = floors_on and _deep.has(k)
	var rooms: Array = []
	for s in L.sections.size():
		if blk.cell[blk.chunk_index(s, k)] == 0:
			continue
		for r in _ROOMS:
			if done.has(_key(s, k, r)):
				continue

			if r == PanelLayout.Room.S_MID and L.joined(s, k) >= 0:
				continue
			var st: = _room_step(s, r)
			if st.is_empty():
				continue
			st["d"] = absf(L.to_local(st.at).x - from_u) + (absf(L.to_local(st.at).x - here.x) * 0.15 if floors_on else 0.0)
			if deep:
				st["deep"] = true
			rooms.append(st)
	if not rooms.is_empty():
		rooms.sort_custom( func(x, y): return float(x.d) < float(y.d))
		return rooms[0]
	if floors_on:


		if not deep:
			_deep[k] = true
		for s in L.sections.size():
			for r in _ROOMS:
				done.erase(_key(s, k, r))
		_sweeps += 1
		if _sweeps > SWEEPS_MAX:
			return {}
		return _next_step(sq, at, now)


	if k < L.storeys - 1:
		return _stair_step(s_here, s_here)
	return {}




func _room_step(s: int, r: int) -> Dictionary:

	if r == PanelLayout.Room.S_MID and L.joined(s, k) >= 0:
		r = L.joined(s, k)
	if not blk.graph._door.has(r):
		return {}
	var d: Array = blk.graph._door[r]
	var mid: Vector2 = d[0]
	var u: float = L.sections[s].u0 + mid.x
	var room_v: float = PanelLayout.YARD_V - 1.6 if mid.y < _hall_mid else PanelLayout.HALL_V + 1.6
	var deep_v: float = room_v + (-1.0 if mid.y < _hall_mid else 1.0)
	var y: = L.floor_y(k)
	return {"kind": "room", "s": s, "k": k, "room": r, 
		"at": L.to_world(u, _hall_mid, y), "peek": L.to_world(u, room_v, y), "go": L.to_world(u, deep_v, y)}





func _door_step(s: int, r: int, him: Vector3) -> Dictionary:
	if not blk.graph._door.has(r):
		return {}
	var d: Array = blk.graph._door[r]
	var mid: Vector2 = d[0]
	var room_side: float = signf((d[1] as Vector2).y - mid.y)
	var u0: float = L.sections[s].u0
	var y: = L.floor_y(k)
	var q: = L.to_local(him)
	var toward: float = signf(q.x - (u0 + mid.x))
	if toward == 0.0:
		toward = 1.0
	return {"kind": "door", "s": s, "k": k, "room": r, 
		"at": L.to_world(u0 + mid.x, mid.y + room_side * 1.2, y), 
		"peek": L.to_world(u0 + mid.x, mid.y - room_side * 0.7, y), 
		"go": L.to_world(u0 + mid.x + toward * 1.5, _hall_mid, y)}




func frag_point(sq, into: Vector3, at: Vector3, now: float) -> Vector3:
	var best: = INF
	var pick: = Vector3.INF
	for id in sq.known:
		var kn: Dictionary = sq.known[id]
		if now - float(kn.time) > 8.0:
			continue
		var p: Vector3 = kn.pos
		if absf(p.y - into.y) > SAME_STOREY:
			continue
		var d: = Vector2(p.x - into.x, p.z - into.z).length()
		if d < ENEMY_R + 2.0 and d < best:
			best = d
			pick = p
	if pick != Vector3.INF:
		return Vector3(pick.x, into.y, pick.z)
	return into + (into - at).normalized() * 1.2





func _stair_step(want: int, near: int, down: = false) -> Dictionary:
	if down:

		var sd: = _stair_section(want, near, true)
		if sd < 0 or k <= 0:
			return {}
		return {"kind": "stair", "dk": -1, "s": sd, "k": k, "room": PanelLayout.Room.STAIR, 
			"at": L.hall_point(sd, k), "peek": L.landing_point(sd, k), "go": L.landing_point(sd, k - 1)}
	var s: = _stair_section(want, near)
	if s < 0:
		return {}
	var top: bool = k >= L.storeys - 1
	return {"kind": "roof" if top else "stair", "s": s, "k": k, "room": PanelLayout.Room.STAIR, 
		"at": L.hall_point(s, k), "peek": L.landing_point(s, k), 
		"go": L.roof_door(s) if top else L.landing_point(s, k + 1)}


func _stair_section(want: int, near: int, down: = false) -> int:

	var rest: Array = []
	for s in L.sections.size():
		if s != want:
			rest.append(s)
	rest.sort_custom( func(x, y): return absi(int(x) - near) < absi(int(y) - near))
	var order: Array = [want]
	order.append_array(rest)
	if down:
		for s in order:
			if k > 0 and blk.stair_alive(s, k - 1) and blk.cell[blk.chunk_index(s, k)] == 1\
			and blk.cell[blk.chunk_index(s, k - 1)] == 1:
				return s
		return -1
	for s in order:
		if blk.stair_alive(s, k) and blk.cell[blk.chunk_index(s, k)] == 1\
		and (k + 1 >= L.storeys or blk.cell[blk.chunk_index(s, k + 1)] == 1):
			return s
	return -1




func _hall_step(s: int, pos: Vector3, here: Vector2) -> Dictionary:
	var q: = L.to_local(pos)
	var toward: float = -1.0 if q.x > here.x else 1.0
	var u: = clampf(q.x + toward * HALL_SHORT, 0.8, L.length - 0.8)
	var y: = L.floor_y(k)
	var him: = L.to_world(q.x, _hall_mid, y)
	return {"kind": "hall", "s": s, "k": k, "room": PanelLayout.Room.HALL, 
		"at": L.to_world(u, _hall_mid, y), "peek": him, "go": him}



func entry_goal() -> Vector3:
	return step.go if not step.is_empty() else _last_go


func last_go() -> Vector3:
	return _last_go


func stair_step() -> bool:
	return not step.is_empty() and (step.kind == "stair" or step.kind == "roof")


func stack_cap() -> float:
	return STACK_CAP_STAIR if stair_step() else STACK_CAP




func peek_s() -> float:
	return PEEK_S + 0.6 if step.get("kind", "") == "door" else PEEK_S


func entry_cap() -> float:
	return ENTRY_CAP_STAIR if stair_step() else ENTRY_CAP



func stack_posts(sq) -> Array:
	var at: Vector3 = sq.breach_at
	var out: Vector3 = at - sq.breach_into
	out.y = 0.0
	if out.length() < 0.05:
		out = Vector3(1, 0, 0)
	out = out.normalized()
	var side: = Vector3( - out.z, 0.0, out.x)
	var w: float = HALL_SIDE if step.get("kind", "") == "hall" else POST_SIDE
	return [at + side * w, at - side * w]




func stack_behind(sq) -> Array:
	var at: Vector3 = sq.breach_at
	var out: Vector3 = at - sq.breach_into
	out.y = 0.0
	if out.length() < 0.05:
		out = Vector3(1, 0, 0)
	out = out.normalized()
	var side: = Vector3( - out.z, 0.0, out.x)
	if step.get("kind", "") == "hall":
		return [at + out * 1.2 + side * 0.5, at + out * 1.2 - side * 0.5]
	return [at + side * 1.9 + out * 0.15, at - side * 1.9 + out * 0.15]



func arrived(live: Array, into: Vector3) -> bool:
	var n: = 0
	for m in live:
		var p: Vector3 = m.body.global_position
		if absf(p.y - into.y) < SAME_STOREY and Vector2(p.x - into.x, p.z - into.z).length() < ARRIVE_R:
			n += 1
	return live.size() > 0 and n >= maxi(1, int(ceil(live.size() * ARRIVE_SHARE)))




func enemy_near(sq, into: Vector3, now: float) -> bool:


	if ROOM_SENSE.on and bool(step.get("heard", false)) and String(step.get("kind", "")) == "room":
		return true



	if floors_on and not step.is_empty() and String(step.kind) == "room" and int(step.k) >= 1\
	and held_last.has(int(step.k)):
		if bool(step.get("deep", false)):
			return true
		if _seen.has(int(step.k)):
			var sl: Vector3i = blk.graph.locate(_seen[int(step.k)])
			if sl.x == int(step.s) and sl.z == int(step.room):
				return true
	for id in sq.known:
		var kn: Dictionary = sq.known[id]
		if now - float(kn.time) > 8.0:
			continue
		var p: Vector3 = kn.pos
		if absf(p.y - into.y) < SAME_STOREY and Vector2(p.x - into.x, p.z - into.z).length() < ENEMY_R:
			return true
	return false




func same_room(here: Vector3, p: Vector3) -> bool:
	var la: Vector3i = blk.graph.locate(here)
	if la.x < 0:
		return true
	var lb: Vector3i = blk.graph.locate(p)
	return lb.x >= 0 and lb.y == la.y and lb.z == la.z


func describe() -> String:
	if step.is_empty():
		return "no step"
	return "%s%s s%d k%d room %d%s" % [String(step.kind), " down" if int(step.get("dk", 1)) < 0 else "", int(step.s), 
		int(step.k), int(step.room), (" held " + str(held_last)) if floors_on else ""]
