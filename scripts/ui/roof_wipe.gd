class_name RoofWipe
extends RefCounted






















static var on: bool = not UserArgs.args.has("--oldroofwipe")


const OPEN_S: = 0.34

const SOFT: = 0.6

const MAST: = 1.2


static var _of: = {}

static var opened: = 0
static var closed: = 0
static var dressed: = 0
static var lumped: = 0


class Wipe:
	var b = null
	var lo: = 0.0
	var hi: = 0.0

	var now: = 1.0
	var was: = 1.0
	var drawn: = -1.0

	var recs: Array = []

	var mats: Array = []

	var lumps: Array = []
	var shown: = true

	var cut = null



static func takes(b) -> bool:
	return on and b != null and b.roof != null and is_instance_valid(b.roof) and RoofView.roof_ghost <= 0.02




static func takes_deck(b) -> bool:
	return on and b != null and RoofView.roof_ghost <= 0.02 and RoofView.deck_house(b)



static func standing(b) -> bool:
	if takes(b):
		return float(b.roof_alpha) > 0.03
	return takes_deck(b) and int(b.focus_floor) <= 1 and float(b.floor_alpha) > 0.03



static func whole(b) -> bool:
	return float(b.roof_alpha) >= 0.97 if takes(b) else (float(b.floor_alpha) >= 0.97 if takes_deck(b) else true)



static func step(b, alpha: float, want: float, delta: float) -> float:
	if want > alpha and WallCut.low(b):
		return alpha
	return move_toward(alpha, want, delta / OPEN_S)




static func at(b, alpha: float) -> void :
	var id: int = b.get_instance_id()
	var w: Wipe = _of.get(id)
	if alpha >= 0.999:
		if w != null:
			_end(w)
			_of.erase(id)
			closed += 1
		return
	if w == null:
		w = _start(b)
		_of[id] = w
		opened += 1
	w.was = w.now
	w.now = alpha
	var show: bool = alpha > 0.02
	if show != w.shown:
		w.shown = show
		for r: Array in w.recs:
			if is_instance_valid(r[0]):
				(r[0] as GeometryInstance3D).visible = show and bool(r[4])
	if show:
		_draw(w, w.was)



static func frame() -> void :
	if _of.is_empty():
		return
	var f: = Engine.get_physics_interpolation_fraction()
	for id in _of:
		var w: Wipe = _of[id]
		if w.shown and (w.was != w.now or w.drawn != w.now):
			_draw(w, lerpf(w.was, w.now, f))



static func clear() -> void :
	for id in _of:
		_end(_of[id])
	_of.clear()



static func let_go(b) -> void :
	var w: Wipe = _of.get(b.get_instance_id()) if b != null else null
	if w == null:
		return
	for r: Array in w.recs:
		if is_instance_valid(r[0]):
			(r[0] as GeometryInstance3D).material_override = r[1]
			(r[0] as GeometryInstance3D).material_overlay = r[3]
	_of.erase(b.get_instance_id())



static func plane(b) -> float:
	var w: Wipe = _of.get(b.get_instance_id()) if b != null else null
	return INF if w == null else ( - INF if not w.shown else lerpf(w.lo, w.hi + SOFT, w.drawn))



static func any(arena) -> bool:
	if not on or arena == null:
		return false
	for b in arena.buildings:
		if b != null and not b.fallen and (takes(b) or takes_deck(b)):
			return true
	return false



static var warmed: = 0
const ROOFS_WARMED: = 40



static func warm(holder: Node3D, arena) -> void :
	if not any(arena):
		return
	var w: = Wipe.new()
	w.cut = WallCut.Cut.new()
	w.cut.y = 100000.0
	var seen: = {}
	var n: = 0
	for b in arena.buildings:
		if b == null or b.fallen or not (takes(b) or takes_deck(b)):
			continue
		n += 1
		if n > ROOFS_WARMED:
			break
		var pieces: Array = []
		for part in (([b.roof] + b.roof_parts) if takes(b) else (b.floor_parts + b.upper_parts)):
			if part != null and is_instance_valid(part):
				_collect(part, pieces)
		for e: Array in pieces:
			var mi: = e[0] as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var closed_box: = Arena.is_box_mesh(mi)
			for i in mi.mesh.get_surface_count():
				var src: Material = mi.material_override
				if src == null:
					src = mi.get_surface_override_material(i)
				if src == null:
					src = mi.mesh.surface_get_material(i)
				if src == null:
					continue
				var sm: = src as ShaderMaterial
				var bm: = src as BaseMaterial3D
				var what = sm.shader.get_instance_id() if sm != null and sm.shader != null else (2 if bm != null and bm.cull_mode == BaseMaterial3D.CULL_DISABLED
					else (1 if closed_box else 0))
				var fmt: int = (mi.mesh as ArrayMesh).surface_get_format(i) if mi.mesh is ArrayMesh else -1
				var key: = [what, closed_box, fmt, mi.cast_shadow]
				if seen.has(key):
					continue
				seen[key] = true
				var t: = _copy(w, src, closed_box)
				if t == null:
					continue
				var q: = MeshInstance3D.new()
				q.mesh = mi.mesh
				q.material_override = t
				q.cast_shadow = mi.cast_shadow
				q.scale = Vector3(0.002, 0.002, 0.002)
				holder.add_child(q)
				warmed += 1




static func _start(b) -> Wipe:
	var w: = Wipe.new()
	w.b = b
	w.cut = WallCut.Cut.new()
	w.cut.b = b
	var pieces: Array = []
	var bulk: = AABB()
	var deck: = not takes(b)
	if deck:
		for part in b.floor_parts:
			if is_instance_valid(part):
				var k: = _collect(part, pieces)
				bulk = k if not bulk.has_volume() else bulk.merge(k)
		for part in b.upper_parts:
			if is_instance_valid(part) and not b.floor_parts.has(part):
				_collect(part, pieces)
	else:
		bulk = _collect(b.roof, pieces)
		for part in b.roof_parts:
			if is_instance_valid(part) and part != b.roof:
				_collect(part, pieces)

	var lo: = INF
	var hi: = - INF
	for e: Array in pieces:
		lo = minf(lo, (e[1] as AABB).position.y)
		hi = maxf(hi, (e[1] as AABB).end.y)
	var main: = AABB() if deck else _sections(b)
	if not main.has_volume():
		main = bulk if bulk.has_volume() else AABB(Vector3(0.0, lo, 0.0), Vector3(1.0, hi - lo, 1.0))
	elif bulk.has_volume():
		main = main.merge(bulk)
	var walls: float = (float(b.upper_y) if b.has_upper else float(b.centre.y)) + BuildingGen.WALL_H
	w.hi = minf(hi, main.end.y + MAST)
	w.lo = minf(maxf(main.position.y, (float(b.upper_y) if deck else walls) - 0.6), w.hi - 0.3)
	w.cut.y = w.hi + SOFT
	w.cut.plane = w.cut.y
	for e: Array in pieces:
		_wear(w, e[0], e[1])

	if bool(b.get("is_vhouse")):
		RoomReal.ask()
	return w



static func _sections(b) -> AABB:
	var all: = AABB()
	for list in [b.roof_sections, b.roof_gables]:
		for n in list:
			if n is GeometryInstance3D and is_instance_valid(n):
				var box: AABB = (n as GeometryInstance3D).global_transform * (n as GeometryInstance3D).get_aabb()
				all = box if not all.has_volume() else all.merge(box)
	return all


static func _collect(n: Node, out: Array) -> AABB:
	var all: = AABB()
	if n is GeometryInstance3D:
		var gi: = n as GeometryInstance3D
		var box: AABB = gi.global_transform * gi.get_aabb()
		out.append([gi, box])
		all = box
	for c in n.get_children():
		var k: = _collect(c, out)
		if k.has_volume():
			all = k if not all.has_volume() else all.merge(k)
	return all


static func _wear(w: Wipe, gi: GeometryInstance3D, box: AABB) -> void :
	var rec: Array = [gi, gi.material_override, [], gi.material_overlay, gi.visible]
	var ok: = true
	var closed_box: = gi is MeshInstance3D and Arena.is_box_mesh(gi as MeshInstance3D)
	if gi.material_override != null:
		var t: = _copy(w, gi.material_override, closed_box)
		if t != null:
			gi.material_override = t
		else:
			ok = false
	elif gi is MeshInstance3D and (gi as MeshInstance3D).mesh != null:
		var mi: = gi as MeshInstance3D
		var surf: Array = []
		for i in mi.mesh.get_surface_count():
			var o: = mi.get_surface_override_material(i)
			surf.append(o)
			var active: Material = o if o != null else mi.mesh.surface_get_material(i)
			if active == null:
				continue
			var t: = _copy(w, active, closed_box)
			if t != null:
				mi.set_surface_override_material(i, t)
			else:
				ok = false
		rec[2] = surf
	elif gi is MultiMeshInstance3D and (gi as MultiMeshInstance3D).multimesh != null and (gi as MultiMeshInstance3D).multimesh.mesh != null\
	and (gi as MultiMeshInstance3D).multimesh.mesh.get_surface_count() == 1:
		var t: = _copy(w, (gi as MultiMeshInstance3D).multimesh.mesh.surface_get_material(0), false)
		if t != null:
			gi.material_override = t
		else:
			ok = false
	else:
		ok = false
	if gi.material_overlay != null:
		var over: = _copy(w, gi.material_overlay, false)
		gi.material_overlay = over
	w.recs.append(rec)
	dressed += 1
	if not ok:
		w.lumps.append([gi, box.get_center().y, gi.visible])
		lumped += 1



static func _copy(w: Wipe, src: Material, closed_box: bool) -> Material:
	if src == null:
		return null
	var key: = [src, closed_box]
	if w.cut.twins.has(key):
		return w.cut.twins[key]
	var t: Material = null
	if src is BaseMaterial3D:
		t = WallCut._replica(src as BaseMaterial3D, closed_box, w.cut.y, true)
		if t != null:
			w.mats.append([t, &"cut_y", &"cut_soft"])
	elif src is ShaderMaterial:
		t = WallCut._cut_copy(src as ShaderMaterial, w.cut.y)
		if t != null:
			w.mats.append([t, &"wallcut_y", &"wallcut_soft"])
	w.cut.twins[key] = t
	return t


static func _end(w: Wipe) -> void :
	for r: Array in w.recs:
		var gi = r[0]
		if not is_instance_valid(gi):
			continue
		gi.material_override = r[1]
		if gi is MeshInstance3D and not (r[2] as Array).is_empty():
			var mi: = gi as MeshInstance3D
			for i in mini((r[2] as Array).size(), mi.get_surface_override_material_count()):
				mi.set_surface_override_material(i, r[2][i])
		gi.material_overlay = r[3]
		gi.visible = bool(r[4])
	w.recs.clear()
	w.mats.clear()
	w.lumps.clear()
	w.cut = null



static func _draw(w: Wipe, alpha: float) -> void :
	w.drawn = alpha
	var y: = lerpf(w.lo, w.hi + SOFT, alpha)
	for m: Array in w.mats:
		(m[0] as ShaderMaterial).set_shader_parameter(m[1], y)
		(m[0] as ShaderMaterial).set_shader_parameter(m[2], SOFT)
	for l: Array in w.lumps:
		if is_instance_valid(l[0]):
			(l[0] as GeometryInstance3D).visible = bool(l[2]) and float(l[1]) <= y
