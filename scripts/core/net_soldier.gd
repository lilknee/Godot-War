class_name NetSoldier
extends RefCounted








































const GUN_MOUNT: = preload("res://scripts/units/gun_mount.gd")

const ATGM_TEAM: = preload("res://scripts/units/atgm_team.gd")

const RECON_TEAM: = preload("res://scripts/units/recon_team.gd")


enum T{BOOL, U8, F8, HALF, F32, V3, V3H, V2, INT, MSEC, REF, CLIP, VAR, QUAT, PTS}



enum L{NO, BLEND, PHASE}



const FLAGS: Array[StringName] = [
	&"dead", &"downed", &"aiming", &"blind_fire", &"bracing", &"reloading", 
	&"throwing", &"firing_rpg", &"pistol_out", &"crawling", &"being_dragged", 
	&"being_healed", &"surrendered", &"cuffed", &"in_melee", &"digging", 
	&"salvaging", &"mortar_loading", &"glassing", &"seated", &"mounting_weapon", 
	&"on_hull", 
	&"blast_high", &"blast_spared", &"crate_drill", 



	&"concealed", 



	&"revive_due", 


	&"recon_hidden", 


	&"penned", 
]
const BIT_ON_FLOOR: = 31

enum B{AIM, COVER, MOUNT, RELOAD, DOWN, BLAST, FALL, RESCUE, WORK, THROW, 
	RPG, REACT, TRAVERSE, MELEE, SURRENDER, RIDE, PRONE, JAM, ROPE, GUN, KTAKE, ATGM}



const BLOCKS: = [
	[
		[&"aim_point", T.V3, L.BLEND], [&"blind_aim", T.V3, L.BLEND], 
		[&"blind_style", T.HALF, L.NO], [&"_blind_started_msec", T.MSEC, L.NO], 
		[&"pistol_aim", T.V3, L.BLEND], 
	], 
	[
		[&"mass_lip", T.V3, L.NO], [&"mass_crown", T.V3, L.NO], 
		[&"mass_edge", T.V3, L.NO], [&"mass_depth", T.F32, L.NO], 
		[&"mass_out", T.V3, L.NO], [&"brace_at", T.V3, L.NO], 


		[&"wall_back", T.F8, L.BLEND], [&"wall_side", T.HALF, L.NO], 
		[&"wall_gap", T.HALF, L.NO], 



		[&"wall_take_k", T.U8, L.NO], [&"wall_take_p", T.F32, L.BLEND], 
		[&"wall_take_w", T.F8, L.BLEND], [&"wall_draw", T.V3H, L.BLEND], 
	], 
	[
		[&"mount_progress", T.F8, L.BLEND], [&"mount_height", T.HALF, L.NO], 
		[&"mount_at", T.V3, L.NO], [&"_mount_support_reach", T.HALF, L.NO], 
	], 
	[
		[&"_reload_t", T.F32, L.BLEND], 
	], 
	[
		[&"downed_blend", T.F8, L.BLEND], 
		[&"shot_fall", T.U8, L.NO], [&"fall_crouch", T.HALF, L.BLEND], 
		[&"_crawl_phase", T.F32, L.PHASE], [&"downed_t", T.F32, L.BLEND], 
		[&"down_count", T.U8, L.NO], [&"_cpr_on", T.HALF, L.BLEND], 



		[&"crawl_rest", T.F8, L.BLEND], [&"crawl_roll", T.F8, L.BLEND], 
		[&"_yaw_snap", T.U8, L.NO], 


		[&"crawl_turn", T.HALF, L.BLEND], 
	], 
	[
		[&"blast_state", T.U8, L.NO], [&"knock_t", T.F32, L.BLEND], 
		[&"_rise_t", T.F32, L.PHASE], [&"_rise_clip", T.CLIP, L.NO], 
		[&"_rise_phase", T.F32, L.PHASE], [&"_rise_take", T.F32, L.BLEND], 
		[&"_rise_yaw", T.F32, L.NO], 




		[&"helped_by", T.REF, L.NO], [&"_up_due", T.BOOL, L.NO], 
		[&"_held_arm", T.U8, L.NO], [&"_lie_pts", T.PTS, L.NO], 


		[&"rifle_down", T.BOOL, L.NO], [&"_rifle_down_pts", T.PTS, L.NO], 
	], 
	[
		[&"$fall_q", T.QUAT, L.BLEND], [&"$fall_y", T.F32, L.BLEND], 
		[&"_pivot_h", T.F32, L.BLEND], 



		[&"$fall_x", T.HALF, L.BLEND], [&"$fall_z", T.HALF, L.BLEND], 
	], 
	[
		[&"drag_target", T.REF, L.NO], [&"drag_blend", T.F8, L.BLEND], 
		[&"medic_blend", T.F8, L.BLEND], [&"_rescue_clip", T.CLIP, L.NO], 
		[&"_rescue_take", T.F32, L.BLEND], [&"_rescue_phase", T.F32, L.PHASE], 
		[&"_grip_t", T.F32, L.NO], [&"heal_target", T.REF, L.NO], 
		[&"heal_progress", T.F8, L.BLEND], [&"_heal_clip", T.CLIP, L.NO], 
		[&"_heal_take", T.F32, L.BLEND], [&"_heal_take_t", T.F32, L.PHASE], 
		[&"_cpr_t", T.F32, L.PHASE], [&"escort_touch", T.REF, L.NO], 
		[&"escort_touch_blend", T.F8, L.BLEND], [&"rescue_holder", T.REF, L.NO], 



		[&"stretcher", T.REF, L.NO], [&"stretcher_role", T.U8, L.NO], 
		[&"on_stretcher", T.REF, L.NO], [&"load_target", T.REF, L.NO], 
		[&"load_along", T.HALF, L.NO], 


		[&"stack_touch", T.BOOL, L.NO], 
	], 
	[
		[&"dig_at", T.V3, L.NO], [&"dig_phase", T.F32, L.PHASE], 
		[&"mortar_phase", T.F32, L.PHASE], [&"mortar_mouth", T.V3, L.NO], 
		[&"mortar_bore", T.V3, L.NO], [&"mortar_crate_at", T.V3, L.NO], 
		[&"glass_at", T.V3, L.NO], [&"salvage_from", T.REF, L.NO], 
		[&"_salvage_t", T.F32, L.PHASE], 



		[&"crate_act", T.U8, L.NO], [&"crate_t", T.F32, L.PHASE], 
		[&"crate_box", T.V3, L.NO], [&"crate_lip", T.V3, L.NO], 



		[&"mortar_kneel", T.BOOL, L.NO], [&"mortar_sight", T.BOOL, L.NO], 


		[&"aiding", T.BOOL, L.NO], [&"aid_act", T.U8, L.NO], 
		[&"aid_t", T.F32, L.PHASE], [&"aid_site", T.U8, L.NO], 
	], 
	[
		[&"throw_t", T.F32, L.PHASE], [&"throw_at", T.V3, L.NO], 
		[&"_pickup_t", T.F32, L.BLEND], [&"_throw_pickup", T.F8, L.BLEND], 
		[&"throw_clip", T.CLIP, L.NO], [&"_throw_released", T.BOOL, L.NO], 

		[&"toss_style", T.U8, L.NO], [&"toss_frame", T.V3, L.NO], 
		[&"plant_on", T.BOOL, L.NO], [&"plant_at", T.V3, L.NO], 
		[&"_grasped", T.BOOL, L.NO], 


		[&"_throw_smoke", T.BOOL, L.NO], 
	], 
	[
		[&"rpg_t", T.F32, L.PHASE], [&"rpg_at", T.V3, L.NO], 
		[&"_rpg_loaded", T.BOOL, L.NO], [&"_rpg_in_hand", T.BOOL, L.NO], 
		[&"_rpg_released", T.BOOL, L.NO], 




		[&"rpg_stage", T.U8, L.NO], [&"_rpg_stage_at", T.F32, L.NO], 
	], 
	[
		[&"flinch_amount", T.F8, L.BLEND], [&"flinch_from", T.V3H, L.NO], 
		[&"sign_kind", T.U8, L.NO], [&"sign_at", T.V3, L.NO], 
		[&"sign_directed", T.BOOL, L.NO], [&"_sign_t", T.F32, L.PHASE], 
		[&"_sign_len", T.F32, L.NO], [&"_sign_blend", T.F8, L.BLEND], 
		[&"stagger", T.F8, L.BLEND], [&"_stagger_phase", T.F32, L.PHASE], 



		[&"_duck_t", T.F32, L.PHASE], [&"_duck_env", T.F8, L.BLEND], 
		[&"_duck_power", T.F8, L.NO], [&"_duck_side", T.U8, L.NO], 
		[&"_duck_arm", T.F8, L.NO], [&"_duck_rate", T.HALF, L.NO], 
		[&"_duck_delay", T.HALF, L.NO], 



		[&"_hit_jd", T.V3H, L.BLEND], [&"_hit_bd", T.V3H, L.BLEND], 
		[&"_hit_run", T.F8, L.BLEND], 




		[&"drown_t", T.F32, L.PHASE], [&"drown_len", T.HALF, L.NO], 
		[&"drown_seed", T.F32, L.NO], 


		[&"hand_up_to", T.REF, L.NO], [&"hand_up_t", T.F32, L.PHASE], 



		[&"squeeze", T.F8, L.BLEND], 
	], 
	[
		[&"cover_entry", T.U8, L.NO], [&"_cover_entry_phase", T.F32, L.PHASE], 
		[&"_cover_entry_side", T.HALF, L.NO], [&"_cover_entry_clip", T.CLIP, L.NO], 
		[&"_cover_entry_take", T.F32, L.BLEND], 
		[&"trench_traverse", T.U8, L.NO], [&"trench_traverse_phase", T.F32, L.PHASE], 
		[&"trench_traverse_crest", T.V3, L.NO], [&"_trench_loco0", T.V2, L.NO], 
		[&"_trench_gait0", T.F32, L.NO], 
		[&"ladder", T.U8, L.NO], [&"ladder_phase", T.F32, L.PHASE], 
		[&"ladder_line", T.VAR, L.NO], [&"_lad_t", T.F32, L.PHASE], 
		[&"_lad_dur", T.F32, L.NO], 
		[&"vault_state", T.U8, L.NO], [&"vault_phase", T.F32, L.PHASE], 
		[&"_vault_clip", T.CLIP, L.NO], [&"_vault_len", T.F32, L.NO], 
		[&"vault_plant", T.V3, L.NO], [&"vault_hand", T.INT, L.NO], 
		[&"dive_clip", T.CLIP, L.NO], [&"dive_phase", T.F32, L.PHASE], 
		[&"dive_weight", T.F8, L.BLEND], 



		[&"_dive_dodge", T.BOOL, L.NO], 
	], 
	[
		[&"_melee_clip", T.CLIP, L.NO], [&"_melee_phase", T.F32, L.PHASE], 
		[&"_melee_prev", T.CLIP, L.NO], [&"_melee_prev_phase", T.F32, L.PHASE], 
		[&"_melee_blend", T.F8, L.BLEND], [&"_melee_w", T.F8, L.BLEND], 
		[&"_melee_hold", T.INT, L.NO], [&"_melee_hand", T.INT, L.NO], 
	], 
	[
		[&"_sur_w", T.F8, L.BLEND], [&"_cuff_w", T.F8, L.BLEND], 
		[&"_sur_clock", T.F32, L.PHASE], 


		[&"captor", T.REF, L.NO], 
	], 
	[
		[&"carrier", T.REF, L.NO], [&"ride_pose", T.U8, L.NO], 
		[&"ride_clip", T.CLIP, L.NO], [&"ride_phase", T.F32, L.PHASE], 
		[&"ride_weight", T.F8, L.BLEND], 

		[&"bay_hidden", T.BOOL, L.NO], 
	], 
	[




		[&"prone_phase", T.U8, L.NO], [&"prone_tree", T.F8, L.NO], 
		[&"prone_clip", T.U8, L.NO], [&"prone_clip_t", T.F32, L.PHASE], 
		[&"prone_fade", T.U8, L.NO], [&"prone_fade_t", T.F32, L.PHASE], 
		[&"prone_slot", T.U8, L.NO], [&"prone_xf", T.F8, L.BLEND], 
		[&"prone_w", T.F8, L.BLEND], [&"prone_lean", T.HALF, L.BLEND], 
		[&"prone_low", T.F8, L.BLEND], [&"prone_hug", T.F8, L.BLEND], 
	], 
	[



		[&"jam_state", T.U8, L.NO], [&"jam_t", T.F32, L.PHASE], 
		[&"jam_n", T.U8, L.NO], 
	], 
	[







		[&"rope_act", T.U8, L.NO], [&"rope_k0", T.U8, L.NO], 
		[&"rope_p0", T.F32, L.PHASE], [&"rope_k1", T.U8, L.NO], 
		[&"rope_p1", T.F32, L.PHASE], [&"rope_x", T.F8, L.BLEND], 
		[&"rope_w", T.F8, L.BLEND], [&"rope_to", T.REF, L.NO], 
		[&"rope_lead", T.REF, L.NO], [&"rope_side", T.HALF, L.NO], 
		[&"rope_aim", T.V3, L.NO], [&"rope_pulled", T.F32, L.BLEND], 
		[&"rope_recoils", T.U8, L.NO], 
		[&"rope_by", T.REF, L.NO], [&"rope_grab_t", T.F32, L.PHASE], 
		[&"rope_hold", T.F8, L.BLEND], [&"rope_grab_at", T.V3, L.NO], 
	], 
	[




		[&"on_gun", T.REF, L.NO], [&"gun_act", T.U8, L.NO], [&"gun_t", T.F32, L.PHASE], 
	], 
	[




		[&"ktake_k0", T.U8, L.NO], [&"ktake_p0", T.F32, L.PHASE], 
		[&"ktake_k1", T.U8, L.NO], [&"ktake_p1", T.F32, L.PHASE], 
		[&"ktake_x", T.F8, L.BLEND], [&"ktake_w", T.F8, L.BLEND], 
		[&"ktake_aim", T.F8, L.BLEND], [&"ktake_yaw", T.HALF, L.BLEND], 
		[&"ktake_draw", T.V3H, L.BLEND], 


		[&"ktake_wrap", T.INT, L.NO], 
	], 
	[



		[&"$atgm", T.VAR, L.NO], 
	], 
]



static var ms_shift: = 0


static var resolver: = Callable()
static var ider: = Callable()

static var _defaults: = {}
static var _clip_list: Array = [null]
static var _clip_code: = {}
static var _clips_built: = false



static var unnumbered: = {}







static func spawn_data(s: Soldier) -> Dictionary:



	var kind: = int(s.cls.kind)
	if GUN_MOUNT.mount_on and s.on_gun != null and is_instance_valid(s.on_gun):
		var was = s.on_gun.get("_was_cls")
		if was is SoldierClass:
			kind = int(was.kind)
	var d: = {
		"name": String(s.name), "team": s.team, "cls": kind, "f": s.force, 


		"cu": int(s.get_meta(&"campaign_unit", -1)) if CampaignSelCarry.on else -1, 
		"leader": s.is_leader, "look": s.look, "wk": s.winter_kit, 
		"pos": s.global_position, "yaw": yaw_of(s), 
		"smokes": s.smokes, "grenades": s.grenades, "rockets": s.rockets, 
		"dead": s.dead, "retired": s.retired, 
		"variety": {"v": s._variety_v, "run": s._run_clip, "jog": s._jog_clip, 
			"idle": s._idle_clip, "cadence": s._cadence, 
			"anim_phase": s._anim_phase, "writhe": s._writhe_phase}, 
	}


	if s.record != null:
		d["rec"] = s.record.to_net()
	if s.dead:
		var b: = StreamPeerBuffer.new()
		pack(s, b)
		d["state"] = b.data_array
	return d





static func spawn(game: Game, d: Dictionary) -> Soldier:
	var s: = Soldier.new()
	s.name = "%s_n" % str(d.get("name", "Soldier"))
	s.is_leader = bool(d.get("leader", false))
	s.net_puppet = true
	s.net_variety = d.get("variety", {})
	game.add_child(s)


	var team: = int(d.get("team", 0))
	s.look = int(d.get("look", 0))

	s.winter_kit = int(d.get("wk", -1))

	s.force = int(d.get("f", 0))
	if int(d.get("cu", -1)) >= 0:
		s.set_meta(&"campaign_unit", int(d.get("cu", -1)))
	s.setup(game.model_for(team, s.look), game.anims_for(team, s.look), team, game, 
		SoldierClass.make(int(d.get("cls", SoldierClass.Kind.RIFLEMAN))))


	_capture_defaults(s)
	var rd = d.get("rec", null)
	if rd is Dictionary:
		Veterancy.receive(game, s, rd)
	s.smokes = int(d.get("smokes", 0))
	s.grenades = int(d.get("grenades", 0))
	s.rockets = int(d.get("rockets", 0))
	var v: Dictionary = s.net_variety
	s._anim_phase = int(v.get("anim_phase", s._anim_phase))
	s._writhe_phase = float(v.get("writhe", s._writhe_phase))
	s.global_position = d.get("pos", Vector3.ZERO)
	s.global_basis = Basis(Vector3.UP, float(d.get("yaw", 0.0)))
	s.desired_facing = - s.global_basis.z
	s.reset_physics_interpolation()
	s._refresh_rocket_kit()
	game.soldiers.append(s)
	return s


static func yaw_of(s: Soldier) -> float:
	var z: = s.global_basis.z
	return atan2(z.x, z.z)






static func pack(s: Soldier, b: StreamPeerBuffer) -> void :
	var p: = s.global_position


	if s.lod_stride > 1 and QuietUnits.peer_far:
		p = s.wire_pos()
	b.put_float(p.x)
	b.put_float(p.y)
	b.put_float(p.z)
	b.put_u16(int(fposmod(yaw_of(s), TAU) / TAU * 65536.0) & 65535)


	var pv: Vector3 = Vector3.ZERO if NetPause.holds() else s._planar_velocity
	b.put_half(pv.x)
	b.put_half(pv.z)
	var f: = 0
	if s.dead: f |= 1
	if s.downed: f |= 1 << 1
	if s.aiming: f |= 1 << 2
	if s.blind_fire: f |= 1 << 3
	if s.bracing: f |= 1 << 4
	if s.reloading: f |= 1 << 5
	if s.throwing: f |= 1 << 6
	if s.firing_rpg: f |= 1 << 7
	if s.pistol_out: f |= 1 << 8
	if s.crawling: f |= 1 << 9
	if s.being_dragged: f |= 1 << 10
	if s.being_healed: f |= 1 << 11
	if s.surrendered: f |= 1 << 12
	if s.cuffed: f |= 1 << 13
	if s.in_melee: f |= 1 << 14
	if s.digging: f |= 1 << 15
	if s.salvaging: f |= 1 << 16
	if s.mortar_loading: f |= 1 << 17
	if s.glassing: f |= 1 << 18
	if s.seated: f |= 1 << 19
	if s.mounting_weapon: f |= 1 << 20
	if s.on_hull: f |= 1 << 21
	if s.blast_high: f |= 1 << 22
	if s.blast_spared: f |= 1 << 23
	if s.crate_drill: f |= 1 << 24
	if s.concealed: f |= 1 << 25
	if s.revive_due: f |= 1 << 26
	if s.recon_hidden or (s.recon_team != null and s.recon_team.get("stealth") == true): f |= 1 << 27
	if s.penned: f |= 1 << 28
	if s.is_on_floor(): f |= 1 << BIT_ON_FLOOR
	b.put_u32(f)
	var g: = 0
	if s._hurt_gait: g |= 1

	if s._escort_point >= 0: g |= 4
	if s._guard_point >= 0: g |= 8
	if s._captive_idle: g |= 16
	if s.carrying: g |= 32



	if s.limp_w > 0.0 and s.limp_leg >= 0: g |= 128
	b.put_u8(g)
	if g & 128:
		b.put_u8(((s.limp_leg & 1) << 7) | clampi(roundi(s.limp_w * 127.0), 0, 127))
	b.put_u8(_u8(s.crouch_amount))
	b.put_half(s.lean_amount)
	b.put_half(s.lean_axis.x)
	b.put_half(s.lean_axis.z)
	b.put_u8(clampi(roundi(s.hp), 0, 255))
	b.put_u8(clampi(s.ammo, 0, 255))


	b.put_u8(clampi(s.spare_mags, 0, 63) | (0 if s.ammo_auto else 64) | (128 if s.ammo_save else 0))
	b.put_u8(clampi(s.grenades, 0, 255))
	b.put_u8(clampi(s.smokes, 0, 255))
	b.put_u8(clampi(s.rockets, 0, 255))
	b.put_u8(_u8(s.suppression))
	b.put_u8(int(s.cls.kind))
	var m: = mask_of(s)
	b.put_u32(m)
	for k in BLOCKS.size():
		if m & (1 << k):
			if fast_wire and k != B.FALL and k != B.ATGM:


				for fd in BLOCKS[k]:
					var ft: int = fd[1]
					var pv2 = s.get(fd[0])
					if ft == T.F8:
						b.put_u8(clampi(roundi(float(pv2) * 255.0), 0, 255))
					elif ft == T.HALF:
						b.put_half(float(pv2))
					elif ft == T.F32:
						b.put_float(float(pv2))
					elif ft == T.BOOL:
						b.put_u8(1 if pv2 else 0)
					elif ft == T.U8:
						b.put_u8(clampi(int(pv2), 0, 255))
					else:
						if ft == T.CLIP and pv2 != null and clip_code(pv2) == 0:
							_unnumbered(fd[0], pv2)
						_enc(b, ft, pv2)
				continue
			for fd in BLOCKS[k]:
				var v = _field(s, fd[0])
				if fd[1] == T.CLIP and v != null and clip_code(v) == 0:
					_unnumbered(fd[0], v)
				_enc(b, fd[1], v)



static func mask_of(s: Soldier) -> int:
	var m: = 0
	if s.aiming or s.blind_fire or s.pistol_out:
		m |= 1 << B.AIM
	if s.bracing or s.brace_at != Vector3.INF or s.mass_lip != Vector3.INF\
	or s.wall_back > 0.0 or s.wall_take_w > 0.0:
		m |= 1 << B.COVER
	if s.mounting_weapon or s.mount_progress > 0.0:
		m |= 1 << B.MOUNT
	if s.reloading:
		m |= 1 << B.RELOAD
	if s.downed or s.dead or s.shot_fall != Soldier.ShotFall.NONE\
	or s.downed_blend > 0.0:
		m |= 1 << B.DOWN
	if s.blast_state != Soldier.Blast.NONE or s.knock_t > 0.0 or s._rise_clip != null:
		m |= 1 << B.BLAST
	if s._fall != null and ( not s._fall.quaternion.is_equal_approx(Quaternion.IDENTITY)
			or absf(s._fall.position.y) > 0.001 or absf(s._pivot_h) > 0.001
			or absf(s._fall.position.x) > 0.001 or absf(s._fall.position.z) > 0.001):
		m |= 1 << B.FALL
	if s.drag_target != null or s.heal_target != null or s.escort_touch != null\
	or s.rescue_holder != null or s.drag_blend > 0.0 or s.medic_blend > 0.0\
	or s._rescue_clip != null or s._heal_clip != null\
	or s.stretcher != null or s.stretcher_role != 0 or s.on_stretcher != null\
	or s.load_target != null:
		m |= 1 << B.RESCUE
	if s.digging or s.mortar_loading or s.glassing or s.salvaging or s.crate_drill\
	or s.mortar_kneel or s.mortar_sight or s.aiding:
		m |= 1 << B.WORK
	if s.throwing:
		m |= 1 << B.THROW
	if s.firing_rpg or s.rpg_stage != Soldier.RpgStage.NONE:
		m |= 1 << B.RPG
	if s.flinch_amount > 0.0 or s.sign_kind != SoldierPose.Sign.NONE or s.stagger > 0.0\
	or s._duck_t >= 0.0 or s._hit_jd != Vector3.ZERO or s._hit_bd != Vector3.ZERO\
	or s.drown_t >= 0.0 or s.hand_up_t >= 0.0 or s.squeeze > 0.0:
		m |= 1 << B.REACT
	if s.cover_entry != Soldier.CoverEntry.NONE\
	or s.trench_traverse != Soldier.TrenchTraverse.NONE\
	or s.ladder != Soldier.Ladder.NONE or s.vault_state != Soldier.Vault.NONE\
	or s.dive_clip != null:
		m |= 1 << B.TRAVERSE
	if s.in_melee or s._melee_clip != null:
		m |= 1 << B.MELEE
	if s.surrendered or s._sur_w > 0.0 or s._cuff_w > 0.0:
		m |= 1 << B.SURRENDER
	if s.carrier != null:
		m |= 1 << B.RIDE



	if s.prone_phase != 0 or s.prone_tree > 0.0:
		m |= 1 << B.PRONE
	if s.jam_state != 0:
		m |= 1 << B.JAM
	if s.rope_act != 0 or s.rope_w > 0.0 or s.rope_to != null or s.rope_by != null\
	or s.rope_grab_t >= 0.0:
		m |= 1 << B.ROPE
	if s.gun_act != 0 or s.on_gun != null:
		m |= 1 << B.GUN
	if s.ktake_w > 0.0 or s.ktake_k0 != 0 or s.ktake_k1 != 0:
		m |= 1 << B.KTAKE
	var at_t = s.atgm_team
	if at_t != null and is_instance_valid(at_t) and at_t.get("no1") == s:
		m |= 1 << B.ATGM
	return m





static func unpack(b: StreamPeerBuffer) -> Dictionary:
	var st: = {}
	var x: = b.get_float()
	var y: = b.get_float()
	var z: = b.get_float()
	st[&"pos"] = Vector3(x, y, z)
	st[&"yaw"] = b.get_u16() / 65536.0 * TAU
	var vx: = b.get_half()
	var vz: = b.get_half()
	st[&"vel"] = Vector3(vx, 0.0, vz)
	st[&"flags"] = b.get_u32()
	st[&"gaits"] = b.get_u8()
	st[&"limp"] = b.get_u8() if (int(st[&"gaits"]) & 128) != 0 else -1
	st[&"crouch"] = b.get_u8() / 255.0
	st[&"lean"] = b.get_half()
	var ax: = b.get_half()
	var az: = b.get_half()
	st[&"lean_axis"] = Vector3(ax, 0.0, az)
	st[&"hp"] = b.get_u8()
	st[&"ammo"] = b.get_u8()
	st[&"spare_mags"] = b.get_u8()
	st[&"grenades"] = b.get_u8()
	st[&"smokes"] = b.get_u8()
	st[&"rockets"] = b.get_u8()
	st[&"suppression"] = b.get_u8() / 255.0
	st[&"cls"] = b.get_u8()
	var m: = b.get_u32()
	st[&"mask"] = m
	if fast_wire:

		for k in _ks(m):
			for fd in BLOCKS[k]:
				var ft: int = fd[1]
				if ft == T.F8:
					st[fd[0]] = b.get_u8() / 255.0
				elif ft == T.HALF:
					st[fd[0]] = b.get_half()
				elif ft == T.F32:
					st[fd[0]] = b.get_float()
				elif ft == T.BOOL:
					st[fd[0]] = b.get_u8() != 0
				elif ft == T.U8:
					st[fd[0]] = b.get_u8()
				else:
					st[fd[0]] = _dec(b, ft)
		return st
	for k in BLOCKS.size():
		if m & (1 << k):
			for fd in BLOCKS[k]:
				st[fd[0]] = _dec(b, fd[1])
	return st













static var fast_wire: bool = not SpeedSwitch.old("wirefast")
static var _ks_cache: = {}
static var _ks_all: = PackedInt32Array()

static var _msec_mask: = -1
static var _msec_fields: Array = []




static func _ks(mask: int) -> PackedInt32Array:
	var got = _ks_cache.get(mask)
	if got != null:
		return got
	var out: = PackedInt32Array()
	for k in BLOCKS.size():
		if mask & (1 << k):
			out.append(k)
	if _ks_cache.size() < 4096:
		_ks_cache[mask] = out
	return out



static var _blend_fields: Array = []


static func _blended(k: int) -> Array:
	if _blend_fields.is_empty():
		for blk in BLOCKS:
			var keep: Array = []
			for fd in blk:
				if fd[2] != L.NO:
					keep.append(fd)
			_blend_fields.append(keep)
	return _blend_fields[k]


static func _all_ks() -> PackedInt32Array:
	if _ks_all.is_empty():
		for k in BLOCKS.size():
			_ks_all.append(k)
	return _ks_all


static func _make_msec() -> void :
	_msec_mask = 0
	_msec_fields = []
	for k in BLOCKS.size():
		for fd in BLOCKS[k]:
			if fd[1] == T.MSEC:
				_msec_fields.append([1 << k, fd[0]])
				_msec_mask |= 1 << k





static func _apply_flags(s: Soldier, f: int) -> void :
	var f1: = (f & 2) != 0
	if s.downed != f1:
		s.downed = f1
	var f2: = (f & 4) != 0
	if s.aiming != f2:
		s.aiming = f2
	var f3: = (f & 8) != 0
	if s.blind_fire != f3:
		s.blind_fire = f3
	var f4: = (f & 16) != 0
	if s.bracing != f4:
		s.bracing = f4
	var f5: = (f & 32) != 0
	if s.reloading != f5:
		s.reloading = f5
	var f6: = (f & 64) != 0
	if s.throwing != f6:
		s.throwing = f6
	var f7: = (f & 128) != 0
	if s.firing_rpg != f7:
		s.firing_rpg = f7
	var f8: = (f & 256) != 0
	if s.pistol_out != f8:
		s.pistol_out = f8
	var f9: = (f & 512) != 0
	if s.crawling != f9:
		s.crawling = f9
	var f10: = (f & 1024) != 0
	if s.being_dragged != f10:
		s.being_dragged = f10
	var f11: = (f & 2048) != 0
	if s.being_healed != f11:
		s.being_healed = f11
	var f12: = (f & 4096) != 0
	if s.surrendered != f12:
		s.surrendered = f12
	var f13: = (f & 8192) != 0
	if s.cuffed != f13:
		s.cuffed = f13
	var f14: = (f & 16384) != 0
	if s.in_melee != f14:
		s.in_melee = f14
	var f15: = (f & 32768) != 0
	if s.digging != f15:
		s.digging = f15
	var f16: = (f & 65536) != 0
	if s.salvaging != f16:
		s.salvaging = f16
	var f17: = (f & 131072) != 0
	if s.mortar_loading != f17:
		s.mortar_loading = f17
	var f18: = (f & 262144) != 0
	if s.glassing != f18:
		s.glassing = f18
	var f19: = (f & 524288) != 0
	if s.seated != f19:
		s.seated = f19
	var f20: = (f & 1048576) != 0
	if s.mounting_weapon != f20:
		s.mounting_weapon = f20
	var f21: = (f & 2097152) != 0
	if s.on_hull != f21:
		s.on_hull = f21
	var f22: = (f & 4194304) != 0
	if s.blast_high != f22:
		s.blast_high = f22
	var f23: = (f & 8388608) != 0
	if s.blast_spared != f23:
		s.blast_spared = f23
	var f24: = (f & 16777216) != 0
	if s.crate_drill != f24:
		s.crate_drill = f24
	var f25: = (f & 33554432) != 0
	if s.concealed != f25:
		s.concealed = f25
	var f26: = (f & 67108864) != 0
	if s.revive_due != f26:
		s.revive_due = f26
	var f27: = (f & 134217728) != 0
	if s.recon_hidden != f27:
		s.recon_hidden = f27
	var f28: = (f & 268435456) != 0
	if s.penned != f28:
		s.penned = f28





static func apply(s: Soldier, st: Dictionary, prev_mask: int) -> void :
	var f: int = st[&"flags"]
	if fast_wire:
		_apply_flags(s, f)
	else:
		for i in range(1, FLAGS.size()):
			var on: = (f & (1 << i)) != 0
			if bool(s.get(FLAGS[i])) != on:
				s.set(FLAGS[i], on)
	s.net_on_floor = (f & (1 << BIT_ON_FLOOR)) != 0
	if (f & 1) != 0 and not s.dead:
		s.puppet_die()


	if s.cls != null and SoldierClass.is_recon(int(s.cls.kind)):
		if s.recon_team == null and s.game != null:
			RECON_TEAM.pair(s.game, s.team)
		if s.recon_team != null and is_instance_valid(s.recon_team):
			s.recon_team.net_copy = true
			s.recon_team.stealth = s.recon_hidden
	var g: int = st[&"gaits"]
	s.net_gaits((g & 1) != 0, (g & 4) != 0, (g & 8) != 0, 
		(g & 16) != 0, (g & 32) != 0)
	var lb: int = st.get(&"limp", -1)
	if lb >= 0:
		s.limp_leg = (lb >> 7) & 1
		s.limp_w = float(lb & 127) / 127.0
	else:
		s.limp_leg = -1
		s.limp_w = 0.0
	s.lean_axis = st[&"lean_axis"]
	s.hp = st[&"hp"]






	var ck: int = st[&"cls"]
	if s.cls != null and int(s.cls.kind) != ck:



		var gun_bit: = 1 << B.GUN
		var on_gun: bool = GUN_MOUNT.mount_on and ((int(st[&"mask"]) & gun_bit) != 0\
		or (prev_mask & gun_bit) != 0)
		s.take_weapon(SoldierClass.make(ck), not on_gun)
	s.ammo = st[&"ammo"]
	var sm: int = int(st[&"spare_mags"])
	s.spare_mags = sm & 63

	if Time.get_ticks_msec() >= s.ammo_hold:
		s.ammo_auto = (sm & 64) == 0
		s.ammo_save = (sm & 128) != 0
	s.grenades = st[&"grenades"]
	s.smokes = st[&"smokes"]
	s.suppression = st[&"suppression"]
	if s.rockets != int(st[&"rockets"]):
		s.rockets = st[&"rockets"]
		s._refresh_rocket_kit()
	var m: int = st[&"mask"]

	for k in (_ks(m | prev_mask) if fast_wire else _all_ks()):
		var bit: = 1 << k
		if m & bit:
			if fast_wire and k != B.FALL and k != B.ATGM:


				for fd in BLOCKS[k]:
					var ft: int = fd[1]
					if ft == T.REF or ft == T.CLIP or ft == T.MSEC:
						s.set(fd[0], _resolve(ft, st[fd[0]]))
					else:
						s.set(fd[0], st[fd[0]])
			else:
				for fd in BLOCKS[k]:
					_set_field(s, fd[0], _resolve(fd[1], st[fd[0]]))
		elif prev_mask & bit:
			if _defaults.is_empty():
				_capture_defaults(s)
			for fd in BLOCKS[k]:
				_set_field(s, fd[0], _defaults.get(fd[0]))


	if _msec_mask < 0:
		_make_msec()
	var live: = false
	if (m & _msec_mask) != 0:
		for e in _msec_fields:
			if (m & int(e[0])) != 0 and int(st[e[1]]) != 0:
				live = true
				break
		s.net_shift = ms_shift
	s.net_msec = live





static func motion(s: Soldier, a: Dictionary, b, t: float) -> void :
	motion_at(s, a, b, t)
	s.global_position = m_pos
	s.global_basis = Basis(Vector3.UP, m_yaw)





static var m_pos: = Vector3.ZERO
static var m_yaw: = 0.0


static func motion_at(s: Soldier, a: Dictionary, b, t: float) -> void :
	var pos: Vector3 = a[&"pos"]
	var yaw: float = a[&"yaw"]
	if b != null and t > 0.0:
		var bd: Dictionary = b




		var snap: = int(a.get(&"_yaw_snap", 0)) != int(bd.get(&"_yaw_snap", 0))
		pos = (bd[&"pos"] as Vector3) if snap else pos.lerp(bd[&"pos"], t)
		yaw = float(bd[&"yaw"]) if snap else lerp_angle(yaw, float(bd[&"yaw"]), t)
		if snap:
			s.reset_physics_interpolation()
		s._planar_velocity = (a[&"vel"] as Vector3).lerp(bd[&"vel"], t)
		s.crouch_amount = lerpf(a[&"crouch"], bd[&"crouch"], t)
		s.lean_amount = lerpf(a[&"lean"], bd[&"lean"], t)
		var both: int = int(a[&"mask"]) & int(bd[&"mask"])
		if both != 0:
			for k in (_ks(both) if fast_wire else _all_ks()):
				if (both & (1 << k)) == 0:
					continue
				if fast_wire and k != B.FALL and k != B.ATGM:


					for fd in _blended(k):
						var va2 = a[fd[0]]
						var vb2 = bd[fd[0]]
						var ft: int = fd[1]
						if ft == T.V3 or ft == T.V3H:
							s.set(fd[0], (va2 as Vector3).lerp(vb2, t))
						elif ft == T.QUAT:
							s.set(fd[0], vb2 if snap else (va2 as Quaternion).slerp(vb2, t))
						elif fd[2] == L.PHASE and float(vb2) < float(va2):
							continue
						else:
							s.set(fd[0], lerpf(va2, vb2, t))
					continue
				for fd in BLOCKS[k]:
					if fd[2] == L.NO:
						continue
					var va = a[fd[0]]
					var vb = bd[fd[0]]
					match fd[1]:
						T.QUAT:
							_set_field(s, fd[0], vb if snap else (va as Quaternion).slerp(vb, t))
						T.V3, T.V3H:
							_set_field(s, fd[0], (va as Vector3).lerp(vb, t))
						_:
							if fd[2] == L.PHASE and float(vb) < float(va):
								continue
							_set_field(s, fd[0], vb if snap and k == B.FALL else lerpf(va, vb, t))
	else:
		s._planar_velocity = a[&"vel"]
		s.crouch_amount = a[&"crouch"]
		s.lean_amount = a[&"lean"]
	m_pos = pos
	m_yaw = yaw







const RESTLESS: int = 1 << B.DOWN





static var rest_first: = ""


static func rest_differs(s: Soldier, a: Dictionary) -> int:
	var n: = 0
	rest_first = ""
	var f: int = a[&"flags"]
	for i in range(1, FLAGS.size()):
		if bool(s.get(FLAGS[i])) != ((f & (1 << i)) != 0):
			n += 1
			if rest_first == "":
				rest_first = String(FLAGS[i])
	var core: = [[&"_planar_velocity", a[&"vel"]], [&"crouch_amount", a[&"crouch"]], [&"lean_amount", a[&"lean"]], 
		[&"lean_axis", a[&"lean_axis"]], [&"hp", a[&"hp"]], [&"ammo", a[&"ammo"]], [&"grenades", a[&"grenades"]], 
		[&"smokes", a[&"smokes"]], [&"suppression", a[&"suppression"]], [&"rockets", a[&"rockets"]]]
	for c in core:
		var have = s.get(c[0])
		var same: bool = is_equal_approx(float(have), float(c[1])) if (have is float or have is int) else have == c[1]
		if not same:
			n += 1
			if rest_first == "":
				rest_first = String(c[0])
	var m: int = a[&"mask"]
	for k in BLOCKS.size():
		if (m & (1 << k)) == 0:
			continue
		for fd in BLOCKS[k]:
			var nm: StringName = fd[0]
			if String(nm).begins_with("$"):
				continue
			var want = _resolve(fd[1], a[nm])
			var got = _field(s, nm)
			var eq: bool
			if (want is float or want is int) and (got is float or got is int):
				eq = is_equal_approx(float(want), float(got))
			elif typeof(want) == typeof(got):
				eq = want == got
			else:
				eq = (want == null and got == null)
			if not eq:
				n += 1
				if rest_first == "":
					rest_first = String(nm)
	return n





static func apply_differs(s: Soldier, a: Dictionary) -> int:
	var n: = 0
	rest_first = ""
	var f: int = a[&"flags"]
	for i in range(1, FLAGS.size()):
		if bool(s.get(FLAGS[i])) != ((f & (1 << i)) != 0):
			n += 1
			if rest_first == "":
				rest_first = String(FLAGS[i])
	var core: = [[&"lean_axis", a[&"lean_axis"]], [&"hp", a[&"hp"]], [&"ammo", a[&"ammo"]], [&"grenades", a[&"grenades"]], 
		[&"smokes", a[&"smokes"]], [&"suppression", a[&"suppression"]], [&"rockets", a[&"rockets"]], 
		[&"net_on_floor", (f & (1 << BIT_ON_FLOOR)) != 0], [&"spare_mags", int(a[&"spare_mags"]) & 63]]
	for c in core:
		var have = s.get(c[0])
		var same: bool = is_equal_approx(float(have), float(c[1])) if (have is float or have is int or have is bool) else have == c[1]
		if not same:
			n += 1
			if rest_first == "":
				rest_first = String(c[0])
	var m: int = a[&"mask"]
	for k in BLOCKS.size():
		if (m & (1 << k)) == 0:
			continue
		for fd in BLOCKS[k]:
			var nm: StringName = fd[0]
			if String(nm).begins_with("$"):
				continue
			var want = _resolve(fd[1], a[nm])
			var got = _field(s, nm)
			var eq: bool
			if (want is float or want is int) and (got is float or got is int):
				eq = is_equal_approx(float(want), float(got))
			elif typeof(want) == typeof(got):
				eq = want == got
			else:
				eq = (want == null and got == null)
			if not eq:
				n += 1
				if rest_first == "":
					rest_first = String(nm)
	return n




static func _field(s: Soldier, name: StringName):
	if name == &"$fall_q":


		return s.wire_fall_q() if s._fall != null else Quaternion.IDENTITY
	if name == &"$fall_y":
		return s._fall.position.y if s._fall != null else 0.0
	if name == &"$fall_x":
		return s._fall.position.x if s._fall != null else 0.0
	if name == &"$fall_z":
		return s._fall.position.z if s._fall != null else 0.0
	if name == &"$atgm":
		return ATGM_TEAM.wire_of(s, ider)
	return s.get(name)


static func _set_field(s: Soldier, name: StringName, v) -> void :
	if name == &"$fall_q":
		if s._fall != null and v is Quaternion:
			s._fall.quaternion = v
	elif name == &"$fall_y":
		if s._fall != null:
			s._fall.position.y = float(v)
	elif name == &"$fall_x":
		if s._fall != null:
			s._fall.position.x = float(v)
	elif name == &"$fall_z":
		if s._fall != null:
			s._fall.position.z = float(v)
	elif name == &"$atgm":
		ATGM_TEAM.wire_to(s, v, resolver)
	else:
		s.set(name, v)


static func _u8(v: float) -> int:
	return clampi(roundi(v * 255.0), 0, 255)


static func _enc(b: StreamPeerBuffer, t: int, v) -> void :
	match t:
		T.BOOL:
			b.put_u8(1 if v else 0)
		T.U8:
			b.put_u8(clampi(int(v), 0, 255))
		T.F8:
			b.put_u8(_u8(float(v)))
		T.HALF:
			b.put_half(float(v))
		T.F32:
			b.put_float(float(v))
		T.V3:
			var p: Vector3 = v
			b.put_float(p.x)
			b.put_float(p.y)
			b.put_float(p.z)
		T.V3H:
			var q: Vector3 = v
			b.put_half(q.x)
			b.put_half(q.y)
			b.put_half(q.z)
		T.V2:
			var w: Vector2 = v
			b.put_float(w.x)
			b.put_float(w.y)
		T.INT:
			b.put_32(int(v))
		T.MSEC:


			b.put_u32(((int(v) + SimClock.lag_ms()) if int(v) != 0 else 0) & 4294967295)
		T.REF:
			b.put_u32(int(ider.call(v)) if is_instance_valid(v) and ider.is_valid() else 0)
		T.CLIP:
			b.put_u16(clip_code(v))
		T.VAR:
			b.put_var(v, false)
		T.QUAT:
			var r: Quaternion = v
			b.put_half(r.x)
			b.put_half(r.y)
			b.put_half(r.z)
			b.put_half(r.w)
		T.PTS:


			var pts: PackedVector3Array = v if v is PackedVector3Array else PackedVector3Array()
			b.put_u8(mini(pts.size(), 255))
			for i in mini(pts.size(), 255):
				b.put_half(pts[i].x)
				b.put_half(pts[i].y)
				b.put_half(pts[i].z)


static func _dec(b: StreamPeerBuffer, t: int):
	match t:
		T.BOOL:
			return b.get_u8() != 0
		T.U8:
			return b.get_u8()
		T.F8:
			return b.get_u8() / 255.0
		T.HALF:
			return b.get_half()
		T.F32:
			return b.get_float()
		T.V3:
			var x: = b.get_float()
			var y: = b.get_float()
			var z: = b.get_float()
			return Vector3(x, y, z)
		T.V3H:
			var hx: = b.get_half()
			var hy: = b.get_half()
			var hz: = b.get_half()
			return Vector3(hx, hy, hz)
		T.V2:
			var wx: = b.get_float()
			var wy: = b.get_float()
			return Vector2(wx, wy)
		T.INT:
			return b.get_32()
		T.MSEC, T.REF:
			return b.get_u32()
		T.CLIP:
			return b.get_u16()
		T.VAR:
			return b.get_var(false)
		T.QUAT:
			var qx: = b.get_half()
			var qy: = b.get_half()
			var qz: = b.get_half()
			var qw: = b.get_half()
			var q: = Quaternion(qx, qy, qz, qw)
			return q.normalized() if q.length_squared() > 0.0001 else Quaternion.IDENTITY
		T.PTS:
			var n: = b.get_u8()
			var out: = PackedVector3Array()
			out.resize(n)
			for i in n:
				var px: = b.get_half()
				var py: = b.get_half()
				var pz: = b.get_half()
				out[i] = Vector3(px, py, pz)
			return out
	return null


static func _resolve(t: int, v):
	match t:
		T.REF:
			return resolver.call(int(v)) if int(v) != 0 and resolver.is_valid() else null
		T.CLIP:
			return clip_at(int(v))
		T.MSEC:
			return (int(v) + ms_shift) if int(v) != 0 else 0
	return v






static func _capture_defaults(s: Soldier) -> void :
	if not _defaults.is_empty():
		return
	for blk in BLOCKS:
		for fd in blk:
			var n: StringName = fd[0]
			if not String(n).begins_with("$"):
				_defaults[n] = s.get(n)
	_defaults[&"$fall_q"] = Quaternion.IDENTITY
	_defaults[&"$fall_y"] = 0.0
	_defaults[&"$fall_x"] = 0.0
	_defaults[&"$fall_z"] = 0.0
	_defaults[&"$atgm"] = []


const SOLDIER_SCRIPT: = "res://scripts/units/soldier.gd"




static func missing_fields() -> PackedStringArray:
	var sc: Script = load(SOLDIER_SCRIPT)
	var have: = {}
	if sc != null:
		for p in sc.get_script_property_list():
			have[StringName(p.name)] = true
	var out: = PackedStringArray()
	for n in FLAGS:
		if not have.has(n):
			out.append(String(n))
	for blk in BLOCKS:
		for fd in blk:
			var n: StringName = fd[0]
			if not String(n).begins_with("$") and not have.has(n):
				out.append(String(n))
	return out







static func build_clips(game: Game) -> void :
	if _clips_built:
		return
	_clips_built = true
	var dicts: Array = [Soldier.throw_clips(), Soldier.surrender_clips(), 
		Soldier.dive_clips(), Soldier.ride_clips(), 
		Soldier.rise_clips(), Soldier.rescue_clips(), Soldier.vault_clips()]
	if game != null and game.melee != null:
		dicts.append(game.melee.clips())
	for d in dicts:
		_add_clips(d)
	_add_clip(Soldier.slide_clip())


static func _add_clips(d) -> void :
	if not (d is Dictionary):
		return
	var keys: Array = (d as Dictionary).keys()
	keys.sort()
	for k in keys:
		var v = d[k]
		if v is Array:
			for e in v:
				_add_clip(e)
		elif v is Dictionary:
			_add_clips(v)
		else:
			_add_clip(v)


static func _add_clip(c) -> void :
	if c == null or not (c is Object):
		return
	var iid: int = (c as Object).get_instance_id()
	if _clip_code.has(iid):
		return
	_clip_code[iid] = _clip_list.size()
	_clip_list.append(c)


static func _unnumbered(field: StringName, c) -> void :


	if NetPack.passing:
		NetPack.late(field, c)
		return
	if not unnumbered.has(field):
		push_warning("[net] a man's %s is a take the registry does not number (%s):"
			%[field, c] + " the joiner draws him without it -- add its source to build_clips")
	unnumbered[field] = int(unnumbered.get(field, 0)) + 1


static func clip_code(c) -> int:
	if c == null or not is_instance_valid(c):
		return 0
	return int(_clip_code.get((c as Object).get_instance_id(), 0))


static func clip_at(code: int):
	return _clip_list[code] if code > 0 and code < _clip_list.size() else null


static func clip_count() -> int:
	return _clip_list.size() - 1
