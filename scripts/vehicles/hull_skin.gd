class_name HullSkin
extends RefCounted
























const PATH: = "res://Assets/Vehicles/skin/skin.res"



const CELL: = 0.1
const Q_TOP: = 0.02
const Q_IN: = 0.01
const NONE: = 255

const SIDE_HIGH: = 2.3

static var _loaded: = false
static var _maps: = {}



class Map:
	const CELL: = 0.1
	const Q_TOP: = 0.02
	const Q_IN: = 0.01
	const NONE: = 255


	const TOP_BAND: = Vector2(0.92, 1.42)
	const TOP_IN: = 0.1


	const CREST_BAND: = Vector2(0.95, 1.85)
	const CREST_AIM: = 1.5
	var box: = Vector3.ZERO
	var nx: = 0
	var nz: = 0
	var ny: = 0
	var top: = PackedByteArray()
	var gtop: = PackedByteArray()
	var left: = PackedByteArray()
	var right: = PackedByteArray()
	var gleft: = PackedByteArray()
	var gright: = PackedByteArray()
	var tail: = PackedByteArray()
	var gtail: = PackedByteArray()

	func _xi(x: float) -> int:
		return int(floor((x + box.x * 0.5) / CELL))

	func _zi(z: float) -> int:
		return int(floor((z + box.z * 0.5) / CELL))


	func top_at(x: float, z: float) -> float:
		var i: = _xi(x)
		var j: = _zi(z)
		if i < 0 or j < 0 or i >= nx or j >= nz:
			return 0.0
		return float(top[j * nx + i]) * Q_TOP


	func gear_top_at(x: float, z: float) -> float:
		var i: = _xi(x)
		var j: = _zi(z)
		if i < 0 or j < 0 or i >= nx or j >= nz:
			return 0.0
		return float(gtop[j * nx + i]) * Q_TOP


	func high_at(x: float, z: float) -> float:
		return maxf(top_at(x, z), gear_top_at(x, z))

	func _side(a: PackedByteArray, y: float, z: float) -> float:
		var j: = _zi(z)
		var k: = int(floor(y / CELL))
		if j < 0 or k < 0 or j >= nz or k >= ny:
			return 0.0
		var c: = a[k * nz + j]
		return 0.0 if c == NONE else box.x * 0.5 - float(c) * Q_IN



	func side_at(sgn: float, y: float, z: float) -> float:
		return _side(right if sgn >= 0.0 else left, y, z)

	func gear_side_at(sgn: float, y: float, z: float) -> float:
		return _side(gright if sgn >= 0.0 else gleft, y, z)

	func _tail(a: PackedByteArray, x: float, y: float) -> float:
		var i: = _xi(x)
		var k: = int(floor(y / CELL))
		if i < 0 or k < 0 or i >= nx or k >= ny:
			return 0.0
		var c: = a[k * nx + i]
		return 0.0 if c == NONE else box.z * 0.5 - float(c) * Q_IN


	func tail_at(x: float, y: float) -> float:
		return _tail(tail, x, y)

	func gear_tail_at(x: float, y: float) -> float:
		return _tail(gtail, x, y)





	func touch(at: Vector3, feet_y: float) -> Array:
		var hw: = box.x * 0.5
		var hl: = box.z * 0.5
		var dx: = absf(at.x) - hw
		var dz: = absf(at.z) - hl
		var y: = at.y
		if dz > dx and at.z > 0.0:
			var x: = clampf(at.x, - hw + 0.15, hw - 0.15)
			var f: = _face_tail(x, y)
			if f.x <= 0.0:
				return [Vector3.ZERO, Vector3.BACK, false, false]
			var rest: = _rest(x, f.x, 0.0, -1.0, feet_y, y)
			if rest.y > 0.0:
				return [Vector3(x, rest.y, rest.x), Vector3.UP, true, true]
			return [Vector3(x, f.y, f.x), Vector3(0.0, 0.0, 1.0), false, true]
		if dz > dx:

			return [Vector3.ZERO, Vector3.FORWARD, false, false]
		var sgn: = 1.0 if at.x >= 0.0 else -1.0
		var z: = clampf(at.z, - hl + 0.2, hl - 0.2)
		var g: = _face_side(sgn, y, z)
		if g.x <= 0.0:
			return [Vector3.ZERO, Vector3(sgn, 0.0, 0.0), false, false]
		var rest2: = _rest(g.x * sgn, z, - sgn, 0.0, feet_y, y)
		if rest2.y > 0.0:
			return [Vector3(rest2.x, rest2.y, z), Vector3.UP, true, true]
		return [Vector3(g.x * sgn, g.y, z), Vector3(sgn, 0.0, 0.0), false, true]




	func _face_tail(x: float, y: float) -> Vector2:
		var best: = Vector2.ZERO
		for d in [0, 1, -1, 2, -2]:
			var yy: = y + float(d) * CELL
			var b: = tail_at(x, yy)
			if b > best.x + 0.03 and b >= gear_tail_at(x, yy) - 0.02:
				best = Vector2(b, yy)
		if best.x > 0.0:
			return best
		for d2 in [-3, -4, -5, -6]:
			var y2: = y + float(d2) * CELL
			var b2: = tail_at(x, y2)
			if b2 > 0.0 and b2 >= gear_tail_at(x, y2) - 0.02:
				return Vector2(b2, y2)
		return Vector2.ZERO

	func _face_side(sgn: float, y: float, z: float) -> Vector2:
		var best: = Vector2.ZERO
		for d in [0, 1, -1, 2, -2]:
			var yy: = y + float(d) * CELL
			var b: = side_at(sgn, yy, z)
			if b > best.x + 0.03 and b >= gear_side_at(sgn, yy, z) - 0.02:
				best = Vector2(b, yy)
		if best.x > 0.0:
			return best
		for d2 in [-3, -4, -5, -6]:
			var y2: = y + float(d2) * CELL
			var b2: = side_at(sgn, y2, z)
			if b2 > 0.0 and b2 >= gear_side_at(sgn, y2, z) - 0.02:
				return Vector2(b2, y2)
		return Vector2.ZERO





	func inset_toward(a: Vector3) -> float:
		var hw: = box.x * 0.5
		var hl: = box.z * 0.5
		var tail_in: = 0.0
		if a.z > 0.05:
			var got: Array = []
			var x: = - hw * 0.6
			while x <= hw * 0.6 + 0.001:
				var f: = _face_tail(x, 1.25)
				if f.x > 0.0:
					got.append(hl - f.x)
				x += 0.25
			got.sort()
			tail_in = float(got[got.size() / 2]) if not got.is_empty() else 0.0
		var side_in: = 0.0
		if absf(a.x) > 0.05:
			var got2: Array = []
			var z: = - hl * 0.6
			while z <= hl * 0.6 + 0.001:
				var f2: = _face_side(signf(a.x), 1.25, z)
				if f2.x > 0.0:
					got2.append(hw - f2.x)
				z += 0.4
			got2.sort()
			side_in = float(got2[got2.size() / 2]) if not got2.is_empty() else 0.0
		var wz: = maxf(a.z, 0.0)
		var wx: = absf(a.x)
		return clampf((tail_in * wz + side_in * wx) / maxf(wz + wx, 0.001), 0.0, 0.6)





	func _rest(fx: float, fz: float, ix: float, iz: float, feet_y: float, y: float) -> Vector2:
		var x: = fx + ix * TOP_IN
		var z: = fz + iz * TOP_IN
		var h: = top_at(x, z)
		if h <= 0.0 or h - feet_y < TOP_BAND.x or h - feet_y > TOP_BAND.y or h > y + 0.2:
			return Vector2.ZERO
		if gear_top_at(x, z) > h - 0.03:
			return Vector2.ZERO
		var h2: = top_at(x + ix * CELL, z + iz * CELL)
		if h2 < h - 0.12:
			return Vector2.ZERO
		return Vector2(x if iz == 0.0 else z, h)





	func crests(at: Vector3, into: Vector3, feet_y: float, reach: = 0.8) -> Array:
		var out: Array = []
		var hw: = box.x * 0.5
		var hl: = box.z * 0.5
		var p: = Vector3(at.x, 0.0, at.z)
		var steps: = int(ceil((reach + 2.5) / 0.05))
		var inside_d: = -1.0
		var high: = 0.0
		for i in steps:
			p += into * 0.05
			if absf(p.x) > hw or absf(p.z) > hl:
				if inside_d >= 0.0:
					break
				continue
			inside_d = 0.0 if inside_d < 0.0 else inside_d + 0.05
			if inside_d > reach:
				break
			var h: = maxf(top_at(p.x, p.z), gear_top_at(p.x, p.z))
			if h <= high + 0.04:
				continue
			high = h
			if h - feet_y > CREST_BAND.y:
				break
			if h - feet_y >= CREST_BAND.x and gear_top_at(p.x, p.z) < top_at(p.x, p.z) - 0.03:
				out.append(Vector3(p.x, h, p.z))
		return out


	func crest(at: Vector3, into: Vector3, feet_y: float, reach: = 0.8) -> Vector3:
		var c: = crests(at, into, feet_y, reach)
		return c[0] if not c.is_empty() else Vector3.INF



	func clear_over(from: Vector3, dir: Vector3, room: = 0.08) -> bool:
		var hw: = box.x * 0.5 + 0.1
		var hl: = box.z * 0.5 + 0.1
		var n: = int(ceil((Vector2(box.x, box.z).length() + 1.0) / 0.15))
		for i in n:
			var p: = from + dir * (0.15 * float(i + 1))
			if absf(p.x) > hw or absf(p.z) > hl:
				continue
			if high_at(p.x, p.z) > p.y - room:
				return false
		return true


static func _load() -> void :
	_loaded = true
	_maps.clear()
	if not ResourceLoader.exists(PATH):
		return
	var r = ResourceLoader.load(PATH)
	if r == null or not r.has_meta(&"maps"):
		return
	var raw: Dictionary = r.get_meta(&"maps")
	for k in raw:
		var d: Dictionary = raw[k]
		var m: = Map.new()
		m.box = d.box
		m.nx = int(d.nx)
		m.nz = int(d.nz)
		m.ny = int(d.ny)
		m.top = d.top
		m.gtop = d.gtop
		m.left = d.left
		m.right = d.right
		m.gleft = d.gleft
		m.gright = d.gright
		m.tail = d.tail
		m.gtail = d.gtail
		_maps[str(k)] = m



static func warm() -> void :
	if not _loaded:
		_load()



static func reload() -> void :
	_load()



static func key(path: String, k: float) -> String:
	return "%s|%.3f" % [path, k]



static func scale_for(kind: int, team: int) -> float:
	var k: float = Vehicle.MODEL_SCALE[kind]
	if kind == Vehicle.Kind.AMMO:
		k *= AmmoHull.scale_of(Game.faction_of(team))
	if kind == Vehicle.Kind.ARTILLERY and M35Truck.on:
		k = Vehicle.MODEL_SCALE[Vehicle.Kind.TRUCK]
	return k



static func key_of(v: Vehicle) -> String:


	var open_scene: String = Vehicle.OPEN_LORRY.scene_for(v) if v.kind == Vehicle.Kind.TRUCK else ""
	if open_scene != "":
		return key(open_scene, scale_for(v.kind, v.team))
	return key(str(Vehicle.visual_of(v.kind, v.team, v.variant)[0]), scale_for(v.kind, v.team))



static func of(v: Vehicle):
	if not _loaded:
		_load()
	return _maps.get(key_of(v))



static func keys() -> Array:
	if not _loaded:
		_load()
	return _maps.keys()
