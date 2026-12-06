class_name MenuStyle
extends RefCounted





































const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")
const FONT_PATH: = "res://Assets/UI/fonts/Inter.woff2"


const AXIS_WGHT: = 2003265652
const AXIS_OPSZ: = 1869640570

static var INK: = Color(0.94, 0.95, 0.96)
static var DIM: = Color(0.74, 0.77, 0.8)
static var MUTE: = Color(0.47, 0.51, 0.56)
static var ACCENT: = Color(0.87, 0.73, 0.44)
static var WARN: = Color(0.93, 0.62, 0.38)
static var HAIRLINE: = Color(1.0, 1.0, 1.0, 0.1)
static var PANEL: = Color(0.035, 0.045, 0.055, 0.9)
static var FILL_HOVER: = Color(1.0, 1.0, 1.0, 0.05)
static var FILL_FOCUS: = Color(1.0, 1.0, 1.0, 0.07)


static var SECTION_INK: = Color(0.8, 0.686, 0.458)


const SIZE_WORDMARK: = 62
const SIZE_HEADING: = 13
const SIZE_ITEM: = 21
const SIZE_VALUE: = 15
const SIZE_NOTE: = 13
const SIZE_HINT: = 11

static var _fonts: = {}
static var _base: FontFile = null




static func font(weight: int, opsz: = 14, track: = 0.0) -> Font:
	var key: = "%d|%d|%.1f" % [weight, opsz, track]
	if _fonts.has(key):
		return _fonts[key]
	if _base == null and ResourceLoader.exists(FONT_PATH):
		_base = load(FONT_PATH) as FontFile
	var v: = FontVariation.new()
	if _base != null:
		v.base_font = _base
		v.variation_opentype = {AXIS_WGHT: weight, AXIS_OPSZ: clampi(opsz, 14, 32)}
	else:


		var sf: = SystemFont.new()
		sf.font_weight = weight
		v.base_font = sf
	if track != 0.0:
		v.spacing_glyph = int(round(track))
	_fonts[key] = v
	return v



static func wordmark(text: String) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", font(700, 32, -2.0))
	l.add_theme_font_size_override("font_size", SIZE_WORDMARK)
	l.add_theme_color_override("font_color", INK)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l



static func heading(text: String, colour: = MUTE) -> Label:
	var l: = Label.new()
	l.text = text.to_upper()
	l.add_theme_font_override("font", font(600, 14, 2.4))
	l.add_theme_font_size_override("font_size", SIZE_HEADING)
	l.add_theme_color_override("font_color", colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l



static func note(text: String, colour: = DIM, wrap_px: = 0.0) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", font(450, 14))
	l.add_theme_font_size_override("font_size", SIZE_NOTE)
	l.add_theme_color_override("font_color", colour)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if wrap_px > 0.0:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size = Vector2(wrap_px, 0)
	return l



static func hint(text: String) -> Label:
	var l: = Label.new()
	l.text = text
	l.add_theme_font_override("font", font(500, 14, 0.6))
	l.add_theme_font_size_override("font_size", SIZE_HINT)
	l.add_theme_color_override("font_color", MUTE)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l



static func rule(width: = 0.0, colour: = HAIRLINE) -> ColorRect:
	var r: = ColorRect.new()
	r.color = colour
	r.custom_minimum_size = Vector2(width, 1)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if width <= 0.0:
		r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return r




static func section(text: String) -> Control:
	var v: = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m: = MarginContainer.new()
	m.add_theme_constant_override("margin_left", 14)
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	m.add_child(heading(text, SECTION_INK))
	v.add_child(m)
	v.add_child(gap(5))
	return v



static func gap(px: float) -> Control:
	var c: = Control.new()
	c.custom_minimum_size = Vector2(0, px)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return c




static func _row_box(fill: Color, bar: bool, pad_x: float, pad_y: float) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = fill
	sb.set_corner_radius_all(2)
	sb.content_margin_left = pad_x
	sb.content_margin_right = pad_x
	sb.content_margin_top = pad_y
	sb.content_margin_bottom = pad_y
	if bar:
		sb.border_width_left = 2
		sb.border_color = ACCENT
	return sb





static func item(text: String, width: = 380.0, compact: = false) -> Button:
	var b: = Button.new()
	b.text = text
	b.flat = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	var size: = 17 if compact else SIZE_ITEM
	b.add_theme_font_override("font", font(600 if compact else 550, 20, 1.6 if compact else 1.2))
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", DIM)
	b.add_theme_color_override("font_hover_color", INK)
	b.add_theme_color_override("font_focus_color", INK)
	b.add_theme_color_override("font_pressed_color", ACCENT)
	b.add_theme_color_override("font_hover_pressed_color", ACCENT)
	b.add_theme_color_override("font_disabled_color", MUTE)
	var pad_y: = 7.0 if compact else 9.0
	b.add_theme_stylebox_override("normal", _row_box(Color(0, 0, 0, 0), false, 14.0, pad_y))
	b.add_theme_stylebox_override("hover", _row_box(FILL_HOVER, false, 14.0, pad_y))
	b.add_theme_stylebox_override("focus", _row_box(FILL_FOCUS, true, 14.0, pad_y))
	b.add_theme_stylebox_override("pressed", _row_box(FILL_FOCUS, true, 14.0, pad_y))
	b.add_theme_stylebox_override("disabled", _row_box(Color(0, 0, 0, 0), false, 14.0, pad_y))
	b.custom_minimum_size = Vector2(width, 0)
	return b





static func option_row(label: String, value: String, width: = 380.0) -> Button:
	var b: = item(label, width, true)
	b.add_theme_color_override("font_color", MUTE)
	b.add_theme_font_override("font", font(600, 14, 2.0))
	b.add_theme_font_size_override("font_size", SIZE_HEADING)
	var v: = Label.new()
	v.text = value
	v.add_theme_font_override("font", font(500, 16, 0.4))
	v.add_theme_font_size_override("font_size", SIZE_VALUE)
	v.add_theme_color_override("font_color", INK)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	v.offset_left = -220.0
	v.offset_right = -14.0
	v.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	b.add_child(v)
	b.set_meta("value", v)
	return b







static func stepper_row(label: String, value: String, step: Callable, 
		width: = 380.0) -> Button:
	var b: = option_row(label, value, width)
	var v: = b.get_meta("value") as Label
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.offset_left = -146.0
	v.offset_right = -44.0
	var left: = arrow("‹")
	left.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	left.offset_left = -176.0
	left.offset_right = -146.0
	left.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	left.pressed.connect( func() -> void : step.call(-1))
	b.add_child(left)
	var right: = arrow("›")
	right.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	right.offset_left = -44.0
	right.offset_right = -14.0
	right.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	right.pressed.connect( func() -> void : step.call(1))
	b.add_child(right)
	return b











static func slider_row(label: String, value: float, changed: Callable, 
		width: = 380.0) -> Button:
	var b: = option_row(label, percent(value), width)
	var v: = b.get_meta("value") as Label
	v.offset_left = -70.0
	var s: = HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.01
	s.value = clampf(value, 0.0, 1.0)
	s.focus_mode = Control.FOCUS_NONE
	s.scrollable = false
	s.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	s.offset_left = -214.0
	s.offset_right = -80.0
	s.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	s.add_theme_stylebox_override("slider", _track(Color(1, 1, 1, 0.16)))
	s.add_theme_stylebox_override("grabber_area_highlight", _track(ACCENT))
	s.add_theme_icon_override("grabber_highlight", _knob(INK))
	_light(s, false)
	s.value_changed.connect( func(x: float) -> void :
		v.text = percent(x)
		changed.call(x))


	b.focus_entered.connect( func() -> void : _light(s, true))
	b.focus_exited.connect( func() -> void : _light(s, false))
	b.add_child(s)
	b.set_meta("slider", s)
	return b




static func set_slider(row: Button, value: float) -> void :
	if row == null or not row.has_meta("slider"):
		return
	var s: = row.get_meta("slider") as HSlider
	s.set_value_no_signal(clampf(value, 0.0, 1.0))
	set_value(row, percent(s.value))



static func percent(x: float) -> String:
	return "%d%%" % roundi(clampf(x, 0.0, 1.0) * 100.0)



static func _light(s: HSlider, on: bool) -> void :
	s.add_theme_stylebox_override("grabber_area", _track(ACCENT if on else Color(DIM, 0.8)))
	s.add_theme_icon_override("grabber", _knob(INK if on else DIM))




static func _track(c: Color) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = c
	sb.set_corner_radius_all(1)
	sb.content_margin_top = 1.0
	sb.content_margin_bottom = 1.0
	return sb


static var _knobs: = {}





static func _knob(c: Color) -> Texture2D:
	var key: = c.to_html()
	if _knobs.has(key):
		return _knobs[key]
	var n: = 12
	var img: = Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	var r: = n * 0.5 - 1.0
	for y in n:
		for x in n:
			var d: = Vector2(x + 0.5 - n * 0.5, y + 0.5 - n * 0.5).length()
			img.set_pixel(x, y, Color(c, c.a * clampf(r + 0.5 - d, 0.0, 1.0)))
	var t: = ImageTexture.create_from_image(img)
	_knobs[key] = t
	return t



static func set_value(row: Button, value: String, colour: = INK) -> void :
	if row == null or not row.has_meta("value"):
		return
	var v: = row.get_meta("value") as Label
	if v != null:
		v.text = value
		v.add_theme_color_override("font_color", colour)



static func arrow(text: String) -> Button:
	var b: = Button.new()
	b.text = text
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font(400, 14))
	b.add_theme_font_size_override("font_size", SIZE_VALUE)
	b.add_theme_color_override("font_color", MUTE)
	b.add_theme_color_override("font_hover_color", INK)
	b.add_theme_color_override("font_pressed_color", ACCENT)
	b.add_theme_stylebox_override("normal", _row_box(Color(0, 0, 0, 0), false, 6.0, 4.0))
	b.add_theme_stylebox_override("hover", _row_box(Color(0, 0, 0, 0), false, 6.0, 4.0))
	b.add_theme_stylebox_override("pressed", _row_box(Color(0, 0, 0, 0), false, 6.0, 4.0))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.custom_minimum_size = Vector2(28, 0)
	return b



static func field(placeholder: String, width: = 380.0) -> LineEdit:
	var e: = LineEdit.new()
	e.placeholder_text = placeholder
	e.custom_minimum_size = Vector2(width, 40)
	e.add_theme_font_override("font", font(450, 16))
	e.add_theme_font_size_override("font_size", 16)
	e.add_theme_color_override("font_color", INK)
	e.add_theme_color_override("font_placeholder_color", MUTE)
	e.add_theme_color_override("caret_color", ACCENT)
	var sb: = StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.035)
	sb.border_width_bottom = 1
	sb.border_color = HAIRLINE
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	e.add_theme_stylebox_override("normal", sb)
	var fb: = sb.duplicate() as StyleBoxFlat
	fb.border_color = Color(ACCENT, 0.8)
	e.add_theme_stylebox_override("focus", fb)
	return e





static func chip(b: Button, text: String) -> void :
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", font(620, 14, 1.2))
	b.add_theme_font_size_override("font_size", 10)
	b.add_theme_color_override("font_color", DIM)
	b.add_theme_color_override("font_hover_color", INK)
	b.add_theme_color_override("font_pressed_color", ACCENT)
	b.add_theme_color_override("font_hover_pressed_color", ACCENT)
	for st in [["normal", 0.72], ["hover", 0.88], ["pressed", 0.92]]:
		var sb: = StyleBoxFlat.new()
		sb.bg_color = Color(0.016, 0.02, 0.025, st[1])
		sb.corner_radius_top_right = 6
		sb.corner_detail = 1

		if HUD_LOOK.on:
			sb.bg_color = Color(HUD_LOOK.SMOKE, HUD_LOOK.SMOKE.a + (float(st[1]) - 0.72) * 0.8 + 0.06)
			sb.set_corner_radius_all(6)
			sb.corner_detail = 5
			sb.set_border_width_all(1)
			sb.border_color = Color(1.0, 1.0, 1.0, 0.16)
			sb.shadow_color = Color(0.0, 0.0, 0.0, 0.18)
			sb.shadow_size = 8
			sb.shadow_offset = Vector2(0.0, 3.0)
		b.add_theme_stylebox_override(st[0], sb)
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	if HUD_LOOK.on:
		b.add_theme_color_override("font_color", INK)





static var pane_cards: = not UserArgs.args.has("--oldpanelbox") and not UserArgs.args.has("--oldhud")




static func pane_panel(panel: PanelContainer, pad: float, tint: = HAIRLINE) -> void :
	if not (pane_cards and HUD_LOOK.u2_rest):
		panel.add_theme_stylebox_override("panel", panel_box(pad, tint))
		return
	var bare: = StyleBoxEmpty.new()
	bare.set_content_margin_all(pad)
	panel.add_theme_stylebox_override("panel", bare)
	panel.draw.connect( func() -> void : HUD_LOOK.pane(panel, Rect2(Vector2.ZERO, panel.size), 1.0, true))
	panel.resized.connect(panel.queue_redraw)



static func panel_box(pad: float, tint: = HAIRLINE) -> StyleBoxFlat:
	var sb: = StyleBoxFlat.new()
	sb.bg_color = PANEL
	sb.set_corner_radius_all(3)
	sb.set_border_width_all(1)
	sb.border_color = tint
	sb.set_content_margin_all(pad)
	return sb




static func slab(width: float, alpha: = 0.86) -> TextureRect:
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	g.colors = PackedColorArray([Color(0.02, 0.03, 0.04, alpha), 
		Color(0.02, 0.03, 0.04, alpha * 0.82), Color(0.02, 0.03, 0.04, 0.0)])
	var t: = GradientTexture2D.new()
	t.gradient = g
	t.width = 64
	t.height = 4
	t.fill_from = Vector2(0, 0)
	t.fill_to = Vector2(1, 0)
	var r: = TextureRect.new()
	r.texture = t
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	r.offset_right = width
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r




static func vignette(alpha: = 0.42) -> TextureRect:
	var g: = Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.6, 1.0])
	g.colors = PackedColorArray([Color(0.01, 0.015, 0.02, alpha * 0.55), 
		Color(0.01, 0.015, 0.02, alpha), Color(0.01, 0.015, 0.02, minf(alpha * 1.7, 0.92))])
	var t: = GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = 128
	t.height = 128
	var r: = TextureRect.new()
	r.texture = t
	r.stretch_mode = TextureRect.STRETCH_SCALE
	r.set_anchors_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r
