class_name LobbyParts
extends RefCounted





















const CARD_W: = 396.0
const GAP: = 20.0
const CARD_PAD: = 12.0

const LABEL_H: = 30.0
const SEAT_H: = 38.0

const SEAT_H_SMALL: = 28.0
const GAME_H: = 54.0
const PLATE_H: = 40.0

const OPEN_ALPHA: = 0.32

static var _caps: Font = null
static var _name: Font = null
static var _plate_font: Font = null



static func type() -> void :
	if _caps != null:
		return
	Dossier.type()
	_caps = Dossier.font(640, 14, 1.4)
	_name = Dossier.font(600, 16, 0.0)
	_plate_font = MenuStyle.font(640, 16, 2.2)
	var chars: = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:;/-+()'!?·…"
	for pair in [[_caps, [9, 10]], [_name, [13, 15]], [Dossier.body_font, [12, 13]], 
			[_plate_font, [13]]]:
		for px in pair[1]:
			(pair[0] as Font).get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, px)






static func card(label: String, width: = CARD_W, aside: = "") -> Card:
	type()
	var c: = Card.new()
	c.label = label.to_upper()
	c.aside = aside.to_upper()
	c.custom_minimum_size = Vector2(width, 0.0)
	c.add_theme_constant_override("margin_left", int(CARD_PAD) - 4)
	c.add_theme_constant_override("margin_right", int(CARD_PAD) - 4)
	c.add_theme_constant_override("margin_top", int(LABEL_H))
	c.add_theme_constant_override("margin_bottom", int(CARD_PAD) - 2)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.rows = VBoxContainer.new()
	c.rows.add_theme_constant_override("separation", 2)
	c.rows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(c.rows)
	return c


class Card extends MarginContainer:
	var label: = ""
	var aside: = ""
	var rows: VBoxContainer = null

	func _ready() -> void :
		resized.connect(queue_redraw)

	func _draw() -> void :
		Dossier.glass(self, Rect2(Vector2.ZERO, size), Dossier.GOLD, 0.92)
		var x: = LobbyParts.CARD_PAD + 10.0
		x += Dossier.words(self, LobbyParts._caps, Vector2(x, 19.0), label, 10, 
			Color(Dossier.GOLD, 0.85))
		if aside != "":
			Dossier.words(self, LobbyParts._caps, Vector2(x + 10.0, 19.0), aside, 10, Dossier.FAINT)







static func seat(width: float, who: String, colour: Color, tags: PackedStringArray, ready: int, 
		can_take: bool, mine: bool, cb: Callable, small: = false) -> Button:
	type()
	var b: = MenuStyle.item("", width, true)
	b.custom_minimum_size = Vector2(width, SEAT_H_SMALL if small else SEAT_H)
	b.set_meta("lobby_key", "seat")
	if can_take:
		b.pressed.connect(cb)
		_follow_mouse(b)
	else:
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var f: = SeatFace.new()
	f.who = who
	f.colour = colour
	f.tags = tags
	f.ready_state = ready
	f.mine = mine
	f.small = small
	f.takes = can_take and who == ""
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(f)
	_redraw_with(b, f)
	return b



static func _redraw_with(b: Button, f: Control) -> void :
	for s in [b.mouse_entered, b.mouse_exited, b.focus_entered, b.focus_exited]:
		(s as Signal).connect(f.queue_redraw)



static func _follow_mouse(b: Button) -> void :
	b.mouse_entered.connect( func() -> void :
		if b.focus_mode != Control.FOCUS_NONE and b.is_inside_tree():
			b.grab_focus())


class SeatFace extends Control:
	var who: = ""
	var colour: = Color.WHITE
	var tags: PackedStringArray = []

	var ready_state: = -1
	var mine: = false
	var takes: = false
	var small: = false


	var general: = false

	func _draw() -> void :
		var b: = get_parent() as Button
		var lit: = b != null and (b.has_focus() or b.is_hovered())
		var mid: = size.y * 0.5
		var base: = roundf(mid + (4.5 if small else 5.0))
		var px: = 13 if small else 15

		var bar: = Rect2(16.0, mid - (7.0 if small else 9.0), 3.0, 14.0 if small else 18.0)
		if who == "" and general:
			draw_rect(bar, Color(colour, 0.55))
		elif who == "":
			draw_rect(bar, Color(Dossier.FAINT, LobbyParts.OPEN_ALPHA * 1.6), false, 1.0)
		else:
			draw_rect(bar, colour)
		var x: = 30.0
		var right: = size.x - 14.0
		if who == "":
			Dossier.words(self, Dossier.body_font, Vector2(x, base), "AI general" if general else "Open seat", px - 1, 
				Dossier.DIM if lit else Dossier.MUTE)
			if takes:
				var ink: = Dossier.GOLD if lit else Dossier.FAINT
				var w: = Dossier.words(self, LobbyParts._caps, Vector2(right - 12.0, base - 1.0), 
					"TAKE SEAT", 9, ink, true)
				LobbyParts.chevron(self, Vector2(right - 2.0, mid), ink)
				right -= w + 18.0
			return

		var tx: = right
		if ready_state >= 0:
			var word: = "READY" if ready_state == 1 else "NOT READY"
			tx -= Dossier.words(self, LobbyParts._caps, Vector2(tx, base - 1.0), word, 9, 
				Dossier.DIM if ready_state == 1 else Dossier.MUTE, true)
			Dossier.dot(self, Vector2(tx - 9.0, mid), Dossier.Tone.CALM if ready_state == 1
				else Dossier.Tone.WARN)
			tx -= 22.0
		for i in range(tags.size() - 1, -1, -1):
			var t: = String(tags[i])
			var ink: = Dossier.GOLD if t == "YOU" else Dossier.MUTE
			tx -= Dossier.words(self, LobbyParts._caps, Vector2(tx, base - 1.0), t, 9, ink, true)
			tx -= 12.0

		var word2: = TeamRoster.colour_word(colour)
		var room: = tx - x - 10.0 - Dossier.width(LobbyParts._caps, word2, 9) - 10.0
		var n: = Dossier.fit(LobbyParts._name, who, px, maxf(room, 40.0))
		x += Dossier.words(self, LobbyParts._name, Vector2(x, base), n, px, 
			Dossier.INK if (lit or mine) else Color(Dossier.INK, 0.92))
		Dossier.words(self, LobbyParts._caps, Vector2(x + 10.0, base - 1.0), word2, 9, 
			Color(colour.lightened(0.25), 0.9))



static func chevron(c: CanvasItem, tip: Vector2, ink: Color) -> void :
	c.draw_polyline(PackedVector2Array([tip + Vector2(-3.0, -3.3), tip, tip + Vector2(-3.0, 3.3)]), 
		ink, 1.2, true)







static func setting(label: String, value: String, width: float, cb: Callable) -> Button:
	var b: = MenuStyle.option_row(label, value, width)
	b.set_meta("lobby_key", "set:" + label.to_lower())
	if cb.is_valid():
		b.pressed.connect(cb)
		_follow_mouse(b)
	else:
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		MenuStyle.set_value(b, value, Dossier.DIM)
	return b







static func plate(text: String, primary: bool, cb: Callable, width: = 0.0, ready: = true) -> Button:
	type()
	var b: Button
	if primary:
		b = Button.new()
		b.text = text
		b.flat = true
		b.add_theme_font_override("font", _plate_font)
		b.add_theme_font_size_override("font_size", 13)
		var ink: = Dossier.GOLD_HI if ready else Dossier.DIM
		b.add_theme_color_override("font_color", ink)
		b.add_theme_color_override("font_hover_color", Dossier.INK)
		b.add_theme_color_override("font_focus_color", Dossier.INK)
		b.add_theme_color_override("font_pressed_color", Dossier.GOLD)
		b.add_theme_color_override("font_hover_pressed_color", Dossier.GOLD)
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			var e: = StyleBoxEmpty.new()
			e.content_margin_left = 26.0
			e.content_margin_right = 26.0
			b.add_theme_stylebox_override(st, e)
		var back: = PlateBack.new()
		back.ready_ = ready
		back.show_behind_parent = true
		back.set_anchors_preset(Control.PRESET_FULL_RECT)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(back)
		_redraw_with(b, back)
	else:


		b = MenuStyle.item(text, width, true)
		b.add_theme_font_override("font", _plate_font)
		b.add_theme_font_size_override("font_size", 13)
		b.add_theme_color_override("font_color", Dossier.MUTE)
		for st in ["normal", "hover", "pressed", "focus", "disabled"]:
			var box: = (b.get_theme_stylebox(st) as StyleBoxFlat).duplicate() as StyleBoxFlat
			box.content_margin_left = 18.0
			box.content_margin_right = 18.0
			b.add_theme_stylebox_override(st, box)
	b.custom_minimum_size = Vector2(maxf(width, b.custom_minimum_size.x), PLATE_H)
	b.set_meta("lobby_key", "plate:" + text.to_lower())
	b.pressed.connect(cb)
	_follow_mouse(b)
	return b


class PlateBack extends Control:
	var ready_: = true

	func _draw() -> void :
		var b: = get_parent() as Button
		var lit: = b != null and (b.has_focus() or b.is_hovered())
		var r: = Rect2(Vector2.ZERO, size)
		Dossier.glass(self, r, Dossier.GOLD, 1.0 if lit else 0.86)

		var a: = (0.2 if lit else 0.12) if ready_ else (0.08 if lit else 0.03)
		draw_polygon(PackedVector2Array([Vector2(0.0, size.y * 0.35), Vector2(size.x, size.y * 0.35), 
			Vector2(size.x, size.y), Vector2(0.0, size.y)]), PackedColorArray([Color(Dossier.GOLD, 0.0), 
			Color(Dossier.GOLD, 0.0), Color(Dossier.GOLD, a), Color(Dossier.GOLD, a)]))
		draw_line(Vector2(0.0, size.y - 0.5), Vector2(size.x, size.y - 0.5), 
			Color(Dossier.GOLD, (0.55 if lit else 0.32) if ready_ else 0.14), 1.0)






static func game_row(width: float, host: String, map: String, line: String, warn: String, 
		can: bool, cb: Callable) -> Button:
	type()
	var b: = MenuStyle.item("", width, true)
	b.custom_minimum_size = Vector2(width, GAME_H)
	b.set_meta("lobby_key", "game:" + host)
	if can:
		b.pressed.connect(cb)
		_follow_mouse(b)
	else:
		b.focus_mode = Control.FOCUS_NONE
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var f: = GameFace.new()
	f.host = host
	f.map = map
	f.line = line
	f.warn = warn
	f.can = can
	f.set_anchors_preset(Control.PRESET_FULL_RECT)
	f.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(f)
	_redraw_with(b, f)
	return b


class GameFace extends Control:
	var host: = ""
	var map: = ""
	var line: = ""
	var warn: = ""
	var can: = true

	func _draw() -> void :
		var b: = get_parent() as Button
		var lit: = can and b != null and (b.has_focus() or b.is_hovered())
		var right: = size.x - 14.0
		var y1: = 23.0
		var y2: = 41.0
		var ink: = Dossier.INK if can else Dossier.MUTE
		var mw: = Dossier.width(LobbyParts._caps, map, 10)
		Dossier.words(self, LobbyParts._name, Vector2(16.0, y1), 
			Dossier.fit(LobbyParts._name, host, 15, right - 16.0 - mw - 20.0), 15, ink)
		Dossier.words(self, LobbyParts._caps, Vector2(right, y1 - 1.0), map, 10, 
			Dossier.DIM if can else Dossier.FAINT, true)
		var x: = 16.0 + Dossier.words(self, Dossier.body_font, Vector2(16.0, y2), line, 12, 
			Dossier.MUTE)
		if warn != "":
			Dossier.words(self, Dossier.body_font, Vector2(x + 8.0, y2), warn, 12, 
				Dossier.WARN if can else Dossier.FAINT)
		if can:
			var jk: = Dossier.GOLD if lit else Dossier.FAINT
			Dossier.words(self, LobbyParts._caps, Vector2(right - 12.0, y2 - 1.0), "JOIN", 9, jk, true)
			LobbyParts.chevron(self, Vector2(right - 2.0, y2 - 4.4), jk)






class ChatLines extends Control:
	var lines: Array = []
	var empty_line: = ""

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		clip_contents = true
		resized.connect(queue_redraw)

	func _draw() -> void :
		var f: = Dossier.body_font
		var px: = 13
		var lh: = 18.0
		var w: = size.x - 28.0
		if lines.is_empty():
			if empty_line != "":
				Dossier.words(self, f, Vector2(14.0, size.y - 8.0), empty_line, 12, Dossier.FAINT)
			return

		var y: = size.y - 8.0
		for i in range(lines.size() - 1, -1, -1):
			var who: = String(lines[i][0])
			var said: = String(lines[i][1])
			var nw: = Dossier.width(LobbyParts._name, who, 13) + 8.0
			var rows: = PatchNotesView.wrap(said, f, px, maxf(w - nw, 60.0), 3)
			var top: = y - lh * (rows.size() - 1)
			if top < 14.0:
				break
			var fade: = clampf((top - 6.0) / 40.0, 0.25, 1.0)
			Dossier.words(self, LobbyParts._name, Vector2(14.0, top), who, 13, Color(Dossier.INK, fade))
			for k in rows.size():
				Dossier.words(self, f, Vector2(14.0 + nw, top + lh * k), rows[k], px, 
					Color(Dossier.DIM, fade))
			y = top - lh - 4.0
