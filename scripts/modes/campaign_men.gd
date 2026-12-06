class_name CampaignMen
extends RefCounted


static var _cut_e6ef92_1: bool = false
static var _cut_e6ef92_2: bool = false
static var _cut_e6ef92_3: bool = false
static var _cut_e6ef92_4: bool = false
static var _cut_e6ef92_5: bool = false
static var _cut_e6ef92_6: bool = false
static var _cut_e6ef92_7: bool = false
static var _cut_e6ef92_8: bool = false
static var _cut_e6ef92_9: bool = false
static var _cut_e6ef92_10: bool = false
static var _cut_e6ef92_11: bool = false
static var _cut_e6ef92_12: bool = false
static var _cut_e6ef92_13: bool = false
static var _cut_e6ef92_14: bool = false
static var _cut_e6ef92_15: bool = false
static var _cut_e6ef92_16: bool = false
static var _cut_e6ef92_17: bool = false
static var _cut_e6ef92_18: bool = false
static var _cut_e6ef92_19: bool = false
static var _cut_e6ef92_20: bool = false
static var _cut_e6ef92_21: bool = false
static var _cut_e6ef92_22: bool = false
static var _cut_e6ef92_23: bool = false
static var _cut_e6ef92_24: bool = false
static var _cut_e6ef92_25: bool = false
static var _cut_e6ef92_26: bool = false
static var _cut_e6ef92_27: bool = false
static var _cut_e6ef92_28: bool = false
static var _cut_e6ef92_29: bool = false
static var _cut_e6ef92_30: bool = false
static var _cut_e6ef92_31: bool = false
static var _cut_e6ef92_32: bool = false
static var _cut_e6ef92_33: bool = false
static var _cut_e6ef92_34: bool = false
static var enabled: bool = not UserArgs.args.has("--nocampaignmen")
const AMMO_SAME: = 0.02
const ROCKET_LOADS: = [SoldierClass.Kind.ROCKET, SoldierClass.Kind.MANPADS]
static func wake(c, list: Array) -> void :
	if not _cut_e6ef92_1:
		_cut_e6ef92_1 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:wake")
static func records(c, u: CampaignUnit) -> Array:
	if not _cut_e6ef92_2:
		_cut_e6ef92_2 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:records")
	var _cut: Array
	return _cut
static func name_unit(c, u: CampaignUnit) -> void :
	if not _cut_e6ef92_3:
		_cut_e6ef92_3 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:name_unit")
static func put_back(c, u: CampaignUnit, sq: Squad) -> void :
	if not _cut_e6ef92_4:
		_cut_e6ef92_4 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:put_back")
static func _restore(s: Soldier, brain, man: Dictionary) -> void :
	if not _cut_e6ef92_5:
		_cut_e6ef92_5 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_restore")
static func _set_missiles(t, n: int) -> void :
	if not _cut_e6ef92_6:
		_cut_e6ef92_6 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_set_missiles")
static func _pay(r: ServiceRecord, amount: float) -> void :
	if not _cut_e6ef92_7:
		_cut_e6ef92_7 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_pay")
static func _share_ammo(u: CampaignUnit, men: Array) -> void :
	if not _cut_e6ef92_8:
		_cut_e6ef92_8 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_share_ammo")
static func _moved(f: float, m0: float, want: float) -> float:
	if not _cut_e6ef92_9:
		_cut_e6ef92_9 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_moved")
	var _cut: float
	return _cut
static func _frac(s: Soldier) -> float:
	if not _cut_e6ef92_10:
		_cut_e6ef92_10 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_frac")
	var _cut: float
	return _cut
static func _load(s: Soldier) -> float:
	if not _cut_e6ef92_11:
		_cut_e6ef92_11 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_load")
	var _cut: float
	return _cut
static func _mean_load(u: CampaignUnit, men: Array) -> float:
	if not _cut_e6ef92_12:
		_cut_e6ef92_12 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_mean_load")
	var _cut: float
	return _cut
static func _senior_leads(sq: Squad) -> void :
	if not _cut_e6ef92_13:
		_cut_e6ef92_13 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_senior_leads")
static func fold(c) -> void :
	if not _cut_e6ef92_14:
		_cut_e6ef92_14 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:fold")
static func walk_off(c, u: CampaignUnit) -> void :
	if not _cut_e6ef92_15:
		_cut_e6ef92_15 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:walk_off")
static func note(c) -> void :
	if not _cut_e6ef92_16:
		_cut_e6ef92_16 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:note")
static func settle(w: CampaignWar) -> void :
	if not _cut_e6ef92_17:
		_cut_e6ef92_17 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:settle")
static func fall(c, u: CampaignUnit, bodies: Array, dead: Dictionary) -> void :
	if not _cut_e6ef92_18:
		_cut_e6ef92_18 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:fall")
static func _taken(b: Soldier) -> bool:
	if not _cut_e6ef92_19:
		_cut_e6ef92_19 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_taken")
	var _cut: bool
	return _cut
static func _captive(b: Soldier) -> bool:
	if not _cut_e6ef92_20:
		_cut_e6ef92_20 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_captive")
	var _cut: bool
	return _cut
static func _captured(c, u: CampaignUnit, man: Dictionary, b: Soldier) -> void :
	if not _cut_e6ef92_21:
		_cut_e6ef92_21 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_captured")
static func _write(man: Dictionary, s: Soldier, full: bool) -> void :
	if not _cut_e6ef92_22:
		_cut_e6ef92_22 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_write")
static func _ammo_back(u: CampaignUnit, up: Array) -> void :
	if not _cut_e6ef92_23:
		_cut_e6ef92_23 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_ammo_back")
static func heal(man: Dictionary) -> void :
	if not _cut_e6ef92_24:
		_cut_e6ef92_24 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:heal")
static func paper_fell(w: CampaignWar, u: CampaignUnit, man: Dictionary) -> void :
	if not _cut_e6ef92_25:
		_cut_e6ef92_25 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:paper_fell")
static func paper_fell_at(w: CampaignWar, side: int, label: String, man: Dictionary) -> void :
	if not _cut_e6ef92_26:
		_cut_e6ef92_26 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:paper_fell_at")
static func paper_learn(w: CampaignWar, u: CampaignUnit) -> void :
	if not _cut_e6ef92_27:
		_cut_e6ef92_27 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:paper_learn")
static func _pay_net(d: Dictionary, amount: float, w: CampaignWar) -> void :
	if not _cut_e6ef92_28:
		_cut_e6ef92_28 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_pay_net")
static func _file_fallen(w: CampaignWar, u: CampaignUnit, man: Dictionary) -> void :
	if not _cut_e6ef92_29:
		_cut_e6ef92_29 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_file_fallen")
static func _file(w: CampaignWar, side: int, label: String, man: Dictionary) -> void :
	if not _cut_e6ef92_30:
		_cut_e6ef92_30 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_file")
static func _drop(u: CampaignUnit, man: Dictionary) -> void :
	if not _cut_e6ef92_31:
		_cut_e6ef92_31 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_drop")
static func _by_id(u: CampaignUnit) -> Dictionary:
	if not _cut_e6ef92_32:
		_cut_e6ef92_32 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_by_id")
	var _cut: Dictionary
	return _cut
static func _call_of(d: Dictionary) -> String:
	if not _cut_e6ef92_33:
		_cut_e6ef92_33 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_call_of")
	var _cut: String
	return _cut
static func _reserve(b, team: int, call: String) -> void :
	if not _cut_e6ef92_34:
		_cut_e6ef92_34 = true
		print("[demo-cut] res://scripts/modes/campaign_men.gd:_reserve")
