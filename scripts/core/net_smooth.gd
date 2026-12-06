class_name NetSmooth
extends RefCounted
































const MIN_DELAY_US: = 110000
const MAX_DELAY_US: = 600000

const MARGIN_US: = 90000

const FORGET_US_PER_S: = 20000.0

const DOWN_PER_S: = 30000.0
const EXTRAP_MAX_S: = 0.25
const TAU_S: = 0.15

const GLIDE_MPS: = 4.0
const SNAP_M: = 3.0
const JUMP_M: = 0.5

static var on: bool = not UserArgs.args.has("--oldnetdraw")







const PLACED: int = (1 << NetSoldier.B.MOUNT) | (1 << NetSoldier.B.BLAST) | (1 << NetSoldier.B.FALL)\
| (1 << NetSoldier.B.RESCUE) | (1 << NetSoldier.B.TRAVERSE) | (1 << NetSoldier.B.MELEE)\
| (1 << NetSoldier.B.RIDE) | (1 << NetSoldier.B.ROPE) | (1 << NetSoldier.B.GUN)\
| (1 << NetSoldier.B.KTAKE) | (1 << NetSoldier.B.ATGM)

var delay_us: int = MIN_DELAY_US
var _late_hi: = 0.0
var _off: = {}
var _prev: = {}

var jumps: = 0


var jumps_seen: = 0
var corrections: = 0
var snaps: = 0
var dry_ticks: = 0
var worst_late_ms: = 0


var settled: = false










static var stall_off: bool = not UserArgs.args.has("--oldnetstall")
static var _mark_us: = 0
static var _gap_us: = 0
const FRAME_US: = 17000


static func mark_frame() -> void :
	var now: = Time.get_ticks_usec()
	_gap_us = now - _mark_us if _mark_us > 0 else 0
	_mark_us = now




func on_snapshot(t_us: int, now_us: int) -> void :
	var late: = float(now_us - t_us)
	if stall_off and _gap_us > FRAME_US:
		late = maxf(0.0, late - float(_gap_us - FRAME_US))
	if late > _late_hi:
		_late_hi = late
	worst_late_ms = maxi(worst_late_ms, int(late / 1000.0))



func tick(dt: float) -> int:
	_late_hi = maxf(0.0, _late_hi - FORGET_US_PER_S * dt)
	var target: = clampi(int(_late_hi) + MARGIN_US, MIN_DELAY_US, MAX_DELAY_US)
	if target > delay_us:
		delay_us = mini(target, delay_us + int(dt * 0.5 * 1000000.0))
	elif target < delay_us:
		delay_us = maxi(target, delay_us - int(DOWN_PER_S * dt))
	return delay_us




func extrapolate(a: Dictionary, rt_us: int, t_us: int) -> Vector3:
	var ahead: = clampf(float(rt_us - t_us) * 1e-06, 0.0, EXTRAP_MAX_S)
	dry_ticks += 1
	var pos: Vector3 = a[&"pos"]
	var vel: Vector3 = a.get(&"vel", Vector3.ZERO)
	return pos + Vector3(vel.x, 0.0, vel.z) * ahead



func place(id: int, target: Vector3, dt: float) -> Vector3:
	var off: Vector3 = _off.get(id, Vector3.ZERO)
	var moved: = true
	if _prev.has(id):
		var prev: Vector3 = _prev[id]
		var step: = target - prev
		moved = step != Vector3.ZERO





		var allowed: = dt * 10.0 + 0.05 * (dt * 60.0)
		if step.length() > SNAP_M:

			off = Vector3.ZERO
			snaps += 1
		elif step.length() > allowed:

			off += prev - target + step.limit_length(allowed)
			corrections += 1
	_prev[id] = target



	var tau: = maxf(TAU_S, off.length() / GLIDE_MPS)
	off *= exp( - dt / tau)
	if off.length() < 0.002:
		off = Vector3.ZERO
	_off[id] = off
	settled = not moved and off == Vector3.ZERO
	var drawn: = target + off
	return drawn




func note_drawn(id: int, drawn: Vector3, dt: float) -> bool:
	var key: = - id - 1
	var jumped: = false
	if _prev.has(key):
		var moved: float = (drawn - (_prev[key] as Vector3)).length()


		if moved > JUMP_M * maxf(dt * 60.0, 1.0) and moved > dt * 12.0:
			jumps += 1
			jumped = true
			if jumps <= 6:
				print("[smooth] jump %d: puppet %d moved %.2f m in a tick (offset %.2f m)" % [jumps, id, moved, 
					(_off.get(id, Vector3.ZERO) as Vector3).length()])
	_prev[key] = drawn
	return jumped


func forget(id: int) -> void :
	_off.erase(id)
	_prev.erase(id)
	_prev.erase( - id - 1)


func stats_line() -> String:
	return "draw: delay %d ms (worst late %d ms), %d dry ticks, %d corrections blended, %d snaps, %d jumps seen" % [
		delay_us / 1000, worst_late_ms, dry_ticks, corrections, snaps, jumps]
