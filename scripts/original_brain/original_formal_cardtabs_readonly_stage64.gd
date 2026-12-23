extends Control
# First CardTabs / CardList tab only. Source-derived geometry on the current 640x1138 host.
# No authenticated player level, capacity, protection, formations or gameplay writes.
const Profile = preload("res://scripts/original_brain/original_formal_baseinfo_projection_stage67.gd")
const Receipt = preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const Assets = preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const Catalog = preload("res://scripts/original_brain/original_formal_card_catalog_stage55.gd")
const OwnedView = preload("res://scripts/original_brain/original_formal_owned_carddesc_stage68.gd")
const SourceView = preload("res://scripts/original_brain/original_formal_source_carddesc_stage69.gd")
const H: float = 822.0
signal close_requested
var _assets: RefCounted
var _rows: Array = []
var _missing: Array[String] = []
var _list: VBoxContainer
var _empty: Label
var _count: Label
var _status: Dictionary = {}
var _last_route: Dictionary = {}
var _fixture_profile: Dictionary = {}
var _owned_detail: Control
var _source_detail_fixture: bool = false
var _equipment_detail_fixture: bool = false
var _r3_tab_page: int = 1
const EquipmentView = preload("res://scripts/original_brain/original_formal_equipment_carddesc_stage70.gd")

func _tex(rel: String) -> Texture2D:
    return preload("res://scripts/original_brain/original_ccl_runtime.gd").tex(rel)
func _sprite(parent: Control, id: String, rel: String, center: Vector2, scale_value: float = 1.0) -> TextureRect:
    var n := TextureRect.new()
    n.name = id
    n.texture = _tex(rel)
    n.mouse_filter = Control.MOUSE_FILTER_IGNORE
    n.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    n.stretch_mode = TextureRect.STRETCH_SCALE
    if n.texture != null:
        n.size = n.texture.get_size()*scale_value
    n.position = center-n.size*0.5
    parent.add_child(n)
    return n

func _label(parent: Control, id: String, value: String, xy: Vector2, wh: Vector2, fs: int, col: String, font_rel: String = "", centered: bool = false) -> Label:
    var n := Label.new()
    n.name = id
    n.text = value
    n.mouse_filter = Control.MOUSE_FILTER_IGNORE
    n.add_theme_font_size_override("font_size",fs)
    n.add_theme_color_override("font_color",Color(col))
    if not font_rel.is_empty():
        var p: String = "res://legacy_res/"+font_rel
        if ResourceLoader.exists(p):
            var font: Font = load(p) as Font
            if font != null: n.add_theme_font_override("font",font)
        elif not _missing.has(font_rel): _missing.append(font_rel)
    n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if centered else HORIZONTAL_ALIGNMENT_LEFT
    n.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    n.position = xy
    n.size = wh
    parent.add_child(n)
    return n

func _button(parent: Control, id: String, rel: String, center: Vector2, wh: Vector2, action: Callable) -> TextureButton:
    var n := TextureButton.new()
    n.name = id
    n.texture_normal = _tex(rel)
    n.ignore_texture_size = true
    n.stretch_mode = TextureButton.STRETCH_SCALE
    n.size = wh if wh != Vector2.ZERO else (n.texture_normal.get_size() if n.texture_normal != null else Vector2.ZERO)
    n.position = center-n.size*0.5
    n.pressed.connect(action)
    parent.add_child(n)
    return n

func configure() -> void:
    name = "NativePage_CardTabs_A10X"
    position = Vector2.ZERO
    size = Vector2(640,1138)
    mouse_filter = Control.MOUSE_FILTER_IGNORE
    var panel := Control.new()
    panel.name = "UICardTabs"
    panel.position = Vector2(0,233)
    panel.size = Vector2(640,H)
    panel.mouse_filter = Control.MOUSE_FILTER_STOP
    add_child(panel)
    # UIWinBackBase inherited by UICardList, SetTitleVisible(false).
    var mid := NinePatchRect.new()
    mid.name = "idMidSprite"
    mid.texture = _tex("UIPlay/beijing-mid.png")
    mid.size = panel.size
    mid.patch_margin_left=45
    mid.patch_margin_right=45
    mid.patch_margin_top=45
    mid.patch_margin_bottom=45
    mid.mouse_filter=Control.MOUSE_FILTER_IGNORE
    panel.add_child(mid)
    _sprite(panel,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    # CardTabs top menu positions from UICardTabs.xml; other tabs deliberately non-operational.
    for i in range(4):
        var x: float = [171.0,293.0,414.0,535.0][i]
        var label: String = ["舰娘","突破","核心","出售"][i]
        var tab: TextureButton = _button(panel,"idPage"+str(i+1),"UIPlay/tab-sel.png" if i==0 else "UIPlay/tab-nor.png",Vector2(x,-33),Vector2.ZERO,func(): _tab_request(i+1))
        tab.tooltip_text = "当前标签" if i==0 else "原版业务尚未接管"
        _label(tab,"idPage%dTxt"%(i+1),label,Vector2(5,3),tab.size,35,"FFFFFF","UIFont/35haohan.fnt",true)
    _button(panel,"idClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),func(): close_requested.emit())
    var list_panel := Control.new()
    list_panel.name = "UICardList"
    list_panel.size = panel.size
    list_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
    panel.add_child(list_panel)
    var view := ScrollContainer.new()
    view.name = "idView"
    view.position=Vector2(0,30)
    view.size=Vector2(640,H-55)
    view.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
    view.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
    list_panel.add_child(view)
    _list=VBoxContainer.new()
    _list.name="idChildView"
    _list.add_theme_constant_override("separation",0)
    _list.custom_minimum_size=Vector2(640,0)
    view.add_child(_list)
    _empty=_label(list_panel,"idNothing","当前没有可进行此操作的舰娘",Vector2(0,H/2-20),Vector2(640,40),30,"FF0000","",true)
    var count_bg: TextureRect = _sprite(list_panel,"idCountSprite","UIPlay/CardList/count.png",Vector2.ZERO)
    count_bg.position=Vector2(255,H+2-count_bg.size.y)
    _count=_label(count_bg,"idTotalNum","",Vector2.ZERO,count_bg.size,20,"cfa657","",true)
    # Player capacity unknown: no invented capacity. This is a partial source port.
    # UICardList.UpdatePrestige hides this node in both branches. Keep inherited nodes,
    # but do not show an empty prestige background or icon in the first tab.
    var prestige: TextureRect=_sprite(list_panel,"idPrestigeLabel","UIPlay/CardList/count.png",Vector2(530,H-24))
    _sprite(prestige,"idPrestigeImg","UIPlay/prop-weiwang.png",Vector2(prestige.size.x*0.5-66,prestige.size.y*0.5))
    prestige.visible=false
    refresh_real()

# R3 switches the inherited source tabs without opening synthetic ownership or write ports.
func _tab_request(page: int) -> void:
    if not bool(get_meta("mainline_r3_readonly",false)):
        _last_route={"ok":page==1,"page":page,"reason":"FIRST_TAB_ONLY" if page==1 else "ORIGINAL_TAB_NOT_IMPLEMENTED"}
        print("A10X_TAB_ROUTE "+JSON.stringify(_last_route))
        return
    if page<1 or page>4: return
    _r3_tab_page=page
    var panel: Control=get_node_or_null("UICardTabs") as Control
    if panel==null: return
    for i in range(1,5):
        var tab: TextureButton=panel.get_node_or_null("idPage"+str(i)) as TextureButton
        if tab!=null:
            tab.texture_normal=_tex("UIPlay/tab-sel.png" if i==page else "UIPlay/tab-nor.png")
            tab.tooltip_text="舰娘列表" if i==1 else "当前只读 · 真实卡片交易须持有实例与玩家账本"
    _list.visible=page==1
    if page==1:
        _empty.visible=_rows.is_empty()
        _empty.text="当前没有可进行此操作的舰娘" if _status.get("ok",false) else "玩家舰娘数据尚未认证"
        _count.text=str(_rows.size())+"/—" if _status.get("ok",false) else ""
    else:
        _empty.visible=true
        _count.text=""
        if page==2: _empty.text="突破候选需要持有舰娘实例与原版配方；当前只读"
        elif page==3: _empty.text="核心业务需要正式实例与材料账本；当前只读"
        else: _empty.text="出售必须验证保护／编队状态与回执；当前只读"
    _last_route={"ok":true,"page":page,"reason":"CARD_SOURCE_TABS_NO_AUTHENTICATED_TRANSACTION","scope":"R3_FORMAL_SOURCE_READONLY","gameplay_authorized":false,"master_blocked":14,"live_player":false}
    print("R3_CARD_TAB "+JSON.stringify(_last_route))

func r3_readonly_report() -> Dictionary:
    return _last_route.duplicate(true)

# Explicit in-memory fixture path only; normal refresh/bind clears it.
# A projected response is not an authenticated session and cannot unlock real gameplay.
func bind_owned_detail_fixture(snapshot: Dictionary, raw_profile: Dictionary) -> Dictionary:
    bind_snapshot(snapshot)
    if not _status.get("ok",false) or not snapshot.get("exists",false):
        return {"ok":false,"reason":"FIXTURE_SNAPSHOT_INVALID"}
    _fixture_profile=Profile.new().call("project_response",raw_profile)
    return _fixture_profile.duplicate(true)

func bind_source_detail_fixture(snapshot: Dictionary, raw_profile: Dictionary) -> Dictionary:
    var result: Dictionary=bind_owned_detail_fixture(snapshot,raw_profile)
    _source_detail_fixture=result.get("ok",false)
    return result

func bind_equipment_detail_fixture(snapshot: Dictionary, raw_profile: Dictionary) -> Dictionary:
    var result: Dictionary=bind_source_detail_fixture(snapshot,raw_profile)
    _equipment_detail_fixture=result.get("ok",false)
    return result

func _close_owned_fixture() -> void:
    if is_instance_valid(_owned_detail):
        remove_child(_owned_detail)
        _owned_detail.queue_free()
        _owned_detail=null
    var panel: Control=get_node_or_null("UICardTabs") as Control
    if is_instance_valid(panel): panel.show()

func _instance_request(iid: int) -> void:
    _last_route={"ok":false,"instance_id":iid,"reason":"PLAYER_LEVEL_UNCERTIFIED_AND_OWNED_RENDERER_BLOCKED"}
    if _assets==null or not _assets.call("card",iid).get("ok",false):
        _last_route["reason"]="INSTANCE_NOT_FOUND"
    elif not _fixture_profile.is_empty():
        if not _fixture_profile.get("ok",false) or not _fixture_profile.get("source_gate_pass",false):
            _last_route["reason"]="FIXTURE_SOURCE_GATE_BLOCKED"
            _last_route["message"]=Profile.GUIDE_MESSAGE
        else:
            var projected: Dictionary=_assets.call("owned_detail",iid)
            if not projected.get("ok",false) or (not _source_detail_fixture and not projected.get("renderer_qualified",false)):
                _last_route["reason"]="OWNED_RENDERER_SCOPE_BLOCKED"
            else:
                _close_owned_fixture()
                var detail: Control=EquipmentView.new() if _equipment_detail_fixture else (SourceView.new() if _source_detail_fixture else OwnedView.new())
                if detail.call("configure_instance",projected):
                    _owned_detail=detail
                    (get_node("UICardTabs") as Control).hide()
                    add_child(detail)
                    detail.call("setup")
                    detail.connect("return_to_signin",_close_owned_fixture)
                    _last_route={"ok":true,"instance_id":iid,"reason":"SOURCE_DETAIL_FIXTURE_ONLY" if _source_detail_fixture else "RESPONSE_FIXTURE_ONLY","live_player":false,"gameplay_authorized":false}
                else:
                    detail.free()
    print("A10X_OWNED_ROUTE "+JSON.stringify(_last_route))

func refresh_real() -> void:
    var path: String=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("_SAVE/signin_local_state.json")
    bind_snapshot(Receipt.new().call("snapshot",path))

func source_weight(c: Dictionary, level: int) -> float:
    var color_weight: Dictionary={"orange":4000,"purple":3000,"blue":2000,"green":1000,"white":1}
    var cid: int=int(c["id"])
    return float(color_weight.get(c["color"],0))+floor(float(cid%1000)/100.0)*20.0+floor(float(cid%100)/10.0)*50.0+level+float(c["c_star"])*0.01+cid*0.000000001

func bind_snapshot(snapshot: Dictionary) -> void:
    _close_owned_fixture()
    _fixture_profile.clear()
    _source_detail_fixture=false
    _equipment_detail_fixture=false
    if _assets!=null: _assets.call("close")
    _assets=Assets.new()
    _rows.clear()
    _last_route={}
    for child in _list.get_children():
        _list.remove_child(child)
        child.queue_free()
    _status=_assets.call("load_receipt_snapshot",snapshot)
    if _status.get("ok",false):
        var catalog: RefCounted=Catalog.new()
        for iid in _assets.call("card_ids"):
            var row: Dictionary=_assets.call("card",int(iid))
            if not row.get("ok",false):
                _status={"ok":false,"reason":"CARD_QUERY_FAILED"}
                _rows.clear()
                break
            var cfg: Dictionary=catalog.call("config","Cards",int(row["card_id"]))
            if cfg.is_empty():
                _status={"ok":false,"reason":"CARD_CONFIG_UNAVAILABLE"}
                _rows.clear()
                break
            row["config"]=cfg
            row["weight"]=source_weight(cfg,int(row["level"]))
            _rows.append(row)
    # Lua has no explicit tie break; keep deterministic local instance ID for equal weights.
    _rows.sort_custom(func(a: Dictionary,b: Dictionary): return a["weight"]>b["weight"] if a["weight"]!=b["weight"] else a["instance_id"]<b["instance_id"])
    for row in _rows: _cell(row)
    _empty.visible=_rows.is_empty()
    _empty.text="当前没有可进行此操作的舰娘" if _status.get("ok",false) else ""
    _count.text=str(_rows.size())+"/—" if _status.get("ok",false) else ""
    print("A10X_FORMAL_CARDLIST "+JSON.stringify(report()))

func _cell(row: Dictionary) -> void:
    var cfg: Dictionary=row["config"]
    var iid: int=int(row["instance_id"])
    var node:=Control.new()
    node.name="CardInstance_"+str(iid)
    node.custom_minimum_size=Vector2(640,128)
    node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    _list.add_child(node)
    _sprite(node,"idBack","UICellBack/cellBack_Style1_nor.png",Vector2(320,64))
    var portrait: TextureButton=_button(node,"idSprite","UIPlay/110x110card.png",Vector2(92,63),Vector2(110,110),func(): _instance_request(iid))
    portrait.tooltip_text="持有详情尚未开放：玩家等级及实例渲染器未认证"
    var color_name: String=str(cfg["color"])
    _sprite(portrait,"idGround","UIPlay/bj-"+color_name+".png",Vector2(55,55))
    _sprite(portrait,"idHeadImage","Cards/head/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    _sprite(portrait,"idColor","UIIcon/iconKuang/equie-"+color_name+".png",Vector2(55,55))
    _label(node,"idLevel",str(int(row["level"])),Vector2(35,88),Vector2(50,30),20,"F0FFFC","UIFont/zhujiemiantili20haowei.fnt",true)
    var name_label: Label=_label(node,"idName",str(cfg["name"]),Vector2(158,10),Vector2(280,26),25,"FE8A01")
    # XML Stroke size=0.5; Godot outline size is integral, use nearest visible pixel.
    # Native setColorByStr mapping remains uncertified: keep existing color for now.
    name_label.add_theme_color_override("font_outline_color",Color.BLACK)
    name_label.add_theme_constant_override("outline_size",1)
    var quality: TextureRect=_sprite(node,"idQuality","UIIcon/Profession/"+str(int(cfg["c_quality"]))+".png",Vector2.ZERO,0.9)
    quality.position=Vector2(144-quality.size.x,9)
    for n in range(mini(int(cfg["c_star"]),5)):
        # XML relative=Left uses parent vertical center, Cocos y points up.
        _sprite(node,"idStarCon"+str(n+1),"UIPlay/CardList/star-nor.png",Vector2(390+22*n,64-41))
    # idHpImg is an independent static sprite, not part of the progress label.
    # XML LeftBottom(166,40), anchor(.5,0), scale(.85,.85).
    var hp_icon: TextureRect=_sprite(node,"idHpImg","UIPlay/card_hp.png",Vector2(166,128-40),0.85)
    hp_icon.position=Vector2(166-hp_icon.size.x*0.5,128-40-hp_icon.size.y)
    var a: Dictionary=row["attributes"]
    if a.get("ok",false):
        _sprite(node,"idAttImg","UIPlay/prop-att.png",Vector2(166,97),0.8)
        _sprite(node,"idDefImg","UIPlay/card_def.png",Vector2(283,97),0.8)
        _label(node,"idAtt",str(a["att"]),Vector2(186,84),Vector2(90,26),20,"F0FFFC","UIFont/fzzy.ttf")
        _label(node,"idDef",str(a["def"]),Vector2(303,84),Vector2(90,26),20,"F0FFFC")
        # Source SetHp only renders numeric current and maximum. Unknown is not zero/full.
        if row.has("m_NowHp") and int(a["hp"])>0:
            var now: int=mini(int(row["m_NowHp"]),int(a["hp"]))
            var bg: TextureRect=_sprite(node,"idXueLiangProgress","UIProgress/exp_card_con.png",Vector2(277,79))
            var fill_tex: Texture2D=_tex("UIProgress/exp_card_bg.png")
            var hp_anchor: Vector2=bg.position+Vector2(3,bg.size.y-15)
            if fill_tex!=null:
                var clip:=Control.new()
                clip.name="idHpClip"
                clip.mouse_filter=Control.MOUSE_FILTER_IGNORE
                clip.clip_contents=true
                var natural: Vector2=fill_tex.get_size()
                clip.position=Vector2(277,79)-natural*0.5
                clip.size=Vector2(natural.x*float(now)/float(a["hp"]),natural.y)
                node.add_child(clip)
                hp_anchor=clip.position+Vector2(3,natural.y-15)
                _sprite(clip,"idHpFill","UIProgress/exp_card_bg.png",natural*0.5)
            _label(node,"idHp",str(now)+"/"+str(a["hp"]),hp_anchor-Vector2(0,15),Vector2(160,30),20,"F0FFFC")
    # Original action controls visible in first tab, but no authenticated gameplay service.
    if int(row["level"])<int(cfg["level_max"]):
        var upgrade: TextureButton=_button(node,"idLianGong","UIPlay/btn-3-dis.png",Vector2(438,100),Vector2(105,38),func(): _tab_request(0))
        upgrade.disabled=true
        upgrade.texture_disabled=upgrade.texture_normal
        _label(upgrade,"idLianGongTxt","升 级",Vector2.ZERO,upgrade.size,25,"FFFFFF","UIFont/25haohan.fnt",true)
    var equip: TextureButton=_button(node,"idChuanDai","UIPlay/btn-3-dis.png",Vector2(548,100),Vector2(105,38),func(): _tab_request(0))
    equip.disabled=true
    equip.texture_disabled=equip.texture_normal
    _label(equip,"idChuanDaiTxt","穿 戴",Vector2.ZERO,equip.size,25,"FFFFFF","UIFont/25haohan.fnt",true)

func report() -> Dictionary:
    return {"ok":_status.get("ok",false),"rows":_rows.size(),"missing_resources":_missing.duplicate(),"reason":_status.get("reason",""),"scope":"LOCAL_RECEIPT_ONLY","owned_detail":"BLOCKED","player_level":"UNKNOWN","source_gate_limit":Profile.GUIDE_LIMIT,"master_blocked":14}

func _exit_tree() -> void:
    if _assets!=null: _assets.call("close")

var _s8_drag_on: bool = false
var _s8_drag_y: float = 0.0
var _s8_drag_dist: float = 0.0
func _input(ev: InputEvent) -> void:
    if not is_visible_in_tree(): return
    var sc_list: Array = find_children("*", "ScrollContainer", true, false)
    if sc_list.is_empty(): return
    var sc: ScrollContainer = null
    for cand in sc_list:
        if (cand as Control).is_visible_in_tree(): sc = cand as ScrollContainer; break
    if sc == null: return
    var bar: ScrollBar = sc.get_v_scroll_bar()
    var hi: int = maxi(0, int(floor(bar.max_value - bar.page)))
    if hi <= 0: return
    var cur: Vector2 = get_global_mouse_position()
    if ev is InputEventMouseButton:
        var mb: InputEventMouseButton = ev as InputEventMouseButton
        if mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed and sc.get_global_rect().has_point(cur):
            sc.scroll_vertical = clampi(sc.scroll_vertical - 96, 0, hi); get_viewport().set_input_as_handled()
        elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed and sc.get_global_rect().has_point(cur):
            sc.scroll_vertical = clampi(sc.scroll_vertical + 96, 0, hi); get_viewport().set_input_as_handled()
        elif mb.button_index == MOUSE_BUTTON_LEFT:
            if mb.pressed and sc.get_global_rect().has_point(cur): _s8_drag_on = true; _s8_drag_y = cur.y; _s8_drag_dist = 0.0
            elif not mb.pressed:
                if _s8_drag_on and _s8_drag_dist >= 8.0: get_viewport().set_input_as_handled()
                _s8_drag_on = false; _s8_drag_dist = 0.0
    elif ev is InputEventMouseMotion and _s8_drag_on:
        if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): _s8_drag_on = false; return
        var dy: float = cur.y - _s8_drag_y; _s8_drag_y = cur.y; _s8_drag_dist += absf(dy)
        if _s8_drag_dist >= 8.0:
            sc.scroll_vertical = clampi(sc.scroll_vertical - int(round(dy)), 0, hi); get_viewport().set_input_as_handled()
