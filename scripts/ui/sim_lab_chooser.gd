class_name SimLabChooser
extends CanvasLayer


static var _cut_0a2710_1: bool = false
static var _cut_0a2710_2: bool = false
static var _cut_0a2710_3: bool = false
static var _cut_0a2710_4: bool = false
static var _cut_0a2710_5: bool = false
static var _cut_0a2710_6: bool = false
static var _cut_0a2710_7: bool = false
static var _cut_0a2710_8: bool = false
const PARTS: = preload("res://scripts/ui/sim_lab_page.gd")
const SIM: = "res://scripts/modes/sim_lab.gd"
const SELF: = "res://scripts/ui/sim_lab_chooser.gd"
const LAYER: = 52
const W: = 460.0
const LABS: = [
	["cqb", "CQB LAB", "Four men at one building held by two, breach after breach, on every kind of building."], 
	["skirmish", "SKIRMISH LAB", "The general against the general, a whole skirmish, match after match, on the maps you choose."], 
]
static var live: Node = null
static var skirmish_on: bool = not UserArgs.args.has("--noskirmishlab")
var game: Game = null
var pane: Control = null
var tiles: = {}
var back: Button = null
static func open_over(_over: Node, g: Game) -> Node:
	if not _cut_0a2710_1:
		_cut_0a2710_1 = true
		print("[demo-cut] res://scripts/ui/sim_lab_chooser.gd:open_over")
	var _cut: Node
	return _cut
func _ready() -> void :
	if not _cut_0a2710_2:
		_cut_0a2710_2 = true
		print("[demo-cut] res://scripts/ui/sim_lab_chooser.gd:_ready")
func _exit_tree() -> void :
	if not _cut_0a2710_3:
		_cut_0a2710_3 = true
		print("[demo-cut] res://scripts/ui/sim_lab_chooser.gd:_exit_tree")
func _label(parent: Node, px: int, ink: Color, weight: = 450, track: = 0.0) -> Label:
	if not _cut_0a2710_4:
		_cut_0a2710_4 = true
		print("[demo-cut] res://scripts/ui/sim_lab_chooser.gd:_label")
	var _cut: Label
	return _cut
func _place() -> void :
	if not _cut_0a2710_5:
		_cut_0a2710_5 = true
		print("[demo-cut] res://scripts/ui/sim_lab_chooser.gd:_place")
func pick(kind: String) -> void :
	if not _cut_0a2710_6:
		_cut_0a2710_6 = true
		print("[demo-cut] res://scripts/ui/sim_lab_chooser.gd:pick")
func close() -> void :
	if not _cut_0a2710_7:
		_cut_0a2710_7 = true
		print("[demo-cut] res://scripts/ui/sim_lab_chooser.gd:close")
func _input(e: InputEvent) -> void :
	if not _cut_0a2710_8:
		_cut_0a2710_8 = true
		print("[demo-cut] res://scripts/ui/sim_lab_chooser.gd:_input")
class _Glass:
	extends Control
	func _init() -> void :
		pass
	func _draw() -> void :
		pass
