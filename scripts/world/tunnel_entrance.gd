class_name TunnelEntrance
extends Node3D




































































const HATCH: = 1.1
const RUNG_TOP: = 0.0

const RUNG_TOP_OLD: = 0.45

const FRAME_W: = 0.14
const FRAME_H: = 0.11

const LADDER_STAND: = 0.4






const BUILD_WORK: = 16.7
const BUILD_WORK_1112: = 50.0
const BUILD_WORK_OLD: = 110.0
const BUILD_CREW: = 3
const BUILD_CALL: = 26.0



const DAYLIGHT: = Color(0.78, 0.86, 1.0)
const DAYLIGHT_ENERGY: = 2.6






















const LID_OPEN: = deg_to_rad(172.0)
const LID_OPEN_RATE: = 7.5
const LID_CLOSE_RATE: = 4.0
const LID_HOLD: = 1.6
const LID_FALL: = 14.0
const LID_AUTO_SHUT: = 7.0

const LID_KEEP_R: = 7.0





const TRUNK: = 1.9


const SPOIL_M: = 2.3
const CLEAR_M: = 1.9


const LINER_DEPTH: = 2.6


const LID_NEAR: = 1.5


const PEEK_T: = 0.75


var ladder_peek: = PEEK_T




const TRENCH_CLEAR: = HATCH * 0.5 + 0.2
const TRENCH_HEAD_CLEAR: = 0.35
const TRENCH_SLIDE: = 2.4
const TRENCH_SLIDE_STEP: = 0.3



const LANDING_REACH: = TunnelNet.CHANNEL * 0.5 - 0.3



const TRENCH_STAND_ALONG: = 1.25
const TRENCH_STAND_ACROSS: = 0.4
const HEAD_PAST_RUNGS: = 0.75


const TRENCH_SILL: = 0.1



var game: Node = null
var net: TunnelNet = null
var team: = 0

var cell: = Vector2i(-9999, -9999)
var built: = false

var fallen: = false

var cellar: = false




var trench: = false
var _toward: = Vector3.FORWARD
var landing: Array = []





var known: = true


const LADDER_GAP: = 1.2
var _on_ladder: Array = []
var _ladder_up: = false





var passage: = {}

const PASSAGE_LINGER: = 3.0
const PASSAGE_MAX: = 120.0
var _above: MeshInstance3D = null
var _below: MeshInstance3D = null
var _hole: MeshInstance3D = null
var _light: SpotLight3D = null


var _lid_pivot: Node3D = null
var _lid_a: = 0.0
var _lid_want: = false
var _lid_since: = -99.0
var _lid_sound_open: = false
var _lid_ask: = 0.0




var _lid_mover: Node = null
var _lid_owner: Node = null
var _lid_vel: = 0.0
var _lid_alone: = 0.0

var lid_forced: = false



var lid_opens: = 0
var lid_shuts: = 0




var holed: = false
var _liner: MeshInstance3D = null
var _cap_shut: MeshInstance3D = null
var _cap_open: MeshInstance3D = null









static func placement_error(g: Node, at: Vector3, team: int) -> String:
	if g == null or g.arena == null or g.trench == null or g.get("tunnels") == null:
		return "NO GROUND"
	var half: float = g.arena.half - 6.0
	if absf(at.x) > half or absf(at.z) > half:
		return "OFF MAP"
	var point_why: = CapturePoints.ground_error(g, at, HATCH * 0.5)
	if point_why != "":
		return point_why

	var ts: = trench_site(g, at, team)
	if not ts.is_empty():
		return String(ts.get("why", ""))
	var c: Vector2i = g.trench.cell_of(at)
	var why: = _cell_error(g, c, at, team)
	if why == "":
		return ""

	if g.arena.building_at(Vector3(at.x, 0.0, at.z)) != null and site_cell(g, at, team) != TrenchNet.NONE:
		return ""
	return why





const CELLAR_SNAP: = 2


static func site_cell(g: Node, at: Vector3, team: int) -> Vector2i:
	if g == null or g.arena == null or g.trench == null:
		return TrenchNet.NONE
	var trench: TrenchNet = g.trench
	var ts: = trench_site(g, at, team)
	if not ts.is_empty():
		return ts.get("cell", TrenchNet.NONE)
	var c: Vector2i = trench.cell_of(at)
	if _cell_error(g, c, at, team) == "":
		return c
	var b = g.arena.building_at(Vector3(at.x, 0.0, at.z))
	if b == null:
		return TrenchNet.NONE
	var best: = TrenchNet.NONE
	var best_d: = INF
	for dx in range( - CELLAR_SNAP, CELLAR_SNAP + 1):
		for dz in range( - CELLAR_SNAP, CELLAR_SNAP + 1):
			if dx == 0 and dz == 0:
				continue
			var n: = c + Vector2i(dx, dz)
			var w: Vector3 = trench.centre_of(n)
			if g.arena.building_at(Vector3(w.x, 0.0, w.z)) != b:
				continue
			if _cell_error(g, n, w, team) != "":
				continue
			var d: = Vector2(w.x - at.x, w.z - at.z).length_squared()
			if d < best_d:
				best_d = d
				best = n
	return best





static func _cell_error(g: Node, c: Vector2i, at: Vector3, _team: int, 
		from_below: = false) -> String:
	var trench: TrenchNet = g.trench
	var tunnels: TunnelNet = g.tunnels
	if not trench.in_bounds(c):
		return "OFF MAP"
	var w: Vector3 = trench.centre_of(c)
	var half: float = g.arena.half - 6.0
	if absf(w.x) > half or absf(w.z) > half:
		return "OFF MAP"
	if from_below:

		if not tunnels.has(c) and not TunnelExit.staked_ours(g, c, _team):
			return "NOT A TUNNEL"
	elif tunnels.has(c) or tunnels.staked(c):
		return "ALREADY A TUNNEL"
	for e: TunnelEntrance in tunnels.entrances:
		if is_instance_valid(e) and maxi(absi(e.cell.x - c.x), absi(e.cell.y - c.y)) < 2:
			return "TOO NEAR ANOTHER ENTRANCE"
	var q: = Vector2(w.x, w.z)
	for h: Rect2 in trench.holes:
		if h.grow(1.0).has_point(q):
			return "IN THE WATER"
	if trench.on_carve(Vector3(w.x, 0.0, w.z)) or trench.on_carve(at):
		return "TOO NEAR A PIT"
	if trench.can_place(c):
		return ""

	var b = g.arena.building_at(Vector3(w.x, 0.0, w.z))
	if b == null or trench.has(c) or trench.works.has(c):
		return "NO ROOM"
	if cellar_offset(g, c) == Vector3.INF:
		return "NO ROOM"
	return ""





static func exit_error(g: Node, c: Vector2i, team: int) -> String:
	if g == null or g.arena == null or g.trench == null or g.get("tunnels") == null:
		return "NO GROUND"
	var w: Vector3 = g.trench.centre_of(c)


	var ts: = trench_site(g, Vector3(w.x, 0.0, w.z), team, c)
	if not ts.is_empty():
		return String(ts.get("why", ""))
	return _cell_error(g, c, Vector3(w.x, 0.0, w.z), team, true)







static func cellar_offset(g: Node, c: Vector2i) -> Vector3:
	var trench: TrenchNet = g.trench
	var m: TacticalMap = g.map
	if m == null or trench == null:
		return Vector3.INF
	var w: Vector3 = trench.centre_of(c)
	var b = g.arena.building_at(Vector3(w.x, 0.0, w.z))
	var best: = Vector3.INF
	var best_d: = INF
	var steps: = [0.0, -0.25, 0.25, -0.5, 0.5, -0.75, 0.75]
	for ox: float in steps:
		for oz: float in steps:
			var off: = Vector3(ox, 0.0, oz)
			var p: = w + off
			if b != null and g.arena.building_at(Vector3(p.x, 0.0, p.z)) != b:
				continue
			var clear: = true

			for d in [Vector3.ZERO, Vector3(0.5, 0.0, 0.5), Vector3(-0.5, 0.0, 0.5), 
					Vector3(0.5, 0.0, -0.5), Vector3(-0.5, 0.0, -0.5), Vector3(0.0, 0.0, -1.1)]:
				if m.is_solid_world(p + d):
					clear = false
					break
			if not clear:
				continue
			var dd: = off.length_squared()
			if dd < best_d:
				best_d = dd
				best = off
	return best























static func trench_site(g: Node, at: Vector3, _team: int, pin: = TrenchNet.NONE) -> Dictionary:
	var trench: TrenchNet = g.trench
	var tunnels: TunnelNet = g.get("tunnels")
	if trench == null or tunnels == null or not trench.has_channels():
		return {}
	var flat: = Vector3(at.x, 0.0, at.z)
	if not trench.contains_point(flat):
		return {}
	var runs: TrenchRuns = trench.runs
	var p: = flat
	var along: = Vector3.FORWARD
	if runs != null and runs.contains(flat):


		for i in 4:
			var d: = runs.sdf(p.x, p.z)
			if d <= - TRENCH_CLEAR:
				break
			var nrm: = runs.normal_at(p.x, p.z)
			if nrm == Vector2.ZERO:
				break
			p -= Vector3(nrm.x, 0.0, nrm.y) * (TRENCH_CLEAR + d + 0.02)
		if runs.sdf(p.x, p.z) > - TRENCH_CLEAR:
			return {"why": "THE TRENCH IS TOO NARROW"}





		along = _channel_axis(g, p)
	else:


		var c0: = trench.cell_of(flat)
		if not trench.has(c0):
			return {}
		var w0: = trench.centre_of(c0)
		p = Vector3(w0.x, 0.0, w0.z)
		for d: Vector2i in TrenchNet.DIRS:
			if trench.has(c0 + d):
				along = Vector3(float(d.x), 0.0, float(d.y))
				break
	if along.length_squared() < 0.5:
		along = Vector3.FORWARD
	along = along.normalized()

	var toward: = Vector3.ZERO
	var best: = - INF
	for sgn in [1.0, -1.0]:
		var t: Vector3 = along * sgn
		if not _floor_free(g, p + t * (HATCH * 0.5 - 0.05 + HEAD_PAST_RUNGS), TRENCH_HEAD_CLEAR):
			continue
		var sc: float = - t.z
		if sc > best:
			best = sc
			toward = t
	if toward == Vector3.ZERO:
		return {"why": "NO ROOM FOR THE LADDER"}

	var found: = {}
	var steps: = int(TRENCH_SLIDE / TRENCH_SLIDE_STEP)
	for k in range(0, steps + 1):
		for sgn2 in ([1.0] if k == 0 else [1.0, -1.0]):
			var q: Vector3 = p + along * (float(k) * TRENCH_SLIDE_STEP * sgn2)
			var c: = trench.cell_of(q)
			if (pin != TrenchNet.NONE and c != pin) or not trench.in_bounds(c):
				continue
			if k > 0 and ( not _floor_free(g, q, TRENCH_CLEAR)
					or not _floor_free(g, q + toward * (HATCH * 0.5 - 0.05 + HEAD_PAST_RUNGS), 
						TRENCH_HEAD_CLEAR)):
				continue
			var w: = trench.centre_of(c)
			var foot: Vector3 = q + toward * (HATCH * 0.5 - 0.05 - LADDER_STAND)
			var step: Vector3 = foot - toward * 0.35
			var sx: = 0
			var sz: = 0
			var ok: = true
			for pt: Vector3 in [foot, step]:
				var ox: = pt.x - w.x
				var oz: = pt.z - w.z
				var bx: = absf(ox) > LANDING_REACH
				var bz: = absf(oz) > LANDING_REACH
				if bx and bz:
					ok = false
				if bx:
					sx = 1 if ox > 0.0 else -1
				if bz:
					sz = 1 if oz > 0.0 else -1
			if not ok or (sx != 0 and sz != 0):
				continue
			var land: Array = []
			if sx != 0 or sz != 0:
				land.append(c + Vector2i(sx, sz))
			found = {"at": Vector3(q.x, - TrenchNet.DEPTH, q.z), "toward": toward, "cell": c, 
				"off": Vector3(q.x - w.x, 0.0, q.z - w.z), "landing": land}
			break
		if not found.is_empty():
			break
	if found.is_empty():
		return {"why": "NO ROOM FOR THE LADDER"}

	var c1: Vector2i = found.cell
	var w1: Vector3 = found.at
	var half: float = g.arena.half - 6.0 if g.arena != null else INF
	if absf(w1.x) > half or absf(w1.z) > half:
		return {"why": "OFF MAP"}
	if pin == TrenchNet.NONE and (tunnels.has(c1) or tunnels.staked(c1)):
		return {"why": "ALREADY A TUNNEL"}
	for lc: Vector2i in found.landing:
		if tunnels.has(lc) and tunnels.team_of(lc) != _team:
			return {"why": "THEIR TUNNEL IS UNDER IT"}
	for e: TunnelEntrance in tunnels.entrances:
		if is_instance_valid(e) and maxi(absi(e.cell.x - c1.x), absi(e.cell.y - c1.y)) < 2:
			return {"why": "TOO NEAR ANOTHER ENTRANCE"}
	if trench.works.has(c1) and pin == TrenchNet.NONE:
		return {"why": "WORK IS STAKED HERE"}
	if trench.nests.has(c1):
		return {"why": "A GUN IS HERE"}
	if trench.on_carve(Vector3(w1.x, 0.0, w1.z)):
		return {"why": "TOO NEAR A PIT"}

	if g.arena != null and trench.blocked_at(Vector3(w1.x, 0.0, w1.z), HATCH * 0.5 + 0.15):
		return {"why": "NO ROOM"}
	found.stand = _trench_stands(g, w1, toward)
	return found






const CHANNEL_PROBE: = 3.0


static func _channel_axis(g: Node, p: Vector3) -> Vector3:
	var best: = Vector3.FORWARD
	var best_len: = -1.0
	for i in 18:
		var th: = float(i) * PI / 18.0
		var u: = Vector3(cos(th), 0.0, sin(th))
		var reach: = 0.0
		for sgn in [1.0, -1.0]:
			var r: = 0.0
			while r + 0.25 <= CHANNEL_PROBE:
				if not _floor_free(g, p + u * (sgn * (r + 0.25)), TRENCH_HEAD_CLEAR):
					break
				r += 0.25
			reach += r
		if reach > best_len + 0.01:
			best_len = reach
			best = u
	return best





static func _floor_free(g: Node, q: Vector3, clear: float) -> bool:
	var trench: TrenchNet = g.trench
	var flat: = Vector3(q.x, 0.0, q.z)
	var runs: TrenchRuns = trench.runs
	if runs != null and runs.contains(flat):
		return runs.sdf(q.x, q.z) <= - clear
	return trench.contains_point(flat)







static func _trench_stands(g: Node, at: Vector3, toward: Vector3) -> Array:
	var across: = toward.cross(Vector3.UP)
	var out: Array = []
	for o: Array in [[1.0, 1.0], [1.0, -1.0], [-1.0, 1.0], [-1.0, -1.0], [1.0, 0.0], [-1.0, 0.0]]:
		var q: Vector3 = at + toward * (TRENCH_STAND_ALONG * float(o[0]))\
		+ across * (TRENCH_STAND_ACROSS * float(o[1]))
		if not _floor_free(g, q, 0.3):
			continue
		out.append(Vector3(q.x, - TrenchNet.DEPTH, q.z))
		if out.size() >= BUILD_CREW:
			break
	if out.is_empty():
		out.append(Vector3(at.x, - TrenchNet.DEPTH, at.z) + toward * TRENCH_STAND_ALONG)
	return out


func setup(g: Node, n: TunnelNet, in_team: int, c: Vector2i, is_cellar: bool, 
		off: = Vector3.ZERO, on_trench: = false, toward: = Vector3.FORWARD, 
		land: Array = []) -> void :
	game = g
	net = n
	team = in_team
	cell = c
	cellar = is_cellar
	trench = on_trench
	landing = land.duplicate()
	var w: Vector3 = n.centre_of(c)




	var t: = Vector3(toward.x, 0.0, toward.z)
	_toward = t.normalized() if on_trench and t.length_squared() > 0.5 else Vector3.FORWARD
	var deck: = - TrenchNet.DEPTH + TRENCH_SILL if on_trench else 0.0
	global_transform = Transform3D(Basis.looking_at(_toward, Vector3.UP), 
		Vector3(w.x + off.x, deck, w.z + off.z))
	_draw_staked()




func deck_y() -> float:
	return global_position.y



func rung_point() -> Vector3:
	return global_position + _toward * (HATCH * 0.5 - 0.05)


func toward() -> Vector3:
	return _toward








func _rungs_z() -> float:
	return - HATCH * 0.5 + 0.05





func ladder_foot() -> Vector3:
	var r: = rung_point() - _toward * LADDER_STAND
	return Vector3(r.x, TunnelNet.FLOOR, r.z)


func ladder_top() -> Vector3:
	var f: = ladder_foot()
	return Vector3(f.x, deck_y() + _rung_top(), f.z)


func _rung_top() -> float:
	return RUNG_TOP if HatchClimb.on else RUNG_TOP_OLD


func ladder_head() -> Vector3:
	var h: = rung_point() + _toward * HEAD_PAST_RUNGS
	return Vector3(h.x, deck_y(), h.z)


func ladder_line() -> Dictionary:
	var foot: = ladder_foot()
	var head: = ladder_head()
	var toward: = head - foot
	toward.y = 0.0
	toward = toward.normalized() if toward.length_squared() > 0.001 else Vector3.FORWARD
	return {"at": foot + toward * LADDER_STAND, "toward": toward, 
		"across": toward.cross(Vector3.UP), "rim": deck_y() + _rung_top()}


func claim_ladder(who: Node) -> bool:
	_lid_since = _clock()
	if _on_ladder.has(who):
		return true
	_prune_ladder()
	var up: bool = bool(who.ladder_going_up()) if who.has_method("ladder_going_up") else false
	if _on_ladder.is_empty():
		_on_ladder.append(who)
		_ladder_up = up
		return true

	if up != _ladder_up:
		return false




	var last = _on_ladder[_on_ladder.size() - 1]
	var y: float = float((last as Node3D).global_position.y)
	var gone: float = (ladder_top().y - y) if not up else (y - ladder_foot().y)
	var need: = LADDER_GAP
	if HatchClimb.on and not up:
		need = HatchClimb.CLAIM_GAP
		if not lid_open():
			return false
	if gone < need:
		return false
	_on_ladder.append(who)
	return true



func lid_open() -> bool:
	return _lid_a > LID_OPEN - 0.35


func lid_shut() -> bool:
	return _lid_a < 0.06


func lid_angle() -> float:
	return _lid_a



func lid_wants_opening(who: Node) -> bool:
	if lid_open():
		return false
	return not _lid_held() or _lid_owner == who




func lid_taken_by(who: Node) -> void :
	_lid_owner = who
	if who != null and who.get("team") != null and int(who.team) != team and not lid_open():
		lid_forced = true
	elif who != null and who.get("team") != null and int(who.team) == team:
		lid_forced = false


func _lid_held() -> bool:
	if _lid_owner == null or not is_instance_valid(_lid_owner):
		_lid_owner = null
		return false
	var o = _lid_owner
	if o.get("dead") == true or o.get("downed") == true or not o.traversing_ladder():
		_lid_owner = null
		return false
	return true




var _breach_until: = 0.0


func breach_at(secs: float) -> void :
	_breach_until = maxf(_breach_until, _sim() + secs)


func breach_live() -> bool:
	return _sim() < _breach_until



func _sim() -> float:
	if game != null and game.get("sim_time") != null:
		return float(game.sim_time)
	return _clock()





func last_through(who: Node) -> bool:
	if game == null or who == null:
		return false
	_prune_ladder()
	var i: = _on_ladder.find(who)
	for k in range(i + 1, _on_ladder.size()):
		var m = _on_ladder[k]
		if m != null and is_instance_valid(m) and int(m.team) == int(who.team):
			return false
	var up: bool = bool(who.ladder_going_up())
	var start: Vector3 = ladder_foot() if up else ladder_head()
	for s in game.near(start, LID_KEEP_R + 1.0):
		if s == null or not is_instance_valid(s) or s == who or s.dead or s.downed\
		or int(s.team) != int(who.team) or s.below != up:
			continue

		if _on_ladder.has(s):
			continue
		var p: Vector3 = s.global_position
		var d: = Vector2(p.x - start.x, p.z - start.z).length()
		if d > LID_KEEP_R:
			continue

		if s.traversing_ladder():
			return false
		if s.is_moving() and d < LID_KEEP_R:
			var v: Vector3 = s.velocity
			if Vector2(v.x, v.z).dot(Vector2(start.x - p.x, start.z - p.z)) > 0.0:
				return false
	return true





func _prune_ladder() -> void :
	for i in range(_on_ladder.size() - 1, -1, -1):
		var m = _on_ladder[i]
		if m == null or not is_instance_valid(m) or not m.traversing_ladder()\
		or m.get("dead") == true or m.get("downed") == true:
			_on_ladder.remove_at(i)


func release_ladder(who: Node) -> void :
	_on_ladder.erase(who)




func ladder_ahead_y(who: Node) -> float:
	var i: = _on_ladder.find(who)
	if i <= 0:
		return INF
	var m = _on_ladder[i - 1]
	if m == null or not is_instance_valid(m) or not m.traversing_ladder():
		return INF
	return float((m as Node3D).global_position.y)




func ladder_busy() -> bool:
	_prune_ladder()
	return not _on_ladder.is_empty()




func ladder_leg(a: Vector3, b: Vector3) -> Dictionary:
	if not built:
		return {}
	var foot: = ladder_foot()
	var head: = ladder_head()


	var deck: = deck_y() - 1.0
	var fa: = Vector2(a.x - foot.x, a.z - foot.z).length()
	var hb: = Vector2(b.x - head.x, b.z - head.z).length()
	if fa < 1.4 and hb < 1.6 and a.y < TunnelNet.BELOW_Y and b.y > deck:
		return {"up": true, "tower": self}
	var ha: = Vector2(a.x - head.x, a.z - head.z).length()
	var fb: = Vector2(b.x - foot.x, b.z - foot.z).length()
	if ha < 1.8 and fb < 1.4 and a.y > deck and b.y < TunnelNet.BELOW_Y:
		return {"up": false, "tower": self}
	return {}



func covers(p: Vector3) -> bool:
	return Vector2(p.x - global_position.x, p.z - global_position.z).length() < HATCH * 0.5 + 0.6




func surface_point() -> Vector3:
	return ladder_head()




func floor_point() -> Vector3:
	return ladder_foot() - ladder_line().toward * 0.35





func rim_point() -> Vector3:
	var across: = _toward.cross(Vector3.UP)
	return global_position + across * (0.72 if trench else 0.95) - _toward * 0.55




func _draw_staked() -> void :
	pass







func begin_passage(men: Array, down: bool) -> void :
	var list: Array = []
	for s in men:
		if s != null and is_instance_valid(s):
			list.append(s)
	if list.is_empty():
		return
	passage = {"men": list, "down": down, "t0": _clock(), "done_at": -1.0}





func passage_state() -> Dictionary:
	if passage.is_empty():
		return {}
	var down: bool = passage.down
	var total: = 0
	var through: = 0
	var waiting: = 0
	var climbing: = 0
	for s in passage.men:
		if s == null or not is_instance_valid(s) or s.dead:
			continue
		total += 1
		if s.traversing_ladder():
			if s.ladder == Soldier.Ladder.WAIT:
				waiting += 1
			else:
				climbing += 1
		elif s.below == down:
			through += 1
	var now: = _clock()
	var done: = total == 0 or through >= total
	if done:
		if float(passage.done_at) < 0.0:
			passage.done_at = now
		if now - float(passage.done_at) > PASSAGE_LINGER:
			passage = {}
			return {}
	elif now - float(passage.t0) > PASSAGE_MAX:
		passage = {}
		return {}
	return {"down": down, "through": through, "total": total, "waiting": waiting, 
		"climbing": climbing, "done": done}


static func _clock() -> float:
	return float(SimClock.ms()) * 0.001



func raise() -> void :
	if built:
		return
	built = true
	_build_meshes()
	_light = SpotLight3D.new()
	_light.name = "Daylight"
	_light.set_script(TunnelNet.DOUSED)
	_light.light_color = DAYLIGHT
	_light.light_energy = DAYLIGHT_ENERGY
	_light.spot_range = 7.5
	_light.spot_angle = 34.0
	_light.spot_attenuation = 1.2
	_light.shadow_enabled = false
	_light.light_cull_mask = TunnelNet.LAYER
	_light.layers = TunnelNet.LAYER
	_light.position = Vector3(0.0, -0.75, 0.0)
	_light.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	add_child(_light)


	if net != null and net.fog != null:
		known = net.fog.hatch_known(self)
	_light.visible = net != null and net.view_below and known
	if _below != null:
		_below.visible = known
	_lid_look()
	HatchHole.changed()




	if game != null and game.get("arena") != null and game.arena != null and not trench:
		var ar = game.arena
		if not cellar and ar.has_method("settle_ground"):
			ar.settle_ground([{"center": Vector3(global_position.x, 0.0, global_position.z), 
				"size": Vector3(SPOIL_M, 0.1, SPOIL_M)}], 0.8, 0.7)
		if ar.has_method("_recull_planting_within") and ar.has_method("_planting_ready")\
		and ar.get("skin") != null and ar.skin != null and ar._planting_ready():
			ar._recull_planting_within(Rect2(global_position.x - 1.0, global_position.z - 1.0, 2.0, 2.0))


func set_view(below: bool) -> void :
	if _light != null:
		_light.visible = below and known





func set_known(k: bool) -> void :
	if k == known:
		return
	known = k
	if _below != null:
		_below.visible = k
	if _light != null:
		_light.visible = k and net != null and net.view_below
	_lid_look()




static func _shade_at(y: float) -> float:
	var d: = - y
	if d <= 0.0:
		return 1.0
	if d < 0.3:
		return lerpf(1.0, 0.46, d / 0.3)
	if d < 0.95:
		return lerpf(0.46, 0.1, (d - 0.3) / 0.65)
	return lerpf(0.1, 0.0, clampf((d - 0.95) / 0.75, 0.0, 1.0))


func _build_meshes() -> void :
	var mat: Material = net.material() if net != null else null
	var mat_up: Material = net.material_above() if net != null else mat
	holed = HatchHole.cuts(self)



	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var h: = HATCH * 0.5
	var fr: = FRAME_W
	var fh: = FRAME_H
	var frame_col: = TunnelNet.COL_TIMBER









	if trench:
		var out: = 0.95
		var inn: = h + fr
		var band: = out - inn
		var ec: = TunnelNet.COL_EARTH * 1.15
		for s: Array in [
				[Vector3(0.0, 0.02, - (inn + band * 0.5)), Vector3(out * 2.0, 0.04, band)], 
				[Vector3(0.0, 0.02, inn + band * 0.5), Vector3(out * 2.0, 0.04, band)], 
				[Vector3( - (inn + band * 0.5), 0.02, 0.0), Vector3(band, 0.04, inn * 2.0)], 
				[Vector3(inn + band * 0.5, 0.02, 0.0), Vector3(band, 0.04, inn * 2.0)]]:
			TunnelNet.push_box(v, n, cl, s[0], s[1], ec, TrenchNet.KIND_EARTH)
	for s: Array in [[Vector3(0.0, 0.0, - h - fr * 0.5), Vector3(HATCH + fr * 2.0, fh, fr)], 
			[Vector3(0.0, 0.0, h + fr * 0.5), Vector3(HATCH + fr * 2.0, fh, fr)], 
			[Vector3( - h - fr * 0.5, 0.0, 0.0), Vector3(fr, fh, HATCH)], 
			[Vector3(h + fr * 0.5, 0.0, 0.0), Vector3(fr, fh, HATCH)]]:
		TunnelNet.push_box(v, n, cl, Vector3(s[0].x, fh * 0.5, s[0].z), s[1], 
			frame_col, TrenchNet.KIND_TIMBER)

	_build_lid(fh, h, fr, frame_col)

	_above = _mesh(v, n, cl, mat_up, 1)
	_above.name = "Above"
	add_child(_above)
	var rz: = _rungs_z()
	if holed:





		var lv: = PackedVector3Array()
		var ln: = PackedVector3Array()
		var lc: = PackedColorArray()
		var rows: = [0.0, -0.3, -0.95, - LINER_DEPTH]


		var earth: = TunnelNet.COL_EARTH * (0.95 if trench else 1.25)
		for fn: Vector3 in [Vector3(0, 0, 1), Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
			var fu: = fn.cross(Vector3.UP)
			var o: = - fn * h
			for r in rows.size() - 1:
				var y1: float = rows[r]
				var y0: float = rows[r + 1]
				var c1: = earth * _shade_at(y1)
				var c0: = earth * _shade_at(y0)
				c1.a = 1.0
				c0.a = 1.0
				var a: = o - fu * h + Vector3.UP * y0
				var b: = o + fu * h + Vector3.UP * y0
				var d: = o + fu * h + Vector3.UP * y1
				var e: = o - fu * h + Vector3.UP * y1
				for q: Array in [[a, c0], [b, c0], [d, c1], [a, c0], [d, c1], [e, c1]]:
					lv.append(q[0])
					ln.append(fn)
					lc.append(q[1])

		for p: Vector3 in [Vector3( - h, - LINER_DEPTH, - h), Vector3(h, - LINER_DEPTH, - h), 
				Vector3(h, - LINER_DEPTH, h), Vector3( - h, - LINER_DEPTH, - h), 
				Vector3(h, - LINER_DEPTH, h), Vector3( - h, - LINER_DEPTH, h)]:
			lv.append(p)
			ln.append(Vector3.UP)
			lc.append(Color(0.0, 0.0, 0.0, 1.0))
		_ladder(lv, ln, lc, rz, -1.9, -0.05, true)
		_liner = _mesh(lv, ln, lc, HatchHole.liner_material(), 1)
		_liner.name = "Liner"
		add_child(_liner)
	else:



		var hv: = PackedVector3Array()
		var hn: = PackedVector3Array()
		var hc: = PackedColorArray()


		TunnelNet.push_box(hv, hn, hc, Vector3(0.0, FRAME_H - 0.045, 0.0), Vector3(HATCH, 0.02, HATCH), 
			Color(0.02, 0.018, 0.015), TrenchNet.KIND_BARE)
		_hole = _mesh(hv, hn, hc, TunnelNet.hole_material(), 1)
		_hole.name = "Hole"
		add_child(_hole)









	var bv: = PackedVector3Array()
	var bn: = PackedVector3Array()
	var bc: = PackedColorArray()
	var top: = -0.02
	var bot: = trunk_bottom() - deck_y()
	var th: = top - bot
	var tw: = HATCH + 0.4
	var ec2: = TunnelNet.COL_EARTH
	TunnelNet.push_box(bv, bn, bc, Vector3(0.0, bot + th * 0.5, 0.0), Vector3(tw, th, tw), 
		ec2, TrenchNet.KIND_EARTH)
	var tc: = TunnelNet.COL_TIMBER
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:



			TunnelNet.push_box(bv, bn, bc, Vector3(sx * tw * 0.5, bot + th * 0.5 - 0.04, sz * tw * 0.5), 
				Vector3(0.13, th + 0.04, 0.13), tc * 0.92, TrenchNet.KIND_TIMBER)

	for s: Array in [[Vector3(0.0, 0.0, - tw * 0.5 - 0.03), Vector3(tw - 0.13, 0.16, 0.06)], 
			[Vector3(0.0, 0.0, tw * 0.5 + 0.03), Vector3(tw - 0.13, 0.16, 0.06)], 
			[Vector3( - tw * 0.5 - 0.03, 0.0, 0.0), Vector3(0.06, 0.16, tw - 0.13)], 
			[Vector3(tw * 0.5 + 0.03, 0.0, 0.0), Vector3(0.06, 0.16, tw - 0.13)]]:
		TunnelNet.push_box(bv, bn, bc, Vector3(s[0].x, bot + 0.1, s[0].z), s[1], tc * 0.85, 
			TrenchNet.KIND_TIMBER)
	for s: Array in [[Vector3(0.0, 0.0, - h - fr * 0.5), Vector3(HATCH + fr * 2.0, 0.07, fr)], 
			[Vector3(0.0, 0.0, h + fr * 0.5), Vector3(HATCH + fr * 2.0, 0.07, fr)], 
			[Vector3( - h - fr * 0.5, 0.0, 0.0), Vector3(fr, 0.07, HATCH)], 
			[Vector3(h + fr * 0.5, 0.0, 0.0), Vector3(fr, 0.07, HATCH)]]:
		TunnelNet.push_box(bv, bn, bc, Vector3(s[0].x, top + 0.035, s[0].z), s[1], tc, 
			TrenchNet.KIND_TIMBER)
	_ladder(bv, bn, bc, rz, TunnelNet.FLOOR - deck_y(), bot + 0.02)
	_below = _mesh(bv, bn, bc, mat, TunnelNet.LAYER)
	_below.name = "Below"
	add_child(_below)


	var sv: = PackedVector3Array()
	var sn: = PackedVector3Array()
	var sc: = PackedColorArray()
	var pw: = HATCH / 3.0
	for i in 3:
		TunnelNet.push_box(sv, sn, sc, Vector3( - h + pw * (float(i) + 0.5), top + 0.03, 0.0), 
			Vector3(pw - 0.02, 0.04, HATCH), tc * (0.8 + 0.07 * float(i % 2)), TrenchNet.KIND_TIMBER)
	_cap_shut = _mesh(sv, sn, sc, mat, TunnelNet.LAYER)
	_cap_shut.name = "CapShut"
	add_child(_cap_shut)
	var ov: = PackedVector3Array()
	var on: = PackedVector3Array()
	var oc: = PackedColorArray()
	TunnelNet.push_box(ov, on, oc, Vector3(0.0, top + 0.012, 0.0), Vector3(HATCH, 0.02, HATCH), 
		Color(1.0, 1.0, 1.0), TrenchNet.KIND_BARE)
	_cap_open = _mesh(ov, on, oc, HatchHole.day_material(), TunnelNet.LAYER)
	_cap_open.name = "CapOpen"
	add_child(_cap_open)




func trunk_bottom() -> float:
	return maxf(deck_y() - TRUNK, TunnelNet.FLOOR + 0.55)







func _build_lid(fh: float, h: float, fr: float, col: Color) -> void :
	_lid_pivot = Node3D.new()
	_lid_pivot.name = "LidHinge"
	_lid_pivot.position = Vector3(0.0, fh + 0.02, h + fr * 0.5)
	add_child(_lid_pivot)
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var cl: = PackedColorArray()
	var w: = HATCH + fr * 2.0 - 0.02
	var l: = HATCH + fr + 0.02
	var planks: = 3
	var pw: = w / float(planks)
	for i in planks:
		var x: = - w * 0.5 + pw * (float(i) + 0.5)
		var shade: = 0.9 + 0.06 * float(i % 2)
		TunnelNet.push_box(v, n, cl, Vector3(x, 0.025, - l * 0.5), Vector3(pw - 0.02, 0.05, l), 
			col * shade, TrenchNet.KIND_TIMBER)


	for z in [ - l * 0.2, - l * 0.8]:
		TunnelNet.push_box(v, n, cl, Vector3(0.0, -0.02, z), Vector3(w - 0.1, 0.04, 0.09), 
			col * 0.8, TrenchNet.KIND_TIMBER)
	TunnelNet.push_box(v, n, cl, Vector3(0.0, 0.07, - l + 0.12), Vector3(0.22, 0.04, 0.05), 
		Color(0.2, 0.18, 0.14), TrenchNet.KIND_TIMBER)
	var lid: = _mesh(v, n, cl, net.material_above() if net != null else null, 1)
	lid.name = "Lid"
	lid.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	_lid_pivot.add_child(lid)
	_lid_a = 0.0
	set_process(true)





func _lid_wanted() -> bool:
	for m in _on_ladder:
		if m != null and is_instance_valid(m) and m.traversing_ladder():
			return true
	if game == null:
		return false
	var c: = global_position
	if _hoist_here():
		return true
	for s in game.near(c, LID_NEAR + 1.0):
		if s == null or not is_instance_valid(s) or s.dead:
			continue
		var p: Vector3 = s.global_position
		var flat: = Vector2(p.x - c.x, p.z - c.z).length()
		if flat > LID_NEAR:
			continue
		if p.y > TunnelNet.FLOOR + 1.0 and p.y < c.y + 0.7:
			return true
		if p.y >= c.y - 0.5 and (s.is_moving() or s.traversing_ladder()):
			return true
	return false



func _hoist_here() -> bool:
	if game == null or game.get("porter_kits") == null:
		return false
	var c: = global_position
	for kit in game.porter_kits:
		if is_instance_valid(kit) and kit.hoist_crates > 0 and kit.hoist_at != Vector3.INF\
		and Vector2(kit.hoist_at.x - c.x, kit.hoist_at.z - c.z).length() < 1.5:
			return true
	return false






var _lid_under: = false
var _lid_company: = false


func _lid_scan() -> void :
	_lid_mover = null
	_lid_under = _hoist_here()
	_lid_company = _lid_under
	if game == null:
		return
	var c: = global_position
	var rung: = rung_point()
	for s in game.near(c, LID_KEEP_R + 1.0):
		if s == null or not is_instance_valid(s) or s.dead:
			continue
		var p: Vector3 = s.global_position
		var flat: = Vector2(p.x - c.x, p.z - c.z).length()
		if flat > LID_KEEP_R:
			continue
		if not s.downed and (int(s.team) == team or flat < 2.5):
			_lid_company = true
		if not HatchClimb.is_on(s):
			continue
		var at: Vector3 = s.ladder_line.get("at", Vector3.INF)
		if Vector2(at.x - rung.x, at.z - rung.z).length() > 0.6:
			continue


		if s.ladder != Soldier.Ladder.WAIT and p.y < c.y - 0.12 and p.y > c.y - 1.72 and flat < 1.3\
		and (HatchClimb.flags_of(s.ladder_line) & HatchClimb.F_SHUT) == 0:
			_lid_under = true
		if _lid_mover == null and HatchClimb.lid_of(s) >= 0.0:
			_lid_mover = s
			if int(s.team) != team and _lid_a < 0.3:
				lid_forced = true
			elif int(s.team) == team:
				lid_forced = false


func _process(delta: float) -> void :
	if _lid_pivot == null:
		return
	if not HatchClimb.on:
		_process_old(delta)
		return
	_lid_ask -= delta
	if _lid_ask <= 0.0:
		_lid_ask = 0.1
		_lid_scan()
	var a: = _lid_a
	var by_hand: = false
	if _lid_mover != null and is_instance_valid(_lid_mover) and not _lid_mover.dead:
		var want: float = HatchClimb.lid_of(_lid_mover)
		if want >= 0.0:
			a = want
			by_hand = true
			_lid_vel = 0.0
			_lid_alone = 0.0
	if not by_hand:





		var rest: = LID_OPEN if a > PI * 0.5 else 0.0
		if _lid_under:
			rest = LID_OPEN
			_lid_alone = 0.0
		elif a > PI * 0.5 and not lid_forced:
			_lid_alone = 0.0 if _lid_company else _lid_alone + delta
			if _lid_alone > LID_AUTO_SHUT:
				rest = 0.0
		if a != rest:
			var dir: = 1.0 if rest > a else -1.0
			_lid_vel += dir * LID_FALL * delta
			a += _lid_vel * delta
			if (dir > 0.0 and a >= rest) or (dir < 0.0 and a <= rest):
				a = rest
				_lid_vel = 0.0
	_set_lid(a)





func blast_kick(k: float) -> void :
	if k <= 0.02 or game == null:
		return
	var mouth: = global_position + Vector3.UP * 0.25
	var open_k: = clampf(_lid_a / (PI * 0.5), 0.0, 1.0) if HatchClimb.on else 1.0
	if HatchClimb.on and _lid_a < 0.5 and _lid_mover == null:

		_lid_vel = maxf(_lid_vel, 4.5 * k)
		_lid_a = maxf(_lid_a, 0.02)
		open_k = 0.35
	var amount: = k * (0.35 + 0.65 * open_k)
	if game.has_method("spawn_dust"):
		var tint: Color = game.ground_dust_tint() if game.has_method("ground_dust_tint") else Color(0.66, 0.58, 0.46, 0.0)
		game.spawn_dust(mouth, Vector3.ZERO, int(round(3.0 + 7.0 * amount)), 0.9 + 0.7 * amount, 1.7, 
			Color(0.36, 0.33, 0.3, 0.0).lerp(tint, 0.35))
		game.spawn_dust(mouth + Vector3.UP * 0.5, Vector3.ZERO, int(round(2.0 + 4.0 * amount)), 0.7 + 0.5 * amount, 2.3, 
			Color(0.3, 0.29, 0.28, 0.0))
	if amount > 0.45 and game.get("_explosions") != null and game._explosions != null:
		game._explosions.dust_cloud(mouth + Vector3.UP * 0.3, 1.1 + 1.1 * amount)




func _set_lid(a: float) -> void :
	if a == _lid_a:
		return
	var was: = _lid_a
	_lid_a = a
	_lid_pivot.rotation = Vector3(a, 0.0, 0.0)
	var landed_open: = a >= LID_OPEN and was < LID_OPEN
	var landed_shut: = a <= 0.0 and was > 0.0
	if landed_open:
		lid_opens += 1
	elif landed_shut:
		lid_shuts += 1
	if game != null and not cellar:
		if game.get("audio") != null:
			if landed_open or landed_shut:
				game.audio.play("crate", global_position, 0.7 if landed_open else 0.55, -8.0)
			elif was <= 0.0 and a > 0.0:
				game.audio.play("crate", global_position, 1.35, -17.0)

	if was <= 0.0 and a > 0.0:
		_heard_below()
		if landed_open and game.has_method("spawn_dust"):
			var at: = global_position + _toward * - (HATCH * 0.5 + FRAME_W * 0.5 + 0.9)
			game.spawn_dust(at + Vector3.UP * 0.08, - _toward, 5, 0.8)
		elif landed_shut and game.has_method("spawn_dust"):
			game.spawn_dust(global_position + _toward * (HATCH * 0.5) + Vector3.UP * 0.1, _toward, 3, 0.5)
	_lid_look()











const LID_HEAR: = 14.0
var lid_alerts: = 0


func _heard_below() -> void :
	if game == null or Net.puppet() or _lid_mover == null or not is_instance_valid(_lid_mover):
		return
	var opener = _lid_mover
	if opener.below or opener.global_position.y < deck_y() - 0.5:
		return
	var foot: = ladder_foot()
	var at: = foot + Vector3.UP * 1.3
	for s in game.near(foot, LID_HEAR + 1.0):
		if s == null or not is_instance_valid(s) or s.dead or s.downed or not s.below\
		or int(s.team) == int(opener.team) or s.brain == null:
			continue
		if Vector2(s.global_position.x - foot.x, s.global_position.z - foot.z).length() > LID_HEAR:
			continue
		s.brain.hear(null, at, 1.0)
		lid_alerts += 1




func _lid_look() -> void :
	var open_k: = clampf(_lid_a / (PI * 0.5), 0.0, 1.0) if HatchClimb.on else 1.0
	open_k = open_k * open_k * (3.0 - 2.0 * open_k)
	if _light != null:
		_light.light_energy = DAYLIGHT_ENERGY * (0.05 + 0.95 * open_k)
	if _cap_shut != null:
		_cap_shut.visible = known and open_k < 0.5
	if _cap_open != null:
		_cap_open.visible = known and open_k >= 0.5




func _process_old(delta: float) -> void :
	var now: = _clock()

	_lid_ask -= delta
	if _lid_ask <= 0.0:
		_lid_ask = 0.1
		if _lid_wanted():
			_lid_since = now
	var want: bool = now - _lid_since < LID_HOLD
	if want != _lid_want:
		_lid_want = want
		_lid_sound_open = want
	var target: = LID_OPEN if want else 0.0
	var rate: = LID_OPEN_RATE if want else LID_CLOSE_RATE
	var a: = lerpf(_lid_a, target, 1.0 - exp( - rate * delta))
	if absf(a - target) < 0.002:
		a = target
	if a != _lid_a:
		var was: = _lid_a
		_lid_a = a
		_lid_pivot.rotation = Vector3(a, 0.0, 0.0)


		if a == target and was != target and game != null and game.get("audio") != null\
		and not cellar:
			game.audio.play("crate", global_position, 0.7 if want else 0.55, -9.0)







static func _ladder(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		rz: float, y0: float, y1: float, dark: = false) -> void :
	var col: = TunnelNet.COL_TIMBER * 1.05
	var kind: float = 1.0 if dark else TrenchNet.KIND_TIMBER
	if y1 - y0 > 0.1:
		var parts: int = 6 if dark else 1
		for k in parts:
			var ya: = lerpf(y0, y1, float(k) / float(parts))
			var yb: = lerpf(y0, y1, float(k + 1) / float(parts))
			var sc: = col * (_shade_at((ya + yb) * 0.5) if dark else 1.0)
			for sx: float in [-0.24, 0.24]:
				TunnelNet.push_box(v, n, cl, Vector3(sx, (ya + yb) * 0.5, rz), Vector3(0.07, yb - ya, 0.07), 
					sc, kind)
	var y: = -0.2 - ceilf((-0.2 - y1) / 0.3) * 0.3
	while y > y0 + 0.05:
		if y < y1 - 0.02:
			TunnelNet.push_box(v, n, cl, Vector3(0.0, y, rz + 0.03), Vector3(0.48, 0.05, 0.05), 
				col * 0.95 * (_shade_at(y) if dark else 1.0), kind)
		y -= 0.3


static func _mesh(v: PackedVector3Array, n: PackedVector3Array, cl: PackedColorArray, 
		mat: Material, layer: int) -> MeshInstance3D:
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = v
	arr[Mesh.ARRAY_NORMAL] = n
	arr[Mesh.ARRAY_COLOR] = cl
	var am: = ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi: = MeshInstance3D.new()
	mi.mesh = am
	mi.material_override = mat
	mi.layers = layer
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
