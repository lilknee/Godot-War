class_name RopeTake
extends RefCounted





















































const THROW_FILE: = "res://Assets/rope/Throw Object.fbx"
const PULL_FILE: = "res://Assets/rope/Pulling A Rope.fbx"


const PULL_REF: = 0.8
const THROW_REF: = 0.2



const HOLD_FROM: = 0.4



const TAKES: = {
	"throw": {"file": THROW_FILE, "window": Vector2(0.2, 4.867), "ref": THROW_REF}, 
	"take_r": {"file": PULL_FILE, "window": Vector2(0.8, 6.3), "ref": PULL_REF, "axis": 1.0, 
		"hold": HOLD_FROM}, 
	"pull_r": {"file": PULL_FILE, "window": Vector2(6.3, 8.9833), "ref": PULL_REF, 
		"axis": 1.0, "loop": true}, 
	"let_r": {"file": PULL_FILE, "window": Vector2(11.8, 14.7), "ref": PULL_REF, "axis": 1.0}, 
	"take_l": {"file": PULL_FILE, "window": Vector2(0.8, 6.3), "ref": PULL_REF, 
		"axis": -1.0, "mirror": true, "hold": HOLD_FROM}, 
	"pull_l": {"file": PULL_FILE, "window": Vector2(6.3, 8.9833), "ref": PULL_REF, 
		"axis": -1.0, "loop": true, "mirror": true}, 
	"let_l": {"file": PULL_FILE, "window": Vector2(11.8, 14.7), "ref": PULL_REF, 
		"axis": -1.0, "mirror": true}, 
}

const ORDER: Array[String] = ["throw", "take_r", "pull_r", "let_r", "take_l", "pull_l", "let_l"]


const KEEP_REF: = "walking_gun"

const RATE: = 24.0

const REACHING: = -0.25



static var enabled: = not UserArgs.args.has("--norope")



class Row extends RefCounted:
	var key: = ""
	var take: FluidTake = null
	var loop: = false

	var axis: = 1.0


	var hand: = [PackedVector3Array(), PackedVector3Array()]


	var rope_v: = PackedFloat32Array()
	var rope_s: = PackedFloat32Array()


	var front_r: = PackedFloat32Array()
	var stroke: = 0.0

	func _read(c: PackedFloat32Array, p: float) -> float:
		var n: = c.size()
		if n == 0:
			return 0.0
		var x: = (fposmod(p, 1.0) if loop else clampf(p, 0.0, 1.0)) * float(n - 1)
		var i: = int(x)
		if i >= n - 1:
			return c[n - 1]
		return lerpf(c[i], c[i + 1], x - float(i))

	func hand_at(side: int, p: float) -> Vector3:
		var c: PackedVector3Array = hand[side]
		var n: = c.size()
		if n == 0:
			return Vector3.ZERO
		var x: = (fposmod(p, 1.0) if loop else clampf(p, 0.0, 1.0)) * float(n - 1)
		var i: = int(x)
		if i >= n - 1:
			return c[n - 1]
		return c[i].lerp(c[i + 1], x - float(i))

	func front_r_at(p: float) -> float:
		return _read(front_r, p)


	func rope_s_at(p: float) -> float:
		if loop:
			var laps: = floorf(p)
			return laps * stroke + _read(rope_s, p - laps)
		return _read(rope_s, p)


static var _rows: = {}
static var _built: = false
static var _summary: = "no rope takes"


static var pickup_p: = 0.171
static var meet_p: = 0.339
static var release_p: = 0.468

static var coil_spot: = Vector3(-0.23, 0.0, 0.37)


static func rows() -> Dictionary:
	if _built:
		return _rows
	_built = true
	if not enabled:
		_summary = "rope takes off (--norope)"
		return _rows
	var rig: = FluidTake.Rig.shared()
	if rig == null:
		return _rows
	var refs: = {}
	for key in ORDER:
		var spec: Dictionary = TAKES[key]
		var file: String = spec.file
		var lib: = load(file) as AnimationLibrary
		if lib == null or not lib.has_animation(FluidTake.TAKE):
			push_error("rope take: cannot load " + file)
			continue
		var src: Animation = lib.get_animation(FluidTake.TAKE)
		var tracks: = rig.tracks_of(src)
		var hp: int = tracks.pos.get("Hips", -1)
		var ref_t: float = spec.ref
		var root: = Vector3.ZERO
		if hp >= 0:
			root = src.position_track_interpolate(hp, ref_t)
			if bool(spec.get("mirror", false)):
				root.x = - root.x
		var c: = FluidTake.prepare(key, file, spec.window, {
			"loop": bool(spec.get("loop", false)), "mirror": bool(spec.get("mirror", false)), 
			"root": FluidTake.Root.KEEP, "root_at": root})
		if c == null:
			continue
		c.baked = StringName("rope_" + key)
		c.baked_len = c.length
		var row: = Row.new()
		row.key = key
		row.take = c
		row.loop = c.loop
		row.axis = float(spec.get("axis", 1.0))


		var twin: = key.replace("_l", "_r")
		if key != twin and refs.has(twin):
			_mirror_row(refs[twin], row)
		else:
			_measure(row, src, tracks, rig, spec, root * rig.motion_scale)
		if spec.has("hold") and key == twin:
			_hold_from(row, float(spec.hold))
		refs[key] = row
		_rows[key] = row
	_summary = "%d of %d rope takes" % [_rows.size(), ORDER.size()]
	return _rows


static func summary() -> String:
	rows()
	return _summary


static func row(key: String) -> Row:
	return rows().get(key, null)


static func take(key: String) -> FluidTake:
	var r: = row(key)
	return r.take if r != null else null



static func ready() -> bool:
	var r: = rows()
	for key in ORDER:
		if not r.has(key):
			return false
	return true



static func key_for(part: String, side: float) -> String:
	return part + ("_r" if side >= 0.0 else "_l")




static func extend(lib: AnimationLibrary) -> void :
	var r: = rows()
	if r.is_empty():
		return
	if not lib.has_animation(KEEP_REF):
		push_error("rope take: the library has no '%s' to read its bones off" % KEEP_REF)
		return
	var keep: = {}
	var ref: Animation = lib.get_animation(KEEP_REF)
	for tr in ref.get_track_count():
		keep[str(ref.track_get_path(tr)).get_slice(":", 1)] = true
	for key in ORDER:
		var rw: Row = r.get(key, null)
		if rw == null:
			continue
		var a: = rw.take.bake(rw.take.baked, keep)
		if a != null:
			lib.add_animation(rw.take.baked, a)



static func clip_index(key: String) -> int:
	var i: = ORDER.find(key)
	return i + 1 if i >= 0 else 0


static func key_at(i: int) -> String:
	if i <= 0 or i > ORDER.size():
		return ""
	return ORDER[i - 1]





static func hand_world(xf: Transform3D, key: String, side: int, p: float) -> Vector3:
	var r: = row(key)
	if r == null:
		return xf.origin + Vector3.UP * 1.0
	return xf * FluidTake.to_body(r.hand_at(side, p))




static func grip_world(xf: Transform3D, key: String, p: float) -> Vector3:
	var r: = row(key)
	if r == null:
		return xf.origin + Vector3.UP * 1.0
	var f: = r.front_r_at(p)
	return hand_world(xf, key, 0, p).lerp(hand_world(xf, key, 1, p), f)



static func tail_world(xf: Transform3D, key: String, p: float) -> Vector3:
	var r: = row(key)
	if r == null:
		return xf.origin + Vector3.UP * 1.0
	var f: = r.front_r_at(p)
	return hand_world(xf, key, 1, p).lerp(hand_world(xf, key, 0, p), f)




static func _measure(row: Row, src: Animation, tracks: Dictionary, rig: FluidTake.Rig, 
		spec: Dictionary, root: Vector3) -> void :
	var c: = row.take
	var lh: int = rig.bones.get("LeftHand", -1)
	var rh: int = rig.bones.get("RightHand", -1)
	if lh < 0 or rh < 0:
		push_error("rope take: the rig has no hands")
		return
	var hips_rest: Vector3 = rig.rest[rig.bones["Hips"]].origin
	var off: = Vector3(hips_rest.x - root.x, 0.0, hips_rest.z - root.z)
	var n: = maxi(int(c.length * RATE) + 1, 12)
	var hl: = PackedVector3Array()
	var hr: = PackedVector3Array()
	hl.resize(n)
	hr.resize(n)
	var window: Vector2 = spec.window
	for k in n:
		var t: = window.x + c.length * float(k) / float(n - 1)
		var g: = rig.pose(src, tracks, t)
		hl[k] = (g[lh] as Transform3D).origin + off
		hr[k] = (g[rh] as Transform3D).origin + off
	row.hand = [hl, hr]
	if row.key == "throw":
		_throw_moments(row)
		return
	_rope_curves(row)





static func _rope_curves(row: Row) -> void :
	var c: = row.take
	var hl: PackedVector3Array = row.hand[0]
	var hr: PackedVector3Array = row.hand[1]
	var n: = hl.size()
	var dt: = c.length / float(n - 1)
	var v: = PackedFloat32Array()
	var fr: = PackedFloat32Array()
	v.resize(n)
	fr.resize(n)
	for k in n:
		var a: = maxi(k - 1, 0)
		var b: = mini(k + 1, n - 1)
		if row.loop and (k == 0 or k == n - 1):

			a = n - 2 if k == 0 else k - 1
			b = 1 if k == n - 1 else k + 1
		var span: = dt * float(absi(b - a)) if not (row.loop and (k == 0 or k == n - 1)) else dt * 2.0
		var vl: = (hl[b].x - hl[a].x) * row.axis / span
		var vr: = (hr[b].x - hr[a].x) * row.axis / span
		var sum: = 0.0
		var cnt: = 0
		for hv: float in [vl, vr]:
			if hv >= REACHING:
				sum += hv
				cnt += 1
		v[k] = maxf(sum / float(cnt), 0.0) if cnt > 0 else 0.0

		fr[k] = clampf(0.5 + (hl[k].x - hr[k].x) * row.axis / 0.2, 0.0, 1.0)

	var sm: = PackedFloat32Array()
	sm.resize(n)
	for k in n:
		var a: = maxi(k - 1, 0)
		var b: = mini(k + 1, n - 1)
		sm[k] = (v[a] + v[k] + v[b]) / 3.0
	var s: = PackedFloat32Array()
	s.resize(n)
	s[0] = 0.0
	for k in range(1, n):
		s[k] = s[k - 1] + (sm[k - 1] + sm[k]) * 0.5 * dt
	row.rope_v = sm
	row.rope_s = s
	row.front_r = fr
	row.stroke = s[n - 1]





static func _throw_moments(row: Row) -> void :
	var c: = row.take
	var hl: PackedVector3Array = row.hand[0]
	var hr: PackedVector3Array = row.hand[1]
	var n: = hr.size()
	var dt: = c.length / float(n - 1)
	var low: = INF
	var meet: = INF
	var fast: = 0.0
	for k in n:
		var p: = float(k) / float(n - 1)
		var t: = p * c.length
		if t < 1.4 and hr[k].y < low:
			low = hr[k].y
			pickup_p = p
			coil_spot = Vector3(hr[k].x, 0.0, hr[k].z)
		if t > 1.0 and t < 1.9 and hl[k].distance_to(hr[k]) < meet:
			meet = hl[k].distance_to(hr[k])
			meet_p = p
		if k > 0 and t > 1.6 and t < 2.8:
			var sp: = (hr[k] - hr[k - 1]).length() / dt
			if sp > fast:
				fast = sp
				release_p = p
	row.stroke = fast



static func _hold_from(row: Row, p0: float) -> void :
	var n: = row.rope_v.size()
	if n < 2:
		return
	var dt: = row.take.length / float(n - 1)
	for k in n:
		if float(k) / float(n - 1) < p0:
			row.rope_v[k] = 0.0
	var s: = PackedFloat32Array()
	s.resize(n)
	s[0] = 0.0
	for k in range(1, n):
		s[k] = s[k - 1] + (row.rope_v[k - 1] + row.rope_v[k]) * 0.5 * dt
	row.rope_s = s
	row.stroke = s[n - 1]


static func _mirror_row(src: Row, row: Row) -> void :
	var hl: = PackedVector3Array()
	var hr: = PackedVector3Array()
	for v: Vector3 in src.hand[1]:
		hl.append(Vector3( - v.x, v.y, v.z))
	for v: Vector3 in src.hand[0]:
		hr.append(Vector3( - v.x, v.y, v.z))
	row.hand = [hl, hr]
	row.rope_v = src.rope_v.duplicate()
	row.rope_s = src.rope_s.duplicate()

	var fr: = PackedFloat32Array()
	for f: float in src.front_r:
		fr.append(1.0 - f)
	row.front_r = fr
	row.stroke = src.stroke



static func describe() -> String:
	var out: = []
	for key in ORDER:
		var r: Row = rows().get(key, null)
		if r == null:
			out.append("%-7s MISSING" % key)
			continue
		if key == "throw":
			out.append("%-7s %.2f s  pickup %.3f  meet %.3f  release %.3f (%.1f m/s)  coil at %s"
				%[key, r.take.length, pickup_p, meet_p, release_p, r.stroke, str(coil_spot)])
			continue
		var peak: = 0.0
		for x: float in r.rope_v:
			peak = maxf(peak, x)
		out.append("%-7s %.2f s %s stroke %.3f m  mean %.3f m/s  peak %.2f m/s  hands L%s R%s"
			%[key, r.take.length, "loop" if r.loop else "once", r.stroke, 
				r.stroke / maxf(r.take.length, 0.01), peak, str(r.hand_at(0, 0.0)), str(r.hand_at(1, 0.0))])
	return "\n".join(out)
