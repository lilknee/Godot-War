class_name NetBuildingFireTest
extends NetPart
















static var stage: = UserArgs.args.has("--nettest-buildingfire")

const STAGE_AFTER: = 3.0
const FELL_AFTER: = 8.0
const SEED: = 818181

var _t: = STAGE_AFTER
var _done: = false
var _fell: = false
var _why: = ""
var _fired: = 0
var _fell_t: = FELL_AFTER
var _first = null


func host_physics(delta: float) -> void :
	if not stage or game.get("arena") == null:
		return
	BuildingFireFX.keep = true
	BuildingFireFX.chance_pin = 1.0
	if ng._test_reports < 1:
		return
	if not _done:
		_t -= delta
		if _t <= 0.0:
			_done = true
			_stage()
		return
	if _fell or _first == null:
		return
	_fell_t -= delta
	if _fell_t <= 0.0:
		_fell = true
		_bring_down(_first)


func client_physics(_rt: int) -> void :
	if stage:
		BuildingFireFX.keep = true
		BuildingFireFX.chance_pin = 1.0


func _stage() -> void :
	var ar: Arena = game.arena
	var fx = game.get("_building_fire")
	if fx == null or not fx.enabled:
		_why = "no window fires on this map (%s)" % ("off" if fx == null else fx.summary())
		return
	var mid: = Vector3.ZERO
	var cands: Array = []
	for b: BuildingGen.Building in ar.buildings:
		if b.fallen or b.windows.is_empty() or b.fob_owner != null:
			continue
		cands.append(b)
		mid += b.centre
	if cands.is_empty():
		_why = "no building with windows on this map"
		return
	mid /= float(cands.size())
	cands.sort_custom( func(x, y): return x.centre.distance_to(mid) < y.centre.distance_to(mid))

	var picks: Array = []
	for b in cands.slice(0, 10):
		if b.block != null:
			picks.append(b)
			break
	for b in cands:
		if picks.size() >= 3:
			break
		if not picks.has(b) and b.block == null:
			picks.append(b)
	for b in picks:
		for o: BuildingGen.Opening in b.windows:
			if o.is_door:
				continue
			var along: = Vector3( - o.normal.z, 0.0, o.normal.x)
			var out: = Vector3(o.pos.x, 0.0, o.pos.z) + o.normal * 2.0
			var g: float = game._deck_under(Vector3(out.x, b.centre.y + 40.0, out.z))
			var k: = 2 if b.block != null else 0
			var y: float = g + (float(b.block.layout.floor_y(k)) if b.block != null else 0.0) + 1.7
			var at: = Vector3(o.pos.x, y, o.pos.z) + along * 0.6 + o.normal * 0.3

			if b.contains(at + o.normal * 0.7):
				continue
			game.shrapnel.seed_with(SEED + _fired)
			game.on_explosion(at, 0, o.normal, 1.0, ExplosionFX.Kind.SHELL)
			print("[nettest] host: a tank round on a %s's wall beside a window at %s" % [
				"panel block" if b.block != null else "house", str(at.snapped(Vector3.ONE * 0.1))])
			_fired += 1
			if _first == null and b.block == null:
				_first = b
			break



func _bring_down(b) -> void :
	if b == null or b.fallen:
		print("[nettest] host: the first building was already down")
		return
	var ar: Arena = game.arena
	var i: int = ar.buildings.find(b)
	var fr = ar.frames[i] if i >= 0 and i < ar.frames.size() else null
	if fr == null:
		print("[nettest] host: no frame to bring the house down")
		return
	if fr.fail_from_ram(ar.boxes, 1.5):
		game._condemn_building(i)
		print("[nettest] host: brought the first house down (1.5 s of warning)")


func test_report(r: Dictionary) -> void :
	if not stage:
		return
	r["buildingfire"] = {"kept": BuildingFireFX.kept.duplicate(), "doused": BuildingFireFX.doused.duplicate()}


func test_finish(last: Dictionary) -> int:
	if not stage:
		return 0
	var mine: Array = BuildingFireFX.kept
	var theirs: Dictionary = last.get("buildingfire", {})
	var tk: Array = theirs.get("kept", [])
	if mine.is_empty():
		print("[nettest] SKIP  the window fires: none lit on the host (%d rounds)%s" % [_fired, "" if _why == "" else ": " + _why])
		return 0
	var fails: = 0
	var same: = 0
	var bad: PackedStringArray = []
	for m: Array in mine:
		var found: = false
		for t in tk:
			if not (t is Array) or (t as Array).size() < 5 or String(t[0]) != String(m[0]):
				continue
			found = true
			if String(t[1]) == String(m[1]) and (t[2] as Vector3).distance_to(m[2]) < 0.05\
			and absf(float(t[3]) - float(m[3])) < 0.01 and int(t[4]) == int(m[4]):
				same += 1
			else:
				bad.append("%s: host %s at %s burn %.0f side %d, joiner %s at %s burn %.0f side %d" % [m[0], m[1], m[2], 
					m[3], m[4], t[1], t[2], t[3], t[4]])
		if not found:
			bad.append("%s: no fire on the joiner" % m[0])
	var ok: = same == mine.size() and tk.size() == mine.size()
	print("[nettest] %s  the window fires: the joiner lit the host's -- window, part, place, burn, side (%d of %d, the joiner %d)%s" % [
		"PASS" if ok else "FAIL", same, mine.size(), tk.size(), "" if bad.is_empty() else ": " + "; ".join(bad)])
	fails += 0 if ok else 1

	var md: Array = BuildingFireFX.doused
	var jd: Array = theirs.get("doused", [])
	if _first != null:
		var ok_d: = not md.is_empty()
		for w in md:
			ok_d = ok_d and jd.has(w)
		print("[nettest] %s  the window fires: the house brought down doused its fires on both screens (host %s, joiner %s)" % [
			"PASS" if ok_d else "FAIL", str(md), str(jd)])
		fails += 0 if ok_d else 1
	return fails
