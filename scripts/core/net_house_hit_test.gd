class_name NetHouseHitTest
extends NetPart














static var stage: = UserArgs.args.has("--nettest-househit")

const STAGE_AFTER: = 3.0
const SEED: = 717171

const SHOTS: = [[ExplosionFX.Kind.SHELL, 1.0, "tank round"], [ExplosionFX.Kind.ROCKET, 1.4, "missile"], 
	[ExplosionFX.Kind.ROCKET, 1.0, "RPG"]]

var _t: = STAGE_AFTER
var _done: = false
var _why: = ""
var _fired: = 0


func host_physics(delta: float) -> void :
	if not stage or _done or ng._test_reports < 1 or game.get("arena") == null:
		return
	_t -= delta
	if _t > 0.0:
		return
	_done = true
	HouseHitDust.keep = true
	var ar: Arena = game.arena
	var houses: Array = []
	var mid: = Vector3.ZERO
	for b: BuildingGen.Building in ar.buildings:
		if b.fallen or b.block != null or b.hall != null or b.fob_owner != null or b.wings.is_empty():
			continue
		houses.append(b)
		mid += b.centre
	if houses.size() < SHOTS.size():
		_why = "%d houses on this map" % houses.size()
		return
	mid /= float(houses.size())
	houses.sort_custom( func(x, y): return x.centre.distance_to(mid) < y.centre.distance_to(mid))
	for b: BuildingGen.Building in houses:
		if _fired >= SHOTS.size():
			break

		var w: Rect2 = b.wings[0]
		for x: Rect2 in b.wings:
			if x.get_area() > w.get_area():
				w = x
		if w.size.x < 4.0:
			continue
		var c: = w.get_center()
		var g: float = game._deck_under(Vector3(w.position.x - 1.0, b.centre.y + 3.0, c.y))
		var at: = Vector3(w.position.x - 0.3, g + 1.6, c.y)

		if b.contains(at + Vector3.LEFT * 0.7):
			continue
		var shot: Array = SHOTS[_fired]
		game.shrapnel.seed_with(SEED + _fired)
		game.on_explosion(at, 0, Vector3.LEFT, float(shot[1]), int(shot[0]))
		print("[nettest] host: a %s on a house's wall at %s" % [shot[2], str(at.snapped(Vector3.ONE * 0.1))])
		_fired += 1


func client_physics(_rt: int) -> void :
	if stage:
		HouseHitDust.keep = true


func test_report(r: Dictionary) -> void :
	if not stage:
		return
	r["househit"] = HouseHitDust.kept.duplicate()


func test_finish(last: Dictionary) -> int:
	if not stage:
		return 0
	var mine: Array = HouseHitDust.kept
	var theirs: Array = last.get("househit", [])
	if mine.is_empty():
		print("[nettest] SKIP  the house hits: no pair on the host (%d fired)%s" % [_fired, "" if _why == "" else ": " + _why])
		return 0
	var fails: = 0
	var same: = 0
	var bad: Array = []
	for m: Array in mine:
		var found: = false
		for t in theirs:
			if not (t is Array) or (t as Array).size() < 5:
				continue
			if (m[0] as Vector3).distance_to(t[0]) > 0.05:
				continue
			found = true
			var exits_same: bool = (m[1] == Vector3.INF and t[1] == Vector3.INF)\
			or (m[1] != Vector3.INF and t[1] != Vector3.INF and (m[1] as Vector3).distance_to(t[1]) < 0.05)
			if exits_same and int(m[2]) == int(t[2]) and absf(float(m[3]) - float(t[3])) < 0.001:
				same += 1
			else:
				bad.append("at %s: host exit %s take %d x%.2f, joiner %s take %d x%.2f" % [m[0], m[1], m[2], m[3], t[1], 
					t[2], t[3]])
		if not found:
			bad.append("at %s: no pair on the joiner" % str(m[0]))
	var ok: = same == mine.size() and bad.is_empty()
	var sizes: PackedStringArray = []
	for m: Array in mine:
		sizes.append("x%.2f" % float(m[3]))
	print("[nettest] %s  the house hits: the joiner threw the host's pairs -- entry, exit, take, size (%d of %d: %s)%s" % [
		"PASS" if ok else "FAIL", same, mine.size(), ", ".join(sizes), "" if bad.is_empty() else ": " + "; ".join(bad)])
	if not ok:
		fails += 1


	if CollapseDustFX.HOUSE_HIT_SHADOW.on:
		var sh_same: = 0
		var sh_bad: Array = []
		for m: Array in mine:
			for t in theirs:
				if not (t is Array) or (t as Array).size() < 6 or (m[0] as Vector3).distance_to(t[0]) > 0.05:
					continue
				if m.size() >= 6 and int(m[5]) > 0 and int(m[5]) == int(t[5]):
					sh_same += 1
				else:
					sh_bad.append("at %s: host %s, joiner %s" % [str(m[0]), str(m[5]) if m.size() >= 6 else "-", str(t[5])])
				break
		var sh_ok: = sh_same == mine.size() and sh_bad.is_empty()
		print("[nettest] %s  the house hits: the joiner laid each pair's one shadow as the host did (%d of %d)%s" % [
			"PASS" if sh_ok else "FAIL", sh_same, mine.size(), "" if sh_bad.is_empty() else ": " + "; ".join(sh_bad)])
		if not sh_ok:
			fails += 1

	var want: = [1.0, HouseHitDust.rocket_k, HouseHitDust.rpg_k]
	var got_sizes: = true
	for k in mini(mine.size(), want.size()):
		if absf(float(mine[k][3]) - float(want[k])) > 0.001:
			got_sizes = false
	print("[nettest] %s  the house hits: a tank round, a missile and an RPG each threw its own size (%s)" % [
		"PASS" if got_sizes and mine.size() >= want.size() else "FAIL", ", ".join(sizes)])
	if not (got_sizes and mine.size() >= want.size()):
		fails += 1
	return fails
