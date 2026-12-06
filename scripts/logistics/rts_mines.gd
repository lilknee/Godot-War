class_name RtsMines
extends RefCounted

























static var on: bool = not UserArgs.args.has("--noaimines")

const EVERY: = 15.0
const MOST_STAKED: = 2
const MOST: = 30
const FLAG_NEAR: = 5.0
const FLAG_FAR: = 22.0
const BASE_NEAR: = 28.0
const BASE_FAR: = 58.0

const ARC: = 1.05
const SPREAD: = 6.0
const CLEAR_R: = 40.0
const STALE_S: = 120.0

const BEARINGS: = 7
const HALF_B: = 3
const RINGS: = 3

const TAG: = "aimine"


static var stats: = {}
static var _next: = {}

static var _staked_at: = {}
static var _game_id: = 0


static func _stat(team: int, k: String, n: = 1) -> void :
	var st: Dictionary = stats.get(team, {})
	st[k] = int(st.get(k, 0)) + n
	stats[team] = st



static func lays(team: int) -> bool:
	return on and ExpGeneral.on(team)



static func answer(cmd, team: int, hold: float) -> bool:
	if cmd == null or cmd.game == null or cmd.net == null or not lays(team):
		return false
	var tn = cmd.game.get("trench")
	if tn == null:
		return false
	var gid: int = (cmd.game as Object).get_instance_id()
	if gid != _game_id:
		_game_id = gid
		stats.clear()
		_next.clear()
		_staked_at.clear()
	var now: = float(SimClock.ms()) * 0.001
	var staked: = _tend(cmd, tn, team, now)
	if now < float(_next.get(team, 0.0)):
		return false
	_next[team] = now + EVERY
	if staked >= MOST_STAKED or int((stats.get(team, {}) as Dictionary).get("staked", 0)) >= MOST:
		return false
	var cost: = RtsSettings.cost(CommandLayer.Tool.MINE)
	if cmd.net.balance(team) - cost < hold:
		return false
	var spot: Dictionary = spot_for(cmd, tn, team)
	if spot.is_empty():
		_stat(team, "no_ground")
		return false
	var c: Vector2i = spot.cell
	if not cmd.net.spend(team, cost):
		return false
	if not tn.plan_job(c, TrenchNet.JOB_MINE, team, {TAG: true}):
		cmd.net.credit(team, cost)
		return false
	_staked_at[c] = {"team": team, "t": now}
	_stat(team, "staked")
	print("[mines] %s %s stakes a mine %s at (%d,%d)" % [cmd.war._clock() if cmd.war != null else "", 
		Game.TEAM_NAME[team], String(spot.why), roundi((spot.at as Vector3).x), roundi((spot.at as Vector3).z)])
	return true




static func _tend(cmd, tn, team: int, now: float) -> int:
	var n: = 0
	for c: Vector2i in _staked_at.keys():
		var e: Dictionary = _staked_at[c]
		if int(e.team) != team:
			continue
		if not tn.works.has(c):

			if tn.mines.has(c) and int((tn.mines[c] as Dictionary).get("team", -1)) == team:
				_stat(team, "laid")
			_staked_at.erase(c)
			continue
		var w: Dictionary = tn.works[c]
		if float(w.get("done", 0.0)) <= 0.0 and now - float(e.t) > STALE_S:
			tn.unplan(c)
			cmd.net.credit(team, RtsSettings.cost(CommandLayer.Tool.MINE))
			_staked_at.erase(c)
			_stat(team, "taken_back")
			continue
		n += 1
	return n



static func spot_for(cmd, tn, team: int) -> Dictionary:
	var net: SupplyNet = cmd.net
	var theirs: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team != team and f.team >= 0 and f.built and f.hp > 0.0:
			theirs.append(f.global_position)
	if theirs.is_empty():
		return {}
	var men: Array = []
	var foes: Array = []
	for s in cmd.game.soldiers:
		if not is_instance_valid(s) or s.dead or s.surrendered:
			continue
		if s.team == team:
			if not s.downed and not s.stowed() and s.carrier == null:
				men.append(s.global_position)
		elif s.team >= 0:
			foes.append(s.global_position)
	if men.is_empty():
		return {}
	var mine_cells: Array = []
	for c: Vector2i in tn.mines:
		if int((tn.mines[c] as Dictionary).get("team", -1)) == team:
			mine_cells.append(tn.centre_of(c))
	for c: Vector2i in tn.works:
		var meta: Dictionary = (tn.works[c] as Dictionary).get("meta", {})
		if String(meta.get("job", "")) == TrenchNet.JOB_MINE and int((tn.works[c] as Dictionary).get("team", -1)) == team:
			mine_cells.append(tn.centre_of(c))

	if net.points != null:
		for pt in net.points.points:
			if int(pt.holder) != team:
				continue
			var got: = _ring(tn, team, pt.at, _toward(pt.at, theirs), FLAG_NEAR, FLAG_FAR, men, foes, mine_cells)
			if not got.is_empty():
				got["why"] = "on the way into flag %s" % String(pt.letter)
				return got

	var bases: Array = []
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.built and f.hp > 0.0:
			bases.append(f)
	bases.sort_custom( func(a, b): return _nearest(a.global_position, theirs) < _nearest(b.global_position, theirs))
	for f: Fob in bases:
		var at: Vector3 = f.global_position
		var got: = _ring(tn, team, at, _toward(at, theirs), BASE_NEAR, BASE_FAR, men, foes, mine_cells)
		if not got.is_empty():
			got["why"] = "on the way into its base at (%d,%d)" % [roundi(at.x), roundi(at.z)]
			return got
	return {}




static func _ring(tn, team: int, at: Vector3, dir: Vector3, near: float, far: float, men: Array, foes: Array, 
		mine_cells: Array) -> Dictionary:
	if dir == Vector3.ZERO:
		return {}
	var order: Array = [0]
	for i in range(1, HALF_B + 1):
		order.append(i)
		order.append( - i)
	for ring in RINGS:
		var r: float = lerpf(near, far, float(ring) / float(maxi(RINGS - 1, 1)))
		for i: int in order:
			var a: float = ARC * float(i) / float(HALF_B)
			var p: Vector3 = at + dir.rotated(Vector3.UP, a) * r
			var c: Vector2i = tn.cell_of(p)
			if tn.works.has(c) or tn.mines.has(c) or not tn.can_place_job(c, TrenchNet.JOB_MINE):
				continue
			var w: Vector3 = tn.centre_of(c)
			if _any_within(w, mine_cells, SPREAD) or _any_within(w, foes, CLEAR_R)\
			or not _any_within(w, men, TrenchNet.DIG_CALL):
				continue
			return {"cell": c, "at": w}
	return {}


static func _toward(at: Vector3, theirs: Array) -> Vector3:
	var best: = Vector3.INF
	var bd: = INF
	for p: Vector3 in theirs:
		var d: = Vector2(p.x - at.x, p.z - at.z).length()
		if d < bd:
			bd = d
			best = p
	if best == Vector3.INF or bd < 1.0:
		return Vector3.ZERO
	return Vector3(best.x - at.x, 0.0, best.z - at.z).normalized()


static func _nearest(at: Vector3, pts: Array) -> float:
	var bd: = INF
	for p: Vector3 in pts:
		bd = minf(bd, Vector2(p.x - at.x, p.z - at.z).length())
	return bd


static func _any_within(at: Vector3, pts: Array, r: float) -> bool:
	var r2: = r * r
	for p: Vector3 in pts:
		if Vector2(p.x - at.x, p.z - at.z).length_squared() <= r2:
			return true
	return false



static func summary(team: int) -> String:
	var st: Dictionary = stats.get(team, {})
	if st.is_empty():
		return ""
	return "mines[staked %d laid %d back %d]" % [int(st.get("staked", 0)), int(st.get("laid", 0)), 
		int(st.get("taken_back", 0))]
