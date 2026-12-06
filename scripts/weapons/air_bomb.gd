class_name AirBomb
extends Node3D





















const GRAVITY: = 7.2



const DRAG: = 0.012
const RADIUS: = 0.26
const MAX_LIFE: = 30.0




const LETHAL: = Grenade.LETHAL * 4.4
const BLAST: = Grenade.BLAST * 5.4
const DAMAGE: = Grenade.MAX_DAMAGE * 5.6
const ARMOUR: = 430.0


const SOUND_DB: = 11.0



const LENGTH: = 2.4
const GIRTH: = 0.5

static var _body_mesh: Mesh = null
static var _nose_mesh: Mesh = null
static var _fin_mesh: Mesh = null
static var _mat: StandardMaterial3D = null

var team: = 0
var shooter: Node = null
var live: = true
var net_cosmetic: = false


signal detonated(where: Vector3, normal: Vector3)
var _game: Node = null
var _vel: = Vector3.ZERO


const BLAST_SOUND: = preload("res://scripts/fx/blast_sound.gd")
var _heard: = false
var _life: = 0.0


func launch(g: Node, by: Node, in_team: int, from: Vector3, velocity: Vector3) -> void :
	NetVehicles.launched(g, NetVehicles.P.AIR_BOMB, by, in_team, from, velocity)
	_game = g
	shooter = by
	team = in_team
	_vel = velocity
	global_position = from
	_build_mesh()
	if velocity.length_squared() > 0.01:
		look_at(from + velocity.normalized(), Vector3.UP)


func _build_mesh() -> void :
	if _body_mesh == null:
		var body: = CylinderMesh.new()
		body.top_radius = GIRTH * 0.5
		body.bottom_radius = GIRTH * 0.5
		body.height = LENGTH * 0.62
		body.radial_segments = 10
		body.rings = 1
		_body_mesh = body
		var nose: = CylinderMesh.new()
		nose.top_radius = 0.02
		nose.bottom_radius = GIRTH * 0.5
		nose.height = LENGTH * 0.26
		nose.radial_segments = 10
		nose.rings = 1
		_nose_mesh = nose
		var fin: = BoxMesh.new()
		fin.size = Vector3(0.03, LENGTH * 0.22, GIRTH * 0.9)
		_fin_mesh = fin
		_mat = StandardMaterial3D.new()
		_mat.albedo_color = Color(0.22, 0.24, 0.17)
		_mat.roughness = 0.68
		_mat.metallic = 0.15


	var body: = MeshInstance3D.new()
	body.mesh = _body_mesh
	body.material_override = _mat
	body.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(body)
	var nose: = MeshInstance3D.new()
	nose.mesh = _nose_mesh
	nose.material_override = _mat
	nose.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	nose.position = Vector3(0.0, 0.0, - LENGTH * 0.44)
	nose.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nose)
	for k in 4:
		var fin: = MeshInstance3D.new()
		fin.mesh = _fin_mesh
		fin.material_override = _mat
		fin.position = Vector3(0.0, 0.0, LENGTH * 0.38)
		fin.rotation_degrees = Vector3(0.0, 0.0, 45.0 + 90.0 * k)
		fin.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(fin)


func _physics_process(delta: float) -> void :

	if net_cosmetic:
		delta = NetCopyClock.step(delta)
	if not live:
		return
	_life += delta
	if _life >= MAX_LIFE:
		_burst(global_position, Vector3.UP)
		return
	_vel.y -= GRAVITY * delta
	_vel *= 1.0 - DRAG * delta
	if not _heard:
		_heard = BLAST_SOUND.asked(_game, self, _vel, GRAVITY, BLAST_SOUND.Round.BOMB)
	var step: = _vel * delta

	var q: = PhysicsRayQueryParameters3D.create(global_position, 
		global_position + step + step.normalized() * RADIUS, 
		RoofStrike.mask(Soldier.LAYER_WORLD | Soldier.LAYER_SOLDIER, true))
	q.collide_with_areas = false
	var hit: = get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		_burst(hit.position, hit.normal, hit.get("collider"))
		return



	if global_position.y + step.y <= 0.0 and _vel.y < 0.0:
		var k: = clampf(global_position.y / maxf( - step.y, 0.001), 0.0, 1.0)
		_burst(global_position + step * k, Vector3.UP)
		return
	global_position += step
	if _vel.length_squared() > 0.01:
		look_at(global_position + _vel.normalized(), Vector3.UP)


func _burst(at: Vector3, normal: Vector3, on: Object = null) -> void :
	if not live:
		return
	if net_cosmetic:
		live = false
		queue_free()
		return
	live = false
	var n: = normal.normalized() if normal.length_squared() > 0.01 else Vector3.UP
	var centre: = at + n * 1.1
	detonated.emit(centre, n)
	if _game != null:
		var src: Node = shooter if is_instance_valid(shooter) else null





		var roofed: = RoofStrike.is_roof(on, true)
		if roofed:
			_game.apply_blast(centre, team, src, LETHAL, BLAST, DAMAGE, ARMOUR, 
				null, Soldier.FLING_BOMB)
		_game.on_explosion(centre, team, n, 1.0, ExplosionFX.Kind.AIR_BOMB, SOUND_DB)
		if not roofed:
			_game.apply_blast(centre, team, src, LETHAL, BLAST, DAMAGE, ARMOUR, 
				null, Soldier.FLING_BOMB)
		else:
			RoofStrike.hit(_game, on, at)
		if _game.has_method("kick_camera"):
			_game.kick_camera(centre, 1.0)
	queue_free()
