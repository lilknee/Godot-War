class_name Ambulance
extends Node
























static var on: bool = not UserArgs.args.has("--noambulance")

const GEN_STRATEGY: = preload("res://scripts/logistics/general_strategy.gd")

const SEATS: = 4
const PRICE: = 210

const CREW_MEN: = 2
const REACH: = 170.0
const POINT_R: = 45.0
const ENEMY_NEAR: = 24.0
const LOAD_R: = 7.5
const LOAD_T: = 2.4
const HOME_R: = 14.0
const SCAN: = 0.5

const GIVE_UP: = 45.0

enum State{WAIT, GOING, LOADING, HOME}


static var all: Array = []

static var lifted: = 0
static var delivered: = 0

var v: Vehicle = null
var tent: Facility = null
var state: = State.WAIT
var target: Soldier = null

var aboard: Array = []
var _scan: = 0.0
var _t: = 0.0
var _going_t: = 0.0



static func make(hull: Vehicle, f: Facility, puppet: = false) -> Ambulance:
	if hull == null or not is_instance_valid(hull):
		return null
	var a: = Ambulance.new()
	a.name = "Ambulance"
	a.v = hull
	a.tent = f
	hull.set_meta(&"ambulance", true)
	hull.add_child(a)
	a.set_physics_process( not puppet)
	dress(hull)
	all.append(a)
	if f != null and is_instance_valid(f):
		f.set_meta(&"ambulance", hull)
	return a


static func is_ambulance(hull) -> bool:
	return hull != null and is_instance_valid(hull) and bool(hull.get_meta(&"ambulance", false))



static func of_tent(f: Facility) -> Vehicle:
	if f == null or not is_instance_valid(f) or not f.has_meta(&"ambulance"):
		return null
	var h = f.get_meta(&"ambulance")
	return h if h != null and is_instance_valid(h) and not h.dead else null


func _exit_tree() -> void :
	all.erase(self)
	if target != null and is_instance_valid(target) and target.evac_claim == self:
		target.evac_claim = null



func post() -> Vector3:
	if tent != null and is_instance_valid(tent):
		if tent.rally != Vector3.INF:
			return tent.rally
		return tent.global_position
	return v.global_position



func _physics_process(delta: float) -> void :
	if v == null or not is_instance_valid(v) or v.dead or Net.puppet():
		return
	var g = v.game
	var tp: int = g._prof_begin() if g != null else 0
	_tick(delta)
	if g != null:
		g._prof_end(&"ambulance", tp)


func _tick(delta: float) -> void :
	if tent == null or not is_instance_valid(tent) or tent.hp <= 0.0:
		return
	match state:
		State.LOADING:
			_t -= delta
			if target == null or not _ok(target):
				target = null
				state = State.WAIT
			elif _t <= 0.0:
				_lift(target)
				target = null
				var next: = _pick(v.global_position, 30.0) if aboard.size() < SEATS else null
				if next != null:
					_go_to(next)
				else:
					state = State.HOME
					v.order_to(_home_point())
			return
		State.HOME:
			if v.global_position.distance_to(tent.global_position) <= HOME_R + 6.0 and absf(v._speed) < 0.5:
				_deliver()
				state = State.WAIT
			elif v.dest == Vector3.INF:
				v.order_to(_home_point())
			return
		State.GOING:
			_going_t += delta
			if target == null or not _ok(target) or _going_t > GIVE_UP:
				if target != null and is_instance_valid(target) and target.evac_claim == self:
					target.evac_claim = null
				target = null
				state = State.WAIT if aboard.is_empty() else State.HOME
				if state == State.HOME:
					v.order_to(_home_point())
				return
			var d: = v.global_position.distance_to(target.global_position)
			if d <= LOAD_R and absf(v._speed) < 0.6:
				v.stop()
				state = State.LOADING
				_t = LOAD_T
			elif v.dest == Vector3.INF and d > LOAD_R:
				v.order_to(target.global_position)
			return

	_scan -= delta
	if _scan > 0.0:
		return
	_scan = SCAN
	var s: = _pick(post(), REACH)
	if s != null:
		_go_to(s)
	elif v.global_position.distance_to(post()) > 18.0 and v.dest == Vector3.INF:
		v.order_to(post())


func _go_to(s: Soldier) -> void :
	target = s
	s.evac_claim = self
	state = State.GOING
	_going_t = 0.0
	v.order_to(s.global_position)



func _ok(s: Soldier) -> bool:
	if s == null or not is_instance_valid(s) or s.dead or not s.downed or s.retired:
		return false
	if s.surrendered or s.carrier != null or s.being_dragged or s.on_stretcher != null or s.evac_job != null:
		return false
	return s.evac_claim == null or s.evac_claim == self




func _pick(from: Vector3, r: float) -> Soldier:
	var best: Soldier = null
	var best_d: = INF
	var p: = post()
	var home: Vector3 = tent.global_position
	var care_cmd = _care_cmd()
	var care_r: float = GEN_STRATEGY.medic_care(care_cmd, v.team) if care_cmd != null else 0.0
	for s in v.game.soldiers:
		if not is_instance_valid(s) or s.team != v.team or not _ok(s):
			continue
		var at: Vector3 = s.global_position
		if at.distance_to(home) > REACH or at.distance_to(from) > r:
			continue
		if _enemy_near(at):
			continue
		if care_r > 0.0 and GEN_STRATEGY.known_near(care_cmd, v.team, at, care_r):
			continue
		var d: = at.distance_to(from) - (POINT_R * 2.0 if at.distance_to(p) <= POINT_R else 0.0)
		if d < best_d:
			best_d = d
			best = s
	return best


func _enemy_near(at: Vector3) -> bool:
	for o in v.game.soldiers:
		if is_instance_valid(o) and not o.dead and not o.downed and o.team != v.team and o.team >= 0\
		and o.global_position.distance_squared_to(at) < ENEMY_NEAR * ENEMY_NEAR:
			return true
	return false



func _lift(s: Soldier) -> void :
	if s == null or not is_instance_valid(s):
		return
	aboard.append(int(s.cls.kind) if s.cls != null else SoldierClass.Kind.RIFLEMAN)
	s.evac_claim = null
	v.game.unhook_soldier(s)
	s.vanish()
	lifted += 1
	if PlayLog.on:
		PlayLog.note("MEDEVAC", "%s ambulance lifted a casualty in (%d aboard)" % [PlayLog.side(v.team), aboard.size()])


func _deliver() -> void :
	var mt = tent.get("medic_tent")
	for k in aboard:
		if mt != null and mt.has_method(&"admit_kind"):
			mt.admit_kind(int(k))
		delivered += 1
	if PlayLog.on and not aboard.is_empty():
		PlayLog.note("MEDEVAC", "%s ambulance brought %d to its tent" % [PlayLog.side(v.team), aboard.size()])
	aboard.clear()


func _home_point() -> Vector3:
	var to: = v.global_position - tent.global_position
	to.y = 0.0
	return tent.global_position + (to.normalized() if to.length() > 1.0 else Vector3.RIGHT) * HOME_R

















static var paint_on: bool = not UserArgs.args.has("--oldambulanceplate")
const SHEET: = {Vehicle.Kind.APC: "res://Assets/Vehicles/Ambulance/cross_m113u.res", 
	Vehicle.Kind.MTLB: "res://Assets/Vehicles/Ambulance/cross_mtlb.res"}
const PAINT: = "res://Assets/Vehicles/Ambulance/cross_paint.res"



const COAT_SHARE: = 0.6
const FILM_SHARE: = 0.65







const PANEL: = {Vehicle.Kind.APC: [Vector3(-0.92, 1.864, 1.39), true, 0.0134, 0.89], 
	Vehicle.Kind.MTLB: [Vector3(0.0, 1.656, 2.45), false, 0.0, 1.0]}



static func plate_of(hull) -> Node3D:
	if hull == null or not is_instance_valid(hull) or not hull.has_meta(&"ambulance_plate"):
		return null
	var p = hull.get_meta(&"ambulance_plate")
	return p as Node3D if p != null and is_instance_valid(p) else null


static func dress(hull: Vehicle) -> void :
	if hull == null or plate_of(hull) != null:
		return
	if paint_on and _paint(hull):
		return
	_slab_cross(hull)



static func _paint(hull: Vehicle) -> bool:
	if not SHEET.has(hull.kind) or not ResourceLoader.exists(SHEET[hull.kind]) or not ResourceLoader.exists(PAINT):
		return false

	var on: = hull.find_child("Hull", true, false) as MeshInstance3D
	var mesh: = load(SHEET[hull.kind]) as Mesh
	var tex: = load(PAINT) as Texture2D
	if on == null or mesh == null or tex == null:
		return false
	var mi: = MeshInstance3D.new()
	mi.name = "AmbulancePlate"
	mi.mesh = mesh
	mi.material_override = VehicleSkin.painted_material(tex, hull.kind, COAT_SHARE, FILM_SHARE)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	on.get_parent().add_child(mi)
	mi.transform = on.transform
	VehicleSkin.wear(hull, mi, on)
	hull.set_meta(&"ambulance_plate", mi)
	if PANEL.has(hull.kind):
		_move_panel(hull, PANEL[hull.kind])
	return true




static func _move_panel(hull: Vehicle, row: Array) -> void :
	for p in hull._mark_plates:
		var mi: = p as MeshInstance3D
		if mi == null or not is_instance_valid(mi) or not (mi.mesh is BoxMesh):
			continue
		var size: Vector3 = (mi.mesh as BoxMesh).size
		if size.y < size.x and size.y < size.z:

			var k: float = mi.scale.y if not is_zero_approx(mi.scale.y) else 1.0
			mi.position = (row[0] as Vector3) * k

			mi.rotation = Vector3(0.0, PI * 0.5 if row[1] else 0.0, float(row[2]))
			mi.scale = Vector3(k * float(row[3]), k, k)
			return





const SEAT_MOST: = 0.07


static func seat(hull: Vehicle, n: = 14) -> Array:
	var plate: = plate_of(hull)
	if plate == null:
		return []
	var own: Array = plate.find_children("*", "MeshInstance3D", true, false)
	if plate is MeshInstance3D:
		own.append(plate)
	var inv: = hull.global_transform.affine_inverse()
	var cross_pts: = PackedVector3Array()
	var hull_pts: = PackedVector3Array()
	for c in hull.find_children("*", "MeshInstance3D", true, false):
		var mi: = c as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree() or hull._mark_plates.has(mi):
			continue
		var xf: Transform3D = inv * mi.global_transform
		if own.has(mi):
			for f in mi.mesh.get_faces():
				cross_pts.append(xf * f)
		else:
			for f in mi.mesh.get_faces():
				hull_pts.append(xf * f)
	if cross_pts.is_empty() or hull_pts.is_empty():
		return []
	var a: = cross_pts[0]
	var b: = cross_pts[0]
	for p in cross_pts:
		a = a.min(p)
		b = b.max(p)
	var tc: = TriangleMesh.new()
	tc.create_from_faces(cross_pts)
	var th: = TriangleMesh.new()
	th.create_from_faces(hull_pts)
	var lo: = INF
	var hi: = - INF
	var seated: = 0
	var rays: = 0
	for i in n:
		for j in n:
			var x: = lerpf(a.x, b.x, 0.03 + 0.94 * float(i) / float(n - 1))
			var z: = lerpf(a.z, b.z, 0.03 + 0.94 * float(j) / float(n - 1))
			var rc: Dictionary = tc.intersect_ray(Vector3(x, 9.0, z), Vector3.DOWN)
			var rh: Dictionary = th.intersect_ray(Vector3(x, 9.0, z), Vector3.DOWN)
			if rc.is_empty() or rh.is_empty():
				continue
			var d: float = (rc["position"] as Vector3).y - (rh["position"] as Vector3).y
			lo = minf(lo, d)
			hi = maxf(hi, d)
			rays += 1
			if d > 0.0 and d <= SEAT_MOST:
				seated += 1
	if rays == 0:
		return []
	return [lo, hi, float(seated) / float(rays), rays]





static func _slab_cross(hull: Vehicle) -> void :
	var top: = 2.2
	var at_z: = 0.0
	var side: = 1.7
	if paint_on:
		top = float(Vehicle.MARK_DECK_Y[hull.kind]) * float(Vehicle.MODEL_SCALE[hull.kind])
		side = 0.9
		at_z = float(Vehicle.MARK_DECK_Z[hull.kind]) * float(Vehicle.MODEL_SCALE[hull.kind])
		at_z -= signf(at_z) * (Vehicle.MARK_DECK_SIZE.y * 0.5 + side * 0.5 + 0.06)
	else:
		var ab: = AABB()
		var first: = true
		var inv: = hull.global_transform.affine_inverse()
		for c in hull.find_children("*", "MeshInstance3D", true, false):
			var mi: = c as MeshInstance3D
			if mi.mesh == null:
				continue
			var b: AABB = (inv * mi.global_transform) * mi.get_aabb()
			ab = b if first else ab.merge(b)
			first = false
		if not first:
			top = ab.end.y
	var root: = Node3D.new()
	root.name = "AmbulancePlate"
	hull.add_child(root)
	root.position = Vector3(0.0, top + 0.012, at_z)
	var white: = StandardMaterial3D.new()
	white.albedo_color = Color(0.86, 0.87, 0.84)
	white.roughness = 0.85
	var green: = StandardMaterial3D.new()
	green.albedo_color = Color(0.12, 0.52, 0.22)
	green.roughness = 0.8
	var k: = side / 1.7
	_slab(root, Vector3(1.7, 0.02, 1.7) * Vector3(k, 1.0, k), Vector3.ZERO, white)
	_slab(root, Vector3(1.25, 0.02, 0.38) * Vector3(k, 1.0, k), Vector3(0.0, 0.016, 0.0), green)
	_slab(root, Vector3(0.38, 0.02, 1.25) * Vector3(k, 1.0, k), Vector3(0.0, 0.017, 0.0), green)
	hull.set_meta(&"ambulance_plate", root)


static func _slab(parent: Node3D, size: Vector3, at: Vector3, mat: Material) -> void :
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = at
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)





static func alive_of(team: int) -> int:
	var n: = 0
	for a in all:
		if a != null and is_instance_valid(a) and a.v != null and is_instance_valid(a.v) and not a.v.dead and a.v.team == team:
			n += 1
	return n



func _care_cmd():
	if not GEN_STRATEGY.on or v == null or v.game == null or v.team < 0:
		return null
	var c = v.game.get("rts_commander")
	return c if c != null and is_instance_valid(c) and c.runs(v.team) else null



static func ai_answer(cmd, team: int, floor_supply: float) -> bool:
	if not on or cmd == null or cmd.game == null:
		return false

	if not GEN_STRATEGY.medic_ok(cmd, team, "ambulance", alive_of(team)):
		return false
	var g = cmd.game
	var sn = g.get("supply")
	if sn == null or sn.balance(team) < float(PRICE) + floor_supply + 150.0:
		return false
	for f in sn.facilities:
		if not is_instance_valid(f) or f.team != team or f.kind != Facility.Kind.MEDIC_TENT or not f.built or f.hp <= 0.0:
			continue
		if of_tent(f) != null:
			continue
		var made_hull: Vehicle = train(g, team, -1, f)
		if made_hull != null:
			GEN_STRATEGY.medic_bought(cmd, team, "ambulance")
		return made_hull != null
	return false



static func train(g, team: int, force: int, f: Facility) -> Vehicle:
	if not on or g == null or f == null or not is_instance_valid(f) or of_tent(f) != null:
		return null
	var sn = g.get("supply")
	if sn == null or sn.balance(team) < float(PRICE) or not sn.has_men(team, CREW_MEN, force):
		return null
	var kind: = Faction.utility_kind(Game.faction_of(team))
	var out: = f.global_position + Vector3(9.0, 0.0, 6.0)
	var hull: Vehicle = g.spawn_rts_vehicle(team, out, kind)
	if hull == null:
		return null
	sn.spend(team, float(PRICE), force)
	sn.spend_men(team, CREW_MEN, force)
	if force >= 0:
		hull.force = force

	if hull.bay != null:
		hull.bay.release_everyone()
	make(hull, f)
	if f.rally != Vector3.INF:
		hull.order_to(f.rally)
	if PlayLog.on:
		PlayLog.note("BUY", "AMBULANCE at the medic tent  %d supply" % PRICE)
	return hull
