class_name UnitCam
extends Node



























enum Mode{OFF, FIRST, THIRD}





const FIRST_FOV: = 74.0
const THIRD_FOV: = 58.0







const EASE: = 9.0



const LOOK_EASE: = 13.0







const FIRST_LEAD: = 0.34





const THIRD_BACK: = 4.4
const THIRD_UP: = 2.05
const THIRD_SIDE: = 1.05


const THIRD_HULL: = 2.15



const THIRD_HULL_UP: = 1.35









const THIRD_LOOK: = 13.0






const THIRD_MIN: = 1.15


const SKIN: = 0.22


const REACH: = 34.0

var game: Node = null

var _mode: int = Mode.OFF
var _target: Node3D = null
var _cam: Camera3D = null
var _pos: = Vector3.ZERO
var _look: = Vector3.ZERO


func mode() -> int:
	return _mode


func active() -> bool:
	return _mode != Mode.OFF and _live()


func target() -> Node3D:
	return _target if _live() else null



func camera() -> Camera3D:
	return _cam if _cam != null and is_instance_valid(_cam) else null








func cycle(who: Node3D) -> int:
	if who != null and is_instance_valid(who) and who != _target\
	and _mode != Mode.OFF:
		_enter(who, _mode)
		return _mode
	match _mode:
		Mode.OFF:
			if who == null or not is_instance_valid(who):
				return Mode.OFF
			_enter(who, Mode.FIRST)
		Mode.FIRST:
			_enter(_target, Mode.THIRD)
		_:
			stop()
	return _mode



func stop() -> void :
	_show()
	_mode = Mode.OFF
	_target = null
	if game != null and game.camera != null and is_instance_valid(game.camera):
		game.camera.make_current()


func _enter(who: Node3D, to: int) -> void :
	if who == null or not is_instance_valid(who):
		stop()
		return
	_show()
	_target = who
	_mode = to
	_build()
	_cam.fov = FIRST_FOV if to == Mode.FIRST else THIRD_FOV





	_pos = _want_eye()
	_look = _want_look()
	_cam.global_position = _pos
	_face()
	_cam.make_current()
	_hide_own()





func _hide_own() -> void :
	if _target is Soldier:
		(_target as Soldier).set_view_hidden(_mode == Mode.FIRST)


func _show() -> void :


	if is_instance_valid(_target) and _target is Soldier:
		(_target as Soldier).set_view_hidden(false)


func _live() -> bool:
	return _target != null and is_instance_valid(_target)


func _build() -> void :
	if _cam != null and is_instance_valid(_cam):
		return
	_cam = Camera3D.new()
	_cam.name = "UnitCam"

	_cam.cull_mask &= ~ BlackFog.LAYER
	_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
	_cam.near = 0.08
	_cam.far = 600.0
	game.add_child(_cam)




func tick(delta: float) -> void :
	if _mode == Mode.OFF:
		return



	if not _live() or _dead():
		stop()
		return
	var k: float = 1.0 - exp( - EASE * delta)
	var kl: float = 1.0 - exp( - LOOK_EASE * delta)
	_pos = _pos.lerp(_want_eye(), k)
	_look = _look.lerp(_want_look(), kl)
	_cam.global_position = _pos
	_face()
	if not _cam.current:
		_cam.make_current()

	if game != null:
		var at: Vector3 = game.camera_focus()
		var to: = Vector3(_target.global_position.x, 0.0, 
			_target.global_position.z)
		game.look_at_ground(at.lerp(to, k))


func _face() -> void :


	if _pos.distance_squared_to(_look) < 0.04:
		return
	var up: = Vector3.UP
	if absf((_look - _pos).normalized().dot(up)) > 0.999:
		up = Vector3.BACK
	_cam.look_at(_look, up)


func _dead() -> bool:
	if _target is Soldier:
		return (_target as Soldier).dead
	if _target is Vehicle:
		return (_target as Vehicle).dead
	return false





func _eye() -> Vector3:
	if _target is Soldier:
		return (_target as Soldier).eye_position()
	if _target.has_method("view_eye"):
		return _target.view_eye()
	return _target.global_position + Vector3.UP * 1.6








func _aim() -> Vector3:
	if _target is Soldier:
		var s: = _target as Soldier
		if s.brain != null and is_instance_valid(s.brain)\
		and s.brain.has_target():
			return s.brain.target_point()
		var f: Vector3 = s.desired_facing
		if f.length_squared() < 0.001:
			f = - s.global_transform.basis.z
		return _eye() + f.normalized() * REACH
	if _target.has_method("view_look"):
		return _target.view_look()
	return _eye() - _target.global_transform.basis.z * REACH





func _facing() -> Vector3:
	var f: = - _target.global_transform.basis.z
	if _target is Soldier:
		var d: Vector3 = (_target as Soldier).desired_facing
		if d.length_squared() > 0.001:
			f = d
	f.y = 0.0
	if f.length_squared() < 0.0001:
		return Vector3.FORWARD
	return f.normalized()


func _want_look() -> Vector3:
	if _mode == Mode.FIRST:
		return _aim()
	var eye: = _eye()
	var to: = _aim() - eye
	if to.length_squared() < 0.001:
		return eye + _facing() * THIRD_LOOK
	return eye + to.normalized() * THIRD_LOOK


func _want_eye() -> Vector3:
	var eye: = _eye()
	if _mode == Mode.FIRST:
		return _push_out(eye, (_aim() - eye), FIRST_LEAD)

	var f: = _facing()
	var side: = f.cross(Vector3.UP).normalized()
	var scale: float = THIRD_HULL if _target is Vehicle else 1.0
	var up_scale: float = THIRD_HULL_UP if _target is Vehicle else 1.0
	var want: = eye\
	- f * (THIRD_BACK * scale)\
	+ Vector3.UP * (THIRD_UP * up_scale)\
	+ side * (THIRD_SIDE * scale)




	var to: = want - eye
	var d: = to.length()
	if d < 0.001:
		return eye
	var hit: = _cast(eye, want)
	if hit >= 0.0:
		d = maxf(hit - SKIN, 0.0)
	if d < THIRD_MIN:

		return _push_out(eye, (_aim() - eye), FIRST_LEAD)
	return eye + to / to.length() * d



func _push_out(from: Vector3, dir: Vector3, lead: float) -> Vector3:
	if dir.length_squared() < 0.0001:
		return from
	var d: = dir.normalized()
	var hit: = _cast(from, from + d * lead)
	if hit >= 0.0:
		lead = maxf(hit - 0.1, 0.0)
	return from + d * lead



func _cast(a: Vector3, b: Vector3) -> float:
	if _target == null or not _target.is_inside_tree():
		return -1.0
	var space: = _target.get_world_3d().direct_space_state
	if space == null:
		return -1.0
	var q: = PhysicsRayQueryParameters3D.create(a, b, Soldier.LAYER_WORLD, 
		[_target.get_rid()])
	q.collide_with_areas = false
	var hit: = space.intersect_ray(q)
	if hit.is_empty():
		return -1.0
	return a.distance_to(hit.position)
