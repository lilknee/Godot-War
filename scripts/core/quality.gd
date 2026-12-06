class_name Quality
extends RefCounted




























































enum Preset{POTATO, ULTRA_LOW, LOW, MEDIUM, HIGH, ULTRA, ULTRA_MAX, EXTREME}

const PRESET_NAME: = ["POTATO", "ULTRA LOW", "LOW", "MEDIUM", "HIGH", "ULTRA", 
	"ULTRA MAX", "EXTREME"]




const LEVELS: = 8














const MSAA: = [0, 0, 1, 1, 1, 2, 3, 1]







const FXAA: = [true, true, true, true, true, true, false, false]








enum Aa{OFF, FXAA, SMAA, MSAA_2X, MSAA_4X, TAA}
const AA_NAME: = ["OFF", "FXAA", "SMAA", "MSAA 2X", "MSAA 4X", "TAA"]
const AA_AUTO: = "AUTO"

















const SHADOW_SIZE: = [1024, 2048, 4096, 4096, 8192, 8192, 8192, 8192]







const SUN_SHADOW: = [false, true, true, true, true, true, true, true]



const FLASH_SHADOW: = [false, true, true, true, true, true, true, true]











const SHADOW_FILTER: = [0, 0, 0, 2, 1, 3, 3, 3]






const SHADOW_REACH: = [1.0, 1.1, 1.35, 1.6, 2.0, 2.6, 3.1, 3.1]








































const RENDER_SCALE: = [1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0, 2.0]





var full_res: = false
const PIXEL_BUDGET: = [0.45, 0.7, 1.0, 1.44, 2.0, 3.7, 0.0, 0.0]


const MIN_SCALE: = 0.25



























const MESH_LOD: = [4.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]

















const FAR_PLANTS_ON: = 54.0
const FAR_PLANTS_OFF: = 48.0









const NEAR_TREES_IN: = 16.0
const NEAR_TREES_OUT: = 19.0
const FAR_SHADOW_ON: = 80.0
const FAR_SHADOW_OFF: = 66.0





const FAR_LOD_EPS: = 1e-06










const FAR_SHADOW_ATLAS: = 4096














const SSAO: = [false, false, false, false, false, true, true, true]










const GLOW: = [false, false, false, true, true, true, true, true]











const FILM: = [false, false, false, true, true, true, true, true]









const BOKEH_TAPS: = [0, 12, 16, 20, 24, 28, 32, 32]





const TURN_BLUR_TAPS: = [0, 8, 10, 12, 12, 14, 16, 16]








const WATER_DETAIL: = [0.0, 0.0, 0.45, 0.75, 1.0, 1.0, 1.0, 1.0]








const PIT_DETAIL: = [0.0, 0.0, 1.0, 1.0, 1.0, 1.0, 1.0, 1.0]















const BODY_RIGS: = [3, 3, 6, 9, 12, 16, 20, 24]





const NUKE_WAVE: = [0.25, 0.4, 0.55, 0.75, 1.0, 1.0, 1.0, 1.0]






const DOME_STEPS: = [4, 5, 6, 8, 10, 10, 12, 12]













const FOLIAGE_DETAIL: = [0.35, 0.5, 0.7, 0.85, 1.0, 1.0, 1.0, 1.0]
const FOLIAGE_SHADOW: = [false, false, true, true, true, true, true, true]
const WATER_REFRACT: = [false, false, false, true, true, true, true, true]






const NEAR_TREES: = [false, false, false, false, true, true, true, true]




























const SOLDIER_H: = 1.8


















const POSE_PX_FULL: = 55.0
const POSE_PX_HALF: = 26.0



const KIT_PX: = 30.0



const SHADOW_PX: = 16.0






const LOD_BIAS: = [3.0, 2.2, 1.5, 1.0, 0.6, 0.2, 0.0, 0.0]





















const FX_HOLES: = [6, 10, 18, 32, 56, 96, 128, 128]


const FX_TRACERS: = [12, 16, 28, 48, 72, 96, 96, 96]


const FX_MUZZLES: = [6, 10, 16, 28, 40, 48, 48, 48]


const FX_IMPACTS: = [0.12, 0.2, 0.35, 0.6, 0.85, 1.0, 1.0, 1.0]









const FX_SMOKE: = [0.2, 0.3, 0.5, 0.75, 1.0, 1.0, 1.0, 1.0]










const HALF_FX: = [true, true, true, true, false, false, false, false]

















const FX_CONTACT_SHADOW: = [true, false, true, true, true, true, true, true]















const POSE_SOLVES: = [30, 50, 90, 0, 0, 0, 0, 0]


















const FRAME_POSE_PX: = [INF, INF, INF, 55.0, 30.0, 18.0, 0.0, 0.0]







const FRAME_POSE_US: = [0, 0, 0, 1000, 1500, 3000, 4500, 6000]


static var old_pose_stride: = UserArgs.args.has("--oldposestride")







const ADAPTIVE_SCALE: = [true, true, true, false, false, false, false, false]



const ADAPTIVE_FLOOR: = [0.7, 0.62, 0.72, 1.0, 1.0, 1.0, 1.0, 1.0]







const ANISO: = [1, 3, 3, 3, 3, 3, 4, 4]

















var fps_cap: = 60







var vsync: = true

















var physics_hz: = 60

var preset: int = Preset.MEDIUM

var aa_mode: = -1








var hold_recompile: = false
var _aa_applied: Array = []












static var _filter_applied: = -1
static var old_shadow_apply: = UserArgs.args.has("--oldshadowapply")



static func aa_name(mode: int) -> String:
	if mode < 0 or mode >= AA_NAME.size():
		return AA_AUTO
	return AA_NAME[mode]



static func aa_from_name(n: String) -> int:
	return AA_NAME.find(n)



static func aa_next(mode: int) -> int:
	return -1 if mode + 1 >= AA_NAME.size() else maxi(mode + 1, 0)












static var pipeline_samples_on: = not UserArgs.args.has("--oldpipelinesamples")
const PIPELINE_SAMPLES_KEY: = "rendering/anti_aliasing/quality/msaa_3d"


func _tell_engine_samples(msaa: int) -> void :
	if not pipeline_samples_on or is_compat():
		return
	if int(ProjectSettings.get_setting(PIPELINE_SAMPLES_KEY, 0)) != msaa:
		ProjectSettings.set_setting(PIPELINE_SAMPLES_KEY, msaa)





func aa_label() -> String:
	if is_compat():
		return "OFF (OPENGL)"
	return aa_name(aa_mode)







func aa_settings() -> Array:
	var off: = Viewport.SCREEN_SPACE_AA_DISABLED
	if is_compat():
		return [Viewport.MSAA_DISABLED, off, false]
	match aa_mode:
		Aa.OFF:
			return [Viewport.MSAA_DISABLED, off, false]
		Aa.FXAA:
			return [Viewport.MSAA_DISABLED, Viewport.SCREEN_SPACE_AA_FXAA, false]
		Aa.SMAA:
			return [Viewport.MSAA_DISABLED, Viewport.SCREEN_SPACE_AA_SMAA, false]
		Aa.MSAA_2X:
			return [Viewport.MSAA_2X, off, false]
		Aa.MSAA_4X:
			return [Viewport.MSAA_4X, off, false]
		Aa.TAA:
			return [Viewport.MSAA_DISABLED, off, true]
	return [msaa(), Viewport.SCREEN_SPACE_AA_FXAA if fxaa() else off, false]


func msaa() -> int:
	return MSAA[clampi(preset, 0, LEVELS - 1)]


func shadow_size() -> int:
	return SHADOW_SIZE[clampi(preset, 0, LEVELS - 1)]




var far_atlas: = false




func far_share() -> bool:
	return far_atlas and shadow_size() >= FAR_SHADOW_ATLAS * 2




func sun_atlas() -> int:
	return shadow_size() / 2 if far_share() else shadow_size()


func shadow_filter() -> int:
	return SHADOW_FILTER[clampi(preset, 0, LEVELS - 1)]


func shadow_reach() -> float:
	return SHADOW_REACH[clampi(preset, 0, LEVELS - 1)]


func sun_shadow() -> bool:
	return SUN_SHADOW[clampi(preset, 0, LEVELS - 1)]


func flash_shadow() -> bool:
	return FLASH_SHADOW[clampi(preset, 0, LEVELS - 1)]


func fxaa() -> bool:
	return FXAA[clampi(preset, 0, LEVELS - 1)]


func aniso() -> int:
	return ANISO[clampi(preset, 0, LEVELS - 1)]


func ssao() -> bool:



	return SSAO[clampi(preset, 0, LEVELS - 1)] and not DepthPrepass.off


func film() -> bool:
	return FILM[clampi(preset, 0, LEVELS - 1)]


func bokeh_taps() -> int:
	return BOKEH_TAPS[clampi(preset, 0, LEVELS - 1)]


func turn_blur_taps() -> int:
	return TURN_BLUR_TAPS[clampi(preset, 0, LEVELS - 1)]


func glow() -> bool:
	return GLOW[clampi(preset, 0, LEVELS - 1)]


func water_detail() -> float:
	return WATER_DETAIL[clampi(preset, 0, LEVELS - 1)]


func pit_detail() -> float:
	return PIT_DETAIL[clampi(preset, 0, LEVELS - 1)]


func body_rigs() -> int:
	return BODY_RIGS[clampi(preset, 0, LEVELS - 1)]


func nuke_wave_share() -> float:
	return NUKE_WAVE[clampi(preset, 0, LEVELS - 1)]


func dome_steps() -> int:
	return DOME_STEPS[clampi(preset, 0, LEVELS - 1)]


func foliage_detail() -> float:
	return FOLIAGE_DETAIL[clampi(preset, 0, LEVELS - 1)]


func foliage_shadow() -> bool:
	return FOLIAGE_SHADOW[clampi(preset, 0, LEVELS - 1)]


func water_refract() -> bool:
	return WATER_REFRACT[clampi(preset, 0, LEVELS - 1)]


func near_trees() -> bool:
	return NEAR_TREES[clampi(preset, 0, LEVELS - 1)]




func render_scale(vp: Viewport = null) -> float:
	var p: = clampi(preset, 0, LEVELS - 1)
	var s: float = RENDER_SCALE[p]
	var budget: float = float(PIXEL_BUDGET[p]) * 1000000.0
	if vp != null and budget > 0.0 and not full_res:
		var px: = target_px(vp)
		var n: = float(px.x) * float(px.y)
		if n > 0.0:
			s = minf(s, sqrt(budget / n))
	return clampf(s, MIN_SCALE, 2.0)


func mesh_lod_threshold() -> float:
	var t: float = MESH_LOD[clampi(preset, 0, LEVELS - 1)]




	if t <= 0.0 and (TerrainProps.far_level or far_men() or far_out() or HULL_FAR.on or StoneWalls.far_on or TrenchRuns.far_on):
		return FAR_LOD_EPS
	return t


func lod_bias() -> float:
	return LOD_BIAS[clampi(preset, 0, LEVELS - 1)]


func fx_holes() -> int:
	return FX_HOLES[clampi(preset, 0, LEVELS - 1)]


func fx_tracers() -> int:
	return FX_TRACERS[clampi(preset, 0, LEVELS - 1)]


func fx_muzzles() -> int:
	return FX_MUZZLES[clampi(preset, 0, LEVELS - 1)]


func fx_impacts() -> float:
	return FX_IMPACTS[clampi(preset, 0, LEVELS - 1)]


func fx_smoke() -> float:
	return FX_SMOKE[clampi(preset, 0, LEVELS - 1)]


func contact_shadow() -> bool:
	return FX_CONTACT_SHADOW[clampi(preset, 0, LEVELS - 1)]


func pose_solves() -> int:
	return POSE_SOLVES[clampi(preset, 0, LEVELS - 1)]


func frame_pose_px() -> float:
	return FRAME_POSE_PX[clampi(preset, 0, LEVELS - 1)]


func frame_pose_us() -> int:
	return FRAME_POSE_US[clampi(preset, 0, LEVELS - 1)]


func adaptive_scale() -> bool:
	return ADAPTIVE_SCALE[clampi(preset, 0, LEVELS - 1)] and not full_res


func adaptive_floor() -> float:
	return ADAPTIVE_FLOOR[clampi(preset, 0, LEVELS - 1)]


























func pose_stride(px: float, men: = 0) -> int:
	var b: = lod_bias()
	var floor_stride: = 1
	var cap: = pose_solves()
	if cap > 0 and men > cap:
		floor_stride = mini(int(ceil(float(men) / float(cap))), 4)
	if b <= 0.0 or (preset >= Preset.HIGH and not old_pose_stride):
		return floor_stride
	if px >= POSE_PX_FULL * b:
		return floor_stride
	if px >= POSE_PX_HALF * b:
		return maxi(2, floor_stride)
	return maxi(3, floor_stride)


func kit_visible(px: float) -> bool:
	return px >= KIT_PX * lod_bias()


func casts_shadow(px: float) -> bool:
	return px >= SHADOW_PX * lod_bias()









const FAR_MAN_PX: = 28.0

static var far_man_err_px: float = _far_err_arg()


static func _far_err_arg() -> float:
	for a in UserArgs.args:
		if String(a).begins_with("--farmenerr="):
			return maxf(float(String(a).get_slice("=", 1)), 0.01)
	return 1.0




const FAR_MAN_TOP: = Preset.MEDIUM




func far_men() -> bool:
	return Soldier.far_men_all or (Soldier.far_men_on and preset <= FAR_MAN_TOP)



func far_man_bias() -> float:
	return clampf(mesh_lod_threshold() / far_man_err_px, 1e-09, 1.0)






const FAR_OUT: = preload("res://scripts/units/far_out.gd")

const HULL_FAR: = preload("res://scripts/vehicles/hull_far.gd")


func far_out() -> bool:
	return FAR_OUT.on and not FAR_OUT.held and preset > FAR_MAN_TOP and not Soldier.far_men_all


func label() -> String:
	return PRESET_NAME[clampi(preset, 0, LEVELS - 1)]







func apply(vp: Viewport) -> void :

	Soldier.far_men_live = far_men()

	Soldier.far_out_live = far_out()
	Soldier.far_out_bias = FAR_OUT.BIAS if Soldier.far_out_live else 1.0
	Soldier.far_out_px = FAR_OUT.PX
	if vp != null:



		var aa: = aa_settings()

		if hold_recompile and not _aa_applied.is_empty():
			aa = _aa_applied
		_aa_applied = aa
		vp.msaa_3d = aa[0] as Viewport.MSAA

		_tell_engine_samples(int(aa[0]))





		if not is_compat():
			vp.screen_space_aa = aa[1] as Viewport.ScreenSpaceAA



		if not is_compat() or vp.use_taa:
			vp.use_taa = bool(aa[2])
		vp.anisotropic_filtering_level = aniso() as Viewport.AnisotropicFiltering

		apply_render_scale(vp)
















		vp.mesh_lod_threshold = mesh_lod_threshold()


	RenderingServer.directional_shadow_atlas_set_size(shadow_size(), true)


	var sf: = shadow_filter()
	if old_shadow_apply:
		RenderingServer.directional_soft_shadow_filter_set_quality(
			sf as RenderingServer.ShadowQuality)
		_filter_applied = sf
	else:
		if hold_recompile and _filter_applied >= 0:
			sf = _filter_applied
		if sf != _filter_applied:
			RenderingServer.directional_soft_shadow_filter_set_quality(
				sf as RenderingServer.ShadowQuality)
			_filter_applied = sf







	Engine.max_fps = FramePacer.engine_cap(fps_cap, vsync)




	if DisplayServer.get_name() != "headless":
		var want: = DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED
		if DisplayServer.window_get_vsync_mode() != want:


			WindowKeeper.change_screen( func() -> void : DisplayServer.window_set_vsync_mode(want), "V-Sync")
	Engine.physics_ticks_per_second = maxi(physics_hz, 20)









































func apply_render_scale(vp: Viewport, factor: = 1.0, force: = -1.0) -> void :
	if vp == null:
		return
	if is_compat():




		vp.scaling_3d_scale = 1.0
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR
		return
	var s: = force if force > 0.0 else render_scale(vp) * factor
	s = clampf(s, 0.1, 2.0)
	vp.scaling_3d_scale = s
	if s < 0.999 and not is_compat():
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
	else:
		vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR





























static func direct_gl() -> bool:
	return is_compat()







static func target_px(vp: Viewport) -> Vector2i:
	if vp == null:
		return Vector2i.ZERO
	var r: = vp.get_visible_rect().size
	var k: = vp.get_final_transform().get_scale()
	return Vector2i(roundi(r.x * absf(k.x)), roundi(r.y * absf(k.y)))





static var _compat: = -1










static var _slots_short: = -1


static func slots_short() -> bool:
	if _slots_short < 0:
		_slots_short = 0
		if UserArgs.args.has("--sharedcamo"):
			_slots_short = 1
		elif not UserArgs.args.has("--oldcamoslots") and not is_compat():
			var rd: = RenderingServer.get_rendering_device()
			if rd != null:
				var bytes: = int(rd.limit_get(RenderingDevice.LIMIT_MAX_UNIFORM_BUFFER_SIZE))
				if bytes > 0 and bytes < 1048576:
					_slots_short = 1
	return _slots_short == 1


static func is_compat() -> bool:
	if _compat < 0:
		_compat = 1 if RenderingServer.get_current_rendering_method()\
		== "gl_compatibility" else 0
	return _compat == 1



static func renderer_label() -> String:
	if is_compat():
		return "OpenGL (compatibility)"
	var d: = RenderingServer.get_current_rendering_driver_name()
	match d:
		"vulkan": return "Vulkan"
		"d3d12": return "Direct3D 12"
		"metal": return "Metal"
	return d










static func machine_default() -> int:
	if is_compat():
		return Preset.POTATO
	var vendor: = RenderingServer.get_video_adapter_vendor().to_lower()
	if RenderingServer.get_video_adapter_type()\
	== RenderingDevice.DEVICE_TYPE_INTEGRATED_GPU\
	and not vendor.contains("apple"):
		return Preset.LOW
	return -1









static func suggest(half_extent: float, men: int) -> int:



















	half_extent = minf(half_extent, 260.0)
	if men >= 320 or half_extent >= 420.0:
		return Preset.ULTRA_LOW
	if men >= 240 or half_extent >= 300.0:
		return Preset.LOW
	if men >= 120 or half_extent >= 180.0:
		return Preset.MEDIUM
	if men >= 40 or half_extent >= 100.0:
		return Preset.HIGH
	return Preset.ULTRA







static func tables_ok() -> bool:
	for t: Array in [MSAA, FXAA, SHADOW_SIZE, SUN_SHADOW, FLASH_SHADOW, 
			SHADOW_FILTER, SHADOW_REACH, RENDER_SCALE, PIXEL_BUDGET, MESH_LOD, 
			SSAO, GLOW, FILM, LOD_BIAS, PRESET_NAME, FX_HOLES, FX_TRACERS, 
			FX_MUZZLES, FX_IMPACTS, FX_SMOKE, FX_CONTACT_SHADOW, POSE_SOLVES, 
			FRAME_POSE_PX, FRAME_POSE_US, 
			ADAPTIVE_SCALE, ADAPTIVE_FLOOR, ANISO, WATER_DETAIL, WATER_REFRACT, 
			BOKEH_TAPS, TURN_BLUR_TAPS, PIT_DETAIL, FOLIAGE_DETAIL, FOLIAGE_SHADOW, 
			BODY_RIGS, DOME_STEPS, HALF_FX]:
		if t.size() != LEVELS:
			return false
	return true












static func suggest_physics_hz(men: int) -> int:
	return 30 if men >= 150 else 60
