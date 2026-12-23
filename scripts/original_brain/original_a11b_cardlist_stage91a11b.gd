extends "res://scripts/original_brain/original_formal_cardtabs_readonly_stage64.gd"
# Source SCSelectForm/UICardList selection mode. Only draft changes until idGo.
signal member_closed(committed: bool)
var _account: RefCounted
var _generation: int=0
var _token: String=""
var _initial: Array=[]
var _draft: Array=[]
var _candidates: Dictionary={}
var _cells: Dictionary={}
var _configs: Dictionary={}
var _footer: Control
var _go: TextureButton
var _receipt: Dictionary={}
var _closed: bool=false
var _entry_slot: int=-1
var _member_form: int=0
var _b4d: bool=false
func refresh_real() -> void: return
func bind_snapshot(_snapshot: Dictionary) -> void: return
func bind_members(account: RefCounted,slot: int,target_form_id: int=0) -> bool:
    if OS.get_environment("JN_O11A11B_EXPLICIT_TEST")!="1" or _account!=null or account==null or account.get_script()!=preload("res://scripts/original_brain/original_a11b_member_ui_account_stage91a11b.gd"): return false
    _b4d=account.call("b4d_ui_scope")
    if target_form_id not in [0,8] or (target_form_id==8 and not account.call("support93_ui_scope") and not _b4d): return false
    _account=account;_entry_slot=slot;_member_form=target_form_id
    var v: Dictionary=account.call("account_view")
    if v.is_empty() or v.get("real_player_bound",true) or v.get("master_blocked",0)!=14: return false
    _generation=int(v["generation"]);_token=str(v["token"])
    var c: Dictionary=account.call("b4d_candidates",_member_form,_generation,_token) if _b4d else (account.call("support93_candidates",_generation,_token) if _member_form==8 else account.call("candidates",0,_generation,_token))
    if c.is_empty(): return false
    _initial=c["selected"].duplicate();_draft=_initial.duplicate()
    for row in c["rows"]: _candidates[int(row["iid"])]=row.duplicate(true)
    var catalog: RefCounted=Catalog.new()
    for raw in v["state"]["cards"]:
        var iid: int=int(raw["m_card_inst_id"]);var cfg: Dictionary=catalog.call("config","Cards",int(raw["m_card_id"]))
        var attr: Dictionary=account.call("attributes",iid)
        if cfg.is_empty() or not attr.get("ok",false) or not _candidates.has(iid): return false
        var form_id: int=-1
        for form in v["state"]["forms"]:
            for sl in form["m_slots"]:
                if int(sl["m_card_inst_id"])==iid: form_id=int(form["m_form_idx"])
        _configs[iid]=cfg
        _rows.append({"instance_id":iid,"card_id":int(raw["m_card_id"]),"level":int(raw["m_level"]),"config":cfg,"attributes":attr,"m_NowHp":raw["m_NowHp"],"m_protected":raw["m_protected"],"form_id":form_id,"weight":source_weight(cfg,int(raw["m_level"]))+(500000.0 if iid in _initial else 0.0)})
    _rows.sort_custom(func(a: Dictionary,b: Dictionary): return a["weight"]>b["weight"] if a["weight"]!=b["weight"] else a["instance_id"]<b["instance_id"])
    _build_selection()
    var real_missing: Array=_missing.filter(func(x): return not (OS.get_environment("JN_MAINLINE_R4_GM")=="1" and str(x).begins_with("Cards/head/")))
    return real_missing.is_empty() and _cells.size()==_candidates.size()
func _build_selection() -> void:
    name="NativePage_SelectMembers_A11B";size=Vector2(640,1138);mouse_filter=Control.MOUSE_FILTER_STOP;z_index=2000
    var backdrop: TextureRect=_sprite(self,"idBackground","UIPlay/fenjie/fenjieditu.jpg",Vector2.ZERO);backdrop.position=Vector2(0,1138-backdrop.size.y)
    var panel:=Control.new();panel.name="UICardList";panel.position=Vector2(0,233);panel.size=Vector2(640,H);panel.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(panel)
    var mid:=NinePatchRect.new();mid.name="idMidSprite";mid.texture=_tex("UIPlay/beijing-mid.png");mid.size=panel.size;mid.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: mid.set_patch_margin(side,45)
    panel.add_child(mid)
    var title: TextureRect=_sprite(panel,"idTitleSprite","UIPlay/beijing-title.png",Vector2.ZERO);title.position=Vector2(320-title.size.x*0.5,-59)
    _sprite(panel,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    _label(panel,"idMainTitle","选择舰娘",Vector2(120,-55),Vector2(410,56),30,"FFFFFF","UIFont/a11g2/30haohan.fnt",true)
    _button(panel,"idWinClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),_cancel)
    var view:=ScrollContainer.new();view.name="idView";view.position=Vector2(0,30);view.size=Vector2(640,H-55);view.clip_contents=true;view.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;view.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER;panel.add_child(view)
    _list=VBoxContainer.new();_list.name="idChildView";_list.add_theme_constant_override("separation",0);_list.custom_minimum_size=Vector2(640,0);view.add_child(_list)
    for row in _rows: _selection_cell(row)
    _footer=Control.new();_footer.name="idBottom";_footer.position=Vector2(0,H-12);_footer.size=Vector2(640,110);_footer.mouse_filter=Control.MOUSE_FILTER_IGNORE;panel.add_child(_footer)
    var bg: TextureRect=_sprite(_footer,"idBottomBack","UIPlay/CardList/bottom.png",Vector2.ZERO);bg.position=Vector2(320-bg.size.x*0.5,110-bg.size.y)
    _go=_button(panel,"idGo","UIPlay/btn-2-nor.png",Vector2(563,H+40),Vector2(114,38),_confirm)
    _go.z_index=80;_go.texture_pressed=_tex("UIPlay/btn-2-sel.png");_go.texture_disabled=_tex("UIPlay/btn-2-dis.png");panel.move_child(_go, panel.get_child_count() - 1)
    _label(_go,"idText","确 定",Vector2.ZERO,_go.size,25,"FFFFFF","UIFont/25haohan.fnt",true)
    z_index = 620
    var _hide_nav_now: Callable = func():
        var rt := get_tree().current_scene
        if rt != null and rt.has_method("_set_bottom_nav_hidden"): rt.call("_set_bottom_nav_hidden", true)
        var p_fm := get_parent()
        if p_fm is CanvasItem: (p_fm as CanvasItem).z_index = 610
    if is_inside_tree(): _hide_nav_now.call()
    else: tree_entered.connect(_hide_nav_now)
    tree_exiting.connect(func():
        var rt := get_tree().current_scene
        if rt != null and rt.has_method("_set_bottom_nav_hidden"): rt.call("_set_bottom_nav_hidden", false)
        var p_fm := get_parent()
        if p_fm is CanvasItem: (p_fm as CanvasItem).z_index = 220
    )
    _refresh_draft()
func _selection_cell(row: Dictionary) -> void:
    super._cell(row)
    var iid: int=int(row["instance_id"]);var n: Control=_list.get_child(_list.get_child_count()-1) as Control;_cells[iid]=n
    var enabled: bool=bool(_candidates[iid]["enabled"])
    for id in ["idLianGong","idChuanDai"]:
        var child: Node=n.get_node_or_null(id)
        if child!=null: n.remove_child(child);child.queue_free()
    var portrait: TextureButton=n.get_node("idSprite") as TextureButton;portrait.disabled=true;portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE;portrait.tooltip_text=""
    if _b4d: n.set_meta("b4d_enabled_back",(n.get_node("idBack") as TextureRect).texture)
    if not enabled:
        (n.get_node("idBack") as TextureRect).texture=_tex("UICellBack/cellBack_Style1_dis.png")
        var shader:=Shader.new();shader.code="shader_type canvas_item; void fragment(){vec4 c=COLOR; float g=dot(c.rgb,vec3(0.299,0.587,0.114)); COLOR=vec4(vec3(g),c.a);}"
        for child in portrait.get_children():
            if child is TextureRect:
                var mat:=ShaderMaterial.new();mat.shader=shader;child.material=mat
    var box: TextureRect=_sprite(n,"idCheckBox","UIPlay/CardList/check-k.png",Vector2(550,78));box.visible=enabled
    _sprite(box,"idCheckBoxSelect","UIPlay/CardList/check.png",box.size*0.5)
    if row["m_protected"]:
        var lock: TextureRect=_sprite(n,"idProtected","UIPlay/CardList/protected.png",Vector2.ZERO);lock.position=Vector2(526-lock.size.x,23-lock.size.y*0.5)
    if int(row["form_id"])==0:
        var used: TextureRect=_sprite(n,"idUsed","UIPlay/CardList/used.png",Vector2.ZERO);used.position=Vector2(602-used.size.x,23-used.size.y*0.5)
    elif int(row["form_id"])==8:
        var used: TextureRect=_sprite(n,"idZhiYuanState","UIPlay/FormMain/zhiyuan.png",Vector2.ZERO);used.position=Vector2(145-used.size.x,95-used.size.y*0.5)
    n.set_meta("source_disable_lang_key","UI_CARDLIST_5" if not enabled else "")
    var tap:=Button.new();tap.name="idRowTap";tap.flat=true;tap.size=Vector2(640,128);tap.focus_mode=Control.FOCUS_NONE;tap.disabled=not enabled;tap.mouse_filter=Control.MOUSE_FILTER_STOP
    for state in ["normal","hover","pressed","disabled","focus"]: tap.add_theme_stylebox_override(state,StyleBoxEmpty.new())
    n.add_child(tap);tap.pressed.connect(func(): _instance_request(iid))
func _fresh() -> bool:
    if _closed or _account==null: return false
    var v: Dictionary=_account.call("account_view")
    return int(v.get("generation",0))==_generation and v.get("token","")==_token
func _instance_request(iid: int) -> void:
    if not _fresh() or not _candidates.get(iid,{}).get("enabled",false): return
    var next: Array=_draft.duplicate()
    if iid in next: next.erase(iid)
    else: next.append(iid)
    if _b4d:
        var view: Dictionary=_account.call("b4d_draft",_member_form,next,_generation,_token)
        if view.is_empty(): return
        for row in view["rows"]: _candidates[int(row["iid"])]=row.duplicate(true)
    elif next!=_initial and not _preview_draft(next): return
    _draft=next;_refresh_draft()
func _refresh_draft() -> void:
    for iid in _cells:
        var box: Control=_cells[iid].get_node("idCheckBox") as Control
        (box.get_node("idCheckBoxSelect") as Control).visible=iid in _draft
        if _b4d: _b4d_update_cell(iid,box)
    for child in _footer.get_children():
        if child.name!="idBottomBack": _footer.remove_child(child);child.queue_free()
    for i in range(5):
        var n:=Control.new();n.name="idItem"+str(i+1);n.position=Vector2(65+95*i-41.25,52-41.25);n.size=Vector2(82.5,82.5);n.mouse_filter=Control.MOUSE_FILTER_IGNORE;_footer.add_child(n)
        _sprite(n,"idBack","UIPlay/110x110card.png",Vector2(41.25,41.25),0.75)
        if i<_draft.size():
            var cfg: Dictionary=_configs[int(_draft[i])];var color: String=str(cfg["color"])
            _sprite(n,"idGround","UIPlay/bj-"+color+".png",Vector2(41.25,41.25),0.75)
            _sprite(n,"idHeadImage","Cards/head/"+str(cfg["c_icon"])+".png",Vector2(41.25,41.25),0.75)
            _sprite(n,"idColor","UIIcon/iconKuang/equie-"+color+".png",Vector2(41.25,41.25),0.75)
            n.mouse_filter=Control.MOUSE_FILTER_IGNORE;n.set_meta("iid",int(_draft[i]))
    _go.disabled=not _fresh() or _draft==_initial or not _preview_draft(_draft)
func _cancel() -> void:
    if _closed: return
    _closed=true;member_closed.emit(false)
func _confirm() -> void:
    if not _fresh() or _go.disabled: return
    _receipt=_account.call("b4d_confirm",_member_form,_draft,_generation,_token) if _b4d else (_account.call("support93_ui_confirm",_draft,_generation,_token) if _member_form==8 else _account.call("confirm_member",_draft,_generation,_token))
    if _receipt.get("ok",false) and _receipt.get("published",false):
        _closed=true;member_closed.emit(true)
    elif _receipt.get("published",false):
        _closed=true;_go.disabled=true;push_error("A11B_REOPEN_REQUIRED")
func report() -> Dictionary:
    var ids: Array=[];var enabled: Array=[];var checks: Array=[]
    for row in _rows:
        var iid: int=int(row["instance_id"]);ids.append(iid)
        if not (_cells[iid].get_node("idRowTap") as BaseButton).disabled: enabled.append(iid)
        if (_cells[iid].get_node("idCheckBox") as Control).visible and (_cells[iid].get_node("idCheckBox/idCheckBoxSelect") as Control).visible: checks.append(iid)
    var footer_ids: Array=[]
    for i in range(5): footer_ids.append(int(_footer.get_node("idItem"+str(i+1)).get_meta("iid",0)))
    return {"scope":"A11B_MEMBER_SELECTION","generation":_generation,"token":_token,"entry_slot":_entry_slot,"rows":ids,"enabled":enabled,"visible_checks":checks,"draft":_draft.duplicate(),"footer":footer_ids,"go_disabled":_go.disabled,"missing":_missing.duplicate(),"language_pending":["UI_CARDLIST_5"],"damage_timeline_pending":true}

func _preview_draft(selected: Array) -> bool:
    if _b4d:
        var v: Dictionary=_account.call("b4d_draft",_member_form,selected,_generation,_token)
        return v.get("proposal",{}).get("ok",false)
    if _member_form==8: return _account.call("support93_ui_preview",selected,_generation,_token)
    return _account.call("preview_member",selected,_generation,_token).get("ok",false)

func _b4d_update_cell(iid: int,box: Control) -> void:
    var n: Control=_cells[iid]
    var enabled: bool=bool(_candidates[iid]["enabled"])
    var tap: BaseButton=n.get_node("idRowTap") as BaseButton
    var was_enabled: bool=not tap.disabled
    tap.disabled=not enabled;box.visible=enabled
    n.set_meta("source_disable_lang_key","UI_CARDLIST_5" if not enabled else "")
    if enabled==was_enabled: return
    var back: TextureRect=n.get_node("idBack") as TextureRect
    if enabled:
        back.texture=n.get_meta("b4d_enabled_back") as Texture2D
    else:
        n.set_meta("b4d_enabled_back",back.texture)
        back.texture=_tex("UICellBack/cellBack_Style1_dis.png")
    var portrait: Control=n.get_node("idSprite") as Control
    for child in portrait.get_children():
        if child is TextureRect:
            if enabled: child.material=null
            else:
                var shader:=Shader.new();shader.code="shader_type canvas_item; void fragment(){vec4 c=COLOR; float g=dot(c.rgb,vec3(0.299,0.587,0.114)); COLOR=vec4(vec3(g),c.a);}"
                var mat:=ShaderMaterial.new();mat.shader=shader;child.material=mat
