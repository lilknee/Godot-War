class_name GeneralPlanView
extends Node




















const REBUILD_S: = 0.5
const Y: = 0.22
const W_FORM: = 0.3
const W_MOVE: = 0.4
const W_ATTACK: = 0.65

const OLD_S: = 180.0

var lab = null
var game: Game = null
var on: = true

var veiled: = false

var believer: = 0

var marks: Array = []

var label_list: Array = []
var map: PlanMap = null
var _mesh: MeshInstance3D = null
var _im: ImmediateMesh = null
var _layer: CanvasLayer = null
var _labels: _Labels = null
var _t: = 1.0
var _quads: Array = []
var _tris: Array = []


func _ready() -> void :
	name = "GeneralPlanView"
	process_mode = Node.PROCESS_MODE_ALWAYS
	_layer = CanvasLayer.new()
	_layer.name = "GeneralPlanLabels"
	_layer.layer = 19
	add_child(_layer)
	_labels = _Labels.new()
	_labels.view = self
	_labels.mouse_filter = Control.MOUSE_FILTER_IGNORE

	ScreenFit.allow_off(_labels)
	_layer.add_child(_labels)
	_labels.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	map = PlanMap.new()
	map.view = self


func _exit_tree() -> void :
	if map != null and is_instance_valid(map) and map.get_parent() == null:
		map.free()



func _own_mesh() -> void :
	if _mesh != null and is_instance_valid(_mesh):
		return
	_mesh = MeshInstance3D.new()
	_mesh.name = "GeneralPlanMarks"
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

	add_child(_mesh)


func set_on(v: bool) -> void :
	on = v
	_t = REBUILD_S



func next_believer() -> void :
	var teams: int = int(game.cfg.teams) if game != null and is_instance_valid(game) and game.cfg != null else 2
	believer = believer + 1 if believer + 1 < teams else -1
	_t = REBUILD_S


func drawing() -> bool:
	return on and not veiled and lab != null and is_instance_valid(lab) and int(lab.state) == 3 and game != null\
	and is_instance_valid(game) and game.rts_commander != null and is_instance_valid(game.rts_commander)


func _process(delta: float) -> void :
	_t += delta
	if _t < REBUILD_S:
		return
	_t = 0.0
	rebuild()


static func ink(team: int, a: = 1.0) -> Color:
	var c: Color = Game.TEAM_ACCENT[clampi(team, 0, Game.TEAM_ACCENT.size() - 1)]
	return Color(c.r, c.g, c.b, a)



func rebuild() -> void :
	marks = []
	label_list = []
	_quads = []
	_tris = []
	if not drawing():
		if _mesh != null and is_instance_valid(_mesh):
			_mesh.visible = false
		_labels.queue_redraw()
		if map != null and is_instance_valid(map):
			map.queue_redraw()
		return
	_own_mesh()
	var cmd: RtsCommander = game.rts_commander
	var force: RtsForce = cmd.war.force if cmd.war != null else null
	var teams: int = int(game.cfg.teams)
	if force != null:
		for t in teams:
			for g: Dictionary in force._groups.get(t, []):
				_group(force, t, g)
	if believer >= 0 and believer < teams:
		_beliefs(cmd, believer)
	_im.clear_surfaces()
	if not _quads.is_empty() or not _tris.is_empty():
		_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
		for q: Array in _quads:
			var a: Vector3 = q[0]
			var b: Vector3 = q[1]
			var off: Vector3 = q[2]
			var v: = [a - off, a + off, b + off, b - off]
			for k: int in [0, 1, 2, 0, 2, 3]:
				_im.surface_set_color(q[3])
				_im.surface_add_vertex(v[k])
		for tr: Array in _tris:
			for k in 3:
				_im.surface_set_color(tr[3])
				_im.surface_add_vertex(tr[k])
		_im.surface_end()
	_mesh.visible = true
	_labels.queue_redraw()
	if map != null and is_instance_valid(map):
		map.queue_redraw()


func _up(p: Vector3) -> Vector3:
	return Vector3(p.x, maxf(p.y, 0.0) + Y, p.z)



func _seg(a: Vector3, b: Vector3, col: Color, w: float, broken: = false) -> void :
	var a2: = _up(a)
	var b2: = _up(b)
	var along: = Vector3(b2.x - a2.x, 0.0, b2.z - a2.z)
	var dist: = along.length()
	if dist < 0.05:
		return
	var off: = Vector3( - along.z, 0.0, along.x).normalized() * w
	if not broken:
		_quads.append([a2, b2, off, col])
		return
	var n: = maxi(int(dist / 6.0), 1)
	for i in n:
		var t0: = float(i) / float(n)
		var t1: = (float(i) + 0.55) / float(n)
		_quads.append([a2.lerp(b2, t0), a2.lerp(b2, t1), off, col])



func _head(from: Vector3, tip: Vector3, col: Color, w: float) -> void :
	var t: = _up(tip)
	var dir: = Vector3(tip.x - from.x, 0.0, tip.z - from.z)
	if dir.length() < 0.05:
		return
	dir = dir.normalized()
	var side: = Vector3( - dir.z, 0.0, dir.x)
	var back: = t - dir * (w * 6.0)
	_tris.append([t, back + side * (w * 3.2), back - side * (w * 3.2), col])


func _ring(at: Vector3, r: float, col: Color, w: float, broken: = false) -> void :
	var n: = clampi(int(r * 1.2), 14, 40)
	for i in n:
		if broken and i % 2 == 1:
			continue
		var a0: = TAU * float(i) / float(n)
		var a1: = TAU * float(i + 1) / float(n)
		_seg(at + Vector3(cos(a0) * r, 0.0, sin(a0) * r), at + Vector3(cos(a1) * r, 0.0, sin(a1) * r), col, w)



func _group(force: RtsForce, team: int, g: Dictionary) -> void :
	var phase: = int(g.phase)
	var target: Dictionary = g.target
	var at: Vector3 = target.get("at", Vector3.INF)
	if at == Vector3.INF:
		return
	var asm: Vector3 = g.assembly
	var centre: = Vector3.ZERO
	var n: = 0
	for sq in g.secs:
		if is_instance_valid(sq) and not (sq.alive() as Array).is_empty():
			var c: Vector3 = sq.centre()
			centre += c
			n += 1
			_ring(c, 2.2, ink(team, 0.85), 0.16)
	for h in g.hulls:
		if is_instance_valid(h) and not h.dead:
			centre += (h as Node3D).global_position
			n += 1
			_ring((h as Node3D).global_position, 3.0, ink(team, 0.85), 0.16)
	var from: Vector3 = (centre / float(n)) if n > 0 else asm
	var col: = ink(team, 0.82)
	var men: int = force._men(g)
	var words: = "%s  ·  %s  ·  %d OF %d MEN" % [String(RtsForce.PLAN_NAME[int(g.plan)]), String(RtsForce.PHASE_NAME[phase]), men, 
		int(g.men_want)]
	var gate: = String(g.get("gate", ""))
	if gate != "":
		words += "  ·  " + gate.to_upper()
	if phase == RtsForce.Phase.FORM:

		_ring(asm, 7.0, ink(team, 0.7), 0.22, true)
		_seg(from, asm, col, W_FORM)
		_seg(asm, at, ink(team, 0.5), W_FORM, true)
		_head(asm, at, ink(team, 0.5), W_FORM)
		marks.append({"what": "gathering", "team": team, "id": int(g.id), "at": asm, "to": at, "phase": phase})
	else:
		var w: float = W_ATTACK if phase == RtsForce.Phase.ATTACK else W_MOVE
		_seg(from, at, col, w)
		_head(from, at, col, w)
	_ring(at, 5.0, col, 0.3)
	marks.append({"what": "group", "team": team, "id": int(g.id), "at": from, "to": at, "phase": phase})
	label_list.append([from, words, ink(team)])
	label_list.append([at, String(target.get("kind", "")).to_upper(), ink(team)])



func _beliefs(cmd: RtsCommander, team: int) -> void :
	var pic = cmd._pic(team)
	if pic == null:
		return
	var now: float = cmd._now()
	for id in pic.contacts:
		var k: Dictionary = pic.contacts[id]
		var p: Vector3 = k.pos
		_ring(p, 1.1, ink(team, _fade(now - float(k.time))), 0.12)
		marks.append({"what": "believed man", "team": team, "id": 0, "at": p, "to": p, "phase": -1})
	for id in pic.hulls:
		var k: Dictionary = pic.hulls[id]
		var p: Vector3 = k.at
		_ring(p, 2.6, ink(team, _fade(now - float(k. when ))), 0.2)
		marks.append({"what": "believed hull", "team": team, "id": 0, "at": p, "to": p, "phase": -1})
	for id in pic.bases:
		var k: Dictionary = pic.bases[id]
		var p: Vector3 = k.at
		var a: = _fade(now - float(k. when ))
		for c: Array in [[-1, -1, 1, -1], [1, -1, 1, 1], [1, 1, -1, 1], [-1, 1, -1, -1]]:
			_seg(p + Vector3(float(c[0]), 0.0, float(c[1])) * 6.0, p + Vector3(float(c[2]), 0.0, float(c[3])) * 6.0, ink(team, a), 0.3)
		marks.append({"what": "believed base", "team": team, "id": 0, "at": p, "to": p, "phase": -1})
		label_list.append([p, "%s BELIEVES A BASE  ·  SEEN %s AGO" % [PlayLog.side(team), _ago(now - float(k. when ))], ink(team)])


static func _fade(age: float) -> float:
	return lerpf(0.9, 0.28, clampf(age / OLD_S, 0.0, 1.0))


static func _ago(age: float) -> String:
	var s: = int(maxf(age, 0.0))
	@warning_ignore("integer_division")
	return ("%d S" % s) if s < 90 else ("%d MIN" % (s / 60))



class _Labels:
	extends Control

	var view = null

	func _draw() -> void :
		if view == null or view.game == null or not is_instance_valid(view.game) or view.label_list.is_empty():
			return
		var cam: Camera3D = view.game.view_camera()
		if cam == null:
			return
		Dossier.type()
		var taken: Array[Rect2] = []
		for l: Array in view.label_list:
			var p: Vector3 = l[0]
			if cam.is_position_behind(p):
				continue
			var at: = cam.unproject_position(Vector3(p.x, maxf(p.y, 0.0) + 0.4, p.z))
			var word: = String(l[1])
			if word == "":
				continue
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
			draw_rect(r, Color(0.0, 0.0, 0.0, 0.5))
			Dossier.words(self, Dossier.caps_font, Vector2(r.position.x + 6.0, r.position.y + 13.0), word, 9, 
				Color((l[2] as Color).lightened(0.35), 1.0))



class PlanMap:
	extends Control

	const PX: = 248.0
	var view = null

	func _init() -> void :
		custom_minimum_size = Vector2(PX, PX)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _at(p: Vector3, half: float) -> Vector2:
		return Vector2((p.x + half) / (2.0 * half), (p.z + half) / (2.0 * half)) * size

	func _draw() -> void :
		var r: = Rect2(Vector2.ZERO, size)
		HudLook.well(self, r)
		if view == null or view.game == null or not is_instance_valid(view.game) or view.game.arena == null:
			return
		var g: Game = view.game
		var half: float = maxf(float(g.arena.half), 1.0)
		var photo: ImageTexture = preload("res://scripts/ui/map_photo.gd").for_game(g)
		if photo != null:
			draw_texture_rect(photo, r, false, Color(1.0, 1.0, 1.0, 0.78))
		var net: SupplyNet = g.supply
		if net != null and is_instance_valid(net):
			for f in net.fobs:
				if is_instance_valid(f) and float(f.hp) > 0.0:
					var p: = _at((f as Node3D).global_position, half)
					var c: Color = view.ink(int(f.team))
					if f.built:
						draw_rect(Rect2(p - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), c)
					else:
						draw_rect(Rect2(p - Vector2(4.0, 4.0), Vector2(8.0, 8.0)), c, false, 1.5)
		for m: Dictionary in view.marks:
			var c: Color = view.ink(int(m.team))
			var a: = _at(m.at, half)
			var b: = _at(m.to, half)
			match String(m.what):
				"group":
					draw_line(a, b, c, 3.0 if int(m.phase) == RtsForce.Phase.ATTACK else 2.0, true)
					draw_circle(a, 3.5, c)
					draw_arc(b, 5.0, 0.0, TAU, 16, c, 1.5, true)
				"gathering":
					draw_arc(a, 6.0, 0.0, TAU, 16, Color(c, 0.8), 1.0, true)
					draw_dashed_line(a, b, Color(c, 0.7), 1.5, 5.0)
				"believed man":
					draw_arc(a, 1.6, 0.0, TAU, 8, Color(c, 0.75), 1.0)
				"believed hull":
					draw_arc(a, 3.0, 0.0, TAU, 10, Color(c, 0.8), 1.2)
				"believed base":
					draw_rect(Rect2(a - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), Color(c, 0.85), false, 1.2)
		HudLook.rim(self, r, 0.6)
