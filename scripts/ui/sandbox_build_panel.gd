class_name SandboxBuildPanel
extends Control















const W: = 268.0
const PAD: = 16.0
const GAP: = 6.0
const TOP: = 84.0

const CARD_ASPECT: = 424.0 / 512.0
const SWITCH_H: = 34.0
const REFRESH_S: = 0.2

var build: SandboxBuild = null
var _cards: Array = []
var _tools: Array = []
var _faction: = -1
var _team: = -1
var _cols: = 3
var _switch_rect: = Rect2()
var _cards_y: = 0.0
var _name_y: = 0.0
var _hot: = ""
var _hover_tool: = -1
var _t: = 0.0

static var _head_font: Font = null


func _ready() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	Dossier.type()
	if _head_font == null:
		_head_font = MenuStyle.font(640, 14, 1.8)
	if AutoBattlerPage._shade == null:
		AutoBattlerPage._shade = AutoBattlerPage._corner_shade()
	position = Vector2(24.0, TOP)
	refresh()


func _cl():
	if build == null or build.game == null:
		return null
	var cl = build.game.command
	return cl if cl != null and is_instance_valid(cl) else null



func tools_now() -> Array:
	var out: Array = []
	var cl = _cl()
	if cl == null:
		return out
	for it: Dictionary in cl.ring_items():
		var t: = int(it.tool)
		if cl.unit_tool(t) or t == CommandLayer.Tool.AIRSTRIKE or t == CommandLayer.Tool.NUKE:
			continue
		out.append(t)
	return out



func refresh() -> void :
	var cl = _cl()
	if cl == null:
		return
	position.y = _top()
	var t: = int(cl.team)
	var f: = Game.faction_of(t)
	var list: = tools_now()
	if t != _team or f != _faction or list != _tools:
		_team = t
		_faction = f
		_tools = list
		_build()
	_layout()
	queue_redraw()
	for c in _cards:
		(c as Control).queue_redraw()



func tick(delta: float) -> void :
	_t -= delta
	if _t > 0.0:
		return
	_t = REFRESH_S
	refresh()


func _build() -> void :
	for c in _cards:
		remove_child(c)
		c.queue_free()
	_cards = []
	for t: int in _tools:
		var u: = _Card.new()
		u.panel = self
		u.tool = t
		var path: = RtsSidebar.card_path(t, _faction)
		u.tex = load(path) as Texture2D if path != "" and ResourceLoader.exists(path) else null
		add_child(u)
		_cards.append(u)



func _top() -> float:
	var g = build.game if build != null else null
	var po = g.get("perf_overlay") if g != null else null
	if po != null and is_instance_valid(po) and po.visible:
		var bg = po.get("_bg")
		if bg is Control and is_instance_valid(bg):
			return maxf(TOP, (bg as Control).get_global_rect().end.y + 10.0)
	return TOP


func _layout() -> void :
	_switch_rect = Rect2(PAD, 76.0, W - PAD * 2.0, SWITCH_H)
	_cards_y = _switch_rect.end.y + 52.0
	var vh: = 900.0
	var vp: = get_viewport()
	if vp != null:
		vh = vp.get_visible_rect().size.y

	var n: = maxi(_cards.size(), 1)
	for cols in [3, 4, 5]:
		_cols = cols
		var cw0: = floorf((W - PAD * 2.0 - GAP * (cols - 1)) / cols)
		var rows0: = ceili(n / float(cols))
		var foot: = position.y + _cards_y + rows0 * (roundf(cw0 * CARD_ASPECT) + GAP) - GAP + 44.0
		if foot <= vh - 12.0:
			break
	var cw: = floorf((W - PAD * 2.0 - GAP * (_cols - 1)) / _cols)
	var ch: = roundf(cw * CARD_ASPECT)
	for i in _cards.size():
		var u: Control = _cards[i]
		u.position = Vector2(PAD + (i % _cols) * (cw + GAP), _cards_y + (i / _cols) * (ch + GAP))
		u.size = Vector2(cw, ch)
	var rows: = ceili(_cards.size() / float(_cols))
	_name_y = _cards_y + rows * (ch + GAP) - GAP + 20.0
	size = Vector2(W, _name_y + 16.0)



func current() -> int:
	var cl = _cl()
	if cl == null or not bool(cl.build_mode):
		return -1
	return int(cl.tool)


func pick(t: int) -> void :
	var cl = _cl()
	if cl == null:
		return
	if current() == t:
		cl.cancel_build()
	else:
		cl._with_hand(Callable(cl, "_ring_chose"), [t])
	refresh()


func put_down() -> void :
	var cl = _cl()
	if cl != null and bool(cl.build_mode):
		cl.cancel_build()
	refresh()


func _draw() -> void :
	var cl = _cl()
	if cl == null:
		return
	var t: = int(cl.team)
	var accent: Color = Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()]
	Dossier.glass(self, Rect2(Vector2.ZERO, size), accent.lightened(0.15))
	var w: = Dossier.words(self, _head_font, Vector2(PAD, 30.0), "BUILD", 15, Dossier.INK)
	draw_rect(Rect2(PAD, 36.5, w, 2.0), accent)
	draw_rect(Rect2(PAD, 34.5, w, 6.0), Color(accent, 0.1))
	Dossier.words(self, Dossier.caps_font, Vector2(size.x - PAD, 30.0), 
		"FOR " + String(Game.TEAM_NAME[t % Game.TEAM_NAME.size()]), 9, Dossier.MUTE, true)
	var cur: = current()
	var line: = "pick one, then place it on the map"
	if cur >= 0:
		line = "place it on the map, right-click puts it away"
	Dossier.words(self, Dossier.body_font, Vector2(PAD, 60.0), 
		Dossier.fit(Dossier.body_font, line, 11, W - PAD * 2.0), 11, Dossier.MUTE)

	var on: = SandboxBuild.shown()
	var hot: = _hot == "switch" and not Net.puppet()
	var r: = _switch_rect
	Dossier.tab_glass(self, r, on or hot)
	if on:
		draw_rect(Rect2(r.position.x, r.position.y, r.size.x - 9.0, 1.0), Color(MenuStyle.ACCENT, 0.9))
	Dossier.words(self, Dossier.caps_font, Vector2(r.position.x + 10.0, r.position.y + 21.0), "INSTANT BUILD", 10, 
		Dossier.INK if on or hot else Dossier.DIM)
	Dossier.words(self, Dossier.caps_font, Vector2(r.end.x - 10.0, r.position.y + 21.0), 
		("ON" if on else "OFF") + ("  HOST" if Net.puppet() else ""), 10, 
		MenuStyle.ACCENT if on else Dossier.MUTE, true)
	var says: = "EVERYTHING YOU PLACE STANDS AT ONCE" if on else "YOUR MEN AND DIGGERS BUILD IT"
	Dossier.words(self, Dossier.caps_font, Vector2(PAD, r.end.y + 18.0), 
		Dossier.fit(Dossier.caps_font, says, 9, W - PAD * 2.0), 9, Dossier.MUTE)
	Dossier.words(self, Dossier.caps_font, Vector2(PAD, _cards_y - 9.0), "DEFENCES", 9, Dossier.FAINT)
	Dossier.words(self, Dossier.caps_font, Vector2(size.x - PAD, _cards_y - 9.0), "ALL FREE", 9, Dossier.MUTE, true)
	if _cards.is_empty():
		Dossier.words(self, Dossier.body_font, Vector2(PAD, _cards_y + 14.0), "nothing to build on this ground", 
			11, Dossier.FAINT)

	var shown: = _hover_tool if _hover_tool >= 0 else cur
	if shown >= 0:
		Dossier.words(self, Dossier.caps_font, Vector2(PAD, _name_y), CommandLayer.name_of(shown), 9, 
			Dossier.INK if shown == cur else Dossier.DIM)


func _at(p: Vector2) -> String:
	if _switch_rect.has_point(p):
		return "switch"
	return ""


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var h: = _at((e as InputEventMouseMotion).position)
		if h != _hot:
			_hot = h
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h != "" and not Net.puppet()\
			else Control.CURSOR_ARROW
			queue_redraw()
		return
	if not (e is InputEventMouseButton) or not e.pressed:
		return
	var mb: = e as InputEventMouseButton
	if mb.button_index == MOUSE_BUTTON_RIGHT:
		put_down()
		accept_event()
		return
	if mb.button_index != MOUSE_BUTTON_LEFT:
		return
	if _at(mb.position) == "switch" and build != null:
		build.toggle_instant()
		queue_redraw()
	accept_event()


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and _hot != "":
		_hot = ""
		queue_redraw()



class _Card:
	extends Control

	var panel: SandboxBuildPanel = null
	var tool: = -1
	var tex: Texture2D = null
	var hover: = false
	var _pic: Control = null

	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE

	func _ready() -> void :
		if tex != null:
			_pic = AutoBattlerPage.photo(tex)
			add_child(_pic)

	func _gui_input(e: InputEvent) -> void :
		if not (e is InputEventMouseButton) or not e.pressed:
			return
		var mb: = e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			panel.pick(tool)
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			panel.put_down()
			accept_event()

	func _notification(what: int) -> void :
		if what == NOTIFICATION_MOUSE_ENTER:
			hover = true
			panel._hover_tool = tool
			panel.queue_redraw()
			queue_redraw()
		elif what == NOTIFICATION_MOUSE_EXIT:
			hover = false
			if panel._hover_tool == tool:
				panel._hover_tool = -1
			panel.queue_redraw()
			queue_redraw()

	func _draw() -> void :
		if panel == null:
			return
		var on: = panel.current() == tool
		if _pic != null:
			AutoBattlerPage.tone(_pic, size, 1.0 if on else (0.62 if hover else 0.0), 
				(0.14 if hover else 0.0) + (0.1 if on else 0.0))
		else:

			draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.06, 0.07, 0.86 if not (on or hover) else 0.95))
			ConsoleLook.GLASS.glyph(self, ConsoleLook.CAT_GLYPH[0], Vector2(size.x * 0.5, size.y * 0.44), 11.0, 
				Color(Dossier.INK if on or hover else Dossier.MUTE, 0.7 if on or hover else 0.55), 1.5)
		if on:
			AutoBattlerPage.hairline(self, size.x)
		var nm: = CommandLayer.name_of(tool)
		var room: = size.x - 10.0
		var lines: = _two_lines(nm, room)
		var ink: Color = Dossier.INK if on or hover else Dossier.DIM
		for i in lines.size():
			Dossier.words(self, Dossier.caps_font, Vector2(5.0, size.y - 6.0 - 10.0 * float(lines.size() - 1 - i)), 
				Dossier.fit(Dossier.caps_font, String(lines[i]), 8, room), 8, ink)


	static func _two_lines(s: String, room: float) -> PackedStringArray:
		if Dossier.width(Dossier.caps_font, s, 8) <= room or not s.contains(" "):
			return PackedStringArray([s])
		var best: = -1
		var mid: = s.length() / 2
		for i in s.length():
			if s[i] == " " and (best < 0 or absi(i - mid) < absi(best - mid)):
				best = i
		return PackedStringArray([s.substr(0, best), s.substr(best + 1)])
