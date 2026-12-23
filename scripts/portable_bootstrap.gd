extends Node
# Portable zero-config bootstrap for JianNiang-Nirvana (Godot 4.7.2-stable)
# Automatically initializes local user:// save folder & live runtime feature flags on first launch!

func _enter_tree() -> void:
	_ensure_portable_env()

func _ready() -> void:
	_ensure_portable_env()

func _ensure_portable_env() -> void:
	var save_dir_user: String = "user://jn_nirvana_save"
	DirAccess.make_dir_recursive_absolute(save_dir_user)
	var save_dir_abs: String = ProjectSettings.globalize_path(save_dir_user).trim_suffix("/")
	var proj_dir_abs: String = ProjectSettings.globalize_path("res://").trim_suffix("/")

	var mp: String = "res://starter_save/portable_env_manifest.json"
	if not FileAccess.file_exists(mp): return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(mp))
	if not (parsed is Dictionary): return

	for fn in parsed.get("starter_files", []):
		var dst_p: String = save_dir_user.path_join(str(fn))
		if not FileAccess.file_exists(dst_p):
			DirAccess.make_dir_recursive_absolute(dst_p.get_base_dir())
			var src_p: String = "res://starter_save/".path_join(str(fn))
			if FileAccess.file_exists(src_p):
				var bytes: PackedByteArray = FileAccess.get_file_as_bytes(src_p)
				var fw: FileAccess = FileAccess.open(dst_p, FileAccess.WRITE)
				if fw != null: fw.store_buffer(bytes); fw.close()

	if OS.get_environment("JN_MAINLINE_R4_GM").is_empty():
		var flags: Dictionary = parsed.get("flags", {})
		for k in flags.keys():
			var v: String = str(flags[k]).replace("<SAVE_DIR>", save_dir_abs).replace("<PROJ_DIR>", proj_dir_abs)
			OS.set_environment(str(k), v)
		OS.set_environment("JN_O13_STAGE93D6M_NOW", str(int(Time.get_unix_time_from_system())))
