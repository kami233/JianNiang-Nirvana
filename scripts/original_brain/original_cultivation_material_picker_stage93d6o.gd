extends "res://scripts/original_brain/original_formal_cardtabs_readonly_stage64.gd"
# Source SCPeiYang.SetMaterialCardListUIParams: one required card -> tap
# immediately selects and closes. This view has NO account or mutation API.
signal material_selected(iid: int)
signal material_cancelled
var material_rows: Dictionary={}
var material_cells: Dictionary={}
var material_initial: int=0
var material_closed: bool=false
var material_selected_label: Label
var material_need_label: Label
var material_status: Label
var material_art_debt: Array[String]=[]
# Original quality 8 etc. are not in the protected imported atlas set.
# Never substitute another quality icon. Record the exact missing path.
func _tex(rel: String) -> Texture2D:
    if rel.begins_with("UIIcon/Profession/") or rel in ["UIPlay/CardList/paohuaused.png","UIPlay/CardList/feiyanused.png","UIPlay/CardList/usedYZ.png"]:
        if not ResourceLoader.exists("res://legacy_res/"+rel):
            if not material_art_debt.has(rel): material_art_debt.append(rel)
            return null
    return super._tex(rel)

func refresh_real() -> void: return
func bind_snapshot(_snapshot: Dictionary) -> void: return
func bind_material_rows(rows: Array,initial: int) -> bool:
    if not material_rows.is_empty() or rows.is_empty(): return false
    for raw in rows:
        if not raw is Dictionary: return false
        var iid: int=int(raw.get("instance_id",0))
        if iid<=0 or material_rows.has(iid): return false
        material_rows[iid]=raw.duplicate(true)
    if initial!=0 and not material_rows.has(initial): return false
    material_initial=initial
    name="MaterialCardList93";size=Vector2(640,1138);mouse_filter=Control.MOUSE_FILTER_STOP;z_index=200
    var dim:=ColorRect.new();dim.color=Color(0,0,0,0.5);dim.size=size;dim.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(dim)
    var panel:=Control.new();panel.name="UICardList";panel.position=Vector2(0,233);panel.size=Vector2(640,H);panel.mouse_filter=Control.MOUSE_FILTER_STOP;add_child(panel)
    var mid:=NinePatchRect.new();mid.name="idMidSprite";mid.texture=_tex("UIPlay/beijing-mid.png");mid.size=panel.size;mid.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: mid.set_patch_margin(side,45)
    panel.add_child(mid)
    var title: TextureRect=_sprite(panel,"idTitleSprite","UIPlay/beijing-title.png",Vector2.ZERO);title.position=Vector2(320-title.size.x*0.5,-59)
    _sprite(panel,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    _label(panel,"idMainTitle","选择材料",Vector2(120,-55),Vector2(410,56),30,"FFFFFF","UIFont/a11g2/30haohan.fnt",true)
    _button(panel,"idWinClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),_material_cancel)
    var view:=ScrollContainer.new();view.name="idView";view.position=Vector2(0,30);view.size=Vector2(640,H-55);view.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED;view.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER;panel.add_child(view)
    _list=VBoxContainer.new();_list.name="idChildView";_list.add_theme_constant_override("separation",0);_list.custom_minimum_size=Vector2(640,0);view.add_child(_list)
    for iid in material_rows:
        var row: Dictionary=material_rows[iid]
        _cell(row)
        var n: Control=_list.get_child(_list.get_child_count()-1) as Control;material_cells[iid]=n
        for id in ["idLianGong","idChuanDai","idStarCon1","idStarCon2","idStarCon3","idStarCon4","idStarCon5"]:
            var child: Node=n.get_node_or_null(id)
            if child!=null: n.remove_child(child);child.queue_free()
        var portrait: TextureButton=n.get_node("idSprite") as TextureButton;portrait.disabled=true;portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE;portrait.tooltip_text=""
        var box: TextureRect=_sprite(n,"idCheckBox","UIPlay/CardList/check-k.png",Vector2(550,78))
        var mark: TextureRect=_sprite(box,"idCheckBoxSelect","UIPlay/CardList/check.png",box.size*0.5);mark.visible=int(iid)==material_initial
        if bool(row["m_protected"]):
            var lock: TextureRect=_sprite(n,"idProtected","UIPlay/CardList/protected.png",Vector2.ZERO);lock.position=Vector2(526-lock.size.x,23-lock.size.y*0.5)
        var form_id: int=int(row["form_id"])
        var used_file: String=""
        if form_id in [0,1,8,9]: used_file="used.png"
        elif form_id in [2,3,10,11]: used_file="paohuaused.png"
        elif form_id in [4,5,12,13]: used_file="feiyanused.png"
        elif form_id>99: used_file="usedYZ.png"
        if not used_file.is_empty():
            var used: TextureRect=_sprite(n,"idUsed","UIPlay/CardList/"+used_file,Vector2.ZERO);used.position=Vector2(602-used.size.x,23-used.size.y*0.5)
        if form_id>=8 and form_id<=99:
            var support: TextureRect=_sprite(n,"idZhiYuanState","UIPlay/FormMain/zhiyuan.png",Vector2.ZERO);support.position=Vector2(145-support.size.x,95-support.size.y*0.5)
        var tap:=Button.new();tap.name="idRowTap";tap.flat=true;tap.size=Vector2(640,128);tap.focus_mode=Control.FOCUS_NONE;tap.mouse_filter=Control.MOUSE_FILTER_STOP
        for state in ["normal","hover","pressed","disabled","focus"]: tap.add_theme_stylebox_override(state,StyleBoxEmpty.new())
        n.add_child(tap);tap.pressed.connect(_instance_request.bind(int(iid)))
    var footer:=Control.new();footer.name="idBottom";footer.position=Vector2(0,H-12);footer.size=Vector2(640,110);footer.mouse_filter=Control.MOUSE_FILTER_IGNORE;panel.add_child(footer)
    var bg: TextureRect=_sprite(footer,"idBottomBack","UIPlay/CardList/bottom.png",Vector2.ZERO);bg.position=Vector2(320-bg.size.x*0.5,110-bg.size.y)
    _label(footer,"idMaterialTxt1","选中材料：",Vector2(60,15),Vector2(150,34),26,"FE8A01","UIFont/fzzy.ttf")
    _label(footer,"idMaterialTxt2","需要材料",Vector2(60,55),Vector2(150,34),26,"FE8A01","UIFont/fzzy.ttf")
    # UICardList.UpdateBottom writes selected count to BOTH labels, even
    # idMaterialNeedNum. Preserve this source behavior, not a guessed fix.
    var shown: String="0" if initial==0 else "1"
    material_selected_label=_label(footer,"idMaterialSelectedNum",shown,Vector2(210,15),Vector2(100,34),26,"FFCD93","UIFont/fzzy.ttf")
    material_need_label=_label(footer,"idMaterialNeedNum",shown,Vector2(210,55),Vector2(100,34),26,"FFCD93","UIFont/fzzy.ttf")
    var ok:=_button(footer,"idOk","UIPlay/btn-1-nor.png",Vector2(540,55),Vector2(174,68),_material_ok)
    ok.texture_pressed=_tex("UIPlay/btn-1-sel.png");ok.texture_disabled=_tex("UIPlay/btn-1-dis.png")
    _label(ok,"idText","确 定",Vector2.ZERO,ok.size,30,"FFFFFF","UIFont/a11g2/30haohan.fnt",true)
    material_status=_label(panel,"idMaterialMessage","",Vector2(20,H-100),Vector2(600,40),25,"FF0000","UIFont/fzzy.ttf",true);material_status.z_index=12
    return _missing.is_empty() and material_cells.size()==material_rows.size()

func _instance_request(iid: int) -> void:
    if material_closed or not material_rows.has(iid): return
    material_closed=true;material_selected.emit(iid)
func _material_ok() -> void:
    if material_closed: return
    if material_initial==0:
        material_status.text="你选择的材料数量不对";return
    _instance_request(material_initial)
func _material_cancel() -> void:
    if material_closed: return
    material_closed=true;material_cancelled.emit()
func report() -> Dictionary:
    return {"rows":material_rows.keys(),"initial":material_initial,"closed":material_closed,"missing":_missing.duplicate(),"art_debt":material_art_debt.duplicate(),"selected_count":material_selected_label.text if is_instance_valid(material_selected_label) else "","need_count":material_need_label.text if is_instance_valid(material_need_label) else ""}
