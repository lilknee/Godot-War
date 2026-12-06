class_name NadeInHand
extends RefCounted











const FROM_PHASE: = 0.1



static func tick(s) -> void :
	var want: bool = s.throwing and not s._throw_released and s._return_nade == null\
	and s._pose != null and s.throw_t / Soldier.THROW_TIME >= FROM_PHASE
	if not want:
		if s._nade_prop != null:
			s._nade_prop.visible = false
		if s._pose != null:
			s._pose.held_nade = null
		s._nade_held = false
		return
	if s._nade_prop == null:
		s._nade_prop = _make(s)
	s._nade_prop.visible = true
	s._nade_prop.layers = TunnelNet.fx_layer(s.global_position)
	s._pose.held_nade = s._nade_prop
	s._nade_held = true


static func _make(s) -> MeshInstance3D:
	var m: = MeshInstance3D.new()
	m.name = "NadeInHand"
	m.mesh = Grenade._shared_body_mesh()
	m.material_override = Grenade._shared_body_material()
	m.top_level = true
	s.add_child(m)
	return m
