class_name HitReact
extends RefCounted

















































const TAU_JOLT: = 0.055
const TAU_BUCKLE: = 0.17

const REST_X: = 0.004
const REST_V: = 0.03




const TAU_DRAW: = 0.035



const KICK_JOLT: = 2.718281828 / TAU_JOLT
const KICK_BUCKLE: = 2.718281828 / TAU_BUCKLE


const SATURATE: = 1.35


const RUN_FROM: = 0.9
const RUN_FULL: = 3.2




const WEAVE: = deg_to_rad(20.0)


const SLOW: = 0.45



const PITCH_PUSH: = deg_to_rad(15.0)
const HUNCH: = deg_to_rad(13.0)

const RUN_GAIN: = 0.75

const BANK: = deg_to_rad(12.0)

const TWIST: = deg_to_rad(18.0)

const HEAD_WHIP: = deg_to_rad(12.0)

const DROP_STAND: = 0.045
const DROP_RUN: = 0.12

const HIP_SHIFT: = 0.045

const MUZZLE_DIP: = deg_to_rad(9.0)



const DRAW_FLOOR: = 0.03
const DROP_FLOOR: = 0.01




static func power_of(damage: float, max_hp: float) -> float:
	return clampf(0.55 + damage / maxf(max_hp, 1.0) * 3.0, 0.55, 1.0)



static func run_share(speed: float) -> float:
	return smoothstep(RUN_FROM, RUN_FULL, speed)




static func step(x: float, v: float, tau: float, dt: float) -> Vector2:
	var w: = 1.0 / tau
	var e: = exp( - w * dt)
	var c: = v + w * x
	return Vector2((x + c * dt) * e, (v - w * c * dt) * e)




static func soft(x: float) -> float:
	var a: = absf(x)
	if a <= 1.0:
		return x
	return signf(x) * (1.0 + (SATURATE - 1.0) * tanh((a - 1.0) / (SATURATE - 1.0)))
