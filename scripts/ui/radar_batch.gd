class_name RadarBatch
extends RefCounted




















static var old: = UserArgs.args.has("--oldradardraw")

var _pts: = PackedVector2Array()
var _cols: = PackedColorArray()
var _idx: = PackedInt32Array()


var _seg: = PackedVector2Array()
var _seg_key: = PackedInt32Array()
var _keys: Array = []


func clear() -> void :
	_pts.clear()
	_cols.clear()
	_idx.clear()
	_seg.clear()
	_seg_key.clear()
	_keys.clear()


func is_empty() -> bool:
	return _idx.is_empty() and _seg.is_empty()



func tri(a: Vector2, b: Vector2, c: Vector2, col: Color) -> void :
	var n: = _pts.size()
	_pts.append(a)
	_pts.append(b)
	_pts.append(c)
	_cols.append(col)
	_cols.append(col)
	_cols.append(col)
	_idx.append(n)
	_idx.append(n + 1)
	_idx.append(n + 2)



func quad(a: Vector2, b: Vector2, c: Vector2, d: Vector2, col: Color) -> void :
	var n: = _pts.size()
	_pts.append(a)
	_pts.append(b)
	_pts.append(c)
	_pts.append(d)
	_cols.append(col)
	_cols.append(col)
	_cols.append(col)
	_cols.append(col)
	_idx.append(n)
	_idx.append(n + 1)
	_idx.append(n + 2)
	_idx.append(n)
	_idx.append(n + 2)
	_idx.append(n + 3)



func outline(points: PackedVector2Array, col: Color, width: float, closed: = true) -> void :
	var n: = points.size()
	if n < 2:
		return
	var k: = _key(col, width)
	var last: = n if closed else n - 1
	for i in last:
		_seg.append(points[i])
		_seg.append(points[(i + 1) % n])
		_seg_key.append(k)



func line(a: Vector2, b: Vector2, col: Color, width: float) -> void :
	_seg.append(a)
	_seg.append(b)
	_seg_key.append(_key(col, width))


func _key(col: Color, width: float) -> int:
	for i in _keys.size():
		var key: Array = _keys[i]
		if key[0] == col and float(key[1]) == width:
			return i
	_keys.append([col, width])
	return _keys.size() - 1



func triangles() -> int:
	return _idx.size() / 3


func segments() -> int:
	return _seg_key.size()




func flush(cv: CanvasItem) -> void :
	if not _idx.is_empty():
		RenderingServer.canvas_item_add_triangle_array(cv.get_canvas_item(), _idx, _pts, _cols)
	if _keys.size() == 1:
		cv.draw_multiline(_seg, _keys[0][0], float(_keys[0][1]), true)
	elif _keys.size() > 1:
		for k in _keys.size():
			var segs: = PackedVector2Array()
			for s in _seg_key.size():
				if _seg_key[s] == k:
					segs.append(_seg[s * 2])
					segs.append(_seg[s * 2 + 1])
			cv.draw_multiline(segs, _keys[k][0], float(_keys[k][1]), true)
	clear()
