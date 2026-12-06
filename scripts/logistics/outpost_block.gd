class_name OutpostBlock
extends Node3D



































static var on: bool = not UserArgs.args.has("--nooutpostblock")


const LAY_FOR: = 16.0
const QUIET_FOR: = 14.0

const OUT_FROM: = 2.2
const OUT_TO: = 18.0
const CLEAR_PLANKS: = 2.6

const CLEAR: = 0.6
const NEAR: = 1.8

const SHUT_R: = 0.62

const BLOW_K: = 0.27
const BLOW_PAD: = 1.4

const OPEN_R: = 1.5
const SWING: = 1.75
const OPEN_T: = 0.32


const THROW_FROM: = 9.0

const PIT_FROM: = 5.0
const THROW_TO: = 15.0
const BACK_OFF: Array[float] = [10.0, 11.0, 12.5, 9.4]

const PIT_BACK: Array[float] = [8.5, 7.5, 6.5, 9.5]
const STOOD: = 2.5
const AGAIN: = 7.0
const EVERY: = 0.1

const COURSES: = 6
const LIP_COURSES: = 2


static var live: Array = []

var post: Outpost = null
var at: = Vector2.ZERO

var dir: = Vector2.RIGHT

var d: = 0.0
var up: = false
var blown: = false
var work: = 0.0

var _down_at: = 0
var _foe_at: = 0
var _t: = 0.0
var _swing: = 0.0
var _swing_to: = 0.0
var _gate: Node3D = null
var _stand: Node3D = null
var _wreck: Node3D = null

var _side: = {}
var _storm_t: = 0.0
var _stood: = 0.0
var _throw_cool: = 0.0
static var dbg: = false
static var over_why: = ""
static var bursts: Array = []

static var why: = ""

var stopped: = 0
var thrown: = 0



static func of(p: Outpost) -> OutpostBlock:
	if not on or p == null or p.game == null:
		return null
	if p.block != null and is_instance_valid(p.block):
		return p.block
	if p.ruin or not p.built or p.link == null or not p.link.done() or p.block_tried:
		return null
	p.block_tried = true
	var b: = new()
	b.post = p
	if not b._site():
		b.free()
		return null
	b.name = "OutpostBlock"
	var arena = p.game.get("arena")
	(arena if arena != null else p.game).add_child(b)
	b.global_position = Vector3(b.at.x, 0.0, b.at.y)
	p.block = b
	live = live + [b]
	return b


func _exit_tree() -> void :
	var left: Array = []
	for b in live:
		if b != self and b != null and is_instance_valid(b):
			left.append(b)
	live = left




func _site() -> bool:
	var l: = post.link
	var tr: TrenchNet = post.game.get("trench") as TrenchNet
	why = ""
	if tr == null or tr.runs == null:
		return false
	var back: = 1.0
	while back < 30.0:
		var dd: = l.length() - back
		back += 0.25
		if dd < 8.0:
			why = "the trench is too short" if why == "" else why
			return false
		var q: = l.point(dd)
		var out: float = post.plan.sdf(post.plan.local_of(Vector3(q.x, 0.0, q.y)))
		if out < OUT_FROM:
			continue
		if out > OUT_TO:
			why = "too far from the pit (%.1f)" % out if why == "" else why
			return false
		var shut: = false
		for pk: Vector2 in l.planks:
			if dd > pk.x - CLEAR_PLANKS and dd < pk.y + CLEAR_PLANKS:
				shut = true
		if shut or tr.runs.sdf(q.x, q.y) > -0.35:
			why = "planks" if shut else "too near a wall (%.2f)" % tr.runs.sdf(q.x, q.y)
			continue
		var n: = (l.point(minf(dd + 0.5, l.length())) - l.point(dd - 0.5))
		if n.length_squared() < 0.2:
			continue
		n = n.normalized()

		var n1: = (l.point(minf(dd + 1.4, l.length())) - l.point(dd + 0.2)).normalized()
		var n0: = (l.point(dd - 0.2) - l.point(dd - 1.4)).normalized()
		if n1.dot(n0) < 0.9:
			why = "a corner (%.2f)" % n1.dot(n0)
			continue
		at = q
		dir = n
		d = dd
		return true
	return false





func raise_block(quiet: = false) -> void :
	if up:
		return
	up = true
	work = 0.0
	_side.clear()
	_draw()
	if _stand != null:
		_stand.visible = true
	if _wreck != null:
		_wreck.visible = false
	_swing = 0.0
	_swing_to = 0.0
	if not quiet and bool(post.game.get("_log")):
		print("[outpost] the block is up, %.1f m down the trench" % (post.link.length() - d))



func blow() -> void :
	if not up:
		return
	up = false
	blown = true
	work = 0.0
	_down_at = SimClock.ms()
	_side.clear()
	if _stand != null:
		_stand.visible = false
	_draw_wreck()
	if bool(post.game.get("_log")):
		print("[outpost] the block is blown open")



func said(is_up: bool, was_blown: bool) -> void :
	if is_up and not up:
		raise_block(true)
	elif not is_up and up:
		blow()
	elif was_blown and not blown and not up:
		blown = true
		_draw_wreck()



static func blast_all(g: Node, p: Vector3, radius: float, power: float, ramming: bool) -> void :
	if live.is_empty() or ramming or radius <= 0.0 or power <= 0.0:
		return
	for b in live:
		if b == null or not is_instance_valid(b) or not b.up or b.post == null or b.post.game != g:
			continue
		var off: = Vector2(p.x, p.z).distance_to(b.at)
		if dbg and off < 14.0:
			var rel: Vector2 = Vector2(p.x, p.z) - (b.at as Vector2)
			bursts.append(Vector2(rel.dot(b.dir), rel.dot(Vector2( - b.dir.y, b.dir.x))))
			print("[block] a burst %.2f m off it, y %.2f, radius %.1f (opens within %.2f)" % [off, p.y, radius, radius * BLOW_K + BLOW_PAD])
		if p.y > 1.2 or p.y < -2.4:
			continue
		if off <= radius * BLOW_K + BLOW_PAD:
			b.blow()





static func against(g: Node, team: int) -> PackedVector2Array:
	var out: = PackedVector2Array()
	if team < 0 or live.is_empty():
		return out
	for b in live:
		if b != null and is_instance_valid(b) and b.up and b.post != null and b.post.game == g and b.post.team != team:
			out.append(b.at)
	return out



static func shut_to(g: Node, team: int) -> bool:
	for b in live:
		if b != null and is_instance_valid(b) and b.up and b.post != null and b.post.game == g and b.post.team != team:
			return true
	return false



static func cuts(bl: PackedVector2Array, a: Vector2, b: Vector2) -> bool:
	for p in bl:
		if p.distance_to(Geometry2D.get_closest_point_to_segment(p, a, b)) < SHUT_R:
			return true
	return false



func stand_at(lane: = 0) -> Vector3:
	var q: = at - dir * (0.95 + 0.8 * float(lane))
	return Vector3(q.x, - TrenchNet.DEPTH, q.y)


func focus() -> Vector3:
	return Vector3(at.x, - TrenchNet.DEPTH + 0.35, at.y)



func wants_hands() -> bool:
	if up or post == null or post.ruin:
		return false
	if not blown:
		return true
	var now: = SimClock.ms()
	return now - _down_at > int(QUIET_FOR * 1000.0) and now - _foe_at > int(QUIET_FOR * 1000.0)



func lay(delta: float) -> bool:
	if up:
		return true
	work += delta
	if work >= LAY_FOR:
		raise_block()
	return up


func _physics_process(delta: float) -> void :
	_t += delta
	if _t < (EVERY if _side.is_empty() else EVERY * 0.5):
		if up and absf(_swing - _swing_to) > 0.004:
			_turn(delta)
		return
	var dt: = _t
	_t = 0.0
	if post == null or post.game == null or not is_instance_valid(post.game):
		return
	var g: Node = post.game
	if not g.has_method("near"):
		return
	if not up:
		if blown and not Net.puppet():
			for x in g.call("near", Vector3(at.x, 0.0, at.y), 16.0):
				if x != null and is_instance_valid(x) and (x as Soldier).team != post.team and not (x as Soldier).dead\
				and not (x as Soldier).downed and not (x as Soldier).surrendered:
					_foe_at = SimClock.ms()
		return
	var p3: = Vector3(at.x, - TrenchNet.DEPTH, at.y)
	var want: = 0.0
	var seen: = {}
	for x in g.call("near", p3, OPEN_R + 1.6):
		if x == null or not is_instance_valid(x):
			continue
		var s: Soldier = x
		if s.dead or s.below or s.global_position.y > -0.5:
			continue
		var q: = Vector2(s.global_position.x, s.global_position.z) - at
		var along: = q.dot(dir)
		if absf(q.dot(Vector2( - dir.y, dir.x))) > 1.1:
			continue
		if s.team == post.team or s.surrendered:
			if not s.downed and absf(along) < OPEN_R:

				var going: = Vector2(s.velocity.x, s.velocity.z).dot(dir)
				want = 1.0 if (going > 0.1 if absf(going) > 0.1 else along < 0.0) else -1.0
		elif not Net.puppet() and not s.being_dragged and s.carrier == null:
			seen[s.get_instance_id()] = true
			_keep(s, along)
	for id in _side.keys():
		if not seen.has(id):
			_side.erase(id)
	if absf(want) > 0.5 and absf(_swing) < 0.05:
		_swing_to = want * SWING
	elif absf(want) < 0.5:
		_swing_to = 0.0
	elif absf(_swing_to) < 0.5:
		_swing_to = signf(_swing) * SWING if absf(_swing) > 0.05 else want * SWING
	_turn(dt)
	if not Net.puppet():
		_storm_t += dt
		if _storm_t >= 0.5:
			_storm(_storm_t)
			_storm_t = 0.0



func _keep(s: Soldier, along: float) -> void :
	var id: = s.get_instance_id()
	var side: = int(_side.get(id, 0))
	if side == 0:


		side = 1 if along >= 0.0 else -1
		var going: = Vector2(s.velocity.x, s.velocity.z).dot(dir)
		if absf(along) < CLEAR + 0.5 and absf(going) > 0.4:
			side = -1 if going > 0.0 else 1
		_side[id] = side
	if along * float(side) >= CLEAR:
		return
	var by: = CLEAR * float(side) - along
	s.global_position += Vector3(dir.x * by, 0.0, dir.y * by)
	s.velocity = Vector3(0.0, s.velocity.y, 0.0)
	stopped += 1


func _turn(delta: float) -> void :
	if _gate == null:
		return
	_swing = move_toward(_swing, _swing_to, delta * SWING / OPEN_T)
	_gate.rotation.y = _yaw() + _swing


func _yaw() -> float:
	var side: = Vector2( - dir.y, dir.x)
	return atan2( - side.y, side.x)




func _storm(dt: float) -> void :
	_throw_cool -= dt
	var g: Node = post.game
	var tr: TrenchNet = g.get("trench") as TrenchNet
	if tr == null or tr.runs == null:
		return
	var best: Soldier = null
	var best_d: = INF
	var close: Soldier = null
	var close_d: = 0.0
	var any: = false
	var friend: = {}
	var around: Array = g.call("near", Vector3(at.x, 0.0, at.y), THROW_TO)
	for x in around:
		if x == null or not is_instance_valid(x):
			continue
		var s: Soldier = x
		if s.team == post.team or s.dead or s.downed or s.surrendered or s.below or s.global_position.y > -0.5:
			continue
		var q: = Vector2(s.global_position.x, s.global_position.z)
		var far: = q.distance_to(at)
		friend[s] = far
		if far > THROW_TO or far < 1.2:
			continue

		var in_pit: bool = post.contains(s.global_position, 0.4)
		if not in_pit and (post.link == null or post.link.off_line(q) > 1.3):
			continue
		any = true
		if s.grenades <= 0 or s.throwing or s.in_melee or s.traversing_trench() or s.seated\
		or s.on_gun != null or s.being_healed or s.drag_target != null or s.heal_target != null:
			continue
		var b = s.brain
		if b == null or not is_instance_valid(b) or b.suspended:
			continue
		if far < (PIT_FROM if in_pit else THROW_FROM):
			if far > 2.0 and (close == null or far > close_d):
				close_d = far
				close = s
			continue
		if far < best_d:
			best_d = far
			best = s
	if any:
		_stood += dt
		_foe_at = SimClock.ms()
	else:
		_stood = maxf(_stood - dt, 0.0)
	if best == null and close != null and _stood >= STOOD and _throw_cool <= 0.0:
		_back_off(close)
	if best == null or _stood < STOOD or _throw_cool > 0.0:
		return

	for s in friend:
		if s != best and float(friend[s]) < 5.0:
			return
	_throw_cool = AGAIN
	if best.start_throw(aim_for(best)):
		thrown += 1
		_stood = 0.0
		if bool(g.get("_log")):
			print("[outpost] a grenade at the block from %.1f m (team %d)" % [best_d, best.team])





func aim_for(s: Soldier) -> Vector3:
	var q: = Vector2(s.global_position.x, s.global_position.z)
	var side: = 1.0 if (q - at).dot(dir) >= 0.0 else -1.0
	var back: = 0.2 * q.distance_to(at) + 0.15
	var p: = at + dir * back if side > 0.0 else (post.link.point(maxf(d - back, 0.5)) if post.link != null else at - dir * back)
	return Vector3(p.x, - TrenchNet.DEPTH + 0.15, p.y)




func _back_off(s: Soldier) -> void :
	var g: Node = post.game
	if g.has_method("human_team") and bool(g.call("human_team", s.team)):
		return
	var tr: TrenchNet = g.get("trench") as TrenchNet
	var q: = Vector2(s.global_position.x, s.global_position.z)
	var side: = 1.0 if (q - at).dot(dir) >= 0.0 else -1.0
	for m: float in (BACK_OFF if side < 0.0 else PIT_BACK):
		var p: = at + dir * side * m
		if side < 0.0 and post.link != null:
			if d - m < 0.8:
				continue
			p = post.link.point(d - m)
		if tr.runs.contains(Vector3(p.x, - TrenchNet.DEPTH, p.y)):
			_throw_cool = 3.0
			s.brain._path_to(Vector3(p.x, - TrenchNet.DEPTH, p.y), Soldier.RUN_SPEED * 0.8)
			return




func _mesh_rows(parent: Node3D, bags: Array, prefix: String) -> void :
	var ms: = TrenchBags.meshes_wall()
	if ms.is_empty() or bags.is_empty():
		return
	var per: Array = []
	per.resize(ms.size())
	for i in ms.size():
		per[i] = []
	for e: Array in bags:
		(per[int(e[0]) % ms.size()] as Array).append(e)
	for i in ms.size():
		var xs: Array = per[i]
		if xs.is_empty():
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_custom_data = true
		mm.mesh = ms[i]
		mm.instance_count = xs.size()
		for k in xs.size():
			mm.set_instance_transform(k, xs[k][1])
			mm.set_instance_custom_data(k, xs[k][2])
		var g: = MultiMeshInstance3D.new()
		g.name = "%s%d" % [prefix, i]
		g.multimesh = mm
		g.material_override = TrenchBags.material_own()
		g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		g.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		parent.add_child(g)


func _style() -> String:
	return post._style


func _draw() -> void :
	if _stand != null:
		return
	_stand = Node3D.new()
	_stand.name = "Stand"
	add_child(_stand)
	var along: = Vector3(dir.x, 0.0, dir.y)
	var side2: = Vector2( - dir.y, dir.x)
	var side: = Vector3(side2.x, 0.0, side2.y)
	var floor_y: = - TrenchNet.DEPTH
	var seed_v: = post.plan.seed ^ 23063
	var bags: Array = []

	for k in 2:
		var sgn: = -1.0 if k == 0 else 1.0
		var w: = _wall(sgn)
		var c: = side * sgn * (w - 0.1)
		var a: = c - along * 0.52 + Vector3(0.0, floor_y, 0.0)
		var b: = c + along * 0.52 + Vector3(0.0, floor_y, 0.0)
		bags.append_array(BagWall.lay(PackedVector3Array([a, b]), COURSES, 1, seed_v + k, false, _style()))
		var lc: = side * sgn * (w + 0.34)
		bags.append_array(BagWall.lay(PackedVector3Array([lc - along * 0.8, lc + along * 0.8]), LIP_COURSES, 1, 
			seed_v + 7 + k, false, _style()))
	_mesh_rows(_stand, bags, "Bags")

	var half: = maxf(_wall(1.0) + _wall(-1.0) - 0.5, 0.72) * 0.5
	var panel: = Outpost.part("panel_2", _style())
	var stake: = Outpost.part("post_0", _style())
	var mid: = side * (_wall(1.0) - _wall(-1.0)) * 0.5
	for k2 in 2:
		if stake == null:
			break
		var sg: = -1.0 if k2 == 0 else 1.0
		var mi: = MeshInstance3D.new()
		mi.mesh = stake
		mi.position = mid + side * sg * (half + 0.05) + Vector3(0.0, floor_y, 0.0)
		mi.rotation.y = float(k2) * 1.3
		mi.scale = Vector3(1.0, 0.82, 1.0)
		_stand.add_child(mi)
	_gate = Node3D.new()
	_gate.name = "Gate"
	_stand.add_child(_gate)
	_gate.position = mid - side * half + Vector3(0.0, floor_y + 0.06, 0.0)
	_gate.rotation.y = _yaw()
	if panel != null:
		var pm: = MeshInstance3D.new()
		pm.mesh = panel
		var sx: = (half * 2.0 - 0.03) / 1.42
		pm.scale = Vector3(sx, 0.76, 1.0)
		pm.position = Vector3(half - 0.005, 0.0, -0.04)
		_gate.add_child(pm)

		var brace: = Outpost.part("shore_0", _style())
		if brace != null:
			for e: Array in [[0.24, 0.0], [0.74, 0.0], [0.49, 0.62]]:
				var bm: = MeshInstance3D.new()
				bm.mesh = brace
				bm.basis = Basis(Vector3.FORWARD, float(e[1])) * Basis(Vector3.UP, PI * 0.5) * Basis.from_scale(Vector3(0.55, 0.45, half * 2.0 * 0.92))
				bm.position = Vector3(half, float(e[0]), -0.06)
				_gate.add_child(bm)



func _wall(sgn: float) -> float:
	var tr: TrenchNet = post.game.get("trench") as TrenchNet
	var s: = Vector2( - dir.y, dir.x) * sgn
	var t: = 0.3
	while t < 1.1:
		if tr.runs.sdf(at.x + s.x * t, at.y + s.y * t) >= -0.02:
			break
		t += 0.05
	return t


func _draw_wreck() -> void :
	if _wreck != null:
		_wreck.visible = true
		return
	_wreck = Node3D.new()
	_wreck.name = "Wreck"
	add_child(_wreck)
	var along: = Vector3(dir.x, 0.0, dir.y)
	var side: = Vector3( - dir.y, 0.0, dir.x)
	var rng: = RandomNumberGenerator.new()
	rng.seed = post.plan.seed ^ 2832
	var ms: = TrenchBags.meshes_wall()
	var bags: Array = []
	if not ms.is_empty():

		for k in 2:
			var sgn: = -1.0 if k == 0 else 1.0
			var c: = side * sgn * (_wall(sgn) - 0.08)
			bags.append_array(BagWall.lay(PackedVector3Array([c - along * 0.5 + Vector3(0.0, - TrenchNet.DEPTH, 0.0), 
				c + along * 0.5 + Vector3(0.0, - TrenchNet.DEPTH, 0.0)]), 2, 1, post.plan.seed ^ (119 + k), false, _style()))
		for k3 in 9:
			var lat: = rng.randf_range(-0.48, 0.48)
			var lon: = rng.randf_range(-1.35, 1.35)
			var yaw: = rng.randf_range(0.0, TAU)
			var b: = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, rng.randf_range(-0.25, 0.25)) * Basis.from_scale(Vector3(1.0, rng.randf_range(0.5, 0.75), 1.05))
			var o: = side * lat + along * lon + Vector3(0.0, - TrenchNet.DEPTH + rng.randf_range(-0.01, 0.05), 0.0)
			bags.append([k3 % ms.size(), Transform3D(b, o), Color(0.92, 0.88, 0.82, 0.35)])
	_mesh_rows(_wreck, bags, "Heap")
	var panel: = Outpost.part("panel_2", _style())
	if panel != null:
		var pm: = MeshInstance3D.new()
		pm.mesh = panel
		pm.scale = Vector3(0.5, 0.7, 1.0)
		pm.basis = Basis(Vector3.UP, atan2(along.x, along.z) + 0.5) * Basis(Vector3.RIGHT, -1.36) * Basis.from_scale(Vector3(0.5, 0.7, 1.0))
		pm.position = along * 0.35 + Vector3(0.0, - TrenchNet.DEPTH + 0.05, 0.0)
		_wreck.add_child(pm)


func words() -> String:
	if up:
		return "BLOCK UP"
	return "BLOCK BLOWN OPEN" if blown else "BLOCK BEING LAID"
