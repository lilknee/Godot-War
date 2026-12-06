class_name SandboxView
extends Node


































enum Show{OFF, HELD, ALL}
const SHOW_WORD: = ["OFF", "HELD", "ALL"]

const CADENCE: = 0.1
const CADENCE_ALL: = 0.2

const Y_LOW: = 0.12
const Y_HI: = 0.16
const RIBBON: = 0.18
const ARC_STEPS: = 28
const ARC_STEPS_ALL: = 12


static var ROLE_COL: = [Color(0.8, 0.82, 0.86), Color(0.55, 0.85, 1.0), Color(0.62, 0.7, 0.8), 
	Color(1.0, 0.74, 0.25), Color(0.3, 0.95, 0.85), Color(1.0, 0.36, 0.3), Color(0.62, 0.62, 0.66), 
	Color(0.95, 0.95, 0.95), Color(0.8, 0.82, 0.86)]
static var FIRE_COL: = Color(1.0, 0.56, 0.22)
static var TAPE_COL: = Color(1.0, 0.92, 0.55)

const TRENCH_REST: = preload("res://scripts/ai/trench_rest.gd")

var sb: Sandbox = null
var game: Game = null
var sight: int = Show.OFF
var paths: int = Show.OFF
var aims: int = Show.OFF
var plans: = false

var fog_side: = -1

var measuring: = false
var tape_a: = Vector3.INF
var tape_b: = Vector3.INF
var _taping: = false

var _mesh: MeshInstance3D = null
var _layer: CanvasLayer = null
var _labels: _Labels = null
var _t: = 0.0
var _im: ImmediateMesh = null

var label_list: Array = []

var builds: = 0
var last_marks: = 0


func setup(s: Sandbox) -> void :
	sb = s
	game = s.game
	name = "SandboxView"
	_mesh = MeshInstance3D.new()
	_mesh.name = "SandboxViewMarks"
	_im = ImmediateMesh.new()
	_mesh.mesh = _im
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.no_depth_test = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh.material_override = m
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mesh.visible = false
	game.add_child(_mesh)
	_layer = CanvasLayer.new()
	_layer.name = "SandboxViewLabels"
	_layer.layer = 19
	add_child(_layer)
	_labels = _Labels.new()
	_labels.view = self
	_labels.mouse_filter = Control.MOUSE_FILTER_IGNORE

	ScreenFit.allow_off(_labels)
	_layer.add_child(_labels)
	_labels.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _exit_tree() -> void :
	if _mesh != null and is_instance_valid(_mesh):
		_mesh.queue_free()
	if game != null and fog_side >= 0:
		set_fog(-1)



func drawing() -> bool:
	return sight != Show.OFF or paths != Show.OFF or aims != Show.OFF or plans\
	or tape_a != Vector3.INF or measuring


func _process(delta: float) -> void :
	if game == null:
		return
	var ui = game.hud.get("ui_on") if game.hud != null else true
	_layer.visible = ui != false
	if not drawing():
		if _mesh.visible:
			_mesh.visible = false
			label_list.clear()
			_labels.queue_redraw()
		return
	_t -= delta
	if _t > 0.0 and not _taping:
		_labels.queue_redraw()
		return
	var all: = sight == Show.ALL or paths == Show.ALL or aims == Show.ALL
	_t = CADENCE_ALL if all else CADENCE
	rebuild()



func rebuild() -> void :
	_im.clear_surfaces()
	label_list.clear()
	last_marks = 0
	var lines: Array = []
	var tris: Array = []
	var held: = _held_units()
	if sight != Show.OFF:
		for u in _units(sight, held):
			_sight_of(u, lines, tris, sight == Show.HELD)
	if paths != Show.OFF:
		for u in _units(paths, held):
			_path_of(u, lines, tris, paths == Show.HELD)
	if aims != Show.OFF:
		for u in _units(aims, held):
			_aim_of(u, lines, tris, aims == Show.HELD)
	if plans:
		_plans(tris)
	if tape_a != Vector3.INF and tape_b != Vector3.INF:
		_tape(tris)
	_flush(lines, tris)
	_mesh.visible = last_marks > 0
	builds += 1
	_labels.queue_redraw()



func _held_units() -> Array:
	if sb.mind != null:
		return sb.mind.held()
	return []


func _units(show: int, held: Array) -> Array:
	if show == Show.HELD:
		return held
	var out: Array = []
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and s.carrier == null:
			out.append(s)
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead:
			out.append(v)
	return out






static func man_reach(s: Soldier) -> Dictionary:
	var b = s.brain
	var roof: = float(b.roof_k) if b != null and is_instance_valid(b) else 1.0
	var seen: float = s.cls.sight_range * TRENCH_REST.reach_k(s) * roof
	var dark: = NightSight.dark_reach(s.cls.kind, seen)
	var fr: = float(b.fire_reach) if b != null and is_instance_valid(b) else 1.0
	var rockets: bool = s.cls.rockets > 0
	return {"sight": seen, "dark": dark if dark < seen else INF, "close": SoldierBrain.CLOSE_AWARENESS, 
		"aim": seen * fr if fr < 0.999 else 0.0, 
		"rocket": SoldierBrain.ARMOUR_SHOT_RANGE * roof if rockets else 0.0, 
		"rocket_sight": SoldierBrain.ARMOUR_SIGHT * roof if rockets else 0.0, 
		"fov": acos(SoldierBrain.FOV_COS)}



static func hull_reach(v: Vehicle) -> Dictionary:
	var gun: = v.weapon_range()
	var duel: = v.duel_reach() if v.is_tank() or v.is_ifv() else 0.0
	var mg: = 0.0
	if v.is_tank() and v.get("_mg") != null:
		mg = v._mg_range()
	return {"gun": gun, "duel": duel if duel > gun + 1.0 else 0.0, "mg": mg if absf(mg - gun) > 1.0 else 0.0}


func _sight_of(u, lines: Array, tris: Array, few: bool) -> void :
	if u is Soldier:
		var s: = u as Soldier
		if s.cls == null:
			return
		var r: = man_reach(s)
		var col: Color = Game.TEAM_ACCENT[s.team % Game.TEAM_ACCENT.size()]
		var at: = Vector3(s.global_position.x, s.global_position.y + Y_LOW, s.global_position.z)
		var f: = s.sight_facing()
		var yaw: = atan2(f.x, f.z)
		var reach: float = minf(float(r.sight), float(r.dark))
		if few:
			_fan(tris, at, reach, yaw, float(r.fov), Color(col, 0.07))
		_arc(lines, tris, at, reach, yaw, float(r.fov), Color(col, 0.75 if few else 0.4), few)
		_ring(lines, tris, at, float(r.close), Color(col, 0.45 if few else 0.25), few)
		if float(r.dark) < float(r.sight) and few:
			_ring(lines, tris, at, float(r.sight), Color(col, 0.22), few, true)
		if float(r.aim) > 0.0:
			_ring(lines, tris, at, float(r.aim), Color(FIRE_COL, 0.65 if few else 0.35), few)
		if float(r.rocket) > 0.0:
			_ring(lines, tris, at, float(r.rocket), Color(FIRE_COL, 0.7 if few else 0.35), few)

		if few:
			var by: = at + Vector3(2.5, 0.0, 0.0)
			label_list.append([by, "SIGHT %d M" % roundi(reach), col])
			if float(r.dark) < float(r.sight):
				label_list.append([by, "IN DAYLIGHT %d M" % roundi(float(r.sight)), col])
			if float(r.aim) > 0.0:
				label_list.append([by, "AIMED FIRE %d M" % roundi(float(r.aim)), FIRE_COL])
			if float(r.rocket) > 0.0:
				label_list.append([by, "ROCKET AT ARMOUR %d M" % roundi(float(r.rocket)), FIRE_COL])
	elif u is Vehicle:
		var v: = u as Vehicle
		var h: = hull_reach(v)
		var col: Color = Game.TEAM_ACCENT[v.team % Game.TEAM_ACCENT.size()]
		var at: = Vector3(v.global_position.x, Y_LOW, v.global_position.z)
		if float(h.gun) > 0.0:
			_ring(lines, tris, at, float(h.gun), Color(FIRE_COL, 0.75 if few else 0.4), few)
		if float(h.duel) > 0.0:
			_ring(lines, tris, at, float(h.duel), Color(col, 0.55 if few else 0.28), few, true)
		if float(h.mg) > 0.0:
			_ring(lines, tris, at, float(h.mg), Color(col, 0.65 if few else 0.32), few)
		if few:
			var by: = at + Vector3(4.0, 0.0, 0.0)
			if float(h.gun) > 0.0:
				label_list.append([by, "GUN %d M" % roundi(float(h.gun)), FIRE_COL])
			if float(h.duel) > 0.0:
				label_list.append([by, "AT ARMOUR %d M" % roundi(float(h.duel)), col])
			if float(h.mg) > 0.0:
				label_list.append([by, "MG %d M" % roundi(float(h.mg)), col])


func _path_of(u, lines: Array, tris: Array, few: bool) -> void :
	var pts: = PackedVector3Array()
	var end: = Vector3.INF
	var col: = Color.WHITE
	if u is Soldier:
		var s: = u as Soldier
		col = Game.TEAM_ACCENT[s.team % Game.TEAM_ACCENT.size()].lightened(0.25)
		pts.append(s.global_position)
		for i in range(maxi(s.path_index, 0), s.path.size()):
			pts.append(s.path[i])
		var b = s.brain
		if b != null and is_instance_valid(b):
			if b.order_at != Vector3.INF:
				end = b.order_at
			for w in b.waypoints:
				if w is Array and not (w as Array).is_empty() and w[0] is Vector3:
					pts.append(w[0])
	elif u is Vehicle:
		var v: = u as Vehicle
		col = Color(1.0, 0.82, 0.4)
		pts.append(v.global_position)
		for i in range(maxi(v._leg, 0), v._route.size()):
			pts.append(v._route[i])
		end = v.dest
	if end == Vector3.INF and pts.size() > 1:
		end = pts[pts.size() - 1]
	if pts.size() < 2 and end == Vector3.INF:
		return
	for i in range(1, pts.size()):
		_seg(lines, tris, pts[i - 1], pts[i], Color(col, 0.85 if few else 0.45), few)
	if end != Vector3.INF:
		_ring(lines, tris, end, 0.9, Color(col, 0.9 if few else 0.5), few)
		if few and pts.size() > 0:
			var d: = Vector2(end.x - pts[0].x, end.z - pts[0].z).length()
			if d > 2.0:
				label_list.append([end, "%d M" % roundi(_walk(pts, end)), col])



static func _walk(pts: PackedVector3Array, end: Vector3) -> float:
	var d: = 0.0
	for i in range(1, pts.size()):
		d += Vector2(pts[i].x - pts[i - 1].x, pts[i].z - pts[i - 1].z).length()
	if pts.size() > 0:
		d += Vector2(end.x - pts[pts.size() - 1].x, end.z - pts[pts.size() - 1].z).length()
	return d


func _aim_of(u, lines: Array, tris: Array, few: bool) -> void :
	var from: = Vector3.INF
	var to: = Vector3.INF
	if u is Soldier:
		var s: = u as Soldier
		var b = s.brain
		if b == null or not is_instance_valid(b):
			return
		var t = b._target
		if t == null or not is_instance_valid(t) or t.dead:
			return
		from = s.global_position
		to = t.global_position
	elif u is Vehicle:
		var v: = u as Vehicle
		var t = v._target
		if t == null or not is_instance_valid(t) or t.dead:
			return
		from = v.global_position
		to = t.global_position
	_seg(lines, tris, from, to, Color(FIRE_COL, 0.85 if few else 0.4), few)
	if few:
		label_list.append([(from + to) * 0.5, "%d M" % roundi(Vector2(to.x - from.x, to.z - from.z).length()), 
			FIRE_COL])




func _plans(tris: Array) -> void :
	var gen = sb.general
	for t in game.cfg.teams:
		var sd = gen.sides.get(t) if gen != null and is_instance_valid(gen) else null
		var col: Color = Game.TEAM_ACCENT[t % Game.TEAM_ACCENT.size()]
		if sd != null:
			for sq in sd.squads:
				if not is_instance_valid(sq) or sq.alive().is_empty():
					continue
				var id: int = sq.get_instance_id()
				var c: Vector3 = sq.centre()
				var hand: bool = gen.in_hand.has(id)
				var role: int = int(sd.roles.get(id, 0))
				var j: Dictionary = sd.jobs.get(id, {})
				var to: Vector3 = j.get("at", Vector3.INF) if not hand else sq.cmd_at
				var rc: Color = ROLE_COL[role % ROLE_COL.size()] if not hand else Color(0.45, 1.0, 0.55)
				if to != Vector3.INF and Vector2(to.x - c.x, to.z - c.z).length() > 2.0:
					_seg([], tris, c, to, Color(rc, 0.85), true)
					_ring([], tris, to, 1.4, Color(rc, 0.9), true)
				var word: String = "IN YOUR HAND" if hand else String(FieldGeneral.ROLE_NAME[role])
				label_list.append([c, "SQ %d  %s" % [SandboxSquads.number_of(game, sq), word], rc])
			if sd.attack_at != Vector3.INF:
				_ring([], tris, sd.attack_at, 6.0, Color(col, 0.9), true)
				label_list.append([sd.attack_at, "%s OBJECTIVE" % Game.TEAM_NAME[t % Game.TEAM_NAME.size()], col])
			continue
		for sq in game.squads:
			if not is_instance_valid(sq) or sq.team != t or sq.alive().is_empty() or sq.medical:
				continue
			var c: Vector3 = sq.centre()
			var to: Vector3 = sq.cmd_at if sq.cmd != Squad.Cmd.NONE else sq.objective
			if Vector2(to.x - c.x, to.z - c.z).length() > 2.0:
				_seg([], tris, c, to, Color(col, 0.7), true)
				_ring([], tris, to, 1.2, Color(col, 0.8), true)
			label_list.append([c, "SQ %d  %s" % [SandboxSquads.number_of(game, sq), 
				Squad.CMD_NAME[sq.cmd] if sq.cmd != Squad.Cmd.NONE else sq.plan_name()], col])


func _tape(tris: Array) -> void :
	_seg([], tris, tape_a, tape_b, Color(TAPE_COL, 0.95), true, 0.26)
	for p in [tape_a, tape_b]:
		_ring([], tris, p, 0.7, Color(TAPE_COL, 0.95), true)
	var flat: = Vector2(tape_b.x - tape_a.x, tape_b.z - tape_a.z).length()
	var rise: = tape_b.y - tape_a.y
	var word: = "%d M" % roundi(flat) if flat >= 10.0 else "%.1f M" % flat
	if absf(rise) >= 1.0:
		word += "   %s%d M UP" % ["+" if rise > 0.0 else "-", roundi(absf(rise))]
	label_list.append([(tape_a + tape_b) * 0.5, word, TAPE_COL])






func set_fog(t: int) -> void :
	if game == null:
		return
	var black: = t >= 2
	if black:
		t -= 2
	BlackFog.view_black(game, t if black else -1)
	var f = game.fog
	if t < 0:
		fog_side = -1
		if f != null and is_instance_valid(f) and f.get_meta(&"sandbox", false):
			f.reveal_all()
			f.queue_free()
			game.fog = null
		return
	if f != null and is_instance_valid(f) and not f.get_meta(&"sandbox", false):
		return
	if f == null or not is_instance_valid(f):
		f = FogOfWar.new()
		f.name = "Fog"
		f.set_meta(&"sandbox", true)
		game.add_child(f)
		f.setup(game, t)
		f.show_markers = false
		game.fog = f
	else:
		f.reveal_all()
		f.team = t
		f.reset()
	fog_side = t




func arm_tape(on_: bool) -> void :
	measuring = on_
	_taping = false
	if not on_:
		tape_a = Vector3.INF
		tape_b = Vector3.INF
	rebuild()


func _input(e: InputEvent) -> void :
	if not measuring or game == null or bool(game.get("_noinput")):
		return
	if e is InputEventKey and e.pressed and (e as InputEventKey).keycode == KEY_ESCAPE:
		arm_tape(false)
		get_viewport().set_input_as_handled()
		return
	var mp: = get_viewport().get_mouse_position()
	if e is InputEventMouseButton:
		var mb: = e as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			arm_tape(false)
			get_viewport().set_input_as_handled()
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:
			if get_viewport().gui_get_hovered_control() != null:
				return
			var at: = ground_at(mp)
			if at == Vector3.INF:
				return
			tape_a = at
			tape_b = at
			_taping = true
			get_viewport().set_input_as_handled()
			rebuild()
		elif _taping:
			_taping = false
			var at2: = ground_at(mp)
			if at2 != Vector3.INF:
				tape_b = at2
			get_viewport().set_input_as_handled()
			rebuild()
	elif e is InputEventMouseMotion and _taping:
		var at3: = ground_at(mp)
		if at3 != Vector3.INF:
			tape_b = at3




func ground_at(mp: Vector2) -> Vector3:
	var cam: Camera3D = game.view_camera() if game != null else null
	if cam == null:
		return Vector3.INF
	var from: = cam.project_ray_origin(mp)
	var dir: = cam.project_ray_normal(mp)
	var w3 = cam.get_world_3d()
	if w3 != null:
		var q: = PhysicsRayQueryParameters3D.create(from, from + dir * 4000.0)
		var hit: Dictionary = w3.direct_space_state.intersect_ray(q)


		if not hit.is_empty() and not _on_a_unit(hit.get("collider")):
			return hit.position
	if absf(dir.y) < 0.0001:
		return Vector3.INF
	var k: = - from.y / dir.y
	return from + dir * k if k > 0.0 else Vector3.INF



static func _on_a_unit(c) -> bool:
	var n = c
	for _i in 6:
		if n == null or not (n is Node) or not is_instance_valid(n):
			return false
		if n is Soldier or n is Vehicle:
			return true
		n = (n as Node).get_parent()
	return false



func tape_length() -> float:
	if tape_a == Vector3.INF or tape_b == Vector3.INF:
		return 0.0
	return Vector2(tape_b.x - tape_a.x, tape_b.z - tape_a.z).length()




func _seg(lines: Array, tris: Array, a: Vector3, b: Vector3, col: Color, ribbon: bool, w: = RIBBON) -> void :
	var a2: = Vector3(a.x, maxf(a.y, 0.0) + Y_HI, a.z)
	var b2: = Vector3(b.x, maxf(b.y, 0.0) + Y_HI, b.z)
	if not ribbon:
		lines.append([a2, b2, col])
		last_marks += 1
		return
	var along: = Vector3(b2.x - a2.x, 0.0, b2.z - a2.z)
	if along.length_squared() < 0.0001:
		return
	var off: = Vector3( - along.z, 0.0, along.x).normalized()
	tris.append([a2, b2, off * (w + 0.12), Color(0.0, 0.0, 0.0, col.a * 0.35)])
	tris.append([a2, b2, off * w, col])
	last_marks += 1


func _ring(lines: Array, tris: Array, at: Vector3, r: float, col: Color, ribbon: bool, dashed: = false) -> void :
	if r <= 0.0:
		return
	var n: = clampi(int(r * 0.9), 16, ARC_STEPS * 2) if ribbon else clampi(int(r * 0.4), 12, 32)
	for i in n:
		if dashed and i % 2 == 1:
			continue
		var a0: = TAU * float(i) / float(n)
		var a1: = TAU * float(i + 1) / float(n)
		var p0: = at + Vector3(cos(a0) * r, 0.0, sin(a0) * r)
		var p1: = at + Vector3(cos(a1) * r, 0.0, sin(a1) * r)
		_seg(lines, tris, p0, p1, col, ribbon, RIBBON * 0.75)




func _fan(tris: Array, at: Vector3, r: float, yaw: float, half: float, col: Color) -> void :
	var n: = ARC_STEPS
	var c: = Vector3(at.x, maxf(at.y, 0.0) + Y_LOW, at.z)
	for i in n:
		var a0: = yaw - half + 2.0 * half * float(i) / float(n)
		var a1: = yaw - half + 2.0 * half * float(i + 1) / float(n)
		var p0: = c + Vector3(sin(a0) * r, 0.0, cos(a0) * r)
		var p1: = c + Vector3(sin(a1) * r, 0.0, cos(a1) * r)
		tris.append([c, p0, p1, col, true])



func _arc(lines: Array, tris: Array, at: Vector3, r: float, yaw: float, half: float, col: Color, 
		ribbon: bool) -> void :
	var n: = ARC_STEPS if ribbon else ARC_STEPS_ALL
	var prev: = Vector3.INF
	for i in n + 1:
		var a: = yaw - half + 2.0 * half * float(i) / float(n)
		var p: = at + Vector3(sin(a) * r, 0.0, cos(a) * r)
		if prev != Vector3.INF:
			_seg(lines, tris, prev, p, col, ribbon)
		prev = p
	if half < PI - 0.01:
		_seg(lines, tris, at, at + Vector3(sin(yaw - half) * r, 0.0, cos(yaw - half) * r), Color(col, col.a * 0.6), ribbon)
		_seg(lines, tris, at, at + Vector3(sin(yaw + half) * r, 0.0, cos(yaw + half) * r), Color(col, col.a * 0.6), ribbon)


func _flush(lines: Array, tris: Array) -> void :
	if not tris.is_empty():
		_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for q in tris:

			if (q as Array).size() == 5:
				for k in 3:
					_im.surface_set_color(q[3])
					_im.surface_add_vertex(q[k])
				continue
			var a: Vector3 = q[0]
			var b: Vector3 = q[1]
			var off: Vector3 = q[2]
			var c: Color = q[3]
			var v: = [a - off, a + off, b + off, b - off]
			for k in [0, 1, 2, 0, 2, 3]:
				_im.surface_set_color(c)
				_im.surface_add_vertex(v[k])
		_im.surface_end()
	if not lines.is_empty():
		_im.surface_begin(Mesh.PRIMITIVE_LINES)
		for l in lines:
			_im.surface_set_color(l[2])
			_im.surface_add_vertex(l[0])
			_im.surface_set_color(l[2])
			_im.surface_add_vertex(l[1])
		_im.surface_end()



class _Labels:
	extends Control

	var view: SandboxView = null

	func _draw() -> void :
		if view == null or view.game == null or view.label_list.is_empty():
			return
		var cam: Camera3D = view.game.view_camera()
		if cam == null:
			return
		Dossier.type()

		var taken: Array[Rect2] = []
		for l in view.label_list:
			var p: Vector3 = l[0]
			if cam.is_position_behind(p):
				continue
			var at: = cam.unproject_position(Vector3(p.x, maxf(p.y, 0.0) + 0.3, p.z))
			var word: = String(l[1])
			var w: = Dossier.width(Dossier.caps_font, word, 9)
			var r: = Rect2(at.x - w * 0.5 - 6.0, at.y - 13.0, w + 12.0, 18.0)
			for _k in 6:
				var clear: = true
				for o in taken:
					if o.intersects(r):
						clear = false
						break
				if clear:
					break
				r.position.y += 19.0
			taken.append(r)
			draw_rect(r, Color(0.0, 0.0, 0.0, 0.46))

			Dossier.words(self, Dossier.caps_font, Vector2(r.position.x + 6.0, r.position.y + 13.0), word, 9, 
				Color((l[2] as Color).lightened(0.35), 1.0))
