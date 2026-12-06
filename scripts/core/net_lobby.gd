class_name NetLobby
extends Node



































signal changed()
signal list_changed()

signal starting()





signal ready_to_join()
signal failed(why: String)

const SEATS: Array[String] = ["w1", "w2", "e1", "e2", "w3", "e3", "w4", "e4", "w5", "e5", "w6", "e6", "w7", "e7", 
	"w8", "e8", "w9", "e9", "w10", "e10", 
	"x1", "x2", "x3", "x4", "x5", "y1", "y2", "y3", "y4", "y5", "z1", "z2", "z3", "z4", "z5", 
	"v1"]
const MAX_MEMBERS: = 4



const ROYALE_MEMBERS: = 20
const ROYALE_ORDER: Array[String] = ["w1", "e1", "w2", "e2", "w3", "e3", "w4", "e4", "w5", "e5", "w6", "e6", "w7", "e7", 
	"w8", "e8", "w9", "e9", "w10", "e10"]




const HUNT_MEMBERS: = 10
const LIST_EVERY: = 4.0
const CHAT_KEEP: = 8

static var i: NetLobby = null

var link: SteamLink = null

var lobby: = 0
var owner_id: = 0

var seats: = {}

var members: = {}



var colours: = {}
var state: = "open"
var host_id: = 0

var games: Array = []
var listing: = false

var lines: Array = []
var status: = ""
var public: = true
var _list_t: = 0.0
var _pending: = 0
var _set_up: = false



const LOBBY_HOST: = preload("res://scripts/core/lobby_host.gd")
var hosting: = {}

var _honoured: = {}









static var old_rejoin: = UserArgs.args.has("--oldrejoinseat")
var _match_seats: = {}

var seats_given_back: = 0
















static var remember: bool = not UserArgs.args.has("--oldlobbyasks")
const WORDS_KEEP_MS: = 2000
var _words: = {}

var _words_of: = 0
var _words_at: = 0

var steam_asks: = 0


func _init() -> void :
	for s in SEATS:
		seats[s] = 0


func _ready() -> void :

	process_mode = Node.PROCESS_MODE_ALWAYS
	if not _set_up:
		setup(link if link != null else SteamLink.i)




func setup(with: SteamLink) -> void :
	if _set_up or with == null:
		return
	link = with
	_set_up = true
	link.lobby_created.connect(_on_created)
	link.lobby_joined.connect(_on_joined)
	link.lobby_match_list.connect(_on_list)
	link.lobby_chat_update.connect(_on_chat_update)
	link.lobby_data_update.connect(_on_data_update)
	link.join_requested.connect( func(l: int, _f: int) -> void : join(l))
	link.persona_state_change.connect( func(_id: int, _f: int) -> void : _read_members())
	link.lobby_message.connect(_on_message)
	if link.launch_lobby != 0:
		var l: = link.launch_lobby
		link.launch_lobby = 0
		join(l)


func on() -> bool:
	return link != null and link.on


func in_lobby() -> bool:
	return lobby != 0


func i_am_owner() -> bool:
	return lobby != 0 and owner_id == link.my_id




func i_am_host() -> bool:
	return LOBBY_HOST.is_host(self)


func my_seat() -> String:
	return seat_of(link.my_id) if link != null else ""



func seat_of(steam_id: int) -> String:
	for s in SEATS:
		if int(seats[s]) == steam_id and steam_id != 0:
			return s
	return ""



static func side_of(seat: String) -> int:
	if i != null and is_instance_valid(i) and i.royale():
		return ROYALE_ORDER.find(seat)
	if i != null and is_instance_valid(i) and i.hunt():
		return PlayerColour.seat_side(seat)


	var sd: int = MatchSeats.seat_side(seat)
	if sd >= 2:
		return sd
	return 1 if seat.begins_with("e") else 0


static func force_of(seat: String) -> int:
	if i != null and is_instance_valid(i) and i.royale():
		return 0
	if i != null and is_instance_valid(i) and i.hunt():
		return PlayerColour.seat_force(seat)
	if i != null and is_instance_valid(i) and i.sandbox():
		return 0

	return MatchSeats.seat_place(seat) if seat.length() >= 2 and seat.substr(1).is_valid_int() else 0



static func royale_seats() -> Array[String]:
	if RoyaleRules.offered():
		var out: Array[String] = []
		out.assign(ROYALE_ORDER.slice(0, RoyaleRules.SQUADS))
		return out
	return ROYALE_ORDER



func seats_now() -> Array[String]:
	if royale():
		return royale_seats()
	if hunt():
		var lay: = hunt_layout()
		return HuntSlots.seats_for(lay.x, lay.y)
	if sandbox():
		return SandboxLobby.SEATS


	if rts() and MatchSeats.on:
		var lay: = RtsLobby.layout(self)
		return MatchSeats.seats(lay.x, lay.y)

	var out: Array[String] = MatchSeats.seats(2, front_seats())
	return out




func front_game() -> bool:
	return not royale() and not hunt() and not sandbox() and not rts()




const KEY_FRONT_SEATS: = "flay"




static var front_three_on: bool = not UserArgs.args.has("--nofrontthree")


func front_seats() -> int:
	if not front_three_on or not MatchSeats.on or lobby == 0 or link == null or not front_game():
		return 2
	return 3 if String(_word(KEY_FRONT_SEATS)) == "3" else 2


func step_front_seats() -> void :
	if not i_am_owner() or not front_game():
		return
	_put(KEY_FRONT_SEATS, "2" if front_seats() == 3 else "3")
	fit_members()
	_arbitrate()
	changed.emit()



func side_members(side: int) -> Array[int]:
	var out: Array[int] = []
	for s in SEATS:
		if side_of(s) == side and int(seats[s]) != 0:
			out.append(int(seats[s]))
	return out



func mode() -> String:
	var w: = side_members(0).size()
	var e: = side_members(1).size()

	var more: = 0
	var more_sides: = 0
	if rts() and RtsLobby.three(self):
		for sd in range(2, RtsLobby.layout(self).x):
			var here: = side_members(sd).size()
			more += here
			more_sides += int(here > 0)
	if w + e + more == 0:
		return ""
	return "PvP" if int(w > 0) + int(e > 0) + more_sides >= 2 else "CO-OP"


func name_of(steam_id: int) -> String:
	if members.has(steam_id):
		var n: = str(members[steam_id].get("name", ""))
		if n != "":
			return n
	var n2: = link.name_of(steam_id) if link != null else ""
	return n2 if n2 != "" else "a player"





func fog() -> bool:
	return lobby == 0 or link == null or _word("fog") != "0"


func set_fog(on_: bool) -> void :
	if not i_am_owner():
		return
	_put("fog", "1" if on_ else "0")
	changed.emit()





func conquest() -> bool:
	return lobby != 0 and link != null and _word("cq") == "1" and not assault()\
	and not LobbyGames.front_generated(self)


func set_conquest(on_: bool) -> void :
	if not i_am_owner():
		return
	_put("cq", "1" if on_ else "0")
	changed.emit()




const FOG_WORDS: = ["OFF", "ON", "BLACK"]


func fog_level() -> int:
	if lobby == 0 or link == null:
		return 1
	var v: = String(_word("fog"))
	return 0 if v == "0" else (2 if v == "2" and not BlackFog.off else 1)


func black() -> bool:
	return fog_level() == 2



func step_fog() -> void :
	if not i_am_owner():
		return
	var nx: = (fog_level() + 1) % (2 if BlackFog.off else 3)
	_put("fog", str(nx))
	changed.emit()




func map_word() -> String:
	var m: = "" if lobby == 0 or link == null else String(_word("map"))
	return m if m != "" else String(CampaignPage.START_WORD.onemap)




func assault() -> bool:
	return map_word() == CityAssault.WORD or soviet() or industrial()


func set_assault(on_: bool) -> void :
	if not i_am_owner():
		return
	_put("map", CityAssault.WORD if on_ else String(CampaignPage.START_WORD.onemap))
	changed.emit()





func soviet() -> bool:
	return map_word() == SovietCity.WORD


func set_soviet(on_: bool) -> void :
	if not i_am_owner():
		return
	_put("map", SovietCity.WORD if on_ else String(CampaignPage.START_WORD.onemap))
	changed.emit()





func industrial() -> bool:
	return map_word() == IndustrialTown.WORD


func set_industrial(on_: bool) -> void :
	if not i_am_owner():
		return
	_put("map", IndustrialTown.WORD if on_ else String(CampaignPage.START_WORD.onemap))
	changed.emit()




func capital() -> bool:
	return map_word() == String(preload("res://scripts/world/capital.gd").WORD)





func real_east() -> bool:
	return map_word() == String(preload("res://scripts/world/real_east.gd").WORD)



func desert() -> bool:
	return DesertMap.offered() and (map_word() == DesertMap.WORD or desert_river())



func desert_river() -> bool:
	return DesertRiver.offered() and map_word() == DesertRiver.WORD



func hunt() -> bool:
	return Hunt.enabled and (map_word() == Hunt.WORD or defend())





func defend() -> bool:
	return Defend.enabled and Hunt.enabled and map_word() == Defend.WORD



func hunt_layout() -> Vector2i:
	if defend():
		return Vector2i(2, Defend.SEATS)
	var t: = 2
	var z: = 5
	if lobby != 0 and link != null:
		var parts: = String(_word("hlayout")).split(",")
		if parts.size() == 2:
			t = clampi(int(parts[0]), 2, HuntSlots.MOST_TEAMS)
			z = clampi(int(parts[1]), 1, HuntSlots.most_size(t))
	return Vector2i(t, z)



func step_hunt_layout() -> void :
	if not i_am_owner():
		return
	var lay: = HuntSlots.next_layout(hunt_layout().x, hunt_layout().y)
	_set_layout(lay.x, lay.y)



func step_hunt_teams() -> void :
	if not i_am_owner():
		return
	var lay: = hunt_layout()
	var t: = lay.x + 1 if lay.x < HuntSlots.MOST_TEAMS else 2
	_set_layout(t, mini(lay.y, HuntSlots.most_size(t)))


func step_hunt_size() -> void :
	if not i_am_owner():
		return
	var lay: = hunt_layout()
	_set_layout(lay.x, lay.y + 1 if lay.y < HuntSlots.most_size(lay.x) else 1)


func _set_layout(t: int, z: int) -> void :
	_put("hlayout", "%d,%d" % [t, z])

	var ai: = Array(ai_seats()).filter( func(x): return HuntSlots.in_layout(String(x), t, z))
	_put("ai", ",".join(PackedStringArray(ai)))
	_arbitrate()
	changed.emit()



func hunt_teams_in_play() -> int:
	var n: = 0
	for k in hunt_layout().x:
		if hunt_in_play(k) > 0:
			n += 1
	return n



func ai_seats() -> PackedStringArray:
	if lobby == 0 or link == null:
		return PackedStringArray()
	return String(_word("ai")).split(",", false)


func ai_seat(seat: String) -> bool:
	return hunt() and ai_seats().has(seat)



func step_ai(side: int) -> void :
	if not i_am_owner() or not hunt():
		return
	var ai: = Array(ai_seats())
	var open: Array = []
	var size: = hunt_layout().y
	for f in range(size - 1, -1, -1):
		var s: = PlayerColour.seat_of(side, f)
		if int(seats.get(s, 0)) == 0 and not ai.has(s):
			open.append(s)
	if open.is_empty():
		for f in PlayerColour.SEATS:
			ai.erase(PlayerColour.seat_of(side, f))
	else:
		ai.append(open[0])
	_put("ai", ",".join(PackedStringArray(ai)))
	changed.emit()


func ai_on(side: int) -> int:
	var n: = 0
	for s in ai_seats():
		if side_of(s) == side:
			n += 1
	return n



func hunt_in_play(side: int) -> int:
	return side_members(side).size() + ai_on(side)


func hunt_cap(seat: String) -> int:
	if defend():
		var nd: = maxi(hunt_in_play(0), 1)
		if side_of(seat) == 0:
			return DefendWaves.def_cap(nd)
		return Defend.att_men_for(nd, float(DefendSetup.of_lobby(self).strength) / 100.0) / maxi(hunt_in_play(1), 1)
	return HuntSlots.share(maxi(hunt_teams_in_play(), 2), hunt_in_play(side_of(seat)))



func royale_desert() -> bool:
	return DesertMap.offered() and lobby != 0 and link != null\
	and String(_word("rground")) in ["desert", "desertriver"]



func royale_river() -> bool:
	return DesertRiver.offered() and lobby != 0 and link != null\
	and String(_word("rground")) == "desertriver"


func step_royale_ground() -> void :
	if not i_am_owner() or not DesertMap.offered():
		return

	var nx: = "desert"
	if royale_river():
		nx = "snow"
	elif royale_desert():
		nx = "desertriver" if DesertRiver.offered() else "snow"
	_put("rground", nx)
	changed.emit()



func hunt_ground() -> int:
	if lobby == 0 or link == null or String(_word("hground")) == "":
		return -1
	return int(_word("hground"))


func step_hunt_ground() -> void :
	if not i_am_owner():
		return
	_put("hground", str(HuntPage.next_ground(hunt_ground())))
	changed.emit()



func army_of(steam_id: int) -> Army:
	if lobby == 0 or link == null:
		return Army.new()
	return HuntSlots.army_from_text(String(link.member_data(lobby, steam_id, "army")))


func set_my_army(a: Army) -> void :
	if lobby == 0 or link == null:
		return
	link.set_member_data(lobby, "army", HuntSlots.army_text(a))
	changed.emit()



func sandbox() -> bool:
	return SandboxLobby.enabled and map_word() == SandboxLobby.WORD



func royale() -> bool:
	return Royale.enabled and map_word() == Royale.WORD



func rts() -> bool:

	return RtsLobby.enabled and (map_word() == RtsLobby.WORD or (InfantryMode.enabled and map_word() == InfantryMode.WORD))



func rts_data(key: String) -> String:
	return "" if lobby == 0 or link == null else String(_word(key))


func set_rts_data(key: String, value: String) -> void :
	if not i_am_owner():
		return
	_put(key, value)
	changed.emit()




func next_map() -> void :
	if not i_am_owner():
		return
	var order: Array[String] = [String(CampaignPage.START_WORD.onemap), CityAssault.WORD]
	if Royale.enabled:
		order.append(Royale.WORD)
	if Hunt.enabled:
		order.append(Hunt.WORD)
	if SandboxLobby.enabled:
		order.append(SandboxLobby.WORD)
	if RtsLobby.enabled:
		order.append(RtsLobby.WORD)
	if DesertMap.offered():
		order.append(DesertMap.WORD)
	if DesertRiver.offered():
		order.append(DesertRiver.WORD)


	order.append(SovietCity.WORD)


	if IndustrialTown.offered:
		order.append(IndustrialTown.WORD)
	if Hunt.enabled and Defend.enabled:
		order.append(Defend.WORD)
	var nx: String = order[(order.find(map_word()) + 1) % order.size()]
	set_map_word(nx, true)





func set_map_word(nx: String, defaults: = true) -> void :
	if not i_am_owner():
		return
	_put("map", nx)

	if defaults:
		_put("fog", "0" if nx == Royale.WORD or nx == SandboxLobby.WORD else "1")

	link.set_member_limit(lobby, (RoyaleRules.SQUADS if RoyaleRules.offered() else ROYALE_MEMBERS) if nx == Royale.WORD else (HUNT_MEMBERS if nx == Hunt.WORD
		else (SandboxLobby.MEMBERS if nx == SandboxLobby.WORD else MAX_MEMBERS)))
	if nx == Defend.WORD:
		link.set_member_limit(lobby, Defend.MEMBERS)
	fit_members()
	changed.emit()


func is_ready(steam_id: int) -> bool:
	if steam_id == owner_id:
		return true
	return members.has(steam_id) and str(members[steam_id].get("ready", "0")) == "1"





func host(is_public: = true) -> void :
	if not on() or lobby != 0:
		return
	public = is_public
	status = "Opening a lobby ..."
	changed.emit()
	link.create_lobby(is_public, MAX_MEMBERS)


func join(id: int) -> void :
	if not on() or id == 0:
		return
	if lobby != 0:
		leave()
	_pending = id
	status = "Joining ..."
	changed.emit()
	link.join_lobby(id)


func leave() -> void :
	if lobby != 0:
		link.leave_lobby(lobby)
	_clear()
	status = ""
	changed.emit()



func take_seat(seat: String) -> void :
	if lobby == 0 or not seats.has(seat):
		return
	if ai_seat(seat):
		return
	if int(seats[seat]) != 0 and int(seats[seat]) != link.my_id:
		return
	link.set_member_data(lobby, "want", seat)
	if i_am_owner():
		_arbitrate()


func set_ready(on_: bool) -> void :
	if lobby == 0:
		return
	link.set_member_data(lobby, "ready", "1" if on_ else "0")
	_read_members()



func start() -> String:
	var why: = can_start()
	if why != "":
		return why

	host_id = LOBBY_HOST.on_start(self)
	_put("host_id", str(host_id))
	_put("state", "starting")
	state = "starting"
	_remember_seats()
	starting.emit()
	changed.emit()
	return ""



func ready_to_join_now() -> void :

	if lobby != 0 and LOBBY_HOST.says(self, "ready"):
		return
	if lobby == 0 or not i_am_owner():
		return
	_put("state", "ready")
	state = "ready"
	changed.emit()



func playing_now() -> void :
	if lobby != 0 and LOBBY_HOST.says(self, "playing"):
		return
	if lobby == 0 or not i_am_owner():
		return
	_put("state", "playing")
	state = "playing"
	changed.emit()



func joinable_now() -> bool:

	return lobby != 0 and not i_am_host() and (state == "ready" or state == "playing") and host_id != 0


func can_start() -> String:
	if lobby == 0:
		return "Not in a lobby."
	if not i_am_owner():
		return "Only the host starts the match."

	var on_other: = String(LOBBY_HOST.busy(self))
	if on_other != "":
		return on_other
	if my_seat() == "":
		return "Take a seat first."
	if defend() and hunt_teams_in_play() < 2:
		return "Each side needs a player or the AI."
	if hunt() and hunt_teams_in_play() < 2:
		return "Two teams need a player or the AI."
	for s in SEATS:
		var id: = int(seats[s])
		if id != 0 and not is_ready(s_id(id)):
			return "Waiting for %s to be ready." % name_of(id)
	return ""


static func s_id(id: int) -> int:
	return id



func reopen() -> void :

	if lobby != 0 and LOBBY_HOST.reopen(self):
		return
	if lobby != 0 and i_am_owner():
		_put("state", "open")
	state = "open"
	_match_seats.clear()
	changed.emit()


func invite() -> void :
	if lobby != 0:
		link.invite_dialog(lobby)


func say(text: String) -> void :
	text = text.strip_edges().left(120)
	if lobby != 0 and text != "":
		link.say_in_lobby(lobby, text)


func refresh_list() -> void :
	if on():
		link.request_lobbies()




func _on_created(result: int, id: int) -> void :
	if result != 1:
		status = "Steam could not open a lobby (%d)." % result
		failed.emit(status)
		changed.emit()
		return
	lobby = id
	_forget()
	owner_id = link.my_id
	state = "open"
	_put("game", "defilade")
	_put("build", BuildStamp.label())
	_put("host", link.my_name)
	_put("state", "open")
	_put("map", String(CampaignPage.START_WORD.onemap))
	LOBBY_HOST.entered(self)
	link.set_member_data(lobby, "want", "w1")
	link.set_member_data(lobby, "ready", "1")
	status = ""
	_read_members()
	_arbitrate()
	print("[lobby] opened %d" % lobby)


func _on_joined(id: int, _permissions: int, _locked: bool, response: int) -> void :
	if response != SteamLink.ENTER_OK:
		if _pending == id:
			_pending = 0
			status = "Could not join that game (%d)." % response
			failed.emit(status)
			changed.emit()
		return
	if lobby == id:

		return
	_pending = 0
	lobby = id
	_forget()
	owner_id = link.owner_of(id)
	status = ""
	LOBBY_HOST.entered(self)
	link.set_member_data(lobby, "ready", "0")
	_read_lobby()
	_read_members()


	print("[lobby] joined %d (owner_id %d)" % [lobby, owner_id])
	changed.emit()


func _on_list(ids: Array) -> void :
	games.clear()
	var mine: = BuildStamp.label()
	for raw in ids:
		var id: = int(raw)
		var st: = link.lobby_data(id, "state")
		var b: = link.lobby_data(id, "build")
		games.append({"id": id, "host": link.lobby_data(id, "host"), "n": link.members_of(id).size(), 
			"build": b, "same": b == mine, "state": st if st != "" else "open", 
			"mode": _mode_from(link.lobby_data(id, "seats")), "map": link.lobby_data(id, "map")})
	list_changed.emit()


func _on_chat_update(id: int, changed_id: int, _maker: int, chat_state: int) -> void :
	if id != lobby:
		return
	if chat_state & (SteamLink.CHAT_LEFT | SteamLink.CHAT_DISCONNECTED | SteamLink.CHAT_KICKED
			| SteamLink.CHAT_BANNED):
		members.erase(changed_id)
		if changed_id == owner_id:
			owner_id = link.owner_of(lobby)
	_read_members()
	if i_am_owner():
		_arbitrate()
	LOBBY_HOST.mirror(self)
	changed.emit()


func _on_data_update(_success: int, id: int, _member: int) -> void :
	if id != lobby:
		return

	_forget()
	var was: = state
	_read_lobby()
	_read_members()
	if i_am_owner():
		_arbitrate()
	LOBBY_HOST.heard(self, was)
	if state == "starting" and was != "starting" and not i_am_owner():
		starting.emit()
	if (state == "ready" or state == "playing") and was != "ready" and was != "playing" and not i_am_owner():
		ready_to_join.emit()
	LOBBY_HOST.mirror(self)
	changed.emit()


func _on_message(id: int, user: int, message: String, _type: int) -> void :
	if id != lobby:
		return
	lines.append([name_of(user), message.left(120)])
	while lines.size() > CHAT_KEEP:
		lines.pop_front()
	changed.emit()


func _process(delta: float) -> void :
	if not listing or not on():
		return
	_list_t -= delta
	if _list_t <= 0.0:
		_list_t = LIST_EVERY
		refresh_list()






func _word(key: String) -> String:
	if lobby == 0 or link == null:
		return ""
	if remember:
		var now: = Time.get_ticks_msec()
		if _words_of != lobby or now - _words_at > WORDS_KEEP_MS:
			_words.clear()
			_words_of = lobby
			_words_at = now
		var got = _words.get(key)
		if got != null:
			return String(got)
	steam_asks += 1
	var v: = String(link.lobby_data(lobby, key))
	if remember:
		_words[key] = v
	return v




func _put(key: String, value: String) -> void :


	if LOBBY_HOST.locked(self, key):
		return
	link.set_lobby_data(lobby, key, value)
	_words.erase(key)



func _forget() -> void :
	_words.clear()


func _clear() -> void :
	_forget()
	_honoured.clear()
	_match_seats.clear()
	lobby = 0
	owner_id = 0
	host_id = 0
	state = "open"
	members.clear()
	colours.clear()
	lines.clear()
	for s in SEATS:
		seats[s] = 0


func _read_lobby() -> void :
	if lobby == 0:
		return
	owner_id = link.owner_of(lobby)
	state = _word("state")
	if state == "":
		state = "open"
	host_id = int(_word("host_id"))
	_parse_seats(_word("seats"))
	colours = PlayerColour.picks_from(_word("colours"))


func _parse_seats(text: String) -> void :
	for s in SEATS:
		seats[s] = 0
	for part in text.split(",", false):
		var k: = part.get_slice(":", 0)
		if seats.has(k):
			seats[k] = int(part.get_slice(":", 1))


static func _mode_from(text: String) -> String:

	var teams: = {}
	for part in text.split(",", false):
		if int(part.get_slice(":", 1)) == 0:
			continue
		teams[part.left(1)] = true
	if teams.is_empty():
		return ""
	return "PvP" if teams.size() > 1 else "CO-OP"


func _read_members() -> void :
	if lobby == 0:
		return
	var seen: = {}
	for sid in link.members_of(lobby):
		seen[sid] = true
		if not members.has(sid):
			members[sid] = {"name": "", "want": "", "ready": "0"}
		var m: Dictionary = members[sid]
		var n: = link.name_of(sid)
		if n != "":
			m.name = n
		m.want = link.member_data(lobby, sid, "want")
		m.ready = link.member_data(lobby, sid, "ready")
		m.colour = link.member_data(lobby, sid, "colour")
	for sid in members.keys():
		if not seen.has(sid):
			members.erase(sid)
	LOBBY_HOST.read_members(self)
	changed.emit()



func next_open(seat: String) -> String:
	var order: = seats_now()
	var at: = order.find(seat)
	for k in range(1, order.size()):
		var s: String = order[(at + k) % order.size()]
		if int(seats.get(s, 0)) == 0:
			return s
	return ""



func _first_open_default() -> String:
	if hunt():
		var lay: = hunt_layout()
		var sides_by: Array = range(lay.x)
		sides_by.sort_custom( func(a, b) -> bool: return hunt_in_play(a) < hunt_in_play(b) or (hunt_in_play(a) == hunt_in_play(b) and a < b))
		for sd in sides_by:
			for f in lay.y:
				var hs: = PlayerColour.seat_of(int(sd), f)
				if int(seats[hs]) == 0 and not ai_seat(hs):
					return hs
		return ""
	if royale():
		for s in royale_seats():
			if int(seats[s]) == 0:
				return s
		return ""
	var w: = side_members(0).size()
	var e: = side_members(1).size()
	var order: Array[String] = []
	order.assign(["w1", "w2", "e1", "e2"] if w >= e else ["e1", "e2", "w1", "w2"])

	if front_seats() == 3:
		order.assign(["w1", "w2", "w3", "e1", "e2", "e3"] if w >= e else ["e1", "e2", "e3", "w1", "w2", "w3"])


	if rts() and MatchSeats.on:
		var lay: = RtsLobby.layout(self)
		var sides_by: Array = range(lay.x)
		sides_by.sort_custom( func(a: int, b: int) -> bool:
			var na: = side_members(a).size()
			var nb: = side_members(b).size()
			return na > nb or (na == nb and a < b))
		order.clear()
		for sd: int in sides_by:
			for f in lay.y:
				order.append(MatchSeats.seat_name(sd, f))
	for s in order:
		if int(seats[s]) == 0:
			return s
	return ""





func _arbitrate() -> void :
	if lobby == 0 or not i_am_owner():
		return
	var before: = _seats_text()
	var have_now: = seats_now()
	for s in SEATS:
		if int(seats[s]) != 0 and ( not members.has(int(seats[s])) or not have_now.has(s)):
			seats[s] = 0


	for sid in members:
		var want: = str(members[sid].get("want", ""))
		var have: = seat_of(sid)
		if want == "" or str(_honoured.get(sid, "")) == want:
			continue
		_honoured[sid] = want
		if have_now.has(want) and want != have and int(seats[want]) == 0 and not ai_seat(want):
			if have != "":
				seats[have] = 0
			seats[want] = sid
	var running: = state == "starting" or state == "ready" or state == "playing"
	for sid in members:
		if seat_of(sid) == "":

			var s: = ""
			var back: = str(_match_seats.get(sid, "")) if running and not old_rejoin else ""
			if back != "" and have_now.has(back) and int(seats[back]) == 0 and not ai_seat(back):
				s = back
				seats_given_back += 1
				print("[lobby] %s is back: seat %s again" % [name_of(sid), back])
			else:
				s = _first_open_default()
			if s != "":
				seats[s] = sid
	_remember_seats()
	var after: = _seats_text()
	if after != before:
		_put("seats", after)
		changed.emit()
	_settle_colours()



func _remember_seats() -> void :
	if state != "starting" and state != "ready" and state != "playing":
		_match_seats.clear()
		return
	for s in SEATS:
		if int(seats[s]) != 0:
			_match_seats[int(seats[s])] = s


func _seats_text() -> String:
	var parts: PackedStringArray = []
	for s in SEATS:
		parts.append("%s:%d" % [s, int(seats[s])])
	return ",".join(parts)






func colours_offered() -> bool:
	return PlayerColour.pick_on and PlayerColour.enabled and lobby != 0 and not royale() and not sandbox()



func colour_at(seat: String) -> int:
	if not colours_offered():
		return -1
	return int(colours.get(seat, -1))





func _deal() -> void :
	if lobby == 0 or royale() or hunt():
		return
	if rts() and MatchSeats.on:
		var lay: = RtsLobby.layout(self)
		PlayerColour.deal_seats(RtsLobby.armies(self), lay.x, lay.y)
	else:
		PlayerColour.deal_seats([], 2, 1)



func my_colour() -> int:
	var seat: = my_seat()
	if seat == "":
		return -1
	_deal()
	var p: = colour_at(seat)
	return p if p >= 0 else PlayerColour.dealt(side_of(seat), force_of(seat))



func step_my_colour(dir: = 1) -> void :
	var seat: = my_seat()
	if seat == "" or not colours_offered():
		return
	var worn: = _worn_but(seat)
	var now: = my_colour()
	for k in range(1, PlayerColour.PALETTE):
		var p: = posmod(now + dir * k, PlayerColour.PALETTE)
		if not worn.has(p):
			link.set_member_data(lobby, "colour", str(p))
			_read_members()
			if i_am_owner():
				_settle_colours()
				changed.emit()
			return



func _worn_but(seat: String) -> Dictionary:
	_deal()
	var worn: = {}
	for s in _ai_held():
		if s != seat:
			worn[PlayerColour.dealt(side_of(s), force_of(s))] = true
	for s in seats_now():
		if s == seat or int(seats.get(s, 0)) == 0:
			continue
		var p: = colour_at(s)
		worn[p if p >= 0 else PlayerColour.dealt(side_of(s), force_of(s))] = true
	return worn




func _ai_held() -> Array[String]:
	var out: Array[String] = []
	if hunt():
		for s in ai_seats():
			out.append(String(s))
		return out

	if rts() and MatchSeats.on:
		for s: String in RtsLobby.book(self).general:
			out.append(s)
		return out
	for side in 2:
		if side_members(side).is_empty():
			var n: = maxi(1, side_members(1 - side).size()) if rts() else 1
			for f in mini(n, 2):
				out.append(PlayerColour.seat_of(side, f))
	return out




func fit_members() -> void :
	if lobby == 0 or link == null or not i_am_owner() or not (rts() or front_game()):
		return
	link.set_member_limit(lobby, maxi(MAX_MEMBERS, seats_now().size()))





func _settle_colours() -> void :
	if lobby == 0 or not i_am_owner():
		return
	_deal()
	var out: = {}
	var chose: = false
	for s in seats_now():
		var id: = int(seats.get(s, 0))
		if id != 0 and members.has(id) and str(members[id].get("colour", "")) != "":
			chose = true
	if chose and colours_offered():
		var worn: = {}
		for s in _ai_held():
			var d: = PlayerColour.dealt(side_of(s), force_of(s))
			if not worn.has(d):
				worn[d] = s
				out[s] = d
		var order: = seats_now()
		for s in order:
			var id: = int(seats.get(s, 0))
			if id == 0 or not members.has(id):
				continue
			var want: = str(members[id].get("colour", ""))
			if want == "" or not want.is_valid_int():
				continue
			var p: = clampi(int(want), 0, PlayerColour.PALETTE - 1)
			if not worn.has(p):
				worn[p] = s
				out[s] = p
		for s in order:
			if int(seats.get(s, 0)) == 0 or out.has(s):
				continue
			var d: = PlayerColour.dealt(side_of(s), force_of(s))
			if worn.has(d):
				for p in PlayerColour.PALETTE:
					if not worn.has(p):
						d = p
						break
			worn[d] = s
			out[s] = d
	var text: = PlayerColour.picks_text(out)
	colours = out
	if text != _word("colours"):
		_put("colours", text)
		changed.emit()
