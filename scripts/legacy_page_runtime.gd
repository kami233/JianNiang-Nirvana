extends Control

signal close_requested

var registry: Dictionary = {}
var current_key: String = ""
var rendered_assets: int = 0
var missing_assets: int = 0
var skipped_atlas_frames: int = 0

func configure(cluster_key: String) -> bool:
    current_key = cluster_key
    registry = _load_json("res://legacy_ui/R0_7G_PAGE_CLUSTER_REGISTRY.json")
    var clusters: Variant = registry.get("clusters", {})
    if typeof(clusters) != TYPE_DICTIONARY or not clusters.has(cluster_key):
        push_error("R0.7G page cluster missing: " + cluster_key)
        return false
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    mouse_filter = Control.MOUSE_FILTER_STOP
    _render_cluster(clusters[cluster_key])
    return true

func _load_json(path_value: String) -> Dictionary:
    if not FileAccess.file_exists(path_value):
        return {}
    var f: FileAccess = FileAccess.open(path_value, FileAccess.READ)
    if f == null:
        return {}
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

func _render_cluster(raw_cluster: Variant) -> void:
    if typeof(raw_cluster) != TYPE_DICTIONARY:
        return
    var cluster: Dictionary = raw_cluster
    var dim := ColorRect.new()
    dim.color = Color(0.015, 0.04, 0.06, 0.96)
    dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    dim.mouse_filter = Control.MOUSE_FILTER_STOP
    dim.z_index = -500
    add_child(dim)

    var layers: Variant = cluster.get("layers", [])
    if typeof(layers) == TYPE_ARRAY:
        for layer_path in layers:
            var manifest_path: String = "res://legacy_ui/generated/" + str(layer_path)
            var m: Dictionary = _load_json(manifest_path)
            if not m.is_empty():
                _render_manifest(m)

    _install_runtime_back_button()
    print("R0.7G_PAGE_CLUSTER_RENDER key=%s assets=%d missing=%d atlas_skipped=%d" % [current_key, rendered_assets, missing_assets, skipped_atlas_frames])

func _tex_from_asset(asset_value: String) -> Texture2D:
    if asset_value.is_empty():
        return null
    var rp: String = asset_value
    if rp.begins_with("Res/"):
        rp = rp.substr(4)
    elif not rp.contains("/"):
        skipped_atlas_frames += 1
        return null
    var path_value: String = "res://legacy_res/" + rp
    if not ResourceLoader.exists(path_value):
        missing_assets += 1
        return null
    return load(path_value)

func _node_rect(node: Dictionary, tex: Texture2D) -> Rect2:
    var raw: Variant = node.get("godot_rect", {})
    var rect := Rect2()
    if typeof(raw) == TYPE_DICTIONARY:
        rect = Rect2(float(raw.get("x", 0.0)), float(raw.get("y", 0.0)), float(raw.get("w", 0.0)), float(raw.get("h", 0.0)))
    if rect.size.x > 0.0 and rect.size.y > 0.0:
        return rect
    if tex == null:
        return rect
    var a_raw: Variant = node.get("godot_anchor", {})
    var x_raw: Variant = node.get("anchor", {})
    var point := Vector2.ZERO
    var anchor := Vector2(0.5, 0.5)
    if typeof(a_raw) == TYPE_DICTIONARY:
        point = Vector2(float(a_raw.get("x", 0.0)), float(a_raw.get("y", 0.0)))
    if typeof(x_raw) == TYPE_DICTIONARY:
        anchor = Vector2(float(x_raw.get("x", 0.5)), float(x_raw.get("y", 0.5)))
    var sz: Vector2 = tex.get_size()
    return Rect2(Vector2(point.x - anchor.x * sz.x, point.y - (1.0 - anchor.y) * sz.y), sz)

func _render_manifest(manifest: Dictionary) -> void:
    var arr: Variant = manifest.get("nodes", [])
    if typeof(arr) != TYPE_ARRAY:
        return
    var draw_index: int = 0
    for raw in arr:
        if typeof(raw) != TYPE_DICTIONARY:
            continue
        var node: Dictionary = raw
        if str(node.get("visible", "true")).to_lower() == "false":
            continue
        var asset: String = str(node.get("asset", ""))
        if asset.is_empty():
            continue
        var tex: Texture2D = _tex_from_asset(asset)
        if tex == null:
            continue
        var rect: Rect2 = _node_rect(node, tex)
        if rect.size.x <= 0.0 or rect.size.y <= 0.0:
            continue
        var node_tag: String = str(node.get("tag", ""))
        if node_tag == "Button":
            var b := TextureButton.new()
            b.name = str(node.get("id", "LegacyButton"))
            b.texture_normal = tex
            b.ignore_texture_size = true
            b.stretch_mode = TextureButton.STRETCH_SCALE
            b.position = rect.position
            b.size = rect.size
            b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
            b.tooltip_text = b.name + " · R0.7G translated hardware"
            b.z_index = draw_index
            add_child(b)
        elif node_tag == "Scale9Sprite":
            var n := NinePatchRect.new()
            n.texture = tex
            n.position = rect.position
            n.size = rect.size
            n.mouse_filter = Control.MOUSE_FILTER_IGNORE
            n.z_index = draw_index
            add_child(n)
        else:
            var r := TextureRect.new()
            r.texture = tex
            r.position = rect.position
            r.size = rect.size
            r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            r.stretch_mode = TextureRect.STRETCH_SCALE
            r.mouse_filter = Control.MOUSE_FILTER_IGNORE
            r.z_index = draw_index
            add_child(r)
        draw_index += 1
        rendered_assets += 1

func _install_runtime_back_button() -> void:
    var tex_path: String = "res://legacy_res/UIPlay/btn-back.png"
    var back := TextureButton.new()
    if ResourceLoader.exists(tex_path):
        back.texture_normal = load(tex_path)
    back.ignore_texture_size = true
    back.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
    back.position = Vector2(18.0, 86.0)
    back.size = Vector2(68.0, 76.0)
    back.z_index = 10000
    back.tooltip_text = "返回母港"
    back.pressed.connect(func(): close_requested.emit())
    add_child(back)
