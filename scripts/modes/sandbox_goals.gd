class_name SandboxGoals
extends RefCounted




































enum Kind{ATTACK, HOLD, ROUTE}
const WORD: = ["ATTACK", "HOLD", "WAYPOINTS"]

const MAX_POINTS: = 24

static var hold_default: = not UserArgs.args.has("--oldsandboxhold")


static func _row(cfg: MatchConfig, t: int) -> Dictionary:
	while cfg.sandbox_goals.size() <= t:
		cfg.sandbox_goals.append({"kind": fallback(cfg, cfg.sandbox_goals.size()), "route": []})
	if not (cfg.sandbox_goals[t] is Dictionary):
		cfg.sandbox_goals[t] = {"kind": fallback(cfg, t), "route": []}
	return cfg.sandbox_goals[t]




static func fallback(cfg: MatchConfig, t: int) -> int:
	if hold_default and cfg != null and bool(cfg.sandbox_hold_mine) and t >= 0\
	and t < cfg.sandbox_hold_sides.size() and bool(cfg.sandbox_hold_sides[t]):
		return Kind.HOLD
	return Kind.ATTACK


static func kind(cfg: MatchConfig, t: int) -> int:
	if cfg == null or t < 0:
		return Kind.ATTACK
	if t >= cfg.sandbox_goals.size() or not (cfg.sandbox_goals[t] is Dictionary):
		return fallback(cfg, t)
	return clampi(int((cfg.sandbox_goals[t] as Dictionary).get("kind", fallback(cfg, t))), 0, Kind.size() - 1)


static func set_kind(cfg: MatchConfig, t: int, k: int) -> void :
	_row(cfg, t)["kind"] = clampi(k, 0, Kind.size() - 1)



static func route(cfg: MatchConfig, t: int) -> Array:
	var out: Array = []
	if cfg == null or t < 0 or t >= cfg.sandbox_goals.size() or not (cfg.sandbox_goals[t] is Dictionary):
		return out
	for p in (cfg.sandbox_goals[t] as Dictionary).get("route", []):
		if p is Array and (p as Array).size() >= 2:
			out.append(Vector3(float(p[0]), 0.0, float(p[1])))
	return out


static func add_point(cfg: MatchConfig, t: int, p: Vector3) -> bool:
	var r: Array = _row(cfg, t)["route"]
	if r.size() >= MAX_POINTS:
		return false
	r.append([snappedf(p.x, 0.1), snappedf(p.z, 0.1)])
	return true


static func pop_point(cfg: MatchConfig, t: int) -> bool:
	var r: Array = _row(cfg, t)["route"]
	if r.is_empty():
		return false
	r.pop_back()
	return true


static func clear_route(cfg: MatchConfig, t: int) -> void :
	_row(cfg, t)["route"] = []



static func holds(cfg: MatchConfig, t: int) -> bool:
	var k: = kind(cfg, t)
	return k == Kind.HOLD



static func routed(cfg: MatchConfig, t: int) -> bool:
	return kind(cfg, t) == Kind.ROUTE and not route(cfg, t).is_empty()



static func held_teams(cfg: MatchConfig) -> Array:
	var out: Array = []
	for t in cfg.teams:
		if holds(cfg, t):
			out.append(t)
	return out





static func mark_mine(c: MatchConfig) -> void :
	if hold_default and c != null and c.mode == MatchConfig.Mode.SANDBOX:
		c.sandbox_hold_mine = true








static func person_default(game) -> void :
	if not hold_default or game == null or game.cfg == null or not bool(game.cfg.sandbox_hold_mine):
		return
	var cfg: MatchConfig = game.cfg
	var sides: Array = []
	for t in cfg.teams:
		sides.append(bool(game.human_team(t)))
	cfg.sandbox_hold_sides = sides





static func hold_start(game: Game) -> void :
	var cfg: MatchConfig = game.cfg
	for sq in game.squads:
		if not is_instance_valid(sq) or not holds(cfg, sq.team):
			continue
		hold_squad(sq)
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and holds(cfg, v.team) and v.heli == null:
			v.stop()








static func hold_squad(sq) -> void :
	if sq == null or not is_instance_valid(sq):
		return
	var live: Array = sq.alive()
	if live.is_empty():
		return
	var c: = Vector3.ZERO
	var riding: = false
	for m in live:
		c += m.body.global_position
		riding = riding or m.body.carrier != null
	c /= float(live.size())
	var at: = Vector3(c.x, 0.0, c.z)
	sq.objective = at
	if not hold_default or riding:
		return
	if sq.field_order != null and is_instance_valid(sq.field_order):
		sq.field_order.let_squad_go()
	sq.waypoints.clear()
	sq.cmd = Squad.Cmd.HOLD
	sq.cmd_at = at
	sq.force_rescue = false
	for m in sq.members:
		if m != null and is_instance_valid(m):
			m.clear_order()



static func holds_hull(cfg: MatchConfig, v) -> bool:
	return v != null and is_instance_valid(v) and holds(cfg, int(v.team))



static func words(cfg: MatchConfig, t: int) -> String:
	var k: = kind(cfg, t)
	if k == Kind.ROUTE:
		var n: = route(cfg, t).size()
		return "%d WAYPOINT%s" % [n, "" if n == 1 else "S"] if n > 0 else "NO WAYPOINTS"
	return String(WORD[k])
