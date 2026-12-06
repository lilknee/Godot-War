class_name CqbBody
extends RefCounted



















const CT: = preload("res://scripts/units/cqb_take.gd")
const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")
const CQB_POSE: = preload("res://scripts/units/cqb_pose.gd")

enum Act{NONE, PLAY, LEAVE}



const FADE_IN: = 0.45
const OUT_K: = 9.0
const MAX_SPEED: = 6.0


const DRAW_MAX: = 0.3

const SPLICE_FADE: = 0.3
const STUCK: = 0.45
const STUCK_T: = 0.6

var body: Soldier = null
var act: = Act.NONE
var row: CT.Row = null

var t: = 0.0
var rate: = 1.0

var frame: = Transform3D.IDENTITY
var w: = 0.0
var draw_off: = Vector3.ZERO
var why: = ""

var set_ref = null
var role: = ""
static var log_on: bool = CT.log_on


var puppet: = false

var _fade: = 0.0
var _wv: = 0.0
var _stuck_t: = 0.0
var _spliced: = false
var _node: Array = [null, null]
var _clip: Array = [&"", &""]
var _w_set: = -1.0


var _yaw0: = 0.0



var _v0: = Vector3.ZERO




var lay_off: = Vector3.ZERO
var lay_by: = 0.0

var lay_from: = 0.0

var buddy = null

var waiting: = false


var until: = INF
var until_why: = "his way on is blocked"


var solo: = false
var _hp0: = 0.0



const XFADE: = 0.35
var cur: = 0
var prev_row: CT.Row = null
var prev_t: = 0.0
var _xab: = 1.0


func _init(b: Soldier) -> void :
	body = b


func active() -> bool:
	return act != Act.NONE




func owns() -> bool:
	return act == Act.PLAY and not draw_only




var draw_only: = false



var draw_yaw: = 0.0

var _driven_at: = 0


var stair_y0: = 0.0
var stair_rise: = 0.0



var ground_loop: = Vector3.ZERO
var _ground_d: = 0.0
var _push_us: = 0
var _drill_at: = 0






func drive_loop(ta: float, tb: float, wa: float, delta: float) -> void :
	if act == Act.NONE or row == null:
		return
	t = clampf(ta, 0.0, row.length)
	prev_row = row
	prev_t = clampf(tb, 0.0, row.length)
	_xab = clampf(wa, 0.0, 1.0)
	_driven_at = Engine.get_physics_frames()
	draw_off = draw_off.lerp(Vector3.ZERO, minf(delta * OUT_K, 1.0))
	if act == Act.PLAY:
		_fade = minf(_fade + delta, FADE_IN)
		w = smoothstep(0.0, 1.0, _fade / FADE_IN)




static func _unsmooth(y: float) -> float:
	return 0.5 - sin(asin(clampf(1.0 - 2.0 * y, -1.0, 1.0)) / 3.0)


func drawn_w() -> float:
	return w



func play(r: CT.Row, f: Transform3D, t0: = 0.0, set_obj = null, role_name: = "") -> void :
	var prev: CT.Row = row
	var t_was: = t
	var act_was: = act
	row = r
	frame = f
	t = t0
	rate = 1.0
	act = Act.PLAY
	why = ""
	_fade = 0.0
	_wv = 0.0
	_stuck_t = 0.0
	set_ref = set_obj
	role = role_name
	_yaw0 = body.rotation.y if body != null else 0.0
	_v0 = body._planar_velocity if body != null else Vector3.ZERO

	var chained: = _spliced and prev != null and w > 0.05 and act_was != Act.NONE
	if chained:
		prev_row = prev
		prev_t = t_was
		cur = 1 - cur
		_xab = 0.0


		_fade = FADE_IN * _unsmooth(w) if act_was == Act.LEAVE else FADE_IN
	else:
		prev_row = null
		_xab = 1.0
	lay_off = Vector3.ZERO
	lay_by = 0.0
	lay_from = t0
	buddy = null
	waiting = false
	draw_only = false
	draw_yaw = 0.0
	stair_rise = 0.0
	ground_loop = Vector3.ZERO
	_ground_d = 0.0
	_push_us = 0
	until = INF
	until_why = "his way on is blocked"
	solo = set_obj == null
	_hp0 = body.hp if body != null else 0.0
	if log_on:
		print("[cqb] %s plays %s from %.2f s at (%.1f, %.1f)" % [body.name, r.name, t0, f.origin.x, f.origin.z])



func place_at(at_t: float) -> Vector3:
	var p: = row.at(at_t)
	var q: = frame * Vector3(p.x, 0.0, p.z)
	if lay_by > 0.0 and at_t < lay_by:
		q += lay_off * (1.0 - smoothstep(lay_from, lay_by, at_t))
	q.y = body.global_position.y
	return q



func yaw_at(at_t: float) -> float:
	var p: = row.at(at_t)
	var fwd: = frame.basis * Vector3(sin(p.y), 0.0, cos(p.y))
	return atan2(fwd.x, fwd.z)



func tick_puppet(delta: float) -> void :
	if act != Act.PLAY:
		return
	_fade = minf(_fade + delta, FADE_IN)
	w = smoothstep(0.0, 1.0, _fade / FADE_IN)



func tick(delta: float) -> void :
	if act != Act.PLAY:
		return


	waiting = buddy != null and buddy.waiting(delta)
	if waiting:


		_fade = maxf(_fade - delta, 0.0)
		w = smoothstep(0.0, 1.0, _fade / FADE_IN)
		return
	t += delta * rate
	_fade = minf(_fade + delta, FADE_IN)
	if _xab < 1.0:
		_xab = minf(_xab + delta / XFADE, 1.0)
		if _xab >= 1.0:
			prev_row = null
	w = smoothstep(0.0, 1.0, _fade / FADE_IN)
	if t >= row.length:
		t = row.length
		begin_leave("its end")
	elif t >= until:
		begin_leave(until_why)



func advance(delta: float) -> bool:
	var s: = body
	if s.dead or s.downed or s.blast_state != Soldier.Blast.NONE:
		drop("down" if not s.dead else "dead")
		return false
	tick(delta)

	if act == Act.PLAY and set_ref != null and set_ref.has_method("contact"):
		set_ref.contact(self)
	elif act == Act.PLAY and solo:
		var seen: bool = s.brain != null and is_instance_valid(s.brain) and s.brain.has_target()
		if s.hp < _hp0 - 0.5 or s.suppression > 0.6 or seen:
			begin_leave("contact (%s)" % ("hit" if s.hp < _hp0 - 0.5 else ("a man of theirs in sight" if seen else "under fire")))
	if act != Act.PLAY:
		return false
	var want: = place_at(t)
	if buddy != null:
		buddy.tick(self, delta)
	var to: = want - s.global_position
	to.y = 0.0
	var v: = to / maxf(delta, 0.0001)
	if v.length() > MAX_SPEED:
		v = v.normalized() * MAX_SPEED
	s._planar_velocity = _v0.lerp(v, w) if w < 0.999 else v
	s.velocity.x = v.x
	s.velocity.z = v.z
	s.velocity.y = -1.0 if s.is_on_floor() else s.velocity.y - 18.0 * delta
	s.move_and_slide()


	var f: = Vector3(frame.basis.z.x, 0.0, frame.basis.z.z).normalized()
	var head: = atan2( - f.x, - f.z)
	s.rotation.y = lerp_angle(_yaw0, head, w) if w < 0.999 else head
	s.desired_facing = f
	s._yaw_rate = 0.0
	var off: = want - s.global_position
	off.y = 0.0
	draw_off = off.limit_length(DRAW_MAX)
	if off.length() > STUCK:
		_stuck_t += delta
		if _stuck_t > STUCK_T:
			begin_leave("held up %.2f m off his place%s" % [off.length(), _blocker(s)])
	else:
		_stuck_t = 0.0
	return true



static func _blocker(s: Soldier) -> String:
	var best: Object = null
	var best_y: = 0.7
	for i in s.get_slide_collision_count():
		var c: = s.get_slide_collision(i)
		if c == null:
			continue
		var ny: = absf(c.get_normal().y)
		if ny < best_y:
			best_y = ny
			best = c.get_collider()
	if best == null:
		return ""
	var nm: = str(best.name) if best is Node else str(best)
	var par: Node = (best as Node).get_parent() if best is Node else null
	return " (on %s%s)" % [nm, " of " + str(par.name) if par != null else ""]


func begin_leave(reason: = "") -> void :
	if act == Act.NONE:
		return
	if reason != "":
		why = reason
	if act == Act.PLAY and log_on:
		print("[cqb] %s leaves %s at %.2f s: %s" % [body.name, row.name if row != null else "?", t, why])
	act = Act.LEAVE
	if buddy != null:
		var bd = buddy
		buddy = null
		bd.end(self)
	if set_ref != null and set_ref.has_method("man_left"):
		set_ref.man_left(self)



func tick_after(delta: float) -> void :
	if act != Act.LEAVE:
		return

	var a: = - OUT_K * OUT_K * w - 2.0 * OUT_K * _wv
	_wv += a * delta
	w = maxf(w + _wv * delta, 0.0)
	draw_off = draw_off.lerp(Vector3.ZERO, minf(delta * OUT_K, 1.0))
	if w <= 0.002:
		w = 0.0
		act = Act.NONE



func drop(reason: String) -> void :
	begin_leave(reason)
	_wv = - OUT_K * 2.0 * w


func cut() -> void :



	if buddy != null:
		var bd = buddy
		buddy = null
		bd.end(self)
	if act == Act.PLAY and set_ref != null and set_ref.has_method("man_left"):
		why = "down" if body != null and body.downed and not body.dead else ("dead" if body != null and body.dead else "cut")
		act = Act.LEAVE
		if log_on:
			print("[cqb] %s leaves %s at %.2f s: %s" % [body.name, row.name if row != null else "?", t, why])
		set_ref.man_left(self)
	act = Act.NONE
	w = 0.0
	_wv = 0.0
	draw_off = Vector3.ZERO
	draw_yaw = 0.0
	row = null
	prev_row = null
	_xab = 1.0




func push() -> void :
	var dw: = w if act != Act.NONE else 0.0
	if dw <= 0.0 and not _spliced and act == Act.NONE:
		return
	if not _spliced:




		var sp = body._pose
		if sp != null and not sp.snap_fresh():
			sp.keep_snapshot_fresh()
			return
		if not _splice():
			return
		if sp != null:
			sp.start_snapshot_fade(SPLICE_FADE, true, true, true)
	var tree: = body._tree
	if row != null:
		if _clip[cur] != row.clip:
			(_node[cur] as AnimationNodeAnimation).animation = StringName("robot/" + String(row.clip))
			_clip[cur] = row.clip
		tree.set(StringName("parameters/qseek%d/seek_request" % cur), clampf(t, 0.0, row.length))
	var o: = 1 - cur
	if prev_row != null:
		if _clip[o] != prev_row.clip:
			(_node[o] as AnimationNodeAnimation).animation = StringName("robot/" + String(prev_row.clip))
			_clip[o] = prev_row.clip
		tree.set(StringName("parameters/qseek%d/seek_request" % o), clampf(prev_t, 0.0, prev_row.length))
	tree.set(&"parameters/qab/blend_amount", _xab if cur == 1 else 1.0 - _xab)
	if absf(dw - _w_set) > 0.001 or (dw == 0.0 and _w_set != 0.0):
		_w_set = dw
		tree.set(&"parameters/qmix/blend_amount", dw)
	if act == Act.NONE and dw <= 0.0:
		_unsplice()



func push_soldier() -> void :

	if draw_only and act != Act.NONE and ground_loop != Vector3.ZERO and row != null and not puppet:
		var now_us: = Time.get_ticks_usec()
		var dt: = clampf(float(now_us - _push_us) / 1000000.0, 0.0, 0.1) if _push_us > 0 else 0.0
		_push_us = now_us
		var pv: Vector3 = body._planar_velocity
		_ground_d += Vector2(pv.x, pv.z).length() * dt
		var ph: = fposmod(_ground_d / maxf(ground_loop.z, 0.1), 1.0)
		var ta: = ground_loop.x + ph * ground_loop.y
		var tb: = ta + ground_loop.y
		drive_loop(ta, tb, ph, dt)


		draw_yaw = wrapf(lerp_angle(row.at(tb).y, row.at(ta).y, ph), - PI, PI)

		if act == Act.PLAY and Engine.get_physics_frames() - _drill_at > 60:
			begin_leave("the drill moved on")
	push()
	var s: = body
	if s._pose == null:
		return
	var dw: = w if act != Act.NONE else 0.0
	s._pose.cqb_w = dw



	s._pose.cqb_target = s.global_position + draw_off if dw > 0.0 else Vector3.INF
	s._pose.cqb_row = row if dw > 0.0 else null
	s._pose.cqb_t = t

	var span = s._pose.cqb_span
	if draw_yaw != 0.0 or span != null:
		if span == null:
			span = CQB_POSE.Span.new()
			s._pose.cqb_span = span
		span.yaw = draw_yaw * dw if dw > 0.0 else 0.0


	if act == Act.PLAY and draw_only and not puppet and ground_loop == Vector3.ZERO\
	and Engine.get_physics_frames() - _driven_at > 3:
		begin_leave("off the rail")




func _splice() -> bool:
	var tree: = body._tree
	if tree == null:
		return false
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null:
		return false
	if root.has_node(&"qmix"):
		for i in 2:
			_node[i] = root.get_node(StringName("qact%d" % i))
			_clip[i] = &""
		_spliced = _node[0] != null and _node[1] != null
		return _spliced
	if not root.has_node(&"dmix") or row == null:
		return false
	for i in 2:
		var a: = AnimationNodeAnimation.new()
		a.animation = StringName("robot/" + String(row.clip))
		var hold: = AnimationNodeTimeScale.new()
		var seek: = AnimationNodeTimeSeek.new()
		seek.explicit_elapse = false
		root.add_node(StringName("qact%d" % i), a)
		root.add_node(StringName("qhold%d" % i), hold)
		root.add_node(StringName("qseek%d" % i), seek)
		root.connect_node(StringName("qhold%d" % i), 0, StringName("qact%d" % i))
		root.connect_node(StringName("qseek%d" % i), 0, StringName("qhold%d" % i))
		_node[i] = a
		_clip[i] = row.clip
	root.add_node(&"qab", AnimationNodeBlend2.new())
	root.connect_node(&"qab", 0, &"qseek0")
	root.connect_node(&"qab", 1, &"qseek1")
	root.add_node(&"qmix", AnimationNodeBlend2.new())
	root.connect_node(&"qmix", 1, &"qab")
	if not ACT_SPLICE.insert(root, &"qmix", ACT_SPLICE.two_slots("q", &"qmix")):
		return false
	tree.set(&"parameters/qhold0/scale", 0.0)
	tree.set(&"parameters/qhold1/scale", 0.0)
	tree.set(&"parameters/qab/blend_amount", 0.0)
	tree.set(&"parameters/qmix/blend_amount", 0.0)
	_w_set = 0.0
	_spliced = true
	return true


func _unsplice() -> void :
	if not _spliced:
		return
	_spliced = false
	_node = [null, null]
	_clip = [&"", &""]
	_w_set = -1.0
	cur = 0
	prev_row = null
	_xab = 1.0
	var tree: = body._tree
	if tree == null:
		return
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null or not root.has_node(&"qmix"):
		return
	ACT_SPLICE.remove(root, &"qmix", ACT_SPLICE.two_slots("q", &"qmix"))
