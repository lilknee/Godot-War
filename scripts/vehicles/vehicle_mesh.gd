class_name VehicleMesh
extends RefCounted
















































const BODY: = 0
const GLASS: = 1
const TYRE: = 2
const TRIM: = 3
const DARK: = 4
const N_SURF: = 5


const MAT_KEY: = ["body", "glass", "tyre", "trim", "dark"]



const PICKUP: = 0
const LORRY: = 1






const R_SOLID: = 0
const R_SIDE: = 1
const R_FRONT: = 2
const R_REAR: = 3




const CORNER_STEPS: = 4
const RING: = CORNER_STEPS * 4




const WHEEL_SEGS: = 16

var _st: Array[SurfaceTool] = []
var _live: Array[bool] = []
var _rng: RandomNumberGenerator


var _grp: = 1














static func build(kind: int, vlen: float, wide: float, top: float, 
		mats: Dictionary, rng: RandomNumberGenerator, 
		opts: Dictionary = {}) -> Dictionary:
	var vm: = VehicleMesh.new()
	vm._rng = rng
	return vm._build(kind, vlen, wide, top, mats, opts)






static func loose_wheel(r: float, w: float, mats: Dictionary, 
		rng: RandomNumberGenerator) -> ArrayMesh:
	var vm: = VehicleMesh.new()
	vm._rng = rng
	vm._begin()
	vm._grp = 1



	vm._lathe_wheel(Vector3.ZERO, r, w, 1.0, 0.0)
	return vm._commit(mats)


func _build(kind: int, vlen: float, wide: float, top: float, 
		mats: Dictionary, opts: Dictionary) -> Dictionary:
	_begin()

	var burnt: bool = opts.get("burnt", false)




	var glazed: bool = not burnt and _rng.randf() < 0.34

	var half: = vlen * 0.5
	var spec: = _spec(kind, vlen, wide, top)





	var crush_end: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var crush: float = _rng.randf_range(0.1, 0.34) if _rng.randf() < 0.72 else 0.0
	spec["crush_end"] = crush_end
	spec["crush"] = crush




	var dents: = []
	for i in _rng.randi_range(1, 3):
		dents.append({
			"u": _rng.randf_range(-0.85, 0.85), 
			"side": 1.0 if _rng.randf() < 0.5 else -1.0, 
			"span": _rng.randf_range(0.14, 0.34), 
			"depth": _rng.randf_range(0.05, 0.15), 
		})
	spec["dents"] = dents

	_hull(spec)
	_underbody(spec)

	match kind:
		PICKUP:
			_cabin(spec, spec["cab"], glazed)
			_bed(spec)
		LORRY:
			_cabin(spec, spec["cab"], glazed)
			_boxbody(spec)
		_:
			_cabin(spec, spec["cab"], glazed)

	_nose_and_tail(spec)
	_wheels(spec)

	var colliders: Array = []
	for c in spec.get("colliders", []):
		colliders.append(c)

	return {
		"mesh": _commit(mats), 
		"colliders": colliders, 
		"height": spec["roof"], 

		"roll": spec.get("roll", 0.0), 
	}
















func _spec(kind: int, vlen: float, wide: float, top: float) -> Dictionary:
	var half: = vlen * 0.5
	var hw: = wide * 0.5
	var wheel_r: float = [0.37, 0.42, 0.34][kind]
	var axle: float = [0.63, 0.66, 0.62][kind]

	var s: = {
		"kind": kind, 
		"len": vlen, 
		"half": half, 
		"hw": hw, 
		"top": top, 
		"wheel_r": wheel_r, 
		"wheel_w": [0.28, 0.32, 0.24][kind], 


		"axles": [axle, - axle * 0.96], 
		"rocker": 0.24, 
		"arch": wheel_r + 0.085, 
		"arch_span": 0.25, 
	}

	match kind:
		PICKUP:

			s["hw_prof"] = [[-1.0, 0.66], [-0.9, 0.88], [-0.7, 0.97], 
				[-0.3, 1.0], [0.3, 1.0], [0.66, 0.99], [0.86, 0.92], 
				[0.96, 0.78], [1.0, 0.66]]
			s["yt_prof"] = [[-1.0, 0.86], [-0.88, 0.98], [-0.6, 1.0], 
				[-0.2, 1.0], [0.16, 1.0], [0.4, 0.99], [0.74, 0.96], 
				[0.92, 0.9], [1.0, 0.82]]
			s["roof"] = top + 0.68
			s["cab"] = {
				"roof": top + 0.68, 
				"stations": [[0.3, 0.74], [0.13, 0.9], [-0.02, 0.9], 
					[-0.1, 0.88], [-0.17, 0.84]], 
				"roles": [R_FRONT, R_SIDE, R_SOLID, R_REAR], 
			}
			s["bed"] = {"from": -0.24, "to": -0.97, "wall": 0.34, "thick": 0.09}
		LORRY:



			s["hw_prof"] = [[-1.0, 0.74], [-0.92, 0.94], [-0.7, 1.0], 
				[0.3, 1.0], [0.62, 0.99], [0.84, 0.94], [0.96, 0.82], 
				[1.0, 0.7]]
			s["yt_prof"] = [[-1.0, 0.92], [-0.9, 1.0], [-0.3, 1.0], 
				[0.3, 1.0], [0.58, 0.99], [0.84, 0.94], [1.0, 0.86]]
			s["roof"] = top + 1.72
			s["cab"] = {
				"roof": top + 1.12, 
				"stations": [[0.92, 0.74], [0.74, 0.92], [0.48, 0.92], 
					[0.4, 0.9], [0.32, 0.86]], 
				"roles": [R_FRONT, R_SIDE, R_SOLID, R_REAR], 
			}
			s["box"] = {"from": 0.26, "to": -0.99, "top": top + 1.72}
		_:



			s["hw_prof"] = [[-1.0, 0.62], [-0.9, 0.84], [-0.7, 0.96], 
				[-0.36, 1.0], [0.28, 1.0], [0.62, 0.98], [0.84, 0.9], 
				[0.95, 0.76], [1.0, 0.6]]
			s["yt_prof"] = [[-1.0, 0.8], [-0.88, 0.94], [-0.66, 0.99], 
				[-0.3, 1.0], [0.2, 1.0], [0.46, 0.97], [0.74, 0.92], 
				[0.9, 0.87], [1.0, 0.8]]
			s["roof"] = top + 0.5
			s["cab"] = {
				"roof": top + 0.5, 
				"stations": [[0.22, 0.7], [0.03, 0.87], [-0.18, 0.88], 
					[-0.27, 0.88], [-0.47, 0.87], [-0.64, 0.7]], 
				"roles": [R_FRONT, R_SIDE, R_SOLID, R_SIDE, R_REAR], 
			}
	s["colliders"] = []
	return s





func _hull(s: Dictionary) -> void :
	var stations: = _stations(s)
	var rings: Array = []
	var cores: = PackedVector3Array()
	for u: float in stations:
		rings.append(_body_ring(s, u))
		cores.append(_core(s, u))

	_grp += 1
	var pick: = func(_band: int, _mid: Vector3, n: Vector3) -> int:









		return DARK if n.y < -0.62 else BODY
	_loft(rings, cores, pick)



	_cap(rings[0], cores[0], cores[1], func(mid: Vector3, _n: Vector3) -> int:
		return DARK if mid.y < s["rocker"] + 0.1 else BODY)
	var last: int = rings.size() - 1
	_cap(rings[last], cores[last], cores[last - 1], func(mid: Vector3, _n: Vector3) -> int:
		return DARK if mid.y < s["rocker"] + 0.1 else BODY)









func _stations(s: Dictionary) -> Array:
	var us: = {}
	for p: Array in s["hw_prof"]:
		us[snappedf(p[0], 0.001)] = true
	for p: Array in s["yt_prof"]:
		us[snappedf(p[0], 0.001)] = true
	var span: float = s["arch_span"]
	for ax: float in s["axles"]:
		for k: float in [-1.0, -0.62, -0.28, 0.0, 0.28, 0.62, 1.0]:
			us[snappedf(clampf(ax + span * k, -1.0, 1.0), 0.001)] = true
	for i in 17:
		us[snappedf(-1.0 + 2.0 * float(i) / 16.0, 0.001)] = true
	var out: = us.keys()
	out.sort()
	return out



func _body_ring(s: Dictionary, u: float) -> PackedVector3Array:
	var hw: float = s["hw"] * _prof(s["hw_prof"], u)
	var yt: float = s["top"] * _prof(s["yt_prof"], u)
	var yb: = _rocker(s, u)
	var x: = _station_x(s, u)



	var c: = _crush_at(s, u)
	if c > 0.0:
		hw *= 1.0 - c * 0.3
		yt -= (yt - yb) * c * 0.34






	var rt: float = minf(hw * 0.55, (yt - yb) * 0.42)
	var rb: float = minf(hw * 0.16, (yt - yb) * 0.13)
	var ring: = _section(x, hw, yb, yt, rt, rb)

	for d: Dictionary in s["dents"]:
		var du: float = absf(u - float(d["u"])) / float(d["span"])
		if du >= 1.0:
			continue
		var f: float = (1.0 - du * du) * float(d["depth"])
		var side: float = d["side"]
		for i in ring.size():
			var p: = ring[i]
			if signf(p.z) != side or absf(p.z) < hw * 0.35:
				continue


			ring[i] = Vector3(p.x, maxf(p.y - f * 0.35, yb), p.z - side * f)
	return ring








func _rocker(s: Dictionary, u: float) -> float:
	var y: float = s["rocker"]
	for ax: float in s["axles"]:
		var d: float = absf(u - ax) / float(s["arch_span"])
		if d < 1.0:
			y = maxf(y, s["rocker"] + (float(s["arch"]) - float(s["rocker"])) * (1.0 - d * d))
	return y



func _core(s: Dictionary, u: float) -> Vector3:
	var yt: float = s["top"] * _prof(s["yt_prof"], u)
	return Vector3(_station_x(s, u), (_rocker(s, u) + yt) * 0.5, 0.0)




func _crush_at(s: Dictionary, u: float) -> float:
	var amt: float = s["crush"]
	if amt <= 0.0:
		return 0.0
	var d: float = u * float(s["crush_end"])
	if d < 0.62:
		return 0.0
	return amt * ((d - 0.62) / 0.38)




func _station_x(s: Dictionary, u: float) -> float:
	return (u - _crush_at(s, u) * s["crush_end"] * 0.55) * float(s["half"])










func _underbody(s: Dictionary) -> void :
	var a: float = float(s["axles"][1]) * float(s["half"])
	var b: float = float(s["axles"][0]) * float(s["half"])
	_grp += 1
	_box(DARK, Vector3((a + b) * 0.5, s["rocker"] - 0.02, 0.0), 
		Vector3(b - a, 0.16, s["hw"] * 1.3), Basis.IDENTITY, true)











func _cabin(s: Dictionary, cab: Dictionary, glazed: bool) -> void :
	var stations: Array = cab["stations"]
	var roles: Array = cab["roles"]
	var roof: float = cab["roof"]

	var rings: Array = []
	var cores: = PackedVector3Array()
	for st: Array in stations:
		var u: float = st[0]
		var hwf: float = st[1]
		var hw: float = s["hw"] * _prof(s["hw_prof"], u) * hwf
		var base: float = s["top"] * _prof(s["yt_prof"], u) - 0.03



		var is_end: bool = st == stations[0] or st == stations[stations.size() - 1]
		var yt: float = base + 0.04 if is_end else roof
		var c: = _crush_at(s, u)
		if c > 0.0:
			hw *= 1.0 - c * 0.24
			yt -= (yt - base) * c * 0.5





		var rt: float = minf(hw * 0.2, (yt - base) * 0.26)
		rings.append(_section(_station_x(s, u), hw, base, yt, rt, 0.03))
		cores.append(Vector3(_station_x(s, u), (base + yt) * 0.5, 0.0))

	_grp += 1
	var pane: = GLASS if glazed else DARK
	_loft(rings, cores, _glass_pick(roles, pane))
	_cap(rings[0], cores[0], cores[1], 
		func(_m: Vector3, _n: Vector3) -> int: return BODY)
	_cap(rings[rings.size() - 1], cores[cores.size() - 1], cores[cores.size() - 2], 
		func(_m: Vector3, _n: Vector3) -> int: return BODY)




	if not glazed:
		var seat_u: float = (float(stations[1][0]) + float(stations[2][0])) * 0.5
		for side: float in [-1.0, 1.0]:
			_grp += 1
			_box(DARK, Vector3(_station_x(s, seat_u), s["top"] + 0.16, 
				side * s["hw"] * 0.36), 
				Vector3(0.22, 0.34, 0.34), Basis.IDENTITY, true)




	var u0: float = stations[0][0]
	var u1: float = stations[stations.size() - 1][0]
	var mid: float = (u0 + u1) * 0.5
	s["colliders"].append({
		"centre": Vector3(mid * float(s["half"]), (s["top"] + roof) * 0.5, 0.0), 
		"size": Vector3(absf(u0 - u1) * float(s["half"]), 
			roof - float(s["top"]), s["hw"] * 1.55), 
	})




func _glass_pick(roles: Array, pane: int) -> Callable:
	return func(band: int, _mid: Vector3, n: Vector3) -> int:
		if n.y < -0.35:
			return DARK
		var role: int = roles[band] if band < roles.size() else R_SOLID







		match role:
			R_SIDE:
				return pane if absf(n.z) > 0.8 else BODY
			R_FRONT:
				return pane if n.x > 0.34 and absf(n.z) < 0.58 else BODY
			R_REAR:
				return pane if n.x < -0.34 and absf(n.z) < 0.58 else BODY
		return BODY









func _bed(s: Dictionary) -> void :
	var b: Dictionary = s["bed"]







	var floor_y: float = float(s["top"]) + 0.015
	var wall_top: float = float(s["top"]) + float(b["wall"])
	var outer: = _plan_outline(s, b["from"], b["to"], 0.0)
	var inner: = _plan_outline(s, b["from"], b["to"], - float(b["thick"]))

	_grp += 1
	_wall_ring(outer, floor_y - 0.04, wall_top, true)
	_grp += 1
	_wall_ring(inner, floor_y, wall_top, false)


	_grp += 1
	for i in outer.size():
		var j: = (i + 1) % outer.size()
		_quad(BODY, 
			Vector3(outer[i].x, wall_top, outer[i].y), 
			Vector3(outer[j].x, wall_top, outer[j].y), 
			Vector3(inner[j].x, wall_top, inner[j].y), 
			Vector3(inner[i].x, wall_top, inner[i].y), Vector3.UP)
	_grp += 1
	_fan(DARK, inner, floor_y, Vector3.UP)




func _boxbody(s: Dictionary) -> void :
	var b: Dictionary = s["box"]
	var stations: = [float(b["from"]), float(b["from"]) - 0.08, 
		float(b["to"]) + 0.08, float(b["to"])]
	var roof: float = b["top"]
	var rings: Array = []
	var cores: = PackedVector3Array()
	for u: float in stations:
		var hw: float = s["hw"] * _prof(s["hw_prof"], u) * 0.98
		var base: float = s["top"] * _prof(s["yt_prof"], u) - 0.02
		var yt: = roof
		if u == stations[0] or u == stations[stations.size() - 1]:
			hw *= 0.94
			yt -= 0.06
		var c: = _crush_at(s, u)
		if c > 0.0:
			hw *= 1.0 - c * 0.22
			yt -= (yt - base) * c * 0.42
		rings.append(_section(_station_x(s, u), hw, base, yt, 
			minf(hw * 0.16, 0.16), 0.05))
		cores.append(Vector3(_station_x(s, u), (base + yt) * 0.5, 0.0))

	_grp += 1
	var torn: bool = _rng.randf() < 0.55



	var pick: = func(_band: int, mid: Vector3, n: Vector3) -> int:
		if n.y < -0.35:
			return DARK
		if torn and n.y > 0.7 and mid.x > _station_x(s, float(b["to"]) + 0.3):
			return DARK
		return BODY
	_loft(rings, cores, pick)
	_cap(rings[0], cores[0], cores[1], 
		func(_m: Vector3, _n: Vector3) -> int: return BODY)

	_cap(rings[rings.size() - 1], cores[cores.size() - 1], cores[cores.size() - 2], 
		func(_m: Vector3, _n: Vector3) -> int: return DARK)

	s["colliders"].append({
		"centre": Vector3((float(b["from"]) + float(b["to"])) * 0.5 * float(s["half"]), 
			(float(s["top"]) + roof) * 0.5, 0.0), 
		"size": Vector3(absf(float(b["from"]) - float(b["to"])) * float(s["half"]), 
			roof - float(s["top"]), s["hw"] * 1.92), 
	})






func _nose_and_tail(s: Dictionary) -> void :
	var half: float = s["half"]
	var crushed_front: bool = s["crush"] > 0.18 and s["crush_end"] > 0.0
	var crushed_rear: bool = s["crush"] > 0.18 and s["crush_end"] < 0.0

	for end: float in [1.0, -1.0]:
		var u: float = 0.94 * end
		var hw: float = s["hw"] * _prof(s["hw_prof"], u)
		var x: float = _station_x(s, u) + end * 0.06
		var yt: float = s["top"] * _prof(s["yt_prof"], u)
		var crushed: bool = crushed_front if end > 0.0 else crushed_rear




		var droop: = 0.0
		var sag: = 0.0
		if crushed or _rng.randf() < 0.3:
			droop = _rng.randf_range(0.06, 0.2)
			sag = deg_to_rad(_rng.randf_range(-14.0, 14.0))
		_grp += 1
		_box(TRIM, Vector3(x, s["rocker"] + 0.22 - droop, 0.0), 
			Vector3(0.13, 0.2, hw * 1.94), 
			Basis(Vector3(1, 0, 0), sag), true)

		if crushed:
			continue








		if end > 0.0:
			_grp += 1
			_box(DARK, Vector3(_station_x(s, 0.96) - 0.05, 
				s["rocker"] + 0.3, 0.0), 
				Vector3(0.22, 0.3, hw * 1.24), Basis.IDENTITY, true)




		var lamp_z: float = hw * (0.66 if end > 0.0 else 0.72)
		var lamp_y: float = yt - 0.16
		for side: float in [-1.0, 1.0]:
			if _rng.randf() < 0.35:
				continue
			_grp += 1
			_box(TRIM if end > 0.0 else DARK, 
				Vector3(_station_x(s, 0.97 * end), lamp_y, side * lamp_z), 
				Vector3(0.09, 0.15, 0.26), Basis.IDENTITY, true)


	var cab: Dictionary = s["cab"]
	var mu: float = float(cab["stations"][1][0])
	for side: float in [-1.0, 1.0]:
		if _rng.randf() < 0.28:
			continue
		_grp += 1
		var mz: float = s["hw"] * _prof(s["hw_prof"], mu) * 1.02
		_box(DARK, Vector3(_station_x(s, mu), float(s["top"]) + 0.06, side * mz), 
			Vector3(0.09, 0.12, 0.2), Basis.IDENTITY, true)


	_grp += 1
	_box(TRIM, Vector3( - half * 0.93, s["rocker"] - 0.03, 
		s["hw"] * (0.5 if _rng.randf() < 0.5 else -0.5)), 
		Vector3(0.3, 0.08, 0.08), Basis.IDENTITY, true)











func _wheels(s: Dictionary) -> void :
	var r: float = s["wheel_r"]
	var w: float = s["wheel_w"]







	var drop: = {-1.0: 0.0, 1.0: 0.0}
	for ax: float in s["axles"]:
		for side: float in [-1.0, 1.0]:
			var c: = _crush_at(s, ax)
			if _rng.randf() < 0.12 + c * 0.5:
				drop[side] = float(drop[side]) + r * 0.5
				continue
			var hw: float = s["hw"] * _prof(s["hw_prof"], ax)
			var z: float = side * (hw - w * 0.34)


			var squash: float = 1.0
			if _rng.randf() < 0.55:
				squash = _rng.randf_range(0.6, 0.88)
				drop[side] = float(drop[side]) + r * (1.0 - squash) * 0.5

			var yaw: = deg_to_rad(_rng.randf_range(-4.0, 4.0)) if squash < 0.75 else 0.0
			_grp += 1
			_lathe_wheel(Vector3(_station_x(s, ax), r, z), r, w, squash, yaw)





	var lean: float = (float(drop[1.0]) - float(drop[-1.0])) / (s["hw"] * 2.0)
	s["roll"] = clampf(lean, -1.0, 1.0) * deg_to_rad(3.0)




func _lathe_wheel(centre: Vector3, r: float, w: float, squash: float, 
		yaw: float) -> void :
	var hw: = w * 0.5
	var sh: = w * 0.24
	var rim: = r * 0.62


	var prof: = [
		[ - hw + sh, r, TYRE], 
		[hw - sh, r, TYRE], 
		[hw, r * 0.93, TYRE], 
		[hw, rim, TRIM], 
		[hw - w * 0.16, rim * 0.96, TRIM], 
		[ - hw + w * 0.16, rim * 0.96, TRIM], 
		[ - hw, rim, TYRE], 
		[ - hw, r * 0.93, TYRE], 
	]

	var ground: = centre.y - r
	var rot: = Basis(Vector3.UP, yaw)
	var pt: = func(a: float, rad: float, z: float) -> Vector3:
		var p: = Vector3(cos(a) * rad, sin(a) * rad, 0.0)
		p.y = (p.y + centre.y - ground) * squash + ground - centre.y
		return centre + rot * (p + Vector3(0, 0, z))

	for i in prof.size():
		var j: = (i + 1) % prof.size()
		var z0: float = prof[i][0]
		var r0: float = prof[i][1]
		var z1: float = prof[j][0]
		var r1: float = prof[j][1]
		var surf: int = prof[i][2]
		for k in WHEEL_SEGS:
			var a0: = TAU * float(k) / float(WHEEL_SEGS)
			var a1: = TAU * float(k + 1) / float(WHEEL_SEGS)
			_quad(surf, pt.call(a0, r0, z0), pt.call(a1, r0, z0), 
				pt.call(a1, r1, z1), pt.call(a0, r1, z1), 
				(pt.call(a0, r0, z0) - centre).normalized())


	for side: float in [-1.0, 1.0]:
		var z: float = side * (hw - w * 0.16)
		var hub: = centre + rot * Vector3(0, 0, z)
		for k in WHEEL_SEGS:
			var a0: = TAU * float(k) / float(WHEEL_SEGS)
			var a1: = TAU * float(k + 1) / float(WHEEL_SEGS)
			_tri(TRIM, hub, pt.call(a0, rim * 0.96, z), pt.call(a1, rim * 0.96, z), 
				rot * Vector3(0, 0, side))









static func _section(x: float, hw: float, yb: float, yt: float, 
		rt: float, rb: float) -> PackedVector3Array:
	var h: float = maxf(yt - yb, 0.02)
	yt = yb + h
	rt = clampf(rt, 0.015, minf(hw * 0.85, h * 0.48))
	rb = clampf(rb, 0.015, minf(hw * 0.85, h * 0.48))
	var arcs: = [
		[Vector2(hw - rt, yt - rt), rt, 0.0], 
		[Vector2( - hw + rt, yt - rt), rt, PI * 0.5], 
		[Vector2( - hw + rb, yb + rb), rb, PI], 
		[Vector2(hw - rb, yb + rb), rb, PI * 1.5], 
	]
	var pts: = PackedVector3Array()
	for a: Array in arcs:
		var c: Vector2 = a[0]
		var rad: float = a[1]
		var a0: float = a[2]
		for st in CORNER_STEPS:
			var t: float = a0 + (PI * 0.5) * float(st) / float(CORNER_STEPS)
			pts.append(Vector3(x, c.y + sin(t) * rad, c.x + cos(t) * rad))
	return pts





func _loft(rings: Array, cores: PackedVector3Array, pick: Callable) -> void :
	for b in rings.size() - 1:
		var r0: PackedVector3Array = rings[b]
		var r1: PackedVector3Array = rings[b + 1]
		var axis: = (cores[b] + cores[b + 1]) * 0.5
		for i in RING:
			var j: = (i + 1) % RING
			var a: = r0[i]
			var bb: = r0[j]
			var c: = r1[j]
			var d: = r1[i]
			var mid: = (a + bb + c + d) * 0.25
			var out: = (mid - axis).normalized()
			var n: = (bb - a).cross(d - a)
			if n.length_squared() < 1e-09:
				n = (c - a).cross(d - a)
			n = n.normalized()
			if n.dot(out) < 0.0:
				n = - n
			_quad(pick.call(b, mid, n), a, bb, c, d, out)









func _cap(ring: PackedVector3Array, core: Vector3, inboard: Vector3, 
		pick: Callable) -> void :
	var outward: = Vector3(signf(core.x - inboard.x), 0.0, 0.0)
	if outward.x == 0.0:
		outward = Vector3(1, 0, 0)
	var hub: = Vector3.ZERO
	for p in ring:
		hub += p
	hub /= float(ring.size())
	hub.x = core.x
	for i in RING:
		var j: = (i + 1) % RING
		var mid: = (hub + ring[i] + ring[j]) / 3.0
		_tri(pick.call(mid, outward), hub, ring[i], ring[j], outward)





func _plan_outline(s: Dictionary, from_u: float, to_u: float, 
		inset: float) -> PackedVector2Array:
	var steps: = 6
	var right: = PackedVector2Array()
	var left: = PackedVector2Array()
	for i in steps + 1:
		var u: float = lerpf(from_u, to_u, float(i) / float(steps))
		var hw: float = s["hw"] * _prof(s["hw_prof"], u) + inset
		var x: float = _station_x(s, u)


		if i == 0:
			x -= inset * signf(from_u - to_u)
		elif i == steps:
			x += inset * signf(from_u - to_u)
		right.append(Vector2(x, hw))
		left.append(Vector2(x, - hw))
	var out: = PackedVector2Array()
	out.append_array(right)
	left.reverse()
	out.append_array(left)
	return out




func _wall_ring(outline: PackedVector2Array, y0: float, y1: float, 
		outward: bool) -> void :
	var hub: = Vector2.ZERO
	for p in outline:
		hub += p
	hub /= float(outline.size())
	for i in outline.size():
		var j: = (i + 1) % outline.size()
		var a: = outline[i]
		var b: = outline[j]
		var mid: = (a + b) * 0.5
		var n2: = (mid - hub).normalized()
		if not outward:
			n2 = - n2
		_quad(BODY, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), 
			Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), 
			Vector3(n2.x, 0.0, n2.y))



func _fan(surf: int, outline: PackedVector2Array, y: float, 
		outward: Vector3) -> void :
	var hub: = Vector2.ZERO
	for p in outline:
		hub += p
	hub /= float(outline.size())
	var h3: = Vector3(hub.x, y, hub.y)
	for i in outline.size():
		var j: = (i + 1) % outline.size()
		_tri(surf, h3, Vector3(outline[i].x, y, outline[i].y), 
			Vector3(outline[j].x, y, outline[j].y), outward)



func _box(surf: int, centre: Vector3, size: Vector3, basis: Basis, 
		flat: bool) -> void :
	var h: = size * 0.5
	var c: = []
	for sy: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			for sx: float in [-1.0, 1.0]:
				c.append(centre + basis * Vector3(h.x * sx, h.y * sy, h.z * sz))

	var faces: = [
		[4, 5, 7, 6, Vector3.UP], [0, 2, 3, 1, Vector3.DOWN], 
		[1, 3, 7, 5, Vector3.RIGHT], [0, 4, 6, 2, Vector3.LEFT], 
		[2, 6, 7, 3, Vector3.BACK], [0, 1, 5, 4, Vector3.FORWARD], 
	]
	var g: = -1 if flat else _grp
	for f: Array in faces:
		_quad(surf, c[f[0]], c[f[1]], c[f[2]], c[f[3]], basis * f[4], g)




func _begin() -> void :
	_st.clear()
	_live.clear()
	for i in N_SURF:
		var st: = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		_st.append(st)
		_live.append(false)









func _quad(surf: int, a: Vector3, b: Vector3, c: Vector3, d: Vector3, 
		outward: Vector3, group: = -2) -> void :
	var n: = (b - a).cross(d - a)
	if n.length_squared() < 1e-10:
		n = (c - b).cross(d - b)
		if n.length_squared() < 1e-10:
			return
	var st: = _st[surf]
	_live[surf] = true
	st.set_smooth_group(_grp if group == -2 else group)







	if n.normalized().dot(outward) < 0.0:
		for p: Vector3 in [a, b, c, a, c, d]:
			st.add_vertex(p)
		return
	for p: Vector3 in [a, d, c, a, c, b]:
		st.add_vertex(p)


func _tri(surf: int, a: Vector3, b: Vector3, c: Vector3, 
		outward: Vector3) -> void :
	var n: = (b - a).cross(c - a)
	if n.length_squared() < 1e-10:
		return
	var st: = _st[surf]
	_live[surf] = true
	st.set_smooth_group(_grp)

	if n.normalized().dot(outward) < 0.0:
		for p: Vector3 in [a, b, c]:
			st.add_vertex(p)
		return
	for p: Vector3 in [a, c, b]:
		st.add_vertex(p)



func _commit(mats: Dictionary) -> ArrayMesh:
	var mesh: = ArrayMesh.new()
	for i in N_SURF:
		if not _live[i]:
			continue
		var st: = _st[i]
		st.generate_normals()
		st.index()
		var arrays: = st.commit_to_arrays()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		var m: Material = mats.get(MAT_KEY[i])
		if m != null:
			mesh.surface_set_material(mesh.get_surface_count() - 1, m)
	return mesh







static func _prof(pts: Array, u: float) -> float:
	if pts.is_empty():
		return 1.0
	if u <= float(pts[0][0]):
		return pts[0][1]
	for i in range(1, pts.size()):
		var b: Array = pts[i]
		if u <= float(b[0]):
			var a: Array = pts[i - 1]
			var span: float = float(b[0]) - float(a[0])
			if span <= 0.0:
				return b[1]
			var t: float = (u - float(a[0])) / span



			t = t * t * (3.0 - 2.0 * t)
			return lerpf(float(a[1]), float(b[1]), t)
	return pts[pts.size() - 1][1]
