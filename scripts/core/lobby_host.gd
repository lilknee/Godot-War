class_name LobbyHost
extends RefCounted


static var _cut_fa19a1_1: bool = false
static var _cut_fa19a1_2: bool = false
static var _cut_fa19a1_3: bool = false
static var _cut_fa19a1_4: bool = false
static var _cut_fa19a1_5: bool = false
static var _cut_fa19a1_6: bool = false
static var _cut_fa19a1_7: bool = false
static var _cut_fa19a1_8: bool = false
static var _cut_fa19a1_9: bool = false
static var _cut_fa19a1_10: bool = false
static var _cut_fa19a1_11: bool = false
static var _cut_fa19a1_12: bool = false
static var _cut_fa19a1_13: bool = false
static var _cut_fa19a1_14: bool = false
static var _cut_fa19a1_15: bool = false
static var _cut_fa19a1_16: bool = false
static var _cut_fa19a1_17: bool = false
static var _cut_fa19a1_18: bool = false
static var _cut_fa19a1_19: bool = false
static var _cut_fa19a1_20: bool = false
static var _cut_fa19a1_21: bool = false
static var _cut_fa19a1_22: bool = false
static var _cut_fa19a1_23: bool = false
static var _cut_fa19a1_24: bool = false
static var _cut_fa19a1_25: bool = false
static var _cut_fa19a1_26: bool = false
static var _cut_fa19a1_27: bool = false
static var _cut_fa19a1_28: bool = false
static var _cut_fa19a1_29: bool = false
static var _cut_fa19a1_30: bool = false
static var _cut_fa19a1_31: bool = false
static var _cut_fa19a1_32: bool = false
static var _cut_fa19a1_33: bool = false
static var _cut_fa19a1_34: bool = false
static var _cut_fa19a1_35: bool = false
static var _cut_fa19a1_36: bool = false
static var _cut_fa19a1_37: bool = false
static var _cut_fa19a1_38: bool = false
static var _cut_fa19a1_39: bool = false
static var _cut_fa19a1_40: bool = false
static var _cut_fa19a1_41: bool = false
static var _cut_fa19a1_42: bool = false
static var _cut_fa19a1_43: bool = false
static var on: bool = not (UserArgs.args.has("--nolobbyhost") or SpeedSwitch.old("lobbyhost"))
const SPEED: = preload("res://scripts/core/machine_speed.gd")
const KEY_PICK: = "hpick"
const KEY_MATCH: = "hmatch"
const KEY_OWN: = "hown"
const M_SPEED: = "hspd"
const M_PLACE: = "hplace"
const M_SAYS: = "hsays"
const MARGIN: = 1.2
const LINK_SLACK_MS: = 40
const ACK_WAIT_S: = 12.0
const NAME_MAX: = 14
const FLOW_KEYS: = ["state", "host_id", "seats", "colours", KEY_MATCH, KEY_OWN]
const SPEEDS_SHOWN: = 4
const NBSP: = " "
const RANK: = {"starting": 0, "ready": 1, "playing": 2, "open": 3}
static var inputs: Callable = Callable()
static var able: Callable = Callable()
static func offered(lb) -> bool:
	if not _cut_fa19a1_1:
		_cut_fa19a1_1 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:offered")
	var _cut: bool
	return _cut
static func entered(lb) -> void :
	if not _cut_fa19a1_2:
		_cut_fa19a1_2 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:entered")
static func say_mine(lb) -> void :
	if not _cut_fa19a1_3:
		_cut_fa19a1_3 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:say_mine")
static func read_members(lb) -> void :
	if not _cut_fa19a1_4:
		_cut_fa19a1_4 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:read_members")
static func figure_of(lb, sid: int) -> int:
	if not _cut_fa19a1_5:
		_cut_fa19a1_5 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:figure_of")
	var _cut: int
	return _cut
static func _place_of(lb, sid: int) -> String:
	if not _cut_fa19a1_6:
		_cut_fa19a1_6 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:_place_of")
	var _cut: String
	return _cut
static func link_ms(lb, a: int, b: int) -> int:
	if not _cut_fa19a1_7:
		_cut_fa19a1_7 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:link_ms")
	var _cut: int
	return _cut
static func links_of(lb, sid: int, ids: Array[int]) -> Vector2i:
	if not _cut_fa19a1_8:
		_cut_fa19a1_8 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:links_of")
	var _cut: Vector2i
	return _cut
static func seated(lb) -> Array[int]:
	if not _cut_fa19a1_9:
		_cut_fa19a1_9 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:seated")
	var _cut: Array[int]
	return _cut
static func can_run(lb, sid: int) -> bool:
	if not _cut_fa19a1_10:
		_cut_fa19a1_10 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:can_run")
	var _cut: bool
	return _cut
static func auto(lb) -> int:
	if not _cut_fa19a1_11:
		_cut_fa19a1_11 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:auto")
	var _cut: int
	return _cut
static func by_hand(lb) -> int:
	if not _cut_fa19a1_12:
		_cut_fa19a1_12 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:by_hand")
	var _cut: int
	return _cut
static func chosen(lb) -> int:
	if not _cut_fa19a1_13:
		_cut_fa19a1_13 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:chosen")
	var _cut: int
	return _cut
static func step(lb) -> void :
	if not _cut_fa19a1_14:
		_cut_fa19a1_14 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:step")
static func value(lb) -> String:
	if not _cut_fa19a1_15:
		_cut_fa19a1_15 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:value")
	var _cut: String
	return _cut
static func speeds_line(lb) -> String:
	if not _cut_fa19a1_16:
		_cut_fa19a1_16 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:speeds_line")
	var _cut: String
	return _cut
static func speeds_words(who: PackedStringArray, figs: PackedInt32Array) -> String:
	if not _cut_fa19a1_17:
		_cut_fa19a1_17 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:speeds_words")
	var _cut: String
	return _cut
static func short_name(n: String) -> String:
	if not _cut_fa19a1_18:
		_cut_fa19a1_18 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:short_name")
	var _cut: String
	return _cut
static func on_start(lb) -> int:
	if not _cut_fa19a1_19:
		_cut_fa19a1_19 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:on_start")
	var _cut: int
	return _cut
static func split_host(lb) -> int:
	if not _cut_fa19a1_20:
		_cut_fa19a1_20 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:split_host")
	var _cut: int
	return _cut
static func _nonce(lb) -> int:
	if not _cut_fa19a1_21:
		_cut_fa19a1_21 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:_nonce")
	var _cut: int
	return _cut
static func is_host(lb) -> bool:
	if not _cut_fa19a1_22:
		_cut_fa19a1_22 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:is_host")
	var _cut: bool
	return _cut
static func busy(lb) -> String:
	if not _cut_fa19a1_23:
		_cut_fa19a1_23 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:busy")
	var _cut: String
	return _cut
static func busy_words(lb, hid: int) -> String:
	if not _cut_fa19a1_24:
		_cut_fa19a1_24 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:busy_words")
	var _cut: String
	return _cut
static func _say(lb, word: String) -> void :
	if not _cut_fa19a1_25:
		_cut_fa19a1_25 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:_say")
static func heard(lb, was: String) -> void :
	if not _cut_fa19a1_26:
		_cut_fa19a1_26 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:heard")
static func says(lb, word: String) -> bool:
	if not _cut_fa19a1_27:
		_cut_fa19a1_27 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:says")
	var _cut: bool
	return _cut
static func gave_up(lb) -> void :
	if not _cut_fa19a1_28:
		_cut_fa19a1_28 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:gave_up")
static func reopen(lb) -> bool:
	if not _cut_fa19a1_29:
		_cut_fa19a1_29 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:reopen")
	var _cut: bool
	return _cut
static func _said(lb, hid: int) -> String:
	if not _cut_fa19a1_30:
		_cut_fa19a1_30 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:_said")
	var _cut: String
	return _cut
static func mirror(lb) -> void :
	if not _cut_fa19a1_31:
		_cut_fa19a1_31 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:mirror")
static func ack_due(lb, nonce: int) -> void :
	if not _cut_fa19a1_32:
		_cut_fa19a1_32 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:ack_due")
static func _take_back(lb, why: String) -> void :
	if not _cut_fa19a1_33:
		_cut_fa19a1_33 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:_take_back")
static func _own_text() -> String:
	if not _cut_fa19a1_34:
		_cut_fa19a1_34 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:_own_text")
	var _cut: String
	return _cut
static func _own(lb) -> Dictionary:
	if not _cut_fa19a1_35:
		_cut_fa19a1_35 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:_own")
	var _cut: Dictionary
	return _cut
static func drones(lb, mine: bool) -> bool:
	if not _cut_fa19a1_36:
		_cut_fa19a1_36 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:drones")
	var _cut: bool
	return _cut
static func factions(lb, mine: Array) -> Array:
	if not _cut_fa19a1_37:
		_cut_fa19a1_37 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:factions")
	var _cut: Array
	return _cut
static func locked(lb, key: String) -> bool:
	if not _cut_fa19a1_38:
		_cut_fa19a1_38 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:locked")
	var _cut: bool
	return _cut
static func waiting(lb, linked: bool) -> bool:
	if not _cut_fa19a1_39:
		_cut_fa19a1_39 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:waiting")
	var _cut: bool
	return _cut
static func wait_began(lb, waiting_now: bool) -> int:
	if not _cut_fa19a1_40:
		_cut_fa19a1_40 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:wait_began")
	var _cut: int
	return _cut
static func loading_words(lb) -> String:
	if not _cut_fa19a1_41:
		_cut_fa19a1_41 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:loading_words")
	var _cut: String
	return _cut
static func loading_line(lb, net_status: String) -> String:
	if not _cut_fa19a1_42:
		_cut_fa19a1_42 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:loading_line")
	var _cut: String
	return _cut
static func wait_words(lb) -> String:
	if not _cut_fa19a1_43:
		_cut_fa19a1_43 = true
		print("[demo-cut] res://scripts/core/lobby_host.gd:wait_words")
	var _cut: String
	return _cut
