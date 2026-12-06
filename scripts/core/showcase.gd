class_name Showcase
extends Node




































































const SET_CLEAR: = 26.0







const SET_SPAN: = 34.0









const WALL_LINE: = [

	[-9.0, -2.0, Vector3(5.4, 1.15, 0.55)], 
	[-2.6, -0.4, Vector3(4.2, 2.75, 0.6)], 
	[3.4, -1.6, Vector3(5.0, 1.15, 0.55)], 
	[10.2, -0.2, Vector3(4.4, 2.75, 0.6)], 
]



const APPROACH_LINE: = [
	[-6.0, 3.0, Vector3(7.0, 1.1, 0.5)], 
	[6.4, 3.4, Vector3(6.0, 1.1, 0.5)], 
	[0.0, 9.0, Vector3(9.0, 1.15, 0.55)], 
]






const BREAK_WALL: = [0.6, -4.6, Vector3(6.6, 1.2, 0.62)]















const VAULT_WALL: = Vector3(16.0, Arena.LOW * 0.92, 0.5)



















const KEEP: = 6
const KEEP_EVERY: = 4.0



const KEEP_REACH: = 46.0







const FOLLOW_EASE: = 2.6




const YAW_EASE: = 26.0




const POV_FOV: = 74.0
const POV_EASE: = 9.0

const POV_REACH: = 30.0









const POV_LEAD: = 0.34





const POV_CLEAR: = 4.0



const BAR_H: = 0.085
const CAP_FADE: = 0.55
const COL_INK: = Color(0.94, 0.95, 0.97)
const COL_DIM: = Color(0.62, 0.68, 0.74)
const COL_RULE: = Color(0.42, 0.74, 0.92)

var game: Node = null

var _beat: Array = []
var _i: = -1
var _t: = 0.0
var _run: = 0.0


var _at: = Vector3.ZERO
var _axis: = Vector3(0, 0, 1)
var _side: = Vector3(1, 0, 0)
var _def_at: = Vector3.ZERO
var _atk_at: = Vector3.ZERO
var _break_id: = -1
var _vault_at: = Vector3.ZERO
var _vault_goal: = Vector3.ZERO


var _focus: = Vector3.ZERO
var _watch: Node3D = null
var _zoom: = 40.0
var _yaw: = 45.0
var _yaw_now: = 45.0

var _pov: Soldier = null
var _pov_cam: Camera3D = null
var _pov_pos: = Vector3.ZERO
var _pov_look: = Vector3.ZERO

var _cap: CanvasLayer = null
var _face: Control = null
var _name: = ""
var _sub: = ""
var _cap_t: = 0.0



var _mark: Node = null
var _mark2: Node = null
var _mark_t: = 0.0















const SAMPLE_HZ: = 8.0
var _seen: = {}
var _sample_t: = 0.0
var _keep_t: = 0.0
var _repick_t: = 0.0









var _cost_us: = 0
var _cost_n: = 0


func _ready() -> void :
	process_mode = Node.PROCESS_MODE_PAUSABLE
	_build_caption()
	_build_set()
	_beat = _beats()
	_yaw_now = _yaw
	print("[showcase] %d beats, %.0f s, set at %.0f,%.0f"
		%[_beat.size(), _length(), _at.x, _at.z])


func _length() -> float:
	var s: = 0.0
	for b in _beat:
		s += float(b.get("secs", 6.0))
	return s










func _build_set() -> void :
	var arena = game.arena
	if arena == null:
		return
	_at = _pick_ground()




	_axis = Vector3(0, 0, 1)
	_side = Vector3(1, 0, 0)

	var killed: = 0
	for b in arena.boxes:
		if b.dead or b.fixed:
			continue
		var c: Vector3 = b.center
		if absf(c.x - _at.x) > SET_CLEAR or absf(c.z - _at.z) > SET_CLEAR:
			continue
		arena.remove_box(b.id)
		killed += 1

	for w in WALL_LINE:
		_wall(w[0], w[1] - SET_SPAN * 0.5, w[2])
	for w in APPROACH_LINE:
		_wall(w[0], w[1] + SET_SPAN * 0.5, w[2])
	_break_id = _wall(BREAK_WALL[0], BREAK_WALL[1] - SET_SPAN * 0.5, 
		BREAK_WALL[2])

	game.rebuild_terrain()

	_def_at = _at + _axis * ( - SET_SPAN * 0.5 - 3.0)
	_atk_at = _at + _axis * (SET_SPAN * 0.5 + 4.0)
	_muster(0, _atk_at)
	_muster(1, _def_at)
	_focus = _at
	print("[showcase] set: %d boxes cleared, %d laid" % [killed, 
		WALL_LINE.size() + APPROACH_LINE.size() + 1])



func _wall(across: float, along: float, size: Vector3) -> int:
	var p: = _at + _side * across + _axis * along




	return game.arena.add_box(Vector3(p.x, 0.0, p.z), size, null, 
		{"frail": true})








func _pick_ground() -> Vector3:
	var arena = game.arena
	var reach: float = maxf(arena.half - SET_CLEAR - 12.0, 0.0)
	var want: = Rect2( - SET_CLEAR, - SET_CLEAR, SET_CLEAR * 2.0, SET_CLEAR * 2.0)
	for ring in 5:
		var r: float = reach * float(ring) / 4.0
		for step in 12:
			var a: = TAU * float(step) / 12.0 + float(ring)
			var p: = Vector3(cos(a) * r, 0.0, sin(a) * r)
			want.position = Vector2(p.x - SET_CLEAR, p.z - SET_CLEAR)
			if arena.ground_free(want, 2.0, true):
				return p
	return Vector3.ZERO









func _muster(team: int, at: Vector3) -> void :



	var want: = [SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, 
		SoldierClass.Kind.LMG, SoldierClass.Kind.MEDIC, 
		SoldierClass.Kind.ROCKET, SoldierClass.Kind.RIFLEMAN]
	for i in want.size():
		var p: = at + _side * ((float(i) - 2.5) * 2.4)\
		+ _axis * (randf_range(-1.2, 1.2) * (1.0 if team == 0 else -1.0))
		game.spawn_rts_infantry(team, p, want[i])




func _beats() -> Array:
	return [
		{"name": "COVER", "sub": "an AI sandbox -- every act below is the AI's", 
			"secs": 7.0, "zoom": 58.0, "yaw": 45.0, "begin": _b_open}, 
		{"name": "01  TAKING COVER", 
			"sub": "the slot is scored, not scripted: protection, exposure, range, mates", 
			"secs": 11.0, "zoom": 25.0, "yaw": 45.0, "repick": true, 
			"begin": _b_cover}, 
		{"name": "02  GOING TO GROUND", 
			"sub": "a run that ends at cover ends on the knee", 
			"secs": 9.0, "zoom": 16.0, "yaw": 45.0, "begin": _b_slide}, 
		{"name": "03  SHOOTING AROUND IT", 
			"sub": "he leans out past the corner and steps back behind it", 
			"secs": 10.0, "zoom": 15.0, "yaw": 45.0, "repick": true, 
			"begin": _b_peek}, 
		{"name": "04  BLIND FIRE", 
			"sub": "pinned: the weapon goes over the wall and his head does not", 
			"secs": 9.0, "zoom": 15.0, "yaw": 45.0, "repick": true, 
			"begin": _b_blind, "tick": _t_blind}, 
		{"name": "05  THE SOLDIER'S EYE", 
			"sub": "the same man, from where he is standing", 
			"secs": 8.0, "zoom": 15.0, "yaw": 45.0, "pov": true, "repick": true, 
			"begin": _b_pov}, 
		{"name": "06  VAULTING IT", 
			"sub": "crouch-high cover is a shortcut, and he decides whether it is worth one", 
			"secs": 12.0, "zoom": 15.0, "yaw": 135.0, 
			"begin": _b_vault, "tick": _t_vault}, 
		{"name": "07  SCREENING THE CROSSING", 
			"sub": "smoke stops sight, never bullets -- and never scores as cover", 
			"secs": 11.0, "zoom": 24.0, "yaw": 135.0, "tick": _t_smoke, 
			"begin": _b_smoke}, 
		{"name": "08  A MAN DOWN", 
			"sub": "the medic picks his own drag destination, then treats him there", 
			"secs": 16.0, "zoom": 15.0, "yaw": 135.0, 
			"begin": _b_casualty, "tick": _t_casualty}, 
		{"name": "09  THE COVER BREAKS", 
			"sub": "the wall is carved out of the map -- the graph loses it on the same frame", 
			"secs": 13.0, "zoom": 18.0, "yaw": 45.0, "begin": _b_break}, 
		{"name": "10  CLOSE QUARTERS", 
			"sub": "inside three metres it stops being a firefight", 
			"secs": 12.0, "zoom": 13.0, "yaw": 45.0, "begin": _b_melee}, 
		{"name": "11  LET IT RUN", 
			"sub": "nothing below this line was arranged", 
			"secs": 22.0, "zoom": 44.0, "yaw": 45.0, "begin": _b_free}, 
	]




func _b_open() -> void :
	_watch = null
	_focus = _at











func _b_cover() -> void :
	var who: = _find( func(s: Soldier) -> bool:
		return s.brain != null and s.brain.state_name() == "TO COVER")
	if who == null:
		who = _find( func(s: Soldier) -> bool:
			return s.brain != null and s.brain.cp != null)
	_hold(who)












func _b_slide() -> void :
	var who: = _fittest(0)
	if who == null:
		return
	var slots: Array = game.cover.near(_def_at + _axis * 9.0, 16.0, 0)
	var best: CoverPoint = null
	var far: = 0.0
	for cp: CoverPoint in slots:
		var d: float = cp.position.distance_to(who.global_position)
		if d > far and d < 22.0:
			far = d
			best = cp
	if best == null:
		_hold(who)
		return
	who.brain.take_order(best.position, best)
	_hold(who)







func _b_peek() -> void :
	var who: = _find( func(s: Soldier) -> bool:
		return s.brain != null and s.brain.cp != null\
		and s.brain.cp.kind == CoverPoint.Kind.HIGH\
		and s.brain.has_target())
	if who == null:
		who = _find( func(s: Soldier) -> bool:
			return s.brain != null and s.brain.cp != null\
			and s.brain.cp.kind == CoverPoint.Kind.HIGH)
	_hold(who)













func _b_blind() -> void :







	var who: = _find( func(s: Soldier) -> bool:
		return s.brain != null and s.brain.cp != null\
		and not s.cls.has_bipod\
		and s.brain.cp.kind == CoverPoint.Kind.LOW\
		and s.brain.has_target())
	if who == null:
		who = _find( func(s: Soldier) -> bool:
			return s.brain != null and s.brain.cp != null and not s.cls.has_bipod)
	_hold(who)
	_mark = who


func _t_blind(_delta: float) -> void :
	if _mark == null or not is_instance_valid(_mark):
		return


	(_mark as Soldier).suppression = maxf((_mark as Soldier).suppression, 0.93)





func _b_pov() -> void :
	var who: Soldier = _mark if _mark != null and is_instance_valid(_mark)\
	else null
	if who == null or who.dead or who.downed or not _pov_worth_it(who):
		who = _find( func(s: Soldier) -> bool:
			return s.brain != null and s.brain.has_target() and not s.downed\
			and _pov_worth_it(s))
	if who == null:
		who = _find( func(s: Soldier) -> bool:
			return s.brain != null and not s.downed and _pov_worth_it(s))
	if who == null:
		who = _fittest(0)
	_pov = who
	_hold(who)













func _pov_worth_it(who: Soldier) -> bool:
	var eye: Vector3 = who.eye_position()
	var dir: Vector3 = who.desired_facing
	if who.brain != null and who.brain.has_target():
		dir = (who.brain.target_point() - eye)
		dir.y = 0.0
	if dir.length_squared() < 0.01:
		return false
	var to: Vector3 = eye + dir.normalized() * POV_CLEAR
	var q: = PhysicsRayQueryParameters3D.create(eye, to, Soldier.LAYER_WORLD, 
		[who.get_rid()])
	q.collide_with_areas = false
	return who.get_world_3d().direct_space_state.intersect_ray(q).is_empty()











func _b_vault() -> void :
	var men: = _team_near(0, _atk_at, 30.0)
	if men.is_empty():
		return
	var base: Vector3 = (men[0] as Soldier).global_position
	var at: = base - _axis * 6.0
	game.arena.add_box(Vector3(at.x, 0.0, at.z), VAULT_WALL, null, 
		{"frail": true})
	game.rebuild_terrain()
	_vault_at = at
	_vault_goal = at - _axis * 8.0
	_order_across()
	_focus = at
	_watch = men[0]







func _order_across() -> void :
	var men: = _team_near(0, _vault_at, 26.0)
	var sent: = 0
	for s: Soldier in men:
		if sent >= 5 or s.brain == null:
			continue


		if (s.global_position - _vault_at).dot(_axis) < 1.0:
			continue
		s.brain.take_order(_vault_goal
			+ _side * ((float(sent) - 2.0) * 1.6))
		sent += 1










func _t_vault(_delta: float) -> void :
	if int(_seen.get("vault", 0)) > 0:
		return
	_mark_t -= _delta
	if _mark_t > 0.0:
		return
	_mark_t = 3.0
	_order_across()










func _b_smoke() -> void :
	var men: = _team_near(0, _atk_at, 34.0)
	var mid: = (_atk_at + _def_at) * 0.5
	var thrown: = 0
	for s: Soldier in men:
		if thrown >= 3:
			break
		if s.dead or s.downed or s.brain == null:
			continue
		var to: = mid + _side * (float(thrown - 1) * Squad.SCREEN_SPACING)
		if s.can_throw_to(to) and s.start_throw(to, null, true):
			thrown += 1
	if thrown == 0:




		for k in 3:
			var c: = SmokeCloud.new()
			game.add_child(c)
			c.ignite(mid + _side * (float(k - 1) * Squad.SCREEN_SPACING), 0)
			game.register_smoke(c)
		_sub = "smoke stops sight, never bullets"






	_watch = null
	_focus = _centroid(men, mid).lerp(mid, 0.45)




func _t_smoke(delta: float) -> void :
	var men: = _team_near(0, _at, 34.0)
	if men.is_empty():
		return
	var to: Vector3 = _centroid(men, _focus)
	_focus = _focus.lerp(to, 1.0 - exp(-1.4 * delta))











func _b_casualty() -> void :







	var medic: Soldier = null
	var near: = INF
	for s: Soldier in game.soldiers:
		if s.dead or s.downed or s.brain == null:
			continue
		if s.cls.kind != SoldierClass.Kind.MEDIC:
			continue
		var d: float = s.global_position.distance_to(_at)
		if d < near:
			near = d
			medic = s
	if medic == null:



		medic = _fittest(0)
	if medic == null:
		return

	var hurt: Soldier = null
	var far: = -1.0
	for s: Soldier in game.soldiers:
		if s.dead or s.downed or s.brain == null or s == medic:
			continue
		if s.team != medic.team or s.cls.kind == SoldierClass.Kind.MEDIC:
			continue
		var d: float = s.global_position.distance_to(medic.global_position)



		if d < 6.0 or d > 26.0:
			continue
		if d > far:
			far = d
			hurt = s
	if hurt == null:
		hurt = _find( func(s: Soldier) -> bool:
			return s.team == medic.team and s != medic and s.brain != null)
	if hurt == null:
		return
	hurt.take_damage(hurt.hp + 1.0, null)
	_mark = hurt
	_mark2 = medic
	_focus = (hurt.global_position + medic.global_position) * 0.5







func _t_casualty(_delta: float) -> void :
	if _mark == null or not is_instance_valid(_mark):
		return
	var c: = _mark as Soldier




	var by: = _find( func(s: Soldier) -> bool:
		return s.drag_target == c or s.heal_target == c)
	if by == null and _mark2 != null and is_instance_valid(_mark2)\
	and not (_mark2 as Soldier).dead:
		by = _mark2 as Soldier
	if by == null or c.being_dragged or c.being_healed:



		_watch = c
		return


	_watch = null
	_focus = (by.global_position + c.global_position) * 0.5











func _b_break() -> void :
	if _break_id < 0 or game.arena == null:
		_hold(_fittest(1))
		return
	var b: Dictionary = game.arena.boxes[_break_id]
	if b.dead:
		_hold(_fittest(1))
		return
	var at: Vector3 = b.center
	at.y = 1.0
	var from: = at + _axis * 26.0 + Vector3(0.0, 0.4, 0.0)
	var r: = Rocket.new()
	game.add_child(r)
	r.launch(game, null, 0, from, (at - from).normalized())
	game.rockets_fired += 1
	game.on_sound(null, from, Game.Sfx.ROCKET)
	_watch = null
	_focus = at











func _b_melee() -> void :
	var blue: = _team_near(0, _at, 40.0)
	var red: = _team_near(1, _at, 40.0)




	while blue.size() < 2 or red.size() < 2:
		var team: int = 0 if blue.size() < 2 else 1
		var at: Vector3 = _atk_at if team == 0 else _def_at
		if game.spawn_rts_infantry(team, at) == null:
			break
		blue = _team_near(0, _at, 40.0)
		red = _team_near(1, _at, 40.0)
		if blue.size() + red.size() > 12:
			break
	var pairs: int = mini(2, mini(blue.size(), red.size()))
	if pairs <= 0:
		_hold(_fittest(0))
		return
	var gap: = Melee.RANGE * 0.85
	for i in pairs:
		var a: Soldier = blue[i]
		var b: Soldier = red[i]
		var mid: = _at + _side * (float(i) * 7.0 - 3.5)
		var y: float = a.global_position.y
		a.global_position = Vector3(mid.x - _axis.x * gap * 0.5, y, 
			mid.z - _axis.z * gap * 0.5)
		b.global_position = Vector3(mid.x + _axis.x * gap * 0.5, y, 
			mid.z + _axis.z * gap * 0.5)
		a.halt()
		b.halt()
		a.desired_facing = _axis
		b.desired_facing = - _axis
		if i == 0:
			_watch = a
	_focus = _at




func _b_free() -> void :
	_watch = null
	_focus = _at
	_pov = null




func _process(delta: float) -> void :
	if game == null:
		return
	var t0: = Time.get_ticks_usec()
	_run += delta
	if _i < 0 or _t <= 0.0:
		_next()
	_t -= delta
	_cap_t += delta

	var b: Dictionary = _beat[_i] if _i >= 0 and _i < _beat.size() else {}
	var tick = b.get("tick", null)
	if tick is Callable:
		tick.call(delta)









	if bool(b.get("repick", false)):
		_repick_t -= delta
		if _repick_t <= 0.0 and (_watch == null or not is_instance_valid(_watch)
				or (_watch is Soldier and ((_watch as Soldier).dead
					or (_watch as Soldier).downed))):
			_repick_t = 1.2
			var again = b.get("begin", null)
			if again is Callable:
				again.call()

	_keep_t -= delta
	if _keep_t <= 0.0:
		_keep_t = KEEP_EVERY
		_replenish()

	_sample_t -= delta
	if _sample_t <= 0.0:
		_sample_t = 1.0 / SAMPLE_HZ
		_sample()

	_aim_camera(delta)
	if _face != null:
		_face.queue_redraw()
	_cost_us += Time.get_ticks_usec() - t0
	_cost_n += 1


func _next() -> void :
	_report()
	_seen.clear()
	_i += 1
	if _i >= _beat.size():



		_i = 0
	var b: Dictionary = _beat[_i]
	_t = float(b.get("secs", 8.0))
	_name = str(b.get("name", ""))
	_sub = str(b.get("sub", ""))
	_cap_t = 0.0
	_zoom = float(b.get("zoom", _zoom))
	_yaw = float(b.get("yaw", _yaw))
	_mark = null
	_mark2 = null
	_mark_t = 0.0
	_pov = null
	_watch = null
	var begin = b.get("begin", null)
	if begin is Callable:
		begin.call()
	print("[showcase] %5.1f s  %s" % [_run, _name])




func _aim_camera(delta: float) -> void :
	if _watch != null and is_instance_valid(_watch):
		_focus = _watch.global_position
	elif _watch != null:
		_watch = null




	var at: Vector3 = game.camera_focus()
	var k: float = 1.0 - exp( - FOLLOW_EASE * delta)
	game.look_at_ground(at.lerp(Vector3(_focus.x, 0.0, _focus.z), k))
	_yaw_now = _yaw_now + clampf(wrapf(_yaw - _yaw_now, -180.0, 180.0), 
		- YAW_EASE * delta, YAW_EASE * delta)
	game.set_showcase_view(_zoom, _yaw_now)

	if _pov != null and ( not is_instance_valid(_pov) or _pov.dead):
		_pov = null
	if _pov != null:
		_drive_pov(delta)
	elif _pov_cam != null and _pov_cam.current:
		game.camera.make_current()








func _drive_pov(delta: float) -> void :
	if _pov_cam == null:
		_pov_cam = Camera3D.new()
		_pov_cam.name = "ShowcasePOV"
		_pov_cam.projection = Camera3D.PROJECTION_PERSPECTIVE
		_pov_cam.fov = POV_FOV
		_pov_cam.near = 0.08
		_pov_cam.far = 400.0
		game.add_child(_pov_cam)
		_pov_pos = _pov.eye_position() + _pov.desired_facing * POV_LEAD
		_pov_look = _pov_pos + _pov.desired_facing * POV_REACH

	var eye: Vector3 = _pov.eye_position()
	var look: Vector3 = eye + _pov.desired_facing * POV_REACH




	if _pov.brain != null and _pov.brain.has_target():
		look = _pov.brain.target_point()










	var dir: Vector3 = (look - eye).normalized()
	var space: = _pov.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(eye, eye + dir * POV_LEAD, 
		Soldier.LAYER_WORLD, [_pov.get_rid()])
	q.collide_with_areas = false
	var hit: = space.intersect_ray(q)
	var lead: float = POV_LEAD
	if not hit.is_empty():
		lead = maxf(eye.distance_to(hit.position) - 0.1, 0.0)
	eye += dir * lead
	var k: float = 1.0 - exp( - POV_EASE * delta)
	_pov_pos = _pov_pos.lerp(eye, k)
	_pov_look = _pov_look.lerp(look, k)
	if _pov_pos.distance_squared_to(_pov_look) < 0.04:
		return
	_pov_cam.global_position = _pov_pos
	_pov_cam.look_at(_pov_look, Vector3.UP)
	if not _pov_cam.current:
		_pov_cam.make_current()




func _build_caption() -> void :
	_cap = CanvasLayer.new()
	_cap.name = "ShowcaseCaption"



	_cap.layer = 12
	add_child(_cap)
	_face = Control.new()



	_face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_face.draw.connect(_draw_caption)
	_cap.add_child(_face)


func _draw_caption() -> void :
	var size: Vector2 = _face.get_viewport_rect().size
	if size.x < 4.0:
		return




	var bar: float = roundf(size.y * BAR_H)
	var black: = Color(0.03, 0.035, 0.045, 1.0)
	_face.draw_rect(Rect2(0.0, 0.0, size.x, bar), black, true)
	_face.draw_rect(Rect2(0.0, size.y - bar, size.x, bar), black, true)

	var font: Font = ThemeDB.fallback_font
	var a: float = clampf(_cap_t / CAP_FADE, 0.0, 1.0)\
	* clampf(_t / CAP_FADE, 0.0, 1.0)
	if a > 0.004:
		var big: int = maxi(int(size.y * 0.03), 13)
		var small: int = maxi(int(size.y * 0.0175), 10)
		var x: = roundf(size.x * 0.045)
		var base: = size.y - bar * 0.3
		_face.draw_string(font, Vector2(x, base - float(small) * 1.55), _name, 
			HORIZONTAL_ALIGNMENT_LEFT, -1, big, Color(COL_INK, a))
		_face.draw_string(font, Vector2(x, base), _sub, 
			HORIZONTAL_ALIGNMENT_LEFT, -1, small, Color(COL_DIM, a * 0.92))



		_face.draw_rect(Rect2(x, base - float(big) * 2.15, 
			float(big) * 1.3, maxf(size.y * 0.0022, 1.0)), 
			Color(COL_RULE, a), true)




	var done: float = 0.0
	var total: float = _length()
	for i in _i:
		done += float(_beat[i].get("secs", 6.0))
	if _i >= 0:
		done += maxf(float(_beat[_i].get("secs", 6.0)) - _t, 0.0)
	var rule: float = maxf(size.y * 0.0028, 2.0)
	var w: float = size.x * clampf(done / maxf(total, 0.001), 0.0, 1.0)
	_face.draw_rect(Rect2(0.0, size.y - rule, size.x, rule), 
		Color(COL_DIM, 0.18), true)
	_face.draw_rect(Rect2(0.0, size.y - rule, w, rule), COL_RULE, true)





func _replenish() -> void :
	for team in 2:
		if _team_near(team, _at, KEEP_REACH).size() >= KEEP:
			continue
		var at: Vector3 = _atk_at if team == 0 else _def_at



		var p: Vector3 = at + _axis * (6.0 if team == 0 else -6.0)\
		+ _side * randf_range(-7.0, 7.0)
		game.spawn_rts_infantry(team, p)








func _sample() -> void :
	var n: = {}
	for s: Soldier in game.soldiers:
		if s.dead or not is_instance_valid(s):
			continue
		if s.cover_entry == Soldier.CoverEntry.SLIDE\
		or s.cover_entry == Soldier.CoverEntry.PREP:
			n["slide"] = int(n.get("slide", 0)) + 1
		if s.vault_state != Soldier.Vault.NONE:
			n["vault"] = int(n.get("vault", 0)) + 1
		if s.blind_fire:
			n["blind"] = int(n.get("blind", 0)) + 1
		if s.in_melee:
			n["melee"] = int(n.get("melee", 0)) + 1
		if s.being_dragged:
			n["dragged"] = int(n.get("dragged", 0)) + 1
		if s.being_healed:
			n["healed"] = int(n.get("healed", 0)) + 1
		if s.downed:
			n["down"] = int(n.get("down", 0)) + 1
		if s.brain == null or s.downed:
			continue
		if s.brain.cp != null:
			n["cover"] = int(n.get("cover", 0)) + 1
		if s.brain.state_name() == "PEEK":
			n["peek"] = int(n.get("peek", 0)) + 1
	n["smoke"] = game.smokes.size()





	for k in n:
		_seen[k] = maxi(int(_seen.get(k, 0)), int(n[k]))







func _report() -> void :
	if _i < 0 or _seen.is_empty():
		return




	var parts: Array = []
	for k in ["cover", "peek", "slide", "vault", "blind", "smoke", "down", 
			"dragged", "healed", "melee"]:
		var n: int = int(_seen.get(k, 0))
		if n > 0:
			parts.append("%s=%d" % [k, n])
	print("[showcase]   ^^^ %s -- caught %s -- director %.3f ms/frame"
		%[_name, 
			" ".join(parts) if not parts.is_empty()
				else "NOTHING; the beat filmed an empty frame", 
			float(_cost_us) / maxf(float(_cost_n), 1.0) * 0.001])
	_cost_us = 0
	_cost_n = 0









func _find(ok: Callable) -> Soldier:
	var best: Soldier = null
	var near: = INF
	for s: Soldier in game.soldiers:
		if s.dead or s.downed or not is_instance_valid(s):
			continue
		if not ok.call(s):
			continue
		var d: float = s.global_position.distance_squared_to(_at)
		if d < near:
			near = d
			best = s
	return best



func _team_near(team: int, at: Vector3, r: float) -> Array:
	var out: Array = []
	for s: Soldier in game.soldiers:
		if s.dead or s.downed or s.team != team or s.brain == null:
			continue
		if s.global_position.distance_to(at) <= r:
			out.append(s)
	out.sort_custom( func(a: Soldier, b: Soldier) -> bool:
		return a.global_position.distance_squared_to(at)\
		< b.global_position.distance_squared_to(at))
	return out




func _fittest(team: int) -> Soldier:
	var men: = _team_near(team, _at, 55.0)
	return men[0] if not men.is_empty() else null



func _centroid(men: Array, fallback: Vector3) -> Vector3:
	if men.is_empty():
		return fallback
	var sum: = Vector3.ZERO
	for s: Soldier in men:
		sum += s.global_position
	return sum / float(men.size())


func _hold(who: Soldier) -> void :
	if who == null:
		_watch = null
		return
	_watch = who
