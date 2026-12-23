extends Control

# R0.10A7G SOURCE-DRIVEN Cocos Timeline preview, not a native CCLReader.
# Actual source KeyFrameTracks and atlas crop rects drive visible image sprites.
# Cocos 3D RotationX/Y is orthographically projected onto Control scales.
# ClippingNode stencils use their original sprite rectangle; ALPHA STENCIL is
# not certified, and clips with no usable stencil are explicitly audited.

const ATLAS_SPEC: String = "res://legacy_ui/a7g_atlases.json"
var _atlas: Dictionary = {}
var _records: Array = []
var _fps: float = 30.0
var _duration: float = 30.0
var _elapsed: float = 0.0
var _center: Vector2 = Vector2.ZERO
var _atlas_cache: Dictionary = {}
var _sheets: Dictionary = {}
var _active: Array = []
var rendered_image_sprites: int = 0
var skipped_image_sprites: int = 0
var rendered_clipping_groups: int = 0
var unresolved_clipping_groups: int = 0
var missing_assets: Array[String] = []

func _load_json(path_value: String) -> Dictionary:
    var f: FileAccess = FileAccess.open(path_value, FileAccess.READ)
    if f == null:
        return {}
    var value: Variant = JSON.parse_string(f.get_as_text())
    return value if typeof(value) == TYPE_DICTIONARY else {}

func _p(v: Variant) -> Vector2:
    if typeof(v) != TYPE_DICTIONARY:
        return Vector2.ZERO
    return Vector2(float(v.get("x", 0.0)), float(v.get("y", 0.0)))

func _frame_texture(frame: Dictionary) -> Texture2D:
    var sheet_value: String = str(frame.get("sheet", ""))
    var frame_value: String = str(frame.get("file", ""))
    if frame_value.is_empty():
        return null
    if sheet_value.is_empty():
        var direct: String = "res://legacy_res/" + frame_value.trim_prefix("Res/")
        if ResourceLoader.exists(direct):
            return load(direct) as Texture2D
        missing_assets.append(direct)
        return null
    var stem: String = sheet_value.get_file().get_basename()
    var index: Dictionary = _atlas.get(stem, {})
    if index.is_empty():
        missing_assets.append("atlas:" + stem)
        return null
    var rows: Dictionary = index.get("frames", {})
    var frame_name: String = frame_value.trim_suffix(".png")
    var rec: Dictionary = rows.get(frame_name, {})
    if rec.is_empty():
        missing_assets.append(stem + ":" + frame_name)
        return null
    if bool(rec.get("rotated", false)):
        missing_assets.append("rotated-frame-not-decoded:" + stem + ":" + frame_name)
        return null
    var texture_path: String = str(index.get("atlas_texture", ""))
    if texture_path.is_empty():
        missing_assets.append("atlas-texture-not-loadable:" + stem)
        return null
    if not _atlas_cache.has(texture_path):
        var res_path: String = "res://legacy_res/" + texture_path.trim_prefix("Res/")
        if not ResourceLoader.exists(res_path):
            missing_assets.append(res_path)
            return null
        _atlas_cache[texture_path] = load(res_path)
    var base: Texture2D = _atlas_cache[texture_path] as Texture2D
    if base == null:
        return null
    var a: Array = rec.get("region", [])
    if a.size() != 4:
        return null
    var r := Rect2(float(a[0]), float(a[1]), float(a[2]), float(a[3]))
    if r.size.x <= 0.0 or r.size.y <= 0.0:
        return null
    var sub := AtlasTexture.new()
    sub.atlas = base
    sub.region = r
    return sub

func _sample(frames: Array, frame_value: float) -> float:
    if frames.is_empty():
        return 0.0
    var first: Dictionary = frames[0]
    if frame_value <= float(first.get("t", 0.0)):
        return float(first.get("v", 0.0))
    for i in range(frames.size() - 1):
        var a: Dictionary = frames[i]
        var b: Dictionary = frames[i + 1]
        var ta: float = float(a.get("t", 0.0))
        var tb: float = float(b.get("t", 0.0))
        if frame_value <= tb:
            if is_equal_approx(ta, tb):
                return float(b.get("v", 0.0))
            return lerpf(float(a.get("v", 0.0)), float(b.get("v", 0.0)), (frame_value - ta) / (tb - ta))
    var last: Dictionary = frames.back()
    return float(last.get("v", 0.0))

func _delta(r: Dictionary, prop: String, frame_value: float) -> float:
    var tracks: Dictionary = r.get("tracks", {})
    var frames: Array = tracks.get(prop, [])
    return _sample(frames, frame_value)

func _target_position(r: Dictionary, frame_value: float) -> Vector2:
    var base: Vector2 = _p(r.get("pos", {}))
    var x: float = base.x + _delta(r, "NodePosX", frame_value)
    var y: float = base.y + _delta(r, "NodePosY", frame_value)
    return _center + Vector2(x, -y)

func _stencil_match(r: Dictionary) -> bool:
    var fr: Dictionary = r.get("frame", {})
    var name_value: String = str(fr.get("file", "")).to_lower()
    return name_value.contains("zhezhao") or name_value.contains("mask")

func configure(timeline_stem: String, center: Vector2, delay_seconds: float = 0.0) -> bool:
    _center = center
    _atlas = _load_json(ATLAS_SPEC)
    var spec: Dictionary = _load_json("res://legacy_ui/a7g_timelines/" + timeline_stem + ".json")
    if spec.is_empty():
        push_error("A7G missing timeline " + timeline_stem)
        return false
    name = "FX_" + timeline_stem
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    _fps = float(spec.get("fps", 30.0))
    _duration = float(spec.get("duration_frames", 30.0))
    _elapsed = -delay_seconds
    _records = spec.get("records", [])
    size = Vector2(640.0, 1350.0)
    _build()
    set_process(true)
    return true

func _build() -> void:
    # Real source ClippingNode geometry is taken from the corresponding
    # zhezhao image crop. The exact alpha shape still needs a shader/stencil.
    var clip_sources: Dictionary = {}
    for raw in _records:
        var r: Dictionary = raw
        var ancestors: Array = r.get("parent_clips", [])
        if ancestors.is_empty() or not _stencil_match(r):
            continue
        var candidate: Texture2D = _frame_texture(r.get("frame", {}))
        if candidate == null:
            continue
        var clip_key: String = str(ancestors.back())
        if not clip_sources.has(clip_key):
            clip_sources[clip_key] = {"rect": Rect2(_target_position(r, 0.0) - candidate.get_size() * 0.5, candidate.get_size())}

    var clips: Dictionary = {}
    var referenced_clips: Dictionary = {}
    for raw in _records:
        var r: Dictionary = raw
        for id_value in r.get("parent_clips", []):
            referenced_clips[str(id_value)] = true
    for key_value in referenced_clips.keys():
        var clip_key: String = str(key_value)
        if not clip_sources.has(clip_key):
            unresolved_clipping_groups += 1
            continue
        var info: Dictionary = clip_sources[clip_key]
        var rect: Rect2 = info["rect"]
        var clip := Control.new()
        clip.name = "SourceRectClip_" + clip_key
        clip.position = rect.position
        clip.size = rect.size
        clip.clip_contents = true
        clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(clip)
        clips[clip_key] = clip
        rendered_clipping_groups += 1

    for raw in _records:
        var r: Dictionary = raw
        var fr: Dictionary = r.get("frame", {})
        if str(fr.get("file", "")).is_empty():
            continue
        if _stencil_match(r) and not r.get("parent_clips", []).is_empty():
            # Stencil sprites are geometric masks, not visible line artwork.
            continue
        var texture: Texture2D = _frame_texture(fr)
        if texture == null:
            skipped_image_sprites += 1
            continue
        var parent: Control = self
        for clip_id in r.get("parent_clips", []):
            if clips.has(str(clip_id)):
                parent = clips[str(clip_id)]
        var spr := TextureRect.new()
        spr.name = "SourceSprite_%d" % int(r.get("index", rendered_image_sprites))
        spr.texture = texture
        spr.size = texture.get_size()
        spr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
        spr.stretch_mode = TextureRect.STRETCH_KEEP
        spr.mouse_filter = Control.MOUSE_FILTER_IGNORE
        spr.pivot_offset = spr.size * 0.5
        spr.z_index = clampi(int(r.get("z", 0)), -4000, 4000)
        parent.add_child(spr)
        _active.append({"sprite": spr, "record": r, "clip_origin": parent.position if parent != self else Vector2.ZERO})
        rendered_image_sprites += 1
    _apply(0.0)
    print("A7G_FX_SOURCE %s images=%d skipped=%d rect_clips=%d unresolved_clips=%d" % [name, rendered_image_sprites, skipped_image_sprites, rendered_clipping_groups, unresolved_clipping_groups])

func _apply(frame_value: float) -> void:
    for entry in _active:
        var s: TextureRect = entry["sprite"]
        var r: Dictionary = entry["record"]
        var origin: Vector2 = entry["clip_origin"]
        # The compiler accumulates ancestor TimeLine offsets.
        var source_start: float = float(r.get("offset", 0.0))
        s.visible = frame_value >= source_start
        if not s.visible:
            continue
        var local_frame: float = maxf(0.0, frame_value - source_start)
        s.position = _target_position(r, local_frame) - origin - s.size * 0.5
        var sc: Vector2 = _p(r.get("scale", {}))
        var ro: Vector2 = _p(r.get("rotation", {}))
        var rx: float = ro.x + _delta(r, "NodeRotationX", local_frame)
        var ry: float = ro.y + _delta(r, "NodeRotationY", local_frame)
        s.scale = Vector2((sc.x + _delta(r, "NodeScaleX", local_frame)) * cos(deg_to_rad(ry)),
                          (sc.y + _delta(r, "NodeScaleY", local_frame)) * cos(deg_to_rad(rx)))
        s.modulate.a = clampf((float(r.get("opacity", 255.0)) + _delta(r, "NodeOpacity", local_frame)) / 255.0, 0.0, 1.0)

func _process(delta: float) -> void:
    _elapsed += delta
    if _elapsed < 0.0:
        visible = false
        return
    visible = true
    var time_frame: float = minf(_elapsed * _fps, _duration)
    _apply(time_frame)
    if time_frame >= _duration:
        set_process(false)

func evidence() -> Dictionary:
    return {"timeline": name, "rendered_images": rendered_image_sprites,
      "skipped_images": skipped_image_sprites,
      "rect_clips": rendered_clipping_groups,
      "unresolved_clips": unresolved_clipping_groups,
      "missing_assets": missing_assets,
      "alpha_stencil_certified": false,
      "native_cc_timeline_certified": false}
