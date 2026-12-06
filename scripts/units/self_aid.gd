class_name SelfAid
extends RefCounted













































































enum Act{NONE, DRESS, TQ}

static var enabled: = not UserArgs.args.has("--noselfaid")
static var tq_on: = enabled and not UserArgs.args.has("--notourniquet")
static var tq_always: = UserArgs.args.has("--tqtest")


static var log_on: = UserArgs.args.has("--aidlog")
static var stats: = {"sites": 0, "dress": 0, "dressed": 0, "tq": 0, "tied": 0, "cut": 0}


func _log(what: String) -> void :
	if log_on and not man.net_puppet:
		print("[aid] %.1fs %s %s" % [Blood.clock(), man.name, what])





const LIMB_BONES: Array[String] = ["LeftUpperArm", "LeftLowerArm", "RightUpperArm", 
	"RightLowerArm", "LeftUpperLeg", "LeftLowerLeg", "RightUpperLeg", "RightLowerLeg"]
const LIMB_CHILD: Array[String] = ["LeftLowerArm", "LeftHand", "RightLowerArm", 
	"RightHand", "LeftLowerLeg", "LeftFoot", "RightLowerLeg", "RightFoot"]
const UPPER_ARM: = 0
const FOREARM: = 1
const THIGH: = 2
const SHIN: = 3
const LIMB_KIND: Array[int] = [UPPER_ARM, FOREARM, UPPER_ARM, FOREARM, THIGH, SHIN, THIGH, SHIN]


const LIMB_R: Array[float] = [0.062, 0.05, 0.062, 0.05, 0.092, 0.068, 0.092, 0.068]

const BLOOD_ROW: = 6





const GIRTH_PATH: = "res://Assets/Medic/limb_girth.json"
const GIRTH_AT: Array[float] = [0.1, 0.25, 0.4, 0.55, 0.7, 0.85]
const GIRTH_SECTORS: = 16
static var _girth: = {}
static var _girth_read: = false
static var _girth_cache: = {}







const D_REACH: = 0.4
const D_DRAW: = 0.95
const D_TEAR: = 1.45
const D_TORN: = 2.05
const D_PAD: = 2.45
const D_WRAP: = 3.1
const D_TURN: = 1.15
const D_TURNS: = 3.0
const D_BAR: = D_WRAP + D_TURN * D_TURNS
const D_BAR_LEN: = 0.75
const D_TURNS2: = 1.0
const D_WRAP2: = D_BAR + D_BAR_LEN
const D_TUCK: = D_WRAP2 + D_TURN * D_TURNS2
const D_TUCK_LEN: = 0.85
const D_PRESS: = D_TUCK + D_TUCK_LEN
const D_PRESS_LEN: = 0.6
const D_END: = D_PRESS + D_PRESS_LEN

const D_GLANCES: Array[Vector2] = [Vector2(2.1, 2.75), Vector2(4.95, 5.45)]




const BAR_TURN: = 0.12
const STRIP_TURNS: = D_TURNS + BAR_TURN + D_TURNS2



const BAND_W: = 0.1
const DRIFT: = 0.013
const LAYER: = 0.0017
const PAD: = Vector3(0.085, 0.011, 0.095)
const ROLL_R: = 0.024
const ROLL_OUT: = 0.046
const HOVER: = 0.068


const LAG: = 0.42






const T_REACH: = 0.35
const T_DRAW: = 0.85
const T_ROUTE: = 1.45
const T_ROUTE_LEN: = 1.25
const T_PULL: = T_ROUTE + T_ROUTE_LEN
const T_PULL_LEN: = 0.7
const T_WRAP: = T_PULL + T_PULL_LEN
const T_WRAP_LEN: = 0.75
const T_TWIST: = T_WRAP + T_WRAP_LEN
const T_TWIST_LEN: = 0.85
const T_TWISTS: = 3
const T_LOCK: = T_TWIST + T_TWIST_LEN * float(T_TWISTS)
const T_LOCK_LEN: = 0.7
const T_SETTLE: = T_LOCK + T_LOCK_LEN
const T_END: = T_SETTLE + 0.85



const TQ_ALONG: = 0.15
const TQ_START: = 0.62



const STRAP_W: = 0.038
const STRAP_T: = 0.0045
const STRAP_SLACK: = 1.16
const ROD: = Vector3(0.012, 0.11, 0.012)
const CLIP: = Vector3(0.03, 0.012, 0.022)
const TAB: = Vector3(0.022, 0.007, 0.03)

const LABEL: = Vector3(0.026, 0.004, 0.034)



const TQ_SIT: = Vector2(2.85, 4.15)





const DRESS_AFTER: = Vector2(1.4, 3.2)



const START_CLEAR: = 24.0
const BREAK_CLEAR: = 13.0

const TQ_CHANCE: = 0.6


const RATE: = Vector2(0.88, 1.12)


const MAX_SITES: = 4
const SAME_WOUND: = 0.16




const RETRY: = 6.0



class Site extends RefCounted:
	var limb: = -1


	var along: = 0.5
	var ang: = 0.0
	var t: = 0.0

	var dressed: = 0.0
	var seeping: = false
	var frame: Node3D = null
	var band: MeshInstance3D = null
	var pad: MeshInstance3D = null


const WOUND_STAY: = preload("res://scripts/units/wound_stay.gd")




const AID_TAKE: = preload("res://scripts/units/aid_take.gd")
var take_plan: AID_TAKE.Plan = null

var man: Soldier
var sites: Array[Site] = []



var hurts: Array = []
var hurt_count: = 0

var tq_limb: = -1
var tq_done: = 0.0

var ver: = 0
var sent_ver: = -1





var roll_arm: = 1
var hurt_arm: = -1
var kneel_side: = 0.0
var rate: = 1.0
var seed: = 0.0
var _began_act: = Act.NONE
var _began_site: = -1

var _draw_site: = -1


var _rside: = 0.0

var _pending: Array = []
var _waiting: = false

var cut_at: = - INF



var _roll: MeshInstance3D = null
var _ribbon: MeshInstance3D = null
var _packet: MeshInstance3D = null
var _bundle: MeshInstance3D = null
var _tq_frame: Node3D = null
var _tq_strap: MeshInstance3D = null
var _tq_rod: MeshInstance3D = null
var _tq_bits: Array[MeshInstance3D] = []

static var _all: Array[WeakRef] = []
static var _mats: = {}
static var _rng: = RandomNumberGenerator.new()
const DRESSING_SHADER: = preload("res://shaders/dressing.gdshader")
const CLOTH: = Color(0.86, 0.84, 0.78)


func _init(s: Soldier) -> void :
	man = s



static func of(s: Soldier) -> SelfAid:
	if s.aid == null:
		var a: = SelfAid.new(s)
		s.aid = a
		if _all.size() >= 512:
			_all = _all.filter( func(w: WeakRef) -> bool: return w.get_ref() != null)
		_all.append(weakref(a))
	return s.aid



static func live() -> Array[SelfAid]:
	var out: Array[SelfAid] = []
	for w in _all:
		var a: = w.get_ref() as SelfAid
		if a != null and is_instance_valid(a.man):
			out.append(a)
	return out






static func hit(s: Soldier, at: Vector3, dir: Vector3) -> void :
	if not enabled or s == null or s.dead or s.net_puppet:
		return

	if SandboxTest.on and SandboxTest.guarded(s):
		return
	of(s)._queue(at, dir)




static func blast(s: Soldier, from: Vector3) -> void :
	if not enabled or s == null or s.dead or s.net_puppet:
		return
	if SandboxTest.on and SandboxTest.guarded(s):
		return
	var away: = s.global_position - from
	away.y = 0.0
	away = away.normalized() if away.length_squared() > 0.0001 else Vector3.FORWARD
	var side: = Vector3( - away.z, 0.0, away.x)
	var at: = s.global_position + Vector3.UP * _rng.randf_range(0.3, 1.4)\
	+ side * _rng.randf_range(-0.2, 0.2) - away * 0.14
	var dir: = (away + Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf_range(-0.2, 0.3), 
		_rng.randf_range(-0.2, 0.2))).normalized()
	of(s)._queue(at, dir)


func _queue(at: Vector3, dir: Vector3) -> void :
	if _pending.size() >= 4:
		_pending.pop_front()
	_pending.append([at, dir.normalized() if dir.length_squared() > 1e-08 else Vector3.FORWARD, 
		Blood.clock()])
	var skel: = man.skeleton()



	if skel != null and WOUND_STAY.enabled and not man._anim_on:
		resolve_now()
		return
	if skel != null and not _waiting:
		_waiting = true

		man.pose_watchers += 1
		skel.skeleton_updated.connect(_on_skeleton_updated, CONNECT_ONE_SHOT)


func _on_skeleton_updated() -> void :
	_waiting = false
	if is_instance_valid(man):
		man.pose_watchers = maxi(0, man.pose_watchers - 1)
	resolve_now()




func resolve_now() -> void :
	if _pending.is_empty() or not is_instance_valid(man):
		return
	var skel: = man.skeleton()
	if skel == null:
		return
	for h: Array in _pending:
		_resolve(skel, h)
	_pending.clear()


func _resolve(skel: Skeleton3D, h: Array) -> void :
	var g: = skel.global_transform
	var sw: = g.basis.get_scale().x
	if sw <= 1e-06:
		return
	var inv: = g.affine_inverse()
	var p: Vector3 = inv * (h[0] as Vector3)
	var d: Vector3 = (inv.basis * (h[1] as Vector3)).normalized()
	var best: = -1
	var best_s: = INF
	var ba: = Vector3.ZERO
	var bb: = Vector3.ZERO
	for i in BloodBody.LIMBS.size():
		var row: Array = BloodBody.LIMBS[i]
		var bi: = _bone(skel, row[0])
		if bi < 0:
			continue
		var pa: = skel.get_bone_global_pose(bi)
		var b: Vector3
		if String(row[1]) == "":
			b = pa.origin + pa.basis.y.normalized() * (0.2 / sw)
		else:
			var ci: = _bone(skel, row[1])
			if ci < 0:
				continue
			b = skel.get_bone_global_pose(ci).origin
		var cp: = Geometry3D.get_closest_point_to_segment(p, pa.origin, b)
		var sc: = p.distance_to(cp) - float(row[2]) / sw
		if sc < best_s:
			best_s = sc
			best = i
			ba = pa.origin
			bb = b


	if best >= 0 and WOUND_STAY.enabled:
		_keep_hurt(skel, best, p, d, ba, bb, float(BloodBody.LIMBS[best][2]) / sw, 
			2.0 / sw, float(h[2]))
	var limb: = best - BLOOD_ROW

	if best < 0 or limb < 0 or limb >= LIMB_BONES.size():
		return
	var span: = bb - ba
	var len: = span.length()
	if len < 0.0001:
		return
	var ax: = span / len


	var lp: = Geometry3D.get_closest_points_between_segments(p - d * (2.0 / sw), 
		p + d * (2.0 / sw), ba, bb)
	var on_line: Vector3 = lp[0]
	var on_axis: Vector3 = lp[1]
	var off: = on_line - on_axis
	off -= ax * off.dot(ax)
	var back: = - (d - ax * d.dot(ax))
	var r: = LIMB_R[limb]
	var dist: = off.length()
	var entry: = off
	if back.length_squared() > 1e-06 and dist < r:
		entry = off + back.normalized() * sqrt(maxf(r * r - dist * dist, 0.0))
	if entry.length_squared() < 1e-08:
		entry = back if back.length_squared() > 1e-08 else Vector3.UP - ax * ax.y
	var bi2: = _bone(skel, LIMB_BONES[limb])
	var ci2: = _bone(skel, LIMB_CHILD[limb])
	if bi2 < 0 or ci2 < 0:
		return
	var basis: = skel.get_bone_global_pose(bi2).basis.orthonormalized()
	var local: = basis.inverse() * entry.normalized()
	var fr: = limb_frame(skel.get_bone_rest(ci2).origin)
	var ang: = atan2(local.dot(fr[1]), local.dot(fr[0]))
	var along: = clampf((on_axis - ba).dot(ax) / len, 0.0, 1.0)
	_add(limb, along, ang, float(h[2]))







func _keep_hurt(skel: Skeleton3D, row: int, p: Vector3, d: Vector3, ba: Vector3, 
		bb: Vector3, r: float, reach: float, t: float) -> void :
	var bi: = _bone(skel, String(BloodBody.LIMBS[row][0]))
	var span: = bb - ba
	var len: = span.length()
	if bi < 0 or len < 0.0001:
		return
	var ax: = span / len
	var lp: = Geometry3D.get_closest_points_between_segments(p - d * reach, p + d * reach, 
		ba, bb)
	var on_axis: Vector3 = lp[1]
	var off: Vector3 = (lp[0] as Vector3) - on_axis
	off -= ax * off.dot(ax)
	var back: = - (d - ax * d.dot(ax))
	var dist: = off.length()
	var e: = off
	if back.length_squared() > 1e-06 and dist < r:
		e = off + back.normalized() * sqrt(maxf(r * r - dist * dist, 0.0))
	if e.length_squared() < 1e-08:
		e = back if back.length_squared() > 1e-08 else Vector3.UP - ax * ax.y
	var out: = e.normalized()
	var bp: = skel.get_bone_global_pose(bi)
	WOUND_STAY.hurt(man, self, row, bp.affine_inverse() * (on_axis + out * r), 
		(bp.basis.inverse() * out).normalized(), t)



func add_hurt(row: int, local: Vector3, out: Vector3, t: float) -> RefCounted:
	var h = WOUND_STAY.Hurt.new()
	h.n = hurt_count
	hurt_count += 1
	h.row = row
	h.local = local
	h.out = out
	h.t = t
	h.hold = WOUND_STAY.hold_of(String(man.name), h.n)
	hurts.append(h)
	while hurts.size() > WOUND_STAY.KEEP:
		hurts.pop_front()
	ver += 1
	return h




func put_hurt(n: int, row: int, local: Vector3, out: Vector3, age: float, hold: float) -> void :
	if row < 0 or row >= BloodBody.LIMBS.size():
		return
	for o in hurts:
		if o.n == n:
			return
	var h = WOUND_STAY.Hurt.new()
	h.n = n
	h.row = row
	h.local = local
	h.out = out
	h.t = Blood.clock() - maxf(0.0, age)
	h.hold = hold
	hurts.append(h)
	hurts.sort_custom( func(a, b) -> bool: return a.n < b.n)
	while hurts.size() > WOUND_STAY.KEEP:
		hurts.pop_front()
	hurt_count = maxi(hurt_count, n + 1)




func undressed_row(row: int) -> bool:
	var limb: = row - BLOOD_ROW
	for s in sites:
		if s.limb == limb and s.dressed < 0.98:
			return true
	return false



func undressed_arm(side: int) -> bool:
	for s in sites:
		if s.dressed < 0.98 and (s.limb == side * 2 or s.limb == side * 2 + 1):
			return true
	return false




func undressed_leg() -> int:
	for i in range(sites.size() - 1, -1, -1):
		var s: = sites[i]
		if s.limb >= 4 and s.limb <= 7 and s.dressed < 0.98:
			return 0 if s.limb < 6 else 1
	return -1


func _add(limb: int, along: float, ang: float, t: float) -> void :

	var at: = clampf(along, 0.22, 0.8)
	for s in sites:
		if s.limb == limb and absf(s.along - at) < SAME_WOUND:
			return
	if sites.size() >= MAX_SITES:
		return
	var s: = Site.new()
	s.limb = limb
	s.along = at
	s.ang = ang
	s.t = t
	sites.append(s)
	ver += 1
	TickCrew.count(stats, "sites")
	_log("wound %s at %.2f, %.0f deg round" % [LIMB_BONES[limb], at, rad_to_deg(ang)])



func undressed() -> int:
	for i in sites.size():
		if sites[i].limb >= 0 and sites[i].dressed < 0.98:
			return i
	return -1



func may_begin() -> bool:
	return Blood.clock() - cut_at >= RETRY



func since(i: int) -> float:
	return Blood.clock() - sites[i].t if i >= 0 and i < sites.size() else INF




var _after: = -1.0

func dress_after() -> float:
	if _after < 0.0:
		var h: = float(absi(hash(String(man.name) + ":dress")) % 1009) / 1008.0
		_after = lerpf(DRESS_AFTER.x, DRESS_AFTER.y, h)
	return _after



func put_site(k: int, limb: int, along: float, ang: float, dressed: float) -> void :
	if k < 0 or k >= MAX_SITES or limb < 0 or limb >= LIMB_BONES.size():
		return
	while sites.size() <= k:
		sites.append(Site.new())
	var s: = sites[k]
	var moved: = s.limb != limb or absf(s.along - along) > 0.001 or absf(s.ang - ang) > 0.001
	if moved and s.frame != null and is_instance_valid(s.frame):
		s.frame.get_parent().queue_free()
		s.frame = null
		s.band = null
		s.pad = null
		s.dressed = 0.0
	s.limb = limb
	s.along = along
	s.ang = ang
	s.dressed = maxf(s.dressed, dressed)
	if s.dressed > 0.0005 and not (_began_act == Act.DRESS and _began_site == k):
		_show_band(k, s.dressed)



func put_tq(limb: int, done: float) -> void :
	if limb < 0 or limb >= LIMB_BONES.size():
		return
	if tq_limb != limb:
		_free_tq()
	tq_limb = limb
	tq_done = maxf(tq_done, done)
	if tq_done > 0.0005 and _began_act != Act.TQ:
		_show_tq_done(tq_done)






func deal_tq(key: String) -> bool:
	if not tq_on or not key.begins_with("revive_back") or tq_limb >= 0:
		return false
	resolve_now()
	var limb: = -1
	var newest: = - INF
	for s in sites:
		if s.limb >= 0 and s.t > newest:
			newest = s.t
			limb = s.limb
	if limb < 0:
		return false
	var h: = float(absi(hash("%s:tq:%d" % [man.name, man.down_count])) % 1009) / 1008.0
	if not tq_always and h >= TQ_CHANCE:
		return false


	var kind: = LIMB_KIND[limb]
	tq_limb = limb - 1 if kind == FOREARM or kind == SHIN else limb
	tq_done = 0.0
	ver += 1
	return true




func begin(act: int, site_i: int) -> void :
	_began_act = act
	_began_site = site_i
	_draw_site = site_i
	_rside = 0.0

	take_plan = null
	if act == Act.DRESS and AID_TAKE.enabled and site_i >= 0 and site_i < sites.size():
		var st: = sites[site_i]
		take_plan = AID_TAKE.plan_for(st.limb, site_i, st.along, st.ang)
		var why: = "" if take_plan != null else "no plan"
		if take_plan != null and not man.aid_take_begin(take_plan):
			take_plan = null
			why = "his tree would not take it"
		if log_on:

			print("[aid] %.1fs %s%s take: site %d %s at %.4f %.4f -> %s" % [Blood.clock(), man.name, 
				" (puppet)" if man.net_puppet else "", site_i, LIMB_BONES[st.limb] if st.limb >= 0 else "?", 
				AID_TAKE.half(st.along), AID_TAKE.half(st.ang), why if why != "" else "%s %s x%d" % [
				take_plan.kind, take_plan.start.key, take_plan.loops]])
	var limb: = tq_limb if act == Act.TQ else (sites[site_i].limb if site_i >= 0\
	and site_i < sites.size() else -1)
	var h: = absi(hash("%s:aid:%d:%d:%d" % [man.name, act, site_i, limb]))
	seed = float(h % 10007) / 10007.0
	rate = lerpf(RATE.x, RATE.y, float((h / 13) % 1009) / 1008.0)
	hurt_arm = -1
	roll_arm = SoldierPose.RIGHT
	kneel_side = 0.0
	var skel: = man.skeleton()
	if limb >= 0 and skel != null:
		var kind: = LIMB_KIND[limb]
		var bi: = _bone(skel, LIMB_BONES[limb])
		var x: = skel.get_bone_global_rest(bi).origin.x if bi >= 0 else 0.0
		var limb_side: = signf(x) if absf(x) > 0.001 else 1.0
		if kind == UPPER_ARM or kind == FOREARM:
			hurt_arm = SoldierPose.LEFT if limb <= 1 else SoldierPose.RIGHT
			roll_arm = SoldierPose.RIGHT if hurt_arm == SoldierPose.LEFT else SoldierPose.LEFT
		elif act == Act.TQ:


			roll_arm = SoldierPose.LEFT if limb_side > 0.0 else SoldierPose.RIGHT


		kneel_side = - limb_side
	_show_act_props(act)


	if act == Act.DRESS and site_i >= 0 and site_i < sites.size() and sites[site_i].dressed > 0.0005:
		_show_band(site_i, sites[site_i].dressed)
	elif act == Act.TQ:
		_make_tq()
	if not man.net_puppet:
		TickCrew.count(stats, "dress" if act == Act.DRESS else "tq")
		_log("begins %s on %s (%s hand, pace %.2f)" % ["a dressing" if act == Act.DRESS
			else "a tourniquet", LIMB_BONES[limb] if limb >= 0 else "?", 
			"right" if roll_arm == SoldierPose.RIGHT else "left", rate])




func end(act: int, t: float, why: = "") -> void :
	if act == Act.DRESS and _began_site >= 0 and _began_site < sites.size():
		var s: = sites[_began_site]
		s.dressed = maxf(s.dressed, _dressed_at(t))
		if s.dressed > 0.0005 or (s.frame != null and is_instance_valid(s.frame)):
			_show_band(_began_site, s.dressed)

		var b: = man.blood as BloodBody
		if b != null and s.dressed >= 0.98:
			b.drip_until = minf(b.drip_until, Blood.clock())
	elif act == Act.TQ and tq_limb >= 0:
		tq_done = maxf(tq_done, 1.0 if t >= T_LOCK + T_LOCK_LEN * 0.6 else tq_progress(t))
		_show_tq_done(tq_done)
	if not man.net_puppet:
		var done: = t >= (dress_len() - 0.05 if act == Act.DRESS else T_END - 0.05)
		if not done:
			cut_at = Blood.clock()
		TickCrew.count(stats, ("dressed" if act == Act.DRESS else "tied") if done else "cut")
		_log("%s %s at %.1f s%s" % ["finished" if done else "cut short", "the dressing"
			if act == Act.DRESS else "the tourniquet", t, "" if why == "" else " (%s)" % why])

		if act == Act.DRESS:
			WOUND_STAY.dressed(man, self)
	_hide_act_props()
	_began_act = Act.NONE
	_began_site = -1
	take_plan = null
	ver += 1




func dress_len() -> float:
	return take_plan.length() if take_plan != null else D_END



func _dressed_at(t: float) -> float:
	if take_plan != null:
		return 1.0 if t >= take_plan.length() - take_plan.end.length else take_plan.wound(t)
	return 1.0 if t >= D_TUCK else reveal(t)








func band_limb(s: Site) -> int:
	if not AID_TAKE.enabled or s.limb < 0:
		return s.limb
	var kind: = LIMB_KIND[s.limb]
	if kind == UPPER_ARM:
		return s.limb + 1
	if kind == SHIN:
		return s.limb - 1
	return s.limb


func band_along(s: Site) -> float:
	if not AID_TAKE.enabled or s.limb < 0:
		return s.along
	var kind: = LIMB_KIND[s.limb]
	if kind == FOREARM:
		return clampf(s.along, AID_TAKE.ARM_ALONG - 0.18, AID_TAKE.ARM_ALONG + 0.05)
	if kind == THIGH:
		return clampf(s.along, AID_TAKE.LEG_ALONG - 0.12, AID_TAKE.LEG_ALONG + 0.12)
	if kind == UPPER_ARM:
		return AID_TAKE.ARM_ALONG - 0.12
	if kind == SHIN:
		return AID_TAKE.LEG_ALONG + 0.08
	return s.along






func take_props(p: SoldierPose, skel: Skeleton3D, t: float) -> void :
	if take_plan == null or _draw_site < 0 or _draw_site >= sites.size():
		_hide_act_props()
		return
	var site: = sites[_draw_site]
	var rv: = maxf(take_plan.wound(t), site.dressed)
	if rv > 0.0005:
		if site.band == null or not is_instance_valid(site.band):
			_show_band(_draw_site, rv)
		elif site.band != null:
			site.band.visible = true
			site.band.set_instance_shader_parameter(&"reveal", rv)
			if site.pad != null and is_instance_valid(site.pad):
				site.pad.visible = true
	var s_len: = take_plan.start.length
	var e_at: = take_plan.length() - take_plan.end.length
	var has: = t > s_len - 0.25 and t < e_at + 0.2
	var arm: = SoldierPose.LEFT if take_plan.carrier(t) == 0 else SoldierPose.RIGHT
	var fist: = _fist_of(p, skel, arm)
	if _packet != null and is_instance_valid(_packet):
		_packet.visible = false
	if _roll == null or not is_instance_valid(_roll) or fist.basis == Basis():
		return
	_roll.visible = has
	if _ribbon != null and is_instance_valid(_ribbon):
		_ribbon.visible = false
	if not has:
		return
	var k: = 1.0 - 0.45 * rv
	var rx: = fist.basis.x
	var ry: = fist.basis.z
	_roll.transform = Transform3D(Basis(rx, ry, rx.cross(ry)).orthonormalized().scaled_local(Vector3(k, 1.0, k)), 
		fist.origin)

	if _ribbon == null or not is_instance_valid(_ribbon) or rv <= 0.0005 or rv >= 0.999:
		return
	if not _limb_now(skel, band_limb(site), band_along(site)):
		return
	var u: = 1.0 / Soldier.MODEL_SCALE
	var nr: = fist.origin - _C
	nr -= _ax * nr.dot(_ax)
	if nr.length_squared() < 1e-06:
		return
	var th: = _angle(nr.normalized())
	var a: = _at(th, LAYER * u, 0.0)
	var b: = fist.origin - nr.normalized() * ROLL_R * u * k
	var span: = b - a
	if span.length_squared() < 1e-06:
		return
	var wv: = _ax * (BAND_W * u * 0.92)
	var nv: = wv.cross(span).normalized() * 0.002
	_ribbon.transform = Transform3D(Basis(wv, span, nv), (a + b) * 0.5)
	_ribbon.visible = true




func follow(act: int, site_i: int) -> bool:
	if _began_act == act and _began_site == site_i:
		return true
	if act == Act.DRESS and (site_i < 0 or site_i >= sites.size() or sites[site_i].limb < 0):
		return false
	if act == Act.TQ and tq_limb < 0:
		return false
	begin(act, site_i)
	return true


func began() -> int:
	return _began_act



func _act_limb(act: int) -> int:
	if act == Act.TQ:
		return tq_limb
	if _draw_site >= 0 and _draw_site < sites.size():
		return sites[_draw_site].limb
	return -1



func _act_along(act: int, t: float) -> float:
	if act == Act.TQ:
		return _tq_along(t)
	if _draw_site >= 0 and _draw_site < sites.size():
		return sites[_draw_site].along
	return 0.5





static func mj(u: float) -> float:
	var x: = clampf(u, 0.0, 1.0)
	return x * x * x * (10.0 - 15.0 * x + 6.0 * x * x)



static func seg(t: float, a: float, b: float) -> float:
	return mj((t - a) / maxf(b - a, 0.001))



static func bump(t: float, a: float, b: float, c: float) -> float:
	if t <= a or t >= c:
		return 0.0
	return mj((t - a) / maxf(b - a, 0.001)) if t < b else 1.0 - mj((t - b) / maxf(c - b, 0.001))




func _wound_angle(t: float) -> float:
	if t <= D_WRAP:
		return 0.0
	if t < D_BAR:
		var u: = (t - D_WRAP) / D_TURN
		return TAU * (u + 0.045 * (sin(TAU * u + seed * 6.0) - sin(seed * 6.0)))
	var first: = TAU * D_TURNS
	if t < D_WRAP2:
		return first + TAU * BAR_TURN * seg(t, D_BAR, D_BAR + D_BAR_LEN * 0.55)
	if t < D_TUCK:
		var u2: = (t - D_WRAP2) / D_TURN
		return first + TAU * BAR_TURN + TAU * (u2 + 0.04 * (sin(TAU * u2 + seed * 4.0)
			- sin(seed * 4.0)))
	return TAU * STRIP_TURNS




func reveal(t: float) -> float:
	if t >= D_TUCK:
		return 1.0
	return clampf((_wound_angle(t) - LAG) / (TAU * STRIP_TURNS), 0.0, 1.0)






static func strip_at(phi: float) -> Vector2:
	var first: = TAU * D_TURNS
	var bar: = first + TAU * BAR_TURN
	if phi <= first:
		return Vector2(phi, lerpf( - DRIFT, DRIFT, phi / first))
	if phi <= bar:
		return Vector2(phi, lerpf(DRIFT, 0.0, (phi - first) / (bar - first)))
	var back: = clampf((phi - bar) / (TAU * D_TURNS2), 0.0, 1.0)
	return Vector2(bar - (phi - bar), - DRIFT * 0.4 * sin(PI * back))




static func tq_progress(t: float) -> float:
	if t < T_ROUTE:
		return 0.0
	if t < T_PULL:
		return 0.3 * seg(t, T_ROUTE, T_ROUTE + T_ROUTE_LEN * 0.5)
	if t < T_TWIST:
		return 0.3 + 0.25 * seg(t, T_PULL, T_TWIST)
	if t < T_LOCK:
		return 0.55 + 0.3 * (t - T_TWIST) / (T_LOCK - T_TWIST)
	return minf(1.0, 0.85 + 0.15 * seg(t, T_LOCK, T_LOCK + T_LOCK_LEN))



static func _tq_along(t: float) -> float:
	if t >= T_PULL:
		return TQ_ALONG
	return lerpf(TQ_START, TQ_ALONG, seg(t, T_ROUTE + T_ROUTE_LEN * 0.55, T_PULL))



static func _tq_slack(t: float) -> float:
	if t < T_PULL:
		return STRAP_SLACK
	return lerpf(STRAP_SLACK, 1.0, seg(t, T_PULL + 0.1, T_PULL + T_PULL_LEN * 0.8))




static func _rod_turn(t: float) -> Vector2:
	if t < T_TWIST:
		return Vector2.ZERO
	if t < T_LOCK:
		var k: = floorf((t - T_TWIST) / T_TWIST_LEN)
		var u: = (t - T_TWIST - k * T_TWIST_LEN) / T_TWIST_LEN
		return Vector2(PI * (k + seg(u, 0.24, 1.0)), 0.0)
	return Vector2(PI * float(T_TWISTS), seg(t, T_LOCK, T_LOCK + T_LOCK_LEN * 0.6))




static func sit_phases(clip: RiseAnim.Clip) -> Vector2:
	return Vector2(_phase_of(clip, TQ_SIT.x), _phase_of(clip, TQ_SIT.y))


static func _phase_of(clip: RiseAnim.Clip, secs: float) -> float:
	var lo: = 0.0
	var hi: = 1.0
	for _i in 24:
		var mid: = (lo + hi) * 0.5
		if clip.phase_time(mid) < secs:
			lo = mid
		else:
			hi = mid
	return (lo + hi) * 0.5







static func limb_frame(axis: Vector3) -> Array[Vector3]:
	var a: = axis.normalized()
	var ref: = Vector3(0, 0, 1) if absf(a.z) < 0.9 else Vector3(1, 0, 0)
	var e1: = (ref - a * ref.dot(a)).normalized()
	return [e1, a.cross(e1)]




static func girth(path: String, grade: int, limb: int) -> PackedByteArray:
	var key: = "%s|%d|%d" % [path, grade, limb]
	if _girth_cache.has(key):
		return _girth_cache[key]
	if not _girth_read:
		_girth_read = true
		if FileAccess.file_exists(GIRTH_PATH):
			var d = JSON.parse_string(FileAccess.get_file_as_string(GIRTH_PATH))
			if d is Dictionary:
				_girth = (d as Dictionary).get("rigs", {})
	var out: = PackedByteArray()
	var rig = _girth.get(path)
	if rig is Array and not (rig as Array).is_empty():
		var bodies: = rig as Array
		var body = bodies[clampi(grade, 0, bodies.size() - 1)]
		if body is Dictionary:
			var s = (body as Dictionary).get(LIMB_BONES[limb], "")
			if s is String and (s as String) != "":
				out = Marshalls.base64_to_raw(s)
	if out.size() != GIRTH_AT.size() * GIRTH_SECTORS:
		out = PackedByteArray()
	_girth_cache[key] = out
	return out




static func radius_at(prof: PackedByteArray, limb: int, along: float, theta: float) -> float:
	var fallback: = LIMB_R[clampi(limb, 0, LIMB_R.size() - 1)]
	var n: = GIRTH_AT.size()
	if prof.size() != n * GIRTH_SECTORS:
		return fallback
	var a: = clampf(along, GIRTH_AT[0], GIRTH_AT[n - 1])
	var i: = 0
	while i < n - 2 and a > GIRTH_AT[i + 1]:
		i += 1
	var fa: = (a - GIRTH_AT[i]) / (GIRTH_AT[i + 1] - GIRTH_AT[i])
	var s: = fposmod(theta / TAU * float(GIRTH_SECTORS) - 0.5, float(GIRTH_SECTORS))
	var j: = int(s) % GIRTH_SECTORS
	var j2: = (j + 1) % GIRTH_SECTORS
	var fs: = s - floorf(s)
	var r0: = lerpf(float(prof[i * GIRTH_SECTORS + j]), float(prof[i * GIRTH_SECTORS + j2]), fs)
	var r1: = lerpf(float(prof[(i + 1) * GIRTH_SECTORS + j]), 
		float(prof[(i + 1) * GIRTH_SECTORS + j2]), fs)
	var r: = lerpf(r0, r1, fa) * 0.001
	return r if r > 0.02 else fallback



func _profile(limb: int) -> PackedByteArray:
	return girth(Faction.model_path(Game.faction_of(man.team), man.look), man._worn, limb)






func _rest_angles(skel: Skeleton3D, limb: int) -> Vector2:
	var bi: = _bone(skel, LIMB_BONES[limb])
	var ci: = _bone(skel, LIMB_CHILD[limb])
	if bi < 0 or ci < 0:
		return Vector2.ZERO
	var rest: = skel.get_bone_global_rest(bi)
	var inv: = rest.basis.orthonormalized().inverse()
	var fr: = limb_frame(skel.get_bone_rest(ci).origin)
	var front: = inv * SoldierPose.FWD
	var out: = inv * Vector3(signf(rest.origin.x) if absf(rest.origin.x) > 0.001 else 1.0, 0.0, 0.0)
	return Vector2(atan2(front.dot(fr[1]), front.dot(fr[0])), atan2(out.dot(fr[1]), out.dot(fr[0])))




var _bones: = {}
var _bones_of: = 0

func _bone(skel: Skeleton3D, n: String) -> int:
	if _bones_of != skel.get_instance_id():
		_bones_of = skel.get_instance_id()
		_bones.clear()
	if not _bones.has(n):
		_bones[n] = skel.find_bone(n)
	return _bones[n]



var _A: = Vector3.ZERO
var _ax: = Vector3.UP
var _len: = 0.3
var _C: = Vector3.ZERO
var _e1: = Vector3.FORWARD
var _e2: = Vector3.RIGHT
var _prof: = PackedByteArray()
var _glimb: = -1
var _galong: = 0.5

func _limb_now(skel: Skeleton3D, limb: int, along: float) -> bool:
	if limb < 0:
		return false
	var bi: = _bone(skel, LIMB_BONES[limb])
	var ci: = _bone(skel, LIMB_CHILD[limb])
	if bi < 0 or ci < 0:
		return false
	var pa: = skel.get_bone_global_pose(bi)
	var b: = skel.get_bone_global_pose(ci).origin
	_A = pa.origin
	_len = maxf(_A.distance_to(b), 0.05)
	_ax = (b - _A) / _len
	var fr: = limb_frame(skel.get_bone_rest(ci).origin)
	var e1: = pa.basis.orthonormalized() * fr[0]
	_e1 = (e1 - _ax * e1.dot(_ax)).normalized()
	_e2 = _ax.cross(_e1)
	_C = _A + _ax * (_len * along)
	if _glimb != limb:
		_prof = _profile(limb)
	_glimb = limb
	_galong = along
	return true


func _n(th: float) -> Vector3:
	return _e1 * cos(th) + _e2 * sin(th)


func _r(th: float) -> float:
	return radius_at(_prof, _glimb, _galong, th)




func _at(th: float, off: float, y: = 0.0) -> Vector3:
	return _C + _ax * y + _n(th) * (_r(th) + off)


func _angle(dir: Vector3) -> float:
	var d: = dir - _ax * dir.dot(_ax)
	return atan2(d.dot(_e2), d.dot(_e1))




func _top(p: SoldierPose, skel: Skeleton3D) -> float:
	var up: = Vector3.UP - _ax * _ax.y
	if up.length() < 0.45 and not p._spine.is_empty():
		up = skel.get_bone_global_pose(p._spine[p._spine.size() - 1]).origin - _C
	return _angle(up)



func _under(at: Vector3) -> float:
	var d: = at - _C
	d -= _ax * d.dot(_ax)
	return clampf( - d.normalized().y * 1.6, 0.0, 1.0) if d.length_squared() > 1e-08 else 0.0



static func _dev(skel: Skeleton3D, bone: int) -> Basis:
	return (skel.get_bone_global_pose(bone).basis\
	* skel.get_bone_global_rest(bone).basis.inverse()).orthonormalized()




func _stretch_leg(p: SoldierPose, skel: Skeleton3D, limb: int, k: float) -> void :
	if k <= 0.002:
		return
	var bi: = _bone(skel, LIMB_BONES[limb])
	for leg: Dictionary in p._legs:
		if int(leg.hip) != bi:
			continue
		var hip: = skel.get_bone_global_pose(int(leg.hip)).origin
		var ankle: = skel.get_bone_global_pose(int(leg.ankle)).origin
		var fwd: = _dev(skel, p._hips) * SoldierPose.FWD
		fwd.y = 0.0
		if fwd.length_squared() < 0.0001:
			return
		fwd = fwd.normalized()
		var reach: = (float(leg.l1) + float(leg.l2)) * 0.93
		var dy: = hip.y - ankle.y
		var want: = hip + fwd * sqrt(maxf(reach * reach - dy * dy, 0.01))
		want.y = ankle.y
		p._solve_leg(skel, leg, ankle.lerp(want, k), Vector3.UP)
		return




func pose_body(p: SoldierPose, skel: Skeleton3D, w: float, act: int, t: float) -> void :
	if w <= 0.002 or p._spine.is_empty() or p._hips < 0 or act == Act.NONE:
		return
	var limb: = _act_limb(act)


	if act == Act.TQ and limb >= 0 and LIMB_KIND[limb] == THIGH:
		_stretch_leg(p, skel, limb, w * seg(t, 0.1, T_ROUTE - 0.2) * (1.0 - seg(t, T_SETTLE + 0.2, T_END)))
	if not _limb_now(skel, limb, _act_along(act, t)):
		return
	var kind: = LIMB_KIND[limb]
	var hips: = skel.get_bone_global_pose(p._hips).origin
	var work: = _work_point(p, skel, act, t)
	var to: = work - hips
	to.y = 0.0
	var share: = 1.0 / float(p._spine.size())

	var yaw: = 0.0
	if to.length_squared() > 0.0001:
		yaw = clampf(atan2(to.x, to.z), -1.0, 1.0) * 0.6
	for b in p._spine:
		p._rotate_global(skel, b, Vector3.UP, yaw * w * share)

	var pitch: = 0.0
	if act == Act.DRESS:
		pitch = deg_to_rad([5.0, 10.0, 19.0, 30.0][kind])
		pitch *= seg(t, 0.15, D_PAD) * 0.55 + 0.45
		pitch += deg_to_rad(4.0) * bump(t, D_TEAR + 0.2, D_TEAR + 0.32, D_TEAR + 0.62)
		pitch -= deg_to_rad(6.5) * bump(t, D_BAR + D_BAR_LEN * 0.3, D_BAR + D_BAR_LEN * 0.5, 
			D_BAR + D_BAR_LEN)
		pitch += deg_to_rad(4.5) * bump(t, D_PRESS, D_PRESS + 0.18, D_PRESS + D_PRESS_LEN)
		pitch *= 1.0 - 0.75 * seg(t, D_END - 0.35, D_END)
		for g in D_GLANCES:
			pitch -= deg_to_rad(9.0) * bump(t, g.x, g.x + 0.2, g.y)
	else:
		pitch = deg_to_rad([4.0, 6.0, 9.0, 9.0][kind]) * seg(t, 0.0, T_ROUTE)
		pitch -= deg_to_rad(11.0) * bump(t, T_PULL + 0.05, T_PULL + 0.32, T_WRAP + 0.15)
		for k in T_TWISTS:
			var a: = T_TWIST + float(k) * T_TWIST_LEN
			pitch += deg_to_rad(4.0) * bump(t, a + 0.25, a + 0.5, a + T_TWIST_LEN)
		pitch *= 1.0 - 0.8 * seg(t, T_SETTLE, T_END)
	pitch += sin(t * TAU / 3.3 + seed * 9.0) * deg_to_rad(0.8)
	var bend: = SoldierPose.PITCH_FWD_AXIS
	if to.length_squared() > 0.0001:
		var c: = Vector3.UP.cross(to.normalized())
		if c.length_squared() > 0.0001:
			bend = c.normalized()
	for b in p._spine:
		p._rotate_global(skel, b, bend, pitch * w * share)


	if act == Act.DRESS and p._arm_len > 0.05 and roll_arm < p._arm_up.size()\
	and p._arm_up[roll_arm] >= 0:
		for _pass in 2:
			var sh: = skel.get_bone_global_pose(p._arm_up[roll_arm]).origin
			var short: = sh.distance_to(work) - p._arm_len * 0.9
			if short <= 0.004:
				break
			var add: = minf(short / 0.45, deg_to_rad(11.0))
			for b in p._spine:
				p._rotate_global(skel, b, bend, add * w * share)
	_look(p, skel, _focus(p, skel, act, t), w)



func _work_point(p: SoldierPose, skel: Skeleton3D, act: int, t: float) -> Vector3:
	if act == Act.DRESS:
		return _C.lerp(_pouch(p, skel), bump(t, D_REACH - 0.15, D_REACH + 0.25, D_TEAR) * 0.6)
	return _C




func _focus(p: SoldierPose, skel: Skeleton3D, act: int, t: float) -> Vector3:
	var head: = skel.get_bone_global_pose(p._head).origin if p._head >= 0 else _C + Vector3.UP * 0.6
	var out: = head + _dev(skel, p._hips) * Vector3(0.0, 0.55, 6.0)
	var f: = _C
	if act == Act.DRESS:
		f = f.lerp(_pouch(p, skel), bump(t, D_REACH - 0.1, D_REACH + 0.1, D_DRAW + 0.05))
		f = f.lerp(_packet_at(p, skel), bump(t, D_DRAW, D_DRAW + 0.25, D_TORN + 0.05))
		if t > D_WRAP and t < D_TUCK and _roll != null and is_instance_valid(_roll):
			f = f.lerp(f.lerp(_roll.position, 0.5), seg(t, D_WRAP, D_WRAP + 0.4)
				* (1.0 - seg(t, D_TUCK - 0.3, D_TUCK)))
		for g in D_GLANCES:
			f = f.lerp(out, bump(t, g.x, g.x + 0.22, g.y))
		f = f.lerp(out, seg(t, D_END - 0.4, D_END))
	elif not p._spine.is_empty():
		var c: = p._spine[p._spine.size() - 1]
		var s: = 1.0 if roll_arm == SoldierPose.LEFT else -1.0
		var pouch: = skel.get_bone_global_pose(c).origin + _dev(skel, c) * Vector3(0.09 * s, -0.11, 0.16)
		f = f.lerp(pouch, bump(t, T_REACH - 0.1, T_REACH + 0.12, T_DRAW + 0.1) * 0.8)
		f = f.lerp(out, seg(t, T_SETTLE + 0.25, T_END) * 0.85)
	return f



func _look(p: SoldierPose, skel: Skeleton3D, at: Vector3, w: float) -> void :
	if p._head < 0 or p._neck < 0 or w <= 0.002:
		return
	var hp: = skel.get_bone_global_pose(p._head)
	var face: = _dev(skel, p._head) * SoldierPose.FWD
	var want: = at - hp.origin
	if want.length_squared() < 1e-06:
		return
	want = want.normalized()
	var axis: = face.cross(want)
	var s: = axis.length()
	if s < 0.0001:
		return
	var ang: = minf(atan2(s, face.dot(want)), deg_to_rad(62.0)) * w
	axis /= s
	p._rotate_global(skel, p._neck, axis, ang * 0.4)
	p._rotate_global(skel, p._head, axis, ang * 0.6)




func _pouch(p: SoldierPose, skel: Skeleton3D) -> Vector3:
	var hips: = skel.get_bone_global_pose(p._hips).origin
	var s: = 1.0 if roll_arm == SoldierPose.RIGHT else -1.0
	return hips + _dev(skel, p._hips) * Vector3(0.1 * s, 0.07, 0.15)




func _packet_at(p: SoldierPose, skel: Skeleton3D) -> Vector3:
	if p._spine.is_empty():
		return _C
	if hurt_arm >= 0 and p._head >= 0:
		return skel.get_bone_global_pose(p._head).origin + _dev(skel, p._head) * Vector3(0.0, -0.08, 0.11)
	var c: = p._spine[p._spine.size() - 1]
	return skel.get_bone_global_pose(c).origin + _dev(skel, c) * Vector3(0.0, -0.22, 0.3)






func _grip(p: SoldierPose, skel: Skeleton3D, arm: int, at: Vector3, palm: Vector3, 
		round: Vector3, pole: Vector3, w: float) -> void :
	if w <= 0.002 or arm < 0 or arm >= p._hand.size() or p._hand[arm] < 0:
		return
	var P: = palm.normalized() if palm.length_squared() > 1e-08 else Vector3.DOWN
	var T: = round - P * round.dot(P)
	if T.length_squared() < 1e-06:
		T = P.cross(Vector3.UP) if absf(P.y) < 0.9 else P.cross(Vector3.FORWARD)
	T = T.normalized()
	var L: = P.cross(T) if arm == SoldierPose.RIGHT else T.cross(P)
	var wrist: = at - L * SoldierPose.FIST.x - P * SoldierPose.FIST.y
	p._solve_arm_to(skel, arm, wrist, pole, w)
	var hb: int = p._hand[arm]
	var rest: = skel.get_bone_global_rest(hb).basis
	var fist: = SoldierPose.FIST_REST_R if arm == SoldierPose.RIGHT else SoldierPose.FIST_REST_L
	var want: = (Basis(L, P, T) * fist * rest).orthonormalized()
	var hp: = skel.get_bone_global_pose(hb)
	hp.basis = hp.basis.orthonormalized().slerp(want, clampf(w, 0.0, 1.0))
	skel.set_bone_global_pose(hb, hp)



func _pole(skel: Skeleton3D, p: SoldierPose, arm: int, under: float) -> Vector3:
	var s: = 1.0 if arm == SoldierPose.LEFT else -1.0
	return _dev(skel, p._hips) * Vector3(0.85 * s, lerpf(-0.35, 0.45, clampf(under, 0.0, 1.0)), -0.12)





func _hold_hurt_arm(p: SoldierPose, skel: Skeleton3D, act: int, w: float) -> void :
	if hurt_arm < 0 or p._spine.is_empty():
		return
	var limb: = _act_limb(act)
	if limb < 0:
		return
	var c: = p._spine[p._spine.size() - 1]
	var cd: = _dev(skel, c)
	var s: = 1.0 if hurt_arm == SoldierPose.LEFT else -1.0
	var wrist: = skel.get_bone_global_pose(c).origin + cd * Vector3(-0.05 * s, -0.3, 0.27)
	if LIMB_KIND[limb] == UPPER_ARM or act == Act.TQ:

		for leg: Dictionary in p._legs:
			if signf(float(leg.side)) == s:
				wrist = skel.get_bone_global_pose(int(leg.knee)).origin + cd * Vector3(0.02 * s, 0.07, -0.02)
	p._solve_arm_to(skel, hurt_arm, wrist, _dev(skel, p._hips) * Vector3(0.9 * s, -0.2, -0.35), w)





func pose_arms(p: SoldierPose, skel: Skeleton3D, w: float, act: int, t: float) -> void :
	if w <= 0.002 or act == Act.NONE:
		_hide_act_props()
		return
	var limb: = _act_limb(act)
	if limb < 0:
		return
	_hold_hurt_arm(p, skel, act, w)
	if not _limb_now(skel, limb, _act_along(act, t)):
		return
	if act == Act.DRESS:
		_dress_arms(p, skel, w, t)
	else:
		_tq_arms(p, skel, w, t)



func _key(at: Vector3, palm: Vector3, round: Vector3) -> Array:
	return [at, palm, round]


static func _mix(a: Array, b: Array, k: float) -> Array:
	if k <= 0.0:
		return a
	if k >= 1.0:
		return b
	return [(a[0] as Vector3).lerp(b[0], k), (a[1] as Vector3).lerp(b[1], k), 
		(a[2] as Vector3).lerp(b[2], k)]



func _on_skin(th: float, off: float, y: = 0.0) -> Array:
	var n: = _n(th)
	return _key(_at(th, off, y), - n, _ax.cross(n))



func _on_roll(th: float, off: float, y: float) -> Array:
	return _key(_at(th, off, y), - _n(th), _ax)






func _pass(th: float, th_top: float, off: float, y: float) -> Array:
	var rho: = fposmod(th - th_top, TAU)
	var mirror: = th_top - (th - th_top)
	var r_carries: = (rho <= PI) == (_rside > 0.0)
	var near: = clampf(minf(minf(rho, absf(rho - PI)), TAU - rho) / 0.35, 0.0, 1.0)
	var k_roll: = _on_roll(th, off, y)
	var k_wait: = _mix(k_roll, _on_roll(mirror, HOVER / Soldier.MODEL_SCALE, y), near)
	return [k_roll if r_carries else k_wait, k_wait if r_carries else k_roll]


func _dress_arms(p: SoldierPose, skel: Skeleton3D, w: float, t: float) -> void :
	if _draw_site < 0 or _draw_site >= sites.size() or p._spine.is_empty():
		return
	var two: = hurt_arm < 0
	var R: = roll_arm
	var F: = 1 - R
	var u: = 1.0 / Soldier.MODEL_SCALE
	var site: Site = sites[_draw_site]
	var th0: = _rest_angles(skel, site.limb).x
	var th_w: = site.ang
	var th_top: = _top(p, skel)
	var c: = p._spine[p._spine.size() - 1]
	var cd: = _dev(skel, c)
	var side_r: = cd * Vector3(1.0 if R == SoldierPose.LEFT else -1.0, 0.0, 0.0)
	if _rside == 0.0:
		var sh: = skel.get_bone_global_pose(p._arm_up[R]).origin if p._arm_up[R] >= 0 else _C + side_r
		_rside = 1.0 if _n(th_top + PI * 0.5).dot(sh - _C) >= 0.0 else -1.0
	var pouch: = _pouch(p, skel)
	var packet: = _packet_at(p, skel)
	var down: = cd * Vector3.DOWN
	var fwd: = cd * SoldierPose.FWD
	var across: = cd * Vector3(1, 0, 0)
	var up: = cd * Vector3.UP
	var hs: = 1.0 if R == SoldierPose.RIGHT else -1.0




	var r_key: Array = []
	var f_key: Array = []

	if t < D_WRAP:
		r_key = _on_skin(th0, 0.03, 0.12 * u) if two else _on_skin(th_w, 0.026, 0.0)
		var k_pouch: = _key(pouch, down, across)
		var k_out: = _key(pouch + cd * Vector3(0.0, 0.13, 0.07), (down * 0.4 + fwd * 0.6).normalized(), across)
		var k_pack: = _key(packet - across * 0.04 * hs, across * hs, up) if two\
		else _key(packet, - fwd, across)
		var k_torn: = _key((k_pack[0] as Vector3) + side_r * 0.09 + up * 0.05, k_pack[1], k_pack[2]) if two\
		else _key(packet + fwd * 0.07 - up * 0.12 + side_r * 0.05, - fwd, across)
		var k_pad: = _on_roll(th_w, PAD.y * u + 0.02, 0.0)
		r_key = _mix(r_key, k_pouch, seg(t, D_REACH, D_REACH + 0.38))
		r_key = _mix(r_key, k_out, seg(t, D_DRAW - 0.1, D_DRAW + 0.25))
		r_key = _mix(r_key, k_pack, seg(t, D_DRAW + 0.2, D_TEAR))
		r_key = _mix(r_key, k_torn, seg(t, D_TEAR + 0.22, D_TEAR + 0.36))
		r_key = _mix(r_key, k_pad, seg(t, D_TORN, D_PAD + 0.15))
		if two:
			var k_fpack: = _key(packet + across * 0.04 * hs, - across * hs, up)
			var k_ftorn: = _key((k_fpack[0] as Vector3) - side_r * 0.07 - up * 0.04, k_fpack[1], k_fpack[2])
			f_key = _on_skin(th_w, 0.024, 0.0)
			f_key = _mix(f_key, k_fpack, seg(t, D_DRAW + 0.3, D_TEAR + 0.05))
			f_key = _mix(f_key, k_ftorn, seg(t, D_TEAR + 0.22, D_TEAR + 0.36))
			f_key = _mix(f_key, _on_skin(th_w + 0.3, 0.024 + PAD.y * u, 0.035 * u), 
				seg(t, D_TORN + 0.15, D_PAD + 0.35))


	var roll_at: = Vector3.INF
	var lead_th: = th0
	if t >= D_PAD + 0.15:
		var phi: = _wound_angle(t)
		var sp: = strip_at(phi)
		var th: = th0 + sp.x
		var y: = sp.y * u
		lead_th = th0 + strip_at(maxf(phi - LAG, 0.0)).x


		var to_start: = seg(t, D_PAD + 0.15, D_WRAP)
		if t < D_WRAP:
			th = lerp_angle(th_w, th0, to_start)
			y = strip_at(0.0).y * u * to_start

		var tug: = 0.01 * u * pow(maxf(sin(phi + seed * 3.0), 0.0), 6.0)
		var off: = ROLL_OUT * u + tug
		if t < D_WRAP:
			r_key = _mix(r_key, _on_roll(th, off, y), to_start)
		else:

			if two:
				var both: = _pass(th, th_top, off, y)
				r_key = both[0]
				f_key = both[1]
			else:
				r_key = _on_roll(th, off, y)
			if t >= D_BAR and t < D_WRAP2:



				var bu: = (t - D_BAR) / D_BAR_LEN
				var nb: = _n(th)
				var tang: = _ax.cross(nb).normalized()
				var twist: = seg(bu, 0.0, 0.32) * PI
				var pull: = mj((bu - 0.32) / 0.28) * (1.0 - seg(bu, 0.62, 1.0))
				var bar: = _on_roll(th, off, y)
				bar[0] = (bar[0] as Vector3) - tang * 0.095 * pull + nb * 0.02 * pull
				bar[2] = _ax * cos(twist) + tang * sin(twist)
				r_key = bar
				if two:
					f_key = _on_skin(th + 0.55, 0.028, 0.025 * u)
		roll_at = r_key[0] if t >= D_WRAP else Vector3.INF

	if t >= D_TUCK - 0.25:
		var th_end: = th0 + strip_at(TAU * STRIP_TURNS).x
		var tk: = seg(t, D_TUCK - 0.25, D_TUCK + 0.15)
		var stroke: = sin(TAU * 3.1 * (t - D_TUCK)) * seg(t, D_TUCK, D_TUCK + 0.2)\
		* (1.0 - seg(t, D_PRESS - 0.2, D_PRESS))
		var tang3: = _ax.cross(_n(th_end))
		var k_tuck: = _on_skin(th_end - 0.3, 0.03, 0.0)
		k_tuck[0] = (k_tuck[0] as Vector3) + tang3 * 0.012 * stroke + _ax * 0.006 * stroke
		r_key = _mix(r_key, k_tuck, tk)
		if two:
			f_key = _mix(f_key, _on_skin(th_end + 0.35, 0.03, 0.025 * u), tk)
		var press: = bump(t, D_PRESS, D_PRESS + 0.18, D_PRESS + D_PRESS_LEN) * 0.014
		var pk: = seg(t, D_PRESS - 0.1, D_PRESS + 0.1)
		r_key = _mix(r_key, _on_skin(th_end - 0.32, 0.03 - press, 0.0), pk)
		if two:
			f_key = _mix(f_key, _on_skin(th_end + 0.38, 0.03 - press, -0.01 * u), pk)
	_grip(p, skel, R, r_key[0], r_key[1], r_key[2], _pole(skel, p, R, _under(r_key[0])), w)
	if two and not f_key.is_empty():
		_grip(p, skel, F, f_key[0], f_key[1], f_key[2], _pole(skel, p, F, _under(f_key[0])), w)
	if (site.frame == null or not is_instance_valid(site.frame)) and t >= D_PAD - 0.2:
		_show_band(_draw_site, site.dressed)
	if site.pad != null and is_instance_valid(site.pad):
		site.pad.visible = t >= D_PAD + 0.1 or site.dressed > 0.0005
	_place_strip(site, t, lead_th, roll_at, u)
	_place_hand_props(p, skel, t, roll_at, u)



func _place_strip(site: Site, t: float, lead_th: float, roll_at: Vector3, u: float) -> void :
	var rv: = maxf(reveal(t), site.dressed)
	if site.band != null and is_instance_valid(site.band):
		site.band.visible = rv > 0.0005
		site.band.set_instance_shader_parameter(&"reveal", rv)
	if _ribbon == null or not is_instance_valid(_ribbon):
		return
	var show: = t > D_WRAP and t < D_TUCK and roll_at != Vector3.INF
	_ribbon.visible = show
	if not show:
		return
	var phi: = _wound_angle(t)
	var layers: = floorf(maxf(phi - LAG, 0.0) / TAU)
	var lead_y: = strip_at(maxf(phi - LAG, 0.0)).y * u
	var a: = _at(lead_th, LAYER * u * (layers + 1.0), lead_y)
	var nr: = roll_at - _C
	nr -= _ax * nr.dot(_ax)
	var b: = roll_at - nr.normalized() * ROLL_R * u * (1.0 - 0.45 * reveal(t))
	var span: = b - a
	if span.length_squared() < 1e-06:
		_ribbon.visible = false
		return
	var wv: = _ax * (BAND_W * u * 0.92)
	var nv: = wv.cross(span).normalized() * 0.002
	_ribbon.transform = Transform3D(Basis(wv, span, nv), (a + b) * 0.5)



func _fist_of(p: SoldierPose, skel: Skeleton3D, arm: int) -> Transform3D:
	var hb: int = p._hand[arm] if arm < p._hand.size() else -1
	if hb < 0:
		return Transform3D()
	var hp: = skel.get_bone_global_pose(hb)
	var rest: = SoldierPose.FIST_REST_R if arm == SoldierPose.RIGHT else SoldierPose.FIST_REST_L
	var f: = (hp.basis.orthonormalized() * skel.get_bone_global_rest(hb).basis.inverse() * rest).orthonormalized()
	return Transform3D(f, hp.origin + f.x * SoldierPose.FIST.x + f.y * SoldierPose.FIST.y)




func _place_hand_props(p: SoldierPose, skel: Skeleton3D, t: float, roll_at: Vector3, u: float) -> void :
	var fist: = _fist_of(p, skel, roll_arm)
	if fist.basis == Basis():
		return
	if _packet != null and is_instance_valid(_packet):
		var holding: = t > D_REACH + 0.4 and t < D_TEAR + 0.3
		_packet.visible = holding
		if holding:
			_packet.transform = Transform3D(fist.basis, fist.origin + fist.basis.y * 0.01)
	if _roll != null and is_instance_valid(_roll):
		var has: = t > D_TEAR + 0.25 and t < D_TUCK - 0.1
		_roll.visible = has
		if has:


			var k: = 1.0 - 0.45 * reveal(t)
			var rx: = fist.basis.x
			var ry: = fist.basis.z
			var at: = fist.origin if roll_at == Vector3.INF else fist.origin.lerp(roll_at, 0.5)
			_roll.transform = Transform3D(Basis(rx, ry, rx.cross(ry)).orthonormalized()\
			.scaled_local(Vector3(k, 1.0, k)), at)
	var _u: = u


func _tq_arms(p: SoldierPose, skel: Skeleton3D, w: float, t: float) -> void :
	if p._spine.is_empty() or tq_limb < 0:
		return
	var two: = hurt_arm < 0
	var R: = roll_arm
	var F: = 1 - R
	var u: = 1.0 / Soldier.MODEL_SCALE
	var ra: = _rest_angles(skel, tq_limb)
	var th0: = ra.x
	var th_rod: = lerp_angle(ra.x, ra.y, 0.55)
	var th_top: = _top(p, skel)
	var c: = p._spine[p._spine.size() - 1]
	var cd: = _dev(skel, c)
	var s: = 1.0 if R == SoldierPose.LEFT else -1.0
	if _rside == 0.0:
		var sh: = skel.get_bone_global_pose(p._arm_up[R]).origin if p._arm_up[R] >= 0 else _C
		_rside = 1.0 if _n(th_top + PI * 0.5).dot(sh - _C) >= 0.0 else -1.0

	var pouch: = skel.get_bone_global_pose(c).origin + cd * Vector3(0.09 * s, -0.11, 0.16)
	var r_key: = _on_skin(th0 - 0.4, 0.03, 0.1 * u)
	var f_key: = _on_skin(th0 + 0.5, 0.028, 0.05 * u)
	r_key = _mix(r_key, _key(pouch, cd * - SoldierPose.FWD, cd * Vector3.UP), seg(t, T_REACH, T_REACH + 0.32))
	r_key = _mix(r_key, _key(pouch + cd * Vector3(-0.04 * s, 0.02, 0.12), cd * Vector3(0.6 * s, -0.4, 0.0), 
		cd * Vector3.UP), seg(t, T_DRAW - 0.12, T_DRAW + 0.18))


	if t >= T_DRAW + 0.12:
		var th: = th0 + TAU * seg(t, T_ROUTE, T_ROUTE + T_ROUTE_LEN * 0.5)
		var off: = 0.032 * u
		if t < T_ROUTE:
			r_key = _mix(r_key, _on_roll(th0, off, 0.0), seg(t, T_DRAW + 0.12, T_ROUTE))
		elif t < T_ROUTE + T_ROUTE_LEN * 0.5:
			if two:
				var both: = _pass(th, th_top, off, 0.0)
				r_key = both[0]
				f_key = both[1]
			else:
				r_key = _on_roll(th, off, 0.0)
		elif t < T_PULL:
			r_key = _on_skin(th0 - 0.25, 0.026, 0.0)
			if two:
				f_key = _on_skin(th0 + 0.3, 0.026, 0.0)

	if t >= T_PULL - 0.1:
		var grab: = _key(_at(th0 - 0.2, 0.03, 0.0), - _n(th0), _ax)
		var haul: = _key(_at(th0 - 1.1, 0.3, 0.0) + cd * Vector3(0.0, 0.17, 0.0), - _n(th0 - 0.5), _ax)
		var hu: = clampf((t - T_PULL - 0.08) / (T_PULL_LEN * 0.62), 0.0, 1.0)
		var k_pull: = _mix(grab, haul, hu * hu * (2.2 - 1.2 * hu))
		r_key = _mix(r_key, k_pull, seg(t, T_PULL - 0.1, T_PULL + 0.08)
			* (1.0 - seg(t, T_WRAP - 0.05, T_WRAP + 0.2)))
		if two:
			f_key = _mix(f_key, _on_skin(th0 + 0.3, 0.026, 0.0), seg(t, T_PULL - 0.1, T_PULL + 0.1))

	if t >= T_WRAP - 0.05 and t < T_TWIST + 0.05:
		var th2: = th0 - lerpf(1.1, -1.0, seg(t, T_WRAP, T_WRAP + T_WRAP_LEN))
		r_key = _mix(r_key, _on_skin(th2, 0.024, 0.0), seg(t, T_WRAP - 0.05, T_WRAP + 0.15))


	var rod: = _rod_xf(t, th_rod, u)
	if t >= T_TWIST - 0.1:
		var k: = floorf((t - T_TWIST) / T_TWIST_LEN) if t < T_LOCK else float(T_TWISTS)
		var cu: = (t - T_TWIST - k * T_TWIST_LEN) / T_TWIST_LEN if t < T_LOCK else 1.0
		var n_rod: = _n(th_rod)
		var end_dir: = rod.basis.y.normalized()
		var grip: = _key(rod.origin + end_dir * 0.04 * u + n_rod * 0.014 * u, - n_rod, end_dir)
		if t < T_LOCK and k >= 1.0:
			grip[0] = (grip[0] as Vector3) + n_rod * 0.035 * bump(cu, 0.0, 0.1, 0.24)
		if t >= T_LOCK:
			grip[0] = (grip[0] as Vector3) - n_rod * 0.008 * bump(t, T_LOCK + 0.35, T_LOCK + 0.5, T_LOCK + 0.65)
		r_key = _mix(r_key, grip, seg(t, T_TWIST - 0.1, T_TWIST + 0.15))
		if two:
			f_key = _mix(f_key, _on_skin(th_rod + 1.3, 0.026, -0.02 * u), seg(t, T_TWIST - 0.1, T_TWIST + 0.2))

	if t >= T_SETTLE:
		var su: = seg(t, T_SETTLE + 0.15, T_SETTLE + 0.65)
		r_key = _mix(r_key, _on_skin(th0 - 0.3, 0.028, 0.16 * u), su)
		if two:
			f_key = _mix(f_key, _on_skin(th0 + 0.35, 0.028, 0.3 * _len), su)
	_grip(p, skel, R, r_key[0], r_key[1], r_key[2], _pole(skel, p, R, _under(r_key[0])), w)
	if two:
		_grip(p, skel, F, f_key[0], f_key[1], f_key[2], _pole(skel, p, F, _under(f_key[0])), w)
	_place_tq(p, skel, t, rod, th0, u)




func _rod_xf(t: float, th: float, u: float) -> Transform3D:
	var n: = _n(th)
	var tang: = _ax.cross(n).normalized()
	var rt: = _rod_turn(t)
	var d: = tang.rotated(n, rt.x)
	d = d.lerp(_ax, rt.y).normalized()
	var z: = n.cross(d).normalized()
	var off: = (STRAP_T + ROD.x * 0.5) * u + 0.004 * u * (1.0 - rt.y)
	return Transform3D(Basis(n, d, z), _at(th, off, 0.0))




static func _mat(key: String, col: Color, rough: float) -> StandardMaterial3D:
	var m: StandardMaterial3D = _mats.get(key)
	if m == null:
		m = StandardMaterial3D.new()
		m.albedo_color = col
		m.roughness = rough
		if key.begins_with("ribbon"):
			m.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mats[key] = m
	return m


static func _shader_mat(key: String, cloth: Color, weave: float, seep: bool) -> ShaderMaterial:
	var m: ShaderMaterial = _mats.get(key)
	if m == null:
		m = ShaderMaterial.new()
		m.shader = DRESSING_SHADER
		m.set_shader_parameter("cloth", cloth)
		m.set_shader_parameter("weave", weave)
		m.set_shader_parameter("seep_on", 1.0 if seep and Blood.showing() else 0.0)
		_mats[key] = m
	return m




static func set_seep(on: bool) -> void :
	var m: ShaderMaterial = _mats.get("dressing")
	if m != null:
		m.set_shader_parameter("seep_on", 1.0 if on else 0.0)


func _prop(parent: Node, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi: = MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = false
	parent.add_child(mi)
	return mi




func _show_act_props(act: int) -> void :
	var skel: = man.skeleton()
	if skel == null:
		return
	var u: = 1.0 / Soldier.MODEL_SCALE
	if act == Act.DRESS:
		if _roll == null or not is_instance_valid(_roll):
			var cyl: = CylinderMesh.new()
			cyl.top_radius = ROLL_R * u
			cyl.bottom_radius = ROLL_R * u
			cyl.height = BAND_W * u * 0.95
			cyl.radial_segments = 10
			cyl.rings = 1
			_roll = _prop(skel, cyl, _shader_mat("dressing", CLOTH, 1.0, true))
		if _ribbon == null or not is_instance_valid(_ribbon):
			var q: = QuadMesh.new()
			q.size = Vector2.ONE
			_ribbon = _prop(skel, q, _mat("ribbon", CLOTH * 0.97, 0.95))
		if _packet == null or not is_instance_valid(_packet):
			_packet = _prop(skel, Soldier._shared_box(Vector3(0.12, 0.022, 0.15) * u), 
				_mat("packet", Color(0.3, 0.31, 0.25), 0.62))
	elif act == Act.TQ:
		if _bundle == null or not is_instance_valid(_bundle):
			_bundle = _prop(skel, Soldier._shared_box(Vector3(0.045, 0.034, 0.13) * u), _tq_mat(false))


func _hide_act_props() -> void :
	for n: Variant in [_roll, _ribbon, _packet, _bundle]:
		if n != null and is_instance_valid(n):
			(n as Node3D).visible = false




func _frame(limb: int, along: float, frame: Node3D) -> Node3D:
	var skel: = man.skeleton()
	if skel == null:
		return null
	var bi: = _bone(skel, LIMB_BONES[limb])
	var ci: = _bone(skel, LIMB_CHILD[limb])
	if bi < 0 or ci < 0:
		return null
	var axis: = skel.get_bone_rest(ci).origin
	var fr: = limb_frame(axis)
	var a: = axis.normalized()
	if frame == null or not is_instance_valid(frame):
		var att: = BoneAttachment3D.new()
		att.bone_name = LIMB_BONES[limb]
		skel.add_child(att)
		frame = Node3D.new()
		att.add_child(frame)
	frame.transform = Transform3D(Basis(fr[1], a, fr[0]), a * (axis.length() * along))
	return frame




func _show_band(k: int, shown: float) -> void :
	var s: = sites[k]
	var skel: = man.skeleton()
	if skel == null or s.limb < 0:
		return
	if s.frame == null or not is_instance_valid(s.frame):
		var along: = band_along(s)
		var bl: = band_limb(s)
		s.frame = _frame(bl, along, null)
		if s.frame == null:
			return
		var len: = skel.get_bone_rest(_bone(skel, LIMB_CHILD[bl])).origin.length()
		var prof: = _profile(bl)
		var th0: = _rest_angles(skel, bl).x
		s.band = _prop(s.frame, band_mesh(prof, bl, along, len, th0, s.ang), 
			_shader_mat("dressing", CLOTH, 1.0, true))
		s.band.set_instance_shader_parameter(&"seed", 
			float(absi(hash(String(man.name) + str(k))) % 997) / 997.0)
		var u: = 1.0 / Soldier.MODEL_SCALE
		var r: = radius_at(prof, bl, along, s.ang)
		var n: = Vector3(sin(s.ang), 0.0, cos(s.ang))
		var tg: = Vector3(cos(s.ang), 0.0, - sin(s.ang))
		s.pad = _prop(s.frame, Soldier._shared_box(PAD * u), _mat("pad", CLOTH * 1.02, 0.95))
		s.pad.transform = Transform3D(Basis(tg, n, tg.cross(n)), n * (r + PAD.y * u * 0.5))
	s.band.visible = shown > 0.0005
	s.band.set_instance_shader_parameter(&"reveal", shown)
	s.pad.visible = shown > 0.0005

	if not s.seeping and shown > 0.5:
		s.seeping = true
		s.band.set_instance_shader_parameter(&"seep_t0", Blood.clock())








static func band_mesh(prof: PackedByteArray, limb: int, along: float, len: float, 
		th0: float, pad_ang: float) -> ArrayMesh:
	var u: = 1.0 / Soldier.MODEL_SCALE
	var w: = BAND_W * u
	var total: = TAU * STRIP_TURNS
	var steps: = int(STRIP_TURNS * 32.0)
	var rows: = 3
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var verts: Array[Vector3] = []
	var norms: Array[Vector3] = []
	for i in steps + 1:
		var phi: = total * float(i) / float(steps)
		var sp: = strip_at(phi)
		var th: = th0 + sp.x
		var layer: = phi / TAU
		for j in rows:
			var v: = float(j) / float(rows - 1)
			var y: = sp.y * u + (v - 0.5) * w
			var r: = radius_at(prof, limb, along + y / maxf(len, 0.05), th)


			var pd: = absf(wrapf(th - pad_ang, - PI, PI))
			var on_pad: = (1.0 - smoothstep(0.42, 0.62, pd))\
			* (1.0 - smoothstep(PAD.z * 0.42, PAD.z * 0.55, absf(y) / u))
			r += PAD.y * u * on_pad + LAYER * u * (layer + 1.0) + 0.0016 * u
			if j != 1:
				r -= 0.0013 * u
			var n: = Vector3(sin(th), 0.0, cos(th))
			var pos: = Vector3(n.x * r, y, n.z * r)
			verts.append(pos)
			norms.append(n)
			st.set_normal(n)
			st.set_uv(Vector2(phi / total, v))
			st.set_uv2(Vector2(wrapf(th - pad_ang, - PI, PI) / TAU, (y / u) / BAND_W))
			st.add_vertex(pos)
	for i in steps:
		for j in rows - 1:
			var a0: = i * rows + j
			var b0: = (i + 1) * rows + j
			_tri(st, verts, norms, a0, b0, b0 + 1)
			_tri(st, verts, norms, a0, b0 + 1, a0 + 1)
	return st.commit()




static func _tri(st: SurfaceTool, v: Array[Vector3], n: Array[Vector3], a: int, b: int, c: int) -> void :
	if (v[b] - v[a]).cross(v[c] - v[a]).dot(n[a] + n[b] + n[c]) > 0.0:
		st.add_index(a)
		st.add_index(c)
		st.add_index(b)
	else:
		st.add_index(a)
		st.add_index(b)
		st.add_index(c)




func _tq_mat(rod: bool) -> Material:
	var f: = Game.faction_of(man.team)
	if f == Faction.Kind.REBELS:
		return _mat("tq_stick", Color(0.3, 0.21, 0.12), 0.9) if rod\
		else _shader_mat("tq_rag", Faction.cloth_colour(f, man.team), 1.0, false)
	if rod:
		return _mat("tq_rod", Color(0.05, 0.05, 0.055), 0.55)
	if f == Faction.Kind.RED:
		return _shader_mat("tq_red", Color(0.16, 0.17, 0.11), 0.35, false)
	return _shader_mat("tq_blue", Color(0.045, 0.045, 0.05), 0.35, false)


func _make_tq() -> void :
	var skel: = man.skeleton()
	if skel == null or tq_limb < 0:
		return
	if _tq_frame != null and is_instance_valid(_tq_frame):
		return
	_tq_frame = _frame(tq_limb, TQ_START, null)
	if _tq_frame == null:
		return
	var u: = 1.0 / Soldier.MODEL_SCALE
	var th0: = _rest_angles(skel, tq_limb).x
	_tq_strap = _prop(_tq_frame, strap_mesh(_profile(tq_limb), tq_limb, TQ_ALONG, th0), _tq_mat(false))
	_tq_strap.set_instance_shader_parameter(&"reveal", 0.0)
	_tq_rod = _prop(_tq_frame, Soldier._shared_box(ROD * u), _tq_mat(true))
	var clip: = _prop(_tq_frame, Soldier._shared_box(CLIP * u), _tq_mat(true))
	var tab: = _prop(_tq_frame, Soldier._shared_box(TAB * u), 
		_tq_mat(false) if Game.faction_of(man.team) == Faction.Kind.REBELS
		else _mat("tq_tab", Color(0.55, 0.06, 0.05), 0.7))
	var label: = _prop(_tq_frame, Soldier._shared_box(LABEL * u), _mat("tq_label", Color(0.82, 0.8, 0.74), 0.9))\
	if Game.faction_of(man.team) != Faction.Kind.REBELS else null
	_tq_bits = [clip, tab]
	if label != null:
		_tq_bits.append(label)


func _free_tq() -> void :
	if _tq_frame != null and is_instance_valid(_tq_frame):
		_tq_frame.get_parent().queue_free()
	_tq_frame = null
	_tq_strap = null
	_tq_rod = null
	_tq_bits.clear()





static func strap_mesh(prof: PackedByteArray, limb: int, along: float, th0: float) -> ArrayMesh:
	var u: = 1.0 / Soldier.MODEL_SCALE
	var w: = STRAP_W * u
	var steps: = 40
	var st: = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var verts: Array[Vector3] = []
	var norms: Array[Vector3] = []
	for i in steps + 1:
		var th: = th0 + TAU * float(i) / float(steps)
		var r: = radius_at(prof, limb, along, th) + STRAP_T * u
		var n: = Vector3(sin(th), 0.0, cos(th))
		for j in 2:
			var pos: = Vector3(n.x * r, (float(j) - 0.5) * w, n.z * r)
			verts.append(pos)
			norms.append(n)
			st.set_normal(n)
			st.set_uv(Vector2(float(i) / float(steps), float(j)))
			st.set_uv2(Vector2(2.0, 0.0))
			st.add_vertex(pos)
	for i in steps:
		var a0: = i * 2
		_tri(st, verts, norms, a0, a0 + 2, a0 + 3)
		_tri(st, verts, norms, a0, a0 + 3, a0 + 1)
	return st.commit()





func _place_tq(p: SoldierPose, skel: Skeleton3D, t: float, rod: Transform3D, th0: float, u: float) -> void :
	if _tq_frame == null or not is_instance_valid(_tq_frame):
		_make_tq()
		if _tq_frame == null:
			return
	var along: = _tq_along(t)
	_frame(tq_limb, along, _tq_frame)
	var passed: = clampf(tq_progress(t) / 0.3, 0.0, 1.0) if t < T_PULL else 1.0
	_tq_strap.visible = passed > 0.002
	_tq_strap.set_instance_shader_parameter(&"reveal", passed)


	var low: = radius_at(_prof, tq_limb, along, th0) / maxf(radius_at(_prof, tq_limb, TQ_ALONG, th0), 0.01)
	var k: = _tq_slack(t) * lerpf(1.0, low, 1.0 - seg(t, T_ROUTE + T_ROUTE_LEN * 0.55, T_PULL))
	_tq_strap.scale = Vector3(k, 1.0, k)
	var on_limb: = t >= T_TWIST - 0.15
	_tq_rod.visible = on_limb
	var to_frame: = (skel.get_bone_global_pose(_bone(skel, LIMB_BONES[tq_limb])) * _tq_frame.transform).affine_inverse()
	if on_limb:
		_tq_rod.transform = to_frame * rod
	_place_tq_bits(on_limb, to_frame * rod.origin, (to_frame.basis * rod.basis.x).normalized(), u)
	if _bundle != null and is_instance_valid(_bundle):
		var holding: = t > T_REACH + 0.38 and t < T_ROUTE + 0.15
		_bundle.visible = holding
		if holding:
			var fist: = _fist_of(p, skel, roll_arm)
			_bundle.transform = Transform3D(fist.basis, fist.origin)




func _place_tq_bits(on: bool, at: Vector3, n: Vector3, u: float) -> void :
	for b in _tq_bits:
		if is_instance_valid(b):
			b.visible = on
	if _tq_bits.size() < 2 or not on:
		return
	var x: = n
	var y: = Vector3.UP - x * x.y
	y = y.normalized() if y.length_squared() > 1e-06 else Vector3.FORWARD
	var basis: = Basis(x, y, x.cross(y))
	_tq_bits[0].transform = Transform3D(basis, at + Vector3.UP * (ROD.y * u * 0.38))
	_tq_bits[1].transform = Transform3D(basis, at - Vector3.UP * (ROD.y * u * 0.46) + x * 0.002)
	if _tq_bits.size() >= 3:
		var round: = Vector3.UP.cross(x).normalized()
		_tq_bits[2].transform = Transform3D(basis, at + round * (ROD.y * u * 0.42) - x * (ROD.x * u * 0.3))




func _show_tq_done(done: float) -> void :
	var skel: = man.skeleton()
	if skel == null or tq_limb < 0:
		return
	_make_tq()
	if _tq_frame == null:
		return
	_frame(tq_limb, TQ_ALONG, _tq_frame)
	_tq_strap.visible = true
	_tq_strap.set_instance_shader_parameter(&"reveal", 1.0)
	_tq_strap.scale = Vector3.ONE
	var u: = 1.0 / Soldier.MODEL_SCALE
	var ra: = _rest_angles(skel, tq_limb)
	var th: = lerp_angle(ra.x, ra.y, 0.55)
	var r: = radius_at(_profile(tq_limb), tq_limb, TQ_ALONG, th) + (STRAP_T + ROD.x * 0.5) * u
	var n: = Vector3(sin(th), 0.0, cos(th))
	var on: = done >= 0.55
	_tq_rod.visible = on
	_tq_rod.transform = Transform3D(Basis(n, Vector3.UP, n.cross(Vector3.UP)), n * r)
	_place_tq_bits(on, n * r, n, u)
