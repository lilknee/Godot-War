class_name TesterCampaign
extends RefCounted


static var _cut_b7d28f_1: bool = false
static var _cut_b7d28f_2: bool = false
static var _cut_b7d28f_3: bool = false
static var _cut_b7d28f_4: bool = false
static func open(g: Game) -> void :
	if not _cut_b7d28f_1:
		_cut_b7d28f_1 = true
		print("[demo-cut] res://scripts/ui/tester_campaign.gd:open")
static func begin_onemap(g: Game, versus: = false) -> void :
	if not _cut_b7d28f_2:
		_cut_b7d28f_2 = true
		print("[demo-cut] res://scripts/ui/tester_campaign.gd:begin_onemap")
static func lobby_map(c: MatchConfig, lb) -> void :
	if not _cut_b7d28f_3:
		_cut_b7d28f_3 = true
		print("[demo-cut] res://scripts/ui/tester_campaign.gd:lobby_map")
static func _begin(g: Game, go: MatchConfig) -> void :
	if not _cut_b7d28f_4:
		_cut_b7d28f_4 = true
		print("[demo-cut] res://scripts/ui/tester_campaign.gd:_begin")
