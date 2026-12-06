class_name GeneralMatchPick
extends RefCounted




















const ROSTER: = preload("res://scripts/logistics/general_roster.gd")
const BOARD: = "res://scripts/ui/general_league_board.gd"

var page = null
var lab = null
var box: VBoxContainer = null
var _mode_b: = {}
var _says: Label = null
var _pick_box: VBoxContainer = null
var _side_b: Array = [{}, {}]
var _now: Label = null
var _fix: = ""
var _fix_t: = -100000


func _init(p, l) -> void :
	page = p
	lab = l



static func short(id: String) -> String:
	return String(ROSTER.ROSTER[id].name).trim_prefix("THE ") if ROSTER.ROSTER.has(id) else id.to_upper()


func build(list: VBoxContainer) -> void :
	box = VBoxContainer.new()
	box.name = "SkirmishLabWhoPlays"
	box.add_theme_constant_override("separation", 3)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_child(box)
	page._section(box, "WHO PLAYS")
	var row: HFlowContainer = page._flow(box)
	_mode_b["off"] = page._tile(row, "DEFAULT V DEFAULT", func() -> void : _mode("off"), "", 
		"The lab as it always was: the default general on both sides.")
	_mode_b["pick"] = page._tile(row, "YOUR MATCH-UP", func() -> void : _mode("pick"), "", 
		"You say which general plays each side.")
	_mode_b["league"] = page._tile(row, "THE LEAGUE", func() -> void : _mode("league"), "", 
		"The league's fixtures: every general meets every other, twice, with the seats swapped.")
	_says = page._label(box, 11, HudLook.QUIET_INK, 450, 0.0, true)
	_pick_box = VBoxContainer.new()
	_pick_box.add_theme_constant_override("separation", 3)
	_pick_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(_pick_box)
	for side in 2:
		var h: Label = page._label(_pick_box, 10, HudLook.FAINT_INK, 600, 1.8)
		h.text = "FIRST SIDE" if side == 0 else "SECOND SIDE"
		var f: HFlowContainer = page._flow(_pick_box)
		for id: String in ROSTER.pick_ids():
			(_side_b[side] as Dictionary)[id] = page._tile(f, short(id), func() -> void : _choose(side, id), "", 
				String(ROSTER.ROSTER[id].says))
	var row2: HFlowContainer = page._flow(box)
	page._tile(row2, "PLAY IT NOW", func() -> void : _play_now(), "", 
		"Give up the match on the screen and start one with this choice.")
	page._tile(row2, "THE LEAGUE TABLE", func() -> void : _board(0), "", 
		"The league as a table: played, won, level, lost, points, the last results and the fixtures to come.")
	page._tile(row2, "COMPARE THE GENERALS", func() -> void : _board(1), "", 
		"Every general side by side, number by number: what each does differently from the default.")
	_now = page._label(box, 12, HudLook.GOLD, 600, 0.4, true)


func _mode(m: String) -> void :
	var lg = lab.league
	if lg == null:
		return
	lg.set_mode(m)
	_fix_t = -100000

	if m == "league":
		_board(0)
	page._t = 1.0


func _choose(side: int, id: String) -> void :
	var lg = lab.league
	if lg == null:
		return
	lg.set_pick(side, id)
	if String(lg.mode) != "pick":
		lg.set_mode("pick")
	page._t = 1.0


func _play_now() -> void :
	lab.skip()
	page._t = 1.0


func _board(face: int) -> void :
	if ResourceLoader.exists(BOARD):
		load(BOARD).open_for(lab, face)


func refresh() -> void :
	if box == null or not box.is_visible_in_tree():
		return
	var lg = lab.league
	if lg == null:
		return
	var m: = String(lg.mode)
	for k: String in _mode_b:
		(_mode_b[k] as Button).call("set_lit", k == m)

	_pick_box.visible = true
	for side in 2:
		var want: = String(lg.first) if side == 0 else String(lg.second)
		for id: String in (_side_b[side] as Dictionary):
			((_side_b[side] as Dictionary)[id] as Button).call("set_lit", m == "pick" and id == want)
	match m:
		"pick":
			_says.text = "Every next match: %s against %s, on the maps of WHAT COMES ROUND. The same bank, the same men and the same fog for both." % [
				String(ROSTER.ROSTER[String(lg.first)].name), String(ROSTER.ROSTER[String(lg.second)].name)]
		"league":

			var now: = Time.get_ticks_msec()
			if now - _fix_t > 6000:
				_fix_t = now
				var fx: Array = lg.fixtures(1)
				_fix = ""
				if not fx.is_empty():
					_fix = "%s against %s" % [String(ROSTER.ROSTER[String((fx[0] as Array)[0])].name), String(ROSTER.ROSTER[String((fx[0] as Array)[1])].name)]
			_says.text = "The league deals every next match, the West against the East on EASTERN FRONT VILLAGE: fixtures between two generals (then the same two with their seats swapped), and learning matches between two variants of the champion, which is how it finds out what each number is worth.%s" % (
				("  The fixture met least so far: %s." % _fix) if _fix != "" else "")
		_:
			_says.text = "The lab plays the default general against himself, as it always has."

	var names: = PackedStringArray()
	if int(lab.state) == 3:
		for r: Dictionary in lab.side_rows():
			var w: = String((ROSTER.seated(int(r.team)) as Dictionary).get("name", "THE DEFAULT"))
			names.append("%s %s" % [String(r.name), w])
	_now.visible = not names.is_empty()
	_now.text = "ON THE SCREEN NOW:  " + "  against  ".join(names)
