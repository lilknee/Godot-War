class_name IdleBody
extends RefCounted








































enum Phase{NONE, IN, PLAY, OUT}



const SPELL: = Vector2(30.0, 60.0)

const RATE: = Vector2(0.93, 1.06)

const FADE_IN: = Vector2(1.15, 1.45)
const FADE_OUT: = Vector2(1.15, 1.45)





const STEP: = 0.45
const STEP_AT: = Vector2(0.05, 0.5)


const CUT_FADE: = 0.3
const CUT_FADE_ARMS: = 0.42

var man: Soldier = null
var bag: = TakeBag.new()
var phase: = Phase.NONE
var row: IdleTake.Row = null


var t: = 0.0
var length: = 0.0

var w: = 0.0
var sw: = 0.0
var rate: = 1.0
var fade_in: = 0.8
var fade_out: = 0.8

var acts: = 0

var ease_since: = -1.0
var next_at: = 0.0

var held: IdleTake.Row = null


var ended: = false
var was_cut: = false






var pinned: = false
var home: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var home_basis: Array[Basis] = [Basis.IDENTITY, Basis.IDENTITY]
var there: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var there_basis: Array[Basis] = [Basis.IDENTITY, Basis.IDENTITY]
var stepping: = 0
var step_out_due: = false
var hop: = false
var first: = 0




var tk_ok: = false
var tk_at: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var tk_basis: Array[Basis] = [Basis.IDENTITY, Basis.IDENTITY]
var tk_hips0: = Vector3.ZERO



var stand: = Vector3.ZERO
var shift: = false



var last: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var last_basis: Array[Basis] = [Basis.IDENTITY, Basis.IDENTITY]
var drawn: = false
var cut_w: = 1.0

var radio_node: Node3D = null
var radio_on: = false

var _name_hash: = 0
var _spliced: = false
var _node: AnimationNodeAnimation = null
var _clip: = &""
var _w_set: = -1.0


func setup(s: Soldier) -> IdleBody:
	man = s
	_name_hash = absi(hash(String(s.name)))
	bag.setup(_name_hash, IdleTake.rows().size(), IdleTake.groups())
	return self



func _deal(k: int) -> float:
	return float(absi(hash([_name_hash, acts, k])) % 10007) / 10006.0



func deal_spell() -> float:
	return lerpf(SPELL.x, SPELL.y, _deal(1))



func deal_row() -> IdleTake.Row:
	if held != null:
		return held
	var rs: = IdleTake.rows()


	var no_radio: bool = IdlePose.radio_mesh() == null
	for _pass in 4:
		var i: = bag.next()
		if i < 0 or i >= rs.size():
			return null
		if no_radio and rs[i].radio:
			continue
		held = rs[i]
		return held
	return null


func acting() -> bool:
	return phase != Phase.NONE



func man_gone() -> bool:
	return not is_instance_valid(man)




func begin(r: IdleTake.Row) -> bool:
	if r == null or man == null or man._tree == null or man._pose == null:
		return false

	var root: = man._tree.tree_root as AnimationNodeBlendTree
	if _spliced and (root == null or not root.has_node(&"imix")):
		_spliced = false
	if not _spliced and not _splice(r):
		return false
	held = null
	row = r
	var cyc: = r.cycles.x + int(floor(_deal(2) * float(r.cycles.y - r.cycles.x + 1)))
	rate = lerpf(RATE.x, RATE.y, _deal(3))
	fade_in = lerpf(FADE_IN.x, FADE_IN.y, _deal(4))
	fade_out = lerpf(FADE_OUT.x, FADE_OUT.y, _deal(5))
	length = r.length * float(clampi(cyc, r.cycles.x, r.cycles.y))
	t = 0.0
	w = 0.0
	sw = 0.0
	pinned = false
	stepping = 1
	step_out_due = false
	hop = false
	drawn = false
	cut_w = 1.0
	stand = Vector3.ZERO
	shift = false
	first = 0 if _deal(6) < 0.5 else 1
	ended = false
	was_cut = false
	phase = Phase.IN
	if _clip != r.clip:
		_clip = r.clip
		_node.animation = StringName("robot/" + String(r.clip))
	var tree: = man._tree

	tree.set(&"parameters/ihold/scale", 0.0)
	tree.set(&"parameters/iseek/seek_request", 0.0)
	_set_w(0.0)
	IdlePose.read_legs(self, r)
	if not tk_ok:

		stepping = 0
	if r.radio:
		if radio_node == null or not is_instance_valid(radio_node):
			radio_node = IdlePose.make_radio(man)
		radio_on = radio_node != null
		if radio_on:
			radio_node.visible = true
	else:
		radio_on = false
	var p: = man._pose
	p.idle_ref = self
	p.idle_w = 0.0
	p.idle_arms = 0.0
	return true




const ACT_SPLICE: = preload("res://scripts/units/act_splice.gd")




func _splice(r: IdleTake.Row) -> bool:
	var tree: = man._tree
	var root: = tree.tree_root as AnimationNodeBlendTree
	if root == null or not root.has_node(&"hit") or root.has_node(&"imix"):
		return false

	var sink: = &""

	for n in [&"wmix", &"rmix", &"kmix", &"gmix", &"pmix", &"dmix"]:
		if root.has_node(n):
			sink = n
			break
	if sink == &"":
		return false
	var a: = AnimationNodeAnimation.new()
	a.animation = StringName("robot/" + String(r.clip))
	var hold: = AnimationNodeTimeScale.new()
	var seek: = AnimationNodeTimeSeek.new()
	seek.explicit_elapse = false
	root.add_node(&"iact", a)
	root.add_node(&"ihold", hold)
	root.add_node(&"iseek", seek)
	root.connect_node(&"ihold", 0, &"iact")
	root.connect_node(&"iseek", 0, &"ihold")
	root.add_node(&"imix", AnimationNodeBlend2.new())
	root.connect_node(&"imix", 1, &"iseek")


	if not ACT_SPLICE.insert(root, &"imix", [&"imix", &"iact", &"ihold", &"iseek"]):
		return false
	_node = a
	_clip = r.clip
	_spliced = true

	tree.set(&"parameters/imix/blend_amount", 0.0)
	_w_set = 0.0
	TickCrew.stat(IdleLife.stats, "spliced")
	return true


func _set_w(v: float) -> void :
	if v == _w_set:
		return
	_w_set = v
	man._tree.set(&"parameters/imix/blend_amount", v)




func push(delta: float) -> void :
	if phase == Phase.NONE:
		return
	if not hop and not IdleLife.at_ease(man):


		phase = Phase.OUT
		fade_out = CUT_FADE_ARMS if row.arms else CUT_FADE
		was_cut = true
		hop = true
		step_out_due = true
		cut_w = maxf(w, 0.0001)
	match phase:
		Phase.IN:
			w = minf(1.0, w + delta / fade_in)
			if w >= 1.0:

				phase = Phase.PLAY
				stepping = 0
				man._tree.set(&"parameters/ihold/scale", rate)
		Phase.PLAY:
			t += delta * rate
			if t >= length:

				phase = Phase.OUT
				step_out_due = true
				man._tree.set(&"parameters/ihold/scale", 0.0)
		Phase.OUT:
			w = maxf(0.0, w - delta / fade_out)
			if w <= 0.0:
				_end()
				return
	sw = _tree_w()
	_set_w(sw)
	var p: = man._pose
	p.idle_w = sw
	p.idle_arms = sw if row.arms else 0.0



func _tree_w() -> float:
	return w * w * (3.0 - 2.0 * w)



func cut_now() -> void :
	if phase != Phase.NONE:
		_end()


func _end() -> void :
	phase = Phase.NONE
	w = 0.0
	sw = 0.0
	acts += 1
	ended = true
	_set_w(0.0)
	var p: = man._pose
	if p != null:
		p.idle_w = 0.0
		p.idle_arms = 0.0
		p.idle_ref = null




func finish(now: float) -> void :
	ended = false
	if was_cut:
		TickCrew.stat(IdleLife.stats, "cut")
	TickCrew.stat(IdleLife.stats, "done")
	if radio_node != null and is_instance_valid(radio_node):
		radio_node.visible = false
	radio_on = false
	next_at = now + IdleLife.spell(self)
