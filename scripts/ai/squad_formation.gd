class_name SquadFormation
extends RefCounted
























enum Shape{AUTO, WEDGE, LINE, FILE, STAGGERED, ECHELON_L, ECHELON_R, FREEFORM}
const NAME: = ["AUTO", "WEDGE", "LINE", "FILE", "STAGGERED", "ECHELON L", "ECHELON R", "FREEFORM"]

const PICKS: = [Shape.AUTO, Shape.FREEFORM, Shape.WEDGE, Shape.LINE, Shape.FILE, Shape.STAGGERED, 
	Shape.ECHELON_L, Shape.ECHELON_R]
static var freeform_on: bool = not UserArgs.args.has("--nofreeform")

const FREE_SCATTER: = [Vector2(0.75, -0.55), Vector2(-0.85, -0.75), Vector2(0.3, -1.35), Vector2(-0.25, -1.9), 
	Vector2(1.05, -1.65), Vector2(-1.15, -1.6), Vector2(0.55, -2.45), Vector2(-0.65, -2.6)]



static func picks() -> Array:
	if freeform_on:
		return PICKS
	var out: Array = PICKS.duplicate()
	out.erase(Shape.FREEFORM)
	return out



const OPEN: = 5.0
const CLOSE: = 2.6




const NARROW_IN: = 7.0
const NARROW_OUT: = 9.5
const HALF_IN: = 15.0
const HALF_OUT: = 19.0

const HOLD: = 2.5

const PROBE: = 11.0





static func offset(shape: int, i: int, spacing: float) -> Vector2:
	if i <= 0:
		return Vector2.ZERO
	var rank: = (i + 1) / 2
	var side: = -1.0 if i % 2 == 1 else 1.0
	match shape:
		Shape.WEDGE:
			return Vector2(side * float(rank) * spacing * 0.86, 
				- float(rank) * spacing * 0.78)
		Shape.LINE:

			return Vector2(side * float(rank) * spacing, -0.9)
		Shape.FILE:
			return Vector2(0.0, - float(i) * spacing * 0.72)
		Shape.STAGGERED:
			return Vector2(side * spacing * 0.34, - float(i) * spacing * 0.62)
		Shape.ECHELON_L:
			return Vector2( - float(i) * spacing * 0.7, - float(i) * spacing * 0.7)
		Shape.ECHELON_R:
			return Vector2(float(i) * spacing * 0.7, - float(i) * spacing * 0.7)
		Shape.FREEFORM:

			var fo: Vector2 = FREE_SCATTER[(i - 1) % FREE_SCATTER.size()]
			return Vector2(fo.x * spacing, (fo.y - 2.6 * float((i - 1) / FREE_SCATTER.size())) * spacing)
	return Vector2(0.0, - float(i) * spacing * 0.72)












const TEAM_BACK: = 2.6
const TEAM_SIDE: = 1.1


const TEAM_SIDE_3: = 1.6
const TEAM_GAP: = 0.7


static func team_offset(shape: int, i: int, spacing: float, sizes: PackedInt32Array) -> Vector2:
	if i <= 0 or sizes.size() < 2:
		return offset(shape, i, spacing)
	var t: = 0
	var j: = i
	while t < sizes.size() - 1 and j >= sizes[t]:
		j -= sizes[t]
		t += 1
	match shape:
		Shape.WEDGE:
			var at: = Vector2.ZERO
			if t > 0:
				var side: = 1.0 if t % 2 == 1 else -1.0
				var wide: = TEAM_SIDE if sizes.size() < 3 else TEAM_SIDE_3
				at = Vector2(side * wide * spacing, - TEAM_BACK * spacing * float((t + 1) / 2))
			return at + offset(Shape.WEDGE, j, spacing)
		Shape.LINE:

			if t == 0:
				return Vector2( - float(j) * spacing, -0.9)
			var before: = 0
			for k in range(1, t):
				before += sizes[k]
			return Vector2((TEAM_GAP + 1.0 + float(before + j)) * spacing, -0.9)
	var k: = float(i) + TEAM_GAP * float(t)
	match shape:
		Shape.FILE:
			return Vector2(0.0, - k * spacing * 0.72)
		Shape.STAGGERED:
			var sd: = -1.0 if i % 2 == 1 else 1.0
			return Vector2(sd * spacing * 0.34, - k * spacing * 0.62)
		Shape.ECHELON_L:
			return Vector2( - k * spacing * 0.7, - k * spacing * 0.7)
		Shape.ECHELON_R:
			return Vector2(k * spacing * 0.7, - k * spacing * 0.7)
	return Vector2(0.0, - k * spacing * 0.72)



static func place(leader: Vector3, ahead: Vector3, off: Vector2) -> Vector3:
	var f: = Vector3(ahead.x, 0.0, ahead.z)
	f = f.normalized() if f.length_squared() > 1e-06 else Vector3.FORWARD
	var right: = Vector3( - f.z, 0.0, f.x)
	return leader + right * off.x + f * off.y






static func sector(shape: int, i: int, n: int, ahead: Vector3) -> Vector3:
	var f: = Vector3(ahead.x, 0.0, ahead.z)
	f = f.normalized() if f.length_squared() > 1e-06 else Vector3.FORWARD
	if i <= 0:
		return f
	var right: = Vector3( - f.z, 0.0, f.x)
	if i == n - 1 and n >= 4:
		return - f
	var side: = -1.0 if i % 2 == 1 else 1.0
	if shape == Shape.FILE or shape == Shape.STAGGERED:

		return (right * side + f * 0.25).normalized()
	if shape == Shape.ECHELON_L:
		side = -1.0
	elif shape == Shape.ECHELON_R:
		side = 1.0
	return (right * side * 0.8 + f * 0.6).normalized()





static func width(map: TacticalMap, at: Vector3, ahead: Vector3) -> float:
	if map == null or not map.covers(at):
		return PROBE * 2.0
	var f: = Vector3(ahead.x, 0.0, ahead.z)
	f = f.normalized() if f.length_squared() > 1e-06 else Vector3.FORWARD
	var right: = Vector3( - f.z, 0.0, f.x)
	var best: = INF
	for along: float in [0.0, 6.0]:
		var c: Vector3 = at + f * along
		if not map.covers(c):
			continue
		var w: = 0.0
		for sd: float in [-1.0, 1.0]:
			var reach: = 0.0
			var step: = 1.0
			while reach < PROBE:
				var p: Vector3 = c + right * (sd * (reach + step))
				if not map.covers(p) or map.is_solid_world(p):
					break
				reach += step
			w += reach
		best = minf(best, w)
	return best if best < INF else PROBE * 2.0




static func auto_for(w: float, now: int) -> int:
	match now:
		Shape.FILE:
			if w < NARROW_OUT:
				return Shape.FILE
			return Shape.STAGGERED if w < HALF_OUT else Shape.WEDGE
		Shape.STAGGERED:
			if w < NARROW_IN:
				return Shape.FILE
			return Shape.STAGGERED if w < HALF_OUT else Shape.WEDGE
		_:
			if w < NARROW_IN:
				return Shape.FILE
			return Shape.STAGGERED if w < HALF_IN else Shape.WEDGE




static func spacing_for(shape: int, w: float) -> float:
	if shape == Shape.FILE or shape == Shape.STAGGERED:
		return clampf(w * 0.3, CLOSE, OPEN * 0.8)
	return clampf(w * 0.24, CLOSE + 0.8, OPEN)
