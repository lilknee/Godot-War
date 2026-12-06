class_name OutpostFight
extends RefCounted

















































static var on: bool = not UserArgs.args.has("--nooutpostfight")
static var take_on: bool = not UserArgs.args.has("--oldposttake")

const STEADY: = 1.35
const STEADY_R: = 16.0
const STEADY_MS: = 1500
const KEEP: = 4.0
const TAKE_FOR: = 8.0
const CRATE_WORTH: = 12.0


static var _boost: = {}

static var _take: = {}
static var _swept: = 0

static var taken_n: = 0
static var steady_n: = 0

static var relinked_n: = 0



static func keeps(f: Fob, who: Object, cost: float) -> float:
	if not on or not Outpost.on or f == null or f.post or who is AtgmTeam:
		return 0.0
	return minf(KEEP, maxf(Fob.ammo_max() - cost, 0.0))



static func connected(o: Outpost) -> bool:
	return o != null and o.built and not o.ruin and o.link != null and o.link.fed() and o.link.done()



static func think(o: Outpost) -> void :
	if not on or o == null or o.game == null or o.ruin or o.fob == null:
		return
	var g: Node = o.game
	var now: = SimClock.ms()

	if now - _swept > 400 and not _boost.is_empty():
		_swept = now
		for id in _boost.keys():
			var e: Array = _boost[id]
			var who = e[0]
			if who == null or not is_instance_valid(who):
				_boost.erase(id)
			elif int(e[1]) < now:
				who.set(&"post_steady", 1.0)
				_boost.erase(id)
	if not g.has_method("near") or not o.built:
		return
	var around: Array = g.call("near", o.centre, STEADY_R)
	var tied: = connected(o)
	var ours: = 0
	var theirs: = 0
	var by: = -1
	for x in around:
		if x == null or not is_instance_valid(x):
			continue
		var s: Soldier = x
		if s.dead or s.downed or s.surrendered:
			continue
		var at: = s.global_position

		var in_pit: = (at.y < -0.5 and o.contains(at, 0.15)) or (take_on and s.on_gun != null and o.guns.has(s.on_gun))
		if s.team == o.team:
			if in_pit:
				ours += 1
			if tied and at.distance_to(o.centre) <= STEADY_R:
				var id: = s.get_instance_id()
				if not _boost.has(id):
					steady_n += 1
				s.set(&"post_steady", STEADY)
				_boost[id] = [s, now + STEADY_MS]
		elif in_pit:
			theirs += 1
			by = s.team

	var key: = o.get_instance_id()


	if o.has_meta(&"op_cut") and tied:
		o.remove_meta(&"op_cut")
		relinked_n += 1
		if o.runners != null and o.runners.has_method("staked"):
			o.runners.call("staked", o.link)
		if bool(g.get("_log")):
			print("[outpost] the taken post at (%d,%d) is fed again: its base is team %d's too" % [roundi(o.centre.x), 
				roundi(o.centre.z), o.team])
	if theirs > 0 and ours == 0:
		var t: = float(_take.get(key, 0.0)) + 0.5
		_take[key] = t

		if take_on:
			o.fob.capture_team = by
			o.fob.capture_t = t
		if t >= TAKE_FOR:
			_take.erase(key)
			take(o, by)
	elif _take.has(key):
		_take.erase(key)
		if take_on:
			o.fob.capture_team = -1
			o.fob.capture_t = 0.0



static func take(o: Outpost, by: int) -> void :
	if o == null or o.fob == null or not is_instance_valid(o.fob) or o.game == null or Net.puppet():
		return
	var f: Fob = o.fob
	var net = o.game.get("supply")
	if net == null:
		return

	if take_on and by >= 0 and net.has_method("capture_fob"):
		net.capture_fob(f, by)
		return
	var crates: = floorf(f.ammo + 0.001)
	var pay: = RtsSettings.cost(CommandLayer.Tool.OUTPOST) + crates * CRATE_WORTH
	if by >= 0:
		net.credit(by, pay)
	taken_n += 1
	if bool(o.game.get("_log")):
		print("[outpost] taken by team %d: %.0f supply (%d crates in it)" % [by, pay, int(crates)])
	f.ammo = 0.0
	f.hp = 0.0
	net.on_fob_lost(f, true)




static func took(o: Outpost, by: int) -> void :

	if UserArgs.args.has("--nettest-posttake"):
		print("[nettest] took: %s, post %s team %s ruin %s fob %s, by %d" % ["joiner" if Net.puppet() else "host", str(o != null), 
			str(o.team) if o != null else "-", str(o.ruin) if o != null else "-", 
			str(o.fob != null and is_instance_valid(o.fob)) if o != null else "-", by])
	if o == null or o.ruin or o.fob == null or not is_instance_valid(o.fob) or by < 0 or o.team == by:
		return
	var f: Fob = o.fob
	var old: int = o.team
	var host: bool = not Net.puppet()
	var crates: = int(floor(f.ammo + 0.001))


	if o.runners != null:
		o.runners.shutdown()
		o.runners = null

	for n in o.guns:
		if n == null or not is_instance_valid(n):
			continue
		if host and n.has_method("leave_empty"):
			n.call("leave_empty")
		n.set(&"left_empty", false)
		n.set(&"team", by)
	f.change_team(by)
	o.team = by
	_take.erase(o.get_instance_id())
	for key: StringName in [&"op_men", &"op_garrison", &"op_deliv"]:
		if o.has_meta(key):
			o.remove_meta(key)

	o.set_meta(&"op_cut", true)

	o.set_meta(&"op_from", old)

	if host:
		o.runners = OutpostRunners.new(o)
	taken_n += 1
	var g: Node = o.game
	if g == null or not is_instance_valid(g):
		return
	if bool(g.get("_log")):
		print("[outpost] taken by team %d from team %d as it stands: %d crates in it, %s" % [by, old, crates, 
			"fed" if connected(o) else "cut off"])
	PlayLog.note("CAPTURED", "%s took %s's OUTPOST at %.0f,%.0f  %d crates in it" % [
		str(Game.TEAM_NAME[by % Game.TEAM_NAME.size()]), str(Game.TEAM_NAME[maxi(old, 0) % Game.TEAM_NAME.size()]), 
		o.centre.x, o.centre.z, crates])
	if g.has_method("on_sound"):
		g.call("on_sound", null, o.centre, Game.Sfx.RESUPPLY, false)

	var net = g.get("supply")
	var v = g.get("player_team")
	var me: int = v if v is int else 0
	if net != null and net.has_method("announce"):
		if by == me:
			var rows: Array = [["+1", "OUTPOST TAKEN", Color(0.35, 0.92, 0.4)]]
			if crates > 0:
				rows.append(["+%d" % crates, "AMMO", DeliveryTally.COL_AMMO])
			net.announce(o.centre, rows)
		elif old == me:
			net.announce(o.centre, [["-1", "OUTPOST LOST", Color(1.0, 0.34, 0.26)]])



static func reset() -> void :
	for id in _boost.keys():
		var e: Array = _boost[id]
		var who = e[0]
		if who != null and is_instance_valid(who):
			who.set(&"post_steady", 1.0)
	_boost.clear()
	_take.clear()




const GUNS_OFF: = 40.0


static func gun_target(g: Node, op, team: int) -> bool:
	if not on or op == null or op.game != g or not op.built or op.ruin or int(op.team) == team or int(op.team) < 0:
		return false
	if not g.has_method("near"):
		return true
	var around: Array = g.call("near", op.centre, GUNS_OFF)
	for x in around:
		if x == null or not is_instance_valid(x):
			continue
		var s: Soldier = x
		if s.team == team and not s.dead and not s.surrendered and s.global_position.distance_to(op.centre) < GUNS_OFF:
			return false
	return true
