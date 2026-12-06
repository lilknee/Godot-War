class_name GunnerLook
extends RefCounted








































const TRACER: = [Color(1.0, 0.74, 0.16), Color(0.78, 1.0, 0.2)]



const TAIL: = [Vector3(1.0, 0.7, 0.42), Vector3(0.8, 0.86, 0.45)]

const TAIL_DEFAULT: = Vector3(1.0, 0.5, 0.32)

const BRIGHT: = 1.2

const FLASH_K: = 1.4


const PITCH_ST: = -3.5
const RATE: = 0.8173
const DB: = 3.0

const BUS: = &"Gunner"


const SHELF_HZ: = 170.0
const SHELF_GAIN: = 2.2
const SHELF_RES: = 0.6



const DRIVE_KEEP_HZ: = 2200.0
const DRIVE_PRE_DB: = 4.0
const DRIVE_POST_DB: = -2.0

static var old_tracers: bool = UserArgs.args.has("--oldgunner") or UserArgs.args.has("--oldgunnertracers")
static var old_flash: bool = UserArgs.args.has("--oldgunner") or UserArgs.args.has("--oldgunnerflash")
static var old_sound: bool = UserArgs.args.has("--oldgunner") or UserArgs.args.has("--oldgunnersound")





static func is_his(cls: SoldierClass, shooter: Soldier) -> bool:
	return cls != null and cls.foot_gunner and shooter != null and is_instance_valid(shooter)




static func side_of(shooter: Soldier) -> int:
	var f: int = Game.faction_of(shooter.team)
	return f if f >= 0 and f < TRACER.size() else -1




static func tracer(cls: SoldierClass, shooter: Soldier) -> Color:
	if old_tracers:
		return TracerLook.colour(cls.tracer_color, cls.tracer_burns)
	var s: = side_of(shooter)
	if s < 0:
		var c: = TracerLook.colour(cls.tracer_color, cls.tracer_burns)
		return Color(c.r * BRIGHT, c.g * BRIGHT, c.b * BRIGHT, 1.0)
	return TracerLook.side_colour(TRACER[s], BRIGHT)



static func tail_k(shooter: Soldier) -> int:
	if old_tracers or TracerLook.old:
		return 0
	return side_of(shooter) + 1


static func tail_tint(k: int) -> Vector3:
	return TAIL[k - 1] if k >= 1 and k <= TAIL.size() else TAIL_DEFAULT



static func flash_k(cls: SoldierClass, shooter: Soldier) -> float:
	return FLASH_K if not old_flash and is_his(cls, shooter) else 1.0




static func bus_for(at: Vector3) -> StringName:
	if TunnelSound.enabled and at.y < TunnelNet.BELOW_Y:
		return &""
	if AudioServer.get_bus_index(BUS) < 0:
		_make_bus()
	return BUS


static func _make_bus() -> void :
	var send: = MenuMusic.sfx_bus()
	var i: = AudioServer.bus_count
	SoundLevels.new_bus(i, BUS, send)
	var shelf: = AudioEffectLowShelfFilter.new()
	shelf.cutoff_hz = SHELF_HZ
	shelf.gain = SHELF_GAIN
	shelf.resonance = SHELF_RES
	shelf.db = AudioEffectFilter.FILTER_12DB
	AudioServer.add_bus_effect(i, shelf)
	var drive: = AudioEffectDistortion.new()
	drive.mode = AudioEffectDistortion.MODE_OVERDRIVE
	drive.keep_hf_hz = DRIVE_KEEP_HZ
	drive.pre_gain = DRIVE_PRE_DB
	drive.post_gain = DRIVE_POST_DB
	AudioServer.add_bus_effect(i, drive)
