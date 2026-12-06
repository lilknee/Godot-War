class_name NetUnitMarks
extends NetPart



































static var stage: = UserArgs.args.has("--nettest-marks")

const UNIT_FIGURES: = preload("res://scripts/ui/unit_figures.gd")
const UNIT_MARKS: = preload("res://scripts/ui/unit_marks.gd")

var _staged: = false
var _made: Array = []


var _glue: Node = null
var _gap_most: = 0.0
var _gap_n: = 0
var _gap_over: = 0
var _gap_who: = ""
var _went: = 0.0

var _ui_reports: = 0
var _ui: = {}

var _host_ui: = -1




var _defaults_set: = false


func _test_defaults() -> void :
	if _defaults_set or game == null:
		return
	_defaults_set = true
	game.soldier_ui = true
	game.unit_markers = UnitBadge.Markers.ALL



class _Glue:
	extends Node
	var part

	func _ready() -> void :
		process_priority = (1 << 20) + 64

	func _process(_delta: float) -> void :
		if part != null:
			part._glue_frame()


func client_physics(_rt: int) -> void :
	if ng != null and ng._test_child:
		_test_defaults()
	if stage and _glue == null and game != null:
		_glue = _Glue.new()
		_glue.part = self
		game.add_child(_glue)



func _glue_frame() -> void :
	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl):
		return
	var marks = cl.get("_unit_marks")
	if marks == null or not is_instance_valid(marks):
		return


	if not marks.live():
		return
	var cam: Camera3D = game.view_camera()
	if cam == null:
		return
	for id in marks._nodes:
		var m = marks._nodes[id]
		if not m.on_screen or (m.slip as Vector3) != Vector3.ZERO:
			continue
		var e: Dictionary = m.e
		var a: Vector3
		var hull = e.get("hull")
		if hull != null:
			if not is_instance_valid(hull):
				continue
			a = (hull as Node3D).get_global_transform_interpolated().origin + Vector3(0.0, UNIT_MARKS.LIFT_HULL, 0.0)
		else:
			var sum: = Vector3.ZERO
			var n: = 0
			for b in e.get("men", []):
				if b != null and is_instance_valid(b) and not b.dead:
					sum += (b as Node3D).get_global_transform_interpolated().origin
					n += 1
			if n == 0:
				continue


			if int(e.get("set", 0)) * 31 + n != int(m.set_sig):
				continue
			a = sum / float(n) + Vector3(0.0, UNIT_MARKS.LIFT_MEN, 0.0)
		var gap: float = ((m.at as Vector2) - cam.unproject_position(a)).length()
		var step: float = ((m.cur as Vector3) - (m.prev as Vector3)).length()
		_gap_n += 1
		if gap > 1.0:
			_gap_over += 1
		if gap > _gap_most:
			_gap_most = gap
			_gap_who = "%s, %.2f m a tick, %.2f through it, zoom %.0f" % [
				"a hull" if hull != null else "a squad of %d" % (e.get("men", []) as Array).size(), step, 
				Engine.get_physics_interpolation_fraction(), cam.size]
		_went = maxf(_went, step)


func host_physics(_delta: float) -> void :
	if ng != null and ng._test_s > 0.0:
		_test_defaults()
	if _host_ui < 0 and game != null:
		_host_ui = 1 if bool(game.get("soldier_ui")) else 0
	if not stage:
		return
	if _staged:
		for sq in _made:
			if not is_instance_valid(sq):
				continue
			for m in sq.alive():
				if m.body != null and is_instance_valid(m.body):
					m.body.hp = maxf(m.body.hp, 100000.0)
		return
	if ng._test_reports < 1 or game.get("command") == null:
		return
	_staged = true
	var team: int = _joiner_team()
	var home: Vector3 = game._home(team)
	var said: = PackedStringArray()
	var k: = 0
	for tool in [CommandLayer.Tool.SQ_SUPPORT, CommandLayer.Tool.SQ_RECON, CommandLayer.Tool.SQ_RIFLES]:
		if not game.has_method("spawn_squad_card"):
			break
		var before: int = game.squads.size()
		game.spawn_squad_card(team, home + Vector3(7.0 * float(k) - 7.0, 0.0, 10.0), tool)
		k += 1
		for i in range(before, game.squads.size()):
			var sq = game.squads[i]
			if is_instance_valid(sq) and sq.team == team and not _made.has(sq):
				_made.append(sq)
				said.append("%s (%d men)" % [String(UNIT_FIGURES.of_squad(sq, _bodies(sq))), sq.alive().size()])
	print("[nettest] host: unit marks: bought for side %d on their cards: %s" % [team, ", ".join(said)])



func _joiner_team() -> int:
	var cl = game.get("command")
	var mine: int = int(cl.team) if cl != null and is_instance_valid(cl) else 0
	return 1 - mine if UserArgs.args.has("--versus") else mine


func _bodies(sq) -> Array:
	var out: Array = []
	for m in sq.members:
		if not is_instance_valid(m):
			continue
		var b = m.body
		if b != null and is_instance_valid(b) and not b.dead and not b.surrendered and b.carrier == null:
			out.append(b)
	return out



func _key(sq) -> int:
	var low: = 0
	for m in sq.members:
		if not is_instance_valid(m) or m.body == null or not is_instance_valid(m.body):
			continue
		var id: int = ng.id_of(m.body)
		if id > 0 and (low == 0 or id < low):
			low = id
	return low


func test_report(r: Dictionary) -> void :
	var cl = game.get("command")
	if cl == null or not is_instance_valid(cl):
		return
	var marks = cl.get("_unit_marks")
	var roster = cl.get("_unit_roster")
	if marks == null or not is_instance_valid(marks):
		r["unit_marks"] = {"up": false}
		return
	marks._refresh()

	_ui_reports += 1
	if _ui_reports == 6:
		_ui["on_live"] = marks.live()
		_ui["on_shown"] = int(marks.shown)
		_ui["was"] = bool(game.get("soldier_ui"))
		_ui["mk"] = int(game.get("unit_markers"))
		game.soldier_ui = false
	elif _ui_reports == 7:
		_ui["off_live"] = marks.live()
		_ui["off_shown"] = int(marks.shown)
		game.soldier_ui = bool(_ui.get("was", true))
		_ui["done"] = true
	var figs: = {}
	for e in marks.ours:
		var sq = e.get("sq")
		if sq != null and is_instance_valid(sq):
			var k: = _key(sq)
			if k > 0:
				figs[k] = String(e.fig)
	r["unit_marks"] = {"up": true, "n": marks.ours.size(), "figs": figs, "team": int(cl.team), 
		"list": roster.entries().size() if roster != null and is_instance_valid(roster) else -1, 
		"gap": _gap_most, "gap_n": _gap_n, "gap_over": _gap_over, "gap_who": _gap_who, "went": _went, 
		"ui": _ui.duplicate()}


func test_finish(last: Dictionary) -> int:
	if not UNIT_MARKS.on:
		print("[nettest] SKIP  UNIT MARKS: off (--oldunitmarks)")
		return 0
	var j: Dictionary = last.get("unit_marks", {})
	var fails: = 0
	var up: bool = bool(j.get("up", false)) and int(j.get("n", 0)) > 0 and int(j.get("list", -1)) > 0
	print("[nettest] %s  UNIT MARKS: the joiner's marks and list are up (%d marks of its side, %d in its list)" % [
		"PASS" if up else "FAIL", int(j.get("n", 0)), int(j.get("list", -1))])
	if not up:
		fails += 1
	var theirs: Dictionary = j.get("figs", {})
	var team: = int(j.get("team", 0))
	var same: = 0
	var wrong: = PackedStringArray()
	var spade: = ""
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != team:
			continue
		var men: = _bodies(sq)
		if men.is_empty():
			continue
		var k: = _key(sq)

		var got = theirs.get(k, theirs.get(str(k), theirs.get(float(k))))
		if got == null:
			continue
		var want: = String(UNIT_FIGURES.of_squad(sq, men))
		if String(got) == want:
			same += 1
		else:
			wrong.append("%s on the joiner, %s on the host" % [String(got), want])
		if _made.has(sq) and sq.has_meta(&"card") and int(sq.get_meta(&"card")) == SquadCards.SUPPORT_CARD:
			spade = String(got)
	var ok: = wrong.is_empty() and same > 0 and ( not stage or spade == "support")
	print("[nettest] %s  UNIT MARKS: every squad's figure on the joiner's screen is the host's (%d the same%s%s)" % [
		"PASS" if ok else "FAIL", same, 
		(", the support squad bought on its card: %s" % (spade if spade != "" else "not seen")) if stage else "", 
		("; " + "; ".join(wrong)) if not wrong.is_empty() else ""])
	if not ok:
		fails += 1
	if stage:

		var gap: = float(j.get("gap", -1.0))
		var gap_n: = int(j.get("gap_n", 0))
		var went: = float(j.get("went", 0.0))
		if gap_n < 200 or went < 0.005:
			print("[nettest] SKIP  UNIT MARKS: a mark on its drawn unit on the joiner's screen: %d readings, the units went %.3f m a tick at most: nothing to read" % [gap_n, went])
		else:



			var glued: = int(j.get("gap_over", 0)) * 100 <= gap_n and gap <= 3.0
			print("[nettest] %s  UNIT MARKS: on the joiner's screen a mark stands on its drawn unit (%.3f px out at most over %d readings, %d of them over a pixel, a unit going up to %.2f m a tick; the worst: %s)" % [
				"PASS" if glued else "FAIL", gap, gap_n, int(j.get("gap_over", 0)), went, String(j.get("gap_who", "-"))])
			if not glued:
				fails += 1

	var ui: Dictionary = j.get("ui", {})
	var hcl = game.get("command")
	var hmarks = hcl.get("_unit_marks") if hcl != null and is_instance_valid(hcl) else null

	var host_same: bool = _host_ui < 0 or bool(game.get("soldier_ui")) == (_host_ui == 1)
	var host_up: bool = not bool(game.get("soldier_ui")) or int(game.get("unit_markers")) == UnitBadge.Markers.OFF\
	or (hmarks != null and is_instance_valid(hmarks) and hmarks.live())
	if not bool(ui.get("done", false)):
		print("[nettest] SKIP  UNIT UI: the joiner did not report seven times")
	elif not bool(ui.get("was", true)) or int(ui.get("mk", UnitBadge.Markers.ALL)) == UnitBadge.Markers.OFF:
		print("[nettest] SKIP  UNIT UI: the joiner started with its UNIT UI or UNIT MARKERS off (its display.cfg): nothing to hide")
	else:
		var ui_ok: bool = bool(ui.get("on_live", false)) and not bool(ui.get("off_live", true))\
		and int(ui.get("off_shown", -1)) == 0 and host_same and host_up
		print("[nettest] %s  UNIT UI: the joiner's own switch hides the marks on its screen (%d up with it on, %d with it off), the host's screen keeps its own%s" % [
			"PASS" if ui_ok else "FAIL", int(ui.get("on_shown", -1)), int(ui.get("off_shown", -1)), 
			"" if host_same and host_up else " -- NOT: the host's changed with it"])
		if not ui_ok:
			fails += 1
	return fails
