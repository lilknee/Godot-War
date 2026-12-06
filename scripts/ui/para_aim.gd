class_name ParaAim
extends RefCounted











static var OK_COL: = Color(0.46, 0.88, 0.42, 0.95)
static var BAD_COL: = Color(0.96, 0.36, 0.3, 0.95)


const WORLD_WORDS: = preload("res://scripts/ui/world_words.gd")
static var REACH_COL: = Color(0.46, 0.88, 0.42, 0.3)
static var RUN_COL: = Color(0.86, 0.92, 0.8, 0.55)
static var INK: = Color(0.04, 0.03, 0.02, 0.85)

var cl = null
var active: = false

var pin: = Vector3.INF
var _why: = ""
var _at: = Vector3.INF
var _why_at: = Vector3.INF


func _init(layer) -> void :
	cl = layer


func _point() -> Vector3:
	return pin if pin != Vector3.INF else cl._ground_under_mouse()


func open() -> void :
	active = true
	_why_at = Vector3.INF


func close() -> void :
	active = false
	_at = Vector3.INF



func input(e: InputEvent) -> bool:
	if not active:
		return false
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		close()
		return true
	if not (e is InputEventMouseButton):
		return false
	var mb: = e as InputEventMouseButton
	match mb.button_index:
		MOUSE_BUTTON_LEFT:
			if not mb.pressed:
				return true
			var at: Vector3 = _point()
			if at == Vector3.INF:
				return true
			at = Vector3(at.x, 0.0, at.z)
			var why: = why_here(at)
			if why != "":

				_why = why
				return true
			close()
			cl._commit_sf(at)
			return true
		MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				close()
			return true
	return false



func why_here(at: Vector3) -> String:
	var g = cl.game
	if g == null:
		return "NO MATCH"
	var why: = SpecialForces.why_not(g, cl.team, at)
	if why != "":
		return why
	var busy: = SpecialForces.busy_words(g, cl.team, int(cl.force))
	return busy



func draw(im: ImmediateMesh) -> void :
	if not active or cl.game == null:
		return
	var at: Vector3 = _point()
	if at == Vector3.INF:
		return
	at = Vector3(at.x, 0.14, at.z)
	_at = at

	if _why_at == Vector3.INF or Vector2(at.x - _why_at.x, at.z - _why_at.z).length() > 1.5:
		_why = why_here(Vector3(at.x, 0.0, at.z))
		_why_at = at
	cl._line_begin(im)
	var g = cl.game
	for a: Vector3 in SpecialForces.bases(g, cl.team):
		_ring(im, Vector3(a.x, 0.14, a.z), SpecialForces.FOB_R, REACH_COL, 192, 3)
	var col: = OK_COL if _why == "" else BAD_COL
	var px: float = cl._px_metres(at, 1.0)
	if px > 0.0:
		_ring(im, at, SpecialForces.ZONE_R + px * 1.6, INK, 64, 1)
	_ring(im, at, SpecialForces.ZONE_R, col, 64, 1)
	_ring(im, at, SpecialForces.ZONE_R * 0.35, Color(col, col.a * 0.6), 32, 2)
	for d: Vector3 in [Vector3(1, 0, 1), Vector3(1, 0, -1)]:
		var dd: = d.normalized() * 3.2
		_seg(im, at - dd, at + dd, col)
	_run(im, at, col)



func _run(im: ImmediateMesh, at: Vector3, col: Color) -> void :
	var from: Vector3 = ParaDrop.home_of(cl.game, cl.team)
	var dir: = Vector3(at.x - from.x, 0.0, at.z - from.z)
	if dir.length() < 2.0:
		return
	dir = dir.normalized()
	var side: = Vector3( - dir.z, 0.0, dir.x)
	var a: = at - dir * 150.0
	var b: = at + dir * 60.0
	var steps: = 26
	var rc: = Color(RUN_COL, RUN_COL.a if col == OK_COL else RUN_COL.a * 0.5)
	for i in steps:
		if i % 2 == 1:
			continue
		_seg(im, a.lerp(b, float(i) / float(steps)), a.lerp(b, float(i + 1) / float(steps)), rc)
	for k in 3:
		var tip: = at - dir * (SpecialForces.ZONE_R + 22.0 + 30.0 * float(k))
		for s_: float in [-1.0, 1.0]:
			_seg(im, tip, tip - dir * 5.0 + side * (4.0 * s_), rc)


func _ring(im: ImmediateMesh, c: Vector3, r: float, col: Color, n: int, dash: int) -> void :
	for i in n:
		if dash > 1 and i % dash != 0:
			continue
		var a0: = TAU * float(i) / float(n)
		var a1: = TAU * float(i + 1) / float(n)
		_seg(im, c + Vector3(cos(a0), 0.0, sin(a0)) * r, c + Vector3(cos(a1), 0.0, sin(a1)) * r, col)


func _seg(im: ImmediateMesh, p0: Vector3, p1: Vector3, col: Color) -> void :
	im.surface_set_color(col)
	im.surface_add_vertex(p0)
	im.surface_set_color(col)
	im.surface_add_vertex(p1)



func draw_words(overlay: Control) -> void :
	if not active or cl.game == null or _at == Vector3.INF:
		return
	var cam: Camera3D = cl.game.view_camera()
	if cam == null or cam.is_position_behind(_at):
		return
	var price: = int(ceil(float(ParaDrop.price_for(cl.game, cl.team))))
	var text: = ("SPECIAL FORCES  %s" % _thousands(price)) if _why == "" else _why
	var font: = ThemeDB.fallback_font
	var fs: = 15
	var w: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var vs: = overlay.get_viewport_rect().size
	var m2: = cam.unproject_position(_at)
	if WORLD_WORDS.on:
		WORLD_WORDS.plate(overlay, WORLD_WORDS.old_centre(m2.x, clampf(m2.y + 46.0, 30.0, vs.y - 12.0)), text, 
			WORLD_WORDS.Tone.SAY if _why == "" else WORLD_WORDS.refusal(_why), true)
		return
	var p: = Vector2(clampf(m2.x - w * 0.5, 12.0, vs.x - w - 12.0), clampf(m2.y + 46.0, 30.0, vs.y - 12.0))
	overlay.draw_rect(Rect2(p + Vector2(-8.0, - float(fs) - 3.0), Vector2(w + 16.0, float(fs) + 11.0)), Color(0.0, 0.0, 0.0, 0.62))
	overlay.draw_string(font, p, text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, OK_COL if _why == "" else BAD_COL)


static func _thousands(n: int) -> String:
	var s: = str(absi(n))
	var out: = ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if n < 0 else "") + s + out
