class_name CqbTake
extends RefCounted

















const BAKED: = "res://Assets/cqb_takes/cqb_takes.res"
const PREFIX: = "cqb_"
const HZ: = 30.0


const HOLD_FULL: = 0.95
const HOLD_RAMP: = 0.25

static var enabled: bool = UserArgs.args.has("--cqbtakes") or UserArgs.args.has("--cqbtest")
static var log_on: bool = UserArgs.args.has("--cqblog")

static var _rows: = {}
static var _loaded: = false


class Row extends RefCounted:

	var name: = ""
	var clip: = &""
	var length: = 0.0
	var path: = PackedVector3Array()
	var kq: = Quaternion.IDENTITY
	var lh_on: = PackedFloat32Array()
	var left: = PackedFloat32Array()
	var k_left: = Transform3D.IDENTITY

	func _i(t: float) -> float:
		return clampf(t * HZ, 0.0, float(maxi(path.size() - 1, 0)))


	func at(t: float) -> Vector3:
		if path.is_empty():
			return Vector3.ZERO
		var x: = _i(t)
		var i: = int(x)
		var j: = mini(i + 1, path.size() - 1)
		var u: = x - float(i)
		var a: = path[i]
		var b: = path[j]
		return Vector3(lerpf(a.x, b.x, u), lerp_angle(a.y, b.y, u), lerpf(a.z, b.z, u))

	func _curve(c: PackedFloat32Array, t: float, empty: float) -> float:

		if c.is_empty():
			return empty
		var x: = clampf(t * 30.0, 0.0, float(c.size() - 1))
		var i: = int(x)
		var j: = mini(i + 1, c.size() - 1)
		return lerpf(c[i], c[j], x - float(i))

	func hand_on(t: float) -> float:
		return _curve(lh_on, t, 1.0)

	func left_hand(t: float) -> float:
		return _curve(left, t, 0.0)




static func curve_at(c: PackedFloat32Array, t: float, empty: float) -> float:
	if c.is_empty():
		return empty
	var x: = clampf(t * HZ, 0.0, float(c.size() - 1))
	var i: = int(x)
	var j: = mini(i + 1, c.size() - 1)
	return lerpf(c[i], c[j], x - float(i))








static func hold_curve(raw: PackedFloat32Array, hz: = HZ) -> PackedFloat32Array:
	var n: = raw.size()
	var out: = raw.duplicate()
	var i: = 0
	while i < n:
		if out[i] <= 0.0:
			i += 1
			continue
		var j: = i
		var top: = 0.0
		while j < n and out[j] > 0.0:
			top = maxf(top, out[j])
			j += 1
		if top < HOLD_FULL:
			for k in range(i, j):
				out[k] = 0.0
		i = j
	var step: = 1.0 / maxf(HOLD_RAMP * hz, 1.0)
	for k in range(1, n):
		out[k] = minf(out[k], out[k - 1] + step)
	for k in range(n - 2, -1, -1):
		out[k] = minf(out[k], out[k + 1] + step)
	return out



static func clip_of(name: String) -> StringName:
	return StringName(PREFIX + name.replace("-718026", "").replace("-", "_"))



static func extend(lib: AnimationLibrary) -> void :
	if not enabled or lib == null:
		return
	var baked: = load(BAKED) as AnimationLibrary if ResourceLoader.exists(BAKED) else null
	if baked == null:
		push_error("cqb takes: %s is not baked (tools/bake_cqb_takes.gd)" % BAKED)
		return
	for nm in baked.get_animation_list():
		var a: = baked.get_animation(nm)
		if not lib.has_animation(nm):
			lib.add_animation(nm, a)
		_rows[nm] = _row_of(nm, a)
	_loaded = true
	if log_on:
		print("[cqb] %d takes into the library" % _rows.size())


static func _row_of(nm: StringName, a: Animation) -> Row:
	var r: = Row.new()
	r.clip = nm
	r.name = str(a.get_meta("name", String(nm)))
	r.length = a.length
	r.path = a.get_meta("path", PackedVector3Array())
	r.kq = a.get_meta("kq", Quaternion.IDENTITY)
	r.lh_on = a.get_meta("lh_on", PackedFloat32Array())
	r.left = a.get_meta("left", PackedFloat32Array())
	r.k_left = a.get_meta("k_left", Transform3D.IDENTITY)
	return r



static func row(name: String) -> Row:
	if not _loaded:
		return null
	var key: = StringName(name) if name.begins_with(PREFIX) else clip_of(name)
	return _rows.get(key)


static func loaded() -> bool:
	return _loaded
