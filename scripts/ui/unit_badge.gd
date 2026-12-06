class_name UnitBadge
extends RefCounted




























































const R: = 17.0





const FULL_SIZE_ZOOM: = 33.0




const MIN_SCALE: = 0.48




const ASPECT: = 0.82





const TAIL_H: = 0.62




const TIP_GAP: = 7.0





const ANCHOR_UP: = 1.95


const ANCHOR_UP_VEHICLE: = 2.9




const RISE: = 0.15




static func plate_centre(anchor: Vector2, e: = 1.0, display_scale: = 1.0) -> Vector2:
	var drop: float = (TIP_GAP + R * (TAIL_H + ASPECT)) * display_scale
	return anchor - Vector2(0.0, drop * e)









static func scale_for_zoom(camera_size: float) -> float:
	var z: float = maxf(camera_size, FULL_SIZE_ZOOM)
	return clampf(sqrt(FULL_SIZE_ZOOM / z), MIN_SCALE, 1.0)








static var GLASS_TOP: = Color(0.09, 0.13, 0.18, 0.26)
static var GLASS_BOT: = Color(0.02, 0.04, 0.06, 0.55)





static var glass_new: = not UserArgs.args.has("--oldbadgeglass") and not UserArgs.args.has("--oldhud")

const STATUS_H: = 17.0

const WORLD_WORDS: = preload("res://scripts/ui/world_words.gd")





const RIM_A: = 0.98




const SHEEN: = 0.62






static var GLYPH: = Color(0.95, 0.97, 1.0, 1.0)


static var HALO: = Color(0.0, 0.02, 0.05, 0.62)



const STROKE: = 2.0














static func draw_badge(c: CanvasItem, at: Vector2, glyph: int, is_vehicle: bool, 
		_accent: Color, age: float, display_scale: = 1.0) -> void :
	if not is_vehicle and glyph == SoldierClass.Kind.RIFLEMAN:
		return
	display_scale = clampf(display_scale, MIN_SCALE, 1.0)
	var t: float = clampf(age / RISE, 0.0, 1.0)
	var e: float = 1.0 - pow(1.0 - t, 3.0)
	var m: = plate_centre(at, e, display_scale)
	var u: float = R * display_scale * (0.66 + 0.34 * e) * 0.5
	for o in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
		_glyph(c, m + o, u, glyph, is_vehicle, _fade(HALO, e))
	_glyph(c, m, u, glyph, is_vehicle, _fade(GLYPH, e))


static func _fade(col: Color, a: float) -> Color:
	return Color(col.r, col.g, col.b, col.a * a)





static func draw_status(c: CanvasItem, at: Vector2, word: String, 
		display_scale: = 1.0) -> void :
	if word == "":
		return
	display_scale = clampf(display_scale, MIN_SCALE, 1.0)
	var font: = MenuStyle.font(620, 14, 0.6)
	var fs: = int(round(10.0 * maxf(display_scale, 0.8)))
	var w: float = font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	var m: = plate_centre(at, 1.0, display_scale)
	var top: float = m.y - R * display_scale * ASPECT - 6.0 * display_scale
	if glass_new and HudLook.u2_rest:



		Dossier.type()
		var said: = WORLD_WORDS.typeset(word)
		var px: = 9
		var tw: = Dossier.width(Dossier.caps_font, said, px)
		var r: = Rect2(roundf(m.x - (tw + 12.0) * 0.5), roundf(top + 1.0 - STATUS_H), ceilf(tw + 12.0), STATUS_H)
		HudLook.pane(c, r)
		HudLook.well(c, r.grow(-2.0))
		Dossier.words(c, Dossier.caps_font, Vector2(r.position.x + 6.0, roundf(r.position.y + STATUS_H * 0.5 + 3.3)), said, 
			px, Dossier.WARN)
		return
	var box: = Rect2(m.x - w * 0.5 - 4.0, top - fs - 4.0, w + 8.0, fs + 5.0)
	c.draw_rect(box, Color(GLASS_BOT.r, GLASS_BOT.g, GLASS_BOT.b, 0.78))
	c.draw_string(font, Vector2(box.position.x + 4.0, box.end.y - 4.0), word, 
		HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color(1.0, 0.8, 0.42, 0.96))









enum Markers{OFF, OURS, ALL}
const MARKER_NAME: = ["OFF", "OURS", "ALL"]





const DOT_MAN: = 2.6
const DOT_HULL: = 3.6
const DOT_LIFT: = 6.0
const DOT_WHITE: = 0.55

const LITE_SIZE: = 0.78



const LITE_OURS: = 0.42
const LITE_THEIRS: = 0.28


const LITE_DOWNED: = 0.5


const DOT_A: = 2.1



const LITE_FAR_ZOOM: = 150.0
const LITE_FAR_FADE: = 0.6




static func light_alpha(camera_size: float, theirs: bool) -> float:
	var k: float = smoothstep(FULL_SIZE_ZOOM, LITE_FAR_ZOOM, camera_size)
	return (LITE_THEIRS if theirs else LITE_OURS) * lerpf(1.0, LITE_FAR_FADE, k)





static func draw_light(c: CanvasItem, at: Vector2, _kind: int, is_vehicle: bool, 
		accent: Color, alpha: float, display_scale: = 1.0) -> void :
	var s: float = clampf(display_scale, MIN_SCALE, 1.0)
	var r: float = (DOT_HULL if is_vehicle else DOT_MAN) * s
	var m: = at - Vector2(0.0, DOT_LIFT * s)
	var a: float = minf(alpha * DOT_A, 1.0)
	if lite_mesh:
		c.draw_mesh(_dot_mesh(accent, r), null, Transform2D(0.0, m), Color(1.0, 1.0, 1.0, a))
		return
	c.draw_circle(m, r + 1.0, Color(HALO.r, HALO.g, HALO.b, HALO.a * a))
	c.draw_circle(m, r, Color(accent.lerp(Color.WHITE, DOT_WHITE), a))





















const GAUGE_CELL: = Vector2(9.0, 12.0)
const GAUGE_GAP: = 3.0
const GAUGE_DOT: = 2.6
const GAUGE_PAD: = Vector2(8.0, 6.0)
const GAUGE_LIFT: = 14.0

const GAUGE_ROUND: = 1.0
static var GAUGE_LOW: = Color(1.0, 0.8, 0.22, 1.0)
static var GAUGE_EMPTY: = Color(1.0, 0.3, 0.24, 1.0)




static func gauge_alpha(camera_size: float) -> float:
	var k: float = smoothstep(FULL_SIZE_ZOOM, LITE_FAR_ZOOM, camera_size)
	return lerpf(1.0, LITE_FAR_FADE, k)







static func draw_gauge(c: CanvasItem, at: Vector2, crates: int, crates_max: int, 
		tubes: int, tubes_max: int, accent: Color, alpha: float, 
		display_scale: = 1.0) -> void :
	var s: float = clampf(display_scale, MIN_SCALE, 1.0)
	crates_max = maxi(crates_max, 1)
	var cell: = GAUGE_CELL * s
	var gap: = GAUGE_GAP * s
	var pad: = GAUGE_PAD * s
	var dot: = GAUGE_DOT * s
	var row_w: = float(crates_max) * cell.x + float(crates_max - 1) * gap
	var tube_w: = (float(tubes_max) * dot * 2.0 + float(maxi(tubes_max - 1, 0)) * gap)\
	if tubes_max > 0 else 0.0
	var w: = maxf(row_w, tube_w) + pad.x * 2.0
	var h: = cell.y + pad.y * 2.0 + ((dot * 2.0 + gap) if tubes_max > 0 else 0.0)
	var top: = at.y - GAUGE_LIFT * s - h
	var rect: = Rect2(at.x - w * 0.5, top, w, h)

	var lit: = accent
	if crates <= 0:
		lit = GAUGE_EMPTY
	elif crates <= 2:
		lit = GAUGE_LOW


	var rr: float = h * 0.5 * GAUGE_ROUND
	if glass_new and HudLook.u2_rest:


		rr = minf(float(HudLook.R_PANE) * maxf(s, 0.7), h * 0.5)
		var pane: = _pill(rect, rr)
		c.draw_colored_polygon(pane, Color(HudLook.SMOKE, minf(HudLook.SMOKE.a + 0.2, 1.0) * alpha))
		var shut: = PackedVector2Array(pane)
		shut.append(pane[0])
		c.draw_polyline(shut, Color(1.0, 1.0, 1.0, 0.16 * alpha), 1.0, true)
		c.draw_line(Vector2(rect.position.x + rr, rect.position.y + 0.5), 
			Vector2(rect.end.x - rr, rect.position.y + 0.5), Color(HudLook.RIM_HI, HudLook.RIM_HI.a * alpha), 1.0, true)
	else:
		var pts: = _pill(rect, rr)
		var fill_top: = Color(GLASS_TOP.r, GLASS_TOP.g, GLASS_TOP.b, GLASS_TOP.a * alpha)
		var fill_bot: = Color(GLASS_BOT.r, GLASS_BOT.g, GLASS_BOT.b, GLASS_BOT.a * alpha)
		var cols: = PackedColorArray()
		for q in pts:
			cols.append(fill_top.lerp(fill_bot, clampf((q.y - rect.position.y) / rect.size.y, 0.0, 1.0)))
		c.draw_polygon(pts, cols)
		var rim: = Color(accent.r, accent.g, accent.b, RIM_A * 0.85 * alpha)
		var closed: = PackedVector2Array(pts)
		closed.append(pts[0])
		c.draw_polyline(closed, rim, 1.0, true)
		var sheen: = Color(accent.lerp(Color.WHITE, SHEEN).r, accent.lerp(Color.WHITE, SHEEN).g, 
			accent.lerp(Color.WHITE, SHEEN).b, 0.55 * alpha)
		c.draw_line(Vector2(rect.position.x + rr, rect.position.y + 1.0), 
			Vector2(rect.end.x - rr, rect.position.y + 1.0), sheen, 1.0, true)


	var x0: = at.x - row_w * 0.5
	var y0: = top + pad.y
	for i in crates_max:
		var r: = Rect2(Vector2(x0 + float(i) * (cell.x + gap), y0), cell)
		var cr: = minf(cell.x, cell.y) * 0.22
		var cp: = _pill(r, cr)
		if i < crates:
			c.draw_polygon(cp, PackedColorArray([Color(lit.r, lit.g, lit.b, 0.92 * alpha)]))

			var hl: = Rect2(r.position + Vector2(1.5 * s, 1.5 * s), 
				Vector2(cell.x - 3.0 * s, cell.y * 0.3))
			c.draw_rect(hl, Color(1.0, 1.0, 1.0, 0.28 * alpha))
		else:
			var cpc: = PackedVector2Array(cp)
			cpc.append(cp[0])
			c.draw_polyline(cpc, Color(GLYPH.r, GLYPH.g, GLYPH.b, 0.3 * alpha), 1.0, true)

	if tubes_max > 0:
		var ty: = y0 + cell.y + gap + dot
		var tx0: = at.x - tube_w * 0.5 + dot
		for i in tubes_max:
			var tp: = Vector2(tx0 + float(i) * (dot * 2.0 + gap), ty)
			if i < tubes:
				c.draw_circle(tp, dot, Color(1.0, 0.93, 0.78, 0.95 * alpha))
			else:
				c.draw_arc(tp, dot - 0.5, 0.0, TAU, 12, Color(GLYPH.r, GLYPH.g, GLYPH.b, 0.28 * alpha), 1.0, true)









static func _pill(rect: Rect2, rr: float) -> PackedVector2Array:
	rr = minf(rr, minf(rect.size.x, rect.size.y) * 0.5)
	var out: = PackedVector2Array()
	var steps: = 6
	var corners: = [
		[Vector2(rect.end.x - rr, rect.position.y + rr), - PI * 0.5], 
		[Vector2(rect.end.x - rr, rect.end.y - rr), 0.0], 
		[Vector2(rect.position.x + rr, rect.end.y - rr), PI * 0.5], 
		[Vector2(rect.position.x + rr, rect.position.y + rr), PI], 
	]
	for k in corners:
		var centre: Vector2 = k[0]
		var a0: float = k[1]
		for i in steps + 1:
			var a: = a0 + (PI * 0.5) * float(i) / float(steps)
			var q: = centre + Vector2(cos(a), sin(a)) * rr
			if out.is_empty() or q.distance_squared_to(out[out.size() - 1]) > 0.0025:
				out.append(q)
	if out.size() > 2 and out[0].distance_squared_to(out[out.size() - 1]) <= 0.0025:
		out.remove_at(out.size() - 1)
	return out




static func end_light(c: CanvasItem) -> void :
	c.draw_set_transform(Vector2.ZERO)











static var lite_mesh: = true




const PLATE_STEP: = 0.5


const FEATHER: = 1.0
static var _plates: Dictionary = {}




static func _dot_mesh(accent: Color, r: float) -> ArrayMesh:
	var q: = int(round(r / PLATE_STEP))
	var by: Dictionary = _plates.get(accent, {})
	if by.is_empty():
		_plates[accent] = by
	var mesh: ArrayMesh = by.get(q)
	if mesh == null:
		var pen: = _MeshPen.new()
		var rr: = float(q) * PLATE_STEP
		pen.draw_circle(Vector2.ZERO, rr, accent.lerp(Color.WHITE, DOT_WHITE))
		pen.draw_circle(Vector2.ZERO, rr + 0.5, HALO, false, 1.2)
		mesh = pen.mesh()
		by[q] = mesh
	return mesh







class _MeshPen extends RefCounted:
	var pts: = PackedVector2Array()
	var cols: = PackedColorArray()
	var idx: = PackedInt32Array()

	func fill(poly: PackedVector2Array, col: Color) -> void :
		var base: = pts.size()
		for p in poly:
			pts.append(p)
			cols.append(col)
		for i in Geometry2D.triangulate_polygon(poly):
			idx.append(base + i)

	func stroke(line: PackedVector2Array, col: Color, width: float, 
			closed: bool) -> void :
		var n: = line.size()
		if n < 2:
			return






		var hw: float = maxf(width, 1.0) * 0.5
		var hf: float = UnitBadge.FEATHER * 0.5
		var core: float = maxf(hw - hf, 0.0)
		var outer: float = hw + hf
		var clear: = Color(col.r, col.g, col.b, 0.0)
		var base: = pts.size()
		for i in n:
			var b: Vector2 = line[i]
			var has_prev: = closed or i > 0
			var has_next: = closed or i < n - 1
			var n1: = Vector2.ZERO
			var n2: = Vector2.ZERO
			if has_prev:
				n1 = (b - line[(i + n - 1) % n]).orthogonal().normalized()
			if has_next:
				n2 = (line[(i + 1) % n] - b).orthogonal().normalized()
			var nm: = n1 if has_prev else n2
			var k: = 1.0
			if has_prev and has_next:
				nm = (n1 + n2).normalized()
				k = 1.0 / maxf(nm.dot(n1), 0.4)
			for d in [ - outer, - core, core, outer]:
				pts.append(b + nm * d * k)
				cols.append(col if absf(d) <= core + 0.001 else clear)
		for i in (n if closed else n - 1):
			var j: = (i + 1) % n
			for q in 3:
				var a0: = base + i * 4 + q
				var b0: = base + j * 4 + q
				idx.append_array(PackedInt32Array([a0, b0, b0 + 1, a0, b0 + 1, 
					a0 + 1]))

	func mesh() -> ArrayMesh:
		var arr: = []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = pts
		arr[Mesh.ARRAY_COLOR] = cols
		arr[Mesh.ARRAY_INDEX] = idx
		var m: = ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		return m



	func draw_line(from: Vector2, to: Vector2, color: Color, width: = -1.0, 
			_aa: = false) -> void :
		stroke(PackedVector2Array([from, to]), color, width, false)

	func draw_polyline(points: PackedVector2Array, color: Color, width: = -1.0, 
			_aa: = false) -> void :
		stroke(points, color, width, false)

	func draw_arc(centre: Vector2, radius: float, a0: float, a1: float, 
			count: int, color: Color, width: = -1.0, _aa: = false) -> void :
		var whole: bool = absf(a1 - a0) >= TAU - 0.001
		var n: = maxi(count, 3)
		var line: = PackedVector2Array()
		for i in n:
			var t: float = float(i) / float(n if whole else n - 1)
			var a: float = lerpf(a0, a1, t)
			line.append(centre + Vector2(cos(a), sin(a)) * radius)
		stroke(line, color, width, whole)

	func draw_colored_polygon(points: PackedVector2Array, color: Color) -> void :
		fill(points, color)

	func draw_rect(rect: Rect2, color: Color, filled: = true, width: = -1.0, 
			_aa: = false) -> void :
		var p: = PackedVector2Array([rect.position, 
			Vector2(rect.end.x, rect.position.y), rect.end, 
			Vector2(rect.position.x, rect.end.y)])
		if filled:
			fill(p, color)
		else:
			stroke(p, color, width, true)

	func draw_circle(centre: Vector2, radius: float, color: Color, 
			filled: = true, width: = -1.0, _aa: = false) -> void :
		var p: = PackedVector2Array()
		for i in 16:
			var a: float = TAU * float(i) / 16.0
			p.append(centre + Vector2(cos(a), sin(a)) * radius)
		if filled:
			fill(p, color)
		else:
			stroke(p, color, width, true)














static func _glyph(c, m: Vector2, u: float, kind: int, 
		is_vehicle: bool, g: Color) -> void :
	if is_vehicle:
		_vehicle_glyph(c, m, u, kind, g)
	else:
		_man_glyph(c, m, u, kind, g)




static func _man_glyph(c, m: Vector2, u: float, kind: int, 
		g: Color) -> void :
	match kind:
		0:




			c.draw_polyline(PackedVector2Array([
				m + Vector2( - u, u * 0.42), m + Vector2(0.0, - u * 0.5), 
				m + Vector2(u, u * 0.42)]), g, STROKE + 0.6, true)
		1:













			c.draw_line(m + Vector2( - u, - u * 0.6), m + Vector2(u, - u * 0.6), 
				g, STROKE + 0.8, true)








			c.draw_line(m + Vector2( - u, - u * 0.6), m + Vector2( - u * 0.36, - u * 0.6), 
				g, STROKE + 3.0, true)
			c.draw_line(m + Vector2(u * 0.16, - u * 0.5), 
				m + Vector2( - u * 0.34, u * 0.86), g, STROKE, true)
			c.draw_line(m + Vector2(u * 0.16, - u * 0.5), 
				m + Vector2(u * 0.66, u * 0.86), g, STROKE, true)
		2:


			c.draw_arc(m, u * 0.6, 0.0, TAU, 20, g, STROKE, true)
			for d: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, 
					Vector2.RIGHT]:
				c.draw_line(m + d * u * 0.6, m + d * u, g, STROKE, true)
		3:
			c.draw_line(m + Vector2(0.0, - u * 0.9), m + Vector2(0.0, u * 0.9), 
				g, STROKE + 1.4, true)
			c.draw_line(m + Vector2( - u * 0.9, 0.0), m + Vector2(u * 0.9, 0.0), 
				g, STROKE + 1.4, true)
		4:














			c.draw_rect(Rect2(m + Vector2( - u * 0.92, - u * 0.72), 
				Vector2(u * 1.84, u * 1.5)), g, false, STROKE)
			c.draw_rect(Rect2(m + Vector2( - u * 0.92, u * 0.1), 
				Vector2(u * 1.84, u * 0.68)), g, true)
		5:

























			var d: = Vector2(0.94, -0.34)
			var n: = d.orthogonal()
			c.draw_line(m - d * u * 0.92, m + d * u * 0.3, g, STROKE + 1.0, true)


			c.draw_colored_polygon(PackedVector2Array([
				m + d * u * 0.18 + n * u * 0.42, 
				m + d * u * 0.6 + n * u * 0.34, 
				m + d * u * 1.05, 
				m + d * u * 0.6 - n * u * 0.34, 
				m + d * u * 0.18 - n * u * 0.42]), g)

			c.draw_line(m - d * u * 0.2, m - d * u * 0.2 + n * u * 0.85, 
				g, STROKE, true)
		6:


			for d: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), 
					Vector2(1, 1)]:
				var p: Vector2 = m + d.normalized() * u * 0.72
				c.draw_line(m, p, g, STROKE * 0.85, true)
				c.draw_arc(p, u * 0.36, 0.0, TAU, 12, g, STROKE * 0.85, true)
		7:






			var d: = Vector2(0.55, -0.84)
			var foot: = m + Vector2( - u * 0.48, u * 0.72)
			c.draw_line(foot, foot + d * u * 1.72, g, STROKE + 1.6, true)
			c.draw_line(foot + Vector2( - u * 0.42, u * 0.16), 
				foot + Vector2(u * 0.42, u * 0.16), g, STROKE + 0.6, true)
			var collar: = foot + d * u * 1.05
			c.draw_line(collar, Vector2(collar.x + u * 0.5, foot.y + u * 0.16), 
				g, STROKE, true)
		8:






			c.draw_colored_polygon(PackedVector2Array([
				m + Vector2(0.0, - u * 1.0), 
				m + Vector2(u * 0.22, - u * 0.74), 
				m + Vector2(u * 0.31, - u * 0.36), 
				m + Vector2(u * 0.26, u * 0.04), 
				m + Vector2(u * 0.11, u * 0.32), 
				m + Vector2( - u * 0.11, u * 0.32), 
				m + Vector2( - u * 0.26, u * 0.04), 
				m + Vector2( - u * 0.31, - u * 0.36), 
				m + Vector2( - u * 0.22, - u * 0.74)]), g)
			c.draw_line(m + Vector2(0.0, u * 0.28), m + Vector2(0.0, u * 0.92), 
				g, STROKE, true)

			c.draw_line(m + Vector2( - u * 0.24, u * 0.6), m + Vector2( - u * 0.24, u * 0.92), 
				g, STROKE, true)
			c.draw_line(m + Vector2(u * 0.24, u * 0.6), m + Vector2(u * 0.24, u * 0.92), 
				g, STROKE, true)
		_:
			c.draw_arc(m, u * 0.6, 0.0, TAU, 16, g, STROKE, true)








static func _vehicle_glyph(c, m: Vector2, u: float, kind: int, 
		g: Color) -> void :




	if kind == Vehicle.Kind.EXCAVATOR and not UserArgs.args.has("--olddiggerglyph"):
		c.draw_rect(Rect2(m + Vector2( - u * 0.98, u * 0.4), Vector2(u * 1.25, u * 0.45)), g, true)
		c.draw_polyline(PackedVector2Array([m + Vector2( - u * 0.3, u * 0.34), m + Vector2(u * 0.4, - u * 0.78), 
			m + Vector2(u * 0.86, u * 0.02)]), g, STROKE + 0.7, true)
		c.draw_colored_polygon(PackedVector2Array([m + Vector2(u * 0.6, u * 0.04), m + Vector2(u * 1.02, - u * 0.02), 
			m + Vector2(u * 0.9, u * 0.5)]), g)
		return
	match kind:
		0:








			c.draw_rect(Rect2(m + Vector2( - u * 0.98, u * 0.2), 
				Vector2(u * 1.96, u * 0.6)), g, true)
			c.draw_colored_polygon(PackedVector2Array([
				m + Vector2( - u * 0.55, u * 0.2), m + Vector2( - u * 0.36, - u * 0.36), 
				m + Vector2(u * 0.3, - u * 0.36), m + Vector2(u * 0.46, u * 0.2)]), g)
			c.draw_line(m + Vector2( - u * 0.1, - u * 0.08), 
				m + Vector2(u * 1.0, - u * 0.08), g, STROKE + 0.8, true)
		1:



			c.draw_colored_polygon(PackedVector2Array([
				m + Vector2( - u * 0.95, u * 0.62), 
				m + Vector2( - u * 0.35, - u * 0.55), 
				m + Vector2(u * 0.7, - u * 0.55), 
				m + Vector2(u * 0.95, u * 0.62)]), g)
		2:

			c.draw_rect(Rect2(m + Vector2( - u * 0.95, - u * 0.5), 
				Vector2(u * 1.05, u * 1.0)), g, false, STROKE)
			c.draw_colored_polygon(PackedVector2Array([
				m + Vector2(u * 0.15, u * 0.5), m + Vector2(u * 0.15, - u * 0.1), 
				m + Vector2(u * 0.55, - u * 0.1), m + Vector2(u * 0.95, u * 0.2), 
				m + Vector2(u * 0.95, u * 0.5)]), g)
		3:



			for row in 2:
				for col in 3:
					c.draw_circle(m + Vector2((float(col) - 1.0) * u * 0.6, 
						(float(row) - 0.5) * u * 0.68), u * 0.24, g)
			c.draw_rect(Rect2(m + Vector2( - u * 1.0, - u * 0.78), 
				Vector2(u * 2.0, u * 1.56)), g, false, STROKE)
		4:

			c.draw_rect(Rect2(m + Vector2( - u * 0.98, u * 0.26), 
				Vector2(u * 1.96, u * 0.5)), g, true)
			c.draw_rect(Rect2(m + Vector2( - u * 0.94, - u * 0.56), 
				Vector2(u * 0.72, u * 0.82)), g, true)





			c.draw_circle(m + Vector2(u * 0.34, u * 0.2), u * 0.24, g)
			c.draw_line(m + Vector2(u * 0.34, u * 0.2), 
				m + Vector2(u * 0.9, - u * 0.72), g, STROKE, true)
		6:




			c.draw_line(m + Vector2( - u, - u * 0.72), m + Vector2(u * 0.9, - u * 0.72), 
				g, STROKE, true)
			c.draw_line(m + Vector2( - u * 0.2, - u * 0.72), 
				m + Vector2( - u * 0.2, - u * 0.3), g, STROKE, true)
			c.draw_colored_polygon(PackedVector2Array([
				m + Vector2( - u * 0.95, u * 0.14), m + Vector2( - u * 0.6, - u * 0.32), 
				m + Vector2(u * 0.22, - u * 0.32), m + Vector2(u * 0.22, u * 0.44), 
				m + Vector2( - u * 0.6, u * 0.44)]), g)
			c.draw_line(m + Vector2(u * 0.18, u * 0.02), m + Vector2(u, - u * 0.16), 
				g, STROKE, true)
		_:



			c.draw_line(m + Vector2( - u * 0.35, u * 0.66), 
				m + Vector2(u * 0.75, - u * 0.85), g, STROKE + 1.2, true)
			c.draw_polyline(PackedVector2Array([
				m + Vector2( - u * 0.95, u * 0.86), m + Vector2( - u * 0.15, u * 0.2), 
				m + Vector2(u * 0.6, u * 0.86)]), g, STROKE, true)
