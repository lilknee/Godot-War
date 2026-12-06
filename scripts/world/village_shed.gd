class_name VillageShed
extends RefCounted








































static var on: bool = not UserArgs.args.has("--oldshed")


static var finish: bool = not UserArgs.args.has("--oldshedfinish")

const BARN: = preload("res://scripts/world/barn.gd")
const VROOF: = preload("res://scripts/world/village_roof.gd")
const WOOD_SHADER: = preload("res://shaders/vh_shed_wood.gdshader")
const DIR: = "res://Assets/Village/Barn/"


const WOODS: = [["barn_boards_grey", 0.56], ["barn_boards_brown", 0.34], ["barn_boards_tar", 0.1]]

const DOORS: = ["barn_door_grey", "barn_door_paint"]

const ROOFS: = [["asbestos", 0.36], ["zinc_old", 0.24], ["iron", 0.26], ["profile", 0.14]]

const MEAN: = {
	"barn_boards_grey": Color(0.273, 0.266, 0.247), 
	"barn_boards_brown": Color(0.381, 0.331, 0.276), 
	"barn_boards_tar": Color(0.099, 0.105, 0.123), 
}

const T: = 0.024
const BACK: = 0.05

const Y_REF: = 3.2



const FLOOR_SHADE: = 0.3
const INSIDE_SHADE: = 0.3
const RAIL_SHADE: = 0.42

const FLOOR_Y: = 0.035

const SILL_H: = 0.15
const SILL_IN: = 0.095


const RAIL_D: = 0.05
const RAIL_H: = 0.09
const RAIL_END: = 0.1

const TRIM_W: = 0.1

const SHELTER: = 0.0



static var built: = 0
static var boards: = 0
static var missing: = 0
static var broken: = 0
static var holes: = 0
static var rails: = 0
static var frames: = 0
static var headers: = 0
static var torn: = 0


static var _lean: = Vector2.ZERO
static var _lean_h: = 2.4
static var _base: = Vector2.ZERO



static func deal(c: Vector2) -> Dictionary:
	var r: = RandomNumberGenerator.new()
	r.seed = hash([int(round(c.x * 100.0)), int(round(c.y * 100.0)), 24272])
	var wi: = _weighted(r, WOODS)
	var ri: = _weighted(r, ROOFS)
	var dmg: = r.randf_range(0.0, 0.16) if r.randf() < 0.75 else r.randf_range(0.16, 0.3)
	return {
		"rng": r, 
		"wood": String(WOODS[wi][0]), 
		"door": DOORS[r.randi() % DOORS.size()], 
		"roof": String(ROOFS[ri][0]), 
		"lean_to": r.randf() < 0.36, 
		"lean": Vector2(r.randf_range(-1.0, 1.0), r.randf_range(-1.0, 1.0)).normalized() * r.randf_range(0.0, 0.07), 
		"damage": dmg, 
		"tint": r.randf_range(0.82, 1.12), 
		"ajar": r.randf_range(0.0, 0.75) if r.randf() < 0.55 else 0.0, 
		"boarded": r.randf() < 0.35, 
		"sag": r.randf_range(0.02, 0.09), 
	}


static func _weighted(r: RandomNumberGenerator, odds: Array) -> int:
	var total: = 0.0
	for e: Array in odds:
		total += float(e[1])
	var x: = r.randf() * total
	for i in odds.size():
		x -= float(odds[i][1])
		if x <= 0.0:
			return i
	return odds.size() - 1





static func wood_material(style: int, set_name: String) -> ShaderMaterial:
	var m: = ShaderMaterial.new()
	m.shader = WOOD_SHADER
	m.set_shader_parameter("wood_albedo", load(DIR + set_name + "_albedo.png"))
	m.set_shader_parameter("wood_nrm", load(DIR + set_name + "_nrm.png"))
	match style:
		MatchConfig.Style.SNOW:
			m.set_shader_parameter("ledge_snow", 0.9)
			m.set_shader_parameter("green", 0.18)
		MatchConfig.Style.DESERT:
			m.set_shader_parameter("dust", 0.5)
			m.set_shader_parameter("green", 0.0)
		MatchConfig.Style.GRASS:
			m.set_shader_parameter("green", 0.4)
	if Autumn.on:
		m.set_shader_parameter("green", 0.5)
	return m



static func roof_material(style: int, kind: String) -> ShaderMaterial:
	var pic: String = {"asbestos": "barn_sheet", "zinc_old": "vr_zinc_old", "iron": "barn_iron", 
		"profile": "vr_profile"}.get(kind, "barn_sheet")
	var look: = {
		"pic": pic, 
		"sheet_w": 0.95, 
		"sheet_l": 1.5 if kind != "profile" else 2.4, 
		"seed": float(hash(kind) % 997), 
		"tint": Color(0.75, 0.42, 0.3) / 0.226 * 0.25 if kind == "profile" else Color(0.95, 0.95, 0.95), 
		"vary": 0.12, 
		"renewed": 0.08, 
		"metal": 0.25 if kind in ["zinc_old", "profile"] else 0.0, 
		"moss": 0.55 if kind == "asbestos" else 0.15, 
		"grime": 0.6, 
		"snow": 0.5, 
	}
	return VROOF.material(style, look)








static func build(d, r: Rect2, c: Vector2, wh: float, face: Vector2, dp: Vector2, door_w: float, door_h: float, 
		long_x: bool, run: float, span: float, rise: float) -> Dictionary:
	var lk: = deal(c)
	var vr: RandomNumberGenerator = lk.rng
	var wood: String = lk.wood
	var info: Dictionary = BARN.SETS[wood]
	var m: float = info.m
	var joints: Array = info.joints
	var wkey: = "vsw_" + wood
	var st: SurfaceTool = d._tool(c, wkey)
	var tint: = float(lk.tint)
	var base_col: = Color(tint, tint * 0.99, tint * 0.97)
	_lean = lk.lean
	_lean_h = maxf(wh, 1.0)
	_base = c
	built += 1
	var dmg: float = lk.damage
	var lean_to: bool = lk.lean_to

	var along: = Vector2(1, 0) if long_x else Vector2(0, 1)
	var across: = Vector2(0, 1) if long_x else Vector2(1, 0)
	var half_span: = span * 0.5
	var high_side: = 1.0 if face.dot(across) >= 0.0 else -1.0
	var roof_y: = func(p: Vector2) -> float:
		var s: = (p - c).dot(across)
		if lean_to:

			var k: = clampf((s * high_side + half_span) / span, 0.0, 1.0)
			return wh - 0.25 + (rise * 0.75 + 0.25) * k
		return wh + rise * maxf(1.0 - absf(s) / half_span, 0.0)

	var cs: = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	var door_a0: = INF
	var door_a1: = - INF
	var door_wall: Array = []
	var win: = Vector2.INF
	var hw: = minf(door_w * 0.5, 2.0)
	for k in 4:
		var a: Vector2 = cs[k]
		var b: Vector2 = cs[(k + 1) % 4]
		var len: = a.distance_to(b)
		var dir: = (b - a) / maxf(len, 0.001)
		var n2: = Vector2(dir.y, - dir.x)
		if (a + b - c * 2.0).dot(n2) < 0.0:
			n2 = - n2
		var door_here: = n2.dot(face) > 0.9
		if door_here:
			var da: = (dp - a).dot(dir)
			door_a0 = da - hw
			door_a1 = da + hw
			door_wall = [a, dir, n2, len]
		var gable_end: = absf(dir.dot(across)) > 0.9
		var x: = 0.0
		while x < len - 0.005:
			var bi: = vr.randi() % (joints.size() - 1)
			var j0: float = joints[bi]
			var j1: float = joints[bi + 1]
			var bw: = (j1 - j0) * m * vr.randf_range(0.94, 1.06)
			bw = clampf(bw, 0.09, 0.32)
			if len - x - bw < 0.07:
				bw = len - x
			var gap: = 0.0 if vr.randf() < 0.78 else vr.randf_range(0.004, 0.011)
			var x0: = x
			var x1: = minf(x + bw, len)
			x = x1 + gap
			if door_here and x1 > door_a0 + 0.01 and x0 < door_a1 - 0.01:
				if finish:


					if x0 < door_a0 - 0.03:
						_piece(d, st, a, dir, n2, len, x0, door_a0, 0.12, roof_y, gable_end, vr, dmg, base_col, j0, j1, 
							m, false)
					var h0: = maxf(x0, door_a0)
					var h1: = minf(x1, door_a1)
					if h1 - h0 >= 0.03:
						_piece(d, st, a, dir, n2, len, h0, h1, door_h + 0.06, roof_y, gable_end, vr, dmg, base_col, 
							j0, j1, m, true)
					if x1 > door_a1 + 0.03:
						_piece(d, st, a, dir, n2, len, door_a1, x1, 0.12, roof_y, gable_end, vr, dmg, base_col, j0, j1, 
							m, false)
					continue

				if x0 < door_a0:
					x1 = door_a0
				elif x1 > door_a1:
					x0 = door_a1
				else:
					continue
				if x1 - x0 < 0.03:
					continue
			_piece(d, st, a, dir, n2, len, x0, x1, 0.12, roof_y, gable_end, vr, dmg, base_col, j0, j1, m, false)

		if n2.dot(face) < -0.9 and len > 2.4 and win == Vector2.INF and vr.randf() < 0.6:
			var wa: = len * vr.randf_range(0.3, 0.7)
			win = a + dir * wa
			_window(d, st, win, dir, n2, wh, bool(lk.boarded), base_col, vr, joints, m)

	var post_col: = base_col * 0.62
	post_col.a = 1.0
	for corner: Vector2 in cs:
		var inward: = (c - corner).normalized()
		var pc: = corner + inward * 0.09
		_post(d, st, pc, 0.11, 0.12, roof_y.call(pc) - 0.04, post_col, joints, m)
	if finish:

		_footing(d, st, r, base_col, joints, m)
		_rails(d, st, cs, c, wh, face, door_h, door_a0, door_a1, base_col, joints, m)
		if not door_wall.is_empty():
			_door_frame(d, st, door_wall, door_a0, door_a1, door_h, base_col, joints, m)

	_door(d, c, dp, face, door_w, door_h, String(lk.door), float(lk.ajar), base_col, vr)

	var rkey: = "vsr_" + String(lk.roof)
	_roof(d, c, r, long_x, along, across, run, span, rise, wh, lean_to, high_side, float(lk.sag), dmg, rkey, st, 
		post_col, joints, m, vr)
	_lean = Vector2.ZERO
	var mean: Color = MEAN.get(wood, Color(0.3, 0.28, 0.25))
	return {"wall": Color(mean.r * tint * 1.6, mean.g * tint * 1.6, mean.b * tint * 1.6), "roof_key": rkey, 
		"window": win, "wood_key": wkey}





static func _piece(d, st: SurfaceTool, a: Vector2, dir: Vector2, n2: Vector2, len: float, x0: float, x1: float, 
		y_lo: float, roof_y: Callable, gable_end: bool, vr: RandomNumberGenerator, dmg: float, base_col: Color, 
		j0: float, j1: float, m: float, whole: bool) -> void :
	var pa: = a + dir * x0
	var pb: = a + dir * x1


	var ya: float = roof_y.call(pa) - 0.05
	var yb: float = roof_y.call(pb) - 0.05
	if not gable_end:
		var uneven: = vr.randf_range(-0.045, 0.03)
		ya += uneven
		yb += uneven + vr.randf_range(-0.012, 0.012)
	var corner: = x0 < 0.05 or x1 > len - 0.05
	var holed: = false
	var snapped: = false
	if not whole and not corner and vr.randf() < dmg * 0.55:

		missing += 1
		holed = true
	elif not whole and not corner and vr.randf() < dmg:

		var keep: = vr.randf_range(0.35, 0.8)
		var lo: = minf(ya, yb) * keep
		ya = lo + vr.randf_range(-0.14, 0.14)
		yb = lo + vr.randf_range(-0.14, 0.14)
		ya = maxf(ya, 0.25)
		yb = maxf(yb, 0.25)
		broken += 1
		snapped = true
	var shade: = base_col * (1.0 + vr.randf_range(-0.12, 0.1))
	shade.a = 1.0
	var u0: = j0 + (j1 - j0) * 0.02
	var u1: = j1 - (j1 - j0) * 0.02
	var v0: = vr.randf()

	if holed or minf(ya, yb) < y_lo + 0.04:
		return
	_board(d, st, pa, pb, n2, y_lo, ya, yb, u0, u1, v0, m, shade, finish and not snapped)
	boards += 1
	if whole:
		headers += 1

	var back: = shade * 0.42
	back.a = 1.0
	var ba: = pa - n2 * BACK
	var bb: = pb - n2 * BACK
	var top: = minf(ya, yb) - 0.02
	_quad(d, st, _p(ba, y_lo), _p(bb, y_lo), _p(bb, top), _p(ba, top), 
		Vector2(u0, v0 + (Y_REF - y_lo) / m), Vector2(u1, v0 + (Y_REF - y_lo) / m), 
		Vector2(u1, v0 + (Y_REF - minf(ya, yb)) / m), Vector2(u0, v0 + (Y_REF - minf(ya, yb)) / m), _v3(n2), back)



static func _p(q: Vector2, y: float) -> Vector3:
	var k: = clampf(y / _lean_h, 0.0, 1.4)
	return Vector3(q.x + _lean.x * k, y, q.y + _lean.y * k)


static func _v3(n2: Vector2) -> Vector3:
	return Vector3(n2.x, 0.0, n2.y)


static func _quad(d, st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, e: Vector3, ua: Vector2, ub: Vector2, 
		uc: Vector2, ue: Vector2, n: Vector3, col: Color) -> void :
	d._quad_uv(st, a, b, c, e, ua, ub, uc, ue, n, col)





static func _board(d, st: SurfaceTool, pa: Vector2, pb: Vector2, n2: Vector2, y0: float, ya: float, yb: float, 
		u0: float, u1: float, v0: float, m: float, col: Color, sheltered: = false) -> void :
	var out: = n2 * 0.012
	var inn: = n2 * (0.012 - T)
	var n3: = _v3(n2)
	var va0: = v0 + (Y_REF - y0) / m
	var vaa: = v0 + (Y_REF - ya) / m
	var vbb: = v0 + (Y_REF - yb) / m

	_quad(d, st, _p(pa + out, y0), _p(pb + out, y0), _p(pb + out, yb), _p(pa + out, ya), 
		Vector2(u0, va0), Vector2(u1, va0), Vector2(u1, vbb), Vector2(u0, vaa), n3, col)
	var dark: = col * (INSIDE_SHADE if finish else 0.5)
	dark.a = 1.0
	_quad(d, st, _p(pa + inn, y0), _p(pb + inn, y0), _p(pb + inn, yb), _p(pa + inn, ya), 
		Vector2(u0, va0), Vector2(u1, va0), Vector2(u1, vbb), Vector2(u0, vaa), - n3, dark)

	var top_col: = col
	if sheltered:
		top_col.a = SHELTER
	var du: = (u1 - u0) * 0.1
	_quad(d, st, _p(pa + inn, ya), _p(pb + inn, yb), _p(pb + out, yb), _p(pa + out, ya), 
		Vector2(u0, vaa), Vector2(u1, vbb), Vector2(u1, vbb + 0.01), Vector2(u0, vaa + 0.01), Vector3.UP, top_col)
	var dir: = _v3((pb - pa).normalized())
	_quad(d, st, _p(pa + inn, y0), _p(pa + out, y0), _p(pa + out, ya), _p(pa + inn, ya), 
		Vector2(u0, va0), Vector2(u0 + du, va0), Vector2(u0 + du, vaa), Vector2(u0, vaa), - dir, col * 0.8)
	_quad(d, st, _p(pb + out, y0), _p(pb + inn, y0), _p(pb + inn, yb), _p(pb + out, yb), 
		Vector2(u1 - du, va0), Vector2(u1, va0), Vector2(u1, vbb), Vector2(u1 - du, vbb), dir, col * 0.8)



static func _post(d, st: SurfaceTool, q: Vector2, w: float, y0: float, y1: float, col: Color, joints: Array, 
		m: float) -> void :
	var h: = w * 0.5
	var u0: float = joints[0]
	var u1: float = joints[1]
	for side in 4:
		var n2: Vector2 = [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)][side]
		var t2: = Vector2( - n2.y, n2.x)
		var a: = q + n2 * h - t2 * h
		var b: = q + n2 * h + t2 * h
		var va: = (Y_REF - y0) / m
		var vb: = (Y_REF - y1) / m
		_quad(d, st, _p(a, y0), _p(b, y0), _p(b, y1), _p(a, y1), Vector2(u0, va), Vector2(u1, va), Vector2(u1, vb), 
			Vector2(u0, vb), _v3(n2), col)



static func _beam(d, st: SurfaceTool, a: Vector3, b: Vector3, w: float, h: float, col: Color, joints: Array, 
		m: float) -> void :
	var ax: = b - a
	var len: = ax.length()
	if len < 0.01:
		return
	var z: = ax / len
	var up: = Vector3.UP if absf(z.y) < 0.9 else Vector3.RIGHT
	var x: = up.cross(z).normalized() * (w * 0.5)
	var y: = z.cross(x).normalized() * (h * 0.5)
	var u0: float = joints[0]
	var u1: float = joints[1]
	var ul: = len / m
	var faces: = [[x, y], [y, - x], [ - x, - y], [ - y, x]]
	for f: Array in faces:
		var o: Vector3 = f[0]
		var s: Vector3 = f[1]
		var nrm: = o.normalized()
		d._quad_uv(st, a + o - s, b + o - s, b + o + s, a + o + s, Vector2(u0, 0.0), Vector2(u0, ul), 
			Vector2(u1, ul), Vector2(u1, 0.0), nrm, col)






static func _timber(d, st: SurfaceTool, a: Vector2, dir: Vector2, n2: Vector2, x0: float, x1: float, d0: float, 
		d1: float, y0: float, y1: float, col: Color, u0: float, u1: float, m: float) -> void :
	var dir3: = _v3(dir)
	var n3: = _v3(n2)
	var q: = func(x: float, e: float, y: float) -> Vector3:
		return _p(a + dir * x + n2 * e, y)
	var vs: = fposmod((a.x + a.y) * 0.31 + x0 * 0.53 + y0 * 0.29, 1.0)
	var eu: = (u1 - u0) * 0.25
	if y1 - y0 >= x1 - x0:

		var va: = vs + (Y_REF - y0) / m
		var vb: = vs + (Y_REF - y1) / m
		_quad(d, st, q.call(x0, d1, y0), q.call(x1, d1, y0), q.call(x1, d1, y1), q.call(x0, d1, y1), 
			Vector2(u0, va), Vector2(u1, va), Vector2(u1, vb), Vector2(u0, vb), n3, col)
		_quad(d, st, q.call(x0, d0, y0), q.call(x1, d0, y0), q.call(x1, d0, y1), q.call(x0, d0, y1), 
			Vector2(u0, va), Vector2(u1, va), Vector2(u1, vb), Vector2(u0, vb), - n3, col)
		_quad(d, st, q.call(x0, d0, y0), q.call(x0, d1, y0), q.call(x0, d1, y1), q.call(x0, d0, y1), 
			Vector2(u0, va), Vector2(u0 + eu, va), Vector2(u0 + eu, vb), Vector2(u0, vb), - dir3, col)
		_quad(d, st, q.call(x1, d0, y0), q.call(x1, d1, y0), q.call(x1, d1, y1), q.call(x1, d0, y1), 
			Vector2(u1 - eu, va), Vector2(u1, va), Vector2(u1, vb), Vector2(u1 - eu, vb), dir3, col)
		_quad(d, st, q.call(x0, d0, y1), q.call(x1, d0, y1), q.call(x1, d1, y1), q.call(x0, d1, y1), 
			Vector2(u0, vb), Vector2(u1, vb), Vector2(u1, vb + 0.02), Vector2(u0, vb + 0.02), Vector3.UP, col)
		return

	var la: = vs + x0 / m
	var lb: = vs + x1 / m
	_quad(d, st, q.call(x0, d1, y0), q.call(x1, d1, y0), q.call(x1, d1, y1), q.call(x0, d1, y1), 
		Vector2(u0, la), Vector2(u0, lb), Vector2(u1, lb), Vector2(u1, la), n3, col)
	_quad(d, st, q.call(x0, d0, y0), q.call(x1, d0, y0), q.call(x1, d0, y1), q.call(x0, d0, y1), 
		Vector2(u0, la), Vector2(u0, lb), Vector2(u1, lb), Vector2(u1, la), - n3, col)
	_quad(d, st, q.call(x0, d0, y1), q.call(x1, d0, y1), q.call(x1, d1, y1), q.call(x0, d1, y1), 
		Vector2(u0, la), Vector2(u0, lb), Vector2(u0 + eu, lb), Vector2(u0 + eu, la), Vector3.UP, col)
	_quad(d, st, q.call(x0, d0, y0), q.call(x0, d1, y0), q.call(x0, d1, y1), q.call(x0, d0, y1), 
		Vector2(u0, la), Vector2(u0 + eu, la), Vector2(u0 + eu, la + 0.02), Vector2(u0, la + 0.02), - dir3, col)
	_quad(d, st, q.call(x1, d0, y0), q.call(x1, d1, y0), q.call(x1, d1, y1), q.call(x1, d0, y1), 
		Vector2(u0, lb), Vector2(u0 + eu, lb), Vector2(u0 + eu, lb + 0.02), Vector2(u0, lb + 0.02), dir3, col)






static func _footing(d, st: SurfaceTool, r: Rect2, base_col: Color, joints: Array, m: float) -> void :
	var c: = r.get_center()
	var cs: = [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	var u0: float = joints[0]
	var u1: float = joints[1]
	var sill: = base_col * 0.55
	sill.a = SHELTER
	for k in 4:
		var a: Vector2 = cs[k]
		var b: Vector2 = cs[(k + 1) % 4]
		var len: = a.distance_to(b)
		var dir: = (b - a) / maxf(len, 0.001)
		var n2: = Vector2(dir.y, - dir.x)
		if (a + b - c * 2.0).dot(n2) < 0.0:
			n2 = - n2

		var inset: = 0.0 if absf(dir.x) > 0.5 else SILL_IN + 0.005
		_timber(d, st, a, dir, n2, inset, len - inset, - SILL_IN, 0.004, 0.0, SILL_H, sill, u0, u1, m)

	var fl: = r.grow( - (SILL_IN - 0.005))
	var fc: = base_col * FLOOR_SHADE
	fc.a = SHELTER
	var lx: = r.size.x >= r.size.y
	var ps: Array[Vector2] = [fl.position, Vector2(fl.end.x, fl.position.y), fl.end, Vector2(fl.position.x, fl.end.y)]
	var corners: Array[Vector3] = []
	var uv: Array[Vector2] = []
	for p: Vector2 in ps:
		corners.append(Vector3(p.x, FLOOR_Y, p.y))
		uv.append((Vector2(p.y, p.x) if lx else p) / m)
	_quad(d, st, corners[0], corners[1], corners[2], corners[3], uv[0], uv[1], uv[2], uv[3], Vector3.UP, fc)




static func _rails(d, st: SurfaceTool, cs: Array, c: Vector2, wh: float, face: Vector2, door_h: float, 
		door_a0: float, door_a1: float, base_col: Color, joints: Array, m: float) -> void :
	var rc: = base_col * RAIL_SHADE
	rc.a = SHELTER
	var u0: float = joints[0]
	var u1: float = joints[1]
	for k in 4:
		var a: Vector2 = cs[k]
		var b: Vector2 = cs[(k + 1) % 4]
		var len: = a.distance_to(b)
		var dir: = (b - a) / maxf(len, 0.001)
		var n2: = Vector2(dir.y, - dir.x)
		if (a + b - c * 2.0).dot(n2) < 0.0:
			n2 = - n2
		var door_here: = n2.dot(face) > 0.9
		for h: float in [0.55, wh - 0.62]:
			var spans: Array[Vector2] = [Vector2(RAIL_END, len - RAIL_END)]
			if door_here and h - RAIL_H * 0.5 < door_h + 0.14:
				spans = [Vector2(RAIL_END, door_a0), Vector2(door_a1, len - RAIL_END)]
			for sp: Vector2 in spans:
				if sp.y - sp.x < 0.12:
					continue
				_timber(d, st, a, dir, n2, sp.x, sp.y, -0.015 - RAIL_D, -0.015, h - RAIL_H * 0.5, h + RAIL_H * 0.5, 
					rc, u0, u1, m)
				rails += 1




static func _door_frame(d, st: SurfaceTool, wall: Array, door_a0: float, door_a1: float, door_h: float, 
		base_col: Color, joints: Array, m: float) -> void :
	var a: Vector2 = wall[0]
	var dir: Vector2 = wall[1]
	var n2: Vector2 = wall[2]
	var len: float = wall[3]
	var col: = base_col * 0.78
	col.a = 1.0
	var u0: float = joints[0]
	var u1: float = joints[1]
	var l0: = maxf(door_a0 - TRIM_W, 0.0)
	var r1: = minf(door_a1 + TRIM_W, len)
	if door_a0 - l0 > 0.03:
		_timber(d, st, a, dir, n2, l0, door_a0, 0.013, 0.034, 0.1, door_h, col, u0, u1, m)
	if r1 - door_a1 > 0.03:
		_timber(d, st, a, dir, n2, door_a1, r1, 0.013, 0.034, 0.1, door_h, col, u0, u1, m)
	_timber(d, st, a, dir, n2, l0, r1, 0.013, 0.037, door_h, door_h + 0.12, col, u0, u1, m)
	frames += 1




static func _window(d, st: SurfaceTool, q: Vector2, dir: Vector2, n2: Vector2, wh: float, boarded: bool, col: Color, 
		vr: RandomNumberGenerator, joints: Array, m: float) -> void :
	var y0: = wh * 0.48
	var y1: = y0 + 0.42
	var w: = 0.5
	var o: = q + n2 * 0.02
	var n3: = _v3(n2)
	var glass: SurfaceTool = d._tool(_base, "vc")
	var g: = Color(0.05, 0.06, 0.07)
	d._quad(glass, _p(o - dir * w * 0.5, y0), _p(o + dir * w * 0.5, y0), _p(o + dir * w * 0.5, y1), 
		_p(o - dir * w * 0.5, y1), n3, g)
	var frame: = col * 0.7
	frame.a = 1.0
	var t: = 0.045
	var f: = o + n2 * 0.012
	var ju0: float = joints[0]
	var ju1: float = joints[1]
	for e: Array in [[f - dir * w * 0.5, f + dir * w * 0.5, y0, y0 + t], [f - dir * w * 0.5, f + dir * w * 0.5, y1 - t, y1], 
			[f - dir * w * 0.5, f - dir * (w * 0.5 - t), y0, y1], [f + dir * (w * 0.5 - t), f + dir * w * 0.5, y0, y1], 
			[f - dir * t * 0.5, f + dir * t * 0.5, y0, y1], [f - dir * w * 0.5, f + dir * w * 0.5, (y0 + y1) * 0.5 - t * 0.5, 
			(y0 + y1) * 0.5 + t * 0.5]]:
		var a: Vector2 = e[0]
		var b: Vector2 = e[1]
		if finish:

			var ya: float = e[2]
			var yb: float = e[3]
			d._quad_uv(st, _p(a, ya), _p(b, ya), _p(b, yb), _p(a, yb), Vector2(ju0, (Y_REF - ya) / m), 
				Vector2(ju1, (Y_REF - ya) / m), Vector2(ju1, (Y_REF - yb) / m), Vector2(ju0, (Y_REF - yb) / m), n3, 
				frame)
		else:
			d._quad(glass, _p(a, e[2]), _p(b, e[2]), _p(b, e[3]), _p(a, e[3]), n3, frame)
	if boarded:

		var bo: = o + n2 * 0.03
		for k in 2:
			var yy: = y0 + 0.08 + 0.2 * float(k) + vr.randf_range(-0.02, 0.02)
			var sl: = vr.randf_range(-0.05, 0.05)
			_board_flat(d, st, bo - dir * 0.36, bo + dir * 0.36, n2, yy - 0.06 + sl, yy + 0.06 - sl, col * 0.9)



static func _board_flat(d, st: SurfaceTool, a: Vector2, b: Vector2, n2: Vector2, ya: float, yb: float, 
		col: Color) -> void :
	col.a = 1.0
	var n3: = _v3(n2)
	d._quad_uv(st, _p(a, ya - 0.06), _p(b, yb - 0.06), _p(b, yb + 0.06), _p(a, ya + 0.06), Vector2(0.02, 0.0), 
		Vector2(0.02, 0.5), Vector2(0.17, 0.5), Vector2(0.17, 0.0), n3, col)




static func _door(d, c: Vector2, dp: Vector2, face: Vector2, door_w: float, door_h: float, set_name: String, 
		ajar: float, base_col: Color, vr: RandomNumberGenerator) -> void :
	var st: SurfaceTool = d._tool(c, "vsw_" + set_name)
	var info: Dictionary = BARN.SETS[set_name]
	var m: float = info.m
	var joints: Array = info.joints
	var t2: = Vector2( - face.y, face.x)
	var hinge_side: = 1.0 if vr.randf() < 0.5 else -1.0
	var hinge: = dp + t2 * (door_w * 0.5 * hinge_side) + face * 0.01

	var along: = - t2 * hinge_side
	var ca: = cos(ajar)
	var sa: = sin(ajar)
	var swung: = along * ca + face * sa
	var out: = face * ca - along * sa
	var col: = base_col * 0.92
	col.a = 1.0
	var x: = 0.0
	var y0: = 0.08

	var y1: = door_h - (0.012 if finish else 0.0)
	while x < door_w - 0.01:
		var bi: = vr.randi() % (joints.size() - 1)
		var j0: float = joints[bi]
		var j1: float = joints[bi + 1]
		var bw: = clampf((j1 - j0) * m, 0.1, 0.24)
		bw = minf(bw, door_w - x)
		var a: = hinge + swung * x
		var b: = hinge + swung * (x + bw - 0.004)
		var shade: = col * (1.0 + vr.randf_range(-0.08, 0.08))
		shade.a = 1.0
		var v0: = vr.randf()
		d._quad_uv(st, _p(a, y0), _p(b, y0), _p(b, y1), _p(a, y1), Vector2(j0, v0 + (Y_REF - y0) / m), 
			Vector2(j1, v0 + (Y_REF - y0) / m), Vector2(j1, v0 + (Y_REF - y1) / m), Vector2(j0, v0 + (Y_REF - y1) / m), 
			_v3(out), shade)
		d._quad_uv(st, _p(a - out * T, y0), _p(b - out * T, y0), _p(b - out * T, y1), _p(a - out * T, y1), 
			Vector2(j0, v0), Vector2(j1, v0), Vector2(j1, v0 + 0.5), Vector2(j0, v0 + 0.5), _v3( - out), shade * 0.5)
		x += bw

	var ledge: = col * 0.8
	ledge.a = 1.0
	if finish:



		var lip: = _v3(out) * 0.0145
		for yy: float in [0.35, door_h - 0.35]:
			_beam(d, st, _p(hinge, yy) + lip, _p(hinge + swung * door_w, yy) + lip, 0.025, 0.13, ledge, joints, m)
		var bl: = _v3(out) * 0.012
		_beam(d, st, _p(hinge + swung * 0.06, 0.35) + bl, _p(hinge + swung * (door_w - 0.06), door_h - 0.35) + bl, 
			0.02, 0.12, ledge, joints, m)
		var e: = hinge + swung * door_w
		var ju0: float = joints[0]
		var ju1: float = joints[1]
		d._quad_uv(st, _p(hinge, y1), _p(e, y1), _p(e - out * T, y1), _p(hinge - out * T, y1), 
			Vector2(ju0, 0.0), Vector2(ju1, 0.0), Vector2(ju1, 0.01), Vector2(ju0, 0.01), Vector3.UP, col)
		return
	var o3: = _v3(out) * 0.03
	for yy: float in [0.35, door_h - 0.35]:
		_beam(d, st, _p(hinge, yy) + o3, _p(hinge + swung * door_w, yy) + o3, 0.13, 0.025, ledge, joints, m)
	_beam(d, st, _p(hinge, 0.42) + o3, _p(hinge + swung * door_w, door_h - 0.42) + o3, 0.12, 0.025, ledge, joints, m)




static func _roof(d, c: Vector2, r: Rect2, long_x: bool, along: Vector2, across: Vector2, run: float, span: float, 
		rise: float, wh: float, lean_to: bool, high_side: float, sag: float, dmg: float, rkey: String, 
		wst: SurfaceTool, timber_col: Color, joints: Array, m: float, vr: RandomNumberGenerator) -> void :
	var st: SurfaceTool = d._tool(c, rkey)
	var half_run: = run * 0.5
	var half_span: = span * 0.5
	var nx: = 6
	var ny: = 3

	var pitches: Array = []
	if lean_to:
		var top_y: = wh - 0.25 + rise * 0.75 + 0.25 + 0.06
		var low_y: = wh - 0.25 + 0.06
		pitches.append({"top": c + across * (high_side * half_span), "dn": - across * high_side, "len": span, 
			"y0": top_y, "y1": low_y})
	else:
		for s: float in [-1.0, 1.0]:
			pitches.append({"top": c, "dn": across * s, "len": half_span, "y0": wh + rise + 0.06, "y1": wh + 0.06})

	var gone_p: = -1
	var gone: = Vector2i(-1, -1)
	if vr.randf() < dmg * 2.2:
		gone_p = vr.randi() % pitches.size()
		gone = Vector2i(vr.randi_range(1, nx - 2), vr.randi_range(0, ny - 2))
		holes += 1
	var purl: = timber_col * 0.9
	purl.a = 1.0


	var purl_in: = purl
	if finish:
		purl_in.a = SHELTER

	var surf: Array[Callable] = []
	for pi in pitches.size():
		var p: Dictionary = pitches[pi]
		var top: Vector2 = p.top
		var dn: Vector2 = p.dn
		var plen: float = p.len
		var y0: float = p.y0
		var y1: float = p.y1
		var ptf: = func(u: float, v: float) -> Vector3:
			var q: = top + along * ((u - 0.5) * run) + dn * (v * plen)

			var s: = sag * (1.0 - pow(2.0 * u - 1.0, 2.0)) * (1.0 - v)
			return _p(q, lerpf(y0, y1, v) - s)
		surf.append(ptf)
		var pt: = func(i: int, j: int) -> Vector3:
			return ptf.call(float(i) / float(nx), float(j) / float(ny))
		var nrm: = _v3(dn) * (y0 - y1) / plen + Vector3.UP
		nrm = nrm.normalized()
		for i in nx:
			for j in ny:
				var a: Vector3 = pt.call(i, j)
				var b: Vector3 = pt.call(i + 1, j)
				var e: Vector3 = pt.call(i + 1, j + 1)
				var f: Vector3 = pt.call(i, j + 1)
				if pi == gone_p and i == gone.x and j == gone.y:
					if finish:
						_sheet_torn(d, st, a, b, e, f, nrm, vr)
					continue
				d._quad(st, a, b, e, f, nrm, Color.WHITE)
				var under: = Vector3.DOWN * 0.02
				d._quad(st, a + under, b + under, e + under, f + under, - nrm, Color(0.55, 0.55, 0.55))

		for k in 3:
			var v: = (float(k) + 0.5) / 3.0
			var pa: Vector3 = pt.call(0, 0).lerp(pt.call(0, ny), v) + Vector3.DOWN * 0.07
			var pb: Vector3 = pt.call(nx, 0).lerp(pt.call(nx, ny), v) + Vector3.DOWN * 0.07
			_beam(d, wst, pa, pb, 0.07, 0.07, purl_in, joints, m)

		for i2: int in [0, nx]:
			_beam(d, wst, pt.call(i2, 0) + Vector3.DOWN * 0.06, pt.call(i2, ny) + Vector3.DOWN * 0.06, 0.03, 0.15, 
				purl, joints, m)
		_beam(d, wst, pt.call(0, ny) + Vector3.DOWN * 0.08, pt.call(nx, ny) + Vector3.DOWN * 0.08, 0.03, 0.13, purl, 
			joints, m)
	if lean_to:
		return
	if finish:
		_ridge_cap(d, st, surf, along, float(pitches[0].len), float(pitches[1].len), nx)
		return

	_beam(d, wst, _p(c - along * half_run, wh + rise + 0.09), _p(c + along * half_run, wh + rise + 0.09), 
		0.16, 0.05, purl * 0.85, joints, m)






static func _ridge_cap(d, st: SurfaceTool, surf: Array[Callable], along: Vector2, len0: float, len1: float, 
		nx: int) -> void :
	var capc: = VROOF.cap_colour(_v3(along))
	var vc: = [0.17 / maxf(len0, 0.5), 0.17 / maxf(len1, 0.5)]
	var lift_top: = Vector3.UP * 0.032
	var lift_edge: = Vector3.UP * 0.012
	for i in nx:
		var u0: = float(i) / float(nx)
		var u1: = float(i + 1) / float(nx)
		var r0: Vector3 = surf[0].call(u0, 0.0) + lift_top
		var r1: Vector3 = surf[0].call(u1, 0.0) + lift_top
		for side in 2:
			var e0: Vector3 = surf[side].call(u0, float(vc[side])) + lift_edge
			var e1: Vector3 = surf[side].call(u1, float(vc[side])) + lift_edge
			var cn: = (r1 - r0).cross(e0 - r0).normalized()
			if cn.y < 0.0:
				cn = - cn
			d._quad(st, r0, r1, e1, e0, cn, capc)

	for u: float in [0.0, 1.0]:
		var rt: Vector3 = surf[0].call(u, 0.0) + lift_top
		var el: Vector3 = surf[0].call(u, float(vc[0])) + lift_edge
		var er: Vector3 = surf[1].call(u, float(vc[1])) + lift_edge
		d._tri(st, rt, el, er, _v3(along) * (u * 2.0 - 1.0), capc)





static func _sheet_torn(d, st: SurfaceTool, a: Vector3, b: Vector3, e: Vector3, f: Vector3, nrm: Vector3, 
		vr: RandomNumberGenerator) -> void :


	var rim: Array[Vector2] = []
	for side in 4:
		for k in 4:
			var t: = float(k) / 4.0
			match side:
				0:
					rim.append(Vector2(t, 0.0))
				1:
					rim.append(Vector2(1.0, t))
				2:
					rim.append(Vector2(1.0 - t, 1.0))
				_:
					rim.append(Vector2(0.0, 1.0 - t))
	var mid: = Vector2(vr.randf_range(0.42, 0.58), vr.randf_range(0.42, 0.58))
	var size: = vr.randf_range(0.6, 0.82)
	var edge: Array[Vector2] = []
	for q: Vector2 in rim:
		edge.append(mid + (q - mid) * size * vr.randf_range(0.62, 1.0))
	var under: = Vector3.DOWN * 0.02
	var grey: = Color(0.55, 0.55, 0.55)
	var n: = rim.size()
	for k in n:
		var k2: = (k + 1) % n
		var p0: = _bilerp(a, b, e, f, rim[k])
		var p1: = _bilerp(a, b, e, f, rim[k2])
		var p2: = _bilerp(a, b, e, f, edge[k2])
		var p3: = _bilerp(a, b, e, f, edge[k])
		d._quad(st, p0, p1, p2, p3, nrm, Color.WHITE)
		d._quad(st, p0 + under, p1 + under, p2 + under, p3 + under, - nrm, grey)
	torn += 1



static func _bilerp(a: Vector3, b: Vector3, e: Vector3, f: Vector3, q: Vector2) -> Vector3:
	return a.lerp(b, q.x).lerp(f.lerp(e, q.x), q.y)



static func wood_key_of(c: Vector2) -> String:
	return "vsw_" + String(deal(c).wood)





static func footing_down(d, st: SurfaceTool, r: Rect2) -> void :
	var lk: = deal(r.get_center())
	var info: Dictionary = BARN.SETS[String(lk.wood)]
	var tint: = float(lk.tint)
	_lean = Vector2.ZERO
	_footing(d, st, r, Color(tint, tint * 0.99, tint * 0.97), info.joints, float(info.m))
