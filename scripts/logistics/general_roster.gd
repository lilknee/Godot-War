class_name GeneralRoster
extends RefCounted





























static var on: bool = not UserArgs.args.has("--nonewgenerals")


const PLAYER_ONE: = preload("res://scripts/logistics/player_one.gd")


const DIAL: = "dial"
const FIELD: = "field"




const GENES: = {

	"ai_attack_ratio": {"kind": DIAL, "lo": 1.2, "hi": 1.9, "says": "the odds he wants before an attack goes in"}, 
	"ai_raid_ratio": {"kind": DIAL, "lo": 1.05, "hi": 1.6, "says": "the odds he wants for a raid"}, 
	"ai_desperate_ratio": {"kind": DIAL, "lo": 0.9, "hi": 1.3, "says": "the odds he takes when he is losing"}, 
	"ai_abort_ratio": {"kind": DIAL, "lo": 0.6, "hi": 1.0, "says": "the odds at which he pulls an attack back"}, 
	"ai_abort_losses": {"kind": DIAL, "lo": 0.28, "hi": 0.55, "says": "the share of an attack he will lose before he pulls it back"}, 
	"ai_gather": {"kind": DIAL, "lo": 0.65, "hi": 0.95, "says": "how much of an attack must have gathered before it goes"}, 
	"ai_mass_wait": {"kind": DIAL, "lo": 80.0, "hi": 180.0, "says": "how long he waits for an attack to gather"}, 
	"ai_size_margin": {"kind": DIAL, "lo": 0.05, "hi": 0.45, "says": "how much bigger than the least he makes an attack"}, 
	"ai_min_group": {"kind": DIAL, "lo": 6.0, "hi": 12.0, "whole": true, "says": "his smallest attack, in men"}, 
	"ai_close_men": {"kind": DIAL, "lo": 16.0, "hi": 34.0, "whole": true, "says": "the least army he finishes with"}, 
	"ai_fort_weight": {"kind": DIAL, "lo": 0.2, "hi": 0.55, "says": "how much their trenches and guns worry him"}, 
	"ai_fog_weight": {"kind": DIAL, "lo": 0.25, "hi": 0.8, "says": "how much he pads his estimate when his news is old"}, 
	"ai_unscouted": {"kind": DIAL, "lo": 0.25, "hi": 0.8, "says": "his caution about a place none of his men has seen"}, 
	"ai_stuck_wait": {"kind": DIAL, "says": "how long a forming attack waits for a section that comes no closer"}, 

	"ai_commit": {"kind": DIAL, "lo": 50.0, "hi": 150.0, "says": "how long he stays with his main objective"}, 
	"ai_momentum": {"kind": DIAL, "says": "how much he favours what he is already doing"}, 
	"ai_switch": {"kind": DIAL, "lo": 1.1, "hi": 1.5, "says": "how much better a new objective must be before he switches"}, 
	"ai_cooldown": {"kind": DIAL, "lo": 40.0, "hi": 150.0, "says": "how long he leaves a place alone after failing there"}, 
	"ai_max_ops": {"kind": DIAL, "lo": 2.0, "hi": 4.0, "whole": true, "says": "his attacks and side jobs running at once"}, 
	"ai_support_cap": {"kind": DIAL, "lo": 0.1, "hi": 0.35, "says": "the share of his army on side jobs"}, 
	"ai_reserve": {"kind": DIAL, "lo": 0.05, "hi": 0.3, "says": "the share of his men he keeps home"}, 
	"ai_recon_below": {"kind": DIAL, "lo": 0.3, "hi": 0.7, "says": "how well he must know a place before he attacks without a look first"}, 

	"ai_w_points": {"kind": DIAL, "lo": 0.8, "hi": 1.7, "says": "how much he wants the capture points"}, 
	"ai_w_bases": {"kind": DIAL, "lo": 0.7, "hi": 1.5, "says": "how much he wants their bases and buildings"}, 
	"ai_w_logistics": {"kind": DIAL, "lo": 0.6, "hi": 1.7, "says": "how much he goes after their lorries and roads"}, 
	"ai_w_counter": {"kind": DIAL, "lo": 0.8, "hi": 1.7, "says": "how much he hits back after their attack fails"}, 

	"ai_save_horizon": {"kind": DIAL, "lo": 25.0, "hi": 80.0, "says": "how far ahead he saves for a big purchase"}, 
	"ai_bank_floor": {"kind": DIAL, "lo": 10.0, "hi": 70.0, "says": "what he keeps in the bank"}, 
	"ai_expand_gap": {"kind": DIAL, "lo": 30.0, "hi": 80.0, "says": "his wait between one forward base and the next"}, 
	"ai_works_share": {"kind": DIAL, "lo": 0.05, "hi": 0.22, "says": "the share of his income for trenches, wire, mines and guns"}, 
	"ai_bunkers": {"kind": DIAL, "says": "how many bunkers he roofs his trenches with"}, 
	"ai_forward_sheds": {"kind": DIAL, "lo": 0.5, "says": "how far forward he puts his barracks, tent and factory"}, 
	"ai_factory_by": {"kind": DIAL, "lo": 210.0, "hi": 400.0, "says": "when he wants his factory"}, 
	"ai_research_by": {"kind": DIAL, "lo": 360.0, "hi": 620.0, "says": "when he wants his research block"}, 
	"ai_helipad_by": {"kind": DIAL, "lo": 660.0, "hi": 1200.0, "says": "when he wants his helipad"}, 
	"ai_tech_share": {"kind": DIAL, "lo": 0.3, "hi": 0.7, "says": "the share of his income he puts by for a building that is due"}, 
	"ai_core_men": {"kind": DIAL, "lo": 7.0, "hi": 16.0, "whole": true, "says": "the men he has before he saves for a building"}, 
	"ai_road_guard": {"kind": DIAL, "whole": true, "says": "the sections he posts on his lorry road"}, 

	"ai_pool_spend": {"kind": DIAL, "says": "how full his pool of men gets before he buys men to use it"}, 
	"ai_counter": {"kind": DIAL, "lo": 0.5, "hi": 1.5, "says": "how much what he has seen of their army changes what he builds"}, 
	"ai_armour_share": {"kind": DIAL, "lo": 0.22, "hi": 0.5, "says": "the share of his strength he wants in vehicles"}, 
	"ai_men_free": {"kind": DIAL, "lo": 16.0, "hi": 32.0, "whole": true, "says": "the men he fields before his first fighting vehicle"}, 
	"ai_men_per_hull": {"kind": DIAL, "lo": 3.5, "hi": 7.0, "says": "the men he buys for each fighting vehicle he has"}, 
	"ai_hull_share": {"kind": DIAL, "lo": 0.4, "hi": 0.8, "says": "the share of his income he keeps for his next vehicle"}, 
	"ai_min_men": {"kind": DIAL, "whole": true, "says": "the men below which he replaces losses before anything else"}, 
	"ai_pit_hold": {"kind": DIAL, "says": "the share of his tanks he keeps dug in while he attacks elsewhere"}, 
	"ai_scout_pairs": {"kind": DIAL, "whole": true, "says": "the two-man pairs he keeps out looking"}, 
	"ai_rescout": {"kind": DIAL, "lo": 70.0, "hi": 200.0, "says": "how often he sends another look"}, 

	"ai_director": {"kind": DIAL, "lo": 0.4, "says": "how much he rests after a big fight and pushes after a quiet spell"}, 
	"ai_quiet_push": {"kind": DIAL, "lo": 140.0, "hi": 360.0, "says": "how long nothing happens before he takes worse odds to make something happen"}, 
	"ai_rest": {"kind": DIAL, "lo": 35.0, "hi": 120.0, "says": "how long he rebuilds before his next big attack"}, 
	"ai_counterattack": {"kind": DIAL, "says": "how hard he hits back when their attack on him fails"}, 
	"ai_counter_window": {"kind": DIAL, "says": "how long that chance stays open to him"}, 
	"ai_exploit": {"kind": DIAL, "says": "how hard he goes for the next objective after winning a fight"}, 
	"ai_feint": {"kind": DIAL, "says": "how often he sends a decoy first"}, 
	"ai_route_spread": {"kind": DIAL, "says": "how much he varies where his attacks come from"}, 

	"w_forward": {"kind": FIELD, "lo": 0.6, "hi": 1.3, "says": "how far forward he wants a new base"}, 
	"w_threat": {"kind": FIELD, "lo": 0.7, "hi": 1.5, "says": "how much the enemy near a site puts him off building there"}, 
	"dig_budget": {"kind": FIELD, "lo": 0.2, "hi": 0.55, "says": "the share of his bank he will have committed to spades"}, 
	"belt_arc": {"kind": FIELD, "says": "how much of the ring round a base he digs"}, 
	"raid_appetite": {"kind": FIELD, "lo": 0.8, "hi": 1.6, "says": "how much he likes a raid"}, 
	"storm_appetite": {"kind": FIELD, "lo": 0.55, "hi": 1.2, "says": "how much he wants to take their trench line"}, 
	"interdict": {"kind": FIELD, "lo": 0.6, "hi": 2.0, "says": "how much he sits on the road between their bases"}, 
	"commit": {"kind": FIELD, "lo": 0.5, "hi": 0.8, "says": "the share of his sections he puts on the job board"}, 
	"guard_per_base": {"kind": FIELD, "lo": 0.1, "hi": 0.4, "says": "the sections he keeps home for each base"}, 
	"withdraw_at": {"kind": FIELD, "lo": 0.35, "hi": 0.65, "says": "how much of a section is left when it breaks contact"}, 
	"reserve_at": {"kind": FIELD, "whole": true, "says": "the sections he has before he keeps one back in a carrier"}, 
	"attack_ammo": {"kind": FIELD, "says": "how full a section's pouches must be before he sends it to attack"}, 
	"plan_raid": {"kind": FIELD, "lo": 0.9, "hi": 1.8, "says": "how much he likes a raid as a plan"}, 
	"plan_assault": {"kind": FIELD, "lo": 0.55, "hi": 1.2, "says": "how much he likes an infantry assault"}, 
	"plan_armour": {"kind": FIELD, "lo": 0.6, "hi": 1.4, "says": "how much he likes an armoured thrust"}, 
	"plan_air": {"kind": FIELD, "says": "how much he likes an air assault"}, 
	"plan_combined": {"kind": FIELD, "lo": 0.75, "hi": 1.5, "says": "how much he likes a combined attack"}, 
	"op_recon": {"kind": FIELD, "says": "how much he likes a reconnaissance in force"}, 
	"op_air_assault": {"kind": FIELD, "says": "how much he likes landing men by helicopter"}, 
	"op_road_raid": {"kind": FIELD, "lo": 0.8, "hi": 2.0, "says": "how much he likes a raid on their lorry road"}, 
	"op_counter": {"kind": FIELD, "lo": 0.6, "hi": 1.5, "says": "how much he likes a counter-attack"}, 
	"op_ambush": {"kind": FIELD, "says": "how much he likes laying an ambush on their way"}, 
	"nests": {"kind": FIELD, "whole": true, "says": "the gun positions he sites at a base"}, 
	"towers": {"kind": FIELD, "whole": true, "says": "the watchtowers he sites at a base"}, 
	"pits": {"kind": FIELD, "whole": true, "says": "the tank pits he digs at a base"}, 
	"bunkers": {"kind": FIELD, "whole": true, "says": "the bunkers he roofs at a base"}, 
	"mines_defile": {"kind": FIELD, "whole": true, "says": "the mines he lays on the ways in"}, 
	"ambush_lines": {"kind": FIELD, "whole": true, "says": "the outposts he digs across the approach"}, 
	"wants_mortars": {"kind": FIELD, "whole": true, "says": "the mortar teams he wants"}, 
	"wants_grads": {"kind": FIELD, "whole": true, "says": "the rocket batteries he wants"}, 
	"wants_drones": {"kind": FIELD, "whole": true, "says": "the drone operators he wants"}, 
	"temperature": {"kind": FIELD, "says": "how often he does the unexpected thing"}, 
	"infantry_mix": {"kind": FIELD, "says": "what he trains at his barracks"}, 
	"armour_mix": {"kind": FIELD, "says": "what he orders from his factory"}, 

	"flags_first": {"kind": FIELD, "hi": 1.0, "says": "flags first: every flag from the first minute, a section and never two men, their flag before their base"}, 
	"post_appetite": {"kind": FIELD, "lo": 0.0, "says": "how much he wants observation posts"}, 
	"medic_rebuy": {"kind": FIELD, "says": "how long he waits after losing an ambulance or a utility vehicle before he buys another"}, 
	"medic_most": {"kind": FIELD, "whole": true, "says": "the most ambulances, and the most utility vehicles, he buys in a match"}, 
	"medic_care": {"kind": FIELD, "says": "how near one of theirs may be known to a wounded man before his ambulance leaves him there"}, 
	"stake_patience": {"kind": FIELD, "says": "how long he gives a party walking out to stake a base before he picks other ground"}, 
	"w_haul": {"kind": FIELD, "says": "how much a far base's bigger lorry loads pull him to build there"}, 
	"plan_rush": {"kind": FIELD, "hi": 1.0, "says": "how much he likes the trench rush: sections in carriers to the lip of their trench"}, 
	"flank_wide": {"kind": FIELD, "hi": 1.0, "says": "whether his attacks form up and go in off the side of their line"}, 
	"adapt": {"kind": FIELD, "hi": 1.0, "says": "how hard he changes his own strategy to what the other side is doing"}, 
	"squad_save": {"kind": FIELD, "hi": 1.0, "says": "whether he saves for the rifle squad he wants, or takes the cheapest team the bank covers"}, 
	"press_on": {"kind": FIELD, "hi": 1.0, "says": "whether a section of his held in a contact short of its objective clears what holds it and goes on"}, 
}



const ROSTER: = {
	"default": {"name": "THE DEFAULT", "says": "the general as he is in the game today", "dials": {}, "fields": {}}, 




	"experimental": {"name": "THE EXPERIMENTAL", "says": "the default general, trained in the time chamber against him: fields more men, sends sections to every flag, keeps few at home, holds every flag with a whole section, and never throws a lead away", 











		"kit": ["careful_odds", "deep_refused", "finish_bleed", "no_utility", "keep_section", "lead_real", 
			"his_opening", 







			"fires_one_base", "fires_first", "barrage_first", "frozen_flag", "pinned_storm", 
			"digger_out", 
			"armour_push"], 
		"dials": {"ai_attack_ratio": 1.8, "ai_raid_ratio": 1.4, "ai_abort_ratio": 0.95, "ai_abort_losses": 0.3, 
			"ai_reserve": 0.15, "ai_w_counter": 1.7, "ai_counterattack": 1.0, "ai_counter_window": 100.0, 
			"ai_works_share": 0.12, "ai_bunkers": 2.0, "ai_fort_weight": 0.5, "ai_pit_hold": 0.5, "ai_size_margin": 0.4, 
			"ai_men_free": 80, "ai_men_per_hull": 8.0, "ai_hull_share": 0.45, "ai_close_men": 28, "ai_w_points": 1.7, 
			"ai_pool_spend": 0.5, "ai_w_bases": 1.5}, 
		"fields": {"flags_first": 1.0, "squad_save": 1.0, "press_on": 1.0, "post_appetite": 1.0, "flank_wide": 0.6, 
			"adapt": 0.0, "medic_rebuy": 300.0, "medic_most": 2, "medic_care": 70.0, "stake_patience": 0.6, "w_haul": 0.4, 
			"dig_budget": 0.3, "belt_arc": 0.65, "nests": 3, "towers": 2, "pits": 2, "bunkers": 2, "mines_defile": 8, 
			"wants_mortars": 3, "guard_per_base": 0.25, "op_counter": 1.5, "w_threat": 1.5, "w_forward": 0.3, 
			"raid_appetite": 1.4, "plan_raid": 1.5, "wants_grads": 2}}, 


	"experimental_b": {"name": "THE EXPERIMENTAL B", "says": "the experimental general's second line of trials", 
		"dials": {"ai_attack_ratio": 1.8, "ai_raid_ratio": 1.4, "ai_abort_ratio": 0.95, "ai_abort_losses": 0.3, 
			"ai_reserve": 0.25, "ai_w_counter": 1.7, "ai_counterattack": 1.0, "ai_counter_window": 100.0, 
			"ai_works_share": 0.22, "ai_bunkers": 2.0, "ai_fort_weight": 0.5, "ai_pit_hold": 0.5, "ai_size_margin": 0.4, 
			"ai_men_free": 80, "ai_men_per_hull": 8.0, "ai_hull_share": 0.45, "ai_close_men": 28, "ai_w_points": 1.7, 
			"ai_pool_spend": 0.5, "ai_w_bases": 1.5}, 
		"fields": {"flags_first": 1.0, "squad_save": 1.0, "press_on": 1.0, "post_appetite": 1.0, "flank_wide": 0.6, 
			"adapt": 0.5, "medic_rebuy": 300.0, "medic_most": 2, "medic_care": 70.0, "stake_patience": 0.6, "w_haul": 0.4, 
			"dig_budget": 0.5, "belt_arc": 0.65, "nests": 3, "towers": 2, "pits": 2, "bunkers": 2, "mines_defile": 8, 
			"wants_mortars": 3, "guard_per_base": 0.35, "op_counter": 1.5, "w_threat": 1.5, "w_forward": 0.3, 
			"raid_appetite": 1.4, "plan_raid": 1.5}}, 


























	"experimental_v2": {"name": "THE SPEARHEAD", 
			"says": "the experimental general with rockets on the line before the push, combined attacks and wide flanks", 
		"kit": ["careful_odds", "deep_refused", "finish_bleed", "no_utility", "keep_section", "lead_real", 
			"fires_one_base", "barrage_first", "behind_push", "cheap_first", "fires_first", "storm_through", "strike_smaller", 
			"his_opening", 
			"frozen_flag", "pinned_storm", 
			"armour_push"], 
		"dials": {"ai_attack_ratio": 1.8, "ai_raid_ratio": 1.4, "ai_abort_ratio": 0.95, "ai_abort_losses": 0.3, 
			"ai_reserve": 0.15, "ai_w_counter": 1.7, "ai_counterattack": 1.0, "ai_counter_window": 100.0, 
			"ai_works_share": 0.12, "ai_bunkers": 2.0, "ai_fort_weight": 0.5, "ai_pit_hold": 0.5, "ai_size_margin": 0.4, 
			"ai_men_free": 80, "ai_men_per_hull": 8.0, "ai_hull_share": 0.45, "ai_close_men": 28, "ai_w_points": 1.7, 
			"ai_pool_spend": 0.5, "ai_w_bases": 1.5}, 
		"fields": {"flags_first": 1.0, "squad_save": 1.0, "press_on": 1.0, "post_appetite": 1.0, "flank_wide": 1.0, 
			"adapt": 0.0, "medic_rebuy": 300.0, "medic_most": 2, "medic_care": 70.0, "stake_patience": 0.6, "w_haul": 0.4, 
			"dig_budget": 0.3, "belt_arc": 0.65, "nests": 3, "towers": 2, "pits": 2, "bunkers": 2, "mines_defile": 8, 
			"wants_mortars": 3, "guard_per_base": 0.25, "op_counter": 1.5, "w_threat": 1.5, "w_forward": 0.3, 
			"raid_appetite": 1.4, "plan_raid": 1.5, "wants_grads": 2, "plan_combined": 1.5, "helipad_at_bases": 2}}, 




	"experimental_v2s": {"name": "THE EXPERIMENTAL V2S", "says": "V2 with the trench rush, combined attacks and rockets", 
		"kit": ["careful_odds", "deep_refused", "finish_bleed", "no_utility", "keep_section"], 
		"dials": {"ai_attack_ratio": 1.8, "ai_raid_ratio": 1.4, "ai_abort_ratio": 0.95, "ai_abort_losses": 0.3, 
			"ai_reserve": 0.15, "ai_w_counter": 1.7, "ai_counterattack": 1.0, "ai_counter_window": 100.0, 
			"ai_works_share": 0.12, "ai_bunkers": 2.0, "ai_fort_weight": 0.5, "ai_pit_hold": 0.5, "ai_size_margin": 0.4, 
			"ai_men_free": 80, "ai_men_per_hull": 5.0, "ai_hull_share": 0.65, "ai_armour_share": 0.42, "ai_factory_by": 200.0, "ai_close_men": 28, "ai_w_points": 1.7, 
			"ai_pool_spend": 0.5, "ai_w_bases": 1.5}, 
		"fields": {"flags_first": 1.0, "squad_save": 1.0, "press_on": 1.0, "post_appetite": 1.0, "flank_wide": 1.0, 
			"adapt": 0.0, "medic_rebuy": 300.0, "medic_most": 2, "medic_care": 70.0, "stake_patience": 0.6, "w_haul": 0.4, 
			"dig_budget": 0.3, "belt_arc": 0.65, "nests": 3, "towers": 2, "pits": 2, "bunkers": 2, "mines_defile": 8, 
			"wants_mortars": 3, "guard_per_base": 0.25, "op_counter": 1.5, "w_threat": 1.5, "w_forward": 0.3, 
			"raid_appetite": 1.4, "plan_raid": 1.5, "wants_grads": 2, "plan_rush": 1.0, "plan_assault": 1.2, 
			"plan_combined": 1.5, "storm_appetite": 1.2}}, 





	"experimental_player1": {"name": "PLAYER 1", "head": "experimental", 
		"says": "the experimental general playing a person's own opening and numbers, read off his match reports", 
		"kit": ["p1_digger", "p1_site", "p1_barracks"], "dials": {}, "fields": {}}, 






	"aggressor": {"name": "THE AGGRESSOR", 
		"says": "puts his sections in carriers and rushes your trench line, attacks sooner and at worse odds, keeps almost nobody home and digs little", 
		"dials": {"ai_attack_ratio": 1.25, "ai_raid_ratio": 1.1, "ai_desperate_ratio": 0.95, "ai_abort_ratio": 0.65, 
			"ai_abort_losses": 0.5, "ai_gather": 0.7, "ai_mass_wait": 90.0, "ai_close_men": 18, "ai_reserve": 0.06, 
			"ai_cooldown": 50.0, "ai_rest": 35.0, "ai_quiet_push": 150.0, "ai_director": 0.5, "ai_w_bases": 1.2, 
			"ai_w_points": 1.5, "ai_fog_weight": 0.35, "ai_unscouted": 0.35, "ai_works_share": 0.05, "ai_exploit": 1.0, 
			"ai_men_free": 30, "ai_men_per_hull": 6.0, "ai_hull_share": 0.55, "ai_armour_share": 0.4, "ai_min_group": 10, 
			"ai_max_ops": 2}, 
		"fields": {"flags_first": 1.0, "squad_save": 1.0, "press_on": 1.0, "post_appetite": 0.0, "plan_rush": 1.0, "flank_wide": 0.4, "adapt": 0.5, 
			"medic_rebuy": 300.0, "medic_most": 2, "medic_care": 70.0, "stake_patience": 0.6, "dig_budget": 0.15, 
			"commit": 0.8, "guard_per_base": 0.1, "storm_appetite": 1.3, "w_forward": 0.8, "w_threat": 1.0, 
			"plan_assault": 1.1, "plan_combined": 1.3}}, 
	"turtle": {"name": "THE TURTLE", 
		"says": "takes the flags near him and digs them in deep, bleeds your attacks on his works and his mortars, then hits back from the flank when you fail", 
		"dials": {"ai_attack_ratio": 1.8, "ai_raid_ratio": 1.4, "ai_abort_ratio": 0.95, "ai_abort_losses": 0.3, 
			"ai_reserve": 0.25, "ai_w_counter": 1.7, "ai_counterattack": 1.0, "ai_counter_window": 100.0, 
			"ai_works_share": 0.22, "ai_bunkers": 2.0, "ai_fort_weight": 0.5, "ai_pit_hold": 0.5, "ai_size_margin": 0.4, 
			"ai_men_free": 40, "ai_men_per_hull": 7.0, "ai_hull_share": 0.45, "ai_close_men": 28}, 
		"fields": {"flags_first": 1.0, "squad_save": 1.0, "press_on": 1.0, "post_appetite": 1.0, "flank_wide": 0.6, "adapt": 0.5, "medic_rebuy": 300.0, 
			"medic_most": 2, "medic_care": 70.0, "stake_patience": 0.6, "w_haul": 0.4, "dig_budget": 0.5, "belt_arc": 0.65, 
			"nests": 3, "towers": 2, "pits": 2, "bunkers": 2, "mines_defile": 8, "wants_mortars": 3, "guard_per_base": 0.35, 
			"op_counter": 1.5, "w_threat": 1.5, "w_forward": 0.3}}, 
	"raider": {"name": "THE RAIDER", 
		"says": "never comes the way your trenches face: goes round your flank, sits on your roads and kills your lorries, and takes the flags you left thin", 
		"dials": {"ai_w_logistics": 1.8, "ai_raid_ratio": 1.1, "ai_max_ops": 4, "ai_support_cap": 0.3, 
			"ai_scout_pairs": 2, "ai_rescout": 80.0, "ai_min_group": 6, "ai_w_bases": 0.85, "ai_route_spread": 0.7, 
			"ai_feint": 0.35, "ai_men_free": 36, "ai_men_per_hull": 7.0, "ai_hull_share": 0.45}, 
		"fields": {"flags_first": 1.0, "squad_save": 1.0, "press_on": 1.0, "post_appetite": 0.0, "flank_wide": 1.0, "plan_rush": 0.5, "adapt": 0.7, 
			"medic_rebuy": 300.0, "medic_most": 2, "medic_care": 70.0, "stake_patience": 0.6, "raid_appetite": 1.6, 
			"interdict": 2.0, "plan_raid": 1.8, "op_road_raid": 2.0, "op_ambush": 1.8, "storm_appetite": 0.7, 
			"plan_assault": 0.7, "temperature": 0.8}}, 
	"armour": {"name": "THE TANK MAN", 
		"says": "wants his factory early and his strength in vehicles, attacks with armour, and puts his infantry into your trench from their carriers", 
		"dials": {"ai_armour_share": 0.5, "ai_men_per_hull": 4.5, "ai_hull_share": 0.75, "ai_men_free": 22, 
			"ai_factory_by": 220.0, "ai_research_by": 380.0, "ai_tech_share": 0.6, "ai_min_group": 10}, 
		"fields": {"flags_first": 1.0, "squad_save": 1.0, "press_on": 1.0, "post_appetite": 0.3, "plan_rush": 0.8, "flank_wide": 0.4, "adapt": 0.5, 
			"medic_rebuy": 300.0, "medic_most": 2, "medic_care": 70.0, "stake_patience": 0.6, "plan_armour": 1.4, 
			"plan_combined": 1.4, "plan_assault": 0.7}}, 
	"quartermaster": {"name": "THE QUARTERMASTER", 
		"says": "builds more bases, further back and further out where the lorries carry more, guards his roads, and attacks late with a bigger army", 
		"dials": {"ai_expand_gap": 25.0, "ai_tech_share": 0.55, "ai_factory_by": 260.0, "ai_save_horizon": 70.0, 
			"ai_bank_floor": 40.0, "ai_attack_ratio": 1.6, "ai_size_margin": 0.4, "ai_close_men": 30, "ai_gather": 0.85, 
			"ai_road_guard": 2, "ai_men_free": 40, "ai_men_per_hull": 7.0}, 
		"fields": {"flags_first": 1.0, "squad_save": 1.0, "press_on": 1.0, "post_appetite": 0.5, "flank_wide": 0.3, "adapt": 0.6, "medic_rebuy": 300.0, 
			"medic_most": 2, "medic_care": 70.0, "stake_patience": 0.4, "w_haul": 1.0, "w_forward": 0.2, "w_threat": 1.8, 
			"guard_per_base": 0.3, "plan_combined": 1.3}}, 





	"wildcard": {"name": "THE WILD CARD", 
		"says": "takes every flag in the first minutes and holds them, saves for riflemen and spends nothing on posts, masses one big attack at your flags before your base, flanks, rushes a trench in his carriers, presses on past what holds his men, and changes his plan to what you do", 
		"dials": {"ai_men_free": 80, "ai_men_per_hull": 8.0, "ai_hull_share": 0.4, "ai_pool_spend": 0.5, "ai_core_men": 16, 
			"ai_armour_share": 0.3, "ai_w_points": 1.7, "ai_max_ops": 2, "ai_support_cap": 0.12, "ai_reserve": 0.08, 
			"ai_works_share": 0.06, "ai_min_group": 12, "ai_gather": 0.75, "ai_mass_wait": 150.0, "ai_size_margin": 0.35, 
			"ai_attack_ratio": 1.4, "ai_raid_ratio": 1.2, "ai_close_men": 20, "ai_commit": 120.0, "ai_switch": 1.35, 
			"ai_rest": 40.0, "ai_director": 0.6, "ai_quiet_push": 150.0, "ai_cooldown": 70.0, "ai_recon_below": 0.35, 


			"ai_unscouted": 0.6, "ai_fog_weight": 0.5, "ai_abort_losses": 0.45, "ai_abort_ratio": 0.75, 
			"ai_expand_gap": 30.0, "ai_tech_share": 0.4, "ai_factory_by": 330.0, "ai_helipad_by": 1200.0, 
			"ai_bank_floor": 20.0}, 
		"fields": {"flags_first": 1.0, "squad_save": 1.0, "press_on": 1.0, "post_appetite": 0.0, "medic_rebuy": 300.0, "medic_most": 2, "medic_care": 70.0, 



			"w_forward": 0.9, "w_threat": 1.2, "dig_budget": 0.3, 
			"guard_per_base": 0.15, "plan_rush": 0.6, "flank_wide": 0.6, "adapt": 1.0, "temperature": 0.8}}, 
}




const ORDER: = ["default", "wildcard", "aggressor", "turtle", "raider", "armour", "quartermaster"]




const PICK_EXTRA: = ["experimental", "experimental_v2", "experimental_player1"]


static func pick_ids() -> Array:
	var out: Array = ORDER.duplicate()
	var at: = 0
	for id: String in PICK_EXTRA:
		if ROSTER.has(id) and not out.has(id):
			out.insert(mini(at, out.size()), id)
			at += 1
	return out






const VERSION: = 2





const TRIAL: = ["flags_first", "squad_save", "press_on", "post_appetite", "plan_rush", "flank_wide", "adapt", "ai_men_free", 
	"ai_w_points", "ai_min_group", "ai_close_men", "ai_attack_ratio", "ai_expand_gap"]


static var _seated: = {}

static var _sheet: = {}


static var _lent: = -1
static var _was: = {}
static var _stack: PackedInt32Array = []

static var _deal_cfg: = 0
static var _deal: = {}

static var lends: = {}







static func may(key: String) -> bool:
	return GENES.has(key)


static func is_dial(key: String) -> bool:
	return GENES.has(key) and String(GENES[key].kind) == DIAL



static func default_of(key: String) -> Variant:
	if not GENES.has(key):
		return null
	if is_dial(key):

		if _was.has(key):
			return _was[key]
		return RtsSettings.i().get(key)
	return _default_general().get(key)


static var _def: CommanderPersonality = null


static func _default_general() -> CommanderPersonality:
	if _def == null:
		_def = CommanderPersonality.make(CommanderPersonality.Kind.CREATIVE)
	return _def




static func fit(key: String, v: Variant) -> Variant:
	if not GENES.has(key) or v is Array or v is bool:
		return v
	var x: = float(v)
	if is_dial(key):
		for e: Dictionary in RtsSettings.SPEC:
			if String(e.id) == key:
				x = clampf(x, float(e.get("lo", x)), float(e.get("hi", x)))
				break
	else:
		x = maxf(x, 0.0)
	var own: Variant = default_of(key)
	if bool(GENES[key].get("whole", false)) or own is int:
		return int(round(x))
	return x




static func make(id: String, name: String, says: String, dials: Dictionary, fields: Dictionary) -> Dictionary:
	var out: = {"id": id, "name": name, "says": says, "dials": {}, "fields": {}, "refused": []}
	for k: String in dials:
		if is_dial(k):
			out.dials[k] = fit(k, dials[k])
		else:
			(out.refused as Array).append(k)
	for k: String in fields:
		if may(k) and not is_dial(k):
			var v: Variant = fields[k]
			out.fields[k] = (v as Array).duplicate() if v is Array else fit(k, v)
		else:
			(out.refused as Array).append(k)
	if not (out.refused as Array).is_empty():
		push_warning("[generals] %s: not a general's to own, left out: %s" % [name, ", ".join(PackedStringArray(out.refused))])
	return out



static func general(id: String) -> Dictionary:
	var key: = id.to_lower().strip_edges()
	if not ROSTER.has(key):
		key = "default"
	var r: Dictionary = ROSTER[key]


	if r.has("head") and ROSTER.has(String(r.head)):
		return PLAYER_ONE.general(key, r, ROSTER[String(r.head)])
	return make(key, String(r.name), String(r.says), r.dials, r.fields)


static func ids() -> Array:
	return ORDER.duplicate()



static func differs(g: Dictionary) -> Array:
	var out: Array = []
	for part: String in ["dials", "fields"]:
		var d: Dictionary = g.get(part, {})
		for k: String in d:
			var own: Variant = default_of(k)
			if own is Array or d[k] is Array:
				if str(own) != str(d[k]):
					out.append({"key": k, "says": String(GENES[k].says), "his": d[k], "own": own})
			elif not is_equal_approx(float(d[k]), float(own)):
				out.append({"key": k, "says": String(GENES[k].says), "his": d[k], "own": own})
	return out








static func deal(cfg: Object, by_team: Dictionary) -> void :
	_deal_cfg = cfg.get_instance_id() if cfg != null else 0
	_deal = by_team.duplicate(true)



static func _from_args() -> Dictionary:
	for a: String in UserArgs.args:
		if a.begins_with("--generals="):
			var out: = {}
			var names: = a.substr(11).split(",", false)
			for i in names.size():
				out[i] = general(names[i])
			return out
	return {}




static func seat(cmd: Object) -> void :
	_put_back()
	_seated.clear()
	_sheet.clear()
	_stack.clear()
	lends.clear()
	_def = null
	if not on or cmd == null or cmd.get("game") == null:
		return
	var cfg: Object = cmd.game.get("cfg")
	var want: = {}
	if cfg != null and _deal_cfg != 0 and cfg.get_instance_id() == _deal_cfg:
		want = _deal
	elif cfg != null and bool(cfg.get("spectator")):
		want = _from_args()
	var gens: Dictionary = cmd.generals
	for team: int in want:
		var g: Dictionary = exp_tuned(want[team])
		if not gens.has(team) or g.is_empty():
			continue
		_seated[team] = g
		if (g.dials as Dictionary).is_empty() and (g.fields as Dictionary).is_empty():
			continue
		var p: CommanderPersonality = (gens[team] as CommanderPersonality).copy()
		for k: String in g.fields:
			if may(k) and not is_dial(k):
				p.set(k, _as(p.get(k), g.fields[k]))
		p.title = String(g.name)
		gens[team] = p
		var sheet: = {}
		var s: = RtsSettings.i()
		for k: String in g.dials:
			if is_dial(k):
				sheet[k] = _as(s.get(k), g.dials[k])
		if not sheet.is_empty():
			_sheet[team] = sheet
	if not _seated.is_empty():
		var words: = PackedStringArray()
		for team: int in _seated:
			words.append("side %d %s" % [team, String(_seated[team].name)])
		print("[generals] seated: %s" % ", ".join(words))






static var _exp_nums: String = _exp_arg("--expnums=")
static var _exp_set: String = _exp_arg("--expset=")


static func _exp_arg(prefix: String) -> String:
	for a: String in UserArgs.args:
		if a.begins_with(prefix):
			return a.substr(prefix.length())
	return ""


static func exp_tuned(g: Dictionary) -> Dictionary:
	if not String(g.get("id", "")).begins_with("experimental") or (_exp_nums == "" and _exp_set == ""):
		return g
	var dials: Dictionary = (g.get("dials", {}) as Dictionary).duplicate()
	var fields: Dictionary = (g.get("fields", {}) as Dictionary).duplicate()
	if _exp_nums != "" and ROSTER.has(_exp_nums):
		dials = ((ROSTER[_exp_nums] as Dictionary).get("dials", {}) as Dictionary).duplicate()
		fields = ((ROSTER[_exp_nums] as Dictionary).get("fields", {}) as Dictionary).duplicate()
	for w: String in _exp_set.split(",", false):
		var kv: = w.split(":")
		if kv.size() != 2 or not may(kv[0]):
			continue
		if is_dial(kv[0]):
			dials[kv[0]] = float(kv[1])
		else:
			fields[kv[0]] = float(kv[1])
	return make(String(g.id), String(g.get("name", "")), String(g.get("says", "")), dials, fields)



static func _as(own: Variant, v: Variant) -> Variant:
	if own is Array:
		return (v as Array).duplicate() if v is Array else (own as Array).duplicate()
	if own is bool:
		return bool(v)
	if own is int:
		return int(round(float(v)))
	return float(v)



static func seated(team: int) -> Dictionary:
	return _seated.get(team, {})



static func name_of(team: int) -> String:
	var g: Dictionary = _seated.get(team, {})
	return String(g.get("name", ROSTER["default"].name))








static func enter(team: int) -> void :
	if _sheet.is_empty():
		return
	_stack.append(_lent)
	_to(team)



static func leave() -> void :
	if _stack.is_empty():
		return
	var prev: int = _stack[_stack.size() - 1]
	_stack.remove_at(_stack.size() - 1)
	_to(prev)


static func _to(team: int) -> void :
	if team == _lent:
		return
	_put_back()
	var mine: Variant = _sheet.get(team)
	if mine == null:
		return
	var s: = RtsSettings.i()
	for id: String in mine:
		_was[id] = s.get(id)
		s.set(id, mine[id])
	_lent = team
	lends[team] = int(lends.get(team, 0)) + 1


static func _put_back() -> void :
	if _was.is_empty():
		_lent = -1
		return
	var s: = RtsSettings.i()
	for id: String in _was:
		s.set(id, _was[id])
	_was.clear()
	_lent = -1



static func lent_to() -> int:
	return _lent
