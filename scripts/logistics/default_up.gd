class_name DefaultUp
extends RefCounted



































static var on: bool = UserArgs.args.has("--defaultup") and not UserArgs.args.has("--olddefaultgeneral")

const WEIGHTS: = {
	"flags_first": 1.0, 
	"press_on": 1.0, 
	"squad_save": 1.0, 
	"plan_rush": 0.7, 
	"plan_smoke": 1.0, 
	"flank_wide": 0.3, 
	"adapt": 0.5, 
	"medic_rebuy": 300.0, 
	"medic_most": 2, 
	"medic_care": 70.0, 
}



static func apply(p: Object) -> void :
	if not on or p == null:
		return
	for k: String in WEIGHTS:
		p.set(k, WEIGHTS[k])
