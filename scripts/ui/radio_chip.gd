class_name RadioChip
extends Button

























signal stepped

const LIFE: = 2.5
const FADE: = 0.6

var net: = "COMMAND"
var freq: = ""
var chosen: = false
var on_air: = false
var who: = ""
var said: = ""
var _said_at: = -99.0

var _hold_until: = -99.0
var _life: = LIFE


func _init() -> void :
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for s in ["normal", "hover", "pressed", "hover_pressed", "disabled", "focus"]:
		add_theme_stylebox_override(s, StyleBoxEmpty.new())
	pressed.connect( func(): stepped.emit())
	_measure()


func _measure() -> void :
	Dossier.type()
	var w: = 26.0 + Dossier.width(Dossier.caps_font, net, 9) + (8.0 + Dossier.width(Dossier.num_font, 
		freq, 10) if freq != "" else 0.0) + 11.0
	custom_minimum_size = Vector2(roundf(w), Dossier.TAB_H)



func show_state(n: String, f: String, by_hand: bool, air: bool) -> void :
	if n == net and f == freq and by_hand == chosen and air == on_air:
		return
	var grew: = n != net or f != freq
	net = n
	freq = f
	chosen = by_hand
	on_air = air
	if grew:
		_measure()
		size = custom_minimum_size
	queue_redraw()



func line(name: String, words: String) -> void :
	if Time.get_ticks_msec() * 0.001 < _hold_until:
		return
	_life = LIFE
	who = name.to_upper()
	said = words.to_upper()
	_said_at = Time.get_ticks_msec() * 0.001
	queue_redraw()




func hold(name: String, words: String, secs: float) -> void :
	_hold_until = -99.0
	line(name, words)
	_life = secs
	_hold_until = Time.get_ticks_msec() * 0.001 + secs



func holding() -> bool:
	return Time.get_ticks_msec() * 0.001 < _hold_until


func _process(_delta: float) -> void :
	if said != "" and Time.get_ticks_msec() * 0.001 - _said_at < _life + FADE + 0.1:
		queue_redraw()


func _draw() -> void :
	Dossier.type()
	var lit: = on_air or is_hovered()
	var w: = custom_minimum_size.x
	Dossier.tab_glass(self, Rect2(Vector2.ZERO, Vector2(w, size.y)), lit)
	var ink: Color = Dossier.INK if lit else Dossier.DIM
	_radio(self, Vector2(14.0, size.y * 0.5 + 0.5), ink, on_air)
	var base: = roundf(size.y * 0.5 + 4.0)
	var x: = 26.0 + Dossier.words(self, Dossier.caps_font, Vector2(26.0, base - 0.5), net, 9, ink)
	if freq != "":
		Dossier.words(self, Dossier.num_font, Vector2(x + 8.0, base), freq, 10, Dossier.DIM)
	if chosen:
		draw_line(Vector2(10.0, size.y - 0.5), Vector2(w - 10.0, size.y - 0.5), 
			Color(Dossier.INK, 0.7), 1.0)

	var age: = Time.get_ticks_msec() * 0.001 - _said_at
	if said == "" or age > _life + FADE:
		return
	var a: = clampf(age / 0.2, 0.0, 1.0) * clampf((_life + FADE - age) / FADE, 0.0, 1.0)
	var sx: = w + Dossier.SEP
	var tw: = Dossier.width(Dossier.caps_font, who, 9) + 12.0 + Dossier.width(Dossier.caps_font, said, 10)


	var y: = 4.0
	var h: = size.y - 8.0
	var solid: = Color(0.012, 0.015, 0.018, 0.74 * a)
	var clear: = Color(0.012, 0.015, 0.018, 0.0)
	draw_rect(Rect2(sx, y, tw + 26.0, h), solid)
	draw_polygon(PackedVector2Array([Vector2(sx + tw + 26.0, y), Vector2(sx + tw + 86.0, y), 
		Vector2(sx + tw + 86.0, y + h), Vector2(sx + tw + 26.0, y + h)]), 
		PackedColorArray([solid, clear, clear, solid]))
	var nx: = sx + 12.0 + Dossier.words(self, Dossier.caps_font, Vector2(sx + 12.0, base - 0.5), who, 9, 
		Color(Dossier.DIM, a)) + 12.0
	Dossier.words(self, Dossier.caps_font, Vector2(nx, base - 0.5), said, 10, Color(Dossier.INK, a))




static func _radio(c: CanvasItem, m: Vector2, col: Color, air: bool) -> void :
	var body: = Rect2(m.x - 3.5, m.y - 2.5, 7.0, 7.0)
	c.draw_rect(body, col, false, 1.2)
	c.draw_line(Vector2(m.x - 1.5, m.y + 1.0), Vector2(m.x + 1.5, m.y + 1.0), col, 1.0)
	c.draw_line(Vector2(m.x + 2.0, m.y - 2.5), Vector2(m.x + 2.0, m.y - 7.0), col, 1.2)
	if air:
		c.draw_arc(Vector2(m.x + 2.0, m.y - 7.0), 2.6, - PI * 0.35, PI * 0.05, 6, col, 1.0, true)
		c.draw_arc(Vector2(m.x + 2.0, m.y - 7.0), 4.6, - PI * 0.35, PI * 0.05, 8, Color(col, col.a * 0.6), 
			1.0, true)
