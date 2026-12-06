class_name LiteMen
extends Node




























const MOVE_HZ: = 4.0
const ANIM_HZ: = 6.0
const THINK_HZ: = 2.0

const COVER_R: = 18.0
const ARRIVE: = 1.5

const GROUND_Y: = 0.15


const ROAM: = 40.0

var game = null

var drawn: = true

var roam: = false
var men: Array = []

var _st: = {}
var _mv: = 0.0
var _an: = 0.0
var _th: = 0.0
var _mi: = 0
var _ai: = 0
var _ti: = 0

var moved: = 0
var animated: = 0
var thought: = 0
var covered: = 0

var _px: = -1.0


func setup(g) -> void :
	game = g


func has(s) -> bool:
	return is_instance_valid(s) and _st.has(s.get_instance_id())





func add(s: Soldier, post: Vector3, speed: = 1.6, cover: = true) -> void :
	if has(s):
		set_post(s, post, speed, cover)
		return
	s.process_mode = Node.PROCESS_MODE_DISABLED
	s.visible = drawn
	game.soldiers.erase(s)
	if s._pose != null:
		s._pose.active = false
	if s._tree != null:
		s._tree.active = true
	if drawn:
		s._update_range_lod(float(game.soldier_px))
	var now: = _now()
	men.append(s)
	_st[s.get_instance_id()] = {"post": post, "cover": cover, "goal": post, "speed": speed, "v": 0.0, 
		"t_move": now, "t_anim": now, "home": s.global_position}




func set_post(s, post: Vector3, speed: float, cover: bool) -> void :
	var st = _st.get(s.get_instance_id())
	if st == null:
		return
	st.post = post
	st.speed = speed
	st.cover = cover
	if not cover:
		st.goal = post







func remove(s) -> bool:
	if not is_instance_valid(s):
		return false
	var id: int = s.get_instance_id()
	if not _st.has(id):
		return false
	var walked: = bool(_st[id].get("walked", false))
	_st.erase(id)
	var on: bool = s._anim_on
	if s._tree != null:
		s._tree.active = on
	if s._pose != null:
		s._pose.active = on
	var k: = men.find(s)
	if k >= 0:
		men[k] = men.back()
		men.pop_back()
	return walked



func set_drawn(on: bool) -> void :
	drawn = on
	for s in men:
		if is_instance_valid(s):
			s.visible = on


func _now() -> float:
	return float(Time.get_ticks_usec()) * 1e-06


func _process(delta: float) -> void :
	var n: = men.size()
	if n == 0:
		return
	var now: = _now()

	var px: = float(game.soldier_px)
	if drawn and absf(px - _px) > maxf(_px, 1.0) * 0.15:
		_px = px
		for s in men:
			if is_instance_valid(s):
				s._update_range_lod(px)
	_mv += float(n) * MOVE_HZ * delta
	while _mv >= 1.0:
		_mv -= 1.0
		_move(_mi % n, now)
		_mi += 1
	if drawn:
		_an += float(n) * ANIM_HZ * delta
		while _an >= 1.0:
			_an -= 1.0
			_animate(_ai % n, now)
			_ai += 1
	_th += float(n) * THINK_HZ * delta
	while _th >= 1.0:
		_th -= 1.0
		_think(_ti % n)
		_ti += 1



func _move(k: int, now: float) -> void :
	var s = men[k]
	if not is_instance_valid(s):
		return
	var st: Dictionary = _st[s.get_instance_id()]
	var dt: float = minf(now - float(st.t_move), 1.0)
	st.t_move = now
	moved += 1
	var p: Vector3 = s.global_position
	var to: Vector3 = st.goal
	var d: = Vector3(to.x - p.x, 0.0, to.z - p.z)
	var l: = d.length()
	if l < 0.05:
		st.v = 0.0
		return
	var step: float = minf(l, float(st.speed) * dt)
	st.v = step / maxf(dt, 0.001)
	st.walked = true
	var q: = p + d / l * step

	s.global_transform = Transform3D(Basis(Vector3.UP, atan2( - d.x, - d.z)), 
		Vector3(q.x, GROUND_Y + Terraces.y_at(q), q.z))



func _animate(k: int, now: float) -> void :
	var s = men[k]
	if not is_instance_valid(s):
		return
	var st: Dictionary = _st[s.get_instance_id()]
	var dt: float = minf(now - float(st.t_anim), 1.0)
	st.t_anim = now
	var t: AnimationTree = s._tree
	if t == null:
		return
	t.set(&"parameters/loco/blend_position", Vector2(0.0, float(st.v)))
	t.advance(dt)
	animated += 1




func _think(k: int) -> void :
	var s = men[k]
	if not is_instance_valid(s):
		return
	var st: Dictionary = _st[s.get_instance_id()]
	thought += 1
	var p: Vector3 = s.global_position
	if roam and Vector2(p.x - st.goal.x, p.z - st.goal.z).length() <= ARRIVE:
		var home: Vector3 = st.home
		var a: = randf() * TAU
		st.post = home + Vector3(cos(a), 0.0, sin(a)) * randf_range(ROAM * 0.25, ROAM)
	var post: Vector3 = st.post
	if not bool(st.cover):
		st.goal = post
		return
	var best: CoverPoint = null
	var best_d: = INF
	if game.cover != null:
		for cp: CoverPoint in game.cover.near(post, COVER_R):
			if cp.reserved_by != null:
				continue
			var dd: = cp.position.distance_squared_to(post)
			if dd < best_d:
				best_d = dd
				best = cp
	if best != null:
		covered += 1
		st.goal = Vector3(best.position.x, GROUND_Y, best.position.z)
	else:
		st.goal = Vector3(post.x, GROUND_Y, post.z)
