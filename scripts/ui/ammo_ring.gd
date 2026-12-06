class_name AmmoRing
extends Node3D













const WIDTH: = 0.22
const TRACK_WIDTH: = 0.52
const SEGMENTS: = 120
const LIFT: = 0.07
const EVERY_MS: = 250
const NEAR: = 320.0
static var TRACK: = Color(0.02, 0.03, 0.04, 0.34)
static var LINE: = Color(0.58, 0.86, 0.98, 0.66)
static var DRY: = Color(0.66, 0.67, 0.7, 0.42)

static var off: bool = UserArgs.args.has("--noammoring")
static var _node: AmmoRing = null
static var _next_ms: = 0

static var shown: = 0

var _mesh: ImmediateMesh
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
	if cmd == null or not is_instance_valid(cmd):
		return out

	var team: int = int(game.player_team)
	var seen: = {}
	var live: = {}
	var men: Array = cmd.selected_men
	var below: = false
	var sum: = Vector3.ZERO
	var n: = 0
	for m in men:
		if m != null and is_instance_valid(m) and m.body != null and is_instance_valid(m.body) and not m.body.dead:
			if n == 0:
				below = bool(m.body.below)
			sum += m.body.global_position
			n += 1
			if n >= 16:
				break
	for src in AmmoAura.sources(game, team, below):
		live[src.get_instance_id()] = true
		if n > 0:
			var c: Vector3 = sum / float(n)
			if Vector2(src.global_position.x - c.x, src.global_position.z - c.z).length() <= NEAR:
				seen[src.get_instance_id()] = true
				out.append([src.global_position, AmmoAura.radius_of(src), true])
	for v in cmd.selected_vehicles:
		if v != null and is_instance_valid(v) and not v.dead and v.ammo != null and int(v.team) == team\
		and not seen.has(v.ammo.get_instance_id()):
			seen[v.ammo.get_instance_id()] = true
			out.append([v.global_position, AmmoAura.RADIUS, live.has(v.ammo.get_instance_id())])
	var f = cmd.selected_fob
	if f != null and is_instance_valid(f) and int(f.team) == team and f.built and not seen.has(f.get_instance_id()):
		out.append([f.global_position, AmmoAura.RADIUS_FOB, live.has(f.get_instance_id())])
	return out



static func pump(game: Node) -> bool:
	if off or not AmmoAura.on or game == null:
		return false
	var now: = Time.get_ticks_msec()
	if now < _next_ms:
		return false
	_next_ms = now + EVERY_MS
	var rings: = wanted(game)
	if rings.is_empty() and (_node == null or not is_instance_valid(_node) or _node._key == ""):
		shown = 0
		return false
	if _node == null or not is_instance_valid(_node):
		_node = AmmoRing.new()
		_node.name = "AmmoRing"
		game.add_child(_node)
	var key: = ""
	for r: Array in rings:
		var c: Vector3 = r[0]
		key += "%d,%d,%d,%d;" % [roundi(c.x * 2.0), roundi(c.z * 2.0), roundi(float(r[1])), int(bool(r[2]))]
	if key == _node._key:
		return false
	_node._key = key
	_node._draw(rings)
	shown = rings.size()
	return true


func _draw(rings: Array) -> void :
	_mesh.clear_surfaces()
	if rings.is_empty():
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for r: Array in rings:
		var c: Vector3 = r[0]
		var y: = SupplyNet.ground_y(c) + LIFT
		var at: = Vector3(c.x, y, c.z)
		_band(at, float(r[1]), TRACK_WIDTH, TRACK, 0.0)
		_band(at, float(r[1]), WIDTH, LINE if bool(r[2]) else DRY, 0.012)
	_mesh.surface_end()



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
