class_name IedMarks
extends CanvasLayer
















const FIELD: = preload("res://scripts/weapons/ied_field.gd")
const PLACE: = preload("res://scripts/ui/ied_place.gd")

const LAYER: = 7

const TAB_H: = 18.0
const TAB_PAD: = 7.0
const DOT_R: = 3.2
const WORD_PX: = 10
const OVER: = 0.42

const DET_H: = 20.0
const DET_GAP: = 4.0

const WIRE_W: = 1.6
const PEG_R: = 3.4

const BODY_PX: = 13.0

var command: Node = null
var _pen: Control = null
var _ghost: MeshInstance3D = null
var _ghost_mats: = {}
var _sig: = PackedFloat64Array()

var _hits: Array = []

var _items: Array = []
var _place: = {}


var _pkey: = Vector4i(0, 0, 0, -1)
var _perr: = ""
static var _tab_box: StyleBoxFlat = null
static var _det_box: StyleBoxFlat = null


static func find(cmd) -> IedMarks:
	if cmd == null or not is_instance_valid(cmd):
		return null
	var n = cmd.get_node_or_null("IedMarks")
	return n as IedMarks if n != null else null




static func ours(g, team: int) -> Array:
	var out: Array = []
	var f = FIELD.of(g)
	if f == null:
		return out
	for id in f.bombs:
		var b: = f.bombs[id] as Ied
		if b != null and not b.blown and b.team == team:
			out.append(id)
	return out


static func ensure(cmd) -> IedMarks:
	var m: = find(cmd)
	if m != null or cmd == null:
		return m
	m = IedMarks.new()
	m.name = "IedMarks"
	m.command = cmd
	cmd.add_child(m)
	return m


func _ready() -> void :
	layer = LAYER
	_pen = Control.new()
	_pen.name = "Pen"
	_pen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pen.draw.connect(_draw_pen)
	add_child(_pen)
	Dossier.type()


func _game():
	return command.get("game") if command != null and is_instance_valid(command) else null


func _allowed(g) -> bool:
	if g == null or bool(command.get("spectating")):
		return false
	if g.get("hud") != null and g.hud != null and not bool(g.hud.get("ui_on")):
		return false
	return not bool(g.get("view_below"))


func _process(_delta: float) -> void :
	var g = _game()
	_items = []
	_place = {}
	var cam: Camera3D = null
	if g != null and _allowed(g) and g.has_method("view_camera"):
		cam = g.view_camera()

	var team: = int(g.get("player_team")) if g != null else -1
	if cam != null:
		_gather(g, cam, team)
		_ghost_step(g, cam)
	else:
		_ghost_hide()
	var sig: = PackedFloat64Array()
	if cam != null and ( not _items.is_empty() or not _place.is_empty()):
		var x: = cam.global_transform
		var vp: = _pen.get_viewport_rect().size
		sig.append_array([x.origin.x, x.origin.y, x.origin.z, x.basis.z.x, x.basis.z.z, cam.size, vp.x, vp.y, 
			float(PLACE.held)])
		for it: Dictionary in _items:
			sig.append_array([float(it.id), floorf(float(it.done) * 60.0)])
		if not _place.is_empty():
			var m: Vector2 = _place.mouse
			sig.append_array([m.x, m.y, float(_place.ok), float(_place.look), float(PLACE.pressing)])
	if sig != _sig:
		_sig = sig
		_pen.queue_redraw()



func _gather(g, cam: Camera3D, team: int) -> void :
	var f = FIELD.of(g)
	if f != null:
		for id in ours(g, team):
			var bi: = f.bombs[id] as Ied
			_items.append(_item(cam, bi.id, bi.global_position_or_at(), bi.wire_a(), bi.wire_to, bi.look, 1.0, false))
		var tn = g.get("trench")
		for id in f.pending:
			var e: Dictionary = f.pending[id]
			if int(e.team) != team:
				continue
			var done: = 0.0
			if tn != null and tn.works.has(e.cell):
				done = clampf(float(tn.works[e.cell].get("done", 0.0)), 0.0, 1.0)
			var a: = Ied.anchor(e.at, e.to, int(e.look))
			_items.append(_item(cam, int(id), e.at, a, e.to, int(e.look), done, true))
	if PLACE.in_hand(command):
		var mouse: = _pen.get_viewport().get_mouse_position()
		var at: Vector3 = PLACE.press_at if PLACE.pressing else command._ground_under_mouse()
		if at != Vector3.INF:
			var to: = Vector3.INF
			if PLACE.pressing:
				to = Ied.wire_end(at, command._ground_under_mouse(), PLACE.across(command))
			var wire: = to if to != Vector3.INF else at + PLACE.across(command) * Ied.WIRE_DEFAULT
			var key: = Vector4i(roundi(at.x * 4.0), roundi(at.z * 4.0), roundi(wire.x * 4.0) * 7919 + roundi(wire.z * 4.0), 
				PLACE.look)
			if key != _pkey:
				if PLACE.look < 0 or not IedLooks.allowed(g, at).has(PLACE.look):
					PLACE._deal(g, at)
				key.w = PLACE.look
				_pkey = key
				_perr = FIELD.place_error(g, at, wire, team)
			var look: = PLACE.look
			var err: = _perr
			var cost: = int(RtsSettings.cost(CommandLayer.Tool.IED))
			if err == "" and command.budget() < cost:
				err = "NOT ENOUGH SUPPLY"
			PLACE.why = err
			_place = {"at": at, "to": to, "look": look, "ok": err == "", "why": err, "mouse": mouse, 
				"top": cam.unproject_position(at + Vector3.UP * (float(IedLooks.HEIGHT[look]) + OVER)), 
				"a": cam.unproject_position(Ied.anchor(at, to, look) + Vector3.UP * Ied.WIRE_H) if to != Vector3.INF
					else Vector2.INF, 
				"b": cam.unproject_position(to + Vector3.UP * Ied.WIRE_H) if to != Vector3.INF else Vector2.INF}


func _item(cam: Camera3D, id: int, at: Vector3, a: Vector3, b: Vector3, look: int, done: float, staked: bool) -> Dictionary:
	var top: = at + Vector3.UP * (float(IedLooks.HEIGHT[clampi(look, 0, 5)]) + OVER)
	if cam.is_position_behind(top):
		return {"id": id, "done": done, "off": true}
	return {"id": id, "done": done, "staked": staked, "off": false, 
		"top": cam.unproject_position(top), "body": cam.unproject_position(at + Vector3.UP * 0.3), 
		"a": cam.unproject_position(a + Vector3.UP * Ied.WIRE_H), 
		"b": cam.unproject_position(b + Vector3.UP * Ied.WIRE_H)}



func hit(p: Vector2) -> Dictionary:
	for h: Dictionary in _hits:
		if (h.det as Rect2).has_area() and (h.det as Rect2).grow(3.0).has_point(p):
			return {"id": h.id, "part": "detonate"}
	for h: Dictionary in _hits:
		if (h.tag as Rect2).grow(4.0).has_point(p) or (h.body as Vector2).distance_to(p) < BODY_PX:
			return {"id": h.id, "part": "tag"}
	return {}




func _colour() -> Color:
	var g = _game()
	var t: = int(g.get("player_team")) if g != null else 0
	var force: = int(command.get("force")) if command != null and command.get("force") != null else 0
	return PlayerColour.of(t, force)


func _draw_pen() -> void :
	_hits = []
	var col: = _colour()
	for it: Dictionary in _items:
		if bool(it.off):
			continue
		_draw_one(it, col)
	if not _place.is_empty():
		_draw_place(col)


func _draw_one(it: Dictionary, col: Color) -> void :
	var staked: = bool(it.staked)
	var held: = not staked and int(it.id) == PLACE.held
	var a: Vector2 = it.a
	var b: Vector2 = it.b
	var k: = 0.62 if staked else (1.0 if held else 0.86)
	var wire: = Color(col.lightened(0.18), k)
	if staked:
		_dashes(a, b, wire, WIRE_W)
	else:
		_pen.draw_line(a, b, Color(0.0, 0.0, 0.0, 0.35 * k), WIRE_W + 2.0, true)
		_pen.draw_line(a, b, wire, WIRE_W + (0.6 if held else 0.0), true)
	_pen.draw_arc(b, PEG_R, 0.0, TAU, 20, Color(0.0, 0.0, 0.0, 0.35 * k), 3.2, true)
	_pen.draw_arc(b, PEG_R, 0.0, TAU, 20, wire, 1.4, true)
	_pen.draw_circle(a, 2.0, wire)

	var top: Vector2 = (it.top as Vector2).round()
	var body: Vector2 = it.body
	var word: = "IED"
	var w: = Dossier.width(Dossier.caps_font, word, WORD_PX)
	var tw: = TAB_PAD * 2.0 + DOT_R * 2.0 + 5.0 + w
	var tab: = Rect2(top.x - tw * 0.5, top.y - TAB_H, tw, TAB_H)
	_pen.draw_line(Vector2(top.x, tab.end.y), body.lerp(Vector2(top.x, tab.end.y), 0.25), Color(1.0, 1.0, 1.0, 0.28 * k), 1.0, true)
	_glass(tab, k, held)
	var dot: = Vector2(tab.position.x + TAB_PAD + DOT_R, tab.get_center().y)
	_pen.draw_circle(dot, DOT_R, Color(col, k))
	if staked:

		_pen.draw_arc(dot, DOT_R + 2.4, 0.0, TAU, 24, Color(1.0, 1.0, 1.0, 0.16), 1.2, true)
		var done: = float(it.done)
		if done > 0.0:
			_pen.draw_arc(dot, DOT_R + 2.4, - PI * 0.5, - PI * 0.5 + TAU * done, maxi(4, ceili(24.0 * done)), 
				Color(Dossier.INK, 0.9), 1.4, true)
	Dossier.words(_pen, Dossier.caps_font, Vector2(dot.x + DOT_R + 5.0, roundf(tab.get_center().y + WORD_PX * 0.36)), 
		word, WORD_PX, Color(Dossier.INK if not staked else Dossier.DIM, k))
	var det: = Rect2()
	if held:
		var dw: = Dossier.width(Dossier.caps_font, "DETONATE", WORD_PX) + TAB_PAD * 2.0
		det = Rect2(top.x - dw * 0.5, top.y - TAB_H - DET_GAP - DET_H, dw, DET_H)
		_detonate_pill(det)
		Dossier.words(_pen, Dossier.caps_font, Vector2(det.position.x + TAB_PAD, 
			roundf(det.get_center().y + WORD_PX * 0.36)), "DETONATE", WORD_PX, Color(1.0, 0.93, 0.91))
	if not staked:
		_hits.append({"id": int(it.id), "tag": tab, "det": det, "body": body})


func _glass(r: Rect2, k: float, lit: bool) -> void :
	if _tab_box == null:
		_tab_box = StyleBoxFlat.new()
		_tab_box.set_corner_radius_all(4)
		_tab_box.anti_aliasing = true
		_tab_box.shadow_size = 3
		_tab_box.shadow_offset = Vector2(0.0, 1.5)
	_tab_box.bg_color = Color(Dossier.GLASS, 0.8 * k)
	_tab_box.shadow_color = Color(0.0, 0.0, 0.0, 0.18 * k)
	_tab_box.border_color = Color(1.0, 1.0, 1.0, 0.3 if lit else 0.07 * k)

	if HudLook.on and HudLook.u2_rest:
		_tab_box.bg_color = Color(HudLook.SMOKE, minf(HudLook.SMOKE.a + 0.18, 1.0) * k)
		_tab_box.border_color = Color(1.0, 1.0, 1.0, 0.42 if lit else 0.14 * k)
	_tab_box.set_border_width_all(1)
	_pen.draw_style_box(_tab_box, r)


func _detonate_pill(r: Rect2) -> void :
	if _det_box == null:
		_det_box = StyleBoxFlat.new()
		_det_box.set_corner_radius_all(4)
		_det_box.anti_aliasing = true
		_det_box.set_border_width_all(1)
		_det_box.shadow_size = 3
		_det_box.shadow_offset = Vector2(0.0, 1.5)
		_det_box.shadow_color = Color(0.0, 0.0, 0.0, 0.22)
		_det_box.bg_color = Color(Dossier.BAD.darkened(0.62), 0.93)
		_det_box.border_color = Color(Dossier.BAD, 0.95)
	_pen.draw_style_box(_det_box, r)


func _dashes(a: Vector2, b: Vector2, c: Color, w: float) -> void :
	var d: = b - a
	var len: = d.length()
	if len < 1.0:
		return
	var u: = d / len
	var s: = 0.0
	while s < len:
		var e: = minf(s + 6.0, len)
		_pen.draw_line(a + u * s, a + u * e, c, w, true)
		s += 10.0



func _draw_place(col: Color) -> void :
	var ok: = bool(_place.ok)
	var c: = Color(col.lightened(0.2), 0.9) if ok else Color(Dossier.BAD, 0.9)
	if (_place.a as Vector2) != Vector2.INF:
		_pen.draw_line(_place.a, _place.b, Color(0.0, 0.0, 0.0, 0.35), WIRE_W + 2.0, true)
		_pen.draw_line(_place.a, _place.b, c, WIRE_W, true)
		_pen.draw_arc(_place.b, PEG_R, 0.0, TAU, 20, c, 1.4, true)
	var top: Vector2 = (_place.top as Vector2).round()
	var word: = "IED  ·  " + String(IedLooks.WORD[clampi(int(_place.look), 0, 5)]) if ok else String(_place.why)
	var w: = Dossier.width(Dossier.caps_font, word, WORD_PX)
	var tab: = Rect2(top.x - (w + TAB_PAD * 2.0) * 0.5, top.y - TAB_H, w + TAB_PAD * 2.0, TAB_H)
	_glass(tab, 1.0, false)
	Dossier.words(_pen, Dossier.caps_font, Vector2(tab.position.x + TAB_PAD, roundf(tab.get_center().y + WORD_PX * 0.36)), 
		word, WORD_PX, Color(Dossier.INK, 0.95) if ok else Color(Dossier.BAD.lightened(0.2), 0.98))





func _ghost_step(g, _cam: Camera3D) -> void :
	if _place.is_empty():
		_ghost_hide()
		return
	if _ghost == null:
		_ghost = MeshInstance3D.new()
		_ghost.name = "IedGhost"
		_ghost.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var host = g.get("arena")
		if host == null:
			return
		host.add_child(_ghost)
	var look: = int(_place.look)
	_ghost.mesh = IedLooks.mesh(look)
	_ghost.material_override = _ghost_mat(bool(_place.ok))
	var at: Vector3 = _place.at
	_ghost.global_position = Vector3(at.x, Terraces.y_at(at) if Terraces.on else 0.0, at.z)
	_ghost.rotation = Vector3(0.0, PLACE.yaw, 0.0)
	_ghost.visible = true


func _ghost_hide() -> void :
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.visible = false


func _ghost_mat(ok: bool) -> Material:
	if _ghost_mats.has(ok):
		return _ghost_mats[ok]
	var m: = StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if ResourceLoader.exists(IedLooks.SHEET):
		m.albedo_texture = load(IedLooks.SHEET)
	m.albedo_color = Color(0.85, 1.0, 0.88, 0.62) if ok else Color(1.0, 0.42, 0.38, 0.62)
	_ghost_mats[ok] = m
	return m


func _exit_tree() -> void :
	if _ghost != null and is_instance_valid(_ghost):
		_ghost.queue_free()
	_ghost_mats.clear()
	_tab_box = null
	_det_box = null
