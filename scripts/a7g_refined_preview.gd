extends "res://scripts/card_static_preview.gd"

# A7G real-source visual/runtime experiment on top of A7E1's immutable
# 12/12 static lab baseline. NEVER changes owned card, formation or SignIn.
const FX_SCRIPT = preload("res://scripts/a7g_timeline_fx.gd")
var detail_scroll: ScrollContainer
var detail_content: Control
var _photo_overlay: Control
var _photo_open: bool = false
var _slot_nodes: Array[Control] = []
var _fx_nodes: Array[Control] = []
var _dragging: bool = false
var _drag_start: Vector2 = Vector2.ZERO
var _drag_scroll_origin: int = 0
var _drag_distance: Vector2 = Vector2.ZERO
var _equip_notice: Label
var _screen_toggle: Button

func setup() -> void:
    super.setup()
    name = "A7G_Refined_SourceCardDesc"
    var first: Button = find_child("idPage1", true, false) as Button
    var second: Button = find_child("idPage2", true, false) as Button
    if first != null:
        var tx: Texture2D = _resource("Res/UIPlay/CardDesc/btn_xiangqing_nor.png")
        if tx != null:
            first.icon = tx
            first.text = ""
            first.flat = true
    if second != null:
        var tx: Texture2D = _resource("Res/UIPlay/CardDesc/btn_zhuangbei_nor.png")
        if tx != null:
            second.icon = tx
            second.text = ""
            second.flat = true
    var back: Button = find_child("idNewClose", true, false) as Button
    if back != null:
        var backtx: Texture2D = _resource("Res/UIPlay/btn-back.png")
        if backtx != null:
            back.icon = backtx
            back.flat = true
            back.text = ""
    _build_art_overlay()
    if status_label != null:
        status_label.text = "A7G 源码驱动精装修实验 · 滚轮/上下拖动长卷 · 点击立绘独立查看"

func _build_art_overlay() -> void:
    _photo_overlay = Control.new()
    _photo_overlay.name = "A7G_LabOnlyArtFullScreen"
    _photo_overlay.position = Vector2.ZERO
    _photo_overlay.size = Vector2(640, 1138)
    _photo_overlay.z_index = 500
    _photo_overlay.visible = false
    _photo_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(_photo_overlay)
    _rect(_photo_overlay, "PhotoStage", Vector2.ZERO, Vector2(640, 1138), Color("071c29"))
    var bg: TextureRect = _image(_photo_overlay, "PhotoOriginalBackdrop", "Res/UIPlay/DeskTop/otherDi.jpg", Vector2.ZERO, Vector2(640, 1138))
    bg.modulate = Color(0.55, 0.9, 1.0, 0.72)
    var card: Dictionary = data.get("base_card", {})
    var art: String = "Res/Cards/Alats/" + str(card.get("c_icon", "")) + "_0.png"
    var artnode: TextureRect = _image(_photo_overlay, "PhotoSourceArt", art, Vector2(20, 95), Vector2(600, 875))
    artnode.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    _label(_photo_overlay, "PhotoTruth", "原始立绘 · 独立查看（仅隔离实验台重构）", Vector2(28, 975), Vector2(590, 62), 21)
    _label(_photo_overlay, "PhotoLuaGate", "原 Lua：openScreenPhoto / closeScreenPhoto 入口被 do return end 禁用", Vector2(28, 1040), Vector2(585, 65), 15, Color("d8af8b"))
    _button(_photo_overlay, "PhotoClose", "返回详情 ×", Vector2(480, 22), Vector2(136, 52), _close_art)

func _open_art() -> void:
    if _photo_overlay == null:
        return
    _photo_open = true
    _photo_overlay.visible = true
    print("A7G_ART_ONLY_LAB_OPEN original_lua_gate=disabled")

func _close_art() -> void:
    _photo_open = false
    if _photo_overlay != null:
        _photo_overlay.visible = false

func _activate_page(number: int) -> void:
    _dragging = false
    _slot_nodes.clear()
    _fx_nodes.clear()
    detail_scroll = null
    detail_content = null
    _close_art()
    # Preserve A7E1's four-page data binding, relation 90/3 gate and original
    # 1 -> 2 -> 3 -> 1 swipe logic. Only attribute/equipment rendering changes.
    super._activate_page(number)
    if status_label != null:
        match number:
            1:
                status_label.text = "详情长卷 · 上下滚轮或拖动 · 立绘独立查看仅隔离可用 · 非原版像素认证"
            2:
                status_label.text = "关系静态基线 A7E1 保持 · 90 条候选 / 三个原始关系组"
            3:
                status_label.text = "装备原版六槽 UI 继承 · 动画按 XML 关键帧 · 未拥有卡牌 / 未装备"
            4:
                status_label.text = "故事 F4 实验分支 · 正常 1/2/3 滑动不开放故事页"

func _new_scroll_panel() -> Control:
    detail_scroll = ScrollContainer.new()
    detail_scroll.name = "idNewPathView"
    # Source XML places idNewPathView inside idScrollSprite, distinct from
    # root-level idCardSpr1. Only the lower information sheet scrolls.
    detail_scroll.position = Vector2(0, 370)
    detail_scroll.size = Vector2(612, 375)
    detail_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
    detail_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
    detail_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
    detail_scroll.clip_contents = true
    page_holder.clip_contents = true
    page_holder.add_child(detail_scroll)
    detail_content = Control.new()
    detail_content.name = "idScrollSprite"
    detail_content.custom_minimum_size = Vector2(602, 1470)
    detail_content.size = Vector2(602, 1470)
    detail_content.mouse_filter = Control.MOUSE_FILTER_PASS
    detail_scroll.add_child(detail_content)
    # Keep Cocos' two separate operations: setContentOffset(0, -355) and
    # idScrollSprite Y=-480 -> +480 over 0.33s. The latter is the entrance
    # of the visual layer, not a replacement for ScrollContainer gesture.
    call_deferred("_apply_original_scroll_offset")
    detail_scroll.position.y = 370.0 + 480.0
    var tween: Tween = create_tween()
    tween.tween_property(detail_scroll, "position:y", 370.0, 0.33)
    return detail_content

func _apply_original_scroll_offset() -> void:
    if current_page == 1 and is_instance_valid(detail_scroll):
        detail_scroll.scroll_vertical = 355
        print("A7G_SCROLL_OFFSET source=355 actual=", detail_scroll.scroll_vertical)

func _timeline(parent: Control, stem: String, center: Vector2, delay_value: float) -> void:
    var fx: Control = FX_SCRIPT.new()
    fx.name = "LabTimeline_" + stem
    fx.position = Vector2.ZERO
    fx.size = parent.size
    fx.mouse_filter = Control.MOUSE_FILTER_IGNORE
    parent.add_child(fx)
    _fx_nodes.append(fx)
    if not bool(fx.call("configure", stem, center, delay_value)):
        push_error("A7G original timeline spec missing: " + stem)

func _section_line(parent: Control, y: float, heading: String) -> void:
    var line: TextureRect = _image(parent, "OriginalDivider_%d" % int(y), "Res/UIPlay/CardDesc/di-top.png", Vector2(10, y), Vector2(578, 17))
    line.modulate = Color(0.8, 0.97, 1.0, 0.8)
    _label(parent, "SourceSection_%d" % int(y), heading, Vector2(28, y + 22), Vector2(545, 40), 26, Color("f5d18b"))

func _attribute_page(card: Dictionary) -> void:
    # Card portrait is a ROOT sibling of idScrollSprite in UICardDesc.xml.
    # It must NOT be scrolled away with idNewPathView.
    var art: String = "Res/Cards/Alats/" + str(card.get("c_icon", "")) + "_0.png"
    var char_img: TextureRect = _image(page_holder, "idCardSpr1", art, Vector2(65, -50), Vector2(485, 660))
    char_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
    if char_img.texture == null:
        _label(page_holder, "OriginalArtMissing", "原始角色图片缺失：" + art, Vector2(28, 90), Vector2(560, 90), 20, Color("fc8a88"))
    _timeline(page_holder, "TLXiangqing_A_01", Vector2(300, 270), 0.0)
    var img_data: Dictionary = data.get("image_lib_record", {})
    _label(page_holder, "idMidName", "中配：" + str(img_data.get("zhongyin", "")), Vector2(286, 306), Vector2(300, 31), 18)
    _label(page_holder, "idMidJPName", "日配：" + str(img_data.get("riyin", "")), Vector2(286, 340), Vector2(300, 31), 18)
    _screen_toggle = _button(page_holder, "ViewArtIsolated", "独立立绘 ↗", Vector2(453, 266), Vector2(140, 43), _open_art)
    _screen_toggle.tooltip_text = "隔离重构功能：原版 Lua 中该入口被短路"

    var body: Control = _new_scroll_panel()
    var backdrop: TextureRect = _image(body, "SourceDetailBG", "Res/UIPlay/XiangQingDi.png", Vector2(0, 0), Vector2(602, 1470))
    backdrop.modulate = Color(0.73, 0.9, 1.0, 0.96)
    # The two actual original detail timelines are distinct: one is attached
    # to the upper art presentation, the other to the lower information page.
    _timeline(body, "TLXiangqing_A_02", Vector2(300, 650), 0.24)

    _section_line(body, 345.0, "舰娘信息 · 原始配置")
    _label(body, "SourceCardName", str(card.get("name", "")) + "    " + str(card.get("c_star", 0)) + " 星", Vector2(34, 419), Vector2(530, 41), 25)
    _label(body, "SourceCardStats", "基础兵力 " + str(card.get("hp", 0)) + "    攻击 " + str(card.get("att", 0)) + "    防御 " + str(card.get("def", 0)), Vector2(34, 475), Vector2(555, 64), 22)
    _label(body, "SourceCap", "等级上限 " + str(card.get("level_max", 0)) + " · 动态等级、最终战力均未取得玩家态", Vector2(34, 545), Vector2(556, 73), 20, Color("d4dbe0"))

    _section_line(body, 648.0, "关系与装备 · 原始内容分层")
    _label(body, "SourceRelations", "关系列表详见第 2 页：三组原始候选共 90 条。", Vector2(34, 728), Vector2(552, 61), 21)
    _label(body, "SourceEquipment", "实际装备未知；六槽已接入 UIFabaoBase 原始继承结构。", Vector2(34, 803), Vector2(560, 71), 20)

    _section_line(body, 915.0, "舰娘档案 · 原始文本")
    var story: Dictionary = data.get("card_story", {})
    _label(body, "SourceOrigin", str(story.get("c_from", "")), Vector2(34, 1000), Vector2(550, 145), 19)
    _label(body, "BottomScrollProvenance", "原始 idNewPathView / 初始 Offset -355 / 内容裁切 / 纵向滚动", Vector2(34, 1205), Vector2(540, 84), 16, Color("e6b78e"))

func _compose_page() -> void:
    _equip_notice = null
    var slots: Dictionary = data.get("slot_rule", {})
    var entries: Array = slots.get("slots", [])
    _image(page_holder, "OriginalComposeBG", "Res/UIPlay/XiangQingDi.png", Vector2(1, 0), Vector2(608, 750))
    _image(page_holder, "OriginalComposeHeader", "Res/UIPlay/CardDesc/CardDesc_zhuangbei.png", Vector2(15, 5), Vector2(582, 125))
    _timeline(page_holder, "TLZhuangbei_A_03", Vector2(302, 340), 0.0)
    _timeline(page_holder, "TLZhuangbei_A_01", Vector2(305, 350), 0.08)
    _timeline(page_holder, "TLZhuangbei_A_02", Vector2(303, 550), 0.25)
    _label(page_holder, "ComposeLabTitle", "原版六槽 · UIFabaoBase", Vector2(136, 58), Vector2(360, 38), 25, Color("f3d59a"))
    _label(page_holder, "ComposeNoInventedState", "隔离虚拟 LV1 · 不伪造实际装备与激活", Vector2(124, 105), Vector2(415, 42), 18, Color("ddc2a0"))
    _slot_nodes.clear()
    var source_slot_y: Array[float] = [236.0, 366.0, 494.0]
    for i in range(mini(entries.size(), 6)):
        var entry: Dictionary = entries[i]
        var cfg: Dictionary = entry.get("config", {})
        # Source UICardDesc.xml / idSlots: center x +/- 220,
        # Y = 50 / -80 / -208, reprojected from bottom-up Cocos.
        var x: float = 100.0 if i < 3 else 540.0
        var y: float = source_slot_y[i % 3]
        _build_fabao_slot(i, cfg, Vector2(x, y))
    _equip_notice = _label(page_holder, "FabaoSourceState", "点击任一槽查看原始槽位规则。装备/改造/附魔/组合状态：未取得玩家数据。", Vector2(26, 632), Vector2(561, 92), 17, Color("d3aa84"))

func _build_fabao_slot(index: int, cfg: Dictionary, center: Vector2) -> void:
    var nm: String = "idSlot" + str(index + 1)
    var slot := Control.new()
    slot.name = nm
    slot.position = center - Vector2(55, 55)
    slot.size = Vector2(110, 110)
    slot.pivot_offset = Vector2(55, 55)
    slot.mouse_filter = Control.MOUSE_FILTER_PASS
    page_holder.add_child(slot)
    _slot_nodes.append(slot)
    _image(slot, "idBack", "Res/UIPlay/110x110card.png", Vector2.ZERO, Vector2(110, 110))
    _image(slot, "idGround", "Res/UIPlay/110x110special.png", Vector2.ZERO, Vector2(110, 110)).modulate.a = 0.18
    var required_level: int = int(cfg.get("level_req", 1))
    if required_level > 1:
        _image(slot, "idLock", "Res/UIIcon/icon_protected.png", Vector2(32, 20), Vector2(46, 46))
    else:
        _image(slot, "idAdd", "Res/UIPlay/DeskTop/add.png", Vector2(34, 24), Vector2(42, 42))
    _label(slot, "idOpenLevel", "LV" + str(required_level), Vector2(17, 74), Vector2(79, 30), 18, Color("e9ce9b"))
    var hit := Button.new()
    hit.name = "SlotSourceHitArea"
    hit.flat = true
    hit.size = Vector2(110, 110)
    hit.focus_mode = Control.FOCUS_NONE
    hit.tooltip_text = "原版槽 " + str(index + 1) + " · 点击查看规则（非装备操作）"
    hit.pressed.connect(Callable(self, "_show_slot_rule").bind(index, cfg))
    slot.add_child(hit)
    slot.scale = Vector2(0.55, 0.55)
    var tw: Tween = create_tween()
    tw.tween_interval(float(index) * 0.055)
    tw.tween_property(slot, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _show_slot_rule(index: int, cfg: Dictionary) -> void:
    if _equip_notice == null:
        return
    var req: int = int(cfg.get("level_req", 1))
    _equip_notice.text = "槽 %d · 类型 %s · 轮次 %s · LV %d 解锁；虚拟 LV1 时%s。\n装备/专属激活/改造仍未认证。" % [index + 1, str(cfg.get("type", "")), str(cfg.get("round", "")), req, "可用" if req <= 1 else "锁定"]

func _on_content_input(_event: InputEvent) -> void:
    # Horizontal/vertical arbitration lives in _input below so ScrollContainer
    # does not make the 50px horizontal swipe accidentally change pages.
    pass

func _input(event: InputEvent) -> void:
    if event is InputEventKey:
        var key: InputEventKey = event as InputEventKey
        if key.pressed and not key.echo:
            if _photo_open and key.keycode == KEY_ESCAPE:
                _close_art()
                get_viewport().set_input_as_handled()
                return
            if key.keycode == KEY_F5:
                if _photo_open:
                    _close_art()
                else:
                    _open_art()
                get_viewport().set_input_as_handled()
                return
    if not _photo_open and event is InputEventMouseButton:
        var b: InputEventMouseButton = event as InputEventMouseButton
        if b.button_index == MOUSE_BUTTON_LEFT:
            var inside: bool = page_holder != null and page_holder.get_global_rect().has_point(b.position)
            if b.pressed and inside:
                _dragging = true
                _drag_start = b.position
                _drag_distance = Vector2.ZERO
                _drag_scroll_origin = detail_scroll.scroll_vertical if current_page == 1 and is_instance_valid(detail_scroll) else 0
            elif not b.pressed and _dragging:
                var distance: Vector2 = b.position - _drag_start
                _dragging = false
                if absf(distance.x) > 50.0 and absf(distance.x) > absf(distance.y) * 1.2:
                    next_by_original_swipe(1 if distance.x > 0.0 else -1)
                    get_viewport().set_input_as_handled()
                    return
    if _dragging and current_page == 1 and is_instance_valid(detail_scroll) and event is InputEventMouseMotion:
        var move: InputEventMouseMotion = event as InputEventMouseMotion
        var dist: Vector2 = move.position - _drag_start
        _drag_distance = dist
        if absf(dist.y) > 12.0 and absf(dist.y) > absf(dist.x) * 1.15:
            detail_scroll.scroll_vertical = maxi(0, int(float(_drag_scroll_origin) - dist.y))
    super._input(event)

func a7g_probe() -> Dictionary:
    var out: Dictionary = {"current_page": current_page, "photo_open": _photo_open,
       "lab_only": true, "owned_card_claimed": false}
    if current_page == 1:
        out["scroll_exists"] = is_instance_valid(detail_scroll)
        out["scroll_content_height"] = detail_content.size.y if is_instance_valid(detail_content) else 0.0
        out["scroll_offset"] = detail_scroll.scroll_vertical if is_instance_valid(detail_scroll) else -1
        out["source_art_loaded"] = find_child("idCardSpr1", true, false) is TextureRect and (find_child("idCardSpr1", true, false) as TextureRect).texture != null
    if current_page == 3:
        out["slot_count"] = _slot_nodes.size()
        out["slot_names"] = _slot_nodes.map(func(c: Control): return str(c.name))
    var fx_data: Array = []
    for fx in _fx_nodes:
        if is_instance_valid(fx):
            fx_data.append(fx.call("evidence"))
    out["source_timelines"] = fx_data
    return out
