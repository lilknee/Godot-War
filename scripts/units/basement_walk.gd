class_name BasementWalk
extends RefCounted























static var any: = false






static var gen: = 1

static var walks: = 0
static var climbs: = 0
static var jumps: = 0
static var caught: = 0
static var replans: = 0


const SPEED: = 1.15
const REACH: = 0.1

const BELOW_Y: = -0.6

const HATCH_NEAR: = 0.9

const EXIT_SIDE: = 0.35


static func reset() -> void :
	any = false
	gen += 1



static func _mine(s: Soldier) -> void :
	if s.bw_gen != gen:
		s.bw_gen = gen
		s.bw_on = null
		s.bw_lip = null
		s.bw_owed = []





static func begin(s: Soldier, tgt: Vector3) -> bool:
	if not any or tgt.y > BELOW_Y or s.dead or Net.puppet():
		return false
	var h = FobHouse.house_below(tgt)
	if h == null:
		return false
	_mine(s)
	var here: = s.global_position
	if here.y > BELOW_Y:


		if not h.hatch_open or h.fallen:
			return false
		var top: Vector3 = h.hatch_top()
		if Vector2(here.x - top.x, here.z - top.z).length() > HATCH_NEAR:
			if s.path_index < s.path.size():
				s.path.insert(s.path_index, top)
			return false
		s.bw_lip = h
		return true
	s.bw_on = h
	walks += 1
	return true



static func holds(s: Soldier) -> bool:
	return any and s.bw_gen == gen and (s.bw_on != null or s.bw_lip != null)














static var crew_bar_on: bool = not UserArgs.args.has("--oldbasementcrew")


static func crew_bars(s: Soldier) -> bool:
	if not any or not crew_bar_on:
		return false
	if s.bw_gen == gen and (s.bw_on != null or s.bw_lip != null or not s.bw_owed.is_empty()):
		return true
	if s.global_position.y <= BELOW_Y and FobHouse.house_below(s.global_position) != null:
		return true
	var i: = s.path_index
	var last: = mini(s.path.size(), i + 3)
	while i < last:
		var p: Vector3 = s.path[i]
		if p.y <= BELOW_Y and FobHouse.house_below(p) != null:
			return true
		i += 1
	return false



static func advance(s: Soldier, delta: float) -> bool:
	if not any or Net.puppet():
		return false
	_mine(s)

	if s.bw_lip != null:
		var hl: FobHouse = s.bw_lip
		if s.dead or s.downed or s.traversing_trench():
			s.bw_lip = null
			return false
		var lip: Vector3 = hl.jump_from()
		if _walk_at(s, lip, delta, 0.0, Soldier.WALK_SPEED):
			s.bw_lip = null
			start_down(s, hl)
		return true
	if not s.bw_owed.is_empty():
		var o: Array = s.bw_owed
		if int(o[2]) != s.route_serial:
			s.bw_owed = []
		elif bool(o[3]) and s.bw_on == null and not s.traversing_trench():
			s.bw_owed = []
			if s.brain != null and is_instance_valid(s.brain):
				replans += 1
				s.brain._path_to_inner(o[0], float(o[1]))
	if s.bw_on == null:

		if s.global_position.y > BELOW_Y or s.traversing_trench() or s.dead or s.downed:
			return false
		var hc = FobHouse.house_below(s.global_position)
		if hc == null or not (hc.cellar as Rect2).has_point(Vector2(s.global_position.x, s.global_position.z)):
			return false
		s.bw_on = hc
		caught += 1
	var h: FobHouse = s.bw_on
	if s.dead or s.downed or not is_instance_valid(s):
		s.bw_on = null
		return false

	if s.cover_entry != Soldier.CoverEntry.NONE:
		s.cancel_cover_entry()
	s.crouch_target = 1.0

	while s.path_index < s.path.size():
		var tgt: Vector3 = s.path[s.path_index]
		if h.below(tgt):
			if _walk(s, tgt, delta):
				s.path_index += 1
				continue
			return true
		if tgt.y > BELOW_Y:

			if not h.hatch_open or h.fallen:
				return _out_nearest(s, h, tgt, delta)
			var foot: Vector3 = h.hatch_foot()
			if not _walk(s, foot, delta):
				return true
			start_up(s, h)
			s.bw_on = null
			return true

		return _out_nearest(s, h, tgt, delta)
	if s.path_index >= s.path.size() and not s.path.is_empty():
		s.path.clear()
		s.path_index = 0

	s._planar_velocity = Vector3.ZERO
	s.velocity = Vector3.ZERO
	return true




static func _out_nearest(s: Soldier, h, tgt: Vector3, delta: float) -> bool:
	var m: Dictionary = h.mouth_near(tgt)
	if m.is_empty():
		s._planar_velocity = Vector3.ZERO
		s.velocity = Vector3.ZERO
		return true
	var inn: Vector3 = m. in 
	var out: Vector3 = m.out
	var p: = s.global_position


	var mn: Vector2 = m.n
	var past: bool = Vector2(p.x - inn.x, p.z - inn.z).dot(mn) > -0.05\
	and absf(Vector2(p.x - inn.x, p.z - inn.z).dot(Vector2( - mn.y, mn.x))) < EXIT_SIDE
	if not past and not (m.strip as Rect2).has_point(Vector2(p.x, p.z)):
		_walk(s, inn, delta)
		return true
	if not _walk(s, out, delta):
		return true
	s.bw_on = null
	_due(s)

	if s.path_index < s.path.size() and Vector2((s.path[s.path_index] as Vector3).x - out.x, 
			(s.path[s.path_index] as Vector3).z - out.z).length() < 0.3:
		s.path_index += 1
	return true



static func _walk(s: Soldier, tgt: Vector3, delta: float) -> bool:
	return _walk_at(s, tgt, delta, - FobHouse.DEPTH, SPEED)



static func _walk_at(s: Soldier, tgt: Vector3, delta: float, y: float, pace: float) -> bool:
	var p: = s.global_position
	var to: = Vector3(tgt.x - p.x, 0.0, tgt.z - p.z)
	var d: = to.length()
	var stride: = pace * maxf(delta, 0.0)
	if d <= maxf(REACH, stride):
		s.global_position = Vector3(tgt.x, y, tgt.z)
		s._planar_velocity = Vector3.ZERO if delta <= 0.0 else to / maxf(delta, 0.0001)
		s.velocity = s._planar_velocity
		return true
	var dir: = to / d
	s.global_position = Vector3(p.x + dir.x * stride, y, p.z + dir.z * stride)
	s._planar_velocity = dir * pace
	s.velocity = s._planar_velocity
	s.face(dir)
	return false




static func start_up(s: Soldier, h) -> void :
	var crest: Vector3 = h.hatch_crest()
	crest.y = 0.06
	var dir: = Vector3( - h.hatch_dir.x, 0.0, - h.hatch_dir.y)
	var crossing: = {"entering": false, "crest": crest, "inside": s.global_position, 
		"outside": h.hatch_top(), "direction": dir}
	_traverse(s, Soldier.TrenchTraverse.CLIMB_OUT, crossing)
	TrenchClimbBody.begin(s, crossing)
	climbs += 1
	_due(s)



static func start_down(s: Soldier, h) -> void :
	var crest: Vector3 = h.hatch_crest()
	crest.y = 0.06
	var dir: = Vector3(h.hatch_dir.x, 0.0, h.hatch_dir.y)
	var hc: Vector3 = h.hatch
	var land: = Vector3(hc.x + dir.x * 0.2, - FobHouse.DEPTH, hc.z + dir.z * 0.2)
	var crossing: = {"entering": true, "crest": crest, "inside": land, "outside": s.global_position, 
		"direction": dir}
	_traverse(s, Soldier.TrenchTraverse.JUMP_IN, crossing)
	jumps += 1



static func _traverse(s: Soldier, kind: int, crossing: Dictionary) -> void :
	s.trench_traverse = kind
	s.trench_traverse_phase = 0.0
	s._trench_t = 0.0
	s._trench_loco0 = Vector2.ZERO
	s._trench_gait0 = 0.0
	s._trench_from = s.global_position
	s._trench_to = crossing.inside if kind == Soldier.TrenchTraverse.JUMP_IN else crossing.outside
	s._trench_dir = crossing.direction
	s.trench_traverse_crest = crossing.crest
	s.face(s._trench_dir, true)
	s.stop_aiming()
	s.blind_fire = false
	s.bracing = false
	s.brace_at = Vector3.INF
	s.crouch_target = 0.0
	s._planar_velocity = Vector3.ZERO
	s.velocity = Vector3.ZERO




static func owe(s: Soldier, dest: Vector3, speed: float) -> void :
	_mine(s)
	s.bw_owed = [dest, speed, s.route_serial, false]



static func _due(s: Soldier) -> void :
	if s.bw_gen == gen and not s.bw_owed.is_empty():
		s.bw_owed[3] = true
