extends Control

# R0.7G3 — perspective flap-clock final runtime.
# Scope is intentionally narrow: PlayerInfo clock only.  Page routing remains
# the known-good R0.7F/R0.7G1 routing.
#
# Unlike R0.7G1, this renderer consumes ALL clock mechanics that already exist
# in the compiled XML JSON:
#   * zi01 / zi02 / zi03 / zi04 digit layers
#   * anonymous di01 / di02 flap sprites
#   * Wanjiaxinxi_A_shijian_zhezhao clipping stencils
#   * Opacity / RotationX / ScaleX / ScaleY / PosY tracks
#   * native AM/PM nodes from shijian01_loop

const FONT_Y_COCOS: float = -4.0
const DIGIT_BOX_W: float = 96.0
const DIGIT_BOX_H: float = 56.0
const SETTLE_FRAME: float = 11.0
const PERSPECTIVE_SHADER_PATH: String = "res://scripts/flap_perspective.gdshader"
const PERSPECTIVE_FOCAL: float = 320.0

var manifest: Dictionary = {}
var atlas_spec: Dictionary = {}
var timeline_second: Dictionary = {}
var timeline_minute: Dictionary = {}
var timeline_hour: Dictionary = {}
var atlas_texture: Texture2D
var clock_font: Font
var slots: Dictionary = {}
var last_hour: String = ""
var last_minute: String = ""
var last_second: String = ""
var last_ampm: String = ""
var tick_timer: Timer
var perspective_shader: Shader

func configure(playerinfo_manifest: Dictionary) -> bool:
    # Keep the entire native clock above PlayerInfo's translated background.
    z_index = 422
    manifest = playerinfo_manifest
    atlas_spec = _load_json("res://legacy_ui/timelines/Wanjiaxinxi_A.atlas.json")
    timeline_second = _load_json("res://legacy_ui/timelines/TLWanjiaxinxi_A_shijian02.json")
    timeline_minute = _load_json("res://legacy_ui/timelines/TLWanjiaxinxi_A_shijian02_loop.json")
    timeline_hour = _load_json("res://legacy_ui/timelines/TLWanjiaxinxi_A_shijian01_loop.json")
    if manifest.is_empty() or timeline_second.is_empty() or timeline_minute.is_empty() or timeline_hour.is_empty():
        push_error("R0.7G3 clock runtime: manifest/timeline missing")
        return false

    if ResourceLoader.exists("res://legacy_res/UIFont/shijian40hao.fnt"):
        clock_font = load("res://legacy_res/UIFont/shijian40hao.fnt")
    if ResourceLoader.exists(PERSPECTIVE_SHADER_PATH):
        perspective_shader = load(PERSPECTIVE_SHADER_PATH)
    if perspective_shader == null:
        push_error("R0.7G3 clock runtime: perspective shader missing")
        return false

    var atlas_path: String = "res://legacy_res/Animation/" + str(atlas_spec.get("texture_file", "Wanjiaxinxi_A.png"))
    if ResourceLoader.exists(atlas_path):
        atlas_texture = load(atlas_path)
    if atlas_texture == null:
        push_error("R0.7G3 clock runtime: Wanjiaxinxi_A atlas texture missing")
        return false

    mouse_filter = Control.MOUSE_FILTER_IGNORE
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    _build_operator()
    _build_slots()
    if slots.size() != 3:
        push_error("R0.7G3 clock runtime: slot construction failed")
        return false
    _sync_clock(true)

    tick_timer = Timer.new()
    tick_timer.wait_time = 1.0
    tick_timer.autostart = true
    tick_timer.timeout.connect(func(): _sync_clock(false))
    add_child(tick_timer)
    set_process(true)
    print("R0.7G3_PERSPECTIVE_FLAP_CLOCK_READY digits=4 flap_panels=2 alpha_stencils=2 ampm=native projection=perspective")
    return true

func _load_json(path_value: String) -> Dictionary:
    if not FileAccess.file_exists(path_value):
        return {}
    var f: FileAccess = FileAccess.open(path_value, FileAccess.READ)
    if f == null:
        return {}
    var parsed: Variant = JSON.parse_string(f.get_as_text())
    return parsed if typeof(parsed) == TYPE_DICTIONARY else {}

func _manifest_node(node_id: String) -> Dictionary:
    var arr: Variant = manifest.get("nodes", [])
    if typeof(arr) != TYPE_ARRAY:
        return {}
    for raw in arr:
        if typeof(raw) == TYPE_DICTIONARY and str(raw.get("id", "")) == node_id:
            return raw
    return {}

func _anchor_of(node_id: String) -> Vector2:
    var node: Dictionary = _manifest_node(node_id)
    var a: Variant = node.get("godot_anchor", {})
    if typeof(a) != TYPE_DICTIONARY:
        return Vector2.ZERO
    return Vector2(float(a.get("x", 0.0)), float(a.get("y", 0.0)))

func _rect_of(node_id: String) -> Rect2:
    var node: Dictionary = _manifest_node(node_id)
    var r: Variant = node.get("godot_rect", {})
    if typeof(r) != TYPE_DICTIONARY:
        return Rect2()
    return Rect2(float(r.get("x", 0.0)), float(r.get("y", 0.0)), float(r.get("w", 0.0)), float(r.get("h", 0.0)))

func _build_operator() -> void:
    if not ResourceLoader.exists("res://legacy_res/UIPlay/PlayerInfo/time_operate.png"):
        return
    var rect: Rect2 = _rect_of("idTimeOperate")
    var op := TextureRect.new()
    op.name = "NativeTimeOperate"
    op.texture = load("res://legacy_res/UIPlay/PlayerInfo/time_operate.png")
    op.position = rect.position
    op.size = rect.size
    op.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    op.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    op.mouse_filter = Control.MOUSE_FILTER_IGNORE
    op.z_index = 2
    add_child(op)

func _find_frame(name_value: String) -> Dictionary:
    var frames: Variant = atlas_spec.get("frames", {})
    if typeof(frames) != TYPE_DICTIONARY:
        return {}
    var wanted: String = name_value.trim_suffix(".png")
    for key in frames.keys():
        var k: String = str(key)
        if k.trim_suffix(".png") == wanted:
            var v: Variant = frames[key]
            return v if typeof(v) == TYPE_DICTIONARY else {}
    return {}

func _atlas_frame(name_value: String) -> Texture2D:
    if atlas_texture == null:
        return null
    var rec: Dictionary = _find_frame(name_value)
    if rec.is_empty():
        return null
    var r: Dictionary = rec.get("rect", {})
    var at := AtlasTexture.new()
    at.atlas = atlas_texture
    at.region = Rect2(float(r.get("x", 0.0)), float(r.get("y", 0.0)), float(r.get("w", 0.0)), float(r.get("h", 0.0)))
    return at

func _timeline_node(timeline: Dictionary, node_id: String) -> Dictionary:
    var nodes: Variant = timeline.get("nodes", {})
    if typeof(nodes) != TYPE_DICTIONARY:
        return {}
    var v: Variant = nodes.get(node_id, {})
    return v if typeof(v) == TYPE_DICTIONARY else {}

func _anon_sprites(timeline: Dictionary) -> Array:
    var arr: Variant = timeline.get("anonymous_sprites", [])
    return arr if typeof(arr) == TYPE_ARRAY else []

func _rec_frame_name(rec: Dictionary) -> String:
    var fr: Variant = rec.get("frame", {})
    if typeof(fr) != TYPE_DICTIONARY:
        return ""
    return str(fr.get("file", ""))

func _rec_clip_ids(rec: Dictionary) -> Array:
    var raw: Variant = rec.get("clip_ids", [])
    return raw if typeof(raw) == TYPE_ARRAY else []

func _find_anon(timeline: Dictionary, frame_name: String, clip_id: String, require_tracks: bool) -> Dictionary:
    for raw in _anon_sprites(timeline):
        if typeof(raw) != TYPE_DICTIONARY:
            continue
        var rec: Dictionary = raw
        if _rec_frame_name(rec).trim_suffix(".png") != frame_name.trim_suffix(".png"):
            continue
        var clips: Array = _rec_clip_ids(rec)
        if clip_id.is_empty():
            if not clips.is_empty():
                continue
        elif not clips.has(clip_id):
            continue
        var tracks: Variant = rec.get("tracks", {})
        var has_tracks: bool = typeof(tracks) == TYPE_DICTIONARY and not (tracks as Dictionary).is_empty()
        if require_tracks != has_tracks:
            continue
        return rec
    return {}

func _godot_pos_from_rec(rec: Dictionary) -> Vector2:
    var p: Variant = rec.get("pos", {})
    if typeof(p) != TYPE_DICTIONARY:
        return Vector2.ZERO
    # Cocos Y grows upward; Godot UI Y grows downward.
    return Vector2(float(p.get("x", 0.0)), -float(p.get("y", 0.0)))

func _make_mask_root(slot_root: Node2D, timeline: Dictionary, clip_id: String, group_z: int) -> Dictionary:
    var mask_rec: Dictionary = _find_anon(timeline, "Wanjiaxinxi_A_shijian_zhezhao", clip_id, false)
    var mask_tex: Texture2D = _atlas_frame("Wanjiaxinxi_A_shijian_zhezhao")
    if mask_rec.is_empty() or mask_tex == null:
        return {}
    var mask := Sprite2D.new()
    mask.name = "Stencil_" + clip_id
    mask.texture = mask_tex
    mask.centered = true
    mask.position = _godot_pos_from_rec(mask_rec)
    mask.z_index = group_z
    # Godot 4 CanvasItem child clipping uses the parent's rendered alpha as the
    # stencil. ONLY means the stencil texture itself is not drawn, matching the
    # Cocos ClippingNode behavior closely.
    mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
    slot_root.add_child(mask)
    return {"node": mask, "origin": mask.position, "record": mask_rec}

func _make_perspective_material(pivot: Vector2) -> ShaderMaterial:
    var mat := ShaderMaterial.new()
    mat.shader = perspective_shader
    mat.set_shader_parameter("angle_deg", 0.0)
    mat.set_shader_parameter("pivot", pivot)
    mat.set_shader_parameter("focal_length", PERSPECTIVE_FOCAL)
    return mat

func _set_perspective_angle(item: CanvasItem, angle_deg: float) -> void:
    if item == null:
        return
    if item.material is ShaderMaterial:
        var mat := item.material as ShaderMaterial
        if mat.shader == perspective_shader:
            mat.set_shader_parameter("angle_deg", angle_deg)
    if item is Node:
        var digit := (item as Node).get_node_or_null("Digit")
        if digit is CanvasItem:
            var ci := digit as CanvasItem
            if ci.material is ShaderMaterial:
                var dmat := ci.material as ShaderMaterial
                if dmat.shader == perspective_shader:
                    dmat.set_shader_parameter("angle_deg", angle_deg)

func _make_atlas_sprite(parent: Node, rec: Dictionary, local_origin: Vector2, local_z: int) -> Sprite2D:
    var tex: Texture2D = _atlas_frame(_rec_frame_name(rec))
    if tex == null:
        return null
    var sp := Sprite2D.new()
    sp.texture = tex
    sp.centered = true
    sp.z_index = local_z
    sp.material = _make_perspective_material(Vector2.ZERO)
    parent.add_child(sp)
    _apply_record(sp, rec, 0.0, local_origin)
    return sp

func _make_digit(parent: Node, rec: Dictionary, local_origin: Vector2, local_z: int) -> Node2D:
    var holder := Node2D.new()
    holder.z_index = local_z
    parent.add_child(holder)
    var label := Label.new()
    label.name = "Digit"
    label.text = "00"
    label.position = Vector2(-DIGIT_BOX_W * 0.5, -DIGIT_BOX_H * 0.5 - FONT_Y_COCOS)
    label.size = Vector2(DIGIT_BOX_W, DIGIT_BOX_H)
    label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    if clock_font != null:
        label.add_theme_font_override("font", clock_font)
    label.add_theme_font_size_override("font_size", 40)
    label.mouse_filter = Control.MOUSE_FILTER_IGNORE
    label.material = _make_perspective_material(Vector2(DIGIT_BOX_W * 0.5, DIGIT_BOX_H * 0.5))
    holder.add_child(label)
    _apply_record(holder, rec, 0.0, local_origin)
    return holder

func _make_external_sprite(parent: Node, rec: Dictionary, tex: Texture2D, local_origin: Vector2, local_z: int) -> Sprite2D:
    if tex == null or rec.is_empty():
        return null
    var sp := Sprite2D.new()
    sp.texture = tex
    sp.centered = true
    sp.z_index = local_z
    sp.material = _make_perspective_material(Vector2.ZERO)
    parent.add_child(sp)
    _apply_record(sp, rec, 0.0, local_origin)
    return sp

func _build_slots() -> void:
    slots["hour"] = _create_slot("hour", "idContioner_hour", timeline_hour, "Wanjiaxinxi_A_shijian_di01", true)
    slots["minute"] = _create_slot("minute", "idContioner_min", timeline_minute, "Wanjiaxinxi_A_shijian_di02", false)
    slots["second"] = _create_slot("second", "idContioner_sec", timeline_second, "Wanjiaxinxi_A_shijian_di02", false)

func _create_slot(slot_name: String, container_id: String, timeline: Dictionary, bg_name: String, is_hour: bool) -> Dictionary:
    var root := Node2D.new()
    root.name = "NativeFlipSlot_" + slot_name
    root.position = _anchor_of(container_id)
    root.z_index = 10
    add_child(root)

    # Native XML has one always-visible base card outside both ClippingNodes.
    var base_rec: Dictionary = _find_anon(timeline, bg_name, "", false)
    var base_panel: Sprite2D = _make_atlas_sprite(root, base_rec, Vector2.ZERO, 0)

    # Cocos XML uses idAutoClippingNode_1 for the screen-top half and
    # idAutoClippingNode_0 for the screen-bottom half (Y is inverted in Godot).
    var top_mask: Dictionary = _make_mask_root(root, timeline, "idAutoClippingNode_1", 4)
    var bottom_mask: Dictionary = _make_mask_root(root, timeline, "idAutoClippingNode_0", 8)
    if top_mask.is_empty() or bottom_mask.is_empty():
        push_error("R0.7G3: native stencil missing for " + slot_name)
        return {}

    var top_node: Sprite2D = top_mask["node"]
    var bottom_node: Sprite2D = bottom_mask["node"]
    var top_origin: Vector2 = top_mask["origin"]
    var bottom_origin: Vector2 = bottom_mask["origin"]

    var rec_zi01: Dictionary = _timeline_node(timeline, "idWanjiaxinxi_A_shijian_zi01")
    var rec_zi02: Dictionary = _timeline_node(timeline, "idWanjiaxinxi_A_shijian_zi02")
    var rec_zi03: Dictionary = _timeline_node(timeline, "idWanjiaxinxi_A_shijian_zi03")
    var rec_zi04: Dictionary = _timeline_node(timeline, "idWanjiaxinxi_A_shijian_zi04")

    # top half: zi03(new static) < old flap panel < zi01(old animated)
    var new_top: Node2D = _make_digit(top_node, rec_zi03, top_origin, 1)
    var flap_out_rec: Dictionary = _find_anon(timeline, bg_name, "idAutoClippingNode_1", true)
    var flap_out: Sprite2D = _make_atlas_sprite(top_node, flap_out_rec, top_origin, 2)
    var old_top: Node2D = _make_digit(top_node, rec_zi01, top_origin, 3)

    # bottom half: zi02(old static) < incoming flap panel < zi04(new animated)
    var old_bottom: Node2D = _make_digit(bottom_node, rec_zi02, bottom_origin, 1)
    var flap_in_rec: Dictionary = _find_anon(timeline, bg_name, "idAutoClippingNode_0", true)
    var flap_in: Sprite2D = _make_atlas_sprite(bottom_node, flap_in_rec, bottom_origin, 2)
    var new_bottom: Node2D = _make_digit(bottom_node, rec_zi04, bottom_origin, 3)

    var slot: Dictionary = {
        "name": slot_name,
        "timeline": timeline,
        "root": root,
        "base_panel": base_panel,
        "top_mask": top_node,
        "bottom_mask": bottom_node,
        "top_origin": top_origin,
        "bottom_origin": bottom_origin,
        "rec_zi01": rec_zi01,
        "rec_zi02": rec_zi02,
        "rec_zi03": rec_zi03,
        "rec_zi04": rec_zi04,
        "old_top": old_top,
        "old_bottom": old_bottom,
        "new_top": new_top,
        "new_bottom": new_bottom,
        "flap_out": flap_out,
        "flap_in": flap_in,
        "flap_out_rec": flap_out_rec,
        "flap_in_rec": flap_in_rec,
        "old": "00",
        "new": "00",
        "animating": false,
        "start_ms": 0,
        "is_hour": is_hour,
        "ampm_value": "",
    }
    if is_hour:
        _attach_ampm_nodes(slot)
    return slot

func _load_optional_texture(path_value: String) -> Texture2D:
    if ResourceLoader.exists(path_value):
        return load(path_value)
    return null

func _attach_ampm_nodes(slot: Dictionary) -> void:
    var timeline: Dictionary = slot["timeline"]
    var top_node: Sprite2D = slot["top_mask"]
    var bottom_node: Sprite2D = slot["bottom_mask"]
    var top_origin: Vector2 = slot["top_origin"]
    var bottom_origin: Vector2 = slot["bottom_origin"]
    var am_tex: Texture2D = _load_optional_texture("res://legacy_res/UIPlay/PlayerInfo/am.png")
    var pm_tex: Texture2D = _load_optional_texture("res://legacy_res/UIPlay/PlayerInfo/pm.png")

    var rec_am01: Dictionary = _timeline_node(timeline, "idWanjiaxinxi_A_shijian_AM01")
    var rec_am02: Dictionary = _timeline_node(timeline, "idWanjiaxinxi_A_shijian_AM02")
    var rec_pm01: Dictionary = _timeline_node(timeline, "idWanjiaxinxi_A_shijian_PM01")
    var rec_pm02: Dictionary = _timeline_node(timeline, "idWanjiaxinxi_A_shijian_PM02")

    # Native XML places AM nodes inside top stencil and PM nodes inside bottom stencil.
    slot["am_static"] = _make_external_sprite(top_node, rec_am01, am_tex, top_origin, 4)
    slot["am_anim"] = _make_external_sprite(top_node, rec_am02, am_tex, top_origin, 5)
    slot["pm_static"] = _make_external_sprite(bottom_node, rec_pm01, pm_tex, bottom_origin, 4)
    slot["pm_anim"] = _make_external_sprite(bottom_node, rec_pm02, pm_tex, bottom_origin, 5)
    slot["rec_am01"] = rec_am01
    slot["rec_am02"] = rec_am02
    slot["rec_pm01"] = rec_pm01
    slot["rec_pm02"] = rec_pm02

    for k in ["am_static", "am_anim", "pm_static", "pm_anim"]:
        var n: Variant = slot.get(k)
        if n is CanvasItem:
            (n as CanvasItem).visible = false

func _set_digit_text(holder: Node2D, text_value: String) -> void:
    if holder == null:
        return
    var label: Label = holder.get_node_or_null("Digit") as Label
    if label != null:
        label.text = text_value

func _sample_track(frames: Array, frame_value: float) -> float:
    if frames.is_empty():
        return 0.0
    var first: Dictionary = frames[0]
    if frame_value <= float(first.get("t", 0.0)):
        return float(first.get("v", 0.0))
    for i in range(frames.size() - 1):
        var a: Dictionary = frames[i]
        var b: Dictionary = frames[i + 1]
        var ta: float = float(a.get("t", 0.0))
        var tb: float = float(b.get("t", ta))
        if frame_value <= tb:
            if is_equal_approx(tb, ta):
                return float(b.get("v", 0.0))
            var u: float = clampf((frame_value - ta) / (tb - ta), 0.0, 1.0)
            return lerpf(float(a.get("v", 0.0)), float(b.get("v", 0.0)), u)
    var last: Dictionary = frames[frames.size() - 1]
    return float(last.get("v", 0.0))

func _track_delta(rec: Dictionary, prop: String, frame_value: float) -> float:
    var tracks: Variant = rec.get("tracks", {})
    if typeof(tracks) != TYPE_DICTIONARY:
        return 0.0
    var fr: Variant = (tracks as Dictionary).get(prop, [])
    if typeof(fr) != TYPE_ARRAY:
        return 0.0
    return _sample_track(fr, frame_value)

func _record_state(rec: Dictionary, frame_value: float) -> Dictionary:
    var sc: Variant = rec.get("scale", {})
    var rot: Variant = rec.get("rotation", {})
    var base_sx: float = float(sc.get("x", 1.0)) if typeof(sc) == TYPE_DICTIONARY else 1.0
    var base_sy: float = float(sc.get("y", 1.0)) if typeof(sc) == TYPE_DICTIONARY else 1.0
    var base_rx: float = float(rot.get("x", 0.0)) if typeof(rot) == TYPE_DICTIONARY else 0.0
    var sx: float = base_sx + _track_delta(rec, "NodeScaleX", frame_value)
    var sy: float = base_sy + _track_delta(rec, "NodeScaleY", frame_value)
    var rx: float = base_rx + _track_delta(rec, "NodeRotationX", frame_value)
    var alpha: float = float(rec.get("opacity", 255.0)) + _track_delta(rec, "NodeOpacity", frame_value)
    var pos: Vector2 = _godot_pos_from_rec(rec)
    # Track values are Cocos deltas, so Y must also be inverted.
    pos.y -= _track_delta(rec, "NodePosY", frame_value)
    # R0.7G3 keeps XML ScaleX/ScaleY intact. RotationX is no longer
    # collapsed into scaleY*cos(): a canvas shader performs a per-vertex
    # 3D -> 2D perspective projection, so the near and far edges diverge.
    return {
        "pos": pos,
        "scale": Vector2(sx, sy),
        "alpha": clampf(alpha / 255.0, 0.0, 1.0),
        "rotation_x": rx,
    }

func _apply_record(item: CanvasItem, rec: Dictionary, frame_value: float, parent_origin: Vector2) -> void:
    if item == null or rec.is_empty():
        return
    var st: Dictionary = _record_state(rec, frame_value)
    if item is Node2D:
        (item as Node2D).position = (st["pos"] as Vector2) - parent_origin
        (item as Node2D).scale = st["scale"] as Vector2
    _set_perspective_angle(item, float(st["rotation_x"]))
    item.modulate.a = float(st["alpha"])

func _set_slot_static(slot_key: String, value: String, ampm_value: String = "") -> void:
    if not slots.has(slot_key):
        return
    var slot: Dictionary = slots[slot_key]
    slot["old"] = value
    slot["new"] = value
    slot["animating"] = false
    _set_digit_text(slot["old_top"], value)
    _set_digit_text(slot["old_bottom"], value)
    _set_digit_text(slot["new_top"], value)
    _set_digit_text(slot["new_bottom"], value)

    _apply_record(slot["new_top"], slot["rec_zi03"], SETTLE_FRAME, slot["top_origin"])
    _apply_record(slot["new_bottom"], slot["rec_zi04"], SETTLE_FRAME, slot["bottom_origin"])
    (slot["new_top"] as CanvasItem).visible = true
    (slot["new_bottom"] as CanvasItem).visible = true
    (slot["old_top"] as CanvasItem).visible = false
    (slot["old_bottom"] as CanvasItem).visible = false
    if slot["flap_out"] != null:
        (slot["flap_out"] as CanvasItem).visible = false
    if slot["flap_in"] != null:
        (slot["flap_in"] as CanvasItem).visible = false

    if bool(slot.get("is_hour", false)):
        _set_ampm_static(slot, ampm_value if not ampm_value.is_empty() else str(slot.get("ampm_value", "AM")))
    slots[slot_key] = slot

func _set_ampm_static(slot: Dictionary, value: String) -> void:
    slot["ampm_value"] = value
    for k in ["am_static", "am_anim", "pm_static", "pm_anim"]:
        var n: Variant = slot.get(k)
        if n is CanvasItem:
            (n as CanvasItem).visible = false
    if value == "PM":
        var pm_static: Variant = slot.get("pm_static")
        if pm_static is CanvasItem:
            (pm_static as CanvasItem).visible = true
            _apply_record(pm_static, slot["rec_pm01"], SETTLE_FRAME, slot["bottom_origin"])
    else:
        var am_static: Variant = slot.get("am_static")
        if am_static is CanvasItem:
            (am_static as CanvasItem).visible = true
            _apply_record(am_static, slot["rec_am01"], SETTLE_FRAME, slot["top_origin"])

func _start_ampm_flip(slot: Dictionary, value: String) -> void:
    slot["ampm_value"] = value
    for k in ["am_static", "am_anim", "pm_static", "pm_anim"]:
        var n: Variant = slot.get(k)
        if n is CanvasItem:
            (n as CanvasItem).visible = false
    if value == "PM":
        var pm_static: Variant = slot.get("pm_static")
        var pm_anim: Variant = slot.get("pm_anim")
        if pm_static is CanvasItem:
            (pm_static as CanvasItem).visible = true
            _apply_record(pm_static, slot["rec_pm01"], 0.0, slot["bottom_origin"])
        if pm_anim is CanvasItem:
            (pm_anim as CanvasItem).visible = true
            _apply_record(pm_anim, slot["rec_pm02"], 0.0, slot["bottom_origin"])
    else:
        var am_static: Variant = slot.get("am_static")
        var am_anim: Variant = slot.get("am_anim")
        if am_static is CanvasItem:
            (am_static as CanvasItem).visible = true
            _apply_record(am_static, slot["rec_am01"], 0.0, slot["top_origin"])
        if am_anim is CanvasItem:
            (am_anim as CanvasItem).visible = true
            _apply_record(am_anim, slot["rec_am02"], 0.0, slot["top_origin"])

func _start_flip(slot_key: String, new_value: String, ampm_value: String = "") -> void:
    if not slots.has(slot_key):
        return
    var slot: Dictionary = slots[slot_key]
    var old_value: String = str(slot.get("new", "00"))
    slot["old"] = old_value
    slot["new"] = new_value
    slot["animating"] = true
    slot["start_ms"] = Time.get_ticks_msec()

    _set_digit_text(slot["old_top"], old_value)
    _set_digit_text(slot["old_bottom"], old_value)
    _set_digit_text(slot["new_top"], new_value)
    _set_digit_text(slot["new_bottom"], new_value)
    (slot["old_top"] as CanvasItem).visible = true
    (slot["old_bottom"] as CanvasItem).visible = true
    (slot["new_top"] as CanvasItem).visible = true
    (slot["new_bottom"] as CanvasItem).visible = true
    if slot["flap_out"] != null:
        (slot["flap_out"] as CanvasItem).visible = true
    if slot["flap_in"] != null:
        (slot["flap_in"] as CanvasItem).visible = true

    _apply_record(slot["old_top"], slot["rec_zi01"], 0.0, slot["top_origin"])
    _apply_record(slot["old_bottom"], slot["rec_zi02"], 0.0, slot["bottom_origin"])
    _apply_record(slot["new_top"], slot["rec_zi03"], 0.0, slot["top_origin"])
    _apply_record(slot["new_bottom"], slot["rec_zi04"], 0.0, slot["bottom_origin"])
    if slot["flap_out"] != null:
        _apply_record(slot["flap_out"], slot["flap_out_rec"], 0.0, slot["top_origin"])
    if slot["flap_in"] != null:
        _apply_record(slot["flap_in"], slot["flap_in_rec"], 0.0, slot["bottom_origin"])

    if bool(slot.get("is_hour", false)):
        _start_ampm_flip(slot, ampm_value)
    slots[slot_key] = slot

func _process(_delta: float) -> void:
    for slot_key in slots.keys():
        var slot: Dictionary = slots[slot_key]
        if not bool(slot.get("animating", false)):
            continue
        var elapsed: float = float(Time.get_ticks_msec() - int(slot.get("start_ms", 0))) / 1000.0
        var timeline: Dictionary = slot["timeline"]
        var fps: float = float(timeline.get("fps", 30.0))
        var frame_value: float = elapsed * fps

        # Four digit layers.
        _apply_record(slot["old_top"], slot["rec_zi01"], frame_value, slot["top_origin"])
        _apply_record(slot["old_bottom"], slot["rec_zi02"], frame_value, slot["bottom_origin"])
        _apply_record(slot["new_top"], slot["rec_zi03"], frame_value, slot["top_origin"])
        _apply_record(slot["new_bottom"], slot["rec_zi04"], frame_value, slot["bottom_origin"])

        # This is the major R0.7G2 semantic fix retained in R0.7G3: the physical di01/di02 card pieces have
        # their OWN opacity/RotationX/ScaleY tracks in the native XML.
        if slot["flap_out"] != null:
            _apply_record(slot["flap_out"], slot["flap_out_rec"], frame_value, slot["top_origin"])
        if slot["flap_in"] != null:
            _apply_record(slot["flap_in"], slot["flap_in_rec"], frame_value, slot["bottom_origin"])

        # Hour AM/PM artwork is part of shijian01_loop, not a free-floating label.
        if bool(slot.get("is_hour", false)):
            var ap: String = str(slot.get("ampm_value", "AM"))
            if ap == "PM":
                var pm_anim: Variant = slot.get("pm_anim")
                if pm_anim is CanvasItem:
                    _apply_record(pm_anim, slot["rec_pm02"], frame_value, slot["bottom_origin"])
            else:
                var am_anim: Variant = slot.get("am_anim")
                if am_anim is CanvasItem:
                    _apply_record(am_anim, slot["rec_am02"], frame_value, slot["top_origin"])

        if frame_value >= SETTLE_FRAME:
            _set_slot_static(str(slot_key), str(slot.get("new", "00")), str(slot.get("ampm_value", "")))

func _sync_clock(force_value: bool) -> void:
    var now: Dictionary = Time.get_time_dict_from_system()
    var hour24: int = int(now.get("hour", 0))
    # Native Lua: PM subtracts 12, so 12:xx displays 00:xx PM.
    var display_hour: int = hour24 - 12 if hour24 >= 12 else hour24
    var hs: String = "%02d" % display_hour
    var ms: String = "%02d" % int(now.get("minute", 0))
    var ss: String = "%02d" % int(now.get("second", 0))
    var ap: String = "AM" if hour24 < 12 else "PM"

    if force_value:
        _set_slot_static("hour", hs, ap)
        _set_slot_static("minute", ms)
        _set_slot_static("second", ss)
    else:
        # Original UIPlayerInfo.lua runs seconds every tick, minutes only on
        # minute change, and hours through ShowHour on hour change.
        if ss != last_second:
            _start_flip("second", ss)
        if ms != last_minute:
            _start_flip("minute", ms)
        if hs != last_hour or ap != last_ampm:
            _start_flip("hour", hs, ap)

    last_hour = hs
    last_minute = ms
    last_second = ss
    last_ampm = ap
