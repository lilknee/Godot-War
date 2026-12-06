class_name NatoSymbol
extends RefCounted












const W: = 32.0
const H: = 22.0



static var BLUE: = Color(0.2, 0.38, 0.62)
static var BLUE_FILL: = Color(0.8, 0.87, 0.95)
static var RED: = Color(0.66, 0.25, 0.18)
static var RED_FILL: = Color(0.95, 0.84, 0.81)
static var INK: = Color(0.11, 0.13, 0.14)
static var PAPER: = Color(0.96, 0.97, 0.96)


enum Size{SECTION, PLATOON, COMPANY}



static func draw(ci: CanvasItem, at: Vector2, own: bool, kind: int, size: int, 
		strength: = 1.0, faded: = false, scale: = 1.0, tint: = Color(0, 0, 0, 0)) -> void :
	var a: = 0.45 if faded else 1.0
	var w: = W * scale
	var h: = H * scale
	var lw: = 1.4 * scale


	var tinted: = tint.a > 0.0
	var edge: = (tint if tinted else (BLUE if own else RED)) * Color(1, 1, 1, a)
	var fill: = (tint.lerp(Color.WHITE, 0.74) if tinted else (BLUE_FILL if own else RED_FILL)) * Color(1, 1, 1, a)
	var ink: = INK * Color(1, 1, 1, a)
	var bx: = w * 0.5
	var by: = h * 0.5
	if own:
		var r: = Rect2(at - Vector2(bx, by), Vector2(w, h))
		ci.draw_rect(r, fill)
		ci.draw_rect(r, edge, false, lw)
	else:
		var d: = PackedVector2Array([at + Vector2(0, - h * 0.68), at + Vector2(w * 0.52, 0), 
			at + Vector2(0, h * 0.68), at + Vector2( - w * 0.52, 0)])
		ci.draw_colored_polygon(d, fill)
		var closed: = d.duplicate()
		closed.append(d[0])
		if faded:
			for k in 4:
				_dashed(ci, closed[k], closed[k + 1], edge, lw)
		else:
			ci.draw_polyline(closed, edge, lw)
		bx = w * 0.26
		by = h * 0.34
	draw_glyph(ci, at, own, kind, scale, ink, bx, by)
	draw_size(ci, at, own, size, scale, ink)

	if strength >= 0.0:
		var y: = at.y + (h * 0.5 if own else h * 0.68) + 2.5 * scale
		var bar: = Rect2(at.x - w * 0.5, y, w, 2.6 * scale)
		ci.draw_rect(bar, PAPER * Color(1, 1, 1, a))
		ci.draw_rect(Rect2(bar.position, Vector2(w * clampf(strength, 0.0, 1.0), bar.size.y)), edge)




static func draw_glyph(ci: CanvasItem, at: Vector2, _own: bool, kind: int, scale: float, ink: Color, 
		bx: float, by: float) -> void :
	var gw: = 1.0 * scale
	match kind:
		CampaignUnit.Kind.RIFLES:
			_x(ci, at, bx, by, ink, gw)
		CampaignUnit.Kind.MG:
			_x(ci, at, bx, by, ink, gw)
			ci.draw_line(at + Vector2( - bx * 0.45, - by * 0.62), at + Vector2(bx * 0.45, - by * 0.62), ink, gw * 1.6)
		CampaignUnit.Kind.AT:
			ci.draw_polyline(PackedVector2Array([at + Vector2( - bx, by), at + Vector2(0, - by), 
				at + Vector2(bx, by)]), ink, gw)
		CampaignUnit.Kind.MORTAR:
			ci.draw_arc(at + Vector2(0, by * 0.45), 1.8 * scale, 0.0, TAU, 12, ink, gw)
			ci.draw_line(at + Vector2(0, by * 0.2), at + Vector2(0, - by * 0.7), ink, gw)
			ci.draw_polyline(PackedVector2Array([at + Vector2(-2.4 * scale, - by * 0.35), 
				at + Vector2(0, - by * 0.75), at + Vector2(2.4 * scale, - by * 0.35)]), ink, gw)
		CampaignUnit.Kind.RECON:
			ci.draw_line(at + Vector2( - bx, by), at + Vector2(bx, - by), ink, gw)
		CampaignUnit.Kind.TANKS:
			_oval(ci, at, bx * 0.6, by * 0.48, ink, gw)
		CampaignUnit.Kind.IFV:
			_x(ci, at, bx, by, ink, gw)
			_oval(ci, at, bx * 0.6, by * 0.48, ink, gw)
		CampaignUnit.Kind.ENGINEERS:

			var top_y: = - by * 0.3
			ci.draw_line(at + Vector2( - bx * 0.62, top_y), at + Vector2(bx * 0.62, top_y), ink, gw)
			for k in 3:
				var x: = (float(k) - 1.0) * bx * 0.62
				ci.draw_line(at + Vector2(x, top_y), at + Vector2(x, by * 0.42), ink, gw)
		CampaignUnit.Kind.ARTILLERY:
			ci.draw_circle(at, 2.2 * scale, ink)
		CampaignUnit.Kind.GRAD:

			ci.draw_circle(at + Vector2(0, by * 0.3), 1.9 * scale, ink)
			ci.draw_line(at + Vector2(0, by * 0.05), at + Vector2(0, - by * 0.7), ink, gw)
			ci.draw_polyline(PackedVector2Array([at + Vector2(-2.2 * scale, - by * 0.38), 
				at + Vector2(0, - by * 0.72), at + Vector2(2.2 * scale, - by * 0.38)]), ink, gw)
		CampaignUnit.Kind.AMMO:

			ci.draw_line(at + Vector2( - bx, by * 0.55), at + Vector2(bx, by * 0.55), ink, gw)
			ci.draw_rect(Rect2(at + Vector2(-1.3 * scale, - by * 0.25), Vector2(2.6 * scale, by * 0.6)), ink)
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(-1.3 * scale, - by * 0.25), 
				at + Vector2(0, - by * 0.62), at + Vector2(1.3 * scale, - by * 0.25)]), ink)
		CampaignUnit.Kind.RADAR:

			ci.draw_arc(at + Vector2( - bx * 0.15, - by * 0.1), by * 0.62, - PI * 0.95, - PI * 0.05, 10, ink, gw)
			ci.draw_line(at + Vector2( - bx * 0.15, - by * 0.1), at + Vector2( - bx * 0.15, by * 0.62), ink, gw)
			ci.draw_line(at + Vector2( - bx * 0.15, - by * 0.1), at + Vector2(bx * 0.5, - by * 0.55), ink, gw * 0.8)
		CampaignUnit.Kind.HELI:

			var hx: = bx * 0.62
			var hy: = by * 0.5
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2( - hx, - hy), at, at + Vector2( - hx, hy)]), ink)
			ci.draw_colored_polygon(PackedVector2Array([at + Vector2(hx, - hy), at, at + Vector2(hx, hy)]), ink)
		CampaignUnit.Kind.AA:

			ci.draw_arc(at + Vector2(0, by * 0.7), bx * 0.7, PI, TAU, 14, ink, gw)
		CampaignUnit.Kind.APC:

			_oval(ci, at + Vector2(0, - by * 0.08), bx * 0.6, by * 0.4, ink, gw)
			ci.draw_line(at + Vector2( - bx * 0.5, by * 0.55), at + Vector2(bx * 0.5, by * 0.55), ink, gw)



static func draw_size(ci: CanvasItem, at: Vector2, own: bool, size: int, scale: float, ink: Color) -> void :
	var h: = H * scale

	var top: = at.y - (h * 0.5 if own else h * 0.68) - 3.5 * scale
	match size:
		Size.SECTION:
			for k in 2:
				ci.draw_circle(Vector2(at.x + (float(k) - 0.5) * 3.6 * scale, top), 1.05 * scale, ink)
		Size.PLATOON:
			for k in 3:
				ci.draw_circle(Vector2(at.x + (float(k) - 1.0) * 3.6 * scale, top), 1.05 * scale, ink)
		Size.COMPANY:
			ci.draw_line(Vector2(at.x, top - 2.5 * scale), Vector2(at.x, top + 1.5 * scale), ink, 1.3 * scale)


static func _x(ci: CanvasItem, at: Vector2, bx: float, by: float, ink: Color, w: float) -> void :
	ci.draw_line(at + Vector2( - bx, - by), at + Vector2(bx, by), ink, w)
	ci.draw_line(at + Vector2(bx, - by), at + Vector2( - bx, by), ink, w)


static func _oval(ci: CanvasItem, at: Vector2, rx: float, ry: float, ink: Color, w: float) -> void :
	var pts: = PackedVector2Array()
	for k in 25:
		var t: = TAU * float(k) / 24.0
		pts.append(at + Vector2(cos(t) * rx, sin(t) * ry))
	ci.draw_polyline(pts, ink, w)


static func _dashed(ci: CanvasItem, a: Vector2, b: Vector2, c: Color, w: float) -> void :
	var len: = a.distance_to(b)
	var dir: = (b - a) / maxf(len, 0.001)
	var t: = 0.0
	while t < len:
		ci.draw_line(a + dir * t, a + dir * minf(t + 2.6, len), c, w)
		t += 4.6
