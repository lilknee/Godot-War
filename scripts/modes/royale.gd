class_name Royale
extends Node


static var _cut_3b058f_1: bool = false
static var _cut_3b058f_2: bool = false
static var _cut_3b058f_3: bool = false
static var _cut_3b058f_4: bool = false
static var _cut_3b058f_5: bool = false
static var _cut_3b058f_6: bool = false
static var _cut_3b058f_7: bool = false
static var _cut_3b058f_8: bool = false
static var _cut_3b058f_9: bool = false
static var _cut_3b058f_10: bool = false
static var _cut_3b058f_11: bool = false
static var _cut_3b058f_12: bool = false
static var _cut_3b058f_13: bool = false
static var _cut_3b058f_14: bool = false
static var _cut_3b058f_15: bool = false
static var _cut_3b058f_16: bool = false
static var _cut_3b058f_17: bool = false
static var _cut_3b058f_18: bool = false
static var _cut_3b058f_19: bool = false
static var _cut_3b058f_20: bool = false
static var _cut_3b058f_21: bool = false
static var _cut_3b058f_22: bool = false
static var _cut_3b058f_23: bool = false
static var _cut_3b058f_24: bool = false
static var _cut_3b058f_25: bool = false
static var _cut_3b058f_26: bool = false
static var _cut_3b058f_27: bool = false
static var _cut_3b058f_28: bool = false
static var _cut_3b058f_29: bool = false
static var _cut_3b058f_30: bool = false
static var _cut_3b058f_31: bool = false
static var _cut_3b058f_32: bool = false
static var _cut_3b058f_33: bool = false
static var _cut_3b058f_34: bool = false
static var _cut_3b058f_35: bool = false
static var _cut_3b058f_36: bool = false
static var _cut_3b058f_37: bool = false
static var _cut_3b058f_38: bool = false
static var _cut_3b058f_39: bool = false
static var _cut_3b058f_40: bool = false
static var _cut_3b058f_41: bool = false
static var _cut_3b058f_42: bool = false
static var _cut_3b058f_43: bool = false
static var _cut_3b058f_44: bool = false
static var _cut_3b058f_45: bool = false
static var _cut_3b058f_46: bool = false
static var _cut_3b058f_47: bool = false
static var _cut_3b058f_48: bool = false
static var _cut_3b058f_49: bool = false
static var _cut_3b058f_50: bool = false
static var _cut_3b058f_51: bool = false
static var _cut_3b058f_52: bool = false
static var _cut_3b058f_53: bool = false
static var _cut_3b058f_54: bool = false
static var _cut_3b058f_55: bool = false
static var _cut_3b058f_56: bool = false
static var _cut_3b058f_57: bool = false
static var _cut_3b058f_58: bool = false
static var _cut_3b058f_59: bool = false
static var _cut_3b058f_60: bool = false
static var _cut_3b058f_61: bool = false
static var _cut_3b058f_62: bool = false
static var _cut_3b058f_63: bool = false
static var _cut_3b058f_64: bool = false
static var _cut_3b058f_65: bool = false
static var _cut_3b058f_66: bool = false
static var _cut_3b058f_67: bool = false
static var _cut_3b058f_68: bool = false
static var _cut_3b058f_69: bool = false
static var _cut_3b058f_70: bool = false
static var _cut_3b058f_71: bool = false
static var _cut_3b058f_72: bool = false
static var _cut_3b058f_73: bool = false
static var _cut_3b058f_74: bool = false
static var _cut_3b058f_75: bool = false
static var _cut_3b058f_76: bool = false
static var _cut_3b058f_77: bool = false
static var _cut_3b058f_78: bool = false
static var _cut_3b058f_79: bool = false
static var _cut_3b058f_80: bool = false
static var _cut_3b058f_81: bool = false
enum Phase{PICK, FLIGHT, FIGHT, OVER}
const WORD: = "SQUADS"
const SIDES: = 20
const LINE_KEEP: = 3.0
const LINE_LAST: = 14.0
const MORTAR_ROUNDS: = 6
const MORTAR_BLAST: = 0.75
const GIVE_UP_MEN: = 2
const GIVE_UP_LOAD: = 0.15
const GIVE_UP_PINNED: = 0.75
const BLEED_K: = 3.0
const MEN: = 5
const ROOM: = 8
const PAY_KILL: = 100.0
const PAY_TURN: = 150.0
const PAY_RING: = 50.0
const PAY_CRATE: = 120.0
const START_SUPPLY: = 0.0
const OUT_AFTER: = 22.0
const CRATE_R: = 3.2
const CRATE_EVERY: = 90.0
const CRATE_FIRST: = 120.0
const CRATE_IN: = 0.62
const XP_K: = 2.2
const BREAK_K: = 0.6
const CALL_EVERY: = 24.0
const QUIET_R: = 150.0
const QUIET_SCREEN: = 60.0
const QUIET_STRIDE: = 3
const MOST_STEPS: = 2
const SQUAD_COLORS: Array[Color] = [Color("e6194b"), Color("3cb44b"), Color("ffe119"), Color("4363d8"), Color("f58231"), 
	Color("911eb4"), Color("42d4f4"), Color("f032e6"), Color("bfef45"), Color("fabed4"), Color("469990"), Color("dcbeff"), 
	Color("9a6324"), Color("fffac8"), Color("800000"), Color("aaffc3"), Color("808000"), Color("ffd8b1"), Color("000075"), 
	Color("a9a9a9")]
const SQUAD_WORDS: Array[String] = ["RED", "GREEN", "YELLOW", "BLUE", "ORANGE", "PURPLE", "CYAN", "MAGENTA", "LIME", 
	"PINK", "TEAL", "LAVENDER", "BROWN", "BEIGE", "MAROON", "MINT", "OLIVE", "APRICOT", "NAVY", "GREY"]
const LOADOUTS: = [
	[SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.ROCKET, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN], 
	[SoldierClass.Kind.MARKSMAN, SoldierClass.Kind.LMG, SoldierClass.Kind.RIFLEMAN, 
		SoldierClass.Kind.ROCKET, SoldierClass.Kind.RIFLEMAN], 
	[SoldierClass.Kind.MORTAR, SoldierClass.Kind.MORTAR_AMMO, SoldierClass.Kind.LMG, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN], 
	[SoldierClass.Kind.LMG, SoldierClass.Kind.LMG, SoldierClass.Kind.ROCKET, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN], 
	[SoldierClass.Kind.ATGM, SoldierClass.Kind.ATGM_AMMO, SoldierClass.Kind.LMG, 
		SoldierClass.Kind.RIFLEMAN, SoldierClass.Kind.RIFLEMAN], 
	[SoldierClass.Kind.SNIPER, SoldierClass.Kind.SPOTTER, SoldierClass.Kind.ROCKET, 
		SoldierClass.Kind.LMG, SoldierClass.Kind.RIFLEMAN], 
]
static var on: = false
static var enabled: bool = not UserArgs.args.has("--noroyale")
static var _wide: = false
class Party:
	extends RefCounted
	var team: = 0
	var human: = false
	var faction: = 0
	var kinds: Array = []
	var looks: Array = []
	var men: Array = []
	var squads: Array = []
	var spot: = Vector3.INF
	var spots: Array = []
	var jumped: = false
	var jump_at: = 0.0
	var asleep: = true
	var landed: = 0
	var out: = false
	var place: = 0
	var none_t: = 0.0
	var net_purse: SupplyNet = null
	var _supply: = START_SUPPLY
	var supply: float
	var caches: = 0
	var taken_wounded: = 0
	var kits: = 0
	var kills: = 0
	var turned: = 0
	var lost_to_turn: = 0
	var bought: = 0
	var mind: RoyaleMind = null
	var story: Array[String] = []
	var kills_by: Dictionary = {}
	var ring_paid: = 0
	func _init(t: int) -> void :
		pass
var game: Game = null
var phase: = Phase.PICK
var clock: = 0.0
var sides: Array[Party] = []
var ring: RoyaleRing = null
var drop: RoyaleDrop = null
var shop: RoyaleShop = null
var hud: RoyaleHud = null
var page = null
var rng: = RandomNumberGenerator.new()
var dice: = 0
var last_spot: = Vector2.ZERO
var winner: = -1
var sides_left: = SIDES
var men_left: = 0
var feed: Array = []
var _looks: = {}
var _landing: = {}
var _t_sides: = 0.0
var _crate_at: = CRATE_FIRST
var _crates_unpaid: Array = []
var _next_mind: = 0
var _mind_t: = 0.0
var _leaving: Array = []
var _claimable: = {}
var _quiet_buf: Array = []
static var _tested: bool = ( func() -> bool:
	for a in UserArgs.args:
		if a.begins_with("--nettest"):
			return true
	return false).call()
var _call_t: = 30.0
var quiet_men: = 0
var _steps_were: = 0
var _await_joiner: = false
var _end_at: = -1.0
var _await_t: = 0.0
static var quiet_on: bool = not UserArgs.args.has("--noroyalequiet")
var _cams: = {}
var _follow_chutes: = true
var turned_total: = 0
var claimed_total: = 0
var talked_total: = 0
var crates_sent: = 0
var net: NetRoyale = null
var loot: RoyaleLoot = null
var wounded: RoyaleWounded = null
var pact: RoyalePact = null
static func sync(cfg: MatchConfig) -> void :
	if not _cut_3b058f_1:
		_cut_3b058f_1 = true
		print("[demo-cut] res://scripts/modes/royale.gd:sync")
static func squads_n() -> int:
	if not _cut_3b058f_2:
		_cut_3b058f_2 = true
		print("[demo-cut] res://scripts/modes/royale.gd:squads_n")
	var _cut: int
	return _cut
static func room() -> int:
	if not _cut_3b058f_3:
		_cut_3b058f_3 = true
		print("[demo-cut] res://scripts/modes/royale.gd:room")
	var _cut: int
	return _cut
static func widen_tables(me: int) -> void :
	if not _cut_3b058f_4:
		_cut_3b058f_4 = true
		print("[demo-cut] res://scripts/modes/royale.gd:widen_tables")
static func _narrow_tables() -> void :
	if not _cut_3b058f_5:
		_cut_3b058f_5 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_narrow_tables")
static func others_in_bins(bins: Array, skip_team: int, at: Vector3, radius: float, size: float, out: Array) -> Array:
	if bins.is_empty():
		return out
	var g: Dictionary = bins[0]
	if g.is_empty():
		return out
	var r: = int(ceil(radius / size))
	var cx: = int(floor(at.x / size))
	var cz: = int(floor(at.z / size))
	var also: = RoyalePact.truce_with(skip_team)
	for dz in range( - r, r + 1):
		for dx in range( - r, r + 1):
			var k: = Vector2i(cx + dx, cz + dz)
			if g.has(k):
				for s in g[k]:
					if s.team != skip_team and s.team != also:
						out.append(s)
	return out
static func friends_in_bins(bins: Array, team: int, at: Vector3, radius: float, size: float, out: Array) -> Array:
	if bins.is_empty():
		return out
	var g: Dictionary = bins[0]
	if g.is_empty():
		return out
	var r: = int(ceil(radius / size))
	var cx: = int(floor(at.x / size))
	var cz: = int(floor(at.z / size))
	var also: = RoyalePact.truce_with(team)
	for dz in range( - r, r + 1):
		for dx in range( - r, r + 1):
			var k: = Vector2i(cx + dx, cz + dz)
			if g.has(k):
				for s in g[k]:
					if s.team == team or (also >= 0 and s.team == also):
						out.append(s)
	return out
static func desert_pick() -> bool:
	if not _cut_3b058f_6:
		_cut_3b058f_6 = true
		print("[demo-cut] res://scripts/modes/royale.gd:desert_pick")
	var _cut: bool
	return _cut
static func ground_pick() -> String:
	if not _cut_3b058f_7:
		_cut_3b058f_7 = true
		print("[demo-cut] res://scripts/modes/royale.gd:ground_pick")
	var _cut: String
	return _cut
static func set_desert_pick(on_: bool) -> void :
	if not _cut_3b058f_8:
		_cut_3b058f_8 = true
		print("[demo-cut] res://scripts/modes/royale.gd:set_desert_pick")
static func set_ground_pick(g: String) -> void :
	if not _cut_3b058f_9:
		_cut_3b058f_9 = true
		print("[demo-cut] res://scripts/modes/royale.gd:set_ground_pick")
static func play_from_menu(g: Game) -> void :
	if not _cut_3b058f_10:
		_cut_3b058f_10 = true
		print("[demo-cut] res://scripts/modes/royale.gd:play_from_menu")
static func _begin_with_plate(g: Game, c: MatchConfig) -> void :
	if not _cut_3b058f_11:
		_cut_3b058f_11 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_begin_with_plate")
static func seats_to_sides(lb) -> Array:
	if not _cut_3b058f_12:
		_cut_3b058f_12 = true
		print("[demo-cut] res://scripts/modes/royale.gd:seats_to_sides")
	var _cut: Array
	return _cut
static func begin_lobby(g: Game, versus: bool) -> void :
	if not _cut_3b058f_13:
		_cut_3b058f_13 = true
		print("[demo-cut] res://scripts/modes/royale.gd:begin_lobby")
static func set_faction(team: int, f: int) -> void :
	if not _cut_3b058f_14:
		_cut_3b058f_14 = true
		print("[demo-cut] res://scripts/modes/royale.gd:set_faction")
func setup(g: Game) -> void :
	if not _cut_3b058f_15:
		_cut_3b058f_15 = true
		print("[demo-cut] res://scripts/modes/royale.gd:setup")
func me() -> Party:
	if not _cut_3b058f_16:
		_cut_3b058f_16 = true
		print("[demo-cut] res://scripts/modes/royale.gd:me")
	var _cut: Party
	return _cut
func on_round_spawned() -> void :
	if not _cut_3b058f_17:
		_cut_3b058f_17 = true
		print("[demo-cut] res://scripts/modes/royale.gd:on_round_spawned")
func home_of(team: int) -> Vector3:
	if not _cut_3b058f_18:
		_cut_3b058f_18 = true
		print("[demo-cut] res://scripts/modes/royale.gd:home_of")
	var _cut: Vector3
	return _cut
func pick(team: int, kinds: Array, looks: Array, faction: int) -> void :
	if not _cut_3b058f_19:
		_cut_3b058f_19 = true
		print("[demo-cut] res://scripts/modes/royale.gd:pick")
static func _clean_kinds(kinds: Array) -> Array:
	if not _cut_3b058f_20:
		_cut_3b058f_20 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_clean_kinds")
	var _cut: Array
	return _cut
func _exit_tree() -> void :
	if not _cut_3b058f_21:
		_cut_3b058f_21 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_exit_tree")
func begin() -> void :
	if not _cut_3b058f_22:
		_cut_3b058f_22 = true
		print("[demo-cut] res://scripts/modes/royale.gd:begin")
func _begin_on_the_ground() -> void :
	if not _cut_3b058f_23:
		_cut_3b058f_23 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_begin_on_the_ground")
func _camera_on_start() -> void :
	if not _cut_3b058f_24:
		_cut_3b058f_24 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_camera_on_start")
func begin_from_host(d: int, spot: Vector2, from: Vector3, dir: Vector3, factions: Array, men: Array, city_at: Vector3, 
		city_r: float, first_r: float, starts: Array = []) -> void :
	if not _cut_3b058f_25:
		_cut_3b058f_25 = true
		print("[demo-cut] res://scripts/modes/royale.gd:begin_from_host")
func _deal_sides() -> void :
	if not _cut_3b058f_26:
		_cut_3b058f_26 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_deal_sides")
func _raise_men() -> void :
	if not _cut_3b058f_27:
		_cut_3b058f_27 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_raise_men")
static func _crew(s: Soldier) -> bool:
	if not _cut_3b058f_28:
		_cut_3b058f_28 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_crew")
	var _cut: bool
	return _cut
const LIGHT_SHARE: = 2.0 / 3.0
static func _land_light(s: Soldier) -> void :
	if not _cut_3b058f_29:
		_cut_3b058f_29 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_land_light")
func _stow(s: Soldier) -> void :
	if not _cut_3b058f_30:
		_cut_3b058f_30 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_stow")
func _make_minds() -> void :
	if not _cut_3b058f_31:
		_cut_3b058f_31 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_make_minds")
func look_for(team: int, dealt: int) -> int:
	if not _cut_3b058f_32:
		_cut_3b058f_32 = true
		print("[demo-cut] res://scripts/modes/royale.gd:look_for")
	var _cut: int
	return _cut
func jump(team: int) -> bool:
	if not _cut_3b058f_33:
		_cut_3b058f_33 = true
		print("[demo-cut] res://scripts/modes/royale.gd:jump")
	var _cut: bool
	return _cut
func _pose_out(b: Soldier) -> void :
	if not _cut_3b058f_34:
		_cut_3b058f_34 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_pose_out")
func default_spot() -> Vector3:
	if not _cut_3b058f_35:
		_cut_3b058f_35 = true
		print("[demo-cut] res://scripts/modes/royale.gd:default_spot")
	var _cut: Vector3
	return _cut
func set_spot(team: int, at: Vector3) -> void :
	if not _cut_3b058f_36:
		_cut_3b058f_36 = true
		print("[demo-cut] res://scripts/modes/royale.gd:set_spot")
func spot_changed(team: int, i: int, spot: Vector3) -> Vector3:
	if not _cut_3b058f_37:
		_cut_3b058f_37 = true
		print("[demo-cut] res://scripts/modes/royale.gd:spot_changed")
	var _cut: Vector3
	return _cut
func man_down(s: Soldier, at: Vector3, yaw: float, take: = true) -> void :
	if not _cut_3b058f_38:
		_cut_3b058f_38 = true
		print("[demo-cut] res://scripts/modes/royale.gd:man_down")
func _take_spot(side: Party) -> void :
	if not _cut_3b058f_39:
		_cut_3b058f_39 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_take_spot")
func _tick_landings(delta: float) -> void :
	if not _cut_3b058f_40:
		_cut_3b058f_40 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_tick_landings")
static var line_c: = Vector2.ZERO
static var line_r: = -1.0
static var ai_teams: = {}
static func in_line(list: Array, at: Vector3, radius: float) -> Array:
	var dx: = at.x - line_c.x
	var dz: = at.z - line_c.y
	if sqrt(dx * dx + dz * dz) + radius + 4.0 < line_r:
		return list
	var r2: = (line_r - LINE_KEEP) * (line_r - LINE_KEEP)
	var out: Array = []
	for p in list:
		var ex: float = p.position.x - line_c.x
		var ez: float = p.position.z - line_c.y
		if ex * ex + ez * ez <= r2:
			out.append(p)
	return out
static func held_in(dest: Vector3, team: int, game_n: Node) -> Vector3:
	if not ai_teams.has(team):
		return dest
	var d: = Vector2(dest.x - line_c.x, dest.z - line_c.y)
	var r: = line_r - LINE_KEEP - 1.0
	if d.length() <= r:
		return dest
	var p: Vector2 = line_c + d.normalized() * r
	return game_n._free_spot(Vector3(p.x, 0.0, p.y))
func _set_mortars() -> void :
	if not _cut_3b058f_41:
		_cut_3b058f_41 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_set_mortars")
func _physics_process(delta: float) -> void :
	if not _cut_3b058f_42:
		_cut_3b058f_42 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_physics_process")
func _tick_made_over(step: float) -> void :
	if not _cut_3b058f_43:
		_cut_3b058f_43 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_tick_made_over")
func _end_for_the_test() -> void :
	if not _cut_3b058f_44:
		_cut_3b058f_44 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_end_for_the_test")
func _tick_flight() -> void :
	if not _cut_3b058f_45:
		_cut_3b058f_45 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_tick_flight")
func _edge_fire(delta: float) -> void :
	if not _cut_3b058f_46:
		_cut_3b058f_46 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_edge_fire")
func set_cam(peer: int, at: Vector3, zoom: float) -> void :
	if not _cut_3b058f_47:
		_cut_3b058f_47 = true
		print("[demo-cut] res://scripts/modes/royale.gd:set_cam")
func _tick_quiet() -> void :
	if not _cut_3b058f_48:
		_cut_3b058f_48 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_tick_quiet")
func _tick_sides(step: float) -> void :
	if not _cut_3b058f_49:
		_cut_3b058f_49 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_tick_sides")
func _side_out(s: Party) -> void :
	if not _cut_3b058f_50:
		_cut_3b058f_50 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_side_out")
func _finish() -> void :
	if not _cut_3b058f_51:
		_cut_3b058f_51 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_finish")
func over_from_host(w: int, tally: Array) -> void :
	if not _cut_3b058f_52:
		_cut_3b058f_52 = true
		print("[demo-cut] res://scripts/modes/royale.gd:over_from_host")
func out_from_host(team: int, place: int) -> void :
	if not _cut_3b058f_53:
		_cut_3b058f_53 = true
		print("[demo-cut] res://scripts/modes/royale.gd:out_from_host")
func note(words: String) -> void :
	if not _cut_3b058f_54:
		_cut_3b058f_54 = true
		print("[demo-cut] res://scripts/modes/royale.gd:note")
func pay(team: int, amount: float, words: String) -> void :
	if not _cut_3b058f_55:
		_cut_3b058f_55 = true
		print("[demo-cut] res://scripts/modes/royale.gd:pay")
func on_casualty(victim: Soldier, from) -> void :
	if not _cut_3b058f_56:
		_cut_3b058f_56 = true
		print("[demo-cut] res://scripts/modes/royale.gd:on_casualty")
func turn(m: Soldier, cap: Soldier, sur: Surrender, c) -> bool:
	if not _cut_3b058f_57:
		_cut_3b058f_57 = true
		print("[demo-cut] res://scripts/modes/royale.gd:turn")
	var _cut: bool
	return _cut
func take_healed(m: Soldier, cap: Soldier) -> bool:
	if not _cut_3b058f_58:
		_cut_3b058f_58 = true
		print("[demo-cut] res://scripts/modes/royale.gd:take_healed")
	var _cut: bool
	return _cut
func _story(side: Party, m: Soldier, cap: Soldier) -> void :
	if not _cut_3b058f_59:
		_cut_3b058f_59 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_story")
func note_of(side: Party, words: String) -> void :
	if not _cut_3b058f_60:
		_cut_3b058f_60 = true
		print("[demo-cut] res://scripts/modes/royale.gd:note_of")
func _standing(side: Party) -> int:
	if not _cut_3b058f_61:
		_cut_3b058f_61 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_standing")
	var _cut: int
	return _cut
func _swap(m: Soldier, to_t: int, sq) -> SoldierBrain:
	if not _cut_3b058f_62:
		_cut_3b058f_62 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_swap")
	var _cut: SoldierBrain
	return _cut
func _change_sides(m: Soldier, to_t: int, sq) -> void :
	if not _cut_3b058f_63:
		_cut_3b058f_63 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_change_sides")
func turned_from_host(m: Soldier, to_t: int) -> void :
	if not _cut_3b058f_64:
		_cut_3b058f_64 = true
		print("[demo-cut] res://scripts/modes/royale.gd:turned_from_host")
func note_captor_lost(m: Soldier) -> void :
	if not _cut_3b058f_65:
		_cut_3b058f_65 = true
		print("[demo-cut] res://scripts/modes/royale.gd:note_captor_lost")
func person_left(team: int, who: String) -> void :
	if not _cut_3b058f_66:
		_cut_3b058f_66 = true
		print("[demo-cut] res://scripts/modes/royale.gd:person_left")
func person_joined(team: int) -> void :
	if not _cut_3b058f_67:
		_cut_3b058f_67 = true
		print("[demo-cut] res://scripts/modes/royale.gd:person_joined")
func may_give_up(s: Soldier, a: Dictionary) -> bool:
	if not _cut_3b058f_68:
		_cut_3b058f_68 = true
		print("[demo-cut] res://scripts/modes/royale.gd:may_give_up")
	var _cut: bool
	return _cut
func _share_rounds(m: Soldier, cap: Soldier) -> void :
	if not _cut_3b058f_69:
		_cut_3b058f_69 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_share_rounds")
func _talk(m: Soldier, cap: Soldier, old: Party) -> void :
	if not _cut_3b058f_70:
		_cut_3b058f_70 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_talk")
static func _bearing_word(from: Vector3, to: Vector3) -> String:
	if not _cut_3b058f_71:
		_cut_3b058f_71 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_bearing_word")
	var _cut: String
	return _cut
func _tick_leaving(step: float) -> void :
	if not _cut_3b058f_72:
		_cut_3b058f_72 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_tick_leaving")
func _tick_crates() -> void :
	if not _cut_3b058f_73:
		_cut_3b058f_73 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_tick_crates")
func _tick_calls(step: float) -> void :
	if not _cut_3b058f_74:
		_cut_3b058f_74 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_tick_calls")
func _send_crate() -> void :
	if not _cut_3b058f_75:
		_cut_3b058f_75 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_send_crate")
func crate_landed(c) -> void :
	if not _cut_3b058f_76:
		_cut_3b058f_76 = true
		print("[demo-cut] res://scripts/modes/royale.gd:crate_landed")
func _camera_on_flight() -> void :
	if not _cut_3b058f_77:
		_cut_3b058f_77 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_camera_on_flight")
func _flight_look() -> Vector3:
	if not _cut_3b058f_78:
		_cut_3b058f_78 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_flight_look")
	var _cut: Vector3
	return _cut
func _camera_tick() -> void :
	if not _cut_3b058f_79:
		_cut_3b058f_79 = true
		print("[demo-cut] res://scripts/modes/royale.gd:_camera_tick")
static func air_off(h: float) -> float:
	if not _cut_3b058f_80:
		_cut_3b058f_80 = true
		print("[demo-cut] res://scripts/modes/royale.gd:air_off")
	var _cut: float
	return _cut
func idle_step(budget_us: int) -> bool:
	if not _cut_3b058f_81:
		_cut_3b058f_81 = true
		print("[demo-cut] res://scripts/modes/royale.gd:idle_step")
	var _cut: bool
	return _cut
