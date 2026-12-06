class_name RtsCards
extends RefCounted



















static var spec_jar_on: bool = not UserArgs.args.has("--oldspecjar") and RtsAirTask.round2()
static var tos_alone_on: bool = not UserArgs.args.has("--oldtosgrad") and RtsAirTask.round2()
static var tent_first_on: bool = not UserArgs.args.has("--oldtentlast") and RtsAirTask.round2()
static var aa_pad_on: bool = not UserArgs.args.has("--oldaapad") and RtsAirTask.round2()


const SPEC_SHARE: = 0.15
const SPEC_GAP: = 90.0

const TENT_MEN: = 16






static func spec_hold(eco, team: int, want: Dictionary, men_hold: float, hold: float, floor: float) -> float:
	var trainer: = int(want.get("trainer", -1))
	var base: float = men_hold if trainer == Facility.Kind.BARRACKS else hold
	if not spec_jar_on or eco == null or eco.shape == null:
		return base
	if trainer != Facility.Kind.BARRACKS and trainer != Facility.Kind.MEDIC_TENT:
		return base
	var j: Dictionary = (eco.shape._jar as Dictionary).get(team, {})
	var jar_cost: = float(j.get("cost", 0.0))
	if jar_cost <= 0.0 or float(want.get("cost", INF)) > SPEC_SHARE * jar_cost:
		return base
	var last: float = float(_book(eco).get(team, - INF))
	if float(eco.cmd._now()) - last < SPEC_GAP:
		return base
	return minf(floor, base)



static func spec_bought(eco, team: int) -> void :
	if eco == null:
		return
	_book(eco)[team] = float(eco.cmd._now())


static func _book(eco) -> Dictionary:
	if not (eco as Object).has_meta(&"rts_cards_spec"):
		(eco as Object).set_meta(&"rts_cards_spec", {})
	return (eco as Object).get_meta(&"rts_cards_spec") as Dictionary






static func tent_first(eco, team: int, p: CommanderPersonality, floor: float) -> bool:
	if not tent_first_on or eco == null or p == null or not MedicTent.enabled() or p.medic_tent_at_bases <= 0:
		return false
	var cmd = eco.cmd
	var net: SupplyNet = eco.net
	if cmd == null or net == null or eco.pool_dead(team):
		return false
	if int(cmd._bases(team)) < 2 or int(cmd._men(team)) < TENT_MEN:
		return false
	if net.facility_count(team, Facility.Kind.MEDIC_TENT) > 0 or cmd._staking(team, Facility.Kind.MEDIC_TENT):
		return false
	if not eco._hub_forward(team):
		return false
	if net.balance(team) < float(Facility.cost(Facility.Kind.MEDIC_TENT)) + floor:
		return false
	return bool(cmd._place_facility(team, Facility.Kind.MEDIC_TENT, p, null))





static func pad_seen(cmd, team: int) -> bool:
	if not aa_pad_on or cmd == null:
		return false
	var pic = cmd._pic(team)
	if pic == null:
		return false
	for id in pic.sheds:
		var m: Dictionary = pic.sheds[id]
		if int(m.get("kind", -1)) != Facility.Kind.HELIPAD or int(m.get("team", team)) == team:
			continue
		var o = instance_from_id(int(id))
		if o != null and is_instance_valid(o) and float(o.hp) > 0.0:
			return true
	return false



static func pad_want(cmd, team: int) -> Dictionary:
	if not pad_seen(cmd, team):
		return {}
	var f: = Game.faction_of(team)
	if not Faction.MANPADS[clampi(f, 0, Faction.MANPADS.size() - 1)]:
		return {}
	if int(cmd._class_count(team, SoldierClass.Kind.MANPADS)) >= 1:
		return {}
	if not cmd._can_produce(team, Facility.Kind.BARRACKS, SoldierClass.Kind.MANPADS):
		return {}
	return {"trainer": Facility.Kind.BARRACKS, "unit": SoldierClass.Kind.MANPADS, 
		"cost": cmd._unit_cost(Facility.Kind.BARRACKS, SoldierClass.Kind.MANPADS, team)}
