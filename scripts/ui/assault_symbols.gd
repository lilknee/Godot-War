class_name AssaultSymbols
extends RefCounted


















const SIZE: = Vector2(32.0, 24.0)
const HEAD_L: = 4.6
const HEAD_W: = 2.4



static func draw(c: CanvasItem, i: int, o: Vector2, k: float, ours: Color, theirs: Color) -> void :
	var w: = 1.5 * (0.5 + 0.5 * k)
	match i:
		AssaultPlay.Play.DEFAULT:
			_line(c, o, k, [12.5, 22.0, 12.5, 11.5, 8.5, 11.5, 16.0, 2.5, 23.5, 11.5, 19.5, 11.5, 19.5, 22.0], ours, w)
		AssaultPlay.Play.AUTO:
			var px: = int(round(7.0 * maxf(k, 1.0)))
			var tw: = Dossier.width(Dossier.caps_font, "AUTO", px)
			Dossier.words(c, Dossier.caps_font, o + Vector2((SIZE.x * k - tw) * 0.5, 14.8 * k), "AUTO", px, ours)
		AssaultPlay.Play.ASSAULT:
			_diamond(c, o, k, 12.0, 4.6, 3.2, theirs, w)
			_line(c, o, k, [9.6, 22.5, 9.6, 15.0, 6.6, 15.0, 12.0, 9.6, 17.4, 15.0, 14.4, 15.0, 14.4, 22.5], ours, w)
			var p: = _cubic(Vector2(23.5, 22.5), Vector2(27.6, 19.0), Vector2(28.2, 12.5), Vector2(26.4, 9.0))
			p.append_array(_cubic(Vector2(26.4, 9.0), Vector2(25.0, 6.2), Vector2(22.8, 4.9), Vector2(20.2, 4.7)).slice(1))
			_path(c, o, k, p, ours, w)
			_head(c, o, k, Vector2(16.3, 4.7), 180.0, ours)
		AssaultPlay.Play.PINCER:
			_diamond(c, o, k, 16.0, 5.2, 3.2, theirs, w)
			for s: float in [-1.0, 1.0]:
				var x: = 16.0 + s * 9.0
				var p: = PackedVector2Array([Vector2(x, 22.5)])
				p.append_array(_cubic(Vector2(x, 14.0), Vector2(x, 10.4), Vector2(x - s * 1.6, 8.5), Vector2(x - s * 3.4, 7.6)))
				_path(c, o, k, p, ours, w)
				_head(c, o, k, Vector2(16.0 + s * 3.3, 6.45), -26.6 if s < 0.0 else 206.6, ours)
		AssaultPlay.Play.LINE:
			_line(c, o, k, [4.5, 3.2, 27.5, 3.2], theirs, w * 1.2)
			for x: float in [8.0, 16.0, 24.0]:
				_line(c, o, k, [x, 22.0, x, 9.4], ours, w)
				_head(c, o, k, Vector2(x, 5.6), -90.0, ours)
		AssaultPlay.Play.SMOKE:
			_line(c, o, k, [10.0, 3.0, 22.0, 3.0], theirs, w * 1.2)

			var soft: = Color(ours, ours.a * 0.8)
			for x: float in [5.5, 10.0, 22.0, 26.5]:
				var p: = _cubic(Vector2(x, 18.0), Vector2(x - 1.7, 16.1), Vector2(x + 1.7, 16.1), Vector2(x, 14.2))
				p.append_array(_cubic(Vector2(x, 14.2), Vector2(x - 1.7, 12.3), Vector2(x + 1.7, 12.3), Vector2(x, 10.4)).slice(1))
				_path(c, o, k, p, soft, w * 0.8)
			_line(c, o, k, [16.0, 22.5, 16.0, 9.6], ours, w)
			_head(c, o, k, Vector2(16.0, 5.6), -90.0, ours)
		AssaultPlay.Play.TRENCH:
			_line(c, o, k, [11.5, 6.0, 15.5, 6.0, 15.5, 10.6, 20.0, 10.6, 20.0, 6.0, 24.5, 6.0, 24.5, 10.6, 29.0, 10.6], theirs, w)
			_line(c, o, k, [5.0, 22.5, 5.0, 8.3, 7.4, 8.3], ours, w)
			_head(c, o, k, Vector2(11.2, 8.3), 0.0, ours)
		AssaultPlay.Play.BREACH:
			_line(c, o, k, [13.4, 17.6, 9.0, 17.6, 9.0, 8.6, 23.0, 8.6, 23.0, 17.6, 18.6, 17.6], theirs, w)
			_line(c, o, k, [6.6, 8.9, 16.0, 1.6, 25.4, 8.9], theirs, w)
			_line(c, o, k, [16.0, 23.0, 16.0, 15.2], ours, w)
			_head(c, o, k, Vector2(16.0, 11.2), -90.0, ours)
		AssaultPlay.Play.BUNKER:
			_line(c, o, k, [12.5, 2.8, 19.5, 2.8, 19.5, 8.2, 12.5, 8.2, 12.5, 2.8], theirs, w)

			var faint: = Color(theirs, theirs.a * 0.72)
			c.draw_dashed_line(o + Vector2(13.4, 9.8) * k, o + Vector2(9.6, 16.2) * k, faint, w * 0.75, 1.8 * k, true, true)
			c.draw_dashed_line(o + Vector2(18.6, 9.8) * k, o + Vector2(22.4, 16.2) * k, faint, w * 0.75, 1.8 * k, true, true)
			var arc: = _quad(Vector2(9.6, 16.2), Vector2(16.0, 19.6), Vector2(22.4, 16.2))
			for j in range(0, arc.size() - 1, 2):
				c.draw_line(o + arc[j] * k, o + arc[j + 1] * k, faint, w * 0.75, true)
			var p: = PackedVector2Array([Vector2(5.5, 22.5)])
			p.append_array(_cubic(Vector2(19.5, 22.5), Vector2(26.5, 22.5), Vector2(29.2, 17.0), Vector2(28.6, 11.0)))
			p.append_array(_cubic(Vector2(28.6, 11.0), Vector2(28.2, 7.4), Vector2(26.2, 5.6), Vector2(24.0, 5.5)).slice(1))
			_path(c, o, k, p, ours, w)
			_head(c, o, k, Vector2(20.4, 5.5), 180.0, ours)
		AssaultPlay.Play.CREEP:
			c.draw_dashed_line(o + Vector2(16.0, 22.5) * k, o + Vector2(16.0, 9.2) * k, ours, w, 3.3 * k, true, true)
			_line(c, o, k, [11.5, 8.6, 16.0, 3.2, 20.5, 8.6], ours, w)
		AssaultPlay.Play.RUSH:
			_line(c, o, k, [4.5, 12.2, 10.6, 12.2, 12.8, 8.4], theirs, w * 1.2)
			_line(c, o, k, [27.5, 12.2, 21.4, 12.2, 19.2, 8.4], theirs, w * 1.2)
			_line(c, o, k, [16.0, 22.5, 16.0, 7.0], ours, w * 1.4)
			_head(c, o, k, Vector2(16.0, 2.0), -90.0, ours, 5.4, 3.0)
		AssaultPlay.Play.SUPPORT:
			_line(c, o, k, [9.5, 14.0, 22.5, 14.0], ours, w)
			_line(c, o, k, [5.3, 7.8, 9.5, 14.0, 5.2, 20.8], ours, w)
			_line(c, o, k, [26.7, 7.8, 22.5, 14.0, 26.8, 20.8], ours, w)
			_head(c, o, k, Vector2(3.7, 5.4), -124.0, ours)
			_head(c, o, k, Vector2(28.3, 5.4), -56.0, ours)


static func _line(c: CanvasItem, o: Vector2, k: float, xy: Array, col: Color, w: float) -> void :
	var p: = PackedVector2Array()
	for j in range(0, xy.size(), 2):
		p.append(Vector2(float(xy[j]), float(xy[j + 1])))
	_path(c, o, k, p, col, w)


static func _path(c: CanvasItem, o: Vector2, k: float, p: PackedVector2Array, col: Color, w: float) -> void :
	var q: = PackedVector2Array()
	for v in p:
		q.append(o + v * k)
	if q.size() >= 2:
		c.draw_polyline(q, col, w, true)


static func _diamond(c: CanvasItem, o: Vector2, k: float, cx: float, cy: float, r: float, col: Color, w: float) -> void :
	_line(c, o, k, [cx, cy - r, cx + r, cy, cx, cy + r, cx - r, cy, cx, cy - r], col, w)



static func _head(c: CanvasItem, o: Vector2, k: float, tip: Vector2, deg: float, col: Color, l: = HEAD_L, wd: = HEAD_W) -> void :
	var a: = deg_to_rad(deg)
	var d: = Vector2(cos(a), sin(a))
	var n: = Vector2( - d.y, d.x)
	var b: = tip - d * l
	c.draw_colored_polygon(PackedVector2Array([o + tip * k, o + (b + n * wd) * k, o + (b - n * wd) * k]), col)


static func _cubic(p0: Vector2, c1: Vector2, c2: Vector2, p1: Vector2, n: = 10) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for j in n + 1:
		var t: = float(j) / float(n)
		var u: = 1.0 - t
		out.append(p0 * (u * u * u) + c1 * (3.0 * u * u * t) + c2 * (3.0 * u * t * t) + p1 * (t * t * t))
	return out


static func _quad(p0: Vector2, c1: Vector2, p1: Vector2, n: = 10) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for j in n + 1:
		var t: = float(j) / float(n)
		var u: = 1.0 - t
		out.append(p0 * (u * u) + c1 * (2.0 * u * t) + p1 * (t * t))
	return out
