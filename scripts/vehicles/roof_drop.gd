class_name RoofDrop
extends RefCounted






































static var old: = UserArgs.args.has("--oldroofrope")






const EDGE: = 1.3
const LIE: = 1.0

const STEP: = 0.5
const RINGS: = 60


const NEAR: = 3.0
const STILL: = 1.2
const SQUARE: = deg_to_rad(7.0)


const TURN_M: = 2.0


const FACE_M: = 6.0



const CLOSER_M: = 25.0



const OVER: = 4.0
const CLIMB_AT: = 140.0

var block = null

var hover: = Vector3.INF

var yaw: = 0.0

var deck: = 0.0

var taken: Array[Vector3] = []





static func plan(game: Node, at: Vector3, kind: int, yaw_now: float) -> RoofDrop:
	if old or at == Vector3.INF:
		return null
	var blk = BlockRoute.block_over(game, at)
	if blk == null or blk.building == null or blk.building.fallen:
		return null
	var L: PanelLayout = blk.layout
	var any: = false
	for s in L.sections.size():
		any = any or blk.roof_alive(s)
	if not any:
		return null
	var doors: Array[Vector3] = HeliAirframe.rope_doors(kind)
	if doors.is_empty():
		doors.assign(Helicopter.ROPE_DOORS)
	var q0: = L.to_local(at)
	q0 = Vector2(clampf(q0.x, 0.0, L.length), clampf(q0.y, 0.0, PanelLayout.DEPTH))
	var along: = atan2( - L.u_dir().x, - L.u_dir().z)
	var best: RoofDrop = null
	var best_score: = INF
	for y: float in [along, wrapf(along + PI, - PI, PI)]:
		var c: = _nearest_fit(blk, q0, _feet(L, doors, y))
		if c.x == INF:
			continue
		var score: = c.distance_to(q0) + TURN_M * absf(wrapf(y - yaw_now, - PI, PI)) / PI
		if score < best_score:
			best_score = score
			best = RoofDrop.new()
			best.block = blk
			best.yaw = y
			best.deck = L.roof_y()
			best.hover = L.to_world(c.x, c.y, best.deck)
	return best





static func plan_for(game: Node, at: Vector3, v: Vehicle) -> RoofDrop:
	if v == null or v.heli == null:
		return null
	var to: = Vector3(at.x - v.global_position.x, 0.0, at.z - v.global_position.z)
	var yaw: float = atan2( - to.x, - to.z) if to.length_squared() > 900.0 else v.heli._yaw
	return plan(game, at, v.kind, yaw)







static var _shown: = {}


static func shown(game: Node, at: Vector3, v: Vehicle) -> Vector3:
	var now: = SimClock.ms()
	var key: = Vector3i(roundi(at.x * 4.0), roundi(at.z * 4.0), v.kind)
	var hit: Array = _shown.get(key, [])
	if not hit.is_empty() and now - int(hit[0]) < 1000:
		return hit[1]
	if _shown.size() > 64:
		_shown.clear()
	var p: = plan_for(game, at, v)
	var out: = Vector3(p.hover.x, p.deck, p.hover.z) if p != null\
	else off_blocks(game, Vector3(at.x, 0.0, at.z), v.kind)
	_shown[key] = [now, out]
	return out








static func near_roof(game: Node, drop: Vector3, objective: Vector3, reach: float, 
		kind: int) -> Vector3:
	if old or reach <= 0.0 or drop == Vector3.INF or game == null:
		return Vector3.INF
	var arena = game.get("arena")
	var blocks = arena.get("blocks") if arena != null else null
	if blocks == null or (blocks as Array).is_empty():
		return Vector3.INF
	var d0: = INF
	if objective != Vector3.INF:
		d0 = Vector2(drop.x - objective.x, drop.z - objective.z).length()
	var best: = Vector3.INF
	var best_d: = INF
	for b in blocks:
		if not is_instance_valid(b) or b.building == null or b.building.fallen:
			continue
		var r: Rect2 = b.layout.rect
		var q: = Vector2(clampf(drop.x, r.position.x, r.end.x), clampf(drop.z, r.position.y, r.end.y))
		var d: = q.distance_to(Vector2(drop.x, drop.z))
		if d > reach or d >= best_d:
			continue
		var p: = plan(game, Vector3(q.x, b.layout.roof_y(), q.y), kind, 0.0)
		if p == null or p.block != b:
			continue
		if objective != Vector3.INF and Vector2(p.hover.x - objective.x, 
				p.hover.z - objective.z).length() > d0 + CLOSER_M:
			continue
		best_d = d
		best = p.hover
	return best







static func off_blocks(game: Node, at: Vector3, kind: int) -> Vector3:
	if old or game == null or at == Vector3.INF:
		return at
	var arena = game.get("arena")
	var blocks = arena.get("blocks") if arena != null else null
	if blocks == null or (blocks as Array).is_empty():
		return at
	var doors: Array[Vector3] = HeliAirframe.rope_doors(kind)
	if doors.is_empty():
		doors.assign(Helicopter.ROPE_DOORS)
	var reach: = 0.0
	for d in doors:
		reach = maxf(reach, Vector2(absf(d.x) + LIE, d.z).length())
	var pad: = reach + EDGE + PanelLayout.BALCONY_D + PanelLayout.FACADE_T * 0.5
	var p: = Vector2(at.x, at.z)

	for _pass in 2:
		for b in blocks:
			if not is_instance_valid(b) or b.building == null or b.building.fallen:
				continue
			var r: Rect2 = b.layout.rect
			if r.grow(0.4).has_point(p) or not r.grow(pad).has_point(p):
				continue
			var g: = r.grow(pad)
			var outs: = [p.x - g.position.x, g.end.x - p.x, p.y - g.position.y, g.end.y - p.y]
			var k: = 0
			for i in 4:
				if outs[i] < outs[k]:
					k = i
			match k:
				0:
					p.x = g.position.x - 0.05
				1:
					p.x = g.end.x + 0.05
				2:
					p.y = g.position.y - 0.05
				_:
					p.y = g.end.y + 0.05
	return Vector3(p.x, at.y, p.y)






static func top_near(game: Node, at: Vector3, r: float) -> float:
	var top: = - INF
	if old or game == null:
		return top
	var arena = game.get("arena")
	var blocks = arena.get("blocks") if arena != null else null
	if blocks == null:
		return top
	var p: = Vector2(at.x, at.z)
	for b in blocks:
		if not is_instance_valid(b) or b.building == null or b.building.fallen\
		or not (b.layout.rect as Rect2).grow(r).has_point(p):
			continue
		var L: PanelLayout = b.layout
		top = maxf(top, L.roof_y() + PanelLayout.PARAPET_H)
		for s in L.sections.size():
			if not b.roof_alive(s):
				continue
			var uw: float = L.sections[s].u0 + PanelLayout.FLAT_W
			var hut: = L.world_rect(Rect2(uw - 0.2, -0.3, PanelLayout.STAIR_W + 0.4, PanelLayout.YARD_V + 0.5))
			if hut.grow(r).has_point(p):
				top = maxf(top, L.roof_y() + L.hut_h() + 0.14)

		top = maxf(top, CommTower.top_near(b, p, r))
	return top







func can_rope(here: Vector3, vel: Vector3, yaw_now: float, doors: Array[Vector3]) -> bool:
	if Vector2(here.x - hover.x, here.z - hover.z).length() > NEAR\
	or Vector2(vel.x, vel.z).length() > STILL\
	or absf(wrapf(yaw - yaw_now, - PI, PI)) > SQUARE:
		return false
	var L: PanelLayout = block.layout
	return _fits(block, L.to_local(here), _feet(L, doors, yaw_now))




func standing() -> bool:
	if block == null or not is_instance_valid(block) or block.building == null\
	or block.building.fallen:
		return false
	return block.roof_alive(block.section_of(hover))





func post(s: Soldier, face: Vector3) -> Array:
	var L: PanelLayout = block.layout
	var top: = L.roof_y()
	var here: = s.global_position
	var f: = Vector3(face.x, 0.0, face.z)
	f = f.normalized() if f.length_squared() > 0.01 else Vector3.ZERO
	var best: CoverPoint = null
	var best_score: = INF
	for cp: CoverPoint in block.slots:
		if absf(cp.position.y - top) > 0.3 or not cp.is_free(s):
			continue
		if not block.roof_alive(block.section_of(cp.position)) or _taken(cp.position):
			continue
		var score: = here.distance_to(cp.position)
		if f != Vector3.ZERO:

			score += FACE_M * (1.0 - ( - cp.normal).dot(f))
		if score < best_score:
			best_score = score
			best = cp
	if best != null:
		taken.append(best.position)
		return [best.position, best]
	for p: Vector3 in BlockView.open_spots(block, Vector3(here.x, top, here.z), taken.size() + 6):
		if not _taken(p):
			taken.append(p)
			return [p, null]
	return [here, null]


func _taken(p: Vector3) -> bool:
	for t in taken:
		if t.distance_squared_to(p) < 0.64:
			return true
	return false





static func _feet(L: PanelLayout, doors: Array[Vector3], y: float) -> PackedVector2Array:
	var out: = PackedVector2Array()
	var turn: = Basis(Vector3.UP, y)
	for d in doors:
		var w: = turn * Vector3(d.x + signf(d.x) * LIE, 0.0, d.z)
		out.append(Vector2(w.dot(L.u_dir()), w.dot(L.v_dir())))
	return out




static func _nearest_fit(blk, q0: Vector2, feet: PackedVector2Array) -> Vector2:
	if _fits(blk, q0, feet):
		return q0
	var L: PanelLayout = blk.layout
	var best: = Vector2(INF, INF)
	var best_d: = INF
	for r in range(1, RINGS + 1):
		for i in range( - r, r + 1):


			var ring: Array[Vector2] = [Vector2(i, - r), Vector2(i, r)]
			if absi(i) < r:
				ring.append(Vector2( - r, i))
				ring.append(Vector2(r, i))
			for c in ring:
				var p: = q0 + c * STEP
				if p.x < 0.0 or p.x > L.length or p.y < 0.0 or p.y > PanelLayout.DEPTH:
					continue
				var d: = p.distance_to(q0)
				if d < best_d and _fits(blk, p, feet):
					best_d = d
					best = p

		if best_d <= float(r + 1) * STEP:
			return best
	return best


static func _fits(blk, c: Vector2, feet: PackedVector2Array) -> bool:
	for f in feet:
		if not _open(blk, c + f):
			return false
	return true






static func _open(blk, q: Vector2) -> bool:
	var L: PanelLayout = blk.layout
	var lo: = PanelLayout.FACADE_T * 0.5 + EDGE
	if q.x < lo or q.x > L.length - lo or q.y < lo or q.y > PanelLayout.DEPTH - lo:
		return false
	var n: = L.sections.size()
	var s0: = clampi(int(floor((q.x - EDGE) / PanelLayout.SECTION_L)), 0, n - 1)
	var s1: = clampi(int(floor((q.x + EDGE) / PanelLayout.SECTION_L)), 0, n - 1)
	for s in range(s0, s1 + 1):
		if not blk.roof_alive(s):
			return false
	var s: = clampi(int(floor(q.x / PanelLayout.SECTION_L)), 0, n - 1)
	var uw: float = L.sections[s].u0 + PanelLayout.FLAT_W
	var ue: float = uw + PanelLayout.STAIR_W
	var m: = 0.45 + EDGE
	return not (q.y < PanelLayout.YARD_V + m and q.x > uw - m and q.x < ue + m)
