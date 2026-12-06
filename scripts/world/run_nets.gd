class_name RunNets
extends Node3D































const CAMO: = preload("res://scripts/world/camo_net.gd")


const CHUNK: = 16

const HW: = 2.15
const SPINE_STEP: = 0.9

const ON_CLOTH: = 0.5

var tn: Node3D = null
var _mis: = {}
var _dirty: = {}
var _wip: MeshInstance3D = null
var _wip_sig: = ""
var _wip_t: = 0


var _box: = Rect2()
var _box_dirty: = true

var builds: = 0
var last_build_us: = 0
var worst_build_us: = 0
var total_build_us: = 0


func setup(t: Node3D) -> void :
	tn = t
	name = "Nets"




func _lines():
	return tn.net_lines() if tn.has_method("net_lines") else null




func _chunk(c: Vector2i) -> Vector2i:
	return Vector2i(floori(float(c.x) / CHUNK), floori(float(c.y) / CHUNK))


static func is_lattice(c: Vector2i) -> bool:
	return c.x < 1000000 and c.x > -1000000



func _has(c: Vector2i) -> bool:
	return tn.netting.has(c) or tn.net_torn.has(c)




func axis_of(c: Vector2i) -> int:
	if _has(c + Vector2i(1, 0)) or _has(c - Vector2i(1, 0)):
		return 0
	if _has(c + Vector2i(0, 1)) or _has(c - Vector2i(0, 1)):
		return 1
	if tn.cells.has(c + Vector2i(0, 1)) or tn.cells.has(c - Vector2i(0, 1)):
		if not (tn.cells.has(c + Vector2i(1, 0)) or tn.cells.has(c - Vector2i(1, 0))):
			return 1
	return 0


static func _ax(axis: int) -> Vector3:
	return Vector3(1.0, 0.0, 0.0) if axis == 0 else Vector3(0.0, 0.0, 1.0)




func front_of(c: Vector2i, axis: int) -> float:
	var di: int = tn.step_side(c) if tn.cells.has(c) else -1
	if di < 0:
		return 0.0
	var d: Vector2i = TrenchNet.DIRS[di]
	var side: = _ax(axis).cross(Vector3.UP)
	var dot: = Vector3(float(d.x), 0.0, float(d.y)).dot(side)
	return signf(dot) if absf(dot) > 0.5 else 0.0



func _opts(c: Vector2i, axis: int) -> Dictionary:
	return CAMO.trench_opts(front_of(c, axis))




func cloth_y(c: Vector2i, p: Vector3) -> float:
	if not is_lattice(c):
		var h = _lines()
		return h.cloth_y(c, p) if h != null else NAN
	var axis: = axis_of(c)
	var ax: = _ax(axis)
	var side: = ax.cross(Vector3.UP)
	var w: Vector3 = tn.centre_of(c)
	var rel: = p - w
	var along: = rel.dot(ax)
	if absf(along) > TrenchNet.CELL * 0.5:
		return NAN
	var lat: = rel.dot(side)
	var o: = _opts(c, axis)
	if absf(lat) > HW + CAMO.reach_out(lat, o):
		return NAN
	var t: = (along + TrenchNet.CELL * 0.5) / TrenchNet.CELL
	return w.y + CAMO.y_at(lat, HW, t, o)



func _bounds() -> Rect2:
	if _box_dirty:
		_box_dirty = false
		var first: = true
		for d: Dictionary in [tn.netting, tn.net_torn]:
			for c: Vector2i in d:
				if not is_lattice(c):
					continue
				var w: Vector3 = tn.centre_of(c)
				var r: = Rect2(w.x - TrenchNet.CELL, w.z - TrenchNet.CELL, 
					TrenchNet.CELL * 2.0, TrenchNet.CELL * 2.0)
				_box = r if first else _box.merge(r)
				first = false

		var h = _lines()
		if h != null:
			var lb: Rect2 = h.bounds()
			if lb.size.x > 0.0:
				_box = lb if first else _box.merge(lb)
				first = false
		if first:
			_box = Rect2()
	return _box



func _far(p: Vector3) -> bool:
	var b: = _bounds()
	return b.size.x <= 0.0 or not b.has_point(Vector2(p.x, p.z))




func cover_at(p: Vector3, torn_too: = false) -> Vector2i:
	if _far(p):
		return TrenchNet.NONE
	var c: Vector2i = tn.cell_of(p)
	for d: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		var q: = c + d
		if not tn.netting.has(q) and not (torn_too and tn.net_torn.has(q)):
			continue
		if not is_nan(cloth_y(q, p)):
			return q

	var h = _lines()
	if h != null:
		return h.cover_at(p, torn_too)
	return TrenchNet.NONE




func under(feet: Vector3) -> Vector2i:
	if tn.netting.is_empty():
		return TrenchNet.NONE
	var q: = cover_at(feet)
	if q == TrenchNet.NONE:
		return q

	var y: = cloth_y(q, feet)
	return q if y - feet.y > 0.55 else TrenchNet.NONE



func over(burst: Vector3) -> Vector2i:
	if tn.netting.is_empty():
		return TrenchNet.NONE
	var q: = cover_at(burst)
	if q == TrenchNet.NONE:
		return q
	return q if absf(burst.y - cloth_y(q, burst)) < ON_CLOTH else TrenchNet.NONE








func side_of(burst: Vector3) -> Vector2i:
	if tn.netting.is_empty() or not CAMO.sides_up:
		return TrenchNet.NONE
	var q: = cover_at(burst)
	if q == TrenchNet.NONE:
		return q
	var cy: = cloth_y(q, burst)
	if is_nan(cy) or burst.y >= cy - ON_CLOTH or burst.y < -0.3:
		return TrenchNet.NONE
	if tn.runs != null and tn.runs.sdf(burst.x, burst.z) < 0.2:
		return TrenchNet.NONE
	return q






func shelters(burst: Vector3, feet: Vector3) -> bool:
	var kb: = over(burst)
	if kb == TrenchNet.NONE:
		kb = side_of(burst)
	if kb == TrenchNet.NONE:
		return false
	var km: = under(feet)
	if km == TrenchNet.NONE:
		return false
	if km == kb:
		return true




	if not is_lattice(kb) or not is_lattice(km):
		if kb.x == km.x and absi(kb.y - km.y) <= 1:
			return true
		var h = _lines()
		if h == null or is_lattice(kb) or is_lattice(km):
			return false
		var a: Vector2i = h.run_sec(kb)
		var b: Vector2i = h.run_sec(km)
		return a.x >= 0 and a.x == b.x and absi(a.y - b.y) <= 1

	var d: = km - kb
	if absi(d.x) + absi(d.y) != 1:
		return false
	var ax: = axis_of(kb)
	return axis_of(km) == ax and (d.x != 0) == (ax == 0)






func torn_by(at: Vector3, reach: float) -> Array:
	var out: Array = []
	if tn.netting.is_empty():
		return out
	var b: = _bounds()
	if b.size.x <= 0.0 or not b.grow(reach).has_point(Vector2(at.x, at.z)):
		return out


	var c0: Vector2i = tn.cell_of(at)
	var rc: = int(ceil(reach / TrenchNet.CELL)) + 1
	for dz in range( - rc, rc + 1):
		for dx in range( - rc, rc + 1):
			var c: = c0 + Vector2i(dx, dz)
			if not tn.netting.has(c) or not is_lattice(c):
				continue
			if not is_nan(cloth_y(c, at)):
				out.append(c)
				continue
			var axis: = axis_of(c)
			var ax: = _ax(axis)
			var side: = ax.cross(Vector3.UP)
			var rel: Vector3 = at - tn.centre_of(c)
			var lat: = rel.dot(side)
			var dd: = Vector2(maxf(absf(rel.dot(ax)) - TrenchNet.CELL * 0.5, 0.0), 
				maxf(absf(lat) - (HW + CAMO.reach_out(lat, _opts(c, axis))), 0.0))
			if dd.length() <= reach:
				out.append(c)
	var h = _lines()
	if h != null:
		out.append_array(h.keys_near(at, reach))
	return out





func hides(feet: Vector3, at: Vector3) -> bool:
	var q: = under(feet)
	if q == TrenchNet.NONE:
		return false
	var cy: = cloth_y(q, feet)
	return not is_nan(cy) and at.y > cy + 0.2






func hit(a: Vector3, b: Vector3, at: Array) -> Vector2i:
	if tn.netting.is_empty():
		return TrenchNet.NONE

	var top: float = CAMO.RIDGE_TOP + 0.35
	if minf(a.y, b.y) > top or maxf(a.y, b.y) < -0.2:
		return TrenchNet.NONE

	var bx: = _bounds()
	if bx.size.x <= 0.0 or not bx.intersects(Rect2(Vector2(minf(a.x, b.x), minf(a.z, b.z)), 
			Vector2(absf(a.x - b.x), absf(a.z - b.z))), true):
		return TrenchNet.NONE
	var prev_over: = true
	var prev: = a
	for i in 11:
		var p: = a.lerp(b, float(i) / 10.0)
		if p.y > top:
			prev = p
			continue
		var q: = cover_at(p)
		if q == TrenchNet.NONE:
			prev_over = true
			prev = p
			continue
		var y: = cloth_y(q, p)
		if p.y <= y + 0.06:
			if i == 0 or not prev_over:

				prev = p
				prev_over = false
				continue

			var lo: = prev
			var hi: = p
			for k in 7:
				var m: = lo.lerp(hi, 0.5)
				var my: = cloth_y(q, m)
				if is_nan(my) or m.y > my:
					lo = m
				else:
					hi = m
			if at.is_empty():
				at.append(hi)
			else:
				at[0] = hi
			return q
		prev_over = true
		prev = p
	return TrenchNet.NONE






func changed(c: Vector2i) -> void :
	_box_dirty = true

	var h = _lines()
	if h != null:
		for ck in h.note_change(c):
			_dirty[ck] = true
	if is_lattice(c):
		for d: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			_dirty[_chunk(c + d)] = true
	if not _deferred():
		pay_all()



func changed_all() -> void :
	_box_dirty = true
	for ck in _mis:
		_dirty[ck] = true
	for c: Vector2i in tn.netting:
		_dirty[_chunk(c)] = true
	for c: Vector2i in tn.net_torn:
		_dirty[_chunk(c)] = true
	var h = _lines()
	if h != null:
		for ck in h._chunk_lines:
			_dirty[ck] = true
		h._blocks_dirty = true
	if not _deferred():
		pay_all()


func _deferred() -> bool:
	return tn.game != null and is_inside_tree()


func owed() -> bool:
	var h = _lines()
	return not _dirty.is_empty() or _wip_owed() or (h != null and h.renav_owed())



func pay() -> bool:
	if not _dirty.is_empty():
		var ck: Vector2i = _dirty.keys()[0]
		_dirty.erase(ck)
		_build_chunk(ck)
		return true
	if _wip_owed():
		_build_wip()
		return true

	var h = _lines()
	if h != null and h.renav_owed():
		h.pay_renav()
		return true
	return false


func pay_all() -> void :
	while not _dirty.is_empty():
		var ck: Vector2i = _dirty.keys()[0]
		_dirty.erase(ck)
		_build_chunk(ck)
	if _wip_owed():
		_build_wip()
	var h = _lines()
	if h != null and h.renav_owed():
		h.pay_renav_all()


func _style() -> int:
	return CAMO.style_now(tn.game)


func _faction(team: int) -> int:
	if tn.game != null:
		return Game.faction_of(team)
	return Faction.Kind.BLUE if team % 2 == 0 else Faction.Kind.RED




func _build_chunk(ck: Vector2i) -> void :
	var t0: = Time.get_ticks_usec()
	var builders: = {}
	var keys: Array = []
	for c: Vector2i in tn.netting:
		if is_lattice(c) and _chunk(c) == ck:
			keys.append(c)
	for c: Vector2i in tn.net_torn:
		if is_lattice(c) and _chunk(c) == ck and not tn.netting.has(c):
			keys.append(c)
	for c: Vector2i in keys:
		var axis: = axis_of(c)
		var ad: = Vector2i(1, 0) if axis == 0 else Vector2i(0, 1)
		var prev: = c - ad

		if _has(prev) and axis_of(prev) == axis and _chunk(prev) == ck:
			continue
		var run: Array[Vector2i] = [c]
		var q: = c + ad
		while _has(q) and axis_of(q) == axis and _chunk(q) == ck:
			run.append(q)
			q += ad
		var cont_prev: = _has(prev) and axis_of(prev) == axis
		var cont_next: = _has(q) and axis_of(q) == axis
		var team: = int(tn.net_team.get(c, 0))
		var fac: = _faction(team)
		var b = builders.get(fac)
		if b == null:
			b = CAMO.Build.new()
			builders[fac] = b
		var spine: = PackedVector3Array()
		var hw: = PackedFloat32Array()
		var ax: = _ax(axis)
		var start: Vector3 = tn.centre_of(run[0]) - ax * (TrenchNet.CELL * 0.5)
		var length: = TrenchNet.CELL * float(run.size())
		var steps: = maxi(int(ceil(length / SPINE_STEP)), 1)
		for i in steps + 1:
			spine.append(start + ax * (length * float(i) / float(steps)))
			hw.append(HW)
		var secs: = PackedFloat32Array()
		var torn: = PackedByteArray()
		for i in run.size() + 1:
			secs.append(TrenchNet.CELL * float(i))
		for k: Vector2i in run:
			torn.append(1 if not tn.netting.has(k) else 0)
		var o: = _opts(run[0], axis)
		o["sections"] = secs
		o["torn"] = torn
		o["drape_start"] = not cont_prev
		o["poles_start"] = not cont_prev
		o["drape_end"] = not cont_next
		o["seed"] = run[0].x * 7919 + run[0].y * 104729
		o["peg_ok"] = _peg_ok
		b.build(spine, hw, o)

	var lh = _lines()
	if lh != null:
		lh.build_chunk(ck, builders, _faction)
	var mi: MeshInstance3D = _mis.get(ck)
	if builders.is_empty():
		if mi != null:
			mi.queue_free()
			_mis.erase(ck)
	else:
		var mesh: = ArrayMesh.new()
		var box: = AABB()
		var first: = true
		var style: = _style()
		for fac: int in builders:


			var arr: Array = builders[fac].arrays()
			if arr.is_empty():
				continue
			mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			mesh.surface_set_material(mesh.get_surface_count() - 1, CAMO.material(style, fac))
			var bb: AABB = builders[fac].aabb()
			box = bb if first else box.merge(bb)
			first = false
		mesh.custom_aabb = box
		if mi == null:
			mi = MeshInstance3D.new()
			mi.name = "NetChunk_%d_%d" % [ck.x, ck.y]
			add_child(mi)
			_mis[ck] = mi
		mi.mesh = mesh
	builds += 1
	last_build_us = Time.get_ticks_usec() - t0
	worst_build_us = maxi(worst_build_us, last_build_us)
	total_build_us += last_build_us



func _peg_ok(p: Vector3) -> Vector3:
	var c: Vector2i = tn.cell_of(p)
	if not tn.cells.has(c):
		return p
	var w: Vector3 = tn.centre_of(c)
	var d: = p - w
	d.y = 0.0

	if absf(d.x) > absf(d.z):
		p.x = w.x + signf(d.x) * (TrenchNet.CELL * 0.5 + 0.25)
	else:
		p.z = w.z + signf(d.z) * (TrenchNet.CELL * 0.5 + 0.25)
	return p




func _wip_sig_now() -> String:
	var s: = ""
	for c: Vector2i in tn.works:
		if not is_lattice(c):
			continue
		var w: Dictionary = tn.works[c]
		var meta: Dictionary = w.get("meta", {})
		if String(meta.get("job", "")) != TrenchNet.JOB_NET:
			continue
		s += "%d,%d,%d;" % [c.x, c.y, int(float(w.get("done", 0.0)) * 24.0)]
	var h = _lines()
	if h != null:
		s += h.wip_sig()
	return s


func _wip_owed() -> bool:
	if tn.works.is_empty() and _wip_sig == "":
		return false

	if SimClock.ms() - _wip_t < int(TrenchNet.WORK_REDRAW * 1000.0):
		return false
	return _wip_sig_now() != _wip_sig


func _build_wip() -> void :
	_wip_t = SimClock.ms()
	_wip_sig = _wip_sig_now()
	var builders: = {}
	for c: Vector2i in tn.works:
		if not is_lattice(c):
			continue
		var w: Dictionary = tn.works[c]
		var meta: Dictionary = w.get("meta", {})
		if String(meta.get("job", "")) != TrenchNet.JOB_NET:
			continue
		var done: = clampf(float(w.get("done", 0.0)), 0.0, 1.0)
		var axis: = axis_of(c)
		var ax: = _ax(axis)
		var start: Vector3 = tn.centre_of(c) - ax * (TrenchNet.CELL * 0.5)
		var spine: = PackedVector3Array()
		var hw: = PackedFloat32Array()
		for i in 5:
			spine.append(start + ax * (TrenchNet.CELL * float(i) / 4.0))
			hw.append(HW)
		var o: = _opts(c, axis)
		o["poles_up"] = clampf(done * 2.2, 0.12, 1.0)
		o["reach"] = clampf((done - 0.45) / 0.55, 0.0, 1.0)
		o["extras"] = 0.0 if done < 0.9 else 1.0
		o["seed"] = c.x * 7919 + c.y * 104729
		o["peg_ok"] = _peg_ok
		var fac: = _faction(int(w.get("team", 0)))
		var b = builders.get(fac)
		if b == null:
			b = CAMO.Build.new()
			builders[fac] = b
		b.build(spine, hw, o)
	var lh = _lines()
	if lh != null:
		lh.build_wip(builders, _faction)
	if builders.is_empty():
		if _wip != null:
			_wip.mesh = null
		return
	if _wip == null:
		_wip = MeshInstance3D.new()
		_wip.name = "NetWorks"
		add_child(_wip)
	var mesh: = ArrayMesh.new()
	var style: = _style()
	var box: = AABB()
	var first: = true
	for fac: int in builders:


		var arr: Array = builders[fac].arrays()
		if arr.is_empty():
			continue
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		mesh.surface_set_material(mesh.get_surface_count() - 1, CAMO.material(style, fac))
		var bb: AABB = builders[fac].aabb()
		box = bb if first else box.merge(bb)
		first = false
	mesh.custom_aabb = box
	_wip.mesh = mesh





func near(at: Vector3, reach: float) -> bool:
	for mi: MeshInstance3D in _mis.values() + ([_wip] if _wip != null else []):
		if mi == null or mi.mesh == null:
			continue
		var box: AABB = mi.mesh.custom_aabb
		var cp: = Vector2(clampf(at.x, box.position.x, box.end.x), 
			clampf(at.z, box.position.z, box.end.z))
		if cp.distance_to(Vector2(at.x, at.z)) < reach:
			return true
	return false



func meshes() -> Dictionary:
	return _mis
