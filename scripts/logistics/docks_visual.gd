class_name DocksVisual
extends RefCounted








































const MODEL = preload("res://Assets/Buildings/Docks/docks.glb")
const LAYOUT_PATH: = "res://Assets/Buildings/Docks/docks_layout.json"






const STAGES: = {
	"Piles": [0.0, 0.16, "low", "drive", 3.4], 
	"HangarFloor": [0.04, 0.18, "low", "drive", 0.5], 
	"Wharf": [0.1, 0.3, "low", "drive", 0.6], 
	"Pontoon": [0.16, 0.34, "low", "drive", 0.9], 
	"Yard": [0.18, 0.56, "low", "drive", 0.4], 
	"BridgePark": [0.26, 0.52, "low", "drop", 1.6], 
	"HangarFrame": [0.22, 0.42, "mid", "grow", 0.0], 
	"Office": [0.24, 0.44, "mid", "drop", 1.4], 
	"Annex": [0.3, 0.5, "mid", "grow", 0.0], 
	"Gangway": [0.34, 0.48, "low", "drop", 1.2], 
	"HangarWalls": [0.36, 0.58, "mid", "grow", 0.0], 
	"Interior": [0.4, 0.6, "mid", "drop", 0.9], 
	"CraneBase": [0.44, 0.66, "mid", "grow", 0.0], 
	"HangarRoof": [0.5, 0.72, "roof", "drop", 2.6], 
	"Hoist": [0.52, 0.7, "upper", "grow", 0.0], 
	"Mast": [0.58, 0.82, "upper", "grow", 0.0], 
	"Drums": [0.6, 0.76, "upper", "drop", 1.0], 
	"LandDoor": [0.64, 0.78, "mid", "grow", 0.0], 
	"WaterDoor": [0.66, 0.8, "mid", "grow", 0.0], 
	"CraneTop": [0.66, 0.86, "upper", "drop", 3.0], 
	"Vent0": [0.72, 0.8, "roof", "drop", 0.8], 
	"Vent1": [0.74, 0.82, "roof", "drop", 0.8], 
	"Vent2": [0.76, 0.84, "roof", "drop", 0.8], 
	"Masts": [0.7, 0.9, "upper", "grow", 0.0], 
	"Flag": [0.86, 0.96, "upper", "grow", 0.0], 
	"Lights": [0.92, 1.0, "upper", "grow", 0.0], 
}




const TEAM_PAINT: = [Color(0.07, 0.22, 0.55), Color(0.52, 0.1, 0.05)]



const REACH: = 34.0
const REACH_WATER: = 14.0

const FIT: = [-12.0, -6.0, 0.0, 6.0, 12.0]




const SLIDE: = [0.0, 0.7, -0.7, 1.4, -1.4, 2.1, -2.1]




const NEAR_BASE: = 70.0


const DOOR_TIME: = 4.5
const DOOR_LEAD: = 6.0


const SLEW_SPAN: = 1.15
const SLEW_RATE: = 0.16

static var _lay: Dictionary = {}



static var _off: = -1


static func enabled() -> bool:
	if _off < 0:
		_off = 1 if UserArgs.args.has("--nodocks") else 0
	return _off == 0


static func layout() -> Dictionary:
	if _lay.is_empty():
		var txt: = FileAccess.get_file_as_string(LAYOUT_PATH)
		var parsed: Variant = JSON.parse_string(txt)
		_lay = parsed if parsed is Dictionary else {}
	return _lay


static func _v3(a: Array) -> Vector3:
	return Vector3(float(a[0]), float(a[1]), float(a[2]))








static func site_for(g: Node, at: Vector3) -> Dictionary:
	var arena = g.get("arena") if g != null else null
	var water: WaterNet = arena.water if arena != null else null
	if water == null or water.rivers.is_empty():
		return {"why": "NEEDS A RIVER"}
	var p: = Vector2(at.x, at.z)
	var e: = water.edge_at(p)
	if e > REACH or e < - REACH_WATER:
		return {"why": "NOT ON A RIVERBANK"}
	var w: = _to_waterline(water, p)
	if w == Vector2.INF:
		return {"why": "NOT ON A RIVERBANK"}
	var inland: = _grad(water, w)
	if inland.length_squared() < 1e-06:
		return {"why": "NOT ON A RIVERBANK"}
	inland = inland.normalized()
	var along: = Vector2( - inland.y, inland.x)

	var pts: Array[Vector2] = []
	for s: float in FIT:
		var q: = _to_waterline(water, w + along * s)
		if q != Vector2.INF:
			pts.append(q)
	if pts.size() < 3:
		return {"why": "NOT ON A RIVERBANK"}
	var mean: = Vector2.ZERO
	for q in pts:
		mean += q
	mean /= float(pts.size())
	var sxx: = 0.0
	var sxy: = 0.0
	var syy: = 0.0
	for q in pts:
		var d: = q - mean
		sxx += d.x * d.x
		sxy += d.x * d.y
		syy += d.y * d.y
	var ang: = 0.5 * atan2(2.0 * sxy, sxx - syy)
	var line: = Vector2(cos(ang), sin(ang))
	var out: = Vector2( - line.y, line.x)
	if out.dot(inland) > 0.0:
		out = - out

	var bend: = 0.0
	for q in pts:
		bend = maxf(bend, absf((q - mean).dot(out)))
	var base: = mean + line * (w - mean).dot(line)
	var yaw: = atan2(out.x, out.y)
	var basis: = Basis(Vector3.UP, yaw)
	var best: = {}
	var best_bad: = 1 << 20
	for s: float in SLIDE:
		var o: = base + out * s
		var site: = {"at": Vector3(o.x, 0.0, o.y), "yaw": yaw, "basis": basis}
		var bad: = _probe(water, arena, site)
		if bad.is_empty():
			if bend > 3.2:
				site["why"] = "THE BANK BENDS TOO MUCH HERE"
			return site
		if bad.size() < best_bad:
			best_bad = bad.size()
			best = site
			best["why"] = String(bad[0])
	return best



static func _to_waterline(water: WaterNet, p: Vector2) -> Vector2:
	var q: = p
	for i in 5:
		var e: = water.edge_at(q)
		if absf(e) < 0.05:
			return q
		var gr: = _grad(water, q)
		if gr.length_squared() < 1e-06:
			return Vector2.INF
		q -= gr.normalized() * e
	return q


static func _grad(water: WaterNet, p: Vector2) -> Vector2:
	var h: = 0.8
	return Vector2(water.edge_at(p + Vector2(h, 0.0)) - water.edge_at(p - Vector2(h, 0.0)), 
		water.edge_at(p + Vector2(0.0, h)) - water.edge_at(p - Vector2(0.0, h))) / (2.0 * h)



static func world_of(site: Dictionary, x: float, z: float, y: = 0.0) -> Vector3:
	var b: Basis = site.basis
	return (site.at as Vector3) + b * Vector3(x, y, z)



static func _probe(water: WaterNet, arena, site: Dictionary) -> Array:
	var lay: = layout()
	var pr: Dictionary = lay.get("probes", {})
	var half: float = float(arena.half) - 4.0 if arena != null else 1000000000.0
	var bad: Array = []
	for q: Array in pr.get("wet", []):
		var wp: = world_of(site, float(q[0]), float(q[1]))
		var p2: = Vector2(wp.x, wp.z)
		if water.edge_at(p2) > -0.4 or water.depth_at(p2) < 0.25:
			bad.append("ITS RIVER END IS NOT IN THE WATER")
	for q: Array in pr.get("deep", []):
		var wp: = world_of(site, float(q[0]), float(q[1]))
		if water.depth_at(Vector2(wp.x, wp.z)) < 0.8:
			bad.append("THE WATER IS TOO SHALLOW FOR BOATS")
	for q: Array in pr.get("dry", []):
		var lz: = float(q[1])
		var wp: = world_of(site, float(q[0]), lz)
		var need: = WaterNet.BANK_RUN - 1.0 if lz > -8.0 else WaterNet.BANK_RUN + 0.6
		if water.edge_at(Vector2(wp.x, wp.z)) < need:
			bad.append("ITS LAND END IS IN THE RIVER")
		if absf(wp.x) > half or absf(wp.z) > half:
			bad.append("OFF MAP")


	var wh: Dictionary = lay.get("wharf", {})
	var front: = float(wh.get("front", 1.2)) - 0.2
	var rect: Array = wh.get("rect", [-15, -7, 30, 8.2])
	for k in 5:
		var x: = float(rect[0]) + 1.0 + (float(rect[2]) - 2.0) * float(k) / 4.0
		var wp: = world_of(site, x, front)
		if water.edge_at(Vector2(wp.x, wp.z)) > 1.1:
			bad.append("THE WHARF DOES NOT REACH THE WATER")
	return bad





static func footprint_points(step: = 3.0) -> Array[Vector2]:
	var fp: Array = layout().get("footprint", [-15, -22, 30, 31])
	var out: Array[Vector2] = []
	var nx: = maxi(2, int(ceil(float(fp[2]) / step)))
	var nz: = maxi(2, int(ceil(float(fp[3]) / step)))
	for j in nz + 1:
		for i in nx + 1:
			out.append(Vector2(float(fp[0]) + float(fp[2]) * float(i) / float(nx), 
				float(fp[1]) + float(fp[3]) * float(j) / float(nz)))
	return out






static func ground_error(g: Node, site: Dictionary) -> String:
	var arena = g.get("arena") if g != null else null
	if arena == null:
		return "NO GROUND"
	var pts: = _footprint_world(site)
	var plan = arena.get("plan")


	var net = g.get("supply")
	if net != null:
		for wp in pts:
			if not net.off_supply_road(wp, SupplyNet.ROAD_CLEAR):
				return SupplyNet.road_words()
	elif plan != null:
		for wp in pts:
			if not plan.off_road(Vector2(wp.x, wp.z), SupplyNet.ROAD_CLEAR):
				return "ON THE ROAD"

	for b in arena.bridges:
		if not is_instance_valid(b):
			continue
		for r: Rect2 in b.footprint_rects():
			var big: = r.grow(6.0)
			for wp in pts:
				if big.has_point(Vector2(wp.x, wp.z)):
					return "TOO NEAR A BRIDGE"
	for wp in pts:
		if arena.building_at(wp, 1.0) != null:
			return "ON A BUILDING"
	return CapturePoints.ground_error(g, land_anchor(site), 16.0)


static func _footprint_world(site: Dictionary) -> Array[Vector3]:
	var out: Array[Vector3] = []
	for q in footprint_points():
		out.append(world_of(site, q.x, q.y))
	return out




static func land_anchor(site: Dictionary) -> Vector3:
	var h: Array = layout().get("hangar", {}).get("rect", [1, -14.6, 12, 23.2])
	return world_of(site, float(h[0]) + float(h[2]) * 0.5, float(h[1]) + 4.0)




static func placement_error(g: Node, at: Vector3, team: int) -> String:
	var site: = site_for(g, at)
	if site.has("why"):
		return String(site.why)
	var net = g.get("supply")
	if net == null:
		return "NO SUPPLY NET"
	var anchor: = land_anchor(site)
	if Facility.host_for(g, anchor, team, NEAR_BASE) == null:
		return "NEEDS A BASE NEARBY"
	var why: = ground_error(g, site)
	if why != "":
		return why
	var road_pts: = _footprint_world(site)
	for f in net.fobs:
		if not is_instance_valid(f):
			continue
		for wp in road_pts:
			if wp.distance_to(f.global_position) < Fob.PAD * 0.5 + 5.0:
				return "TOO NEAR A BASE"
	for other: Facility in net.facilities:
		if not is_instance_valid(other):
			continue
		if other.kind == Facility.Kind.DOCKS:
			if other.global_position.distance_to(site.at) < 44.0:
				return "TOO NEAR DOCKS"
			continue
		var r2: float = Facility.PAD[other.kind] * 0.5 + 3.0
		for wp in road_pts:
			if wp.distance_to(other.global_position) < r2:
				return "TOO NEAR %s" % Facility.KIND_NAME[other.kind]
	return ""




var f: Facility = null
var site: Dictionary = {}
var parts: Array[Dictionary] = []
var _last: = -1.0
var _water_door: Node3D = null
var _land_door: Node3D = null
var _crane: Node3D = null
var _vents: Array[Node3D] = []
var _flag: Node3D = null
var _lamps: Array[MeshInstance3D] = []

var door_water: = 0.0
var door_land: = 0.0

var want_water: = false
var want_land: = false
var hold_water: = 0.0
var hold_land: = 0.0
var _slew: = 0.0
var _slew_to: = 0.0
var _slew_wait: = 0.0
var _vent_spin: Array[float] = []
var _rng: = RandomNumberGenerator.new()

var box_ids: PackedInt32Array = []
var bodies: Array[StaticBody3D] = []
var slots: Array = []
var _blocks: Array = []
var _lanes: Array = []
var _riprap: Node3D = null


func _init(fac: Facility) -> void :
	f = fac
	site = {"at": fac.global_position, "yaw": fac.rotation.y, 
		"basis": Basis(Vector3.UP, fac.rotation.y)}
	_rng.seed = hash(Vector2(site.at.x, site.at.z))
	var lay: = layout()
	var paint: Color = TEAM_PAINT[fac.team % TEAM_PAINT.size()]
	var imported: = MODEL.instantiate() as Node3D
	for child in imported.get_children():
		var mesh: = child as MeshInstance3D
		if mesh == null:
			continue
		var key: = String(mesh.name)
		if not STAGES.has(key):
			push_error("Unmapped docks stage: " + key)
			continue
		imported.remove_child(mesh)
		mesh.owner = null
		_dress(mesh, key, paint)
		var st: Array = STAGES[key]
		fac._band_node(String(st[2])).add_child(mesh)
		parts.append({"node": mesh, "rest": mesh.transform, "key": key})
		match key:
			"WaterDoor":
				_water_door = mesh
			"LandDoor":
				_land_door = mesh
			"CraneTop":
				_crane = mesh
			"Lights":
				mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_:
				if key.begins_with("Vent"):
					_vents.append(mesh)
					_vent_spin.append(_rng.randf_range(1.6, 2.6))
	imported.free()

	var fl: Array = lay.get("flag", [14.3, 7.46, -4.6])
	fac._flag_at(Vector3(float(fl[0]) + 0.06, float(fl[1]), float(fl[2])), - PI * 0.5, 
		float(lay.get("flag_w", 1.6)), 1.0)
	_flag = fac._structure.find_child("Flag", true, false) as Node3D

	var tops: Array[Vector3] = []
	for s: Array in lay.get("smoke", []):
		tops.append(_v3(s))
	if not tops.is_empty():
		fac._build_chimney_smoke(tops)
	_slew = 0.0
	_slew_to = _rng.randf_range( - SLEW_SPAN, SLEW_SPAN)
	set_build_progress(1.0)




func _dress(mesh: MeshInstance3D, key: String, paint: Color) -> void :
	if mesh.mesh == null:
		return
	for i in mesh.mesh.get_surface_count():
		var src: = mesh.mesh.surface_get_material(i) as BaseMaterial3D
		if src == null:
			continue
		var rn: = src.resource_name
		if rn.begins_with("TeamPaint"):
			var tp: = src.duplicate() as StandardMaterial3D
			tp.albedo_color = paint
			mesh.set_surface_override_material(i, tp)
			continue
		if rn.begins_with("Lamp"):

			var lm: = src.duplicate() as StandardMaterial3D
			lm.emission_energy_multiplier = 0.55
			mesh.set_surface_override_material(i, lm)
			continue
		if StructureMat.winter and not src.emission_enabled\
		and not rn.begins_with("Glazing") and not rn.begins_with("Water"):
			mesh.set_surface_override_material(i, Fob._snow_material(src))


func finish_setup() -> void :


	_last = -1.0
	set_build_progress(1.0)




func set_build_progress(progress: float) -> void :
	var p: = clampf(progress, 0.0, 1.0)
	if is_equal_approx(p, _last):
		return
	_last = p
	for part in parts:

		var held = part.node
		if not is_instance_valid(held) or not (held as Node3D).is_inside_tree():
			continue
		var node: Node3D = held
		var st: Array = STAGES[part.key]
		var t: = clampf((p - float(st[0])) / (float(st[1]) - float(st[0])), 0.0, 1.0)
		var e: = t * t * (3.0 - 2.0 * t)
		node.visible = t > 0.0
		node.transform = part.rest
		if t >= 1.0:
			continue
		match String(st[3]):
			"drive":
				node.position.y -= float(st[4]) * (1.0 - e)
			"drop":
				node.position.y += float(st[4]) * (1.0 - e)
				node.scale = Vector3.ONE * lerpf(0.92, 1.0, e)
			_:
				node.scale.y = maxf(0.03, e)
	if is_instance_valid(_flag):
		_flag.visible = p >= 0.94




func process(delta: float, running: bool) -> void :
	if hold_water > 0.0:
		hold_water -= delta
	if hold_land > 0.0:
		hold_land -= delta
	var tw: = 1.0 if (want_water or hold_water > 0.0) else 0.0
	var tl: = 1.0 if (want_land or hold_land > 0.0) else 0.0
	door_water = move_toward(door_water, tw, delta / DOOR_TIME)
	door_land = move_toward(door_land, tl, delta / DOOR_TIME)
	_shutter(_water_door, "WaterDoor", door_water)
	_shutter(_land_door, "LandDoor", door_land)
	if running and is_instance_valid(_crane):


		if absf(_slew - _slew_to) < 0.01:
			_slew_wait -= delta
			if _slew_wait <= 0.0:
				_slew_to = _rng.randf_range( - SLEW_SPAN, SLEW_SPAN)
				_slew_wait = _rng.randf_range(5.0, 14.0)
		else:
			_slew = move_toward(_slew, _slew_to, SLEW_RATE * delta)
		var rest: Transform3D = _rest_of(_crane)
		_crane.transform = Transform3D(rest.basis.rotated(Vector3.UP, _slew), rest.origin)
	for i in _vents.size():


		var v = _vents[i]
		if is_instance_valid(v) and (v as Node3D).visible:
			(v as Node3D).rotate_y(_vent_spin[i] * delta)


func _shutter(n, key: String, t: float) -> void :



	if not is_instance_valid(n) or _last < 1.0:
		return
	var sh: Node3D = n
	var rest: = _rest_of(sh)


	sh.transform = Transform3D(rest.basis.scaled(Vector3(1.0, maxf(0.04, 1.0 - t), 1.0)), 
		rest.origin)


func _rest_of(n: Node3D) -> Transform3D:
	for part in parts:
		if part.node == n:
			return part.rest
	return n.transform



func expect(boat: bool) -> void :
	want_water = boat
	want_land = not boat


func released(boat: bool) -> void :
	if boat:
		want_water = false
		hold_water = 6.0
	else:
		want_land = false
		hold_land = 6.0





func to_world(local: Vector3) -> Vector3:
	return f.global_transform * local



func nav_blocks() -> Array:
	return _blocks




func lanes() -> Array:
	return _lanes




func register(game: Node) -> void :
	if game == null or game.arena == null:
		return
	var arena: Arena = game.arena
	var lay: = layout()
	var b: = f.global_transform.basis


	if arena.water != null:
		var fp: Array = lay.get("footprint", [-15.0, -22.0, 30.0, 31.0])
		var mid: = to_world(Vector3(float(fp[0]) + float(fp[2]) * 0.5, 0.0, float(fp[1]) + float(fp[3]) * 0.5))
		arena.water.note_span(Vector2(mid.x, mid.z), Vector2(b.x.x, b.x.z), float(fp[2]) * 0.5, float(fp[3]) * 0.5, true)
	_blocks.clear()
	for s: Dictionary in lay.get("solids", []):
		var pos: = _v3(s.pos)
		var size: = _v3(s.size)
		var c: = to_world(pos)
		if bool(s.get("nav", true)):
			_blocks.append({"at": Vector3(c.x, 0.0, c.z), "basis": b, "size": size})

		var body: = arena.add_collider(c + Vector3(0.0, size.y * 0.5, 0.0), size, b)
		bodies.append(body)


		var ex: Vector3 = (b * Vector3(size.x, 0.0, 0.0)).abs()
		var ez: Vector3 = (b * Vector3(0.0, 0.0, size.z)).abs()
		var id: = arena.add_box(Vector3(c.x, 0.0, c.z), Vector3(ex.x + ez.x, size.y, ex.z + ez.z), 
			null, {"phantom": true, "walk": false})
		if id >= 0:
			box_ids.append(id)
			var box: Dictionary = arena.boxes[id]
			box.facility = true
			box.hp = 1.0


	for d: Dictionary in lay.get("decks", []):
		var r: Array = d.rect
		var top: = float(d.top)
		var depth: = float(d.get("depth", 0.4))
		var c: = to_world(Vector3(float(r[0]) + float(r[2]) * 0.5, top - depth * 0.5, 
			float(r[1]) + float(r[3]) * 0.5))
		bodies.append(arena.add_collider(c, Vector3(float(r[2]), depth, float(r[3])), b))
	_lanes.clear()
	for rp: Dictionary in lay.get("ramps", []):
		var a: = to_world(_v3(rp.a))
		var z: = to_world(_v3(rp.b))
		var w: = float(rp.get("w", 1.1))
		var mid: = (a + z) * 0.5
		var along: = (z - a)
		var rb: = Basis.looking_at(along.normalized(), Vector3.UP)
		bodies.append(arena.add_collider(mid - rb.y * 0.05, Vector3(w, 0.1, along.length()), rb))
		_lanes.append({"a": Vector3(a.x, 0.0, a.z), "b": Vector3(z.x, 0.0, z.z), "hw": w * 0.5})
	for d: Dictionary in lay.get("decks", []):
		if String(d.get("name", "")) == "pontoon":
			var r: Array = d.rect
			var a: = to_world(Vector3(float(r[0]) + 0.6, 0.0, float(r[1]) + float(r[3]) * 0.5))
			var z: = to_world(Vector3(float(r[0]) + float(r[2]) - 0.6, 0.0, float(r[1]) + float(r[3]) * 0.5))
			_lanes.append({"a": a, "b": z, "hw": float(r[3]) * 0.5 - 0.3})
	slots = cover_slots(game)
	if game.get("cover") != null and not slots.is_empty():
		game.cover.add_static(slots)
	_riprap = _lay_riprap(game)
	_clear_planting(game)



func release(game: Node) -> void :
	for body in bodies:
		if is_instance_valid(body):
			body.queue_free()
	bodies.clear()
	if game != null and game.get("cover") != null and not slots.is_empty():
		var held: = {}
		for cp in slots:
			held[cp] = true
		game.cover.remove_static(slots)
		for s in game.soldiers:
			if s.brain != null and is_instance_valid(s.brain) and s.brain.cp != null\
			and held.has(s.brain.cp):
				s.brain.cp = null
	slots.clear()
	_blocks.clear()
	_lanes.clear()






func cover_slots(game: Node) -> Array:
	var out: Array = []
	var lay: = layout()
	var b: = f.global_transform.basis
	var water: WaterNet = game.arena.water if game.arena != null else null
	var solids: Array = lay.get("solids", [])
	for s: Dictionary in solids:
		if not bool(s.get("cover", true)):
			continue
		var pos: = _v3(s.pos)
		var size: = _v3(s.size)
		var high: bool = String(s.get("kind", "high")) == "high"
		var top: = pos.y + size.y
		var faces: = [
			[Vector3(1, 0, 0), Vector3(0, 0, 1), size.x * 0.5, size.z * 0.5], 
			[Vector3(-1, 0, 0), Vector3(0, 0, 1), size.x * 0.5, size.z * 0.5], 
			[Vector3(0, 0, 1), Vector3(1, 0, 0), size.z * 0.5, size.x * 0.5], 
			[Vector3(0, 0, -1), Vector3(1, 0, 0), size.z * 0.5, size.x * 0.5]]
		for fc: Array in faces:
			var n: Vector3 = fc[0]
			var t: Vector3 = fc[1]
			var depth: float = fc[2]
			var hw: float = fc[3]
			var base: = Vector3(pos.x, 0.0, pos.z) + n * (depth + CoverSystem.STANDOFF)
			var at: Array = []
			if high:
				var lat: = hw - CoverSystem.END_INSET
				if lat >= 0.25:
					at = [[base + t * lat, t], [base - t * lat, - t]]
				else:
					at = [[base, t]]
			else:
				var span: = hw * 2.0 - 0.7
				var count: = maxi(1, int(floor(span / CoverSystem.LOW_SPACING)) + 1)
				var usable: = hw - 0.35
				for i in count:
					var u: = 0.0 if count == 1 else lerpf( - usable, usable, float(i) / float(count - 1))
					at.append([base + t * u, Vector3.ZERO])
			for pair: Array in at:
				var lp: Vector3 = pair[0]
				var wp: = to_world(lp)
				wp.y = 0.0
				if not _stand(game, water, wp, solids):
					continue
				var lean: Vector3 = b * (pair[1] as Vector3)
				if high and not _stand(game, water, wp + lean * CoverPoint.STEP_OUT, solids):
					continue
				var cp: = CoverPoint.new()
				cp.position = wp
				cp.normal = b * n
				cp.kind = CoverPoint.Kind.HIGH if high else CoverPoint.Kind.LOW
				cp.lean_axis = lean
				cp.half_width = hw
				var face_top: = to_world(Vector3(lp.x, top, lp.z) - n * CoverSystem.STANDOFF)
				cp.set_mass_slab(face_top, depth * 2.0)
				if not high:
					cp.brace_at = face_top
					cp.mount_at = face_top
				out.append(cp)
	return out




func _stand(game: Node, water: WaterNet, p: Vector3, solids: Array) -> bool:
	if water != null and water.edge_at(Vector2(p.x, p.z)) < 0.4:
		return false
	var inv: = f.global_transform.affine_inverse()
	var l: Vector3 = inv * p
	var r: = TacticalMap.SOLDIER_RADIUS
	for s: Dictionary in solids:
		var c: = _v3(s.pos)
		var z: = _v3(s.size)
		if absf(l.x - c.x) < z.x * 0.5 + r and absf(l.z - c.z) < z.z * 0.5 + r:
			return false
	var cover = game.get("cover")
	if cover != null and cover.has_method("_blocked") and bool(cover._blocked(p)):
		return false
	return true





func _lay_riprap(game: Node) -> Node3D:
	var water: WaterNet = game.arena.water if game.arena != null else null
	if water == null:
		return null
	var meshes: Array = water._rock_meshes("boulder")
	if meshes.is_empty():
		return null
	var holder: = Node3D.new()
	holder.name = "Riprap"
	holder.top_level = true
	f.add_child(holder)
	holder.global_transform = Transform3D.IDENTITY
	var per: Array = []
	for m in meshes:
		per.append([])
	var tall: Array = []
	for m in meshes:
		tall.append(maxf(((m as Mesh).get_aabb() as AABB).size.y, 0.05) if m is Mesh else 0.5)
	for rr: Array in layout().get("riprap", []):
		var x: = float(rr[0])
		var z0: = float(rr[1])
		var z1: = float(rr[2])
		var side: = float(rr[3])
		var z: = z0
		while z < z1:
			for k in 3:
				var lx: = x + side * (0.35 + float(k) * 1.0 + _rng.randf_range(-0.3, 0.3))
				var wp: = to_world(Vector3(lx, 0.0, z + _rng.randf_range(-0.35, 0.35)))
				var p2: = Vector2(wp.x, wp.z)
				var e: = water.edge_at(p2)
				if e < -1.2 or e > WaterNet.BANK_RUN + 0.6:
					continue
				var gy: = water.ground_y(p2)
				var i: = _rng.randi_range(0, meshes.size() - 1)
				var s: = _rng.randf_range(0.55, 1.15) * (1.0 - 0.18 * float(k))
				var bas: = Basis(Vector3.UP, _rng.randf_range(0.0, TAU))\
				* Basis(Vector3.RIGHT, _rng.randf_range(-0.25, 0.25))
				bas = bas.scaled(Vector3(s, s * _rng.randf_range(0.7, 1.1), s))
				var sink: float = float(tall[i]) * s * 0.35
				(per[i] as Array).append(Transform3D(bas, Vector3(wp.x, gy - sink, wp.z)))
			z += 0.8
	var mat: Material = water.rock_material()
	for i in meshes.size():
		var xf: Array = per[i]
		if xf.is_empty() or not (meshes[i] is Mesh):
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = meshes[i]
		mm.instance_count = xf.size()
		var box: = AABB()
		for j in xf.size():
			mm.set_instance_transform(j, xf[j])
			var g: AABB = (xf[j] as Transform3D) * (meshes[i] as Mesh).get_aabb()
			box = g if j == 0 else box.merge(g)
		var mi: = MultiMeshInstance3D.new()
		mi.name = "Stones%d" % i
		mi.multimesh = mm
		mi.custom_aabb = box
		if mat != null:
			mi.material_override = mat
		holder.add_child(mi)
	return holder






func _clear_planting(game: Node) -> void :
	var arena: Arena = game.arena if game != null else null
	if arena == null:
		return
	var inv: = f.global_transform.affine_inverse()
	var rects: Array = layout().get("clear", [])
	if rects.is_empty():
		return
	var inside: = func(p: Vector3) -> bool:
		var l: Vector3 = inv * p
		for r: Array in rects:
			if l.x > float(r[0]) and l.x < float(r[0]) + float(r[2])\
			and l.z > float(r[1]) and l.z < float(r[1]) + float(r[3]):
				return true
		return false
	var keep: = func(p: Vector3) -> bool:
		return not inside.call(p)
	var area: = Rect2()
	var first: = true
	for r: Array in rects:
		for c in [Vector2(float(r[0]), float(r[1])), Vector2(float(r[0]) + float(r[2]), float(r[1])), 
				Vector2(float(r[0]), float(r[1]) + float(r[3])), 
				Vector2(float(r[0]) + float(r[2]), float(r[1]) + float(r[3]))]:
			var w: = to_world(Vector3(c.x, 0.0, c.y))
			if first:
				area = Rect2(Vector2(w.x, w.z), Vector2.ZERO)
				first = false
			else:
				area = area.expand(Vector2(w.x, w.z))
	area = area.grow(1.0)
	if arena.growth != null and arena.growth.has_method("_cull_area"):
		arena.growth._cull_area(area, keep, false)
	if arena.skin != null and arena.skin.has_method("_mask_within"):
		arena.skin._mask_within(area, keep, false)
		if arena.skin.has_method("cull_shrubs_flush"):
			arena.skin.cull_shrubs_flush()



	if DisplayServer.get_name() == "headless" or arena.water == null:
		return
	var box: = AABB(Vector3(area.position.x, -8.0, area.position.y), 
		Vector3(area.size.x, 30.0, area.size.y))
	for mi in arena.water.find_children("*", "MultiMeshInstance3D", true, false):
		var mmi: = mi as MultiMeshInstance3D
		if mmi == null or mmi.multimesh == null:
			continue
		var gb: AABB = mmi.global_transform * mmi.get_aabb()
		if not gb.intersects(box):
			continue
		var mm: = mmi.multimesh
		var gone: = Transform3D(Basis().scaled(Vector3.ZERO), Vector3(0.0, -50.0, 0.0))
		for j in mm.instance_count:
			var t: = mm.get_instance_transform(j)
			var wpos: = mmi.global_transform * t.origin
			if inside.call(wpos):
				mm.set_instance_transform(j, gone)
