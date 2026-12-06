class_name HelmetOff
extends RefCounted




























































static var enabled: = not UserArgs.args.has("--nohelmetoff")

static var always: = UserArgs.args.has("--helmettest")




const CHANCE_HIGH: = 0.85
const CHANCE_THROWN: = 0.55
const CHANCE_KNOCKED: = 0.25






const SHOT_KILLED: = 0.5
const SHOT_WOUNDED: = 0.14
const SHOT_R: = 0.17
const SHOT_UP: = 0.1




const EYE_Y: = 1.72

const RIGID: = 0.9

const BROW: = 0.045

const JOIN: = 0.01

const HOOD_TRIS: = 120
const HOOD_LOW: = 0.11


const CROWN: = 0.06
const CROWN_SPAN: = Vector2(0.1, 0.12)

const SKULL_C: = Vector3(0.0, 0.005, -0.075)
const SKULL_R: = Vector3(0.0925, 0.103, 0.1075)


const SCALP_IN: = 0.003
const SCALP_LOW: = 0.07
const SCALP_LAT: = 9
const SCALP_LON: = 18

const SCALP_UP: = 8.0











static var cloth_on: = not UserArgs.args.has("--nobalaclava")
const CLOTH_CHANCE: = 0.8
const HOOD: = 0
const GAITER: = 1
const CAP: = 2

const CLOTH_DEAL: = [HOOD, HOOD, GAITER, CAP]

const CLOTH_OUT: = Vector3(0.009, 0.006, 0.007)
const CLOTH_LAT: = 16
const CLOTH_LON: = 32


const CLOTH_LOW: = 0.12
const FACE_C: = 0.045
const FACE_R: = Vector2(0.06, 0.078)

const CAP_RIM: = Vector2(0.035, -0.015)

const GAITER_R: = Vector2(0.068, 0.072)
const GAITER_Y: = Vector2(-0.11, -0.17)





const CELLS: = {
	"res://Assets/West/mc_1.gltf": {"size": Vector2(2048, 2560), 
		"eye": [Rect2(512, 768, 128, 128)], 
		"skin": [Rect2(768, 0, 256, 256), Rect2(768, 256, 256, 256)], 
		"hood": [Rect2(0, 1536, 512, 512), Rect2(512, 1536, 512, 512), 
			Rect2(1024, 1536, 512, 512), Rect2(1536, 2048, 512, 512)], 
		"mask": [], 
		"dark": Vector2(528, 912), 



		"cloth": [Rect2(51, 1915, 118, 113), Rect2(524, 1996, 56, 40), 
			Rect2(88, 2460, 56, 40), Rect2(568, 2456, 56, 40)]}, 
	"res://Assets/East/ru_1.gltf": {"size": Vector2(2048, 3072), 
		"eye": [Rect2(1792, 1792, 128, 128)], 
		"skin": [Rect2(1280, 1536, 256, 256), Rect2(1920, 1792, 128, 128)], 
		"hood": [], 
		"mask": [Rect2(0, 2048, 512, 512), Rect2(1856, 1920, 32, 32)], 
		"dark": Vector2(1808, 1936), 



		"cloth": [Rect2(82, 532, 307, 287), Rect2(1044, 1587, 82, 51), 
			Rect2(1818, 2090, 110, 104), Rect2(1836, 2684, 56, 40)]}, 
	"res://Assets/Rebels/reb_1.gltf": {"size": Vector2(2048, 2560), 
		"eye": [Rect2(768, 1792, 128, 128)], 
		"skin": [Rect2(0, 1536, 256, 256), Rect2(256, 1536, 256, 256), Rect2(0, 1792, 256, 256)], 
		"hood": [Rect2(0, 1024, 512, 512), Rect2(512, 1024, 512, 512), 
			Rect2(1024, 1024, 512, 512), Rect2(1536, 1536, 512, 512), Rect2(1536, 2048, 512, 512)], 
		"mask": [], 
		"dark": Vector2(784, 1936), 


		"cloth": [Rect2(1592, 1432, 56, 40), Rect2(524, 1484, 56, 40), 
			Rect2(600, 2460, 56, 40), Rect2(56, 2456, 56, 40)]}, 
}
const ROLE_KIT: = 0
const ROLE_SKIN: = 1
const ROLE_HOOD: = 2
const ROLE_MASK: = 3
const ROLE_EYE: = 4



const RADIUS: = 0.11

const RESTITUTION: = 0.25
const TANGENT_KEEP: = 0.35
const REST_SPEED: = 0.7


const AIR_MAX: = 6.0


const BOUNCES: = 7

const SETTLE: = 0.22
const ROCK: = 0.9

const MAX_LYING: = 64




const MAX_FLYING: = 24
const SERVE_STEP: = 3


const LATE_MS: = 450


static var _kits: = {}

static var _asked: = {}


static var _asked_later: = {}

static var _jobs: Array = []


static var did_heavy: = false

const RUSH_OUT: = 6



static var _waiting: Array = []
const FLY: = 0
const LIE: = 1
const BARE: = 2

static var _rewear: Array = []
static var _lying: Array = []


static var drops: = 0
static var built: = 0
static var built_us: = 0
static var pump_us_max: = 0


static var start_us_max: = 0
static var make_us_max: = 0
static var serve_us_max: = 0



class Kit:
	extends RefCounted

	var has: = false

	var bare: ArrayMesh = null

	var helmet: ArrayMesh = null
	var pivot: = Vector3.ZERO

	var support: = PackedVector3Array()

	var cut: = 0
	var scalp: = 0
	var us: = 0

	var centre: = Vector3.ZERO
	var crown: = 0.0


	var cloth: Array = []







static func blown(s: Soldier, high: bool, small: bool, shoved: bool) -> void :
	if not enabled or Net.puppet() or s.helmet_off or (shoved and not always):
		return
	var deal: = absi(hash(str(s.name) + ":helmet:" + str(Engine.get_physics_frames())))
	var p: = CHANCE_HIGH if high else (CHANCE_KNOCKED if small else CHANCE_THROWN)
	if not always and _deal(deal, 0) >= p:
		return




	var away: Vector3 = s._roll_dir
	var side: = Vector3.UP.cross(away).normalized()
	var vel: Vector3 = s._knock_vel * lerpf(0.7, 0.9, _deal(deal, 1))\
	+ away * lerpf(0.3, 0.9, _deal(deal, 2)) + Vector3.UP * lerpf(1.0, 2.2, _deal(deal, 3))\
	+ side * lerpf(-0.7, 0.7, _deal(deal, 4))
	var axis: = Vector3(_deal(deal, 5) - 0.5, _deal(deal, 6) - 0.5, _deal(deal, 7) - 0.5)
	if axis.length_squared() < 0.0001:
		axis = side
	var spin: = axis.normalized() * lerpf(9.0, 18.0, _deal(deal, 8))
	knock(s, vel, spin, s._flight_g)
	_send(s, vel, spin, s._flight_g)





static func shot(s: Soldier, at: Vector3, dir: Vector3) -> void :
	if not enabled or Net.puppet() or s.helmet_off or s.stowed() or dir == Vector3.ZERO:
		return
	if not _through_helmet(s, at, dir):
		return
	var deal: = absi(hash(str(s.name) + ":shot:" + str(Engine.get_physics_frames())))
	var p: = SHOT_KILLED if s.dead or s.downed else SHOT_WOUNDED
	if not always and _deal(deal, 0) >= p:
		return
	var d: = dir.normalized()
	var side: = Vector3.UP.cross(d)
	side = side.normalized() if side.length_squared() > 0.0001 else Vector3.RIGHT
	var vel: = d * lerpf(2.5, 4.5, _deal(deal, 1)) + Vector3.UP * lerpf(1.2, 2.4, _deal(deal, 2))\
	+ side * lerpf(-0.6, 0.6, _deal(deal, 3))

	var spin: = side * lerpf(10.0, 20.0, _deal(deal, 4)) * (1.0 if _deal(deal, 5) < 0.5 else -1.0)
	knock(s, vel, spin, Soldier.KNOCK_G)
	_send(s, vel, spin, Soldier.KNOCK_G)





static func _through_helmet(s: Soldier, at: Vector3, dir: Vector3) -> bool:
	var skel: = s.skeleton()
	if skel == null or s._pose == null or s._pose.head_local == Vector3.ZERO:
		return false
	var h: = skel.find_bone("Head")
	if h < 0:
		return false
	var g: = skel.global_transform
	var k: = g.basis.get_scale().x
	var up: = (g.basis * skel.get_bone_global_pose(h).basis.y).normalized()
	var mid: = g * s._pose.head_local + up * SHOT_UP * k
	var d: = dir.normalized()
	var a: = at - d * 1.5
	var b: = at + d * 0.3
	var q: = Geometry3D.get_closest_point_to_segment(mid, a, b)
	return q.distance_to(mid) < SHOT_R * k



static func _send(s: Soldier, vel: Vector3, spin: Vector3, g: float) -> void :
	var game: = s.game
	if Net.tells() and game is Game and (game as Game).net_game != null:
		var nh = (game as Game).net_game.helmet
		if nh != null:
			nh.ev_off(s, vel, spin, g)





static func knock(s: Soldier, vel: Vector3, spin: Vector3, g: float) -> void :
	if not enabled or s == null or not is_instance_valid(s) or s.helmet_off:
		return
	var mi: = body_of(s)
	if mi == null or mi.skin == null:
		return
	var base: = base_mesh(s, mi)
	var fam: = _family(s)
	if not (base is ArrayMesh) or not CELLS.has(fam):
		return
	for w: Array in _waiting:
		if w[0] == s:
			return
	_waiting.append([s, base.get_instance_id(), FLY, vel, spin, g, SimClock.ms()])
	_ask(mi, fam, base)









static func foresee(s: Soldier, grade: Mesh = null) -> void :
	if not enabled or s == null or not is_instance_valid(s) or s.helmet_off:
		return
	var mi: = body_of(s)
	if mi == null or mi.skin == null:
		return


	var base: = grade if grade != null else base_mesh(s, mi)
	var fam: = _family(s)
	if not (base is ArrayMesh) or not CELLS.has(fam):
		return
	_ask(mi, fam, base, grade != null and grade != base_mesh(s, mi))





static func worn(s: Soldier, mesh: Mesh) -> Mesh:
	if not s.helmet_off or mesh == null:
		return mesh
	var kit: Kit = _kits.get(mesh.get_instance_id())
	if kit != null:
		if kit.has:
			var bm: = body_of(s)
			if bm != null:
				_wear_cloth(s, bm, kit, bm.get_surface_override_material(0))
			return kit.bare


		var none: = body_of(s)
		if none != null:
			_wear_cloth(s, none, kit, null)
		return mesh
	var mi: = body_of(s)
	var fam: = _family(s)
	if mi != null and CELLS.has(fam):
		_ask(mi, fam, mesh)
		_rewear.append([s, mesh.get_instance_id()])
	return mesh




static func lie(s: Soldier, lying: bool, at: Vector3, q: Quaternion) -> void :
	if not enabled or s == null or not is_instance_valid(s) or s.helmet_off:
		return
	var mi: = body_of(s)
	if mi == null or mi.skin == null:
		return
	var base: = base_mesh(s, mi)
	var fam: = _family(s)
	if not (base is ArrayMesh) or not CELLS.has(fam):
		return
	_waiting.append([s, base.get_instance_id(), LIE if lying else BARE, at, q, 0.0, 
		SimClock.ms()])
	_ask(mi, fam, base)





static func base_mesh(s: Soldier, mi: MeshInstance3D) -> Mesh:
	var b: = s.blood as BloodBody
	if b != null and b.drawn:
		var i: = b._mis.find(mi)
		if i >= 0 and b._orig_mesh[i] != null:
			return b._orig_mesh[i]
	return mi.mesh



static func body_of(s: Soldier) -> MeshInstance3D:
	if s._body != null and is_instance_valid(s._body):
		return s._body
	var skel: = s.skeleton()
	var best: MeshInstance3D = null
	var big: = -1.0
	for n in s._skin:
		if not is_instance_valid(n):
			continue
		var mi: = n as MeshInstance3D
		if mi == null or mi.skin == null or mi.mesh == null\
		or mi.get_node_or_null(mi.skeleton) != skel:
			continue
		var v: = mi.mesh.get_aabb().get_volume()
		if v > big:
			big = v
			best = mi
	return best



static func drop_of(s: Soldier) -> Node3D:
	return s.get_node_or_null(^"Helmet") as Node3D


static func _family(s: Soldier) -> String:
	var rig: = Faction.model_path(Game.faction_of(s.team), s.look)
	return Faction.FAMILY.get(rig, rig)



static func _deal(deal: int, k: int) -> float:
	return float(absi(hash(deal + k * 7919)) % 100000) / 100000.0


static func _ask(mi: MeshInstance3D, fam: String, mesh: Mesh = null, later: = false) -> void :
	var m: = mesh if mesh != null else mi.mesh
	var id: = m.get_instance_id()
	if _kits.has(id) or _asked.has(id):
		return
	if _asked_later.has(id):

		if not later:
			_asked[id] = _asked_later[id]
			_asked_later.erase(id)
		return
	for j: Array in _jobs:
		if j[0] == id:
			return
	var sk: = mi.skin
	var hb: = -1
	for i in sk.get_bind_count():
		if sk.get_bind_name(i) == &"Head":
			hb = i
			break
	if hb < 0:
		_kits[id] = Kit.new()
		return
	(_asked_later if later else _asked)[id] = [m, fam, hb, sk.get_bind_pose(hb)]












static func pump(spent: = false, later_ok: = true) -> bool:
	did_heavy = false
	if _jobs.is_empty() and _asked.is_empty() and _asked_later.is_empty() and _waiting.is_empty()\
	and _rewear.is_empty():
		return false
	var t0: = Time.get_ticks_usec()
	var did: = false
	for i in (0 if spent else _jobs.size()):
		if not WorkerThreadPool.is_task_completed(int(_jobs[i][1])):
			continue
		_finish_job(i)
		did = true
		break
	if not did and not spent and _start_next(later_ok):
		did = true
	did_heavy = did
	var tv: = Time.get_ticks_usec()
	if _serve(1 if spent else SERVE_STEP):
		did = true
		serve_us_max = maxi(serve_us_max, Time.get_ticks_usec() - tv)
	pump_us_max = maxi(pump_us_max, Time.get_ticks_usec() - t0)
	return did




static func _finish_job(i: int) -> void :
	var j: Array = _jobs[i]
	WorkerThreadPool.wait_for_task_completion(int(j[1]))
	_jobs.remove_at(i)
	var holder: Array = j[2]
	var tm: = Time.get_ticks_usec()
	var made: Kit = _make(j[3] as Mesh, holder[0] if not holder.is_empty() else {})
	_kits[int(j[0])] = made
	if made.has and made.bare != null:
		BloodWarm.ahead(made.bare, j.size() > 4 and bool(j[4]))
	make_us_max = maxi(make_us_max, Time.get_ticks_usec() - tm)




static func _start_next(later_ok: bool) -> bool:
	var later: = _asked.is_empty()
	if later and ( not later_ok or _asked_later.is_empty()):
		return false
	var from: Dictionary = _asked_later if later else _asked
	var id: int = from.keys()[0]
	var a: Array = from[id]
	from.erase(id)
	var ts: = Time.get_ticks_usec()
	_start(id, a, later)
	start_us_max = maxi(start_us_max, Time.get_ticks_usec() - ts)
	return true




static func rush(ms: int) -> bool:
	var t0: = Time.get_ticks_msec()
	var i: = 0
	while i < _jobs.size() and Time.get_ticks_msec() - t0 < ms:
		if WorkerThreadPool.is_task_completed(int(_jobs[i][1])):
			_finish_job(i)
		else:
			i += 1
	while _jobs.size() < RUSH_OUT and Time.get_ticks_msec() - t0 < ms:
		if not _start_next(true):
			break
	return not (_jobs.is_empty() and _asked.is_empty() and _asked_later.is_empty())





static func drop_jobs() -> void :
	for j: Array in _jobs:
		WorkerThreadPool.wait_for_task_completion(int(j[1]))
	_jobs.clear()
	_asked.clear()
	_asked_later.clear()
	_waiting.clear()
	_rewear.clear()
	_lying.clear()



static func finish_all() -> void :
	while not _asked.is_empty() or not _asked_later.is_empty() or not _jobs.is_empty():
		_start_next(true)
		while not _jobs.is_empty():
			_finish_job(0)
	_serve()



static func kit_for(mesh: Mesh) -> Kit:
	return _kits.get(mesh.get_instance_id()) if mesh != null else null


static func _start(id: int, a: Array, later: = false) -> void :
	var m: = a[0] as ArrayMesh
	if m == null or m.get_surface_count() < 1:
		_kits[id] = Kit.new()
		return
	var arr: = MeshRead.arrays(m, 0)
	var surfs: Variant = m.get("_surfaces")
	var lods: Array = []
	var wide: = false
	if surfs is Array and not (surfs as Array).is_empty():
		var d: Dictionary = (surfs as Array)[0]
		lods = d.get("lods", [])
		var n: = int(d.get("index_count", 0))
		wide = n > 0 and (d.get("index_data", PackedByteArray()) as PackedByteArray).size() >= n * 4
	var job: = {"verts": arr[Mesh.ARRAY_VERTEX], "normals": arr[Mesh.ARRAY_NORMAL], 
		"tangents": arr[Mesh.ARRAY_TANGENT], "colors": arr[Mesh.ARRAY_COLOR], 
		"uvs": arr[Mesh.ARRAY_TEX_UV], "bones": arr[Mesh.ARRAY_BONES], 
		"weights": arr[Mesh.ARRAY_WEIGHTS], "idx": arr[Mesh.ARRAY_INDEX], 
		"lods": lods, "wide": wide, "cells": CELLS[a[1]], "head": int(a[2]), 
		"bind": a[3]}
	var holder: Array = []
	var task: = WorkerThreadPool.add_task( func() -> void : holder.append(_split(job)), 
		false, "HelmetOff.split")
	_jobs.append([id, task, holder, m, later])



static func _make(src: Mesh, r: Dictionary) -> Kit:
	var kit: = Kit.new()
	if r.is_empty() or not r.get("has", false):
		return kit
	var mat: = src.surface_get_material(0)
	var bare: = ArrayMesh.new()
	bare.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r.bare, [], r.lods, 
		src.surface_get_format(0) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
	bare.surface_set_material(0, mat)
	bare.resource_name = src.resource_name + " (bare)"
	var helmet: = ArrayMesh.new()
	helmet.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, r.helmet)
	helmet.surface_set_material(0, mat)
	helmet.resource_name = src.resource_name + " (helmet)"
	kit.has = true
	kit.bare = bare
	kit.helmet = helmet
	kit.pivot = r.pivot
	kit.support = r.support
	kit.cut = r.cut
	kit.scalp = r.scalp
	kit.us = r.us
	kit.centre = r.centre
	kit.crown = r.crown
	for geo: Array in r.get("cloth", []):
		var by_fabric: = []
		for uvs: PackedVector2Array in geo[6]:
			var a: = []
			a.resize(Mesh.ARRAY_MAX)
			a[Mesh.ARRAY_VERTEX] = geo[0]
			a[Mesh.ARRAY_NORMAL] = geo[1]
			a[Mesh.ARRAY_TANGENT] = geo[2]
			a[Mesh.ARRAY_TEX_UV] = uvs
			a[Mesh.ARRAY_BONES] = geo[3]
			a[Mesh.ARRAY_WEIGHTS] = geo[4]
			a[Mesh.ARRAY_INDEX] = geo[5]
			var cm: = ArrayMesh.new()
			cm.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			cm.surface_set_material(0, mat)
			cm.resource_name = src.resource_name + " (balaclava)"
			by_fabric.append(cm)
		kit.cloth.append(by_fabric)
	if not TickCrew.phase or TickCrew.tally(&"HelmetOff.built"):
		built += 1
	built_us += kit.us
	return kit




static func _serve(step: = SERVE_STEP) -> bool:
	var did: = false
	var now: = SimClock.ms()
	var served: = 0
	var i: = 0
	while i < _waiting.size() and served < step:
		var w: Array = _waiting[i]
		var kit: Kit = _kits.get(int(w[1]))
		if kit == null:
			i += 1
			continue
		_waiting.remove_at(i)
		var s_obj: Variant = w[0]
		if not is_instance_valid(s_obj) or not kit.has:
			continue
		var s: = s_obj as Soldier
		var mi: = body_of(s)

		if s.helmet_off or mi == null or base_mesh(s, mi) == null\
		or base_mesh(s, mi).get_instance_id() != int(w[1]):
			continue
		var mat: = _strip(s, mi, kit)
		match int(w[2]):
			FLY:
				_put(s, mi, kit, mat, w[3], w[4], float(w[5]), Vector3.INF, Quaternion.IDENTITY, 
					now - int(w[6]) > LATE_MS)
			LIE:
				_put(s, mi, kit, mat, Vector3.ZERO, Vector3.ZERO, 20.0, w[3], w[4])
		did = true
		served += 1
	i = 0
	while i < _rewear.size():
		var r: Array = _rewear[i]
		var kit: Kit = _kits.get(int(r[1]))
		if kit == null:
			i += 1
			continue
		_rewear.remove_at(i)
		var s_obj: Variant = r[0]
		if not is_instance_valid(s_obj) or not kit.has:
			continue
		var s: = s_obj as Soldier
		var mi: = body_of(s)
		if mi != null and base_mesh(s, mi) != null\
		and base_mesh(s, mi).get_instance_id() == int(r[1]):
			_strip(s, mi, kit)
			did = true
	return did





static func _strip(s: Soldier, mi: MeshInstance3D, kit: Kit) -> Material:
	var b: = s.blood as BloodBody
	var bled: = b != null and b.drawn
	if bled:
		b.draw_off()
	var mat: = mi.get_surface_override_material(0)
	mi.mesh = kit.bare
	mi.set_surface_override_material(0, mat)
	if bled:
		b.draw_on()
		b.push()
	s.helmet_off = true
	_wear_cloth(s, mi, kit, mat)
	return mat





static func _wear_cloth(s: Soldier, mi: MeshInstance3D, kit: Kit, mat: Material) -> void :
	var holder: = mi.get_parent()
	if holder == null:
		return
	var old: = holder.get_node_or_null(^"Balaclava") as MeshInstance3D


	var deal: = absi(hash(str(s.name).trim_suffix("_n") + ":balaclava"))
	if not cloth_on or kit.cloth.is_empty() or _deal(deal, 0) >= CLOTH_CHANCE:
		if old != null:
			s._skin.erase(old)
			old.queue_free()
		return
	var kind: int = CLOTH_DEAL[mini(int(_deal(deal, 1) * CLOTH_DEAL.size()), CLOTH_DEAL.size() - 1)]
	var fabrics: Array = kit.cloth[kind]
	var m: = old
	if m == null:
		m = MeshInstance3D.new()
		m.name = "Balaclava"
		holder.add_child(m)
		s._skin.append(m)
	m.mesh = fabrics[mini(int(_deal(deal, 2) * fabrics.size()), fabrics.size() - 1)]
	m.skin = mi.skin
	m.skeleton = mi.skeleton
	m.custom_aabb = mi.custom_aabb
	m.layers = mi.layers
	m.cast_shadow = mi.cast_shadow
	if mat != null:
		m.set_surface_override_material(0, mat)




static func restore_layer(s: Soldier) -> void :
	var d: = drop_of(s)
	if d != null:
		TunnelNet.relayer(d, TunnelNet.fx_layer(d.global_position))




static func _put(s: Soldier, mi: MeshInstance3D, kit: Kit, mat: Material, 
		vel: Vector3, spin: Vector3, g: float, at: Vector3, q: Quaternion, late: = false) -> void :
	var skel: = s.skeleton()
	if skel == null or not s.is_inside_tree():
		return

	var k: = skel.global_transform.basis.get_scale().x
	var d: = Drop.new()
	d.name = "Helmet"
	d.top_level = true
	d.kit = kit
	d.size_k = k
	var m: = MeshInstance3D.new()
	m.mesh = kit.helmet
	m.scale = Vector3.ONE * k
	if mat != null:
		m.set_surface_override_material(0, mat)
	m.layers = mi.layers
	m.cast_shadow = mi.cast_shadow
	var camo: Variant = mi.get_instance_shader_parameter(&"camo_offset")
	if camo != null:
		m.set_instance_shader_parameter(&"camo_offset", camo)
	d.add_child(m)
	d.mesh = m
	s.add_child(d)
	if at != Vector3.INF:
		d.global_transform = Transform3D(Basis(q), at)
		d.lie_still()
	else:



		var h: = skel.find_bone("Head")
		var head: = skel.global_transform * skel.get_bone_global_pose(h) if h >= 0\
		else skel.global_transform
		if s._pose != null and s._pose.head_local != Vector3.ZERO:
			head.origin = skel.global_transform * s._pose.head_local
		head = head.orthonormalized()
		d.global_transform = Transform3D(head.basis, head.origin + head.basis * (kit.pivot * k))
		if late:

			vel = Vector3(spin.normalized().x, 0.0, spin.normalized().z) * 0.9 + Vector3.UP * 1.6
			spin *= 0.4



		var stood: = minf(s._launch_y, s.global_position.y)
		d.launch(vel, spin, g, stood - (0.05 if s.below else 25.0))
		if Drop.flying >= MAX_FLYING:
			d.put_down()
	d.reset_physics_interpolation()
	if not TickCrew.phase or TickCrew.tally(&"HelmetOff.drops"):
		drops += 1
	_lying.append(d)
	if _lying.size() > MAX_LYING:
		_lying = _lying.filter( func(x: Variant) -> bool: return is_instance_valid(x))
		while _lying.size() > MAX_LYING:
			(_lying.pop_front() as Node).queue_free()






static func _split(a: Dictionary) -> Dictionary:
	var t0: = Time.get_ticks_usec()
	var verts: PackedVector3Array = a.verts
	var uvs: PackedVector2Array = a.uvs
	var bones: PackedInt32Array = a.bones
	var weights: PackedFloat32Array = a.weights
	var idx: PackedInt32Array = a.idx
	var cells: Dictionary = a.cells
	var hb: int = a.head
	var nv: = verts.size()
	if nv == 0 or uvs.size() != nv or bones.is_empty() or idx.is_empty():
		return {}
	var per: = bones.size() / nv
	var size: Vector2 = cells.size

	var role: = PackedByteArray()
	role.resize(nv)
	var rigid: = PackedByteArray()
	rigid.resize(nv)
	var eye: = Vector3.ZERO
	var eyes: = 0
	for v in nv:
		var w: = 0.0
		var o: = v * per
		for b in per:
			if bones[o + b] == hb:
				w += weights[o + b]
		if w < RIGID:
			continue
		rigid[v] = 1
		var r: = _role(uvs[v] * size, cells)
		role[v] = r
		if r == ROLE_EYE:
			eye += verts[v]
			eyes += 1
	if eyes == 0:
		return {}
	eye /= float(eyes)
	var k: = eye.y / EYE_Y
	var centre: = Vector3(0.0, eye.y, eye.z) + SKULL_C * k
	var rad: = SKULL_R * k

	var ntri: = idx.size() / 3
	var cand: = PackedInt32Array()
	for t in ntri:
		var i0: = idx[t * 3]
		var i1: = idx[t * 3 + 1]
		var i2: = idx[t * 3 + 2]
		if rigid[i0] == 1 and rigid[i1] == 1 and rigid[i2] == 1\
		and role[i0] == ROLE_KIT and role[i1] == ROLE_KIT and role[i2] == ROLE_KIT:
			cand.append(t)
	var wid: = PackedInt32Array()
	wid.resize(nv)
	wid.fill(-1)
	var weld: = {}
	var parent: = PackedInt32Array()
	for t in cand:
		for j in 3:
			var v: = idx[t * 3 + j]
			if wid[v] >= 0:
				continue
			var p: = verts[v]
			var key: = Vector3i(roundi(p.x * 10000.0), roundi(p.y * 10000.0), roundi(p.z * 10000.0))
			var wv: Variant = weld.get(key)
			if wv == null:
				wv = parent.size()
				weld[key] = wv
				parent.append(int(wv))
			wid[v] = int(wv)
	for t in cand:
		var r0: = wid[idx[t * 3]]
		while parent[r0] != r0:
			parent[r0] = parent[parent[r0]]
			r0 = parent[r0]
		var r1: = wid[idx[t * 3 + 1]]
		while parent[r1] != r1:
			parent[r1] = parent[parent[r1]]
			r1 = parent[r1]
		if r1 != r0:
			parent[r1] = r0
		var r2: = wid[idx[t * 3 + 2]]
		while parent[r2] != r2:
			parent[r2] = parent[parent[r2]]
			r2 = parent[r2]
		if r2 != r0:
			parent[r2] = r0

	var pieces: = {}
	for t in cand:
		var r: = wid[idx[t * 3]]
		while parent[r] != r:
			r = parent[r]
		if not pieces.has(r):
			pieces[r] = []
		(pieces[r] as Array).append(t)


	var seeds: Array = []
	var rest: Array = []
	var hood: = PackedByteArray()
	hood.resize(nv)
	for r in pieces:
		var list: Array = pieces[r]
		var lo: = INF
		var hi: = - INF
		for t in list:
			for j in 3:
				var y: = verts[idx[t * 3 + j]].y
				lo = minf(lo, y)
				hi = maxf(hi, y)
		if list.size() >= HOOD_TRIS and lo < eye.y - HOOD_LOW * k:
			for t in list:
				for j in 3:
					hood[idx[t * 3 + j]] = 1
			continue
		if hi > eye.y + BROW * k:
			seeds.append(list)
		else:
			rest.append(list)
	var off: = PackedByteArray()
	off.resize(nv)
	var tris: = PackedInt32Array()
	var cell: = JOIN * k
	var near: = {}
	for list: Array in seeds:
		tris.append_array(PackedInt32Array(list))
		for t in list:
			for j in 3:
				var v: = idx[t * 3 + j]
				off[v] = 1
				var c: = Vector3i((verts[v] / cell).floor())
				if not near.has(c):
					near[c] = []
				(near[c] as Array).append(verts[v])
	var join2: = cell * cell
	for list: Array in rest:
		var touch: = false
		for t in list:
			for j in 3:
				var p: = verts[idx[t * 3 + j]]
				var c: = Vector3i((p / cell).floor())
				for dx in 3:
					for dy in 3:
						for dz in 3:
							var pts: Variant = near.get(c + Vector3i(dx - 1, dy - 1, dz - 1))
							if pts == null:
								continue
							for q: Vector3 in pts:
								if p.distance_squared_to(q) < join2:
									touch = true
									break
							if touch:
								break
						if touch:
							break
					if touch:
						break
				if touch:
					break
			if touch:
				break
		if touch:
			tris.append_array(PackedInt32Array(list))
			for t in list:
				for j in 3:
					off[idx[t * 3 + j]] = 1

	var lo2: = Vector2(INF, INF)
	var hi2: = Vector2( - INF, - INF)
	for v in nv:
		if off[v] == 1 and verts[v].y > eye.y + CROWN * k:
			lo2 = Vector2(minf(lo2.x, verts[v].x), minf(lo2.y, verts[v].z))
			hi2 = Vector2(maxf(hi2.x, verts[v].x), maxf(hi2.y, verts[v].z))
	if hi2.x - lo2.x < CROWN_SPAN.x * k or hi2.y - lo2.y < CROWN_SPAN.y * k:
		return {"has": false, "us": Time.get_ticks_usec() - t0}

	var top: Array = []
	for v in nv:
		if rigid[v] == 1 and off[v] == 0 and verts[v].y > eye.y + 0.02 * k\
		and (role[v] == ROLE_SKIN or role[v] == ROLE_HOOD or hood[v] == 1):
			top.append(Vector2(verts[v].y, v))
	if top.is_empty():
		return {"has": false, "us": Time.get_ticks_usec() - t0}
	top.sort_custom( func(x: Vector2, y: Vector2) -> bool: return x.x > y.x)
	var hooded: = 0
	var n_top: = mini(24, top.size())
	for i in n_top:
		var v: = int((top[i] as Vector2).y)
		if role[v] != ROLE_SKIN:
			hooded += 1
	var use_hood: = hooded * 2 > n_top
	var best: = -1
	var dists: = PackedFloat32Array()
	for e: Vector2 in top:
		var v: = int(e.y)
		if (role[v] != ROLE_SKIN) != use_hood:
			continue
		if best < 0:
			best = v
		dists.append(_skull_gap(verts[v], centre, rad))
	dists.sort()
	var gap: = dists[dists.size() / 2] - SCALP_IN * k
	var uv0: = uvs[best]
	if not use_hood:
		uv0.y -= SCALP_UP / size.y
	var srad: = rad + Vector3.ONE * gap
	var cut_y: = eye.y - SCALP_LOW * k
	var cap: = _scalp(centre, srad, cut_y)
	var cv: PackedVector3Array = cap[0]
	var cn: PackedVector3Array = cap[1]
	var ct: PackedFloat32Array = cap[2]
	var ci: PackedInt32Array = cap[3]
	var ncv: = cv.size()

	var bare: = []
	bare.resize(Mesh.ARRAY_MAX)
	var bv: = verts.duplicate()
	bv.append_array(cv)
	bare[Mesh.ARRAY_VERTEX] = bv
	var nrm: = PackedVector3Array()
	if a.normals is PackedVector3Array:
		nrm = a.normals
	if nrm.size() == nv:
		var bn: = nrm.duplicate()
		bn.append_array(cn)
		bare[Mesh.ARRAY_NORMAL] = bn
	var tan: = PackedFloat32Array()
	if a.tangents is PackedFloat32Array:
		tan = a.tangents
	if tan.size() == nv * 4:
		var bt: = tan.duplicate()
		bt.append_array(ct)
		bare[Mesh.ARRAY_TANGENT] = bt
	var cols: Variant = a.colors
	if cols is PackedColorArray and (cols as PackedColorArray).size() == nv:
		var bc: = (cols as PackedColorArray).duplicate()
		for i in ncv:
			bc.append(Color.WHITE)
		bare[Mesh.ARRAY_COLOR] = bc
	var bu: = uvs.duplicate()
	for i in ncv:
		bu.append(uv0)
	bare[Mesh.ARRAY_TEX_UV] = bu
	var bb: = bones.duplicate()
	var bw: = weights.duplicate()
	for i in ncv:
		for j in per:
			bb.append(hb if j == 0 else 0)
			bw.append(1.0 if j == 0 else 0.0)
	bare[Mesh.ARRAY_BONES] = bb
	bare[Mesh.ARRAY_WEIGHTS] = bw



	var taken: = PackedByteArray()
	taken.resize(ntri)
	var grew: = true
	while grew:
		grew = false
		for t in ntri:
			if taken[t] == 1:
				continue
			var i0: = idx[t * 3]
			var i1: = idx[t * 3 + 1]
			var i2: = idx[t * 3 + 2]
			if off[i0] == 1 or off[i1] == 1 or off[i2] == 1:
				taken[t] = 1
				off[i0] = 1
				off[i1] = 1
				off[i2] = 1
				grew = true
	tris = PackedInt32Array()
	for t in ntri:
		if taken[t] == 1:
			tris.append(t)
	var bi: = PackedInt32Array()
	for t in ntri:
		var i0: = idx[t * 3]
		var i1: = idx[t * 3 + 1]
		var i2: = idx[t * 3 + 2]
		if off[i0] == 1 or off[i1] == 1 or off[i2] == 1:
			continue
		bi.append(i0)
		bi.append(i1)
		bi.append(i2)
	for c in ci:
		bi.append(c + nv)
	bare[Mesh.ARRAY_INDEX] = bi

	var lods: = {}
	var src_lods: Array = a.lods
	for li in range(0, src_lods.size() - 1, 2):
		var raw: PackedByteArray = src_lods[li + 1]
		var li_idx: = _decode(raw, a.wide)
		var out: = PackedInt32Array()
		for t in li_idx.size() / 3:
			var i0: = li_idx[t * 3]
			var i1: = li_idx[t * 3 + 1]
			var i2: = li_idx[t * 3 + 2]
			if off[i0] == 1 or off[i1] == 1 or off[i2] == 1:
				continue
			out.append(i0)
			out.append(i1)
			out.append(i2)
		for c in ci:
			out.append(c + nv)
		lods[float(src_lods[li])] = out

	var bind: Transform3D = a.bind
	var remap: = PackedInt32Array()
	remap.resize(nv)
	remap.fill(-1)
	var hv: = PackedVector3Array()
	var hn: = PackedVector3Array()
	var ht: = PackedFloat32Array()
	var hu: = PackedVector2Array()
	var hi: = PackedInt32Array()
	var pivot: = Vector3.ZERO
	for t in tris:
		for j in 3:
			var v: = idx[t * 3 + j]
			if remap[v] < 0:
				remap[v] = hv.size()
				var p: = bind * verts[v]
				hv.append(p)
				pivot += p
	pivot /= float(maxi(hv.size(), 1))
	var dark: Vector2 = cells.dark / size
	var basis: = bind.basis.orthonormalized()
	var no_n: = nrm.size() != nv
	var has_t: = tan.size() == nv * 4

	var order: = PackedInt32Array()
	order.resize(hv.size())
	for v in nv:
		if remap[v] >= 0:
			order[remap[v]] = v
	for i in hv.size():
		var v: = order[i]
		hv[i] -= pivot
		hn.append(Vector3.UP if no_n else (basis * nrm[v]).normalized())
		var tv: = Vector3.RIGHT
		var tw: = 1.0
		if has_t:
			tv = (basis * Vector3(tan[v * 4], tan[v * 4 + 1], tan[v * 4 + 2])).normalized()
			tw = tan[v * 4 + 3]
		ht.append(tv.x)
		ht.append(tv.y)
		ht.append(tv.z)
		ht.append(tw)
		hu.append(uvs[v])
	var outer: = hv.size()
	for i in outer:
		hv.append(hv[i])
		hn.append( - hn[i])
		ht.append(ht[i * 4])
		ht.append(ht[i * 4 + 1])
		ht.append(ht[i * 4 + 2])
		ht.append( - ht[i * 4 + 3])
		hu.append(dark)
	for t in tris:
		var r0: = remap[idx[t * 3]]
		var r1: = remap[idx[t * 3 + 1]]
		var r2: = remap[idx[t * 3 + 2]]
		hi.append(r0)
		hi.append(r1)
		hi.append(r2)
		hi.append(r0 + outer)
		hi.append(r2 + outer)
		hi.append(r1 + outer)
	var helmet: = []
	helmet.resize(Mesh.ARRAY_MAX)
	helmet[Mesh.ARRAY_VERTEX] = hv
	helmet[Mesh.ARRAY_NORMAL] = hn
	helmet[Mesh.ARRAY_TANGENT] = ht
	helmet[Mesh.ARRAY_TEX_UV] = hu
	helmet[Mesh.ARRAY_INDEX] = hi

	var support: = PackedVector3Array()
	for dx in 3:
		for dy in 3:
			for dz in 3:
				var dir: = Vector3(dx - 1, dy - 1, dz - 1)
				if dir == Vector3.ZERO:
					continue
				var far: = - INF
				var at: = Vector3.ZERO
				for i in outer:
					var s: = hv[i].dot(dir)
					if s > far:
						far = s
						at = hv[i]
				support.append(at)

	var cloth: = []
	if not use_hood and cells.has("cloth"):
		var neck: = bind.affine_inverse().origin
		for kind in 3:
			var geo: = _cloth(kind, centre, rad, eye, k, Vector2(neck.x, neck.z))
			var gv: PackedVector3Array = geo[0]
			var gb: = PackedInt32Array()
			var gw: = PackedFloat32Array()
			for i in gv.size():
				for j in per:
					gb.append(hb if j == 0 else 0)
					gw.append(1.0 if j == 0 else 0.0)
			var uvs_k: = []
			for win: Rect2 in cells.cloth:
				uvs_k.append(_cloth_uv(gv, centre, rad, k, win, size))
			cloth.append([gv, geo[1], geo[2], gb, gw, geo[3], uvs_k])
	return {"has": true, "bare": bare, "lods": lods, "helmet": helmet, "pivot": pivot, 
		"support": support, "cut": tris.size(), "scalp": ci.size() / 3, 
		"centre": centre, "crown": centre.y + srad.y, "cloth": cloth, 
		"us": Time.get_ticks_usec() - t0}


static func _role(px: Vector2, cells: Dictionary) -> int:
	for r: Rect2 in cells.eye:
		if r.has_point(px):
			return ROLE_EYE
	for r: Rect2 in cells.skin:
		if r.has_point(px):
			return ROLE_SKIN
	for r: Rect2 in cells.hood:
		if r.has_point(px):
			return ROLE_HOOD
	for r: Rect2 in cells.mask:
		if r.has_point(px):
			return ROLE_MASK
	return ROLE_KIT




static func _skull_gap(p: Vector3, c: Vector3, r: Vector3) -> float:
	var d: = p - c
	var q: = d / r
	var ql: = q.length()
	if ql < 1e-06:
		return 0.0
	return (ql - 1.0) * d.length() / ql





static func _scalp(c: Vector3, r: Vector3, cut_y: float) -> Array:
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var t: = PackedFloat32Array()
	var ix: = PackedInt32Array()
	var phi_max: = acos(clampf((cut_y - c.y) / r.y, -1.0, 1.0))
	v.append(c + Vector3(0.0, r.y, 0.0))
	n.append(Vector3.UP)
	t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
	for i in range(1, SCALP_LAT + 1):
		var phi: = phi_max * float(i) / float(SCALP_LAT)
		for j in SCALP_LON:
			var th: = TAU * float(j) / float(SCALP_LON)
			var d: = Vector3(sin(phi) * sin(th), cos(phi), sin(phi) * cos(th))
			v.append(c + d * r)
			n.append((d / r).normalized())
			t.append_array(PackedFloat32Array([cos(th), 0.0, - sin(th), 1.0]))
	for j in SCALP_LON:
		_face(ix, v, n, 0, 1 + j, 1 + (j + 1) % SCALP_LON)
	for i in SCALP_LAT - 1:
		var r0: = 1 + i * SCALP_LON
		var r1: = r0 + SCALP_LON
		for j in SCALP_LON:
			var a: = r0 + j
			var b: = r0 + (j + 1) % SCALP_LON
			var cc: = r1 + j
			var dd: = r1 + (j + 1) % SCALP_LON
			_face(ix, v, n, a, b, dd)
			_face(ix, v, n, a, dd, cc)
	return [v, n, t, ix]







static func _cloth(kind: int, c: Vector3, rad: Vector3, eye: Vector3, k: float, 
		neck: Vector2) -> Array:
	var r: = rad + CLOTH_OUT * k
	var v: = PackedVector3Array()
	var n: = PackedVector3Array()
	var t: = PackedFloat32Array()
	var ix: = PackedInt32Array()
	v.append(c + Vector3(0.0, r.y, 0.0))
	n.append(Vector3.UP)
	t.append_array(PackedFloat32Array([1.0, 0.0, 0.0, 1.0]))
	for i in range(1, CLOTH_LAT + 1):
		for j in CLOTH_LON:
			var th: = TAU * float(j) / float(CLOTH_LON)
			var low: = eye.y - CLOTH_LOW * k
			if kind == CAP:
				low = eye.y + k * lerpf(CAP_RIM.x, CAP_RIM.y, 0.5 - 0.5 * cos(th))
			var phi: = acos(clampf((low - c.y) / r.y, -1.0, 1.0)) * float(i) / float(CLOTH_LAT)
			var d: = Vector3(sin(phi) * sin(th), cos(phi), sin(phi) * cos(th))
			v.append(c + d * r)
			n.append((d / r).normalized())
			t.append_array(PackedFloat32Array([cos(th), 0.0, - sin(th), 1.0]))
	var face: = Vector3(c.x, eye.y - FACE_C * k, 0.0)
	var open: = kind != CAP
	for j in CLOTH_LON:
		_cloth_face(ix, v, n, 0, 1 + j, 1 + (j + 1) % CLOTH_LON, open, face, c, k)
	for i in CLOTH_LAT - 1:
		var r0: = 1 + i * CLOTH_LON
		var r1: = r0 + CLOTH_LON
		for j in CLOTH_LON:
			var a: = r0 + j
			var b: = r0 + (j + 1) % CLOTH_LON
			_cloth_face(ix, v, n, a, b, r1 + (j + 1) % CLOTH_LON, open, face, c, k)
			_cloth_face(ix, v, n, a, r1 + (j + 1) % CLOTH_LON, r1 + j, open, face, c, k)
	if kind == GAITER:


		var base: = v.size()
		var seg: = 24
		for ring in 3:
			var y: = eye.y + k * lerpf(GAITER_Y.x, GAITER_Y.y, float(ring) * 0.5)
			var bulge: = 1.06 if ring == 1 else 1.0
			for j in seg:
				var th: = TAU * float(j) / float(seg)
				var d: = Vector3(sin(th), 0.0, cos(th))
				v.append(Vector3(neck.x + d.x * GAITER_R.x * k * bulge, y, neck.y + d.z * GAITER_R.y * k * bulge))
				n.append(d)
				t.append_array(PackedFloat32Array([cos(th), 0.0, - sin(th), 1.0]))
		for ring in 2:
			for j in seg:
				var a: = base + ring * seg + j
				var b: = base + ring * seg + (j + 1) % seg
				var cc: = a + seg
				var dd: = b + seg
				_face(ix, v, n, a, b, dd)
				_face(ix, v, n, a, dd, cc)
	return [v, n, t, ix]




static func _cloth_face(ix: PackedInt32Array, v: PackedVector3Array, n: PackedVector3Array, 
		a: int, b: int, cc: int, open: bool, face: Vector3, c: Vector3, k: float) -> void :
	if open:
		var q: = (v[a] + v[b] + v[cc]) / 3.0
		if q.z - c.z > 0.02 * k:
			var e: = Vector2((q.x - face.x) / (FACE_R.x * k), (q.y - face.y) / (FACE_R.y * k))
			if e.length_squared() < 1.0:
				return
	_face(ix, v, n, a, b, cc)




static func _cloth_uv(v: PackedVector3Array, c: Vector3, rad: Vector3, k: float, 
		win: Rect2, size: Vector2) -> PackedVector2Array:
	var out: = PackedVector2Array()
	out.resize(v.size())
	for i in v.size():
		var p: = v[i]
		var u: = absf(atan2(p.x - c.x, p.z - c.z)) / PI
		var w: = clampf((c.y + rad.y + 0.012 * k - p.y) / (0.3 * k), 0.0, 1.0)
		out[i] = (win.position + Vector2(u, w) * win.size) / size
	return out




static func _face(ix: PackedInt32Array, v: PackedVector3Array, n: PackedVector3Array, 
		a: int, b: int, c: int) -> void :
	var rh: = (v[b] - v[a]).cross(v[c] - v[a])
	if rh.dot(n[a] + n[b] + n[c]) > 0.0:
		ix.append_array(PackedInt32Array([a, c, b]))
	else:
		ix.append_array(PackedInt32Array([a, b, c]))



static func _decode(raw: PackedByteArray, wide: bool) -> PackedInt32Array:
	if wide:
		return raw.to_int32_array()
	var b: = raw
	if b.size() % 4 != 0:
		b = raw.duplicate()
		b.append(0)
		b.append(0)
	var pairs: = b.to_int32_array()
	var out: = PackedInt32Array()
	out.resize(raw.size() / 2)
	for i in pairs.size():
		var p: = pairs[i]
		var lo: = i * 2
		out[lo] = p & 65535
		if lo + 1 < out.size():
			out[lo + 1] = (p >> 16) & 65535
	return out





class Drop:
	extends Node3D
	var kit = null

	var size_k: = 1.0
	var mesh: MeshInstance3D = null
	var vel: = Vector3.ZERO
	var spin: = Vector3.ZERO
	var g: = 20.0

	var floor_y: = - INF
	var resting: = false
	var _air: = 0.0
	var _settle: = -1.0
	var _from_q: = Quaternion.IDENTITY
	var _to_q: = Quaternion.IDENTITY
	var _from_p: = Vector3.ZERO
	var _to_p: = Vector3.ZERO
	var _rock_axis: = Vector3.RIGHT
	var _rock_amp: = 0.0
	var _shoves: = 0
	var _bounces: = 0
	var _on: Node = null
	var _counted: = false

	static var flying: = 0
	var _q: = PhysicsRayQueryParameters3D.new()

	func launch(v: Vector3, w: Vector3, gravity: float, low: float) -> void :
		vel = v
		spin = w
		g = maxf(gravity, 1.0)
		floor_y = low
		_q.collision_mask = Soldier.LAYER_WORLD | Soldier.LAYER_ROOF
		_q.collide_with_areas = false
		_q.collide_with_bodies = true
		flying += 1
		_counted = true
		set_physics_process(true)


	func put_down() -> void :
		_q.from = global_position + Vector3.UP * 0.5
		_q.to = Vector3(global_position.x, floor_y, global_position.z)
		var under: = get_world_3d().direct_space_state.intersect_ray(_q)
		var y: = floor_y if under.is_empty() else float((under.position as Vector3).y)
		_begin_settle(Vector3(global_position.x, y, global_position.z), 
			under.get("collider") as Node if not under.is_empty() else null)

	func _uncount() -> void :
		if _counted:
			_counted = false
			flying = maxi(flying - 1, 0)

	func _exit_tree() -> void :
		_uncount()


	func lie_still() -> void :
		resting = true
		set_physics_process(false)

	func _physics_process(delta: float) -> void :
		if resting:
			set_physics_process(false)
			return
		if _settle >= 0.0:
			_settle_step(delta)
			return
		_air += delta
		vel.y -= g * delta
		var step: = vel * delta
		var at: = global_position
		_q.from = at
		_q.to = at + step + step.normalized() * RADIUS
		var hit: = get_world_3d().direct_space_state.intersect_ray(_q)
		if hit.is_empty():
			global_position = at + step
			_turn(delta)
			if global_position.y < floor_y or _air > AIR_MAX:


				_q.from = global_position + Vector3.UP * 4.0
				_q.to = Vector3(global_position.x, floor_y, global_position.z)
				var under: = get_world_3d().direct_space_state.intersect_ray(_q)
				var y: = floor_y if under.is_empty() else float((under.position as Vector3).y)
				global_position.y = maxf(global_position.y, y)
				_begin_settle(Vector3(global_position.x, y, global_position.z), null)
			return


		var n: Vector3 = hit.normal
		global_position = (hit.position as Vector3) + n * RADIUS
		var into: = n * vel.dot(n)
		var along: = vel - into
		vel = along * TANGENT_KEEP - into * RESTITUTION
		spin = spin * 0.5 + n.cross(along) / RADIUS * 0.25
		_bounces += 1
		if n.y > 0.6 and (vel.length() < REST_SPEED or _bounces >= BOUNCES):
			var on: Object = hit.get("collider")


			if on != null and not (on is StaticBody3D) and _shoves < 3:
				_shoves += 1
				var out: = global_position - (on as Node3D).global_position\
				if on is Node3D else Vector3.RIGHT
				out.y = 0.0
				vel = out.normalized() * 2.2 + Vector3.UP * 1.2
				return
			_begin_settle(hit.position, on as Node)

	func _turn(delta: float) -> void :
		var a: = spin.length()
		if a > 0.0001:
			global_basis = Basis(spin / a, a * delta) * global_basis



	func _begin_settle(at: Vector3, on: Node) -> void :
		var deal: = absi(hash(str(get_instance_id()) + ":lie"))
		var pick: = _d(deal, 0)
		var yaw: = Basis(Vector3.UP, TAU * _d(deal, 1))
		var lie: = Basis.IDENTITY
		_rock_amp = 0.0
		if pick < 0.4:
			var tilt: = Basis(Vector3.RIGHT, deg_to_rad(lerpf(8.0, 22.0, _d(deal, 2))))
			lie = yaw * tilt * Basis(Vector3.RIGHT, PI)
			_rock_amp = deg_to_rad(10.0)
			_rock_axis = yaw * Vector3.RIGHT
		elif pick < 0.8:
			lie = yaw * Basis(Vector3.FORWARD, deg_to_rad(lerpf(-5.0, 5.0, _d(deal, 2))))
		else:
			lie = yaw * Basis(Vector3.FORWARD, deg_to_rad(lerpf(70.0, 85.0, _d(deal, 2))\
			* (1.0 if _d(deal, 3) < 0.5 else -1.0)))
		var low: = 0.0
		if kit != null:
			low = INF
			for p: Vector3 in kit.support:
				low = minf(low, (lie * p).y)
			low *= size_k
		_from_q = global_basis.get_rotation_quaternion()
		_to_q = lie.get_rotation_quaternion()
		_from_p = global_position
		_to_p = Vector3(global_position.x, at.y - low, global_position.z)
		_settle = 0.0
		_on = on
		_uncount()
		if on != null and is_instance_valid(on) and not on.tree_exiting.is_connected(_support_gone):
			on.tree_exiting.connect(_support_gone, CONNECT_ONE_SHOT)

	func _settle_step(delta: float) -> void :
		_settle += delta
		var u: = clampf(_settle / SETTLE, 0.0, 1.0)
		var e: = 1.0 - pow(1.0 - u, 3.0)
		var q: = _from_q.slerp(_to_q, e)
		var rock: = _settle - SETTLE
		if rock > 0.0 and _rock_amp > 0.0:
			var fade: = 1.0 - clampf(rock / ROCK, 0.0, 1.0)
			q = Quaternion(_rock_axis, _rock_amp * fade * fade * sin(rock * 17.0)) * q
		global_transform = Transform3D(Basis(q), _from_p.lerp(_to_p, e))
		if u >= 1.0 and (_rock_amp <= 0.0 or rock >= ROCK):
			resting = true
			set_physics_process(false)
			_uncount()


	static func _d(deal: int, k: int) -> float:
		return float(absi(hash(deal + k * 7919)) % 100000) / 100000.0


	func _support_gone() -> void :
		if not is_inside_tree():
			return
		resting = false
		_settle = -1.0
		_air = 0.0
		vel = Vector3.ZERO
		_on = null
		if not _counted:
			flying += 1
			_counted = true
		set_physics_process(true)
