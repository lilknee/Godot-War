class_name RtsDanger
extends RefCounted
















const CELL: = 8.0

const FLOOR: = 0.02

var cmd: RtsCommander = null

var _g: = {}

var _t: = {}

var stamps: = {}


func setup(c: RtsCommander) -> void :
	cmd = c


static func _cell(at: Vector3) -> Vector2i:
	return Vector2i(int(floor(at.x / CELL)), int(floor(at.z / CELL)))



func stamp(team: int, at: Vector3, w: float) -> void :
	if w <= 0.0:
		return
	_decay(team)
	var g: Dictionary = _g.get(team, {})
	var r: float = maxf(RtsSettings.i().ai_danger_radius, CELL * 0.5)
	var k: = int(ceil(r / CELL))
	var c0: = _cell(at)
	for dz in range( - k, k + 1):
		for dx in range( - k, k + 1):
			var c: = c0 + Vector2i(dx, dz)
			var mid: = Vector3((float(c.x) + 0.5) * CELL, 0.0, (float(c.y) + 0.5) * CELL)
			var d: = Vector2(mid.x - at.x, mid.z - at.z).length()
			if d > r:
				continue
			g[c] = float(g.get(c, 0.0)) + w * (1.0 - 0.6 * d / r)
	_g[team] = g
	stamps[team] = int(stamps.get(team, 0)) + 1


func _decay(team: int) -> void :
	var now: = cmd._now()
	var last: = float(_t.get(team, now))
	_t[team] = now
	var dt: = now - last
	if dt <= 0.5:
		return
	var f: = pow(0.5, dt / maxf(RtsSettings.i().ai_danger_life, 1.0))
	var g: Dictionary = _g.get(team, {})
	for c in g.keys():
		var v: float = float(g[c]) * f
		if v < FLOOR:
			g.erase(c)
		else:
			g[c] = v



func at(team: int, p: Vector3) -> float:
	var g: Dictionary = _g.get(team, {})
	if g.is_empty():
		return 0.0
	return float(g.get(_cell(p), 0.0))







const STAMP_SUM: = 6.6


func sum_within(team: int, at: Vector3, r: float) -> float:
	var g: Dictionary = _g.get(team, {})
	if g.is_empty():
		return 0.0
	var k: = int(ceil(r / CELL))
	var c0: = _cell(at)
	var sum: = 0.0
	var r2: = r * r
	for dz in range( - k, k + 1):
		for dx in range( - k, k + 1):
			var c: = c0 + Vector2i(dx, dz)
			if not g.has(c):
				continue
			var mid: = Vector3((float(c.x) + 0.5) * CELL, 0.0, (float(c.y) + 0.5) * CELL)
			var dd: = (mid.x - at.x) * (mid.x - at.x) + (mid.z - at.z) * (mid.z - at.z)
			if dd <= r2:
				sum += float(g[c])
	return sum



func deaths_within(team: int, at: Vector3, r: float) -> float:
	return sum_within(team, at, r) / STAMP_SUM




func along(team: int, a: Vector3, b: Vector3) -> Dictionary:
	var g: Dictionary = _g.get(team, {})
	if g.is_empty():
		return {"peak": 0.0, "sum": 0.0}
	var d: = Vector2(b.x - a.x, b.z - a.z).length()
	var n: = maxi(int(d / CELL), 1)
	var peak: = 0.0
	var sum: = 0.0
	for i in n + 1:
		var p: = a.lerp(b, float(i) / float(n))
		var v: = float(g.get(_cell(p), 0.0))
		peak = maxf(peak, v)
		sum += v
	return {"peak": peak, "sum": sum}




func update(team: int) -> void :
	_decay(team)
	if cmd.game == null or cmd.game.get("trench") == null:
		return
	var tn = cmd.game.trench
	if tn == null or not ("mines" in tn):
		return
	var g: Dictionary = _g.get(team, {})
	for c in tn.mines:
		var m: Dictionary = tn.mines[c]
		if int(m.get("team", team)) == team or not bool(m.get("spotted", false)):
			continue
		var p: Vector3 = tn.centre_of(c)
		var cc: = _cell(p)
		g[cc] = maxf(float(g.get(cc, 0.0)), 1.5)

	for at: Vector3 in preload("res://scripts/weapons/ied_field.gd").found_by(cmd.game, team):
		var ci: = _cell(at)
		g[ci] = maxf(float(g.get(ci, 0.0)), 1.5)
	_g[team] = g



func note_death(team: int, at: Vector3, seen_near: bool) -> void :
	stamp(team, at, 0.35 if seen_near else 1.0)


func cells(team: int) -> int:
	return (_g.get(team, {}) as Dictionary).size()
