class_name FieldRadar
extends Control

























const W: = 264.0

const H: = 264.0
const MARGIN: = 14.0



static var enabled: = not UserArgs.args.has("--nofieldradar")

var game: Node = null
var radar: RtsRadar = null
var _plate: PanelContainer = null

var _look_version: = -1
var _bound: Node = null

var _bound_team: = 0


func _ready() -> void :
	name = "FieldRadar"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = - W - MARGIN
	offset_right = - MARGIN
	offset_top = MARGIN
	offset_bottom = MARGIN + H


	var plate: = PanelContainer.new()
	plate.name = "Plate"
	plate.mouse_filter = Control.MOUSE_FILTER_STOP
	plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(plate)
	_plate = plate
	radar = RtsRadar.new()
	radar.name = "Radar"
	radar.follow_view = true
	radar.steer = true


	radar.scan_interval = 0.25
	plate.add_child(radar)
	_dress()
	visible = false




func _dress() -> void :
	var look: = ConsoleLook.current()
	_look_version = ConsoleLook.version
	_plate.add_theme_stylebox_override("panel", look.field_radar_box())
	for c: Node in _plate.get_children():
		if c != radar:
			_plate.remove_child(c)
			c.queue_free()
	look.dress_field_radar(_plate)




func sync(hud: Node) -> void :
	if _look_version != ConsoleLook.version:
		_dress()
	var want: = _wanted(hud)


	var side: = _bound_team
	if want:
		var v = game.get("player_team")
		side = v if v is int else 0
	if want and (_bound != game or _bound_team != side):
		_bound = game
		_bound_team = side
		radar.setup(game, side, false)
	if visible != want:
		visible = want


func _wanted(hud: Node) -> bool:

	return available(hud) and not bool(hud.get("panels_tucked"))




func available(hud: Node) -> bool:
	if not enabled:
		return false
	if game == null or not is_instance_valid(game) or not bool(hud.get("ui_on")):
		return false
	if game.get("arena") == null or game.get("cover") == null:
		return false

	if game.get("supply") != null and ( not Hunt.on or DefendCards.console()) and not RoyaleRules.on:
		return false

	if game.get("studio") != null or game.get("showcase") != null:
		return false




	var sb = game.get("sandbox")
	if sb != null and is_instance_valid(sb) and int(sb.get("phase")) == Sandbox.Phase.DEPLOY:
		return false
	for key: String in ["menu", "army_menu", "force_menu", "loadout_menu"]:
		var m = game.get(key)
		if m != null and is_instance_valid(m) and bool(m.get("visible")):
			return false
	return true



func bottom() -> float:
	return MARGIN + H
