class_name GeneralLeagueBoard
extends CanvasLayer


















const PARTS: = preload("res://scripts/ui/sim_lab_page.gd")
const ROSTER: = preload("res://scripts/logistics/general_roster.gd")
const LEARN: = "res://scripts/modes/general_learn.gd"
const PANE: = "res://scripts/ui/general_league_pane.gd"
const SELF: = "res://scripts/ui/general_league_board.gd"

const LAYER: = 43
const W: = 1080.0
const HEADS: = ["", "GENERAL", "PLAYED", "WON", "LEVEL", "LOST", "POINTS", "SCORE", "LAST FIVE", "AGAINST THE DEFAULT"]
const READ_EVERY: = 10.0

const COL_W: = 102.0

static var live: Node = null

var lab = null
var face: = 0
var pane: Control = null
var col: VBoxContainer = null
var _face_b: Array = []
var _sub: Label = null
var _table: VBoxContainer = null
var _cmp: VBoxContainer = null
var _learn: VBoxContainer = null
var _t: = 0.0



static func open_for(l, f: = 0) -> Node:
	if live != null and is_instance_valid(live):
		live.call("set_face", f)
		return live
	var b: Node = load(SELF).new()
	b.name = "GeneralLeagueBoard"
	b.set("lab", l)
	b.set("face", f)
	(l as Node).add_child(b)
	return b


func _ready() -> void :
	live = self
	layer = LAYER
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim: = ColorRect.new()
	dim.name = "Dim"
	dim.color = Color(0.0, 0.0, 0.0, 0.5)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect( func(e: InputEvent) -> void :
		var mb: = e as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			close())
	add_child(dim)
	pane = _Glass.new()
	pane.name = "GeneralLeagueBoardPane"
	add_child(pane)

	ScreenFit.allow_over(pane, "the league's board, opened over the lab's page by its own tile; the page is dimmed behind it")
	ScreenFit.allow_over(dim, "the dimming behind the league's board")
	col = VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	col.position = Vector2(18.0, 14.0)
	pane.add_child(col)
	var cap: = _label(col, 10, HudLook.FAINT_INK, 600, 2.4)
	cap.text = "SIMULATION LAB  ·  SKIRMISH"
	var head: = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	col.add_child(head)
	var title: = _label(head, 22, Color.WHITE, 740, 0.5)
	title.text = "THE GENERALS' LEAGUE"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for i in 3:
		var b: Button = PARTS._Tile.new()
		b.text = ["THE TABLE", "THE GENERALS COMPARED", "WHAT IT HAS LEARNED"][i]
		b.call("wear")
		b.pressed.connect( func() -> void : set_face(i))
		head.add_child(b)
		_face_b.append(b)
	var x: Button = PARTS._Tile.new()
	x.name = "BoardClose"
	x.set("key", "ESC")
	x.text = "CLOSE"
	x.call("wear")
	x.pressed.connect(close)
	head.add_child(x)
	_sub = _label(col, 12, HudLook.QUIET_INK, 450, 0.0, true)
	_table = VBoxContainer.new()
	_table.name = "BoardTable"
	_table.add_theme_constant_override("separation", 6)
	col.add_child(_table)
	_cmp = VBoxContainer.new()
	_cmp.name = "BoardCompared"
	_cmp.add_theme_constant_override("separation", 6)
	col.add_child(_cmp)
	_learn = VBoxContainer.new()
	_learn.name = "BoardLearned"
	_learn.add_theme_constant_override("separation", 4)
	col.add_child(_learn)
	get_viewport().size_changed.connect(_fill)
	set_face(face)


func _exit_tree() -> void :
	if live == self:
		live = null


func _width() -> float:
	return minf(W, get_viewport().get_visible_rect().size.x - 60.0)


func _label(parent: Node, px: int, ink: Color, weight: = 450, track: = 0.0, wrap: = false) -> Label:
	var l: = Label.new()
	l.add_theme_font_override("font", MenuStyle.font(weight, px, track))
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", ink)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(_width() - 36.0, 0.0)
	parent.add_child(l)
	return l


func set_face(f: int) -> void :
	face = clampi(f, 0, 2)
	for i in _face_b.size():
		(_face_b[i] as Button).call("set_lit", i == face)
	_fill()


func close() -> void :
	if live == self:
		live = null
	queue_free()


func _input(e: InputEvent) -> void :
	var k: = e as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()


func _process(delta: float) -> void :
	_t += delta
	if _t >= READ_EVERY and face == 0:
		_fill()


func _clear(box: Node) -> void :
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()



func _fill() -> void :
	_t = 0.0
	if pane == null or not is_inside_tree() or lab == null or lab.league == null:
		return
	_table.visible = face == 0
	_cmp.visible = face == 1
	_learn.visible = face == 2
	if face == 0:
		_fill_table()
	elif face == 1:
		_fill_compared()
	else:
		_fill_learned()
	_place.call_deferred()


func _name(id: String) -> String:
	return String(ROSTER.ROSTER[id].name) if ROSTER.ROSTER.has(id) else id.to_upper()


func _fill_table() -> void :
	_clear(_table)
	var lg = lab.league
	var learn = load(LEARN)
	var legs: Array = learn.legs_of(lg.records())
	var t: Dictionary = learn.table(legs, ROSTER.ids())
	var firsts: Array = []
	for l: Dictionary in legs:
		firsts.append(float((l.score as Array)[0]))
	var seat: Array = learn.mean_se(firsts)
	_sub.text = "Every general meets every other twice on EASTERN FRONT VILLAGE, the second time with the seats swapped. %d league matches played, %d pairings met from both seats.%s" % [
		int(t.legs), int(t.pairs), 
		("  The side that sits first has scored %.2f a match so far: that is why a pairing counts only from both seats." % float(seat[0])) if int(seat[2]) >= 4 else ""]
	var grid: = GridContainer.new()
	grid.columns = HEADS.size()
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 5)
	_table.add_child(grid)
	for i in HEADS.size():
		var h: = _label(grid, 9, HudLook.FAINT_INK, 600, 1.8)
		h.text = String(HEADS[i])
		if i >= 2 and i <= 7:
			h.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var place: = 0
	for r: Dictionary in t.rows:
		var played: = int(r.played)
		var on: bool = played > 0
		if on:
			place += 1
		var ink: Color = (HudLook.GOLD if place == 1 else Color.WHITE) if on else Color(1.0, 1.0, 1.0, 0.38)
		var vd: Dictionary = r.get("vs_default", {})
		var against: = "-"
		if String(r.id) == "default":
			against = "he is the default"
		elif int(vd.get("n", 0)) > 0:
			against = "%s (%+.2f a match over %d pairing%s)" % [_call_words(String(vd["call"])), float(vd.mean), int(vd.n), "" if int(vd.n) == 1 else "s"]
		elif on:
			against = "second meeting to come"
		var cells: = [str(place) if on else "", _name(String(r.id)), str(played) if on else "-", str(int(r.get("w", 0))) if on else "-", 
			str(int(r.get("d", 0))) if on else "-", str(int(r.get("l", 0))) if on else "-", str(int(r.get("pts", 0))) if on else "-", 
			("%.2f" % float(r.score)) if on else "-", " ".join(String(r.get("form", "")).split("")) if on else "not played yet", against]
		for i in cells.size():
			var c: = _label(grid, 14 if i == 1 else 13, ink if i <= 1 or i == 6 or i == 7 else (Color(1.0, 1.0, 1.0, 0.86) if on else ink), 
				680 if i == 1 or i == 6 else 500, 0.5 if i == 1 else 0.2)
			c.text = String(cells[i])
			if i >= 2 and i <= 7:
				c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				c.custom_minimum_size = Vector2(46.0, 0.0)
	var note: = _label(_table, 11, HudLook.FAINT_INK, 450, 0.0, true)
	note.text = "A match is WON when a general beat the other outright or ended clearly ahead (0.55 of the score or more), LOST at 0.45 or less, LEVEL between. Three points a win, one a level match. The table is ranked by average score, and a few matches say little: every general is the default with some of his own numbers changed, on the same bank, the same men and the same fog."
	var two: = HBoxContainer.new()
	two.add_theme_constant_override("separation", 28)
	_table.add_child(two)
	var half: float = (_width() - 36.0 - 28.0) * 0.5
	var left: = VBoxContainer.new()
	left.add_theme_constant_override("separation", 3)
	left.custom_minimum_size = Vector2(half * 1.16, 0.0)
	two.add_child(left)
	var right: = VBoxContainer.new()
	right.add_theme_constant_override("separation", 3)
	right.custom_minimum_size = Vector2(half * 0.84, 0.0)
	two.add_child(right)
	var lh: = _label(left, 10, PARTS.SECTION_INK, 620, 2.2)
	lh.text = "LAST RESULTS"
	var res: Array = lg.results(7)
	if res.is_empty():
		var none: = _label(left, 12, HudLook.FAINT_INK, 450)
		none.text = "No league match has ended yet."
	for r: Dictionary in res:
		var a: = _name(String(r.a))
		var b: = _name(String(r.b))
		var line: = "%s  %.2f : %.2f  %s" % [a, float((r.first as Array)[0]), float((r.first as Array)[1]), b]
		var tail: = "second meeting to come"
		if not (r.second as Array).is_empty():
			line += "     seats swapped  %.2f : %.2f" % [float((r.second as Array)[0]), float((r.second as Array)[1])]
			var m: = float(r.margin)
			tail = "level over the two" if absf(m) < 0.02 else "%s by %.2f a match" % [a if m > 0.0 else b, absf(m)]
		var l1: = _label(left, 12, Color(1.0, 1.0, 1.0, 0.9), 520, 0.2)
		l1.text = line
		var l2: = _label(left, 11, HudLook.QUIET_INK, 450)
		l2.text = "    " + tail
	var rh: = _label(right, 10, PARTS.SECTION_INK, 620, 2.2)
	rh.text = "FIXTURES TO COME"
	for f: Array in lg.fixtures(8):
		var n: = int(f[2])
		var fl: = _label(right, 12, Color(1.0, 1.0, 1.0, 0.9), 520, 0.2)
		fl.text = "%s  against  %s" % [_name(String(f[0])), _name(String(f[1]))]
		var fs: = _label(right, 11, HudLook.QUIET_INK, 450)
		var back_due: bool = f.size() > 4 and int(f[4]) > 0
		var met_w: = "not met yet" if n == 0 else ("met once from both seats" if n == 1 else "met %d times from both seats" % n)
		if back_due:
			met_w = "first meeting played, the return with seats swapped to come" if n == 0 else met_w + ", and a return to come"
		fs.text = "    " + met_w



static func demo_records() -> Array:
	var out: Array = []
	var ids: Array = ROSTER.ids()
	var j: = 0
	for i in ids.size():
		for k in range(i + 1, ids.size()):
			var lead: = 0.03 * float(k - i) - 0.05
			for leg in 2:
				var a: = String(ids[i]) if leg == 0 else String(ids[k])
				var b: = String(ids[k]) if leg == 0 else String(ids[i])
				var s: = clampf(0.5 + 0.06 + (lead if leg == 0 else - lead), 0.05, 0.95)
				out.append({"outcome": "no winner", "when": "2026-11-26T10:%02d:%02d" % [j % 60, leg], 
					"league": {"j": j, "kind": "L", "leg": leg, "gen": 0, "lane": "w0", "ids": [a, b], 
						"names": [String(ROSTER.ROSTER[a].name), String(ROSTER.ROSTER[b].name)], "score": [s, 1.0 - s], "counts": true}})
			j += 1
	return out


static func _call_words(c: String) -> String:
	match c:
		"BEATS":
			return "BEATS HIM"
		"LOSES TO":
			return "LOSES TO HIM"
		"leaning ahead of":
			return "leaning ahead"
		"leaning behind":
			return "leaning behind"
		"level so far":
			return "level so far"
	return "too early to say"


func _fill_compared() -> void :
	_clear(_cmp)
	_sub.text = "Every general is the default with some of his own numbers changed, and nothing else. A row is a number; a general's own value is gold; a dot means he plays that number as the default does. Numbers nobody has changed are not listed."
	var ids: Array = ROSTER.ids()
	var his: = {}
	var keys: = {}
	for id: String in ids:
		var g: Dictionary = ROSTER.general(id)
		var mine: = {}
		for d: Dictionary in ROSTER.differs(g):
			mine[String(d.key)] = d.his
			keys[String(d.key)] = true
		his[id] = mine
		var says: = _label(_cmp, 12, Color(1.0, 1.0, 1.0, 0.9), 450, 0.0, true)
		says.text = "%s  ·  %s" % [String(g.name), String(g.says)]
	var scroll: = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var vp: Vector2 = get_viewport().get_visible_rect().size
	scroll.custom_minimum_size = Vector2(_width() - 36.0, clampf(vp.y - 400.0, 180.0, 470.0))
	_cmp.add_child(scroll)
	var grid: = GridContainer.new()
	grid.columns = ids.size() + 1
	grid.add_theme_constant_override("h_separation", 14)
	grid.add_theme_constant_override("v_separation", 4)
	scroll.add_child(grid)
	var first_w: float = _width() - 36.0 - 16.0 - float(ids.size()) * (COL_W + 14.0)
	var h0: = _label(grid, 9, HudLook.FAINT_INK, 600, 1.8)
	h0.text = "THE NUMBER"
	h0.custom_minimum_size = Vector2(first_w, 0.0)
	for id: String in ids:
		var h: = _label(grid, 9, HudLook.GOLD if id != "default" else Color.WHITE, 640, 0.6)
		h.text = String(_name(id)).trim_prefix("THE ")
		h.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		h.custom_minimum_size = Vector2(COL_W, 0.0)
	var val = load(PANE)
	for k: String in ROSTER.GENES:
		if not keys.has(k):
			continue
		var w: = _label(grid, 12, HudLook.QUIET_INK, 450)
		w.text = String(ROSTER.GENES[k].says)
		w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		w.custom_minimum_size = Vector2(first_w, 0.0)
		for id: String in ids:
			var own: bool = (his[id] as Dictionary).has(k)
			var c: = _label(grid, 13, HudLook.GOLD if own else (Color.WHITE if id == "default" else Color(1.0, 1.0, 1.0, 0.3)), 620 if own else 450)
			c.text = String(val._val((his[id] as Dictionary)[k])) if own else (String(val._val(ROSTER.default_of(k))) if id == "default" else "·")
			c.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			c.custom_minimum_size = Vector2(COL_W, 0.0)





func _fill_learned() -> void :
	_clear(_learn)
	var lg = lab.league
	var learn = load(LEARN)
	var st: Dictionary = learn.digest(lg.view(), lg.records())
	var tr: Dictionary = st.get("trials", {})
	var ch: Dictionary = st.get("challenge", {})
	_sub.text = "How it learns. Between the fixtures the league plays learning matches: two variants of the champion, each with a coin's choice of his numbers moved one step down or up. Only those can say what a number is worth, because only there was it dealt by a coin. After %d learning matches it builds a challenger from the five steps that lean most toward winning, and plays him against the champion from both seats. He becomes the champion only by beating him clearly. The champion never becomes the general in the game by himself: that happens only when RBGames says so." % int(learn.TRIALS_FIRST)
	var legs: = int(tr.get("legs", 0))
	var how: = _label(_learn, 14, HudLook.GOLD, 640, 0.4, true)
	if String(ch.get("id", "")) != "":
		how.text = "It has a challenger, and he is playing the champion: %d of his pairings played so far." % int((ch.get("pairs", {}) as Dictionary).get("n", 0))
	elif legs < int(learn.TRIALS_FIRST):
		how.text = "It is learning: %d of the %d learning matches it needs before its first challenger have been played." % [legs, int(learn.TRIALS_FIRST)]
	else:
		how.text = "It is learning: %d learning matches played, and no step leans far enough yet to build a challenger from." % legs
	var on: = false
	for ln: String in String(learn.page(st)).split("\n"):
		if ln.begins_with("WHAT THE TRIALS SAY"):
			on = true
		if not on or ln.strip_edges() == "":
			continue
		var head: bool = not ln.begins_with(" ")
		var l: = _label(_learn, 10 if head else 12, PARTS.SECTION_INK if head else Color(1.0, 1.0, 1.0, 0.88), 620 if head else 450, 2.0 if head else 0.0, true)
		l.text = ln.strip_edges()



func _place() -> void :
	if pane == null or not is_inside_tree():
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	col.custom_minimum_size = Vector2(_width() - 36.0, 0.0)
	col.size = Vector2.ZERO
	var s: Vector2 = col.get_combined_minimum_size() + Vector2(36.0, 30.0)
	s.x = minf(s.x, vp.x - 24.0)
	s.y = minf(s.y, vp.y - 24.0)
	ScreenFit.resize(pane, s)
	pane.position = ((vp - s) * 0.5).floor()
	col.size = s - Vector2(36.0, 30.0)
	pane.queue_redraw()



class _Glass:
	extends Control

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP

	func _draw() -> void :
		HudLook.pane(self, Rect2(Vector2.ZERO, size), 1.9)
