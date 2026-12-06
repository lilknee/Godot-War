extends RefCounted
















static var on: = UserArgs.args.has("--nettest-carrier")
static var stack_on: = UserArgs.args.has("--nettest-stack")


static var _t: = 0.0
static var _stage: = 0
static var _hull: = {}
static var _at: = {}
static var host_aboard: = {}
static var host_left: = {}
static var host_moved: = {}
static var _said: = PackedStringArray()

static var _ct: = 0.0
static var _aboard_seen: = 0
static var _chip_seen: = false
static var _asked: = false
static var _aboard_after: = -1

const STACK_FRAMES: = 240
const STACK_JUMP: = 25.0
static var _stack_frames: = 0
static var _stack_jumps: = 0
static var _stack_at: = {}



static func host_tick(game: Node, delta: float) -> void :
	var c = game.get("campaign")
	if c == null or c.war == null or c.live < 0:
		return
	_t += delta
	match _stage:
		0:
			if _t < 6.0:
				return
			var eco = c.war.system("economy")
			for side in 2:
				eco.stock[side]["supply"] = 16000.0
				eco.stock[side]["manpower"] = 400.0
				CampaignUnit.ordering_force = 0
				var why = eco.order(side, "train", {"def": "ifv"})
				CampaignUnit.ordering_force = -1
				if String(why) != "":
					_said.append("side %d's card refused: %s" % [side, String(why)])
					continue
				var q: Array = eco.queue[side]
				(q[q.size() - 1] as Dictionary).left = 0.05
			_stage = 1 if _said.is_empty() else 9
			_t = 0.0
		1:

			for u in c.war.units:
				if u.def_id() != "ifv" or u.empty():
					continue
				for v in c._hulls_of.get(u.id, []):
					if is_instance_valid(v) and not v.dead and v.bay != null:
						_hull[u.side] = v
						v.hp = 100000.0
						if v.bay.aboard() > int(host_aboard.get(u.side, 0)):
							host_aboard[u.side] = v.bay.aboard()
							_at[u.side] = v.global_position
			if _t < 16.0:
				return
			_stage = 2
			_t = 0.0
		2:
			if _t < 20.0:
				return
			for side in _hull:
				var v = _hull[side]
				if is_instance_valid(v):
					host_left[side] = v.bay.aboard()
					host_moved[side] = v.global_position.distance_to(_at.get(side, v.global_position))
			print("[nettest] host: carriers staged: aboard %s, then %s; moved %s" % [str(host_aboard), str(host_left), str(host_moved)])
			_stage = 5



static func client_tick(game: Node) -> void :
	_ct += game.get_process_delta_time()
	var own: Vehicle = null
	for v in game.vehicles:
		if is_instance_valid(v) and v.net_puppet and not v.dead and v.team == game.player_team and v.is_ifv():
			own = v
			_aboard_seen = maxi(_aboard_seen, int(v.net_aboard))
	if own == null:
		return
	if _asked:
		_aboard_after = int(own.net_aboard)
	if _aboard_seen < 9 or game.command == null:
		return
	if stack_on:
		_watch_stack(game, own)
		return
	for sq in game.squads:
		if not is_instance_valid(sq) or sq.team != game.player_team or not TroopBay.squad_aboard(sq, game):
			continue
		_chip_seen = true
		if not _asked:
			_asked = true
			game.command.dismount_squad(sq)
		break






static func _watch_stack(game: Node, own: Vehicle) -> void :
	var c = game.get("campaign")
	if c == null or c.map == null or c.map.counters == null:
		return
	var over: Vehicle = own
	for v in game.vehicles:
		if is_instance_valid(v) and v.net_puppet and not v.dead and v.team != game.player_team and v.is_ifv():
			over = v
			break
	game.look_at_ground(over.global_position)
	game._zoom_to = 420.0
	game._cam_zoom = 420.0
	game._apply_camera()
	var cts: CampaignCounters = c.map.counters
	if Engine.get_process_frames() - cts.drawn_frame > 1:
		return
	_stack_frames += 1
	var at: = cts.drawn.duplicate()
	at.merge(cts.drawn_theirs)
	var own_at: = {}
	for u in c.snap.get("units", []):
		if at.has(int(u.id)):
			own_at[int(u.id)] = c.map.to_screen(c.shown_pos(u))
	var ids: Array = at.keys()
	for i in ids.size():
		for j in range(i + 1, ids.size()):
			var d: Vector2 = (at[ids[j]] as Vector2) - (at[ids[i]] as Vector2)
			var key: Array = [ids[i], ids[j]] if ids[i] < ids[j] else [ids[j], ids[i]]
			if absf(d.x) > 40.0 or absf(d.y) > 40.0:
				_stack_at.erase(key)
				continue
			if ids[i] > ids[j]:
				d = - d
			if not own_at.has(ids[i]) or not own_at.has(ids[j]):
				continue
			var units: Vector2 = (own_at[key[1]] as Vector2) - (own_at[key[0]] as Vector2)
			var fan: Vector2 = d - units
			if _stack_at.has(key) and fan.distance_to(_stack_at[key]) > STACK_JUMP:
				_stack_jumps += 1
				print("[nettest] child: chips %s jumped: the stack's part %s -> %s, frame %d" % [str(key), str((_stack_at[key] as Vector2).round()), str(fan.round()), _stack_frames])
			_stack_at[key] = fan


static func report(game: Node, r: Dictionary) -> void :
	if not on or not Net.is_client():
		return
	r["ca_stack"] = _stack_frames
	r["ca_jumps"] = _stack_jumps
	r["ca_stacks"] = _stack_at.size()
	r["ca_team"] = game.player_team
	r["ca_aboard"] = _aboard_seen
	r["ca_chip"] = _chip_seen
	r["ca_after"] = _aboard_after



static func finish(last: Dictionary) -> int:
	if not on:
		return 0
	var fails: = 0
	for s in _said:
		print("[nettest] FAIL  the carrier's rifles: %s" % s)
		fails += 1
	if not _said.is_empty():
		return fails
	if _stage < 5:
		print("[nettest] SKIP  the carrier's rifles: the stage did not finish (step %d) -- a longer --nettest=" % _stage)
		return 0
	var team: = int(last.get("ca_team", 0))
	var ha: = int(host_aboard.get(team, 0))
	var ja: = int(last.get("ca_aboard", 0))
	var ok_a: = ha == 9 and ja == ha
	print("[nettest] %s  the joiner's side's carrier came with its rifles in it: %d there, %d on the host" % ["PASS" if ok_a else "FAIL", ja, ha])
	fails += 0 if ok_a else 1
	if stack_on:
		var sf: = int(last.get("ca_stack", 0))
		var ok_s: = sf >= STACK_FRAMES and int(last.get("ca_stacks", 0)) >= 1 and int(last.get("ca_jumps", -1)) == 0
		print("[nettest] %s  ...his map up over them: %d pairs of chips near each other, the stack's part jumped %d times in %d frames" % [
			"PASS" if ok_s else "FAIL", int(last.get("ca_stacks", 0)), int(last.get("ca_jumps", -1)), sf])
		fails += 0 if ok_s else 1
		return fails
	var ok_c: = bool(last.get("ca_chip", false))
	print("[nettest] %s  ...his squad's DISMOUNT on his card" % ("PASS" if ok_c else "FAIL"))
	fails += 0 if ok_c else 1
	var hl: = int(host_left.get(team, -1))
	var ja2: = int(last.get("ca_after", -1))
	var ok_o: = hl == 0 and ja2 == 0
	print("[nettest] %s  ...and his DISMOUNT put them out: %d left on the host, %d drawn aboard on the joiner" % ["PASS" if ok_o else "FAIL", hl, ja2])
	fails += 0 if ok_o else 1
	var hm: = float(host_moved.get(team, -1.0))
	var ok_m: = hm >= 0.0 and hm < 3.0
	print("[nettest] %s  ...the hull left standing: moved %.1f m" % ["PASS" if ok_m else "FAIL", hm])
	fails += 0 if ok_m else 1
	return fails
