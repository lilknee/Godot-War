class_name MgNest
extends Node3D


































































const LOOK: = 0.55
const TARGET_HOLD: = 2.2








const NEST_SPREAD: = 0.72










const ARC: = deg_to_rad(58.0)
const TRAVERSE: = deg_to_rad(75.0)



const STAND_BACK: = 0.62
const STATION_SLACK: = 0.32

const GRIP_SLACK: = 0.06
const STATION_REACH: = 5.5


const MOUNT_CALL: = 46.0

const MOUNT_ARRIVE: = 1.35






const CRATE_AT_GUN: = 3.2


const CRATE_SIDE: = 0.9


const AMMO_LOOK: = 1.5
const AMMO_RETRY: = 6.0


const RUN_GIVE_UP: = 150.0



const RUN_ASTRAY: = 3.0








const NEST_MAGS: = 3
static var defend_stays: = UserArgs.args.has("--nestdefendstays")



var belt: = 0
var belts: = 0

var _was_ammo: = 0
var _was_mags: = 0

var _draw_from: AmmoCrate = null
var _draw_t: = 0.0
var _ammo_t: = 0.0




var runner: Soldier = null
var _runner_brain: SoldierBrain = null
var _run_t: = 0.0
var _astray_t: = 0.0


var inbound: = 0











const BORE_H: = 1.06











const MG_MODEL: = "res://Assets/defences/lowpoly/m2_browning.scn"


const GUN_MOUNT: = preload("res://scripts/units/gun_mount.gd")

const HEAVY_GUN: = preload("res://scripts/fx/heavy_gun_look.gd")

const MG_LOADER: = preload("res://scripts/units/mg_loader.gd")



















const MG_SCALE: = 1.45











const COVER: = Vector3(1.62, 1.18, 1.1)



















const PARAPET_COURSES: = 4
const PARAPET_R: = 1.3
const BAG_H: = 0.19





















static var lip_on: = not UserArgs.args.has("--nonestlip")
static var split_on: = not UserArgs.args.has("--oldnestmodel")
static var gun_fire_on: = not UserArgs.args.has("--oldnestfire")



static var lip_scale: = _flag_f("--nestlipscale=", 1.15)

static func _flag_f(flag: String, plain: float) -> float:
	for a in UserArgs.args:
		if a.begins_with(flag):
			return float(a.substr(flag.length()))
	return plain




var game: Node = null
var team: = 0




var neutral: = false


var home_yaw: = 0.0

var gunner: Soldier = null
var brain: SoldierBrain = null



var walker: Soldier = null

var loader = null
var _walk_brain: SoldierBrain = null
var _walk_t: = 0.0

var _yaw: Node3D = null
var _barrel: Node3D = null
var _muzzle: Marker3D = null
var _cls: SoldierClass = null
var _was_cls: SoldierClass = null

var boxes: Array = []

var _arena = null

var _aim_t: = 0.0
var _hold: = 0.0
var _target: Soldier = null
var _yaw_now: = 0.0
var _recoil: = 0.0


var _burst_n: = 0
var _burst_rest: = 0.0

var bursts: = 0





var left_empty: = false


var fired: = 0





var lip: = false
var lip_out: = Vector3.ZERO
var lip_at: = Vector3.INF
var lip_floor: = Vector3.INF



var _grip_l: Marker3D = null
var _grip_r: Marker3D = null
var _charge: Marker3D = null
var _grip_back: = 0.0
var _scale: = 1.0

var _split: = false

var _elev: = 0.0
const ELEV_MAX: = deg_to_rad(12.0)
const ELEV_RATE: = deg_to_rad(30.0)


var _slots: Array = []
var _slot_t: = 0.0






func _make_loader() -> void :
	if loader == null and MG_LOADER.enabled:
		loader = MG_LOADER.new(self)


func setup(g: Node, owner_team: int, at: Vector3, facing: Vector3, 
		out: = Vector3.ZERO) -> void :
	game = g
	team = owner_team
	if Net.role != Net.Role.OFF or ReplayRec.solo:
		NetWorks.born(g, self)
	global_position = Vector3(at.x, 0.0, at.z)
	var f: = Vector3(facing.x, 0.0, facing.z)
	if f.length_squared() < 0.001:
		f = Vector3.FORWARD
	f = f.normalized()
	if lip_on and Vector2(out.x, out.z).length_squared() > 0.5:
		_seat_on_lip(Vector3(out.x, 0.0, out.z).normalized())
	home_yaw = atan2(f.x, f.z)
	_yaw_now = home_yaw












	rotation.y = home_yaw





	_cls = Vehicle.mg_class(true)

	HEAVY_GUN.arm(_cls)
	belt = _cls.mag_size
	belts = _spare_cap()
	_build()
	_register()










static var _no_nav: = -1


static func on_grid() -> bool:
	if _no_nav < 0:
		_no_nav = 1 if UserArgs.args.has("--nonestnav") else 0
	return _no_nav == 0








const PARAPET_SPANS: = 7
const PARAPET_END: = 1.48
const PARAPET_MID: = 1.355
const PARAPET_THICK: = 0.47
const PARAPET_TOP: = 0.71



















const MOUNT_FWD: = 0.4
const MOUNT_HALF: = 0.41
const MOUNT_H: = 0.85



const MOUNT_BACK: = 0.25



const BODY_R: = 0.38
const EVICT: = BODY_R + 0.1
















func _register() -> void :
	if game == null or game.get("arena") == null:
		return
	_arena = game.arena
	var mat: = StructureMat.mat("sandbag")
	if not on_grid():
		var id: int = game.arena.add_box(global_position, COVER, mat, {
			"dress": false, 
			"walk": false, 
			"slots": true, 
			"sight": false, 
			"frail": true, 
			"rammable": true, 
		})
		if id >= 0:
			boxes.append(id)
		return
	var patch: = Rect2()
	for v: Array in volumes():
		var at: Vector3 = v[0]
		var size: Vector3 = v[1]
		var id: int = game.arena.add_box(at, size, mat, {
			"dress": false, 
			"walk": true, 






			"slots": false, 
			"sight": false, 
			"fixed": false, 
			"frail": true, 
			"rammable": true, 
		})
		if id < 0:
			continue
		boxes.append(id)
		var r: = Rect2(at.x - size.x * 0.5, at.z - size.z * 0.5, size.x, size.z)
		patch = r if patch.size.x <= 0.0 else patch.merge(r)
	if boxes.is_empty():
		return
	_evict()
	_announce(patch, _touched_ids())





func volumes() -> Array:
	if lip:
		return _lip_volumes()
	var out: Array = []
	var at: = Vector3(global_position.x, 0.0, global_position.z)
	var f: = Vector3(sin(home_yaw), 0.0, cos(home_yaw))
	var step: = PARAPET_END * 2.0 / float(PARAPET_SPANS)
	for i in PARAPET_SPANS:
		var a0: = home_yaw - PARAPET_END + step * float(i)
		var a1: = a0 + step
		var p0: = at + Vector3(sin(a0), 0.0, cos(a0)) * PARAPET_MID
		var p1: = at + Vector3(sin(a1), 0.0, cos(a1)) * PARAPET_MID
		var d: = p1 - p0
		var length: = d.length()
		var yaw: = atan2(d.x, d.z)
		out.append([(p0 + p1) * 0.5, Vector3(
			absf(sin(yaw)) * length + absf(cos(yaw)) * PARAPET_THICK, 
			PARAPET_TOP, 
			absf(cos(yaw)) * length + absf(sin(yaw)) * PARAPET_THICK)])
	out.append([at + f * MOUNT_FWD, 
		Vector3(MOUNT_HALF * 2.0, MOUNT_H, MOUNT_HALF * 2.0)])



	if GUN_MOUNT.mount_on and _grip_back > 0.0:
		out.append([at - f * MOUNT_BACK, Vector3(MOUNT_BACK * 2.0, MOUNT_H, MOUNT_BACK * 2.0)])
	var net = game.get("trench") if game != null else null
	if net == null:
		return out
	var kept: Array = []
	for v: Array in out:
		if not _over_hole(net, v[0], v[1]):
			kept.append(v)
	return kept






func _lip_volumes() -> Array:
	var out_v: Array = []
	var ax: = _lip_axes()
	var along: Vector3 = ax[0]
	var out: Vector3 = ax[1]
	var at: = Vector3(global_position.x, 0.0, global_position.z)
	var d: = _lip_d()
	var z0: = - d + CHEEK_Z0
	for side: float in [-1.0, 1.0]:
		var xm: = (CHEEK_IN + CHEEK_OUT) * 0.5 * side
		for i in 3:
			var za: = lerpf(z0, CHEEK_Z1, float(i) / 3.0)
			var zb: = lerpf(z0, CHEEK_Z1, float(i + 1) / 3.0)
			var hh: = 0.36 if lip_bags_old else (CHEEK_HIGH_H if i == 0 else CHEEK_LOW_H)
			out_v.append([at + along * xm + out * ((za + zb) * 0.5), 
				_rot_size(along, out, CHEEK_OUT - CHEEK_IN, zb - za, hh)])
	for i in 3:
		var xa: = lerpf( - FRONT_HALF, FRONT_HALF, float(i) / 3.0)
		var xb: = lerpf( - FRONT_HALF, FRONT_HALF, float(i + 1) / 3.0)
		out_v.append([at + along * ((xa + xb) * 0.5) + out * ((FRONT_Z.x + FRONT_Z.y) * 0.5), 
			_rot_size(along, out, xb - xa, FRONT_Z.y - FRONT_Z.x, 0.15)])
	for ix in 2:
		for iz in 3:
			var xa2: = lerpf( - LIP_MOUNT_HALF, LIP_MOUNT_HALF, float(ix) / 2.0)
			var xb2: = lerpf( - LIP_MOUNT_HALF, LIP_MOUNT_HALF, float(ix + 1) / 2.0)
			var za2: = lerpf(z0, CHEEK_Z1, float(iz) / 3.0)
			var zb2: = lerpf(z0, CHEEK_Z1, float(iz + 1) / 3.0)
			out_v.append([at + along * ((xa2 + xb2) * 0.5) + out * ((za2 + zb2) * 0.5), 
				_rot_size(along, out, xb2 - xa2, zb2 - za2, LIP_MOUNT_H)])
	var net = game.get("trench") if game != null else null
	if net == null:
		return out_v
	var kept: Array = []
	for v: Array in out_v:
		if not _over_hole(net, v[0], v[1]):
			kept.append(v)
	return kept




static func _rot_size(along: Vector3, out: Vector3, w: float, d: float, h: float) -> Vector3:
	return Vector3(absf(along.x) * w + absf(out.x) * d, h, 
		absf(along.z) * w + absf(out.z) * d)



func _lip_d() -> float:
	if lip_at == Vector3.INF:
		return lip_pivot_d(_scale if _scale > 0.0 else -1.0)
	return Vector2(global_position.x - lip_at.x, global_position.z - lip_at.z).length()




static func _over_hole(net, c: Vector3, s: Vector3) -> bool:
	for i in 3:
		for j in 3:
			var p: = Vector3(c.x + s.x * (float(i) * 0.5 - 0.5), 0.0, 
				c.z + s.z * (float(j) * 0.5 - 0.5))
			if net.contains_point(p):
				return true
			for r: Rect2 in net.carves:
				if r.has_point(Vector2(p.x, p.z)):
					return true
	return false








func _evict() -> void :
	var men = game.get("soldiers")

	if men == null or Net.puppet():
		return
	var rects: Array[Rect2] = []
	for id in boxes:
		rects.append(_rect_of(game.arena.boxes[int(id)]))
	var back: = global_position - Vector3(sin(home_yaw), 0.0, cos(home_yaw))\
	* (STAND_BACK + EVICT)
	for s in men:
		if not is_instance_valid(s) or s.dead or s.stowed():
			continue
		var p: Vector3 = s.global_position


		if p.y < -0.6 or p.y > MOUNT_H + 0.5:
			continue
		var here: = Vector2(p.x, p.z)
		var inside: = false
		var best: = here
		var best_d: = INF
		for q in rects:
			if not q.grow(BODY_R).has_point(here):
				continue
			inside = true
			for cand: Vector2 in [
					Vector2(q.position.x - EVICT, p.z), Vector2(q.end.x + EVICT, p.z), 
					Vector2(p.x, q.position.y - EVICT), Vector2(p.x, q.end.y + EVICT)]:
				var clear: = true
				for o in rects:
					if o.grow(BODY_R).has_point(cand):
						clear = false
						break
				if not clear:
					continue
				var d: = cand.distance_to(here)
				if d < best_d:
					best_d = d
					best = cand
		if not inside:
			continue
		if best_d == INF:
			best = Vector2(back.x, back.z)
		s.global_position = Vector3(best.x, p.y, best.y)
		s.halt()







func _announce(patch: Rect2, ids: PackedInt32Array) -> void :
	if game == null or not is_instance_valid(game):
		return
	if game.get("trench") == null or game.get("map") == null:
		return
	if patch.size.x > 0.0 and game.has_method("rebuild_terrain_near"):
		game.rebuild_terrain_near(patch, false)
	if not ids.is_empty() and game.has_method("_after_geometry_change"):
		game._after_geometry_change(ids, [])



func _footprint() -> Rect2:
	var out: = Rect2()
	for id in boxes:
		var b: Dictionary = game.arena.boxes[int(id)]
		if b.get("dead", false):
			continue
		var r: = _rect_of(b)
		out = r if out.size.x <= 0.0 else out.merge(r)
	return out




func _touched_ids() -> PackedInt32Array:
	var out: = PackedInt32Array()
	if boxes.is_empty():
		return out
	var arena = game.arena
	var reach: = CoverSystem.STANDOFF + CoverSystem.SOLDIER_RADIUS
	var seen: = {}
	var rects: Array[Rect2] = []
	for id in boxes:
		seen[int(id)] = true
		out.append(int(id))
		var b: Dictionary = arena.boxes[int(id)]
		if not b.get("dead", false):
			rects.append(_rect_of(b).grow(reach))
	if rects.is_empty():
		return out
	var all: Rect2 = rects[0]
	for r in rects:
		all = all.merge(r)
	var mid: = Vector3(all.get_center().x, 0.0, all.get_center().y)
	for i: int in arena._near_boxes(mid, all.size.length() * 0.5, arena.boxes.size()):
		if seen.has(i):
			continue
		seen[i] = true
		var b: Dictionary = arena.boxes[i]
		if b.get("dead", false):
			continue
		var q: = _rect_of(b)
		for r in rects:
			if r.intersects(q):
				out.append(i)
				break
	return out


static func _rect_of(b: Dictionary) -> Rect2:
	var c: Vector3 = b.center
	var s: Vector3 = b.size
	return Rect2(c.x - s.x * 0.5, c.z - s.z * 0.5, s.x, s.z)














func _deregister() -> void :
	var here: bool = game != null and is_instance_valid(game)\
	and game.get("arena") != null and _arena != null\
	and is_instance_valid(_arena) and _arena == game.arena
	if here and not boxes.is_empty():
		var list = game.get("nests")
		var tell: bool = on_grid() and list != null and list.has(self)
		var patch: = _footprint() if tell else Rect2()
		var ids: = _touched_ids() if tell else PackedInt32Array()
		for id in boxes:
			game.arena.remove_box(int(id))
		if tell:
			_announce(patch, ids)
	boxes.clear()
	_arena = null


func _exit_tree() -> void :
	_deregister()
	_let_slots_go()

	if loader != null:
		loader.release()





	if game != null and is_instance_valid(game):
		var list = game.get("nests")
		if list != null:
			list.erase(self)




func _build() -> void :
	if lip:
		_build_lip()
		return
	var steel: = StandardMaterial3D.new()
	steel.albedo_color = Color(0.105, 0.11, 0.095)
	steel.roughness = 0.62
	steel.metallic = 0.52
	var worn: = StandardMaterial3D.new()
	worn.albedo_color = Color(0.23, 0.205, 0.135)
	worn.roughness = 0.86
	worn.metallic = 0.18
	var bags: = StructureMat.mat("sandbag")
















	for i in 7:
		var a: = (float(i) / 6.0 - 0.5) * 2.5
		for c in PARAPET_COURSES:
			var r: = PARAPET_R + float(c % 2) * 0.05
			var p: = Vector3(sin(a) * r, BAG_H * (float(c) + 0.5) - 0.05, 
				cos(a) * r)
			_box_at(bags, p, Vector3(0.52, BAG_H, 0.34), a + 0.06 * float(c))



	if not _gun_model():
		_gun_boxes(steel, worn)














const CHEEK_IN: = 0.97
const CHEEK_OUT: = 1.33
const CHEEK_Z0: = 0.12
const CHEEK_Z1: = 1.0
const CHEEK_COURSES: = 2
const FRONT_Z: = Vector2(1.08, 1.32)
const FRONT_HALF: = 0.66

const LIP_MOUNT_HALF: = 0.55
const LIP_MOUNT_H: = 0.16



const CHEEK_LOW_H: = 0.15
const CHEEK_HIGH_H: = 0.28




static func cheek_high_z(d: float) -> float:
	var z0: = - d + CHEEK_Z0
	return z0 + (CHEEK_Z1 - z0) / 3.0




const LIP_BORE: = 0.19

const LIP_GRIP_OVER: = 0.02

const LIP_FOOT_IN: = 0.07
const LIP_LEG_SINK: = 0.012


const LIP_OUT_ARC: = deg_to_rad(62.0)
const LIP_YAW_MAX: = deg_to_rad(50.0)


const LIP_REACH: = 1.6
const SHIFT_SHARE: = 0.6
const SHIFT_MAX: = 0.38









const GUN_STEP: = 0.13
static var gun_step_on: = not UserArgs.args.has("--nogunstep")




func step_h() -> float:
	return GUN_STEP if lip and lip_floor != Vector3.INF and gun_step_on\
	and GUN_MOUNT.mount_on else 0.0





const GRIP_HOLD: = 0.32
const OPEN_STANCE: = 0.62





func _seat_on_lip(out: Vector3) -> void :
	var net = game.get("trench") if game != null else null
	if net == null or net.runs == null:
		return
	var runs: TrenchRuns = net.runs
	var p: = Vector2(global_position.x, global_position.z)
	var m: = Vector2(out.x, out.z)
	var t: = 0.0
	while t < 2.5 and runs.sdf(p.x - m.x * t, p.y - m.y * t) >= 0.0:
		t += 0.04
	if t >= 2.5:
		return
	var e: = p - m * t
	var fl: = e - m * TrenchRuns.FLOOR_POST
	if runs.sdf(fl.x, fl.y) > -0.3:
		return
	lip = true
	lip_out = out
	lip_at = Vector3(e.x, 0.0, e.y)
	lip_floor = Vector3(fl.x, - TrenchRuns.DEPTH, fl.y)



func _lip_axes() -> Array:
	var out: = lip_out if lip_out != Vector3.ZERO\
	else Vector3(sin(home_yaw), 0.0, cos(home_yaw))
	return [Vector3(out.z, 0.0, - out.x), out]




static func lip_pivot_d(s: = -1.0) -> float:
	var k: = s if s > 0.0 else lip_scale
	var info: = model_info()
	if bool(info.get("split", false)):
		var pin: Vector3 = info["Pintle"]
		var gz: float = ((info["GripL"] as Vector3).z + (info["GripR"] as Vector3).z) * 0.5
		return (pin.z - gz) * k - LIP_GRIP_OVER
	return 0.6 * k - LIP_GRIP_OVER







static func lip_footprint(pivot: Vector3, out: Vector3, d: float) -> PackedVector3Array:
	var along: = Vector3(out.z, 0.0, - out.x)
	var pts: = PackedVector3Array()
	for side: float in [-1.0, 1.0]:
		for z in [ - d + CHEEK_Z0 + 0.35, (CHEEK_Z1 - d + CHEEK_Z0) * 0.5 + 0.15, CHEEK_Z1]:
			for x in [CHEEK_IN, CHEEK_OUT]:
				pts.append(pivot + along * (x * side) + out * float(z))
	for x2 in [ - FRONT_HALF, 0.0, FRONT_HALF]:
		pts.append(pivot + along * float(x2) + out * FRONT_Z.y)
	return pts










const LIP_BAG: = Vector3(0.82, 0.75, 0.8)
static var lip_bags_old: = UserArgs.args.has("--oldnestbags")

var bag_spots: = PackedVector3Array()


func _build_lip() -> void :
	var ax: = _lip_axes()
	var along: Vector3 = ax[0]
	var out: Vector3 = ax[1]
	var inv: = Basis(Vector3.UP, home_yaw).inverse()

	var gp: = global_position if is_inside_tree() else position
	var d: = maxf(Vector2(gp.x - lip_at.x, gp.z - lip_at.z).length(), 0.3)\
	if lip_at != Vector3.INF else lip_pivot_d()
	var lists: Array = [[], [], []]
	var tones: Array = [[], [], []]
	var rng: = RandomNumberGenerator.new()
	rng.seed = hash(Vector2i(roundi(gp.x * 10.0), roundi(gp.z * 10.0)))

	var net = game.get("trench") if game != null and is_inside_tree() else null
	var runs: TrenchRuns = net.runs if net != null else null
	var sc: = Vector3.ONE if lip_bags_old else LIP_BAG
	var bag: = SandbagMesh.SIZE * sc


	var out_l: = inv * out
	var wall_yaw: = atan2( - out_l.z, out_l.x)
	var pitch: = bag.y * 0.86




	var z0: = - d + CHEEK_Z0
	var z_hi: = cheek_high_z(d)
	for side: float in [-1.0, 1.0]:
		for c in CHEEK_COURSES:
			var shift: = 0.0 if c % 2 == 0 else bag.x * 0.5
			var z_end: = CHEEK_Z1 if (c == 0 or lip_bags_old) else z_hi
			var xr: = (CHEEK_IN + CHEEK_OUT) * 0.5 - (0.03 if c > 0 else 0.0)
			var z: = z0 + bag.x * 0.5 - shift * 0.5
			while z < z_end + 0.05:
				var p: = along * ((xr + rng.randf_range(-0.02, 0.02)) * side) + out * z
				p.y = (0.05 + float(c) * 0.17) if lip_bags_old\
				else bag.y * 0.25 + float(c) * pitch
				var xf: = _bag_local(inv * p, wall_yaw + rng.randf_range(-0.08, 0.08), rng, sc)
				var k: = rng.randi() % 3
				var tone: = rng.randf_range(0.86, 1.12)


				z += bag.x * (0.93 if lip_bags_old else 0.84)
				if runs != null:
					var wp: = gp + p
					if runs.sdf(wp.x, wp.z) < bag.x * 0.4:
						continue
				lists[k].append(xf)
				tones[k].append(tone)


	if step_h() > 0.0:
		var fl: = lip_floor - gp
		for i in 3:
			var off: = (float(i) - 1.0) * bag.x * 0.86
			var p3: = fl + along * (off + rng.randf_range(-0.02, 0.02))\
			+ out * rng.randf_range(-0.02, 0.02)
			p3.y = fl.y + bag.y * 0.25
			var k3: = rng.randi() % 3
			var xf3: = _bag_local(inv * p3, wall_yaw + PI * 0.5 + rng.randf_range(-0.06, 0.06), 
				rng, sc)
			var tone3: = rng.randf_range(0.8, 1.02)
			if runs != null:
				var wp3: = gp + p3
				if runs.sdf(wp3.x, wp3.z) > -0.12:
					continue
			lists[k3].append(xf3)
			tones[k3].append(tone3)

	var x: = - FRONT_HALF
	while x <= FRONT_HALF + 0.01:
		var p2: = along * x + out * ((FRONT_Z.x + FRONT_Z.y) * 0.5 + rng.randf_range(-0.03, 0.03))
		p2.y = 0.04 if lip_bags_old else bag.y * 0.2
		var k2: = rng.randi() % 3
		lists[k2].append(_bag_local(inv * p2, 
			wall_yaw + PI * 0.5 + rng.randf_range(-0.08, 0.08), rng, sc))
		tones[k2].append(rng.randf_range(0.86, 1.12))
		x += bag.x * (0.9 if lip_bags_old else 0.84)


	bag_spots.clear()
	var turn: = Basis(Vector3.UP, home_yaw)
	for list: Array in lists:
		for xf: Transform3D in list:
			bag_spots.append(gp + turn * xf.origin)
	var meshes: = [SandbagMesh.get_mesh(0), SandbagMesh.get_mesh(1), SandbagMesh.get_mesh(2)]
	var field_mat: ShaderMaterial = runs.bag_material()\
	if runs != null and not lip_bags_old else null
	var mats: = [StructureMat.mat("sandbag"), StructureMat.mat("sandbag_2"), 
		StructureMat.mat("sandbag")]
	var light: = runs.bag_tone() if runs != null else 1.0
	for i in 3:
		var list: Array = lists[i]
		if list.is_empty():
			continue
		var mm: = MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D


		mm.use_colors = field_mat != null
		mm.mesh = meshes[i]
		mm.instance_count = list.size()
		for j in list.size():
			mm.set_instance_transform(j, list[j])
			if field_mat != null:
				var t: float = float(tones[i][j]) * light
				mm.set_instance_color(j, Color(TrenchNet.COL_SANDBAG.r * t, 
					TrenchNet.COL_SANDBAG.g * t, TrenchNet.COL_SANDBAG.b * t, 
					TrenchNet.KIND_BAG))


		mm.custom_aabb = AABB(Vector3(-2.2, -1.6, -2.2), Vector3(4.4, 2.7, 4.4))
		var mmi: = MultiMeshInstance3D.new()
		mmi.name = "LipBags%d" % i
		mmi.multimesh = mm
		mmi.material_override = field_mat if field_mat != null else mats[i]
		add_child(mmi)
	var steel: = StandardMaterial3D.new()
	steel.albedo_color = Color(0.105, 0.11, 0.095)
	steel.roughness = 0.62
	steel.metallic = 0.52
	var worn: = StandardMaterial3D.new()
	worn.albedo_color = Color(0.23, 0.205, 0.135)
	worn.roughness = 0.86
	if not _gun_model():
		_gun_boxes(steel, worn)


func _bag_local(at: Vector3, yaw: float, rng: RandomNumberGenerator, 
		size: = Vector3.ONE) -> Transform3D:
	var sc: = Vector3(rng.randf_range(0.96, 1.05), rng.randf_range(0.92, 1.06), 
		rng.randf_range(0.96, 1.04)) * size
	var b: = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, rng.randf_range(-0.05, 0.05))
	return Transform3D(b * Basis.from_scale(sc), at)





static var _info: = {}
static func model_info() -> Dictionary:
	if not _info.is_empty():
		return _info
	_info = {"ok": false, "split": false}
	if not ResourceLoader.exists(MG_MODEL):
		return _info
	var packed: PackedScene = load(MG_MODEL)
	if packed == null:
		return _info
	var m: = packed.instantiate()
	for k in ["Pintle", "Bore", "Muzzle", "GripL", "GripR", "Charge"]:
		var mk: = m.get_node_or_null(k) as Node3D
		if mk != null:
			_info[k] = mk.position
	_info["split"] = m.get_node_or_null("Gun") is MeshInstance3D\
	and m.get_node_or_null("TrailL") != null and _info.has("Pintle")\
	and _info.has("GripL") and _info.has("GripR") and _info.has("Charge")
	_info["ok"] = true
	m.free()
	return _info
































func _gun_model() -> bool:
	if not ResourceLoader.exists(MG_MODEL):
		return false
	var packed: PackedScene = load(MG_MODEL)
	if packed == null:
		return false
	var model: = packed.instantiate()
	if model == null:
		return false

	var yaw: = Node3D.new()
	yaw.name = "Traverse"
	add_child(yaw)
	_yaw = yaw
	var barrel: = Node3D.new()
	barrel.name = "Elevation"
	yaw.add_child(barrel)
	_barrel = barrel
	var info: = model_info()
	if split_on and bool(info.get("split", false)):
		_split_model(model, info)
		return true
	barrel.add_child(model)




	var bore: = model.get_node_or_null("Bore") as Marker3D
	var muzzle: = model.get_node_or_null("Muzzle") as Marker3D
	_scale = lip_scale if lip else MG_SCALE
	model.scale = Vector3.ONE * _scale
	var bore_h: float = (bore.position.y if bore != null else 0.32) * _scale
	var lift: float = (LIP_BORE - bore_h) if lip else maxf(BORE_H - bore_h, 0.0)
	model.position = Vector3(0.0, lift, 0.0)






	if not lip:
		_plinth(lift)






	var mz: = Marker3D.new()
	mz.name = "Muzzle"
	mz.position = (muzzle.position * _scale + Vector3(0.0, lift, 0.0))\
	if muzzle != null else Vector3(0.0, BORE_H, 1.2)
	barrel.add_child(mz)
	_muzzle = mz
	for mk in ["GripL", "GripR", "Charge"]:
		var src: = model.get_node_or_null(mk) as Node3D
		if src != null:
			var m: = Marker3D.new()
			m.name = mk
			m.position = src.position * _scale + Vector3(0.0, lift, 0.0)
			barrel.add_child(m)
			match mk:
				"GripL": _grip_l = m
				"GripR": _grip_r = m
				_: _charge = m
	if _grip_l != null and _grip_r != null:
		_grip_back = - (_grip_l.position.z + _grip_r.position.z) * 0.5
	return true













func _split_model(model: Node, info: Dictionary) -> void :
	_split = true
	_scale = lip_scale if lip else MG_SCALE
	var s: = _scale
	var pin: Vector3 = info["Pintle"]
	var bore_y: float = (info["Bore"] as Vector3).y

	var y0: float = (LIP_BORE if lip else BORE_H) - bore_y * s
	var mount: = Node3D.new()
	mount.name = "Mount"
	mount.position = Vector3( - pin.x * s, y0, - pin.z * s)
	mount.scale = Vector3.ONE * s
	add_child(mount)
	_yaw.position = Vector3(0.0, y0 + pin.y * s, 0.0)
	for c in model.get_children():
		model.remove_child(c)

		c.owner = null
		if c.name == &"Gun":
			_barrel.add_child(c)
			(c as Node3D).position = Vector3.ZERO
			(c as Node3D).scale = Vector3.ONE * s
		elif c is MeshInstance3D:
			mount.add_child(c)
		else:
			c.free()
	model.free()
	var lift: = y0
	if lip:


		var bar: = mount.get_node_or_null("Tripod") as Node3D
		if bar != null:
			bar.visible = false

		var kit: = mount.get_node_or_null("Kit") as Node3D
		if kit != null:
			kit.position.y = - y0 / s
		var d: = lip_pivot_d(s) if lip_at == Vector3.INF\
		else Vector2(global_position.x - lip_at.x, global_position.z - lip_at.z).length()
		var back: = maxf(d - LIP_FOOT_IN, 0.25)
		_lay_leg(mount, "Leg", pin, s, y0, - LIP_LEG_SINK, Vector2.INF, 0.0)
		_lay_leg(mount, "TrailL", pin, s, y0, - LIP_LEG_SINK, Vector2(1.0, 0.0), back)
		_lay_leg(mount, "TrailR", pin, s, y0, - LIP_LEG_SINK, Vector2(-1.0, 0.0), back)
	else:


		_plinth(lift)
	for mk: Array in [["Muzzle", "Muzzle"], ["GripL", "GripL"], ["GripR", "GripR"], 
			["Charge", "Charge"]]:
		var m: = Marker3D.new()
		m.name = mk[0]
		m.position = ((info[mk[1]] as Vector3) - pin) * s
		_barrel.add_child(m)
		match mk[0]:
			"Muzzle": _muzzle = m
			"GripL": _grip_l = m
			"GripR": _grip_r = m
			_: _charge = m
	_grip_back = - (_grip_l.position.z + _grip_r.position.z) * 0.5







func _lay_leg(mount: Node3D, nm: String, pin: Vector3, s: float, y0: float, 
		foot_y: float, side: Vector2, back: float) -> void :
	var leg: = mount.get_node_or_null(nm) as MeshInstance3D
	if leg == null or leg.mesh == null:
		return
	var box: = leg.mesh.get_aabb()


	var fx: = box.position.x if absf(box.position.x) > absf(box.end.x) else box.end.x
	var fz: = box.position.z if absf(box.position.z) > absf(box.end.z) else box.end.z
	var foot: = Vector3(fx, box.position.y, fz)
	var length: = foot.length()
	if length < 0.01:
		return
	var top: Vector3 = leg.position

	var drop: = top.y - (foot_y - y0) / s
	var flat: = sqrt(maxf(length * length - drop * drop, 0.0))
	var dir: = Vector2(foot.x, foot.z).normalized()
	if side != Vector2.INF:

		var room: = (top.z - pin.z) + back / s
		var dz: = maxf(dir.y * flat, - room)
		var dx: = sqrt(maxf(flat * flat - dz * dz, 0.0)) * side.x
		dir = Vector2(dx, dz).normalized() if Vector2(dx, dz).length_squared() > 1e-06 else dir
	var want: = Vector3(dir.x * flat, - drop, dir.y * flat)
	if want.length_squared() < 1e-06:
		return
	leg.basis = Basis(Quaternion(foot.normalized(), want.normalized()))







func _plinth(h: float) -> void :
	if h <= 0.05:
		return
	var bags: = StructureMat.mat("sandbag")
	var courses: = maxi(int(round(h / BAG_H)), 1)
	for c in courses:
		var y: float = h * (float(c) + 0.5) / float(courses)
		var t: float = h / float(courses)




		var turn: float = 0.0 if c % 2 == 0 else PI * 0.5
		for k in 2:
			var off: float = (float(k) - 0.5) * 0.3
			_box_at(bags, Vector3(sin(turn) * off, y - 0.02, cos(turn) * off), 
				Vector3(1.02, t, 0.44), turn + 0.04 * float(c))





func _gun_boxes(steel: Material, worn: Material) -> void :



	for k in 3:
		var a: = float(k) / 3.0 * TAU + 0.5
		_rod(steel, Vector3(0.0, BORE_H - 0.16, 0.0), 
			Vector3(sin(a) * 0.44, 0.0, cos(a) * 0.44), 0.032)

	var yaw: = Node3D.new()
	yaw.name = "Traverse"
	yaw.position = Vector3(0.0, BORE_H - 0.16, 0.0)
	add_child(yaw)
	_yaw = yaw






	_part(yaw, steel, Vector3(0.16, 0.14, 0.16), Vector3(0.0, 0.08, 0.0))
	_part(yaw, worn, Vector3(0.86, 0.42, 0.06), Vector3(0.0, 0.3, 0.3))

	var barrel: = Node3D.new()
	barrel.name = "Elevation"
	barrel.position = Vector3(0.0, 0.16, 0.0)
	yaw.add_child(barrel)
	_barrel = barrel

	_part(barrel, steel, Vector3(0.15, 0.17, 0.62), Vector3(0.0, 0.0, -0.1))
	_part(barrel, worn, Vector3(0.22, 0.24, 0.3), Vector3(0.26, -0.03, -0.16))
	var tube: = CylinderMesh.new()
	tube.top_radius = 0.036
	tube.bottom_radius = 0.052
	tube.height = 1.28
	tube.radial_segments = 8
	var mi: = MeshInstance3D.new()
	mi.mesh = tube
	mi.material_override = steel
	mi.rotation.x = - PI * 0.5
	mi.position = Vector3(0.0, 0.02, 0.82)
	barrel.add_child(mi)

	for side: float in [-1.0, 1.0]:
		_part(barrel, steel, Vector3(0.05, 0.22, 0.05), 
			Vector3(0.15 * side, -0.02, -0.4))

	var mz: = Marker3D.new()
	mz.name = "Muzzle"
	mz.position = Vector3(0.0, 0.02, 1.48)
	barrel.add_child(mz)
	_muzzle = mz


func _box_at(mat: Material, at: Vector3, size: Vector3, yaw: float) -> void :
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.transform = Transform3D(Basis(Vector3.UP, yaw), at)
	add_child(mi)


func _part(under: Node3D, mat: Material, size: Vector3, at: Vector3) -> void :
	var mi: = MeshInstance3D.new()
	var bm: = BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = at
	under.add_child(mi)


func _rod(mat: Material, from: Vector3, to: Vector3, r: float) -> void :
	var d: = to - from
	if d.length() < 0.01 or r <= 0.0:
		return
	var cyl: = CylinderMesh.new()
	cyl.top_radius = r
	cyl.bottom_radius = r
	cyl.height = d.length()
	cyl.radial_segments = 6
	var mi: = MeshInstance3D.new()
	mi.mesh = cyl
	mi.material_override = mat
	var up: = d.normalized()
	var side: = (Vector3.RIGHT if absf(up.y) > 0.95 else Vector3.UP).cross(up).normalized()
	mi.transform = Transform3D(Basis(side, up, side.cross(up)), (from + to) * 0.5)
	add_child(mi)





func _bore_dir() -> Vector3:
	return Vector3(sin(_yaw_now), 0.0, cos(_yaw_now))




func muzzle_point() -> Vector3:
	if _muzzle != null and _muzzle.is_inside_tree():
		return _muzzle.global_position
	return global_position + Vector3.UP * bore_h() + _bore_dir() * 1.2



func grip_point(i: int) -> Vector3:
	var m: = _grip_l if i == 0 else _grip_r
	if m != null and m.is_inside_tree():
		return m.global_position
	var f: = _bore_dir()
	var side: = Vector3(f.z, 0.0, - f.x) * (0.06 if i == 0 else -0.06)
	return global_position + Vector3.UP * bore_h() - f * maxf(_grip_back, 0.6) + side




func charge_point(pull: float) -> Vector3:
	var at: = grip_point(1) + _bore_dir() * 0.3
	if _charge != null and _charge.is_inside_tree():
		at = _charge.global_position
	return at - _bore_dir() * GUN_MOUNT.RACK_PULL * _scale / 1.15 * pull



func pintle_point() -> Vector3:
	if _yaw != null and _yaw.is_inside_tree():
		return _yaw.global_position
	return global_position + Vector3.UP * bore_h()



func look_point() -> Vector3:
	var m: = muzzle_point()
	var f: = _bore_dir()
	return m + Vector3(f.x * cos(_elev), sin(_elev), f.z * cos(_elev)) * 12.0



func bore_h() -> float:
	return LIP_BORE if lip else BORE_H



func racked(s: Soldier) -> void :
	_recoil = maxf(_recoil, 0.35)
	if game != null and game.has_method("on_sound"):
		game.on_sound(s, grip_point(1), Game.Sfx.JAM_RACK, false)





func step_back(s: Soldier, d: float) -> Vector3:
	var back: = - (lip_out if lip and lip_out != Vector3.ZERO else _bore_dir())
	var to: = s.global_position + back * d
	if lip and not _in_channel(to, 0.42):
		return Vector3.INF
	return to



func _in_channel(p: Vector3, margin: = 0.0) -> bool:
	var net = game.get("trench") if game != null else null
	if net == null or net.runs == null:
		return net != null and net.contains_point(p)
	return net.runs.sdf(p.x, p.z) < - margin






func _hold_slots(delta: float) -> void :
	_slot_t -= delta
	if _slot_t > 0.0 or lip_floor == Vector3.INF:
		return
	_slot_t = 1.0
	var cov = game.get("cover") if game != null else null
	if cov == null:
		return
	var keep: Array = []
	for p in cov.near(lip_floor, 1.1, -1):
		if not (p is CoverPoint) or not p.is_valid():
			continue
		if Vector2(p.position.x - lip_floor.x, p.position.z - lip_floor.z).length() > 1.0:
			continue
		var by = p.reserved_by
		if by == null or not is_instance_valid(by) or by == self or by == gunner:
			p.reserved_by = self
			keep.append(p)
	_let_slots_go(keep)
	_slots = keep


func _let_slots_go(keep: Array = []) -> void :
	for p in _slots:
		if p != null and is_instance_valid(p) and not keep.has(p) and p.reserved_by == self:
			p.reserved_by = null
	if keep.is_empty():
		_slots.clear()




func manned() -> bool:
	return gunner != null and is_instance_valid(gunner)\
	and not gunner.dead and not gunner.downed














func station() -> Vector3:
	if lip and lip_floor != Vector3.INF:
		var ax: = _lip_axes()
		var along: Vector3 = ax[0]
		var p: = lip_floor + along * clampf(_grips_across(lip_floor, along) * SHIFT_SHARE, 
			- SHIFT_MAX, SHIFT_MAX)
		var net = game.get("trench") if game != null else null
		if net != null and net.runs != null and net.runs.sdf(p.x, p.z) > -0.3:
			return lip_floor
		return p
	var f: = Vector3(sin(home_yaw), 0.0, cos(home_yaw))
	if GUN_MOUNT.mount_on and _grip_back > 0.0:
		var base: = Vector3(global_position.x, 0.0, global_position.z)\
		- f * (_grip_back + GRIP_HOLD)
		var side: = Vector3(f.z, 0.0, - f.x)
		return base + side * clampf(_grips_across(base, side) * SHIFT_SHARE, 
			- SHIFT_MAX, SHIFT_MAX)
	return global_position + f * - STAND_BACK




func _grips_across(from: Vector3, along: Vector3) -> float:
	if _grip_l == null or _grip_r == null or not _grip_l.is_inside_tree():
		return 0.0
	var g: = (_grip_l.global_position + _grip_r.global_position) * 0.5
	return (g - from).dot(along)










func order_to_man(s: Soldier, b: SoldierBrain, force: = false) -> bool:
	if s == null or not is_instance_valid(s) or s.dead or s.downed\
	or s.blast_helpless():
		return false
	if not neutral and s.team != team:
		return false


	if neutral and held() and s.team != team:
		return false

	if s != runner and s.global_position.distance_to(global_position) > MOUNT_CALL:
		return false
	if manned() and gunner == s:
		return true
	if _runner_out() and s != runner and not force:
		return false
	_clear_walker()
	if force:
		left_empty = false
	walker = s
	_walk_brain = b
	_walk_t = 0.0
	if b != null:


		if own_place_on and not lip and game != null and game.has_method("human_team") and game.human_team(s.team):
			b.take_order(station(), null, CALL_IN, true)
		else:
			b.take_order(station(), null)

		b.gun_walk = self

		if s == runner:
			b.gun_run = self
	return true


func _clear_walker() -> void :

	if _called:
		_uncall()
	walker = null
	_walk_brain = null
	_still_t = 0.0
	_call_tried = false
	_call_ask = 0.0









func mount(s: Soldier, b: SoldierBrain) -> bool:
	if manned() or s == null or not is_instance_valid(s) or s.dead or s.downed:
		return false





	if s.blast_helpless():
		return false








	if mid_act(s):
		if s.is_prone():
			s.get_up_from_prone(0.6)
		return false
	gunner = s
	brain = b
	_clear_walker()
	if neutral:
		team = s.team
	if b != null:
		b.clear_order()
		b.suspended = true
	s.halt()
	_was_cls = s.cls
	_was_ammo = s.ammo
	_was_mags = s.spare_mags


	s.take_weapon(_cls, not GUN_MOUNT.mount_on)
	_draw_from = null
	if ammo_on():


		_take_delivery(s)
		s.ammo = belt
		s.spare_mags = belts






	if GUN_MOUNT.mount_on:
		s.set_stance(0.0 if lip else OPEN_STANCE)
	else:
		s.set_weapon_hidden(true)
		s.set_stance(0.62)
	GUN_MOUNT.begin(s, self)
	s.face(_bore_dir())
	if lip:
		if not TickCrew.phase or TickCrew.tally(&"MgNest.lip_mounts"):
			lip_mounts += 1


		if _log_on:
			print("[nest] %s gun on a trench's edge at (%d,%d) manned by %s from the trench floor (y %.2f, %s)" % [
				"neutral" if neutral else ("team %d" % team), int(global_position.x), 
				int(global_position.z), s.name, s.global_position.y, 
				"the general's" if game != null and game.has_method("human_team")\
				and not game.human_team(s.team) else "a player's"])
	return true



static var mid_gate_on: = not UserArgs.args.has("--oldnestmid")


static var lip_mounts: = 0
static var _log_on: = UserArgs.args.has("--log")





static func mid_act(s: Soldier) -> bool:
	if not mid_gate_on:
		return false
	return s.traversing_trench() or s.traversing_ladder() or s.cover_entry_active()\
	or s.diving() or s.vaulting() or s.is_prone() or s.ghost_at.x < INF\
	or s._pull_to.x < INF















func dismount(animate: = false) -> void :
	if gunner != null and is_instance_valid(gunner):
		if ammo_on():

			belt = maxi(gunner.ammo, 0)
			belts = clampi(gunner.spare_mags, 0, _spare_cap())
		if _was_cls != null:
			gunner.take_weapon(_was_cls, not GUN_MOUNT.mount_on)
			if ammo_on():


				gunner.ammo = _was_ammo
				gunner.spare_mags = _was_mags


				if gunner.dead:
					gunner.salvage_mags = _was_mags
		if not GUN_MOUNT.mount_on:
			gunner.set_weapon_hidden(false)
		gunner.set_stance(0.0)
		gunner.stop_aiming()
		if animate and gunner.on_gun == self and not gunner.dead and not gunner.downed\
		and not gunner.blast_helpless():
			GUN_MOUNT.leave(gunner)
		elif gunner.on_gun == self or gunner._gun_posed:
			GUN_MOUNT.clear(gunner)
	if brain != null and is_instance_valid(brain):
		brain.suspended = false
	gunner = null
	brain = null
	_was_cls = null
	_target = null
	_draw_from = null
	if neutral and not _runner_out():
		team = -1




func stand_down() -> void :
	if loader != null:
		loader.release()
	dismount(true)



func leave_empty() -> void :
	left_empty = true
	_clear_walker()
	if manned():
		stand_down()




func man_it(for_team: int) -> bool:
	left_empty = false
	if manned() or game == null or not game.has_method("near"):
		return manned()
	var best: Soldier = null
	var best_k: = INF
	for s: Soldier in game.near(global_position, MOUNT_CALL):
		if not is_instance_valid(s) or s.team != for_team or s.dead or s.downed or s.surrendered or s.stowed()\
		or s.blast_helpless() or s.on_gun != null or s.brain == null or s.brain.suspended:
			continue
		var k: = s.global_position.distance_to(global_position)
		if s.brain.squad != null and is_instance_valid(s.brain.squad) and s.brain.squad.has_meta(&"op_garrison")\
		and s.cls != null and s.cls.kind == SoldierClass.Kind.RIFLEMAN:
			k -= 100.0
		if k < best_k:
			best_k = k
			best = s
	return best != null and order_to_man(best, best.brain, true)













static var rest_on: bool = not SpeedSwitch.old("nestrest")
const REST_AFTER: = 4.0
const REST_STRIDE: = 4
var _rest: = false
var _rest_t: = 0.0
var _rest_acc: = 0.0

static var rested: = 0


func _physics_process(delta: float) -> void :
	if game == null:
		return
	if _rest:
		_rest_acc += delta
		if (Engine.get_physics_frames() + get_instance_id()) % REST_STRIDE != 0:
			rested += 1
			return
		delta = _rest_acc
		_rest_acc = 0.0
	elif _rest_acc > 0.0:
		delta += _rest_acc
		_rest_acc = 0.0
	if game.has_method("_prof_begin"):
		var st: int = game._prof_begin()
		_tick_nest(delta)
		game._prof_end(&"nest", st)
	else:
		_tick_nest(delta)
	_rest_look(delta)



func _rest_look(delta: float) -> void :
	var idle: bool = rest_on and not Net.puppet() and _target == null and walker == null and runner == null\
	and not neutral and _draw_from == null and _recoil <= 0.0 and _burst_rest <= 0.0
	if idle and gunner != null:
		idle = is_instance_valid(gunner) and not gunner.dead and not gunner.downed\
		and gunner.gun_act == GUN_MOUNT.Act.ON and not gunner.reloading and not gunner.dry()
	if not idle:
		_rest = false
		_rest_t = 0.0
		return
	_rest_t += delta
	_rest = _rest_t >= REST_AFTER


func _tick_nest(delta: float) -> void :
	if lip:
		_hold_slots(delta)
	_tick_walker(delta)
	if runner != null:
		_tick_runner(delta)
	if neutral:
		_tick_recruit(delta)
	_recoil = maxf(_recoil - delta * 5.0, 0.0)

















	if not manned() or gunner.blast_helpless():
		if gunner != null:




			dismount()

			if loader != null and loader.take_over():
				return
		if loader != null:
			loader.release()
		_settle(delta)
		return
	_hold_gunner(delta)




	if not manned():
		return

	_make_loader()
	if loader != null:
		loader.tick(delta)

	if ammo_on() and _tick_ammo(delta):
		return
	_tick_fire(delta)







const WALK_TIMEOUT: = 34.0










const CALL_IN: = 4.5
const CALL_STILL: = 0.8
const CALL_GIVE_UP: = 6.0
static var call_in_on: = not UserArgs.args.has("--oldnestwalk")
var _still_t: = 0.0
var _called: = false
var _call_t: = 0.0
var _call_tried: = false


















static var own_place_on: bool = not UserArgs.args.has("--oldgunplace")
var _call_ask: = 0.0


func _tick_call(delta: float, off: Vector3) -> void :
	if not call_in_on or not lip or walker == null or not is_instance_valid(walker):
		return
	if _called:
		_call_t += delta
		if _call_t > CALL_GIVE_UP or walker.dead or walker.downed or mid_act(walker):
			_uncall()
		return

	if _call_tried:
		return
	var w: = walker.global_position
	var st: = station()
	var near: = Vector2(off.x, off.z).length() < CALL_IN and not walker.is_moving()\
	and w.y < -0.6 and _in_channel(w) and not mid_act(walker)\
	and not walker.blast_helpless()
	if near:
		var net = game.get("trench") if game != null else null
		near = net != null and net.runs != null\
		and net.runs._clear(Vector2(w.x, w.z), Vector2(st.x, st.z), 0.25)
	if not near:
		_still_t = 0.0
		return
	_still_t += delta
	if _still_t < CALL_STILL:
		return
	_called = true
	_call_tried = true
	_call_t = 0.0
	if _walk_brain != null and is_instance_valid(_walk_brain):
		_walk_brain.suspended = true
	walker.follow(PackedVector3Array([st]), Soldier.WALK_SPEED)
	if _log_on:
		print("[nest] %s called in his last %.1f m to the gun at (%d,%d)" % [walker.name, 
			Vector2(off.x, off.z).length(), int(global_position.x), int(global_position.z)])



func _uncall() -> void :
	_called = false
	_call_t = 0.0
	if walker != null and is_instance_valid(walker) and gunner != walker:
		walker.halt()
		if _walk_brain != null and is_instance_valid(_walk_brain):
			_walk_brain.suspended = false







func _tick_call_open(delta: float, off: Vector3) -> void :
	if not own_place_on or lip or walker == null or not is_instance_valid(walker):
		return
	if _called:
		_call_t += delta
		if _call_t > CALL_GIVE_UP or walker.dead or walker.downed\
		or (mid_act(walker) and not walker.is_prone()):
			_uncall()
		return
	if _call_tried:
		return
	var b: = _walk_brain
	var st: = station()
	var near: = Vector2(off.x, off.z).length() < CALL_IN and b != null and is_instance_valid(b)\
	and not b.suspended and b.order_at != Vector3.INF\
	and Vector2(b.order_at.x - st.x, b.order_at.z - st.z).length() < 1.5\
	and not (mid_act(walker) and not walker.is_prone()) and not walker.blast_helpless()\
	and walker.on_gun == null and not walker.stowed()
	if not near:
		_still_t = 0.0
		return
	if walker.is_moving():
		_still_t = 0.0
	else:
		_still_t += delta
	if b.order_direct and _still_t < CALL_STILL:
		return
	_call_ask -= delta
	if _call_ask > 0.0:
		return
	_call_ask = 1.0
	var map = game.get("map") if game != null else null
	if map == null:
		return
	var w: = walker.global_position
	map.apply_weights(walker.team)
	var way: PackedVector3Array = map.find_path(w, st)
	if way.is_empty() or not map.last_path_ok or map.last_path_partial:
		return
	var length: = Vector2(way[0].x - w.x, way[0].z - w.z).length()
	for i in way.size() - 1:
		length += Vector2(way[i + 1].x - way[i].x, way[i + 1].z - way[i].z).length()
	if length > CALL_GIVE_UP * Soldier.WALK_SPEED * 0.85:
		return
	_called = true
	_call_tried = true
	_call_t = 0.0
	b.suspended = true
	walker.follow(way, Soldier.WALK_SPEED)
	if _log_on:
		print("[nest] %s called in his last %.1f m to the gun at (%d,%d) on open ground" % [walker.name, 
			Vector2(off.x, off.z).length(), int(global_position.x), int(global_position.z)])

func _tick_walker(delta: float) -> void :
	if walker == null or not is_instance_valid(walker):
		_clear_walker()
		return
	if walker.dead or walker.downed:
		_clear_walker()
		return
	_walk_t += delta





	var off: Vector3 = walker.global_position - station()
	var arrived: = off.length() < MOUNT_ARRIVE
	if on_grid():
		arrived = Vector2(off.x, off.z).length() < MOUNT_ARRIVE and absf(off.y) < 2.0


	if lip and arrived:
		arrived = walker.global_position.y < -0.6 and _in_channel(walker.global_position)
	if arrived:


		if walker == runner and manned():
			_hand_over(walker, _walk_brain)
			return
		mount(walker, _walk_brain)
		return
	_tick_call(delta, off)
	_tick_call_open(delta, off)


	if _walk_t > (RUN_GIVE_UP if walker == runner else WALK_TIMEOUT):
		if _walk_brain != null:
			_walk_brain.clear_order()
		_clear_walker()








func _hold_gunner(delta: float) -> void :
	var want: = station()
	var d: = want - gunner.global_position
	d.y = 0.0
	var reach: = d.length()


	if lip and (reach > LIP_REACH or gunner.global_position.y > -0.6):
		dismount()
		return
	if reach > STATION_REACH:
		dismount()
		return



	var slack: = GRIP_SLACK if GUN_MOUNT.mount_on else STATION_SLACK
	if reach > slack:
		gunner.global_position += d.normalized()\
		* minf(reach, delta * Soldier.WALK_SPEED)
	else:
		gunner.halt()





func _settle(delta: float) -> void :
	_elev = move_toward(_elev, 0.0, ELEV_RATE * delta * 0.5)
	_apply_yaw(move_toward(_yaw_now, home_yaw, TRAVERSE * delta * 0.4))


func _apply_yaw(y: float) -> void :
	_yaw_now = y
	if _yaw != null:
		_yaw.rotation.y = y - home_yaw
	if _barrel != null:

		_barrel.position.z = - _recoil * 0.1

		if _split:
			_barrel.rotation.x = - _elev









func _tick_fire(delta: float) -> void :

	if _burst_rest > 0.0:
		_burst_rest = maxf(_burst_rest - delta, 0.0)

	if move_off_on and _moved_off():
		return

	if gunner.gun_act != GUN_MOUNT.Act.ON:
		_settle(delta)
		gunner.face(_bore_dir())
		return
	_aim_t -= delta
	if _aim_t <= 0.0:
		_aim_t = LOOK
		var found: = _pick()
		if found != null:
			_target = found
			_hold = TARGET_HOLD


	if ordered_on and _ordered():
		return
	_hold -= delta
	if _target != null and ( not is_instance_valid(_target) or _target.dead
			or _target.downed or _hold <= 0.0):
		_target = null
	if _target == null:
		gunner.stop_aiming()
		_settle(delta)
		if gunner.needs_reload():
			gunner.start_reload()
		return

	var at: Vector3 = _target.chest_position()
	var want: = _bearing_to(at)

	if _split:
		var piv: Vector3 = _yaw.global_position
		var e: = clampf(atan2(at.y - piv.y, Vector2(at.x - piv.x, at.z - piv.z).length()), 
			- ELEV_MAX, ELEV_MAX)
		_elev = move_toward(_elev, e, ELEV_RATE * delta)
	_apply_yaw(move_toward(_yaw_now, want, TRAVERSE * delta))
	var face: = Vector3(sin(_yaw_now), 0.0, cos(_yaw_now))
	gunner.face(face)
	gunner.aim(at, delta)




	if absf(angle_difference(_yaw_now, want)) > deg_to_rad(4.0):
		return

	if _burst_rest > 0.0:
		if gunner.needs_reload():
			gunner.start_reload()
		return
	if gunner.can_fire() and gunner.aiming:
		gunner.fire_at(at, NEST_SPREAD)
		fired += 1
		_recoil = 1.0
		if HEAVY_GUN.rate_on and _cls.heavy_gun:
			_burst_n += 1
			if _burst_n >= HEAVY_GUN.BURST:
				_burst_n = 0
				bursts += 1
				_burst_rest = randf_range(HEAVY_GUN.BREAK.x, HEAVY_GUN.BREAK.y)
	elif gunner.needs_reload():
		gunner.start_reload()





func _bearing_to(at: Vector3) -> float:
	var d: = at - global_position
	d.y = 0.0
	if d.length_squared() < 0.01:
		return home_yaw
	var raw: = atan2(d.x, d.z)
	var off: = angle_difference(home_yaw, raw)
	var y: = home_yaw + clampf(off, - ARC, ARC)

	if lip and lip_out != Vector3.ZERO:
		var o: = atan2(lip_out.x, lip_out.z)
		y = o + clampf(angle_difference(o, y), - LIP_OUT_ARC, LIP_OUT_ARC)
	return y











static var move_off_on: = not UserArgs.args.has("--oldmoveoff")
const MOVE_OFF_R: = 3.0

static var moved_off: = 0


func _moved_off() -> bool:
	if brain == null or not is_instance_valid(brain) or not brain.order_posted or not brain.has_order():
		return false
	var st: = station()
	if Vector2(brain.order_at.x - st.x, brain.order_at.z - st.z).length() <= MOVE_OFF_R:
		return false
	if not TickCrew.phase or TickCrew.tally(&"MgNest.moved_off"):
		moved_off += 1
	stand_down()
	return true












static var ordered_on: = not UserArgs.args.has("--oldnestorder")

static var ordered_off: = 0


func _ordered() -> bool:
	if brain == null or not is_instance_valid(brain):
		return false
	var o = brain.attack_man
	if o == null or not is_instance_valid(o) or o.dead or o.downed or o.surrendered\
	or o.team == team or o.below:
		return false
	var to: Vector3 = o.chest_position()
	if not _in_arc(atan2(to.x - global_position.x, to.z - global_position.z)):
		if not TickCrew.phase or TickCrew.tally(&"MgNest.ordered_off"):
			ordered_off += 1
		stand_down()
		return true
	if global_position.distance_to(o.global_position) > _cls.sight_range:
		return false
	var origin: Vector3 = _muzzle.global_position if _muzzle != null\
	else global_position + Vector3.UP * BORE_H
	var q: = PhysicsRayQueryParameters3D.create(origin, to, Soldier.LAYER_WORLD)
	q.collide_with_areas = false
	if get_world_3d().direct_space_state.intersect_ray(q).is_empty():
		_target = o
		_hold = TARGET_HOLD
	return false



func _in_arc(a: float) -> bool:
	if absf(angle_difference(home_yaw, a)) > ARC:
		return false
	if lip and lip_out != Vector3.ZERO\
	and absf(angle_difference(atan2(lip_out.x, lip_out.z), a)) > LIP_OUT_ARC:
		return false
	return true









func _pick() -> Soldier:
	var origin: Vector3 = _muzzle.global_position if _muzzle != null\
	else global_position + Vector3.UP * BORE_H
	var best: Soldier = null
	var best_d: = _cls.sight_range * _cls.sight_range
	var pool: Array = game.soldiers
	if game.has_method("near"):
		var got: Array = game.near(global_position, _cls.sight_range)
		if not got.is_empty():
			pool = got
	var space: = get_world_3d().direct_space_state

	var dark_r: = NightSight.dark_reach(_cls.kind, _cls.sight_range)
	var dark2: = dark_r * dark_r if dark_r < INF else INF
	for other: Soldier in pool:


		if other.team == team or other.dead or other.downed or other.surrendered\
		or other.stowed() or other.below or other.hidden_from(global_position):
			continue
		var d2: float = global_position.distance_squared_to(other.global_position)
		if d2 > best_d or (d2 > dark2 and not NightSight.shown(other)):
			continue
		var to: Vector3 = other.chest_position()
		if not _in_arc(atan2(to.x - global_position.x, to.z - global_position.z)):
			continue
		var q: = PhysicsRayQueryParameters3D.create(origin, to, 
			Soldier.LAYER_WORLD)
		q.collide_with_areas = false
		if not space.intersect_ray(q).is_empty():
			continue
		best_d = d2
		best = other
	return best







static var _ammo_ctl: = -1
static func ammo_on() -> bool:
	if _ammo_ctl < 0:
		_ammo_ctl = 0 if UserArgs.args.has("--nonestammo") else 1
	return _ammo_ctl == 1



func held() -> bool:
	return manned() or _runner_out()


func _runner_out() -> bool:
	return runner != null and is_instance_valid(runner) and not runner.dead\
	and not runner.downed












func _tick_ammo(delta: float) -> bool:
	if not gunner.dry():
		_draw_from = null
		return false

	if AmmoAura.covers(gunner):
		return false
	if _draw_from != null:
		if not is_instance_valid(_draw_from) or not _draw_from.on_ground():
			_draw_from = null
			return false
		gunner.stop_aiming()
		_draw_t += delta
		if _draw_t >= AmmoCrate.DRAW_TIME:
			gunner.spare_mags = mini(gunner.spare_mags + _draw_from.draw_for_gun(), 
				_spare_cap())
			_draw_from = null
			if game.has_method("on_sound"):
				game.on_sound(gunner, global_position, Game.Sfx.RESUPPLY, false)
		return true
	_ammo_t -= delta
	if _ammo_t > 0.0:
		return false
	_ammo_t = AMMO_LOOK
	var c: = _crate_at_gun()
	if c != null:
		_draw_from = c
		_draw_t = 0.0
		return true
	if _runner_out():
		return false
	if brain == null or not is_instance_valid(brain):
		return false






	if defend_stays and SoldierBrain.stances_on and SoldierBrain.posts(brain.stance)\
	and ( not game.has_method("human_team") or game.human_team(team)):
		return false
	var src = brain.gun_ammo_source()
	if src == null:
		_ammo_t = AMMO_RETRY
		return false
	return _send_runner(src)




func _spare_cap() -> int:
	var extra: int = MG_LOADER.EXTRA_BELT if loader != null and loader.at_gun() else 0
	return mini(NEST_MAGS - 1, _cls.mags) + extra






func send_loader(s: Soldier, b: SoldierBrain, src) -> bool:
	if b == null or not is_instance_valid(b) or not b.fetch_for_gun(self, src):
		return false
	runner = s
	_runner_brain = b
	_run_t = 0.0
	_astray_t = 0.0
	inbound = 0
	return true



func _crate_at_gun() -> AmmoCrate:
	var list = game.get("crates")
	if list == null:
		return null
	var at: = station()
	for c in list:
		if not is_instance_valid(c) or not (c is AmmoCrate) or c.team != team\
		or not c.on_ground():
			continue
		if Vector2(c.global_position.x - at.x, c.global_position.z - at.z).length()\
		<= CRATE_AT_GUN:
			return c
	return null





func _send_runner(src) -> bool:
	var s: = gunner
	var b: = brain
	var side: = team

	dismount(true)
	if not b.fetch_for_gun(self, src):
		mount(s, b)
		return false
	runner = s
	_runner_brain = b
	_run_t = 0.0
	_astray_t = 0.0
	inbound = 0

	if neutral:
		team = side
	return true








func _tick_runner(delta: float) -> void :
	if not _runner_out() or _runner_brain == null\
	or not is_instance_valid(_runner_brain) or _runner_brain.gun_run != self:
		_end_run()
		return
	_run_t += delta
	var st: int = _runner_brain.state
	if walker == runner or st == SoldierBrain.State.RESUPPLY\
	or st == SoldierBrain.State.DRAW_AMMO:
		_astray_t = 0.0
	else:
		_astray_t += delta
	if _run_t > RUN_GIVE_UP or _astray_t > RUN_ASTRAY:
		_end_run()


func _end_run() -> void :
	if _runner_brain != null and is_instance_valid(_runner_brain)\
	and _runner_brain.gun_run == self:
		_runner_brain.gun_run = null
	runner = null
	_runner_brain = null
	inbound = 0
	_run_t = 0.0
	_astray_t = 0.0
	if neutral and not manned() and walker == null:
		team = -1






func _take_delivery(s: Soldier) -> void :
	if s != runner:
		return
	var got: = inbound
	if s.carried_crate != null and is_instance_valid(s.carried_crate):
		got += _stow_crate(s)
	belts = mini(belts + got, _spare_cap())
	if got <= 0:
		_ammo_t = AMMO_RETRY
	_end_run()





func _hand_over(s: Soldier, b: SoldierBrain) -> void :
	var got: = inbound
	if s.carried_crate != null and is_instance_valid(s.carried_crate):
		got += _stow_crate(s)
	gunner.spare_mags = mini(gunner.spare_mags + got, _spare_cap())
	_end_run()
	_clear_walker()
	if b != null and is_instance_valid(b):
		b.clear_order()





func _stow_crate(s: Soldier) -> int:
	var c = s.carried_crate
	s.carried_crate = null
	if not (c is AmmoCrate):
		return 0
	var f: = Vector3(sin(home_yaw), 0.0, cos(home_yaw))
	var at: = station() + Vector3( - f.z, 0.0, f.x) * CRATE_SIDE
	if lip and lip_at != Vector3.INF:



		var ax: = _lip_axes()
		at = lip_at - (ax[0] as Vector3) * 0.72 + (ax[1] as Vector3) * 0.22
	var y: float = game._deck_under(at + Vector3.UP)\
	if game.has_method("_deck_under") else 0.0
	c.place(Vector3(at.x, y, at.z))
	if game.has_method("on_sound"):
		game.on_sound(s, c.global_position, Game.Sfx.RESUPPLY, false)
	return c.draw_for_gun()






const RECRUIT_R: = 28.0
const RECRUIT_EVERY: = 2.5
var _recruit_t: = 0.0







func _tick_recruit(delta: float) -> void :
	_recruit_t -= delta
	if _recruit_t > 0.0:
		return
	_recruit_t = RECRUIT_EVERY
	if left_empty or held() or walker != null or game == null:
		return
	var pool: Array = game.near(global_position, RECRUIT_R)\
	if game.has_method("near") else []
	var best: Soldier = null
	var best_d: = RECRUIT_R * RECRUIT_R
	for s: Soldier in pool:
		if s.dead or s.downed or s.surrendered or s.stowed() or s.blast_helpless():
			continue
		var b = s.brain
		if b == null or b.suspended or b.has_order():
			continue




		if b.squad != null and is_instance_valid(b.squad) and b.squad.formed:
			continue




		if TrenchRuns.stable_on:
			if b.state in [SoldierBrain.State.RESCUE_GO, SoldierBrain.State.RESCUE_DRAG, 
					SoldierBrain.State.RESCUE_HEAL, SoldierBrain.State.ESCORT]:
				continue
			if b.in_trench() and station().y >= -0.5:
				continue


		if lip and s.global_position.y > -0.6:
			continue
		var d: = s.global_position.distance_squared_to(global_position)
		if d < best_d:
			best_d = d
			best = s
	if best != null:
		order_to_man(best, best.brain)







static var _aim_ctl: = -1
static func aim_on() -> bool:
	if _aim_ctl < 0:
		_aim_ctl = 0 if UserArgs.args.has("--nonestaim") else 1
	return _aim_ctl == 1





static func default_facing(arena, at: Vector3, side: int) -> Vector3:
	var to: = Vector3(0.0, 0.0, -1.0)
	if arena != null and not arena.spawns.is_empty():
		to = at - arena.spawns[side % arena.spawns.size()]
	to.y = 0.0
	if to.length_squared() < 0.01:
		to = Vector3(0.0, 0.0, -1.0)
	return to.normalized()






static var _ghost_mesh: ArrayMesh = null




const GHOST_OPEN: = 0
const GHOST_LIP_BASE: = 1
const GHOST_LIP_GUN: = 2
static var _ghost_lip: Array = [null, null, null]
static func ghost_mesh(part: = GHOST_OPEN) -> ArrayMesh:
	if part == GHOST_OPEN and _ghost_mesh != null:
		return _ghost_mesh
	if part != GHOST_OPEN and _ghost_lip[part] != null:
		return _ghost_lip[part]
	var n: = MgNest.new()
	if part != GHOST_OPEN:
		n.lip = true
		n.lip_out = Vector3(0.0, 0.0, 1.0)
	n._build()



	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var any: = _gather(n, n, st, n._yaw if part == GHOST_LIP_BASE else null)\
	if part != GHOST_LIP_GUN else (n._yaw != null and _gather(n, n._yaw, st))
	n.free()
	var mesh: ArrayMesh = st.commit() if any else ArrayMesh.new()
	if part == GHOST_OPEN:
		_ghost_mesh = mesh
	else:
		_ghost_lip[part] = mesh
	return mesh




static func _gather(root: Node, node: Node, st: SurfaceTool, skip: Node = null) -> bool:
	var any: = false
	for ch in node.get_children():
		if ch == skip:
			continue
		if ch is MultiMeshInstance3D and (ch as MultiMeshInstance3D).multimesh != null:

			var mmi: = ch as MultiMeshInstance3D
			var base: = _to_root(root, mmi)
			for k in mmi.multimesh.instance_count:
				var bxf: = base * mmi.multimesh.get_instance_transform(k)
				for sf in mmi.multimesh.mesh.get_surface_count():
					MeshRead.append(st, mmi.multimesh.mesh, sf, bxf)
					any = true
			continue
		if ch is MeshInstance3D and (ch as MeshInstance3D).mesh != null:
			var xf: = _to_root(root, ch as Node3D)
			var mesh: Mesh = (ch as MeshInstance3D).mesh
			for s in mesh.get_surface_count():

				if mesh is ArrayMesh and (mesh as ArrayMesh)\
				.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
					continue
				MeshRead.append(st, mesh, s, xf)
				any = true
		if ch is Node3D:
			any = _gather(root, ch, st, skip) or any
	return any


static func _to_root(root: Node, node: Node3D) -> Transform3D:
	var xf: = node.transform
	var p: = node.get_parent()
	while p != null and p != root:
		if p is Node3D:
			xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf
