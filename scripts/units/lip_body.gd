class_name LipBody
extends RefCounted































const LT: = preload("res://scripts/units/lip_take.gd")

const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")
const CROUCH_TAKE: = preload("res://scripts/units/crouch_take.gd")

enum Act{NONE, HOLD, UP, AIM, DOWN}


const XF: = 0.25

const HAND_IN: = 0.45
const HAND_OUT: = 0.6


const GRACE: = 0.4


const FIT: = Vector2(1.0, 1.26)



const FACE_GAP: = 0.06
const KNELT_REACH: = 0.12
const DRAW_MAX: = 0.45

const AIM_RATE: = 4.0

var man: Soldier = null
var act: = Act.NONE
var row: LT.Row = null
var t: = 0.0
var _from_row: LT.Row = null
var _from_t: = 0.0
var _xf: = 1.0
var _slot: = 0
var _spliced: = false
var _node: Array = [null, null]
var _clip: Array = [&"", &""]
var _w: = 0.0
var _w_set: = -1.0
var _x_set: = -1.0
var _off_t: = 0.0
var _hand_in_due: = false
var _hand_out_due: = false
var _tree_due: = false

var aim_w: = 0.0
var draw: = Vector3.ZERO






const OUT_WAIT_MS: = 250

static var out_wait_on: = not UserArgs.args.has("--oldhandout")
var _out_msec: = 0

static var stats: = {"acts": 0, "rises": 0, "lowers": 0, "aims": 0, "spliced": 0, "ended": 0, "rounds_held": 0, "no_copy": 0}


func _init(p_man: Soldier) -> void :
	man = p_man


func active() -> bool:
	return act != Act.NONE



func can_fire() -> bool:
	if act == Act.NONE or _hand_in_due:
		return true
	if act == Act.AIM:
		return true
	if act == Act.UP and row != null and t >= LT.rise_clear_t:
		return true
	TickCrew.stat(stats, "rounds_held")
	return false





static func wants(brain) -> bool:
	if not LT.enabled or not LT.ready():
		return false



	if CROUCH_TAKE.enabled:
		return false
	var st: int = brain.state
	if st != SoldierBrain.State.IN_COVER and st != SoldierBrain.State.PEEK:
		return false
	if not fits(brain, brain.cp):
		return false
	var s: Soldier = brain.body
	if s.reloading or s.throwing or s.blind_fire or s.firing_rpg or s.in_melee or s.mounting_weapon\
	or s.digging or s.aiding or s.on_gun != null or s.carrier != null or s.surrendered or s.seated\
	or (s.prone != null and s.prone.active()):
		return false
	return true





static func fits(brain, cp) -> bool:
	if cp == null or cp.carrier != null or cp.upper or cp.window or cp.is_tree() or brain.body.below:
		return false
	if brain.trench_fight():
		return false
	var dug: bool = cp.kind == CoverPoint.Kind.TRENCH or (cp.kind == CoverPoint.Kind.LOW and brain._is_dug(cp))
	if not dug:
		return false
	if brain.body.cls.has_bipod and brain.mountable_cover(cp):
		return false
	var fs = brain.fight_slot()
	var crest: Vector3 = brain.fight_crest()
	if fs == null or crest.y == INF:
		return false
	var h: float = crest.y - fs.position.y
	return h >= FIT.x and h <= FIT.y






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



	var bb: = man.blind_body as BlindBody
	if act != Act.NONE and BlindBody.hand_over_on and bb != null and bb.hides_set():
		_end(true)
		_publish(p)
		return
	if man.lip_on:
		_off_t = 0.0
	else:
		_off_t += delta
	var on: = man.lip_on or (act != Act.NONE and _off_t < GRACE)
	var up: = man.lip_up and man.lip_on
	match act:
		Act.NONE:
			if not (man.lip_on and LT.ready() and _start(up)):
				_publish(p)
				return
		Act.HOLD:
			if not on:
				_end()
			elif up and not _hand_in_due:
				_go_up()
		Act.UP, Act.AIM:
			if not up and not _hand_in_due:
				_go_down()
		Act.DOWN:
			if up and on:
				_go_up()
	_step(delta)
	if act != Act.NONE and not _tree_due:
		_write()
	_publish(p)




func _start(up: bool) -> bool:
	if not _spliced and not _splice():
		return false
	var first: = LT.row("rise") if up else LT.row("kneel")
	if first == null:
		return false
	row = first
	t = 0.0
	act = Act.UP if up else Act.HOLD
	_from_row = null
	_xf = 1.0

	_tree_due = true
	man._pose.request_snapshot()
	_hand_in_due = true
	_w = 0.0
	TickCrew.stat(stats, "acts")
	if up:
		TickCrew.stat(stats, "rises")
	return true


func _go_up() -> void :
	var r: = LT.row("rise")
	if r == null:
		return
	var at: = 0.0
	if act == Act.DOWN and row != null:
		at = _match(r, row.hips_at(t).y)
	_cross(r, at)
	act = Act.UP
	TickCrew.stat(stats, "rises")


func _go_down() -> void :
	var r: = LT.row("lower")
	if r == null:
		_end()
		return
	var at: = 0.0
	if act == Act.UP and row != null:
		at = _match(r, row.hips_at(t).y)
	_cross(r, at)
	act = Act.DOWN
	TickCrew.stat(stats, "lowers")




static func _match(r: LT.Row, y: float) -> float:
	var best: = 0.0
	var best_d: = INF
	for i in r.n:
		var d: = absf(r.hips[i].y - y)
		if d < best_d:
			best_d = d
			best = r.length * float(i) / float(maxi(r.n - 1, 1))
	return best


func _cross(to: LT.Row, at: float) -> void :
	_from_row = row
	_from_t = t
	_xf = 0.0
	row = to
	t = at
	_slot = 1 - _slot
	_set_clip(_slot, row.clip)


func _step(delta: float) -> void :
	var p: SoldierPose = man._pose
	if _tree_due and ( not _hand_in_due or p.snap_fresh()):
		_set_clip(_slot, row.clip)
		_tree_due = false
	if _hand_in_due and p.snap_fresh():

		p.start_snapshot_fade(HAND_IN, true, true, true, SoldierPose.SNAP_SMOOTH, false, 1)
		_hand_in_due = false
		_w = 1.0
		var cb: CoverBody = man.cover_body
		if cb != null and cb.mine and cb.active():
			cb.cut()
	if _hand_out_due:
		if p.snap_fresh():
			p.start_snapshot_fade(HAND_OUT, true, true, true, SoldierPose.SNAP_SMOOTH, false, -1)
			_hand_out_due = false
			act = Act.NONE
			_w = 0.0
			_from_row = null
			_xf = 1.0
			aim_w = 0.0
			draw = Vector3.ZERO
			TickCrew.stat(stats, "ended")



			if not UserArgs.args.has("--oldtakeoff"):
				_write()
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
	if _from_row != null and _from_row.loop:
		_from_t = fposmod(_from_t + delta, _from_row.length)
	elif _from_row != null:
		_from_t = minf(_from_t + delta, _from_row.length)
	match act:
		Act.HOLD, Act.AIM:
			t = fposmod(t + delta, row.length)
		Act.UP:
			t += delta
			if t >= row.length:
				var a: = LT.row("aim")
				if a != null:
					_cross(a, 0.0)
					act = Act.AIM
					TickCrew.stat(stats, "aims")
				else:
					t = row.length
		Act.DOWN:
			t += delta
			if t >= row.length:
				t = row.length
				var k: = LT.row("kneel")
				if man.lip_on and k != null:
					_cross(k, 0.0)
					act = Act.HOLD
				else:
					_end()

	var want_aim: = 0.0
	if act == Act.AIM:
		want_aim = 1.0
	elif act == Act.UP and row != null:
		want_aim = clampf((t - LT.rise_clear_t) / maxf(row.length - LT.rise_clear_t, 0.05), 0.0, 1.0)
	aim_w = move_toward(aim_w, want_aim, delta * AIM_RATE)

	draw = draw.lerp(_lip_shift(), clampf(delta * 6.0, 0.0, 1.0))



func _lip_shift() -> Vector3:
	if act == Act.NONE or _hand_out_due:
		return Vector3.ZERO
	var c: Vector3 = man.brace_at
	if c.x == INF:
		return Vector3.ZERO
	var d: = Vector3(c.x - man.global_position.x, 0.0, c.z - man.global_position.z)
	var dist: = d.length()
	if dist < 0.05:
		return Vector3.ZERO
	return d / dist * clampf(dist - (KNELT_REACH + FACE_GAP), 0.0, DRAW_MAX)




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
	aim_w = 0.0
	draw = Vector3.ZERO
	TickCrew.stat(stats, "ended")
	_write()


func _publish(p: SoldierPose) -> void :
	var on: = act != Act.NONE
	p.lip_take_w = _w if on else 0.0
	p.lip_take_aim = aim_w * p.lip_take_w if on else 0.0
	p.lip_ref = self if on else null
	if not on:
		p.lip_draw = Vector3.ZERO
		return
	var sk: = p.get_skeleton()
	if sk == null:
		return
	var inv: = sk.global_transform.affine_inverse()
	p.lip_draw = inv.basis * draw
	if p.aim_target != Vector3.ZERO:
		p.lip_aim_local = inv * p.aim_target



func _write() -> void :
	var tree: = man._tree
	if tree == null or not _spliced:
		return
	if act != Act.NONE and row != null:
		tree.set(StringName("parameters/lseek%d/seek_request" % _slot), t)
		if _from_row != null and _xf < 1.0:
			tree.set(StringName("parameters/lseek%d/seek_request" % (1 - _slot)), _from_t)
	var x: = float(_slot) if _xf >= 1.0 else lerpf(float(1 - _slot), float(_slot), _xf)
	if x != _x_set:
		_x_set = x
		tree.set(&"parameters/lab/blend_amount", x)
	if _w != _w_set:
		_w_set = _w
		tree.set(&"parameters/lmix/blend_amount", _w)


func _set_clip(i: int, clip: StringName) -> void :
	if _node[i] == null or _clip[i] == clip:
		return
	(_node[i] as AnimationNodeAnimation).animation = StringName("robot/" + String(clip))
	_clip[i] = clip




func _splice() -> bool:
	var tree: = man._tree
	if tree == null:
		return false
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null:
		return false
	if root.has_node(&"lmix"):
		for i in 2:
			_node[i] = root.get_node(StringName("lact%d" % i))
			_clip[i] = &""
		_spliced = _node[0] != null and _node[1] != null
		return _spliced
	if not root.has_node(&"dmix"):
		return false
	var first: = LT.row("kneel")
	if first == null:
		return false
	for i in 2:
		var a: = AnimationNodeAnimation.new()
		a.animation = StringName("robot/" + String(first.clip))
		var hold: = AnimationNodeTimeScale.new()
		var seek: = AnimationNodeTimeSeek.new()
		seek.explicit_elapse = false
		root.add_node(StringName("lact%d" % i), a)
		root.add_node(StringName("lhold%d" % i), hold)
		root.add_node(StringName("lseek%d" % i), seek)
		root.connect_node(StringName("lhold%d" % i), 0, StringName("lact%d" % i))
		root.connect_node(StringName("lseek%d" % i), 0, StringName("lhold%d" % i))
		_node[i] = a
		_clip[i] = first.clip
	root.add_node(&"lab", AnimationNodeBlend2.new())
	root.connect_node(&"lab", 0, &"lseek0")
	root.connect_node(&"lab", 1, &"lseek1")
	root.add_node(&"lmix", AnimationNodeBlend2.new())
	root.connect_node(&"lmix", 1, &"lab")
	if not ACT_SPLICE.insert(root, &"lmix", ACT_SPLICE.two_slots("l", &"lmix")):
		return false
	tree.set(&"parameters/lhold0/scale", 0.0)
	tree.set(&"parameters/lhold1/scale", 0.0)
	tree.set(&"parameters/lab/blend_amount", 0.0)
	tree.set(&"parameters/lmix/blend_amount", 0.0)
	_w_set = 0.0
	_x_set = 0.0
	_spliced = true
	TickCrew.stat(stats, "spliced")
	return true
