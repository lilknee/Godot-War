class_name RifleBlastFX
extends MuzzleBlastFX






































static var old: = UserArgs.args.has("--oldrifleblast")






const SNOW_TINT: = 0.72





const SIZE: = 1.35
const OPACITY: = 1.2
static var look_scale: = _dial("--riflescale=", SIZE)
static var look_tint: = _dial("--rifletint=", SNOW_TINT)
static var look_opacity: = _dial("--rifleopacity=", OPACITY)


static func _dial(prefix: String, fallback: float) -> float:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return float(a.substr(prefix.length()))
	return fallback



var variants: = 1
var dealt: = PackedInt32Array()

var _variant: = PackedInt32Array()

var _bag: Array[int] = []
var _last: = -1


func _init() -> void :
	kind = &"rifle"

	max_takes = 64




	pool = 384
	drifts = true
	shadows = false

	sort_at_latest = false

	end_from = 0.8
	end_to = 1.0
	opacity = look_opacity

	tints = true






static func size_for(muzzle_scale: float) -> float:
	return clampf(pow(maxf(muzzle_scale, 0.01), 0.6), 0.3, 1.35)


func set_style(s: String) -> bool:
	var ok: = super (s)
	var takes_in: Array = _meta.get("takes", []) if ok else []
	var n: = _bore.size()
	_variant.resize(n)
	variants = 1
	for i in n:
		var t: Variant = takes_in[i] if i < takes_in.size() else null
		var v: = int((t as Dictionary).get("variant", 0)) if t is Dictionary else 0
		_variant[i] = v
		variants = maxi(variants, v + 1)
	dealt.resize(variants)
	dealt.fill(0)
	_bag.clear()
	_last = -1
	return ok




func next_variant() -> int:
	if variants <= 1:
		return 0
	if _bag.is_empty():
		for v in variants:
			_bag.append(v)
		for k in range(variants - 1, 0, -1):
			var j: = _rng.randi_range(0, k)
			var t: = _bag[k]
			_bag[k] = _bag[j]
			_bag[j] = t
		if _bag[0] == _last:
			var t0: = _bag[0]
			_bag[0] = _bag[variants - 1]
			_bag[variants - 1] = t0
	var v: int = _bag.pop_front()
	_last = v
	if v < dealt.size():
		dealt[v] += 1
	return v





func fire(at: Vector3, bore: Vector3, scale: = 1.0, tint: = Color(1.0, 1.0, 1.0)) -> bool:
	if not enabled or _batch == null or _bore.is_empty():
		return false
	var cam: = get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null:
		return false
	var b: = bore.normalized() if bore.length_squared() > 1e-06 else Vector3.FORWARD
	var seen: = atan2(b.dot(cam.global_transform.basis.y), b.dot(cam.global_transform.basis.x))
	var v: = next_variant()
	var ti: = -1
	var best: = INF
	for i in _bore.size():
		if _variant[i] != v:
			continue
		var d: = absf(wrapf(seen - _bore[i], - PI, PI))
		if d < best:
			best = d
			ti = i
	if ti < 0:
		return super (at, bore, scale, tint)
	var turn: = clampf(wrapf(seen - _bore[ti], - PI, PI), - MAX_TURN, MAX_TURN)
	var t: = tint
	if style == "snow":
		t = Color(tint.r * look_tint, tint.g * look_tint, tint.b * look_tint)
	return _fire_take(at, b, scale * look_scale, ti, turn, t)


func summary() -> String:
	if not enabled:
		return super ()
	return "%s, %d variants (dealt %s)" % [ super (), variants, str(Array(dealt))]






static func test_line(game: Node) -> Array:
	var fx: Variant = game.get("_rifle_blasts") if game != null else null
	if not (fx is RifleBlastFX) or not (fx as RifleBlastFX).enabled:
		return []
	var r: = fx as RifleBlastFX
	var out: Array = [r.drawn, r.variants]
	out.append_array(Array(r.dealt))
	return out
