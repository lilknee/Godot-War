class_name FrontWorth
extends RefCounted


static var _cut_9e82f0_1: bool = false
static var _cut_9e82f0_2: bool = false
const FRONT_NEW: = preload("res://scripts/logistics/front_new.gd")
static var on: bool = not UserArgs.args.has("--oldfrontworth") and FRONT_NEW.live()
const BY_ID: = {
	"tos": 6.0, "scud": 6.0, "grad": 5.0, "artillery": 4.0, "heli": 4.0, "cb_radar": 2.0, "sam": 1.5, "tanks": 1.5, 
	"ifv": 0.8, "motor": 0.8, "kozak": 0.8, "maxxpro": 0.8, "apc": 0.8, "digger": 0.4, "ammo_truck": 0.3, 
	"fuel_truck": 0.3, 
}
const BY_KIND: = {
	CampaignUnit.Kind.TANKS: 1.5, CampaignUnit.Kind.IFV: 0.8, CampaignUnit.Kind.APC: 0.8, 
	CampaignUnit.Kind.ARTILLERY: 4.0, CampaignUnit.Kind.GRAD: 5.0, CampaignUnit.Kind.AMMO: 0.3, 
	CampaignUnit.Kind.RADAR: 2.0, CampaignUnit.Kind.HELI: 4.0, CampaignUnit.Kind.AA: 1.5, 
	CampaignUnit.Kind.ENGINEERS: 0.4, 
}
const OTHER: = 0.6
const FOB: = 10.0
const FOB_KILLED: = 5.0
const OUTPOST: = 2.0
const LORRY: = 0.3
const SAY: = 1.5
static func hull(u: CampaignUnit) -> float:
	if not _cut_9e82f0_1:
		_cut_9e82f0_1 = true
		print("[demo-cut] res://scripts/logistics/front_worth.gd:hull")
	var _cut: float
	return _cut
static func word_of(def: int) -> String:
	if not _cut_9e82f0_2:
		_cut_9e82f0_2 = true
		print("[demo-cut] res://scripts/logistics/front_worth.gd:word_of")
	var _cut: String
	return _cut
