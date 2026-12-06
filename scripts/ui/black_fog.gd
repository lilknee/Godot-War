class_name BlackFog
extends RefCounted























static var off: bool = UserArgs.args.has("--noblackfog")

static var forced: bool = UserArgs.args.has("--blackfog")

static var on: = false

static var log_on: bool = UserArgs.args.has("--blackfogtest")




const SHOW_AT: = 0.6
const KEEP_AT: = 0.35

const BLACK_BELOW: = 0.1



const LAYER: = 1 << 17



const LATE_PRIORITY: = 110
const OVER_PRIORITY: = 115

static var _shroud: WeakRef = null

static var _held_fx: Array = []

static var fx_hidden_n: = 0
static var fx_shown_n: = 0




static func begin(cfg) -> void :
	_held_fx.clear()
	_shroud = null
	_works_seen.clear()
	_works_hid.clear()
	net_sight.clear()
	arrivals.clear()
	on = false

	if cfg != null and int(cfg.get("mode")) != MatchConfig.Mode.CAMPAIGN:
		_pending = {}
	if off or cfg == null or bool(cfg.get("spectator")):
		return

	if forced and not Net.puppet():
		cfg.set("black_fog", true)
	on = bool(cfg.get("black_fog"))





static func attach(game) -> void :
	if not on:
		lift_orders(game)
		return
	var f = game.get("fog")
	if f == null or not is_instance_valid(f) or game.get("_noshroud") == true:
		on = false
		return
	var sh = game.get("shroud")
	lift_orders(game)
	if sh != null and is_instance_valid(sh):
		return


	if game.get("campaign") != null and not OneMapFront.on:
		on = false
		return
	var made: = FogShroud.new()
	made.name = "Shroud"
	game.add_child(made)
	made.setup(game, int(game.player_team))
	game.shroud = made
	_apply_pending(made)




static func lift_orders(game) -> void :
	var c = game.get("command") if game != null else null
	if c == null or not is_instance_valid(c):
		return
	var m = c.get("_ghost_mat")
	if m is Material:
		(m as Material).render_priority = OVER_PRIORITY if on else 0




static func view_black(game, side: int) -> void :
	var sh = game.get("shroud")
	if sh != null and is_instance_valid(sh) and sh.get_meta(&"sandbox", false):
		if side >= 0 and int(sh.team) == side:
			return
		game.shroud = null
		sh.queue_free()
		on = false
		_shroud = null
		_held_fx.clear()
		lift_orders(game)
	if side < 0 or off:
		return
	if game.get("shroud") != null and is_instance_valid(game.get("shroud")):
		return
	on = true
	var made: = FogShroud.new()
	made.name = "Shroud"
	made.set_meta(&"sandbox", true)
	game.add_child(made)
	made.setup(game, side)
	game.shroud = made
	lift_orders(game)





static func map_layer(map, ground: Node) -> void :
	var b: = CampaignMapBlack.new()
	b.setup(map)
	ground.add_child(b)



static func map_sees(map, p: Vector2) -> bool:
	if not on or map == null or map.campaign == null or shroud() == null:
		return true
	var o: Vector2 = map.campaign.front.centre_of(map.campaign.built)
	return sight_at(Vector3(p.x - o.x, 0.0, p.y - o.y)) >= KEEP_AT




static func map_filter(map, list: Array) -> Array:
	if not on or shroud() == null:
		return list
	var out: Array = []
	for e in list:
		if bool(e.get("known", false)) and not map_sees(map, e.pos):
			continue
		out.append(e)
	return out




static func save_found() -> Dictionary:
	var sh = shroud()
	if sh == null:
		return {}
	var m: int = maxi(int(sh._n) / 2, 16)
	sh.settle()
	var im: Image = (sh._img as Image).duplicate()
	im.resize(m, m, Image.INTERPOLATE_BILINEAR)
	return {"m": m, "n": int(sh._n), "cell": float(sh._cell), "team": int(sh.team), 
		"data": Marshalls.raw_to_base64(im.get_data().compress(FileAccess.COMPRESSION_ZSTD))}



static var _pending: = {}


static func load_found(d) -> void :
	_pending = d if d is Dictionary else {}




static func _apply_pending(sh) -> void :
	if _pending.is_empty() or sh == null:
		return
	var d: Dictionary = _pending
	_pending = {}
	if int(d.get("n", -1)) != int(sh._n) or absf(float(d.get("cell", 0.0)) - float(sh._cell)) > 0.001\
	or int(d.get("team", -1)) != int(sh.team):
		return
	var m: = int(d.get("m", 0))
	var raw: = Marshalls.base64_to_raw(String(d.get("data", ""))).decompress(m * m * 2, FileAccess.COMPRESSION_ZSTD)
	if m <= 0 or raw.size() != m * m * 2:
		return
	var im: = Image.create_from_data(m, m, false, Image.FORMAT_LA8, raw)
	im.resize(int(sh._n), int(sh._n), Image.INTERPOLATE_BILINEAR)
	sh.restore_found(im)



static func lift() -> void :
	for e in _held_fx:
		var n = e[0].get_ref()
		if n != null and is_instance_valid(n):
			(n as Node3D).visible = true
	_held_fx.clear()
	for id in _works_hid:
		var w = instance_from_id(id)
		if w != null and is_instance_valid(w) and w is Node3D:
			(w as Node3D).visible = true
	_works_hid.clear()
	on = false



static func bind(sh) -> void :
	_shroud = weakref(sh) if sh != null else null


static func shroud():
	if _shroud == null:
		return null
	var sh = _shroud.get_ref()
	return sh if sh != null and is_instance_valid(sh) and sh.black else null



static func fog_dark() -> float:
	for a in UserArgs.args:
		if String(a).begins_with("--blackfogdark="):
			return clampf(float(String(a).get_slice("=", 1)), 0.0, 1.0)
	return FogShroud.FOG_DARK



static func black_at(at: Vector3) -> bool:
	var sh = shroud()
	return sh != null and sh.found_at(at) < BLACK_BELOW



static func sight_at(at: Vector3) -> float:
	var sh = shroud()
	return sh.sight_at(at) if sh != null else 1.0





static func hide_fx(n: Node3D, at: Vector3, reshow: = false) -> bool:
	if not on or n == null or not black_at(at):
		return false
	n.visible = false
	fx_hidden_n += 1
	if reshow:
		_held_fx.append([weakref(n), at])
	return true




static func fx_ok(at: Vector3) -> bool:
	if not on or not black_at(at):
		return true
	fx_hidden_n += 1
	return false



static func step_fx() -> void :
	if _held_fx.is_empty():
		return
	for i in range(_held_fx.size() - 1, -1, -1):
		var n = _held_fx[i][0].get_ref()
		if n == null or not is_instance_valid(n):
			_held_fx.remove_at(i)
		elif not black_at(_held_fx[i][1]):
			(n as Node3D).visible = true
			fx_shown_n += 1
			_held_fx.remove_at(i)



static func drones_of(game, team: int) -> Array:
	var out: Array = []
	var ds = game.get("drones") if game != null else null
	if ds == null:
		return out
	for d in ds:



		if is_instance_valid(d) and d is Node3D and d.is_inside_tree() and int(d.get("team")) == team\
		and (d as Node3D).visible:
			out.append(d)
	return out






static func sightings(game, team: int) -> Array:
	var out: Array = []
	if game == null:
		return out

	if Net.puppet():
		for e in net_sight:
			if is_instance_valid(e) and not bool(e.get("dead")):
				out.append(e)
		return out
	for v in game.vehicles:
		if not is_instance_valid(v) or v.team != team or v.dead:
			continue
		for k in [&"_target", &"_mg_target", &"attack_man", &"_auto_hull", &"attack_hull", &"_ifv_hull"]:
			var t = v.get(k)
			if t != null and is_instance_valid(t) and int(t.team) != team and not bool(t.get("dead")):
				out.append(t)
		var h = v.get(&"heli")
		if h != null:
			for t in [h.get("target_man"), h.get("target_hull")]:
				if t != null and is_instance_valid(t) and int(t.team) != team and not bool(t.get("dead")):
					out.append(t)
	if not AtgmTeam.teams.is_empty():
		for v in game.vehicles:
			if is_instance_valid(v) and v.team != team and not v.dead and AtgmTeam.sees_hull(v, team):
				out.append(v)
	return out



static var net_sight: Array = []


static var arrivals: = {}






static var _works_seen: = {}
static var _works_hid: = {}


static func works_pass(game, team: int) -> void :
	var lists: Array = [game.get("towers"), game.get("bunkers"), game.get("pits"), game.get("nests")]
	var net = game.get("supply")
	if net != null:
		lists.append(net.fobs)
		lists.append(net.facilities)
	for list in lists:
		if list == null:
			continue
		for w in list:
			if not is_instance_valid(w) or not (w is Node3D) or int(w.get("team")) == team:
				continue
			var id: int = w.get_instance_id()
			if not _works_seen.has(id) and sight_at((w as Node3D).global_position) >= SHOW_AT:
				_works_seen[id] = true
			if _works_seen.has(id):
				if _works_hid.has(id):
					_works_hid.erase(id)
					(w as Node3D).visible = true
			elif (w as Node3D).visible:
				(w as Node3D).visible = false
				_works_hid[id] = true



static func reveals(team: int) -> Array:
	var out: Array = []
	if not PrisonerIntel.live_reveal(team):
		return out
	for e in PrisonerIntel.reveals:
		if int(e.team) == team:
			out.append([e.at, float(e.r)])
	return out


static var _log_ms: = 0

static var _us: = {}



static func note_us(what: StringName, us: int) -> void :
	if not log_on:
		return
	var e: Array = _us.get(what, [0, 0, 0])
	e[0] += 1
	e[1] += us
	e[2] = maxi(int(e[2]), us)
	_us[what] = e




static func log_line(game, sh) -> void :
	var now: = Time.get_ticks_msec()
	if now < _log_ms:
		return
	_log_ms = now + 3000
	var f = game.get("fog")
	var drawn: int = int(f.black_drawn) if f != null and is_instance_valid(f) else -1
	var least: float = float(f.black_least) if f != null and is_instance_valid(f) else -1.0
	var s: FogSight = sh.sight
	var times: = ""
	for k in _us:
		var e: Array = _us[k]
		times += " %s=%dx%.0fus(max %d)" % [k, int(e[0]), float(e[1]) / maxf(float(e[0]), 1.0), int(e[2])]
	_us.clear()
	print("[blackfog] t=%.1f found=%.3f discs=%d shared=%d v=%d drawn=%d least=%.2f fx_hid=%d fx_shown=%d works_hid=%d%s" % [
		float(now) * 0.001, sh.explored_fraction(), s.stamped, s.shared, s.version, drawn, least, 
		fx_hidden_n, fx_shown_n, _works_hid.size(), times])
