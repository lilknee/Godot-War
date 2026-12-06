class_name PatchNotesView
extends Control


























signal closed()


const EDGE: = 28.0

const CARD_W: = 256.0
const PAD: = 16.0

const TAB_H: = 32.0
const TAB_PAD: = 14.0

const SHEET_W: = 412.0
const SHEET_MAX_H: = 520.0
const SHEET_TOP: = 96.0
const SHEET_PAD: = 22.0

const LIST_TOP: = 54.0
const LIST_FOOT: = 16.0


const WORDS_W: = SHEET_W - 2.0 * SHEET_PAD - 14.0
const MARK_W: = 15.0

const DELAY: = 0.9
const ARRIVE: = 0.55
const RISE: = 8.0


const CARD_DENSITY: = 0.86
const CARD_HOVER: = 1.0
const SHEET_DENSITY: = 0.94

const SCRIM: = 0.16
const FADE: = 0.22
const SLIDE: = 10.0

const STEP: = 48.0

static var _caps: Font = null

var _card: Card = null

var _tab: Tab = null
var _rise: = 0.0

var _owed: = false
var _open: = false

var _main: = true
var _shown: = 0.0
var _tween: Tween = null
var _scrim: ColorRect = null
var _sheet: Glass = null
var _scroll: ScrollContainer = null
var _list: VBoxContainer = null
var _fade_top: TextureRect = null
var _fade_foot: TextureRect = null


func _ready() -> void :

	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process_input(false)
	var u: = PatchNotes.updates()
	if u.is_empty() or not PatchNotes.enabled:
		print("[notes] none")
		return
	_warm()
	var fresh: = PatchNotes.fresh()
	print("[notes] %d updates, newest v%s, the card %s" % [u.size(), u[0].version, 
		"up" if fresh else "already seen"])
	_tab = Tab.new()
	_tab.setup(u[0])
	_tab.picked.connect(open)
	add_child(_tab)
	resized.connect(_place)
	if not fresh:
		_place()
		return
	_tab.visible = false
	_card = Card.new()
	_card.setup(u[0])
	_card.modulate.a = 0.0
	_card.picked.connect(open)
	add_child(_card)
	_place()
	var t: = create_tween()
	t.tween_interval(DELAY)
	t.tween_callback(_begin)
	t.tween_method(_arrive, 0.0, 1.0, ARRIVE).set_trans(Tween.TRANS_CUBIC)\
	.set_ease(Tween.EASE_OUT)


func _begin() -> void :
	if _card != null:
		_owed = true
		set_process_input(true)


func _arrive(v: float) -> void :
	_rise = v
	if _card != null:
		_card.modulate.a = v
	_place()



func _place() -> void :
	if _card != null:
		var h: = _card.height()
		_card.size = Vector2(CARD_W, h)
		_card.position = Vector2(size.x - EDGE - CARD_W, size.y - EDGE - h + RISE * (1.0 - _rise))
	if _tab != null:
		var w: = _tab.width()
		_tab.size = Vector2(w, TAB_H)
		_tab.position = Vector2(size.x - EDGE - w, size.y - EDGE - TAB_H)
	if _sheet != null:
		_show(_shown)



func _input(e: InputEvent) -> void :
	if not _owed or not is_visible_in_tree():
		return
	var key: = e as InputEventKey
	var button: = e as InputEventMouseButton
	if (key != null and key.pressed and not key.echo) or (button != null and button.pressed):
		_spend()


func _spend() -> void :
	if _owed:
		_owed = false
		set_process_input(false)
		PatchNotes.mark_seen()




func set_main(on: bool) -> void :
	_main = on
	if _card != null:
		_card.visible = on
	if _tab != null:
		_tab.visible = on and _card == null and not _open
	if not on and _open:
		close()


func is_open() -> bool:
	return _open



func open() -> void :
	if _open or PatchNotes.updates().is_empty():
		return
	_open = true
	_spend()
	if _card != null:
		var c: = _card
		_card = null
		var t: = c.create_tween()
		t.tween_property(c, "modulate:a", 0.0, FADE * 0.6)
		t.tween_callback(c.queue_free)
	if _tab != null:
		_tab.visible = false
	if _sheet == null:
		_build_sheet()
	_scroll.scroll_vertical = 0
	_scrim.visible = true
	_sheet.visible = true
	var f: = get_viewport().gui_get_focus_owner()
	if f != null:
		f.release_focus()
	_sheet.grab_focus()
	_go(1.0)


func close() -> void :
	if not _open:
		return
	_open = false
	_sheet.release_focus()
	_go(0.0)
	closed.emit()




func _go(to: float) -> void :
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_tween = create_tween()
	_tween.tween_method(_show, _shown, to, FADE).set_trans(Tween.TRANS_CUBIC)\
	.set_ease(Tween.EASE_OUT)
	if to == 0.0:
		_tween.tween_callback(_hide_sheet)


func _show(v: float) -> void :
	_shown = v
	if _sheet == null:
		return
	_scrim.color.a = SCRIM * v
	_sheet.modulate.a = v
	var h: = sheet_height()
	_sheet.size = Vector2(SHEET_W, h)
	_sheet.position = Vector2(size.x - EDGE - SHEET_W, size.y - EDGE - h + SLIDE * (1.0 - v))



func sheet_height() -> float:
	var words: = _list.get_combined_minimum_size().y if _list != null else 0.0
	var most: = minf(SHEET_MAX_H, size.y - EDGE - SHEET_TOP)
	return clampf(LIST_TOP + words + LIST_FOOT, minf(180.0, most), most)


func _hide_sheet() -> void :
	_scrim.visible = false
	_sheet.visible = false
	if _tab != null:
		_tab.visible = _main
		_tab.modulate.a = 0.0
		_place()
		_tab.create_tween().tween_property(_tab, "modulate:a", 1.0, FADE)


func _build_sheet() -> void :
	_scrim = ColorRect.new()
	_scrim.color = Color(0.0, 0.0, 0.0, 0.0)
	_scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	_scrim.gui_input.connect(_on_scrim)
	add_child(_scrim)

	_sheet = Glass.new()
	_sheet.density = SHEET_DENSITY
	_sheet.focus_mode = Control.FOCUS_ALL
	_sheet.mouse_filter = Control.MOUSE_FILTER_STOP
	_sheet.gui_input.connect(_on_key)
	add_child(_sheet)

	var title: = _label("PATCH NOTES", Dossier.title_font, 11, Dossier.DIM)
	title.position = Vector2(SHEET_PAD, 17.0)
	_sheet.add_child(title)

	var shut: = Button.new()
	shut.text = "CLOSE"
	shut.flat = true
	shut.focus_mode = Control.FOCUS_NONE
	shut.alignment = HORIZONTAL_ALIGNMENT_RIGHT
	shut.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	shut.add_theme_font_override("font", _caps)
	shut.add_theme_font_size_override("font_size", 10)
	shut.add_theme_color_override("font_color", Dossier.MUTE)
	shut.add_theme_color_override("font_hover_color", Dossier.INK)
	shut.add_theme_color_override("font_pressed_color", MenuStyle.ACCENT)
	shut.add_theme_color_override("font_hover_pressed_color", MenuStyle.ACCENT)
	for st in ["normal", "hover", "pressed", "focus", "disabled"]:
		shut.add_theme_stylebox_override(st, StyleBoxEmpty.new())
	shut.anchor_left = 1.0
	shut.anchor_right = 1.0
	shut.offset_left = - SHEET_PAD - 80.0
	shut.offset_right = - SHEET_PAD + 4.0
	shut.offset_top = 10.0
	shut.offset_bottom = 38.0
	shut.pressed.connect(close)
	_sheet.add_child(shut)

	var rule: = ColorRect.new()
	rule.color = Dossier.HAIR
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rule.anchor_right = 1.0
	rule.offset_left = SHEET_PAD
	rule.offset_right = - SHEET_PAD
	rule.offset_top = 42.0
	rule.offset_bottom = 43.0
	_sheet.add_child(rule)

	_scroll = ScrollContainer.new()
	_scroll.anchor_right = 1.0
	_scroll.anchor_bottom = 1.0
	_scroll.offset_left = SHEET_PAD
	_scroll.offset_right = - SHEET_PAD + 14.0
	_scroll.offset_top = LIST_TOP
	_scroll.offset_bottom = - LIST_FOOT
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.focus_mode = Control.FOCUS_NONE
	_scroll.scroll_vertical_custom_step = STEP
	_scroll.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	_scroll.add_theme_constant_override("scrollbar_h_separation", 10)
	_thin_bar(_scroll.get_v_scroll_bar())
	_sheet.add_child(_scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 0)
	_scroll.add_child(_list)
	_fill()


	_fade_top = _edge_fade(true)
	_fade_foot = _edge_fade(false)
	var bar: = _scroll.get_v_scroll_bar()
	bar.value_changed.connect( func(_v: float) -> void : _edges())
	bar.changed.connect(_edges)
	_edges()
	_show(0.0)




func _fill() -> void :
	var u: = PatchNotes.updates()
	for i in u.size():
		var e: Dictionary = u[i]
		if i > 0:
			_list.add_child(MenuStyle.gap(18))
			_list.add_child(MenuStyle.rule(0.0, Dossier.HAIR))
			_list.add_child(MenuStyle.gap(16))
		var head: = HBoxContainer.new()
		head.add_theme_constant_override("separation", 12)
		head.add_child(_label("v" + str(e.version), Dossier.num_font, 16, Dossier.INK))
		var spacer: = Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		head.add_child(spacer)
		var d: = _label(PatchNotes.day(str(e.date)), _caps, 9, Dossier.FAINT)
		d.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		head.add_child(d)
		_list.add_child(head)
		_list.add_child(MenuStyle.gap(6))
		var first: = true
		for b in e.blocks:
			match b.k:
				"label":
					_list.add_child(MenuStyle.gap(2.0 if first else 12.0))
					_list.add_child(_label((b.t as String).to_upper(), _caps, 9, Dossier.MUTE))
					_list.add_child(MenuStyle.gap(6))
				"item":
					_list.add_child(_item(b.t))
					_list.add_child(MenuStyle.gap(5))
				_:
					_list.add_child(MenuStyle.gap(2.0 if first else 5.0))
					_list.add_child(_prose(b.t, WORDS_W))
					_list.add_child(MenuStyle.gap(5))
			first = false
	_list.add_child(MenuStyle.gap(6))


func _item(text: String) -> Control:
	var row: = HBoxContainer.new()
	row.add_theme_constant_override("separation", 0)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mark: = Mark.new()
	mark.custom_minimum_size = Vector2(MARK_W, 16.0)
	mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(mark)
	row.add_child(_prose(text, WORDS_W - MARK_W))
	return row




func _prose(text: String, w: float) -> Label:
	var l: = _label(text, Dossier.body_font, 13, Dossier.DIM)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(w, 0.0)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.add_theme_constant_override("line_spacing", 2)
	return l


static func _label(text: String, f: Font, px: int, colour: Color) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l



static func _thin_bar(bar: VScrollBar) -> void :
	var track: = StyleBoxFlat.new()
	track.bg_color = Color(1.0, 1.0, 1.0, 0.04)
	track.content_margin_left = 1.0
	track.content_margin_right = 1.0
	bar.add_theme_stylebox_override("scroll", track)
	bar.add_theme_stylebox_override("scroll_focus", track)
	for pair in [["grabber", 0.2], ["grabber_highlight", 0.32], ["grabber_pressed", 0.4]]:
		var g: = StyleBoxFlat.new()
		g.bg_color = Color(1.0, 1.0, 1.0, pair[1])
		g.set_corner_radius_all(1)
		g.content_margin_left = 1.0
		g.content_margin_right = 1.0
		bar.add_theme_stylebox_override(pair[0], g)



func _edge_fade(top: bool) -> TextureRect:
	var g: = Gradient.new()
	var smoke: = Color(Dossier.GLASS, 0.0)
	g.colors = PackedColorArray([Color(smoke, 0.82) if top else smoke, 
		smoke if top else Color(smoke, 0.82)])
	var t: = GradientTexture2D.new()
	t.gradient = g
	t.width = 4
	t.height = 32
	t.fill_from = Vector2(0.0, 0.0)
	t.fill_to = Vector2(0.0, 1.0)
	var r: = TextureRect.new()
	r.texture = t
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.anchor_right = 1.0
	r.offset_left = SHEET_PAD
	r.offset_right = - SHEET_PAD
	if top:
		r.offset_top = LIST_TOP
		r.offset_bottom = LIST_TOP + 22.0
	else:
		r.anchor_top = 1.0
		r.anchor_bottom = 1.0
		r.offset_top = - LIST_FOOT - 28.0
		r.offset_bottom = - LIST_FOOT
	_sheet.add_child(r)
	return r


func _edges() -> void :
	if _scroll == null:
		return
	var bar: = _scroll.get_v_scroll_bar()
	var most: = bar.max_value - bar.page
	_fade_top.visible = bar.value > 1.0
	_fade_foot.visible = most > 1.0 and bar.value < most - 1.0


func _scroll_by(px: float) -> void :
	_scroll.scroll_vertical = int(_scroll.scroll_vertical + px)


func _on_key(e: InputEvent) -> void :
	var k: = e as InputEventKey
	if k == null or not k.pressed:
		return
	var page: = maxf(_scroll.size.y - 60.0, 60.0)
	match k.keycode:
		KEY_ESCAPE, KEY_BACKSPACE, KEY_ENTER, KEY_KP_ENTER:
			if not k.echo:
				close()
		KEY_UP, KEY_W:
			_scroll_by( - STEP)
		KEY_DOWN, KEY_S:
			_scroll_by(STEP)
		KEY_PAGEUP:
			_scroll_by( - page)
		KEY_PAGEDOWN, KEY_SPACE:
			_scroll_by(page)
		KEY_HOME:
			_scroll.scroll_vertical = 0
		KEY_END:
			_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)
		KEY_TAB, KEY_LEFT, KEY_RIGHT, KEY_A, KEY_D:
			pass
		_:
			return
	_sheet.accept_event()



func _on_scrim(e: InputEvent) -> void :
	var b: = e as InputEventMouseButton
	if b != null and b.pressed and b.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
		_scrim.accept_event()
		close()





func _warm() -> void :
	Dossier.type()
	if _caps == null:
		_caps = Dossier.font(640, 14, 1.6)
	var chars: = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,/-+()!?>…"
	for pair in [[_caps, [9, 10]], [Dossier.num_font, [11, 16, 18]], [Dossier.body_font, [12, 13]], 
			[Dossier.title_font, [11]]]:
		for px in pair[1]:
			(pair[0] as Font).get_string_size(chars, HORIZONTAL_ALIGNMENT_LEFT, -1, px)




static func wrap(text: String, f: Font, px: int, w: float, most: int) -> PackedStringArray:
	var lines: PackedStringArray = []
	var line: = ""
	for word in text.split(" ", false):
		var t: String = word if line == "" else line + " " + word
		if line != "" and Dossier.width(f, t, px) > w:
			lines.append(line)
			line = word
		else:
			line = t
	if line != "":
		lines.append(line)
	if lines.size() > most:
		var rest: = " ".join(lines.slice(most - 1))
		lines = lines.slice(0, most - 1)
		lines.append(Dossier.fit(f, rest, px, w))
	return lines




class Card extends Control:
	signal picked()

	var version: = ""
	var day: = ""
	var lines: PackedStringArray = []
	var hover: = false

	func setup(u: Dictionary) -> void :
		version = "v" + str(u.version)
		day = PatchNotes.day(str(u.date))
		lines = PatchNotesView.wrap(PatchNotes.teaser(u), Dossier.body_font, 12, 
			PatchNotesView.CARD_W - 2.0 * PatchNotesView.PAD, 2)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE
		mouse_entered.connect(_lit.bind(true))
		mouse_exited.connect(_lit.bind(false))

	func height() -> float:
		return 88.0 + 16.0 * lines.size()

	func _lit(on: bool) -> void :
		hover = on
		queue_redraw()

	func _gui_input(e: InputEvent) -> void :
		var b: = e as InputEventMouseButton
		if b != null and b.pressed and b.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			picked.emit()

	func _draw() -> void :
		var caps: = PatchNotesView._caps
		var pad: = PatchNotesView.PAD
		Dossier.glass(self, Rect2(Vector2.ZERO, size), Dossier.GOLD, 
			PatchNotesView.CARD_HOVER if hover else PatchNotesView.CARD_DENSITY)
		var y: = 23.0
		Dossier.words(self, caps, Vector2(pad, y), "NEW UPDATE", 9, Color(MenuStyle.ACCENT, 0.95))
		Dossier.words(self, caps, Vector2(size.x - pad - 4.0, y), day, 9, Dossier.FAINT, true)
		y += 23.0
		Dossier.words(self, Dossier.num_font, Vector2(pad, y), version, 18, Dossier.INK)
		y += 19.0
		for s in lines:
			Dossier.words(self, Dossier.body_font, Vector2(pad, y), s, 12, Dossier.DIM)
			y += 16.0
		y = size.y - 13.0
		var ink: = Dossier.INK if hover else Dossier.MUTE
		Dossier.words(self, caps, Vector2(size.x - pad - 11.0, y), "PATCH NOTES", 9, ink, true)
		var cx: = size.x - pad - 2.0
		var cy: = y - 3.2
		draw_polyline(PackedVector2Array([Vector2(cx - 3.0, cy - 3.3), Vector2(cx, cy), 
			Vector2(cx - 3.0, cy + 3.3)]), ink, 1.2, true)




class Tab extends Control:
	signal picked()

	var version: = ""
	var hover: = false

	func setup(u: Dictionary) -> void :
		version = "v" + str(u.version)
		mouse_filter = Control.MOUSE_FILTER_STOP
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		focus_mode = Control.FOCUS_NONE
		mouse_entered.connect(_lit.bind(true))
		mouse_exited.connect(_lit.bind(false))


	func width() -> float:
		var caps: = PatchNotesView._caps
		return PatchNotesView.TAB_PAD * 2.0 + Dossier.width(caps, "PATCH NOTES", 9) + 12.0\
		+ Dossier.width(Dossier.num_font, version, 11) + 18.0

	func _lit(on: bool) -> void :
		hover = on
		queue_redraw()

	func _gui_input(e: InputEvent) -> void :
		var b: = e as InputEventMouseButton
		if b != null and b.pressed and b.button_index == MOUSE_BUTTON_LEFT:
			accept_event()
			picked.emit()

	func _draw() -> void :
		var caps: = PatchNotesView._caps
		Dossier.glass(self, Rect2(Vector2.ZERO, size), Dossier.GOLD, 
			PatchNotesView.CARD_HOVER if hover else PatchNotesView.CARD_DENSITY * 0.92)
		var base: = roundf(size.y * 0.5 + 3.5)
		var x: = PatchNotesView.TAB_PAD
		var ink: = Dossier.INK if hover else Dossier.DIM
		x += Dossier.words(self, caps, Vector2(x, base), "PATCH NOTES", 9, ink) + 12.0
		Dossier.words(self, Dossier.num_font, Vector2(x, base), version, 11, 
			Dossier.MUTE if not hover else Dossier.DIM)

		var cx: = size.x - PatchNotesView.TAB_PAD - 3.5
		var cy: = size.y * 0.5
		draw_polyline(PackedVector2Array([Vector2(cx - 3.6, cy + 1.8), Vector2(cx, cy - 1.8), 
			Vector2(cx + 3.6, cy + 1.8)]), ink, 1.2, true)



class Glass extends Control:
	var density: = 1.0

	func _ready() -> void :
		resized.connect(queue_redraw)

	func _draw() -> void :
		Dossier.glass(self, Rect2(Vector2.ZERO, size), Dossier.GOLD, density)



class Mark extends Control:
	func _init() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void :
		draw_line(Vector2(1.0, 9.5), Vector2(7.0, 9.5), Color(Dossier.FAINT, 0.9), 1.0)
