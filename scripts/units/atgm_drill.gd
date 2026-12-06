class_name AtgmDrill
extends RefCounted























enum Piece{TRIPOD, CLU, CAN_A, CAN_B}

const NOBODY: = 0
const NO1: = 1
const NO2: = 2



const BACK1_AT: = Vector3(0.0, -0.06, -0.25)
const BACK2_AT: = Vector3(0.0, -0.08, -0.19)

const BACK2_DIR: = Vector3(0.6, 0.8, 0.0)




const BUNDLE_CAN_AT: = Vector3(-0.02, -0.08, -0.13)
const BUNDLE_CAN_DIR: = Vector3(-0.64, 0.77, 0.0)
const BUNDLE_CLU_AT: = Vector3(0.02, -0.02, 0.02)
const BUNDLE_TRI_AT: = Vector3(0.0, -0.3, -0.06)


const SWING_SIDE: = Vector3(-0.5, 0.08, 0.02)

const BUNDLE_LIFT: = 0.12


const HAND_CARRY: = Vector3(0.27, -0.3, 0.05)
const CAN_HANG: = 0.075

const RAIL_SLIDE: = 0.24

const EASE: = 0.35

var team = null
var man: Soldier = null
var role: = 0
var _pose: SoldierPose = null

var w: = 0.0
var hands: = 0.0
var _usec: = 0


var _frame: = -1
var _plan_frame: = -1

var _plan: Array = []

static var old_glass_hang: bool = UserArgs.args.has("--oldglasshang")
var _glass: = false


func _init(t, m: Soldier, r: int) -> void :
	team = t
	man = m
	role = r
	attach()


func attach() -> void :
	if man == null or not is_instance_valid(man):
		return
	var p = man.get("_pose")
	if p is SoldierPose:
		_pose = p
		_pose.atgm_ref = self


func detach() -> void :
	if _pose != null and is_instance_valid(_pose) and _pose.atgm_ref == self:
		_pose.atgm_ref = null
		_pose.atgm_w = 0.0
		_pose.atgm_hands = 0.0
	if man != null and is_instance_valid(man) and _glass:
		man.set_glassing(Vector3.INF, false)
	_glass = false
	_pose = null




static func seg(t: float, a: float, b: float) -> float:
	if b <= a:
		return 1.0 if t >= b else 0.0
	var k: = clampf((t - a) / (b - a), 0.0, 1.0)
	return k * k * (3.0 - 2.0 * k)



static func bump(t: float, a: float, b: float, c: float, d: float) -> float:
	return seg(t, a, b) * (1.0 - seg(t, c, d))


static func _arc(a: Vector3, b: Vector3, lift: float, k: float) -> Vector3:
	return a.lerp(b, k) + Vector3.UP * lift * sin(k * PI)


static func _xlerp(a: Transform3D, b: Transform3D, k: float, lift: = 0.0) -> Transform3D:
	var q: = Quaternion(a.basis.orthonormalized()).slerp(Quaternion(b.basis.orthonormalized()), k)
	return Transform3D(Basis(q), _arc(a.origin, b.origin, lift, k))




static func _xlerp3(a: Transform3D, mid: Vector3, b: Transform3D, k: float) -> Transform3D:
	var q: = Quaternion(a.basis.orthonormalized()).slerp(Quaternion(b.basis.orthonormalized()), k)
	var u: = 1.0 - k
	return Transform3D(Basis(q), a.origin * u * u + mid * 2.0 * u * k + b.origin * k * k)





static func chest_frame(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	if p._spine.is_empty():
		return skel.global_transform.orthonormalized()
	var chest: int = p._spine[p._spine.size() - 1]
	var pose: = skel.get_bone_global_pose(chest)
	var dev: = pose.basis * skel.get_bone_global_rest(chest).basis.inverse()
	var x: = skel.global_transform * Transform3D(dev, pose.origin + dev * SoldierPose.KIT_OFFSET)
	x.basis = x.basis.orthonormalized()
	return x




static func hips_frame(p: SoldierPose, skel: Skeleton3D) -> Transform3D:
	if p._hips < 0:
		return skel.global_transform.orthonormalized()
	var pose: = skel.get_bone_global_pose(p._hips)
	var dev: = pose.basis * skel.get_bone_global_rest(p._hips).basis.inverse()
	var x: = skel.global_transform * Transform3D(dev, pose.origin)
	x.basis = x.basis.orthonormalized()
	return x



static func _mid(piece: int) -> Vector3:
	var name_: = "Canister"
	match piece:
		Piece.CLU: name_ = "CLU"
		Piece.TRIPOD: return Vector3(0.0, 0.42, 0.0)
	var m: = AtgmLauncher.mesh(name_)
	if m == null:
		return Vector3.ZERO
	var b: = m.get_aabb()
	return b.position + b.size * 0.5



static func _laid(piece: int, b: Basis, at: Vector3) -> Transform3D:
	return Transform3D(b, at - b * _mid(piece))



static func bundle_on_back(chest: Transform3D) -> Transform3D:
	return chest * Transform3D(Basis.IDENTITY, BACK1_AT)




static func bundle_on_ground(l: AtgmLauncher) -> Transform3D:
	var b: = Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0))
	return l.base * Transform3D(b, AtgmTeam.BUNDLE_AT + Vector3.UP * BUNDLE_LIFT)



static func in_bundle(piece: int, bf: Transform3D) -> Transform3D:
	match piece:
		Piece.CAN_A:
			var d: = BUNDLE_CAN_DIR.normalized()
			return bf * _laid(piece, Basis.looking_at(d, Vector3.BACK), BUNDLE_CAN_AT)
		Piece.CLU:

			var b: = Basis(Vector3(-1, 0, 0), Vector3(0, 0, -1), Vector3(0, -1, 0))
			return bf * _laid(piece, b, BUNDLE_CLU_AT)
		Piece.TRIPOD:

			return bf * _laid(piece, Basis(Vector3.BACK, - PI * 0.5), BUNDLE_TRI_AT)
	return bf



static func can_on_back2(chest: Transform3D) -> Transform3D:
	var d: = BACK2_DIR.normalized()
	return chest * _laid(Piece.CAN_B, Basis.looking_at(d, Vector3.BACK), BACK2_AT)



static func can_on_ground(l: AtgmLauncher, at_local: Vector3, turn: = 0.0) -> Transform3D:
	var b: = l.base.basis * Basis(Vector3.UP, turn)
	return _laid(Piece.CAN_B, b, l.base * (at_local + Vector3.UP * 0.09))



static func can_on_rail(l: AtgmLauncher, back: = 0.0, up: = 0.0) -> Transform3D:
	var x: = l.can_mounted()
	return Transform3D(x.basis, x.origin + x.basis.z * back + Vector3.UP * up)



static func can_in_hand(hips: Transform3D, left: bool) -> Transform3D:
	var at: = HAND_CARRY
	if not left:
		at.x = - at.x
	var hand: = hips * at

	var f: = hips.basis.z
	f.y = 0.0
	f = f.normalized() if f.length_squared() > 1e-06 else Vector3.FORWARD
	var b: = Basis.looking_at( - f, Vector3.UP)
	return _laid(Piece.CAN_B, b, hand + Vector3.DOWN * CAN_HANG)








static func _piece(tm, piece: int, f) -> Array:
	var l: AtgmLauncher = tm.launcher
	var t: float = tm.clock
	var S = AtgmTeam.State
	var st: int = tm.state
	var back_can: bool = tm.missiles >= 2 or (tm.missiles >= 1 and not tm.bundle_can)
	if (tm.run == AtgmTeam.Run.BACK or (tm.run == AtgmTeam.Run.LOAD
			and tm.run_clock >= AtgmTeam.REARM_TIME - 1.4))\
			and (piece == Piece.CAN_A or piece == Piece.CAN_B):

		return [NO2, true, _hands_xf(f, piece == Piece.CAN_A)]
	if not tm.deployed or st == S.IDLE:

		match piece:
			Piece.TRIPOD, Piece.CLU:
				return [NO1, true, _bundle_xf(f, piece)]
			Piece.CAN_A:
				return [NO1, tm.bundle_can, _bundle_xf(f, piece)]
			Piece.CAN_B:
				if tm.run == AtgmTeam.Run.OUT or tm.run == AtgmTeam.Run.LOAD:
					return [NOBODY, false, Transform3D.IDENTITY]
				return [NO2, tm.back_can, can_on_back2(f["chest"]) if f != null else Transform3D.IDENTITY]
	match st:
		S.SETTING:
			return _setting(tm, piece, f, t)
		S.PACKING:
			return _packing(tm, piece, f, t)
		S.RELOADING:
			return _reloading(tm, piece, f, t)

	return _assembled(tm, piece)


static func _assembled(tm, piece: int) -> Array:
	var l: AtgmLauncher = tm.launcher
	match piece:
		Piece.TRIPOD:
			return [NOBODY, true, l.stood()]
		Piece.CLU:
			return [NOBODY, true, l.clu_mounted()]
		Piece.CAN_A:
			return [NOBODY, tm.rail != AtgmTeam.Rail.EMPTY, l.can_mounted()]
		Piece.CAN_B:
			return [NOBODY, tm.ground_can, can_on_ground(l, tm.spare_l)]
	return [NOBODY, false, Transform3D.IDENTITY]


static func _bundle_xf(f, piece: int) -> Transform3D:
	if f == null:
		return Transform3D.IDENTITY
	return in_bundle(piece, bundle_on_back(f["chest"]))


static func _hands_xf(f, left: bool) -> Transform3D:
	if f == null:
		return Transform3D.IDENTITY
	return can_in_hand(f["hips"], left)










static func _setting(tm, piece: int, f, t: float) -> Array:
	var l: AtgmLauncher = tm.launcher
	var gb: = bundle_on_ground(l)
	var swing: = seg(t, 1.6, 3.4)
	match piece:
		Piece.TRIPOD:
			if t < 3.9:
				return _bundle_swing(f, piece, gb, swing, t < 3.4)
			if t < 5.0:
				var k: = seg(t, 3.9, 5.0)
				return [NOBODY, true, _xlerp(in_bundle(piece, gb), l.stood(), k, 0.3)]
			return [NOBODY, true, l.stood()]
		Piece.CLU:
			if t < 8.9:
				return _bundle_swing(f, piece, gb, swing, t < 3.4)
			if t < 10.4:
				var k: = seg(t, 8.9, 10.4)
				var over: = l.clu_mounted()
				over.origin += Vector3.UP * 0.07 * (1.0 - seg(t, 10.0, 10.4))
				return [NO1, true, _xlerp(in_bundle(piece, gb), over, k, 0.32)]
			return [NOBODY, true, l.clu_mounted()]
		Piece.CAN_A:
			if not tm.bundle_can and not tm.back_can:
				return [NOBODY, false, Transform3D.IDENTITY]
			if not tm.bundle_can:

				if t < 11.6:
					return [NOBODY, false, Transform3D.IDENTITY]
				return _onto_rail(tm, f, t, can_on_ground(l, tm.spare_l))
			if t < 11.6:
				return _bundle_swing(f, piece, gb, swing, t < 3.4)
			return _onto_rail(tm, f, t, in_bundle(piece, gb))
		Piece.CAN_B:
			if not tm.back_can or not tm.bundle_can:
				if not tm.bundle_can and tm.back_can and t >= 11.6:
					return [NOBODY, false, Transform3D.IDENTITY]
				if not tm.back_can:
					return [NOBODY, false, Transform3D.IDENTITY]
			var ground: = can_on_ground(l, tm.spare_l)
			if t < 1.6:
				return [NO2, true, can_on_back2(f["chest"]) if f != null else ground]
			if t < 3.6:
				if f == null:
					return [NO2, true, ground]
				var side: Vector3 = f["chest"] * SWING_SIDE
				return [NO2, true, _xlerp3(can_on_back2(f["chest"]), side, ground, seg(t, 1.6, 3.6))]
			return [NOBODY, true, ground]
	return [NOBODY, false, Transform3D.IDENTITY]




static func _bundle_swing(f, piece: int, gb: Transform3D, k: float, moving: bool) -> Array:
	if moving and f != null:
		var on_back: = bundle_on_back(f["chest"])

		var side: Vector3 = f["chest"] * SWING_SIDE
		var bf: = _xlerp3(on_back, side, gb, k)
		return [NO1, true, in_bundle(piece, bf)]
	if moving:
		return [NO1, true, in_bundle(piece, gb)]
	return [NOBODY, true, in_bundle(piece, gb)]




static func _onto_rail(tm, f, t: float, from: Transform3D) -> Array:
	var l: AtgmLauncher = tm.launcher
	if t < 11.6:
		return [NOBODY, true, from]
	if t < 12.6:
		var k: = seg(t, 11.6, 12.6)
		return [NO2, true, _xlerp(from, can_on_rail(l, RAIL_SLIDE, 0.05), k, 0.18)]
	if t < 13.8:
		var k2: = seg(t, 12.6, 13.8)
		return [NO2, true, can_on_rail(l, RAIL_SLIDE * (1.0 - k2), 0.05 * (1.0 - seg(t, 13.2, 13.8)))]
	return [NOBODY, true, l.can_mounted()]







static func _reloading(tm, piece: int, f, t: float) -> Array:
	var l: AtgmLauncher = tm.launcher
	var kind: int = tm.reload_kind
	if kind == AtgmTeam.ReloadKind.RUN:
		match piece:
			Piece.CAN_B:
				var ground: = can_on_ground(l, tm.spare_l)
				if t < 0.8 and f != null:
					return [NO2, true, _xlerp(can_in_hand(f["hips"], false), ground, seg(t, 0.0, 0.8), 0.05)]
				return [NOBODY, true, ground]
			Piece.CAN_A:
				if t < 1.6:
					if f == null:
						return [NO2, true, l.can_mounted()]
					var held: = can_in_hand(f["hips"], true)
					return [NO2, true, _xlerp(held, can_on_rail(l, RAIL_SLIDE, 0.05), seg(t, 0.8, 1.6), 0.15)]
				if t < 2.8:
					var k: = seg(t, 1.6, 2.8)
					return [NO2, true, can_on_rail(l, RAIL_SLIDE * (1.0 - k), 0.05 * (1.0 - seg(t, 2.3, 2.8)))]
				return [NOBODY, true, l.can_mounted()]
		return _assembled(tm, piece)
	if kind == AtgmTeam.ReloadKind.MOUNT:

		if piece == Piece.CAN_B:
			var g0: = can_on_ground(l, tm.spare_l)
			if t < 0.4:
				return [NOBODY, true, g0]
			if t < 1.4:
				return [NO2, true, _xlerp(g0, can_on_rail(l, RAIL_SLIDE, 0.05), seg(t, 0.4, 1.4), 0.15)]
			if t < 2.6:
				var k4: = seg(t, 1.4, 2.6)
				return [NO2, true, can_on_rail(l, RAIL_SLIDE * (1.0 - k4), 0.05 * (1.0 - seg(t, 2.1, 2.6)))]
			return [NOBODY, true, l.can_mounted()]
		if piece == Piece.CAN_A:
			return [NOBODY, false, Transform3D.IDENTITY]
		return _assembled(tm, piece)
	match piece:
		Piece.CAN_A:

			if t < 0.5:
				return [NOBODY, true, l.can_mounted()]
			if t < 1.5:
				var k: = seg(t, 0.5, 1.5)
				return [NO2, true, can_on_rail(l, RAIL_SLIDE * k, 0.14 * seg(t, 1.0, 1.5))]
			if t < 2.3:
				var k2: = seg(t, 1.5, 2.3)
				return [NO2, true, _xlerp(can_on_rail(l, RAIL_SLIDE, 0.14), _spent_xf(l), k2, 0.25)]
			return [NOBODY, false, Transform3D.IDENTITY]
		Piece.CAN_B:
			if kind == AtgmTeam.ReloadKind.CLEAR:
				return [NOBODY, false, Transform3D.IDENTITY]
			var ground: = can_on_ground(l, tm.spare_l)
			if t < 2.9:
				return [NOBODY, true, ground]
			if t < 3.7:
				return [NO2, true, _xlerp(ground, can_on_rail(l, RAIL_SLIDE, 0.05), seg(t, 2.9, 3.7), 0.15)]
			if t < 4.8:
				var k3: = seg(t, 3.7, 4.8)
				return [NO2, true, can_on_rail(l, RAIL_SLIDE * (1.0 - k3), 0.05 * (1.0 - seg(t, 4.3, 4.8)))]
			return [NOBODY, true, l.can_mounted()]
	return _assembled(tm, piece)



static func _spent_xf(l: AtgmLauncher) -> Transform3D:
	return can_on_ground(l, AtgmTeam.NO2_AT + Vector3(0.55, 0.0, 0.55), 0.7)







static func _packing(tm, piece: int, f, t: float) -> Array:
	var l: AtgmLauncher = tm.launcher
	var gb: = bundle_on_ground(l)
	var on: = seg(t, 5.4, 6.5)
	match piece:
		Piece.CAN_A:
			if tm.rail == AtgmTeam.Rail.EMPTY:
				return [NOBODY, false, Transform3D.IDENTITY]
			if t < 0.6:
				return [NOBODY, true, l.can_mounted()]
			if t < 1.6:
				var k: = seg(t, 0.6, 1.6)
				return [NO2, true, can_on_rail(l, RAIL_SLIDE * k, 0.12 * seg(t, 1.1, 1.6))]
			if tm.rail == AtgmTeam.Rail.SPENT:
				if t < 2.2:
					return [NO2, true, _xlerp(can_on_rail(l, RAIL_SLIDE, 0.12), _spent_xf(l), seg(t, 1.6, 2.2), 0.2)]
				return [NOBODY, false, Transform3D.IDENTITY]
			if t < 2.2:
				return [NO2, true, _xlerp(can_on_rail(l, RAIL_SLIDE, 0.12), in_bundle(piece, gb), seg(t, 1.6, 2.2), 0.15)]
			return _bundle_up(f, piece, gb, on, t)
		Piece.CLU:
			if t < 1.9:
				return [NOBODY, true, l.clu_mounted()]
			if t < 3.0:
				var over: = l.clu_mounted()
				over.origin += Vector3.UP * 0.06 * seg(t, 1.9, 2.2)
				return [NO1, true, _xlerp(over, in_bundle(piece, gb), seg(t, 2.0, 3.0), 0.28)]
			return _bundle_up(f, piece, gb, on, t)
		Piece.TRIPOD:
			if t < 4.9:
				return [NOBODY, true, l.stood()]
			if t < 5.4:
				return [NO1, true, _xlerp(l.stood(), in_bundle(piece, gb), seg(t, 4.9, 5.4), 0.25)]
			return _bundle_up(f, piece, gb, on, t)
		Piece.CAN_B:
			if not tm.ground_can:
				return [NOBODY, false, Transform3D.IDENTITY]
			var ground: = can_on_ground(l, tm.spare_l)
			if t < 3.0:
				return [NOBODY, true, ground]
			if t < 4.6:
				if f == null:
					return [NO2, true, ground]
				var side2: Vector3 = f["chest"] * SWING_SIDE
				return [NO2, true, _xlerp3(ground, side2, can_on_back2(f["chest"]), seg(t, 3.0, 4.6))]
			return [NO2, true, can_on_back2(f["chest"]) if f != null else ground]
	return [NOBODY, false, Transform3D.IDENTITY]


static func _bundle_up(f, piece: int, gb: Transform3D, k: float, t: float) -> Array:
	if t < 5.4:
		return [NOBODY, true, in_bundle(piece, gb)]
	if f == null:
		return [NO1, true, in_bundle(piece, gb)]
	var side: Vector3 = f["chest"] * SWING_SIDE
	var bf: = _xlerp3(gb, side, bundle_on_back(f["chest"]), k)
	return [NO1, true, in_bundle(piece, bf)]




static func leg_folds(tm) -> Array[float]:
	var t: float = tm.clock
	var S = AtgmTeam.State
	if not tm.deployed or tm.state == S.IDLE:
		return [1.0, 1.0, 1.0]
	if tm.state == S.SETTING:


		return [1.0 - seg(t, 6.0, 7.0), 1.0 - seg(t, 7.0, 8.0), 1.0 - seg(t, 5.0, 6.0)]
	if tm.state == S.PACKING:
		return [seg(t, 3.8, 4.3), seg(t, 3.3, 3.8), seg(t, 4.3, 4.8)]
	return [0.0, 0.0, 0.0]





static func rise_now(tm) -> float:
	var r: float = tm.rise
	if r <= 0.0 or not tm.deployed or tm.state == AtgmTeam.State.IDLE:
		return 0.0
	if tm.state == AtgmTeam.State.SETTING:
		return r * seg(tm.clock, 3.9, 5.2)
	if tm.state == AtgmTeam.State.PACKING:
		return r * (1.0 - seg(tm.clock, 4.0, 4.9))
	return r



static func _leg_in_hand(tm, t: float) -> int:
	if tm.state == AtgmTeam.State.SETTING:
		if t >= 5.0 and t < 6.0:
			return 2
		if t >= 6.0 and t < 7.0:
			return 0
		if t >= 7.0 and t < 8.0:
			return 1
	elif tm.state == AtgmTeam.State.PACKING:
		if t >= 3.3 and t < 3.8:
			return 1
		if t >= 3.8 and t < 4.3:
			return 0
		if t >= 4.3 and t < 4.8:
			return 2
	return -1






static func place_static(tm) -> void :
	var l: AtgmLauncher = tm.launcher
	if l == null or not is_instance_valid(l) or l.tripod == null:
		return
	l.rise = rise_now(tm)
	var folds: = leg_folds(tm)
	for i in 3:
		l.set_leg(i, folds[i])
	for piece in [Piece.TRIPOD, Piece.CLU, Piece.CAN_A, Piece.CAN_B]:
		var r: = _piece(tm, piece, null)
		var n: = _node(l, piece)
		if n == null:
			continue
		if int(r[0]) == NOBODY:
			n.visible = bool(r[1])
			if n.visible:
				n.global_transform = r[2]
		elif not _owner_drawn(tm, int(r[0])):


			n.visible = bool(r[1]) and false


static func _owner_drawn(tm, owner: int) -> bool:
	var d = tm.drill1 if owner == NO1 else tm.drill2
	return d != null and d._frame >= Engine.get_process_frames() - 2


static func _node(l: AtgmLauncher, piece: int) -> Node3D:
	match piece:
		Piece.TRIPOD: return l.tripod
		Piece.CLU: return l.clu
		Piece.CAN_A: return l.can_loaded
		Piece.CAN_B: return l.can_spare
	return null






func place(p: SoldierPose, skel: Skeleton3D) -> void :
	if team == null or not is_instance_valid(team) or team.launcher == null\
	or not is_instance_valid(team.launcher):
		return
	_frame = Engine.get_process_frames()


	_refresh()
	var me: = NO1 if role == 0 else NO2
	var f: = {"chest": chest_frame(p, skel), "hips": hips_frame(p, skel)}
	for piece in [Piece.TRIPOD, Piece.CLU, Piece.CAN_A, Piece.CAN_B]:
		var r: = _piece(team, piece, f)
		if int(r[0]) != me:
			continue
		var n: = _node(team.launcher, piece)
		if n == null:
			continue
		n.visible = bool(r[1])
		if n.visible:
			n.global_transform = r[2]







func _body_plan() -> Dictionary:
	var tm = team
	var S = AtgmTeam.State
	var t: float = tm.clock
	var b: = {"kneel": 0.0, "seat": 0.0, "fold": 0.0, "turn_to": Vector3.INF, 
		"look": Vector3.INF, "eye_on": 0.0, "w": 0.0, "hands": 0.0, "glass": false}
	var l: AtgmLauncher = tm.launcher
	if tm.run != AtgmTeam.Run.NONE and role == 1:
		if tm.run == AtgmTeam.Run.BACK:
			b.w = 1.0
			b.hands = 1.0
		elif tm.run == AtgmTeam.Run.LOAD:
			var rt: float = tm.run_clock
			b.w = 1.0
			b.kneel = bump(rt, 0.0, 0.8, AtgmTeam.REARM_TIME - 1.0, AtgmTeam.REARM_TIME)
			b.fold = 22.0 * b.kneel
			b.hands = seg(rt, AtgmTeam.REARM_TIME - 1.4, AtgmTeam.REARM_TIME - 0.9)
		return b
	if not tm.deployed or l == null:
		return b
	var hub: = l.up(Vector3(0.0, 0.55, 0.0))
	match tm.state:
		S.SETTING:
			b.w = 1.0
			if role == 0:
				b.kneel = seg(t, 0.0, 1.0) * (1.0 - seg(t, 17.4, 19.2))
				b.seat = seg(t, 17.4, 19.2)
				b.hands = seg(t, 0.9, 1.4) * (1.0 - seg(t, 16.6, 17.2)) + seg(t, 18.4, 19.2)
				b.fold = 18.0 + 14.0 * bump(t, 2.6, 3.2, 8.0, 8.6) + 8.0 * bump(t, 8.8, 9.4, 10.6, 11.0)
				b.turn_to = hub if t > 3.0 else Vector3.INF
				b.look = hub if t < 14.4 else l.mount_point("Eyepiece")
				if t >= 1.0 and t < 3.4:
					b.look = l.world(AtgmTeam.BUNDLE_AT)
				b.eye_on = seg(t, 18.6, 19.6)
			else:
				b.kneel = seg(t, 0.0, 1.0)
				b.fold = 12.0 + 16.0 * bump(t, 1.8, 2.6, 3.2, 3.8) + 12.0 * bump(t, 3.6, 4.0, 5.6, 6.0)\
				+ 10.0 * bump(t, 11.0, 11.6, 13.8, 14.4)
				b.hands = seg(t, 0.9, 1.4) * (1.0 - seg(t, 5.8, 6.2)) + bump(t, 11.0, 11.5, 14.0, 14.5)
				b.turn_to = l.world(tm.spare_l) if t < 6.0 else hub
				b.look = b.turn_to
				b.glass = (t >= 6.4 and t < 10.8) or t >= 14.8
		S.READY, S.AIMING, S.FIRING:
			b.w = 1.0
			if role == 0:
				b.seat = 1.0
				b.hands = 1.0
				b.eye_on = 1.0
			else:
				b.kneel = 1.0
				b.fold = 6.0
				b.glass = true
		S.RELOADING:
			b.w = 1.0
			if role == 0:
				b.seat = 1.0
				b.hands = 1.0
				b.eye_on = 1.0
			else:
				var end: = AtgmTeam.reload_time(tm.reload_kind)
				b.kneel = 1.0
				var take: = 1.0 if tm.reload_kind == AtgmTeam.ReloadKind.RUN else seg(t, 0.0, 0.4)
				b.hands = take * (1.0 - seg(t, end - 0.6, end - 0.1))
				b.fold = 14.0 + 10.0 * bump(t, 2.3, 2.7, 3.2, 3.6)
				b.turn_to = l.up(Vector3(0.0, 0.8, 0.2))
				b.look = l.can_mounted().origin
				b.glass = t >= end - 0.2
		S.PACKING:
			b.w = 1.0
			if role == 0:
				b.seat = 1.0 - seg(t, 0.0, 1.0)
				b.kneel = seg(t, 0.0, 1.0) * (1.0 - seg(t, 6.5, 7.0))
				b.hands = seg(t, 1.5, 1.9) * (1.0 - seg(t, 6.3, 6.7))
				b.fold = 18.0 + 12.0 * bump(t, 3.0, 3.3, 4.8, 5.2)
				b.turn_to = hub
				b.look = hub
				b.eye_on = 1.0 - seg(t, 0.0, 0.6)
			else:
				b.kneel = 1.0 - seg(t, 6.5, 7.0)
				b.hands = seg(t, 0.2, 0.6) * (1.0 - seg(t, 4.4, 4.8))
				b.fold = 14.0 + 10.0 * bump(t, 2.4, 2.8, 3.2, 3.6)
				b.turn_to = hub if t < 2.4 else l.world(tm.spare_l)
				b.look = b.turn_to
				b.glass = t >= 4.8 and t < 6.4
		S.RELAY:
			b.w = 1.0
			if role == 0:
				b.seat = 1.0 - bump(t, 0.0, 0.7, AtgmTeam.RELAY - 0.7, AtgmTeam.RELAY)
				b.kneel = 1.0 - b.seat
				b.hands = 1.0
				b.eye_on = b.seat
				b.fold = 16.0
			else:
				b.kneel = 1.0
				b.glass = true
		S.MANNING:

			if role == 0:
				b.w = 1.0 if man.velocity.length() < 0.4 else 0.0
				b.seat = seg(t, 0.0, AtgmTeam.SIT_DOWN) if b.w > 0.0 else 0.0
				b.hands = b.seat
				b.eye_on = b.seat
			else:
				b.w = 1.0 if man.velocity.length() < 0.4 else 0.0
				b.kneel = b.w
	if bool(tm.stand):
		_on_feet(b, tm, t)
	return b






func _on_feet(b: Dictionary, tm, t: float) -> void :
	var S = AtgmTeam.State
	var kn: = 0.0
	b.seat = 0.0
	match tm.state:
		S.SETTING:
			if role == 0:

				kn = seg(t, 0.0, 1.0) * (1.0 - seg(t, 9.0, 10.2))
			else:

				kn = maxf(seg(t, 0.0, 1.0) * (1.0 - seg(t, 6.0, 6.9)), bump(t, 10.7, 11.4, 11.6, 12.6))
		S.RELOADING:
			if role == 1:
				match int(tm.reload_kind):
					AtgmTeam.ReloadKind.SWAP: kn = bump(t, 2.2, 2.85, 2.95, 3.7)
					AtgmTeam.ReloadKind.MOUNT: kn = bump(t, -0.1, 0.35, 0.45, 1.3)
					AtgmTeam.ReloadKind.RUN: kn = bump(t, 0.0, 0.5, 0.8, 1.4)
		S.PACKING:
			if role == 0:
				kn = seg(t, 2.0, 3.0) * (1.0 - seg(t, 6.5, 7.0))
			else:
				kn = seg(t, 1.5, 2.2) * (1.0 - seg(t, 6.5, 7.0))
		S.MANNING:
			kn = 0.0
	b.kneel = kn

	b.fold = float(b.fold) * (0.4 + 0.6 * kn)




func _hand_plan(b: Dictionary) -> Array:
	var tm = team
	var S = AtgmTeam.State
	var t: float = tm.clock
	var l: AtgmLauncher = tm.launcher
	var out: Array = [null, null]
	if role == 1 and (tm.run == AtgmTeam.Run.BACK
			or (tm.run == AtgmTeam.Run.LOAD and float(b.hands) > 0.0)):

		return _hand_plan_hang(l)
	if not tm.deployed or l == null:
		return out
	if role == 0 and float(b.eye_on) > 0.0 and (tm.state == S.READY or tm.state == S.AIMING
			or tm.state == S.FIRING or tm.state == S.RELOADING or tm.state == S.RELAY
			or (tm.state == S.SETTING and t > 18.4) or tm.state == S.MANNING
			or (tm.state == S.PACKING and t < 0.6)):



		var gl: = l.mount_point("GripL")
		var gr: = l.mount_point("GripR")
		var bz: = l.mount_xf().basis
		if tm.state == S.RELOADING:
			var clamp_t: = 4.8 if tm.reload_kind == AtgmTeam.ReloadKind.SWAP else 2.8
			var c: = bump(t, clamp_t - 0.2, clamp_t, clamp_t + 0.4, clamp_t + 0.7)
			gr = gr.lerp(_rail_clamp(l), c)
		out[SoldierPose.LEFT] = [gl, bz.x, bz.y, Vector3(0.7, -0.6, -0.1), 1.0]
		out[SoldierPose.RIGHT] = [gr, - bz.x, - bz.z, Vector3(-0.7, -0.6, -0.1), 1.0]
		return out
	match tm.state:
		S.SETTING:
			return _setting_hands(l, t)
		S.PACKING:
			return _packing_hands(l, t)
		S.RELOADING:
			if role == 1:
				if tm.reload_kind == AtgmTeam.ReloadKind.RUN and t < 0.8:

					return _hand_plan_hang(l)
				return _carry_hands(l, Piece.CAN_A if _holding_a() else Piece.CAN_B)
	return out



func _hand_plan_hang(l: AtgmLauncher) -> Array:
	var out: Array = [null, null]
	for i in 2:
		var left: = i == SoldierPose.LEFT
		var n: = _node(l, Piece.CAN_A if left else Piece.CAN_B)
		if n == null or not n.visible:
			continue
		var x: = n.global_transform
		var grip: = x * _mid(Piece.CAN_B) + Vector3.UP * CAN_HANG
		out[i] = [grip, Vector3.DOWN, x.basis.z, Vector3(0.6 if left else -0.6, -0.8, 0.05), 1.0]
	return out




func _holding_a() -> bool:
	var t: float = team.clock
	match team.reload_kind:
		AtgmTeam.ReloadKind.RUN:
			return true
		AtgmTeam.ReloadKind.MOUNT:
			return false
	return t < 2.6




func _carry_hands(l: AtgmLauncher, piece: int) -> Array:
	var n: = _node(l, piece)
	if n == null or not n.visible:
		return [null, null]
	var x: = n.global_transform
	var mid: = x * _mid(Piece.CAN_B)
	var ax: = x.basis.z.normalized()
	var side: = ax.cross(Vector3.UP)
	side = side.normalized() if side.length_squared() > 0.0001 else x.basis.x
	var rear: = mid + ax * 0.26
	var front: = mid - ax * 0.12
	var up: = Vector3.UP * 0.06
	return [[front + up, Vector3.DOWN, ax, Vector3(0.7, -0.5, 0.2), 1.0], 
		[rear + up, Vector3.DOWN, ax, Vector3(-0.7, -0.5, 0.1), 1.0]]


func _rail_clamp(l: AtgmLauncher) -> Vector3:
	return l.can_mounted() * Vector3(0.06, 0.07, 0.3)


func _setting_hands(l: AtgmLauncher, t: float) -> Array:
	var out: Array = [null, null]
	var tm = team
	if role == 0:
		if t >= 0.9 and t < 3.5:

			var bf: = _bundle_now(l, t)
			var top: = bf * Vector3(-0.08, 0.24, -0.05)
			var side: = bf * Vector3(0.18, -0.1, -0.08)
			out[SoldierPose.RIGHT] = [top, Vector3.DOWN, bf.basis.x, Vector3(-0.8, 0.3, -0.3), 1.0]
			out[SoldierPose.LEFT] = [side, Vector3.DOWN, bf.basis.y, Vector3(0.7, -0.2, 0.2), 1.0]
		elif t >= 3.5 and t < 5.0:
			var th: = l.tripod.global_transform * Vector3(0.0, 0.5, 0.0)
			var tl: = l.tripod.global_transform * Vector3(0.0, 0.3, 0.0)
			out[SoldierPose.RIGHT] = [th, Vector3.DOWN, l.tripod.global_transform.basis.x, Vector3(-0.7, -0.4, 0.0), 1.0]
			out[SoldierPose.LEFT] = [tl, Vector3.DOWN, l.tripod.global_transform.basis.y, Vector3(0.7, -0.5, 0.1), 1.0]
		elif t >= 5.0 and t < 8.4:
			var hub: = l.up(Vector3(0.0, 0.62, 0.0))
			out[SoldierPose.RIGHT] = [hub, Vector3.DOWN, l.base.basis.x, Vector3(-0.7, -0.4, 0.0), 1.0]
			var leg: = _leg_in_hand(tm, t)
			if leg >= 0:
				var mid: = l.tripod.global_transform * l.leg_mid_local(leg)
				out[SoldierPose.LEFT] = [mid, (mid - hub).normalized(), Vector3.UP, Vector3(0.8, -0.4, 0.2), 1.0]
			else:
				out[SoldierPose.LEFT] = [hub + l.base.basis.x * -0.08, Vector3.DOWN, l.base.basis.z, 
					Vector3(0.7, -0.4, 0.1), 1.0]
		elif t >= 8.4 and t < 11.0:
			var x: = l.clu.global_transform
			out[SoldierPose.RIGHT] = [x * AtgmLauncher.mount_mark("CluCarry"), Vector3.DOWN, x.basis.x, 
				Vector3(-0.6, -0.2, 0.0), 1.0]
			out[SoldierPose.LEFT] = [x * AtgmLauncher.mount_mark("GripL"), x.basis.x, x.basis.y, 
				Vector3(0.7, -0.5, 0.0), 1.0]
		elif t >= 11.0 and t < 14.6:
			var x2: = l.clu.global_transform
			out[SoldierPose.LEFT] = [x2 * AtgmLauncher.mount_mark("GripL"), x2.basis.x, x2.basis.y, 
				Vector3(0.7, -0.5, 0.0), 1.0]
			var c: = seg(t, 12.6, 13.4)
			var rest: = x2 * AtgmLauncher.mount_mark("CluCarry")
			out[SoldierPose.RIGHT] = [rest.lerp(_rail_clamp(l), c), Vector3.DOWN, x2.basis.z, 
				Vector3(-0.7, -0.4, 0.0), 1.0]
		elif t >= 14.6 and t < 17.2:
			var x3: = l.clu.global_transform
			var lens: = x3 * (AtgmLauncher.mount_mark("CluCarry") + Vector3(0.0, -0.22, -0.18))
			var panel: = x3 * (AtgmLauncher.mount_mark("GripR") + Vector3(-0.06, 0.04, -0.1))
			var lk: = bump(t, 14.6, 15.0, 15.4, 15.8)
			var rk: = bump(t, 15.6, 16.0, 16.4, 16.9)
			out[SoldierPose.LEFT] = [lens, - x3.basis.z, x3.basis.x, Vector3(0.7, -0.4, 0.1), lk]
			out[SoldierPose.RIGHT] = [panel, x3.basis.x, x3.basis.y, Vector3(-0.7, -0.5, 0.0), rk]
		return out

	if t >= 0.9 and t < 3.7 and tm.back_can:
		var n: = _node(l, Piece.CAN_B)
		if n != null and n.visible:
			return _carry_hands(l, Piece.CAN_B)
	elif t >= 3.7 and t < 6.0 and tm.back_can:

		var g: = can_on_ground(l, tm.spare_l)
		var mid: = g * _mid(Piece.CAN_B)
		var ax: = g.basis.z
		var tug: = 0.05 * sin(t * 9.0) * bump(t, 4.0, 4.3, 5.4, 5.8)
		out[SoldierPose.LEFT] = [mid - ax * (0.42 + tug) + Vector3.UP * 0.07, ax, Vector3.UP, 
			Vector3(0.7, -0.5, 0.2), 1.0]
		out[SoldierPose.RIGHT] = [mid + ax * (0.42 + tug) + Vector3.UP * 0.07, - ax, Vector3.UP, 
			Vector3(-0.7, -0.5, 0.1), 1.0]
	elif t >= 11.0 and t < 14.4:
		var piece: = Piece.CAN_A if tm.bundle_can else Piece.CAN_B
		return _carry_hands(l, piece)
	return out


func _packing_hands(l: AtgmLauncher, t: float) -> Array:
	var out: Array = [null, null]
	var tm = team
	if role == 0:
		if t >= 1.5 and t < 3.0:
			var x: = l.clu.global_transform
			out[SoldierPose.RIGHT] = [x * AtgmLauncher.mount_mark("CluCarry"), Vector3.DOWN, x.basis.x, 
				Vector3(-0.6, -0.2, 0.0), 1.0]
			out[SoldierPose.LEFT] = [x * AtgmLauncher.mount_mark("GripL"), x.basis.x, x.basis.y, 
				Vector3(0.7, -0.5, 0.0), 1.0]
		elif t >= 3.0 and t < 4.9:
			var hub: = l.up(Vector3(0.0, 0.62, 0.0))
			out[SoldierPose.RIGHT] = [hub, Vector3.DOWN, l.base.basis.x, Vector3(-0.7, -0.4, 0.0), 1.0]
			var leg: = _leg_in_hand(tm, t)
			if leg >= 0:
				var mid: = l.tripod.global_transform * l.leg_mid_local(leg)
				out[SoldierPose.LEFT] = [mid, (mid - hub).normalized(), Vector3.UP, Vector3(0.8, -0.4, 0.2), 1.0]
		elif t >= 4.9 and t < 5.4:
			var th: = l.tripod.global_transform * Vector3(0.0, 0.5, 0.0)
			out[SoldierPose.RIGHT] = [th, Vector3.DOWN, l.tripod.global_transform.basis.x, Vector3(-0.7, -0.4, 0.0), 1.0]
		elif t >= 5.4 and t < 6.6:
			var bf: = _bundle_now(l, t)
			out[SoldierPose.RIGHT] = [bf * Vector3(-0.08, 0.24, -0.05), Vector3.DOWN, bf.basis.x, 
				Vector3(-0.8, 0.3, -0.3), 1.0]
			out[SoldierPose.LEFT] = [bf * Vector3(0.18, -0.1, -0.08), Vector3.DOWN, bf.basis.y, 
				Vector3(0.7, -0.2, 0.2), 1.0]
		return out
	if t >= 0.2 and t < 2.4 and tm.rail != AtgmTeam.Rail.EMPTY:
		return _carry_hands(l, Piece.CAN_A)
	if t >= 2.4 and t < 4.8 and tm.ground_can:
		return _carry_hands(l, Piece.CAN_B)
	return out




func _bundle_now(l: AtgmLauncher, _t: float) -> Transform3D:
	var x: = l.clu.global_transform
	var rel: = in_bundle(Piece.CLU, Transform3D.IDENTITY)
	return x * rel.affine_inverse()




func _refresh() -> void :
	var f: = Engine.get_process_frames()
	if f == _plan_frame and not _plan.is_empty():
		return
	_plan_frame = f
	var now: = Time.get_ticks_usec()
	var dt: = clampf(float(now - _usec) * 1e-06, 0.0, 0.1) if _usec > 0 else 0.0
	_usec = now
	var b: = _body_plan()
	var want_w: float = b.w
	w = move_toward(w, want_w, dt / EASE) if dt > 0.0 else want_w
	hands = move_toward(hands, float(b.hands), dt / (EASE * 0.6)) if dt > 0.0 else float(b.hands)
	_plan = [b]
	if _pose != null:
		_pose.atgm_w = w
		_pose.atgm_hands = hands

	var g: bool = bool(b.glass) and team.deployed and man != null and not man.dead
	if g != _glass and man != null and is_instance_valid(man):
		_glass = g
		var at: Vector3 = team.target.global_position + Vector3.UP if team.target != null\
		and is_instance_valid(team.target) else team.launcher.world(Vector3(0.0, 1.2, -60.0))
		man.set_glassing(at, g)
	elif g and man != null and team.target != null and is_instance_valid(team.target):
		man.glass_at = team.target.global_position + Vector3.UP





	if not g and not old_glass_hang and float(b.hands) > 0.0 and man != null and is_instance_valid(man):
		var bn = man._binos
		if bn != null and is_instance_valid(bn) and (bn as Node3D).visible:
			(bn as Node3D).visible = false




func pose_body(p: SoldierPose, skel: Skeleton3D, _w_in: float) -> void :
	if team == null or not is_instance_valid(team):
		return
	_refresh()
	if w <= 0.002 or _plan.is_empty():
		return
	var b: Dictionary = _plan[0]
	var kn: float = float(b.kneel) * w
	var se: float = float(b.seat) * w
	if kn > 0.002 or se > 0.002:
		p._center_body(skel, maxf(kn, se))
	if kn > 0.002:
		p._kneel(skel, kn)
	if se > 0.002:
		p._apply_seated(skel, se)
	var inv: = skel.global_transform.affine_inverse()
	var share: = 1.0 / float(maxi(p._spine.size(), 1))

	var turn_to: Vector3 = b.turn_to
	if turn_to != Vector3.INF and p._hips >= 0:
		var hips: = skel.get_bone_global_pose(p._hips).origin
		var to: = inv * turn_to - hips
		to.y = 0.0
		if to.length_squared() > 0.0001:
			var yaw: = clampf(atan2(to.x, to.z), -1.1, 1.1) * 0.55
			for bone in p._spine:
				p._rotate_global(skel, bone, Vector3.UP, yaw * w * share)

	var fold: float = deg_to_rad(float(b.fold)) * w
	if fold > 0.0005:
		for bone in p._spine:
			p._rotate_global(skel, bone, SoldierPose.PITCH_FWD_AXIS, fold * share)
	var eye_on: float = float(b.eye_on) * w
	if eye_on > 0.002:
		_eye_to_sight(p, skel, eye_on)
	elif b.look != Vector3.INF:
		_look(p, skel, b.look, w * 0.85)




func _eye_to_sight(p: SoldierPose, skel: Skeleton3D, k: float) -> void :
	var l: AtgmLauncher = team.launcher
	if l == null or p._head < 0 or p._spine.is_empty():
		return
	var xf: = skel.global_transform
	var inv: = xf.affine_inverse()
	var want_w: = l.eye_point() - l.bore() * 0.05
	var share: = 1.0 / float(p._spine.size())
	for _pass in 3:
		var head_w: = xf * skel.get_bone_global_pose(p._head).origin
		var err: = want_w - head_w
		var hips_w: = xf * skel.get_bone_global_pose(p._hips).origin
		var lever: = maxf(head_w.distance_to(hips_w), 0.3)

		var fwd: = - man.global_transform.basis.z
		fwd.y = 0.0
		fwd = fwd.normalized()
		var reach: = err.dot(fwd) - err.y * 0.6
		var bend: = clampf(reach / lever, -0.25, 0.45) * k
		for bone in p._spine:
			p._rotate_global(skel, bone, SoldierPose.PITCH_FWD_AXIS, bend * share)

		var side: = err - fwd * err.dot(fwd)
		side.y = 0.0
		var left_w: = (xf.basis.x).normalized()
		var swing: = clampf(side.dot(left_w) / lever, -0.4, 0.4) * k
		for bone in p._spine:
			p._rotate_global(skel, bone, Vector3.UP, swing * share)
	_look(p, skel, l.eye_point() + l.bore() * 8.0, k)



func _look(p: SoldierPose, skel: Skeleton3D, at: Vector3, k: float) -> void :
	if p._head < 0 or p._neck < 0 or k <= 0.002:
		return
	var inv: = skel.global_transform.affine_inverse()
	var hp: = skel.get_bone_global_pose(p._head)
	var dev: = (hp.basis * skel.get_bone_global_rest(p._head).basis.inverse()).orthonormalized()
	var face: = dev * SoldierPose.FWD
	var want: = inv * at - hp.origin
	if want.length_squared() < 1e-06:
		return
	want = want.normalized()
	var axis: = face.cross(want)
	var s: = axis.length()
	if s < 0.0001:
		return
	var ang: = minf(atan2(s, face.dot(want)), deg_to_rad(65.0)) * k
	axis /= s
	p._rotate_global(skel, p._neck, axis, ang * 0.4)
	p._rotate_global(skel, p._head, axis, ang * 0.6)




func pose_arms(p: SoldierPose, skel: Skeleton3D, _w_in: float) -> void :
	if team == null or not is_instance_valid(team) or hands <= 0.002 or _plan.is_empty():
		return
	var plan: = _hand_plan(_plan[0])
	var inv: = skel.global_transform.affine_inverse()
	for i in 2:
		var h = plan[i]
		if h == null:
			continue
		var k: float = float(h[4]) * hands
		if k <= 0.002:
			continue
		_grip(p, skel, i, inv * (h[0] as Vector3), (inv.basis * (h[1] as Vector3)).normalized(), 
			(inv.basis * (h[2] as Vector3)).normalized(), h[3], k)





func _grip(p: SoldierPose, skel: Skeleton3D, arm: int, at: Vector3, palm: Vector3, 
		round: Vector3, pole: Vector3, k: float) -> void :
	if arm < 0 or arm >= p._hand.size() or p._hand[arm] < 0:
		return
	var P: = palm.normalized() if palm.length_squared() > 1e-08 else Vector3.DOWN
	var T: = round - P * round.dot(P)
	if T.length_squared() < 1e-06:
		T = P.cross(Vector3.UP) if absf(P.y) < 0.9 else P.cross(Vector3.FORWARD)
	T = T.normalized()
	var L: = P.cross(T) if arm == SoldierPose.RIGHT else T.cross(P)
	var u: = 1.0 / Soldier.MODEL_SCALE
	var wrist: = at - L * SoldierPose.FIST.x * u - P * SoldierPose.FIST.y * u
	p._solve_arm_to(skel, arm, wrist, pole, k)
	var hb: int = p._hand[arm]
	var rest: = skel.get_bone_global_rest(hb).basis
	var fist: = SoldierPose.FIST_REST_R if arm == SoldierPose.RIGHT else SoldierPose.FIST_REST_L
	var want: = (Basis(L, P, T) * fist * rest).orthonormalized()
	var hp: = skel.get_bone_global_pose(hb)
	hp.basis = hp.basis.orthonormalized().slerp(want, clampf(k, 0.0, 1.0))
	skel.set_bone_global_pose(hb, hp)
