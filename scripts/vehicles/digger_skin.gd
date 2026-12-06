class_name DiggerSkin
extends RefCounted













const PAINT: = [Color(0.18, 0.285, 0.43), Color(0.43, 0.125, 0.09), Color(0.61, 0.465, 0.125)]


const STYLE_TONE: = [Vector2(1.0, 1.0), Vector2(1.3, 0.74), Vector2(0.92, 0.94), Vector2(0.86, 0.96)]


const STYLE_DIRT: = [Color(0.2, 0.18, 0.15, 0.55), Color(0.56, 0.44, 0.29, 0.46), Color(0.17, 0.15, 0.09, 0.7), 
	Color(0.13, 0.12, 0.11, 0.62)]
const AUTUMN_DIRT: = Color(0.2, 0.14, 0.08, 0.85)


static func colour_of(faction: int, style: int) -> Color:
	var c: Color = PAINT[clampi(faction, 0, PAINT.size() - 1)]
	var t: Vector2 = STYLE_TONE[clampi(style, 0, STYLE_TONE.size() - 1)]
	var grey: = c.get_luminance()
	var out: = Color(lerpf(grey, c.r, t.x), lerpf(grey, c.g, t.x), lerpf(grey, c.b, t.x))
	return Color(out.r * t.y, out.g * t.y, out.b * t.y, 1.0)


static func paint(v: Vehicle) -> void :
	var style: = -1
	if v.game != null and v.game.get("cfg") != null:
		style = int(v.game.cfg.style)
	VehicleSkin.set_paint(v, colour_of(Game.faction_of(v.team), maxi(style, 0)), Color(0.0, 0.0, 0.0, 0.0))
	var dirt: Color = AUTUMN_DIRT if Autumn.on else STYLE_DIRT[clampi(style, 0, STYLE_DIRT.size() - 1)]

	for mi in v.skin_meshes:
		if not is_instance_valid(mi) or mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var m = mi.get_surface_override_material(i)
			if m is ShaderMaterial:
				(m as ShaderMaterial).set_shader_parameter(&"paint_dirt", dirt)
