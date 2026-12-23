extends Control
# R0.10A7Q - XML-driven component materialization, never status fabrication.
# Spatial equivalence to CCLReader is still independently visual-gated.

const SPEC = "res://legacy_ui/a7q_inheritance.json"
var created_nodes: int = 0
var created_textures: int = 0
var missing_texture_assets: Array[String] = []
var unresolved_geometry: Array[Dictionary] = []
var source_ids: Dictionary = {}
var component_name: String = ""
var source_expected: int = 0
var root_source_uid: String = ""

func _read_json(path_value: String) -> Dictionary:
    if not FileAccess.file_exists(path_value):
        push_error("A7Q source manifest missing: " + path_value)
        return {}
    var f := FileAccess.open(path_value, FileAccess.READ)
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

func _expr(text_value: Variant, base: float) -> float:
    var s: String = str(text_value).replace(" ", "")
    if s.is_empty():
        return 0.0
    var result := 0.0
    var re := RegEx.new()
    if re.compile("([+-]?)([0-9]+(?:\\.[0-9]+)?)(%)?") != OK:
        return NAN
    var last := 0
    for m in re.search_all(s):
        if m.get_start() != last:
            return NAN
        var val: float = float(m.get_string(2))
        if m.get_string(3) == "%":
            val *= base / 100.0
        result += -val if m.get_string(1) == "-" else val
        last = m.get_end()
    return result if last == s.length() else NAN

func _attrs(rec: Dictionary, key: String) -> Dictionary:
    var props: Variant = rec.get("props", {})
    if typeof(props) != TYPE_DICTIONARY:
        return {}
    var v: Variant = props.get(key, {})
    return v if typeof(v) == TYPE_DICTIONARY else {}

func _tex_file(rec: Dictionary) -> String:
    for tag in ["Frame", "Normal", "Selected", "Active", "Disable"]:
        var v: Dictionary = _attrs(rec, tag)
        for field in ["file", "norFile", "selFile", "disFile"]:
            var path_value: String = str(v.get(field, ""))
            if path_value.begins_with("Res/"):
                return path_value
    var a: Dictionary = rec.get("attributes", {})
    for field in ["norFile", "file"]:
        var path_value: String = str(a.get(field, ""))
        if path_value.begins_with("Res/"):
            return path_value
    return ""

func _texture(path_value: String) -> Texture2D:
    if path_value.is_empty():
        return null
    var uri: String = "res://legacy_res/" + path_value.trim_prefix("Res/")
    if not ResourceLoader.exists(uri):
        missing_texture_assets.append(path_value)
        return null
    return load(uri) as Texture2D

func _size(rec: Dictionary, texture: Texture2D, parent_size: Vector2) -> Vector2:
    var content: Dictionary = _attrs(rec, "Content")
    if content.is_empty():
        content = _attrs(rec, "PreSize")
    if not content.is_empty():
        var x: float = _expr(content.get("w", "0"), parent_size.x)
        var y: float = _expr(content.get("h", "0"), parent_size.y)
        if is_finite(x) and is_finite(y):
            return Vector2(x, y)
    if texture != null:
        return texture.get_size()
    return Vector2.ZERO

func _reference_point(relative: String, parent_size: Vector2) -> Vector2:
    match relative:
        "LeftTop": return Vector2(0, 0)
        "Top": return Vector2(parent_size.x / 2, 0)
        "RightTop": return Vector2(parent_size.x, 0)
        "Left": return Vector2(0, parent_size.y / 2)
        "Center": return parent_size / 2
        "Right": return Vector2(parent_size.x, parent_size.y / 2)
        "LeftBottom": return Vector2(0, parent_size.y)
        "Bottom": return Vector2(parent_size.x / 2, parent_size.y)
        "RightBottom": return parent_size
    return Vector2(0, parent_size.y)

func _build_node(rec: Dictionary, owner: Control) -> Control:
    var uid: String = str(rec.get("uid", ""))
    var kind: String = str(rec.get("tag", ""))
    if kind in ["ParticleSystem", "ClippingNode", "ScrollView", "ProgressTimer", "EditBox", "TableView"]:
        unresolved_geometry.append({"uid": uid, "problem": "CCLReader component semantics require a dedicated runtime", "tag":kind})
    var props_pos: Dictionary = _attrs(rec, "Pos")
    var anc: Dictionary = _attrs(rec, "Anchor")
    var file_value: String = _tex_file(rec)
    var tex: Texture2D = _texture(file_value)
    var n := Control.new()
    n.name = "Q_" + uid
    n.mouse_filter = Control.MOUSE_FILTER_IGNORE
    n.visible = str((rec.get("attributes", {}) as Dictionary).get("visible", "true")).to_lower() != "false"
    n.z_index = clampi(int((rec.get("attributes", {}) as Dictionary).get("zOrder", 0)), -3000, 3000)
    var w: Vector2 = _size(rec, tex, owner.size)
    n.size = w
    var default_anchor: float = 0.0 if str(rec.get("tag", "")) in ["Node", "Layer", "Menu", "ScrollView"] else 0.5
    var anchor := Vector2(float(anc.get("x", default_anchor)), float(anc.get("y", default_anchor)))
    var rp: Vector2 = _reference_point(str(props_pos.get("relative", "LeftBottom")), owner.size)
    var offset := Vector2(_expr(props_pos.get("x", 0), owner.size.x), _expr(props_pos.get("y", 0), owner.size.y))
    if not is_finite(offset.x) or not is_finite(offset.y):
        unresolved_geometry.append({"uid": uid, "problem": "unsupported position expression"})
        offset = Vector2.ZERO
    n.position = rp + Vector2(offset.x, -offset.y) - Vector2(anchor.x * w.x, (1.0 - anchor.y) * w.y)
    var sc: Dictionary = _attrs(rec, "Scale")
    n.scale = Vector2(float(sc.get("x", 1)), float(sc.get("y", 1)))
    var rot: Dictionary = _attrs(rec, "Rotation")
    var rx: float = float(rot.get("x", 0))
    var ry: float = float(rot.get("y", 0))
    if absf(rx - ry) < 0.0001:
        n.rotation_degrees = rx
    elif rx != 0.0 or ry != 0.0:
        # Source contains a nonplanar rotation that Control cannot reproduce exactly.
        unresolved_geometry.append({"uid": uid, "problem": "nonplanar source rotation", "x": rx, "y": ry})
    var raw_id: String = str(rec.get("id", ""))
    n.set_meta("source_uid", uid)
    n.set_meta("source_id", raw_id)
    n.set_meta("source_model", str(rec.get("source_model", "")))
    n.set_meta("source_tag", str(rec.get("tag", "")))
    n.set_meta("source_parent_uid", str(rec.get("parent_uid", "")))
    owner.add_child(n)
    if tex != null:
        var image := TextureRect.new()
        image.name = "SourceTexture"
        image.texture = tex
        image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        image.stretch_mode = TextureRect.STRETCH_KEEP
        image.size = tex.get_size()
        image.mouse_filter = Control.MOUSE_FILTER_IGNORE
        n.add_child(image)
        created_textures += 1
    if raw_id != "":
        source_ids[raw_id] = n
    created_nodes += 1
    return n

func configure(key: String) -> bool:
    component_name = key
    var parsed: Dictionary = _read_json(SPEC)
    var models: Variant = parsed.get("models", {})
    if typeof(models) != TYPE_DICTIONARY or not models.has(key):
        push_error("A7Q missing source component: " + key)
        return false
    var model: Dictionary = models[key]
    var arr: Variant = model.get("nodes", [])
    if typeof(arr) != TYPE_ARRAY or arr.is_empty():
        push_error("A7Q source component empty: " + key)
        return false
    source_expected = arr.size()
    root_source_uid = str(model.get("root_uid", ""))
    var owners: Dictionary = {}
    # Treat prefab root at existing source slot center, not in a new artificial
    # 110x110 box. Inherited root geometry carries source anchor/size.
    for entry in arr:
        var rec: Dictionary = entry
        var uid: String = str(rec.get("uid", ""))
        var parent_raw: Variant = rec.get("parent_uid", null)
        var p: Control = self if parent_raw == null else owners.get(str(parent_raw), null)
        if p == null:
            push_error("A7Q prefab parent missing: " + uid)
            return false
        owners[uid] = _build_node(rec, p)
    print("A7Q_COMPONENT_BUILT key=", key, " nodes=", created_nodes, " images=", created_textures)
    return created_nodes == source_expected

func evidence() -> Dictionary:
    return {"model": component_name, "expected": source_expected,
            "constructed": created_nodes, "source_ids": source_ids.keys(),
            "texture_count": created_textures,
            "missing_textures": missing_texture_assets,
            "unresolved_geometry": unresolved_geometry,
            "full_source_root": root_source_uid,
            "visual_parity_certified": false}
