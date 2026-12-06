class_name HurtBody
extends RefCounted









































enum Phase{NONE, WAIT, TURN, REST, ACT, LETGO}











const WAIT_S: = Vector2(0.4, 1.2)

const TURN_S: = Vector2(1.7, 2.4)



const SETTLE_S: = Vector2(1.1, 1.5)

const REST_FIRST: = Vector2(0.3, 0.9)

const REST_S: = Vector2(4.0, 11.0)
const REST_WEAK: = 1.8




const TURN_CLEAR: = 0.6
const CRAWL_PAST: = 4.0

const XFADE: = Vector2(0.8, 1.2)

const RATE: = Vector2(0.86, 1.0)
const RATE_WEAK: = 0.78

const MOVED: = 0.12

var man: Soldier = null
var bag: = TakeBag.new()
var phase: = Phase.NONE

var place: = Transform3D.IDENTITY
var rest: HurtTake.Row = null
var row: HurtTake.Row = null
var acts: = 0

var t: = 0.0
var until: = 0.0

var w: = 0.0
var sw: = 0.0
var turn_len: = 2.0

var slot: = 0
var ab: = 0.0
var ab_len: = 1.0

var at: = Vector3.ZERO

var face_up: = true
var seed: = 0

var kept: = false



var turn_on: = false
var turn_ready: = false
var t_from: Array[Quaternion] = []
var t_axis: = PackedVector3Array()
var t_ang: = PackedFloat32Array()
var t_pos_from: = Vector3.ZERO
var t_pos_to: = Vector3.ZERO

var t_foot_from: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var t_foot_to: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]




var capture_due: = false
var made = null
var made_ready: = false
var made_at: = Vector3.ZERO

var _spliced: = false
var _node: Array[AnimationNodeAnimation] = [null, null]
var _clip: Array[StringName] = [&"", &""]
var _ab_set: = -1.0
var _mix_set: = -1.0


func setup(s: Soldier) -> HurtBody:
	man = s
	seed = absi(hash(int(s._writhe_phase * 100003.0)))
	bag.setup(seed, HurtTake.acts().size(), HurtTake.act_groups())
	rest = HurtTake.rest_for(seed % 2 == 1)
	return self


func _deal(k: int) -> float:
	return float(absi(hash([seed, acts, k])) % 10007) / 10006.0




func ask_capture() -> void :
	var skel: = man.skeleton() if man != null else null
	if skel == null or man._pose == null:
		return
	var n: = skel.get_bone_count()
	var lie: = BodyFall.Lie.new()
	lie.rel.resize(n)
	var par: = PackedInt32Array()
	par.resize(n)
	for i in n:
		par[i] = skel.get_bone_parent(i)
	lie.parent = par
	made = lie
	made_ready = false
	capture_due = true
	man._pose.hurt_ref = self



func drop_capture() -> void :
	capture_due = false
	made = null
	made_ready = false
	if phase == Phase.NONE and man != null and man._pose != null and man._pose.hurt_ref == self:
		man._pose.hurt_ref = null


func active() -> bool:
	return phase != Phase.NONE





func begin(p_place: Transform3D, p_face_up: = true) -> bool:
	if man == null or man._tree == null or man._pose == null or rest == null:
		return false
	face_up = p_face_up
	var root: = man._tree.tree_root as AnimationNodeBlendTree
	if _spliced and (root == null or not root.has_node(&"hmix")):
		_spliced = false
	if not _spliced and not _splice():
		return false
	place = p_place
	at = man.global_position
	phase = Phase.WAIT
	t = 0.0
	until = lerpf(WAIT_S.x, WAIT_S.y, _deal(1))
	turn_len = lerpf(TURN_S.x, TURN_S.y, _deal(2))
	if face_up:
		until = 0.15
		turn_len = lerpf(SETTLE_S.x, SETTLE_S.y, _deal(2))
	w = 0.0
	sw = 0.0
	kept = false
	row = null
	turn_on = false
	turn_ready = false

	slot = 0
	ab = 0.0


	_start(0, rest, 0.0, _deal(4) * rest.length)
	_set_ab(0.0)
	_set_mix(1.0)
	var p: = man._pose
	p.hurt_ref = self
	p.hurt_w = 0.0
	p.hurt_quiet = 1.0
	p.hurt_keep = false
	return true




const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")


func _splice() -> bool:
	var tree: = man._tree
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null or not root.has_node(&"dmix") or not root.has_node(&"downclip") or root.has_node(&"hmix"):
		return false
	for i in 2:
		var a: = AnimationNodeAnimation.new()
		a.animation = StringName("robot/" + String(rest.clip))
		var hold: = AnimationNodeTimeScale.new()
		var seek: = AnimationNodeTimeSeek.new()
		seek.explicit_elapse = false
		root.add_node(StringName("hact%d" % i), a)
		root.add_node(StringName("hhold%d" % i), hold)
		root.add_node(StringName("hseek%d" % i), seek)
		root.connect_node(StringName("hhold%d" % i), 0, StringName("hact%d" % i))
		root.connect_node(StringName("hseek%d" % i), 0, StringName("hhold%d" % i))
		_node[i] = a
		_clip[i] = rest.clip
	root.add_node(&"hab", AnimationNodeBlend2.new())
	root.connect_node(&"hab", 0, &"hseek0")
	root.connect_node(&"hab", 1, &"hseek1")
	root.add_node(&"hmix", AnimationNodeBlend2.new())
	root.connect_node(&"hmix", 1, &"hab")


	if not ACT_SPLICE.insert(root, &"hmix", ACT_SPLICE.two_slots("h", &"hmix")):
		return false
	_spliced = true

	tree.set(&"parameters/hmix/blend_amount", 0.0)
	tree.set(&"parameters/hab/blend_amount", 0.0)
	_mix_set = 0.0
	_ab_set = 0.0
	TickCrew.stat(HurtLife.stats, "spliced")
	return true



func _start(i: int, r: HurtTake.Row, rate: float, from: = 0.0) -> void :
	if _clip[i] != r.clip:
		_clip[i] = r.clip
		_node[i].animation = StringName("robot/" + String(r.clip))
	var tree: = man._tree
	tree.set(StringName("parameters/hhold%d/scale" % i), rate)
	tree.set(StringName("parameters/hseek%d/seek_request" % i), from)


func _set_ab(v: float) -> void :
	if v == _ab_set:
		return
	_ab_set = v
	man._tree.set(&"parameters/hab/blend_amount", v)


func _set_mix(v: float) -> void :
	if v == _mix_set:
		return
	_mix_set = v
	man._tree.set(&"parameters/hmix/blend_amount", v)



func _vigour() -> float:
	return clampf(man._pose.wound_vigour, 0.0, 1.0)



func _taken() -> bool:
	var s: = man
	var p: = s._pose
	return s.being_dragged or s.rescue_holder != null or s.on_stretcher != null\
	or s.rag_hold != Soldier.RagHold.NONE or s.crawling or s.crawl_blend > 0.0 or s.revive_due\
	or s.drown_t >= 0.0 or s.blast_state != Soldier.Blast.NONE\
	or p.crawl > 0.002 or p.crawl_roll > 0.002 or p.tow_upper > 0.002 or p.on_bed > 0.002\
	or p.rope_grab_w > 0.002 or p.ragdoll > 0.002 or p.wound_held\
	or s.global_position.distance_squared_to(at) > MOVED * MOVED\
	or (s.scoot_body != null and s.scoot_body.has_him())



func _clock() -> String:
	var now = man.game.get(&"sim_time") if man != null and man.game != null else null
	return "at %.1f s (down %.1f s)" % [float(now) if now != null else 0.0, float(man.get(&"downed_t"))]



func _why_taken() -> String:
	var s: = man
	var p: = s._pose
	if s.being_dragged: return "being dragged"
	if s.rescue_holder != null: return "a rescuer has him"
	if s.on_stretcher != null: return "on a stretcher"
	if s.rag_hold != Soldier.RagHold.NONE: return "a limp body (rag hold)"
	if s.crawling or s.crawl_blend > 0.0 or p.crawl > 0.002 or p.crawl_roll > 0.002: return "he crawls"
	if s.revive_due: return "a revive"
	if s.drown_t >= 0.0: return "drowning"
	if s.blast_state != Soldier.Blast.NONE: return "a blast"
	if p.tow_upper > 0.002: return "towed"
	if p.on_bed > 0.002: return "on a bed"
	if p.rope_grab_w > 0.002: return "a rope"
	if p.ragdoll > 0.002: return "a ragdoll"
	if p.wound_held: return "his wound held"
	return "moved %.2f m" % s.global_position.distance_to(at)




func _may_turn() -> bool:
	if face_up:
		return true
	if man.crawl_effort() <= 0.06:
		return true
	if man.downed_t + turn_len + TURN_CLEAR <= man.crawl_wait:
		return true
	return man.downed_t > man.crawl_wait + CRAWL_PAST



func _quiet() -> bool:
	var p: = man._pose
	return p.wound_treated or p.pistol > 0.002 or p.cpr > 0.002 or man.pistol_out



func push(delta: float) -> void :
	if phase == Phase.NONE:
		return
	var s: = man
	var p: = s._pose


	if s.rig_posed or p.lie_clip == null:
		_off()
		return
	if phase == Phase.LETGO:
		if kept:
			_off()
		return






	if not s.downed:
		_let_go()
		return
	if s.dead or _taken():
		if HurtLife.log_on:
			print("[hurt] %s %s let go in the %s after %.1f s of it: %s" % [s.name, _clock(), 
				["", "wait", "turn", "rest", "act", ""][int(phase)], t, "he died" if s.dead else _why_taken()])
		_let_go()
		return
	t += delta
	match phase:
		Phase.WAIT:
			if t >= until and _may_turn():
				phase = Phase.TURN
				t = 0.0
				turn_on = true
				turn_ready = false
				if HurtLife.log_on:
					print("[hurt] %s %s turns over" % [s.name, _clock()])
		Phase.TURN:
			w = minf(1.0, w + delta / turn_len)
			if w >= 1.0:
				if HurtLife.log_on:
					print("[hurt] %s %s is on his back, on the rest take" % [s.name, _clock()])
				_to_rest()
		Phase.REST:
			if t >= until:
				if _quiet():
					until = t + 2.0
				else:
					_to_act()
		Phase.ACT:
			if t >= until:
				_to_rest(true)

	var want: = float(slot)
	if ab != want:
		ab = move_toward(ab, want, delta / ab_len)
		_set_ab(ab * ab * (3.0 - 2.0 * ab))
	sw = w * w * (3.0 - 2.0 * w)
	p.hurt_w = sw



func _to_rest(from_act: = false) -> void :
	phase = Phase.REST
	t = 0.0
	turn_on = false
	turn_ready = false
	var weak: = 1.0 - _vigour()
	if not from_act:

		man._tree.set(StringName("parameters/hhold%d/scale" % slot), 
			lerpf(RATE.x, RATE.y, _deal(3)) * lerpf(1.0, RATE_WEAK, weak))
	until = lerpf(REST_S.x, REST_S.y, _deal(5)) * lerpf(1.0, REST_WEAK, weak)
	if acts == 0 and not from_act:
		until = lerpf(REST_FIRST.x, REST_FIRST.y, _deal(5))
	elif HurtLife.fast:
		until = lerpf(2.0, 4.0, _deal(5))
	if from_act:
		acts += 1
		_cross(rest, lerpf(RATE.x, RATE.y, _deal(3)) * lerpf(1.0, RATE_WEAK, weak), 0.0)
	row = null



func _to_act() -> void :
	var list: = HurtTake.acts()
	var i: = bag.next()
	if i < 0 or i >= list.size():
		until = t + 5.0
		return
	row = list[i]
	phase = Phase.ACT
	t = 0.0
	var weak: = 1.0 - _vigour()
	var rate: = lerpf(RATE.x, RATE.y, _deal(6)) * lerpf(1.0, RATE_WEAK, weak)
	var cyc: = row.cycles.x + int(floor(_deal(7) * float(row.cycles.y - row.cycles.x + 1)))
	cyc = clampi(cyc, row.cycles.x, row.cycles.y)
	_cross(row, rate, 0.0)


	until = maxf(row.length * float(cyc) / rate - ab_len * (0.5 if row.loops else 1.0), ab_len)
	TickCrew.stat(HurtLife.stats, "acts")
	if HurtLife.log_on:
		print("[hurt] %s: %s x%d at x%.2f (act %d, %.0f%% left in him) %s" % [man.name, row.key, cyc, rate, 
			acts + 1, _vigour() * 100.0, _clock()])



func _cross(r: HurtTake.Row, rate: float, from: float) -> void :
	slot = 1 - slot
	ab_len = lerpf(XFADE.x, XFADE.y, _deal(8))
	_start(slot, r, rate, from)



func _let_go() -> void :
	if sw <= 0.002:

		_off()
		return
	phase = Phase.LETGO
	kept = false
	man._pose.hurt_keep = true
	TickCrew.stat(HurtLife.stats, "let_go")


func _off() -> void :
	phase = Phase.NONE
	w = 0.0
	sw = 0.0
	row = null
	turn_on = false
	turn_ready = false
	if man != null and man._tree != null and _spliced:
		_set_mix(0.0)
	var p: = man._pose if man != null else null


	var again: bool = man != null and man.downed and not man.dead
	if p != null:
		p.hurt_w = 0.0
		p.hurt_quiet = 1.0 if again else 0.0
		p.hurt_keep = false
		p.hurt_ref = null
	if again:
		HurtLife.note(man, HurtLife.AGAIN)
