class_name VaultFinish
extends RefCounted



























static var enabled: = UserArgs.args.has("--vaultend")



const HOP_CUT: = 0.4


const DROP_JOIN: = 0.3

const DROP_END: = 1.0

const XFADE: = 0.18

const END_FADE: = 0.26

const DROP_RATE: = 1.0



static func for_clip(clip: VaultAnim.Clip) -> bool:
	return enabled and clip != null and clip.key == "hop" and TrenchDropTake.on()


static func _smooth(x: float) -> float:
	var c: = clampf(x, 0.0, 1.0)
	return c * c * (3.0 - 2.0 * c)



static func _hop_secs(clip: VaultAnim.Clip) -> float:
	return clip.length / maxf(Soldier.VAULT_RATE, 0.01)


static func _cut_secs(clip: VaultAnim.Clip) -> float:
	return HOP_CUT * _hop_secs(clip)


static func _drop_secs() -> float:
	return (DROP_END - DROP_JOIN) * TrenchDropTake.length() / maxf(DROP_RATE, 0.01)



static func length(clip: VaultAnim.Clip) -> float:
	return _cut_secs(clip) + _drop_secs()



static func parts(clip: VaultAnim.Clip, u: float) -> Vector3:
	var t: = clampf(u, 0.0, 1.0) * length(clip)
	var hop_u: = clampf(t / maxf(_hop_secs(clip), 0.001), 0.0, 1.0)
	var since: = maxf(t - _cut_secs(clip), 0.0)
	var drop_u: = minf(DROP_JOIN + since * DROP_RATE / maxf(TrenchDropTake.length(), 0.001), DROP_END)
	return Vector3(hop_u, drop_u, _smooth(since / XFADE))



static func hop_phase(clip: VaultAnim.Clip, u: float) -> float:
	if not for_clip(clip):
		return u
	return parts(clip, u).x



static func weight(clip: VaultAnim.Clip, u: float) -> float:
	var total: = length(clip)
	var t: = clampf(u, 0.0, 1.0) * total
	var w: = minf(clampf(t / Soldier.VAULT_BLEND, 0.0, 1.0), clampf((total - t) / END_FADE, 0.0, 1.0))
	return w * w * (3.0 - 2.0 * w)






static func _hop_point(s: Soldier, clip: VaultAnim.Clip, h: float) -> Vector3:
	var stand: = s._vault_standoffs(clip, s._vault_span)
	var hop_to: = s._vault_mid + s._vault_dir * (s._vault_span * 0.5 + stand.y)
	var f: = clip.travel_at(h)
	var peak: float = clampf(clip.peak_travel, 0.05, 0.95)
	var p: Vector3
	if f <= peak:
		p = s._vault_from.lerp(s._vault_mid, f / peak)
	else:
		p = s._vault_mid.lerp(hop_to, (f - peak) / (1.0 - peak))
	p.y = s._vault_from.y + s._vault_extra * clip.lift_at(h)
	return p





static func _drop_point(s: Soldier, d: float) -> Vector3:
	var back: = TrenchDropTake._read(TrenchDropTake._travel, d)\
	- TrenchDropTake._read(TrenchDropTake._travel, DROP_END)
	var p: = s._vault_to + s._vault_dir * back
	p.y = lerpf(s._vault_top, s._vault_to.y, TrenchDropTake._read(TrenchDropTake._ground, d))
	return p



static func place(s: Soldier, u: float) -> Vector3:
	var clip: = s._vault_clip
	var k: = parts(clip, u)
	var a: = _hop_point(s, clip, k.x)
	if k.z <= 0.0:
		return a
	return a.lerp(_drop_point(s, k.y), k.z)



static func arm(s: Soldier, clip: VaultAnim.Clip) -> void :
	if not for_clip(clip):
		return
	s._vault_len = length(clip)


	var at_cut: = _hop_point(s, clip, HOP_CUT)
	var carried: = TrenchDropTake._read(TrenchDropTake._travel, DROP_END)\
	- TrenchDropTake._read(TrenchDropTake._travel, DROP_JOIN)
	var land: = at_cut + s._vault_dir * carried
	s._vault_to = Vector3(land.x, s._vault_to.y, land.z)




static func land_velocity(s: Soldier) -> Vector3:
	if not for_clip(s._vault_clip):
		return Vector3.INF
	return Vector3(s._planar_velocity.x, 0.0, s._planar_velocity.z)






static func body(p: SoldierPose, skel: Skeleton3D, w: float) -> void :
	var clip: = p.vault_clip
	var k: = parts(clip, p.vault_phase)
	if p.gait > 0.002 and w < 0.998:
		p._clamp_stride(skel, p.gait)
		p._apply_gait(skel, p.gait * (1.0 - w))
	if p._vault_bones.is_empty():
		for name in clip.tracks:
			p._vault_bones[name] = skel.find_bone(name)
	if k.z < 0.998:
		clip.apply(skel, k.x, w, p._vault_bones)
	if k.z > 0.002:
		if p.drop_map.size() != TrenchDropTake._bones.size():
			p.drop_map = TrenchDropTake.bone_map(skel)
		TrenchDropTake.apply(skel, k.y, w * k.z, p.drop_map)




static func arms(p: SoldierPose, skel: Skeleton3D, w: float) -> void :
	var clip: = p.vault_clip
	var k: = parts(clip, p.vault_phase)
	var save: = p.vault_phase
	p.vault_phase = k.x
	p._apply_vault_arms(skel, w * (1.0 - k.z))
	p.vault_phase = save
	var plant_hand: = p.vault_hand if p.vault_hand >= 0 else clip.plant_hand
	if plant_hand == SoldierPose.LEFT:
		p._apply_carry(skel, 1.0, 1.0 - w)
	else:
		p._apply_carry(skel, 1.0 - w, 1.0)
