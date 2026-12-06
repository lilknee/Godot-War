class_name DirectPlan
extends RefCounted

static var OLD_C_KEY: bool = UserArgs.args.has("--oldckey")













const DIRECT: = preload("res://scripts/ai/direct_control.gd")
const BREACH_DRILL: = preload("res://scripts/ai/direct_breach.gd")


const FIELD: = 3
const BREACH: = 4
const BLOW: = 5
const BOUND: = 6
const GET_HIM: = 7
const SHELL: = 8



const ROCKET: = 9

const ROCKET_R: = 1.1

const NO_CIRCLE: = Vector3(0.0, -1000.0, 0.0)


static var SMOKE_COL: = Color(0.3, 0.52, 0.72, 0.95)
static var SMOKE_FAINT: = Color(0.3, 0.52, 0.72, 0.34)
static var HOLE_DOOR: = Color(0.91, 0.78, 0.52, 0.8)
static var HOLE_WINDOW: = Color(0.55, 0.74, 0.86, 0.8)
static var FAN_COL: = Color(0.91, 0.78, 0.52, 0.62)
const ARC_STEPS: = 22
const WHEEL_STEP: = 2.0

const HOLE_PICK_PX: = 64.0

const REACH_PER_FRAME: = 5

var cl = null

var tool: = -1
var by_menu: = false

var r: = DIRECT.SUPPRESS_R
var field_r: = DirectStance.FIELD_R
var press: = Vector2.INF
var press_btn: = 0
var from: = Vector3.INF
var drag: = false

var fire_to: = Vector3.INF

var hole_b = null
var hole = null
var _reach: = {}

var wall: = {}

var _rocket_ms: = -100000
var _rocket_at: = Vector3.INF


func _init(layer) -> void :
	cl = layer


func is_open() -> bool:
	return tool >= 0


func close() -> void :
	tool = -1
	by_menu = false
	press = Vector2.INF
	drag = false
	fire_to = Vector3.INF
	hole = null
	hole_b = null
	wall = {}



func toggle(k: int, menu: = false) -> bool:
	if tool == k:
		close()
		return false
	if k == SHELL:
		if HullDirect.hulls_of(cl.selected_vehicles).is_empty():
			return false
	elif k == ROCKET:
		if CommandRows.rocket_man(cl, cl._ground_under_mouse()) == null and CommandRows.launchers(cl).is_empty():
			return false
	else:
		var men: Array = _hands()
		if men.is_empty() or not _has(men, k):
			return false
	cl._end_placing()
	tool = k
	by_menu = menu
	press = Vector2.INF
	drag = false
	return true


static func _has(men: Array, k: int) -> bool:
	for m in men:
		match k:
			DIRECT.Kind.SMOKE:
				if m.body.smokes > 0:
					return true
			DIRECT.Kind.GRENADE:
				if m.body.grenades > 0:
					return true
			DIRECT.Kind.SUPPRESS:
				if not m.body.dry():
					return true
			_:
				return true
	return false


func _held() -> bool:
	if tool == SHELL:
		return not HullDirect.hulls_of(cl.selected_vehicles).is_empty()
	if tool == ROCKET:
		for m in CommandRows.launchers(cl):
			if int(m.body.rockets) > 0:
				return true
		return false
	return not _hands().is_empty()





func _hands() -> Array:
	var men: Array = DIRECT.men_of(cl.selected_men)
	if not men.is_empty() or not CommandLayout.on:
		return men
	for m in cl.selected_men:
		if DIRECT.can(m):
			men.append(m)
	return men




func _take() -> void :
	if CommandLayout.on and DIRECT.men_of(cl.selected_men).is_empty() and not cl.selected_men.is_empty():
		cl.set_direct(true)



func input(e: InputEvent) -> bool:
	if e is InputEventKey and e.pressed and e.keycode == KEY_ESCAPE:
		close()
		return true
	cl._prune_selection()
	if not _held():
		close()
		return false
	if press != Vector2.INF:
		if e is InputEventMouseMotion:
			_motion()
			return true
		if e is InputEventMouseButton and not e.pressed and e.button_index == press_btn:
			_release()
			return true
	if not (e is InputEventMouseButton) or e.shift_pressed or not e.pressed:
		return false
	match e.button_index:
		MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT:
			if e.button_index == MOUSE_BUTTON_RIGHT and not by_menu:
				close()
				return true
			match tool:
				ROCKET:
					var rp: Vector3 = _point_under_mouse()


					if rp != Vector3.INF and CommandRows.rocket_man(cl, rp, true, true) != null\
					and cl._give("direct_rocket", [rp]):
						cl._say(RadioChatter.Act.ATTACK)
						_rocket_ms = Time.get_ticks_msec()
						_rocket_at = rp
					return true
				BREACH:
					if hole != null and _hole_lit(hole):
						var h = hole
						close()
						_take()
						cl._give("direct_breach", [h.b, int(h.idx)])
						cl._say(RadioChatter.Act.ATTACK)
					return true
				BLOW:
					if not wall.is_empty():
						var w: Dictionary = wall
						close()
						_take()
						cl._give("direct_blow", [w.b, w.at, w.normal])
						cl._say(RadioChatter.Act.ATTACK)
					return true
				GET_HIM:
					var cas = cl._casualty_under_mouse()
					if cas != null:
						close()
						cl._give("direct_get_him", [cas])
						cl._say(RadioChatter.Act.MOVE)
					return true
				SHELL:
					var sp: Vector3 = _point_under_mouse()
					if sp != Vector3.INF:
						close()
						cl._give("hull_shell", [sp])
						cl._say(RadioChatter.Act.ATTACK)
					return true
			var at: Vector3 = cl._ground_under_mouse()
			if at == Vector3.INF:
				return true
			if tool == DIRECT.Kind.SUPPRESS or tool == FIELD or tool == BOUND:
				press = cl.get_viewport().get_mouse_position()
				press_btn = e.button_index
				from = at
				drag = false
				fire_to = Vector3.INF
				return true
			_commit_throw(at)
			return true
		MOUSE_BUTTON_WHEEL_UP:
			if tool == FIELD:
				field_r = minf(field_r + WHEEL_STEP, DirectStance.FIELD_MAX_R)
				return true
			if tool == DIRECT.Kind.SUPPRESS or tool == BOUND:
				r = minf(r + WHEEL_STEP, DIRECT.SUPPRESS_MAX_R)
				return true
		MOUSE_BUTTON_WHEEL_DOWN:
			if tool == FIELD:
				field_r = maxf(field_r - WHEEL_STEP, DirectStance.FIELD_MIN_R)
				return true
			if tool == DIRECT.Kind.SUPPRESS or tool == BOUND:
				r = maxf(r - WHEEL_STEP, DIRECT.SUPPRESS_MIN_R)
				return true
	return false


func _motion() -> void :
	if cl.get_viewport().get_mouse_position().distance_to(press) < cl.BOX_MIN * 2.0:
		return
	var g: Vector3 = cl._ground_under_mouse()
	if g == Vector3.INF:
		return
	drag = true
	if tool == BOUND:
		fire_to = g
		return
	var d: float = Vector2(g.x - from.x, g.z - from.z).length()
	if tool == FIELD:
		field_r = clampf(d, DirectStance.FIELD_MIN_R, DirectStance.FIELD_MAX_R)
	else:
		r = clampf(d, DIRECT.SUPPRESS_MIN_R, DIRECT.SUPPRESS_MAX_R)


func _release() -> void :
	var at: Vector3 = from if drag else cl._ground_under_mouse()
	if at == Vector3.INF:
		at = from
	match tool:
		BOUND:
			_commit_bound(from, fire_to)
		FIELD:
			var fr: = field_r
			close()
			cl._give("direct_field", [at, fr])
			cl._say(RadioChatter.Act.MOVE)
		_:
			_commit_suppress(at)


func _commit_throw(at: Vector3) -> void :
	var k: = tool
	close()
	cl._give("direct_throw", [k, at])
	cl._say(RadioChatter.Act.ATTACK)


func _commit_suppress(at: Vector3) -> void :
	var rr: = r
	close()
	if at == Vector3.INF:
		return
	cl._give("direct_suppress", [at, rr])
	cl._say(RadioChatter.Act.ATTACK)
	cl._fire_pulses.append([Vector3(at.x, 0.0, at.z), rr, float(Time.get_ticks_msec()) * 0.001])


func _commit_bound(to: Vector3, circle: Vector3) -> void :
	var rr: = r
	close()
	if to == Vector3.INF:
		return
	_take()
	cl._give("direct_bound", [to, circle if circle != Vector3.INF else NO_CIRCLE, rr])
	cl._say(RadioChatter.Act.MOVE)
	if circle != Vector3.INF:
		cl._fire_pulses.append([Vector3(circle.x, 0.0, circle.z), rr, float(Time.get_ticks_msec()) * 0.001])



func _point_under_mouse() -> Vector3:
	var cam: Camera3D = cl.game.view_camera()

	if cam == null or cl.net_mouse != null:
		return cl._ground_under_mouse()
	var mp: Vector2 = cl.get_viewport().get_mouse_position()
	var o: = cam.project_ray_origin(mp)
	var d: = cam.project_ray_normal(mp)
	var space = cam.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(o, o + d * 600.0, Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
	var hit: Dictionary = space.intersect_ray(q)
	return hit.position if not hit.is_empty() else cl._ground_under_mouse()




func key(e: InputEventKey) -> bool:
	if e.ctrl_pressed or e.meta_pressed or e.shift_pressed:
		return false
	match e.keycode:
		KEY_TAB:
			if e.echo or not CommandWheel.on:
				return false
			return cl.open_wheel_by_key()
		KEY_G:

			if CommandLayout.on:
				if e.echo or cl.selected_men.is_empty():
					return false
				var gst: Dictionary = CommandRows.state_of(cl)
				if gst.is_empty() or not CommandRows.can(CommandRows.ROCKET, gst):
					return false
				CommandRows.give(cl, CommandRows.ROCKET)
				return true
			if e.echo or cl.go_codes == null:
				return false
			return cl.go_codes.go_next()
		KEY_ESCAPE:
			if cl.go_codes != null and cl.go_codes.armed >= 0:
				cl.go_codes.armed = -1
				return true
			return false
		KEY_Z:


			if CommandLayout.on and not cl.selected_men.is_empty():
				return not e.echo and CommandRows.cycle_posture(cl)

			if CommandLayout.on or cl.direct_card().is_empty():
				return false
			cl.direct_card_press(0)
			return true
		KEY_X, KEY_C, KEY_V:





			if CommandLayout.on and not cl.selected_men.is_empty() and not (e.keycode == KEY_C and cl.game != null
					and (cl.game.camera_following() or (cl._camera_follow_target() != null
					and (OLD_C_KEY or cl.selected_men.size() == 1)))):
				if e.echo:
					return false
				if e.keycode == KEY_V:
					return CommandRows.flip_fire(cl)
				var st: Dictionary = CommandRows.state_of(cl)
				if st.is_empty():
					return false
				var id: int = StanceMenu.THROW_SMOKE if e.keycode == KEY_X else StanceMenu.THROW_NADE
				if CommandRows.can(id, st):
					CommandRows.give(cl, id)
				return true
			if DIRECT.men_of(cl.selected_men).is_empty():
				return false

			if e.keycode == KEY_C and cl.game != null and cl.game.camera_following():
				return false
			cl.direct_card_press(1 if e.keycode == KEY_X else (2 if e.keycode == KEY_C else 3))
			return true
	return false





func draw(im: ImmediateMesh) -> void :
	if DefiladeLens.on:
		cl.lens_of().poll(cl.get_process_delta_time())
	if cl.go_codes != null:
		cl.go_codes.draw(im)
	var men: Array = DIRECT.men_of(cl.selected_men)
	if tool == SHELL or (tool < 0 and men.is_empty()):
		_draw_hulls(im)
	if not men.is_empty():
		_draw_jobs(im, men)
		if cl.lens != null and cl.lens.is_up():
			_draw_routes(im, men)
	if tool == ROCKET:
		_draw_rocket(im)
		return

	if men.is_empty() and tool >= 0 and tool != SHELL:
		men = _hands()
	if men.is_empty() and tool != SHELL:
		return
	if tool < 0:
		return
	match tool:
		BREACH:
			_draw_holes(im, men)
			return
		BLOW:
			_draw_wall(im, men)
			return
		GET_HIM:
			_draw_casualties(im)
			return
		SHELL:
			_draw_shell(im)
			return
	var at: Vector3 = from if drag else cl._ground_under_mouse()
	if press != Vector2.INF and not drag:
		at = from
	if at == Vector3.INF:
		return
	match tool:
		DIRECT.Kind.SUPPRESS:
			_draw_area(im, men, at, r, 1.0, true)
		FIELD:
			_draw_field_preview(im, men, at, field_r)
		BOUND:
			_draw_bound(im, men, from if press != Vector2.INF else at)
		_:
			_draw_throw(im, men, tool, at)


func _draw_jobs(im: ImmediateMesh, men: Array) -> void :
	var seen: Array = []
	for m in men:
		if m.fof_at != Vector3.INF:
			_fan(im, m.body.global_position, m.fof_at, m.fof_r, Color(FAN_COL, FAN_COL.a * 0.55))
		var j = m.direct_job
		if j == null:
			continue
		var p: Vector3 = m.body.global_position
		if j.kind == DIRECT.Kind.SUPPRESS:
			var key: = [j.at, j.r]
			if not seen.has(key):
				seen.append(key)
				cl._area_ring(im, j.at, j.r, Color(cl.FIRE_COL.r, cl.FIRE_COL.g, cl.FIRE_COL.b, cl.FIRE_COL.a * 0.75))
				var c: = Vector3(j.at.x, 0.12, j.at.z)
				cl._fire_dots(im, c, j.r, Color(cl.FIRE_COL.r, cl.FIRE_COL.g, cl.FIRE_COL.b, 0.4))
			_fire_line(im, p, j.at, 0.36)
		else:
			var col: Color = SMOKE_COL if j.kind == DIRECT.Kind.SMOKE else cl.ORDER_RED
			_ring_on(im, j.at, 0.55, col)
			cl._line_begin(im)
			im.surface_set_color(Color(col, 0.18))
			im.surface_add_vertex(p + Vector3.UP * 0.07)
			im.surface_set_color(Color(col, 0.7))
			im.surface_add_vertex(Vector3(j.at.x, j.at.y + 0.1, j.at.z))


func _ring_on(im: ImmediateMesh, at: Vector3, rr: float, col: Color) -> void :
	cl._line_begin(im)
	cl._ring(im, Vector3(at.x, at.y + 0.1, at.z), rr, col)



func _fire_line(im: ImmediateMesh, from_p: Vector3, to: Vector3, a: float) -> void :
	cl._line_begin(im)
	var col: Color = cl.FIRE_COL
	var s: = from_p + Vector3.UP * 1.1
	var e: = Vector3(to.x, to.y + 0.3, to.z)
	var mid: = s.lerp(e, 0.22)
	im.surface_set_color(Color(col, 0.0))
	im.surface_add_vertex(s)
	im.surface_set_color(Color(col, a))
	im.surface_add_vertex(mid)
	im.surface_set_color(Color(col, a))
	im.surface_add_vertex(mid)
	im.surface_set_color(Color(col, 0.0))
	im.surface_add_vertex(e)


func _draw_area(im: ImmediateMesh, men: Array, at: Vector3, rr: float, k: float, lines: bool) -> void :
	var col: Color = cl.FIRE_COL
	cl._area_ring(im, at, rr, Color(col, col.a * k))
	var c: = Vector3(at.x, 0.12, at.z)
	cl._ring(im, c, rr * 1.012, Color(col, col.a * 0.55 * k))
	cl._ring(im, c, rr * 0.988, Color(col, col.a * 0.55 * k))
	cl._fire_dots(im, c, rr, Color(col, 0.5 * k))
	if lines:
		for m in men:
			if not m.body.dry():
				_fire_line(im, m.body.global_position, at, 0.5)



func _fan(im: ImmediateMesh, p: Vector3, at: Vector3, rr: float, col: Color) -> void :
	cl._line_begin(im)
	var half: float = DirectStance.fan_half(p, at, rr)
	var to: = Vector3(at.x - p.x, 0.0, at.z - p.z)
	var d: = to.length()
	if d < 0.5:
		return
	var dir: = to / d
	var far: = d + rr + DirectStance.FAN_PAST
	var o: = Vector3(p.x, p.y + 0.1, p.z)
	var prev: = Vector3.INF
	for i in 13:
		var a: = lerpf( - half, half, float(i) / 12.0)
		var q: = o + dir.rotated(Vector3.UP, a) * far
		if i == 0 or i == 12:
			im.surface_set_color(Color(col, col.a * 0.25))
			im.surface_add_vertex(o)
			im.surface_set_color(col)
			im.surface_add_vertex(q)
		if prev != Vector3.INF:
			im.surface_set_color(col)
			im.surface_add_vertex(prev)
			im.surface_set_color(col)
			im.surface_add_vertex(q)
		prev = q


func _draw_field_preview(im: ImmediateMesh, men: Array, at: Vector3, rr: float) -> void :
	cl._line_begin(im)
	cl._ring(im, Vector3(at.x, at.y + 0.12, at.z), rr, FAN_COL)
	cl._ring(im, Vector3(at.x, at.y + 0.12, at.z), rr * 0.985, Color(FAN_COL, 0.25))
	for m in men:
		_fan(im, m.body.global_position, at, rr, FAN_COL)


func _draw_bound(im: ImmediateMesh, men: Array, to: Vector3) -> void :
	cl._line_begin(im)
	cl._ring(im, Vector3(to.x, to.y + 0.1, to.z), 1.1, cl.MAN_COL)
	var c: = Vector3.ZERO
	for m in men:
		c += m.body.global_position
	c /= float(maxi(men.size(), 1))

	var d: = Vector3(to.x - c.x, 0.0, to.z - c.z)
	var total: = d.length()
	if total > 0.5:
		var dir: = d / total
		var across: = dir.cross(Vector3.UP).normalized()
		im.surface_set_color(Color(cl.MAN_ORDER_COL, 0.15))
		im.surface_add_vertex(c + Vector3.UP * 0.08)
		im.surface_set_color(cl.MAN_ORDER_COL)
		im.surface_add_vertex(to + Vector3.UP * 0.08)
		var k: = 0
		while k < 12:
			var t: = minf(total, DirectBound.LEAP * (1.0 + float(k) * 0.5))
			var q: = c + dir * t + Vector3.UP * 0.08
			var side: = across * (1.2 if k % 2 == 0 else -1.2)
			im.surface_set_color(cl.MAN_ORDER_COL)
			im.surface_add_vertex(q)
			im.surface_set_color(cl.MAN_ORDER_COL)
			im.surface_add_vertex(q + side)
			if t >= total:
				break
			k += 1
	if fire_to != Vector3.INF:
		_draw_area(im, men, fire_to, r, 1.0, true)



func _building_under_mouse():
	var cam: Camera3D = cl.game.view_camera()
	if cam == null or cl.game.arena == null:
		return null
	var mp: Vector2 = cl.get_viewport().get_mouse_position()
	var o: = cam.project_ray_origin(mp)
	var d: = cam.project_ray_normal(mp)
	var space = cam.get_world_3d().direct_space_state
	var q: = PhysicsRayQueryParameters3D.create(o, o + d * 600.0, Soldier.LAYER_WORLD | Soldier.LAYER_ROOF)
	var hit: Dictionary = space.intersect_ray(q)
	if not hit.is_empty():
		var b = cl.game.arena.building_at(hit.position, 0.9)
		if b != null:
			return b
	var g: Vector3 = cl._ground_under_mouse()
	return cl.game.arena.building_at(g, 3.0) if g != Vector3.INF else null


func _hole_lit(h) -> bool:
	if h.door:
		return h.storey == 0
	return _reach.has(h) and _reach[h] != Vector3.INF




func _draw_holes(im: ImmediateMesh, men: Array) -> void :
	var b = _building_under_mouse()
	if b == null or b.fallen or not (b is BuildingGen.Building):
		hole = null
		hole_b = null
		return
	hole_b = b
	var cam: Camera3D = cl.game.view_camera()
	var mp: Vector2 = cl.get_viewport().get_mouse_position()
	var best = null
	var best_d: = HOLE_PICK_PX
	var asked: = 0
	var space = cam.get_world_3d().direct_space_state
	var eye: Vector3 = cam.global_position
	for h in BREACH_DRILL.holes_of(b):
		if not h.door and not _reach.has(h) and asked < REACH_PER_FRAME:
			asked += 1
			_reach[h] = BREACH_DRILL.stand_for(space, cl.game.map, h)
		var lit: = _hole_lit(h)

		if lit and _faces(h, eye) and not cam.is_position_behind(h.middle()):
			var d: float = cam.unproject_position(h.middle()).distance_to(mp)
			if d < best_d:
				best_d = d
				best = h
	hole = best
	for h in BREACH_DRILL.holes_of(b):
		if not _faces(h, eye):
			continue
		var col: Color = HOLE_DOOR if h.door else HOLE_WINDOW
		if not _hole_lit(h):
			_hole_rect(im, h, Color(col, 0.16), 0.0)
			continue

		var hot: bool = h == hole
		var k: Color = Color(col, 1.0) if hot else col
		_hole_rect(im, h, k, 0.0)
		_hole_rect(im, h, k, 0.025)
		_hole_rect(im, h, Color(k, k.a * 0.6), 0.05)
		if hot:

			_hole_hatch(im, h, Color(col, 0.42))
			_hole_rect(im, h, Color(col, 0.5), 0.11)
	if hole != null and not men.is_empty():
		var stand: Vector3 = _reach.get(hole, Vector3.INF) if not hole.door else Vector3(hole.pos.x, 0.0, hole.pos.z) + hole.normal * 0.6
		if stand != Vector3.INF:
			_ring_on(im, stand, 0.42, cl.MAN_COL)
			cl._line_begin(im)
			var m = men[0]
			for q in men:
				if q.body.global_position.distance_squared_to(stand) < m.body.global_position.distance_squared_to(stand):
					m = q
			im.surface_set_color(Color(cl.MAN_ORDER_COL, 0.2))
			im.surface_add_vertex(m.body.global_position + Vector3.UP * 0.07)
			im.surface_set_color(cl.MAN_ORDER_COL)
			im.surface_add_vertex(Vector3(stand.x, stand.y + 0.09, stand.z))


func _faces(h, eye: Vector3) -> bool:
	return (eye - h.pos).dot(h.normal) > 0.0


func _hole_hatch(im: ImmediateMesh, h, col: Color) -> void :
	cl._line_begin(im)
	var n: Vector3 = h.normal * 0.05
	var a: Vector3 = h.pos - h.along * h.w * 0.5 + n
	var b: Vector3 = h.pos + h.along * h.w * 0.5 + n
	var rows: = 9
	for i in rows:
		var y: float = lerpf(h.lo, h.hi, (float(i) + 0.5) / float(rows))
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(a.x, y, a.z))
		im.surface_set_color(col)
		im.surface_add_vertex(Vector3(b.x, y, b.z))


func _hole_rect(im: ImmediateMesh, h, col: Color, grow: float) -> void :
	cl._line_begin(im)
	var n: Vector3 = h.normal * 0.05
	var a: Vector3 = h.pos - h.along * (h.w * 0.5 + grow) + n
	var b: Vector3 = h.pos + h.along * (h.w * 0.5 + grow) + n
	var y0: float = h.lo - grow
	var y1: float = h.hi + grow
	var pts: = [Vector3(a.x, y0, a.z), Vector3(b.x, y0, b.z), Vector3(b.x, y1, b.z), Vector3(a.x, y1, a.z)]
	for i in 4:
		im.surface_set_color(col)
		im.surface_add_vertex(pts[i])
		im.surface_set_color(col)
		im.surface_add_vertex(pts[(i + 1) % 4])



func _draw_wall(im: ImmediateMesh, _men: Array) -> void :
	var cam: Camera3D = cl.game.view_camera()
	if cam == null:
		return
	var mp: Vector2 = cl.get_viewport().get_mouse_position()
	var o: = cam.project_ray_origin(mp)
	wall = DirectBlow.wall_under(cl.game, o, o + cam.project_ray_normal(mp) * 600.0)
	if wall.is_empty():
		return
	var at: Vector3 = wall.at
	var n: Vector3 = wall.normal
	var along: = Vector3( - n.z, 0.0, n.x)
	cl._line_begin(im)
	var hw: = DirectBlow.HOLE_W * 0.5
	var pts: = [at - along * hw + n * 0.06 - Vector3.UP * 1.0, at + along * hw + n * 0.06 - Vector3.UP * 1.0, 
		at + along * hw + n * 0.06 + Vector3.UP * 1.1, at - along * hw + n * 0.06 + Vector3.UP * 1.1]
	for i in 4:
		im.surface_set_color(Dossier.GOLD)
		im.surface_add_vertex(pts[i])
		im.surface_set_color(Dossier.GOLD)
		im.surface_add_vertex(pts[(i + 1) % 4])

	var cx: = [at - along * 0.17 + n * 0.06 - Vector3.UP * 0.12, at + along * 0.17 + n * 0.06 - Vector3.UP * 0.12, 
		at + along * 0.17 + n * 0.06 + Vector3.UP * 0.12, at - along * 0.17 + n * 0.06 + Vector3.UP * 0.12]
	for i in 4:
		im.surface_set_color(cl.ORDER_RED)
		im.surface_add_vertex(cx[i])
		im.surface_set_color(cl.ORDER_RED)
		im.surface_add_vertex(cx[(i + 1) % 4])
	_ring_on(im, Vector3(at.x, 0.0, at.z) + n * DirectBlow.LETHAL, 0.01, Color(0, 0, 0, 0))
	_ring_on(im, Vector3(at.x, 0.0, at.z), DirectBlow.LETHAL, Color(cl.ORDER_RED, 0.34))


func _draw_casualties(im: ImmediateMesh) -> void :
	var under = cl._casualty_under_mouse()
	for s in cl.game.soldiers:
		if not is_instance_valid(s) or s.team != cl.team or s.dead or not s.downed:
			continue
		var hot: bool = under != null and under.body == s
		_ring_on(im, s.global_position, 0.8, Color(Dossier.GOLD, 0.95 if hot else 0.55))
		if hot:
			_ring_on(im, s.global_position, 0.95, Color(Dossier.GOLD, 0.4))



func _draw_hulls(im: ImmediateMesh) -> void :
	for v in cl.selected_vehicles:
		if not is_instance_valid(v) or v.hull_direct == null:
			continue
		var at: Vector3 = v.hull_direct.shell_at
		if at == Vector3.INF:
			continue
		_ring_on(im, at, 0.9, cl.ORDER_RED)
		cl._line_begin(im)
		im.surface_set_color(Color(cl.ORDER_RED, 0.1))
		im.surface_add_vertex(v.global_position + Vector3.UP * 1.6)
		im.surface_set_color(Color(cl.ORDER_RED, 0.55))
		im.surface_add_vertex(at)


func _draw_shell(im: ImmediateMesh) -> void :
	var at: = _point_under_mouse()
	if at == Vector3.INF:
		return
	_ring_on(im, Vector3(at.x, at.y - 0.09, at.z), 1.0, cl.ORDER_RED)
	_ring_on(im, Vector3(at.x, at.y - 0.09, at.z), 0.3, cl.ORDER_RED)
	for v in HullDirect.hulls_of(cl.selected_vehicles):
		cl._line_begin(im)
		im.surface_set_color(Color(cl.ORDER_RED, 0.12))
		im.surface_add_vertex(v.global_position + Vector3.UP * 1.6)
		im.surface_set_color(Color(cl.ORDER_RED, 0.7))
		im.surface_add_vertex(at)





func _draw_rocket(im: ImmediateMesh) -> void :
	var at: = _point_under_mouse()
	if at == Vector3.INF:
		return
	var m = CommandRows.rocket_man(cl, at, false, true)
	var k: float = 1.0 if m != null else 0.35
	var since: = float(Time.get_ticks_msec() - _rocket_ms) * 0.001


	var ink = cl.get("_ink")
	if ink != null:
		var ic: Color = ink.ink(OrderInk.Ink.ATTACK)
		ic.a *= k
		var g: = Vector3(at.x, at.y + 0.09, at.z)
		ink.ring(g, ic, ROCKET_R)
		ink.dot(g, ic, 0.13)
		for d in [Vector3(1.0, 0.0, 0.0), Vector3(-1.0, 0.0, 0.0), Vector3(0.0, 0.0, 1.0), Vector3(0.0, 0.0, -1.0)]:
			ink.seg(g + d * (ROCKET_R + 0.12), g + d * (ROCKET_R + 0.62), ic)
		if since < 0.34 and _rocket_at != Vector3.INF:
			var e2: = 1.0 - pow(1.0 - clampf(since / 0.34, 0.0, 1.0), 3.0)
			ink.ring(Vector3(_rocket_at.x, _rocket_at.y + 0.09, _rocket_at.z), Color(ic, ic.a * (1.0 - e2)), 
				lerpf(2.6, ROCKET_R, e2))
		if m != null:
			var from: Vector3 = m.body.global_position + Vector3.UP * 0.09
			ink.ring(from, Color(ic, ic.a * 0.8), 0.5)
			ink.leg(from, g, Color(ic, ic.a * 0.85), 0.5)
		return
	var col: Color = cl.ORDER_RED
	var c: = Vector3(at.x, at.y - 0.09, at.z)
	_ring_on(im, c, 1.1, Color(col, 0.8 * k))
	_ring_on(im, c, 1.085, Color(col, 0.3 * k))
	_ring_on(im, c, 0.22, Color(col, k))
	if since < 0.34 and _rocket_at != Vector3.INF:
		var e: = 1.0 - pow(1.0 - clampf(since / 0.34, 0.0, 1.0), 3.0)
		_ring_on(im, Vector3(_rocket_at.x, _rocket_at.y - 0.09, _rocket_at.z), lerpf(2.4, 1.1, e), Color(col, 1.0 - e))
	if m == null:
		return
	cl._line_begin(im)
	im.surface_set_color(Color(col, 0.1))
	im.surface_add_vertex(m.body.global_position + Vector3.UP * 1.45)
	im.surface_set_color(Color(col, 0.75))
	im.surface_add_vertex(at)



func _draw_routes(im: ImmediateMesh, men: Array) -> void :
	var lens = cl.lens
	cl._line_begin(im)
	var plan: Array = cl._ghost_plan
	for m in men:
		var pts: = PackedVector3Array()
		var path: PackedVector3Array = m.body.path
		if not path.is_empty() and m._obeying():
			pts.append(m.body.global_position)
			pts.append_array(path)
		else:
			for e in plan:
				if e[0] == m:
					var a: Vector3 = m.body.global_position
					var b: Vector3 = e[2]
					var n: = mini(int(a.distance_to(b) / 2.0) + 1, 40)
					for i in n + 1:
						pts.append(a.lerp(b, float(i) / float(n)))
					break
		var cap: = mini(pts.size() - 1, 60)
		for i in cap:
			var col: = _warmth(lens.exposed(pts[i + 1]))

			for n: float in [0.16, 0.2, 0.24]:
				im.surface_set_color(col)
				im.surface_add_vertex(pts[i] + Vector3.UP * n)
				im.surface_set_color(col)
				im.surface_add_vertex(pts[i + 1] + Vector3.UP * n)


static func _warmth(v: float) -> Color:
	var cool: = Color(0.45, 0.78, 0.95, 0.95)
	var warm: = Color(1.0, 0.7, 0.28, 0.95)
	var hot: = Color(1.0, 0.3, 0.18, 0.98)
	return cool.lerp(warm, smoothstep(0.03, 0.34, v)).lerp(hot, smoothstep(0.42, 0.95, v))



func _draw_throw(im: ImmediateMesh, men: Array, k: int, at: Vector3) -> void :
	var m = CommandRows.thrower(cl, k, at) if CommandLayout.on else DIRECT.thrower(men, k, at)
	var col: Color = SMOKE_COL if k == DIRECT.Kind.SMOKE else cl.ORDER_RED
	var faint: Color = SMOKE_FAINT if k == DIRECT.Kind.SMOKE else cl.ORDER_RED_FAINT

	if k == DIRECT.Kind.SMOKE:
		var rr: = SmokeCloud.RADIUS * SmokeCloud.BLOCK_FRACTION * SmokeCloud.canister_k()

		rr = SmokeCloud.ROOM_SMOKE.ring(cl.game, at, rr)
		_ring_on(im, at, rr, Color(col, 0.55))
		_ring_on(im, at, rr * 0.985, Color(col, 0.22))
	else:
		_ring_on(im, at, Grenade.LETHAL, Color(col, 0.8))
		_ring_on(im, at, Grenade.LETHAL * 0.985, Color(col, 0.3))
		_ring_on(im, at, Grenade.BLAST, Color(col, 0.26))
	_ring_on(im, at, 0.32, col)
	if m == null:
		return
	var p: Vector3 = m.body.global_position
	var stand: Vector3 = DIRECT.throw_stand(p, at, k == DIRECT.Kind.SMOKE)
	if Vector2(stand.x - p.x, stand.z - p.z).length() > 0.6:

		cl._line_begin(im)
		im.surface_set_color(Color(cl.MAN_ORDER_COL, 0.2))
		im.surface_add_vertex(p + Vector3.UP * 0.07)
		im.surface_set_color(cl.MAN_ORDER_COL)
		im.surface_add_vertex(Vector3(stand.x, stand.y + 0.09, stand.z))
		cl._ring(im, Vector3(stand.x, stand.y + 0.09, stand.z), 0.42, cl.MAN_COL)
	var hand: Vector3 = stand + Vector3.UP * Soldier.THROW_RELEASE_H
	var v: Vector3 = Grenade.make_arc(hand, at, SmokeGrenade.cap() if k == DIRECT.Kind.SMOKE else Grenade.THROW_CAP)
	var disc: float = v.y * v.y + 2.0 * Grenade.GRAVITY * maxf(hand.y - at.y, 0.0)
	var t_land: float = (v.y + sqrt(maxf(disc, 0.0))) / Grenade.GRAVITY
	cl._line_begin(im)
	var prev: = hand


	var lift: = Vector3.UP * 0.035
	for i in range(1, ARC_STEPS + 1):
		var t: = t_land * float(i) / float(ARC_STEPS)
		var q: Vector3 = hand + v * t - Vector3.UP * (0.5 * Grenade.GRAVITY * t * t)
		if i % 3 != 0:
			var a: float = lerpf(minf(faint.a + 0.2, col.a), col.a, float(i) / float(ARC_STEPS))
			for n in 2:
				im.surface_set_color(Color(col, a))
				im.surface_add_vertex(prev + lift * float(n))
				im.surface_set_color(Color(col, a))
				im.surface_add_vertex(q + lift * float(n))
		prev = q
