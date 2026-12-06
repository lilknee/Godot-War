class_name ZoneRing
extends Node3D


















const GLASS: = preload("res://scripts/ui/campaign_glass.gd")
const WIDTH: = 0.5
const TRACK_WIDTH: = 1.15
const SEGMENTS: = 160
const LIFT: = 0.08
const EVERY_MS: = 250
static var TRACK: = Color(0.02, 0.03, 0.04, 0.3)
static var NOBODY: = Color(0.93, 0.94, 0.95, 0.62)
static var BOTH: = Color(1.0, 0.82, 0.48, 0.85)
const LABEL_Y: = 4.0


const HINT_Y: = 9.0
const HINT_SHARE: = 0.3
const HINT_MIN: = 16.0
const HINT_MAX: = 60.0
static var HINT_INK: = Color(0.96, 0.97, 0.98, 1.0)

static var off: bool = UserArgs.args.has("--nozonerings")
static var _node: ZoneRing = null
static var _next_ms: = 0

static var shown: = 0
static var hint_off: bool = UserArgs.args.has("--nozonehint")

static var hinted: = 0
static var said: PackedStringArray = []

var _mesh: ImmediateMesh
var _labels: Array[Label3D] = []
var _hints: Array[Label3D] = []
var _key: = ""


func _ready() -> void :
	_mesh = ImmediateMesh.new()
	var mi: = MeshInstance3D.new()
	mi.mesh = _mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m: = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.vertex_color_use_as_albedo = true
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	add_child(mi)



static func wanted(game: Node) -> Array:
	var out: Array = []
	var cmd = game.get("command")
	var c = game.get("campaign")
	if cmd == null or not is_instance_valid(cmd) or c == null or not is_instance_valid(c) or int(c.live) < 0:
		return out
	if not bool(cmd.build_mode) or int(cmd.tool) != CommandLayer.Tool.FOB:
		return out

	var team: int = int(game.player_team)
	if team < 0 or team > 1:
		return out
	var v: = FrontZones.view(c.snap)
	for z in v.get("list", []):
		var h: = int(z.holder)
		var col: = NOBODY
		if bool(z.get("grey", false)):
			col = BOTH
		elif h == team:
			col = Color(GLASS.BLUE, 0.88)
		elif h >= 0:
			col = Color(GLASS.RED, 0.88)
		var l: Vector3 = c.front.local_of(int(c.live), z.pos)

		var word: = FrontZones.title(z)
		out.append([Vector3(l.x, 0.0, l.z), float(z.r), col, 
			"%s   +%d" % [String(z.letter) if word.begins_with("ZONE ") or not FrontZones.letters_by_ground else word, 
				roundi(float((z.pay as Array)[team]))]])
	return out




static func hints(game: Node) -> Array:
	var out: Array = []
	if hint_off:
		return out
	var cmd = game.get("command")
	var c = game.get("campaign")
	if cmd == null or not is_instance_valid(cmd) or c == null or not is_instance_valid(c) or int(c.live) < 0:
		return out
	if bool(cmd.build_mode) and int(cmd.tool) == CommandLayer.Tool.FOB:
		return out
	var team: int = int(game.player_team)
	if team < 0 or team > 1:
		return out
	var v: = FrontZones.view(c.snap)
	for z in v.get("list", []):
		if int(z.holder) == team and not bool(z.get("grey", false)):
			continue
		var l: Vector3 = c.front.local_of(int(c.live), z.pos)
		if not _men_at(game, team, l, clampf(float(z.r) * HINT_SHARE, HINT_MIN, HINT_MAX)):
			continue
		out.append([Vector3(l.x, 0.0, l.z), hint_words(game, c, v, z, team)])
	return out



static func _men_at(game: Node, team: int, at: Vector3, reach: float) -> bool:
	var r2: = reach * reach
	for s in game.soldiers:
		if s == null or not is_instance_valid(s) or int(s.team) != team or s.dead or s.downed or s.surrendered\
		or s.carrier != null:
			continue
		var d: Vector3 = s.global_position - at
		if d.x * d.x + d.z * d.z <= r2:
			return true
	return false



static func hint_words(game: Node, c, v: Dictionary, z: Dictionary, team: int) -> String:
	var nm: = FrontZones.title(z)
	if bool(z.get("grey", false)):
		return "%s  ·  CONTESTED: TAKE THE ENEMY FOB" % nm
	if int(z.holder) == 1 - team:
		return "%s  ·  HELD BY THE ENEMY FOB: TAKE IT" % nm

	var going: = bool((z.get("fobs", [false, false]) as Array)[team])
	var sn = game.get("supply")
	if not going and sn != null:
		for f in sn.fobs:
			if is_instance_valid(f) and int(f.team) == team and f.hp > 0.0\
			and (c.front.front_of(int(c.live), f.global_position) as Vector2).distance_to(z.pos) <= float(z.r):
				going = true
				break
	if going:
		return "%s  ·  YOURS WHEN YOUR FOB IS BUILT" % nm
	var have_n: = int((v.get("have", [0, 0]) as Array)[team])
	var limit: = int(v.get("limit", 99))
	if have_n >= limit:
		return "%s  ·  NO FOBS LEFT (%d OF %d)" % [nm, have_n, limit]
	return "%s  ·  BUILD A FOB HERE TO HOLD IT" % nm



static func pump(game: Node) -> bool:
	if (off and hint_off) or game == null:
		return false
	var now: = Time.get_ticks_msec()
	if now < _next_ms:
		return false
	_next_ms = now + EVERY_MS
	var rings: Array = [] if off else wanted(game)
	var lines_up: = hints(game)
	if rings.is_empty() and lines_up.is_empty() and (_node == null or not is_instance_valid(_node) or _node._key == ""):
		shown = 0
		hinted = 0
		return false
	if _node == null or not is_instance_valid(_node):
		_node = ZoneRing.new()
		_node.name = "ZoneRing"
		game.add_child(_node)
	var key: = ""
	for r: Array in rings:
		var c: Vector3 = r[0]
		key += "%d,%d,%d,%s,%s;" % [roundi(c.x), roundi(c.z), roundi(float(r[1])), (r[2] as Color).to_html(), String(r[3])]
	for h: Array in lines_up:
		var hc: Vector3 = h[0]
		key += "h%d,%d,%s;" % [roundi(hc.x), roundi(hc.z), String(h[1])]
	if key == _node._key:
		return false
	_node._key = key
	_node._draw(rings)
	_node._say(lines_up)
	shown = rings.size()
	hinted = lines_up.size()
	said = PackedStringArray()
	for h: Array in lines_up:
		said.append(String(h[1]))
	return true



func _say(lines_up: Array) -> void :
	for i in _hints.size():
		_hints[i].visible = i < lines_up.size()
	for i in lines_up.size():
		var h: Array = lines_up[i]
		var c: Vector3 = h[0]
		while _hints.size() <= i:
			_hints.append(_make_label())
		var lb: = _hints[i]
		lb.visible = true
		lb.text = String(h[1])
		lb.modulate = HINT_INK
		lb.position = Vector3(c.x, SupplyNet.ground_y(c) + HINT_Y, c.z)


func _draw(rings: Array) -> void :
	_mesh.clear_surfaces()
	for i in _labels.size():
		_labels[i].visible = i < rings.size()
	if rings.is_empty():
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rings.size():
		var r: Array = rings[i]
		var c: Vector3 = r[0]
		var at: = Vector3(c.x, SupplyNet.ground_y(c) + LIFT, c.z)
		_band(at, float(r[1]), TRACK_WIDTH, TRACK, 0.0)
		_band(at, float(r[1]), WIDTH, r[2], 0.012)
		while _labels.size() <= i:
			_labels.append(_make_label())
		var lb: = _labels[i]
		lb.visible = true
		lb.text = String(r[3])
		lb.modulate = Color(r[2], 1.0)
		lb.position = at + Vector3(0.0, LABEL_Y, 0.0)
	_mesh.surface_end()


func _make_label() -> Label3D:
	var lb: = Label3D.new()
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.fixed_size = true
	lb.pixel_size = 0.0011
	lb.font = MenuStyle.font(600, 13, 2.0)
	lb.font_size = 26
	lb.outline_size = 12
	lb.outline_modulate = Color(0, 0, 0, 0.78)
	lb.no_depth_test = true
	add_child(lb)
	return lb



func _band(at: Vector3, radius: float, w: float, col: Color, lift: float) -> void :
	var r0: = radius - w * 0.5
	var r1: = radius + w * 0.5
	var up: = Vector3(0.0, lift, 0.0)
	for i in SEGMENTS:
		var t0: = TAU * float(i) / float(SEGMENTS)
		var t1: = TAU * float(i + 1) / float(SEGMENTS)
		var d0: = Vector3(sin(t0), 0.0, - cos(t0))
		var d1: = Vector3(sin(t1), 0.0, - cos(t1))
		for p: Vector3 in [d0 * r0, d0 * r1, d1 * r1, d0 * r0, d1 * r1, d1 * r0]:
			_mesh.surface_set_color(col)
			_mesh.surface_add_vertex(at + p + up)
