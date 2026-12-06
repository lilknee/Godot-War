class_name FrontLineSight
extends RefCounted
































static var enabled: bool = not UserArgs.args.has("--nofrontsight")


const BAND: = 100.0


const KEEP: = 125.0


const CELL: = 100.0
const OWN_T: = 0.2


var side: = 0
var _own: = PackedFloat32Array()
var _cols: = 0
var _rows: = 0
var _t: = 0.0
var _sgn: = 1.0

var _pts: = PackedVector2Array()

var _cells: = {}

var _near: = PackedByteArray()

var _fed_by: = 0
var _fed_n: = -1


func _init(for_side: = 0) -> void :
	side = for_side






func feed(own: PackedFloat32Array, cols: int, rows: int, pts: PackedVector2Array, grand: bool) -> void :
	_own = own
	_cols = cols
	_rows = rows if rows > 0 else own.size() / maxi(cols, 1)
	if _cols <= 0 or _rows <= 0 or own.size() < _cols * _rows:
		_cols = 0
		return
	_t = OWN_T if grand else 0.0
	_sgn = 1.0 if side == 0 else -1.0
	if pts == _pts and _near.size() == _cols * _rows:
		return
	_pts = pts
	_file()




func from_snap(c) -> bool:
	var sn: Dictionary = c.snap
	if sn.is_empty() or not sn.has("own"):
		return false
	var by: int = c.get_instance_id()
	if int(c.publish_n) == _fed_n and by == _fed_by:
		return _cols > 0
	_fed_n = int(c.publish_n)
	_fed_by = by
	var lines: Array = sn.get("lines_of", [])
	var pts: PackedVector2Array = lines[side] if lines.size() > side else sn.get("lines", PackedVector2Array())
	feed(sn.own, int(sn.get("cols", 0)), int(sn.get("rows", 0)), pts, bool(sn.get("grand", false)))
	return _cols > 0


func _file() -> void :
	_cells.clear()
	_near.resize(_cols * _rows)
	_near.fill(0)
	for s in range(0, _pts.size() - 1, 2):
		var m: = (_pts[s] + _pts[s + 1]) * 0.5
		var k: = clampi(int(m.y / CELL), 0, _rows - 1) * _cols + clampi(int(m.x / CELL), 0, _cols - 1)
		var got = _cells.get(k)
		var list: PackedInt32Array = got if got != null else PackedInt32Array()
		list.append(s)
		_cells[k] = list
	for k in _cells:
		var i: int = int(k) % _cols
		var j: int = int(k) / _cols
		for jj in range(maxi(j - 2, 0), mini(j + 3, _rows)):
			for ii in range(maxi(i - 2, 0), mini(i + 3, _cols)):
				_near[jj * _cols + ii] = 1






func covers(p: Vector2, r: = BAND) -> bool:
	if _cols <= 0:
		return false
	var i: = clampi(int(p.x / CELL), 0, _cols - 1)
	var j: = clampi(int(p.y / CELL), 0, _rows - 1)
	var k: = j * _cols + i
	if _own[k] * _sgn > _t:
		return true
	if _near[k] == 0:
		return false
	var r2: = r * r
	for jj in range(maxi(j - 2, 0), mini(j + 3, _rows)):
		for ii in range(maxi(i - 2, 0), mini(i + 3, _cols)):
			var got = _cells.get(jj * _cols + ii)
			if got == null:
				continue
			for s in got:
				if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p, _pts[s], _pts[s + 1])) <= r2:
					return true
	return false





func deep(p: Vector2, d: float) -> bool:
	if _cols <= 0:
		return false
	var i: = clampi(int(p.x / CELL), 0, _cols - 1)
	var j: = clampi(int(p.y / CELL), 0, _rows - 1)
	if _own[j * _cols + i] * _sgn <= _t:
		return false
	var reach: = int(floor((d + 70.72) / CELL + 1.0))
	var d2: = d * d
	for jj in range(maxi(j - reach, 0), mini(j + reach + 1, _rows)):
		for ii in range(maxi(i - reach, 0), mini(i + reach + 1, _cols)):
			var got = _cells.get(jj * _cols + ii)
			if got == null:
				continue
			for s in got:
				if p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p, _pts[s], _pts[s + 1])) < d2:
					return false
	return true



func segments() -> int:
	return _pts.size() / 2







static func paper(w) -> void :
	if not enabled or w.own.is_empty():
		return
	var bands: Array = w._front_sight
	for sd in 2:


		bands[sd].feed(w.rule_field(), w.ccols, w.crows, w.rule_lines_of(sd), w.grand)
	for e in w.units:
		if e.empty():
			continue
		var sd: int = 1 - int(e.side)
		if sd >= 0 and sd <= 1 and bands[sd].covers(e.pos):
			w.know(sd, e)
