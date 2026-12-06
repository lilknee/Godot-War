class_name PanelSkin
extends RefCounted
























const DIR: = "res://Assets/Buildings/Panel/"

static var off: = UserArgs.args.has("--oldpanelskin")




static var roof_off: = UserArgs.args.has("--oldpanelroof")

static var _info: = {}
static var _tried: = false


enum Sheet{RED_IRON, WHITE_IRON, BOARDS, SLAB_A, SLAB_B, PANEL_A, PANEL_B}



static func info() -> Dictionary:
	if not _tried:
		_tried = true
		if not off and ResourceLoader.exists(DIR + "panel_tiles_albedo.png")\
		and ResourceLoader.exists(DIR + "panel_tiles_normal.png")\
		and FileAccess.file_exists(DIR + "panel_tiles.json"):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "panel_tiles.json"))
			if parsed is Dictionary and (parsed as Dictionary).has("layers"):
				_info = parsed
	return _info



static func on(style_v: int) -> bool:
	return style_v != MatchConfig.Style.DESERT and not info().is_empty()



const PARAMS: = ["panel_skin", "skin_albedo", "skin_normal", "skin_mean", "skin_win", "skin_plain", "skin_pair", 
	"skin_plinth", "skin_parapet", "skin_sheet", "skin_glass", "skin_sheet_m", "skin_roof", "skin_roof_grid", 
	"skin_roof_m", "skin_snow", "skin_snow_m", "roof_section"]



static func dress(m: ShaderMaterial, style_v: int) -> void :
	if not on(style_v):
		return
	var I: = info()

	var alb: = load(DIR + "panel_tiles_albedo.png") as TextureLayered
	var nrm: = load(DIR + "panel_tiles_normal.png") as TextureLayered
	if alb == null or nrm == null:
		return
	m.set_shader_parameter("skin_albedo", alb)
	m.set_shader_parameter("skin_normal", nrm)
	var mean: Array = I.get("mean", [0.2363, 0.2278, 0.2151])
	m.set_shader_parameter("skin_mean", Vector3(float(mean[0]), float(mean[1]), float(mean[2])))
	var layers: Dictionary = I["layers"]
	for kind: String in ["win", "plain", "pair", "plinth", "parapet", "sheet", "glass"]:
		var span: Array = layers.get(kind, [0, 0])
		m.set_shader_parameter("skin_" + kind, Vector2(float(span[0]), float(span[1])))
	var sizes: = PackedVector2Array()
	for s: Array in I.get("sheet_m", []):
		sizes.append(Vector2(float(s[0]), float(s[1])))
	while sizes.size() < 8:
		sizes.append(Vector2(1.2, 1.0))
	m.set_shader_parameter("skin_sheet_m", sizes)

	if not roof_off and layers.has("roof") and layers.has("snow"):
		var rf: Array = layers["roof"]
		var sn: Array = layers["snow"]
		var grid: Array = I.get("roof_grid", [2, 4])
		var sheet: Array = I.get("roof_m", [11.49, 26.4])
		m.set_shader_parameter("skin_roof", Vector2(float(rf[0]), float(rf[1])))
		m.set_shader_parameter("skin_roof_grid", Vector2(float(grid[0]), float(grid[1])))
		m.set_shader_parameter("skin_roof_m", Vector2(float(sheet[0]), float(sheet[1])))
		m.set_shader_parameter("skin_snow", Vector2(float(sn[0]), float(sn[1])))
		m.set_shader_parameter("skin_snow_m", float(I.get("snow_m", 3.2)))
		m.set_shader_parameter("roof_section", Vector2(PanelLayout.SECTION_L, PanelLayout.DEPTH))
	m.set_shader_parameter("panel_skin", 1.0)
