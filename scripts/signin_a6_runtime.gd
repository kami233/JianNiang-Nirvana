extends Node

# R0.10A6 - source-backed, non-invasive runtime binding on the verified A4 tree.
# Source: UISignIn.lua, UISignInCell.lua, UIMaterialItemBase.lua,
# UISimpleItemBase.lua, SCSignIn.lua, SSSignIn.lua; A5C resource closure.
const CONFIG_PATH: String = "res://legacy_ui/signin_a6_runtime.json"
const R010A6D_DIALOGS = preload("res://scripts/signin_a6d_dialogs.gd")
# R0.10A6D_NATIVE_DIALOG_ROUTES_READY
const SAVE_PATH: String = "user://jn_nirvana_save/signin_local_state.json"
const A10S_RECEIPTS = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
var _asset_receipts: RefCounted = A10S_RECEIPTS.new()
var _asset_snapshot: Dictionary = {}
const A10T_ASSETS = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
var _local_assets: RefCounted = A10T_ASSETS.new()
const ATLAS_PATH: String = "res://legacy_res/Animation/Kuang_guang.png"

var page: Control
var data: Dictionary = {}
var state: Dictionary = {}
var displayed_month: int = 1
var effective_day: int = 1
var effective_year: int = 2026
var effects: Array[Dictionary] = []
var claimable_pulses: Dictionary = {}
var resource_errors: Array[String] = []
var audit_mode: bool = false
var atlas: Texture2D
var elapsed: float = 0.0

func _json_dict(path: String) -> Dictionary:
    if not FileAccess.file_exists(path):
        return {}
    var f: FileAccess = FileAccess.open(path, FileAccess.READ)
    if f == null:
        return {}
    var v: Variant = JSON.parse_string(f.get_as_text())
    if typeof(v) == TYPE_DICTIONARY:
        return v as Dictionary
    return {}

func _effective_date() -> Dictionary:
    var local_dt: Dictionary = Time.get_datetime_dict_from_system()
    var hour: int = int(local_dt.get("hour", 12))
    if hour < 4:
        var stamp: int = Time.get_unix_time_from_datetime_dict(local_dt)
        return Time.get_datetime_dict_from_unix_time(stamp - 86400)
    return local_dt

func _blank_state() -> Dictionary:
    return {"year":effective_year,"month":displayed_month,"step":0,"signed_in":false,"last_claim_day":0,"items":{},"gold":0,"money":0,"schema":1}

func configure(target: Control) -> void:
    page = target
    audit_mode = OS.get_environment("JN_R010A6_AUDIT") == "1"
    data = _json_dict(CONFIG_PATH)
    if data.is_empty():
        push_error("R0.10A6 reward manifest missing")
        return
    var d: Dictionary = _effective_date()
    displayed_month = int(d.get("month", 1))
    effective_day = int(d.get("day", 1))
    effective_year = int(d.get("year", 2026))
    _asset_snapshot = _asset_receipts.call("snapshot", SAVE_PATH)
    var saved: Dictionary = _asset_snapshot.get("state", {}) if bool(_asset_snapshot.get("ok", false)) else _json_dict(SAVE_PATH)
    if saved.is_empty() or int(saved.get("month", -1)) != displayed_month or int(saved.get("year", -1)) != effective_year:
        state = _blank_state()
        if bool(_asset_snapshot.get("ok", false)):
            state = _asset_receipts.call("preserve_on_rollover", state, saved)
    else:
        state = saved
        # Daily-reset is based on the original client 04:00 reset boundary.
        var last_claim: int = int(state.get("last_claim_day", 0))
        if last_claim != effective_day:
            state["signed_in"] = false
    var atlas_res: Resource = load(ATLAS_PATH) if ResourceLoader.exists(ATLAS_PATH) else null
    if atlas_res is Texture2D:
        atlas = atlas_res as Texture2D
    else:
        resource_errors.append("Animation/Kuang_guang.png")
    _refresh_local_assets()
    _populate()
    set_process(true)
    if audit_mode:
        call_deferred("_audit_dump")

func _texture(path: String) -> Texture2D:
    if path.is_empty():
        return null
    var full: String = "res://legacy_res/" + path.trim_prefix("Res/")
    if not ResourceLoader.exists(full):
        if not resource_errors.has(path):
            resource_errors.append(path)
        return null
    var res: Resource = load(full)
    return res as Texture2D if res is Texture2D else null

func _ensure_sprite(marker: Control, path: String, center: Vector2, order: int = 0) -> TextureRect:
    var existing: Node = marker.get_node_or_null("A6Visual")
    if existing is TextureRect:
        return existing as TextureRect
    var node := TextureRect.new()
    node.name = "A6Visual"
    var tex: Texture2D = _texture(path)
    node.texture = tex
    if tex != null:
        node.size = tex.get_size()
    node.position = center - node.size * 0.5
    node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    node.z_index = order
    marker.add_child(node)
    return node

func _find_item(day: int) -> Control:
    var n: Node = page.find_child("SignInDay%02d" % day, true, false)
    return n as Control if n is Control else null

func _under(parent: Control, name: String) -> Control:
    if parent == null:
        return null
    var n: Node = parent.get_node_or_null(name)
    return n as Control if n is Control else null

func _ensure_quantity(marker: Control, value: String) -> void:
    var label: Label = marker.get_node_or_null("A6Label") as Label
    if label == null:
        label = Label.new()
        label.name = "A6Label"
        label.position = Vector2(0, 78)
        label.size = Vector2(103, 28)
        label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
        label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
        label.mouse_filter = Control.MOUSE_FILTER_IGNORE
        label.add_theme_font_size_override("font_size", 19)
        label.add_theme_color_override("font_color", Color(1, 1, 1, 1))
        label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 1))
        label.add_theme_constant_override("shadow_offset_x", 1)
        label.add_theme_constant_override("shadow_offset_y", 1)
        var fnt_path: String = "res://legacy_res/UIFont/zhujiemiantili20haowei.fnt"
        if ResourceLoader.exists(fnt_path):
            var fnt: Resource = load(fnt_path)
            if fnt is Font:
                label.add_theme_font_override("font", fnt as Font)
        marker.add_child(label)
    label.text = value
    marker.visible = true

func _atlas_texture(key: String) -> Texture2D:
    if atlas == null:
        return null
    var frames: Dictionary = data.get("atlas_frames", {})
    var raw: Variant = frames.get(key, null)
    if typeof(raw) != TYPE_ARRAY:
        return null
    var rect: Array = raw as Array
    if rect.size() != 4:
        return null
    var tex := AtlasTexture.new()
    tex.atlas = atlas
    tex.region = Rect2(float(rect[0]), float(rect[1]), float(rect[2]), float(rect[3]))
    return tex

func _atlas_sprite(parent: Control, key: String, order: int) -> TextureRect:
    var node := TextureRect.new()
    node.name = key
    node.texture = _atlas_texture(key)
    if node.texture != null:
        node.size = node.texture.get_size()
    elif not resource_errors.has("ATLAS_FRAME:" + key):
        resource_errors.append("ATLAS_FRAME:" + key)
    node.position = Vector2(55, 55) - node.size * 0.5
    node.pivot_offset = node.size * 0.5
    node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    node.mouse_filter = Control.MOUSE_FILTER_IGNORE
    node.z_index = order
    parent.add_child(node)
    return node

func _add_effect(item: Control) -> void:
    var base: Control = _under(item, "idActionBg")
    if base == null:
        return
    var clip := Control.new()
    clip.name = "A6ClippingNode"
    clip.position = Vector2(0, 0)
    clip.size = Vector2(110, 110)
    clip.clip_contents = true
    clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
    base.add_child(clip)
    var white: TextureRect = _atlas_sprite(clip, "Kuang_guang_touxiang_baibian_A", 2)
    var edge: TextureRect = _atlas_sprite(clip, "Kuang_guang_bianyuanguang_A", 1)
    var bottom: TextureRect = _atlas_sprite(clip, "Kuang_guang_diguang", 0)
    edge.scale = Vector2(1.41, 1.41)
    bottom.scale = Vector2(0.98, 1)
    white.visible = true
    effects.append({"white": white, "edge":edge, "bottom":bottom})
    base.visible = true

func _interpolate(frames: Array, t: float) -> float:
    if frames.is_empty():
        return 0.0
    for i in range(frames.size() - 1):
        var a: Array = frames[i]
        var b: Array = frames[i + 1]
        if t <= float(b[0]):
            var span: float = float(b[0]) - float(a[0])
            if span <= 0.0:
                return float(b[1])
            var k: float = clampf((t - float(a[0])) / span, 0.0, 1.0)
            return lerpf(float(a[1]), float(b[1]), k)
    var last: Array = frames[frames.size() - 1]
    return float(last[1])

func _process(delta: float) -> void:
    elapsed += delta
    var frame: float = fmod(elapsed * 30.0, 60.0)
    var alphas: Array = [[0,0],[2,64],[4,128],[6,189],[8,252],[10,222],[12,189],[14,158],[16,125],[18,94],[20,64],[22,31],[24,0]]
    var angles: Array = [[0,0],[2,-22.5],[4,-45],[6,-67.5],[8,-90],[10,-112.5],[12,-135],[14,-157.5],[16,-180],[18,-202.5],[20,-225],[22,-247.5],[24,-270]]
    var bottom_alpha: Array = [[0,0],[10,115],[24,0]]
    var bottom_x: Array = [[0,0],[10,-0.25],[24,0]]
    for e in effects:
        var edge: TextureRect = e["edge"] as TextureRect
        var bottom: TextureRect = e["bottom"] as TextureRect
        edge.modulate.a = (_interpolate(alphas, frame) / 255.0) if frame <= 24.0 else 0.0
        edge.rotation_degrees = _interpolate(angles, minf(frame, 24.0))
        bottom.modulate.a = (_interpolate(bottom_alpha, frame) / 255.0) if frame <= 24.0 else 0.0
        bottom.position.x = -1.0 + (_interpolate(bottom_x, frame) if frame <= 24.0 else 0.0)

func _reward_for(day: int) -> Dictionary:
    var months: Dictionary = data.get("months", {})
    var dlist: Array = months.get(str(displayed_month), [])
    return dlist[day - 1] as Dictionary if day >= 1 and day <= dlist.size() else {}

func _reward_quantity(rec: Dictionary) -> int:
    var iid: int = int(rec.get("item_id", 0))
    if iid > 1300000000:
        return iid - 1300000000
    if iid > 1200000000:
        return iid - 1200000000
    if iid > 1100000000:
        return iid - 1100000000
    return int(rec.get("quantity", 0))

func _populate() -> void:
    var months: Dictionary = data.get("months", {})
    var dlist: Array = months.get(str(displayed_month), [])
    var title: Node = page.find_child("labTitle_SignIn", true, false)
    if title is Label:
        (title as Label).text = "%d月签到奖励" % displayed_month
    for day in range(1, dlist.size() + 1):
        var item: Control = _find_item(day)
        if item == null:
            continue
        var rec: Dictionary = dlist[day - 1] as Dictionary
        var ids: Dictionary = data.get("items", {})
        var detail: Dictionary = ids.get(str(int(rec.get("item_id", 0))), {})
        var icon_path: String = str(detail.get("runtime_icon", ""))
        var ground_path: String = str(detail.get("ground_frame", ""))
        var color_path: String = str(detail.get("color_frame", ""))
        var grd: Control = _under(item,"idGround")
        var head: Control = _under(item,"idHeadImage")
        var color: Control = _under(item,"idColor")
        if grd != null:
            _ensure_sprite(grd, ground_path, Vector2(55, 55))
            if grd.get_node_or_null("idRecipeBg") == null:
                var recipe_bg := Control.new()
                recipe_bg.name = "idRecipeBg"
                recipe_bg.visible = false
                grd.add_child(recipe_bg)
        if head != null:
            _ensure_sprite(head, icon_path, Vector2(55, 55))
        if color != null:
            _ensure_sprite(color, color_path, Vector2(55, 55))
        var quantity: Control = _under(item,"idSelfQuantity")
        if quantity != null:
            _ensure_quantity(quantity, "x%d" % _reward_quantity(rec))
        var multi: Control = _under(item,"idMulti")
        if multi != null:
            var vip: int = int(rec.get("vip", 0))
            var mult: int = int(rec.get("vip_multiple", 1))
            if vip != 0 and mult != 1:
                _ensure_sprite(multi, "UIPlay/SignIn/v_%d_%d.png" % [vip, mult], Vector2(33, 35))
                multi.visible = true
            else:
                multi.visible = false
        var taken: bool = day - 1 < int(state.get("step", 0))
        var can_take: bool = (day - 1 == int(state.get("step", 0))) and not bool(state.get("signed_in", false))
        var cover: Control = _under(item,"idCover")
        var taken_node: Control = _under(item,"idTaken")
        var can_node: Control = _under(item,"idCanTake")
        if cover != null: cover.visible = taken
        if taken_node != null: taken_node.visible = taken
        if can_node != null: can_node.visible = can_take
        item.tooltip_text = "%d日 %s ×%d" % [day, str(detail.get("config_name", "奖励")), _reward_quantity(rec)]
        var cb: Callable = Callable(self, "_on_item_pressed").bind(day)
        var click: BaseButton = item as BaseButton
        if click != null and not click.pressed.is_connected(cb):
            click.pressed.connect(cb)
        if day == 3 or day == 7:
            _add_effect(item)
        if can_take and can_node != null:
            var pulse: Tween = create_tween()
            pulse.set_loops()
            pulse.tween_property(can_node, "modulate:a", 0.0, 0.5)
            pulse.tween_property(can_node, "modulate:a", 1.0, 0.5)
            claimable_pulses[day] = pulse
    print("R0.10A6_SIGNIN_RUNTIME_READY month=%d rows=%d assets_missing=%d" % [displayed_month, dlist.size(), resource_errors.size()])

func _refresh_states() -> void:
    for key in claimable_pulses:
        var tw: Tween = claimable_pulses[key] as Tween
        if tw != null and tw.is_running():
            tw.kill()
    claimable_pulses.clear()
    var months: Dictionary = data.get("months", {})
    var dlist: Array = months.get(str(displayed_month), [])
    for day in range(1, dlist.size() + 1):
        var item: Control = _find_item(day)
        if item == null: continue
        var taken: bool = day - 1 < int(state.get("step", 0))
        var can_take: bool = day - 1 == int(state.get("step", 0)) and not bool(state.get("signed_in", false))
        var cover: Control = _under(item,"idCover")
        var taken_node: Control = _under(item,"idTaken")
        var can_node: Control = _under(item,"idCanTake")
        if cover != null:cover.visible = taken
        if taken_node != null:taken_node.visible = taken
        if can_node != null:
            can_node.visible = can_take
            can_node.modulate.a = 1.0
            if can_take:
                var pulse: Tween = create_tween()
                pulse.set_loops()
                pulse.tween_property(can_node,"modulate:a",0.0,0.5)
                pulse.tween_property(can_node,"modulate:a",1.0,0.5)
                claimable_pulses[day] = pulse

func _save_asset_claim(prepared: Dictionary) -> bool:
    if audit_mode:
        return false
    var result: Dictionary = _asset_receipts.call("commit", SAVE_PATH, _asset_snapshot, prepared)
    if not bool(result.get("ok", false)):
        print("A10S_SIGNIN_RECEIPT_BLOCKED reason=" + str(result.get("reason", "UNKNOWN")))
        if result.get("reason") == "POSTCOMMIT_UNCERTAIN_REOPEN_REQUIRED":
            _asset_snapshot = {"ok":false}
        return false
    _asset_snapshot = result["snapshot"]
    print("A10S_SIGNIN_RECEIPT_COMMITTED key=" + str(result["receipt_key"]))
    return true

func _refresh_local_assets() -> void:
    _local_assets.call("load_receipt_snapshot", _asset_snapshot)
    var report: Dictionary = _local_assets.call("status")
    print("A10T_FORMAL_ASSETS ok=%s cards=%s items=%s chips=%s" % [str(report.get("ok",false)),str(report.get("cards",0)),str(report.get("item_kinds",0)),str(report.get("chip_kinds",0))])

func local_asset_status() -> Dictionary:
    if not _asset_receipts.call("_same_disk", SAVE_PATH, _asset_snapshot):
        return {"ok":false,"reason":"STALE_DISK_REOPEN_REQUIRED"}
    return _local_assets.call("status")

func local_currency_account_status() -> Dictionary:
    if not local_asset_status().get("ok",false):
        return {"ok":false,"reason":"LOCAL_ASSET_UNAVAILABLE","spendable":false}
    return _asset_receipts.call("currency_status", _asset_snapshot.get("state", {}))

func local_card_state_status() -> Dictionary:
    var report: Dictionary = local_asset_status()
    if not report.get("ok",false):
        return {"ok":false,"reason":"LOCAL_ASSET_UNAVAILABLE","gameplay_authorized":false}
    return {"ok":true,"transaction_count":report.get("card_state_transactions",0),"cards":report.get("cards",0),"gameplay_authorized":false,"equipment_authorized":false,"master_blocked":14}

func local_equipment_response_status() -> Dictionary:
    var report: Dictionary = local_asset_status()
    if not report.get("ok",false):
        return {"ok":false,"reason":"LOCAL_ASSET_UNAVAILABLE","gameplay_authorized":false}
    return {"ok":true,"transactions":report.get("equipment_transactions",0),"fabaos":report.get("equipment_count",0),"authority":"UNVERIFIED_LOCAL_RESPONSE_ONLY","gameplay_authorized":false,"master_blocked":14}

func local_earned_card_ids() -> Array:
    if not local_asset_status().get("ok",false):
        return []
    return _local_assets.call("card_ids")

func local_earned_card(instance_id: int) -> Dictionary:
    if not local_asset_status().get("ok",false):
        return {"ok":false,"reason":"LOCAL_ASSET_UNAVAILABLE"}
    return _local_assets.call("card",instance_id)

func local_earned_item_quantity(item_id: int) -> Dictionary:
    if not local_asset_status().get("ok",false):
        return {"ok":false,"reason":"LOCAL_ASSET_UNAVAILABLE"}
    return _local_assets.call("item_quantity",item_id)

func asset_receipt_status() -> Dictionary:
    if not bool(_asset_snapshot.get("ok", false)):
        return {"ok":false,"reason":"SAVE_INVALID_OR_CHANGED"}
    return _asset_receipts.call("summary", state)

func _notice(message: String) -> void:
    # R0.10A6G_BROCAST_NONMODAL_READY
    # UISignIn.lua uses Brocast:ShowMessage(text, "red"), NOT an AcceptDialog.
    # This is a nonmodal behavioral translation, not a pixel-certified Cocos
    # broadcast renderer (original Brocast native source is not yet available).
    if audit_mode:
        return
    if page == null:
        return
    var existing: Node = page.get_node_or_null("R010A6G_BroadcastToast")
    if existing != null:
        page.remove_child(existing)
        existing.queue_free()
    var banner: Control = Control.new()
    banner.name = "R010A6G_BroadcastToast"
    banner.position = Vector2(40, 115)
    banner.size = Vector2(560, 52)
    banner.z_index = 850
    banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
    banner.set_meta("original_call", "Brocast:ShowMessage")
    banner.set_meta("original_color", "red")
    page.add_child(banner)
    var words: Label = Label.new()
    words.name = "idBroadcastText"
    words.position = Vector2.ZERO
    words.size = banner.size
    words.text = message
    words.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    words.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    words.mouse_filter = Control.MOUSE_FILTER_IGNORE
    words.add_theme_font_size_override("font_size", 24)
    words.add_theme_color_override("font_color", Color(1.0, 0.26, 0.23))
    words.add_theme_color_override("font_shadow_color", Color.BLACK)
    words.add_theme_constant_override("shadow_offset_x", 2)
    words.add_theme_constant_override("shadow_offset_y", 2)
    banner.add_child(words)
    var fade: Tween = page.create_tween()
    fade.tween_interval(2.0)
    fade.tween_property(banner, "modulate:a", 0.0, 0.4)
    fade.tween_callback(Callable(banner, "queue_free"))

func _on_item_pressed(day: int) -> void:
    if audit_mode:return
    var rec: Dictionary = _reward_for(day)
    if rec.is_empty():return
    var iid: int = int(rec.get("item_id", 0))
    var all_items: Dictionary = data.get("items", {})
    var detail: Dictionary = all_items.get(str(iid), {})
    if day - 1 == int(state.get("step", 0)):
        if bool(state.get("signed_in",false)):
            _notice("你今日已经签到过了，明天再来吧")
            return
        var now: Dictionary = _effective_date()
        if int(now.get("year",0)) != effective_year or int(now.get("month",0)) != displayed_month or int(now.get("day",0)) != effective_day or not bool(_asset_snapshot.get("ok", false)):
            _notice("签到数据已变化，请重新打开签到页面。")
            return
        var proposed: Dictionary = state.duplicate(true)
        proposed["step"] = int(proposed.get("step", 0)) + 1
        proposed["signed_in"] = true
        proposed["last_claim_day"] = effective_day
        var quantity: int = _reward_quantity(rec)
        var typ: int = int(detail.get("runtime_type", -1))
        if typ == 3:
            proposed["money"] = int(proposed.get("money", 0)) + quantity
        elif typ == 4:
            proposed["gold"] = int(proposed.get("gold", 0)) + quantity
        else:
            var inv: Dictionary = proposed.get("items", {}).duplicate(true)
            inv[str(iid)] = int(inv.get(str(iid), 0)) + quantity
            proposed["items"] = inv
        var prepared: Dictionary = _asset_receipts.call("prepare", state, proposed, iid, typ, quantity, effective_day)
        if not bool(prepared.get("ok", false)):
            print("A10S_SIGNIN_RECEIPT_BLOCKED reason=" + str(prepared.get("reason", "UNKNOWN")))
            _notice("签到数据已变化，请重新打开签到页面。")
            return
        if _save_asset_claim(prepared):
            state = prepared["state"]
            _refresh_local_assets()
            _refresh_states()
            _open_native_reward(rec, detail, quantity)
        else:
            _notice("保存未确认，请重新打开签到页面核对。")
        return
    var name: String = str(detail.get("config_name", "未知奖励"))
    _open_native_detail(rec, detail, _reward_quantity(rec))

func _audit_dump() -> void:
    await get_tree().process_frame
    await get_tree().process_frame
    var months: Dictionary = data.get("months", {})
    var dlist: Array = months.get(str(displayed_month), [])
    var found: int = 0
    var icons: int = 0
    var labels: int = 0
    var vip_count: int = 0
    var wrong: Array[String] = []
    var geometry_rows: Array[Dictionary] = []
    var timeline_sprites: int = 0
    for e in effects:
        for key in ["white", "edge", "bottom"]:
            var spr: TextureRect = e[key] as TextureRect
            if spr != null and spr.texture != null:
                timeline_sprites += 1
    for i in range(1, dlist.size() + 1):
        var item: Control = _find_item(i)
        if item == null:
            wrong.append("day %d node missing" % i)
            continue
        found += 1
        var par: Node = item.get_parent()
        geometry_rows.append({"day":i,"parent":str(par.name) if par != null else "",
            "position":[item.position.x,item.position.y],"size":[item.size.x,item.size.y],
            "scale":[item.scale.x,item.scale.y],"pivot":[item.pivot_offset.x,item.pivot_offset.y]})
        var head: Control = _under(item,"idHeadImage")
        if head != null and head.get_node_or_null("A6Visual") is TextureRect:
            var vis: TextureRect = head.get_node("A6Visual") as TextureRect
            if vis.texture != null:icons += 1
        var q: Control = _under(item,"idSelfQuantity")
        if q != null and q.get_node_or_null("A6Label") is Label:
            labels += 1
        var vip: Control = _under(item,"idMulti")
        if vip != null and vip.visible:vip_count += 1
    var output: Dictionary = {"month":displayed_month,"days":dlist.size(),"reward_nodes":found,
        "icons":icons,"quantities":labels,"vip_visible":vip_count,
        "effect_instances":effects.size(),"timeline_sprites":timeline_sprites,"resource_errors":resource_errors,
        "incomplete":wrong,"geometry_rows":geometry_rows,"save_mutated":false,"full_original_certified":false,
        "unsupported_parity":["Cocos pixel stencil", "original server anti-replay handler", "native reward popup and item desc routes"]}
    print("R010A6_AUDIT_JSON_BEGIN")
    print(JSON.stringify(output))
    print("R010A6_AUDIT_JSON_END")
    get_tree().quit()


# A6D: route selection is original UISignIn.lua/GetItemType/IsPacketItem, not GUI-label heuristics.
func _open_native_reward(rec: Dictionary, detail: Dictionary, quantity: int) -> void:
    var panel: Control = R010A6D_DIALOGS.new()
    page.add_child(panel)
    panel.call("show_reward", page, rec, detail, quantity)

func _open_native_detail(rec: Dictionary, detail: Dictionary, quantity: int) -> void:
    var typ: int = int(detail.get("runtime_type", -1))
    if typ != 0 and typ != 1 and typ != 2:
        # UISignIn.lua has no CardDesc/FabaoDesc/ItemDesc route for numeric currency types.
        return
    var panel: Control = R010A6D_DIALOGS.new()
    page.add_child(panel)
    panel.call("show_item", page, rec, detail, quantity)
