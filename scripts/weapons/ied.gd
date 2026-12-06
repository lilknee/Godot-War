class_name Ied
extends Node3D
































const K: = 0.5
const BLAST_SIZE: = UgvHull.BLAST_SIZE * K
const LETHAL: = UgvHull.LETHAL * K
const BLAST: = UgvHull.BLAST * K
const DAMAGE: = UgvHull.DAMAGE * K
const ARMOUR: = UgvHull.ARMOUR * K
const KICK: = UgvHull.KICK * K

const SOUND_DB: = UgvHull.SOUND_DB - 1.5

const CENTRE_Y: = 0.3



const WIRE_MAX: = 9.0
const WIRE_MIN: = 1.0
const WIRE_DEFAULT: = 4.0
const WIRE_H: = 0.14

const TRIP_R: = 0.16

const HULL_MARGIN: = 0.25

const FUSE: = 0.12

const HIT_PAD: = 0.05



const SPOT_RANGE: = 6.0
const SPOT_K: = 0.22

var game: Node = null
var id: = 0
var team: = 0
var look: = 0

var yaw: = 0.0

var wire_to: = Vector3.ZERO

var spotted: = 0
var blown: = false

var fuse: = -1.0

var cause: = ""

var planted_ms: = 0

var puppet: = false

var _look_mi: MeshInstance3D = null
var _cord_mi: MeshInstance3D = null


var a3: = Vector3.ZERO
var a2: = Vector2.ZERO
var b2: = Vector2.ZERO
var mid: = Vector3.ZERO
var half: = 0.0

static var _cord_mat: ShaderMaterial = null


func setup(g: Node, in_id: int, in_team: int, at: Vector3, in_look: int, in_yaw: float, to: Vector3) -> void :
	game = g
	id = in_id
	team = in_team
	look = clampi(in_look, 0, IedLooks.FILE.size() - 1)
	yaw = in_yaw
	wire_to = Vector3(to.x, at.y, to.z)
	position = at
	name = "Ied_%d" % id
	a3 = anchor(at, wire_to, look)
	a2 = Vector2(a3.x, a3.z)
	b2 = Vector2(wire_to.x, wire_to.z)
	mid = (a3 + wire_to) * 0.5
	half = a2.distance_to(b2) * 0.5


func _ready() -> void :
	_build()



func _build() -> void :
	var style: = MatchConfig.Style.PROTOTYPE
	if game != null and game.get("arena") != null:
		style = int(game.arena.style)
	_look_mi = MeshInstance3D.new()
	_look_mi.name = "Look"
	_look_mi.mesh = IedLooks.mesh(look)
	_look_mi.material_override = IedLooks.material(look, style)
	_look_mi.rotation = Vector3(0.0, yaw, 0.0)
	add_child(_look_mi)
	_cord_mi = MeshInstance3D.new()
	_cord_mi.name = "Cord"
	_cord_mi.mesh = cord_mesh(Vector3.ZERO, wire_a() - global_position_or_at(), wire_to - global_position_or_at(), look)
	_cord_mi.material_override = cord_material()
	_cord_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_cord_mi)



func global_position_or_at() -> Vector3:
	return global_position if is_inside_tree() else position



func wire_a() -> Vector3:
	return a3


static func anchor(at: Vector3, to: Vector3, in_look: int) -> Vector3:
	var d: = Vector3(to.x - at.x, 0.0, to.z - at.z)
	if d.length_squared() < 1e-06:
		return at
	return at + d.normalized() * float(IedLooks.RADIUS[clampi(in_look, 0, IedLooks.RADIUS.size() - 1)]) * 0.85




static func cord_mesh(origin: Vector3, a_local: Vector3, b_local: Vector3, _look: = 0) -> ArrayMesh:
	var pts: = PackedVector3Array()
	var a: = a_local - origin
	var b: = b_local - origin
	var tie: = Vector3(a.x, 0.04, a.z)
	var a_h: = Vector3(a.x, WIRE_H, a.z)
	var b_h: = Vector3(b.x, WIRE_H, b.z)
	pts.append(tie)
	pts.append(a_h)
	var span: = Vector2(b.x - a.x, b.z - a.z).length()
	var sag: = clampf(span * 0.006, 0.004, 0.035)
	const SEGS: = 10
	var prev: = a_h
	for i in range(1, SEGS + 1):
		var t: = float(i) / float(SEGS)
		var p: = a_h.lerp(b_h, t) + Vector3(0.0, - sag * 4.0 * t * (1.0 - t), 0.0)
		pts.append(prev)
		pts.append(p)
		prev = p

	var lean: = Vector3(b.x - a.x, 0.0, b.z - a.z).normalized() * 0.05 if span > 0.01 else Vector3.ZERO
	pts.append(Vector3(b.x, -0.02, b.z))
	pts.append(Vector3(b.x, WIRE_H + 0.07, b.z) + lean)
	var arr: = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pts
	var m: = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, arr)
	return m


static func clear_cache() -> void :
	_cord_mat = null


static func cord_material() -> Material:
	if _cord_mat == null:
		_cord_mat = ShaderMaterial.new()
		_cord_mat.shader = load("res://shaders/ied_cord.gdshader")
	return _cord_mat





func catches(s) -> bool:
	if s == null or not is_instance_valid(s) or s.dead or s.downed:
		return false
	if int(s.team) == team:
		return false
	if bool(s.get("below")):
		return false
	if s.has_method("stowed") and s.stowed():
		return false
	return true



func step_catches(from: Vector3, to: Vector3) -> bool:
	var p: = Vector2(to.x, to.z)
	if seg_dist(p, a2, b2) < TRIP_R:
		return true
	var at: = global_position_or_at()
	if p.distance_to(Vector2(at.x, at.z)) < float(IedLooks.RADIUS[look]):
		return true
	if from == Vector3.INF:
		return false
	return crosses(Vector2(from.x, from.z), p, a2, b2)



func hull_catches(v) -> bool:
	var hull: Vector3 = Vehicle.HULL[v.kind]
	var hx: float = hull.x * 0.5 + HULL_MARGIN
	var hz: float = hull.z * 0.5 + HULL_MARGIN
	var inv: Basis = v.global_transform.basis.inverse()
	var o: Vector3 = v.global_position
	var at: = global_position_or_at()
	var a: Vector3 = inv * (a3 - o)
	var b: Vector3 = inv * (wire_to - o)
	var c: Vector3 = inv * (at - o)
	var r: = float(IedLooks.RADIUS[look])
	if absf(c.x) < hx + r and absf(c.z) < hz + r:
		return true
	return seg_hits_rect(Vector2(a.x, a.z), Vector2(b.x, b.z), Vector2(hx, hz))



func round_hits(from: Vector3, to: Vector3) -> bool:
	var at: = global_position_or_at()
	var r: = float(IedLooks.RADIUS[look]) + HIT_PAD
	var h: = float(IedLooks.HEIGHT[look]) + HIT_PAD
	var p0: = Vector2(from.x - at.x, from.z - at.z)
	var d: = Vector2(to.x - from.x, to.z - from.z)
	var a: = d.dot(d)
	var t0: = 0.0
	var t1: = 1.0
	if a < 1e-08:
		if p0.length() > r:
			return false
	else:

		var bq: = 2.0 * p0.dot(d)
		var cq: = p0.dot(p0) - r * r
		var disc: = bq * bq - 4.0 * a * cq
		if disc < 0.0:
			return false
		var sq: = sqrt(disc)
		t0 = maxf(( - bq - sq) / (2.0 * a), 0.0)
		t1 = minf(( - bq + sq) / (2.0 * a), 1.0)
		if t0 > t1:
			return false
	var y0: = lerpf(from.y, to.y, t0) - at.y
	var y1: = lerpf(from.y, to.y, t1) - at.y
	return minf(y0, y1) <= h and maxf(y0, y1) >= -0.05



func set_off(why: String, after: = FUSE) -> void :
	if blown or puppet:
		return
	if fuse >= 0.0 and fuse <= after:
		return
	fuse = after
	cause = why



func centre() -> Vector3:
	return global_position_or_at() + Vector3.UP * CENTRE_Y




func go_off() -> void :
	if blown or puppet:
		return
	blown = true
	var g: = game
	var c: = centre()
	var t: = team
	visible = false
	if g != null:
		if g.has_method("on_explosion"):
			g.on_explosion(c, t, Vector3.UP, BLAST_SIZE, ExplosionFX.Kind.AIR_BOMB, SOUND_DB)
		if g.has_method("apply_blast"):
			g.apply_blast(c, t, null, LETHAL, BLAST, DAMAGE, ARMOUR, null, Soldier.FLING_BOMB)
		if g.has_method("kick_camera"):
			g.kick_camera(c, KICK)
	queue_free()





static func seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab: = b - a
	var l2: = ab.length_squared()
	if l2 < 1e-08:
		return p.distance_to(a)
	var t: = clampf((p - a).dot(ab) / l2, 0.0, 1.0)
	return p.distance_to(a + ab * t)



static func crosses(p0: Vector2, p1: Vector2, a: Vector2, b: Vector2) -> bool:
	var r: = p1 - p0
	var s: = b - a
	var den: = r.cross(s)
	if absf(den) < 1e-09:
		return false
	var t: = (a - p0).cross(s) / den
	var u: = (a - p0).cross(r) / den
	return t >= 0.0 and t <= 1.0 and u >= 0.0 and u <= 1.0



static func seg_hits_rect(a: Vector2, b: Vector2, half: Vector2) -> bool:
	if absf(a.x) <= half.x and absf(a.y) <= half.y:
		return true
	if absf(b.x) <= half.x and absf(b.y) <= half.y:
		return true
	var c: = [Vector2( - half.x, - half.y), Vector2(half.x, - half.y), Vector2(half.x, half.y), Vector2( - half.x, half.y)]
	for i in 4:
		if crosses(a, b, c[i], c[(i + 1) % 4]):
			return true
	return false




static func wire_end(at: Vector3, to: Vector3, fallback_dir: Vector3) -> Vector3:
	var d: = Vector3(to.x - at.x, 0.0, to.z - at.z)
	if d.length() < WIRE_MIN:
		var f: = Vector3(fallback_dir.x, 0.0, fallback_dir.z)
		if f.length_squared() < 1e-06:
			f = Vector3.RIGHT
		return at + f.normalized() * WIRE_DEFAULT
	if d.length() > WIRE_MAX:
		d = d.normalized() * WIRE_MAX
	return at + d
