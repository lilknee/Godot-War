class_name TrenchClimbTake
extends RefCounted





















































const BT: = preload("res://scripts/units/blind_take.gd")

const FILE: = "res://Assets/trench_takes/trench_climb.fbx"

const RAW: = "res://_source/anims/actorcore_wallhop/Motion/parkour-wall-hop.fbx"
const BAKED: = "res://Assets/trench_takes/trench_climb.res"
const ROOT_BONE: = "Root"
const CLIP: = &"trench_climb"

const FIRST: = 1.0 / 60.0

const WINDOW: = Vector2(1.7, 4.25)

const RATE: = 60.0

const KEEP_REF: = "walking_gun"

const GRIP_MEASURE: = Vector2(1.7, 2.8)

const WRIST_OVER: = 0.035
const WRIST_PAST: = 0.02


const BLEND_IN: = 0.4
const BLEND_OUT: = 0.25

const FIT_LOW: = 0.95
const FIT_HIGH: = 1.85

const FLOOR_Y: = - TrenchNet.DEPTH


const HANG_MAX: = 1.05
const PULL_T: = 0.9


const START_REACH: = 0.62


static var enabled: = not UserArgs.args.has("--noclimbtake")

static var _lib: AnimationLibrary = null
static var _clip: Animation = null
static var _built: = false
static var _summary: = "no climb out take"

static var _hips: = PackedVector3Array()
static var _lw: = PackedVector3Array()
static var _rw: = PackedVector3Array()
static var _lt: = PackedVector3Array()
static var _rt: = PackedVector3Array()
static var _n: = 0
static var _len: = 0.0

static var grip: = Vector3.ZERO
static var ledge: = 0.0


static var leg_len: = 0.0


static var grip_span: = Vector2.ZERO
static var shift_span: = Vector2.ZERO
static var cap_span: = Vector2.ZERO


static func ready() -> bool:
	if not _built:
		_load()
	return _clip != null


static func clip() -> Animation:
	return _clip if ready() else null


static func length() -> float:
	return _len if ready() else 0.0


static func summary() -> String:
	ready()
	return _summary



static func fits(crest: Vector3) -> bool:
	if not enabled or not ready() or not crest.is_finite():
		return false
	var h: = crest.y - FLOOR_Y
	return h >= FIT_LOW and h <= FIT_HIGH


static func _load() -> void :
	_built = true
	if not ResourceLoader.exists(BAKED):
		_summary = "climb out take: %s not baked (tools/bake_trench_climb.gd)" % BAKED
		return
	var lib: = load(BAKED) as AnimationLibrary
	if lib == null or not lib.has_animation(CLIP):
		_summary = "climb out take: %s has no '%s'" % [BAKED, CLIP]
		return
	var m: Dictionary = lib.get_meta(&"climb", {})
	_hips = m.get("hips", PackedVector3Array())
	_lw = m.get("lwrist", PackedVector3Array())
	_rw = m.get("rwrist", PackedVector3Array())
	_lt = m.get("ltoe", PackedVector3Array())
	_rt = m.get("rtoe", PackedVector3Array())
	_n = _hips.size()
	if _n < 2 or _lw.size() != _n or _rw.size() != _n:
		_summary = "climb out take: %s has no curves" % BAKED
		return
	_lib = lib
	_clip = lib.get_animation(CLIP)
	_len = _clip.length
	grip = m.get("grip", Vector3.ZERO)
	ledge = float(m.get("ledge", 0.0))
	leg_len = float(m.get("leg_len", 0.0))
	grip_span = m.get("grip_span", Vector2.ZERO)
	shift_span = m.get("shift_span", Vector2.ZERO)
	cap_span = m.get("cap_span", Vector2.ZERO)
	_summary = "climb out take: %.2f s (%.2f-%.2f of the file), ledge %.3f m rig (%.2f m of map), grip %s, held to %.2f s, boots' lowering %.2f-%.2f s, capsule up %.2f-%.2f s" % [
		_len, WINDOW.x, WINDOW.y, ledge, ledge * Soldier.MODEL_SCALE, grip.snapped(Vector3.ONE * 0.001), grip_span.x, 
		shift_span.x, shift_span.y, cap_span.x, cap_span.y]




static func _v(c: PackedVector3Array, t: float) -> Vector3:
	if _n < 2 or c.size() != _n:
		return Vector3.ZERO
	var x: = clampf(t / maxf(_len, 0.0001), 0.0, 1.0) * float(_n - 1)
	var i: = mini(int(x), _n - 2)
	return c[i].lerp(c[i + 1], x - float(i))


static func hips_at(t: float) -> Vector3:
	return _v(_hips, t)


static func wrist_at(side: int, t: float) -> Vector3:
	return _v(_lw if side == 0 else _rw, t)


static func toe_at(side: int, t: float) -> Vector3:
	return _v(_lt if side == 0 else _rt, t)


static func _smooth(a: float, b: float, t: float) -> float:
	var u: = clampf((t - a) / maxf(b - a, 0.0001), 0.0, 1.0)
	return u * u * (3.0 - 2.0 * u)



static func weight(t: float) -> float:
	return minf(_smooth(0.0, BLEND_IN, t), 1.0 - _smooth(_len - BLEND_OUT, _len, t))


static func grip_w(t: float) -> float:
	return 1.0 - _smooth(grip_span.x, grip_span.y, t)


static func shift_w(t: float) -> float:
	return _smooth(shift_span.x, shift_span.y, t)


static func cap_w(t: float) -> float:
	return _smooth(cap_span.x, cap_span.y, t)






static func plan_at(p: Vector3, crest: Vector3, dir: Vector3) -> Vector3:
	var b: = Basis.looking_at(dir, Vector3.UP)
	var w: = Vector3(crest.x, 0.0, crest.z) + dir * WRIST_PAST\
	+ b * FluidTake.to_body(Vector3(p.x - grip.x, 0.0, p.z - grip.z))
	return Vector3(w.x, 0.0, w.z)






static func lift(crest_y: float, ground: float, t: float) -> float:
	var s: = Soldier.MODEL_SCALE
	var grip_l: = crest_y + WRIST_OVER - grip.y * s
	var start_hip: = hips_at(0.0).y * s + grip_l - FLOOR_Y
	if start_hip > HANG_MAX:
		grip_l -= (start_hip - HANG_MAX) * (1.0 - _smooth(0.0, PULL_T, t))
	return lerpf(grip_l, ground - ledge * s, shift_w(t))




static func capsule_at(t: float, crest: Vector3, dir: Vector3, floor_y: float, deck_y: float) -> Vector3:
	var p: = plan_at(hips_at(t), crest, dir)
	p.y = lerpf(floor_y, deck_y, cap_w(t))
	return p



static func end_at(crest: Vector3, dir: Vector3) -> Vector3:
	return plan_at(hips_at(_len), crest, dir)






static func bake_library(keep: Dictionary) -> AnimationLibrary:
	var out: = AnimationLibrary.new()
	var lib: = load(FILE) as AnimationLibrary
	var rig: = FluidTake.Rig.shared()
	if lib == null or rig == null:
		push_error("climb take: cannot load " + FILE)
		return out
	var take_name: = String(BT.source_take(lib))
	var c: = FluidTake.prepare("trench_climb", FILE, WINDOW, {
		"take": take_name, "root_bone": ROOT_BONE, "root": FluidTake.Root.KEEP})
	if c == null:
		return out
	var a: = BT.bake_at(c, CLIP, keep, RATE)
	if a == null:
		push_error("climb take: the window would not bake")
		return out
	out.add_animation(CLIP, a)


	var tracks: = rig.tracks_of(c.anim)
	var b_hips: int = rig.bones["Hips"]
	var b_lw: int = rig.bones["LeftHand"]
	var b_rw: int = rig.bones["RightHand"]
	var b_lt: int = rig.bones["LeftToes"]
	var b_rt: int = rig.bones["RightToes"]
	var n: = maxi(2, int(ceil(c.length * RATE)) + 1)
	var hips: = PackedVector3Array()
	var lw: = PackedVector3Array()
	var rw: = PackedVector3Array()
	var lt: = PackedVector3Array()
	var rt: = PackedVector3Array()
	for k in n:
		var st: = c.from + c.length * float(k) / float(n - 1)
		var g: = rig.pose(c.anim, tracks, st)
		hips.append((g[b_hips] as Transform3D).origin)
		lw.append((g[b_lw] as Transform3D).origin)
		rw.append((g[b_rw] as Transform3D).origin)
		lt.append((g[b_lt] as Transform3D).origin)
		rt.append((g[b_rt] as Transform3D).origin)


	var gsum: = Vector3.ZERO
	var gn: = 0
	var t: = GRIP_MEASURE.x
	while t <= GRIP_MEASURE.y + 0.0001:
		var g2: = rig.pose(c.anim, tracks, t)
		gsum += ((g2[b_lw] as Transform3D).origin + (g2[b_rw] as Transform3D).origin) * 0.5
		gn += 1
		t += 1.0 / RATE
	var grip_p: = gsum / float(maxi(gn, 1))


	var toe_rest: float = _rest_global(rig, b_lt).origin.y
	var top_toe: = INF
	for k in range(maxi(0, n - int(0.15 * RATE)), n):
		top_toe = minf(top_toe, minf(lt[k].y, rt[k].y))
	var ledge_y: = top_toe - toe_rest



	var dt: = c.length / float(n - 1)
	var release: = c.length
	for k in n:
		if maxf(lw[k].y, rw[k].y) > grip_p.y + 0.06 and k * dt > 0.5:
			release = k * dt
			break
	var right_on: = c.length
	for k in n:
		if rt[k].y > ledge_y + toe_rest - 0.03 and rt[k].z > grip_p.z - 0.05:
			right_on = k * dt
			break
	var left_on: = c.length
	for k in range(n - 1, -1, -1):
		if lt[k].y > ledge_y + toe_rest + 0.06 or lt[k].z < grip_p.z + 0.2:
			left_on = minf(c.length, (k + 1) * dt)
			break


	var pull: = 0.0
	var best: = 0.0
	for k in range(1, n):
		var v: = (hips[k].y - hips[k - 1].y) / dt
		if v > best:
			best = v
			pull = k * dt
	var over: = c.length
	for k in n:
		if hips[k].z > grip_p.z:
			over = k * dt
			break
	var meta: = {
		"hips": hips, "lwrist": lw, "rwrist": rw, "ltoe": lt, "rtoe": rt, 
		"grip": grip_p, "ledge": ledge_y, 
		"grip_span": Vector2(maxf(release - 0.05, 0.1), release + 0.25), 
		"shift_span": Vector2(release, maxf(left_on, release + 0.3)), 
		"cap_span": Vector2(maxf(pull - 0.15, 0.0), maxf(over, pull + 0.2)), 
		"release": release, "right_on": right_on, "left_on": left_on, "pull": pull, "over": over, 
		"toe_rest": toe_rest, "top_toe": top_toe, 
		"leg_len": _rest_global(rig, b_hips).origin.y - toe_rest, 
	}
	out.set_meta(&"climb", meta)
	out.set_meta(&"source", FILE)
	out.set_meta(&"window", WINDOW)
	return out


static func _rest_global(rig: FluidTake.Rig, b: int) -> Transform3D:
	var g: = rig.rest[b]
	var p: = rig.parent[b]
	while p >= 0:
		g = rig.rest[p] * g
		p = rig.parent[p]
	return g
