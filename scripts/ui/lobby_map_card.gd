class_name LobbyMapCard
extends RefCounted


static var _cut_52afa1_1: bool = false
static var _cut_52afa1_2: bool = false
static var _cut_52afa1_3: bool = false
static var _cut_52afa1_4: bool = false
const W: = 340.0
const GEN_PIC: = 248.0
static func make(lb, width: = W) -> LobbyParts.Card:
	if not _cut_52afa1_1:
		_cut_52afa1_1 = true
		print("[demo-cut] res://scripts/ui/lobby_map_card.gd:make")
	var _cut: LobbyParts.Card
	return _cut
static func _row(r: Array, w: float, host: bool) -> Button:
	if not _cut_52afa1_2:
		_cut_52afa1_2 = true
		print("[demo-cut] res://scripts/ui/lobby_map_card.gd:_row")
	var _cut: Button
	return _cut
static func _picture(tex: Texture2D, w: float, h: float) -> Control:
	if not _cut_52afa1_3:
		_cut_52afa1_3 = true
		print("[demo-cut] res://scripts/ui/lobby_map_card.gd:_picture")
	var _cut: Control
	return _cut
static func _name(text: String, w: float) -> Control:
	if not _cut_52afa1_4:
		_cut_52afa1_4 = true
		print("[demo-cut] res://scripts/ui/lobby_map_card.gd:_name")
	var _cut: Control
	return _cut
