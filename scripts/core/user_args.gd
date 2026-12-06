class_name UserArgs
extends RefCounted





















static var args: PackedStringArray = _read()



static func sealed() -> bool:
	if OS.has_feature("devflags"):
		return false
	return OS.has_feature("template") or OS.has_feature("tester")




const GROUPS: = {

	"--nonetadjust": ["--oldnetsides", "--nonetfire", "--nonetoutline", "--nonetcatch", 
		"--nonethide", "--oldnetburst", "--oldnetsort"], 



	"--nofreezefixes": ["--nobloodwarm", "--oldbackdropround", "--oldshadowapply"], 
}


static func _read() -> PackedStringArray:
	if sealed():
		return PackedStringArray()
	var a: = OS.get_cmdline_user_args()
	for group: String in GROUPS:
		if a.has(group):
			for f: String in GROUPS[group]:
				if not a.has(f):
					a.append(f)
	return a
