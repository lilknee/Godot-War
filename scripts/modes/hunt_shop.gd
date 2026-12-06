class_name HuntShop
extends RefCounted


static var _cut_611828_1: bool = false
static var _cut_611828_2: bool = false
static var _cut_611828_3: bool = false
static var _cut_611828_4: bool = false
static var _cut_611828_5: bool = false
static var _cut_611828_6: bool = false
static var _cut_611828_7: bool = false
static var _cut_611828_8: bool = false
static var _cut_611828_9: bool = false
static var _cut_611828_10: bool = false
static var _cut_611828_11: bool = false
static var _cut_611828_12: bool = false
const DROP_ID: = 100000
const SECTION: = [SoldierClass.Kind.LMG, SoldierClass.Kind.ROCKET, SoldierClass.Kind.MEDIC, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN, 
	SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN]
const AMMO_PRICE: = 150
const SMOKE_PRICE: = 100
const TEAMS: = [
	{"id": "section", "name": "RIFLE SECTION", "kinds": SECTION, "tool": CommandLayer.Tool.RIFLEMAN, 
		"say": "EIGHT MEN ON PARACHUTES"}, 
	{"id": "atgm", "name": "ATGM TEAM", "kinds": [SoldierClass.Kind.ATGM], "tool": CommandLayer.Tool.ATGM, 
		"say": "THE GUNNER AND HIS NO. 2"}, 
	{"id": "recon", "name": "SNIPER TEAM", "kinds": [SoldierClass.Kind.SNIPER], "tool": CommandLayer.Tool.RECON, 
		"say": "THE SNIPER AND HIS SPOTTER"}, 
	{"id": "mortar", "name": "MORTAR TEAM", "kinds": [SoldierClass.Kind.MORTAR], "tool": CommandLayer.Tool.MORTAR, 
		"say": "THE TUBE AND ITS CREW"}, 
]
const NOT_DROPPED: = [Vehicle.Kind.HIND, Vehicle.Kind.BLACKHAWK]
var hunt = null
var game: Node = null
var coming: = {}
var _next: = 1
var bought: = 0
var landed: = 0
var by_road: = 0
func _init(h) -> void :
	if not _cut_611828_1:
		_cut_611828_1 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:_init")
static var _books: = {}
static func book(f: int) -> Array:
	if not _cut_611828_2:
		_cut_611828_2 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:book")
	var _cut: Array
	return _cut
static func _book(f: int) -> Array:
	if not _cut_611828_3:
		_cut_611828_3 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:_book")
	var _cut: Array
	return _cut
static func item(f: int, id: String) -> Dictionary:
	if not _cut_611828_4:
		_cut_611828_4 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:item")
	var _cut: Dictionary
	return _cut
func supply(team: int) -> float:
	if not _cut_611828_5:
		_cut_611828_5 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:supply")
	var _cut: float
	return _cut
func men_of(p) -> int:
	if not _cut_611828_6:
		_cut_611828_6 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:men_of")
	var _cut: int
	return _cut
func coming_of(p) -> int:
	if not _cut_611828_7:
		_cut_611828_7 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:coming_of")
	var _cut: int
	return _cut
func why_not(p, id: String, at: = Vector3.INF) -> String:
	if not _cut_611828_8:
		_cut_611828_8 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:why_not")
	var _cut: String
	return _cut
func order(p, id: String, at: = Vector3.INF) -> String:
	if not _cut_611828_9:
		_cut_611828_9 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:order")
	var _cut: String
	return _cut
func send(kind: int, p, at: Vector3, id: int, hull: int, n: int) -> void :
	if not _cut_611828_10:
		_cut_611828_10 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:send")
func start(kind: int, team: int, at: Vector3, id: int, hull: int, n: int, col: int) -> void :
	if not _cut_611828_11:
		_cut_611828_11 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:start")
func load_down(l: RoyaleDrop.Load) -> void :
	if not _cut_611828_12:
		_cut_611828_12 = true
		print("[demo-cut] res://scripts/modes/hunt_shop.gd:load_down")
