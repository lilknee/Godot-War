class_name NetDugPlaceTest
extends RefCounted















static var on: = UserArgs.args.has("--nettest-dugplace")
const START: = 52.0

const KIT: = Vector2i(4, 3)
const HELD: = 4


static var _t: = 0.0
static var _staged: = false
static var _base: Fob = null
static var _roof_h: = -1
static var _men_h: Array = []
static var _took_t: = -1.0
static var _took: Array = []
static var _north: = 0
static var _places: = 0
static var _fifth_stayed: = false
static var _arrived: = -1


static var _held_north: = 0
static var _held_who: = ""

static var _ct: = 0.0
static var _step: = 0
static var _seen: = {"found": false, "men": 0, "roof": -1, "asked": false, "inside": 0}
static var _cbase: Fob = null
static var _men: Array = []
static var _was: Array = []



static func _dug_base(game: Node, team: int, to: Vector3) -> Fob:
	var best: Fob = null
	var best_d: = INF
	if game.supply == null:
		return null
	for f in game.supply.fobs:
		if is_instance_valid(f) and f.dug != null and f.built and f.dug.built and int(f.team) == team:
			var d: float = f.global_position.distance_squared_to(to)
			if d < best_d:
				best_d = d
				best = f
	return best


static func _side_of(b: FobBunker, p: Vector3) -> int:
	var l: = Vector2(p.x - b.centre.x, p.z - b.centre.z)
	if absf(l.x) >= absf(l.y):
		return 1 if l.x > 0.0 else 3
	return 0 if l.y > 0.0 else 2



static func host_tick(game: Node, delta: float) -> void :
	_t += delta
	if not _staged:
		if _t < START - 4.0:
			return
		_staged = true
		var team: = 1 if UserArgs.args.has("--versus") else 0
		_base = _dug_base(game, team, game._home(team))
		if _base == null:
			print("[nettest] host: dugplace: side %d has no dug-in base standing" % team)
			return
		_roof_h = _base.dug.roof
		var at: Vector3 = _base.global_position + Vector3(0.0, 0.0, FobBunker.REACH + 7.0)
		if game.map != null and game.map.is_solid_world(at):
			var c: Vector2i = game.map.nearest_free(at)
			var q: Vector3 = game.map.fine_to_world(c.x, c.y)
			at = Vector3(q.x, at.y, q.z)
		var kinds: Array = []
		for i in HELD + 1:
			kinds.append(SoldierClass.Kind.RIFLEMAN)
		var sq = game._spawn_squad(team, game.squads.size(), at, kinds)
		if sq != null:
			_men_h = sq.members.duplicate()
		for m in _men_h:
			m.body.grenades = KIT.x
			m.body.kit_nades = 0
			m.body.smokes = KIT.y

			m.body.hp = 100000.0
			if CampaignUnit.forces_of(team) > 1:
				m.body.force = 1
		print("[nettest] host: dugplace: %d men for side %d south of its base at (%.0f, %.0f), roof %d" % [
			_men_h.size(), team, _base.global_position.x, _base.global_position.z, _roof_h])
		return
	if _base == null or not is_instance_valid(_base) or _base.dug == null:
		return
	var b: FobBunker = _base.dug
	if _took_t < 0.0:
		var got: Array = []
		for m in _men_h:
			if is_instance_valid(m) and m.get("order_house") == b:
				got.append(m)
		if got.size() >= HELD:
			_took_t = _t
			_took = got
			var seen: = {}
			_north = 0
			_held_north = 0
			_held_who = ""
			for cp: CoverPoint in b.embrasures():
				var by: Node = cp.reserved_by
				if _side_of(b, cp.position) != 2 or by == null or not is_instance_valid(by):
					continue
				var ours: = false
				for m in got:
					if by == m or by == m.get("body"):
						ours = true
				if not ours:
					_held_north += 1
					_held_who += "%s " % String(by.name)
			for m in got:
				if _side_of(b, m.order_at) == 2:
					_north += 1
				seen[(m.order_at as Vector3).snapped(Vector3(0.05, 0.05, 0.05))] = true
			_places = seen.size()
			_fifth_stayed = got.size() == HELD and _men_h.size() == HELD + 1
			print("[nettest] host: dugplace: the joiner's click taken at %.1f s: %d men into the base, %d at the north wall, %d places; %d north slits held by others (%s)" % [
				_t, got.size(), _north, _places, _held_north, _held_who.strip_edges()])
		return
	if _arrived < 0 and _t - _took_t >= 30.0:
		_arrived = 0
		for m in _took:
			if is_instance_valid(m) and is_instance_valid(m.body) and b.contains(m.body.global_position, 0.3)\
			and _side_of(b, m.body.global_position) == 2:
				_arrived += 1
		print("[nettest] host: dugplace: 30 s on, %d of %d stand under the roof at the north wall" % [_arrived, _took.size()])



static func client_tick(game: Node, delta: float) -> void :
	_ct += delta
	var cl = game.command
	if cl == null or cl.spectating:
		return
	match _step:
		0:
			if _ct < START + 4.0:
				return
			_cbase = _dug_base(game, int(game.player_team), game._home(int(game.player_team)))
			var mine: Array = []
			for s in game.soldiers:
				if is_instance_valid(s) and not s.dead and s.team == game.player_team and s.brain is SoldierBrain\
				and s.grenades == KIT.x and s.smokes == KIT.y:
					mine.append(s.brain)
			if _cbase == null or mine.size() < HELD:
				if _ct > START + 24.0:
					print("[nettest] child: dugplace: base %s, %d of the stage's men on this screen" % [str(_cbase != null), mine.size()])
					_step = 99
				return
			_seen.found = true
			_seen.men = mine.size()
			_seen.roof = _cbase.dug.roof
			_men = mine.slice(0, HELD)
			_was = cl.selected_men.duplicate()
			cl.select_units(_men, [], false)
			var north: Vector3 = _cbase.global_position + Vector3(0.6, 0.0, - (FobBunker.RING_OUT - 0.3))
			_seen.asked = cl._dug_click(_cbase, north)
			cl.select_units(_was, [], false)
			print("[nettest] child: dugplace: %d men held, the north wall asked for (%s), roof %d here" % [
				_men.size(), str(_seen.asked), int(_seen.roof)])
			_ct = 0.0
			_step = 1
		1:
			if _ct < 34.0:
				return
			var b: FobBunker = _cbase.dug if is_instance_valid(_cbase) else null
			var n: = 0
			if b != null:
				for m in _men:
					if is_instance_valid(m) and is_instance_valid(m.body) and b.contains(m.body.global_position, 0.6)\
					and _side_of(b, m.body.global_position) == 2:
						n += 1
			_seen.inside = n
			_step = 2


static func report(_game: Node, r: Dictionary) -> void :
	if not on:
		return
	r["dugplace"] = _seen.duplicate()
	r["dugplace"]["step"] = _step


static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var d = last.get("dugplace")
	if not (d is Dictionary) or int(d.get("step", 0)) < 2:
		print("[nettest] SKIP  WHERE THE CLICK IS: the stage did not finish (%s) -- a longer --nettest=" % str(d))
		return 0
	var fails: = 0
	fails += _check(bool(d.found) and int(d.men) >= HELD and _base != null, 
		"WHERE THE CLICK IS: the joiner sees its side's dug-in base and %d of the stage's men" % int(d.men))
	fails += _check(int(d.roof) == _roof_h and (_roof_h >= 1 or not FobBunker.holes_on), 
		"...the roof it draws there is the host's (roof %d there, %d here), nothing sent" % [int(d.roof), _roof_h])
	if not FobBunker.place_on:
		fails += _check(bool(d.asked) and _took_t >= 0.0, "...--oldfobplace: the click taken (%d at the north wall of %d: the report)" % [
			_north, _took.size()])
		return fails
	fails += _check(bool(d.asked) and _took_t >= 0.0, "...four held and asked for at its north wall: the host took it (%s)" % (
		"at %.1f s" % _took_t if _took_t >= 0.0 else "never"))
	var free_north: = 4 - _held_north
	fails += _check(_north == mini(HELD, free_north) and _places == HELD, 
		"...the four at the north slits free to them (%d at the north wall of %d free, %d places)" % [_north, free_north, _places])
	fails += _check(_fifth_stayed, "...the fifth, not held, left where he stood")
	var at_north: = mini(HELD, free_north)
	fails += _check(_arrived >= at_north - 1, "...half a minute on, %d of the %d under the roof at the north wall on the host" % [_arrived, at_north])
	fails += _check(int(d.inside) >= at_north - 1, "...and %d of them there on the joiner's screen" % int(d.inside))
	return fails


static func _check(ok: bool, what: String) -> int:
	print("[nettest] %s  %s" % ["PASS" if ok else "FAIL", what])
	return 0 if ok else 1
