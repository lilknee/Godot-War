class_name DirectStrip
extends Control

















signal pressed(which: int)

const AMMO_CHIPS: = preload("res://scripts/ui/ammo_chips.gd")

const TOP_H: = 30.0
const TOOLS_H: = 30.0
const PAD: = 16.0
const CHIP_H: = 22.0
const CHIP_GAP: = 5.0
const CHIP_X: = 10.0
const ROW_GAP: = 3.0
const FOOT: = 8.0

const POST_WORDS: = ["AUTO", "STAND", "CROUCH", "PRONE"]
const POST_MARKS: = [StanceMenu.POST_AUTO, StanceMenu.POST_STAND, StanceMenu.POST_CROUCH, StanceMenu.POST_PRONE]
const RULE_WORDS: = ["FIRE FREE", "RETURN FIRE", "HOLD FIRE"]
const RULE_MARKS: = [StanceMenu.FIRE_FREE, StanceMenu.FIRE_RETURN, StanceMenu.FIRE_HOLD]

const TOOL_OF: = [0, 1, 2, 4, 5, 6, 7, 3, -1]


var state: = {}
var age: = 99.0

var hover: = -1


func _init() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE
	size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	custom_minimum_size = Vector2(Dossier.CARD_W, TOP_H)
	visible = false


func show_state(s: Dictionary) -> void :
	if s.is_empty():
		visible = false
		state = {}
		return
	if not visible:
		visible = true
		age = 0.0
		modulate.a = 0.0
	if s != state:
		state = s
		var h: = _height()
		if not is_equal_approx(custom_minimum_size.y, h):
			custom_minimum_size = Vector2(Dossier.CARD_W, h)
			update_minimum_size()
		queue_redraw()


func _on() -> bool:
	return bool(state.get("on", false))


func _go_only() -> bool:
	return bool(state.get("go_only", false))


func _hull() -> bool:
	return bool(state.get("hull", false))


func _row_rows() -> int:
	if _go_only() or not _on():
		return 0

	if _hull():
		return 1 if not _hull_codes().is_empty() else 0
	return 5




func _hull_codes() -> Array:
	var out: Array = []
	if bool(state.get("can_smoke", true)):
		out.append(40)
	if bool(state.get("can_shell", true)):
		out.append(41)
	return out


func _height() -> float:
	var y: = 0.0 if _go_only() else TOP_H
	var rows: = _row_rows()
	if rows > 0:
		y += float(rows) * (CHIP_H + ROW_GAP)
	if _shows_go():
		y += CHIP_H + ROW_GAP
	return y + (FOOT if rows > 0 or _go_only() or _shows_go() else 0.0)


func _shows_go() -> bool:
	if _go_only() or _on():
		return true
	for e in state.get("go", []):
		if int(e[0]) > 0 or bool(e[1]):
			return true
	return false


func step(delta: float) -> void :
	if not visible or age >= Dossier.ARRIVE:
		return
	age += delta
	modulate.a = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	queue_redraw()


func _cells(n: int, y: float) -> Array:
	var w: = floorf((size.x - CHIP_X * 2.0 - CHIP_GAP * float(n - 1)) / float(n))
	var out: Array = []
	for i in n:
		out.append(Rect2(CHIP_X + float(i) * (w + CHIP_GAP), y, w, CHIP_H))
	return out



func _row_y(i: int) -> float:
	return (0.0 if _go_only() else TOP_H - 1.0) + float(i) * (CHIP_H + ROW_GAP)



func tool_rects() -> Array:
	var out: Array = []
	for r in 3:
		out.append_array(_cells(3, _row_y(2 + r)))
	return out



func _parts() -> Array:
	var out: Array = []
	var rows: = _row_rows()
	if rows == 5:
		var a: = _cells(4, _row_y(0))
		for i in 4:
			out.append([20 + i, a[i]])
		var b: = _cells(3, _row_y(1))
		for i in 3:
			out.append([30 + i, b[i]])
		var t: = tool_rects()
		for i in t.size():
			out.append([i + 1, t[i]])
	elif rows == 1:
		var codes: = _hull_codes()
		var h: = _cells(codes.size(), _row_y(0))
		for i in codes.size():
			out.append([int(codes[i]), h[i]])
	if _shows_go():
		var g: = _cells(3, _row_y(rows))
		for i in 3:
			out.append([50 + i, g[i]])
	return out


func _part_at(p: Vector2) -> int:
	for e in _parts():
		if (e[1] as Rect2).grow(2.0).has_point(p):
			return int(e[0]) if _can(int(e[0])) else -1
	if not _go_only() and p.y < TOP_H - 2.0:
		return 0
	return -1




func word_at(p: Vector2) -> String:
	var code: = -1
	for e in _parts():
		if (e[1] as Rect2).grow(2.0).has_point(p):
			code = int(e[0])
			break
	if code < 0:
		return "DIRECT" if not _go_only() and p.y < TOP_H - 2.0 else ""
	if code >= 20 and code < 24:
		return POST_WORDS[code - 20]
	if code >= 30 and code < 33:
		return RULE_WORDS[code - 30]
	if code >= 1 and code <= 9:
		var firing: = bool(state.get("firing", false))
		var field: = bool(state.get("field", false))
		return ["SMOKE", "GRENADE", "CEASE FIRE" if firing else "SUPPRESS", "BREACH", "BLOW WALL", "BOUND", "GET HIM", 
			"CLEAR" if field else "FIELD", "LENS"][code - 1]
	if code == 40:
		return "POP SMOKE"
	if code == 41:
		return "CEASE FIRE" if bool(state.get("firing", false)) else "SHELL"
	if code >= 50 and code < 53:
		return "GO %d" % (code - 49)
	return str(code)



func _can(code: int) -> bool:
	match code:
		1:
			return int(state.get("smoke", 0)) > 0
		2:
			return int(state.get("nade", 0)) > 0
		40:
			return int(state.get("smoke", 0)) > 0
	return true


func _gui_input(e: InputEvent) -> void :
	if e is InputEventMouseMotion:
		var h: = _part_at((e as InputEventMouseMotion).position)
		if h != hover:
			hover = h
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if h >= 0 else Control.CURSOR_ARROW
			queue_redraw()
	elif e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		var b: = e as InputEventMouseButton
		var i: = _part_at(b.position)
		if b.button_index == MOUSE_BUTTON_LEFT and i >= 0:
			pressed.emit(i)
		elif b.button_index == MOUSE_BUTTON_RIGHT and i >= 50 and i < 53:
			pressed.emit(i + 10)
		accept_event()


func _notification(what: int) -> void :
	if what == NOTIFICATION_MOUSE_EXIT and hover != -1:
		hover = -1
		mouse_default_cursor_shape = Control.CURSOR_ARROW
		queue_redraw()


func _chip(rr: Rect2, code: int, mark: int, word: String, left: int, lit: bool, hug_mark: = true) -> void :
	var can: = _can(code)
	var hot: = hover == code
	Dossier.tab_glass(self, rr, hot or lit)
	var k: Color = Dossier.GOLD_HI if lit else (Dossier.INK if hot else (Dossier.DIM if can else Dossier.FAINT))
	var my: = rr.position.y + rr.size.y * 0.5
	if mark >= 0:
		StanceMenu.glyph(self, mark, Vector2(rr.position.x + 11.0, my), 4.9, Color(k, 0.95 if can else 0.6), 1.1)
	var x: float = rr.position.x + (21.0 if mark >= 0 and hug_mark else 7.0)
	Dossier.words(self, Dossier.caps_font, Vector2(x, my + 3.5), word, 9, k)
	if left >= 0:
		Dossier.words(self, Dossier.num_font, Vector2(rr.end.x - 7.0, my + 4.0), str(left), 10, 
			Dossier.MUTE if can else Dossier.FAINT, true)
	if lit:
		draw_line(Vector2(rr.position.x + 4.0, rr.end.y - 0.5), Vector2(rr.end.x - 4.0, rr.end.y - 0.5), 
			Color(Dossier.GOLD, 0.9), 1.0)


func _draw() -> void :
	if state.is_empty():
		return
	Dossier.type()
	var e: = 1.0 - pow(1.0 - clampf(age / Dossier.ARRIVE, 0.0, 1.0), 3.0)
	draw_set_transform(Vector2(0.0, roundf((1.0 - e) * Dossier.RISE)))
	var on: = _on()
	var w: = size.x
	Dossier.glass(self, Rect2(Vector2.ZERO, size), Dossier.GOLD if on else Color(1.0, 1.0, 1.0, 0.0))
	if not _go_only():
		var hot: = hover == 0
		var ink: Color = Dossier.GOLD_HI if on else (Dossier.INK if hot else Dossier.DIM)
		var mid: = TOP_H * 0.5
		var base: = mid + 3.5
		StanceMenu.glyph(self, StanceMenu.DIRECT_ON, Vector2(PAD + 6.0, mid), 5.8, ink, 1.25)
		var tw: = Dossier.words(self, Dossier.caps_font, Vector2(PAD + 20.0, base), "DIRECT CONTROL", 10, ink)
		if hot:
			draw_line(Vector2(PAD + 20.0, base + 3.5), Vector2(PAD + 20.0 + tw, base + 3.5), Color(ink, 0.6), 1.0)


		AMMO_CHIPS.switch(self, Vector2(w - PAD - AMMO_CHIPS.SW.x * 0.5, mid), on, ink)
		var note: = ""
		var cur: = int(state.get("tool", -1))
		if cur == DirectControl.Kind.SUPPRESS or cur == 3:
			note = "%d M" % int(round(float(state.get("r", 0.0))))
		elif not on and int(state.get("some", 0)) > 0:
			note = "%d OF %d" % [int(state.get("some", 0)), int(state.get("n", 0))]
		if note != "":
			Dossier.words(self, Dossier.caps_font, Vector2(w - PAD - AMMO_CHIPS.SW.x - 10.0, base), note, 9, 
				Dossier.GOLD if on else Dossier.MUTE, true)
	var parts: = _parts()
	for p in parts:
		var code: = int(p[0])
		var rr: Rect2 = p[1]
		if code >= 20 and code < 24:
			_chip(rr, code, POST_MARKS[code - 20], POST_WORDS[code - 20], -1, int(state.get("post", -1)) == code - 20)
		elif code >= 30 and code < 33:
			_chip(rr, code, RULE_MARKS[code - 30], RULE_WORDS[code - 30], -1, int(state.get("rule", -1)) == code - 30)
		elif code >= 1 and code <= 9:
			_tool_chip(rr, code)
		elif code == 40:
			_chip(rr, code, StanceMenu.POP_SMOKE, "POP SMOKE", int(state.get("smoke", 0)), false)
		elif code == 41:
			var firing: = bool(state.get("firing", false))
			_chip(rr, code, StanceMenu.HULL_CEASE if firing else StanceMenu.SHELL, "CEASE FIRE" if firing else "SHELL", -1, 
				firing or int(state.get("tool", -1)) == 8)
		elif code >= 50:
			_go_chip(rr, code - 50)


func _tool_chip(rr: Rect2, code: int) -> void :
	var tool: = int(state.get("tool", -1))
	var firing: = bool(state.get("firing", false))
	var field: = bool(state.get("field", false))
	var i: = code - 1
	var words: = ["SMOKE", "GRENADE", "CEASE FIRE" if firing else "SUPPRESS", "BREACH", "BLOW WALL", "BOUND", "GET HIM", 
		"CLEAR" if field else "FIELD", "LENS"]
	var marks: = [StanceMenu.THROW_SMOKE, StanceMenu.THROW_NADE, StanceMenu.CEASE if firing else StanceMenu.SUPPRESS, 
		StanceMenu.BREACH, StanceMenu.BLOW, StanceMenu.BOUND, StanceMenu.GET_HIM, 
		StanceMenu.FIELD_CLEAR if field else StanceMenu.FIELD, StanceMenu.LENS]
	var left: = [int(state.get("smoke", 0)), int(state.get("nade", 0)), -1, -1, -1, -1, -1, -1, -1]
	var lit: bool = (TOOL_OF[i] >= 0 and tool == TOOL_OF[i]) or (i == 2 and firing) or (i == 8 and bool(state.get("lens", false)))
	_chip(rr, code, marks[i], words[i], left[i], lit)



func _go_chip(rr: Rect2, i: int) -> void :
	var go: Array = state.get("go", [[0, false], [0, false], [0, false]])
	var n: = int(go[i][0])
	var armed: = bool(go[i][1])
	var code: = 50 + i
	var hot: = hover == code
	Dossier.tab_glass(self, rr, hot or armed or n > 0)
	var my: = rr.position.y + rr.size.y * 0.5
	var k: Color = Dossier.GOLD_HI if armed else (Dossier.INK if hot or n > 0 else Dossier.DIM)
	Dossier.words(self, Dossier.caps_font, Vector2(rr.position.x + 8.0, my + 3.5), GoCodes.LETTERS[i], 10, k)
	if armed:
		Dossier.words(self, Dossier.caps_font, Vector2(rr.position.x + 22.0, my + 3.5), "WRITING", 8, Color(Dossier.GOLD, 0.9))
		if n > 0:
			Dossier.words(self, Dossier.num_font, Vector2(rr.end.x - 7.0, my + 4.0), str(n), 10, Dossier.GOLD, true)
		draw_line(Vector2(rr.position.x + 4.0, rr.end.y - 0.5), Vector2(rr.end.x - 4.0, rr.end.y - 0.5), Color(Dossier.GOLD, 0.9), 1.0)
	elif n > 0:
		StanceMenu.glyph(self, StanceMenu.GO_CODE, Vector2(rr.position.x + 28.0, my), 4.6, Color(Dossier.GOLD, 0.95), 1.0)
		Dossier.words(self, Dossier.caps_font, Vector2(rr.position.x + 37.0, my + 3.5), "GO", 9, Dossier.GOLD_HI)
		Dossier.words(self, Dossier.num_font, Vector2(rr.end.x - 7.0, my + 4.0), str(n), 10, Dossier.GOLD, true)
	else:
		Dossier.words(self, Dossier.caps_font, Vector2(rr.position.x + 22.0, my + 3.5), "GO CODE", 8, Dossier.FAINT)
