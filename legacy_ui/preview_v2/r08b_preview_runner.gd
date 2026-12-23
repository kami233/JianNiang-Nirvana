extends SceneTree

const DESIGN := Vector2i(640, 1138)
const BG := Color(0.035, 0.045, 0.06, 1.0)
const PREVIEW_ROOT := "res://legacy_ui/preview_v2"
const QUEUE_PATH := PREVIEW_ROOT + "/PREVIEW_QUEUE.json"
const OUT_RES := PREVIEW_ROOT + "/_latest_preview"
const REPORT_DIR := OUT_RES + "/page_reports"

func _initialize() -> void:
    call_deferred("_run")

func _load_json(path_value: String) -> Variant:
    if not FileAccess.file_exists(path_value):
        return null
    var f: FileAccess = FileAccess.open(path_value, FileAccess.READ)
    if f == null:
        return null
    return JSON.parse_string(f.get_as_text())

func _load_texture(asset_value: String) -> Texture2D:
    if asset_value.is_empty():
        return null
    var rel: String = asset_value.replace("\\", "/")
    if rel.begins_with("Res/"):
        rel = rel.substr(4)
    elif rel.begins_with("assets/Res/"):
        rel = rel.substr(11)
    elif rel.begins_with("assets/"):
        rel = rel.substr(7)
    var rp: String = PREVIEW_ROOT + "/assets/" + rel
    var abs_path: String = ProjectSettings.globalize_path(rp)
    if not FileAccess.file_exists(rp):
        return null
    var img: Image = Image.load_from_file(abs_path)
    if img == null or img.is_empty():
        return null
    return ImageTexture.create_from_image(img)

func _rect(raw: Variant) -> Rect2:
    if typeof(raw) != TYPE_DICTIONARY:
        return Rect2()
    var d: Dictionary = raw
    return Rect2(float(d.get("x", 0.0)), float(d.get("y", 0.0)), float(d.get("w", 0.0)), float(d.get("h", 0.0)))

func _make_placeholder(parent: Control, node: Dictionary, r: Rect2, kind: String) -> void:
    var box: ColorRect = ColorRect.new()
    box.color = Color(0.12, 0.20, 0.27, 0.78) if kind != "EditBox" else Color(0.16, 0.16, 0.18, 0.88)
    var rr: Rect2 = r
    if rr.size.x <= 1.0:
        rr.size.x = 150.0
        rr.position.x -= 75.0
    if rr.size.y <= 1.0:
        rr.size.y = 30.0
        rr.position.y -= 15.0
    box.position = rr.position
    box.size = rr.size
    box.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(box)
    var lab: Label = Label.new()
    var nid: String = str(node.get("id", ""))
    lab.text = ("[" + kind + "] " + nid) if not nid.is_empty() else ("[" + kind + "]")
    lab.position = rr.position + Vector2(4, 2)
    lab.size = Vector2(max(40.0, rr.size.x - 8.0), max(22.0, rr.size.y - 4.0))
    lab.add_theme_font_size_override("font_size", 14)
    lab.modulate = Color(0.88, 0.94, 1.0, 0.95)
    lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(lab)

func _render_manifest(canvas: Control, manifest: Dictionary) -> Dictionary:
    var loaded: int = 0
    var missing: int = 0
    var placeholders: int = 0
    var visual_nodes: int = 0
    var nodes_v: Variant = manifest.get("nodes", [])
    if typeof(nodes_v) != TYPE_ARRAY:
        return {"loaded_assets": 0, "missing_assets": 0, "placeholders": 0, "visual_nodes": 0}
    var z: int = 0
    var nodes: Array = nodes_v
    for raw in nodes:
        if typeof(raw) != TYPE_DICTIONARY:
            continue
        var node: Dictionary = raw
        if str(node.get("visible", "true")).to_lower() == "false":
            continue
        var tag: String = str(node.get("tag", ""))
        var r: Rect2 = _rect(node.get("godot_rect", {}))
        var asset: String = str(node.get("asset", ""))
        if tag in ["LabelTTF", "LabelBMFont", "EditBox"]:
            visual_nodes += 1
            placeholders += 1
            _make_placeholder(canvas, node, r, tag)
            z += 1
            continue
        if tag == "MenuItem" and asset.is_empty():
            visual_nodes += 1
            placeholders += 1
            _make_placeholder(canvas, node, r, tag)
            z += 1
            continue
        if asset.is_empty():
            continue
        visual_nodes += 1
        var tex: Texture2D = _load_texture(asset)
        if tex == null:
            missing += 1
            _make_placeholder(canvas, node, r, "MISSING")
            z += 1
            continue
        var c: Control
        if tag == "Scale9Sprite":
            var n: NinePatchRect = NinePatchRect.new()
            n.texture = tex
            n.draw_center = true
            c = n
        else:
            var t: TextureRect = TextureRect.new()
            t.texture = tex
            t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
            t.stretch_mode = TextureRect.STRETCH_SCALE
            c = t
        c.position = r.position
        var sz: Vector2 = r.size
        if sz.x <= 0.0 or sz.y <= 0.0:
            sz = tex.get_size()
        c.size = sz
        c.mouse_filter = Control.MOUSE_FILTER_IGNORE
        c.z_index = z
        canvas.add_child(c)
        loaded += 1
        z += 1
    return {"loaded_assets": loaded, "missing_assets": missing, "placeholders": placeholders, "visual_nodes": visual_nodes}

func _non_bg_ratio(img: Image) -> float:
    if img == null or img.is_empty():
        return 0.0
    var hit: int = 0
    var total: int = 0
    var step: int = 8
    for y in range(0, img.get_height(), step):
        for x in range(0, img.get_width(), step):
            var c: Color = img.get_pixel(x, y)
            var d: float = absf(c.r - BG.r) + absf(c.g - BG.g) + absf(c.b - BG.b)
            if d > 0.055:
                hit += 1
            total += 1
    return float(hit) / float(max(1, total))

func _user_arg_value(name: String, default_value: String = "") -> String:
    var args: PackedStringArray = OS.get_cmdline_user_args()
    var i: int = 0
    while i < args.size():
        var a: String = args[i]
        if a == name and i + 1 < args.size():
            return args[i + 1]
        if a.begins_with(name + "="):
            return a.substr(name.length() + 1)
        i += 1
    return default_value

func _has_user_arg(name: String) -> bool:
    var args: PackedStringArray = OS.get_cmdline_user_args()
    for a in args:
        if str(a) == name or str(a).begins_with(name + "="):
            return true
    return false

func _prepare_output_dirs() -> void:
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_RES))
    DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(REPORT_DIR))

func _configure_tiny_window() -> void:
    var root_window: Window = get_root()
    root_window.size = Vector2i(64, 64)
    root_window.position = Vector2i(30000, 30000)
    root_window.unresizable = true
    root_window.unfocusable = true

func _capture_viewport(vp: SubViewport) -> Image:
    # Avoid an unbounded post-draw signal wait; the previous runner proved that such a wait can deadlock.
    # unbounded signal wait can deadlock the entire batch. With a real OpenGL
    # display driver we advance several SceneTree frames, force a draw, then
    # read back the latest SubViewport texture.
    await process_frame
    await process_frame
    await process_frame
    RenderingServer.force_draw(false)
    await process_frame
    await process_frame
    return vp.get_texture().get_image()

func _write_report(report: Dictionary, filename: String) -> bool:
    var rf: FileAccess = FileAccess.open(REPORT_DIR + "/" + filename, FileAccess.WRITE)
    if rf == null:
        return false
    rf.store_string(JSON.stringify(report, "  "))
    rf.close()
    return true

func _render_probe() -> void:
    _prepare_output_dirs()
    _configure_tiny_window()
    print("R0.8B2_RENDER_PROBE_BEGIN")
    var vp: SubViewport = SubViewport.new()
    vp.size = Vector2i(256, 256)
    vp.transparent_bg = false
    vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    vp.disable_3d = true
    get_root().add_child(vp)
    var bg: ColorRect = ColorRect.new()
    bg.color = Color(0.03, 0.04, 0.06, 1.0)
    bg.position = Vector2.ZERO
    bg.size = Vector2(256, 256)
    vp.add_child(bg)
    var marker: ColorRect = ColorRect.new()
    marker.color = Color(0.8, 0.3, 0.12, 1.0)
    marker.position = Vector2(40, 52)
    marker.size = Vector2(176, 140)
    vp.add_child(marker)
    var img: Image = await _capture_viewport(vp)
    var out_file: String = ProjectSettings.globalize_path(OUT_RES).path_join("RENDER_PROBE.png")
    var save_err: int = ERR_CANT_CREATE
    if img != null and not img.is_empty():
        save_err = img.save_png(out_file)
    var ok: bool = img != null and not img.is_empty() and save_err == OK and _non_bg_ratio(img) > 0.05
    var report: Dictionary = {
        "ok": ok,
        "image_empty": img == null or img.is_empty(),
        "save_error": save_err,
        "non_bg_ratio": _non_bg_ratio(img),
        "rendering_method": RenderingServer.get_current_rendering_method(),
        "rendering_driver": RenderingServer.get_current_rendering_driver_name(),
    }
    _write_report(report, "RENDER_PROBE.json")
    if ok:
        print("R0.8B2_RENDER_PROBE_PASS method=%s driver=%s" % [str(report["rendering_method"]), str(report["rendering_driver"])])
    else:
        print("R0.8B2_RENDER_PROBE_FAIL")
    vp.queue_free()
    await process_frame
    quit(0 if ok else 31)

func _render_one(index_value: int) -> void:
    _prepare_output_dirs()
    _configure_tiny_window()
    var qv: Variant = _load_json(QUEUE_PATH)
    if typeof(qv) != TYPE_ARRAY:
        push_error("R0.8B2_PAGE_FAIL queue_missing")
        quit(41)
        return
    var queue: Array = qv
    if index_value < 0 or index_value >= queue.size():
        push_error("R0.8B2_PAGE_FAIL bad_index=%d" % index_value)
        quit(42)
        return
    var raw: Variant = queue[index_value]
    if typeof(raw) != TYPE_DICTIONARY:
        push_error("R0.8B2_PAGE_FAIL record_not_dictionary index=%d" % index_value)
        quit(43)
        return
    var rec: Dictionary = raw
    var preview_id: String = str(rec.get("preview_id", "preview"))
    print("R0.8B2_PAGE_BEGIN index=%d id=%s" % [index_value, preview_id])
    var manifest_v: Variant = _load_json(PREVIEW_ROOT + "/manifests/" + str(rec.get("manifest_local", "")))
    if typeof(manifest_v) != TYPE_DICTIONARY:
        var miss_report: Dictionary = {
            "preview_id": preview_id,
            "source_xml": rec.get("source_xml", ""),
            "kind": rec.get("kind", ""),
            "ok": false,
            "reason": "manifest_missing",
            "screenshot": preview_id + ".png",
            "save_error": ERR_FILE_NOT_FOUND,
            "image_empty": true,
            "non_bg_ratio": 0.0,
            "loaded_assets": 0,
            "missing_assets": 0,
            "placeholders": 0,
            "visual_nodes": 0,
            "preview_scale": float(rec.get("preview_scale", 1.0)),
        }
        _write_report(miss_report, preview_id + ".json")
        print("R0.8B2_PAGE_FAIL id=%s reason=manifest_missing" % preview_id)
        quit(44)
        return
    var manifest: Dictionary = manifest_v
    var vp: SubViewport = SubViewport.new()
    vp.size = DESIGN
    vp.transparent_bg = false
    vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
    vp.disable_3d = true
    get_root().add_child(vp)
    var bg: ColorRect = ColorRect.new()
    bg.color = BG
    bg.position = Vector2.ZERO
    bg.size = Vector2(DESIGN)
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    vp.add_child(bg)
    var canvas: Control = Control.new()
    canvas.position = Vector2(float(rec.get("offset_x", 0.0)), float(rec.get("offset_y", 0.0)))
    var sc: float = float(rec.get("preview_scale", 1.0))
    canvas.scale = Vector2(sc, sc)
    canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
    vp.add_child(canvas)
    var stats: Dictionary = _render_manifest(canvas, manifest)
    var img: Image = await _capture_viewport(vp)
    var filename: String = preview_id + ".png"
    var out_file: String = ProjectSettings.globalize_path(OUT_RES).path_join(filename)
    var save_err: int = ERR_CANT_CREATE
    if img != null and not img.is_empty():
        save_err = img.save_png(out_file)
    var page_report: Dictionary = {
        "preview_id": preview_id,
        "source_xml": rec.get("source_xml", ""),
        "kind": rec.get("kind", ""),
        "screenshot": filename,
        "save_error": int(save_err),
        "image_empty": img == null or img.is_empty(),
        "non_bg_ratio": _non_bg_ratio(img),
        "loaded_assets": stats.get("loaded_assets", 0),
        "missing_assets": stats.get("missing_assets", 0),
        "placeholders": stats.get("placeholders", 0),
        "visual_nodes": stats.get("visual_nodes", 0),
        "preview_scale": sc,
        "rendering_method": RenderingServer.get_current_rendering_method(),
        "rendering_driver": RenderingServer.get_current_rendering_driver_name(),
    }
    page_report["ok"] = int(save_err) == OK and int(stats.get("missing_assets", 0)) == 0 and not bool(page_report["image_empty"])
    if not _write_report(page_report, preview_id + ".json"):
        push_error("R0.8B2_PAGE_FAIL id=%s reason=report_write_failed" % preview_id)
        quit(45)
        return
    print("R0.8B2_PAGE_PASS id=%s loaded=%d missing=%d non_bg=%.5f" % [preview_id, int(stats.get("loaded_assets", 0)), int(stats.get("missing_assets", 0)), float(page_report["non_bg_ratio"])])
    vp.queue_free()
    await process_frame
    quit(0)

func _run() -> void:
    if _has_user_arg("--probe"):
        await _render_probe()
        return
    var index_text: String = _user_arg_value("--preview-index", "-1")
    var index_value: int = int(index_text)
    await _render_one(index_value)
