class_name HighCommand
extends RefCounted





















































enum Kind{BASE_TAKEN, BASE_HIT, SITE_HIT, LORRY_LOST, LORRY_HIT, AIR_STRIKE, SCUD, 
	BASE_GOING_UP, BASE_UP, BASE_LOST, LAST_BASE, ENEMY_BASE_LOST, ENEMY_BASE_SEEN, POST_NEWS}



enum PostNews{GOING_UP, DUG, UP, HIT, DAMAGED, BLOCK_BLOWN, LOST, TAKING, HELD, TAKEN, RETAKEN, SEEN, TAKING_THEIRS, 
	CAPTURED, CAPTURED_CUT, CAPTURED_LINKED, THEIRS_LOST, CUT, RELINKED, FULL, LOW, EMPTY, BASE_DRY, RUNNER_LOST, 
	NO_RUNNERS, RUNNER_READY, MEDEVACS_READY, GUN_MANNED, OBSERVER, MORTAR, PILOT}

const POST_LINE0: = 174

const POSTS: = preload("res://scripts/logistics/high_command_posts.gd")


enum BaseCode{FORWARD, MAIN}

static var enabled: bool = not UserArgs.args.has("--noalerts")
static var _log: bool = UserArgs.args.has("--alertlog") or UserArgs.args.has("--log")


const POLL_MS: = 250

const TAKEN_AGAIN_MS: = 25000

const HIT_AGAIN_MS: = 45000

const SITE_SIDE_GAP_MS: = 12000

const LORRY_HIT_AGAIN_MS: = 30000

const HP_STEP: = 0.5

const KEEP: = 32

const NEAR_R: = 150.0





static var board: Array = []

static var seq: = 0

static var _game_id: = 0
static var _next_ms: = 0
static var _bases: = {}
static var _sites: = {}
static var _lorries: = {}
static var _bombers: = {}
static var _scuds: = {}
static var _side_site_at: = {}

static var _taken: = {}


static var _warm: = false
static var _going: = {}
static var _seen_by: = {}



static func reset() -> void :
	board.clear()
	seq = 0
	_next_ms = 0
	_bases.clear()
	_sites.clear()
	_lorries.clear()
	_bombers.clear()
	_scuds.clear()
	_side_site_at.clear()
	_taken.clear()
	_warm = false
	_going.clear()
	_seen_by.clear()
	POSTS.reset()



static func raise(kind: int, team: int, at: Vector3, subj: Object = null, code: = 0, secs: = 0.0) -> Dictionary:
	seq += 1
	var e: = {"seq": seq, "kind": kind, "team": team, "at": at, "subj": subj, "sid": -1, "code": code, 
		"secs": secs, "born": SimClock.ms()}
	_post(e)
	return e



static func take(e: Dictionary) -> bool:
	var n: = int(e.get("seq", 0))
	if n <= 0 or _taken.has(n):
		return false
	_taken[n] = SimClock.ms()
	seq = maxi(seq, n)
	_post(e)

	if _taken.size() > KEEP * 2:
		var cut: = SimClock.ms() - 20000
		for k in _taken.keys():
			if int(_taken[k]) < cut:
				_taken.erase(k)
	return true


static func _post(e: Dictionary) -> void :
	board.append(e)
	while board.size() > KEEP:
		board.pop_front()
	if _log:
		var at: Vector3 = e.get("at", Vector3.ZERO)
		var what: = kind_name(int(e.kind))
		if int(e.kind) == Kind.POST_NEWS:
			what += " " + post_news_name(int(e.code))
		print("[alerts] #%d %s for side %d at (%d,%d), code %d, %.1f s" % [int(e.seq), what, 
			int(e.team), roundi(at.x), roundi(at.z), int(e.code), float(e.secs)])


static func kind_name(k: int) -> String:
	return ["BASE_TAKEN", "BASE_HIT", "SITE_HIT", "LORRY_LOST", "LORRY_HIT", "AIR_STRIKE", "SCUD", "BASE_GOING_UP", 
		"BASE_UP", "BASE_LOST", "LAST_BASE", "ENEMY_BASE_LOST", "ENEMY_BASE_SEEN", "POST_NEWS"][clampi(k, 0, Kind.POST_NEWS)]



static func post_news_name(code: int) -> String:
	var keys: Array = PostNews.keys()
	return String(keys[clampi(code, 0, keys.size() - 1)])







static func watch(g: Node, _delta: = 0.0) -> void :
	if not enabled or g == null or not is_instance_valid(g) or Net.puppet():
		return
	if g.get_instance_id() != _game_id:
		reset()
		_game_id = g.get_instance_id()
	var now: = SimClock.ms()
	if now < _next_ms:
		return
	_next_ms = now + POLL_MS
	var sn = g.get("supply")
	if sn != null and is_instance_valid(sn):
		_watch_bases(sn, now)
		_watch_sites(sn, now)
		_watch_lorries(sn, now)
		_watch_building(sn)
		_watch_seen(g, sn)
		POSTS.watch(g, now, _warm)
	_watch_bombers(g)
	_watch_scuds(g)
	_warm = true


static func _watch_bases(sn, now: int) -> void :
	var seen: = {}
	for f in sn.fobs:
		if not is_instance_valid(f) or not f.built or f.hp <= 0.0:
			continue
		var id: int = f.get_instance_id()
		seen[id] = true
		var stamp: int = int(f.get("last_hit_ms")) if f.get("last_hit_ms") != null else 0
		var taking: bool = f.capture_team >= 0 and f.capture_team != f.team and f.capture_t > 0.0
		var s: Dictionary = _bases.get(id, {})
		var code: int = BaseCode.MAIN if sn.is_main_fob(f) else BaseCode.FORWARD
		if s.is_empty() or int(s.team) != f.team:

			if not s.is_empty() and not f.post:
				_lost(sn, f, int(s.team), int(s.get("code", BaseCode.FORWARD)), false)

			_bases[id] = {"team": f.team, "hp": f.hp, "stamp": stamp, "taking": taking, 
				"taken_at": - TAKEN_AGAIN_MS, "hit_at": - HIT_AGAIN_MS, "code": code}
			continue
		s.code = code
		if taking and not bool(s.taking) and now - int(s.taken_at) >= TAKEN_AGAIN_MS:
			raise(Kind.BASE_TAKEN, f.team, f.global_position, f, code)
			s.taken_at = now
		s.taking = taking
		var hit: bool = f.hp < float(s.hp) - HP_STEP or stamp > int(s.stamp)
		if hit and now - int(s.hit_at) >= HIT_AGAIN_MS:
			raise(Kind.BASE_HIT, f.team, f.global_position, f, code)
			s.hit_at = now
		s.hp = f.hp
		s.stamp = stamp
	for id in _bases.keys():
		if not seen.has(id):
			_bases.erase(id)


static func _watch_sites(sn, now: int) -> void :
	var seen: = {}
	for fac in sn.facilities:
		if not is_instance_valid(fac) or not fac.built or fac.hp <= 0.0:
			continue
		var id: int = fac.get_instance_id()
		seen[id] = true
		var s: Dictionary = _sites.get(id, {})
		if s.is_empty() or int(s.team) != fac.team:
			_sites[id] = {"team": fac.team, "hp": fac.hp, "hit_at": - HIT_AGAIN_MS}
			continue
		if fac.hp < float(s.hp) - HP_STEP and now - int(s.hit_at) >= HIT_AGAIN_MS\
		and now - int(_side_site_at.get(fac.team, - SITE_SIDE_GAP_MS)) >= SITE_SIDE_GAP_MS:
			raise(Kind.SITE_HIT, fac.team, fac.global_position, fac, fac.kind)
			s.hit_at = now
			_side_site_at[fac.team] = now
		s.hp = fac.hp
	for id in _sites.keys():
		if not seen.has(id):
			_sites.erase(id)


static func _watch_lorries(sn, now: int) -> void :
	var runs = sn.get("_runs")
	if runs is Dictionary:
		for key in runs:
			var list = runs[key]
			if not (list is Array):
				continue
			for run in list:
				if not (run is Dictionary):
					continue
				var tr = run.get("truck")
				if tr == null or not is_instance_valid(tr) or not (tr is Vehicle) or tr.dead:
					continue
				var id: int = tr.get_instance_id()
				if not _lorries.has(id):
					_lorries[id] = {"v": tr, "team": tr.team, "hp": tr.hp, "hit_at": - LORRY_HIT_AGAIN_MS}
	for id in _lorries.keys():
		var s: Dictionary = _lorries[id]
		var tr = s.v
		if tr == null or not is_instance_valid(tr):

			_lorries.erase(id)
			continue
		if tr.dead:
			raise(Kind.LORRY_LOST, int(s.team), tr.global_position, tr)
			_lorries.erase(id)
			continue
		if tr.hp < float(s.hp) - HP_STEP and now - int(s.hit_at) >= LORRY_HIT_AGAIN_MS:
			raise(Kind.LORRY_HIT, int(s.team), tr.global_position, tr)
			s.hit_at = now
		s.hp = tr.hp


static func _watch_bombers(g: Node) -> void :
	var list = g.get("bombers")
	if not (list is Array):
		return
	var seen: = {}
	for b in list:
		if b == null or not is_instance_valid(b):
			continue
		var id: int = b.get_instance_id()
		seen[id] = true
		if _bombers.has(id):
			continue
		_bombers[id] = true

		if b.get("nuke") != null:
			continue
		var mid: Vector3 = (b.lane_from + b.lane_to) * 0.5
		var tt: float = b.time_to_target() if b.has_method(&"time_to_target") else 0.0
		for t in _sides(g):
			if t != int(b.team):
				raise(Kind.AIR_STRIKE, t, mid, b, 0, tt)
	for id in _bombers.keys():
		if not seen.has(id):
			_bombers.erase(id)


static func _watch_scuds(g: Node) -> void :
	var list = g.get("vehicles")
	if not (list is Array):
		return
	for v in list:
		if v == null or not is_instance_valid(v) or not (v.get("launcher") is ScudLauncher):
			continue
		var L: ScudLauncher = v.launcher
		var n: = int(L.launch_rec.get("n", 0))
		var id: int = v.get_instance_id()
		if not _scuds.has(id):
			_scuds[id] = n
			continue
		if n <= int(_scuds[id]):
			continue
		_scuds[id] = n
		var to: Vector3 = L.launch_rec.get("to", v.global_position)
		var fly: = float(L.launch_rec.get("fly", 0.0))
		for t in _sides(g):
			if t != int(v.team):
				raise(Kind.SCUD, t, to, v, n, fly)





static func base_lost(sn, f) -> void :
	if not enabled or Net.puppet() or sn == null or f == null or not is_instance_valid(f) or f.post or not f.built:
		return
	_lost(sn, f, f.team, BaseCode.MAIN if sn.is_main_fob(f) else BaseCode.FORWARD, true)




static func _lost(sn, f, team: int, code: int, destroyed: bool) -> void :
	var at: Vector3 = f.global_position
	raise(Kind.BASE_LOST, team, at, null, code)
	if destroyed:
		for t in _sides(sn.game):
			if t != team:
				raise(Kind.ENEMY_BASE_LOST, t, at, null, code)
	var left: Array = []
	for o in sn.fobs:
		if is_instance_valid(o) and o != f and not o.post and o.built and o.hp > 0.0 and o.team == team:
			left.append(o)
	if left.size() == 1:
		var last: Fob = left[0]
		raise(Kind.LAST_BASE, team, last.global_position, null, BaseCode.MAIN if sn.is_main_fob(last) else BaseCode.FORWARD)





static func _watch_building(sn) -> void :
	var seen: = {}
	for f in sn.fobs:
		if not is_instance_valid(f) or f.post or f.hp <= 0.0:
			continue
		var id: int = f.get_instance_id()
		if f.built:
			if _going.has(id):
				var was: Dictionary = _going[id]
				_going.erase(id)
				if _warm and int(was.team) == f.team and not sn.is_main_fob(f):
					raise(Kind.BASE_UP, f.team, f.global_position, null, BaseCode.FORWARD)
			continue
		seen[id] = true
		if _going.has(id):
			continue


		var had = sn.get("_had_base")
		var first: bool = had is Dictionary and not bool((had as Dictionary).get(f.team, false))
		var main: bool = sn.is_main_fob(f) or bool(f.og) or first or (sn.has_method(&"hq_due") and sn.hq_due(f.team, f.force))
		_going[id] = {"team": f.team, "main": main}
		if _warm and not main:
			raise(Kind.BASE_GOING_UP, f.team, f.global_position, null, BaseCode.FORWARD)
	for id in _going.keys():
		if not seen.has(id):
			_going.erase(id)




static func _watch_seen(g: Node, sn) -> void :
	var fog: bool = StrikeEyes.required(g)
	var sides: = _sides(g)
	var live: = {}
	for f in sn.fobs:
		if not is_instance_valid(f) or f.post or f.hp <= 0.0 or sn.is_main_fob(f) or bool(f.og):
			continue
		var id: int = f.get_instance_id()
		live[id] = true
		var by: Dictionary = _seen_by.get(id, {})
		for t in sides:
			if t == f.team or by.has(t):
				continue
			if not _warm:
				by[t] = true
				continue
			if fog and not StrikeEyes.sees(g, t, f.global_position):
				continue
			by[t] = true
			raise(Kind.ENEMY_BASE_SEEN, t, f.global_position, null, BaseCode.FORWARD)
		_seen_by[id] = by
	for id in _seen_by.keys():
		if not live.has(id):
			_seen_by.erase(id)



static func _sides(g: Node) -> Array:
	var n: = 2
	var c = g.get("cfg")
	if c != null and c.get("teams") != null:
		n = maxi(int(c.teams), 2)
	var out: Array = []
	for t in n:
		out.append(t)
	return out





static func near(g: Node, at: Vector3) -> String:
	if g == null or not is_instance_valid(g):
		return ""
	var sn = g.get("supply")
	if sn == null or not is_instance_valid(sn) or sn.get("points") == null:
		return ""
	var best: = ""
	var bd: = NEAR_R * NEAR_R
	for p in sn.points.points:
		var d: = Vector2(p.at.x - at.x, p.at.z - at.z).length_squared()
		if d < bd:
			bd = d
			best = String(p.letter)
	return best
