class_name NetBlast
extends NetPart





















const BLAST_SOUND: = preload("res://scripts/fx/blast_sound.gd")

static var stage: = UserArgs.args.has("--nettest-blasts")

const STAGE_AFTER: = 2.0
const EVERY: = 2.5
const STAGED: = 4

var _t: = STAGE_AFTER
var _fired: = 0



var _base: Array = []


func host_physics(delta: float) -> void :
	if _base.is_empty() and ng._test_reports >= 1:
		_base = _heard()
	if not stage or _fired >= STAGED or game.get("arena") == null or ng._test_reports < 1:
		return
	_t -= delta
	if _t > 0.0:
		return
	_t = EVERY
	var to: = Vector3(randf_range(-12.0, 12.0), 0.0, randf_range(-12.0, 12.0))
	var from: = to + Vector3(140.0, 0.4, 0.0)
	var bomb: = MortarBomb.new()
	game.add_child(bomb)
	bomb.launch(game, null, 0, from, MortarBomb.solve(from, to))
	if _fired % 2 == 0:
		game.on_sound(null, from + Vector3(200.0, 0.0, 0.0), Game.Sfx.HOWITZER, true, 11.0)
	else:
		game.on_sound(null, to + Vector3(0.0, 0.0, 30.0), Game.Sfx.INCOMING, false, 
			float(BLAST_SOUND.Round.SHELL))
	_fired += 1
	print("[nettest] host: staged mortar bomb %d of %d onto %s" % [_fired, STAGED, str(to.round())])


func test_report(r: Dictionary) -> void :
	r["blast_heard"] = _heard()
	var a = game.get("audio")
	r["blast_state"] = a.gunfire.summary() if a != null and a.gunfire != null else "no gunfire"


func test_finish(last: Dictionary) -> int:
	var mine: = _heard()
	if not _base.is_empty():
		for i in mine.size():
			mine[i] = int(mine[i]) - int(_base[i])
	var theirs: Array = last.get("blast_heard", [])
	if theirs.size() < 4:
		print("[nettest] FAIL  the real explosions: the joiner reported nothing it heard")
		return 1
	if int(mine[0]) == 0 and int(mine[2]) == 0:
		print("[nettest] SKIP  the real explosions: nothing went off or fired on the host (--nettest-blasts stages some)")
		return 0


	var ok: = int(theirs[0]) >= int(mine[0]) * 0.75 - 2 and int(theirs[2]) >= int(mine[2]) * 0.75 - 2\
	and int(theirs[1]) >= int(mine[1]) * 0.6 - 2 and int(theirs[3]) >= int(mine[3]) * 0.6 - 1
	if stage:
		ok = ok and int(mine[3]) >= STAGED / 2 and int(theirs[3]) >= 1 and int(theirs[1]) >= 1
	print("[nettest] %s  the real explosions: the joiner heard %d blasts, %d whistles, %d reports, %d mortar bombs told from grenades; the host %d, %d, %d, %d%s" % [
		"PASS" if ok else "FAIL", int(theirs[0]), int(theirs[1]), int(theirs[2]), int(theirs[3]), 
		int(mine[0]), int(mine[1]), int(mine[2]), int(mine[3]), 
		"" if ok else " (the joiner's bank: %s)" % str(last.get("blast_state", "?"))])
	return 0 if ok else 1



func _heard() -> Array:
	var a = game.get("audio")
	if a == null or a.gunfire == null or a.gunfire.blast == null:
		return [0, 0, 0, 0]
	var t: Dictionary = a.gunfire.blast.total
	return [int(t["blast"]), int(t["whistle"]), int(t["report"]), int(t["mortar"])]
