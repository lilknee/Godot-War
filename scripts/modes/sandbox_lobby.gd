class_name SandboxLobby
extends RefCounted


static var _cut_ce53a6_1: bool = false
static var _cut_ce53a6_2: bool = false
static var _cut_ce53a6_3: bool = false
static var enabled: bool = not UserArgs.args.has("--nosandboxlobby")
const WORD: = "SANDBOX"
const MEMBERS: = 6
const SEATS: Array[String] = ["w1", "w2", "w3", "e1", "e2", "e3"]
const SEAT_NAME: = {"w1": "WEST  ·  1", "w2": "WEST  ·  2", "w3": "WEST  ·  3", 
	"e1": "EAST  ·  1", "e2": "EAST  ·  2", "e3": "EAST  ·  3"}
static func summary() -> String:
	if not _cut_ce53a6_1:
		_cut_ce53a6_1 = true
		print("[demo-cut] res://scripts/modes/sandbox_lobby.gd:summary")
	var _cut: String
	return _cut
static func begin_lobby(g: Game, lb, versus: bool) -> void :
	if not _cut_ce53a6_2:
		_cut_ce53a6_2 = true
		print("[demo-cut] res://scripts/modes/sandbox_lobby.gd:begin_lobby")
static func _begin_with_plate(g: Game, c: MatchConfig) -> void :
	if not _cut_ce53a6_3:
		_cut_ce53a6_3 = true
		print("[demo-cut] res://scripts/modes/sandbox_lobby.gd:_begin_with_plate")
