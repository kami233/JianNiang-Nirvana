extends Control

# R0.10A6D: source-backed native UI routes, one dialog per click.
# The route and top-level scene geometry come from UIRP/UIItemDesc/UICardDesc XML.
# Full descendant parity remains gated until every dynamic component is implemented.
const CONFIG_PATH: String = "res://legacy_ui/signin_a6d_dialogs.json"
const FONT_30: String = "res://legacy_res/UIFont/30haohan.fnt"
const FONT_20: String = "res://legacy_res/UIFont/zhujiemiantili20haowei.fnt"
# R0.10A6F_ITEMDESC_NATIVE_LIST: exact structured path rows and Cocos 470x80 cell semantics

var host: Control
var config: Dictionary = {}
var route: String = ""
var source_item_id: int = 0
var source_quantity: int = 0
var resources_missing: Array[String] = []
var opened_subroute: String = ""
var content: Control

func _texture(path: String) -> Texture2D:
    if path.is_empty():
        return null
    var converted: String = "res://legacy_res/" + path.trim_prefix("Res/")
    if not ResourceLoader.exists(converted):
        if not resources_missing.has(path):
            resources_missing.append(path)
        return null
    var res: Resource = load(converted)
    if res is Texture2D:
        return res as Texture2D
    if not resources_missing.has(path):
        resources_missing.append(path)
    return null

func _scene(host_page: Control, kind: String) -> void:
    host = host_page
    route = kind
    var current: Vector2 = host_page.size
    if current.x < 600.0 or current.y < 800.0:
        current = Vector2(640, 1138)
    position = Vector2.ZERO
    size = current
    mouse_filter = Control.MOUSE_FILTER_STOP
    z_index = 400
    name = "A6D_Native_" + kind
    var file: FileAccess = FileAccess.open(CONFIG_PATH, FileAccess.READ)
    if file != null:
        var decoded: Variant = JSON.parse_string(file.get_as_text())
        if typeof(decoded) == TYPE_DICTIONARY:
            config = decoded as Dictionary
    var cover := TextureRect.new()
    cover.name = "idNewPassBack" if kind == "ItemDesc" else "RP_ScreenCover" if kind == "RP" else "DialogScreenCover"
    cover.position = Vector2.ZERO
    cover.size = current
    cover.texture = _texture("Res/UIPlay/screencover.png")
    cover.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    cover.stretch_mode = TextureRect.STRETCH_SCALE
    cover.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(cover)
    if cover.texture == null:
        var dark := ColorRect.new()
        dark.color = Color(0.0, 0.0, 0.0, 0.82)
        dark.position = Vector2.ZERO
        dark.size = current
        dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
        add_child(dark)
    # The RP original root handles background touch; other pages use close/back.
    if kind == "RP":
        cover.gui_input.connect(_backdrop_input)

func _backdrop_input(ev: InputEvent) -> void:
    if ev is InputEventMouseButton and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT and (ev as InputEventMouseButton).pressed:
        _close()

func _sprite(parent: Control, node_name: String, path: String, pos: Vector2, bounds: Vector2 = Vector2.ZERO, order: int = 0) -> TextureRect:
    var s := TextureRect.new()
    s.name = node_name
    s.texture = _texture(path)
    s.position = pos
    s.size = bounds if bounds != Vector2.ZERO else (s.texture.get_size() if s.texture != null else Vector2.ZERO)
    s.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    s.stretch_mode = TextureRect.STRETCH_SCALE if bounds != Vector2.ZERO else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    s.mouse_filter = Control.MOUSE_FILTER_IGNORE
    s.z_index = order
    parent.add_child(s)
    return s

func _a6g_scale9(parent: Control, nm: String, path: String, pos: Vector2, bounds: Vector2, margin_x: int, margin_y: int) -> NinePatchRect:
    # XML Scale9Sprite -> Godot NinePatchRect. Margins derived from edge artwork,
    # not certified as byte-identical to the unavailable native CCLReader caps.
    var box: NinePatchRect = NinePatchRect.new()
    box.name = nm
    box.position = pos
    box.size = bounds
    box.texture = _texture(path)
    box.patch_margin_left = margin_x
    box.patch_margin_right = margin_x
    box.patch_margin_top = margin_y
    box.patch_margin_bottom = margin_y
    box.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(box)
    return box

func _label(parent: Control, nm: String, value: String, pos: Vector2, bounds: Vector2, pt: int, clr: Color = Color.WHITE, fnt: String = "") -> Label:
    var l := Label.new()
    l.name = nm
    l.text = value
    l.position = pos
    l.size = bounds
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    l.add_theme_font_size_override("font_size", pt)
    l.add_theme_color_override("font_color", clr)
    if not fnt.is_empty() and ResourceLoader.exists(fnt):
        var f: Resource = load(fnt)
        if f is Font:
            l.add_theme_font_override("font", f as Font)
    l.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(l)
    return l

func _button(parent: Control, nm: String, text: String, position_xy: Vector2, sz: Vector2, path: String, pressed_path: String, action: Callable) -> TextureButton:
    var b := TextureButton.new()
    b.name = nm
    b.texture_normal = _texture(path)
    b.texture_pressed = _texture(pressed_path) if not pressed_path.is_empty() else b.texture_normal
    b.ignore_texture_size = true
    b.stretch_mode = TextureButton.STRETCH_SCALE
    b.position = position_xy
    b.size = sz
    b.mouse_filter = Control.MOUSE_FILTER_STOP
    b.pressed.connect(action)
    parent.add_child(b)
    if not text.is_empty():
        var title: Label = _label(b, "ButtonLabel", text, Vector2.ZERO, sz, 28, Color.WHITE, FONT_30)
        title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    return b

func _base_card(parent: Control, name: String, detail: Dictionary, qty: int, pos: Vector2) -> Control:
    var item := Control.new()
    item.name = name
    item.position = pos
    item.size = Vector2(110, 110)
    item.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(item)
    _sprite(item, "idBack", "Res/UIPlay/110x110card.png", Vector2.ZERO, Vector2(110,110))
    _sprite(item, "idGround", str(detail.get("ground_frame", "")), Vector2.ZERO, Vector2(110,110))
    _sprite(item, "idHeadImage", str(detail.get("runtime_icon", "")), Vector2(5,5), Vector2(100,100))
    _sprite(item, "idColor", str(detail.get("color_frame", "")), Vector2.ZERO, Vector2(110,110))
    var lab: Label = _label(item, "idQuantity", "x%d" % qty, Vector2(0,80), Vector2(103,25), 18, Color.WHITE, FONT_20)
    lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    return item

func _close() -> void:
    queue_free()

func _start_subdialog(reward: Dictionary, detail: Dictionary, qty: int) -> void:
    if host == null:
        return
    var script: GDScript = load("res://scripts/signin_a6d_dialogs.gd") as GDScript
    var n: Control = script.new() as Control
    if n == null:
        return
    host.add_child(n)
    n.call("show_item", host, reward, detail, qty, true)
    opened_subroute = str(n.get("route"))

# Original: Model/Play/RP/UIRP.xml + ShowByPackage; one reward uses idPrize1 at x=300.
# The network packet is replaced by the known one-item local reward, never claimed to be the original server packet.
func show_reward(host_page: Control, reward: Dictionary, detail: Dictionary, qty: int) -> void:
    _scene(host_page, "RP")
    source_item_id = int(reward.get("item_id", 0))
    source_quantity = qty
    var center: Vector2 = size * 0.5
    content = Control.new()
    content.name = "RP_600x400"
    content.size = Vector2(600, 400)
    content.position = center - content.size * 0.5
    content.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(content)
    var panel: TextureRect = _sprite(content, "k-scale3", "Res/UIPlay/k-scale3.png", Vector2.ZERO)
    panel.position = Vector2(300, 0) - Vector2(panel.size.x * 0.5, 0)
    var title_tex: TextureRect = _sprite(content, "idBottomBack", "Res/UIPlay/biaotidikuang.png", Vector2.ZERO)
    title_tex.position = Vector2(300 - title_tex.size.x * 0.5, 16 - title_tex.size.y)
    var title: Label = _label(content, "idName", "签到奖励", Vector2(175, 10), Vector2(250,45), 30, Color.WHITE, FONT_30)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    _label(content, "idDesc", "恭喜你获得签到奖励", Vector2(65, 44), Vector2(470,55), 25, Color("ffda46"))
    var item := _base_card(content, "idPrize1", detail, qty, Vector2(245, 109))
    var click := Button.new()
    click.name = "idPrize1_Interaction"
    click.flat = true
    click.position = Vector2.ZERO
    click.size = Vector2(110,110)
    click.mouse_filter = Control.MOUSE_FILTER_STOP
    click.pressed.connect(_start_subdialog.bind(reward, detail, qty))
    item.mouse_filter = Control.MOUSE_FILTER_PASS
    item.add_child(click)
    _button(content, "idGetPrize", "确 定", Vector2(213, 281), Vector2(174,68),
        "Res/UIPlay/btn-1-nor.png", "Res/UIPlay/btn-1-sel.png", Callable(self,"_close"))

func _detail_data(item_id: int) -> Dictionary:
    var d: Dictionary = config.get("details", {})
    return d.get(str(item_id), {}) as Dictionary

# Route semantics from UISignIn.lua: CARD=0, FABAO=1, ITEM=2, packet predicate ID range.
func show_item(host_page: Control, reward: Dictionary, detail: Dictionary, qty: int, from_rp: bool = false) -> void:
    var iid: int = int(reward.get("item_id", 0))
    source_item_id = iid
    source_quantity = qty
    var typ: int = int(detail.get("runtime_type", -1))
    var selected: String = ""
    if typ == 0:
        selected = "CardDesc"
    elif typ == 1:
        var raw_data: Dictionary = _detail_data(iid)
        var element: String = str(raw_data.get("element_type", ""))
        selected = "AssistantDesc" if from_rp and element in ["xb", "yb", "tb"] else "FabaoDesc"
    elif typ == 2:
        selected = "PacketItem" if not from_rp and iid >= 100000 and iid < 400000000 else "ItemDesc"
    else:
        # Original UISignIn.lua has no detail route for currency types 3..7.
        queue_free()
        return
    _scene(host_page, selected)
    var info: Dictionary = _detail_data(iid)
    if selected == "ItemDesc":
        # A10M: source metadata + read-only current SignIn ledger; no global inventory claim.
        var adapter: RefCounted = preload("res://scripts/original_brain/original_formal_itemdesc_readonly_stage53.gd").new()
        var runtime: Node = host_page.get_node_or_null("R010A6_SignInRuntime")
        var ledger: Variant = runtime.get("state") if is_instance_valid(runtime) else null
        var view: Dictionary = adapter.call("resolve_item", iid, ledger)
        set_meta("a10m_item_model_view", view)
        if bool(view.get("metadata_ok", false)):
            var bound_detail: Dictionary = detail.duplicate(true)
            var bound_info: Dictionary = info.duplicate(true)
            bound_detail["config_name"] = view["name"]
            bound_info["c_desc"] = view["desc"]
            bound_info["c_get"] = view["c_get"]
            _show_item_desc(bound_detail, bound_info, qty)
            print("A10M_FORMAL_ITEMDESC_BOUND id=%d metadata=%s ledger=%s" % [iid, view["metadata_source"], view["ledger_status"]])
        else:
            _show_item_desc(detail, info, qty)
            print("A10M_FORMAL_ITEMDESC_FALLBACK id=%d reason=%s" % [iid, view.get("reason", "UNKNOWN")])
    elif selected == "CardDesc":
        _show_card_desc(detail, info)
    elif selected == "PacketItem":
        _show_packet_desc(detail, info)
    else:
        _show_other_desc(detail, info)

func _a6f_getpath_rows(meta: Dictionary) -> Array:
    # The table is derived from the original SetLinkNameText() parser, not raw bracket text.
    # Refuse to reuse a stale row table if c_get has changed.
    var id_text: String = str(source_item_id)
    var raw: String = str(meta.get("c_get", ""))
    var file: FileAccess = FileAccess.open("res://legacy_ui/signin_a6f_getpaths.json", FileAccess.READ)
    if file != null:
        var parsed: Variant = JSON.parse_string(file.get_as_text())
        if typeof(parsed) == TYPE_DICTIONARY:
            var items: Dictionary = (parsed as Dictionary).get("items", {}) as Dictionary
            if items.has(id_text):
                var record: Dictionary = items[id_text] as Dictionary
                if str(record.get("raw", "")) == raw:
                    return record.get("rows", []) as Array
    var result: Array = []
    var regex: RegEx = RegEx.new()
    if regex.compile("【(.*?)】(.*?)【(.*?)】") != OK:
        return result
    var counter: int = 0
    for match_item in regex.search_all(raw):
        counter += 1
        var dest: String = (match_item as RegExMatch).get_string(1)
        var display: String = (match_item as RegExMatch).get_string(2)
        result.append({"index": counter, "link": dest, "name": display,
            "clickable": not dest.is_empty()})
    return result

func _a6f_path_go(link: String, display_name: String) -> void:
    # ItemDesc UIItemDesc.lua: LinkOnTouch -> linkfunc -> RemoveSelf.
    # Only CHECKIN already exists in this reconstructed Godot project.
    # Missing routes are observable BLOCKED, never fake navigations.
    var destination: String = link
    var available: bool = destination == "CHECKIN"
    var action: String = "RETURN_EXISTING_SIGNIN" if available else "BLOCKED_DESTINATION_NOT_IMPLEMENTED"
    if host != null:
        host.set_meta("a6f_last_path_request", {"target": destination,
            "display": display_name, "action": action,
            "from_item_id": source_item_id})
    if available:
        _close()
        return
    var hint: Label = null
    if content != null:
        hint = content.get_node_or_null("idPathRouteStatus") as Label
    if hint != null:
        hint.text = "原版入口尚未移植：" + display_name
        hint.visible = true

func _a6f_make_cell(list: VBoxContainer, entry: Dictionary, number: int) -> Control:
    # Source: UIItemDescListCell.xml, TableViewCell=470x80.
    var cell: Control = Control.new()
    cell.name = "UIItemDescListCell_%02d" % number
    cell.custom_minimum_size = Vector2(470, 80)
    cell.size = Vector2(470, 80)
    cell.mouse_filter = Control.MOUSE_FILTER_PASS
    cell.set_meta("original_template", "Model/Play/ItemDesc/UIItemDescListCell.xml")
    cell.set_meta("t_link", str(entry.get("link", "")))
    cell.set_meta("t_name", str(entry.get("name", "")))
    list.add_child(cell)

    var desc: Label = _label(cell, "idHeadDesc", str(entry.get("name", "")),
        Vector2(30, 25), Vector2(470, 80), 25, Color.WHITE)
    desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    desc.autowrap_mode = TextServer.AUTOWRAP_OFF

    var path: String = str(entry.get("link", ""))
    var display_name: String = str(entry.get("name", ""))
    var go: TextureButton = TextureButton.new()
    go.name = "idGo"
    go.texture_normal = _texture("Res/UIPlay/btn-2-nor.png")
    go.texture_pressed = _texture("Res/UIPlay/btn-2-sel.png")
    go.texture_disabled = _texture("Res/UIPlay/btn-2-dis.png")
    go.ignore_texture_size = true
    go.stretch_mode = TextureButton.STRETCH_SCALE
    go.position = Vector2(300, 20)
    go.size = Vector2(114, 38)
    go.mouse_filter = Control.MOUSE_FILTER_STOP
    go.visible = not path.is_empty()
    if go.visible:
        go.pressed.connect(func():
            var _rt := go.get_tree().current_scene
            var _txt_all := ""
            for _c in go.get_parent().get_children():
                if _c is Label: _txt_all += (_c as Label).text
            (_a6f_path_go.bind(path, display_name)).call()
            if _rt != null:
                if ("豪夺" in _txt_all or "掠夺" in _txt_all) and _rt.has_method("_open_stage9k_plunder"): _rt.call_deferred("_open_stage9k_plunder")
                elif ("复兴" in _txt_all or "冀望" in _txt_all) and _rt.has_method("_open_stage9h_repair_battle"): _rt.call_deferred("_open_stage9h_repair_battle")
                elif ("幻海" in _txt_all or "试炼" in _txt_all) and _rt.has_method("_open_stage9l_huanhai"): _rt.call_deferred("_open_stage9l_huanhai")
                elif ("约束" in _txt_all or "炮华" in _txt_all) and _rt.has_method("_open_stage9m_limited_battle"): _rt.call_deferred("_open_stage9m_limited_battle")
                elif ("演武" in _txt_all or "演习" in _txt_all) and _rt.has_method("_open_stage9j_athletics"): _rt.call_deferred("_open_stage9j_athletics")
        )
    cell.add_child(go)
    var title: Label = _label(go, "ButtonLabel", "前 往", Vector2.ZERO, Vector2(114, 38),
        25, Color.WHITE, "res://legacy_res/UIFont/25haohan.fnt")
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    title.mouse_filter = Control.MOUSE_FILTER_IGNORE

    var red: TextureRect = _sprite(cell, "idSpriteRed", "Res/UIPlay/num-tip.png", Vector2(397, 20))
    # Original UIItemDescListCell:SetSpriteRedIsVisible() turns this on only for
    # equipment research state. No fabricated player state is available here.
    red.visible = false
    # R0.10A6G7: enforce explicit source XML 470x2 at (-15, 0),
    # converted from left-bottom to Godot top-left (-15, 78).
    # The 100px NinePatch cap is an inherited unverified adapter setting;
    # do not certify original CCLReader capInsets or pixel parity here.
    var divider: NinePatchRect = _a6g_scale9(cell, "idDivider",
        "Res/UIPlay/line2.png", Vector2(-15, 78), Vector2(470, 2), 100, 0)
    divider.set_meta("source_xml", "Model/Play/ItemDesc/UIItemDescListCell.xml")
    divider.set_meta("original_content", Vector2(470, 2))
    divider.set_meta("original_pos", Vector2(-15, 0))
    divider.set_meta("xml_geometry_contract", "R010A6G7_470x2")
    divider.set_meta("native_capInsets_certified", false)
    return cell

func _show_item_desc(detail: Dictionary, meta: Dictionary, qty: int) -> void:
    # R0.10A6G_ITEMDESC_ANCHOR_SCALE9_READY
    # Native XML hierarchy: idBottomBack -> inherited UIWinTitleBase; menu item
    # coordinate is relative to the 600x500 popup, not to its title sprite.
    # R0.10A6F_ITEMDESC_NATIVE_LIST_READY
    # Strictly from UIItemDesc.xml/UISimpleItemBase.xml/UIItemDescListCell.xml.
    # Cocos LeftBottom: content 600x500, idView bottom=30, height=320 => top=150.
    content = Control.new()
    content.name = "idFBDescLayer"
    content.position = size * 0.5 - Vector2(300, 250)
    content.size = Vector2(600, 500)
    content.mouse_filter = Control.MOUSE_FILTER_PASS
    add_child(content)
    _a6g_scale9(content, "idFBDescLayerBack", "Res/UIPlay/kb-scale.png",
        Vector2.ZERO, Vector2(600, 500), 40, 24)
    # Original Sprite: Top(0,-16), Anchor(0.5,0), frame 316x55.
    var title_bg: TextureRect = _sprite(content, "idBottomBack",
        "Res/UIPlay/biaotidikuang.png", Vector2.ZERO)
    title_bg.position = Vector2((600.0 - title_bg.size.x) / 2.0,
        16.0 - title_bg.size.y)
    # Original LabelBMFont inherits UIWinTitleBase and is CENTERED IN idBottomBack.
    var title: Label = _label(title_bg, "idTitle", "获取途径", Vector2.ZERO,
        title_bg.size, 30, Color.WHITE, FONT_30)
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    title.scale = Vector2(0.9, 0.9)
    title.position = title_bg.size * 0.05
    title.set_meta("source_inherit", "/Model/Play/UIWinTitleBase")

    # ItemBase menu reference: Top(-180,0), MenuItem LeftBottom(0,-16%).
    # Original Menu anchor semantics need runtime verification; retain source trace.
    var card: Control = _base_card(content, "idHeadImage", detail, qty, Vector2(70, 28))
    card.set_meta("source_relative_pos", {"menu": "Top(-180,0)", "item": "LeftBottom(0,-16%)"})
    card.set_meta("original_inherit", "/Model/Play/UIItemBase")
    var fabao_card: Control = Control.new()
    fabao_card.name = "idHeadImage_fabao"
    fabao_card.position = card.position
    fabao_card.size = Vector2(110, 110)
    fabao_card.visible = false
    fabao_card.set_meta("original_inherit", "/Model/Play/UIMaterialItemBase")
    content.add_child(fabao_card)

    var name_label: Label = _label(content, "idName", str(detail.get("config_name", "")),
        Vector2(190, 20), Vector2(370, 40), 25, Color("ffeabd"))
    name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    # Cocos LeftBottom(185,380) + anchor(0,0.5) + Dim(300,110)
    var desc_label: Label = _label(content, "idDesc", str(meta.get("c_desc", "")),
        Vector2(185, 65), Vector2(300, 110), 20)
    desc_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

    var count_desc: Label = _label(content, "idCountDes", "持有数量：", Vector2(192, 75),
        Vector2(120, 35), 20)
    count_desc.visible = false
    var count_label: Label = _label(content, "idCount", str(qty), Vector2(300, 75),
        Vector2(90, 35), 20)
    count_label.visible = false

    # Scale9Sprite Center(0,100), Anchor(0.5,1) => top-left (65,150).
    _a6g_scale9(content, "idDiKuangGet", "Res/UIPlay/EquipList/dikuang4.png",
        Vector2(65, 150), Vector2(470, 320), 18, 18)
    var viewport: ScrollContainer = ScrollContainer.new()
    viewport.name = "idView"
    viewport.position = Vector2(80, 150)
    viewport.size = Vector2(470, 320)
    viewport.mouse_filter = Control.MOUSE_FILTER_STOP
    viewport.clip_contents = true
    content.add_child(viewport)

    var list: VBoxContainer = VBoxContainer.new()
    list.name = "idItemView"
    list.add_theme_constant_override("separation", 0)
    list.custom_minimum_size = Vector2(470, 320)
    list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    list.mouse_filter = Control.MOUSE_FILTER_PASS
    viewport.add_child(list)

    var rows: Array = _a6f_getpath_rows(meta)
    # R0.10A6G7: source XML has NO optical balance spacers.
    # Native TableView fill/start-order remains unproven; VBox top-start
    # is the explicit current adapter fallback, NOT original certification.
    for i in range(rows.size()):
        var record: Dictionary = rows[i] as Dictionary
        _a6f_make_cell(list, record, i + 1)
    list.set_meta("r010a6g7_no_fabricated_balance", true)
    list.set_meta("native_tableview_fill_certified", false)
    list.set_meta("cell_template", "UIItemDescListCell")
    list.set_meta("cell_size", Vector2(470, 80))
    list.set_meta("row_count", rows.size())
    var guide: Control = Control.new()
    guide.name = "idTGUIDE_FABAOUPGRADE_8"
    guide.size = Vector2(125, 50)
    guide.visible = false
    guide.mouse_filter = Control.MOUSE_FILTER_IGNORE
    list.add_child(guide)

    var route_status: Label = _label(content, "idPathRouteStatus", "", Vector2(95, 455),
        Vector2(420, 28), 16, Color("ffbb77"))
    route_status.visible = false
    _button(content, "idBack", "", Vector2(510, -12), Vector2(75, 77),
        "Res/UIPlay/btn-closedlg.png", "", Callable(self, "_close"))

func _show_card_desc(detail: Dictionary, meta: Dictionary) -> void:
    # A8C formal route: only certified original November Day-3 Ninghai (156502004).
    # Other reward cards keep their existing route; never display Ninghai as Pinghai.
    if source_item_id == 156502004:
        if _a8c_open_certified_carddesc():
            return
    if OS.get_environment("JN_MAINLINE_R4_GM") == "1" and OS.get_environment("JN_R10C_STAGE7_LIVE") == "1" and source_item_id >= 100000000 and source_item_id < 200000000:
        if _s8_open_universal_carddesc(source_item_id):
            return
        # On an incomplete renderer installation, preserve the old G7 detail.
        push_warning("A8C source renderer unavailable; keeping original G7 dialog fallback")

    # Original UICardDesc.xml is full-screen; base art uses Cards/Alats/{icon}_0.png.
    var background := _sprite(self, "CardDescOriginalBackdrop", "Res/UIPlay/DeskTop/otherDi.jpg", Vector2.ZERO, size)
    background.z_index = 1
    _sprite(self, "CardDescTitleBar", "Res/UIPlay/FormMain/FormMain_up.png", Vector2(0,0), Vector2(size.x,230), 2)
    var name_label: Label = _label(self,"idTitleLabel","舰 娘",Vector2(150,50),Vector2(340,55),30,Color.WHITE,FONT_30)
    name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    name_label.z_index = 4
    var card_art: String = str(meta.get("card_art", ""))
    if card_art.is_empty():
        card_art = str(detail.get("runtime_icon", ""))
    var img: TextureRect = _sprite(self,"idCardSpr1",card_art,Vector2.ZERO)
    img.scale = Vector2(0.8,0.8)
    img.position = Vector2(size.x*0.5-img.size.x*0.4,size.y*0.5-83-img.size.y*0.4)
    img.z_index = 3
    var mid_label: Label = _label(self,"idMidName",str(detail.get("config_name", "")),Vector2(250,size.y-480),Vector2(360,48),29,Color("f3ffff"))
    mid_label.z_index = 4
    _button(self,"idNewClose","",Vector2(530,25),Vector2(82,82),
        "Res/UIPlay/btn-back.png","",Callable(self,"_close")).z_index = 5

func _show_packet_desc(detail: Dictionary, meta: Dictionary) -> void:
    content = Control.new()
    content.name = "PacketItem_OriginalLayer"
    content.size = Vector2(640,size.y-316)
    content.position = Vector2(0,size.y-83-content.size.y)
    add_child(content)
    _sprite(content,"idWindow","Res/UIPlay/beijing-mid.png",Vector2.ZERO,content.size)
    var title: Label = _label(content,"idTitle","预    览",Vector2(180,0),Vector2(280,55),30,Color.WHITE,FONT_30)
    title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    _label(content,"idPacketMissing","礼包动态列表等待 ItemPackages 配置及 UIPacketItemCell 数据绑定",Vector2(75,120),Vector2(510,150),21)
    _button(content,"idBack","",Vector2(510,12),Vector2(75,77),
        "Res/UIPlay/btn-back.png","",Callable(self,"_close"))

func _show_other_desc(detail: Dictionary, meta: Dictionary) -> void:
    content = Control.new()
    content.name = route + "_OriginalPreview"
    content.size = Vector2(600,600)
    content.position = size*0.5-content.size*0.5
    add_child(content)
    _sprite(content,"Background","Res/UIPlay/beijing-mid.png",Vector2.ZERO,content.size)
    var title: Label = _label(content,"idMainTitle", "装备信息", Vector2(165,10),Vector2(270,48),30,Color.WHITE,FONT_30)
    title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
    _base_card(content,"idHeadImage",detail,source_quantity,Vector2(50,110))
    _label(content,"idName",str(detail.get("config_name","")),Vector2(185,100),Vector2(365,50),25,Color("FFEABD"))
    _label(content,"idDesc",str(meta.get("c_skill_desc", "")),Vector2(185,175),Vector2(360,150),21)
    _button(content,"idBack","",Vector2(500,0),Vector2(75,77),
        "Res/UIPlay/btn-back.png","",Callable(self,"_close"))

# A8C: formal SignIn -> original-source A7ZB presentation adapter.
# Keeping this in the existing dialog guarantees its close returns to SignIn.
func _a8c_open_certified_carddesc() -> bool:
    var script: GDScript = load("res://scripts/a8c_mainline_carddesc.gd") as GDScript
    if script == null:
        push_warning("A8C certified CardDesc source renderer missing")
        return false
    var view: Control = script.new() as Control
    if view == null:
        push_warning("A8C CardDesc could not be instantiated")
        return false
    add_child(view)
    view.connect("return_to_signin", Callable(self, "_close"))
    view.call("setup")
    if view.find_child("OriginalLayer", true, false) == null:
        view.queue_free()
        push_warning("A8C source scene graph unavailable")
        return false
    print("A8C_FORMAL_CARD_ROUTE item_id=" + str(source_item_id) + " visual=A7ZB_SOURCE")
    return true

func _s8_open_universal_carddesc(cid: int) -> bool:
    var cat: RefCounted = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd").new()
    var cfg: Dictionary = cat.call("config", "Cards", cid)
    var desc: Dictionary = cat.call("config", "CardDesc", cid)
    if cfg.is_empty() or desc.is_empty(): return false
    var icon_s: String = str(cfg.get("c_icon", str(cid)))
    var art: String = "Res/Cards/Alats/" + icon_s + "_0.png"
    var ccl = preload("res://scripts/original_brain/original_ccl_runtime.gd")
    if ccl.tex(art) == null: return false
    var slots: Array = []
    for n in range(1, 7):
        var rule: Dictionary = desc.get("slotList", {}).get("$n:" + str(n), {"level_req": 1, "type": "jp"})
        slots.append({"slot": n - 1, "source_rule": rule.duplicate(true), "open": n == 1, "equipped": false, "fabao": {}})
    var hp1: int = maxi(100, int(cfg.get("hp", 500)) + int(cfg.get("hp_grow", 20)))
    var att1: int = maxi(50, int(cfg.get("att", 200)) + int(cfg.get("att_grow", 10)))
    var def1: int = maxi(20, int(cfg.get("def", 100)) + int(cfg.get("def_grow", 5)))
    var projected: Dictionary = {
        "ok": true, "mode": "LOCAL_INSTANCE_DETAIL_READONLY", "live_player": false, "gameplay_authorized": false,
        "instance_id": 0, "card_id": cid, "level": 1, "generation": 13, "token": "SIGNIN_PREVIEW", "a6a_qualified": true, "a6a_portrait": art,
        "renderer_qualified": true, "render_ok": true, "equipped_count": 0, "config": cfg, "desc": desc, "slots": slots,
        "attributes": {"ok": true, "hp": hp1, "att": att1, "def": def1},
        "packet": {"m_card_inst_id": 0, "m_card_id": cid, "m_level": 1, "m_exp": 0, "m_bt_level": 0, "m_NowHp": hp1, "m_NowMaxHp": hp1, "m_NowDamagedState": 0, "m_protected": false, "m_slots": []},
    }
    var rel_proj: Dictionary = preload("res://scripts/original_brain/original_carddesc_relation_readonly_stage93d6t5c1.gd").new().call("project", cid, 0, {}, 0)
    if rel_proj.get("ok", false):
        rel_proj["generation"] = 13; rel_proj["token"] = "SIGNIN_PREVIEW"
        projected["t5c1_relation"] = rel_proj
    var view: Control = preload("res://scripts/original_brain/original_a6a_card_state_equipment_view_stage91a6a.gd").new()
    if not view.call("configure_instance", projected): view.free(); return false
    view.z_index = 20
    add_child(view)
    view.connect("return_to_signin", func(): _close())
    view.call("setup")
    return true
