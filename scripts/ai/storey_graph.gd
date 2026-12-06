class_name StoreyGraph
extends RefCounted





























const CLIMB_M: = 9.0

const DOOR_STEP: = 0.55

var block = null
var L: PanelLayout = null


var _door: = {}
var _hall_mid: = 0.0


func build(b) -> void :
	block = b
	L = b.layout
	_hall_mid = (PanelLayout.YARD_V + PanelLayout.HALL_V) * 0.5
	_door.clear()


	for w in L.walls:
		if w.section != 0 or w.exterior or w.doors.is_empty():
			continue

		if not w.along_u():
			continue
		for d: Array in w.doors:


			if float(d[2]) <= 0.01 and float(d[1]) <= 0.01:
				continue
			var t: float = d[0]
			var pos_room: int = d[3]
			var neg_room: int = d[4]
			var mid: = Vector2(w.a.x + t, w.a.y)
			var room: = neg_room if pos_room == PanelLayout.Room.HALL else pos_room
			var room_side: = -1.0 if pos_room == PanelLayout.Room.HALL else 1.0
			_door[room] = [mid, mid + Vector2(0.0, DOOR_STEP * room_side), 
				mid - Vector2(0.0, DOOR_STEP * room_side)]


	if not _door.has(PanelLayout.Room.S_MID):
		var m0: = Vector2(PanelLayout.FLAT_W + PanelLayout.STAIR_W * 0.5, PanelLayout.HALL_V)
		_door[PanelLayout.Room.S_MID] = [m0, m0 + Vector2(0.0, DOOR_STEP), m0 - Vector2(0.0, DOOR_STEP)]




func locate(p: Vector3) -> Vector3i:
	var q: = L.to_local(p)
	if q.x < -0.3 or q.x > L.length + 0.3 or q.y < -0.3 or q.y > PanelLayout.DEPTH + 0.3:
		return Vector3i(-1, -1, -1)
	var k: = L.storey_of_y(p.y)
	q.x = clampf(q.x, 0.01, L.length - 0.01)
	q.y = clampf(q.y, 0.01, PanelLayout.DEPTH - 0.01)
	var sr: = L.room_at_local(q)
	if k >= L.storeys:
		return Vector3i(sr.x, k, -1)
	return Vector3i(sr.x, k, sr.y)


func _standing(s: int, k: int) -> bool:
	return block.cell[block.chunk_index(s, k)] == 1



func _hall_joins(k: int, a: int, b: int) -> bool:
	for s in range(mini(a, b), maxi(a, b) + 1):
		if not _standing(s, k):
			return false
	return true



func _roof_joins(a: int, b: int) -> bool:
	for s in range(mini(a, b), maxi(a, b) + 1):
		if not block.roof_alive(s):
			return false
	return true



func _stair_joins(s: int, k0: int, k1: int) -> bool:
	for k in range(mini(k0, k1), maxi(k0, k1)):
		if not block.stair_alive(s, k):
			return false
	return _standing(s, mini(k0, k1)) and (maxi(k0, k1) >= L.storeys or _standing(s, maxi(k0, k1)))



func _pt(s: int, q: Vector2, k: int) -> Vector3:
	return L.to_world(L.sections[s].u0 + q.x, q.y, L.floor_y(k))





func _by_way_of(s: int, r: int, k: int) -> int:
	if r == PanelLayout.Room.S_MID:
		var j: int = L.joined(s, k)
		if j >= 0:
			return j
	return r


func _bay(s: int, j: int, k: int) -> Vector3:
	var u: float = PanelLayout.FLAT_W if j == PanelLayout.Room.S_W else PanelLayout.FLAT_W + PanelLayout.STAIR_W
	return _pt(s, Vector2(u, (PanelLayout.HALL_V + PanelLayout.DEPTH) * 0.5), k)


func _out_of(s: int, r: int, k: int, out: PackedVector3Array) -> void :
	var via: = _by_way_of(s, r, k)
	if via != r:
		out.append(_bay(s, via, k))
		r = via
	if r == PanelLayout.Room.HALL or not _door.has(r):
		return
	var d: Array = _door[r]
	out.append(_pt(s, d[1], k))
	out.append(_pt(s, d[2], k))



func _into(s: int, r: int, k: int, out: PackedVector3Array) -> void :
	var via: = _by_way_of(s, r, k)
	if r == PanelLayout.Room.HALL or not _door.has(via):
		return
	var d: Array = _door[via]
	out.append(_pt(s, d[2], k))
	out.append(_pt(s, d[1], k))
	if via != r:
		out.append(_bay(s, via, k))




func _storey_walk(k: int, sa: int, ra: int, sb: int, rb: int, out: PackedVector3Array) -> bool:
	if sa == sb and ra == rb:
		return true
	if not _hall_joins(k, sa, sb):
		return false
	_out_of(sa, ra, k, out)
	_into(sb, rb, k, out)
	return true



func _walk_cost(k: int, sa: int, qa: Vector2, sb: int, rb: int) -> float:
	if not _hall_joins(k, sa, sb):
		return INF
	var target_u: = L.sections[sb].u0
	rb = _by_way_of(sb, rb, k)
	if _door.has(rb):
		target_u += (_door[rb][0] as Vector2).x
	return absf(qa.x - target_u) + absf(qa.y - _hall_mid) + 2.0




func _climb(s: int, k0: int, k1: int, out: PackedVector3Array) -> void :
	if k0 == k1:
		return
	var step: = 1 if k1 > k0 else -1
	var k: = k0
	while k != k1:
		k += step
		out.append(L.landing_point(s, k))



func _roof_walk(from: Vector3, to: Vector3, out: PackedVector3Array) -> void :
	var top: = L.roof_y()
	var lane: = L.roof_lane_v()
	var qa: = L.to_local(from)
	var qb: = L.to_local(to)
	if absf(qb.x - qa.x) < 2.0 and qa.y > PanelLayout.YARD_V and qb.y > PanelLayout.YARD_V:
		return
	out.append(L.to_world(qa.x, lane, top))
	out.append(L.to_world(qb.x, lane, top))



func _roof_section(p: Vector3) -> int:
	var q: = L.to_local(p)
	return clampi(int(floor(q.x / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)



func _at(p: Vector3) -> Array:
	var a: = locate(p)
	if a.x < 0:
		return []
	var s: = a.x if a.y < L.storeys else _roof_section(p)
	return [s, a.y, a.z, L.to_local(p)]





func route(from: Vector3, to: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	var A: = _at(from)
	var B: = _at(to)
	if A.is_empty() or B.is_empty():
		out.append(to)
		return out
	var roof_k: = L.storeys
	var sa: int = A[0]
	var ka: int = A[1]
	var ra: int = A[2]
	var sb: int = B[0]
	var kb: int = B[1]
	var rb: int = B[2]

	if ka == kb:
		if ka == roof_k:
			if _roof_joins(sa, sb):
				_roof_walk(from, to, out)
				out.append(to)
				return out
		elif _storey_walk(ka, sa, ra, sb, rb, out):
			out.append(to)
			return out
		out.clear()

	var best: = -1
	var best_c: = INF
	for s in L.sections.size():
		if not _stair_joins(s, ka, kb):
			continue
		var c: = absf(float(kb - ka)) * CLIMB_M
		if ka == roof_k:
			c += 0.0 if _roof_joins(sa, s) else INF
			c += absf((A[3] as Vector2).x - (L.sections[s].u0 + PanelLayout.FLAT_W + 1.5))
		else:
			c += _walk_cost(ka, sa, A[3], s, PanelLayout.Room.STAIR)
		if kb == roof_k:
			c += 0.0 if _roof_joins(s, sb) else INF
			c += absf((B[3] as Vector2).x - (L.sections[s].u0 + PanelLayout.FLAT_W + 1.5))
		else:
			c += _walk_cost(kb, s, Vector2(L.sections[s].u0 + PanelLayout.FLAT_W + 1.5, _hall_mid), sb, rb)
		if c < best_c:
			best_c = c
			best = s
	if best >= 0 and best_c < INF:
		_leave(sa, ka, ra, from, best, out)
		_climb(best, ka, kb, out)
		_arrive(best, kb, sb, rb, to, out)
		out.append(to)
		return out


	var up: = _stair_to_roof(ka, sa, A[3])
	var down: = _stair_to_roof(kb, sb, B[3])
	if up >= 0 and down >= 0 and _roof_joins(up, down):
		_leave(sa, ka, ra, from, up, out)
		_climb(up, ka, roof_k, out)
		out.append(L.roof_door(up))
		_roof_walk(L.roof_door(up), L.roof_door(down), out)
		out.append(L.roof_door(down))
		out.append(L.landing_point(down, roof_k))
		_climb(down, roof_k, kb, out)
		_arrive(down, kb, sb, rb, to, out)
		out.append(to)
		return out
	return PackedVector3Array()




func _stair_to_roof(k: int, s0: int, q: Vector2) -> int:
	var best: = -1
	var best_c: = INF
	for s in L.sections.size():
		if not _stair_joins(s, k, L.storeys) or not block.roof_alive(s):
			continue
		var c: = _walk_cost(k, s0, q, s, PanelLayout.Room.STAIR) if k < L.storeys else absf(q.x - L.sections[s].u0)
		if c < best_c:
			best_c = c
			best = s
	return best




func _leave(s0: int, k: int, r0: int, from: Vector3, s: int, out: PackedVector3Array) -> void :
	if k >= L.storeys:
		_roof_walk(from, L.roof_door(s), out)
		out.append(L.roof_door(s))
		out.append(L.landing_point(s, k))
		return
	_storey_walk(k, s0, r0, s, PanelLayout.Room.STAIR, out)
	out.append(L.landing_point(s, k))




func _arrive(s: int, k: int, s1: int, r1: int, to: Vector3, out: PackedVector3Array) -> void :
	if k >= L.storeys:
		out.append(L.roof_door(s))
		_roof_walk(L.roof_door(s), to, out)
		return
	_storey_walk(k, s, PanelLayout.Room.STAIR, s1, r1, out)




func route_out(from: Vector3, goal: = Vector3.INF) -> PackedVector3Array:
	var s: = _exit_section(from, goal)
	if s < 0:
		return PackedVector3Array()
	return route(from, L.landing_point(s, 0))










func _stair_u(s: int) -> float:
	return L.sections[s].u0 + PanelLayout.FLAT_W + PanelLayout.STAIR_W * 0.5




func _ground_cost(s: int, p: Vector3) -> float:
	if p == Vector3.INF or not StairWalk.on:
		return 0.0
	var o: = L.entrance_out(s)
	return Vector2(o.x - p.x, o.z - p.z).length()


func _exit_section(from: Vector3, goal: = Vector3.INF) -> int:
	var A: = _at(from)
	if A.is_empty():
		return -1
	var best: = -1
	var best_c: = INF
	for s in L.sections.size():
		if not _stair_joins(s, A[1], 0):
			continue
		var c: = float(A[1]) * CLIMB_M
		if int(A[1]) < L.storeys:
			c += _walk_cost(A[1], A[0], A[3], s, PanelLayout.Room.STAIR)
		elif not _roof_joins(A[0], s):
			c = INF
		elif StairWalk.on:
			c += absf((A[3] as Vector2).x - _stair_u(s))
		c += _ground_cost(s, goal)
		if c < best_c:
			best_c = c
			best = s
	return best




func route_in(to: Vector3, from: = Vector3.INF) -> PackedVector3Array:
	return route(entry(to, from), to)


func _entry_section(to: Vector3, from: = Vector3.INF) -> int:
	var B: = _at(to)
	if B.is_empty():
		return 0
	var best: = int(B[0])
	var best_c: = INF
	for s in L.sections.size():
		if not _stair_joins(s, 0, B[1]):
			continue
		var c: = 0.0
		if int(B[1]) < L.storeys:
			c = _walk_cost(B[1], s, Vector2(L.sections[s].u0 + 7.5, _hall_mid), B[0], B[2])
		elif not _roof_joins(s, B[0]):
			c = INF
		elif StairWalk.on:
			c = absf((B[3] as Vector2).x - _stair_u(s))
		c += _ground_cost(s, from)
		if c < best_c:
			best_c = c
			best = s
	return best




func entry(to: Vector3, from: = Vector3.INF) -> Vector3:
	return L.landing_point(_entry_section(to, from), 0)



func exit(from: Vector3, goal: = Vector3.INF) -> Vector3:
	var s: = _exit_section(from, goal)
	return L.landing_point(maxi(s, 0), 0)






func stair_leg(a: Vector3, b: Vector3) -> PackedVector3Array:
	var lb: = locate(b)
	if lb.x < 0:
		return PackedVector3Array()
	var s: = lb.x
	var ka: = L.storey_of_y(a.y)
	var kb: = L.storey_of_y(b.y)
	if absi(kb - ka) != 1:
		return PackedVector3Array()

	var qa: = L.to_local(a)
	var g: = L.stair_geometry(s)
	if qa.x < (g.inner as Vector2).x - 0.6 or qa.x > (g.inner as Vector2).y + 0.6:
		return PackedVector3Array()
	var lo: = mini(ka, kb)
	if not block.stair_alive(s, lo):
		return PackedVector3Array()
	var pts: = L.stair_points(s, lo)
	if kb < ka:
		pts.reverse()
	return pts
