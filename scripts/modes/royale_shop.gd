class_name RoyaleShop
extends RefCounted


static var _cut_043170_1: bool = false
static var _cut_043170_2: bool = false
static var _cut_043170_3: bool = false
static var _cut_043170_4: bool = false
static var _cut_043170_5: bool = false
static var _cut_043170_6: bool = false
static var _cut_043170_7: bool = false
static var _cut_043170_8: bool = false
static var _cut_043170_9: bool = false
static var _cut_043170_10: bool = false
static var _cut_043170_11: bool = false
static var _cut_043170_12: bool = false
static var _cut_043170_13: bool = false
static var _cut_043170_14: bool = false
static var _cut_043170_15: bool = false
static var _cut_043170_16: bool = false
static var _cut_043170_17: bool = false
static var _cut_043170_18: bool = false
static var _cut_043170_19: bool = false
static var _cut_043170_20: bool = false
static var _cut_043170_21: bool = false
const BOOK: = [
	{"id": "ammo", "name": "AMMO DROP", "price": 150.0, "card": "supply_dump", "how": "here", "stage": 0, 
		"say": "A CRATE AT YOUR POSITION"}, 
	{"id": "smoke", "name": "SMOKE DROP", "price": 100.0, "card": "camo_net", "how": "aim", "stage": 0, 
		"say": "A WALL OF SMOKE WHERE YOU CLICK"}, 
	{"id": "drone", "name": "RECON DRONE", "price": 200.0, "card": "drone_op", "how": "aim", "stage": 0, 
		"say": "20 SECONDS OF EYES WHERE YOU CLICK"}, 
	{"id": "tent", "name": "MEDIC TENT", "price": 300.0, "card": "medic_tent", "how": "here", "stage": 0, 
		"say": "DROPPED BESIDE YOU"}, 
	{"id": "post", "name": "MEDIC POST", "price": 300.0, "card": "medic", "how": "house", "stage": 0, 
		"say": "CLICK A HOUSE NEAR YOUR MEN"}, 
	{"id": "medevac", "name": "MEDEVAC MAN", "price": 100.0, "card": "medevac", "how": "tent", "stage": 0, 
		"say": "TWO AT YOUR TENT AT MOST"}, 
	{"id": "salvo", "name": "MORTAR SALVO", "price": 600.0, "card": "mortar_team", "how": "aim", "stage": 2, 
		"say": "THREE ROUNDS NEAR WHERE YOU CLICK"}, 
	{"id": "hull", "name": "KOZAK", "price": 900.0, "card": "kozak", "how": "here", "stage": 0, 
		"say": "ON FIVE PARACHUTES, ONE A SQUAD"}, 
]
const BOOK_MADE_OVER: = [
	{"id": "ammo", "name": "AMMO DROP", "price": 150.0, "card": "supply_dump", "how": "here", "stage": 0, "from": 0.0, 
		"say": "A CRATE AT YOUR POSITION"}, 
	{"id": "medical", "name": "MEDICAL SUPPLIES", "price": 200.0, "card": "medic", "how": "here", "stage": 0, "from": 0.0, 
		"say": "A CASE BY CHUTE AT YOUR MEN"}, 
	{"id": "kit", "name": "REPAIR KIT", "price": 250.0, "card": "engineer", "how": "here", "stage": 0, "from": 0.0, 
		"say": "MENDS ONE HULL OF YOURS"}, 
	{"id": "smoke", "name": "SMOKE DROP", "price": 100.0, "card": "camo_net", "how": "aim", "stage": 0, "from": 0.0, 
		"say": "A WALL OF SMOKE WHERE YOU CLICK"}, 
	{"id": "drone", "name": "RECON DRONE", "price": 200.0, "card": "drone_op", "how": "aim", "stage": 0, "from": 0.0, 
		"say": "20 SECONDS OF EYES WHERE YOU CLICK"}, 
	{"id": "salvo", "name": "MORTAR SALVO", "price": 600.0, "card": "mortar_team", "how": "aim", "stage": 0, "from": 600.0, 
		"say": "THREE ROUNDS NEAR WHERE YOU CLICK"}, 
	{"id": "hull", "name": "KOZAK", "price": 900.0, "card": "kozak", "how": "here", "stage": 0, "from": 0.0, 
		"say": "ON FIVE PARACHUTES"}, 
	{"id": "ifv", "name": "BMP", "price": 1600.0, "card": "bmp", "how": "here", "stage": 0, "from": 300.0, 
		"say": "THE IFV, ON FIVE PARACHUTES"}, 
	{"id": "tank", "name": "TANK", "price": 2800.0, "card": "t90", "how": "here", "stage": 0, "from": 600.0, 
		"say": "THE TANK, ON FIVE PARACHUTES"}, 
]
const HULLS_MOST: = 2
const MEDEVAC_MOST: = 2
const POST_REACH: = 60.0
const POST_HOUSE: = 18.0
const SALVO_WARN: = 6.0
const SALVO_ROUNDS: = 3
const SALVO_GAP: = 1.6
const SALVO_SPREAD: = 20.0
const DRONE_S: = 20.0
const DRONE_R: = 85.0
var royale: Royale = null
var game: Node = null
var hulls: = {}
var tents: = {}
var tent_coming: = {}
var drones: Array = []
var salvos: Array = []
var _net: SupplyNet = null
var crates_landed: = 0
var hulls_landed: = 0
var tents_landed: = 0
var bought: Dictionary = {}
const CACHE_CODE: = 100
var _coming: = {}
func hulls_of(team: int) -> int:
	if not _cut_043170_1:
		_cut_043170_1 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:hulls_of")
	var _cut: int
	return _cut
func _init(r: Royale) -> void :
	if not _cut_043170_2:
		_cut_043170_2 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:_init")
static func book() -> Array:
	if not _cut_043170_3:
		_cut_043170_3 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:book")
	var _cut: Array
	return _cut
static func item(id: String) -> Dictionary:
	if not _cut_043170_4:
		_cut_043170_4 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:item")
	var _cut: Dictionary
	return _cut
func price_of(id: String) -> float:
	if not _cut_043170_5:
		_cut_043170_5 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:price_of")
	var _cut: float
	return _cut
func has_tent(team: int) -> bool:
	if not _cut_043170_6:
		_cut_043170_6 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:has_tent")
	var _cut: bool
	return _cut
func medevac_count(team: int) -> int:
	if not _cut_043170_7:
		_cut_043170_7 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:medevac_count")
	var _cut: int
	return _cut
static func hull_kind(faction: int) -> int:
	if not _cut_043170_8:
		_cut_043170_8 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:hull_kind")
	var _cut: int
	return _cut
static func hull_scene(kind: int) -> String:
	if not _cut_043170_9:
		_cut_043170_9 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:hull_scene")
	var _cut: String
	return _cut
static func hull_word(faction: int) -> String:
	if not _cut_043170_10:
		_cut_043170_10 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:hull_word")
	var _cut: String
	return _cut
static func card_of(e: Dictionary, faction: int) -> String:
	if not _cut_043170_11:
		_cut_043170_11 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:card_of")
	var _cut: String
	return _cut
func why_not(team: int, id: String) -> String:
	if not _cut_043170_12:
		_cut_043170_12 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:why_not")
	var _cut: String
	return _cut
func order(team: int, id: String, at: Vector3) -> String:
	if not _cut_043170_13:
		_cut_043170_13 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:order")
	var _cut: String
	return _cut
func send(kind: int, team: int, at: Vector3, hull: = -1) -> void :
	if not _cut_043170_14:
		_cut_043170_14 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:send")
func load_down(l: RoyaleDrop.Load) -> void :
	if not _cut_043170_15:
		_cut_043170_15 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:load_down")
func _raise_tent(team: int, at: Vector3, post: bool) -> Facility:
	if not _cut_043170_16:
		_cut_043170_16 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:_raise_tent")
	var _cut: Facility
	return _cut
func is_post(f: Facility) -> bool:
	if not _cut_043170_17:
		_cut_043170_17 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:is_post")
	var _cut: bool
	return _cut
func _mark_post(f: Facility) -> void :
	if not _cut_043170_18:
		_cut_043170_18 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:_mark_post")
func _house_door(team: int, at: Vector3) -> Vector3:
	if not _cut_043170_19:
		_cut_043170_19 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:_house_door")
	var _cut: Vector3
	return _cut
func tick(delta: float) -> void :
	if not _cut_043170_20:
		_cut_043170_20 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:tick")
func _drone_look(d: Dictionary) -> void :
	if not _cut_043170_21:
		_cut_043170_21 = true
		print("[demo-cut] res://scripts/modes/royale_shop.gd:_drone_look")
