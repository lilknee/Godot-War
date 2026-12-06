class_name PlankDuck
extends RefCounted



























static var on: bool = not UserArgs.args.has("--noplankduck")


const CLEAR_Y: = -0.1

const REACH: = 1.25

const LEAD: = 0.6

const CROWN: = 0.21
const DROP_MAX: = 0.47
const BACK: = 0.13
const BEND_MAX: = 1.46
const STILL: = 0.8
const STILL_FIGHT: = 2.5






static var through_on: bool = not UserArgs.args.has("--oldplankstill")
const STILL_THROUGH: = 6.0

static var left_on: = 0
const EVERY: = 0.25

const PAST: = 1.9


static var _still: = {}
static var _t: = {}

static var sent: = 0
static var bent: = 0





static func want(s: Soldier) -> float:
	if not on or s.game == null or s.global_position.y > -0.5 or s.below or s.dead or s.downed:
		return 0.0
	var tr = s.game.get("trench")
	if tr == null or tr.runs == null:
		return 0.0
	var n = tr.runs.planks
	if n == null or not is_instance_valid(n) or n.zones.is_empty():
		return 0.0
	var p: = Vector2(s.global_position.x, s.global_position.z)
	var f: = - s.global_transform.basis.z
	var q: = p + Vector2(f.x, f.z) * LEAD
	var best: = INF
	for z in n.zones:
		if z.broken or not z.rect.has_point(p):
			continue
		best = minf(best, minf(z.dist(p), z.dist(q)))
	if best >= REACH:
		return 0.0
	return 1.0 - smoothstep(0.4, REACH, best)




static func body(p: SoldierPose, skel: Skeleton3D) -> void :
	var w: = clampf(float(p.get(&"plank_w")), 0.0, 1.0)
	var m: PackedInt32Array = p.get(&"plank_map")
	if m.is_empty():
		for nm: String in ["Hips", "Spine", "Chest", "UpperChest", "Neck", "Head", "LeftUpperLeg", "LeftLowerLeg", "LeftFoot", 
				"RightUpperLeg", "RightLowerLeg", "RightFoot"]:
			m.append(skel.find_bone(nm))
		p.set(&"plank_map", m)
	var sx: = skel.global_transform
	var k: = maxf(sx.basis.y.length(), 0.01)

	var clear: = CLEAR_Y - 0.08 * clampf(float(p.get(&"carry2_w")), 0.0, 1.0)
	p.set(&"plank_bend", bend(skel, m, (clear - sx.origin.y) / k, w))




static func bend(skel: Skeleton3D, m: PackedInt32Array, top: float, w: float) -> float:
	for i in m.size():
		if m[i] < 0:
			return 0.0
	var head: = skel.get_bone_global_pose(m[5]).origin.y + CROWN
	var need: = (head - top) * w
	if need <= 0.004:
		return 0.0
	var goal: = head - need
	var lf: = skel.get_bone_global_pose(m[8])
	var rf: = skel.get_bone_global_pose(m[11])

	var drop: = minf(need * 0.55, DROP_MAX)
	var hp: = skel.get_bone_pose_position(m[0])
	skel.set_bone_pose_position(m[0], hp - Vector3.UP * drop)

	var th: = 0.0
	for _i in 14:
		head = skel.get_bone_global_pose(m[5]).origin.y + CROWN
		if head <= goal + 0.008 or th >= BEND_MAX:
			break
		var step: = minf(clampf((head - goal) * 1.2, 0.03, 0.18), BEND_MAX - th)
		th += step
		for b in [1, 2, 3]:
			_turn(skel, m[b], step / 3.0)
		_turn(skel, m[4], - step * 0.26)
		_turn(skel, m[5], - step * 0.26)

	skel.set_bone_pose_position(m[0], hp - Vector3.UP * drop - Vector3.BACK * (BACK * sin(th)))
	CarryBody._leg_to(skel, m[6], m[7], m[8], lf.origin, lf.basis)
	CarryBody._leg_to(skel, m[9], m[10], m[11], rf.origin, rf.basis)
	return th



static func _turn(skel: Skeleton3D, b: int, a: float) -> void :
	CarryBody._turn_to(skel, b, Basis(Vector3.RIGHT, a) * skel.get_bone_global_pose(b).basis)





static func under(g: Node, p: Vector3, pad: = 0.0) -> bool:
	var n = RoadPlanks.of(g)
	return n != null and n.over(Vector2(p.x, p.z), pad)



static func tick(g: Node, delta: float) -> void :
	if not on or g == null or Net.puppet():
		return
	var key: = g.get_instance_id()
	var last: Array = _t.get(key, [-1, 0.0])
	var now_f: = Engine.get_physics_frames()
	if int(last[0]) == now_f:
		return
	var left: = float(last[1]) - delta
	if left > 0.0:
		_t[key] = [now_f, left]
		return
	_t[key] = [now_f, EVERY]
	var n = RoadPlanks.of(g)
	if n == null or n.zones.is_empty() or not g.has_method("near"):
		if not _still.is_empty():
			_still.clear()
		return
	var seen: = {}
	for z in n.zones:
		if z.broken:
			continue
		var mid: Vector2 = z.rect.get_center()
		var around: Array = g.call("near", Vector3(mid.x, 0.0, mid.y), maxf(z.rect.size.x, z.rect.size.y) * 0.75)
		for x in around:
			if x == null or not is_instance_valid(x):
				continue
			var s: Soldier = x
			if s.dead or s.downed or s.below or s.global_position.y > -0.5:
				continue
			var p: = Vector2(s.global_position.x, s.global_position.z)
			if z.dist(p) > z.hw + 0.25:
				continue
			bent += 1
			var id: = s.get_instance_id()
			seen[id] = true
			if Vector2(s.velocity.x, s.velocity.z).length() > 0.25:
				_still[id] = 0.0
				continue
			var b = s.brain
			if b == null or not is_instance_valid(b) or b.suspended or s.in_melee or s.drag_target != null\
			or s.heal_target != null or s.being_dragged or s.being_healed or s.traversing_trench()\
			or s.blast_state != Soldier.Blast.NONE or s.surrendered:
				continue
			var t: = float(_still.get(id, 0.0)) + EVERY
			_still[id] = t
			var foe: Soldier = b.get("_target")
			var fights: = foe != null and is_instance_valid(foe) and not foe.dead\
			and foe.global_position.distance_to(s.global_position) < 30.0
			var through: = through_on and _going_on(g, s)
			if t < (STILL_THROUGH if through else (STILL_FIGHT if fights else STILL)):
				if through and t >= STILL and t < STILL + EVERY:
					left_on += 1
				continue
			_still[id] = 0.0
			_out(g, z, s, b, foe if fights else null, _route_end(s) if through else Vector2.INF)
	for id in _still.keys():
		if not seen.has(id):
			_still.erase(id)



static func _going_on(g: Node, s: Soldier) -> bool:
	if s.path_index >= s.path.size():
		return false
	var last: Vector3 = s.path[s.path.size() - 1]
	if under(g, last, 0.6):
		return false
	return Vector2(last.x - s.global_position.x, last.z - s.global_position.z).length() > 1.0


static func _route_end(s: Soldier) -> Vector2:
	if s.path.is_empty():
		return Vector2.INF
	var last: Vector3 = s.path[s.path.size() - 1]
	return Vector2(last.x, last.z)




static func _out(g: Node, z, s: Soldier, b, foe: Soldier, toward: = Vector2.INF) -> void :
	var pts: PackedVector2Array = z.pts
	if pts.size() < 2:
		return
	var here: = Vector2(s.global_position.x, s.global_position.z)
	var ends: Array = [[pts[0], (pts[0] - pts[1]).normalized()], 
		[pts[pts.size() - 1], (pts[pts.size() - 1] - pts[pts.size() - 2]).normalized()]]
	var best: = Vector2.INF
	var best_k: = INF
	var tr = g.get("trench")
	for e: Array in ends:
		var q: Vector2 = (e[0] as Vector2) + (e[1] as Vector2) * PAST
		var on_floor: Vector2 = tr.runs.ridge_point(q, 1.6) if tr != null and tr.runs != null else q



		var more: = 0
		while more < 12 and on_floor != Vector2.INF and under(g, Vector3(on_floor.x, 0.0, on_floor.y), 0.4):
			more += 1
			q += (e[1] as Vector2) * 1.6
			on_floor = tr.runs.ridge_point(q, 1.6) if tr != null and tr.runs != null else q
		if on_floor == Vector2.INF or under(g, Vector3(on_floor.x, 0.0, on_floor.y), 0.4):
			continue
		var cost: = here.distance_to(e[0])
		if toward != Vector2.INF:
			cost = toward.distance_to(e[0])
		if foe != null:
			cost -= Vector2(foe.global_position.x, foe.global_position.z).distance_to(on_floor) * 4.0
		if cost < best_k:
			best_k = cost
			best = on_floor
	if best == Vector2.INF:
		return
	var to: = Vector3(best.x, - TrenchNet.DEPTH, best.y)

	if b.order_at != Vector3.INF and under(g, b.order_at, 0.6):
		b.order_at = to
		b.objective = to
	b._path_to(to, Soldier.RUN_SPEED * 0.75)
	sent += 1
