class_name LobbyPage
extends VBoxContainer


static var _cut_9a720d_1: bool = false
static var _cut_9a720d_2: bool = false
static var _cut_9a720d_3: bool = false
static var _cut_9a720d_4: bool = false
static var _cut_9a720d_5: bool = false
static var _cut_9a720d_6: bool = false
static var _cut_9a720d_7: bool = false
static var _cut_9a720d_8: bool = false
static var _cut_9a720d_9: bool = false
static var _cut_9a720d_10: bool = false
static var _cut_9a720d_11: bool = false
static var _cut_9a720d_12: bool = false
static var _cut_9a720d_13: bool = false
static var _cut_9a720d_14: bool = false
static var _cut_9a720d_15: bool = false
static var _cut_9a720d_16: bool = false
static var _cut_9a720d_17: bool = false
static var _cut_9a720d_18: bool = false
static var _cut_9a720d_19: bool = false
static var _cut_9a720d_20: bool = false
static var _cut_9a720d_21: bool = false
static var _cut_9a720d_22: bool = false
static var _cut_9a720d_23: bool = false
static var _cut_9a720d_24: bool = false
static var _cut_9a720d_25: bool = false
static var _cut_9a720d_26: bool = false
static var _cut_9a720d_27: bool = false
static var _cut_9a720d_28: bool = false
static var _cut_9a720d_29: bool = false
static var _cut_9a720d_30: bool = false
static var _cut_9a720d_31: bool = false
static var _cut_9a720d_32: bool = false
static var _cut_9a720d_33: bool = false
static var _cut_9a720d_34: bool = false
static var _cut_9a720d_35: bool = false
static var _cut_9a720d_36: bool = false
signal back_pressed()
signal rebuilt()
const LOBBY_HOST: = preload("res://scripts/core/lobby_host.gd")
const AI_GENERAL_PICK: = preload("res://scripts/logistics/ai_general_pick.gd")
const AI_SUPPLY: = preload("res://scripts/logistics/ai_supply.gd")
const ROW_W: = LobbyParts.CARD_W * 2.0 + LobbyParts.GAP
const SEAT_NAME: = {"w1": "WEST  ·  1", "w2": "WEST  ·  2", "e1": "EAST  ·  1", "e2": "EAST  ·  2"}
const CHAT_SHOWN: = 8
const CHAT_MIN_H: = 150.0
const INSET: = 8.0
var lobby: NetLobby = null
var make_button: Callable
var make_option: Callable
var open_army: Callable
var open_sandbox: Callable
var _head: VBoxContainer = null
var _body: VBoxContainer = null
var _scroll: ScrollContainer = null
var _foot: HBoxContainer = null
var _avail: = 0.0
var _chat_edit: LineEdit = null
var _chat_lines: LobbyParts.ChatLines = null
var _primary: Button = null
var _was_in: = false
var _loading_armed: = false
var _beside: = false
func _init(l: NetLobby, factory: Callable) -> void :
	if not _cut_9a720d_1:
		_cut_9a720d_1 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_init")
func _ready() -> void :
	if not _cut_9a720d_2:
		_cut_9a720d_2 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_ready")
func _exit_tree() -> void :
	if not _cut_9a720d_3:
		_cut_9a720d_3 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_exit_tree")
func _notification(what: int) -> void :
	if not _cut_9a720d_4:
		_cut_9a720d_4 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_notification")
func _inset(c: Control, top: float, bottom: float) -> MarginContainer:
	if not _cut_9a720d_5:
		_cut_9a720d_5 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_inset")
	var _cut: MarginContainer
	return _cut
func _loading_tick() -> void :
	if not _cut_9a720d_6:
		_cut_9a720d_6 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_loading_tick")
func set_open(on: bool) -> void :
	if not _cut_9a720d_7:
		_cut_9a720d_7 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:set_open")
func primary() -> Button:
	if not _cut_9a720d_8:
		_cut_9a720d_8 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:primary")
	var _cut: Button
	return _cut
func rebuild() -> void :
	if not _cut_9a720d_9:
		_cut_9a720d_9 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:rebuild")
func _keep_focus() -> String:
	if not _cut_9a720d_10:
		_cut_9a720d_10 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_keep_focus")
	var _cut: String
	return _cut
func _restore_focus(key: String, caret: int) -> void :
	if not _cut_9a720d_11:
		_cut_9a720d_11 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_restore_focus")
func fit(avail: float) -> void :
	if not _cut_9a720d_12:
		_cut_9a720d_12 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:fit")
func _size_scroll() -> void :
	if not _cut_9a720d_13:
		_cut_9a720d_13 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_size_scroll")
func go_back() -> void :
	if not _cut_9a720d_14:
		_cut_9a720d_14 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:go_back")
func _note(text: String, colour: = MenuStyle.DIM, w: = ROW_W) -> Control:
	if not _cut_9a720d_15:
		_cut_9a720d_15 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_note")
	var _cut: Control
	return _cut
func _eyebrow(text: String) -> Label:
	if not _cut_9a720d_16:
		_cut_9a720d_16 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_eyebrow")
	var _cut: Label
	return _cut
func _title(text: String) -> Label:
	if not _cut_9a720d_17:
		_cut_9a720d_17 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_title")
	var _cut: Label
	return _cut
func _foot_back() -> void :
	if not _cut_9a720d_18:
		_cut_9a720d_18 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_foot_back")
func _quiet(text: String, cb: Callable) -> Button:
	if not _cut_9a720d_19:
		_cut_9a720d_19 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_quiet")
	var _cut: Button
	return _cut
func _build_list() -> void :
	if not _cut_9a720d_20:
		_cut_9a720d_20 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_build_list")
func _build_lobby() -> void :
	if not _cut_9a720d_21:
		_cut_9a720d_21 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_build_lobby")
func _place_map_card() -> void :
	if not _cut_9a720d_22:
		_cut_9a720d_22 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_place_map_card")
func _map_fits_beside() -> bool:
	if not _cut_9a720d_23:
		_cut_9a720d_23 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_map_fits_beside")
	var _cut: bool
	return _cut
func _row_w(beside: bool) -> float:
	if not _cut_9a720d_24:
		_cut_9a720d_24 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_row_w")
	var _cut: float
	return _cut
func _pair() -> HBoxContainer:
	if not _cut_9a720d_25:
		_cut_9a720d_25 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_pair")
	var _cut: HBoxContainer
	return _cut
func _what_it_makes(mode: String) -> String:
	if not _cut_9a720d_26:
		_cut_9a720d_26 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_what_it_makes")
	var _cut: String
	return _cut
func _army_word(side: int) -> String:
	if not _cut_9a720d_27:
		_cut_9a720d_27 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_army_word")
	var _cut: String
	return _cut
func _layout_seats() -> void :
	if not _cut_9a720d_28:
		_cut_9a720d_28 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_layout_seats")
func _seat_row(seat: String, small: = false) -> Button:
	if not _cut_9a720d_29:
		_cut_9a720d_29 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_seat_row")
	var _cut: Button
	return _cut
func _match_card() -> LobbyParts.Card:
	if not _cut_9a720d_30:
		_cut_9a720d_30 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_match_card")
	var _cut: LobbyParts.Card
	return _cut
func _chat_card() -> LobbyParts.Card:
	if not _cut_9a720d_31:
		_cut_9a720d_31 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_chat_card")
	var _cut: LobbyParts.Card
	return _cut
func _squads() -> void :
	if not _cut_9a720d_32:
		_cut_9a720d_32 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_squads")
func _hunt_seats() -> void :
	if not _cut_9a720d_33:
		_cut_9a720d_33 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_hunt_seats")
func _colour_row(w: float) -> Button:
	if not _cut_9a720d_34:
		_cut_9a720d_34 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_colour_row")
	var _cut: Button
	return _cut
func _army_row(w: float) -> Button:
	if not _cut_9a720d_35:
		_cut_9a720d_35 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_army_row")
	var _cut: Button
	return _cut
func _hunt_seat(seat: String, me: int, w: float) -> Button:
	if not _cut_9a720d_36:
		_cut_9a720d_36 = true
		print("[demo-cut] res://scripts/ui/lobby_page.gd:_hunt_seat")
	var _cut: Button
	return _cut
