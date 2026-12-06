class_name ThreeSidesHud
extends CanvasLayer












const TOP: = 12.0
const H: = 24.0
const PAD: = 14.0
const GAP: = 22.0
const SQ: = 8.0
const OUT_PLATE: = Vector2(340.0, 46.0)

var game: Node = null
var _strip: _Strip = null
var _out: _OutPlate = null
var _sig: = ""


func setup(g: Node) -> void :
	game = g
	layer = 11
	name = "ThreeSidesHud"
	Dossier.type()
	_strip = _Strip.new()
	_strip.hud = self
	add_child(_strip)
	_out = _OutPlate.new()
	_out.hud = self
	_out.visible = false
	add_child(_out)


func _exit_tree() -> void :
	ThreeSides.strip_h = 0.0



func me() -> int:
	if game == null or game.get("cfg") == null or bool(game.cfg.spectator):
		return -1
	return int(game.get("player_team"))


func _ui_on() -> bool:
	if game == null or not is_instance_valid(game) or not ThreeSides.active(game):
		return false
	var h = game.get("hud")
	if h != null and h.get("ui_on") != null and not bool(h.ui_on):
		return false
	return not bool(game.get("_menu_backdrop")) and game.get("tester_menu") == null



func order() -> Array[int]:
	var out: Array[int] = []
	var m: = me()
	var n: int = int(game.cfg.teams)
	if m >= 0 and m < n:
		out.append(m)
	for t in n:
		if t != m:
			out.append(t)
	return out


func _process(_delta: float) -> void :
	var on: = _ui_on()

	var strip_on: = on and not ConquestHud.shown
	_strip.visible = strip_on
	ThreeSides.strip_h = (H + TOP) if strip_on else 0.0
	var m: = me()
	var i_am_out: = on and m >= 0 and ThreeSides.is_out(m) and not bool(game.get("match_over"))
	_out.visible = i_am_out
	if not on:
		return
	var vp: Vector2 = get_viewport().get_visible_rect().size
	var w: = _strip.wanted_w()
	_strip.position = Vector2(roundf((vp.x - w) * 0.5), TOP)
	_strip.size = Vector2(w, H)
	if i_am_out:

		var y: = TOP + maxf(H, ConquestHud.PLATE.y if ConquestHud.shown else 0.0) + TownBanner.TOP + TownBanner.H + 34.0
		_out.position = Vector2(roundf((vp.x - OUT_PLATE.x) * 0.5), y)
		_out.size = OUT_PLATE
	var sig: = "%d|%d|%s" % [ThreeSides.stamp, m, str(Game.TEAM_NAME)]
	if sig != _sig:
		_sig = sig
		_strip.queue_redraw()
		_out.queue_redraw()


class _Strip:
	extends Control
	var hud = null

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _word(t: int) -> String:
		return String(Game.TEAM_NAME[clampi(t, 0, Game.TEAM_NAME.size() - 1)]) + ("  OUT" if ThreeSides.is_out(t) else "")

	func wanted_w() -> float:
		var w: float = hud.PAD * 2.0
		var sides: Array[int] = hud.order()
		for k in sides.size():
			w += hud.SQ + 7.0 + Dossier.width(Dossier.caps_font, _word(sides[k]), 10)
			if k < sides.size() - 1:
				w += hud.GAP
		return w

	func _draw() -> void :
		if hud == null or hud.game == null:
			return
		Dossier.glass(self, Rect2(Vector2.ZERO, size))
		var x: float = hud.PAD
		var mid: = size.y * 0.5
		var m: int = hud.me()
		for t: int in hud.order():
			var gone: = ThreeSides.is_out(t)
			var col: Color = ThreeSides.ink_of(t)
			draw_rect(Rect2(x, mid - hud.SQ * 0.5, hud.SQ, hud.SQ), 
				Color(col, 0.35 if gone else 0.95))
			x += hud.SQ + 7.0
			var word: = _word(t)
			var ink: Color = Dossier.MUTE if gone else (Dossier.INK if t == m else Dossier.DIM)
			var w: = Dossier.words(self, Dossier.caps_font, Vector2(x, mid + 3.5), word, 10, ink)

			if t == m and not gone:
				draw_line(Vector2(x, size.y - 4.0), Vector2(x + w, size.y - 4.0), Color(col, 0.85), 1.0)
			x += w + hud.GAP


class _OutPlate:
	extends Control
	var hud = null

	func _ready() -> void :
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void :
		if hud == null or hud.game == null:
			return
		Dossier.glass(self, Rect2(Vector2.ZERO, size))
		var m: int = hud.me()
		var head: = "YOU ARE OUT"
		var why: = ThreeSides.said_reason(m, ThreeSides.why(m), true) if m >= 0 else ""
		var hw: = Dossier.width(Dossier.caps_font, head, 13)
		Dossier.words(self, Dossier.caps_font, Vector2((size.x - hw) * 0.5, 20.0), head, 13, Dossier.BAD)
		var line: = ("%s  ·  THE MATCH GOES ON" % why) if why != "" else "THE MATCH GOES ON"
		var lw: = Dossier.width(Dossier.caps_font, line, 9)
		Dossier.words(self, Dossier.caps_font, Vector2((size.x - lw) * 0.5, 36.0), line, 9, Dossier.DIM)
