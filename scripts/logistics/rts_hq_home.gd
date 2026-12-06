class_name RtsHqHome
extends RefCounted

























static var on: bool = not UserArgs.args.has("--oldhqhome")


const RINGS: = [0.0, 16.0, 28.0, 42.0, 58.0]
const BEARINGS: = 8

const HELD_MEN: = 2.0
const HELD_R: = 60.0

var cmd = null

var _home: = {}

var back: = {}


func setup(c) -> void :
	cmd = c



func home_of(team: int) -> Vector3:
	return _home.get(cmd._gk(team), Vector3.INF) if cmd != null else Vector3.INF



func step(team: int) -> bool:
	if not on or cmd == null or cmd.net == null:
		return false
	var net: SupplyNet = cmd.net
	var k: int = cmd._gk(team)
	for f: Fob in net.fobs:
		if is_instance_valid(f) and f.team == team and f.hp > 0.0 and net.is_main_fob(f):
			_home[k] = f.global_position
			return false
	if not _home.has(k) or not net.hq_due_now(team):
		return false
	if cmd._unbuilt(team) > 0 or cmd.staking_party(team):
		return false
	var home: Vector3 = _home[k]
	if cmd.threat_at(cmd.intel(team), home, HELD_R) >= HELD_MEN:
		cmd._last_why[team] = "its HQ's ground is theirs for now"
		return false
	if net.balance(team) < net.fob_price(team):
		cmd._last_why[team] = "saving to raise its HQ again"
		return false
	var at: = _site(team, home)
	if at == Vector3.INF:
		cmd._last_why[team] = "no legal ground left where its HQ stood"
		return false
	var now: float = cmd._now()
	if net.men_near(at, team):
		if net.build_fob(at, team) == null:
			return false
		cmd._last_expand[team] = now
		cmd._expand_blocked.erase(team)
	else:
		cmd._stakes[team] = {"at": at, "t": now, "moved": now, "best": net.nearest_man(at, team), 
			"force": SupplyNet.ordering_force}
		cmd._last_why[team] = "a party walking out to its HQ's ground"
	back[team] = int(back.get(team, 0)) + 1
	var note: = "raises its HQ again at (%d,%d), %d m from where it stood" % [roundi(at.x), roundi(at.z), 
		roundi(Vector2(at.x - home.x, at.z - home.z).length())]
	cmd._last_note[team] = note
	print("[rts] %s %s" % [Game.TEAM_NAME[team], note])
	return true



func _site(team: int, home: Vector3) -> Vector3:
	var net: SupplyNet = cmd.net
	var half: float = cmd.game.arena.half - 12.0 if cmd.game != null and cmd.game.arena != null else INF
	for r: float in RINGS:
		var n: int = 1 if r <= 0.0 else BEARINGS
		for i in n:
			var a: float = TAU * float(i) / float(n)
			var at: = Vector3(home.x + cos(a) * r, 0.0, home.z + sin(a) * r)
			if absf(at.x) > half or absf(at.z) > half:
				continue
			if net.placement_error(at, team) == "":
				return at
	return Vector3.INF



func summary(team: int) -> String:
	var n: int = int(back.get(team, 0))
	return (" hq_home=%d" % n) if on and n > 0 else ""
