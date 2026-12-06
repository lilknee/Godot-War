extends RefCounted





























const SUPPRESSED: = 0.052


const UNSETTLED: = 1.4

const CROUCHED: = 0.78

const BIPOD_PRONE: = 0.8

const MOUNTED: = 0.68








const PLANTED_GAIN: = 0.46
static var planted_on: = not (UserArgs.args.has("--oldplantedgun") or UserArgs.args.has("--oldinfantryfight"))









static var reach_aim_on: = not UserArgs.args.has("--oldreachaim")










static func spread(cls: SoldierClass, suppression: float, speed: float, settled: float, 
		crouch: float, lying: bool, mounted: bool, stagger: float, wildness: float, 
		side_rank: float, rested: = 1.0) -> float:
	var s: = Soldier.BASE_SPREAD * cls.spread
	s += suppression * SUPPRESSED
	s += speed * Soldier.MOVE_SPREAD
	var settle: = cls.settle_time * (Soldier.PRONE_SETTLE if lying else 1.0)

	var gain: = cls.settle_gain
	if cls.has_bipod and (mounted or lying) and planted_on:
		gain = minf(gain, PLANTED_GAIN)
	s *= lerpf(UNSETTLED, gain, clampf(settled / settle, 0.0, 1.0))
	s *= lerpf(1.0, CROUCHED, crouch)


	if lying:
		s *= Soldier.PRONE_SPREAD / lerpf(1.0, CROUCHED, crouch)
		if cls.has_bipod:
			s *= BIPOD_PRONE



	if mounted:
		s *= MOUNTED


	s *= 1.0 + stagger * Soldier.STAGGER_SPREAD
	s *= wildness



	s *= side_rank


	s *= rested

	if reach_aim_on and SoldierClass.reach_scale > 1.0:
		s /= SoldierClass.reach_scale
	return s
