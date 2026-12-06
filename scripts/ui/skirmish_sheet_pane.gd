class_name SkirmishSheetPane
extends RefCounted











const SHEET: = preload("res://scripts/modes/skirmish_sheet.gd")
const SUBS: = [["", "BASES AND LORRIES"], ["shed", "BUILDINGS"], ["unit", "UNITS"]]
const VERSIONS_SHOWN: = 6

var page = null
var lab = null
var box: VBoxContainer = null
var rows: = {}
var reset_b = null
var versions_row: HFlowContainer = null
var version_b: = {}
var _versions_sig: = ""


func _init(p, l) -> void :
	page = p
	lab = l



func build(list: VBoxContainer) -> void :
	box = VBoxContainer.new()
	box.name = "SkirmishLabNumbers"
	box.add_theme_constant_override("separation", 4)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_child(box)
	var all: Array = SHEET.rows()
	var note: Label = page._label(box, 11, HudLook.FAINT_INK, 450, 0.0, true)
	if all.is_empty():
		note.text = "No number is offered in this build: each one is shown only once it has been proved to do what its name says, and this build carries no proof."
		return
	note.text = "Each number here was proved: it was moved and what its name says was measured. LIVE bites at once, in the match on the screen. NEXT waits for the next match."
	var top: HFlowContainer = page._flow(box)
	reset_b = page._tile(top, "RESET", func() -> void : _reset(), "", "Every number back to the game's own.")
	versions_row = page._flow(box)
	for g: Array in SHEET.GROUPS:
		var mine: Array = []
		for r: Dictionary in all:
			if String(r.group) == String(g[0]):
				mine.append(r)
		if mine.is_empty():
			continue
		page._section(box, String(g[1]))
		if String(g[0]) != "prices":
			for r: Dictionary in mine:
				_row(r)
			continue
		for sub: Array in SUBS:
			var part: Array = []
			for r: Dictionary in mine:
				if String(r.sub) == String(sub[0]):
					part.append(r)
			if part.is_empty():
				continue
			var cap: Label = page._label(box, 9, HudLook.FAINT_INK, 600, 1.8)
			cap.text = String(sub[1])
			for r: Dictionary in part:
				_row(r)


func _row(r: Dictionary) -> void :
	var id: = String(r.id)
	var live: bool = bool(r.live)
	var panel: = PanelContainer.new()
	var sb: StyleBoxFlat = HudLook.tile_box(HudLook.PLAIN).duplicate()
	sb.content_margin_left = 10.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 5.0
	panel.add_theme_stylebox_override("panel", sb)
	var tip: = "%s\n%s" % [String(r.what), "LIVE: a change bites at once, in the match on the screen." if live
		else "NEXT MATCH: a match reads it once as it is built, so a change waits for the next match."]
	var how: = String((SHEET.proved().get("proved", {}) as Dictionary).get(id, ""))
	if how != "":
		tip += "\nProved: %s." % how
	panel.tooltip_text = tip
	box.add_child(panel)
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	panel.add_child(row)
	var nm: Label = page._label(row, 11, Color(1.0, 1.0, 1.0, 0.9), 520, 0.5)
	nm.text = String(r.word)
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.clip_text = true
	var s: HSlider = page._slider(float(r.lo), float(r.hi), float(r.step))
	s.value = SHEET.own(id)
	s.custom_minimum_size = Vector2(96.0, 0.0)
	s.tooltip_text = tip
	s.value_changed.connect( func(v: float) -> void : _moved(id, v))
	row.add_child(s)
	var vl: Label = page._label(row, 11, Color.WHITE, 600, 0.2)
	vl.custom_minimum_size = Vector2(40.0, 0.0)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var tag: Label = page._label(row, 9, HudLook.FAINT_INK, 620, 1.2)
	tag.text = "LIVE" if live else "NEXT"
	tag.custom_minimum_size = Vector2(30.0, 0.0)
	rows[id] = {"s": s, "v": vl, "tag": tag, "step": float(r.step), "whole": bool(r.whole), "moved": false}


func _moved(id: String, v: float) -> void :
	lab.set_number(id, v)
	page._t = 1.0


func _reset() -> void :
	lab.reset_numbers()
	page._t = 1.0


func _load(n: int) -> void :
	lab.load_version(n)
	page._t = 1.0


func moved_count() -> int:
	return (lab.numbers as Dictionary).size()



func refresh() -> void :
	if box == null or rows.is_empty():
		return
	var numbers: Dictionary = lab.numbers
	for id: String in rows:
		var row: Dictionary = rows[id]
		var moved: bool = numbers.has(id)
		var v: float = float(numbers.get(id, SHEET.own(id)))
		(row.s as HSlider).set_value_no_signal(v)
		var l: Label = row.v
		l.text = ("%d" % int(round(v))) if bool(row.whole) else page._num(v, float(row.step))
		if moved != bool(row.moved):
			row.moved = moved
			page._slider_ink(row.s, moved)
			l.add_theme_color_override("font_color", HudLook.GOLD if moved else Color.WHITE)
	if reset_b != null:
		reset_b.disabled = numbers.is_empty()

	var vs: Array = lab.version_list()
	var sig: = "%s|%d" % [JSON.stringify(vs), int(lab.version_now())]
	if sig == _versions_sig:
		return
	_versions_sig = sig
	for ch in versions_row.get_children():
		ch.queue_free()
	version_b = {}
	var from: int = maxi(vs.size() - VERSIONS_SHOWN, 0)
	for i in range(from, vs.size()):
		var e: Dictionary = vs[i]
		var n: = int(e.n)
		var words: = "The game's own numbers." if (e.numbers as Dictionary).is_empty() else "%d number%s moved." % [
			(e.numbers as Dictionary).size(), "" if (e.numbers as Dictionary).size() == 1 else "s"]
		var b = page._tile(versions_row, "VERSION %d" % n, func() -> void : _load(n), "", 
			"%s Pressed, they are the lab's numbers again." % words)
		b.set_lit(n == int(lab.version_now()))
		version_b[n] = b
