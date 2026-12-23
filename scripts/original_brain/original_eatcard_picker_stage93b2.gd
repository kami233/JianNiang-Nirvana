extends "res://scripts/original_brain/original_growth_label_source_stage93.gd"
# Source UICardList selection mode; only admitted B1 candidates shown.
signal picked(accepted: bool,ids: Array)
var _owner93: RefCounted
var _gen93: int=0
var _token93: String=""
var _ids93: Array=[]
var _draft93: Array=[]
var _cells93: Dictionary={}
var _exp_label93: Label
var _count_label93: Label
func _fresh93() -> bool:
    var v: Dictionary=_owner93.call("account_view")
    return int(v.get("generation",0))==_gen93 and str(v.get("token",""))==_token93
func bind_picker(owner: RefCounted,ids: Array,selected: Array,gen: int,token: String) -> bool:
    _owner93=owner;_gen93=gen;_token93=token;_ids93=ids.duplicate();_draft93=selected.duplicate()
    if not _fresh93(): return false
    var v: Dictionary=owner.call("account_view");var catalog: RefCounted=Catalog.new()
    for c in v["state"]["cards"]:
        var iid: int=int(c["m_card_inst_id"])
        if not iid in _ids93: continue
        var cfg: Dictionary=catalog.call("config","Cards",int(c["m_card_id"]));var attrs: Dictionary=owner.call("ui_attributes",iid) if owner.has_method("ui_attributes") else owner.call("attributes",iid)
        if cfg.is_empty() or not attrs.get("ok",false): return false
        var weight: float=float({"white":5,"green":50,"blue":100,"purple":150,"orange":200}.get(cfg["color"],999))+float(c["m_level"])*0.001-(2000.0 if iid in _draft93 else 0.0)
        _rows.append({"instance_id":iid,"card_id":int(c["m_card_id"]),"level":int(c["m_level"]),"config":cfg,"attributes":attrs,"m_NowHp":c["m_NowHp"],"m_protected":c["m_protected"],"weight":weight})
    _rows.sort_custom(func(a: Dictionary,b: Dictionary): return a["weight"]<b["weight"] if a["weight"]!=b["weight"] else a["instance_id"]<b["instance_id"])
    _build93()
    var art_deferred: bool=OS.get_environment("JN_O13_STAGE93B2_EXPLICIT_TEST")=="1" and OS.get_environment("JN_O13_STAGE93B2_MISSING_WHITE_HEAD")=="1" and _gen93==100 and 906 in _ids93
    var resources_ok: bool=_missing.is_empty() if not art_deferred else _missing==["Cards/head/111101001.png"]
    return (resources_ok or (OS.get_environment("JN_MAINLINE_R4_GM")=="1" and OS.get_environment("JN_R10C_STAGE7_LIVE")=="1")) and _cells93.size()==_ids93.size()
func _build93() -> void:
    name="NativePage_EatCardMaterials_93B2";size=Vector2(640,1138);mouse_filter=Control.MOUSE_FILTER_STOP
    var p:=Control.new();p.name="UICardList";p.position=Vector2(0,186);p.size=Vector2(640,H);p.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(p)
    var mid:=NinePatchRect.new();mid.name="idMidSprite";mid.texture=_tex("UIPlay/beijing-mid.png");mid.size=p.size;mid.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: mid.set_patch_margin(side,45)
    p.add_child(mid)
    var title: TextureRect=_sprite(p,"idTitleSprite","UIPlay/beijing-title.png",Vector2.ZERO);title.position=Vector2(320-title.size.x*0.5,-59)
    _sprite(p,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    _label(p,"idMainTitle","升级副卡",Vector2(120,-55),Vector2(410,56),30,"FFFFFF","UIFont/a11g2/30haohan.fnt",true)
    _button(p,"idWinClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),func(): picked.emit(false,[]))
    var view:=ScrollContainer.new();view.name="idView";view.position=Vector2(0,30);view.size=Vector2(640,H-55);view.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;view.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER;p.add_child(view)
    _list=VBoxContainer.new();_list.name="idChildView";_list.add_theme_constant_override("separation",0);_list.custom_minimum_size=Vector2(640,0);view.add_child(_list)
    for row in _rows:
        super._cell(row)
        var iid: int=int(row["instance_id"]);var n: Control=_list.get_node("CardInstance_"+str(iid)) as Control;_cells93[iid]=n
        for id in ["idLianGong","idChuanDai"]:
            var child: Node=n.get_node_or_null(id)
            if child!=null: n.remove_child(child);child.queue_free()
        var portrait: TextureButton=n.get_node("idSprite") as TextureButton;portrait.disabled=true;portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
        var box: TextureRect=_sprite(n,"idCheckBox","UIPlay/CardList/check-k.png",Vector2(550,78));_sprite(box,"idCheckBoxSelect","UIPlay/CardList/check.png",box.size*0.5)
        _label(n,"idEatExp",str(int(row["config"]["exp"])*int(row["level"])),Vector2(425,84),Vector2(105,30),25,"FFFBF0")
        var tap:=Button.new();tap.name="idRowTap";tap.flat=true;tap.size=Vector2(640,128);tap.focus_mode=Control.FOCUS_NONE
        for style in ["normal","hover","pressed","disabled","focus"]: tap.add_theme_stylebox_override(style,StyleBoxEmpty.new())
        n.add_child(tap);tap.pressed.connect(func(): _toggle93(iid))
    var footer:=Control.new();footer.name="idBottom";footer.position=Vector2(0,H-12);footer.size=Vector2(640,110);footer.mouse_filter=Control.MOUSE_FILTER_IGNORE;p.add_child(footer)
    var bg: TextureRect=_sprite(footer,"idBottomBack","UIPlay/CardList/bottom.png",Vector2.ZERO);bg.position=Vector2(320-bg.size.x*0.5,110-bg.size.y)
    _label(footer,"idEatCardTxt1","选中舰娘：",Vector2(60,15),Vector2(135,30),25,"FFD15F")
    _count_label93=_label(footer,"idEatSelectedNum","0",Vector2(190,15),Vector2(100,30),26,"FFFBF0")
    _label(footer,"idEatCardTxt2","增加经验：",Vector2(60,55),Vector2(135,30),25,"FFD15F")
    _exp_label93=_label(footer,"idEatExp","0",Vector2(190,55),Vector2(150,30),26,"FFFBF0")
    var go: TextureButton=_button(p,"idGo","UIPlay/btn-2-nor.png",Vector2(563,H+40),Vector2(114,38),func():
        if _fresh93(): picked.emit(true,_draft93.duplicate()))
    go.texture_pressed=_tex("UIPlay/btn-2-sel.png");go.texture_disabled=_tex("UIPlay/btn-2-dis.png");go.z_index=11
    _label(go,"idText","确 定",Vector2.ZERO,go.size,25,"FFFFFF","UIFont/25haohan.fnt",true)
    _refresh93()
func _toggle93(iid: int) -> void:
    if not _fresh93() or not iid in _ids93: return
    if iid in _draft93: _draft93.erase(iid)
    elif not (OS.get_environment("JN_O13_STAGE93D6T5B2_EXPLICIT_TEST")=="1" and _draft93.size()>=10): _draft93.append(iid)
    _refresh93()
func _refresh93() -> void:
    var gain: int=0
    for row in _rows:
        var iid: int=int(row["instance_id"])
        (_cells93[iid].get_node("idCheckBox/idCheckBoxSelect") as Control).visible=iid in _draft93
        if iid in _draft93: gain+=int(row["config"]["exp"])*int(row["level"])
    _count_label93.text=str(_draft93.size());_exp_label93.text=str(gain)
func picker_report93() -> Dictionary:
    return {"ids":_ids93.duplicate(),"draft":_draft93.duplicate(),"gain":int(_exp_label93.text),"missing":_missing.duplicate()}
