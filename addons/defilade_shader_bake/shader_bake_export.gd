@tool
extends EditorExportPlugin
























const SOURCE: = "res://_source/shader_bake/current"
const TARGET: = "res://.godot/shader_cache/"


func _get_name() -> String:
	return "DefiladeShaderBake"


func _export_begin(_features: PackedStringArray, _is_debug: bool, _path: String, _flags: int) -> void :
	if OS.get_environment("DEFILADE_NO_SHADER_BAKE") == "1":
		print("[shaderbake] off (DEFILADE_NO_SHADER_BAKE=1): no baked shaders in this pack")
		return
	var root: = ProjectSettings.globalize_path(SOURCE)
	if not DirAccess.dir_exists_absolute(root):
		print("[shaderbake] no %s: no baked shaders in this pack" % SOURCE)
		return
	var want: = String(Engine.get_version_info().get("hash", ""))
	var commit_file: = root.path_join("COMMIT")
	var have: = FileAccess.get_file_as_string(commit_file).strip_edges() if FileAccess.file_exists(commit_file) else ""
	if have == "" or have != want:
		print("[shaderbake] the baked shaders are for engine commit '%s', this export's is '%s': none added" % [have, want])
		return
	var count: = 0
	var bytes: = 0
	var by_api: = {}
	var stack: Array[String] = [""]
	while not stack.is_empty():
		var rel: String = stack.pop_back()
		var dir: = root.path_join(rel) if rel != "" else root
		for sub in DirAccess.get_directories_at(dir):
			stack.push_back(rel.path_join(sub) if rel != "" else sub)
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".cache"):
				continue
			var data: = FileAccess.get_file_as_bytes(dir.path_join(f))
			if data.is_empty():
				continue
			add_file(TARGET + (rel.path_join(f) if rel != "" else f), data, false)
			count += 1
			bytes += data.size()
			var api: = f.trim_suffix(".cache").get_extension()
			by_api[api] = int(by_api.get(api, 0)) + 1
	var parts: = PackedStringArray()
	for k: String in by_api:
		parts.append("%s %d" % [k, int(by_api[k])])
	print("[shaderbake] %d baked shader files (%s), %.1f MB, added to the pack at %s" % [
		count, ", ".join(parts), bytes / 1048576.0, TARGET])
