class_name LightPool
extends Node3D



























const SLOTS: = 12





const CULL_RANGE: = 70.0



const DECAY: = 33.0

var _lights: Array[OmniLight3D] = []
var _claimed_at: = PackedFloat32Array()
var _next: = 0


var listener_at: = Vector3.ZERO


func setup() -> void :

	FxPin.pin(self)
	_claimed_at.resize(SLOTS)
	for i in SLOTS:
		var l: = OmniLight3D.new()
		l.light_energy = 0.0
		l.omni_range = 5.0





		l.shadow_enabled = false
		l.visible = false
		add_child(l)
		_lights.append(l)
		_claimed_at[i] = -1000000000.0



func flash(at: Vector3, col: Color, energy: float) -> void :
	if energy <= 0.0:
		return
	if listener_at.distance_squared_to(at) > CULL_RANGE * CULL_RANGE:
		return

	var now: = float(Time.get_ticks_msec()) * 0.001

	var pick: = -1
	for k in SLOTS:
		var i: = (_next + k) % SLOTS
		if not _lights[i].visible:
			pick = i
			break
	if pick < 0:
		var oldest: = 1000000000.0
		for i in SLOTS:
			if _claimed_at[i] < oldest:
				oldest = _claimed_at[i]
				pick = i
	_next = (pick + 1) % SLOTS

	var l: = _lights[pick]



	TunnelNet.relight(l, TunnelNet.fx_layer(at))
	l.global_position = at
	l.light_color = col
	l.light_energy = energy
	l.visible = true
	_claimed_at[pick] = now


func _process(delta: float) -> void :
	for l in _lights:
		if not l.visible:
			continue
		l.light_energy -= DECAY * delta
		if l.light_energy <= 0.0:
			l.light_energy = 0.0



			l.visible = false


func clear() -> void :
	for l in _lights:
		l.light_energy = 0.0
		l.visible = false
