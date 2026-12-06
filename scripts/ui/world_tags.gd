class_name WorldTags
extends Control



























static var on: = not UserArgs.args.has("--oldworldtags") and not UserArgs.args.has("--oldhud")

const WORLD_WORDS: = preload("res://scripts/ui/world_words.gd")



const TOWN_LIFT: = 9.0
const BASE_LIFT: = 7.6

const NAME_PX: = 11
const LINE_PX: = 9
const PITCH: = 14.0
const PAD: = 11.0

const BAR_W: = 3.0
const BAR_IN: = 5.0

var command: Node = null

var _items: Array = []
var _sig: = PackedFloat64Array()


func _init(cmd: Node = null) -> void :
	command = cmd
	name = "WorldTags"
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	ScreenFit.allow_off(self)


func _ready() -> void :
	Dossier.type()

	for px in [NAME_PX, LINE_PX, WORLD_WORDS.PLATE_PX]:
		Dossier.caps_font.get_string_size("BEING TAKEN 42 S", HORIZONTAL_ALIGNMENT_LEFT, -1, px)


func _game() -> Node:
	if command == null or not is_instance_valid(command):
		return null
	return command.get("game")



func _allowed(g: Node) -> bool:
	if g.get("supply") == null and g.get("operation") == null:
		return false
	var hud = g.get("hud")
	if hud != null and not bool(hud.ui_on):
		return false
	return not bool(g.get("view_below")) and not SpeechBubbles.menu_up(g)


func _process(_delta: float) -> void :
	_items = []

	var g = _game()
	var cam: Camera3D = null
	if on and g != null and _allowed(g):
		cam = g.view_camera()
	if cam != null:
		_gather(g, cam)
	var sig: = PackedFloat64Array()
	if not _items.is_empty():
		var vp: = get_viewport_rect().size
		sig.append_array([vp.x, vp.y])
		for it: Dictionary in _items:
			var p: Vector2 = it.p
			sig.append_array([roundf(p.x), roundf(p.y), float(it.key)])
	if sig != _sig:
		_sig = sig
		queue_redraw()


func _gather(g, cam: Camera3D) -> void :
	var net = g.get("supply")
	if net != null:
		for t in net.towns:
			if t.tag.is_empty():
				continue
			_put(cam, t.at + Vector3.UP * TOWN_LIFT, t.tag, t.tag_bar)

		for o in net.fobs:
			if not is_instance_valid(o) or String(o.get("tag_words")) == "" or not (o as Node3D).is_visible_in_tree():
				continue
			_put(cam, (o as Node3D).global_position + Vector3.UP * BASE_LIFT, [[[String(o.tag_words), o.tag_ink]]], 
				o.tag_bar)
		for o in net.facilities:
			if not is_instance_valid(o) or String(o.get("tag_words")) == "" or not (o as Node3D).is_visible_in_tree():
				continue
			_put(cam, (o as Node3D).global_position + Vector3.UP * float(o.tag_high), [[[String(o.tag_words), o.tag_ink]]], 
				Color(0, 0, 0, 0))
	var op = g.get("operation")
	if op != null and is_instance_valid(op) and op.has_method("tag_points"):
		for e: Array in op.tag_points():
			_put(cam, e[0], [[[String(e[1]), Dossier.INK]]], Color(0, 0, 0, 0))


func _put(cam: Camera3D, at: Vector3, lines: Array, bar: Color) -> void :
	if cam.is_position_behind(at):
		return
	var key: = 0
	for line: Array in lines:
		for seg: Array in line:
			key = hash([key, String(seg[0]), (seg[1] as Color).to_rgba32()])
	key = hash([key, bar.to_rgba32()])
	_items.append({p = cam.unproject_position(at), lines = lines, bar = bar, key = key})


func _draw() -> void :
	if _items.is_empty():
		return
	Dossier.type()
	for it: Dictionary in _items:
		_pane(it.p, it.lines, it.bar)



static func _width(line: Array, px: int) -> float:
	var w: = 0.0
	for seg: Array in line:
		w += Dossier.width(Dossier.caps_font, String(seg[0]), px)
	return w




func _pane(p: Vector2, lines: Array, bar: Color) -> void :
	var lead: = PAD + (BAR_W + 6.0 if bar.a > 0.0 else 0.0)
	var w: = 0.0
	for i in lines.size():
		w = maxf(w, _width(lines[i], NAME_PX if i == 0 else LINE_PX))
	var h: = WORLD_WORDS.PLATE_H + PITCH * float(lines.size() - 1)
	var pw: = ceilf(w + lead + PAD)
	var r: = Rect2(roundf(p.x - pw * 0.5), roundf(p.y - h * 0.5), pw, h)
	HudLook.pane(self, r, 1.0, true)
	if bar.a > 0.0:
		draw_rect(Rect2(r.position.x + BAR_IN, r.position.y + BAR_IN, BAR_W, r.size.y - BAR_IN * 2.0), bar)
	var y: = r.position.y + WORLD_WORDS.PLATE_H * 0.5 + 4.0
	for i in lines.size():
		var px: = NAME_PX if i == 0 else LINE_PX
		var x: = r.position.x + lead
		for seg: Array in lines[i]:
			var s: = String(seg[0])
			x += Dossier.words(self, Dossier.caps_font, Vector2(roundf(x), roundf(y)), s, px, seg[1])
		y += PITCH



static func side_ink(c: Color) -> Color:
	return Color(c.lerp(Color.WHITE, 0.28), 1.0)
