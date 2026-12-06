class_name GeneralMindPane
extends RefCounted














const NOW_MAX: = 14
const NUM_MAX: = 10
const LOG_MAX: = 14

var page = null
var lab = null
var box: VBoxContainer = null
var _sides: HFlowContainer = null
var _side_b: = {}
var _sides_sig: = ""
var _who: Label = null
var _now_head: Array = []
var _now_text: Array = []
var _num: Array = []
var _logl: Array = []
var _log_none: Label = null


func _init(p, l) -> void :
	page = p
	lab = l



func build(list: VBoxContainer) -> void :
	box = VBoxContainer.new()
	box.name = "SkirmishLabThinking"
	box.add_theme_constant_override("separation", 3)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_child(box)
	var note: Label = page._label(box, 11, HudLook.FAINT_INK, 450, 0.0, true)
	note.text = "What a general holds in his head, read from him as the match runs. Reading it changes nothing he does."
	_sides = page._flow(box)
	_who = page._label(box, 12, HudLook.GOLD, 600, 0.6, true)
	for _i in NOW_MAX:
		var h: Label = page._label(box, 10, page.SECTION_INK, 620, 2.2)
		var t: Label = page._label(box, 12, HudLook.QUIET_INK, 450, 0.0, true)
		h.visible = false
		t.visible = false
		_now_head.append(h)
		_now_text.append(t)
	page._section(box, "THE NUMBERS HE PLAYS BY")
	for _i in NUM_MAX:
		var n: Label = page._label(box, 11, HudLook.QUIET_INK, 450, 0.0, true)
		n.visible = false
		_num.append(n)
	page._section(box, "HIS LOG")
	_log_none = page._label(box, 11, HudLook.FAINT_INK, 450, 0.0, true)
	_log_none.text = "Nothing has changed his mind yet."
	for _i in LOG_MAX:
		var l: Label = page._label(box, 11, HudLook.QUIET_INK, 450, 0.0, true)
		l.visible = false
		_logl.append(l)
	box.visible = false



func _team(rows: Array) -> int:
	var t: int = int(lab.mind_team)
	for r: Dictionary in rows:
		if int(r.team) == t:
			return t
	return int((rows[0] as Dictionary).team) if not rows.is_empty() else -1


func _pick(t: int) -> void :
	lab.set_mind_team(t)
	page._t = 1.0


func refresh() -> void :
	if box == null or not box.visible:
		return
	var rows: Array = lab.side_rows()

	var sig: = ""
	for r: Dictionary in rows:
		sig += "%d:%s " % [int(r.team), String(r.name)]
	if sig != _sides_sig:
		_sides_sig = sig
		for b in _side_b.values():
			(b as Node).queue_free()
		_side_b.clear()
		for r: Dictionary in rows:
			var t: = int(r.team)
			_side_b[t] = page._tile(_sides, String(r.name), func() -> void : _pick(t), "", 
				"Show what %s's general is thinking." % String(r.name))
	var team: int = _team(rows)
	for t: int in _side_b:
		(_side_b[t] as Button).call("set_lit", t == team)
	var mind = lab.mind
	var snap: Dictionary = mind.snapshot(team) if mind != null and team >= 0 else {}
	if snap.is_empty():
		_who.text = "No general to read yet: his thinking shows once a match is running."
		for i in NOW_MAX:
			(_now_head[i] as Label).visible = false
			(_now_text[i] as Label).visible = false
		for l in _num:
			(l as Label).visible = false
		for l in _logl:
			(l as Label).visible = false
		_log_none.visible = false
		return
	_who.text = "%s'S GENERAL" % PlayLog.side(team)
	if lab.get("league") != null and String(lab.league.who(team)) != "":
		_who.text += "  ·  " + String(lab.league.who(team))
	var now: Array = snap.get("now", [])
	for i in NOW_MAX:
		var on: bool = i < now.size()
		(_now_head[i] as Label).visible = on
		(_now_text[i] as Label).visible = on
		if on:
			var d: Dictionary = now[i]
			(_now_head[i] as Label).text = String(d.get("head", ""))
			(_now_text[i] as Label).text = String(d.get("text", ""))
	var numbers: Array = snap.get("numbers", [])
	for i in NUM_MAX:
		var on2: bool = i < numbers.size()
		(_num[i] as Label).visible = on2
		if on2:
			var pair: Array = numbers[i]
			(_num[i] as Label).text = "%s: %s" % [String(pair[0]), String(pair[1])]
	var lines: Array = snap.get("log", [])
	_log_none.visible = lines.is_empty()
	for i in LOG_MAX:
		var on3: bool = i < lines.size()
		(_logl[i] as Label).visible = on3
		if on3:
			var e: Dictionary = lines[i]
			(_logl[i] as Label).text = "%s   %s" % [_clock_words(float(e.get("m", 0.0))), String(e.get("text", ""))]




static func _clock_words(secs: float) -> String:
	var s: int = maxi(int(secs), 0)
	@warning_ignore("integer_division")
	return "%d:%02d" % [s / 60, s % 60]
