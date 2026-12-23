extends Control
const Sale=preload("res://scripts/original_brain/original_equipment_sale_stage80.gd")
var _sale: RefCounted=Sale.new()
var _sale_selected: Array=[]
var _sale_filter: int=0
var _sale_footer: Control
var _sale_modal: Control
var _sale_screen_colors: Array=[]
var _sale_intent: Dictionary={}
var _sale_confirm_ids: Array=[]
var _sale_confirm_money: int=0
# Original FabaoTabs first tab only. No guide or real gameplay authorization.
const UpgradeDetail=preload("res://scripts/original_brain/original_formal_upgrade_detail_stage79.gd")
var _upgrade_detail: Control
var _gdbd_equipped_ticket: String=""
var _upgrade_fixture_level: int=-1
var _upgrade_fixture_money: int=-1
var _upgrade_fixture_counts: Dictionary={}
func bind_upgrade_fixture(level: int,money: int,counts: Dictionary) -> void:
    _close_upgrade_detail()
    _upgrade_fixture_level=level; _upgrade_fixture_money=money; _upgrade_fixture_counts=counts.duplicate(true)
    if _research_page==1: select_filter(_owned_filter)
func _close_upgrade_detail() -> void:
    # Only cancel the exact ticket started by this equipped-cross child.
    if not _gdbd_equipped_ticket.is_empty():
        var owner: Node=get_parent()
        if is_instance_valid(owner) and owner.has_method("o8b_pending_request") and owner.has_method("_o8b_cancel_pending"):
            var pending: Dictionary=owner.call("o8b_pending_request")
            if str(pending.get("ticket",""))==_gdbd_equipped_ticket: owner.call("_o8b_cancel_pending")
        _gdbd_equipped_ticket=""
    if is_instance_valid(_upgrade_detail):
        _upgrade_detail.hide(); remove_child(_upgrade_detail); _upgrade_detail.queue_free()
        _upgrade_detail=null
        get_node("UIFabaoTabs").show()
func _upgrade_request(iid: int) -> void:
    _last_route={"ok":false,"instance_id":iid,"reason":"PLAYER_LEVEL_UNQUALIFIED" if _upgrade_fixture_level<0 else "12级开启","gameplay_authorized":false}
    if _upgrade_fixture_level<12 or _research_page!=1 or is_instance_valid(_upgrade_detail): return
    for row in _rows:
        if int(row["instance_id"])!=iid: continue
        var v: Control=UpgradeDetail.new(); add_child(v)
        if not bool(v.call("configure",row,_all_rows,_upgrade_fixture_counts,_upgrade_fixture_level,_upgrade_fixture_money)):
            _last_route["reason"]=str(v.get("projection").get("reason","UPGRADE_RESOURCE_BLOCKED"))
            print("A11M_DETAIL_BLOCKED "+JSON.stringify(v.call("report")))
            remove_child(v); v.queue_free(); return
        _upgrade_detail=v; v.connect("close_requested",Callable(self,"_close_upgrade_detail"))
        if _o8f_session_ready():
            v.set("_o8f_enabled",_o8gd_upgrade_allowed(int(v.get("projection").get("edge",{}).get("recipe_id",0)),int(row["fabao"]["m_fabao_id"])) or _o8gda_cross_allowed(row,v.get("projection")) or _gdbd_equipped_cross_allowed(row,v.get("projection")))
            v.connect("o8f_make_intent",Callable(self,"_o8f_child_intent").bind(v))
        get_node("UIFabaoTabs").hide()
        _last_route={"ok":true,"instance_id":iid,"reason":"SOURCE_UPGRADE_DETAIL_READONLY","gameplay_authorized":false}
        return

const EnhanceDetail=preload("res://scripts/original_brain/original_formal_enhance_detail_stage78.gd")
var _enhance_detail: Control
var _enhance_fixture_level: int=-1
var _enhance_fixture_money: int=-1

# Explicit detached validation only, never inferred from an equipment level or save.
func bind_enhance_fixture(level: int,money: int) -> void:
    _close_enhance_detail()
    _enhance_fixture_level=level
    _enhance_fixture_money=money
    if _research_page==1: select_filter(_owned_filter)

func _close_enhance_detail() -> void:
    if is_instance_valid(_enhance_detail):
        _enhance_detail.hide()
        remove_child(_enhance_detail)
        _enhance_detail.queue_free()
    _enhance_detail=null
    var tabs: Control=get_node_or_null("UIFabaoTabs") as Control
    if is_instance_valid(tabs): tabs.show()

func _enhance_request(iid: int) -> void:
    _last_route={"ok":false,"instance_id":iid,"reason":"LIVE_PLAYER_UNQUALIFIED","gameplay_authorized":false}
    if _enhance_fixture_level<1 or _research_page!=1: return
    if is_instance_valid(_enhance_detail): return
    for row in _rows:
        if int(row["instance_id"])!=iid: continue
        var v: Control=EnhanceDetail.new()
        add_child(v)
        if not bool(v.call("configure",row,_enhance_fixture_level,_enhance_fixture_money)):
            print("A11L_DETAIL_BLOCKED "+JSON.stringify(v.call("report")))
            remove_child(v); v.queue_free(); return
        _enhance_detail=v
        v.connect("close_requested",Callable(self,"_close_enhance_detail"))
        v.connect("o8c_request_intent",Callable(self,"_o8c_child_intent").bind(v))
        get_node("UIFabaoTabs").hide()
        _last_route={"ok":true,"instance_id":iid,"reason":"SOURCE_ENHANCE_DETAIL_READONLY","gameplay_authorized":false}
        return

const BODY_FONT_REL: String="UIFont/fzzy.ttf"
const LEVEL_FONT_REL: String="UIFont/a11g2/20fangzheng.fnt"
const Develop=preload("res://scripts/original_brain/original_formal_develop_preview_stage77.gd")
var _develop: RefCounted=Develop.new()
var _develop_filter: int=0
var _develop_fixture_level: int=-1
var _develop_preview: Dictionary={}
const DevelopDetail=preload("res://scripts/original_brain/original_formal_develop_detail_stage77a.gd")
var _develop_detail: Control
var _develop_owned: Dictionary={}
var _develop_money: int=-1
var _develop_gold: int=-1
func bind_develop_detail_fixture(counts: Dictionary,money: int,gold: int) -> void:
    _develop_owned=counts.duplicate(true); _develop_money=money; _develop_gold=gold
func _close_develop_detail() -> void:
    if is_instance_valid(_develop_detail):
        _develop_detail.hide(); remove_child(_develop_detail); _develop_detail.queue_free()
        _develop_detail=null
        get_node("UIFabaoTabs").show()

const Research=preload("res://scripts/original_brain/original_research_recipe_stage76.gd")
var _research: RefCounted=Research.new()
var _research_page: int=1
var _research_fixture_level: int=-1
var _research_fixture_counts: Dictionary={}
var _research_qualified: bool=false
var _research_counts: Dictionary={}
var _research_filter: int=0
var _owned_filter: int=0
var _research_preview: Dictionary={}
const ResearchDetail=preload("res://scripts/original_brain/original_formal_research_detail_stage76b.gd")
var _research_detail: Control
var _research_fixture_money: int=-1
const DetailProjection=preload("res://scripts/original_brain/original_formal_fabaodesc_projection_stage73.gd")
const DetailView=preload("res://scripts/original_brain/original_formal_fabaodesc_view_stage73.gd")
const Profile=preload("res://scripts/original_brain/original_formal_baseinfo_projection_stage67.gd")
var _detail_profile: Dictionary={}
var _detail: Control
const Assets=preload("res://scripts/original_brain/original_formal_receipt_asset_owner_stage60.gd")
const Receipt=preload("res://scripts/original_brain/original_formal_signin_asset_receipt_stage59.gd")
const FILTERS=[0,"jp","fj","gr","yl","hd","dd"]
const FILTER_NAMES=["所有","舰炮","飞机","干扰弹","鱼雷","护盾","导弹"]
const H: float=822.0
signal close_requested
var _assets: RefCounted
var _status: Dictionary={}
var _all_rows: Array=[]
var _rows: Array=[]
var _missing: Array[String]=[]
var _last_route: Dictionary={}
var _filter: int=0
var _filters: Array[TextureButton]=[]
var _list: VBoxContainer
var _view: ScrollContainer
var _empty: Label
var _count: Label

func _tex(rel: String) -> Texture2D:
    var path: String = "res://legacy_res/"+rel
    if ResourceLoader.exists(path):
        var t: Texture2D = load(path) as Texture2D
        if t != null: return t
    if not _missing.has(rel): _missing.append(rel)
    return null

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
    # Application.lua sets the original default CCLabelTTF font for non-iOS.
    # Empty argument means source TTF, never the Godot theme fallback.
    var selected_font: String = BODY_FONT_REL if font_rel.is_empty() else font_rel
    var path: String = "res://legacy_res/"+selected_font
    var font: Font = load(path) as Font if ResourceLoader.exists(path) else null
    if font != null:
        n.add_theme_font_override("font",font)
    elif not _missing.has(selected_font):
        _missing.append(selected_font)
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
    name="NativePage_FabaoTabs_A11F"
    size=Vector2(640,1138)
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    var panel:=Control.new()
    panel.name="UIFabaoTabs"
    panel.position=Vector2(0,233)
    panel.size=Vector2(640,H)
    panel.mouse_filter=Control.MOUSE_FILTER_STOP
    add_child(panel)
    var mid:=NinePatchRect.new()
    mid.name="idMidSprite"
    mid.texture=_tex("UIPlay/beijing-mid.png")
    mid.size=panel.size
    mid.patch_margin_left=45
    mid.patch_margin_right=45
    mid.patch_margin_top=45
    mid.patch_margin_bottom=45
    mid.mouse_filter=Control.MOUSE_FILTER_IGNORE
    panel.add_child(mid)
    _sprite(panel,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    for i in range(4):
        var tab: TextureButton=_button(panel,"idPage"+str(i+1),"UIPlay/tab-sel.png" if i==0 else "UIPlay/tab-nor.png",Vector2([171,293,414,535][i],-33),Vector2.ZERO,func(): _tab_request(i+1))
        _label(tab,"idPage%dTxt"%(i+1),["装备","研制","开发","出售"][i],Vector2(5,3),tab.size,35,"FFFFFF","UIFont/35haohan.fnt",true)
    _button(panel,"idClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),func():
        if not is_instance_valid(_sale_modal): close_requested.emit())
    var list_panel:=Control.new()
    list_panel.name="UIFabaoList"
    list_panel.size=panel.size
    list_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
    panel.add_child(list_panel)
    # Source idFilterNode: horizontal 590x43 table, 95px cell stride, seven cells.
    var filter_view:=ScrollContainer.new()
    filter_view.name="idTitleView"
    filter_view.position=Vector2(24,27)
    filter_view.size=Vector2(590,43)
    filter_view.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
    filter_view.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
    list_panel.add_child(filter_view)
    var filters:=HBoxContainer.new()
    filters.name="idFilterNode"
    filters.add_theme_constant_override("separation",0)
    filter_view.add_child(filters)
    for i in range(7):
        var filter_btn:=TextureButton.new()
        filter_btn.name="FabaoClass_"+str(i)
        filter_btn.ignore_texture_size=true
        filter_btn.stretch_mode=TextureButton.STRETCH_SCALE
        filter_btn.custom_minimum_size=Vector2(95,41)
        filter_btn.pressed.connect(func(): select_filter(i))
        filters.add_child(filter_btn)
        _label(filter_btn,"idFuncName",FILTER_NAMES[i],Vector2.ZERO,Vector2(95,41),24,"FFD15F","",true)
        _filters.append(filter_btn)
    _view=ScrollContainer.new()
    _view.name="idView"
    _view.position=Vector2(0,78)
    _view.size=Vector2(640,H-108)
    _view.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
    _view.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
    list_panel.add_child(_view)
    _list=VBoxContainer.new()
    _list.name="idChildView"
    _list.add_theme_constant_override("separation",0)
    _list.custom_minimum_size=Vector2(640,0)
    _view.add_child(_list)
    # Keep filter input above the source list window boundary.
    filter_view.z_index=2
    _empty=_label(list_panel,"idNothing","当前没有可进行此操作的装备",Vector2(0,H/2-20),Vector2(640,40),30,"FF0000","",true)
    var count_bg: TextureRect=_sprite(list_panel,"idCountSprite","UIPlay/CardList/count.png",Vector2.ZERO)
    count_bg.position=Vector2(255,H+2-count_bg.size.y)
    _count=_label(count_bg,"idTotalNum","",Vector2.ZERO,count_bg.size,20,"cfa657","",true)
    if not has_meta("o7c_skip_receipt"): refresh_real()

# Explicit detached test inputs; never set from receipt, real inventory or save.
func bind_research_fixture(level: int, counts: Dictionary) -> void:
    _research_fixture_level=level
    _research_fixture_counts=counts.duplicate(true)

func bind_develop_fixture_level(level: int) -> void:
    _develop_fixture_level=level

func _develop_request(iid: int) -> void:
    _develop_preview={}
    for row in _rows:
        if int(row["instance_id"])==iid:
            _develop_preview=_develop.call("project",row["fabao"],{}, {},-1,-1,[])
            break
    _last_route={"ok":_develop_preview.get("ok",false),"page":3,"instance_id":iid,"reason":"SOURCE_DEVELOP_PREVIEW_ONLY" if _develop_preview.get("ok",false) else _develop_preview.get("reason","INSTANCE_NOT_FOUND"),"detail_ui":"SOURCE_DEVELOP_DETAIL_AVAILABLE","gameplay_authorized":false}
    if _develop_preview.get("ok",false):
        for row in _rows:
            if int(row["instance_id"])!=iid: continue
            _close_develop_detail()
            var v: Control=DevelopDetail.new(); add_child(v)
            if bool(v.call("configure",row,_develop_owned,_develop_money,_develop_gold,_develop_fixture_level)):
                _develop_detail=v; v.connect("close_requested",Callable(self,"_close_develop_detail")); get_node("UIFabaoTabs").hide()
                v.connect("o8c_request_intent",Callable(self,"_o8c_child_intent").bind(v))
                _last_route["detail_ui"]="SOURCE_DEVELOP_DETAIL_READONLY"
                _last_route["detail_open"]=true
            else:
                print("A11K1_DETAIL_BLOCKED "+JSON.stringify(v.get("missing")))
                remove_child(v); v.queue_free()
                _last_route["detail_ui"]="RESOURCE_OR_SOURCE_BLOCKED"
                _last_route["detail_open"]=false
            break
    print("A11K_DEVELOP_ROUTE "+JSON.stringify({"route":_last_route,"preview":_develop_preview}))

func _research_set_tabs() -> void:
    for n in range(1,5):
        var tab: TextureButton=get_node_or_null("UIFabaoTabs/idPage"+str(n)) as TextureButton
        if tab!=null: tab.texture_normal=_tex("UIPlay/tab-sel.png" if n==_research_page else "UIPlay/tab-nor.png")

# MAINLINE_RECOVERY_R3: reuse already-existing source projections in the normal shell.
# No authenticated player/account, no transaction acknowledgement and no forged inventory.
func _r3_readonly_tab(page: int) -> void:
    var sources_ok: bool=true
    var reason: String="SOURCE_ONLY_NO_LEDGER"
    if page==2:
        sources_ok=bool(_research.call("load_source"))
        reason="RESEARCH_SOURCE_PREVIEW_AUTHORITY_HOLD"
    elif page==3:
        sources_ok=bool(_develop.call("load_source"))
        reason="DEVELOP_SOURCE_PREVIEW_AUTHORITY_HOLD"
    elif page==4:
        sources_ok=bool(_sale.call("load_source"))
        reason="SALE_QUOTE_READONLY_AUTHORITY_HOLD"
    elif page!=1:
        _last_route={"ok":false,"page":page,"reason":"TAB_OUT_OF_RANGE","gameplay_authorized":false}
        return
    if not sources_ok:
        _last_route={"ok":false,"page":page,"reason":"ORIGINAL_SOURCE_CONTRACT_UNAVAILABLE","gameplay_authorized":false}
        _r3_notice(page,_last_route["reason"])
        print("R3_FABAO_TAB "+JSON.stringify(_last_route))
        return
    _sale_selected.clear()
    _sale_intent={}
    _research_qualified=false
    _research_counts={}
    _research_fixture_money=-1
    _research_page=page
    _research_set_tabs()
    var idx: int=_owned_filter
    if page==2: idx=_research_filter
    elif page==3: idx=_develop_filter
    elif page==4: idx=_sale_filter
    select_filter(idx)
    _last_route={"ok":true,"page":page,"reason":reason,"scope":"R3_FORMAL_SOURCE_READONLY","gameplay_authorized":false,"master_blocked":14,"live_player":false,"owned_instances_authenticated":false}
    _r3_notice(page,reason)
    print("R3_FABAO_TAB "+JSON.stringify(_last_route))

func _r3_notice(page: int, reason: String) -> void:
    var root: Control=get_node_or_null("UIFabaoTabs") as Control
    if root==null: return
    var notice: Label=root.get_node_or_null("R3SourceBoundary") as Label
    if notice==null:
        notice=Label.new()
        notice.name="R3SourceBoundary"
        notice.position=Vector2(33,H-45.0)
        notice.size=Vector2(575,32)
        notice.z_index=8
        notice.mouse_filter=Control.MOUSE_FILTER_IGNORE
        notice.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
        notice.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
        notice.add_theme_font_size_override("font_size",18)
        notice.add_theme_color_override("font_color",Color("FFE0A6"))
        root.add_child(notice)
    notice.visible=page!=1
    if page==2: notice.text="研制图谱仅供查看 · 未认证玩家等级与材料账本"
    elif page==3: notice.text="开发页面仅供查看 · 正式装备实例及材料账本未接线"
    elif page==4: notice.text="出售报价预览 · 未获得交易回执，不会删除装备"
    else: notice.text=reason
    if page in [3,4] and _rows.is_empty():
        _empty.text="当前没有可验证的装备实例"
        _empty.visible=true

func r3_readonly_report() -> Dictionary:
    return _last_route.duplicate(true)

func _tab_request(page: int) -> void:
    if is_instance_valid(_sale_modal): return
    _close_upgrade_detail()
    _close_develop_detail()
    _close_research_detail()
    if bool(get_meta("mainline_r3_readonly",false)):
        _r3_readonly_tab(page)
        return
    if page==2:
        var level: Variant=null
        var scope: String="GM_DEV_ONLY"
        _research_qualified=false
        _research_counts={}
        if _research_fixture_level>=0:
            level=_research_fixture_level
            _research_counts=_research_fixture_counts.duplicate(true)
            _research_qualified=true
            scope="DETACHED_VALIDATION_ONLY"
        else:
            var root_path: String=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
            var status: Dictionary=Profile.new().call("read_gm",root_path.path_join("_SAVE/jn_gm_player_state_v1.json"))
            if status.get("ok",false): level=status.get("level")
        if level==null or int(level)<7:
            _last_route={"ok":false,"page":2,"reason":"PLAYER_LEVEL_UNQUALIFIED" if level==null else "7级开启","scope":scope}
        elif not bool(_research.call("load_source")):
            _last_route={"ok":false,"page":2,"reason":"SOURCE_RECIPE_CONTRACT_INVALID"}
        else:
            _research_page=2
            _research_preview={}
            _research_set_tabs()
            select_filter(_research_filter)
            _last_route={"ok":true,"page":2,"reason":"SOURCE_CATALOG_ONLY","scope":scope,"gameplay_authorized":false}
    elif page==3:
        var level: Variant=null
        var scope: String="GM_DEV_ONLY"
        if _develop_fixture_level>=0 or _research_fixture_level>=0:
            level=_develop_fixture_level if _develop_fixture_level>=0 else _research_fixture_level
            scope="DETACHED_VALIDATION_ONLY"
        else:
            var root_path: String=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
            var status: Dictionary=Profile.new().call("read_gm",root_path.path_join("_SAVE/jn_gm_player_state_v1.json"))
            if status.get("ok",false): level=status.get("level")
        if level==null or int(level)<16:
            _last_route={"ok":false,"page":3,"reason":"PLAYER_LEVEL_UNQUALIFIED" if level==null else "16级开启","scope":scope}
        elif not bool(_develop.call("load_source")):
            _last_route={"ok":false,"page":3,"reason":"DEVELOP_SOURCE_CONTRACT_INVALID"}
        else:
            _research_page=3
            _develop_preview={}
            _research_set_tabs()
            select_filter(_develop_filter)
            _last_route={"ok":true,"page":3,"reason":"SOURCE_DEVELOP_LIST_ONLY","scope":scope,"gameplay_authorized":false}
    elif page==4:
        var level: Variant=null
        if _research_fixture_level>=0:
            level=_research_fixture_level
        else:
            var root_path: String=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir()
            var status: Dictionary=Profile.new().call("read_gm",root_path.path_join("_SAVE/jn_gm_player_state_v1.json"))
            if status.get("ok",false): level=status.get("level")
        if level==null or int(level)<5:
            _last_route={"ok":false,"page":4,"reason":"PLAYER_LEVEL_UNQUALIFIED" if level==null else "5级开启"}
        elif not bool(_sale.call("load_source")):
            _last_route={"ok":false,"page":4,"reason":"SOURCE_SALE_CONTRACT_INVALID"}
        else:
            _research_page=4
            _research_set_tabs()
            select_filter(_sale_filter)
            _last_route={"ok":true,"page":4,"reason":"SOURCE_SALE_READONLY","gameplay_authorized":false}
    elif page==1:
        if _research_page!=1:
            _research_page=1
            _research_preview={}
            _research_set_tabs()
            select_filter(_owned_filter)
        _last_route={"ok":true,"page":1,"reason":"FIRST_TAB_ONLY"}
    else:
        _last_route={"ok":false,"page":page,"reason":"ORIGINAL_TAB_NOT_IMPLEMENTED"}
    print("A11F_TAB_ROUTE "+JSON.stringify(_last_route))

func _research_request(id: int) -> void:
    _close_research_detail()
    var row: Dictionary=_research.call("preview",id,_research_counts,_research_qualified)
    var st: int=int(row.get("state",0))
    _research_preview={}
    if row.is_empty() or st==4 or st==-2:
        _last_route={"ok":false,"fabao_id":id,"reason":"MATERIAL_STATE_UNQUALIFIED" if st==-2 else "SOURCE_RECIPE_UNAVAILABLE","gameplay_authorized":false}
    else:
        _research_preview=row
        _last_route={"ok":true,"fabao_id":id,"reason":"SOURCE_RECIPE_PROJECTION_ONLY","detail_ui":"NOT_CERTIFIED","gameplay_authorized":false}
        _open_research_detail(row)
    print("A11J_RECIPE_ROUTE "+JSON.stringify({"route":_last_route,"recipe":_research_preview}))

# Original SCFabaoTabs.SetEnhanceFabaoListUIParams. Guide branch retained as an explicit
# parameter for formula tests; the formal page never asserts guide visibility.
func bind_research_money_fixture(money: int) -> void:
    _research_fixture_money=money

func _close_research_detail() -> void:
    if is_instance_valid(_research_detail):
        _research_detail.hide()
        remove_child(_research_detail)
        _research_detail.queue_free()
        _research_detail=null
        get_node("UIFabaoTabs").show()

func _open_research_detail(row: Dictionary) -> void:
    _close_research_detail()
    var v: Control=ResearchDetail.new()
    add_child(v)
    if not bool(v.call("configure",row,_research_fixture_money if _research_qualified else -1)):
        print("A11J2_DETAIL_BLOCKED "+JSON.stringify(v.get("missing")))
        remove_child(v)
        v.queue_free()
        _last_route["detail_open"]=false
        return
    _research_detail=v
    v.connect("close_requested",func(): _close_research_detail())
    if _o8f_session_ready():
        v.call("enable_o8f_make",_o8gd_research_allowed(row))
        v.connect("o8f_make_intent",Callable(self,"_o8f_child_intent").bind(v))
    get_node("UIFabaoTabs").hide()
    _last_route["detail_open"]=true
    _last_route["detail_ui"]="SOURCE_BASE_RECIPE_PREVIEW"

func source_weight(fb: Dictionary, loc: Dictionary, filter_type: Variant, guide_visible: bool=false) -> float:
    var w: float=float({"orange":200,"purple":150,"blue":100,"green":50,"white":5}.get(fb.get("color"),0))
    w+=500.0 if loc.get("where")=="EQUIPPED" else 180.0
    if filter_type is String and fb.get("element_type")==filter_type: w+=10000.0
    if int(fb["m_fabao_id"])==221112001 and guide_visible: w+=1000000.0+500.0*float(fb["m_level"])
    return w+float(fb["m_level"])*0.01+float(fb["m_fabao_id"])*0.000001

func source_filter(fb: Dictionary, filter_type: Variant) -> bool:
    var elem: String=str(fb.get("element_type",""))
    return elem not in ["xb","yb","tb"] and (typeof(filter_type)==TYPE_INT and int(filter_type)==0 or filter_type is String and elem==filter_type)

func refresh_real() -> void:
    var path: String=ProjectSettings.globalize_path("res://").trim_suffix("/").get_base_dir().path_join("_SAVE/signin_local_state.json")
    bind_snapshot(Receipt.new().call("snapshot",path))

func bind_snapshot(snapshot: Dictionary) -> void:
    _o7c_state={}
    if has_meta("o7c_generation"): remove_meta("o7c_generation")
    _sale_close_screen(false)
    _sale_selected.clear()
    _sale_filter=0
    _sale_intent={}
    _close_upgrade_detail()
    _upgrade_fixture_level=-1
    _upgrade_fixture_money=-1
    _upgrade_fixture_counts={}
    _close_enhance_detail()
    _enhance_fixture_level=-1
    _enhance_fixture_money=-1
    _close_develop_detail()
    _develop_owned={}
    _develop_money=-1
    _develop_gold=-1
    _close_detail()
    _research_page=1
    _research_filter=0
    _owned_filter=0
    _develop_filter=0
    _develop_fixture_level=-1
    _develop_preview={}
    _research_fixture_level=-1
    _research_fixture_money=-1
    _research_fixture_counts={}
    _research_counts={}
    _research_qualified=false
    _research_preview={}
    _research_set_tabs()
    _detail_profile={}
    if _assets!=null: _assets.call("close")
    _assets=Assets.new()
    _status=_assets.call("load_receipt_snapshot",snapshot)
    _all_rows.clear()
    _last_route={}
    if _status.get("ok",false):
        var projected: Dictionary=_assets.call("equipment_rows")
        if projected.get("ok",false): _all_rows=projected["rows"]
        else: _status={"ok":false,"reason":projected.get("reason","")}
    select_filter(0)

func select_filter(i: int) -> void:
    if i<0 or i>=FILTERS.size() or is_instance_valid(_sale_modal): return
    _filter=i
    if _research_page==4: _sale_filter=i
    elif _research_page==2: _research_filter=i
    elif _research_page==3: _develop_filter=i
    else: _owned_filter=i
    for j in range(_filters.size()):
        var btn: TextureButton=_filters[j]
        btn.texture_normal=_tex("UIPlay/EquipList/btn_fabaoleibie_"+("sel" if i==j else "nor")+".png")
        var label: Label=btn.get_node("idFuncName") as Label
        label.add_theme_color_override("font_color",Color("FFEABD" if i==j else "FFD15F"))
    _rows.clear()
    for child in _list.get_children():
        _list.remove_child(child)
        child.queue_free()
    _sale_layout(_research_page==4)
    if _research_page==4:
        _rows=_sale.call("rows",_all_rows,FILTERS[i])
        for row in _rows: _cell(row)
        _view.scroll_vertical=0
        _empty.visible=_rows.is_empty() and _status.get("ok",false)
        _count.text=str(_rows.size())+"/—" if _status.get("ok",false) else ""
        _sale_update()
        return
    if _research_page==2:
        _rows=_research.call("rows",FILTERS[i],_research_counts,_research_qualified)
        for row in _rows: _cell(row)
        _view.scroll_vertical=0
        _empty.visible=_rows.is_empty()
        _count.text=str(_rows.size())
        print("A11J_RESEARCH_LIST "+JSON.stringify(report()))
        return
    for row in _all_rows:
        var fb: Dictionary=row["fabao"]
        if source_filter(fb,FILTERS[i]):
            var r: Dictionary=row.duplicate(true)
            r["weight"]=_develop.call("weight",fb,row["location"],FILTERS[i]) if _research_page==3 else source_weight(fb,row["location"],FILTERS[i])
            _rows.append(r)
    _rows.sort_custom(func(a: Dictionary,b: Dictionary): return a["weight"]>b["weight"] if a["weight"]!=b["weight"] else a["instance_id"]<b["instance_id"])
    for row in _rows: _cell(row)
    _view.scroll_vertical=0
    _empty.visible=_rows.is_empty() and _status.get("ok",false)
    _count.text=str(_rows.size())+"/—" if _status.get("ok",false) else ""
    print("A11F_FORMAL_FABAOLIST "+JSON.stringify(report()))

func bind_detail_fixture(snapshot: Dictionary, raw_profile: Dictionary) -> Dictionary:
    bind_snapshot(snapshot)
    if not _status.get("ok",false) or not snapshot.get("exists",false): return {"ok":false,"reason":"FIXTURE_SNAPSHOT_INVALID"}
    _detail_profile=Profile.new().call("project_response",raw_profile)
    return _detail_profile.duplicate(true)

func _close_detail() -> void:
    if is_instance_valid(_detail):
        _detail.hide()
        _detail.queue_free()
        if _detail.get_parent()==self: remove_child(_detail)
    _detail=null
    var tabs: Control=get_node_or_null("UIFabaoTabs") as Control
    if is_instance_valid(tabs): tabs.show()

func _open_detail(d: Dictionary) -> bool:
    _close_detail()
    if not d.get("ok",false): return false
    var view: Control=DetailView.new()
    add_child(view)
    if not view.call("configure",d):
        remove_child(view); view.queue_free(); return false
    _detail=view
    view.connect("close_requested",func(): _close_detail())
    get_node("UIFabaoTabs").hide()
    return true

func _instance_request(iid: int) -> void:
    if not _o7c_state.is_empty():
        _o7c_open_instance(iid); return
    _last_route={"ok":false,"instance_id":iid,"reason":"LIVE_PLAYER_UNQUALIFIED","gameplay_authorized":false}
    if not _detail_profile.is_empty():
        if not _detail_profile.get("source_gate_pass",false):
            _last_route["reason"]="FIXTURE_SOURCE_GATE_BLOCKED"
            _last_route["message"]="6级开启"
        else:
            var d: Dictionary=DetailProjection.new().call("project_instance",_assets,iid)
            _last_route["ok"]=_open_detail(d)
            _last_route["reason"]="FIXTURE_READONLY" if _last_route["ok"] else d.get("reason","VISUAL_SCOPE_BLOCKED")
    print("A11F_FABAO_ROUTE "+JSON.stringify(_last_route))

func _quality(color: String) -> String:
    # Same provisional color mapping as CardList; native setColorByStr not certified.
    return str({"orange":"FE8A01","purple":"D57EFF","blue":"58B7FF","green":"7DDE65","white":"FFFFFF"}.get(color,"FFFFFF"))

func _cell(row: Dictionary) -> void:
    var fb: Dictionary=row["fabao"]
    var cfg: Dictionary=row["config"]
    var iid: int=int(row["instance_id"])
    var node:=Control.new()
    var researching: bool=_research_page==2
    node.name=("ResearchConfig_" if researching else "FabaoInstance_")+str(iid)
    node.custom_minimum_size=Vector2(640,128)
    node.mouse_filter=Control.MOUSE_FILTER_IGNORE
    _list.add_child(node)
    _sprite(node,"idBack","UICellBack/cellBack_Style1_nor.png",Vector2(320,64))
    var portrait: TextureButton=_button(node,"idSprite","UIPlay/110x110card.png",Vector2(92,63),Vector2(110,110),func():
        if researching: _research_request(iid)
        elif _research_page==3: _develop_request(iid)
        elif _research_page==4: _instance_request(iid)
        else: _instance_request(iid))
    var color: String=str(cfg["color"])
    _sprite(portrait,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    _sprite(portrait,"idHeadImage","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    _sprite(portrait,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55))
    var elem: TextureRect=_sprite(portrait,"idType","UIIcon/EquipType/elem-"+str(fb["element_type"])+".png",Vector2.ZERO)
    elem.position=Vector2(107,3)-Vector2(elem.size.x,0)
    _label(portrait,"idLevel",str(int(fb["m_level"])),Vector2(0,84),Vector2(36,24),20,"FFFFFF",LEVEL_FONT_REL,true)
    var enchant: int=int(fb.get("m_enchant_level",-1 if not _o7c_state.is_empty() else 0))
    var dev: TextureRect=_sprite(portrait,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2.ZERO)
    dev.position=Vector2(5,80-dev.size.y)
    for k in range(1,7):
        var star: TextureRect=_sprite(dev,"idKaiFaLevel"+str(k),"UIIcon/kf_level_star.png",Vector2.ZERO)
        star.position=Vector2(0,dev.size.y-star.size.y-(k-1)*12)
        star.visible=k<=enchant
    dev.visible=enchant>=0
    var gz: int=int(floor(float(int(fb["m_fabao_id"])%1000)/100.0))
    if gz>0: _label(portrait,"idGaiZaoLevel","+"+str(gz),Vector2(70,84),Vector2(35,24),20,"FFFFFF",LEVEL_FONT_REL,true)
    var name_color: String=str({"white":"BDFFF1","green":"66FE0A","blue":"02DEFF","purple":"FD6BFF","orange":"FFD94A"}.get(color,"FFFFFF")) if _research_page==4 else _quality(color)
    _label(node,"idName",str(cfg["name"]),Vector2(160,7),Vector2(290,32),25,name_color)
    var host: Label=_label(node,"idHost",str(row["host_name"]),Vector2(420,7),Vector2(180,32),25,_quality(str(row["host_color"])))
    host.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
    _sprite(node,"idPowerIcon","UIPlay/prop-hp.png",Vector2(165,68),0.9375)
    var power_label: Label=_label(node,"idPower",str(int(fb["power"])),Vector2(185,49),Vector2(165,34),25,"F0FFFC")
    if _research_page==4:
        power_label.size.y=power_label.get_combined_minimum_size().y; power_label.position.y=83-power_label.size.y
    var range_code: String=str(fb.get("range",""))
    var range_text: String=str({"single":"单体","single2":"后排单体","vert":"竖排","horz":"横排","horz1":"前排","horz2":"后排"}.get(range_code,""))
    var range_icon: String=str({"single":"dt","single2":"dt","vert":"sp","horz":"hp","horz1":"hp","horz2":"hp"}.get(range_code,""))
    if range_code=="rand":
        var num: int=int(fb.get("num",0))
        range_text="全体" if num>=5 else ("随机单体" if num==1 else ("随机%d个"%num if num>=2 else "随机"))
        range_icon="qt" if num>=5 else "sj"
    if not range_icon.is_empty(): _sprite(node,"idSkill","UIIcon/SkillType/skill-"+range_icon+".png",Vector2(165,98),0.9375)
    var range_label: Label=_label(node,"idSkillRange",range_text,Vector2(185,86),Vector2(108,28),20,"FFCD93")
    if _research_page==4:
        range_label.size.y=range_label.get_combined_minimum_size().y; range_label.position.y=113-range_label.size.y
    var skill: String=str(fb.get("skill",""))
    var skill_text: String=str({"attack":"伤害","shield":"吸收伤害","stun":"定身","silence":"沉默","break":"破盾"}.get(skill,""))
    if not skill_text.is_empty(): _sprite(node,"idSkillMsgIcon","UIIcon/SkillType/skill-"+skill+".png",Vector2(278,98),0.9375)
    var skill_label: Label=_label(node,"idSkillMsg",skill_text,Vector2(293,86),Vector2(92,28),20,"FFCD93")
    if _research_page==4:
        skill_label.size.y=skill_label.get_combined_minimum_size().y; skill_label.position.y=113-skill_label.size.y
    if researching:
        var st: int=int(row["research_state"])
        var text_value: String=str({3:"可研制",2:"材料不足",0:"没有图纸",4:"缺少图纸",-2:"未核验"}.get(st,"有BUG"))
        # Cocos source LeftBottom(525,43) -> local center(525,85).
        _label(node,"idCreateNotEnough",text_value,Vector2(425,67),Vector2(200,36),25,"FFD15F" if st==3 else ("D9D9D9" if st==-2 else "FF000C"),"",true)
        portrait.disabled=st==4 or st==-2
        if portrait.disabled: portrait.texture_disabled=portrait.texture_normal
        if st==4: (node.get_node("idBack") as TextureRect).texture=_tex("UICellBack/cellBack_Style1_dis.png")
        return
    if _research_page==4:
        # Original sale cell has no host, enhance or upgrade action.
        host.hide()
        var price: int=int(_sale.call("price",row))
        var price_label: Label=_label(node,"idSellMoney","资源:"+str(price) if price>0 else ("资源:?" if price<0 else ""),Vector2(410,7),Vector2(190,32),22,"FFD15F")
        price_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
        var box: TextureRect=_sprite(node,"idCheckBox","UIPlay/CardList/check-k.png",Vector2(550,81))
        _sprite(box,"idCheckBoxSelect","UIPlay/CardList/check.png",box.size*0.5).visible=_sale_selected.has(iid)
        var hit:=Button.new()
        hit.name="idSaleCellTouch"; hit.flat=true; hit.size=Vector2(640,128); hit.focus_mode=Control.FOCUS_NONE
        hit.pressed.connect(Callable(self,"_sale_toggle").bind(iid)); node.add_child(hit)
        # Portrait retains existing certified detail gate; row selects.
        node.move_child(hit,1)
        return
    if _research_page==3: return # source development list hides both action buttons
    var caps: Dictionary={"green":20,"blue":40,"purple":70,"orange":99}
    if caps.has(color) and int(fb["m_level"])<int(caps[color]):
        var preview_enabled: bool=_enhance_fixture_level>=1
        var enhance: TextureButton=_button(node,"idLianGong","UIPlay/btn-3-nor.png" if preview_enabled else "UIPlay/btn-3-dis.png",Vector2(438,84),Vector2(105,38),func(): _enhance_request(iid))
        enhance.texture_disabled=_tex("UIPlay/btn-3-dis.png")
        if preview_enabled: enhance.texture_pressed=_tex("UIPlay/btn-3-sel.png")
        enhance.disabled=not preview_enabled
        _label(enhance,"idText","强 化",Vector2.ZERO,enhance.size,25,"FFFFFF","UIFont/25haohan.fnt",true)
    if int(cfg.get("upgrade_id",0))>0:
        var upgrade_preview: bool=_upgrade_fixture_level>=12
        var modify: TextureButton=_button(node,"idFuMo","UIPlay/btn-3-nor.png" if upgrade_preview else "UIPlay/btn-3-dis.png",Vector2(548,84),Vector2(105,38),func(): _upgrade_request(iid))
        modify.texture_disabled=_tex("UIPlay/btn-3-dis.png")
        if upgrade_preview: modify.texture_pressed=_tex("UIPlay/btn-3-sel.png")
        modify.disabled=not upgrade_preview
        _label(modify,"idText","改 造",Vector2.ZERO,modify.size,25,"FFFFFF","UIFont/25haohan.fnt",true)

func report() -> Dictionary:
    if _research_page==4:
        return {"ok":_status.get("ok",false),"page":4,"rows":_rows.size(),"filter":_filter,"selected":_sale_selected.duplicate(),"quote":_sale.call("quote",_all_rows,_sale_selected),"intent":_sale_intent.duplicate(true),"missing_resources":_missing.duplicate(),"gameplay_authorized":false,"master_blocked":14}
    if _research_page==2:
        return {"ok":true,"page":2,"rows":_rows.size(),"filter":_filter,"material_state":"FIXTURE_ONLY" if _research_qualified else "UNQUALIFIED","missing_resources":_missing.duplicate(),"gameplay_authorized":false,"master_blocked":14,"detail_ui":"NOT_CERTIFIED"}
    if _research_page==3:
        return {"ok":_status.get("ok",false),"page":3,"rows":_rows.size(),"filter":_filter,"missing_resources":_missing.duplicate(),"gameplay_authorized":false,"master_blocked":14,"detail_ui":"SOURCE_DEVELOP_DETAIL_AVAILABLE"}
    return {"ok":_status.get("ok",false),"reason":_status.get("reason",""),"rows":_rows.size(),"all_owned":_all_rows.size(),"filter":_filter,"missing_resources":_missing.duplicate(),"scope":"LOCAL_UNVERIFIED_RESPONSE_ONLY" if _o7c_state.is_empty() else _o7c_state["scope"],"fabao_detail":"BLOCKED" if _o7c_state.is_empty() else "JOURNAL_READONLY","gameplay_authorized":false,"master_blocked":14}

func _exit_tree() -> void:
    if _assets!=null: _assets.call("close")

# Stage80: sale list is an isolated read-only projection of the existing owner.
func _sale_layout(active: bool) -> void:
    var panel: Control=get_node("UIFabaoTabs/UIFabaoList") as Control
    var count_bg: Control=panel.get_node("idCountSprite") as Control
    if not active:
        if is_instance_valid(_sale_footer):
            remove_sale_footer()
        _view.size=Vector2(640,H-108)
        count_bg.position.y=H+2-count_bg.size.y
        return
    if not is_instance_valid(_sale_footer):
        _sale_footer=Control.new(); _sale_footer.name="idBottom"; _sale_footer.size=Vector2(640,120); _sale_footer.mouse_filter=Control.MOUSE_FILTER_STOP; panel.add_child(_sale_footer)
        var bottom: TextureRect=_sprite(_sale_footer,"idBottomBack","UIPlay/CardList/bottom.png",Vector2(320,120))
        bottom.position.y=120-bottom.size.y
        _label(_sale_footer,"idSellSelectedLab","选中装备：",Vector2(40,27),Vector2(120,32),25,"FFD15F")
        _label(_sale_footer,"idSellSelectedNum","0",Vector2(160,27),Vector2(70,32),25,"FFFBF0")
        _label(_sale_footer,"idSellMoneyLab","出售资源：",Vector2(40,61),Vector2(120,32),25,"FFD15F")
        var coin: TextureRect=_sprite(_sale_footer,"idMoneyIcon","UIPlay/CardUpgrade/prop-money.png",Vector2(175,77)); coin.position.x=190-coin.size.x
        _label(_sale_footer,"idSellMoney","0",Vector2(190,61),Vector2(100,32),25,"FFFBF0")
        for j in range(2):
            var btn: TextureButton=_button(_sale_footer,["idFilter","idOk"][j],"UIPlay/btn-1-nor.png",Vector2([370,540][j],65),Vector2(174,68),Callable(self,"_sale_open_screen") if j==0 else Callable(self,"_sale_submit"))
            btn.texture_pressed=_tex("UIPlay/btn-1-sel.png")
            _label(btn,"idText",["筛 选","确 定"][j],Vector2.ZERO,btn.size,30,"FFFFFF","UIFont/30haohan.fnt",true)
    # Same explicitly marked safe-area adaptation as M3A, not native CCLReader certification.
    _sale_footer.position=Vector2(0,H-120)
    count_bg.position.y=minf(H+2-count_bg.size.y,_sale_footer.position.y-count_bg.size.y)
    _view.size=Vector2(640,maxf(0,count_bg.position.y-78))
    _sale_footer.z_index=3
func remove_sale_footer() -> void:
    _sale_footer.hide(); _sale_footer.get_parent().remove_child(_sale_footer); _sale_footer.queue_free(); _sale_footer=null
func _sale_update() -> void:
    if not is_instance_valid(_sale_footer): return
    var q: Dictionary=_sale.call("quote",_all_rows,_sale_selected)
    _sale_footer.get_node("idSellSelectedNum").text=str(_sale_selected.size())
    _sale_footer.get_node("idSellMoney").text=str(q["money"]) if q["ok"] else "?"
    for row in _rows:
        var iid: int=int(row["instance_id"])
        var tick: Control=_list.get_node_or_null("FabaoInstance_"+str(iid)+"/idCheckBox/idCheckBoxSelect") as Control
        if tick!=null: tick.visible=_sale_selected.has(iid)
func _sale_toggle(iid: int) -> void:
    if _research_page!=4 or is_instance_valid(_sale_modal): return
    for row in _rows:
        if int(row["instance_id"])==iid:
            if _sale_selected.has(iid): _sale_selected.erase(iid)
            else: _sale_selected.append(iid)
            _sale_intent={}; _sale_update(); return
func _sale_submit() -> void:
    if _research_page!=4 or is_instance_valid(_sale_modal): return
    _sale_intent=_sale.call("quote",_all_rows,_sale_selected)
    if _sale_intent["ok"] and not _sale_selected.is_empty():
        _sale_intent["reason"]="HIGH_QUALITY_CONFIRMATION_PENDING" if _sale_intent["high_quality"] else "CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"
        if _sale_intent["high_quality"]: _sale_open_confirm()
        else: _o8d_submit_sale(false)
    print("A11N_SALE_INTENT "+JSON.stringify(_sale_intent))
func _sale_center_label(p: Control,id: String,t: String,center: Vector2,fs: int,col: String,font: String="") -> Label:
    var n: Label=_label(p,id,t,Vector2.ZERO,Vector2.ZERO,fs,col,font,true)
    n.size=n.get_combined_minimum_size(); n.position=center-n.size*0.5
    return n
func _sale_nine(p: Control,id: String,rel: String,xy: Vector2,wh: Vector2) -> NinePatchRect:
    var n:=NinePatchRect.new(); n.name=id; n.texture=_tex(rel); n.position=xy; n.size=wh; n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    if n.texture!=null:
        var sz: Vector2=n.texture.get_size()
        n.patch_margin_left=int(sz.x/3.0); n.patch_margin_right=n.patch_margin_left; n.patch_margin_top=int(sz.y/3.0); n.patch_margin_bottom=n.patch_margin_top
    p.add_child(n); return n
func _sale_screen_allowed() -> bool:
    return _research_page==4
func _sale_open_screen() -> void:
    if not _sale_screen_allowed() or is_instance_valid(_sale_modal): return
    _sale_screen_colors=[]
    var modal:=Control.new(); modal.name="SellScreening_A11N"; modal.size=size; modal.mouse_filter=Control.MOUSE_FILTER_STOP; modal.z_index=500; add_child(modal); _sale_modal=modal
    var cover: TextureRect=_sprite(modal,"idScreenCover","UIPlay/screencover.png",size*0.5); cover.position=Vector2.ZERO; cover.size=size
    var layer:=Control.new(); layer.name="idLayer"; layer.size=Vector2(537,400); layer.position=(size-layer.size)*0.5; modal.add_child(layer)
    _sale_nine(layer,"idFrame","UIPlay/kb-scale.png",Vector2.ZERO,layer.size)
    var title: TextureRect=_sprite(layer,"idTitle","UIPlay/EquipList/biaotidikuang.png",Vector2(268.5,-20))
    _sale_center_label(title,"idTitleText","出 售",title.size*0.5,30,"FFFFFF","UIFont/30haowei.fnt")
    for j in range(3):
        var code: String=["Yi","Er","San"][j]; var col: String=["white","green","blue"][j]
        var btn: TextureButton=_button(layer,"id"+code+"Xing","UIPlay/EquipList/btn_xingji_nor_"+["bai","lv","lan"][j]+".png",Vector2(268.5,[65,150,235][j]),Vector2(244,51),Callable(self,"_sale_screen_toggle").bind(col))
        btn.texture_pressed=btn.texture_normal
        var tick: TextureRect=_sprite(layer,"id"+code+"XingSel","UIPlay/CardList/check.png",Vector2(173,[69,154,239][j])); tick.hide()
        # XML declares these text labels hidden; do not invent visible labels over the source button art.
    _sale_center_label(layer,"idMultiHint","(可多选出售)",Vector2(268.5,295),18,"838383")
    _sale_nine(layer,"idBottomDecor","UIPlay/kb-scale_zs.png",Vector2(44.5,333.5),Vector2(448,57))
    var all_btn: TextureButton=_button(layer,"idXuanZeQB","UIPlay/btn-1-nor.png",Vector2(173.5,362),Vector2(174,68),Callable(self,"_sale_screen_all"))
    var ok: TextureButton=_button(layer,"idQueRen","UIPlay/btn-1-nor.png",Vector2(363.5,362),Vector2(174,68),Callable(self,"_sale_close_screen").bind(true))
    for btn in [all_btn,ok]: btn.texture_pressed=_tex("UIPlay/btn-1-sel.png")
    _sale_center_label(all_btn,"idText","选择全部",all_btn.size*0.5,25,"FFFFFF","UIFont/25haohan.fnt")
    _sale_center_label(ok,"idText","确 定",ok.size*0.5,30,"FFFFFF","UIFont/30haohan.fnt")
    _button(layer,"idClose","UIPlay/btn-closedlg.png",Vector2(487,10),Vector2(75,77),Callable(self,"_sale_close_screen").bind(false))
func _sale_screen_toggle(col: String) -> void:
    if not is_instance_valid(_sale_modal): return
    if _sale_screen_colors.has(col): _sale_screen_colors.erase(col)
    else: _sale_screen_colors.append(col)
    _sale_screen_refresh()
func _sale_screen_all() -> void:
    if not is_instance_valid(_sale_modal): return
    _sale_screen_colors=[] if _sale_screen_colors.size()==3 else ["white","green","blue"]
    _sale_screen_refresh()
func _sale_screen_refresh() -> void:
    for j in range(3):
        var mark: Control=_sale_modal.get_node("idLayer/id"+["Yi","Er","San"][j]+"XingSel") as Control
        mark.visible=_sale_screen_colors.has(["white","green","blue"][j])
func _sale_close_screen(commit: bool) -> void:
    if not is_instance_valid(_sale_modal): return
    if _sale_modal.name=="SaleConfirm_A11N1":
        _sale_finish_confirm(false)
        return
    if commit:
        _sale_selected=_sale.call("screen",_rows,_sale_screen_colors)
        _sale_intent={}
    _sale_modal.hide(); remove_child(_sale_modal); _sale_modal.queue_free(); _sale_modal=null
    _sale_update()

# OkCancelDlg is SCComfirm (not BigComfirm). No type argument => one OK + X.
func _sale_open_confirm() -> void:
    if is_instance_valid(_sale_modal): return
    _sale_confirm_ids=_sale_selected.duplicate()
    _sale_confirm_money=int(_sale_intent["money"])
    var modal:=Control.new(); modal.name="SaleConfirm_A11N1"; modal.size=size; modal.mouse_filter=Control.MOUSE_FILTER_STOP; modal.z_index=500; add_child(modal); _sale_modal=modal
    _sale_nine(modal,"idScreenCover","UIPlay/screencover.png",Vector2.ZERO,size)
    var layer:=Control.new(); layer.name="idLayer"; layer.size=Vector2(537,400); layer.position=(size-layer.size)*0.5; modal.add_child(layer)
    _sale_nine(layer,"idFrame","UIPlay/kb-scale.png",Vector2.ZERO,layer.size)
    var title: TextureRect=_sprite(layer,"idBottomBack","UIPlay/biaotidikuang.png",Vector2(268.5,16))
    title.position.y=16-title.size.y
    _sale_center_label(title,"idTitleLab","提 示",title.size*0.5,30,"FFFFFF","UIFont/a11g2/30haohan.fnt")
    var decor: TextureRect=_sprite(layer,"idActionDecor","UIPlay/kb-scale_zs.png",Vector2(268.5,393))
    decor.position.y=393-decor.size.y
    # UIComfirm.Show rich branch: Bottom(-160,110), Dim(330,200).
    # CCLReader native RichLabel origin is not available: adapt a fixed box
    # from the bottom-left source point, no extra invented rich runs.
    var text:=Label.new(); text.name="idRichContent"; text.mouse_filter=Control.MOUSE_FILTER_IGNORE
    text.clip_text=true; text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
    text.add_theme_font_override("font",load("res://legacy_res/UIFont/fzzy.ttf") as Font)
    text.add_theme_font_size_override("font_size",25); text.add_theme_color_override("font_color",Color("FFFFFF")); text.add_theme_constant_override("line_spacing",15)
    text.vertical_alignment=VERTICAL_ALIGNMENT_TOP; text.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
    layer.add_child(text); text.position=Vector2(108.5,90); text.size=Vector2(330,200)
    text.text="出售的装备中含有高品质装备，是否出售？"
    var ok: TextureButton=_button(layer,"idOk","UIPlay/btn-1-nor.png",Vector2(268.5,366),Vector2(174,68),Callable(self,"_sale_finish_confirm").bind(true))
    ok.texture_pressed=_tex("UIPlay/btn-1-sel.png")
    _sale_center_label(ok,"idText","确 定",ok.size*0.5,30,"FFFFFF","UIFont/a11g2/30haohan.fnt")
    _button(layer,"idCloseBtn","UIPlay/btn-closedlg.png",Vector2(488.5,10),Vector2(75,77),Callable(self,"_sale_finish_confirm").bind(false))
func _sale_finish_confirm(accept: bool) -> void:
    if not is_instance_valid(_sale_modal) or _sale_modal.name!="SaleConfirm_A11N1": return
    var q: Dictionary=_sale.call("quote",_all_rows,_sale_selected)
    var valid: bool=q["ok"] and q["high_quality"] and not _sale_selected.is_empty() and _sale_selected==_sale_confirm_ids and int(q["money"])==_sale_confirm_money and _research_page==4
    if accept and valid:
        _sale_intent=q; _sale_intent["reason"]="HIGH_QUALITY_CONFIRMED_TRANSACTION_BLOCKED"
    else:
        _sale_intent={"ok":false,"reason":"HIGH_QUALITY_CONFIRMATION_CANCELLED" if not accept else "STALE_CONFIRMATION_BLOCKED","sent":false,"gameplay_authorized":false,"master_blocked":14}
    _sale_confirm_ids.clear(); _sale_confirm_money=0
    _sale_modal.hide(); remove_child(_sale_modal); _sale_modal.queue_free(); _sale_modal=null
    _sale_update()
    print("A11N1_CONFIRM_INTENT "+JSON.stringify(_sale_intent))
    if accept and valid: _o8d_submit_sale(true)

# A11O7C: bind only an explicit read-only journal projection on a fresh page.
var _o7c_state: Dictionary={}
func bind_o7c_state(state: Dictionary) -> bool:
    if not state.get("ok",false) or state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("gameplay_authorized",true) or state.get("master_blocked")!=14 or _assets!=null or not _o7c_state.is_empty(): return false
    _o7c_state=state.duplicate(true)
    _status={"ok":true,"scope":state["scope"],"generation":state["generation"],"gameplay_authorized":false}
    _all_rows=state["rows"].duplicate(true)
    _enhance_fixture_level=int(state["level"]); _enhance_fixture_money=int(state["money"])
    _upgrade_fixture_level=int(state["level"]); _upgrade_fixture_money=int(state["money"]); _upgrade_fixture_counts=state["counts"].duplicate(true)
    _develop_fixture_level=int(state["level"]); _develop_owned=state["counts"].duplicate(true); _develop_money=int(state["money"]); _develop_gold=int(state["gold"])
    _research_fixture_level=int(state["level"]); _research_fixture_money=int(state["money"]); _research_fixture_counts=state["counts"].duplicate(true)
    set_meta("o7c_generation",state["generation"])
    select_filter(0)
    return _missing.is_empty()
func _o7c_open_instance(iid: int) -> void:
    _last_route={"ok":false,"instance_id":iid,"reason":"INSTANCE_NOT_FOUND","gameplay_authorized":false}
    if int(_o7c_state["level"])<6:
        _last_route["reason"]="6级开启"; return
    for row in _all_rows:
        if int(row["instance_id"])!=iid: continue
        var fb: Dictionary=row["fabao"]
        var props: Dictionary={}
        for i in range(1,4):
            var key: String="enchant_prop_id%d"%i
            if not fb.has("m_"+key):
                _last_route["reason"]="INSTANCE_ENCHANT_PROP_UNKNOWN"; return
            props[key]=fb["m_"+key]
        var d: Dictionary=DetailProjection.new().call("project_config",int(fb["m_fabao_id"]),int(fb["m_level"]),int(fb.get("m_enchant_level",-1)),props)
        if not d.get("ok",false):
            _last_route["reason"]=d.get("reason","SOURCE_DETAIL_BLOCKED"); return
        d["mode"]="DETACHED_INSTANCE_BASE_PREVIEW"; d["instance_id"]=iid; d["location"]=row["location"].duplicate(true)
        if _open_detail(d):
            _detail.call("bind_link_inventory_fixture",_all_rows,_o7c_state["counts"],true,int(_o7c_state["money"]),int(_o7c_state["level"]))
            _last_route["ok"]=true; _last_route["reason"]="JOURNAL_INSTANCE_READONLY"
        return

# A11O7D: replace the whole scoped projection as one unit. Do not carry
# old quotes/selection/material previews across a committed generation.
func refresh_o7d_state(state: Dictionary,events: Array) -> bool:
    if _o7c_state.is_empty() or _assets!=null or not state.get("ok",false) or int(state.get("generation",0))<=int(_o7c_state.get("generation",0)): return false
    if state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("gameplay_authorized",true) or state.get("master_blocked")!=14: return false
    var old_tab: int=_research_page
    var old_filter: int=_filter
    _sale_close_screen(false)
    _sale_selected.clear(); _sale_intent={}; _sale_confirm_ids.clear(); _sale_confirm_money=0
    # Successful publication owns the response; do not cancel during its refresh.
    _gdbd_equipped_ticket=""
    _close_upgrade_detail(); _close_enhance_detail(); _close_develop_detail(); _close_research_detail(); _close_detail()
    _develop_preview={}; _research_preview={}; _last_route={}
    _research_page=1
    _research_set_tabs()
    _o7c_state={}
    if not bind_o7c_state(state): return false
    if old_tab!=1: _tab_request(old_tab)
    if _research_page!=old_tab: return false
    select_filter(old_filter)
    set_meta("o7d_source_events",events.duplicate(true))
    return _missing.is_empty()

# An active, current child is the sole source of this list-root intent.
func _o8c_validate_child_intent(child: Control,intent: Dictionary) -> bool:
    if _o7c_state.is_empty() or not is_instance_valid(child) or child.get_parent()!=self or child.is_queued_for_deletion() or not child.is_visible_in_tree(): return false
    var code: int=int(intent.get("code",0))
    if intent.get("dest")!=122 or intent.get("sent",true) or intent.get("gameplay_authorized",true): return false
    if code==1058:
        if child!=_enhance_detail or child.get_script()!=EnhanceDetail or _research_page!=1: return false
    elif code in [1450,1451]:
        if child!=_develop_detail or child.get_script()!=DevelopDetail or _research_page!=3: return false
    else: return false
    var packet: Dictionary=intent.get("packet",{})
    var fb: Dictionary=child.get("fb")
    if int(packet.get("m_fabao_inst_id",0))!=int(fb.get("m_fabao_inst_id",-1)): return false
    for row in _all_rows:
        if row.get("instance_id")!=packet.get("m_fabao_inst_id"): continue
        if row["fabao"]!=fb: return false
        var host: int=int(row["location"].get("card",0))
        return packet.get("m_card_inst_id")==host and packet.get("m_from_card")== (host>0)
    return false
func _o8c_child_intent(intent: Dictionary,child: Control) -> void:
    var owner: Node=get_parent()
    if is_instance_valid(owner) and owner.has_method("_o8c_begin_from_list"):
        owner.call("_o8c_begin_from_list",self,child,intent)

# O8D: The root is the sole request owner. No extra protocol fields are added.
# Preserve historical read-only sale intent reports if no session is attached.
var _o8d_dispatching: bool=false
func _o8d_sale_packet(confirmed: bool) -> Dictionary:
    if not _o8d_dispatching or _o7c_state.is_empty() or _research_page!=4 or is_instance_valid(_sale_modal) or int(_o7c_state.get("level",0))<5 or _sale_selected.is_empty(): return {}
    var q: Dictionary=_sale.call("quote",_all_rows,_sale_selected)
    if not q.get("ok",false) or q.get("high_quality",false)!=confirmed or q.get("ids")!=_sale_intent.get("ids") or q.get("money")!=_sale_intent.get("money"): return {}
    var expected: String="HIGH_QUALITY_CONFIRMED_TRANSACTION_BLOCKED" if confirmed else "CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"
    if _sale_intent.get("reason")!=expected: return {}
    return {"m_fabao_inst_ids":q["ids"].duplicate()}
func _o8d_submit_sale(confirmed: bool) -> void:
    if _o8d_dispatching: return
    var owner: Node=get_parent()
    if not is_instance_valid(owner) or not owner.has_method("_o8d_begin_from_sale"): return
    _o8d_dispatching=true
    owner.call("_o8d_begin_from_sale",self,confirmed)
    _o8d_dispatching=false

# O8F: only live ordinary research and selected single-equipment upgrades.
const O8GDReplay=preload("res://scripts/original_brain/original_equipment_resource_replay_stage87b.gd")
const O8GD_VISIBLE={1221111001:221111001,1221112001:221112001,1221121001:221121001,1221122001:221122001,1221131001:221131001,1221132001:221132001,1221141001:221141001,1221142001:221142001,1221161001:221161001,1221162001:221162001,1222211001:222211001,1222212001:222212001,1222241001:222241001,1222242001:222242001,1222251001:222251001,1222252001:222252001,1223311001:223311001,1223312001:223312001,1223331001:223331001,1223332001:223332001,1223341001:223341001,1223342001:223342001,1223351001:223351001,1223352001:223352001,1223361001:223361001,1223362001:223362001,1224411001:224411001,1224412001:224412001,1224441001:224441001,1224442001:224442001,1224461001:224461001,1224462001:224462001,1225141001:225141001,1225142001:225142001,1225151001:225151001,1225152001:225152001,1225161001:225161001,1225161002:225161002,1225162001:225162001,1225162002:225162002,1226511001:226511001,1226512001:226512001,1226541001:226541001,1226542001:226542001,1226551001:226551001,1226552001:226552001,1226561002:226561002,1226562002:226562002}
func _o8gd_research_allowed(row: Dictionary) -> bool:
    var rid: int=int(row.get("recipe_id",0))
    var target: int=int(row.get("target_id",0))
    if O8GD_VISIBLE.get(rid,0)!=target or target<=0 or int(row.get("show",0))!=1: return false
    var spec: Dictionary=O8GDReplay.MAKE_RECIPES.get(rid,{})
    return not spec.is_empty() and int(spec["target"])==target and not spec["upgrade"] and int(spec["material_count"])==0 and int(spec["money"])==int(row.get("money",-1))
func _o8gd_upgrade_allowed(rid: int,cfg: int) -> bool:
    var spec: Dictionary=O8GDReplay.MAKE_RECIPES.get(rid,{})
    return not spec.is_empty() and spec["upgrade"] and int(spec["material_count"])==2 and int(spec["material_cfg"])==cfg and spec["items"].is_empty()
# O8GDA: hidden create mapping may be reached only via its original upgrade edge.
func _o8gda_cross_allowed(row: Dictionary,proj: Dictionary) -> bool:
    if not proj.get("ok",false) or not proj.get("multi_material",false) or proj.get("assistant",false): return false
    var e: Dictionary=proj.get("edge",{})
    var rid: int=int(e.get("recipe_id",0))
    var spec: Dictionary=O8GDReplay.MAKE_RECIPES.get(rid,{})
    if spec.is_empty() or spec["upgrade"] or int(spec["material_count"])!=1 or O8GD_VISIBLE.has(rid): return false
    var fb: Dictionary=row.get("fabao",{})
    var loc: Dictionary=row.get("location",{})
    if loc.get("where","")!="BAG" or int(row.get("instance_id",0))!=int(proj.get("instance_id",-1)) or int(row.get("instance_id",0))<=0: return false
    if int(fb.get("m_fabao_id",0))!=int(spec["material_cfg"]) or int(fb.get("m_level",0))<int(spec["material_level"]): return false
    if int(e.get("target_id",0))!=int(spec["target"]) or int(e.get("money",-1))!=int(spec["money"]) or int(proj.get("cost",-1))!=int(spec["money"]): return false
    var items: Dictionary={}
    for m in proj.get("materials",[]):
        var key: int=int(m.get("item_id",0))
        if int(m.get("type",-1))!=2 or key<=0 or items.has(key): return false
        items[key]=int(m.get("num",0))
    return items==spec["items"]
# GDBD: source list contains BAG and EQUIPPED rows. Keep the certified
# GDA bag-only predicate intact; add a disjoint equipped-only policy.
func _gdbd_equipped_cross_allowed(row: Dictionary,proj: Dictionary) -> bool:
    var loc: Dictionary=row.get("location",{})
    var fb: Dictionary=row.get("fabao",{})
    var cfg: Dictionary=row.get("config",{})
    if loc.get("where","")!="EQUIPPED" or int(loc.get("card",0))<=0 or int(loc.get("slot",-1))<0 or int(loc.get("slot",-1))>5: return false
    if int(fb.get("m_fabao_inst_id",0))!=int(row.get("instance_id",-1)): return false
    var e: Dictionary=proj.get("edge",{})
    var spec: Dictionary=O8GDReplay.MAKE_RECIPES.get(int(e.get("recipe_id",0)),{})
    if spec.is_empty() or spec.get("items",{}).is_empty(): return false
    if int(cfg.get("id",0))!=int(spec["material_cfg"]) or int(cfg.get("upgrade_id",0))!=int(spec["target"]): return false
    # Reuse the existing exact recipe, level, cost and material policy without
    # mutating either original row or the location used to construct the packet.
    var policy_row: Dictionary=row.duplicate(true)
    policy_row["location"]={"where":"BAG"}
    return _o8gda_cross_allowed(policy_row,proj)
const O8FSelection=preload("res://scripts/original_brain/original_upgrade_material_selection_stage79d.gd")
func _o8f_session_ready() -> bool:
    var owner: Node=get_parent()
    return not _o7c_state.is_empty() and is_instance_valid(owner) and owner.has_method("_o8f_list_session_ready") and bool(owner.call("_o8f_list_session_ready",self))
func _o8f_child_intent(child: Control) -> void:
    var owner: Node=get_parent()
    if _o8f_session_ready():
        var result: Dictionary=owner.call("_o8f_begin_from_make",self,child)
        if result.get("ok",false) and child==_upgrade_detail and is_instance_valid(child):
            var proj: Dictionary=child.get("projection")
            for row in _all_rows:
                if int(row["instance_id"])==int(proj.get("instance_id",0)) and _gdbd_equipped_cross_allowed(row,proj):
                    _gdbd_equipped_ticket=str(result.get("ticket",""))
                    break
func _o8f_make_packet(child: Control) -> Dictionary:
    if not _o8f_session_ready() or not is_instance_valid(child) or child.get_parent()!=self or child.is_queued_for_deletion() or not child.is_visible_in_tree(): return {}
    if child!=_research_detail and child!=_upgrade_detail: return {}
    if child.get_script()!=ResearchDetail and child.get_script()!=UpgradeDetail: return {}
    if not child.get("_o8f_dispatching") or not child.get("_o8f_enabled"): return {}
    if child==_research_detail and child.get_script()==ResearchDetail and _research_page==2:
        var row: Dictionary=child.get("bound")
        if not _o8gd_research_allowed(row) or row!=_research.call("preview",int(row.get("target_id",0)),_research_counts,_research_qualified) or int(row.get("state",0))!=3 or int(_o7c_state["money"])<int(row["money"]) or child.call("_has_child_detail"): return {}
        return {"m_recipe_id":int(row["recipe_id"]),"m_card_inst_id":[],"m_fabao_inst_id":[],"m_equipFabao_SlotIdx":200,"m_fabao_to_card_inst_id":0}
    if child!=_upgrade_detail or child.get_script()!=UpgradeDetail or _research_page!=1 or child.call("_m3_busy"): return {}
    var proj: Dictionary=child.get("projection")
    var rid: int=int(proj.get("edge",{}).get("recipe_id",0))
    var primary: int=int(proj.get("instance_id",0))
    var source_row: Dictionary={}
    for raw in _all_rows:
        if int(raw["instance_id"])==primary: source_row=raw; break
    if source_row.is_empty(): return {}
    var equipped_cross: bool=_gdbd_equipped_cross_allowed(source_row,proj)
    if equipped_cross:
        # Compare the selected authoritative row to the current immutable
        # generation projection, not a caller-supplied location or slot.
        var exact_row: bool=false
        for row in _o7c_state.get("rows",[]):
            if row==source_row: exact_row=true; break
        if not exact_row: return {}
    var cross: bool=_o8gda_cross_allowed(source_row,proj) or equipped_cross
    if not cross and not _o8gd_upgrade_allowed(rid,int(source_row["fabao"]["m_fabao_id"])): return {}
    var current: Dictionary=child.get("port").call("project",source_row,_all_rows,_o7c_state["counts"],int(_o7c_state["level"]),int(_o7c_state["money"]))
    if current!=proj: return {}
    var plan: Dictionary=O8FSelection.resolve(current,child.get("_m3_selected"))
    if not plan.get("ok",false) or plan.get("gate")!="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED" or plan.get("fabao_ids",[]).size()!=(1 if cross else 2) or plan["fabao_ids"].back()!=primary: return {}
    var loc: Dictionary=source_row["location"]
    var host: int=int(loc.get("card",0)) if loc.get("where")=="EQUIPPED" else 0
    var slot: int=int(loc.get("slot",-1)) if host>0 else 200
    if (host>0 and (slot<0 or slot>5)) or not loc.get("where") in ["BAG","EQUIPPED"]: return {}
    return {"m_recipe_id":rid,"m_card_inst_id":[],"m_fabao_inst_id":plan["fabao_ids"].duplicate(),"m_equipFabao_SlotIdx":slot,"m_fabao_to_card_inst_id":host}

# R9 GM-only PC drag adapter; reuse native source ScrollContainers and existing rows.
# No mouse event is allowed to issue a store transaction, quote or change a filter.
var _r9_drag_axis: int=0
var _r9_drag_last: Vector2=Vector2.ZERO
var _r9_drag_distance: float=0.0
func _r9_scroll_target(axis: int) -> ScrollContainer:
    if axis==1: return get_node_or_null("UIFabaoTabs/UIFabaoList/idTitleView") as ScrollContainer
    if axis==2: return get_node_or_null("UIFabaoTabs/UIFabaoList/idView") as ScrollContainer
    return null
func _r9_scroll_step(axis: int, delta: float) -> Dictionary:
    var target: ScrollContainer=_r9_scroll_target(axis)
    if target==null: return {"ok":false,"reason":"SCROLL_NODE_ABSENT"}
    var bar: ScrollBar=target.get_h_scroll_bar() if axis==1 else target.get_v_scroll_bar()
    var upper: int=maxi(0,int(floor(bar.max_value-bar.page)))
    var old: int=target.scroll_horizontal if axis==1 else target.scroll_vertical
    var wanted: int=clampi(old-int(round(delta)),0,upper)
    if axis==1: target.scroll_horizontal=wanted
    else: target.scroll_vertical=wanted
    var current: int=target.scroll_horizontal if axis==1 else target.scroll_vertical
    return {"ok":true,"axis":axis,"before":old,"after":current,"limit":upper,"changed":old!=current}
func _input(event: InputEvent) -> void:
    if OS.get_environment("JN_MAINLINE_R9_ROUTE_FIX")!="1" or OS.get_environment("JN_MAINLINE_R4_GM")!="1" or not is_visible_in_tree(): return
    if event is InputEventMouseButton:
        var button: InputEventMouseButton=event as InputEventMouseButton
        if button.button_index!=MOUSE_BUTTON_LEFT: return
        if not button.pressed:
            if _r9_drag_axis!=0 and _r9_drag_distance>=6.0: get_viewport().set_input_as_handled()
            _r9_drag_axis=0
            _r9_drag_distance=0.0
            return
        _r9_drag_axis=0
        var cursor: Vector2=get_global_mouse_position()
        for axis in [1,2]:
            var target: ScrollContainer=_r9_scroll_target(axis)
            if target==null or not target.is_visible_in_tree() or not target.get_global_rect().has_point(cursor): continue
            var bar: ScrollBar=target.get_h_scroll_bar() if axis==1 else target.get_v_scroll_bar()
            if bar.max_value-bar.page<=0.5: continue
            _r9_drag_axis=axis
            _r9_drag_last=cursor
            _r9_drag_distance=0.0
            break
    elif event is InputEventMouseMotion and _r9_drag_axis!=0:
        if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
            _r9_drag_axis=0
            return
        var cursor: Vector2=get_global_mouse_position()
        var diff: Vector2=cursor-_r9_drag_last
        _r9_drag_last=cursor
        _r9_drag_distance+=absf(diff.x) if _r9_drag_axis==1 else absf(diff.y)
        if _r9_drag_distance>=6.0:
            _r9_scroll_step(_r9_drag_axis,diff.x if _r9_drag_axis==1 else diff.y)
            get_viewport().set_input_as_handled()
