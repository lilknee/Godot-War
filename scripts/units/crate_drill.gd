class_name CrateDrill
extends RefCounted











































enum Act{NONE, UNLOAD, DRAW}


const REACH: = 0.5
const PULL: = 1.1
const TURN: = 1.6
const LAND: = 2.3

const LID: = 0.3
const MAG: = 0.45
const MAGS: = 3
const SETTLE: = 0.15

const KNEEL_DOWN: = 0.45


const SLIDE: = 0.35



const BOX_OUT: = 0.62
const BOX_SIDE: = 0.1

static var enabled: = not UserArgs.args.has("--nocratedrill")



static func draw_start() -> float:
	return LAND - KNEEL_DOWN



static func end_t() -> float:
	return LAND + LID + MAG * float(MAGS) + SETTLE



static func seg(t: float, a: float, b: float) -> float:
	var u: = clampf((t - a) / maxf(b - a, 0.001), 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)




static func kneel(act: int, t: float) -> float:
	if act == Act.UNLOAD:
		return seg(t, TURN + 0.08, LAND)
	if act == Act.DRAW:
		return seg(t, draw_start(), LAND - 0.05)
	return 0.0




static func holding(act: int, t: float) -> bool:
	return act == Act.UNLOAD and t < LAND + 0.05




static func mag_at(t: float) -> Vector2:
	var m: = t - LAND - LID
	if m < 0.0 or m >= MAG * float(MAGS):
		return Vector2(-1.0, 0.0)
	var i: = floorf(m / MAG)
	return Vector2(i, (m - i * MAG) / MAG)




static func facing(act: int, t: float, me: Vector3, lip: Vector3, box: Vector3) -> Vector3:
	var at: = box
	if act == Act.UNLOAD and t < PULL + 0.12 and lip != Vector3.INF:
		at = lip
	var d: = Vector3(at.x - me.x, 0.0, at.z - me.z)
	return d.normalized() if d.length_squared() > 0.0004 else Vector3.ZERO







static func box_spot(stand: Vector3, lip: Vector3) -> Vector3:
	var into: = Vector3(lip.x - stand.x, 0.0, lip.z - stand.z)
	into = into.normalized() if into.length_squared() > 0.0004 else Vector3.FORWARD

	var turned: = into.rotated(Vector3.UP, PI * 0.5)
	var right: = turned.rotated(Vector3.UP, - PI * 0.5)
	return stand + turned * BOX_OUT + right * BOX_SIDE
