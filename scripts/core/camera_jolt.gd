class_name CameraJolt
extends RefCounted























const K: = 420.0
const C: = 14.0
const STEP: = 1.0 / 60.0




const XX: = 1.0 - K * STEP * STEP
const XV: = STEP * (1.0 - C * STEP)
const VX: = - K * STEP
const VV: = 1.0 - C * STEP
const RHO: = sqrt(XX * VV - XV * VX)
const COS_TH: = (XX + VV) / (2.0 * RHO)
const TH: = acos(COS_TH)
const SIN_TH: = sin(TH)



const MAX_M: = 8.0



var pos: = Vector2.ZERO
var vel: = Vector2.ZERO
var on: = false





func kick(power: float, dist: float) -> void :
	var amp: = power * 1.6 * clampf(1.0 - dist / 300.0, 0.0, 1.0)
	if amp <= 0.01 or not is_finite(amp):
		return
	var a: = randf() * TAU
	vel += Vector2(cos(a), sin(a)) * amp * 28.0
	on = true



func tick(delta: float) -> Vector2:
	if not on:
		return Vector2.ZERO

	if pos.length_squared() < 1e-05 and vel.length_squared() < 1e-05:
		reset()
		return Vector2.ZERO
	_advance(delta)
	if not (pos.is_finite() and vel.is_finite()) or pos.length_squared() > MAX_M * MAX_M:
		reset()
		return Vector2.ZERO
	return pos



func reset() -> void :
	pos = Vector2.ZERO
	vel = Vector2.ZERO
	on = false





func _advance(delta: float) -> void :
	var s: = delta / STEP
	var g: = pow(RHO, s)
	var cs: = cos(s * TH)
	var q: = sin(s * TH) / SIN_TH
	var xx: = g * (cs + q * (XX / RHO - COS_TH))
	var xv: = g * q * XV / RHO
	var vx: = g * q * VX / RHO
	var vv: = g * (cs + q * (VV / RHO - COS_TH))
	var p: = pos
	pos = p * xx + vel * xv
	vel = p * vx + vel * vv
