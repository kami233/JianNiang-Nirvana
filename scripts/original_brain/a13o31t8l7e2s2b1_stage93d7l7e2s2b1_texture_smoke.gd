extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var raw := FileAccess.get_file_as_string(OS.get_environment("JN_O13_T8L7E2S2B1_TEXTURES"))
	var plan: Variant = JSON.parse_string(raw)
	if not plan is Dictionary or plan.size() != 391:
		push_error("93D7L7E2S2B1_PLAN_FAIL")
		quit(2)
		return
	var rows: Dictionary = {}
	var keys: Array = plan.keys()
	keys.sort()
	for key: String in keys:
		var path := "res://" + key
		var tex := ResourceLoader.load(path, "Texture2D", ResourceLoader.CACHE_MODE_IGNORE) as Texture2D
		if tex == null or tex.get_width() != int(plan[key]["width"]) or tex.get_height() != int(plan[key]["height"]):
			push_error("93D7L7E2S2B1_TEXTURE_FAIL " + path)
			quit(2)
			return
		rows[key] = {"width": tex.get_width(), "height": tex.get_height()}
		tex = null
		print("93D7L7E2S2B1_TEXTURE_PASS " + key)
	var output := FileAccess.open(OS.get_environment("JN_O13_T8L7E2S2B1_WITNESS"), FileAccess.WRITE)
	if output == null:
		push_error("93D7L7E2S2B1_WITNESS_FAIL")
		quit(2)
		return
	output.store_string(JSON.stringify(rows))
	output.close()
	print("93D7L7E2S2B1_TEXTURES_PASS count=391")
	quit(0)
