class_name NetQuietTest
extends RefCounted





















static var on: = UserArgs.args.has("--nettest-quiet")
const STAGE: = 3.0
const SQUADS: = 3
const FIRST: = 10.0
const HOP: = 12.0

const BIG_M: = 1.5


const STALL_S: = 0.25
const SAMPLE: = 0.25
const GRACE: = 1.2

const ZOOM: = 60.0

static var _tick_us: = 0
static var _stalls: = 0

static var _stage_t: = 0.0
static var _staged: = false
static var _sample_t: = 0.0
static var _pos: = {}
static var _big_strided: = 0
static var _big_awake: = 0
static var _most: = 0
static var _woke: = 0
static var _late: = 0
static var _late_note: = ""
static var _views: = 0

static var _under: = {}

static var _was: = {}

static var _t: = 0.0
static var _hop_t: = 0.0
static var _hops: = 0
static var _cam_local: = Vector2.INF
static var _cam_front: = Vector2.INF



static func host_tick(game: Node, delta: float) -> void :
	_note_stall("host")
	var c = game.get("campaign")
	if c == null or c.live < 0 or c.onemap == null or c.onemap.quiet == null or game.net_game.campaign_part == null:
		return
	if not _staged:
		_stage_t += delta
		if _stage_t >= STAGE:
			_staged = true
			_stage(c)
	_note_moves(game)
	_sample_t -= delta
	if _sample_t > 0.0:
		return
	_sample_t = SAMPLE
	var views: Array = game.net_game.campaign_part.peer_views()
	_most = maxi(_most, int(c.onemap.quiet.quiet_men))
	var now: = float(Time.get_ticks_msec()) * 0.001
	var spots: Array = []
	for v in views:
		var l: Vector3 = c.front.local_of(c.built, v.at)
		spots.append([Vector2(l.x, l.z), float(v.r)])
	if not spots.is_empty():
		_views += 1
	var strided: = {}
	var under: = {}
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var id: int = s.get_instance_id()
		var p: = Vector2(s.global_position.x, s.global_position.z)
		var seen: = false
		for e in spots:
			if p.distance_to(e[0]) <= float(e[1]):
				seen = true
				break
		if s.lod_stride > 1:
			strided[id] = true
			if seen:
				var t0: = float(_under.get(id, now))
				under[id] = t0
				if now - t0 > GRACE:
					_late += 1
					if _late_note == "":
						_late_note = "%s %.1f s" % [s.name, now - t0]
		elif seen and _was.has(id):
			_woke += 1
	_under = under
	_was = strided


static func _note_stall(who: String) -> void :
	var now: = Time.get_ticks_usec()
	if _tick_us > 0:
		var gap: = float(now - _tick_us) * 1e-06
		if gap > STALL_S:
			_stalls += 1
			if _stalls <= 20:
				print("[nettest] %s: stall %.2f s between two ticks" % [who, gap])
	_tick_us = now



static func _stage(c) -> void :
	c._sync()
	var d: int = CampaignBook.i().def_for_role(CampaignUnit.Kind.RIFLES)
	for side in 2:
		var sgn: = -1.0 if side == 0 else 1.0
		for k in SQUADS:
			c.war.add_unit_def(side, d, c.war.front.depots[side] + Vector2(float(k - 1) * 60.0, sgn * 100.0))
	print("[nettest] host: THE QUIET UNITS: %d rifle squads put down at each railhead" % SQUADS)



static func _note_moves(game: Node) -> void :
	for s in game.soldiers:
		if not is_instance_valid(s) or s.dead:
			continue
		var id: int = s.get_instance_id()
		var p: Vector3 = s.global_position
		var last = _pos.get(id)
		_pos[id] = p
		if last == null or p.distance_to(last) <= BIG_M:
			continue
		var was: bool = s.lod_stride > 1 or s._lod_k > 1
		if was:
			_big_strided += 1
		else:
			_big_awake += 1
		if s.carrier == null and _big_strided + _big_awake <= 60:
			print("[nettest] host: %s moved %.2f m in a tick: stride %d, k %d, mask %d, at %s" % [s.name, p.distance_to(last), 
				s.lod_stride, s._lod_k, NetSoldier.mask_of(s), str(Vector2(p.x, p.z).round())])



static func client_tick(game: Node, delta: float) -> void :
	_note_stall("child")
	var c = game.get("campaign")
	if c == null or c.live < 0 or game.get("_cam_pivot") == null:
		return
	_t += delta
	if _t < FIRST:
		return
	_hop_t -= delta
	if _hop_t > 0.0:
		return
	_hop_t = HOP
	var cam: Vector3 = game._cam_pivot.position
	var best = null
	var best_d: = -1.0
	for s in game.soldiers:
		if is_instance_valid(s) and not s.dead and s.carrier == null:
			var d: float = Vector2(s.global_position.x - cam.x, s.global_position.z - cam.z).length()
			if d > best_d:
				best_d = d
				best = s
	if best == null:
		return
	game._cam_pivot.position = Vector3(best.global_position.x, cam.y, best.global_position.z)
	game._zoom_to = ZOOM
	game._cam_zoom = ZOOM
	game._apply_camera()
	_hops += 1
	_cam_local = Vector2(game._cam_pivot.position.x, game._cam_pivot.position.z)
	_cam_front = c.camera_front()
	print("[nettest] child: THE QUIET UNITS: camera %d down over %s, %.0f m from where it was" % [_hops, best.name, best_d])


static func report(_game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	if _cam_local != Vector2.INF:
		r["quiet"] = {"hops": _hops, "lx": _cam_local.x, "lz": _cam_local.y, "fx": _cam_front.x, "fz": _cam_front.y}



static func finish(game: Node, last: Dictionary) -> int:
	if not on:
		return 0
	var c = game.get("campaign")
	if c == null or c.onemap == null or c.onemap.quiet == null:
		print("[nettest] SKIP  THE QUIET UNITS: none on the host (not ONE MAP)")
		return 0
	if not QuietUnits.on:
		print("[nettest] SKIP  THE QUIET UNITS: the switch is off on the host")
		return 0
	var j: Dictionary = last.get("quiet", {})
	var back: = Vector2.INF
	if not j.is_empty():
		var l: Vector3 = c.front.local_of(c.built, Vector2(float(j.fx), float(j.fz)))
		back = Vector2(l.x, l.z)
	var off: float = back.distance_to(Vector2(float(j.get("lx", 0.0)), float(j.get("lz", 0.0)))) if back != Vector2.INF else INF
	var lines: = [
		[_most > 0, "the host had men strided: %d at most (%s)" % [_most, c.onemap.quiet.summary()]], 
		[int(j.get("hops", 0)) >= 2 and _views > 0, "the joiner's camera came down on the far side of the war %d times, %d looks read it on the host" % [int(j.get("hops", 0)), _views]], 
		[off < 1.0, "the host puts the joiner's camera where the joiner has it: %.2f m off" % off], 
		[_woke > 0, "men strided on the host woke under the joiner's screen: %d" % _woke], 
		[_late == 0, "no man stayed strided under the joiner's screen past %.1f s: %d samples%s" % [GRACE, _late, (" (first: %s)" % _late_note) if _late > 0 else ""]], 
		[_big_strided == 0, "no strided man moved over %.1f m in a tick on the host: %d (men on every tick who did: %d)" % [BIG_M, _big_strided, _big_awake]], 
	]
	var fails: = 0
	for e in lines:
		print("[nettest] %s  THE QUIET UNITS: %s" % ["PASS" if bool(e[0]) else "FAIL", String(e[1])])
		if not bool(e[0]):
			fails += 1
	return fails
