class_name BlockView
extends RefCounted






















const NONE: = -1



const BASEMENT: = -2



static func at_b(b) -> bool:
	return b != null and b.building != null and int(b.building.focus_floor) == 0




static func hovered(game: Node, from: Vector3, dir: Vector3):
	return hovered_at(game, from, dir)[0]



static func hovered_at(game: Node, from: Vector3, dir: Vector3) -> Array:
	var best = null
	var best_t: = INF
	for b in _blocks(game):
		var top: float = b.layout.roof_y() + b.layout.hut_h()
		if b.focus >= 0 and b.focus < b.storeys:
			top = b.layout.floor_y(b.focus) + PanelLayout.STOREY_H
		var r: Rect2 = b.layout.rect
		var box: = AABB(Vector3(r.position.x, 0.0, r.position.y), Vector3(r.size.x, top, r.size.y))
		var t: = _ray_box(from, dir, box)
		if t < best_t:
			best_t = t
			best = b
	return [best, best_t]





static func focus_point(game: Node, from: Vector3, dir: Vector3) -> Vector3:
	var best: = Vector3.INF
	var best_t: = INF
	if absf(dir.y) < 0.0001:
		return best
	for b in _blocks(game):
		if b.focus < 0:
			continue
		var y: float = b.layout.floor_y(mini(b.focus, b.storeys))
		var t: = (y - from.y) / dir.y
		if t <= 0.0 or t >= best_t:
			continue
		var p: = from + dir * t
		if not (b.layout.rect as Rect2).grow(-0.25).has_point(Vector2(p.x, p.z)):
			continue
		best_t = t
		best = Vector3(p.x, y, p.z)
	return best









static func roof_point(game: Node, from: Vector3, dir: Vector3) -> Vector3:
	if old_roof or dir.y > -0.0001:
		return Vector3.INF
	var b = hovered(game, from, dir)
	if b == null or b.focus >= 0 or b.building == null or b.building.fallen:
		return Vector3.INF
	var L: PanelLayout = b.layout
	var y: float = L.roof_y()
	var t: = (y - from.y) / dir.y
	if t <= 0.0:
		return Vector3.INF


	for s in L.sections.size():
		if not b.roof_alive(s):
			continue
		var uw: float = L.sections[s].u0 + PanelLayout.FLAT_W
		var hr: = L.world_rect(Rect2(uw - 0.1, -0.2, PanelLayout.STAIR_W + 0.2, PanelLayout.YARD_V + 0.4))
		var hut: = AABB(Vector3(hr.position.x, y, hr.position.y), Vector3(hr.size.x, L.hut_h(), hr.size.y))
		if _ray_box(from, dir, hut) < t:
			return L.roof_door(s)
	var p: = from + dir * t
	var q: = L.to_local(p)
	if q.x < ROOF_IN or q.x > L.length - ROOF_IN or q.y < ROOF_IN or q.y > PanelLayout.DEPTH - ROOF_IN:
		return Vector3.INF
	var s: = clampi(int(floor(q.x / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)
	if not b.roof_alive(s):
		return Vector3.INF
	if _in_hut(L, s, q):
		return L.roof_door(s)
	return Vector3(p.x, y, p.z)




static var old_roof: = UserArgs.args.has("--oldroofclick")

const ROOF_IN: = 0.45

const SPOT_STEP: = 1.15
const SPOT_WALL: = 0.55


const SPOT_ROOM: = 3.0



static func _in_hut(L: PanelLayout, s: int, q: Vector2) -> bool:
	var uw: float = L.sections[s].u0 + PanelLayout.FLAT_W
	var ue: float = uw + PanelLayout.STAIR_W
	return q.y < PanelLayout.YARD_V + 0.45 and q.x > uw - 0.45 and q.x < ue + 0.45










static func open_spots_at(game: Node, to: Vector3, n: int) -> Array:
	if old_roof or n <= 0 or to.y < BlockRoute.UPPER_Y:
		return []
	var b = BlockRoute.block_at(game, to)
	if b == null:
		return []
	return open_spots(b, to, n)


static func open_spots(b, to: Vector3, n: int) -> Array:
	var L: PanelLayout = b.layout
	var k: int = L.storey_of_y(to.y)
	var y: float = L.floor_y(mini(k, b.storeys))
	var q0: = L.to_local(to)
	var cands: Array = []
	if k >= b.storeys:
		var u: = SPOT_WALL + 0.2
		while u <= L.length - SPOT_WALL - 0.2:
			var s: = clampi(int(floor(u / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)
			var v: = SPOT_WALL + 0.2
			while v <= PanelLayout.DEPTH - SPOT_WALL - 0.2:
				var q: = Vector2(u, v)
				if b.roof_alive(s) and not _in_hut(L, s, q):
					cands.append([q.distance_to(q0), q])
				v += SPOT_STEP
			u += SPOT_STEP
	else:
		var here: = L.room_at_local(Vector2(clampf(q0.x, 0.01, L.length - 0.01), 
			clampf(q0.y, 0.01, PanelLayout.DEPTH - 0.01)))
		for s in L.sections.size():
			if b.cell[b.chunk_index(s, k)] != 1:
				continue
			for room in PanelLayout.ROOMS:
				if room == PanelLayout.Room.STAIR:
					continue
				var r: Rect2 = L.room_rect(s, room).grow( - SPOT_WALL)
				if r.size.x <= 0.0 or r.size.y <= 0.0:
					continue
				var nu: = maxi(1, int(floor(r.size.x / SPOT_STEP)) + 1)
				var nv: = maxi(1, int(floor(r.size.y / SPOT_STEP)) + 1)
				var du: = r.size.x / float(maxi(nu - 1, 1))
				var dv: = r.size.y / float(maxi(nv - 1, 1))
				var other: = 0.0 if (s == here.x and room == here.y) else SPOT_ROOM
				for i in nu:
					for j in nv:
						var q: = Vector2(r.position.x + (du * float(i) if nu > 1 else r.size.x * 0.5), 
							r.position.y + (dv * float(j) if nv > 1 else r.size.y * 0.5))
						cands.append([q.distance_to(q0) + other, q])
	cands.sort_custom( func(x, z) -> bool: return x[0] < z[0])
	var out: Array = []
	for c in cands:
		if out.size() >= n:
			break
		var q: Vector2 = c[1]
		out.append(L.to_world(q.x, q.y, y))
	return out


static func _blocks(game: Node) -> Array:
	if game == null:
		return []


	if FloorView.storeys_hide_below and bool(game.get("view_below")):
		return []
	var arena = game.get("arena")
	if arena == null:
		return []
	var blocks = arena.get("blocks")
	return blocks if blocks != null else []



static func _ray_box(o: Vector3, d: Vector3, box: AABB) -> float:
	var t0: = - INF
	var t1: = INF
	for ax in 3:
		var lo: float = box.position[ax]
		var hi: float = box.end[ax]
		if absf(d[ax]) < 1e-06:
			if o[ax] < lo or o[ax] > hi:
				return INF
			continue
		var a: = (lo - o[ax]) / d[ax]
		var c: = (hi - o[ax]) / d[ax]
		t0 = maxf(t0, minf(a, c))
		t1 = minf(t1, maxf(a, c))
	if t1 < maxf(t0, 0.0):
		return INF
	return maxf(t0, 0.0)




static func step(b, dir: int) -> void :

	var order: = [NONE, b.storeys]
	for k in range(b.storeys - 1, -1, -1):
		order.append(k)

	if FobHouse.has_b(b.building):
		order.append(BASEMENT)
	var i: int = order.find(BASEMENT if at_b(b) else b.focus)
	if i < 0:
		i = 0

	i = clampi(i - dir, 0, order.size() - 1)
	look(b, int(order[i]))



static func look(b, k: int) -> void :
	if k == BASEMENT:
		b.set_focus(0)
		if b.building != null:
			b.building.focus_floor = 0
		return
	b.set_focus(k)
	if b.building != null:
		b.building.focus_floor = k + 1 if k >= 0 else 1






static func garrison_slots(b, n: int, team: int, keep: Array) -> Array:
	var out: Array = []
	var by_storey: = {}
	for cp: CoverPoint in b.slots:
		if cp.kind != CoverPoint.Kind.LOW:
			continue
		var by: Node = cp.reserved_by
		if by != null and is_instance_valid(by) and not (by in keep):
			continue
		var k: int = b.layout.storey_of_y(cp.position.y)
		if b.focus >= 0 and k != b.focus:
			continue
		if b.focus < 0 and k >= b.storeys:
			continue
		if not by_storey.has(k):
			by_storey[k] = []
		(by_storey[k] as Array).append(cp)
	var ks: Array = by_storey.keys()
	ks.sort()


	for k in ks:
		var arr: Array = by_storey[k]
		arr.sort_custom( func(x, y) -> bool:
			return b.layout.to_local(x.position).x < b.layout.to_local(y.position).x)
		var spread: Array = []
		var stride: = maxi(1, int(arr.size() / 6))
		for off in stride:
			for i in range(off, arr.size(), stride):
				spread.append(arr[i])
		by_storey[k] = spread
	while out.size() < n:
		var took: = false
		for k in ks:
			var arr: Array = by_storey[k]
			if arr.is_empty():
				continue
			out.append(arr.pop_front())
			took = true
			if out.size() >= n:
				break
		if not took:
			break
	return out
