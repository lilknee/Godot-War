class_name StairWalk
extends RefCounted










































const UP: = 1.05
const DOWN: = 1.3
const RUN_K: = 1.6

const OFF_FLOOR: = 0.45

const ON_LINE: = 1.1

const FOOT_NEAR: = 1.6

var pts: = PackedVector3Array()
var i: = 0
var speed: = UP

var goal: = Vector3.ZERO



var replan: = false

var house: = false


var grand: = false
var top_y: = 0.0

var turned: = false

static var walks: = 0

static var rescues: = 0

static var house_rescues: = 0

static var on: = not UserArgs.args.has("--oldstairs")








static var house_rescue_on: = not UserArgs.args.has("--oldhouseflight")

const HOUSE_SIDE: = 1.45


static var old_replan: = UserArgs.args.has("--oldstairreplan")




static func begin(s, tgt: Vector3) -> bool:
	if s.stairs != null:
		return false
	var y: float = s.global_position.y
	if absf(tgt.y - y) < 2.0:


		if on and s.path_index + 1 < s.path.size() and absf(s.path[s.path_index + 1].y - y) > 2.0\
		and Vector2(tgt.x - s.global_position.x, tgt.z - s.global_position.z).length() < FOOT_NEAR:
			var nxt: Vector3 = s.path[s.path_index + 1]
			var hl: = house_leg(s.game, s.global_position, nxt)
			if not hl.is_empty():
				var hw: = StairWalk.new()

				if TickCrew.phase and TickCrew.audit > 0:
					TickCrew.mine(hw)
				hw.pts = hl
				hw.goal = nxt
				hw.speed = _pace(s, nxt.y > y)
				hw.house = true
				hw.top_y = maxf(nxt.y, y)
				s.stairs = hw
				s.path_index += 1
				if not TickCrew.phase or TickCrew.tally(&"StairWalk.walks"):
					walks += 1
				return true

		return on and y > OFF_FLOOR and off_flight(s, tgt)
	var leg: = BlockRoute.stair_for(s.game, s.global_position, tgt)
	var house_walk: = false

	var parl_walk: = false
	if leg.is_empty():
		leg = ParlRoute.stair_leg(s.game, s.global_position, tgt)
		parl_walk = not leg.is_empty()

	if leg.is_empty():
		leg = house_leg(s.game, s.global_position, tgt)
		house_walk = not leg.is_empty()
	if leg.is_empty():


		return on and y > OFF_FLOOR and house_off_flight(s, tgt)
	var w: = StairWalk.new()

	if TickCrew.phase and TickCrew.audit > 0:
		TickCrew.mine(w)
	w.pts = leg
	w.goal = tgt
	w.speed = _pace(s, tgt.y > s.global_position.y)
	w.house = house_walk
	w.grand = parl_walk and ParlRoute.grand_ground_on and ParlRoute.is_grand_leg(s.game, leg)
	w.top_y = maxf(tgt.y, y)
	s.stairs = w
	if not TickCrew.phase or TickCrew.tally(&"StairWalk.walks"):
		walks += 1
	return true








static func house_leg(game: Node, p: Vector3, tgt: Vector3) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if not on or RoofWalk.off or game == null or game.get("arena") == null:
		return out
	var up: = tgt.y > p.y

	var b = game.arena.building_at(tgt if up else p)
	if b == null or b.fallen or b.stair_line.size() < 4:
		return out



	if ParlRoute.grand_ground_on and b.has_meta("parliament") and not (ParlRoute.front_on and b.has_meta("parl_tower")):
		return out
	var line: PackedVector3Array = b.stair_line
	var start: Vector3 = line[0] if up else line[line.size() - 1]
	var end: Vector3 = line[line.size() - 1] if up else line[0]
	if end.distance_to(tgt) > 0.6 or Vector2(p.x - start.x, p.z - start.z).length() > 2.0\
	or absf(p.y - start.y) > 1.0:
		return out
	if up:
		for j in range(1, line.size()):
			out.append(line[j])
	else:
		for j in range(line.size() - 2, -1, -1):
			out.append(line[j])
	return out


static func _pace(s, up: bool) -> float:
	return (UP if up else DOWN) * (RUN_K if s.move_speed >= Soldier.RUN_SPEED * 0.8 else 1.0)










static func off_flight(s, tgt: Vector3, replan: = true) -> bool:
	if s.stairs != null:
		return false
	var p: Vector3 = s.global_position
	var f: = fposmod(p.y, PanelLayout.STOREY_H)
	if p.y < OFF_FLOOR or f < OFF_FLOOR or f > PanelLayout.STOREY_H - OFF_FLOOR:

		return house_off_flight(s, tgt, replan)
	var leg: = flight_leg(s.game, p, tgt.y > p.y)
	if leg.is_empty():
		return house_off_flight(s, tgt, replan)
	var w: = StairWalk.new()

	if TickCrew.phase and TickCrew.audit > 0:
		TickCrew.mine(w)
	w.pts = leg
	w.goal = leg[leg.size() - 1]
	w.speed = _pace(s, tgt.y > p.y)
	w.replan = replan
	s.stairs = w
	if not TickCrew.phase or TickCrew.tally(&"StairWalk.walks"):
		walks += 1
	if not TickCrew.phase or TickCrew.tally(&"StairWalk.rescues"):
		rescues += 1
	return true





static func house_off_flight(s, tgt: Vector3, replan: = true) -> bool:
	if not house_rescue_on or s.stairs != null or not on or RoofWalk.off or s.game == null:
		return false
	var p: Vector3 = s.global_position
	var b = _house_flight_at(s.game, p)
	if b == null:
		return false
	var up: = absf(tgt.y - (b.stair_line[2] as Vector3).y) < 1.0
	var leg: = house_flight_leg(s.game, p, up)
	if leg.is_empty():
		return false
	var w: = StairWalk.new()

	if TickCrew.phase and TickCrew.audit > 0:
		TickCrew.mine(w)
	w.pts = leg
	w.goal = leg[leg.size() - 1]
	w.speed = _pace(s, up)
	w.replan = replan
	w.house = true
	w.top_y = (b.stair_line[2] as Vector3).y
	s.stairs = w
	if not TickCrew.phase or TickCrew.tally(&"StairWalk.walks"):
		walks += 1
	if not TickCrew.phase or TickCrew.tally(&"StairWalk.rescues"):
		rescues += 1
	if not TickCrew.phase or TickCrew.tally(&"StairWalk.house_rescues"):
		house_rescues += 1
	return true







static func turn_for(s, dest: Vector3) -> bool:
	var w = s.stairs
	if w == null or not w.house or w.turned or not house_rescue_on:
		return false
	var want_up: = absf(dest.y - w.top_y) < 1.0
	var going_up: bool = w.goal.y > w.top_y - 1.0
	if want_up == going_up:
		return false
	s.stairs = null
	if not house_off_flight(s, dest, false):

		return false
	s.stairs.turned = true
	if not TickCrew.phase or TickCrew.tally(&"StairWalk.turns"):
		turns += 1
	return true



static var turns: = 0



static func on_house_flight(s) -> bool:
	return house_rescue_on and s.stairs == null and not house_flight_leg(s.game, s.global_position, true).is_empty()






static func house_flight_leg(game: Node, p: Vector3, up: bool) -> PackedVector3Array:
	var out: = PackedVector3Array()
	if not on or RoofWalk.off or game == null:
		return out
	var b = _house_flight_at(game, p)
	if b == null:
		return out
	var line: PackedVector3Array = b.stair_line
	var bot: Vector3 = line[1]
	var top: Vector3 = line[2]
	var ax: = Vector2(top.x - bot.x, top.z - bot.z)
	var run: = ax.length()
	if run < 0.1:
		return out
	var u: = ax / run
	var q: = Vector2(p.x - bot.x, p.z - bot.z)
	var t: = q.dot(u) / run
	if t < -0.05 or t > 1.05 or absf(q.x * u.y - q.y * u.x) > HOUSE_SIDE:
		return out
	var tc: = clampf(t, 0.0, 1.0)
	var ramp_y: = lerpf(bot.y, top.y, tc)

	if absf(p.y - ramp_y) > 0.9 or p.y < bot.y + OFF_FLOOR * 0.5 or p.y > top.y - 0.12:
		return out
	out.append(bot.lerp(top, tc))
	if up:
		out.append(top)
		out.append(line[3])
	else:
		out.append(bot)
		out.append(line[0])
	return out





const HOUSE_CELL: = 16.0
static var _hcells: = {}
static var _hcells_of: Array = []
static var _hcells_n: = -1
static var _hcells_first = null


static func _house_flight_at(game: Node, p: Vector3):
	var arena = game.get("arena")
	if arena == null:
		return null
	var bs: Array = arena.buildings


	if not is_same(bs, _hcells_of) or bs.size() != _hcells_n\
	or ( not bs.is_empty() and not is_same(bs[0], _hcells_first)):
		_hcells.clear()
		_hcells_of = bs
		_hcells_n = bs.size()
		_hcells_first = bs[0] if not bs.is_empty() else null
		for b in bs:
			if b == null or b.get("block") != null or not b.has_upper or (b.stair_line as PackedVector3Array).size() < 4:
				continue


			if ParlRoute.grand_ground_on and b.has_meta("parliament")\
			and not (ParlRoute.front_on and b.has_meta("parl_tower")):
				continue
			var a: Vector3 = b.stair_line[1]
			var e: Vector3 = b.stair_line[2]
			var r: = Rect2(Vector2(minf(a.x, e.x), minf(a.z, e.z)), Vector2.ZERO)\
			.expand(Vector2(maxf(a.x, e.x), maxf(a.z, e.z))).grow(HOUSE_SIDE + 0.1)
			for cx in range(floori(r.position.x / HOUSE_CELL), floori(r.end.x / HOUSE_CELL) + 1):
				for cz in range(floori(r.position.y / HOUSE_CELL), floori(r.end.y / HOUSE_CELL) + 1):
					var k: = Vector2i(cx, cz)
					if not _hcells.has(k):
						_hcells[k] = []
					(_hcells[k] as Array).append([r, b])
	var list = _hcells.get(Vector2i(floori(p.x / HOUSE_CELL), floori(p.z / HOUSE_CELL)))
	if list == null:
		return null
	var q: = Vector2(p.x, p.z)
	for e in list:
		if (e[0] as Rect2).has_point(q) and not e[1].fallen:
			return e[1]
	return null




static func flight_leg(game: Node, p: Vector3, up: bool) -> PackedVector3Array:
	var blk = BlockRoute.block_over(game, p)
	if blk == null:
		return PackedVector3Array()
	var L: PanelLayout = blk.layout
	var q: = L.to_local(p)
	var sec: = clampi(int(floor(q.x / PanelLayout.SECTION_L)), 0, L.sections.size() - 1)
	var g: = L.stair_geometry(sec)
	if q.x < (g.inner as Vector2).x - 0.3 or q.x > (g.inner as Vector2).y + 0.3\
	or q.y < -0.2 or q.y > PanelLayout.YARD_V + 0.2:
		return PackedVector3Array()
	var lo: = clampi(int(floor(p.y / PanelLayout.STOREY_H)), 0, blk.storeys - 1)
	if not blk.stair_alive(sec, lo):
		return PackedVector3Array()
	var line: = L.stair_points(sec, lo)
	var best_i: = -1
	var best_d: = ON_LINE * ON_LINE
	var best_c: = p
	for j in line.size() - 1:
		var c: = Geometry3D.get_closest_point_to_segment(p, line[j], line[j + 1])
		var d: = c.distance_squared_to(p)
		if d < best_d:
			best_d = d
			best_i = j
			best_c = c
	if best_i < 0:
		return PackedVector3Array()
	var leg: = PackedVector3Array()
	leg.append(best_c)
	if up:
		for j in range(best_i + 1, line.size()):
			leg.append(line[j])
	else:
		for j in range(best_i, -1, -1):
			leg.append(line[j])
	return leg




static func landing_of(s) -> Vector3:
	return s.stairs.goal if s.stairs != null else s.global_position




func _to_hold(p: Vector3, at: Vector3) -> float:
	var q: = p
	var acc: = 0.0
	for j in range(i, pts.size()):
		var c: = Geometry3D.get_closest_point_to_segment(at, q, pts[j])
		if c.distance_to(at) < 0.25:
			return acc + q.distance_to(c)
		acc += q.distance_to(pts[j])
		q = pts[j]
	return -1.0



static func held(s) -> bool:
	if s.stairs == null or s.stair_hold == Vector3.INF or SimClock.ms() >= s.stair_hold_until:
		return false
	return (s.global_position as Vector3).distance_to(s.stair_hold) < 0.35




const STAIR_GAP: = preload("res://scripts/units/stair_gap.gd")


func advance(s, delta: float) -> bool:
	if s.dead or s.downed or s.blast_helpless():
		s.stairs = null
		return false



	if grand and ((s.prone != null and s.prone.active()) or s.lying_on() or s.path_index >= s.path.size()
			or (s.path[s.path_index] as Vector3).distance_to(goal) > 0.6):
		s.stairs = null
		return false
	var p: Vector3 = s.global_position
	var step: = speed * delta

	if grand and float(s.crouch_amount) > 0.5:
		step *= 0.6





	if STAIR_GAP.on and not TickCrew.phase:
		var gap_room: float = STAIR_GAP.room(s, self)
		if gap_room < 0.03:
			s._planar_velocity = Vector3.ZERO
			s.velocity = Vector3.ZERO
			return true
		step = minf(step, gap_room)

	if s.stair_hold != Vector3.INF and not house and SimClock.ms() < s.stair_hold_until:
		var lim: = _to_hold(p, s.stair_hold)
		if lim >= 0.0:
			step = minf(step, lim)
			if lim < 0.03:
				s._planar_velocity = Vector3.ZERO
				s.velocity = Vector3.ZERO
				return true
	while step > 0.0 and i < pts.size():
		var to: = pts[i] - p
		var d: = to.length()
		if d <= step:
			p = pts[i]
			step -= d
			i += 1
		else:
			p += to / d * step
			step = 0.0
	var ahead: Vector3 = pts[mini(i, pts.size() - 1)] - p
	ahead.y = 0.0
	var flat: = ahead.length()
	if flat > 0.05:
		var dir: = ahead / flat
		s.desired_facing = dir
		var horizontal: = speed * clampf(flat / maxf((pts[mini(i, pts.size() - 1)] - p).length(), 0.01), 0.3, 1.0)
		s._planar_velocity = dir * horizontal
	s.velocity = Vector3.ZERO
	s.global_position = p
	if i < pts.size():
		return true

	s.stairs = null
	if s.path_index < s.path.size() and s.path[s.path_index].distance_to(goal) < 0.6:
		s.path_index += 1
		if s.path_index >= s.path.size():
			s.path.clear()
	elif replan:
		s.path.clear()
		s.path_index = 0
	return true
