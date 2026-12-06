class_name Net
extends Node




















































































enum Role{OFF, HOST, CLIENT}



enum Msg{
	HELLO = 1, WELCOME = 2, REJECT = 3, READY = 4, LIVE = 5, ENDMATCH = 6, 
	PING = 7, PONG = 8, BYE = 9, CHAT = 10, 

	CAUGHT_UP = 11, 
	SNAP = 16, EVENTS = 17, STATE = 18, ORDER = 19, NOTE = 20, 

	FPV = 21, 


	CAMP = 22, CSUB = 23, VIEW = 24, 


	SEEN = 25, 
}
const GAME_MIN: = 16


enum Stage{NONE, CONNECTING, WAITING, BUILDING, LIVE}






























































































































































































































































































































































































































































const PROTOCOL: = 151
const PORT: = 24650


const BEACON_PORT: = 24651
const BEACON_TAG: = "DEFILADE"
const MAX_CLIENTS: = 3
var left_team: = -1
var left_force: = 0
const CH_CONTROL: = 0
const CH_SNAP: = 1

const COMPRESS_OVER: = 384
const COMPRESSED: = 128


const MAX_PLAIN: = 16 * 1024 * 1024







const ENET_TIMEOUT_LIMIT: = 32
const ENET_TIMEOUT_MIN_MS: = 90000
const ENET_TIMEOUT_MAX_MS: = 180000



const LIVE_SILENCE_MS: = 45000







const CATCHUP_SILENCE_MS: = 300000
static var catchup_on: = not UserArgs.args.has("--oldcatchupcut")







const PAUSE_GRACE_S: = 30.0
static var pause_grace_on: = not UserArgs.args.has("--oldpausesilence")


static var test_mute: = false



var hold_game: = false
var _held_game: Array = []

var held_most: = 0




const JOIN_PORT: = 24660
const JOIN_PORTS: = 20



const JOIN_RETRY_S: = 4.0

const JOIN_RETURN_S: = 6.0

const JOIN_GIVE_UP_S: = 180.0

const LET_IN_S: = 180.0
const PUNCH_EVERY_S: = 0.25


const KEEPALIVE_S: = 15.0

const CHAT_MAX: = 120
const CHAT_BURST: = 5
const CHAT_WINDOW_MS: = 4000

static var role: = Role.OFF


static var session: Net = null


static var old_lobby_join: bool = UserArgs.args.has("--oldlobbyjoin")


signal status(text: String)

signal match_offered(desc: Dictionary)

signal match_ended(reason: String)

signal client_live(id: int)

signal seated_late(team: int)

signal peers_changed()


signal client_left(id: int, who: String, was_live: bool)

signal refused(id: int, reason: String)

signal closed(reason: String)


signal chat(from_id: int, who: String, team: int, text: String)



var describe_match: Callable = func() -> Dictionary: return {}

var fingerprint: Callable = func() -> Dictionary: return {}

var team_of: Callable = func(id: int) -> int: return 1 if host_versus and id != 1 else 0

var handlers: = {}

var stage: = Stage.NONE
var my_name: = ""
var last_reason: = ""

var last_status: = ""

var host_name: = ""

var my_id: = 0

var clients: = {}

var lan_hosts: = {}

var _mp: SceneMultiplayer = null
var _peer: MultiplayerPeer = null





enum Transport{ENET, STEAM}
var transport: = Transport.ENET



var my_team: = -1
var my_force: = 0



static var old_watcher_words: = UserArgs.args.has("--oldwatcherwords")
var watching: = false


var human_sides: Array = []



var side_forces: Array = []



var ai_forces: Array = []



var seat_place: = {}

var _steam_join_t: = 0.0
var _steam_retry_t: = 0.0
var _steam_said_s: = -1
const STEAM_JOIN_GIVE_UP_S: = 90.0
const STEAM_RETRY_S: = 5.0
var _port: = PORT
var _address: = ""
var _beacon: PacketPeerUDP = null
var _listen: PacketPeerUDP = null
var _beacon_t: = 0.0
var _ping_t: = 0.0
var _pings_sent: = 0

var _clock_samples: Array = []
var _offset_usec: = 0
var rtt_ms: = 0.0

var _sent: = {}
var _recv: = {}
var _stats_t: = 0.0


var _heard: = {}
var _cut: = {}


var cuts: = 0
var catchups: Array = []


var _in_poll: = false


var host_versus: = false



var upnp_state: = ""
var upnp_why: = ""

var public_ip: = ""
var _upnp: UPNP = null
var _upnp_thread: Thread = null
var _upnp_port: = 0


var nat: NetNat = null

var _opening: = false

var _internet_asked: = false


var _hold_for_let_in: = false

var stun_ip: = ""
var stun_port: = 0

var nat_mapping: = ""

var inbound: = ""

var firewall_note: = ""
var _keep: Array = []
var _keep_t: = 0.0

var punching: = {}
var _punch_t: = 0.0


var return_code: = ""
var _join_targets: Array[String] = []
var _join_i: = 0
var _join_local: = 0
var _join_seen: Array = []
var _join_mapping: = ""

var _join_patient: = false
var _join_t0: = 0
var _join_try_t: = 0.0
var _join_line_t: = 0.0

var _chat_times: = {}








static func ensure(parent: Node, deferred: = false) -> Net:
	if session != null and is_instance_valid(session):
		return session
	var n: = Net.new()
	n.name = "NetSession"
	if deferred:
		parent.add_child.call_deferred(n)
	else:
		parent.add_child(n)
	session = n
	return n


static func is_host() -> bool:
	return role == Role.HOST






static func tells() -> bool:
	return role == Role.HOST or (role == Role.OFF and ReplayRec.solo)


static func is_client() -> bool:
	return role == Role.CLIENT



static func puppet() -> bool:
	return role == Role.CLIENT and session != null and session.stage >= Stage.BUILDING



static func host_usec() -> int:

	if ReplayPlay.running:
		return ReplayPlay.clock_usec()
	if session == null or role != Role.CLIENT:
		return Time.get_ticks_usec()
	return Time.get_ticks_usec() + session._offset_usec


func _init() -> void :
	process_mode = Node.PROCESS_MODE_ALWAYS

	process_priority = -1000
	my_name = _machine_name()


func _exit_tree() -> void :


	if _upnp_thread != null:
		_upnp_thread.wait_to_finish()
		_upnp_thread = null
	_close_upnp()
	if nat != null:
		nat.close()
		nat = null
	if session == self:
		_close_peer()
		session = null
		role = Role.OFF









func host(port: int = PORT, upnp: = false, stun: = upnp) -> Error:

	ReplayRec.solo_close("the game went online")
	stop("")
	var args: = UserArgs.args
	_forces_stand_in(args)
	upnp = upnp and not args.has("--noupnp")
	stun = stun and not args.has("--nostun")
	_internet_asked = upnp or stun
	_hold_for_let_in = args.has("--nettest-punch")
	if stun or _hold_for_let_in:



		nat = NetNat.new()
		var err: = nat.open(port)
		if err != OK:
			nat = null
			_say("Could not open port %d (%s). Is another copy hosting?" % [port, error_string(err)])
			return err
		_port = port
		role = Role.HOST
		my_id = 1
		stage = Stage.LIVE
		_opening = true
		if stun:
			nat.ask()
		if upnp or stun:
			_start_upnp(upnp)
		_say("Hosting. Checking how players on the internet can reach you ...")
		print("[net] hosting on port %d: checking the internet first" % port)
		return OK
	var peer: = ENetMultiplayerPeer.new()
	var err: = peer.create_server(port, MAX_CLIENTS)
	if err != OK:
		_say("Could not open port %d (%s). Is another copy hosting?" % [port, error_string(err)])
		return err
	_port = port
	_attach(peer)
	role = Role.HOST
	my_id = 1
	stage = Stage.LIVE
	_start_beacon()
	if upnp:
		_start_upnp(true)
	_say("Hosting. Waiting for a player. " + address_line())
	print("[net] hosting on port %d (%s)" % [port, address_line()])
	return OK




func _open_server() -> void :
	if nat != null:
		stun_ip = nat.public_ip
		stun_port = nat.public_port
		nat_mapping = nat.mapping
		inbound = nat.inbound
		_keep = nat.keep
		nat.close()
		nat = null
	_opening = false
	var peer: = ENetMultiplayerPeer.new()
	var err: = peer.create_server(_port, MAX_CLIENTS)
	if err != OK:
		var why: = "Could not open port %d (%s). Is another copy hosting?" % [_port, error_string(err)]
		stop("")
		_say(why)
		return
	_attach(peer)
	_start_beacon()
	if _internet_asked:
		print("[net] hosting on port %d (%s); outside %s:%d mapping=%s inbound=%s router=%s %s" % [
			_port, address_line(), stun_ip, stun_port, nat_mapping, inbound, upnp_state, public_ip])
	else:
		print("[net] hosting on port %d (%s)" % [_port, address_line()])
	_say("Hosting. Waiting for a player. " + address_line())
	peers_changed.emit()




func _tick_opening(delta: float) -> void :
	if nat != null:
		nat.tick(delta)
		if nat.busy():
			return
	if upnp_state == "trying":
		return

	if nat != null and nat.state == "done" and nat.inbound == "" and nat.public_ip != "":
		nat.probe_inbound()
		return
	if _hold_for_let_in and punching.is_empty():
		return
	_open_server()





func host_steam() -> Error:

	ReplayRec.solo_close("the game went online")

	var seat: = [my_team, my_force, human_sides.duplicate(), side_forces.duplicate(), ai_forces.duplicate(), 
		seat_place.duplicate()]
	stop("")
	my_team = int(seat[0])
	my_force = int(seat[1])
	human_sides = seat[2]
	side_forces = seat[3]
	ai_forces = seat[4]
	seat_place = seat[5]
	var peer: = _steam_peer()
	if peer == null:
		_say("Steam is not available on this machine.")
		return ERR_UNAVAILABLE
	_steam_name()
	var err: = int(peer.call("create_host", 0)) as Error
	if err != OK:
		_say("Could not open the game on Steam (%s)." % error_string(err))
		return err
	transport = Transport.STEAM
	_attach(peer)
	role = Role.HOST
	my_id = 1
	stage = Stage.LIVE
	_say("Hosting on Steam. Waiting for the players ...")
	print("[net] hosting on Steam as %d" % (SteamLink.i.my_id if SteamLink.i != null else 0))
	peers_changed.emit()
	return OK





func steam_client_of(host_steam_id: int) -> bool:
	return role == Role.CLIENT and transport == Transport.STEAM and host_steam_id != 0\
	and _address == "steam:%d" % host_steam_id




func join_steam(host_steam_id: int) -> Error:

	ReplayRec.solo_close("the game went online")
	stop("")
	var peer: = _steam_peer()
	if peer == null:
		_say("Steam is not available on this machine.")
		return ERR_UNAVAILABLE
	_steam_name()
	var err: = int(peer.call("create_client", host_steam_id, 0)) as Error
	if err != OK:
		_say("Could not connect over Steam (%s)." % error_string(err))
		return err
	transport = Transport.STEAM
	_address = "steam:%d" % host_steam_id
	_attach(peer)
	role = Role.CLIENT
	stage = Stage.CONNECTING
	_steam_join_t = 0.0
	_steam_retry_t = 0.0
	_steam_said_s = -1
	_say("Connecting to the host over Steam ...")
	print("[net] joining %s" % _address)
	return OK



func _steam_peer() -> MultiplayerPeer:
	if SteamLink.i == null or not SteamLink.i.on or not ClassDB.class_exists("SteamMultiplayerPeer"):
		return null
	var p = ClassDB.instantiate("SteamMultiplayerPeer")
	return p as MultiplayerPeer





func _tick_join_steam(delta: float) -> void :
	if stage != Stage.CONNECTING:
		return
	_steam_join_t += delta
	_steam_retry_t += delta
	if _steam_join_t >= STEAM_JOIN_GIVE_UP_S:
		_fail_join("Could not reach the host over Steam in %d s. Ask them whether their game is up, then JOIN THE MATCH again." % int(STEAM_JOIN_GIVE_UP_S))
		return
	var dead: = _peer != null and _peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED
	if _steam_retry_t >= STEAM_RETRY_S and dead:
		_steam_retry_t = 0.0
		var host_sid: = int(_address.get_slice(":", 1))
		var peer: = _steam_peer()
		if peer != null and int(peer.call("create_client", host_sid, 0)) == OK:
			_close_peer_keep_role()
			_attach(peer)
			print("[net] trying the host over Steam again (%d s)" % int(_steam_join_t))
	if int(_steam_join_t) % 5 == 0 and int(_steam_join_t) != _steam_said_s:
		_steam_said_s = int(_steam_join_t)
		_say("Connecting to the host over Steam ... %d s" % _steam_said_s)



func _close_peer_keep_role() -> void :
	if _mp != null:
		_mp.multiplayer_peer = null
		_mp = null
	if _peer != null:
		_peer.close()
		_peer = null



func _enet() -> ENetMultiplayerPeer:
	return _peer as ENetMultiplayerPeer






func _forces_stand_in(args: PackedStringArray) -> void :




	seats_stand_in = []
	var lay: Vector2i = MatchSeats.shell_layout()
	if lay != Vector2i.ZERO and MatchSeats.on:
		seats_stand_in = MatchSeats.shell_joiners(lay)
		if seats_stand_in.is_empty():
			seats_stand_in.append("e1" if args.has("--versus") or lay.y < 2 else "w2")
		var people: = {"w1": true}
		for st: String in seats_stand_in:
			people[st] = true
		var bk: Dictionary = MatchSeats.book(lay.x, lay.y, people, not args.has("--noseatfill"))
		MatchSeats.seat_session(self, bk, "w1")
		seat_place = (bk.place as Dictionary).duplicate()
		print("[net] the lobby's seats stood in for: %s, the host on w1, joiners on %s, humans %s, forces %s, the general's seats %s" % [
			MatchSeats.word(lay.x, lay.y), str(seats_stand_in), str(human_sides), str(side_forces), str(bk.general)])
		return



	three_stand_in = []
	if (args.has("--third") or _has_prefix(args, "--third=")) and args.has("--versus") and not args.has("--nothird"):
		var first: = 1
		for a in args:
			if a.begins_with("--netseat="):
				first = clampi(int(a.get_slice("=", 1)), 1, 2)
		three_stand_in = [first]
		if args.has("--netthree"):
			three_stand_in.append(3 - first)
		my_team = 0
		my_force = 0
		human_sides = [true, three_stand_in.has(1), three_stand_in.has(2)]
		side_forces = [1, 1, 1]
		print("[net] the lobby's seats stood in for: three sides, the host on 0, joiners on %s, humans %s" % [
			str(three_stand_in), str(human_sides)])
		return
	for a in args:
		if a.begins_with("--netforces="):
			var spec: = a.get_slice("=", 1)
			var n: = maxi(1, int(spec.get_slice(",", 0)))
			if n < 2:
				return


			var m: = n
			if spec.get_slice_count(",") > 1:
				m = maxi(1, int(spec.get_slice(",", 1)))
			my_team = 0
			my_force = 0

			human_sides = [false, false] if args.has("--duel") else [true, args.has("--versus")]
			side_forces = [n, m]
			print("[net] the lobby's seats stood in for: %d forces on side 0, %d on side 1" % [n, m])



var three_stand_in: Array = []

var seats_stand_in: Array[String] = []


static func _has_prefix(args: PackedStringArray, prefix: String) -> bool:
	for a in args:
		if a.begins_with(prefix):
			return true
	return false



func _three_seat_free(except: int) -> int:
	for side: int in three_stand_in:
		var taken: = false
		for c in clients:
			if c != except and clients[c].has("team") and int(clients[c].team) == side:
				taken = true
		if not taken:
			return side
	return -1



func _seat_enet(id: int) -> void :


	if not seats_stand_in.is_empty() and clients.has(id):
		var mine: = ""
		for st: String in seats_stand_in:
			var taken: = false
			for c in clients:
				if c != id and String(clients[c].get("seat", "")) == st:
					taken = true
			if not taken:
				mine = st
				break
		clients[id].seat = mine
		clients[id].team = MatchSeats.seat_side(mine) if mine != "" else -1
		clients[id].force = int(seat_place.get(mine, 0))
		print("[net] peer %d seated on %s (the seats' stand-in: side %d force %d)" % [id, mine if mine != "" else "no seat", 
			int(clients[id].team), int(clients[id].force)])
		return

	if not three_stand_in.is_empty() and clients.has(id):
		var side: = _three_seat_free(id)
		clients[id].team = side
		clients[id].force = 0
		print("[net] peer %d seated on side %d (three sides' stand-in)" % [id, side])
		return

	if Hunt.on and clients.has(id):
		var taken: Array = []
		for c in clients:
			if c != id and clients[c].has("hunt_seat"):
				taken.append(clients[c].hunt_seat)
		var hs: = Hunt.enet_seat(taken)
		if hs != "":
			clients[id].hunt_seat = hs
			clients[id].team = PlayerColour.seat_side(hs)
			clients[id].force = PlayerColour.seat_force(hs)
			print("[net] peer %d seated on %s (SEARCH AND DESTROY's test seat)" % [id, hs])
		else:
			clients[id].team = -1
			clients[id].force = 0
		return
	if side_forces.is_empty() or int(side_forces[0]) < 2 or host_versus or not clients.has(id):
		return
	clients[id].team = 0
	clients[id].force = stand_in_force()
	print("[net] peer %d seated on side 0 force %d (the stand-in's %s seat)" % [id, int(clients[id].force), 
		"third" if int(clients[id].force) == 2 else "second"])






func stand_in_force() -> int:
	var third: bool = not side_forces.is_empty() and int(side_forces[0]) >= 3 and UserArgs.args.has("--netthirdseat")
	return 2 if third else 1




func _seat_peer(id: int) -> void :
	if _peer == null or not clients.has(id):
		return
	var sid: = int(_peer.call("get_steam_id_for_peer_id", id))
	clients[id].steam_id = sid
	var seat: = ""
	if NetLobby.i != null:
		seat = NetLobby.i.seat_of(sid)
		var n: = NetLobby.i.name_of(sid)
		if n != "" and n != "a player":
			clients[id].name = n
	if seat != "":
		clients[id].team = NetLobby.side_of(seat)

		clients[id].force = int(seat_place.get(seat, NetLobby.force_of(seat)))





		LateSeat.check(self, id)
		var t: int = int(clients[id].team)
		if t >= 0 and t < human_sides.size() and not bool(human_sides[t]):
			human_sides[t] = true
			seated_late.emit(t)
	elif NetLobby.i != null and NetLobby.i.lobby != 0:


		clients[id].team = -1
		clients[id].force = 0
	print("[net] peer %d connected over Steam (%d, seat %s)" % [id, sid, seat if seat != "" else "none"])




func join(address: String, port: int = PORT) -> Error:

	ReplayRec.solo_close("the game went online")
	stop("")
	address = address.strip_edges()
	var targets: Array[String] = []


	for t in decode_invite_all(address):
		targets.append(t)
	if targets.is_empty():
		if address.contains(":") and address.count(":") == 1:
			port = int(address.get_slice(":", 1))
			address = address.get_slice(":", 0)
		targets.append("%s:%d" % [address, port])
	_join_targets = targets
	_join_i = 0
	_join_local = 0
	_join_seen = []
	_join_mapping = ""
	return_code = ""
	var ip: = targets[0].get_slice(":", 0)
	_address = ip
	_port = int(targets[0].get_slice(":", 1))
	var args: = UserArgs.args


	_join_patient = args.has("--netpunchtest") or not local_address(ip)
	if not _join_patient:
		var err: = _client_attempt()
		if err != OK:
			_say("Could not reach %s (%s)" % [ip, error_string(err)])
			return err
		role = Role.CLIENT
		stage = Stage.CONNECTING
		_clock_samples.clear()
		_pings_sent = 0
		_say("Connecting to %s ..." % ip)
		return OK
	role = Role.CLIENT
	stage = Stage.CONNECTING
	_clock_samples.clear()
	_pings_sent = 0
	_join_t0 = Time.get_ticks_msec()
	_join_line_t = 0.0
	for i in JOIN_PORTS:
		var n: = NetNat.new()
		if n.open(JOIN_PORT + i) == OK:
			nat = n
			_join_local = JOIN_PORT + i
			break
	if nat != null and args.has("--netpunchtest"):

		nat.close()
		nat = null
		_join_seen = ["127.0.0.1", _join_local]
		_join_mapping = "same"
	elif nat != null and args.has("--nostun"):
		nat.close()
		nat = null
	elif nat != null:
		nat.ask(NetNat.STUN_SERVERS, 1.5)
		_say("Connecting to %s ..." % ip)
		print("[net] joining %s: asking where port %d appears from first" % [targets[0], _join_local])
		return OK
	var err: = _client_attempt()
	if err != OK:
		stop("")
		_say("Could not reach %s (%s)" % [ip, error_string(err)])
		return err
	_say("Connecting to %s ..." % ip)
	return OK



func _client_attempt() -> Error:
	var t: String = _join_targets[_join_i % _join_targets.size()]
	var ip: = t.get_slice(":", 0)
	var p: = int(t.get_slice(":", 1))
	_close_peer()
	var peer: = ENetMultiplayerPeer.new()
	var err: = peer.create_client(ip, p, 0, 0, 0, _join_local)
	if err != OK and _join_local != 0:


		peer = ENetMultiplayerPeer.new()
		err = peer.create_client(ip, p)
	if err != OK:
		return err
	_address = ip
	_port = p
	_attach(peer)
	_join_try_t = 0.0
	print("[net] joining %s:%d%s" % [ip, p, 
		(" from port %d" % _join_local) if _join_local != 0 else ""])
	return OK





func _tick_join(delta: float) -> void :
	if not _join_patient or role != Role.CLIENT or stage != Stage.CONNECTING:
		return
	var now: = Time.get_ticks_msec()
	if nat != null:
		nat.tick(delta)
		if nat.busy():
			return
		if nat.public_ip != "":
			_join_seen = [nat.public_ip, nat.public_port]
		_join_mapping = nat.mapping
		print("[net] this port appears from outside as %s:%d (mapping %s)" % [
			nat.public_ip, nat.public_port, nat.mapping])
		nat.close()
		nat = null
		_join_t0 = now
		if _client_attempt() != OK:
			_fail_join("Could not reach %s." % _address)
		return
	var waited: = float(now - _join_t0) / 1000.0
	if return_code == "" and waited >= JOIN_RETURN_S and not _join_seen.is_empty():
		return_code = return_code_for(str(_join_seen[0]), int(_join_seen[1]))
		print("[net] no answer from %s:%d after %d s: RETURN CODE %s (%s:%d)" % [
			_address, _port, int(waited), return_code, _join_seen[0], _join_seen[1]])
		_join_line_t = 0.0
		peers_changed.emit()
	if waited >= JOIN_GIVE_UP_S:
		_fail_join("Could not reach %s in %d minutes. If they let you in with your RETURN CODE and it still did not work, one of the two routers will not allow it. Use Tailscale (both install it, then type their 100.x address)." % [
			_address, int(JOIN_GIVE_UP_S / 60.0)])
		return
	_join_try_t += delta
	if _join_try_t >= JOIN_RETRY_S:
		var en: = _enet()
		var ep: = en.get_peer(1) if en != null else null

		if ep == null or ep.get_state() <= ENetPacketPeer.STATE_CONNECTING:
			_join_i += 1
			if _client_attempt() != OK:
				_fail_join("Could not reach %s." % _address)
				return
		else:
			_join_try_t = 0.0
	_join_line_t -= delta
	if _join_line_t <= 0.0:
		_join_line_t = 1.0
		_say(_join_line(waited))


func _join_line(waited: float) -> String:
	if waited < JOIN_RETURN_S:
		return "Connecting to %s ..." % _address
	var head: = "No answer from %s yet (%d s)." % [_address, int(waited)]
	if return_code == "":
		return head + " Is their game on the HOST page? Still trying ... (There is no RETURN CODE: the internet test servers did not answer this computer, so UDP may be blocked here.)"
	var line: = head + " Their router may be keeping you out. Send them this RETURN CODE. They paste it on their HOST page under LET PLAYER IN:\n%s\nStill trying ..." % return_code
	if _join_mapping == "varies":
		line += " (Your router gives every connection its own port, so this may not work: Tailscale will.)"
	return line


func _fail_join(why: String) -> void :
	_join_patient = false
	stop("")
	last_reason = why
	_say(why)
	closed.emit(why)



func stop(reason: String = "") -> void :
	if _mp == null and role == Role.OFF:
		return




	if _in_poll:
		stop.call_deferred(reason)
		return
	if _mp != null and reason != "":
		var b: = packet(Msg.BYE)
		b.put_utf8_string(reason)
		send(b, 0)
		_mp.poll()
	_close_peer()
	_close_upnp()
	if nat != null:
		nat.close()
		nat = null
	_opening = false
	_internet_asked = false
	_hold_for_let_in = false
	_join_patient = false
	return_code = ""
	punching.clear()
	_keep = []
	stun_ip = ""
	stun_port = 0
	nat_mapping = ""
	inbound = ""
	firewall_note = ""
	_chat_times.clear()
	transport = Transport.ENET
	my_team = -1
	my_force = 0
	human_sides = []
	side_forces = []
	ai_forces = []
	seat_place = {}
	_steam_join_t = 0.0
	hold_game = false
	_held_game = []
	var was: = role
	role = Role.OFF
	stage = Stage.NONE
	clients.clear()
	my_id = 0
	if was != Role.OFF:
		last_reason = reason
		print("[net] closed: %s" % (reason if reason != "" else "stopped"))
		closed.emit(reason)
		peers_changed.emit()


func _attach(peer: MultiplayerPeer) -> void :
	_peer = peer
	_heard.clear()
	_cut.clear()
	_mp = SceneMultiplayer.new()


	_mp.root_path = NodePath("/root")
	_mp.multiplayer_peer = peer
	_mp.peer_connected.connect(_on_peer_connected)
	_mp.peer_disconnected.connect(_on_peer_disconnected)
	_mp.connected_to_server.connect(_on_connected)
	_mp.connection_failed.connect(_on_failed)
	_mp.server_disconnected.connect(_on_server_gone)
	_mp.peer_packet.connect(_on_packet)


func _close_peer() -> void :
	_stop_beacon()
	if _mp != null:
		_mp.multiplayer_peer = null
		_mp = null
	if _peer != null:
		_peer.close()
		_peer = null




func _process(delta: float) -> void :


	NetSmooth.mark_frame()
	if _mp != null:
		_in_poll = true
		_mp.poll()
		_in_poll = false
	_tick_lag()
	_tick_watchdog()
	_tick_beacon(delta)
	_tick_listen()
	if _opening:
		_tick_opening(delta)
	elif role == Role.HOST:
		_tick_punch(delta)
	elif role == Role.CLIENT:
		if transport == Transport.STEAM:
			_tick_join_steam(delta)
		else:
			_tick_join(delta)
	if role == Role.CLIENT and stage >= Stage.WAITING:
		_ping_t -= delta
		if _ping_t <= 0.0:

			_ping_t = 0.1 if _pings_sent < 10 else 0.5
			_pings_sent += 1
			var b: = packet(Msg.PING)
			b.put_u64(Time.get_ticks_usec())
			send(b, 1)
	_stats_t += delta





static func packet(kind: int) -> StreamPeerBuffer:
	var b: = StreamPeerBuffer.new()
	b.put_u8(kind)
	return b





static func wire_bytes(b: StreamPeerBuffer) -> PackedByteArray:
	var data: = b.data_array
	if data.size() <= COMPRESS_OVER:
		return data
	var kind: = data[0]
	var body: = data.slice(1)
	var out: = StreamPeerBuffer.new()
	out.put_u8(kind | COMPRESSED)
	out.put_u32(body.size())
	out.put_data(body.compress(FileAccess.COMPRESSION_ZSTD))
	return out.data_array




func send(b: StreamPeerBuffer, to: int = 0, snapshot: bool = false) -> void :


	if ReplayRec.solo and role == Role.OFF:
		ReplayRec.solo_sent(b, to)
		return
	if _mp == null or _peer == null:
		return
	if test_mute:
		return
	if _peer.get_connection_status() != MultiplayerPeer.CONNECTION_CONNECTED:
		return
	var data: = b.data_array
	var kind: = data[0]
	if data.size() > COMPRESS_OVER:
		var body: = data.slice(1)
		var packed: = body.compress(FileAccess.COMPRESSION_ZSTD)
		var out: = StreamPeerBuffer.new()
		out.put_u8(kind | COMPRESSED)
		out.put_u32(body.size())
		out.put_data(packed)
		data = out.data_array

	if ReplayRec.on and role == Role.HOST:
		ReplayRec.sent(data, to, kind)
	if to == 0 and role == Role.HOST:


		for id in clients:
			if kind < GAME_MIN or clients[id].stage == Stage.LIVE:
				_mp.send_bytes(data, id, 
					MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED if snapshot
					else MultiplayerPeer.TRANSFER_MODE_RELIABLE, 
					CH_SNAP if snapshot else CH_CONTROL)
	else:
		_mp.send_bytes(data, to, 
			MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED if snapshot
			else MultiplayerPeer.TRANSFER_MODE_RELIABLE, 
			CH_SNAP if snapshot else CH_CONTROL)
	_sent[kind] = int(_sent.get(kind, 0)) + data.size()



func has_live_clients() -> bool:
	for id in clients:
		if clients[id].stage == Stage.LIVE:
			return true
	return false



func silence_ms(id: int = 1) -> int:
	var now: = Time.get_ticks_msec()
	return now - int(_heard.get(id, now))







func _tick_watchdog() -> void :
	if _peer == null:
		return
	var ids: Array = []
	if role == Role.CLIENT and stage == Stage.LIVE:
		ids.append(1)
	elif role == Role.HOST:
		for id in clients:
			if clients[id].stage == Stage.LIVE:
				ids.append(id)
	for id in ids:
		if _cut.has(id) or silence_ms(id) <= _silence_limit(id):
			continue
		var en: = _enet()
		var ep: = en.get_peer(id) if en != null else null
		if ep == null and en != null:
			continue
		_cut[id] = true
		cuts += 1
		if role == Role.CLIENT:
			last_reason = "The host stopped answering."
		var ct: = int(clients[id].get("catchup_t", -1)) if role == Role.HOST and clients.has(id) else -1
		print("[net] peer %d silent for %d s -- cutting the connection%s"
			%[id, silence_ms(id) / 1000, (" (still replaying the war so far, %d s after LIVE)"
				%((Time.get_ticks_msec() - ct) / 1000)) if ct >= 0 else ""])
		if ep != null:
			ep.set_timeout(ENET_TIMEOUT_LIMIT, 1000, 2000)
		elif _peer != null:


			_peer.disconnect_peer(id, false)


func _hold_packet(kind: int, from: int, body: PackedByteArray) -> void :
	if kind == Msg.SNAP:
		for k in range(_held_game.size() - 1, -1, -1):
			if int(_held_game[k][0]) == Msg.SNAP:
				_held_game.remove_at(k)
	_held_game.append([kind, from, body])
	held_most = maxi(held_most, _held_game.size())



func release_game(deliver: = true) -> int:
	hold_game = false
	var held: = _held_game
	_held_game = []
	if not deliver:
		return 0
	for row: Array in held:
		var h: Callable = handlers.get(int(row[0]), Callable())
		if not h.is_valid():
			continue
		var b: = StreamPeerBuffer.new()
		b.data_array = row[2]
		h.call(int(row[1]), b)
	return held.size()




func _silence_limit(id: int) -> int:

	if pause_grace_on and NetPause.i != null and NetPause.i.held:
		return maxi(LIVE_SILENCE_MS, int((NetPause.HOLD_S + NetPause.COUNT_S + PAUSE_GRACE_S) * 1000.0))
	if not catchup_on or role != Role.HOST or not clients.has(id):
		return LIVE_SILENCE_MS
	var t0: = int(clients[id].get("catchup_t", -1))
	if t0 < 0 or Time.get_ticks_msec() - t0 >= CATCHUP_SILENCE_MS:
		return LIVE_SILENCE_MS
	return CATCHUP_SILENCE_MS




func caught_up(world: int, men: int, ms: int) -> void :
	if role != Role.CLIENT:
		return
	var b: = packet(Msg.CAUGHT_UP)
	b.put_u32(maxi(world, 0))
	b.put_u32(maxi(men, 0))
	b.put_u32(maxi(ms, 0))
	send(b, 1)


func _on_caught_up(from: int, b: StreamPeerBuffer) -> void :
	if role != Role.HOST or not clients.has(from) or b.get_available_bytes() < 12:
		return
	var world: = b.get_u32()
	var men: = b.get_u32()
	var ms: = b.get_u32()
	var t0: = int(clients[from].get("catchup_t", -1))
	clients[from].erase("catchup_t")
	catchups.append([String(clients[from].name), ms, world, men])
	print("[net] %s caught up: %d world events and %d men replayed in %.1f s, %.1f s after LIVE" % [
		clients[from].name, world, men, ms / 1000.0, (Time.get_ticks_msec() - t0) / 1000.0 if t0 >= 0 else -1.0])







var lag_ms: = 0
var _lag_jitter_ms: = 0
var _lag_loss: = 0.0
var _lagged: Array = []
var _lag_read: = false


func _lag_setup() -> void :
	_lag_read = true
	for a in UserArgs.args:
		if a.begins_with("--netlag="):
			var parts: = a.get_slice("=", 1).split(",")
			lag_ms = int(parts[0]) if parts.size() > 0 else 0
			_lag_jitter_ms = int(parts[1]) if parts.size() > 1 else 0
			_lag_loss = float(parts[2]) * 0.01 if parts.size() > 2 else 0.0


func _tick_lag() -> void :
	if _lagged.is_empty():
		return
	var now: = Time.get_ticks_usec()
	while not _lagged.is_empty() and int(_lagged[0][0]) <= now:
		var e: Array = _lagged.pop_front()
		_on_packet_now(int(e[1]), e[2])


func _on_packet(from: int, data: PackedByteArray) -> void :
	if not _lag_read:
		_lag_setup()
	if lag_ms > 0 and role == Role.CLIENT:
		if _lag_loss > 0.0 and not data.is_empty() and (data[0] & 127) == Msg.SNAP and randf() < _lag_loss:
			return
		var hold: = lag_ms + (randi_range( - _lag_jitter_ms, _lag_jitter_ms) if _lag_jitter_ms > 0 else 0)
		_lagged.append([Time.get_ticks_usec() + maxi(hold, 0) * 1000, from, data])
		return
	_on_packet_now(from, data)


func _on_packet_now(from: int, data: PackedByteArray) -> void :

	if ReplayRec.on and role == Role.CLIENT:
		ReplayRec.packet(data)
	_heard[from] = Time.get_ticks_msec()
	if _cut.has(from):
		_cut.erase(from)
		var en: = _enet()
		var ep: = en.get_peer(from) if en != null else null
		if ep != null:
			ep.set_timeout(ENET_TIMEOUT_LIMIT, ENET_TIMEOUT_MIN_MS, ENET_TIMEOUT_MAX_MS)
		if role == Role.CLIENT:
			last_reason = ""
	if data.is_empty():
		return
	var kind: = data[0]
	_recv[kind & 127] = int(_recv.get(kind & 127, 0)) + data.size()
	var body: PackedByteArray
	if kind & COMPRESSED:
		kind &= 127
		if data.size() < 5:
			return
		var plain: = data.decode_u32(1)
		if plain <= 0 or plain > MAX_PLAIN:
			push_warning("[net] refused a packet claiming %d bytes" % plain)
			return
		body = data.slice(5).decompress(plain, FileAccess.COMPRESSION_ZSTD)
		if body.size() != plain:
			push_warning("[net] a packet did not inflate (%d of %d)" % [body.size(), plain])
			return
	else:
		body = data.slice(1)
	var b: = StreamPeerBuffer.new()
	b.data_array = body
	match kind:
		Msg.HELLO: _on_hello(from, b)
		Msg.WELCOME: _on_welcome(b)
		Msg.REJECT: _on_reject(b)
		Msg.READY: _on_ready(from, b)
		Msg.LIVE: _on_live()
		Msg.ENDMATCH: _on_endmatch(b)
		Msg.PING: _on_ping(from, b)
		Msg.PONG: _on_pong(b)
		Msg.BYE: _on_bye(from, b)
		Msg.CHAT: _on_chat(from, b)
		Msg.CAUGHT_UP: _on_caught_up(from, b)
		_:
			if role == Role.CLIENT and kind != Msg.NOTE and stage < Stage.BUILDING:
				return
			if role == Role.HOST and ( not clients.has(from) or clients[from].stage != Stage.LIVE):
				return


			if role == Role.CLIENT and hold_game and kind != Msg.STATE:
				_hold_packet(kind, from, body)
				return
			var h: Callable = handlers.get(kind, Callable())
			if h.is_valid():
				h.call(from, b)




func _on_peer_connected(id: int) -> void :
	if role == Role.HOST:
		clients[id] = {"stage": Stage.CONNECTING, "name": "Player", "build": ""}
		_heard[id] = Time.get_ticks_msec()
		var en: = _enet()
		var ep: = en.get_peer(id) if en != null else null
		if ep != null:
			ep.set_timeout(ENET_TIMEOUT_LIMIT, ENET_TIMEOUT_MIN_MS, ENET_TIMEOUT_MAX_MS)
			print("[net] peer %d connected from %s" % [id, ep.get_remote_address()])
			var at: = "%s:%d" % [ep.get_remote_address(), ep.get_remote_port()]
			if punching.has(at):
				print("[net] %s came in through LET PLAYER IN, after %d packets" % [at, 
					int(punching[at].sent)])
				punching.erase(at)
			_seat_enet(id)
		else:
			_seat_peer(id)
		peers_changed.emit()


func _on_peer_disconnected(id: int) -> void :
	if role == Role.HOST and clients.has(id):
		var who: String = clients[id].name
		var was_live: bool = clients[id].stage == Stage.LIVE


		left_team = int(clients[id].get("team", -1))
		left_force = int(clients[id].get("force", 0))
		clients.erase(id)
		_heard.erase(id)
		_cut.erase(id)
		print("[net] peer %d (%s) left" % [id, who])
		client_left.emit(id, who, was_live)
		_say("%s left. Still hosting. %s" % [who, address_line()])
		peers_changed.emit()


func _on_connected() -> void :
	my_id = _mp.get_unique_id()
	_heard[1] = Time.get_ticks_msec()
	var en: = _enet()
	var ep: = en.get_peer(1) if en != null else null
	if ep != null:
		ep.set_timeout(ENET_TIMEOUT_LIMIT, ENET_TIMEOUT_MIN_MS, ENET_TIMEOUT_MAX_MS)
	var b: = packet(Msg.HELLO)
	b.put_u16(PROTOCOL)
	b.put_utf8_string(BuildStamp.label())
	b.put_utf8_string(my_name)
	send(b, 1)
	stage = Stage.WAITING
	_join_patient = false
	if return_code != "":
		print("[net] connected to %s:%d after showing RETURN CODE %s" % [_address, _port, return_code])
	return_code = ""
	_say("Connected to %s. Saying hello ..." % _address)



func _on_failed() -> void :
	_failed_now.call_deferred()


func _failed_now() -> void :
	if role != Role.CLIENT:
		return
	if _join_patient:

		_join_try_t = JOIN_RETRY_S
		return
	stop("")
	_say("Could not connect to %s. Is the host's game open and hosting?" % _address)
	closed.emit("Could not connect to %s" % _address)


func _on_server_gone() -> void :
	_server_gone_now.call_deferred()


func _server_gone_now() -> void :
	if role != Role.CLIENT:
		return
	var r: = last_reason if last_reason != "" else "The host closed the game."


	stop("")
	last_reason = r
	_say(r)




func _on_hello(from: int, b: StreamPeerBuffer) -> void :
	if role != Role.HOST or not clients.has(from):
		return
	var proto: = b.get_u16()
	var build: = b.get_utf8_string()
	var who: = b.get_utf8_string()
	clients[from].name = who if who != "" else "Player"
	clients[from].build = build
	if proto != PROTOCOL:
		_reject(from, "Different game version (protocol %d, host has %d). Both players need the same build." % [proto, PROTOCOL])
		return

	if host_versus and _others(from) > 0 and transport == Transport.ENET\
	and (three_stand_in.is_empty() or int(clients[from].get("team", -1)) < 0):
		_reject(from, "This is a one-against-one match and somebody is already playing the host. Ask them to switch to CO-OP.")
		return
	print("[net] hello from %s (%s)" % [who, build])
	_offer(from)
	peers_changed.emit()



func _offer(id: int) -> void :
	var desc: Dictionary = describe_match.call()
	if not desc.is_empty() and clients.has(id):


		desc = desc.duplicate()
		if clients[id].has("team"):
			desc["seat"] = {"team": int(clients[id].team), "force": int(clients[id].force)}
		if not human_sides.is_empty():
			desc["humans"] = human_sides.duplicate()
		if not side_forces.is_empty():
			desc["forces"] = side_forces.duplicate()

		if not ai_forces.is_empty():
			desc["aiseats"] = ai_forces.duplicate()
	var b: = packet(Msg.WELCOME)
	b.put_u32(id)
	b.put_utf8_string(my_name)
	b.put_var(desc, false)
	clients[id].stage = Stage.BUILDING if not desc.is_empty() else Stage.WAITING
	send(b, id)
	if desc.is_empty():
		_say("%s joined. Pick a map and they will come with you." % clients[id].name)
	else:
		_say("%s is loading the map ..." % clients[id].name)



func offer_match() -> void :
	if role != Role.HOST:
		return
	for id in clients:
		if clients[id].stage != Stage.CONNECTING:
			_offer(id)



func end_match(reason: String = "") -> void :
	if role != Role.HOST:
		return
	var b: = packet(Msg.ENDMATCH)
	b.put_utf8_string(reason)
	for id in clients:
		if clients[id].stage >= Stage.WAITING:
			clients[id].stage = Stage.WAITING
			send(b, id)
	_say("Hosting. %d player(s) with you. %s" % [clients.size(), address_line()])


func _on_welcome(b: StreamPeerBuffer) -> void :
	if role != Role.CLIENT:
		return
	my_id = b.get_u32()
	host_name = b.get_utf8_string()
	var desc = b.get_var(false)
	if typeof(desc) != TYPE_DICTIONARY:
		( func() -> void :
			stop("")
			_say("The host sent a match this build cannot read.")).call_deferred()
		return
	if (desc as Dictionary).is_empty():
		stage = Stage.WAITING
		_say("Joined %s. Waiting for them to pick a map ..." % host_name)
		return
	stage = Stage.BUILDING
	var vs: = bool(((desc as Dictionary).get("cfg", {}) as Dictionary).get("versus", false))
	my_team = -1
	my_force = 0
	human_sides = []
	watching = false
	if (desc as Dictionary).has("seat"):
		var seat: Dictionary = desc.seat
		my_team = int(seat.get("team", 0))
		my_force = int(seat.get("force", 0))



		watching = my_team < 0 and not old_watcher_words
	if (desc as Dictionary).has("humans"):
		human_sides = (desc.humans as Array).duplicate()
	side_forces = (desc.forces as Array).duplicate() if (desc as Dictionary).has("forces") else []
	ai_forces = (desc.aiseats as Array).duplicate() if (desc as Dictionary).has("aiseats") else []
	if watching:
		_say("Loading %s's map. Every army in this match has its player: you are watching ..." % host_name)
	else:
		_say(("Loading %s's map. VERSUS: you command RED against them ..." % host_name)
			if vs and my_team < 0 else ("Loading %s's map ..." % host_name))
	match_offered.emit(desc)



func built() -> void :
	if role != Role.CLIENT:
		return

	if ReplayPlay.active:
		ReplayPlay.on_built()
		return
	var fp: Dictionary = fingerprint.call()
	var b: = packet(Msg.READY)
	b.put_var(fp, false)
	send(b, 1)
	_say("Checking the map matches the host's ...")


func _on_ready(from: int, b: StreamPeerBuffer) -> void :
	if role != Role.HOST or not clients.has(from):
		return
	var theirs = b.get_var(false)
	var mine: Dictionary = fingerprint.call()
	var diff: = fingerprint_diff(mine, theirs if typeof(theirs) == TYPE_DICTIONARY else {})
	if diff != "":
		_reject(from, "Your map came out different from the host's (%s). Both players need the same build." % diff)
		push_warning("[net] fingerprint mismatch from %d: %s" % [from, diff])
		return
	clients[from].stage = Stage.LIVE
	send(packet(Msg.LIVE), from)

	clients[from]["catchup_t"] = Time.get_ticks_msec()
	print("[net] %s is live" % clients[from].name)
	_say("%s is in the match with you." % clients[from].name)
	client_live.emit(from)
	peers_changed.emit()



static func fingerprint_diff(a: Dictionary, b: Dictionary) -> String:
	var bad: Array[String] = []
	for k in a:
		if not b.has(k) or str(b[k]) != str(a[k]):
			bad.append(str(k))
	for k in b:
		if not a.has(k):
			bad.append(str(k))
	return ", ".join(bad)


func _on_live() -> void :
	if role != Role.CLIENT:
		return
	stage = Stage.LIVE
	_say("In the match. Your orders go to the host.")
	print("[net] live")


func _on_endmatch(b: StreamPeerBuffer) -> void :
	if role != Role.CLIENT:
		return
	var r: = b.get_utf8_string()
	stage = Stage.WAITING

	release_game(false)
	_say("The host left the match. Waiting for the next one ...")
	match_ended.emit(r)


func _reject(id: int, reason: String) -> void :
	var b: = packet(Msg.REJECT)
	b.put_utf8_string(reason)
	send(b, id)
	_mp.poll()
	if clients.has(id):
		clients[id].stage = Stage.NONE
	print("[net] refused %d: %s" % [id, reason])
	refused.emit(id, reason)

	get_tree().create_timer(0.5, true).timeout.connect( func():
		if _peer != null:
			_peer.disconnect_peer(id))


func _on_reject(b: StreamPeerBuffer) -> void :
	last_reason = b.get_utf8_string()
	print("[net] refused by host: %s" % last_reason)
	_say(last_reason)


func _on_bye(from: int, b: StreamPeerBuffer) -> void :
	var r: = b.get_utf8_string()
	if role == Role.CLIENT:
		last_reason = r
	elif clients.has(from):
		print("[net] %s says bye: %s" % [clients[from].name, r])




func _on_ping(from: int, b: StreamPeerBuffer) -> void :
	if role != Role.HOST:
		return
	var sent: = b.get_u64()
	var r: = packet(Msg.PONG)
	r.put_u64(sent)
	r.put_u64(Time.get_ticks_usec())
	send(r, from)


func _on_pong(b: StreamPeerBuffer) -> void :
	var sent: = b.get_u64()
	var host_at: = b.get_u64()
	var now: = Time.get_ticks_usec()
	var rtt: = now - sent
	if rtt < 0 or rtt > 5000000:
		return
	_clock_samples.append([rtt, host_at - (sent + rtt / 2)])
	if _clock_samples.size() > 12:
		_clock_samples.pop_front()
	var best: Array = _clock_samples[0]
	for s in _clock_samples:
		if s[0] < best[0]:
			best = s
	_offset_usec = best[1]
	rtt_ms = lerpf(rtt_ms, rtt * 0.001, 0.2) if rtt_ms > 0.0 else rtt * 0.001



func clock_settled() -> bool:
	return _clock_samples.size() >= 4




func _start_beacon() -> void :
	_beacon = PacketPeerUDP.new()
	_beacon.set_broadcast_enabled(true)
	_beacon.set_dest_address("255.255.255.255", BEACON_PORT)
	_beacon_t = 0.0


func _stop_beacon() -> void :
	if _beacon != null:
		_beacon.close()
		_beacon = null


func _tick_beacon(delta: float) -> void :
	if _beacon == null:
		return
	_beacon_t -= delta
	if _beacon_t > 0.0:
		return
	_beacon_t = 1.0
	var in_match: = 0 if (describe_match.call() as Dictionary).is_empty() else 1
	var line: = "%s|%d|%s|%d|%d" % [BEACON_TAG, PROTOCOL, my_name.replace("|", " "), _port, in_match]
	_beacon.put_packet(line.to_utf8_buffer())



func listen_lan(on: bool) -> void :
	if on and _listen == null:
		_listen = PacketPeerUDP.new()
		if _listen.bind(BEACON_PORT) != OK:
			_listen = null
	elif not on and _listen != null:
		_listen.close()
		_listen = null
		lan_hosts.clear()


func _tick_listen() -> void :
	if _listen == null:
		return
	var now: = Time.get_ticks_msec()
	var changed: = false
	while _listen.get_available_packet_count() > 0:
		var pkt: = _listen.get_packet()
		var ip: = _listen.get_packet_ip()
		var parts: = pkt.get_string_from_utf8().split("|")
		if parts.size() < 5 or parts[0] != BEACON_TAG:
			continue
		if not lan_hosts.has(ip):
			changed = true
		lan_hosts[ip] = {"name": parts[2], "port": int(parts[3]), "match": parts[4] == "1", 
			"proto": int(parts[1]), "at": now}
	for ip in lan_hosts.keys():
		if now - int(lan_hosts[ip].at) > 3500:
			lan_hosts.erase(ip)
			changed = true
	if changed:
		peers_changed.emit()





func _others(except: int) -> int:
	var n: = 0
	for id in clients:
		if id != except and clients[id].stage >= Stage.WAITING:
			n += 1
	return n





func _start_upnp(upnp: = true) -> void :
	if _upnp_thread != null:
		return
	upnp_state = "trying"
	upnp_why = ""
	_upnp_port = _port
	_upnp_thread = Thread.new()
	_upnp_thread.start(_upnp_work.bind(_port, upnp, OS.get_executable_path()))



func _upnp_work(port: int, upnp: bool, exe: String) -> void :
	var r: = {"port": port, "firewall": firewall_check(exe)}
	if not upnp:
		r["state"] = ""
		_upnp_done.call_deferred(null, r)
		return
	var u: = UPNP.new()
	var err: = u.discover(2500, 2, "InternetGatewayDevice")
	var gw: = u.get_gateway()
	if err != UPNP.UPNP_RESULT_SUCCESS or gw == null or not gw.is_valid_gateway():
		r["state"] = "failed"
		r["why"] = "no router answered, UPnP may be off"
	else:
		r["ip"] = u.query_external_address()
		var m: = u.add_port_mapping(port, port, "Defilade", "UDP", 0)
		if m != UPNP.UPNP_RESULT_SUCCESS:

			m = u.add_port_mapping(port, port, "Defilade", "UDP", 7200)
		if m == UPNP.UPNP_RESULT_SUCCESS:
			r["state"] = "open"
		else:
			r["state"] = "failed"
			r["why"] = "the router refused (UPnP error %d)" % m
	_upnp_done.call_deferred(u, r)


func _upnp_done(u: UPNP, r: Dictionary) -> void :
	if _upnp_thread != null:
		_upnp_thread.wait_to_finish()
		_upnp_thread = null
	var state: = str(r.get("state", "failed"))
	if role != Role.HOST or int(r.get("port", 0)) != _port:

		if state == "open" and u != null:
			u.delete_port_mapping(int(r.port), "UDP")
		if role != Role.HOST:
			upnp_state = ""
		return
	firewall_note = str(r.get("firewall", ""))
	_upnp = u
	public_ip = str(r.get("ip", ""))
	upnp_why = str(r.get("why", ""))
	upnp_state = state
	if state == "open" and _shared_address(public_ip):
		upnp_state = "shared"
	if u != null:
		print("[net] router: %s %s %s" % [upnp_state, public_ip, upnp_why])
	if firewall_note != "":
		print("[net] firewall: %s" % firewall_note)
	peers_changed.emit()





static func firewall_check(exe: String) -> String:
	if OS.get_name() != "macOS":
		return ""
	var fw: = "/usr/libexec/ApplicationFirewall/socketfilterfw"
	var out: Array = []
	if OS.execute(fw, ["--getglobalstate"], out) != 0 or out.is_empty():
		return ""
	var s: = str(out[0]).to_lower()
	if not (s.contains("enabled") or s.contains("state = 1") or s.contains("state = 2")):
		return ""
	out.clear()
	OS.execute(fw, ["--getblockall"], out)
	if not out.is_empty() and str(out[0]).to_lower().contains("enabled"):
		return "The macOS firewall blocks ALL incoming connections: System Settings > Network > Firewall > Options, turn off Block all incoming connections."
	out.clear()
	OS.execute(fw, ["--getappblocked", exe], out)
	if not out.is_empty() and str(out[0]).to_lower().contains("blocked"):
		return "The macOS firewall blocks this game: System Settings > Network > Firewall > Options, set it to Allow incoming connections."
	return ""


func _close_upnp() -> void :
	if _upnp != null and upnp_state in ["open", "shared"]:
		_upnp.delete_port_mapping(_upnp_port, "UDP")
	_upnp = null
	if _upnp_thread == null:
		upnp_state = ""
	public_ip = ""




static func _shared_address(ip: String) -> bool:
	var p: = ip.split(".")
	if p.size() != 4:
		return true
	var a: = int(p[0])
	var b: = int(p[1])
	return a == 10 or a == 127 or a == 0 or (a == 172 and b >= 16 and b <= 31)\
	or (a == 192 and b == 168) or (a == 100 and b >= 64 and b <= 127)\
	or (a == 169 and b == 254)


func reach_lines() -> Array[String]:
	var out: Array[String] = []
	if role != Role.HOST or not (_internet_asked or _hold_for_let_in):
		return out
	if _opening:
		if _hold_for_let_in and nat != null and not nat.busy() and upnp_state != "trying":
			out.append("Internet: a closed door (--nettest-punch). Nobody gets in until LET PLAYER IN.")
		else:
			out.append("Internet: checking how players outside can reach you (a few seconds) ...")
		return out
	var opened: = upnp_state == "open"
	var double: = opened and stun_ip != "" and public_ip != stun_ip
	var advice: = false
	if upnp_state == "shared" or double:
		out.append("Internet: your router opened port %d, but another router or your provider's shared address (%s) is in front of it." % [
			_port, stun_ip if stun_ip != "" else public_ip])
		advice = stun_ip != ""
	elif stun_ip == "":
		if opened:
			out.append("Internet: your router opened port %d, but the test servers did not answer, so it is not confirmed from outside." % _port)
		elif upnp_state == "failed":
			out.append("Internet: your router did not open port %d, and the test servers did not answer over UDP. A firewall may be blocking the game. Forward UDP %d here, or use Tailscale." % [
				_port, _port])
		else:
			out.append("Internet: the test servers did not answer over UDP. A firewall may be blocking the game.")
	elif nat_mapping == "varies":
		out.append("Internet: your router gives every connection its own port (symmetric NAT), so players outside will likely not get in. Use Tailscale, or forward UDP %d here." % _port)
	elif inbound == "reached":
		out.append("Internet: players outside can join you directly. A test packet from a stranger got in.")
	else:
		advice = true


		if opened and inbound == "silent" and stun_port == _port:
			out.append("Internet: your router says port %d is open, but a test packet from outside was kept out (the router's firewall, or your provider)." % _port)
		elif opened:
			out.append("Internet: your router opened port %d (not confirmed from outside)." % _port)
		elif upnp_state == "failed":
			out.append("Internet: your router did not open port %d (%s)." % [_port, upnp_why])
		else:
			out.append("Internet: players outside may not get straight in.")
	if advice:
		out.append("If a player's CONNECT gets no answer, their screen gives them a RETURN CODE: paste it below and press LET PLAYER IN.")
	if firewall_note != "":
		out.append(firewall_note)
	for at in punching:
		var p: Dictionary = punching[at]
		out.append("Letting in %s, %d s. They keep their JOIN page open." % [
			at, int((Time.get_ticks_msec() - int(p.at)) / 1000)])
	return out







func invite() -> String:
	if role != Role.HOST or _opening:
		return ""
	var opened: = upnp_state == "open" and public_ip != ""
	if stun_ip != "":
		var ports: Array[int] = []
		if opened and public_ip == stun_ip:
			ports.append(_port)
		if not ports.has(stun_port):
			ports.append(stun_port)
		return invite_code(stun_ip, ports[0], ports[1] if ports.size() > 1 else 0)
	if opened:
		return invite_code(public_ip, _port)
	var ts: = tailscale_ip()
	return invite_code(ts, _port) if ts != "" else ""



func invite_is_tailscale() -> bool:
	var code: = invite()
	return code != "" and decode_invite(code).begins_with(tailscale_ip() + ":")\
	and tailscale_ip() != ""




func let_in(code: String) -> String:
	var at: = decode_return(code)
	if at == "":
		if decode_invite(code) != "":
			return "That is an invite code. Paste the RETURN CODE your player's screen shows (it starts RET)."
		return "That is not a RETURN CODE. They look like RET-XXXXX-XXXXX."
	if role != Role.HOST:
		return "Press HOST first."
	var now: = Time.get_ticks_msec()
	punching[at] = {"until": now + int(LET_IN_S * 1000.0), "sent": 0, "at": now}
	_punch_t = 0.0
	print("[net] LET PLAYER IN: knocking at %s from port %d" % [at, _port])
	peers_changed.emit()
	return "Letting in %s. They keep their JOIN page open; it connects by itself." % at



func _tick_punch(delta: float) -> void :
	var en: = _enet()
	if en == null:
		return
	var conn: = en.host
	if conn == null:
		return
	var now: = Time.get_ticks_msec()
	if not punching.is_empty():
		_punch_t -= delta
		if _punch_t <= 0.0:
			_punch_t = PUNCH_EVERY_S
			var bytes: = PackedByteArray(NetNat.PUNCH)
			for at in punching.keys():
				var p: Dictionary = punching[at]
				if now > int(p.until):
					print("[net] LET PLAYER IN: %s never arrived" % at)
					punching.erase(at)
					peers_changed.emit()
					continue
				conn.socket_send(str(at).get_slice(":", 0), int(str(at).get_slice(":", 1)), bytes)
				p.sent = int(p.sent) + 1
	if not _keep.is_empty():
		_keep_t -= delta
		if _keep_t <= 0.0:
			_keep_t = KEEPALIVE_S
			var tx: = PackedByteArray()
			for i in 12:
				tx.append(randi() & 255)
			conn.socket_send(str(_keep[0]), int(_keep[1]), NetNat.request(tx))


static func tailscale_ip() -> String:
	for a in IP.get_local_addresses():
		var p: = a.split(".")
		if p.size() == 4 and int(p[0]) == 100 and int(p[1]) >= 64 and int(p[1]) <= 127:
			return a
	return ""



const INVITE_ALPHABET: = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"





static func invite_code(ip: String, port: int, port2: = 0) -> String:
	var s: = _pack(ip, port)
	if s == "":
		return ""
	var code: = "DFL-%s-%s" % [s.substr(0, 5), s.substr(5, 5)]
	if port2 > 0 and port2 != port:
		var v: = ((_nibble(ip, port) ^ _nibble16(port2)) << 16) | (port2 & 65535)
		var t: = ""
		for i in 4:
			t = INVITE_ALPHABET[v & 31] + t
			v >>= 5
		code += "-" + t
	return code




static func decode_invite(code: String) -> String:
	var all: = decode_invite_all(code)
	return all[0] if not all.is_empty() else ""



static func decode_invite_all(code: String) -> Array[String]:
	var out: Array[String] = []
	var c: = code.strip_edges().to_upper().replace(" ", "").replace("-", "")
	if not c.begins_with("DFL") or (c.length() != 13 and c.length() != 17):
		return out
	var at: = _unpack(c.substr(3, 10))
	if at == "":
		return out
	out.append(at)
	if c.length() == 17:
		var v: = 0
		for i in 4:
			var d: = INVITE_ALPHABET.find(c[13 + i])
			if d < 0:
				out.clear()
				return out
			v = (v << 5) | d
		var port2: = v & 65535
		var ip: = at.get_slice(":", 0)
		if (v >> 16) != (_nibble(ip, int(at.get_slice(":", 1))) ^ _nibble16(port2)) or port2 == 0:
			out.clear()
			return out
		out.append("%s:%d" % [ip, port2])
	return out




static func return_code_for(ip: String, port: int) -> String:
	var s: = _pack(ip, port)
	return "" if s == "" else "RET-%s-%s" % [s.substr(0, 5), s.substr(5, 5)]




static func decode_return(code: String) -> String:
	var c: = code.strip_edges().to_upper().replace(" ", "").replace("-", "")
	if not c.begins_with("RET") or c.length() != 13:
		return ""
	var at: = _unpack(c.substr(3, 10))
	if at == "":
		return ""
	var a: = int(at.get_slice(".", 0))
	if a == 0 or a >= 224 or int(at.get_slice(":", 1)) == 0:
		return ""
	return at


static func _pack(ip: String, port: int) -> String:
	var p: = ip.split(".")
	if p.size() != 4 or not ip.is_valid_ip_address():
		return ""
	var v: = 0
	for i in 4:
		v = (v << 8) | (int(p[i]) & 255)
	v = (v << 16) | (port & 65535)
	var s: = ""
	for i in 10:
		s = INVITE_ALPHABET[v & 31] + s
		v >>= 5
	return s


static func _unpack(s: String) -> String:
	if s.length() != 10:
		return ""
	var v: = 0
	for i in s.length():
		var d: = INVITE_ALPHABET.find(s[i])
		if d < 0:
			return ""
		v = (v << 5) | d

	if v >> 48 != 0:
		return ""
	var port: = v & 65535
	v >>= 16
	return "%d.%d.%d.%d:%d" % [(v >> 24) & 255, (v >> 16) & 255, (v >> 8) & 255, v & 255, port]


static func _nibble(ip: String, port: int) -> int:
	var n: = _nibble16(port)
	for part in ip.split("."):
		var b: = int(part) & 255
		n ^= (b >> 4) ^ (b & 15)
	return n & 15


static func _nibble16(v: int) -> int:
	return ((v >> 12) ^ (v >> 8) ^ (v >> 4) ^ v) & 15



static func local_address(ip: String) -> bool:
	if not ip.is_valid_ip_address() or ip.contains(":"):
		return false
	return _shared_address(ip)






func send_chat(text: String) -> String:
	text = clean_chat(text)
	if text == "":
		return ""
	if role == Role.HOST:
		var who: = clean_name(my_name)
		print("[chat] %s: %s" % [who, text])
		_relay_chat(1, who, text, 0)
		chat.emit(1, who, int(team_of.call(1)), text)
		return text
	if role == Role.CLIENT and stage >= Stage.WAITING:
		var b: = packet(Msg.CHAT)
		b.put_utf8_string(text)
		send(b, 1)
		return text
	return ""



func _relay_chat(from_id: int, who: String, text: String, except: int) -> void :
	var b: = packet(Msg.CHAT)
	b.put_u32(from_id)
	b.put_u8(int(team_of.call(from_id)) & 255)
	b.put_utf8_string(who)
	b.put_utf8_string(text)
	for id in clients:
		if id != except and clients[id].stage >= Stage.WAITING:
			send(b, id)


func _on_chat(from: int, b: StreamPeerBuffer) -> void :
	if role == Role.HOST:
		if not clients.has(from) or clients[from].stage < Stage.WAITING:
			return
		var text: = clean_chat(b.get_utf8_string())
		if text == "" or not _chat_allowed(from):
			return
		var who: = clean_name(str(clients[from].name))
		print("[chat] %s: %s" % [who, text])

		_relay_chat(from, who, text, 0)
		chat.emit(from, who, int(team_of.call(from)), text)
	elif role == Role.CLIENT and b.get_size() >= 6:
		var id: = b.get_u32()
		var team: = b.get_u8()
		var who: = clean_name(b.get_utf8_string())
		var text: = clean_chat(b.get_utf8_string())
		if text != "":
			chat.emit(id, who, team, text)



func _chat_allowed(id: int) -> bool:
	var now: = Time.get_ticks_msec()
	var times: Array = _chat_times.get(id, [])
	while not times.is_empty() and now - int(times[0]) > CHAT_WINDOW_MS:
		times.pop_front()
	if times.size() >= CHAT_BURST:
		return false
	times.append(now)
	_chat_times[id] = times
	return true






static func clean_chat(t: String) -> String:
	var out: = ""
	for i in t.length():
		var c: = t.unicode_at(i)
		if c < 32 or c == 127 or (c >= 128 and c < 160) or c == 8232 or c == 8233\
		or (c >= 8203 and c <= 8207) or (c >= 8234 and c <= 8238)\
		or (c >= 8294 and c <= 8297) or c == 65279:
			out += " "
		else:
			out += t[i]
	out = out.strip_edges()
	while out.contains("  "):
		out = out.replace("  ", " ")
	return out.left(CHAT_MAX).strip_edges()


static func clean_name(t: String) -> String:
	var n: = clean_chat(t).left(24)
	return n if n != "" else "Player"





static func address_line() -> String:
	var lan: Array[String] = []
	var tail: Array[String] = []
	for a in IP.get_local_addresses():
		if a.contains(":") or a.begins_with("127.") or a.begins_with("169.254."):
			continue
		var p: = a.split(".")
		if p.size() == 4 and int(p[0]) == 100 and int(p[1]) >= 64 and int(p[1]) <= 127:
			tail.append(a)
		else:
			lan.append(a)
	var out: Array[String] = []
	if not lan.is_empty():
		out.append("LAN " + ", ".join(lan))
	if not tail.is_empty():
		out.append("Tailscale " + ", ".join(tail))
	return "   ".join(out) if not out.is_empty() else "no network address found"





func _steam_name() -> void :
	if OS.get_environment("DEFILADE_NAME") != "":
		return
	if SteamLink.i != null and str(SteamLink.i.my_name) != "":
		my_name = str(SteamLink.i.my_name).left(24)


static func _machine_name() -> String:
	for k in ["DEFILADE_NAME", "COMPUTERNAME", "USER", "USERNAME"]:
		var v: = OS.get_environment(k)
		if v != "":
			return v.left(24)
	return "Player"


func _say(text: String) -> void :
	last_status = text
	status.emit(text)



func take_stats() -> Dictionary:
	var secs: = maxf(_stats_t, 0.001)
	var out: = {"secs": secs, "rtt": rtt_ms, "out": {}, "in": {}}
	for k in _sent:
		out.out[_kind_name(k)] = _sent[k] / secs
	for k in _recv:
		out["in"][_kind_name(k)] = _recv[k] / secs
	_sent.clear()
	_recv.clear()
	_stats_t = 0.0
	return out


static func _kind_name(k: int) -> String:
	var keys: = Msg.keys()
	for n in keys:
		if Msg[n] == k:
			return n.to_lower()
	return str(k)
