extends Control
# A source child list, not an inventory owner. The host provides already
# certified fonts/portrait helpers, and a detached inventory witness only.
const FILTERS=["所有","舰炮","飞机","干扰弹","鱼雷","护盾","导弹"]
const CAPS={"green":20,"blue":40,"purple":70,"orange":99}
const Enhance=preload("res://scripts/original_brain/original_formal_enhance_detail_stage78.gd")
var host: Control
var entries: Array=[]
var selected: Array=[]
var required: int=1
var chosen_filter: int=0
var cells: Dictionary={}
var filters: Array[TextureButton]=[]
var footer: Control
var detail: Control
var last_message: String=""
var _closed: bool=false
func _sprite(p: Control,id: String,rel: String,at: Vector2,anchor: Vector2=Vector2(0.5,0.5),factor: float=1.0) -> TextureRect:
    return host.call("_sprite",p,id,rel,at,anchor,factor) as TextureRect
func _label(p: Control,id: String,t: String,at: Vector2,fs: int,color: String,anchor: Vector2=Vector2(0.5,0.5),font: Font=null) -> Label:
    return host.call("_label",p,id,t,at,fs,color,anchor,font) as Label
func _button(p: Control,id: String,rel: String,at: Vector2,wh: Vector2,cb: Callable) -> TextureButton:
    return host.call("_button",p,id,rel,at,wh,cb) as TextureButton
func _node(p: Control,id: String,xy: Vector2,wh: Vector2) -> Control:
    return host.call("_node",p,id,xy,wh) as Control
func configure(parent: Control,rows: Array,old_selected: Array,need: int) -> bool:
    if rows.is_empty() or need<1: return false
    host=parent; entries=rows.duplicate(true); selected=old_selected.duplicate(); required=need
    name="UIFabaoList_CreateMaterial_A11O5DA"; size=parent.size; mouse_filter=Control.MOUSE_FILTER_STOP; z_index=410
    _sprite(self,"idBackground","UIPlay/fenjie/fenjieditu.jpg",Vector2(0,size.y),Vector2(0,1))
    # Source root: height=viewport-316; bottom=83. Derive from actual formal owner.
    var panel_h: float=size.y-316.0
    var panel: Control=_node(self,"UIFabaoList",Vector2(0,233),Vector2(640,panel_h))
    var mid:=NinePatchRect.new(); mid.name="idMidSprite"; mid.texture=host.call("_tex","UIPlay/beijing-mid.png") as Texture2D; mid.size=panel.size; mid.mouse_filter=Control.MOUSE_FILTER_IGNORE
    for side in [SIDE_LEFT,SIDE_TOP,SIDE_RIGHT,SIDE_BOTTOM]: mid.set_patch_margin(side,45)
    panel.add_child(mid)
    # Source Top +59 with Cocos top anchor (0.5,1).
    _sprite(panel,"idTitleSprite","UIPlay/beijing-title.png",Vector2(320,-59),Vector2(0.5,0))
    _sprite(panel,"idTopDecor","UIDec/zs_diaojia.png",Vector2(320,12))
    _label(panel,"idMainTitle","选择研制材料",Vector2(325,-27),30,"FFFFFF",Vector2(0.5,0.5),host.get("title_font") as Font)
    _button(panel,"idWinClose","UIPlay/btn-back.png",Vector2(55,-30),Vector2(65,72),Callable(self,"_cancel"))
    var filter_view:=ScrollContainer.new(); filter_view.name="idTitleView"; filter_view.position=Vector2(24,70-43); filter_view.size=Vector2(590,43); filter_view.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER; filter_view.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; panel.add_child(filter_view)
    var bar:=HBoxContainer.new(); bar.name="idFilterNode"; bar.add_theme_constant_override("separation",0); filter_view.add_child(bar)
    for i in range(7):
        var b:=TextureButton.new(); b.name="FabaoClass_"+str(i); b.ignore_texture_size=true; b.stretch_mode=TextureButton.STRETCH_KEEP_CENTERED; b.custom_minimum_size=Vector2(95,43); bar.add_child(b); filters.append(b); b.pressed.connect(Callable(self,"_filter").bind(i))
        _label(b,"idFuncName",FILTERS[i],Vector2(47.5,21.5),24,"FFD15F")
    _filter(0)
    # The source material mode never calls updateFabaoClassIndex (the only
    # arrow-hide branch). Preserve the original two 0.35s / 5px arrow loops.
    var arrow_l: TextureRect=_sprite(panel,"idLeftJianTou","UIPlay/arrow-left.png",Vector2(34,49.5),Vector2(1,0.5))
    var arrow_r: TextureRect=_sprite(panel,"idRightJianTou","UIPlay/arrow-left.png",Vector2(604,49.5),Vector2(0,0.5))
    arrow_r.flip_h=true
    for arrow in [arrow_l,arrow_r]: arrow.z_index=2
    var left_x: float=arrow_l.position.x; var right_x: float=arrow_r.position.x
    arrow_l.set_meta("source_rest_x",left_x); arrow_r.set_meta("source_rest_x",right_x)
    var lt:=arrow_l.create_tween().set_loops()
    lt.tween_property(arrow_l,"position:x",left_x-5.0,0.35); lt.tween_property(arrow_l,"position:x",left_x,0.35)
    var rt:=arrow_r.create_tween().set_loops()
    rt.tween_property(arrow_r,"position:x",right_x+5.0,0.35); rt.tween_property(arrow_r,"position:x",right_x,0.35)
    # XML idFilterNode bottom anchor at y=70 -> top 27. The list top is 78.
    # Source footer extends 22px below a 1138px owner (83-105). Preserve raw
    # offsets as metadata; only this read-only selector applies a safe-area fit.
    var source_footer_y: float=panel_h+105.0-120.0
    var footer_y: float=minf(source_footer_y,size.y-panel.position.y-120.0)
    var count_tex: Texture2D=host.call("_tex","UIPlay/CardList/count.png") as Texture2D
    var count_h: float=float(count_tex.get_height()) if count_tex!=null else 0.0
    var count_y: float=minf(panel_h+2.0-count_h,footer_y-count_h)
    var scroll_h: float=minf(panel_h-108.0,count_y-78.0)
    panel.set_meta("source_geometry",{"filter_bottom_y":70,"filter_h":43,"view_top":78,"view_h":panel_h-108,"footer_raw_y":source_footer_y,"footer_adapter":"FIT_OWNER_BOTTOM","count_adapter":"ABOVE_FOOTER"})
    var scroll:=ScrollContainer.new(); scroll.name="idView"; scroll.position=Vector2(0,78); scroll.size=Vector2(640,scroll_h); scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED; scroll.vertical_scroll_mode=ScrollContainer.SCROLL_MODE_SHOW_NEVER; scroll.clip_contents=true; panel.add_child(scroll); filter_view.z_index=1
    var list:=VBoxContainer.new(); list.name="idChildView"; list.add_theme_constant_override("separation",0); list.custom_minimum_size=Vector2(640,0); scroll.add_child(list)
    for row in entries: _cell(list,row)
    var count: TextureRect=_sprite(panel,"idCountSprite","UIPlay/CardList/count.png",Vector2(255,count_y+count_h),Vector2(0,1))
    _label(count,"idTotalNum",str(entries.size())+"/?",count.size*0.5,20,"CFA657") # capacity not qualified
    footer=_node(panel,"idBottom",Vector2(0,footer_y),Vector2(640,120))
    footer.mouse_filter=Control.MOUSE_FILTER_STOP
    _sprite(footer,"idBottomBack","UIPlay/CardList/bottom.png",Vector2(320,120),Vector2(0.5,1))
    _label(footer,"idMaterialSelectedLab","选中材料：",Vector2(60,40),26,"FE8A01",Vector2(0,0.5))
    _label(footer,"idMaterialNeedLab","需要材料",Vector2(60,80),26,"FE8A01",Vector2(0,0.5))
    _label(footer,"idMaterialSelectedNum",str(selected.size()),Vector2(210,40),26,"FFCD93",Vector2(0,0.5))
    _label(footer,"idMaterialNeedNum",str(selected.size()),Vector2(210,80),26,"FFCD93",Vector2(0,0.5))
    var ok: TextureButton=_button(footer,"idOk","UIPlay/btn-1-nor.png",Vector2(540,65),Vector2(174,68),Callable(self,"_confirm")); ok.texture_pressed=host.call("_tex","UIPlay/btn-1-sel.png") as Texture2D
    host.call("_center_button",ok,"确 定",30)
    return (host.get("missing") as Array).is_empty()
func _filter(idx: int) -> void:
    chosen_filter=idx
    for i in range(filters.size()):
        filters[i].texture_normal=host.call("_tex","UIPlay/EquipList/btn_fabaoleibie_"+("sel" if i==idx else "nor")+".png") as Texture2D
        var text_node: Label=filters[i].get_node("idFuncName") as Label
        text_node.add_theme_color_override("font_color",Color("FFEABD") if i==idx else Color("FFD15F"))
    # CreateNewFabaoInfos material branch returns m_materialTab early,
    # before the general filter/sort handlers. Do not filter candidates away.
func _cell(list: VBoxContainer,row: Dictionary) -> void:
    var fb: Dictionary=row["fabao"]; var cfg: Dictionary=row["config"]; var iid: int=int(fb["m_fabao_inst_id"])
    var lv: int=int(fb["m_level"]); var color: String=str(cfg["color"])
    var cell:=Control.new(); cell.name="MaterialInstance_"+str(iid); cell.custom_minimum_size=Vector2(640,128); cell.mouse_filter=Control.MOUSE_FILTER_IGNORE; list.add_child(cell); cells[iid]=cell
    _sprite(cell,"idBack","UICellBack/cellBack_Style1_nor.png",Vector2(320,64))
    host.call("_selection_portrait",cell,cfg,fb)
    _label(cell,"idName",str(cfg["name"]),Vector2(160,23),25,str(host.call("_color",color)),Vector2(0,0.5))
    var loc: Dictionary=row.get("location",{}); var host_name: String=str(row.get("host_name",""))
    if loc.get("where","")=="EQUIPPED":
        _label(cell,"idHost",host_name if not host_name.is_empty() else "?",Vector2(600,23),25,str(host.call("_color",str(row.get("host_color","white")))),Vector2(1,0.5))
    _sprite(cell,"idPowerIcon","UIPlay/prop-hp.png",Vector2(165,68),Vector2(0.5,0.5),0.9375)
    var power: int=int(fb.get("power",floor(float(cfg["power"])+float(cfg["power_grow"])*lv)))
    _label(cell,"idPower",str(power),Vector2(185,83),25,"F0FFFC",Vector2(0,1))
    var range_code: String=str(cfg.get("range","")); var range_name: String=str({"single":"单体","single2":"后排单体","vert":"竖排","horz":"横排","horz1":"前排","horz2":"后排"}.get(range_code,"")); var range_icon: String=str({"single":"dt","single2":"dt","vert":"sp","horz":"hp","horz1":"hp","horz2":"hp"}.get(range_code,""))
    if range_code=="rand":
        var num: int=int(cfg.get("num",0)); range_name="全体" if num>=5 else ("随机单体" if num==1 else ("随机%d个"%num if num>=2 else "随机")); range_icon="qt" if num>=5 else "sj"
    if not range_icon.is_empty(): _sprite(cell,"idSkill","UIIcon/SkillType/skill-"+range_icon+".png",Vector2(165,98),Vector2(0.5,0.5),0.9375)
    _label(cell,"idSkillRange",range_name,Vector2(185,113),20,"FFCD93",Vector2(0,1))
    var skill: String=str(cfg.get("skill","")); var text_value: String=str({"attack":"伤害","shield":"吸收伤害","stun":"定身","silence":"沉默","break":"破盾"}.get(skill,""))
    if not text_value.is_empty(): _sprite(cell,"idSkillMsgIcon","UIIcon/SkillType/skill-"+skill+".png",Vector2(278,98),Vector2(0.5,0.5),0.9375)
    _label(cell,"idSkillMsg",text_value,Vector2(293,113),20,"FFCD93",Vector2(0,1))
    var box: TextureRect=_sprite(cell,"idCheckBox","UIPlay/CardList/check-k.png",Vector2(550,81)); var mark: TextureRect=_sprite(box,"idCheckBoxSelect","UIPlay/CardList/check.png",box.size*0.5); mark.visible=selected.has(iid)
    var hit:=Button.new(); hit.name="idSelectMaterial"; hit.flat=true; hit.size=Vector2(640,128); hit.focus_mode=Control.FOCUS_NONE; hit.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND; cell.add_child(hit); hit.pressed.connect(Callable(self,"_pick").bind(iid))
    if CAPS.has(color) and lv<int(CAPS[color]):
        var en: TextureButton=_button(cell,"idLianGong","UIPlay/btn-3-nor.png",Vector2(438,84),Vector2(105,38),Callable(self,"_open_enhance").bind(row)); en.texture_pressed=host.call("_tex","UIPlay/btn-3-sel.png") as Texture2D
        host.call("_center_button",en,"强 化",25)
func _open_enhance(row: Dictionary) -> void:
    if _closed or is_instance_valid(detail): return
    var v: Control=Enhance.new(); add_child(v); v.z_index=420
    if not bool(v.call("configure",row,int(host.get("fixture_player_level")),int(host.get("fixture_money_value")))): remove_child(v); v.queue_free(); last_message="ENHANCE_PREVIEW_BLOCKED"; return
    detail=v; get_node("UIFabaoList").hide(); v.connect("close_requested",Callable(self,"_close_enhance"))
func _close_enhance() -> void:
    if is_instance_valid(detail): detail.hide(); remove_child(detail); detail.queue_free()
    detail=null; get_node("UIFabaoList").show()
func _pick(iid: int) -> void:
    if _closed or is_instance_valid(detail) or not cells.has(iid): return
    if required==1:
        selected=[iid]; _finish(true); return
    if selected.has(iid): selected.erase(iid)
    elif selected.size()>=required:
        last_message="你选择了太多个材料"; print("A11O5DA_SELECTOR_MESSAGE "+last_message); return
    else: selected.append(iid)
    last_message=""
    for key in cells:
        cells[key].get_node("idCheckBox/idCheckBoxSelect").visible=selected.has(key)
    footer.get_node("idMaterialSelectedNum").text=str(selected.size())
    footer.get_node("idMaterialNeedNum").text=str(selected.size())
func _confirm() -> void:
    if _closed or is_instance_valid(detail): return
    if selected.size()!=required:
        last_message="你选择的材料数量不对"; print("A11O5DA_SELECTOR_MESSAGE "+last_message); return
    _finish(true)
func _cancel() -> void:
    if not _closed and not is_instance_valid(detail): _finish(false)
func _finish(commit: bool) -> void:
    _closed=true; host.call("_da_close_selector",self,commit,selected.duplicate())
