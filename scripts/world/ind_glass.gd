class_name IndGlass
extends StaticBody3D









































const LAYER: = 16

const THICK: = 0.06


const BLAST_K: = 2.0
const BLAST_PAST: = 3.0

const BROKEN_MARK: = 0.006

static var on: = not UserArgs.args.has("--noglass")

static var broken: = 0
static var by_rounds: = 0
static var _mat: ShaderMaterial = null

var hall: IndHall = null

var panes: = 0
var _m: IndMesh = IndMesh.new()
var _mi: MeshInstance3D = null

var _piece_of: = PackedInt32Array()

var _shapes: = {}


func setup(h: IndHall) -> void :
	hall = h
	name = "HallGlass"
	collision_layer = LAYER
	collision_mask = 0




func add_pane(p: IndHall.Piece, tile: Array, shade: float) -> void :
	var w: = p.wall
	var n: = hall.outward(w)
	var h: = IndHall.WIN_HEAD - IndHall.SILL_H
	for part in 2:
		var a: = IndHall.SILL_H if part == 0 else IndHall.CUT_H
		var b: = IndHall.CUT_H if part == 0 else IndHall.WIN_HEAD
		var v0: = 1.0 - (a - IndHall.SILL_H) / h
		var v1: = 1.0 - (b - IndHall.SILL_H) / h
		var p0: = hall._wall_lp(w, p.t0, 0.0, a)
		var p1: = hall._wall_lp(w, p.t1, 0.0, a)
		var up: = Vector3.UP * (b - a)
		_m.quad(p0, p1, p1 + up, p0 + up, n, (p1 - p0).normalized(), Vector3.UP, int(tile[0]), IndMesh.Kind.GLASS, 
			Vector2(0.002, v0), Vector2(0.998, v0), Vector2(0.998, v1), Vector2(0.002, v1), p.id, 
			IndMesh.ALWAYS if part == 0 else IndMesh.WHOLE, shade)
	var c0: = hall._wall_lp(w, p.t0, 0.0, IndHall.SILL_H)
	var c1: = hall._wall_lp(w, p.t1, 0.0, IndHall.WIN_HEAD)
	var cs: = CollisionShape3D.new()
	var bs: = BoxShape3D.new()
	var run: = c1 - c0
	bs.size = Vector3(maxf(absf(run.x), THICK), h, maxf(absf(run.z), THICK))
	cs.shape = bs
	cs.position = (c0 + c1) * 0.5
	add_child(cs)
	_piece_of.append(p.id)
	_shapes[p.id] = cs
	panes += 1



func finish() -> bool:
	var mesh: = _m.commit()
	_m = null
	if mesh == null or panes == 0:
		return false
	_mi = MeshInstance3D.new()
	_mi.name = "Panes"
	_mi.mesh = mesh
	_mi.material_override = material()
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mi.set_instance_shader_parameter(&"hall_row", float(hall.row))
	_mi.set_instance_shader_parameter(&"hall_open", 0.0)
	add_child(_mi)
	return true



func set_open(v: bool) -> void :
	if _mi != null and is_instance_valid(_mi):
		_mi.set_instance_shader_parameter(&"hall_open", 1.0 if v else 0.0)




func drop(pid: int) -> void :
	var cs: CollisionShape3D = _shapes.get(pid)
	if cs != null and is_instance_valid(cs) and not cs.disabled:
		cs.disabled = true







func round_meets(s: Soldier, space: PhysicsDirectSpaceState3D, q: PhysicsRayQueryParameters3D, 
		res: Dictionary) -> Dictionary:
	var at: Vector3 = res.position
	var idx: int = res.shape
	var from: Vector3 = q.from
	var to: Vector3 = q.to
	var dir: Vector3 = (to - from).normalized()

	if not Net.puppet():
		if s != null and s.crew_ticked and TickCrew.phase:
			s.crew_out.append(shatter.bind(idx, at, dir))
		else:
			shatter(idx, at, dir)
	var mask: int = q.collision_mask
	q.collision_mask = mask & ~ LAYER
	return space.intersect_ray(q)





func shatter(idx: int, at: Vector3, dir: Vector3) -> void :
	if idx < 0 or idx >= _piece_of.size() or hall == null or not is_instance_valid(hall):
		return
	var pid: = _piece_of[idx]
	if not hall.break_glass(pid):
		return
	by_rounds += 1
	var g = hall.game()
	if g == null or not is_instance_valid(g):
		return
	burst(g, at, dir)
	NetGlass.tell(g, hall, PackedInt32Array([pid]))




static func burst(g: Node, at: Vector3, dir: Vector3) -> void :
	g.spawn_dust(at, dir, 3, 0.5, 0.55, Color(0.8, 0.84, 0.86, 0.0))
	g.on_sound(null, at, Game.Sfx.IMPACT, false, -4.0)



func pane_at(pid: int) -> Vector3:
	var cs: CollisionShape3D = _shapes.get(pid)
	if cs == null or not is_instance_valid(cs):
		return global_position
	return global_transform * cs.position



static func material() -> ShaderMaterial:
	if _mat != null:
		return _mat
	var m: = ShaderMaterial.new()
	m.shader = load("res://shaders/ind_glass.gdshader")
	m.set_shader_parameter("tiles", load(IndTiles.DIR + "ind_tiles_albedo.png") as TextureLayered)
	m.set_shader_parameter("piece_state", IndTiles.state())
	m.set_shader_parameter("tall_layer", IndTiles.layer("window_tall"))






	m.render_priority = -105
	_mat = m
	return m




static func test_round(space: PhysicsDirectSpaceState3D, from: Vector3, to: Vector3) -> Dictionary:
	var q: = PhysicsRayQueryParameters3D.create(from, to, Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER | LAYER)
	q.collide_with_areas = false
	var res: = space.intersect_ray(q)
	if not res.is_empty() and res.collider is IndGlass:
		res = (res.collider as IndGlass).round_meets(null, space, q, res)
	return res
