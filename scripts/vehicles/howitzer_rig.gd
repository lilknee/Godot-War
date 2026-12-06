class_name HowitzerRig
extends RefCounted



































const SCENE: = "res://Assets/Vehicles/M119/m119.scn"


const RECOIL: = 0.82
const RECOIL_BACK: = 0.055
const RECOIL_HOLD: = 0.09
const RECOIL_HOME: = 0.62

const HOP: = 0.045
const HOP_TIME: = 0.5


const BUMP_HEAVE: = 0.022
const BUMP_ROLL: = 0.016
const BUMP_PITCH: = 0.012
const BUMP_FULL: = 4.0

var trail_down: = 0.17

var trail_towed: = 0.0

const TRAVEL_ELEV: = deg_to_rad(-2.0)

const TRAVERSE: = deg_to_rad(5.0)

const ELEV_RATE: = deg_to_rad(14.0)
const TRAV_RATE: = deg_to_rad(4.0)







const ELEV_PER_TURN: = deg_to_rad(8.0)
const TRAV_PER_TURN: = deg_to_rad(1.2)
const CRANK_RATE: = 1.6

var veh: Vehicle = null
var root: Node3D = null
var _wheels: Array[Node3D] = []
var _cradle: Node3D = null
var _barrel: Node3D = null
var _muzzle: Marker3D = null
var _breech: Marker3D = null
var _pintle: Node3D = null
var _cord: MeshInstance3D = null

var _hands: Array[Node3D] = [null, null]
var _hand_axis: Array[Vector3] = [Vector3.BACK, Vector3.RIGHT]
var _hand_r: Array[float] = [0.1, 0.1]


var lunette_l: = Vector3(0.0, 0.7, 3.34)
var spade_l: = Vector3(0.0, 0.57, 3.21)
var trunnion_l: = Vector3(0.0, 1.03, 0.59)
var bore_rest: = Vector3(0.0, -0.107, -0.994)
var wheel_r: = 0.4535
var track: = 1.4

var trail_len: = 3.34
var _rest_elev: = 0.0

var axle: = Vector3.ZERO
var yaw: = 0.0
var trail: = 0.0
var elev: = TRAVEL_ELEV
var traverse: = 0.0
var want_elev: = TRAVEL_ELEV
var want_traverse: = 0.0
var recoil: = 0.0
var _rt: = INF
var _spin: = 0.0
var _road: = 0.0
var _speed: = 0.0
var _dirty: = true
var _towing: = true

var cord_to: = Vector3.INF

var _pit_q: = -1


func setup(v: Vehicle, model: Node3D) -> bool:
	veh = v
	if not ResourceLoader.exists(SCENE):
		push_warning("%s missing -- run tools/bake_m35.gd" % SCENE)
		return false
	root = (load(SCENE) as PackedScene).instantiate() as Node3D
	root.name = "Gun"
	root.top_level = true
	model.add_child(root)
	for nm in ["WheelL", "WheelR"]:
		var w: = root.get_node_or_null(nm) as Node3D
		if w != null:
			_wheels.append(w)
	_cradle = root.get_node_or_null("Cradle") as Node3D
	_barrel = root.get_node_or_null("Cradle/Barrel") as Node3D
	_muzzle = root.get_node_or_null("Cradle/Barrel/Muzzle") as Marker3D
	_breech = root.get_node_or_null("Cradle/Barrel/Breech") as Marker3D
	_pintle = model.get_node_or_null("Body/Pintle") as Node3D
	if root.has_meta(&"gun"):
		var g: Dictionary = root.get_meta(&"gun")
		lunette_l = g.get("lunette", lunette_l)
		spade_l = g.get("spade", spade_l)
		trunnion_l = g.get("trunnion", trunnion_l)
		bore_rest = (g.get("bore", bore_rest) as Vector3).normalized()
		wheel_r = float(g.get("wheel_r", wheel_r))
		track = float(g.get("track", track))
		var hands: Dictionary = g.get("hands", {})
		for i in 2:
			var nm: = "HandE" if i == 0 else "HandT"
			_hands[i] = root.get_node_or_null(nm) as Node3D
			var h: Dictionary = hands.get(nm, {})
			_hand_axis[i] = (h.get("axis", _hand_axis[i]) as Vector3).normalized()
			_hand_r[i] = float(h.get("r", _hand_r[i]))
	trail_len = Vector2(lunette_l.y - wheel_r, lunette_l.z).length()
	_rest_elev = atan2(bore_rest.y, - bore_rest.z)

	var sp: = Vector2(spade_l.z, spade_l.y - wheel_r)
	trail_down = atan2(sp.y, sp.x) + asin(clampf(wheel_r / maxf(sp.length(), 0.5), -1.0, 1.0))
	_build_cord()
	hitch_now()
	return true


func valid() -> bool:
	return root != null and is_instance_valid(root)






func frame() -> Transform3D:
	var b: = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, trail)
	var hub: = Vector3.UP * wheel_r
	return Transform3D(b, axle + hub - b * hub)



func point(local: Vector3) -> Vector3:
	return frame() * local



func ahead() -> Vector3:
	return Vector3( - sin(yaw), 0.0, - cos(yaw))


func left() -> Vector3:
	return Vector3( - cos(yaw), 0.0, sin(yaw))


func lunette_w() -> Vector3:
	return point(lunette_l)


func spade_w() -> Vector3:
	return point(spade_l)



func handle_w(side: int) -> Vector3:
	var s: = -1.0 if side == 0 else 1.0
	return point(lunette_l + Vector3(s * 0.26, 0.1, -0.46))


func breech_w() -> Vector3:
	if _breech != null:
		return _breech.global_position
	return point(trunnion_l + Vector3(0.0, 0.08, 0.3))






func breech_rest_w() -> Vector3:
	return breech_w() + bore_w() * _recoil_now()


func muzzle_w() -> Vector3:
	if _muzzle != null:
		return _muzzle.global_position
	return point(Vector3(0.0, 1.2, -2.6))


func bore_w() -> Vector3:
	var d: = muzzle_w() - breech_w()
	return d.normalized() if d.length_squared() > 0.01 else ahead()




func sight_w() -> Vector3:
	return point(trunnion_l + Vector3(-0.36, 0.14, -0.05))


func wheel_handle_w(which: int) -> Vector3:

	return point(trunnion_l + (Vector3(-0.4, -0.12, -0.3) if which == 0 else Vector3(-0.42, -0.3, 0.18)))



func lever_w() -> Vector3:
	return breech_w() + left() * 0.12 + Vector3.UP * -0.05


func wheel_w(side: int) -> Vector3:
	return point(Vector3((-0.5 if side == 0 else 0.5) * track, wheel_r, 0.0))


func pintle_w() -> Vector3:
	if _pintle != null and is_instance_valid(_pintle):
		return _pintle.global_position
	return veh.global_position + veh.global_transform.basis.z * 2.8 + Vector3.UP * 0.66



func hitch_now() -> void :
	var h: = pintle_w()
	var back: = veh.global_transform.basis.z
	back.y = 0.0
	back = back.normalized() if back.length_squared() > 0.01 else Vector3.BACK
	axle = Vector3(h.x, 0.0, h.z) + back * trail_len
	axle.y = _ground_at(axle)

	yaw = atan2( - back.x, - back.z)
	_towing = true
	trail = _trail_for(h.y)
	trail_towed = trail
	elev = TRAVEL_ELEV
	want_elev = TRAVEL_ELEV
	traverse = 0.0
	want_traverse = 0.0
	_dirty = true
	apply(0.0)




func _ground_at(p: Vector3) -> float:
	var y: = veh.global_position.y
	var g = veh.game

	if _pit_q < 0:
		_pit_q = 1 if g != null and g.has_method("pit_ride_y") else 0
	if _pit_q == 0:
		return y
	var r: float = g.pit_ride_y(p)
	if r < -0.001:
		return r

	return 0.0 if y < -0.001 else y



func _trail_for(y: float) -> float:
	var rise: = y - (axle.y + wheel_r)
	var l: = Vector2(lunette_l.z, lunette_l.y - wheel_r)
	var want: = asin(clampf(rise / maxf(l.length(), 0.5), -0.9, 0.9))
	return atan2(l.y, l.x) - want










const PLACED_GAP: = 1.5


func tow(delta: float) -> void :
	if not valid():
		return
	_towing = true
	var h: = pintle_w()
	var to: = Vector3(h.x - axle.x, 0.0, h.z - axle.z)
	if absf(to.length() - trail_len) > PLACED_GAP:
		hitch_now()
		return
	if to.length_squared() < 0.0001:
		return
	var before: = axle
	var dir: = to.normalized()

	var line: = PitTow.rail_dir(veh)
	if line != Vector3.ZERO:
		dir = dir.lerp(line, clampf(delta * PitTow.RAIL_RATE, 0.0, 1.0)).normalized()
	axle = Vector3(h.x, 0.0, h.z) - dir * trail_len
	axle.y = _ground_at(axle)
	yaw = atan2(dir.x, dir.z)
	trail = _trail_for(h.y)
	trail_towed = trail
	var moved: = Vector2(axle.x - before.x, axle.z - before.z)
	var dist: = moved.length()

	var sgn: = 1.0 if moved.dot(Vector2(ahead().x, ahead().z)) >= 0.0 else -1.0
	_spin += sgn * dist / maxf(wheel_r, 0.1)
	_road += dist
	if delta > 0.0:
		_speed = lerpf(_speed, dist / delta, clampf(delta * 4.0, 0.0, 1.0))
	elev = move_toward(elev, TRAVEL_ELEV, ELEV_RATE * delta)
	traverse = move_toward(traverse, 0.0, TRAV_RATE * delta)
	_dirty = true
	apply(delta)







func hold_trail(end_w: Vector3, lift: float, pivot_axle: bool) -> void :
	_towing = false
	var flat: = Vector3(end_w.x - axle.x, 0.0, end_w.z - axle.z)
	if pivot_axle:
		if flat.length_squared() > 0.04:
			yaw = atan2(flat.x, flat.z)
	else:

		var back: = Vector3(sin(yaw), 0.0, cos(yaw))
		var along: = flat.dot(back)
		var before: = axle
		axle += back * (along - trail_len)
		var moved: = axle - before
		_spin += - (moved.dot(back)) / maxf(wheel_r, 0.1)
	trail = trail_down - lift_to_pitch(lift)
	_dirty = true



func lift_to_pitch(lift: float) -> float:
	return asin(clampf(lift / maxf(trail_len, 0.5), 0.0, 0.6))




func end_at(heading: float) -> Vector3:
	return axle + Vector3(sin(heading), 0.0, cos(heading)) * trail_len



func hitch_on() -> void :
	_towing = true
	tow(0.0)




func towed_lift() -> float:
	return trail_len * sin(maxf(trail_down - trail_towed, 0.0))



func emplace() -> void :
	_towing = false
	trail = trail_down
	_dirty = true





func lay(elevation: float, trav: float) -> void :
	want_elev = elevation
	want_traverse = clampf(trav, - TRAVERSE, TRAVERSE)


func laid() -> bool:
	return absf(elev - want_elev) < deg_to_rad(0.6) and absf(traverse - want_traverse) < deg_to_rad(0.4)



func bearing() -> float:
	return wrapf(yaw + traverse, - PI, PI)




func crank(delta: float) -> bool:
	var e0: = elev
	var t0: = traverse
	elev = move_toward(elev, want_elev, ELEV_PER_TURN * CRANK_RATE * delta)
	traverse = move_toward(traverse, want_traverse, TRAV_PER_TURN * CRANK_RATE * delta)
	if e0 == elev and t0 == traverse:
		return false
	_dirty = true
	return true



func cranking(which: int) -> bool:
	if which == 0:
		return absf(elev - want_elev) > 0.0001
	return absf(traverse - want_traverse) > 0.0001



func _hand_turn(which: int) -> float:
	if which == 0:
		return (elev - TRAVEL_ELEV) / ELEV_PER_TURN * TAU
	return traverse / TRAV_PER_TURN * TAU



func knob_w(which: int) -> Vector3:
	var h: Node3D = _hands[which]
	if h == null or not is_instance_valid(h) or not h.is_inside_tree():
		return wheel_handle_w(which)
	var up: = Vector3.UP if absf(_hand_axis[which].y) < 0.9 else Vector3.BACK
	var rim: = (up - _hand_axis[which] * up.dot(_hand_axis[which])).normalized() * _hand_r[which] * 0.86
	return h.global_transform * rim



func hand_w(which: int) -> Vector3:
	var h: Node3D = _hands[which]
	if h == null or not is_instance_valid(h) or not h.is_inside_tree():
		return wheel_handle_w(which)
	return h.global_position



func kick() -> void :
	_rt = 0.0
	_dirty = true


func recoiling() -> bool:
	return _rt < RECOIL_BACK + RECOIL_HOLD + RECOIL_HOME + HOP_TIME



func ejecting() -> bool:
	return _rt >= RECOIL_BACK + RECOIL_HOLD and _rt < RECOIL_BACK + RECOIL_HOLD + 0.08



func tick_laid(delta: float) -> void :
	if not valid():
		return


	if veh != null and veh.net_puppet:
		var e0: = elev
		var t0: = traverse
		elev = move_toward(elev, want_elev, ELEV_PER_TURN * CRANK_RATE * delta)
		traverse = move_toward(traverse, want_traverse, TRAV_PER_TURN * CRANK_RATE * delta)
		if e0 != elev or t0 != traverse:
			_dirty = true
	if _rt != INF:
		_rt += delta
		_dirty = true
		if _rt > RECOIL_BACK + RECOIL_HOLD + RECOIL_HOME + HOP_TIME:
			_rt = INF
	apply(delta)


func apply(delta: float) -> void :
	if not valid():
		return
	if not _dirty and cord_to == Vector3.INF and not (_cord != null and _cord.visible):
		return
	_dirty = false
	var xf: = frame()

	if _towing and _speed > 0.05:
		var k: = smoothstep(0.3, BUMP_FULL, _speed)
		var heave: = (sin(_road * 2.1) * 0.6 + sin(_road * 5.3 + 1.7) * 0.4) * BUMP_HEAVE * k
		var roll: = (sin(_road * 1.7 + 0.4) * 0.7 + sin(_road * 4.4) * 0.3) * BUMP_ROLL * k
		var pitch: = sin(_road * 3.1 + 2.2) * BUMP_PITCH * k
		var hub: = xf * (Vector3.UP * wheel_r)
		var b: = xf.basis * Basis(Vector3.BACK, roll) * Basis(Vector3.RIGHT, pitch)
		xf = Transform3D(b, hub + Vector3.UP * heave - b * (Vector3.UP * wheel_r))

	if _rt != INF:
		var k2: = clampf(_rt / HOP_TIME, 0.0, 1.0)
		var up: = sin(k2 * PI) * HOP * (1.0 - k2)
		xf.origin += Vector3.UP * up
		xf.basis = xf.basis * Basis(Vector3.RIGHT, - up * 0.6)
	root.global_transform = xf
	for w in _wheels:
		w.rotation.x = - _spin
	if _cradle != null:


		var c: = elev - _rest_elev - trail
		_cradle.rotation = Vector3(c, traverse, 0.0)
	if _barrel != null:
		_barrel.position = - bore_rest * _recoil_now()
	for i in 2:
		if _hands[i] != null:
			_hands[i].transform.basis = Basis(_hand_axis[i], _hand_turn(i))
	_place_cord()


func _recoil_now() -> float:
	if _rt == INF:
		return 0.0
	if _rt < RECOIL_BACK:
		var a: = _rt / RECOIL_BACK
		return RECOIL * (1.0 - (1.0 - a) * (1.0 - a))
	if _rt < RECOIL_BACK + RECOIL_HOLD:
		return RECOIL
	var b: = clampf((_rt - RECOIL_BACK - RECOIL_HOLD) / RECOIL_HOME, 0.0, 1.0)

	return RECOIL * (1.0 - b) * (1.0 - b * 0.35)




func _build_cord() -> void :
	_cord = MeshInstance3D.new()
	_cord.name = "Lanyard"
	var m: = CylinderMesh.new()
	m.top_radius = 0.006
	m.bottom_radius = 0.006
	m.height = 1.0
	m.radial_segments = 4
	m.rings = 1
	_cord.mesh = m
	var mat: = StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.19, 0.14)
	mat.roughness = 0.9
	_cord.material_override = mat
	_cord.top_level = true
	_cord.visible = false
	_cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(_cord)


func _place_cord() -> void :
	if _cord == null:
		return
	if cord_to == Vector3.INF:
		_cord.visible = false
		return
	var a: = lever_w()
	var b: = cord_to
	var d: = b - a
	var l: = d.length()
	if l < 0.05:
		_cord.visible = false
		return
	_cord.visible = true


	var y: = d / l
	var x: = y.cross(Vector3.UP)
	if x.length_squared() < 0.0001:
		x = Vector3.RIGHT
	x = x.normalized()
	var z: = x.cross(y).normalized()
	_cord.global_transform = Transform3D(Basis(x, y * l, z), a + d * 0.5)
