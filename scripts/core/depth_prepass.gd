class_name DepthPrepass
extends RefCounted



































const SETTING: = "rendering/driver/depth_prepass/enable"


static var off: = false





static func wants_off(vendor: String, args: PackedStringArray) -> bool:
	if args.has("--noprepass"):
		return true
	if args.has("--oldprepass"):
		return false
	var v: = vendor.to_lower()
	return v.contains("amd") or v.contains("advanced micro devices") or v.contains("ati technologies")



static func choose() -> void :
	if Quality.is_compat():
		return
	var vendor: = RenderingServer.get_video_adapter_vendor()
	if not wants_off(vendor, UserArgs.args):
		return
	ProjectSettings.set_setting(SETTING, false)
	off = true
	print("[prepass] depth pre-pass off on %s (%s): the colour pass tests depth itself "
		%[RenderingServer.get_video_adapter_name(), vendor]
		+ "(see DepthPrepass); --oldprepass keeps it")
