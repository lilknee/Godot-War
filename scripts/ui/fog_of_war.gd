class_name FogOfWar
extends Node3D
























const FRONT_KEY: = preload("res://scripts/logistics/front_key_points.gd")

const SCOUT_DRONE: = preload("res://scripts/weapons/scout_drone.gd")


const MEMORY: = 22.0
const MARK_R: = 0.85
static var MARK_COL: = Color(0.95, 0.42, 0.34)



const TICK: = 0.12

var game: Node = null
var team: = 0




var show_markers: = true


var _marks: = {}





var _down_seen: = {}



const SEEN_HOLD: = 3.0
static var hold_on: bool = not UserArgs.args.has("--nofoghold")

var _hull_at: = {}



const FRONT_SIGHT: = preload("res://scripts/modes/front_line_sight.gd")
const FOG_WORKS: = preload("res://scripts/ui/fog_works.gd")




var _front = null
var _front_now: = {}









const SPOT_MAN: = 80.0
const SPOT_BIG: = 120.0
const SPOT_HULL: = 130.0
const SPOT_HELI: = 240.0
const KEEP_K: = 2.0
const RANGE_HOLD: = 8.0
const RANGE_EVERY: = 0.25
static var range_on: bool = not UserArgs.args.has("--nofogrange")

var _spotted: = {}
var _range_t: = 0.0
var _near_buf: Array = []
var range_passes: = 0
var _t: = 0.0
var _mark_mesh: SphereMesh
var _mark_mat: StandardMaterial3D


func setup(g: Node, for_team: int) -> void :
	game = g
	team = for_team

	_mark_mesh = SphereMesh.new()
	_mark_mesh.radius = MARK_R
	_mark_mesh.height = MARK_R * 2.0
	_mark_mesh.radial_segments = 10
	_mark_mesh.rings = 5

	_mark_mat = StandardMaterial3D.new()
	_mark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mark_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mark_mat.albedo_color = MARK_COL
	_mark_mat.cull_mode = BaseMaterial3D.CULL_DISABLED


func _process(delta: float) -> void :
	if game == null:
		return
	_t += delta
	if _t < TICK:
		_fade(delta)
		return
	_t = 0.0
	_apply()
	_fade(delta)






func _visible_now() -> Dictionary:
	var seen: = {}
	for s in game.soldiers:

		if s.team != team or s.dead or s.downed or s.surrendered:
			continue
		var b = s.brain
		if b == null or not is_instance_valid(b):
			continue
		for id in b.contacts:
			var c = b.contacts[id]
			if c.visible and c.enemy != null and is_instance_valid(c.enemy):
				seen[id] = c.enemy


		if fire_eyes and s.aiming:
			var bt = b.get(&"_target")
			if bt != null and is_instance_valid(bt) and not bt.dead and bt.team != team:
				seen[bt.get_instance_id()] = bt




	if target_eyes:
		for v in game.vehicles:
			if not is_instance_valid(v) or v.team != team or v.dead:
				continue
			var t = v.get(&"_target")
			if t != null and is_instance_valid(t) and not t.dead:
				seen[t.get_instance_id()] = t
			var h = v.get(&"heli")
			if h != null and h.target_man != null and is_instance_valid(h.target_man) and not h.target_man.dead:
				seen[h.target_man.get_instance_id()] = h.target_man


			if fire_eyes:
				for hk in [&"_auto_hull", &"attack_hull", &"_ifv_hull"]:
					var hh = v.get(hk)
					if hh != null and is_instance_valid(hh) and hh.team != team:
						seen[hh.get_instance_id()] = hh
				if h != null and h.target_hull != null and is_instance_valid(h.target_hull):
					seen[h.target_hull.get_instance_id()] = h.target_hull

	if PrisonerIntel.live_reveal(team):
		for list in [game.soldiers, game.vehicles]:
			for u in list:
				if not is_instance_valid(u) or u.team == team or u.dead:
					continue
				if u is Soldier and (u.below or u.retired):
					continue
				if PrisonerIntel.revealed(team, u.global_position):
					seen[u.get_instance_id()] = u


	if FRONT_KEY.any(team):
		for list in [game.soldiers, game.vehicles]:
			for u in list:
				if not is_instance_valid(u) or u.team == team or u.dead:
					continue
				if u is Soldier and (u.below or u.retired):
					continue
				if FRONT_KEY.sees(team, u.global_position):
					seen[u.get_instance_id()] = u
	return seen





static func engages(v, side: int) -> bool:
	for k in [&"_target", &"_mg_target", &"attack_man", &"_auto_hull", &"attack_hull", &"_ifv_hull"]:
		var t = v.get(k)
		if t != null and is_instance_valid(t) and int(t.team) == side:
			return true
	var h = v.get(&"heli")
	if h != null:
		if h.target_man != null and is_instance_valid(h.target_man) and int(h.target_man.team) == side:
			return true
		if h.target_hull != null and is_instance_valid(h.target_hull) and int(h.target_hull.team) == side:
			return true
	return false






const EXPLORED_SHOW: = 0.5


func _apply() -> void :






	var sh = game.get("shroud")
	if sh != null and is_instance_valid(sh):

		if sh.black:

			FOG_WORKS.show_all()
			var t0: = Time.get_ticks_usec()
			_apply_black(sh)
			BlackFog.note_us(&"fog", Time.get_ticks_usec() - t0)
			return
		_apply_explored(sh)
		return
	var seen: = _visible_now()
	var now: = float(Time.get_ticks_msec()) * 0.001

	_front_pass()

	if range_on and now - _range_t >= RANGE_EVERY:
		_range_t = now
		var pt: int = game._prof_begin() if game.has_method(&"_prof_begin") else 0
		_range_pass(now, seen)
		if game.has_method(&"_prof_end"):
			game._prof_end(&"fog_range", pt)

	for s in game.soldiers:
		if s.team == team or not is_instance_valid(s):
			continue
		var id: int = s.get_instance_id()
		var vis: bool = seen.has(id) or _front_now.has(id)\
		or (range_on and now - float(_spotted.get(id, - INF)) <= RANGE_HOLD)
		if Royale.on and RoyalePact.truce_with(team) == s.team:
			vis = true












		if s.dead or s.downed:
			if vis or _marks.has(id):
				_down_seen[id] = true


				if _marks.has(id):
					_kill_marker(_marks[id])
					_marks.erase(id)
			_show_man(s, _down_seen.has(id))
			continue



		_down_seen.erase(id)




		var held: bool = not vis and hold_on and _marks.has(id) and now - float(_marks[id].time) <= SEEN_HOLD
		_show_man(s, vis or held)
		if vis:

			var m = _marks.get(id)
			if m == null:
				m = {"pos": s.global_position, "time": now, "node": null}
				_marks[id] = m
			m.pos = s.global_position
			m.time = now
			_kill_marker(m)
		elif _marks.has(id) and show_markers and not held:
			_show_marker(_marks[id])










	for v in game.vehicles:
		if not is_instance_valid(v) or v.team == team:
			continue
		var vid: int = v.get_instance_id()




		var seen_now: bool = _front_now.has(vid) or seen.has(vid) or _hull_seen(v)\
		or (fire_eyes and (float(game.get("sim_time")) - float(v.seen_t(team)) <= SEEN_HOLD or engages(v, team)))\
		or (range_on and now - float(_spotted.get(vid, - INF)) <= RANGE_HOLD)
		if v.dead:



			if seen_now or fire_eyes:
				_down_seen[vid] = true
			_hull_at.erase(vid)
			v.visible = _down_seen.has(vid)
			continue

		if seen_now:
			_hull_at[vid] = now
		elif hold_on and _hull_at.has(vid):
			if now - float(_hull_at[vid]) <= SEEN_HOLD:
				seen_now = true
			else:
				_hull_at.erase(vid)
		v.visible = seen_now





func _range_pass(now: float, seen: Dictionary) -> void :
	range_passes += 1
	var ours: Array = []
	for v in game.vehicles:
		if is_instance_valid(v) and v.team == team and not v.dead:

			var r: float = SPOT_HELI if v.get("heli") != null else SPOT_HULL * FogEyes.SKIRMISH_BALANCE.sight_k(v)
			ours.append([v.global_position, r])

	for d in SCOUT_DRONE.eyes_of(team):
		var dp: Vector3 = d.global_position
		ours.append([Vector3(dp.x, dp.y - SCOUT_DRONE.ALT, dp.z), float(d.sight_r)])
	for list in [game.soldiers, game.vehicles]:
		for u in list:
			if not is_instance_valid(u) or u.team == team or u.dead:
				continue
			var hull: bool = u is Vehicle
			if not hull and (u.below or u.get("concealed") == true or u.retired):
				continue
			var id: int = u.get_instance_id()
			var k: float = KEEP_K if now - float(_spotted.get(id, - INF)) <= RANGE_HOLD else 1.0
			if seen.has(id) or _in_reach(u.global_position, SPOT_BIG if hull else SPOT_MAN, k, ours):
				_spotted[id] = now
	if _spotted.size() > 400:
		for id in _spotted.keys():
			if now - float(_spotted[id]) > RANGE_HOLD * 2.0:
				_spotted.erase(id)




func _in_reach(at: Vector3, man_r: float, k: float, ours: Array) -> bool:
	var r: = man_r * k
	if game.has_method("friends_near_into"):
		game.friends_near_into(team, at, r, _near_buf)
		var r2: = r * r
		for f in _near_buf:
			if is_instance_valid(f) and not f.dead and not f.downed and not f.surrendered\
			and f.global_position.distance_squared_to(at) <= r2:
				return true
	for o: Array in ours:
		var rr: float = float(o[1]) * k
		if (o[0] as Vector3).distance_squared_to(at) <= rr * rr:
			return true
	return false







func _front_pass() -> void :
	var c = game.get("campaign")
	if not FRONT_SIGHT.enabled or c == null or not is_instance_valid(c) or not c.fog or c.live < 0:
		if not _front_now.is_empty():
			_front_now = {}
		return
	if _front == null:
		_front = FRONT_SIGHT.new(team)
	if not _front.from_snap(c):
		return
	var o: Vector2 = c.front.centre_of(c.live)
	var was: = _front_now
	var now: = {}
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team == team or s.below:
			continue
		var p: Vector3 = s.global_position
		var id: int = s.get_instance_id()
		if _front.covers(Vector2(p.x + o.x, p.z + o.y), FRONT_SIGHT.KEEP if was.has(id) else FRONT_SIGHT.BAND):
			now[id] = true
	for v in game.vehicles:
		if not is_instance_valid(v) or v.team == team:
			continue
		var p: Vector3 = v.global_position
		var vid: int = v.get_instance_id()
		if _front.covers(Vector2(p.x + o.x, p.z + o.y), FRONT_SIGHT.KEEP if was.has(vid) else FRONT_SIGHT.BAND):
			now[vid] = true
	_front_now = now





















static var grey_eyes: bool = not UserArgs.args.has("--oldgreyeyes")

var _grey_at: = {}

static var grey_drawn: = 0



func _shot_now(into: Dictionary) -> void :
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != team or s.dead or s.downed or s.surrendered or not s.aiming:
			continue
		var b = s.brain
		if b == null or not is_instance_valid(b):
			continue
		var bt = b.get(&"_target")
		if bt != null and is_instance_valid(bt) and not bt.dead and bt.team != team:
			into[bt.get_instance_id()] = true
	for v in game.vehicles:
		if not is_instance_valid(v) or v.team != team or v.dead:
			continue
		for k in [&"_target", &"_mg_target", &"attack_man", &"_auto_hull", &"attack_hull", &"_ifv_hull"]:
			var t = v.get(k)
			if t != null and is_instance_valid(t) and not t.dead and int(t.team) != team:
				into[t.get_instance_id()] = true
		var h = v.get(&"heli")
		if h != null:
			if h.target_man != null and is_instance_valid(h.target_man) and not h.target_man.dead:
				into[h.target_man.get_instance_id()] = true
			if h.target_hull != null and is_instance_valid(h.target_hull):
				into[h.target_hull.get_instance_id()] = true



func _fought(u, shot: Dictionary, now: float) -> bool:
	var id: int = u.get_instance_id()
	var on: bool = shot.has(id)
	if not on and u is Vehicle and fire_eyes:
		on = float(game.get("sim_time")) - float(u.seen_t(team)) <= SEEN_HOLD or engages(u, team)
	if on:
		if not _grey_at.has(id):
			grey_drawn += 1
		_grey_at[id] = now
		return true
	if _grey_at.has(id):
		if now - float(_grey_at[id]) <= SEEN_HOLD:
			return true
		_grey_at.erase(id)
	return false


func _apply_explored(sh) -> void :

	FOG_WORKS.pass_explored(game, team, sh)
	for id in _marks.keys():
		_kill_marker(_marks[id])
	_marks.clear()





	var seen: = _visible_now()
	var tn = game.get("tunnels")
	var tf = tn.fog if tn != null and is_instance_valid(tn) else null

	var shot: = {}
	var shot_ready: = false
	var grey_now: = float(Time.get_ticks_msec()) * 0.001
	for list in [game.soldiers, game.retired, game.vehicles]:
		for u in list:
			if not is_instance_valid(u):
				continue
			if u.team == team:



				if u is Soldier:
					if u.surrendered and not u.dead and not u.retired and sh != null:
						_show_man(u, sh.explored_at(u.global_position) >= EXPLORED_SHOW)
						u.set_meta(&"fog_hid_captive", true)
					elif u.has_meta(&"fog_hid_captive"):
						u.remove_meta(&"fog_hid_captive")
						if not u.retired:
							_show_man(u, true)
				continue
			if u.get("below") == true:
				var vis: bool = seen.has(u.get_instance_id())
				if not vis and tf != null and (u.dead or u.get("downed") == true):
					vis = tf.knows(tn.cell_of(u.global_position), team)
				_show(u, vis)
				continue






			if u.get("concealed") == true:
				_show(u, seen.has(u.get_instance_id()))
				continue
			var lit: bool = sh.explored_at(u.global_position) >= EXPLORED_SHOW

			if not lit and grey_eyes and not u.dead:
				if not shot_ready:
					shot_ready = true
					_shot_now(shot)
				lit = _fought(u, shot, grey_now)
			_show(u, lit)
	if _grey_at.size() > 300:
		for gid in _grey_at.keys():
			if grey_now - float(_grey_at[gid]) > SEEN_HOLD * 2.0:
				_grey_at.erase(gid)











var _black_shown: = {}

var black_drawn: = 0
var black_least: = 1.0

var black_passes: = 0


func _apply_black(sh) -> void :
	for id in _marks.keys():
		_kill_marker(_marks[id])
	_marks.clear()
	var seen: = {}
	var seen_made: = false
	var tn = game.get("tunnels")
	var tf = tn.fog if tn != null and is_instance_valid(tn) else null
	var shown: = {}
	var drawn: = 0
	var least: = 1.0
	for list in [game.soldiers, game.retired, game.vehicles]:
		for u in list:
			if not is_instance_valid(u):
				continue
			var id: int = u.get_instance_id()
			var p: Vector3 = u.global_position
			if u.team == team:


				if u is Soldier:
					if u.surrendered and not u.dead and not u.retired:
						_show_man(u, _black_sight(id, p, sh, shown))
						u.set_meta(&"fog_hid_captive", true)
					elif u.has_meta(&"fog_hid_captive"):
						u.remove_meta(&"fog_hid_captive")
						if not u.retired:
							_show_man(u, true)
				continue

			if u.get("below") == true:
				if not seen_made:
					seen = _visible_now()
					seen_made = true
				var vb: bool = seen.has(id)
				if not vb and tf != null and (u.get("dead") == true or u.get("downed") == true):
					vb = tf.knows(tn.cell_of(p), team)
				_show(u, vb)
				continue
			var insight: = _black_sight(id, p, sh, shown)
			if u.get("dead") == true or (u is Soldier and u.retired):
				if insight:
					_down_seen[id] = true
				var keep: bool = (u is Vehicle or _down_seen.has(id)) and sh.found_at(p) >= BlackFog.BLACK_BELOW
				_show(u, keep)
				continue
			var vis: = insight

			if vis and u.get("concealed") == true:
				if not seen_made:
					seen = _visible_now()
					seen_made = true
				vis = seen.has(id)
			_show(u, vis)
			if vis:
				drawn += 1
				least = minf(least, sh.sight_at(p))
	_black_shown = shown
	black_drawn = drawn
	black_least = least
	black_passes += 1
	BlackFog.arrivals.clear()



func _black_sight(id: int, p: Vector3, sh, into: Dictionary) -> bool:
	var s: float = sh.sight_at(p)
	var on: = s >= (BlackFog.KEEP_AT if _black_shown.has(id) else BlackFog.SHOW_AT)
	if on:
		into[id] = true
	return on





static func _show_man(s, on: bool) -> void :
	s.fog_hidden = not on
	s.visible = on and (Soldier.bay_fog_old or not s.bay_hidden)



static func _show(u, on: bool) -> void :
	if u is Soldier:
		_show_man(u, on)
	else:
		u.visible = on




const HULL_SIGHT: = 60.0


static var old_hull_sight: bool = UserArgs.args.has("--oldhullsight")

const ATGM_TEAM: = preload("res://scripts/units/atgm_team.gd")

const ROOF_REACH: = preload("res://scripts/ai/roof_reach.gd")
const HELI_SIGHT: = 120.0

const HELI_EYES: = 160.0


static var target_eyes: bool = not UserArgs.args.has("--oldfogeyes")




static var fire_eyes: bool = not UserArgs.args.has("--nofireeyes")


func _hull_seen(v) -> bool:
	var at: Vector3 = v.global_position
	var reach: float = HELI_SIGHT if v.get("heli") != null else HULL_SIGHT
	for s in game.soldiers:
		if not is_instance_valid(s) or s.team != team or s.dead or s.downed or s.surrendered:
			continue
		var sr: float = float(s.cls.sight_range) + 14.0 if s.cls != null else 60.0


		if s.global_position.y >= ROOF_REACH.LOW_ROOF and s.cls != null:
			sr = float(s.cls.sight_range) * ROOF_REACH.reach_k(s) + 14.0
		var rr: float = minf(sr, reach)
		if s.global_position.distance_squared_to(at) <= rr * rr:
			return true
	for o in game.vehicles:
		if not is_instance_valid(o) or o.team != team or o.dead:
			continue




		var r: = reach
		if not old_hull_sight and v.get("heli") == null:


			var sk: float = FogEyes.SKIRMISH_BALANCE.sight_k(o)
			if o.is_tank():
				r = maxf(r, Vehicle.HULL_RANGE * sk)
			elif not o.is_soft_skin():
				r = maxf(r, Vehicle.IFV_RANGE * sk)


		var oh = o.get(&"heli") if target_eyes else null
		if oh != null:
			if oh.target_hull == v:
				return true
			r = maxf(r, HELI_EYES)
		if o.global_position.distance_squared_to(at) <= r * r:
			return true


	return ATGM_TEAM.sees_hull(v, team)




func _fade(_delta: float) -> void :
	var now: = float(Time.get_ticks_msec()) * 0.001
	for id in _marks.keys():
		var m = _marks[id]
		var age: float = now - m.time
		if age > MEMORY:
			_kill_marker(m)
			_marks.erase(id)
			continue
		if m.node == null:
			continue
		var k: = 1.0 - age / MEMORY
		m.node.scale = Vector3.ONE * maxf(k, 0.25)
		var mat: StandardMaterial3D = m.node.material_override
		mat.albedo_color = Color(MARK_COL.r, MARK_COL.g, MARK_COL.b, 0.3 + 0.45 * k)


func _show_marker(m: Dictionary) -> void :
	if m.node != null:
		return
	var mi: = MeshInstance3D.new()
	mi.mesh = _mark_mesh
	mi.material_override = _mark_mat.duplicate()
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.position = m.pos + Vector3.UP * 1.0
	add_child(mi)
	m.node = mi


func _kill_marker(m: Dictionary) -> void :
	if m.node != null:
		m.node.queue_free()
		m.node = null








func reveal_all() -> void :
	FOG_WORKS.show_all()
	for s in game.soldiers:
		if is_instance_valid(s):
			_show_man(s, true)

	for v in game.vehicles:
		if is_instance_valid(v):
			v.visible = true
	for s in game.retired:
		if is_instance_valid(s):
			_show_man(s, true)
	for id in _marks.keys():
		_kill_marker(_marks[id])
	_marks.clear()

	var tn = game.get("tunnels")
	if tn != null and is_instance_valid(tn) and tn.fog != null:
		tn.fog.reveal_all()




func reset() -> void :
	FOG_WORKS.show_all()
	for id in _marks.keys():
		_kill_marker(_marks[id])
	_marks.clear()
	_down_seen.clear()
	_grey_at.clear()
	_hull_at.clear()
	_front_now = {}
	_spotted.clear()
	_black_shown.clear()
	PrisonerIntel.clear_reveals()
	var tn = game.get("tunnels")
	if tn != null and is_instance_valid(tn) and tn.fog != null:
		tn.fog.reset()
