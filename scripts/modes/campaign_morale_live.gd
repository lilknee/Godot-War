class_name CampaignMoraleLive
extends RefCounted


static var _cut_188c3d_1: bool = false
static var _cut_188c3d_2: bool = false
static var _cut_188c3d_3: bool = false
static var _cut_188c3d_4: bool = false
static var _cut_188c3d_5: bool = false
static var _cut_188c3d_6: bool = false
static var _cut_188c3d_7: bool = false
static var _cut_188c3d_8: bool = false
static var _cut_188c3d_9: bool = false
static var _cut_188c3d_10: bool = false
static var _cut_188c3d_11: bool = false
static var _cut_188c3d_12: bool = false
const SEED: = 6.0
const RESOLVE_BASE: = 0.6
const RESOLVE_WILL: = 0.6
const RESOLVE_MIN: = 0.7
const RESOLVE_MAX: = 1.2
const EVERY: = 1.0
const MOVED: = 25.0
var _acc: = 0.0
var _seeded: = {}
var _sent: = {}
var seeded_n: = 0
var read_n: = 0
var marched_n: = 0
static func resolve_for(war: CampaignWar, side: int) -> float:
	if not _cut_188c3d_1:
		_cut_188c3d_1 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:resolve_for")
	var _cut: float
	return _cut
static func seed_for(m: float) -> float:
	if not _cut_188c3d_2:
		_cut_188c3d_2 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:seed_for")
	var _cut: float
	return _cut
static func morale_for(d: float) -> float:
	if not _cut_188c3d_3:
		_cut_188c3d_3 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:morale_for")
	var _cut: float
	return _cut
func wake(c, _m, _s: int) -> void :
	if not _cut_188c3d_4:
		_cut_188c3d_4 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:wake")
func tick(c, m, delta: float) -> void :
	if not _cut_188c3d_5:
		_cut_188c3d_5 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:tick")
func fold(c, _m, _s: int) -> void :
	if not _cut_188c3d_6:
		_cut_188c3d_6 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:fold")
func _will(c) -> void :
	if not _cut_188c3d_7:
		_cut_188c3d_7 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:_will")
func _seed(sur, u: CampaignUnit, men: Array) -> void :
	if not _cut_188c3d_8:
		_cut_188c3d_8 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:_seed")
const GIVE_UP_R: = 45.0
const GIVE_UP_FOES: = 2
const PINNED_SUPP: = 0.2
var _gave: = {}
var gave_n: = 0
func _give_up(c, m, u: CampaignUnit, men: Array, sur) -> void :
	if not _cut_188c3d_9:
		_cut_188c3d_9 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:_give_up")
static func _standing(b) -> bool:
	if not _cut_188c3d_10:
		_cut_188c3d_10 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:_standing")
	var _cut: bool
	return _cut
func _exit_of(c, u: CampaignUnit, sq) -> Vector3:
	if not _cut_188c3d_11:
		_cut_188c3d_11 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:_exit_of")
	var _cut: Vector3
	return _cut
func _march(c, u: CampaignUnit, sq, exit: Vector3) -> void :
	if not _cut_188c3d_12:
		_cut_188c3d_12 = true
		print("[demo-cut] res://scripts/modes/campaign_morale_live.gd:_march")
