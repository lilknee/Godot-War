class_name TownBanner
extends Control












































static var win_words_on: bool = not UserArgs.args.has("--oldtownwin")



func _same_side(t: int, me: int) -> bool:
	if game != null and game.has_method(&"allied"):
		return bool(game.allied(t, me))
	return t == me



const HUD_LOOK: = preload("res://scripts/ui/hud_look.gd")
const H: = 24.0
const TOP: = 12.0
const PAD: = 11.0
const TITLE_SIZE: = 9
const BIG_SIZE: = 11

const REFRESH: = 0.25

const FLASH_TIME: = 1.4



static var COL_HELD: = Color(0.36, 0.58, 0.88)
static var COL_LOST: = Color(1.0, 0.5, 0.44)

static var COL_OPEN: = Color(0.91, 0.78, 0.52)

static var COL_PLATE: = Color(0.016, 0.02, 0.025, 0.48)
static var COL_TEXT: = Color(0.955, 0.958, 0.955)
static var COL_DIM: = Color(0.77, 0.79, 0.81)

static var enabled: = not UserArgs.args.has("--notownbanner")

var game: Node = null
var _t: = 0.0
var _refresh_t: = 0.0
var _flash: = 0.0


var _held_was: = -1

var _above_was: = -1.0

var _title: = ""
var _sub: = ""
var _accent: = COL_OPEN
var _filled: = false
var _big: = ""
var _big_sub: = ""
var _event: = ""
var _event_col: = COL_OPEN

var _right: = ""
var _right_col: = COL_OPEN
var _pill: StyleBoxFlat = null

var _clock: = ""

var _clock_s: = -1


func _ready() -> void :
	name = "TownBanner"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_TOP)


	_pill = StyleBoxFlat.new()
	_pill.bg_color = COL_PLATE
	_pill.corner_radius_top_right = 7
	_pill.corner_detail = 1
	_pill.shadow_color = Color(0.0, 0.0, 0.0, 0.16)
	_pill.shadow_size = 8
	_pill.shadow_offset = Vector2(0.0, 2.0)

	if HUD_LOOK.on:
		_pill.bg_color = HUD_LOOK.SMOKE
		_pill.set_corner_radius_all(HUD_LOOK.R_PANE)
		_pill.corner_detail = 6
		_pill.shadow_color = HUD_LOOK.SHADOW
		_pill.shadow_size = 12
		_pill.shadow_offset = Vector2(0.0, 4.0)
	_fit(160.0)
	visible = false




func sync(hud: Node, delta: float) -> void :
	var want: = _wanted(hud)
	if visible != want:
		visible = want
		_refresh_t = 0.0
	if not want:
		return
	_t += delta


	if HUD_LOOK.on:
		var secs: = maxi(int(float(game.get("_round_t"))), 0)
		if secs != _clock_s:
			_clock_s = secs
			_clock = "%d:%02d" % [floori(float(secs) / 60.0), secs % 60]
			_fit(_width())
			queue_redraw()
	_refresh_t -= delta
	if _refresh_t <= 0.0:
		_refresh_t = REFRESH
		_read()



	var above: = ThreeSides.strip_h + (ConquestHud.PLATE.y + ConquestHud.TOP if ConquestHud.shown else 0.0)
	if not is_equal_approx(above, _above_was):
		_above_was = above
		_fit(_width())
		queue_redraw()
	if _flash > 0.0:
		_flash = maxf(_flash - delta / FLASH_TIME, 0.0)
		queue_redraw()


func _wanted(hud: Node) -> bool:
	if not enabled:
		return false
	if game == null or not is_instance_valid(game) or not bool(hud.get("ui_on")):
		return false
	var net = game.get("supply")
	if net == null or not is_instance_valid(net) or (net.towns as Array).is_empty():
		return false
	var cfg = game.get("cfg")
	if cfg != null and bool(cfg.get("spectator")):
		return false
	if game.get("studio") != null or game.get("showcase") != null:
		return false
	for key: String in ["menu", "army_menu", "force_menu", "loadout_menu"]:
		var m = game.get(key)
		if m != null and is_instance_valid(m) and bool(m.get("visible")):
			return false
	return true




func _read() -> void :
	var v = game.get("player_team")
	var st: Dictionary = game.supply.town_state(v if v is int else 0)
	var word: = String(st.word)
	var pct: = int(st.pct)
	var towns: = int(st.towns)
	var held: = int(st.held)
	var theirs: = int(st.theirs)
	var hold_s: = roundi(maxf(RtsSettings.i().capture_time, 1.0))
	var title: = ""
	var sub: = ""
	var accent: = COL_OPEN
	var big: = "+%d%%" % pct
	var big_sub: = ""
	var right: = big
	var right_col: = COL_DIM
	if held > 0:
		title = ("%s HELD" % word) if towns == 1\
		else ("%d OF %d %sS HELD" % [held, towns, word])
		sub = "SUPPLY BONUS ON EVERY DELIVERY"
		accent = COL_HELD

		big = "+%d%%" % int(st.get("total", pct * held))
		big_sub = "SUPPLY"
		right = big
		right_col = COL_HELD
	elif theirs > 0:
		title = ("ENEMY HOLDS %s" % word) if towns == 1\
		else ("ENEMY HOLDS %d %sS" % [theirs, word])
		sub = "HOLD ITS SQUARE %ds TO TAKE IT" % hold_s
		accent = COL_LOST
		big_sub = "TO THEM"
		right = ""
	else:
		title = ("%s UNHELD" % word) if towns == 1 else ("%d %sS UNHELD" % [towns, word])
		sub = "HOLD ITS SQUARE %ds TO TAKE IT" % hold_s
		big_sub = "IF HELD"
	var event: = ""
	var event_col: = accent
	if String(st.event) != "":
		event = "%s  %ds" % [String(st.event), int(st.left)]
		match String(st.event):
			"BEING TAKEN", "ENEMY TAKING":
				event_col = COL_LOST
			"CONTESTED":
				event_col = COL_OPEN
			_:
				event_col = COL_HELD
		right = event
		right_col = event_col



	if win_words_on and towns > 0 and held >= towns and String(st.event) == "" and game.supply.rts_conquest == null:
		var left: = 0
		var me: = int(v) if v is int else 0
		for t in game.cfg.teams:
			if int(t) != me and not ThreeSides.is_out(int(t)) and not _same_side(int(t), me):
				left += int(game.supply.fob_count(int(t)))
		if left > 0:
			right = "THEIR LAST BASE TO WIN" if left == 1 else "%d BASES OF THEIRS LEFT" % left
			right_col = COL_OPEN
	if _held_was >= 0 and held > _held_was:
		_flash = 1.0
	_held_was = held
	var filled: = held > 0 or theirs > 0
	if [title, sub, accent, filled, big, big_sub, event, event_col, right, right_col]\
	!= [_title, _sub, _accent, _filled, _big, _big_sub, _event, _event_col, 
			_right, _right_col]:
		_title = title
		_sub = sub
		_accent = accent
		_filled = filled
		_big = big
		_big_sub = big_sub
		_event = event
		_event_col = event_col
		_right = right
		_right_col = right_col
		_fit(_width())
		queue_redraw()



func _width() -> float:
	Dossier.type()
	var w: = PAD + 15.0 + Dossier.width(Dossier.caps_font, _title, TITLE_SIZE) + _clock_w()
	if _right != "":
		w += 10.0 + Dossier.width(_right_font(), _right, BIG_SIZE)
	return ceilf(w + PAD)



func _clock_w() -> float:
	if _clock == "":
		return 0.0
	return ceilf(Dossier.width(Dossier.num_font, _clock, 12)) + 19.0



func _right_font() -> Font:
	return Dossier.caps_font if _event != "" else Dossier.num_font


func _fit(w: float) -> void :
	offset_left = - w * 0.5
	offset_right = w * 0.5

	var top: = TOP + (ConquestHud.PLATE.y + ConquestHud.TOP if ConquestHud.shown else 0.0)

	top += ThreeSides.strip_h
	offset_top = top
	offset_bottom = top + H


func _draw() -> void :
	if _title == "":
		return
	Dossier.type()
	var r: = Rect2(Vector2.ZERO, size)
	draw_style_box(_pill, r)
	if HUD_LOOK.on:
		HUD_LOOK.rim(self, r)
	if _flash > 0.0:
		var lit: = _pill.duplicate() as StyleBoxFlat
		lit.bg_color = Color(_accent, 0.2 * _flash)
		lit.shadow_size = 0
		draw_style_box(lit, r)


	var fx: = PAD + 1.0
	if _clock != "":
		var cw: = _clock_w()
		Dossier.words(self, Dossier.num_font, Vector2(PAD, roundf(size.y * 0.5 + 4.5)), _clock, 12, COL_TEXT)
		draw_line(Vector2(PAD + cw - 9.5, 5.0), Vector2(PAD + cw - 9.5, size.y - 5.0), Color(1.0, 1.0, 1.0, 0.2), 1.0)
		fx += cw
	draw_line(Vector2(fx, 6.0), Vector2(fx, size.y - 6.0), Color(COL_TEXT, 0.7), 1.0, true)
	var pennant: = PackedVector2Array([Vector2(fx, 6.0), Vector2(fx + 8.5, 9.2), 
		Vector2(fx, 12.4)])
	if _filled:
		draw_colored_polygon(pennant, _accent)
	else:
		pennant.append(pennant[0])
		draw_polyline(pennant, _accent, 1.1, true)
	var base: = roundf(size.y * 0.5 + 3.5)
	var x: = fx + 14.0
	x += Dossier.words(self, Dossier.caps_font, Vector2(x, base), _title, TITLE_SIZE, COL_TEXT)
	if _right == "":
		return
	Dossier.words(self, _right_font(), Vector2(x + 10.0, base), _right, BIG_SIZE, _right_col)
