extends SceneTree

func _fail(msg: String, code: int) -> void:
    push_error("R0.7G_SMOKE_FAIL: " + msg)
    quit(code)

func _load_json(path_value: String) -> Dictionary:
    if not FileAccess.file_exists(path_value):
        return {}
    var f: FileAccess = FileAccess.open(path_value, FileAccess.READ)
    if f == null:
        return {}
    var v: Variant = JSON.parse_string(f.get_as_text())
    return v if typeof(v) == TYPE_DICTIONARY else {}

func _has_frame(atlas: Dictionary, wanted: String) -> bool:
    var frames: Variant = atlas.get("frames", {})
    if typeof(frames) != TYPE_DICTIONARY:
        return false
    for key in frames.keys():
        if str(key).trim_suffix(".png") == wanted:
            return true
    return false

func _initialize() -> void:
    var registry := _load_json("res://legacy_ui/R0_7G_PAGE_CLUSTER_REGISTRY.json")
    var clusters: Variant = registry.get("clusters", {})
    if typeof(clusters) != TYPE_DICTIONARY or clusters.size() != 7:
        _fail("page cluster registry must contain 7 clusters", 61)
        return

    for key in ["shipgirl", "formation", "mail", "guild", "stage", "fight", "result"]:
        if not clusters.has(key):
            _fail("missing cluster " + key, 62)
            return
        var c: Dictionary = clusters[key]
        var layers: Variant = c.get("layers", [])
        if typeof(layers) != TYPE_ARRAY or layers.is_empty():
            _fail("cluster has no manifest layers: " + key, 63)
            return
        for layer in layers:
            if not FileAccess.file_exists("res://legacy_ui/generated/" + str(layer)):
                _fail("manifest missing: " + str(layer), 64)
                return

    var second := _load_json("res://legacy_ui/timelines/TLWanjiaxinxi_A_shijian02.json")
    var hour := _load_json("res://legacy_ui/timelines/TLWanjiaxinxi_A_shijian01_loop.json")
    var atlas := _load_json("res://legacy_ui/timelines/Wanjiaxinxi_A.atlas.json")
    if second.is_empty() or hour.is_empty() or atlas.is_empty():
        _fail("timeline runtime spec missing", 65)
        return

    var nodes: Variant = second.get("nodes", {})
    if typeof(nodes) != TYPE_DICTIONARY:
        _fail("timeline node dictionary missing", 66)
        return
    for node_id in ["idWanjiaxinxi_A_shijian_zi01", "idWanjiaxinxi_A_shijian_zi04"]:
        if not nodes.has(node_id):
            _fail("flip node missing: " + node_id, 67)
            return

    var zi01: Dictionary = nodes["idWanjiaxinxi_A_shijian_zi01"]
    var tracks: Variant = zi01.get("tracks", {})
    if typeof(tracks) != TYPE_DICTIONARY:
        _fail("flip tracks missing", 68)
        return
    for prop in ["NodeOpacity", "NodeRotationX", "NodeScaleY"]:
        if not tracks.has(prop):
            _fail("required track missing: " + prop, 69)
            return

    for frame_name in ["Wanjiaxinxi_A_shijian_zhezhao", "Wanjiaxinxi_A_shijian_di01", "Wanjiaxinxi_A_shijian_di02"]:
        if not _has_frame(atlas, frame_name):
            _fail("atlas frame missing: " + frame_name, 70)
            return

    if not ResourceLoader.exists("res://scripts/legacy_timeline_runtime.gd"):
        _fail("timeline runtime script missing", 71)
        return
    if not ResourceLoader.exists("res://scripts/legacy_page_runtime.gd"):
        _fail("page runtime script missing", 72)
        return

    print("R0.7G_SMOKE_PASS")
    print("clusters=7 timeline_fps=", second.get("fps", 0), " atlas_frames=", atlas.get("frame_count", 0))
    print("semantics=ClippingNode+NodeOpacity+NodeRotationX+NodeScaleY+AtlasTexture")
    quit(0)
