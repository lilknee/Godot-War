class_name SteamLink
extends Node































const EARLY_ACCESS: = preload("res://scripts/core/early_access.gd")


const PLAYTEST_APP_ID: = 5383330

const MAIN_APP_ID: = 5246700


const DEMO_APP_ID: = 5592220


const USED_METHODS: Array[String] = [
	"steamInitEx", "isSteamRunning", "run_callbacks", "getSteamID", "getPersonaName", 
	"getFriendPersonaName", "initRelayNetworkAccess", 
	"createLobby", "joinLobby", "leaveLobby", "setLobbyData", "getLobbyData", 
	"setLobbyMemberData", "getLobbyMemberData", "setLobbyJoinable", "getNumLobbyMembers", 
	"getLobbyMemberByIndex", "getLobbyOwner", "requestLobbyList", 
	"addRequestLobbyListStringFilter", "addRequestLobbyListDistanceFilter", 
	"addRequestLobbyListResultCountFilter", "inviteUserToLobby", 
	"activateGameOverlayInviteDialog", "requestUserInformation", "sendLobbyChatMsg", 


	"setTimelineGameMode", "addInstantaneousTimelineEvent", "startGamePhase", "setGamePhaseID", 
	"addGamePhaseTag", "setGamePhaseAttribute", "endGamePhase", "openOverlayToGamePhase", 
	"activateGameOverlayToWebPage", "isOverlayEnabled", "getAuthTicketForWebApi", 

	"activateGameOverlay", 


	"getLocalPingLocation", "convertPingLocationToString", "parsePingLocationString", 
	"estimatePingTimeBetweenTwoLocations", 
]

const USED_SIGNALS: Array[String] = [
	"lobby_created", "lobby_joined", "lobby_match_list", "lobby_chat_update", 
	"lobby_data_update", "join_requested", "lobby_invite", "persona_state_change", 
	"lobby_message", "get_ticket_for_web_api", 
]


const LOBBY_PUBLIC: = 2
const LOBBY_FRIENDS: = 1
const LOBBY_DISTANCE_WORLDWIDE: = 3
const LOBBY_COMPARE_EQUAL: = 0
const CHAT_ENTERED: = 1
const CHAT_LEFT: = 2
const CHAT_DISCONNECTED: = 4
const CHAT_KICKED: = 8
const CHAT_BANNED: = 16

const ENTER_OK: = 1


signal lobby_created(result: int, lobby: int)
signal lobby_joined(lobby: int, permissions: int, locked: bool, response: int)
signal lobby_match_list(lobbies: Array)
signal lobby_chat_update(lobby: int, changed: int, maker: int, state: int)
signal lobby_data_update(success: int, lobby: int, member: int)
signal join_requested(lobby: int, friend: int)
signal lobby_invite(inviter: int, lobby: int, game: int)
signal persona_state_change(steam_id: int, flags: int)
signal lobby_message(lobby: int, user: int, message: String, chat_type: int)
signal get_ticket_for_web_api(auth_ticket: int, result: int, ticket_size: int, ticket_buffer: PackedByteArray)



static var i: SteamLink = null


var api: Object = null

var on: = false

var my_id: = 0
var my_name: = ""

var status: = -1
var verbal: = ""


var launch_lobby: = 0


static func app_id() -> int:
	for a in UserArgs.args:
		if a.begins_with("--steamapp="):
			return int(a.get_slice("=", 1))
	if OS.has_feature("demo"):
		return DEMO_APP_ID

	if EARLY_ACCESS.build():
		return MAIN_APP_ID
	return PLAYTEST_APP_ID



static func extension_loaded() -> bool:
	return Engine.has_singleton("Steam")




func start() -> Dictionary:
	if api == null:
		if not extension_loaded():
			status = -1
			verbal = "the GodotSteam extension is not loaded"
			return {"status": status, "verbal": verbal}
		api = Engine.get_singleton("Steam")
	if not bool(api.call("isSteamRunning")):
		status = 2
		verbal = "the Steam client is not running"
		print("[steam] %s" % verbal)
		return {"status": status, "verbal": verbal}
	var r = api.call("steamInitEx", app_id(), false)
	if typeof(r) != TYPE_DICTIONARY:
		status = 1
		verbal = "steamInitEx returned %s" % str(r)
		return {"status": status, "verbal": verbal}
	status = int(r.get("status", 1))
	verbal = str(r.get("verbal", ""))
	if status != 0:
		print("[steam] not initialised (app %d): %d %s" % [app_id(), status, verbal])
		return r
	on = true
	my_id = int(api.call("getSteamID"))
	my_name = str(api.call("getPersonaName"))
	api.call("initRelayNetworkAccess")
	_set_timeouts()


	process_mode = Node.PROCESS_MODE_ALWAYS
	for sig in USED_SIGNALS:
		if api.has_signal(sig) and not api.is_connected(sig, Callable(self, "_re_" + sig)):
			api.connect(sig, Callable(self, "_re_" + sig))
	_read_launch_lobby()
	print("[steam] on: %s (%d), app %d%s" % [my_name, my_id, app_id(), 
		(", invited to lobby %d" % launch_lobby) if launch_lobby != 0 else ""])
	return r








const CFG_TIMEOUT_INITIAL: = 24
const CFG_TIMEOUT_CONNECTED: = 25
const TIMEOUT_INITIAL_MS: = 60000
const TIMEOUT_CONNECTED_MS: = 120000
var timeouts_set: = false


func _set_timeouts() -> void :
	if not api.has_method("setGlobalConfigValueInt32") or not api.has_method("getConfigValueInfo"):
		print("[steam] no config setter in this GodotSteam: Steam's own timeouts stand")
		return
	var a = api.call("getConfigValueInfo", CFG_TIMEOUT_INITIAL)
	var b = api.call("getConfigValueInfo", CFG_TIMEOUT_CONNECTED)
	var na: = str(a.get("name", "")) if a is Dictionary else str(a)
	var nb: = str(b.get("name", "")) if b is Dictionary else str(b)
	if not na.to_lower().contains("timeoutinitial") or not nb.to_lower().contains("timeoutconnected"):
		print("[steam] the timeout settings are not where expected (%s, %s): Steam's own stand" % [na, nb])
		return
	var ok1: = bool(api.call("setGlobalConfigValueInt32", CFG_TIMEOUT_INITIAL, TIMEOUT_INITIAL_MS))
	var ok2: = bool(api.call("setGlobalConfigValueInt32", CFG_TIMEOUT_CONNECTED, TIMEOUT_CONNECTED_MS))
	timeouts_set = ok1 and ok2
	print("[steam] connection timeouts: initial %d ms (%s), connected %d ms (%s)" % [
		TIMEOUT_INITIAL_MS, "set" if ok1 else "refused", TIMEOUT_CONNECTED_MS, "set" if ok2 else "refused"])




func _read_launch_lobby() -> void :
	var args: = OS.get_cmdline_args()
	for k in args.size() - 1:
		if args[k] == "+connect_lobby":
			launch_lobby = int(args[k + 1])
			return


func _process(_delta: float) -> void :
	if on and api != null:
		api.call("run_callbacks")




func name_of(steam_id: int) -> String:
	if not on:
		return ""
	if steam_id == my_id:
		return my_name
	var n: = str(api.call("getFriendPersonaName", steam_id))


	if n == "" or n == "[unknown]":
		api.call("requestUserInformation", steam_id, true)
		return ""
	return n


func create_lobby(public: bool, max_members: int) -> void :
	api.call("createLobby", LOBBY_PUBLIC if public else LOBBY_FRIENDS, max_members)



func set_member_limit(lobby: int, n: int) -> void :
	if api.has_method("setLobbyMemberLimit"):
		api.call("setLobbyMemberLimit", lobby, n)


func join_lobby(lobby: int) -> void :
	api.call("joinLobby", lobby)


func leave_lobby(lobby: int) -> void :
	api.call("leaveLobby", lobby)


func lobby_data(lobby: int, key: String) -> String:
	return str(api.call("getLobbyData", lobby, key))


func set_lobby_data(lobby: int, key: String, value: String) -> void :
	api.call("setLobbyData", lobby, key, value)


func member_data(lobby: int, member: int, key: String) -> String:
	return str(api.call("getLobbyMemberData", lobby, member, key))


func set_member_data(lobby: int, key: String, value: String) -> void :
	api.call("setLobbyMemberData", lobby, key, value)


func set_joinable(lobby: int, joinable: bool) -> void :
	api.call("setLobbyJoinable", lobby, joinable)


func owner_of(lobby: int) -> int:
	return int(api.call("getLobbyOwner", lobby))



func members_of(lobby: int) -> Array[int]:
	var out: Array[int] = []
	var n: = int(api.call("getNumLobbyMembers", lobby))
	for k in n:
		out.append(int(api.call("getLobbyMemberByIndex", lobby, k)))
	return out



func request_lobbies() -> void :
	api.call("addRequestLobbyListStringFilter", "game", "defilade", LOBBY_COMPARE_EQUAL)
	api.call("addRequestLobbyListDistanceFilter", LOBBY_DISTANCE_WORLDWIDE)
	api.call("addRequestLobbyListResultCountFilter", 50)
	api.call("requestLobbyList")



func invite_dialog(lobby: int) -> void :
	api.call("activateGameOverlayInviteDialog", lobby)


func say_in_lobby(lobby: int, text: String) -> bool:
	return bool(api.call("sendLobbyChatMsg", lobby, text))









func ping_place() -> String:
	if not on or api == null or not api.has_method("getLocalPingLocation")\
	or not api.has_method("convertPingLocationToString"):
		return ""
	var got: Variant = api.call("getLocalPingLocation")

	if typeof(got) == TYPE_DICTIONARY and float((got as Dictionary).get("age", 0.0)) < 0.0:
		return ""
	var place: = _place_bytes(got)
	if place.is_empty():
		return ""
	var text: Variant = api.call("convertPingLocationToString", place)
	return String(text) if typeof(text) == TYPE_STRING else ""




func ping_between(a: String, b: String) -> int:
	if not on or api == null or a == "" or b == "" or not api.has_method("parsePingLocationString")\
	or not api.has_method("estimatePingTimeBetweenTwoLocations"):
		return -1
	var pa: = _place_bytes(api.call("parsePingLocationString", a))
	var pb: = _place_bytes(api.call("parsePingLocationString", b))
	if pa.is_empty() or pb.is_empty():
		return -1
	var ms: Variant = api.call("estimatePingTimeBetweenTwoLocations", pa, pb)
	return int(ms) if typeof(ms) == TYPE_INT and int(ms) >= 0 else -1




static func _place_bytes(got: Variant) -> PackedByteArray:
	if typeof(got) == TYPE_PACKED_BYTE_ARRAY:
		return got
	if typeof(got) != TYPE_DICTIONARY:
		return PackedByteArray()
	var d: Dictionary = got
	if d.has("success") and not bool(d["success"]):
		return PackedByteArray()
	for k in d:
		if typeof(d[k]) == TYPE_PACKED_BYTE_ARRAY:
			return d[k]
	return PackedByteArray()



func has_timeline() -> bool:
	return on and api != null and api.has_method("addInstantaneousTimelineEvent")



func timeline_mode(m: int) -> void :
	api.call("setTimelineGameMode", m)




func timeline_pin(title: String, text: String, icon: String, priority: int, back_s: float, clip: int) -> void :
	api.call("addInstantaneousTimelineEvent", title, text, icon, priority, back_s, clip)



func phase_begin(id: String) -> void :
	api.call("startGamePhase")
	api.call("setGamePhaseID", id)


func phase_tag(tag: String, icon: String, group: String, priority: int) -> void :
	api.call("addGamePhaseTag", tag, icon, group, priority)


func phase_fact(group: String, value: String, priority: int) -> void :
	api.call("setGamePhaseAttribute", group, value, priority)


func phase_end() -> void :
	api.call("endGamePhase")



func open_phase(id: String) -> void :
	api.call("openOverlayToGamePhase", id)






func open_overlay(kind: String) -> bool:
	if not on or api == null or not api.has_method("activateGameOverlay"):
		return false
	api.call("activateGameOverlay", kind)
	return true




func open_web(url: String, modal: = false) -> bool:
	if not on or api == null or not api.has_method("activateGameOverlayToWebPage"):
		return false
	if api.has_method("isOverlayEnabled") and not bool(api.call("isOverlayEnabled")):
		return false
	api.call("activateGameOverlayToWebPage", url, 1 if modal else 0)
	return true




func web_ticket(identity: String) -> String:
	if not on or api == null or not api.has_method("getAuthTicketForWebApi"):
		return ""
	var box: = {"hex": "", "done": false}
	var take: = func(_ticket: int, result: int, _size: int, buffer: PackedByteArray) -> void :
		box["done"] = true
		if result == 1:
			box["hex"] = buffer.hex_encode()
	get_ticket_for_web_api.connect(take)
	api.call("getAuthTicketForWebApi", identity)
	var until: int = Time.get_ticks_msec() + 5000
	while not bool(box["done"]) and Time.get_ticks_msec() < until:
		await get_tree().process_frame
	get_ticket_for_web_api.disconnect(take)
	return String(box["hex"])




func _re_lobby_created(result: int, lobby: int) -> void :
	lobby_created.emit(result, lobby)

func _re_lobby_joined(lobby: int, permissions: int, locked: bool, response: int) -> void :
	lobby_joined.emit(lobby, permissions, locked, response)

func _re_lobby_match_list(lobbies: Array) -> void :
	lobby_match_list.emit(lobbies)

func _re_lobby_chat_update(lobby: int, changed: int, maker: int, state: int) -> void :
	lobby_chat_update.emit(lobby, changed, maker, state)

func _re_lobby_data_update(success: int, lobby: int, member: int) -> void :
	lobby_data_update.emit(success, lobby, member)

func _re_join_requested(lobby: int, friend: int) -> void :
	join_requested.emit(lobby, friend)

func _re_lobby_invite(inviter: int, lobby: int, game: int) -> void :
	lobby_invite.emit(inviter, lobby, game)

func _re_persona_state_change(steam_id: int, flags: int) -> void :
	persona_state_change.emit(steam_id, flags)

func _re_lobby_message(lobby: int, user: int, message: String, chat_type: int) -> void :
	lobby_message.emit(lobby, user, message, chat_type)

func _re_get_ticket_for_web_api(auth_ticket: int, result: int, ticket_size: int, ticket_buffer: PackedByteArray) -> void :
	get_ticket_for_web_api.emit(auth_ticket, result, ticket_size, ticket_buffer)
