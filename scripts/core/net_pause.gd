class_name NetPause
extends NetPart



















enum K{STATE = 54}
const FN: = "@mp_pause"
const PER_PLAYER: = 3
const HOLD_S: = 120.0
const COUNT_S: = 3.0

const AGAIN_S: = 5.0

const EVERY_MS: = 1000

const TEST_AT_S: = 48.0

static var on: bool = not UserArgs.args.has("--nompause")
static var i: NetPause = null


var held: = false

var count_s: = -1.0

var left_s: = 0.0

var by_name: = ""

var again_s: = 0.0

var uses: = {}

var _sent_at: = -1000000
var _banner: MatchPauseBanner = null

var _said_held: = false
var _said_count: = false


var asked: = 0
var granted: = 0
var refused: = 0
var orders_refused: = 0
var holds_seen: = 0
var starts_seen: = 0

var _test_t: = 0.0
var _test_stage: = 0
var _test_pos: = {}
var test_moved: = 0.0
var test_held_s: = 0.0

var _host_t: = 0.0
var _host_stage: = 0
var host_offered: = false


func setup(n: NetGame) -> void :
	super.setup(n)
	i = self


func kinds() -> Array[int]:
	return [K.STATE]


func reset_host() -> void :
	_clear()
	uses = {}
	_sent_at = -1000000


func reset_client() -> void :
	_clear()
	uses = {}


func _clear() -> void :
	held = false
	count_s = -1.0
	left_s = 0.0
	by_name = ""
	again_s = 0.0
	_said_held = false
	_said_count = false





static func my_key() -> int:
	return int(Net.session.my_id) if Net.session != null else 0



static func offered(game: Game) -> bool:
	if ReplayPlay.active:
		return false
	return on and i != null and game != null and game.arena != null and not game.match_over\
	and not game._menu_backdrop and online() and not i.ng.lobby_waiting()




static func online() -> bool:
	if i == null or i.ng == null or Net.session == null:
		return false
	if Net.is_host():
		return Net.session.has_live_clients()
	return Net.puppet() and i.ng.in_match()



static func mine_left() -> int:
	if i == null:
		return 0
	return maxi(0, PER_PLAYER - int(i.uses.get(my_key(), 0)))



static func ask_local(game: Game, stop: bool) -> bool:
	if not offered(game) and not (i != null and i.held and not stop):
		return false
	i.asked += 1
	if Net.is_host():
		return i.ask(my_key(), Net.clean_name(Net.session.my_name), stop)
	var ngc = i.ng.command
	return ngc != null and ngc.send_sandbox(FN, [1 if stop else 0])





func ask(key: int, who: String, stop: bool) -> bool:
	if not on or game.arena == null or game.match_over or ng.lobby_waiting():
		refused += 1
		return false
	if stop:

		if (held and count_s < 0.0) or ( not held and again_s > 0.0):
			refused += 1
			return false
		var used: = int(uses.get(key, 0))
		if used >= PER_PLAYER:
			refused += 1
			return false
		uses[key] = used + 1
		held = true
		count_s = -1.0
		left_s = HOLD_S
		by_name = who
		_said_held = false
		_said_count = false
		game.get_tree().paused = true
		granted += 1
		_sent_at = -1000000
		print("[pause] %s stopped the match (%d of %d)" % [who, used + 1, PER_PLAYER])
		_news()
		return true
	if not held or count_s >= 0.0:
		refused += 1
		return false
	_start_count(who)
	return true



func host_call(from: int, args: Array) -> void :
	var c: Dictionary = Net.session.clients.get(from, {}) if Net.session != null else {}
	if c.is_empty() or args.size() != 1 or typeof(args[0]) != TYPE_INT:
		refused += 1
		return
	ask(from, Net.clean_name(str(c.get("name", "Player"))), int(args[0]) == 1)


func _start_count(who: String) -> void :
	count_s = COUNT_S
	by_name = who
	_said_count = false
	_sent_at = -1000000
	print("[pause] %s: starting again in %.0f s" % [who if who != "" else "the time ran out", COUNT_S])
	_news()


func _release() -> void :
	_clear()
	again_s = AGAIN_S
	game.get_tree().paused = false
	_sent_at = -1000000
	print("[pause] the match goes on")



static func holds() -> bool:
	return i != null and i.held




static func drop() -> void :
	if i != null:
		i._clear()


func host_physics(delta: float) -> void :
	_tick_banner()
	if _host_stage < 4 and UserArgs.args.has("--nettest-pause") and ng.test_running():
		_test_host_tick(delta)
	if not held:
		again_s = maxf(0.0, again_s - delta)
		return
	if game.match_over or game.arena == null or game._menu_backdrop:
		_release()
		return

	if not game.get_tree().paused:
		game.get_tree().paused = true
	if count_s >= 0.0:
		count_s -= delta
		if count_s <= 0.0:
			_release()
		return
	left_s -= delta
	if left_s <= 0.0:
		_start_count("")


func host_pack(b: StreamPeerBuffer) -> int:
	var now: = Time.get_ticks_msec()
	if not held and now - _sent_at < EVERY_MS:
		return 0
	_sent_at = now
	b.put_u32(0)
	b.put_u8(K.STATE)
	b.put_u8((1 if held else 0) | (2 if count_s >= 0.0 else 0))
	b.put_u16(clampi(int(ceil((count_s if count_s >= 0.0 else left_s) * 10.0)), 0, 65535))
	b.put_u8(clampi(int(ceil(again_s * 10.0)), 0, 255))
	b.put_utf8_string(by_name.left(32))
	var n: = mini(uses.size(), 16)
	b.put_u8(n)
	var k: = 0
	for key in uses:
		if k >= n:
			break
		b.put_u32(int(key))
		b.put_u8(int(uses[key]))
		k += 1
	return 1




func client_unpack(kind: int, _id: int, _t: int, b: StreamPeerBuffer) -> void :
	if kind != K.STATE:
		return
	var flags: = b.get_u8()
	var tenths: = b.get_u16()
	again_s = float(b.get_u8()) / 10.0
	by_name = b.get_utf8_string()
	var n: = b.get_u8()
	var got: = {}
	for k in n:
		var key: = b.get_u32()
		got[key] = b.get_u8()
	uses = got
	var was: = held
	held = (flags & 1) != 0
	if held:
		if (flags & 2) != 0:
			count_s = float(tenths) / 10.0
			left_s = 0.0
		else:
			count_s = -1.0
			left_s = float(tenths) / 10.0
	else:
		count_s = -1.0
		left_s = 0.0
	if held and not was:
		holds_seen += 1
		_said_held = false
		_said_count = false
	if was and not held:
		starts_seen += 1
	_news()


func client_physics(_rt: int) -> void :
	_tick_banner()
	if UserArgs.args.has("--nettest-pause") and ng.get("_test_child"):
		_test_child_tick()





func _news() -> void :
	var chat = ng.get("_chat")
	if chat == null or not is_instance_valid(chat):
		return
	if held and not _said_held:
		_said_held = true
		chat.add_system("%s paused the match" % (by_name if by_name != "" else "a player"))
	if held and count_s >= 0.0 and not _said_count:
		_said_count = true
		chat.add_system(("%s is starting it again" % by_name) if by_name != "" else "the pause is over")



func _tick_banner() -> void :
	if not held and _banner == null:
		return
	if _banner == null or not is_instance_valid(_banner):
		_banner = MatchPauseBanner.new()
		_banner.game = game
		game.get_tree().root.add_child(_banner)
	_banner.show_state(held, count_s, left_s, by_name, mine_left())








func _test_child_tick() -> void :
	if Net.session.stage != Net.Stage.LIVE or game.arena == null:
		return
	_test_t += game.get_physics_process_delta_time()
	match _test_stage:
		0:
			if _test_t > TEST_AT_S:
				_test_stage = 1
				var went: = ask_local(game, true)
				print("[nettest] child: PAUSE FOR EVERYONE sent (%s)" % str(went))
		1:
			if held:
				_test_stage = 2
				_test_t = 0.0
		2:


			if _test_t > 1.0 and _test_pos.is_empty():
				_test_pos = _puppet_spots()
			elif _test_t > 1.0 and _test_t < 5.0:
				var now: = _puppet_spots()
				for id in now:
					if _test_pos.has(id):
						test_moved = maxf(test_moved, (now[id] as Vector3).distance_to(_test_pos[id]))
			if _test_t > 5.0:
				_test_stage = 3
				test_held_s = _test_t
				var went: = ask_local(game, false)
				print("[nettest] child: RESUME sent (%s); men drew %.3f m at most while held" % [str(went), test_moved])
		3:
			pass





func _test_host_tick(delta: float) -> void :
	match _host_stage:
		0:
			if granted >= 1 and not held:
				_host_stage = 1
				_host_t = 0.0
		1:
			_host_t += delta
			if _host_t > AGAIN_S + 1.0:
				_host_stage = 2
				host_offered = offered(game)
				var went: = ask_local(game, true)
				print("[nettest] host: PAUSE FOR EVERYONE through its own card (offered %s, taken %s)" % [str(host_offered), 
					str(went)])
		2:
			if held:
				_host_stage = 3
				_host_t = 0.0
			else:
				_host_stage = 4
		3:
			_host_t += delta


			if _host_t > 1.0 and not Net.test_mute and UserArgs.args.has("--nettest-pause-mute") and _host_t <= test_hold_s():
				Net.test_mute = true
				print("[nettest] host: silent from here, %.0f s of the hold to go" % (test_hold_s() - _host_t))
			if _host_t > test_hold_s():
				Net.test_mute = false
				_host_stage = 4
				print("[nettest] host: RESUME after %.0f s held (%s); %d joiner(s) in, %d cut" % [_host_t, 
					str(ask_local(game, false)), _live_joiners(), int(Net.session.cuts)])





static func test_hold_s() -> float:
	for a in UserArgs.args:
		if String(a).begins_with("--nettest-pause-hold="):
			return clampf(float(String(a).get_slice("=", 1)), 3.0, HOLD_S - 5.0)
	return 3.0


func _live_joiners() -> int:
	var n: = 0
	if Net.session != null:
		for id in Net.session.clients:
			if Net.session.clients[id].stage == Net.Stage.LIVE:
				n += 1
	return n


func _puppet_spots() -> Dictionary:
	var out: = {}
	var objs: Dictionary = ng._objs
	for id in objs:
		var o = objs[id]
		if not is_instance_valid(o) or out.size() >= 120:
			continue
		if (o is Soldier and not o.retired and not o.dead) or (o is Vehicle and not o.dead):
			out[id] = (o as Node3D).global_position
	return out


func test_report(r: Dictionary) -> void :
	r["pause"] = [holds_seen, starts_seen, test_moved, 1 if held else 0, asked, test_held_s, 
		int(Net.session.cuts) if Net.session != null else 0]


func test_finish(last: Dictionary) -> int:
	if not UserArgs.args.has("--nettest-pause"):
		return 0
	var p: Array = last.get("pause", [0, 0, 0.0, 0, 0, 0.0])
	var fails: = 0
	var lines: = [
		[granted >= 1, "the host stopped the match on the joiner's ask (%d granted, %d refused)" % [granted, refused]], 
		[int(p[0]) >= 1, "the joiner's screen saw it held (%d)" % int(p[0])], 
		[float(p[2]) < 0.05, "nothing moved on the joiner while it was held (%.3f m at most)" % float(p[2])], 
		[int(p[1]) >= 1 and int(p[3]) == 0 and not held, "started again on the joiner's RESUME: free on both (%d starts)" % int(p[1])], 
		[ not game.get_tree().paused, "the host's match runs again"], 
		[host_offered and granted >= 2, "the host's own card offers it and its stop is taken (%d granted)" % granted], 
		[int(p[0]) >= 2, "the joiner's screen saw the host's stop too (%d holds seen)" % int(p[0])], 
	]
	if test_hold_s() > 3.5:


		var his_cuts: = int(p[6]) if p.size() > 6 else 0
		lines.append([_live_joiners() >= 1 and int(Net.session.cuts) == 0 and his_cuts == 0, 
			"a hold of %.0f s%s: the joiner is still in the match after it and never gave the host up (%d in, the host cut %d, the joiner cut %d)" % [
				test_hold_s(), ", the host silent through it" if UserArgs.args.has("--nettest-pause-mute") else "", 
				_live_joiners(), int(Net.session.cuts), his_cuts]])
	for l in lines:
		print("[nettest] %s %s" % ["PASS" if l[0] else "FAIL", l[1]])
		if not l[0]:
			fails += 1
	print("[nettest] pause: %d orders refused while held" % orders_refused)
	return fails
