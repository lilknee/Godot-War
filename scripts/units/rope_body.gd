class_name RopeBody
extends RefCounted




















const ROPE_TAKE: = preload("res://scripts/units/rope_take.gd")

enum Act{NONE, THROW, TAKE, PULL, LET}


const FADE_IN: = 0.3
const FADE_OUT: = 0.34

const XFADE: = 0.24

const LET_WAIT: = 0.7

const THROW_RATE: = 1.08




const RATE_ONE: = 1.12
const RATE_EACH: = 0.07
const RATE_MAX: = 1.33


const LOCK_MAX: = 0.12
const LOCK_GAIN: = 0.9






static var flow_haul: = not UserArgs.args.has("--oldropehaul")
static var flow_grab: = not UserArgs.args.has("--oldropegrab")
const RATE_ONE_FLOW: = 1.22
const RATE_EACH_FLOW: = 0.06
const THROW_AFTER: = 1.35
const TAKE_REACH: = 1.33

var act: = Act.NONE


var keys: Array[String] = ["", ""]
var ps: Array[float] = [0.0, 0.0]
var cur: = 0
var x: = 0.0

var w: = 0.0

var side: = 1.0
var rate: = 1.0

var t: = 0.0


var pulled: = 0.0

var lock_to: RopeBody = null
var lock_off: = 0.0
var _let_due: = false


static func rate_for(men: int) -> float:
	if flow_haul:
		return minf(RATE_ONE_FLOW + RATE_EACH_FLOW * float(maxi(men - 1, 0)), RATE_MAX)
	return minf(RATE_ONE + RATE_EACH * float(maxi(men - 1, 0)), RATE_MAX)


func busy() -> bool:
	return act != Act.NONE or w > 0.0




func throw_begin() -> void :
	t = 0.0
	act = Act.THROW
	rate = THROW_RATE
	_enter("throw", 0.0)




func take_begin(p_side: float, p_rate: float) -> void :
	side = 1.0 if p_side >= 0.0 else -1.0
	rate = p_rate
	t = 0.0
	_let_due = false
	act = Act.TAKE
	_enter(ROPE_TAKE.key_for("take", side), 0.0)





func let_go() -> void :
	match act:
		Act.PULL:



			var left: = (1.0 - ps[cur]) * _len(keys[cur]) / maxf(rate, 0.1)
			if left <= LET_WAIT:
				_let_due = true
			else:
				abort()
		Act.LET:
			pass
		_:
			abort()


func abort() -> void :
	act = Act.NONE
	_let_due = false
	lock_to = null





func cut() -> void :
	abort()
	w = 0.0
	x = float(cur)
	keys = ["", ""]
	ps = [0.0, 0.0]
	pulled = 0.0



func released() -> bool:
	return keys[cur] == "throw" and ps[cur] >= ROPE_TAKE.release_p


func hauling() -> bool:
	return act == Act.TAKE or act == Act.PULL or act == Act.LET


func tick(delta: float) -> void :
	pulled = 0.0
	t += delta
	var r: = cur
	match act:
		Act.THROW:
			var tr: = THROW_AFTER if flow_grab and ps[r] >= ROPE_TAKE.release_p else rate
			ps[r] = minf(ps[r] + delta * tr / _len(keys[r]), 1.0)
			if ps[r] >= 1.0:
				act = Act.NONE
		Act.TAKE:
			var p0: = ps[r]
			var rr: = maxf(rate, TAKE_REACH) if flow_grab and p0 < ROPE_TAKE.HOLD_FROM else rate
			ps[r] = ps[r] + delta * rr / _len(keys[r])
			if ps[r] >= 1.0:


				var over: = (ps[r] - 1.0) * _len(keys[r]) / _len(ROPE_TAKE.key_for("pull", side))
				pulled += _stroke(keys[r], p0, 1.0)
				keys[r] = ROPE_TAKE.key_for("pull", side)
				ps[r] = over
				pulled += _stroke(keys[r], 0.0, over)
				act = Act.PULL
			else:
				pulled += _stroke(keys[r], p0, ps[r])
		Act.PULL:
			var k: = 1.0
			if lock_to != null and lock_to.act == Act.PULL:
				var err: = wrapf(lock_to.ps[lock_to.cur] + lock_off - ps[r], -0.5, 0.5)
				k = 1.0 + clampf(LOCK_GAIN * err, - LOCK_MAX, LOCK_MAX)
			var p0: = ps[r]
			var p1: = p0 + delta * rate * k / _len(keys[r])
			pulled += _stroke(keys[r], p0, p1)
			if _let_due and p1 >= 1.0:

				ps[r] = 0.0
				act = Act.LET
				_let_due = false
				_enter(ROPE_TAKE.key_for("let", side), fposmod(p1, 1.0)
					* _len(keys[r]) / _len(ROPE_TAKE.key_for("let", side)))
			else:
				ps[r] = fposmod(p1, 1.0)
		Act.LET:


			var o: = 1 - cur
			if keys[o] != "" and x != float(cur):
				ps[o] = fposmod(ps[o] + delta * rate / _len(keys[o]), 1.0)
			var p0: = ps[r]
			ps[r] = minf(ps[r] + delta * rate / _len(keys[r]), 1.0)
			pulled += _stroke(keys[r], p0, ps[r])
			if ps[r] >= 1.0:
				act = Act.NONE
	x = move_toward(x, float(cur), delta / XFADE)
	var want: = 1.0 if act != Act.NONE else 0.0
	w = move_toward(w, want, delta / (FADE_IN if want > w else FADE_OUT))
	if act == Act.NONE and w <= 0.0:
		keys = ["", ""]
		ps = [0.0, 0.0]
		x = float(cur)




func _enter(key: String, p: float) -> void :
	if w <= 0.002 or keys[cur] == "":
		keys[cur] = key
		ps[cur] = p
		x = float(cur)
		return
	var o: = 1 - cur
	keys[o] = key
	ps[o] = p
	cur = o


func _len(key: String) -> float:
	var c: = ROPE_TAKE.take(key)
	return maxf(c.length, 0.05) if c != null else 1.0



func _stroke(key: String, p0: float, p1: float) -> float:
	var rw = ROPE_TAKE.row(key)
	if rw == null or key == "throw":
		return 0.0
	return maxf(rw.rope_s_at(p1) - rw.rope_s_at(p0), 0.0)
