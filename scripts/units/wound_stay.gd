class_name WoundStay
extends RefCounted











































static var enabled: = not UserArgs.args.has("--nowoundstay")
static var log_on: = UserArgs.args.has("--woundlog")
static var stats: = {"hurts": 0, "legs": 0, "lighter": 0}

const PELVIS: = 0
const BELLY: = 1
const CHEST: = 2
const NECK: = 3
const HEAD: = 4
const ARM: = 5
const LEG: = 6
const ZONE_NAME: Array[String] = ["pelvis", "belly", "chest", "neck", "head", "arm", "leg"]


const ROW_ZONE: Array[int] = [PELVIS, BELLY, CHEST, CHEST, NECK, HEAD, 
	ARM, ARM, ARM, ARM, LEG, LEG, LEG, LEG]
const ROW_SIDE: Array[int] = [-1, -1, -1, -1, -1, -1, 0, 0, 1, 1, 0, 0, 1, 1]


const ROW_PRESS: Array[bool] = [true, true, true, true, true, true, 
	false, false, true, true, true, false, true, false]

const KEEP: = 4


const PRESS_HOLD: = Vector2(1.0, 3.0)

const PRESS_IN: = 0.14
const PRESS_OUT: = 0.4


const STILL_SPEED: = 0.35
const STILL_AFTER: = 0.6


const FRESH: = 45.0

const PRESS_OFF: = 0.035

const PRESS_ELBOW: = Vector3(0.75, -0.55, 0.2)


const GUARD_AT: = Vector3(-0.05, -0.3, 0.27)
const GUARD_ELBOW: = Vector3(0.9, -0.6, -0.15)


const LIMP_HIT: = Vector2(0.65, 1.0)
const LIMP_DRESSED: = 0.32


const HUNCH: = deg_to_rad(15.0)
const HUNCH_HOLD: = 1.0
const HUNCH_EASE: = 2.5



class Hurt extends RefCounted:

	var n: = 0
	var row: = -1


	var local: = Vector3.ZERO
	var out: = Vector3.UP

	var t: = 0.0
	var hold: = 2.0


static func side_of(row: int) -> int:
	return ROW_SIDE[row] if row >= 0 and row < ROW_SIDE.size() else -1




static func hold_of(who: String, n: int) -> float:
	var h: = float(absi(hash("%s#press%d" % [who, n])) % 1009) / 1008.0
	return lerpf(PRESS_HOLD.x, PRESS_HOLD.y, h)




static func hurt(s: Soldier, aid, row: int, local: Vector3, out: Vector3, t: float) -> void :
	if not enabled or s == null or aid == null or row < 0 or row >= ROW_ZONE.size():
		return
	var h = aid.add_hurt(row, local, out, t)
	TickCrew.stat(stats, "hurts")
	if log_on:
		print("[wound] %s: a round in his %s%s, his hand on it %.1f s" % [s.name, 
			"" if ROW_SIDE[row] < 0 else ("left " if ROW_SIDE[row] == 0 else "right "), 
			ZONE_NAME[ROW_ZONE[row]], h.hold])
	if ROW_ZONE[row] == LEG and not s.dead:
		var left: = clampf(s.hp / Soldier.MAX_HP, 0.0, 1.0)
		s.hit_limp = maxf(s.hit_limp, lerpf(LIMP_HIT.x, LIMP_HIT.y, 1.0 - left))
		s.hit_limp_leg = ROW_SIDE[row]
		s.wound_hurt_gait()
		TickCrew.stat(stats, "legs")

		s.leg_hit_at_run(int(aid.hurt_count))
		if log_on:
			print("[wound] %s: limping on his %s leg at %.2f until it is dressed" % [s.name, 
				"left" if ROW_SIDE[row] == 0 else "right", s.hit_limp])




static func dressed(s: Soldier, aid) -> void :
	if not enabled or s == null or aid == null or s.hit_limp <= LIMP_DRESSED:
		return
	if aid.undressed_leg() >= 0:
		return
	s.hit_limp = LIMP_DRESSED
	TickCrew.stat(stats, "lighter")
	if log_on:
		print("[wound] %s: his leg dressed, the limp lighter (%.2f)" % [s.name, LIMP_DRESSED])




static func leg_of(s: Soldier) -> int:
	if not enabled or s == null or s.aid == null:
		return -1
	var hs: Array = s.aid.hurts
	for i in range(hs.size() - 1, -1, -1):
		var row: int = hs[i].row
		if ROW_ZONE[row] == LEG:
			return ROW_SIDE[row]
	return -1





static func push(s: Soldier, pose: SoldierPose, still_t: float) -> void :
	pose.press_want = 0.0
	pose.guard_want = 0.0
	pose.hunch_want = 0.0
	if not enabled or s.aid == null or s.dead or s.downed:
		return
	var aid = s.aid
	if aid.hurts.is_empty():
		return

	if aid.undressed_arm(0):
		pose.guard_want = 1.0
	var h = aid.hurts[aid.hurts.size() - 1]
	var age: = maxf(0.0, Blood.clock() - float(h.t))
	if ROW_ZONE[h.row] == LEG and age < HUNCH_HOLD + HUNCH_EASE:
		var u: = clampf((age - HUNCH_HOLD) / HUNCH_EASE, 0.0, 1.0)
		pose.hunch_want = 1.0 - u * u * (3.0 - 2.0 * u)
	if pose.guard_want > 0.0 or not ROW_PRESS[h.row]:
		return
	var want: = age < float(h.hold)
	if not want and still_t >= STILL_AFTER:
		if ROW_ZONE[h.row] == ARM or ROW_ZONE[h.row] == LEG:
			want = aid.undressed_row(h.row)
		else:
			want = age < FRESH
	if want:
		pose.press_want = 1.0
		pose.press_row = h.row
		pose.press_local = h.local
		pose.press_out = h.out
