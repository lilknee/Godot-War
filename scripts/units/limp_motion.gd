class_name LimpMotion
extends RefCounted


























































static var warp_on: = not UserArgs.args.has("--nolimpwarp")


const HOLD: = Vector2(14.0, 22.0)

const EASE: = Vector2(9.0, 14.0)



const ONSET: = 0.7



const TOP: = 1.25


const CAP_FULL: = 0.55
const CAP_FREE: = 0.08



const HURRY: = 0.26



const SURGE: = 0.2


const GAIT_TOP: = Vector2(2.0, 2.8)

const DIP: = 0.04
const LEAN: = deg_to_rad(7.5)
const HEAD_LEVEL: = 0.55
const BOW: = deg_to_rad(6.0)
const STIFF: = 0.55
const SWING_OUT: = 0.045
const HIKE: = deg_to_rad(4.5)
const STAND_SHIFT: = 0.05
const STAND_TILT: = deg_to_rad(4.0)
const STAND_HEEL: = 0.045
const STAND_FORE: = 0.05




const ENVELOPE: = 0.45


const STANCE_TAU: = 0.05





static func weight(t: float, hold: float, ease: float) -> float:
	var on: = clampf(t / ONSET, 0.0, 1.0)
	on = on * on * (3.0 - 2.0 * on)
	if hold == INF or t <= hold:
		return on
	if ease <= 0.0:
		return 0.0
	var u: = clampf((t - hold) / ease, 0.0, 1.0)
	return on * (1.0 - u * u * (3.0 - 2.0 * u))




static func deal(who: String, downs: int) -> Vector2:
	var h: = absi(hash("%s#limp%d" % [who, downs]))
	var a: = float(h % 1000) / 999.0
	var b: = float((h >> 10) % 1000) / 999.0
	return Vector2(lerpf(HOLD.x, HOLD.y, a), lerpf(EASE.x, EASE.y, b))




static func leg_of(who: String, bad_leg: int) -> int:
	if bad_leg >= 0:
		return bad_leg
	var l: = Soldier.crawl_leg_of(who)
	if l >= 0:
		return l
	return absi(hash(who + "#limpleg")) % 2



static func cap(w: float) -> float:
	if w < CAP_FREE:
		return INF
	var k: = clampf((w - CAP_FREE) / (CAP_FULL - CAP_FREE), 0.0, 1.0)
	k = k * k * (3.0 - 2.0 * k)
	return lerpf(Soldier.RUN_SPEED, TOP, k)




static func gait_share(speed: float) -> float:
	var on: = clampf((speed - 0.2) / 0.4, 0.0, 1.0)
	var off: = clampf((speed - GAIT_TOP.x) / (GAIT_TOP.y - GAIT_TOP.x), 0.0, 1.0)
	return on * (1.0 - off)





static func warp(stance: float, share: float) -> float:
	if not warp_on:
		return 1.0
	var a: = HURRY * clampf(share, 0.0, 1.0)
	return (1.0 + a * clampf(stance, -1.0, 1.0)) / (1.0 - a * a)



static func surge(stance: float, share: float) -> float:
	if not warp_on:
		return 1.0
	return 1.0 + SURGE * clampf(share, 0.0, 1.0) * clampf(stance, -1.0, 1.0)
