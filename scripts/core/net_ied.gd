class_name NetIed
extends NetPart

















const KIND_STATE: = 71
const EVERY_MS: = 1000

const GONE_AFTER: = 0.25
const FIELD: = preload("res://scripts/weapons/ied_field.gd")
const IED: = preload("res://scripts/weapons/ied.gd")
const MARKS: = preload("res://scripts/ui/ied_marks.gd")

static var test_on: = UserArgs.args.has("--nettest-ied")

var _sent_at: = -1000000
var _sent_stamp: = -1
var _sent_any: = false

var _t_states: = 0


var _st: = 0
var _st_t: = 0.0
var _st_said: = PackedStringArray()
var _st_mine: = 0
var _st_his: = 0
var _st_staked: = 0
var _st_shot: = false

var _j_seen: = {}
var _j_sent: = false
var _j_his_ms: = 0
var _j_marks_ok: = true
var _j_marks_n: = 0

var _j_staked: = 0

var _j_stake_sent: = false
var _j_live_ms: = 0


func kinds() -> Array[int]:
	return [KIND_STATE]


func reset_host() -> void :
	_sent_at = -1000000
	_sent_stamp = -1
	_sent_any = false


func reset_client() -> void :
	_t_states = 0


func host_pack(b: StreamPeerBuffer) -> int:
	var f = FIELD.of(game)
	var empty: bool = f == null or (f.bombs.is_empty() and f.pending.is_empty())
	if empty and not _sent_any:
		return 0
	var stamp: int = f.stamp if f != null else -1
	var now: = Time.get_ticks_msec()
	var changed: = stamp != _sent_stamp
	if not changed and (empty or now - _sent_at < EVERY_MS):
		return 0
	_sent_at = now
	_sent_stamp = stamp
	_sent_any = not empty
	b.put_u32(0)
	b.put_u8(KIND_STATE)
	pack(f, b)
	return 1



static func pack(f, b: StreamPeerBuffer) -> void :
	if f == null:
		b.put_u16(0)
		b.put_u16(0)
		return
	b.put_u16(f.bombs.size())
	for id in f.bombs:
		var bi: Ied = f.bombs[id]
		var at: = bi.global_position_or_at()
		b.put_u32(int(id))
		b.put_u8(clampi(bi.team, 0, 255))
		b.put_u8(clampi(bi.look, 0, 255))
		b.put_u8(clampi(bi.spotted, 0, 255))
		b.put_float(at.x)
		b.put_float(at.y)
		b.put_float(at.z)
		b.put_float(bi.wire_to.x)
		b.put_float(bi.wire_to.z)
		b.put_float(bi.yaw)
	b.put_u16(f.pending.size())
	for id in f.pending:
		var e: Dictionary = f.pending[id]
		b.put_u32(int(id))
		b.put_u8(clampi(int(e.team), 0, 255))
		b.put_u8(clampi(int(e.look), 0, 255))
		b.put_float((e.at as Vector3).x)
		b.put_float((e.at as Vector3).y)
		b.put_float((e.at as Vector3).z)
		b.put_float((e.to as Vector3).x)
		b.put_float((e.to as Vector3).z)
		b.put_float(float(e.yaw))
		b.put_32((e.cell as Vector2i).x)
		b.put_32((e.cell as Vector2i).y)


func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != KIND_STATE:
		return
	var f = FIELD.of(game, true)
	var nb: = b.get_u16()
	var keep: = {}
	for _i in nb:
		var id: = int(b.get_u32())
		var team: = b.get_u8()
		var look: = b.get_u8()
		var spotted: = b.get_u8()
		var at: = Vector3(b.get_float(), b.get_float(), b.get_float())
		var to: = Vector3(b.get_float(), at.y, b.get_float())
		var yaw: = b.get_float()
		keep[id] = true
		if f == null:
			continue
		var bi: Ied = f.bombs.get(id)
		if bi == null or not is_instance_valid(bi):
			bi = IED.new()
			bi.puppet = true
			bi.setup(game, id, team, at, look, yaw, to)
			f.add_child(bi)
			f.bombs[id] = bi
		bi.spotted = spotted
	var np: = b.get_u16()
	var pend: = {}
	for _i in np:
		var pid: = int(b.get_u32())
		var pteam: = b.get_u8()
		var plook: = b.get_u8()
		var pat: = Vector3(b.get_float(), b.get_float(), b.get_float())
		var pto: = Vector3(b.get_float(), pat.y, b.get_float())
		var pyaw: = b.get_float()
		var cell: = Vector2i(b.get_32(), b.get_32())
		pend[pid] = {"team": pteam, "at": pat, "to": pto, "look": plook, "yaw": pyaw, "cell": cell}
	if f == null:
		return
	f.pending = pend
	FIELD.busy = not f.bombs.is_empty() or not pend.is_empty() or nb > 0
	var gone: Array = []
	for id in f.bombs:
		if not keep.has(id):
			gone.append(id)
	for id in gone:
		var bi: Ied = f.bombs[id]
		f.bombs.erase(id)
		if is_instance_valid(bi):
			bi.blown = true
			game.get_tree().create_timer(GONE_AFTER, false).timeout.connect( func() -> void :
				if is_instance_valid(bi):
					bi.queue_free())
	f.stamp += 1
	_t_states += 1

	if game.get("command") != null and game.command != null:
		for id in f.bombs:
			if (f.bombs[id] as Ied).team == int(game.player_team):
				MARKS.ensure(game.command)
				break




func host_physics(delta: float) -> void :

	if not test_on or game == null or game.get("arena") == null or not ng.is_live():
		return
	_st_t += delta
	match _st:
		0:
			if _st_t < 5.0:
				return

			var mine: = _spot(0, 42.0, -22.0)
			var b0: Ied = FIELD.plant_now(game, 0, mine, mine + game._inward(0).rotated(Vector3.UP, PI * 0.5) * 4.0, 
				IedLooks.Look.BIN, 0.4)
			_st_mine = b0.id if b0 != null else 0

			var his: = int(game.player_team) if not bool(game.cfg.versus) else 1
			var t_his: = _spot(his, 46.0, 22.0)
			var b1: Ied = FIELD.plant_now(game, his, t_his, t_his + game._inward(his).rotated(Vector3.UP, PI * 0.5) * 5.0, 
				IedLooks.Look.BAGS, -0.7)
			_st_his = b1.id if b1 != null else 0
			var s_at: = _spot(his, 64.0, 0.0)
			_st_staked = FIELD.stake(game, his, s_at, s_at + game._inward(his).rotated(Vector3.UP, PI * 0.5) * 3.0, 
				IedLooks.Look.TYRES, 1.1)
			if _st_mine == 0 or _st_his == 0:
				_st_said.append("no IED could be put down (%d, %d)" % [_st_mine, _st_his])
				_st = 9
				return
			print("[nettest] host: IEDs #%d (side 0), #%d (side %d) planted, #%d staked" % [_st_mine, _st_his, his, 
				_st_staked])
			_st = 1
			_st_t = 0.0
		1:

			if _st_t < 8.0:
				return
			var f = FIELD.of(game)
			if f != null and f.bombs.has(_st_mine):
				var c: Vector3 = (f.bombs[_st_mine] as Ied).centre()
				FIELD.round_through(game, c + Vector3(-12.0, 1.2, -3.0), c + Vector3(1.0, -0.2, 0.2))
				_st_shot = true
			_st = 2
			_st_t = 0.0
		2:


			var f2 = FIELD.of(game)
			var his_gone: bool = f2 == null or not f2.bombs.has(_st_his)
			if his_gone or _st_t > 30.0:
				_st = 5
				return
			if not bool(game.cfg.versus) and _st_t > 10.0:
				FIELD.detonate(game, _st_his, int((f2.bombs[_st_his] as Ied).team))


func _spot(team: int, out: float, lateral: = 0.0) -> Vector3:
	var inward: Vector3 = game._inward(team)
	var p: Vector3 = game._home(team) + inward * out + Vector3( - inward.z, 0.0, inward.x) * lateral
	var f = FIELD
	for k in 24:
		var q: = p + Vector3(cos(float(k) * 2.4), 0.0, sin(float(k) * 2.4)) * float(k) * 1.5
		if f.place_error(game, q, q + Vector3(3.0, 0.0, 0.0), team) == "":
			return q
	return p


func client_physics(_rt: int) -> void :
	if not test_on or game == null:
		return
	var f = FIELD.of(game)
	if f == null:
		return
	var me: = int(game.player_team)
	for id in f.bombs:
		var bi: Ied = f.bombs[id]
		var e: Dictionary = _j_seen.get(id, {"team": bi.team, "look": bi.look, "at": bi.global_position_or_at(), 
			"gone": false})
		_j_seen[id] = e

		if bool(game.cfg.versus) and bi.team == me and not _j_sent and game.command != null:
			if _j_his_ms == 0:
				_j_his_ms = Time.get_ticks_msec()
			elif Time.get_ticks_msec() - _j_his_ms > 9000:
				_j_sent = true
				game.command.detonate_ied(int(id))
				print("[nettest] joiner: DETONATE pressed on his IED #%d" % int(id))
	for id in _j_seen:
		if not f.bombs.has(id):
			(_j_seen[id] as Dictionary).gone = true

	if _j_live_ms == 0:
		_j_live_ms = Time.get_ticks_msec()
	if not _j_stake_sent and Time.get_ticks_msec() - _j_live_ms > 6000 and game.command != null:
		var inward: Vector3 = game._inward(me)
		var base: Vector3 = game._home(me) + inward * 80.0 + Vector3( - inward.z, 0.0, inward.x) * -26.0
		for k in 24:
			var at: = base + Vector3(cos(float(k) * 2.4), 0.0, sin(float(k) * 2.4)) * float(k) * 1.5
			var to: = at + Vector3( - inward.z, 0.0, inward.x) * 4.0
			if FIELD.place_error(game, at, to, me) == "":
				game.command._net_send("stake_ied", [at, to, IedLooks.Look.BOXES, 0.5])
				_j_stake_sent = true
				print("[nettest] joiner: an IED staked off his own press at %v" % at)
				break
	var mine_staked: = 0
	for pid in f.pending:
		if int(f.pending[pid].team) == me:
			mine_staked += 1
	_j_staked = maxi(_j_staked, mine_staked)

	var ours: Array = MARKS.ours(game, me)
	_j_marks_n = maxi(_j_marks_n, ours.size())
	for id in ours:
		var bi2 = f.bombs.get(id)
		if bi2 != null and (bi2 as Ied).team != me:
			_j_marks_ok = false


func test_report(r: Dictionary) -> void :
	if not test_on or not Net.is_client():
		return
	var seen: = {}
	for id in _j_seen:
		var e: Dictionary = _j_seen[id]
		seen[str(id)] = [int(e.team), int(e.look), (e.at as Vector3).x, (e.at as Vector3).z, bool(e.gone)]
	r["ied"] = {"stake_sent": _j_stake_sent, "seen": seen, "staked": _j_staked, "sent": _j_sent, "states": _t_states, "marks_ok": _j_marks_ok, 
		"marks_n": _j_marks_n, "me": int(game.player_team)}


func test_finish(last: Dictionary) -> int:
	if not test_on:
		return 0
	var fails: = 0
	for s in _st_said:
		fails += ng._test_check(false, "IED: " + s)
	if not _st_said.is_empty():
		return fails
	if _st < 5:
		print("[nettest] SKIP  IED: the stage did not finish (step %d) -- a longer --nettest=" % _st)
		return 0
	var tr: Dictionary = last.get("ied", {})
	var seen: Dictionary = tr.get("seen", {})
	var f = FIELD.of(game)
	var host_mine: = _st_mine
	var host_his: = _st_his
	var drawn: = 0
	for id in [host_mine, host_his]:
		var e: Array = seen.get(str(id), [])
		if e.size() >= 5:
			drawn += 1
	fails += ng._test_check(drawn == 2, "IED: the joiner drew both planted bombs (%d of 2)" % drawn)
	var mine_e: Array = seen.get(str(host_mine), [])
	var his_e: Array = seen.get(str(host_his), [])
	fails += ng._test_check(mine_e.size() >= 5 and int(mine_e[1]) == IedLooks.Look.BIN and his_e.size() >= 5
		and int(his_e[1]) == IedLooks.Look.BAGS, 
		"IED: ...each in its look (a bin, bin bags)")
	fails += ng._test_check(int(tr.get("staked", 0)) >= (1 if _st_staked > 0 else 0), 
		"IED: his staked one is on his screen as staked (%d)" % int(tr.get("staked", 0)))
	var shot_gone: = mine_e.size() >= 5 and bool(mine_e[4])
	var host_round: = int(f.blown_n.get("round", 0)) if f != null else 0
	fails += ng._test_check(_st_shot and host_round >= 1 and shot_gone, 
		"IED: the one shot on the host went up there (%d) and is gone from his map (%s)" % [host_round, str(shot_gone)])
	var his_gone: = his_e.size() >= 5 and bool(his_e[4])
	var det: = int(f.blown_n.get("detonator", 0)) if f != null else 0
	if bool(game.cfg.versus):
		fails += ng._test_check(bool(tr.get("sent", false)) and det >= 1 and his_gone, 
			"IED: his DETONATE carried out on the host (sent %s, blown %d, gone %s)" % [str(tr.get("sent", false)), 
				det, str(his_gone)])
	else:
		fails += ng._test_check(det >= 1 and his_gone, "IED: his side's blown on the host, gone from his map")

	var his_side: = int(tr.get("me", 0))
	var by: = int(f.staked_by.get(his_side, 0)) if f != null else 0
	if Game.faction_of(his_side) == Faction.Kind.REBELS:
		fails += ng._test_check(bool(tr.get("stake_sent", false)) and by >= 2, 
			"IED: his own stake carried out on the host (sent %s, side %d staked %d there)" % [
				str(tr.get("stake_sent", false)), his_side, by])
	else:
		print("[nettest] SKIP  IED: his own stake -- his side is not the REBELS here, the card is not his")
	fails += ng._test_check(bool(tr.get("marks_ok", false)) and int(tr.get("marks_n", 0)) >= 1, 
		"IED: his marks stand on his side's bombs only (%d at most)" % int(tr.get("marks_n", 0)))
	return fails
