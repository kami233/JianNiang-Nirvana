extends "res://scripts/original_brain/original_formal_fabaotabs_stage72.gd"
# Independent Assistant geometry; inherited generic drawing helpers and receipt reader only.
const AssistantProjection=preload("res://scripts/original_brain/original_formal_assistantdesc_projection_stage74.gd")
const AssistantView=preload("res://scripts/original_brain/original_formal_assistantdesc_view_stage74.gd")
const AssistantUpgrade=preload("res://scripts/original_brain/original_assistant_upgrade_view_stage79c.gd")
var _assistant_upgrade_level: int=-1
var _assistant_upgrade_money: int=-1
var _assistant_upgrade_stock: Dictionary={}
const CLASSES=["all","xb","yb","tb"]
var _source: Dictionary={}
var _page: int=1
var _panel: Control
var _tabs: Array[TextureButton]=[]
var _bottom: Control
var _selected: Array[int]=[]
var _selected_count: Label
var _selected_money: Label
var _fixture: bool=false
var _body_font: Font
var _assistant_sale_intent: Dictionary={}
func configure() -> void:
    name="NativePage_Assistant_A11I"
    size=Vector2(640,1138)
    mouse_filter=Control.MOUSE_FILTER_IGNORE
    var raw: Variant=JSON.parse_string(FileAccess.get_file_as_string("res://legacy_ui/original_brain/A11I_ASSISTANT_LIST_SOURCE.json"))
    if raw is Dictionary: _source=raw
    _body_font=load("res://legacy_res/UIFont/fzzy.ttf") as Font
    _panel=Control.new()
    _panel.name="UIAssistant"
    _panel.position=Vector2(0,233)
    _panel.size=Vector2(640,H)
    _panel.mouse_filter=Control.MOUSE_FILTER_STOP
    add_child(_panel)
    var bg:=NinePatchRect.new()
    bg.name="idMidSprite"
    bg.texture=_tex("UIPlay/beijing-mid.png")
    bg.size=_panel.size
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: bg.set_patch_margin(side,45)
    bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
    _panel.add_child(bg)
    _sprite(_panel,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    for j in range(2):
        var t: TextureButton=_button(_panel,"idPage"+str(j+1),"UIPlay/tab-sel4.png" if j==0 else "UIPlay/tab-nor4.png",Vector2([220,430][j],-30),Vector2.ZERO,_choose_page.bind(j+1))
        _label(t,"idText",["船宝宝","出 售"][j],Vector2(5,5),t.size,35,"FFFFFF","UIFont/35haohan.fnt",true)
        _tabs.append(t)
    _button(_panel,"idWinClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),func():
        if not is_instance_valid(_sale_modal): close_requested.emit())
    for j in range(4):
        var t: TextureButton=_button(_panel,"idClassPage"+str(j+1),"UICellBack/btn_fabaoleibie_nor.png",Vector2(100+147*j,50),Vector2.ZERO,select_filter.bind(j))
        _txt(t,"idFuncName",["所有","攻击","抗性","耐久"][j],Vector2.ZERO,t.size,25,"FED05E",true)
        _filters.append(t)
    _view=ScrollContainer.new()
    _view.name="idView"
    _view.position=Vector2(0,78)
    _view.size=Vector2(640,H-108)
    _view.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
    _view.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER
    _panel.add_child(_view)
    _list=VBoxContainer.new()
    _list.name="idChildView"
    _list.custom_minimum_size=Vector2(640,0)
    _list.add_theme_constant_override("separation",0)
    _view.add_child(_list)
    for t in _filters: t.z_index=2
    _empty=_txt(_panel,"idNothing","当前没有可进行此操作的船宝宝",Vector2(0,H/2-20),Vector2(640,40),30,"FF0000",true)
    var count_bg: TextureRect=_sprite(_panel,"idCountSprite","UIPlay/CardList/count.png",Vector2.ZERO)
    count_bg.position=Vector2(255,H+2-count_bg.size.y)
    _count=_txt(count_bg,"idTotalNum","",Vector2.ZERO,count_bg.size,20,"CFA657",true)
    _bottom=Control.new()
    _bottom.name="idBottom"
    _bottom.position=Vector2(0,H-15)
    _bottom.size=Vector2(640,120)
    _bottom.mouse_filter=Control.MOUSE_FILTER_STOP
    _panel.add_child(_bottom)
    var back: TextureRect=_sprite(_bottom,"idBottomBack","UIPlay/CardList/bottom.png",Vector2(320,120))
    back.position.y=120-back.size.y
    _txt(_bottom,"idSellSelectedTitle","选中装备：",Vector2(40,25),Vector2(120,30),25,"FFD15F")
    _selected_count=_txt(_bottom,"idSellSelectedNum","0",Vector2(160,25),Vector2(90,30),25,"FFFBF0")
    _txt(_bottom,"idSellMoneyTitle","出售资源：",Vector2(40,59),Vector2(120,30),25,"FFD15F")
    var coin: TextureRect=_sprite(_bottom,"idMoneyIcon","UIPlay/CardUpgrade/prop-money.png",Vector2(175,74))
    coin.position.x=190-coin.size.x
    _selected_money=_txt(_bottom,"idSellMoney","0",Vector2(190,59),Vector2(135,30),25,"FFFBF0")
    for j in range(2):
        var t: TextureButton=_button(_bottom,["idFilter","idOk"][j],"UIPlay/btn-1-nor.png",Vector2([370,540][j],65),Vector2(174,68),Callable(self,"_sale_open_screen") if j==0 else Callable(self,"_assistant_sale_submit"))
        t.texture_pressed=_tex("UIPlay/btn-1-sel.png")
        t.texture_disabled=_tex("UIPlay/btn-1-dis.png")
        _label(t,"idText",["筛 选","确 定"][j],Vector2.ZERO,t.size,30,"FFFFFF","UIFont/30haohan.fnt",true)
    _bottom.hide()
    _sale.call("load_source")
    if not has_meta("o7c_skip_receipt"): refresh_real()
func _txt(parent: Control,id: String,value: String,xy: Vector2,wh: Vector2,fs: int,col: String,centered: bool=false) -> Label:
    var l: Label=_label(parent,id,value,xy,wh,fs,col,"",centered)
    if _body_font!=null: l.add_theme_font_override("font",_body_font)
    return l
func bind_snapshot(snapshot: Dictionary) -> void:
    if has_meta("o7c_skip_receipt"): return
    _fixture=false
    _assistant_sale_intent={}
    _assistant_upgrade_level=-1
    _assistant_upgrade_money=-1
    _assistant_upgrade_stock={}
    super.bind_snapshot(snapshot)
func bind_validation_rows(rows: Array) -> void:
    if has_meta("o7c_skip_receipt"): return
    # Explicit in-memory fixture; not a receipt and never written to storage.
    _sale_close_screen(false)
    _fixture=true
    _assistant_upgrade_level=-1
    _assistant_upgrade_money=-1
    _assistant_upgrade_stock={}
    _status={"ok":true,"reason":"IN_MEMORY_VALIDATION_ROWS"}
    _all_rows=rows.duplicate(true)
    _choose_page(1)
    select_filter(0)
func source_accept(row: Dictionary, page: int, filter: int) -> bool:
    if page not in [1,2] or filter<0 or filter>3: return false
    var fb: Dictionary=row.get("fabao",{})
    var elem: String=str(fb.get("element_type",""))
    if elem not in ["xb","yb","tb"]: return false
    if page==2 and (row.get("location",{}).get("where","")!="BAG" or int(fb.get("m_host",-1))>0): return false
    return filter==0 or elem==CLASSES[filter]
func _choose_page(p: int) -> void:
    if p not in [1,2] or is_instance_valid(_detail) or is_instance_valid(_sale_modal): return
    _page=p
    for j in range(_tabs.size()):
        _tabs[j].texture_normal=_tex("UIPlay/tab-"+("sel4" if j+1==p else "nor4")+".png")
    _bottom.visible=p==2
    _assistant_sale_layout()
    select_filter(_filter)
func select_filter(i: int) -> void:
    _d3b1_pending.clear()
    if i<0 or i>=4 or _list==null or is_instance_valid(_detail) or is_instance_valid(_sale_modal): return
    _filter=i
    _selected.clear()
    _assistant_sale_intent={}
    for j in range(_filters.size()):
        _filters[j].texture_normal=_tex("UICellBack/btn_fabaoleibie_"+("sel" if i==j else "nor")+".png")
    _rows.clear()
    for child in _list.get_children():
        _list.remove_child(child)
        child.queue_free()
    for row in _all_rows:
        if source_accept(row,_page,i): _rows.append(row)
    for row in _rows: _cell(row)
    _view.scroll_vertical=0
    _empty.visible=_rows.is_empty() and _status.get("ok",false)
    _count.text=str(_rows.size())+"/—" if _status.get("ok",false) else ""
    _update_selection()
    print("A11I_ASSISTANT_LIST "+JSON.stringify(report()))
func _price(row: Dictionary) -> int:
    var fb: Dictionary=row["fabao"]
    return int(_source.get("prices",{}).get(str(fb.get("color","")),{}).get(str(int(fb.get("m_level",-1))),-1))
func _cell(row: Dictionary) -> void:
    var fb: Dictionary=row["fabao"]
    var id: int=int(fb["m_fabao_id"])
    var iid: int=int(row["instance_id"])
    var cfg: Dictionary=_source.get("rows",{}).get(str(id),{})
    if cfg.is_empty():
        if not _missing.has("SOURCE_CONFIG:"+str(id)): _missing.append("SOURCE_CONFIG:"+str(id))
        return
    var n:=Control.new()
    n.name="AssistantInstance_"+str(iid)
    n.custom_minimum_size=Vector2(640,128)
    n.mouse_filter=Control.MOUSE_FILTER_IGNORE
    _list.add_child(n)
    _sprite(n,"idBack","UICellBack/cellBack_Style1_nor.png",Vector2(320,64))
    var hit:=Button.new()
    hit.name="idCellTouch"
    hit.flat=true
    hit.size=Vector2(640,128)
    hit.pressed.connect(_instance_request.bind(iid))
    n.add_child(hit)
    var color: String=str(cfg["color"])
    var p: TextureRect=_sprite(n,"idSprite","UIPlay/110x110card.png",Vector2(92,63))
    _sprite(p,"idGround","UIPlay/bj-"+color+".png",Vector2(55,55))
    _sprite(p,"idHeadImage","Fabaos/MiniFabaos/"+str(cfg["c_icon"])+".png",Vector2(55,55))
    _sprite(p,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(55,55))
    var elem: TextureRect=_sprite(p,"idType","UIIcon/EquipType/elem-"+str(cfg["element_type"])+".png",Vector2.ZERO)
    elem.position=Vector2(107-elem.size.x,3)
    _txt(p,"idLevel",str(int(fb["m_level"])),Vector2(0,84),Vector2(36,24),20,"FFFFFF",true).hide()
    var dev: TextureRect=_sprite(p,"idKaiFaLevelDi","UIIcon/kf_level_di.png",Vector2.ZERO)
    dev.position=Vector2(5,80-dev.size.y)
    dev.hide()
    for k in range(1,7):
        var star: TextureRect=_sprite(dev,"idKaiFaLevel"+str(k),"UIIcon/kf_level_star.png",Vector2.ZERO)
        star.position=Vector2(0,dev.size.y-star.size.y-(k-1)*12)
        star.visible=k<=int(fb.get("m_enchant_level",0))
    var mod_level: int=int(cfg["modification"])
    if mod_level>0: _txt(p,"idGaiZaoLevel","+"+str(mod_level),Vector2(70,84),Vector2(35,24),20,"FFFFFF",true)
    _txt(n,"idName",str(cfg["name"]),Vector2(160,7),Vector2(290,32),25,_quality(color))
    var host: Label=_txt(n,"idHost",str(row.get("host_name","")) if _page==1 else "",Vector2(420,7),Vector2(180,32),25,_quality(str(row.get("host_color",""))))
    host.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
    var enc: TextureRect=_sprite(n,"idEncSprite","UIIcon/Enchant/"+str(cfg["prop_icon"]),Vector2(168,73))
    var enc_name: Label=_txt(enc,"idEncName",str(cfg["prop_name"]),Vector2(40,enc.size.y-8-25),Vector2(79,25),20,"FFFFFF")
    _txt(enc_name,"idEncNum",str(cfg["prop_num"]),Vector2(79,0),Vector2(140,25),20,"66FE0A")
    if _page==1 and int(cfg.get("upgrade_id",0))>0:
        var allowed: bool=(_fixture or not _o7c_state.is_empty() or _d3b1_account!=null) and _assistant_upgrade_level>=12
        var mod: TextureButton=_button(n,"idFuMo","UIPlay/btn-3-nor.png" if allowed else "UIPlay/btn-3-dis.png",Vector2(548,84),Vector2(105,38),_assistant_upgrade_request.bind(iid))
        mod.texture_pressed=_tex("UIPlay/btn-3-sel.png")
        mod.texture_disabled=_tex("UIPlay/btn-3-dis.png")
        mod.disabled=not allowed
        _label(mod,"idText","改 造",Vector2.ZERO,mod.size,25,"FFFFFF","UIFont/25haohan.fnt",true)
    if _page==2:
        var price: int=_price(row)
        var sale: Label=_txt(n,"idSellMoney","资源:"+str(price) if price>=0 else "",Vector2(410,7),Vector2(190,32),22,"FFD15F")
        sale.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
        var box: TextureRect=_sprite(n,"idCheckBox","UIPlay/CardList/check-k.png",Vector2(550,81))
        var tick: TextureRect=_sprite(box,"idCheckBoxSelect","UIPlay/CardList/check.png",box.size*0.5)
        tick.visible=_selected.has(iid)
func _update_selection() -> void:
    var q: Dictionary=_sale.call("quote",_all_rows,_selected,true)
    _selected_count.text=str(_selected.size())
    _selected_money.text=str(q["money"]) if q["ok"] else "?"
    for j in range(2):
        var btn: BaseButton=_bottom.get_node(["idFilter","idOk"][j]) as BaseButton
        btn.disabled=not bool(_status.get("ok",false))
    for row in _rows:
        var iid: int=int(row["instance_id"])
        var tick: Control=_list.get_node_or_null("AssistantInstance_"+str(iid)+"/idCheckBox/idCheckBoxSelect") as Control
        if tick!=null: tick.visible=_selected.has(iid)
func _instance_request(iid: int) -> void:
    _d3b1_pending.clear()
    if is_instance_valid(_detail) or is_instance_valid(_sale_modal): return
    for row in _rows:
        if int(row["instance_id"])!=iid: continue
        if _page==2:
            if not bool(_sale.call("eligible",row,true)): return
            _assistant_sale_intent={}
            if _selected.has(iid): _selected.erase(iid)
            else: _selected.append(iid)
            var cell: Node=_list.get_node_or_null("AssistantInstance_"+str(iid))
            if cell!=null:
                var tick: Control=cell.find_child("idCheckBoxSelect",true,false) as Control
                if tick!=null: tick.visible=_selected.has(iid)
            _update_selection()
            return
        var id: int=int(row["fabao"]["m_fabao_id"])
        var d: Dictionary=AssistantProjection.new().call("project_config",id)
        _last_route={"ok":false,"fabao_id":id,"instance_id":iid,"reason":"DETAIL_SOURCE_UNAVAILABLE","gameplay_authorized":false}
        if not d.get("ok",false):
            print("A11I_ASSISTANT_ROUTE "+JSON.stringify(_last_route))
            return
        var view: Control=AssistantView.new()
        add_child(view)
        if not bool(view.call("configure",d)):
            remove_child(view)
            view.queue_free()
            _last_route["reason"]="DETAIL_CONFIGURE_FAILED"
            return
        _detail=view
        _panel.hide()
        view.connect("close_requested",_close_detail)
        view.call_deferred("sync_source_link_position")
        _last_route["ok"]=true
        _last_route["reason"]="SOURCE_CONFIG_PREVIEW"
        print("A11I_ASSISTANT_ROUTE "+JSON.stringify(_last_route))
        return
func _close_detail() -> void:
    _d3b2_pending.clear()
    if not _o7c_state.is_empty() and not _o8gdaa_refreshing and _o8gdaa_ready():
        get_parent().call("_o8b_cancel_pending")
    if is_instance_valid(_detail):
        var old: Control=_detail
        _detail=null
        remove_child(old)
        old.queue_free()
    _panel.show()
func report() -> Dictionary:
    return {"ok":_status.get("ok",false),"rows":_rows.size(),"page":_page,"filter":_filter,"selected":_selected.duplicate(),"missing_resources":_missing.duplicate(),"fixture":_fixture,"gameplay_authorized":false,"master_blocked":14,"capacity":"UNQUALIFIED","detail_certified":4,"detail_available":186,"sale_write":"BLOCKED","modify_write":"BLOCKED","sale_quote":_sale.call("quote",_all_rows,_selected,true),"sale_intent":_assistant_sale_intent.duplicate(true)}

# Explicit test-only context; normal snapshots never acquire a qualified level.
func bind_assistant_upgrade_fixture(level: int,money: int,stock: Dictionary) -> void:
    if has_meta("o7c_skip_receipt") or not _fixture or is_instance_valid(_detail): return
    _assistant_upgrade_level=level
    _assistant_upgrade_money=money
    _assistant_upgrade_stock=stock.duplicate(true)
    select_filter(_filter)

func _assistant_upgrade_request(iid: int) -> void:
    if (not _fixture and _o7c_state.is_empty() and not _d3b2_live()) or _assistant_upgrade_level<12 or _page!=1 or is_instance_valid(_detail) or is_instance_valid(_sale_modal): return
    for row in _rows:
        if int(row["instance_id"])!=iid: continue
        var view: Control=AssistantUpgrade.new()
        add_child(view)
        if not bool(view.call("configure",row,_all_rows,_assistant_upgrade_stock,_assistant_upgrade_level,_assistant_upgrade_money)):
            print("A11M2_DETAIL_BLOCKED "+JSON.stringify(view.call("report")))
            remove_child(view); view.queue_free(); return
        _detail=view; _panel.hide()
        view.connect("close_requested",_close_detail)
        if _d3b2_live():
            var p: Dictionary=view.get("projection")
            view.set("_o8f_enabled",_o8gdaa_allowed(row,p) and (_d3b1_account.call("a14b2d3b3_enabled") or (int(p.get("edge",{}).get("recipe_id",0))==1237300101 and row["location"]["where"]=="BAG")))
            view.connect("o8f_make_intent",Callable(self,"_d3b2_issue").bind(view))
        elif _o8gdaa_ready():
            view.set("_o8f_enabled",_o8gdaa_allowed(row,view.get("projection")))
            view.connect("o8f_make_intent",Callable(self,"_o8gdaa_child_intent").bind(view))
        _last_route={"ok":true,"instance_id":iid,"reason":"ASSISTANT_UPGRADE_READONLY","gameplay_authorized":false}
        return

func _assistant_sale_layout() -> void:
    # Same explicit safe-area adaptation used for ordinary sale. Source y=-105
    # remains evidence; no claim of native CCLReader exact negative offset.
    var count_bg: Control=_panel.get_node("idCountSprite") as Control
    if _page==2:
        _bottom.position=Vector2(0,H-120); _bottom.z_index=3
        count_bg.position.y=_bottom.position.y-count_bg.size.y
        _view.size=Vector2(640,maxf(0,count_bg.position.y-78))
    else:
        count_bg.position.y=H+2-count_bg.size.y
        _view.size=Vector2(640,H-108)
func _sale_screen_allowed() -> bool:
    return _page==2 and bool(_status.get("ok",false)) and not is_instance_valid(_detail)
func _sale_close_screen(commit: bool) -> void:
    if not is_instance_valid(_sale_modal): return
    _d3b1_pending.clear()
    if commit:
        _selected.clear()
        for iid in _sale.call("screen",_rows,_sale_screen_colors,true): _selected.append(int(iid))
        _assistant_sale_intent={}
    _sale_modal.hide(); remove_child(_sale_modal); _sale_modal.queue_free(); _sale_modal=null
    _update_selection()
func _assistant_sale_submit() -> void:
    if _d3b1_account!=null:
        _d3b1_issue_sale();return
    if not _sale_screen_allowed() or is_instance_valid(_sale_modal): return
    _assistant_sale_intent=_sale.call("quote",_all_rows,_selected,true)
    if _assistant_sale_intent["ok"] and not _selected.is_empty():
        # UIAssistant.idOk_OnTouch calls SellFabao directly, even blue+.
        _assistant_sale_intent["reason"]="ASSISTANT_CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"
        if _o8gdaa_ready():
            _o8gdb_dispatching=true
            get_parent().call("_o8gdb_begin_assistant_sale",self)
            _o8gdb_dispatching=false
    print("A11N1_ASSISTANT_SALE_INTENT "+JSON.stringify(_assistant_sale_intent))

# O8GDAA: isolated journal rows, not a fixture and not a real receipt.
var _o8gdaa_refreshing: bool=false
func bind_o7c_state(state: Dictionary) -> bool:
    if not has_meta("o7c_skip_receipt") or _assets!=null or not _o7c_state.is_empty() or not state.get("ok",false) or state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("gameplay_authorized",true) or state.get("master_blocked")!=14 or int(state.get("level",0))<13: return false
    _fixture=false
    _o7c_state=state.duplicate(true)
    _status={"ok":true,"scope":state["scope"],"generation":state["generation"],"gameplay_authorized":false}
    _all_rows=state["rows"].duplicate(true)
    _assistant_upgrade_level=int(state["level"])
    _assistant_upgrade_money=int(state["money"])
    _assistant_upgrade_stock=state["counts"].duplicate(true)
    set_meta("o7c_generation",state["generation"])
    select_filter(_filter)
    return _missing.is_empty()
func refresh_o7d_state(state: Dictionary,events: Array) -> bool:
    if _o7c_state.is_empty() or not state.get("ok",false) or int(state.get("generation",0))<=int(_o7c_state.get("generation",0)) or state.get("scope")!="ISOLATED_RESOURCE_JOURNAL_UI_READONLY" or state.get("gameplay_authorized",true) or state.get("master_blocked")!=14: return false
    _o8gdaa_refreshing=true
    _sale_close_screen(false)
    _close_detail()
    _o8gdaa_refreshing=false
    _o7c_state={}
    if not bind_o7c_state(state): return false
    set_meta("o7d_source_events",events.duplicate(true))
    return true
func _o8gdaa_ready() -> bool:
    var owner: Node=get_parent()
    return not _o7c_state.is_empty() and is_instance_valid(owner) and owner.has_method("_o8gdaa_session_ready") and bool(owner.call("_o8gdaa_session_ready",self))
func _o8gdaa_allowed(row: Dictionary,p: Dictionary) -> bool:
    if not p.get("ok",false) or not p.get("assistant",false) or int(p.get("instance_id",0))!=int(row.get("instance_id",-1)) or int(row.get("instance_id",0))<=0: return false
    var fb: Dictionary=row.get("fabao",{})
    var edge: Dictionary=p.get("edge",{})
    var spec: Dictionary=O8GDReplay.ASSISTANT_MAKE_RECIPES.get(int(edge.get("recipe_id",0)),{})
    if spec.is_empty() or not spec.get("upgrade",false) or int(fb.get("m_fabao_id",0))!=int(spec["primary_cfg"]) or int(fb.get("m_level",0))!=int(spec["primary_level"]) or str(fb.get("element_type",""))!=str(spec["element"]): return false
    if int(edge.get("target_id",0))!=int(spec["target"]) or int(p.get("cost",-1))!=int(spec["money"]) or int(edge.get("money",-1))!=int(spec["money"]): return false
    var loc: Dictionary=row.get("location",{})
    if loc.get("where") not in ["BAG","EQUIPPED"]: return false
    if loc.get("where")=="EQUIPPED":
        var slots: Dictionary={"xb":3,"yb":4,"tb":5}
        if int(loc.get("card",0))<=0 or int(loc.get("slot",-1))!=int(slots.get(spec["element"],-2)): return false
    var expected: Dictionary={}
    for m in spec["materials"]:
        var cfg: int=int(m["cfg"])
        var n: int=int(m["count"])-(1 if cfg==int(spec["primary_cfg"]) else 0)
        if n>0: expected[cfg]=[n,int(m["level"])]
    var actual: Dictionary={}; var items: Dictionary={}
    for m in p.get("materials",[]):
        var key: int=int(m.get("item_id",0))
        if int(m.get("type",0))==1: actual[key]=[int(m.get("num",0)),int(m.get("item_level",0))]
        elif int(m.get("type",0))==2: items[key]=int(m.get("num",0))
        else: return false
    return actual==expected and items==spec["items"] and bool(p.get("multi_material",false))==(not items.is_empty())
func _o8gdaa_child_intent(child: Control) -> void:
    if _o8gdaa_ready(): get_parent().call("_o8gdaa_begin_from_assistant",self,child)
func _o8gdaa_packet(child: Control) -> Dictionary:
    if not _o8gdaa_ready() or _page!=1 or not is_instance_valid(child) or child!=_detail or child.get_parent()!=self or child.get_script()!=AssistantUpgrade or child.is_queued_for_deletion() or not child.is_visible_in_tree(): return {}
    if not child.get("_o8f_dispatching") or not child.get("_o8f_enabled") or child.call("_m3_busy"): return {}
    var p: Dictionary=child.get("projection")
    var primary: int=int(p.get("instance_id",0))
    var source_row: Dictionary={}
    for row in _all_rows:
        if int(row["instance_id"])==primary: source_row=row; break
    if source_row.is_empty() or not _o8gdaa_allowed(source_row,p): return {}
    var current: Dictionary=child.get("port").call("project",source_row,_all_rows,_o7c_state["counts"],int(_o7c_state["level"]),int(_o7c_state["money"]))
    if current!=p or not child.get("_m3_selected").is_empty(): return {}
    var plan: Dictionary=O8FSelection.resolve(current,[])
    var gate: String=str(plan.get("gate",""))
    var confirmed: bool=bool(child.get("_o8gdaa_confirming"))
    if not plan.get("ok",false) or (gate!="EQUIPPED_MATERIAL_CONFIRMATION_PENDING" if confirmed else gate!="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"): return {}
    var expected: Dictionary=plan.duplicate(true)
    if confirmed: expected["confirmed"]=true
    if child.get("_m3_last_request")!=expected: return {}
    var ids: Array=plan.get("fabao_ids",[])
    var rid: int=int(p["edge"]["recipe_id"])
    var spec: Dictionary=O8GDReplay.ASSISTANT_MAKE_RECIPES[rid]
    if ids.size()!=int(spec["material_count"]) or ids.is_empty() or ids.back()!=primary: return {}
    var loc: Dictionary=source_row["location"]
    var host: int=int(loc.get("card",0)) if loc.get("where")=="EQUIPPED" else 0
    var slot: int=int(loc.get("slot",-1)) if host>0 else 200
    return {"m_recipe_id":rid,"m_card_inst_id":[],"m_fabao_inst_id":ids.duplicate(),"m_equipFabao_SlotIdx":slot,"m_fabao_to_card_inst_id":host}

# Only the existing idOk signal reaches this dispatch scope. Source Assistant
# has no high-quality confirmation; retain that difference from FabaoTabs.
var _o8gdb_dispatching: bool=false
func _o8gdb_sale_packet() -> Dictionary:
    if not _o8gdb_dispatching or not _o8gdaa_ready() or not _sale_screen_allowed() or is_instance_valid(_sale_modal) or _selected.is_empty(): return {}
    var q: Dictionary=_sale.call("quote",_all_rows,_selected,true)
    if not q.get("ok",false) or not _assistant_sale_intent.get("ok",false) or q.get("money")!=_assistant_sale_intent.get("money") or q.get("ids")!=_assistant_sale_intent.get("ids"): return {}
    for iid in _selected:
        var matches: Array=_rows.filter(func(row: Dictionary): return int(row.get("instance_id",0))==iid)
        if matches.size()!=1 or not _sale.call("eligible",matches[0],true): return {}
    return {"m_fabao_inst_ids":_selected.duplicate()}

# Unified private owner. Keep existing GM/isolated paths unchanged.
var _d3b1_account: RefCounted
var _d3b1_generation: int=0
var _d3b1_token: String=""
var _d3b1_pending: Dictionary={}
var _d3b1_seq: int=0
func bind_d3b1_account(account: RefCounted) -> bool:
    if account==null or _d3b1_account!=null or not account.call("a14b2d3b1_enabled"): return false
    _d3b1_account=account;set_meta("o7c_skip_receipt",true);configure()
    return _d3b1_refresh()
func _d3b1_refresh() -> bool:
    var v: Dictionary=_d3b1_account.call("account_view")
    if v.is_empty() or int(v["generation"])<91 or v.get("real_player_bound",true) or int(v.get("master_blocked",0))!=14: return false
    var state: Dictionary=v["state"]
    if int(state["packet_context"]["m_level"])<13: return false
    var store: RefCounted=_d3b1_account.get("_store") as RefCounted
    var catalog: RefCounted=store.get("_a10b_catalog") as RefCounted
    var entries: Array=[];var hosts: Dictionary={}
    for g in state["bag"]: entries.append({"gear":g,"host":0,"slot":-1})
    for c in state["cards"]:
        hosts[int(c["m_card_inst_id"])]=catalog.call("config","Cards",int(c["m_card_id"]))
        for sl in c["m_slots"]: entries.append({"gear":sl["m_fabao"],"host":int(c["m_card_inst_id"]),"slot":int(sl["m_slot_idx"])})
    var rows: Array=[];var seen: Array=[]
    for e in entries:
        var raw: Dictionary=e["gear"];var iid: int=int(raw["m_fabao_inst_id"]);var fid: int=int(raw["m_fabao_id"]);var host_id: int=int(e["host"])
        var cfg: Dictionary=catalog.call("config","Fabaos",fid)
        if cfg.is_empty(): return false
        if cfg.get("element_type") not in ["xb","yb","tb"]: continue
        var rt: Dictionary=_d3b1_account.call("runtime_gear",iid)
        if rt.is_empty() or iid in seen or int(rt["level"])!=int(raw["m_level"]): return false
        seen.append(iid)
        var fb: Dictionary=cfg.duplicate(true);fb.merge(raw.duplicate(true),true);fb["power"]=rt["power"];fb["m_host"]=host_id;fb["m_slot"]=int(e["slot"])
        var hc: Dictionary=hosts.get(host_id,{})
        if host_id>0 and hc.is_empty(): return false
        rows.append({"instance_id":iid,"config":cfg,"fabao":fb,"location":{"where":"EQUIPPED" if host_id>0 else "BAG","card":host_id,"slot":int(e["slot"])},"host_name":str(hc.get("name","")),"host_color":str(hc.get("color","white"))})
    if not store.call("_same",v,_d3b1_account.call("account_view")): return false
    _all_rows=rows;_d3b1_generation=int(v["generation"]);_d3b1_token=str(v["token"])
    _status={"ok":true,"scope":"D3B1_TEST_OWNER","generation":_d3b1_generation,"gameplay_authorized":false}
    if _d3b1_account.call("a14b2d3b2_enabled"):
        _assistant_upgrade_level=int(state["packet_context"]["m_level"])
        _assistant_upgrade_money=int(state["resources"]["m_money"])
        _assistant_upgrade_stock=state["resources"]["items"].duplicate(true)
        _assistant_upgrade_stock.merge(state["resources"]["chips"],false)
    select_filter(_filter)
    return _missing.is_empty()
func _d3b1_live() -> bool:
    return _d3b1_account!=null and is_inside_tree() and not is_queued_for_deletion() and is_visible_in_tree() and get_parent().get("native_page_layer")==self and get_parent().get("_a5_ui_account")==_d3b1_account
func _d3b1_issue_sale() -> void:
    if not _d3b1_live() or not _sale_screen_allowed() or is_instance_valid(_sale_modal) or _selected.is_empty() or not _d3b1_pending.is_empty(): return
    var q: Dictionary=_sale.call("quote",_all_rows,_selected,true)
    if not q.get("ok",false): return
    var packet: Dictionary={"m_fabao_inst_ids":_selected.duplicate()}
    var offer: Dictionary=_d3b1_account.call("assistant_sale_offer",packet,_d3b1_generation,_d3b1_token)
    if offer.is_empty() or offer.get("money")!=q.get("money"): return
    _d3b1_seq+=1
    _d3b1_pending={"ticket":str(get_instance_id())+":"+str(_d3b1_seq),"generation":_d3b1_generation,"token":_d3b1_token,"packet":packet,"money":q["money"]}
func a14b2d3b1_pending() -> Dictionary:
    return _d3b1_pending.duplicate(true)
func a14b2d3b1_accept(ticket: String,code: int,dest: int,response: int,body: Variant) -> Dictionary:
    if not _d3b1_live() or _d3b1_pending.is_empty() or not _sale_screen_allowed() or is_instance_valid(_sale_modal) or ticket!=_d3b1_pending["ticket"] or code!=1065 or dest!=122 or response!=1 or body!=null: return {"ok":false,"reason":"D3B1_CORRELATION"}
    var q: Dictionary=_d3b1_pending.duplicate(true)
    if _selected!=q["packet"]["m_fabao_inst_ids"]: return {"ok":false,"reason":"D3B1_SELECTION_CHANGED"}
    var result: Dictionary=_d3b1_account.call("confirm_assistant_sale",q["packet"],q["generation"],q["token"])
    if result.get("published",false):
        _d3b1_pending.clear();_selected.clear();_assistant_sale_intent={}
        if not _d3b1_refresh(): push_error("D3B1_SALE_REFRESH_FAILED")
    return result

var _d3b2_pending: Dictionary={}
func _d3b2_live() -> bool:
    return _d3b1_live() and _d3b1_account.call("a14b2d3b2_enabled")
func _d3b2_packet(child: Control) -> Dictionary:
    if not _d3b2_live() or _page!=1 or not is_instance_valid(child) or child!=_detail or child.get_parent()!=self or child.get_script()!=AssistantUpgrade or child.is_queued_for_deletion() or not child.is_visible_in_tree(): return {}
    if not child.get("_o8f_dispatching") or not child.get("_o8f_enabled") or child.call("_m3_busy"): return {}
    var p: Dictionary=child.get("projection")
    var primary: int=int(p.get("instance_id",0))
    var source_row: Dictionary={}
    for row in _all_rows:
        if int(row["instance_id"])==primary: source_row=row; break
    if source_row.is_empty() or not _o8gdaa_allowed(source_row,p): return {}
    var current: Dictionary=child.get("port").call("project",source_row,_all_rows,_assistant_upgrade_stock,_assistant_upgrade_level,_assistant_upgrade_money)
    if current!=p or not child.get("_m3_selected").is_empty(): return {}
    var plan: Dictionary=O8FSelection.resolve(current,[])
    var gate: String=str(plan.get("gate",""))
    var confirmed: bool=bool(child.get("_o8gdaa_confirming"))
    if not plan.get("ok",false) or (gate!="EQUIPPED_MATERIAL_CONFIRMATION_PENDING" if confirmed else gate!="CLIENT_CHECKS_PASS_TRANSACTION_BLOCKED"): return {}
    var expected: Dictionary=plan.duplicate(true)
    if confirmed: expected["confirmed"]=true
    if child.get("_m3_last_request")!=expected: return {}
    var ids: Array=plan.get("fabao_ids",[])
    var rid: int=int(p["edge"]["recipe_id"])
    var spec: Dictionary=O8GDReplay.ASSISTANT_MAKE_RECIPES[rid]
    if ids.size()!=int(spec["material_count"]) or ids.is_empty() or ids.back()!=primary: return {}
    var loc: Dictionary=source_row["location"]
    if confirmed: return {}
    if not _d3b1_account.call("a14b2d3b3_enabled") and (loc.get("where")!="BAG" or rid!=1237300101): return {}
    var host: int=int(loc.get("card",0)) if loc.get("where")=="EQUIPPED" else 0
    var slot: int=int(loc.get("slot",-1)) if host>0 else 200
    return {"m_recipe_id":rid,"m_card_inst_id":[],"m_fabao_inst_id":ids.duplicate(),"m_equipFabao_SlotIdx":slot,"m_fabao_to_card_inst_id":host}

func _d3b2_issue(child: Control) -> void:
    if not _d3b2_pending.is_empty() or not _d3b1_pending.is_empty(): return
    var packet: Dictionary=_d3b2_packet(child)
    if packet.is_empty(): return
    var offer: Dictionary=_d3b1_account.call("assistant_upgrade_offer",packet,_d3b1_generation,_d3b1_token)
    if offer.is_empty(): return
    _d3b1_seq+=1
    _d3b2_pending={"ticket":str(get_instance_id())+":"+str(_d3b1_seq),"generation":_d3b1_generation,"token":_d3b1_token,"packet":packet,"child":child.get_instance_id()}
func a14b2d3b2_pending() -> Dictionary:
    return _d3b2_pending.duplicate(true)
func a14b2d3b2_accept(ticket: String,code: int,dest: int,response: int,ack: Dictionary) -> Dictionary:
    if not _d3b2_live() or _d3b2_pending.is_empty() or not is_instance_valid(_detail) or _detail.get_instance_id()!=_d3b2_pending["child"] or _page!=1 or ticket!=_d3b2_pending["ticket"] or code!=1059 or dest!=122: return {"ok":false,"reason":"D3B2_CORRELATION"}
    var expected_code: int=9002021 if int(_d3b2_pending["packet"]["m_fabao_to_card_inst_id"])>0 else 9002006
    if response!=expected_code: return {"ok":false,"reason":"D3B2_RESPONSE_CODE"}
    var q: Dictionary=_d3b2_pending.duplicate(true)
    var result: Dictionary=_d3b1_account.call("confirm_assistant_upgrade",q["packet"],ack,q["generation"],q["token"])
    if result.get("published",false):
        _close_detail()
        if not _d3b1_refresh(): push_error("D3B2_UPGRADE_REFRESH_FAILED")
    return result
