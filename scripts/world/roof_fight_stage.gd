extends Node


















const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")
const BLOCK_TAKE: = preload("res://scripts/ai/block_take.gd")
const HOLD_AT: = 85.0
const UP_BY: = 50.0
const HOLD_S: = 30.0
const END_S: = 150.0
const OURS: = 10
const THEIRS: = 8

var blk = null
var game: Node = null
var _t: = 0.0
var _ours: Array = []
var _theirs: Array = []
var _phase: = 0
var _next: = 5.0
var _side: = Vector3.ZERO
var _line: = Vector3.ZERO
var _rounds: = 0
var _rounds_far: = 0
var _far_max: = 0.0
var _first_far: = -1.0
var _hits: = 0
var _hits_far: = 0
var _hit_max: = 0.0
var _roof_s: = 0.0
var _place_s: = 0.0
var _low_s: = 0.0
var _facing_s: = 0.0
var _open_s: = 0.0
var _ended: = false


var _roof_cam: = false
var _cam_set: = false


func _ready() -> void :
	var L: PanelLayout = blk.layout

	_side = L.v_dir()
	var mid: = L.to_world(L.length * 0.5, PanelLayout.DEPTH * 0.5)
	if not _open_line(mid + _side * (PanelLayout.DEPTH * 0.5 + HOLD_AT)):
		_side = - _side
	_line = mid + _side * (PanelLayout.DEPTH * 0.5 + HOLD_AT)
	var sq: = BlockStage._own_section(game, 0, mid)
	for s in BlockStage._men(game, 0, mid, OURS):
		game.transfer_man(s.brain, sq)
		_ours.append(s)
		s.fired.connect(_on_fired)
	var brains: Array = []
	for s in _ours:
		brains.append(s.brain)

	var cl = game.command
	cl._block_look = BlockView.NONE
	cl._block_click = mid + _side * (PanelLayout.DEPTH * 0.5) + Vector3.UP * L.roof_y() * 0.5
	cl._garrison_block(blk.building, brains)
	var far: = false
	for a in UserArgs.args:
		if String(a) == "--roofcam=far":
			far = true
		elif String(a) == "--roofcam=roof":
			_roof_cam = true
	game.look_at_ground(mid.lerp(_line, 0.5) if far else mid + _side * (PanelLayout.DEPTH * 0.5))
	print("[rooffight] %s; %d of ours take its roof; theirs to %.0f m off the %s side at %.0f s; reach %s x%.1f, take %s" % [
		blk.summary(), _ours.size(), HOLD_AT, "street" if _side.dot(L.v_dir()) > 0.0 else "yard", UP_BY, 
		"on" if ROOF_REACH.on else "OFF", ROOF_REACH.REACH, "old" if BLOCK_TAKE.old else "new"])


func _open_line(c: Vector3) -> bool:
	var arena = game.arena
	var across: = Vector3( - _side.z, 0.0, _side.x)
	for i in THEIRS:
		var p: = c + across * (float(i) - float(THEIRS - 1) * 0.5) * 2.4
		if absf(p.x) > arena.half - 8.0 or absf(p.z) > arena.half - 8.0:
			return false
		if game.map != null and game.map.is_solid_world(p):
			return false
	return true


func _on_fired(who, from: Vector3, _to: Vector3, hit) -> void :
	_rounds += 1
	var sight: float = float(who.cls.sight_range)
	var t = who.brain.get("_target") if who.brain != null else null
	var d: = -1.0
	if hit is Soldier and hit.team != who.team:
		d = from.distance_to(hit.global_position)
		_hits += 1
		_hit_max = maxf(_hit_max, d)
		if d > sight:
			_hits_far += 1
	elif t is Soldier and is_instance_valid(t):
		d = from.distance_to(t.global_position)
	if d > sight:
		_rounds_far += 1
		if _first_far < 0.0:
			_first_far = _t
	_far_max = maxf(_far_max, d)


func _process(delta: float) -> void :
	if _ended:
		return
	_t += delta

	if _roof_cam and _t > 0.5:
		var cam: Camera3D = game.view_camera()
		if cam != null:
			_cam_set = true
			var L: PanelLayout = blk.layout
			var top: Vector3 = L.to_world(L.length * 0.5, PanelLayout.DEPTH * 0.5)\
			+ _side * (PanelLayout.DEPTH * 0.5 - 1.0) + Vector3.UP * L.roof_y()
			var f: Vector3 = - cam.global_transform.basis.z
			if f.y < -0.05:
				game.look_at_ground(top + f * (top.y / - f.y))
	if _phase == 0 and _t >= UP_BY:
		_phase = 1
		var sq: = BlockStage._own_section(game, 1, _line)
		var across: = Vector3( - _side.z, 0.0, _side.x)
		var men: = BlockStage._men(game, 1, _line, THEIRS)
		for i in men.size():
			var s = men[i]
			game.transfer_man(s.brain, sq)
			var p: Vector3 = _line + across * (float(i) - float(men.size() - 1) * 0.5) * 2.4
			s.global_position = p + Vector3(0, 0.1, 0)
			s.brain.take_order(p, null, 2.0, true)
			_theirs.append(s)
		print("[rooffight] t%.0f theirs: %d out %.0f m off the block, holding" % [_t, _theirs.size(), HOLD_AT])
	elif _phase == 1 and _t >= UP_BY + HOLD_S:
		_phase = 2
		var across: = Vector3( - _side.z, 0.0, _side.x)
		var near: Vector3 = blk.layout.to_world(blk.layout.length * 0.5, PanelLayout.DEPTH * 0.5)\
		+ _side * (PanelLayout.DEPTH * 0.5 + 22.0)
		for i in _theirs.size():
			var s = _theirs[i]
			if s.dead or s.downed:
				continue
			s.brain.take_order(near + across * (float(i) - float(_theirs.size() - 1) * 0.5) * 2.4, 
				null, 6.0, true)
		print("[rooffight] t%.0f theirs: sent at the block" % _t)
	_count(delta)
	if _t >= _next:
		_next += 5.0
		_say()
	if _t >= END_S:
		_ended = true
		_end()


func _count(delta: float) -> void :
	var enemy: = Vector3.INF
	var n: = 0
	var sum: = Vector3.ZERO
	for s in _theirs:
		if not s.dead and not s.downed:
			sum += s.global_position
			n += 1
	if n > 0:
		enemy = sum / float(n)
	for s in _ours:
		if s.dead or s.downed:
			continue
		if ROOF_REACH.block_under(game, s.global_position) != blk:
			continue
		_roof_s += delta
		var cp = s.brain.cp if s.brain != null else null
		var placed: bool = cp != null and blk.slots.has(cp)\
		and blk.layout.storey_of_y(cp.position.y) >= blk.storeys\
		and Vector2(cp.position.x - s.global_position.x, cp.position.z - s.global_position.z).length() < 0.9
		if placed:
			_place_s += delta
			if enemy != Vector3.INF:
				var out: Vector3 = - cp.normal
				out.y = 0.0
				var to: Vector3 = enemy - cp.position
				to.y = 0.0
				if out.length_squared() > 0.01 and to.length_squared() > 0.01\
				and out.normalized().dot(to.normalized()) > 0.3:
					_facing_s += delta
		else:
			_open_s += delta
		if s.crouch_amount > 0.6 and SimClock.ms() - int(s.fired_ms) > 700:
			_low_s += delta


func _say() -> void :
	var up: = 0
	var placed: = 0
	for s in _ours:
		if s.dead or s.downed:
			continue
		if ROOF_REACH.block_under(game, s.global_position) == blk:
			up += 1
			var cp = s.brain.cp if s.brain != null else null
			if cp != null and blk.slots.has(cp):
				placed += 1
	var down: = 0
	var nearest: = INF
	var mid: Vector3 = blk.building.centre
	for s in _theirs:
		if s.dead or s.downed:
			down += 1
			continue
		nearest = minf(nearest, Vector2(s.global_position.x - mid.x, s.global_position.z - mid.z).length())
	var ours_down: = 0
	for s in _ours:
		if s.dead or s.downed:
			ours_down += 1
	print("[rooffight] t%.0f ours: %d on the roof, %d at a place, %d down | rounds %d (%d past sight, farthest %.0f m) hits %d (%d past sight, farthest %.0f m) | theirs: %d of %d down, nearest %s" % [
		_t, up, placed, ours_down, _rounds, _rounds_far, _far_max, _hits, _hits_far, _hit_max, 
		down, _theirs.size(), ("%.0f m" % nearest) if nearest < INF else "-"])


	if int(round(_t)) % 10 == 0 and _t > UP_BY - 6.0:
		var each: Array = []
		for s in _ours:
			if s.dead or s.downed or s.brain == null:
				continue
			var b = s.brain
			var cp = b.cp
			var off: float = Vector2(cp.position.x - s.global_position.x, cp.position.z - s.global_position.z).length()\
			if cp != null else -1.0
			var tgt = b.get("_target")
			var td: float = s.global_position.distance_to(tgt.global_position)\
			if tgt is Soldier and is_instance_valid(tgt) else -1.0
			each.append("%s/%s off%.1f c%.2f %s%.0f k%d" % [b.state_name(), str(b.get("_why")), off, 
				s.crouch_amount, "V" if b.target_visible() else "-", td, blk.layout.storey_of_y(s.global_position.y)])
		print("[rooffight] t%.0f men: %s" % [_t, " | ".join(PackedStringArray(each))])


func _end() -> void :
	_say()
	var r: = maxf(_roof_s, 0.001)
	print("[rooffight] END roof man-seconds %.0f: at a place %.0f%%, low under the parapet %.0f%%, at a place facing them %.0f%%, in the open %.0f%%; first round past sight at %s; rounds %d, %d past sight; hits %d, %d past sight" % [
		_roof_s, 100.0 * _place_s / r, 100.0 * _low_s / r, 100.0 * _facing_s / r, 100.0 * _open_s / r, 
		("t%.0f" % _first_far) if _first_far >= 0.0 else "never", _rounds, _rounds_far, _hits, _hits_far])
