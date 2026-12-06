class_name CityProps
extends Node3D




























































const COL_IRON: = Color(0.085, 0.098, 0.094)
const COL_STEEL: = Color(0.255, 0.263, 0.259)
const COL_CONCRETE: = Color(0.475, 0.478, 0.47)
const COL_TIMBER: = Color(0.285, 0.205, 0.135)
const COL_RED: = Color(0.455, 0.105, 0.085)
const COL_LENS: = Color(0.92, 0.8, 0.52)





var M_IRON: Material
var M_STEEL: Material
var M_CONCRETE: Material
var M_TIMBER: Material
var M_LENS: Material
var M_RED: Material






const LAMP_H: = 5.1
const LAMP_R: = 0.085


const LAMP_ARM: = 1.35
const LAMP_EVERY: = 23.0






const POLE_H: = 6.4
const POLE_R: = 0.075
const POLE_ARM: = 1.05

const POLE_EVERY: = 30.0



const POLE_VERGE: = 1.45

const VILLAGE_LAMP_SHARE: = 0.34








const LAMP_BLAST: = 1.55



const LAMP_POWER: = 0.3





const FALL_G: = 5.2


const FALL_KICK: = 0.9


const FALL_STOP: = 1.62



const FALL_DAMP: = 3.4

var _rng: = RandomNumberGenerator.new()
var _arena: Node = null
var _plan: TownPlan = null









var breakable: Array[Dictionary] = []


var _falling: Array[Dictionary] = []

var _mm: = {}
var _mesh: = {}
var _slots: = {}

enum Kind{LAMP, SIGNAL, BENCH, BIN, HYDRANT, BOLLARD, PLANTER, POLE}

















var village: = false

var lamps: = 0
var poles: = 0
var seats: = 0
var shelters: = 0
var felled: = 0




func place(arena: Node, plan: TownPlan, map_seed: int) -> void :
	_arena = arena
	_plan = plan
	_rng.seed = map_seed ^ 7191
	for k in Kind.values():
		_slots[k] = []
	_build_meshes()

	for r in plan.roads:
		match r.kind:
			TownPlan.Road.Kind.PATH:


				if _plan.farm == null:
					_along_path(r)
			TownPlan.Road.Kind.ALLEY:
				pass
			_:
				if village:
					_village_road(r)
				else:
					_along_street(r)



	if not village:
		for j in plan.junctions:
			if _rng.randf() < 0.3:
				_signals(j)

	_flush()








func _along_street(r) -> void :
	var d: Vector2 = r.b - r.a
	var run: = d.length()
	if run < 12.0:
		return
	var dir: = d / run
	var side: = Vector2( - dir.y, dir.x)





	var pave: float = TownPlan.PAVEMENT_W * r.width / TownPlan.AVENUE_W
	var out: float = r.width * 0.5 + pave * 0.52
	var avenue: bool = r.kind == TownPlan.Road.Kind.AVENUE

	for s in [-1.0, 1.0]:
		var at: = _rng.randf_range(3.0, LAMP_EVERY) + (LAMP_EVERY * 0.5 if s > 0.0 else 0.0)
		while at < run - 3.0:
			var p: Vector2 = r.a + dir * at + side * (s * out)
			if _pavement_free(p):

				_add(Kind.LAMP, p, facing( - side * s), true)
				lamps += 1
			at += LAMP_EVERY * _rng.randf_range(0.86, 1.16)




		at = _rng.randf_range(5.0, 30.0)
		while at < run - 3.0:
			var p: Vector2 = r.a + dir * at + side * (s * out)
			if _pavement_free(p):
				var yaw: = atan2( - side.x * s, - side.y * s)
				var roll: = _rng.randf()
				if roll < 0.26:
					_add(Kind.BENCH, p, yaw, false)
					seats += 1
				elif roll < 0.46:
					_add(Kind.BIN, p, _rng.randf() * TAU, true)
				elif roll < 0.6:
					_add(Kind.HYDRANT, p, _rng.randf() * TAU, false)
				elif roll < 0.76 and avenue:
					_add(Kind.PLANTER, p, yaw, false)
				else:
					_add(Kind.BOLLARD, p, 0.0, true)
			at += _rng.randf_range(11.0, 26.0)



	if avenue:
		_bollard_run(r, dir, side, run, out)
	if avenue and run > 40.0:
		_shelter(r, dir, side, run, out)


















func _village_road(r) -> void :
	var d: Vector2 = r.b - r.a
	var run: = d.length()
	if run < 16.0:
		return
	var dir: = d / run
	var side: = Vector2( - dir.y, dir.x)


	var s: float = 1.0 if _rng.randf() < 0.5 else -1.0



	if _plan != null and _plan.farm != null and r.link >= 0:
		s = 1.0 if r.link % 2 == 0 else -1.0
	var out: float = r.width * 0.5 + POLE_VERGE


	var lit: bool = not r.highway and _plan != null\
	and _plan.town_at(r.a + dir * (run * 0.5)) >= 0
	var at: = _rng.randf_range(4.0, POLE_EVERY)




	var near_towns: bool = EastTowns.active() and _plan != null and _plan.farm is OneMapPlan
	if near_towns and not _east_poles_dealt:
		_east_poles_dealt = true
		_east_poles = EastTowns.poles_for(_plan.farm as OneMapPlan)
	while at < run - 4.0:
		var p: Vector2 = r.a + dir * at + side * (s * out)
		var town: = -1
		if near_towns:
			if (_plan.farm as VillagePlan).village_gap(p) > EastTowns.POLE_REACH:
				at += POLE_EVERY * _rng.randf_range(0.78, 1.28)
				continue
			var best: = INF
			for ti in _east_poles.size():
				var td: = p.distance_to(_east_poles[ti][0])
				if td < best:
					best = td
					town = ti
			if town < 0 or int(_east_poles[town][1]) <= 0:
				at += POLE_EVERY * _rng.randf_range(0.78, 1.28)
				continue
		if _pavement_free(p):
			if town >= 0:
				_east_poles[town][1] = int(_east_poles[town][1]) - 1






			if lit and _rng.randf() < VILLAGE_LAMP_SHARE:
				_add(Kind.LAMP, p, facing( - side * s), true)
				lamps += 1
			else:
				_add(Kind.POLE, p, facing(dir), true)
				poles += 1
		at += POLE_EVERY * _rng.randf_range(0.78, 1.28)




var _east_poles: Array = []
var _east_poles_dealt: = false



func _along_path(r) -> void :
	var d: Vector2 = r.b - r.a
	var run: = d.length()
	if run < 9.0:
		return
	var dir: = d / run
	var side: = Vector2( - dir.y, dir.x)
	var at: = _rng.randf_range(4.0, 14.0)
	while at < run - 3.0:
		var s: float = 1.0 if _rng.randf() < 0.5 else -1.0
		var p: Vector2 = r.a + dir * at + side * (s * (TownPlan.PATH_W * 0.5 + 0.85))

		_add(Kind.BENCH, p, atan2( - side.x * s, - side.y * s), false)
		seats += 1
		if _rng.randf() < 0.35:
			_add(Kind.BIN, p + dir * 1.6, _rng.randf() * TAU, true)
		at += _rng.randf_range(13.0, 27.0)






func _signals(at: Vector2) -> void :
	var picks: = [Vector2(1, 1), Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1)]
	picks.shuffle()
	var back: = TownPlan.CITY_STREET_W * 0.5 + 1.1
	for i in 2:
		var q: Vector2 = picks[i]
		var p: = at + q * back
		if not _pavement_free(p):
			continue
		_add(Kind.SIGNAL, p, atan2( - q.x, - q.y), true)



func _bollard_run(r, dir: Vector2, side: Vector2, run: float, out: float) -> void :
	if _rng.randf() > 0.45:
		return
	var s: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var from: = _rng.randf_range(4.0, maxf(run * 0.5, 5.0))
	var n: = _rng.randi_range(5, 11)
	for i in n:
		var p: Vector2 = r.a + dir * (from + i * 2.4) + side * (s * (out - 0.35))
		if from + i * 2.4 > run - 3.0:
			break
		if _pavement_free(p):
			_add(Kind.BOLLARD, p, 0.0, true)










func _shelter(r, dir: Vector2, side: Vector2, run: float, out: float) -> void :
	if _rng.randf() > 0.5:
		return
	var s: float = 1.0 if _rng.randf() < 0.5 else -1.0
	var at: = _rng.randf_range(run * 0.25, run * 0.75)
	var c: Vector2 = r.a + dir * at + side * (s * (out + 0.55))
	var along_x: bool = absf(dir.x) >= absf(dir.y)
	var fp: = Vector2(3.6, 1.5) if along_x else Vector2(1.5, 3.6)
	var rect: = Rect2(c.x - fp.x * 0.5, c.y - fp.y * 0.5, fp.x, fp.y)
	if not _arena.ground_free(rect, 0.4, true):
		return
	_arena.reserve(rect)

	var panel: = Vector3(fp.x, SHELTER_H, 0.22) if along_x\
	else Vector3(0.22, SHELTER_H, fp.y)
	var back: Vector2 = c + side * (s * 0.62)
	_arena.add_box(Vector3(back.x, 0.0, back.y), panel, M_STEEL, 
		{"dress": false})
	_arena.add_decor(Vector3(back.x, SHELTER_H * 0.5, back.y), panel, 
		M_STEEL)



	for e in [-1.0, 1.0]:
		var q: Vector2 = c + (Vector2(dir.x, dir.y) * (e * (fp.length() * 0.3)))\
		- side * (s * 0.55)
		_arena.add_decor(Vector3(q.x, SHELTER_H * 0.5, q.y), 
			Vector3(0.1, SHELTER_H, 0.1), M_STEEL)
	_arena.add_decor(Vector3(c.x, SHELTER_H + 0.06, c.y), 
		Vector3(fp.x + 0.3, 0.12, fp.y + 0.3), M_IRON)
	shelters += 1


const SHELTER_H: = 2.35








func _pavement_free(p: Vector2) -> bool:
	if not _arena.ground_free(Rect2(p.x - 0.3, p.y - 0.3, 0.6, 0.6), 0.0, true):
		return false



	return _plan == null or _plan.off_road(p, 0.35)












static func facing(v: Vector2) -> float:
	return atan2( - v.x, - v.y)













func _add(kind: int, p: Vector2, yaw: float, topples: bool) -> void :


	if not _arena.dress_ok(Vector3(p.x, 0.0, p.y)):
		return
	var xf: = Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, 0.0, p.y))
	var list: Array = _slots[kind]
	if topples:
		breakable.append({
			"kind": kind, "index": list.size(), 
			"at": xf.origin, "yaw": yaw, "down": false, 
		})
	list.append(xf)






func clear_in(rect: Rect2) -> int:
	var n: = 0



	var done: = {}
	for b in breakable:
		if b.down or not rect.has_point(Vector2(b.at.x, b.at.z)):
			continue
		b.down = true
		var mmi: MultiMeshInstance3D = _mm.get(b.kind)
		if mmi != null and mmi.multimesh != null and int(b.index) < mmi.multimesh.instance_count:
			mmi.multimesh.set_instance_transform(int(b.index), Transform3D(Basis().scaled(Vector3.ZERO), b.at))
		done[Vector2i(int(b.kind), int(b.index))] = true
		n += 1
	if DisplayServer.get_name() == "headless":
		return n
	for kind in _mm:
		var mmi: MultiMeshInstance3D = _mm[kind]
		if mmi == null or mmi.multimesh == null:
			continue
		var mm: = mmi.multimesh
		for i in mm.instance_count:
			if done.has(Vector2i(int(kind), i)):
				continue
			var xf: = mm.get_instance_transform(i)
			if rect.has_point(Vector2(xf.origin.x, xf.origin.z)) and xf.basis.get_scale().length_squared() > 1e-08:
				mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ZERO), xf.origin))
				n += 1
	return n










func blast(at: Vector3, radius: float, power: float) -> int:
	if power < LAMP_POWER:
		return 0
	var reach: = radius * LAMP_BLAST
	var n: = 0
	for b in breakable:
		if b.down:
			continue
		var d: Vector3 = b.at - at
		d.y = 0.0
		var dist: = d.length()
		if dist > reach:
			continue
		b.down = true
		n += 1
		felled += 1
		_topple(b, d if dist > 0.05 else Vector3(1.0, 0.0, 0.0), 
			clampf(1.0 - dist / maxf(reach, 0.01), 0.0, 1.0))
	return n



func _topple(b: Dictionary, away: Vector3, force: float) -> void :
	var kind: int = b.kind
	var mmi: MultiMeshInstance3D = _mm.get(kind)
	if mmi == null:
		return




	mmi.multimesh.set_instance_transform(b.index, 
		Transform3D(Basis().scaled(Vector3.ZERO), b.at))

	var mi: = MeshInstance3D.new()
	mi.mesh = _mesh[kind]
	mi.transform = Transform3D(Basis(Vector3.UP, b.yaw), b.at)
	add_child(mi)





	var axis: = Vector3.UP.cross(away.normalized())
	if axis.length_squared() < 0.0001:
		axis = Vector3.RIGHT
	_falling.append({
		"node": mi, "base": b.at, "yaw": b.yaw, 
		"axis": axis.normalized(), 
		"ang": 0.0, "vel": FALL_KICK * (0.55 + force), 
	})
	set_process(true)


func _process(delta: float) -> void :
	if _falling.is_empty():



		set_process(false)
		return
	var still: Array[Dictionary] = []
	for f in _falling:
		var ang: float = f.ang
		var vel: float = f.vel



		vel += FALL_G * sin(clampf(ang, 0.0, PI * 0.5)) * delta

		var left: float = FALL_STOP - ang
		if left < 0.45:
			vel = maxf(vel - FALL_DAMP * delta, 0.35)
		ang += vel * delta
		var node: Node3D = f.node
		if ang >= FALL_STOP:
			ang = FALL_STOP
			node.transform = _fallen(f, ang)
			continue
		f.ang = ang
		f.vel = vel
		node.transform = _fallen(f, ang)
		still.append(f)
	_falling = still


func _fallen(f: Dictionary, ang: float) -> Transform3D:
	return Transform3D(Basis(f.axis, ang) * Basis(Vector3.UP, f.yaw), f.base)









func _build_meshes() -> void :
	_make_materials()
	_mesh[Kind.LAMP] = _lamp_mesh()
	_mesh[Kind.SIGNAL] = _signal_mesh()
	_mesh[Kind.BENCH] = _bench_mesh()
	_mesh[Kind.BIN] = _bin_mesh()
	_mesh[Kind.HYDRANT] = _hydrant_mesh()
	_mesh[Kind.BOLLARD] = _bollard_mesh()
	_mesh[Kind.PLANTER] = _planter_mesh()
	_mesh[Kind.POLE] = _pole_mesh()



func _flush() -> void :
	for kind in _slots.keys():
		var list: Array = _slots[kind]
		if list.is_empty():
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _mesh[kind]
		mm.instance_count = list.size()
		for i in list.size():
			mm.set_instance_transform(i, list[i])
		var mmi: = MultiMeshInstance3D.new()
		mmi.multimesh = mm
		mmi.name = "Furniture%d" % kind






		var reach: float = _arena.half if _arena != null else 260.0
		mmi.custom_aabb = AABB(Vector3( - reach, -1.0, - reach), 
			Vector3(reach * 2.0, 12.0, reach * 2.0))
		add_child(mmi)
		_mm[kind] = mmi
	_slots.clear()





func _lamp_mesh() -> ArrayMesh:
	var k: = MeshKit.new()
	k.box(M_CONCRETE, Vector3(0.0, 0.09, 0.0), Vector3(0.42, 0.18, 0.42))
	k.box(M_IRON, Vector3(0.0, 0.34, 0.0), Vector3(0.26, 0.32, 0.26))
	k.box(M_IRON, Vector3(0.0, LAMP_H * 0.5 + 0.2, 0.0), 
		Vector3(LAMP_R * 2.0, LAMP_H, LAMP_R * 2.0))


	k.box(M_IRON, Vector3(0.0, LAMP_H + 0.14, - LAMP_ARM * 0.5), 
		Vector3(0.09, 0.1, LAMP_ARM))
	k.box(M_STEEL, Vector3(0.0, LAMP_H + 0.04, - LAMP_ARM), 
		Vector3(0.34, 0.16, 0.62))
	k.box(M_LENS, Vector3(0.0, LAMP_H - 0.06, - LAMP_ARM), 
		Vector3(0.28, 0.07, 0.52))
	return k.commit()











func _pole_mesh() -> ArrayMesh:
	var k: = MeshKit.new()
	k.box(M_CONCRETE, Vector3(0.0, 0.06, 0.0), Vector3(0.34, 0.12, 0.34))
	k.box(M_TIMBER, Vector3(0.0, POLE_H * 0.5, 0.0), 
		Vector3(POLE_R * 2.0, POLE_H, POLE_R * 2.0))
	for i in 2:
		var y: float = POLE_H - 0.3 - float(i) * 0.62
		k.box(M_TIMBER, Vector3(0.0, y, 0.0), 
			Vector3(POLE_ARM, 0.09, 0.08))
		for e in [-1.0, 1.0]:
			k.box(M_STEEL, Vector3(e * POLE_ARM * 0.42, y + 0.11, 0.0), 
				Vector3(0.08, 0.14, 0.08))
	return k.commit()


func _signal_mesh() -> ArrayMesh:
	var k: = MeshKit.new()
	k.box(M_CONCRETE, Vector3(0.0, 0.07, 0.0), Vector3(0.36, 0.14, 0.36))
	k.box(M_IRON, Vector3(0.0, 1.7, 0.0), Vector3(0.13, 3.4, 0.13))
	k.box(M_IRON, Vector3(0.0, 3.32, 0.0), Vector3(0.42, 1.05, 0.3))
	k.box(M_RED, Vector3(0.0, 3.66, -0.16), Vector3(0.2, 0.2, 0.05))
	k.box(M_LENS, Vector3(0.0, 3.34, -0.16), Vector3(0.2, 0.2, 0.05))
	k.box(M_STEEL, Vector3(0.0, 3.02, -0.16), Vector3(0.2, 0.2, 0.05))
	return k.commit()


func _bench_mesh() -> ArrayMesh:
	var k: = MeshKit.new()
	for e in [-0.72, 0.72]:
		k.box(M_IRON, Vector3(e, 0.22, 0.0), Vector3(0.07, 0.44, 0.46))
		k.box(M_IRON, Vector3(e, 0.66, 0.2), Vector3(0.06, 0.46, 0.06))
	for i in 3:
		k.box(M_TIMBER, Vector3(0.0, 0.45, -0.16 + i * 0.16), 
			Vector3(1.72, 0.06, 0.13))
	for i in 2:
		k.box(M_TIMBER, Vector3(0.0, 0.66 + i * 0.18, 0.22), 
			Vector3(1.72, 0.13, 0.06))
	return k.commit()


func _bin_mesh() -> ArrayMesh:
	var k: = MeshKit.new()
	k.box(M_IRON, Vector3(0.0, 0.42, 0.0), Vector3(0.46, 0.84, 0.46))
	k.box(M_STEEL, Vector3(0.0, 0.88, 0.0), Vector3(0.52, 0.06, 0.52))
	return k.commit()


func _hydrant_mesh() -> ArrayMesh:
	var k: = MeshKit.new()
	k.box(M_RED, Vector3(0.0, 0.32, 0.0), Vector3(0.24, 0.64, 0.24))
	k.box(M_RED, Vector3(0.0, 0.7, 0.0), Vector3(0.3, 0.14, 0.3))
	for e in [-1.0, 1.0]:
		k.box(M_RED, Vector3(e * 0.19, 0.44, 0.0), Vector3(0.14, 0.14, 0.14))
	return k.commit()


func _bollard_mesh() -> ArrayMesh:
	var k: = MeshKit.new()
	k.box(M_IRON, Vector3(0.0, 0.44, 0.0), Vector3(0.17, 0.88, 0.17))
	k.box(M_STEEL, Vector3(0.0, 0.9, 0.0), Vector3(0.21, 0.05, 0.21))
	return k.commit()


func _planter_mesh() -> ArrayMesh:
	var k: = MeshKit.new()
	k.box(M_CONCRETE, Vector3(0.0, 0.3, 0.0), Vector3(1.3, 0.6, 0.8))
	k.box(M_TIMBER, Vector3(0.0, 0.62, 0.0), Vector3(1.1, 0.1, 0.62))
	return k.commit()


func _make_materials() -> void :
	M_IRON = _mat(COL_IRON, 0.62)
	M_STEEL = _mat(COL_STEEL, 0.48)
	M_CONCRETE = _mat(COL_CONCRETE, 0.92)
	M_TIMBER = _mat(COL_TIMBER, 0.94)
	M_RED = _mat(COL_RED, 0.72)
	var lens: = _mat(COL_LENS, 0.3)




	lens.emission_enabled = true
	lens.emission = COL_LENS
	lens.emission_energy_multiplier = 0.55
	M_LENS = lens


func _mat(c: Color, rough: = 0.8) -> StandardMaterial3D:
	var m: = StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = 0.0
	return m


func summary() -> String:
	if village:
		return "%d poles, %d lamps" % [poles, lamps]
	return "%d lamps, %d seats, %d shelters" % [lamps, seats, shelters]
