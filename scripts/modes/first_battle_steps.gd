class_name FirstBattleSteps
extends RefCounted















































const CHAPTER: = ["", "YOUR MEN", "CONTACT", "THE ASSAULT", "ARMOUR", "YOUR SUPPLY"]

const STEPS: = [

	{"id": "look", "chapter": 1, "goal": "Move, zoom and turn the camera", 
		"beats": [
			{"say": "T01", "cam": "start", "show": [[0.121, {"world": "men"}]]}, 
			{"say": "T02", "show": [[0.0, {"keys": "camera"}]]}, 
			{"wait": "camera_all", "card": "Move, zoom and turn the camera", "ticks": ["MOVE", "ZOOM", "TURN"], 
				"show": [[0.0, {"keys": "camera"}]]}, 
			{"say": "T03", "show": []}, 

			{"say": "X01", "show": [[0.0, {"ui": "step_skip"}]]}, 
		]}, 
	{"id": "select", "chapter": 1, "goal": "Click one of your men", 
		"beats": [
			{"say": "T04", "cam": "men", "show": [[0.0, {"world": "men"}], [0.525, {"world": "men"}, {"ghost": "click_men"}]]}, 
			{"wait": "squad_held", "card": "Click one of your men", "mouse": "left", 
				"show": [[0.0, {"world": "men"}, {"ghost": "click_men"}]]}, 
			{"say": "T05", "show": [[0.208, {"ui": "unit_mark"}], [0.429, {"ui": "squad_card"}]]}, 
		]}, 



	{"id": "trench", "chapter": 2, "goal": "Get your men into the trench", "ready": "has_ground", 
		"beats": [
			{"say": "F01", "cam": "trench0", "show": [[0.0, {"world": "house_far"}], 
				[0.526, {"world": "house_far"}, {"world": "trench0"}], [0.747, {"world": "trench0"}, {"ghost": "rclick_trench0"}]]}, 
			{"wait": "trench_in", "card": "Select your men, then right-click the trench", "mouse": "right", "timeout": 45.0, 
				"show": [[0.0, {"flow": "select", "then": {"world": "trench0"}}, {"ghost": "rclick_trench0"}]]}, 
			{"do": "trench_attack"}, 
			{"say": "F02", "cam": "trench0", "show": [[0.0, {"world": "covered"}]]}, 
			{"say": "T08", "show": []}, 
		]}, 
	{"id": "contact", "chapter": 2, "goal": "Hold the trench", "ready": "has_ground", 
		"beats": [
			{"wait": "attack_met", "card": "They are coming. Hold the trench", "timeout": 150.0, 
				"show": [[0.0, {"world": "attack"}]]}, 
			{"say": "F03", "unless": "attack_over", "cam": "trench_front", "show": [[0.0, {"world": "covered"}, {"world": "enemy"}]]}, 


			{"wait": "enemy_split", "unless": "attack_over", "card": "Hold the trench", "timeout": 25.0, 
				"show": [[0.0, {"world": "enemy"}]]}, 
			{"say": "F04", "if": "enemy_split", "unless": "attack_over", "show": [[0.0, {"world": "enemy_fire"}, {"world": "enemy"}]]}, 
			{"say": "F05", "if": "said_F04", "unless": "attack_over", 
				"show": [[0.0, {"world": "enemy_fire"}, {"world": "enemy_move"}, {"world": "enemy"}]]}, 
			{"say": "F04x", "unless": "said_F04|attack_over", "show": [[0.0, {"world": "enemy"}]]}, 
			{"wait": "attack_over", "card": "Hold the trench", 
				"show": [[0.0, {"world": "enemy"}, {"world": "enemy_fire"}, {"world": "enemy_move"}]]}, 
		]}, 

	{"id": "house", "chapter": 3, "goal": "Take the house", "ready": "has_ground", "passed": "house_down", 
		"beats": [
			{"do": "trench_over"}, 
			{"say": "F07", "cam": "house", "show": [[0.0, {"world": "house_far"}]]}, 
			{"say": "T23", "show": [[0.0, {"flow": "select", "then": {"ui": "assault_plays"}}], 
				[0.461, {"flow": "select", "then": {"ui": "assault_tile", "tile": "sweep"}}], 
				[0.652, {"flow": "select", "then": {"ui": "assault_tile", "tile": 1}}]]}, 


			{"wait": "house_set|house_assault_on", "card": "They are pulling back", "timeout": 50.0, "show": [[0.0, {"world": "house_far"}]]}, 
			{"do": "garrison_house"}, 
			{"say": "H01", "unless": "house_assault_on", "show": [[0.0, {"flow": "assault_auto"}], 
				[0.676, {"flow": "assault_auto"}, {"world": "house"}]]}, 
			{"wait": "house_assault_on", "card": "AUTO on the assault row, then right-click the house", "mouse": "right", 
				"show": [[0.0, {"flow": "assault_auto"}, {"world": "house"}]]}, 




			{"wait": "at_the_house", "card": "Your squad is taking the house", "timeout": 150.0, 
				"show": [[0.0, {"world": "house"}, {"world": "enemy"}]]}, 
			{"say": "H02", "if": "at_the_house", "unless": "house_ours", "show": [[0.0, {"world": "house"}, 
				{"flow": "select", "then": {"ui": "assault_tile", "tile": "running"}}]]}, 
			{"say": "H03", "if": "at_the_house", "unless": "house_ours", "show": [[0.0, {"world": "house"}]]}, 
			{"wait": "house_ours", "card": "Your squad is taking the house", "timeout": 240.0, 
				"show": [[0.0, {"world": "house"}, {"world": "enemy"}]]}, 
			{"say": "H04", "if": "house_ours", "show": []}, 
		]}, 
	{"id": "hold", "chapter": 3, "goal": "Put your men in the house", "ready": "has_ground", "passed": "house_down", 
		"beats": [
			{"say": "G06", "unless": "house_held", "cam": "house", "show": [[0.0, {"world": "house"}]]}, 
			{"say": "H05", "unless": "house_held", "cam": "house", "show": [[0.0, {"flow": "garrison"}]]}, 
			{"wait": "house_held", "card": "Select your men, right-click the house, then GARRISON", "mouse": "right", 
				"card_if": ["fortified", "Select your men, then right-click the house"], 
				"timeout": 75.0, "show": [[0.0, {"flow": "garrison"}]]}, 
			{"say": "H06", "if": "house_held", "show": [[0.0, {"world": "house"}]]}, 





			{"wait": "house_open", "if": "house_held", "card": "Your men are going in", "timeout": 20.0, 
				"show": [[0.0, {"world": "house"}]]}, 
			{"do": "house_menu", "if": "house_open"}, 
			{"say": "X04", "if": "house_open", "unless": "house_down", "cam": "house", "show": [[0.0, {"ui": "roof_button"}]]}, 
		]}, 
	{"id": "counter", "chapter": 3, "goal": "Hold the house", "ready": "has_ground", "passed": "house_down", 
		"beats": [
			{"do": "counter_house"}, 
			{"wait": "attack_met", "card": "They want it back. Hold the house", "timeout": 120.0, 
				"show": [[0.0, {"world": "attack"}, {"world": "house"}]]}, 
			{"say": "H07", "unless": "attack_over", "cam": "house", "show": [[0.0, {"world": "enemy"}, {"world": "attack"}]]}, 
			{"wait": "attack_over", "card": "Hold the house", "show": [[0.0, {"world": "enemy"}, {"world": "house"}]]}, 
			{"say": "H08", "unless": "house_lost", "show": []}, 
			{"say": "C08", "if": "house_lost", "show": []}, 
			{"do": "after_counter"}, 
			{"say": "C03", "if": "prisoner_taken", "unless": "said_C03", "cam": "prisoner", "show": [[0.0, {"world": "prisoner"}]]}, 
		]}, 

	{"id": "tank", "chapter": 4, "goal": "Get your men out of the house", "ready": "has_ground", "passed": "house_down", 
		"beats": [
			{"do": "tank"}, 
			{"say": "K00", "show": []}, 
			{"wait": "tank_seen", "card": "Listen", "timeout": 70.0, "show": []}, 
			{"say": "K01", "if": "men_in_house", "cam": "tank", "show": [[0.0, {"world": "tank"}], 
				[0.475, {"world": "tank"}, {"world": "house_danger"}, {"flow": "select", "then": {"world": "trench0"}}, {"ghost": "rclick_trench0"}]]}, 
			{"say": "K01x", "unless": "said_K01|house_down", "cam": "tank", "show": [[0.0, {"world": "tank"}, {"world": "house"}]]}, 





			{"say": "K01d", "if": "on_play", "unless": "out_of_house", "show": [[0.0, {"flow": "back", "tell": "K01d"}, 
				{"world": "tank"}, {"world": "house_danger"}]]}, 
			{"wait": "out_of_house", "card": "Get your men clear of the house: right-click the trench", "mouse": "right", 
				"card_if": ["on_play", "Pick the DEFAULT formation, then right-click the trench"], 
				"show": [[0.0, {"world": "tank"}, {"world": "house_danger"}, {"flow": "back", "tell": "K01d"}]]}, 
			{"wait": "house_down", "card": "Keep them clear of the house", "timeout": 170.0, 
				"show": [[0.0, {"world": "tank"}, {"world": "house_danger"}]]}, 
			{"say": "K03", "cam": "house", "show": [[0.0, {"world": "tank"}]]}, 
			{"say": "K04", "if": "men_crushed", "show": []}, 
		]}, 
	{"id": "rpg", "chapter": 4, "goal": "Destroy the tank", "ready": "has_ground", "passed": "tank_dead", 
		"beats": [
			{"do": "at_team"}, 
			{"say": "G09", "cam": "tank", "show": [[0.0, {"world": "tank"}]]}, 
			{"say": "R01", "cam": "mrap", "show": [[0.0, {"world": "tank"}], [0.303, {"world": "mrap"}, {"world": "tank"}]]}, 
			{"wait": "at_out", "card": "Your AT team is coming in", "timeout": 70.0, "show": [[0.0, {"world": "mrap"}, {"world": "tank"}]]}, 
			{"say": "R08", "if": "mrap_lost", "unless": "tank_dead", "cam": "at_team", "show": [[0.0, {"world": "at_team"}]]}, 
			{"say": "R07", "unless": "mrap_lost|tank_dead", "cam": "at_team", "show": [[0.0, {"world": "at_team"}]]}, 
			{"say": "R02", "unless": "tank_dead", "show": [[0.0, {"world": "tank"}], [0.38, {"flow": "rocket"}, {"world": "tank"}]]}, 
			{"wait": "tank_dead", "card": "Click the AT team, ROCKET, then click the tank", "keys": ["G"], 
				"show": [[0.0, {"flow": "rocket"}, {"world": "tank"}]]}, 
			{"say": "R05", "cam": "tank", "show": []}, 
		]}, 
	{"id": "card", "chapter": 4, "goal": "The squad's card", 
		"beats": [
			{"do": "prisoner"}, 
			{"say": "T27", "show": [[0.0, {"flow": "select", "then": {"ui": "squad_rows"}}], 
				[0.365, {"flow": "select", "then": {"ui": "foot_throws"}}], [0.592, {"flow": "select", "then": {"ui": "squad_card"}}]]}, 
		]}, 

	{"id": "hq", "chapter": 5, "goal": "Your HQ and its supply", 
		"beats": [

			{"say": "X02", "show": [[0.0, {"ui": "step_skip"}]]}, 
			{"say": "S01", "cam": "hq", "show": []}, 
			{"say": "T09", "cam": "hq", "show": [[0.0, {"world": "hq"}]]}, 
			{"say": "T10", "cam": "lorry", "show": [[0.0, {"world": "road_hq"}, {"world": "lorry"}], [0.486, {"world": "lorry"}, {"ui": "supply"}]]}, 
			{"wait": "first_load", "card": "Watch the lorry bring its load in", "timeout": 45.0, 
				"show": [[0.0, {"world": "lorry"}, {"ui": "supply"}]]}, 
		]}, 
	{"id": "panel", "chapter": 5, "goal": "Buy a supply lorry at your HQ", "passed": "lorry_bought", 
		"beats": [
			{"say": "T11", "cam": "hq", "show": [[0.0, {"flow": "panel", "base": "hq", "button": "fob_menu"}]]}, 
			{"wait": "hq_panel", "card": "Click your HQ", "mouse": "left", 
				"show": [[0.0, {"flow": "panel", "base": "hq", "button": "fob_menu"}]]}, 
			{"say": "T12", "show": [[0.0, {"ui": "fob_menu"}], [0.529, {"flow": "panel", "base": "hq", "button": "buy_lorry"}]]}, 
			{"wait": "lorry_bought", "card": "Buy a SUPPLY LORRY", "mouse": "left", 
				"show": [[0.0, {"flow": "panel", "base": "hq", "button": "buy_lorry"}]]}, 
			{"say": "T13", "show": []}, 
		]}, 
	{"id": "barracks", "chapter": 5, "goal": "Build a barracks", "passed": "barracks_built", 
		"beats": [

			{"do": "digger"}, 
			{"say": "T14", "unless": "barracks_staked", "cam": "hq", "show": [[0.0, {"flow": "build", "tab": "base", "tool": "BARRACKS", "where": "build_ground"}]]}, 
			{"wait": "barracks_staked", "card": "BASE tab, BARRACKS, then the green ground", 
				"show": [[0.0, {"flow": "build", "tab": "base", "tool": "BARRACKS", "where": "build_ground"}]]}, 
			{"say": "T15", "show": [[0.0, {"world": "barracks"}], [0.534, {"world": "barracks"}, {"world": "digger"}], [0.682, {"world": "barracks"}, {"ghost": "digger_site"}]]}, 
			{"wait": "barracks_built", "card": "Select the digger, then right-click the site", "mouse": "right", 
				"show": [[0.0, {"world": "barracks"}, {"world": "digger"}, {"ghost": "digger_site"}]]}, 
		]}, 
	{"id": "train", "chapter": 5, "goal": "Train a rifle squad", "ready": "barracks_built", 
		"beats": [
			{"say": "T16", "unless": "squad_bought", "show": [[0.0, {"flow": "build", "tab": "inf", "tool": "SQ_RIFLES", "where": ""}]]}, 
			{"wait": "squad_bought", "card": "INFANTRY tab, RIFLE SQUAD", 
				"show": [[0.0, {"flow": "build", "tab": "inf", "tool": "SQ_RIFLES", "where": ""}]]}, 
			{"say": "T17", "show": [[0.0, {"ui": "men"}]]}, 
			{"say": "T18", "show": [[0.0, {"flow": "select", "then": {"ui": "squad_ammo"}}], [0.531, {"world": "crates"}]]}, 
			{"say": "T19", "show": [[0.0, {"flow": "select", "then": {"ui": "ammo_auto"}}]]}, 
			{"wait": "squad_out", "card": "The rifle squad is training", 
				"show": [[0.0, {"world": "barracks"}]]}, 
		]}, 
	{"id": "point", "chapter": 5, "goal": "Take the capture point", "passed": "point_ours", 
		"beats": [
			{"say": "T28", "cam": "point", "show": [[0.0, {"world": "point_ring"}]]}, 


			{"wait": "point_ours", "card": "Stand your men on the capture point", "tips": true, 
				"show": [[0.0, {"flow": "select", "then": {"world": "point_ring"}}]]}, 
			{"say": "T29", "show": [[0.0, {"ui": "points"}], [0.708, {"ui": "men"}]]}, 
		]}, 



	{"id": "drop", "chapter": 5, "goal": "Take a supply drop", "ready": "drops_on", "passed": "drop_ours", 
		"beats": [
			{"do": "supply_drop"}, 
			{"wait": "drop_down", "card": "A supply drop is coming down", "timeout": 70.0, 
				"show": [[0.0, {"world": "drop"}]]}, 
			{"say": "X06", "cam": "drop", "show": [[0.0, {"world": "drop"}]]}, 
			{"wait": "drop_ours", "card": "Stand your men by the crate until it is yours", "mouse": "right", "timeout": 180.0, 
				"show": [[0.0, {"flow": "select", "then": {"world": "drop"}}]]}, 
			{"say": "X07", "if": "drop_ours", "show": [[0.0, {"ui": "supply"}]]}, 
		]}, 
	{"id": "village", "chapter": 5, "goal": "Hold the village square", "ready": "has_square", "passed": "square_ours", 
		"beats": [
			{"say": "T30", "cam": "square", "show": [[0.0, {"world": "square"}], [0.499, {"world": "square"}, {"ui": "town"}]]}, 
			{"wait": "square_ours", "card": "Stand your men on the village square", 
				"show": [[0.0, {"flow": "select", "then": {"world": "square"}}, {"ui": "town"}]]}, 
		]}, 
	{"id": "fob", "chapter": 5, "goal": "Build a forward base", "passed": "fob_built", 
		"beats": [

			{"say": "X03", "unless": "fob_staked", "show": [[0.0, {"ui": "step_skip"}]]}, 
			{"say": "T31", "unless": "fob_staked", "cam": "fob_site", 
				"show": [[0.0, {"flow": "build", "tab": "base", "tool": "FOB", "where": "fob_site"}]]}, 
			{"wait": "fob_staked", "card": "BASE tab, FORWARD BASE, where your men stand", 
				"show": [[0.0, {"flow": "build", "tab": "base", "tool": "FOB", "where": "fob_site"}]]}, 




			{"say": "T32b", "unless": "fob_crewed", "cam": "fob", "show": [[0.0, {"flow": "crew"}]]}, 
			{"wait": "fob_crewed", "card": "Select your men, then right-click the forward base", "mouse": "right", 
				"show": [[0.0, {"flow": "crew"}]]}, 
			{"say": "T32", "show": [[0.0, {"world": "fob"}]]}, 
			{"wait": "fob_built", "card": "Your men are digging it in", "show": [[0.0, {"world": "fob"}, {"world": "digger"}]]}, 
			{"say": "T33", "cam": "fob", "show": [[0.0, {"world": "fob"}, {"world": "road_fob"}]]}, 
		]}, 
	{"id": "outpost", "chapter": 5, "goal": "Place an outpost", "ready": "fob_built", "passed": "post_placed", 
		"beats": [
			{"say": "T34", "cam": "post_site", "show": [[0.0, {"flow": "build", "tab": "base", "tool": "OUTPOST", "where": "post_site"}]]}, 
			{"wait": "post_placed", "card": "OUTPOST: click, hold and drag to face the enemy", 
				"show": [[0.0, {"flow": "build", "tab": "base", "tool": "OUTPOST", "where": "post_site"}]]}, 
			{"say": "T35", "show": [[0.0, {"world": "chain"}], [0.243, {"world": "chain"}, {"world": "runner"}]]}, 
		]}, 
	{"id": "dig", "chapter": 5, "goal": "Dig a trench and site a machine gun", 
		"beats": [
			{"do": "digger"}, 
			{"say": "T36", "unless": "trench_drawn", "cam": "trench_line", 
				"show": [[0.0, {"flow": "build", "tab": "def", "tool": "TRENCH", "where": "trench_line"}]]}, 
			{"wait": "trench_drawn", "card": "DEFENCES tab, TRENCH, then draw it", 
				"show": [[0.0, {"flow": "build", "tab": "def", "tool": "TRENCH", "where": "trench_line"}]]}, 
			{"say": "T37", "show": [[0.0, {"world": "trench"}, {"world": "digger"}], [0.295, {"world": "trench"}, {"ghost": "digger_trench"}]]}, 
			{"say": "T38", "unless": "mg_placed", "show": [[0.0, {"flow": "build", "tab": "def", "tool": "HMG", "where": "mg_site"}]]}, 
			{"wait": "mg_placed", "card": "DEFENCES tab, MACHINE GUN, then place it", 
				"show": [[0.0, {"flow": "build", "tab": "def", "tool": "HMG", "where": "mg_site"}]]}, 
			{"wait": "mg_manned", "card": "Select men, then right-click the gun", "mouse": "right", 
				"show": [[0.0, {"flow": "select", "then": {"world": "mg"}}, {"ghost": "rclick_mg"}]]}, 
		]}, 
	{"id": "ammo", "chapter": 5, "goal": "Buy an ammo truck", "ready": "fob_built", "passed": "ammo_bought", 
		"beats": [
			{"say": "T39", "show": [[0.0, {"flow": "panel", "base": "fob", "button": "buy_ammo"}]]}, 
			{"wait": "ammo_bought", "card": "Click your forward base, then AMMO TRUCK", "mouse": "left", 
				"show": [[0.0, {"flow": "panel", "base": "fob", "button": "buy_ammo"}]]}, 
		]}, 
	{"id": "end", "chapter": 5, "goal": "That is the basics", 
		"beats": [
			{"say": "T44", "cam": "pull_back", "show": []}, 
			{"say": "T45", "show": [[0.0, {"ui": "supply"}, {"keys": "help"}]]}, 
			{"say": "T46", "show": []}, 
			{"do": "end_card"}, 
			{"wait": "end_choice", "card": ""}, 
		]}, 
]



static func at(i: int) -> Dictionary:
	return STEPS[i] if i >= 0 and i < STEPS.size() else {}


static func count() -> int:
	return STEPS.size()



static func index_of(id: String) -> int:
	for i in STEPS.size():
		if String((STEPS[i] as Dictionary).id) == id:
			return i
	return -1



static func lines() -> PackedStringArray:
	var out: = PackedStringArray()
	for s: Dictionary in STEPS:
		for b: Dictionary in s.beats:
			if b.has("say") and not out.has(String(b.say)):
				out.append(String(b.say))
	return out
