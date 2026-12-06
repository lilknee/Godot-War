class_name HurtLife
extends RefCounted



































const HURT_POSE: = preload("res://scripts/units/hurt_pose.gd")


const FLAT: = 0.12


const LONG: = 0.24

const PELVIS_UP: = 0.42

const LOOK_Y: = 0.22

const AGAIN: = 1.5

const CAPTURE_AGAIN: = 0.2

const REFUSED_MOVE: = 0.3

const SCAN: = 2

static var fast: bool = UserArgs.args.has("--hurtfast")
static var log_on: bool = UserArgs.args.has("--hurtlog")
static var stats: = {"noted": 0, "begun": 0, "refused": 0, "acts": 0, "let_go": 0, "spliced": 0, "asked": 0, 
	"adopted": 0}
static var why: = {}



static var _due: Array = []
static var _noted: = {}
static var _refused: = {}
static var _scan: = 0


static func reset() -> void :
	_due.clear()
	_noted.clear()
	_refused.clear()
	_scan = 0




static func note(s: Soldier, after: = 0.0, _tries: = 0) -> void :
	if not HurtTake.enabled or s == null or s.game == null:
		return
	var id: = s.get_instance_id()
	if _noted.has(id):
		return
	_noted[id] = true
	var now = s.game.get(&"sim_time")
	_due.append([s, (float(now) if now != null else 0.0) + after])
	TickCrew.stat(stats, "noted")



static func pump(game) -> bool:
	if not HurtTake.enabled or not HurtTake.ready():
		return false

	var men: Array = game.soldiers
	var n: = men.size()
	for k in mini(SCAN, n):
		_scan = (_scan + 1) % n
		var one = men[_scan]
		if not is_instance_valid(one):
			continue
		var m: Soldier = one
		if not m.downed or m.dead or m.game == null:
			continue
		var id: = m.get_instance_id()
		if _noted.has(id) or (m.hurt_body != null and m.hurt_body.active()):
			continue
		var was = _refused.get(id)
		if was != null and (was as Vector3).distance_squared_to(m.global_position) < REFUSED_MOVE * REFUSED_MOVE:
			continue
		note(m, 0.3)
	if _due.is_empty():
		return false
	var now: float = game.sim_time
	var did: = false
	var i: = 0
	while i < _due.size():
		var e: Array = _due[i]


		var who = e[0]
		if not is_instance_valid(who):
			_due.remove_at(i)
			continue
		var s: Soldier = who
		if s.dead or not s.downed:
			_due.remove_at(i)
			_noted.erase(s.get_instance_id())
			if s.hurt_body != null:
				s.hurt_body.drop_capture()
			continue
		if float(e[1]) > now:
			i += 1
			continue
		_due.remove_at(i)
		_noted.erase(s.get_instance_id())
		_consider(s, now)
		did = true

		break
	return did


static func _again(s: Soldier, after: float) -> void :
	note(s, after)


static func _consider(s: Soldier, now: float, _tries: = 0) -> void :
	var p: = s._pose
	if p == null or s._tree == null or not HurtTake.enabled or not HurtTake.ready():
		return
	var b: HurtBody = s.hurt_body
	if b != null and b.active():
		return

	if s.rig_posed or _held(s) or s.shot_fall != Soldier.ShotFall.NONE:
		if b != null:
			b.drop_capture()
		_again(s, AGAIN)
		return
	if not s.lying_in_lie():

		if not _at_rest(s):
			if b != null:
				b.drop_capture()
			_again(s, AGAIN)
			return
		if b == null:
			b = HurtBody.new().setup(s)
			s.hurt_body = b
		var made = b.made
		if not (b.made_ready and b.made_at.distance_squared_to(s.global_position) < 0.0001
				and BodyFall.adopt_lie(s, made)):
			if not b.capture_due:
				b.ask_capture()
				TickCrew.stat(stats, "asked")
			_again(s, CAPTURE_AGAIN)
			return
		b.drop_capture()
		TickCrew.stat(stats, "adopted")
		if log_on:
			print("[hurt] %s was laid down by no rig: how he lies is his lie now" % s.name)

	if p.lie_clip == null or p.lie_w < 0.999:
		_again(s, AGAIN)
		return
	if b == null:
		b = HurtBody.new().setup(s)
	var got: Array = _place(s, b)
	if got.is_empty():
		_refused[s.get_instance_id()] = s.global_position
		return
	if not b.begin(got[0], bool(got[1])):
		_refuse(s, "his tree would not take it")
		_refused[s.get_instance_id()] = s.global_position
		return
	s.hurt_body = b
	_refused.erase(s.get_instance_id())
	TickCrew.stat(stats, "begun")
	if log_on:
		print("[hurt] %s lies on ground the takes can lie on: turns over in %.1f s (rest %s) %s" % [s.name, 
			b.until, b.rest.key, b._clock()])




static func _at_rest(s: Soldier) -> bool:
	var p: = s._pose
	var f = s.body_fall
	if f != null and f.phase != BodyFall.Phase.NONE:
		return false



	if TumbleLand.seat_stands and s.tumble_land != null and absf(float(s.tumble_land.lifted)) > 0.002:
		return false
	var dm = s._tree.get(&"parameters/dmix/blend_amount")
	return dm != null and float(dm) >= 0.999 and s.downed_blend >= 0.999 and p.downed >= 0.999\
	and p.airborne <= 0.002 and p.ragdoll <= 0.002 and p.crawl <= 0.002 and p.crawl_roll <= 0.002\
	and p.tow_upper <= 0.002 and p.on_bed <= 0.002 and p.cpr <= 0.002 and p.pistol <= 0.002\
	and p._snap_w <= 0.002 and not p._snap_want and s.velocity.length_squared() < 0.01


static func _held(s: Soldier) -> bool:


	return s.being_dragged or s.rescue_holder != null or s.on_stretcher != null\
	or s.rag_hold != Soldier.RagHold.NONE or s.crawling or s.crawl_blend > 0.0 or s.revive_due\
	or s.blast_state != Soldier.Blast.NONE or s.rope_by != null or s.rope_w > 0.0 or s.rope_grab_t >= 0.0\
	or (s.scoot_body != null and s.scoot_body.has_him())


static func _refuse(s: Soldier, reason: String) -> void :
	TickCrew.stat(stats, "refused")
	why[reason] = int(why.get(reason, 0)) + 1
	if log_on:
		print("[hurt] %s keeps the pose he fell in, and lies still: %s" % [s.name, reason])




static func _place(s: Soldier, b: HurtBody) -> Array:
	var lie = s.body_fall.lie
	var skel: = s.skeleton()
	if lie == null or skel == null or s._fall == null:
		_refuse(s, "no lie")
		return []
	var hips: = skel.find_bone("Hips")
	var chest: = skel.find_bone("UpperChest")
	if hips < 0 or chest < 0 or lie.rel.size() <= maxi(hips, chest):
		return []
	var rest: HurtTake.Row = b.rest
	var g_m: = s.global_transform
	var lp: Vector3 = (lie.rel[hips] as Transform3D).origin
	var lc: Vector3 = (lie.rel[chest] as Transform3D).origin
	var dir: = Vector3(lc.x - lp.x, 0.0, lc.z - lp.z)
	if dir.length() < LONG:
		_refuse(s, "sat up or folded (%.2f m long on the ground)" % dir.length())
		return []
	dir = dir.normalized()
	var space: = s.get_world_3d().direct_space_state
	var lpw: Vector3 = g_m * lp
	var gy = _ground(space, lpw)
	if gy == null:
		_refuse(s, "no ground under him")
		return []
	if lpw.y - float(gy) > PELVIS_UP:
		_refuse(s, "lies on something (pelvis %.2f m up)" % (lpw.y - float(gy)))
		return []

	var s0: Transform3D = s._fall.transform.affine_inverse() * g_m.affine_inverse() * skel.global_transform
	var tdir: Vector3 = s0.basis * rest.chest_rel
	tdir.y = 0.0
	if tdir.length_squared() < 1e-06:
		return []
	tdir = tdir.normalized()
	var turn: = Basis(Vector3.UP, atan2(tdir.cross(dir).y, tdir.dot(dir)))
	var tp: Vector3 = s0 * rest.hips0
	var gy_m: float = (g_m.affine_inverse() * Vector3(lpw.x, float(gy), lpw.z)).y
	var target: = Vector3(lp.x, gy_m + s0.basis.get_scale().y * rest.hips0.y, lp.z)
	var place: = Transform3D(turn, target - turn * tp) * s0

	var front: Vector3 = ((lie.rel[hips] as Transform3D).basis * skel.get_bone_global_rest(hips).basis.inverse()) * SoldierPose.FWD
	var face_up: bool = front.normalized().y > 0.25

	var from: = Vector3(lpw.x, float(gy) + LOOK_Y, lpw.z)
	for rel in [rest.head_rel, rest.foot_rel[0], rest.foot_rel[1]]:
		var q: Vector3 = g_m * (place * (rest.hips0 + (rel as Vector3)))
		var qy = _ground(space, Vector3(q.x, float(gy) + 0.3, q.z))
		if qy == null or absf(float(qy) - float(gy)) > FLAT:
			_refuse(s, "the ground is not flat under him" if qy != null else "no ground under his length")
			return []
		var to: = Vector3(q.x, float(gy) + LOOK_Y, q.z)
		var hit: = space.intersect_ray(PhysicsRayQueryParameters3D.create(from, to, Soldier.LAYER_WORLD))
		if not hit.is_empty():
			_refuse(s, "something solid along his length")
			return []
	return [place, face_up]



static func _ground(space: PhysicsDirectSpaceState3D, at: Vector3):
	var hit: = space.intersect_ray(PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.6, 
		at + Vector3.DOWN * 1.2, Soldier.LAYER_WORLD))
	if hit.is_empty():
		return null
	return (hit.position as Vector3).y
