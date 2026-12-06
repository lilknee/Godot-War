class_name ResearchVisual
extends KitVisual






















const MODEL = preload("res://Assets/Buildings/Research/research_hangar.glb")
const LAYOUT_PATH: = "res://Assets/Buildings/Research/research_hangar_layout.json"

const SLEW: = Vector2(2.4, 1.6)

const HOLD: = Vector2(9.0, 24.0)
const RADAR_RATE: = 2.6
const VENT_RATE: = [2.2, 0.8]

var _az: = 0.0
var _el: = 0.0
var _az_to: = 0.0
var _el_to: = 0.0
var _hold: = 0.0
var _drift: = Vector2.ZERO
var _radar: = 0.0
var _radar_rate: = 0.0
var _vent: = 0.0
var _vent_rate: = 0.8
var _beacon: = 0.0
var _steam: Array[GPUParticles3D] = []
var _yaw_at: = Vector3.ZERO
var _el_at: = Vector3.ZERO
var _rest_el: = 35.0
var _az_range: = Vector2(-25.0, 70.0)
var _el_range: = Vector2(18.0, 85.0)


static func layout() -> Dictionary:
	return KitVisual.layout_of(LAYOUT_PATH)


func _init(fac: Node3D) -> void :
	super (fac, MODEL, LAYOUT_PATH)

	material.set_shader_parameter("beacon_color", Color(1.0, 0.13, 0.07))
	var dish: Dictionary = lay.get("dish", {})
	var a: Array = dish.get("axis", [4.3, 3.18, -0.6])
	var e: Array = dish.get("el_axis", [4.3, 4.9, -0.6])
	_yaw_at = Vector3(float(a[0]), 0.0, float(a[2]))
	_el_at = Vector3(float(e[0]), float(e[1]), float(e[2]))
	_rest_el = float(dish.get("rest_el", 35.0))
	var ar: Array = dish.get("az_range", [-25.0, 70.0])
	var er: Array = dish.get("el_range", [18.0, 85.0])
	_az_range = Vector2(float(ar[0]), float(ar[1]))
	_el_range = Vector2(float(er[0]), float(er[1]))
	raise_flag(fac)
	var tops: Array[Vector3] = []
	for s: Array in lay.get("smoke", []):
		tops.append(Vector3(float(s[0]), float(s[1]), float(s[2])))
	if not tops.is_empty():
		fac._build_chimney_smoke(tops)
	if style == 2:
		for s: Array in lay.get("steam", []):
			_steam.append(KitVisual.steam_plume(fac, Vector3(float(s[0]), float(s[1]), float(s[2]))))
	make_construction(fac)

	_az = _rng.randf_range(-10.0, 30.0)
	_el = _rng.randf_range(-8.0, 12.0)
	_az_to = _az
	_el_to = _el
	_hold = _rng.randf_range(HOLD.x, HOLD.y)
	material.set_shader_parameter("beacon_on", 1.0)
	_pose_dish()
	push_parts()
	set_build_progress(1.0)




func _pose_dish() -> void :
	var yb: = Basis(Vector3.UP, deg_to_rad(_az))
	var yaw: = Transform3D(yb, _yaw_at - yb * _yaw_at)
	var tb: = Basis(Vector3.RIGHT, - deg_to_rad(_el))
	var tilt: = Transform3D(tb, _el_at - tb * _el_at)
	set_part(1, yaw)
	set_part(2, yaw * tilt)




func pointing() -> Vector2:
	return Vector2(_az, _rest_el + _el)


func process(delta: float, running: bool) -> void :
	if _last_progress < 1.0:
		return
	if running:
		if absf(_az - _az_to) < 0.01 and absf(_el - _el_to) < 0.01:
			_hold -= delta

			_drift = _drift.lerp(Vector2(_rng.randf_range( - 0.05, 0.05), _rng.randf_range( - 0.03, 0.03)), delta)
			_az_to += _drift.x * delta
			_el_to += _drift.y * delta
			if _hold <= 0.0:
				_az_to = _rng.randf_range(_az_range.x, _az_range.y)
				_el_to = _rng.randf_range(_el_range.x, 60.0) - _rest_el
				_hold = _rng.randf_range(HOLD.x, HOLD.y)
	else:

		_az_to = 0.0
		_el_to = _el_range.y - _rest_el
	_az = move_toward(_az, _az_to, SLEW.x * delta)
	_el = move_toward(_el, _el_to, SLEW.y * delta)
	_pose_dish()
	_radar_rate = move_toward(_radar_rate, RADAR_RATE if running else 0.0, delta * 0.8)
	_radar = wrapf(_radar + _radar_rate * delta, 0.0, TAU)
	_vent_rate = move_toward(_vent_rate, VENT_RATE[0] if running else VENT_RATE[1], delta * 0.6)
	_vent = wrapf(_vent + _vent_rate * delta, 0.0, TAU)
	_beacon = wrapf(_beacon + 4.0 * delta, 0.0, TAU)
	for gi in parts_of("radar"):
		spin_part(gi, _radar)
	for gi in parts_of("vent"):
		spin_part(gi, _vent * (1.0 + 0.17 * float(gi - 9)) + float(gi) * 1.3)
	for gi in parts_of("beacon"):
		spin_part(gi, _beacon)
	push_parts()
	for s in _steam:
		if is_instance_valid(s) and s.emitting != running:
			s.emitting = running
