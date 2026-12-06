class_name GunFit
extends RefCounted
























































static var on: bool = not UserArgs.args.has("--nogunfit")


static var log_on: bool = UserArgs.args.has("--gunfitlog")
static var _said: = 0



const TUCK_POS: = Vector3(0.03, -0.17, 0.12)
const TUCK_BASIS: = Basis(Vector3(0.0, 1.0, 0.0), 0.349) * Basis(Vector3(1.0, 0.0, 0.0), -1.082)
const TUCK_POS_GUN: = Vector3(0.06, -0.31, 0.1)
const TUCK_BASIS_GUN: = Basis(Vector3(0.0, 1.0, 0.0), 0.262) * Basis(Vector3(1.0, 0.0, 0.0), -1.257)


const TUCK_ON: = 0.03
const TUCK_OFF: = 0.2

const SLOW: = 0.9
const FAST: = 2.2

const TUCK_TIME: = 0.34
const GAP: = 0.25



const LET_GO_AFTER: = 0.5


const READY_POS: = Vector3(0.06, -0.15, 0.2)
const READY_BASIS: = Basis(Vector3(0.0, 1.0, 0.0), 0.17) * Basis(Vector3(1.0, 0.0, 0.0), -0.21)
const READY_POS_GUN: = Vector3(0.08, -0.24, 0.18)
const READY_BASIS_GUN: = Basis(Vector3(0.0, 1.0, 0.0), 0.14) * Basis(Vector3(1.0, 0.0, 0.0), -0.16)


const TALL_LO: = 0.22
const TALL_HI: = 0.02



const BOB: = 0.06
const STANCE_RATE: = 0.3



const UP_FAST: = 0.14



const SCAN_EVERY: = 0.1




const STAND: = 0.5
const SLOW_UP: = 0.5
const WALK_AWAY: = 1.0





const FREE: = 0.015
const DEEP: = 0.11

const GATE_AIM: = 0.16
const GATE_UP: = 0.24

const GATE_SNAP: = 0.1


const SHOOT_HOLD: = 2.5


const RISE_BY: = 0.5
const REACH_FROM: = 0.2
const HOP: = 0.035


const OVER: = 0.22


const SETTLED: = 0.85


const EASE: = 0.14
const EASE_TURN: = 2.1
const EASE_MOVE: = 0.6
const SAMPLES: = 5

const DEPTH_SAMPLES: = 8


var tuck_w: = 0.0
var _tuck_want: = false
var _tuck_lin: = 0.0
var _tuck_t: = -1.0
var _tuck_free: = 0.0

var up_w: = 1.0
var _up_want: = 1.0
var _up_lin: = 1.0

var chest_y: = INF
var _crouch_was: = 0.0
var _walked: = 0.0
var _scan_t: = -1.0






func tuck(p: SoldierPose, skel: Skeleton3D, chest: Vector3, o: Vector3, b: Basis, lo: Vector3, lb: Basis, 
		down: float) -> float:
	var dt: float = p._t - _tuck_t
	_tuck_t = p._t
	var on_feet: bool = p.crouch < STAND
	var slow: float = SLOW_UP if on_feet else SLOW

	var cy_now: float = (skel.global_transform * chest).y
	var steady: bool = dt > 0.0 and dt <= GAP and absf(p.crouch - _crouch_was) <= STANCE_RATE * dt
	var going_down: bool = dt > 0.0 and dt <= GAP and p.crouch - _crouch_was > STANCE_RATE * dt
	_crouch_was = p.crouch
	if chest_y == INF or not steady:
		chest_y = cy_now
	elif absf(cy_now - chest_y) > BOB:
		chest_y = cy_now - signf(cy_now - chest_y) * BOB
	if _tuck_want:
		if on_feet and down > 0.5 and p.planar_speed > SLOW_UP:
			_walked += p.planar_speed * clampf(dt, 0.0, GAP)
		elif p.planar_speed <= SLOW_UP:
			_walked = 0.0
		if p.planar_speed > FAST or _walked > WALK_AWAY:
			_tuck_want = false
			_walked = 0.0
		elif down > 0.5 and not _touches(p, skel, o, b, TUCK_OFF) and not _touches(p, skel, lo, lb, TUCK_OFF):

			_tuck_free += clampf(dt, 0.0, GAP)
			if _tuck_free >= LET_GO_AFTER:
				_tuck_want = false
		else:
			_tuck_free = 0.0
		if log_on and not _tuck_want:
			_say(p, false)
	elif p.planar_speed < slow and (_touches(p, skel, o, b, TUCK_ON) or _touches(p, skel, lo, lb, TUCK_ON)):
		_tuck_want = true
		_tuck_free = 0.0
		_walked = 0.0
		if log_on:
			_say(p, true)
	if _tuck_want:




		if going_down:


			_up_want = 1.0
		elif not steady or p._t - _scan_t >= SCAN_EVERY or p._t < _scan_t:
			_scan_t = p._t
			var gt: Transform3D = skel.global_transform
			var cy: float = chest_y
			var seen: = Vector2(0.0, - INF)
			seen = _stands(p, skel, gt, o, b, cy, seen, true)
			seen = _stands(p, skel, gt, lo, lb, cy, seen, true)
			seen = _stands(p, skel, gt, chest + ready_pos(p), ready_basis(p), cy, seen, false)
			if seen.x > 0.5:
				_up_want = 1.0
			elif seen.y > - INF:
				_up_want = smoothstep(cy - TALL_LO, cy - TALL_HI, seen.y)
	var to: float = 1.0 if _tuck_want else 0.0
	if dt < 0.0 or dt > GAP:
		_tuck_lin = to
		_up_lin = _up_want
	else:
		_tuck_lin = move_toward(_tuck_lin, to, dt / TUCK_TIME)
		_up_lin = move_toward(_up_lin, _up_want, dt / (TUCK_TIME if steady else UP_FAST))
	tuck_w = _tuck_lin * _tuck_lin * (3.0 - 2.0 * _tuck_lin)
	up_w = _up_lin * _up_lin * (3.0 - 2.0 * _up_lin)
	return tuck_w






static func _stands(p: SoldierPose, skel: Skeleton3D, gt: Transform3D, o: Vector3, b: Basis, cy: float, 
		seen: Vector2, reach: bool) -> Vector2:
	var sc: float = gt.basis.get_scale().y
	var from_w: Vector3 = gt * (o + b * p.grip_l)
	var to_w: Vector3 = gt * (o + b * p.muzzle_local)
	var near: float = TUCK_ON * sc
	var far: float = (TUCK_OFF if reach else TUCK_ON) * sc
	for box in p.mass_boxes:
		var a: AABB = box
		var top: float = a.position.y + a.size.y
		var g: AABB = a.grow(near if top > cy - TALL_HI else far)
		if not (g.intersects_segment(from_w, to_w) or g.has_point(from_w)):
			continue
		if top > cy - TALL_HI:
			seen.x = 1.0
		else:
			seen.y = maxf(seen.y, top)

	if p.mass_w > 0.5 and p.mass_lip.x < INF and p.mass_crown.x < INF:
		var top_b: float = maxf(p.mass_lip.y, p.mass_crown.y)
		var tall: bool = top_b > cy - TALL_HI
		if _in_bank(p, gt.affine_inverse(), o, b, TUCK_ON if tall or not reach else TUCK_OFF):
			if tall:
				seen.x = 1.0
			else:
				seen.y = maxf(seen.y, top_b)
	return seen




func gate(p: SoldierPose, depth_m: float, was: float, dt: float) -> float:
	var want: float = smoothstep(FREE, DEEP, depth_m)
	if float(SimClock.ms() - p._shots[0]) * 0.001 < SHOOT_HOLD:
		want = 0.0
	if p.aim_blend < GATE_SNAP:
		return want
	return move_toward(was, want, dt / (GATE_AIM if want < was else GATE_UP))






static func depth(p: SoldierPose, gt: Transform3D, o: Vector3, b: Basis) -> float:
	if p.mass_boxes.is_empty():
		return 0.0
	var worst: = 0.0
	for i: int in DEPTH_SAMPLES + 1:
		var q: Vector3 = gt * (o + b * p.grip_l.lerp(p.muzzle_local, float(i) / float(DEPTH_SAMPLES)))
		for box in p.mass_boxes:
			var a: AABB = box
			if not a.has_point(q):
				continue
			var e: Vector3 = a.position + a.size
			var side: float = minf(minf(q.x - a.position.x, e.x - q.x), minf(q.z - a.position.z, e.z - q.z))
			worst = maxf(worst, minf(e.y - q.y, side))
	return worst



static func _say(p: SoldierPose, taken: bool) -> void :
	_said += 1
	var who: Node = p
	while who != null and not (who is Soldier):
		who = who.get_parent()
	var s: Soldier = who as Soldier
	print("[gunfit] %s %s the upright hold (%s; change %d on this screen)" % [
		str(s.name) if s != null else "a man", "takes" if taken else "lets go of", 
		"a puppet of the host's" if s != null and s.net_puppet else "simulated here", _said])



static func tuck_pos(p: SoldierPose) -> Vector3:
	return TUCK_POS_GUN if p.bipod_weapon else TUCK_POS


static func tuck_basis(p: SoldierPose) -> Basis:
	return TUCK_BASIS_GUN if p.bipod_weapon else TUCK_BASIS



static func ready_pos(p: SoldierPose) -> Vector3:
	return READY_POS_GUN if p.bipod_weapon else READY_POS


static func ready_basis(p: SoldierPose) -> Basis:
	return READY_BASIS_GUN if p.bipod_weapon else READY_BASIS







static func up_and_over(from: Vector3, to: Vector3, m_rise: float, m_reach: float) -> Vector3:
	var kr: float = clampf(m_rise / RISE_BY, 0.0, 1.0)
	var rise: float = 1.0 - (1.0 - kr) * (1.0 - kr)
	var kf: float = clampf((m_reach - REACH_FROM) / (1.0 - REACH_FROM), 0.0, 1.0)
	var reach: float = kf * kf
	var over: float = 4.0 * clampf(m_rise, 0.0, 1.0) * (1.0 - clampf(m_rise, 0.0, 1.0))
	return Vector3(lerpf(from.x, to.x, reach), lerpf(from.y, to.y, rise) + HOP * over * over, lerpf(from.z, to.z, reach))




static func _touches(p: SoldierPose, skel: Skeleton3D, o: Vector3, b: Basis, margin: float) -> bool:
	if not p.mass_boxes.is_empty() and p._carry_hits(skel.global_transform, o, b, margin) > 0:
		return true
	if p.mass_w > 0.5 and p.mass_lip.x < INF and p.mass_crown.x < INF:
		return _in_bank(p, skel.global_transform.affine_inverse(), o, b, margin)
	return false




static func _in_bank(p: SoldierPose, inv: Transform3D, o: Vector3, b: Basis, margin: float) -> bool:
	var lip: Vector3 = inv * p.mass_lip
	var crown: Vector3 = inv * p.mass_crown
	var out: Vector3 = inv.basis * p.mass_out
	out.y = 0.0
	if out.length_squared() < 0.0004:
		return false
	out = out.normalized()
	var to_crown: Vector3 = crown - lip
	var crown_u: float = - Vector3(to_crown.x, 0.0, to_crown.z).dot(out)
	var rise: float = crown.y - lip.y
	var edge: = Vector3.ZERO
	var lat: = Vector3.ZERO
	if p.mass_edge.x < INF:
		edge = inv * p.mass_edge
		lat = Vector3(edge.x - lip.x, 0.0, edge.z - lip.z)
		lat -= out * lat.dot(out)
		if lat.length_squared() > 0.0025:
			lat = lat.normalized()
		else:
			lat = Vector3.ZERO
	for i: int in SAMPLES + 1:
		var q: Vector3 = o + b * p.grip_l.lerp(p.muzzle_local, float(i) / float(SAMPLES))
		var rel: Vector3 = q - lip
		var u: float = - Vector3(rel.x, 0.0, rel.z).dot(out)
		if u <= - margin or u >= p.mass_depth:
			continue
		var up: float = 1.0
		if crown_u > 0.01:
			up = clampf(u / crown_u, 0.0, 1.0)
		if q.y >= lip.y + margin + rise * up:
			continue
		if lat != Vector3.ZERO and (q - edge).dot(lat) >= margin:
			continue
		return true
	return false
