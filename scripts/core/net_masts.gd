class_name NetMasts
extends NetPart














static var stage: = UserArgs.args.has("--nettest-masts")
static var replay: = not UserArgs.args.has("--nomastreplay")

var _fired: = false



static func replayed(ev: Array) -> void :
	if not replay:
		return
	var kind: = int(ev[5])
	CommTower.blast(ev[1], kind, float(ev[4]), bool(ev[7]) and kind == ExplosionFX.Kind.ROCKET, true)


func host_physics(_delta: float) -> void :
	if not stage or _fired or ng._test_reports >= 1 or game.get("arena") == null:
		return
	var best: Dictionary = {}
	for e: Array in CommTower._all:
		var t: Dictionary = e[1]
		if is_instance_valid(e[0]) and not t.down and (best.is_empty() or float(t.h) > float(best.h)):
			best = t
	if best.is_empty():
		return
	_fired = true
	var at: Vector3 = best.foot + Vector3.UP * (float(best.h) * 0.8) + Vector3(1.2, 0.0, 0.0)
	game.on_explosion(at, -1, Vector3.UP, 1.0, ExplosionFX.Kind.SHELL, 0.0, false, true)
	print("[nettest] host: a shell burst beside the %.1f m mast's top at %s before the joiner is in: down %s" % [
		float(best.h), str(at.round()), str(best.down)])


func test_report(r: Dictionary) -> void :
	r["masts"] = _state()


func test_finish(last: Dictionary) -> int:
	var mine: = _state()
	var theirs: Array = last.get("masts", [])
	if mine.is_empty():
		print("[nettest] SKIP  the masts: none on this map")
		return 0
	var ok: = theirs == mine and ( not stage or mine.has(true))
	print("[nettest] %s  the joiner's masts are the host's, standing and down: the joiner %s, the host %s" % [
		"PASS" if ok else "FAIL", str(theirs), str(mine)])
	return 0 if ok else 1



static func _state() -> Array:
	var out: Array = []
	for e: Array in CommTower._all:
		if is_instance_valid(e[0]):
			out.append(bool(e[1].down))
	return out
