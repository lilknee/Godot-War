class_name FactoryVisual
extends KitVisual




























const MODEL = preload("res://Assets/Buildings/Factory/factory_hangar.glb")
const LAYOUT_PATH: = "res://Assets/Buildings/Factory/factory_hangar_layout.json"
const BEACON_RATE: = 7.5
const VENT_RATE: = [2.6, 0.9]

const CRANE_SPEED: = Vector3(0.55, 0.7, 0.45)

var _arc: GPUParticles3D
var _arc_light: OmniLight3D
var _steam: Array[GPUParticles3D] = []
var _beacon: = 0.0
var _beacon_on: = 0.0
var _vent: = 0.0
var _vent_rate: = 0.9
var _door_was: = 0.0
var _weld_t: = 0.0
var _weld_on: = false
var _weld: = 0.0
var _crane: = Vector3.ZERO
var _crane_to: = Vector3.ZERO
var _crane_wait: = 0.0
var _crane_step: = 0
var _interior: = 0.15


static func layout() -> Dictionary:
	return KitVisual.layout_of(LAYOUT_PATH)


func _init(fac: Node3D) -> void :
	super (fac, MODEL, LAYOUT_PATH)



	var door: = Node3D.new()
	door.name = "Door"
	fac._band_node("mid").add_child(door)
	fac._door = door
	_track(door, "Door")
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
	_make_arc(fac)
	_crane_step = _rng.randi_range(0, 3)
	set_build_progress(1.0)





func process(delta: float, running: bool) -> void :
	if _last_progress < 1.0:
		return
	var door_t: float = f._door_t
	var producing: bool = running and bool(f._clock_on)
	_leaves(door_t)

	var moving: bool = absf(door_t - _door_was) > 0.0001 or (door_t > 0.02 and door_t < 0.98)
	var departing: bool = not f._departures.is_empty()
	_beacon_on = move_toward(_beacon_on, 1.0 if (moving or departing) else 0.0, delta * 2.5)
	if _beacon_on > 0.0:
		_beacon = wrapf(_beacon + BEACON_RATE * delta, 0.0, TAU)
	if absf(door_t - _door_was) > 0.0001 and _door_was <= 0.0001:
		_door_starts()
	_door_was = door_t

	_vent_rate = move_toward(_vent_rate, VENT_RATE[0] if running else VENT_RATE[1], delta * 0.6)
	_vent = wrapf(_vent + _vent_rate * delta, 0.0, TAU)
	for gi in parts_of("beacon"):
		spin_part(gi, _beacon + (PI if gi % 2 == 1 else 0.0))
	for gi in parts_of("vent"):
		spin_part(gi, _vent * (1.0 + 0.13 * float(gi - 8)) + float(gi) * 1.7)
	_work_crane(delta, producing)
	_work_arc(delta, producing, door_t)

	_interior = lerpf(0.12, 0.42, door_t)
	push_parts()
	material.set_shader_parameter("beacon_on", _beacon_on)
	material.set_shader_parameter("weld", _weld)
	material.set_shader_parameter("interior", _interior)
	for s in _steam:
		if is_instance_valid(s) and s.emitting != running:
			s.emitting = running




func _leaves(t: float) -> void :
	var travel: Array = lay.get("door", {}).get("travel", [4.05, 2.1])
	var e: = t * t * (3.0 - 2.0 * t)
	var inner: = float(travel[0]) * e
	var outer: = maxf(0.0, inner - (float(travel[0]) - float(travel[1])))

	var rattle: = sin(t * 70.0) * 0.012 * (1.0 - absf(2.0 * t - 1.0)) if t > 0.0 and t < 1.0 else 0.0
	move_part(1, Vector3( - outer + rattle, 0.0, 0.0))
	move_part(2, Vector3( - inner - rattle, 0.0, 0.0))
	move_part(3, Vector3(inner + rattle, 0.0, 0.0))
	move_part(4, Vector3(outer - rattle, 0.0, 0.0))



func leaf_offset(gid: int) -> float:
	return _t[gid].x




func _door_starts() -> void :
	var g = f.game
	if g == null or not g.has_method(&"spawn_dust"):
		return
	var head: = float(lay.get("door", {}).get("top", 5.74)) + 0.8
	var front: = float(lay.get("front", 8.1))
	var tint: Color = g.ground_dust_tint() if g.has_method(&"ground_dust_tint")\
	else Color(0.66, 0.58, 0.46, 0.0)
	if style == 2:
		for sx in [-1.0, 0.0, 1.0]:
			g.spawn_dust(f.to_global(Vector3(2.6 * sx, head, front)), Vector3.DOWN, 2, 1.1, 2.4, tint)
	else:
		for sx in [-1.0, 1.0]:
			g.spawn_dust(f.to_global(Vector3(3.6 * sx, 0.4, front - 0.2)), Vector3.UP, 2, 0.9, 2.0, tint)





func _work_crane(delta: float, producing: bool) -> void :
	var c: Dictionary = lay.get("crane", {})
	var bz: = float(c.get("bridge_z", 1.6))
	var tx: = float(c.get("trolley_x", 3.6))
	if not producing:
		_crane_to = Vector3.ZERO
	elif _crane.is_equal_approx(_crane_to):
		_crane_wait -= delta
		if _crane_wait <= 0.0:
			_crane_step = (_crane_step + 1) % 4
			match _crane_step:
				0:
					_crane_to = Vector3(-3.0 - bz + _rng.randf_range( - 0.2, 0.2), 4.0 - tx, 0.0)
					_crane_wait = _rng.randf_range(0.8, 1.6)
				1:
					_crane_to.z = -1.05
					_crane_wait = _rng.randf_range(2.5, 4.5)
				2:
					_crane_to = Vector3(2.4 - bz + _rng.randf_range( - 0.2, 0.2), 3.85 - tx, 0.0)
					_crane_wait = _rng.randf_range(0.8, 1.6)
				_:
					_crane_to.z = -1.15
					_crane_wait = _rng.randf_range(2.0, 4.0)

	var up_first: = _crane.z < -0.05 and not is_equal_approx(_crane.x, _crane_to.x)
	_crane.z = move_toward(_crane.z, 0.0 if up_first else _crane_to.z, CRANE_SPEED.z * delta)
	if not up_first:
		_crane.x = move_toward(_crane.x, _crane_to.x, CRANE_SPEED.x * delta)
		_crane.y = move_toward(_crane.y, _crane_to.y, CRANE_SPEED.y * delta)
	move_part(5, Vector3(0.0, 0.0, _crane.x))
	move_part(6, Vector3(_crane.y, 0.0, _crane.x))
	move_part(7, Vector3(_crane.y, _crane.z, _crane.x))




func _work_arc(delta: float, producing: bool, door_t: float) -> void :
	_weld_t -= delta
	if not producing:
		_weld_on = false
	elif _weld_t <= 0.0:
		_weld_on = not _weld_on
		_weld_t = _rng.randf_range(0.6, 2.6) if _weld_on else _rng.randf_range(1.0, 3.5)
	if _weld_on:
		var flick: = 0.55 + 0.45 * sin(SimClock.ms() * 0.047 + _rng.randf() * 2.0)
		_weld = 0.0 if _rng.randf() < 0.08 else clampf(flick, 0.0, 1.0)
	else:
		_weld = move_toward(_weld, 0.0, delta * 8.0)
	if is_instance_valid(_arc) and _arc.emitting != _weld_on:
		_arc.emitting = _weld_on
	if is_instance_valid(_arc_light):
		_arc_light.visible = _weld > 0.01 and door_t > 0.1
		_arc_light.light_energy = _weld * 2.2


func _make_arc(fac: Node3D) -> void :
	var w: Array = lay.get("weld", [-2.49, 1.64, 0.8])
	var at: = Vector3(float(w[0]), float(w[1]), float(w[2]))
	_arc = KitVisual.spark_emitter("ArcSparks", 18, Vector3(1.0, 0.6, 0.0))
	_arc.position = at + Vector3(0.06, 0.0, 0.0)
	fac._band_node("mid").add_child(_arc)
	_arc.emitting = false
	_arc_light = OmniLight3D.new()
	_arc_light.name = "ArcLight"
	_arc_light.light_color = Color(0.62, 0.78, 1.0)
	_arc_light.omni_range = 6.5
	_arc_light.shadow_enabled = false
	_arc_light.position = at + Vector3(0.5, 0.2, 0.0)
	_arc_light.visible = false
	fac._band_node("mid").add_child(_arc_light)
