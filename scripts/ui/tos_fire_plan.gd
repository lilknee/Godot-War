class_name TosFirePlan
extends Node3D























static var COL: = Color(1.0, 0.44, 0.2, 0.92)
static var BAD: = Color(0.62, 0.62, 0.66, 0.55)


const WORLD_WORDS: = preload("res://scripts/ui/world_words.gd")
static var LIVE: = Color(1.0, 0.7, 0.4, 0.8)


const SHOWN_MAX: = 30.0

const FULL: = "NO ROCKETS LEFT TO PLACE"

var command: Node = null
var launcher: TosLauncher = null
var points: Array = []


var _fired_by: TosLauncher = null
var _fired: Array = []
var _fired_t: = 0.0
var _open: = false
var _marks: MeshInstance3D = null
var _words: Control = null
var _why: = ""
var _why_t: = 0.0


func setup(cmd: Node) -> void :
	command = cmd
	_marks = MeshInstance3D.new()
	_marks.mesh = ImmediateMesh.new()
	_marks.material_override = cmd.get("_ghost_mat")
	_marks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marks.layers = 1 | TunnelNet.LAYER
	add_child(_marks)
	var cl: = CanvasLayer.new()
	cl.layer = CommandLayer.SHARP_LAYER
	add_child(cl)
	_words = Control.new()
	_words.set_anchors_preset(Control.PRESET_FULL_RECT)
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_words.draw.connect(_draw_words)
	cl.add_child(_words)
	set_process(false)


func is_open() -> bool:
	return _open and launcher != null and is_instance_valid(launcher)



func open(l: TosLauncher) -> void :
	launcher = l
	points.clear()
	_open = true
	_why = ""
	set_process(true)


func close() -> void :
	_open = false
	points.clear()
	launcher = null
	_why = ""
	if _fired_by == null:
		_clear_marks()



func input(e: InputEvent) -> bool:
	if not is_open():
		return false
	if e is InputEventKey and e.pressed and not e.echo:
		match (e as InputEventKey).keycode:
			KEY_ESCAPE:
				close()
				return true
			KEY_BACKSPACE:
				if not points.is_empty():
					points.pop_back()
				return true
			KEY_ENTER, KEY_KP_ENTER:
				command.call("_commit_tos_plan", launcher.veh, points.duplicate())
				return true
		return false
	if not (e is InputEventMouseButton) or not e.pressed:
		return false
	match (e as InputEventMouseButton).button_index:
		MOUSE_BUTTON_LEFT:
			var at: Vector3 = command.call("_ground_under_mouse")
			if at == Vector3.INF:
				return true
			add_point(at)
			return true
		MOUSE_BUTTON_RIGHT:
			close()
			return true
	return false



func add_point(at: Vector3) -> bool:
	if not is_open():
		return false
	if points.size() >= _most():
		_say(FULL)
		return false
	var why: = launcher.refusal(at)
	if why != "":
		_say(why)
		return false
	points.append(Vector3(at.x, at.y, at.z))
	return true



func _most() -> int:
	return mini(TosLauncher.MAX_POINTS, launcher.rounds) if launcher != null else 0



func fired(l: TosLauncher, pts: Array) -> void :
	_fired_by = l
	_fired = []
	for i in pts.size():
		_fired.append([pts[i], 1 if i < l.rounds else 0])
	_fired_t = 0.0
	set_process(true)



func chip(l: TosLauncher) -> Dictionary:
	if is_open() and launcher == l:
		if points.is_empty():
			return {"on": true, "word": "FIRE MISSION", "note": "CLICK THE PLACES TO HIT", 
				"ok": true, "noun": l.label()}
		return {"on": true, "word": "FIRE", "note": "%d OF %d ROCKETS" % [points.size(), l.rounds], 
			"ok": true, "noun": l.label()}
	var note: = "%d ROCKETS" % l.rounds
	if l.rounds <= 0:
		note = "NO ROCKETS"
	elif not l.can_aim():
		note = "RE-ARMING" if l.state == GradLauncher.State.REARM_DRIVE\
		or l.state == GradLauncher.State.REARM_LOAD else "FIRING"

		if l.stuck_note() != "":
			note = l.stuck_note()
	return {"on": false, "word": "FIRE MISSION", "note": note, "ok": l.can_aim(), 
		"noun": l.label()}


func _say(why: String) -> void :
	_why = why
	_why_t = 1.4


func _process(delta: float) -> void :
	_why_t = maxf(_why_t - delta, 0.0)

	if _open and (launcher == null or not is_instance_valid(launcher) or launcher.veh == null
			or not is_instance_valid(launcher.veh) or launcher.veh.dead
			or not (command.get("selected_vehicles") as Array).has(launcher.veh)):
		close()


	if _fired_by != null:
		_fired_t += delta
		var done: = not is_instance_valid(_fired_by) or _fired_by.veh == null\
		or not is_instance_valid(_fired_by.veh) or _fired_by.veh.dead
		if not done:
			if Net.puppet():
				done = _fired_t > minf(SHOWN_MAX, 6.0 + float(TosLauncher.TOS_ROUNDS)
					* TosLauncher.TOS_CADENCE * 1.6)
			else:
				done = _fired_t > 1.0 and _fired_by.plan_left() <= 0
		if done:
			_fired_by = null
			_fired.clear()
	if not _open and _fired_by == null:
		_clear_marks()
		set_process(false)
		return
	_draw_marks()
	_words.queue_redraw()


func _clear_marks() -> void :
	if _marks != null:
		(_marks.mesh as ImmediateMesh).clear_surfaces()
	if _words != null:
		_words.queue_redraw()




func _draw_marks() -> void :
	var im: = _marks.mesh as ImmediateMesh
	im.clear_surfaces()
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	var any: = false
	if is_open():
		var gun: = launcher.gun_position()
		if gun != Vector3.INF:

			_ring(im, gun, launcher.reach_max(), Color(COL.r, COL.g, COL.b, 0.3), 64)
			_ring(im, gun, launcher.reach_min(), Color(BAD.r, BAD.g, BAD.b, 0.35), 40)
			any = true
		var from: = gun
		for i in points.size():
			var p: Vector3 = points[i]
			_point(im, p, COL, i == 0)
			if from != Vector3.INF:
				_dash(im, from, p, Color(COL.r, COL.g, COL.b, 0.42))
			from = p
			any = true

		var at: Vector3 = command.call("_ground_under_mouse")
		if at != Vector3.INF:
			var ok: = launcher.refusal(at) == "" and points.size() < _most()
			var c: = Color(COL.r, COL.g, COL.b, 0.55) if ok else BAD
			_ring(im, at, TosLauncher.POINT_SHEAF, c, 22)
			_cross(im, at, TosLauncher.POINT_SHEAF * 0.45, c)
			if ok and from != Vector3.INF:
				_dash(im, from, at, Color(c.r, c.g, c.b, 0.25))
			any = true
	if _fired_by != null and is_instance_valid(_fired_by):
		var live: Array = _fired_by.plan if not Net.puppet() else []
		for i in _fired.size():
			var p: Vector3 = _fired[i][0]
			var left: = _left_at(i)
			if left <= 0 and not Net.puppet():
				continue
			var hot: = not Net.puppet() and live.size() > 0 and _fired_by.on_point() == i
			_point(im, p, LIVE if hot else Color(LIVE.r, LIVE.g, LIVE.b, 0.5), hot)
			any = true
	if not any:

		im.surface_add_vertex(Vector3.ZERO)
		im.surface_add_vertex(Vector3.ZERO)
	im.surface_end()




func _left_at(i: int) -> int:
	if _fired_by == null or Net.puppet():
		return int(_fired[i][1])
	return _fired_by.owed_to(i)


func _point(im: ImmediateMesh, p: Vector3, c: Color, first: bool) -> void :
	var r: = TosLauncher.POINT_SHEAF
	_ring(im, p, r, c, 26)
	_ring(im, p, r * 1.02, Color(c.r, c.g, c.b, c.a * 0.5), 26)
	_ring(im, p, r * 0.45, Color(c.r, c.g, c.b, c.a * 0.6), 14)
	if first:
		_ring(im, p, r * 1.35, Color(c.r, c.g, c.b, c.a * 0.35), 30)
	_cross(im, p, r * 0.3, c)


func _ring(im: ImmediateMesh, at: Vector3, r: float, c: Color, steps: int) -> void :
	var y: = at.y + 0.12
	for i in steps:
		var a: = TAU * float(i) / float(steps)
		var b: = TAU * float(i + 1) / float(steps)
		im.surface_set_color(c)
		im.surface_add_vertex(Vector3(at.x + cos(a) * r, y, at.z + sin(a) * r))
		im.surface_set_color(c)
		im.surface_add_vertex(Vector3(at.x + cos(b) * r, y, at.z + sin(b) * r))


func _cross(im: ImmediateMesh, at: Vector3, r: float, c: Color) -> void :
	var y: = at.y + 0.12
	for d in [Vector3(1.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0)]:
		im.surface_set_color(c)
		im.surface_add_vertex(Vector3(at.x, y, at.z) - d * r)
		im.surface_set_color(c)
		im.surface_add_vertex(Vector3(at.x, y, at.z) + d * r)


func _dash(im: ImmediateMesh, a: Vector3, b: Vector3, c: Color) -> void :
	var flat: = Vector3(b.x - a.x, 0.0, b.z - a.z)
	var d: = flat.length()
	if d < 0.5:
		return
	var dir: = flat / d
	var y: = maxf(a.y, b.y) + 0.12
	var s: = 0.0
	while s < d:
		var e: = minf(s + 2.2, d)
		im.surface_set_color(c)
		im.surface_add_vertex(Vector3(a.x + dir.x * s, y, a.z + dir.z * s))
		im.surface_set_color(c)
		im.surface_add_vertex(Vector3(a.x + dir.x * e, y, a.z + dir.z * e))
		s += 4.0



func _draw_words() -> void :
	if command == null or command.game == null:
		return
	var cam: Camera3D = command.game.view_camera()
	if cam == null:
		return
	var font: = ThemeDB.fallback_font

	if WORLD_WORDS.on and HudLook.u2_rest:
		Dossier.type()
		font = Dossier.num_font
	if is_open():
		for i in points.size():
			_tag(cam, font, points[i], "%d" % (i + 1), "", COL)
		var at: Vector3 = command.call("_ground_under_mouse")
		if at != Vector3.INF and not cam.is_position_behind(at):
			var text: = ""
			if _why_t > 0.0 and _why != "":
				text = _why
			else:
				var r: = launcher.refusal(at)
				if r != "":
					text = r
				elif points.size() >= _most():
					text = FULL
				else:
					text = "POINT %d OF %d" % [points.size() + 1, _most()]
			var sp: = cam.unproject_position(at + Vector3(0.0, 0.0, TosLauncher.POINT_SHEAF * 1.6))
			_plate(font, sp, text, COL if text.begins_with("POINT") else BAD)
	if _fired_by != null and is_instance_valid(_fired_by):
		for i in _fired.size():
			var left: = _left_at(i)
			if left <= 0:
				continue
			_tag(cam, font, _fired[i][0], "%d" % (i + 1), "", LIVE)


func _tag(cam: Camera3D, font: Font, p: Vector3, num: String, rockets: String, c: Color) -> void :
	if cam.is_position_behind(p):
		return
	var sp: = cam.unproject_position(p)
	var fs: = 15
	var w: = font.get_string_size(num, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_words.draw_string_outline(font, sp + Vector2( - w * 0.5, 5.0), num, 
		HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0.0, 0.0, 0.0, 0.7))
	_words.draw_string(font, sp + Vector2( - w * 0.5, 5.0), num, 
		HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.95, 0.88, c.a))
	if rockets == "":
		return
	var rs: = 11
	var rw: = font.get_string_size(rockets, HORIZONTAL_ALIGNMENT_LEFT, -1, rs).x
	var top: = cam.unproject_position(p + Vector3(0.0, 0.0, - TosLauncher.POINT_SHEAF * 1.25))
	_words.draw_string_outline(font, top + Vector2( - rw * 0.5, 0.0), rockets, 
		HORIZONTAL_ALIGNMENT_LEFT, -1, rs, 3, Color(0.0, 0.0, 0.0, 0.6))
	_words.draw_string(font, top + Vector2( - rw * 0.5, 0.0), rockets, 
		HORIZONTAL_ALIGNMENT_LEFT, -1, rs, c)


func _plate(font: Font, sp: Vector2, text: String, c: Color) -> void :
	if WORLD_WORDS.on:

		WORLD_WORDS.plate(_words, sp + Vector2(0.0, 9.0), text, 
			WORLD_WORDS.Tone.SAY if c == COL else WORLD_WORDS.refusal(text))
		return
	var fs: = 14
	var w: = font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var r: = Rect2(sp + Vector2( - w * 0.5 - 8.0, -2.0), Vector2(w + 16.0, 22.0))
	_words.draw_rect(r, Color(0.04, 0.05, 0.06, 0.62))
	_words.draw_string(font, sp + Vector2( - w * 0.5, 14.0), text, HORIZONTAL_ALIGNMENT_LEFT, 
		-1, fs, Color(c.r, c.g, c.b, 0.98))
