class_name WallTake
extends RefCounted







































const FILE: = "res://Assets/cover/Taking Cover.fbx"


const TAKES: = {
	"back_r": {"mirror": false}, 
	"back_l": {"mirror": true}, 
}

const ORDER: Array[String] = ["back_r", "back_l"]


const KEEP_REF: = "walking_gun"




const ENTRY: = Vector2(0.12, 0.4)


const SETTLE: = Vector2(0.42, 0.58)


const HOLD: = Vector2(0.7, 1.0)


const PLANT_LIFT: = 0.035
const PLANT_SPEED: = 0.32



static var enabled: = not UserArgs.args.has("--nowalltake")




class Ends extends RefCounted:
	var key: = ""


	var fwd: = PackedFloat32Array()
	var right: = PackedFloat32Array()


	var turn: = PackedFloat32Array()


	var foot: = [PackedVector2Array(), PackedVector2Array()]
	var planted: = [PackedByteArray(), PackedByteArray()]

	var speed: = PackedFloat32Array()



	var arc: = PackedFloat32Array()
	var turn_arc: = PackedFloat32Array()

	var on_phase: = 0.62


	var chest_ahead: = 0.0
	var head_ahead: = 0.0

	var hips_end: = 0.88

	func _read(c: PackedFloat32Array, p: float) -> float:
		var n: = c.size()
		if n == 0:
			return 0.0
		var x: = clampf(p, 0.0, 1.0) * float(n - 1)
		var i: = int(x)
		if i >= n - 1:
			return c[n - 1]
		return lerpf(c[i], c[i + 1], x - float(i))

	func fwd_at(p: float) -> float:
		return _read(fwd, p)

	func right_at(p: float) -> float:
		return _read(right, p)

	func turn_at(p: float) -> float:
		return _read(turn, p)

	func speed_at(p: float) -> float:
		return _read(speed, p)

	func arc_at(p: float) -> float:
		return _read(arc, p)

	func turn_arc_at(p: float) -> float:
		return _read(turn_arc, p)



	func foot_at(i: int, p: float) -> Vector2:
		var c: PackedVector2Array = foot[i]
		var n: = c.size()
		if n == 0:
			return Vector2.ZERO
		var x: = clampf(p, 0.0, 1.0) * float(n - 1)
		var k: = int(x)
		if k >= n - 1:
			return c[n - 1]
		return c[k].lerp(c[k + 1], x - float(k))


	func planted_at(i: int, p: float) -> bool:
		var c: PackedByteArray = planted[i]
		if c.is_empty():
			return false
		return c[clampi(roundi(clampf(p, 0.0, 1.0) * float(c.size() - 1)), 0, c.size() - 1)] != 0


static var _takes: = {}
static var _ends: = {}
static var _built: = false
static var _summary: = "no wall takes"



static func takes() -> Dictionary:
	if _built:
		return _takes
	_built = true
	if not enabled:
		_summary = "wall takes off (--nowalltake)"
		return _takes
	for key in ORDER:
		var row: Dictionary = TAKES[key]
		var c: = FluidTake.prepare(key, FILE, Vector2.ZERO, 
			{"unyaw": true, "face": true, "mirror": bool(row.get("mirror", false))})
		if c == null:
			continue
		c.baked = StringName("wall_" + key)
		c.baked_len = c.length
		var e: = _measure(c)
		if e == null:
			continue
		_takes[key] = c
		_ends[key] = e
	_summary = "%d of %d wall takes" % [_takes.size(), ORDER.size()]
	return _takes


static func summary() -> String:
	takes()
	return _summary


static func take(key: String) -> FluidTake:
	return takes().get(key, null)


static func ends(key: String) -> Ends:
	takes()
	return _ends.get(key, null)



static func key_for(side: float) -> String:
	return "back_r" if side >= 0.0 else "back_l"




static func ready() -> bool:
	var t: = takes()
	return t.has("back_r") and t.has("back_l")




static func extend(lib: AnimationLibrary) -> void :
	var t: = takes()
	if t.is_empty():
		return
	if not lib.has_animation(KEEP_REF):
		push_error("wall take: the library has no '%s' to read its bones off" % KEEP_REF)
		return
	var keep: = {}
	var ref: Animation = lib.get_animation(KEEP_REF)
	for tr in ref.get_track_count():
		keep[str(ref.track_get_path(tr)).get_slice(":", 1)] = true
	for key in ORDER:
		var c: FluidTake = t.get(key, null)
		if c == null:
			continue
		var a: = c.bake(c.baked, keep)
		if a != null:
			lib.add_animation(c.baked, a)



static func clip_index(c: FluidTake) -> int:
	if c == null:
		return 0
	var i: = ORDER.find(c.key)
	return i + 1 if i >= 0 else 0


static func clip_at(i: int) -> FluidTake:
	if i <= 0 or i > ORDER.size():
		return null
	return take(ORDER[i - 1])




static func entry_for(e: Ends, rel: float) -> Array:
	var best: = ENTRY.x
	var best_d: = INF
	var n: = 48
	for k in n + 1:
		var p: = lerpf(ENTRY.x, ENTRY.y, float(k) / float(n))
		var d: = absf(wrapf(rel - e.turn_at(p), - PI, PI))
		if d < best_d:
			best_d = d
			best = p
	return [best, best_d]





static func settle_for(e: Ends, depth: float) -> Array:
	var s: = Soldier.MODEL_SCALE
	var best: = SETTLE.x
	var best_d: = INF
	var n: = 32
	for k in n + 1:
		var p: = lerpf(SETTLE.x, SETTLE.y, float(k) / float(n))
		var d: = Vector2(e.right_at(p) * s, e.fwd_at(p) * s - depth).length()
		if d < best_d:
			best_d = d
			best = p
	return [best, best_d]




static func _measure(c: FluidTake) -> Ends:
	var rig: = FluidTake.Rig.shared()
	if rig == null or c.anim == null:
		return null
	var tracks: = rig.tracks_of(c.anim)
	var need: = ["Hips", "LeftFoot", "RightFoot", "UpperChest", "Head"]
	for nm in need:
		if not rig.bones.has(nm):
			push_error("wall take: the rig has no " + nm)
			return null
	var hips: int = rig.bones["Hips"]
	var feet: = [int(rig.bones["LeftFoot"]), int(rig.bones["RightFoot"])]
	var chest: int = rig.bones["UpperChest"]
	var head: int = rig.bones["Head"]
	var e: = Ends.new()
	e.key = c.key
	var n: = FluidTake.SAMPLES
	var end: = rig.pose(c.anim, tracks, c.from + c.length)
	var h_end: Vector3 = (end[hips] as Transform3D).origin
	var tw_end: = FluidTake.twist_y((end[hips] as Transform3D).basis)
	var unturn: = Basis(Vector3.UP, - tw_end)
	e.hips_end = h_end.y
	var ahead: = func(v: Vector3) -> float:
		var r: = unturn * (v - h_end)
		return r.z
	e.chest_ahead = ahead.call((end[chest] as Transform3D).origin)
	e.head_ahead = ahead.call((end[head] as Transform3D).origin)
	e.fwd.resize(n)
	e.right.resize(n)
	e.turn.resize(n)
	e.speed.resize(n)


	var foot_l: = PackedVector2Array()
	var foot_r: = PackedVector2Array()
	var fh_l: = PackedFloat32Array()
	var fh_r: = PackedFloat32Array()
	foot_l.resize(n)
	foot_r.resize(n)
	fh_l.resize(n)
	fh_r.resize(n)
	for k in n:
		var p: = float(k) / float(n - 1)
		var g: = rig.pose(c.anim, tracks, c.from + p * c.length)
		var rel: = unturn * ((g[hips] as Transform3D).origin - h_end)
		e.fwd[k] = rel.z
		e.right[k] = - rel.x

		e.turn[k] = c.yaw[k] - c.yaw_total
		var fl: = unturn * ((g[feet[0]] as Transform3D).origin - h_end)
		var fr: = unturn * ((g[feet[1]] as Transform3D).origin - h_end)
		foot_l[k] = Vector2( - fl.x, fl.z)
		foot_r[k] = Vector2( - fr.x, fr.z)
		fh_l[k] = (g[feet[0]] as Transform3D).origin.y
		fh_r[k] = (g[feet[1]] as Transform3D).origin.y
	e.foot = [foot_l, foot_r]
	var fh: = [fh_l, fh_r]

	var dt: = c.length / float(n - 1)
	e.arc.resize(n)
	e.turn_arc.resize(n)
	e.arc[0] = 0.0
	e.turn_arc[0] = 0.0
	for k in range(1, n):
		e.arc[k] = e.arc[k - 1] + Vector2(e.right[k] - e.right[k - 1], 
			e.fwd[k] - e.fwd[k - 1]).length()
		e.turn_arc[k] = e.turn_arc[k - 1] + absf(e.turn[k] - e.turn[k - 1])
	for k in n:
		var a: = maxi(k - 1, 0)
		var b: = mini(k + 1, n - 1)
		var span: = dt * float(b - a)
		e.speed[k] = Vector2(e.right[b] - e.right[a], e.fwd[b] - e.fwd[a]).length() / span
	var plants: = []
	for i in 2:
		var h: PackedFloat32Array = fh[i]
		var fp: PackedVector2Array = e.foot[i]
		var pl: = PackedByteArray()
		pl.resize(n)
		var lo: = INF
		for k in n:
			lo = minf(lo, h[k])
		for k in n:
			var a: = maxi(k - 1, 0)
			var b: = mini(k + 1, n - 1)
			var v: = (fp[b] - fp[a]).length() / (dt * float(b - a))
			pl[k] = 1 if h[k] < lo + PLANT_LIFT and v < PLANT_SPEED else 0
		plants.append(pl)
	e.planted = plants
	e.on_phase = 1.0
	for k in n:
		var p: = float(k) / float(n - 1)
		if p > 0.3 and Vector2(e.fwd[k], e.right[k]).length() < 0.03:
			e.on_phase = p
			break
	return e



static func describe() -> String:
	var out: = []
	for key in ORDER:
		var c: FluidTake = takes().get(key, null)
		var e: Ends = _ends.get(key, null)
		if c == null or e == null:
			out.append("%-7s MISSING" % key)
			continue
		var plants: = ""
		for i in 2:
			var run: = ""
			var on: = false
			for k in (e.planted[i] as PackedByteArray).size():
				var pl: bool = (e.planted[i] as PackedByteArray)[k] != 0
				if pl != on:
					run += ("%s%.2f" % ["+" if pl else "-", float(k) / float(FluidTake.SAMPLES - 1)])
					on = pl
			plants += " %s[%s]" % ["L" if i == 0 else "R", run]
		out.append("%-7s %.2f s  turn %+6.1f deg  start %.2f m out %+.2f along  on at %.2f  chest %+.3f head %+.3f  hips %.2f->%.2f%s"
			%[key, c.length, rad_to_deg(e.turn[0]), e.fwd[0], e.right[0], e.on_phase, 
				e.chest_ahead, e.head_ahead, c.hips_at(0.0), e.hips_end, plants])
	return "\n".join(out)
