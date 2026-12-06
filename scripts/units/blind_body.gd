class_name BlindBody
extends RefCounted




































const BT: = preload("res://scripts/units/blind_take.gd")
const RIFLE_SLUNG: = preload("res://scripts/units/rifle_slung.gd")

const BP: = preload("res://scripts/units/blind_pose.gd")


var floor_now: = 0.0


static func floor_of(s: Soldier) -> float:
	var d: = s.blind_aim - (s.global_position + Vector3.UP * 1.4)
	var flat: = Vector2(d.x, d.z).length()
	if flat < 0.5:
		return 0.0
	return clampf(atan2(d.y, flat), -0.6, 0.0)


static var hand_over_on: = not UserArgs.args.has("--oldblindhand")

enum Act{NONE, UP, FIRE, LOOP, DOWN, HOLD}



const GRACE: = 0.35

const XF: = 0.25


const HAND_IN: = 0.4


const HAND_OUT: = 0.8


const HOLD_MAX: = 6.0



const TURN_LEAD: = 1.0
var _from_cover: = false
var lead: = 0.0

const KNEEL_AT: = 0.5
const KNEEL_SPEED: = 0.35

const SIDE_KNEEL_SPEED: = 1.7

const UPPER_BONES: Array[String] = ["Spine", "Chest", "UpperChest", "Neck", "Head", "Jaw", "LeftEye", "RightEye", 
	"LeftShoulder", "RightShoulder", "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", 
	"LeftHand", "RightHand"]
const FINGER_WORDS: Array[String] = ["Thumb", "Index", "Middle", "Ring", "Little"]

var man: Soldier = null
var act: = Act.NONE
var upper: = false
var set_n: = 1
var row: BT.Row = null
var t: = 0.0

var _from_row: BT.Row = null
var _from_t: = 0.0
var _xf: = 1.0
var _slot: = 0
var _spliced: = false
var _node: Array = [null, null]
var _clip: Array = [&"", &""]
var _w: = 0.0
var _w_set: = -1.0
var _x_set: = -1.0
var _upper_set: = -1
var _hold_t: = 0.0
var _spell_seen: = -1

var chest_q: = Quaternion.IDENTITY
var chest_p: = Vector3.ZERO






const OUT_WAIT_MS: = 250

static var out_wait_on: = not UserArgs.args.has("--oldhandout")
var _out_msec: = 0

static var stats: = {"acts": 0, "knelt": 0, "upper": 0, "loops": 0, "spliced": 0, "rises": 0, "turned": 0, "no_copy": 0}


func _init(p_man: Soldier) -> void :
	man = p_man


func active() -> bool:
	return act != Act.NONE




func handing_out() -> bool:
	return _hand_out_due







func hides_set() -> bool:



	if out_wait_on and _hand_out_due:
		return act != Act.NONE and not man._pose.snap_fresh()
	return act != Act.NONE and not _hand_out_due and ( not _hand_in_due or man._pose.snap_fresh())






static func set_for(who_hash: int, spells: int) -> int:
	return 1 + ((who_hash + spells) % 2)


static func _who(s: Soldier) -> int:



	var nm: = String(s.name)
	if s.net_puppet and nm.ends_with("_n"):
		nm = nm.left(nm.length() - 2)
	return absi(hash(nm))






static func moment(s: int, spell_t: float) -> Array:
	var cyc: = BT.row("cycle")
	if cyc == null or cyc.length <= 0.1:
		return [null, 0.0]
	var i: = clampi(s - 1, 0, 1)


	return [cyc, fposmod(BT.c_entry[i] + maxf(spell_t, - rise_lead(i)), cyc.length)]





static func rise_lead(i: int) -> float:
	if not gate_on or i < 0 or i >= BT.c_up.size() or i >= BT.c_entry.size():
		return 0.0
	return maxf(BT.c_entry[i] - (BT.c_up[i] as Vector2).x, 0.0)


static func _spell_t(s: Soldier) -> float:
	return (SimClock.ms() - s._blind_started_msec) * 0.001



static func part_at(x: float) -> Array:
	for i in BT.c_fire.size():
		var f: Vector2 = BT.c_fire[i]
		if x >= f.x and x < f.y:
			return ["fire", i]
		var d: Vector2 = BT.c_down[i]
		if x >= d.x and x < d.y:
			return ["down", i]
		var u: Vector2 = BT.c_up[i]
		if x >= u.x and x < u.y:
			return ["up", i]
	return ["rest", 0 if BT.c_up.is_empty() or x < (BT.c_up[1] as Vector2).x else 1]






static func side(s: Soldier) -> bool:
	return absf(s.lean_amount) >= SoldierPose.SIDE_BLIND_LEAN * 0.66






static func _side_of(s: Soldier) -> bool:
	if gate_on and not s.net_puppet:
		return s.blind_side if s.blind_fire else s.blind_side_now()

	var b: = s.blind_body as BlindBody
	if b != null and b._copy_judged and b._copy_spell == s.blind_spells and side_take():
		return b._copy_side
	return side(s)



static func side_take() -> bool:
	return BP.side_take_on and BT.has_mirrors()




static func owns(s: Soldier) -> bool:

	return side_take() or not _side_of(s)





const HAND_KEEP: = 0.15


static func hand_now(s: Soldier) -> int:
	if not side_take() or not s.blind_side_now():
		return 0
	var right: = s.global_transform.basis.x
	var d3: = s.blind_aim - s.global_position
	d3.y = 0.0
	if s.blind_aim != Vector3.ZERO and d3.length_squared() > 0.25:
		right = Basis.looking_at(d3.normalized(), Vector3.UP).x
	var d: = Vector3(s.lean_axis.x, 0.0, s.lean_axis.z).normalized().dot(right)
	if absf(d) <= HAND_KEEP:
		return -1 if s.blind_left else 1
	return -1 if d < 0.0 else 1




static func _left_drawn(s: Soldier) -> bool:
	var b: = s.blind_body as BlindBody
	if b != null and b._copy_judged and b._copy_spell == s.blind_spells:
		return b._copy_left
	return Vector3(s.lean_axis.x, 0.0, s.lean_axis.z).dot(s.global_transform.basis.x) < -0.05







const COPY_HOLD_MS: = 100
var _copy_spell: = -1
var _copy_judged: = false
var _copy_side: = false
var _copy_left: = false
var _copy_msec: = 0
var _lean_prev: = 0.0


func _judge(now_ms: int) -> void :
	var lean: = absf(man.lean_amount)
	if _copy_spell != man.blind_spells:
		_copy_spell = man.blind_spells
		_copy_judged = false
		_copy_msec = now_ms
	if not _copy_judged and man.blind_fire:
		var falling: = lean < _lean_prev - 0.001
		var rising: = lean > _lean_prev + 0.001
		if side(man) and not falling:
			_copy_side = true
			_copy_judged = true
		elif now_ms - _copy_msec >= COPY_HOLD_MS:
			_copy_side = lean > 0.02 and rising
			_copy_judged = true
		if _copy_judged:
			_copy_left = _copy_side\
			and Vector3(man.lean_axis.x, 0.0, man.lean_axis.z).dot(man.global_transform.basis.x) < -0.05
	_lean_prev = lean




static func side_sgn(s: Soldier, _toward: Vector3) -> float:
	if not side_take() or not _side_of(s) or s.lean_axis.length_squared() < 0.01:
		return 0.0
	if gate_on and not s.net_puppet:
		return -1.0 if s.blind_left else 1.0
	return -1.0 if _left_drawn(s) else 1.0





static func _roll(s: Soldier, sg: float) -> float:
	var d: = Vector3(s.lean_axis.x, 0.0, s.lean_axis.z).dot(s.global_transform.basis.x)
	var a: = clampf(s.lean_amount, 0.0, 1.0) * smoothstep(0.0, Soldier.LEAN_SQUARE, absf(d))
	return sg * (SoldierPose.MAX_LEAN_ROLL * a
		+ BP.SIDE_LEAN * smoothstep(SoldierPose.SIDE_BLIND_LEAN * 0.33, SoldierPose.SIDE_BLIND_LEAN, a))




static var _lean_drop: = -1.0


static func _lean_pivot_drop() -> float:
	if _lean_drop >= 0.0:
		return _lean_drop
	_lean_drop = 0.1 / Soldier.MODEL_SCALE
	var rig: = FluidTake.Rig.shared()
	if rig != null and rig.bones.has("Chest") and rig.bones.has("UpperChest") and SoldierPose.LEAN_SHARE.size() >= 2:
		var l1: float = rig.rest[int(rig.bones["Chest"])].origin.length()
		var l2: float = rig.rest[int(rig.bones["UpperChest"])].origin.length()
		_lean_drop = float(SoldierPose.LEAN_SHARE[0]) * (l1 + l2) + float(SoldierPose.LEAN_SHARE[1]) * l2
	return _lean_drop



static func _lead_of(s: Soldier) -> float:
	var b: = s.blind_body as BlindBody
	return b.lead if b != null and b.act != Act.NONE else 0.0






















static var gate_on: = not UserArgs.args.has("--oldblindgate")

const FACE_GATE: = deg_to_rad(24.0)

const FIRST_ROUND: = 0.06


const PUPPET_GRACE: = 0.15
var _pushed_msec: = -100000



static func can_fire(s: Soldier) -> bool:
	var st: = _spell_t(s) - _lead_of(s)
	var m: = moment(set_for(_who(s), s.blind_spells), st)
	if m[0] == null:
		return false
	var pa: = part_at(m[1])
	if str(pa[0]) != "fire":
		return false
	if not gate_on:
		return true
	return float(m[1]) - (BT.c_fire[int(pa[1])] as Vector2).x >= FIRST_ROUND














static var burst_fired_on: = not UserArgs.args.has("--oldblindburst")




static func in_burst(s: Soldier) -> bool:
	var m: = moment(set_for(_who(s), s.blind_spells), _spell_t(s) - _lead_of(s))
	return m[0] != null and str(part_at(m[1])[0]) == "fire"



static func burst_in_s(s: Soldier) -> float:
	var m: = moment(set_for(_who(s), s.blind_spells), _spell_t(s) - _lead_of(s))
	if m[0] == null:
		return 0.0
	var pa: = part_at(m[1])
	if str(pa[0]) != "fire":
		return 0.0
	return maxf(float(m[1]) - (BT.c_fire[int(pa[1])] as Vector2).x, 0.0)




static func burst_owed_s(s: Soldier) -> float:
	var st: = _spell_t(s) - _lead_of(s)
	var i: = clampi(set_for(_who(s), s.blind_spells) - 1, 0, 1)
	if i >= BT.c_fire.size() or i >= BT.c_entry.size():
		return 0.0
	if st < 0.0:

		return - st + (BT.c_fire[i] as Vector2).y - BT.c_entry[i]
	var m: = moment(i + 1, st)
	if m[0] == null:
		return 0.0
	var x: float = m[1]
	var pa: = part_at(x)
	var h: int = pa[1]
	if str(pa[0]) == "fire" or str(pa[0]) == "up":
		return maxf((BT.c_fire[h] as Vector2).y - x, 0.0)
	return 0.0





static func turn_ms(s: Soldier, toward: Vector3) -> int:
	var d: = toward - s.global_position
	d.y = 0.0
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	if d.length_squared() < 0.04 or f.length_squared() < 0.0004:
		return 0
	var err: = absf(f.normalized().signed_angle_to(d.normalized(), Vector3.UP))
	if err <= FACE_GATE:
		return 0
	var dt: = 1.0 / 60.0
	var t: = BodyTempo.REACT_ALERT if err > BodyTempo.REACT_ANGLE else 0.0
	var rate: = 0.0
	for k in 300:
		var r: = BodyTempo.yaw_step(err, rate, 0.0, dt, 1.0)
		err -= absf(r.x)
		rate = absf(r.y)
		t += dt
		if err <= FACE_GATE:
			break
	return roundi(t * 1000.0)



static func faces(s: Soldier, toward: Vector3) -> bool:
	if not gate_on:
		return true
	var d: = toward - s.global_position
	d.y = 0.0
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	if d.length_squared() < 0.0004 or f.length_squared() < 0.0004:
		return true
	return f.angle_to(d) <= FACE_GATE






static func muzzle(s: Soldier, toward: Vector3) -> Vector3:
	var p: SoldierPose = s._pose
	var m: = _now_firing(s)
	var r: BT.Row = m[0]
	if p == null or r == null:
		return s.global_position + Vector3.UP * 1.4
	var tt: float = m[1]
	var sg: = side_sgn(s, toward)
	var lift: = _lift(s, r, tt)
	var b: = Basis(r.rifle_at(tt))
	var wrist: = r.wrist_at(tt)
	var chest: = r.chest_p_at(tt)
	var grip: Vector3 = p.grip_r
	var tip: Vector3 = p.muzzle_local
	if sg < 0.0:

		b = BP.flip(b)
		wrist.x = - wrist.x
		chest.x = - chest.x
		grip.x = - grip.x
		tip.x = - tip.x
	wrist += lift
	if sg != 0.0:

		var pivot: = chest + lift - Vector3.UP * _lean_pivot_drop()
		var rz: = Basis(SoldierPose.FWD, _roll(s, sg))
		wrist = pivot + rz * (wrist - pivot)
		b = rz * b
	b = BP.level(b, floor_of(s))
	var local: = wrist + b * (tip - grip)
	return s.global_position + _facing(s, toward) * FluidTake.to_body(local)



static func bore(s: Soldier, toward: Vector3) -> Vector3:
	var m: = _now_firing(s)
	var r: BT.Row = m[0]
	if r == null:
		return (toward - s.global_position).normalized()
	var rb: = Basis(r.rifle_at(m[1]))
	var sg: = side_sgn(s, toward)
	if sg < 0.0:
		rb = BP.flip(rb)
	if sg != 0.0:
		rb = Basis(SoldierPose.FWD, _roll(s, sg)) * rb
	var z: = BP.level(rb, floor_of(s)).z
	return (_facing(s, toward) * Vector3( - z.x, z.y, - z.z)).normalized()




static func _now_firing(s: Soldier) -> Array:
	var m: = moment(set_for(_who(s), s.blind_spells), _spell_t(s) - _lead_of(s))
	if m[0] == null or part_at(m[1])[0] == "fire":
		return m
	var x: float = m[1]
	var next: = INF
	for f: Vector2 in BT.c_fire:
		var ahead: = fposmod(f.x - x, (m[0] as BT.Row).length)
		if ahead < next:
			next = ahead
	return [m[0], fposmod(x + next + 0.02, (m[0] as BT.Row).length)]



static func _facing(s: Soldier, toward: Vector3) -> Basis:


	if gate_on and faces(s, toward):
		return s.global_transform.basis.orthonormalized()
	var d: = toward - s.global_position
	d.y = 0.0
	if d.length_squared() < 0.0004:
		return s.global_transform.basis.orthonormalized()
	return Basis.looking_at(d.normalized(), Vector3.UP)




static func _lift(s: Soldier, r: BT.Row, tt: float) -> Vector3:
	var p: SoldierPose = s._pose
	var b: BlindBody = s.blind_body as BlindBody
	if b != null and b.upper and b.act != Act.NONE:
		if Engine.get_process_frames() - p.blind_lift_frame <= 3:
			return p.blind_lift
	if not wants_upper(s):
		return Vector3.ZERO


	var crouch: = s.crouch_amount
	if s.brace_at.x < INF:
		crouch = stance_for(s.brace_at.y - s.global_position.y, Vector2(s._planar_velocity.x, s._planar_velocity.z).length() > KNEEL_SPEED)
	var rest_y: = _rest_chest_y() - STOOD_DROP / Soldier.MODEL_SCALE
	var drop: = SoldierPose.HIP_DROP * CROUCH_GAIN * clampf(crouch, 0.0, 1.0)
	return Vector3(0.0, rest_y - drop - r.chest_p_at(tt).y, 0.0)


static var _rest_chest: = -1.0


static func _rest_chest_y() -> float:
	if _rest_chest >= 0.0:
		return _rest_chest
	var rig: = FluidTake.Rig.shared()
	if rig == null:
		return 1.25
	var ch: int = rig.bones.get("UpperChest", rig.bones.get("Chest", -1))
	var x: = Transform3D.IDENTITY
	var b: = ch
	while b >= 0:
		x = rig.rest[b] * x
		b = rig.parent[b]
	_rest_chest = x.origin.y
	return _rest_chest




const CLEAR_KNELT: = 0.06
const CLEAR: = 0.16




const STOOD_DROP: = 0.03
const CROUCH_GAIN: = 1.65






static func stance_for(crest_h: float, upper_only: = false) -> float:
	var k: = Soldier.MODEL_SCALE
	var knelt_lo: = BT.muzzle_lo * k
	if not upper_only and knelt_lo - crest_h >= CLEAR_KNELT:
		return KNEEL_STANCE
	var stood_lo: = knelt_lo + (_rest_chest_y() - BT.chest_lo) * k - STOOD_DROP
	var c: = (stood_lo - (crest_h + CLEAR)) / (SoldierPose.HIP_DROP * k * CROUCH_GAIN)
	return clampf(c, 0.0, KNEEL_AT - 0.03)



const KNEEL_STANCE: = 0.55





static func wants_upper(s: Soldier) -> bool:
	var v: = s._planar_velocity






	var side_spell: = side_take() and _side_of(s)
	if Vector2(v.x, v.z).length() > (SIDE_KNEEL_SPEED if side_spell else KNEEL_SPEED):
		return true
	if side_spell:
		return false



	if s.brace_at.x < INF:
		return stance_for(s.brace_at.y - s.global_position.y) < KNEEL_AT
	return s.crouch_amount < KNEEL_AT






func push(delta: float) -> void :
	var p: SoldierPose = man._pose
	if p == null:
		return
	if man.dead or man.downed:


		if act != Act.NONE and p.downed >= 0.998:
			_end(true)
		_publish(p)
		return



	var ab = man.aid_body
	if act != Act.NONE and CoverBody.aid_hides_set_on and ab != null and bool(ab.owns) and float(ab.w) > 0.0:
		_end(true)
		_publish(p)
		return
	_pushed_msec = SimClock.ms()
	var copy: = gate_on and man.net_puppet
	var wants: = man.blind_fire or (SimClock.ms() - man._blind_last_active_msec) * 0.001\
	< GRACE + (PUPPET_GRACE if copy else 0.0)

	if wants and RIFLE_SLUNG.on_back(p):
		wants = false



	if wants and burst_fired_on and gate_on and act == Act.FIRE and not man.blind_fire:
		wants = false



	if wants and gate_on and act != Act.NONE and _side_of(man) and not side_take():
		wants = false



	var now_ms: = SimClock.ms()
	if man.blind_spells != _spells_last:
		_spells_last = man.blind_spells
		_spell_at_msec = now_ms

	var unjudged: = false
	if copy and side_take():
		_judge(now_ms)
		unjudged = man.blind_fire and not _copy_judged
	if act != Act.NONE and wants and not _hand_out_due and not _hand_in_due and not _mirror_due\
	and _mirror_want() != mirror\
	and (act == Act.HOLD or act == Act.UP or now_ms - _spell_at_msec < REMIRROR_MS):
		_remirror()
		_step(delta)
		if not _tree_due:
			_write()
		_publish(p)
		return
	match act:
		Act.NONE:
			if wants and not unjudged and BT.ready() and (side_take() or not _side_of(man)) and _start():
				pass
			else:
				_publish(p)
				return
		Act.UP, Act.FIRE, Act.LOOP:
			if not wants or man.blind_spells != _spell_seen:
				_lower()
		Act.DOWN:
			pass
		Act.HOLD:


			if man.blind_fire and not wants_upper(man) and not (gate_on and _side_of(man) and not side_take()):
				if man.blind_spells != _spell_seen:



					var ni: = set_for(_who(man), man.blind_spells) - 1
					if unjudged:
						pass
					elif not gate_on or _spell_t(man) >= - rise_lead(ni):
						lead = 0.0
						_rise()
				elif ( not _hand_in_due and not man._pose.snapshot_fading()) or _spell_t(man) >= lead:


					lead = minf(_spell_t(man), lead)
					_rise()
			elif man.blind_fire or _leave_hold():
				_end()
	_step(delta)

	if act != Act.NONE and not _tree_due:
		_write()
	_publish(p)




var mirror: = false
var _mirror_due: = false
var _mirror_msec: = 0
var _spells_last: = -1
var _spell_at_msec: = 0

const REMIRROR_MS: = 600




func _mirror_want() -> bool:
	if not side_take() or not man.blind_fire:
		return mirror if act != Act.NONE else false
	if gate_on and not man.net_puppet:
		return man.blind_left and _side_of(man)

	if _copy_judged and _copy_spell == man.blind_spells:
		return _copy_left
	return mirror if act != Act.NONE else false




func _remirror() -> void :
	_mirror_due = true
	_mirror_msec = SimClock.ms()
	man._pose.request_snapshot()
	TickCrew.stat(stats, "mirrored")



func _start() -> bool:
	if not _spliced and not _splice():
		return false
	set_n = set_for(_who(man), man.blind_spells)
	_spell_seen = man.blind_spells
	upper = wants_upper(man)
	mirror = _mirror_want()
	_mirror_due = false

	_from_cover = man._pose.cover_take_w > 0.3
	var hold: = BT.row("hold")
	lead = TURN_LEAD if _from_cover and not upper and hold != null else 0.0
	if lead > 0.0:
		row = hold
		t = 0.0
		act = Act.HOLD
		_hold_t = 0.0
		TickCrew.stat(stats, "turned")
	else:
		var m: = moment(set_n, _spell_t(man))
		row = m[0]
		t = m[1]
		if row == null:
			return false
		act = _act_of(t)
	_from_row = null
	_xf = 1.0



	_tree_due = true


	man._pose.request_snapshot()
	_hand_in_due = true
	_w = 0.0
	TickCrew.stat(stats, "acts")
	if upper:
		TickCrew.stat(stats, "upper")
	else:
		TickCrew.stat(stats, "knelt")
	return true


var _hand_in_due: = false
var _hand_out_due: = false
var _tree_due: = false




func _rise() -> void :
	set_n = set_for(_who(man), man.blind_spells)
	_spell_seen = man.blind_spells
	var m: = moment(set_n, _spell_t(man) - lead)
	var r: BT.Row = m[0]
	if r == null:
		_end()
		return
	_cross(r, m[1])
	act = _act_of(m[1])
	TickCrew.stat(stats, "acts")
	TickCrew.stat(stats, "knelt")
	TickCrew.stat(stats, "rises")



static func _act_of(x: float) -> Act:
	match str(part_at(x)[0]):
		"fire":
			return Act.FIRE
		"up":
			return Act.UP
	return Act.LOOP



func _leave_hold() -> bool:
	var v: = man._planar_velocity


	return Vector2(v.x, v.z).length() > KNEEL_SPEED or man.aiming or man.reloading or man.throwing\
	or man.firing_rpg or man.in_melee or man.mounting_weapon or man.digging or man.aiding\
	or man.carrier != null or man.seated or man.surrendered or man.on_gun != null\
	or (man.prone != null and man.prone.active()) or wants_upper(man) or _hold_t > HOLD_MAX





var _finish_at: = -1.0


func _lower() -> void :
	_finish_at = -1.0
	if row != null and row.key == "cycle":
		var pa: = part_at(t)
		var half: int = pa[1]
		match str(pa[0]):
			"rest":
				_to_rest()
				return
			"down":
				var dw: Vector2 = BT.c_down[half]
				_finish_at = (BT.c_cut[half] if upper else dw.y)
				if t >= _finish_at:
					_to_rest()
					return
				act = Act.DOWN
				return
			_:

				var down: = BT.row("down1")
				if down == null:
					_end()
					return
				_cross(down, 0.0)
				act = Act.DOWN
				return
	var dn: = BT.row("down1")
	if dn == null:
		_end()
		return
	_cross(dn, 0.0)
	act = Act.DOWN



func _to_rest() -> void :
	var h: = BT.row("hold")
	if upper or h == null:
		_end()
		return
	_cross(h, 0.0)
	act = Act.HOLD
	_hold_t = 0.0


func _cross(to: BT.Row, at: float) -> void :
	_from_row = row
	_from_t = t
	_xf = 0.0
	row = to
	t = at
	_slot = 1 - _slot
	_set_clip(_slot, row.clip)










static var settle_on: = not UserArgs.args.has("--oldsettle")


func settle() -> void :
	var p: SoldierPose = man._pose


	if not settle_on or p == null or man.dead or man.downed:
		return
	if _hand_over(p):

		if act != Act.NONE and not _tree_due:
			_write()
		_publish(p)



func _hand_over(p: SoldierPose) -> bool:
	var laid: = false
	if _tree_due and ( not _hand_in_due or p.snap_fresh()):
		_set_clip(_slot, row.clip)
		_set_upper(upper)
		_tree_due = false
	if _hand_in_due and p.snap_fresh():


		p.start_snapshot_fade(HAND_IN, true, true, true, SoldierPose.SNAP_SMOOTH, false, 1)
		_hand_in_due = false
		_w = 1.0
		laid = true
		var cb: CoverBody = man.cover_body
		if cb != null and cb.mine and cb.active():
			cb.cut()
	if _mirror_due and act != Act.NONE and row != null and (p.snap_fresh() or SimClock.ms() - _mirror_msec > OUT_WAIT_MS):

		var fresh: = p.snap_fresh()
		mirror = not mirror
		_mirror_due = false
		_set_clip(_slot, row.clip)
		if fresh:
			p.start_snapshot_fade(HAND_IN, true, true, true, SoldierPose.SNAP_SMOOTH, false, 1)
		laid = true
	elif _mirror_due and act != Act.NONE:
		p.keep_snapshot_fresh()
	if _hand_out_due and p.snap_fresh():

		p.start_snapshot_fade(HAND_OUT, true, true, true, SoldierPose.SNAP_SMOOTH, false, -1)
		_hand_out_due = false
		act = Act.NONE
		_w = 0.0
		_from_row = null
		_xf = 1.0
		laid = true





		if not UserArgs.args.has("--oldtakeoff"):
			_write()




	if laid and settle_on and man.cover_body != null:
		man.cover_body.push(0.0)
	return laid








const RISE_FACE: = deg_to_rad(40.0)
const RISE_HOLD_MAX: = 3.0
var _rise_wait: = 0.0
var _rise_st: = 0.0


func _rise_held(delta: float) -> bool:
	if not burst_fired_on or not gate_on:
		return false
	var m: = moment(set_n, _spell_t(man) - lead)
	if m[0] == null:
		return false


	var x: float = m[1]
	var at_start: = false
	for u: Vector2 in BT.c_up:
		if x >= u.x - 0.001 and x <= u.x + 0.12:
			at_start = true
	if not at_start:
		_rise_wait = 0.0
		return false
	if _rise_wait >= RISE_HOLD_MAX or _faces_within(man, man.blind_aim, RISE_FACE):
		return false
	if _rise_wait <= 0.0:



		_rise_st = maxf(_spell_t(man) - lead, - rise_lead(clampi(set_n - 1, 0, 1)))
		TickCrew.stat(stats, "rise_held")
	_rise_wait += delta
	return true



static func _faces_within(s: Soldier, toward: Vector3, most: float) -> bool:
	if toward == Vector3.ZERO:
		return true
	var d: = toward - s.global_position
	d.y = 0.0
	var f: = - s.global_transform.basis.z
	f.y = 0.0
	if d.length_squared() < 0.0004 or f.length_squared() < 0.0004:
		return true
	return f.angle_to(d) <= most


func _step(delta: float) -> void :
	var p: SoldierPose = man._pose
	var was_out: = _hand_out_due
	_hand_over(p)
	if was_out:
		if not _hand_out_due:
			pass
		elif out_wait_on and SimClock.ms() - _out_msec > OUT_WAIT_MS:

			TickCrew.stat(stats, "no_copy")
			_end(true)
		elif out_wait_on:
			p.keep_snapshot_fresh()
		return
	if _xf < 1.0:
		_xf = minf(1.0, _xf + delta / XF)
		if _xf >= 1.0:
			_from_row = null


	if act == Act.UP and _rise_held(delta):
		lead = _spell_t(man) - _rise_st
	match act:
		Act.UP, Act.FIRE, Act.LOOP:

			var m: = moment(set_n, _spell_t(man) - lead)
			var r: BT.Row = m[0]
			if r == null:
				_end(true)
				return
			if r != row:
				_cross(r, m[1])
			var was: = t
			t = m[1]
			if t < was - 1.0:
				TickCrew.stat(stats, "loops")
			act = _act_of(t)
		Act.DOWN:
			if row.key == "cycle":

				t = minf(t + delta, row.length)
				if t >= _finish_at or t >= row.length - 0.001:
					_to_rest()
				return
			t = minf(t + delta, row.length)
			if upper and t >= row.cut_t:

				_end()
			elif t >= row.length:

				_to_rest()
		Act.HOLD:
			t += delta
			_hold_t += delta




func _end(now: = false) -> void :
	var p: SoldierPose = man._pose

	if _hand_out_due and not now:
		return
	if p != null and not now and row != null:
		p.request_snapshot()
		_hand_out_due = true
		_out_msec = SimClock.ms()
		return
	act = Act.NONE
	_w = 0.0
	_from_row = null
	_xf = 1.0
	_hand_in_due = false
	_hand_out_due = false
	_tree_due = false
	_mirror_due = false
	_write()


func _publish(p: SoldierPose) -> void :
	floor_now = floor_of(man)
	p.blind_take_w = _w if act != Act.NONE else 0.0
	p.blind_take_up = 1.0 if upper else 0.0
	p.blind_ref = self if act != Act.NONE else null
	if act != Act.NONE and row != null:
		var q: = row.chest_at(t)
		var cp: = row.chest_p_at(t)
		if _from_row != null and _xf < 1.0:
			q = _from_row.chest_at(_from_t).slerp(q, _xf)
			cp = _from_row.chest_p_at(_from_t).lerp(cp, _xf)
		if mirror:
			q = BP.flip_q(q)
			cp.x = - cp.x
		chest_q = q
		chest_p = cp



func _write() -> void :
	var tree: = man._tree
	if tree == null or not _spliced:
		return
	if act != Act.NONE and row != null:
		tree.set(StringName("parameters/bseek%d/seek_request" % _slot), t)
		if _from_row != null and _xf < 1.0:
			tree.set(StringName("parameters/bseek%d/seek_request" % (1 - _slot)), _from_t)
	var x: = float(_slot) if _xf >= 1.0 else lerpf(float(1 - _slot), float(_slot), _xf)
	if x != _x_set:
		_x_set = x
		tree.set(&"parameters/bab/blend_amount", x)
	if _w != _w_set:
		_w_set = _w
		tree.set(&"parameters/bmix/blend_amount", _w)


func _set_clip(i: int, clip: StringName) -> void :

	if mirror:
		clip = BT.mirror_clip(clip)
	if _node[i] == null or _clip[i] == clip:
		return
	(_node[i] as AnimationNodeAnimation).animation = StringName("robot/" + String(clip))
	_clip[i] = clip


func _set_upper(on: bool) -> void :
	var v: = 1 if on else 0
	if v == _upper_set:
		return
	_upper_set = v
	var root: = man._tree.tree_root as AnimationNodeBlendTree
	if root != null and root.has_node(&"bmix"):
		(root.get_node(&"bmix") as AnimationNodeBlend2).filter_enabled = on




const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")





func _splice() -> bool:
	var tree: = man._tree
	if tree == null:
		return false
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null:
		return false
	if root.has_node(&"bmix"):
		for i in 2:
			_node[i] = root.get_node(StringName("bact%d" % i))
			_clip[i] = &""
		_spliced = _node[0] != null and _node[1] != null
		return _spliced

	if not root.has_node(&"dmix"):
		return false
	var first: = BT.row("up1")
	if first == null:
		return false
	for i in 2:
		var a: = AnimationNodeAnimation.new()
		a.animation = StringName("robot/" + String(first.clip))
		var hold: = AnimationNodeTimeScale.new()
		var seek: = AnimationNodeTimeSeek.new()
		seek.explicit_elapse = false
		root.add_node(StringName("bact%d" % i), a)
		root.add_node(StringName("bhold%d" % i), hold)
		root.add_node(StringName("bseek%d" % i), seek)
		root.connect_node(StringName("bhold%d" % i), 0, StringName("bact%d" % i))
		root.connect_node(StringName("bseek%d" % i), 0, StringName("bhold%d" % i))
		_node[i] = a
		_clip[i] = first.clip
	root.add_node(&"bab", AnimationNodeBlend2.new())
	root.connect_node(&"bab", 0, &"bseek0")
	root.connect_node(&"bab", 1, &"bseek1")
	var mix: = AnimationNodeBlend2.new()

	var lib_clip: Animation = BT.clip(first.key)
	if lib_clip != null:
		for tr in lib_clip.get_track_count():
			var path: = lib_clip.track_get_path(tr)
			var bone: = str(path).get_slice(":", 1)
			if _is_upper(bone):
				mix.set_filter_path(path, true)
	mix.filter_enabled = false
	root.add_node(&"bmix", mix)
	root.connect_node(&"bmix", 1, &"bab")


	if not ACT_SPLICE.insert(root, &"bmix", ACT_SPLICE.two_slots("b", &"bmix")):
		return false


	tree.set(&"parameters/bhold0/scale", 0.0)
	tree.set(&"parameters/bhold1/scale", 0.0)
	tree.set(&"parameters/bab/blend_amount", 0.0)
	tree.set(&"parameters/bmix/blend_amount", 0.0)
	_w_set = 0.0
	_x_set = 0.0
	_upper_set = 0
	_spliced = true
	TickCrew.stat(stats, "spliced")
	return true


static func _is_upper(bone: String) -> bool:
	if UPPER_BONES.has(bone):
		return true
	if bone.begins_with("Left") or bone.begins_with("Right"):
		for w in FINGER_WORDS:
			if bone.contains(w):
				return true
	return false
