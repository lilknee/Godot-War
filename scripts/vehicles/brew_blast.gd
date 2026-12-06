class_name BrewBlast
extends RefCounted





















const LETHAL: = Grenade.LETHAL * 1.5
const BLAST: = Grenade.BLAST * 1.55
const DAMAGE: = Grenade.MAX_DAMAGE * 1.7

const LIFT: = 1.2

static var enabled: = not UserArgs.args.has("--nobrewblast")


static var fired: = 0



static func fire(hull: Node3D, game: Node) -> void :
	if not enabled or hull == null or game == null or not game.has_method("apply_blast"):
		return
	fired += 1
	game.apply_blast(hull.global_position + Vector3.UP * LIFT, int(hull.get("team")), null, 
		LETHAL, BLAST, DAMAGE, 0.0, null, Soldier.FLING_SHELL)
