class_name DigParty
extends RefCounted








































const SIZE: = 4


const STUCK_S: = 9.0
const BENCH_S: = 30.0



const HATCH_ORDER: = 2.5
const DECK_CALL: = 26.0

const CLAIM_S: = 2.5


const HAND_REACH: = 8.5
const HAND_NEAR: = 12.0

const DONE_HOLD: = 3.5
const STATUS_EVERY: = 0.25

const NOT_DRAFTED: = [SoldierClass.Kind.PORTER, SoldierClass.Kind.MEDEVAC, SoldierClass.Kind.CREW]

static var on: bool = not UserArgs.args.has("--olddigparty")

var game: Node = null
var tn: TunnelNet = null
var trench: TrenchNet = null



var seats: = {}

var excused: = {}

var benched: = {}


var _side: = {}

var _held: = {}
var _dt: = 0.5

var drafted: = 0
var given_up: = 0


var _tally: = {}
var _status: = {}
var _status_at: = {}


func setup(g: Node, net: TunnelNet, tr: TrenchNet) -> void :
	game = g
	tn = net
	trench = tr


func reset() -> void :
	seats.clear()
	excused.clear()
	benched.clear()
	_side.clear()
	_held.clear()
	_tally.clear()
	_status.clear()
	_status_at.clear()





static func is_job(tr: TrenchNet, c: Vector2i) -> bool:
	if c.x >= TunnelNet.KEY_X:
		return true
	if not tr.works.has(c):
		return false
	var meta: Dictionary = tr.works[c].get("meta", {})
	return bool(meta.get("from_below", false))





func order_point(c: Vector2i) -> Vector3:
	if c.x < TunnelNet.KEY_X:
		return tn.exit_dig_stand(c, 0)
	return tn.dig_stand(c, 0)



func _stand_cells(c: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if c.x < TunnelNet.KEY_X or TunnelNet.is_fixture(c):
		var own: Vector2i = c if c.x < TunnelNet.KEY_X else TunnelNet.cell_of_key(c)
		if tn.cells.has(own):
			out.append(own)
		return out
	var cell: = TunnelNet.cell_of_key(c)
	for d: Vector2i in TrenchNet.DIRS:
		if tn.cells.has(cell + d):
			out.append(cell + d)
	return out




func survey(only: = -1) -> Dictionary:
	var out: = {}
	if tn == null or trench == null:
		return out
	for c: Vector2i in trench.works:
		if not is_job(trench, c):
			continue
		var wk: Dictionary = trench.works[c]
		var team: = int(wk.get("team", 0))
		if only >= 0 and team != only:
			continue
		if wk.has("owed"):
			continue
		var sd = out.get(team)
		if sd == null:
			sd = {"jobs": [] as Array[Vector2i], "open": [] as Array[Vector2i], "comp": {}, "label_of": {}}
			out[team] = sd
		(sd.jobs as Array[Vector2i]).append(c)
		if c.x >= TunnelNet.KEY_X and not tn.diggable(c):
			continue
		(sd.open as Array[Vector2i]).append(c)
	for team in out:
		_label(out[team])
	return out


func _label(sd: Dictionary) -> void :
	var comp: Dictionary = sd.comp
	var label_of: Dictionary = sd.label_of
	var next: = 0
	for c: Vector2i in (sd.open as Array[Vector2i]):
		var stands: = _stand_cells(c)
		var lab: = -1
		for sc in stands:
			if comp.has(sc):
				lab = int(comp[sc])
				break
		if lab < 0 and not stands.is_empty():
			lab = next
			next += 1
			var queue: Array[Vector2i] = [stands[0]]
			comp[stands[0]] = lab
			var qi: = 0
			while qi < queue.size():
				var q: = queue[qi]
				qi += 1
				for d: Vector2i in TrenchNet.DIRS:
					var n: = q + d
					if tn.cells.has(n) and not comp.has(n):
						comp[n] = lab
						queue.append(n)
		label_of[c] = lab





func _players(s: Soldier) -> bool:
	if game == null or not game.has_method("human_team") or not game.human_team(s.team):
		return false
	var sq = s.brain.squad if s.brain != null else null
	return sq == null or not is_instance_valid(sq) or bool(sq.player)



func holds(s: Soldier) -> bool:
	return seats.has(s)




func may(s: Soldier, c: Vector2i) -> bool:
	if seats.has(s):
		return true
	if _players(s):
		return false
	var sd = _side.get(int(s.team))
	if sd == null:
		return false
	var lab: = int((sd.label_of as Dictionary).get(c, -1))
	return int(_held.get(_hk(int(s.team), lab), 0)) < SIZE



func take(s: Soldier, c: Vector2i) -> void :
	if seats.has(s):
		return
	var sd = _side.get(int(s.team))
	var lab: = int((sd.label_of as Dictionary).get(c, -1)) if sd != null else -1
	seats[s] = {"auto": false, "claimed": true, "at": Vector3.INF, "net": lab, "stuck": 0.0, 
		"last": s.global_position, "idle": 0.0}
	_bump(int(s.team), lab, 1)


static func _hk(team: int, lab: int) -> int:
	return team * 4096 + lab + 1


func _bump(team: int, lab: int, by: int) -> void :
	var k: = _hk(team, lab)
	_held[k] = int(_held.get(k, 0)) + by


func _now() -> float:
	return float(SimClock.ms()) * 0.001



func _net_of(s: Soldier, sd: Dictionary) -> int:
	if s.below:
		return int((sd.comp as Dictionary).get(tn.cell_of(s.global_position), -1))
	var br = s.brain
	if br == null or not br.build_ordered or not (br.order_at as Vector3).is_finite():
		return -1
	return int(_job_reach(sd, br.order_at)[0])





func muster(dt: float) -> void :
	_side.clear()
	_held.clear()
	_dt = dt

	if not on or tn == null or trench == null or (tn.entrances.is_empty() and tn.cells.is_empty()):
		if not seats.is_empty():
			_stand_down()
		return
	_side = survey()
	if _side.is_empty():
		if not seats.is_empty():
			_stand_down()
		return
	var now: = _now()
	for s in excused.keys():
		if not is_instance_valid(s) or s.dead or s.brain == null or not is_instance_valid(s.brain)\
		or (s.brain.order_at as Vector3) != (excused[s] as Vector3):
			excused.erase(s)
	for s in benched.keys():
		if not is_instance_valid(s) or now >= float(benched[s]):
			benched.erase(s)
	_keep(dt)
	_seat_ordered()
	_draft()
	_point()




func _stand_down() -> void :
	for s in seats.keys():
		if is_instance_valid(s) and bool(seats[s].auto):
			_let_go(s)
	seats.clear()
	excused.clear()


func _let_go(s: Soldier) -> void :
	var br = s.brain
	if br == null or not is_instance_valid(br):
		return
	if br.build_ordered and (br.order_at as Vector3) == (seats[s].at as Vector3):
		br.build_ordered = false


func _keep(dt: float) -> void :
	for s in seats.keys():
		if not is_instance_valid(s):
			seats.erase(s)
			continue
		var seat: Dictionary = seats[s]
		var br = s.brain
		var sd = _side.get(int(s.team))
		if s.dead or s.downed or br == null or not is_instance_valid(br) or sd == null\
		or s.surrendered or s.cuffed:
			if sd == null and bool(seat.auto) and br != null and is_instance_valid(br):
				_let_go(s)
			seats.erase(s)
			continue
		var on_job: bool = br.dig_cell != SoldierBrain.NO_CELL and trench.works.has(br.dig_cell)\
		and is_job(trench, br.dig_cell)
		var o: Vector3 = br.order_at
		if bool(seat.get("claimed", false)):

			seat.idle = 0.0 if on_job or (br.build_ordered and TunnelNet.under_deck(o))\
			else float(seat.idle) + dt
			if float(seat.idle) > CLAIM_S:
				seats.erase(s)
				continue
		elif bool(seat.auto):


			if o != (seat.at as Vector3):
				if br.build_ordered and o.is_finite() and TunnelNet.under_deck(o):
					seat.at = o
				else:
					if o.is_finite():
						excused[s] = o
					given_up += 1
					seats.erase(s)
					continue
		else:

			if not br.build_ordered or not o.is_finite():
				seats.erase(s)
				continue
		var lab: = _net_of(s, sd)
		seat.net = lab
		_bump(int(s.team), lab, 1)




func _seat_ordered() -> void :
	for team in _side:
		var sd: Dictionary = _side[team]
		var asks: Array = []
		for s: Soldier in game.soldiers:
			if int(s.team) != int(team) or s.dead or s.downed or seats.has(s):
				continue
			var br = s.brain
			if br == null or not is_instance_valid(br) or not br.build_ordered or br.net_stub:
				continue
			var o: Vector3 = br.order_at
			if not o.is_finite():
				continue
			var d: = _job_reach(sd, o)
			if d[0] < 0:
				continue
			asks.append([float(d[1]), s, int(d[0])])
		if asks.is_empty():
			continue
		asks.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		for a: Array in asks:
			var s: Soldier = a[1]
			var lab: = int(a[2])
			if int(_held.get(_hk(int(team), lab), 0)) >= SIZE and not _unseat_drafted(int(team), lab):
				continue
			seats[s] = {"auto": false, "at": s.brain.order_at, "net": lab, "stuck": 0.0, 
				"last": s.global_position, "idle": 0.0}
			_bump(int(team), lab, 1)








func _job_reach(sd: Dictionary, o: Vector3) -> Array:
	var best: = -1
	var below: = TunnelNet.under_deck(o)
	var at_hatch: = false
	if not below:
		for e: TunnelEntrance in tn.entrances:
			if is_instance_valid(e) and e.surface_point().distance_to(o) < HATCH_ORDER:
				at_hatch = true
				break
	var bd: = SoldierBrain.BUILD_FOLLOW if at_hatch else SoldierBrain.BUILD_ORDER_RADIUS + SoldierBrain.ORDER_SLACK
	var found: = false
	for c: Vector2i in (sd.open as Array[Vector2i]):
		var p: = order_point(c)
		var flat: = Vector2(p.x - o.x, p.z - o.z).length()
		if flat >= bd:
			continue
		if not below and not at_hatch and (c.x >= TunnelNet.KEY_X or flat > 0.6):
			continue
		bd = flat
		best = int((sd.label_of as Dictionary).get(c, -1))
		found = true
	return [best, bd] if found else [-1, 0.0]



func _unseat_drafted(team: int, lab: int) -> bool:
	var worst: Soldier = null
	var wd: = -1.0
	var sd: Dictionary = _side[team]
	for s in seats:
		if not is_instance_valid(s) or int(s.team) != team:
			continue
		var seat: Dictionary = seats[s]
		if not bool(seat.auto) or int(seat.net) != lab:
			continue
		var d: = _nearest_open(sd, lab, s.global_position, {})[1] as float
		if d > wd:
			wd = d
			worst = s
	if worst == null:
		return false
	_let_go(worst)
	seats.erase(worst)
	_bump(team, lab, -1)
	return true




func _nearest_open(sd: Dictionary, lab: int, at: Vector3, extra: Dictionary, room: = false) -> Array:
	var best: = TrenchNet.NONE
	var bd: = INF
	for c: Vector2i in (sd.open as Array[Vector2i]):
		if int((sd.label_of as Dictionary).get(c, -1)) != lab:
			continue
		if room:
			var crew: Array = trench.works[c].crew
			if crew.size() + int(extra.get(c, 0)) >= trench._crew_cap(c):
				continue
		var d: = order_point(c).distance_to(at)
		if d < bd:
			bd = d
			best = c
	return [best, bd]



func _draft() -> void :
	var now: = _now()
	for team in _side:
		if not game.has_method("human_team") or not game.human_team(int(team)):
			continue
		var sd: Dictionary = _side[team]
		var labs: = {}
		for c: Vector2i in (sd.open as Array[Vector2i]):
			labs[int((sd.label_of as Dictionary).get(c, -1))] = true
		for lab in labs:
			var free: = SIZE - int(_held.get(_hk(int(team), int(lab)), 0))
			if int(lab) < 0 or free <= 0:
				continue



			var heads: Array[Vector3] = []
			for e: TunnelEntrance in tn.entrances:
				if is_instance_valid(e) and e.built and int((sd.comp as Dictionary).get(e.cell, -1)) == int(lab):
					heads.append(e.surface_point())
			var cands: Array = []
			for s: Soldier in game.soldiers:
				if int(s.team) != int(team) or s.dead or s.downed or seats.has(s)\
				or excused.has(s) or benched.has(s) or s.surrendered or s.cuffed:
					continue
				var rank: = 0.0
				if s.below:
					if int((sd.comp as Dictionary).get(tn.cell_of(s.global_position), -1)) != int(lab):
						continue
					rank = float(_nearest_open(sd, int(lab), s.global_position, {})[1])
				else:
					if heads.is_empty() or s.traversing_ladder():
						continue
					var hd: = INF
					for h in heads:
						hd = minf(hd, Vector2(h.x - s.global_position.x, h.z - s.global_position.z).length())
					if hd > DECK_CALL:
						continue
					rank = 100000.0 + hd
				var br = s.brain
				if br == null or not is_instance_valid(br) or br.build_ordered or not _players(s)\
				or NOT_DRAFTED.has(int(s.cls.kind)) or not br.can_dig():
					continue




				if br.defending() or br.holds_a_house() or ( not s.below and br.order_garrison) or br._obeying()\
				or ( not s.below and br.order_posted):
					continue
				cands.append([rank, s])
			if cands.is_empty():
				continue
			cands.sort_custom( func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
			var took: = 0
			for a: Array in cands:
				if took >= free:
					break
				var s: Soldier = a[1]
				seats[s] = {"auto": true, "at": s.brain.order_at, "net": int(lab), "stuck": 0.0, 
					"last": s.global_position, "idle": 0.0, "since": now}
				_bump(int(team), int(lab), 1)
				took += 1
				drafted += 1
			if took > 0 and PlayLog.on and int(team) == int(game.get("player_team")):
				PlayLog.note("CREW", "%d of the nearest below detailed to dig the tunnel" % took)




func _point() -> void :
	var extra: = {}
	for s in seats.keys():
		if not is_instance_valid(s):
			continue
		var seat: Dictionary = seats[s]
		var br = s.brain
		if bool(seat.get("claimed", false)) or not _players(s):
			continue
		if br.dig_cell != SoldierBrain.NO_CELL:
			seat.stuck = 0.0
			seat.last = s.global_position
			continue
		var sd = _side.get(int(s.team))
		if sd == null or int(seat.net) < 0:
			continue
		var pick: Array = _nearest_open(sd, int(seat.net), s.global_position, extra, true)
		var c: Vector2i = pick[0]
		if c == TrenchNet.NONE:
			continue
		extra[c] = int(extra.get(c, 0)) + 1
		var p: = order_point(c)
		var here: Vector3 = s.global_position
		var near: bool = float(pick[1]) < TunnelNet.DIG_CALL

		if near and here.distance_to(seat.last as Vector3) < 0.4:
			seat.stuck = float(seat.stuck) + _dt
			if float(seat.stuck) > STUCK_S or br.refuses_dig(c):
				_let_go(s)
				benched[s] = _now() + BENCH_S
				given_up += 1
				seats.erase(s)
				continue
		else:
			seat.stuck = 0.0
		seat.last = here
		var o: Vector3 = br.order_at
		if br.build_ordered and o.is_finite():
			if Vector2(o.x - p.x, o.z - p.z).length() < 0.6 and TunnelNet.under_deck(o):
				continue
			if near and br.dig_in_range(trench.centre_of(c)):
				continue
			if not bool(seat.auto) and not near:
				continue
		elif not bool(seat.auto):
			continue
		if br.squad != null and is_instance_valid(br.squad) and br.squad.formed:
			br.squad.send_alone(br)
		br.order_build_at(p)
		seat.at = br.order_at







func status(team: int) -> Dictionary:
	var now: = _now()
	if _status_at.has(team) and now - float(_status_at[team]) < STATUS_EVERY:
		return _status[team]
	_status_at[team] = now
	var out: = {}
	var sv: Dictionary = survey(team) if on and tn != null else {}
	var sd = sv.get(team)
	var tally = _tally.get(team)
	if tally == null:
		tally = {"seen": {}, "total": 0, "dug": 0, "done_at": -1.0}
		_tally[team] = tally
	var seen: Dictionary = tally.seen
	var jobs: Array[Vector2i] = (sd.jobs as Array[Vector2i]) if sd != null else ([] as Array[Vector2i])
	var live: = {}
	for c in jobs:
		live[c] = true
		if not seen.has(c):
			seen[c] = true
			tally.total = int(tally.total) + 1
			tally.done_at = -1.0


	for c in seen.keys():
		if live.has(c):
			continue
		seen.erase(c)
		if _was_dug(c):
			tally.dug = int(tally.dug) + 1
		else:
			tally.total = maxi(int(tally.total) - 1, 0)
	var left: = jobs.size()
	if left == 0:
		if int(tally.total) <= 0:
			_status[team] = out
			return out
		if float(tally.done_at) < 0.0:
			tally.done_at = now
		if now - float(tally.done_at) > DONE_HOLD:
			tally.total = 0
			tally.dug = 0
			tally.done_at = -1.0
			_status[team] = out
			return out
	out = {"left": left, "total": int(tally.total), "dug": int(tally.dug), "done": left == 0, "faces": []}
	if sd != null:
		var faces: Array = out.faces
		var index: = {}
		for c: Vector2i in (sd.open as Array[Vector2i]):
			index[c] = faces.size()
			faces.append({"at": _face_point(c), "hands": 0, "net": int((sd.label_of as Dictionary).get(c, -1)), 
				"key": c, "done": float(trench.works[c].get("done", 0.0))})
		if not faces.is_empty():



			for s: Soldier in game.soldiers:
				if int(s.team) != team or not s.below or s.dead or s.downed or s.dig_at == Vector3.ZERO:
					continue
				var best: = -1
				var bd: = HAND_REACH * HAND_REACH
				for i in faces.size():
					var d: float = (faces[i].at as Vector3).distance_squared_to(s.dig_at)
					if d < bd:
						bd = d
						best = i
				if best >= 0 and (s.digging or (faces[best].at as Vector3).distance_to(s.global_position) < HAND_NEAR):
					faces[best].hands = mini(int(faces[best].hands) + 1, SIZE)
	_status[team] = out
	return out



func _was_dug(c: Vector2i) -> bool:
	if trench.works.has(c):
		return true
	if c.x >= TunnelNet.KEY_X and not TunnelNet.is_fixture(c):
		return tn.cells.has(TunnelNet.cell_of_key(c))
	if TunnelNet.is_fixture(c):
		var f = tn.fixtures.get(TunnelNet.cell_of_key(c))
		return f != null and is_instance_valid(f) and bool(f.built)
	for e: TunnelEntrance in tn.entrances:
		if is_instance_valid(e) and e.cell == c:
			return e.built
	return false



func _face_point(c: Vector2i) -> Vector3:
	var p: Vector3
	if c.x < TunnelNet.KEY_X:
		p = tn.centre_of(c)
	else:
		p = tn.dig_focus(c, 0)
	return Vector3(p.x, TunnelNet.FLOOR + 1.9, p.z)



func summary(team: int) -> String:
	var n: = 0
	var auto: = 0
	var digging: = 0
	for s in seats:
		if not is_instance_valid(s) or int(s.team) != team:
			continue
		n += 1
		if bool(seats[s].auto):
			auto += 1
		if s.digging:
			digging += 1
	return "seats:%d drafted:%d digging:%d excused:%d" % [n, auto, digging, excused.size()]
