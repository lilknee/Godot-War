class_name CamoNet
extends RefCounted





































const SHADER: = preload("res://shaders/camo_net.gdshader")
const GHOST_SHADER: = preload("res://shaders/camo_net_ghost.gdshader")



const GARNISH_PATH: = "res://Assets/defences/camo_net/garnish.png"


const PART_CLOTH: = 0.0
const PART_TAIL: = 0.2
const PART_POLE: = 0.4
const PART_CAP: = 0.6
const PART_CORD: = 0.8
const PART_PEG: = 1.0






const RIDGE: = 1.22

const EAVE: = 0.8

const EAVE_FRONT: = 1.02

const SKIRT: = 0.62
const SKIRT_OUT: = 0.3

const PEG_OUT: = 0.92

const END_OUT: = 0.9

const SAG: = 0.26

const ROW: = 0.4

const STATION: = 3.6
const POLE_R: = 0.034
const CAP_R: = 0.135
const SPAR_R: = 0.022
const CORD_W: = 0.022
const PEG_EVERY: = 1.15
const GUY_OUT: = 1.05


const LEAN_DROOP: = 0.3
const LEAN_REACH: = 1.5




















static var sides_up: = not UserArgs.args.has("--oldnetsides")
const LIFT_RIDGE: = 1.52
const LIFT_EAVE: = 1.36
const LIFT_EAVE_FRONT: = 1.42



const LIFT_EAVE_SAG: = 0.3


const LIFT_HEM_OUT: = 0.14
const LIFT_HEM_DROP: = 0.1


const RIDGE_TOP: = maxf(LIFT_RIDGE, RIDGE)





static func trench_opts(front: float) -> Dictionary:
	return {"front": front, "lift": sides_up}





const PALETTE: = {
	"grass": {
		"albedo": Color(0.4, 0.37, 0.24), "albedo_2": Color(0.35, 0.33, 0.21), 
		"camo_base": Color(0.33, 0.33, 0.2), "camo_blotch": Color(0.19, 0.24, 0.13), 
		"camo_dark": Color(0.12, 0.11, 0.075), "camo_light": Color(0.46, 0.42, 0.27), 
		"scrim_col": Color(0.36, 0.31, 0.21), "cord_col": Color(0.085, 0.095, 0.07), 
		"pole_col": Color(0.17, 0.18, 0.13), "cap_col": Color(0.06, 0.065, 0.05), 
	}, 
	"desert": {
		"albedo": Color(0.52, 0.45, 0.33), "albedo_2": Color(0.47, 0.41, 0.3), 
		"camo_base": Color(0.55, 0.47, 0.34), "camo_blotch": Color(0.45, 0.37, 0.26), 
		"camo_dark": Color(0.33, 0.27, 0.19), "camo_light": Color(0.66, 0.59, 0.45), 
		"scrim_col": Color(0.5, 0.42, 0.29), "cord_col": Color(0.2, 0.17, 0.12), 
		"pole_col": Color(0.36, 0.31, 0.22), "cap_col": Color(0.16, 0.14, 0.1), 
	}, 





	"snow": {
		"albedo": Color(0.78, 0.79, 0.8), "albedo_2": Color(0.72, 0.73, 0.73), 
		"camo_base": Color(0.82, 0.83, 0.83), "camo_blotch": Color(0.58, 0.56, 0.52), 
		"camo_dark": Color(0.45, 0.42, 0.37), "camo_light": Color(0.9, 0.91, 0.92), 
		"scrim_col": Color(0.71, 0.68, 0.62), "cord_col": Color(0.44, 0.44, 0.42), 
		"pole_col": Color(0.3, 0.3, 0.27), "cap_col": Color(0.2, 0.2, 0.19), 
	}, 
}











const STYLE_LOOK: = {
	"grass": {"camo_scale": 1.0, "leaf_vary": 0.17, "relief": 0.85, "camo_warp": 0.45, 
		"under_cover": 0.7, "under_shade": 0.55, "hole_keep": 0.85}, 
	"desert": {"camo_scale": 1.3, "leaf_vary": 0.12, "relief": 0.7, "camo_warp": 0.55, 
		"under_cover": 0.7, "under_shade": 0.62, "hole_keep": 0.8}, 
	"snow": {"camo_scale": 2.6, "leaf_vary": 0.05, "relief": 0.38, "camo_warp": 0.75, 
		"scrim_share": 0.8, "under_cover": 0.96, "under_shade": 0.78, "hole_keep": 0.12}, 
}



const FACTION_LOOK: = {
	0: {"camo_metres": 0.7, "tint": Color(1.0, 1.0, 1.0), "net_open": 0.4, "scrim": 0.55}, 
	1: {"camo_metres": 0.6, "tint": Color(0.96, 1.0, 0.95), "net_open": 0.42, "scrim": 0.45}, 
	2: {"camo_metres": 1.1, "tint": Color(1.02, 0.98, 0.92), "net_open": 0.44, "scrim": 0.75}, 
}

static var _cache: = {}
static var _garnish: Texture2D = null
static var _garnish_tried: = false




















const AABB_GROW: = 1.0



static var blast_on: = not UserArgs.args.has("--nonetblast")

const BILLOW: = 0.8


static var claims: = 0
static var shared: = 0


static var _made: Array[WeakRef] = []




static func style_now(game: Node) -> int:
	if StructureMat.winter:
		return MatchConfig.Style.SNOW
	var cfg = game.get("cfg") if game != null else null
	var st = cfg.get("style") if cfg != null else null
	if st is int:
		return int(st)
	return MatchConfig.Style.DESERT



static func style_key(style: int) -> String:
	match style:
		MatchConfig.Style.SNOW:
			return "snow"
		MatchConfig.Style.DESERT:
			return "desert"
	return "grass"



static func garnish() -> Texture2D:
	if not _garnish_tried:
		_garnish_tried = true
		if ResourceLoader.exists(GARNISH_PATH):
			_garnish = load(GARNISH_PATH) as Texture2D
	return _garnish





static func prewarm() -> void :
	garnish()
	StructureMat.tent_canvas("camo", true)

	reset_fire()






static func material(style: int, faction: int, ghost: = false) -> ShaderMaterial:
	var id: = "%s:%d:%d:%d" % [style_key(style), faction, int(ghost), int(StructureMat.winter)]
	var have: ShaderMaterial = _cache.get(id)
	if have != null:
		return have
	var m: = make(style_key(style), faction, ghost)

	m.set_shader_parameter("net_parts", true)




	var laid = m.get_shader_parameter("snow")
	if laid != null:
		m.set_shader_parameter("snow", float(laid) * 0.3)
	_cache[id] = m
	return m





static func make(key: String, faction: int, ghost: = false) -> ShaderMaterial:
	var m: = StructureMat.tent_canvas("camo", true)
	if ghost:
		m.shader = GHOST_SHADER


		m.render_priority = 0
	paint(m, key, faction)
	m.set_shader_parameter("panel_metres", 1.3)
	m.set_shader_parameter("wind_amp", 0.1)
	m.set_shader_parameter("wind_metres", 1.5)
	m.set_shader_parameter("hem_height", 0.0)
	m.set_shader_parameter("bleach", 0.08)
	m.set_shader_parameter("seam", 0.08)
	m.set_shader_parameter("camo", true)
	m.set_shader_parameter("net_metres", 0.19)


	m.set_shader_parameter("men_see", 0.75)

	m.set_shader_parameter("billow", BILLOW if blast_on else 0.0)
	if _made.size() > 255:
		var keep: Array[WeakRef] = []
		for w in _made:
			if w.get_ref() != null:
				keep.append(w)
		_made = keep
	_made.append(weakref(m))
	var d: = Weather.dir()
	if d != Vector2.ZERO:
		m.set_shader_parameter("wind_dir", d)
	m.set_meta("no_tangents", true)
	return m




static func paint(m: ShaderMaterial, key: String, faction: int) -> void :
	var pal: Dictionary = PALETTE.get(key, PALETTE["grass"])
	var look: Dictionary = FACTION_LOOK.get(faction, FACTION_LOOK[0])
	var tint: Color = look.tint
	for k: String in pal:
		var c: Color = pal[k]
		if k.begins_with("camo_") or k.begins_with("albedo"):
			c = Color(c.r * tint.r, c.g * tint.g, c.b * tint.b)
		m.set_shader_parameter(k, c)
	var sl: Dictionary = STYLE_LOOK.get(key, STYLE_LOOK["grass"])
	m.set_shader_parameter("camo_metres", float(look.camo_metres) * float(sl.camo_scale))
	m.set_shader_parameter("net_open", float(look.net_open))
	m.set_shader_parameter("scrim_share", maxf(float(look.scrim), float(sl.get("scrim_share", 0.0))))
	m.set_shader_parameter("leaf_vary", float(sl.leaf_vary))
	m.set_shader_parameter("relief", float(sl.relief))
	m.set_shader_parameter("camo_warp", float(sl.camo_warp))
	m.set_shader_parameter("under_cover", float(sl.under_cover))
	m.set_shader_parameter("under_shade", float(sl.under_shade))
	m.set_shader_parameter("hole_keep", float(sl.hole_keep))
	var g: = garnish()
	if g != null:
		m.set_shader_parameter("garnish_tex", g)
		m.set_shader_parameter("garnish_on", true)




static func camo_scale(key: String) -> float:
	return float((STYLE_LOOK.get(key, STYLE_LOOK["grass"]) as Dictionary).camo_scale)



static func clear_cache() -> void :
	_cache.clear()















static func blast(game: Node, at: Vector3, reach: float) -> bool:
	if not blast_on or reach <= 0.0 or game == null:
		return false
	if not TunnelNet.same_storey(at, Vector3(at.x, 0.0, at.z)):
		return false
	if not _net_near(game, at, reach):
		return false
	var now: = TreeBlast.now()
	for sl in TreeBlast._slots:
		var v: Vector4 = sl
		if absf(v.z - now) < 0.05 and absf(v.x - at.x) < 0.5 and absf(v.y - at.z) < 0.5:
			shared += 1
			return true
	TreeBlast.claim(at, reach)
	claims += 1
	return true



static func _net_near(game: Node, at: Vector3, reach: float) -> bool:
	var tr = game.get("trench")
	if tr != null and tr.has_method("nets_near") and tr.nets_near(at, reach):
		return true
	var flat: = Vector2(at.x, at.z)
	var sup = game.get("supply")
	if sup != null:

		for f in sup.fobs:
			if is_instance_valid(f) and flat.distance_to(Vector2(f.global_position.x, 
					f.global_position.z)) < reach + 16.0:
				return true
		for fac in sup.facilities:
			if is_instance_valid(fac) and flat.distance_to(Vector2(fac.global_position.x, 
					fac.global_position.z)) < reach + 20.0:
				return true
	var pits = game.get("pits")
	if pits != null:
		for p in pits:
			if is_instance_valid(p) and bool(p.get("netted")) and flat.distance_to(
					Vector2(p.global_position.x, p.global_position.z)) < reach + 8.0:
				return true


	var bks = game.get("bunkers")
	if bks != null:
		for b in bks:
			if is_instance_valid(b) and bool(b.get("built")) and not bool(b.get("fallen"))\
			and int(b.get("stage")) < 2 and flat.distance_to(
					Vector2(b.global_position.x, b.global_position.z)) < reach + 4.0:
				return true
	return false





static func set_blast(on: bool) -> void :
	blast_on = on
	var b: = BILLOW if on else 0.0
	for k in _cache:
		(_cache[k] as ShaderMaterial).set_shader_parameter("billow", b)
	var keep: Array[WeakRef] = []
	for w in _made:
		var m = w.get_ref()
		if m != null:
			(m as ShaderMaterial).set_shader_parameter("billow", b)
			keep.append(w)
	_made = keep


















static var fire_on: = not UserArgs.args.has("--nonetfire")


const FIRE_MUZZLE: = 1.3
const FIRE_HEAVY: = 2.5

const FIRE_SLOTS: = 4


const FIRE_HOLD: = 0.24
const FIRE_TAIL: = 0.9

const FIRE_ASK: = 0.5

const FIRE_MOVE: = 0.3


static var _fire: = PackedVector4Array()
static var _fire_by: = PackedInt64Array()
static var _fire_ask: = {}

static var fire_rounds: = 0
static var fire_claims: = 0
static var fire_pushes: = 0






static func fire(game: Node, shooter: Node, at: Vector3, muzzle: float) -> void :
	if not fire_on or muzzle < FIRE_MUZZLE or game == null or shooter == null:
		return
	var tr = game.get("trench")
	if tr == null or tr.netting.is_empty():
		return
	var now: = TreeBlast.now()
	var id: = shooter.get_instance_id()
	var ask: Vector2 = _fire_ask.get(id, Vector2(-1000000000.0, 0.0))
	if now - ask.x > FIRE_ASK or now < ask.x:
		if _fire_ask.size() > 256:
			_fire_ask.clear()
		ask = Vector2(now, 1.0 if tr.under_net((shooter as Node3D).global_position)
			!= TrenchNet.NONE else 0.0)
		_fire_ask[id] = ask
	if ask.y < 0.5:
		return
	fire_rounds += 1
	_claim_fire(id, at, now, muzzle >= FIRE_HEAVY)


static func _claim_fire(id: int, at: Vector3, now: float, heavy: bool) -> void :
	if _fire.size() != FIRE_SLOTS:
		reset_fire()
	var slot: = -1
	for i in FIRE_SLOTS:
		if _fire_by[i] == id and _fire[i].w + FIRE_TAIL > now:
			slot = i
			break
	if slot >= 0:
		var f: = _fire[slot]
		var moved: = Vector2(f.x - at.x, f.y - at.z).length_squared() > FIRE_MOVE * FIRE_MOVE

		if f.w - now > FIRE_HOLD * 0.5 and not moved:
			return


		var p: = Vector2(at.x, at.z) if moved else Vector2(f.x, f.y)
		_fire[slot] = Vector4(p.x, p.y, f.z, now + FIRE_HOLD)
	else:

		var soonest: = INF
		for i in FIRE_SLOTS:
			if _fire[i].w + FIRE_TAIL <= now:
				slot = i
				break
			if _fire[i].w < soonest:
				soonest = _fire[i].w
				slot = i
		_fire[slot] = Vector4(at.x, at.z, - now if heavy else now, now + FIRE_HOLD)
		_fire_by[slot] = id
		fire_claims += 1
	var live: = 0.0
	for i in FIRE_SLOTS:
		live = maxf(live, _fire[i].w + FIRE_TAIL)
	RenderingServer.global_shader_parameter_set(&"net_fire", 
		Projection(_fire[0], _fire[1], _fire[2], _fire[3]))
	RenderingServer.global_shader_parameter_set(&"net_fire_live", live)
	fire_pushes += 1



static func reset_fire() -> void :
	_fire.resize(FIRE_SLOTS)
	_fire.fill(Vector4.ZERO)
	_fire_by.resize(FIRE_SLOTS)
	_fire_by.fill(0)
	_fire_ask.clear()
	RenderingServer.global_shader_parameter_set(&"net_fire", 
		Projection(Vector4.ZERO, Vector4.ZERO, Vector4.ZERO, Vector4.ZERO))
	RenderingServer.global_shader_parameter_set(&"net_fire_live", 0.0)



static func fire_live() -> bool:
	var now: = TreeBlast.now()
	for f in _fire:
		if f.w + FIRE_TAIL > now:
			return true
	return false







static func profile_y(x: float, hw: float, o: Dictionary) -> float:
	return P.profile_y(x, hw, o)



static func reach_out(x: float, o: Dictionary) -> float:
	return P.reach_out(x, o)




static func y_at(x: float, hw: float, t: float, o: Dictionary) -> float:
	return P.y_at(x, hw, t, o)



static func h01(a: int, b: int, c: int) -> float:
	return P.h01(a, b, c)






class P:
	static func profile_y(x: float, hw: float, o: Dictionary) -> float:
		var lift: = bool(o.get("lift", false))
		var ridge: = float(o.get("ridge", LIFT_RIDGE if lift else RIDGE))
		var front: = float(o.get("front", 0.0))
		var is_front: = front != 0.0 and signf(x) == signf(front)
		var eave: float
		if is_front:
			eave = float(o.get("eave_front", LIFT_EAVE_FRONT if lift else EAVE_FRONT))
		else:
			eave = float(o.get("eave", LIFT_EAVE if lift else EAVE))
		var xs: = absf(x)
		if xs <= hw:
			var t: = xs / maxf(hw, 0.01)
			return eave + (ridge - eave) * (1.0 - pow(t, 1.6))
		if lift:

			var t: = clampf((xs - hw) / LIFT_HEM_OUT, 0.0, 1.0)
			return eave - LIFT_HEM_DROP * t
		if is_front:
			var t: = clampf((xs - hw) / SKIRT_OUT, 0.0, 1.0)
			return lerpf(eave, float(o.get("skirt", SKIRT)), t)
		var po: = float(o.get("peg_out", PEG_OUT))
		var t: = clampf((xs - hw) / maxf(po, 0.01), 0.0, 1.0)
		return eave * pow(1.0 - t, 1.4)

	static func reach_out(x: float, o: Dictionary) -> float:
		if bool(o.get("lift", false)):
			return LIFT_HEM_OUT
		var front: = float(o.get("front", 0.0))
		if front != 0.0 and signf(x) == signf(front):
			return SKIRT_OUT
		return float(o.get("peg_out", PEG_OUT))

	static func y_at(x: float, hw: float, t: float, o: Dictionary) -> float:
		return profile_y(x, hw, o) - float(o.get("sag", SAG)) * sin(PI * clampf(t, 0.0, 1.0))\
		* sag_weight(x, hw, o)

	static func sag_weight(x: float, hw: float, o: Dictionary) -> float:
		var xs: = absf(x)
		if xs <= hw:
			return lerpf(1.0, LIFT_EAVE_SAG if bool(o.get("lift", false)) else 0.55, 
				pow(xs / maxf(hw, 0.01), 1.3))
		var front: = float(o.get("front", 0.0))
		if bool(o.get("lift", false)):
			return LIFT_EAVE_SAG
		if front != 0.0 and signf(x) == signf(front):
			return 0.5
		return 0.55 * (1.0 - clampf((xs - hw) / maxf(reach_out(x, o), 0.01), 0.0, 1.0))



	static func _torn_band(r: int, ss: PackedFloat32Array, sec_of: PackedInt32Array, 
			secs: PackedFloat32Array, torn: PackedByteArray, length: float) -> bool:
		if r < 0 or r + 1 >= ss.size():
			return false
		var sm: = (ss[r] + ss[r + 1]) * 0.5
		if sm < 0.0 or sm > length:
			return false
		var si: = sec_of[r]
		return si < torn.size() and si < secs.size() - 1 and torn[si] != 0

	static func h01(a: int, b: int, c: int) -> float:
		var x: = (a * 73856093) ^ (b * 19349663) ^ (c * 83492791)
		x = (x ^ (x >> 13)) * 1274126177
		x = x ^ (x >> 16)
		return float(x & 65535) / 65535.0






















static func sheet(spine: PackedVector3Array, half_w: PackedFloat32Array, 
		o: Dictionary = {}) -> ArrayMesh:
	var b: = Build.new()
	b.build(spine, half_w, o)
	return b.commit()








static func canopy(xform: Transform3D, size: Vector2, ridge_h: float, 
		o: Dictionary = {}) -> ArrayMesh:
	var oo: = o.duplicate()
	oo["ridge"] = ridge_h
	if not oo.has("eave"):
		oo["eave"] = ridge_h * 0.74
	if not oo.has("eave_front"):
		oo["eave_front"] = oo["eave"]
	if not oo.has("front"):
		oo["front"] = 0.0
	var n: = maxi(int(oo.get("stations", 2)), 1)
	var secs: = PackedFloat32Array()
	for i in n + 1:
		secs.append(size.x * float(i) / float(n))
	if not oo.has("sections"):
		oo["sections"] = secs
	var open: = int(oo.get("open_end", 0))
	if open > 0:
		oo["drape_end"] = false
	elif open < 0:
		oo["drape_start"] = false
	var spine: = PackedVector3Array()
	var hw: = PackedFloat32Array()
	var steps: = maxi(int(ceil(size.x / ROW)), 1)
	for i in steps + 1:
		var x: = - size.x * 0.5 + size.x * float(i) / float(steps)
		spine.append(xform * Vector3(x, 0.0, 0.0))
		hw.append(size.y * 0.5)

	oo["up"] = xform.basis.y.normalized()
	return sheet(spine, hw, oo)




class Build:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var c: = PackedColorArray()
	var uv: = PackedVector2Array()
	var idx: = PackedInt32Array()
	var lo: = Vector3(INF, INF, INF)
	var hi: = Vector3( - INF, - INF, - INF)
	var up: = Vector3.UP
	var seed: = 0
	var extras: = 1.0

	func vert(p: Vector3, nr: Vector3, col: Color, t: Vector2) -> int:
		v.append(p)
		n.append(nr)
		c.append(col)
		uv.append(t)
		lo = lo.min(p)
		hi = hi.max(p)
		return v.size() - 1



	func tri(a: int, b: int, d: int, out: Vector3) -> void :
		var cr: = (v[b] - v[a]).cross(v[d] - v[a])
		idx.append(a)
		if cr.dot(out) > 0.0:
			idx.append(d)
			idx.append(b)
		else:
			idx.append(b)
			idx.append(d)

	func quad(a: int, b: int, d: int, e: int, out: Vector3) -> void :

		tri(a, b, d, out)
		tri(a, d, e, out)

	func commit() -> ArrayMesh:
		var m: = ArrayMesh.new()
		if idx.is_empty():
			return m
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays())
		m.custom_aabb = aabb()
		return m




	func arrays() -> Array:
		if idx.is_empty():
			return []
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = n
		arr[Mesh.ARRAY_COLOR] = c
		arr[Mesh.ARRAY_TEX_UV] = uv
		arr[Mesh.ARRAY_INDEX] = idx
		return arr



	func aabb() -> AABB:
		return AABB(lo, hi - lo).grow(AABB_GROW)




	func rod(a: Vector3, b: Vector3, r: float, part: float, sides: int, 
			col_b: = 0.5, slack: = 0.0) -> void :
		var ax: = b - a
		if ax.length_squared() < 1e-06:
			return
		var d: = ax.normalized()
		var s: = (Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).cross(d).normalized()
		var t: = d.cross(s)
		var base: = v.size()
		for i in sides:
			var ang: = TAU * float(i) / float(sides)
			var o: = s * cos(ang) + t * sin(ang)
			vert(a + o * r, o, Color(slack * 0.3, part, col_b, 0.0), Vector2(float(i) * r, 0.0))
			vert(b + o * r, o, Color(slack, part, col_b, 0.0), Vector2(float(i) * r, ax.length()))
		for i in sides:
			var j: = (i + 1) % sides
			var o: = (v[base + i * 2] - a).normalized() + (v[base + j * 2] - a).normalized()
			quad(base + i * 2, base + j * 2, base + j * 2 + 1, base + i * 2 + 1, o)


	func cap(top: Vector3, r: float, col_b: float) -> void :
		var sides: = 8
		var h: = 0.026
		var centre: = vert(top, up, Color(0.0, PART_CAP, col_b, 0.0), Vector2.ZERO)
		var ring: = v.size()
		for i in sides:
			var ang: = TAU * float(i) / float(sides)
			var o: = Vector3(cos(ang), 0.0, sin(ang)) * r
			vert(top + o - up * 0.01, (up * 0.6 + o.normalized()).normalized(), 
				Color(0.0, PART_CAP, col_b, 0.0), Vector2(o.x, o.z))
			vert(top + o - up * h, o.normalized(), Color(0.0, PART_CAP, col_b, 0.0), 
				Vector2(o.x, o.z))
		for i in sides:
			var j: = (i + 1) % sides
			tri(centre, ring + i * 2, ring + j * 2, up)
			var o: = v[ring + i * 2] + v[ring + j * 2] - top * 2.0
			quad(ring + i * 2, ring + j * 2, ring + j * 2 + 1, ring + i * 2 + 1, o)


	func cord(a: Vector3, b: Vector3, col_b: float) -> void :
		var d: = b - a
		if d.length_squared() < 1e-06:
			return
		var dn: = d.normalized()
		var s1: = dn.cross(up).normalized()
		if s1.length_squared() < 0.5:
			s1 = Vector3.RIGHT
		var s2: = dn.cross(s1).normalized()
		for s: Vector3 in [s1, s2]:
			var w: = s * CORD_W * 0.5
			var nr: = dn.cross(s).normalized()
			if nr.dot(up) < 0.0:
				nr = - nr
			var col: = Color(0.15, PART_CORD, col_b, 0.0)
			var i0: = vert(a - w, nr, col, Vector2(0.0, 0.0))
			var i1: = vert(a + w, nr, col, Vector2(CORD_W, 0.0))
			var i2: = vert(b + w, nr, Color(0.35, PART_CORD, col_b, 0.0), Vector2(CORD_W, d.length()))
			var i3: = vert(b - w, nr, Color(0.35, PART_CORD, col_b, 0.0), Vector2(0.0, d.length()))
			quad(i0, i1, i2, i3, nr)


	func peg(p: Vector3, pull: Vector3, col_b: float) -> void :
		var lean: = pull.normalized() * 0.05 if pull.length_squared() > 1e-06 else Vector3.ZERO
		rod(p - up * 0.05, p + up * 0.11 + lean, 0.012, PART_PEG, 4, col_b)



	func strip(pts: PackedVector3Array, w: float, col_b: float, scorch: float, 
			side: Vector3) -> void :
		var base: = v.size()
		var vv: = 0.0
		for i in pts.size():
			if i > 0:
				vv += pts[i].distance_to(pts[i - 1])
			var d: = (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
			var nr: = d.cross(side).normalized()
			if nr.dot(up) < 0.0:
				nr = - nr
			var taper: = lerpf(1.0, 0.55, float(i) / float(maxi(pts.size() - 1, 1)))
			var slack: = clampf(0.35 + float(i) * 0.3, 0.0, 1.0)
			var col: = Color(slack, PART_TAIL, col_b, 
				scorch * (0.35 + 0.65 * float(i) / float(maxi(pts.size() - 1, 1))))
			vert(pts[i] - side * w * 0.5 * taper, nr, col, Vector2(0.0, vv))
			vert(pts[i] + side * w * 0.5 * taper, nr, col, Vector2(w, vv))
		for i in pts.size() - 1:
			var a: = base + i * 2
			var nr: = n[a]
			quad(a, a + 1, a + 3, a + 2, nr)



	func build(spine: PackedVector3Array, half_w: PackedFloat32Array, o: Dictionary) -> void :
		if spine.size() < 2:
			return
		up = o.get("up", Vector3.UP)
		seed = int(o.get("seed", 0))
		extras = clampf(float(o.get("extras", 1.0)), 0.0, 1.0)

		var arc: = PackedFloat32Array([0.0])
		for i in range(1, spine.size()):
			arc.append(arc[i - 1] + spine[i].distance_to(spine[i - 1]))
		var length: = arc[arc.size() - 1]
		if length < 0.2:
			return
		var secs: PackedFloat32Array = o.get("sections", PackedFloat32Array())
		if secs.size() < 2:
			secs = PackedFloat32Array()
			var k: = maxi(int(round(length / STATION)), 1)
			for i in k + 1:
				secs.append(length * float(i) / float(k))
		var torn: PackedByteArray = o.get("torn", PackedByteArray())
		var drape_s: = bool(o.get("drape_start", true))
		var drape_e: = bool(o.get("drape_end", true))
		var reach: = clampf(float(o.get("reach", 1.0)), 0.0, 1.0)
		var poles_up: = clampf(float(o.get("poles_up", 1.0)), 0.0, 1.0)
		var front: = float(o.get("front", 0.0))

		var lift: = bool(o.get("lift", false))



		var hem_s: = lift and not drape_s and bool(o.get("hem_start", o.get("hem_ends", false)))
		var hem_e: = lift and not drape_e and bool(o.get("hem_end", o.get("hem_ends", false)))
		var ground: Callable = o.get("ground", Callable())
		var peg_ok: Callable = o.get("peg_ok", Callable())



		var cols: Array[Vector2] = []
		var back_s: = -1.0 if front >= 0.0 else 1.0
		var po: = float(o.get("peg_out", PEG_OUT))

		if lift:
			cols.append(Vector2(back_s, LIFT_HEM_OUT * back_s))
			cols.append(Vector2(back_s, LIFT_HEM_OUT * 0.5 * back_s))
		else:
			cols.append(Vector2(back_s, po * back_s))
			cols.append(Vector2(back_s, po * 0.62 * back_s))
			cols.append(Vector2(back_s, po * 0.28 * back_s))
		for f in [1.0, 0.72, 0.44, 0.2, 0.0, -0.2, -0.44, -0.72, -1.0]:
			cols.append(Vector2(back_s * f, 0.0))
		if lift:
			cols.append(Vector2( - back_s, LIFT_HEM_OUT * 0.5 * - back_s))
			cols.append(Vector2( - back_s, LIFT_HEM_OUT * - back_s))
		elif front != 0.0:
			cols.append(Vector2( - back_s, SKIRT_OUT * 0.5 * - back_s))
			cols.append(Vector2( - back_s, SKIRT_OUT * - back_s))
		else:
			cols.append(Vector2( - back_s, po * 0.28 * - back_s))
			cols.append(Vector2( - back_s, po * 0.62 * - back_s))
			cols.append(Vector2( - back_s, po * - back_s))
		var nc: = cols.size()



		var ss: = PackedFloat32Array()
		var e_s: = END_OUT if drape_s else 0.0
		var e_e: = END_OUT if drape_e else 0.0
		if drape_s:
			ss.append_array([ - e_s, - e_s * 0.55, - e_s * 0.2])
		elif hem_s:
			ss.append_array([ - LIFT_HEM_OUT, - LIFT_HEM_OUT * 0.5])
		for si in secs.size() - 1:
			var a: = secs[si]
			var bb: = secs[si + 1]
			var k: = maxi(int(ceil((bb - a) / ROW)), 1)
			for j in k:
				ss.append(lerpf(a, bb, float(j) / float(k)))
		ss.append(secs[secs.size() - 1])
		if drape_e:
			ss.append_array([length + e_e * 0.2, length + e_e * 0.55, length + e_e])
		elif hem_e:
			ss.append_array([length + LIFT_HEM_OUT * 0.5, length + LIFT_HEM_OUT])
		var nr_: = ss.size()


		var sec_of: = PackedInt32Array()
		var sec_t: = PackedFloat32Array()
		for r in nr_:
			var s: = ss[r]
			var si: = 0
			while si < secs.size() - 2 and s >= secs[si + 1]:
				si += 1
			sec_of.append(si)
			var a: = secs[si]
			var bb: = secs[mini(si + 1, secs.size() - 1)]
			sec_t.append(clampf((s - a) / maxf(bb - a, 0.01), 0.0, 1.0)
				if s >= 0.0 and s <= length else 0.0)

		var frame: = Frame.new(spine, half_w, arc, up)
		var unroll: = reach * length





		var tn: = torn.size()
		var lean: = {}
		for si in mini(tn, secs.size() - 1):
			if torn[si] == 0:
				continue
			var far_whole: = si + 1 < secs.size() - 1 and (si + 1 >= tn or torn[si + 1] == 0)
			var near_whole: = si > 0 and (si - 1 >= tn or torn[si - 1] == 0)
			if far_whole and not near_whole:
				lean[si] = 1.0
			else:
				lean[si + 1] = -1.0

		var grid: = PackedInt32Array()
		grid.resize(nr_ * nc)
		var pos: = PackedVector3Array()
		pos.resize(nr_ * nc)
		var slack: = PackedFloat32Array()
		slack.resize(nr_ * nc)
		var u_of: = PackedFloat32Array()
		u_of.resize(nr_ * nc)
		for r in nr_:
			var s: = ss[r]
			var f: = frame.at(s)
			var hw: float = f.hw


			var end_k: = 1.0
			var hem_d: = 0.0
			if s < 0.0:
				if hem_s:
					hem_d = - s
				else:
					end_k = clampf(1.0 + s / maxf(e_s, 0.01), 0.0, 1.0)
			elif s > length:
				if hem_e:
					hem_d = s - length
				else:
					end_k = clampf(1.0 - (s - length) / maxf(e_e, 0.01), 0.0, 1.0)
			end_k = pow(end_k, 1.35)
			var t: = sec_t[r]
			var station: = (t < 0.001 or t > 0.999) and hem_d == 0.0
			var u_acc: = 0.0
			var prev: = Vector3.ZERO
			for ci in nc:
				var cv: Vector2 = cols[ci]
				var x: = cv.x * hw + cv.y


				var edge: = ci == 0 or ci == nc - 1
				if edge:
					x += signf(x) * (P.h01(seed, r, ci) - 0.5) * (0.07 if lift else 0.3)
				var y: = P.profile_y(x, hw, o) * end_k
				if hem_d > 0.0:

					y -= (LIFT_HEM_DROP + P.h01(seed + 131, r, ci) * 0.09) * hem_d / LIFT_HEM_OUT
				if s >= 0.0 and s <= length:
					y -= float(o.get("sag", SAG)) * sin(PI * t) * P.sag_weight(x, hw, o)
				if lift and edge:
					y -= P.h01(seed + 97, r, ci) * 0.09
				var pegged: = edge and not lift and not (front != 0.0 and signf(x) == signf(front))
				if pegged:
					var sc: = fposmod(s, PEG_EVERY) / PEG_EVERY
					y = 0.02 + 0.1 * sin(PI * sc)
				elif end_k < 0.02:
					y = 0.03

				var held: = station and absf(cv.x) > 0.98 and cv.y == 0.0
				if not pegged and not held:
					y += (P.h01(seed + 7, r, ci) - 0.5) * 0.11

				if not pegged and x * back_s > 0.0:
					for lk: int in lean:
						var dk: = absf(s - secs[lk])
						if dk < LEAN_REACH:
							y -= LEAN_DROOP * (1.0 - dk / LEAN_REACH)\
							* clampf(x * back_s / maxf(hw, 0.01), 0.0, 1.0)
				var p: Vector3 = f.p + f.side * x + up * maxf(y, 0.02)
				if hem_d >= LIFT_HEM_OUT - 0.001:

					p += f.dir * signf(s) * (P.h01(seed + 211, r, ci) - 0.5) * 0.07
				if ground.is_valid() and pegged:
					p.y = float(ground.call(Vector2(p.x, p.z))) + y
				pos[r * nc + ci] = p
				var sl: = 1.0
				if s >= 0.0 and s <= length:
					sl = clampf(sin(PI * t) * 1.25, 0.0, 1.0)
					if absf(cv.y) < 0.001:
						sl = maxf(sl, 0.25 * (1.0 - absf(cv.x)))
				else:
					sl = 0.35 * end_k
				if hem_d > 0.0:
					sl = maxf(sl, 0.7 * hem_d / LIFT_HEM_OUT + 0.25)
				if pegged:
					sl *= 0.12
				elif lift and absf(cv.y) > 0.0:
					sl = maxf(sl, 0.7 * absf(cv.y) / LIFT_HEM_OUT + 0.25)
				elif front != 0.0 and signf(x) == signf(front) and absf(cv.y) > 0.0:
					sl = maxf(sl, 0.7 * absf(cv.y) / SKIRT_OUT + 0.25)
				if held:
					sl = 0.0
				slack[r * nc + ci] = sl
				if ci > 0:
					u_acc += p.distance_to(prev)
				prev = p
				u_of[r * nc + ci] = u_acc



		var keep: = PackedByteArray()
		keep.resize(nr_)
		keep.fill(0)
		for r in nr_ - 1:
			var sm: = (ss[r] + ss[r + 1]) * 0.5



			if sm > unroll and reach < 0.999:
				continue
			var si: = sec_of[r]
			if sm >= 0.0 and sm <= length and si < tn and torn[si] != 0:
				var a: = secs[si]
				var bb: = secs[mini(si + 1, secs.size() - 1)]
				if sm > a + 0.35 and sm < bb - 0.35:
					continue
			if sm < 0.0 and tn > 0 and torn[0] != 0:
				continue
			if sm > length and tn > 0 and torn[mini(secs.size() - 2, tn - 1)] != 0:
				continue
			keep[r] = 1


		for r in range(1, nr_ - 1):
			var gap: = 0.0
			if keep[r - 1] != 0 and keep[r] == 0 and P._torn_band(r, ss, sec_of, secs, torn, length):
				gap = 1.0
			elif keep[r] != 0 and keep[r - 1] == 0 and P._torn_band(r - 1, ss, sec_of, secs, torn, length):
				gap = -1.0
			if gap == 0.0:
				continue
			var fr: = frame.at(ss[r])
			for ci in nc:
				var hh: = P.h01(seed + 89, r, ci)
				var cv: Vector2 = cols[ci]
				if absf(cv.x) > 0.99 and cv.y != 0.0:
					continue
				pos[r * nc + ci] += fr.dir * gap * hh * 0.42 - up * (0.06 + hh * hh * 0.42)
				slack[r * nc + ci] = maxf(slack[r * nc + ci], 0.6 + hh * 0.4)

		var v_acc: = PackedFloat32Array()
		v_acc.resize(nc)
		v_acc.fill(0.0)
		for r in nr_:
			var s: = ss[r]
			var lot: = P.h01(seed + 3, sec_of[r], 11)
			var used: = keep[r] != 0 or (r > 0 and keep[r - 1] != 0)
			for ci in nc:
				var p: = pos[r * nc + ci]
				if r > 0:
					v_acc[ci] += p.distance_to(pos[(r - 1) * nc + ci])
				if not used:
					grid[r * nc + ci] = -1
					continue
				var pa: = pos[maxi(r - 1, 0) * nc + ci]
				var pb: = pos[mini(r + 1, nr_ - 1) * nc + ci]
				var pc: = pos[r * nc + maxi(ci - 1, 0)]
				var pd: = pos[r * nc + mini(ci + 1, nc - 1)]
				var nn: = (pb - pa).cross(pd - pc)
				if nn.length_squared() < 1e-10:
					nn = up
				nn = nn.normalized()
				if nn.dot(up) < 0.0:
					nn = - nn
				grid[r * nc + ci] = vert(p, nn, Color(slack[r * nc + ci], PART_CLOTH, lot, 0.0), 
					Vector2(u_of[r * nc + ci], v_acc[ci]))
		for r in nr_ - 1:
			if keep[r] == 0:
				continue
			for ci in nc - 1:
				var i0: = grid[r * nc + ci]
				var i1: = grid[r * nc + ci + 1]
				var i2: = grid[(r + 1) * nc + ci + 1]
				var i3: = grid[(r + 1) * nc + ci]
				var nn: = (n[i0] + n[i1] + n[i2] + n[i3]).normalized()
				quad(i0, i1, i2, i3, nn)

		if reach < 0.999:
			var f: = frame.at(unroll)
			var bw: float = f.hw + 0.4
			var by: = P.profile_y(0.0, f.hw, o) + 0.06
			rod(f.p - f.side * bw + up * (by - 0.25), f.p + f.side * bw + up * (by - 0.25), 
				0.11, PART_TAIL, 7, 0.4)


		for k in secs.size():
			if k == 0 and not bool(o.get("poles_start", true)):
				continue
			if k == secs.size() - 1 and not bool(o.get("poles_end", true)):
				continue
			var s: = secs[k]
			if s > unroll + 0.01 and poles_up <= 0.0:
				continue
			var f: = frame.at(s)
			var hw: float = f.hw
			var lot: = P.h01(seed + 5, k, 2)
			var torn_l: = k > 0 and k - 1 < tn and torn[k - 1] != 0
			var torn_r: = k < tn and torn[k] != 0
			for side_s: float in [-1.0, 1.0]:
				var x: = side_s * hw
				var top_y: = P.profile_y(x, hw, o) - 0.035
				var foot: Vector3 = f.p + f.side * x
				if ground.is_valid():
					foot.y = float(ground.call(Vector2(foot.x, foot.z)))
				var top: = foot + up * (top_y * maxf(poles_up, 0.08))
				var leaning: = lean.has(k) and side_s == back_s
				if leaning:


					top = foot + (up * 0.7 + f.dir * float(lean[k]) * 0.62
						+ f.side * side_s * 0.14).normalized() * ((top_y - LEAN_DROOP) * 0.98)
				rod(foot - up * 0.12, top, POLE_R, PART_POLE, 6, lot)
				if not leaning and poles_up > 0.95:
					cap(top + up * 0.005, CAP_R, lot)



				var is_front: = front != 0.0 and signf(x) == signf(front)
				if extras > 0.01 and poles_up > 0.95 and not leaning:
					var guys: Array[Vector3] = []
					if is_front or lift:
						guys.append(f.side * side_s)
					if (k == 0 and not drape_s) or (k == secs.size() - 1 and not drape_e):
						guys.append(f.dir * (-1.0 if k == 0 else 1.0))
					for gd: Vector3 in guys:
						var pp: Vector3 = foot + gd * GUY_OUT\
						+ f.dir * (P.h01(seed, k, int(side_s)) - 0.5) * 0.3
						if peg_ok.is_valid():
							pp = peg_ok.call(pp)
						if ground.is_valid():
							pp.y = float(ground.call(Vector2(pp.x, pp.z)))
						cord(top - up * 0.02, pp + up * 0.08, lot)
						peg(pp, top - pp, lot)


			if poles_up > 0.95 and not (torn_l and torn_r):
				var prev_p: = Vector3.ZERO
				var broke: = torn_l or torn_r
				var nseg: = 6
				for j in nseg + 1:
					var fx: = lerpf(-1.0, 1.0, float(j) / float(nseg))
					var x: = fx * hw
					var p: Vector3 = f.p + f.side * x + up * (P.profile_y(x, hw, o) - 0.05)
					if broke and fx * back_s < 0.0:

						p = f.p + f.side * (back_s * - hw * 0.98)\
						+ up * (P.profile_y( - back_s * hw, hw, o) - 0.06)\
						+ (f.side * back_s * absf(fx) * hw * 0.55 - up * absf(fx) * 1.1)
					if j > 0:
						rod(prev_p, p, SPAR_R, PART_POLE, 4, lot)
					prev_p = p


		if extras > 0.01 and not lift:
			var step: = PEG_EVERY / maxf(extras, 0.35)
			var s: = 0.0
			var pi_: = 0
			while s <= length + 0.01:
				var f: = frame.at(s)
				var sec: = 0
				while sec < secs.size() - 2 and s >= secs[sec + 1]:
					sec += 1
				var gone: = sec < tn and torn[sec] != 0 and s > secs[sec] + 0.4\
				and s < secs[mini(sec + 1, secs.size() - 1)] - 0.4
				if not gone and s <= unroll:
					for side_s: float in [-1.0, 1.0]:
						if front != 0.0 and signf(side_s) == signf(front):
							continue
						var x: float = side_s * (f.hw + po)
						var pp: Vector3 = f.p + f.side * x
						if peg_ok.is_valid():
							pp = peg_ok.call(pp)
						if ground.is_valid():
							pp.y = float(ground.call(Vector2(pp.x, pp.z)))
						peg(pp, f.side * - side_s, P.h01(seed, pi_, 3))
				s += step
				pi_ += 1


		if extras > 0.01:
			var count: = int(length * 1.6 * extras) + 2
			for i in count:
				var s: = (float(i) + P.h01(seed + 11, i, 1)) / float(count) * length
				if s > unroll:
					continue
				var sec: = 0
				while sec < secs.size() - 2 and s >= secs[sec + 1]:
					sec += 1
				if sec < tn and torn[sec] != 0:
					continue
				var f: = frame.at(s)
				var hw: float = f.hw
				var hh: = P.h01(seed + 13, i, 2)
				var lot: = P.h01(seed + 3, sec, 11)
				var side_s: = back_s if hh < 0.55 else - back_s
				var is_front: = front != 0.0 and signf(side_s) == signf(front)


				var hangs: = is_front or lift
				var pts: = PackedVector3Array()
				var x0: float
				if lift:
					x0 = side_s * (hw + LIFT_HEM_OUT * (0.7 + hh * 0.3))
				else:
					x0 = side_s * (hw + (SKIRT_OUT if is_front else po * (0.85 + hh * 0.2)))
				var a: Vector3 = f.p + f.side * x0
				var t: = clampf(fposmod(s, STATION) / STATION, 0.0, 1.0)
				var y0: = P.y_at(x0, hw, t, o)
				a += up * maxf(y0, 0.04)
				var lng: = (0.16 + P.h01(seed + 17, i, 3) * 0.24) if lift\
				else (0.22 + P.h01(seed + 17, i, 3) * 0.32)
				var out: Vector3 = f.side * side_s
				pts.append(a)
				if hangs:

					pts.append(a + out * 0.05 - up * lng * 0.5 + f.dir * (hh - 0.5) * 0.08)
					pts.append(a + out * 0.08 - up * lng + f.dir * (hh - 0.5) * 0.14)
				else:

					var dd: Vector3 = (out + f.dir * (hh - 0.5) * 0.9).normalized()
					pts.append(a + dd * lng * 0.5 + up * 0.02)
					var tip: Vector3 = a + dd * lng
					tip.y = maxf(tip.y - y0 + 0.025, 0.025)
					if ground.is_valid():
						tip.y = float(ground.call(Vector2(tip.x, tip.z))) + 0.025
					pts.append(tip)
				strip(pts, 0.07 + P.h01(seed + 19, i, 4) * 0.08, lot, 0.0, f.dir)







		for si in tn:
			if torn[si] == 0 or si >= secs.size() - 1:
				continue
			var a: = secs[si]
			var bb: = secs[si + 1]
			var lot: = P.h01(seed + 3, si, 11)
			for end_s: float in [0.0, 1.0]:
				var edge_s: = a + 0.35 if end_s == 0.0 else bb - 0.35
				var whole: = (si > 0 and (si - 1 >= tn or torn[si - 1] == 0)) if end_s == 0.0\
				else (si + 1 < secs.size() - 1 and (si + 1 >= tn or torn[si + 1] == 0))
				if not whole:
					continue
				var f: = frame.at(edge_s)
				var hw: float = f.hw
				var into: Vector3 = f.dir * (1.0 if end_s == 0.0 else -1.0)
				var count: = 7 + int(P.h01(seed + 23, si, int(end_s)) * 6.0)
				for i in count:
					var key: = si * 13 + i + int(end_s) * 7
					var fx: = lerpf(-1.0, 1.0, P.h01(seed + 29, key, 0))
					var x: = fx * hw
					var kind: = P.h01(seed + 47, key, 1)
					var lng: float
					var w: float
					if kind < 0.55:
						lng = 0.35 + P.h01(seed + 31, key, 2) * 0.95
						w = 0.04 + P.h01(seed + 37, key, 3) * 0.07
					elif kind < 0.85:
						lng = 0.2 + P.h01(seed + 31, key, 2) * 0.45
						w = 0.18 + P.h01(seed + 37, key, 3) * 0.24
					else:
						lng = 0.1 + P.h01(seed + 31, key, 2) * 0.15
						w = 0.07 + P.h01(seed + 37, key, 3) * 0.08
					var top: Vector3 = f.p + f.side * x + into * (0.05 + P.h01(seed + 53, key, 4) * 0.3)\
					+ up * (P.y_at(x, hw, 0.08, o) - 0.12 - P.h01(seed + 59, key, 5) * 0.2)

					var turn: = (P.h01(seed + 61, key, 6) - 0.5) * 1.8
					var flat: Vector3 = (f.side * cos(turn) + f.dir * sin(turn)).normalized()
					var pts: = PackedVector3Array([top])
					var sway: = Vector3.ZERO
					var segs: = 4
					for j in range(1, segs + 1):
						var tj: = float(j) / float(segs)
						sway += f.side * (P.h01(seed + 67, key, 10 + j) - 0.5) * 0.1\
						+ into * (P.h01(seed + 71, key, 20 + j) - 0.35) * 0.08
						pts.append(top + sway - up * lng * tj)
					strip(pts, w, lot, 0.45 + P.h01(seed + 41, key, 7) * 0.55, flat)
			var fm: = frame.at((a + bb) * 0.5)


			var hang: = frame.at(lerpf(a, bb, 0.3 + P.h01(seed, si, 81) * 0.4))
			var eave_x: float = back_s * hang.hw * 0.92
			var e0: Vector3 = hang.p + hang.side * eave_x + up * (P.profile_y(eave_x, hang.hw, o) - 0.06)
			var inward: Vector3 = hang.side * - back_s
			strip(PackedVector3Array([e0, 
				e0 + inward * 0.22 - up * 0.35, 
				e0 + inward * 0.3 - up * 0.75 + hang.dir * 0.08, 
				e0 + inward * 0.26 - up * 1.1 - hang.dir * 0.05]), 
				0.9 + P.h01(seed, si, 83) * 0.6, lot, 0.7, hang.dir)

			var flo: Vector3 = fm.p + fm.side * (P.h01(seed, si, 77) - 0.5) * fm.hw * 0.8 - up * 1.12
			strip(PackedVector3Array([flo, flo + fm.dir * 0.45 + up * 0.03, 
				flo + fm.dir * 0.85 + fm.side * 0.2]), 0.42, lot, 0.8, fm.side)




class Frame:
	var spine: PackedVector3Array
	var hws: PackedFloat32Array
	var arc: PackedFloat32Array
	var up: = Vector3.UP

	func _init(sp: PackedVector3Array, hw: PackedFloat32Array, a: PackedFloat32Array, 
			u: Vector3) -> void :
		spine = sp
		hws = hw
		arc = a
		up = u

	func at(s: float) -> Dictionary:
		var n: = spine.size()
		var i: = 0

		var lo: = 0
		var hi: = n - 1
		while hi - lo > 1:
			var mid: = (lo + hi) >> 1
			if arc[mid] <= s:
				lo = mid
			else:
				hi = mid
		i = lo
		var j: = mini(i + 1, n - 1)
		var seg: = arc[j] - arc[i]
		var t: = (s - arc[i]) / seg if seg > 1e-06 else 0.0
		var p: = spine[i].lerp(spine[j], clampf(t, 0.0, 1.0))

		var d: = (spine[j] - spine[i])
		if d.length_squared() < 1e-09:
			d = Vector3.RIGHT
		d = (d - up * d.dot(up)).normalized()

		var i0: = maxi(i - 1, 0)
		var j1: = mini(j + 1, n - 1)
		var dt: = (spine[j1] - spine[i0])
		dt = (dt - up * dt.dot(up))
		if dt.length_squared() > 1e-06:
			d = dt.normalized()
		if s < 0.0:
			p = spine[0] + d * s
		elif s > arc[n - 1]:
			p = spine[n - 1] + d * (s - arc[n - 1])
		var hw: = lerpf(hws[mini(i, hws.size() - 1)], hws[mini(j, hws.size() - 1)], clampf(t, 0.0, 1.0))\
		if hws.size() > 0 else 1.0
		var side: = d.cross(up).normalized()

		return {"p": p, "dir": d, "side": side, "hw": hw}
