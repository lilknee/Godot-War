class_name CityAssaultPlate
extends Control







const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const W: = 212.0
const H: = 50.0

const TOP: = 62.0

var c = null
var _side: = -1
var _left: = 0.0
var _need: = 1.0
var _seen: = -1
var _shown: = ""

var _towns: = false


func setup(campaign) -> void :
	c = campaign
	name = "CityAssaultPlate"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(delta: float) -> void :
	if c == null:
		return
	if c.publish_n != _seen:
		_seen = c.publish_n
		var hold: Dictionary = (c.snap.get("victory", {}) as Dictionary).get("hold", {})
		_side = int(hold.get("side", -1))
		_left = float(hold.get("left", 0.0))
		_need = maxf(float(hold.get("need", 1.0)), 1.0)
		_towns = bool(hold.get("towns", false))
	elif _side >= 0:
		_left = maxf(0.0, _left - delta * float(c.war_speed()))
	var now: = "" if _side < 0 else "%d %s" % [_side, GLASS.clock(_left)]
	if now != _shown:
		_shown = now
		queue_redraw()




func screen_parts() -> Array:
	return [Rect2((size.x - W) * 0.5, TOP, W, H)] if _side >= 0 else []


func _draw() -> void :
	if _side < 0:
		return
	Dossier.type()
	var ours: bool = _side == int(c.player_side)
	var ink: Color = GLASS.BLUE if ours else NatoSymbol.RED.lightened(0.15)
	var r: = Rect2((size.x - W) * 0.5, TOP, W, H)
	GLASS.band(self, r, 0.72, Color(0, 0, 0, 0), 40.0)
	var word: = ("HOLD THE TOWNS TO WIN" if ours else "RETAKE A TOWN") if _towns\
	else ("HOLD THE CITY TO WIN" if ours else "RETAKE A FLAG")
	var fig: = GLASS.clock(_left)
	var fw: = GLASS.figure_w(fig, word)
	GLASS.figure(self, r.position.x + (W - fw) * 0.5, r.position.y + 25.0, fig, word)
	var line: = Rect2(r.position.x + 16.0, r.end.y - 6.0, W - 32.0, 2.0)
	draw_rect(line, Color(ink, 0.2))
	draw_rect(Rect2(line.position, Vector2(line.size.x * clampf(_left / _need, 0.0, 1.0), 2.0)), ink)
