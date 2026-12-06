class_name LocoEase
extends RefCounted













static var on: bool = not UserArgs.args.has("--nolocoease")

const ACCEL: = 14.0

const FRAME: = 1.0 / 30.0



static func ease(s: Soldier, loco: Vector2, delta: float) -> Vector2:
	if not on:
		return loco
	var was: Vector2 = s._loco_eased
	if was == Vector2.INF:
		s._loco_eased = loco
		return loco

	if delta <= 0.0:
		return was
	var want: float = loco.length()
	var had: float = was.length()


	var step: float = ACCEL * minf(delta, FRAME)
	if absf(want - had) <= step:
		s._loco_eased = loco
		return loco
	var m: float = move_toward(had, want, step)
	var dir: Vector2 = Vector2.ZERO
	if want > 0.0001:
		dir = loco / want
	elif had > 0.0001:
		dir = was / had
	var out: Vector2 = dir * m
	s._loco_eased = out
	return out
