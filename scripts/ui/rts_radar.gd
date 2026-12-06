class_name RtsRadar
extends Control








signal expand_requested
signal close_requested

const SCAN_INTERVAL: = 0.125
const STATIC_INTERVAL: = 1.0
const VEHICLE_SIGHT: = 58.0

const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")

const UNIT_MARKS: = preload("res://scripts/ui/unit_marks.gd")

const MAP_PHOTO: = preload("res://scripts/ui/map_photo.gd")

const PHOTO_ROADS: = 0.35
const TERRITORY_COMPACT: = 24
const TERRITORY_EXPANDED: = 38
const TERRITORY_NEUTRAL: = 0.055
const TERRITORY_CONTEST: = 0.13
const ZOOM_MIN: = 1.0
const ZOOM_MAX: = 5.0
const DRAG_START: = 5.0




var COL_MAP: = Color(0.07, 0.082, 0.074, 1.0)
var COL_MAP_INNER: = Color(0.24, 0.27, 0.23, 0.55)
var COL_EDGE: = Color(0.6, 0.63, 0.55, 0.88)
var COL_EDGE_DIM: = Color(0.3, 0.33, 0.28, 0.78)
var COL_GRID: = Color(0.6, 0.68, 0.55, 0.075)
var COL_GRID_MAJOR: = Color(0.6, 0.68, 0.55, 0.15)
var COL_ROAD: = Color(0.58, 0.55, 0.47, 0.34)
var COL_ROAD_MAJOR: = Color(0.7, 0.65, 0.55, 0.53)
var COL_BUILDING: = Color(0.15, 0.16, 0.14, 0.96)
var COL_BUILDING_EDGE: = Color(0.55, 0.58, 0.5, 0.28)
var COL_OBJECTIVE: = Color(0.96, 0.78, 0.28, 0.9)
var COL_FRIEND: = Color(0.35, 0.8, 0.71, 0.99)
var COL_LIVE: = Color(0.46, 1.0, 0.34, 0.94)
var COL_CUT: = Color(0.57, 0.62, 0.64, 0.62)
var COL_ENEMY: = Color(1.0, 0.31, 0.25, 0.98)
var COL_AMBER: = Color(1.0, 0.72, 0.22, 0.95)
var COL_TEXT: = Color(0.81, 0.8, 0.74, 0.97)
var COL_TEXT_DIM: = Color(0.57, 0.54, 0.5, 0.9)
var COL_CAMERA: = Color(0.81, 0.85, 0.71, 0.92)


var COL_PULSE: = Color(0.72, 1.0, 0.84, 0.95)
var COL_NOISE: = Color(0.62, 0.7, 0.62, 1.0)
var COL_VEIL: = Color(0.0, 0.0, 0.0, 0.46)
var COL_BONUS: = Color(0.55, 0.92, 0.5)

var _look: ConsoleLook = null
var _look_version: = -1

var game: Node = null
var team: = 0
var expanded: = false

var _font: Font = null
var _anim: = 0.0
var _scan_t: = SCAN_INTERVAL
var _static_t: = STATIC_INTERVAL
var _half: = 130.0
var _local_world_stamp: = ""




var _intel: = {"fobs": {}}

var _static_roads: Array = []
var _static_buildings: Array[Rect2] = []
var _objectives: Array[Vector2] = []



var _static_holders: Array = []
var _own_fobs: Array = []
var _enemy_fobs: Array = []
var _routes: Array = []
var _gates: Array = []
var _facilities: Array = []
var _friends: Array = []
var _friend_vehicles: Array = []



var _friend_squads: Array = []
var _name_mark: Node2D = null
var _contacts: Array = []
var _territory: Array = []
var _fronts: Array = []



var _territory_key: Array = []
var _territory_version: = 0
var _static_version: = 0

var _units_version: = 0

var _view_center: = Vector2.ZERO
var _view_zoom: = 1.0
var _dragging: = false
var _drag_moved: = false
var _drag_start: = Vector2.ZERO
var _drag_last: = Vector2.ZERO







var follow_view: = false
var steer: = false




var scan_interval: = SCAN_INTERVAL


var _ax_r: = Vector2(1.0, 0.0)
var _ax_u: = Vector2(0.0, -1.0)

var _phys_seen: = -1
var _deferred: = 0

var _static_key: Array = []
















static var gate_on: = not UserArgs.args.has("--noradargate")







static var reported: = {"world": "", "fobs": {}, "men": []}



const REPORT_MEN_LIFE: = 45.0




static func report_fob(f, team: int) -> void :
	if f == null or not is_instance_valid(f):
		return
	(reported["fobs"] as Dictionary)[f.get_instance_id()] = {
		"when": float(Time.get_ticks_msec()) * 0.001, "team": team}





static func report_men(at: Vector3, n: int, team: int) -> void :
	var list: Array = reported["men"]
	list.append({"at": Vector2(at.x, at.z), "n": n, "team": team, 
		"when": float(Time.get_ticks_msec()) * 0.001})
	while list.size() > 12:
		list.pop_front()

const FEED_UP_TIME: = 2.2
var _feed: = true


var _feed_since: = -100.0


var _research_building: = false

var close_hot: = false


func setup(g: Node, for_team: = 0, expanded_view: = false) -> void :
	game = g
	team = for_team
	expanded = expanded_view
	focus_mode = Control.FOCUS_ALL if expanded else Control.FOCUS_NONE
	_view_center = Vector2.ZERO
	_view_zoom = 1.0
	_scan_t = SCAN_INTERVAL
	_static_t = STATIC_INTERVAL
	if is_inside_tree():
		_scan(true)
		if expanded:
			grab_focus.call_deferred()
	queue_redraw()





func copy_intel_from(other: RtsRadar) -> void :
	if other == null or not is_instance_valid(other):
		return
	_intel = other._intel
	_scan_t = SCAN_INTERVAL
	queue_redraw()


func _ready() -> void :
	mouse_filter = Control.MOUSE_FILTER_STOP




	focus_mode = Control.FOCUS_ALL if expanded else Control.FOCUS_NONE



	clip_contents = true
	mouse_default_cursor_shape = Control.CURSOR_CROSS
	_apply_look()

	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	set_process(true)
	if game != null:
		_scan(true)
	if expanded:
		grab_focus.call_deferred()


func _notification(what: int) -> void :
	if what == NOTIFICATION_RESIZED:
		queue_redraw()
	elif what == NOTIFICATION_VISIBILITY_CHANGED:
		if not is_visible_in_tree():
			_dragging = false
			_drag_moved = false
			if has_focus():
				release_focus()
		elif expanded:
			grab_focus.call_deferred()


func _process(delta: float) -> void :




	if not is_visible_in_tree():

		if scan_hidden:
			_scan_t += delta
			if _scan_t >= scan_interval:
				_scan_t = fmod(_scan_t, scan_interval)
				_scan_memory()
		return
	_anim += delta
	_scan_t += delta
	_static_t += delta
	_update_axes()
	if _look_version != ConsoleLook.version:
		_apply_look()




	var phys: = Engine.get_physics_frames()
	var ticked: = phys != _phys_seen
	_phys_seen = phys
	if _scan_t >= scan_interval:
		if ticked and _deferred < 3:
			_deferred += 1
		else:
			_deferred = 0
			_scan_t = fmod(_scan_t, scan_interval)
			_scan(false)
	_ensure_layers()
	_ensure_shroud_layer()
	_layout_glass()
	_refresh_layers()


	_shroud_layer.queue_redraw()
	_refresh_over()
	_name_hover()




func _name_hover() -> void :
	var show: = false
	if UNIT_MARKS.on and UNIT_MARKS.sheet != null and game != null\
	and not (_friend_squads.is_empty() and _friend_vehicles.is_empty()):
		var cmd = game.get("command")
		var marks = cmd.get("_unit_marks") if cmd != null and is_instance_valid(cmd) else null
		var mouse: = get_local_mouse_position()

		var staged = cmd.get("stage_pointer") if cmd != null and is_instance_valid(cmd) else null
		if staged is Vector2 and staged != Vector2.INF:
			mouse = get_global_transform_with_canvas().affine_inverse() * (staged as Vector2)
		if marks != null and is_instance_valid(marks) and _map_rect().has_point(mouse):
			var best = null
			var best_d: = 12.0 if expanded else 9.0
			var best_at: = Vector2.ZERO
			for list in [_friend_squads, _friend_vehicles]:
				for q: Dictionary in list:
					if not q.has("ref"):
						continue
					var at: = _world_to_map(q.pos)
					var d: = at.distance_to(mouse)
					if d < best_d:
						best_d = d
						best = q.ref
						best_at = at
			if best != null and is_instance_valid(best):
				var e: Dictionary = marks.entry_of(best)
				if not e.is_empty():
					if _name_mark == null:
						_name_mark = UNIT_MARKS.Mark.new()
						_name_mark.set("host", marks)
						_name_mark.material = UNIT_MARKS.blend()
						_name_mark.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
						_name_mark.z_index = 20


						if UNIT_MARKS.interp_off:
							_name_mark.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
						add_child(_name_mark)
					var sg: Array = UNIT_MARKS.signature(e)
					if sg != _name_mark.get("sig"):
						_name_mark.set("sig", sg)
						_name_mark.set("e", e)
						_name_mark.queue_redraw()

					var half: float = UNIT_MARKS.PLATE.x * 0.5 + 6.0
					var p: = best_at + Vector2(0.0, -8.0)
					p.x = clampf(p.x, half, size.x - half)
					p.y = maxf(p.y, UNIT_MARKS.PLATE.y + 8.0)
					_name_mark.position = p.round()
					show = true
	if _name_mark != null:
		_name_mark.visible = show







var scan_hidden: = false


func _scan_memory() -> void :
	if game == null or not is_instance_valid(game) or game.arena == null\
	or game.supply == null:
		return
	_stamp_world()
	if not feed_live():
		return
	_scan_enemy_fobs(_collect_viewers())






func _stamp_world() -> String:
	var supply_id: int = game.supply.get_instance_id()\
	if game.supply != null and is_instance_valid(game.supply) else 0
	var world_stamp: String = "%d:%d" % [game.arena.get_instance_id(), supply_id]
	if String(_intel.get("world", "")) != world_stamp:
		if not _intel.has("fobs"):
			_intel["fobs"] = {}
		(_intel["fobs"] as Dictionary).clear()
		_intel["world"] = world_stamp
	if String(reported["world"]) != world_stamp:
		(reported["fobs"] as Dictionary).clear()
		(reported["men"] as Array).clear()
		reported["world"] = world_stamp
	return world_stamp


func _scan(force_static: bool) -> void :
	if game == null or not is_instance_valid(game) or game.arena == null:
		return
	var world_stamp: = _stamp_world()
	if _local_world_stamp != world_stamp:
		_local_world_stamp = world_stamp
		_view_center = Vector2.ZERO
		_view_zoom = 1.0
		force_static = true
	_half = maxf(float(game.arena.half), 1.0)
	if force_static or _static_t >= STATIC_INTERVAL:
		_static_t = 0.0
		_refresh_static()


	var feed: = feed_live()
	if feed != _feed:
		_feed = feed
		if feed:
			_feed_since = _anim
	if not _feed:
		_scan_dark()
		_units_version += 1
		return




	var viewers: Array = []
	if game.supply != null or _hostile_hulls():
		viewers = _collect_viewers()
	_scan_enemy_fobs(viewers)


	_build_network_cache(viewers, true)
	_collect_units_and_contacts(viewers)
	_build_territory()
	_units_version += 1


func _hostile_hulls() -> bool:
	for v in game.vehicles:
		if is_instance_valid(v) and not v.dead and v.team != team:
			return true
	return false


func _fog_enabled() -> bool:
	return game != null and game.cfg != null and bool(game.cfg.rts_fog) and not _watching()







static var old_watch_glass: = UserArgs.args.has("--oldwatchglass")


func _watching() -> bool:
	return not old_watch_glass and game != null and game.cfg != null and bool(game.cfg.spectator)



func _black_on() -> bool:
	if game == null:
		return false
	var sh = game.get("shroud")
	return sh != null and is_instance_valid(sh) and bool(sh.black) and int(sh.team) == team


static var _black_shader: Shader = null
var _black_mat: ShaderMaterial = null
var _plain_mat: Material = null







const BLACK_FOG_L: = 0.55
const BLACK_L: = 0.0


func _black_material(sh) -> void :
	if _shroud_layer == null:
		return
	if not bool(sh.black):
		if _black_mat != null and _shroud_layer.material == _black_mat and _plain_mat != null:
			_shroud_layer.material = _plain_mat
		return
	if _black_mat == null:
		if _black_shader == null:
			_black_shader = Shader.new()
			_black_shader.code = "\nshader_type canvas_item;\nrender_mode blend_mul;\nuniform sampler2D sight_tex : filter_linear, repeat_disable;\nuniform float sight_k = 1.0;\nuniform vec2 sight_o = vec2(0.0);\nuniform float black_l = 0.0;\nuniform float fog_l = 0.55;\nvoid fragment() {\n\tfloat f = texture(TEXTURE, UV).r;\n\tfloat s = texture(sight_tex, UV * sight_k + sight_o).r;\n\tfloat found = smoothstep(0.08, 0.92, max(f, s));\n\tfloat ins = smoothstep(0.1, 0.9, s);\n\tCOLOR = vec4(vec3(mix(mix(black_l, fog_l, found), 1.0, ins)), 1.0);\n}\n"















		_black_mat = ShaderMaterial.new()
		_black_mat.shader = _black_shader
		_black_mat.set_shader_parameter("black_l", BLACK_L)
		_black_mat.set_shader_parameter("fog_l", BLACK_FOG_L)
	if _shroud_layer.material != _black_mat:
		_plain_mat = _shroud_layer.material
		_shroud_layer.material = _black_mat
	var w: Rect2 = sh.world_rect()
	var sr: Rect2 = sh.sight_rect()
	_black_mat.set_shader_parameter("sight_tex", sh.sight_texture())
	_black_mat.set_shader_parameter("sight_k", w.size.x / maxf(sr.size.x, 0.001))
	_black_mat.set_shader_parameter("sight_o", (w.position - sr.position) / maxf(sr.size.x, 0.001))





func _collect_viewers() -> Array:
	var out: Array = []
	if game == null:
		return out
	for s in game.soldiers:

		if not is_instance_valid(s) or s.team != team or s.dead or s.downed or s.surrendered:
			continue
		if s.has_method("stowed") and bool(s.call("stowed")):
			continue

		if s.get("below") == true:
			continue
		var sight: = 46.0
		if s.cls != null:
			sight = float(s.cls.sight_range)

		sight *= ROOF_REACH.reach_k(s)
		out.append({"node": s, "pos": s.global_position, "range": sight, 
			"eye": s.eye_position()})
	for v in game.vehicles:
		if not is_instance_valid(v) or v.team != team or v.dead:
			continue
		var sight: = VEHICLE_SIGHT
		if v.has_method("weapon_range"):
			sight = maxf(sight, minf(float(v.call("weapon_range")), 78.0))

		sight *= FogEyes.SKIRMISH_BALANCE.sight_k(v)
		out.append({"node": v, "pos": v.global_position, "range": sight, 
			"eye": v.global_position + Vector3.UP * 2.25})
	return out


func _position_observed(at: Vector2, viewers: Array) -> bool:
	if not _fog_enabled():
		return true
	for eye: Dictionary in viewers:
		var p: Vector3 = eye.pos
		var dx: = p.x - at.x
		var dz: = p.z - at.y
		var r: = float(eye.range)
		if dx * dx + dz * dz <= r * r:
			return true
	return false


func _scan_enemy_fobs(viewers: Array) -> void :
	if not _intel.has("fobs"):
		_intel["fobs"] = {}
	var known: Dictionary = _intel["fobs"]
	if game.supply == null:
		return
	var net = game.supply
	var now: = _now()
	var observed: = {}
	var current: = {}



	for f in net.fobs:
		if not is_instance_valid(f) or f.team == team:
			continue
		var id: int = f.get_instance_id()
		current[id] = true
		var at: = Vector2(f.global_position.x, f.global_position.z)
		if not _position_observed(at, viewers):
			continue
		observed[id] = true
		var old: Dictionary = known.get(id, {})
		var first: = float(old.get("first_seen", now))
		old["id"] = id
		old["team"] = int(f.team)
		old["name"] = String(f.name)
		old["pos"] = at
		old["built"] = bool(f.built)
		old["hp"] = float(f.hp)
		old["ammo"] = float(f.ammo_fraction())
		old["live"] = bool(net.is_live(f))
		old["first_seen"] = first
		old["last_seen"] = now
		old["reported"] = false
		known[id] = old



	var told: Dictionary = reported["fobs"]
	for f in net.fobs:
		if not is_instance_valid(f) or f.team == team:
			continue
		var id: int = f.get_instance_id()
		if observed.has(id) or not told.has(id) or int(told[id]["team"]) != team:
			continue
		var when : = float(told[id]["when"])
		var old: Dictionary = known.get(id, {})
		if old.is_empty():
			old["first_seen"] = when 
		old["id"] = id
		old["team"] = int(f.team)
		old["name"] = String(f.name)
		old["pos"] = Vector2(f.global_position.x, f.global_position.z)
		old["built"] = bool(f.built)
		old["hp"] = float(f.hp)
		old["ammo"] = float(f.ammo_fraction())
		old["live"] = bool(net.is_live(f))
		old["last_seen"] = maxf(float(old.get("last_seen", when )), when )
		old["reported"] = true
		known[id] = old



	for f in net.fobs:
		if not is_instance_valid(f) or not observed.has(f.get_instance_id()):
			continue
		var id: int = f.get_instance_id()
		var link: Dictionary = net.links.get(id, {})
		var to = link.get("to", null)
		var to_id: = 0
		var target: Vector3 = net.gates[f.team] if f.team < net.gates.size()\
		else f.global_position
		var endpoint_known: = true
		if to != null:
			if not is_instance_valid(to):
				endpoint_known = false
			else:
				to_id = to.get_instance_id()
				target = to.global_position
				endpoint_known = known.has(to_id)
		if endpoint_known:
			var d: Dictionary = known[id]
			d["to_id"] = to_id
			d["route"] = _link_points(Vector2(f.global_position.x, 
				f.global_position.z), Vector2(target.x, target.z), 
				link.get("roads", []))
			d["route_live"] = bool(net.is_live(f))



	for id in known.keys():
		if current.has(id):
			continue
		var d: Dictionary = known[id]
		if _position_observed(d.get("pos", Vector2.ZERO), viewers):
			known.erase(id)


func _refresh_static() -> void :





	var key: = _static_signature()
	if key == _static_key:
		return
	_static_key = key
	var roads: Array = []
	var buildings: Array[Rect2] = []
	var objectives: Array[Vector2] = []
	_collect_static(roads, buildings, objectives)
	var holders: = _town_holders()



	if roads != _static_roads or buildings != _static_buildings\
	or objectives != _objectives or holders != _static_holders:
		_static_roads = roads
		_static_buildings = buildings
		_objectives = objectives
		_static_holders = holders
		_static_version += 1




func _static_signature() -> Array:
	if game == null or not is_instance_valid(game) or game.arena == null:
		return []
	var arena = game.arena
	var roads: = 0
	if arena.plan != null:
		roads = arena.plan.roads.size()
		if game.supply != null:
			roads = clampi(int(game.supply._base_roads), 0, roads)
	var standing: = 0
	for b in arena.buildings:
		if b != null:
			standing += 1
	return [arena.get_instance_id(), roads, standing, arena.flags.size(), 
		_town_holders()]




func _town_holders() -> Array:
	var out: Array = []
	if game == null or not is_instance_valid(game) or game.supply == null\
	or not is_instance_valid(game.supply):
		return out
	for t in game.supply.towns:
		out.append(int(t.holder))


	if game.supply.points != null:
		for pt in game.supply.points.points:
			out.append(100 + int(pt.holder))
	return out




func _town_holder(p: Vector2) -> int:
	if game == null or not is_instance_valid(game) or game.supply == null\
	or not is_instance_valid(game.supply):
		return -1
	var t = game.supply.town_on(p)
	return int(t.holder) if t != null else -1



func _is_town(p: Vector2) -> bool:
	if game == null or not is_instance_valid(game) or game.get("supply") == null\
	or not is_instance_valid(game.supply):
		return false
	return game.supply.town_on(p) != null


func _collect_static(roads: Array, buildings: Array[Rect2], 
		objectives: Array[Vector2]) -> void :
	if game == null or game.arena == null:
		return
	var arena = game.arena
	var road_limit: = 0
	if arena.plan != null:
		road_limit = arena.plan.roads.size()



		if game.supply != null:
			road_limit = clampi(int(game.supply._base_roads), 0, road_limit)
		for i in road_limit:
			var road = arena.plan.roads[i]

			if not road.mapped:
				continue
			roads.append({
				"a": Vector2(road.a.x, road.a.y), 
				"b": Vector2(road.b.x, road.b.y), 
				"width": float(road.width), 
				"highway": bool(road.highway), 
			})
	for b in arena.buildings:
		if b != null:
			buildings.append(b.rect)
	for p: Vector3 in arena.flags:
		objectives.append(Vector2(p.x, p.z))


func _build_network_cache(given_viewers: Array = [], given: = false) -> void :
	_own_fobs.clear()
	_enemy_fobs.clear()
	_routes.clear()
	_gates.clear()
	_facilities.clear()
	if game == null or game.supply == null:
		return
	var net = game.supply
	var known: Dictionary = _intel.get("fobs", {})

	for f in net.fobs:
		if not is_instance_valid(f) or f.team != team:
			continue
		var item: = {
			"id": f.get_instance_id(), "team": int(f.team), "name": String(f.name), 
			"pos": Vector2(f.global_position.x, f.global_position.z), 
			"built": bool(f.built), "hp": float(f.hp), 
			"ammo": float(f.ammo_fraction()), "live": bool(net.is_live(f)), 
		}
		_own_fobs.append(item)
		if not f.built:
			continue
		var link: Dictionary = net.links.get(f.get_instance_id(), {})
		var to = link.get("to", null)
		var target: Vector3 = net.gates[f.team] if f.team < net.gates.size()\
		else f.global_position
		if to != null and is_instance_valid(to):
			target = to.global_position
		_routes.append({
			"points": _link_points(item.pos, Vector2(target.x, target.z), 
				link.get("roads", [])), 
			"team": int(f.team), "enemy": false, "live": bool(net.is_live(f)), 
		})

	for id in known:
		var d: Dictionary = known[id]
		_enemy_fobs.append(d)
		if not bool(d.get("built", false)) or not d.has("route"):
			continue
		var to_id: = int(d.get("to_id", -1))
		if to_id > 0 and not known.has(to_id):
			continue
		var points: PackedVector2Array = d.route
		if points.size() >= 2:
			_routes.append({"points": points, "team": int(d.team), 
				"enemy": true, "live": bool(d.get("route_live", false))})




	for t in net.gates.size():
		var gate: Vector3 = net.gates[t]
		if gate == Vector3.INF:
			continue
		if t == team or _known_team(t):
			_gates.append({"team": t, "pos": Vector2(gate.x, gate.z), 
				"enemy": t != team})



	var viewers: Array = given_viewers if given and not RadarBatch.old else _collect_viewers()
	for fac in net.facilities:
		if not is_instance_valid(fac):
			continue
		var at: = Vector2(fac.global_position.x, fac.global_position.z)
		if fac.team != team and not _position_observed(at, viewers):
			continue
		_facilities.append({"team": int(fac.team), "pos": at, 
			"kind": int(fac.kind), "built": bool(fac.built), 
			"enemy": fac.team != team})


func _known_team(which: int) -> bool:
	var known: Dictionary = _intel.get("fobs", {})
	for id in known:
		if int((known[id] as Dictionary).get("team", -1)) == which:
			return true
	return false


func _link_points(from: Vector2, to: Vector2, roads: Array) -> PackedVector2Array:
	var out: = PackedVector2Array()
	for i in roads.size():
		var r = roads[i]
		var a: = Vector2(r.a.x, r.a.y)
		var b: = Vector2(r.b.x, r.b.y)
		if out.is_empty():
			out.append(a)
		elif i == 0 and out[out.size() - 1].distance_to(a) > 1.0:
			out.append(a)
		out.append(b)
	if out.size() < 2:
		out = PackedVector2Array([from, to])
	return out








static var command_side_on: bool = not UserArgs.args.has("--oldradarcommand")

var commanded_marks: = 0


func _commanded() -> int:
	if not command_side_on or game == null:
		return -1
	var sb = game.get("sandbox")
	if sb == null or not is_instance_valid(sb) or sb.get("orders") == null:
		return -1
	var so = sb.orders
	if so == null or not is_instance_valid(so) or not so.can_switch():
		return -1
	var t: int = so.side()
	return t if t != team else -1


func _collect_units_and_contacts(viewers: Array) -> void :
	_friends.clear()
	_friend_vehicles.clear()
	_friend_squads.clear()
	_contacts.clear()
	if game == null:
		return
	var seen: = {}


	var black_on: = _black_on()

	var watching: = _watching()

	var also: = _commanded()
	for s in game.soldiers:
		if not is_instance_valid(s):
			continue
		if (watching and s.team != team) or (also >= 0 and s.team == also):
			if not s.dead and not s.surrendered and not (s.has_method("stowed") and bool(s.call("stowed"))):
				seen[s.get_instance_id()] = {"pos": Vector2(s.global_position.x, 
					s.global_position.z), "team": int(s.team), "type": "soldier"}
			continue
		if black_on and s.team != team:

			if not s.dead and not s.fog_hidden and s.visible and BlackFog.sight_at(s.global_position) >= BlackFog.KEEP_AT:
				seen[s.get_instance_id()] = {"pos": Vector2(s.global_position.x, 
					s.global_position.z), "team": int(s.team), "type": "soldier"}
			continue
		if s.team == team:


			if not s.dead and not s.surrendered and not (s.has_method("stowed") and bool(s.call("stowed"))):
				_friends.append({"pos": Vector2(s.global_position.x, 
					s.global_position.z), "down": bool(s.downed), "name": String(s.name)})
			if s.dead or s.downed or s.surrendered or s.brain == null or not is_instance_valid(s.brain):
				continue
			if black_on:
				continue
			for id in s.brain.contacts:


				if seen.has(id) and not RadarBatch.old:
					continue
				var c = s.brain.contacts[id]
				if not c.visible or c.enemy == null or not is_instance_valid(c.enemy):
					continue
				if c.enemy.dead or c.enemy.team == team:
					continue
				seen[id] = {"pos": Vector2(c.enemy.global_position.x, 
					c.enemy.global_position.z), "team": int(c.enemy.team), 
					"type": "soldier"}
	for v in game.vehicles:
		if not is_instance_valid(v) or v.dead:
			continue
		if v.team == team:
			var forward: Vector3 = - v.global_transform.basis.z
			_friend_vehicles.append({"pos": Vector2(v.global_position.x, 
				v.global_position.z), "heading": Vector2(forward.x, forward.z), 
				"kind": int(v.kind), "ref": v})
		elif watching or (also >= 0 and v.team == also)\
		or ((v.visible and BlackFog.sight_at(v.global_position) >= BlackFog.KEEP_AT) if black_on
				else _visible_vehicle(v, viewers)):
			var forward: Vector3 = - v.global_transform.basis.z
			seen[v.get_instance_id()] = {"pos": Vector2(v.global_position.x, 
				v.global_position.z), "heading": Vector2(forward.x, forward.z), 
				"team": int(v.team), "type": "vehicle", "kind": int(v.kind)}

	if UNIT_MARKS.on:
		var cmd = game.get("command")
		var held: Array = cmd.held_squads() if cmd != null and is_instance_valid(cmd)\
		and cmd.has_method("held_squads") else []
		for sq in game.squads:
			if not is_instance_valid(sq) or sq.team != team:
				continue
			var sum: = Vector2.ZERO
			var n: = 0
			for m in sq.members:
				if not is_instance_valid(m):
					continue
				var b = m.body
				if b == null or not is_instance_valid(b) or b.dead or b.surrendered or b.carrier != null:
					continue
				sum += Vector2(b.global_position.x, b.global_position.z)
				n += 1
			if n > 0:
				_friend_squads.append({"pos": sum / float(n), "held": held.has(sq), "ref": sq})



	if stage_contacts > 0:
		for s in game.soldiers:
			if seen.size() >= stage_contacts:
				break
			if is_instance_valid(s) and not s.dead and s.team != team\
			and not seen.has(s.get_instance_id()):
				seen[s.get_instance_id()] = {"pos": Vector2(s.global_position.x, 
					s.global_position.z), "team": int(s.team), "type": "soldier"}
	commanded_marks = 0
	for id in seen:
		_contacts.append(seen[id])
		if also >= 0 and int(seen[id].team) == also:
			commanded_marks += 1





func _visible_vehicle(target, viewers: Array) -> bool:
	for viewer: Dictionary in viewers:
		var p: Vector3 = viewer.pos
		if p.distance_squared_to(target.global_position)\
		> float(viewer.range) * float(viewer.range):
			continue
		var from: Vector3 = viewer.eye
		var to: Vector3 = target.global_position + Vector3.UP * 1.7
		if game.has_method("smoke_blocks") and bool(game.call("smoke_blocks", from, to)):
			continue
		if _clear_to_target(from, to, viewer.node, target):
			return true
	return false


func _clear_to_target(from: Vector3, to: Vector3, viewer, target) -> bool:
	if game == null or game.get_viewport() == null\
	or game.get_viewport().world_3d == null:
		return false
	var q: = PhysicsRayQueryParameters3D.create(from, to, 1)
	if viewer is CollisionObject3D:
		q.exclude = [viewer.get_rid()]
	var hit: = game.get_viewport().world_3d.direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return true
	var collider = hit.get("collider")
	return collider == target or (collider is Node and target is Node\
	and target.is_ancestor_of(collider))









func _build_territory() -> void :




	var cg: = _campaign_ground()
	var anchors: Array = []
	if cg.is_empty() and game != null and game.supply != null:
		for g: Dictionary in _gates:
			anchors.append({"team": int(g.team), "pos": g.pos, "weight": 0.68})
		for f: Dictionary in _own_fobs:
			if bool(f.built):
				anchors.append({"team": int(f.team), "pos": f.pos, 
					"weight": 1.0 if bool(f.live) else 0.43})
		for f: Dictionary in _enemy_fobs:
			if bool(f.get("built", false)):
				anchors.append({"team": int(f.team), "pos": f.pos, 
					"weight": 0.92 if bool(f.get("live", false)) else 0.42})
	var n: = TERRITORY_EXPANDED if expanded else TERRITORY_COMPACT
	var key: = [anchors if cg.is_empty() else cg, n, _half]
	if key == _territory_key:
		return
	_territory_key = key
	_territory_version += 1
	_territory.clear()
	_fronts.clear()
	if anchors.is_empty() and cg.is_empty():
		return

	var step: = _half * 2.0 / float(n)
	var radius: = maxf(_half * 0.42, 28.0)
	var labels: = PackedInt32Array()
	labels.resize(n * n)
	for z in n:
		for x in n:
			var p: = Vector2( - _half + (float(x) + 0.5) * step, 
				- _half + (float(z) + 0.5) * step)
			if not cg.is_empty():
				var v: = _ground_at(cg, p)
				var t: float = cg[3]
				var held: = 0 if v > t else (1 if v < - t else -1)
				labels[z * n + x] = held
				if held >= 0:
					_territory.append({"pos": p, "size": step, "team": held, "contested": absf(v) < 0.5})
				continue



			var by_team: = {}
			for a: Dictionary in anchors:
				var score: = float(a.weight) * exp( - p.distance_to(a.pos) / radius)
				var anchor_team: = int(a.team)
				by_team[anchor_team] = maxf(float(by_team.get(anchor_team, - INF)), score)
			var best_team: = -1
			var best: = - INF
			var second: = - INF
			for anchor_team in by_team:
				var score: float = by_team[anchor_team]
				if score > best:
					second = best
					best = score
					best_team = int(anchor_team)
				elif score > second:
					second = score
			var owner: = best_team if best >= TERRITORY_NEUTRAL else -1
			labels[z * n + x] = owner
			if owner >= 0:
				_territory.append({"pos": p, "size": step, "team": owner, 
					"contested": second > 0.0 and (best - second) / best\
					< TERRITORY_CONTEST})



	for z in n:
		for x in n:
			var here: = labels[z * n + x]
			if x + 1 < n:
				var across: = labels[z * n + x + 1]
				if here != across:
					var wx: = - _half + float(x + 1) * step
					var za: = - _half + float(z) * step
					_fronts.append({"a": Vector2(wx, za), 
						"b": Vector2(wx, za + step), 
						"hot": here >= 0 and across >= 0})
			if z + 1 < n:
				var below: = labels[(z + 1) * n + x]
				if here != below:
					var wz: = - _half + float(z + 1) * step
					var xa: = - _half + float(x) * step
					_fronts.append({"a": Vector2(xa, wz), 
						"b": Vector2(xa + step, wz), 
						"hot": here >= 0 and below >= 0})



static var campaign_ground_on: bool = not UserArgs.args.has("--oldradarground")







func _campaign_ground() -> Array:
	if not campaign_ground_on:
		return []
	var c = game.get("campaign") if game != null else null
	if c == null or not is_instance_valid(c) or c.live < 0 or c.front == null:
		return []
	var sn: Dictionary = c.snap
	if sn.is_empty() or not sn.has("own") or int(sn.get("cols", 0)) <= 0:
		return []
	var own: PackedFloat32Array = sn.own
	var cols: = int(sn.cols)
	var rows: = int(sn.get("rows", own.size() / cols))
	if own.size() < cols * rows:
		return []
	return [own, cols, rows, CampaignWar.OWN_T if bool(sn.get("grand", false)) else 0.0, c.front.centre_of(c.live)]



static func _ground_at(cg: Array, p: Vector2) -> float:
	var o: Vector2 = cg[4]
	var cols: int = cg[1]
	var rows: int = cg[2]
	var i: = clampi(int((p.x + o.x) / CampaignWar.CELL), 0, cols - 1)
	var j: = clampi(int((p.y + o.y) / CampaignWar.CELL), 0, rows - 1)
	return (cg[0] as PackedFloat32Array)[j * cols + i]







var _shroud_layer: Control = null





var _over_layer: Control = null


func _ensure_shroud_layer() -> void :
	if _shroud_layer != null:
		return
	_shroud_layer = Control.new()
	_shroud_layer.name = "Shroud"
	_shroud_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE


	_shroud_layer.material = _look.radar_shroud_material()
	_shroud_layer.draw.connect(_draw_shroud_timed)
	_over_layer = Control.new()
	_over_layer.name = "Over"
	_over_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_over_layer.draw.connect(_draw_over_timed)


	var host: Control = _glass if _glass != null else self
	host.add_child(_shroud_layer)
	host.add_child(_over_layer)
	if _glass == null:
		_shroud_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_over_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)







var _prof_ok: = -1


func _pb() -> int:
	if _prof_ok < 0:
		_prof_ok = 1 if game != null and game.has_method("_prof_begin") else 0
	return game._prof_begin() if _prof_ok == 1 else 0


func _pe(key: StringName, t0: int) -> void :
	if _prof_ok == 1:
		game._prof_end(key, t0)


func _draw_shroud_timed() -> void :
	var tp: = _pb()
	_draw_shroud()
	_pe(&"radar_shroud", tp)


func _draw_over_timed() -> void :
	var tp: = _pb()
	_draw_over()
	_pe(&"radar_over", tp)


func _draw_shroud() -> void :
	if game == null or not is_instance_valid(game):
		return
	var sh = game.get("shroud")
	if sh == null or not is_instance_valid(sh) or int(sh.team) != team:
		return
	var tex: Texture2D = sh.radar_texture()
	if tex == null:
		return
	var w: Rect2 = sh.world_rect()

	_black_material(sh)
	if follow_view:



		var sc: = _pixel_scale()
		var o: = _world_to_map(Vector2.ZERO)
		_shroud_layer.draw_set_transform_matrix(Transform2D(
			Vector2(_ax_r.x * sc.x, - _ax_u.x * sc.y), 
			Vector2(_ax_r.y * sc.x, - _ax_u.y * sc.y), o))
		_shroud_layer.draw_texture_rect(tex, w, false)
		_shroud_layer.draw_set_transform_matrix(Transform2D.IDENTITY)
		return
	var a: = _world_to_map(w.position)
	var b: = _world_to_map(w.end)
	var dst: = Rect2(a, b - a)



	if _look.radar_fog_outside():
		var g: = _map_rect()
		var u: = Color(FogShroud.FLOOR, FogShroud.FLOOR, FogShroud.FLOOR, 1.0)
		var top: = clampf(dst.position.y, g.position.y, g.end.y)
		var foot: = clampf(dst.end.y, g.position.y, g.end.y)
		_shroud_layer.draw_rect(Rect2(g.position, Vector2(g.size.x, top - g.position.y)), u)
		_shroud_layer.draw_rect(Rect2(Vector2(g.position.x, foot), Vector2(g.size.x, g.end.y - foot)), u)
		_shroud_layer.draw_rect(Rect2(Vector2(g.position.x, top), 
			Vector2(clampf(dst.position.x, g.position.x, g.end.x) - g.position.x, foot - top)), u)
		var right: = clampf(dst.end.x, g.position.x, g.end.x)
		_shroud_layer.draw_rect(Rect2(Vector2(right, top), Vector2(g.end.x - right, foot - top)), u)


	var clip: = dst.intersection(_map_rect())
	if clip.size.x <= 0.0 or clip.size.y <= 0.0 or dst.size.x <= 0.0:
		return
	var ts: = Vector2(tex.get_width(), tex.get_height())
	var src: = Rect2((clip.position - dst.position) / dst.size * ts, 
		clip.size / dst.size * ts)
	_shroud_layer.draw_texture_rect_region(tex, clip, src)


func _map_rect() -> Rect2:
	if _look == null:
		_apply_look()
	return _look.radar_expanded_rect(self) if expanded else _look.radar_map_rect(self)




func _compact_zoom() -> float:
	if _look == null:
		_apply_look()
	return _look.radar_compact_zoom(self)


func _world_to_map(p: Vector2) -> Vector2:
	if _wm_on:
		var dd: = p - _wm_c
		return _wm_o + Vector2(dd.dot(_ax_r), - dd.dot(_ax_u)) * _wm_s
	var r: = _map_rect()
	var centre: = _view_center if expanded else Vector2.ZERO
	var zoom: = _view_zoom if expanded else _compact_zoom()
	var scale: = r.size * zoom / (_half * 2.0)
	var d: = p - centre
	return r.get_center() + Vector2(d.dot(_ax_r), - d.dot(_ax_u)) * scale


func _map_to_world(p: Vector2) -> Vector2:
	var r: = _map_rect()
	var centre: = _view_center if expanded else Vector2.ZERO
	var scale: = _pixel_scale()
	if scale.x <= 0.0001 or scale.y <= 0.0001:
		return centre
	var m: = (p - r.get_center()) / scale
	return centre + _ax_r * m.x - _ax_u * m.y



func _dir_to_map(h: Vector2) -> Vector2:
	return Vector2(h.dot(_ax_r), - h.dot(_ax_u))










func _update_axes() -> void :
	if not follow_view:
		_ax_r = Vector2(1.0, 0.0)
		_ax_u = Vector2(0.0, -1.0)
		return
	if game == null or not is_instance_valid(game) or not game.has_method("view_camera"):
		return
	var cam: Camera3D = game.view_camera()
	if cam == null or not is_instance_valid(cam):
		return
	var bx: = cam.global_transform.basis.x
	var r: = Vector2(bx.x, bx.z)
	if r.length_squared() < 0.0001:
		return
	_ax_r = Vector2.from_angle(snappedf(r.angle(), deg_to_rad(1.0)))


	_ax_u = Vector2(_ax_r.y, - _ax_r.x)


func _pixels_per_metre() -> float:
	var scale: = _pixel_scale()
	return minf(scale.x, scale.y)


func _pixel_scale() -> Vector2:
	var zoom: = _view_zoom if expanded else _compact_zoom()
	return _map_rect().size * zoom / (_half * 2.0)


func _clamp_view() -> void :
	_view_zoom = clampf(_view_zoom, ZOOM_MIN, ZOOM_MAX)
	var visible_half: = _half / _view_zoom
	var limit: = maxf(_half - visible_half, 0.0)
	_view_center.x = clampf(_view_center.x, - limit, limit)
	_view_center.y = clampf(_view_center.y, - limit, limit)




























enum Layer{BASE, TERRITORY, STATIC, LIVE, UNITS, TOP, BEZEL}
const LAYER_NAMES: = ["base", "territory", "static", "live", "units", "top", "bezel"]
var _layers: Array[Control] = []
var _layer_keys: Array = []

var _cv: CanvasItem = null




var _batch: = RadarBatch.new()
var _wm_on: = false
var _wm_o: = Vector2.ZERO
var _wm_c: = Vector2.ZERO
var _wm_s: = Vector2.ONE




static var measure: = false
static var draw_us: = {}

static var stage_contacts: = 0


func _ensure_layers() -> void :
	if not _layers.is_empty():
		return

	var clip: = _look.radar_clip() and not ConsoleLook.table(self)
	for i in LAYER_NAMES.size():
		var c: = Control.new()
		c.name = "Layer_" + String(LAYER_NAMES[i])
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.draw.connect(_draw_layer.bind(i))

		if i == Layer.BASE:
			c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		if clip and i in [Layer.TERRITORY, Layer.STATIC, Layer.LIVE, Layer.UNITS, Layer.TOP]:
			if _glass == null:
				_glass = Control.new()
				_glass.name = "Glass"
				_glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_glass.clip_contents = true
				add_child(_glass)
			_glass.add_child(c)
		else:
			c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			add_child(c)
		_layers.append(c)
		_layer_keys.append(null)

	if _shroud_layer != null and _glass == null:
		move_child(_shroud_layer, -1)
	if _over_layer != null and _glass == null:
		move_child(_over_layer, -1)






var _glass: Control = null


func _layout_glass() -> void :
	if _glass == null:
		return
	var map: = _map_rect()
	if _glass.position != map.position or _glass.size != map.size:
		_glass.position = map.position
		_glass.size = map.size
	for n: Node in _glass.get_children():
		var c: = n as Control
		if c.position != - map.position or c.size != size:
			c.position = - map.position
			c.size = size




static var _palette_default: = {}


func _apply_look() -> void :
	_look = ConsoleLook.current()
	_look_version = ConsoleLook.version


	if _palette_default.is_empty():
		for p: Dictionary in get_property_list():
			var n: = String(p.name)
			if n.begins_with("COL_"):
				_palette_default[n] = get(n)
	for n: String in _palette_default:
		set(n, _palette_default[n])
	var pal: = _look.radar_palette()
	for key: String in pal:
		set("COL_" + key.to_upper(), pal[key])
	_font = _look.radar_font(600)
	for n: Node in [_glass, _shroud_layer, _over_layer]:
		if n != null and is_instance_valid(n):
			n.get_parent().remove_child(n)
			n.queue_free()
	for c in _layers:
		if is_instance_valid(c) and c.get_parent() != null:
			c.get_parent().remove_child(c)
			c.queue_free()
	_glass = null
	_shroud_layer = null
	_over_layer = null
	_layers.clear()
	_layer_keys.clear()
	_over_key = []
	queue_redraw()




func _refresh_layers() -> void :
	var view: = [size, expanded, _half, _view_center, _view_zoom, _ax_r]


	_redraw_if(Layer.BASE, [size, expanded, _ax_r if ConsoleLook.table(self) else Vector2.ZERO, _half, 
		MAP_PHOTO.version])
	_redraw_if(Layer.TERRITORY, [view, _territory_version])
	_redraw_if(Layer.STATIC, [view, _static_version, MAP_PHOTO.version])
	_layers[Layer.LIVE].queue_redraw()
	_redraw_if(Layer.UNITS, [view, _units_version, _look_version, RadarBatch.old])
	_layers[Layer.TOP].queue_redraw()
	_redraw_if(Layer.BEZEL, [view, _own_fobs.size(), _contacts.size(), _feed, 
		_static_holders])


func _redraw_if(which: int, key: Array) -> void :
	if _layer_keys[which] == key:
		return
	_layer_keys[which] = key
	_layers[which].queue_redraw()


func _draw_layer(which: int) -> void :
	if size.x < 24.0 or size.y < 24.0:
		return
	var t: = Time.get_ticks_usec() if measure else 0
	var tp: = _pb()
	_cv = _layers[which]
	if not RadarBatch.old:
		var r: = _map_rect()
		_wm_o = r.get_center()
		_wm_c = _view_center if expanded else Vector2.ZERO
		_wm_s = r.size * (_view_zoom if expanded else _compact_zoom()) / (_half * 2.0)
		_wm_on = true
	_draw_sections(which)
	_wm_on = false
	_cv = self
	_lap(StringName(LAYER_NAMES[which]), t)
	_pe(StringName("radar_" + String(LAYER_NAMES[which])), tp)


func _lap(key: StringName, t0: int) -> void :
	if measure:
		draw_us[key] = int(draw_us.get(key, 0)) + Time.get_ticks_usec() - t0




func _draw_sections(which: int) -> void :
	var outer: = Rect2(Vector2.ZERO, size)
	var map: = _map_rect()
	match which:
		Layer.BASE:
			_look.draw_radar_base(self, _cv, outer, map)
		Layer.TERRITORY:
			_draw_territory(map)
		Layer.STATIC:
			_draw_grid(map)

			if not _photo_on():
				_draw_buildings()
			_draw_static_roads()
			_draw_objectives()
		Layer.LIVE:


			if not _feed:
				_draw_dead_glass(map)
			_draw_routes()
			_draw_facilities()
			if RadarBatch.old:
				_draw_units()
				_draw_top(map, false)
		Layer.UNITS:
			if not RadarBatch.old:
				_draw_units()
		Layer.TOP:
			if not RadarBatch.old:
				_draw_top(map, true)
		Layer.BEZEL:
			_look.draw_radar_bezel(self, _cv, outer, map)





func _draw_top(map: Rect2, reported: bool) -> void :
	if reported:
		_draw_reported_men()
	_draw_fobs()
	SupplyDropMark.draw_radar(self, _cv)
	_draw_arrivals()
	if _feed:
		_draw_waking_glass(map)
		_look.draw_radar_scan(self, _cv, map)
	_draw_camera_footprint()



func _photo_on() -> bool:
	return ConsoleLook.table(self) and MAP_PHOTO.for_game(game) != null


func _draw_grid(map: Rect2) -> void :

	if COL_GRID.a <= 0.0 and COL_GRID_MAJOR.a <= 0.0:
		return
	var step: = 25.0
	if _half >= 200.0:
		step = 50.0
	elif _half < 80.0:
		step = 10.0
	var start: float = floor( - _half / step) * step
	var at: float = start
	while at <= _half + 0.01:
		var major: = is_zero_approx(fposmod(absf(at), step * 2.0))
		var col: = COL_GRID_MAJOR if major else COL_GRID
		var a: = _world_to_map(Vector2(at, - _half))
		var b: = _world_to_map(Vector2(at, _half))
		_cv.draw_line(a, b, col, 1.0, true)
		a = _world_to_map(Vector2( - _half, at))
		b = _world_to_map(Vector2(_half, at))
		_cv.draw_line(a, b, col, 1.0, true)
		at += step

	var north: = _world_to_map(Vector2(0.0, - _half))
	_cv.draw_line(north, north - _dir_to_map(Vector2(0.0, -1.0)) * 8.0, COL_TEXT, 
		1.5, true)



func _draw_territory(_map: Rect2) -> void :
	for c: Dictionary in _territory:
		var half_cell: = float(c.size) * 0.5
		var a: = _world_to_map(c.pos - Vector2.ONE * half_cell)
		var b: = _world_to_map(c.pos + Vector2.ONE * half_cell)
		var col: = _team_colour(int(c.team))
		var alpha: = 0.082 if not bool(c.contested) else 0.13
		if bool(c.contested):
			col = col.lerp(COL_AMBER, 0.46)
		if follow_view:


			var p: Vector2 = c.pos
			_cv.draw_colored_polygon(PackedVector2Array([
				_world_to_map(p + Vector2( - half_cell, - half_cell)), 
				_world_to_map(p + Vector2(half_cell, - half_cell)), 
				_world_to_map(p + Vector2(half_cell, half_cell)), 
				_world_to_map(p + Vector2( - half_cell, half_cell))]), Color(col, alpha))
		else:
			_cv.draw_rect(Rect2(a, b - a), Color(col, alpha), true)
	if not RadarBatch.old:
		_batch.clear()
		for edge: Dictionary in _fronts:
			var a: = _world_to_map(edge.a)
			var b: = _world_to_map(edge.b)
			var col: = COL_AMBER if bool(edge.hot) else COL_EDGE_DIM
			if bool(edge.hot):
				_batch.line(a, b, Color(col, 0.12), 5.0)
			_batch.line(a, b, Color(col, 0.68 if bool(edge.hot) else 0.22), 
				1.5 if bool(edge.hot) else 0.8)
		_batch.flush(_cv)
		return
	for edge: Dictionary in _fronts:
		var a: = _world_to_map(edge.a)
		var b: = _world_to_map(edge.b)
		var col: = COL_AMBER if bool(edge.hot) else COL_EDGE_DIM
		if bool(edge.hot):
			_cv.draw_line(a, b, Color(col, 0.12), 5.0, true)
		_cv.draw_line(a, b, Color(col, 0.68 if bool(edge.hot) else 0.22), 
			1.5 if bool(edge.hot) else 0.8, true)


func _draw_buildings() -> void :
	if not RadarBatch.old:


		_batch.clear()
		for r: Rect2 in _static_buildings:
			var p0: = _world_to_map(r.position)
			var p1: = _world_to_map(Vector2(r.end.x, r.position.y))
			var p2: = _world_to_map(r.end)
			var p3: = _world_to_map(Vector2(r.position.x, r.end.y))
			_batch.quad(p0, p1, p2, p3, COL_BUILDING)
			_batch.outline(PackedVector2Array([p0, p1, p2, p3]), COL_BUILDING_EDGE, 0.8)
		_batch.flush(_cv)
		return
	for r: Rect2 in _static_buildings:
		var p0: = _world_to_map(r.position)
		var p1: = _world_to_map(Vector2(r.end.x, r.position.y))
		var p2: = _world_to_map(r.end)
		var p3: = _world_to_map(Vector2(r.position.x, r.end.y))
		var poly: = PackedVector2Array([p0, p1, p2, p3])
		_cv.draw_colored_polygon(poly, COL_BUILDING)
		poly.append(p0)
		_cv.draw_polyline(poly, COL_BUILDING_EDGE, 0.8, true)


func _draw_static_roads() -> void :
	var ppm: = _pixels_per_metre()

	var k: = PHOTO_ROADS if _photo_on() else 1.0
	var col_major: = Color(COL_ROAD_MAJOR, COL_ROAD_MAJOR.a * k)
	var col_minor: = Color(COL_ROAD, COL_ROAD.a * k)
	if not RadarBatch.old:


		_batch.clear()
		for r: Dictionary in _static_roads:
			var w: = snappedf(clampf(float(r.width) * ppm * 0.16, 0.7, 3.0), 0.25)
			_batch.line(_world_to_map(r.a), _world_to_map(r.b), 
				col_major if bool(r.highway) else col_minor, w)
		_batch.flush(_cv)
		return
	for r: Dictionary in _static_roads:
		var width: = clampf(float(r.width) * ppm * 0.16, 0.7, 3.0)
		var col: = col_major if bool(r.highway) else col_minor
		_cv.draw_line(_world_to_map(r.a), _world_to_map(r.b), col, width, true)






func _draw_objectives() -> void :
	for p: Vector2 in _objectives:

		if _is_town(p):
			continue
		var at: = _world_to_map(p)
		var r: = 5.0 if expanded else 3.2
		var holder: = _town_holder(p)
		var col: Color = COL_OBJECTIVE
		if holder >= 0:
			col = Color(_team_colour(holder), COL_OBJECTIVE.a)
		var diamond: = PackedVector2Array([
			at + Vector2(0, - r), at + Vector2(r, 0), at + Vector2(0, r), 
			at + Vector2( - r, 0), at + Vector2(0, - r)])
		_cv.draw_arc(at, r + 2.0, 0.0, TAU, 16, Color(col, 0.2), 2.0, true)
		if holder >= 0:
			_cv.draw_colored_polygon(diamond.slice(0, 4), Color(col, 0.35))
		_cv.draw_polyline(diamond, col, 1.2, true)


func _draw_routes() -> void :
	if not RadarBatch.old:
		_draw_routes_batched()
		return
	for route: Dictionary in _routes:
		var world_points: PackedVector2Array = route.points
		if world_points.size() < 2:
			continue
		var points: = PackedVector2Array()
		for p: Vector2 in world_points:
			points.append(_world_to_map(p))
		var enemy: = bool(route.enemy)
		var live: = bool(route.live)
		var col: = _hostile_col(int(route.get("team", -1))) if enemy else (COL_LIVE if live else COL_CUT)
		_cv.draw_polyline(points, Color(col, 0.13), 5.0, true)
		if enemy or not live:
			_draw_dashed_polyline(points, Color(col, 0.72), 1.35, 
				4.5 if expanded else 3.0)
		else:
			_cv.draw_polyline(points, col, 1.55, true)
			var pulse: = _point_on_polyline(points, fposmod(_anim * 0.22, 1.0))
			_cv.draw_circle(pulse, 2.2 if expanded else 1.5, COL_PULSE)







func _draw_routes_batched() -> void :
	if _routes.is_empty():
		return
	_batch.clear()
	var pulses: Array[Vector2] = []
	for route: Dictionary in _routes:
		var world_points: PackedVector2Array = route.points
		if world_points.size() < 2:
			continue
		var points: = PackedVector2Array()
		for p: Vector2 in world_points:
			points.append(_world_to_map(p))
		var enemy: = bool(route.enemy)
		var live: = bool(route.live)
		var col: = _hostile_col(int(route.get("team", -1))) if enemy else (COL_LIVE if live else COL_CUT)
		_cv.draw_polyline(points, Color(col, 0.13), 5.0, true)
		if enemy or not live:
			var dash: = 4.5 if expanded else 3.0
			var phase: = fposmod(_anim * 12.0, dash * 2.0)
			var dcol: = Color(col, 0.72)
			for i in points.size() - 1:
				var a: = points[i]
				var b: = points[i + 1]
				var length: = a.distance_to(b)
				if length <= 0.01:
					continue
				var direction: = (b - a) / length
				var cursor: = - phase
				while cursor < length:
					var lo: = maxf(cursor, 0.0)
					var hi: = minf(cursor + dash, length)
					if hi > lo:
						_batch.line(a + direction * lo, a + direction * hi, dcol, 1.35)
					cursor += dash * 2.0
		else:
			_cv.draw_polyline(points, col, 1.55, true)
			pulses.append(_point_on_polyline(points, fposmod(_anim * 0.22, 1.0)))
	_batch.flush(_cv)
	var pr: = (2.2 if expanded else 1.5) + 0.4
	for at: Vector2 in pulses:
		_cv.draw_texture_rect(_dot(), Rect2(at - Vector2(pr, pr), Vector2(pr, pr) * 2.0), false, 
			COL_PULSE)


func _draw_dashed_polyline(points: PackedVector2Array, col: Color, 
		width: float, dash: float) -> void :
	var phase: = fposmod(_anim * 12.0, dash * 2.0)
	for i in points.size() - 1:
		var a: = points[i]
		var b: = points[i + 1]
		var length: = a.distance_to(b)
		if length <= 0.01:
			continue
		var direction: = (b - a) / length
		var cursor: = - phase
		while cursor < length:
			var lo: = maxf(cursor, 0.0)
			var hi: = minf(cursor + dash, length)
			if hi > lo:
				_cv.draw_line(a + direction * lo, a + direction * hi, col, width, true)
			cursor += dash * 2.0


func _point_on_polyline(points: PackedVector2Array, t: float) -> Vector2:
	var total: = 0.0
	for i in points.size() - 1:
		total += points[i].distance_to(points[i + 1])
	if total <= 0.01:
		return points[0] if not points.is_empty() else Vector2.ZERO
	var want: = clampf(t, 0.0, 1.0) * total
	for i in points.size() - 1:
		var d: = points[i].distance_to(points[i + 1])
		if want <= d:
			return points[i].lerp(points[i + 1], want / maxf(d, 0.001))
		want -= d
	return points[points.size() - 1]


func _draw_facilities() -> void :
	if not RadarBatch.old and not _facilities.is_empty():
		_batch.clear()
		for fac: Dictionary in _facilities:
			var at: = _world_to_map(fac.pos)
			var col: = _hostile_col(int(fac.team)) if bool(fac.enemy) else COL_FRIEND
			var s: = 4.5 if expanded else 2.8
			var a: = at + Vector2( - s, - s)
			var b: = at + Vector2(s, - s)
			var c: = at + Vector2(s, s)
			var d: = at + Vector2( - s, s)
			_batch.quad(a, b, c, d, Color(col, 0.16))
			_batch.outline(PackedVector2Array([a, b, c, d]), col, 1.1)
		_batch.flush(_cv)
		return
	for fac: Dictionary in _facilities:
		var at: = _world_to_map(fac.pos)
		var col: = _hostile_col(int(fac.team)) if bool(fac.enemy) else COL_FRIEND
		var s: = 4.5 if expanded else 2.8
		_cv.draw_rect(Rect2(at - Vector2.ONE * s, Vector2.ONE * s * 2.0), 
			Color(col, 0.16), true)
		_cv.draw_rect(Rect2(at - Vector2.ONE * s, Vector2.ONE * s * 2.0), col, 
			false, 1.1)




func _draw_units() -> void :
	if not RadarBatch.old:
		_draw_units_batched()
		return
	for s: Dictionary in _friends:
		var at: = _world_to_map(s.pos)
		var r: = 2.1 if expanded else 1.35
		if bool(s.down):
			_cv.draw_line(at - Vector2(r, r), at + Vector2(r, r), COL_AMBER, 1.2, true)
			_cv.draw_line(at + Vector2(r, - r), at + Vector2( - r, r), COL_AMBER, 1.2, true)
		else:




			var d: = r + 0.4
			_cv.draw_texture_rect(_dot(), Rect2(at - Vector2(d, d), Vector2(d, d) * 2.0), false, 
				COL_FRIEND)
	for v: Dictionary in _friend_vehicles:
		_draw_vehicle_mark(v, COL_FRIEND, false)
	_draw_reported_men()
	for c: Dictionary in _contacts:
		var at: = _world_to_map(c.pos)


		var ccol: = _hostile_col(int(c.get("team", -1)))
		_cv.draw_arc(at, 4.5 if expanded else 3.6, 0.0, TAU, 18, Color(ccol, 0.26), 1.0, true)
		if String(c.type) == "vehicle":
			_draw_vehicle_mark(c, ccol, true)
		else:
			var r: = 3.2 if expanded else 2.2
			_cv.draw_colored_polygon(PackedVector2Array([
				at + Vector2(0, - r), at + Vector2(r, 0), 
				at + Vector2(0, r), at + Vector2( - r, 0)]), ccol)








func _draw_units_batched() -> void :

	var by_squad: bool = UNIT_MARKS.on and not _friend_squads.is_empty()
	for s: Dictionary in _friends:
		var at: = _world_to_map(s.pos)
		var r: = 2.1 if expanded else 1.35
		if bool(s.down):
			_cv.draw_line(at - Vector2(r, r), at + Vector2(r, r), COL_AMBER, 1.2, true)
			_cv.draw_line(at + Vector2(r, - r), at + Vector2( - r, r), COL_AMBER, 1.2, true)
		elif not by_squad:
			var d: = r + 0.4
			_cv.draw_texture_rect(_dot(), Rect2(at - Vector2(d, d), Vector2(d, d) * 2.0), false, 
				COL_FRIEND)
	if by_squad:

		var rs: = 3.6 if expanded else 2.7
		for q: Dictionary in _friend_squads:
			var qa: = _world_to_map(q.pos)
			_cv.draw_texture_rect(_dot(), Rect2(qa - Vector2(rs + 1.1, rs + 1.1), Vector2(rs + 1.1, rs + 1.1) * 2.0), 
				false, Color(0.0, 0.0, 0.0, 0.72))
			_cv.draw_texture_rect(_dot(), Rect2(qa - Vector2(rs, rs), Vector2(rs, rs) * 2.0), false, 
				Color.WHITE if bool(q.held) else COL_FRIEND)
	_batch.clear()
	for v: Dictionary in _friend_vehicles:
		_mark_vehicle(v, COL_FRIEND, false)
	_batch.flush(_cv)

	if _contacts.is_empty():
		return
	var ring_r: = 4.5 if expanded else 3.6
	var ring_h: = ring_r * RING_SPAN
	var ring_col: = Color(COL_ENEMY, 0.26)
	var ring: = _ring()
	for c: Dictionary in _contacts:
		var at: = _world_to_map(c.pos)
		_cv.draw_texture_rect(ring, Rect2(at - Vector2(ring_h, ring_h), 
			Vector2(ring_h, ring_h) * 2.0), false, 
			ring_col if _sides_one_enemy() else Color(_hostile_col(int(c.get("team", -1))), 0.26))
	_batch.clear()
	var r: = 3.2 if expanded else 2.2
	for c: Dictionary in _contacts:
		var ccol: = _hostile_col(int(c.get("team", -1)))
		if String(c.type) == "vehicle":
			_mark_vehicle(c, ccol, true)
		else:
			var at: = _world_to_map(c.pos)
			_batch.quad(at + Vector2(0, - r), at + Vector2(r, 0), at + Vector2(0, r), 
				at + Vector2( - r, 0), ccol)
	_batch.flush(_cv)



func _mark_vehicle(v: Dictionary, col: Color, hostile: bool) -> void :
	var at: = _world_to_map(v.pos)
	var h: Vector2 = v.get("heading", Vector2(0, -1))
	if h.length_squared() < 0.01:
		h = Vector2(0, -1)
	else:
		h = h.normalized()
	h = _dir_to_map(h)
	var side: = Vector2( - h.y, h.x)
	var k: = 5.0 if expanded else 3.2
	var a: = at + h * k
	var b: = at - h * k * 0.72 + side * k * 0.62
	var c: = at - h * k * 0.72 - side * k * 0.62
	_batch.tri(a, b, c, Color(col, 0.34 if hostile else 0.24))
	_batch.outline(PackedVector2Array([a, b, c]), col, 1.2)




const RING_TEX_N: = 24
const RING_TEX_R: = 8.0
const RING_TEX_W: = 1.8
const RING_SPAN: = (RING_TEX_N * 0.5) / RING_TEX_R
static var _ring_tex: ImageTexture = null






static func _ring() -> ImageTexture:
	if _ring_tex == null:
		var n: = RING_TEX_N
		var img: = Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
		var c: = (float(n) - 1.0) * 0.5
		for y in n:
			for x in n:
				var dist: = Vector2(float(x) - c, float(y) - c).length()
				var a: = clampf(RING_TEX_W * 0.5 + 0.5 - absf(dist - RING_TEX_R), 0.0, 1.0)
				img.set_pixel(x, y, Color(1, 1, 1, a))
		_ring_tex = ImageTexture.create_from_image(img)
	return _ring_tex




func _draw_arrivals() -> void :
	var cmp = game.get("campaign") if game != null and is_instance_valid(game) else null
	if cmp == null or not is_instance_valid(cmp) or cmp.arrivals == null:
		return
	cmp.arrivals.draw_radar(self, _cv)


static var _dot_tex: ImageTexture = null




static func _dot() -> ImageTexture:
	if _dot_tex == null:
		var n: = 16
		var img: = Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
		var c: = (float(n) - 1.0) * 0.5
		for y in n:
			for x in n:
				var dist: = Vector2(float(x) - c, float(y) - c).length()
				img.set_pixel(x, y, Color(1, 1, 1, clampf(c + 0.5 - dist, 0.0, 1.0)))
		_dot_tex = ImageTexture.create_from_image(img)
	return _dot_tex




func _draw_reported_men() -> void :
	var now: = float(Time.get_ticks_msec()) * 0.001
	var list: Array = reported["men"]
	for i in range(list.size() - 1, -1, -1):
		var m: Dictionary = list[i]
		var age: float = now - float(m. when )
		if age > REPORT_MEN_LIFE:
			list.remove_at(i)
			continue
		if int(m.team) != team:
			continue
		var at: = _world_to_map(m.at)
		var a: float = 0.85 * (1.0 - age / REPORT_MEN_LIFE)
		var r: = 7.0 if expanded else 4.6
		var col: = Color(COL_ENEMY, a)
		for k in 8:
			var a0: = TAU * float(k) / 8.0 + _anim * 0.6
			_cv.draw_arc(at, r, a0, a0 + TAU / 16.0, 4, col, 1.2, true)
		if expanded:
			_cv.draw_string(_font, at + Vector2(-4.0, 4.0), str(int(m.n)), 
				HORIZONTAL_ALIGNMENT_LEFT, -1, 10, col)


func _draw_vehicle_mark(v: Dictionary, col: Color, hostile: bool) -> void :
	var at: = _world_to_map(v.pos)
	var h: Vector2 = v.get("heading", Vector2(0, -1))
	if h.length_squared() < 0.01:
		h = Vector2(0, -1)
	else:
		h = h.normalized()
	h = _dir_to_map(h)
	var side: = Vector2( - h.y, h.x)
	var k: = 5.0 if expanded else 3.2
	var poly: = PackedVector2Array([
		at + h * k, at - h * k * 0.72 + side * k * 0.62, 
		at - h * k * 0.72 - side * k * 0.62])
	_cv.draw_colored_polygon(poly, Color(col, 0.34 if hostile else 0.24))
	poly.append(poly[0])
	_cv.draw_polyline(poly, col, 1.2, true)


func _draw_fobs() -> void :
	if not RadarBatch.old:
		_draw_fobs_batched()
		return
	for gate: Dictionary in _gates:
		var at: = _world_to_map(gate.pos)
		var col: = _hostile_col(int(gate.team)) if bool(gate.enemy) else COL_FRIEND
		var s: = 6.0 if expanded else 3.8
		_cv.draw_line(at + Vector2( - s, 0), at + Vector2(0, - s), col, 1.3, true)
		_cv.draw_line(at + Vector2(0, - s), at + Vector2(s, 0), col, 1.3, true)
		if expanded:
			_map_label(at, "SUPPLY GATE", 9, Color(col, 0.75), s + 4.0)
	for f: Dictionary in _own_fobs:
		_draw_fob(f, false)
	for f: Dictionary in _enemy_fobs:
		_draw_fob(f, true)





func _draw_fobs_batched() -> void :
	_batch.clear()
	var labels: Array = []
	var dots: Array = []
	for gate: Dictionary in _gates:
		var at: = _world_to_map(gate.pos)
		var col: = _hostile_col(int(gate.team)) if bool(gate.enemy) else COL_FRIEND
		var s: = 6.0 if expanded else 3.8
		_batch.line(at + Vector2( - s, 0), at + Vector2(0, - s), col, 1.3)
		_batch.line(at + Vector2(0, - s), at + Vector2(s, 0), col, 1.3)
		if expanded:
			labels.append([at, "SUPPLY GATE", 9, Color(col, 0.75), s + 4.0])
	for pair: Array in [[_own_fobs, false], [_enemy_fobs, true]]:
		for f: Dictionary in pair[0]:
			var hostile: bool = pair[1]
			var at: = _world_to_map(f.pos)
			var col: = _hostile_col(int(f.get("team", -1))) if hostile else (COL_LIVE if bool(f.get("live", false)) else COL_CUT)
			var r: = 7.2 if expanded else 4.4
			var d0: = at + Vector2(0, - r)
			var d1: = at + Vector2(r, 0)
			var d2: = at + Vector2(0, r)
			var d3: = at + Vector2( - r, 0)
			if bool(f.get("built", false)):
				_batch.quad(d0, d1, d2, d3, Color(col, 0.22))
			_batch.outline(PackedVector2Array([d0, d1, d2, d3]), col, 1.6)
			dots.append([at, 1.5 if expanded else 1.0, col])
			if hostile:
				var age: = maxf(_now() - float(f.get("first_seen", _now())), 0.0)
				if age < 4.0:
					labels.append([at, age, r])
			if expanded:
				labels.append([f, hostile, at, col, r])
	_batch.flush(_cv)
	for d: Array in dots:
		var rr: float = float(d[1]) + 0.4
		_cv.draw_texture_rect(_dot(), Rect2(Vector2(d[0]) - Vector2(rr, rr), Vector2(rr, rr) * 2.0), 
			false, d[2])
	for l: Array in labels:
		if l.size() == 3:

			var age: float = l[1]
			var wave: float = float(l[2]) + fposmod(age * 9.0, 22.0)
			_cv.draw_arc(l[0], wave, 0.0, TAU, 24, Color(COL_ENEMY, 0.55 * (1.0 - age / 4.0)), 
				1.3, true)
		elif l.size() == 5 and l[0] is Vector2:
			_map_label(l[0], l[1], l[2], l[3], l[4])
		elif l.size() == 5:
			_fob_label(l[0], l[1], l[2], l[3], l[4])


func _draw_fob(f: Dictionary, hostile: bool) -> void :
	var at: = _world_to_map(f.pos)
	var col: = _hostile_col(int(f.get("team", -1))) if hostile else (COL_LIVE if bool(f.get("live", false)) else COL_CUT)
	var r: = 7.2 if expanded else 4.4
	var built: = bool(f.get("built", false))
	var diamond: = PackedVector2Array([
		at + Vector2(0, - r), at + Vector2(r, 0), at + Vector2(0, r), 
		at + Vector2( - r, 0), at + Vector2(0, - r)])
	if built:
		_cv.draw_colored_polygon(PackedVector2Array([diamond[0], diamond[1], 
			diamond[2], diamond[3]]), Color(col, 0.22))
	_cv.draw_polyline(diamond, col, 1.6, true)
	_cv.draw_circle(at, 1.5 if expanded else 1.0, col)
	if hostile:
		var age: = maxf(_now() - float(f.get("first_seen", _now())), 0.0)
		if age < 4.0:
			var wave: = r + fposmod(age * 9.0, 22.0)
			_cv.draw_arc(at, wave, 0.0, TAU, 24, Color(COL_ENEMY, 0.55 * (1.0 - age / 4.0)), 
				1.3, true)
	if not expanded:
		return
	_fob_label(f, hostile, at, col, r)



func _fob_label(f: Dictionary, hostile: bool, at: Vector2, col: Color, r: float) -> void :
	var label: = ""
	if hostile:
		var seen_age: = maxf(_now() - float(f.get("last_seen", _now())), 0.0)
		label = "ENEMY FOB   %s" % ("REPORTED BY PRISONER" if bool(f.get("reported", false))
			else (_age_text(seen_age) if _fog_enabled() else "TRACKED"))
	else:
		label = "%s   %s   AMMO %d%%" % [String(f.get("name", "FOB")), 
			"LIVE" if bool(f.get("live", false)) else "SUPPLY CUT", 
			int(round(float(f.get("ammo", 0.0)) * 100.0))]
	_map_label(at, label, 10, Color(col, 0.91), r + 5.0)


func _camera_world_corners() -> PackedVector2Array:
	var out: = PackedVector2Array()
	var cam0: Camera3D = game.view_camera() if game != null else null
	if game == null or cam0 == null or not is_instance_valid(cam0):
		return out
	var cam = cam0
	var vp_size: Vector2 = cam.get_viewport().get_visible_rect().size
	for screen in [Vector2.ZERO, Vector2(vp_size.x, 0), vp_size, 
			Vector2(0, vp_size.y)]:
		var origin: Vector3 = cam.project_ray_origin(screen)
		var direction: Vector3 = cam.project_ray_normal(screen)
		if absf(direction.y) < 0.0001:
			return PackedVector2Array()
		var distance: = - origin.y / direction.y
		if distance < 0.0:
			return PackedVector2Array()
		var p: = origin + direction * distance
		out.append(Vector2(p.x, p.z))
	return out


func _draw_camera_footprint() -> void :
	var world: = _camera_world_corners()
	if world.size() != 4:
		return
	var poly: = PackedVector2Array()
	for p: Vector2 in world:
		poly.append(_world_to_map(p))


	_look.draw_radar_camera(self, _cv, poly)




func feed_live() -> bool:
	if not gate_on or game == null or not is_instance_valid(game):
		return true
	var net = game.get("supply")
	if net == null or not is_instance_valid(net):
		return true
	var cfg = game.get("cfg")
	if cfg != null and bool(cfg.get("spectator")):
		return true

	if game.get("survival") != null:
		return true

	if Hunt.on:
		return true

	if RoyaleRules.on:
		return true



	if game.get("campaign") != null:
		return true


	if net.has_method("radar_feed"):
		return bool(net.radar_feed(team))
	return bool(net.researched(team))








static var dark_clears_squads: bool = not UserArgs.args.has("--oldradardark")






func _scan_dark() -> void :
	_build_network_cache()
	_enemy_fobs.clear()
	_routes.clear()
	_gates = _gates.filter( func(d: Dictionary) -> bool: return not bool(d.enemy))
	_facilities = _facilities.filter( func(d: Dictionary) -> bool: return not bool(d.enemy))
	_friends.clear()
	_friend_vehicles.clear()
	if dark_clears_squads:
		_friend_squads.clear()
	_contacts.clear()
	if _territory_key != ["dark"]:
		_territory_key = ["dark"]
		_territory.clear()
		_fronts.clear()
		_territory_version += 1
	_research_building = false
	var net = game.get("supply")
	if net != null and is_instance_valid(net):
		for f in net.facilities:
			if is_instance_valid(f) and f.team == team\
			and f.kind == Facility.Kind.RESEARCH and not f.built:
				_research_building = true
				break





func _draw_dead_glass(map: Rect2) -> void :

	if ConsoleLook.table(self):
		var tc: = _table_corners()
		if tc.size() == 4:
			_cv.draw_colored_polygon(tc, COL_VEIL)
		return
	_cv.draw_rect(map, COL_VEIL, true)





func _draw_no_feed_words(map: Rect2) -> void :
	Dossier.type()
	var word: = "RESEARCH GOING UP" if _research_building else "NEEDS RESEARCH"
	var px: = 11 if expanded else 9
	var w: = Dossier.width(Dossier.caps_font, word, px)
	var c: = map.get_center()
	var y: = roundf(c.y + map.size.y * 0.24)
	var band: = Rect2(c.x - w * 0.5 - 12.0, y - float(px) - 5.0, w + 24.0, float(px) + 11.0)
	_cv.draw_rect(band, Color(0.01, 0.012, 0.016, 0.62), true)
	Dossier.words(_cv, Dossier.caps_font, Vector2(roundf(c.x - w * 0.5), y), word, px, Dossier.DIM)



func _table_corners() -> PackedVector2Array:
	var out: = PackedVector2Array()
	for c: Vector2 in [Vector2( - _half, - _half), Vector2(_half, - _half), Vector2(_half, _half), Vector2( - _half, _half)]:
		out.append(_world_to_map(c))

	var area: = 0.0
	for i in 4:
		area += out[i].cross(out[(i + 1) % 4])
	return out if absf(area) >= 4.0 else PackedVector2Array()



func _wake() -> float:
	var t: = (_anim - _feed_since) / FEED_UP_TIME
	if t < 0.0 or t >= 1.0:
		return -1.0
	return t



const WAKE_SWEEP: = 0.45
func _wake_y(map: Rect2, t: float) -> float:
	return map.position.y + map.size.y * t / WAKE_SWEEP





func _glass_span(map: Rect2, y: float) -> Vector2:
	if expanded or not _look.radar_round(self):
		return Vector2(map.position.x, map.end.x)
	var c: = map.get_center()
	var r: = map.size.x * 0.5
	var h: = sqrt(maxf(r * r - (y - c.y) * (y - c.y), 0.0))
	return Vector2(c.x - h, c.x + h)




func _draw_waking_glass(map: Rect2) -> void :
	var t: = _wake()
	if t < 0.0 or t >= WAKE_SWEEP:
		return

	if ConsoleLook.table(self):
		return
	var y: = _wake_y(map, t)
	_cv.draw_rect(Rect2(Vector2(map.position.x, y), Vector2(map.size.x, map.end.y - y)), 
		COL_VEIL, true)



func _draw_feed_up_line(map: Rect2) -> void :
	var t: = _wake()
	if t < 0.0:
		return
	if ConsoleLook.table(self):
		return
	if t < WAKE_SWEEP:
		var y: = _wake_y(map, t)
		var s: = _glass_span(map, y)
		var g: = _glass_span(map, y - 6.0)
		_cv.draw_rect(Rect2(Vector2(g.x, y - 12.0), Vector2(g.y - g.x, 12.0)), 
			Color(COL_TEXT, 0.05), true)
		_cv.draw_line(Vector2(s.x, y), Vector2(s.y, y), Color(COL_TEXT, 0.55), 1.0, true)









func _draw_town_marks() -> void :
	var net = game.get("supply") if game != null and is_instance_valid(game) else null
	if net == null or not is_instance_valid(net) or net.towns.is_empty():
		return
	var map: = _map_rect()
	var word: String = net.town_word()
	var pct: = roundi(maxf(RtsSettings.i().town_bonus, 0.0) * 100.0)

	if net.has_method(&"town_step"):
		pct = roundi(float(net.town_step(int(net.towns_held(team)))) * 100.0)
	var r: = 5.0 if expanded else 3.6
	for town in net.towns:
		var at: = _world_to_map(Vector2(town.at.x, town.at.z))
		if not map.has_point(at):
			continue
		var holder: = int(town.holder)
		var col: Color = COL_OBJECTIVE if holder < 0\
		else Color(_team_colour(holder), COL_OBJECTIVE.a)
		var diamond: = PackedVector2Array([at + Vector2(0, - r), at + Vector2(r, 0), 
			at + Vector2(0, r), at + Vector2( - r, 0), at + Vector2(0, - r)])
		_cv.draw_arc(at, r + 2.0, 0.0, TAU, 16, Color(col, 0.25), 2.0, true)
		if holder >= 0:
			_cv.draw_colored_polygon(diamond.slice(0, 4), Color(col, 0.45))
		_cv.draw_polyline(diamond, col, 1.3, true)
		var tag: = ""
		if holder == team:
			tag = ("%s HELD  +%d%%" % [word, pct]) if expanded else ("+%d%%" % pct)
		elif expanded:
			tag = word if holder < 0 else "%s   ENEMY" % word
		if tag != "":
			_map_label(at, tag, 10 if expanded else 9, col, r + 4.0)






func _draw_point_marks() -> void :
	var net = game.get("supply") if game != null and is_instance_valid(game) else null
	if net == null or not is_instance_valid(net) or net.points == null:
		return
	var map: = _map_rect()
	var r: = 7.0 if expanded else 5.2

	var bonus: = 0 if net.campaign_rules() else roundi(maxf(RtsSettings.i().mp_point_bonus, 0.0))
	var font: = _look.radar_font(800)
	for pt in net.points.points:
		var at: = _world_to_map(Vector2(pt.at.x, pt.at.z))
		if not map.has_point(at):
			continue
		var holder: = int(pt.holder)
		var col: Color = Color(COL_TEXT, 0.8) if holder < 0\
		else Color(_team_colour(holder), 0.95)
		var box: = PackedVector2Array([at + Vector2(0, - r), at + Vector2(r, 0), 
			at + Vector2(0, r), at + Vector2( - r, 0)])
		_cv.draw_colored_polygon(box, Color(0.02, 0.02, 0.02, 0.75) if holder < 0
			else Color(col, 0.55))
		box.append(box[0])
		_cv.draw_polyline(box, col, 1.4, true)
		var fs: = 10 if expanded else 8
		_cv.draw_string(font, at + Vector2( - r, fs * 0.36), String(pt.letter), 
			HORIZONTAL_ALIGNMENT_CENTER, r * 2.0, fs, Color(1, 1, 1, 0.95))
		if holder == team and bonus > 0:
			_map_label(at, "+%d MEN" % bonus if expanded else "+%d" % bonus, 
				10 if expanded else 9, COL_BONUS, r + 4.0)







var _over_key: Array = []


func _refresh_over() -> void :
	var waking: = _wake() >= 0.0
	var key: = [size, expanded, _half, _view_center, _view_zoom, _ax_r, _feed, 
		_static_holders, _research_building, waking]


	if waking or key != _over_key:
		_over_key = key
		_over_layer.queue_redraw()



func _draw_over() -> void :
	if size.x < 24.0 or size.y < 24.0:
		return
	var t0: = Time.get_ticks_usec() if measure else 0
	_cv = _over_layer
	var map: = _map_rect()
	_draw_town_marks()
	_draw_point_marks()
	if _feed:
		_draw_feed_up_line(map)
	else:
		_draw_no_feed_words(map)
	_draw_compass()
	_cv = self
	_lap(&"over", t0)










static var compass_on: bool = not UserArgs.args.has("--nocompass")
const COMPASS: = [["N", Vector2(0.0, -1.0)], ["E", Vector2(1.0, 0.0)], ["S", Vector2(0.0, 1.0)], ["W", Vector2(-1.0, 0.0)]]

const COMPASS_IN: = 11.0
const COMPASS_PX: = 9




func compass_spots() -> Array:
	var out: Array = []
	if not compass_on:
		return out
	var map: = _map_rect()
	if map.size.x < 90.0 or map.size.y < 90.0:
		return out


	if ConsoleLook.table(self):
		for e: Array in COMPASS:
			out.append([String(e[0]), _world_to_map((e[1] as Vector2) * _half * 0.87)])
		return out
	var c: = map.get_center()
	var half: = map.size * 0.5 - Vector2(COMPASS_IN, COMPASS_IN)
	for e: Array in COMPASS:
		var d: = _dir_to_map(e[1])
		if d.length_squared() < 0.0001:
			continue
		d = d.normalized()

		var t: = minf(half.x / maxf(absf(d.x), 0.0001), half.y / maxf(absf(d.y), 0.0001))
		out.append([String(e[0]), c + d * t])
	return out


func _draw_compass() -> void :
	if _font == null:
		return
	for s: Array in compass_spots():
		var at: Vector2 = s[1]
		var word: = String(s[0])
		var w: = _font.get_string_size(word, HORIZONTAL_ALIGNMENT_LEFT, -1, COMPASS_PX).x


		if not ConsoleLook.table(self):
			_cv.draw_circle(at, 7.0, Color(0.0, 0.0, 0.0, 0.38), true, -1.0, true)
		_cv.draw_string(_font, Vector2(roundf(at.x - w * 0.5), roundf(at.y + 3.2)), word, HORIZONTAL_ALIGNMENT_LEFT, -1, 
			COMPASS_PX, COL_TEXT if word == "N" else COL_TEXT_DIM)


func _text(at: Vector2, value: String, font_size: int, col: Color) -> void :
	if _font == null:
		return

	_cv.draw_string_outline(_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, 4, 
		Color(0.035, 0.042, 0.05, 0.9 * col.a))
	_cv.draw_string(_font, at, value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, col)


func _text_width(value: String, font_size: int) -> float:
	return _font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1.0, 
		font_size).x if _font != null else 0.0





func _map_label(anchor: Vector2, value: String, font_size: int, col: Color, 
		offset: float) -> void :
	var map: = _map_rect().grow(-5.0)
	var width: = _text_width(value, font_size)
	var at: = anchor + Vector2(offset, 4.0)
	if at.x + width > map.end.x:
		at.x = anchor.x - offset - width
	at.x = clampf(at.x, map.position.x, maxf(map.end.x - width, map.position.x))
	at.y = clampf(at.y, map.position.y + float(font_size), map.end.y - 2.0)
	_text(at, value, font_size, col)





func _team_colour(which: int) -> Color:
	if which == team:
		return COL_FRIEND
	return _hostile_col(which)








static var army_colours: bool = not UserArgs.args.has("--oldradarred")


func _hostile_col(which: int) -> Color:
	if _sides_one_enemy() or which < 0 or which >= Game.TEAM_ACCENT.size() or which == team:
		return COL_ENEMY
	var c: Color = Game.TEAM_ACCENT[which]
	return Color(c.r, c.g, c.b, COL_ENEMY.a)



func _sides_one_enemy() -> bool:
	if not army_colours or game == null:
		return true
	var net = game.get("supply")
	if net == null or not is_instance_valid(net):
		return true
	return (net.supply as Array).size() <= 2


func _age_text(seconds: float) -> String:
	if seconds < 1.0:
		return "SIGHTED NOW"
	if seconds < 60.0:
		return "LAST SEEN %ds" % int(seconds)
	return "LAST SEEN %dm" % int(seconds / 60.0)


func _now() -> float:
	return float(Time.get_ticks_msec()) * 0.001


func _gui_input(event: InputEvent) -> void :

	if RadarOrder.take(self, event, game):
		return
	if steer and not expanded:
		_steer_input(event)
		return
	if event is InputEventMouseButton:
		var mb: = event as InputEventMouseButton
		accept_event()
		if expanded:
			grab_focus()
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and expanded:
			_zoom_at(mb.position, 1.18)
			return
		if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and expanded:
			_zoom_at(mb.position, 1.0 / 1.18)
			return
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return

		if mb.pressed and expanded and _look.radar_close_rect(self).has_point(mb.position):
			_dragging = false
			close_requested.emit()
			return
		if mb.pressed:
			if mb.double_click:
				_dragging = false
				if expanded:
					close_requested.emit()
				else:
					expand_requested.emit()
				return
			_dragging = not expanded or _map_rect().has_point(mb.position)
			_drag_moved = false
			_drag_start = mb.position
			_drag_last = mb.position
		else:



			if expanded and _dragging and not _drag_moved\
			and _map_rect().has_point(mb.position):
				_focus_world(_map_to_world(mb.position))
			_dragging = false
		return
	if event is InputEventMouseMotion:
		accept_event()
		if expanded:
			var on_close: = _look.radar_close_rect(self).has_point(
				(event as InputEventMouseMotion).position)
			if on_close != close_hot:
				close_hot = on_close
				mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if on_close\
				else Control.CURSOR_ARROW
				if not _layers.is_empty():
					_layers[Layer.BEZEL].queue_redraw()
		if not _dragging or not expanded:
			return
		var mm: = event as InputEventMouseMotion
		if mm.position.distance_to(_drag_start) >= DRAG_START:
			_drag_moved = true
		if _drag_moved:
			var scale: = _pixel_scale().max(Vector2.ONE * 0.001)
			_view_center -= (mm.position - _drag_last) / scale
			_clamp_view()
		_drag_last = mm.position
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if not expanded:
			return
		accept_event()
		if expanded and event.keycode == KEY_ESCAPE:
			close_requested.emit()


func _unhandled_key_input(event: InputEvent) -> void :
	if not expanded or not is_visible_in_tree() or not (event is InputEventKey):
		return
	if event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close_requested.emit()


func _zoom_at(screen: Vector2, factor: float) -> void :
	if not _map_rect().has_point(screen):
		return
	var before: = _map_to_world(screen)
	_view_zoom = clampf(_view_zoom * factor, ZOOM_MIN, ZOOM_MAX)
	var scale: = _pixel_scale().max(Vector2.ONE * 0.001)
	_view_center = before - (screen - _map_rect().get_center()) / scale
	_clamp_view()


func _focus_world(at: Vector2) -> void :



	var lim: = maxf(_half - 1.0, 0.0)
	at = Vector2(clampf(at.x, - lim, lim), clampf(at.y, - lim, lim))
	if game != null and game.has_method("look_at_ground"):
		game.call("look_at_ground", Vector3(at.x, 0.0, at.y))






func _steer_input(event: InputEvent) -> void :
	if event is InputEventMouseButton:
		accept_event()
		var mb: = event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT:
			return
		if mb.pressed:


			if mb.double_click and not expand_requested.get_connections().is_empty():
				_dragging = false
				expand_requested.emit()
				return
			_dragging = _on_glass(mb.position)
			if _dragging:
				_focus_world(_map_to_world(mb.position))
		else:
			_dragging = false
		return
	if event is InputEventMouseMotion:
		accept_event()
		if _dragging:
			_focus_world(_map_to_world((event as InputEventMouseMotion).position))


func _on_glass(p: Vector2) -> bool:
	var map: = _map_rect()
	if not _look.radar_round(self):
		return map.has_point(p)
	return p.distance_to(map.get_center()) <= map.size.x * 0.5
